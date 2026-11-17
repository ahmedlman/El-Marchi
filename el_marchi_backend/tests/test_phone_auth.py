import unittest
from decimal import Decimal
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch

from fastapi import HTTPException
from pydantic import ValidationError
from sqlalchemy import create_engine
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import sessionmaker

from app.api.v1.endpoints import auth, orders, products
from app.core import storage
from app.db.base import Base
from app.core.security import DUMMY_HASH
from app.models.order import Order, OrderItem, OrderStatus
from app.models.product import Product
from app.models.user import User, UserRole
from app.schemas.order import OrderItemIn
from app.schemas.user import DeleteAccountIn, RegisterIn


class PhoneAuthTests(unittest.TestCase):
    def test_registration_requires_phone_and_allows_no_email(self):
        payload = RegisterIn(
            full_name="Test Client",
            phone=" +216 20-123-456 ",
            password="secure-password",
            role=UserRole.CLIENT,
        )

        self.assertEqual(payload.phone, "+21620123456")
        self.assertIsNone(payload.email)
        self.assertEqual(payload.role, UserRole.CLIENT)

    def test_public_registration_rejects_admin_role(self):
        with self.assertRaises(ValidationError):
            RegisterIn(
                full_name="Test Admin",
                phone="20123456",
                password="secure-password",
                role="ADMIN",
            )

    def test_order_item_accepts_fractional_kilogram_quantity(self):
        self.assertEqual(
            OrderItemIn(product_id=12, quantity=3.5).quantity,
            3.5,
        )

    def test_wholesaler_registration_is_active_immediately(self):
        payload = RegisterIn(
            full_name="Test Wholesaler",
            phone="20123456",
            password="secure-password",
            role=UserRole.WHOLESALER,
        )
        db = Mock()
        db.query.return_value.filter.return_value.first.return_value = None

        with patch.object(auth, "hash_password", return_value="hashed-password"):
            result = auth.register(payload, db)

        created_user = db.add.call_args.args[0]
        self.assertIs(result, created_user)
        self.assertEqual(created_user.role, UserRole.WHOLESALER)
        self.assertTrue(created_user.is_active)
        db.commit.assert_called_once()

    def test_registration_integrity_error_is_not_misreported_as_duplicate(self):
        db = Mock()
        db.query.return_value.filter.return_value.first.return_value = None
        db.commit.side_effect = IntegrityError("insert", {}, RuntimeError("schema"))

        with self.assertLogs(auth.logger, level="ERROR"):
            with patch.object(auth, "hash_password", return_value="hashed-password"):
                with self.assertRaises(HTTPException) as error:
                    auth.register(
                        RegisterIn(
                            full_name="Test Client",
                            phone="20123456",
                            password="secure-password",
                        ),
                        db,
                    )

        self.assertEqual(error.exception.status_code, 500)
        self.assertEqual(
            error.exception.detail,
            "Registration could not be completed. Please try again.",
        )
        db.rollback.assert_called_once()

    def test_guest_admin_and_firebase_routes_are_removed(self):
        auth_paths = {route.path for route in auth.router.routes}
        order_paths = {route.path for route in orders.router.routes}

        self.assertNotIn("/firebase", auth_paths)
        self.assertNotIn("/admin/wholesalers/pending", auth_paths)
        self.assertNotIn("/admin/wholesalers/{user_id}/approve", auth_paths)
        self.assertNotIn("/guest", order_paths)
        self.assertNotIn("/admin", order_paths)

    def test_login_uses_normalized_phone(self):
        user = SimpleNamespace(
            id=42,
            phone="+21620123456",
            password_hash="stored-hash",
            is_active=True,
        )
        query = Mock()
        query.filter.return_value.first.return_value = user
        db = Mock()
        db.query.return_value = query

        with (
            patch.object(auth, "verify_password", return_value=True),
            patch.object(auth, "create_access_token", return_value="token") as token,
        ):
            result = auth.login(
                SimpleNamespace(username="20 123 456", password="secret"),
                db,
            )

        self.assertEqual(result["access_token"], "token")
        token.assert_called_once_with("42")

    def test_login_rejects_non_phone_identifier(self):
        db = Mock()

        with patch.object(auth, "verify_password", return_value=False) as verify:
            with self.assertRaises(HTTPException) as error:
                auth.login(
                    SimpleNamespace(
                        username="client@example.com",
                        password="secret",
                    ),
                    db,
                )

        self.assertEqual(error.exception.status_code, 401)
        verify.assert_called_once_with("secret", DUMMY_HASH)
        db.query.assert_not_called()

    def test_product_list_uses_keyset_cursor(self):
        query = Mock()
        query.filter.return_value = query
        query.order_by.return_value.offset.return_value.limit.return_value.all.return_value = (
            []
        )
        db = Mock()
        db.query.return_value = query

        products.list_products(
            city=None,
            category=None,
            q=None,
            skip=0,
            before_id=42,
            limit=20,
            db=db,
        )

        cursor_filter = query.filter.call_args_list[-1].args[0]
        self.assertIn("products.id <", str(cursor_filter))

    def test_wholesaler_statistics_aggregate_without_loading_orders(self):
        counts_query = Mock()
        counts_query.filter.return_value.group_by.return_value.all.return_value = [
            (OrderStatus.PENDING, 3),
            (OrderStatus.COMPLETED, 2),
        ]
        sales_query = Mock()
        sales_query.filter.return_value.scalar.return_value = 47.5
        db = Mock()
        db.query.side_effect = [counts_query, sales_query]

        result = orders.wholesaler_statistics(
            db=db,
            user=SimpleNamespace(id=9, role=UserRole.WHOLESALER),
        )

        self.assertEqual(result["total_orders"], 5)
        self.assertEqual(result["completed_sales"], 47.5)
        self.assertEqual(result["orders_by_status"]["PENDING"], 3)
        self.assertEqual(result["orders_by_status"]["COMPLETED"], 2)

    def test_account_deletion_archives_orders_and_restores_reserved_stock(self):
        engine = create_engine("sqlite:///:memory:")
        Base.metadata.create_all(engine)
        db = sessionmaker(bind=engine)()
        buyer = User(
            full_name="Test Client",
            phone="+21620123456",
            password_hash="stored-hash",
            role=UserRole.CLIENT,
            is_active=True,
        )
        seller = User(
            full_name="Test Wholesaler",
            phone="+21620123457",
            password_hash="stored-hash",
            role=UserRole.WHOLESALER,
            is_active=True,
        )
        db.add_all((buyer, seller))
        db.flush()
        product = Product(
            wholesaler_id=seller.id,
            name="Potato",
            category="vegetables",
            unit="kg",
            price_per_unit=Decimal("2.000"),
            available_quantity=Decimal("2.000"),
            city="Tunis",
        )
        db.add(product)
        db.flush()
        order = Order(
            buyer_id=buyer.id,
            wholesaler_id=seller.id,
            customer_name=buyer.full_name,
            customer_phone=buyer.phone,
            delivery_city="Tunis",
            delivery_address="Test address",
            delivery_latitude=36.8,
            delivery_longitude=10.2,
            note="Call first",
            status=OrderStatus.PENDING,
            total_amount=Decimal("2.000"),
        )
        db.add(order)
        db.flush()
        db.add(
            OrderItem(
                order_id=order.id,
                product_id=product.id,
                quantity=Decimal("1.000"),
                unit_price=Decimal("2.000"),
                line_total=Decimal("2.000"),
            )
        )
        db.commit()

        with (
            patch.object(auth, "verify_password", return_value=True),
            patch.object(auth, "hash_password", return_value="deleted-hash"),
        ):
            auth.delete_me(DeleteAccountIn(password="secret"), db, buyer)

        db.refresh(order)
        db.refresh(product)
        db.refresh(buyer)
        self.assertTrue(order.is_archived)
        self.assertIsNone(order.buyer_id)
        self.assertEqual(order.customer_name, "Deleted user")
        self.assertIsNone(order.customer_phone)
        self.assertIsNone(order.delivery_address)
        self.assertIsNone(order.delivery_latitude)
        self.assertIsNone(order.delivery_longitude)
        self.assertIsNone(order.note)
        self.assertEqual(product.available_quantity, Decimal("3.000"))
        self.assertFalse(buyer.is_active)

        with (
            patch.object(auth, "verify_password", return_value=True),
            patch.object(auth, "hash_password", return_value="deleted-hash"),
        ):
            auth.delete_me(DeleteAccountIn(password="secret"), db, seller)

        db.refresh(product)
        self.assertFalse(product.is_active)
        self.assertEqual(product.available_quantity, Decimal("3.000"))
        db.close()
        engine.dispose()

    def test_render_uploads_require_the_persistent_disk_mount(self):
        with patch.dict("os.environ", {"RENDER_SERVICE_ID": "service-id"}):
            with (
                patch.object(storage, "UPLOADS_DIR", Path("/var/data/uploads")),
                patch.object(storage.os.path, "ismount", return_value=False),
            ):
                self.assertFalse(storage.has_durable_upload_storage())

            with (
                patch.object(storage, "UPLOADS_DIR", Path("/var/data/uploads")),
                patch.object(storage.os.path, "ismount", return_value=True),
            ):
                self.assertTrue(storage.has_durable_upload_storage())


if __name__ == "__main__":
    unittest.main()

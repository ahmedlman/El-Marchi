import unittest
from types import SimpleNamespace
from unittest.mock import Mock, patch

from fastapi import HTTPException
from pydantic import ValidationError

from app.api.v1.endpoints import auth, orders, products
from app.core.security import DUMMY_HASH
from app.models.order import OrderStatus
from app.models.user import UserRole
from app.schemas.user import RegisterIn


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
                role=UserRole.ADMIN,
            )

    def test_wholesaler_registration_waits_for_approval(self):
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
        self.assertFalse(created_user.is_active)
        db.commit.assert_called_once()

    def test_pending_wholesaler_cannot_log_in(self):
        user = SimpleNamespace(
            id=42,
            phone="+21620123456",
            password_hash="stored-hash",
            role=UserRole.WHOLESALER,
            is_active=False,
        )
        query = Mock()
        query.filter.return_value.first.return_value = user
        db = Mock()
        db.query.return_value = query

        with patch.object(auth, "verify_password", return_value=True):
            with self.assertRaises(HTTPException) as error:
                auth.login(
                    SimpleNamespace(username="20 123 456", password="secret"),
                    db,
                )

        self.assertEqual(error.exception.status_code, 403)
        self.assertEqual(
            error.exception.detail,
            "wholesaler_pending_approval",
        )

    def test_admin_can_approve_wholesaler(self):
        user = SimpleNamespace(
            id=7,
            role=UserRole.WHOLESALER,
            is_active=False,
        )
        query = Mock()
        query.filter.return_value.with_for_update.return_value.first.return_value = user
        db = Mock()
        db.query.return_value = query

        result = auth.approve_wholesaler(
            user_id=7,
            db=db,
            _=SimpleNamespace(role=UserRole.ADMIN),
        )

        self.assertIs(result, user)
        self.assertTrue(user.is_active)
        db.commit.assert_called_once()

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


if __name__ == "__main__":
    unittest.main()

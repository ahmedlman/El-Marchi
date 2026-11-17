import unittest
from io import BytesIO

from fastapi import HTTPException, UploadFile
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from starlette.datastructures import Headers

from app.api.v1.endpoints import products
from app.db.base import Base
from app.models.product import Product
from app.models.product_image import ProductImage
from app.models.user import User, UserRole
from app.schemas.product import ProductCreate, ProductUpdate


PNG_IMAGE = b"\x89PNG\r\n\x1a\n" + b"test-image-data"


class ProductImageTests(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.engine = create_engine(
            "sqlite://",
            connect_args={"check_same_thread": False},
            poolclass=StaticPool,
        )
        Base.metadata.create_all(self.engine)
        self.session = sessionmaker(bind=self.engine)()
        self.wholesaler = User(
            full_name="Test Wholesaler",
            phone="+21620123456",
            password_hash="test-hash",
            role=UserRole.WHOLESALER,
        )
        self.session.add(self.wholesaler)
        self.session.commit()

    async def asyncTearDown(self):
        self.session.close()
        Base.metadata.drop_all(self.engine)
        self.engine.dispose()

    def _upload(self, data: bytes = PNG_IMAGE) -> UploadFile:
        return UploadFile(
            filename="tomate.png",
            file=BytesIO(data),
            headers=Headers({"content-type": "image/png"}),
        )

    def _create_product(self, image_url: str | None = None) -> Product:
        return products.create_product(
            ProductCreate(
                name="Tomate",
                category="vegetables",
                price_per_unit=4,
                available_quantity=10,
                city="Tunis",
                image_url=image_url,
            ),
            self.session,
            self.wholesaler,
        )

    async def test_uploaded_image_is_stored_in_database_and_served(self):
        upload_result = await products.upload_product_image(
            self._upload(),
            self.session,
            self.wholesaler,
        )
        image_id = upload_result["filename"]

        with self.assertRaises(HTTPException) as unavailable:
            products.get_product_image(image_id, self.session)
        self.assertEqual(unavailable.exception.status_code, 404)

        product = self._create_product(upload_result["image_url"])
        stored_image = self.session.get(ProductImage, image_id)
        response = products.get_product_image(image_id, self.session)

        self.assertEqual(product.image_url, upload_result["image_url"])
        self.assertEqual(stored_image.data, PNG_IMAGE)
        self.assertEqual(stored_image.product_id, product.id)
        self.assertEqual(response.body, PNG_IMAGE)
        self.assertEqual(response.media_type, "image/png")

    async def test_product_image_replacement_removes_old_database_blob(self):
        first_upload = await products.upload_product_image(
            self._upload(),
            self.session,
            self.wholesaler,
        )
        product = self._create_product(first_upload["image_url"])

        second_image = PNG_IMAGE + b"-replacement"
        second_upload = await products.upload_product_image(
            self._upload(second_image),
            self.session,
            self.wholesaler,
        )
        updated = products.update_product(
            product.id,
            ProductUpdate(image_url=second_upload["image_url"]),
            self.session,
            self.wholesaler,
        )

        self.assertEqual(updated.image_url, second_upload["image_url"])
        self.assertIsNone(self.session.get(ProductImage, first_upload["filename"]))
        self.assertEqual(
            self.session.get(ProductImage, second_upload["filename"]).product_id,
            product.id,
        )

    async def test_image_upload_rejects_files_over_five_megabytes(self):
        oversized_image = PNG_IMAGE + b"x" * (5 * 1024 * 1024)

        with self.assertRaises(HTTPException) as error:
            await products.upload_product_image(
                self._upload(oversized_image),
                self.session,
                self.wholesaler,
            )

        self.assertEqual(error.exception.status_code, 413)
        self.assertEqual(self.session.query(ProductImage).count(), 0)

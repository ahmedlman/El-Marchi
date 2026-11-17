"""store product images in the database

Revision ID: 72a6c4e1b5d9
Revises: c4f1a9e2d6b7
"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "72a6c4e1b5d9"
down_revision: Union[str, Sequence[str], None] = "c4f1a9e2d6b7"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_table(
        "product_images",
        sa.Column("id", sa.String(length=32), nullable=False),
        sa.Column("owner_id", sa.Integer(), nullable=False),
        sa.Column("product_id", sa.Integer(), nullable=True),
        sa.Column("content_type", sa.String(length=30), nullable=False),
        sa.Column("data", sa.LargeBinary(), nullable=False),
        sa.ForeignKeyConstraint(["owner_id"], ["users.id"], ondelete="CASCADE"),
        sa.ForeignKeyConstraint(["product_id"], ["products.id"], ondelete="CASCADE"),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("product_id", name="uq_product_images_product_id"),
    )
    op.create_index(
        op.f("ix_product_images_owner_id"),
        "product_images",
        ["owner_id"],
        unique=False,
    )


def downgrade() -> None:
    op.drop_index(op.f("ix_product_images_owner_id"), table_name="product_images")
    op.drop_table("product_images")

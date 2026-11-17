"""add indexes for large product and order lists

Revision ID: 6b8f1c2a9d47
Revises: 2f4a8c1d9e30
"""

from typing import Sequence, Union

from alembic import op


revision: str = "6b8f1c2a9d47"
down_revision: Union[str, Sequence[str], None] = "2f4a8c1d9e30"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.execute("CREATE EXTENSION IF NOT EXISTS pg_trgm")

    with op.get_context().autocommit_block():
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_products_active_id_desc ON products (id DESC) "
            "WHERE is_active IS TRUE"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_products_wholesaler_id_id_desc "
            "ON products (wholesaler_id, id DESC)"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_products_category_lower ON products (lower(category))"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_products_name_lower_prefix "
            "ON products (lower(name) text_pattern_ops)"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_products_city_lower_prefix "
            "ON products (lower(city) text_pattern_ops)"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_products_name_trgm ON products USING gin (name gin_trgm_ops)"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_products_city_trgm ON products USING gin (city gin_trgm_ops)"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_orders_buyer_id_id_desc ON orders (buyer_id, id DESC)"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_orders_wholesaler_id_id_desc "
            "ON orders (wholesaler_id, id DESC)"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_orders_wholesaler_status_total "
            "ON orders (wholesaler_id, status) INCLUDE (total_amount)"
        )
        op.execute(
            "CREATE INDEX CONCURRENTLY IF NOT EXISTS "
            "ix_users_pending_wholesalers_id ON users (id) "
            "WHERE role = 'WHOLESALER' AND is_active IS FALSE"
        )


def downgrade() -> None:
    with op.get_context().autocommit_block():
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_users_pending_wholesalers_id")
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_orders_wholesaler_status_total")
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_orders_wholesaler_id_id_desc")
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_orders_buyer_id_id_desc")
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_products_city_trgm")
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_products_name_trgm")
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_products_category_lower")
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_products_name_lower_prefix")
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_products_city_lower_prefix")
        op.execute(
            "DROP INDEX CONCURRENTLY IF EXISTS ix_products_wholesaler_id_id_desc"
        )
        op.execute("DROP INDEX CONCURRENTLY IF EXISTS ix_products_active_id_desc")

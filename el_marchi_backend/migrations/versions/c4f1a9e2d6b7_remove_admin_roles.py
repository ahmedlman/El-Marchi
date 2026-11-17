"""remove admin roles and their pending-wholesaler index

Revision ID: c4f1a9e2d6b7
Revises: e159b74a2c01
"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op


revision: str = "c4f1a9e2d6b7"
down_revision: Union[str, Sequence[str], None] = "e159b74a2c01"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


_CURRENT_ROLES = {"CLIENT", "WHOLESALER"}
_LEGACY_ROLES = _CURRENT_ROLES | {"ADMIN", "SUPER_ADMIN"}


def _role_labels() -> set[str]:
    result = op.get_bind().execute(
        sa.text(
            """
            SELECT enumlabel
            FROM pg_enum
            JOIN pg_type ON pg_type.oid = pg_enum.enumtypid
            WHERE pg_type.typname = 'user_role'
            """
        )
    )
    return set(result.scalars())


def upgrade() -> None:
    bind = op.get_bind()
    admin_count = bind.execute(
        sa.text(
            "SELECT count(*) FROM users "
            "WHERE role::text IN ('ADMIN', 'SUPER_ADMIN')"
        )
    ).scalar_one()
    if admin_count:
        raise RuntimeError(
            "Cannot remove admin roles while admin users still exist."
        )

    labels = _role_labels()
    if labels == _CURRENT_ROLES:
        pass
    elif labels == _LEGACY_ROLES:
        op.execute("ALTER TABLE users ALTER COLUMN role DROP DEFAULT")
        op.execute("ALTER TYPE user_role RENAME TO user_role_legacy")
        op.execute("CREATE TYPE user_role AS ENUM ('CLIENT', 'WHOLESALER')")
        op.execute(
            "ALTER TABLE users ALTER COLUMN role TYPE user_role "
            "USING role::text::user_role"
        )
        op.execute("DROP TYPE user_role_legacy")
    else:
        raise RuntimeError(f"Unexpected user_role enum labels: {sorted(labels)}")

    op.execute("DROP INDEX IF EXISTS ix_users_pending_wholesalers_id")


def downgrade() -> None:
    labels = _role_labels()
    if labels == _CURRENT_ROLES:
        op.execute("ALTER TABLE users ALTER COLUMN role DROP DEFAULT")
        op.execute("ALTER TYPE user_role RENAME TO user_role_current")
        op.execute(
            "CREATE TYPE user_role AS ENUM "
            "('CLIENT', 'WHOLESALER', 'ADMIN', 'SUPER_ADMIN')"
        )
        op.execute(
            "ALTER TABLE users ALTER COLUMN role TYPE user_role "
            "USING role::text::user_role"
        )
        op.execute("DROP TYPE user_role_current")
    elif labels != _LEGACY_ROLES:
        raise RuntimeError(f"Unexpected user_role enum labels: {sorted(labels)}")

    op.execute(
        "CREATE INDEX IF NOT EXISTS ix_users_pending_wholesalers_id "
        "ON users (id) WHERE role = 'WHOLESALER' AND is_active IS FALSE"
    )

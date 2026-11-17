"""archive orders when accounts are deleted

Revision ID: e159b74a2c01
Revises: 6b8f1c2a9d47
"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op


revision: str = "e159b74a2c01"
down_revision: Union[str, Sequence[str], None] = "6b8f1c2a9d47"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column(
        "orders",
        sa.Column(
            "is_archived",
            sa.Boolean(),
            server_default=sa.false(),
            nullable=False,
        ),
    )


def downgrade() -> None:
    op.drop_column("orders", "is_archived")

"""make email optional for phone-based registration

Revision ID: 2f4a8c1d9e30
Revises: 8d7327f92748
"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "2f4a8c1d9e30"
down_revision: Union[str, Sequence[str], None] = "8d7327f92748"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.alter_column(
        "users",
        "email",
        existing_type=sa.String(length=255),
        nullable=True,
    )


def downgrade() -> None:
    op.alter_column(
        "users",
        "email",
        existing_type=sa.String(length=255),
        nullable=False,
    )

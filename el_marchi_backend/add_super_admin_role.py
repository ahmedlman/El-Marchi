from sqlalchemy import text
from app.db.session import engine

with engine.begin() as db:
    db.execute(text("""
        ALTER TYPE user_role
        ADD VALUE IF NOT EXISTS 'SUPER_ADMIN'
    """))

print("SUPER_ADMIN role added successfully!")
from sqlalchemy import text
from app.db.session import engine

with engine.begin() as db:
    db.execute(text("""
        ALTER TABLE users
        ALTER COLUMN role DROP DEFAULT
    """))

    db.execute(text("""
        ALTER TABLE users
        ALTER COLUMN role TYPE user_role
        USING (
            CASE
                WHEN role::text = 'BUYER' THEN 'CLIENT'
                ELSE role::text
            END
        )::user_role
    """))

    db.execute(text("""
        ALTER TABLE users
        ALTER COLUMN role SET DEFAULT 'CLIENT'::user_role
    """))

print("SUCCESS: users.role now uses user_role")
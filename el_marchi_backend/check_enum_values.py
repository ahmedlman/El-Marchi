from sqlalchemy import text
from app.db.session import engine

with engine.connect() as db:
    result = db.execute(text("""
        SELECT t.typname, e.enumlabel
        FROM pg_type t
        JOIN pg_enum e ON e.enumtypid = t.oid
        WHERE t.typname IN ('user_role', 'userrole')
        ORDER BY t.typname, e.enumsortorder
    """))

    for row in result:
        print(f"{row[0]} -> {row[1]}")
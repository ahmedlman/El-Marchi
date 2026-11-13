from sqlalchemy import text
from app.db.session import engine

with engine.connect() as db:
    result = db.execute(text("""
        SELECT column_name, udt_name
        FROM information_schema.columns
        WHERE table_name = 'users'
          AND column_name = 'role'
    """))

    print("USERS ROLE COLUMN:")
    for row in result:
        print(row)

    result = db.execute(text("""
        SELECT t.typname
        FROM pg_type t
        JOIN pg_enum e ON e.enumtypid = t.oid
        GROUP BY t.typname
        ORDER BY t.typname
    """))

    print("DATABASE ENUM TYPES:")
    for row in result:
        print(row[0])
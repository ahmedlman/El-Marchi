from sqlalchemy import text
from app.db.session import engine

with engine.connect() as db:
    result = db.execute(
        text("""
            SELECT enumlabel
            FROM pg_enum
            WHERE enumtypid = 'user_role'::regtype
            ORDER BY enumsortorder
        """)
    )

    print("LOCAL DATABASE ROLES:")
    for row in result:
        print(row[0])
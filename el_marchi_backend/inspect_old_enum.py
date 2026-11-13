from sqlalchemy import text
from app.db.session import engine

with engine.connect() as db:
    print("COLUMNS USING userrole:")

    result = db.execute(text("""
        SELECT table_name, column_name
        FROM information_schema.columns
        WHERE udt_name = 'userrole'
        ORDER BY table_name, column_name
    """))

    for row in result:
        print(row)

    print("\nUSERS BY ROLE:")

    result = db.execute(text("""
        SELECT role::text, COUNT(*)
        FROM users
        GROUP BY role
        ORDER BY role::text
    """))

    for row in result:
        print(row)
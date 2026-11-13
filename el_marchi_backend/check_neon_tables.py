from sqlalchemy import create_engine, text
from app.core.config import settings

engine = create_engine(settings.database_url)

try:
    with engine.connect() as connection:
        result = connection.execute(
            text("""
                SELECT tablename
                FROM pg_tables
                WHERE schemaname = 'public'
                ORDER BY tablename
            """)
        )

        tables = result.fetchall()

        print("NEON TABLES:")
        for table in tables:
            print("-", table[0])

        if not tables:
            print("NEON DATABASE IS EMPTY!")

finally:
    engine.dispose()
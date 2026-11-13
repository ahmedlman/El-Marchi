
from sqlalchemy import create_engine, text
from app.core.config import settings

engine = create_engine(settings.database_url, pool_pre_ping=True)

try:
    with engine.connect() as connection:
        result = connection.execute(text("SELECT version()"))
        print("NEON CONNECTION SUCCESS!")
        print(result.scalar())
except Exception as error:
    print("NEON CONNECTION FAILED!")
    print(type(error).__name__, error)
finally:
    engine.dispose()

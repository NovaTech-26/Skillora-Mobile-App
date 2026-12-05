"""Initialize a clean Skillora SQLite database schema without sample user data.

Usage:
    python init_db.py
"""

from backend.app import models  # noqa: F401 - register ORM tables on Base
from backend.app.database import ensure_schema_updates, engine
from backend.app.database_base import Base


def initialize_database() -> None:
    Base.metadata.create_all(bind=engine)
    ensure_schema_updates(engine)


if __name__ == "__main__":
    initialize_database()
    print("Skillora database schema initialized successfully.")

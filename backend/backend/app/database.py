import os
from pathlib import Path
from sqlalchemy import create_engine, event, text
from sqlalchemy.orm import sessionmaker
from .database_base import Base

_BASE_DIR = Path(__file__).resolve().parents[2]
SQLALCHEMY_DATABASE_URL = (
    os.getenv("DATABASE_URL")
    or f"sqlite:///{(_BASE_DIR / 'Skillora.db').as_posix()}"
)

_connect_args = (
    {"check_same_thread": False}
    if SQLALCHEMY_DATABASE_URL.startswith("sqlite")
    else {}
)

engine = create_engine(SQLALCHEMY_DATABASE_URL, connect_args=_connect_args)

if SQLALCHEMY_DATABASE_URL.startswith("sqlite"):
    @event.listens_for(engine, "connect")
    def set_sqlite_pragma(dbapi_connection, connection_record):
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.close()

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def ensure_schema_updates(target_engine=engine):
    """Safely add new nullable columns to existing SQLite tables without data loss."""
    with target_engine.begin() as conn:
        cols = {
            row[1]
            for row in conn.execute(text('PRAGMA table_info("Students_profiles")')).fetchall()
        }
        if cols and "profile_picture" not in cols:
            conn.execute(
                text('ALTER TABLE "Students_profiles" ADD COLUMN "profile_picture" TEXT')
            )


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker

from backend.app.database import get_db
from backend.app.database_base import Base
from backend.app.main import app
from backend.app import models  # noqa: F401 - ensures all tables register on Base
from backend.app.services import file_service


@pytest.fixture
def db_session(tmp_path):
    """Provide an isolated temporary SQLite database for each test."""
    db_path = tmp_path / "test_skillora.db"
    test_engine = create_engine(
        f"sqlite:///{db_path.as_posix()}",
        connect_args={"check_same_thread": False},
    )

    @event.listens_for(test_engine, "connect")
    def _set_sqlite_pragma(dbapi_connection, connection_record):
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.close()

    Base.metadata.create_all(bind=test_engine)
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=test_engine)

    def override_get_db():
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    session = TestingSessionLocal()
    try:
        yield session
    finally:
        session.close()
        app.dependency_overrides.clear()
        test_engine.dispose()


@pytest.fixture
def client(db_session, tmp_path, monkeypatch):
    """FastAPI TestClient backed by isolated DB and isolated upload folders."""
    upload_dir = tmp_path / "uploads" / "resumes"
    avatar_dir = tmp_path / "uploads" / "avatars"
    upload_dir.mkdir(parents=True, exist_ok=True)
    avatar_dir.mkdir(parents=True, exist_ok=True)
    monkeypatch.setattr(file_service, "UPLOAD_DIR", str(upload_dir))
    monkeypatch.setattr(file_service, "AVATAR_DIR", str(avatar_dir))
    with TestClient(app) as test_client:
        yield test_client

# Skillora Mobile Application

Skillora is a career readiness, skill-gap audit, learning roadmap, and interview practice mobile application built with a **Flutter** frontend and a **FastAPI + SQLite** backend.

---

## 1. Project Overview

The Skillora mobile platform supports:
- **User Registration & Login** with bcrypt password hashing and automatic HS256 JWT issuance.
- **Authenticated Profile Management** (`full_name`, `college`, `degree`, `branch`, `graduation_year`, `skills`) stored in SQLite and cached in secure device storage.
- **Profile Picture Upload & Serving** (`JPG`, `PNG`, `WEBP` up to 5 MB) from the Android gallery.
- **Resume Upload** (`PDF` and `DOCX` up to 10 MB) using authenticated `multipart/form-data` requests alongside local skill-gap audit calibration, learning roadmaps, and mock interview practice.

---

## 2. Technology Stack

- **Mobile Frontend:** Flutter / Dart (`http`, `flutter_secure_storage`, `shared_preferences`, `file_picker`)
- **Backend API:** Python 3.11+, FastAPI, Uvicorn, Pydantic v2, SQLAlchemy 2.0
- **Authentication:** `passlib[bcrypt]` password hashing, `python-jose[cryptography]` JWT Bearer tokens
- **Database:** SQLite (`Skillora.db`)

---

## 3. Folder Structure

```text
Skillora-Mobile-Complete/
├── frontend/
│   ├── android/                 # Android Gradle project, permissions, manifest
│   ├── lib/                     # Flutter application source code
│   │   ├── data/                # Role benchmarks and sample track data
│   │   ├── models/              # State and profile data models
│   │   ├── screens/             # Landing, Discover, Audit, Roadmap, Interview views
│   │   ├── services/            # REST API client (skillora_api_service.dart)
│   │   ├── theme/               # App theme tokens
│   │   ├── utils/               # Analyzer and platform file/storage helpers
│   │   ├── widgets/             # Auth dialog, profile/resume modals, shell
│   │   ├── app.dart
│   │   └── main.dart
│   ├── src/assets/images/       # Bundled image assets referenced in pubspec.yaml
│   ├── test/                    # Flutter widget and API integration tests
│   ├── web/                     # Flutter web entrypoint assets
│   ├── analysis_options.yaml
│   ├── PHONE_SETUP.txt
│   ├── pubspec.lock
│   └── pubspec.yaml
├── backend/
│   ├── backend/
│   │   ├── app/
│   │   │   ├── services/        # File upload validation & resume parser helpers
│   │   │   ├── auth.py          # Password hashing & JWT creation/verification
│   │   │   ├── database.py      # SQLAlchemy engine, PRAGMA foreign_keys, schema check
│   │   │   ├── database_base.py # SQLAlchemy declarative Base
│   │   │   ├── dependencies.py  # OAuth2 Bearer JWT dependency
│   │   │   ├── main.py          # FastAPI routes and CORS configuration
│   │   │   ├── models.py        # SQLite ORM models
│   │   │   └── schemas.py       # Pydantic request/response schemas
│   │   └── tests/               # Pytest suite with isolated temp DB fixtures
│   ├── .env.example
│   ├── init_db.py               # Safe schema-only SQLite initializer
│   └── requirements.txt
├── .gitignore
└── README.md
```

---

## 4. Frontend Installation Instructions

From `Skillora-Mobile-Complete/frontend`:

```powershell
flutter pub get
flutter analyze
```

To build a release Android APK:

```powershell
flutter build apk --release
```

The generated APK will be output to `frontend/build/app/outputs/flutter-apk/app-release.apk`.

---

## 5. Backend Installation Instructions

From `Skillora-Mobile-Complete/backend`:

1. Create and activate a Python virtual environment:
   ```powershell
   python -m venv .venv
   .\.venv\Scripts\Activate.ps1
   ```
2. Install dependencies:
   ```powershell
   pip install -r requirements.txt
   ```
3. Configure environment variables (optional for local dev, required for production):
   ```powershell
   Copy-Item .env.example .env
   ```
   Edit `.env` and set a strong `SECRET_KEY`.

---

## 6. Backend Startup Command

From `Skillora-Mobile-Complete/backend`:

- **Local machine only:**
  ```powershell
  uvicorn backend.app.main:app --reload
  ```
- **Physical Android phone on the same Wi-Fi network:**
  ```powershell
  uvicorn backend.app.main:app --host 0.0.0.0 --port 8000 --reload
  ```

API interactive documentation is available at `http://localhost:8000/docs` and health check at `GET /api/health`.

---

## 7. Database Location and Configuration

- By default, `backend/backend/app/database.py` looks for `Skillora.db` in `Skillora-Mobile-Complete/backend/Skillora.db`, or uses the `DATABASE_URL` environment variable if configured.
- **Why `Skillora.db` is not committed in this organized folder:** The original `Skillora.db` contains existing user records and password hashes, so it was excluded from this GitHub-ready copy for privacy and security.
- **To use your existing local database:** Copy `Skillora.db` (and `uploads/` if needed) locally into `Skillora-Mobile-Complete/backend/` (both `*.db` and `uploads/` are ignored by `.gitignore`).
- **To initialize a clean local database:** Run once from `Skillora-Mobile-Complete/backend`:
  ```powershell
  python init_db.py
  ```

---

## 8. API Connection Instructions

- The Flutter API base URL is configured in `frontend/lib/services/skillora_api_service.dart`:
  ```dart
  const String skilloraApiBaseUrl = 'http://192.168.1.5:8000';
  ```
- **Local phone testing:** Ensure your laptop and phone are on the same **Private** Wi-Fi network, confirm your laptop's IPv4 address via `ipconfig`, allow Python/port `8000` through Windows Firewall, and keep `skilloraApiBaseUrl` matching `http://<YOUR_IPV4>:8000`.
- **Changing the API URL for deployment:** Update `skilloraApiBaseUrl` in `frontend/lib/services/skillora_api_service.dart` to your deployed HTTPS backend URL (for example `https://api.yourdomain.com`) before rebuilding the APK/AAB, or pass a custom `baseUrl` into `SkilloraApiService(baseUrl: ...)`.

### Implemented REST Endpoints
- `GET /api/health` — Health check
- `POST /api/auth/register` — Public user registration (`full_name`, `email`, `password`)
- `POST /api/auth/token` — Public email/password login returning JWT (`access_token`, `token_type`, `user_id`, `full_name`, `email`)
- `GET /api/auth/me` — Authenticated current user details
- `GET /api/profile/{user_id}` — Authenticated owner-only profile fetch
- `PUT /api/profile/{user_id}` — Authenticated owner-only profile update
- `POST /api/profile/{user_id}/picture` — Authenticated multipart image upload (`file`)
- `GET /api/profile/{user_id}/picture/{filename}` — Serve uploaded profile picture
- `POST /api/resumes/upload` — Authenticated multipart PDF/DOCX upload (`file`)
- `GET /api/resumes`, `GET /api/resumes/{resume_id}`, `DELETE /api/resumes/{resume_id}` — Authenticated resume management

---

## 9. Important Notes for Future Deployment

- **JWT Secret:** Always set a strong, persistent `SECRET_KEY` in production environment variables (without it, the backend generates an ephemeral per-process key and tokens invalidate on restart).
- **HTTPS:** Switch `skilloraApiBaseUrl` to `https://...` and remove/restrict `android:usesCleartextTraffic="true"` in `frontend/android/app/src/main/AndroidManifest.xml` for production store releases.
- **CORS:** Set `CORS_ORIGINS` in the backend `.env` to your specific allowed web origins instead of `*`.
- **Persistent Storage:** On cloud hosts with ephemeral disks, configure persistent volume storage (or object storage) for `Skillora.db` and `uploads/`, or migrate `DATABASE_URL` to managed PostgreSQL.
- **Android Release Signing:** Configure a production keystore in `frontend/android/app/build.gradle.kts` instead of debug signing before publishing to Google Play.

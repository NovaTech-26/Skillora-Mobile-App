import os
from fastapi import Depends, FastAPI, File, HTTPException, Request, UploadFile, status
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse, JSONResponse
from sqlalchemy import func
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from . import auth, models, schemas
from .database import ensure_schema_updates, get_db
from .dependencies import get_current_user
from .services import file_service
from .services.file_service import delete_file, save_profile_picture, save_upload_file

ensure_schema_updates()

app = FastAPI(title="Skillora API")

# Configure CORS
_raw_origins = os.getenv("CORS_ORIGINS", "*").strip()
_cors_origins = [o.strip() for o in _raw_origins.split(",") if o.strip()] or ["*"]
app.add_middleware(
    CORSMiddleware,
    allow_origins=_cors_origins,
    allow_credentials="*" not in _cors_origins,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    messages = []
    for err in exc.errors():
        loc = ".".join(str(part) for part in err.get("loc", []) if part != "body")
        msg = err.get("msg", "Invalid input")
        messages.append(f"{loc}: {msg}" if loc else msg)
    return JSONResponse(
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        content={"detail": "; ".join(messages) or "Invalid request data"},
    )


def _get_or_create_profile(user_id: int, db: Session) -> models.StudentProfile:
    profile = (
        db.query(models.StudentProfile)
        .filter(models.StudentProfile.user_id == user_id)
        .first()
    )
    if not profile:
        profile = models.StudentProfile(user_id=user_id)
        db.add(profile)
        db.commit()
        db.refresh(profile)
    return profile


@app.get("/api/health")
async def health_check():
    return {"status": "ok"}


@app.get("/api/auth/me", response_model=schemas.UserResponse)
def get_current_user_details(current_user: models.User = Depends(get_current_user)):
    return current_user


# 1. User Registration (Public)
@app.post("/api/auth/register", response_model=schemas.UserResponse, status_code=status.HTTP_201_CREATED)
def register_user(user_data: schemas.UserCreate, db: Session = Depends(get_db)):
    existing_user = (
        db.query(models.User)
        .filter(func.lower(models.User.email) == user_data.email)
        .first()
    )
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already registered",
        )

    hashed_pwd = auth.hash_password(user_data.password)
    new_user = models.User(
        full_name=user_data.full_name,
        email=user_data.email,
        password_hash=hashed_pwd,
    )
    try:
        db.add(new_user)
        db.flush()
        db.add(models.StudentProfile(user_id=new_user.user_id))
        db.commit()
        db.refresh(new_user)
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already registered",
        )

    return new_user


# 2. User Login - Returns JWT Token automatically (Public)
@app.post("/api/auth/token", response_model=schemas.Token)
def login_user(user_data: schemas.UserLogin, db: Session = Depends(get_db)):
    user = (
        db.query(models.User)
        .filter(func.lower(models.User.email) == user_data.email)
        .first()
    )
    if not user or not auth.verify_password(user_data.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )

    access_token = auth.create_access_token(
        data={"sub": user.email, "user_id": user.user_id}
    )
    return {
        "access_token": access_token,
        "token_type": "bearer",
        "user_id": user.user_id,
        "full_name": user.full_name,
        "email": user.email,
    }


def _serialize_profile(
    profile: models.StudentProfile, user: models.User
) -> schemas.StudentProfileResponse:
    picture_url = (
        f"/api/profile/{user.user_id}/picture/{os.path.basename(profile.profile_picture)}"
        if profile.profile_picture
        else None
    )
    return schemas.StudentProfileResponse(
        Profile_id=profile.Profile_id,
        user_id=profile.user_id,
        full_name=user.full_name,
        college=profile.college,
        degree=profile.degree,
        branch=profile.branch,
        graduation_year=profile.graduation_year,
        skills=profile.skills,
        profile_picture=picture_url,
    )


# 3. Get Student Profile by user_id (Authenticated + Ownership verified)
@app.get("/api/profile/{user_id}", response_model=schemas.StudentProfileResponse)
def get_profile(
    user_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current_user.user_id != user_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to access another user's profile",
        )
    profile = _get_or_create_profile(user_id, db)
    return _serialize_profile(profile, current_user)


# 4. Update Student Profile by user_id (Authenticated + Ownership verified)
@app.put("/api/profile/{user_id}", response_model=schemas.StudentProfileResponse)
def update_profile(
    user_id: int,
    profile_update: schemas.StudentProfileUpdate,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current_user.user_id != user_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to modify another user's profile",
        )

    profile = _get_or_create_profile(user_id, db)
    updates = profile_update.model_dump(exclude_unset=True)
    new_full_name = updates.pop("full_name", None)
    if new_full_name is not None:
        current_user.full_name = new_full_name

    for key, value in updates.items():
        setattr(profile, key, value)

    db.commit()
    db.refresh(profile)
    db.refresh(current_user)
    return _serialize_profile(profile, current_user)


# 4b. Upload Profile Picture (Authenticated + Ownership verified)
@app.post("/api/profile/{user_id}/picture", response_model=schemas.StudentProfileResponse)
def upload_profile_picture(
    user_id: int,
    file: UploadFile = File(...),
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current_user.user_id != user_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to modify another user's profile picture",
        )

    profile = _get_or_create_profile(user_id, db)
    old_filename = profile.profile_picture
    unique_filename, new_file_path = save_profile_picture(file)

    try:
        profile.profile_picture = unique_filename
        db.commit()
        db.refresh(profile)
    except Exception:
        db.rollback()
        delete_file(new_file_path)
        raise

    if old_filename and old_filename != unique_filename:
        delete_file(os.path.join(file_service.AVATAR_DIR, os.path.basename(old_filename)))

    return _serialize_profile(profile, current_user)


# 4c. Serve Profile Picture
@app.get("/api/profile/{user_id}/picture/{filename}")
def get_profile_picture(
    user_id: int,
    filename: str,
    db: Session = Depends(get_db),
):
    safe_filename = os.path.basename(filename)
    profile = (
        db.query(models.StudentProfile)
        .filter(models.StudentProfile.user_id == user_id)
        .first()
    )
    if not profile or not profile.profile_picture or os.path.basename(profile.profile_picture) != safe_filename:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Profile picture not found",
        )
    avatar_path = os.path.join(file_service.AVATAR_DIR, safe_filename)
    if not os.path.exists(avatar_path):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Profile picture file not found",
        )
    return FileResponse(avatar_path)


# 5. Upload Resume (Authenticated)
@app.post("/api/resumes/upload", response_model=schemas.ResumeResponse, status_code=status.HTTP_201_CREATED)
def upload_resume(
    file: UploadFile = File(...),
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    original_filename, file_path, file_type = save_upload_file(file)

    new_resume = models.Resume(
        user_id=current_user.user_id,
        file_name=original_filename,
        file_path=file_path,
        file_type=file_type,
    )
    try:
        db.add(new_resume)
        db.commit()
        db.refresh(new_resume)
    except Exception:
        db.rollback()
        delete_file(file_path)
        raise

    return new_resume


# 6. List User's Resumes (Authenticated)
@app.get("/api/resumes", response_model=list[schemas.ResumeResponse])
def list_resumes(
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    return (
        db.query(models.Resume)
        .filter(models.Resume.user_id == current_user.user_id)
        .all()
    )


# 7. Get Single Resume (Authenticated + Ownership verified)
@app.get("/api/resumes/{resume_id}", response_model=schemas.ResumeResponse)
def get_resume(
    resume_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    resume = (
        db.query(models.Resume)
        .filter(
            models.Resume.resume_id == resume_id,
            models.Resume.user_id == current_user.user_id,
        )
        .first()
    )
    if not resume:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Resume not found",
        )
    return resume


# 8. Delete Resume (Authenticated + Ownership verified + file cleanup)
@app.delete("/api/resumes/{resume_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_resume(
    resume_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    resume = (
        db.query(models.Resume)
        .filter(
            models.Resume.resume_id == resume_id,
            models.Resume.user_id == current_user.user_id,
        )
        .first()
    )
    if not resume:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Resume not found",
        )

    file_path = resume.file_path
    db.delete(resume)
    db.commit()
    delete_file(file_path)

    return None

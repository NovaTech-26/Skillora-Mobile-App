import os
import uuid
from pathlib import Path
from fastapi import HTTPException, UploadFile, status

_BASE_DIR = Path(__file__).resolve().parents[3]
UPLOAD_DIR = os.getenv("UPLOAD_DIR") or str(_BASE_DIR / "uploads" / "resumes")
AVATAR_DIR = os.getenv("AVATAR_DIR") or str(_BASE_DIR / "uploads" / "avatars")
os.makedirs(UPLOAD_DIR, exist_ok=True)
os.makedirs(AVATAR_DIR, exist_ok=True)

ALLOWED_EXTENSIONS = {".pdf", ".docx"}
ALLOWED_MIME_TYPES = {
    "application/pdf",
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
    "application/octet-stream",
}
MAX_FILE_SIZE = 10 * 1024 * 1024  # 10 MB

ALLOWED_IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
ALLOWED_IMAGE_MIME_TYPES = {
    "image/jpeg",
    "image/jpg",
    "image/png",
    "image/webp",
    "application/octet-stream",
}
MAX_IMAGE_SIZE = 5 * 1024 * 1024  # 5 MB
_CHUNK_SIZE = 64 * 1024


def _is_valid_signature(ext: str, contents: bytes) -> bool:
    if ext == ".pdf":
        return b"%PDF-" in contents[:1024]
    if ext == ".docx":
        return contents.startswith(b"PK\x03\x04")
    return False


def _is_valid_image_signature(ext: str, contents: bytes) -> bool:
    if ext in {".jpg", ".jpeg"}:
        return contents.startswith(b"\xff\xd8\xff")
    if ext == ".png":
        return contents.startswith(b"\x89PNG\r\n\x1a\n")
    if ext == ".webp":
        return len(contents) >= 12 and contents[:4] == b"RIFF" and contents[8:12] == b"WEBP"
    return False


def _read_bounded(file: UploadFile, max_size: int, size_error: str) -> bytes:
    chunks: list[bytes] = []
    total_size = 0
    while True:
        chunk = file.file.read(_CHUNK_SIZE)
        if not chunk:
            break
        total_size += len(chunk)
        if total_size > max_size:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=size_error,
            )
        chunks.append(chunk)
    if total_size == 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Uploaded file is empty.",
        )
    return b"".join(chunks)


def save_profile_picture(file: UploadFile) -> tuple[str, str]:
    safe_name = os.path.basename((file.filename or "").strip())
    if not safe_name:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Missing image filename.",
        )
    ext = os.path.splitext(safe_name)[1].lower()
    if ext not in ALLOWED_IMAGE_EXTENSIONS:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid image type. Only JPG, PNG, and WEBP images are allowed.",
        )

    content_type = (file.content_type or "").split(";")[0].strip().lower()
    if content_type and content_type not in ALLOWED_IMAGE_MIME_TYPES:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid MIME type. Only JPG, PNG, and WEBP images are accepted.",
        )

    contents = _read_bounded(
        file, MAX_IMAGE_SIZE, "Profile picture size exceeds the 5 MB limit."
    )
    if not _is_valid_image_signature(ext, contents):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="File contents do not match a valid JPG, PNG, or WEBP image.",
        )

    os.makedirs(AVATAR_DIR, exist_ok=True)
    unique_filename = f"{uuid.uuid4()}{ext}"
    file_path = os.path.join(AVATAR_DIR, unique_filename)
    with open(file_path, "wb") as buffer:
        buffer.write(contents)
    return unique_filename, file_path


def save_upload_file(file: UploadFile) -> tuple[str, str, str]:
    safe_original_name = os.path.basename((file.filename or "").strip())
    if not safe_original_name:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Missing filename.",
        )

    # 1. Validate Extension
    ext = os.path.splitext(safe_original_name)[1].lower()
    if ext not in ALLOWED_EXTENSIONS:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid file type. Only PDF and DOCX files are allowed.",
        )

    # 2. Validate Content Type (reject explicitly incompatible MIME types)
    content_type = (file.content_type or "").split(";")[0].strip().lower()
    if content_type and content_type not in ALLOWED_MIME_TYPES:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid MIME type. Only PDF and DOCX documents are accepted.",
        )

    # 3. Read in bounded chunks to enforce size limit safely
    chunks: list[bytes] = []
    total_size = 0
    while True:
        chunk = file.file.read(_CHUNK_SIZE)
        if not chunk:
            break
        total_size += len(chunk)
        if total_size > MAX_FILE_SIZE:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="File size exceeds the 10 MB limit.",
            )
        chunks.append(chunk)

    if total_size == 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Uploaded file is empty.",
        )

    contents = b"".join(chunks)

    # 4. Validate magic bytes so disguised files (including octet-stream) are rejected
    if not _is_valid_signature(ext, contents):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="File contents do not match a valid PDF or DOCX document.",
        )

    # 5. Generate safe unique filename to prevent path traversal & name collisions
    os.makedirs(UPLOAD_DIR, exist_ok=True)
    unique_filename = f"{uuid.uuid4()}{ext}"
    file_path = os.path.join(UPLOAD_DIR, unique_filename)

    with open(file_path, "wb") as buffer:
        buffer.write(contents)

    return safe_original_name, file_path, ext.lstrip(".")


def delete_file(file_path: str):
    if file_path and os.path.exists(file_path):
        try:
            os.remove(file_path)
        except Exception:
            pass


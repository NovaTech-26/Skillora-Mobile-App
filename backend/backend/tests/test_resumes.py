import io
import os
import pytest


@pytest.fixture
def test_user(client):
    """Create a test user in isolated test DB and return token and user_id."""
    email = "resumetest@example.com"
    password = "testpassword123"

    reg = client.post(
        "/api/auth/register",
        json={
            "email": email,
            "full_name": "Resume Test User",
            "password": password,
        },
    )
    assert reg.status_code == 201
    user_id = reg.json()["user_id"]

    login = client.post(
        "/api/auth/token",
        json={"email": email, "password": password},
    )
    assert login.status_code == 200
    token = login.json()["access_token"]

    return {"token": token, "user_id": user_id}


@pytest.fixture
def auth_headers(test_user):
    return {"Authorization": f"Bearer {test_user['token']}"}


# PDF test file (minimal valid PDF)
PDF_CONTENT = (
    b"%PDF-1.4\n1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n"
    b"2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n"
    b"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] >>\nendobj\n"
    b"xref\n0 4\n0000000000 65535 f \n0000000009 00000 n \n"
    b"0000000058 00000 n \n0000000115 00000 n \ntrailer\n"
    b"<< /Size 4 /Root 1 0 R >>\nstartxref\n193\n%%EOF"
)

# DOCX test file (minimal ZIP header)
DOCX_CONTENT = b"PK\x03\x04\x14\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00"

# Invalid file content
TXT_CONTENT = b"This is a text file, not a resume."


class TestResumeUpload:
    def test_upload_valid_pdf(self, client, auth_headers, test_user):
        files = {"file": ("test_resume.pdf", io.BytesIO(PDF_CONTENT), "application/pdf")}
        response = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        assert response.status_code == 201
        data = response.json()
        assert data["file_name"] == "test_resume.pdf"
        assert data["file_type"] == "pdf"
        assert data["user_id"] == test_user["user_id"]
        assert "resume_id" in data
        assert "uploaded_at" in data
        assert "file_path" not in data

    def test_upload_valid_docx(self, client, auth_headers):
        files = {
            "file": (
                "resume.docx",
                io.BytesIO(DOCX_CONTENT),
                "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
            )
        }
        response = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        assert response.status_code == 201
        data = response.json()
        assert data["file_name"] == "resume.docx"
        assert data["file_type"] == "docx"

    def test_upload_flutter_octet_stream_pdf_and_docx(self, client, auth_headers):
        # Dart http.MultipartFile.fromBytes defaults to application/octet-stream
        pdf_files = {"file": ("mobile_resume.pdf", io.BytesIO(PDF_CONTENT), "application/octet-stream")}
        res_pdf = client.post("/api/resumes/upload", files=pdf_files, headers=auth_headers)
        assert res_pdf.status_code == 201
        assert res_pdf.json()["file_name"] == "mobile_resume.pdf"

        docx_files = {"file": ("mobile_resume.docx", io.BytesIO(DOCX_CONTENT), "application/octet-stream")}
        res_docx = client.post("/api/resumes/upload", files=docx_files, headers=auth_headers)
        assert res_docx.status_code == 201
        assert res_docx.json()["file_name"] == "mobile_resume.docx"

    def test_upload_disguised_pdf_rejected(self, client, auth_headers):
        files = {"file": ("fake.pdf", io.BytesIO(TXT_CONTENT), "application/octet-stream")}
        response = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        assert response.status_code == 400

    def test_upload_path_traversal_sanitized(self, client, auth_headers):
        files = {"file": ("../../evil.pdf", io.BytesIO(PDF_CONTENT), "application/pdf")}
        response = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        assert response.status_code == 201
        assert response.json()["file_name"] == "evil.pdf"

    def test_upload_invalid_extension_txt(self, client, auth_headers):
        files = {"file": ("resume.txt", io.BytesIO(TXT_CONTENT), "text/plain")}
        response = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        assert response.status_code == 400
        assert "Invalid file type" in response.json()["detail"]

    def test_upload_invalid_mime_type(self, client, auth_headers):
        files = {"file": ("fake.pdf", io.BytesIO(TXT_CONTENT), "text/plain")}
        response = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        assert response.status_code == 400

    def test_upload_empty_file(self, client, auth_headers):
        files = {"file": ("empty.pdf", io.BytesIO(b""), "application/pdf")}
        response = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        assert response.status_code == 400
        assert "empty" in response.json()["detail"].lower()

    def test_upload_exceeds_size_limit(self, client, auth_headers):
        large_content = b"x" * (11 * 1024 * 1024)
        files = {"file": ("large.pdf", io.BytesIO(large_content), "application/pdf")}
        response = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        assert response.status_code == 400
        assert "size" in response.json()["detail"].lower()

    def test_upload_unauthorized(self, client):
        files = {"file": ("test.pdf", io.BytesIO(PDF_CONTENT), "application/pdf")}
        response = client.post("/api/resumes/upload", files=files)
        assert response.status_code == 401


class TestResumeList:
    def test_list_resumes_empty(self, client, auth_headers):
        response = client.get("/api/resumes", headers=auth_headers)
        assert response.status_code == 200
        assert response.json() == []

    def test_list_resumes_after_upload(self, client, auth_headers):
        files1 = {"file": ("resume1.pdf", io.BytesIO(PDF_CONTENT), "application/pdf")}
        files2 = {"file": ("resume2.pdf", io.BytesIO(PDF_CONTENT), "application/pdf")}
        client.post("/api/resumes/upload", files=files1, headers=auth_headers)
        client.post("/api/resumes/upload", files=files2, headers=auth_headers)

        response = client.get("/api/resumes", headers=auth_headers)
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 2
        assert {item["file_name"] for item in data} == {"resume1.pdf", "resume2.pdf"}

    def test_list_unauthorized(self, client):
        response = client.get("/api/resumes")
        assert response.status_code == 401


class TestResumeGet:
    def test_get_resume_success(self, client, auth_headers):
        files = {"file": ("my_resume.pdf", io.BytesIO(PDF_CONTENT), "application/pdf")}
        upload_res = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        resume_id = upload_res.json()["resume_id"]

        response = client.get(f"/api/resumes/{resume_id}", headers=auth_headers)
        assert response.status_code == 200
        data = response.json()
        assert data["resume_id"] == resume_id
        assert data["file_name"] == "my_resume.pdf"

    def test_get_resume_not_found(self, client, auth_headers):
        response = client.get("/api/resumes/99999", headers=auth_headers)
        assert response.status_code == 404

    def test_get_resume_cross_user_access_denied(self, client, auth_headers):
        files = {"file": ("user1.pdf", io.BytesIO(PDF_CONTENT), "application/pdf")}
        upload_res = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        resume_id = upload_res.json()["resume_id"]

        email2 = "user2@example.com"
        password2 = "password123"
        client.post(
            "/api/auth/register",
            json={"email": email2, "full_name": "User2", "password": password2},
        )
        login2 = client.post(
            "/api/auth/token",
            json={"email": email2, "password": password2},
        )
        headers2 = {"Authorization": f"Bearer {login2.json()['access_token']}"}

        response = client.get(f"/api/resumes/{resume_id}", headers=headers2)
        assert response.status_code == 404

    def test_get_unauthorized(self, client):
        response = client.get("/api/resumes/1")
        assert response.status_code == 401


class TestResumeDelete:
    def test_delete_resume_success(self, client, auth_headers, db_session):
        from backend.app import models

        files = {"file": ("to_delete.pdf", io.BytesIO(PDF_CONTENT), "application/pdf")}
        upload_res = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        resume_id = upload_res.json()["resume_id"]

        stored = db_session.query(models.Resume).filter(models.Resume.resume_id == resume_id).first()
        assert stored is not None and os.path.exists(stored.file_path)
        stored_path = stored.file_path

        response = client.delete(f"/api/resumes/{resume_id}", headers=auth_headers)
        assert response.status_code == 204
        assert not os.path.exists(stored_path)

        get_res = client.get(f"/api/resumes/{resume_id}", headers=auth_headers)
        assert get_res.status_code == 404

    def test_delete_resume_not_found(self, client, auth_headers):
        response = client.delete("/api/resumes/99999", headers=auth_headers)
        assert response.status_code == 404

    def test_delete_cross_user_denied(self, client, auth_headers):
        files = {"file": ("user1_del.pdf", io.BytesIO(PDF_CONTENT), "application/pdf")}
        upload_res = client.post("/api/resumes/upload", files=files, headers=auth_headers)
        resume_id = upload_res.json()["resume_id"]

        email2 = "user2del@example.com"
        password2 = "password123"
        client.post(
            "/api/auth/register",
            json={"email": email2, "full_name": "User2", "password": password2},
        )
        login2 = client.post(
            "/api/auth/token",
            json={"email": email2, "password": password2},
        )
        headers2 = {"Authorization": f"Bearer {login2.json()['access_token']}"}

        response = client.delete(f"/api/resumes/{resume_id}", headers=headers2)
        assert response.status_code == 404

    def test_delete_unauthorized(self, client):
        response = client.delete("/api/resumes/1")
        assert response.status_code == 401

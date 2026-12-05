from backend.app import auth, models


def test_health_check(client):
    response = client.get("/api/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_user_registration_login_and_profile_flow(client, db_session):
    email = "teststudent@example.com"
    password = "securepassword123"

    # Register (public - no token needed)
    response = client.post(
        "/api/auth/register",
        json={
            "email": "TestStudent@Example.com",
            "full_name": "Test Student",
            "password": password,
        },
    )
    assert response.status_code == 201
    data = response.json()
    assert data["email"] == email
    assert data["full_name"] == "Test Student"
    assert "user_id" in data
    assert "password" not in data
    assert "password_hash" not in data
    user_id = data["user_id"]

    # Password must be stored hashed, never plain text
    stored_user = db_session.query(models.User).filter(models.User.user_id == user_id).first()
    assert stored_user is not None
    assert stored_user.password_hash != password
    assert auth.verify_password(password, stored_user.password_hash)

    # Duplicate email registration rejected (case-insensitive)
    dup_res = client.post(
        "/api/auth/register",
        json={
            "email": email,
            "full_name": "Duplicate Student",
            "password": password,
        },
    )
    assert dup_res.status_code == 400
    assert "already registered" in dup_res.json()["detail"].lower()

    # Login requires only email & password (Flutter compatibility, no full_name, no pre-existing token)
    login_res = client.post(
        "/api/auth/token",
        json={"email": "TESTSTUDENT@example.com", "password": password},
    )
    assert login_res.status_code == 200
    token_data = login_res.json()
    assert token_data["token_type"] == "bearer"
    assert token_data["user_id"] == user_id
    assert token_data["full_name"] == "Test Student"
    assert token_data["email"] == email
    token = token_data["access_token"]
    assert isinstance(token, str) and len(token) > 20

    headers = {"Authorization": f"Bearer {token}"}

    # Verify /api/auth/me works with generated token
    me_res = client.get("/api/auth/me", headers=headers)
    assert me_res.status_code == 200
    assert me_res.json()["user_id"] == user_id
    assert me_res.json()["email"] == email

    # Unauthenticated profile access is rejected
    assert client.get(f"/api/profile/{user_id}").status_code == 401
    assert client.put(f"/api/profile/{user_id}", json={"degree": "B.Tech"}).status_code == 401

    # Authenticated Get Profile
    profile_res = client.get(f"/api/profile/{user_id}", headers=headers)
    assert profile_res.status_code == 200
    assert profile_res.json()["user_id"] == user_id
    assert "Profile_id" in profile_res.json()

    # Authenticated Update Profile (full fields)
    update_res = client.put(
        f"/api/profile/{user_id}",
        headers=headers,
        json={
            "college": "MIT",
            "degree": "B.Tech",
            "branch": "Computer Science",
            "graduation_year": 2027,
            "skills": "Python, FastAPI, React",
        },
    )
    assert update_res.status_code == 200
    assert update_res.json()["college"] == "MIT"
    assert update_res.json()["degree"] == "B.Tech"
    assert update_res.json()["branch"] == "Computer Science"
    assert update_res.json()["graduation_year"] == 2027
    assert update_res.json()["skills"] == "Python, FastAPI, React"

    # Flutter partial update compatibility (degree, graduation_year, skills only)
    partial_res = client.put(
        f"/api/profile/{user_id}",
        headers=headers,
        json={
            "degree": "B.S. CS",
            "graduation_year": 2028,
            "skills": "Flutter, Dart, FastAPI",
        },
    )
    assert partial_res.status_code == 200
    assert partial_res.json()["degree"] == "B.S. CS"
    assert partial_res.json()["graduation_year"] == 2028
    assert partial_res.json()["skills"] == "Flutter, Dart, FastAPI"
    assert partial_res.json()["college"] == "MIT"

    # Confirm persisted in SQLite via fresh GET
    persisted = client.get(f"/api/profile/{user_id}", headers=headers)
    assert persisted.status_code == 200
    assert persisted.json()["degree"] == "B.S. CS"
    assert persisted.json()["graduation_year"] == 2028


def test_registration_validation_errors(client):
    # Invalid email
    res = client.post(
        "/api/auth/register",
        json={"email": "not-an-email", "full_name": "Alice", "password": "password123"},
    )
    assert res.status_code == 422

    # Blank full_name
    res = client.post(
        "/api/auth/register",
        json={"email": "alice@example.com", "full_name": "   ", "password": "password123"},
    )
    assert res.status_code == 422

    # Too short password
    res = client.post(
        "/api/auth/register",
        json={"email": "alice@example.com", "full_name": "Alice", "password": "123"},
    )
    assert res.status_code == 422

    # Over 72-byte password
    res = client.post(
        "/api/auth/register",
        json={"email": "alice@example.com", "full_name": "Alice", "password": "a" * 80},
    )
    assert res.status_code == 422


def test_login_invalid_credentials_and_legacy_hash(client, db_session):
    # Non-existent user
    res = client.post(
        "/api/auth/token",
        json={"email": "nobody@example.com", "password": "password123"},
    )
    assert res.status_code == 401

    # Register valid user and test wrong password
    client.post(
        "/api/auth/register",
        json={"email": "bob@example.com", "full_name": "Bob", "password": "correctpassword"},
    )
    wrong = client.post(
        "/api/auth/token",
        json={"email": "bob@example.com", "password": "wrongpassword"},
    )
    assert wrong.status_code == 401

    # Legacy user with malformed/unhashed password_hash should return 401 cleanly (no 500)
    legacy = models.User(
        full_name="Legacy User",
        email="legacy@example.com",
        password_hash="not-a-bcrypt-hash",
    )
    db_session.add(legacy)
    db_session.commit()
    legacy_login = client.post(
        "/api/auth/token",
        json={"email": "legacy@example.com", "password": "not-a-bcrypt-hash"},
    )
    assert legacy_login.status_code == 401


def test_profile_cross_user_access_forbidden_and_validation(client, db_session):
    # Register user 1 and user 2
    u1 = client.post(
        "/api/auth/register",
        json={"email": "u1@example.com", "full_name": "User One", "password": "password123"},
    ).json()
    u2 = client.post(
        "/api/auth/register",
        json={"email": "u2@example.com", "full_name": "User Two", "password": "password123"},
    ).json()

    token1 = client.post(
        "/api/auth/token",
        json={"email": "u1@example.com", "password": "password123"},
    ).json()["access_token"]
    headers1 = {"Authorization": f"Bearer {token1}"}

    # User 1 cannot view or edit User 2's profile
    assert client.get(f"/api/profile/{u2['user_id']}", headers=headers1).status_code == 403
    assert (
        client.put(
            f"/api/profile/{u2['user_id']}",
            headers=headers1,
            json={"degree": "Hacked"},
        ).status_code
        == 403
    )

    # Invalid graduation year rejected
    bad_year = client.put(
        f"/api/profile/{u1['user_id']}",
        headers=headers1,
        json={"graduation_year": 1800},
    )
    assert bad_year.status_code == 422

    # Legacy user missing a Students_profiles row gets one auto-created on GET
    db_session.execute(
        models.StudentProfile.__table__.delete().where(
            models.StudentProfile.user_id == u1["user_id"]
        )
    )
    db_session.commit()
    recovered = client.get(f"/api/profile/{u1['user_id']}", headers=headers1)
    assert recovered.status_code == 200
    assert recovered.json()["user_id"] == u1["user_id"]


def test_profile_picture_upload_serve_and_fullname_update(client):
    import io

    reg = client.post(
        "/api/auth/register",
        json={"email": "pic@example.com", "full_name": "Pic User", "password": "password123"},
    ).json()
    uid = reg["user_id"]
    token = client.post(
        "/api/auth/token",
        json={"email": "pic@example.com", "password": "password123"},
    ).json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # Unauthenticated picture upload rejected
    png_bytes = b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR"
    assert (
        client.post(
            f"/api/profile/{uid}/picture",
            files={"file": ("avatar.png", io.BytesIO(png_bytes), "image/png")},
        ).status_code
        == 401
    )

    # Disguised image rejected
    assert (
        client.post(
            f"/api/profile/{uid}/picture",
            headers=headers,
            files={"file": ("fake.png", io.BytesIO(b"not-an-image"), "image/png")},
        ).status_code
        == 400
    )

    # Valid PNG upload (application/octet-stream from mobile client)
    up = client.post(
        f"/api/profile/{uid}/picture",
        headers=headers,
        files={"file": ("avatar.png", io.BytesIO(png_bytes), "application/octet-stream")},
    )
    assert up.status_code == 200
    pic_path = up.json()["profile_picture"]
    assert pic_path and pic_path.startswith(f"/api/profile/{uid}/picture/")

    # Serve picture
    img_res = client.get(pic_path)
    assert img_res.status_code == 200
    assert img_res.content == png_bytes

    # Update full_name via profile PUT
    upd = client.put(
        f"/api/profile/{uid}",
        headers=headers,
        json={"full_name": "Updated Pic User", "college": "IIT", "branch": "CSE"},
    )
    assert upd.status_code == 200
    assert upd.json()["full_name"] == "Updated Pic User"
    assert upd.json()["college"] == "IIT"
    assert upd.json()["branch"] == "CSE"
    assert upd.json()["profile_picture"] == pic_path


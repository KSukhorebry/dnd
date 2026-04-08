"""
Тесты API авторизации и регистрации: register, token, me.
"""
import pytest
from django.contrib.auth import get_user_model
from rest_framework import status

User = get_user_model()

API_AUTH = "/api/auth/"


@pytest.mark.django_db
class TestRegister:
    """POST /api/auth/register/ — регистрация."""

    def test_register_success(self, api_client):
        """Успешная регистрация возвращает 201 и access/refresh."""
        payload = {
            "email": "user@example.com",
            "password": "SecurePass123!",
            "password_confirm": "SecurePass123!",
        }
        response = api_client.post(f"{API_AUTH}register/", payload, format="json")
        assert response.status_code == status.HTTP_201_CREATED
        data = response.json()
        assert "access" in data
        assert "refresh" in data
        assert User.objects.filter(email="user@example.com").exists()

    def test_register_duplicate_email(self, api_client):
        """Повторный email возвращает 400."""
        User.objects.create_user(
            username="existing@example.com",
            email="existing@example.com",
            password="oldpass",
        )
        payload = {
            "email": "existing@example.com",
            "password": "NewPass123!",
            "password_confirm": "NewPass123!",
        }
        response = api_client.post(f"{API_AUTH}register/", payload, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "email" in response.json()

    def test_register_password_mismatch(self, api_client):
        """Несовпадение паролей возвращает 400."""
        payload = {
            "email": "user@example.com",
            "password": "SecurePass123!",
            "password_confirm": "OtherPass456!",
        }
        response = api_client.post(f"{API_AUTH}register/", payload, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "password_confirm" in response.json() or "password" in response.json()


@pytest.mark.django_db
class TestLogin:
    """POST /api/auth/token/ — вход (JWT)."""

    def test_login_success(self, api_client):
        """Успешный логин возвращает 200 и access/refresh."""
        User.objects.create_user(
            username="login@example.com",
            email="login@example.com",
            password="pass123",
        )
        # simplejwt TokenObtainPairView принимает username (у нас username=email)
        payload = {"username": "login@example.com", "password": "pass123"}
        response = api_client.post(f"{API_AUTH}token/", payload, format="json")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "access" in data
        assert "refresh" in data

    def test_login_invalid_password(self, api_client):
        """Неверный пароль возвращает 401."""
        User.objects.create_user(
            username="user@example.com",
            email="user@example.com",
            password="correct",
        )
        payload = {"username": "user@example.com", "password": "wrong"}
        response = api_client.post(f"{API_AUTH}token/", payload, format="json")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_login_unknown_user(self, api_client):
        """Несуществующий пользователь возвращает 401."""
        payload = {"username": "nobody@example.com", "password": "any"}
        response = api_client.post(f"{API_AUTH}token/", payload, format="json")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
class TestTokenRefresh:
    """POST /api/auth/token/refresh/ — обновление access по refresh."""

    def test_token_refresh_success(self, api_client):
        """Валидный refresh возвращает новый access."""
        User.objects.create_user(
            username="refresh@example.com",
            email="refresh@example.com",
            password="pass123",
        )
        login_resp = api_client.post(
            f"{API_AUTH}token/",
            {"username": "refresh@example.com", "password": "pass123"},
            format="json",
        )
        assert login_resp.status_code == status.HTTP_200_OK
        refresh = login_resp.json()["refresh"]
        response = api_client.post(
            f"{API_AUTH}token/refresh/",
            {"refresh": refresh},
            format="json",
        )
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "access" in data

    def test_token_refresh_invalid_401(self, api_client):
        """Невалидный или истёкший refresh возвращает 401."""
        response = api_client.post(
            f"{API_AUTH}token/refresh/",
            {"refresh": "invalid-token"},
            format="json",
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
class TestMe:
    """GET /api/auth/me/ — текущий пользователь."""

    def test_me_authenticated(self, api_client):
        """С валидным токеном возвращает данные пользователя."""
        user = User.objects.create_user(
            username="me@example.com",
            email="me@example.com",
            password="pass",
        )
        api_client.force_authenticate(user=user)
        response = api_client.get(f"{API_AUTH}me/")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["id"] == user.id
        assert data["username"] == "me@example.com"
        assert data["email"] == "me@example.com"

    def test_me_unauthorized(self, api_client):
        """Без токена возвращает 401."""
        response = api_client.get(f"{API_AUTH}me/")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

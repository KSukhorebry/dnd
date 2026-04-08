"""
Общие pytest-фикстуры для тестов API приложений app.
"""
import pytest
from django.contrib.auth import get_user_model
from rest_framework.test import APIClient

User = get_user_model()


@pytest.fixture
def api_client():
    """DRF APIClient для запросов к API."""
    return APIClient()


@pytest.fixture
def user(db):
    """Пользователь для авторизации в тестах."""
    return User.objects.create_user(
        username="testuser@example.com",
        email="testuser@example.com",
        password="pass123",
    )


@pytest.fixture
def other_user(db):
    """Другой пользователь (для проверки изоляции данных)."""
    return User.objects.create_user(
        username="other@example.com",
        email="other@example.com",
        password="pass123",
    )

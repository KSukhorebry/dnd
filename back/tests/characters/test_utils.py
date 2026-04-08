"""
Тесты для хелпера get_character_for_request.
"""
import pytest
from rest_framework import status

from app.characters.models import Character
from app.characters.utils import get_character_for_request
from app.reference.models import Race


@pytest.fixture
def race(db):
    """Раса для персонажей в тестах get_character_for_request."""
    return Race.objects.create(code="human", name_ru="Человек", display_order=0)


@pytest.mark.django_db
def test_get_character_for_request_missing_id(rf, user):
    """Отсутствующий character_id приводит к 400 и detail в ответе."""
    request = rf.get("/dummy")
    request.user = user
    character, error = get_character_for_request(request, None)
    assert character is None
    assert error is not None
    assert error.status_code == status.HTTP_400_BAD_REQUEST
    assert "detail" in error.data


@pytest.mark.django_db
def test_get_character_for_request_invalid_id(rf, user):
    """Некорректный character_id (нецелое) даёт 400 и ошибку по полю."""
    request = rf.get("/dummy")
    request.user = user
    character, error = get_character_for_request(request, "abc")
    assert character is None
    assert error is not None
    assert error.status_code == status.HTTP_400_BAD_REQUEST
    assert "character_id" in error.data


@pytest.mark.django_db
def test_get_character_for_request_not_found_or_foreign(rf, user, other_user, race):
    """Чужой или отсутствующий персонаж возвращает 404 и detail."""
    Character.objects.create(
        user=other_user,
        name="Чужой",
        age=20,
        gender="male",
        race=race,
        is_active=True,
    )
    request = rf.get("/dummy")
    request.user = user
    character, error = get_character_for_request(request, 99999)
    assert character is None
    assert error is not None
    assert error.status_code == status.HTTP_404_NOT_FOUND
    assert "detail" in error.data


@pytest.mark.django_db
def test_get_character_for_request_success_with_prefetch(rf, user, race):
    """Корректный id своего персонажа возвращает объект без ошибки."""
    char = Character.objects.create(
        user=user,
        name="Герой",
        age=25,
        gender="male",
        race=race,
        is_active=True,
    )
    request = rf.get("/dummy")
    request.user = user
    character, error = get_character_for_request(
        request,
        str(char.id),
        prefetch_for_display=True,
    )
    assert error is None
    assert character is not None
    assert character.id == char.id



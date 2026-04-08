"""
Тесты для хелпера get_world_character_or_error.
"""
import pytest
from rest_framework import status

from app.characters.models import Character
from app.reference.models import Race
from app.worlds.models import World, WorldCharacter
from app.worlds.utils import get_world_character_or_error


@pytest.fixture
def race(db):
    """Раса для персонажей в тестах миров."""
    return Race.objects.create(code="human", name_ru="Человек", display_order=0)


@pytest.mark.django_db
def test_get_world_character_or_error_world_id_required(user, race):
    """Отсутствующий world_id даёт 400 и ошибку по полю world_id."""
    char = Character.objects.create(
        user=user,
        name="Герой",
        age=25,
        gender="male",
        race=race,
        is_active=True,
    )
    wc, error = get_world_character_or_error(char, None)
    assert wc is None
    assert error is not None
    assert error.status_code == status.HTTP_400_BAD_REQUEST
    assert "world_id" in error.data


@pytest.mark.django_db
def test_get_world_character_or_error_world_id_invalid(user, race):
    """Нецелое world_id даёт 400 и ошибку по полю world_id."""
    char = Character.objects.create(
        user=user,
        name="Герой",
        age=25,
        gender="male",
        race=race,
        is_active=True,
    )
    wc, error = get_world_character_or_error(char, "abc")
    assert wc is None
    assert error is not None
    assert error.status_code == status.HTTP_400_BAD_REQUEST
    assert "world_id" in error.data


@pytest.mark.django_db
def test_get_world_character_or_error_not_found(user, race):
    """Нет записи WorldCharacter — 404 с detail."""
    char = Character.objects.create(
        user=user,
        name="Герой",
        age=25,
        gender="male",
        race=race,
        is_active=True,
    )
    World.objects.create(
        name="Мир",
        description="",
        created_by=user,
    )
    wc, error = get_world_character_or_error(char, 99999)
    assert wc is None
    assert error is not None
    assert error.status_code == status.HTTP_404_NOT_FOUND
    assert "detail" in error.data


@pytest.mark.django_db
def test_get_world_character_or_error_success(user, race):
    """Существующая связка WorldCharacter возвращается без ошибки."""
    world = World.objects.create(
        name="Мир",
        description="",
        created_by=user,
    )
    char = Character.objects.create(
        user=user,
        name="Герой",
        age=25,
        gender="male",
        race=race,
        is_active=True,
    )
    wc_created = WorldCharacter.objects.create(
        world=world,
        character=char,
        world_x=1.0,
        world_y=2.0,
        world_z=0.0,
    )
    wc, error = get_world_character_or_error(char, str(world.id))
    assert error is None
    assert wc is not None
    assert wc.id == wc_created.id

"""
Тесты API предметов: items/ground/, base-items/, items/instance/.
"""
import pytest
from rest_framework import status

from app.characters.models import Character
from app.items.models import BaseItem, ItemCategory, ItemInstance
from app.reference.models import Race
from app.worlds.models import World, WorldCharacter

API_BASE_ITEMS = "/api/base-items/"
API_ITEMS_INSTANCE = "/api/items/instance/"
API_ITEMS_GROUND = "/api/items/ground/"


@pytest.fixture
def race(db):
    """Раса для персонажа."""
    return Race.objects.create(code="human", name_ru="Человек", display_order=0)


@pytest.fixture
def world(user):
    """Мир, созданный пользователем."""
    return World.objects.create(
        name="Тестовый мир",
        description="",
        created_by=user,
    )


@pytest.fixture
def character_in_world(user, race, world):
    """Персонаж пользователя, добавленный в мир."""
    char = Character.objects.create(
        user=user,
        name="Герой",
        age=25,
        gender="male",
        race=race,
        is_active=True,
    )
    WorldCharacter.objects.create(
        world=world,
        character=char,
        world_x=1.0,
        world_y=2.0,
        world_z=0.0,
    )
    return char


@pytest.fixture
def base_item(db):
    """Базовый предмет (не стакаемый, без зон)."""
    cat = ItemCategory.objects.create(
        name="Прочее",
        slug="misc",
    )
    return BaseItem.objects.create(
        name="Тестовый предмет",
        slug="test-item",
        category=cat,
        is_active=True,
        is_stackable=False,
        is_container=False,
        is_two_handed=False,
    )


@pytest.mark.django_db
class TestBaseItemsTreeView:
    """GET /api/base-items/ — дерево категорий с предметами."""

    def test_base_items_unauthorized(self, api_client):
        """Без авторизации — 401."""
        response = api_client.get(API_BASE_ITEMS)
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_base_items_success_returns_categories(self, api_client, user, base_item):
        """С авторизацией — 200, categories в ответе."""
        api_client.force_authenticate(user=user)
        response = api_client.get(API_BASE_ITEMS)
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "categories" in data
        assert isinstance(data["categories"], list)


@pytest.mark.django_db
class TestCreateItemInstanceAtPositionView:
    """POST /api/items/instance/ — создание экземпляра в координатах персонажа в мире."""

    def test_instance_unauthorized(self, api_client, base_item, world, character_in_world):
        """Без авторизации — 401."""
        response = api_client.post(
            API_ITEMS_INSTANCE,
            {
                "base_item_id": base_item.id,
                "world_id": world.id,
                "character_id": character_in_world.id,
            },
            format="json",
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_instance_no_character_in_world_403(
        self, api_client, user, world, base_item, race
    ):
        """У пользователя нет персонажа в мире — 403."""
        api_client.force_authenticate(user=user)
        # Персонаж создан, но не добавлен в мир (нет WorldCharacter).
        other_char = Character.objects.create(
            user=user,
            name="Чужой",
            age=30,
            gender="male",
            race=race,
            is_active=True,
        )
        response = api_client.post(
            API_ITEMS_INSTANCE,
            {
                "base_item_id": base_item.id,
                "world_id": world.id,
                "character_id": other_char.id,
            },
            format="json",
        )
        assert response.status_code == status.HTTP_403_FORBIDDEN
        assert "detail" in response.json()

    def test_instance_success_201(
        self, api_client, user, character_in_world, world, base_item
    ):
        """У пользователя есть персонаж в мире — 201, экземпляр создан в его координатах."""
        api_client.force_authenticate(user=user)
        wc = WorldCharacter.objects.get(world=world, character=character_in_world)
        response = api_client.post(
            API_ITEMS_INSTANCE,
            {
                "base_item_id": base_item.id,
                "world_id": world.id,
                "character_id": character_in_world.id,
            },
            format="json",
        )
        assert response.status_code == status.HTTP_201_CREATED
        data = response.json()
        assert "id" in data
        assert data["world_x"] == pytest.approx(wc.world_x)
        assert data["world_y"] == pytest.approx(wc.world_y)
        assert data["world_z"] == pytest.approx(wc.world_z)
        assert ItemInstance.objects.filter(
            base_item=base_item,
            world=world,
            world_x=wc.world_x,
            world_y=wc.world_y,
            world_z=wc.world_z,
        ).exists()


@pytest.mark.django_db
class TestGroundItemsAtCharacterLocationView:
    """GET /api/items/ground/ — предметы на земле в локации персонажа."""

    def test_ground_items_unauthorized(self, api_client, world, character_in_world):
        """Без авторизации — 401."""
        response = api_client.get(
            API_ITEMS_GROUND,
            {
                "character_id": character_in_world.id,
                "world_id": world.id,
            },
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_ground_items_filters_by_location_and_owner(
        self,
        api_client,
        user,
        character_in_world,
        world,
        base_item,
    ):
        """Возвращает только предметы без owner на тех же координатах, что персонаж."""
        api_client.force_authenticate(user=user)

        # Координаты персонажа в мире (см. fixture character_in_world).
        wc = WorldCharacter.objects.get(world=world, character=character_in_world)

        # Подходящий предмет: лежит на земле в точке персонажа, без владельца.
        good_item = ItemInstance.objects.create(
            base_item=base_item,
            owner=None,
            world=world,
            world_x=wc.world_x,
            world_y=wc.world_y,
            world_z=wc.world_z,
            quantity=1,
        )

        # Предмет с владельцем в тех же координатах — должен быть отфильтрован.
        ItemInstance.objects.create(
            base_item=base_item,
            owner=character_in_world,
            world=world,
            world_x=wc.world_x,
            world_y=wc.world_y,
            world_z=wc.world_z,
            quantity=1,
        )

        # Предмет без владельца, но в других координатах — тоже не должен попасть в ответ.
        ItemInstance.objects.create(
            base_item=base_item,
            owner=None,
            world=world,
            world_x=wc.world_x + 10.0,
            world_y=wc.world_y,
            world_z=wc.world_z,
            quantity=1,
        )

        response = api_client.get(
            API_ITEMS_GROUND,
            {
                "character_id": character_in_world.id,
                "world_id": world.id,
            },
        )
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "results" in data
        ids = [item["id"] for item in data["results"]]
        assert ids == [good_item.id]

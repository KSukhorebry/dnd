"""
Тесты API миров: GET/POST /api/worlds/ (WorldListView).
"""
import pytest
from rest_framework import status

from app.characters.models import Character
from app.reference.models import Race
from app.worlds.models import World

API_WORLDS = "/api/worlds/"


@pytest.fixture
def race(db):
    """Раса для персонажа (для character_id в GET)."""
    return Race.objects.create(code="human", name_ru="Человек", display_order=0)


@pytest.mark.django_db
class TestWorldListGet:
    """GET /api/worlds/ — три списка: worlds, me_worlds, character_worlds."""

    def test_world_list_unauthorized(self, api_client):
        """Без авторизации возвращает 401."""
        response = api_client.get(API_WORLDS)
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_world_list_empty(self, api_client, user):
        """Нет миров — 200, все три списка пустые."""
        api_client.force_authenticate(user=user)
        response = api_client.get(API_WORLDS)
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["results"]["worlds"] == []
        assert data["results"]["me_worlds"] == []
        assert data["results"]["character_worlds"] == []

    def test_world_list_returns_all_and_me_worlds(self, api_client, user, other_user):
        """worlds — все миры, me_worlds — только созданные текущим пользователем."""
        my_world = World.objects.create(
            name="Мой мир",
            description="Описание",
            created_by=user,
        )
        World.objects.create(
            name="Чужой мир",
            description="",
            created_by=other_user,
        )
        api_client.force_authenticate(user=user)
        response = api_client.get(API_WORLDS)
        assert response.status_code == status.HTTP_200_OK
        results = response.json()["results"]
        assert len(results["worlds"]) == 2
        assert len(results["me_worlds"]) == 1
        assert results["me_worlds"][0]["world"]["id"] == my_world.id
        assert results["me_worlds"][0]["world"]["name"] == "Мой мир"
        assert results["me_worlds"][0]["count"] == 1

    def test_world_list_character_worlds_filter(self, api_client, user, race):
        """С character_id возвращает миры, в которых участвует персонаж."""
        world = World.objects.create(
            name="Кампания",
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
        world.player_characters.add(char)
        api_client.force_authenticate(user=user)
        response = api_client.get(API_WORLDS, {"character_id": str(char.id)})
        assert response.status_code == status.HTTP_200_OK
        character_worlds = response.json()["results"]["character_worlds"]
        assert len(character_worlds) == 1
        assert character_worlds[0]["world"]["id"] == world.id
        assert character_worlds[0]["world"]["name"] == "Кампания"

    def test_world_list_character_id_invalid_ignored(self, api_client, user):
        """Нечисловой или пустой character_id — character_worlds пустой."""
        api_client.force_authenticate(user=user)
        response = api_client.get(API_WORLDS, {"character_id": "abc"})
        assert response.status_code == status.HTTP_200_OK
        assert response.json()["results"]["character_worlds"] == []
        response = api_client.get(API_WORLDS, {"character_id": ""})
        assert response.status_code == status.HTTP_200_OK
        assert response.json()["results"]["character_worlds"] == []


@pytest.mark.django_db
class TestWorldListPost:
    """POST /api/worlds/ — создание мира (name, description)."""

    def test_world_create_unauthorized(self, api_client):
        """Без авторизации возвращает 401."""
        response = api_client.post(
            API_WORLDS,
            {"name": "Мир", "description": ""},
            format="json",
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_world_create_success(self, api_client, user):
        """Валидные name и description — 201, мир создан, created_by = текущий пользователь."""
        api_client.force_authenticate(user=user)
        response = api_client.post(
            API_WORLDS,
            {"name": "Новый мир", "description": "Кампания для друзей"},
            format="json",
        )
        assert response.status_code == status.HTTP_201_CREATED
        data = response.json()
        assert "world" in data
        assert data["world"]["name"] == "Новый мир"
        assert data["world"]["description"] == "Кампания для друзей"
        assert "id" in data["world"]
        world = World.objects.get(pk=data["world"]["id"])
        assert world.created_by_id == user.id

    def test_world_create_empty_name_400(self, api_client, user):
        """Пустое или отсутствующее name — 400."""
        api_client.force_authenticate(user=user)
        for payload in [{"name": ""}, {"name": "   "}, {}]:
            response = api_client.post(API_WORLDS, payload, format="json")
            assert response.status_code == status.HTTP_400_BAD_REQUEST
            assert "name" in response.json()

    def test_world_create_name_too_long_400(self, api_client, user):
        """name длиннее 256 символов — 400."""
        api_client.force_authenticate(user=user)
        response = api_client.post(
            API_WORLDS,
            {"name": "а" * 257, "description": ""},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "name" in response.json()

    def test_world_create_description_optional(self, api_client, user):
        """description можно не передавать — подставляется пустая строка."""
        api_client.force_authenticate(user=user)
        response = api_client.post(
            API_WORLDS,
            {"name": "Без описания"},
            format="json",
        )
        assert response.status_code == status.HTTP_201_CREATED
        assert response.json()["world"]["description"] == ""


@pytest.mark.django_db
class TestWorldEnterView:
    """POST /api/worlds/<id>/enter/ — вход в мир (character_id в body)."""

    def test_enter_unauthorized(self, api_client):
        """Без авторизации возвращает 401."""
        response = api_client.post(
            f"{API_WORLDS}999/enter/",
            {"character_id": 1},
            format="json",
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_enter_world_not_found(self, api_client, user, race):
        """Несуществующий мир — 404."""
        char = Character.objects.create(
            user=user,
            name="Герой",
            age=25,
            gender="male",
            race=race,
            is_active=True,
        )
        api_client.force_authenticate(user=user)
        response = api_client.post(
            f"{API_WORLDS}99999/enter/",
            {"character_id": char.id},
            format="json",
        )
        assert response.status_code == status.HTTP_404_NOT_FOUND
        assert "detail" in response.json()

    def test_enter_character_id_missing(self, api_client, user):
        """Отсутствует character_id — 400."""
        world = World.objects.create(
            name="Мир",
            description="",
            created_by=user,
        )
        api_client.force_authenticate(user=user)
        response = api_client.post(
            f"{API_WORLDS}{world.id}/enter/",
            {},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        data = response.json()
        assert "detail" in data or "character_id" in data

    def test_enter_character_not_found(self, api_client, user, race):
        """Чужой или несуществующий персонаж — 404."""
        world = World.objects.create(
            name="Мир",
            description="",
            created_by=user,
        )
        api_client.force_authenticate(user=user)
        response = api_client.post(
            f"{API_WORLDS}{world.id}/enter/",
            {"character_id": 99999},
            format="json",
        )
        assert response.status_code == status.HTTP_404_NOT_FOUND
        assert "detail" in response.json()

    def test_enter_success_returns_coordinates_and_character(self, api_client, user, race):
        """Успешный вход — 200, coordinates и character в ответе."""
        world = World.objects.create(
            name="Кампания",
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
        api_client.force_authenticate(user=user)
        response = api_client.post(
            f"{API_WORLDS}{world.id}/enter/",
            {"character_id": char.id},
            format="json",
        )
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "coordinates" in data
        assert data["coordinates"]["world_x"] == 0.0
        assert data["coordinates"]["world_y"] == 0.0
        assert data["coordinates"]["world_z"] == 0.0
        assert "character" in data
        assert data["character"]["name"] == "Герой"
        assert data["character"]["level"] == 1
        assert "race" in data["character"]
        assert "skills" in data["character"]
        assert "perks" in data["character"]

    def test_enter_idempotent_second_call_same_coordinates(self, api_client, user, race):
        """Повторный вход в тот же мир — тот же WorldCharacter, 200."""
        from app.worlds.models import WorldCharacter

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
        api_client.force_authenticate(user=user)
        r1 = api_client.post(
            f"{API_WORLDS}{world.id}/enter/",
            {"character_id": char.id},
            format="json",
        )
        assert r1.status_code == status.HTTP_200_OK
        r2 = api_client.post(
            f"{API_WORLDS}{world.id}/enter/",
            {"character_id": char.id},
            format="json",
        )
        assert r2.status_code == status.HTTP_200_OK
        assert r1.json()["coordinates"] == r2.json()["coordinates"]
        assert WorldCharacter.objects.filter(world=world, character=char).count() == 1


@pytest.mark.django_db
class TestWorldCharactersCoordinatesView:
    """GET /api/worlds/<id>/coordinates/ — координаты всех персонажей в мире."""

    def test_coordinates_unauthorized(self, api_client):
        """Без авторизации возвращает 401."""
        response = api_client.get(f"{API_WORLDS}1/coordinates/")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_coordinates_world_not_found(self, api_client, user):
        """Несуществующий мир — 404."""
        api_client.force_authenticate(user=user)
        response = api_client.get(f"{API_WORLDS}99999/coordinates/")
        assert response.status_code == status.HTTP_404_NOT_FOUND
        assert "detail" in response.json()

    def test_coordinates_empty_world_returns_empty_list(self, api_client, user):
        """Мир без персонажей — 200, пустой список."""
        world = World.objects.create(
            name="Пустой мир",
            description="",
            created_by=user,
        )
        api_client.force_authenticate(user=user)
        response = api_client.get(f"{API_WORLDS}{world.id}/coordinates/")
        assert response.status_code == status.HTTP_200_OK
        assert response.json() == []

    def test_coordinates_returns_all_in_world(self, api_client, user, race):
        """В мире есть персонажи — 200, список с character_id и координатами."""
        world = World.objects.create(
            name="Кампания",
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
        world.player_characters.add(char)
        wc = world.world_characters.get(character=char)
        wc.world_x, wc.world_y, wc.world_z = 10.0, 20.0, 0.0
        wc.save()
        api_client.force_authenticate(user=user)
        response = api_client.get(f"{API_WORLDS}{world.id}/coordinates/")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert len(data) == 1
        assert data[0]["character_id"] == char.id
        assert data[0]["world_x"] == 10.0
        assert data[0]["world_y"] == 20.0
        assert data[0]["world_z"] == 0.0

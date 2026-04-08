"""
Тесты API персонажей: CharacterListView, CharacterCreationDataView, POST /api/characters/.
"""
import pytest
from rest_framework import status

from app.characters.models import Character, CharacterPerk, CharacterSkill
from app.reference.constants import STAT_KEYS
from app.reference.models import CharacterFormula, Perk, Race, Skill


def _valid_create_payload(race_id: int, skill_ids: dict = None, perk_ids: list = None) -> dict:
    """Минимальный валидный payload для POST /api/characters/."""
    stats = {k: 5 for k in STAT_KEYS}
    return {
        "name": "Тест",
        "age": 25,
        "gender": "male",
        "race": race_id,
        "stats": stats,
        "skills": skill_ids or {},
        "perks": perk_ids or [],
    }


@pytest.fixture
def race(db):
    """Раса для создания персонажа."""
    return Race.objects.create(code="human", name_ru="Человек", display_order=0)


@pytest.mark.django_db
class TestCharacterListView:
    """GET /api/characters/ — список персонажей текущего пользователя."""

    def test_character_list_unauthorized(self, api_client):
        """Без авторизации возвращает 401."""
        response = api_client.get("/api/characters/")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_character_list_empty(self, api_client, user):
        """У пользователя нет персонажей — 200, results пустой."""
        api_client.force_authenticate(user=user)
        response = api_client.get("/api/characters/")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "results" in data
        assert data["results"] == []

    def test_character_list_returns_only_own_active(
        self, api_client, user, other_user, race
    ):
        """В списке только активные персонажи текущего пользователя."""
        own_active = Character.objects.create(
            user=user,
            name="Мой",
            age=25,
            gender="male",
            race=race,
            is_active=True,
        )
        Character.objects.create(
            user=user,
            name="Архив",
            age=30,
            gender="female",
            race=race,
            is_active=False,
        )
        Character.objects.create(
            user=other_user,
            name="Чужой",
            age=20,
            gender="male",
            race=race,
            is_active=True,
        )
        api_client.force_authenticate(user=user)
        response = api_client.get("/api/characters/")
        assert response.status_code == status.HTTP_200_OK
        results = response.json()["results"]
        assert len(results) == 1
        assert results[0]["id"] == own_active.id
        assert results[0]["name"] == "Мой"
        assert results[0]["race_name"] == "Человек"


@pytest.mark.django_db
class TestCharacterCreationDataView:
    """GET /api/character-creation-data/ — справочники для создания персонажа."""

    def test_character_creation_data_unauthorized(self, api_client):
        """Без авторизации возвращает 401."""
        response = api_client.get("/api/character-creation-data/")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_character_creation_data_success(self, api_client, user, race):
        """С авторизацией возвращает 200 и ключи: races, skills, perks, skill_formulas."""
        Skill.objects.create(
            code="unarmed",
            name_ru="Рукопашный бой",
            category=Skill.CATEGORY_COMBAT,
        )
        Perk.objects.create(
            code="dodge",
            name_ru="Уклонение",
            description="Можно уклоняться.",
            cost=1,
        )
        CharacterFormula.objects.create(key="unarmed", terms=[{"stat": "strength", "coef": 1}])
        api_client.force_authenticate(user=user)
        response = api_client.get("/api/character-creation-data/")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "races" in data
        assert "skills" in data
        assert "perks" in data
        assert "skill_formulas" in data
        assert len(data["races"]) == 1
        assert data["races"][0]["name_ru"] == "Человек"
        assert "code" in data["races"][0]
        assert data["races"][0]["code"] == race.code
        assert len(data["skills"]) == 1
        assert data["skills"][0]["code"] == "unarmed"
        assert len(data["perks"]) == 1
        assert data["perks"][0]["name_ru"] == "Уклонение"
        assert data["perks"][0]["code"] == "dodge"
        assert len(data["skill_formulas"]) == 1
        assert data["skill_formulas"][0]["key"] == "unarmed"
        assert data["skill_formulas"][0]["terms"] == [{"stat": "strength", "coef": 1}]


@pytest.mark.django_db
class TestCharacterCreateView:
    """POST /api/characters/ — создание персонажа."""

    def test_character_create_unauthorized(self, api_client, race):
        """Без авторизации возвращает 401."""
        payload = _valid_create_payload(race.id)
        response = api_client.post("/api/characters/", payload, format="json")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_character_create_success(self, api_client, user, race):
        """Валидный payload — 201, персонаж и связи skills/perks созданы."""
        skill = Skill.objects.create(
            code="unarmed",
            name_ru="Рукопашный",
            category=Skill.CATEGORY_COMBAT,
        )
        perk = Perk.objects.create(
            code="dodge",
            name_ru="Уклонение",
            description="Описание",
            cost=1,
        )
        payload = _valid_create_payload(
            race.id,
            skill_ids={str(skill.id): "veteran"},
            perk_ids=[perk.id],
        )
        api_client.force_authenticate(user=user)
        response = api_client.post("/api/characters/", payload, format="json")
        assert response.status_code == status.HTTP_201_CREATED
        data = response.json()
        assert data["name"] == "Тест"
        assert data["age"] == 25
        assert data["gender"] == "male"
        assert data["race_name"] == "Человек"
        assert "id" in data
        char = Character.objects.get(pk=data["id"])
        assert char.user_id == user.id
        assert char.race_id == race.id
        skill_links = CharacterSkill.objects.filter(character=char)
        assert skill_links.count() == 1
        assert skill_links.get().skill_id == skill.id
        assert skill_links.get().level == "veteran"
        perk_links = CharacterPerk.objects.filter(character=char)
        assert perk_links.count() == 1
        assert perk_links.get().perk_id == perk.id

    def test_character_create_400_stats_wrong_keys(self, api_client, user, race):
        """Неполный или лишний набор ключей в stats — 400."""
        payload = _valid_create_payload(race.id)
        payload["stats"] = {"strength": 5, "dexterity": 5}
        api_client.force_authenticate(user=user)
        response = api_client.post("/api/characters/", payload, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "stats" in response.json()

    def test_character_create_400_skills_keys_not_integer(self, api_client, user, race):
        """Ключи skills должны быть числовыми id — строки вида '1.0' дают 400."""
        skill = Skill.objects.create(
            code="unarmed",
            name_ru="Рукопашный",
            category=Skill.CATEGORY_COMBAT,
        )
        payload = _valid_create_payload(race.id, skill_ids={"1.0": "novice"})
        api_client.force_authenticate(user=user)
        response = api_client.post("/api/characters/", payload, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "skills" in response.json()

    def test_character_create_400_perk_invalid(self, api_client, user, race):
        """Несуществующий или неактивный перк — 400."""
        payload = _valid_create_payload(race.id, perk_ids=[99999])
        api_client.force_authenticate(user=user)
        response = api_client.post("/api/characters/", payload, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "perks" in response.json()

    def test_character_create_400_perk_inactive(self, api_client, user, race):
        """Неактивный перк не принимается."""
        perk = Perk.objects.create(
            code="old",
            name_ru="Старый",
            description="Описание",
            cost=1,
            is_active=False,
        )
        payload = _valid_create_payload(race.id, perk_ids=[perk.id])
        api_client.force_authenticate(user=user)
        response = api_client.post("/api/characters/", payload, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "perks" in response.json()

    def test_character_create_400_age_gender(self, api_client, user, race):
        """Некорректный возраст или пол — 400."""
        payload = _valid_create_payload(race.id)
        payload["age"] = 0
        api_client.force_authenticate(user=user)
        response = api_client.post("/api/characters/", payload, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        payload["age"] = 25
        payload["gender"] = "invalid"
        response = api_client.post("/api/characters/", payload, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST


@pytest.mark.django_db
class TestCharacterSkillsVisibilityView:
    """POST /api/characters/skills/visibility/ — изменение видимости навыков персонажа."""

    def test_visibility_unauthorized(self, api_client):
        """Без авторизации возвращает 401."""
        response = api_client.post(
            "/api/characters/skills/visibility/",
            {"character_id": 1, "items": [{"code": "unarmed", "visible": True}]},
            format="json",
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_visibility_400_items_missing_or_not_list(self, api_client, user, race):
        """items должен быть непустым массивом — иначе 400."""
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
            "/api/characters/skills/visibility/",
            {"character_id": char.id},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "items" in response.json()

        response = api_client.post(
            "/api/characters/skills/visibility/",
            {"character_id": char.id, "items": "not-a-list"},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "items" in response.json()

        response = api_client.post(
            "/api/characters/skills/visibility/",
            {"character_id": char.id, "items": []},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "items" in response.json()

    def test_visibility_success_updates_flags(self, api_client, user, race):
        """Валидный запрос обновляет visible и возвращает skills в ответе."""
        skill_1 = Skill.objects.create(
            code="unarmed",
            name_ru="Рукопашный бой",
            category=Skill.CATEGORY_COMBAT,
        )
        skill_2 = Skill.objects.create(
            code="dodge",
            name_ru="Уклонение",
            category=Skill.CATEGORY_SOCIAL,
        )
        char = Character.objects.create(
            user=user,
            name="Герой",
            age=25,
            gender="male",
            race=race,
            is_active=True,
        )
        link_1 = CharacterSkill.objects.create(character=char, skill=skill_1, visible=False)
        link_2 = CharacterSkill.objects.create(character=char, skill=skill_2, visible=True)

        api_client.force_authenticate(user=user)
        payload = {
            "character_id": char.id,
            "items": [
                {"code": "unarmed", "visible": True},
                {"code": "dodge", "visible": False},
            ],
        }
        response = api_client.post("/api/characters/skills/visibility/", payload, format="json")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["character_id"] == char.id
        assert data["skills"] == payload["items"]

        link_1.refresh_from_db()
        link_2.refresh_from_db()
        assert link_1.visible is True
        assert link_2.visible is False

    def test_visibility_400_skill_missing_for_character(self, api_client, user, race):
        """Если у персонажа нет навыка с указанным code — 400 с ошибкой по индексу items."""
        skill = Skill.objects.create(
            code="unarmed",
            name_ru="Рукопашный бой",
            category=Skill.CATEGORY_COMBAT,
        )
        char = Character.objects.create(
            user=user,
            name="Герой",
            age=25,
            gender="male",
            race=race,
            is_active=True,
        )
        # Важно: навык существует, но связи CharacterSkill нет.
        assert skill.code == "unarmed"
        api_client.force_authenticate(user=user)

        response = api_client.post(
            "/api/characters/skills/visibility/",
            {"character_id": char.id, "items": [{"code": "unarmed", "visible": True}]},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        data = response.json()
        assert "items" in data
        assert "0" in {str(k) for k in data["items"].keys()}

    def test_visibility_404_foreign_character(self, api_client, user, other_user, race):
        """Нельзя менять видимость навыков чужого персонажа — 404."""
        foreign_char = Character.objects.create(
            user=other_user,
            name="Чужой",
            age=20,
            gender="male",
            race=race,
            is_active=True,
        )
        api_client.force_authenticate(user=user)
        response = api_client.post(
            "/api/characters/skills/visibility/",
            {"character_id": foreign_char.id, "items": [{"code": "unarmed", "visible": True}]},
            format="json",
        )
        assert response.status_code == status.HTTP_404_NOT_FOUND


@pytest.mark.django_db
class TestCharacterSkillsOrderView:
    """POST /api/characters/skills/order/ — сохранение порядка навыков персонажа."""

    def test_order_unauthorized(self, api_client):
        """Без авторизации возвращает 401."""
        response = api_client.post(
            "/api/characters/skills/order/",
            {"character_id": 1, "items": [{"code": "unarmed", "order": 1}]},
            format="json",
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_order_400_items_missing_or_not_list(self, api_client, user, race):
        """items должен быть непустым массивом — иначе 400."""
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
            "/api/characters/skills/order/",
            {"character_id": char.id},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "items" in response.json()

        response = api_client.post(
            "/api/characters/skills/order/",
            {"character_id": char.id, "items": "not-a-list"},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "items" in response.json()

        response = api_client.post(
            "/api/characters/skills/order/",
            {"character_id": char.id, "items": []},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "items" in response.json()

    def test_order_success_updates_order(self, api_client, user, race):
        """Валидный запрос обновляет order и возвращает skills в ответе."""
        skill_1 = Skill.objects.create(
            code="unarmed",
            name_ru="Рукопашный бой",
            category=Skill.CATEGORY_COMBAT,
        )
        skill_2 = Skill.objects.create(
            code="dodge",
            name_ru="Уклонение",
            category=Skill.CATEGORY_SOCIAL,
        )
        char = Character.objects.create(
            user=user,
            name="Герой",
            age=25,
            gender="male",
            race=race,
            is_active=True,
        )
        link_1 = CharacterSkill.objects.create(character=char, skill=skill_1, order=0)
        link_2 = CharacterSkill.objects.create(character=char, skill=skill_2, order=0)

        api_client.force_authenticate(user=user)
        payload = {
            "character_id": char.id,
            "items": [
                {"code": "unarmed", "order": 2},
                {"code": "dodge", "order": 5},
            ],
        }
        response = api_client.post("/api/characters/skills/order/", payload, format="json")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["character_id"] == char.id
        assert data["skills"] == payload["items"]

        link_1.refresh_from_db()
        link_2.refresh_from_db()
        assert link_1.order == 2
        assert link_2.order == 5

    def test_order_400_order_negative(self, api_client, user, race):
        """order меньше нуля не валиден — 400."""
        skill = Skill.objects.create(
            code="unarmed",
            name_ru="Рукопашный бой",
            category=Skill.CATEGORY_COMBAT,
        )
        char = Character.objects.create(
            user=user,
            name="Герой",
            age=25,
            gender="male",
            race=race,
            is_active=True,
        )
        CharacterSkill.objects.create(character=char, skill=skill, order=0)
        api_client.force_authenticate(user=user)

        response = api_client.post(
            "/api/characters/skills/order/",
            {"character_id": char.id, "items": [{"code": "unarmed", "order": -1}]},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST

    def test_order_400_skill_missing_for_character(self, api_client, user, race):
        """Если у персонажа нет навыка с указанным code — 400 с ошибкой по индексу items."""
        Skill.objects.create(
            code="unarmed",
            name_ru="Рукопашный бой",
            category=Skill.CATEGORY_COMBAT,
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
            "/api/characters/skills/order/",
            {"character_id": char.id, "items": [{"code": "unarmed", "order": 1}]},
            format="json",
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        data = response.json()
        assert "items" in data
        assert "0" in {str(k) for k in data["items"].keys()}

    def test_order_404_foreign_character(self, api_client, user, other_user, race):
        """Нельзя менять порядок навыков чужого персонажа — 404."""
        foreign_char = Character.objects.create(
            user=other_user,
            name="Чужой",
            age=20,
            gender="male",
            race=race,
            is_active=True,
        )
        api_client.force_authenticate(user=user)
        response = api_client.post(
            "/api/characters/skills/order/",
            {"character_id": foreign_char.id, "items": [{"code": "unarmed", "order": 1}]},
            format="json",
        )
        assert response.status_code == status.HTTP_404_NOT_FOUND

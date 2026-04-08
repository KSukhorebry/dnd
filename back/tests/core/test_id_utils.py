"""
Тесты для общих хелперов валидации идентификаторов в app.core.id_utils.
"""
import pytest
from rest_framework import status
from rest_framework.response import Response

from app.core.id_utils import get_object_by_int_id


class _FakeQuerySet:
    """Простой фейковый queryset для тестов get_object_by_int_id."""

    def __init__(self, objects):
        self._objects = objects

    def first(self):
        return self._objects[0] if self._objects else None


@pytest.mark.parametrize(
    "raw_id,expected_status,expected_key",
    [
        (None, status.HTTP_400_BAD_REQUEST, "detail"),
        ("", status.HTTP_400_BAD_REQUEST, "detail"),
        ("abc", status.HTTP_400_BAD_REQUEST, "character_id"),
    ],
)
def test_get_object_by_int_id_invalid_character_id(raw_id, expected_status, expected_key):
    """Неуспешная валидация character_id: пустое значение или нецелое число."""

    def qs_factory(valid_id: int):
        return _FakeQuerySet([])

    not_found = Response({"detail": "not used"}, status=status.HTTP_404_NOT_FOUND)

    obj, error = get_object_by_int_id(
        raw_id=raw_id,
        param_name="character_id",
        queryset_factory=qs_factory,
        not_found_response=not_found,
        required_message="Обязательный параметр character_id.",
        use_field_error=(expected_key != "detail"),
    )
    assert obj is None
    assert isinstance(error, Response)
    assert error.status_code == expected_status
    body = error.data
    assert expected_key in body


def test_get_object_by_int_id_not_found_uses_response():
    """При валидном id, но пустом queryset возвращается переданный not_found_response."""

    def qs_factory(valid_id: int):
        assert valid_id == 10
        return _FakeQuerySet([])

    not_found = Response(
        {"detail": "Не найдено."},
        status=status.HTTP_404_NOT_FOUND,
    )
    obj, error = get_object_by_int_id(
        raw_id="10",
        param_name="character_id",
        queryset_factory=qs_factory,
        not_found_response=not_found,
    )
    assert obj is None
    assert error is not None
    assert error.status_code == status.HTTP_404_NOT_FOUND
    assert error.data["detail"] == "Не найдено."


def test_get_object_by_int_id_success_returns_object():
    """При валидном id и непустом queryset возвращается объект и None вместо ошибки."""

    def qs_factory(valid_id: int):
        assert valid_id == 5
        return _FakeQuerySet([{"id": valid_id}])

    not_found = Response(
        {"detail": "Не найдено."},
        status=status.HTTP_404_NOT_FOUND,
    )
    obj, error = get_object_by_int_id(
        raw_id="5",
        param_name="character_id",
        queryset_factory=qs_factory,
        not_found_response=not_found,
    )
    assert error is None
    assert obj == {"id": 5}

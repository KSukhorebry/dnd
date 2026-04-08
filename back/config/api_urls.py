"""
URL-маршрутизация DRF API. Только авторизация.
"""
from django.urls import include, path

from app.characters.views import CharacterCreationDataView

urlpatterns = [
    path("auth/", include("app.accounts.urls")),
    path("base-items/", include("app.items.urls")),
    path("items/", include("app.items.instance_urls")),
    path("character-creation-data/", CharacterCreationDataView.as_view(), name="character-creation-data"),
    path("characters/", include("app.characters.urls")),
    path("worlds/", include("app.worlds.urls")),
]

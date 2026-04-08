"""
URL-маршрутизация бэкенда DnD.
"""
from django.contrib import admin
from django.urls import include, path

from app.core.views import health

urlpatterns = [
    path("django_admin/", admin.site.urls),
    path("health/", health),
    path("api/", include("config.api_urls")),
]

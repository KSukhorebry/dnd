"""Админка: справочники (расы, перки, навыки, формулы, анатомия)."""
from django.contrib import admin
from django.contrib.admin import TabularInline

from app.reference.models import (
    BodyTemplate,
    BodyZone,
    BodyZoneGroup,
    CharacterFormula,
    DamageType,
    Perk,
    Race,
    Skill,
)


class BodyZoneInline(TabularInline):
    """Инлайн: зоны тела в шаблоне тела."""

    model = BodyZone
    extra = 0
    fk_name = "body_template"
    ordering = ["zone_id"]


class BodyZoneGroupInline(TabularInline):
    """Инлайн: группы зон в шаблоне тела."""

    model = BodyZoneGroup
    extra = 0
    ordering = ["sort_order"]


@admin.register(Race)
class RaceAdmin(admin.ModelAdmin):
    """Расы."""

    list_display = ["code", "name_ru", "display_order"]
    search_fields = ["code", "name_ru"]
    ordering = ["display_order", "code"]
    list_filter = ["display_order"]
    raw_id_fields = ["body_template"]


@admin.register(BodyTemplate)
class BodyTemplateAdmin(admin.ModelAdmin):
    """Шаблоны тела рас."""

    list_display = ["code", "name", "race"]
    search_fields = ["code", "name"]
    list_filter = ["race"]
    inlines = [BodyZoneGroupInline, BodyZoneInline]
    ordering = ["code"]


@admin.register(BodyZoneGroup)
class BodyZoneGroupAdmin(admin.ModelAdmin):
    """Группы зон тела."""

    list_display = ["code", "name", "body_template", "sort_order"]
    list_filter = ["body_template"]
    ordering = ["body_template", "sort_order"]
    raw_id_fields = ["body_template"]


@admin.register(BodyZone)
class BodyZoneAdmin(admin.ModelAdmin):
    """Зоны тела."""

    list_display = ["zone_id", "name", "zone_group", "body_template", "max_free_layers"]
    list_filter = ["body_template"]
    ordering = ["body_template", "zone_id"]
    raw_id_fields = ["body_template", "zone_group"]


@admin.register(DamageType)
class DamageTypeAdmin(admin.ModelAdmin):
    """Типы урона."""

    list_display = ["code", "name"]
    search_fields = ["code", "name"]
    ordering = ["name"]


@admin.register(Perk)
class PerkAdmin(admin.ModelAdmin):
    """Перки (достижения/особенности)."""

    list_display = ["code", "name_ru", "cost", "is_active"]
    search_fields = ["code", "name_ru"]
    list_filter = ["is_active"]
    ordering = ["code"]


@admin.register(Skill)
class SkillAdmin(admin.ModelAdmin):
    """Навыки."""

    list_display = ["code", "name_ru", "category"]
    search_fields = ["code", "name_ru"]
    list_filter = ["category"]
    ordering = ["code"]


@admin.register(CharacterFormula)
class CharacterFormulaAdmin(admin.ModelAdmin):
    """Формулы расчёта (навыки, производные статы)."""

    list_display = ["key"]
    search_fields = ["key"]
    ordering = ["key"]

"""
Справочные модели: Race, Perk, Skill, CharacterFormula и анатомия тела рас.
"""
from django.db import models

from app.core.models import BaseModel


class Race(BaseModel):
    """
    Раса персонажа. Порядок отображения и шаблон тела.
    code — читаемый идентификатор (human, elf) для формул и API.
    Анатомия тела вынесена в BodyTemplate → BodyZone.
    """

    code = models.CharField("Code", max_length=32, unique=True)
    name_ru = models.CharField("Название (RU)", max_length=64)
    display_order = models.IntegerField("Порядок отображения", default=0)
    body_template = models.ForeignKey(
        "BodyTemplate",
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="+",
        verbose_name="Шаблон тела",
    )

    class Meta:
        ordering = ["display_order", "code"]
        verbose_name = "раса"
        verbose_name_plural = "расы"

    def __str__(self):
        return self.name_ru


class BodyTemplate(BaseModel):
    """
    Шаблон тела (набор зон). Персонаж привязан к шаблону;
    зоны тела берутся через body_template.body_zones.
    """

    code = models.CharField("Код", max_length=64, unique=True, db_index=True)
    name = models.CharField("Название", max_length=128)
    race = models.ForeignKey(
        Race,
        on_delete=models.CASCADE,
        related_name="body_templates",
        verbose_name="Раса",
    )

    class Meta:
        verbose_name = "Шаблон тела"
        verbose_name_plural = "Шаблоны тела"
        ordering = ["code"]

    def __str__(self) -> str:
        return f"{self.name} ({self.code})"


class BodyZoneGroup(BaseModel):
    """
    Группа зон тела: «Голова и шея», «Верхняя часть корпуса» и т.п.
    Привязана к шаблону тела. Используется для UI и логической группировки зон.
    """

    body_template = models.ForeignKey(
        BodyTemplate,
        on_delete=models.CASCADE,
        related_name="body_zone_groups",
        verbose_name="Шаблон тела",
    )
    code = models.CharField("Код", max_length=50)
    name = models.CharField("Название", max_length=100)
    sort_order = models.PositiveIntegerField("Порядок", default=0)

    class Meta:
        verbose_name = "Группа зон тела"
        verbose_name_plural = "Группы зон тела"
        unique_together = ["body_template", "code"]
        ordering = ["sort_order"]

    def __str__(self) -> str:
        return f"{self.body_template.code}: {self.name}"


class BodyZone(BaseModel):
    """
    Конкретная зона тела шаблона.

    Примеры (человек):
      zone_id=11: Макушка, max_free_layers=5
      zone_id=57: Локтевой сгиб (левая), max_free_layers=3
      zone_id=67: Кисть руки (левая), max_free_layers=5

    zone_id уникален в пределах body_template.
    """

    body_template = models.ForeignKey(
        BodyTemplate,
        on_delete=models.CASCADE,
        related_name="body_zones",
        verbose_name="Шаблон тела",
    )
    zone_group = models.ForeignKey(
        BodyZoneGroup,
        on_delete=models.CASCADE,
        related_name="zones",
        verbose_name="Группа зон",
    )
    zone_id = models.PositiveIntegerField(
        "ID зоны",
        help_text="Числовой идентификатор: 11, 12... 88",
    )
    name = models.CharField("Название", max_length=200)
    max_free_layers = models.PositiveIntegerField(
        "Макс. слоёв без штрафа",
        default=5,
        help_text="После превышения — штрафы к скорости и т.д.",
    )

    class Meta:
        verbose_name = "Зона тела"
        verbose_name_plural = "Зоны тела"
        unique_together = ["body_template", "zone_id"]
        ordering = ["zone_id"]
        indexes = [
            models.Index(fields=["body_template", "zone_id"]),
        ]

    def __str__(self) -> str:
        return f"[{self.zone_id}] {self.name}"


class DamageType(BaseModel):
    """
    Тип урона. Примеры: slashing (рубящий), piercing (колющий),
    blunt (дробящий), fire (огонь), cold (холод).
    """

    code = models.CharField("Код", max_length=50, unique=True)
    name = models.CharField("Название", max_length=100)
    description = models.TextField("Описание", blank=True, default="")
    icon = models.CharField(
        "Иконка (имя файла/спрайта)",
        max_length=255,
        blank=True,
        default="",
    )

    class Meta:
        verbose_name = "Тип урона"
        verbose_name_plural = "Типы урона"
        ordering = ["name"]

    def __str__(self) -> str:
        return self.name


class Perk(BaseModel):
    """
    Перки (достижение/особенность). Имеет код (code), название, описание и стоимость
    в очках навыков (cost). Может быть активным или отключённым (is_active).
    """

    code = models.CharField("Code", max_length=64, unique=True)
    name_ru = models.CharField("Название (RU)", max_length=128)
    description = models.TextField("Описание", blank=True)
    cost = models.PositiveSmallIntegerField("Стоимость", default=1)
    is_active = models.BooleanField("Активен", default=True)

    class Meta:
        ordering = ["code"]
        verbose_name = "перк"
        verbose_name_plural = "перки"

    def __str__(self):
        return self.name_ru


class Skill(BaseModel):
    """
    Навык персонажа. Относится к одной из категорий (бой, социальные, ремесло, магия),
    code используется в формулах и в proficiencies.
    """

    CATEGORY_COMBAT = "combat"
    CATEGORY_SOCIAL = "social"
    CATEGORY_CRAFTS = "crafts"
    CATEGORY_MAGIC = "magic"
    CATEGORY_CHOICES = [
        (CATEGORY_COMBAT, "Бой"),
        (CATEGORY_SOCIAL, "Социальные"),
        (CATEGORY_CRAFTS, "Ремесло"),
        (CATEGORY_MAGIC, "Магия"),
    ]

    code = models.CharField("Code", max_length=64, unique=True)
    name_ru = models.CharField("Название (RU)", max_length=128)
    category = models.CharField("Категория", max_length=32, choices=CATEGORY_CHOICES)
    description = models.TextField(blank=True)

    class Meta:
        ordering = ["code"]
        verbose_name = "навык"
        verbose_name_plural = "навыки"

    def __str__(self):
        return self.name_ru


class CharacterFormula(models.Model):
    """
    Формула расчёта значения от характеристик персонажа.
    key — код навыка (sword, general_magic) или производного стата (hp, mana).
    terms — массив слагаемых: {stat, coef}, {special, coef}, {skill_base, coef}
    или {constant, coef}.
    """

    key = models.CharField("Ключ", max_length=64, primary_key=True)
    terms = models.JSONField("Слагаемые", default=list)

    class Meta:
        verbose_name = "формула персонажа"
        verbose_name_plural = "формулы персонажа"

    def __str__(self):
        return f"Формула: {self.key}"

extends Resource
class_name Item
## Ресурс предмета экипировки для отображения в UI по зонам тела.
## Части тела задаются числами 1–64 (линейная нумерация).
## Зона части id: zone = (id - 1) / 8 + 1 (зоны 1–8).

@export var display_name: String = ""
## Части тела, которые предмет покрывает (значения 1–64).
@export var covered_parts: Array[int] = []

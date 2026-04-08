extends GutTest
## Unit-тесты для CharacterInventoryPopup: блок сумок и зеркальный блок хранилищ (Дом/Замок/Сундук).

const _PopupScene := preload("res://scenes/character/CharacterInventoryPopup.tscn")

var _popup: CharacterInventoryPopup


func before_each() -> void:
	_popup = _PopupScene.instantiate() as CharacterInventoryPopup
	add_child_autofree(_popup)
	await get_tree().process_frame


func test_storage_buttons_exist_and_count_three() -> void:
	assert_eq(_popup._storage_buttons.size(), 3, "Должно быть 3 кнопки хранилища: Дом, Замок, Сундук")


func test_storage_items_container_exists() -> void:
	assert_not_null(_popup._storage_items_container, "Контейнер списка предметов хранилища должен существовать")


func test_open_for_character_does_not_crash() -> void:
	_popup.open_for_character("test-id", "Тест")
	await get_tree().process_frame
	# Проверяем, что заголовок обновился и окно показано
	assert_true(_popup.visible, "Боковое меню должно быть видимым после open_for_character")
	assert_true(_popup.title_label.text.contains("Тест"), "Заголовок должен содержать имя персонажа")


func test_storage_button_labels() -> void:
	assert_eq(_popup._storage_buttons[0].text, "Дом", "Первая кнопка — Дом")
	assert_eq(_popup._storage_buttons[1].text, "Замок", "Вторая кнопка — Замок")
	assert_eq(_popup._storage_buttons[2].text, "Сундук", "Третья кнопка — Сундук")

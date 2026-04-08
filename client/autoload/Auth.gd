extends Node
## Singleton (autoload): хранение JWT access/refresh в памяти.
## TODO: secure storage — сохранять токены на диск (например, шифрованный config) и восстанавливать при старте.

var access_token: String = ""
var refresh_token: String = ""

## ID персонажа для фокуса после возврата (например, только что созданного). 0 = не задан.
var pending_focus_character_id: int = 0

## Текущий выбранный персонаж для входа в мир (устанавливается на CharacterSelect по «Войти»). 0 = не задан.
var current_character_id: int = 0
var current_character_name: String = ""

## Текущий мир после входа (устанавливается при успешном enter world). 0 = не задан.
var current_world_id: int = 0


func is_logged_in() -> bool:
	return access_token != ""


func auth_header() -> PackedStringArray:
	if access_token.is_empty():
		return PackedStringArray()
	return PackedStringArray(["Authorization: Bearer %s" % access_token])


func set_tokens(access: String, refresh: String) -> void:
	access_token = access
	refresh_token = refresh


func clear() -> void:
	access_token = ""
	refresh_token = ""
	pending_focus_character_id = 0
	current_character_id = 0
	current_character_name = ""
	current_world_id = 0

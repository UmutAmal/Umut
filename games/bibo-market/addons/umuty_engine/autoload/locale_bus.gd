extends Node

signal locale_changed(locale: String)

const SETTINGS_PATH := "user://umuty_locale_settings.json"

var _locale := "en"
var _catalogs: Array[Dictionary] = []


func _ready() -> void:
	_load_settings()


func configure_catalogs(paths: Array) -> void:
	_catalogs.clear()
	for path in paths:
		var catalog := _load_catalog(str(path))
		if not catalog.is_empty():
			_catalogs.append(catalog)
	emit_signal("locale_changed", _locale)


func set_locale(locale_code: String) -> void:
	var normalized := "tr" if locale_code.to_lower().begins_with("tr") else "en"
	if _locale == normalized:
		emit_signal("locale_changed", _locale)
		return
	_locale = normalized
	_save_settings()
	emit_signal("locale_changed", _locale)


func toggle_locale() -> void:
	set_locale("tr" if _locale == "en" else "en")


func get_locale() -> String:
	return _locale


func translate_text(key: String, params: Dictionary = {}) -> String:
	var translated := _lookup(_locale, key)
	if translated == key:
		translated = _lookup("en", key)
	for param_key in params.keys():
		translated = translated.replace("{%s}" % str(param_key), str(params[param_key]))
	return translated


func _lookup(locale_code: String, key: String) -> String:
	for catalog in _catalogs:
		var locales := catalog.get("locales", {})
		if locales.has(locale_code) and locales[locale_code].has(key):
			return str(locales[locale_code][key])
	return key


func _load_catalog(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed
	return {}


func _load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary and parsed.has("locale"):
		_locale = "tr" if str(parsed["locale"]).to_lower().begins_with("tr") else "en"


func _save_settings() -> void:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if not file:
		return
	file.store_string(JSON.stringify({"locale": _locale}, "\t"))

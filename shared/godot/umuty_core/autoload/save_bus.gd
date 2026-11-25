extends Node

var _game_id := "umuty_generic"
var _state: Dictionary = {}


func configure(game_id: String, defaults: Dictionary) -> void:
	if _game_id != game_id or _state.is_empty():
		_game_id = game_id
		load_state(defaults)


func load_state(defaults: Dictionary = {}) -> Dictionary:
	var baseline := defaults.duplicate(true)
	var path := _save_path()
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file:
			var parsed = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				baseline.merge(parsed, true)
	_state = baseline
	return _state


func save_state() -> void:
	var file := FileAccess.open(_save_path(), FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(_state, "\t"))


func get_value(key: String, fallback = null):
	return _state.get(key, fallback)


func set_value(key: String, value) -> void:
	_state[key] = value
	save_state()


func bump_to_stage(stage_id: int) -> void:
	var current := int(_state.get("highest_stage", 1))
	if stage_id > current:
		_state["highest_stage"] = stage_id
		save_state()


func full_state() -> Dictionary:
	return _state.duplicate(true)


func _save_path() -> String:
	return "user://%s.save" % _game_id

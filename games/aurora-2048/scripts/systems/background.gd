class_name AuroraBackground
extends CanvasLayer
## Full-screen animated aurora backdrop; colors come from the active theme.

var _rect: ColorRect
var _mat: ShaderMaterial

func _ready() -> void:
	layer = -10
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://shaders/aurora.gdshader"):
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/aurora.gdshader")
		_rect.material = _mat
	else:
		_rect.color = Color("#0A0814")
	add_child(_rect)
	apply_theme()

func apply_theme() -> void:
	if _mat == null:
		return
	var b := AuroraTheme.bg()
	_mat.set_shader_parameter("top_col", b["top"])
	_mat.set_shader_parameter("bottom_col", b["bottom"])
	_mat.set_shader_parameter("aur_a", b["a"])
	_mat.set_shader_parameter("aur_b", b["b"])
	_mat.set_shader_parameter("aur_c", b["c"])

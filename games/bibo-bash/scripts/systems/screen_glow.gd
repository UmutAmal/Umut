class_name ScreenGlow
extends CanvasLayer
## Signature-moment screen: a tinted edge glow that pulses once and fades. Cheap canvas
## shader, no per-frame GDScript once the tween runs. pulse() from anywhere:
##   ScreenGlow.attach(self).pulse(Color("#FFD166"), 0.4, 1.2)

var _rect: ColorRect
var _mat: ShaderMaterial
var _tw: Tween

static func attach(host: Node) -> ScreenGlow:
	var g := ScreenGlow.new()
	host.add_child(g)
	return g

func _ready() -> void:
	layer = 15
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform float amount = 0.0;
uniform vec3 tint = vec3(1.0, 0.8, 0.3);
void fragment() {
	float d = distance(UV, vec2(0.5, 0.5));
	float edge = smoothstep(0.28, 0.74, d);
	COLOR = vec4(tint, edge * amount);
}
"""
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_rect.material = _mat
	add_child(_rect)

## One pulse: jump to `amount`, breathe down to 0 over `secs`.
func pulse(tint: Color, amount: float, secs: float) -> void:
	_mat.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	_mat.set_shader_parameter("amount", amount)
	if _tw and _tw.is_valid():
		_tw.kill()
	_tw = create_tween()
	_tw.tween_method(func(v: float) -> void: _mat.set_shader_parameter("amount", v),
		amount, 0.0, secs) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))

extends Node2D
## Kısa ömürlü darbe patlaması: genişleyen halka + radyal dikenler + parlak çekirdek.
## vtoken hasar algıladığında BattleView.hit_spark() bunu yaratır; kendini animasyonlar & siler.

var color := Color("#FF5A4D")
var radius := 54.0
var _t := 0.0   # 0..1 ilerleme

func _ready() -> void:
	z_index = 60
	var tw := create_tween()
	# Süre ölçekten (`solma` = 0,40; ölçülen 0,42). EĞRİ ölçeğe bağlanmadı:
	# QUART+OUT halkayı patlar gibi açıp sert söndürür, SINE+OUT yumuşatır
	# ve darbe hissini alır. Bu, ölçeğin KAPSAMADIĞI bir VFX eğrisidir.
	tw.tween_method(_set_t, 0.0, 1.0, Hareket.sure("solma")) \
		.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.tween_callback(queue_free)

func _set_t(v: float) -> void:
	_t = v
	queue_redraw()

func _draw() -> void:
	var e := 1.0 - _t                     # sönüm
	var r := radius * (0.18 + _t * 1.05)  # genişleyen yarıçap
	# genişleyen ince halka
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(color.r, color.g, color.b, e * 0.75), 6.0 * e + 1.0, true)
	# parlak çekirdek flaşı (beyaz→renk)
	draw_circle(Vector2.ZERO, radius * 0.55 * e, Color(1, 1, 1, e * 0.7))
	draw_circle(Vector2.ZERO, radius * 0.38 * e, Color(color.r, color.g, color.b, e * 0.9))
	# radyal dikenler (yıldız patlaması)
	for i in 9:
		var a := TAU * float(i) / 9.0 + _t * 0.5
		var dir := Vector2(cos(a), sin(a))
		var inner := r * 0.68
		var outer := r * (1.08 + 0.28 * sin(float(i) * 1.7))
		draw_line(dir * inner, dir * outer, Color(color.r, color.g, color.b, e * 0.7), 3.2 * e + 0.8, true)

extends Node2D
## Düşman jetonunun ardında nabız atan tehdit halesi — "bu şey sıra sende saldıracak"
## telegrafı. vtoken düşman (kırmızımsı + atk>0) tokenları için yaratır. Tokenı HAREKET
## ETTİRMEZ (dokunma hit-rect'leri sabit kalsın), ayrı düğüm olarak arkada (z=-1) çizilir.

var color := Color("#FF4436")
var radius := 70.0
var _t := 0.0

func _ready() -> void:
	# z_index KULLANMA: negatif z opak sahne backdrop'ının arkasına iter. _card_layer içinde
	# tokendan ÖNCE eklendiğimiz için ağaç-sırası bizi doğal olarak tokenın arkasına koyar.
	var tw := create_tween().set_loops()
	tw.tween_method(_tick, 0.0, 1.0, 1.7)

func _tick(v: float) -> void:
	_t = v
	queue_redraw()

func _draw() -> void:
	var pulse := 0.5 - 0.5 * cos(_t * TAU)          # 0→1→0 yumuşak nabız
	# soluk aura (tokenın ardında hafif kızıllık)
	for i in 3:
		var r := radius * (0.66 + 0.16 * float(i)) * (0.95 + 0.08 * pulse)
		draw_circle(Vector2.ZERO, r, Color(color.r, color.g, color.b, (0.09 + 0.11 * pulse) * (1.0 - float(i) * 0.28)))
	# net nabız reticle'ı (hedef-kilidi) — sıcak sahnelerde de okunur
	var rr := radius * (0.92 + 0.12 * pulse)
	var a := 0.30 + 0.45 * pulse
	var c := Color(color.r, color.g, color.b, a)
	draw_arc(Vector2.ZERO, rr, 0.0, TAU, 52, c, 2.6, true)
	draw_arc(Vector2.ZERO, rr * 1.14, 0.0, TAU, 52, Color(color.r, color.g, color.b, a * 0.5), 1.6, true)
	# köşe tik işaretleri (nişangâh)
	for k in 8:
		var ang := TAU * float(k) / 8.0 + PI / 8.0
		var d := Vector2(cos(ang), sin(ang))
		draw_line(d * rr * 0.84, d * rr * 1.05, c, 2.2, true)

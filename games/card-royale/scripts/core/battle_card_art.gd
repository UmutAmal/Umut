class_name BattleCardArt
extends Control
## Prosedürel savaş-kartı / jeton kontrolü. `data` sözlüğünü BattleArt ile çizer.
## mode="card" → tam kart (çerçeve+ikon+rozet+maliyet); "token" → kompakt gövde+can barı.

var data: Dictionary = {}
var mode := "card"

func setup(d: Dictionary, m := "card", sz := Vector2(128, 176)) -> void:
	data = d
	mode = m
	size = sz
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	if mode == "token":
		BattleArt.draw_token(self, size.x, size.y, data)
	else:
		BattleArt.draw_card(self, size.x, size.y, data)

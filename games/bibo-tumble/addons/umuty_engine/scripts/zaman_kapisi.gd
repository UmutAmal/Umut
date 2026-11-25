extends Node
## bibo-bash ZAMAN KANALI KAPISI — tek örnek, ağaçtan bulunur.
##
## NEDEN: bu oyunda `Engine.time_scale` ÜÇ ayrı yerden yazılıyordu
## (`hype_system.gd`, `boss_actor.gd`, `impact_feedback.gd`) ve hepsi işi
## bitince **koşulsuz `1.0`** yazıyordu. Ölçülen sonuç:
##
##   patron yavaş çekimi başlar (0.30) → araya küçük bir hit-stop girer →
##   hit-stop biter, zamanı 1.0'a çeker → PATRON YAVAŞ ÇEKİMİ ÖLÜR.
##
## Yani oyunun en görkemli anı, en sıradan anı tarafından kesiliyordu.
## Artık herkes aynı kapıdan geçer; kimse "bitirdim, düzelt" demez.
static func al(node: Node) -> Node:
	var kok := node.get_tree().get_root()
	var v := kok.get_node_or_null("UmutyZaman")
	if v == null:
		v = preload("res://addons/umuty_engine/scripts/time_fx.gd").new()
		v.name = "UmutyZaman"
		kok.add_child(v)
	return v

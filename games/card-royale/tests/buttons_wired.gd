extends SceneTree
## BUTON BAĞLANTI TESTİ — 2026-07-27'de yakalanan felaket hatanın regresyon koruması.
##
## OLAY: `CardGameBase.button()` `cb: Callable` parametresini alıyor ama `b.pressed.connect(cb)`
## satırı YOKTU. Sonuç: bu tabanı kullanan 27 oyunun TÜM butonları (oyun aksiyonları + ortak
## "‹ ANA MENÜ") tıklamaya cevap vermiyordu — oyunlar oynanamaz haldeydi.
##
## NEDEN HİÇBİR TEST YAKALAMADI: mantık testleri `end_turn()` / `new_game()` gibi metotları
## DOĞRUDAN çağırıyor, butona basmıyor. Ekran görüntüleri de butonları sapasağlam gösteriyor.
## Bu test o boşluğu kapatır: her sahnedeki her butonun pressed sinyalinde bağlantı arar.
##
## Çalıştır: godot --headless --path . -s res://tests/buttons_wired.gd

const SCENES := [
	"Meteorfall", "Spire", "CardCrawl", "CardThief", "RogueAdv", "IndiesLies", "Pirates",
	"Ccg", "Runeterra", "YuGiOh", "Magic", "PokemonTcg",
	"Arcanium", "DungeonCards", "Guardians",
	"Blackjack", "VideoPoker", "Holdem", "Baccarat", "War", "CrazyEights", "UnoLike",
	"SkipBo", "Phase10", "Hearts", "Spades", "Batak", "Euchre", "King", "Pisti",
	"Yaniv", "Casino", "GinRummy", "Rummy500", "Memory", "Pairs", "Match3", "TripleMatch",
]

var _i := 0
var _f := 0
var _node: Node
var _bad: Array = []
var _checked := 0

func _process(_dt: float) -> bool:
	_f += 1
	if _f % 3 != 0:
		return false
	if _node:
		_scan(_node)
		_node.free()
		_node = null
		_i += 1
	if _i >= SCENES.size():
		return _finish()
	var path := "res://scenes/%s.tscn" % SCENES[_i]
	if not ResourceLoader.exists(path):
		_i += 1
		return false
	_node = load(path).instantiate()
	root.add_child(_node)
	return false

## Sahnedeki her Button'u gez; pressed bağlantısı olmayanı raporla.
## (Devre dışı butonlar da bağlı olmalı — sonradan etkinleşiyorlar.)
func _scan(n: Node) -> void:
	if n is Button:
		var b := n as Button
		_checked += 1
		if b.get_signal_connection_list("pressed").is_empty():
			_bad.append("%s :: '%s'" % [SCENES[_i], b.text])
	for c in n.get_children():
		_scan(c)

func _finish() -> bool:
	var ok := _bad.is_empty()
	print("[buttons] sahne=%d buton=%d bağlantısız=%d -> %s" % [
		SCENES.size(), _checked, _bad.size(), ("PASS" if ok else "FAIL")])
	if not ok:
		for b in _bad:
			print("   BAĞLANTISIZ: %s" % b)
	quit(0 if ok else 1)
	return true

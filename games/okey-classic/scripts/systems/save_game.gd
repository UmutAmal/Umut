class_name OkeySave
extends RefCounted
## KAYDET VE DEVAM ET.
##
## Kullanıcı isteği: "oyunu kaydedip sonra devam etme gibi özellikler de olacak".
##
## NE KAYDEDİLİR: oyunun TAM durumu (eller, yığın, atılanlar, açılan perler, sıra,
## puanlar, gösterge) + bot seviyeleri. Yani kapatıp açınca masa aynen kaldığı
## yerden gelir — "yeni el dağıtıldı" hilesi yapılmaz.
##
## TEK YUVA (autosave): okey uzun oyundur; oyuncu genellikle tek masaya döner.
## Çoklu yuva gerekirse `slot` parametresi hazır.

const KEY := "okey_save"

static func store(game: OkeyGame, bot_levels: Array, slot := 0) -> void:
	var sb = Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")
	if sb == null or game == null:
		return
	sb.call("set_value", "%s_%d" % [KEY, slot], {
		"v": 1,
		"game": game.to_dict(),
		"bots": bot_levels.duplicate(),
	})
	sb.call("save_state")

static func has_save(slot := 0) -> bool:
	var sb = Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")
	if sb == null:
		return false
	var d = sb.call("get_value", "%s_%d" % [KEY, slot], {})
	return d is Dictionary and (d as Dictionary).has("game")

## Kayıtlı oyunu geri yükler. Başarısızsa null döner (bozuk kayıt oyunu kilitlemez).
static func load_game(slot := 0) -> Dictionary:
	var sb = Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")
	if sb == null:
		return {}
	var d = sb.call("get_value", "%s_%d" % [KEY, slot], {})
	if not (d is Dictionary) or not (d as Dictionary).has("game"):
		return {}
	var g := OkeyGame.new()
	if not g.from_dict((d["game"] as Dictionary)):
		return {}
	return {"game": g, "bots": (d.get("bots", []) as Array).duplicate()}

static func clear(slot := 0) -> void:
	var sb = Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")
	if sb:
		sb.call("set_value", "%s_%d" % [KEY, slot], {})
		sb.call("save_state")

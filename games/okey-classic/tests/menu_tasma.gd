extends SceneTree
## MENÜ KARTI TAŞMA ÖLÇÜMÜ — cihazda "KURALLAR" düğmesi kartın sağ kenarından
## taşıyor görünüyordu. Godot düğmeleri METİN SIĞMAZSA kendiliğinden genişler:
## `_button` `size` ve `custom_minimum_size` atasa da gerçek dikdörtgen büyür,
## yani genişlik SABİT VARSAYILAMAZ — özellikle dile göre değişen metinlerde.
##
## Bu test kartın TÜM çocuklarının gerçek dikdörtgenini ölçer ve karttan
## taşanı bildirir. Dört dilde de koşar. Exit 0 = PASS.
var _f := 0
var _m: Node
const DILLER := ["tr", "en", "de", "es", "fr"]
var _i := 0
var _hata := 0

func _initialize() -> void:
	_kur()

func _kur() -> void:
	TranslationServer.set_locale(DILLER[_i])
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)
	_f = 0

func _process(_d: float) -> bool:
	_f += 1
	if _f < 5:
		return false
	var card := _kart(_m)
	if card == null:
		print("[tasma] menü kartı bulunamadı"); quit(1); return true
	for ch in card.get_children():
		var c := ch as Control
		if c == null or not c.visible:
			continue
		var gen: float = maxf(c.size.x, c.custom_minimum_size.x)
		var sag: float = c.position.x + gen
		if sag > card.size.x + 0.5 or c.position.x < -0.5:
			var etiket: String = (c as Button).text if c is Button else String(c.name)
			print("[tasma] %s: '%s' sağ=%.1f > kart=%.1f (x=%.1f gen=%.1f)" % [
				DILLER[_i], etiket, sag, card.size.x, c.position.x, gen])
			_hata += 1
	_m.queue_free()
	_i += 1
	if _i < DILLER.size():
		_kur()
		return false
	if _hata > 0:
		print("[tasma] %d taşma" % _hata); quit(1); return true
	print("[tasma] %d dil · kart taşması yok" % DILLER.size())
	quit(0)
	return true

func _kart(n: Node) -> Panel:
	for c in n.get_children():
		if c is Panel and (c as Panel).size.x > 300.0:
			return c as Panel
		var alt := _kart(c)
		if alt != null:
			return alt
	return null

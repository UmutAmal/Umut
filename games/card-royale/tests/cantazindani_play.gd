extends SceneTree
## Card Crawl (Scoundrel): monster damage bare + with a weapon, weapon equip + cap, potion heal.

var _v: Node
var _f := 0

func _c(r: int, s: int) -> PlayingCard:
	return PlayingCard.new(r, s, true)

func _refill3() -> Array:
	return [_c(2, PlayingCard.Suit.CLUBS), _c(3, PlayingCard.Suit.CLUBS), _c(4, PlayingCard.Suit.CLUBS)]

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/CantaZindani.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	_v.new_game()
	var deal_ok: bool = _v._room.size() == 4 and _v._hp == 20 and _v._deck.size() == 40

	# monster bare: 8♠ → −8
	_v._room = [_c(8, PlayingCard.Suit.SPADES), _c(2, PlayingCard.Suit.CLUBS)]
	_v._hp = 20
	_v._weapon = 0
	_v._over = false
	_v._deck = _refill3()
	_v.resolve(0)
	var monster_ok: bool = _v._hp == 12

	# weapon equip: 7♦
	_v._room = [_c(7, PlayingCard.Suit.DIAMONDS), _c(2, PlayingCard.Suit.CLUBS)]
	_v._weapon = 0
	_v._over = false
	_v._deck = _refill3()
	_v.resolve(0)
	var weapon_ok: bool = _v._weapon == 7

	# weapon soak: weapon 7 vs 5♠ → 0 damage, cap drops to 5
	_v._room = [_c(5, PlayingCard.Suit.SPADES), _c(2, PlayingCard.Suit.CLUBS)]
	_v._hp = 20
	_v._weapon = 7
	_v._weapon_cap = 99
	_v._over = false
	_v._deck = _refill3()
	_v.resolve(0)
	var soak_ok: bool = _v._hp == 20 and _v._weapon_cap == 5

	# potion: 6♥ heals +6
	_v._room = [_c(6, PlayingCard.Suit.HEARTS), _c(2, PlayingCard.Suit.CLUBS)]
	_v._hp = 10
	_v._potion_used = false
	_v._over = false
	_v._deck = _refill3()
	_v.resolve(0)
	var potion_ok: bool = _v._hp == 16

	var ok: bool = deal_ok and monster_ok and weapon_ok and soak_ok and potion_ok
	print("[crawl] deal=%s monster=%s weapon=%s soak=%s potion=%s -> %s" % [
		str(deal_ok), str(monster_ok), str(weapon_ok), str(soak_ok), str(potion_ok), ("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

## TESTİ İDEMPOTENT YAP — kendi ön koşulunu kur.
## NEDEN: kayıt kalıcı olduğu için testler ardışık koşularda BİRİKEN durumla karşılaşıyordu.
## Ölçüldü (bibo-market/smoke_boot, aynı sanal-kutuda 6 koşu):
##   coins=135 → 300 → 495 → 820(FAIL) → 1075 → çöküş
## Yani test ilk üç koşuda yeşil, dördüncüde kırmızı. Bir test kendi ön koşulunu
## kurmuyorsa verdiği yeşil bilgi taşımaz.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)

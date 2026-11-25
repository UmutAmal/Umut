extends SceneTree
## King: kontrat cezaları (kupa −30, kız −100, rıfkı −320); 4 kontrat sonrası kazanan.
var _v: Node
var _f := 0
func _c(r: int, s: int) -> PlayingCard: return PlayingCard.new(r, s)
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/King.tscn").instantiate()
	root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	# Kupa Almaz kontratı: kupa 30, diğer 0
	_v._ci = 1
	var kupa_ok: bool = _v.card_points(_c(5, PlayingCard.Suit.HEARTS)) == 30 and _v.card_points(_c(5, PlayingCard.Suit.SPADES)) == 0
	# Kız Almaz
	_v._ci = 2
	var kiz_ok: bool = _v.card_points(_c(12, PlayingCard.Suit.CLUBS)) == 100 and _v.card_points(_c(11, PlayingCard.Suit.CLUBS)) == 0
	# Rıfkı: K♥ = 320
	_v._ci = 3
	var rifki_ok: bool = _v.card_points(_c(13, PlayingCard.Suit.HEARTS)) == 320 and _v.card_points(_c(13, PlayingCard.Suit.SPADES)) == 0
	# El Almaz: on_hand_end _tricks''ten ceza yazar
	_v._ci = 0
	_v._total = [0,0,0,0]
	_v._round = [0,0,0,0]
	_v._tricks = [3,5,3,2]
	_v.on_hand_end()
	var el_ok: bool = _v._total[1] == 250 and _v._total[0] == 150  # 5*50, 3*50; sonra _ci=1''e geçer
	var ok: bool = kupa_ok and kiz_ok and rifki_ok and el_ok
	print("[king] kupa=%s kiz=%s rifki=%s elalmaz=%s -> %s" % [str(kupa_ok),str(kiz_ok),str(rifki_ok),str(el_ok),("PASS" if ok else "FAIL")])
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

extends CardGameBase
## Çanta Zindanı (Scoundrel-tarzı) roguelike. A room of 4 cards: ♠♣ are monsters (fight bare or
## with your weapon), ♦ is a new weapon, ♥ is a potion (one heals per room). A weapon can only
## slay monsters weaker than its last kill. Clear the 44-card dungeon without dropping to 0 HP.

const CW := 130.0
const CH := 182.0

var _deck: Array = []
var _room: Array = []
var _hp := 20
var _weapon := 0
var _weapon_cap := 99      # weapon can only hit monsters weaker than this
var _potion_used := false
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _stat: Label
var _info: Label

func _ready() -> void:
	_chrome("ÇANTA ZİNDANI")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 660), Vector2(720, 40), 26, Color("#FFE07A"))
	_stat = label(_bar, "", Vector2(0, 760), Vector2(720, 40), 30, Color("#A5D6A7"))
	button("YENİ", Vector2(260, alt_y(1104)), Vector2(200, 74), func(): new_game())
	new_game()

func _val(c: PlayingCard) -> int:
	return 14 if c.rank == 1 else c.rank      # ace high

func new_game() -> void:
	_deck = []
	for c in Deck.standard(true):
		# Scoundrel deck: all ♠♣, plus ♥ and ♦ only 2..10 (no red faces/aces)
		if c.suit == PlayingCard.Suit.SPADES or c.suit == PlayingCard.Suit.CLUBS:
			_deck.append(c)
		elif c.rank >= 2 and c.rank <= 10:
			_deck.append(c)
	Deck.shuffle(_deck, _rng)
	_room = []
	_hp = 20
	_weapon = 0
	_weapon_cap = 99
	_potion_used = false
	_over = false
	_msg = tr("BİR KART SEÇ")
	_deal_room()
	_render()

func _deal_room() -> void:
	while _room.size() < 4 and not _deck.is_empty():
		_room.append(_deck.pop_back())
	_potion_used = false

func resolve(i: int) -> void:
	if _over or i < 0 or i >= _room.size():
		return
	var c: PlayingCard = _room[i]
	var v := _val(c)
	var s := c.suit
	if s == PlayingCard.Suit.SPADES or s == PlayingCard.Suit.CLUBS:
		if _weapon > 0 and v < _weapon_cap:
			_hp -= maxi(0, v - _weapon)
			_weapon_cap = v
		else:
			_hp -= v
		_juice.play("invalid", 0.8, -6.0)
	elif s == PlayingCard.Suit.DIAMONDS:
		_weapon = v
		_weapon_cap = 99
		_juice.play("place", 1.0, -4.0)
	else:   # hearts = potion
		if not _potion_used:
			_hp = mini(20, _hp + v)
			_potion_used = true
		_juice.play("win", 1.05, -6.0)
	_room.remove_at(i)
	if _hp <= 0:
		_hp = 0
		_over = true
		_msg = tr("ÖLDÜN")
		_render()
		return
	# carry the last card; refill the room from the deck
	if _room.size() <= 1:
		_deal_room()
	if _deck.is_empty() and _room.is_empty():
		_over = true
		_msg = tr("ZİNDAN TEMİZ!")
		celebrate("KAZANDIN!")
	_render()

func _room_x(i: int) -> float:
	var n := maxi(_room.size(), 1)
	var step := minf(CW + 14.0, (720.0 - 40.0) / float(n))
	return (720.0 - (step * (n - 1) + CW)) * 0.5 + i * step

func _input(event: InputEvent) -> void:
	if _over:
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for i in _room.size():
		if Rect2(Vector2(_room_x(i), 360), Vector2(CW, CH)).has_point(p):
			resolve(i)
			return

func _render() -> void:
	clear_cards()
	for i in _room.size():
		card_node(_room[i], Vector2(_room_x(i), 360), CW, CH)
	if _info:
		_info.text = _msg
	if _stat:
		var w := tr("yok") if _weapon == 0 else "%d (≤%d)" % [_weapon, (_weapon_cap if _weapon_cap < 99 else 99)]
		_stat.text = tr("♥ %d/20      🗡 %s      ZİNDAN: %d") % [_hp, w, _deck.size()]

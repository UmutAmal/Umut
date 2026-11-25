class_name PlayingCard
extends RefCounted
## One immutable-ish playing card: rank 1..13 (A..K), suit 0..3, and a face-up flag.
## Pure data — the view (CardArt) draws it; game rules read it. Shared by every game.

enum Suit { SPADES, HEARTS, DIAMONDS, CLUBS }

var rank := 1        # 1=A, 11=J, 12=Q, 13=K
var suit := 0        # Suit
var face_up := false
var uid := ""        # unique per physical card (two decks share suit/rank but not uid)

func _init(r := 1, s := 0, up := false) -> void:
	rank = r
	suit = s
	face_up = up

## Hearts + diamonds are red; spades + clubs are black.
func is_red() -> bool:
	return suit == Suit.HEARTS or suit == Suit.DIAMONDS

func rank_label() -> String:
	match rank:
		1: return "A"
		11: return "J"
		12: return "Q"
		13: return "K"
		_: return str(rank)

func suit_label() -> String:
	return ["♠", "♥", "♦", "♣"][suit]

## Stable id for saves / lookups, e.g. "1_13" = King of Hearts.
func id() -> String:
	return "%d_%d" % [suit, rank]

func clone() -> PlayingCard:
	return PlayingCard.new(rank, suit, face_up)

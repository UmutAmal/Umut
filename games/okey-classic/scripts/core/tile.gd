class_name OkeyTile
extends RefCounted
## Tek bir okey taşı. SAF VERİ — düğüm yok, sahne yok, çizim yok.
##
## TÜRK OKEYİ TAŞ TAKIMI (106 taş):
##   4 renk × 13 sayı × 2 kopya = 104 taş
##   + 2 SAHTE OKEY (üstünde yıldız/joker işareti olan renksiz taş)
##
## "OKEY" SABİT BİR TAŞ DEĞİLDİR — her elde GÖSTERGE'ye göre belirlenir:
##   gösterge açılır → aynı renkte BİR ÜST sayı o elin okeyidir
##   gösterge 13 ise → aynı rengin 1'i okey olur (başa döner)
## Sahte okeyler o elin okeyinin YERİNE geçer (yani gerçek okey taşı gibi davranır),
## gerçek okey taşları ise JOKER olur. Bu, kuralın en çok yanlış kodlanan yeridir.

## NOT: `Color` Godot'un YERLEŞİK tipidir; enum adı `TileColor` olmalı.
enum TileColor { YELLOW, BLUE, BLACK, RED }

## Renk adları — SABİT İÇİNDE `tr()` ÇAĞRILAMAZ.
## Çeviri KULLANIM yerinde yapılır (bkz. `etiket()`). Sabit içine `tr()` konursa
## GDScript "const ifadesi çalışma anı çağrısı içeremez" diye ayrıştırma hatası
## verir; ayrıca konsa bile dil yükleme anında donar, oyuncu dili değiştirince
## renk adı Türkçe kalırdı.
const COLOR_NAMES := ["sarı", "mavi", "siyah", "kırmızı"]
const COLOR_HEX := ["#F2C230", "#3A8FE0", "#2B2F3A", "#E0483A"]

var color: int          # TileColor; sahte okeyde -1
var number: int         # 1..13; sahte okeyde 0
var is_false_joker: bool = false   # sahte okey (yıldızlı taş)
var copy: int = 0       # 0 veya 1 — aynı taşın iki kopyası ayırt edilebilsin

func _init(c := 0, n := 1, cp := 0, fake := false) -> void:
	color = -1 if fake else c
	number = 0 if fake else n
	copy = cp
	is_false_joker = fake

## Bu taş, verilen göstergeye göre OKEY mi?
## Sahte okey DEĞİLDİR — sahte okey okeyin yerine geçer ama kendisi okey taşı değildir.
func is_okey(indicator: OkeyTile) -> bool:
	if is_false_joker or indicator == null:
		return false
	return color == indicator.color and number == _okey_number(indicator.number)

## Bu taş bir JOKER gibi mi davranır? (yani herhangi bir taşın yerine geçer)
##
## KURAL: sahte okey → EVET (okeyin yerine geçer, dolayısıyla joker gibi kullanılır)
##        gerçek okey taşı → EVET (okey jokerdir)
func is_joker(indicator: OkeyTile) -> bool:
	return is_false_joker or is_okey(indicator)

static func _okey_number(indicator_number: int) -> int:
	# 13'ün bir üstü 1'dir — sayı dizisi başa sarar
	return 1 if indicator_number >= 13 else indicator_number + 1

## Puan değeri (101 Okey'de açılış hesabı için). Okey ve sahte okey, yerine geçtiği
## taşın değerini alır — bu yüzden değer HESAP SIRASINDA dışarıdan verilir.
func value() -> int:
	return number

func key() -> String:
	return "J%d" % copy if is_false_joker else "%d-%d-%d" % [color, number, copy]

func label() -> String:
	return "★" if is_false_joker else "%s %d" % [tr(COLOR_NAMES[color]), number]

func equals_face(other: OkeyTile) -> bool:
	if other == null:
		return false
	if is_false_joker or other.is_false_joker:
		return is_false_joker and other.is_false_joker
	return color == other.color and number == other.number


## Anahtardan taş kur (kayıttan yükleme ve v1.1'de ağdan gelen durum için).
## `key()` ile birebir simetrik olmalı — aksi hâlde kayıt sessizce bozulur.
static func from_key(k: String) -> OkeyTile:
	if k.begins_with("J"):
		return OkeyTile.new(0, 0, int(k.substr(1)), true)
	var parts := k.split("-")
	if parts.size() != 3:
		return null
	return OkeyTile.new(int(parts[0]), int(parts[1]), int(parts[2]), false)

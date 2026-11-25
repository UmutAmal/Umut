## PALET — oyunun TEK renk kaynağı.
##
## NEDEN VAR
## =========
## 2026-10-16 ölçümü: sekiz oyunda 1828 benzersiz renk, ΔE<6 ile 904 ayırt
## edilebilir küme, bunların 705'i TEK KULLANIMLIK. Depoda paylaşılan tek bir
## renk kaynağı yoktu (0 adet .tres); her dosya kendi rengini yazıyordu ve aynı
## "altın" altı farklı RGB değerindeydi. Sahibin "her biri bağımsız" teşhisinin
## en geniş yüzeyi buydu.
##
## YAPI
## ====
## İki katman — tasarım sistemlerinin standart ayrımı:
##
##   İLKEL (primitive):  ton ailesi × 9 değer kademesi (k100 açık … k900 koyu)
##                       Çapa k500'dedir ve oyunun EN ÇOK KULLANILAN rengidir,
##                       aynen korunur. Aşağısı shade, yukarısı tint.
##
##   ANLAMSAL (semantic): `zemin`, `metin`, `vurgu`, `uyari`, `basari`, `panel`,
##                       `kenar`, `golge` — hepsi bir ilkel belirtece İŞARET EDER.
##                       Kod anlamsal olanı kullanır; ilkeli doğrudan kullanmaz.
##
## Neden iki katman: tema değişince anlamsal eşleme değişir, ilkel rampa kalır.
## Tek katman olsaydı her tema için 54 rengi yeniden yazmak gerekirdi.
##
## DEĞER RENKTEN ÖNCE GELİR
## ========================
## Rampa, türün HEDEF DEĞER BANDINA yerleştirilir (merge/koşu aydınlık, nişancı
## karanlık — sahibin 2026-10-16 kararı). Ölçülen farkımız renk değil değerdi:
## rakip %8 koyu / %59 açık, biz %49 / %9.
##
## KULLANIM
## ========
##     var p: Palet = load("res://assets/palet.tres")
##     panel.bg_color = p.al("zemin")          # anlamsal — tercih edilen
##     ikon.modulate  = p.ilkel("h040", "k300") # ilkel — yalnız rampa gerekirse
##
## Üretici: `python3 tools/qa/palet.py <oyun> --yaz`
## Kapı:    `python3 tools/qa/palet.py --kapi`   (ΔE<6 küme ≤12 olmalı)
class_name Palet
extends Resource

## Türün değer bandı: "aydinlik" · "orta" · "karanlik"
@export var tur_bandi: String = "orta"
## Hedef koyu piksel oranı (L*<25) — kapı bunu denetler
@export var hedef_koyu: float = 0.15
## Hedef açık piksel oranı (L*>75)
@export var hedef_acik: float = 0.45

## İlkel rampalar: { "h040": [k900 … k100], "notr": [...] }
## Her dizi 9 renk taşır, koyudan açığa.
@export var rampalar: Dictionary = {}

## Anlamsal eşleme: { "zemin": "notr.k200", "vurgu": "h040.k500", … }
@export var roller: Dictionary = {}

const KADEME := ["k900", "k800", "k700", "k600", "k500", "k400", "k300", "k200", "k100"]

## Anlamsal belirteçten renk. Tanımsız rol MAGENTA döner — sessizce
## yanlış renk vermek yerine ekranda bağırsın (sessiz yol kusuru üretme).
func al(rol: String) -> Color:
	var yol: String = String(roller.get(rol, ""))
	if yol.is_empty():
		push_warning("Palet: tanımsız rol '%s'" % rol)
		return Color.MAGENTA
	var parca := yol.split(".")
	if parca.size() != 2:
		push_warning("Palet: bozuk yol '%s'" % yol)
		return Color.MAGENTA
	return ilkel(parca[0], parca[1])

## İlkel rampadan renk.
func ilkel(aile: String, kademe: String) -> Color:
	if not rampalar.has(aile):
		push_warning("Palet: tanımsız aile '%s'" % aile)
		return Color.MAGENTA
	var i := KADEME.find(kademe)
	if i < 0:
		push_warning("Palet: tanımsız kademe '%s'" % kademe)
		return Color.MAGENTA
	var r: Array = rampalar[aile]
	if i >= r.size():
		return Color.MAGENTA
	return r[i]

## Bir rolün rampasında komşu kademe — vurgu/basılı durum için.
## adim>0 açığa, adim<0 koyuya gider; rampanın dışına taşmaz.
func kaydir(rol: String, adim: int) -> Color:
	var yol: String = String(roller.get(rol, ""))
	if yol.is_empty():
		return Color.MAGENTA
	var parca := yol.split(".")
	if parca.size() != 2:
		return Color.MAGENTA
	var i: int = KADEME.find(parca[1])
	if i < 0:
		return Color.MAGENTA
	return ilkel(parca[0], KADEME[clampi(i + adim, 0, KADEME.size() - 1)])

## Tanımlı tüm rol adları — denetim araçları için.
func rol_adlari() -> Array:
	return roller.keys()

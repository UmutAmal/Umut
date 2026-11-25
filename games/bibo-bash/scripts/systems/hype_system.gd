extends Node

class_name HypeSystem
## Tracks the chaos score ("Hype"), a decaying combo multiplier, and event counters.

const ZAMAN := preload("res://addons/umuty_engine/scripts/zaman_kapisi.gd")

signal changed(score: int, combo: int)

var combo_window := 2.0   # ŞOVMEN kostümü uzatır

## ── ÇARPAN TAVANI — HEDEF DEĞERİNİ GERİ GETİREN ŞEY ────────────────────────
##
## ÖLÇÜLEN KUSUR (2026-09-30, `tools/qa/denge_bb.py`): `score += base * combo`
## ve `combo` SINIRSIZ büyüyordu — 60 saniyelik bir turda 313'e çıkıyor. Skor
## böylece yumruk sayısının KARESİYLE artıyor, hedef değerleri (NPC arketipleri
## 15–50, kırılabilirler ~50) ise yalnız doğrusal katkı veriyor ve tamamen
## boğuluyordu.
##
## Sıfır-hipotezi kontrolü bunu kanıtladı: 60 saniye YERİNDE DURUP yumruk atan
## bot **1.014.333** puan aldı, düzgün oynayan bot 1.050.025 — yani oynamanın
## katkısı %3,4. (Iskaların zinciri beslemesi düzeltildikten sonra bile 650k'ya
## karşı 671k, %97: arenada 329 NPC var, kalabalıkta yerinde durmak bile
## bağlanıyor.) Üstelik `main.gd:169` kaybedilen turda bile skorun YARISINI
## kozmetik paraya çeviriyor, yani bu bir kozmetik çiftçiliği yoluydu.
##
## Tavan konunca çarpan bir yerde durur ve `base` yeniden belirleyici olur:
## tavanda 50 puanlık bir hedef 400, 15 puanlık bir hedef 120 eder. Hedef
## SEÇMEK yeniden bir karar hâline gelir — sistemin baştan vaat ettiği şey buydu.
##
## Sayaç KAPSAM DIŞI: `combo` ve `peak_combo` sınırsız kalır, çünkü "combo"
## türü görevler `peak_combo`yu hedef olarak kullanıyor. Tavan yalnız PUANA
## uygulanır.
const CARPAN_TAVAN := 8

var score := 0
var combo := 0
var peak_combo := 0
var breaks := 0
var pickups := 0
## KALICI CÜZDANA ZATEN YAZILMIŞ jeton toplamı (çift sayımı önler).
##
## HATA: toplanan her stil jetonu cüzdana İKİ KEZ giriyordu —
##   1) `StylePickup._collect()` anında `bash_style_total`a yazıyor (anlık geri bildirim)
##   2) aynı çağrı `register_pickup` ile hype skorunu artırıyor, görev sonunda hype
##      skorunun tamamı yine `bash_style_total`a ekleniyor
## Sonuç: jetondan gelen puan iki katına çıkıyor, kostüm kilitleri ~2× hızlı açılıyordu.
## Anlık yazma korunuyor (oyuncu kazandığını hemen görmeli, çökmede de kaybolmamalı);
## görev sonunda YALNIZCA henüz bankaya girmemiş kısım eklenir.
var banked := 0
var bops := 0
var _combo_timer := 0.0

func _ready() -> void:
	add_to_group("hype")

func _process(delta: float) -> void:
	if _combo_timer > 0.0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			combo = 0
			changed.emit(score, combo)

## Award base points scaled by the current combo multiplier.
func award(base: int) -> void:
	combo += 1
	peak_combo = maxi(peak_combo, combo)
	_combo_timer = combo_window
	score += base * mini(combo, CARPAN_TAVAN)
	changed.emit(score, combo)
	if combo > 0 and combo % 5 == 0:
		var pl := get_tree().get_first_node_in_group("player") as Node3D
		if pl:
			Vfx.burst(pl.get_parent(), pl.global_position + Vector3.UP * 1.2, Color("#FFC857"), "star")
	if combo > 0 and combo % 10 == 0:
		# 10'lu combo: mini slow-mo — seri hissedilir.
		# Zaman kapısından geçer: eskiden koşulsuz `1.0` yazıyordu ve o an
		# süren bir patron yavaş çekimini kesiyordu.
		ZAMAN.al(self).yavas(180.0, 0.55)

func register_break(points: int) -> void:
	breaks += 1
	award(points)

func register_bop(points: int) -> void:
	bops += 1
	award(points)

## Jeton toplandı — komboyu besler (toplamak da "şov"un parçası).
func register_pickup(points: int) -> void:
	pickups += 1
	banked += points          # cüzdana zaten yazıldı — görev sonunda tekrar sayma
	award(points)

func register_hit() -> void:
	award(5)

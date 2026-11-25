class_name AvatarView
extends Control
## ⚠ KULLANILMIYOR — `PlayerPlate` BUNUN YERİNE GEÇTİ (not: 2026-10-23).
##
## Bu dosya ölü ama UNUTULMUŞ DEĞİL: `table_view._draw_seats()` bilinçli olarak
## `player_plate.gd`'yi kullanıyor. Gerekçe orada yazılı — kullanıcı gerçek okey
## uygulamalarının ekran görüntülerini gönderdi ve rakiplerin ıstaka ya da sade
## avatar değil, FOTOĞRAFLI İSİM LEVHASI (avatar + ad + süre çubuğu + puan)
## olarak durduğu görüldü. Levha dört bilgi taşır, bu sınıf iki.
##
## Silinmedi çünkü karar ters çevrilebilir (daha sade bir masa istenirse temel
## burada hazır) ve bu depoda ölü kod SİLİNMEZ, işaretlenir. Yeni iş buraya
## değil `player_plate.gd`'ye yazılır.
##
## RAKİP AVATARI — yuvarlak portre + ad + taş sayısı + sıra halkası.
##
## Gri kutu yerine bu var çünkü masada üç RAKİP oturuyor, üç veri kutusu değil.
## Taş sayısı en büyük yazıdır: okeyde oyuncunun sürekli kontrol ettiği bilgi budur
## (rakibin taşı azalıyorsa bitirmek üzeredir ve oyun tarzı değişir).

var tone := "#C0392E"
var who := "Bot"
var tiles := 14
var active := false
var accent := "#FFD166"
var _font: Font

func setup(at: Vector2, tone_: String, who_: String, tiles_: int, active_: bool,
		accent_: String, font: Font = null) -> void:
	tone = tone_
	who = who_
	tiles = tiles_
	active = active_
	accent = accent_
	_font = font
	size = Vector2(104.0, 84.0)
	position = at - size * 0.5
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var c := Vector2(size.x * 0.5, 30.0)
	var col := Color(tone)
	# gölge
	draw_circle(c + Vector2(0, 3), 25.0, Color(0, 0, 0, 0.30))
	# SIRA HALKASI — sırası gelen rakip altın halkayla belirir
	if active:
		draw_arc(c, 28.0, 0.0, TAU, 40, Color(accent), 3.5)
	# portre: renk dairesi + basit yüz silueti (kimliği renk taşır)
	draw_circle(c, 23.0, col.darkened(0.25))
	draw_circle(c - Vector2(0, 2), 21.0, col)
	draw_circle(c + Vector2(0, -5.0), 8.0, col.lightened(0.45))        # kafa
	draw_circle(c + Vector2(0, 12.0), 12.5, col.lightened(0.30))       # omuz
	var f: Font = _font if _font else ThemeDB.fallback_font
	# ad
	var n := who
	var nw := f.get_string_size(n, HORIZONTAL_ALIGNMENT_CENTER, -1, 15).x
	draw_string(f, Vector2((size.x - nw) * 0.5, 68.0), n,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15,
				Color(accent) if active else Color(1, 1, 1, 0.82))
	# TAŞ SAYISI ARTIK YAZIYLA VERİLMİYOR: rakip ıstakasındaki kapalı taşlar zaten
	# sayıyı GÖSTERİYOR. İkisini birden koymak masayı yazıyla doldurur.

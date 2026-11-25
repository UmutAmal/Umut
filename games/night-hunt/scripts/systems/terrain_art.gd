class_name TerrainArt
extends Node2D
## ZEMİN ÇİZİMİ — üstte aydınlık yüzey, altta koyu kütle.
##
## İLK SÜRÜM YANLIŞTI: açık gri gövde + parlak yatay derz ızgarası. Ekran
## görüntüsünde ZEMİN değil TUĞLA DUVAR gibi okunuyordu ve gece paletiyle
## çakışıyordu (gökyüzü mor, zemin nötr gri). Zeminin yatay bir yüzey olduğu
## şuradan okunur: ince ve parlak bir ÜST kenar + hemen altında koyu bir gölge
## bandı + aşağı doğru KARARAN gövde. Izgara değil.

var height_steps := 0
var tile := 48.0
## Gece katsayısı — zemin de gökyüzüyle birlikte kararır, yoksa sahneden kopar.
var night := 0.0
## Konuma bağlı tohum: her blok birbirinin kopyası olmasın.
var vseed := 0

func _draw() -> void:
	var top: float = -float(height_steps) * tile
	var depth: float = tile * 7.0
	var face := Color("#8A6A32").lerp(Color("#2A1F44"), night)   # üst yüzey
	var body := Color("#584220").lerp(Color("#140F26"), night)   # gövde
	var deep := Color("#2A1E0E").lerp(Color("#060410"), night)   # dip

	# ── GÖVDE: yukarıdan aşağı kararan bantlar ───────────────────────────────
	var bands := 14
	for i in bands:
		var t := float(i) / float(bands - 1)
		_r(top + 6.0 + t * depth, depth / float(bands) + 1.2, body.lerp(deep, t))

	# ── ÜST YÜZEY: kalın aydınlık şerit + üstünde ince parlak kenar ──────────
	_r(top, 7.0, face)
	_r(top, 2.0, face.lightened(0.30))
	# yüzeyin hemen altında gölge — kalınlık hissi
	_r(top + 7.0, 4.0, deep.lerp(body, 0.25))

	# ── BİNA CEPHESİ ─────────────────────────────────────────────────────────
	# ÖLÇÜMLE GELDİ: gece karesinde ekranın ALT YARISI ortalama 5.3 parlaklık ve
	# 2.0 standart sapmadaydı — yani kadranın yarısı bilgisiz siyah kütleydi.
	# Bütün karenin parlaklık sapması bu yüzden 0.066'da takılıyordu.
	# Doğru çözüm metriği kandırmak değil, ORAYA ANLAM KOYMAK: oyuncu çatıda
	# duruyor, altı bina cephesidir. Pencereler hem sahneyi anlatır hem de
	# karanlığın içine ışık noktaları koyar. Arka plandaki şehirle de bağlanır.
	var rw := RandomNumberGenerator.new()
	rw.seed = vseed * 3301 + height_steps * 47 + 5
	# saçaklık — çatının bittiği yer
	_r(top + 11.0, 3.0, deep)
	var wy: float = top + 26.0
	# YANAN PENCERE GECE SAHNESİNİN EN PARLAK ÖĞESİDİR.
	#
	# ÖLÇÜLEN DURUM: ışık bandı (parlaklık > 0.65) kadranın yalnız %3'üydü
	# (sağlıklı ~%14). Gece sahnesi karanlık olabilir ama IŞIKSIZ olamaz —
	# üç bandın biri tamamen boşsa görüntü "karanlık" değil "ölü" okur.
	#
	# İki sebepten sönüktüler: (1) renk zaten kısıktı, (2) dünya katmanı
	# `CanvasModulate` ile 0.72 çarpanına giriyor, yani ekranda daha da
	# sönüyorlar. Işık KAYNAĞI olan bir yüzey karartma çarpanını yemeli değil.
	# SICAK KEHRİBAR, BEYAZ DEĞİL. Parlaklık için beyaza kaçırınca pencereler
	# mor gökyüzüne karşı soğuk ve steril okudu; oysa gece sahnesinin çekiciliği
	# SICAK-SOĞUK karşıtlığından gelir. Parlaklığı koruyup tonu geri aldım.
	var lit_col := Color("#FFE3A0")
	while wy < top + depth - 10.0:
		for k in 2:
			var wx: float = -tile * 0.5 + 9.0 + float(k) * 21.0
			var on: bool = night > 0.25 and rw.randf() < 0.32 * night
			var wcol: Color = lit_col if on else deep.darkened(0.25)
			draw_rect(Rect2(Vector2(wx, wy), Vector2(12.0, 16.0)), wcol, true)
			if on:
				# camın çevresine sızan ışık — sert dikdörtgen çıkartma gibi durmasın
				# CAM ÇEVRESİNE SIZAN IŞIK — üç halka hâlinde sönümlenir, sert
				# dikdörtgen çıkartma gibi durmasın ve çevresini de aydınlatsın.
				for hh in 3:
					var hf := float(hh)
					draw_rect(Rect2(Vector2(wx - 3.0 - hf * 3.0, wy - 3.0 - hf * 3.0),
									Vector2(18.0 + hf * 6.0, 22.0 + hf * 6.0)),
							  Color(lit_col.r, lit_col.g, lit_col.b, 0.16 - hf * 0.045), true)
				# pervaz gölgesi
				draw_rect(Rect2(Vector2(wx, wy + 15.0), Vector2(11.0, 2.0)),
						  Color(0, 0, 0, 0.45), true)
			else:
				draw_rect(Rect2(Vector2(wx, wy), Vector2(11.0, 4.0)),
						  deep.darkened(0.5), true)
		# kat ayırıcı silme
		draw_rect(Rect2(Vector2(-tile * 0.5, wy + 21.0), Vector2(tile, 1.6)),
				  body.lightened(0.10), true)
		wy += 34.0

	# ── DOKU: seyrek çakıl/çatlak. Izgara değil, dağınık iz. ─────────────────
	var rng := RandomNumberGenerator.new()
	rng.seed = vseed * 7919 + height_steps * 131 + 17
	for i in 4:
		var px: float = rng.randf_range(-tile * 0.46, tile * 0.46)
		var py: float = top + rng.randf_range(1.0, 9.0)
		draw_rect(Rect2(Vector2(px, py), Vector2(rng.randf_range(2.0, 6.0), 1.6)),
				  deep.lerp(body, rng.randf_range(0.0, 0.5)), true)
	# üst yüzeyde birkaç taş — düz şerit cansız durur
	for i in 3:
		var gx: float = rng.randf_range(-tile * 0.44, tile * 0.40)
		draw_rect(Rect2(Vector2(gx, top + 1.0), Vector2(rng.randf_range(3.0, 8.0), 2.4)),
				  face.lightened(0.16), true)

func _r(y: float, h: float, c: Color) -> void:
	draw_rect(Rect2(Vector2(-tile * 0.5, y), Vector2(tile, h)), c, true)

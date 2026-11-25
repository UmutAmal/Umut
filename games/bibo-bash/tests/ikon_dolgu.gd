extends SceneTree
## İKON DOLGUSU — dolu şekiller GERÇEKTEN dolu mu?
##
## ÖLÇÜLEN KUSUR: kalp, yıldız ve oyna üçgeni içlerini "kenardan merkeze ince
## çizgi yelpazesi" ile dolduruyordu. Yelpaze arada boşluk bırakır:
##
##     kalp    en_alfa=0.79  tam opak piksel=0
##     yildiz  en_alfa=0.79  tam opak piksel=0
##     oyna    en_alfa=0.78  tam opak piksel=0
##
## Ekranda çizgili ve soluk çıkıyorlardı. Cihazda ölçüldü (bibo-bash, canlı
## sahne): kalpler kendi plakalarına karşı **1.12:1** kontrasttaydı — WCAG'ın
## grafik ölçütü 3.0:1. Oyuncu canını OKUYAMIYORDU. Aynı yardımcı tumble'ın
## CESARET yıldızlarını ve menü "oyna" üçgenini de çiziyor.
##
## Bu test dokuyu ÜRETİP ölçer — koda bakmaz. Exit 0 = PASS.
const DOLU := ["kalp", "yildiz", "oyna"]
const CIZGI := ["kapat", "onay", "artı", "geri", "duraklat"]

func _initialize() -> void:
	var UiKit = load("res://addons/umuty_engine/scripts/ui_kit.gd")
	if UiKit == null:
		print("[ikon] ui_kit yüklenemedi")
		quit(1)
		return
	var hata := 0
	for ad in DOLU + CIZGI:
		var im: Image = UiKit.ikon(ad, 52, Color("#FF6B57")).get_image()
		var en := 0.0
		var opak := 0
		var kapsam := 0
		for y in im.get_height():
			for x in im.get_width():
				var a := im.get_pixel(x, y).a
				en = maxf(en, a)
				if a > 0.95:
					opak += 1
				if a > 0.05:
					kapsam += 1
		if en < 0.98:
			print("[ikon] '%s' hiç TAM OPAK olmuyor (en alfa %.2f) — soluk çizilir" % [ad, en])
			hata += 1
			continue
		if ad in DOLU:
			# Dolu şeklin İÇİ opak olmalı: kapsanan alanın yarısından çoğu.
			var oran: float = float(opak) / float(maxi(kapsam, 1))
			if oran < 0.5:
				print("[ikon] '%s' dolu görünmüyor: kapsanan %d, tam opak %d (%%%.0f)" % [
					ad, kapsam, opak, oran * 100.0])
				hata += 1
	if hata > 0:
		print("[ikon] %d sorun" % hata)
		quit(1)
		return
	print("[ikon] %d ikon · dolu şekiller tam opak · çizgi ikonları sağlam" % (DOLU.size() + CIZGI.size()))
	quit(0)

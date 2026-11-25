extends SceneTree
## PAYLAŞIM KARTI — gerçekten DOSYA üretiyor mu ve doğru ölçüde mi?
##
## NEDEN BU TEST VAR: bu özelliğin tek amacı oyuncunun ULAŞABİLECEĞİ bir
## dosya üretmek. Sessizce başarısız olması çok kolay ve hiçbir şey söylemez:
##
##   · `_viewportu_yaz` içinde `await` var. Beklemeden çağrılırsa bir
##     coroutine döner ve o nesne HER ZAMAN doğru sayılır — yani yazma
##     başarısız olsa bile "kaydedildi" yazılırdı. (İlk yazımda tam olarak
##     bu hata vardı.)
##   · SubViewport ağaca TAKILMADAN render edilmez; `get_image()` null döner.
##   · Hedef klasör yazılamazsa `save_png` hata verir ama dönüş değeri
##     denetlenmezse fark edilmez.
##
## Bu yüzden test dosyanın DİSKTE var olduğunu, ÖLÇÜSÜNÜ ve okunabilir bir
## PNG olduğunu doğruluyor — "işlev hata vermedi" yetmez.
##
## PENCERELİ KOŞAR: `--headless` modunda `RenderingServer.frame_post_draw`
## hiç ateşlenmez, SubViewport render edilmez ve test asılır. `run_tests.py`
## bu testi `PENCERELI` kümesinde tutuyor.

var _f := 0
var _hata: Array[String] = []


func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	if _f == 3:
		# `_kos()` içinde `await` var; DÖNGÜYÜ BURADA BİTİRME. `return true`
		# demek SceneTree'yi durdurur ve coroutine hiç devam etmez — test
		# sessizce, çıktısız biter. (İlk yazımda tam olarak bu oldu: ne PASS
		# ne FAIL, yalnız "ObjectDB leaked".) Çıkışı `_kos()` kendisi yapar.
		_kos()
	return false


func _kos() -> void:
	var kaynak := Image.create(720, 1280, false, Image.FORMAT_RGBA8)
	kaynak.fill(Color(0.1, 0.4, 0.25))
	var yol: String = await Paylasim.yaz(kaynak, "TEST OYUNU", "42 hamle · 1:23")

	if yol == "":
		# Yazılabilir klasör yoksa bu ORTAM kısıtıdır, kusur değil — ama
		# sessizce geçilmemeli.
		print("[paylasim] ATLANDI · yazılabilir hedef klasör yok")
		quit(0)
		return
	if not FileAccess.file_exists(yol):
		_hata.append("dönen yol var ama dosya YOK: %s" % yol)
	else:
		var img := Image.load_from_file(yol)
		if img == null:
			_hata.append("dosya okunamadı (geçerli PNG değil): %s" % yol)
		else:
			if img.get_width() != Paylasim.CERCEVE.x or img.get_height() != Paylasim.CERCEVE.y:
				_hata.append("ölçü %dx%d, beklenen %dx%d"
					% [img.get_width(), img.get_height(),
					   Paylasim.CERCEVE.x, Paylasim.CERCEVE.y])
			# ── MARKA ŞERİDİ VE METİN GERÇEKTEN BASILDI MI ───────────────
			# Kartın GÖVDESİ tek renk olabilir — bu testte kaynak görüntü
			# zaten düz renkle dolduruluyor. İlk sürüm bütün kareyi
			# örnekliyordu ve kendi girdisini kusur diye bildirdi.
			# Ölçüm ŞERİDE odaklanmalı: alttaki %11'lik bant, üstüne oyun
			# adı ve özet basıldığı için MUTLAKA çok renkli olmalı.
			var serit_ust := int(float(img.get_height()) * 0.89)
			var renkler := {}
			for sy in range(serit_ust, img.get_height(), 6):
				for sx in range(0, img.get_width(), 12):
					renkler[img.get_pixel(sx, sy).to_html()] = true
			if renkler.size() < 4:
				_hata.append("marka şeridinde %d renk var — metin basılmamış"
					% renkler.size())
		DirAccess.remove_absolute(yol)

	if _hata.is_empty():
		print("[paylasim] PASS · %dx%d kart yazıldı ve okundu"
			% [Paylasim.CERCEVE.x, Paylasim.CERCEVE.y])
		quit(0)
	else:
		for h in _hata:
			print("FAIL: " + h)
		quit(1)

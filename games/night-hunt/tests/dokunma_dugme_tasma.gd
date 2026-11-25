extends SceneTree
## DOKUNMA DÜĞMESİ TAŞMA ÖLÇÜMÜ — `touch_controls.gd` düğmeleri DAİRE olarak
## kurulur: 96×96 kutu, köşe yarıçapı 48. Ama `Button` metin sığmazsa
## KENDİLİĞİNDEN genişler; `custom_minimum_size` yalnız bir ALT sınırdır.
##
## İki sonucu birden vardı ve ikisi de kötüydü:
##   1. Daire yamuluyordu — 96 geniş kutuda 48 yarıçap daire, 138 geniş kutuda
##      hap. Üç düğmeden biri hap, ikisi daire: hizasız bir sütun.
##   2. Kutu SAĞ kenara çapalı (`PRESET_BOTTOM_RIGHT`, x = -96-24), yani
##      genişleyen düğme sağa doğru büyüyor — EKRANIN DIŞINA.
##
## İLK ÖLÇÜM (2026-08-31): tr sığıyor, en "WEAPON" 100, es "RECARGAR" 117,
## fr "RECHARGER" 132, de "NACHLADEN" 138 px — hepsi 96 px kutuda.
##
## Test İKİ ayrı şeyi denetler, çünkü tek başına ikisi de yeterli değil:
##   A. kutu büyümüyor mu  → `get_combined_minimum_size()`
##   B. metin KIRPILMIYOR mu → yazı tipinden ölçülen gerçek genişlik
## (A) tek başına `clip_text` sayesinde HER ZAMAN geçerdi; (B) olmadan test
## "sığıyor" derken oyuncu yarısı kesilmiş bir kelime görürdü.
##
## Exit 0 = PASS.
const DILLER := ["tr", "en", "de", "es", "fr"]

var _f := 0

func _process(_d: float) -> bool:
	# TUZAK (okey testinde ölçüldü): `_initialize()` içinde `tr()` HENÜZ
	# çevirmez — Loc autoload'ı düğüm olarak var ama `_ready()`i çalışmadığı
	# için TranslationServer boştur. Birkaç kare beklenir.
	_f += 1
	if _f < 4:
		return false
	_olc()
	return true


func _olc() -> void:
	var tc: CanvasLayer = load("res://scripts/systems/touch_controls.gd").new()
	root.add_child(tc)

	var hedefler: Array[Button] = tc.call("_tum_dugmeler")
	if hedefler.size() < 4:
		print("[dokunma] düğmeler bulunamadı (%d) — test boşa geçiyor" % hedefler.size())
		quit(1)
		return

	# DİL DEĞİŞİMİ GERÇEKTEN OLUYOR MU? Olmuyorsa döngü aynı metni beş kez
	# ölçüp "temiz" der — testin boşa geçmesinin tam tanımı.
	var gorulen: Dictionary = {}
	for dil in DILLER:
		TranslationServer.set_locale(dil)
		gorulen[tr("ŞARJ")] = true
	if gorulen.size() < 2:
		print("[dokunma] DİL DEĞİŞMİYOR — test boşa geçiyor")
		quit(1)
		return

	var sema: Button = tc.get("_sema_dugmesi")
	if sema == null:
		print("[dokunma] şema düğmesi bulunamadı — test boşa geçiyor")
		quit(1)
		return

	var hata := 0
	var sayac := 0
	for dil in DILLER:
		TranslationServer.set_locale(dil)
		# Üretimdeki yol: dil değişince `NOTIFICATION_TRANSLATION_CHANGED`
		# gelir ve düğmeler yeniden sığdırılır. Testte elle tetiklenir.
		tc.notification(Node.NOTIFICATION_TRANSLATION_CHANGED)
		for varyant in ["", "ELLE"]:
			for b in hedefler:
				if varyant != "":
					# ŞEMA anahtarı iki metin arasında gidip gelir; ikinci
					# metnini de ölç.
					#
					# ÖNCE GENİŞLİKTEN TANINIYORDU ("120 px'lik tek düğme odur").
					# Sütun genişliği artık dile göre değişiyor: Almancada üç
					# düğme de 100 px'i geçiyor ve o ölçüt ÜÇÜNÜ birden şema
					# düğmesi sanıp metinlerini "OTO" yapıyordu. Sonraki
					# dillerde test gerçek etiketleri değil "OTO"yu ölçerdi —
					# yani sessizce boşa geçerdi. Kimlikten tanımak tek doğru yol.
					if b != sema:
						continue
					b.text = varyant
					tc.call("_sigdir", b)
				var kutu: float = b.custom_minimum_size.x
				sayac += 1
				# (A) kutu büyümedi mi
				var en: float = b.get_combined_minimum_size().x
				if en > kutu + 0.5:
					print("[dokunma] %s: '%s' kutuyu büyüttü → %.1f > %.0f" % [
						dil, tr(b.text), en, kutu])
					hata += 1
				# (B) metin gerçekten sığıyor mu (kırpılmıyor mu)
				var punto: int = b.get_theme_font_size("font_size")
				var f: Font = b.get_theme_font("font")
				if f == null:
					f = ThemeDB.fallback_font
				var mw: float = f.get_string_size(
					tr(b.text), HORIZONTAL_ALIGNMENT_CENTER, -1.0, punto).x
				if mw > kutu - 12.0 + 0.5:
					print("[dokunma] %s: '%s' %d puntoda bile kırpılıyor → %.1f > %.0f" % [
						dil, tr(b.text), punto, mw, kutu - 12.0])
					hata += 1
			if varyant != "":
				sema.text = "OTO"
				tc.call("_sigdir", sema)
	# ── SÜTUN TUTARLILIĞI ─────────────────────────────────────────────────
	# Eski çözüm metni KÜÇÜLTÜYORDU: Almanca "NACHLADEN" 22 puntodan 13'e
	# iniyordu, sütundaki üç düğmeden ortadakinin yazısı yarı boyda kalıyordu.
	# Yeni çözüm sütunun GENİŞLİĞİNİ en uzun etikete göre büyütüyor. Test bunu
	# doğrular: (a) üç düğme aynı genişlikte, (b) punto hiç küçülmedi,
	# (c) sütun ekranın sağ kenarını aşmıyor.
	var kutu_alt: VBoxContainer = tc.get("_kutu")
	var ekran: float = tc.get_viewport().get_visible_rect().size.x \
		if tc.get_viewport() else 1280.0
	for dil in DILLER:
		TranslationServer.set_locale(dil)
		tc.notification(Node.NOTIFICATION_TRANSLATION_CHANGED)
		var enler: Dictionary = {}
		for c in kutu_alt.get_children():
			if not (c is Button):
				continue
			var b2 := c as Button
			enler[b2.custom_minimum_size.x] = true
			var p2: int = b2.get_theme_font_size("font_size")
			if p2 < tc.get("SIGDIR_PUNTO"):
				print("[dokunma] %s: '%s' puntosu %d'e düştü — sütunda boy farkı" % [
					dil, tr(b2.text), p2])
				hata += 1
		if enler.size() > 1:
			print("[dokunma] %s: sütundaki düğmeler farklı genişlikte: %s" % [
				dil, str(enler.keys())])
			hata += 1
		# Sağ kenar DÜĞMENİN KENDİSİNDEN ölçülür, kabın bildirdiği ölçüden
		# değil: kap `PRESET_BOTTOM_RIGHT` çapalı, konumu sağ kenara göredir
		# ve büyümeyi düğme yapar. Kabı ölçmek dolaylı; düğmeyi ölçmek doğrudan.
		var en_sag := 0.0
		for c in kutu_alt.get_children():
			if c is Button:
				# `get_global_rect()` tek doğru ölçü. Kabın `position`ı
				# çapa hazır ayarına göre kimi zaman MUTLAK (1280) kimi zaman
				# SAĞ KENARA GÖRELİ (-120) çıkıyor; ikisini toplamak sayıyı
				# şişiriyordu (2656 gibi). Küresel dikdörtgen bu ikircikliği
				# hiç yaşatmaz.
				en_sag = maxf(en_sag, (c as Button).get_global_rect().end.x)
		if en_sag > ekran - 1.0:
			print("[dokunma] %s: sütun sağ kenarı aşıyor (%.1f > %.1f)" % [
				dil, en_sag, ekran])
			hata += 1
		sayac += 1

	if hata > 0:
		print("[dokunma] %d taşma" % hata)
		quit(1)
		return
	print("[dokunma] %d ölçüm (%d düğme × %d dil) · hepsi kutusuna sığıyor" % [
		sayac, hedefler.size(), DILLER.size()])
	quit(0)

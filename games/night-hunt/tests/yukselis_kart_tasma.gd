extends SceneTree
## YÜKSELİŞ KARTLARI — metin kartın DIŞINA taşıyor mu?
##
## BULUNAN KUSUR (2026-08-31, panel beş dilde çizdirilip incelenerek):
## Fransızca "Canon Long" kartının açıklaması kartın sağ kenarından taşıp
## iki kartın arasına yazıyor ve son kelime kesiliyordu.
##
## KÖK NEDEN — SATIR SIRASI. `Control.set_size()` verilen değeri
## `get_combined_minimum_size()` ile ALTTAN KIRPAR. Autowrap KAPALIYKEN bir
## `Label`ın en küçük genişliği metnin TEK SATIRLIK genişliğidir. Kod şöyleydi:
##
##     acik.text = tr(...)                        # uzun Fransızca metin
##     acik.size = Vector2(g - 32.0, 90.0)        # 268 istendi
##     acik.autowrap_mode = AUTOWRAP_WORD_SMART   # ARTIK ÇOK GEÇ
##
## `size` yazıldığı anda autowrap kapalı olduğu için en küçük genişlik 346'ydı
## ve 268 yukarı kırpıldı. Sonradan autowrap açmak en küçük boyu 1'e indirir
## ama BOYUTU GERİ KÜÇÜLTMEZ. Ölçüldü: istenen 268, gerçek **346**.
##
## Türkçe/İngilizce/Almanca metinler 268'e sığdığı için kusur YALNIZ
## Fransızcada görünüyordu — tek dilde bakan bir göz asla göremezdi.
##
## Ölçüt: her kartın içindeki her `Label` kartın SINIRLARI İÇİNDE kalmalı.
## Beş dilde ölçülür. Exit 0 = PASS.
const DILLER := ["tr", "en", "de", "es", "fr"]

var _m: Node
var _f := 0

func _initialize() -> void:
	_m = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	var yet = _m.get("yetenek")
	var hud = _m.get("_hud")
	if yet == null or hud == null:
		print("[kart] yetenek ya da hud yok"); quit(1); return true

	# Dil gerçekten değişiyor mu? Değişmiyorsa beş tur aynı metni ölçer.
	var gorulen: Dictionary = {}
	for dil in DILLER:
		TranslationServer.set_locale(dil)
		gorulen[tr("YÜKSELİŞ — BİRİNİ SEÇ")] = true
	if gorulen.size() < 2:
		print("[kart] DİL DEĞİŞMİYOR — test boşa geçiyor"); quit(1); return true

	var hata := 0
	var kart_sayisi := 0
	for dil in DILLER:
		TranslationServer.set_locale(dil)
		hud.call("_yukselis_kapat")
		# HER YETENEĞİ ölç, yalnız o turun üç teklifini değil: teklif rastgele
		# ağırlıklı seçiliyor, yani bir koşu kataloğun küçük bir kısmını görür.
		var hepsi: Array = []
		for y in yet.get("katalog"):
			hepsi.append(yet.call("kayit", String((y as Dictionary).get("anahtar", ""))))
		if hepsi.size() < 3:
			print("[kart] yetenek kataloğu boş — ölçüm boşa geçiyor"); quit(1); return true
		# Üçerli gruplar hâlinde aç: panel üç kart varsayıyor.
		for bas in range(0, hepsi.size(), 3):
			var grup: Array = hepsi.slice(bas, mini(bas + 3, hepsi.size()))
			if grup.is_empty():
				continue
			hud.call("_yukselis_kapat")
			hud.call("yukselis_ac", grup)
			var kok = hud.get("_yukselis_kok")
			if kok == null or not is_instance_valid(kok):
				print("[kart] panel açılmadı"); quit(1); return true
			for kart in kok.get_children():
				if not (kart is Button):
					continue
				kart_sayisi += 1
				var kg: float = (kart as Button).size.x
				for l in (kart as Node).get_children():
					if not (l is Label):
						continue
					var lab := l as Label
					var sag: float = lab.position.x + lab.size.x
					if lab.position.x < -0.5 or sag > kg + 0.5:
						print("[kart] %s: '%s' kartın dışına taşıyor — [%.0f .. %.0f] kart eni %.0f" % [
							dil, lab.text.substr(0, 26), lab.position.x, sag, kg])
						hata += 1
	hud.call("_yukselis_kapat")
	if kart_sayisi < 15:
		print("[kart] yalnız %d kart ölçüldü — test boşa geçiyor" % kart_sayisi)
		quit(1)
		return true
	if hata > 0:
		print("[kart] %d taşma" % hata); quit(1); return true
	print("[kart] %d kart × %d dil · her etiket kartının içinde" % [
		kart_sayisi / DILLER.size(), DILLER.size()])
	quit(0)
	return true

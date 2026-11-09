extends SceneTree
## SALON GÖLGELENDİRİCİLERİ — yazılan her uniform GERÇEKTEN TANIMLI MI?
##
## NEDEN VAR (2026-11-01): `hub_bg.gdshader`i HİÇBİR test yüklemiyordu.
## Shader yükleyen iki dosya da (`gallery.gd`, `klondike_deal.gd`) yalnız
## `felt.gdshader`e bakıyor ve `gallery` zaten koşucunun SKIP listesinde.
## Yani ana menünün arkaplanını çizen gölgelendiricinin SÖZDİZİMİ BİLE
## denetlenmiyordu: içine bozuk bir satır yazılsa süit yemyeşil kalır,
## kusur ilk kez ana menüyü açan OYUNCUDA görünürdü.
##
## KORUDUĞU ASIL KUSUR (2026-10-01): `ShaderMaterial.set_shader_parameter`
## olmayan bir uniform'a yazınca SESSİZCE hiçbir şey yapmaz — ne hata, ne
## uyarı. `theme_store.style_felt()` altı parametre yazıyordu, shader'da
## üçü tanımlıydı; salon kimliği ekranda hiç yoktu. Bu test o yazma
## listesini `theme_store.gd`DEN OKUR, kendi içine kopyalamaz: kopyalanan
## ölçüt tüketicisinden sessizce ayrılır (deponun 5. kuralı).
##
## Çalıştır: godot --headless --path . -s res://tests/salon_shader_uniform.gd

const KAYNAK := "res://scripts/systems/theme_store.gd"
const CIFTLER := [
	["style_felt", "res://shaders/felt.gdshader"],
	["style_hub_bg", "res://shaders/hub_bg.gdshader"],
]

func _initialize() -> void:
	var kotu: Array[String] = []
	var bakilan := 0

	var kaynak := FileAccess.get_file_as_string(KAYNAK)
	if kaynak.is_empty():
		print("[salon-shader] %s okunamadı — bu bir sonuç değil, taramanın "
			% KAYNAK + "hiçbir şeye bakmadığının itirafıdır.")
		quit(1)
		return

	var re := RegEx.new()
	re.compile('set_shader_parameter\\("([a-zA-Z_0-9]+)"')

	for cift in CIFTLER:
		var islev: String = cift[0]
		var yol: String = cift[1]

		var govde := _govde(kaynak, islev)
		if govde.is_empty():
			kotu.append("%s() `%s` içinde bulunamadı" % [islev, KAYNAK])
			continue

		var yazilan: Array[String] = []
		for m in re.search_all(govde):
			var ad := m.get_string(1)
			if not yazilan.has(ad):
				yazilan.append(ad)
		if yazilan.is_empty():
			kotu.append("%s() hiç `set_shader_parameter` çağırmıyor — "
				% islev + "ya işlev değişti ya da bu test artık boşa bakıyor")
			continue

		if not ResourceLoader.exists(yol):
			kotu.append("%s yok" % yol)
			continue
		var sh: Shader = load(yol)
		if sh == null:
			kotu.append("%s yüklenemedi" % yol)
			continue

		# Sözdizimi/tip hatasında uniform listesi BOŞALIR — ayrıştırma denetimi
		# budur. (Başsız Godot GPU derlemesi yapmaz, ayrıştırma yapar.)
		var tanimli: Array[String] = []
		for d in sh.get_shader_uniform_list():
			tanimli.append(String(d["name"]))
		if tanimli.is_empty():
			kotu.append("%s hiç uniform vermiyor — ayrıştırılamadı" % yol)
			continue

		for ad in yazilan:
			bakilan += 1
			if not tanimli.has(ad):
				kotu.append("%s() `%s` yazıyor ama `%s` o uniform'u "
					% [islev, ad, yol.get_file()]
					+ "TANIMLAMIYOR — yazma sessizce yutulur. Tanımlı: %s"
					% str(tanimli))

		# Sekiz salonun hepsi atanabiliyor mu? (`pattern` dalı ayrı bir kapı:
		# `release_gate.denetim_salon_yuzeyi`.)
		if tanimli.has("pattern"):
			var m2 := ShaderMaterial.new()
			m2.shader = sh
			for p in 8:
				m2.set_shader_parameter("pattern", p)
				bakilan += 1
				if int(m2.get_shader_parameter("pattern")) != p:
					kotu.append("%s: pattern %d geri okunamadı" % [yol, p])

	# ⚠ KARAR ÖZET SATIRINDAN ÖNCE VERİLİR. İlk yazışımda `bakilan == 0`
	# denetimi özetin ALTINDAYDI: sıfır şey denetlenen koşuda satır "-> PASS"
	# yazıp süreç 1 ile çıkıyordu. Kendi kendisiyle çelişen çıktı, teşhisi
	# yapan kişiyi yanlış yere gönderir.
	if bakilan == 0:
		kotu.append("sıfır şey denetlendi — bu bir sonuç değil, taramanın "
			+ "hiçbir şeye bakmadığının itirafıdır")
	var ok := kotu.is_empty()
	print("[salon-shader] gölgelendirici=%d denetlenen=%d kusur=%d -> %s"
		% [CIFTLER.size(), bakilan, kotu.size(), ("PASS" if ok else "FAIL")])
	for k in kotu:
		print("   ✗ %s" % k)
	quit(0 if ok else 1)

## `func <ad>(` ile bir sonraki üst düzey `func` arasındaki gövde.
func _govde(kaynak: String, islev: String) -> String:
	var i := kaynak.find("func %s(" % islev)
	if i < 0:
		return ""
	var j := kaynak.find("\nfunc ", i + 1)
	return kaynak.substr(i, (j - i) if j > i else -1)

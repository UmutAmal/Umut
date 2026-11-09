extends SceneTree
## GÖLGELENDİRİCİLER — yazılan her uniform GERÇEKTEN TANIMLI MI?
##
## NEDEN VAR (2026-11-08): card-royale'de aynı boşluk kapatılırken yapılan
## desen taramasında aurora'nın İKİ gölgelendiricisini de koşan hiçbir testin
## yüklemediği çıktı. Yani `aurora.gdshader` ve `tile_glass.gdshader`in
## SÖZDİZİMİ BİLE denetlenmiyordu: içlerine bozuk bir satır yazılsa süit
## yemyeşil kalır, kusur ilk kez oyunu AÇAN oyuncuda görünürdü.
##
## KORUDUĞU ASIL KUSUR: `ShaderMaterial.set_shader_parameter` olmayan bir
## uniform'a yazınca SESSİZCE hiçbir şey yapmaz — ne hata, ne uyarı. Bir
## uniform adı değişir de çağıran yer güncellenmezse tema/parlaklık ayarı
## ölür ve hiçbir şey şikâyet etmez.
##
## KARDEŞİNDEN FARKI: card-royale'de iki gölgelendiriciyi TEK dosya
## (`theme_store.gd`) besliyor, orada tarama İŞLEV gövdesiyle sınırlı.
## Burada her gölgelendiricinin kendi dosyası var ve `tile.gd` parametreleri
## ÜÇ ayrı işlevde yazıyor (`_apply`, `phase`, `crown`) — işlevle sınırlamak
## ikisini kaçırırdı, o yüzden tarama DOSYA genelinde. Bu varsayım bedava
## değil: dosya ikinci bir gölgelendirici yüklerse eşleştirme sessizce
## yanlışlanır, o yüzden aşağıda ayrıca denetleniyor.
##
## Çalıştır: godot --headless --path . -s res://tests/shader_uniform.gd

const CIFTLER := [
	["res://scripts/systems/background.gd", "res://shaders/aurora.gdshader"],
	["res://scripts/tile.gd", "res://shaders/tile_glass.gdshader"],
]

func _initialize() -> void:
	var kotu: Array[String] = []
	var bakilan := 0

	var yazma_re := RegEx.new()
	yazma_re.compile('set_shader_parameter\\("([a-zA-Z_0-9]+)"')
	# YALNIZ GERÇEK YÜKLEMELER. Çıplak yol deseni (`res://....gdshader`)
	# YORUMDAKİ anmaları da yakalıyordu; bu depoda künyeler sürekli kardeş
	# dosyalara atıf yapıyor, yani ilk hâli yanlış alarma açıktı.
	var shader_re := RegEx.new()
	shader_re.compile('(?:pre)?load\\("(res://[^"]+\\.gdshader)"\\)')

	for cift in CIFTLER:
		var kaynak_yolu: String = cift[0]
		var shader_yolu: String = cift[1]

		var kaynak := FileAccess.get_file_as_string(kaynak_yolu)
		if kaynak.is_empty():
			kotu.append("%s okunamadı — bu bir sonuç değil, taramanın hiçbir "
				% kaynak_yolu + "şeye bakmadığının itirafıdır")
			continue

		# DOSYA GENELİ TARAMANIN ÖN KOŞULU: dosya tek bir gölgelendirici
		# besliyor olmalı. İkincisi eklenirse adlar yanlış shader'a karşı
		# denetlenir ve test sessizce anlamını yitirir.
		var gecen: Array[String] = []
		for m in shader_re.search_all(kaynak):
			if not gecen.has(m.get_string(1)):
				gecen.append(m.get_string(1))
		bakilan += 1
		if gecen != [shader_yolu]:
			kotu.append("%s artık tam olarak bir gölgelendirici YÜKLEMİYOR (%s) — "
				% [kaynak_yolu, str(gecen)]
				+ "dosya geneli tarama varsayımı düştü, eşleştirmeyi güncelle")
			continue

		var yazilan: Array[String] = []
		for m in yazma_re.search_all(kaynak):
			var ad := m.get_string(1)
			if not yazilan.has(ad):
				yazilan.append(ad)
		if yazilan.is_empty():
			kotu.append("%s hiç `set_shader_parameter` çağırmıyor — ya dosya "
				% kaynak_yolu + "değişti ya da bu test artık boşa bakıyor")
			continue

		if not ResourceLoader.exists(shader_yolu):
			kotu.append("%s yok" % shader_yolu)
			continue
		var sh: Shader = load(shader_yolu)
		if sh == null:
			kotu.append("%s yüklenemedi" % shader_yolu)
			continue

		# Sözdizimi/tip hatasında uniform listesi BOŞALIR — ayrıştırma
		# denetimi budur. (Başsız Godot GPU derlemesi yapmaz, ayrıştırır.)
		var tanimli: Array[String] = []
		for d in sh.get_shader_uniform_list():
			tanimli.append(String(d["name"]))
		bakilan += 1
		if tanimli.is_empty():
			kotu.append("%s hiç uniform vermiyor — ayrıştırılamadı" % shader_yolu)
			continue

		for ad in yazilan:
			bakilan += 1
			if not tanimli.has(ad):
				kotu.append("%s `%s` yazıyor ama `%s` o uniform'u TANIMLAMIYOR"
					% [kaynak_yolu.get_file(), ad, shader_yolu.get_file()]
					+ " — yazma sessizce yutulur. Tanımlı: %s" % str(tanimli))

	# Karar ÖZETTEN ÖNCE verilir: "-> PASS" yazıp 1 ile çıkmak, teşhisi
	# yapanı yanlış yere gönderir.
	if bakilan == 0:
		kotu.append("sıfır şey denetlendi — bu bir sonuç değil, taramanın "
			+ "hiçbir şeye bakmadığının itirafıdır")
	var ok := kotu.is_empty()
	print("[shader-uniform] çift=%d denetlenen=%d kusur=%d -> %s"
		% [CIFTLER.size(), bakilan, kotu.size(), ("PASS" if ok else "FAIL")])
	for k in kotu:
		print("   ✗ %s" % k)
	quit(0 if ok else 1)

extends RefCounted
## Umuty — YÜZEY KİTİ (malzeme kalitesi katmanı).
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — ÖNCEKİ İKİ KATMANIN YETMEDİĞİ YER
## ═══════════════════════════════════════════════════════════════════════════
##
## `ValueScale` kompozisyonu düzeltti (neyin ne kadar açık olacağı).
## `FrameGrade` kadrajı düzeltti (siyah çıpası, vinyet, tonlama).
## İkisi de ölçülebilir kazanç verdi — ama ikisi de sahnenin DÜZENİYLE ilgili.
## Yakın plana bakıldığında her yüzey hâlâ TEK RENK, DÜZ ve MAT. Ticari bir
## oyun karesinden asıl farkı yaratan şey burada: yüzeyler ışığa TEPKİ VERİR.
##
## Ticari bir mobil oyunda tek bir kasa bile şunları taşır:
##   · yüzey mikro-kabartması (normal harita) → ışık kaydıkça parlaklık oynar
##   · pürüzlülük değişimi → aynı nesnenin bir yeri mat, bir yeri parlak
##   · kenar ışığı (rim) → siluet arka plandan ayrılır
##   · kenar aşınması → köşeler açık, oyuklar koyu (yapay ortam örtme)
## Bunların hiçbiri "yüksek çözünürlüklü doku" gerektirmez; hepsi ÜRETİLEBİLİR.
##
## ═══════════════════════════════════════════════════════════════════════════
## SIFIR VARLIK: DOKULAR KODLA ÜRETİLİR
## ═══════════════════════════════════════════════════════════════════════════
##
## Normal harita bir yükseklik alanının eğiminden hesaplanır. Yükseklik alanını
## `FastNoiseLite` üretir, eğimi Sobel benzeri bir fark alır, sonuç tanjant
## uzayında normal olarak kodlanır (kırmızı = X eğimi, yeşil = Y eğimi,
## mavi = yukarı). Tek seferlik üretilir ve TÜM malzemeler paylaşır — bellek
## maliyeti tek doku, çizim maliyeti sıfır ek geçiş.
##
## Üç doku sınıfı üretiyoruz çünkü tek bir "detay" her yüzeye uymaz:
##   PÜRÜZ   ince, yüksek frekanslı → boya, plastik, kumaş
##   GRANİT  orta frekans, kümeli   → taş, beton, seramik
##   ÇİZİK   yönlü, uzun izler      → metal, ahşap damarı

const BOYUT := 256

static var _cache := {}


## Tanjant-uzayı normal haritası üretir. `tur`: "puruz" | "granit" | "cizik".
static func normal_map(tur := "puruz") -> Texture2D:
	if _cache.has(tur):
		return _cache[tur]
	var n := FastNoiseLite.new()
	match tur:
		"granit":
			n.noise_type = FastNoiseLite.TYPE_CELLULAR
			n.frequency = 0.045
			n.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_DIV
		"cizik":
			n.noise_type = FastNoiseLite.TYPE_PERLIN
			n.frequency = 0.010
			n.fractal_octaves = 2
		_:
			n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
			n.frequency = 0.085
			n.fractal_octaves = 3
	# YÜKSEKLİK ALANI
	var h := PackedFloat32Array()
	h.resize(BOYUT * BOYUT)
	for y in BOYUT:
		for x in BOYUT:
			# ÇİZİK yönlüdür: y ekseni sıkıştırılarak uzun izler elde edilir.
			var sx := float(x)
			var sy := float(y) * (7.0 if tur == "cizik" else 1.0)
			h[y * BOYUT + x] = n.get_noise_2d(sx, sy) * 0.5 + 0.5
	# EĞİMDEN NORMAL
	var img := Image.create(BOYUT, BOYUT, false, Image.FORMAT_RGB8)
	var guc := {"puruz": 2.2, "granit": 3.4, "cizik": 1.6}.get(tur, 2.2)
	for y in BOYUT:
		for x in BOYUT:
			# SARMALI komşuluk: doku döşendiğinde dikiş görünmesin.
			var xl: float = h[y * BOYUT + (x - 1 + BOYUT) % BOYUT]
			var xr: float = h[y * BOYUT + (x + 1) % BOYUT]
			var yu: float = h[((y - 1 + BOYUT) % BOYUT) * BOYUT + x]
			var yd: float = h[((y + 1) % BOYUT) * BOYUT + x]
			var nx: float = (xl - xr) * float(guc)
			var ny: float = (yu - yd) * float(guc)
			var v := Vector3(nx, ny, 1.0).normalized()
			img.set_pixel(x, y, Color(v.x * 0.5 + 0.5, v.y * 0.5 + 0.5, v.z * 0.5 + 0.5))
	var t := ImageTexture.create_from_image(img)
	_cache[tur] = t
	return t


## Pürüzlülük değişim haritası — aynı yüzeyin bir yeri mat, bir yeri parlak.
##
## NEDEN AYRI: tek bir `roughness` sayısı yüzeyi ÜNİFORM yapar ve plastik
## gösterir. Gerçek malzemelerde pürüzlülük yüzey boyunca değişir; ışık bu
## yüzden lekeli yansır. Ticari görünümün en ucuz ve en etkili parçalarından.
static func roughness_map(tur := "puruz") -> Texture2D:
	var anahtar := "r_" + tur
	if _cache.has(anahtar):
		return _cache[anahtar]
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = 0.028 if tur == "granit" else 0.05
	n.fractal_octaves = 2
	var img := Image.create(BOYUT, BOYUT, false, Image.FORMAT_L8)
	for y in BOYUT:
		for x in BOYUT:
			var v: float = n.get_noise_2d(float(x), float(y)) * 0.5 + 0.5
			# ORTA BANDA SIKIŞTIR: 0 ve 1 uçları ayna/kadife gibi aşırı görünür.
			v = 0.35 + v * 0.5
			img.set_pixel(x, y, Color(v, v, v))
	var t := ImageTexture.create_from_image(img)
	_cache[anahtar] = t
	return t


## Bir malzemeye yüzey kalitesi uygular.
##
## `tur`  : "puruz" | "granit" | "cizik"
## `olcek`: doku döşeme sıklığı. Büyük nesnede büyük, küçükte küçük olmalı;
##          aynı ölçekle her şeye uygulamak küçük nesneleri gürültüye boğar.
## `rim`  : kenar ışığı miktarı. Kahraman öğelerde açık, arka planda kapalı —
##          her yüzeyi parlatmak silueti değil gürültüyü artırır.
static func apply(mat: StandardMaterial3D, tur := "puruz", olcek := 2.0,
				  rim := 0.0) -> void:
	mat.normal_enabled = true
	mat.normal_texture = normal_map(tur)
	# DERİNLİK: 0.35 ince kabartma. 1.0 "kabartma yazı" gibi abartılı durur ve
	# düşük poligonlu geometride sahte görünür.
	mat.normal_scale = 0.35 if tur != "granit" else 0.5
	mat.roughness_texture = roughness_map(tur)
	# UV ÖLÇEĞİ YALNIZ DOKUSUZ MALZEMEDE — ÖLÇÜMLE BULUNAN AĞIR KUSUR.
	#
	# `uv1_scale` StandardMaterial3D'de TEK bir ayardır ve albedo dokusunu da
	# kapsar. Prosedürel (dokusuz) malzemede zararsız: yalnız buradaki normal ve
	# pürüzlülük haritasının sıklığını ayarlar. Ama DOKULU bir modelde albedo
	# dokusunun UV'sini de ölçekler.
	#
	# İndirilen CC0 modellerin çoğu PALET ATLASI kullanır: modelin her parçası
	# atlasın minik bir renk karesine bakar. UV'yi 3 katına çıkarmak o kareyi
	# ıskalayıp atlasın bambaşka bir yerini örnekler — renk yanlışlaşır ve
	# tipik olarak KOYULAŞIR.
	#
	# ÖLÇÜLEN KANIT (bibo-market): gıda GLB'leri ekranda albedolarının yalnız
	# 0.10–0.12 katı parlaklıkta çiziliyordu; aynı sahnedeki dokusuz prosedürel
	# eşyalar 0.52–0.58 katıyla. Konum farkı değildi — dört gıda eşyası tahtanın
	# dört ayrı yerindeydi ve hepsi aynı şekilde karanlıktı.
	#
	# Dokulu malzemede ölçek 1.0'da bırakılır: kabartma modelin kendi UV
	# sıklığında uygulanır (daha ince ama doğru), albedo bozulmaz.
	if mat.albedo_texture == null:
		mat.uv1_scale = Vector3(olcek, olcek, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if rim > 0.0:
		mat.rim_enabled = true
		mat.rim = rim
		mat.rim_tint = 0.35
	# SPEKÜLER TEPKİ: Godot varsayılanı 0.5; tamamen mat yüzeylerde bile hafif
	# bir yansıma olur ve nesne "ışığın içinde" durur. 0.0 kâğıt gibi ölü okur.
	mat.metallic_specular = 0.42


## Bir düğüm ağacındaki TÜM `StandardMaterial3D`lere uygular.
##
## Malzeme paylaşımı yüzünden `duplicate()` şart: aynı malzeme kaynağını on
## nesne kullanıyorsa birine dokunmak onuna birden dokunur ve tür ayrımı çöker.
static func apply_tree(kok: Node, tur := "puruz", olcek := 2.0, rim := 0.0) -> int:
	var say := 0
	for mi in _meshes(kok):
		# ── TÜM YÜZEYLER, VE DOĞRU KANALA ───────────────────────────────
		#
		# İki kusur birden vardı ve ikisi de bu depoda BAŞKA yerlerde
		# ölçülerek yakalanmıştı (2026-09-30 desen taraması):
		#
		#   · yalnız yüzey 0'a yazıyordu. Katalogdaki 202 modelin 40'ı çok
		#     yüzeyli (peynir 12, çift burger 10); onlarda yüzey işi bir
		#     parçaya uygulanıp gerisi ham kalırdı. `_hero_pass`te aynı
		#     kusur ölçülüp düzeltildi.
		#   · `material_override` yüzey geçersiz kılmasını EZER; override'lı
		#     bir mesh'te bu işlev çalışır, sayacı artırır ve ekranda
		#     HİÇBİR ŞEY değişmezdi. `stylize.gd`de aynı kusur ölçüldü.
		#
		# Bu işlevi bugün hiçbir yer çağırmıyor. Yine de düzeltildi:
		# paylaşılan eklentide duran kusurlu bir yardımcı, bu depodaki
		# kusurların yayılma biçiminin ta kendisi.
		if mi.material_override != null:
			var om := mi.material_override as StandardMaterial3D
			if om == null:
				continue
			var ok := om.duplicate() as StandardMaterial3D
			apply(ok, tur, olcek, rim)
			mi.material_override = ok
			say += 1
			continue
		var yuzey: int = mi.mesh.get_surface_count() if mi.mesh else 0
		for i in maxi(yuzey, 1):
			var sm: StandardMaterial3D = mi.get_active_material(i) as StandardMaterial3D
			if sm == null:
				continue
			var kopya := sm.duplicate() as StandardMaterial3D
			apply(kopya, tur, olcek, rim)
			mi.set_surface_override_material(i, kopya)
			say += 1
	return say


static func _meshes(n: Node) -> Array:
	var out: Array = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_meshes(c))
	return out

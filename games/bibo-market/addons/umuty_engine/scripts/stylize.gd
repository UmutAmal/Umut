extends RefCounted
## Umuty — STİLİZE YÜZEY UYGULAYICISI.
##
## `stylized_surface.gdshader`'ı bir sahnenin TAMAMINA uygular. Her düğümü tek tek
## elle çevirmek hem imkânsız (yüzlerce mesh kod içinde üretiliyor) hem de
## sürdürülemez olurdu: yeni bir prop eklendiğinde biri unutulur ve sahnede
## karışık iki yüzey modeli bulunur — bu, tutarsızlığın en görünür hâlidir.
##
## MEVCUT MALZEME KORUNUR: albedo rengi, dokusu ve UV ölçeği okunup gölgelendiriciye
## aktarılır. Yani sanat yönü kararları (hangi renk, hangi doku) yerinde kalır;
## değişen tek şey O RENGİN IŞIĞA NASIL TEPKİ VERDİĞİ.
##
## NEDEN BU KADAR FARK EDER: bu depodaki her yüzey düz Lambert ile çiziliyordu.
## Ton aralığı ve değer yapısı düzeltildikten sonra bile görüntü "ucuz" kalıyordu,
## çünkü ucuzluk renkte değil YÜZEY MODELİNDE. Basamaklı ışık düşüşü + soğuk
## gölge tonu + kenar ışığı, aynı geometriyi "render" olmaktan çıkarıp
## "illüstrasyon" hâline getirir. Stilize mobil oyunların tamamı bunu yapar.

const SHADER_PATH := "res://addons/umuty_engine/shaders/stylized_surface.gdshader"

## Hazır ayarlar. Sahnenin ışık iklimine göre gölge tonu ve kenar rengi değişir;
## aynı gölgelendirici, farklı sanat yönü.
const PRESETS := {
	# Sıcak gündüz: gölgeler mavi-mora kayar (gökten gelen dolgu), kenar sıcak.
	"gunduz": {
		"toon_steps": 3, "toon_softness": 0.05, "shadow_depth": 0.42,
		"shadow_tint": Color(0.34, 0.40, 0.66), "shadow_tint_mix": 0.58,
		"rim_power": 3.0, "rim_strength": 0.50, "rim_color": Color(1.0, 0.94, 0.82),
		"spec_size": 0.20, "spec_strength": 0.45,
		"sky_color": Color(0.58, 0.74, 0.98), "ground_color": Color(0.34, 0.28, 0.22),
		"hemi_strength": 0.30,
	},
	# İç mekân / dükkân: daha yumuşak basamak, sıcak dolgu, güçlü kenar.
	"ic_mekan": {
		"toon_steps": 3, "toon_softness": 0.09, "shadow_depth": 0.36,
		"shadow_tint": Color(0.30, 0.34, 0.52), "shadow_tint_mix": 0.50,
		"rim_power": 2.6, "rim_strength": 0.62, "rim_color": Color(1.0, 0.90, 0.72),
		"spec_size": 0.24, "spec_strength": 0.55,
		"sky_color": Color(0.68, 0.72, 0.86), "ground_color": Color(0.40, 0.30, 0.22),
		"hemi_strength": 0.34,
	},
	# Gün batımı: iki basamak (grafik), gölgeler derin mor, kenar turuncu.
	"gun_batimi": {
		"toon_steps": 2, "toon_softness": 0.04, "shadow_depth": 0.52,
		"shadow_tint": Color(0.26, 0.20, 0.48), "shadow_tint_mix": 0.66,
		"rim_power": 2.2, "rim_strength": 0.85, "rim_color": Color(1.0, 0.72, 0.42),
		"spec_size": 0.16, "spec_strength": 0.70,
		"sky_color": Color(0.72, 0.46, 0.68), "ground_color": Color(0.26, 0.18, 0.24),
		"hemi_strength": 0.38,
	},
}

static var _shader: Shader


static func shader() -> Shader:
	if _shader == null:
		_shader = load(SHADER_PATH)
	return _shader


## Bir düğüm ağacındaki TÜM mesh'leri stilize yüzeye çevirir.
##
## `atla` grubundaki düğümler dokunulmadan bırakılır — arayüz elemanları,
## yayımlı (emissive) ışık kaynakları ve gölgelendirilmemesi gereken şeyler
## için. Her şeyi körü körüne çevirmek, kendi ışığını yayan nesneleri de
## gölgelendirir ve onları söndürür.
## ── PALET RAMPASI KANCASI (2026-10-22) ──────────────────────────────────────
##
## Bu gölgelendirici rengin IŞIĞA TEPKİSİNİ düzeltiyordu ama RENGİN KENDİSİNİ
## düzeltmiyordu; "hangi renk" kararı indirilen Kenney/Quaternius paketinde
## kalıyordu. Ölçülen 904 renk kümesinin tek yapısal sebebi buydu.
##
## `rampa` atanınca her yüzeyin albedo'su luminansa indirgenip paylaşılan
## rampadan yeniden okunur. Atanmazsa `karisim` 0 kalır ve HİÇBİR ŞEY DEĞİŞMEZ.
static var rampa: Texture2D = null
static var karisim: float = 0.0
static var gama: float = 1.0


## Oyun açılışında bir kez kurulur:
##     Stylize.rampa_kur(load("res://assets/palet_rampa.png"), 0.30)
static func rampa_kur(doku: Texture2D, k: float, g := 1.0) -> void:
	rampa = doku
	karisim = clampf(k, 0.0, 1.0)
	gama = clampf(g, 0.4, 2.5)


## ── KONTUR GEÇİŞİ (2026-10-22) ──────────────────────────────────────────────
##
## bibo-market'in figür-zemini SALT PARLAKLIK farkına dayanıyor (tahta ekranda
## 0,04–0,08 · eşya 0,37–0,87). Aydınlık zemine geçilince bu fark 3:1'i
## tutturamaz; okunurluğu KONTUR taşır. WCAG 1.4.11 bunu açıkça kabul eder.
##
## `next_pass` kullanılır — ANA MALZEMEYE DOKUNULMAZ. Böylece `StandardMaterial3D`
## bekleyen sistemler körleşmez (depo dersi: malzeme dönüşümü körleştirir).
##
## Varsayılan KAPALI (`kontur_kalinlik = 0.0`): hiçbir sahne kendiliğinden
## değişmez. Oyun açıkça kurar:
##     Stylize.kontur_kur(0.012, Color("#1E1712"))
const KONTUR_SHADER := "res://addons/umuty_engine/shaders/kontur.gdshader"
static var kontur_kalinlik: float = 0.0
static var kontur_renk: Color = Color(0.12, 0.09, 0.07)
static var _kontur_mat: ShaderMaterial = null


static func kontur_kur(kalinlik: float, renk := Color(0.12, 0.09, 0.07)) -> void:
	kontur_kalinlik = maxf(0.0, kalinlik)
	kontur_renk = renk
	_kontur_mat = null          # yeniden üretilsin


## Konturu ÇEVİRMEDEN ekler — malzeme `StandardMaterial3D` kalır.
##
## NEDEN AYRI: eşyalar `_hero_pass` içinde BİLEREK `no_stylize` grubunda.
## Gerekçe ölçülmüş: *"stilize kancası açılıp eşyalar da çevrilince
## figür/zemin başarısızlığı 1/16 → 5/16 düştü"* — toon gölgelendirici
## ölçümle oturtulmuş değeri yeniden kuantalıyor.
##
## Ama AYDINLIK zeminde o eşyaların kontura ihtiyacı var. Kontur `next_pass`
## olduğu için ana malzemeye dokunmaz: eşya toon yeniden aydınlatmasının
## DIŞINDA kalır (değeri korunur) ama görsel sınırını kazanır.
static func kontur_ekle(n: Node) -> int:
	var kn := _kontur()
	if kn == null:
		return 0
	var say := 0
	var yigin: Array[Node] = [n]
	while not yigin.is_empty():
		var q: Node = yigin.pop_back()
		for c in q.get_children():
			yigin.append(c)
		var mi := q as MeshInstance3D
		if mi == null:
			continue
		if mi.material_override != null:
			if mi.material_override.next_pass == null:
				mi.material_override.next_pass = kn
				say += 1
			continue
		for i in maxi(mi.get_surface_override_material_count(), 1):
			var m := mi.get_active_material(i)
			if m == null or m.next_pass != null:
				continue
			# Saydam ve yayıcı yüzeye kontur çizilmez — biri sınırı bulandırır,
			# öteki ışık kaynağıdır.
			var sm := m as StandardMaterial3D
			if sm != null:
				if sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					continue
				if sm.emission_enabled and sm.emission_energy_multiplier > 0.05:
					continue
			m.next_pass = kn
			say += 1
	return say


## Paylaşılan kontur malzemesi — her yüzey için yenisi üretilmez.
static func _kontur() -> ShaderMaterial:
	if kontur_kalinlik <= 0.0:
		return null
	if _kontur_mat != null:
		return _kontur_mat
	var sh := load(KONTUR_SHADER) as Shader
	if sh == null:
		push_warning("Stylize: kontur gölgelendiricisi yüklenemedi")
		return null
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("kalinlik", kontur_kalinlik)
	m.set_shader_parameter("renk", kontur_renk)
	_kontur_mat = m
	return m


static func apply_tree(root: Node, preset := "gunduz", atla_grubu := "no_stylize") -> int:
	var p: Dictionary = (PRESETS.get(preset, PRESETS["gunduz"]) as Dictionary).duplicate()
	if rampa != null and karisim > 0.0:
		p["palette_ramp"] = rampa
		p["palette_mix"] = karisim
		p["palette_gamma"] = gama
	return _walk(root, p, atla_grubu)


static func _walk(n: Node, p: Dictionary, atla: String) -> int:
	var say := 0
	if n.is_in_group(atla):
		return 0
	if n is MeshInstance3D:
		say += _convert(n as MeshInstance3D, p)
	for c in n.get_children():
		say += _walk(c, p, atla)
	return say


static func _convert(mi: MeshInstance3D, p: Dictionary) -> int:
	# ── `material_override` YÜZEY GEÇERSİZ KILMASINI YENER ───────────────────
	#
	# ÖLÇÜLDÜ (`tools/qa/malzeme.py`, 2026-09-30): bibo-market'in 25 ön plan
	# dekor yüzeyi bu geçişten geçiyor, çevriliyor, sayılıyor — ve ekranda
	# HİÇBİR ŞEY değişmiyordu.
	#
	# Sebep: `MeshInstance3D.material_override` yüzey geçersiz kılmasını
	# EZER. `_build_foreground` dekora `material_override` yazıyor; bu işlev
	# ise `set_surface_override_material` çağırıyordu. `get_active_material()`
	# override'ı döndürdüğü için okuma doğru, yazma etkisiz. Hata yok, uyarı
	# yok, sayaç bile artıyordu — deponun en pahalı kusur sınıfının bir biçimi
	# daha: DOĞRU YERDEN OKUYUP YANLIŞ YERE YAZMAK.
	#
	# `material_override` yüzey BAŞINA değil NESNE başınadır; tek yazılır.
	if mi.material_override != null:
		var so := _stilize(mi.material_override as StandardMaterial3D, p)
		if so == null:
			return 0
		mi.material_override = so
		return 1
	var say := 0
	var yuzey: int = mi.mesh.get_surface_count() if mi.mesh else 0
	for i in maxi(yuzey, 1):
		var sh := _stilize(mi.get_active_material(i) as StandardMaterial3D, p)
		if sh == null:
			continue
		mi.set_surface_override_material(i, sh)
		say += 1
	return say


## Tek bir standart malzemeyi stilize gölgelendirici malzemesine çevirir.
## Çevrilmemesi gereken yüzeyler için `null` döner — karar tek yerde durur,
## böylece `material_override` yolu ile yüzey yolu ASLA ayrışamaz.
static func _stilize(sm: StandardMaterial3D, p: Dictionary) -> ShaderMaterial:
	if sm == null:
		return null
	# YAYIMLI YÜZEYLER ATLANIR: kendi ışığını üreten bir nesneyi (ampul,
	# tabela, seçim halkası) gölgelendirmek onu söndürür. Işık kaynağı
	# gölgelenmez, gölge YARATIR.
	if sm.emission_enabled and sm.emission_energy_multiplier > 0.05:
		return null
	if sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return null   # saydam yüzeyler (gölge diskleri, cam) kendi yolunda
	# GÖLGELENDİRİLMEMEYİ SEÇMİŞ YÜZEY ATLANIR. `SHADING_MODE_UNSHADED`
	# "beni aydınlatma" demektir; bu gölgelendirici ise bir AYDINLATMA
	# modelidir. İkisini birleştirmek, yüzeyin kasıtlı kararını iptal eder.
	#
	# Bunlar 3B uzayda duran arayüz parçalarıdır (sabır çubuğu, şarj pipi,
	# seçim işareti) ve çoğu HER KARE `StandardMaterial3D` olarak yeniden
	# yazılır. Çevrilirlerse o yazma yolu sessizce ölür: `as StandardMaterial3D`
	# null döner, renk donar, hata çıkmaz. Deponun en pahalı kusur sınıfı.
	if sm.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
		return null
	var sh := ShaderMaterial.new()
	sh.shader = shader()
	sh.set_shader_parameter("albedo", sm.albedo_color)
	if sm.albedo_texture != null:
		sh.set_shader_parameter("albedo_texture", sm.albedo_texture)
	sh.set_shader_parameter("uv_scale", Vector2(sm.uv1_scale.x, sm.uv1_scale.y))
	# ── YÜZEY İŞİNİ TAŞI — ÖNCEDEN ÇÖPE GİDİYORDU ────────────────────────────
	#
	# Bu işlev malzemeyi komple değiştiriyor. Eskiden yalnız albedo, doku ve
	# UV taşınıyordu; `surface_kit.gd`in ürettiği normal harita, pürüzlülük
	# ve kenar ışığı sessizce kayboluyordu. Yani `SURFACE.apply` çağrıları
	# bu iki oyunda (market, tumble) HİÇBİR ŞEY yapmıyordu.
	#
	# Gölgelendiricide `normal_strength` varsayılanı 0.0 olduğu için normal
	# haritası OLMAYAN malzemeler bu satırlardan etkilenmez — mevcut görüntü
	# birebir korunur, kazanç yalnız SurfaceKit uygulanmış yüzeylerde çıkar.
	if sm.normal_enabled and sm.normal_texture != null:
		sh.set_shader_parameter("normal_texture", sm.normal_texture)
		sh.set_shader_parameter("normal_strength", sm.normal_scale)
	for k in p.keys():
		sh.set_shader_parameter(String(k), p[k])
	# Kontur AYRI BİR GEÇİŞ olarak eklenir; ana gölgelendirici değişmez.
	var kn := _kontur()
	if kn != null:
		sh.next_pass = kn
	return sh

## ── TİPTEN BAĞIMSIZ RENK ERİŞİMİ ────────────────────────────────────────────
##
## NEDEN VAR: bu dosya `StandardMaterial3D`i `ShaderMaterial`e çeviriyor ve
## çevrim, malzemeyi `as StandardMaterial3D` ile okuyan HER sistemi sessizce
## kapatıyor — atama `null`a yapılır, hata yoktur, hiçbir şey olmaz.
## Depoda ölçüldü: kostüm rengi ve mesafe kesmesi bu yüzden ölmüştü.
##
## Bu iki yardımcı malzemenin TİPİNE bakmadan albedo rengini okur/yazar.
## Çağıran taraf artık hangi tipte olduğunu bilmek zorunda değil.
##
## (2026-10-22: bu iki fonksiyon paylaşılan kiti dağıtırken yanlışlıkla
##  ezilmişti ve bibo-bash açılmıyordu; çağrı yerlerinden yeniden yazıldı.)

## Malzemenin albedo rengi. Tanımadığı tipte `varsayilan` döner.
static func renk_oku(m: Material, varsayilan := Color.WHITE) -> Color:
	if m == null:
		return varsayilan
	var sh := m as ShaderMaterial
	if sh != null:
		var v = sh.get_shader_parameter("albedo")
		if v is Color:
			return v
		return varsayilan
	var sm := m as StandardMaterial3D
	if sm != null:
		return sm.albedo_color
	return varsayilan


## Albedo rengini yazar. Yazabildiyse `true` döner — çağıran sessiz
## başarısızlığı görebilsin diye.
static func renk_yaz(m: Material, c: Color) -> bool:
	if m == null:
		return false
	var sh := m as ShaderMaterial
	if sh != null:
		sh.set_shader_parameter("albedo", c)
		return true
	var sm := m as StandardMaterial3D
	if sm != null:
		sm.albedo_color = c
		return true
	return false

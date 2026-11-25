extends Node3D

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")
## ── DEĞER BANDI — bu oyunda HİÇ ÇAĞRILMIYORDU ──────────────────────────
## `tools/qa/figureground.py`: 39 figürün 25'i okunurluk eşiğinin (3:1)
## altında, ortanca 2,35. Kod yorumları "yol ve çim artık OYUN bandında"
## diyordu ama bant ELLE seçilmiş renklerle tahmin edilmişti ve tutmuyordu:
## asfalt #9AA0AC = 0,626 · çim #6E9A72 = 0,556 · band 0,22-0,42.
## Sistem zaten addons altındaydı, hiç çağrılmamış.
const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")

# ── QA KANCALARI YALNIZ HATA AYIKLAMA DERLEMESİNDE OKUNUR ───────────────────
#
# Bu dosyadaki `OS.get_environment(...)` çağrıları geliştirme/ölçüm kancasıdır.
# Denetimde bulundu: yayın koduna gömülü duruyorlardı ve bazıları oynanışı
# doğrudan değiştiriyordu — `TUMBLE_COURSE` kayda `course_unlocked` yazıp TÜM
# bölümleri kalıcı açıyor, `NH_QA_AIM` nişanı devralıp otomatik ateş ediyor,
# `DASH_DIST` mesafeyi ileri sarıyor.
#
# GERÇEKÇİ CİDDİYET: normal bir Android/iOS cihazında kullanıcı uygulamaya
# ortam değişkeni geçiremez (kök ya da adb gerekir), yani telefonda pratik bir
# istismar değildi. Ama masaüstü dışa aktarımında tek satırlık bir kabuk
# komutuyla çalışır ve her hâlükârda hata ayıklama kancasının yayın
# derlemesinde durmasının bir gerekçesi yok.
#
# `OS.is_debug_build()` editörden/kaynaktan koşarken true döner, dışa
# aktarılmış YAYIN derlemesinde false. Böylece QA araçları (tools/qa/*)
# çalışmaya devam eder, oyuncunun eline geçen sürümde kanca ölüdür.
#
# ⚠ AMA YALNIZ MASAÜSTÜNDE. Ölçüldü (2026-11-08, emülatöre sonda konarak):
# Android'de uygulamaya ortam değişkeni GEÇİRİLEMİYOR ve `am start --esa
# command_line_args` ekstrası da ulaşmıyor (üç anahtar denendi). Yani
# buradaki kancalar CİHAZDA HİÇ ÇALIŞMAZ — masaüstü Godot koşumlarında
# çalışır. Cihazda bayrak gerekiyorsa yol `user://.qa_bayrak` dosyasıdır;
# örneği `night-hunt/scripts/main.gd:_qa_kanca()`.

## KADRAJ DERECELENDİRMESİ — vinyet + köşe soluklaştırma + ayrık tonlama.
## Ölçüm altı oyunun altısında da histogramın GÖLGE bandının boş olduğunu
## gösterdi; siyah çıpası olmayan görüntü ne kadar renk katılırsa katılsın
## "yıkanmış" görünür. Bkz. addons/umuty_engine/scripts/frame_grade.gd
const FRAME_GRADE := preload("res://addons/umuty_engine/scripts/frame_grade.gd")
const STYLIZE := preload("res://addons/umuty_engine/scripts/stylize.gd")
## REKLAM YERLEŞİMİ — sıklık sınırı ve yer tutucu burada (bkz. ad_bus.gd).
const AD_BUS := preload("res://addons/umuty_engine/scripts/ad_bus.gd")
## Kritik olaylar genel eşleme yerine KENDİ tasarlanmış efektini kullanır.
const FX := preload("res://addons/umuty_engine/scripts/fx_library.gd")
## YÜZEY KİTİ — yol ve kaldırım tek renk düz yüzeydi.
const SURFACE := preload("res://addons/umuty_engine/scripts/surface_kit.gd")

## ── QUATERNIUS ÇEVRE VARLIKLARI ─────────────────────────────────────────────
## Karakterle AYNI kaynaktan; üslup birliği buradan geliyor.
## `_Base` ve `_Mat` sonekli dosyalar aynı modelin varyantları — biri düz
## renkli, diğeri malzemeli. Malzemeli olanlar seçildi.
const Q_KOK := "res://assets/models/q_env/"
const Q_BINA := ["1Story_Mat", "1Story_GableRoof_Mat", "1Story_RoundRoof_Mat",
				 "2Story_Mat", "2Story_2_Mat", "2Story_Balcony_Mat",
				 "2Story_Center_Mat", "2Story_Columns_Mat"]
const Q_DOGA := ["Bush1", "Bush2", "Bush3", "Rock1", "Rock2", "Rock3"]
const Q_ARAC := ["NormalCar1", "NormalCar2", "SportsCar", "SportsCar2"]


## ── YOL MALZEMESİ DEĞER YAPISINA ÇEKİLİR ────────────────────────────────────
##
## Quaternius yol modelinin kendi malzemesi açık pembe-mor ve DÜZ. Modeli
## olduğu gibi koyunca ölçüm iki göstergeyi birden bozdu:
##   parlaklık_std 0.168 → 0.120 (sınır 0.16)
##   gölge oranı   0.138 → 0.056 (sınır 0.10)
## Yani daha önce ölçerek kurduğum siyah çıpa ve kontrast geri gitti.
##
## Modelin GEOMETRİSİ (kurb, kaldırım, çizgi) gerçek bir kazanç; sorun yalnız
## rengiydi. Hazır varlık kullanmak, o varlığın sanat yönünü de kabul etmek
## demek DEĞİLDİR — geometriyi alıp paleti kendi yapımıza çekiyoruz.
## Yola gerçek şehir detayı ekler: kurb, kaldırım kenarı, kanalizasyon kapağı,
## çatlak ve yama. Karakterin detay seviyesine yaklaşması için — düz bir asfalt
## şeridi, modellenmiş bir insanın yanında "kâğıttan kesilmiş" görünüyor.
## Asfalt yüzeyi — kabartmalı ve pürüzlülüğü değişken.
func _asfalt(seg: Node3D) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(8.0, SEG_LEN)
	# ALT BÖLÜNTÜ: normal harita düz bir dörtgende de çalışır ama ışığın
	# yüzey boyunca değişmesi için birkaç köşe noktası gerekiyor.
	pm.subdivide_width = 3
	pm.subdivide_depth = 5
	mi.mesh = pm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	# RENK IŞIĞIN TERSİNE ÇEKİLDİ.
	#
	# Albedo `#6E7480` (gri-mavi) idi ama ekranda MOR-BORDO çıkıyordu: gün
	# batımı güneşi sıcak, sis sıcak, `FrameGrade` ayrık tonlaması da gölgeleri
	# soğuk ışıkları sıcak yapıyor. Üçü birleşince nötr gri asfalt mora kaçtı.
	# Malzeme rengini ışığa göre değil, IŞIKTAN SONRAKİ SONUCA göre seçmek
	# gerekiyor — bu yüzden albedo daha soğuk ve daha doygunsuz.
	m.albedo_color = Color.from_hsv(0.55, 0.06, 0.46)
	m.albedo_texture = _yol_dokusu()
	m.uv1_scale = Vector3(1.0, SEG_LEN / 8.0, 1.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.roughness = 0.92
	SURFACE.apply(m, "granit", 7.0, 0.0)
	# ── UV ÖLÇEĞİ ÇAĞRIDAN SONRA YAZILIR — SESSİZ EZME ────────────────────
	#
	# `SURFACE.apply` içinde `mat.uv1_scale = Vector3(ölçek, ölçek, 1.0)` var ve
	# KOŞULSUZ yazıyor. Yukarıda yazılan (1.0, 1.5, 1.0) böylece (7.0, 7.0, 1.0)
	# oluyordu. Bu, bugün `ArtDirector`da düzeltilen desenin aynısı.
	#
	# AMA OYUNUN DEĞERİNİ GERİ KOYMAK DA YANLIŞ OLURDU: Godot'ta `uv1_scale`
	# albedo ile normal haritayı AYNI kanaldan besler. 7.0 granit kabartması
	# için seçilmiş; 1.0'a inince kabartma 8 metrede bir tekrarlar ve asfalt
	# grenine değil lekeye dönerdi.
	#
	# ASIL KUSUR SIKLIK DEĞİL GERİLMEDİR: düzlem 8 m × 12 m. (1.0, 1.5) dokuyu
	# yüzeyde KARE tutuyordu (8/8 ve 12/8). (7.0, 7.0) ise metre başına
	# 0.875 × 0.583 tekrar demek — desen koşu yönünde 1.5 kat gerilir.
	# Çözüm ikisini uzlaştırır: sıklığı 7.0'da tut, oranı düzelt.
	m.uv1_scale = Vector3(7.0, 7.0 * SEG_LEN / 8.0, 1.0)
	# Kabartma yolda görünür olmalı ama abartılmamalı: yol arka plan yüzeyi,
	# kahraman değil.
	m.normal_scale = 0.26
	mi.set_surface_override_material(0, m)
	seg.add_child(mi)


func _yol_detay(seg: Node3D) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(_next_seg_z) * 7919

	# ── KURB: yolu kaldırımdan ayıran yükselti. Şehir hissinin temeli. ─────
	for sx in [-1.0, 1.0]:
		var kurb := MeshInstance3D.new()
		var km := BoxMesh.new()
		km.size = Vector3(0.34, 0.20, SEG_LEN)
		kurb.mesh = km
		kurb.position = Vector3(4.15 * sx, 0.10, 0.0)
		var kmat := StandardMaterial3D.new()
		kmat.albedo_color = Color("#9AA0AC")
		SURFACE.apply(kmat, "granit", 5.0, 0.0)
		kmat.normal_scale = 0.22
		kurb.set_surface_override_material(0, kmat)
		seg.add_child(kurb)

	# ── KANALİZASYON KAPAĞI: her segmentte bir, rastgele şeritte ──────────
	if r.randf() < 0.55:
		var kap := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.42
		cm.bottom_radius = 0.42
		cm.height = 0.03
		cm.radial_segments = 14
		kap.mesh = cm
		kap.position = Vector3(r.randf_range(-3.0, 3.0), 0.02, r.randf_range(-4.0, 4.0))
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color("#4E545E")
		cmat.roughness = 0.7
		SURFACE.apply(cmat, "granit", 2.0, 0.0)
		kap.set_surface_override_material(0, cmat)
		seg.add_child(kap)

	# ── ASFALT YAMASI DENENDİ VE KALDIRILDI ───────────────────────────────
	# Yolun üstüne farklı tonda dikdörtgenler koydum; boyutlarını küçültüp
	# tonlarını yaklaştırmama rağmen ekranda hâlâ YOLA KONMUŞ LEVHA gibi
	# okundular, asfalt yaması gibi değil. Sebep basit: yama ile yol arasında
	# keskin bir kenar var ve gerçek yamada o kenar dağınıktır.
	# Keskin kenarlı düz dikdörtgen, dokuyu zenginleştirmek yerine kirletiyor.
	# Yüzey zenginliği zaten `SurfaceKit` normal haritasından geliyor.

	# ── ÇATLAKLAR KALDIRILDI ──────────────────────────────────────────────
	# İnce koyu şeritler ekranda çatlak değil ÇİZİK gibi okundu: gerçek
	# çatlak dallanır ve kenarları dağınıktır, düz ince kutu değildir.
	# Yüzey kırılması artık normal haritadan geliyor — orası doğru yeri.


func _yol_malzemesi(kok: Node) -> void:
	for mi in _mesh_topla(kok):
		var m: Material = (mi as MeshInstance3D).get_active_material(0)
		var sm: StandardMaterial3D = m as StandardMaterial3D
		if sm == null:
			continue
		var k := sm.duplicate() as StandardMaterial3D
		# ASFALT SOĞUK VE ORTA-KOYU: sıcak oyuncu ve sıcak çörekler üstünde
		# öne çıksın. Değer bandının ÜST ucunda duruyor — kadranı yutmasın.
		var l: float = k.albedo_color.get_luminance()
		if l > 0.45:
			k.albedo_color = Color.from_hsv(0.60, 0.10, 0.40)      # asfalt
		else:
			k.albedo_color = Color.from_hsv(0.09, 0.16, 0.30)      # kaldırım/kurb
		k.roughness = 0.88
		SURFACE.apply(k, "granit", 6.0, 0.0)
		# ARKA PLAN YÜZEYİNDE KABARTMA KISIK — bkz. bibo-bash dersi: doku her
		# yere eşit gelince dikkat gradyanı düzleşiyor.
		k.normal_scale = 0.16
		(mi as MeshInstance3D).set_surface_override_material(0, k)


func _mesh_topla(n: Node) -> Array:
	var out: Array = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_mesh_topla(c))
	return out


## Quaternius modeli yükle. Dosya yoksa `null` döner — çağıran taraf atlar.
## Eksik varlıkta çökmek yerine o segmenti boş bırakmak doğru: oyun devam eder.
func _q_yukle(ad: String) -> Node3D:
	var yol := Q_KOK + ad + ".glb"
	if not ResourceLoader.exists(yol):
		return null
	return (load(yol) as PackedScene).instantiate() as Node3D
## Bibo Dash — endless corridor runner. World recycles ~10 road segments, so the
## whole scene stays a few hundred draw calls no matter how far you run.

const SEG_LEN := 12.0
const SEGS_AHEAD := 9
const LANES := [-2.2, 0.0, 2.2]

## Authored spawn patterns — designed teaching/risk shapes, not random noise.
## dz = offset within the segment; coins with y>0 form arcs (jump rewards).
const ELLE_PATTERNS := [
	{ "diff": 0, "obstacles": [{ "lane": 1, "kind": "crate", "dz": 0.0 }],
		"coins": [{ "lane": 0, "dz": -1.6 }, { "lane": 0, "dz": 0.0 }, { "lane": 0, "dz": 1.6 }] },
	{ "diff": 0, "obstacles": [{ "lane": 1, "kind": "hurdle", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.6, "y": 0.7 }, { "lane": 1, "dz": 0.0, "y": 0.7 }, { "lane": 1, "dz": 1.6, "y": 0.7 }] },
	{ "diff": 0, "obstacles": [{ "lane": 2, "kind": "crate", "dz": 0.0 }],
		"coins": [{ "lane": 2, "dz": -1.4, "y": 1.2 }, { "lane": 2, "dz": 0.0, "y": 2.0 }, { "lane": 2, "dz": 1.4, "y": 1.2 }] },
	{ "diff": 0, "obstacles": [],
		"coins": [{ "lane": 0, "dz": -3.0 }, { "lane": 1, "dz": -1.0 }, { "lane": 2, "dz": 1.0 }, { "lane": 1, "dz": 3.0 }] },
	{ "diff": 1, "obstacles": [{ "lane": 0, "kind": "crate", "dz": 0.0 }, { "lane": 1, "kind": "crate", "dz": 0.0 }],
		"coins": [{ "lane": 2, "dz": -1.5 }, { "lane": 2, "dz": 0.0 }, { "lane": 2, "dz": 1.5 }] },
	{ "diff": 1, "obstacles": [{ "lane": 0, "kind": "hurdle", "dz": 0.0 }, { "lane": 2, "kind": "hurdle", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.5 }, { "lane": 1, "dz": 0.0 }, { "lane": 1, "dz": 1.5 }] },
	{ "diff": 1, "obstacles": [{ "lane": 1, "kind": "crate", "dz": -2.5 }, { "lane": 1, "kind": "hurdle", "dz": 2.5 }],
		"coins": [{ "lane": 1, "dz": 0.0 }] },
	{ "diff": 1, "obstacles": [],
		"coins": [{ "lane": 0, "dz": -2.0 }, { "lane": 1, "dz": -2.0 }, { "lane": 2, "dz": -2.0 },
			{ "lane": 0, "dz": 0.5 }, { "lane": 1, "dz": 0.5 }, { "lane": 2, "dz": 0.5 }] },
	{ "diff": 2, "obstacles": [{ "lane": 0, "kind": "crate", "dz": -3.0 }, { "lane": 1, "kind": "crate", "dz": 0.0 }, { "lane": 2, "kind": "crate", "dz": 3.0 }],
		"coins": [{ "lane": 0, "dz": 0.0 }, { "lane": 2, "dz": -3.0 }] },
	{ "diff": 2, "obstacles": [{ "lane": 0, "kind": "hurdle", "dz": 0.0 }, { "lane": 1, "kind": "crate", "dz": 0.0 }],
		"coins": [{ "lane": 2, "dz": -1.5 }, { "lane": 2, "dz": 0.0 }, { "lane": 2, "dz": 1.5 }] },
	## ---- yeni tipler: öğreten kolay desenler ----
	{ "diff": 0, "obstacles": [{ "lane": 1, "kind": "pothole", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.6, "y": 0.7 }, { "lane": 1, "dz": 0.0, "y": 1.1 }, { "lane": 1, "dz": 1.6, "y": 0.7 }] },
	{ "diff": 0, "obstacles": [{ "lane": 0, "kind": "hydrant", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.5 }, { "lane": 1, "dz": 0.0 }, { "lane": 1, "dz": 1.5 }] },
	{ "diff": 0, "obstacles": [{ "lane": 2, "kind": "sawhorse", "dz": 0.0 }],
		"coins": [{ "lane": 2, "dz": -1.4, "y": 0.9 }, { "lane": 2, "dz": 0.0, "y": 1.4 }, { "lane": 2, "dz": 1.4, "y": 0.9 }] },
	{ "diff": 0, "obstacles": [{ "lane": 1, "kind": "pipe", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.5 }, { "lane": 1, "dz": 1.5 }] },
	{ "diff": 0, "obstacles": [{ "lane": 1, "kind": "sign", "dz": 0.0 }],
		"coins": [{ "lane": 0, "dz": -1.0 }, { "lane": 0, "dz": 0.5 }] },
	## ---- orta: çift tehdit / davranışlı tipler ----
	{ "diff": 1, "obstacles": [{ "lane": 1, "kind": "barrier", "dz": 0.0 }, { "lane": 0, "kind": "pothole", "dz": 2.5 }],
		"coins": [{ "lane": 2, "dz": -1.0 }, { "lane": 2, "dz": 0.5 }, { "lane": 2, "dz": 2.0 }] },
	{ "diff": 1, "obstacles": [{ "lane": 1, "kind": "cart", "dz": -3.0 }],
		"coins": [{ "lane": 0, "dz": -1.5 }, { "lane": 0, "dz": 0.0 }, { "lane": 0, "dz": 1.5 }] },
	{ "diff": 1, "obstacles": [{ "lane": 0, "kind": "birds", "dz": 0.0 }, { "lane": 2, "kind": "birds", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.5 }, { "lane": 1, "dz": 0.0 }, { "lane": 1, "dz": 1.5 }] },
	{ "diff": 1, "obstacles": [{ "lane": 2, "kind": "hydrant", "dz": -2.5 }, { "lane": 2, "kind": "pipe", "dz": 2.5 }],
		"coins": [{ "lane": 2, "dz": 0.0 }] },
	{ "diff": 1, "obstacles": [{ "lane": 1, "kind": "slider", "dz": 0.0 }],
		"coins": [{ "lane": 0, "dz": -2.0 }, { "lane": 2, "dz": 2.0 }] },
	{ "diff": 1, "obstacles": [{ "lane": 0, "kind": "sawhorse", "dz": 0.0 }, { "lane": 1, "kind": "sign", "dz": 3.0 }],
		"coins": [{ "lane": 2, "dz": -1.0 }, { "lane": 2, "dz": 1.0 }, { "lane": 2, "dz": 3.0 }] },
	## ---- zor: üç tehdit / karışık fiiller ----
	{ "diff": 2, "obstacles": [{ "lane": 0, "kind": "barrier", "dz": 0.0 }, { "lane": 1, "kind": "pipe", "dz": 0.0 }, { "lane": 2, "kind": "pothole", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": 2.5 }] },
	{ "diff": 2, "obstacles": [{ "lane": 1, "kind": "cart", "dz": -2.0 }, { "lane": 0, "kind": "hydrant", "dz": 1.5 }],
		"coins": [{ "lane": 2, "dz": -1.0 }, { "lane": 2, "dz": 0.5 }, { "lane": 2, "dz": 2.0 }] },
	{ "diff": 2, "obstacles": [{ "lane": 0, "kind": "birds", "dz": -2.0 }, { "lane": 1, "kind": "slider", "dz": 1.5 }],
		"coins": [{ "lane": 2, "dz": -2.0 }, { "lane": 2, "dz": 0.0 }] },
	{ "diff": 2, "obstacles": [{ "lane": 0, "kind": "sign", "dz": 0.0 }, { "lane": 2, "kind": "sawhorse", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.4, "y": 0.7 }, { "lane": 1, "dz": 0.0, "y": 0.7 }, { "lane": 1, "dz": 1.4, "y": 0.7 }] },
	{ "diff": 2, "obstacles": [{ "lane": 1, "kind": "barrier", "dz": -2.5 }, { "lane": 1, "kind": "birds", "dz": 2.5 }],
		"coins": [{ "lane": 1, "dz": 0.0 }, { "lane": 0, "dz": 0.0 }] },
	## ---- uzman (700m+): davranışlı tipler üst üste ----
	{ "diff": 3, "obstacles": [{ "lane": 0, "kind": "cart", "dz": -3.0 }, { "lane": 1, "kind": "slider", "dz": 0.0 }],
		"coins": [{ "lane": 2, "dz": -1.5 }, { "lane": 2, "dz": 0.5 }] },
	{ "diff": 3, "obstacles": [{ "lane": 0, "kind": "pipe", "dz": 0.0 }, { "lane": 1, "kind": "pipe", "dz": 0.0 }, { "lane": 2, "kind": "pothole", "dz": 0.0 }],
		"coins": [{ "lane": 2, "dz": 2.5, "y": 0.7 }] },
	{ "diff": 3, "obstacles": [{ "lane": 1, "kind": "birds", "dz": -3.0 }, { "lane": 1, "kind": "barrier", "dz": 0.5 }, { "lane": 0, "kind": "hydrant", "dz": 3.5 }],
		"coins": [{ "lane": 2, "dz": -1.5 }, { "lane": 2, "dz": 0.0 }, { "lane": 2, "dz": 1.5 }] },
	{ "diff": 3, "obstacles": [{ "lane": 0, "kind": "slider", "dz": -2.0 }, { "lane": 2, "kind": "cart", "dz": 1.0 }],
		"coins": [{ "lane": 1, "dz": -2.0 }, { "lane": 1, "dz": 0.0 }, { "lane": 1, "dz": 2.0 }] },
	## ---- BİYOM-ÖZEL desenler (havuz filtresi: sadece o biyomda çıkar) ----
	## YAĞMUR (3): ıslak sokak = çukur + bariyer ağırlıklı
	{ "diff": 1, "biome": 3, "obstacles": [{ "lane": 0, "kind": "pothole", "dz": -2.0 }, { "lane": 1, "kind": "pothole", "dz": 0.5 }],
		"coins": [{ "lane": 2, "dz": -1.5 }, { "lane": 2, "dz": 0.0 }, { "lane": 2, "dz": 1.5 }] },
	{ "diff": 2, "biome": 3, "obstacles": [{ "lane": 1, "kind": "pothole", "dz": -2.5 }, { "lane": 2, "kind": "pothole", "dz": 0.0 }, { "lane": 0, "kind": "barrier", "dz": 2.5 }],
		"coins": [{ "lane": 0, "dz": -1.0 }, { "lane": 1, "dz": 2.5, "y": 0.7 }] },
	{ "diff": 2, "biome": 3, "obstacles": [{ "lane": 1, "kind": "cart", "dz": -2.0 }, { "lane": 0, "kind": "pothole", "dz": 1.0 }],
		"coins": [{ "lane": 2, "dz": -1.5 }, { "lane": 2, "dz": 0.5 }] },
	## ŞAFAK (4): kuşlar uyanıyor
	{ "diff": 1, "biome": 4, "obstacles": [{ "lane": 1, "kind": "birds", "dz": 0.0 }],
		"coins": [{ "lane": 0, "dz": -1.5 }, { "lane": 0, "dz": 0.0 }, { "lane": 0, "dz": 1.5 }] },
	{ "diff": 2, "biome": 4, "obstacles": [{ "lane": 0, "kind": "birds", "dz": -2.0 }, { "lane": 2, "kind": "birds", "dz": 0.0 }, { "lane": 1, "kind": "birds", "dz": 2.0 }],
		"coins": [{ "lane": 1, "dz": -3.5 }, { "lane": 0, "dz": 3.5 }] },
	{ "diff": 2, "biome": 4, "obstacles": [{ "lane": 1, "kind": "birds", "dz": -1.5 }, { "lane": 1, "kind": "hydrant", "dz": 2.0 }],
		"coins": [{ "lane": 2, "dz": -1.0 }, { "lane": 2, "dz": 0.5 }, { "lane": 2, "dz": 2.0 }] },
	## FESTİVAL (5): tabelalar + konfeti kemerleri
	{ "diff": 1, "biome": 5, "obstacles": [{ "lane": 1, "kind": "sign", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -2.2, "y": 0.9 }, { "lane": 1, "dz": 2.2, "y": 0.9 }, { "lane": 0, "dz": 0.0 }] },
	{ "diff": 2, "biome": 5, "obstacles": [{ "lane": 0, "kind": "sign", "dz": -2.0 }, { "lane": 2, "kind": "sign", "dz": 0.5 }],
		"coins": [{ "lane": 1, "dz": -1.5, "y": 0.7 }, { "lane": 1, "dz": 0.0, "y": 1.1 }, { "lane": 1, "dz": 1.5, "y": 0.7 }] },
	{ "diff": 3, "biome": 5, "obstacles": [{ "lane": 1, "kind": "sign", "dz": -2.5 }, { "lane": 0, "kind": "slider", "dz": 0.5 }],
		"coins": [{ "lane": 2, "dz": -1.0 }, { "lane": 2, "dz": 1.0 }] },
	## ---- genel havuz genişlemesi (21) ----
	{ "diff": 0, "obstacles": [{ "lane": 0, "kind": "barrier", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.5 }, { "lane": 1, "dz": 0.0 }, { "lane": 1, "dz": 1.5 }] },
	{ "diff": 0, "obstacles": [{ "lane": 2, "kind": "pothole", "dz": 0.0 }],
		"coins": [{ "lane": 2, "dz": -1.6, "y": 0.7 }, { "lane": 2, "dz": 1.6, "y": 0.7 }] },
	{ "diff": 0, "obstacles": [{ "lane": 1, "kind": "hydrant", "dz": -2.0 }, { "lane": 1, "kind": "hydrant", "dz": 2.0 }],
		"coins": [{ "lane": 0, "dz": 0.0 }, { "lane": 2, "dz": 0.0 }] },
	{ "diff": 0, "obstacles": [],
		"coins": [{ "lane": 1, "dz": -3.0, "y": 0.7 }, { "lane": 1, "dz": -1.5, "y": 1.3 }, { "lane": 1, "dz": 0.0, "y": 1.7 }, { "lane": 1, "dz": 1.5, "y": 1.3 }, { "lane": 1, "dz": 3.0, "y": 0.7 }] },
	{ "diff": 0, "obstacles": [{ "lane": 0, "kind": "sawhorse", "dz": 0.0 }, { "lane": 2, "kind": "sawhorse", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.5 }, { "lane": 1, "dz": 0.0 }, { "lane": 1, "dz": 1.5 }] },
	{ "diff": 1, "obstacles": [{ "lane": 1, "kind": "pipe", "dz": -2.5 }, { "lane": 1, "kind": "crate", "dz": 2.5 }],
		"coins": [{ "lane": 1, "dz": 0.0 }] },
	{ "diff": 1, "obstacles": [{ "lane": 0, "kind": "crate", "dz": 0.0 }, { "lane": 2, "kind": "pothole", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.5 }, { "lane": 1, "dz": 0.0 }, { "lane": 1, "dz": 1.5 }] },
	{ "diff": 1, "obstacles": [{ "lane": 2, "kind": "barrier", "dz": -2.0 }, { "lane": 0, "kind": "barrier", "dz": 2.0 }],
		"coins": [{ "lane": 1, "dz": -2.0 }, { "lane": 1, "dz": 0.0 }, { "lane": 1, "dz": 2.0 }] },
	{ "diff": 1, "obstacles": [{ "lane": 1, "kind": "sign", "dz": -2.0 }, { "lane": 1, "kind": "pothole", "dz": 2.5 }],
		"coins": [{ "lane": 0, "dz": 0.0 }, { "lane": 2, "dz": 0.0 }] },
	{ "diff": 1, "obstacles": [{ "lane": 0, "kind": "hurdle", "dz": 0.0 }, { "lane": 1, "kind": "sawhorse", "dz": 2.5 }],
		"coins": [{ "lane": 2, "dz": -1.0 }, { "lane": 2, "dz": 1.0 }, { "lane": 2, "dz": 3.0 }] },
	{ "diff": 1, "obstacles": [{ "lane": 2, "kind": "cart", "dz": -3.5 }],
		"coins": [{ "lane": 1, "dz": -1.5 }, { "lane": 0, "dz": 0.0 }, { "lane": 1, "dz": 1.5 }] },
	{ "diff": 2, "obstacles": [{ "lane": 0, "kind": "pipe", "dz": 0.0 }, { "lane": 1, "kind": "barrier", "dz": 0.0 }],
		"coins": [{ "lane": 2, "dz": -1.5 }, { "lane": 2, "dz": 0.0 }, { "lane": 2, "dz": 1.5 }] },
	{ "diff": 2, "obstacles": [{ "lane": 1, "kind": "slider", "dz": -2.0 }, { "lane": 1, "kind": "hurdle", "dz": 3.0 }],
		"coins": [{ "lane": 0, "dz": 0.0 }, { "lane": 2, "dz": 0.5 }] },
	{ "diff": 2, "obstacles": [{ "lane": 0, "kind": "birds", "dz": 0.0 }, { "lane": 1, "kind": "pothole", "dz": 0.0 }, { "lane": 2, "kind": "sawhorse", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": 2.5 }] },
	{ "diff": 2, "obstacles": [{ "lane": 2, "kind": "hydrant", "dz": -2.5 }, { "lane": 1, "kind": "cart", "dz": 0.0 }],
		"coins": [{ "lane": 0, "dz": -1.5 }, { "lane": 0, "dz": 0.0 }, { "lane": 0, "dz": 1.5 }] },
	{ "diff": 2, "obstacles": [{ "lane": 1, "kind": "crate", "dz": -3.0 }, { "lane": 1, "kind": "pipe", "dz": 0.0 }, { "lane": 1, "kind": "pothole", "dz": 3.0 }],
		"coins": [{ "lane": 0, "dz": -3.0 }, { "lane": 2, "dz": 0.0 }, { "lane": 0, "dz": 3.0 }] },
	{ "diff": 3, "obstacles": [{ "lane": 0, "kind": "cart", "dz": -2.5 }, { "lane": 1, "kind": "barrier", "dz": 0.0 }, { "lane": 2, "kind": "pipe", "dz": 2.5 }],
		"coins": [{ "lane": 2, "dz": -1.0 }, { "lane": 0, "dz": 2.0 }] },
	{ "diff": 3, "obstacles": [{ "lane": 1, "kind": "slider", "dz": -3.0 }, { "lane": 1, "kind": "slider", "dz": 2.0 }],
		"coins": [{ "lane": 0, "dz": -0.5 }, { "lane": 2, "dz": -0.5 }] },
	{ "diff": 3, "obstacles": [{ "lane": 0, "kind": "pothole", "dz": -2.0 }, { "lane": 1, "kind": "birds", "dz": 0.0 }, { "lane": 2, "kind": "barrier", "dz": 2.0 }],
		"coins": [{ "lane": 0, "dz": 0.5 }, { "lane": 1, "dz": 3.5 }] },
	{ "diff": 3, "obstacles": [{ "lane": 2, "kind": "cart", "dz": -3.0 }, { "lane": 0, "kind": "sign", "dz": 0.0 }, { "lane": 1, "kind": "hydrant", "dz": 3.0 }],
		"coins": [{ "lane": 1, "dz": -1.5 }, { "lane": 2, "dz": 1.5 }] },
	{ "diff": 3, "obstacles": [{ "lane": 1, "kind": "barrier", "dz": -2.5 }, { "lane": 0, "kind": "pipe", "dz": 0.0 }, { "lane": 2, "kind": "pothole", "dz": 0.0 }, { "lane": 1, "kind": "sawhorse", "dz": 3.0 }],
		"coins": [{ "lane": 2, "dz": 2.0, "y": 0.7 }] },
	{ "diff": 3, "obstacles": [{ "lane": 0, "kind": "slider", "dz": -1.5 }, { "lane": 2, "kind": "birds", "dz": 1.5 }],
		"coins": [{ "lane": 1, "dz": -3.0 }, { "lane": 1, "dz": 0.0 }, { "lane": 1, "dz": 3.0 }] },
	## ---- yeni tipler (Dalga-3): rögar, tezgah, top, bisiklet, çamaşır, kaykaycı, robot ----
	{ "diff": 0, "obstacles": [{ "lane": 1, "kind": "manhole", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -1.6, "y": 0.7 }, { "lane": 1, "dz": 1.6, "y": 0.7 }] },
	{ "diff": 1, "obstacles": [{ "lane": 0, "kind": "stand", "dz": 0.0 }],
		"coins": [{ "lane": 2, "dz": -1.5 }, { "lane": 2, "dz": 0.0 }, { "lane": 2, "dz": 1.5 }] },
	{ "diff": 1, "obstacles": [{ "lane": 1, "kind": "ball", "dz": 0.0 }],
		"coins": [{ "lane": 1, "dz": -2.5 }, { "lane": 1, "dz": 2.5 }] },
	{ "diff": 1, "obstacles": [{ "lane": 1, "kind": "laundry", "dz": 0.0 }, { "lane": 0, "kind": "manhole", "dz": 2.5 }],
		"coins": [{ "lane": 2, "dz": -1.0 }, { "lane": 2, "dz": 1.0 }] },
	{ "diff": 2, "obstacles": [{ "lane": 2, "kind": "bike", "dz": -4.0 }],
		"coins": [{ "lane": 0, "dz": -1.5 }, { "lane": 0, "dz": 0.0 }, { "lane": 0, "dz": 1.5 }] },
	{ "diff": 2, "obstacles": [{ "lane": 1, "kind": "sweeper", "dz": -2.0 }, { "lane": 0, "kind": "manhole", "dz": 2.0 }],
		"coins": [{ "lane": 2, "dz": -1.0 }, { "lane": 2, "dz": 0.5 }, { "lane": 2, "dz": 2.0 }] },
	{ "diff": 2, "obstacles": [{ "lane": 1, "kind": "weaver", "dz": 0.0 }],
		"coins": [{ "lane": 0, "dz": -2.0 }, { "lane": 2, "dz": 2.0 }] },
	{ "diff": 3, "obstacles": [{ "lane": 0, "kind": "ball", "dz": -2.0 }, { "lane": 2, "kind": "stand", "dz": 1.0 }],
		"coins": [{ "lane": 1, "dz": -1.0 }, { "lane": 1, "dz": 1.0 }] },
	{ "diff": 3, "obstacles": [{ "lane": 1, "kind": "bike", "dz": -4.5 }, { "lane": 0, "kind": "weaver", "dz": 1.0 }],
		"coins": [{ "lane": 2, "dz": -1.5 }, { "lane": 2, "dz": 0.5 }] },
]


## ── DESEN KATALOĞU: 70 ELLE + 560 ÜRETİLMİŞ ───────────────────────────────
## Yukarıdaki 70 desen ELLE yazıldı ve öyle kalıyor: bölgeye özel olanlar
## (`biome` alanı), elle yerleştirilmiş para yayları ve tasarımcının ritim
## kararları burada. Üretilmiş 560 desen onların YERİNE değil YANINA geliyor.
##
## Üretilmişler `data/content/desenler.json` içinde; üreticisi
## `tools/content/dash_desenler.py`. Desen orada bir RİTİM olarak tanımlı:
## 8 birimlik ölçü, her birim ya bir hamle ister ya nefes verir. Zorluk
## etiketi hesaplanır (yoğunluk × darlık × şerit maliyeti), iddia edilmez.
##
## Üretici oynanamaz ölçüleri REDDEDİYOR ve kaç tane elediğini yazıyor:
## 1604 ölçü elendi (zıplamanın ardından kayma, üç ardışık hamle, arka
## arkaya iki şerit değişimi). Eleme sebepleri üreticinin başında yazılı.
var PATTERNS: Array = []


## ── GÜÇ VE KARAKTER KATALOĞU ───────────────────────────────────────────────
## Pasifler eskiden `if _perk == "character-c"` biçiminde BEŞ AYRI YERE
## serpiştirilmişti. Altı karakterde çalışır, yirmi dörtte çalışmaz: yeni
## karakter eklemek motorun beş yerine dokunmak demektir ve bir yeri unutmak
## pasifi sessizce ölü bırakır.
##
## Artık pasif bir `(tur, deger)` çifti. Motor `_pasif("hiz", 1.0)` diye
## sorar; hangi karakterin kuşanıldığını BİLMEZ. Bu, bu depoda üç kez
## kırılan "eşlemeyi kimliğe bağlama" hatasının kalıcı çözümü.
var _gucler := {}              # etki -> güç sözlüğü
var _guc_bolge := []           # bölge -> [güç id]
var _guc_id := {}              # id -> güç sözlüğü
var _karakterler: Array = []
var _pasif_tur := ""
var _pasif_deger := 1.0


func _guc_yukle() -> void:
	var f := FileAccess.open("res://data/content/gucler.json", FileAccess.READ)
	if f == null:
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if not (v is Dictionary):
		return
	var d: Dictionary = v
	for g in d.get("gucler", []):
		var gd: Dictionary = g
		_guc_id[String(gd["id"])] = gd
		_gucler[String(gd["etki"])] = gd
	_guc_bolge = d.get("bolge_palet", [])


func _karakter_yukle() -> void:
	ROSTER = ELLE_ROSTER.duplicate(true)
	var f := FileAccess.open("res://data/content/karakterler.json", FileAccess.READ)
	if f == null:
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Dictionary:
		_karakterler = (v as Dictionary).get("karakterler", [])
	if not _karakterler.is_empty():
		ROSTER = _karakterler


## Kuşanılan karakterin pasifi bu türdense değerini, değilse varsayılanı
## döndürür. Motorun karakter kimliğini bilmesine gerek yok.
func _pasif(tur: String, varsayilan: float) -> float:
	return _pasif_deger if _pasif_tur == tur else varsayilan


func _karakter_kur() -> void:
	var kid := String(SaveBus.get_value("equipped", ""))
	_pasif_tur = ""
	_pasif_deger = 1.0
	for k in _karakterler:
		var kd: Dictionary = k
		if String(kd["id"]) == kid:
			_pasif_tur = String(kd["pasif_tur"])
			_pasif_deger = float(kd["pasif_deger"])
			return
	# Kayıt yoksa ilk (bedava) karakter kuşanılır — oyuncu pasifsiz kalmaz.
	if not _karakterler.is_empty():
		var ilk: Dictionary = _karakterler[0]
		_pasif_tur = String(ilk["pasif_tur"])
		_pasif_deger = float(ilk["pasif_deger"])


## Bu bölgede düşebilecek güçler. KAP: 12 gücün hepsi her yerde düşmez;
## bölge kendi ritmini öğretir.
## Güç doğuş eşiği: kaç segmentte bir güç düşer. `guc_sikligi` pasifi bunu
## kısaltır. Ayrı fonksiyon çünkü testin ölçebilmesi gerekiyor — ölçülemeyen
## etki, olmayan etkidir.
func guc_esigi() -> int:
	return maxi(3, int(round(9.0 / maxf(_pasif("guc_sikligi", 1.0), 0.1))))


func _guc_havuzu(bolge: int) -> Array:
	if _guc_bolge.is_empty():
		return ["miknatis", "kalkan", "roket", "cift_puan"]
	return _guc_bolge[clampi(bolge, 0, _guc_bolge.size() - 1)]


func _desen_yukle() -> void:
	PATTERNS = ELLE_PATTERNS.duplicate(true)
	var f := FileAccess.open("res://data/content/desenler.json", FileAccess.READ)
	if f == null:
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if not (v is Dictionary):
		return
	for d in (v as Dictionary).get("desenler", []):
		PATTERNS.append(d)

var player: PlayerRunner
var _cam: Camera3D
var _cam_trauma := 0.0
var _segments: Array = []      # [{node, z}]
var _next_seg_z := 0.0
var _obstacles: Array = []     # [{node, lane, z}]
var _coins: Array = []         # [{node, lane, z}]
var _rng := RandomNumberGenerator.new()
## Ayak sesi zamanlayıcısı — sağ/sol ayak dönüşümlü çalar.
var _adim_t := 0.0
var _adim_sag := true
var coins := 0
var best := 0
## GÜNLÜK SERİ — `addons/umuty_engine/scripts/seri.gd` (saf mantık, 11 oyunda
## aynı md5). Koşu BAŞINDA işlenir, uygulama açılışında değil: açılışı
## "oynadı" saymak, menüyü açıp kapatan oyuncuya hak etmediği seri verir.
var seri: RefCounted = null
## HAFTALIK MEYDAN OKUMA — `addons/umuty_engine/scripts/etkinlik.gd`.
## Hafta anahtarı cihaz tarihinden türetilir; sunucu yok (bkz. dosya künyesi).
var etkinlik: RefCounted = null
## KARAR ÖLÇERİ.
##
## ESKİ TASARIM: `buzz` 100'e ulaşınca FEVER KENDİLİĞİNDEN başlıyordu. Dört
## gücün dördü de aynı şekilde otomatikti; oyuncunun koşu boyunca verdiği tek
## karar şerit değiştirmekti. Kullanıcının "özel güçler yok, hepsi kendiliğinden
## tetikleniyor" şikâyeti tam olarak buydu.
##
## YENİ TASARIM: ölçer dolunca HAZIR olur ve oyuncu İKİ FARKLI ŞEKİLDE harcar:
##   ATILIM  — 4 sn dokunulmazlık + engelleri parçalama + hız. Güvenlik satın alır.
##   ZİYAFET — 7 sn mıknatıs + çift skor, AMA korumasız. Skor satın alır.
## İkisi aynı kaynağı tüketir, yani her kullanım bir seçim. Üstelik harcamayıp
## beklemek "kat" biriktirir ve gücü büyütür — bu da "ne zaman" kararını doğurur.
## Kalabalık bir bölüm geliyorsa ATILIM, çörek dolu bir düzlük varsa ZİYAFET.
var buzz := 0.0            # 100 = HAZIR
var fever_t := 0.0
## Harcanmadan biriken fazlalık ve ulaşılan kat (0 = temel, 2 = en güçlü).
var _kat := 0
var _kat_dolum := 0.0
const KAT_TAVAN := 2
## Etkin harcama türü ve süresi.
var _atilim_t := 0.0
var _parcalanan := 0
var _trail_t := 0.0
var _fever_glow: ColorRect   # golden screen-edge pulse while FEVER runs
var _sun: DirectionalLight3D
var _env: Environment
var _sky: ProceduralSkyMaterial
var _skyline_mats: Array = []   # window materials — lit up by night (biome)
var _audio: Array = []
var _music: AudioStreamPlayer
var _coin_chain := 0
var tracker: MissionTracker
var _dist_evt_t := 0.0
var state := "menu" # menu | run | results
var _hud: HudDash
var _menus: MenusDash
var _shell: GameShell
var _tut := {"lane": false, "jump": false, "slide": false} # first-run coaching
var _pickups: Array = []       # power-up nesneleri [{node, lane, z, kind, got}]
var _pu_magnet := 0.0          # kalan süreler
var _pu_x2 := 0.0
var _pu_yagmur := 0.0          # çörek yağmuru
var _yagmur_bekle := 0.0       # yağmur sırası arası
var _pu_hayalet := 0.0         # engel dokunmuyor (çörek de toplanmıyor)
var _pu_yay := 0.0             # zıplama yüksekliği
var _pu_serit := 0.0           # oyuncunun şeridi boşalır
var _shield := false
var _shield_node: MeshInstance3D
var _bonus := 0.0              # ×2 skor birikimi
var _pu_seg := 0               # power-up ritmi sayacı
var _ads: Node
var daily_mode := false        # günlük koşu: tarih-seed'li, ayrı skor tablosu
var _rain: CPUParticles3D
var _confetti: CPUParticles3D
var _biome_idx := 0
var _backdrop: Node3D          # golden-hour postcard rig, follows the runner's z
var _bd_clouds: Array = []     # [{node, spd}]
var _balloon: MeshInstance3D
var _balloon_t := 0.0

## Unlockable runners — donuts are the currency.
## ═══════════════════════════════════════════════════════════════════════════
## BİNEK SİSTEMİ — YENİ MEKANİK DEĞİL, VAR OLANIN KİMLİĞE BAĞLANMASI
## ═══════════════════════════════════════════════════════════════════════════
##
## `icerik.py` "binek 0/24" diyordu ve o sıfır GERÇEKTİ: depoda binek diye bir
## kavram hiç yoktu. Ama 24 yeni mekanik yazmak da yanlış olurdu — bu depoda
## öğrenilen kural: **24 kod dalı test edilemez, 24 JSON satırı sayılabilir.**
##
## Binekler mevcut güç sistemini süreye ve kimliğe bağlıyor: altı kapalı etki
## (miknatis · kalkan · x2 · roket · hiz · ziplama), 24 kayıt. Dördü zaten
## `_apply_powerup` tarafından tanınıyor.
##
## Görünür ayrım iki eksende: 6 ton (60° aralık, eşik 14,4°) × 4 biçim.
## 24 tonu tek çembere dağıtmak 15,0° verirdi — eşiğin hemen üstünde, yuvarlama
## payı olmadan. Biçim ikinci algı ekseni olarak o riski kaldırıyor.
var _binekler: Array = []
var _binek: Dictionary = {}       # etkin binek
var _binek_kalan := 0.0
var _binek_node: Node3D


## ── ENGEL KATALOĞU ─────────────────────────────────────────────────────────
## 227 engel türü `data/content/engeller.json` içinde; üreticisi
## `tools/content/dash_engeller.py`. Tür = TEPKİ GRAMERİ (hangi hamle, hangi
## hareket, kaç şerit, hangi pencere, zincirli mi, ne boyda) — görünüş değil.
## Görünüş `aile` alanında ve o alan kimlikten değil DAVRANIŞTAN türetiliyor,
## böylece katalog yeniden üretilince eşleme eskimiyor (bu depoda PROP_ALIAS,
## NPC_ALIAS ve PROP_MODEL tam bu yüzden üç kez kırılmıştı).
var _engel_tur := {}            # id -> tür sözlüğü
var _engel_bolge := []          # bölge sırası -> [tür id]
var _engel_sira := {}           # (bölge, kaçış) -> sıradaki indeks (dönüşümlü)


func _engel_yukle() -> void:
	var f := FileAccess.open("res://data/content/engeller.json", FileAccess.READ)
	if f == null:
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if not (v is Dictionary):
		return
	var d: Dictionary = v
	var bsay: int = (d.get("bolgeler", []) as Array).size()
	_engel_bolge.clear()
	for i in range(bsay):
		_engel_bolge.append([])
	for t in d.get("engeller", []):
		var td: Dictionary = t
		_engel_tur[String(td["id"])] = td
		for bi in td.get("bolgeler", []):
			var b := int(bi)
			if b >= 0 and b < _engel_bolge.size():
				(_engel_bolge[b] as Array).append(String(td["id"]))


## Bölgenin aktif kümesinden, İSTENEN HAMLEYİ isteyen bir tür seç.
##
## DÖNÜŞÜMLÜ, rastgele değil. Rastgele seçim doğum günü paradoksuyla bazı
## türleri pratikte hiç göstermez; bu depoda "6 dalga tipi hiç çıkmıyordu"
## hatası tam olarak buydu. Dönüşümlü seçim, bölgede yeterince koşan bir
## oyuncunun o bölgenin HER türünü görmesini garanti eder.
func _engel_sec(dodge: String, bolge: int, zorluk_tavani: int,
		zincir_izin := true) -> String:
	if _engel_bolge.is_empty():
		return ""
	var b: int = clampi(bolge, 0, _engel_bolge.size() - 1)
	var aday: Array = []
	for tid in (_engel_bolge[b] as Array):
		var t: Dictionary = _engel_tur[tid]
		if String(t["kacis"]) != dodge:
			continue
		if int(t["zorluk"]) > zorluk_tavani:
			continue
		if not zincir_izin and String(t.get("zincir", "tek")) == "cift":
			continue
		aday.append(tid)
	if aday.is_empty():
		# Zorluk tavanı bu bölgede o hamleyi kapatmışsa tavanı yok say:
		# hamleyi hiç istemeyen bir bölge, oyunu tek tuşa indirger.
		for tid in (_engel_bolge[b] as Array):
			var t2: Dictionary = _engel_tur[tid]
			if String(t2["kacis"]) != dodge:
				continue
			if not zincir_izin and String(t2.get("zincir", "tek")) == "cift":
				continue
			aday.append(tid)
	if aday.is_empty():
		return ""
	var anahtar := "%d|%s" % [b, dodge]
	var i: int = int(_engel_sira.get(anahtar, 0)) % aday.size()
	_engel_sira[anahtar] = i + 1
	return String(aday[i])


func _binek_yukle() -> void:
	var f := FileAccess.open("res://data/content/binekler.json", FileAccess.READ)
	if f == null:
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Dictionary:
		_binekler = (v as Dictionary).get("binekler", [])


## Sahip olunan bineği kuşan. Kayıt yoksa hiçbir şey olmaz — sistem
## eksikse oyun eski hâlinde çalışmaya devam eder.
func binek_kusan(id: String) -> bool:
	for b in _binekler:
		if String((b as Dictionary).get("id", "")) == id:
			_binek = b
			SaveBus.set_value("dash_binek", id)
			return true
	return false


## Koşu başında bineği etkinleştirir. Süre bitince kendiliğinden iner.
func _binek_baslat() -> void:
	var id := String(SaveBus.get_value("dash_binek", ""))
	if id == "" or not binek_kusan(id):
		return
	_binek_kalan = float(_binek.get("sure", 5.0))
	_binek_gorsel_kur()
	# ── VERİ DOSYASINDAN GELEN METİN DE ÇEVİRİ HATTINDAN GEÇMELİ ───────────
	# Bu satır binek adını ve etkisini HAM basıyordu. 24 binek adı ve 6 etki
	# adı `data/content/binekler.json` içinde Türkçe duruyor; İngilizce cihazda
	# oyuncu bir binek kuşanınca ekranda "Şimşek Kaykay — MIKNATIS!" yazıyordu.
	# `i18n.py` ve `anahtar.py` bunu göremez: ikisi de KODDAKİ `tr("...")`
	# çağrılarına bakar, veri dosyasındaki dizelere değil.
	get_tree().call_group("hud", "hint", "%s — %s!"
		% [tr(String(_binek.get("ad", ""))), tr(String(_binek.get("etki_ad", "")))])
	# Etkiyi uygula: dördü mevcut güç yolundan geçer, ikisi doğrudan.
	var etki := String(_binek.get("etki", ""))
	match etki:
		"miknatis": _pu_magnet = maxf(_pu_magnet, _binek_kalan)
		"x2":       _pu_x2 = maxf(_pu_x2, _binek_kalan)
		"kalkan":   _grant_shield()
		"roket":    _apply_powerup("rocket")
		"hiz":
			if player:
				player.binek_hiz = 1.35
		"ziplama":
			if player:
				player.binek_ziplama = 1.28


## Binek görseli: karakterin altında renkli bir tahta. Prosedürel —
## 24 model indirmek yerine biçim + ton ile ayrışıyor.
func _binek_gorsel_kur() -> void:
	if _binek_node and is_instance_valid(_binek_node):
		_binek_node.queue_free()
	if player == null:
		return
	_binek_node = Node3D.new()
	player.add_child(_binek_node)
	_binek_node.position = Vector3(0.0, -0.62, 0.0)
	var mi := MeshInstance3D.new()
	var bicim := String(_binek.get("bicim", "kaykay"))
	var bm := BoxMesh.new()
	bm.size = {
		"kaykay": Vector3(0.62, 0.08, 1.30),
		"ucan":   Vector3(0.72, 0.06, 1.15),
		"paten":  Vector3(0.40, 0.10, 0.85),
		"teker":  Vector3(0.34, 0.34, 0.34),
	}.get(bicim, Vector3(0.62, 0.08, 1.30))
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(String(_binek.get("ton_hex", "#57E3FF")))
	m.roughness = 0.35
	if bicim == "ucan":
		# Uçan tahta ışıldar — biçim farkını uzaktan da okunur kılar.
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = 1.6
	mi.set_surface_override_material(0, m)
	_binek_node.add_child(mi)


func _binek_tick(delta: float) -> void:
	if _binek_kalan <= 0.0:
		return
	_binek_kalan -= delta
	# HIZ ve ZIPLAMA doğrudan uygulanır; diğer dördü güç sayaçlarından işler.
	if _binek_node and is_instance_valid(_binek_node):
		_binek_node.rotation.z = sin(Time.get_ticks_msec() * 0.006) * 0.06
	if _binek_kalan <= 0.0:
		_binek_kalan = 0.0
		# ÇARPANLAR GERİ ALINIR — yoksa binek bitse de etkisi koşu boyunca
		# sürer ve süre alanı anlamsızlaşır. Sessiz kalıcılık, sessiz
		# kaybolmadan daha kötüdür: oyuncu neyin ne zaman bittiğini bilemez.
		if player:
			player.binek_hiz = 1.0
			player.binek_ziplama = 1.0
		if _binek_node and is_instance_valid(_binek_node):
			_binek_node.queue_free()
		get_tree().call_group("hud", "hint", "BİNEK BİTTİ")


const ELLE_ROSTER := [
	{ "id": "character-a", "name": "Bibo", "price": 0, "perk": "DENGELİ" },
	{ "id": "character-b", "name": "Koko", "price": 100, "perk": "HER 10. ÇÖREK +1" },
	{ "id": "character-c", "name": "Pixel", "price": 300, "perk": "MIKNATIS +3sn" },
	{ "id": "character-d", "name": "Mango", "price": 700, "perk": "KALKANLA BAŞLAR" },
	{ "id": "character-e", "name": "Dizzy", "price": 1200, "perk": "FEVER %15 HIZLI" },
	{ "id": "character-f", "name": "Turbo", "price": 2500, "perk": "DAHA HIZLI KOŞAR" },
]

## ── KADRO ARTIK VERİDE ─────────────────────────────────────────────────────
## Altı karakter kodda sabitti ve pasifleri motorun beş ayrı yerine gömülüydü.
## 24 karakter `data/content/karakterler.json` içinde; pasif bir `(tur, deger)`
## çifti olduğu için motor karakter kimliğini hiç bilmiyor.
## Dosya yoksa eski altı karakter devreye girer — mağaza boş kalmaz.
var ROSTER: Array = []

# ── STİLİZE YÜZEY: UNUTULAMAZ KAPI ──────────────────────────────────────
#
# bibo-bash'te `STYLIZE.apply_tree` TEK KEZ çağrılıyordu ve yalnız o an var
# olan düğümleri çeviriyordu; sonradan doğan oyuncu/boss/tehlike düz kalmıştı
# (bkz. `docs/oynatma/bibo-bash-2026-10-15.md` §1c). Orada çözüm her doğumu
# elle bir kapıdan geçirmekti.
#
# BURADA O YETMEZ: bibo-dash SONSUZ KOŞU. Pist koşu boyunca üretiliyor —
# segment (`_spawn_segment`), engel, çörek, güç, çörek yağmuru, binek ve
# karakter değişiminde yeniden kurulan rig. Sekiz ayrı doğum yerini elle
# geçirmek, dokuzuncusu eklendiğinde sessizce bozulur.
#
# Bu yüzden kapı AĞACIN KENDİSİNE bağlanıyor: `SceneTree.node_added` her
# düğümü bildirir, biz `MeshInstance3D` olanları alırız. Yeni bir doğum yolu
# eklendiğinde kimsenin bir şey hatırlaması gerekmez.
#
# ERTELEME ŞART: `add_child(seg)` düğümü BOŞKEN ekliyor, içeriği sonra
# dolduruluyor. Hemen çevirmeye kalksak henüz var olmayan yüzeyleri
# çeviremezdik. Kuyruk kare sonunda boşaltılır; o anda düğüm tamdır.
var _stil_ayar := "kosu_altin_saat"
var _stil_kuyruk: Array = []
var _stil_sayac := 0


## Ağaca eklenen her düğüm buradan geçer. Ucuz olmalı: yalnız tür denetimi.
func _stil_dugum_geldi(n: Node) -> void:
	if not (n is MeshInstance3D):
		return
	if _stil_kuyruk.is_empty():
		_stil_kuyrugu_bosalt.call_deferred()
	_stil_kuyruk.append(n)


## `no_stylize` ATA ZİNCİRİNDE de aranır. `apply_tree` yalnız verilen düğüme
## bakar; tek bir mesh için çağrıldığında `_backdrop` gibi bir ATANIN
## muafiyetini göremezdi ve kartpostal katmanı sessizce çevrilirdi.
func _stil_muaf_mi(n: Node) -> bool:
	var a: Node = n
	while a != null:
		if a.is_in_group("no_stylize"):
			return true
		a = a.get_parent()
	return false


func _stil_kuyrugu_bosalt() -> void:
	var liste: Array = _stil_kuyruk
	_stil_kuyruk = []
	var yigin := 0
	for d in liste:
		if not is_instance_valid(d):
			continue
		if _stil_muaf_mi(d):
			continue
		yigin += STYLIZE.apply_tree(d, _stil_ayar)
	if yigin > 0:
		_stil_sayac += yigin
		# GÜRÜLTÜSÜZ SİNYAL: tek tek engel/çörek doğumları (birkaç yüzey)
		# bastırılır, segment gibi toplu doğumlar görünür. Kapının
		# çalıştığı buradan anlaşılır; sessizse kapı ölmüş demektir.
		if yigin >= 20:
			print("[BiboDash] stilize +%d yüzey (toplam %d)" % [yigin, _stil_sayac])


func _ready() -> void:
	# KAPI EN BAŞTA BAĞLANIR: bu satırdan önce doğan hiçbir mesh yakalanmaz.
	get_tree().node_added.connect(_stil_dugum_geldi)
	# ── SİMGE YEDEĞİ ────────────────────────────────────────────────────
	# Android 15+ renkli emoji yazı tipini Godot çizemiyor; simgeler
	# ekranda SESSİZCE kayboluyor. Pakete konan tek-renk simge yüzü her
	# yazı tipine yedek olarak bağlanır. (bkz. simge_yedegi.gd)
	SIMGE_YEDEGI.kur()
	# ── PALET BAĞLANIR ──────────────────────────────────────────────────
	# `UiKit` renkleri bir palet kaynağına bakar; atanmazsa dosyadaki eski
	# sabitler (240° mor ikincil düğme) kullanılır ve o mor bu oyunun ton
	# ailesiyle hiç kesişmiyor — "tek karede üç ton ailesi" bulgusunun
	# üçüncü ailesi buydu. Bağlanınca düğme oyunun kendi rampasından gelir.
	# Kontrast bağlamadan ÖNCE ölçüldü (bkz. BUTUNLUK_OLCUMU §30): roller
	# birer kademe kaydırıldıktan sonra yazı/gövde 6,39–9,65:1, WCAG AA üstü.
	UiKit.palet = load("res://assets/palet.tres")
	UiKit.tipografi = load("res://assets/tipografi.tres")
	Hareket.etkin = load("res://assets/hareket.tres")
	# ── KATALOGLAR EN BAŞTA YÜKLENİR ───────────────────────────────────────
	# Bu üç çağrı eskiden `_ready`'nin SONUNDAYDI ve süit altında yedi test
	# birden "Modulo by zero" ile düştü. Sebep: `_ready` daha bitmeden
	# `_spawn_segment()` çalışıyor, o da desen havuzundan seçim yapıyor —
	# ama `PATTERNS` henüz BOŞ olduğu için `randi() % 0`.
	#
	# Testler tek tek koşarken geçiyordu, çünkü onlar sahneyi kurup birkaç
	# kare bekliyordu; hata yalnız ilk segmentin doğduğu anda görünüyor.
	# "Tek başına geçiyor, süitte düşüyor" bu deponun bilinen imzası:
	# başlatma sırası.
	#
	# Veri, onu tüketen ilk koddan ÖNCE hazır olmalı. Sıra bir tercih değil,
	# bir bağımlılıktır.
	_binek_yukle()
	_engel_yukle()
	_desen_yukle()
	_guc_yukle()
	_karakter_yukle()
	_zaman = TIME_FX_DASH.new()
	add_child(_zaman)
	_ads = AD_BUS.new()
	add_child(_ads)
	add_to_group("world")
	_rng.seed = 20260702
	_setup_input()
	# KADRAJ DERECELENDİRMESİ — ölçüm oynanış karesinde gölge bandını 0.055
	# gösterdi. (Önceki 0.546 ölçümü OYUN SONU PANELİNDEN geliyordu; modal
	# pencere kadranın %40'ını kaplayınca ölçüm oynanışı değil arayüzü
	# okuyor. Ölçüm karesi seçimi teşhis kadar önemli.)
	var _fg := FRAME_GRADE.kur(self, "sicak")
	# ÖLÇÜMLE KISILDI: soğutulmuş zemin + varsayılan vinyet birlikte gölge bandını
	# 0.055'ten 0.557'ye fırlattı (hedef ~0.22). Zemin zaten koyulaştığı için
	# vinyetin işi azaldı; ikisi üst üste binince kadran kapanıyor.
	_fg.guc = 0.30
	_fg.baslangic = 0.56
	_fg.uygula()
	SaveBus.configure("bibo_dash", {"best": 0, "mission_level": 1, "mission_active": [],
		"total_donuts": 0, "owned": ["character-a"], "equipped": "character-a",
		"muted": false, "quick_restart": false})
	# ses: GameShell music_vol/sfx_vol seviyeleri uygular (eski 'muted' emekli)
	_build_environment()
	_build_backdrop()
	player = PlayerRunner.new()
	player.position = Vector3(0.0, 0.0, -4.0)
	add_child(player)
	player.set_process(false) # frozen until the menu starts the run
	_build_motes()
	_build_weather()
	_build_vignette()
	_build_camera()
	_next_seg_z = SEG_LEN
	for i in SEGS_AHEAD + 2:
		_spawn_segment()
	_setup_audio()
	# Menüler sesi `call_group("audio", "play", ...)` ile istiyor; üyelik olmadan
	# o çağrılar sessizce düşerdi (bkz. `play()` notu).
	add_to_group("audio")
	best = int(SaveBus.get_value("best", 0))
	# SERİ YÜKLENİR, İŞLENMEZ. İşleme `begin_run()` içinde: bkz. `seri` alanı.
	seri = load("res://addons/umuty_engine/scripts/seri.gd").sozlukten(
		SaveBus.get_value("seri", {}))
	# MEYDAN OKUMA: hafta değiştiyse ilerleme sıfırlanır (bkz. `Etkinlik.yukle`).
	etkinlik = load("res://addons/umuty_engine/scripts/etkinlik.gd").sec(
		load("res://addons/umuty_engine/scripts/etkinlik.gd").hafta_anahtari(
			Time.get_date_string_from_system()))
	etkinlik.yukle(SaveBus.get_value("etkinlik", {}), etkinlik.anahtar)
	tracker = MissionTracker.new()
	add_child(tracker)
	_hud = HudDash.new()
	add_child(_hud)
	_hud.visible = false
	player.hp_changed.connect(_hud.set_hp)
	player.hp_changed.emit(player.hp(), player.max_hp)
	player.downed.connect(_on_downed)
	_menus = MenusDash.new()
	add_child(_menus)
	_shell = GameShell.attach(self, {
		"title": "BIBO DASH",
		"subtitle": "DSH_SUB",
		# Koşu oyunu: menü de hareket söylemeli (bkz. game_shell `_build_menu_sahne`).
		"menu_layout": "sahne",
		# Marka kılavuzu (docs/BRAND_GUIDE.md) bu oyunun rengini
		# `Dash Lime #B8FF65` diye adlandırıyor; kod zamanla altına
		# kaymıştı ve dört bibo oyununun ÜÇÜ aynı altın tonundaydı —
		# yani ilk bakışta ayırt edilemiyorlardı. 2026-11-08: kılavuza
		# dönüldü. Kontrast `tools/qa/palet.py` ile yeniden ölçüldü.
		"accent": Color("#B8FF65"),
		"font": "res://assets/fonts/bangers/Bangers-Regular.ttf",
		"on_play": func() -> void:
			_menus.start_run(),
		"on_restart": func() -> void:
			SaveBus.set_value("quick_restart", true)
			get_tree().reload_current_scene(),
		"extra_buttons": [
			{ "label": "DSH_DAILY", "cb": func() -> void:
				SaveBus.set_value("daily_next", true)
				_shell.hide_menu()
				_menus.start_run() },
			{ "label": "DSH_CHARS", "cb": func() -> void:
				# Kabuğu gizle: yoksa mağaza menünün ARKASINDA açılır
				# (kabuk CanvasLayer 25'te, mağaza sahne içinde).
				_shell.hide_menu()
				_menus.open_shop() },
			{ "label": "DSH_GIFT", "cb": func() -> void:
				_menus.claim_gift() },
		],
		"stats": func() -> String:
			# HAM DİZE DEĞİL ANAHTAR. Bu satır menünün altında duruyor ve
			# İngilizce arayüzde bile "REKOR" yazıyordu — emülatörde oynarken
			# görüldü. Çeviri sondası yakalayamaz: "REKOR" Türkçeye ÖZGÜ harf
			# içermiyor (ğ ı İ ş), yani harf tabanlı sızıntı denetiminin kör
			# noktasında. Diğer menü düğmeleri zaten CSV anahtarı kullanıyordu;
			# yalnız bu satır atlanmış.
			return tr("DSH_STATS") % [int(SaveBus.get_value("best", 0)),
				int(SaveBus.get_value("total_donuts", 0))],
		"menu_music": "res://assets/audio/music/dash_menu.ogg",
		"credits_extra": tr("SHELL_CR_MUSIC_OWN"),
	})
	if not _menus.magaza_kapandi.is_connected(_shell.show_menu):
		_menus.magaza_kapandi.connect(_shell.show_menu)
	if bool(SaveBus.get_value("quick_restart", false)):
		SaveBus.set_value("quick_restart", false)
		# ── MENÜ GİZLENMELİ — EKSİKTİ ─────────────────────────────────────
		#
		# ÖLÇÜLDÜ (2026-10-15, emülatörde oynanarak): "TEKRAR KOŞ"tan sonra
		# koşu başlıyor ama ANA MENÜ ekranda kalıyordu. Oyuncu "BIBO DASH"
		# başlığının ve menü düğmelerinin ARKASINDA koşuyor; başlık görev
		# panelinin üstüne biniyor. Geçici değil — 6 saniye sonra da duruyor.
		#
		# `hide_menu()` ÜÇ İŞ birden yapıyor (game_shell.gd:363): menüyü
		# gizler, DURAKLAT DÜĞMESİNİ GÖSTERİR ve menü müziğini durdurup
		# oyun müziğine geçer. Yani tek eksik satır üç belirti üretiyordu:
		# yığılmış arayüz · duraklatılamayan oyun · menü müziğiyle koşu.
		#
		# Doğru desen zaten 15 satır yukarıda yazılı (günlük koşu yolu):
		# `_shell.hide_menu()` sonra `_menus.start_run()`. Hızlı tekrar
		# yolu o desenden ayrışmış.
		_shell.hide_menu()
		_menus.start_run()
	else:
		_shell.show_menu()
	print("[BiboDash] runner ready — segs=%d obstacles=%d coins=%d" % [_segments.size(), _obstacles.size(), _coins.size()])
	# ── EFEKT GÖLGELENDİRİCİLERİNİ MENÜDE DERLET ──────────────────────────
	# Flaş/halka/parçacık malzemeleri ilk kullanımda derleniyor ve her
	# derleme kareyi ~75-130 ms donduruyor. Burada yapılınca oyuncu
	# oynarken görmüyor. (Künye: `FxLibrary.isit`.)
	# EN SONDA: sahne tam kurulmadan çağrılırsa geçici nesneler sahne
	# geçişlerine karışıyor — bibo-market'te ölçüldü ve test düştü.
	FX.isit(self, Vector3(0.0, -2.0, -6.0))

func begin_run() -> void:
	# ── GÜNLÜK SERİ: KOŞU BAŞINDA İŞLENİR ──────────────────────────────────
	# Aynı gün ikinci koşu hiçbir şey değiştirmez (`degisti=false`), yani
	# kayıt her koşuda yeniden yazılmaz. Ödül eşiği geçildiyse HUD'a bildirilir.
	if seri != null:
		var sr: Dictionary = seri.isle(Time.get_date_string_from_system())
		if sr["degisti"]:
			SaveBus.set_value("seri", seri.sozluk())
			if sr["dondurma_kullanildi"]:
				get_tree().call_group("hud", "hint",
					tr("DSH_SERI_DONDU") % int(sr["seri"]))
			elif sr["dondurma_kazanildi"]:
				get_tree().call_group("hud", "hint", tr("DSH_SERI_DONDURMA"))
			elif int(sr["odul"]) > 0:
				get_tree().call_group("hud", "hint",
					tr("DSH_SERI_ODUL") % int(sr["odul"]))
	# BİNEK KOŞU BAŞINDA ETKİNLEŞİR — kuşanılmışsa.
	_binek_baslat()
	state = "run"
	# Dükkânda seçilen skin BU koşuda geçerli olsun (eskiden ancak ölüp sahne
	# yeniden yüklendiğinde uygulanıyordu — oyuncuya "bozuk" geliyordu).
	if player:
		player.apply_skin()
	daily_mode = bool(SaveBus.get_value("daily_next", false))
	SaveBus.set_value("daily_next", false)
	if daily_mode:
		# tarih-seed: o gün herkes aynı koşuyu koşar (yerel rekabet)
		_rng.seed = int(Time.get_date_string_from_system().replace("-", ""))
		get_tree().call_group("hud", "hint", "GÜNLÜK KOŞU — bugünün pisti herkese aynı!")
	else:
		# ── ÖLÇÜM TOHUMU: `DASH_SEED` varsa pist SABİT kurulur ─────────────
		# ÖLÇÜLEN SORUN: pist prosedürel ve tohumsuz. Aynı kodla üç çizim
		# çağrısı ölçümü 578 · 595 · 549 verdi — 46 çağrılık yayılım. Yani
		# bibo-dash'te 50 çağrıdan küçük hiçbir fark OKUNAMIYORDU; bir
		# iyileştirmenin işe yarayıp yaramadığı ölçülemez durumdaydı.
		# Kararsız ölçüm, ölçümsüzlükten kötüdür: insanı yanlış sonuca
		# güvenle götürür. Normal oyunda değişken yoktur, tek satır çalışmaz.
		var _td := (OS.get_environment("DASH_SEED") if OS.is_debug_build() else "")
		if _td != "":
			_rng.seed = int(_td)
		else:
			_rng.randomize()
	var envd := (OS.get_environment("DASH_DIST") if OS.is_debug_build() else "")
	if envd != "":
		player.distance = float(envd)   # yakalama kancası: biyom kanıtı için ileri sar
	_pu_magnet = 0.0
	_pu_x2 = 0.0
	_bonus = 0.0
	_shield = false
	# `_perk` KALDIRILDI (2026-11-08): :392 künyesi pasiflerin
	# `if _perk == "character-c"` dallarından veri tablosuna taşındığını
	# anlatıyor; göç bitmiş, değişken atanıp hiç okunmadan kalmıştı.
	_karakter_kur()
	# ── PASİFLER KİMLİKTEN DEĞİL TÜRDEN OKUNUYOR ──────────────────────────
	# Eskiden burada `if _perk == "character-d"` yazıyordu ve 24 karakterle
	# bu satırlar 24 dallı bir zincire dönerdi. Artık motor "kalkanla mı
	# başlıyorum" diye soruyor, "hangi karakterim" diye değil.
	var _kalkan_adet := int(_pasif("baslangic_kalkan", 0.0))
	if _kalkan_adet > 0:
		_grant_shield()
	var _hiz_c := _pasif("hiz", 1.0) * _pasif("baslangic_hiz", 1.0)
	if not is_equal_approx(_hiz_c, 1.0):
		player.speed = 7.6 * _hiz_c
		player.speed_cap = 16.2 * _pasif("hiz", 1.0)
	# ZIPLA ve KAY SÜRESİ: oyuncu tarafında tek çarpan noktasından geçiyor.
	player.zipla_carpan = _pasif("zipla", 1.0)
	player.kay_carpan = _pasif("kay_sure", 1.0)
	var _can_ek := int(_pasif("can", 0.0))
	if _can_ek > 0 and player.has_method("can_ekle"):
		player.can_ekle(_can_ek)
	player.set_process(true)
	_hud.visible = true
	_tut["lane"] = bool(SaveBus.get_value("tut_lane", false))
	_tut["jump"] = bool(SaveBus.get_value("tut_jump", false))
	_tut["slide"] = bool(SaveBus.get_value("tut_slide", false))
	if not _tut["lane"]:
		_tut["lane"] = true
		SaveBus.set_value("tut_lane", true)
		get_tree().call_group("hud", "hint", "SAĞA/SOLA KAYDIR → ŞERİT DEĞİŞTİR")

## First-run coaching: teach the right move as its obstacle approaches.
func _tutorial_scan() -> void:
	if _tut["jump"] and _tut["slide"]:
		return
	var pz := player.position.z
	for o in _obstacles:
		if o["passed"] or o["hit"]:
			continue
		var ahead: float = pz - float(o["z"])
		if ahead > 0.0 and ahead < 14.0 and o["lane"] == player.lane:
			if _dodge_of(o) == "jump" and not _tut["jump"]:
				_tut["jump"] = true
				SaveBus.set_value("tut_jump", true)
				get_tree().call_group("hud", "hint", "YUKARI KAYDIR → ZIPLA!")
			elif _dodge_of(o) == "slide" and not _tut["slide"]:
				_tut["slide"] = true
				SaveBus.set_value("tut_slide", true)
				get_tree().call_group("hud", "hint", "AŞAĞI KAYDIR → KAY!")
			return

func _on_downed() -> void:
	state = "results"
	# ── REKLAM: KAYIPTA ─────────────────────────────────────────────────────
	# `AdBus` kendi sıklık sınırını uygular: ilk 3 kayıp muaf, sonra her 3
	# kayıpta bir, ve iki reklam arasında en az 90 saniye. Yani bu satır her
	# ölümde çağrılır ama reklam nadiren çıkar — "bıktırmadan" dediğimiz şeyin
	# teknik karşılığı bu üç kuralın birlikte çalışmasıdır.
	if _ads:
		_ads.kayip_oldu(self)
	var new_record := score() > best and best > 0
	on_game_over()
	# ── MEYDAN OKUMA İLERLEMESİ ───────────────────────────────────────────
	# `kosu` her koşuda bir artar, `skor` EN İYİ tek koşuyu tutar (bkz. `ekle`).
	# Ödül `total_donuts`a eklenir: çörek zaten kalıcı para birimi.
	var odul := 0
	if etkinlik != null:
		etkinlik.ekle("kosu", 1)
		var sr: Dictionary = etkinlik.ekle("skor", score())
		odul = etkinlik.odul_al()
		SaveBus.set_value("etkinlik", etkinlik.sozluk())
		if odul > 0:
			get_tree().call_group("hud", "hint",
				tr("DSH_ETKINLIK_ODUL") % odul)
		elif sr["yeni_tamam"]:
			get_tree().call_group("hud", "hint", tr("DSH_ETKINLIK_TAMAM"))
	var total := int(SaveBus.get_value("total_donuts", 0)) + coins + odul
	SaveBus.set_value("total_donuts", total)
	_menus.show_results(score(), coins, best, total, new_record)
	if daily_mode:
		var day := Time.get_date_string_from_system()
		var lst: Array = SaveBus.get_value("daily_top_" + day, [])
		lst.append(score())
		lst.sort()
		lst.reverse()
		if lst.size() > 5:
			lst.resize(5)
		SaveBus.set_value("daily_top_" + day, lst)
		_menus.show_daily(lst, score())

var _fps_t := 0.0

func _physics_process(delta: float) -> void:
	# device-FPS heartbeat — readable via `adb logcat -s godot` on mobile
	_fps_t += delta
	if _fps_t >= 2.0:
		_fps_t = 0.0
		print("[fps] %.0f" % Performance.get_monitor(Performance.TIME_FPS))

func _setup_input() -> void:
	# ATILIM ve ZİYAFET: aynı ölçeri harcayan iki ayrı eylem. Ayrı tuş olması
	# şart — tek tuşla "sıradaki gücü kullan" demek, seçimi ortadan kaldırırdı.
	for a in [["bd_left", KEY_A], ["bd_right", KEY_D], ["bd_jump", KEY_SPACE],
			["bd_slide", KEY_S], ["bd_dash", KEY_Q], ["bd_feast", KEY_E]]:
		if not InputMap.has_action(a[0]):
			InputMap.add_action(a[0])
			var ev := InputEventKey.new()
			ev.physical_keycode = a[1]
			InputMap.action_add_event(a[0], ev)

func _build_environment() -> void:
	# DASH IDENTITY: golden hour... that DEEPENS. The run drifts sunset -> dusk -> night
	# (see _tick_biome) so long runs feel like a journey, not a loop.
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-14.0, -38.0, 0.0)
	sun.light_energy = 1.1
	sun.light_color = Color("#FFAA5E")
	sun.shadow_enabled = true
	# mobile: short shadow range = far fewer casters per frame
	sun.directional_shadow_max_distance = 32.0 if DeviceProfile.is_mobile() else 45.0
	add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var proc := ProceduralSkyMaterial.new()
	proc.sky_top_color = Color("#5B3FA8")
	proc.sky_horizon_color = Color("#FF9E6B")
	proc.ground_horizon_color = Color("#E8A87C")
	proc.ground_bottom_color = Color("#3A2E58")
	sky.sky_material = proc
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#9B84B8")
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.2
	env.fog_enabled = true
	env.fog_light_color = Color("#F2A878")
	# SİS 0.01'DEN 0.0038'E: ölçülen kare tek düze turuncu bulamaçtı (parlaklık std
	# 0.031 — yani sahnede hiç form yok). Sebep sis yoğunluğuydu: 0.01'de 40 m'lik
	# koşu şeridinin tamamı sis rengine boyanıyor, malzeme renkleri kayboluyordu.
	# Sis derinlik satar; sahneyi boyaması istenmez.
	env.fog_density = 0.0038
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.22
	# Sanat yönü belirteci: pozlama/kontrast/doygunluk/sis-gök disiplinini uygular
	# ve nötr dolgu ışığını sınırlar. Gerekçeler art_director.gd başında.
	ArtDirector.grade(env, 0.58)
	ArtDirector.key(sun, 1.35)
	if DeviceProfile.is_mobile():
		ArtDirector.key_mobile(sun)
	else:
		sun.directional_shadow_max_distance = 45.0
	ArtDirector.fill_light(self)
	we.environment = env
	add_child(we)
	_sun = sun
	_env = env
	_sky = proc

## GOLDEN-HOUR POSTCARD: sun disc, skyline silhouettes, sunset clouds, a hot-air
## balloon — the rig follows the runner's z in _process: a horizon that never
## arrives. Everything unshaded + shadowless = mobile-cheap.
func _build_backdrop() -> void:
	_backdrop = Node3D.new()
	# ── STİLİZE DIŞI: UZAK KARTPOSTAL KATMANI ──────────────────────────────
	#
	# İki sebep, ikisi de ölçülmüş:
	#
	# 1) GECE PENCERELERİ. `_skyline_mats` (1126) malzeme NESNESİNİ saklıyor
	#    ve `_biyom_uygula` (1617) gece parlaklığını o nesneye yazıyor.
	#    Stilize mesh'in yüzey malzemesini DEĞİŞTİRİR; saklı nesne öksüz
	#    kalır ve yazma hiçbir şeye gitmez. Üstelik pencereler gündüz
	#    `emission_energy_multiplier = 0.0` olduğu için stilize'nin yayım
	#    muafiyeti (`> 0.05`) onları KORUMAZ — tam da çevrilirler.
	#
	# 2) SANAT YÖNÜ. Bu katman uzaktaki silueti çiziyor; toon basamağı ve
	#    kenar ışığı orada okunmaz, buna karşılık gün batımı gradyanını
	#    bozar. Kartpostalın yumuşaklığı kasıtlı.
	_backdrop.add_to_group("no_stylize")
	add_child(_backdrop)
	# blazing sun disc low on the horizon (a sphere always reads as a circle)
	var sunq := MeshInstance3D.new()
	var qm := SphereMesh.new()
	qm.radius = 9.0
	qm.height = 18.0
	qm.radial_segments = 24
	qm.rings = 12
	sunq.mesh = qm
	sunq.position = Vector3(6.0, 6.5, -85.0)
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color("#FFD9A0")
	smat.emission_enabled = true
	smat.emission = Color("#FFB45E")
	smat.emission_energy_multiplier = 2.6
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sunq.set_surface_override_material(0, smat)
	sunq.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_backdrop.add_child(sunq)
	# two skyline silhouette bands melting into the haze
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for layer in [
		{"z": -75.0, "col": Color("#4A3970"), "h": 11.0},
		{"z": -58.0, "col": Color("#3A2E58"), "h": 7.5},
	]:
		var lx := -46.0
		while lx < 46.0:
			var bw := rng.randf_range(5.0, 10.0)
			var bh := rng.randf_range(2.5, float(layer["h"]))
			var bld := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(bw, bh, 2.0)
			bld.mesh = bm
			bld.position = Vector3(lx + bw * 0.5, bh * 0.5 - 0.5, float(layer["z"]))
			var bmat := StandardMaterial3D.new()
			# shaded (emission needs it) — darken so ambient can't wash the silhouette
			bmat.albedo_color = (layer["col"] as Color).darkened(0.5)
			# windows: invisible by day (emission 0), the city lights up at night.
			bmat.uv1_scale = Vector3(bw / 4.0, bh / 5.0, 1.0)
			bmat.emission_enabled = true
			bmat.emission_texture = ProcTex.windows()
			bmat.emission = Color.WHITE
			bmat.emission_energy_multiplier = 0.0
			_skyline_mats.append(bmat)
			bld.set_surface_override_material(0, bmat)
			bld.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_backdrop.add_child(bld)
			lx += bw + rng.randf_range(0.6, 2.4)
	# sunset clouds, slow drift
	for i in 6:
		var cl := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 1.0
		cm.height = 2.0
		cm.radial_segments = 10
		cm.rings = 5
		cl.mesh = cm
		cl.scale = Vector3(rng.randf_range(4.0, 8.0), rng.randf_range(0.9, 1.4), 2.0)
		cl.position = Vector3(rng.randf_range(-40.0, 40.0), rng.randf_range(12.0, 20.0), rng.randf_range(-55.0, -80.0))
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color(1.0, 0.82, 0.66, 0.95)
		cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cl.set_surface_override_material(0, cmat)
		cl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_backdrop.add_child(cl)
		_bd_clouds.append({"node": cl, "spd": rng.randf_range(0.2, 0.7)})
	# distant hot-air balloon, gentle bob
	_balloon = MeshInstance3D.new()
	var blm := SphereMesh.new()
	blm.radius = 2.2
	blm.height = 4.8
	blm.radial_segments = 12
	blm.rings = 6
	_balloon.mesh = blm
	_balloon.position = Vector3(-16.0, 13.0, -70.0)
	var blmat := StandardMaterial3D.new()
	blmat.albedo_color = Color("#FF6B57")
	blmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_balloon.set_surface_override_material(0, blmat)
	_balloon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_backdrop.add_child(_balloon)
	var bask := MeshInstance3D.new()
	var bkm := BoxMesh.new()
	bkm.size = Vector3(0.9, 0.7, 0.9)
	bask.mesh = bkm
	bask.position = Vector3(0.0, -3.2, 0.0)
	var bkmat := StandardMaterial3D.new()
	bkmat.albedo_color = Color("#7A5230")
	bkmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bask.set_surface_override_material(0, bkmat)
	bask.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_balloon.add_child(bask)

## Golden dust motes drifting in the light — the air itself reads warm.
func _build_motes() -> void:
	var pt := CPUParticles3D.new()
	pt.amount = 14
	pt.lifetime = 3.2
	pt.local_coords = false
	pt.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	pt.emission_box_extents = Vector3(5.0, 2.6, 9.0)
	pt.position = Vector3(0.0, 2.2, -8.0)
	pt.gravity = Vector3(0.0, 0.14, 0.0)
	var qm2 := QuadMesh.new()
	qm2.size = Vector2(0.07, 0.07)
	var mmat := StandardMaterial3D.new()
	mmat.albedo_color = Color(1.0, 0.85, 0.6, 0.8)
	mmat.emission_enabled = true
	mmat.emission = Color("#FFD9A0")
	mmat.emission_energy_multiplier = 1.4
	mmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm2.material = mmat
	pt.mesh = qm2
	player.add_child(pt)

## Hava efektleri: yağmur çizgileri (biyom 3) + festival konfetisi (biyom 5).
## Oyuncuya bağlı, kapalı başlar — _tick_biome geçişte açar.
func _build_weather() -> void:
	_rain = CPUParticles3D.new()
	_rain.amount = 90
	_rain.lifetime = 0.55
	_rain.local_coords = false
	_rain.emitting = false
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.emission_box_extents = Vector3(6.0, 0.2, 10.0)
	_rain.position = Vector3(0.0, 7.0, -6.0)
	_rain.gravity = Vector3(0.0, -30.0, 0.0)
	var rq := QuadMesh.new()
	rq.size = Vector2(0.03, 0.5)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.62, 0.72, 0.85, 0.55)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	rq.material = rmat
	_rain.mesh = rq
	player.add_child(_rain)
	_confetti = CPUParticles3D.new()
	_confetti.amount = 46
	_confetti.lifetime = 3.4
	_confetti.local_coords = false
	_confetti.emitting = false
	_confetti.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_confetti.emission_box_extents = Vector3(6.0, 0.4, 9.0)
	_confetti.position = Vector3(0.0, 6.0, -7.0)
	_confetti.gravity = Vector3(0.0, -1.4, 0.0)
	_confetti.angular_velocity_min = -180.0
	_confetti.angular_velocity_max = 180.0
	var grad := Gradient.new()
	grad.set_color(0, Color("#FF6BC8"))
	grad.set_color(1, Color("#57E3FF"))
	grad.add_point(0.5, Color("#FFD166"))
	var cq := QuadMesh.new()
	cq.size = Vector2(0.14, 0.1)
	var cmat := StandardMaterial3D.new()
	cmat.vertex_color_use_as_albedo = true
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	cq.material = cmat
	_confetti.mesh = cq
	_confetti.color_ramp = grad
	player.add_child(_confetti)

## Subtle vignette under the HUD — frames the shot, costs ~nothing.
func _build_vignette() -> void:
	var vig_layer := CanvasLayer.new()
	vig_layer.layer = 0
	add_child(vig_layer)
	# FEVER: the signature moment must be FELT on screen — a golden edge glow that
	# breathes with the run (amount driven from _tick_fever, 0 when idle)
	_fever_glow = ColorRect.new()
	_fever_glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fever_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fsh := Shader.new()
	fsh.code = """
shader_type canvas_item;
uniform float amount = 0.0;
void fragment() {
	float d = distance(UV, vec2(0.5, 0.5));
	float edge = smoothstep(0.30, 0.74, d);
	COLOR = vec4(1.0, 0.70, 0.22, edge * amount);
}
"""
	var fmat := ShaderMaterial.new()
	fmat.shader = fsh
	_fever_glow.material = fmat
	vig_layer.add_child(_fever_glow)
	var vig := ColorRect.new()
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vsh := Shader.new()
	vsh.code = """
shader_type canvas_item;
void fragment() {
	float d = distance(UV, vec2(0.5, 0.47));
	COLOR = vec4(0.08, 0.04, 0.10, smoothstep(0.52, 0.95, d) * 0.32);
}
"""
	var vmat := ShaderMaterial.new()
	vmat.shader = vsh
	vig.material = vmat
	vig_layer.add_child(vig)

func _build_camera() -> void:
	_cam = Camera3D.new()
	_cam.fov = 72.0
	add_child(_cam)
	add_to_group("camera_rig") # receives add_trauma via main

func add_trauma(t: float) -> void:
	# SARSINTI AYARI: hareket duyarlılığı olan oyuncular için kapatılabilir.
	# Varsayılan AÇIK; anahtar yoksa da açık sayılır (eski kayıtlar bozulmasın).
	if not bool(SaveBus.get_value("sarsinti_on", true)):
		return
	_cam_trauma = minf(_cam_trauma + t, 1.0)

func _process(delta: float) -> void:
	_binek_tick(delta)
	if player == null:
		return
	# KAMERA TAKİBİ (dikey kadraj).
	#
	# 5.4/7.2 → 4.6/5.95: kamera oyuncudan 8.5 m uzaktaydı ve karakter ekran
	# yüksekliğinin yalnız %12.4'ünü kaplıyordu. Rakip koşu oyunlarında bu
	# oran %18–22'dir; kahraman küçükse oyuncunun gözü yola takılır.
	#
	# MESAFENİN ALT SINIRI ŞERİTLERDİR, keyfi değil: görünür yarı-genişlik
	# mesafe · tan(fov/2) · en-boy = mesafe · 0.7265 · 0.5625 = mesafe · 0.4087.
	# Dış şeritler ±2.2'de ve figürün yarı genişliği ~0.45 → en az 2.65 gerekir,
	# yani mesafe ≥ 6.6 m. 7.0 m seçildi: yarı-genişlik 2.86, rahat pay var.
	# Aynı sebeple FOV DÜŞÜRÜLMEDİ — FOV daraltmak yatay görüşü de kısar ve
	# şeritleri kadrajdan atar; büyütmenin ikinci kolu figür ölçeğidir
	# (bkz. player_runner.gd).
	var goal := Vector3(player.position.x * 0.55, 4.6, player.position.z + 5.95)
	_cam.position = _cam.position.lerp(goal, clampf(delta * 8.0, 0.0, 1.0)) if _cam.position != Vector3.ZERO else goal
	# İLERİ BAKIŞ 8.5 → 7.4: kamera yaklaşınca aynı bakış noktası karakteri
	# kadrajın dibine itiyordu — altta 300 piksellik boş asfalt kalıyordu.
	#
	# MENÜDE BAKIŞ KISALIR: menü bandı ekranın alt %54'ünü kaplıyor ve 7.4 m
	# ileri bakış karakteri tam o bandın içine oturtuyordu — ekranda yalnız
	# gövdesi görünüyor, bacakları düğmelerin arkasında kalıyordu. Menüde
	# bakış 2.2 m'ye çekilince karakter kadrajın ortasına yükseliyor ve
	# tepeden tırnağa görünüyor. Koşuda değer değişmiyor.
	var bakis := -2.2 if state == "menu" else -7.4
	_cam.look_at(player.position + Vector3(0.0, 0.9, bakis), Vector3.UP)
	if _cam_trauma > 0.001:
		var s := _cam_trauma * _cam_trauma
		_cam.h_offset = randf_range(-0.4, 0.4) * s
		_cam.v_offset = randf_range(-0.4, 0.4) * s
		_cam_trauma = maxf(_cam_trauma - delta * 1.8, 0.0)
	else:
		_cam.h_offset = 0.0
		_cam.v_offset = 0.0

	# golden-hour backdrop tracks the runner — the horizon never arrives
	if _backdrop:
		_backdrop.position.z = player.position.z
		_balloon_t += delta
		_balloon.position.y = 13.0 + sin(_balloon_t * 0.4) * 0.8
		for c in _bd_clouds:
			var n: Node3D = c["node"]
			n.position.x += float(c["spd"]) * delta
			if n.position.x > 48.0:
				n.position.x = -48.0

	if state != "run":
		return # menu/results: world stands still behind the veil

	# recycle corridor
	while _next_seg_z - absf(player.position.z) < SEG_LEN * SEGS_AHEAD:
		_spawn_segment()
	_cleanup_behind()
	_check_collisions()
	_spin_coins(delta)
	_tick_obstacles(delta)
	_tick_powerups(delta)
	# ── AYAK SESİ ─────────────────────────────────────────────────────────
	# Koşu oyununda en sık duyulan ses ayak sesidir ve yoktu. Hız arttıkça
	# adım aralığı kısalır — hız hissini KULAKTAN da vermek gerekiyor.
	_adim_t -= delta * (player.speed / 9.0)
	if _adim_t <= 0.0 and player.position.y < 0.15:
		_adim_t = 0.30
		_play(8 if _adim_sag else 9, randf_range(0.94, 1.06))
		_adim_sag = not _adim_sag
	_tick_fever(delta)
	_tick_atilim(delta)
	_tick_biome()
	_tutorial_scan()
	_dist_evt_t += delta
	if _dist_evt_t >= 1.0 and tracker:
		_dist_evt_t = 0.0
		tracker.on_event("distance", int(player.distance))

func _cleanup_behind() -> void:
	var back := player.position.z + SEG_LEN * 1.5
	while _segments.size() > 0 and _segments[0]["z"] > back:
		(_segments.pop_front()["node"] as Node).queue_free()
	while _obstacles.size() > 0 and _obstacles[0]["z"] > back:
		(_obstacles.pop_front()["node"] as Node).queue_free()
	while _coins.size() > 0 and _coins[0]["z"] > back:
		(_coins.pop_front()["node"] as Node).queue_free()
	while _pickups.size() > 0 and _pickups[0]["z"] > back:
		(_pickups.pop_front()["node"] as Node).queue_free()

## Eski-format kayıtlar için dodge türetimi (hurdle=kay, gerisi=zıpla).
func _dodge_of(o: Dictionary) -> String:
	return String(o.get("dodge", "slide" if String(o.get("kind", "")) == "hurdle" else "jump"))

func _check_collisions() -> void:
	var pz := player.position.z
	for o in _obstacles:
		if not o["hit"] and absf(o["z"] - pz) < 0.8 and o["lane"] == player.lane:
			var dodged: bool = player.airborne() if _dodge_of(o) == "jump" else player.sliding()
			if player.flying():
				dodged = true   # roket: sokağın üstünden uçarsın
			elif _pu_hayalet > 0.0:
				dodged = true   # hayalet: engel sana dokunmuyor
			elif _atilim_t > 0.0:
				# ATILIM sırasında dokunulmazsın; engel `_tick_atilim` içinde
				# zaten parçalanıyor. Burada da geçilmiş sayılmalı, yoksa aynı
				# karede hem parçalanır hem canını götürür.
				dodged = true
			elif String(o.get("anim", "")) == "bounce" and (o["node"] as Node3D).position.y > 1.0:
				dodged = true   # top tepede: altından koş
			if not dodged:
				o["hit"] = true
				if _shield:
					_shield = false
					if _shield_node:
						_shield_node.visible = false
					player.shield_block()
					_pop_text3d(player.global_position + Vector3(0.0, 1.9, 0.0), tr("KALKAN!"), Color("#57E3FF"), 56)
					_play(5, 0.8)
				else:
					player.take_hit()
					_vox_play("hit")
					_play(6 if _dodge_of(o) == "jump" else 1, randf_range(0.95, 1.05))
					Vfx.burst(self, o["node"].global_position + Vector3.UP * 0.5, Color("#FFC857"), "dust")
					_coin_chain = 0
					buzz = maxf(buzz - 30.0, 0.0)
		# skill rewards the moment an obstacle is passed
		if not o["passed"] and o["z"] > pz + 0.9:
			o["passed"] = true
			if not o["hit"]:
				if o["lane"] == player.lane:
					_add_buzz(20.0) # jumped over / slid under — pure skill
					Vfx.burst(self, player.global_position + Vector3.UP * 1.4, Color("#FFD166"), "star")
					if tracker:
						tracker.on_event("jump_clear" if _dodge_of(o) == "jump" else "slide_clear")
				elif absi(o["lane"] - player.lane) == 1:
					# SIYIRMA ÖDÜLÜ pasifle büyür: "sıyırarak oyna" diyen bir
					# karakterin vaadi tam burada karşılanır.
					_add_buzz(11.0 * _pasif("siyirma_odul", 1.0)) # near-miss
					_pop_text3d(player.global_position + Vector3(0.0, 1.9, 0.0), tr("SIYIR!"), Color("#57E3FF"), 56)
					# SIYIRMA = HIZ: geriye uzayan çizgiler. Yıldız patlaması
					# burada yanlış okur; sıyırma bir ödül değil, bir AN.
					FX.oynat(self, player.global_position + Vector3(0.0, 0.9, 0.4),
							 "hiz", Color("#57E3FF"), Vector3(0, 0, 1), 1.0)
					if tracker:
						tracker.on_event("near_miss")
	for c in _coins:
		if c["got"]:
			continue
		var cy: float = (c["node"] as Node3D).position.y
		if absf(c["z"] - pz) < 0.9 and c["lane"] == player.lane \
				and absf(cy - (player.position.y + 1.0)) < 1.2: # arc coins need the jump
			_cerez_topla(c)


## ═══════════════════════════════════════════════════════════════════════════
## TOPLAMA — KENDİ FONKSİYONUNA ÇIKARILDI (2026-08-20)
## ═══════════════════════════════════════════════════════════════════════════
##
## Bu kod `_check_collisions()` içine gömülüydü ve `tools/qa/his.py` onu
## bulamıyordu: rapor "çörek · ? · fonksiyon bulunamadı — ÖLÇÜLEMEDİ" diyordu.
##
## Ölçülemeyen olay, gerilemelerin saklandığı yerdir. Araç "temiz" der ama o
## olay hakkında hiçbir şey bilmez; geri bildirim kanalları tek tek sessizce
## düşse fark edilmez. Üstelik toplama bu oyunun EN SIK tekrarlanan ödülü.
##
## Blok olduğu gibi taşındı — davranış değişmedi, yalnız ölçülebilir oldu.
func _cerez_topla(c: Dictionary) -> void:
	c["got"] = true
	c["node"].visible = false
	var deger: int = int(c.get("deger", 1))
	coins += deger
	# ÇÖREK İKRAMİYESİ: pasif "her kaçıncı çörekte" değerini taşıyor.
	# 0 = pasif yok (bölme hatası olmasın diye ayrıca korunuyor).
	var _her: int = int(_pasif("corek_ikramiye", 0.0))
	if _her > 0 and coins % _her == 0:
		coins += 1
	# NADİR ÖDÜL ÖLÇERİ DE DOLDURUR: değerli toplanabilir için risk almak
	# yalnız para değil, YETENEK de kazandırır. İkisi birleşince "şu
	# şeride geçeyim mi" sorusu gerçek bir bahis olur.
	_add_buzz(float(c.get("buzz", 1.5)))
	if deger > 1:
		_pop_text3d((c["node"] as Node3D).global_position + Vector3(0.0, 0.7, 0.0),
			"+%d" % deger, Color("#FFD166") if deger < 8 else Color("#FF6B57"), 54)
	if _pu_x2 > 0.0:
		_bonus += 10.0 * float(deger)
	_coin_chain += 1
	if tracker:
		tracker.on_event("donuts")
	# two alternating layers + rising pitch: the chain never repeat-fatigues
	_play(0 if _coin_chain % 2 == 0 else 7, clampf(0.9 + float(_coin_chain) * 0.06, 0.9, 2.0))
	Vfx.burst(self, c["node"].global_position, Color("#FFC857"), "star")
	GameShell.haptic(8)   # dördüncü kanal: en sık ödül dokunuşla da onaylanır
	if _coin_chain >= 3:
		_pop_text3d((c["node"] as Node3D).global_position + Vector3(0.0, 0.6, 0.0),
			"×%d" % _coin_chain, Color("#FFD166"), 52)

## ÖDÜL KATMANLARI.
##
## ESKİ DURUM: koşudaki tek ödül çörekti. Tek tip ödül, toplama kararını yok
## eder — her toplanabilir aynı değerdeyse "hangisi için risk alayım" sorusu
## sorulmaz ve şerit seçimi düz bir refleks hâline gelir. Kullanıcının "başka
## ödül yok" şikâyeti buydu.
##
## YENİ DURUM: üç katman, farklı değer ve farklı ölçer katkısı.
##   ÇÖREK   — sık, +1, ölçere az katkı. Zemin.
##   TATLI   — orta sıklık, +3, ölçere iyi katkı. Görsel olarak da ayrışır.
##   ALTIN   — nadir, +8, ölçeri belirgin doldurur. Riskli şeritte durur.
## Değerin GÖRÜNÜRDEN okunması şart: oyuncu uzaktan hangi ödül için şerit
## değiştireceğine karar verebilmeli, bu yüzden her katmanın modeli farklı.
const COIN_TIERS := [
	{"ad": "corek", "model": "res://assets/models/props/donut.glb",
	 "size": Vector3(0.8, 0.8, 0.8), "deger": 1, "buzz": 1.5, "sans": 0.76},
	{"ad": "tatli", "model": "res://assets/models/pickups/cupcake.glb",
	 "size": Vector3(0.85, 0.9, 0.85), "deger": 3, "buzz": 5.0, "sans": 0.18},
	{"ad": "altin", "model": "res://assets/models/pickups/cake-birthday.glb",
	 "size": Vector3(1.0, 1.0, 1.0), "deger": 8, "buzz": 13.0, "sans": 0.06},
]

func _coin_tier() -> Dictionary:
	var r: float = _rng.randf()
	var acc := 0.0
	for t in COIN_TIERS:
		acc += float(t["sans"])
		if r <= acc and ResourceLoader.exists(String(t["model"])):
			return t
	return COIN_TIERS[0]


func _spin_coins(delta: float) -> void:
	for c in _coins:
		if not c["got"]:
			(c["node"] as Node3D).rotation.y += delta * 3.5

## BIOME JOURNEY: the sunset deepens with distance — golden (0m) melts into violet
## dusk (~450m) and then a lamp-lit night (~900m+). Same street, a changing world.
const BIOME_LINES := ["", "ALACAKARANLIK ÇÖKÜYOR...", "GECE IŞIKLARI YANDI ✨",
	"YAĞMUR BAŞLADI! ☔", "ŞAFAK SÖKÜYOR 🌅", "FESTİVAL ZAMANI! 🎉",
	"TÜNELE GİRİYORSUN 🕳", "OTOYOLA ÇIKTIN 🛣"]

## BÖLGE PALETLERİ.
##
## SİS YOĞUNLUĞU TOPTAN KISILMAZ. Sahnenin tek turuncu bulamaca dönmesinin
## sebebi sisti ve hepsini %55 kısmıştım; ama DÖRDÜNCÜ BÖLGENİN KİMLİĞİ SİSTİR
## (gri gökyüzü, düşük güneş, yüksek sis). `biome_daily_check` testi bunu
## yakaladı: `fog_density > 0.017` beklerken 0.0099 buldu. Görsel bir düzeltme,
## tasarlanmış bir özelliği silmemeli.
## ORTAM IŞIĞI DOYGUNLUĞU KISILDI.
##
## Bölge paletlerinde `amb` mor/pembe tonlardaydı (gün batımı gök yansıması
## olarak konmuş). Ama ortam ışığı sahnedeki HER YÜZEYE eşit vurur; asfalt
## nötr gri albedoya sahip olduğu hâlde ekranda MOR-BORDO çıkıyordu ve
## "yol gibi durmuyor" şikâyetinin sebebi buydu.
## Gökyüzü ve sis sıcak/renkli kalıyor — yalnız ortam ışığının doygunluğu
## %45'e indi, yani renk kimliği duruyor ama zemini boyamıyor.
const _BIOMES := [
	{ "sun": Color("#FFAA5E"), "sun_e": 1.1, "top": Color("#5B3FA8"), "hor": Color("#FF9E6B"),
		"ghor": Color("#E8A87C"), "gbot": Color("#3A2E58"), "fog": Color("#F2A878"), "amb": Color("#ABA1B8"),
		"amb_e": 0.42, "glow": 0.5, "fogd": 0.0045, "win": 0.0 },
	{ "sun": Color("#F57EA0"), "sun_e": 0.85, "top": Color("#35286E"), "hor": Color("#E86BA8"),
		"ghor": Color("#A86E90"), "gbot": Color("#241E48"), "fog": Color("#C08BA8"), "amb": Color("#8C839E"),
		"amb_e": 0.38, "glow": 0.6, "fogd": 0.0054, "win": 0.3 },
	{ "sun": Color("#6B8BDB"), "sun_e": 0.55, "top": Color("#0E1630"), "hor": Color("#3A4A78"),
		"ghor": Color("#2A3050"), "gbot": Color("#0A0E22"), "fog": Color("#404F78"), "amb": Color("#64687A"),
		"amb_e": 0.34, "glow": 0.85, "fogd": 0.0072, "win": 0.9 },
	{ "sun": Color("#8A98B0"), "sun_e": 0.5, "top": Color("#3A4456"), "hor": Color("#6A7888"),
		"ghor": Color("#55606E"), "gbot": Color("#232A34"), "fog": Color("#6A7888"), "amb": Color("#6A7178"),
		"amb_e": 0.5, "glow": 0.4, "fogd": 0.0200, "win": 0.7 },
	{ "sun": Color("#FFB8C8"), "sun_e": 0.75, "top": Color("#4A5588"), "hor": Color("#FF9EB8"),
		"ghor": Color("#E8A8B8"), "gbot": Color("#35305E"), "fog": Color("#E8A8B8"), "amb": Color("#A19AA8"),
		"amb_e": 0.45, "glow": 0.55, "fogd": 0.0036, "win": 0.15 },
	{ "sun": Color("#FF8AD8"), "sun_e": 0.8, "top": Color("#38156E"), "hor": Color("#FF6BC8"),
		"ghor": Color("#B858C8"), "gbot": Color("#1E0E3E"), "fog": Color("#C86BD8"), "amb": Color("#A38EB8"),
		"amb_e": 0.5, "glow": 1.0, "fogd": 0.0054, "win": 1.0 },
	# ── 7. TÜNEL ─────────────────────────────────────────────────────────────
	# Engel kataloğu (`data/content/engeller.json`) SEKİZ bölge tanımlıyor ve
	# tür atamasını onlara dağıtıyor. Burada altı bölge vardı, `_biome_at()`
	# de 5'e kırpıyordu: 7. ve 8. bölgenin bütün engel türleri OYUNDA HİÇ
	# DOĞMAYACAKTI. Bu depoda 98 hikâye bölümü, 70 arena ve 6 dalga tipi tam
	# olarak böyle kaybolmuştu — sayaç yeşil, içerik erişilmez.
	#
	# Tünel: gökyüzü kapanır, sis kalınlaşır, ışık tepeden gelir. Karanlık
	# bir koridor, `nabiz` ve `daralan` hareketlerinin okunduğu yer.
	{ "sun": Color("#FFD9A0"), "sun_e": 0.35, "top": Color("#141018"), "hor": Color("#3A2E28"),
		"ghor": Color("#2A2220"), "gbot": Color("#0C0A0E"), "fog": Color("#2E2620"), "amb": Color("#7A6E60"),
		"amb_e": 0.30, "glow": 0.75, "fogd": 0.0130, "win": 0.55 },
	# ── 8. OTOYOL ────────────────────────────────────────────────────────────
	# Tünelden çıkış: geniş, açık, hızlı. Yanal hareketlerin (`weave`,
	# `drift_fast`) bölgesi — görüş açık olmalı ki yanal hareket okunabilsin.
	{ "sun": Color("#A8D8FF"), "sun_e": 0.95, "top": Color("#16234A"), "hor": Color("#5E86C8"),
		"ghor": Color("#3E4E70"), "gbot": Color("#101830"), "fog": Color("#54709E"), "amb": Color("#8894A8"),
		"amb_e": 0.44, "glow": 0.70, "fogd": 0.0030, "win": 0.85 },
]

func _biome_at(d: float) -> int:
	return clampi(int(d / 450.0), 0, _BIOMES.size() - 1)

func _tick_biome() -> void:
	if player == null or _env == null:
		return
	var d := player.distance
	var bi := _biome_at(d)
	if bi != _biome_idx:
		_biome_idx = bi
		_amb_set(["amb_city", "amb_city", "amb_crickets", "amb_rain", "amb_dawn", "amb_festival"][bi])
		if BIOME_LINES[bi] != "":
			get_tree().call_group("hud", "hint", BIOME_LINES[bi])
		if _rain:
			_rain.emitting = bi == 3
		if _confetti:
			_confetti.emitting = bi == 5
	var a: Dictionary = _BIOMES[bi]
	var b: Dictionary = _BIOMES[mini(bi + 1, _BIOMES.size() - 1)]
	var t := clampf(d / 450.0 - float(bi), 0.0, 1.0)
	t = smoothstep(0.0, 1.0, t)
	_sun.light_color = (a["sun"] as Color).lerp(b["sun"], t)
	_sun.light_energy = lerpf(a["sun_e"], b["sun_e"], t)
	_sky.sky_top_color = (a["top"] as Color).lerp(b["top"], t)
	_sky.sky_horizon_color = (a["hor"] as Color).lerp(b["hor"], t)
	_sky.ground_horizon_color = (a["ghor"] as Color).lerp(b["ghor"], t)
	_sky.ground_bottom_color = (a["gbot"] as Color).lerp(b["gbot"], t)
	_env.fog_light_color = (a["fog"] as Color).lerp(b["fog"], t)
	_env.ambient_light_color = (a["amb"] as Color).lerp(b["amb"], t)
	_env.ambient_light_energy = lerpf(a["amb_e"], b["amb_e"], t)
	_env.glow_intensity = lerpf(a["glow"], b["glow"], t)   # lamps pop as night falls
	_env.fog_density = lerpf(a["fogd"], b["fogd"], t)
	# şehir pencereleri biyoma göre: gece/festival parlak, şafakta söner
	var win_e := lerpf(a["win"], b["win"], t)
	for m in _skyline_mats:
		# TÜR DENETİMİ: malzeme bir gün çevrilirse (bkz. `_build_backdrop`
		# muafiyeti) çıplak dönüşüm `null`a yazıp çalışma zamanı hatası
		# üretirdi. Sessiz geçmek de doğru değil — bir kez uyarılır.
		var sm := m as StandardMaterial3D
		if sm == null:
			push_warning("[BiboDash] gökyüzü penceresi malzemesi StandardMaterial3D değil — gece ışığı yazılamadı")
			continue
		sm.emission_energy_multiplier = win_e * 0.9

## ---- BUZZ / FEVER: the Dash signature ----

func _add_buzz(v: float) -> void:
	if fever_t > 0.0:
		return
	# COŞKU HIZI: pasif çarpanı. Kimlik kontrolü yerine tür okuması.
	v *= _pasif("fever_hiz", 1.0)
	buzz += v
	if buzz >= 100.0:
		# TAŞMA BİRİKİR: dolu ölçeri HARCAMAYIP beklemek, bir sonraki kullanımı
		# güçlendirir. Böylece "ne zaman" sorusu gerçek bir karar olur —
		# hemen harcamak güvenli, biriktirmek riskli ama daha kârlı.
		var fazla: float = buzz - 100.0
		buzz = 100.0
		_kat_dolum += fazla
		while _kat_dolum >= 100.0 and _kat < KAT_TAVAN:
			_kat_dolum -= 100.0
			_kat += 1
			get_tree().call_group("hud", "hint",
				tr("KAT %d! Güç birikiyor — harcamadan bekle") % (_kat + 1))

## Ölçer dolu mu — HUD ve girdi bunu sorar.
func hazir_mi() -> bool:
	return buzz >= 100.0 and fever_t <= 0.0 and _atilim_t <= 0.0


## Ölçeri harca. `tur`: "atilim" ya da "ziyafet".
##
## GÜÇ KATLA ÖLÇEKLENİR: biriktiren oyuncu daha uzun süre alır. Sabit süre
## verilseydi beklemenin bir karşılığı olmaz ve "hemen harca" tek doğru cevap
## hâline gelirdi — yani karar yine ortadan kalkardı.
func harca(tur: String) -> bool:
	if not hazir_mi():
		return false
	var carpan: float = 1.0 + float(_kat) * 0.5
	buzz = 0.0
	_kat = 0
	_kat_dolum = 0.0
	# Nöbetçi zaten DOĞRUYDU (`haptic_on`); değişen yalnız ms'nin kaynağı:
	# elle yazılmış 34 → ölçeğin `haptik_sert` kademesi (35 ms). Üç satırlık
	# koşul tek çağrıya indi, çünkü mobil kontrolü de geçidin içinde.
	Hareket.dokun("sert")
	if tur == "atilim":
		_atilim_t = 4.0 * carpan
		_parcalanan = 0
		player.fever = true
		get_tree().call_group("hud", "hint", tr("ATILIM! Engelleri parçala"))
		_play(5, 1.45)
		# ATILIM bir "başardın" anı: radyal patlama + genişleyen halka.
		# Genel "ödül" efekti bunu taşımıyordu; ödül yukarı süzülür, kritik patlar.
		FX.oynat(self, player.global_position + Vector3.UP, "kritik",
				 Color("#FF6B57"), Vector3.UP, 1.3)
	else:
		_pu_magnet = 7.0 * carpan
		_pu_x2 = 7.0 * carpan
		get_tree().call_group("hud", "hint", tr("ZİYAFET! Çekim + çift skor — ama korumasız"))
		_play(5, 1.1)
		FX.oynat(self, player.global_position + Vector3.UP, "odul",
				 Color("#FFD166"), Vector3.UP, 1.4)
	if tracker:
		tracker.on_event("fever")
	return true


## ATILIM: önündeki engelleri parçalar ve oyuncu dokunulmazdır.
func _tick_atilim(delta: float) -> void:
	if _atilim_t <= 0.0:
		return
	_atilim_t -= delta
	var pz := player.position.z
	for o in _obstacles:
		if o["hit"] or absf(float(o["z"]) - pz) > 2.2:
			continue
		if o["lane"] != player.lane:
			continue
		o["hit"] = true
		_parcalanan += 1
		var n := o["node"] as Node3D
		Vfx.burst(self, n.global_position + Vector3.UP * 0.6, Color("#FF6B57"), "dust")
		_pop_text3d(n.global_position + Vector3(0.0, 1.6, 0.0), "+25", Color("#FFD166"), 48)
		_bonus += 25.0
		n.visible = false
	_trail_t -= delta
	if _trail_t <= 0.0:
		_trail_t = 0.10
		Vfx.burst(self, player.global_position + Vector3(0.0, 0.4, 0.6),
				  Color("#FF6B57"), "spark")
	if _atilim_t <= 0.0:
		player.fever = false
		if _parcalanan > 0:
			get_tree().call_group("hud", "hint",
				tr("%d engel parçalandı") % _parcalanan)


func _start_fever() -> void:
	# `harca()` ile AYNI olay sınıfı (koşunun yükselme anı), artık aynı
	# kademeyi okuyor. Önceden ikisi de 34'ü ayrı ayrı yazıyordu; aynı sayının
	# iki yerde elle tekrarı, ileride birinin kaymasının tek sebebidir.
	Hareket.dokun("sert")
	fever_t = 6.0
	player.fever = true
	_vox_play("cheer")
	if _music and ResourceLoader.exists("res://assets/audio/music/dash_fever.ogg"):
		_music.stream = load("res://assets/audio/music/dash_fever.ogg")
		_music.play()
	_play(5, 1.2)
	if tracker:
		tracker.on_event("fever")
	if _music:
		_music.pitch_scale = 1.15
	get_tree().call_group("hud", "flash_fever")
	Vfx.burst(self, player.global_position + Vector3.UP, Color("#FF6B57"), "star")

func _tick_fever(delta: float) -> void:
	if fever_t <= 0.0:
		if _fever_glow:
			_fever_glow.material.set_shader_parameter("amount", 0.0)
		return
	fever_t -= delta
	if _fever_glow:
		var pulse := 0.26 + 0.10 * sin(fever_t * 9.0)   # tavan 0.36: HUD fever'da da okunur
		_fever_glow.material.set_shader_parameter("amount", pulse * minf(fever_t, 1.0))
	_trail_t -= delta
	if _trail_t <= 0.0:
		_trail_t = 0.12
		Vfx.burst(self, player.global_position + Vector3(0.0, 0.4, 0.6), Color("#FFD166"), "spark")
	_magnet_pull(delta)
	if fever_t <= 0.0:
		player.fever = false
		buzz = 0.0
		if _music:
			_music.pitch_scale = 1.0
			if ResourceLoader.exists("res://assets/audio/music/dash_theme.ogg"):
				_music.stream = load("res://assets/audio/music/dash_theme.ogg")
				_music.play()

func score() -> int:
	var mult := tracker.score_multiplier() if tracker else 1.0
	return int((player.distance + float(coins * 10) + _bonus) * mult)

## ---- POWER-UP'lar: mıknatıs / kalkan / roket / ×2 skor ----

func _magnet_pull(delta: float) -> void:
	for c in _coins:
		if not c["got"] and absf(float(c["z"]) - player.position.z) < 7.0:
			var cn := c["node"] as Node3D
			cn.position = cn.position.lerp(player.position + Vector3.UP, clampf(delta * 6.0, 0.0, 1.0))
			c["z"] = cn.position.z
			c["lane"] = player.lane

func _grant_shield() -> void:
	_shield = true
	if _shield_node == null:
		_shield_node = MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.05
		sm.height = 2.1
		sm.radial_segments = 16
		sm.rings = 8
		_shield_node.mesh = sm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.34, 0.89, 1.0, 0.22)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_shield_node.set_surface_override_material(0, mat)
		_shield_node.position = Vector3(0.0, 1.0, 0.0)
		player.add_child(_shield_node)
	_shield_node.visible = true

## Zaman kanalı — `addons/umuty_engine/scripts/time_fx.gd`.
## Ölçüm sekiz oyunun altısında bu kanalın hiç açılmadığını gösterdi.
const TIME_FX_DASH := preload("res://addons/umuty_engine/scripts/time_fx.gd")
var _zaman = null


## Gücün süresi: katalogdan gelir, karakter pasifi uzatır. Katalog yoksa
## çağıranın verdiği varsayılan kullanılır — veri eksikliğinde oyun durmaz.
func _sure(kind: String, varsayilan: float) -> float:
	var g: Dictionary = _guc_id.get(kind, {})
	return float(g.get("sure", varsayilan)) * _pasif("guc_suresi", 1.0)


func _apply_powerup(kind: String) -> void:
	# MESAJ KATALOGDAN. Sabit sözlük dört güçte çalışıyordu; beşinci güç
	# eklendiğinde sözlükte anahtar bulunmadığı için ÇÖKERDİ (Godot sözlük
	# indeksi eksik anahtarda hata verir). Katalog yoksa kimlik yazılır.
	var _g: Dictionary = _guc_id.get(kind, {})
	var _mesaj := String(_g.get("mesaj", kind.to_upper() + "!"))
	get_tree().call_group("hud", "hint", _mesaj)
	_play(5, 1.35)
	Vfx.burst(self, player.global_position + Vector3.UP, Color("#57E3FF"), "star")
	# ── ÖDÜL ANININ HİSSİ ───────────────────────────────────────────────────
	# Ölçüldü (`tools/qa/his.py`): güç almak ses+efekt+yazıyla sınırlıydı;
	# zaman, kamera ve haptik kanalları hiç bağlı değildi. Oysa bu, koşunun
	# EN İYİ anı — oyuncunun "kaptım!" dediği an. Geri bildirim bütçesi en çok
	# buraya harcanmalı, en sık tekrarlanan çörek toplamaya değil.
	#
	# Yavaşlama çok kısa (140 ms) ve hafif (0.55): koşu oyununda uzun yavaşlama
	# akışı keser, kısa olan "vurgu" olur.
	if _zaman:
		_zaman.yavas(140.0, 0.55)
	get_tree().call_group("camera_rig", "add_trauma", 0.30)
	# ── ÖLÜ ANAHTAR DÜZELTİLDİ (2026-10-31) ─────────────────────────────────
	# `titresim` hiçbir yerde YAZILMIYORDU → koşul her zaman `true`. Aynı
	# dosyanın iki satır yukarısındaki iki haptik çağrısı DOĞRU anahtarı
	# (`haptic_on`) okuyordu; yani ayar aynı dosyada iki farklı adla aranıyordu
	# ve biri yoktu. Elle yazılan 26 ms → `haptik_orta` (20 ms).
	Hareket.dokun("orta")
	match kind:
		"magnet", "miknatis":
			_pu_magnet = _sure(kind, 8.0)
		"shield", "kalkan":
			_grant_shield()
		"rocket", "roket":
			player.start_flight(5.0 * _sure(kind, 5.0))
		"x2", "cift_puan":
			_pu_x2 = _sure(kind, 10.0)
		# ── SEKİZ YENİ GÜÇ ────────────────────────────────────────────────
		# Hepsi oyunda ZATEN VAR OLAN bir mekaniğe bağlanıyor. Var olmayan
		# bir mekanik için güç uydurmak, veride duran ama oyunda hiçbir şey
		# yapmayan bir alan üretmek olurdu.
		"yavaslat":
			# `_zaman` yavaşlatma kapısı — engeller yavaşlar, tepki penceresi
			# açılır. Süre saniye değil MİLİSANİYE alıyor.
			if _zaman:
				_zaman.yavas(_sure(kind, 4.0) * 1000.0,
					float(_guc_id.get(kind, {}).get("olcek", 0.62)))
		"atilim":
			# Atılım zaten var (`_atilim_t`): engelleri parçalayarak geçersin.
			_atilim_t = _sure(kind, 3.0)
		"corek_yagmuru":
			_pu_yagmur = _sure(kind, 6.0)
		"hayalet":
			# Kalkandan farkı: kalkan BİR vuruşu yutar, hayalet SÜRE boyunca
			# dokunulmazlık verir ama çörek de toplamaz — bedeli var.
			_pu_hayalet = _sure(kind, 4.5)
		"yay":
			_pu_yay = _sure(kind, 9.0)
		"serit_kilidi":
			_pu_serit = _sure(kind, 7.0)
		"can":
			if player.has_method("can_ekle"):
				player.can_ekle(1)
		"cosku":
			# Coşku barını doldurur — ateşi hemen tetikler.
			buzz = 100.0

## Çörek yağmuru: oyuncunun önüne fazladan çörek sırası döker. Etki
## `_pu_yagmur` süresi boyunca her segmentte bir kez uygulanır.
func _yagmur_dok(z: float) -> void:
	for i in 6:
		var cz: float = z - float(i) * 2.4
		var tier: Dictionary = _coin_tier()
		var coin := _fit_model(String(tier["model"]), tier["size"] as Vector3)
		coin.position = Vector3(LANES[(i + _pu_seg) % 3], 1.0, cz)
		add_child(coin)
		_kahraman_bandi(coin)
		_coins.append({"node": coin, "lane": (i + _pu_seg) % 3, "z": cz,
			"got": false, "tier": String(tier["ad"]), "deger": int(tier["deger"]),
			"buzz": float(tier["buzz"])})


func _tick_powerups(delta: float) -> void:
	# ── YENİ GÜÇLERİN SÜRESİ VE ETKİSİ ────────────────────────────────────
	# Süre değişkeni tanımlayıp işlememek, veride duran ölü alan üretmektir.
	# Her biri burada hem eriyor hem de somut bir şey yapıyor.
	if _pu_yagmur > 0.0:
		_pu_yagmur -= delta
		_yagmur_bekle -= delta
		if _yagmur_bekle <= 0.0:
			_yagmur_bekle = 1.2
			_yagmur_dok(player.position.z - 42.0)
	if _pu_hayalet > 0.0:
		_pu_hayalet -= delta
	if _pu_yay > 0.0:
		_pu_yay -= delta
		# YAY: zıplama yüksekliği. Oyuncu tarafında tek çarpan.
		player.zipla_carpan = float(_guc_id.get("yay", {}).get("olcek", 1.35))
	elif player.zipla_carpan != 1.0:
		player.zipla_carpan = 1.0
	if _pu_serit > 0.0:
		_pu_serit -= delta
		# ŞERİT KİLİDİ: oyuncunun şeridindeki engeller "geçilmiş" sayılır.
		# Yok edilmiyorlar — görünürler ve komşu şeritte hâlâ tehlikeliler;
		# yalnız oyuncunun bulunduğu şeritten çekiliyorlar.
		for o in _obstacles:
			if not o["hit"] and int(o["lane"]) == player.lane:
				if absf(float(o["z"]) - player.position.z) < 26.0:
					o["hit"] = true
	if _pu_magnet > 0.0:
		_pu_magnet -= delta
		_magnet_pull(delta)
	if _pu_x2 > 0.0:
		_pu_x2 -= delta
		_bonus += player.speed * (1.4 if fever_t > 0.0 else 1.0) * delta \
			* _pasif("puan_carpani", 1.0)   # her metre çift
	var pz := player.position.z
	for pk in _pickups:
		if pk["got"]:
			continue
		var node := pk["node"] as Node3D
		node.rotation.y += delta * 2.2
		node.position.y = 1.0 + sin(Time.get_ticks_msec() * 0.003 + float(pk["z"])) * 0.15
		if absf(float(pk["z"]) - pz) < 0.9 and pk["lane"] == player.lane and player.position.y < 1.6:
			pk["got"] = true
			node.visible = false
			_apply_powerup(String(pk["kind"]))

## Hareketli engeller: alışveriş arabası sana doğru sürüklenir, kayan kutu şerit
## değiştirir, kuşlar/tabela salınır — hepsi tek döngüde, gövde ucuz.
func _tick_obstacles(delta: float) -> void:
	for o in _obstacles:
		var anim := String(o.get("anim", ""))
		if anim == "":
			continue
		o["t"] = float(o.get("t", 0.0)) + delta
		var node := o["node"] as Node3D
		match anim:
			"drift":   # araba: yavaşça oyuncuya doğru (z artar)
				o["z"] = float(o["z"]) + delta * 2.0
				node.position.z = float(o["z"])
				node.rotation.y = sin(float(o["t"]) * 3.0) * 0.1
			"drift_fast":   # bisikletli: hızlı yaklaşır — şerit değiştir!
				o["z"] = float(o["z"]) + delta * 4.5
				node.position.z = float(o["z"])
				node.rotation.z = sin(float(o["t"]) * 8.0) * 0.06
			"steam":   # rögar buharı: koni nefes alır
				var cone := node.get_node_or_null("Steam") as Node3D
				if cone:
					var pf := 0.8 + 0.3 * sin(float(o["t"]) * 2.6)
					cone.scale = Vector3(pf, 0.9 + 0.5 * pf, pf)
			"bounce":   # zıplayan top: alçaktayken tehlike, tepedeyken geç
				node.position.y = absf(sin(float(o["t"]) * 3.2 + float(o.get("ph", 0.0)))) * 2.1
			"flap":   # çamaşır ipi: çarşaf dalgalanır
				var sheet := node.get_node_or_null("Sheet") as Node3D
				if sheet:
					sheet.rotation.x = sin(float(o["t"]) * 3.0) * 0.35
			"weave":   # kaykaycı: şeritler arası HIZLI mekik
				var phw := sin(float(o["t"]) * 2.4 + float(o.get("ph", 0.0)))
				var flw: float = clampf(float(o.get("base_lane", 1)) + phw, 0.0, 2.0)
				o["lane"] = int(round(flw))
				node.position.x = lerpf(-2.2, 2.2, flw * 0.5)
				node.rotation.z = -phw * 0.18
			"stopgo":   # süpürge robotu: ilerle-dur-ilerle
				if fmod(float(o["t"]), 2.0) < 1.2:
					o["z"] = float(o["z"]) + delta * 2.6
					node.position.z = float(o["z"])
				node.rotation.y = sin(float(o["t"]) * 5.0) * 0.08
			"lane_slide":   # kayan kutu: şeritler arasında mekik
				var ph := sin(float(o["t"]) * 1.4 + float(o.get("ph", 0.0)))
				var fl: float = clampf(float(o.get("base_lane", 1)) + ph, 0.0, 2.0)
				o["lane"] = int(round(fl))
				node.position.x = lerpf(-2.2, 2.2, fl * 0.5)
			"swing":   # asılı tabela: sarkaç
				node.rotation.z = sin(float(o["t"]) * 2.4) * 0.5
			"bob":   # kuş sürüsü: süzülme
				node.position.y = 0.0 + sin(float(o["t"]) * 3.2) * 0.18
			"nabiz":   # YENİ — ritmik açılıp kapanan engel (rögar buharı,
				# fabrika presi). Tehlike SÜREKLİ değil, RİTİMLİ: oyuncu
				# hamlesini ritme oturtur. Ölçek görünür sinyaldir; çarpışma
				# kaydı değişmez, çünkü değişseydi oyuncu neye güveneceğini
				# bilemezdi — ritmi okumak yeter, kaydı tahmin etmek değil.
				var nb: float = 0.5 + 0.5 * sin(float(o["t"]) * 2.8
						+ float(o.get("ph", 0.0)))
				node.scale.y = lerpf(0.45, 1.15, nb)
			"daralan":   # YENİ — yaklaştıkça genişleyen engel (açılan tezgah).
				# Uzaktan dar görünür, yanına gelindiğinde geniştir: oyuncuyu
				# ERKEN karar vermeye zorlar. Geç bakan yanılır.
				var yak: float = clampf((float(o["z"]) + 34.0) / 34.0, 0.0, 1.0)
				node.scale.x = lerpf(0.55, 1.6, yak)

## ---- corridor building ----

## Yol malzemesi tek seferlik: her segment için yeniden üretmek pahalı.
static var _yol_mat_tex: Texture2D

func _yol_dokusu() -> Texture2D:
	if _yol_mat_tex == null:
		_yol_mat_tex = ProcTex.asphalt()
	return _yol_mat_tex


func _spawn_segment() -> void:
	var z := -_next_seg_z
	_next_seg_z += SEG_LEN
	var seg := Node3D.new()
	seg.position = Vector3(0.0, 0.0, z)
	add_child(seg)
	_segments.append({"node": seg, "z": z})

	# MATERIAL DENSITY: real procedural surfaces, not flat color (ProcTex, zero-asset)
	# ── DEĞER VE TON YAPISI ───────────────────────────────────────────────
	# ÖLÇÜLEN DURUM: gölge bandı 0.055 (sağlıklı ~0.22) ve sahnenin TAMAMI tek
	# turuncu aile içindeydi — gök, yol, çim, binalar ve OYUNCU aynı tonda.
	# Koşucu oyununda kahraman zeminden ayrılmazsa oyuncu engeli geç fark eder;
	# bu bir estetik kusur değil, oynanış kusurudur.
	#
	# Yol ve çim `Color.WHITE` tintiyle çiziliyordu, yani rengini tamamen sis ve
	# ortam ışığından alıyordu — ikisi de sıcak olduğu için zemin de sıcaktı.
	# Artık ikisi de SOĞUK ve OYUN bandında: sıcak oyuncu, sıcak çörekler ve
	# sıcak gökyüzü onların üstünde kendiliğinden öne çıkıyor.
	# YOL YÜZEYİ: granit kabartması KISIK. Yol kadranın büyük kısmını kaplıyor;
	# güçlü doku burada dikkati merkezden alır (bkz. bibo-bash dersi).
	# ── YOL: DETAYLI, KODLA ÜRETİLMİŞ ─────────────────────────────────────
	#
	# Hazır karo paketi denendi ve merdiven gibi bantlı çıktı (o karolar
	# tepeden bakılan şehir ızgarası için, sürekli şerit için değil).
	# Kodla üretmek hem dikişsiz hem de detay seviyesini karaktere göre
	# ayarlamamıza izin veriyor.
	# ASFALT: kabartmalı, pürüzlülüğü değişken. Düz renkli bir yüzey, üstünde
	# koşan modellenmiş karakterin yanında "kâğıt" gibi duruyordu — ölçüm de
	# gözlem de bunu söyledi.
	_asfalt(seg)
	_yol_detay(seg)
	# Kaldırım oynanan yüzeyin devamı → OYUN bandının ALT ucu; çim çevre → ZEMİN.
	_quad(seg, Vector2(2.2, SEG_LEN), Vector3(5.1, 0.005, 0.0), Color("#9AA0AC"), ProcTex.paving(), 2.2, VS.Band.OYUN, 0.35)
	_quad(seg, Vector2(2.2, SEG_LEN), Vector3(-5.1, 0.005, 0.0), Color("#9AA0AC"), ProcTex.paving(), 2.2, VS.Band.OYUN, 0.35)
	_quad(seg, Vector2(14.0, SEG_LEN), Vector3(13.0, -0.005, 0.0), Color("#6E9A72"), ProcTex.grass(), 5.0, VS.Band.ZEMIN, 0.8)
	_quad(seg, Vector2(14.0, SEG_LEN), Vector3(-13.0, -0.005, 0.0), Color("#6E9A72"), ProcTex.grass(), 5.0, VS.Band.ZEMIN, 0.8)
	# glowing street lamp each segment — the golden-hour signature
	var lamp_side := 1.0 if (_segments.size() % 2 == 0) else -1.0
	_lamp(seg, Vector3(4.6 * lamp_side, 0.0, -3.0))
	for dz in [-3.0, 3.0]: # lane dashes
		_quad(seg, Vector2(0.25, 2.0), Vector3(-1.1, 0.01, dz), Color("#F5F7FC"))
		_quad(seg, Vector2(0.25, 2.0), Vector3(1.1, 0.01, dz), Color("#F5F7FC"))

	# roadside dressing alternates: building / trees (distance-culled for mobile GPUs)
	# ── ÇEVRE ARTIK KARAKTERLE AYNI ELDEN ──────────────────────────────────
	#
	# Eskiden iki bina modeli ("building-type-a" ve "-m") ve iki ağaç dönüyordu;
	# üstelik ikisi de karakterden BAŞKA bir üsluptaydı. Ölçüm bunu gösterdi:
	# karakterin kenar yoğunluğu zeminin 6.3 katıydı — karakter "oyulmuş",
	# dünya "kâğıttan kesilmiş" görünüyordu.
	#
	# Artık bina, ağaç, çalı, kaya ve araçların hepsi Quaternius'tan; karakter
	# de oradan. Aynı sanatçının aynı oran dili, aynı detay yoğunluğu, aynı
	# renk mantığı. "Ticari görünüm"ün en büyük bileşeni tek elden çıkmaktır.
	var side := 1.0 if (_segments.size() % 2 == 0) else -1.0
	var m3: int = _segments.size() % 3
	if m3 == 0:
		var b := _q_yukle(Q_BINA[_rng.randi() % Q_BINA.size()])
		if b:
			var s := _rng.randf_range(1.5, 2.1)
			b.scale = Vector3(s, s, s)
			b.position = Vector3(10.5 * side, 0.0, _rng.randf_range(-3.0, 3.0))
			b.rotation.y = PI * 0.5 * -side + _rng.randf_range(-0.12, 0.12)
			seg.add_child(b)
			LodUtil.cull(b, 95.0)
	elif m3 == 1:
		var t := _q_yukle(Q_DOGA[_rng.randi() % Q_DOGA.size()])
		if t:
			var ts := _rng.randf_range(1.1, 1.9)
			t.scale = Vector3(ts, ts, ts)
			t.position = Vector3(7.2 * side, 0.0, _rng.randf_range(-4.0, 4.0))
			t.rotation.y = _rng.randf_range(0.0, TAU)
			seg.add_child(t)
			LodUtil.cull(t, 70.0)
	else:
		# PARK EDİLMİŞ ARAÇ: sokağı yaşayan bir yer yapar. Boş yol "pist" okur,
		# araçlı yol "şehir" okur — koşu oyununda mekân hissi buradan gelir.
		var c := _q_yukle(Q_ARAC[_rng.randi() % Q_ARAC.size()])
		if c:
			c.scale = Vector3.ONE * _rng.randf_range(0.9, 1.1)
			c.position = Vector3(6.6 * side, 0.0, _rng.randf_range(-3.5, 3.5))
			c.rotation.y = (PI * 0.5 if side > 0.0 else -PI * 0.5)
			seg.add_child(c)
			LodUtil.cull(c, 80.0)

	# ── GÜÇ RİTMİ: ~9 SEGMENTTE BİR ───────────────────────────────────────
	# `guc_sikligi` pasifi EŞİĞİ kısaltır. İlk yazımda satır şöyleydi:
	#     _pu_seg += int(_pasif("guc_sikligi", 1.0)) - 1
	# ve İKİ KAT yanlıştı: `int(1.30) - 1` sıfır ettiği için hiçbir şey
	# yapmıyordu, üstelik sayaç SIFIRLANDIKTAN SONRA duruyordu — yani
	# sıfır olmasaydı bile eşiği değil, bir sonraki turun başlangıcını
	# oynatırdı. Pasif veride vardı, testte "okunuyor" görünüyordu ve
	# oyunda HİÇBİR ŞEY yapmıyordu.
	#
	# Testin onu yakalamamasının sebebi de öğretici: test kaynakta
	# `_pasif("guc_sikligi"` dizgisini arıyordu. Bir okuma noktasının VAR
	# olduğunu kanıtlar, o okumanın bir ETKİSİ olduğunu değil.
	var esik: int = guc_esigi()
	_pu_seg += 1
	if _pu_seg >= esik and _segments.size() > 5:
		_pu_seg = 0
		# ── HAVUZ BÖLGEDEN GELİYOR ────────────────────────────────────────
		# Eskiden dört güç sabit yazılıydı; 12 güç katalogda dursa da
		# oyuncu yalnız o dördünü görürdü. Havuz artık bölgenin paletinden
		# ve NADİRLİK ağırlığıyla seçiliyor: roket ve coşku daha seyrek.
		var havuz: Array = _guc_havuzu(_biome_idx)
		var toplam := 0.0
		for gid in havuz:
			toplam += float((_guc_id.get(String(gid), {}) as Dictionary).get("nadirlik", 1.0))
		var pay := _rng.randf() * maxf(toplam, 0.001)
		var secilen := String(havuz[0])
		for gid in havuz:
			pay -= float((_guc_id.get(String(gid), {}) as Dictionary).get("nadirlik", 1.0))
			if pay <= 0.0:
				secilen = String(gid)
				break
		_spawn_pickup(secilen, _rng.randi() % 3, z - SEG_LEN * 0.5)
	# gameplay: authored patterns, difficulty ramps with distance
	if _segments.size() > 3 and _rng.randf() < 0.85:
		var cap := 0
		if player and player.distance > 700.0:
			cap = 3
		elif player and player.distance > 400.0:
			cap = 2
		elif player and player.distance > 150.0:
			cap = 1
		var bio := _biome_at(player.distance) if player else 0
		var pool: Array = []
		for pi in PATTERNS.size():
			var pat: Dictionary = PATTERNS[pi]
			if int(pat["diff"]) <= cap and (not pat.has("biome") or int(pat["biome"]) == bio):
				pool.append(pi)
		_spawn_pattern(pool[_rng.randi() % pool.size()], z)

func _spawn_pattern(pattern_idx: int, z: float) -> void:
	var p: Dictionary = PATTERNS[pattern_idx]
	# ── DESEN HAMLEYİ SÖYLER, TÜRÜ KATALOG VERİR ──────────────────────────
	# Desenler hangi şeritte hangi hamlenin isteneceğini tasarlıyor; bu
	# tasarım korunur. Ama SOMUT tür, bulunulan bölgenin aktif kümesinden
	# dönüşümlü olarak seçilir. Böylece 227 türün tamamı oyuncuya ulaşır —
	# aksi hâlde katalog dosyada durur, oyunda görünmez. (Bu depoda 98
	# hikâye bölümü, 70 arena ve 6 dalga tipi tam böyle kaybolmuştu.)
	#
	# Zincirli tür yalnız TEK ENGELLİ desenlerde çıkar: çok engelli bir
	# desene ikinci hamle eklemek desenin ritmini bozar ve tasarımcının
	# ölçtüğü zorluğu yalan yapar.
	var tekil: bool = (p["obstacles"] as Array).size() == 1
	var tavan: int = int(p.get("diff", 0))
	for o in p["obstacles"]:
		var kind := String(o["kind"])
		var da0: Array = DODGE_ANIM.get(kind, ["jump", ""])
		var sec := _engel_sec(String(da0[0]), _biome_idx, tavan, tekil)
		if sec != "":
			kind = sec
		spawn_one(kind, int(o["lane"]), z + float(o["dz"]))
	for c in p["coins"]:
		var cz: float = z + float(c["dz"])
		var tier: Dictionary = _coin_tier()
		var coin := _fit_model(String(tier["model"]), tier["size"] as Vector3)
		coin.position = Vector3(LANES[int(c["lane"])], 1.0 + float(c.get("y", 0.0)), cz)
		add_child(coin)
		_kahraman_bandi(coin)
		_coins.append({"node": coin, "lane": int(c["lane"]), "z": cz, "got": false,
			"tier": String(tier["ad"]), "deger": int(tier["deger"]),
			"buzz": float(tier["buzz"])})

## KAÇIŞ VE ANİMASYON ENGELİN KENDİSİNE BAĞLI, GÖRÜNÜŞÜNE DEĞİL.
##
## Eskiden bu bilgi `spawn_one` içindeki dev `match` bloğunun içine gömülüydü;
## görsel varyant eklemek için o bloğu ikiye ayırmak gerekti. Ayrılma aynı
## zamanda bir kuralı da kod düzeyinde garanti ediyor: bir engelin görünüşü
## değişebilir ama ondan NASIL kaçılacağı asla değişmez. Oyuncu bir silueti
## gördüğünde ne yapacağını bilmeli.
const DODGE_ANIM := {
	"crate": ["jump", ""], "hurdle": ["slide", ""], "barrier": ["jump", ""],
	"pothole": ["jump", ""], "sawhorse": ["jump", ""], "hydrant": ["jump", ""],
	"cart": ["jump", "drift"], "slider": ["jump", "lane_slide"],
	"birds": ["slide", "bob"], "sign": ["slide", "swing"], "pipe": ["slide", ""],
	"manhole": ["jump", "steam"], "stand": ["jump", ""], "ball": ["jump", "bounce"],
	"bike": ["jump", "drift_fast"], "laundry": ["slide", "flap"],
	"weaver": ["jump", "weave"], "sweeper": ["jump", "stopgo"],
}
const SKINS := preload("res://scripts/systems/obstacle_skins.gd")

## Tek engel doğur ve çarpışma kaydını döndür (desen spawner'ı + testler kullanır).
func spawn_one(kind: String, lane_i: int, zpos: float, zincir_ac := true) -> Dictionary:
	# `kind` iki şey olabilir: eski elle yazılmış aile adı ("crate") ya da
	# katalog tür kimliği ("z_sabit_1_g_2_u"). İkisi de çalışır — eski
	# desenler ve testler kırılmasın diye.
	var tur: Dictionary = _engel_tur.get(kind, {})
	var da: Array = DODGE_ANIM.get(kind, ["jump", ""])
	var dodge: String = String(da[0])
	var anim: String = String(da[1])
	var aile: String = kind
	var kaplama: int = 2 if kind == "stand" else 1
	var boy := "kisa"
	var ikinci := ""
	var pencere := "genis"
	if not tur.is_empty():
		dodge = String(tur["kacis"])
		anim = String(tur["hareket"])
		aile = String(tur["aile"])
		kaplama = int(tur["kaplama"])
		boy = String(tur["boy"])
		ikinci = String(tur.get("ikinci_kacis", ""))
		pencere = String(tur["pencere"])
	# GÖRSEL VARYANT: varsa hazır model, yoksa kod çizimi ilkel.
	var ob: Node3D = null
	var skin: Dictionary = SKINS.pick(aile, _rng)
	if not skin.is_empty():
		ob = _fit_model(String(skin["path"]), skin["size"] as Vector3)
	if ob == null:
		ob = _build_obstacle(aile)
	# ── BOY GÖRÜNÜR OLMALI ────────────────────────────────────────────────
	# `boy` oyuncudan daha büyük bir hamle istiyor; bunu SÖYLEMEDEN istemek
	# haksızlık olur. Uzun engel gözle de uzun görünür.
	if boy == "uzun":
		ob.scale.y *= 1.45 if dodge == "jump" else 1.0
		if dodge == "slide":
			# kayılacak engelde "uzun" = daha ALÇAK asılı: altından geçmek
			# tam kaymayı zorunlu kılar.
			ob.position.y -= 0.22
	if kaplama == 2:
		ob.scale.x *= 1.8
	ob.position = Vector3(LANES[lane_i], ob.position.y, zpos)
	add_child(ob)
	var entry := {"node": ob, "lane": lane_i, "z": zpos,
		"hit": false, "kind": kind, "dodge": dodge, "passed": false}
	if anim != "":
		entry["anim"] = anim
		entry["t"] = 0.0
		entry["base_lane"] = lane_i
		entry["ph"] = _rng.randf_range(0.0, TAU)
	_kahraman_bandi(entry["node"] if entry.has("node") else entry)
	_obstacles.append(entry)
	if kaplama == 2:
		# İKİ ŞERİT KAPLAR: komşu şeride görünmez ikiz kayıt.
		# Eskiden bu yalnız "stand" için elle yazılmıştı; artık kaplama
		# alanından geliyor, yani yeni çift şeritlik türler kendiliğinden
		# doğru çarpışma kaydını alıyor.
		var lane2: int = mini(lane_i + 1, 2) if lane_i < 2 else 1
		var ghost := Node3D.new()
		ghost.position = ob.position
		add_child(ghost)
		# `hayalet` İŞARETİ: bu kayıt görsel bir engel değil, çift şeritlik
		# engelin komşu şeritteki çarpışma izdüşümü. İşaretsizken "kaç engel
		# doğdu" diye soran her kod (smoke_boot bunu yapıyordu) ikizi ayrı bir
		# engel sanıyordu. Bir uygulama ayrıntısını okuyanın tahmin etmesi
		# gerekiyorsa, o ayrıntı açıkça yazılmalıdır.
		_obstacles.append({"node": ghost, "lane": lane2, "z": zpos,
			"hit": false, "kind": kind, "dodge": dodge, "passed": false,
			"hayalet": true})
	# ── ZİNCİR: İKİNCİ HAMLE ──────────────────────────────────────────────
	# Zincirin ikinci engeli TERS hamleyi ister. Aynı hamleyi iki kez istemek
	# zincir değil tekrardır. Aralık pencereye bağlı: geniş pencerede oyuncu
	# yere inip toparlanır, dar pencerede inişle birlikte ikinci hamleyi yapar.
	if zincir_ac and ikinci != "":
		var ikinci_id := _engel_sec(ikinci, _biome_idx, 1)
		if ikinci_id != "":
			var aralik := 4.2 if pencere == "genis" else 2.8
			spawn_one(ikinci_id, lane_i, zpos + aralik, false)
	return entry

## Dünya-içi popup: billboard Label3D yukarı süzülür + söner (coin zinciri, SIYIR!).
func _pop_text3d(pos: Vector3, text: String, col: Color, size := 64) -> void:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = size
	l.outline_size = 4    # kontur/yazı oranı ~%10 — şapkalar kopmasın
	l.modulate = col
	l.outline_modulate = Color(0, 0, 0, 0.55)
	l.position = pos
	add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", pos.y + 1.4, Hareket.sure("yukselis")) \
		.set_trans(Hareket.gecis("yukselis")).set_ease(Hareket.yumusama("yukselis"))
	# Yükselişe PARALEL — süre `yukselis` ile aynı.
	tw.tween_property(l, "modulate:a", 0.0, Hareket.sure("yukselis")) \
		.set_trans(Hareket.gecis("yukselis")).set_ease(Hareket.yumusama("yukselis"))
	tw.set_parallel(false)
	tw.tween_callback(l.queue_free)

## Traffic-cone trio — pure primitives, street-native jump obstacle.
func _cone_trio() -> Node3D:
	var root := Node3D.new()
	for cx in [-0.55, 0.0, 0.55]:
		var cone := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.05
		cm.bottom_radius = 0.26
		cm.height = 0.78
		cone.mesh = cm
		cone.position = Vector3(cx, 0.39, randf_range(-0.12, 0.12))
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#F0622E")
		cone.set_surface_override_material(0, mat)
		root.add_child(cone)
		var stripe := MeshInstance3D.new()
		var sm2 := CylinderMesh.new()
		sm2.top_radius = 0.135
		sm2.bottom_radius = 0.175
		sm2.height = 0.14
		stripe.mesh = sm2
		stripe.position = cone.position + Vector3(0.0, 0.09, 0.0)
		var smat := StandardMaterial3D.new()
		smat.albedo_color = Color("#F5F7FC")
		stripe.set_surface_override_material(0, smat)
		root.add_child(stripe)
		var base := MeshInstance3D.new()
		var bm2 := BoxMesh.new()
		bm2.size = Vector3(0.42, 0.05, 0.42)
		base.mesh = bm2
		base.position = Vector3(cx, 0.025, cone.position.z)
		var bmat2 := StandardMaterial3D.new()
		bmat2.albedo_color = Color("#D84A20")
		base.set_surface_override_material(0, bmat2)
		root.add_child(base)
	return root

## Dented metal trash can with a tilted lid — the classic street hop.
func _trash_can() -> Node3D:
	var root := Node3D.new()
	var can := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.42
	cm.bottom_radius = 0.36
	cm.height = 0.95
	can.mesh = cm
	can.position = Vector3(0.0, 0.475, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#7A8494")
	mat.metallic = 0.5
	mat.roughness = 0.55
	can.set_surface_override_material(0, mat)
	root.add_child(can)
	var lid := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = 0.46
	lm.bottom_radius = 0.46
	lm.height = 0.08
	lid.mesh = lm
	lid.position = Vector3(0.06, 0.99, 0.0)
	lid.rotation_degrees = Vector3(0.0, 0.0, 7.0)
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color("#68727F")
	lmat.metallic = 0.55
	lid.set_surface_override_material(0, lmat)
	root.add_child(lid)
	var knob := MeshInstance3D.new()
	var km := SphereMesh.new()
	km.radius = 0.07
	km.height = 0.14
	km.radial_segments = 8
	km.rings = 4
	knob.mesh = km
	knob.position = lid.position + Vector3(0.0, 0.07, 0.0)
	knob.set_surface_override_material(0, lmat)
	root.add_child(knob)
	return root

## Hurdle: slide under it or eat it — two posts + a coral bar at head height.
func _hurdle() -> Node3D:
	var root := Node3D.new()
	for sx in [-0.9, 0.9]:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.07
		pm.bottom_radius = 0.09
		pm.height = 1.5
		post.mesh = pm
		post.position = Vector3(sx, 0.75, 0.0)
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color("#2E3440")
		post.set_surface_override_material(0, pmat)
		root.add_child(post)
	var bar := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.0, 0.18, 0.18)
	bar.mesh = bm
	bar.position = Vector3(0.0, 1.35, 0.0)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color("#FF6B57")
	bmat.emission_enabled = true
	bmat.emission = Color("#FF6B57")
	bmat.emission_energy_multiplier = 0.6
	bar.set_surface_override_material(0, bmat)
	root.add_child(bar)
	return root

## Jersey bariyeri: turuncu-beyaz şeritli beton blok — zıpla.
func _barrier() -> Node3D:
	var root := Node3D.new()
	var block := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.9, 0.85, 0.5)
	block.mesh = bm
	block.position = Vector3(0.0, 0.425, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#E8E4DC")
	block.set_surface_override_material(0, mat)
	root.add_child(block)
	for i in 3:
		var stripe := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.34, 0.87, 0.52)
		stripe.mesh = sm
		stripe.position = Vector3(-0.62 + float(i) * 0.62, 0.425, 0.0)
		var smat := StandardMaterial3D.new()
		smat.albedo_color = Color("#F0622E")
		stripe.set_surface_override_material(0, smat)
		root.add_child(stripe)
	return root

## Yol çukuru: koyu oval + kırık asfalt kenarı — zıpla.
func _pothole() -> Node3D:
	var root := Node3D.new()
	var hole := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = 0.75
	hm.bottom_radius = 0.75
	hm.height = 0.04
	hole.mesh = hm
	hole.position = Vector3(0.0, 0.03, 0.0)
	hole.scale = Vector3(1.0, 1.0, 1.4)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#14161C")
	hole.set_surface_override_material(0, mat)
	root.add_child(hole)
	var rim := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 0.85
	rm.bottom_radius = 0.85
	rm.height = 0.025
	rim.mesh = rm
	rim.position = Vector3(0.0, 0.014, 0.0)
	rim.scale = Vector3(1.0, 1.0, 1.4)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color("#2A2E38")
	rim.set_surface_override_material(0, rmat)
	root.add_child(rim)
	return root

## İnşaat sehpası: iki ayak + şeritli kalas — zıpla.
func _sawhorse() -> Node3D:
	var root := Node3D.new()
	for sx in [-0.75, 0.75]:
		var leg := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(0.1, 0.8, 0.5)
		leg.mesh = lm
		leg.position = Vector3(sx, 0.4, 0.0)
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color("#7A5230")
		leg.set_surface_override_material(0, lmat)
		root.add_child(leg)
	var plank := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(1.9, 0.28, 0.12)
	plank.mesh = pm
	plank.position = Vector3(0.0, 0.82, 0.0)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color("#FFC857")
	pmat.emission_enabled = true
	pmat.emission = Color("#FFC857")
	pmat.emission_energy_multiplier = 0.3
	plank.set_surface_override_material(0, pmat)
	root.add_child(plank)
	return root

## Yangın musluğu: kısa kırmızı hidrant — zıpla.
func _hydrant() -> Node3D:
	var root := Node3D.new()
	var body := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.22
	bm.bottom_radius = 0.28
	bm.height = 0.7
	body.mesh = bm
	body.position = Vector3(0.0, 0.35, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#D8382E")
	body.set_surface_override_material(0, mat)
	root.add_child(body)
	var cap := MeshInstance3D.new()
	var cm := SphereMesh.new()
	cm.radius = 0.2
	cm.height = 0.4
	cm.radial_segments = 10
	cm.rings = 5
	cap.mesh = cm
	cap.position = Vector3(0.0, 0.78, 0.0)
	cap.set_surface_override_material(0, mat)
	root.add_child(cap)
	for sx in [-0.24, 0.24]:
		var nub := MeshInstance3D.new()
		var nm := CylinderMesh.new()
		nm.top_radius = 0.08
		nm.bottom_radius = 0.08
		nm.height = 0.14
		nub.mesh = nm
		nub.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		nub.position = Vector3(sx, 0.42, 0.0)
		nub.set_surface_override_material(0, mat)
		root.add_child(nub)
	return root

## Alışveriş arabası: sana doğru sürüklenir (drift anim) — zıpla.
func _cart() -> Node3D:
	var root := Node3D.new()
	var basket := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.9, 0.55, 1.1)
	basket.mesh = bm
	basket.position = Vector3(0.0, 0.62, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#9AA6B8")
	mat.metallic = 0.6
	mat.roughness = 0.4
	basket.set_surface_override_material(0, mat)
	root.add_child(basket)
	var handle := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.9, 0.06, 0.06)
	handle.mesh = hm
	handle.position = Vector3(0.0, 1.0, 0.58)
	handle.set_surface_override_material(0, mat)
	root.add_child(handle)
	for wz in [-0.42, 0.42]:
		for wx in [-0.36, 0.36]:
			var wheel := MeshInstance3D.new()
			var wm := SphereMesh.new()
			wm.radius = 0.09
			wm.height = 0.18
			wm.radial_segments = 8
			wm.rings = 4
			wheel.mesh = wm
			wheel.position = Vector3(wx, 0.09, wz)
			var wmat := StandardMaterial3D.new()
			wmat.albedo_color = Color("#22262E")
			wheel.set_surface_override_material(0, wmat)
			root.add_child(wheel)
	return root

## Kayan kutu: tekerlekli palet üstünde şeritler arasında mekik — zıpla.
func _slider_crate() -> Node3D:
	var root := Node3D.new()
	var dolly := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(1.3, 0.12, 1.2)
	dolly.mesh = dm
	dolly.position = Vector3(0.0, 0.1, 0.0)
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color("#5A4632")
	dolly.set_surface_override_material(0, dmat)
	root.add_child(dolly)
	var crate := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(1.1, 0.9, 1.0)
	crate.mesh = cm
	crate.position = Vector3(0.0, 0.62, 0.0)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color("#C49A5E")
	crate.set_surface_override_material(0, cmat)
	root.add_child(crate)
	var tape := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(1.12, 0.18, 1.02)
	tape.mesh = tm
	tape.position = Vector3(0.0, 0.62, 0.0)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color("#F0622E")
	tape.set_surface_override_material(0, tmat)
	root.add_child(tape)
	return root

## Kuş sürüsü: baş hizasında üç kuş — kay! (bob anim)
func _birds() -> Node3D:
	var root := Node3D.new()
	for i in 3:
		var bird := Node3D.new()
		bird.position = Vector3(-0.5 + float(i) * 0.5, 1.35 + float(i % 2) * 0.15, float(i) * 0.2 - 0.2)
		var body := MeshInstance3D.new()
		var bm := SphereMesh.new()
		bm.radius = 0.16
		bm.height = 0.28
		bm.radial_segments = 8
		bm.rings = 4
		body.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = [Color("#F5F7FC"), Color("#B8C4D8"), Color("#8A98B0")][i]
		body.set_surface_override_material(0, mat)
		bird.add_child(body)
		var beak := MeshInstance3D.new()
		var km := CylinderMesh.new()
		km.top_radius = 0.0
		km.bottom_radius = 0.05
		km.height = 0.12
		beak.mesh = km
		beak.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		beak.position = Vector3(0.0, 0.0, -0.2)
		var kmat := StandardMaterial3D.new()
		kmat.albedo_color = Color("#FFC857")
		beak.set_surface_override_material(0, kmat)
		bird.add_child(beak)
		for wing_x in [-0.2, 0.2]:
			var wing := MeshInstance3D.new()
			var wm := BoxMesh.new()
			wm.size = Vector3(0.22, 0.03, 0.14)
			wing.mesh = wm
			wing.position = Vector3(wing_x, 0.06, 0.0)
			wing.set_surface_override_material(0, mat)
			bird.add_child(wing)
		root.add_child(bird)
	return root

## Asılı dükkan tabelası: sarkaç gibi salınır — kay! (swing anim)
func _sign_swing() -> Node3D:
	var root := Node3D.new()
	var arm := MeshInstance3D.new()
	var am := CylinderMesh.new()
	am.top_radius = 0.05
	am.bottom_radius = 0.05
	am.height = 0.8
	arm.mesh = am
	arm.position = Vector3(0.0, 1.85, 0.0)
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color("#2E3440")
	arm.set_surface_override_material(0, amat)
	root.add_child(arm)
	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.5, 0.55, 0.1)
	board.mesh = bm
	board.position = Vector3(0.0, 1.35, 0.0)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color("#57E3FF")
	bmat.emission_enabled = true
	bmat.emission = Color("#57E3FF")
	bmat.emission_energy_multiplier = 0.4
	board.set_surface_override_material(0, bmat)
	root.add_child(board)
	return root

## Alçak iskele borusu: baş hizasında yatay boru — kay!
func _low_pipe() -> Node3D:
	var root := Node3D.new()
	var pipe := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.09
	pm.bottom_radius = 0.09
	pm.height = 2.0
	pipe.mesh = pm
	pipe.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	pipe.position = Vector3(0.0, 1.3, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#C8CFDB")
	mat.metallic = 0.7
	mat.roughness = 0.35
	pipe.set_surface_override_material(0, mat)
	root.add_child(pipe)
	for sx in [-0.95, 0.95]:
		var clamp_m := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.12
		cm.bottom_radius = 0.12
		cm.height = 0.1
		clamp_m.mesh = cm
		clamp_m.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		clamp_m.position = Vector3(sx, 1.3, 0.0)
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color("#F0622E")
		clamp_m.set_surface_override_material(0, cmat)
		root.add_child(clamp_m)
	return root

## Power-up nesnesi: tipe özgü küçük heykelcik, döner+süzülür.
func _spawn_pickup(kind: String, lane_i: int, z: float) -> void:
	var root := Node3D.new()
	# ── TANIMSIZ TÜR SESSİZCE GÖRÜNMEZ OLMASIN ────────────────────────────
	# Sekiz yeni gücün elle çizilmiş modeli yok. `match` hiçbir kola
	# girmezse `root` BOŞ kalır ve güç ekranda görünmez — oyuncu toplanacak
	# bir şey olduğunu bilemez. Katalog rengiyle çizilen bir küre, "burada
	# bir güç var" bilgisini her hâlükârda taşır.
	if not _guc_id.has(kind) or kind in ["magnet", "shield", "rocket", "x2"]:
		pass
	else:
		var c := Color(String((_guc_id[kind] as Dictionary).get("renk", "#FFFFFF")))
		var gm := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.38
		sp.height = 0.76
		sp.radial_segments = 14
		sp.rings = 8
		gm.mesh = sp
		var gmat := StandardMaterial3D.new()
		gmat.albedo_color = c
		gmat.emission_enabled = true
		gmat.emission = c
		gmat.emission_energy_multiplier = 0.9
		gm.set_surface_override_material(0, gmat)
		root.add_child(gm)
	match kind:
		"magnet":
			var m := MeshInstance3D.new()
			var tm := TorusMesh.new()
			tm.inner_radius = 0.22
			tm.outer_radius = 0.42
			m.mesh = tm
			m.rotation_degrees = Vector3(0.0, 0.0, 180.0)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color("#D8382E")
			mat.emission_enabled = true
			mat.emission = Color("#FF6B57")
			mat.emission_energy_multiplier = 0.6
			m.set_surface_override_material(0, mat)
			root.add_child(m)
		"shield":
			var sh := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.42
			sm.height = 0.84
			sm.radial_segments = 12
			sm.rings = 6
			sh.mesh = sm
			var smat := StandardMaterial3D.new()
			smat.albedo_color = Color(0.34, 0.89, 1.0, 0.5)
			smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			smat.emission_enabled = true
			smat.emission = Color("#57E3FF")
			smat.emission_energy_multiplier = 0.8
			sh.set_surface_override_material(0, smat)
			root.add_child(sh)
		"rocket":
			var body := MeshInstance3D.new()
			var bm := CylinderMesh.new()
			bm.top_radius = 0.14
			bm.bottom_radius = 0.14
			bm.height = 0.6
			body.mesh = bm
			var bmat := StandardMaterial3D.new()
			bmat.albedo_color = Color("#F5F7FC")
			body.set_surface_override_material(0, bmat)
			root.add_child(body)
			var nose := MeshInstance3D.new()
			var nm := CylinderMesh.new()
			nm.top_radius = 0.0
			nm.bottom_radius = 0.14
			nm.height = 0.25
			nose.mesh = nm
			nose.position = Vector3(0.0, 0.42, 0.0)
			var nmat := StandardMaterial3D.new()
			nmat.albedo_color = Color("#D8382E")
			nmat.emission_enabled = true
			nmat.emission = Color("#FF6B57")
			nmat.emission_energy_multiplier = 0.5
			nose.set_surface_override_material(0, nmat)
			root.add_child(nose)
		"x2":
			var l := Label3D.new()
			l.text = "×2"
			l.font_size = 96
			l.outline_size = 5    # kontur/yazı oranı ~%10
			l.modulate = Color("#FFD166")
			l.outline_modulate = Color(0.2, 0.1, 0.0, 0.9)
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			root.add_child(l)
	root.position = Vector3(LANES[lane_i], 1.0, z)
	add_child(root)
	_kahraman_bandi(root)
	_pickups.append({"node": root, "lane": lane_i, "z": z, "kind": kind, "got": false})

## Açık rögar: kalkık kapak + tüten buhar (steam anim) — zıpla.
func _manhole() -> Node3D:
	var root := Node3D.new()
	var hole := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = 0.6
	hm.bottom_radius = 0.6
	hm.height = 0.05
	hole.mesh = hm
	hole.position = Vector3(0.0, 0.03, 0.0)
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color("#101218")
	hole.set_surface_override_material(0, hmat)
	root.add_child(hole)
	var lid := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = 0.55
	lm.bottom_radius = 0.55
	lm.height = 0.07
	lid.mesh = lm
	lid.position = Vector3(0.5, 0.16, 0.3)
	lid.rotation_degrees = Vector3(12.0, 0.0, 18.0)
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color("#5A6270")
	lmat.metallic = 0.6
	lid.set_surface_override_material(0, lmat)
	root.add_child(lid)
	var steam := MeshInstance3D.new()
	steam.name = "Steam"
	var sm := CylinderMesh.new()
	sm.top_radius = 0.5
	sm.bottom_radius = 0.15
	sm.height = 1.6
	steam.mesh = sm
	steam.position = Vector3(0.0, 0.9, 0.0)
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.9, 0.92, 0.98, 0.22)
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	steam.set_surface_override_material(0, smat)
	root.add_child(steam)
	return root

## Seyyar tezgah: İKİ şerit kaplar (ikiz kayıt) — zıpla ya da uzak şeride kaç.
func _food_stand() -> Node3D:
	var root := Node3D.new()
	var counter := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(3.6, 0.9, 0.9)
	counter.mesh = cm
	counter.position = Vector3(1.1, 0.45, 0.0)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color("#C4553A")
	counter.set_surface_override_material(0, cmat)
	root.add_child(counter)
	var awning := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(3.8, 0.08, 1.3)
	awning.mesh = am
	awning.position = Vector3(1.1, 2.0, 0.0)
	awning.rotation_degrees = Vector3(-8.0, 0.0, 0.0)
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color("#FFD166")
	awning.set_surface_override_material(0, amat)
	root.add_child(awning)
	for px in [-0.6, 2.8]:
		var pole := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.05
		pm.bottom_radius = 0.05
		pm.height = 2.0
		pole.mesh = pm
		pole.position = Vector3(px, 1.0, 0.35)
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color("#2E3440")
		pole.set_surface_override_material(0, pmat)
		root.add_child(pole)
	return root

## Zıplayan top: alçaktayken çarpar, TEPEDEYKEN altından koşulur (zamansal engel).
func _bouncy_ball() -> Node3D:
	var root := Node3D.new()
	var ball := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.5
	bm.height = 1.0
	bm.radial_segments = 14
	bm.rings = 7
	ball.mesh = bm
	ball.position = Vector3(0.0, 0.5, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#FF4E9B")
	mat.emission_enabled = true
	mat.emission = Color("#FF4E9B")
	mat.emission_energy_multiplier = 0.35
	ball.set_surface_override_material(0, mat)
	root.add_child(ball)
	var stripe := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.51
	tm.bottom_radius = 0.51
	tm.height = 0.16
	stripe.mesh = tm
	stripe.position = Vector3(0.0, 0.5, 0.0)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color("#F5F7FC")
	stripe.set_surface_override_material(0, tmat)
	root.add_child(stripe)
	return root

## Karşıdan bisikletli: HIZLI yaklaşır (drift_fast) — erken şerit değiştir!
func _bike() -> Node3D:
	var root := Node3D.new()
	for wz in [-0.45, 0.45]:
		var wheel := MeshInstance3D.new()
		var wm := TorusMesh.new()
		wm.inner_radius = 0.16
		wm.outer_radius = 0.28
		wheel.mesh = wm
		wheel.rotation_degrees = Vector3(0.0, 90.0, 90.0)
		wheel.position = Vector3(0.0, 0.28, wz)
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color("#22262E")
		wheel.set_surface_override_material(0, wmat)
		root.add_child(wheel)
	var frame := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(0.08, 0.5, 1.0)
	frame.mesh = fm
	frame.position = Vector3(0.0, 0.55, 0.0)
	frame.rotation_degrees = Vector3(-12.0, 0.0, 0.0)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color("#2E8B57")
	frame.set_surface_override_material(0, fmat)
	root.add_child(frame)
	var rider := MeshInstance3D.new()
	var rm := SphereMesh.new()
	rm.radius = 0.28
	rm.height = 0.56
	rm.radial_segments = 10
	rm.rings = 5
	rider.mesh = rm
	rider.position = Vector3(0.0, 1.05, 0.1)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color("#FFC857")
	rider.set_surface_override_material(0, rmat)
	root.add_child(rider)
	return root

## Çamaşır ipi: iki direk + dalgalanan çarşaf (flap anim) — kay!
func _laundry_line() -> Node3D:
	var root := Node3D.new()
	for sx in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.06
		pm.bottom_radius = 0.08
		pm.height = 1.9
		post.mesh = pm
		post.position = Vector3(sx, 0.95, 0.0)
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color("#7A5230")
		post.set_surface_override_material(0, pmat)
		root.add_child(post)
	var sheet := MeshInstance3D.new()
	sheet.name = "Sheet"
	var shm := BoxMesh.new()
	shm.size = Vector3(1.7, 0.75, 0.05)
	sheet.mesh = shm
	sheet.position = Vector3(0.0, 1.45, 0.0)
	var shmat := StandardMaterial3D.new()
	shmat.albedo_color = Color("#B8E8E0")
	sheet.set_surface_override_material(0, shmat)
	root.add_child(sheet)
	return root

## Kaykaycı: şeritler arasında HIZLI mekik (weave anim) — zıpla ya da zamanla.
func _skater() -> Node3D:
	var root := Node3D.new()
	var deck := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(0.9, 0.06, 0.3)
	deck.mesh = dm
	deck.position = Vector3(0.0, 0.14, 0.0)
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color("#F0622E")
	deck.set_surface_override_material(0, dmat)
	root.add_child(deck)
	var kid := MeshInstance3D.new()
	var km := SphereMesh.new()
	km.radius = 0.32
	km.height = 0.64
	km.radial_segments = 10
	km.rings = 5
	kid.mesh = km
	kid.position = Vector3(0.0, 0.62, 0.0)
	var kmat := StandardMaterial3D.new()
	kmat.albedo_color = Color("#57E3FF")
	kid.set_surface_override_material(0, kmat)
	root.add_child(kid)
	var cap := MeshInstance3D.new()
	var capm := CylinderMesh.new()
	capm.top_radius = 0.2
	capm.bottom_radius = 0.3
	capm.height = 0.12
	cap.mesh = capm
	cap.position = Vector3(0.0, 0.92, 0.0)
	var capmat := StandardMaterial3D.new()
	capmat.albedo_color = Color("#D8382E")
	cap.set_surface_override_material(0, capmat)
	root.add_child(cap)
	return root

## Süpürge robotu: ilerle-dur-ilerle ritmi (stopgo anim) — zıpla.
func _sweeper_bot() -> Node3D:
	var root := Node3D.new()
	var body := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.5
	bm.bottom_radius = 0.55
	bm.height = 0.4
	body.mesh = bm
	body.position = Vector3(0.0, 0.2, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#F0622E")
	body.set_surface_override_material(0, mat)
	root.add_child(body)
	var dome := MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 0.3
	dm.height = 0.3
	dm.radial_segments = 10
	dm.rings = 5
	dome.mesh = dm
	dome.position = Vector3(0.0, 0.45, 0.0)
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.4, 0.85, 1.0, 0.6)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dome.set_surface_override_material(0, dmat)
	root.add_child(dome)
	for bx in [-0.5, 0.5]:
		var brush := MeshInstance3D.new()
		var brm := CylinderMesh.new()
		brm.top_radius = 0.16
		brm.bottom_radius = 0.2
		brm.height = 0.1
		brush.mesh = brm
		brush.position = Vector3(bx, 0.06, 0.35)
		var brmat := StandardMaterial3D.new()
		brmat.albedo_color = Color("#FFD166")
		brush.set_surface_override_material(0, brmat)
		root.add_child(brush)
	return root

## Golden-hour lamp post: dark pole + warm glowing head.
func _lamp(parent: Node3D, pos: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.06
	pm.bottom_radius = 0.09
	pm.height = 3.2
	pole.mesh = pm
	pole.position = pos + Vector3(0.0, 1.6, 0.0)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color("#2E3440")
	pole.set_surface_override_material(0, pmat)
	parent.add_child(pole)
	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.2
	hm.height = 0.4
	head.mesh = hm
	head.position = pos + Vector3(0.0, 3.3, 0.0)
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color("#FFE2A8")
	hmat.emission_enabled = true
	hmat.emission = Color("#FFD9A0")
	hmat.emission_energy_multiplier = 2.2
	head.set_surface_override_material(0, hmat)
	parent.add_child(head)
	LodUtil.cull(pole, 75.0)
	LodUtil.cull(head, 75.0)

## `band`: -1 bandı uygulama (şerit çizgileri gibi işaretler için), aksi
## halde `VS.Band` değeri. `band_t` bandın neresine oturacağı.
func _quad(parent: Node3D, size2: Vector2, pos: Vector3, color: Color,
		tex: Texture2D = null, uv_m := 4.0, band := -1, band_t := 0.5) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size2
	mi.mesh = pm
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	if tex:
		mat.albedo_texture = tex
		mat.uv1_scale = Vector3(size2.x / uv_m, size2.y / uv_m, 1.0)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Band dokudan SONRA uygulanır: dokulu malzemede `VS.apply` hedefi doku
	# ortalamasına bölerek çarpan üretir, yani doku okunmadan doğru sayı çıkmaz.
	if band >= 0:
		VS.apply(mat, band, band_t)
	mi.set_surface_override_material(0, mat)
	parent.add_child(mi)

## ⚠ `load()` NULL DÖNEBİLİR — `ResourceLoader.exists()` YALAN SÖYLEYEBİLİR.
##
## ÖLÇÜLDÜ (2026-11-01): ölü modeller taşındıktan sonra `--import` koşuldu
## ve iki test çöktü — *"Attempt to call function 'instantiate' in base
## 'null instance'"*. Sebep: `--import` TAŞINAN dosyaların
## `.godot/imported/` kayıtlarını SİLMİYOR. 242 bayat girdi kaldı,
## `ResourceLoader.exists()` onlara bakıp `true` dedi, `load()` `null`
## döndü. (`rm -rf .godot/imported` + yeniden içe aktarma çözdü.)
##
## Bu, bilinen "bayat içe aktarma" tuzağının YENİ BİÇİMİ: eskiden "kaynağı
## değiştirmek yetmez, `--import` yap" idi; şimdi "dosyayı TAŞIMAK da
## yetmez, önbellek elle temizlenmeli".
##
## Nöbetçi burada kalıyor çünkü `obstacle_skins.gd`in kendi künyesi diyor:
## *"olmayan bir yola referans vermek sessizce boş düğüm üretir ve engel
## GÖRÜNMEZ hâle gelir — koşu oyununda görünmez engel en ağır kusurdur."*
## `null` dönünce `spawn_one` kod çizimi yedeğine düşüyor: engel görünür
## kalır, oyun çökmez.
func _fit_model(path: String, box: Vector3) -> Node3D:
	var ps := load(path)
	if ps == null:
		push_warning("model yüklenemedi (bayat içe aktarma olabilir): %s" % path)
		return null
	var root := Node3D.new()
	var inst: Node3D = ps.instantiate()
	root.add_child(inst)
	var mi := _first_mesh(inst)
	if mi and mi.mesh:
		var a: AABB = mi.mesh.get_aabb()
		if a.size.x > 0.001 and a.size.y > 0.001 and a.size.z > 0.001:
			var s: float = minf(box.x / a.size.x, minf(box.y / a.size.y, box.z / a.size.z))
			inst.scale = Vector3(s, s, s)
			var c := a.position + a.size * 0.5
			inst.position = Vector3(-c.x * s, -a.position.y * s, -c.z * s)
	return root

func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var r := _first_mesh(c)
		if r:
			return r
	return null

## ---- audio (lean) ----

func sfx_jump() -> void:
	_play(3, randf_range(1.15, 1.3))

func sfx_slide() -> void:
	_play(4, randf_range(0.8, 0.9))

## Ayrı Music/SFX bus'ları — gerçek ayarlar (mağaza hijyeni) bunları mute eder.
func _ensure_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
			AudioServer.set_bus_send(AudioServer.get_bus_index(bus_name), "Master")
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), not bool(SaveBus.get_value("music_on", true)))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), not bool(SaveBus.get_value("sfx_on", true)))

## Yuva başına örnek listesi (taban + `_v1`/`_v2`/`_v3`); bkz. `_setup_audio`.
var _audio_cesit: Array = []

func _setup_audio() -> void:
	_ensure_buses()
	var banks := [
		"res://assets/audio/ui/click_001.ogg",       # 0 coin
		"res://assets/audio/sfx/impactSoft_medium_000.ogg", # 1 hit
		"res://assets/audio/jingles/jingles_SAX00.ogg",     # 2 game over
		"res://assets/audio/sfx/impactSoft_medium_001.ogg", # 3 jump puff
		"res://assets/audio/sfx/impactSoft_medium_002.ogg", # 4 slide swoosh
		"res://assets/audio/jingles/jingles_NES00.ogg",     # 5 fever fanfare
		"res://assets/audio/sfx/impactWood_medium_000.ogg", # 6 crate thunk
		"res://assets/audio/ui/click_002.ogg",              # 7 coin alt layer
		"res://assets/audio/sfx/footstep_grass_000.ogg",    # 8 ayak sesi A
		"res://assets/audio/sfx/footstep_grass_001.ogg",    # 9 ayak sesi B
	]
	for p in banks:
		var pl := AudioStreamPlayer.new()
		# Havuzun her yuvası SABİT bir dosyaya bağlı (indeksle çalınır),
		# bu yüzden bus kurulumda yolundan seçilir — jingle ve arayüz
		# sesleri artık SFX'te değil kendi kanallarında.
		pl.bus = SesBus.bus(p)
		if ResourceLoader.exists(p):
			pl.stream = load(p)
		add_child(pl)
		_audio.append(pl)
		# ── VARYANTLAR: ÜRETİLMİŞ AMA HİÇ ÇAĞRILMAMIŞ (2026-11-01) ──────
		# `assets/audio/` altında `_v1`/`_v2`/`_v3` ekli **24 dosya**
		# duruyordu ve hiçbiri yüklenmiyordu. Gerçek varyantlar
		# (`impactSoft_medium_000` 0,118 sn · `_v1` 0,129 · `_v2` 0,110 —
		# perde kaydırılmış kopyalar), normalize edilmiş ve pakete giriyor.
		# Yani ölü ağırlık olarak sevk edilen HAZIR kalite.
		#
		# `_play` sabit perde kullanıyor, yani her sıçrama, her bozuk para
		# BİREBİR aynı örneği çalıyordu — bu deponun kendi ses künyesinin
		# "makine hissi" dediği şey.
		#
		# YALNIZ ÖRNEK DEĞİŞİR, PERDE DEĞİŞMEZ: bazı çağrılar perdeyi
		# MÜZİKAL olarak kullanıyor (kombo yükseldikçe para sesi tizleşir).
		# Oraya rastgele pay eklemek melodiyi bozardı.
		var cesit: Array = []
		if ResourceLoader.exists(p):
			cesit.append(load(p))
		for ek in ["_v1", "_v2", "_v3"]:
			var vp: String = p.replace(".ogg", ek + ".ogg")
			if ResourceLoader.exists(vp):
				cesit.append(load(vp))
		_audio_cesit.append(cesit)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	if ResourceLoader.exists("res://assets/audio/music/dash_theme.ogg"):
		_music.stream = load("res://assets/audio/music/dash_theme.ogg")
		_music.volume_db = -12.0
		add_child(_music)
		_music.add_to_group("game_music")
		_music.finished.connect(_music.play)
		_music.play()

## ── ADLA SES ÇALMA — ÜÇ ÇAĞRI SESSİZCE DÜŞÜYORDU ──────────────────────────
##
## `menus_dash.gd` (×2) ve `hud_dash.gd` (×1)
## `get_tree().call_group("audio", "play", "ui_click", ...)` çağırıyordu ama
## "audio" grubuna HİÇBİR düğüm eklenmiyordu. `call_group` sessizce hiçbir şey
## yapar — hata da vermez. Sonuç: menülerde tıklama sesi HİÇ ÇALMIYORDU.
##
## Ses bankası indeksli (`_play(idx)`), menüler ise ADLA çağırıyor. Yazarın
## niyeti buydu; eksik olan yalnız grup üyeliği ve ad→indeks karşılığı.
## Çağrı yerlerine dokunulmadı. (`tests/grup_cagrisi.gd` bu sınıfı kilitliyor.)
const SES_ADI := {
	"ui_click": 0,      # ui/click_001.ogg
	"coin": 0,
	"hit": 1,
	"game_over": 2,
	"jump": 3,
	"slide": 4,
	"fever": 5,
	"crate": 6,
}

func play(ad: String, pitch := 1.0) -> void:
	if SES_ADI.has(ad):
		_play(int(SES_ADI[ad]), pitch)


func _play(idx: int, pitch := 1.0) -> void:
	if idx < _audio.size():
		var p: AudioStreamPlayer = _audio[idx]
		# Varyantı olan yuvada her çalışta başka bir örnek seçilir.
		# Varyantı olmayan yuva eskisi gibi tek dosyayla kalır.
		if idx < _audio_cesit.size():
			var c: Array = _audio_cesit[idx]
			if c.size() > 1:
				p.stream = c[randi() % c.size()]
		p.pitch_scale = pitch
		p.play()

func on_game_over() -> void:
	if _music:
		_music.stop()
	_play(2)
	if score() > best:
		best = score()
		SaveBus.set_value("best", best)

## ---- FAZ S: Bibo vokalleri + ambiyans katmanı (prosedürel, özgün) ----
var _vox: AudioStreamPlayer
var _amb: AudioStreamPlayer
const _VOX_N := {"jump": 3, "hit": 3, "cheer": 3, "sad": 2, "curious": 2}

func _vox_play(kind: String, vol_db := -6.0) -> void:
	if _vox == null:
		_vox = AudioStreamPlayer.new()
		# Vokal kendi bus'ında: ölçülen trim ve Music kısması oraya göre.
		_vox.bus = "Vox"
		add_child(_vox)
	var path := "res://assets/audio/proc/vox_%s_%d.ogg" % [kind, randi() % int(_VOX_N.get(kind, 1))]
	if ResourceLoader.exists(path):
		_vox.stream = load(path)
		_vox.volume_db = vol_db
		_vox.pitch_scale = randf_range(0.97, 1.05)
		SesBus.yonlendir(_vox)
		_vox.play()

func _amb_set(amb_name: String, vol_db := -14.0) -> void:
	if _amb == null:
		_amb = AudioStreamPlayer.new()
		_amb.bus = "Ambiyans"
		add_child(_amb)
	var path := "res://assets/audio/proc/%s.ogg" % amb_name
	if not ResourceLoader.exists(path):
		return
	if _amb.stream and _amb.stream.resource_path == path and _amb.playing:
		return
	var st: AudioStream = load(path)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	_amb.stream = st
	_amb.volume_db = vol_db
	SesBus.yonlendir(_amb)
	_amb.play()

## Kod çizimi engel görseli — model varyantı bulunamazsa kullanılır.
func _build_obstacle(kind: String) -> Node3D:
	var ob: Node3D
	match kind:
			"crate":
				# görsel varyasyon: kutu / koni üçlüsü / çöp tenekesi (çarpışma aynı)
				match _rng.randi() % 3:
					0:
						ob = _fit_model("res://assets/models/props/cardboardBoxClosed.glb", Vector3(1.4, 1.1, 1.2))
					1:
						ob = _cone_trio()
					_:
						ob = _trash_can()
			"hurdle":
				ob = _hurdle()
			"barrier":
				ob = _barrier()
			"pothole":
				ob = _pothole()
			"sawhorse":
				ob = _sawhorse()
			"hydrant":
				ob = _hydrant()
			"cart":
				ob = _cart()
			"slider":
				ob = _slider_crate()
			"birds":
				ob = _birds()
			"sign":
				ob = _sign_swing()
			"pipe":
				ob = _low_pipe()
			"manhole":
				ob = _manhole()
			"stand":
				ob = _food_stand()
			"ball":
				ob = _bouncy_ball()
			"bike":
				ob = _bike()
			"laundry":
				ob = _laundry_line()
			"weaver":
				ob = _skater()
			"sweeper":
				ob = _sweeper_bot()
			_:
				ob = _cone_trio()
	return ob


## QA — FİGÜR–ZEMİN SONDASI BAĞLANTISI.
##
## Sonda "oyuncunun bakması gereken şey" ile "arkasındaki yüzey" arasındaki
## kontrastı ölçer. Hangi düğümün kahraman olduğunu oyundan başkası bilemez:
## dash'te kahraman KOŞUCU, ÇÖREKLER, GÜÇLER ve ENGELLERDİR. Pist parçaları,
## gökyüzü, silüet binalar, bulutlar ve HUD dışarıda kalır; onlar zemindir,
## zaten kıyaslamanın öbür tarafıdır.
##
## ENGEL DE KAHRAMANDIR: sonsuz koşuda oyuncunun okumak ZORUNDA olduğu tek
## şey "önümdeki şeyi toplayacak mıyım, kaçacak mıyım". Toplanabilirleri
## ölçüp engelleri ölçmemek, yanlış okunduğunda TEK CEZA VEREN nesneyi kapının
## dışında bırakırdı.
##
## İKİ ŞERİTLİK ENGELİN GÖRÜNMEZ İKİZİ ELENİR: `_obstacles` çarpışma kaydı
## olduğu için aynı düğüm iki kez listelenebiliyor. Aynı düğümü iki kez ölçmek
## bir bilgi katmaz, yalnız ortancayı o nesneye doğru çeker.
## ── KAHRAMAN BANDI — oyuncunun etkileştiği her şey ──────────────────────
## `figureground.py` ölçtü: 39 figürün 25'i okunurluk eşiğinin (3:1) altında.
## Başarısızların 27'si KOYU zemine karşı, yani sorun zeminin parlaklığı değil
## figürlerin kendisi: ölçülen albedo'lar 0,339'a kadar iniyordu, kahraman
## bandı ise 0,55-0,85. (Zemini koyultmak DENENDİ ve sonucu kötüleştirdi:
## 25/39 → 33/39. Ölçmeden yapılan düzeltme yanlış yöne gidiyordu.)
##
## Band üst uçta uygulanır: ayrımı en çoklayan yer orası. Ve TÜM yüzeylere,
## yalnız yüzey 0'a değil — çok yüzeyli modeller yarı stilize kalır ve bu
## sessiz bir kusurdur.
func _kahraman_bandi(kok: Node) -> void:
	if kok is MeshInstance3D:
		var mi := kok as MeshInstance3D
		var n: int = maxi(mi.get_surface_override_material_count(), 1)
		for y in n:
			var m := mi.get_active_material(y) as StandardMaterial3D
			if m == null:
				continue
			# ── BAND TABAN OLARAK UYGULANIR, HEDEF OLARAK DEĞİL ─────────
			# Bu oyunun kahramanları KARIŞIK: bazıları albedo 1,000 (bandın
			# üstünde), bazıları 0,339 (altında). Hepsini bandın üst ucuna
			# (0,85) çekmek ÖLÇÜLDÜ ve kötüleştirdi (25/39 → 28/40): parlak
			# olanları koyultmak, koyu olanları kaldırmaktan fazla zarar
			# veriyor. Yalnız bandın ALTINDA kalanlar kaldırılır.
			var mevcut := m.albedo_color.get_luminance()
			if m.albedo_texture != null:
				mevcut *= VS.doku_ortalamasi(m.albedo_texture)
			if mevcut >= 0.55:
				continue
			var k := m.duplicate() as StandardMaterial3D
			VS.apply(k, VS.Band.KAHRAMAN, 0.95)
			mi.set_surface_override_material(y, k)
	for c in kok.get_children():
		_kahraman_bandi(c)


func qa_figure_nodes() -> Array:
	var out: Array = []
	if player != null and is_instance_valid(player):
		out.append(player)
	for liste in [_coins, _pickups, _obstacles]:
		for kayit in liste:
			var n = (kayit as Dictionary).get("node")
			if n != null and is_instance_valid(n) and n is Node3D and not (n in out):
				out.append(n)
	return out

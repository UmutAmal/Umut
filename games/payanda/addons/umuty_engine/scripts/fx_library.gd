extends RefCounted
## Umuty — VFX KÜTÜPHANESİ (olay başına tasarlanmış efekt).
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Depoda tek bir `Vfx.burst()` vardı ve 34 yerden çağrılıyordu. Cam kırılması,
## tahta parçalanması, jeton toplama, patlama, iniş tozu — hepsi aynı dört
## şekilden birini kullanıyordu. Ticari bir oyunda her olayın KENDİ tasarlanmış
## efekti vardır ve oyuncu efekti görmeden ne olduğunu anlar.
##
## ═══════════════════════════════════════════════════════════════════════════
## TİCARİ VFX'İ AMATÖRDEN AYIRAN BEŞ ŞEY
## ═══════════════════════════════════════════════════════════════════════════
##
## 1. FLAŞ KARESİ — darbe anında 1–2 kare süren parlak bir ışık. Enerjiyi
##    okutan şey budur; parçacıklar tek başına "enerji" hissi vermez, "artık"
##    hissi verir. Flaşsız patlama, patlamış çöp gibi görünür.
##
## 2. ŞOK DALGASI — zeminde yayılan yassı halka. Kuvveti satar. Parçacık
##    sayısını artırmak bunun yerini TUTMAZ; kuvvet yön ve yayılımla okunur.
##
## 3. İKİ KADEMELİ ENKAZ — az sayıda İRİ parça + çok sayıda İNCE parça.
##    Tek boyutta yüz parçacık "toz bulutu" olur; ölçek hissi iri parçalardan
##    gelir. Doğadaki kırılma da böyledir.
##
## 4. ÖMÜR BOYUNCA RENK VE BOYUT — kıvılcım sıcaktan soğuğa gider ve küçülür;
##    toz büyür ve saydamlaşır. Sabit renkli, sabit boyutlu parçacık "sprite
##    yağmuru" gibi durur.
##
## 5. YÖN DAĞILIMI OLAYA ÖZGÜ — cam YATAY fırlar, toz YERE YAYILIR, kıvılcım
##    darbe yönünde KONİ çizer, ödül YUKARI süzülür. Her şeye küresel dağılım
##    vermek, olayları birbirinden ayırt edilemez kılar.
##
## Bu beşi `GPUParticles3D` ile tek geçişte kurulabiliyor; ek varlık gerekmiyor.

## Olay tanımları. Her alan bilinçli bir tasarım kararı.
##
##   sayi        parçacık adedi          · omur      saniye
##   yon         "kure"|"koni"|"yassi"|"yukari"|"yatay"
##   hiz         (min, max)              · yercekimi m/s²
##   surtunme    hava direnci            · boy       (başlangıç, bitiş) ölçek
##   renk        [başlangıç, orta, bitiş] — ömür boyunca geçiş
##   iri         iri parça adedi (iki kademeli enkaz)
##   flas        flaş yarıçapı (0 = yok)
##   halka       şok dalgası yarıçapı (0 = yok)
const OLAYLAR := {
	# ── DARBE: keskin, kısa, yönlü. Silah/yumruk isabeti. ───────────────────
	"darbe": {
		"sayi": 14, "omur": 0.28, "yon": "koni", "hiz": Vector2(4.0, 9.0),
		"yercekimi": -6.0, "surtunme": 3.0, "boy": Vector2(0.10, 0.02),
		"renk": [Color("#FFFFFF"), Color("#FFD166"), Color("#FF6B57")],
		"iri": 0, "flas": 0.55, "halka": 0.0,
	},
	# ── CAM: YATAY yayılır, çok sayıda ince kıymık, uzun kayma. ─────────────
	"cam": {
		"sayi": 30, "omur": 1.1, "yon": "yatay", "hiz": Vector2(5.0, 10.0),
		"yercekimi": -9.0, "surtunme": 0.6, "boy": Vector2(0.07, 0.03),
		"renk": [Color("#EAFBFF"), Color("#B4E8F7"), Color("#8FD9EE")],
		"iri": 4, "flas": 0.35, "halka": 0.0,
	},
	# ── AHŞAP: iri çubuklar, güçlü takla, yere "tak" diye oturur. ───────────
	"ahsap": {
		"sayi": 16, "omur": 1.5, "yon": "kure", "hiz": Vector2(2.5, 5.5),
		"yercekimi": -11.0, "surtunme": 0.9, "boy": Vector2(0.16, 0.12),
		"renk": [Color("#C4934F"), Color("#A9793F"), Color("#6E4A26")],
		"iri": 6, "flas": 0.0, "halka": 0.0,
	},
	# ── METAL: az parça, çok sekme + KIVILCIM. İmza: çınlayan sıçrama. ──────
	"metal": {
		"sayi": 18, "omur": 1.0, "yon": "koni", "hiz": Vector2(4.5, 9.0),
		"yercekimi": -10.0, "surtunme": 1.2, "boy": Vector2(0.09, 0.02),
		"renk": [Color("#FFFFFF"), Color("#FFC857"), Color("#8A6A42")],
		"iri": 3, "flas": 0.6, "halka": 0.0,
	},
	# ── TAŞ: TOZ BULUTU + ağır bloklar. Toz büyür ve saydamlaşır. ───────────
	"tas": {
		"sayi": 26, "omur": 1.3, "yon": "yassi", "hiz": Vector2(1.6, 4.0),
		"yercekimi": -4.0, "surtunme": 2.4, "boy": Vector2(0.12, 0.42),
		"renk": [Color("#B8B2A6"), Color("#8E887C"), Color("#5A554C")],
		"iri": 5, "flas": 0.0, "halka": 0.9,
	},
	# ── ÖDÜL: YUKARI süzülen parlak zerreler + halka. Kazanç yukarı gider. ──
	"odul": {
		"sayi": 20, "omur": 0.85, "yon": "yukari", "hiz": Vector2(2.2, 4.6),
		"yercekimi": 1.5, "surtunme": 1.8, "boy": Vector2(0.10, 0.03),
		"renk": [Color("#FFFFFF"), Color("#FFD166"), Color("#FF9E6B")],
		"iri": 0, "flas": 0.4, "halka": 0.7,
	},
	# ── PATLAMA: flaş + şok dalgası + kor + duman. En pahalı olay. ──────────
	"patlama": {
		"sayi": 46, "omur": 1.6, "yon": "kure", "hiz": Vector2(6.0, 14.0),
		"yercekimi": -6.0, "surtunme": 1.4, "boy": Vector2(0.22, 0.55),
		"renk": [Color("#FFFFFF"), Color("#FF9E3D"), Color("#3A2A24")],
		"iri": 8, "flas": 2.4, "halka": 3.2,
	},
	# ── İNİŞ TOZU: yerde YASSI yayılır, yukarı çıkmaz. ─────────────────────
	"inis": {
		"sayi": 14, "omur": 0.55, "yon": "yassi", "hiz": Vector2(1.8, 3.6),
		"yercekimi": -1.0, "surtunme": 4.0, "boy": Vector2(0.09, 0.30),
		"renk": [Color("#EFE9DA"), Color("#CFC7B4"), Color("#B0A896")],
		"iri": 0, "flas": 0.0, "halka": 0.55,
	},
	# ── KRİTİK: radyal patlama + genişleyen halka. "Başardın" anı. ─────────
	"kritik": {
		"sayi": 24, "omur": 0.7, "yon": "kure", "hiz": Vector2(5.0, 11.0),
		"yercekimi": -2.0, "surtunme": 2.0, "boy": Vector2(0.14, 0.03),
		"renk": [Color("#FFFFFF"), Color("#57E3FF"), Color("#3A7ACF")],
		"iri": 0, "flas": 0.9, "halka": 1.6,
	},
	# ── HIZ: arkaya doğru uzayan çizgiler. Hız hissini taşır. ──────────────
	"hiz": {
		"sayi": 10, "omur": 0.35, "yon": "yatay", "hiz": Vector2(7.0, 12.0),
		"yercekimi": 0.0, "surtunme": 0.4, "boy": Vector2(0.05, 0.02),
		"renk": [Color("#FFFFFF"), Color("#CFE6FF"), Color("#8FB8E8")],
		"iri": 0, "flas": 0.0, "halka": 0.0,
	},
}

static var _mesh_cache := {}

## ── GÖLGELENDİRİCİ TUTUCULARI — EN PAHALI TAKILMANIN ÇARESİ ───────────────
##
## ÖLÇÜLEN KUSUR: her efekt patlamasında kare **~75 ms** donuyordu. Suçlu
## sanılan her şey tek tek elendi (hepsi ölçüldü, hiçbiri sebep değildi):
##   · ağ üretimi — küreyi önbelleğe almak: kazanç YOK
##   · malzeme/gölgelendirici üretimi — şablonu önbellekleyip `duplicate()`: YOK
##   · doldurma — çözünürlüğü 36× düşürmek: YOK
##   · ilk kullanım — bütün olayları önceden ısıtmak: YOK
##   · oluşturma sırası — parçacık önce / flaş önce: fark YOK
##
## GERÇEK SEBEP: `_flas` her çağrıda yeni bir `StandardMaterial3D` üretiyor
## (unshaded + alfa + EKLEMELİ). Flaş 0,10 sn yaşayıp siliniyor; o varyantı
## kullanan SON malzeme ölünce Godot derlenmiş gölgelendiriciyi de serbest
## bırakıyor. Bir sonraki flaş onu SIFIRDAN DERLİYOR — kare başına ~75 ms.
##
## EN KÜÇÜK YENİDEN ÜRETİM: çıplak sahnede 20 karede bir flaş + parçacık.
##   referans tutulmadan 76,9 ms · 7/7 takılma
##   bir malzemeye kalıcı referans tutulunca **4,6 ms · 0/7**  (iki koşuda da)
##
## ÇARE: her varyanttan ÇİZİLMİŞ bir örnek sonsuza dek elde tutulur.
## Gölgelendirici böylece hiç serbest kalmaz ve bir daha derlenmez. Bedeli
## iki malzeme nesnesi; kazancı patlama başına ~70 ms.
##
## NEDEN "ÇİZİLMİŞ" ÖNEMLİ: hiç kullanılmamış bir malzemenin gölgelendiricisi
## henüz derlenmemiştir, dolayısıyla onu tutmak hiçbir şey korumaz. Bu yüzden
## tutucu, GERÇEKTEN sahneye giren İLK malzemedir — şablon değil.
static var _tutucu_flas: StandardMaterial3D = null
static var _tutucu_halka: StandardMaterial3D = null
## Parçacık işlem malzemesi de her patlamada yeniden üretiliyor ve
## gölgelendiricisi YAYILIM ŞEKLİNE göre değişiyor (`yon`) — yani varyant
## başına ayrı bir tutucu gerekir. Anahtar: "yon|iri".
static var _tutucu_islem: Dictionary = {}


## Olayı oynat. `yon_vec` yönlü olaylarda (darbe, hız) darbe yönüdür.
static func oynat(parent: Node, pos: Vector3, olay: String,
				  tint := Color(1, 1, 1), yon_vec := Vector3.UP,
				  guc := 1.0) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var d: Dictionary = OLAYLAR.get(olay, OLAYLAR["darbe"])
	_parcaciklar(parent, pos, d, tint, yon_vec, guc, false)
	# İKİ KADEMELİ ENKAZ: iri parçalar AYRI bir yayıcıyla, daha yavaş ve daha
	# ağır. Tek yayıcıda boyut dağıtmak ölçek hissi vermiyor çünkü hepsi aynı
	# hızda gidiyor; iri parça yavaş ve az gitmeli.
	if int(d["iri"]) > 0:
		_parcaciklar(parent, pos, d, tint, yon_vec, guc, true)
	if float(d["flas"]) > 0.0:
		_flas(parent, pos, float(d["flas"]) * guc, (d["renk"][0] as Color))
	if float(d["halka"]) > 0.0:
		_halka(parent, pos, float(d["halka"]) * guc, (d["renk"][1] as Color))


## ── ISITMA: İLK PATLAMANIN BEDELİNİ OYNANIŞIN DIŞINA TAŞI ────────────────
##
## Tutucular sayesinde her varyant yalnız BİR KEZ derleniyor. Ama o bir kez
## hâlâ oynanışın içine düşüyordu: ölçüldü, koşunun 3,8. ve 4,1. saniyesinde
## 126 ve 138 ms'lik iki donma kalmıştı — yani oyuncunun ilk saniyeleri.
##
## `isit()` o iki derlemeyi menüde yaptırır. ÖNEMLİ: bu ancak tutucularla
## birlikte işe yarar. Tutucular eklenmeden önce ısıtma DENENDİ ve HİÇBİR
## ŞEY değiştirmedi (ölçüldü: 15 takılma → 15), çünkü ısıtma nesneleri
## silinince gölgelendirici de siliniyordu. Isıtmanın tek başına anlamı yok;
## ikisi birlikte çalışıyor.
##
## Görünmez ama ÇİZİLİR: yarıçap 0,01 ve alfa düşük. Çizilmeyen bir malzeme
## derlenmez, dolayısıyla "gizle" çözüm değildir.
static func isit(parent: Node, pos := Vector3.ZERO) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	if _tutucu_flas != null and _tutucu_halka != null and _tutucu_islem.size() >= 8:
		return
	# ── ISITMA KENDİ KABINDA, SAHNE GEÇİŞLERİNDEN MUAF ────────────────
	# İlk yazımda ısıtma nesneleri doğrudan sahneye ekleniyordu ve
	# bibo-market'te ÖLÇÜLEBİLİR bir gerileme yaptı: müşteri parlaklığı
	# 0,599 → 0,494 (`musteri_gorunur_check` düştü). Sahne genelinde
	# gezen geçişler (stilize / sanat yönetimi) bu geçici nesneleri de
	# hesaba katıyordu. Kap `no_stylize` grubunda ve iş bitince silinir.
	var kap := Node3D.new()
	kap.name = "FxIsitma"
	kap.add_to_group("no_stylize")
	parent.add_child(kap)
	_flas(kap, pos, 0.01, Color(1, 1, 1))
	_halka(kap, pos, 0.01, Color(1, 1, 1))
	# ── LABEL3D DE ISITILIR — İLK ÇİZİMİ 144 ms ────────────────────────
	# ÖLÇÜLDÜ (çıplak sahne, 20 karede bir yeni Label3D):
	#     #1 144,2 ms · #2–#10 ortalama 1,1 ms
	# Yani uçan puan yazısının İLK gösterimi kareyi dondurur ve bu tam
	# oyuncunun ilk çöreği topladığı ana denk gelir. Flaşın aksine
	# TEKRARLAMIYOR (Godot Label3D gölgelendiricisini süreç boyu tutuyor),
	# bu yüzden tutucu gerekmez — tek ısıtma yeter.
	# AYARLAR OYUNDAKİYLE BİREBİR OLMALI. İlk ısıtmam yalnız `billboard`
	# kuruyordu ve HİÇBİR ŞEY değiştirmedi (takılma 2 → 2): oyundaki etiket
	# `no_depth_test` ve `outline_size` da kullanıyor, ikisi de AYRI
	# gölgelendirici varyantı. Isıtmanın anlamı doğru varyantı derletmektir;
	# "bir Label3D çizdim" yetmez.
	for _kontur in [0, 4]:
		var y := Label3D.new()
		y.text = "0"
		y.font_size = 48
		y.pixel_size = 0.01
		y.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		y.no_depth_test = true
		y.outline_size = _kontur
		y.outline_modulate = Color(0, 0, 0, 0.55)
		y.position = pos
		y.modulate = Color(1, 1, 1, 0.01)   # görünmez ama ÇİZİLİR
		kap.add_child(y)
	# Her YAYILIM ŞEKLİ ayrı bir gölgelendirici varyantı; hepsi ısıtılır.
	# `sayi: 1` ve küçük ömür: görünürde hiçbir şey olmaz, ama varyant
	# derlenir ve tutucuya girer.
	# `iri` AYRI BİR VARYANT: ilk yazımda atlanmıştı ve ölçümde tam olarak o
	# eksik kaldı — koşunun 4,1. saniyesinde 74 ms'lik bir donma olarak.
	for _iri in [false, true]:
		for _d in OLAYLAR.values():
			if _iri and int(_d["iri"]) <= 0:
				continue
			var _k := "%s|%s" % [String(_d["yon"]), str(_iri)]
			if _tutucu_islem.has(_k):
				continue
			var _mini: Dictionary = (_d as Dictionary).duplicate()
			_mini["sayi"] = 1
			_mini["iri"] = 1 if _iri else 0
			_mini["omur"] = 0.05
			_parcaciklar(kap, pos, _mini, Color(1, 1, 1), Vector3.UP, 0.01, _iri)
	# Gölgelendiriciler tutuculara girdi; kabın kendisi artık gereksiz.
	# TUTUCULAR MALZEMEYİ TUTUYOR, düğümü değil — silmek güvenli.
	_temizle(kap, 1.2)


static func _parcaciklar(parent: Node, pos: Vector3, d: Dictionary, tint: Color,
						 yon_vec: Vector3, guc: float, iri: bool) -> void:
	var p := GPUParticles3D.new()
	p.amount = maxi(1, int((float(d["iri"]) if iri else float(d["sayi"])) * guc))
	p.lifetime = float(d["omur"]) * (1.35 if iri else 1.0)
	p.one_shot = true
	p.explosiveness = 1.0
	p.local_coords = false
	var m := ParticleProcessMaterial.new()

	# ── YÖN DAĞILIMI: olayın imzası ─────────────────────────────────────────
	match String(d["yon"]):
		"koni":
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
			m.direction = yon_vec.normalized()
			m.spread = 34.0
		"yatay":
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
			m.direction = Vector3(0, 0.12, 0)
			m.spread = 88.0        # neredeyse tam yatay disk
		"yassi":
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			m.emission_sphere_radius = 0.25
			m.direction = Vector3(0, 0.05, 0)
			m.spread = 84.0
		"yukari":
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
			m.direction = Vector3.UP
			m.spread = 26.0
		_:
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			m.emission_sphere_radius = 0.12
			m.spread = 180.0

	var h: Vector2 = d["hiz"]
	var yavas: float = 0.55 if iri else 1.0     # iri parça yavaş gider
	m.initial_velocity_min = h.x * guc * yavas
	m.initial_velocity_max = h.y * guc * yavas
	m.gravity = Vector3(0.0, float(d["yercekimi"]) * (1.5 if iri else 1.0), 0.0)
	m.damping_min = float(d["surtunme"]) * 0.7
	m.damping_max = float(d["surtunme"]) * 1.3
	m.angular_velocity_min = -420.0
	m.angular_velocity_max = 420.0

	# ── ÖMÜR BOYUNCA BOYUT ──────────────────────────────────────────────────
	var boy: Vector2 = d["boy"]
	var bas: float = boy.x * (2.1 if iri else 1.0)
	m.scale_min = bas * 0.75
	m.scale_max = bas * 1.25
	var egri := Curve.new()
	egri.add_point(Vector2(0.0, 1.0))
	egri.add_point(Vector2(1.0, maxf(boy.y / maxf(boy.x, 0.001), 0.02)))
	var ct := CurveTexture.new()
	ct.curve = egri
	m.scale_curve = ct

	# ── ÖMÜR BOYUNCA RENK: sıcaktan soğuğa, sonra saydama ───────────────────
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	var r: Array = d["renk"]
	g.colors = PackedColorArray([
		(r[0] as Color) * tint, (r[1] as Color) * tint,
		Color((r[2] as Color).r, (r[2] as Color).g, (r[2] as Color).b, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = g
	m.color_ramp = gt
	p.process_material = m
	var _anahtar := "%s|%s" % [String(d["yon"]), str(iri)]
	if not _tutucu_islem.has(_anahtar):
		_tutucu_islem[_anahtar] = m    # bkz. "GÖLGELENDİRİCİ TUTUCULARI"
	p.draw_pass_1 = _sekil("iri" if iri else String(d["yon"]))
	p.position = pos
	parent.add_child(p)
	p.emitting = true
	_temizle(p, float(p.lifetime) + 0.6)


## FLAŞ KARESİ — darbe anında kısa, parlak, ışık yayan küre.
static func _flas(parent: Node, pos: Vector3, r: float, c: Color) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 8
	sm.rings = 4
	mi.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	# FLAŞ ŞİDDETİ ÖLÇÜMLE KISILDI: 0.9 alfa ile kadranın vurgu oranı 0.054'e
	# çıktı (tavan 0.05). Flaş ANI işaretlemeli, kadranı doldurmamalı — aksi
	# hâlde her kırılma bir patlama gibi okur ve gerçek patlama değersizleşir.
	mat.albedo_color = Color(c.r, c.g, c.b, 0.62)
	mi.set_surface_override_material(0, mat)
	mi.position = pos
	parent.add_child(mi)
	if _tutucu_flas == null:
		_tutucu_flas = mat      # bkz. "GÖLGELENDİRİCİ TUTUCULARI"
	# ÇOK KISA: 0.10 s. Uzun flaş "sis" olur; flaşın işi ANI işaretlemektir.
	var t := mi.create_tween()
	t.set_parallel(true)
	t.tween_property(mi, "scale", Vector3.ONE * 1.7, 0.10)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.10)
	t.chain().tween_callback(mi.queue_free)


## ŞOK DALGASI — zeminde yayılan yassı halka. Kuvveti satan şey.
static func _halka(parent: Node, pos: Vector3, r: float, c: Color) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.05
	tm.outer_radius = 0.16
	tm.rings = 20
	mi.mesh = tm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(c.r, c.g, c.b, 0.75)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.set_surface_override_material(0, mat)
	mi.position = pos + Vector3(0.0, 0.06, 0.0)
	parent.add_child(mi)
	if _tutucu_halka == null:
		_tutucu_halka = mat     # bkz. "GÖLGELENDİRİCİ TUTUCULARI"
	var t := mi.create_tween()
	t.set_parallel(true)
	# HIZLI GENİŞLE, YAVAŞ SÖN: kuvvet önde, kalıntı arkada.
	t.tween_property(mi, "scale", Vector3(r, 0.35, r), 0.34) \
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.40)
	t.chain().tween_callback(mi.queue_free)


static func _sekil(kind: String) -> Mesh:
	if _mesh_cache.has(kind):
		return _mesh_cache[kind]
	var m: Mesh
	match kind:
		"yatay":     # cam kıymığı: ince uzun prizma
			var pm := PrismMesh.new()
			pm.size = Vector3(0.55, 1.0, 0.16)
			m = pm
		"yassi":     # toz: yassı dörtgen
			var qm := QuadMesh.new()
			qm.size = Vector2(1.0, 1.0)
			m = qm
		"iri":       # iri enkaz: kutu
			var bm := BoxMesh.new()
			bm.size = Vector3(1.0, 0.8, 0.9)
			m = bm
		"yukari":    # ödül zerresi: küçük küre
			var sm := SphereMesh.new()
			sm.radius = 0.5
			sm.height = 1.0
			sm.radial_segments = 6
			sm.rings = 3
			m = sm
		_:           # kıvılcım: uzun ince kutu (hız yönünde çizgi okur)
			var bm2 := BoxMesh.new()
			bm2.size = Vector3(0.35, 1.0, 0.35)
			m = bm2
	_mesh_cache[kind] = m
	return m


static func _temizle(n: Node, sure: float) -> void:
	var t := n.get_tree()
	if t == null:
		return
	t.create_timer(sure).timeout.connect(func() -> void:
		if is_instance_valid(n):
			n.queue_free())

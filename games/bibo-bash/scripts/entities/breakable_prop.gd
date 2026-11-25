extends RigidBody3D
class_name BreakableProp
## A prop that takes hits, reacts, and breaks into debris — awarding data-driven Hype.

@export var max_health := 2
@export var hype_value := 50
@export var debris_count := 4
@export var tint := Color("#57E3FF")
@export var model_path := ""
## Kırılma sesi bu alandan seçilir (`prop_families.json` → `malzeme`).
##
## Varsayılan "tahta": alan taşınmazsa ses KESİLMEZ, eski davranış sürer.
## Sessiz kırılma yanlış sesten kötüdür — ekranda parça uçar, kulakta hiçbir
## şey olmaz ve oyuncu vurduğunu anlamaz.
@export var malzeme := "tahta"

var _health := 0
const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")

var _mesh: MeshInstance3D

func _ready() -> void:
	add_to_group("breakable")
	_health = max_health
	# frozen until first hit — hundreds of props cost ~nothing at rest
	freeze = true
	_mesh = get_node_or_null("Mesh")
	_apply_size()
	if _mesh:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		# ── BANT 0,95 → 0,72: PROP'LARIN RENGİNİ GERİ VER ─────────────────
		# 0,95 KAHRAMAN bandının tepesi demek ve orada her albedo beyaza
		# yaklaşıyor. Sonuç: meydandaki bütün kırılabilirler aynı krem
		# rengine düşüyor, oyun "boyanmamış kutular" gibi okunuyordu.
		# Ölçülmüştü de: prop piksellerinde doygunluk 0,368 → 0,229.
		# 0,72 hâlâ kahraman bandının içinde (zeminden ayrılıyor) ama
		# tonu yıkamıyor.
		VS.apply(mat, VS.Band.KAHRAMAN, 0.72)
		# Prosedürel kasa da modelli prop'la aynı kenar ışığını alır; ikisi
		# yan yana durduğunda farklı yüzey modeli görünmesin.
		mat.rim_enabled = true
		mat.rim = 0.42
		mat.rim_tint = 0.35
		_mesh.set_surface_override_material(0, mat)
	if model_path != "" and ResourceLoader.exists(model_path):
		_apply_model()

func _apply_model() -> void:
	var ps: PackedScene = load(model_path)
	if ps == null:
		return
	var inst: Node3D = ps.instantiate()
	add_child(inst)
	var target: Vector3 = get_meta("box_size", Vector3.ONE)
	var mi := _first_mesh(inst)
	if mi and mi.mesh:
		var a: AABB = mi.mesh.get_aabb()
		if a.size.x > 0.001 and a.size.y > 0.001 and a.size.z > 0.001:
			# uniform scale that FITS the model inside the box (no giant flat props)
			var s: float = minf(target.x / a.size.x, minf(target.y / a.size.y, target.z / a.size.z))
			inst.scale = Vector3(s, s, s)
			var center := a.position + a.size * 0.5
			inst.position = Vector3(-center.x * s, -target.y * 0.5 - a.position.y * s, -center.z * s)
	if _mesh:
		_mesh.visible = false
	_kahraman_bandi(inst)


## ── KAHRAMAN BANDI — MODELİN TÜM YÜZEYLERİNE ────────────────────────────
## Kırılabilir proplar oyuncunun vurduğu şeydir, yani KAHRAMAN. Değer bandı
## bu oyunda hiç uygulanmıyordu: `figureground.py` sekiz oyuna yayılınca
## bibo-bash'in 64 figürünün 63'ü okunurluk eşiğinin altında çıktı.
##
## Yüzey 0 DEĞİL, hepsi: katalogda çok yüzeyli model çok (bibo-market'te
## kullanılan 202 modelin 40'ı öyleydi) ve yalnız ilk yüzeyi boyamak eşyayı
## yarı stilize bırakır — sessiz, çünkü hata vermez.
func _kahraman_bandi(kok: Node) -> void:
	if kok is MeshInstance3D:
		var mi := kok as MeshInstance3D
		var n: int = maxi(mi.get_surface_override_material_count(), 1)
		for y in n:
			var m := mi.get_active_material(y) as StandardMaterial3D
			if m == null:
				continue
			# ── BAND TABAN OLARAK — bibo-dash'te ölçülen ders ───────────
			# Bandı HEDEF olarak uygulamak bibo-dash'te sonucu kötüleştirdi
			# (25/39 → 28/40): kahramanların bir kısmı zaten bandın üstünde
			# ve onları aşağı çekmek, altındakileri kaldırmaktan fazla zarar
			# veriyor. Aynı kural burada da sınandı.
			var mevcut := m.albedo_color.get_luminance()
			if m.albedo_texture != null:
				mevcut *= VS.doku_ortalamasi(m.albedo_texture)
			var k := m.duplicate() as StandardMaterial3D
			# ── RENK 0,55 KAPISININ ÖNÜNDE UYGULANIR ─────────────────────
			# Kapı, zaten parlak malzemeyi BANTtan muaf tutmak için var
			# (ölçülmüş gerekçe: bandı hedef olarak uygulamak bibo-dash'te
			# sonucu kötüleştirmişti). Ama `continue` ettiği için RENK de
			# uygulanmıyordu — ve kapıya takılanlar tam olarak BEYAZ model
			# malzemeleri, yani renklendirilmesi en gerekli olanlar.
			# Sonuç: meydan "boyanmamış kutular" gibi okunuyordu.
			k.albedo_color = k.albedo_color.lerp(tint, 0.62)
			if mevcut < 0.55:
			# ── TASARIMCININ RENGİ MODELE HİÇ ULAŞMIYORDU ────────────────
			# `_apply_model` modeli yükleyip banda sokuyor ama `tint`i hiç
			# uygulamıyordu. Sonuç: her prop GLB'nin kendi beyazında kalıyor,
			# bant da onu parlatıyor ve meydan "boyanmamış kutular" gibi
			# okunuyordu. Kasa, kasa rengi; sandalye, sandalye rengi olmalı.
			#
			# Tam değiştirme değil HARMAN: modelin kendi gölgelenme değişimi
			# korunur, rengi tasarımcınınki olur.
				VS.apply(k, VS.Band.KAHRAMAN, 0.72)
			# ── KENAR IŞIĞI: SİLUETİ ZEMİNDEN AYIRAN, BEDELSİZ KALDIRAÇ ──
			# Aydınlatma tarafı denendi ve ölçümle reddedildi: ikinci bir
			# yönlü dolgu okunurluğu 43/65 → 41/64 yaptı ama çizim çağrısını
			# 740'a çıkardı (GL Compatibility'de her ışık nesne başına ek
			# geçiş). Kenar ışığı MALZEME özelliğidir — ek geçiş yok, ek
			# çizim yok. bibo-market'in kahraman geçişi bunu zaten kullanıyor
			# (`SURFACE.apply(kopya, "puruz", 3.0, 0.42)`); bu oyunda kahraman
			# bandı uygulanıyordu ama kenar ışığı hiç uygulanmamıştı.
			k.rim_enabled = true
			k.rim = 0.42
			k.rim_tint = 0.35
			mi.set_surface_override_material(y, k)
	for c in kok.get_children():
		_kahraman_bandi(c)


func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var r := _first_mesh(c)
		if r:
			return r
	return null

func _apply_size() -> void:
	if not has_meta("box_size"):
		return
	var s: Vector3 = get_meta("box_size")
	var col := get_node_or_null("Collision") as CollisionShape3D
	if col and col.shape is BoxShape3D:
		var sh: BoxShape3D = (col.shape as BoxShape3D).duplicate()
		sh.size = s
		col.shape = sh
	if _mesh and _mesh.mesh is BoxMesh:
		var bm: BoxMesh = (_mesh.mesh as BoxMesh).duplicate()
		bm.size = s
		_mesh.mesh = bm

func take_hit(from: Vector3, power: float) -> void:
	freeze = false # wake the physics body on first contact
	var dir: Vector3 = global_position - from
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.FORWARD
	apply_central_impulse(dir * power + Vector3.UP * 3.5)
	_health -= 1
	_flash()
	if _health <= 0:
		_break()

func _flash() -> void:
	if _mesh:
		_mesh.scale = Vector3(1.25, 0.75, 1.25)
		var t := create_tween()
		t.tween_property(_mesh, "scale", Vector3.ONE, Hareket.sure("toparlanma")) \
			.set_trans(Hareket.gecis("toparlanma")).set_ease(Hareket.yumusama("toparlanma"))

func _break() -> void:
	# TOPLANABİLİR ÖDÜL: kırmanın somut karşılığı. Eskiden yalnız hype puanı vardı ve o da
	# görev bitince stil puanına dönüyordu — oyuncu kırdığı anda hiçbir şey kazanmıyor,
	# ekranda toplanacak bir şey belirmiyordu. Artık her nesne kalıcı cüzdana giden bir
	# jeton düşürür; değeri nesnenin hype değerine oranlıdır.
	StylePickup.drop(get_parent(), global_position, maxi(3, hype_value / 8))
	get_tree().call_group("hype", "register_break", hype_value)
	get_tree().call_group("mission", "on_break", global_position)
	get_tree().call_group("impact", "emit_impact", 5.0, global_position + Vector3.UP * 0.3, ["break", malzeme])
	_spawn_debris()
	_sayi_pop(hype_value)
	# ZİNCİRLEME ÇÖKME: yıkım 0.15s ritmiyle komşuya sıçrar — domino hissi.
	var gp := global_position
	for nb in get_tree().get_nodes_in_group("breakable"):
		if nb == self or not (nb is Node3D):
			continue
		if (nb as Node3D).global_position.distance_to(gp) < 2.3:
			var nbb := nb
			get_tree().create_timer(0.15).timeout.connect(func() -> void:
				if is_instance_valid(nbb):
					nbb.take_hit(gp, 6.0))
	queue_free()

## ── ENKAZ BREAKLAB ÜZERİNDEN (geri kondu 2026-08-20) ──────────────────────
##
## Burada elle yazılmış GENEL KÜP enkaz üreteci vardı: her nesne aynı boyda
## gri küpler saçıyordu — cam da tahta da metal de. `BreakLab` bunun için
## yazılmış ve malzeme profilleri (glass·wood·metal·stone·plastic…) içeriyor:
## parça sayısı, boyu, hızı ve saçılma biçimi malzemeye göre değişiyor.
##
## NOT — BU KOD BİR KEZ KAYBOLDU. Dikkatsiz bir `git checkout` dosyayı günler
## öncesine aldı ve BreakLab yolunu da sayı pop'unu da sildi. `debris_test.gd`
## ikisini de anında yakaladı; test olmasaydı sessizce eski küplere dönerdik.
const BL_MALZEME := {
	"tahta": "wood", "metal": "metal", "cam": "glass",
	"tas": "stone", "plastik": "plastic", "kumas": "cardboard",
}

func _spawn_debris() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var kutu: Vector3 = get_meta("box_size", Vector3.ONE) as Vector3
	BreakLab.shatter(parent, global_position, kutu,
		String(BL_MALZEME.get(malzeme, "wood")), tint,
		clampf(float(debris_count) / 5.0, 0.6, 1.8))


## ── SAYI POP'U — kazanç OLAYIN YERİNDE görünür ────────────────────────────
##
## Kırılan nesnenin üstünde kısa ömürlü bir sayı belirir. Olmadığında oyuncu
## kazandığını ancak HUD'a bakarak anlar; gözü ise kırdığı yerdedir. Ödülün
## olayla aynı yerde görünmesi, ödülün var olmasından daha önemlidir.
## Süre artık `Hareket` ölçeğinden gelir. Sabit SAYI DEĞİL OLAY SINIFI
## tutuyor; adı korunuyor çünkü `tests/debris_test.gd` sayı pop'unun
## varlığını bu adı kaynakta arayarak doğruluyor.
const SCORE_POP := "yukselis"   ## Hareket olay sınıfı

func _sayi_pop(deger: int) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var l := Label3D.new()
	l.text = "+%d" % deger
	l.font_size = 96
	l.modulate = Color("#FFC857")
	l.outline_size = 14
	l.outline_modulate = Color(0.1, 0.08, 0.06, 0.9)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	parent.add_child(l)
	l.global_position = global_position + Vector3.UP * 0.9
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "global_position",
		l.global_position + Vector3.UP * 1.1, Hareket.sure(SCORE_POP)).set_trans(Hareket.gecis(SCORE_POP)).set_ease(Hareket.yumusama(SCORE_POP))
	tw.tween_property(l, "modulate:a", 0.0, Hareket.sure(SCORE_POP)) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
	tw.chain().tween_callback(l.queue_free)

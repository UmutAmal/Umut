class_name BiboRig
extends Node3D

const STYLIZE := preload("res://addons/umuty_engine/scripts/stylize.gd")
## BiboRig v3 — prosedürel maskot (fasulye gövde, koca gözler, anten, sırt çantası).
## FAZ A: 22 animasyon durumu + OTOMATİK katmanlar (göz kırpma, canlı-bekleme).
## Durumlar: run run_fast jump fall idle idle_look idle_bounce idle_ear idle_stretch
##   idle_yawn cheer cheer_spin cheer_dance sad down wave nod shake sit sleep bonk
##   (+punch one-shot). idle SEÇİLİNCE rig kendi kendine varyasyon döndürür (canlı).
## Kod-güdümlü squash&stretch — iskelet yok, klip yok, mobil-bedava.

const STATES := ["run", "run_fast", "jump", "fall", "idle", "idle_look", "idle_bounce",
	"idle_ear", "idle_stretch", "idle_yawn", "cheer", "cheer_spin", "cheer_dance",
	"sad", "down", "wave", "nod", "shake", "sit", "sleep", "bonk", "punch"]

## Roster identities: body/belly colors + a signature accessory.
const PALETTES := {
	"character-a": {"body": "#FF6B57", "belly": "#FFB4A0", "acc": "none"},     # Bibo
	"character-b": {"body": "#8A5A3B", "belly": "#D9B48F", "acc": "leaf"},     # Koko
	"character-c": {"body": "#57E3FF", "belly": "#C8F5FF", "acc": "visor"},    # Pixel
	"character-d": {"body": "#FFA030", "belly": "#FFD9A0", "acc": "stem"},     # Mango
	"character-e": {"body": "#9B5CFF", "belly": "#D4B0FF", "acc": "spiral"},   # Dizzy
	"character-f": {"body": "#B8FF65", "belly": "#E8FFC0", "acc": "band"},     # Turbo
}

var state := "run"   # run | idle | jump | down
var speed_scale := 1.0

var _t := 0.0
var _body: MeshInstance3D
var _hand_l: MeshInstance3D
var _hand_r: MeshInstance3D
var _tuft: Node3D
var _core: Node3D    # everything hangs off this; root keeps parent-driven scale free
var _eyes: Array = []      # göz beyazları (kırpma: scale.y)
var _pupils: Array = []    # bakış yönü
var _feet: Array = []      # yürüyüş salınımı
var _blink_t := 2.0        # otomatik kırpma sayacı
var _blink_phase := 0.0
var _idle_t := 0.0         # canlı-bekleme: varyasyon zamanlayıcısı
var _idle_variant := "idle"
var _oneshot_prev := ""
var _oneshot_t := 0.0

## Build a Bibo under `parent`, facing -Z (the run direction). Returns the rig.
static func attach(parent: Node3D, char_id: String, rig_scale := 1.0) -> BiboRig:
	var rig := BiboRig.new()
	rig.name = "BiboRig"
	rig.scale = Vector3.ONE * rig_scale
	var pal: Dictionary = PALETTES.get(char_id, PALETTES["character-a"])
	rig._build(Color(String(pal["body"])), Color(String(pal["belly"])), String(pal["acc"]))
	parent.add_child(rig)
	return rig

func _build(body_c: Color, belly_c: Color, acc: String) -> void:
	_core = Node3D.new()
	add_child(_core)
	var dark := body_c.darkened(0.28)
	# bean body
	_body = _ball(_core, Vector3(0.0, 0.62, 0.0), Vector3(0.46, 0.56, 0.42), body_c)
	# GÖBEK YAMASI — ORAN HATASI DÜZELTİLDİ.
	#
	# `_ball` içinde `mi.scale = size * 2.0` var ve bu yama `_body`nin ÇOCUĞU. Yani
	# yamanın ölçeği bir kez daha gövdenin ölçeğiyle çarpılıyordu:
	#   gövde dünya yarıçapı : (0.46, 0.56, 0.42)
	#   eski yama dünya yarıçapı: (0.55·0.92, 0.55·1.12, 0.28·0.84)/2·2 = (0.506, 0.616, 0.235)
	# Yani KREM RENKLİ YAMA GÖVDEDEN BÜYÜKTÜ ve onu yutuyordu; render'da maskot
	# "coral bir hilalin önünde duran dev krem yumurta" gibi görünüyordu. Dört oyunun
	# tamamında oyuncu karakteri bu haldeydi.
	# Yeni değerler ebeveyn ölçeği geri alınarak yazıldı — hedef dünya yarıçapı
	# (0.30, 0.34, 0.20), yani gövde genişliğinin ~%65'i: gerçek bir göbek yaması.
	_ball(_body, Vector3(0.0, -0.161, -0.31), Vector3(0.326, 0.286, 0.238), belly_c)
	# eyes: big, forward, undistorted (children of the core, not the scaled body)
	for sx in [-0.17, 0.17]:
		_eyes.append(_ball(_core, Vector3(sx, 0.74, -0.36), Vector3(0.13, 0.145, 0.07), Color.WHITE))
		_pupils.append(_ball(_core, Vector3(sx, 0.73, -0.43), Vector3(0.05, 0.06, 0.03), Color("#10141F")))
	# feet
	for sx2 in [-0.18, 0.18]:
		_feet.append(_ball(_core, Vector3(sx2, 0.08, 0.0), Vector3(0.15, 0.09, 0.19), dark))
	# ── ELLER: BÜYÜTÜLDÜ ───────────────────────────────────────────────────
	# 0.11 yarıçapla eller siluette nokta gibi kalıyor ve gövdeye yapışıyordu.
	# Siluet ölçümü (tools/qa/silhouette.py) dış hattın fazla pürüzsüz olduğunu
	# gösterdi: çentinti 0.022, sınır 0.06. Akılda kalıcılık dış hattaki
	# ÇENTİKLERDEN gelir — Among Us'ı akılda kalıcı yapan tek şey sırt
	# çantasının yaptığı çıkıntıdır.
	_hand_l = _ball(_core, Vector3(-0.56, 0.50, -0.06), Vector3(0.155, 0.145, 0.145), dark)
	_hand_r = _ball(_core, Vector3(0.56, 0.50, -0.06), Vector3(0.155, 0.145, 0.145), dark)

	# ── VİZÖR DENENDİ VE GERİ ALINDI ───────────────────────────────────────
	# Göz hizasına geniş yassı bir siper koymuştum. Ölçüm üç göstergeyi birden
	# kötüleştirdi: çentinti 0.022→0.013 (disk dış hattı YUVARLATTI),
	# oran 1.235→1.024 (gövdeyi genişletip "kararsız bölge"ye soktu),
	# denge 0.098→0.018 (simetrik ve baskın olduğu için asimetriyi yuttu).
	# Ders: imza öğesi siluetin İÇİNİ değil DIŞINI değiştirmeli. Gövdeye
	# yapışan geniş bir parça, gövdeyi büyütmekten başka bir şey yapmaz.
	#
	# ── TEK TARAFLI KULAK: imza öğesi #1 ───────────────────────────────────
	# Sivri, dışarı taşan, YALNIZ SOLDA. Dış hatta keskin bir çentik açar ve
	# asimetri katar — ikisi de akılda kalıcılığın doğrudan kaynağı.
	var kulak := MeshInstance3D.new()
	var km := PrismMesh.new()
	# ORAN DÜZELTMESİ: kulak 26° eğikti ve figüre YATAY katkı yapıyordu;
	# oran 0.955'e düşüp "kararsız bölge"ye (0.85–1.15) girdi. Ticari
	# karakterler ya uzun ya bodur taraftadır — arada durmak karaktersizliktir.
	# Kulak dikleştirildi ve uzatıldı: aynı çentik, ama dikey katkıyla.
	km.size = Vector3(0.22, 0.62, 0.13)
	kulak.mesh = km
	kulak.position = Vector3(-0.34, 1.18, 0.02)
	kulak.rotation_degrees = Vector3(0.0, 0.0, 11.0)
	var kmat := StandardMaterial3D.new()
	kmat.albedo_color = dark
	kmat.roughness = 0.6
	kulak.set_surface_override_material(0, kmat)
	_core.add_child(kulak)

	# ── ATKI: imza öğesi #2, TEK TARAFLI ───────────────────────────────────
	# Asimetri akılda kalıcılığın en ucuz kaynağı. Üstelik `AnimKit` bunu
	# gecikmeli takip eden ikincil parça olarak sürebilir — hem siluet hem
	# hareket kazanılır. Düğüm adı bilerek "Scarf": kit bu adı arıyor.
	var atki := Node3D.new()
	atki.name = "Scarf"
	atki.position = Vector3(0.34, 0.34, 0.12)   # elin ALTINDA: birleşmesin
	_core.add_child(atki)
	# BEŞ PARÇA, BİRBİRİNE GİRECEK KADAR YAKIN.
	# Üç ayrık küre siluette KOPUK LEKELER olarak okundu — atkı gibi değil,
	# havada duran üç nokta gibi. Siluette bir öğe ancak BİTİŞİK ise tek bir
	# şekil olarak algılanır; aradaki boşluk onu üç ayrı gürültüye böler.
	for i in 5:
		# ATKI KUYRUĞU: sağa-aşağı uzanır ve gövdeden AYRIK durur. İlk denemede
		# el hizasındaydı ve ikisi tek bir lekeye dönüşüyordu — iki ayrı öğe
		# birleşince siluet kazanmaz, kaybeder.
		var seg := _ball(atki, Vector3(0.10 + float(i) * 0.095, -float(i) * 0.085, 0.03),
						 Vector3(0.098 - float(i) * 0.011, 0.070, 0.05),
						 body_c.lightened(0.28 - float(i) * 0.04))
		seg.rotation_degrees.z = -22.0 - float(i) * 8.0
	# backpack (back = +Z) — the road-trip signature seen by the chase camera
	var pack := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(0.42, 0.5, 0.22)
	pack.mesh = pm
	pack.position = Vector3(0.0, 0.66, 0.34)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color("#C9803E")
	pmat.roughness = 0.9
	pack.set_surface_override_material(0, pmat)
	_core.add_child(pack)
	_ball(pack, Vector3(0.0, 0.06, 0.14), Vector3(0.05, 0.05, 0.03), Color("#F5F7FC")) # buckle
	# tuft antenna on top
	_tuft = Node3D.new()
	_tuft.position = Vector3(0.0, 1.16, 0.0)
	_core.add_child(_tuft)
	var stem := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.03
	sm.bottom_radius = 0.03
	sm.height = 0.30       # anten uzadı: siluetin tepesi yükselsin
	stem.mesh = sm
	stem.position = Vector3(0.0, 0.15, 0.0)
	var smat := StandardMaterial3D.new()
	smat.albedo_color = dark
	stem.set_surface_override_material(0, smat)
	_tuft.add_child(stem)
	_ball(_tuft, Vector3(0.0, 0.34, 0.0), Vector3(0.085, 0.085, 0.085), body_c.lightened(0.2))
	_accessory(acc, body_c)

func _accessory(acc: String, body_c: Color) -> void:
	match acc:
		"leaf":
			var leaf := _ball(_tuft, Vector3(0.1, 0.24, 0.0), Vector3(0.16, 0.05, 0.09), Color("#6FA84E"))
			leaf.rotation_degrees = Vector3(0.0, 0.0, -24.0)
		"visor":
			var v := MeshInstance3D.new()
			var vm := BoxMesh.new()
			vm.size = Vector3(0.6, 0.13, 0.1)
			v.mesh = vm
			v.position = Vector3(0.0, 0.92, -0.34)
			var vmat := StandardMaterial3D.new()
			vmat.albedo_color = Color("#10141F")
			vmat.emission_enabled = true
			vmat.emission = Color("#57E3FF")
			vmat.emission_energy_multiplier = 0.4
			v.set_surface_override_material(0, vmat)
			_core.add_child(v)
		"stem":
			_ball(_tuft, Vector3(0.0, 0.26, 0.0), Vector3(0.05, 0.10, 0.05), Color("#4E8A32"))
		"spiral":
			_ball(_tuft, Vector3(0.12, 0.3, 0.0), Vector3(0.07, 0.07, 0.07), Color("#F5F7FC"))
			_ball(_tuft, Vector3(-0.1, 0.38, 0.0), Vector3(0.05, 0.05, 0.05), Color("#F5F7FC"))
		"band":
			var band := MeshInstance3D.new()
			var bm := TorusMesh.new()
			bm.inner_radius = 0.44
			bm.outer_radius = 0.53
			band.mesh = bm
			band.position = Vector3(0.0, 0.86, 0.0)
			band.rotation_degrees = Vector3(12.0, 0.0, 0.0)
			var bmat := StandardMaterial3D.new()
			bmat.albedo_color = Color("#E0392E")
			band.set_surface_override_material(0, bmat)
			_core.add_child(band)

## Kostüm tint'i: gövdeyi + türetilmiş göbeği yeniden boyar (kostüm sisteminin görsel yüzü).
## Perk'ten bağımsız, istendiği kadar çağrılabilir (materyal zaten mesh-başına override).
func set_body_tint(c: Color) -> void:
	if _body == null:
		return
	# TÜRDEN BAĞIMSIZ: gövde stilize edilmiş olabilir (bkz. `stylize.gd`
	# renk_yaz notu). `as StandardMaterial3D` yazsaydık kostüm değişimi
	# stilize edilmiş bir gövdede SESSİZCE hiçbir şey yapmazdı.
	STYLIZE.renk_yaz(_body.get_surface_override_material(0), c)
	for ch in _body.get_children():          # göbek = gövdenin ilk mesh çocuğu (build sırası)
		if ch is MeshInstance3D:
			STYLIZE.renk_yaz((ch as MeshInstance3D).get_surface_override_material(0),
				c.lightened(0.45))
			break

func _ball(parent: Node, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 16
	sm.rings = 8
	mi.mesh = sm
	mi.position = pos
	mi.scale = size * 2.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.55
	mi.set_surface_override_material(0, mat)
	parent.add_child(mi)
	return mi

var _punch_tw: Tween

## One-shot jab (Bash brawling): lunge + right-hand thrust. Safe to spam.
func punch() -> void:
	if _punch_tw and _punch_tw.is_valid():
		_punch_tw.kill()
	_punch_tw = create_tween()
	# ── EĞRİ VE SÜRE HAREKET ÖLÇEĞİNDEN ────────────────────────────────────
	# Dört satırın yalnız BİRİ eğri kuruyordu. Gövde dönüşü ve her iki dönüş
	# hareketi `set_trans` çağırmıyordu; Godot bunu sessizce TRANS_LINEAR
	# yapar. Doğrusal yumruk sabit hızla çıkar, sabit hızla döner ve darbe
	# hissi vermez — dört oyunda da aynı kod duruyordu.
	_punch_tw.tween_property(_hand_r, "position:z", -0.58, Hareket.sure("vurus")) \
		.set_trans(Hareket.gecis("vurus")).set_ease(Hareket.yumusama("vurus"))
	_punch_tw.parallel().tween_property(_core, "rotation:y", -0.35, Hareket.sure("vurus")) \
		.set_trans(Hareket.gecis("vurus")).set_ease(Hareket.yumusama("vurus"))
	_punch_tw.tween_property(_hand_r, "position:z", 0.0, Hareket.sure("toparlanma")) \
		.set_trans(Hareket.gecis("toparlanma")).set_ease(Hareket.yumusama("toparlanma"))
	_punch_tw.parallel().tween_property(_core, "rotation:y", 0.0, Hareket.sure("toparlanma")) \
		.set_trans(Hareket.gecis("toparlanma")).set_ease(Hareket.yumusama("toparlanma"))

func set_state(s: String) -> void:
	if state == "down":
		return # face-plants are final until respawn (use force_state to revive)
	if s == "idle" and not state.begins_with("idle"):
		_idle_t = 0.0
		_idle_variant = "idle"
	state = s

func force_state(s: String) -> void:
	state = s

## Geçici durum: süre bitince öncekine döner (bonk/wave/nod/shake için).
func one_shot(s: String, dur := 0.7) -> void:
	if _oneshot_t <= 0.0:
		_oneshot_prev = state
	_oneshot_t = dur
	state = s

## v3 durum makinesi + otomatik katmanlar (kırpma, canlı-bekleme, one-shot dönüşü).
func _process(delta: float) -> void:
	_t += delta * speed_scale
	_tick_blink(delta)
	if _oneshot_t > 0.0:
		_oneshot_t -= delta
		if _oneshot_t <= 0.0 and state != "down":
			state = _oneshot_prev
	# CANLI-BEKLEME: idle'dayken rig arada bir kendine varyasyon seçer
	if state.begins_with("idle"):
		_idle_t += delta
		if _idle_t > randf_range(2.6, 4.2):
			_idle_t = 0.0
			_idle_variant = ["idle", "idle_look", "idle_bounce", "idle_ear",
				"idle_stretch", "idle_yawn"][randi() % 6]
			state = _idle_variant
	match state:
		"run", "run_fast":
			var fast := state == "run_fast"
			var f := _t * (13.0 if fast else 11.0)
			var hop := absf(sin(f))
			_core.position.y = hop * (0.18 if fast else 0.14)
			var squash := 1.0 - (1.0 - hop) * 0.16
			_core.scale = Vector3(1.0 + (1.0 - squash) * 0.7, squash, 1.0 + (1.0 - squash) * 0.7)
			_core.rotation.x = -0.12 if fast else 0.0
			if _hand_l:
				_hand_l.position.z = sin(f) * (0.22 if fast else 0.16)
				_hand_r.position.z = -sin(f) * (0.22 if fast else 0.16)
			for i in _feet.size():
				(_feet[i] as Node3D).position.z = sin(f + PI * float(i)) * 0.16
				(_feet[i] as Node3D).position.y = 0.08 + maxf(0.0, sin(f + PI * float(i))) * 0.07
			if _tuft:
				_tuft.rotation.z = sin(f) * 0.14
				_tuft.rotation.x = -hop * 0.22 - (0.3 if fast else 0.0)
		"jump":
			_core.position.y = lerpf(_core.position.y, 0.1, 0.3)
			_core.scale = _core.scale.lerp(Vector3(0.86, 1.2, 0.86), 0.3)
			if _tuft:
				_tuft.rotation.x = lerpf(_tuft.rotation.x, 0.5, 0.25)
		"fall":
			_core.scale = _core.scale.lerp(Vector3(1.08, 0.9, 1.08), 0.25)
			if _hand_l:
				_hand_l.position.y = lerpf(_hand_l.position.y, 0.85, 0.3)
				_hand_r.position.y = lerpf(_hand_r.position.y, 0.85, 0.3)
			if _tuft:
				_tuft.rotation.x = lerpf(_tuft.rotation.x, -0.6, 0.3)
		"idle":
			var b := sin(_t * 2.4) * 0.03
			_core.scale = Vector3(1.0 - b, 1.0 + b, 1.0 - b)
			_core.position.y = 0.0
			_core.rotation = _core.rotation.lerp(Vector3.ZERO, 0.15)
			_reset_hands(0.12)
		"idle_look":
			_core.rotation.y = sin(_t * 1.1) * 0.55
			for pp in _pupils:
				(pp as Node3D).position.x = signf((pp as Node3D).position.x) * 0.17 + sin(_t * 1.1) * 0.035
		"idle_bounce":
			var hb := absf(sin(_t * 6.0))
			_core.position.y = hb * 0.1
			_core.scale = Vector3(1.0 + (1.0 - hb) * 0.1, 1.0 - (1.0 - hb) * 0.1, 1.0)
		"idle_ear":
			if _tuft:
				_tuft.rotation.z = sin(_t * 16.0) * 0.4 * maxf(0.0, 1.0 - _idle_t * 1.6)
		"idle_stretch":
			var st := sin(minf(_idle_t * 2.4, PI))
			_core.scale = Vector3(1.0 - st * 0.08, 1.0 + st * 0.14, 1.0 - st * 0.08)
			if _hand_l:
				_hand_l.position.y = 0.52 + st * 0.3
				_hand_r.position.y = 0.52 + st * 0.3
		"idle_yawn":
			var yw := sin(minf(_idle_t * 2.0, PI))
			_core.scale = Vector3(1.0 + yw * 0.06, 1.0 - yw * 0.1, 1.0 + yw * 0.06)
			_set_lids(1.0 - yw)   # esnerken gözler süzülür
		"cheer":
			var ch := absf(sin(_t * 7.0))
			_core.position.y = ch * 0.2
			if _hand_l:
				_hand_l.position.y = 0.75 + ch * 0.12
				_hand_r.position.y = 0.75 + ch * 0.12
		"cheer_spin":
			_core.rotation.y += delta * 9.0
			_core.position.y = absf(sin(_t * 7.0)) * 0.16
		"cheer_dance":
			_core.rotation.z = sin(_t * 6.0) * 0.22
			_core.position.y = absf(sin(_t * 6.0)) * 0.1
			if _hand_l:
				_hand_l.position.y = 0.52 + maxf(0.0, sin(_t * 6.0)) * 0.3
				_hand_r.position.y = 0.52 + maxf(0.0, -sin(_t * 6.0)) * 0.3
		"sad":
			_core.scale = _core.scale.lerp(Vector3(1.05, 0.92, 1.05), 0.1)
			_core.rotation.x = lerpf(_core.rotation.x, 0.16, 0.1)
			if _tuft:
				_tuft.rotation.x = lerpf(_tuft.rotation.x, 0.9, 0.1)   # anten sarkar
			_set_lids(0.55)
		"down":
			_core.rotation.x = lerpf(_core.rotation.x, -PI * 0.42, 0.2)
			_core.position.y = lerpf(_core.position.y, -0.2, 0.2)
			_core.scale = _core.scale.lerp(Vector3(1.15, 0.7, 1.15), 0.2)
		"wave":
			if _hand_r:
				_hand_r.position.y = 0.85
				_hand_r.position.x = 0.42 + sin(_t * 10.0) * 0.1
		"nod":
			_core.rotation.x = sin(_t * 8.0) * 0.18
		"shake":
			_core.rotation.y = sin(_t * 9.0) * 0.3
		"sit":
			_core.position.y = lerpf(_core.position.y, -0.16, 0.2)
			_core.scale = _core.scale.lerp(Vector3(1.1, 0.82, 1.1), 0.2)
			for ft in _feet:
				(ft as Node3D).position.z = lerpf((ft as Node3D).position.z, -0.22, 0.2)
		"sleep":
			var br := sin(_t * 1.2) * 0.04
			_core.rotation.z = lerpf(_core.rotation.z, 0.5, 0.08)
			_core.position.y = lerpf(_core.position.y, -0.1, 0.08)
			_core.scale = Vector3(1.0 - br, 1.0 + br, 1.0 - br)
			_set_lids(0.08)
		"bonk":
			_core.rotation.z = sin(_t * 20.0) * 0.25 * minf(_oneshot_t * 2.0, 1.0)
			_set_lids(0.3)
			if _tuft:
				_tuft.rotation.z = sin(_t * 24.0) * 0.6

func _reset_hands(w: float) -> void:
	if _hand_l == null:
		return
	_hand_l.position = _hand_l.position.lerp(Vector3(-0.50, 0.52, 0.0), w)
	_hand_r.position = _hand_r.position.lerp(Vector3(0.50, 0.52, 0.0), w)

## Göz kapağı hilesi: göz beyazı dikeyde kısılır (0 = kapalı, 1 = açık).
func _set_lids(open_amt: float) -> void:
	for e in _eyes:
		(e as Node3D).scale.y = 0.29 * maxf(open_amt, 0.05)

## OTOMATİK KIRPMA: 2-5 sn'de bir, 0.12 sn'lik yumuşak kapan-aç (her durumda).
func _tick_blink(delta: float) -> void:
	if state in ["sleep", "idle_yawn", "sad", "bonk", "down"]:
		return   # bu durumlar kapakları kendisi yönetir
	_blink_t -= delta
	if _blink_t <= 0.0:
		_blink_t = randf_range(2.0, 5.0)
		_blink_phase = 0.12
	if _blink_phase > 0.0:
		_blink_phase -= delta
		var k := absf(sin(_blink_phase / 0.12 * PI))
		_set_lids(1.0 - k)
	else:
		_set_lids(1.0)

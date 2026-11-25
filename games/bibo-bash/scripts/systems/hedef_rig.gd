extends Node3D

const STYLIZE := preload("res://addons/umuty_engine/scripts/stylize.gd")
## YIKIM HEDEFİ RİG'İ — insan olmayan, abartılı, vurulmak için yapılmış figürler.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — MAĞAZA RİSKİ VE MİZAHIN KENDİSİ
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLEN DURUM: `npc_actor.gd` **bütün** NPC'lere insan rig'i takıyordu
## (11 gerçekçi insan modelinden rastgele biri). `npc_bystander` arketipinin
## kendi tanımı şöyleydi:
##
##     "One hit knocks it flying ... awards base HYPE ... The soft filler
##      crowd that makes the block feel alive and gives easy early combo fuel."
##
## Yani oyun, savunmasız bir insana vurmayı **ödüllendiriyordu**
## (`cosmetics.json`: `per_bop: 20`). İki ayrı sorun:
##
## 1. **MİZAH ÖLÜYOR.** McGraw & Warren'ın iyicil-ihlal kuramı: bir şey komik
##    olabilmek için hem ihlal hem ZARARSIZ olmalı. Gerçekçi çizilmiş bir
##    insanın acı çekmesi ihlali "iyicil" olmaktan çıkarır; oyuncu güler değil,
##    rahatsız olur. Goat Simulator'ın kurbanları bilerek kukla gibidir.
## 2. **DERECELENDİRME RİSKİ.** Mağaza kurulları "gerçekçi insana yönelik
##    ödüllendirilmiş şiddeti" yaş sınırını yükselten bir etken sayar.
##
## Çözüm (plan §6.4): gerçekçi yaya yerine **açıkça cansız** hedefler.
## Robot manken · balon adam · şişme reklam figürü · kâğıt kukla.
## Hepsi bir bakışta "bu bir nesne" diyor; savrulunca komik oluyor.
##
## ═══════════════════════════════════════════════════════════════════════════
## NOT — `class_name` KULLANILMIYOR, BİLEREK
## ═══════════════════════════════════════════════════════════════════════════
##
## Bu dosya editör dışında yaratıldı. Godot `class_name`leri yalnız proje
## taranırken `global_script_class_cache.cfg`'ye yazar; kayıt olmadan
## `HedefRig.new()` çözülemez ve BAĞIMLI TÜM BETİKLER derlenmez.
## Depoda bu tuzak daha önce yaşandı (`night-hunt/touch_controls.gd`) ve
## burada da ilk koşuda tekrarladı:
##     Compile Error: Identifier not found: HedefRig  (hedef_rig.gd:51)
##     Failed to compile depended scripts             (npc_actor.gd:0)
## `preload()` bu tuzağa hiç düşmez ve taşınabilirdir.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN PROSEDÜREL
## ═══════════════════════════════════════════════════════════════════════════
##
## Dört hedef için hazır model aramak yerine ilkelden kuruluyor: depoda
## `bibo_rig.gd` ve `bibo_art.gd` zaten bu yolu kullanıyor. Kazanç üç katlı —
## indirilecek varlık yok, her hedef `varyant.gd` ile ton ekseninde
## çoğaltılabilir, ve silüetler kasten abartılı tutulabiliyor (gerçekçi bir
## modelde bu ayar yoktur).

const TURLER := ["robot", "balon", "sisme", "kukla"]

var _govde: MeshInstance3D
var _kafa: MeshInstance3D
var _sallanma := 0.0
var tur := "robot"


## `human_rig.gd::attach` ile AYNI imza — çağıran taraf tek satırda değişsin
## diye. Farklı imza vermek geçişi zorlaştırır ve eski çağrı gözden kaçardı.
static func attach(parent: Node3D, hedef_turu := "robot", rig_scale := 1.0) -> Node3D:
	var r = (load("res://scripts/systems/hedef_rig.gd") as GDScript).new()
	r.scale = Vector3.ONE * rig_scale
	r.tur = hedef_turu if TURLER.has(hedef_turu) else "robot"
	parent.add_child(r)
	r._kur()
	return r


## `HumanRig` ile arayüz uyumu. Prosedürel rig'in AnimationPlayer'ı yok;
## null dönmek çağıran tarafta null denetimi zaten var olduğu için güvenli.
func player() -> AnimationPlayer:
	return null


## ── DURUM ARAYÜZÜ — `HumanRig` İLE TAM UYUM ───────────────────────────────
##
## İlk sürümde yöntem adı `durum()` diye TAHMİN edilmişti; gerçek ad
## `set_state()` imiş. Sonuç ekranda şöyle göründü:
##     Nonexistent function 'set_state' in base 'Node3D (hedef_rig.gd)'
## Oyun çökmedi ama her karede hata bastı ve smoke testi düştü.
##
## Ders: yerine geçen bir sınıf, yerine geçtiği sınıfın arayüzünün TAMAMINI
## karşılamalı — bir kısmını karşılamak "çalışıyor gibi" görünüp ilk gerçek
## çağrıda kırılır. Aşağıdaki beş yöntem `human_rig.gd`'nin genel arayüzüdür.
##
## Prosedürel rig'in iskelet animasyonu yok; durum GÖRSEL olarak karşılanıyor:
## vurulan figür yere yatar, koşan daha hızlı sallanır. Sessizce yutmak
## yerine gerçek bir tepki vermek, rig'i "eksik" olmaktan çıkarır.
var _durum := "idle"

func set_state(s: String) -> void:
	if _durum == s:
		return
	_durum = s
	# YIĞILMA: "down" durumunda figür yere yatar. Bu, insan rig'inin
	# "komik yığılma" klibinin prosedürel karşılığı.
	rotation.x = deg_to_rad(-82.0) if s == "down" else 0.0


func force_state(s: String) -> void:
	_durum = ""
	set_state(s)


func one_shot(s: String, _dur := 0.7) -> void:
	set_state(s)


func punch() -> void:
	# Kısa bir öne savrulma — hedefler yumruk atmaz ama arayüz eksik kalmasın.
	rotation.x = deg_to_rad(-12.0)


func set_body_tint(c: Color) -> void:
	# Arketip rengi gövdeye işler: `tint_hex` verisi böylece görünür olur.
	if _govde == null:
		return
	# TÜRDEN BAĞIMSIZ oku-karıştır-yaz: gövde stilize edilmiş olabilir.
	var m := _govde.get_surface_override_material(0)
	if m != null:
		STYLIZE.renk_yaz(m, STYLIZE.renk_oku(m).lerp(c, 0.45))


func _kur() -> void:
	match tur:
		"balon":   _balon()
		"sisme":   _sisme()
		"kukla":   _kukla()
		_:         _robot()


## ROBOT MANKEN — köşeli, mafsallı, boyalı metal. Vurulunca "tak" der.
func _robot() -> void:
	var g := _parca(BoxMesh.new(), Vector3(0.0, 0.55, 0.0),
		Color("#9AA6B2"), Vector3(0.52, 0.9, 0.34))
	_govde = g
	(g.get_surface_override_material(0) as StandardMaterial3D).metallic = 0.6
	(g.get_surface_override_material(0) as StandardMaterial3D).roughness = 0.35
	_kafa = _parca(BoxMesh.new(), Vector3(0.0, 1.18, 0.0),
		Color("#C3CEDA"), Vector3(0.34, 0.30, 0.30))
	# Tek göz şeridi: yüz İFADESİ yok — ifadesizlik "bu bir nesne" der.
	var goz := _parca(BoxMesh.new(), Vector3(0.0, 1.20, 0.17),
		Color("#FF6B57"), Vector3(0.24, 0.06, 0.02))
	goz.get_surface_override_material(0).emission_enabled = true
	goz.get_surface_override_material(0).emission = Color("#FF6B57")
	for yan in [-1.0, 1.0]:
		_parca(CylinderMesh.new(), Vector3(0.34 * yan, 0.62, 0.0),
			Color("#7E8A96"), Vector3(0.13, 0.62, 0.13))
		_parca(CylinderMesh.new(), Vector3(0.16 * yan, 0.06, 0.0),
			Color("#7E8A96"), Vector3(0.15, 0.5, 0.15))


## BALON ADAM — şişkin, parlak, hafif. Vurulunca zıplar.
func _balon() -> void:
	_govde = _parca(SphereMesh.new(), Vector3(0.0, 0.62, 0.0),
		Color("#FF6BC8"), Vector3(0.62, 0.78, 0.62))
	var m := _govde.get_surface_override_material(0) as StandardMaterial3D
	m.roughness = 0.18
	m.metallic = 0.05
	_kafa = _parca(SphereMesh.new(), Vector3(0.0, 1.24, 0.0),
		Color("#FF8ED8"), Vector3(0.4, 0.4, 0.4))
	# İp: balon olduğunu tek bakışta söyler.
	_parca(CylinderMesh.new(), Vector3(0.0, 0.12, 0.0),
		Color("#FFE2A8"), Vector3(0.03, 0.3, 0.03))


## ŞİŞME REKLAM FİGÜRÜ — uzun, ince, dalgalanan. Otopark figürü.
func _sisme() -> void:
	_govde = _parca(CylinderMesh.new(), Vector3(0.0, 0.9, 0.0),
		Color("#FFC857"), Vector3(0.3, 1.5, 0.3))
	_kafa = _parca(SphereMesh.new(), Vector3(0.0, 1.78, 0.0),
		Color("#FFD98A"), Vector3(0.34, 0.34, 0.34))
	for yan in [-1.0, 1.0]:
		var kol := _parca(CylinderMesh.new(), Vector3(0.26 * yan, 1.35, 0.0),
			Color("#FFC857"), Vector3(0.11, 0.62, 0.11))
		kol.rotation_degrees.z = 26.0 * yan
	_parca(CylinderMesh.new(), Vector3(0.0, 0.06, 0.0),
		Color("#6E7B87"), Vector3(0.44, 0.1, 0.44))


## KÂĞIT KUKLA — düz levhalar. En açık biçimde "bu gerçek değil" diyen tür.
func _kukla() -> void:
	_govde = _parca(BoxMesh.new(), Vector3(0.0, 0.62, 0.0),
		Color("#E8D8B8"), Vector3(0.5, 0.92, 0.06))
	_kafa = _parca(BoxMesh.new(), Vector3(0.0, 1.22, 0.0),
		Color("#F2E6CC"), Vector3(0.34, 0.34, 0.06))
	for yan in [-1.0, 1.0]:
		var kol2 := _parca(BoxMesh.new(), Vector3(0.36 * yan, 0.72, 0.0),
			Color("#E8D8B8"), Vector3(0.24, 0.09, 0.05))
		kol2.rotation_degrees.z = -18.0 * yan
	# Çubuk: kuklayı tutan sopa.
	_parca(CylinderMesh.new(), Vector3(0.0, 0.3, -0.1),
		Color("#8A6A42"), Vector3(0.04, 0.7, 0.04))


func _parca(mesh: Mesh, konum: Vector3, renk: Color, olcek: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = konum
	mi.scale = olcek
	var m := StandardMaterial3D.new()
	m.albedo_color = renk
	# ── KENAR IŞIĞI: KARAKTERLER DEĞER SİSTEMİNİ TAMAMEN ATLIYORDU ───────
	#
	# Oyunun içinden sonda çekildi (2026-10-02): karakter yüzeylerinin
	# 70'inin 57'si kenar ışığı ALMIYORDU; proplarda 206 yüzeyin 97'si
	# alıyor. Sebep bu fonksiyondu — her NPC parçası çıplak bir
	# `StandardMaterial3D` ile kuruluyor (albedo + roughness, başka hiçbir
	# şey) ve `VS.apply` bu dosyada HİÇ çağrılmıyordu.
	#
	# `value_scale.gd`'nin kendi notu: "KENAR IŞIĞI nesnenin siluetini arka
	# plandan ayırır; ticari mobil oyunlarda kahraman öğelerin okunmasını
	# sağlayan en ucuz ve en etkili numara budur." Oyuncunun gözüyle TAKİP
	# ETTİĞİ şey karakterlerdir; o numaradan mahrum kalan tek sınıf onlardı.
	#
	# BANT UYGULAMAK DENENDİ VE ÖLÇÜLEREK REDDEDİLDİ — kontrastı BOZUYOR:
	#     dokunulmamış          6/23 eşik altı · ortanca 3,98
	#     VS KAHRAMAN 0,30      9/23            · ortanca 3,88   ✗
	#     VS KAHRAMAN 0,60      8/22            · ortanca 4,01   ✗
	#     yalnız kenar ışığı    5/22            · ortanca 4,01   ← seçildi
	# Bandın değeri karakterleri zemine YAKLAŞTIRIYOR; ayrımı sağlayan şey
	# değer değil siluet. Bu yüzden değere dokunulmuyor, yalnız kenar
	# ekleniyor — NPC kimlik rengi de böylece hiç değişmiyor.
	#
	# DÜRÜST SINIR: bu ölçüm karesinde tek görünür karakter var, bu yüzden
	# kare farkı yalnız %0,1 piksel. Kazanç KALABALIK karelerde (dalga
	# anları, kaçışan NPC'ler) çıkar; orası henüz ölçülmedi.
	m.rim_enabled = true
	m.rim = 0.35
	m.rim_tint = 0.4
	m.roughness = 0.7
	mi.set_surface_override_material(0, m)
	add_child(mi)
	return mi


## Hafif sallanma — cansız ama HAREKETSİZ değil. Tamamen kıpırtısız bir figür
## sahne dekoru gibi okunur ve oyuncu ona vurmayı düşünmez.
func _process(delta: float) -> void:
	if _durum == "down":
		return                    # yığılmış figür sallanmaz
	_sallanma += delta * (2.4 if tur == "sisme" else 1.1)
	if _durum == "run_fast":
		_sallanma += delta * 1.8  # koşan daha hızlı sallanır
	var genlik := 0.09 if tur == "sisme" else 0.035
	if _govde:
		_govde.rotation.z = sin(_sallanma) * genlik
	if _kafa:
		_kafa.rotation.z = sin(_sallanma + 0.6) * genlik * 1.3

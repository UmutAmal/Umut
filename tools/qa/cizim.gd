extends SceneTree
## ÇİZİM ÇAĞRISI KOMPOZİSYON SONDASI — bütçe neden aşılıyor, NEREDE.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — "500 çizim çağrısı" bir sayı, teşhis değil
## ═══════════════════════════════════════════════════════════════════════════
##
## `perf.py` bütçenin aşıldığını söylüyor (beş 3B oyunun beşinde de aşılıyor)
## ama nereye bakılacağını söylemiyor. Elle tahmin etmek pahalıya mal oldu:
## bibo-market'te "karakterler yarısını yiyor" diye başladım, sayım GİZLİ
## mesh'leri de saydığı için yanlıştı — insan rig'i 48 mesh'lik GLB'yi
## örnekleyip 5-7'sini gösteriyor, gizli mesh çizim çağrısı üretmez.
##
## Bu sonda GÖRÜNÜR mesh'leri sayar ve aynı (ağ + malzeme) çiftini paylaşan
## KÜMELERİ bulur. Küme, toplu çizime (MultiMesh) aday demektir.
##
## ═══════════════════════════════════════════════════════════════════════════
## UYARI — TOPLU ÇİZİM BEDAVA DEĞİL (ölçüldü, 2026-09-28)
## ═══════════════════════════════════════════════════════════════════════════
##
## bibo-market'in 49 tahta karosu MultiMesh'e alındı: çizim 498 → 404, kare
## 16,7 → 13,8 ms. GERİ ALINDI. `tools/qa/figureground.py` ölçtü: figür/zemin
## eşiğini geçemeyen figür sayısı 5/16'dan **16/16'ya** fırladı (en düşük
## 1,11:1). Sebep, bu motor yapılandırmasında ışık listesinin NESNE başına
## olması: 49 ayrı karo yerine tek nesne olunca hepsi aynı ışık takımını alır
## ve tahta açılır — kodun yıllar önce ölçümle kaldırdığı "ışık havuzu"
## kusurunun toplu-çizimden gelen hâli.
##
## Bu yüzden sonda her kümenin yanına IŞIK RİSKİ yazar: küme ışık alan
## (unshaded olmayan, yayıcı olmayan) yüzeylerden oluşuyorsa birleştirmek
## aydınlatmayı değiştirebilir ve `figureground.py` ile DOĞRULANMADAN
## birleştirilmemelidir. Işık almayan kümeler (unshaded/emissive) güvenlidir —
## jeneratör şarj çubuğu öyleydi ve 40 → 4 çizimle sorunsuz indi.

var _f := 0
var _gecerli := false


func _initialize() -> void:
	seed(12345)   # tohum sahne kurulmadan ÖNCE (perf.gd tuzak 2)
	root.add_child(load(ProjectSettings.get_setting("application/run/main_scene")).instantiate())


## ── MENÜ DOĞRULAMASI — DURAKLAMA DENETİMİ ALTI OYUNDA KORUMUYOR ──────────
##
## Bu araç `qa_play()` çağırıyor ama sonucu doğrulamıyordu. Tek koruma
## `get_tree().paused` denetimiydi ve o YALNIZ menüde ağacı durduran
## oyunlarda çalışır. Ölçüldü (2026-10-11): sekiz oyunun yalnız İKİSİ
## (bibo-bash, bibo-market) `pause_on_menu: true`. Kalan altısında menüde
## kalmak duraklama denetiminden GEÇER ve araç menüyü ölçer.
##
## `GameShell.qa_play()` `hide_menu()` çağırdığı için menünün görünürlüğü
## doğrudan ve oyundan bağımsız sinyaldir. Kusurun gerçek bir araçta
## yaşandığı ölçüldü: `ortusme.gd` 8 oyunun 6'sında menüyü ölçüyordu
## (bkz. KALAN_ISLER 0z-oo).
var _kabuk: Node = null


func _menude_mi() -> bool:
	if _kabuk == null or not is_instance_valid(_kabuk):
		return false
	var mn = _kabuk.get("_menu")
	if mn is Control:
		return (mn as Control).is_visible_in_tree()
	return false


func _process(_d: float) -> bool:
	_f += 1
	if _f == 10:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				_kabuk = n
				# QA_NO_PLAY: nöbetçinin karşı sınaması.
				if OS.get_environment("QA_NO_PLAY") == "":
					n.call("qa_play")
				break
	if _f == 149:
		# MENÜDE Mİ? Duraklama denetimi yalnız `pause_on_menu: true` olan
		# iki oyunda korur; kalan altısında menü ağacı durdurmaz.
		if _menude_mi():
			print("[CIZIM] GECERSIZ: menude kalindi — oynanis baslamadi")
			quit(1)
			return true
		if root.get_tree().paused:
			print("[CIZIM] GECERSIZ: agac duraklatilmis — menude takilmis")
			quit()
			return true
		var cagri := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		if cagri < 8:
			print("[CIZIM] GECERSIZ: cizim cagrisi %d — sahne kurulmamis" % cagri)
			quit()
			return true
		_gecerli = true
	# ── ATTRIBUTION: 3B / 2B / GÖLGE AYRI AYRI ÖLÇÜLÜR ────────────────────
	# Üç hipotez (gölge geçişi · ışık sayısı · gölge kipi) sırayla denendi ve
	# ÜÇÜ DE çizim çağrısını hiç değiştirmedi. Tahmin etmeyi bırakıp motora
	# doğrudan sordurmak gerekti: aynı sahnede katmanları tek tek gizleyip
	# farka bakmak, hangi katmanın kaç çağrı yediğini KESİN söyler.
	if _f == 200:
		_olcum["hepsi"] = _cagri()
		_katman_gizle(true, false)      # 2B gizli → yalnız 3B
	if _f == 220:
		_olcum["yalniz_3b"] = _cagri()
		_katman_gizle(false, true)      # 3B gizli → yalnız 2B
	if _f == 240:
		_olcum["yalniz_2b"] = _cagri()
		_katman_gizle(false, false)     # her şey geri
	if _f == 250:
		# GL Compatibility'de ilk ışıktan sonraki her ışık nesne başına EK
		# GEÇİŞ demek. Hipotez buysa, omni/spot ışıkları kapatınca çizim
		# belirgin düşmeli. Ölçmeden iddia edilmez.
		_olcum["isik_sayisi"] = _isiklari_gizle()
	if _f == 270:
		_olcum["yalniz_gunes"] = _cagri()
		for n in _isik_gizli:
			if is_instance_valid(n):
				(n as Node3D).visible = true
		_isik_gizli.clear()
	if _f == 272:
		# AYNI KOŞU İÇİNDE gölge sınaması. Ayrı koşuda `shadow_enabled=false`
		# denenmişti ve çizim hiç değişmemişti; ayrı koşular arasında başka
		# bir şeyin değiştiği ihtimalini elemek için aynı karede ölçülür.
		# ÖZGÜN DEĞER HATIRLANIR. İlk sürüm geri yüklerken hepsini `true`
		# yapıyordu; dolgu ışığının gölgesi ASLINDA kapalıydı ve açılınca
		# sondanın kendi son ölçümü 398 yerine 733 çıkıyordu. Bir ayarı
		# geçici değiştiren kod, onu SABİTE değil ÖNCEKİ DEĞERİNE döndürür.
		_golge_eski.clear()
		for n in root.find_children("*", "DirectionalLight3D", true, false):
			var dl := n as DirectionalLight3D
			_golge_eski.append([dl, dl.shadow_enabled])
			dl.shadow_enabled = false
	if _f == 276:
		_olcum["golgesiz"] = _cagri()
		for e in _golge_eski:
			var dl2 := e[0] as DirectionalLight3D
			if is_instance_valid(dl2):
				dl2.shadow_enabled = bool(e[1])
		_golge_eski.clear()
	if _f == 280:
		# Sayımın KENDİSİNİ sına: tüm mesh'ler gizlenince kalan çağrı,
		# mesh olmayan her şeyin (gök, parçacık, 2B, motor iç geçişleri)
		# toplamıdır. Sayımla motor arasındaki farkı burası açıklar.
		for n in root.find_children("*", "MeshInstance3D", true, false):
			if (n as Node3D).visible:
				(n as Node3D).visible = false
				_mesh_gizli.append(n)
	if _f == 285:
		_olcum["meshsiz"] = _cagri()
		_olcum["mesh_adet"] = _mesh_gizli.size()
		for n in _mesh_gizli:
			if is_instance_valid(n):
				(n as Node3D).visible = true
		_mesh_gizli.clear()
	if _f == 290:
		if _gecerli:
			print("[CIZIM] attribution hepsi=%d yalniz3b=%d yalniz2b=%d yalniz_gunes=%d omni=%d"
				% [int(_olcum.get("hepsi", 0)), int(_olcum.get("yalniz_3b", 0)),
				   int(_olcum.get("yalniz_2b", 0)),
				   int(_olcum.get("yalniz_gunes", 0)),
				   int(_olcum.get("isik_sayisi", 0))])
			print("[CIZIM] golgesiz=%d" % int(_olcum.get("golgesiz", 0)))
			print("[CIZIM] meshsiz=%d gizlenen_mesh=%d"
				% [int(_olcum.get("meshsiz", 0)), int(_olcum.get("mesh_adet", 0))])
			_rapor()
		quit()
		return true
	return false


var _olcum: Dictionary = {}

func _cagri() -> int:
	return int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))


## Katmanları gizler. `_saklanan` ile geri açılır — görünürlüğü körlemesine
## true yapmak, zaten gizli olan düğümleri (menü perdesi gibi) AÇARDI.
var _saklanan: Array[Node] = []
var _isik_gizli: Array[Node] = []
var _mesh_gizli: Array[Node] = []
var _golge_eski: Array = []


## Yönlü ışık DIŞINDAKİ tüm ışıkları gizler, sayısını döndürür.
func _isiklari_gizle() -> int:
	_isik_gizli.clear()
	for n in root.find_children("*", "Light3D", true, false):
		if n is DirectionalLight3D:
			continue
		if (n as Node3D).visible:
			(n as Node3D).visible = false
			_isik_gizli.append(n)
	return _isik_gizli.size()

func _katman_gizle(gizle_2b: bool, gizle_3b: bool) -> void:
	for n in _saklanan:
		if is_instance_valid(n):
			n.set("visible", true)
	_saklanan.clear()
	if gizle_2b:
		for n in root.find_children("*", "CanvasLayer", true, false):
			if (n as CanvasLayer).visible:
				(n as CanvasLayer).visible = false
				_saklanan.append(n)
		for n in root.find_children("*", "CanvasItem", true, false):
			if (n as CanvasItem).visible and not (n.get_parent() is CanvasItem):
				(n as CanvasItem).visible = false
				_saklanan.append(n)
	if gizle_3b:
		for n in root.find_children("*", "Node3D", true, false):
			if n.get_parent() == root or (n.get_parent() != null
					and not (n.get_parent() is Node3D)):
				if (n as Node3D).visible:
					(n as Node3D).visible = false
					_saklanan.append(n)


## Bir düğümün GERÇEKTEN çizilip çizilmediği: kendisi ve tüm ataları görünür
## olmalı. `visible` tek başına yetmez — gizli bir atanın altındaki görünür
## düğüm çizilmez ve onu saymak sayımı şişirir (bu hata bir kez yapıldı).
func _cizilir(n: Node) -> bool:
	var p: Node = n
	while p != null and p != root:
		if p is Node3D and not (p as Node3D).visible:
			return false
		if p is CanvasItem and not (p as CanvasItem).visible:
			return false
		p = p.get_parent()
	return true


func _mal_kimlik(mi: GeometryInstance3D, yuzey: int) -> String:
	var m: Material = null
	if mi.material_override != null:
		m = mi.material_override
	elif mi is MeshInstance3D:
		m = (mi as MeshInstance3D).get_active_material(yuzey)
	if m == null:
		return "yok"
	# Kaynak yolu varsa paylaşılan malzemedir; yoksa kodda üretilmiştir ve
	# ayırt etmek için içeriğinden bir imza çıkarılır.
	if m.resource_path != "":
		return m.resource_path
	var sm := m as StandardMaterial3D
	if sm == null:
		return "shader:%d" % m.get_instance_id()
	return "std:%s|%s|%.2f|%d|%d" % [
		sm.albedo_color.to_html(false),
		sm.emission.to_html(false) if sm.emission_enabled else "-",
		sm.roughness, int(sm.shading_mode), int(sm.transparency)]


## Işık alıyor mu — toplu çizimin aydınlatmayı değiştirme riski buradan.
func _isik_alir(mi: GeometryInstance3D, yuzey: int) -> bool:
	var m: Material = mi.material_override
	if m == null and mi is MeshInstance3D:
		m = (mi as MeshInstance3D).get_active_material(yuzey)
	var sm := m as StandardMaterial3D
	if sm == null:
		return true   # bilinmiyorsa RİSKLİ say
	return int(sm.shading_mode) != int(BaseMaterial3D.SHADING_MODE_UNSHADED)


## ── KAMERA KIRPMASI — ARAÇ BUNSUZ YANILTIYORDU ───────────────────────────
## İlk sürüm ağaç görünürlüğünü sayıyordu ve bibo-bash'te 6897 "görünür"
## yüzey bildirdi; motorun ölçtüğü çizim çağrısı 458'di. Aradaki fark kamera
## kırpması: açık dünyada nesnelerin çoğu kadrajın dışında ve hiç çizilmiyor.
## O sayıyla bakıp "385 kutuyu birleştirelim" demek YANLIŞ olurdu — dahası
## MultiMesh nesne başına kırpmayı da kaldırır, yani kadraj dışındaki her
## örnek çizilmeye başlar ve sonuç KÖTÜLEŞEBİLİR.
func _kamera() -> Camera3D:
	var vp := root.get_viewport()
	if vp != null and vp.get_camera_3d() != null:
		return vp.get_camera_3d()
	for n in root.find_children("*", "Camera3D", true, false):
		if (n as Camera3D).current:
			return n as Camera3D
	return null


## Düzlem normallerinin İÇERİ mi DIŞARI mı baktığı varsayılmaz, KOŞU ANINDA
## belirlenir. İlk sürüm "içeri bakar" varsaydı ve bibo-market'te kadrajdaki
## yüzeyi SIFIR saydı — tahta apaçık ekrandayken. Varsayımı test etmenin
## bedeli iki satır; yanlış varsayımın bedeli tüm ölçümün çöpe gitmesi.
var _icer := 0     # +1 normaller içeri · -1 dışarı · 0 henüz bilinmiyor
var _frustum: Array[Plane] = []

func _frustum_kur(kam: Camera3D) -> void:
	if kam == null:
		return
	_frustum = kam.get_frustum()
	# Görüş ekseninin ortasındaki bir nokta TANIM GEREĞİ frustumun içindedir.
	var ic := kam.global_position \
		- kam.global_transform.basis.z * ((kam.near + kam.far) * 0.5)
	var arti := 0
	var eksi := 0
	for dz in _frustum:
		if dz.distance_to(ic) >= 0.0:
			arti += 1
		else:
			eksi += 1
	_icer = 1 if arti >= eksi else -1


func _kadrajda(kam: Camera3D, gi: GeometryInstance3D) -> bool:
	if kam == null or _frustum.is_empty():
		return true       # kamera yoksa kırpma bilinmiyor: hepsini say
	var aabb := gi.global_transform * gi.get_aabb()
	var p := aabb.position
	var u := aabb.end
	for dz in _frustum:
		var n := dz.normal * float(_icer)
		# İçeri bakan normale göre EN İLERİDEKİ köşe; o da dışarıdaysa kutu
		# tamamen dışarıdadır.
		var en := Vector3(u.x if n.x > 0.0 else p.x,
						  u.y if n.y > 0.0 else p.y,
						  u.z if n.z > 0.0 else p.z)
		if dz.distance_to(en) * float(_icer) < 0.0:
			return false
	return true


func _rapor() -> void:
	var kam := _kamera()
	_frustum_kur(kam)
	var kume: Dictionary = {}       # imza -> {adet, yuzey, gölge, ışık, örnek}
	var multi := 0
	var toplam_yuzey := 0
	var kadraj_disi := 0
	var atlanan: Dictionary = {}
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		if not _cizilir(n):
			continue
		var gi := n as GeometryInstance3D
		if not _kadrajda(kam, gi):
			kadraj_disi += 1
			continue
		if gi is MultiMeshInstance3D:
			multi += 1
			continue
		var mi := gi as MeshInstance3D
		if mi == null or mi.mesh == null:
			# ── SESSİZCE ATLANAN ÇİZİLEBİLİRLER ───────────────────────────
			# İlk sürüm burada `continue` diyordu ve `Label3D`, `Sprite3D`,
			# `GPUParticles3D` gibi `MeshInstance3D` OLMAYAN çizilebilirler
			# sayıma hiç girmiyordu. Sonuç: 3B katman 443 çağrı ölçülürken
			# araç 244 yüzey bildiriyordu ve aradaki 199 fark dört ayrı
			# yanlış hipoteze (gölge, ışık sayısı, gölge kipi, toplu çizim)
			# yol açtı. Sayılmayan şey yok sayılmaz — SINIFIYLA raporlanır.
			var sf := String(gi.get_class())
			atlanan[sf] = int(atlanan.get(sf, 0)) + 1
			continue
		var ys: int = maxi(mi.mesh.get_surface_count(), 1)
		var golge: bool = mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for y in ys:
			toplam_yuzey += 1
			var imza := "%s##%s" % [_ag_imza(mi.mesh, y), _mal_kimlik(mi, y)]
			var k: Dictionary = kume.get(imza, {
				"adet": 0, "golge": 0, "isik": 0, "ad": String(mi.name)})
			k["adet"] = int(k["adet"]) + 1
			k["golge"] = int(k["golge"]) + (1 if golge else 0)
			k["isik"] = int(k["isik"]) + (1 if _isik_alir(mi, y) else 0)
			kume[imza] = k

	var liste: Array = []
	for imza in kume.keys():
		var k: Dictionary = kume[imza]
		liste.append([int(k["adet"]), String(imza), k])
	liste.sort_custom(func(a, b): return int(a[0]) > int(b[0]))

	var cagri := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	# Gölge çizdiren yüzey sayısı: motor sayısıyla arasındaki fark teşhisin
	# kendisidir. Her gölge çizdiren yüzey İKİNCİ bir çizim demek.
	var golgeli_yuzey := 0
	for e3 in liste:
		golgeli_yuzey += int((e3[2] as Dictionary)["golge"])
	print("[CIZIM] golge_cizdiren=%d (yuzey+golge=%d, motor ile fark=%d)"
		% [golgeli_yuzey, toplam_yuzey + golgeli_yuzey,
		   int(_olcum.get("hepsi", cagri)) - (toplam_yuzey + golgeli_yuzey)])
	for sf in atlanan.keys():
		print("[CIZIM] sayilmayan sinif=%s adet=%d" % [String(sf), int(atlanan[sf])])
	# Başlıktaki sayı DENEYLERDEN ÖNCEKİ ölçümdür (`hepsi`). Rapor, katman
	# gizleme denemelerinden SONRA çalışıyor; o andaki anlık sayı sahneyi
	# değil sondanın bıraktığı durumu anlatır.
	var bas_cagri := int(_olcum.get("hepsi", cagri))
	print("[CIZIM] motor=%d yuzey=%d kadraj_disi=%d multimesh=%d kume=%d kamera=%s"
		% [bas_cagri, toplam_yuzey, kadraj_disi, multi, liste.size(),
		   ("var/ic" if _icer > 0 else "var/dis") if kam != null else "YOK"])
	# ── IŞIK ALMAYAN AMA GÖLGE ÇİZDİREN YÜZEYLER ─────────────────────────
	# Unshaded bir yüzey ışığa tepki vermez; ondan düşen gölge fiziksel
	# olarak da tutarsızdır (kendi aydınlanmıyor ama başkasını karartıyor).
	# Bunlar genellikle işaretleyici, gösterge, yayıcı süs. Gölgeyi kapatmak
	# birleştirmeden BAĞIMSIZ ve görsel riski en düşük kazanç: nesne sayısı
	# değişmez, yalnız ikinci geçiş kalkar.
	var bedava := 0
	for e2 in liste:
		var k2: Dictionary = e2[2]
		if int(k2["isik"]) == 0 and int(k2["golge"]) > 0:
			bedava += int(k2["golge"])
	print("[CIZIM] golgesiz_yapilabilir=%d (isik ALMAYAN ama golge cizdiren yuzey)"
		% bedava)
	var kazanc := 0
	for e in liste:
		var adet := int(e[0])
		if adet < 3:
			continue
		var k: Dictionary = e[2]
		var golgeli := int(k["golge"]) > 0
		var isikli := int(k["isik"]) > 0
		# Birleştirme kazancı: adet-1 yüzey, gölge varsa iki katı.
		var kaz := (adet - 1) * (2 if golgeli else 1)
		kazanc += kaz if not isikli else 0
		print("[CIZIM] kume adet=%d kazanc=%d isik=%s golge=%s ornek=%s ag=%s"
			% [adet, kaz, "EVET" if isikli else "hayir",
			   "evet" if golgeli else "hayir", String(k["ad"]),
			   String(e[1]).split("##")[0]])
	print("[CIZIM] guvenli_kazanc=%d (yalnizca isik ALMAYAN kumeler)" % kazanc)


func _ag_imza(m: Mesh, yuzey: int) -> String:
	if m.resource_path != "":
		return m.resource_path + "#%d" % yuzey
	var b := m as BoxMesh
	if b != null:
		return "box:%.2fx%.2fx%.2f" % [b.size.x, b.size.y, b.size.z]
	var s := m as SphereMesh
	if s != null:
		return "sphere:%.2f/%.2f/%d" % [s.radius, s.height, s.radial_segments]
	var c := m as CylinderMesh
	if c != null:
		return "cyl:%.2f/%.2f/%.2f" % [c.top_radius, c.bottom_radius, c.height]
	var t := m as TorusMesh
	if t != null:
		return "torus:%.2f/%.2f" % [t.inner_radius, t.outer_radius]
	var q := m as QuadMesh
	if q != null:
		return "quad:%.2fx%.2f" % [q.size.x, q.size.y]
	return "%s:%d" % [m.get_class(), yuzey]

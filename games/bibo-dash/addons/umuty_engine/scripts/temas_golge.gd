## TEMAS GÖLGESİ — nesneyi zemine oturtan yumuşak disk.
##
## NEDEN VAR
## =========
## Godot'un GL Compatibility render yolunda **`Decal` DESTEKLENMİYOR** ve
## yönlü ışığın gölgesi bu sahnelerde pratikte görünmüyor: bibo-market'te
## ölçüldü, `gölge_orani 0.015` — kadranın %1,5'i. Nesneler zeminin üstünde
## YÜZÜYOR görünüyordu.
##
## Çözüm araştırmanın "en büyük tek kazanç" dediği şey: nesnenin altına
## yumuşak kenarlı, ışık almayan bir disk. Ucuz, her yerde çalışır, ve
## temas hissini gerçek gölgeden daha güvenilir verir.
##
## bibo-market'te 2026-08 civarı yazıldı ve çalıştı; DİĞER ÜÇ 3B OYUNDA YOKTU
## (2026-10-23'te sayıldı: bash 0 · dash 0 · tumble 0). Bu modül onu
## paylaşılabilir hâle getirir ve boyutu nesnenin kendi AABB'sinden alır.
##
## İKİ TUZAK — ikisi de bibo-market'te ölçülerek bulundu
## ====================================================
## 1. **Disk ZEMİNİN parçasıdır, figürün değil.** `qa_zemin` grubuna girer;
##    figür–zemin sondası ikinci geçişte figürü gizlerken diski GÖRÜNÜR
##    bırakır. Yoksa gölgenin pikselleri "figür" sanılır ve yüzey kendi
##    gölgesiyle kıyaslanır — kontrast olduğundan iyi ölçülür.
## 2. **Sahte gölge gerçek gölge ÇİZDİRMEZ.** Disk zaten gölgenin kendisi;
##    gölge geçişine girmesi hem fiziksel olarak saçma hem bedava israf
##    (ölçüldü: 19 disk × 2 geçiş = 36 çizim çağrısı).
class_name TemasGolge
extends RefCounted

const GRUP := "qa_zemin"
const AD := "TemasGolgesi"

static var _doku: Texture2D = null


## Yumuşak yuvarlak gradyan — bir kez üretilir, tüm nesneler paylaşır.
static func doku(boy := 96) -> Texture2D:
	if _doku != null:
		return _doku
	var im := Image.create(boy, boy, false, Image.FORMAT_RGBAF)
	var mrk := (boy - 1) * 0.5
	for y in boy:
		for x in boy:
			var d := Vector2(x - mrk, y - mrk).length() / mrk
			# smoothstep: merkez tam opak, kenar tam saydam, geçiş yumuşak
			var a: float = clampf(1.0 - d, 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a)
			im.set_pixel(x, y, Color(1, 1, 1, a))
	_doku = ImageTexture.create_from_image(im)
	return _doku


## Nesnenin XZ sınırlarından boyutlandırılmış disk ekler.
## `yaricap_carpan`: araştırmanın önerisi 0,75 × XZ sınır kutusu.
## Aynı nesneye iki kez eklenmez.
static func ekle(n: Node3D, yaricap_carpan := 0.75, koyuluk := 0.55,
				 yukseklik := 0.02) -> MeshInstance3D:
	if n == null or n.has_node(AD):
		return null
	var olcu := _xz_boyut(n)
	if olcu <= 0.001:
		return null
	var q := MeshInstance3D.new()
	q.name = AD
	q.add_to_group(GRUP)                 # tuzak 1: disk ZEMİNDİR
	var qm := QuadMesh.new()
	qm.size = Vector2(olcu, olcu) * (yaricap_carpan * 2.0)
	q.mesh = qm
	q.rotation_degrees.x = -90.0
	q.position.y = yukseklik             # z-kavgası olmasın
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # tuzak 2
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.08, 0.06, 0.05, koyuluk)
	m.albedo_texture = doku()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	# Gölge diski derinliğe YAZMAZ: üst üste binen iki disk birbirini kesmesin.
	m.no_depth_test = false
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	q.set_surface_override_material(0, m)
	n.add_child(q)
	return q


## Nesnenin XZ düzlemindeki en büyük kenarı (yarım).
static func _xz_boyut(n: Node3D) -> float:
	var en := 0.0
	var yigin: Array[Node] = [n]
	while not yigin.is_empty():
		var q: Node = yigin.pop_back()
		for c in q.get_children():
			yigin.append(c)
		var mi := q as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var ab := mi.mesh.get_aabb()
		var s := mi.scale
		en = maxf(en, maxf(ab.size.x * s.x, ab.size.z * s.z) * 0.5)
	return en

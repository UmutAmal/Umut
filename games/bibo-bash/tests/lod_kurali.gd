extends SceneTree
## MESAFE KESME KURALININ DENETİMİ — gerçek sahne üzerinde. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## `LodUtil.cull` artık kesme mesafesini NESNENİN BOYUYLA orantılı veriyor
## (çizim çağrısı bibo-bash'te 460 → 327). Bu kazanç iki sessiz kusur riski
## doğuruyor ve ikisi de ÇALIŞMA ZAMANINDA HATA ÜRETMEZ — oyun sorunsuz
## koşar, yalnız yanlış görünür:
##
## **1. IŞIK SAÇAN KÜÇÜK YÜZEYİN SİLİNMESİ.** Sokak lambasının direği 4,2 m,
## başı 0,5 m. Boy kuralı direği 90 m'de, başı 14 m'de keserdi: 15 m öteden
## ucu KOPMUŞ direkler ve kaynağı görünmeyen ışık havuzları. (Omni ışığın
## kendisi `GeometryInstance3D` değil, yani kesilmiyor — havuz yerinde kalır.)
##
## **2. BURNUNUN DİBİNDE KAYBOLMA.** Katsayı düşerse ya da bir varlık çok
## küçük gelirse kesme mesafesi oyuncunun göreceği kadar yakına inebilir.
##
## Denetim, sahneyi GERÇEKTEN kurup her `GeometryInstance3D`'ye bakar; sabit
## okumakla yetinmez, çünkü kusur sabitte değil UYGULAMADA doğuyor.
##
## KARŞI SINAMA (yapıldı): `_isik_sacan` kontrolü `cull`dan çıkarılınca test
## "ışık saçan yüzey boy kuralına takılmış" diyerek DÜŞÜYOR.
const ASGARI_GUVENLI := 12.0   ## bundan yakında hiçbir şey kaybolmamalı

var _m: Node
var _bekle := 30

func _initialize() -> void:
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_bekle -= 1
	if _bekle > 0:
		return false
	var hatalar: Array[String] = []
	var sayac := {"toplam": 0, "boy_kesilen": 0, "muaf": 0, "muaf_yayilim": 0, "muaf_bilinmeyen": 0, "malzemesiz": 0}
	_gez(_m, hatalar, sayac)

	if sayac["toplam"] == 0:
		hatalar.append("hiç GeometryInstance3D bulunamadı — test körleşmiş")
	if sayac["boy_kesilen"] == 0:
		hatalar.append("hiçbir yüzey boy kuralıyla kesilmemiş — kural bağlanmamış olabilir")

	for h in hatalar:
		push_error("[lod_kurali] " + h)
	print("[lod_kurali] %d yüzey · boy kuralıyla kesilen %d · muaf %d (yayılım %d · bilinmeyen malzeme %d · malzemesiz %d) · %s"
		% [sayac["toplam"], sayac["boy_kesilen"], sayac["muaf"],
		   sayac["muaf_yayilim"], sayac["muaf_bilinmeyen"], sayac["malzemesiz"],
		   "PASS" if hatalar.is_empty() else "FAIL"])
	quit(1 if hatalar.size() > 0 else 0)
	return true

func _gez(n: Node, hatalar: Array[String], sayac: Dictionary) -> void:
	var g := n as GeometryInstance3D
	if g != null and g.visibility_range_end > 0.0:
		sayac["toplam"] += 1
		var tam_kaybolma := g.visibility_range_end + g.visibility_range_end_margin
		if tam_kaybolma < ASGARI_GUVENLI:
			hatalar.append("%s · %.1f m'de tamamen kayboluyor (asgari %.0f m)"
				% [n.name, tam_kaybolma, ASGARI_GUVENLI])
		var mi := g as MeshInstance3D
		if mi != null and _isik_sacan(mi):
			sayac["muaf"] += 1
			if _sebep(mi) == "yayilim":
				sayac["muaf_yayilim"] += 1
			else:
				sayac["muaf_bilinmeyen"] += 1
			# Işık saçan yüzey boy kuralına GİRMEMELİ: direğiyle aynı mesafede
			# kaybolmalı. Boy kuralına girmiş olsaydı mesafesi 25×boy olurdu ve
			# lamba başı için bu ASGARI_MESAFE'ye (14 m) çakılırdı.
			if tam_kaybolma < 40.0:
				hatalar.append("%s · IŞIK SAÇAN yüzey boy kuralına takılmış: %.1f m"
					% [n.name, tam_kaybolma])
		elif mi != null and mi.mesh != null:
			sayac["boy_kesilen"] += 1
	for c in n.get_children():
		_gez(c, hatalar, sayac)

## KURALIN KOPYASI DEĞİL, KURALIN KENDİSİ ÇAĞRILIR.
##
## İlk yazımda bu testte `_isik_sacan`ın bir KOPYASI vardı. Üretim kuralı
## "bayrak açık mı"dan "gerçekten parlıyor mu"ya dönünce kopya geride kaldı
## ve test, siyah yayılımlı 3.377 yüzeyi yanlışlıkla kusur sayacaktı.
## Kopyalanan kural, kuralla birlikte güncellenmeyi unutturur.
func _isik_sacan(mi: MeshInstance3D) -> bool:
	return LodUtil._isik_sacan(mi)

func _sebep(mi: MeshInstance3D) -> String:
	for i in mi.get_surface_override_material_count():
		var m := mi.get_active_material(i)
		if m == null:
			continue
		# Stilize yüzey ışık saçmaz (bkz. `LodUtil._isik_sacan` notu):
		# "bilinmeyen" sayılırsa 5690 yüzey denetim DIŞINDA kalır ve kapı
		# yeşilken hiçbir şey ölçmemiş olur.
		var shm := m as ShaderMaterial
		if shm != null and shm.shader != null \
				and shm.shader.resource_path == LodUtil.STILIZE_SHADER:
			continue
		var sm := m as StandardMaterial3D
		if sm == null:
			return "bilinmeyen"
		if sm.emission_enabled:
			var c := sm.emission
			var pr := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			if pr * sm.emission_energy_multiplier >= LodUtil.YAYILIM_ESIGI:
				return "yayilim"
	return "bilinmeyen"

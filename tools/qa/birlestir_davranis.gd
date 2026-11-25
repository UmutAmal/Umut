extends SceneTree
## BİRLEŞTİRME DAVRANIŞ SONDASI — "çizim düştü" cümlesini çürütmek için.
##
## NEDEN AYRI BİR SONDA: `perf.gd` oyuncuyu doğum noktasına SABİTLİYOR
## (kadraj kaymasın, sayı karşılaştırılabilir olsun diye). Ama bibo-dash bir
## koşu oyunu ve pistini ~10 segmentle GERİ DÖNÜŞTÜRÜYOR; oyuncu ilerlemezse
## geri dönüşüm hiç tetiklenmez. Yani perf.gd'nin ölçtüğü koşuda birleştirme
## pisti dondursa bile hiçbir şey görünmezdi.
##
## Bu sonda oyuncuyu SERBEST bırakır, segmentlerin en az bir tur dönmesine
## yetecek kadar bekler ve dünyanın hâlâ yaşadığını üç bağımsız sayıyla
## sorar:
##   · oyuncu ilerledi mi (z farkı)
##   · segment sayısı korunuyor mu
##   · OYUNCUNUN ÖNÜNDE hâlâ geometri var mı  ← dondurmayı yakalayan sayı
##
## Üçüncüsü belirleyicidir: birleştirme pisti dondurursa oyuncu birleşmiş
## bloğun ötesine geçer ve önü boşalır. Çizim çağrısı yine düşük çıkar —
## "iyileşme" gibi görünen şey tam olarak budur.
##
## Kullanım:
##   QA_BIRLESTIR=1 godot --path games/bibo-dash -s res://_qa_bd.gd

var _f := 0
var _bas_z := NAN
var _uygulandi := false
## EN KÖTÜ KARE: birleştirme segment DOĞARKEN `SurfaceTool` çalıştırıyor.
## Ortalama kare süresi bunu gizler — 900 karede bir 60 ms'lik tepe,
## ortalamayı 0,07 ms etkiler ama oyuncu onu TAKILMA olarak hisseder.
var _en_kotu := 0.0
var _tepe_sayisi := 0


func _initialize() -> void:
	var yol: String = ProjectSettings.get_setting("application/run/main_scene", "")
	if not ResourceLoader.exists(yol):
		push_error("sahne yok")
		quit(1)
		return
	root.add_child(load(yol).instantiate())


func _process(_d: float) -> bool:
	_f += 1
	if _f > 70:                      # kurulum ve birleştirme karesi hariç
		var ms := _d * 1000.0
		if ms > _en_kotu:
			_en_kotu = ms
		if ms > 33.0:                # iki kare atlamış sayılır
			_tepe_sayisi += 1
	if _f == 10:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				n.call("qa_play")
				break
		return false
	if _f == 60:
		var pl := _oyuncu()
		if pl != null:
			_bas_z = pl.global_position.z
		if OS.get_environment("QA_BIRLESTIR") != "":
			var ay := "res://addons/umuty_engine/scripts/mesh_birlestir.gd"
			if ResourceLoader.exists(ay):
				var MB = load(ay)
				for c in root.get_children():
					if c is Node3D:
						MB.birlestir(c as Node3D, 0.0)
				_uygulandi = true
		return false
	# Segmentlerin dönmesi için uzun koşu: 900 kare ≈ 15 sn oyun zamanı.
	if _f < 900:
		return false

	var pl2 := _oyuncu()
	var z := pl2.global_position.z if pl2 != null else NAN
	var ilerleme := absf(z - _bas_z)

	var seg := -1
	for n in root.find_children("*", "Node", true, false):
		var sv = n.get("_segments")
		if sv is Array:
			seg = (sv as Array).size()
			break

	# OYUNCUNUN ÖNÜNDEKİ GEOMETRİ. Koşucu -z yönüne gidiyor; "ön" =
	# oyuncudan daha küçük z. 8 m'den yakın olanlar sayılmaz (ayağının
	# dibi), 80 m'den uzak olanlar da (zaten budanır).
	var onde := 0
	for n2 in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n2 as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var dz := z - mi.global_position.z
		if dz > 8.0 and dz < 80.0:
			onde += 1

	print("[BD] birlestirme=%s ilerleme=%.1f m segment=%d onde_mesh=%d en_kotu=%.1f ms tepe33=%d"
		% ["VAR" if _uygulandi else "yok", ilerleme, seg, onde, _en_kotu, _tepe_sayisi])
	quit(0)
	return true


func _oyuncu() -> Node3D:
	for g in ["player", "oyuncu"]:
		var n := get_first_node_in_group(g)
		if n is Node3D:
			return n as Node3D
	for n2 in root.find_children("*", "Node", true, false):
		for alan in ["_player", "player"]:
			var o = n2.get(alan)
			if o is Node3D:
				return o as Node3D
	return null

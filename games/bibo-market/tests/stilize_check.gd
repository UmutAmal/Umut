extends SceneTree
## STİLİZE GEÇİŞİ — kaçak yüzey yok, eşyalar korunuyor, sabır çubuğu yazılabilir.
## Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — ÜÇ SESSİZ KUSURUN KALICI BEKÇİSİ
## ═══════════════════════════════════════════════════════════════════════════
##
## `STYLIZE.apply_tree` kurulumun sonunda TEK SEFERDE koşar. Ölçüm
## (`tools/qa/malzeme.py`, 2026-09-30) bu oyunda **107 yüzey stilize, 111
## yüzey kaçak** buldu: nesnelerin çoğu oynanış sırasında doğduğu için
## geçişi hiç görmüyordu ve sahnenin yarısından fazlası düz Lambert'ti.
##
## Üç kusur düzeltildi ve üçü de SESSİZDİ — hata vermiyor, sayaç bile
## artıyordu. Bu test üçünü birden bekler:
##
##   1) KAÇAK YOK. Çalışma zamanında doğan yüzeyler de çevriliyor
##      (`_stil_kancasi_kur` kancası). Kanca kaldırılırsa bu düşer.
##   2) EŞYALAR ÇEVRİLMİYOR. `_hero_pass` eşyayı ölçülmüş KAHRAMAN bandına
##      oturtur; toon gölgelendirici o değeri yeniden ezer. Ölçüldü:
##      eşyalar da çevrilince okunurluk 1/16 → **5/16**'ya düştü. Koruma
##      `no_stylize` etiketiyle yapılıyor ve kaldırılırsa bu düşer.
##   3) SABIR ÇUBUĞU HÂLÂ YAZILABİLİR. Çubuk HER KARE `StandardMaterial3D`
##      olarak yeniden renklendirilir. Çevrilseydi `as StandardMaterial3D`
##      null döner, renk donar, hata ÇIKMAZDI — deponun en pahalı kusur
##      sınıfı tam olarak budur.

var _f := 0
var _m: Node
var _hatalar: Array[String] = []


func _initialize() -> void:
	seed(12345)
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _grupta(n: Node, grup: String) -> bool:
	var p: Node = n
	while p != null:
		if p.is_in_group(grup):
			return true
		p = p.get_parent()
	return false


func _process(_d: float) -> bool:
	_f += 1
	# Çalışma zamanı nesnelerinin doğması beklenir: kusur tam da SONRADAN
	# doğanlarda, erken ölçmek geçişi haksız yere haklı çıkarır.
	if _f < 120:
		return false

	# ── 1) GEÇİŞİN ÇEVİRECEĞİ HİÇBİR YÜZEY GERİDE KALMADI ──────────────────
	var kacak: Array[String] = []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.is_visible_in_tree() or _grupta(mi, "no_stylize"):
			continue
		var yuzey: int = mi.mesh.get_surface_count() if mi.mesh else 0
		for i in maxi(yuzey, 1):
			var sm := mi.get_active_material(i) as StandardMaterial3D
			if sm == null:
				continue
			if sm.emission_enabled and sm.emission_energy_multiplier > 0.05:
				continue
			if sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			if sm.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
				continue
			kacak.append(String(root.get_path_to(mi)))
	if not kacak.is_empty():
		_hatalar.append("%d yüzey stilize geçişini kaçırdı, ilki: %s"
			% [kacak.size(), kacak[0]])

	# ── 2) TAHTA EŞYALARI GEÇİŞİN DIŞINDA ──────────────────────────────────
	var esya := 0
	for g in (_m.grid as Array):
		if g == null or not g.has("node") or not is_instance_valid(g["node"]):
			continue
		# JENERATÖRLER EŞYA DEĞİL. Sandık ve saksı da `grid` içinde durur
		# (`tier: -1`, `gen` anahtarı) ama `_item_node`'dan geçmezler, değer
		# bandına girmezler ve çevrilmeleri sorun değil. Oyunun kendi ayrımı
		# `has("gen")`; test de aynısını kullanır, yoksa kapı yanlış yerde durur.
		if (g as Dictionary).has("gen"):
			continue
		esya += 1
		if not _grupta(g["node"] as Node, "no_stylize"):
			_hatalar.append("eşya %s `no_stylize` dışında — ölçülmüş KAHRAMAN bandı toon geçişte eziliyor"
				% String((g["node"] as Node).name))
			break
	if esya == 0:
		_hatalar.append("tahtada hiç eşya yok — test bir şey ölçmedi")

	# ── 3) SABIR ÇUBUĞU YAZILABİLİR DURUMDA ────────────────────────────────
	var cubuk_var := false
	for slot in (_m.customers as Array).size():
		var c = _m.customers[slot]
		if c == null or not c.has("cubuk"):
			continue
		var cub = c["cubuk"]
		if cub == null or not is_instance_valid(cub):
			continue
		cubuk_var = true
		var mat = (cub as MeshInstance3D).get_surface_override_material(0)
		if not (mat is StandardMaterial3D):
			_hatalar.append("müşteri %d sabır çubuğu %s oldu — `_sabir_ciz` sessizce ölür"
				% [slot, mat.get_class() if mat != null else "null"])
			break
		# Yazma yolunun GERÇEKTEN etkili olduğu sınanır: yorum ölçüm yerine geçmez.
		var eski: Color = (mat as StandardMaterial3D).albedo_color
		c["sabir"] = 1
		_m._sabir_ciz(c)
		if (mat as StandardMaterial3D).albedo_color == eski:
			_hatalar.append("sabır çubuğunun rengi yazmaya tepki vermedi")
		break
	if not cubuk_var:
		_hatalar.append("hiç sabır çubuğu bulunamadı — test bir şey ölçmedi")

	for h in _hatalar:
		print("[stilize] HATA: %s" % h)
	print("[stilize] %s" % ("PASS" if _hatalar.is_empty() else "FAIL"))
	quit(0 if _hatalar.is_empty() else 1)
	return true

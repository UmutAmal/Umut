extends SceneTree
## MALZEME SAYIMI — "stilize geçişinden SONRA doğan yüzey" sondası.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — sessizce ıskalanan yüzeyler
## ═══════════════════════════════════════════════════════════════════════════
##
## `stylize.gd` sahnedeki bütün mesh'leri TEK SEFERDE toon yüzeye çevirir ve
## bunu kurulumun EN SONUNDA yapar. Kendi başlığı sebebini yazıyor: tek tek
## çevirmek sürdürülemez, "yeni bir prop eklendiğinde biri unutulur ve sahnede
## karışık iki yüzey modeli bulunur — bu, tutarsızlığın en görünür hâlidir."
##
## Ama geçiş TEK SEFERLİK olduğu için, o andan SONRA doğan her mesh
## çevrilmeden kalır. Oyun nesnelerinin çoğu oynanış sırasında doğar; yani
## tam olarak oyuncunun en çok baktığı şeyler geçişi kaçırır. Kod bunu hiçbir
## yerde bildirmez — `stylize.gd` çağrıldı, sayı yazdırıldı, geçti.
##
## İKİNCİ KUSUR BİÇİMİ: bir mesh çevrildikten sonra ona `StandardMaterial3D`
## yazan kod SESSİZCE ölür — `get_active_material()` artık `ShaderMaterial`
## döndürür, `as StandardMaterial3D` null olur, atama hiç olmaz. bibo-tumble'da
## 32 dünyanın 31'inde arka plan yanlış palette bu yüzden kalmıştı.
##
## ═══════════════════════════════════════════════════════════════════════════
## NE SAYAR — yalnız GEÇİŞİN KENDİSİNİN ÇEVİRECEĞİ yüzeyler
## ═══════════════════════════════════════════════════════════════════════════
##
## `stylize.gd` yayımlı (emissive) ve saydam yüzeyleri KASITLI atlar; onları
## kusur saymak geçidi tasarım gereği kırmızıda tutardı. Bu sonda geçişin
## kendi atlama kurallarını birebir taklit eder ve yalnız ŞUNU sayar:
##
##     geçiş çalıştırılsaydı çevrilecekti, ama hâlâ `StandardMaterial3D`.
##
## Bu sayı sıfırdan büyükse, o yüzeyler geçişten sonra doğmuştur.

const YAYIM_ESIK := 0.05

var _f := 0
var _stil := 0
var _kacak := {}
var _kacak_yol := {}
var _kacak_say := 0
var _aday := 0
var _atlanan := {"yayim": 0, "saydam": 0, "grup": 0, "golgesiz": 0}
var _sinif := {}


func _initialize() -> void:
	seed(12345)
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
	# 240 kare ≈ 4 sn: oynanış başlamış, çalışma zamanı nesneleri doğmuş olur.
	# Erken ölçmek geçişi haklı çıkarırdı — kusur tam da SONRADAN doğanlarda.
	if _f < 240:
		return false
	if _menude_mi():
		print("[MALZEME] GECERSIZ: menude kalindi — oynanis baslamadi")
		quit(1)
		return true
	if root.get_tree().paused:
		print("[MALZEME] GECERSIZ: agac duraklatilmis — menude takilmis")
		quit()
		return true
	_say()
	_yaz()
	quit()
	return true


func _grupta(n: Node, grup: String) -> bool:
	var p: Node = n
	while p != null:
		if p.is_in_group(grup):
			return true
		p = p.get_parent()
	return false


func _say() -> void:
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.is_visible_in_tree():
			continue
		var yuzey: int = mi.mesh.get_surface_count() if mi.mesh else 0
		for i in maxi(yuzey, 1):
			var m: Material = mi.get_active_material(i)
			var ad := "yok" if m == null else m.get_class()
			_sinif[ad] = int(_sinif.get(ad, 0)) + 1
			if m is ShaderMaterial:
				_stil += 1
				continue
			var sm := m as StandardMaterial3D
			if sm == null:
				continue
			# ── GEÇİŞİN KENDİ ATLAMA KURALLARI (stylize.gd ile birebir) ──
			if _grupta(mi, "no_stylize"):
				_atlanan["grup"] = int(_atlanan["grup"]) + 1
				continue
			if sm.emission_enabled and sm.emission_energy_multiplier > YAYIM_ESIK:
				_atlanan["yayim"] = int(_atlanan["yayim"]) + 1
				continue
			if sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				_atlanan["saydam"] = int(_atlanan["saydam"]) + 1
				continue
			if sm.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
				_atlanan["golgesiz"] = int(_atlanan["golgesiz"]) + 1
				continue
			_aday += 1
			_kacak_say += 1
			var etiket := _etiket(mi)
			_kacak[etiket] = int(_kacak.get(etiket, 0)) + 1
			if not _kacak_yol.has(etiket):
				_kacak_yol[etiket] = String(root.get_path_to(mi))


## Okunur küme adı: düğüm adının sonundaki sayı atılır (Elma7 → Elma), üstüne
## ebeveyn adı eklenir. Tek tek 27 düğüm adı yerine "Tahta/Esya ×27" okunur.
func _etiket(n: Node) -> String:
	var ad := String(n.name)
	while ad.length() > 1 and ad[ad.length() - 1] >= "0" and ad[ad.length() - 1] <= "9":
		ad = ad.substr(0, ad.length() - 1)
	var ebe := n.get_parent()
	var eb := "" if ebe == null else String(ebe.name)
	while eb.length() > 1 and eb[eb.length() - 1] >= "0" and eb[eb.length() - 1] <= "9":
		eb = eb.substr(0, eb.length() - 1)
	return (eb + "/" + ad) if eb != "" else ad


func _yaz() -> void:
	var siniflar: Array = []
	for k in _sinif.keys():
		siniflar.append("%s=%d" % [k, _sinif[k]])
	siniflar.sort()
	print("[MALZEME] stilize=%d kacak=%d sinif(%s)" % [_stil, _kacak_say, ",".join(siniflar)])
	print("[MALZEME] atlanan yayim=%d saydam=%d golgesiz=%d grup=%d"
		% [_atlanan["yayim"], _atlanan["saydam"], _atlanan["golgesiz"], _atlanan["grup"]])
	var siralı: Array = _kacak.keys()
	siralı.sort_custom(func(a, b): return int(_kacak[a]) > int(_kacak[b]))
	for k in siralı:
		print("[MALZEME]   kacak dugum=%s adet=%d yol=%s" % [k, _kacak[k], _kacak_yol.get(k, "?")])

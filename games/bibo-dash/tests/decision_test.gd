extends SceneTree
## KARAR TESTİ — "aktif yetenek yok, her şey kendiliğinden oluyor" şikâyetinin ölçüsü.
##
## Bir oyuna düğme eklemek onu derinleştirmez. Karar ancak SEÇİMLERİN SONUCU
## FARKLIYSA gerçektir. İki seçenek de aynı yere çıkıyorsa oyuncu bir süre sonra
## rastgele basar ve derinlik yine yoktur. Bu test tam olarak bunu sınar:
##
##   1. Ölçer dolunca oyun KENDİLİĞİNDEN bir şey yapmıyor (karar oyuncunun).
##   2. İki harcama türü ÖLÇÜLEBİLİR BİÇİMDE FARKLI durum üretiyor.
##   3. Harcamadan beklemek gücü artırıyor (yani "ne zaman" da bir karar).
##   4. Ödüller tek tip değil; değerleri ve ölçer katkıları ayrışıyor.

var _m: Node
var _f := 0

func _initialize() -> void:
	seed(20260730)
	_m = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false
	var hata := 0

	# ── 1. OTOMATİK ATEŞLEME YOK ────────────────────────────────────────────
	_m.buzz = 0.0
	_m._kat = 0
	_m._kat_dolum = 0.0
	_m.fever_t = 0.0
	_m._atilim_t = 0.0
	_m._add_buzz(100.0)
	print("ölçer dolduğunda: buzz=%.0f fever=%.2f atılım=%.2f hazır=%s"
		% [_m.buzz, _m.fever_t, _m._atilim_t, str(_m.hazir_mi())])
	if _m.fever_t > 0.0 or _m._atilim_t > 0.0:
		print("  ✗ ölçer dolunca güç KENDİLİĞİNDEN başlıyor — karar yok")
		hata += 1
	elif not bool(_m.hazir_mi()):
		print("  ✗ ölçer dolduğu hâlde HAZIR duruma geçmiyor")
		hata += 1
	else:
		print("  ✓ dolu ölçer bekliyor; harcama kararı oyuncunun")

	# ── 2. İKİ HARCAMA FARKLI SONUÇ VERİYOR MU ─────────────────────────────
	# Durum vektörü: [atılım süresi, mıknatıs, çift skor, oyuncu dokunulmazlığı]
	var a_once := _durum()
	_m.harca("atilim")
	var a_sonra := _durum()
	_m._atilim_t = 0.0
	_m.player.fever = false
	_m._pu_magnet = 0.0
	_m._pu_x2 = 0.0

	_m.buzz = 0.0
	_m._kat = 0
	_m._kat_dolum = 0.0
	_m._add_buzz(100.0)
	var z_once := _durum()
	_m.harca("ziyafet")
	var z_sonra := _durum()

	print("ATILIM  değişimi: %s" % str(_fark(a_once, a_sonra)))
	print("ZİYAFET değişimi: %s" % str(_fark(z_once, z_sonra)))
	var af := _fark(a_once, a_sonra)
	var zf := _fark(z_once, z_sonra)
	if af.is_empty() or zf.is_empty():
		print("  ✗ harcamalardan biri hiçbir şey değiştirmiyor")
		hata += 1
	elif af == zf:
		print("  ✗ iki harcama AYNI sonucu veriyor — seçim sahte")
		hata += 1
	else:
		# ortak alan olmamalı: biri koruma, diğeri skor satıyor
		var ortak := 0
		for k in af:
			if zf.has(k):
				ortak += 1
		print("  değişen alanlar — ortak: %d, ayrık: %d"
			% [ortak, af.size() + zf.size() - ortak * 2])
		if ortak > 0:
			print("  ✗ iki harcama aynı alanları değiştiriyor, rolleri örtüşüyor")
			hata += 1
		else:
			print("  ✓ iki harcama tümüyle ayrık sonuç üretiyor")
	_m._atilim_t = 0.0
	_m._pu_magnet = 0.0
	_m._pu_x2 = 0.0
	_m.player.fever = false

	# ── 3. BEKLEMEK GÜCÜ ARTIRIYOR MU ──────────────────────────────────────
	_m.buzz = 0.0
	_m._kat = 0
	_m._kat_dolum = 0.0
	_m._add_buzz(100.0)
	_m.harca("atilim")
	var kisa: float = _m._atilim_t
	_m._atilim_t = 0.0
	_m.player.fever = false
	_m.buzz = 0.0
	_m._kat = 0
	_m._kat_dolum = 0.0
	_m._add_buzz(300.0)          # bekleyip biriktiren oyuncu
	var kat: int = _m._kat
	_m.harca("atilim")
	var uzun: float = _m._atilim_t
	_m._atilim_t = 0.0
	_m.player.fever = false
	print("atılım süresi: temel %.1f sn · kat %d ile %.1f sn (%.2fx)"
		% [kisa, kat + 1, uzun, uzun / maxf(kisa, 0.01)])
	if kat < 1:
		print("  ✗ fazla dolum kat biriktirmiyor")
		hata += 1
	elif uzun <= kisa * 1.15:
		print("  ✗ beklemek gücü anlamlı artırmıyor — 'hemen harca' tek doğru cevap")
		hata += 1
	else:
		print("  ✓ beklemek ödüllendiriliyor, 'ne zaman' de bir karar")

	# ── 4. ÖDÜLLER TEK TİP DEĞİL ───────────────────────────────────────────
	var tiers: Array = _m.COIN_TIERS
	var degerler := {}
	var eksik: Array = []
	for t in tiers:
		degerler[int(t["deger"])] = true
		if not ResourceLoader.exists(String(t["model"])):
			eksik.append(String(t["model"]))
	print("ödül katmanı: %d · farklı değer: %d" % [tiers.size(), degerler.size()])
	for t in tiers:
		print("  %-6s değer %d · ölçer +%.1f · şans %%%.0f"
			% [String(t["ad"]), int(t["deger"]), float(t["buzz"]),
			   float(t["sans"]) * 100.0])
	if not eksik.is_empty():
		print("  ✗ yüklenemeyen ödül modeli: %s" % str(eksik))
		hata += 1
	if tiers.size() < 3 or degerler.size() < 3:
		print("  ✗ ödüller yeterince ayrışmıyor (en az 3 farklı değer)")
		hata += 1
	else:
		print("  ✓ üç ayrı değerde ödül, üçünün de modeli yükleniyor")
	var toplam := 0.0
	for t in tiers:
		toplam += float(t["sans"])
	if absf(toplam - 1.0) > 0.02:
		print("  ✗ ödül şansları toplamı 1.0 değil (%.3f)" % toplam)
		hata += 1

	# ── 5. DÜĞMELER GERÇEKTEN GÖRÜNÜYOR MU ─────────────────────────────────
	# Mantık doğru olup arayüz onu göstermezse oyuncu için karar YOKTUR.
	_m.buzz = 0.0
	_m._kat = 0
	_m._kat_dolum = 0.0
	_m._atilim_t = 0.0
	_m._pu_magnet = 0.0
	_m._pu_x2 = 0.0
	var hud: Node = null
	for n in _m.get_tree().get_nodes_in_group("hud"):
		if n.get("_dash_btn") != null:
			hud = n
			break
	if hud == null:
		print("  ✗ HUD'da yetenek düğmeleri hiç kurulmamış")
		hata += 1
	else:
		var d: Button = hud.get("_dash_btn")
		var f: Button = hud.get("_feast_btn")
		hud._process(0.016)
		var bos_gizli: bool = not d.visible and not f.visible
		_m._add_buzz(100.0)
		hud._process(0.016)
		var dolu_gorunur: bool = d.visible and f.visible
		print("düğmeler — ölçer boşken gizli: %s · doluyken görünür: %s"
			% [str(bos_gizli), str(dolu_gorunur)])
		if not bos_gizli:
			print("  ✗ ölçer boşken düğmeler duruyor — kullanılamayan düğme kafa karıştırır")
			hata += 1
		if not dolu_gorunur:
			print("  ✗ ölçer doluyken düğmeler görünmüyor — karar oyuncuya ulaşmıyor")
			hata += 1
		if bos_gizli and dolu_gorunur:
			print("  ✓ HAZIR anı düğmelerin belirmesiyle kendiliğinden duyuruluyor")

	print("\nHATA: %d" % hata)
	quit(hata)
	return true

func _durum() -> Dictionary:
	return {
		"atilim": _m._atilim_t,
		"miknatis": _m._pu_magnet,
		"cift_skor": _m._pu_x2,
		"dokunulmaz": 1.0 if _m.player.fever else 0.0,
	}

## İki durum arasında GERÇEKTEN değişen alanların adları.
func _fark(a: Dictionary, b: Dictionary) -> Array:
	var out: Array = []
	for k in a.keys():
		if absf(float(a[k]) - float(b[k])) > 0.01:
			out.append(k)
	out.sort()
	return out

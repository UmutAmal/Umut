extends SceneTree
## AÇILIŞ TESTİ — oyun kuruluyor, salon açılıyor, tahta açılıyor, oynanıyor.
##
## Bu testin işi "hiçbir şey çökmüyor" değil: her adımda BEKLENEN DURUMUN
## gerçekten oluştuğunu sınar. Çökmeyen ama hiçbir şey yapmayan bir çağrı
## yolu bu depoda en pahalı kusur sınıfıdır.

var _ok := 0
var _fail := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_ok += 1
	else:
		_fail += 1
		print("  ✗ %s" % ad)


func _initialize() -> void:
	var sahne = load("res://scenes/Main.tscn")
	_say("Main.tscn yüklendi", sahne != null)
	if sahne == null:
		_bitir()
		return
	var kok = sahne.instantiate()
	get_root().add_child(kok)
	_say("kök düğüm kuruldu", kok != null)
	await process_frame
	await process_frame

	_say("paket yüklendi", kok._paket.hazir())
	var vs: Array = kok._paket.varyantlar()
	_say("on iki varyant pakette", vs.size() == 12)
	_say("salon açıldı", kok._salon != null)

	# ── HER VARYANTIN HER ZORLUĞU AÇILIYOR MU ─────────────────────────────
	for v in vs:
		var zs: Array = kok._paket.zorluklar(String(v))
		_say("%s zorluk listesi dolu" % v, not zs.is_empty())
		for z in zs:
			kok._bulmaca_ac(String(v), String(z))
			await process_frame
			_say("%s/%s tahta kuruldu" % [v, z], kok._durum != null
				and kok._tahta != null and kok._pad != null)
			if kok._durum == null:
				continue
			_say("%s/%s ipucu var" % [v, z], kok._durum.bos_sayisi() > 0)

	# ── OYNANIŞ: DOĞRU RAKAM, YANLIŞ RAKAM, KALEM, GERİ AL, İPUCU ────────
	kok._bulmaca_ac("klasik", "kolay")
	await process_frame
	var d: SudokuDurum = kok._durum
	var bos := -1
	for h in d.kural.hucre_sayisi:
		if d.tahta[h] == 0:
			bos = h
			break
	_say("boş hücre bulundu", bos >= 0)
	kok._tahta.secili = bos
	var dogru := d.cozum[bos]

	kok._on_rakam(dogru)
	await process_frame
	_say("doğru rakam yazıldı", d.tahta[bos] == dogru)
	_say("doğru rakam hata saymadı", d.hata_sayisi == 0)

	kok._on_geri()
	await process_frame
	_say("geri alma çalıştı", d.tahta[bos] == 0)

	var yanlis := 1 + (dogru % d.kural.n)
	kok._on_rakam(yanlis)
	await process_frame
	_say("yanlış rakam hata saydı", d.hata_sayisi == 1)
	kok._on_sil()
	await process_frame
	_say("silme çalıştı", d.tahta[bos] == 0)

	kok._pad.kalem_ayarla(true)
	kok._on_rakam(3)
	await process_frame
	_say("kalem işareti kondu", d.kalem_var(bos, 3))
	kok._pad.kalem_ayarla(false)

	var once := d.bos_sayisi()
	kok._on_ipucu()
	await process_frame
	_say("ipucu bir hücre doldurdu", d.bos_sayisi() == once - 1)
	_say("ipucu metni yazıldı", not kok._ipucu_yazi.text.is_empty())
	_say("ipucu sayacı arttı", d.ipucu_sayisi == 1)

	kok._on_oto_kalem()
	await process_frame
	var kalemli := 0
	for h2 in d.kural.hucre_sayisi:
		if d.kalem[h2] != 0:
			kalemli += 1
	_say("otomatik kalem işaret koydu", kalemli > 1)

	# ── BULMACAYI BİTİR: çözümü yaz, bitiş yolu çalışmalı ────────────────
	for h3 in d.kural.hucre_sayisi:
		if d.tahta[h3] == 0:
			d.koy(h3, d.cozum[h3])
	_say("tahta tamamlandı", d.bitti)
	kok._bulmaca_bitti()
	await process_frame
	_say("ustalık kaydı yazıldı", kok._ustalik.bitti_sayisi("klasik", "kolay") >= 1)
	_say("zaman ölçeği geri geldi ya da kutlamada", Engine.time_scale <= 1.0)
	Engine.time_scale = 1.0

	# ── OKUMA KONTRASTI: PALETTEN, HER KOŞUDA YENİDEN HESAPLANIR ─────────
	# Tahtadaki rakamlar `_draw` ile çiziliyor; `figureground.py` yalnız
	# `Control` düğümlerini görebildiği için onları ÖLÇEMEZ. Bu oyunda en
	# kritik okuma yüzeyi tam da orası. Eşik bu yüzden burada, palet
	# kaynağından okunarak denetleniyor: palet değişirse test kırılır.
	# "Ölçmediğini iddia etme" kuralının bu ekrandaki karşılığı.
	var palet = kok._palet
	_say("palet yüklendi", palet != null)
	if palet != null:
		var zemin_rolu := "panel"
		for cift in [["metin", "verilmiş rakam"], ["vurgu_yazi", "oyuncu rakamı"],
					 ["tehlike_koyu", "çakışan rakam"], ["bilgi_koyu", "kalem"],
					 ["basari_koyu", "grup"], ["metin_soluk", "soluk yazı"]]:
			var o := _kontrast(palet.al(String(cift[0])), palet.al(zemin_rolu))
			_say("%s / tahta kontrastı %.2f:1 ≥ 4.5" % [cift[1], o], o >= 4.5)
		var o2 := _kontrast(palet.al("metin_perde"), palet.al("zemin"))
		_say("arayüz yazısı / gece kontrastı %.2f:1 ≥ 4.5" % o2, o2 >= 4.5)

	# ── QA EKRANLARI ──────────────────────────────────────────────────────
	for ekran in ["ayarlar", "kunye", "durakla", "bitis",
				  "tahta_klasik", "tahta_killer", "tahta_dev", "tahta_mini"]:
		var acildi: bool = kok.qa_ekran(ekran)
		await process_frame
		_say("qa_ekran('%s')" % ekran, acildi)
		kok._panel_kapat()
		await process_frame

	_bitir()


## WCAG bağıl parlaklık oranı. Eşik 4,5:1 — gövde metni için standart.
static func _kontrast(a: Color, b: Color) -> float:
	var la := _parlaklik(a)
	var lb := _parlaklik(b)
	var ust: float = maxf(la, lb)
	var alt: float = minf(la, lb)
	return (ust + 0.05) / (alt + 0.05)


static func _parlaklik(c: Color) -> float:
	var v := [c.r, c.g, c.b]
	var l := []
	for u in v:
		l.append(u / 12.92 if u <= 0.04045 else pow((u + 0.055) / 1.055, 2.4))
	return 0.2126 * float(l[0]) + 0.7152 * float(l[1]) + 0.0722 * float(l[2])


func _bitir() -> void:
	print("[açılış] %d geçti · %d başarısız" % [_ok, _fail])
	if _fail > 0:
		quit(1)
	else:
		print("[açılış] PASS")
		quit(0)

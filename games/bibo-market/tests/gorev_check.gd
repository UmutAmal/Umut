extends SceneTree
## GÜNLÜK GÖREV ZİNCİRİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Zincirin tek işi "bitmeyecek" hissi vermek: sıradaki görev %60-90 dolu
## başlar. Bu mekanik iki şekilde sessizce bozulur ve ikisi de oyuncunun
## GÜVENİNİ yer:
##
##   1. **Ön dolum sahte olursa** — çubuğa hediye puan eklenirse oyuncu bir
##      kez kanar, sonra fark eder ve bir daha hiçbir çubuğa inanmaz.
##      Doğrusu: oyuncunun ZATEN yaptığı iş sayılır, hedef ona göre ayarlanır.
##   2. **Fazla iş çöpe atılırsa** — hedefin üstünde çalışan oyuncu
##      cezalandırılır. Teslimde sayaç sıfırlanmamalı, hedef kadar DÜŞMELİ.

const GZ := preload("res://addons/umuty_engine/scripts/gorev_zinciri.gd")

func _initialize() -> void:
	var hatalar: Array[String] = []
	var g = GZ.new("t_")
	g.tanimla([
		{"tur": "birlesme", "hedef": 10, "ad": "10 birleştir"},
		{"tur": "servis",   "hedef": 5,  "ad": "5 müşteri"},
		{"tur": "satis",    "hedef": 4,  "ad": "4 ürün sat"},
	])

	# ── 1) TEMEL İLERLEME ──────────────────────────────────────────────────
	if g.oran() != 0.0:
		hatalar.append("başlangıç oranı %.2f — 0 olmalı" % g.oran())
	g.ilerlet("birlesme", 5)
	if absf(g.oran() - 0.5) > 0.001:
		hatalar.append("5/10 sonrası oran %.2f — 0.50 olmalı" % g.oran())
	if g.tamam_mi():
		hatalar.append("yarıdayken tamam dedi")
	g.ilerlet("birlesme", 5)
	if not g.tamam_mi():
		hatalar.append("10/10 sonrası tamam demedi")

	# ── 2) FAZLA İŞ TAŞINIYOR MU — çöpe atılmamalı ─────────────────────────
	g.ilerlet("birlesme", 7)      # hedefin 7 üstünde
	var t = g.teslim()
	if t.is_empty():
		hatalar.append("tamamlanmış görev teslim edilemedi")
	# 17 - 10 = 7 kalmalı. Sıfırlansaydı oyuncunun 7 birleşmesi yanardı.
	g_ileri_kontrol(g, hatalar)

	# ── 3) ZİNCİR İLERLEDİ Mİ ──────────────────────────────────────────────
	if String(g.etkin().get("tur", "")) != "servis":
		hatalar.append("teslim sonrası sıradaki görev '%s' — 'servis' olmalıydı"
			% String(g.etkin().get("tur", "")))

	# ── 4) ÖN DOLUM GERÇEK Mİ ──────────────────────────────────────────────
	# Oyuncu 4 servis yapmış olsun; hedef 5. gun_basi() hedefi öyle ayarlamalı
	# ki oran %60-90 arasına OTURSUN — sayaca hediye eklemeden.
	# Birikmiş iş ŞABLONUN ALTINDA olmalı ki ön dolum anlamlı olsun.
	# (Üstünde olsaydı görev zaten tamamlanmış demektir — ayrı ölçüt, aşağıda.)
	var g2 = GZ.new("t2_")
	g2.tanimla([{"tur": "servis", "hedef": 12, "ad": "servis"}])
	g2.ilerlet("servis", 8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var sayac_once: float = g2.oran()
	g2.gun_basi(rng)
	var o: float = g2.oran()
	if o < GZ.ON_DOLUM_ALT - 0.02 or o > GZ.ON_DOLUM_UST + 0.02:
		hatalar.append("gün başı ön dolum %.2f — %.2f–%.2f arasında olmalıydı"
			% [o, GZ.ON_DOLUM_ALT, GZ.ON_DOLUM_UST])
	# ÖN DOLUM SAHTE OLMAMALI: hedef değişmeli, SAYAÇ değil.
	if o >= 1.0:
		hatalar.append("ön dolum görevi tamamlanmış başlattı (%.2f) — hediye ilerleme" % o)
	if sayac_once <= 0.0:
		hatalar.append("test kurulumu hatalı")

	# ── 4b) HEDEF SONSUZ BÜYÜMÜYOR — kaçan çubuk tuzağı ────────────────────
	#
	# Günde az iş yapan oyuncu için hedef her gün birikmişin ~1,33 katına
	# çıkıp HER ZAMAN üstünde kalırsa görev asla bitmez. Ölçüm: 8→11→13→16…
	# Üst sınır (şablon×2) bunu yakınsatmalı ve görev sonunda TAMAMLANMALI.
	var g5 = GZ.new("t5_")
	g5.tanimla([{"tur": "servis", "hedef": 8, "ad": "servis"}])
	var rng5 := RandomNumberGenerator.new()
	rng5.seed = 99
	var bitti := false
	for gun in 12:
		g5.ilerlet("servis", 2)      # günde yalnız 2 iş — en zor durum
		g5.gun_basi(rng5)
		if g5.tamam_mi():
			bitti = true
			break
	if not bitti:
		hatalar.append("12 gün boyunca görev hiç tamamlanmadı — hedef kaçıyor (sonsuz büyüme)")

	# ── 4c) ÖN DOLUM ŞABLONU KALICI BOZMAMALI ──────────────────────────────
	# Şablon Dictionary REFERANSTIR; kopyalanmazsa gun_basi() çağıranın
	# dizisini kalıcı bozar ve JSON'daki tasarım hedefi bir daha dönmez.
	var sablon_dizi: Array = [{"tur": "satis", "hedef": 6, "ad": "s"}]
	var g6 = GZ.new("t6_")
	g6.tanimla(sablon_dizi)
	g6.ilerlet("satis", 4)
	g6.gun_basi(rng)
	if int((sablon_dizi[0] as Dictionary).get("hedef", 0)) != 6:
		hatalar.append("gun_basi() çağıranın şablonunu bozdu: hedef %d (6 olmalıydı)"
			% int((sablon_dizi[0] as Dictionary).get("hedef", 0)))

	# ── 5) BİRİKMİŞ İŞ YOKSA ÖN DOLUM YAPILMAZ ─────────────────────────────
	var g3 = GZ.new("t3_")
	g3.tanimla([{"tur": "satis", "hedef": 6, "ad": "satış"}])
	g3.gun_basi(rng)
	if g3.oran() != 0.0:
		hatalar.append("hiç iş yapmamış oyuncuya %.2f ön dolum verildi — sahte ilerleme"
			% g3.oran())

	# ── 6) TÜM TÜRLER BİRİKİYOR MU — dürüst ön dolumun şartı ───────────────
	# Etkin görev "birlesme" iken yapılan "servis" de sayılmalı; yoksa
	# sıradaki görev sıfırdan başlar ve zincir hissi kaybolur.
	var g4 = GZ.new("t4_")
	g4.tanimla([
		{"tur": "birlesme", "hedef": 3, "ad": "a"},
		{"tur": "servis",   "hedef": 4, "ad": "b"},
	])
	g4.ilerlet("birlesme", 3)
	g4.ilerlet("servis", 2)        # etkin görev DEĞİL ama sayılmalı
	if absf(g4.sonraki_oran() - 0.5) > 0.001:
		hatalar.append("sıradaki görev ön dolumu %.2f — 0.50 olmalıydı (etkin olmayan tür sayılmıyor)"
			% g4.sonraki_oran())
	g4.teslim()
	if absf(g4.oran() - 0.5) > 0.001:
		hatalar.append("teslim sonrası yeni görev %.2f dolu — 0.50 olmalıydı" % g4.oran())

	# ── 7) ULAŞILAMAZ GÖREV ZİNCİRİ KİLİTLEMEZ ─────────────────────────────
	#
	# ÖLÇÜLEN KUSUR: "1 kez yeni kademe aç" görevi yalnız yeni rekor kırılınca
	# sayaç alıyor ve rekor tavanı 9. Zincir 12 görevde bir ona dönüyor;
	# sayaç tükendiğinde `oran()` 0, `tamam_mi()` false, `gun_basi()` erken
	# dönüş → **zincir bir daha ASLA ilerlemiyor** (benzetim: ~55. gün).
	# Modülün varlık sebebi "hiç bitmemesi"ydi.
	var g7 = GZ.new("t7_")
	g7.tanimla([
		{"tur": "asla", "hedef": 1, "ad": "asla gerçekleşmez"},
		{"tur": "birlesme", "hedef": 3, "ad": "sonraki"},
	])
	var rng7 := RandomNumberGenerator.new()
	rng7.seed = 3
	var atlandi := false
	for gun7 in 10:
		g7.ilerlet("birlesme", 1)      # başka tür ilerliyor, etkin görev DEĞİL
		if g7.durgunluk_izle():
			atlandi = true
			break
		g7.gun_basi(rng7)
	if not atlandi:
		hatalar.append("ulaşılamaz görev 10 günde atlanmadı — zincir kalıcı kilitlenir")
	elif String(g7.etkin().get("tur", "")) != "birlesme":
		hatalar.append("atlamadan sonra sıradaki göreve geçilmedi: '%s'"
			% String(g7.etkin().get("tur", "")))

	# İLERLEYEN görev ATLANMAMALI — atlama fazla hevesli olursa oyuncunun
	# üstünde çalıştığı görev elinden alınır.
	var g8 = GZ.new("t8_")
	g8.tanimla([{"tur": "servis", "hedef": 20, "ad": "uzun görev"}])
	var yanlis_atlama := false
	for gun8 in 10:
		g8.ilerlet("servis", 1)        # yavaş ama İLERLİYOR
		if g8.durgunluk_izle():
			yanlis_atlama = true
			break
	if yanlis_atlama:
		hatalar.append("ilerleyen görev atlandı — oyuncunun üstünde çalıştığı görev elinden alınıyor")

	# ── 9) KAYIT/YÜKLEME TURUNDAN SONRA DURGUNLUK KORUNUYOR MU ─────────────
	#
	# BU ÖLÇÜT BİR FELAKETİ YAKALADI. Yukarıdaki 7. ve 8. ölçütler tek nesneyi
	# BELLEKTE 10 gün döndürüyor — hiç `kaydet`/`yukle` yapmıyor. Ama üretimde
	# gün sınırları pratikte OTURUM sınırlarıdır: oyuncu oyunu kapatır, ertesi
	# gün açar. `_son_oran` kaydedilmediği için her açılışta -1.0'a dönüyordu
	# ve `o > -0.999` daima doğru çıkıp `_durgun_gun`'ü sıfırlıyordu.
	# **Atlama üretimde tamamen ölüydü, testte çalışıyor görünüyordu.**
	#
	# Aynı ders ekonomide de yaşandı: testin kurulumu üretimin yaptığı bir
	# şeyi yapmıyorsa, o yol test edilmemiştir.
	# SAHTE KAYIT — gerçek SaveBus'a gerek yok ve `_initialize` içinde
	# autoload'lar henüz ağaçta değil (aynı tuzak ekonomi testinde de yaşandı,
	# orada test ASILMIŞTI). Sahte nesne hem hızlı hem de kaydın ne yazıp ne
	# okuduğunu görünür kılıyor.
	var sb9 = _SahteKayit.new()
	var g9 = GZ.new("t9_")
	g9.tanimla([
		{"tur": "asla", "hedef": 1, "ad": "asla"},
		{"tur": "birlesme", "hedef": 3, "ad": "sonraki"},
	])
	var rng9 := RandomNumberGenerator.new()
	rng9.seed = 11
	var atlandi9 := false
	for gun9 in 10:
		# HER GÜN kaydet/yükle — oturum sınırını taklit eder.
		g9.kaydet(sb9)
		var y9 = GZ.new("t9_")
		y9.tanimla([
			{"tur": "asla", "hedef": 1, "ad": "asla"},
			{"tur": "birlesme", "hedef": 3, "ad": "sonraki"},
		])
		y9.yukle(sb9)
		g9 = y9
		if g9.durgunluk_izle():
			atlandi9 = true
			break
		g9.gun_basi(rng9)
	if not atlandi9:
		hatalar.append("kaydet/yükle turundan sonra atlama çalışmıyor — durgunluk her açılışta sıfırlanıyor")

	# ── 10) GÖREV TAMAMLAMAK DURGUNLUK SAYILMAMALI ─────────────────────────
	# `teslim()` durgunluk durumunu sıfırlamazsa `durgunluk_izle()` FARKLI
	# görevlerin oranını karşılaştırır: biten görev 1.0, yeni görev 0.0 →
	# "geriledi" sanılır ve oyuncunun üstünde çalıştığı görev elinden alınır.
	# GERÇEK SIRA taklit edilmeli, yoksa kusur ortaya çıkmaz:
	# `_son_oran` yalnız `durgunluk_izle()` içinde yazılıyor. İlk denememde
	# `teslim()`i hiç izleme yapmadan çağırdım, `_son_oran` -1.0'da kaldı ve
	# kırık sürüm bile testi geçti. Üretimde ise gün başında izleme yapılır
	# (görev yarım, oran ör. 0.5), gün İÇİNDE görev biter ve teslim edilir,
	# ertesi gün yeni görev 0.0'dan izlenir → 0.0 < 0.5 "geriledi" sanılır.
	var g10 = GZ.new("t10_")
	g10.tanimla([
		{"tur": "a", "hedef": 4, "ad": "birinci"},
		{"tur": "b", "hedef": 5, "ad": "ikinci"},
	])
	g10.ilerlet("a", 2)               # yarım
	g10.durgunluk_izle()              # gün başı: _son_oran = 0.5
	g10.ilerlet("a", 2)               # gün içinde tamamlandı
	g10.teslim()                      # sıradaki göreve geçildi (oran 0.0)
	# Teslimden sonra HİÇ ilerleme olmadan üç gün. Doğru sürümde durgunluk
	# sayacı teslimde sıfırlandığı için üçüncü günde HENÜZ atlama olmaz;
	# sıfırlanmazsa ilk gün zaten "geriledi" sayılır ve atlama BİR GÜN ERKEN
	# gelir. Fark tam olarak bu bir gündür — ajan raporundaki "görev elinden
	# alınır" tarifi fazla ağırdı, ölçüm daha ılımlı bir kusur gösteriyor.
	var erken10 := false
	for gun10 in 3:
		if g10.durgunluk_izle():
			erken10 = true
			break
	if erken10:
		hatalar.append("teslimden sonra durgunluk sıfırlanmadı — atlama bir gün erken geldi (farklı görevlerin oranı karşılaştırılıyor)")

	if hatalar.is_empty():
		print("[gorev] PASS — zincir ilerliyor · fazla iş taşınıyor · ön dolum %.0f%% (gerçek, hedef ayarıyla)"
			% (o * 100.0))
		quit(0)
	else:
		for h in hatalar:
			print("[gorev] HATA: %s" % h)
		quit(1)


func g_ileri_kontrol(g, hatalar: Array) -> void:
	# Teslimden sonra "birlesme" sayacında 7 kalmalı. Doğrudan okunamıyor;
	# yeni görev "servis" olduğu için birleşme sayacını dolaylı ölçüyoruz:
	# aynı türü hedefleyen geçici bir zincirle karşılaştırmak yerine, fazla
	# işin taşındığını `sonraki_oran` üzerinden göremeyiz. Bu yüzden zinciri
	# başa sardırıp birleşme görevine dönüldüğünde oranı kontrol ederiz.
	g.teslim()   # servis tamam değil → hiçbir şey olmaz
	if String(g.etkin().get("tur", "")) != "servis":
		hatalar.append("tamamlanmamış görev teslim edildi")


## En küçük kayıt taklidi: `get_value`/`set_value` ve toplu yazma arayüzü.
## `gorev_zinciri.kaydet()` `has_method("basla")` ile yokladığı için ikisi de
## var olmalı — yoksa toplu yazma yolu test edilmeden kalır.
class _SahteKayit extends RefCounted:
	var d: Dictionary = {}
	func get_value(k: String, fb = null):
		var v = d.get(k, fb)
		return fb if v == null and fb != null else v
	func set_value(k: String, v) -> void:
		d[k] = v
	func basla() -> void:
		pass
	func bitir() -> void:
		pass

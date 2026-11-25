extends SceneTree
## ENERJİ + ÜÇLÜ PARA. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Enerji sistemi oyuncunun oyuna erişimini KISITLAR. Yanlış çalışan bir
## kısıtlama, kusurların en pahalısıdır: oyuncu oynayamaz ve sebebini göremez.
##
## Dört sessiz felaket ölçülüyor:
##   1. **Saat geriye alınırsa** damga geleceğe sıkışır → enerji BİR DAHA
##      dolmaz. Oyun kalıcı olarak kilitlenir.
##   2. **Artan süre çöpe atılırsa** sık açan oyuncu daha yavaş dolar —
##      yani oyunu sevmek cezalandırılır.
##   3. **Doluyken damga ilerletilmezse** birikmiş "borç" harcandığı an
##      ödenir; enerji harcanmamış gibi geri gelir, sistem hiç kısıtlamaz.
##   4. **Kısmi ödeme** yapılırsa oyuncunun parası gider, mal gelmez.
##
## Test gerçek saati BEKLEMEZ; zamanı parametreyle verir. Yoksa tam dolumu
## ölçmek 3 saat 20 dakika sürerdi.

const EKO := preload("res://addons/umuty_engine/scripts/ekonomi.gd")

## NOT — ÖLÇÜM `_process`'TE: `_initialize()` çalışırken autoload'lar (SaveBus)
## henüz ağaca eklenmemiş oluyor ve erişim testi ASAR (çökmez — SIGALRM ile
## zaman aşımına düşer, ki teşhisi çok daha zordur). Depodaki diğer testler de
## bu yüzden birkaç kare bekliyor.
var _f := 0

func _process(_d: float) -> bool:
	_f += 1
	if _f < 4:
		return false
	var hatalar: Array[String] = []
	var sb := root.get_node("/root/SaveBus")
	var e := EKO.new(sb, "test_")

	# ── 0a) TEMİZ KURULUM — ÜRETİMİN GERÇEK YOLU ───────────────────────────
	#
	# BU ÖLÇÜT SONRADAN EKLENDİ VE BİR FELAKETİ YAKALADI.
	# Aşağıdaki bütün senaryolar `enerji_damga`yı ELLE tohumluyor. Üretimde
	# öyle bir adım YOK: yeni oyuncuda anahtar hiç yazılmamıştır. O yol hiç
	# test edilmediği için, yazma çoğalmasını önleyen bir düzeltme damganın
	# tohumlandığı TEK yeri kapattı ve **enerji temiz kurulumda sonsuza
	# kadar dondu** — hiçbir test görmedi.
	#
	# Ders: testin kurulumu üretimin yapmadığı bir şeyi yapıyorsa, o yol
	# test edilmemiş demektir. Bu ölçüt hiçbir şey tohumlamaz.
	var T0 := 5_000_000.0
	sb.set_value("temiz_enerji", 60)          # yarı dolu
	sb.set_value("temiz_enerji_damga", null)  # damga YOK — üretimdeki gibi
	var temiz = EKO.new(sb, "temiz_")
	var t_ilk := int(temiz.enerji(T0))
	if t_ilk != 60:
		hatalar.append("temiz kurulumda ilk okuma enerjiyi değiştirdi: %d" % t_ilk)
	# 10 dakika sonra tam 5 enerji gelmeli. Gelmezse sistem ÖLÜ.
	var t_sonra := int(temiz.enerji(T0 + 600.0))
	if t_sonra != 65:
		hatalar.append("TEMİZ KURULUMDA ENERJİ DOLMUYOR: 10 dk sonra %d (65 olmalıydı) — sistem ölü"
			% t_sonra)

	# ── 0) SABİTLER TUTARLI MI ─────────────────────────────────────────────
	# 100 × 120 sn = 12.000 sn = 3 sa 20 dk. Referansın sayısı.
	var dolum: float = EKO.tam_dolum_saniye()
	if absf(dolum - 12000.0) > 0.1:
		hatalar.append("tam dolum %.0f sn — 12000 (3s20dk) olmalı" % dolum)

	var T := 1_000_000.0   # sahte "şimdi"
	sb.set_value("test_enerji", 100)
	sb.set_value("test_enerji_damga", T)

	# ── 1) TAVAN AŞILMIYOR ─────────────────────────────────────────────────
	e.enerji_ekle(50, T)
	if e.enerji(T) != 100:
		hatalar.append("tavan aşıldı: %d" % e.enerji(T))

	# ── 2) HARCAMA ─────────────────────────────────────────────────────────
	if not e.harca(30, T) or e.enerji(T) != 70:
		hatalar.append("harcama yanlış: %d (70 olmalı)" % e.enerji(T))
	if e.harca(1000, T):
		hatalar.append("yetersiz enerjiyle harcama BAŞARILI döndü")
	if e.enerji(T) != 70:
		hatalar.append("başarısız harcama enerjiyi değiştirdi: %d" % e.enerji(T))

	# ── 3) DOLUM HIZI ──────────────────────────────────────────────────────
	# 70'ten 10 dakika sonra (600 sn) tam 5 enerji gelmeli.
	if e.enerji(T + 600.0) != 75:
		hatalar.append("10 dakikada %d enerji geldi — 5 olmalıydı (toplam 75, gelen %d)"
			% [e.enerji(T + 600.0) - 70, e.enerji(T + 600.0)])

	# ── 4) ARTAN SÜRE KORUNUYOR MU — sık açan cezalanmamalı ────────────────
	sb.set_value("test_enerji", 0)
	sb.set_value("test_enerji_damga", T)
	# Onar kez, her seferinde 119 saniye ilerleyerek oku (dolum sınırının
	# hemen altı). Damga her okumada şimdiye çekilseydi HİÇ enerji gelmezdi.
	var t2 := T
	for i in 10:
		t2 += 119.0
		e.enerji(t2)
	var beklenen := int((t2 - T) / 120.0)
	if e.enerji(t2) != beklenen:
		hatalar.append("sık okuma dolumu bozdu: %d enerji, %d olmalıydı — artan süre çöpe atılıyor"
			% [e.enerji(t2), beklenen])

	# ── 5) SAAT GERİYE ALINDI — kalıcı kilit tuzağı ────────────────────────
	sb.set_value("test_enerji", 40)
	sb.set_value("test_enerji_damga", T)
	e.enerji(T - 100000.0)             # oyuncu saati geri aldı
	if e.enerji(T - 100000.0) != 40:
		hatalar.append("saat geri alınınca enerji değişti: %d" % e.enerji(T - 100000.0))
	# Saat düzeldikten sonra dolum YENİDEN çalışmalı.
	var sonra := e.enerji(T - 100000.0 + 600.0)
	if sonra != 45:
		hatalar.append("saat geri alındıktan sonra dolum durdu: %d (45 olmalıydı) — KALICI KİLİT"
			% sonra)

	# ── 6) DOLUYKEN BORÇ BİRİKMİYOR ────────────────────────────────────────
	sb.set_value("test_enerji", 100)
	sb.set_value("test_enerji_damga", T)
	e.enerji(T + 50000.0)              # doluyken uzun süre geçti
	e.harca(10, T + 50000.0)
	if e.enerji(T + 50000.0) != 90:
		hatalar.append("doluyken biriken borç harcamayı geri ödedi: %d (90 olmalı) — sistem hiç kısıtlamaz"
			% e.enerji(T + 50000.0))

	# ── 7) GERİ SAYIM ──────────────────────────────────────────────────────
	sb.set_value("test_enerji", 50)
	sb.set_value("test_enerji_damga", T)
	var kalan: float = e.sonraki_enerjiye(T + 30.0)
	if absf(kalan - 90.0) > 1.0:
		hatalar.append("geri sayım %.1f sn — 90 olmalıydı" % kalan)
	sb.set_value("test_enerji", 100)
	sb.set_value("test_enerji_damga", T)
	if e.sonraki_enerjiye(T) != 0.0:
		hatalar.append("doluyken geri sayım sıfır değil")

	# ── 8) ÜÇLÜ PARA ───────────────────────────────────────────────────────
	for ad in EKO.PARALAR:
		sb.set_value("test_para_" + ad, 0)
	e.para_ekle("coin", 100)
	e.para_ekle("elmas", 5)
	e.para_ekle("malzeme", 20)
	if e.para("coin") != 100 or e.para("elmas") != 5 or e.para("malzeme") != 20:
		hatalar.append("para ekleme yanlış")
	if e.para("yok_boyle_para") != 0:
		hatalar.append("tanımsız para sıfır dönmedi")
	e.para_ekle("coin", -500)          # eksiye düşmemeli
	if e.para("coin") != 0:
		hatalar.append("para eksiye düştü: %d" % e.para("coin"))

	# ── 9) ATOMİK ÖDEME — kısmi ödeme oyuncunun parasını yer ───────────────
	# BAKİYELER AÇIKÇA KURULUR. Önceki bölümden devreden elmas yüzünden bu
	# ölçüt bir kez yanlış düştü — testin kendi hatasıydı, kodun değil.
	# Örtük durum, testi kodun kendisi kadar kırılgan yapar.
	for ad2 in EKO.PARALAR:
		sb.set_value("test_para_" + ad2, 0)
	e.para_ekle("coin", 50)
	e.para_ekle("elmas", 1)
	# elmas yetmiyor: HİÇBİRİ düşmemeli
	if e.ode_coklu({"coin": 10, "elmas": 99}):
		hatalar.append("yetersiz bakiyeyle çoklu ödeme BAŞARILI döndü")
	if e.para("coin") != 50 or e.para("elmas") != 1:
		hatalar.append("başarısız çoklu ödeme kısmen düştü: coin %d, elmas %d — oyuncunun parası yendi"
			% [e.para("coin"), e.para("elmas")])
	if not e.ode_coklu({"coin": 10, "elmas": 1}):
		hatalar.append("yeterli bakiyeyle çoklu ödeme başarısız")
	if e.para("coin") != 40 or e.para("elmas") != 0:
		hatalar.append("başarılı çoklu ödeme yanlış düştü")

	if hatalar.is_empty():
		print("[ekonomi] PASS — tam dolum %.0f sn (3s20dk) · dolum hızı · saat geri alma · borç yok · atomik ödeme"
			% dolum)
		quit(0)
	else:
		for h in hatalar:
			print("[ekonomi] HATA: %s" % h)
		quit(1)
	return true

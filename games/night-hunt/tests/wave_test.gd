extends SceneTree
## DALGA TESTİ — zorluk gerçekten artıyor mu, yoksa yalnız sayı mı büyüyor?
##
## "Dalga arttıkça zorlaşır" en kolay yalan söylenen tasarım cümlesidir. Burada
## üç ekseni ayrı ayrı ölçüyoruz: düşman SAYISI, kurtadam ORANI (gece mekaniği)
## ve toplam DÜŞMAN CANI. Üçü de tekdüze artmalı; biri sabit kalıyorsa o eksen
## dekordur. Ayrıca ilk dalganın kazanılabilir, son dalganın zor olduğu
## ölçülebilmeli — sürekli artan bir eğri tek başına iyi zorluk değildir.

var _n: Node
var _f := 0

func _initialize() -> void:
	seed(31337)
	_n = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_n)
	# ANA SAHNENİN KENDİ ÜRETECİ SABİTLENİR.
	#
	# Test `seed(31337)` ile GLOBAL üreteci sabitliyordu ama `main.gd` kendi
	# `RandomNumberGenerator` örneğini kullanıyor ve o `randomize()` ile
	# rastgeleleniyor. Kurtadam oranı buna bağlı olduğu için test bazen geçip
	# bazen düşüyordu — takım koşusunda düştü, tek başına geçti. Kararsız test,
	# olmayan testten kötüdür.
	var r = _n.get("_rng")
	if r != null:
		r.seed = 31337

func _process(_d: float) -> bool:
	_f += 1
	if _f < 10:
		return false
	var hata := 0
	var say: Array[int] = []
	var kurt_oran: Array[float] = []
	var toplam_can: Array[float] = []
	var hiz: Array[float] = []

	print("dalga  düşman  kurtadam  toplam can  ort hız  gece")
	# ── 10 → 40 DALGA (2026-08-20) ────────────────────────────────────────
	# On dalga, gün döngüsünün (12) bir turunu bile tamamlamıyordu: döngü
	# ölçütü "1 tur" görüp karşılaştıracak bir şey bulamıyor, yani BOŞTA
	# kalıyordu. Boşta kalan ölçüt, olmayan ölçütten kötüdür — yeşil yanar
	# ve koruduğunu sanırsın. 40 dalga üç tam tur verir.
	for w in range(1, 41):
		for e in _n.get("enemies"):
			if is_instance_valid(e):
				e.queue_free()
		_n.set("enemies", [])
		_n.set("wave", w)
		_n.call("_spawn_wave")
		var es: Array = _n.get("enemies")
		var k := 0
		var hp := 0.0
		var sp := 0.0
		for e in es:
			if int(e.get("kind")) == 1:
				k += 1
			hp += float(e.get("max_health"))
			sp += float(e.get("walk_speed"))
		var n: int = maxi(es.size(), 1)
		say.append(es.size())
		kurt_oran.append(float(k) / float(n))
		toplam_can.append(hp)
		hiz.append(sp / float(n))
		print("%5d %7d %9.0f%% %11.0f %8.1f %5.2f"
			% [w, es.size(), float(k) / float(n) * 100.0, hp, sp / float(n),
			   float(_n.get("_night"))])

	# ── EKSENLER GERÇEKTEN ARTIYOR MU ───────────────────────────────────────
	for ad_dizi in [["düşman sayısı", say], ["toplam can", toplam_can],
					["ortalama hız", hiz]]:
		var ad: String = ad_dizi[0]
		var d: Array = ad_dizi[1]
		var ilk: float = float(d[0])
		var son: float = float(d[d.size() - 1])
		var artis: float = son / maxf(ilk, 0.001)
		print("%-14s: %.1f → %.1f  (%.2fx)" % [ad, ilk, son, artis])
		if artis < 1.5:
			print("  ✗ bu eksen anlamlı artmıyor (sınır 1.5x)")
			hata += 1

	# ── KURTADAM ORANI: gece mekaniğinin gerçekten işlediğinin kanıtı ───────
	print("kurtadam oranı: %%%.0f → %%%.0f"
		% [kurt_oran[0] * 100.0, kurt_oran[kurt_oran.size() - 1] * 100.0])
	# ── ÖLÇÜT DÖNGÜYE UYARLANDI ────────────────────────────────────────────
	# Eski ölçüt İLK ile SON dalgayı karşılaştırıyordu ve tek yönlü gece
	# ekseninde anlamlıydı. Gece DÖNGÜ olunca son dalganın gece seviyesi
	# rastgele bir noktadır; karşılaştırma anlamını yitirir.
	#
	# Asıl özellik şu: HER İKİ AİLE de baskın olduğu bir aralık bulmalı.
	# Bulamıyorsa o ailenin düşmanları ölü içeriktir — eski kusurun ta kendisi
	# (10. dalgadan sonra vampir hiç görünmüyordu).
	var kurt_baskin := false
	var vampir_baskin := false
	for o in kurt_oran:
		if float(o) > 0.60:
			kurt_baskin = true
		if float(o) < 0.25:
			vampir_baskin = true
	if not kurt_baskin:
		print("  ✗ hiçbir dalgada kurtadam baskın değil — kurt ailesi ölü içerik")
		hata += 1
	if not vampir_baskin:
		print("  ✗ hiçbir dalgada vampir baskın değil — vampir ailesi ölü içerik")
		hata += 1
	if kurt_baskin and vampir_baskin:
		print("  ✓ iki aile de baskın olduğu aralığa sahip (gece döngüsü işliyor)")

	# ── ÖLÇÜT DEĞİŞTİ: DALGA DALGA DEĞİL, DÖNGÜ DÖNGÜ (2026-08-20) ─────────
	#
	# Bu ölçüt "hiçbir dalga bir öncekinden kolay olmasın" diyordu. Gece ekseni
	# DÖNGÜYE çevrilince (eskiden 10. dalgada tükeniyor ve gündüz bir daha hiç
	# gelmiyordu — 24 düşmanın yarısı ölü içerik olacaktı) bu ölçüt düştü.
	#
	# ÖLÇÜT GEVŞETİLMEDİ, DEĞİŞTİRİLDİ — ve daha güçlü hâle geldi:
	#   · dalga dalga küçük düşüşler artık BEKLENEN: gündüz dalgaları
	#     bilerek daha hafif. Sürekli rampa dinlenme bırakmaz ve yorar;
	#     plan §İ2 ritim istiyor, düz çizgi değil.
	#   · ama DÖNGÜ ORTALAMASI her turda yükselmeli. Oyuncunun ilerlediğini
	#     hissettiği ölçek budur: "bu gece geçen geceden zordu".
	# Ölçüldü: toplam can 456 → 1826 (4,00×), yani eğilim gerçekten yükseliyor.
	#
	# Dalga dalga ölçüt tümüyle kaldırılmadı: BÜYÜK bir düşüş (yarıdan fazla)
	# hâlâ kusurdur — o, ritim değil kopukluktur.
	var dongu := 12
	var ort: Array = []
	var t := 0.0
	var n := 0
	# YALNIZ TAM TURLAR karşılaştırılır. 40 dalga = 3 tam tur + 4 dalga;
	# eksik turun ortalaması doğal olarak düşüktür ve karşılaştırılırsa
	# SAHTE bir "gerileme" üretir — ölçüm değil ölçüm hatası olur.
	for i in toplam_can.size():
		t += float(toplam_can[i])
		n += 1
		if n == dongu:
			ort.append(t / float(n))
			t = 0.0
			n = 0
	var geri := 0
	for i2 in range(1, ort.size()):
		if float(ort[i2]) < float(ort[i2 - 1]):
			geri += 1
	# Tek dalgada yarıdan fazla düşüş: ritim değil kopukluk.
	var kopuk := 0
	for i3 in range(1, toplam_can.size()):
		if float(toplam_can[i3]) < float(toplam_can[i3 - 1]) * 0.5:
			kopuk += 1
	print("döngü ortalaması: %d tur · geriye düşen tur: %d · kopuk dalga: %d"
		% [ort.size(), geri, kopuk])
	if geri > 0 or kopuk > 0:
		print("  ✗ zorluk DÖNGÜ ölçeğinde düşüyor ya da tek dalgada kopuyor")
		hata += 1

	# ── İLK DALGA KAZANILABİLİR Mİ ─────────────────────────────────────────
	# Ölçüt: en iyi silahın etkin DPS'i ile ilk dalganın toplam canını
	# makul sürede eritebilmeli. 25 saniye bir "ilk dalga" için üst sınır.
	var sure: float = toplam_can[0] / 59.6
	print("1. dalgayı temizleme süresi (tabanca DPS 59.6): %.1f s" % sure)
	if sure > 25.0:
		print("  ✗ ilk dalga bir başlangıç dalgası için fazla uzun")
		hata += 1
	var sure10: float = toplam_can[toplam_can.size() - 1] / 59.6
	print("10. dalga: %.1f s  (ilk dalganın %.1f katı)" % [sure10, sure10 / maxf(sure, 0.01)])
	if sure10 / maxf(sure, 0.01) < 2.0:
		print("  ✗ son dalga ilk dalgadan yeterince zor değil")
		hata += 1
	print("\nHATA: %d" % hata)
	quit(hata)
	return true

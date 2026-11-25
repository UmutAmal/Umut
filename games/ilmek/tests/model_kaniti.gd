extends SceneTree
## İLMEK — MODEL KANITI.
##
## ═══════════════════════════════════════════════════════════════════════════
## NE KANITLIYOR
## ═══════════════════════════════════════════════════════════════════════════
## `scripts/core/kural.gd` ile `tools/qa/denge_bp.py`nin "mekik_secim"
## kısıtı AYNI KURALI uyguluyor. Oyunun özgünlük iddiası o kapının
## yargısına dayanıyor (E3 → GEÇTİ 3/3); kural ayrışırsa yargı BU OYUN
## İÇİN GEÇERSİZ olur ve kimse fark etmez.
##
## ⚠ TOHUM DİZİSİ KARŞILAŞTIRILAMAZ, KURAL KARŞILAŞTIRILIR.
## Python'un `random` modülü ile Godot'un `RandomNumberGenerator`u farklı
## üreteçler; aynı tohumdan aynı diziyi BEKLEMEK yanlış olurdu. Bu yüzden
## test RASTGELELİĞİ DIŞARIDA BIRAKIYOR: betiklenmiş bir hamle dizisi
## (parça · iplik · konum) iki tarafta da elle sürülüyor ve SONUÇ
## karşılaştırılıyor. Payanda'da da aynı desen kullanıldı.
##
## Aşağıdaki tablo `tools/qa/denge_bp.py` modelinden ÜRETİLDİ (2026-11-19):
##
##     adım                               puan  doluluk
##     p5 renk0 (0,0)  yatay dörtlü          0        4
##     p5 renk1 (0,4)  satır DOLU, 2 iplik   0        8   ← GİTMEZ
##     p0 renk2 (1,0)                        0        9
##     p0 renk0 (1,1)                        0       10
##     p1 renk1 (1,2)                        0       12
##     p1 renk2 (1,4)                        0       14
##     p1 renk0 (1,6)  satır DOLU, 3 iplik   8        8   ← GİDER
##
## İkinci satır bu oyunun TEK CÜMLESİNİ sınıyor: dolu bir sıra iki iplikle
## gitmiyor. O satır yeşil kalırsa kural yaşıyordur.

const Kural := preload("res://scripts/core/kural.gd")

## (parça indisi, iplik, satır, sütun, beklenen puan, beklenen doluluk)
const TABLO := [
	[5, 0, 0, 0, 0, 4],
	[5, 1, 0, 4, 0, 8],
	[0, 2, 1, 0, 0, 9],
	[0, 0, 1, 1, 0, 10],
	[1, 1, 1, 2, 0, 12],
	[1, 2, 1, 4, 0, 14],
	[1, 0, 1, 6, 8, 8],
]

var _gecti := 0
var _kaldi := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
		print("  ✓ %s" % ad)
	else:
		_kaldi += 1
		# ⚠ KÜÇÜK HARF "başarısız". `run_tests.FAIL_MARKERS` büyük harfli
		# biçimi arıyor ve özet satırındaki "0 BAŞARISIZ" bile testi
		# düşürüyordu (depo bunu bir kez ödedi).
		print("  ✗ %s — başarısız" % ad)


## ⚠ `_initialize()`, `_init()` DEĞİL — VE BU BİR KUSURDAN ÖĞRENİLDİ.
## `_init()` betik NESNESİ kurulurken çalışır: o anda SceneTree henüz
## otomatik yüklemeleri (`Loc`, `SaveBus`) kaydetmemiştir ve onlara
## başvuran HER betik "Identifier not found: Loc" ile DERLENEMEZ. Hata
## testte değil, testin yüklediği `main.gd`de patlar; mesaj yanıltıcıdır.
## Testler `_init()` ile yazıldığında üçü de geçiyordu — çünkü o sırada
## `main.gd` hiçbir otomatik yüklemeye başvurmuyordu. Dil düğmesi
## (`Loc.toggle()`) eklenince üç test birden, ilgisiz görünen bir derleme
## hatasıyla düştü. `_initialize()` SceneTree hazır olduktan sonra çağrılır
## (payanda'daki desen).


func _initialize() -> void:
	print("── İLMEK MODEL KANITI ──")
	var k = Kural.new()
	k.kur(12345, 8)

	# ── 1. PERMÜTASYON: ÜÇ TEKLİF ÜÇ FARKLI İPLİK ────────────────────────
	# ⚠ Bu, E3'ü E'den ayıran TEK şey. Bozulursa oyun sessizce E'ye döner:
	# mutlak puan tabanın %57'sinden %38'ine iner, tıkalı hat yükü 0,15'ten
	# 0,48'e çıkar — ve hiçbir kapı bunu göstermez.
	var tekil := {}
	for r in k.renkler:
		tekil[r] = true
	_say("üç teklif üç FARKLI iplik taşıyor", tekil.size() == Kural.RENK)
	_say("teklif sayısı iplik sayısına eşit", Kural.TEKLIF == Kural.RENK)

	# Yirmi yenilemede de permütasyon bozulmamalı.
	var hep_farkli := true
	for i in 20:
		k._yenile()
		var t2 := {}
		for r in k.renkler:
			t2[r] = true
		if t2.size() != Kural.RENK:
			hep_farkli = false
			break
	_say("yirmi yenilemede de permütasyon korunuyor", hep_farkli)

	# ── 2. KAPI ARACIYLA AYNI SAYILAR ────────────────────────────────────
	k.kur(1, 8)
	var tum_dogru := true
	var ilk_hata := ""
	for adim in TABLO:
		# Betiklenmiş hamle: teklifi elle kuruyoruz, rastgelelik devre dışı.
		# ⚠ TİPLİ DİZİ: `teklif` ile `renkler` `Array[int]`. Düz bir dizi
		# atamak çalışma anında "Invalid assignment" veriyor ve test
		# SESSİZCE yarıda kalıyor (çıkış kodu 0, "PASS" basılmıyor).
		var t_: Array[int] = [int(adim[0]), -1, -1]
		var r_: Array[int] = [int(adim[1]), 0, 0]
		k.teklif = t_
		k.renkler = r_
		var p: float = k.koy(0, int(adim[2]), int(adim[3]))
		var d: int = k.doluluk()
		if p != float(adim[4]) or d != int(adim[5]):
			tum_dogru = false
			if ilk_hata == "":
				ilk_hata = ("p%d iplik%d (%d,%d): puan %.0f (beklenen %d) · "
						+ "doluluk %d (beklenen %d)") % [
						int(adim[0]), int(adim[1]), int(adim[2]), int(adim[3]),
						p, int(adim[4]), d, int(adim[5])]
		# Teklif tükenince model kendi kendini yeniler; betikli dizide
		# bunu istemiyoruz çünkü sıradaki adımı biz kuruyoruz.
	if not tum_dogru:
		print("    ilk sapma: " + ilk_hata)
	_say("yedi adımın yedisi kapı aracıyla aynı sonucu verdi", tum_dogru)

	# ── 3. TEK CÜMLE: İKİ İPLİKLE GİTMEZ, ÜÇ İPLİKLE GİDER ───────────────
	k.kur(2, 8)
	# Satır 0'ı iki iplikle doldur.
	for t in 8:
		k.tahta[t] = 0 if t < 4 else 1
	_say("dolu ama İKİ iplikli satır tıkalı sayılıyor",
			k.tikali_hatlar().size() == 1)
	var eksik := k.eksik_iplikler(k.tikali_hatlar()[0])
	_say("eksik ipliğin kimliği bildiriliyor (arayüz bunu gösterecek)",
			eksik.size() == 1 and eksik[0] == 2)
	# Bir hücreyi üçüncü ipliğe çevir — artık gitmeli.
	k.tahta[3] = 2
	_say("üçüncü iplik gelince hat tıkalı olmaktan çıkıyor",
			k.tikali_hatlar().is_empty())

	# ── 4. GEÇERSİZ HAMLE SESSİZCE YUTULMUYOR ────────────────────────────
	k.kur(3, 8)
	var t3: Array[int] = [0, -1, -1]
	var r3: Array[int] = [0, 0, 0]
	k.teklif = t3
	k.renkler = r3
	_say("tahta dışına koymak −1 döndürüyor", k.koy(0, 99, 99) == -1.0)
	# ⚠ ARADA `_yenile()` GİRİYOR — VE İLK YAZIMDA BU ÖLÇÜMÜ BOZUYORDU.
	# İlk `koy()` son teklifi de harcadığı için `_yenile()` çalışıyor ve
	# `teklif` ÜÇ RASTGELE parçayla doluyor. Zincirin ikinci `koy(0,0,0)`
	# çağrısı artık kurduğumuz TEKLİ parçayı değil, o rastgele parçayı
	# deniyordu: −1 dönüyordu ama sebebi "hücre dolu" olmayabilirdi
	# (parça taşmış da olabilir). Satır yeşildi, ölçtüğü şey başkaydı.
	# Teklif açıkça yeniden kuruluyor; artık tek değişken HÜCRENİN DOLU
	# OLMASI.
	_say("boş hücreye koymak 0 döndürüyor (temizlik yok)",
			k.koy(0, 0, 0) == 0.0)
	_say("(0,0) gerçekten doldu", k.tahta[0] != Kural.BOS)
	var t4: Array[int] = [0, -1, -1]
	var r4: Array[int] = [0, 0, 0]
	k.teklif = t4
	k.renkler = r4
	_say("DOLU hücreye aynı parçayı koymak −1 döndürüyor",
			k.koy(0, 0, 0) == -1.0)
	# Karşıt sinama: aynı parça BOŞ bir hücreye konabiliyor olmalı, yoksa
	# −1'in sebebi "hücre dolu" değil "parça hiç konamıyor" olurdu.
	k.teklif = t4.duplicate()
	k.renkler = r4.duplicate()
	_say("KARŞIT — aynı parça BOŞ hücreye konuyor",
			k.koy(0, 1, 1) == 0.0)

	# ── 5. TIKANMA GERÇEKTEN BİTİRİYOR ───────────────────────────────────
	k.kur(4, 8)
	for h in k.tahta.size():
		k.tahta[h] = 0
	k.tahta[0] = Kural.BOS      # tek boş hücre
	var t5: Array[int] = [5, 5, 5]   # yatay dörtlü — tek hücreye sığmaz
	k.teklif = t5
	_say("hiçbir parça sığmıyorsa tıkanma bildiriliyor", k.tikandi_mi())
	var t6: Array[int] = [0, -1, -1]  # tekli parça sığar
	k.teklif = t6
	_say("sığan tek parça varsa tıkanma YOK", not k.tikandi_mi())

	print("\n%d geçti · %d kaldı" % [_gecti, _kaldi])
	if _kaldi == 0:
		print("PASS")
	quit(0 if _kaldi == 0 else 1)

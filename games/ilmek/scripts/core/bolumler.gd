class_name IlmekBolumler
extends RefCounted
## İLMEK — BÖLÜM TABLOSU. ELLE KURULMUŞ, ÇÖZÜLEBİLİRLİĞİ KANITLI TAHTALAR.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU MOD VAR
## ═══════════════════════════════════════════════════════════════════════════
## Pazar taraması (`docs/YENI_PROJELER_ARGE.md` §0.1) ikinci kuşak block
## puzzle oyunlarının ayırt edici özelliğini şöyle tarif ediyor: PROBLEM
## BAŞTAN GÖRÜNÜR. Sonsuz kipte oyuncu rastgele bir akışa tepki verir;
## bölüm kipinde tahta hazır gelir, hedef yazılıdır ve oyuncu kaç hamlede
## çözeceğini BİLİR. İki ayrı oyun hissi, tek mekanik.
##
## ⚠ TAHTALAR ELLE KURULDU, RASTGELE ÜRETİLMEDİ. Rastgele bir tahta
## "problem" değil GÜRÜLTÜdür. Sekiz desenin her biri BİR ŞEY öğretiyor:
## kuralın kendisi · iki ayrı eksik · sütun · kesişme · tıkalı hattı bozma ·
## dar alan · çoklu hedef · sıkışık bütçe.
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ "ÇÖZÜLEBİLİR" BURADA BİR İDDİA DEĞİL, BİR KANITTIR
## ═══════════════════════════════════════════════════════════════════════════
## `kanit` alanı, ARANIP BULUNMUŞ bir çözümün hamle sayısıdır. Arama
## `tools/bolum_ara.gd` ile yapıldı ve arayıcı `IlmekKural`ın KENDİSİNİ
## kullanıyor — ayrı bir model yazmak iki modelin bir gün sessizce
## ayrışması demekti (`umuty-sessiz-yol-kusurlari`).
##
## Kanıt BİR KEZ alınıp unutulmuyor: `tests/bolum_test.gd` her koşuda
## sekiz bölümü yeniden çözüyor. Yani `kural.gd`de bir sabit değişirse
## bölümler ya yeniden kanıtlanır ya test kırılır. Çözülemeyen bir bölüm
## oyuncunun gözünde oyunun bozulmasıdır ve bunu fark etmenin başka yolu
## yoktur.
##
## ⚠ BÜTÇE = KANIT + 1. İlk aramada yalnız üst sınır vardı ve sekiz bölüm
## de "çözülebilir" çıkmıştı — ama bölüm 4 beş hamlelik bütçede BİR
## hamlede bitiyordu. Damga geçmişti, ortada bulmaca yoktu. Bütçe artık
## her bölümün kendi kanıtından türüyor: bir hamle merhamet, fazlası yok.

const BOS := -1

## Tahta deseni — '.' boş · 'r' kök boya · 'b' çivit · 'y' safran.
## ⚠ `tools/bolum_ara.gd` İÇİNDEKİ DESENLERLE BİREBİR AYNI OLMAK ZORUNDA.
## Ayrışırsa kanıt başka bir tahtaya ait olur ve hiçbir şey bunu söylemez;
## `tests/bolum_test.gd` iki listeyi KARŞILAŞTIRMIYOR, BURADAKİNİ yeniden
## çözüyor — yani kanıt her koşuda bu desen üzerinden tazeleniyor.
const DESENLER: Array = [
	# 1 — KURALIN KENDİSİ: sıra dolmaya yakın ama SAFRAN hiç yok.
	["........", "........", "........", "........",
	 "........", "........", "........", "rbrbrb.."],
	# 2 — İKİ SIRA, İKİ FARKLI EKSİK: üstte safran, altta çivit eksik.
	["........", "........", "........", "........",
	 "........", "rbrbrb..", "........", "ryryry.."],
	# 3 — SÜTUN: eksiklik dikeyde de olur, göz oraya alışkın değil.
	["r.......", "b.......", "r.......", "b.......",
	 "r.......", "b.......", "........", "........"],
	# 4 — TIKALI HAT: sıra DOLU ama iki iplik taşıyor, GİTMİYOR.
	#     Dolu sıraya parça konamaz; oyuncu kesişen sütunu açmalı.
	["........", "..r.....", "..b.....", "rbrbrbrb",
	 "..b.....", "..r.....", "........", "........"],
	# 5 — TIKALI HAT + DAĞINIK MALZEME: çözüm aşağıda kuruluyor.
	["........", "........", "........", "rbrbrbrb",
	 "........", "........", "..ryb...", "..bry..."],
	# 6 — DAR ALAN: tahta yarı dolu, yerleşecek yer az.
	["ryb.ryb.", "byr.byr.", "........", "ryb.ryb.",
	 "byr.byr.", "........", "rb.yrb.y", "........"],
	# 7 — İKİ TIKALI SIRA: ikisi de dolu, ikisi de gitmiyor.
	["........", "rbrbrbrb", "........", "ybybybyb",
	 "........", "........", "rybryb..", "........"],
	# 8 — SIKIŞIK: tıkalı sıra + dolu tahta + dar bütçe.
	["rbyrby..", "........", "ybrybr..", "........",
	 "brybry..", "........", "rbrbrbrb", "........"],
]

## Her bölümün künyesi. `kanit` = bulunmuş çözümün hamle sayısı (ÖLÇÜLDÜ,
## tahmin değil); `hamle` = oyuncunun bütçesi.
const BOLUMLER: Array = [
	{"tohum": 90001, "hedef": 1, "hamle": 2, "kanit": 1},
	{"tohum": 91000, "hedef": 2, "hamle": 5, "kanit": 4},
	{"tohum": 92000, "hedef": 1, "hamle": 4, "kanit": 3},
	{"tohum": 93000, "hedef": 3, "hamle": 5, "kanit": 4},
	{"tohum": 94000, "hedef": 2, "hamle": 5, "kanit": 4},
	{"tohum": 95002, "hedef": 2, "hamle": 5, "kanit": 4},
	{"tohum": 96000, "hedef": 3, "hamle": 7, "kanit": 6},
	{"tohum": 97009, "hedef": 3, "hamle": 7, "kanit": 6},
]

const IZGARA := 8


static func sayi() -> int:
	return BOLUMLER.size()


static func kunye(no: int) -> Dictionary:
	if no < 0 or no >= BOLUMLER.size():
		return {}
	return BOLUMLER[no]


## Desen harfini iplik indeksine çevirir.
static func harf(c: String) -> int:
	match c.to_lower():
		"r":
			return 0
		"b":
			return 1
		"y":
			return 2
	return BOS


## Bölümün tahtasını kurulu bir `IlmekKural` üstüne yazar.
## ⚠ TAHTA `kur()`DAN SONRA YAZILIR. Tohum yalnız PARÇA DİZİSİNİ belirler;
## tahtayı tohumdan üretmek, aramada kullanılan tahtadan farklı bir tahta
## doğurur ve kanıt geçersiz olurdu.
static func tahtayi_yaz(kural, no: int) -> void:
	if no < 0 or no >= DESENLER.size():
		return
	var desen: Array = DESENLER[no]
	for s in desen.size():
		var sat: String = String(desen[s])
		for t in mini(sat.length(), kural.en):
			var v := harf(sat[t])
			if v != BOS:
				kural.tahta[s * kural.en + t] = v

class_name PayandaKule
extends RefCounted
## KULE MODELİ — SAF MANTIK, DÜĞÜM YOK.
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ BU DOSYA `tools/qa/denge_kule.py` MODELİNİN AYNISIDIR. AYRILAMAZ.
## ═══════════════════════════════════════════════════════════════════════════
## Oyunun özgünlük iddiası, o kapının "E · KAT İŞLEVİ GEÇTİ" yargısına
## dayanıyor. Kapı neyi ölçtüyse oyun onu uygulamak zorunda; sayılar ya da
## formül ayrışırsa kapının verdiği yargı BU OYUN İÇİN GEÇERSİZDİR.
## Bir sabiti değiştirmek isteyen önce `python3 tools/qa/denge_kule.py`
## koşturur ve `plan` politikasının `nisanci`yi hâlâ geçtiğini görür.
##
## Ölçülen sayılar (kapı çıktısı: /Volumes/ZA/.umuty-log/kule_kapi.txt):
##     TABAN_GENISLIK 1,0 · VINC_MENZIL 1,35
##     BASLANGIC_HIZ 0,055 · HIZ_ARTISI 0,0022 (kat başına)
##     devrilme eşiği: örtüşme ≤ 0,02
##     hedef oran: konut %60 · asansör %25 · su %15
##     çarpan = max(0,40 · 1,35 − sapma × 0,80)
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN SAF MANTIK (düğüm, sahne, Node3D yok)
## ═══════════════════════════════════════════════════════════════════════════
## Model başsız koşabilmeli: kapı aracı Python'da, oyun GDScript'te ve
## ikisinin AYNI sayıları üretmesi bir testle kanıtlanabilmeli
## (`tests/model_kaniti.gd`). Sahneye bağlı bir model bunu imkânsız kılardı.
##
## ⚠ Dünya BİR BOYUTLUDUR ve bu bir basitleştirme değil, türün kendisi:
## yalnız yatay hizalama önemlidir. Kule bir aralık yığınıdır.

## ── ÖLÇÜLMÜŞ SABİTLER — `denge_kule.py` ile birebir ────────────────────────
const TABAN_GENISLIK := 1.0
const VINC_MENZIL := 1.35         ## salınım genliği (blok genişliği birimi)
const BASLANGIC_HIZ := 0.055      ## faz artışı / adım
const HIZ_ARTISI := 0.0022        ## kat başına
const EN_COK_KAT := 60
const DEVRILME_ESIGI := 0.02      ## bu kadar örtüşme kalmazsa kule devrilir

enum Islev { KONUT, ASANSOR, SU }
const ISLEV_AD := ["konut", "asansor", "su"]
## ⚠ ORANLAR BİR TASARIM VARSAYIMIDIR. Kapı bu üç sayıyı değil, bunların
## KARAR ÜRETİP ÜRETMEDİĞİNİ ölçtü. Değiştirilirse kapı yeniden koşar.
const HEDEF_ORAN := [0.60, 0.25, 0.15]
## ⚠ ÇARPANIN GERÇEK ARALIĞI — ARAYÜZ BUNU OKUMALI, 1,35'İ ELLE YAZMAMALI.
## `main.gd` yüzdeyi `carpan / 1.35` diye hesaplıyordu ve iki şeyi birden
## yanlış gösteriyordu: KAT 0'da model nötr 1,0 döndürdüğü için ekranda
## "DENGE 74%" yazıyordu (hiç kat yokken!), ve en kötü denge
## 0,40/1,35 = %30 olduğu için göstergenin ALT ÜÇTE BİRİ erişilemezdi.
## Sayılar DEĞİŞMEDİ — `tools/qa/denge_kule.py:188` ile birebir aynı
## (`AYRILAMAZ` kuralı, bu dosyanın künyesi).
const CARPAN_TABAN := 0.40
const CARPAN_TEPE := 1.35

var sol := -TABAN_GENISLIK * 0.5
var sag := TABAN_GENISLIK * 0.5
var kat := 0
var alan := 0.0                   ## puan = YAŞANABİLİR ALAN (yükseklik değil)
var faz := 0.0
var hiz := BASLANGIC_HIZ
var sayac := [0, 0, 0]
var devrildi := false

## YERLEŞEN KATLARIN KÜNYESİ — çizim ve "pencereler yanıyor" bunu okur.
## Her kayıt: {sol, sag, tip, islev, carpan}
## ⚠ Model çizimi BİLMEZ; burada tutulan şey oyun durumudur, görsel değil.
## Görünüm bu listeden türer, tersi değil — böylece bir kaydı yeniden
## oynatmak (ya da başsız bir testte doğrulamak) mümkün kalır.
var katlar: Array = []

## Son yerleşimin künyesi — çöküş okunurluğu ve his katmanı buradan okur.
var son_kayma := 0.0              ## vinç merkezi ile alt katın merkezi farkı
var son_kesilen := 0.0            ## taşıp kesilen genişlik
var son_genislik := 0.0
var son_carpan := 1.0


func kur(tohum: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	sol = -TABAN_GENISLIK * 0.5
	sag = TABAN_GENISLIK * 0.5
	kat = 0
	alan = 0.0
	# Başlangıç fazı tohumdan gelir: Günlük kipte herkes AYNI kuleyi diker.
	faz = rng.randf() * TAU
	hiz = BASLANGIC_HIZ
	sayac = [0, 0, 0]
	devrildi = false
	katlar.clear()
	son_kayma = 0.0
	son_kesilen = 0.0
	son_genislik = 0.0
	son_carpan = 1.0


## Vincin ŞU ANDAKİ yatay merkezi. Oyun bunu her karede çizer; model
## zamanı `faz` üzerinden taşır, böylece kare hızından bağımsızdır.
func vinc_x() -> float:
	return sin(faz) * VINC_MENZIL


func merkez() -> float:
	return (sol + sag) * 0.5


## Bırakmadan ÖNCE beklenen genişlik — arayüz "hizalama göstergesi" bunu
## kullanır. ⚠ Oyuncuya sayı değil ÇUBUK gösterilir; sayı göstermek
## zamanlamayı aritmetiğe çevirir.
func tahmin(x: float, genislik := TABAN_GENISLIK) -> float:
	var s := maxf(sol, x - genislik * 0.5)
	var g := minf(sag, x + genislik * 0.5)
	return maxf(0.0, g - s)


## Katı bırak. `x` vincin bırakma anındaki merkezi, `islev` kat işlevi.
## Döndürür: yerleşen genişlik (0 = kule devrildi).
func koy(x: float, islev: int, genislik := TABAN_GENISLIK,
		tip := 0) -> float:
	if devrildi:
		return 0.0
	var alt_merkez := merkez()
	var s := maxf(sol, x - genislik * 0.5)
	var g := minf(sag, x + genislik * 0.5)
	var en := g - s
	son_kayma = x - alt_merkez
	son_kesilen = maxf(0.0, genislik - maxf(en, 0.0))
	son_genislik = maxf(en, 0.0)
	if en <= DEVRILME_ESIGI:
		# ⚠ ÇÖKÜŞ SEBEBİ SAKLANIR, ÇÜNKÜ EKRANDA GÖSTERİLECEK. Oyuncu neden
		# devrildiğini tahmin etmemeli (GDD §7). `son_kayma` ve
		# `son_kesilen` çöküş ekranının iki sayısıdır.
		devrildi = true
		return 0.0
	sol = s
	sag = g
	kat += 1
	hiz = BASLANGIC_HIZ + HIZ_ARTISI * kat
	# ⚠ FAZ BIRAKIŞTA SIÇRAR. Kapı modelinde `faz += hiz * 12` var ve bu
	# bir tasarım kararıdır: yeni kat, vinç salınımının rastgele bir
	# noktasından başlar; oyuncu bir öncekinin ritmini EZBERLEYEMEZ.
	faz += hiz * 12.0
	if islev >= 0 and islev < sayac.size():
		sayac[islev] += 1
	son_carpan = islev_carpani()
	alan += en * son_carpan
	katlar.append({"sol": s, "sag": g, "tip": tip, "islev": islev,
			"carpan": son_carpan})
	return en


## İşlev dengesi puanı ÖLÇEKLER — kapı ne ölçtüyse o.
## sapma 0 → ×1,35 · sapma 1,0 → ×0,55 · taban ×0,40
func islev_carpani() -> float:
	if kat == 0:
		return 1.0
	var sapma := 0.0
	for i in ISLEV_AD.size():
		sapma += absf(float(sayac[i]) / float(kat) - HEDEF_ORAN[i])
	return maxf(CARPAN_TABAN, CARPAN_TEPE - sapma * 0.80)


## Hangi işlev şu an EKSİK — arayüz ipucu ve "plan" hissi buradan gelir.
## ⚠ Bu bir ÖNERİ değil bir GÖSTERGEDİR: oyuncuya hangi katın dengeyi
## düzelteceğini söylemek kararı ortadan kaldırır. Arayüz yalnız üç oranı
## çubuk olarak gösterir; çıkarımı oyuncu yapar.
func oran(islev: int) -> float:
	if kat == 0:
		return 0.0
	return float(sayac[islev]) / float(kat)


func bitti() -> bool:
	return devrildi or kat >= EN_COK_KAT

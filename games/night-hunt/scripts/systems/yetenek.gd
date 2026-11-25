class_name Yetenek
extends Node
## YETENEK SİSTEMİ — katalog, teklif, taşınan küme, etki.
##
## ═══════════════════════════════════════════════════════════════════════════
## KAP
## ═══════════════════════════════════════════════════════════════════════════
##
##   katalog            : 24  (data/content/yetenekler.json)
##   aynı anda taşınan  :  4  (SLOT)
##   her yükselişte teklif: 3 (TEKLIF)
##   yükseliş anı       : her dalga temizlendiğinde
##
## 24'ünü birden vermek içerik değil gürültüdür. Kısıt SEÇİMİ karar hâline
## getirir: dördüncü yuva dolduktan sonra her yeni yetenek bir öncekini
## FEDA ETMEYİ gerektirir.
##
## AKTİF KÜME NEYE GÖRE DEĞİŞİR: teklif havuzu ağırlıklıdır ve ağırlık o
## dalgada ÖLÇÜLEN sıkıntıya bakar (`durum_olc`). Kalabalık ezildiysen kuşatma
## yetenekleri, mermi bitiyorsa mühimmat yetenekleri daha sık gelir.
##
## AĞIRLIK ASLA SIFIR OLMAZ — [1,3] aralığında. Sıfır ağırlık "ulaşılamaz
## içerik" demektir ve bu depoda tam olarak o kusur yaşandı: 6 dalga tipi
## 400 dalga boyunca hiç seçilmiyordu, 98 hikâye bölümü hiç açılmıyordu.
## `tests/yetenek_erisim.gd` 500 sanal koşuda 24/24'ü ölçüyor.
##
## ═══════════════════════════════════════════════════════════════════════════
## SAYI ÇARPANI DEĞİL, DURUM CEVABI
## ═══════════════════════════════════════════════════════════════════════════
##
## "+%10 hasar" bir yetenek değil bir tablodur; oyuncunun dalgaya verdiği
## cevabı değiştirmez. Katalog altı DURUM ekseninde kurulu ve her durumun
## dört FARKLI mekanizmalı cevabı var (bkz. tools/content/nh_yetenekler.py).
##
## ═══════════════════════════════════════════════════════════════════════════
## ETKİLER NEREDE UYGULANIR
## ═══════════════════════════════════════════════════════════════════════════
##
## Bu düğüm KARAR verir ve DURUM tutar; etkiyi tüketen kod uygular:
##   · silah sayıları        → entities/player.gd (`etkin_silah`, `etkin_sarjor`…)
##   · isabet anı etkileri   → main.gd `_on_fired`
##   · alan etkileri         → main.gd `_alan_hasari`
##   · ışık etkileri         → main.gd `_process`
## Sebep: `Weapons.LIST` bir `const` — üstüne yazmak TÜM koşulara ve testlere
## sızardı. Etkin değerler her kullanımda kopyadan hesaplanır.

signal yetenek_kusanildi(anahtar: String)

## KAP SABİTLERİ — testler bunları okur, kendi kopyasını tutmaz.
const SLOT := 4
const TEKLIF := 3

var katalog: Array = []
var tasinan: Array[String] = []

var _harita: Dictionary = {}          # anahtar -> kayıt
var _tohum := 0
var _seviye := 0
var _son_teklif: Array[String] = []
## Yuva dolu ve oyuncu yeni bir yetenek seçtiyse: hangisini bırakacağı sorulur.
var bekleyen := ""

# ── KOŞU DURUMU (teklif ağırlığını bu belirler) ─────────────────────────────
var _gece := 0.0
var _dalga_dusman := 0
var _dalga_en_can := 0.0
var _dalga_hasar := 0.0
var _dalga_dolum := 0
var _dalga_yakin := 0

# ── ETKİ DURUMU ─────────────────────────────────────────────────────────────
var _savurma_bekleme := 0.0
var _acilis := 0.0                    # dalga başı ateş hızı penceresi
var _olum_sayaci := 0
var _nefes_kullanildi := false
## instance_id -> kalan saniye. Kanama yığılmaz; yeni isabet süreyi TAZELER.
var _kanama: Dictionary = {}
var _kanama_tik := 0.0

## ── ÖLÇÜM SAYAÇLARI ───────────────────────────────────────────────────────
##
## ⚠ KÜNYE DÜZELTİLDİ. Eskiden "etki testi ve HUD bunları okur" yazıyordu ve
## İKİSİ DE YANLIŞTI: depoda bu beş alanı okuyan HİÇBİR yer yoktu, üstelik
## `sayac_ters_tepki` hiç ARTIRILMIYORDU bile. Yani künye, olmayan iki
## okuyucuyu varmış gibi anlatıyordu — bu depodaki en pahalı kusur sınıfının
## belge biçimi.
##
## OKUYUCU SEÇİLDİ: `tests/yetenek_etki.gd`. HUD'da göstermek değerli
## DEĞİLDİ — "savurma: 3" oyuncunun bir karar vermesine yaramaz, yalnız
## ekranı kalabalıklaştırır (bu oyunun HUD'u zaten mermi/can/dalga/skor
## taşıyor). Sayaçların işi yeteneğin GERÇEKTEN çalıştığını kanıtlamak; onu
## okuyan şey bir testtir. Katalogdaki `senaryo` alanı da (üretici
## `tools/content/nh_yetenekler.py` yazıyor) tam bunun için duruyordu ve
## okuyucusu yoktu.
var sayac_savurma := 0
var sayac_ters_tepki := 0
var sayac_mermi_iadesi := 0
var sayac_can_iadesi := 0
var sayac_nefes := 0


func _ready() -> void:
	if katalog.is_empty():
		yukle()


## Katalog diskten okunur. Dosya yoksa sistem SESSİZCE kapanır (oyun durmaz),
## ama `var_mi()` her zaman false döner — yani hiçbir etki yanlışlıkla açılmaz.
func yukle() -> void:
	var f := FileAccess.open("res://data/content/yetenekler.json", FileAccess.READ)
	if f == null:
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Dictionary:
		katalog = (v as Dictionary).get("yetenekler", [])
	_harita.clear()
	for k in katalog:
		_harita[String((k as Dictionary).get("anahtar", ""))] = k


## Koşuyu sıfırla. Tohum teklif dizisini belirler — aynı tohum aynı koşu.
func kur(tohum: int) -> void:
	if katalog.is_empty():
		yukle()
	_tohum = tohum
	_seviye = 0
	tasinan.clear()
	bekleyen = ""
	_son_teklif.clear()
	_savurma_bekleme = 0.0
	_acilis = 0.0
	_olum_sayaci = 0
	_nefes_kullanildi = false
	_kanama.clear()
	sayac_savurma = 0
	sayac_ters_tepki = 0
	sayac_mermi_iadesi = 0
	sayac_can_iadesi = 0
	sayac_nefes = 0
	dalga_sifirla(0, 0.0, 0.0)


# ═══════════════════════════════════════════════════════════════════════════
# TEKLİF — SAF FONKSİYON
# ═══════════════════════════════════════════════════════════════════════════
#
# SAF OLMASI ŞART: `tests/yetenek_erisim.gd` 500 koşu benzetiyor ve her koşu
# için sahne kurup dalga temizlemek dakikalar sürerdi. Saf fonksiyon aynı
# ÜRETİM kodunu çağırır, yalnız yan etkisi olmaz.
#
# `tohum` + `seviye` ikilisi tek belirleyici: aynı ikili aynı üçlüyü verir.
# Görsel regresyon ve bot tekrarı buna bağlı (bkz. main.gd NH_SEED).
func teklif_uret(seviye: int, durum: Dictionary, elde: Array, tohum: int) -> Array[String]:
	var sonuc: Array[String] = []
	if katalog.is_empty():
		return sonuc
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum * 1000003 + seviye * 7919 + 17

	var aday: Array = []
	var agirlik: Array = []
	for k in katalog:
		var kk: Dictionary = k
		var a := String(kk.get("anahtar", ""))
		if elde.has(a):
			continue
		aday.append(kk)
		# AĞIRLIK [1,3]: uygunluk 0 olsa bile taban 1 kalır. Sıfır ağırlık
		# ulaşılamaz içerik demektir; bu depoda üç kez o kusur yaşandı.
		agirlik.append(1.0 + 2.0 * uygunluk(String(kk.get("durum", "")), durum))

	for _t in TEKLIF:
		if aday.is_empty():
			break
		var toplam := 0.0
		for w in agirlik:
			toplam += float(w)
		if toplam <= 0.0:
			break
		var atis := rng.randf() * toplam
		var i := 0
		var yigin := 0.0
		for j in agirlik.size():
			yigin += float(agirlik[j])
			if atis <= yigin:
				i = j
				break
			i = j
		var secilen: Dictionary = aday[i]
		sonuc.append(String(secilen.get("anahtar", "")))
		var ayni := String(secilen.get("durum", ""))
		aday.remove_at(i)
		agirlik.remove_at(i)
		# ÜÇ SEÇENEK ÜÇ FARKLI SORUYA BAKSIN: aynı durumdan ikinci bir kart
		# gelmesi imkânsız değil ama seyrek. Aksi hâlde "üç çeşit kalabalık
		# çözümü" teklif edilir ve seçim karar olmaktan çıkar.
		for j2 in aday.size():
			if String((aday[j2] as Dictionary).get("durum", "")) == ayni:
				agirlik[j2] = float(agirlik[j2]) * 0.35
	return sonuc


## Bir durum ailesinin o anki koşuya uygunluğu (0–1).
##
## TÜKETEN KODU OKU: buradaki anahtarlar `durum_olc()`in ürettikleriyle BİREBİR
## aynı olmalı. Uyuşmazlık sessizdir — eksik anahtar 0 döner ve o aile hiç
## öne çıkmaz, yani ölçüt boşta kalır (depo kuralı 7).
func uygunluk(aile: String, durum: Dictionary) -> float:
	match aile:
		"kusatma":
			return clampf(float(durum.get("kalabalik", 0.0)), 0.0, 1.0)
		"dayanikli":
			return clampf(float(durum.get("dayanikli", 0.0)), 0.0, 1.0)
		"mesafe":
			return clampf(float(durum.get("ustune_gelen", 0.0)), 0.0, 1.0)
		"karanlik":
			return clampf(float(durum.get("karanlik", 0.0)), 0.0, 1.0)
		"muhimmat":
			return clampf(float(durum.get("muhimmat", 0.0)), 0.0, 1.0)
		"ayakta":
			return clampf(float(durum.get("yara", 0.0)), 0.0, 1.0)
	return 0.0


## O anki koşu durumu — teklif ağırlığının girdisi.
##
## Hepsi 0–1'e normalize edilir. Bölenler oyunun gerçek ölçeğinden geldi:
## 16 düşman ≈ 12. dalga · 300 can ≈ en dayanıklı kayıt · 8 dolum ≈ bir
## dalgada tabancayla sürekli ateş · 60 hasar ≈ canın %60'ı.
func durum_olc() -> Dictionary:
	return {
		"kalabalik": clampf(float(_dalga_dusman) / 16.0, 0.0, 1.0),
		"dayanikli": clampf(_dalga_en_can / 300.0, 0.0, 1.0),
		"ustune_gelen": clampf(float(_dalga_yakin) / maxf(float(_dalga_dusman), 1.0),
							   0.0, 1.0),
		"karanlik": clampf(_gece, 0.0, 1.0),
		"muhimmat": clampf(float(_dalga_dolum) / 8.0, 0.0, 1.0),
		"yara": clampf(_dalga_hasar / 60.0, 0.0, 1.0),
	}


## Dalga temizlendi: seviye artar ve üç seçenek üretilir.
##
## Eskiden ayrıca `yukselis_hazir` sinyali atılıyordu ama HİÇBİR YERE
## bağlanmıyordu — `main.gd` zaten dönen diziyi kullanıyor. Aynı bilgiyi iki
## yoldan duyurmak, yollardan biri sessizce ölünce fark edilmeyen kusurların
## kaynağıdır (bu depoda `call_group`, `has_method` ve sinyal işleyicisi
## sınıflarında üç kez yaşandı). Tek yol bırakıldı.
func yukselis() -> Array[String]:
	_seviye += 1
	_son_teklif = teklif_uret(_seviye, durum_olc(), tasinan, _tohum)
	return _son_teklif


func son_teklif() -> Array[String]:
	return _son_teklif


func seviye() -> int:
	return _seviye


## Seçim. Yuva boşsa doğrudan kuşanılır; doluysa hangisinin bırakılacağı
## sorulur (`bekleyen` dolar, `birak()` bekler).
func sec(anahtar: String) -> bool:
	if not _harita.has(anahtar) or tasinan.has(anahtar):
		return false
	if tasinan.size() < SLOT:
		tasinan.append(anahtar)
		yetenek_kusanildi.emit(anahtar)
		return true
	bekleyen = anahtar
	return false


## Dolu yuvada değiş tokuş: `birakilan` gider, `bekleyen` gelir.
func birak(birakilan: String) -> bool:
	if bekleyen == "" or not tasinan.has(birakilan):
		return false
	tasinan[tasinan.find(birakilan)] = bekleyen
	var yeni := bekleyen
	bekleyen = ""
	yetenek_kusanildi.emit(yeni)
	return true


func var_mi(anahtar: String) -> bool:
	return tasinan.has(anahtar)


## Kayıttaki güç parametresi. Yetenek TAŞINMIYORSA da kayıt değeri döner —
## çağıran önce `var_mi()` sorar. İki soruyu ayırmak, "etki açık mı" ile
## "değeri ne" sorularını karıştırmayı önler.
func guc(anahtar: String, alan: String, varsayilan := 0.0) -> float:
	if not _harita.has(anahtar):
		return varsayilan
	var g: Dictionary = (_harita[anahtar] as Dictionary).get("guc", {})
	return float(g.get(alan, varsayilan))


## Taşınıyorsa güç değeri, taşınmıyorsa `kapali` — çağrı yerlerini kısaltır.
func etkin(anahtar: String, alan: String, kapali: float) -> float:
	return guc(anahtar, alan, kapali) if var_mi(anahtar) else kapali


func kayit(anahtar: String) -> Dictionary:
	return _harita.get(anahtar, {})


# ═══════════════════════════════════════════════════════════════════════════
# KOŞU DURUMU BESLEME — main.gd çağırır
# ═══════════════════════════════════════════════════════════════════════════

func dalga_sifirla(dusman: int, en_can: float, gece: float) -> void:
	_dalga_dusman = dusman
	_dalga_en_can = en_can
	_dalga_hasar = 0.0
	_dalga_dolum = 0
	_dalga_yakin = 0
	_gece = gece
	# AÇILIŞ ATEŞİ penceresi her dalgada yeniden açılır.
	_acilis = guc("acilis_atesi", "sure", 6.0) if var_mi("acilis_atesi") else 0.0


func gece_yaz(gece: float) -> void:
	_gece = gece


func hasar_bildir(miktar: float) -> void:
	_dalga_hasar += miktar


func dolum_bildir() -> void:
	_dalga_dolum += 1


func yakin_bildir() -> void:
	_dalga_yakin += 1


# ═══════════════════════════════════════════════════════════════════════════
# ZAMANA BAĞLI ETKİLER
# ═══════════════════════════════════════════════════════════════════════════

func _process(delta: float) -> void:
	if _savurma_bekleme > 0.0:
		_savurma_bekleme -= delta
	if _acilis > 0.0:
		_acilis -= delta


## Açılış ateşi penceresi hâlâ açık mı — `player.etkin_aralik()` sorar.
func acilis_acik() -> bool:
	return var_mi("acilis_atesi") and _acilis > 0.0


## Savurma dalgası hazır mı, ve kuşatma eşiği doldu mu?
##
## KURAL 7 — ÖLÇÜT BOŞTA KALMASIN: eşik sayısı (3 düşman) ve mesafesi (150 px)
## oyunun gerçek yoğunluğundan seçildi. 12. dalgada 15 düşman doğuyor ve
## hepsi oyuncuya yürüyor, yani eşik gerçekten doluyor.
func savurma_hazir(yakin_sayi: int) -> bool:
	if not var_mi("savurma") or _savurma_bekleme > 0.0:
		return false
	return float(yakin_sayi) >= guc("savurma", "esik_dusman", 3.0)


func savurma_kullanildi() -> void:
	_savurma_bekleme = guc("savurma", "bekleme", 4.0)
	sayac_savurma += 1


## Kanama kaydı — aynı düşmana yeni isabet süreyi TAZELER, yığmaz.
## Yığsaydı "isabet ettikçe kat kat hasar" olur ve yetenek bir sayı çarpanına
## dönüşürdü; oysa vaadi "vurduğun düşman peşini bırakmaz".
func kanama_isle(id: int) -> void:
	if not var_mi("kanama"):
		return
	_kanama[id] = guc("kanama", "sure", 3.0)


## Kanama tik'i. `main.gd` her karede çağırır ve kanayan düşmanları verir.
## Dönen sözlük: instance_id -> bu tik'te uygulanacak hasar.
##
## TİK 0,25 SN: her karede uygulamak sesi ve yara izini saniyede 60 kez
## tetiklerdi. Ayrıca kare süresine bağlı hasar, kare hızına bağlı denge
## demektir — yavaş telefonda başka, hızlıda başka.
const KANAMA_TIK := 0.25

func kanama_tik(delta: float) -> Dictionary:
	var sonuc: Dictionary = {}
	if _kanama.is_empty():
		return sonuc
	_kanama_tik += delta
	var azalt := delta
	var uygula := false
	if _kanama_tik >= KANAMA_TIK:
		_kanama_tik -= KANAMA_TIK
		uygula = true
	var miktar: float = guc("kanama", "saniyede", 9.0) * KANAMA_TIK
	for id in _kanama.keys():
		var kalan: float = float(_kanama[id]) - azalt
		if kalan <= 0.0:
			_kanama.erase(id)
		else:
			_kanama[id] = kalan
			if uygula:
				sonuc[id] = miktar
	return sonuc


func kanama_unut(id: int) -> void:
	_kanama.erase(id)


## Öldürme olayı — mermi ve can iadeleri buradan.
## Dönen: [kazanilan_mermi, kazanilan_can]
## ═══════════════════════════════════════════════════════════════════════════
## SÖZLEŞME: ÖDÜL SÖZLÜKLERİNDEN OLUŞAN LİSTE — `[mermi, can]` ÇİFTİ DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
##
## `[mermi, can]` döndürüyordu, yani `[int, float]`. Çağıran taraf
## (`main.gd::_on_enemy_died`) ise sözlük listesi bekliyor ve `var od: Dictionary
## = odul` yazıyordu. İki taraf sözleşme üzerinde ANLAŞMAMIŞTI.
##
## `Array` tipsiz olduğu için DERLEME TEMİZ GEÇİYORDU. Hata ancak bir düşman
## öldüğünde, çalışma anında patlıyordu:
##
##     SCRIPT ERROR: Trying to assign value of type 'int' to a variable of
##     type 'Dictionary'.  at: _on_enemy_died (res://scripts/main.gd:981)
##
## GDScript hatayı o satırda KESER; gerisi hiç çalışmaz. Yani her ölümde:
##   · yetenek ödülleri (mermi/can) hiç verilmiyordu
##   · `kills += 1` ve `score += 100` hiç işlemiyordu → "0 hunted" sonsuza dek
##   · `_hud.set_score()` hiç çağrılmıyordu
##   · ölümün ağır çekimi, sarsıntısı, titreşimi hiç oynamıyordu
## Cihazda ölçüldü (2026-08-31): 31 isabet, SCORE 310, "0 hunted" — puan
## yalnız isabetten geliyordu, tek ölüm sayılmamıştı.
##
## Sözleşme sözlük tarafında sabitlendi: yeni ödül türü eklemek `main.gd`'nin
## `match` bloğuna bir dal eklemek demek, konum sırasına güvenmek değil.
func olum_bildir() -> Array:
	_olum_sayaci += 1
	var oduller: Array = []
	if var_mi("geri_kazanim"):
		var her: int = int(guc("geri_kazanim", "her_kac", 2.0))
		if her > 0 and _olum_sayaci % her == 0:
			var mermi: int = int(guc("geri_kazanim", "mermi", 3.0))
			sayac_mermi_iadesi += mermi
			oduller.append({"tur": "mermi", "miktar": mermi})
	if var_mi("kan_bedeli"):
		var her2: int = int(guc("kan_bedeli", "her_kac", 3.0))
		if her2 > 0 and _olum_sayaci % her2 == 0:
			var can: float = guc("kan_bedeli", "can", 11.0)
			sayac_can_iadesi += 1
			oduller.append({"tur": "can", "miktar": can})
	return oduller


## İkinci Nefes — ölümcül darbeyi koşuda BİR KEZ yutar.
## `player.hasar_al()` çağırır; true dönerse oyuncu ölmez.
func ikinci_nefes_kullan() -> bool:
	if not var_mi("ikinci_nefes") or _nefes_kullanildi:
		return false
	_nefes_kullanildi = true
	sayac_nefes += 1
	return true


## Ters tepki patladı — SAYIM burada, olay `player.gd`de.
##
## Sayaçlar sistemin kendi dosyasında artıyor (öteki dördü gibi): `player.gd`
## sayaç alanına doğrudan yazsaydı, sayacın tek sahibi olmaz ve `kur()`un
## sıfırlama listesi kolayca eksik kalırdı.
func ters_tepki_bildir() -> void:
	sayac_ters_tepki += 1


func nefes_kaldi() -> bool:
	return var_mi("ikinci_nefes") and not _nefes_kullanildi

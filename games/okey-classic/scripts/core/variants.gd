class_name OkeyVaryant
extends RefCounted
## VARYANT KATALOĞU — 16 KURAL SETİ, tek kaynak `data/content/varyantlar.json`.
##
## ── NEDEN VERİ ─────────────────────────────────────────────────────────────
## Okey bir KURAL oyunudur; varyant demek yeni bir tema değil yeni bir kural
## seti demektir. İki varyant `if variant == OKEY_101` ile taşınabiliyordu;
## on altı varyantta o zincir okunmaz hâle gelir ve her yeni varyant motorun
## her yerine dokunmayı gerektirir. Kural bir SÖZLÜK olunca motor tek yol
## izler, varyant eklemek veri eklemekten ibaret kalır.
##
## ── KAP İLKESİ ─────────────────────────────────────────────────────────────
## Katalogda 16 varyant var; menüde AYNI ANDA HEPSİ DURMAZ. Dört öğrenme
## kademesi (grup) vardır ve her kademe bir öncekinden İKİ FARKLI varyantta el
## kazanınca açılır:
##     grup 0 TEMEL          → baştan açık          (4 aktif)
##     grup 1 SAYILI OKEY    → TEMEL'den 2 galibiyet (8 aktif)
##     grup 2 PER KURALLARI  → SAYILI'dan 2 galibiyet (12 aktif)
##     grup 3 MASA USTALIĞI  → PER'den 2 galibiyet    (16 aktif)
## On altı kural setini ilk ekranda yan yana dizmek içerik değil gürültüdür:
## oyuncu "101 Okey" ile "Çift 101 Okey" arasındaki farkı ancak ikisini de
## oynayacak kadar kural bildiğinde görebilir.
##
## ── SIRA KAYIT UYUMLUDUR ───────────────────────────────────────────────────
## `index` 0 = Klasik, 1 = 101. Eski kayıtlarda `okey_variant` 0/1 yazıyor;
## sırayı bozmak oyuncunun seçimini sessizce başka bir oyuna çevirirdi.
## Öğrenme kademesi `grup` alanında tutulur, sırada değil.

const VERI_YOLU := "res://data/content/varyantlar.json"

## Kademe atlamak için gereken FARKLI varyant galibiyeti.
const GEREKEN_GALIBIYET := 2

static var _liste: Array = []
static var _gruplar: Array = []


## Katalog (tembel yüklenir). Dosya yoksa BOŞ DÖNMEZ — klasik okey ile tek
## öğelik bir katalog döner. Sebep: veri dosyası bir sebeple gelmezse oyunun
## menüsü boş kalmamalı, oynanabilir bir varsayılana düşmeli.
static func hepsi() -> Array:
	if not _liste.is_empty():
		return _liste
	var f := FileAccess.open(VERI_YOLU, FileAccess.READ)
	if f != null:
		var v = JSON.parse_string(f.get_as_text())
		f.close()
		if v is Dictionary:
			_liste = ((v as Dictionary).get("varyantlar", []) as Array).duplicate()
			_gruplar = ((v as Dictionary).get("gruplar", []) as Array).duplicate()
	if _liste.is_empty():
		_liste = [_yedek()]
	return _liste


static func gruplar() -> Array:
	hepsi()
	return _gruplar


## Veri okunamazsa oynanabilir kalan asgari kural seti.
static func _yedek() -> Dictionary:
	return {"index": 0, "id": "klasik", "ad": "Klasik Okey", "grup": 0,
			"ozet": "14 taş · seri ve küme", "metin": [],
			"el_boyu": 14, "sahte_okey": 2, "okey_var": true, "seri_var": true,
			"kume_var": true, "sarma": true, "min_per": 3, "per_bitis": true,
			"cift_bitis": 7, "vurus_esigi": 0, "acilis_baraji": 0,
			"cift_acilis": 0, "acan_cift_bitis": 8, "isleme": false,
			"sonradan_acma": false, "kontrat": [], "puanlama": "el",
			"acmayan_cezasi": 0, "kazanan_bonusu": 0, "joker_cezasi": 0,
			"cift_carpani": 1, "okey_carpani": 2, "eleme": 0, "hedef_el": 5,
			"hedef_puan": 0}


static func sayi() -> int:
	return hepsi().size()


## İndeksten kural. Sınır dışı indeks klasiğe düşer — çökmek yerine oynanabilir
## kalmak; bozuk kayıt oyunu kilitlememeli.
static func kural(index: int) -> Dictionary:
	var l := hepsi()
	if index < 0 or index >= l.size():
		return l[0]
	return l[index]


static func kural_id(id_: String) -> Dictionary:
	for v in hepsi():
		if String((v as Dictionary).get("id", "")) == id_:
			return v
	return hepsi()[0]


static func index_of(id_: String) -> int:
	var l := hepsi()
	for i in l.size():
		if String((l[i] as Dictionary).get("id", "")) == id_:
			return i
	return 0


## Bir alanı güvenle oku. Tek okuma kapısı olması şart: iki ayrı yol olsaydı
## biri varsayılanı unutur ve kural sessizce başka bir varyantınki olurdu.
static func al(k: Dictionary, alan: String, varsayilan):
	return k.get(alan, varsayilan)


## ── AKTİF KÜME ─────────────────────────────────────────────────────────────
##
## `kazanilan` oyuncunun EL KAZANDIĞI varyant id'leri. Bir gruptaki farklı
## varyantlardan GEREKEN_GALIBIYET tanesinde kazanan bir sonraki grubu açar.
## Sayı değil ÇEŞİT sayılır: aynı varyantı beş kez kazanmak kademe atlatmaz,
## çünkü kademe "bu kural ailesini gördün mü" sorusudur.
static func acik_gruplar(kazanilan: Array) -> int:
	var en_ust := 0
	for g in range(0, 4):
		if g == 0:
			en_ust = 0
			continue
		var say := 0
		for v in hepsi():
			var d := v as Dictionary
			if int(d.get("grup", 0)) != g - 1:
				continue
			if kazanilan.has(String(d.get("id", ""))):
				say += 1
		if say >= GEREKEN_GALIBIYET:
			en_ust = g
		else:
			break
	return en_ust


## Menüde gösterilecek varyantlar — açık grupların hepsi, (grup, index) sırasıyla.
static func acik_varyantlar(kazanilan: Array) -> Array:
	var ust := acik_gruplar(kazanilan)
	var out: Array = []
	for g in range(0, ust + 1):
		for v in hepsi():
			if int((v as Dictionary).get("grup", 0)) == g:
				out.append(v)
	return out


## Bu varyant şu an oynanabilir mi?
static func acik_mi(index: int, kazanilan: Array) -> bool:
	return int(kural(index).get("grup", 0)) <= acik_gruplar(kazanilan)


## Kilidin açılması için ne gerekiyor — menüde oyuncuya SEBEBİ söylenir.
## Sessizce kilitli göstermek "oyun bozuk" dedirtir.
static func kilit_metni(index: int) -> String:
	var g := int(kural(index).get("grup", 0))
	if g <= 0:
		return ""
	var onceki := ""
	for gr in gruplar():
		if int((gr as Dictionary).get("no", -1)) == g - 1:
			onceki = String((gr as Dictionary).get("ad", ""))
	# Kalıp da grup adı da ham Türkçeydi; menüdeki kilit satırı İngilizce
	# arayüzde yarı Türkçe çıkıyordu ("🔒 12 rule sets locked — TEMEL ...").
	# STATİK BAĞLAMDA `tr()` YOK. `kilit_metni` static olduğu için `tr()`
	# çağrılamıyor ("Cannot call non-static function"); `TranslationServer`
	# aynı işi statikten de yapar ve `tr()` zaten onun sarmalayıcısıdır.
	return TranslationServer.translate("%s grubundan %d varyantta el kazan") \
		% [TranslationServer.translate(onceki), GEREKEN_GALIBIYET]

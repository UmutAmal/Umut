extends RefCounted
## USTALIK YOLU — oyun başına 5 kademe, 48 oyun = 240 rozet.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — ÖLÜ VERİ KALIBI
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLDÜ: `solitaire_view.gd:458-465` her zaferde üç değer yazıyor
## (`<oyun>_wins`, `_best_moves`, `_best_time`) ve **`hub.gd`'de tek bir
## `Save.get_value` çağrısı yok**. Yani 48 oyunun ilerlemesi yıllardır
## kaydediliyor ve **hiçbir yerde gösterilmiyor**.
##
## Bu, bu depoda daha önce de yakalanan kalıp: bibo-bash kostümlerinde de
## aynısı çıkmıştı. Ölü veri, hiç veri olmamasından kötüdür — kaydetme
## maliyeti ödenir, karşılığı alınmaz.
##
## `icerik.py` "rozet 0/240" diyordu ve o sıfır GERÇEKTİ: depoda
## `mastery`/`badge`/`achievement` diye bir sistem yok, aynı adı taşıyan
## şeyler yalnız çizim yardımcıları (maliyet rozeti, guilloche madalyonu).
##
## ═══════════════════════════════════════════════════════════════════════════
## KADEMELER MEVCUT VERİDEN OKUNUR — YENİ SAYAÇ İSTEMEZ
## ═══════════════════════════════════════════════════════════════════════════
##
## Beş kademe yalnız `_wins` üstüne kurulu. Kayıp sayacı ve seri sayacı
## eklemek AYRI bir iş; onlar olmadan da ustalık yolu çalışır ve ölü veri
## anında görünür hâle gelir. Sonradan eklenirlerse kademe ölçütleri
## zenginleşir, ama sistem onları BEKLEMEZ.
##
## Eşikler geometrik: 1 · 3 · 10 · 25 · 60. İlk kademe tek zaferle gelir
## (oyuncu sistemi hemen görür), son kademe gerçek bir bağlılık ister.

const ESIKLER := [1, 3, 10, 25, 60]
const AD := ["Çırak", "Kalfa", "Usta", "Üstat", "Efsane"]
const RENK := ["#9E9E7A", "#C8CED6", "#FFC857", "#7FC8F5", "#C9B8FF"]


## ── KAYIT ANAHTARI TEK YERDEN ÜRETİLİR ────────────────────────────────────
##
## ÖLÇÜLDÜ (2026-11-11): `hub.gd` ustalık satırını `_oyun_anahtari(<döşeme
## adı>)` ile okuyor ("Mana Arenası" → `manaarenasi_wins`), `ccg_view.gd` ise
## zaferi `game_title().to_lower()` ile yazıyordu ("MANA ARENASI" → `mana
## arenasi_wins`, ARADA BOŞLUK VAR). İki anahtar hiçbir zaman eşleşmedi:
## beş CCG oyununun zaferi yıllardır kaydediliyor ve hub'da HİÇ görünmüyordu.
## Bu deponun "ölü kayıt anahtarı" kalıbının bir biçimi daha — okunan anahtar
## ile yazılan anahtar farklı.
##
## Normalleştirme tek yerde durmalı; iki ayrı kopya er geç ayrışır.
## Türkçe harfler ASCII karşılığına indirilir, kalan her şey atılır.
static func anahtar(ad: String) -> String:
	var o := ""
	for c in ad:
		var alt := c
		match c:
			"İ", "I", "ı", "i": alt = "i"
			"Ş", "ş": alt = "s"
			"Ğ", "ğ": alt = "g"
			"Ü", "ü": alt = "u"
			"Ö", "ö": alt = "o"
			"Ç", "ç": alt = "c"
			_: alt = c.to_lower()
		if (alt >= "a" and alt <= "z") or (alt >= "0" and alt <= "9"):
			o += alt
	return o


## Bir oyunun kademesi (0 = henüz yok, 5 = tamam).
static func kademe(kayit: Object, oyun_anahtari: String) -> int:
	var z := int(kayit.get_value(oyun_anahtari + "_wins", 0))
	var k := 0
	for e in ESIKLER:
		if z >= int(e):
			k += 1
	return k


## Sonraki kademeye kalan zafer. Son kademedeyse 0.
static func kalan(kayit: Object, oyun_anahtari: String) -> int:
	var z := int(kayit.get_value(oyun_anahtari + "_wins", 0))
	for e in ESIKLER:
		if z < int(e):
			return int(e) - z
	return 0


## Kademe adı — arayüzde gösterilir. Kademesizse boş.
static func kademe_adi(k: int) -> String:
	return AD[k - 1] if k >= 1 and k <= AD.size() else ""


static func kademe_rengi(k: int) -> Color:
	return Color(RENK[k - 1]) if k >= 1 and k <= RENK.size() else Color(0.5, 0.5, 0.5)


## Toplam kazanılan rozet. `icerik.py` bunu sayacak.
static func toplam_rozet(kayit: Object, oyun_anahtarlari: Array) -> int:
	var t := 0
	for a in oyun_anahtarlari:
		t += kademe(kayit, String(a))
	return t


## Bir oyunun özet satırı: "Usta · 12 zafer · sonraki 13".
## Boş dönerse oyun hiç oynanmamıştır ve satır çizilmemelidir — sıfırlarla
## dolu bir hub, ilerleme değil boşluk gösterir.
static func ozet(kayit: Object, oyun_anahtari: String) -> String:
	var z := int(kayit.get_value(oyun_anahtari + "_wins", 0))
	if z <= 0:
		return ""
	var k := kademe(kayit, oyun_anahtari)
	var s := "%s · %d zafer" % [kademe_adi(k) if k > 0 else "—", z]
	var kl := kalan(kayit, oyun_anahtari)
	if kl > 0:
		s += " · sonraki %d" % kl
	var bt := int(kayit.get_value(oyun_anahtari + "_best_time", 0))
	if bt > 0:
		s += " · en iyi %d:%02d" % [bt / 60, bt % 60]
	return s

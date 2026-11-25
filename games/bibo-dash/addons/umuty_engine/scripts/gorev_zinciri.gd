extends RefCounted
class_name GorevZinciri
## GÜNLÜK GÖREV ZİNCİRİ — "bitmeyecek" hissinin mekaniği.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN ZİNCİR, NEDEN LİSTE DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
##
## Rakip taraması (`docs/RAKIP_TARAMASI.md`) Travel Town'da şunu buldu:
## günde 9-35 görev var ve **bir sonraki görev, mevcut biterken zaten
## %60-90 tamamlanmış** durumda başlıyor.
##
## Fark psikolojik ve büyük. LİSTE bitince biter — oyuncu "tamam, bugünlük
## bu kadar" der ve çıkar. ZİNCİR hiç bitmez: her bitişin ardından ekranda
## zaten dolmaya başlamış bir çubuk vardır. Zeigarnik etkisi: yarım kalmış iş
## bitmiş işten daha çok akılda kalır.
##
## ═══════════════════════════════════════════════════════════════════════════
## TUZAK — ÖN DOLUM SAHTE OLMAMALI
## ═══════════════════════════════════════════════════════════════════════════
##
## Ön dolum "hediye ilerleme" değildir. Oyuncu ZATEN o işi yapmıştır: gün
## boyunca sattığı, birleştirdiği, servis ettiği her şey bir sonraki görevin
## sayacına da işler. Sahte bir çubuk göstermek oyuncuyu bir kez kandırır ve
## ikinci kez asla kandırmaz — üstelik güveni de gider.
##
## Bu yüzden `ilerlet()` TÜM açık görevleri besler, yalnız etkin olanı değil.
## Bir sonraki görev sırası geldiğinde dolu görünüyorsa, gerçekten doludur.

const ON_DOLUM_ALT := 0.60    ## sıradaki görev en az bu kadar dolu başlar
const ON_DOLUM_UST := 0.90

var _tanimlar: Array = []      ## [{tur, hedef, ad}] — ŞABLON, asla değişmez
var _sayac: Dictionary = {}    ## tur → birikmiş sayı
var _gun_hedef: Dictionary = {}  ## indeks → o gün için ayarlanmış hedef
var _indeks := 0
var _onek := ""


func _init(onek := "gorev_") -> void:
	_onek = onek


## Görev şablonlarını tanımlar. `tur` oyunun saydığı olay adı
## ("birlesme", "servis", "satis"...), `hedef` kaç tane gerektiği.
func tanimla(tanimlar: Array) -> void:
	# ── ŞABLON KOPYALANIR (denetimde bulundu) ──────────────────────────────
	# Eskiden dizi doğrudan saklanıyordu. GDScript'te Dictionary REFERANSTIR;
	# `gun_basi()` hedefi değiştirince ÇAĞIRANIN dizisi de kalıcı bozuluyordu
	# ve JSON'daki tasarım hedefi (8/12/20) bir daha geri gelmiyordu.
	_tanimlar = []
	for t in tanimlar:
		_tanimlar.append((t as Dictionary).duplicate(true))


func etkin() -> Dictionary:
	if _tanimlar.is_empty():
		return {}
	var g: Dictionary = (_tanimlar[_indeks % _tanimlar.size()] as Dictionary).duplicate()
	g["hedef"] = _hedef(_indeks)
	return g


## Bir görevin GEÇERLİ hedefi: gün başında ayarlandıysa o, yoksa şablondaki.
## Şablon hiç değişmez; ayar ayrı sözlükte durur ve kayda yazılır.
func _hedef(i: int) -> int:
	if _tanimlar.is_empty():
		return 1
	if _gun_hedef.has(i):
		return maxi(int(_gun_hedef[i]), 1)
	return maxi(int((_tanimlar[i % _tanimlar.size()] as Dictionary).get("hedef", 1)), 1)


## Bir olay gerçekleşti. TÜM türler biriktirilir — ön dolumun dürüst olması
## buna bağlı (bkz. başlıktaki tuzak).
func ilerlet(tur: String, adet := 1) -> void:
	_sayac[tur] = int(_sayac.get(tur, 0)) + adet


## Etkin görevin tamamlanma oranı (0–1).
func oran() -> float:
	if _tanimlar.is_empty():
		return 0.0
	var g: Dictionary = _tanimlar[_indeks % _tanimlar.size()]
	var s: int = int(_sayac.get(String(g.get("tur", "")), 0))
	return clampf(float(s) / float(_hedef(_indeks)), 0.0, 1.0)


func tamam_mi() -> bool:
	return not etkin().is_empty() and oran() >= 1.0


## ═══════════════════════════════════════════════════════════════════════════
## ULAŞILAMAZ GÖREV — ZİNCİRİN KALICI KİLİTLENMESİ
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLEN KUSUR: bibo-market'te "1 kez yeni kademe aç" görevi yalnız
## `new_tier > best_tier` iken sayaç alıyor. `best_tier` KALICI ve tavan
## `CHAIN_LEN-1 = 9`, yani oyunun tüm ömrü boyunca en çok **9 kademe olayı**
## üretilebilir. Zincir ise 12 görevde bir o göreve dönüyor.
##
## Sayaç tükendiğinde: `oran()` 0, `tamam_mi()` false, `gun_basi()` de
## `birikmis <= 0` yüzünden erken dönüyor. **Zincir bir daha ASLA ilerlemiyor.**
## Benzetim: ~55. günde, #116. görevde kilit. Sonraki her gün çubuk %0,
## hiçbir ödül gelmiyor, geri dönüş yok.
##
## Modülün varlık sebebi "hiç bitmemesi"ydi; tam tersi oluyordu.
##
## Çözüm: bir görev N gün boyunca hiç ilerlemezse ULAŞILAMAZ sayılır ve
## zincir onu ATLAR. Sayı değil süre ölçülür — çünkü sorun hedefin büyüklüğü
## değil, olayın artık hiç gerçekleşmemesi.
const ATLAMA_GUN := 3

var _durgun_gun := 0
var _son_oran := -1.0


## Gün başında çağrılır. Etkin görev hiç ilerlemediyse sayaç artar; art arda
## `ATLAMA_GUN` gün ilerlemezse görev atlanır ve zincir devam eder.
func durgunluk_izle() -> bool:
	if _tanimlar.is_empty():
		return false
	var o := oran()
	if o > _son_oran + 0.001:
		_durgun_gun = 0          # ilerleme var
	else:
		_durgun_gun += 1
	_son_oran = o
	if _durgun_gun >= ATLAMA_GUN and o < 1.0:
		# ATLA: bu görev bu oyuncu için ulaşılamaz.
		_gun_hedef.erase(_indeks)
		_indeks += 1
		_durgun_gun = 0
		_son_oran = -1.0
		return true
	return false


## Görevi teslim eder ve zinciri ilerletir. Teslim edilen türün sayacı
## hedefi kadar DÜŞÜLÜR, sıfırlanmaz: fazla iş bir sonraki göreve taşınır.
## Sıfırlamak, oyuncunun hedefin üstünde yaptığı işi çöpe atardı.
func teslim() -> Dictionary:
	if not tamam_mi():
		return {}
	var g := etkin()
	var tur := String(g.get("tur", ""))
	_sayac[tur] = maxi(int(_sayac.get(tur, 0)) - _hedef(_indeks), 0)
	_gun_hedef.erase(_indeks)     # teslim edilen görevin günlük ayarı biter
	_indeks += 1
	# ── DURGUNLUK DURUMU SIFIRLANIR (denetimde bulundu) ────────────────────
	# Sıfırlanmazsa `durgunluk_izle()` FARKLI görevlerin oranını karşılaştırır:
	# oyuncu görevi bitirir (oran 1.0), sıradaki 0.0'dan başlar, ertesi gün
	# `0.0 > 1.001` yanlış çıkar ve **görev tamamlamak "durgunluk" sayılır.**
	# Üst üste üç kez olursa oyuncunun üstünde çalıştığı görev elinden alınır —
	# atlamanın önlemek için yazıldığı şeyin tam tersi.
	_durgun_gun = 0
	_son_oran = -1.0
	return g


## Sıradaki görevin ön dolum oranı — arayüz bunu gösterir.
func sonraki_oran() -> float:
	if _tanimlar.is_empty():
		return 0.0
	var g: Dictionary = _tanimlar[(_indeks + 1) % _tanimlar.size()]
	var s: int = int(_sayac.get(String(g.get("tur", "")), 0))
	return clampf(float(s) / float(_hedef(_indeks + 1)), 0.0, 1.0)


## Yeni günün zincirini kurar. Sıradaki görev %60-90 dolu BAŞLAMALI; oyuncunun
## birikmiş işi yetmiyorsa aradaki fark GÖREV HEDEFİ küçültülerek kapatılır —
## sayaca sahte puan eklenerek DEĞİL. Böylece çubuk her zaman gerçeği gösterir.
func gun_basi(rastgele: RandomNumberGenerator) -> void:
	if _tanimlar.is_empty():
		return
	var g: Dictionary = _tanimlar[_indeks % _tanimlar.size()]
	var tur := String(g.get("tur", ""))
	var birikmis: int = int(_sayac.get(tur, 0))
	if birikmis <= 0:
		return
	var istenen := rastgele.randf_range(ON_DOLUM_ALT, ON_DOLUM_UST)
	# hedef = birikmiş / istenen_oran  → oran tam istenen değere oturur
	var yeni_hedef: int = maxi(int(round(float(birikmis) / istenen)), birikmis + 1)
	# ── ŞABLON DEĞİL, GÜNLÜK AYAR YAZILIR (denetimde bulundu) ──────────────
	# Eskiden `g["hedef"]` doğrudan yazılıyordu ve üç kusur birden doğuyordu:
	#   1. Şablon kalıcı bozuluyordu (Dictionary referanstır).
	#   2. Hedef her gün birikmişin ~1,33 katına çıkıp ONUN DA ÜSTÜNDE
	#      kalıyordu → görev hiç bitmiyor, çubuk sonsuza dek kaçıyordu.
	#   3. `kaydet()` hedefi yazmadığı için yeniden açılışta şablonun küçük
	#      hedefi dönüyor ama sayaç birikmiş kalıyordu → görev BEDAVA
	#      tamamlanmış açılıyordu (ön dolumun tam tersi).
	# Ayar artık ayrı sözlükte, üst sınırlı ve kayda yazılıyor.
	#
	# ÜST SINIR ŞART: hedef, şablon hedefinin iki katını geçemez. Yoksa çok
	# oynayan oyuncunun hedefi sınırsız büyür ve görev ulaşılmaz olur.
	# ── ÜST SINIR VE "ZATEN TAMAM" DURUMU ─────────────────────────────────
	#
	# Üst sınır şart: sınırsız bırakılırsa günde az iş yapan oyuncunun hedefi
	# her gün birikmişin ~1,33 katına çıkar ve HER ZAMAN onun üstünde kalır —
	# görev asla bitmez, çubuk sonsuza dek kaçar. Ölçüldü: 8 → 11 → 13 → 16…
	#
	# Ama sınır ön dolumla çakışabilir: birikmiş iş şablonun çok üstündeyse
	# sınırlı hedef birikmişin ALTINDA kalır. O durumda görev ZATEN TAMAMDIR
	# ve hedefi şişirip çubuğu yarım göstermek tam da kaçınılmak istenen
	# SAHTELİK olurdu — oyuncu işi yapmıştır, karşılığını almalıdır.
	# Bu yüzden sınırın altında kalan durumda hiç ayar yapılmaz: şablon hedefi
	# kalır, görev tamamlanmış açılır ve oyuncu anında ödülünü alır.
	#
	# Sınır ayrıca YAKINSIYOR: hedef en çok şablonun iki katına çıkar, birikmiş
	# onu geçince görev tamamlanır ve zincir ilerler. Kaçış yok.
	var sablon: int = maxi(int(g.get("hedef", 1)), 1)
	var sinirli: int = mini(yeni_hedef, sablon * 2)
	if sinirli <= birikmis:
		return
	# ── ANAHTAR HAM İNDEKS (denetimde bulundu) ────────────────────────────
	# Burada `_indeks % _tanimlar.size()` yazılıyordu ama `_hedef()` ve
	# `teslim()` HAM `_indeks` ile okuyup siliyordu. `_indeks < 12` iken
	# modulo etkisiz olduğu için sorun görünmüyordu; 12'yi geçince yazma
	# 0-11'e, okuma 12,13,14…'e gidiyor ve **ön dolum ilk turdan sonra hiç
	# çalışmıyordu**. Üstelik `teslim()` ham indeksle sildiği için modulo'lu
	# anahtarlar hiç temizlenmiyor, sözlük ölü girdiyle doluyor ve her
	# kaydetmede diske yazılıyordu.
	_gun_hedef[_indeks] = sinirli


func kaydet(kayit: Object) -> void:
	# ── TOPLU YAZMA ────────────────────────────────────────────────────────
	# Her `set_value` tüm durumu diske yazıyordu; bu fonksiyon beş alan
	# yazıyor, yani BEŞ tam dosya yazımı ediyordu. `basla()/bitir()` ile
	# tek yazıma iniyor.
	if kayit.has_method("basla"):
		kayit.basla()
	kayit.set_value(_onek + "indeks", _indeks)
	kayit.set_value(_onek + "durgun", _durgun_gun)
	# ── `_son_oran` DA KAYDEDİLİR (denetimde bulundu) ──────────────────────
	# Bu alan kaydedilmiyordu ve her açılışta -1.0'a dönüyordu. `oran()`
	# her zaman [0,1] arasında olduğu için `o > -0.999` **daima doğru**
	# çıkıyor, `_durgun_gun` her açılışta sıfırlanıyordu. Gün sınırları
	# pratikte oturum sınırları olduğu için **ATLAMA_GUN asla dolmuyordu**:
	# durgunluk atlaması üretimde tamamen ölüydü, yalnız testte (tek nesne
	# bellekte yaşadığı için) çalışıyor görünüyordu.
	kayit.set_value(_onek + "son_oran", _son_oran)
	kayit.set_value(_onek + "sayac", JSON.stringify(_sayac))
	# GÜNLÜK HEDEF AYARI DA KAYDEDİLİR. Yazılmazsa yeniden açılışta şablonun
	# küçük hedefi dönüp sayaç birikmiş kalır ve görev bedava tamamlanır.
	kayit.set_value(_onek + "gun_hedef", JSON.stringify(_gun_hedef))
	if kayit.has_method("bitir"):
		kayit.bitir()


func yukle(kayit: Object) -> void:
	_indeks = int(kayit.get_value(_onek + "indeks", 0))
	_durgun_gun = int(kayit.get_value(_onek + "durgun", 0))
	_son_oran = float(kayit.get_value(_onek + "son_oran", -1.0))
	var ham := String(kayit.get_value(_onek + "sayac", "{}"))
	var v = JSON.parse_string(ham)
	_sayac = v if v is Dictionary else {}
	var ham2 := String(kayit.get_value(_onek + "gun_hedef", "{}"))
	var v2 = JSON.parse_string(ham2)
	_gun_hedef = {}
	if v2 is Dictionary:
		# JSON anahtarları metindir; indeksler sayıya çevrilir.
		for k in (v2 as Dictionary).keys():
			_gun_hedef[int(String(k))] = int((v2 as Dictionary)[k])

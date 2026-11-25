extends RefCounted
class_name Ekonomi
## ENERJİ + ÜÇLÜ PARA — sektör standardı ekonomi çekirdeği.
##
## ═══════════════════════════════════════════════════════════════════════════
## SAYILAR UYDURULMADI
## ═══════════════════════════════════════════════════════════════════════════
##
## Rakip taraması (`docs/RAKIP_TARAMASI.md`): **Travel Town ve Merge Mansion
## birebir aynı sayıyı kullanıyor** — 1 enerji / 2 dakika · en çok 100 ·
## tam dolum 3 saat 20 dakika. İki bağımsız lider aynı yerde durduysa o nokta
## denenmiş demektir; uydurmaya gerek yok.
##
##     100 enerji × 120 sn = 12.000 sn = 3 sa 20 dk   ✓ tutarlı
##
## Üçlü para da referanstan: yumuşak (coin) · sert (elmas) · inşa malzemesi.
## Tek para "neyi biriktireyim" sorusunu yok eder; üç para her kazancı bir
## karara çevirir.
##
## ═══════════════════════════════════════════════════════════════════════════
## ASIL TUZAK — ÇEVRİMDIŞI DOLUM
## ═══════════════════════════════════════════════════════════════════════════
##
## Enerji YALNIZ oyun açıkken dolarsa sistem tersine çalışır: oyuncu oyunu
## kapattığı için CEZALANDIRILIR. Referansların hiçbiri böyle yapmaz; enerji
## kapalıyken de dolar. Bu yüzden enerji "sayaç" değil, **son güncelleme
## zaman damgası** olarak tutulur ve açılışta geçen süre hesaplanır.
##
## Bunun kendi tuzağı var: **saat geriye alınırsa** fark NEGATİF çıkar.
## Kırpılmazsa damga geleceğe sıkışır ve enerji BİR DAHA HİÇ dolmaz — üstelik
## oyuncu sebebini asla anlayamaz. Negatif fark sıfıra kırpılır ve damga
## şimdiye çekilir.
##
## Saatin İLERİ alınmasına karşı çevrimdışı bir oyunda tam koruma YOKTUR
## (sunucu saati gerekir). Bilinçli kabul: bedava enerji tek kişilik bir
## oyunda kimseye zarar vermez, ama oyunun kilitlenmesi verir.

const ENERJI_MAX := 100
const ENERJI_SANIYE := 120.0      ## bir enerji için gereken saniye

const PARALAR := ["coin", "elmas", "malzeme"]

var _save                          ## SaveBus (autoload)
var _onek := ""


func _init(save, onek := "") -> void:
	_save = save
	_onek = onek


func _anahtar(ad: String) -> String:
	return _onek + ad


## Şimdiki enerji. Çağrıldığı anda çevrimdışı dolum uygulanır — bu yüzden
## okuma da yazma yapar; başka türlü "kapalıyken dolan" enerji olmaz.
func enerji(simdi := -1.0) -> int:
	_dolum(simdi)
	return int(_save.get_value(_anahtar("enerji"), ENERJI_MAX))


## `n` enerji harcar. Yetmezse HİÇBİR ŞEY yapmaz ve false döner —
## kısmi harcama, oyuncunun kaynağını sessizce yer.
func harca(n: int, simdi := -1.0) -> bool:
	if n <= 0:
		return true
	var e := enerji(simdi)
	if e < n:
		return false
	_save.set_value(_anahtar("enerji"), e - n)
	return true


## Enerji ekler (ödül, reklam, satın alma). Tavanı aşmaz.
func enerji_ekle(n: int, simdi := -1.0) -> void:
	if n <= 0:
		return
	var e := enerji(simdi)
	_save.set_value(_anahtar("enerji"), mini(e + n, ENERJI_MAX))


## Bir sonraki enerjiye kalan saniye. HUD bunu geri sayar.
func sonraki_enerjiye(simdi := -1.0) -> float:
	if enerji(simdi) >= ENERJI_MAX:
		return 0.0
	var t := _simdi(simdi)
	var damga := float(_save.get_value(_anahtar("enerji_damga"), t))
	var gecen: float = maxf(t - damga, 0.0)
	return maxf(ENERJI_SANIYE - fmod(gecen, ENERJI_SANIYE), 0.0)


## Boştan tam dolum süresi (saniye). Sabitlerin tutarlılık kanıtı.
static func tam_dolum_saniye() -> float:
	return float(ENERJI_MAX) * ENERJI_SANIYE


## ── PARA ───────────────────────────────────────────────────────────────────
func para(ad: String) -> int:
	if not PARALAR.has(ad):
		return 0
	return int(_save.get_value(_anahtar("para_" + ad), 0))


func para_ekle(ad: String, n: int) -> void:
	if not PARALAR.has(ad) or n == 0:
		return
	_save.set_value(_anahtar("para_" + ad), maxi(para(ad) + n, 0))


## Öder. Yetmezse HİÇBİRİ düşmez — kısmi ödeme yapılmaz.
func ode(ad: String, n: int) -> bool:
	if n <= 0:
		return true
	if para(ad) < n:
		return false
	_save.set_value(_anahtar("para_" + ad), para(ad) - n)
	return true


## Birden çok para birden öder. HEPSİ yetmiyorsa HİÇBİRİ düşmez —
## atomik olmayan ödeme, oyuncunun elindekini yiyip işi yapmaz.
func ode_coklu(bedel: Dictionary) -> bool:
	for ad in bedel.keys():
		if para(String(ad)) < int(bedel[ad]):
			return false
	for ad2 in bedel.keys():
		ode(String(ad2), int(bedel[ad2]))
	return true


## ── ÇEVRİMDIŞI DOLUM ───────────────────────────────────────────────────────
func _dolum(simdi := -1.0) -> void:
	var t := _simdi(simdi)
	var e := int(_save.get_value(_anahtar("enerji"), ENERJI_MAX))

	# ── DAMGA YOKSA TOHUMLA — YOKSA ENERJİ HİÇ DOLMAZ ──────────────────────
	#
	# Burada varsayılan `t`'nin KENDİSİYDİ ve bu, sistemi temiz kurulumda
	# tümüyle öldürüyordu:
	#   damga = t  →  gecen = t - damga = 0  →  kazanilan = 0  →  erken dönüş
	# yani damga HİÇBİR ZAMAN ilk kez yazılmıyordu. Eskiden tohumu atan tek
	# yer `e >= ENERJI_MAX` dalının KOŞULSUZ yazımıydı; yazma çoğalmasını
	# önlerken tam onu kapattım ve enerji harcandığı yerde SONSUZA KADAR
	# dondu. Tek çıkış elmastı.
	#
	# Testler bunu yapısal olarak göremezdi: hepsi kuruluma
	# `set_value("...enerji_damga", T)` ile damgayı ELLE tohumluyordu —
	# yani üretimde hiç olmayan adımı test kendisi yapıyordu. Ders:
	# **testin kurulumu, üretimin yapmadığı bir şeyi yapıyorsa o yol
	# test edilmemiş demektir.**
	#
	# Varsayılan artık NEGATİF bir nöbetçi: yokluk açıkça anlaşılır.
	# `null` da YOKLUK sayılır: bozuk ya da yarım yazılmış bir kayıtta anahtar
	# var ama değeri null olabilir; `float(null)` çalışma-anı hatası verir ve
	# enerji yine donar. Tip denetimi olmadan nöbetçi yetmez.
	var ham = _save.get_value(_anahtar("enerji_damga"), null)
	if ham == null or not (ham is float or ham is int):
		_save.set_value(_anahtar("enerji_damga"), t)
		return
	var damga := float(ham)

	# SAAT GERİYE ALINDI: fark negatif. Kırpılmazsa damga geleceğe sıkışır ve
	# enerji BİR DAHA dolmaz. Damga şimdiye çekilir, enerji korunur.
	if t < damga:
		_save.set_value(_anahtar("enerji_damga"), t)
		return


	if e >= ENERJI_MAX:
		# Doluyken damga ilerletilir; yoksa harcandığı an birikmiş "borç"
		# anında ödenir ve enerji harcanmamış gibi geri gelir.
		#
		# ── YAZMA ÇOĞALMASI ÖNLENDİ (denetimde bulundu) ────────────────────
		# Burası eskiden KOŞULSUZ yazıyordu. `SaveBus.set_value` her çağrıda
		# tüm durumu JSON'a çevirip diske yazar. `sonraki_enerjiye()` ilk
		# satırında `enerji()` çağırıyor ve belgesinde "HUD bunu geri sayar"
		# yazıyor — yani HUD'a bağlandığı an **saniyede 60 tam dosya yazımı**
		# olurdu: mobilde takılma ve gereksiz flash aşınması.
		# Bugün patlamıyordu çünkü HUD henüz bağlı değildi; yani kusur
		# "sistem tamamlandığında" ortaya çıkacaktı — en kötü zamanlama.
		#
		# Damga zaten güncelse yazma yapılmaz. Bir saniyelik tolerans,
		# kayan noktalı zamanın son basamağı yüzünden her karede yazmayı
		# önler.
		if absf(t - damga) >= 1.0:
			_save.set_value(_anahtar("enerji_damga"), t)
		return

	var gecen: float = t - damga
	var kazanilan := int(gecen / ENERJI_SANIYE)
	if kazanilan <= 0:
		return
	var yeni: int = mini(e + kazanilan, ENERJI_MAX)
	_save.set_value(_anahtar("enerji"), yeni)
	# ARTAN SÜRE KORUNUR: damgayı şimdiye çekmek her açılışta saniyeleri
	# çöpe atardı; sık açan oyuncu enerjisini daha yavaş doldururdu.
	if yeni >= ENERJI_MAX:
		_save.set_value(_anahtar("enerji_damga"), t)
	else:
		_save.set_value(_anahtar("enerji_damga"),
			damga + float(kazanilan) * ENERJI_SANIYE)


func _simdi(simdi: float) -> float:
	return simdi if simdi >= 0.0 else float(Time.get_unix_time_from_system())

extends Node
class_name IapBus
## Umuty — UYGULAMA İÇİ SATIN ALMA KATMANI.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR VE NE SATIYORUZ
## ═══════════════════════════════════════════════════════════════════════════
##
## Kullanıcı "ne satılabileceğini bilmiyorum" dedi. İnceleme şunu gösterdi:
## SATILABİLİR İÇERİK ZATEN ÜRETİLMİŞ, yalnız fiyat etiketi yok —
##   · okey-classic : masa rengi + taş stili seçimi (menüde duruyor)
##   · bibo-bash    : kostüm sistemi (stil puanıyla açılıyor)
##   · bibo-dash    : 11 karakter, 14.641 modüler kombinasyon
##   · card-royale  : 48 oyun, kart arkası/masa teması
## Yani sıfırdan içerik üretmeye gerek yok.
##
## İLK ÜRÜN: "REKLAMSIZ SÜRÜM". Tek seferlik, tüketilmeyen (non-consumable).
## Sebep: reklam gösteren her oyunun en doğal ve en çok satan ürünü budur;
## oyuncuya somut bir söz verir ve karşılığı anında görülür. Ayrıca kozmetik
## satıştan farklı olarak İÇERİK ÜRETİMİ GEREKTİRMEZ — bugün satılabilir.
##
## ═══════════════════════════════════════════════════════════════════════════
## SERVİS HENÜZ YOK — AMA KARAR KATMANI ŞİMDİ KURULUYOR
## ═══════════════════════════════════════════════════════════════════════════
##
## Google Play Billing / StoreKit bağlanana kadar `satin_al()` yalnız yerel
## kaydı işaretler. Servis geldiğinde YALNIZ `_gercek_satin_al()` doldurulur.
## `sahip_mi()` çağıran kod hiç değişmez.
##
## GERİ YÜKLEME ŞART: App Store, satın alımları geri yükleyen bir düğme
## OLMADAN uygulamayı REDDEDER. `geri_yukle()` o yüzden baştan var.

## Ürün kimlikleri — mağaza konsolunda da bu adlarla tanımlanacak.
const URUN_REKLAMSIZ := "reklamsiz"

## Gerçek mağaza servisi (Play Billing / StoreKit) bağlandı mı?
## false iken satın alma arayüzü HİÇ ÇİZİLMEZ ve `satin_al()` hiçbir şey
## işaretlemez. Bağlandığında bu tek satır true yapılır.
const MAGAZA_BAGLI := false

const _ANAHTAR_ONEK := "iap_"

signal satin_alindi(urun: String)


func _kayit() -> Node:
	var ml := Engine.get_main_loop()
	if ml and ml is SceneTree:
		return (ml as SceneTree).root.get_node_or_null("/root/SaveBus")
	return null


func sahip_mi(urun: String) -> bool:
	var sb := _kayit()
	if sb and sb.has_method("get_value"):
		return bool(sb.call("get_value", _ANAHTAR_ONEK + urun, false))
	var cf := ConfigFile.new()
	if cf.load("user://satinalma.cfg") != OK:
		return false
	return bool(cf.get_value("iap", urun, false))


func _isaretle(urun: String, deger: bool) -> void:
	var sb := _kayit()
	if sb and sb.has_method("set_value"):
		sb.call("set_value", _ANAHTAR_ONEK + urun, deger)
		return
	var cf := ConfigFile.new()
	cf.load("user://satinalma.cfg")
	cf.set_value("iap", urun, deger)
	cf.save("user://satinalma.cfg")


## Satın alma akışını başlat.
##
## ── MAĞAZA BAĞLI DEĞİLKEN HİÇBİR ŞEY İŞARETLENMEZ ──────────────────────────
##
## BULUNAN KUSUR: burada doğrudan `_isaretle(urun, true)` çağrılıyordu ve bu
## fonksiyon arayüzdeki "REKLAMSIZ SÜRÜM" düğmesine BAĞLIYDI. Yani oyuncu
## ayarları açıp düğmeye bir kez basınca ürünü bedava alıyordu.
##
## Bugün için gelir kaybı YOK — ortada satılan bir ürün, bağlı bir Billing/
## StoreKit kütüphanesi ya da mağaza konsolunda tanımlı bir SKU yok. Ama iki
## gerçek sonucu var:
##   1) Bu hâliyle mağazaya gönderilirse Apple "App Completeness" maddesi
##      kapsamında işlevsiz/yer tutucu özellik olarak REDDEDER.
##   2) Billing sonradan bağlanırsa, o ana kadar düğmeye basmış her oyuncunun
##      kaydında ödemesiz bir "sahip" bayrağı kalır.
##
## ÇÖZÜM BAYRAK: mağaza gerçekten bağlanana kadar `MAGAZA_BAGLI` false kalır,
## satın alma hiçbir şey işaretlemez ve arayüzdeki blok hiç çizilmez
## (bkz. scripts/systems/game_shell.gd). Billing geldiğinde tek satır değişir.
func satin_al(urun: String) -> void:
	if not MAGAZA_BAGLI:
		push_warning("IapBus: mağaza servisi bağlı değil — satın alma yok sayıldı (%s)" % urun)
		return
	# TODO(mağaza-servisi): Google Play Billing / StoreKit çağrısı buraya.
	#   Başarılı olursa `_isaretle(urun, true)` + sinyal.
	#   Başarısız/iptalde HİÇBİR ŞEY işaretlenmemeli.
	_isaretle(urun, true)
	satin_alindi.emit(urun)


## App Store ZORUNLU: kullanıcı cihaz değiştirince satın alımını geri alabilmeli.
func geri_yukle() -> void:
	# TODO(mağaza-servisi): mağazadan sahiplik sorgusu ve yerel kaydın tazelenmesi.
	pass

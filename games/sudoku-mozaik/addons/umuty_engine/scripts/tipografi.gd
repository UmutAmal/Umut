## TİPOGRAFİ ÖLÇEĞİ — `UiKit.PUNTO`'nun kaynağa taşınmış hâli.
##
## ⚠ BU DOSYA YENİ BİR ÖLÇEK İCAT ETMEZ
## ====================================
## İlk sürümüm ediyordu ve YANLIŞTI. `font_size` literallerini sayıp
## 14·19·26·35·48·65·88·120 diye bir ölçek türetmiştim. İki hatası vardı:
##
##   1. **Yanlış kanıt.** Ham `font_size` literalleri KURALIN KENDİSİ değil,
##      ONU DELEN İSTİSNALARDIR. Gerçek kural zaten `UiKit.PUNTO` içinde
##      duruyordu ve o da sayımla türetilmişti (26→15 kez · 30→13 · 22→9 …),
##      üstüne iki basamak eklenirken mevcutlar bilinçli oynatılmamıştı.
##   2. **Yanlış birim.** `dokunma_asgari = 48` yazmıştım; oyunlar **720×1280
##      tasarım tabanı** kullanıyor ve `UiKit.TOUCH_MIN = 88.0` ("Material 48dp
##      @ 720px taban"). 48 bu tabanda yarı boyuttur.
##
## Üçüncü bir doğruluk kaynağı doğmasın diye değerler `UiKit.PUNTO` ile
## BİREBİR aynı. Bu kaynağın kattığı tek şey: const bloğu oyun başına
## değiştirilemiyordu, kaynak değiştirilebiliyor.
##
## DOKUNMA HEDEFİ
## ==============
## 88 tasarım birimi = 720px tabanda Material 48dp. Apple HIG 44pt ·
## WCAG 2.5.5 AAA 44×44 ile de uyumlu. Görünen eleman daha küçük olabilir,
## VURULABİLİR alan olamaz.
class_name Tipografi
extends Resource

## Anlamsal kademeler — adlar `UiKit.PUNTO` ile birebir, göç mekanik olsun diye.
@export var micro: int = 18        ## dipnot, lisans satırı
@export var caption: int = 22      ## alt etiket
@export var muted: int = 22        ## soluk yardımcı metin
@export var label: int = 26        ## etiket  (ölçümde en sık: 15 kez)
@export var body: int = 30         ## gövde metni  (13 kez)
@export var value: int = 42        ## sayı, skor, düğme
@export var panel_title: int = 46  ## panel başlığı
@export var title: int = 72        ## ekran başlığı

## Dokunulabilir alanın asgari kenarı (tasarım birimi, 720px taban).
@export var dokunma_asgari: float = 88.0

## Boşluk ızgarası — tüm paylar bunun katı (`UiKit.GRID`).
@export var izgara: float = 8.0

## Satır yüksekliği çarpanı — punto büyüdükçe küçülür.
@export var satir_sik: float = 1.15     ## panel_title ve üstü
@export var satir_genis: float = 1.40   ## value ve altı

const ROLLER := ["micro", "caption", "muted", "label", "body",
				 "value", "panel_title", "title"]


## Anlamsal rolden punto. Tanımsız rol UYARIR ve gövdeye düşer —
## sessizce rastgele bir punto vermez.
func al(rol: String) -> int:
	match rol:
		"micro": return micro
		"caption": return caption
		"muted": return muted
		"label": return label
		"body": return body
		"value": return value
		"panel_title": return panel_title
		"title": return title
	push_warning("Tipografi: tanımsız rol '%s'" % rol)
	return body


## Rolün satır yüksekliği (piksel).
func satir(rol: String) -> float:
	var p := al(rol)
	return p * (satir_sik if p >= panel_title else satir_genis)


## Izgaraya hizalanmış boşluk — `pay(2)` = 16.
func pay(kat: float) -> float:
	return izgara * kat


## En yakın role yuvarla; göç sırasında ham puntoyu ölçeğe çeker.
## Dönen DEĞER değil ROL adıdır — çağıran `al()` ile okur.
func yuvarla(punto: int) -> String:
	var en_iyi := "body"
	var fark := 9999
	for r in ROLLER:
		var d: int = absi(al(r) - punto)
		if d < fark:
			fark = d
			en_iyi = r
	return en_iyi

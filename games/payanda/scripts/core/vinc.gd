class_name PayandaVinc
extends RefCounted
## VİNÇ — sarkaç kinematiği. SAF MANTIK, düğüm yok.
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ FAZ ZAMANDAN TÜRETİLİR, KAREDEN DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
## Kapı modeli fazı "adım" başına ilerletiyor (`faz += hiz`). Oyunda adım
## diye bir şey yok, kare var — ve kare hızı cihaza göre değişir. Faz
## doğrudan kareye bağlanırsa 60 fps telefonda 30 fps telefondan FARKLI bir
## oyun çıkar: aynı tohum aynı kuleyi vermez ve Günlük kip çöker.
##
## Bu yüzden dönüşüm burada, tek yerde yapılıyor:
##     faz += hiz * ADIM_HIZI * dt
## `ADIM_HIZI` bir adımın kaç saniye sürdüğünün tersidir ve ÖLÇÜLMÜŞ bir
## değer değil, kapı modelini saniyeye çeviren SABİT bir köprüdür.
##
## Doğrulama: `tests/model_kaniti.gd` modeli ADIM biriminde sınıyor; bu
## dosya yalnız adımı saniyeye çeviriyor. İkisi ayrı tutuluyor ki bir gün
## "oyun çok hızlı" diye `ADIM_HIZI` değiştirildiğinde model kanıtı YEŞİL
## KALSIN ve değişikliğin kapıyı geçersiz kılmadığı belli olsun.

## Bir "adım" kaç saniye sürer. 0,0167 s = 60 adım/sn seçilmedi BİLEREK:
## 60 adım/sn'de sarkaç bir turu ~1,9 saniyede tamamlıyor ve bu, tek
## dokunuşluk bir oyun için fazla hızlı (GDD §7: bırak→temas < 80 ms, ama
## salınım turu oyuncunun nişan alabileceği kadar uzun olmalı).
## 20 adım/sn'de tur ~5,7 saniye.
const ADIM_HIZI := 20.0

var faz := 0.0
var hiz := PayandaKule.BASLANGIC_HIZ
## Duraklatma/menü sırasında sarkaç DURUR — yoksa menüden dönen oyuncu
## kendini hiç istemediği bir fazda bulur.
var duruyor := false


func kur(baslangic_faz: float, baslangic_hiz: float) -> void:
	faz = baslangic_faz
	hiz = baslangic_hiz
	duruyor = false


func ilerle(dt: float) -> void:
	if duruyor:
		return
	faz += hiz * ADIM_HIZI * dt


func x() -> float:
	return sin(faz) * PayandaKule.VINC_MENZIL


## Salınımın hangi noktasındayız — arayüz vinç kolunun eğimini buradan alır.
## −1 (tam sol) … +1 (tam sağ)
func oran() -> float:
	return sin(faz)


## Salınım hızı (yön dâhil). İpin sallanma açısı ve halatın gerilmesi
## buradan türetilir; sabit açıyla çizilen bir vinç ÖLÜ görünür.
func hiz_orani() -> float:
	return cos(faz)

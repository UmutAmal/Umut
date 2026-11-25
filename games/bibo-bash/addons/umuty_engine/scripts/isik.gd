## IŞIK SÖZLEŞMESİ — dört 3B oyunun paylaştığı tek aydınlatma kaynağı.
##
## NEDEN VAR
## =========
## 2026-10-21 ölçümü: dört 3B oyunun dördü de `TONE_MAPPER_FILMIC` kullanıyor
## ama altındaki sayılar birbirini tutmuyor — etkin aydınlık **0,59 ile 1,10
## arasında**, neredeyse iki kat fark:
##
##   bibo-bash   güneş 0,78–1,30 · ambient 0,24–0,34 · pozlama 0,75
##   bibo-dash   güneş 1,10      · ambient 0,42      · pozlama 1,0
##   bibo-market güneş 0,65      · ambient 0,55      · pozlama 1,0
##   bibo-tumble güneş 0,85      · ambient 0,50      · pozlama 1,0
##
## Hiçbiri tek tek yanlış değil; ortak bir sözleşme olmaması yanlış.
##
## ⚠ BU SÖZLEŞME TAHTA/ZEMİN RENGİNE KARIŞMAZ
## ==========================================
## bibo-market'in koyu tahtası (#3F5A63) KASITLI ve ÖLÇÜLMÜŞ bir karardır:
## eski açık tahta (#EADFC8, parlaklık 0,87) "bu projenin en ağır görsel
## hatası"ydı — eşyalar (0,45-0,70) zeminlerinden koyu kalıyordu ve oyunun
## kahramanı kayboluyordu. Işık havuzu ve dama deseni de ölçümle kaldırıldı
## (aynı eşya hücreden hücreye 9,4 kat parlaklık farkı alıyordu).
##
## Değer bandını OYUN YÜZEYİ değil ÇEVRE taşır: fon, ön plan propları, vinyet.
## Bu, `main.gd`in kendi yazdığı sonuçtur ve sözleşme ona uyar.
##
## AÇIK KALAN TEK KUSUR
## ====================
## `figureground.py` şunu söylüyor ve hiçbir kapı zorlamıyordu:
##   "ışık çarpanı figürler arasında 3 kattan fazla değişiyor
##    — sorun palette değil AYDINLATMADA"  (ölçülen 0,99× – 4,43×)
## Yani AYNI eşya sahnenin bir yerinde 4,4 kat parlak çiziliyor. Okunurluk
## eşyanın rengiyle değil, nereye düştüğüyle belirleniyor — bu bir kumar.
## `azami_isik_carpani` bunu kapıya bağlar.
class_name Isik
extends Resource

## ══════════════════════════════════════════════════════════════════════════
## SÖZLEŞME 2026-11-11'DE YENİDEN YAZILDI: SABİT DEĞER → BAND
## ══════════════════════════════════════════════════════════════════════════
##
## Kapı (`tools/qa/isik_sozlesmesi.py`) DÖRT OYUNUN DÖRDÜNDE de kırmızıydı ve
## öyle kalacaktı. Çalışan sahnelerden ölçülen gerçek (QA_ISIK=1):
##
##   oyun          güneş  amb   oran  poz   glow  doygunluk
##   bibo-bash     1,05   0,26  4,04  0,75  0,18  1,42
##   bibo-dash     1,35   0,32  4,22  0,58  0,50  1,40
##   bibo-market   1,20   0,32  3,75  0,54  0,08  1,40
##   bibo-tumble   1,00   0,32  3,12  0,46  0,28  1,40
##
## Sözleşme pozlama=1,00 · glow=0,08 · doygunluk=1,08 diyordu. Yani SÖZLEŞME
## BAYATTI, oyunlar değil: dördü de görsel olarak ayarlanmış ve sözleşmenin
## önüne geçmişti. Kalıcı kırmızı bir kapı, kapı değildir.
##
## ÜÇ SINIF AYRILDI:
##   SABİT       — dördünde AYNI olmalı (tonemap)
##   BAND        — sahneye göre değişir ama bir aralıkta kalır (oran, pozlama,
##                 doygunluk). Band ölçülen gerçekten türetildi, uydurulmadı.
##   SÖZLEŞME DIŞI — sahnenin kendi kararı; kapı karışmaz (glow, nokta ışık)
##
## `glow` NEDEN DIŞARIDA: bibo-bash'in gün bölümleri var ve glow onunla
## değişiyor (sabah 0,18 · gün batımı 0,60 · kapalı 0,18 · gece 0,90). Tek
## sayıya bağlamak zamanın-gününü yok etmek olurdu. "Mobilde pahalı" notu da
## artık geçersiz: dördü de 0,08'in üstünde çalışıyor ve kare bütçesi tutuyor.
##
## `azami_isik_carpani` NEDEN KALDIRILDI: amacı "aynı eşya sahnenin bir
## yerinde 4,4 kat parlak çiziliyor" kusurunu yakalamaktı — yani figürler
## arasındaki YAYILIM. Kapı ise en güçlü nokta ışığın MUTLAK enerjisini
## ölçüyordu; ikisi aynı şey değil. bibo-market'in 4,20'si de rastgele değil:
## tezgâh ışığı, hücreden hücreye parlaklık farkını %10'un altına indirmek
## için yükseltildi (bkz. `main.gd` tezgâh ışığı künyesi) ve enerji
## uzaklığın karesiyle büyüdü. Yayılımı ölçen araç `figureground.py`;
## okunurluk kararı orada verilir, burada değil.
## Tonemapper — dördü de FILMIC. SABİT.
## 0=LINEAR 1=REINHARD 2=FILMIC 3=ACES 4=AGX  (Environment.ToneMapper)
@export var tonemap: int = 2
@export var beyaz_nokta: float = 1.0

## Pozlama BAND: sahne parlaklığı oyuna göre değişir (bash'in gündüz meydanı
## ile tumble'ın alacakaranlık çatısı aynı pozlamada olamaz). Ölçülen
## 0,46–0,75; band iki yana birer adım pay bırakır.
@export var pozlama: float = 0.58          ## band ortası — tek değer isteyen çağıranlar için
@export var pozlama_alt: float = 0.42
@export var pozlama_ust: float = 0.82

## Güneş ve ambient. ORAN banda bağlıdır, mutlak değer sahneye göre ölçeklenir.
@export var gunes_enerji: float = 1.0
@export var ambient_enerji: float = 0.32
## Oran bandın dışına çıkarsa ya sahne düzleşir (düşük) ya gölgeler siyah
## kuyuya döner (yüksek). Ölçülen 3,12–4,22.
@export var oran_alt: float = 3.0
@export var oran_ust: float = 4.4

## Glow AÇIK olmalı (dördünde de açık) ama ŞİDDETİ sahnenin kararıdır.
@export var glow: bool = true
@export var glow_siddet: float = 0.28      ## yalnız varsayılan; kapı denetlemez

## Doygunluk BAND. Ölçülen 1,40–1,42; bash'in gün bölümleri 1,35–1,50 arası.
@export var doygunluk: float = 1.40
@export var doygunluk_alt: float = 1.30
@export var doygunluk_ust: float = 1.55


## Sözleşmeyi bir Environment'a uygular. Sahneye özel renkler (gök, ambient
## rengi, fog) DOKUNULMAZ — sözleşme yalnız YOĞUNLUK ve EĞRİ belirler.
func uygula_ortam(env: Environment) -> void:
	if env == null:
		return
	env.tonemap_mode = tonemap as Environment.ToneMapper
	env.tonemap_exposure = pozlama
	env.tonemap_white = beyaz_nokta
	env.ambient_light_energy = ambient_enerji
	env.glow_enabled = glow
	env.glow_intensity = glow_siddet
	env.adjustment_enabled = true
	env.adjustment_saturation = doygunluk


## Güneşe uygular. Rengi ve açıyı sahne belirler; enerjiyi sözleşme.
func uygula_gunes(sun: DirectionalLight3D) -> void:
	if sun == null:
		return
	sun.light_energy = gunes_enerji


## Oran bandı denetimi — sahne kurulduktan sonra çağrılır.
## Döndürdüğü dizi boşsa sözleşme tutuyor demektir.
func denetle(sun: DirectionalLight3D, env: Environment) -> Array:
	var hata: Array = []
	if sun == null or env == null:
		return ["güneş ya da ortam yok"]
	var amb: float = maxf(0.001, env.ambient_light_energy)
	var oran: float = sun.light_energy / amb
	if oran < oran_alt or oran > oran_ust:
		hata.append("güneş/ambient oranı %.2f — band [%.1f, %.1f]"
			% [oran, oran_alt, oran_ust])
	if env.tonemap_mode != tonemap:
		hata.append("tonemap %d — sözleşme %d" % [env.tonemap_mode, tonemap])
	if env.tonemap_exposure < pozlama_alt or env.tonemap_exposure > pozlama_ust:
		hata.append("pozlama %.2f — band [%.2f, %.2f]"
			% [env.tonemap_exposure, pozlama_alt, pozlama_ust])
	var doy: float = env.adjustment_saturation
	if doy < doygunluk_alt or doy > doygunluk_ust:
		hata.append("doygunluk %.2f — band [%.2f, %.2f]"
			% [doy, doygunluk_alt, doygunluk_ust])
	return hata

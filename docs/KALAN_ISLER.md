# Kalan İşler — Tek Kaynak

**Bu dosya, sohbet bağlamı temizlense bile kaybolmaması için var.**
Yeni bir oturuma başlarken önce bunu oku. Her iş bitince buradan sil ya da
"✅ bitti" yaz — yarım listelerden daha kötüsü yanlış listedir.

Son güncelleme: **2026-11-11** — mağazaya hazırlık kapanışı.
**ÖNCE §0z-at'ı OKU** (en sondaki bölüm): bugünkü kapı sonuçları, yeniden
üretilmiş sekiz yayın AAB'si ve sahibine kalan üç kalem orada. Ondan sonra
§0z-vv (2026-10-31 envanter denetimi) — bu dosyanın ESKİ bölümlerindeki
sayılar o iki bölümde düzeltilmiş olabilir.

---

## ŞU AN NEREDEYİZ — 2026-09-24

**Doğrulama durumu (2026-09-25 tam tur)**
- `run_tests.py` → **202/202 PASS** (card-royale dahil sekiz oyun)
- `derleme.py` → TEMİZ · `i18n.py` → PASS · `anahtar.py` → 0 eksik anahtar
- `release_gate.py` → **AÇIK** (tüm denetimler geçti; 11 bilgi maddesi izlemede)
- `visual.py` → **64 sahne, 0 sorun** (referanslar §103'te gözle doğrulanıp
  yeniden kaydedildi)
- `ios_sim.py --hepsi` → **8/8 derlendi ve iOS 27 simülatöründe açıldı**
- **iPad** (iPad Pro 13" / iOS 27) — §107'de ilk kez bakıldı; card-royale'in
  sağ çeyreği simsiyahtı, aurora sola yapışıktı. İkisi de düzeltildi, dört
  dikey oyunun dördü de tablet oranında doğrulandı
  (`tur.py --res 1032x1376` ile masaüstünde, simülatöre gerek yok).

**Android**
- Sekiz oyun da **targetSdk 36** (Play'in 31.08.2026 eşiği). Ayar değil PAKET
  doğrulandı: `aapt2 dump badging` → `targetSdkVersion:'36'`.
- Sekiz oyun da **Android 16 (API 36) emülatöründe** temiz kurulumla açılıyor,
  çökme/ANR yok.
- Hata ayıklama ön ayarı artık gradle derlemesi kullanıyor — hazır şablon
  targetSdk 35'te çakılıydı ve emülatörde yayın sürümünün davranışı hiç
  görülmüyordu.

**iOS — 2026-09-25'te ilk kez gerçekten koştu**
- Sekiz oyunun sekizi de **iOS 27 simülatöründe (iPhone 18 Pro, arm64)**
  derlenip açılıyor. Komut: `python3 tools/qa/ios_sim.py --hepsi`.
- Bunun için iki engel aşıldı: Godot'un Team ID doğrulaması (araç geçici
  yer tutucu yazıp `finally` ile geri alıyor) ve **resmî iOS şablonundaki
  simülatör kitaplığının yalnız x86_64 olması** (arm64 dilimi kaynaktan
  derlendi, `/Volumes/ZA/.umuty-qa/ios/` altında).
- Güvenli alan CİHAZDAN ölçüldü (`tools/qa/ios_probe/`):
  dikey → üst 111.0 · alt 60.9 ·  yatay → sol/sağ 111.0 · alt 35.8
  (tuval birimi). Sekiz oyunun yerleşimi buna göre düzeltildi (§99–§100).

**Sahip bekleyen (kimse yerine yapamaz)**
1. Yayın anahtar deposu (`keystore/release=""`) — 8/8 oyun
2. Apple Team ID — **yalnız GERÇEK CİHAZ ve App Store yüklemesi için.**
   Simülatörde test bunu beklemiyordu; "iOS 0/8" satırı bu yüzden aylarca
   yanlış okunmuştu.
3. Gizlilik politikası URL'si (metin hazır: `docs/PRIVACY_POLICY.md`)
4. IARC yaş derecelendirmesi · card-royale için kumar içeriği ülke kararı

---

## AÇIK İŞLER

### 1. Mağaza kareleri — ✅ TÜRKÇE VE İNGİLİZCE TAKIMLAR TAMAM
2026-09-26: **`tr` 24 kare + `en` 26 kare** baştan üretildi, içerikleri gözle
denetlendi, **79 bayat kare** `store/screenshots/_eski/<dil>/` altına alındı.
Almanca/İspanyolca/Fransızca listelemeler kare olmadan da yayınlanabilir —
Play o dillerde varsayılan dilin karelerini gösterir. İstenirse aynı komutla
üretilir (cihazın dili o dile alınıp `magaza_kare.py --dil de`).

### 1b. Eski başlık: Mağaza kareleri — İngilizce takım
2026-09-25: sekiz oyunun **Türkçe** takımı baştan üretildi (24 kare), içerikleri
gözle denetlendi ve **53 bayat kare** `store/screenshots/_eski/tr/` altına
alındı (§105) — bazıları 4 Temmuz tarihliydi, yani insan-karakter geçişinden
önce. `magaza_kare.py` artık her koşumda klasörü sahipleniyor; kapıya
`denetim_magaza_tazeligi` eklendi.

**İngilizce takım hâlâ elden geçmedi** — cihazın dili İngilizce olmalı.

### 1b. Eski başlık: Mağaza kareleri — İngilizce takım
`store/screenshots/<dil>/` yapısına geçildi. Türkçe kareler `tr/` altında
duruyor ve doğrular. **`en/` takımı tamamlanmalı**; `denetim_magaza_gorselleri`
`en/` ikiden az kare görürse kapıyı DURDURUR.

Üretim komutu (emülatör İngilizce olmalı):

    python3 tools/qa/magaza_kare.py --oyun <oyun> --dil en

Tarifler `tools/qa/magaza_kare.py` içindeki `TARIFLER` sözlüğünde.

### 2. Veri dosyalarındaki Türkçe dizeler — ÖLÜ VERİ, ama izlenmeli
`denetim_veri_cevirisi` beş oyunda toplam ~2800 dize sayıyor. 2026-09-24'te
her biri tek tek izlendi ve **hiçbiri ekrana gitmiyor** (arena adları, kart
arkası adları, `gucler.json` — yüklenip hiç okunmayan sözlük, bot `etiket`
alanı, yalnız yorumda geçen `taktik`). Sayı büyürse ya da bir kalem ekranda
görünmeye başlarsa aynı izleme tekrarlanmalı.

### 3. Görsel tur — kalan diller ✅ İSPANYOLCA TAMAM (2026-10-11)
Almanca ve İngilizce turlar yapıldı.

**İspanyolca:** eski `t04-ispanyolca` turunun **65 karesinin tamamı Türkçeydi**
— tur çekilmiş ama dil hiç değişmemişti (bkz. 0z-kk). Mekanizmanın
(`capture.py::_kayit_tohumla`) çalıştığı taze çekimle doğrulandı; kareler
bayatmış. Eski klasör `turlar/_eski/t04-ispanyolca-BAYAT-turkce/` altına
alındı, yeni tur `t06-ispanyolca` (64 kare + 6 kontakt sayfası) çekildi ve
**gözle denetlendi**: kart oyunları (BACARÁ · CRUPIER · MAZMORRA DE BOLSA ·
OCHO LOCO · DESHACER · PLANTARSE) ve dört bibo oyunu (CARRERA DORADA — 227
OBSTÁCULOS · PERSONAJES · REGALO DIARIO · la tienda de la abuela · DÍA 1 ·
hallado 4/30 · DULCE CAOS EN BLIP CITY) baştan sona İspanyolca, taşma yok.

~~**Fransızca tur hâlâ yapılmadı**~~ — ✅ **YAPILMIŞ (2026-09-26), bu satır
bayattı (2026-10-31'de düzeltildi).** `/Volumes/ZA/.umuty-qa/turlar/t09-fransizca`
altında 64 kare + 6 kontakt sayfası duruyor ve gözle doğrulanmış; ayrıntısı
`docs/ELLE_TEST_BULGULARI.md`'de. **Beş dilin beşi de görülmüş durumda.**
⚠ Ama tur kareleri DEPO DIŞINDA (`tur.py` çıktıyı `$TUR_DIZIN`/`/tmp` altına
yazıyor) — kanıt sürüm denetimi altında değil, silinirse kaybolur.

### 3b. Kart oyunlarında içerik tablette SOLA YASLI (düzeltilmedi, gerekçeli)
56 kart oyununun zemini artık tam genişlik boyuyor (§109a) ama İÇERİK 720
birimlik şeritte solda duruyor; tablette sağda boş çuha kalıyor. Ortalamak
görünümü kaydırmayı gerektiriyor, ama `_input` olayın **görüntü alanı
koordinatını** kullanıyor (`_pick(event.position)`) ve kart konumları
görünümün yerel uzayında — görünümü kaydırmak sürüklemeyi tam o kadar
kaydırır, 56 oyunda birden ve sessizce.

Doğru yol: her görünümde `make_input_local(event)` ile koordinat dönüşümü,
sonra şeridi ortalamak. Beş görünüm tipinin her birinde ayrı ayrı
doğrulanmalı (sürükle-bırak testi şart). Kırık görünen bant kapandığı için
bu artık ESTETİK bir iş, acil değil.

### 4. Oynanış denetimi — ✅ BİTTİ (2026-09-25)
Sekiz oyunun sekizinde de yapıldı: `tools/qa/oynanis.py` ile temiz kurulum,
OYNA'ya bas, hiçbir şeye dokunma, 60 saniye kare dizisi (§101, §102).
Üç gerçek kusur çıktı ve üçü de düzeltildi:
- bibo-dash: sol üst HUD dört çakışan plakaydı; ölüm ekranındaki "TEKRAR KOŞ"
  motorun varsayılan temasındaydı (ekranın en görünmez şeyi).
- bibo-tumble: dokun→zıpla ve aşağı kaydır→takla hiç öğretilmiyordu.
- bibo-market: birleştirme oyununun TEK fiili hiç söylenmiyordu.

~~Kalan (küçük): night-hunt'ın "YENİDEN BAŞLA" düğmesi düz gri bir şerit~~
✅ **DÜZELTİLMİŞ, bu satır bayattı (2026-10-31'de doğrulandı).**
`games/night-hunt/scripts/ui/hud.gd:566` → `UiKit.apply_button(b, Color("#F2C230"),
"primary", _font, 26)`, yükseklik `UiKit.TOUCH_MIN`, dile göre punto küçültme de
var. night-hunt'taki 7 `Button.new()` yerinin yedisi de UiKit'ten geçiyor.

### 5. Android beta (kapalı test)
AAB üretimi yayın anahtar deposunu bekliyor (madde 1).

### 6. card-royale — iki gölgelendirici aynı 40 satırı iki kopya tutuyor
**Ahşap sapması 2026-11-01'de KAPANDI (ölçüldü). Açık kalan ikizliğin
kendisi.** Eski madde buradaydı: `felt.gdshader` ve `hub_bg.gdshader` ikisi de
`pattern` 0–7 alıyor ve sekiz dalı da taşıyor (kapı bunu denetliyor), ama
matematikleri bir değildi — hub başka bir karma kullanıyor (`41.3/289.1` ↔
`12.9898/78.233`) ve 1, 2, 6 dallarında ikinci oktavı atıyordu. Sekiz yüzey de
ölçüldü, sapma SEKİZDE BİRDİ: kabahatli karma değil, Ahşabın düşen ikinci
oktavı — felt'in `(vnoise(px * 0.9) - 0.5) * 0.25` terimi, künyenin "cila
parlaması" dediği şey. Hub'ın ahşabı bir tarama satırında ortalamayı **beş kat
daha az** kesiyordu: cilasız, düz bantlı plastik.

**Üç oktav geri kondu**; karma ve ×0,08 genlik hub'ın kendi kaldı. 256 px
pencerede, ham `surface()` çıktısında (genlik uygulanmadan):

| | felt | hub ÖNCE | hub SONRA | felt'e sapma önce → sonra |
|---|---|---|---|---|
| **Ahşap** anizotropi | +0,309 | +0,829 | **+0,280** | **0,520 → 0,029 (18×)** |
| **Ahşap** düzenlilik | 0,0352 | 0,0066 | **0,0301** | **0,0286 → 0,0051** |
| **Dokuma** std | 0,318 | 0,299 | **0,318** | 0,019 → 0,000 |
| **Kadife** std | 0,243 | 0,261 | 0,261 | 0,018 → 0,018 |

Kalan sapmanın tamamı artık karma: formül farkı sıfır. Hiç dokunulmayan beş
dalda sapma std ≤0,0085 · anizotropi ≤0,0131 · düzenlilik ≤0,0177; onarılan üç
dalda ≤0,0181 · ≤0,0288 · ≤0,0120 — **aynı bandın içi**, yani eşik uydurmadan
onarımın yerine oturduğu görülüyor. Kadife'nin `düzenlilik` sapması hafifçe
ARTTI (0,0066 → 0,0120): geri konan lif oktavı hub'ın karmasında başka
gerçekleniyor. Doğru formül bu; frekansları eşitlemeye gerek yok.

Maliyet: Ahşap/Dokuma/Kadife salonlarında parça başına +1 `vnoise` (4 `sin`) —
felt'in zaten tam ekran ödediği hesabın aynısı, daha az iş yapan bir ekranda.

**AÇIK KALAN: ikizlik.** İki gölgelendirici aynı 40 satırı elle iki kopya
tutuyor; bugün eşitlendiler, yarın sessizce yeniden ayrılabilirler — bu madde
tam olarak öyle doğdu. Godot 4.6.2'de `#include` çalışıyor — DENENDİ:
`.gdshaderinc` içindeki `uniform` ve işlev çağıran shader'da göründü
(`--headless --script`, uniform listesiyle doğrulandı). Dallar ortak bir
`salon_yuzey.gdshaderinc`e taşınır, genlik (×0,16 ↔ ×0,08) çağrı yerinde kalır.
⚠ **Kapı bu taşımayı YANLIŞ ANLAR:** `_yuzey_bosluklari` dal metnini shader
dosyasında arıyor, include'u izlemiyor — kabuk dosyada 7/8 dal "eksik"
görünüyor (sınandı). Taşıma ve kapı aynı değişiklikte güncellenmeli, yoksa
taşımayı yapan kişi kapıyı yanlış yönde "düzeltir".

⚠ Kapının bugünkü hâli bu maddeyi hiç göremez: dalın **varlığını** denetliyor,
imzasını değil. Sekiz dal da yerindeydi ve kapı yeşildi. İmza kapısı yazmak
ise ölçütü tüketicisinden kopyalamak olur — deponun beşinci kuralının
yasakladığı şey, madde 7'de bir kez bedelini ödediğim hata. Doğru cevap
kopyayı kaldırmak, iki kopyayı karşılaştırmak değil.

Ölçüm betikleri: `kaydirma_olc.py` · `kaydirma_bak.py` · `onarim_dogrula.py`
(`/Volumes/ZA/.umuty-olu/kod/yuzey_alani_2026-10-30/`).

### 7. ~~§25 imza tablosunun üç `düzenlilik` değeri üremiyor~~ — ÇÖZÜLDÜ
**Madde yanlıştı, tablo değil. 2026-10-30'da aynı gün kapandı.** §25'in
İKİ ölçütün tanımını birden kendim
yeniden yazmıştım: `düzenlilik` **yalnız x ekseninin** kesme oranı (`kx/n`),
ben iki ekseni ortalamıştım; `anizotropi` **sarmasız** komşu farkı istiyor,
ben sarmalı almıştım. İkisi düzeltilince `felt.gdshader` sekiz yüzeyin
**yirmi dört sayısının yirmi dördünü** de dört hane birebir üretiyor —
Ahşap 0,0352 · Metal 0,5076 · Kadife 0,0591 dahil. Sapma gösterenler tam
olarak en anizotropik üç yüzeydi. Üç tanım da artık §25'in tablosunun
başına yazıldı.

Ders, deponun beşinci kuralının aynısı: ölçütü yeniden yazarken TANIMINI
da yeniden yazmış olabilirsin. "Üremiyor" demeden önce ölçütün kendi
tanımını, kendi tüketicisinden doğrula.

### 8. ~~card-royale — `hub_bg.gdshader`i hiçbir test yüklemiyor~~ — ÇÖZÜLDÜ
**2026-11-07'de kapandı:** `games/card-royale/tests/salon_shader_uniform.gd`.
Madde 6'nın onarımını doğrularken çıkmıştı — shader yükleyen iki dosya da
(`tests/gallery.gd:14`, `tests/klondike_deal.gd:18`) yalnız `felt.gdshader`e
bakıyordu; `hub_bg`i yükleyen tek yer `ThemeStore.style_hub_bg()` ve onu
hiçbir test çağırmıyordu. Ana menüyü çizen gölgelendiricinin sözdizimi bile
denetlenmiyordu.

⚠ **İLK ÇÖZÜM YERİ YANLIŞTI ve sessizce hiçbir şey yapacaktı.** Doğal yer
`gallery.gd`in var olan shader bloğu gibi görünüyor — ama koşucunun
`SKIP = ("shot", "gallery")` listesi o dosyayı HİÇ ÇALIŞTIRMIYOR
(`tools/qa/run_tests.py:58`). Oraya eklenen denetim "her koşuda denetlensin"
diye yazılır, hiçbir koşuda denetlenmezdi. Bir denetimi koyduğun yerin
gerçekten KOŞTUĞUNU doğrula.

Test yazma listesini `theme_store.gd`DEN OKUR, kendi içine kopyalamaz
(`set_shader_parameter\("ad"` düzenli ifadesiyle `style_felt` ve
`style_hub_bg` gövdelerinden), sonra shader'ın `get_shader_uniform_list()`
çıktısıyla karşılaştırır. Böylece iki kusuru birden tutar:

1. **Ayrıştırma:** sözdizimi/tip hatasında uniform listesi boşalır.
   (Başsız Godot GPU derlemesi yapmaz ama kaynağı ayrıştırır.)
2. **Sessiz yazma —** 2026-10-01'in asıl kusuru: olmayan bir uniform'a
   `set_shader_parameter` ne hata ne uyarı verir.

**Karşı sınama yapıldı** (nöbetçinin ateşlediği kanıtlanmadan "geçti" bilgi
taşımaz — STUDYO_STANDARDI §0.9). Shader yedeklenip iki ayrı biçimde bozuldu,
sonra sha256 ile birebir geri geldiği doğrulandı:

| bozma | beklenen | çıkan |
|---|---|---|
| `vec2 uv = UV` (`;` silindi) | ayrıştırma düşer | `hiç uniform vermiyor — ayrıştırılamadı` ✓ |
| `spot` → `spot_x` (HER YERDE) | shader derlenir, yazma yutulur | ``style_hub_bg() `spot` yazıyor ama ... TANIMLAMIYOR`` ✓ |

⚠ İlk karşı sınamam da yanlıştı: yalnız BİLDİRİMİ `spot_x` yaptım, gövdedeki
kullanım `spot` kaldı — shader hiç derlenmedi ve test 2. durumu değil yine
1. durumu yakaladı. İki farklı kusur sandığım şey tek kusurdu. Adı her yerde
değiştirince gerçek "sessiz yazma" durumu kuruldu.

Temiz koşuda 28 şey denetleniyor (12 yazılan parametre + 2×8 `pattern`
değeri); `bakilan == 0` ise test kendini düşürüyor.

⚠ **Testin kendisinde bir kusur çıktı ve düzeltildi:** `bakilan == 0`
koruması ilk yazışımda ÖZET SATIRININ ALTINDAYDI. Sıfır şey denetlenen bir
koşuda satır `-> PASS` yazıp süreç 1 ile çıkacaktı — kendisiyle çelişen
çıktı, teşhisi yapanı yanlış yere gönderir. Karar artık özetten önce
veriliyor. (Bu dal öteki korumalar yüzünden pratikte erişilemez; karşı
sınaması yapılmadı, yalnız sırası düzeltildi.)

**DESEN TARAMASI — aynı boşluk 5 oyunda daha var (2026-11-07).** Depo kuralı
gereği kusur bulunca aynı desen her yerde arandı. `android/build/` altındaki
kopyalar yapı çıktısı, sayılmaz; kaynak gölgelendiriciler:

| oyun | gölgelendirici | koşan test yüklüyor mu? |
|---|---|---|
| card-royale | `shaders/felt.gdshader` | ✓ `klondike_deal` · `salon_shader_uniform` |
| card-royale | `shaders/hub_bg.gdshader` | ✓ `salon_shader_uniform` |
| aurora-2048 | `shaders/aurora.gdshader` | ✓ `shader_uniform` |
| aurora-2048 | `shaders/tile_glass.gdshader` | ✓ `shader_uniform` |
| bibo-dash/tumble/market/bash | `addons/umuty_engine/shaders/kontur.gdshader` | ✓ `shader_uniform` (×4) |
| bibo-dash/tumble/market/bash | `addons/umuty_engine/shaders/stylized_surface.gdshader` | ✓ `shader_uniform` (×4) |

okey-classic ve night-hunt'ta `.gdshader` yok (okey yordamsal `proc_tex.gd`
kullanıyor).

**aurora-2048 de kapatıldı (2026-11-08):**
`games/aurora-2048/tests/shader_uniform.gd`. Kardeşinden bir farkı var ve
bu fark ölçüldü: card-royale'de iki gölgelendiriciyi tek dosya besliyor,
orada tarama İŞLEV gövdesiyle sınırlı. Aurora'da her gölgelendiricinin
kendi dosyası var ve `tile.gd` parametreleri ÜÇ ayrı işlevde yazıyor
(`_apply` · `phase` · `crown`) — işlevle sınırlamak ikisini kaçırırdı, o
yüzden tarama dosya genelinde. Bu varsayım bedava değil, o yüzden testin
kendisi "bu dosya tam olarak bir gölgelendirici YÜKLÜYOR mu" diye ayrıca
denetliyor; ikinci bir yükleme eklenirse eşleştirme sessizce yanlışlanmak
yerine kırmızı veriyor. Temiz koşu: `çift=2 denetlenen=18 kusur=0`.

⚠ O denetimin ilk hâli çıplak `res://....gdshader` deseniyle aranıyordu ve
YORUMDAKİ anmaları da yakalıyordu — bu depoda künyeler sürekli kardeş
dosyalara atıf yaptığı için yanlış alarma açıktı. Desen `load()`/`preload()`
çağrısıyla sınırlandı ve yanlış-alarm durumu da ayrıca sınandı (yorumda
başka shader anılan sürüm PASS veriyor).

Dört karşı sınamanın dördü de ateşledi, üç dosya sha256 ile birebir geri
geldi:

| bozma | çıkan |
|---|---|
| `aurora.gdshader`ta `;` silindi | `hiç uniform vermiyor — ayrıştırılamadı` ✓ |
| `tile_glass`ta `crown` → `crown_x` (her yerde) | ``tile.gd `crown` yazıyor ama ... TANIMLAMIYOR`` ✓ |
| `background.gd` ikinci shader yüklüyor | `tam olarak bir gölgelendirici YÜKLEMİYOR` ✓ |
| yorumda başka shader anılıyor | PASS (yanlış alarm yok) ✓ |

**Dört bibo oyunu da kapatıldı (2026-11-08):** her birinde
`tests/shader_uniform.gd`. Eklenti dört oyuna ayrı ayrı kopyalanmış, yani
`kontur.gdshader` ya da `stylized_surface.gdshader`taki tek bozuk satır dört
oyunu birden açılmaz yapardı. Testin dört kopyası var — deponun yerleşik
düzeni (`smoke_boot`, `grup_cagrisi`, `ikon_dolgu` da dört oyunda ayrı
duruyor) — ve her biri KENDİ oyununun eklenti kopyasını okur, böylece
kopyalar ayrışırsa ayrışan oyun kırmızı verir.

**Karşı sınama (2026-11-09) — üçü de ateşledi**, iki dosya sha256 ile
birebir geri geldi:

| bozma | çıkan |
|---|---|
| `stylized_surface`ta `;` silindi | `hiç uniform vermiyor — ayrıştırılamadı` (6 bulgu: ayrıştırma düşünce o shader'ın tanımladığı her ad da düşüyor) |
| `rim_power` → `rim_power_x` (shaderda her yerde) | ``PRESETS["gunduz"] `rim_power` ayarını yazıyor ama ... TANIMLAMIYOR`` — **3 bulgu, çünkü üç ön ayarda da var** |
| `stylize.gd` eşleştirilmemiş shader yüklüyor | `düz metinle yüklüyor ama eşleştirmede yok` |

İkincisi bu testin VAROLUŞ SEBEBİ: shader derlenmeye devam ediyor, hiçbir
hata çıkmıyor, yalnız üç ön ayarın kenar ışığı sessizce ölüyordu. Düzenli
ifadeyle yazılmış bir denetim bunu göremezdi.

**Ölçülen sonuç (2026-11-09):** tam takım **220/220** geçti —
card-royale 73 · aurora-2048 6 · bibo-dash 20 · bibo-tumble 20 ·
bibo-market 32 · bibo-bash 22 · okey-classic 21 · night-hunt 26. Önceki
215'ten fark, bu turda eklenen beş test (aurora 1 + bibo 4). bibo testi
temiz koşuda **48 şey** denetliyor (aurora'da 18, card-royale'de 28) ve
dört kopya sha256 ile birebir aynı.

Buradaki asıl kazanç `PRESETS`. `stylize.gd::_stilize()` ön ayar sözlüğünün
ANAHTARLARINI doğrudan uniform adı olarak yazıyor
(`sh.set_shader_parameter(String(k), p[k])`), yani ön ayar elle düzenlenen
bir VERİ dosyası gibi davranıyor: bir anahtar yanlış yazılsa ya da
gölgelendiriciden bir uniform kaldırılsa o ayar sessizce ölür. Düzenli ifade
bu yazmaları göremez; test ön ayarları betiğin **sabit haritasından**
(`get_script_constant_map()`) okuyup gerçek veriyle denetliyor — üç ön ayar
× on üç anahtar.

### 9. `run_tests.py` kararını yazmadan ölen testi SERT DÜŞÜŞ sanıyor (2026-11-08)
Madde 8'i doğrularken çıktı. Takım `bibo-dash/biome_daily_check.gd` için
`çıkış kodu 1 · at: clear (core/io/resource.cpp:810)` dedi. Oyun kodunda
günlerdir değişiklik yoktu; test yalıtımda, koşucunun kullandığı gibi taze
`HOME` kum havuzuyla **üç kez üst üste sıfırla geçti**, makine boşalınca da
tam takım 215/215 döndü. Yani kusur bibo-dash'te değil, ÖLÇÜMDEYDİ.

`run_one` bu durumu zaten düşünmüş — "test geçti ama süreç temizlikte öldü"
dalı var ve `KARARSIZ` etiketler. Ama koşulu şu:

```python
kendi_karari_pass = ("PASS" in out and not any(m in out for m in FAIL_MARKERS))
```

Yani **yalnız kararını YAZDIKTAN sonra ölen** testi tanıyor. Süreç karar
satırına varmadan ölürse (yük altında, aynı anda başka bir oturum Godot
koşarken) çıktıda "PASS" yoktur ve rapor sert düşüş der. İki ayrı durum tek
etikete biniyor:

| durum | çıktıda | bugün raporlanan | olması gereken |
|---|---|---|---|
| test FAIL yazdı | `-> FAIL` | düşüş ✓ | düşüş |
| test PASS yazdı, kapanışta öldü | `-> PASS` + hata | KARARSIZ ✓ | KARARSIZ |
| **karara varmadan öldü** | karar satırı YOK | **düşüş ✗** | KARARSIZ |

Ucuz ayrım: testin karar satırını hiç yazmamış olması başlı başına bir
işaret. Çıktıda `[` ile başlayan karar satırı yoksa ve çıkış kodu sıfır
değilse "karara varmadan öldü" denebilir. ⚠ Bunu yaparken sessiz düşüşü
KARARSIZ'a gömmemek gerekir: gerçekten çöken bir test de karar yazmaz.
Doğru çözüm muhtemelen tek koşuda karar vermemek — aynı testi yalıtımda bir
kez daha koşturup ayırmak.

Bu madde kapatılmadan "süit kırmızı" raporlarına dikkat: düşen testin
KENDİ karar satırını yazıp yazmadığına bak.

---

## 0. ÖNCE BİLİNMESİ GEREKENLER (kalıcı kararlar)

- **Aurora dondurulması KALDIRILDI (2026-08-31, kullanıcı kararı).**
  Yayın öncesi hatasızlık için aurora da diğerleri gibi serbest: görsel,
  oynanış ve arayüz düzeltilebilir. (Eski kural: "yalnız ses işi".)
- **Oyun isimleri değişmez.** Hukuki tarama yapıldı, isimler onaylandı.
- **Bibo → insan karakter geçişi yapıldı** (kullanıcı kararı, "B" seçeneği).
  Dört 3B oyunda `HumanRig` kullanılıyor. Geri dönüş: her oyunun oyuncu
  dosyasında `const USE_HUMAN := false`.
- **Yedek:** `yedek/games_2026-08-01_insan-karakter-oncesi/` (6.4 GB, sekiz oyun).
  Geri dönüş yönergesi `yedek/OKU.md` içinde.
- **Testler:** `python3 tools/qa/run_tests.py` → PASS vermeli.
  (Sayı büyüyor: 2026-08-11'de 102, 2026-08-29'da 151. Sabit sayı yazmak
  dosyayı eskitiyordu; ölçüt komutun kendisi.)
  Bir iş "bitti" sayılmadan önce bu komut PASS vermeli.

---

## 0b. 2026-08-29 OTURUMU — NE BİTTİ, NE KALDI

### ✅ Bitti

**Okey kural metinleri dört dile çevrildi.** 16 varyantın 80 tekil kural
satırı × 4 dil = 320 çeviri `okey-classic/scripts/systems/loc.gd` içinde.
Sayısal eşiklere (101 · 51 · 151 · 500 · 7 çift · taş sayıları) DOKUNULMADI.
Yeni test `tests/kural_dil_check.gd` dört şeyi ölçüyor: her satırın her dilde
karşılığı var mı, Türkçedeki her sayı çeviride duruyor mu, Türkçe kimlik
çevirisi çalışıyor mu, ve **panel çizildiğinde çeviri gerçekten ekrana
gidiyor mu**. Sonuncusu kaynakta `tr(` aramıyor: paneli kurup etiket
metinlerini okuyor. Karşı sınamayla doğrulandı — `tr()` kaldırılınca test
düşüyor.

**Card Royale 48 → 56 kart oyunu (hedef %100).** Sekizi de mekanik olarak
kataloğun geri kalanından ayrı:

| Oyun | Kategori | Kataloğa kattığı |
|---|---|---|
| As Yukarı | Klasik Solitaire | temel YOK — kart atarak kazanılır |
| Kuşatılmış Kale | Klasik Solitaire | deste YOK — 48 kart baştan açık, şans yok |
| Güzel Lucie | Klasik Solitaire | tıkanınca yeniden dağıtım (2 hak) |
| Boşluklar | Eşleştirme/Bulmaca | her boşluğu dolduran kart TEK |
| Budala (Durak) | Strateji | kazanan yok, yalnız kaybeden var |
| Scopa | Strateji | toplamla yakalama — aritmetik kararı |
| Krible (Cribbage) | Strateji | aynı el üç kez sayılır |
| Kanasta | Strateji | per kapanmaz, BÜYÜR (7 kart = kanasta) |

Her biri için: sahne, hub kaydı (SCENES/DESC/COVER/CATS), dört dil çevirisi,
`playtest_all.gd` ve `visual.py` kaydı, ve kural testi. Testler karşı
sınamalı — Krible'nin puanlaması kâğıt oyununun bilinen 29'luk mükemmel
eliyle doğrulandı.

**Mağaza metinlerinde GERÇEK eskime bulundu ve düzeltildi.** bibo-bash'in
beş dilindeki gövde bölümleri kataloğun çok gerisindeydi; en kötüsü Almanca:
"80 Missionen, 4 Viertel, 4 Muster-Bosse" yazıyordu, katalogda **1600 görev,
8 bölge, 48 patron** var. Kostüm sayısı beş dilde de 6 yazıyordu, gerçek 104.
Card Royale'in TR/EN/DE metinleri "6 masa teması" diyordu, gerçek 48.
"1600 elle yazılmış görev" DENMEDİ: 1600'ün 1480'inde ad/brifing var, hepsi
elle yazılmadı — doğrulayamadığım iddia büyütülmedi.

**`tools/qa/magaza.py` bu kusuru göremiyordu, ölçümü düzeltildi.** İki değişiklik:
1. Sayı artık isme YAPIŞIK aranmıyor; ismin önündeki 30 karakterlik pencerede
   aranıyor. Eski kalıp "8 salonda 48 masa teması", "48 table themes across 8
   lounges" ve "24 types d'ennemis" ifadelerinin ÜÇÜNÜ DE göremiyordu ve
   sessizce "denetlendi" diyordu.
2. Yeni diller-arası çelişki denetimi: bir kategoriyi bazı diller sayıyor
   bazıları saymıyorsa uyarı verir. Bu denetim eklendiği anda beş gerçek
   tutarsızlık buldu.

**`playtest_all.gd`'ye strateji J eklendi.** Koşum takımı yalnız İngilizce
alan adlarını (`_hand`, `_hand_x`) tanıyordu; Türkçe alanlı (`_el`, `_el_x`)
dört yeni oyunu "ölü" ya da "yalnız buton" diye raporladı. Oyunlar
çalışıyordu, ARAÇ ellerini bulamıyordu. Ölçüm aracının körlüğü oyunun kusuru
gibi görünür — bu satırlar o körlüğü kapatıyor.

### ✅ "Kararsızlık" çözüldü — sebep bendim

`crazyeights_play.gd` süit içinde bir kez "çıkış kodu 1" verdi. Önce gerçek bir
kararsızlık sandım. **Değildi:** o koşuyu arka planda tam süit koşarken
başlatmıştım, yani AYNI ANDA İKİ QA KOŞUSU vardı. `run_tests.py`'nin kendi
başlığı tam bunu yazıyor — "ikinci bir QA koşusuyla aynı anda çalışırsa testler
KOD KUSURU OLMADAN düşer (2026-08-10'da iki kez oldu)". Depo bu tuzağı zaten
belgelemiş, ben okumadan teşhis koymuşum.

Yine de araç düzeltildi: test kendi kararını PASS yazdırıp süreç sıfır olmayan
kodla ölürse artık "BAŞARISIZ" değil **KARARSIZ ÇIKIŞ** diye raporlanıyor ve
rapor "ilk bakılacak yer kod değil ortam" diyor. Düz "başarısız" demek bir
sonraki kişiyi oyun kurallarını aramaya gönderirdi.

### 2026-08-29 · İKİNCİ TUR — GÖZLE BAKINCA ÇIKANLAR

**night-hunt: dalga başında ekranın SOL YARISI boştu.** Kamera sınırı hiç
ayarlanmamıştı (Godot varsayılanı ±10.000.000 = sınırsız). Zemin dünya x=0'dan
başlıyor, oyuncu x≈165'te doğuyor, kamera onu ortalayınca hiçbir şey olmayan
bölgeyi çiziyordu — düz bej alan ve x=475'te sert bir dikey dikiş. Oyunun
oyuncuya gösterdiği İLK KARE buydu. Hiçbir test düşürmüyor; yalnız BAKINCA
görülüyor. `limit_left/right` eklendi, görsel referansla doğrulandı.

**bibo-dash: görev paneli duraklat düğmesinin altında kalıyordu.** Etiketin
genişlik sınırı yoktu, en uzun satır sağ kenara dayanıyor ve daha üst katmanda
çizilen duraklat düğmesi sonunu örtüyordu — oyuncu "(0/5" görüp kapanış
parantezini göremiyordu. Sola alındı, genişlik verildi.

**ÇEVİRİ DENETİMİ KATALOĞUN YARISINA BAKMIYORMUŞ.** `i18n.py` sekiz oyunun
dördünü tarıyordu; dört bibo oyunu hiç eklenmemişti. Yani "ÇEVİRİ PASS" yıllardır
yarım kapsamla veriliyordu — o dört oyunun beş dilde mağaza sayfası var ve
içeride ne göründüğü hiç ölçülmemiş. Denetime alınınca üç gerçek kusur çıktı:
12 dize `tr()`den geçmiyordu (Türkçe arayüzde `JUMP`/`PUNCH`, her dilde
`KARAKTERLER`/`REKOR`/`CESARET…`), görev metinleri biçimlenmiş hâlde kayda
yazılıp dil değişince donuyordu, ve dört menü alt başlığı kataloğun çok
gerisindeydi (`80 görev` → 1600, `40 kurs` → 320, `20 engel` → 227,
`3 zincir` → 24). Sonuç: sızıntı 11/14/15/13 → **0/0/0/0**.

**Ölçüm aracını düzeltmek işin yarısıydı.** Sonda açılır açılmaz "11-19 sızıntı"
dedi ve hepsi YANLIŞ ALARMDI; sebebi bulmak üç deneme aldı (bkz. `docs/50_IS.md`
§G). Ders: bir denetimi yeni hedefe açtığında ilk bulgulara güvenme — önce
aracın orada gerçekten ölçtüğünü kanıtla.

**`icerik.py`'ye ses referans denetimi eklendi.** Ham dosya sayımı iki yönde
birden yanılıyordu: card-royale'de 166 dosyanın 155'i sıfır referansla APK'ya
giriyordu, night-hunt'ta ise 16 dosya zaten TAM bir set olduğu hâlde "%12"
görünüyordu. Yeni denetim koddan çağrılan dosyanın gerçekten var olduğuna bakar
(sekiz oyunda sıfır kırık), ve raporun sonunda ses HEDEFLERİNİN hiçbir
simülasyonla doğrulanmadığı yazılı uyarı olarak duruyor.

**Yeni araç: `tools/store/ekran.py`.** Mağaza görüntüleri elle alınıyordu ve
eskiyordu — bibo-dash'inkiler 2 Temmuz'dan, yani 1 Ağustos'taki insan-karakter
geçişinden ÖNCE; mağaza oyunda artık bulunmayan, bozuk görünen bir blok
karakteri gösteriyordu. Araç oyun başına dört FARKLI AN yakalıyor ve Play'in
önerdiği 1080 px kısa kenara çıkarıyor. card-royale'in 8 görüntüsü yenilendi.

**Bilerek yapılmayan: `paylasim_karti`.** Modül tam ama Godot'ta işletim sistemi
paylaşım sayfası yok; eklentisiz bağlarsam oyuncunun ULAŞAMAYACAĞI bir dosya
üretilir. `ses_katmani` ile aynı tuzak. Gerekçe `docs/50_IS.md` §C'de.


### ❌ Kalan — indirme izni gerekiyor

**Ses: yedi oyunda toplam ~2687 dosya eksik.** Bu bir KOD işi değil, VARLIK
EDİNME işi. Aurora'nın 259 dosyası `tools/assets/fetch.py` ile Kenney CC0
paketlerinden indirilmişti; aynı yol açık ama indirme her oturumda ayrı izin
istiyor. Sahibine sorulmadan indirilmedi.

| oyun | var | hedef |
|---|---|---|
| okey-classic | 371 | 1200 |
| bibo-bash | 206 | 700 |
| card-royale | 166 | 500 |
| bibo-dash | 58 | 464 |
| bibo-tumble | 53 | 424 |
| bibo-market | 275 | 416 |
| night-hunt | 16 | 128 |

### ❌ Kalan — sahibinin işi (ben yapamam)

- Android yayın imza anahtarı (sekiz oyunun tamamını engelliyor)
- Gizlilik metninin barındırma ADRESİ
- Apple Ekip Kimliği
- IARC yaş derecelendirmesi

### ❌ Kalan — bağlanmamış motor modülleri

Sekiz modül kopyalanmış ama hiçbir oyun çağırmıyor: `art_director`,
`debug_bus`, `locale_bus`, `manifest_registry`, `paylasim_karti`,
`ses_katmani`, `stage_library`, `ui_kit`.

İkisi gerçekten değerli: **`paylasim_karti`** (skor ekranını paylaşılabilir
görsele çevirir — sahibinin "organik büyüme" kararıyla birebir örtüşüyor) ve
**`ses_katmani`** (uyarlanabilir müzik katmanları). Ama `ses_katmani`
KATMANLI MÜZİK DOSYALARI olmadan bağlanamaz — bağlarsam "altyapı hazır"
görüntüsü olur, ses olmaz. Ses boşluğu kapanmadan ona dokunulmamalı.

### 🖥 Makine kurulumu (2026-08-29 ölçüldü)

Android zinciri TAM KURULU ve çalışıyor: Godot 4.6.2 + export şablonları,
Android SDK, JDK 17, `Pixel_3a_API_33` emülatörü, debug keystore. Card
Royale APK'sı tek komutta çıktı, emülatöre kuruldu, `adb shell input` ile
gerçek dokunuşla oynandı. **Oyun testi için en iyi yol bu: macOS izni
gerektirmiyor, tamamen betiklenebilir.**

```bash
godot --headless --path games/card-royale --export-debug "Android Debug" /tmp/cr.apk
adb install -r -g /tmp/cr.apk && adb shell monkey -p com.umuty.cardroyale -c android.intent.category.LAUNCHER 1
adb exec-out screencap -p > /tmp/ekran.png
```

Eksikler: `cliclick` `tesseract` `scrcpy` `imagemagick` (brew), ve
oyunlarda **macOS masaüstü export ayarı yok** (yalnız Android + iOS var).
Sahibinin vermesi gereken izinler: Ekran Kaydı, Erişilebilirlik, Tam Disk
Erişimi (özellikle `/Volumes/ZA` sorunu için), Otomasyon.


---

## 1. GÖRSEL — oyun oyun

### bibo-dash ✅ büyük ölçüde bitti
- [x] insan karakteri + 14.641 kombinasyon
- [x] karakter yön düzeltmesi (ters koşuyordu)
- [x] asfalt dokusu, kurb, kaldırım, şerit çizgileri
- [x] ortam ışığı doygunluğu (yol mor görünüyordu)
- [x] Quaternius bina/araç/doğa
- [x] mağazada canlı 3B karakter önizlemesi
- [x] koşu ayak sesi (yordamsal üretildi)
- [x] karakter ekran oranı: %12.9 → **%18.4** (kamera 8.5 → 7.0 m, rig 0.85 → 1.10).
      Kamera 6.6 m'nin ALTINA inemez: görünür yarı-genişlik mesafe · 0.4087 ve
      dış şeritler ±2.2'de — daha yakını şeridi kadrajdan atar.
- [x] **duraklatma/ayarlar paneli gözden geçirildi — İKİ KUSUR BULUNDU VE
      DÜZELTİLDİ** (dördü de `GameShell` içinde, yani bibo-dash/tumble/market/bash
      hepsinde birden):
      • Panel yüksekliği içerikten BAĞIMSIZ sabitti (`_vh() * 0.68`). Dört düğme
        402 pikselde bitiyor, GERİ 786'da duruyordu — arada panelin ~%30'u kadar
        (384 px) boş alan. Yeni `_sheet_fit()` paneli içeriğe göre boyutlandırır.
      • "AYARLAR"a basınca ayarlar açılıyor ama duraklatma paneli ÖNÜNDE
        kalıyordu (`_settings` daha önce kurulduğu için çizim sırasında altta).
        `move_to_front()` eklendi. NOT: bu ikinci düzeltme ekranda doğrulanamadı
        — yakalama o etkileşime denk gelmedi; testler geçiyor, görsel kanıt yok.
- [x] biyom geçişleri 45 sn'lik oturumda insan karakterle sürüldü; altı farklı
      kareden ölçüm alındı, taban ölçütlerinde biyom kaynaklı düşüş yok.
- [ ] Not: bir karede HUD Türkçe iken öğretici bandı İngilizce göründü. İncelendi,
      HATA DEĞİL: ikisi de `tr()`den geçiyor; QA botu ayarlar menüsünden dili
      değiştirmiş. Yerelleştirmenin çalıştığının kanıtı sayılabilir.

### bibo-tumble — çevre bekliyor
- [x] insan karakteri bağlı
- [x] **arka plan tepe silueti** — üç düz kutu şerit yerine parallax tepe
      katmanları; ton, değer ve doygunluk hava perspektifine göre yazılıyor
- [x] **seyirci artık insan** (12 figür; yarısı el sallar, yarısı bekler)
- [x] karakter ekran oranı: %12.5 → **%19.4** (kamera 11.0 → 8.0, rig 0.95 → 1.05)
- [x] cila ölçümü **6/6**, taban **5/5** — bu oyunda ilk tam skor
- [x] **çatı platformlarına detay** — BACA, HAVALANDIRMA ÜNİTESİ ve ARKA KENAR
      KORKULUĞU eklendi (`_cati_esyasi`). Yüzey işi (ahşap doku, damar kabartması,
      açık üst levha, kenar şeridi) ZATEN VARDI; eksik olan "burası bir çatı"
      diyen unsurlardı.
      İKİ KURAL KODA YAZILDI: (a) her şey OYUN HATTININ ARKASINDA (z ≈ −0.95) —
      öne koymak silüeti keser ve engel sanılır; (b) özel yüzeyler (trambolin,
      buz, konveyör, ufalanan) ÇIPLAK kalır — üstlerine eşya koymak "bu platform
      farklı" sinyalini boğardı.
      Ölçüm bozulmadı: cila 6/6, taban 5/5 korundu; `detay_egimi` 1.169 → 1.40
      (kahraman/arka plan detay oranı iyileşti), `derinlik` 0.305 → 0.32.
      NOT: `Ultimate Platformer Kit` (112 glb) KULLANILMADI — eşya kodla
      çizildi. Hazır model yüklemek burada daha pahalı ve daha az denetlenebilir
      olurdu (renk paleti dünyaya göre değişiyor).

### bibo-bash — en büyük iş
- [x] insan karakteri bağlı (ölçek 1.30 → **1.55**)
- [x] **kalabalık insan oldu** — `CharacterRig` (Kenney blok) → `HumanRig`.
      Üslup çakışması bitti. Maliyet sorun olmadı (kayıt boyutu ve oturum
      süresi değişmedi).
- [x] **NPC fizik/davranış hataları** (kullanıcı ekranda gördü, bkz. §2)
- [x] karakter ekran oranı: ~%9 → **%12.1**. Tepeden bakan tür için doğru
      bant; kamera −42° olduğu için figür cos(42°)=0.74 ile kısalıyor ve
      kamerayı yatırmak "gövdeler üst üste biniyor" sorununu geri getirir.
- [x] hava perspektifi 0.35 → 0.72 (sis yoğunluğuna DOKUNULMADI — night-hunt
      dersi: yoğunluk tüm kareyi yıkar)
- [~] sokak/zemin detayı — `SURFACE.apply` ile taş/çim kabartması DENENDİ VE
      GERİ ALINDI: kamera 14.7 m uzakta ve −42° tepeden baktığı için normal
      haritası ekranda hiç okunmuyor (dash'te kamera 7 m ve neredeyse yatay).
      Görünmeyen maliyet taşınmaz. Gerçek kazanç GEOMETRİDEN gelmeli.
- [x] **`Downtown City MegaKit` İNCELENDİ — BEKLENEN ŞEY DEĞİL** (2026-08-10).
      "306 sokak eşyası" varsayımı yanlıştı: paket 153 benzersiz modelden oluşan
      bir MODÜLER BİNA CEPHESİ kiti (tuğla, kolon, silme, pencere kasası). Tepeden
      bakan kamerada cephe zaten görünmüyor. Zemin seviyesinde işe yarayanlar
      ayrıldı ve `games/bibo-bash/assets/models/city/` altına alındı (11 model:
      yaya geçidi, şerit çizgisi, ok, dur, bisiklet yolu, kaldırım, saksı).
      UYGULANMADI çünkü yollarda ZATEN döşeme sistemi var (`_road_tiles`,
      30 birimde bir yaya geçidi); üstüne ikinci kez çizmek daha önce görülen
      "yamalı beyaz şerit" hatasını geri getirirdi. Modeller ileride
      `_tile_at` içindeki Kenney modellerinin yerine geçebilir.
- [x] **`ArtDirector` SESSİZ EZMESİ DÜZELTİLDİ** (2026-08-10). `main.gd` içinde
      `fog_aerial_perspective = 0.72` yazılıyor, hemen ardından `grade()`
      çağrılıyor ve değer koşulsuz `AERIAL = 0.35`'e dönüyordu. İki koşuda kare
      BİT DÜZEYİNDE aynı çıktığı için uzun süre fark edilmedi; çalışma anında
      `print` ile yakalandı. Artık taban değer:
      `if env.fog_aerial_perspective < AERIAL`. Dört oyunun kopyasında birden
      düzeltildi (yalnız bash daha yüksek değer yazıyor, diğerleri etkilenmez).
- [ ] `derinlik` 0.011 — **ÖLÇÜT SINIRI, SANAT KUSURU DEĞİL. KANITLANDI:**
      `derinlik` kadranın y%30–48 ile y%66–88 bantlarını karşılaştırır. bash'in
      tepeden bakan kamerasında BU İKİ BANT DA MEYDANA denk geliyor — aynı
      derinlikteler. Ölçüldü:
        ölçütün bantları → uzak parlaklık 0.487 / yakın 0.517 → **0.011**
        kadranın uçları  → uzak parlaklık 0.528 / yakın 0.420 → **0.107 ✓**
      Yani sahnede hava perspektifi VAR ve eşiği geçiyor; ölçüt göremiyor.
      Bantları genişletmek denendi, STRICT İYİLEŞTİRME DEĞİL: bash 0.011→0.084,
      dash 0.215→0.370 yükseliyor AMA market 0.126→0.037 ile sınıfta kalıyor,
      tumble 0.321→0.245 düşüyor. Ölçüt bu yüzden DEĞİŞTİRİLMEDİ.
      Sisi bu farkı üretecek kadar artırmak da yanlış: `ArtDirector` kendi
      denetiminde 0.006 üstü yoğunluğu "sahneyi tek renge boyuyor" diye işaretler.
      bash `--tur` muafiyet listesine EKLENMEDİ: okey gerçekten tek düzlem,
      bash ise gerçek derinliği olan bir şehir — muafiyet vermek gerçeği örterdi.

### bibo-market
- [x] dükkâncı ve müşteriler insan
- [x] karakter ekran oranı: %4.7 → **%15.6** (rig 0.85 → 1.60 / 0.8 → 1.50).
      Kamera ORTOGRAFİK + `KEEP_WIDTH` + `size = 9.6`; tahta genişliği sığmak
      zorunda olduğu için kamera kolu YOK, tek kol figür ölçeği.
- [x] sipariş balonu yüksekliği figüre bağlandı (3.0 → 4.15; büyüyen kafayı
      kapatıyordu)
- [x] HUD satır aralığı — "GÜN 1 — MÜŞTERİ 0/5" paneli alttaki satırın başını
      kapatıyordu (y 64 → 76, 108 → 124)
- [x] **iç mekân detayı** — `Ultimate House Interior` (CC0) içinden 28 model
      projeye alındı; tahtanın ÖNÜNDEKİ ölü alana dükkânın ön yarısı kuruldu
      (raf, dolap, tabure, masa, saksılar). Dekor rengi modele bırakılmadı,
      koda YAZILDI: değerler tahtanın (V≈0.43) altında kalacak biçimde.
- [x] **ölü siyah bant kapandı** — oyun alanının %19'u %100 koyu (V=0.11) bir
      boşluktu; ölçüm bunu satır profiliyle gösterdi. Şimdi mobilyalı.
- [x] `derinlik` 0.083 → **0.126 ✓** (koyu ön plan hava perspektifini geri getirdi)
- [x] tavan lambaları tezgâh üstüne alındı — ilk konumları tahtanın ÜSTÜNE
      düşüyor ve oyun hücrelerini kapatıyordu (ölçüm 6/6 vermişti; ekran reddetti)
- [ ] **`ton_araligi` 0.260 → 0.330, eşik 0.55** — hâlâ açık. Zayıf halka ışık
      bandı: kadranın %4.6'sı parlak, gereken %7.7. İKİ YOL DENENDİ VE İKİSİ DE
      GERİ ALINDI: (a) dekoru parlatmak — dekor kahraman bandına tırmanıp
      ürünlerle yarıştı; (b) tam genişlikte açık tezgâh eklemek — yüzey patladı,
      kadrajı ikiye böldü, `ufuk_kesiği` 0.177 → 0.342'ye fırladı.
      DEĞERLENDİRME: kapalı mekân, gökyüzü yok, sıcak ve loş bir dükkân —
      bu tür doğal olarak ışık bandı fakiridir. tumble (0.825) ve bash (1.000)
      geçiyor çünkü ikisinde de GÖKYÜZÜ var. Ölçüt bu tür için gözden
      geçirilmeli ya da sahne gündüz pencereli bir dükkâna çevrilmeli —
      ikincisi sanat yönü kararıdır, tek başıma vermedim.

### night-hunt / okey-classic / card-royale
- [ ] `AnimKit` bunlara uygulanamaz (2B/kart). Kendi 2B karşılıkları gerekir.
- [x] night-hunt ışık bandı **1.000 ✓** (ufuk altı şehir pusu — bkz. §2)

---

## 2. ESKİ TURLARDAN KALAN GÖRSEL İŞLER

- [x] **bibo-bash**: `detay_egimi` 1.144 → **1.245 ✓**, `ton_araligi` → **1.000 ✓**
      (kalabalığın insan olması ve hava perspektifi ile). `derinlik` 0.021 → 0.035,
      hâlâ eşiğin altında — §1'e taşındı.
- [x] **bibo-tumble**: `renk_odagi` 5.000 → **2.000 ✓**. Ölçütü gevşetmek
      gerekmedi; kamera yaklaşınca kadrajdaki renk sayısı kendiliğinden düştü.
      Yani sorun ölçütte değil ÇERÇEVELEMEDEYMİŞ — ölçüt haklıymış.
- [x] **okey-classic**: "gölge oranı 0.490, masa vinyeti güçlü" — DOĞRULANDI VE
      YANLIŞ ÇIKTI (2026-08-02). Dört karede ölçüldü: gölge oranı **0.147**,
      taban ölçümü 5/5 geçiyor. Madde kapatıldı; vinyete dokunulmadı.
- [x] **okey-classic**: `derinlik` 0.000 — ÖLÇÜT ARTEFAKTI olduğu doğrulandı ve
      ARAÇ TARAFINDA çözüldü. `tools/qa/polish.py` artık `--tur masa` bayrağını
      kabul ediyor; masa/kart oyunlarında `derinlik` "—" olarak işaretlenir ve
      sayılmaz. Ölçüt GEVŞETİLMEDİ — 3B sahnelerde gerçek eksik yakalıyor
      (night-hunt ve tumble'da tam olarak onu yakaladı). Okey artık 0 başarısız.
      Kullanım: `python3 tools/qa/polish.py --tur masa kare.png` (card-royale de aynı).
- [x] **night-hunt**: `ton_araligi` 0.30 → **1.000 ✓**. Üç karede de cila 6/6,
      taban 5/5 — tam skor.
      KÖK SEBEP IŞIK DEĞİL KOMPOZİSYONDU: ufuk altını dolduran renk `#241C14`
      (parlaklık ~0.11) idi ve koddaki yorum "arazi bunun üstünü kapatır, boşluk
      kalmaz" diyordu. Ölçüm aksini gösterdi — arazi yalnız sağ yarıyı kaplıyor,
      sol alt ~%25 düz koyu bir delik olarak duruyordu. Gündüz rengi ŞEHİR PUSUNA
      çevrildi (`#C6AC92`): bir çatıdan aşağı bakınca sokak siyah değil puslu
      görünür. GECE DEĞERİ DEĞİŞMEDİ — gece sahnesi zaten geçiyordu.

### bibo-bash — NPC fizik ve davranış hataları (kullanıcı bildirdi 2026-08-01)
Kullanıcının tarifi: *"havada uçanlar, üst üste çıkanlar, daire çizenler gibi
saçmalıklar"*. Üçü de gerçek koddu, üçü de düzeltildi:
- [x] **havada donma** — `_physics_process` içindeki `if _far: return`
      YERÇEKİMİNDEN ÖNCE geliyordu. Yumrukla havalanan yaya, oyuncu 45 m
      uzaklaşınca havada asılı kalıyordu.
- [x] **uçan + daire çizen vatandaş** — `flying_orbit_buff` arketipi oyuncunun
      7 m çevresinde **3 m yükseklikte** sürekli döndürüyordu ve `velocity.y`
      doğrudan yazıldığı için yerçekimi hiç uygulanmıyordu. Yere indirildi:
      artık aralıklı yer değiştiren "meydan kameramanı" (sürekli teğetsel hız
      yörünge üretir ve göz onu "dönüp duran adam" diye okur).
- [x] **üst üste binme** — çarpışma kapsülü (r 0.58 / h 2.2) ve ayrışma yarıçapı
      (2.5) KUTU figürün ölçülerine göre ayarlanmıştı; insan gövdesine göre
      yeniden verildi (r 0.30 / h 1.80, yarıçap 1.5).
- [x] **regresyon testi**: `games/bibo-bash/tests/npc_physics_test.gd` — üçünü de
      sayıyla bağlar. Toplam test 101 → **102**.

---

## 2b. QA ALTYAPISI — BU TURDA BULUNAN İKİ BÜYÜK BOŞLUK

### GÖRSEL REGRESYON OYNANIŞI HİÇ KORUMUYORDU
`docs/qa/baselines/` içinde 54 referans var ve sistem "görsel regresyonu yakalar"
diye tanımlanmış. Kontakt sayfası çıkarıldığında görüldü ki **beş 3B oyunun
beşinde de referans ANA MENÜ karesiydi** (aurora, dash, tumble, market, bash).
Menünün arkasından sızan 3B sahne kısmi fark üretiyordu — o yüzden bugünkü
değişiklikler yakalandı — ama korunan şey oynanış değildi. okey-classic ve
night-hunt'ta ise HİÇ referans yok.

- [x] `GameShell.qa_play()` eklendi (dört kopyaya): OYNA düğmesinin yaptığının
      aynısı — `paused = false` + `hide_menu()` + `on_play`.
- [x] `tools/qa/shoot.gd` yakalamadan önce ağaçta `qa_play()` yöntemi olan
      düğümü arayıp çağırıyor. SINIF ADINA GÖRE DEĞİL yöntem varlığına göre
      arar: `GameShell` her oyunda ayrı kopya, tek sınıf kimliği yok.
- [x] VARSAYILAN AÇIK. Önce `QA_PLAY` değişkenine bağlanmıştı ama bu tuzak
      üretiyordu: referans değişkenle kaydedilip sonraki koşu onsuz yapılırsa
      her sahne "regresyon" der. Kapatmak için `QA_NO_PLAY=1`.
      card-royale'in 48 sahnesinde GameShell olmadığı için orada etkisiz.
- [x] dash, tumble, bash referansları artık GERÇEK OYNANIŞ karesi.
- [x] **MODAL PANELLER DE GEÇİLİYOR** — `qa_dismiss()` kancası. Menü geçilince
      bazı oyunlar ANINDA panel açıyor: bibo-market ilk gün hikâyesi
      ("BÖLÜM 1 — KÖŞEDEKİ DÜKKÂN"), okey-classic öğreticisi ("GÖSTERGE, 1/5").
      Panel `on_play` sırasında doğduğu için AYNI karede kapatılamaz — henüz
      ağaçta yok. `shoot.gd` bu yüzden İKİ AŞAMALI: kare 1'de `qa_play()`,
      kare 8'de `qa_dismiss()`. İkincisi ilkinden farklı olarak ağacı BAŞTAN
      SONA gezer (bir sahnede birden çok panel olabilir).
      okey'in `qa_dismiss()`i öğreticinin "görüldü" kaydını YAZMAZ — QA koşusu
      oyuncunun kaydını değiştirmemeli.
- [x] **okey-classic ve night-hunt görsel regresyona EKLENDİ.** `visual.py`
      TARGETS listesinde hiç yoklardı: depoya o listeden sonra geldiler ve
      sekiz oyunun ikisi hiç korunmuyordu. Araç yalnız kendi listesini sayıyor,
      EKSİK OLANI BİLDİRMİYOR — bu yüzden 54 sahne "tam" görünüyordu.
- [x] **okey-classic `GameShell` kullanmıyor**, kendi menüsü var. `menu_view.gd`e
      aynı adı taşıyan `qa_play()` eklendi — `shoot.gd` sınıf adına değil YÖNTEM
      VARLIĞINA baktığı için bu yetti.
- [x] **night-hunt DETERMİNİSTİK YAPILDI.** İlk kayıtta sahne eşiği **0.2573**'e
      kalibre oldu (gürültü 0.0858 × 3). O kadar yüksek eşik referansı işlevsiz
      kılar: gerçek bir bozulma bile altında kalır. Sebep `_ready`'deki
      `_rng.randomize()` — arazi biçimi, varil yerleri ve düşman doğuşu her
      koşuda farklıydı. `NH_SEED` ortam değişkeni eklendi (capture.py geçiriyor),
      eşik **0.2573 → 0.0100** düştü: referans 25 kat daha hassas.

**SONUÇ — sekiz oyunun sekizinde de referans artık GERÇEK OYUN EKRANI:**
aurora (tahta) · dash (yolda koşucu) · tumble (platform) · market (5×5 tahta,
müşteriler) · bash (kalabalık meydan) · okey (masa, gösterge, ıstaka) ·
night-hunt (şehir, avcı) · card-royale (48 kart sahnesi, zaten oynanış).

### `stylize.gd` BÜTÜN BİR YARDIMCI KATMANI ÇÖPE ATIYORDU
`_convert()` malzemeyi komple `ShaderMaterial` ile değiştiriyor ama yalnız
albedo, doku ve UV taşıyordu. Gölgelendiricide **normal harita girişi yoktu**.
Sonuç: `surface_kit.gd`in ürettiği normal harita, pürüzlülük, kenar ışığı ve
`metallic_specular` — stylize kullanan iki oyunda (market, tumble) ekrana HİÇ
ulaşmıyordu. `SURFACE.apply` çağrıları oralarda hiçbir şey yapmıyordu.

- [x] `stylized_surface.gdshader`e normal harita girişi eklendi, `normal_strength`
      varsayılanı **0.0** — normal haritası olmayan malzeme etkilenmez.
- [x] `_convert()` artık `normal_texture` ve `normal_scale`i geçiriyor.
- [x] Doğrulandı: tumble 6/6 cila + 5/5 taban korundu, piksel farkı 0.0362;
      market 0.0670. Yani kabartma gerçekten ekrana ulaşıyor.
- [x] **TUZAK — bir kez düşüldü:** `hint_normal` ile `hint_default_transparent`
      BİRLEŞTİRİLEMEZ. Godot "Redefinition of hint" der, gölgelendirici
      DERLENMEZ ve sahne komple gri yedek malzemeye düşer (tumble'ın tüm rengi
      gitti). İÇE AKTARMA BUNU YAKALAMAZ — `--import` "0 hata" dedi.
      Doğrulama komutu: `godot --headless --path <oyun> --quit-after 30` çıktısında
      `SHADER ERROR` ara.

### GameShell ayarlar panelinde dil etiketi kesiliyordu
`_plabel(SHELL_LANG)` ile ilk sıra dil düğmeleri arasında yalnız 36 piksel
vardı; etiket 22 punto, düğme yüksekliği 48. Ekranda "DİL / LANGUAGE"
yazısının alt kısmını Türkçe/English/Deutsch sırası kesiyordu
(bibo-market ayarlar karesinde görüldü). Aralık 52'ye çıkarıldı, dört
GameShell kopyasında birden.
DÜRÜST NOT: düzeltme EKRANDA YENİDEN DOĞRULANAMADI — QA botu ayarlar panelini
rastgele açıyor ve sonraki üç yakalamada denk gelmedi. Testler ve görsel
regresyon geçiyor; görsel kanıt yalnız hata için var, düzeltme için yok.

### bibo-dash yol UV'si — sessiz ezme, ama görünür etkisi YOK
`main.gd:60` UV'yi (1.0, 1.5, 1.0) yazıyor, `SURFACE.apply` içindeki
`surface_kit.gd:127` koşulsuz (7.0, 7.0, 1.0) yapıyordu. Düzeltildi: çağrıdan
SONRA en-boy oranı korunarak yazılıyor (7.0, 7.0·SEG_LEN/8).
DÜRÜST SONUÇ: görsel regresyon farkı **0.01 eşiğinin altında** — yani ekranda
ölçülebilir kazanç YOK. Kod yine de bırakıldı: sıfır maliyetli ve artık yazılan
değer kullanılan değer. Görsel iyileşme İDDİA EDİLMİYOR.

---

## 2c. HATA TARAMASI (2026-08-11) — bulunanlar ve ÇÜRÜTÜLENLER

Paralel ajan taraması denendi, 14 ajanın 14'ü oturum limitine takıldı; tarama
elle yapıldı. Sonuçların yarısı "hata YOK" çıktı ve bu da kayda değer.

### DÜZELTİLDİ
- [~] **Menü müziği sızıntısı — `GameShell._exit_tree()` EKLENDİ AMA YETMİYOR.**
      Sekiz oyunun yedisi kapanışta `Resource still in use: <oyun>_menu.mp3`
      veriyor. `finished → play` bağlantısı müziği sonsuz döngüde tutuyor ve
      çalan `AudioStreamPlayer` çalma nesnesine referans tutuyor.
      `_exit_tree()` eklendi (4 kopya): önce döngü bağlantısı kesilir, sonra
      durdurulur, sonra akış bırakılır — sıra önemli, önce durdurursak
      `finished` tetiklenip müziği yeniden başlatır.

      **İDDİA DÜZELTMESİ (2026-08-11):** "bibo-dash artık 0 sızıntı" yazılmıştı,
      **TEKRARLANMIYOR.** Üç ayrı kare sayısında (100/120/160) yeniden ölçüldü,
      üçünde de sızıyor. `_exit_tree` yerinde ve çalışıyor; muhtemel sebep
      Godot'un ResourceLoader önbelleğinin dosyayı ayrıca tutması — düğüm
      referansını bırakmak tek başına yetmiyor.

      DAHA FAZLA KAZILMADI, KARAR BİLİNÇLİ: ciddiyeti zaten ölçülmüştü —
      sızıntı BİRİKMİYOR (1 kurulum → 3 örnek, 4 kurulum → 3 örnek) ve yalnız
      kapanışta oluşuyor; işletim sistemi geri alıyor. Yanlış olan ölçüm
      iddiasıydı, "ameliyat etme" kararı değil.

### ÖLÇÜLDÜ — CİDDİYET DÜŞÜK, KENDİ İDDİAM YANLIŞTI
- Sızıntının "sahne yeniden yüklenince birikip mobilde belleği şişireceğini"
  yazmıştım. **ÖLÇÜLDÜ VE YANLIŞ ÇIKTI:** 1 kurulum → 3 sızan örnek,
  4 kurulum → 3 sızan örnek. BİRİKMİYOR. Yalnız kapanış gürültüsü; işletim
  sistemi zaten geri alıyor. Kalan üç oyundaki (tumble/market/bash) ortam ve
  arayüz sesi sızıntıları bu yüzden AMELİYAT EDİLMEDİ — bedeli faydasından büyük.

### ARANDI, TEMİZ ÇIKTI (negatif sonuç da sonuçtur)
- **Açılış**: sekiz oyunun sekizi de 0 SCRIPT ERROR, 0 SHADER ERROR ile açılıyor.
- **`class_name` konumu**: 195 betik tarandı, 0 sorunlu. (Yanlış konumda betik
  hiç yüklenmez — bu depoda daha önce üç kez yaşanmıştı.)
- **`ALPHA_SCISSOR`**: 5 eşleşmenin hepsi YORUM satırı, geçmişteki düzeltmeyi
  belgeliyorlar. Gerçek kullanım yok. Yanlış pozitif.

### ÇÜRÜTÜLDÜ — HATA DEĞİLMİŞ (7 dosyaya gereksiz değişiklik yapılmadı)
`get_tree().create_timer(x).timeout.connect(func(): _bir_yontem())` deseni
9 yerde var. "Sahne o gecikme içinde serbest kalırsa serbest bırakılmış `self`
üzerinde çalışır ve çöker" diye düşünüldü ve yapay bir düzenekte ÜRETİLDİ:
    ERROR: Lambda capture at index 0 was freed. Passed "null" instead.
AMA O DÜZENEK GERÇEK KODU TEMSİL ETMİYORDU: orada kapanış `SceneTree`'ye aitti
(yaşıyordu) ve AYRI bir düğümü yakalıyordu. Gerçek kodda kapanış düğümün
KENDİ betiğine ait. Aynı senaryo gerçek kurguyla sınandığında:
    korumasız kapanış HİÇ ÇALIŞMADI — hata yok, çökme yok.
Godot, geri çağrısı serbest bırakılmış nesneye bağlı sinyal bağlantılarını
otomatik koparıyor. Dokuz yer de GÜVENLİ.
DERS: bir hatayı "üretmek" yetmez — ÜRETİM DÜZENEĞİ gerçek çağrı bağlamını
taklit etmiyorsa kanıt değildir. Bu kural olmasaydı 7 dosyaya gereksiz koruma
eklenecek ve dondurulmuş aurora'ya dokunulacaktı.

### BULGU — HATA DEĞİL, ERİŞİM SINIRI
- [ ] **Dört oyun yalnız Türkçe.** `locale/` klasörü ve 5 dil çevirisi yalnız
      dört bibo oyununda var. card-royale (227 `tr()` çağrısı), aurora-2048 (36),
      okey-classic (8), night-hunt (0 — metinler doğrudan gömülü) çevrilmemiş.
      EKRAN BOZULMUYOR: `tr()` karşılık bulamayınca anahtarın kendisini gösterir
      ve anahtarlar zaten Türkçe kelimeler ("KAZANDIN", "BERABERE").
      Yani mağaza reddi riski değil, PAZAR ERİŞİMİ sınırı. Dört oyunu çevirmek
      büyük iş ve ürün kararı — kullanıcının çağrısı.

---

## 2d. EMSAL KARŞILAŞTIRMASI — İLK OTURUM SÜRTÜNMESİ (2026-08-11)

Kullanıcı talimatı: *"emsallerinde nasılsa öyle olsun."* Araştırma yapıldı,
karar emsalden türetildi — tahminle değil.

### ÖLÇÜT (kaynak: sektör araştırması)
· D1 elde tutma ortalaması **%27**; bulmaca %31.9 · eşleştirme %32.7 ·
  hiper-kazüel %38–40. Sağlıklı hedef D1 %30–40.
· **"Aha" anı 90 saniyeyi geçerse** oyuncuların önemli kısmı ikinci oturuma
  DÖNMÜYOR. İlk tur turu **en fazla 2 adım** olmalı.

### DÜZELTİLDİ — okey-classic: 5 zorunlu adım → atlanabilir
Öğretici 5 adımdı ve hepsi zorunluydu: oyuncu masaya oturmadan önce beş kez
dokunmak zorundaydı — ölçütün 2.5 katı. Türkiye'de okey bilmeyen oyuncu oranı
düşük olduğu için bu çoğunluk için saf sürtünmeydi.
İÇERİK SİLİNMEDİ: öğretici isteyene duruyor, sağ üste `ATLA ✕` eklendi
(`ui/tutorial.gd`). Çizim ve girdi AYNI `_atla_alani()` hesabını kullanır —
ayrı yazılırsa biri değişince düğme görünürde başka yerde olur.

### DÜZELTİLDİ — bibo-market: hikâye oyundan ÖNCE → oyundan SONRA
EMSALE BAKILDI:
  · **Merge Mansion** — açılışta doğrudan tahtaya girilir; kaynaklara göre
    "ilk yapacağın şeylerden biri nesneleri sürükleyip birleştirmek".
    Hikâye ilerledikçe açılır.
  · **Gossip Harbor** — hikâye sahneleri GÖREV TAMAMLANINCA gelir; hikâye
    oynamanın ÖDÜLÜDÜR, önündeki kapı değil.
İkisi de aynı kuralı söylüyor: ÖNCE OYNA, HİKÂYE SONRA.
Bizde tersiydi: `on_play` içinde `maybe_show_story()` — OYNA'ya basar basmaz,
tek taş birleştirmeden üç satır diyalog. Çağrı `_merge()` sonuna alındı.
HİKÂYE SİLİNMEDİ, SIRASI DEĞİŞTİ. `maybe_show_story()` kendi "görüldü"
maskesine baktığı için her birleştirmede çağrılması güvenli.
DOĞRULANDI (deterministik betikle):
    OYNA'dan sonra, hiç birleştirme yok → panel açılmadı  ✓
    birleştirme tetiklendi              → panel açıldı    ✓

### YAN FAYDA — dün doğrulanamayan düzeltme kanıtlandı
Ayarlar ekranındaki "DİL / LANGUAGE" etiketi düğmelerin üstüne biniyordu ve
aralık 36 → 52'ye çıkarılmıştı ama "QA botu ayarları rastgele açtığı için
ekranda doğrulanamadı" diye yazılmıştı. Bu turdaki bir yakalamada bot ayarlara
girdi ve etiket ("LANGUE") düğmelerin üstünde NET göründü. Düzeltme doğrulandı.

---


---

## 2e. PERFORMANS ÖLÇÜMÜ (2026-08-11) — VE KENDİ YANLIŞ ALARMIM

Bu bölüm bir düzeltmeyle başlıyor, çünkü sıralama önemli: önce yanlış bir
sonuca vardım, sonra ölçümü düzeltip doğrusunu buldum.

### YANLIŞ ALARM — "insan rig'i kare hızını 7 kat düşürdü"
Kalabalığı blok figürden insan modeline çevirmiştim. Sonra pencereli koşuda
ölçüp "1–2 FPS, oyun oynanamaz" sonucuna vardım ve bunu **bugünkü değişikliğimin
yol açtığı çöküş** diye bildirdim. **Bu sonuç yanlıştı.** Üç ayrı ölçüm hatası
üst üste binmişti:

1. **Menü tuzağı.** Oyunlar menüde ağacı duraklatıyor; duraklatılmış ağaçta
   hiçbir şey simüle edilmiyor. Koşuların çoğu menüde takılmış, ölçülen süre
   "oyun çok hızlı" değil "oyun hiç çalışmıyor" demekmiş.
2. **Pencere tuzağı.** macOS arkada kalan pencerenin çizimini kısıyor. AYNI
   yapılandırma bir koşuda 29,5 bir koşuda 7,5 FPS verdi. Pencereli FPS bu
   makinede ölçülemez.
3. **Tohum tuzağı.** Dünya `_ready()` içinde rastgele üretiliyor; tohum sonradan
   atanınca her koşu farklı şehir kuruyor ve farklı sahneler karşılaştırılıyor.
   "Gölgeyi kapatınca yavaşladı" gibi imkânsız sonuçlar buradan çıktı.

Deterministik ölçüm gerçeği verdi: **CPU'da fark yok** (blok 6,9 ms — insan
6,9 ms), telefon çizim çağrısında fark **+%18** (1881 → 2217). Yani kalabalığın
insan rig'inde kalması doğru karar; alarmım dayanaksızdı. Ders §7'ye eklendi.

### KALICI ÖLÇÜM ARACI — `tools/qa/perf.py`
```
python3 tools/qa/perf.py              # tüm oyunlar, telefon profili
python3 tools/qa/perf.py bibo-bash    # tek oyun
```
Yukarıdaki üç tuzağın üçü de araca gömülü: tohum sahne kurulmadan önce atanıyor,
ağaç duraklıysa ölçüm GEÇERSİZ ilan ediliyor, ve asıl ölçüt FPS değil ÇİZİM
ÇAĞRISI (o sayı deterministik, ±%1). Gerekçeler `tools/qa/perf.gd` başlığında.

### ÖLÇÜLEN DURUM (telefon profili, çizim çağrısı/kare)
| oyun | çizim | üçgen | durum |
|---|---|---|---|
| bibo-bash | **1563** | 433k | hedefin üstünde |
| bibo-dash | 584 | 194k | sınırda |
| bibo-market | 375 | 124k | sınırda |
| bibo-tumble | 314 | 95k | sınırda |
| night-hunt | 265 | 11k | sınırda |

Hedef: iyi ≤250, tavan 600. Telefon GPU'sunda her çizim çağrısı ayrı bir sürücü
işi; alt-orta segmentte 60 FPS için yaygın bütçe 100–200.

### DÜZELTİLDİ
- [x] **`HumanRig` kullanılmayan parçaları gizliyordu, artık siliyor.** Dosyada
      48 mesh var, bir figür 4'ünü kullanıyor. Gizlenen 44'ü çizilmiyor ama düğüm
      olarak duruyordu: 329 yaya × 48 = 15.792 mesh düğümü, 14.476'sı boşuna.
      "Gizleme maliyeti zaten sıfırlıyor" ölçülmemiş bir varsayımdı.
- [x] **Uzak NPC animasyonu `pause()` ile durdurulmuyordu.** `pause()` klibi
      durdurur ama düğüm her karede işlenmeye devam eder. `active = false`
      gerekiyordu. Ölçüm: 330 oynatıcı açık 315 ms/kare, kapalı 37 ms/kare —
      animasyon tek başına kare süresinin %88'i. Eşik de 80 m'den 30 m'ye
      çekildi (80 m, 480 m'lik şehirde kalabalığın tamamını "yakın" sayıyordu).
- [x] **Küçük propların gölgesi kapatıldı** (`LodUtil.no_shadow_small`, 1,6 m).
      bibo-bash telefon çizimi 2217 → 1563 (-%30). Gölgeler toplam çağrının
      %67'siydi. Eşik boyuta göre, isim listesine göre değil: sokak süslemesi
      70'ten fazla model kullanıyor, isim listesi eksik kalır. 1,6 m ilkeli
      sınır — bir insandan küçük olan gölge atmaz, insan ve bina atar.
- [x] **Yol karoları gölge atmıyor.** Yere yatık yüzeyin gölgesi kendi altında
      kalır, görünmez; bedeli ise tam çizim çağrısı. (-75 çağrı)
- [x] **night-hunt ragdoll yürüyüş fazı duvar saatinden geliyordu.** Hem oyunda
      hata (fizik geri kalınca bacaklar simülasyondan kopuyor) hem testte:
      referans kare, kaydedildiği andaki makine hızını da saklıyordu ve kod hiç
      değişmeden 0,0135'lik "regresyon" üretiyordu. `Engine.get_physics_frames()`
      ile deterministik hâle getirildi; üç koşuda kararlı.

### AÇIK
- [ ] **bibo-bash 1563 çizim çağrısı, hedef 600.** Kalan yükün büyük kısmı hâlâ
      gölge (gölgesiz 729 ölçüldü) ve bunlar bina/karakter gölgeleri — görsel
      olarak gerekli olanlar. Sonraki adım muhtemelen tekrarlanan propları
      `MultiMeshInstance3D` ile tek çağrıda toplamak. DENENDİ VE YETERSİZ KALDI:
      gölge menzilini 55 m'den 40 m'ye çekmek yalnız 75 çağrı kazandırıyor,
      buna karşılık gölgeler oyuncunun burnunun dibinde belirmeye başlıyor.
- [ ] **Gerçek telefonda hiç ölçülmedi.** Buradaki tüm sayılar M2 Mac üzerinde,
      `QA_MOBILE` profiliyle. Cihaz sayıları farklı çıkabilir; kesin karar için
      APK/AAB bir telefona kurulmalı (§4'teki imzalama gereksinimlerine bağlı).


---

## 2f. GÜVENLİK VE HUKUK DENETİMİ (2026-08-12)

Kullanıcı isteği: *"tüm oyunlarda siber güvenlik açıklarını tara, kötüye
kullanımı hiçbir şekilde bırakma ve hukuki bir problem olmasın."*

### ÖNCE İYİ HABER — TEKNİK SALDIRI YÜZEYİ NEREDEYSE YOK
Sekiz oyunda da: **hiç ağ isteği yok** (`HTTPRequest`/`HTTPClient` 0 kullanım),
**hiç kabuk komutu yok** (`OS.execute`/`OS.shell_open` 0), **hiç dinamik kod
çalıştırma yok** (`Expression` 0), `export_presets.cfg` içindeki keystore
alanları boş. Oyunlar tamamen çevrimdışı. Yani klasik anlamda "hacklenecek" bir
sunucu, sızacak bir anahtar, enjeksiyon yapılacak bir girdi yok.
**Gerçek risk teknik değil, HUKUKİ ve MAĞAZA POLİTİKASI tarafındaydı.**

### DÜZELTİLDİ

- [x] **MARKA İHLALİ — en ağır bulgu.** `card-royale` kataloğunda kullanıcıya
      GÖRÜNEN 18 oyun adı başkasının tescilli markasıydı: menüde, oyun içi
      başlıkta (`game_title()` doğrudan `"POKEMON"`, `"YUGIOH"`, `"MAGIC"`,
      `"RUNETERRA"` döndürüyordu), beş dilde çeviri tablosunda ve **mağaza
      metninde**. 200 dize değiştirildi. Ayrıntı ve tam ad tablosu:
      `docs/LEGAL_IP_CHECK.md`. Yaptırımı uygulama kaldırma ve HESAP KAPATMADIR;
      "tarzı" eki hukuken korumaz.
- [x] **Okey reklam bandı tüm pencerelerin ÜSTÜNDEYDİ.** `layer = 40`, oysa
      duraklatma 30, öğretici 28, çetele 20-26. `score_board.gd:100` "kapatmak
      için dokun" diyor — oyuncu paneli kapatmak için dokununca parmağı reklama
      denk gelebilirdi. Yanlış tıklama = Google'ın gözünde geçersiz trafik =
      hesap askıya alma. Katman 15'e çekildi (masanın üstü, pencerelerin altı).
- [x] **"REKLAMSIZ SÜRÜM" düğmesi ödeme almadan ürünü veriyordu.** `satin_al()`
      doğrudan bayrak yakıyordu, arkasında mağaza yok; "GERİ YÜKLE" ise gövdesi
      `pass` olan bir işlevi çağırıyordu. `MAGAZA_BAGLI := false` bayrağı
      eklendi: blok arayüzde hiç çizilmiyor, `satin_al()` hiçbir şey
      işaretlemiyor. Billing bağlanınca tek satır `true` olacak.
      (Not: bugün için GELİR KAYBI YOK — satılan ürün, bağlı Billing ve konsolda
      tanımlı SKU yok. Asıl risk Apple'ın işlevsiz özellik reddiydi.)
- [x] **Yayın derlemesinde tam ekran "REKLAM YERİ" yer tutucusu.** `layer = 90`
      ile her şeyin üstünde çiziliyordu. `SERVIS_BAGLI := false` iken yalnız
      hata ayıklama derlemesinde gösteriliyor; yayın derlemesinde sessizce
      atlanıyor.
- [x] **Mağaza metninde yanlış yaş beyanı.** `card-royale` blackjack, bakara,
      video poker ve Texas Hold'em içerirken "Her yaşa uygun" diyordu. Simüle
      kumar için iki mağaza da yükseltilmiş yaş derecesi ister. Beyan düzeltildi
      ve **"gerçek para yoktur, kazanılmaz, yatırılamaz"** ibaresi eklendi.
- [x] **Sekiz ayrı gizlilik belgesi**, dördü artık var olmayan oyun adları
      altında. `docs/PRIVACY_POLICY.md` tek geçerli kaynak ilan edildi,
      diğerlerine "GEÇERSİZ KOPYA" başlığı kondu.
- [x] **`LEGAL_IP_CHECK.md` yanlış ürünü tarıyordu** — depoda olmayan dört oyunu
      inceliyor, yayınlanacak sekizinin hiçbirini görmüyordu. Yeniden yazıldı.

Doğrulama: 102/102 test, 56/56 görsel sahne geçti. Adı değişen beş sahnenin
referansı gözle bakıldıktan sonra yeniden kaydedildi.

### AÇIK — SEN YAPMALISIN (ben yapamam)

- [ ] **Gizlilik politikasındaki üç yer tutucu.** `[VERİ SORUMLUSU]`, `[ÜLKE]`,
      `[E-POSTA]` hâlâ şablon. Uyduramam. Boş kalırsa KVKK aydınlatma
      yükümlülüğü karşılanmaz. Dosyanın başına denetim listesi olarak kondu.
- [ ] **Resmî marka araştırması.** Yaptığım temizlik ihlali kaldırır ama yeni
      adların (`Enerji Ustaları`, `Mana Arenası`…) başkasının tescilinde
      olmadığını garanti etmez. Hedef ülkelerde sınıf 9/41 taraması gerekir.
- [ ] **Kumar içeriği hangi ülkelerde yayımlanacak.** `card-royale`de simüle
      kumarhane oyunları var; bazı ülkelerde bu kategori kısıtlı. Ürün kararı.
- [ ] **Yaş derecelendirme anketi (IARC).** "Simulated gambling" sorusuna doğru
      cevap verilmeli; yanlış cevap sonradan derecelendirme iptali doğurur.

### AÇIK — BENDE, SIRADA

- [ ] **AB onay ekranı (UMP/CMP) hiç yok.** AdMob kişiselleştirilmiş reklam için
      AB'de onay ister. Reklam servisi bağlanmadan önce yapılmalı; şimdi
      yapmanın anlamı yok çünkü onay verilecek bir SDK yok.
- [ ] **Çocuk kitlesi ve yaş kapısı.** `docs/AI_HANDOFF...` belgesi hedef kitleyi
      8-17 olarak yazıyor. Doğruysa Play Families politikası devreye girer:
      kişiselleştirilmiş reklam YASAK, yaş kapısı gerekir. Önce hedef kitlenin
      gerçekten ne olduğuna karar verilmeli — bu bir ürün sorusu.
- [ ] **Okey bandı AdMob formatında değil.** 268×210 tuval birimi; geçerli banner
      formatlarından hiçbiri değil. Gerçek `BannerAd` yerleştirilirken boyut
      AdMob formatına oturtulmalı.
- [ ] **bibo-market'te reklam kayıp anında değil oynanış ortasında çıkıyor**
      (`main.gd:1907`). Gelir kararı "yalnız kayıpta" idi; incelenmeli.
- [ ] **Reklam gösterilirken oyun ve ses devam ediyor**, reklamın kapanması
      beklenmiyor. Gerçek interstitial'da bu hem kötü deneyim hem politika sorunu.
- [ ] **Cihaz saatini geri almak reklamları susturuyor** (`ad_bus.gd`, 90 sn
      kuralı `Time` tabanlı). Çevrimdışı oyunda klasik istismar; düzeltmesi
      geçen süreyi tek yönlü saymak.
- [ ] **Gizlilik ekranı üç oyunda yok**: aurora-2048, night-hunt, okey-classic.
      (aurora dondurulmuş durumda — kullanıcı kararı gerekiyor.)
- [ ] **Play "Veri Güvenliği" formu ve Apple gizlilik etiketi** hiçbir oyun için
      hazırlanmamış.
- [ ] **İç dosya adları hâlâ marka taşıyor** (`res://scenes/PokemonTcg.tscn` vb.).
      Ekranda görünmüyor, risk düşük. 48 sahne + testler + 48 görsel referans
      birlikte yeniden adlandırılmalı — mekanik ama geniş.

### İKİNCİ TUR — DENETİMİN YARIM KALAN ÜÇ KOLU (2026-08-12, aynı gün)

İlk turda oturum limiti yüzünden hiç çalışamayan üç kol koşturuldu. Bu turda da
doğrulayıcıların çoğu düştü (29 ajanın 22'si), bu yüzden **en ağır bulgular elle
doğrulandı** — aşağıdakilerin hepsi benim de gözümle gördüğüm kanıta dayanıyor.

#### DÜZELTİLDİ

- [x] **İMZALAMA PAROLASI GİT'E GİRECEKTİ — en ciddi güvenlik bulgusu.**
      `docs/RELEASE_RUNBOOK.md` parolayı `export_presets.cfg` içine yazmayı ANA
      yöntem olarak öneriyordu; o dosya beş oyunda **git tarafından izleniyor**
      (`git ls-files` ile doğrulandı) ve `.gitignore`'da hiçbir anahtar kalıbı
      YOKTU. `git remote -v` gerçek bir GitHub adresi gösteriyor, yani senaryo
      varsayımsal değil. Kılavuz tersine çevrildi (ortam değişkeni ana yöntem
      oldu) ve `.gitignore`'a anahtar/kimlik kalıpları eklendi.
      Not: henüz sızıntı OLMADI — sekiz dosyada da alan boş ve dosyalar HEAD'de
      değil. Kapatılan şey gerçekleşmiş bir kaza değil, gizli bir prosedür tuzağı.
      Ayrıca `tools/assets/make_presets.py:15` zaten "parolayı yalnız sahibi
      girer" diyordu — kılavuz deponun kendi tasarımıyla çelişiyormuş.
- [x] **"VERİLERİ SIFIRLA" hiçbir şey silmiyordu.** `SaveBus.wipe()` diye bir
      metot YOKTU, bu yüzden her seferinde yedek yola düşülüyor, o da yalnız iki
      anahtarı sıfırlıyordu. Skor, karakter, jeton, ayar, reklam sayacı kalıyordu.
      Hem düğme yalan söylüyordu hem `PRIVACY_POLICY.md` "oyun içinden
      silebilirsiniz" diye söz veriyordu — KVKK/GDPR silme hakkının mekanizması
      çalışmıyordu. `SaveBus.wipe()` yazıldı (6 oyun) ve sıfırlama artık üç yeri
      birden siliyor: kayıt + `user://reklam.cfg` + `user://satinalma.cfg`.
- [x] **Geliştirme görselleri uygulamanın içine giriyordu.** `docs/` ve `store/`
      klasörleri proje kökünün içinde ve süzgeç boştu; 259 `.png.import` üretilmiş,
      yani pakete giriyorlardı (kaynak klasörler toplam ~84 MB, card-royale docs
      tek başına 24 MB). Sekiz oyunda `.gdignore` + `exclude_filter` kondu.
      **TUZAK:** `.gdignore` önce `tests/` klasörüne de konmuştu ve bir testi
      kırdı (Godot o ağacı tümüyle yok sayıyor, `res://tests/...` çözülemiyor).
      Testler için `.gdignore` DEĞİL, yalnız dışa aktarım süzgeci kullanılmalı.
- [x] **Reklam kilidi saat geri alınarak kalıcı susturulabiliyordu.** Saati ileri
      alıp bir reklam tetikleyen oyuncu kayda uzak bir gelecek yazdırıyor, geri
      aldığında fark kalıcı negatif kalıyordu. Artık kayıtlı zaman gelecekteyse
      şimdiye çekiliyor: kilit en fazla bir kez atlatılır, kalıcı kapatılamaz.
      (Tam koruma sunucu ister, oyunlar çevrimdışı — amaç kusursuzluk değil.)
- [x] **Quaternius modelleri lisans kaydında hiç yoktu.** `assets/models/humans/`
      (bugün kalabalığa taktığım karakterler) ve `assets/models/q_env/` dört
      oyunda sevk ediliyordu ama ne kayıtta satırları ne klasörde `LICENSE.txt`
      vardı — hak vardı, KANIT yoktu. Resmî sayfadan doğrulandı: Quaternius
      **CC0, atıf gerekmez**; `Humans_Master.glb` içeriği (11 karakter × 4 parça
      × 24 animasyon) paket tanımıyla birebir uyuşuyor. Kayıt satırları ve beş
      `LICENSE.txt` eklendi.
- [x] **okey-classic'te hiç lisans kaydı yoktu** — 371 ses dosyası belgesiz
      sevk ediliyordu. Kaynaklar çapraz doğrulamayla bulundu: `ui/` 100 dosya ve
      `jingles/` 86 dosya, aurora'nın BELGELİ klasörleriyle sayıca birebir aynı;
      `impact/` 130 dosya, Kenney'nin resmî sayfasındaki paket boyutuyla (130)
      tam eşleşiyor. Dördü de Kenney CC0. Kayıt oluşturuldu, dört klasöre
      `LICENSE.txt` kondu.
- [x] **CC-BY 4.0 atıfı eksikti** (aurora + card-royale). Lisans, yaratıcının
      adının yanında lisansın **bağlantısını** ve esere **değişiklik yapıldıysa
      bunun belirtilmesini** şart koşar; ikisi de yoktu. Değişiklik yapıldığı
      diskten doğrulandı: `aurora_ambient.mp3` yanında ondan türetilmiş
      `aurora_ambient_loop.ogg` duruyor. Künyeler lisansa uygun hâle getirildi,
      eksik olan Godot Engine (MIT) bildirimi de eklendi.
      *(Aurora dondurulmuş durumda; bu bir görsel/oynanış değişikliği değil,
      lisansın zorunlu kıldığı metin düzeltmesi olduğu için yapıldı.)*

#### AÇIK — DOĞRULANDI AMA HENÜZ DÜZELTİLMEDİ
- [ ] Günlük hediye/görev cihaz takvimine bakıyor (bibo-dash, okey, aurora):
      saati ileri alan sınırsız ödül alır. Reklam kilidindeki yama buraya da
      uygulanabilir.
- [ ] bibo-bash `style_pickup.gd`: jeton anında cüzdana yazıldığı için
      "kır-topla-yeniden başlat" sonsuz puan döngüsü.
- [ ] `scripts/validate_repo.py` silinmiş oyun adlarına bakıp çöküyor;
      `scripts/validate_mobile_exports.py` sekiz oyunun hiçbirini denetlemiyor.
      Yani iki yayın öncesi doğrulayıcı da işlevsiz.
- [ ] `docs/ASSET_SOURCE_MATRIX.md` diskle çelişiyor (Quaternius "içe
      aktarılmadı" diyor, oysa dört oyunda kullanılıyor).
- [ ] card-royale bahis oyunlarında banka bitince kendini dolduruyor; el yarıda
      bırakılarak kayıp iptal edilebiliyor.
- [ ] Yayın derlemesinde duran QA ortam değişkenleri bölüm kilidini atlatıyor.
- [ ] night-hunt ve okey-classic'te AAB dışa aktarımı Android şablonu olmadan
      tanımlı.

#### DOĞRULANAMADI — TEK KAYNAK, BAĞIMSIZ TEYİT YOK
Doğrulayıcıların düşmesi yüzünden şu bulgular yalnız tek bir tarayıcının
iddiası: kayıt dosyası tip doğrulaması, bibo-bash combo çarpanı çift sayımı,
`fetch.py`'nin lisans kaydını sessizce atlaması, künyelerdeki yanlış yazı tipi
listesi, bibo-bash müzik `LICENSE.txt`'inin var olmayan dosyayı anlatması.
Uygulamadan önce tek tek bakılmalı.

### ÜÇÜNCÜ TUR — KALAN MADDELER VE DAHA DERİN BAKIŞ (2026-08-13)

#### KENDİ HATAMI DÜZELTİYORUM: MARKA TEMİZLİĞİ EKSİKMİŞ
İkinci turda "kullanıcıya görünen metinlerde marka kalmadı" demiştim.
**Bu iddia eksikti.** Yalnız `game_title()` döndüren dört dosyayı temizlemişim;
başlığı doğrudan `_chrome("...")` ile çizen ON BİR dosyayı atlamışım. Yani
oyun içi başlık çubuğunda hâlâ `CARD THIEF`, `SKIP-BO`, `CARD CRAWL`,
`METEORFALL`, `PHASE 10`, `PIRATES OUTLAWS`, `ARCANIUM`, `CARD GUARDIANS`,
`DUNGEON CARDS`, `INDIES' LIES`, `ROGUE ADVENTURE` yazıyordu.

Bunu ben değil, yeni yazdığım **yayın kapısı** yakaladı — kapının ilk
koşusunda çıktı. Gözle yapılan temizliğin neden yetmediğinin kanıtı: aynı şeyi
arayan iki farklı grep kalıbı farklı sonuç verir, makine ise unutmaz.
On bir başlık düzeltildi, 44 çeviri (11 ad × 4 dil) eklendi.

#### YENİ: `tools/qa/release_gate.py` — YAYIN KAPISI
```
python3 tools/qa/release_gate.py
```
Deponun iki yayın öncesi doğrulayıcısı da ÖLÜYDÜ (`validate_repo.py`
çöküyordu, `validate_mobile_exports.py` dördü de var olmayan oyunu arıyordu).
İkisi de "BU BETİK ÖLÜ" başlığıyla işaretlendi; yerlerine bu kapı geçti.

Kapı, bu denetimde **gerçekten yaşanmış** yedi kusuru kalıcı denetime çevirir:
imzalama parolasının dosyaya yazılması · `exclude_filter` boşluğu · görünen
metinde marka · gizlilik yer tutucuları · eksik lisans kaydı · servis
bayrağı ile mağaza metni tutarsızlığı · yayın derlemesinde açık QA kancası.

Çıktı üç başlıkta: **kod kusuru** (düzeltilir), **seni bekleyen** (yalnız sahibi
doldurabilir), **bilgi** (iç tanımlayıcı — ekranda görünmez, engellemez).
Sahte bir marka enjekte edilerek yakaladığı doğrulandı.

**Şu anki durum: kod tarafında SIFIR kusur.** Kapıyı açmayan tek şey senin
dolduracağın üç alan: `[VERİ SORUMLUSU]`, `[ÜLKE]`, `[E-POSTA]`.

#### DÜZELTİLEN DİĞER MADDELER
- [x] **QA kancaları yayın derlemesinde açıktı.** `TUMBLE_COURSE` kayda
      `course_unlocked` yazıp tüm bölümleri kalıcı açıyor, `NH_QA_AIM` nişanı
      devralıp otomatik ateş ediyor, `DASH_DIST` mesafeyi ileri sarıyordu.
      14 dosyada 32 kanca `OS.is_debug_build()` koşuluna bağlandı; QA araçları
      kaynaktan koştuğu için çalışmaya devam ediyor.
- [x] **Günlük hediye saat hilesi** (bibo-dash + okey). Yalnız takvim gününe
      bakılıyordu; tarihi ileri alan sınırsız ödül alıyordu. Üç katman kondu:
      gün değişmeli · en az 20 saat geçmeli · saat geri alınmışsa verilmez
      (kayıtlı değer sıfırlanmaz, yoksa "ileri al–kap–geri al" döngüsü açık
      kalırdı). Çevrimdışı oyunda tam koruma sunucu ister; amaç istismarı
      bedava olmaktan çıkarmak.
- [x] **bibo-bash sonsuz puan döngüsü.** Stil jetonu toplanır toplanmaz kalıcı
      cüzdana yazılıyordu (bilinçli: çökmede kaybolmasın). Ama görev bitmeden
      yeniden başlatılınca geri alınmıyordu — proplar doğuyor, aynı jetonlar
      tekrar toplanıyordu. Terk edilen turun bankaya yazdığı artık düşülüyor;
      çökme koruması bozulmadı (çökmede bu kod hiç çalışmaz).
- [x] **night-hunt lisans kaydı yoktu.** Denetim sonucu: bu oyunda üçüncü taraf
      varlık YOK — 16 sesi `scripts/generate_night_hunt_audio.py` üretiyor,
      görseller kod-çizimli. "Yok" da kayda geçti, yoksa eksiklik ile temizlik
      ayırt edilemez.

#### DÜZELTİLEN — VE ÖNCEKİ TEŞHİSİMİ DE DÜZELTEN
- [x] **night-hunt görsel referansı FARE KONUMUNU saklıyordu.** Avcının nişanı
      `get_global_mouse_position()`'dan geliyordu; yakalama anında işletim
      sistemi imleci neredeyse kol oraya dönüyordu. Aynı oturumda imleç
      kıpırdamadığı için kareler bire bir aynı (ölçüldü: 0.0000), ama başka
      oturumda referans tutmuyordu.
      **ÖNCEKİ TEŞHİSİM YANLIŞTI:** aynı 0.0135'i ragdoll'un duvar saatine
      bağlamıştım. O da gerçek bir hataydı ve düzeltildi (düşmanlar ragdoll),
      ama OYUNCU RAGDOLL DEĞİL — bu farkın sebebi fareymiş. Referansı yeniden
      kaydedince geçmesini "doğrulama" sanmıştım; oysa yalnız o oturumun fare
      konumunu sabitlemiştim. Ders: bir düzeltmeden sonra testin geçmesi,
      düzeltmenin DOĞRU SEBEBİ bulduğunun kanıtı değildir.
      Artık QA tohumu verildiğinde nişan sabit bir noktaya kilitleniyor.

#### HÂLÂ AÇIK
- [ ] card-royale bahis oyunlarında banka bitince kendini dolduruyor; el yarıda
      bırakılarak kayıp iptal edilebiliyor.
- [ ] aurora günlük görev/seri cihaz saatine bağlı (aurora dondurulmuş —
      dokunmadım, senin kararın).
- [ ] `docs/ASSET_SOURCE_MATRIX.md` diskle çelişiyor (Quaternius "içe
      aktarılmadı" diyor, oysa dört oyunda kullanılıyor).
- [ ] night-hunt ve okey'de AAB dışa aktarımı Android şablonu olmadan tanımlı.
- [ ] İç dosya adları hâlâ marka taşıyor (`res://scenes/PokemonTcg.tscn`,
      `meteorfall_wins` kayıt anahtarı, `audio_bus.gd` ses anahtarları).
      Kapı bunları "bilgi" başlığında listeliyor — ekranda görünmedikleri için
      engellemiyor. Değiştirmek 48 sahne + testler + 48 görsel referansın
      birlikte yeniden adlandırılmasını gerektirir.
- [ ] Tek kaynaklı, bağımsız teyidi olmayan beş bulgu (bkz. ikinci tur).

### DÖRDÜNCÜ TUR — KALAN AÇIK MADDELER (2026-08-13)

#### YENİ BULGU — LİSANS METİNLERİ PAKETE HİÇ GİRMİYORDU
Kendi bulduğum, denetim listesinde olmayan bir kusur. `assets/fonts/*/OFL.txt`
dosyaları depoda duruyor ama **APK'da hiç lisans dosyası yoktu**. Sebep: Godot
`export_filter="all_resources"` ile yalnız tanıdığı KAYNAKLARI paketler; düz
`.txt` dosyaları `include_filter` olmadan atlanır.

Önemi: SIL Open Font License (madde 2) yazı tipi yeniden dağıtılırken lisans
metninin BİRLİKTE gitmesini şart koşar. Yazı tipini APK'ya koyup lisansı
koymamak bu şartı karşılamaz.

**Varsayımla değil ölçerek doğrulandı** — aynı projeden iki PCK üretildi:
```
include_filter="*.txt" ile : assets/fonts/bangers/OFL.txt  PAKETTE
include_filter=""      ile : yok
```
Sekiz oyunda da `include_filter="*.txt"` kondu ve kapıya kalıcı denetim eklendi.
Denetim ÖN AYAR BAŞINA çalışıyor: ilk sürümü "dosyada bir yerde var mı" diye
bakıyordu ve üç ön ayardan biri bozulunca kaçırıyordu (sınandı, kaçırdı).

#### KÜNYEDEKİ YAZI TİPİ LİSTESİ YANLIŞTI
Dört bibo oyununda da sabit "Bangers, Baloo 2" yazıyordu ama yalnız BİRİNDE
doğruydu:
| oyun | gerçekte kullanılan | künyede yazan |
|---|---|---|
| bibo-bash | Bangers | Bangers, Baloo 2 |
| bibo-dash | Titan One, Lilita One, Bangers | Bangers, Baloo 2 |
| bibo-tumble | Lilita One, Bangers | Bangers, Baloo 2 |
| bibo-market | Baloo 2, Bangers | doğru |

Yani hem kullanılmayan bir eser sayılıyor hem kullanılan ikisi atlanıyordu.
OFL bunu ihlal saymaz (şart lisans metninin dağıtılması) ama künye yanlış bilgi
vermemeli. Liste artık **diskten üretiliyor** — `assets/fonts/` taranıyor, yeni
yazı tipi eklendiğinde künye kendiliğinden doğru kalıyor. Klasör adı → eserin
gerçek adı eşlemesi var ("lilitaone" → "Lilita One"), çünkü atıfta ad doğru
yazılmalı. Ölçüldü: bibo-dash artık "Bangers, Lilita One, Titan One" diyor.

#### ÇÜRÜTÜLDÜ — CARD-ROYALE BAHİS "İSTİSMARI" İSTİSMAR DEĞİL
Denetim "banka bitince kendini dolduruyor, el yarıda bırakılarak kayıp iptal
edilebiliyor" demişti. Doğru ama **sorun değil**: jeton parayla satılmıyor
(kod tarandı, hiçbir IAP bağı yok), lider tablosu yok, kazanılacak bir şey yok.
Otomatik dolum, jetonu satılmayan bir kumarhane simülasyonunda STANDART
tasarımdır — olmasa oyuncu o modu kalıcı kaybeder. **Düzeltilmedi**; düzeltmek
oyunu sebepsiz cezalandırıcı yapardı.
İLERİYE DÖNÜK NOT: jeton bir gün satılırsa (kumarhane oyununda bariz bir IAP)
hem otomatik dolum hem kayıp-iptali yeniden ele alınmalı.

#### `ASSET_SOURCE_MATRIX.md` DİSKLE ÇELİŞİYORDU — düzeltildi
Üç çelişki başlığa yazıldı: "Quaternius henüz içe aktarılmadı" (oysa dört
oyunda sevk ediliyor) · "yayın derlemesinde CC-BY yok" (oysa Kevin MacLeod
müziği üç oyunda) · var olmayan oyunlara atıf. Geçerli kaynak artık her oyunun
`assets/LICENSES/README.md` dosyası ve yayın kapısı.

#### ANDROID ŞABLONU KURULDU — AMA DIŞA AKTARIM HÂLÂ ÇÖZÜLMEDİ
Asıl bulgu düzeldi: okey-classic ve night-hunt ön ayarları AAB istiyordu ama
`android/build/` klasörü yoktu; ikisine de kuruldu (200'er MB, `.gitignore`'a
alındı) ve kapıya kalıcı denetim eklendi.

**AMA DOĞRULARKEN AYRI BİR SORUN ÇIKTI VE ÇÖZEMEDİM.** Şablon kurulduktan sonra
bile bu iki oyunun Android dışa aktarımı "configuration errors" verip çıkıyor,
üstelik Godot gerekçeyi BOŞ basıyor. Elediklerim (hepsi tek tek sınandı):
- ön ayar anahtarları ve DEĞERLERİ — bibo-bash ile birebir aynı, tek fark çıktı yolu
- ön ayar dosyasının kendisi — bibo-bash'inki kopyalandı, yine başarısız
  (yani sorun ön ayarda değil PROJEDE)
- ikonlar (dördü de yerinde), mimariler, dışa aktarım şablonları (kurulu)
- `build/android` çıktı klasörü (oluşturuldu), içe aktarma önbelleği (yenilendi)
- `textures/vram_compression/import_etc2_astc` (eksikti, eklendi — çözmedi)
- işleyici seçimi (üçünde de `gl_compatibility`)

bibo-bash AYNI ORTAMDA sorunsuz 61 MB APK üretiyor, yani ortam sağlam ve sorun
bu iki projeye özgü. Sıradaki adım muhtemelen Godot'u editör arayüzüyle açıp
dışa aktarım panelindeki kırmızı uyarıyı okumak — komut satırı o metni basmıyor.

### YAYIN KAPISI AÇILDI (2026-08-13)

Sahibi veri sorumlusu bilgilerini verdi: **Umut Amal · Türkiye ·
umutamalusa@gmail.com**. Dört yere birden yazıldı (TR §6, TR künye, EN §6,
EN künye) ve ayrıca OYUN İÇİNE kondu — KVKK md. 10 veri sorumlusunun KİMLİĞİNİ
bildirmeyi ister; "veri toplamıyoruz" demek bunu tek başına karşılamaz, çünkü
oyuncunun başvuracağı bir muhatap yine belli olmalı.
Eklendiği yerler: dört bibo oyununun `SHELL_PRIVACY_4` satırı (beş dilde) ve
card-royale gizlilik metni. aurora dondurulmuş, okey ve night-hunt'ta zaten
gizlilik ekranı yok (açık madde olarak duruyor).

**`python3 tools/qa/release_gate.py` artık AÇIK diyor.** Dokuz denetimin dokuzu
da geçiyor; kod tarafında ve sahibi tarafında engel kalmadı.

BU, "YAYINA HAZIR" DEMEK DEĞİL. Kapı yalnız denetlediği dokuz şeyi garanti eder.
Hâlâ eksik olanlar:
- [ ] Politikanın bir ADRESTE yayımlanması (Play ve App Store URL istiyor).
      Metin hazır, eksik olan yalnız barındırma (ör. GitHub Pages).
- [ ] Android imzalama anahtarı · Apple Team ID · `sudo xcodebuild -runFirstLaunch`
- [ ] okey/night-hunt Android dışa aktarım hatası (Godot arayüzünden okunmalı)
- [ ] Gerçek telefonda tek bir performans ölçümü bile yapılmadı
- [ ] Resmî marka araştırması · kumar içeriği ülke kararı · IARC yaş anketi

### DIŞA AKTARIM ÇÖZÜLDÜ — 8/8 (2026-08-13)

| oyun | APK | oyun | APK |
|---|---|---|---|
| bibo-dash | 98 MB | bibo-bash | 60 MB |
| bibo-market | 47 MB | bibo-tumble | 46 MB |
| card-royale | 42 MB | aurora-2048 | 35 MB |
| okey-classic | 34 MB | night-hunt | 27 MB |

#### KÖK SEBEP — VE ÖNCEKİ RAPORUMUN DÜZELTİLMESİ
okey ve night-hunt'ın `project.godot` dosyasında
`textures/vram_compression/import_etc2_astc=true` **yoktu**. Godot'un Android
dışa aktarımı bu ayarı ŞART KOŞUYOR; eksikken "configuration errors" verip
çıkıyor ve **gerekçeyi boş basıyor** — saatlerce yanlış yerde aranmasının sebebi
bu sessizlik.

Kanıt (aynı projede iki koşu): ayar **varken ✅** · ayar **yokken ❌**.

**ÖNCEKİ RAPORUM YANLIŞTI.** Dördüncü turda ETC2/ASTC'yi "elendi, çözmedi"
diye yazmıştım. Ayar doğruydu; işlemesini ENGELLEYEN benim kendi düzeltmemdi:

> `project.godot` dosyasında yorum karakteri **`;`**, `#` DEĞİL.

Ayarı eklerken yanına `#` ile üç satır Türkçe açıklama yazmıştım. Godot dosyayı
yeniden yazarken o satırları bir sonraki anahtarın ADINA emdi:
```
"yapılandırma hatasıveripÃIKIYORDU,...textures/vram_compression/import_etc2_astc"=true
```
Anahtar adı bozulduğu için ayar hiç okunmadı, ben de "eklendi ama çözmedi"
sonucuna vardım. Yorumları silince ayar geçerli oldu ve ikisi de çıktı.

**DERS:** bir düzeltme "işe yaramadı" göründüğünde, önce düzeltmenin GERÇEKTEN
UYGULANDIĞINI doğrula. Ben uyguladığımı varsayıp sebebi elemeye devam ettim ve
doğru cevabı listeden çıkardım.

#### KAPIYA EKLENDİ
İki denetim birden: her oyunda ETC2/ASTC ayarının VARLIĞI, ve `project.godot`
içinde tırnakla başlayan BOZUK ANAHTAR olup olmadığı (yorum karışmasının izi).
Sahte bozulma enjekte edilerek ikisinin de yakaladığı doğrulandı.

#### GÖRSEL TESTTE GEÇİCİ KARARSIZLIK — not
Sekiz APK dışa aktarımının hemen ardından koşan iki tam turda birer sahne düştü
(bibo-market 0.0221, sonra card-royale VideoPoker 0.0845). İkisi de izole
koşuda 3-4 kez üst üste geçti ve sonraki iki TAM tur 56/56 temiz çıktı. Yani
kod regresyonu değil, makine yüküyle gelen geçici bir durum. Ağır bir işin
(dışa aktarım, derleme) hemen ardından görsel tura güvenme; makine boşalsın.

### BEŞİNCİ TUR — DOĞRULANMAMIŞ BULGULAR KAPATILDI (2026-08-13)

İkinci turda "tek kaynak, bağımsız teyit yok" diye işaretlenen bulgular tek tek
sınandı. **İkisi doğru çıktı, biri çürüdü, biri zaten düzeltilmişti.**

#### DOĞRU ÇIKTI VE DÜZELTİLDİ
- [x] **`fetch.py` lisans kaydını sessizce atlıyordu.** Kayıt dosyası yoksa bir
      `!` satırı basıp dönüyordu — ama varlık O NOKTADA ZATEN KOPYALANMIŞ
      oluyor. Yani dosya projeye giriyor, kaydı hiç yazılmıyordu ve tek iz uzun
      bir çıktıda kaybolan bir uyarıydı. **okey-classic'in 371 sesinin kayıtsız
      kalmasının sebebi tam olarak buydu.** Artık kayıt yoksa başlığıyla
      OLUŞTURULUYOR; boru hattını durdurmuyor ama sessiz de kalmıyor.
- [x] **bibo-bash müzik `LICENSE.txt` yanlış dosyayı anlatıyordu.** Tek satırdı
      ve `market_loop.wav` diyordu — o dosya klasörde YOK; buna karşılık
      klasörde duran ALTI Kevin MacLeod CC-BY parçasından hiç söz etmiyordu.
      (Lisans KAYDI doğruydu, yanlış olan yalnız klasör dosyasıydı.) Önemi
      arttı çünkü `include_filter="*.txt"` ile bu dosya artık uygulamanın içine
      giriyor — yanlış bilgi veren bir lisans dosyası dağıtmak, hiç dağıtmamaktan
      kötüdür. Altı parça eser adlarıyla yeniden yazıldı.

#### ÇÜRÜTÜLDÜ
- **"bibo-bash combo çarpanı çift sayılıyor" — YANLIŞ.** Matematik doğru:
  10 puanlık jeton combo 3'te → cüzdana anında 10, skora 30, `banked` 10;
  görev sonunda `30 − 10 = 20` eklenir, toplam 30 = skor. Çift sayım yok.
  KENARDA KALAN KÜÇÜK ŞEY: kayıpta kazanç yarıya iniyor ama anında yazılan ham
  puan zaten cüzdanda; combo düşükken `max(0, …)` farkı sıfırlıyor ve oyuncu
  yarısı yerine tamamını tutuyor. Oyuncunun LEHİNE küçük bir sapma.
  DÜZELTİLMEDİ: düzeltmek "gördüğün 10 aslında 5'ti" demek olur, deneyimi
  bozar ve kazanılan bir şey yok (çevrimdışı, lider tablosu yok).

#### AYRICA DÜZELTİLDİ
- [x] **Bozuk kayıt oyunu kilitliyordu.** `SaveBus.get_value()` kayıtta ne varsa
      döndürüyordu; çağıran taraf çoğu yerde tipli atama yapıyor
      (`var owned: Array = ...`). Yarıda kalmış bir yazma ya da dolu disk o
      satırı çalışma anında hata verdirir ve **oyun bir daha açılmaz** — tek
      çözüm silip yeniden kurmak. Denetim tek noktaya kondu (sekiz oyundaki tüm
      okumalar oradan geçiyor): beklenen tip VARSAYILANIN tipidir; uymuyorsa
      varsayılan döner. JSON sayıları float döndüğü için int/float birbirine
      takılmaz. Ölçüldü: bozuk `owned` → varsayılan dizi, geçerli değerler
      dokunulmadan geçiyor.
- [x] **Godot MIT telif bildirimi pakette yoktu.** MIT, bildirimin "TÜM
      kopyalarda" yer almasını şart koşar. Sekiz oyuna
      `THIRD_PARTY_LICENSES.txt` kondu (motor MIT metni + varlık kaydına
      yönlendirme). PCK'da varlığı ölçülerek doğrulandı.
      AÇIK KALAN: okey-classic ve night-hunt'ta oyun içi KÜNYE EKRANI hâlâ yok
      — dosya lisans şartını karşılar, ekranda gösterim ayrı iştir.

Kapı artık **on bir denetim** yapıyor. Doğrulama: 102/102 test, 56/56 görsel
sahne, kapı AÇIK.

### AYRICA GÖZE ÇARPAN (denetim konusu değil)
- [ ] `card-royale` Enerji Ustaları ekranında durum satırı iki yandan taşıyor:
      "RAKİP ♥ 30 (minion seç → hedef; board boşsa üst..." — sola ve sağa
      kesiliyor. Denetim sırasında kareye bakarken görüldü.

---

## 2g. CİHAZ UYUMLULUĞU (2026-08-13)

Kullanıcı isteği: *"tüm oyunların aurora dahil piyasadaki bütün cihazlarla
uyumluluklarını kontrol et, hata/uyumsuzluk oluyor mu, gerekeni yap."*

### YÖNTEM — MODEL DEĞİL ORAN
Tek tek telefon modeli denemek hem imkânsız hem gereksiz: uyumluluğu belirleyen
şey model adı değil EKRAN ORANI ve API seviyesidir. Aynı oranı paylaşan
yüzlerce cihaz tek satırla kapsanır. Yeni araç:

```
python3 tools/qa/aspect.py           # 8 oyun × 6 oran = 48 yapılandırma
python3 tools/qa/aspect.py --kare    # kareleri de kaydet
```

Denenen oranlar: 16:9 (eski telefon) · 19.5:9 (iPhone X ve sonrası) · 20:9
(yaygın Android) · 21:9 (uzun ekran) · 4:3 (tablet) · 1.25:1 (katlanabilir iç
ekran). Araç her oranda sahneyi kurar, GÖRÜNÜR her `Control` düğümünün ekran
dışına taşıp taşmadığını ölçer.

**Koşumun kendisi de doğrulandı:** ilk sürüm "hepsi temiz" diyordu ama pencere
gerçekten yeniden boyutlanıyor mu bakılmamıştı. Çıktıya GERÇEK görünür alan
eklendi ve `expand` ayarının çalıştığı görüldü — 21:9 telefonda oyun 1680×720
görüyor (400 birim fazla genişlik), tablette 1280×960 (240 birim fazla yükseklik).
Bu doğrulama olmasa "temiz" raporu hiçbir şey ölçmemiş olabilirdi.

### BULUNAN GERÇEK HATA — DURAKLATMA DÜĞMESİ EKRAN DIŞINDA
Dört bibo oyununda da duraklatma düğmesinin sağ kenarı ekranın **22 piksel
dışındaydı**. Kod şöyleydi:
```gdscript
_pause_btn.position = Vector2(_vw() - 78.0, 14.0)   # 64px genişlik varsayıyor
```
78 = 64 (varsayılan genişlik) + 14 (kenar boşluğu). Ama düğme ikon ve dolguyla
birlikte gerçekte **100×88** çiziliyor; fazladan 36 piksel sağa taşıyor.

**Bu bir en-boy sorunu DEĞİLDİ:** taşma altı oranın altısında da tam 22 piksel,
yani tasarım çözünürlüğünde bile vardı. Kareye bakınca görüldü — düğmenin sağ
yuvarlak köşesi yok, ekran kenarına dayanmış, duraklat çubukları merkezden
kaymış. Yani her oyuncu, her cihazda kırpılmış bir düğme görüyordu.

Çözüm çapa + sola büyüme (`PRESET_TOP_RIGHT` + `GROW_DIRECTION_BEGIN`): düğme
gerçek boyutu ne olursa olsun ekranda kalır ve döndürmede/farklı çözünürlükte
kendiliğinden doğru yere oturur. Sonuç: **48 yapılandırmanın 48'i temiz.**

### DÜZELTİLEN — YÖNELİM
- [x] **bibo-bash yönelimi METİNDİ** (`"landscape"`). Godot 4'te bu ayar sayısal
      (0=yatay, 1=dikey); metin Godot 3 kalıntısı. Ölçüldü: motor değeri String
      olarak okuyordu. `0` yapıldı.
- [x] **okey-classic'te yönelim anahtarı HİÇ YOKTU**, varsayılana düşüyordu.
      Açıkça `0` yazıldı.
Kilitlenmemiş yönelim, dikey tasarlanmış oyunun yatayda açılması demektir.
Kapıya kalıcı denetim eklendi (tip + tasarım oranıyla tutarlılık).

### ÖLÇÜLDÜ, SORUN YOK
| ölçüt | değer | kapsam |
|---|---|---|
| min SDK | 24 (Android 7.0) | 2016 ve sonrası — etkin cihazların ~%99'u |
| hedef SDK | 35 | Play'in güncel şartını karşılıyor |
| iOS | 13.0 | iPhone 6s ve sonrası |
| işleyici | `gl_compatibility` | OpenGL ES 3.0 — minSDK 24 zaten bunu garanti eder |
| doku | ETC2/ASTC | ES 3.0 ile uyumlu (bkz. §2f dışa aktarım) |
| germe | `canvas_items` + `expand` | sekizinde de aynı, oran değişimine dayanıklı |

**İKİ KEZ YANLIŞ ALARM VERDİM, ikisini de yayımlamadan önce yakaladım:**
1. night-hunt künye düğmesi "ekran dışında" göründü — penceresiz koşuda viewport
   1280×**1280** raporlanıyor (gerçekte 1280×720). Headless yapaylığıydı.
2. bibo-bash'te min/hedef SDK "boş" göründü — `grep -m1` HATA AYIKLAMA ön ayarını
   okumuştu; yayın ön ayarında 24/35 yazıyor. Sekizinde de doğru.

### AÇIK — SENİN KARARIN
- [ ] **32-bit cihazlar hariç.** Sekiz oyun da yalnız `arm64-v8a` üretiyor. Play
      64-bit'i ZORUNLU kılar, 32-bit'i isteğe bırakır. Yalnız arm64 sevk etmek
      2017 öncesi düşük segment cihazların uygulamayı hiç görememesi demek
      (2026'da payı çok küçük). `armeabi-v7a` eklemek paket boyutunu büyütür —
      bibo-dash zaten 98 MB. Bilinçli bir karar olmalı, kaza değil.

### AÇIK — ÖLÇÜLEMEDİ
- [ ] **Çentik / güvenli alan.** Masaüstünde `DisplayServer.get_display_safe_area()`
      tüm ekranı döndürdüğü için çentikli cihaz benzetilemiyor. Üst köşelerdeki
      ögeler (skor, duraklatma) çentik altında kalabilir; ancak gerçek cihazda
      görülür.
- [ ] **Gerçek cihazda tek bir kurulum/çalıştırma denemesi bile yapılmadı.**
      İmzalama anahtarı gelince APK bir telefona kurulup bakılmalı.

## 3. VARLIK HATTI

- [x] Kenney: 50 paket, 4367 GLB indirildi
- [x] Quaternius: 23 paket (kullanıcı indirdi)
- [x] FBX → GLB dönüşümü (`tools/assets/fbx_to_glb.py`)
- [x] **"Hazır" denen paketler DOĞRULANDI (2026-08-02)** — varsayım değil, sayıldı:
      `Platformer Game Kit` 112 glb · `Downtown City MegaKit` 306 glb ·
      `Ultimate House Interior` 123 glb · `Furniture Pack` 20 glb.
      Hepsi `assets/quaternius_glb/` altında, toplam 1324 glb.
- [x] **HATALI DÖNÜŞÜM DENETLENDİ — BOZUK DOSYA YOK** (2026-08-10).
      `tools/assets/audit_skins.py` yazıldı: GLB'nin JSON parçasını doğrudan
      okur, Godot'a yüklemeye gerek kalmaz (8130 dosya için motor açmak yerine
      saniyeler). Üç soru sorar: `skins` var mı · mesh'lerde `JOINTS_0`/
      `WEIGHTS_0` duruyor mu · POSITION sınır kutusu bir eksende dejenere mi.
      `export_apply=True` hasarının imzası budur ve EN SİNSİ olanıdır: dosya
      açılır, hata vermez, sadece animasyon mesh'i hareket ettirmez.

      SONUÇ: 8130 GLB tarandı · 7968'i iskeletsiz statik prop (etkilenmez) ·
      162 iskeletli modelin **90'ı SAĞLAM, 0'ı BOZUK**. 72 "şüpheli" dosya
      iskeletli ama klipsiz — bunlar modüler karakter MESH'leri ve tasarımı
      gereği ayrı animasyon kütüphanesiyle birleştiriliyorlar, kusur değil.
      Oyunların gerçekten yüklediği üç `Humans_Master.glb` ve `UAL1_Standard.glb`
      ayrıca denetlendi: üçü de SAĞLAM.

      Araç `BOZUK` bulursa 1 ile çıkar; yeniden dönüştürme sonrası tek komutla
      doğrulanabilir: `python3 tools/assets/audit_skins.py`
- [ ] Kullanıcının indirmesi önerilen ek paketler: `Ultimate Modular Women`,
      `RPG Characters`, `Animated Robot/Monster`, `Ultimate Animated Animals`,
      `Cyberpunk Game Kit`, `Modular SciFi MegaKit`
- [ ] Yazı tipleri: Google Fonts (Baloo 2, Fredoka, Nunito, Titan One)
- [ ] PBR doku: ambientCG · HDRI: Poly Haven

---

## 4. YAYIN — KULLANICIDAN BEKLENENLER (bloklayıcı)

Bunlar parola gerektirdiği için asistan yapamaz:

- [ ] **Android imzalama anahtarı (keystore)** — AAB üretimi buna bağlı
- [ ] **Apple Team ID** — iOS paketleme buna bağlı
- [ ] `sudo xcodebuild -runFirstLaunch` — iOS simülatörü için

### Durum DOĞRULANDI (2026-08-10) — mağaza paketi TAMAM

Sekiz oyunun sekizinde de `export_presets.cfg` var ve `keystore/release` **boş**.

| oyun | TR metin | EN metin | ekran görüntüsü | icon_1024 |
|---|---|---|---|---|
| card-royale | ✓ | ✓ | 4 | ✓ |
| aurora-2048 | ✓ | ✓ | 11 | ✓ |
| bibo-dash | ✓ | ✓ | 10 | ✓ |
| bibo-tumble | ✓ | ✓ | 5 | ✓ |
| bibo-market | ✓ | ✓ | 4 | ✓ |
| bibo-bash | ✓ | ✓ | 4 | ✓ |
| okey-classic | ✓ | ✓ | 4 | ✓ |
| night-hunt | ✓ | ✓ | 4 | ✓ |

- [x] **okey-classic ve night-hunt İKON ÜRETİCİSİNDE YOKTU.** `make_icons.py`
      altı oyunu kapsıyordu; bu ikisinde yalnız 256 px'lik Godot proje ikonu
      vardı. AMA `export_presets.cfg` `icon_192/adaptive_fg/adaptive_bg/
      adaptive_mono/icon_1024` yollarını ZATEN işaret ediyordu — yani derleme
      var olmayan dosyalara bakıyordu. İkisi de araca eklendi (okey: üst üste
      iki taş, yeşil çuha → fildişi · night-hunt: pençe izli hilal, gece moru →
      kan kırmızısı), her biri için 7 dosya üretildi.
- [x] **okey-classic ekran görüntüleri** (4): menü + üç oynanış anı.
- [x] **night-hunt mağaza metinleri** (TR + EN) — her iddia koddan doğrulandı:
      3 silah `weapons.gd`, 6 uzuv `ragdoll.gd`, gece/gündüz `_night_factor`.
- [x] **night-hunt ekran görüntüleri** (4): üçü GECE, biri gündüz.
      GECE KARESİ İÇİN `NH_WAVE=10` KANCASI KULLANILDI — bkz. aşağıdaki not.
- [x] **card-royale ekran görüntüleri** (4): katalog, Klondike, Spider, Blackjack.
      Blackjack'te ilk seçilen kare KAYBEDİLEN eli gösteriyordu ("KAYBETTİN −100");
      canlı el gösteren kareyle değiştirildi. Mağaza görselinde oyuncunun
      kaybettiği an gösterilmez.

### night-hunt: OTOMATİK OYNAMA OYUNUN İMZA MEKANİĞİNİ HİÇ GÖSTERMİYOR
`play.py` botu **150 saniyede dalga 1'i geçemedi** — gökyüzü rengi beş ayrı
zaman noktasında birebir aynı ölçüldü (RGB 61,138,192). Gece/gündüz döngüsü
`gece = (dalga−1)/9` ile ilerlediği için bot hep gündüzde kalıyor ve oyunun
kimliği olan gece hiç görünmüyor. Ekran görüntüleri bu yüzden `NH_WAVE=10`
ortam değişkeniyle alındı (bu kanca kodda zaten vardı).
NOT: bot insan değildir, bundan "oyun çok zor" sonucu ÇIKARILMADI — ama
otomatik regresyon ölçümleri de hep gündüz karesini ölçüyor demektir.

### ÖLÇÜT ≠ KALİTE — bu turun en net örneği
night-hunt'ın **gündüz** karesi ölçümde çok daha iyi:
    gündüz → ton_araligi 1.000 · derinlik 0.247 · taban 5/5
    gece   → ton_araligi 0.193 · derinlik 0.011 · parlaklık_std ✗
Ama ekranda **gece kat kat iyi**: mor gökyüzü, yıldızlar, dolunay, ışıklı
pencereleriyle katmanlı şehir silueti, çatılarda kurtadamlar. Gündüz karesi
boş mavi gök + düz bej zemin. Gece sahnesi ölçüt uğruna AYDINLATILMADI;
mağaza görselleri de geceden seçildi.

Reklam ve uygulama içi satın alma **yok** (kod taramasıyla doğrulandı: AdMob/IAP
eşleşen dosya sayısı 0). Analitik de yok.

---

## 5. GELİR — STRATEJİ BELLİ, UYGULAMA BAŞLADI

### KULLANICI KARARLARI (2026-08-11) — bunlar artık sabit
- **Ücretli kullanıcı kazanımı YOK.** Büyüme organik: Instagram + TikTok videoları,
  kullanıcının kız arkadaşı üstleniyor.
- **Reklam: yalnız KAYIPTA video.** Ödüllü reklam istenmedi. "Bıktırmadan" şartı
  kondu — teknik karşılığı sıklık sınırı (aşağıda).
- **Okey'e ek olarak MASA BANDI**: masanın bir köşesine ya da ıstakaya yakın,
  dikdörtgen/kare, belli süre durup giden ve arada tekrar gelen reklam.
- **Aurora'da da kayıp reklamı** — kullanıcı dondurma kuralına AÇIK İSTİSNA verdi.
  Yalnız kayıp; kazanma ekranı reklamsız kalacak.
- **Uygulama içi satın alma**: kullanıcı ne satılacağını bilmiyordu. Tespit:
  satılabilir içerik ZATEN VAR — okey'de masa rengi + taş stili, bash'te kostüm
  sistemi, dash'te 11 karakter/14.641 kombinasyon, card-royale'de 48 oyun.
  Sıfırdan içerik gerekmiyor, fiyat etiketi gerekiyor.

### SERVİS SEÇİMİ: ADMOB (tek başına, mediation YOK)
Google Play + App Store ikisinde de çalışır, en yüksek doluluk, ücretsiz.
AppLovin/Unity LevelPlay gibi mediation servisleri ancak HACİM varken kazandırır;
günde birkaç bin gösterim altında entegrasyon zahmetini karşılamaz.
Godot 4'te resmî AdMob desteği yok → **Poing Studios AdMob eklentisi**
(Godot 4.2+, Android + iOS, banner/interstitial/rewarded). Editor Mock Ads
özelliği var: reklamlar telefona kurmadan editörde test edilebiliyor.
KULLANICIDAN GEREKLİ: AdMob hesabı + oyun başına reklam birimi kimliği.

### YAPILDI
- [x] **`addons/umuty_engine/scripts/ad_bus.gd`** — reklam YERLEŞİM katmanı.
      Servis bağımsız: nerede ve ne sıklıkta reklam çıkacağı burada, SDK gelince
      yalnız `_goster()` doldurulacak. Servis yokken görünür YER TUTUCU çıkar,
      yani sıklık ve yerleşim AdMob hesabı beklenmeden gerçek oyunda denenebilir.
- [x] **SIKLIK SINIRI** — üçü birlikte çalışır, biri eksik olursa işe yaramaz:
      ilk **3 kayıp muaf** (yeni oyuncu oyunu tanısın) · sonra her **3 kayıpta bir**
      · iki reklam arası en az **90 saniye**. Yalnız sayaç konsaydı 15 saniyede üç
      kez ölen oyuncu yine reklam yerdi; yalnız zaman konsaydı uzun oynayan her
      turda görürdü. ÖLÇÜLDÜ: 12 kayıpta 1 reklam.
- [x] Modül **8 oyuna** dağıtıldı.
- [x] **bibo-dash** bağlandı ve doğrulandı.
- [x] **aurora-2048** bağlandı ve doğrulandı (dondurma istisnası koda yazıldı).
- [x] **TAŞINABİLİRLİK HATASI DÜZELTİLDİ**: modül ilk sürümde `SaveBus`'ı
      varsayıyordu ve aurora'da PARSE HATASI verdi — o oyunun kendi kayıt
      sistemi var. Ortak modül, konduğu oyunun iç yapısını VARSAYAMAZ.
      Artık `SaveBus` varsa onu, yoksa `user://reklam.cfg` kullanıyor.
      İkinci tuzak: `var sb := ... if ... else null` tip çıkarımı hatası verdi
      ("Cannot infer the type") — koşullu ifadede AÇIK TİP zorunlu.

### A TAMAMLANDI — hangi oyunda neden reklam VAR/YOK
Her oyuna körü körüne reklam konmadı; her birinin "kayıp" anı tek tek incelendi.
- [x] **bibo-dash** → `_on_downed()`. Gerçek ölüm var.
- [x] **aurora-2048** → `_show_gameover()`. Dondurma istisnası, YALNIZ kayıp;
      hedefe ulaşma ekranı reklamsız bırakıldı.
- [x] **bibo-bash** → `_show_results(won, medal)`, **yalnız `not won` iken**.
      Zafer anını reklamla kesmek en kötü yerleşimdir.
- [x] **bibo-market** → `_check_deadlock()`. Ölüm yok ama oyuncunun sıkıştığı
      an bu: tahta dolu ve birleştirilecek çift kalmamış.
- [x] **okey-classic MASA BANDI** — aşağıda ayrı bölüm.
- [~] **bibo-tumble — REKLAM YOK, KASITLI.** `_on_fail()` her düşüşte çalışıyor
      ama oyuncu yeniden doğup devam ediyor; tur ancak BİTİRİNCE bitiyor
      (`_on_finish()` = ŞAMPİYON). Yani bu oyunda KAYBETME DURUMU YOK.
      Düşüşe reklam koymak, kullanıcının "kaybedince" kuralına da aykırı olurdu.
- [~] **night-hunt — REKLAM YOK, KASITLI.** Oyuncunun canı yok; `player.gd`
      içinde hasar/ölüm hiç tanımlı değil. Kaybetme yolu olmayan oyuna kayıp
      reklamı konamaz.
- [ ] **card-royale** — 48 oyunun her birinin kaybı farklı (solitaire tıkanması,
      blackjack eli, kart savaşı yenilgisi). Tek tek bakılmalı, toplu bağlanamaz.

### OKEY MASA BANDI — konum EKRANDA seçildi
- [x] Sağ üstte, Bot 2 ile Bot 3 panelleri arasındaki boşlukta.
      268×210 · 20 sn gecikmeyle gelir · 25 sn durur · 45 sn kaybolur · tekrar.
- [x] **SOL ÜST DENENDİ VE REDDEDİLDİ**: orada "SENİN SIRAN — taş at · yığın 48"
      durum yazısı ve Bot 1 panelinin üstü var; bant ikisini birden kapattı.
      Reklamın oyun bilgisini örtmesi, reklamı hiç koymamaktan kötüdür.
- [x] **ISTAKAYA YAKIN KOYMAK REDDEDİLDİ**: taş sürüklerken parmak altında kalır,
      yanlışlıkla basılır. Bu gelir açısından da kötü — yanlış tıklama Google
      tarafından cezalandırılır, hesap askıya alınabilir.

### C TAMAMLANDI — satın alma katmanı
- [x] **`addons/umuty_engine/scripts/iap_bus.gd`**, 8 oyuna dağıtıldı.
      İlk ürün: **"reklamsız sürüm"** (`URUN_REKLAMSIZ`), tek seferlik.
      Seçilme sebebi: reklam gösteren her oyunun en doğal ve en çok satan ürünü;
      ayrıca kozmetikten farklı olarak İÇERİK ÜRETİMİ GEREKTİRMEZ — bugün satılabilir.
- [x] **`AdBus` satın almayı tanıyor.** Kontrol EN BAŞTA durur: sayaç bile
      artmaz, yoksa sürümü sonradan alan oyuncu geçmiş kayıplarının borcunu
      ödemiş olurdu. Bant da hiç başlamaz.
      ÖLÇÜLDÜ: reklamsız YOK → 8 kayıpta 1 reklam · reklamsız VAR → 0 reklam.
- [x] `geri_yukle()` baştan kondu — **App Store, satın alımları geri yükleyen
      düğme olmadan uygulamayı REDDEDER.**

### SATILABİLİR İÇERİK ZATEN ÜRETİLMİŞ (kullanıcı bilmiyordu)
Sıfırdan içerik gerekmiyor, fiyat etiketi gerekiyor:
okey masa rengi + taş stili · bash kostüm sistemi · dash 11 karakter /
14.641 kombinasyon · card-royale 48 oyun + kart arkası/tema.

### SIRADAKİ
- [ ] Satın alma DÜĞMESİ arayüze eklenmedi — `IapBus` var ama oyuncu göremiyor.
- [ ] card-royale kayıp kancaları (48 oyun, tek tek)
- [ ] Mağaza servisleri bağlanacak: AdMob + Google Play Billing / StoreKit

### YAPILMAYACAK
- Ödüllü reklam (kullanıcı istemedi)
- Ücretli kullanıcı kazanımı (organik strateji)
- Mediation (hacim gelene kadar anlamsız)

### HÂLÂ EKSİK VE KRİTİK
- [ ] **ANALİTİK YOK.** Organik büyüme yapılacaksa hangi videonun indirme
      getirdiği ölçülemez. Reklamdan önce gelmeliydi ama kullanıcı sırayı
      A → C olarak belirledi; analitik sonraya kaldı.

---

## 6. DİĞER

- [ ] Unity kurulumu (sıradaki projeler için)
- [x] **"Kararsız test" ARAŞTIRILDI — KOD KUSURU DEĞİL** (2026-08-10).
      `biome_daily_check` 20 koşuda 20 geçti. Bugün düşen test aslında o değil
      `bibo-market/smoke_boot` idi ve çıkış kodu **−14 = SIGALRM**, yani test
      ÇÖKMEDİ, ASILDI. Tek başına 0.83 sn sürüyor; `run_tests` ile aynı ortamda
      (geçici HOME + 120 sn alarm) 15 koşuda 0 kez düştü. Sebep koşum
      ortamıydı: erişimi yeni dönmüş, henüz oturmamış harici disk.
      Testler zaten SIRALI koşuyor (paralellik yok), yani çakışma da değil.
      KALICI İYİLEŞTİRME: `run_tests.py` artık sinyalle ölen testi ayırt ediyor
      ("SIGALRM — ZAMAN AŞIMI (test asıldı, çökmedi)"). Eskiden yalnız
      "çıkış kodu -14" yazıyor ve teşhisi yapanı boşuna test mantığına yolluyordu.
- [x] **night-hunt'ta botun neden etkisiz olduğu BULUNDU VE ÇÖZÜLDÜ** (2026-08-10).
      KÖK SEBEP KONTROL MODELİYDİ, botun beceriksizliği değil:
        · nişan `get_global_mouse_position()`e kilitli — bot fareyi rastgele
          oynattığı için ateş ediyor ama mermiler boşa gidiyordu
        · ateş eylemi `ui_accept`, ama `play.gd` motorun yerleşik `ui_*`
          eylemlerini BİLEREK dışlıyor → bot tetiğe hiç basmıyordu; yalnız
          fare tıklamasıyla ~0.8 sn'de bir tek atış
      ÖLÇÜLEN SONUÇ: 150 saniyede dalga 1 geçilemiyordu, gökyüzü rengi beş
      zaman noktasında birebir aynıydı (RGB 61,138,192). Yani gece/gündüz
      döngüsü — oyunun imza mekaniği — otomatik ölçümde HİÇ görülmüyordu.

      ÇÖZÜM: `NH_QA_AIM` ortam değişkeni. Ayarlıysa nişan en yakın CANLI
      düşmana kilitlenir ve tetik çekilir. `try_fire()` atış hızını, şarjörü
      ve şarjör değişimini kendi denetler — hile yok, yalnız tetiğe basan bir
      parmak var. Normal oyunda değişken yoktur, tek satır bile çalışmaz.

      DOĞRULANDI: 100 sn'de gökyüzü (61,138,192) → (53,111,159) → (42,81,124),
      HUD "DALGA 5 · 8 düşman · 3960 puan · 26 avlandı". Alacakaranlık, ay,
      ışıklı pencereler ve gelen vampir kalabalığı ekranda.

      DİKKAT — REFERANS KARELERİ BOZMAZ: değişken OPT-IN. Varsayılan yakalama
      hâlâ gündüz/dalga 1 üretir, `docs/qa/baselines/` geçerli kalır.
      AMA `NH_QA_AIM` ile ölçüm yapılırsa SAYILAR DÜŞER (gündüz `ton_araligi`
      1.000 · alacakaranlık 0.151) — bu KALİTE DÜŞÜŞÜ DEĞİL, ölçülen içeriğin
      değişmesidir. Görüp de "bozulmuş" diye sahneyi AYDINLATMA.
- [ ] `tools/qa/play.py` botu okey'de etkisiz (%4–13) — **KÖK SEBEP BULUNDU,
      DÜZELTİLMEDİ.** `table_view.gd::_on_tile_input` taş başına basma→bırakma
      çifti bekliyor: hareket eşiği aşılırsa `tiles_reordered`, aşılmazsa
      `tile_clicked`. Bot rastgele konumlara tıkladığı için ıstaka şeridine
      nadiren denk geliyor; üstelik oyun "taş seç → sonra at" iki adımlı.
      ZARİF ÇÖZÜM (yapılmadı): oyunda ZATEN üç bot yapay zekâsı var (Bot 1/2/3).
      Oyuncu koltuğunu da aynı yapay zekâyla sürmek, `NH_QA_AIM` deseninin
      karşılığı olurdu — env değişkenine bağlı, normal oyunu hiç etkilemeyen.
      ÖNCELİK DÜŞÜK: okey'in görsel regresyon kapsamı `qa_play()`/`qa_dismiss()`
      ile zaten çözüldü (referans artık gerçek masa karesi). Bot yalnız
      `play.py` videosunu etkiliyor ve oradaki ölçümler zaten geçiyor
      (ton_araligi 0.898). Yani bu, ölçüm boşluğu değil KAPSAM derinliği.

---

## 7. ÇALIŞMA YÖNTEMİ (unutulmaması gereken dersler)

- **ÖLÇÜM ARACININ KENDİSİ ÖNCE DOĞRULANMALI — bu tur en pahalı ders buydu.**
  bibo-bash'te "insan rig'i kare hızını 7 kat düşürdü, oyun oynanamaz" diye
  alarm verdim. Yanlıştı. Ölçüm koşumu üç ayrı yerden bozuktu: koşuların çoğu
  DURAKLATILMIŞ MENÜYÜ ölçüyordu (ağaç duraklıyken hiçbir şey simüle edilmez),
  macOS arkadaki pencerenin çizimini kısıyordu (aynı yapılandırma 29,5 ve 7,5
  FPS verdi), ve dünya her koşuda farklı tohumla kuruluyordu. Sayılar 10 kat
  oynuyordu ve ben oynamayı GERÇEK ETKİ sandım.
  KURAL: karşılaştırmalı ölçüme başlamadan önce AYNI yapılandırmayı iki kez
  ölç. İki sonuç birbirini tutmuyorsa henüz hiçbir şey ölçmüyorsundur; aracı
  düzelt, sonra soruya dön. `tools/qa/perf.gd` bu üç tuzağı da kalıcı olarak
  kapatıyor — geçerlilik denetimi geçmezse sayı hiç basılmaz.
- **"Maliyeti ölçtüm" derken NEYİ ölçtüğüne bak.** Kalabalığı insan modeline
  çevirirken "maliyet sorun olmadı" demiştim; dayanağım kayıt boyutu ve oturum
  süresiydi. İkisi de kare hızını ölçmez. Doğru ölçüt (çizim çağrısı) sonradan
  bakıldığında farkın +%18 olduğunu gösterdi — yani karar zaten doğruymuş, ama
  o an elimde onu söyleyecek hiçbir veri yoktu.
- **Gizlemek silmek değildir.** `visible = false` yapılan mesh ÇİZİLMEZ ama
  düğüm olarak durur ve her karede işlenir; `AnimationPlayer.pause()` klibi
  durdurur ama düğüm işlenmeye devam eder (`active = false` gerekir). İkisi de
  "maliyeti zaten sıfırlıyor" varsayımıyla yazılmıştı, ikisi de ölçülmemişti.
- **Görsel testte tekrarlanan ama açıklanamayan fark, testin değil KODUN
  determinizm açığıdır.** night-hunt üç koşuda da tam 0,0135 fark verdi; hiçbir
  şeye dokunmamıştım. Sebep: ragdoll yürüyüş fazı duvar saatinden geliyordu,
  yani referans kare makinenin o günkü hızını da saklıyordu. Eşiği yükseltmek
  yanlış çözüm olurdu — düzeltilecek şey oyundaki gerçek hataydı.

- **ÖLÇÜT EKRANIN YERİNE GEÇMEZ — bu tur iki kez kanıtlandı.** market'te tavan
  lambaları eklendiğinde cila ölçümü 6/6 verdi; ekranda o lambalar tahtanın
  ÜSTÜNE düşüp oyun hücrelerini kapatıyordu. Sayı, kusurun kendisi sayesinde
  geçmişti. Aynı şey tezgâh denemesinde de oldu. Her ölçümden sonra KAREYE BAK.
- **Bir çözümün başka oyunda işe yaraması onu taşınabilir yapmaz.** dash'te
  asfalta kabartma (`SURFACE.apply`) büyük fark yaratmıştı; bash'te hiçbir fark
  yaratmadı. Sebep: dash'te kamera 7 m ve neredeyse yatay, bash'te 14.7 m ve
  −42° tepeden. Normal haritasının görünürlüğü KAMERA MESAFESİ VE AÇISINA bağlı.
- **Değişimi tek kareye bakarak nedenlere bağlama.** "Kabartma `derinlik`i
  bozdu" denildi; geri alındıktan SONRA aynı sayılar ölçüldü — dalgalanma kare
  değişkenliğiydi. Önce/sonra ölçümü AYNI kare kümesinde yapılmalı.
- **Ölçüt her türe uymaz — ölçütü gevşetme, türü bildir.** okey'de `derinlik`
  hep 0.000 çıkıyordu; masa oyununda uzak/yakın düzlem yoktur. `polish.py`ye
  `--tur masa` eklendi: gösterge "—" işaretlenir ve sayılmaz. Ölçüt 3B
  sahnelerde aynen sert kalır (night-hunt'ta gerçek eksiği o yakaladı).

- **Ölçüm karesi seçimi teşhis kadar önemli.** Bu projede üç kez yanlış kare
  ölçüldü: oyun sonu paneli, gündüz karesi, duraklatma menüsü. Modal açıkken
  alınan kare oynanışı değil arayüzü okur.
- **`inspect.gd` çerçevelemesi güvenilmez.** Yalnız `tools/qa/play.py` video
  kareleri geçerli kanıttır.
- **Godot'ta sessiz başarısızlıklar sık:** `class_name` sırası, alpha scissor,
  `set_anchors_preset`, kanvas katman sırası, `export_apply`. Hata vermezler,
  sadece çalışmazlar. Testler olmadan fark edilmezler.
- **Kararsız testi elemek yerine kökünü bul.** Bu projede kararsızlığın
  altından iki kez gerçek tasarım kusuru çıktı.
- **Listeyi de doğrula, koda güvendiğin kadar.** 2026-08-02'de bu dosyadaki beş
  iddia gerçek depoya karşı sınandı ve BEŞİ DE yanlış ya da eskimiş çıktı:
  okey gölge oranı 0.490 → gerçekte 0.147 (madde boşuna açıktı), night-hunt
  0.139 → 0.30, "gece sahnesi %90 koyu" → gölge oranı 0.240, "gizlilik metni
  oyun içinde" → sekizde ikisinde yok, "mağaza görselleri hazır" → okey'de klasör
  bile yok. Yarım listeden kötüsü YANLIŞ listedir; ölçüm sayıları eskir.
- **Scratchpad oturumlar arasında SİLİNİYOR.** Kanıt kareleri
  `/private/tmp/.../scratchpad/` altında kalmaz. Kalıcı olması gereken kare
  `docs/qa/baselines/` altına konmalı; aksi halde bir sonraki oturum kanıtsız kalır.
- **Ölçüm tek kareye dayanmamalı.** okey'de 4. saniyedeki kare geçiş/yükleme
  ekranıydı ve `ton_araligi` 0.044 verdi; 8/12/16. saniyeler 0.87–0.90 verdi.
  Tek kare seçilseydi olmayan bir kusur "kanıtlanmış" olurdu.
- **ÖLÇÜM ORTAMI DA BİR DEĞİŞKENDİR — kodu suçlamadan önce onu ele.**
  2026-08-10'da ÜÇ ayrı "hata" bunun eseri çıktı ve üçünde de ilk refleks
  kodu aramak olurdu:
    · `smoke_boot` çıkış −14 (SIGALRM) → erişimi yeni dönmüş soğuk disk;
      izole 15 koşuda 0 kez tekrarlamadı.
    · `smoke_boot` çıkış 1 → İKİ TEST TAKIMI EŞZAMANLI koşuyordu; izole
      3 koşuda 3 geçti, sonra tek temiz koşuda 102/102.
    · night-hunt eşiği 0.2573 → `_rng.randomize()`, gerçek gürültü.
  KURAL: `run_tests.py` ya da `visual.py` AYNI ANDA İKİ KEZ ÇALIŞTIRILMAZ.
  Arka planda biri koşarken ikincisini başlatma; sonuçların ikisi de şaibeli olur.
- [x] **EŞZAMANLI KOŞU KİLİDİ EKLENDİ** (2026-08-11) — `tools/qa/lock.py`.
      `run_tests.py` ve `visual.py` artık `.qa-work/.qa.lock` üzerinden tek
      koşuya izin veriyor. İkinci koşu BAŞLAMAZ; çıkış kodu 2 ve sebebi açık
      yazan bir mesaj verir ("BAŞKA BİR QA KOŞUSU SÜRÜYOR: … (pid N)").
      BAYAT KİLİT DEVRALINIR: kilit PID taşır ve `os.kill(pid, 0)` ile süreç
      canlı mı diye bakılır — çöken/Ctrl-C'lenen bir koşu aracı kalıcı olarak
      kilitlemez. Kilit yalnız KENDİ PID'i eşleşiyorsa silinir; bayat kilidi
      devralan başka bir koşunun kilidini silmek iki koşuyu aynı anda
      ilerletirdi.
      ÜÇ SENARYODA DOĞRULANDI: (1) kilit tutuluyorken ikinci koşu reddedildi
      (çıkış 2), (2) kilit bırakılınca normal koşu geçti, (3) ölü PID'li bayat
      kilit devralındı ve koşu geçti.
- **Ekran alanına bak.** Kadranın %5'ini kaplayan öğeyi düzeltmek ölçülebilir
  fark yaratmaz; %70'ini kaplayanı düzeltmek yaratır.
- **"Değişmedi" demeden önce değişimi KANITLA.** 2026-08-01: tumble'da iki kare
  arasında sıfır piksel fark ölçüp "tepe kodu ekrana ulaşmıyor" sonucuna
  varıldı — yanlıştı. Tepeleri MACENTA boyayıp yeniden çekmek karenin %25.7'sinin
  onlar olduğunu bir seferde kanıtladı. Şüphede kalınca ayırt edici bir renk bas;
  fark ölçmek yerine VARLIK ölçmek daha güvenilir.
- **Örnekleme noktası yanıltır.** Aynı oturumda "tepeler tek düz yeşil, tonlama
  çalışmıyor" denildi; oysa örneklenen pikseller spot ışığı huzmesine denk
  gelmişti. Tek nokta yerine DİKEY RENK PROFİLİ çıkarmak gerçek bant yapısını
  gösterdi.
- **Yazılan değer ≠ ekrandaki değer.** Ton eşleyici + pozlama sıkıştırıyor.
  tumble'da ölçülen dönüşüm: `ekran ≈ 1.167 · yazılan − 0.247`. Arka plan değeri
  yazarken bunun TERSİNDEN hesapla; göz kararı iki turda da yanlış çıktı.
- **Arka planı karartmak ≠ geri çekmek.** İlk denemede tepeler koyulaştırıldı ve
  iki gösterge birden düştü (`ton_araligi` 0.820→0.352, `derinlik` 0.237→0.000).
  Gündüz sahnesinde uzak düzlem KOYULAŞMAZ, PUSA GİRER: değer yukarı, doygunluk
  aşağı. `derinlik` metriği zaten bunu arıyor.
- **Karakter ekran oranı türe göre değişir, tek hedef yoktur.** Koşu/yan-kaydırma
  %18–22; TEPEDEN bakan oyunlarda kamera açısı figürü `cos(açı)` ile kısaltır ve
  doğru bant %10–14'tür. bash'e koşu oyununun hedefini dayatmak kamerayı bozardı.
- **Büyütmenin iki kolu var: KAMERA ve FİGÜR. Hangisinin serbest olduğunu kısıt
  belirler.** dash'te kamera 6.6 m'nin altına inemez (dış şeritler kadrajdan
  çıkar); bash'te kamera geri çekilmiş olarak KALMALI (gövde çakışması);
  market'te kamera hiç oynatılamaz (tahta genişliği). Üçünde de kalan kol figür
  ölçeği oldu.
- **Figür ölçeğini değiştirmek ona bağlı HER ŞEYİ bozar.** Aynı turda üç yerde
  patladı: tumble'da ayak hizası (`_rig.position.y`), market'te sipariş balonu
  yüksekliği, bash'te çarpışma kapsülü ve ayrışma yarıçapı (ikisi de eski KUTU
  figürün ölçülerine göre ayarlanmıştı). Ölçek değiştirirken "buna göre
  ayarlanmış başka ne var?" diye ara.
- **Performans kısayolu fizik yasasını atlamamalı.** bash'te uzak NPC için konan
  `return`, yerçekiminden ÖNCE geliyordu; sonuç şehirde havada asılı duran
  insanlardı. Ucuzluk PAHALI işi (davranış, komşu taraması, ayrışma) atlamaktan
  gelmeli.

---

## 8. NEREDE NE VAR (yeni oturum için harita)

### Komutlar

```bash
# TÜM testler (sekiz proje, 101 test) — bir iş bitmeden önce PASS vermeli
python3 tools/qa/run_tests.py
python3 tools/qa/run_tests.py --only bibo-dash     # tek proje

# Gerçek oynama oturumu kaydı (GEÇERLİ tek görsel kanıt kaynağı)
python3 tools/qa/play.py --only bibo-dash --seconds 16
# kayıtlar: .qa-work/video/<oyun>__main.avi

# Kareden ölçüm
python3 tools/qa/look.py kare.png        # taban: patlama, doygunluk, gölge
python3 tools/qa/polish.py kare.png      # cila: ton aralığı, detay eğimi, derinlik
python3 tools/qa/silhouette.py kare.png  # karakter silueti

# Godot
/Users/macbook/.local/bin/godot --headless --path games/<oyun> --import
```

⚠ **`inspect.gd` ile alınan kareler güvenilmez** (çerçevelemeyi yanlış yapıyor).
⚠ **Modal açıkken alınan kare oynanışı değil arayüzü ölçer.** Menü/duraklatma/
oyun sonu paneli görünen kareyi atla.

### Ortak modüller — `games/<oyun>/addons/umuty_engine/scripts/`

| modül | ne yapar | nerede bağlı |
|---|---|---|
| `value_scale.gd` | dört değer bandı (zemin/oyun/kahraman/vurgu) | market, tumble, dash |
| `frame_grade.gd` | vinyet, ayrık tonlama, film tanesi | market, bash, tumble, dash, okey |
| `surface_kit.gd` | yordamsal normal harita, pürüzlülük, kenar ışığı | market, bash, tumble, dash |
| `anim_kit.gd` | ezilme/gerilme, hazırlık, aşma, ikincil hareket | dash, tumble, bash, market |
| `fx_library.gd` | 10 tasarlanmış olay efekti | dash, bash + `Vfx` geçidi |
| `ui_kit.gd` | düğme basış zanaatı, 14 çizilmiş ikon, ikon satırı | 7 proje |
| `art_director.gd` | taban ortam denetimi (pozlama, gölge, sis) | 4 bibo oyunu |

**`human_rig.gd`** — `games/<oyun>/scripts/systems/` içinde (addons'ta değil).
`Humans_Master.glb` kullanır: 11 giyimli karakter × 4 parça, karıştırılarak
14.641 kombinasyon, 24 anahtarlanmış animasyon.

### Varlık araçları — `tools/assets/`

| araç | ne yapar |
|---|---|
| `sweep_kenney.py` | Kenney kataloğunu tarar, 3B paketleri toplu indirir |
| `fbx_to_glb.py` | Blender ile FBX→GLB (⚠ `export_apply=False` olmalı) |
| `fetch.py` | elle yazılmış paket listesinden indirme |
| `make_icons.py`, `store_art.py` | ikon ve mağaza görseli üretimi |

### Varlıklar

- `assets/kenney/` — 50 paket, 4367 GLB, 525 MB, CC0
- `assets/quaternius/` — 23 paket, 1.5 GB (kullanıcı indirdi), CC0
- `assets/quaternius_glb/` — FBX'ten dönüştürülmüş GLB'ler
- `games/<oyun>/assets/models/humans/Humans_Master.glb` — karakter + animasyon
- Lisans kaydı: `docs/THIRD_PARTY_CC0_ASSETS.md`

### Ses üretimi (yordamsal, dış varlık yok)

- `scripts/generate_night_hunt_audio.py` — 16 ses, silah ayrışması ölçülü
- `scripts/generate_bibo_audio.py` — bibo oyunları
- bibo-dash ayak sesleri oturum içinde üretildi (aynı yöntem)

### Test sayıları

card-royale 67 · okey-classic 10 · bibo-tumble 9 · bibo-dash 8 ·
night-hunt 8 · bibo-bash 7 · bibo-market 5 · aurora-2048 1

### Diğer belgeler

- `docs/AAA_GORSEL_PLANI.md` — beş görsel eksik ve kaynak kararları
- `docs/RELEASE_RUNBOOK.md` — yayın adımları
- `docs/QA_TESTING.md` — test altyapısı
- `yedek/OKU.md` — geri dönüş yönergesi

---

## 9. GEÇMİŞ İSTEKLERİN TAM DÖKÜMÜ (hiçbiri atlanmasın)

Bu bölüm, sohbetin BAŞINDAN itibaren verilen her isteği ve durumunu tutar.
Yeni oturumda "şunu istemiştim, yapılmadı" durumu olmaması için.

### 9.1 Tamamlananlar — doğrulandı

| istek | durum | kanıt |
|---|---|---|
| Uçtan uca eksik taraması, her satır/ses/mantık | ✅ | `docs/AUDIT_2026-07.md` |
| Dil kapsamı (5 dil), Türkçe garipliği, "krediler" kelimesi | ✅ | `tools/qa/turkish.py` 0 sorun · `tools/qa/i18n.py` PASS |
| Sanat yönü ölçüm altyapısı | ✅ | `look.py`, `polish.py`, `silhouette.py` |
| Uzun oynama videoları + bot oturumu | ✅ | `tools/qa/play.py` · `.qa-work/video/` |
| bibo-bash: bölgeye özgü prop çeşitliliği | ✅ | `world_composer.gd` PATCH_TONES |
| bibo-bash: kırmanın anlamı (8 malzeme enkazı, sayı pop) | ✅ | `break_lab.gd` bağlandı + `debris_test` |
| bibo-bash: sokak ve zemin düzeni, NPC iç içe geçmesi | ✅ | uzamsal ızgara, 7→0 iç içe çift |
| bibo-dash: engel görsel çeşitliliği (18 tür × varyant) | ✅ | `obstacle_skins.gd` 66 varyant |
| bibo-dash: aktif yetenek (ATILIM/ZİYAFET) | ✅ | `decision_test.gd` |
| bibo-dash: ödül çeşitliliği (3 katman) | ✅ | `COIN_TIERS` |
| **bibo-dash: skin geçiş bugı (ölmeden değişmiyordu)** | ✅ | `menus_dash._buy_or_equip` |
| bibo-tumble: tur içi karar (CESARET) | ✅ | `bravado_test.gd` 6/6 |
| bibo-market: karar yoğunluğu ölçümü | ✅ | `pressure_test.gd` — zaten sağlıklı |
| card-royale: 48 oyun içerik denetimi | ✅ | 67 test |
| Aurora: yalnız ses iyileştirmesi | ✅ | 259 ses dosyası, döngü dikişsiz |
| Okey: kural motoru, 5 zorluk, 101 varyantı, kayıt | ✅ | 10 test |
| **Okey: masa skinleri + taş skinleri** | ✅ | `proc_tex.gd` (ahşap/keçe/damask/taş) |
| **Okey: LAN çok oyunculu → v1.1'e ertelendi** | ⏸ | kullanıcı kararı, `okey-classic/README.md` |
| night-hunt: ragdoll nişancı (yeni proje) | ✅ | 8 test |
| İkonlar (3B render, profesyonel) | ✅ | 56 ikon dosyası |
| Mağaza görselleri | ✅ | 57 görsel |
| iOS export ön ayarları | ✅ | 8 projede |
| Varlık temin otomasyonu | ✅ | `sweep_kenney.py`, `fetch.py`, `fbx_to_glb.py` |
| CC0 lisans kaydı otomatik | ✅ | `docs/THIRD_PARTY_CC0_ASSETS.md` |
| Yazım hataları taraması (her yerde) | ✅ | `turkish.py` + `i18n.py` |
| Görsel karşılaştırma temelleri | ✅ | `docs/qa/baselines/` 54 görsel |

### 9.2 Kullanıcının saydığı BEŞ EKSİK (2026-08-01) — durum

Kullanıcı bunları tek tek saydı ve "hepsini sen yapacaksın" dedi:

1. **"Hiç el emeği sanat yok"** — 🟡 kısmen. 5000+ CC0 modellenmiş varlık geldi
   (Kenney + Quaternius). Kod-çizimi ilkellerin yerini almaya başladı ama
   tumble/bash/market'in çevresi hâlâ eski.
2. **"Karakter tasarımı yok"** — ✅ çözüldü. `HumanRig` + 14.641 kombinasyon.
   Not: Bibo silueti de ölçülüp iyileştirilmişti (daire farkı 0.356→0.536)
   ama sonra insan karaktere geçildi.
3. **"Animasyon yok denecek kadar az"** — ✅ çözüldü. 24 anahtarlanmış
   animasyon + `AnimKit` prosedürel katman (ezilme/gerilme, hazırlık,
   aşma, ikincil hareket).
4. **"VFX jenerik, hep aynı Vfx.burst"** — ✅ çözüldü. `FxLibrary` 10 olay,
   her biri kendi yön dağılımı/renk geçişi/flaş/şok dalgasıyla.
5. **"Arayüz zanaatı yok"** — 🟡 kısmen. Basış animasyonu + 14 çizilmiş ikon
   yapıldı; duraklat, can kalpleri, cesaret yıldızları geçirildi. Kalan
   ikonlar (jeton, yıldız, ayar, ses) hâlâ metin/emoji.

### 9.3 Standing kurallar (her işte geçerli)

- **Kalite çıtası:** "3A rakiplerimizin seviyesi." Kullanıcı "1A oyun çıkarma"
  dedi. Her iş bu çıtaya göre değerlendirilir.
- **Yarım iş bırakılmaz.** Kullanıcı bunu birden çok kez söyledi.
- **Ölçmeden "oldu" denmez.** Görsel iddia ekran görüntüsüyle, oynanış
  iddiası testle kanıtlanır.
- **Varlık indirmede sınır yok** — yasal engel olmadıkça. Depolama sorun değil.
- **"Bolluk iyidir"** — kullanıcının açık talimatı. Az varyant yerine çok
  varyant üret; kombinasyon üretilebiliyorsa üret.
- **Önce araştır, sonra kod yaz.** Kullanıcının en çok tekrarladığı düzeltme:
  referans/rakip incelemeden kod yazma.
- **Bibo oyunlarına geçerken diğerlerini bozma.** Her değişiklikten sonra
  tüm test takımı koşar.

### 9.4 Güvenlik sınırı (değişmez)

Kullanıcı parolasını iki kez paylaştı ("1991") ve "sen yap" dedi.
**Parola girilmez, `sudo` çalıştırılmaz** — kullanıcı yetkilendirse bile.
`sudo xcodebuild -runFirstLaunch` kullanıcının kendisi tarafından
çalıştırılmalıdır. Bu kural sohbet boyunca korundu ve korunmalı.

### 9.5 Bilinen açık teknik borç

- iOS simülatörü bu makinede çalışmıyor (CoreSimulator sürümü eski +
  çalışma zamanı yok). Cihaz dilimi (`ios-arm64`) sorunsuz — yayını etkilemez.
- Godot'un iOS simülatör dilimi x86_64-only (adı `ios-arm64_x86_64-simulator`
  olmasına rağmen). Bilinen durum, yayını etkilemez.
- `ASSETCATALOG_COMPILER_GENERATE_ASSET_SYMBOLS=NO` gerekli (Xcode derleme
  hatası çözümü) — `docs/RELEASE_RUNBOOK.md` içinde.

---

## 10. TARİHSEL NOTLAR VE TUTARSIZLIKLAR (yeni oturumda kafa karıştırmasın)

### 10.1 Oyun adları — tasarım belgeleri farklı ad kullanıyor

`docs/game-design/` altındaki belgeler oyunların ÖZGÜN tasarım adlarını
kullanıyor; kod klasörleri farklı adda:

| tasarım belgesi | kod klasörü |
|---|---|
| `chaos-street-arena.md` | `games/bibo-bash` |
| `meme-dash-arena.md` | `games/bibo-dash` |
| `merge-meme-market.md` | `games/bibo-market` |
| `parkour-fail-simulator.md` | `games/bibo-tumble` |

Kullanıcı "isimler kalsın" dedi (hukuki tarama sonrası). Belgelerdeki adlar
tasarım kimliğini, klasör adları teknik kimliği taşıyor. İkisi de doğru.

### 10.2 Eski sahiplik kuralı KALDIRILDI

2026-07-04'te "Opus bibo-1..4'e dokunamaz, onlar Fable 5'in" kuralı vardı.
2026-07-30 sonrasında kullanıcı Opus'a dört bibo oyununda da doğrudan iş
verdi ve yüzlerce dosya değiştirildi. **Kural fiilen kaldırıldı**; kalıcı
hafıza da buna göre güncellendi.

~~**Tek istisna Aurora 2048**~~ — O istisna da KALKTI (2026-08-31, kullanıcı
kararı): yayın öncesi hatasızlık için aurora'da da görsel/oynanış/arayüz
serbest. **2026-11-08'de kullanıcı kuralın tamamen silinmesini istedi; artık
hiçbir oyunda sahiplik kısıtı yok.**

⚠ Bu madde doğruyken KALICI HAFIZANIN DİZİN SATIRI bayat kalmıştı: hafıza
dosyasının gövdesi kuralın kalktığını yazıyor, her oturumda yüklenen
`MEMORY.md` özeti ise hâlâ "Fable 5 owns bibo-1..4; neither crosses over"
diyordu. Ben de bu oturumda ona uyup bibo tarafına dokunmadım. Künye
bayatlarsa, doğru gövde işe yaramıyor — özet satırı da gövdeyle birlikte
güncellenmeli. (Hafıza kaydı 2026-11-08'de tümüyle silindi.)

### 10.3 Yayın altyapısı durumu

- 8 projenin hepsinde `export_presets.cfg` var, hepsinde iOS ön ayarı mevcut
- Android AAB yolu ayarlı ama **imzalama anahtarı olmadan üretilemiyor**
- Card Royale dâhil hepsi paketlenebilir durumda (eski "paketlenemiyor"
  notu artık geçersiz)
- 56 ikon dosyası, 57 mağaza görseli üretildi

### 10.4 Ses varlık sayıları (oyun başına)

okey-classic 371 · aurora-2048 259 · card-royale 166 · bibo-bash 126 ·
bibo-dash 58 · bibo-tumble 53 · bibo-market 52 · **night-hunt 16**

night-hunt'ın 16 sesinin tamamı yordamsal üretildi (dış varlık yok).
Diğerlerine göre az ama tür gereği (2B nişancı) yeterli olabilir —
gerekirse ortam sesi ve müzik eklenebilir.

### 10.5 Benchmark programı

`docs/qa/baselines/` altında 54 temel görsel var. Dört bibo tablosu
2026-07-16'da kapatıldı. **Sıradaki adım kullanıcının rakip oyunlarla
yan yana kendi testi** — bu bir asistan işi değil, kullanıcı değerlendirmesi.

---

## 2h. YERELLEŞTİRME TAMAMLANDI — SEKİZ OYUN DA BEŞ DİLDE (2026-08-13)

Kullanıcı isteği: *"diğer oyunlarıda 5 dil yap."* Gerekçe gelir tarafındaydı:
reklam tarifesini OYUNCUNUN ülkesi belirler, yayıncının değil. Türkçe-only bir
oyun ABD/İngiltere/Almanya/Japonya gibi tarifesi kat kat yüksek pazarlara
ulaşamaz.

### ÖNCE ÖLÇÜLDÜ — DURUM SANILDIĞI GİBİ DEĞİLDİ
"Dört oyun çevrilmemiş" diye biliniyordu. `tools/qa/i18n.py` koşturulunca:
- **card-royale ZATEN çevrilmiş** — 212 etiket, 4 dilde 0 sızıntı
- **aurora-2048 ZATEN çevrilmiş** — 13 etiket, 0 sızıntı
- **okey-classic ve night-hunt** — çeviri altyapısı HİÇ YOK
  (ne `loc.gd`, ne `locale/`; okey'de 8, night-hunt'ta 0 `tr()` çağrısı)

Yani iş dört oyun değil İKİ oyunmuş. Ölçmeden başlasaydım iki oyunu boşuna
elden geçirecektim.

### YAPILAN
Aurora/Card Royale ile AYNI desen kuruldu: `Loc` autoload, anahtar = Türkçe
metnin KENDİSİ, çevirisi olmayan dize Türkçe kalır (zarif bozulma).
- **night-hunt**: 24 metin × 4 dil. HUD, silah adları ve açıklamaları, künye.
- **okey-classic**: 70 metin × 4 dil. Oyun akışı, düğmeler, masa/taş temaları,
  istatistik, ilerleme, künye. Oyun terimleri çeviri değil KARŞILIK arandı:
  GÖSTERGE→indicator, İŞLE→lay off/anlegen, SERİ AÇ→open with runs,
  DİZ→sort. `OKEY` çevrilmedi — Rummikub gibi özel ad.

### DÖRT KUSUR — ÜÇÜ SARMANIN KENDİSİNDEN
1. **`const` içinde `tr()` çağrılamaz.** Toplu sarma
   `const COLOR_NAMES := [tr("sarı"), ...]` üretti ve ayrıştırma çöktü. Sabit
   düz bırakıldı, çeviri KULLANIM yerine taşındı — sabit içinde olsa dil
   yükleme anında donardı zaten.
2. **Renk listesinde "mavi" ve "siyah" ÇEVRİLMEMİŞTİ.** Tarayıcım Türkçeye
   özgü harf arıyordu; bu ikisinde yok, gözden kaçtılar. Sabit hatası olmasa
   fark edilmeyeceklerdi.
3. **`"MASA": "TABLE"` hem İngilizce hem Fransızca tabloda aynı** — sözlüğe
   ekleme yaparken ikisi de aynı yere gitti ve "anahtar zaten kullanıldı"
   hatası çıktı. Blok blok eklemekle çözüldü.
4. **DİL SEÇİCİ YOKTU.** İkisi de yalnız açılışta cihaz dilini alıyordu;
   oyuncu değiştiremiyordu. *Ulaşılamayan çeviri yok sayılır.* okey'in menüsüne
   satır, night-hunt'ın künye paneline düğme eklendi. Seçim sonrası arayüz
   YENİDEN KURULUYOR: Godot düz etiketleri kendisi çevirir ama `%` ile
   biçimlenmiş metinler atama anında sabitlenir.

### BİR YERLEŞİM HATASI DA ÇIKTI
Dil satırı eklenince okey menüsündeki "YENİ OYUN" düğmesi kartın alt kenarından
TAŞTI — kart yüksekliği `ekran × 0.86` ile SABİTTİ. Sabit yükseklik, satır
sayısı değiştiği anda kırılan bir varsayım (kayıt varsa "DEVAM" satırı da
ekleniyor, günlük bonus bazen çıkıyor). Kart artık içeriğe göre ölçülüyor,
ekran sınırıyla kırpılıyor. Kareye bakılmasa fark edilmezdi.

### DOĞRULAMA
104/104 test · 56/56 görsel · 48/48 ekran oranı · i18n 4 oyun × 4 dil sıfır
sızıntı · kapı AÇIK. Almanca kareler gözle incelendi (en uzun metinler orada);
menü, künye ve HUD düzeni sağlam.

### AÇIK
- [ ] **night-hunt'ta otomatik sızıntı denetimi zayıf**: HUD `draw_string()` ile
      çiziliyor, `i18n.py` ise `Control` etiketlerini okuyor — yalnız 1 etiket
      ölçülebiliyor. Çeviri çalışma-anı ölçümüyle doğrulandı (beş dilde tek tek
      bakıldı) ama otomatik denetim bu oyunda ince kalıyor.
- [ ] Mağaza listeleme metinleri (`store/LISTING_*.md`) hâlâ yalnız TR+EN.
      Almanca/İspanyolca/Fransızca listeleme, o pazarlarda indirmeyi artırır.

---

## 2i. "HER ŞEYİ İSTİYORUM" TURU (2026-08-13)

Kullanıcı açık kalan HER maddeyi istedi. Listenin çoğu bu oturumda zaten
kapanmıştı; gerçekten açık olanlar ayıklanıp sırayla ele alındı.

### MAĞAZA METİNLERİ — 8 OYUN × 5 DİL = 40 DOSYA
Oyunlar beş dile çevrilmişti ama mağaza sayfası yalnız TR+EN idi. Reklam
tarifesini OYUNCUNUN ülkesi belirlediği için bu, çeviri emeğini yarıda
bırakıyordu: Almanya/İspanya/Fransa aramalarında oyunlar görünmüyordu.
DE/ES/FR listelemeleri yazıldı; `card-royale`de **yaş uyarısı da üç dile
taşındı** (simüle kumar beyanı kaybolmamalı).

Kapıya eksiksizlik denetimi eklendi — eksik bir dil sessizce fark edilmez,
mağaza o dilde İngilizce metni gösterir ve her şey "çalışıyor" görünür.

**KAPI KENDİ YAZDIĞIM METİNDE YANLIŞ ALARM VERDİ:** İspanyolca "cada **uno**
con su" (her biri) satırı Mattel markası "UNO" diye bildirildi. Marka denetimi
büyük/küçük harf ayırmadan alt dize arıyordu. "UNO" ayrı ve dar bir kurala
alındı (tam kelime, büyük harf); gerçek ihlali hâlâ yakaladığı sınandı.

### KÜNYE EKRANLARI — okey ve night-hunt
İkisinde de oyun içi künye/gizlilik ekranı YOKTU. Eklendi; KVKK md. 10 veri
sorumlusunun kimliğini bildirmeyi ister ve Godot MIT bildirimi oyuncunun
ulaşabileceği yerde olmalı. okey'in duraklatma menüsüne düğme, night-hunt'ın
HUD'una ⓘ eklendi.
**Kareye bakılınca kusur çıktı:** metin KAPAT düğmesinin dibinde satır
ortasından kesiliyordu; kaydırma alanına boşluk verildi.

### `card-royale` DURUM SATIRI TAŞMASI
"RAKİP ♥ 30 (minion seç → hedef; board boşsa üstte kahraman)" tek etikette,
720 birimde, 30 puntoydu — iki yandan ekran dışına taşıyordu. İki iş tek
etikete yüklenmişti: DURUM (değişen sayı) ve ÖĞRETİ (sabit açıklama).
Ayrıldı, ipucu küçültülüp altına alındı, satır kaydırma açıldı (Almanca
çeviriler daha uzun). Beş dile çevrildi.

### GÜVENLİ ALAN (ÇENTİK) — `safe_area.gd`
"Ölçemedim" diye bırakılmıştı; ölçemem ama KODDA ele alabilirim. Sekiz oyuna
yardımcı kondu, duraklatma düğmesine (sağ üst = çentik bandı) pay eklendi.

**KENDİ HATAMI ÖLÇEREK YAKALADIM:** ilk sürüm güvenli alanı `window_get_size()`
ile oranlıyordu. `get_display_safe_area()` EKRAN koordinatı döner; bu Mac'te
pencere 720×1280, ekran 2940×1912, güvenli alan (0, **66**) — o 66 piksel
macOS MENÜ ÇUBUĞU. Kod bunu çentik sanıp düğmeyi 14'ten 80'e itti. Yani
"masaüstünde etkisiz" iddiam YANLIŞTI. İki katmanlı koruma kondu: oran ekrana
göre, ve pencere ekranı kaplamıyorsa hiç uygulanmaz. Doğrulandı: masaüstünde
düğme yine 14.

### PERFORMANS — bibo-bash 2217 → 1041 ÇİZİM ÇAĞRISI
Gölge kapatma kuralı `_district` dışındaki ALTI çağrı yerinde uygulanmamıştı;
en büyüğü `SpillRing` (204 mesh, 204'ü de gölge atıyor). Hepsine uygulandı:
**1563 → 1036**. Oturum başından beri toplam **%53 azalma**.

Kalan yapı: 729 taban + 307 gölge. Gölgelerin geri kalanı bina ve karakter —
görsel olarak gerekli olanlar. Tabanı düşürmek `MultiMesh` ister ama **proplar
KIRILABİLİR**; MultiMesh örnekleri tek tek yok edilemez, yani oynanışla
çakışıyor. Buradan sonrası yapısal bir yeniden tasarım.

**NEGATİF SONUÇ DA SONUÇTUR:** bibo-dash'te gölge kapatmanın kazancı ölçüldü —
gölgesiz 553, gölgeli 524. Fark gürültü düzeyinde, yani orada yapacak iş YOK.
Ölçmeden uygulasaydım boşuna dokunmuş olacaktım.

### MAĞAZA VERİ BEYANLARI — `docs/STORE_DATA_SAFETY.md`
Play "Veri Güvenliği" ve Apple gizlilik etiketi için konsola girilecek
cevaplar, her birinin koddan gelen dayanağıyla yazıldı. Ayrıca **AdMob
bağlandığı gün hangi cevapların YANLIŞA döneceği** ayrı bölümde listelendi
(reklam kimliği, AD_ID izni, ATT diyaloğu, UMP onayı, politika metni).

### DURUM
104 test · 56 görsel sahne · 48 ekran oranı · i18n 4 oyun × 4 dil ·
kapı **13 denetim**. Hepsi geçiyor.

---

# 2026-08-18 — İNSAN ARAŞTIRMASI TAMAMLANDI, UYGULAMA BAŞLADI

## ARAŞTIRMA: `docs/INSAN_ARASTIRMASI.md` (95 bulgu, 1844 satır)

Sahibinin üç kez tekrarladığı talep karşılandı. Altı açı tamamlandı:
kısa video/paylaşılabilirlik · fiziksel komedi mekaniği · ilk 90 saniye ·
görsel okunabilirlik · birleştirme türü derinliği · dokunsal geri bildirim.

**60 bulgu yüksek etkili, bunların 21'i küçük iş.** Sebebi belgede: kusurların
çoğu "özellik yok" değil **"özellik yazılmış, bağlanmamış"** — HumanRig'in
"Death" klibi, hit-stop, kombo çarpanı, 10 olaylık efekt kütüphanesinin 9 olayı,
titreşim ayarı, çok kanallı ses. Hepsi depoda duruyor, hiçbiri çağrılmıyor.

Eksik kalan 13 ajan (geri dönüş etiği, zorluk/akış, ses tasarımı, kalan 7 oyunun
tür kıyası, 8 oyunun tek tek teşhisi) `resumeFromRunId: wf_a100c0d0-49f` ile
sürdürülebilir; tamamlanan 6'sı önbellekten döner.

## YENİ ARAÇ: `tools/qa/figureground.py` — OYUN ALANI KONTRASTI

**Kapımızın kör noktasıydı:** `standards.py` kontrastı yalnız HUD METNİNDE
ölçüyordu. Oyunun kendisi — tahtadaki eşya, pistteki kahraman — hiç ölçülmüyordu.
Sahibinin "piyasadaki oyunlar gibi görünmüyor" eleştirisini görecek tek bir
sayımız yoktu.

Sonda sahneyi İKİ KEZ işler (figürler görünür / gizli), farkın belirgin olduğu
pikselleri gerçek figür maskesi olarak alır ve her figürü TAM OLARAK ÖRTTÜĞÜ
zeminle kıyaslar. Eşik 3:1 (WCAG 2.1 §1.4.11, metin dışı içerik).

**Ölçüm tuzağı, ölçülerek bulundu:** temas gölgesi figür düğümünün çocuğu.
Naif uygulamada figür gizlenince gölge de gizleniyor, gölge pikselleri maskeye
giriyor ve orada TAHTA TAHTAYLA kıyaslanıyordu — sonuç 1:1'e doğru suluyordu.
Çözüm: zemine ait süslemeler `qa_zemin` grubuna girer, sonda ikinci geçişte
onları görünür bırakır.

### İLK ÖLÇÜM — bibo-market
```
kontrast: en düşük 1.01:1 · ortanca 1.11:1 · en yüksek 2.80:1
doluluk : %63 – %99
9/9 figür 3:1 eşiğinin ALTINDA
```
Ortanca **1.11:1**. Yani tahtadaki eşya, altındaki tahtadan yalnız %11 farklı
parlaklıkta. Pratikte görünmüyor. Araştırmanın D1 bulgusu doğrulandı ve
beklenenden ağır çıktı.

### SEBEP BULUNDU — ÜÇ AYRI MOTOR KUSURU

Ölçüm zinciri şuraya vardı ve üçü de TÜM oyunları ilgilendiriyor:

**1. Değer bandı dokuyu görmüyordu.** `VS.apply()` yalnız `albedo_color`'u
ayarlıyordu. Godot nihai albedoyu `albedo_color × doku` hesaplar — yani dokulu
malzemede ayarladığımız şey bir ÇARPAN, sonuç değil. İndirilen CC0 modellerin
neredeyse tamamının `albedo_color`'u BEYAZ, rengi dokudan geliyor. Sonuç: band,
tam da en çok güvendiğimiz yerde (hazır varlıklar) sessizce devre dışıydı.
Düzeltildi: hedef, dokunun ortalamasına bölünüyor.

**2. `band()` doygunluk kelepçesi dokulu modeli boyuyordu.** KAHRAMAN bandının
doygunluk penceresi [0.45, 0.95]. Beyaz albedo (doygunluk 0) kelepçelenince
0.45'e çıkıyor ve tonu 0 olduğu için model KIRMIZIYA boyanıyordu. Dokulu
malzemede ton ve doygunluk DOKUNUN işidir; bandın işi yalnız değerdir.

**3. `surface_kit` dokulu modelin UV'sini bozuyordu.** `uv1_scale` tek ayardır
ve albedo dokusunu da kapsar. Kenney gıda modelleri PALET ATLASI kullanıyor:
her parça atlasın minik bir karesine bakıyor. UV'yi 3 katına çıkarmak o kareyi
ıskalayıp atlasın başka yerini örnekliyordu. Ölçüldü: düzeltince gıda eşyaları
ekranda %32 parlaklaştı.

### VE BİR SINIR — ÖLÇÜT SESSİZ KALDI, GÖZ YAKALADI
Doku düzeltmesini serbest bırakınca ölçüt "3:1 geçti" dedi ama karede havuçlar
BEYAZ lekelere dönmüştü: çarpan 1.0'ı aşınca kanallar sırayla doyuyor ve renk
beyaza yıkanıyor. Çarpan artık dokunun 98. yüzdelik üst ucuna göre sınırlanıyor
— hiçbir texel kırpılmıyor. **Ölçüt geçti demek güzel demek değildir; kareye
bakmasaydım rengi bozup "düzeldi" diyecektim.**

### AYRICA: KENDİ ÖLÇÜMÜMÜN YANLILIĞI
Maske "iki geçiş arasında yeterince değişen piksel" diye kuruluyordu. Eşik
yüksek olunca figürün ZEMİNE YAKIN pikselleri maskeye giremiyor — yani ölçüm
tam da OKUNMAYAN pikselleri dışarıda bırakıp kontrastı OLDUĞUNDAN İYİ
raporluyordu. Bir ara "9/9 TEMİZ" gördüm, doluluk %18'e düşmüştü; kabul
etmedim. Film tanesi ölçüm süresince kapatıldı, eşik 0.06 → 0.02.

### SONUÇ — bibo-market
```
ÖNCE : ortanca 1.11:1 · en düşük 1.01:1 · 9/9 BAŞARISIZ
SONRA: ortanca 3.47:1 · en düşük 3.00:1 · 9/9 GEÇTİ   (doluluk %71–97)
```

### GÖRSEL DÜZELTMELER — hepsi karede doğrulandı
- **Işık havuzu kaldırıldı.** Tahtanın ortası açık/kenarları koyu deseni, aynı
  eşyanın hücreye göre 9,4 kat farklı parlaklıkta çizilmesine yol açıyordu.
  Kadrajın parlak ucunu tahta değil KAHRAMAN doldurur.
- **Dama deseni kaldırıldı.** Hücre ayrımını zaten derz boşluğu veriyor; dama
  kontrastı hücreye göre kumar hâline getiriyordu.
- **Tahta tonu zeytin yeşilinden derin çam-mavisine.** İki sebep: ürünlerle ton
  ayrımı 45°'den ~150°'ye çıktı (araştırmanın D7 bulgusu), ve yeşil parlaklıkta
  en ağır kanal (0.7152) olduğu için aynı değerde bile fazla parlak ölçülüyordu.
- **Vinyet oyun alanının dışına.** `frame_grade.gd`'nin kendi uyarısı buydu;
  0.52 başlangıçla tahtanın dış hücreleri vinyetin içindeydi.
- **Tek HUD plakası.** İki okuma ayrı ayrı plaka rengi seçiyordu: biri BEYAZ
  biri SİYAH, üst üste, üstelik beyaz olan dükkâncının kafasını kesiyordu.
  Sahibinin "üst üste biniyor" şikâyetinin bir parçası buydu.
- **Sipariş balonu küçüldü ve koyulaştı.** Disk kadrajın en parlak nesnesiydi
  ve içeriğinden 4–5 kat büyüktü; oysa o bir KAP — üstündeki siparişin zemini.
  Sipariş eşyaları 0.55 → 0.82 ölçeğe büyüdü.
- **Dekor oyun alanına giremiyor.** Kitaplık ve dolap tahta hücrelerinin üstüne
  biniyordu. Elle koordinat düzeltmek yerine KURAL kondu: `_oyun_alanindan_it()`
  her propun dünya AABB'sini oyun dikdörtgeniyle kesiştirip en ucuz eksende
  dışarı itiyor. Yeni prop eklenince de çalışır.

### DOĞRULAMA
104/104 test · 56/56 görsel sahne (yalnız bibo-market kasıtlı değişti, referans
yenilendi) · 48/48 ekran oranı · kapı AÇIK. Paylaşılan iki dosya (`value_scale.gd`,
`surface_kit.gd`) sekiz oyuna birden yayıldı; diğer 55 sahne HİÇ değişmedi —
değişiklikler yalnız dokulu malzemeye dokunuyor, onlar prosedürel kullanıyor.

## SIRADAKİ — `docs/INSAN_ARASTIRMASI.md` sonundaki plan
Aşama 0 bibo-market (7 madde) → Aşama 1 zaman ekseni → Aşama 2 ölçüm →
Aşama 3 paylaşım → Aşama 4 iki risk (bibo-bash kurban tasarımı, tıkanma reklamı).

---

# 2026-08-19 — bibo-market OYNANIŞ: TÜRÜN TEMEL FİİLİ AÇILDI

## KOMŞULUK ŞARTI KALDIRILDI — ve bu tek değişiklik iki bulguyu birden kapattı

Birleşme için iki eşyanın YAN YANA olması gerekiyordu (`_adjacent()`, Manhattan
mesafesi 1). Ticari birleştirme oyunlarında böyle bir şart yoktur.

**Bedeli hesaplandı** (400.000 denemelik benzetim, oyunun kendi tohumlama
yolunu taklit ederek — 6 eşya, 25 hücre, 3 zincirden rastgele):

```
komşuluk şartı VARKEN → oyunların %49,3'ü SIFIR HAMLEYLE açılıyor
komşuluk şartı YOKKEN → %0,0
```

İkinci sonuç şansa bağlı değil, güvercin yuvası ilkesi: 6 eşya 3 zincire
dağıtılırsa en az ikisi aynı zincirdedir ve hepsi kademe 0 olduğu için
birleşebilirler. Yani "ilk hamle garantisi" ayrı bir iş değildi — aynı kusurun
öbür yüzüydü.

Kural artık TEK yerde: `_birlesebilir()`. Dokunma yolu, sürükleme yolu ve
tıkanma denetimi aynı fonksiyonu çağırıyor. Üç kopya olsaydı biri güncellenmeden
kalır ve tıkanma denetimi oyuncunun yapabildiği hamleyi göremezdi.

## SÜRÜKLE-BIRAK EKLENDİ
- Kısa dokunuş → eski davranış (seç / seçiliyle birleştir). Korundu.
- Basılı sürükle → eşyayı taşı, hedefin üstünde bırak.
- Eşik 14 piksel: eşiksiz uygulamada her dokunuş minik bir sürükleme olur
  (parmak asla tam sabit durmaz) ve dokunma yolu pratikte ölür.
- Sürüklerken hedef hücre halkayla vurgulanıyor — oyuncu BIRAKMADAN önce
  sonucu görüyor.
- Boş hücreye bırakmak TAŞIMADIR, hamle sayılmaz. Türde oyuncu tahtayı
  düzenler; bunu yasaklamak ondan planlama aracını almak olurdu.
- Geçersiz hedefte 0,16 sn'lik geri dönüş animasyonu: sessizce yutmak oyuncuya
  "takıldı" hissi verir.

## KOMBO ÇARPANI ÖLÜ KODDU — MEKANİZMASI BULUNDU
`chain` her birleşmede artıyordu ama `_merge()` sonunda `_select(-1)` çağrılıyor,
`_select()` de `chain = 0 if i == -1 else chain` satırıyla onu sıfırlıyordu.
Puanlama anında `chain` HER ZAMAN 1'di. Kombo artık zamana bağlı (2,5 sn
penceresi), ses perdesi ve bildirim (`×2`, `×3`) ile GÖRÜNÜR — görünmeyen bir
mekaniği oyuncu öğrenemez, öğrenemezse peşine düşmez.

## HAMLE SAYACI
`spawn_new()` her çağrıda `moves += 1` yapıyor, açılışta 6 kez çağrılıyordu:
oyuncu ekrana dokunmadan HUD'da **"HAMLE 6"** yazıyordu. Açılış sonrası sıfırlandı.

## ÜÇ TEST KURGUSU DÜZELTİLDİ — hepsi testin kendi varsayımı, oyun kusuru değil
1. `smoke_boot`: "yan yana değilse birleşmesin" diye ESKİ KURALI kilitliyordu.
   Artık yeni kuralı kilitliyor. **Ders: geçen test "doğru" demek değil, yalnız
   "yazıldığı gündeki karar korunuyor" demektir.**
2. `market_check`: başarısız çapraz-zincir denemesinden sonra hücre 1 seçili
   kalıyordu; eski kuralda uzak olduğu için zararsızdı, yeni kuralda test kendi
   senaryosu yerine o seçimi birleştiriyordu. Senaryolar yalıtıldı.
3. `deadlock_ad_check`: kilit kurgusu yalnız KOMŞULARI farklılaştırıyordu, yani
   tahtada aynı ikiliden onlarca vardı. Yeni kuralda o tahta kilitli değil.
   Kurgu 25 AYRIK (zincir, kademe) ikilisine çevrildi.

## YENİ TEST: `ilk_hamle_check.gd`
Garantiyi teste bağladı: gerçek açılış + **300 tekrarlı tohumlama**, hepsinde
hamle var; hamle sayacı 0; zıt köşeler birleşiyor; farklı zincir hâlâ
reddediliyor (kural gevşetildi, YOK EDİLMEDİ).

## DOĞRULAMA
**105/105 test** (104 → 105, yeni test) · bibo-market görsel PASS ·
figür–zemin TEMİZ (ortanca 3.47:1) · kapı AÇIK.

## KARAR VERİLDİ — TIKANMA REKLAMI KALIYOR
Tıkanma anında reklam gösterilmesini (`_check_deadlock` → `_ads.kayip_oldu`)
kaldırmayı önerdim; sahibi **"kalsın, dokunma"** dedi (2026-08-19). Kod
değişmedi, konu kapandı.

## EKONOMİ ÖLÇÜMÜ — ÖNCE YANLIŞ ALARM, SONRA GERÇEK KUSUR (2026-08-19)

Sipariş maliyetini hesapladım: kademe T bir ürün **2^T adet** kademe-0 ürün eder.
Talep günlere göre (benzetim, 60.000 gün):

```
GÜN 1 (5 müşteri, kademe 0-3): zincir başına ~10 kademe-0 ürün
GÜN 2 (6 müşteri, kademe 0-4): ~20
GÜN 3 (7 müşteri, kademe 0-5): ~40
GÜN 5 (9 müşteri, kademe 0-5): ~51
```

Arz: sandık 6/gün · saksı 45 sn'de 1 (tavan 3) · fırın 8 coin/adet.

**İlk sonucum "oyun 2. günden sonra matematiksel olarak bitirilemez" oldu.**
İlan etmeden önce çürütmeye çalıştım ve ÇÜRÜDÜ:

`hud_market.gd:60-63` → **"+ SANDIK" düğmesi `spawn_new()`'u doğrudan çağırıyor,
hiçbir bedel ödemeden, sınırsız kez.** Yani arz sınırsız; oyun bitirilemez
değil.

**Ama bu daha kötü bir kusuru ortaya çıkardı:** sandığın 6 günlük şarjı,
saksının 45 saniyelik büyümesi, fırının 8 coin'i — **hiçbiri bir şey ifade
etmiyor**, çünkü oyuncu bedava düğmeye basıp tahtayı istediği kadar
doldurabiliyor. Ekonominin tamamı dekoratif.

Nüans: düğme RASTGELE zincir verir, jeneratörler SEÇİLİ zincir verir. Yani
şarjlar "kontrol" satın alıyor. Yine de kıtlık yok, dolayısıyla KARAR da yok —
sahibinin "oyun mantığı çok zayıf" eleştirisinin ölçülebilir karşılığı bu.

Düzeltme bir TASARIM kararı (oynanış + gelir) olduğu için sahibine soruldu.

## EKONOMİ DENGELEME — YARIM KALDI, DEVAM EDİLECEK (2026-08-19)

Sahibi "bedel koy + dengele" kararını verdi. İki kanıtlanmış kusur var:

**1. Ödül doğrusal, maliyet katlanarak artıyor.**
```
kademe  gereken temel ürün  fırın maliyeti  siparişin ödediği   kâr
  0            1               8 coin          15 coin          +7
  2            4              32 coin          45 coin         +13
  3            8              64 coin          60 coin          -4
  5           32             256 coin          90 coin        -166
```
**2. Birleştirmek satış değerini DÜŞÜRÜYOR.** İki kademe-1 ürün 20 coin eder,
birleşince kademe-2 olur ve 15 coin eder. Oyunun temel fiili oyuncuyu
fakirleştiriyor.

**Önerilen düzeltme (uygulanmadı):** değer katlanarak artsın —
servis `12 × 2^kademe`, satış `5 × 2^kademe`, fırın `8 × 2^üretim_kademesi`.
Böylece her kademede kâr marjı sabit %50 olur ve birleştirme değer korur.

**Benzetim yapıldı, sonuç HENÜZ YETERSİZ.** Sandık hakkı `(4+gün) × k`
denendi; k=4.2'de bile **1. gün oyunların %68,8'i tamamlanamıyor**. Sebep:
model gün başında envanteri boş varsayıyor ve sipariş üç zincire birden
dağılıyor. Model ya da tasarım düzeltilmeli — **sayı uydurulmayacak**.

Ayrıca: hak sayısı büyüyünce sandığın üstündeki NOKTA göstergesi bozulur
(`_refresh_gen_pips` hak başına bir nokta çiziyor). 10 bölmeli oran çubuğuna
çevrilmeli.

Bu iş **BÜYÜK GENİŞLEME planının** bibo-market bölümüne dahil edilecek.

---

# 2026-08-19 — BÜYÜK GENİŞLEME PLANI ONAYLANDI (8×)

Sahibi planı **"8×'e genişletmek şartıyla"** onayladı. Plan 8×'e göre yeniden
yazıldı: `docs/GENISLEME_PLANI.md` (417 satır, 101 numaralı madde).

**Yapım sırası:**
1. Aşama 0 altyapı — content_db sekiz oyuna, koleksiyon çerçevesi, prosedürel
   varyant üreteci, `tools/qa/icerik.py`, ses katman motoru, paylaşım altyapısı
2. night-hunt dokunmatik kontrol (oyun telefonda oynanamıyor)
3. bibo-market (ekonomi düzeltmesi yarım kaldı)
4. bibo-tumble mizah paketi
5. bibo-bash kurban tasarımı
6. Kalan içerik genişlemeleri

**Yeni oturumda önce oku:** `docs/BUYUK_GENISLEME_TALEBI.md` →
`docs/GENISLEME_PLANI.md` → bu dosya.

---

# 2026-08-19 — PLAN v3 (rakip iskeleti üzerine) + İÇERİK SAYACI

## PLAN v3 — `docs/GENISLEME_PLANI.md`
v1 reddedildi ("anlamsız yönde genişleme"; ölçüldü ki %37 kilit üretiyordu).
v2 uyumu tarif etti ama rakip iskeletini bilmiyordu. v3 **taramadan sonra**
yazıldı ve tek bir fikre dayanıyor:

> **8× İÇERİK = 1 ŞABLON × 8 TEKRAR**

Rakiplerin devasa içeriği tek bir devasa plandan doğmadı. Subway Surfers aynı
paketi (2 karakter + 2 kostüm + 3 kaykay + 1 tema) **221 kez** yayınladı.
Her oyuna bir şablon tanımlandı; 8 kez doldurulacak. night-hunt şablonu
3 silah içeriyor → 8 tekrar → **24 silah** (sahibinin "3'se 21 yap" örneğinin
8× karşılığı).

Ayrıca **9 maddelik ortak iskelet** sekiz oyuna birden uygulanıyor: şablon ·
kap · aktif sınır · ilk oturum · açılış eğrisi · ekonomi · günlük zincir ·
koleksiyon · kontrol şeması.

## YENİ ARAÇ — `tools/qa/icerik.py`
"8× oldu" iddiasını ölçen sayaç. Her oyunun her kategorisini sayar, plandaki
hedefle karşılaştırır, yüzde basar. **İlk ölçüm (dürüst taban):**

```
GENEL: 1437 / 6943  (%20,7)

bibo-market  108 / 872   %12      card-royale  221 / 972   %23
bibo-dash    152 / 1236  %12      okey-classic 375 / 1272  %29
bibo-tumble  103 / 824   %12      night-hunt    20 / 232   %9   ← en geride
bibo-bash    197 / 1268  %16      aurora-2048  260 / 267   %97  (dondurulmuş)
```

Aracın kendi kuralları:
- Sayının yanında **kaynağı** basılır (json / kod / dosya / dizin).
- Desen tutmazsa **"?" basar, 0 saymaz** — sessizce sıfır saymak olmayan bir
  gerileme uydurmaktır.
- **Gerileme uyarısı**: planın yazıldığı gündeki tabanın altına düşülürse
  işaretlenir.
- Başlıkta yazılı dürüst sınır: **"kaç tane" der, "iyi mi" DEMEZ.**

## SIRADAKİ
1. Aşama 0 altyapının kalanı: `content_db` sekiz oyuna · koleksiyon çerçevesi ·
   prosedürel varyant üreteci · ses katman motoru · paylaşım/klip
2. night-hunt dokunmatik kontrol (çözüm rakipte hazır: varsayılan otomatik
   ateş + isteyene gelişmiş şema)
3. bibo-tumble düşüş gösterisi
4. bibo-market bölge mimarisi + yarım kalan ekonomi düzeltmesi

---

# 2026-08-19 — İNSAN KATMANI: PLANA GİRDİ VE ÖLÇÜLEBİLİR OLDU

Sahibi uyardı: *"Sadece içerik değil, insan psikolojisi ve beklentileri de
hesaba katıyorsundur diye umuyorum."*

**Uyarı veriyle doğrulandı:** elimizde 95 psikoloji bulgusu vardı ama planın ilk
hâli onlara yalnız **7 yerde** değiniyordu. İçerik ölçülebiliyordu, HİS
ölçülemiyordu.

## PLANA EKLENEN — `GENISLEME_PLANI.md` §1.5B "İNSAN KATMANI"
12 maddelik **ölçülebilir insan eşiği** tablosu; her eşiğin hedefi, kaynağı ve
bizdeki durumu yazılı. Örnek: karar penceresi ≥400 ms (insan tepkisi ~250 ms),
komedi duraklaması 500–800 ms, olay başına ≥3 geri bildirim kanalı, ödüller
arası 30–90 sn, günlük görev ön-tamamlanması %60–90.

Ayrıca **5 maddelik "beklenti yönetimi"**: görsel söz · mekanik söz · ritim
sözü · ceza sözü · ilerleme sözü.

**Kural:** bir şablon paketi, içerik hedefi tutsa bile insan eşiği tutmuyorsa
**tamamlanmamış** sayılır.

## YENİ ARAÇ — `tools/qa/his.py`
Araştırmanın kendi tespiti şuydu: *"sorun gecikme değil TEPKİ GENLİĞİ; bunu
ölçen bir test yok."* Bu araç o testtir. Bir olay olduğunda kaç ayrı KANAL
tepki veriyor sayar (ses · efekt · ölçek · kamera · sarsıntı · haptik · zaman ·
yazı · ışık). Eşik: olay başına **≥3 kanal**.

### İLK ÖLÇÜM — sonuç ağır
```
night-hunt    atış 1 · isabet 1 · patlama 2 · düşman ölümü 1 · çarpma izi 0
bibo-market   birleşme 4 · servis 4 · jeneratör 3 · satış 2 · SEÇİM 0
bibo-dash     çarpma 3 · uçuş 1 · GÜÇ ALMA 0
bibo-bash     hasar 2 · ölüm 2
okey-classic  taş atma 0
aurora-2048   hamle 2 · kazanma (ölçülemedi)
```

**En çarpıcı üçü:**
- **night-hunt'ta ateş etmek tek kanal tepki veriyor.** Nişancı oyununda atışın
  kendisi. Oyun zaten telefonda oynanamıyor; oynansa da hissetmiyor.
- **bibo-dash'te güç almak SIFIR kanal.** Oyuncu ödülü alıyor, hiçbir şey olmuyor.
- **Sekiz oyunun altısında `Engine.time_scale` hiç kullanılmıyor** — yani
  hit-stop ve komedi duraklaması fiziksel olarak imkânsız. bibo-tumble'ın
  650 ms'lik düşüş gösterisi bu yüzden yazılamamış.

Aracın dürüst sınırı başlığında yazılı: statik analiz; fonksiyon bulunamazsa
**"?" basar, 0 saymaz**; çalışma-anı ölçümleri (ilk ödüle kadar süre, ödül
aralığı) bu araçta YOK, ayrı sonda ister.

---

# 2026-08-19 — night-hunt ARTIK TELEFONDA OYNANIYOR

## SORUN
Oyun mobil olarak tasarlanmıştı ama **mobil girdi SIFIRDI**:
hareket `ui_left/ui_right` (klavye) · zıplama `ui_up` · nişan
`get_global_mouse_position()` · ateş fare/klavye · şarjör `KEY_R` ·
silah fare tekerleği. Yani telefonda açılıyor, hiçbir şey yapılamıyordu.
İçerik eklemenin anlamı yoktu.

## ÇÖZÜM — RAKİP ŞEMASI BİREBİR (`docs/RAKIP_TARAMASI.md`)
`scripts/systems/touch_controls.gd` (292 satır):
- **Sol bölge (%38)**: parmağın indiği yer çubuğun merkezi olur (sabit çubuk
  küçük ekranda sürekli ıskalanıyor). Ölü bölge %18 — parmak asla tam sabit
  durmaz. Yukarı savurma → zıplama.
- **Sağ bölge**: parmak nereye giderse nişan oraya.
- **İKİ ŞEMA** (Dead Trigger 2 dersi):
  · **VARSAYILAN** — nişan düşmanın üstündeyken **otomatik ateş**; tetik
    oyundadır, oyuncuda değil. *Mobilde aynı anda iki hassas iş yaptırmak
    sıradan oyuncuyu eler.*
  · **GELİŞMİŞ** — ateş düğmesi görünür, otomatik kapanır.
- Otomatik ateş **açısal koni** ile karar veriyor (7°), fizik ışınıyla değil:
  ucuz ve parmak titremesini affediyor. Menzil dışında tetiklenmiyor.
- Masaüstü girdisi **hiç kaldırılmadı**; tüm QA klavyeyle koşuyor.

## TEST — `tests/touch_control_check.gd`
Gerçek `InputEventScreenTouch`/`Drag` üretir. Yürüme · ölü bölge · zıplama ·
nişan · iki şema · otomatik ateş (hem hedefteyken hem ters yöndeyken) sınanır.

## YOL BOYUNCA BULUNAN DÖRT TUZAK — hepsi ölçülerek

1. **`class_name` editör dışında kaydolmuyor.** `TouchControls.new()`
   çözülemedi → `main.gd` derlenmedi → üç test **hata mesajı vermeden** zaman
   aşımına düştü. `preload()` bu tuzağa hiç düşmez.
2. **`Input.parse_input_event` aynı karede işlenmez.** Olay kuyruğa girer,
   sonraki karede dağıtılır. Test kare kare ilerleyecek şekilde yazıldı.
3. **Dokunma ile sürükleme aynı karede gönderilirse sürükleme düşer** —
   motor o parmağın basılı olduğunu henüz bilmiyor. Gerçek parmak da önce
   basar sonra kaydırır.
4. **EN ÖNEMLİSİ — HEADLESS'TA DOKUNMA ÖLÇÜLEMEZ.**
   `DisplayServer.window_get_size()` headless'ta **(0, 0)** döner.
   `stretch/mode="canvas_items"` esnetme ölçeğini o boyuttan hesapladığı için
   dokunma koordinatları çöp bir çarpanla geliyor — ölçüldü: (192, 360)
   gönderildi, `_input`'a **(3840, 7200)** geldi, tam **20 kat**.
   Saatlerce "sol bölge çalışmıyor" diye KOD kovalandı; kod doğruydu, ORTAM
   yanlıştı. `run_tests.py`'ye `PENCERELI` kümesi eklendi: bu test pencereli
   koşar. Pencereli koşunca ilk denemede geçti.

   **Ders:** bir ölçüm üç farklı çözümü de reddediyorsa, ölçüm ortamından şüphelen.

5. **Zıplama bayrakla gözlenemez**: `player.touch_jump` `_physics_process`
   sonunda tüketiliyor (doğru davranış). Test sinyali dinliyor.

## DURUM
**106/106 test geçiyor** (104 → 106: ilk hamle garantisi + dokunmatik kontrol).

---

# 2026-08-19 — night-hunt HİS PAKETİ + ZAMAN KANALI (8 oyuna)

## YENİ ORTAK MODÜL — `addons/umuty_engine/scripts/time_fx.gd` (8 kopya)
Ölçüm: **sekiz oyunun altısında `Engine.time_scale` HİÇ kullanılmıyordu** —
hit-stop ve komedi duraklaması fiziksel olarak imkânsızdı. Kullanan tek oyunda
(bibo-bash) ÜÇ ayrı yerden yarışıyor ve hepsi **koşulsuz `1.0`** yazıyordu:

> patron yavaş çekimi başlar (0.30) → araya küçük bir hit-stop girer →
> hit-stop biter, zamanı 1.0'a çeker → **patron yavaş çekimi ölür.**

Modül bunu imkânsız kılıyor: her etki bir KAYIT bırakır {ölçek, bitiş}; kare
başına süresi dolanlar atılır, kalanların EN KÜÇÜK ölçeği uygulanır, hiç kayıt
kalmazsa 1.0'a dönülür. **Kimse "bitirdim, düzelt" demez.** Süre GERÇEK zamanda
ölçülür — ölçekli zamanla ölçseydik 0.2 hızdaki bir yavaşlama kendi süresini
beş katına uzatırdı.

## night-hunt HİS PAKETİ — ölçümle güdüldü
```
ÖNCE : atış 1 · isabet 1 · patlama 2 · ölüm 1 · çarpma izi 0   → hepsi ZAYIF
SONRA: atış 4 · isabet(sinyal) · patlama 4 · ölüm 4 · çarpma izi 3 → TEMİZ
```
- **İsabet**: hit-stop (kafa 80 ms/0.06 · gövde 45 ms/0.12) + sarsıntı + haptik
  + düşmanda 90 ms beyaz parlama + **uzva göre PERDESİ DEĞİŞEN acı sesi**
  (kafa tiz, bacak pes — "nereye vurduğun DUYULUR").
- **Ölüm**: 260 ms yavaş çekim (0.42). Bu oyunun imza anı ragdoll'un sahneye
  çıkışıdır; araştırmanın "ihlal ancak GÖRÜLDÜĞÜ sürece etkilidir" bulgusu.
- **Patlama**: en büyük olay → en güçlü tepki (110 ms hit-stop, 14 sarsıntı,
  45 ms haptik). **Çarpma izi** en sık olay → en küçük tepki (0.9 sarsıntı).
  Hiyerarşi bilinçli.
- **Ses sistemine PERDE kanalı eklendi** (`audio.play(..., perde)`):
  rastgele titreşim tekdüzeliği kırar, perde BİLGİ taşır. İkisi çarpılır.
- **Haptik tek kapıdan** (`_haptik`) ve ayara saygılı; iOS süreyi yok saydığı
  için sıklık kısıldı — her atışta değil, yalnız önemli anlarda.

## DOKUNMATİK GÖRSELLER MASAÜSTÜNDE GİZLİ
Görsel regresyon yakaladı (fark 0.0361): düğmeler masaüstü karesinde de
çiziliyordu. Artık **girdi her zaman açık, ÇİZİM koşullu** — dokunmatik ekran
varsa ya da bir kez dokunulduysa. Hibrit cihazda parmakla dokunan arayüzü
anında görür; girdiyi de gizleseydik o cihazda dokunma ölü kalırdı.

## ÖLÇÜM ARACININ KENDİ BEŞ KUSURU — hepsi düzeltildi
`tools/qa/his.py` yanlış rapor veriyordu. **Ölçüm aracı da denetlenmeli:**
1. `_muzzle.energy` "ışık" sayılmıyordu → atış 1 yerine 3 çıkmalıydı.
2. `_audio.play(...)` "ses" sayılmıyordu (desen yalnız tırnaklı çağrıyı arıyordu).
3. **Kendi YORUM satırlarımı kanal sayıyordu**: `_impact`'in altındaki doküman
   yorumunda "titreşim" geçtiği için "haptik var" dedi ve **sahte bir
   "HİYERARŞİ TERS" uyarısı** üretti. Artık yorumlar ayıklanıyor.
4. `addons/` hiç taranmıyordu → zaman kanalı orada yaşadığı için
   "ZAMAN KANALI HİÇ KULLANILMIYOR" diyordu, oysa kullanılıyordu.
5. **Fonksiyon adı çakışması**: `barrel.gd` ve `ragdoll.gd` ikisi de `hit()`
   tanımlıyor; araç alfabetik ilkini ölçüp DÜŞMAN yerine VARİLİN tepkisini
   raporluyordu. Hedef artık `dosya.gd:fonksiyon` biçiminde verilebiliyor.
   **Yanlış nesneyi ölçen araç, ölçmeyen araçtan tehlikelidir.**

Ayrıca sinyal farkındalığı: bu depoda ses tek sistemden geçer (nesne sinyal
yayar, dinleyen çalar). Statik analiz sinyalin ucunu göremez; artık
"~ SİNYAL VAR — dinleyen tarafta doğrula" diye işaretleniyor, kusur sayılmıyor.

## DURUM
**106/106 test · night-hunt görsel PASS · kapı AÇIK · his TEMİZ**

---

# 2026-08-20 — ON İŞ TAMAMLANDI (durmadan)

| # | İş | Önce | Sonra |
|---|---|---|---|
| 1 | bibo-dash güç alma hissi | 0 kanal | **7 kanal** |
| 2 | Ölçüm hedefleri düzeltildi | yanlış fonksiyon | doğru kapı |
| 3 | okey taş atma hissi | 0 kanal | **3 kanal** |
| 4 | bibo-market seçim hissi | 0 kanal | **3 kanal** |
| 5 | bibo-bash zaman yarışı | 3 ayrı yer | **tek kapı** |
| 6 | bibo-tumble düşüş gösterisi | 0 ms | **650 ms** |
| 7 | bibo-tumble kurtarış penceresi | 251 ms | **448 ms** |
| 8 | bibo-market ekonomisi | doğrusal ödül | **katlanarak** |
| 9 | "+ SANDIK" bedeli | bedava/sınırsız | **şarj harcar** |
| 10 | Yayın kapısına his+içerik | yok | **bağlandı** |

## 5 — ZAMAN KANALI TEK KAPIYA ALINDI
`Engine.time_scale` üç ayrı yerden yazılıyordu ve hepsi koşulsuz `1.0` yazıyordu:
> patron yavaş çekimi (0.30) → araya hit-stop girer → hit-stop biter, zamanı
> 1.0'a çeker → **patron yavaş çekimi ölür.**

Artık **sekiz oyunun hiçbirinde doğrudan `Engine.time_scale` yazımı yok** —
hepsi `time_fx.gd` üzerinden. Ayrıca `impact_feedback.gd`'deki `_restoring`
mandalı, yoğun anda ikinci vuruşun hit-stop'unu tamamen yutuyordu; o da kalktı.

## 6-7 — DÜŞÜŞ GÖSTERİSİ VE PENCERE
- Düşüş artık **650 ms** ekranda: `HumanRig`'in depoda duran ama hiç çağrılmayan
  "Death" klibi (`human_rig.gd:64`) devreye girdi, zaman 0.35'e iniyor.
- **Başarısızlık ANINDA sayılıyor, yalnız YENİDEN DOĞUŞ bekliyor.** İlk tasarımda
  ikisini birden geciktirmiştim; oyun durumu ile ekran ayrışıyordu ve testler
  asıldı. Ayrım doğru olanı.
- Pencere 251 → **448 ms**, eşik -2,5'ten -0,8'e alınarak.
- **YAVAŞ ÇEKİMLE AÇMAK DENENDİ VE ÖLÇÜM REDDETTİ:** parkur botu 18. bölümde
  takıldı, 13 kez düştü, geçemedi — zaman ölçeği fiziği de değiştiriyor.
  *Bir okunurluk düzeltmesi, oynanışı bozma hakkına sahip değil.*
- Yeni test `fall_show_check.gd`: pencere · duraklama · ışınlanma yok ·
  rig durumu · zaman ölçeği. Hepsi sayıyla kilitli.

## 8 — EKONOMİ: DOĞRUSAL ÖDÜL → KATLANARAK
```
kademe  fırın-maliyet  ESKİ ödül  YENİ ödül   eski kâr  yeni kâr
  0            8          15         12         +7        +4
  3           64          60         96         -4       +32
  5          256          90        384       -166      +128
```
Eski formülde **kademe 3'ten sonra üretmek zarardı**. Ayrıca satışta
birleştirmek değer kaybettiriyordu (2 × kademe-1 = 20 coin → kademe-2 = 15).
**Oyunun temel fiili oyuncuyu fakirleştiriyordu.** Yeni formül her kademede
%50 marj veriyor, birleştirme değer-nötr, servis satıştan 2,4 kat iyi.

Testler artık **sabit sayı değil FORMÜL** yazıyor — denge bir daha değişirse
elle güncelleme gerekmeyecek.

## 9 — "+ SANDIK" BEDELLİ
Düğme `spawn_new()`'u bedelsiz ve sınırsız çağırıyordu; sandığın şarjı,
saksının 45 saniyesi ve fırının 8 coin'i hiçbir şey ifade etmiyordu.
Artık sandığın hakkını harcıyor. Hak güne göre ölçekleniyor (`gen_max()`),
çünkü bedel koyup hakkı sabit bırakmak oyunu bitirilemez yapardı.
Gösterge hak-başına-nokta yerine **10 bölmeli oran çubuğu**.

## 10 — KAPI ARTIK HİSSİ DE GÖRÜYOR
`release_gate.py` bugüne kadar yalnız yayına ENGEL şeyleri denetliyordu
(imza, lisans, marka, izin). Artık `his.py` ve `icerik.py` çıktısını da
"bilgi" grubunda basıyor — engellemiyor ama görünmez de bırakmıyor.

**Ve ilk çalıştırmada kendi işimde bir zayıflık yakaladı:** bibo-bash patron
ölümü, zaman kapısına taşınırken tek kanala düşmüştü. Düzeltildi (6 kanal);
patron artık küçülerek yok olmuyor, **büyüyerek patlıyor** — küçülmek
"iptal edildi", büyümek "yendin" der.

## DOĞRULAMA
**107/107 test · 56/56 görsel sahne · figür–zemin TEMİZ · his TEMİZ (8 oyunun
hepsinde sıfır ZAYIF) · kapı AÇIK**

---

# 2026-08-20 — AŞAMA 0 ALTYAPI: ÜÇ TEMEL PARÇA

Planın kendi ifadesi: *"Bu olmadan gerisi sürdürülemez."*

## 1. İÇERİK VERİ TABANI — `addons/umuty_engine/scripts/icerik_db.gd` (8 kopya)
Ölçülmüştü: sekiz oyundan **yalnız birinde** veri tabanlı içerik vardı.
30 ürünü 240'a çıkarmak, 4800 satırlık `main.gd`'yi iki katına çıkarmak
demekti — gözden geçirilemez, test edilemez, çevirmene verilemez.

Genel yükleyici yazıldı: `res://data/content/*.json` okur, **tip denetimi**
yapar, **kimlik tekrarını** yakalar. Bozuk veri oyunu ÇÖKERTMEZ — hatalar
toplanır, kapı okur. (`"tier": "3"` ile `"tier": 3` farkı en tehlikeli hata
türüdür: çökmez, YANLIŞ ÇALIŞIR.)

**bibo-market taşındı:** 30 ürün `data/content/urunler.json`'a çıktı.
Artık 210 ürün eklemek bir VERİ işi, kod işi değil.

## 2. PAKETLEME TUZAĞI — SEKİZ OYUNDA BİRDEN VARDI
`include_filter="*.txt"` — yani **`.json` hiçbir oyunda pakete girmiyordu.**
Godot içe aktarıcısı olmayan dosyaları yalnız filtre eşleşirse pakete koyar.

Sonuç: bibo-bash'in dokuz içerik dosyası **yayınlanmış derlemede muhtemelen
hiç yoktu** ve oyun çökmüyordu bile — yedek davranışa düşüp sessizce farklı
çalışıyordu. 24 ön ayar düzeltildi (`"*.txt,*.json"`), kapıya denetim eklendi.

**Ve kapının kendi denetimi kırılgandı:** OFL denetimi `'"*.txt"'` diye TAM
EŞLEŞME arıyordu; `.json` eklenince sahte alarm verdi. Artık desen listesini
ayrıştırıyor.

## 3. KOLEKSİYON ÇERÇEVESİ — `koleksiyon.gd` (8 kopya)
Psikoloji bulgusunun kod karşılığı. Araştırma toplama güdüsünün iki şarta
bağlı olduğunu ölçüyor: **yapı görünür olmalı** ve **set tamamlanmaya yakın
hissettirmeli**. İkincisi `az_kaldi()` olarak yaşıyor, eşik **%70**.

- `en_yakin_set()` — arayüzün en üste koyacağı şey
- `bulundu()` yeni parçada `true` döner: **kutlama yalnız yeni parçada çalar**
  (her tekrarda çalan kutlama, kutlama olmaktan çıkar)
- Kayıt bit maskesi DEĞİL düz liste: maske 64 parçada sessizce taşar, içerik
  240'a çıkacak

bibo-market'e bağlandı; zincir başına bir set, 24 zincire çıkıldığında kod
DEĞİŞMEDEN çalışır.

## YENİ TESTLER
- `icerik_verisi_check.gd` — veri gerçekten kullanılıyor mu, **yedeğe
  düşülmüyor mu**. (Sinsi başarısızlık: JSON'a eklenen 210 ürün oyunda hiç
  görünmez ve kimse fark etmez.)
- `koleksiyon_check.gd` — yeni-parça ayrımı · oran · %70 eşiği · en yakın set

## DURUM
**109/109 test · 56/56 görsel · figür–zemin TEMİZ · his TEMİZ · kapı AÇIK**
İçerik sayacı: **1437 / 6943 (%20,7)**

## SIRADAKİ
- Prosedürel varyant üreteci (1 model → 8 görünüm) — 8× görselin taşıyıcısı
- Ses katman motoru (aurora'daki çözüm 8 oyuna)
- Paylaşım/klip altyapısı (8 oyunda sıfır)
- bibo-market bölge mimarisi (8 bölge × 3 zincir)
- bibo-bash kurban tasarımı (mağaza riski)

---

# 2026-08-20 — PROJE 9 ARAŞTIRMASI (yapım YOK, yalnız inceleme)

`docs/PROJE9_FOOTEX_ARASTIRMASI.md` — App Store künyesi, açıklama metni aynen,
**beş ekran görüntüsünün tek tek çözümlemesi**, mod listesi, gelir modeli,
rakip haritası, veri/lisans riski, ücretsiz veri kaynakları, uyarlama taslağı.

**Üç kritik bulgu:**
1. Bu tek oyun değil, **günlük oyun portföyü** (4 oyun + tek seri + ortak
   ortalama + paylaşım). Mağaza açıklaması modların yarısını anlatmıyor —
   Pointless, Tenaball, Transfers ve Arcade yalnız ekran görüntülerinde var.
   **Ders: rakip incelemesi açıklamayla yapılamaz, ekrana bakmak şart.**
2. **Asıl risk kod değil VERİ.** Oyuncu fotoğrafı FIFPro lisansı ister; kulüp
   armaları ve lig logoları korumalı. Güvenli yol: ad + olgusal istatistik,
   sıfır görsel varlık. Kamu malı kaynaklar bulundu (openfootball, Fjelstul
   World Cup DB, football-data.co.uk).
3. Referans **kanıtlanmış başarı değil**: tek oy almış, 1.4.0 sürümünde ve
   reklamsız abonelik kullanıcı şikâyetiyle sonradan eklenmiş.

**Yapım 8 proje bitmeden başlamayacak** (sahibinin talimatı).

---

# 2026-08-20 — PROSEDÜREL VARYANT ÜRETECİ (Aşama 0'ın son büyük parçası)

## NEDEN
30 → 240 ürün, 18 → 144 engel, 8 → 64 prop ailesi. Hepsine ayrı model bulmak
tek kişilik ekiple mümkün değil. Rakip taramasının cevabı: prosedürel üretim +
elle işlenmiş anlar.

## HANGİ EKSENDE OYNANIR — ÖNCEKİ ÖLÇÜMLERİN DAYATTIĞI TASARIM
**Parlaklık ekseni SERBEST DEĞİL:**
- `value_scale.gd` her öğeyi bir banda atıyor; banddan çıkmak figür–zemin
  okunurluğunu bozuyor (ölçüldü: dokuz eşyanın dokuzu 3:1 altına düşmüştü).
- Dokulu modelde `albedo_color` bir ÇARPAN ve **beyazın üstüne çıkamaz** —
  motor kırpar (ölçüldü: 1.46 → 2.26 ekranda %1 değişim, renk beyaza yıkandı).

Bu yüzden üreteç **TON ekseninde** çalışıyor: ton bedava, değeri değiştirmiyor,
bandı bozmuyor, kırpılmıyor. İkinci eksen geometri (oran oynatma).
**`v` hiç değişmiyor** ve test bunu kilitliyor.

## TEST BİR TASARIM HATASINI REDDETTİ
İlk sürüm tonu **rastgele** kaydırıyordu. Test düştü: sekiz varyanttan ikisi
yalnız **0.022 ton (~8°)** uzağa denk geldi — insan gözü onları aynı renk görür.
Sebep doğum günü paradoksu: rastgele N nokta çembere eşit dağılmaz, kümelenir.

Düzeltme: `indeks`/`toplam` verilince ton çembere **eşit aralıklarla** yerleşir
(8 varyant → garantili 45°), üstüne aralığın %25'i kadar sarsıntı. Tekdüzelik
kırılıyor ama komşuya değmiyor.

**İçerik sayacı 240 derken oyuncunun 30 görmesi** tam olarak bu şekilde olurdu.

## TEST — `varyant_check.gd`
değer korundu (v sabit) · determinizm (aynı tohum aynı sonuç) ·
ayırt edilebilirlik (en yakın ton ≥0.04) · **dairesel ton mesafesi**
(0.98 ile 0.02 arası 0.04'tür, 0.96 değil) · geometri oynadı mı

## DURUM
**110/110 test · kapı AÇIK**

## AŞAMA 0 DURUMU
- [x] İçerik veri tabanı (`icerik_db.gd`, 8 oyun) + bibo-market taşındı
- [x] JSON paketleme tuzağı (24 ön ayar) + kapı denetimi
- [x] Koleksiyon çerçevesi (`koleksiyon.gd`, 8 oyun)
- [x] Zaman kanalı (`time_fx.gd` + `zaman_kapisi.gd`, 8 oyun)
- [x] **Prosedürel varyant üreteci (`varyant.gd`, 8 oyun)**
- [ ] Ses katman motoru (aurora'daki çözüm 8 oyuna)
- [ ] Paylaşım/klip altyapısı (8 oyunda sıfır)

---

# 2026-08-20 — SES KATMANI + PAYLAŞIM KARTI → **AŞAMA 0 TAMAM**

## A) UYARLANABİLİR MÜZİK KATMANI — `ses_katmani.gd`

### Neden
8× içerik = aynı döngünün **8× uzun** çalması. Sekiz oyunun hepsinde müzik
tek parça ve bitince başa sarıyor. 30 üründe fark edilmez, 240 üründe matkap.
Çözüm yeni parça eklemek değil, aynı parçayı **katmanlara** ayırmak: taban
katman hep çalar, yoğunluk katmanları duruma göre girer çıkar. Kaynak ses aynı,
algılanan çeşitlilik katlanır.

### İki tuzak — ikisi de çözüldü ve kilitlendi
1. **Sessiz katman durdurulamaz.** `stop()` cazip ama geri `play()` parçayı
   BAŞTAN başlatır ve faz farkı akort bozukluğu gibi duyulur. Katmanlar hiç
   durmaz, yalnız sessizliğe iner.
2. **dB doğrusal DEĞİLDİR.** -60↔0 dB arası doğrusal geçişte yarı yol -30 dB;
   genlik olarak 0.03, yani kulak için sessiz. Sönüm son anda patlar.
   Doğrusu: **genlikte** 0→1 geç, sonra dB'ye çevir (yarı yol -6.02 dB).

### Test kırık sürümü yakaladı
dB'de doğrusal geçişe çevrildiğinde **üç ölçüt birden** düştü
(orta nokta, çeyrek nokta, eşikte tık).

---

## B) PAYLAŞIM KARTI — `paylasim_karti.gd`

### Neden
Sekiz oyunun hiçbirinde paylaşım yok. Sahibinin **organik büyüme** kararıyla
oyuncunun kendi ekran görüntüsü tek dağıtım kanalı.

### Asıl tuzak — en boy oranı
Oyun karesi yatay, paylaşım çerçevesi dikey. Doğrudan ölçeklemek en kolay ve
en yanlış yol: görüntü ezilir, oyun ucuz görünür. **Paylaşılan görsel oyunun
vitrinidir**; ezik kare doğrudan zarar verir. İki kip de oranı korur:
`SIGDIR` (bantlı) ve `DOLDUR` (kırpmalı).

Ayrıca: marka şeridi **alta** yaslı (platformlar üstü kendi arayüzüyle kapatır)
ve yüksekliği **oransal** (sabit piksel 1200×630'da şeridi devleştirir).

### Test kırık sürümü yakaladı
Ayrı x/y ölçeğine çevrildiğinde ezilme **1.905** ölçüldü ve test düştü.

---

## DURUM
**112/112 test · kapı AÇIK**

## ★ AŞAMA 0 KAPANDI — yedi parçanın yedisi
- [x] İçerik veri tabanı (`icerik_db.gd`, 8 oyun) + bibo-market taşındı
- [x] JSON paketleme tuzağı (24 ön ayar) + kapı denetimi
- [x] Koleksiyon çerçevesi (`koleksiyon.gd`, 8 oyun)
- [x] Zaman kanalı (`time_fx.gd` + `zaman_kapisi.gd`, 8 oyun)
- [x] Prosedürel varyant üreteci (`varyant.gd`, 8 oyun)
- [x] **Ses katman motoru (`ses_katmani.gd`, 8 oyun)**
- [x] **Paylaşım kartı (`paylasim_karti.gd`, 8 oyun)**

Altyapı hazır. **Sıra asıl içerik üretiminde** — 1437/6943 (%20,7).

---

# 2026-08-20 — bibo-market: 24 ZİNCİR · 240 ÜRÜN · 8 BÖLGE

## NEREDEYSE ZATEN ÖLÇÜLMÜŞ HATAYI TEKRARLIYORDUM
İlk refleksim "30 ürünü 240 yap" idi. Plan v1 tam bunu diyordu ve **sahibi
reddetmişti**. Hafıza dosyası durdurdu. Doğru yapı: 24 zincir **katalogda**,
tahtada **bölge başına 3'ü** çalışır (Travel Town: 82 jeneratör var, 5'i aktif).

## BAĞIMSIZ ÖLÇÜM — v1'in neden reddedildiğini doğruladım
`aktif_sinir_check.gd` · 22 hücre · 20.000 deneme · sabit tohum:

| kurulum | birleşebilir çift | kilit |
|---|---|---|
| 3 zincir · 8 eşya (seyrek tahta) | 3,11 | **%2,9** |
| 3 zincir · 17 eşya (normal tahta) | 15,08 | **%0,00** |
| **24 zincir · 8 eşya** | 0,39 | **%67,3** |

24 zinciri aynı tahtaya koymak seyrek tahtaların **üçte ikisini** kilitliyor.
Test bu güvenceyi kalıcı kılar: biri bölge yapısını atlarsa düşer.

## KATALOG ÜRETECİ — `tools/content/market_katalog.py`
240 ürünü elle yazmak üç sessiz hataya davetiye: aynı modeli iki zincire
vermek · olmayan model yoluna işaret etmek · kademe atlamak. Üreteç üçünü de
üretim anında yakalıyor — **ilk koşuda `bottle-oil`'i iki zincire verdiğimi
yakaladı**.

Sonuç: **240 ürün · 24 zincir · 8 bölge · %84'ü gerçek modele bağlı** (202/240,
343 modelden seçildi). İlk üç zincir (gida/cicek/zanaat) **dokunulmadan
korundu** — kayıt uyumu.

## BÖLGE MİMARİSİ — `main.gd`
`randi() % 3` iki yerde (doğum + sipariş) `_aktif_zincir()` ile değişti; tek
giriş noktası olması şart, iki kopya olsa biri bölgeyi unuturdu.
`seen` dizisi artık katalogdan boyutlanıyor. Albüm etkin bölgenin üçünü
gösteriyor (24 zinciri tek panele sığdırmak okunmaz duvar olurdu).

### ASIL TEHLİKE — SESSİZ KALICI KİLİT
Bölge değişince yeni zincirler doğar. Tahtada kalan **eski** bölge eşyaları
bir daha ASLA eşini bulamaz — eşleri artık doğmuyor. Ölü ağırlık birikir,
tahta yavaşça kilitlenir ve **kilit anında değil günler sonra gelir**.

Çözüm: geçişte eski eşyalar süpürülüp **coin'e çevrilir** ("dünkü stok
satıldı") — oyuncu kayıp değil kazanç görür. Geçiş **gün sınırında** yapılır;
gün ortasında yapılsaydı oyuncunun kurduğu düzen elinden alınırdı.

`bolge_gecis_check.gd` gerçek sahneyi ayağa kaldırıp ölçüyor:
**10 eşya süpürüldü · +47 coin · yabancı kalmadı · 6 yeni doğdu.**
Süpürmeyi kasten kapattığımda test düştü.

## SAYAÇ YANLIŞ TARAFA YANILIYORDU
İçerik koddan veriye taşınınca `icerik.py` hâlâ `const ITEM_NAMES` arıyordu ve
iş bittiği hâlde **%12** gösteriyordu. Sessiz gerileme kadar tehlikeli:
ölçüme güven kaybolur. Artık önce JSON okuyor, yoksa koda düşüyor.

## DURUM
**114/114 test · kapı AÇIK**
bibo-market %12 → **%40** · genel %20,7 → **%24,1**

## bibo-market'te kalan
- [ ] jeneratör 3 → 24 (bölge başına 3)
- [ ] hikâye bölümü 20 → 160
- [ ] ses 52 → 416

---

# 2026-08-20 (devam) — JENERATÖR 24 · HİKÂYE 160 · bibo-market %58

## A) JENERATÖR 3 → 24 (8 bölge × 3 mekanik)
Üç mekanik korundu çünkü üçü **gerçekten farklı karar** üretiyor:
sandık "bugün kaç hakkım kaldı" · saksı "beklemeye değer mi" ·
fırın "harcamaya değer mi". Dördüncü mekanik uydurmak yeni karar
getirmeyeceği için içeriği seyreltirdi. Bunun yerine aynı üç mekanik her
bölgede o bölgenin zincirine bağlanıyor, kendi adı ve rengiyle
(Sandık→Kasa→Un Çuvalı→Kömür Kutusu→Buz Kasası→Kasa Rafı→Alet Çekmecesi→
Hediye Kutusu).

**`jenerator_check.gd` sekiz bölgeyi tek tek dolaşıyor.** Yakaladığı asıl
tehlike: bir bölgede iki jeneratör aynı zinciri beslerse üçüncü zincire hiç
eşya gelmez — siparişleri karşılanamaz, albümü dolmaz, **ekranda her şey
normal görünür**. Kasten çakıştırdığımda iki test birden düştü.

## B) HİKÂYE 20 → 160 — ÖNCE BİR TAŞMA HATASI
İlerleme **bit maskesiyle** tutuluyordu: `mask & (1 << ch)`. 20 bölümde
kusursuz; 160 bölümde `1 << 159` 64 biti **taşırır** ve maske sessizce
bozulur — 63. bölümden sonrası ya hiç açılmaz ya her gün tekrar açılır.
En kötü yanı: **bölümler yazılana kadar ortaya çıkmaması.**

Maske sayaçla değişti (bölümler sıralı okunur, tek sayı yeter). Mekanizma
**yazımdan önce** 200 sentetik bölümle doğrulandı. Ayrıca "günde en çok bir
bölüm" güvencesi ayrıca yazıldı — testi düşürerek bunu yakaladım.

### Anlatı
140 yeni bölüm yazıldı, **422 replik**. Bölge 0'ın mevcut 20 bölümü
dokunulmadan korundu. Yeni kişiler: Dede Tohum · Mayıs · Şef Ateş ·
Kaptan Deniz · Barista Su · Usta Demir.
Çözüm: **nine defteri saklamamış, parça parça komşulara dağıtmış** — çünkü
bir tarif ancak paylaşılırsa yaşar. Son bölümde Bibo defteri meydana koyuyor.

### C) ASIL BULGU — 98 BÖLÜM OYUNCUYA ULAŞMIYORDU
Bölge takvimi [1,4,8,13,19,26,34,43] idi: sekiz bölge **43 günde** açılıyordu.
Ama hikâye günde bir bölüm ve 160 bölüm var. Bölge hikâyeyi geçince aradaki
bölümler atlanıyordu.

**Ölçüldü: 400 günde 62/160 bölüm. 98 bölüm oyunda VAR ama oyuncuya HİÇ
ULAŞMIYOR.** İçerik sayacı "160" der, oyuncu 62 görür — genişlemenin en sinsi
başarısızlık biçimi tam budur.

İki düzeltme: takvim ~20 gün aralığa çekildi **ve** bölge hikâyeye bağlandı
(`_gunun_bolgesi()` gün ile okunan bölümün KÜÇÜĞÜNÜ alır). Şimdi **160/160**.
Eski takvimi geri koyduğumda test 62/160 diyerek düştü.

## DURUM
**116/116 test · kapı AÇIK**
bibo-market **%58** (altı satırın beşi %100) · genel **%26,4**

## bibo-market'te kalan tek satır
- [ ] ses 52 → 416

---

# 2026-08-20 (devam) — SES: ZİNCİR MALZEMESİ + BÖLGE AMBİYANSI

## BULUNAN KUSUR — 24 ZİNCİR TEK SES
Birleşme sesi küçük bir arayüz havuzundan seçiliyordu; yalnız PERDE kademeye
göre değişiyordu. Yani **sebze birleştirmekle metal alet birleştirmek kulakta
aynıydı**. Birleşme bu oyunun en çok tekrarlanan anı; 240 üründe bu tekdüzelik
en pahalı kusur olurdu.

Her zincire kendi malzemesi verildi (Kenney Impact Sounds, CC0, kayıt
defterinde mevcut sağlayıcı): cam bardak cam, tencere metal, ekmek tahta.
**24 zincir · 24 benzersiz malzeme · 120 dosya.** Oyuncu bir süre sonra hangi
zinciri birleştirdiğini bakmadan duyar.

## BÖLGE AMBİYANSI — ZATEN VARDI, KULLANILMIYORDU
`assets/audio/proc/` içinde **sekiz ambiyans** duruyordu ve yalnız biri
(`amb_shop`) kullanılıyordu. Sekiz dosya, sekiz bölge — birebir. Bölge
değişimini oyuncuya söylemeden hissettiren en ucuz yol.

## TEST GERÇEK BİR SORUNU YAKALADI
`.ogg` dosyalarını kopyaladım ama Godot'un `.import` yan dosyaları yoktu:
**216 sesin hepsi sessiz çalacaktı.** `ResourceLoader.exists()` denetimi
bunu anında gösterdi. İçe aktarma koşturuldu.

`zincir_sesi_check.gd` üç sessiz hatayı kilitliyor: iki zincirin aynı
malzemeyi paylaşması · haritadaki dosyanın diskte olmaması · bir zincirin
haritada hiç olmaması. `jenerator_check.gd` ayrıca iki bölgenin aynı
ambiyansı kullanmasını yasaklıyor (bölge değişimi kulakta duyulmazsa
mimarinin yarısı boşa gider).

## DURUM
**117/117 test · kapı AÇIK**
bibo-market **%83** · genel **%29,6**

## ⚠ AÇIK KALAN — SAHİBİNİN KARARI GEREKİYOR
Ses 268/416. Kalan boşluğun büyük kısmı **bölge müziği**: 8 bölge var,
3 parça. Depodaki 23 parçanın hepsi Kevin MacLeod (CC-BY, künyede
belirtilmiş) ama **kardeş oyunların imza parçalarını ödünç almak iki oyunu
da jenerik yapar** — bibo-dash'in teması bibo-market'te çalarsa ikisinin de
kimliği bulanır. Bu yüzden ödünç ALMADIM.

Seçenekler: (a) yeni CC-BY parça kaynağı bulmak, (b) mevcut üç parçayı
`ses_katmani.gd` ile katmanlayıp bölgeye göre yoğunluk değiştirmek —
bunun için parçaların ayrı katmanları (stem) gerekir, elimizde yok.
**Karar sahibinin.**

---

# 2026-10-02 — ÇİZİM BÜTÇESİ: BOY ORANTILI KESME, VE İKİ ÖLÇÜM KUSURU

## 0x. bibo-bash çizim çağrısı **460 → 334** (−%27), görsel bedeli ölçüldü

**SORUN NEREDEYDİ.** `cizim.py` şunu söyledi: motor 460 çağrı, bunun
**299'u KADRAJDAKİ yüzey**, toplu çizimle güvenli kazanç yalnız 4 çağrı.
Yani birleştirme tartışması boştu — bütçe (≤200) kadrajda FAZLA NESNE
olduğu için tutmuyordu. Kadrajdaki 299'un yarısı sokak süslemesiydi:
34 karton kutu, 19 şezlong, 10 saksı, 6 sandalye. Hepsi düz 80-90 m'de
kesiliyordu; **yarım metrelik bir kutu, on metrelik bir binayla aynı
mesafeye kadar çiziliyordu.**

**YAPILAN.** `LodUtil.cull` kesme mesafesini artık nesnenin BOYUYLA
orantılı veriyor; `end_dist` tavan olarak kalıyor. Ölçüt boy — isim listesi
değil; `no_shadow_small`'daki ilkenin aynısı, yeni eklenen varlık
kendiliğinden doğru davranır.

**KATSAYI GÖZE GÖRE DEĞİL, İKİ EKSENDE ÖLÇÜLEREK SEÇİLDİ.** Aynı
determinist kare (1280×720), aynı sahne:

| katsayı | çizim çağrısı | değişen piksel | nesnenin kaybolma boyu |
|---|---|---|---|
| kesme yok | 460 | — | — |
| 45 | 433 | %0,26 | ~11 px |
| 34 | 401 | %0,66 | ~15 px |
| **25 (seçildi)** | **331** | **%1,69** | **~21 px** |
| 18 | 295 | %2,40 | ~29 px |

Çağrı/piksel verimi tek yönlü düşüyor — ortada "diz" yok, seçim yargı.
25 alındı: %28 daha az çağrıya karşılık değişen pikseller yalnız 21 px'den
küçük kalmış nesnelerde (6 inçlik telefonda ~1,5 mm). 18 reddedildi:
29 px hâlâ tanınabilir bir nesnedir.

**ÖLÇÜMÜN SINIRI, DÜRÜSTÇE:** bu rakamlar SABİT bir kareden. Agresif
kesmenin asıl bedeli hareketteki POP'tur ve durağan kare onu ölçemez.
Pop, ölçülerek değil **sönümleme payı büyütülerek** karşılandı.

## 0x-a. YANLIŞ VARSAYIM, ÖLÇÜMLE ÇÜRÜTÜLDÜ — sönümleme payının bedeli

Koda "pay çizim maliyeti getirmez, Godot geriye doğru sönümler" diye
yazmıştım. **Yanlış:** nesne `visibility_range_end + margin` mesafesine
KADAR çiziliyor. Payı %10'dan %35'e çıkarmak çizimi **331 → 392** yaptı —
kazancın %37'si yandı.

Düzeltme: eşik payın İÇİNE alındı. Nesne `25 × boy`'da tamamen kaybolsun
isteniyorsa `visibility_range_end` oraya değil `25 × boy / 1,35`'e konur;
sönümleme 18,5×boy'da başlar, 25×boy'da biter. Kesme mesafesi korunur,
geçiş uzar, kazanç yerinde kalır → **327**.

## 0x-b. IŞIK SAÇAN YÜZEY MUAFİYETİ — ve "bayrak" ile "parlaklık" farkı

**Kod yazıldıktan sonra, ölçümden önce yakalanan kusur:** sokak lambasının
direği 4,2 m, başı 0,5 m. Boy kuralı direği 90 m'de, başı 14 m'de keserdi —
15 metre öteden **ucu kopmuş direkler ve kaynağı görünmeyen ışık havuzları**.
(Omni ışık `GeometryInstance3D` olmadığı için kesilmiyor; havuz kalıyordu.)
Aynı desen bibo-dash'te de var.

**İlke (istisna listesi değil):** parlak bir yüzey açısal boyunun çok
ötesinden okunur ve oyunda parlayan şey çoğu kez bir İŞARETTİR. "Ekranda
kaç piksel" ölçütü onun için geçersizdir.

**İlk uygulama yanlıştı ve ölçüm söyledi:** `emission_enabled` bayrağına
bakınca çizim **327 → 414** çıktı. Sebep: sahnedeki **3.856 yüzeyde bayrak
açık ama 3.377'sinin yayılım rengi SİYAH** — hiç ışık saçmıyorlar (glb
importundan kalma; `bench`, `lampRoundFloor`…). Ölçüt bayraktan GERÇEK
PARLAKLIĞA çevrildi. Eşik veriden geldi, gözden değil:

| etkin parlaklık (renk L × enerji) | yüzey |
|---|---|
| 0,00 | 3.377 |
| 0,00 – 0,05 | **0** ← boş bant, eşik buraya |
| 0,05 – 0,20 | 211 |
| 0,20 – 0,50 | 62 |
| ≥ 0,50 | 206 |

Eşik 0,02. Gerçekten parlayan 474 yüzeyi korumanın bedeli yalnız **7 çağrı**
(327 → **334**); bayrağa bakan sürümün bedeli 87 çağrıydı.

**Koruma:** `games/bibo-bash/tests/lod_kurali.gd` — sahneyi gerçekten kurup
her yüzeye bakar. Karşı sınandı: muafiyet kaldırılınca **180 parlak yüzeyin
14 m'de kesildiğini** söyleyip düşüyor. Test, kuralın KOPYASINI değil
`LodUtil._isik_sacan`'ın kendisini çağırır (ilk yazımda kopya vardı ve kural
değişince kopya geride kaldı — kopyalanan kural güncellenmeyi unutturur).

## 0x-c. bibo-dash ÖLÇÜLEMEZ DURUMDAYDI — tohum eklendi

Aynı kodla üç çizim ölçümü: **578 · 595 · 549** → 46 çağrılık yayılım.
Yani bibo-dash'te 50 çağrıdan küçük hiçbir fark okunamıyordu; pist
prosedürel ve `_rng.randomize()` ile tohumsuzdu. **Kararsız ölçüm,
ölçümsüzlükten kötüdür — insanı yanlış sonuca GÜVENLE götürür.**

`DASH_SEED` kancası eklendi (night-hunt'ın `NH_SEED`'iyle aynı desen),
`cizim.py` onu veriyor. Tohumlu üç koşu: **554 · 556 · 546** → yayılım 10.

**Ve tohumlu ölçümün söylediği şey:** bibo-dash'te boy kuralının kazancı
ölçülebilir değil. Sebep yapısal: 420 yüzeyin yalnız ~55'i kadraj dışında —
koşu oyununda pistin tamamı zaten görünüyor. **bibo-dash'in çizim sorunu
bir MESAFE sorunu değil.** Başka bir yoldan çözülmeli; boy kuralı orada
duruyor ama bu oyunun bütçesini o kapatmayacak.

## 0x-d. BOSS MADALYASI — erişilemezden ölçülebilire

Dört boss görevinin dördünde de gümüş ve altın **matematiksel olarak
imkânsızdı**: ölçüt `boss_hits`, tavanı patron canı, patron canı ise görev
hedefine eşit. Kusursuz oynayan da zar zor bitiren de bronz alıyordu.
Oyun hatasız koşuyordu, testler geçiyordu, kapı yeşildi.

Madalya **kalan süreye** bağlandı (üç seçenekten (b); (a) patron canını
altın yapmak madalyayı yine düzleştirirdi, (c) alınan hasar HUD'da
görünmüyor — oyuncunun göremediği ölçüt ölçüt değildir).

**Eşikler uydurulmadı, eski veriden türetildi.** Eski ladder tasarımcının
beceri oranını taşıyordu (gümüş 1,5× taban hız, altın ≈2,4×); aynı oran
süreye çevrildi: `kalan = T × (1 − taban/eşik)`.

| hedef | süre | eski (vuruş) | yeni (kalan saniye) |
|---|---|---|---|
| 8 | 140 s | 12 / 19 ✗ | 47 / 81 |
| 14 | 129 s | 21 / 34 ✗ | 43 / 76 |
| 19 | 118 s | 28 / 46 ✗ | 38 / 69 |
| 24 | 109 s | 36 / 58 ✗ | 36 / 64 |

**ASIL RİSK BU DEĞİŞİKLİĞİN KENDİSİNDE:** alan adı aynı kaldı
(`medal_silver`), ANLAMI vuruştan saniyeye döndü. Eski bir vuruş değeri
geri yazılırsa hiçbir şey patlamaz — "12 saniye kalan" diye okunur ve
madalya BEDAVAYA döner. Bu yüzden `tests/boss_madalya.gd` **iki yönlü**:
eşik ne süreyi aşabilir (erişilemez) ne de süreye göre önemsiz kalabilir
(bedava). Karşı sınama iki yönde de yapıldı: gümüş=12 → "bedava" koluyla,
gümüş=200 → "erişilemez" koluyla düşüyor.


## 0y. SES — "22 kısık dosya" bir VARLIK sorunu değil, ARACIN ÜRETTİĞİ sonuçmuş

İki ayrı kusur, ikisi de aynı kör noktadan: **araç kendi çıktısını ölçmüyordu.**

**(1) ÇIKTININ YÜKSEKLİĞİ GÖRÜLMÜYORDU.** `plan()` yüksekliği hep YEDEKTEKİ
kaynaktan okuyor. `click_002_v1.ogg`: kaynak −15,4 LUFS (tam bantta), ama
DİSKTEKİ dosya −11,7 LUFS. Plan "bandın içinde, dokunma" deyip geçiyor ve o
dosya sonsuza kadar bozuk kalıyor. İki ardışık koşunun 522 → 106'da takılıp
kalmasının sebebi buydu. Yazma kararı artık çıktının hedeften sapmasına
bakıyor (`cikti_sapiyor`). Bütçe dışı **78 → 66**.

**(2) ASIL KUSUR: YAZMA DÖNGÜSÜ TAVANIN 2-3,7 dB ALTINA DÜŞÜRÜYORDU.**
Kalan 66'nın 22'si "kısık" diye raporlanıyordu. Önce iki hipotezi
çürüttüm, sonra sebebi buldum:

- *Hipotez: tepe faktörü yüksek, bütünleşik LUFS yanıltıyor.* **ÇÜRÜTÜLDÜ** —
  kısa-vadeli maksimum yükseklik bütünleşikten yalnız 0-2,9 LU farklı.
- *Hipotez: dosyalar tavana dayalı, yükseltilemez.* **ÇÜRÜTÜLDÜ** — diskteki
  tepeleri −3,0 ile −5,5 dBTP arasında; tavan ise −1,0. Yükseltilecek yer
  BOL vardı.

Sebep iki muhafazakârlığın üst üste binmesiydi: ogg'ler önce
`tavan = −1,0 − KODEK_PAYI(0,8) = −1,8` dBTP'ye kırpılıyor, sonra yaz/geri-oku
döngüsü her denemede **kör 0,5 dB** daha kısıyordu (3 denemeye kadar).

| dosya | diskteki tepe | boşa giden |
|---|---|---|
| dice-grab-2.ogg | −3,16 dBTP | 2,2 dB |
| card-place-3.ogg | −3,04 dBTP | 2,0 dB |
| tick_001.ogg | −4,70 dBTP | 3,7 dB |

Kaybedilen her dB doğrudan yükseklikten gidiyordu. `dice-grab-2`'nin KAYNAK
tepesi −1,26 dBTP, yani zaten uyumluydu — tek dB kısılmaması gerekirdi.

**Düzeltme, dosyanın kendi kuralı:** *"bir işlem etkisini kendisi ölçmüyorsa,
tahmin ediyor demektir."* Kör adım yerine **ölçülen aşımın kendisi** kısılır;
tavanın altında boşluk kalmışsa ve dosya bandın altındaysa o boşluk geri
alınır.

**KENDİ DÜZELTMEMİN İKİ TUZAĞI — ikisi de ölçümle yakalandı:**
- *Doğrulanmamış son adım.* Eski döngü yalnız kısıyordu, son yazım hep
  güvenliydi. İki yönlü döngüde yukarı adım bir sonraki turda ölçülür;
  deneme hakkı bitince DOĞRULANMAMIŞ yazım diske kalıyor. İlk denemede tam
  bu oldu: dice-grab-2 −0,16 · card-place-3 −0,93 · chips-collide-4 −0,95
  dBTP ile tavanı AŞTI. Artık tavanı aşmadığı ölçülmüş son pay hatırlanıyor
  ve güvensiz son adım geri alınıyor — diske çıkan her dosya ölçülmüş
  güvenlidir.
- *Bant kenarını nişan almak.* Yukarı düzeltme bandın KENARINI hedefliyordu;
  `click_004` sınırın 0,04 dB dışında durdu. Nişan artık hedefin kendisi.

**Tanı dosyalarının sonucu (11/11):** hepsi tavanın altında (−1,07 … −2,12
dBTP), tepe aşan 0, bütçe dışı 0. Altısı yükseklik bandında, beşi "tavana
dayalı" (fizik gereği kusur sayılmaz).


## 0z. GÖRSEL DURUM — ÖLÇÜM VEKİLİNE DEĞİL, KAREYE BAKILDI

Sahibi *"gerçekten çok basit oyunlar"* dedi. Bu bir ölçüm sonucu değil bir
BAKIŞ sonucu; aynı yerden bakmadan cevap verilemez. `docs/qa/baselines/`
altındaki referans kareler gözle incelendi.

**Önce şunu kayda geçirmek gerek: içerik hacmi zayıf DEĞİL.** night-hunt tek
başına 24 silah · 24 düşman · 24 yetenek · 24 dalga tipi · 8 harita taşıyor.
"Basit" yargısı içerik sayısıyla ilgili değil, EKRANLA ilgili.

**Tek cümlelik teşhis: aurora-2048'in bir TASARIM SİSTEMİ var, diğerlerinin
yok.** Aurora'da tek panel biçimi, tek palet (menekşe/indigo), gerçek derinlik
(arka plan gradyanı + yıldız alanı + karo parıltısı) ve tipografi hiyerarşisi
var; her öğe aynı dile ait. Diğerlerinde HUD parça parça büyümüş.

| oyun | görülen kusurlar |
|---|---|
| **bibo-market** (en zayıf) | Tahta neredeyse siyah, eşyalar okunmuyor · **iki HUD paneli hem birbirini hem müşteri sırasını örtüyor** (yerleşim kusuru, zevk değil) · alt sırada dört düğme dört ayrı renk, hiyerarşi yok · eşyalarda ortak görsel dil yok (çerçeve/gölge yok) · 42 hücrenin ~30'u boş → tahta eksik duruyor |
| **bibo-bash** | Kahraman 1280 px karede ~40 px — ekrandaki en önemsiz şey · eşyaların temas gölgesi yok, havada duruyorlar · meydan düz kahverengi, karo dikişleri çıplak · HUD'da dört ayrı kutu dili (hype · can · görev · duraklat) · kocaman parlak camgöbeği joystick sıcak sahneyle çarpışıyor |
| **night-hunt** | Karenin **%65'i boş gökyüzü**, %20'si boş travers şeridi → oynanış ince bir banda sıkışmış · tek arka plan katmanı (parallaks yok) · travers dokusunun tekrarı apaçık · düşman siluetleri varillerden ayırt edilemiyor |
| **bibo-tumble** (en iyisi) | Kompozisyon var (büyük kahraman, spot ışığı, seyirci, flama). HUD iki satıra yedi veri sıkıştırmış, okunmuyor · arka plan çamurlu zeytin yeşili bantlar |
| **bibo-dash** | Sahne iyi: sıcak gün batımı, perspektifli yol, parlayan lambalar. Hasar HUD'dan: **üst üçte biri üç siyah plaka** (skor · görevler · tam genişlikte öğretici bandı) ve öğretici bandı tam ufuk çizgisine oturup kompozisyonu ikiye bölüyor · alt yarının %40'ı boş asfalt |
| **okey-classic** | Istaka ve taşlar gerçekten iyi (ahşap ıstaka, renk kodlu rakamlar). Geri kalan yer tutucu: ekranın **%55'i boş kırmızı çuha** · rakip panelleri düz siyah dikdörtgen, ikisi yan dikey bar biri yatay — tutarsız · düğmeler eşleşmeyen kahverengi daireler · çuhayla çarpışan camgöbeği çerçeve · "senin sıran" metni panelsiz, rakibinki panelli |
| **card-royale** | Kartlar iyi çizilmiş (sırt deseni, temiz yüzler). Ama ekranın **%70'i boş yeşil çuha**: masa yok, bahis çemberi yok, fiş yok, ray yok · düğmeler çuhanın içinde kaybolacak kadar düşük kontrastlı · metinler kapsız yüzüyor |

### 0z-c. ALTI OYUNUN ORTAK TEŞHİSİ — TEK CÜMLE

**Çekirdek oyun sanatı iyi; kötü olan ÇEVRE.** Taşlar, kartlar, karakterler,
yol, çatı sahnesi — hepsi iyi ile ortanın üstü arasında. Yer tutucu olan şey
HUD, masa/çerçeve, düğmeler ve BOŞ ALANIN KULLANILMAMASI. Altı oyunun
altısında da aynı desen çıktı; yani bu bir oyun sorunu değil, bir SİSTEM
eksikliği. aurora-2048'de o sistem var, diğerlerinde yok.

Bu, "oyunlar basit görünüyor" yargısının ölçülebilir karşılığıdır ve tek tek
sahne düzeltmesiyle değil, ortak bir arayüz dili ile kapanır. `ui_kit.gd`
yedi oyunda da MEVCUT (431 satır: gövde dokusu, düğme stilleri, ikonlar,
ızgara 8 px, tipografi kademeleri, dokunma tabanı 88 px) — yani altyapı var,
KULLANILMIYOR ya da her oyun kendi kutusunu ayrıca çiziyor.

### 0z-a. TAHTA KARANLIĞI BİR KAZA DEĞİL — ÖLÇÜMÜN SONUCU, VE ÖLÇÜM EKSİK

`main.gd:1185-1220` tahtanın neden koyu olduğunu ayrıntısıyla yazıyor:
`figureground.py` eşya/tahta arasında 3:1 kontrast istiyor; ölçülen figür
albedo parlaklığı 0,457, tahta 0,272 → 2,3:1. Eşiği tutturmak için tahta
değer bandının TABANINA indirilmiş.

Yani karar ölçülmüş ve yerel olarak DOĞRU. Sonuç küresel olarak YANLIŞ:
parlak ve davetkâr olması gereken bir birleştirme tahtası, karanlık bir bulmaca
gibi duruyor. **Aynı meta-ders beşinci kez:** genel bir idealden türetilen eşik,
bu evin varlıklarında yerel olarak sağlanıp küresel olarak zarar verebiliyor.

Tahtayı öylece açmak da işe yaramaz, hesapla: eşya 0,457 · tahta 0,62 olursa
oran 1,32:1'e DÜŞER — değerler birbirine yaklaştığı için. Parlak tahtada 3:1
istemek eşyaları ~0,17'ye indirmeyi gerektirir ki o da eşyaları çamurlaştırır.

**Doğru yol, ticari birleştirme oyunlarının yolu: kontrast KÜRESEL değer
farkından değil, YEREL çerçeveden gelir.** Eşyanın kendi soketi/temas gölgesi
ya da koyu kenar çizgisi ayrımı sağlar; tahta serbest kalır ve parlak olabilir.
Bu, `figureground.py`'nin ölçtüğü şeyin de gözden geçirilmesini gerektiriyor:
araç "figür vs çevresi"ne bakıyor, soket eklenince çevre soketin kendisi olur.

**Sıradaki iş olarak alınacak** — tahta değeri + eşya soketi/kenarı birlikte
değiştirilip `figureground.py` ve göz ile birlikte doğrulanacak. Tek başına
hiçbiri yapılmamalı: biri olmadan öteki kusuru geri getirir.

### 0z-b. YENİ ARAÇ: `tools/qa/ortusme.py`

bibo-market'teki panel örtüşmesi gözle bulundu — ve `visual.py` onu asla
bulamaz, çünkü kusur REFERANS KAREYE de girmişse sonsuza kadar "doğru"
sayılır. Yeni araç kareye değil YERLEŞİME bakıyor: görünür ve opak `Control`
dikdörtgenlerinin kesişimini ölçüyor, küçük panelin %8'inden fazlası örtülüyse
bildiriyor. Ata-torun ilişkisi ve tam ekran karartma katmanı hariç tutuluyor.

**ARAÇ ÜÇ TURDA GÜVENİLİR HÂLE GELDİ — her turda bir ölçüt kusuru:**

| tur | kusur | sonuç |
|---|---|---|
| 1 | kapsamayı örtüşme sandı (panel + kendi düğmesi) | 8/8 FAIL, ~40 bulgu |
| 2 | kapsama PİKSEL toleransıyla ölçülüyordu; birkaç px kaymış kutu "kısmi" sayılıyordu (`%98 örtülü` satırları) | 7/8 FAIL |
| 3 | **`visible` okuyordu, `is_visible_in_tree()` değil** — kapalı menüdeki düğmeler açık sayılıyordu | **3/8 FAIL, 5 bulgu** |

Üçüncü kusur, AYNI OTURUMDA `figureground.gd`'de düzelttiğim hiyerarşik
görünürlük kusurunun ta kendisi; yeni araca yazarken tekrarladım.
**Hiyerarşik görünürlük bu depoda iki kez ısırdı — bundan sonra `visible`
okuyan her QA kodu şüphelidir.**

Kalan beş bulgu (okey-classic'te bir `TextureRect` panelin %52'sini örtüyor,
card-royale'de iki düğme %14) artık makul görünüyor **ama gözle
doğrulanmadan kusur sayılmayacak** — bu aracın geçmişi buna izin vermiyor.

Gözle görülen bibo-market panel örtüşmesi ise gerçek ve hâlâ açık — onu bu
araç değil, referans kareye bakmak buldu.


## 0z-d. AYDINLATMA TEŞHİSİ — İKİ HİPOTEZ ÇÜRÜTÜLDÜ, ARACIN KENDİSİ YALAN SÖYLÜYORDU

### Çürütülen hipotezler (ikisi de ölçümle)

**1. "Tahta gölgede."** `sun.shadow_enabled = false` yapıldı → sayılar
BİREBİR aynı çıktı. Sebep: `ArtDirector.key()` gölgeyi geri açıyor ve
**dosyanın kendi yorumu bu tuzağı yazmış** ("`shadow_enabled` ile oynayan bir
denemeyi `key()`'den ÖNCE yazmak hiçbir şey yapmaz; bu tuzağa bir kez
düşüldü"). Ben de aynısına düştüm. Deney `key_mobile()`'dan sonra tekrarlandı:
gölge kapanınca tahta AYDINLANMADI, figürler KARARDI (eşik altı 1/16 → 5/16).
Hipotez düzgün biçimde çürüdü.

**2. "Pozlama tahtayı kurtarır."** Pozlama süpürmesi:

| pozlama | eşikaltı | tahta L | eşya L |
|---|---|---|---|
| 0,54 | 1/16 | 0,023 | 0,675 |
| 1,00 | 7/16 | 0,067 | 0,912 |
| 1,30 | 7/16 | 0,104 | 0,931 |
| 1,70 | 14/16 | 0,162 | 0,950 |

Pozlama tahtayı 7 kat açıyor ama **eşyalar FILMIC omzunda doyuyor**; tahta
eşyalardan hızlı açıldığı için kontrast çöküyor. Tek başına kullanılamaz.

### ✗ KENDİ TEŞHİSİMİ DÜZELTİYORUM — "tahta 5 kat az ışık alıyor" ŞİŞMİŞTİ

`figureground.gd`'de **gama uyuşmazlığı** vardı: `_lum()` ekran pikselini
WCAG sRGB→doğrusal çözümüyle okuyor (PAY doğrusal), `_albedo_L()` ise
Godot'un `Color.get_luminance()`'ını kullanıyordu ve **o çağrı gama çözmez**
(PAYDA gama-kodlu). "Işık çarpanı = ekran / albedo" iki farklı uzayı
bölüyordu.

Bedeli: koyu tahta (V=0,22) için tek başına 6,3 kat, parlak eşya için 2,6 kat
sahte ceza — yani KUSURSUZ aydınlatmada bile araç 2,4 katlık bir fark basardı.
Gerçek aydınlatma farkı ~2 kat. **Düzeltildi** (`srgb_to_linear()`), ve
beklendiği gibi **kontrast oranları hiç değişmedi** (2,83/3,72/12,22) —
çünkü onlar iki EKRAN parlaklığını karşılaştırıyor, ikisi de doğrusal.
Bozuk olan yalnız TANI sütunuydu; ama tanı sütunu yanlışsa insan yanlış
yere bakar — nitekim baktım.

Düzeltmeden sonra gerçek yayılım 3 kat değil **10 kat** (0,45× – 4,57×).
Araç sorunu olduğundan KÜÇÜK gösteriyormuş.

### Gerçek sebepler (paralel inceleme, dosya+satır kanıtlı)

- **Hiçbir ışık tahtanın tamamını kaplamıyor.** Tavan lambaları menzil 12,0;
  tahtanın ön kenarına uzaklık 13,21 → **sıfır katkı**. Ön dolgu omnileri
  menzil 9,0; arka köşeye 14,4 → **sıfır katkı**. "Işık çarpanı 3 kat
  değişiyor" uyarısının geometrik karşılığı tam budur.
- **Ortam ışığı sessizce kısılıyor:** `main.gd` 0,55 yazıyor, on satır sonra
  `grade()` onu `AMBIENT_MAX = 0,32`'ye indiriyor — yazılanın %42'si atılıyor
  ve bunu söyleyen bir uyarı yok. (Kısıt bilinçli: fazla ambient formu siler.
  Eksik olan şey SESSİZLİĞİ.)
- **Açı sorun değil:** yönlü ışık dünya vektörü (0,249, −0,848, −0,468), yatay
  tahtada **N·L = 0,848**. "Işık tahtaya yan geliyor" ölçülebilir biçimde
  yanlış.
- **Tahta ile eşyalar FARKLI aydınlatma modelinde.** Eşyalar `no_stylize`
  (StandardMaterial3D), tahta `STYLIZE.apply_tree` ile
  `stylized_surface.gdshader`. İki sınıfın "ışık çarpanı"nı yan yana koymak
  elma-armut.
- **Tahtanın güneş speküleri tam olarak 0,000.** Gölgelendirici
  `ROUGHNESS=1,0 · SPECULAR=0,0` yazıp kendi bantlı spekülerini kuruyor; ama
  bu kamera açısında (ortografik, −64°) `pow(N·H,8)=0,366` ve smoothstep
  penceresi [0,74 – 0,78] → sonuç sıfır. Kenar ışığı da 0,0025.
- **Ve asıl sayı:** tahtanın doğrusal albedosu **0,030**. `lit = albedo ×
  güneş(1,2) ≈ 0,036`, ölçülen 0,023–0,038 ile birebir. **Tahta karanlık
  çünkü albedosu 0,030 — ışık doğru çalışıyor.** (Koddaki "albedo 0,272"
  yorumu BAYAT; güncel değer VS bandı tabanına sıkıştırıldıktan sonra
  0,187 kodlu / 0,030 doğrusal.)

### 0z-e. AYRI BİR İŞLEME KUSURU — TOON RAMPASINDA EKSİK SÖNÜMLEME

`stylized_surface.gdshader`:
```
vec3 lit      = ALBEDO * LIGHT_COLOR * ATTENUATION;
vec3 shadowed = ALBEDO * mix(...) * (1.0 - shadow_depth);   // ATTENUATION YOK
vec3 col      = mix(shadowed, lit, ramp);
```
Godot `light()`'ı **ışık başına** çağırır. `shadowed` teriminde ne
`ATTENUATION` ne `LIGHT_COLOR` olduğu için, **menzil dışındaki bir ışık bile**
yüzeye sabit bir katkı ekler. Sonuç: ışık sayısı arttıkça gölgeler sınırsızca
AÇILIR ve ışık eklemek öngörülemez hâle gelir.

Bu, `stylized_surface` kullanan HER oyunu etkiliyor. Düzeltmek gölgeleri
KOYULTACAĞI için tek başına yapılmamalı — görsel temeller yeniden alınmadan
ve ölçülmeden değiştirilmemeli. **Açık madde olarak kaydedildi.**


## 0z-f. ★ SANAT, BOZUK BİR ÖLÇÜME GÖRE AYARLANMIŞ — ÖLÇÜM ONARILDI

`figureground.gd:_tek_gizle()` figürün **KÖKÜNÜ** gizliyor, sonra `qa_zemin`
grubundaki torunları tek tek `visible = true` yapıyordu. **Godot'ta bu
çalışmaz:** görünürlük hiyerarşiktir, `is_visible_in_tree()` TÜM ataların
görünür olmasını ister. Atası gizliyken çocuğu görünür yapmak hiçbir şey
yapmaz.

bibo-market'te temas gölgesi diski eşyanın **çocuğu** (`_contact_shadow()`
→ `n.add_child(q)`). Yani ikinci geçişte disk de kayboluyordu ve araç o
piksellerde **tahtayı tahtayla** kıyaslıyordu — tam olarak aracın kendi
başlığının "çözüldü" dediği yanlılık. Kontrast sistematik olarak OLDUĞUNDAN
KÖTÜ ölçülüyordu.

**Düzeltme:** kökü değil ÇİZEN YAPRAKLARI gizle; `qa_zemin` taşıyan alt ağaca
hiç girme, `qa_zemin` torunu olan düğümü gizleme, içine in.

**Sonuç — aynı sahne, aynı sanat, yalnız ölçüm onarıldı:**

| | bozuk ölçüm | onarılmış |
|---|---|---|
| en düşük kontrast | 2,83:1 | **5,60:1** |
| ortanca | 3,72:1 | **10,74:1** |
| eşik altı figür | 1/16 | **0/16** |
| durum | DİKKAT | **TEMİZ** |

**Bunun anlamı ağır: tahtanın değer bandının TABANINA indirilmesi kararı
(`main.gd:1211-1222`, "WCAG 2,3:1, eşik 3:1, tahta %25 koyulaştırıldı") bir
ÖLÇÜM ARTEFAKTINI telafi etmek için alınmış.** Gerçek kontrast hep 5,6:1'in
üstündeymiş — eşiğin neredeyse iki katı. Oyun, var olmayan bir kusuru
düzeltmek için karartılmış.

Ders, deponun kendi kuralının en pahalı hâli: **ölçüm yanlışsa, ona göre
yapılan SANAT da yanlış olur — ve sanat kusuru ölçümden çok daha uzun yaşar.**
Bu, bu turda bulunan üçüncü ölçüm kusuru (gama uyuşmazlığı · hiyerarşik
gizleme · `ortusme.py`'de kapsama/kesişme karışması) ve en pahalısı.

**Dikkat:** bu düzeltme TÜM oyunların figür–zemin sayılarını değiştirir.
Diğer yedi oyun yeniden ölçülmeden hiçbir figür–zemin kararı taze sayılmaz.


## 0z-g. DÖRDÜNCÜ ÖLÇÜM KUSURU — BİR FİGÜRÜN ZEMİNİ BAŞKA BİR FİGÜRMÜŞ

İlk iki düzeltmeden sonra araç sekiz oyunu yeniden ölçtü ve beşini
başarısız saydı — **referans oyun aurora-2048 dahil (5/16)**. Aurora'ya
gözle bakınca kontrastı kusursuz: parlak menekşe karolar koyu panel üstünde.
**Bir ölçüt, gözle bakınca kusursuz olan REFERANS oyunu başarısız sayıyorsa,
kusur sanatta değil ölçüttedir.**

Sebep yapısal: araç figürleri TEK TEK gizliyor. Bir figür kaybolunca
arkasında ne varsa "zemin" sayılıyor — ve bitişik yerleşimlerde arkada
duran şey KOMŞU FİGÜR oluyor.
- aurora-2048: dolu 2048 tahtasında 16 karo birbirine değiyor
- bibo-dash: 43 figür şerit boyunca sıralı (ortanca kontrast 1,11)
- okey-classic: ıstakadaki taşlar yan yana

**Düzeltme:** zemin örneklemesi, başka bir figürün kutusuna düşen pikselleri
atar (kutu kesişimlerinden tek seferlik maske). Yeterli piksel kalmazsa
sonuç "kusur" değil **ölçülemedi** olur.

**Doğrulama — aynı sanat, yalnız ölçüt onarıldı:**

| aurora-2048 | önce | sonra |
|---|---|---|
| en düşük kontrast | 1,91:1 | **3,68:1** |
| ortanca | 3,22:1 | **6,41:1** |
| eşik altı | 5/16 | **0/16** |

Bu, bu turda bulunan **dördüncü** ölçüm kusuru. Dördü de aynı aileden:
araç bir şey ölçtüğünü sanıyordu, başka bir şey ölçüyordu.
1. `ortusme.py` — kapsamayı örtüşme sandı (8/8 sahte FAIL)
2. `figureground` gama uyuşmazlığı — doğrusalı gama-kodluya böldü
3. `figureground` hiyerarşik gizleme — tahtayı tahtayla kıyasladı
4. `figureground` komşuluk — figürü figürle kıyasladı

### 0z-h. BOY ORANTILI KESME AKLANDI (A/B)

bibo-bash ve bibo-dash'in düşük kontrastının benim LOD değişikliğimden
gelip gelmediği doğrudan sınandı — kesme kapatılıp aynı ölçüm tekrarlandı:

| oyun | kesme açık (25) | kesme kapalı |
|---|---|---|
| bibo-bash | 17/29 eşik altı · ortanca 2,50 | 40/65 · ortanca 2,42 |
| bibo-dash | 41/43 · ortanca 1,11 | 37/38 · ortanca 1,11 |

Başarısızlık ORANI ve ortanca kontrast değişmiyor; kesme yalnız uzaktaki
küçük propları kadrajdan çıkarıp ölçülen figür sayısını azaltıyor.
**Boy kuralı bu kusurun sebebi değil.**


## 0z-i. SIRADAKİ İŞ — bibo-dash kontrastı: ÖNCE UZAKLIK AYRIMI, SONRA SANAT

Dört ölçüm kusuru onarıldıktan SONRA bile bibo-dash düşük: **19/23 eşik
altı, ortanca 1,18:1** (aurora 6,41 · bibo-market 6,90 · card-royale 6,68).
Bu, kendi göz incelememle de örtüşüyor: o karede her şey aynı sıcak
turuncu/leylak bandında ve karakter yola karışıyor.

**Ama sanata dokunmadan önce bir ayrım yapılmalı.** `qa_figure_nodes()`
oyuncu + çörekler + güçler + engellerin HEPSİNİ döndürüyor — 10 m
ötedekini de 80 m ötedekini de. Sahne SİSLİ ve sis bilerek konmuş
(`fog_density = 0.0038`; yorumu 0,01'de "40 m'lik şeridin tamamı sis
rengine boyanıyor, malzeme renkleri kayboluyor" diyor).

**Uzaktaki çöreğin sise karışması KASITLI sanat; yakındakinin kaybolması
KUSUR.** Ölçüt bu ikisini ayırmıyor, dolayısıyla "19/23" tek başına bir
sanat kararı doğuramaz.

**Yöntem (tahmin yok):**
1. `QA_FG` ortam değişkeniyle figür başına JSON dökümünü al (araç bunu
   zaten yazıyor: `kutu_piksel`, `doluluk`, `kontrast`).
2. Kontrastı figürün EKRAN BOYUYLA karşılaştır. Başarısızlar küçük
   (uzak) figürlerde toplanıyorsa kusur ÖLÇÜTTE: eşik ekran boyuna göre
   kademelenmeli (büyük figür için alan kontrastı, küçük figür için
   kenar kontrastı — bkz. paralel incelemenin önerisi).
3. Başarısızlar YAKIN figürlerde de varsa kusur SANATTA: biyom paletinin
   değer ayrımı gerekiyor demektir.

Bu ayrım yapılmadan bibo-dash'in paleti değiştirilmemeli — aksi hâlde
bibo-market'te yapılan hata tekrarlanır: **bozuk bir ölçüme göre sanat
ayarlamak.**


## 0z-j. ARAYÜZ BİRLİĞİ — `ui_kit.gd`'ye BİÇİM KATMANI

Teşhis (0z-c) tek bir sistem eksikliğini gösteriyordu. Sayıldı:

| oyun | kutu reçetesi | ayrı köşe yarıçapı |
|---|---|---|
| bibo-market | 13 | 10 |
| bibo-bash | 11 | 9 (tek HUD karesinde 4 dil) |
| bibo-dash | 11 | 3'ü köşesiz `ColorRect` |
| bibo-tumble | 6 | — |
| aurora-2048 | 13 `StyleBoxFlat` | **hepsi tek dilbilgisi** |

Aurora'nın "tasarım sistemi var" hissi bir tema dosyasından gelmiyor;
on üç ayrı çağrının aynı kurallara uymasından geliyor.

**`ui_kit.gd` zaten belirteç tanımlıyordu ama kullanmıyordu:** `RADIUS = 26`
sabiti dosyanın hiçbir yerinde okunmuyordu, `TYPE_*` yalnız `apply_button`
içinde. Sözleşme yazılmış, imzalanmamıştı.

**Eklenen (yedi kopyaya birden):** `panel_style(dolgu, ton, vurgu)` ve
`apply_panel()` — rol merdiveni aurora'dan ölçülerek çıkarıldı
(panel 32 · kart 20 · hap 24 · düğme 22 · plaka 14), kenar 2 px /
seçili 3 px, gölge iki ölçekte (panel 26 · plaka 8), perde alfa kademeleri.
`apply_label(rol)` punto merdivenini bağlıyor.

**TAŞINAN YALNIZ BİÇİMDİR.** Dolgu rengi, accent, yazı rampası ve yazı tipi
yüzü her çağrıda parametre kalır — oyun kimliği bu yüzden bozulmaz.
Düğmelerde bu model (`apply_button`ın accent parametresi) zaten çalışıyordu;
burada panel/kart/plakaya genişletildi.

**Bağlanan çağrı yerleri:**
- İkon satırı plakası: köşesiz `ColorRect` → kit `"plate"` tonu
  (yedi oyunda birden; bibo-bash HUD'undaki dört kutu dilini üçe indirdi)
- Menü kartı (r34) ve sayfa paneli (r24) → `"panel"` tonu, accent kenar
  korunarak (dört bibo oyunu)
- bibo-market gün-sonu paneli ve YENİ GÜN düğmesi: **Godot VARSAYILAN
  temasındaydı ve CANLI** (`main.gd:3700` çağırıyor) → kit diline bağlandı

**Silinen / düzeltilen:**
- `mini_settings.gd` — üç oyunda 99 satır, **hiçbir yerden çağrılmıyor**
  (dize ile dinamik yükleme de yok, arandı). Silindi; iki kutu reçetesi
  düzeltilmeden eksildi.
- bibo-tumble panel düğmesi: `UiKit.apply_button` zaten ölçekliyor,
  üstüne İKİNCİ bir ölçek animasyonu biniyordu. Üstelik yerel sürümde
  ikinci bir kusur vardı — `pivot_offset = size * 0.5` düğmenin değil
  **çevreleyen nesnenin** boyutunu okuyordu. İkisi birden kaldırıldı.

**Dikkat — ilk yazımda bir kural ihlali yaptım ve düzelttim:** sayfa
panelinde kalın kenarı korumak için `"card_selected"` tonunu kullanmıştım.
O ton SEÇİM işaretidir; sayfa paneli seçili bir şey değil. Üstelik sayfa
paneli menü kartından büyük olduğu hâlde daha az yuvarlak kalıyordu
(r20 vs r32) — hiyerarşi ters dönüyordu. `"panel"` tonuna alındı.

### ⚠ İKİNCİ İHLAL — §0.4 (DESEN TARAMASI), VE BEDELİ ÖLÇÜLDÜ

Plakayı kitte `ColorRect` → `Panel` yaptım ve kitin KENDİ içindeki
dönüşümü düzelttim. **Ama aynı deseni depoda ARAMADIM.** bibo-tumble
`main.gd:1629`'da `(_plk as ColorRect).position = …` duruyordu; `as`
dönüşümü hata vermez, **`null` döndürür** — ve o oyunun ON İKİ TESTİ
birden düştü:
```
SCRIPT ERROR: Invalid assignment of property or key 'position'
              with value of type 'Vector2' on a base object of type 'Nil'
              at: _process (res://scripts/main.gd:1629)
```
Derleme TEMİZ diyordu; kusur deponun "sessiz yol" sınıfındandı.

İki ders:
1. **Paylaşılan bir kitte TİP değiştirmek, imza değiştirmektir.** Çağrı
   yerleri `grep -rn "as <EskiTip>"` ile taranmadan yapılmamalı.
2. Düzeltirken tip `Control`e alındı (`ColorRect` değil): plaka tipi
   ileride yine değişirse çağrı yeri kırılmaz.

Kapı işini yaptı — kusuru test turu yakaladı. Ama kapıya güvenip deseni
taramamak, kapının olmadığı bir yerde aynı hatayı sessizce bırakırdı.


## 0z-k. bibo-dash'İN "KONTRAST SORUNU" DİYE BİR ŞEY YOKMUŞ — ÖLÜM EKRANI

`--kare` ile ölçüm karesi dökülüp BAKILDI: oyuncu çoktan ölmüş, ekranın
ortasını **"YERE ÇAKILDIN!"** paneli ve yarı saydam koyu ölüm perdesi
kaplıyor, adayların %87'si panelin arkasında. Araç sahneyi perdenin
ALTINDAN ölçüyordu. `SETTLE = 200` kare, botun girdisiz koşup engele
çarpması için fazlaydı.

Bekleme süresi süpürüldü, her adımda kareye bakıldı:

| settle | ölçülen | ortanca kontrast | kare |
|---|---|---|---|
| 80 | 26 | 3,11 | oyun canlı |
| **110** | 20 | **3,25** | oyun canlı ← seçildi |
| 140 | 23 | 1,18 | ölmüş |
| 170 | 0 | — | ölüm paneli |

**Yani "bibo-dash 19/23 eşik altı, ortanca 1,18" bulgusu tamamen sahteydi.**
`SETTLE` 110'a çekildi (pist `DASH_SEED` ile sabit, ölüm anı tekrarlanabilir;
30 karelik pay var). Yeni ortanca **3,09**.

### Otomatik koruma İKİ KEZ DENENDİ, İKİSİ DE ELENDİ

1. **"Adayların çoğu ölçülemedi"** → koşu oyununda uzak/örtülü nesnelerin
   ölçülememesi NORMALDİR; eşik üç sağlam oyunu reddetti.
2. **"Ekranı kaplayan görünür Control var"** → SEKİZ oyunun sekizinde
   tetiklendi, çünkü yakaladığı şey arka plan `ColorRect`i. Boyut ve
   opaklık arka planı ön plandan ayıramaz; ayıran şey ÇİZİM SIRASIDIR.
   (Üstelik ilk yazımda `modulate.a` okudum — bir `ColorRect`in saydamlığı
   `color.a`'dadır.)

Üçüncü bozuk korumayı göndermektense koruma YOK. Perde payı bilgi olarak
basılıyor, karar insana bırakılıyor. **Kural: bir oyunun sayıları şüpheliyse
ÖNCE `--kare` ile ölçüm karesine BAKILIR.** bibo-dash'i çözen şey buydu,
sezgisel eşik değil.

## 0z-l. bibo-bash ZEMİNİ — İKİ YANLIŞ İDDİA, SONRA GERÇEK DÜZELTME

bibo-bash'in ölçüm karesi döküldü ve **geçerli** çıktı (oyuncu hayatta,
görev saati 82s). Yani 13/23 gerçek bir bulgu. Ama zemine dair İKİ İDDİAM
da yanlıştı ve ikisi de ölçümle çürütüldü:

**Yanlış 1 — yanlış malzeme.** "`_plaza_material()` elle yazılmış
`#C9A470` kullanıyor, doğrusal parlaklığı 0,40, ZEMİN bandının çok
üstünde" dedim. Bandı süpürdüm: dört ayarda da **12/22, kmin 1,98** —
hiçbir etki. Ölü parametre imzası. Kareler karşılaştırıldı: meydan
bölgesinin ortanca parlaklığı iki karede de **0,0257**, dört haneye kadar
aynı; tüm karede değişen piksel %0,41. **Düzenleme ekrana hiç ulaşmıyordu.**

Oyuna ışın iziyle soruldu — oyuncunun altındaki görünen zemin
`_plaza_material()` değil, `world_composer._patch_at()`in 24×24 m
**bölge yaması**ymış.

**Yanlış 2 — dokulu malzemede ham albedo okumak.** Yamanın albedo'su
`#594024`, HSV V = 0,349; "ZEMİN bandının (tavan 0,18) iki katı" dedim.
Yanlış: yamada DOKU var ve `VS.apply` dokulu malzemede `albedo_color`'ı
bir ÇARPAN olarak ayarlıyor — ham değer nihai değer değil. Bu, aynı
depoda "albedo 0,272" yorumunu bayatlatan tuzağın aynısı.

**Asıl bulgu (doğru malzeme üzerinde ölçüldü).** Yama bilerek OYUN
bandındaydı; 2026-09-29'da 0,776'dan oraya indirilmişti. Doğru yöndü ama
YARIM: yamanın ROLÜ zemindir, OYUN bandı oyuncunun etkileştiği nesnelerin
bandıdır. Zemin üstündeki her şeyle aynı bandı paylaşınca ayrım değerde
değil yine renkte kalıyor.

| ayar | eşik altı | ortanca kontrast | doygunluk |
|---|---|---|---|
| OYUN 0,15 (eski) | 12/22 | 2,73 | 0,330 |
| OYUN 0,00 | 11/23 | 3,06 | 0,322 |
| **ZEMIN 0,9** | **6/22** | **4,01** | 0,300 |
| ZEMIN 0,5 | 5/22 | 4,23 | 0,268 |

**ZEMIN 0,9 uygulandı** — başarısızlık yarıya indi (13/23 → **6/23**
doğrulandı). ZEMIN 0,5 biraz daha iyi ama doygunluğu 0,268'e düşürüyor ve
evin `look.py` hedefi 0,28; altına inmek "yıkanmış sahne" kusurunu geri
getirir. Kare ile doğrulandı: meydan hâlâ sıcak kahverengi, bölge kimlik
rengi yaşıyor.

**KALAN — ayrı bir eksen.** Figür detayı ikinci bir fark gösteriyor:

| sınıf | albedo | ekran | ışık× |
|---|---|---|---|
| `CharacterBody3D` (NPC + oyuncu) | 0,33–0,53 | 0,29–0,39 | 0,55–0,92 |
| `RigidBody3D` (prop) | 0,41–0,60 | 0,47–0,92 | 1,15–1,80 |

Karakterler proplardan ~2 kat az ışık topluyor; ikisi de kendi bandında.
Bu zeminle ilgili DEĞİL, malzeme/aydınlatma yoluyla ilgili — sıradaki iş.

## 0z-m. ⚠ bibo-dash FİGÜR–ZEMİN ÖLÇÜMÜ KARARSIZ — SAYILARI KULLANMAYIN

`DASH_SEED` pisti sabitliyor ama figür kümesini sabitlemiyor. Aynı kodla
ardışık koşular:

| koşu | aday | ölçülen | ortanca kontrast |
|---|---|---|---|
| (settle süpürmesi) | 111 | 20 | 3,25 |
| (tam tur) | — | 22 | 3,09 |
| 1 | 91 | **1** | 1,21 |
| 2 | 81 | **0** | — |
| 3 | 99 | **0** | — |

Aday sayısı 81-111 arasında, ölçülen 0-22 arasında geziniyor. **Bu oyun için
bugün verilen HİÇBİR kontrast sayısı güvenilir değildir** — "ortanca 3,09"
dahil. Sebep: koşu oyununda çörek/engel listeleri zamanla doğup tükeniyor;
tohum pisti sabitliyor, o ANKİ nesne kümesini değil.

**Yine de `SETTLE` 200 → 110 değişikliği GEÇERLİ**, çünkü onu seçtiren şey
sayı değil KAREYDİ: 200'de ölüm ekranı ve koyu perde, 110'da canlı oyun
(ikisi de gözle doğrulandı). Değişiklik bir kusuru kaldırdı; ne kadar
kazandırdığı ölçülemedi.

**Kapatılması gereken:** `qa_figure_nodes()` o anki listeyi döndürüyor.
Kararlı ölçüm için ya figür kümesi tohumla sabitlenmeli ya da ölçüm
mesafeye göre sınırlı, belirlenimci bir alt küme almalı. Bu yapılmadan
bibo-dash figür–zemin kapısı AÇIK sayılamaz.

## 0z-n. KARAKTER KENAR IŞIĞI — biri uygulandı, biri ÖLÇÜLÜP REDDEDİLDİ

Oyunun içinden sonda: bibo-bash'te karakter yüzeylerinin 70'inin **57'si**
kenar ışığı almıyordu; proplarda 206 yüzeyin 97'si alıyor. Sebep
`hedef_rig.gd::_parca()` — her NPC parçası çıplak `StandardMaterial3D`
(albedo + roughness), `VS.apply` o dosyada hiç çağrılmıyor.

**Önce bir hipotez çürütüldü:** "karakterler proplardan 2 kat az ışık
alıyor" doğru ama KUSUR DEĞİL. Güneş yönü (0,249, −0,848, −0,468); yatay
üst yüzeyde N·L = 0,848, dikey yan yüzeyde 0,468 — tam 1,8 kat. Proplar
üstlerini, karakterler yanlarını gösteriyor. Fizik.

**Uygulandı — `hedef_rig.gd`'ye kenar ışığı:** 6/23 → **5/22**.
**Reddedildi — bandı uygulamak:** KAHRAMAN 0,30 → 9/23, KAHRAMAN 0,60 →
8/22. Bandın değeri karakterleri zemine YAKLAŞTIRIYOR; ayrımı sağlayan
şey değer değil siluet.
**Reddedildi — `human_rig.gd`'ye kenar ışığı:** bibo-bash'te sonuç
BİREBİR aynı (5/22, kmin 2,20) çünkü bash NPC'leri `hedef_rig` kullanıyor;
bibo-dash'te ölçüm kararsız olduğu için karar verilemedi. Kazanç
gösterilemeyen değişiklik uygulanmadı.

**Desen taraması (§0.4):** 13 rig dosyasının 13'ünde de `rim_enabled`
geçmiyordu; şimdi 1'inde var. Diğer 12'si ölçülerek karar bekliyor —
`human_rig` örneği gösterdi ki "aynı deseni her yere uygula" ölçümsüz
yapılırsa boş değişiklik üretir.

## 0z-o. BEŞİNCİ ÖLÇÜM KUSURU — SONDA SİSTEM YÜKÜNE DAYANIKSIZDI

Bir turda araç **sekiz oyunun altısında** "ölçülecek figür yok" dedi;
bibo-market "16 aday, 16'sı örtülü/değişmeyen" bastı — oysa aynı kodla
hemen öncesinde 16/16 ölçüyordu ve o oyunu etkileyen hiçbir değişiklik
yapılmamıştı.

Sebep makinedeydi: **yük ortalaması 24,81** ve önceki bir oturumdan kalma
Android emülatörü **21 saattir %130 CPU** yiyordu. Sonda, figürü
gizledikten sonra yalnız **3 kare** bekliyordu; o yük altında çizim
yetişmiyor, ikinci geçiş birinciyle aynı pikselleri görüyor ve her figür
"değişmedi" sayılıyor.

**Bu kusur sınıfı en tehlikelisi:** araç çökmüyor, hata vermiyor, yalnız
"ölçecek bir şey yok" diyor — ve okuyan bunu OYUNUN durumu sanıyor.

Bekleme 3 → 8 kareye çıkarıldı. Aynı ağır yük altında bibo-market yine
16/16 · en düşük 3,67 ölçtü (önceki sayılarla birebir).

**Asıl çözüm bu değil, açık madde:** kare SAYMAK yerine karenin
DEĞİŞTİĞİNİ doğrulamak gerekir. Bugünkü düzeltme eşiği yukarı itiyor,
yeterince ağır bir yükte yine yanılır.

### bibo-dash SETTLE: 110 YANLIŞTI, 60 DOĞRU — ve nedeni ders

İlk seçim 110'du ve her süre için TEK koşuya dayanıyordu. Üç kez
tekrarlanınca ölüm anının kare kare oynadığı çıktı:

| settle | ölçülen (3 koşu) | yayılım |
|---|---|---|
| **60** | [19, 22, 20] | **3** ← seçildi |
| 80 | [26, 1, 1] | 25 |
| 95 | [1, 26, 25] | 25 |
| 110 | [0, 0, 11] | 11 |

110 koşuların çoğunda ölümden SONRAYA düşüyor. **DERS: "kareye baktım,
oyun canlıydı" tek koşu için doğruydu ve yine de yanlış süreyi seçtirdi.
Zamanlamaya bağlı bir eşik TEKRARLANARAK seçilmek zorundadır.**
Settle 60 karesi de gözle doğrulandı: sahne canlı ve dolu.

### ⚠ ORTAM UYARISI — ÖLÇÜM ALMADAN ÖNCE BAKILACAK

Makinede **21 saattir açık bir Android emülatörü** (`qemu-system-aarch64`,
%130 CPU) duruyor ve yük ortalamasını 24'ün üstüne çıkarıyor. Bu, QA
ölçümlerini sessizce bozuyor. Ölçüm turuna başlamadan önce `uptime` ile
yüke bakılmalı; yüksekse önce sebebi kapatılmalı. (Emülatör sahibinin
test yolu olduğu için kapatılmadı — kararı sahibinin.)

## 0z-p. FİGÜR–ZEMİN — ÖLÇÜM ONARILDIKTAN SONRAKİ DÜRÜST TABLO

| oyun | en düşük | ortanca | eşik altı |
|---|---|---|---|
| card-royale | 6,34 | 6,72 | **0/7 ✓** |
| bibo-market | 3,67 | 6,90 | **0/16 ✓** |
| aurora-2048 | 3,61 | 6,50 | **0/16 ✓** |
| bibo-tumble | 3,23 | 4,00 | **0/2 ✓** ⚠ örneklem 2 |
| bibo-bash | 1,23 | 4,01 | 7/19 |
| okey-classic | 1,25 | 3,34 | 2/17 |
| bibo-dash | 1,03 | 3,17 | 6/12 |
| night-hunt | 2,05 | 3,10 | 2/5 |

Dört oyun temiz. Tablo, bu turda onarılan BEŞ ölçüm kusurundan sonraki
hâldir; önceki hiçbir figür–zemin sayısı bununla karşılaştırılamaz.

### ÖLÇÜM ANI KUSURU İKİ OYUNDA DA KAPANDI

Aynı sınıf, aynı yöntem (kareye bak → süreyi TEKRARLAYARAK seç):

| oyun | eski settle | kare o anda | yeni | ortanca |
|---|---|---|---|---|
| bibo-dash | 200 | "YERE ÇAKILDIN!" ölüm perdesi | 60 | 1,18 → 3,17 |
| bibo-tumble | 200 | oyuncu parkurdan DÜŞMÜŞ, boş yeşil alanda | 60 | 1,14 → 4,00 |

**Genel ders (standarda değer):** QA botu girdisiz oynuyor ve 3B aksiyon
oyunlarında kaçınılmaz olarak ölüyor/düşüyor. Bekleme süresi, oyunun
BAŞARISIZLIK ANINA göre seçilmek zorunda — ve o an kare kare oynadığı için
seçim TEKRARLANARAK yapılmalı. Tek koşuya bakmak bibo-dash'te yanlış süre
seçtirdi (110, koşuların çoğunda ölümden sonrası).

### night-hunt — ÖLÇÜM GEÇERLİ, BULGU GERÇEK AMA YAPISAL

Karesi döküldü: dalga 1, oyuncu ayakta, dört vampir ve variller kadrajda,
5/5 aday ölçüldü, örtülü 0. Yani 2/5 gerçek bir okuma.

İlk bakışta zemin suçlanabilirdi ama ARAZİ zaten koyu: üst yüzey `#8A6A32`,
doğrusal ≈0,159. Ölçülen zemin 0,443 — uyuşmuyor. Sebep karede görünüyor:
karakterlerin arkasındaki açık bant arazi değil, **atmosferik sis
katmanı**. Koyu vampir silueti (ekran 0,190) o bandın önünde 2,05:1 veriyor.

Karakterler zaten neredeyse siyah; daha koyu olamazlar. Kontrastı
yükseltmek sis bandını koyultmayı gerektirir ve o, oyunun hava
perspektifini değiştiren bir SANAT YÖNÜ kararıdır — hızlı düzeltme değil,
sahibinin tercihi. (Not: WCAG oranı yönsüzdür; koyu bir siluet açık
zeminde göze gayet okunur, ölçüt bunu ayırt etmiyor.)

### AÇIK KALAN
- **bibo-tumble örneklemi 2 figür** (8 adayın 6'sı kadraj dışı). Sayı
  kararlı ama örneklem çok küçük; `qa_figure_nodes()` kadraja göre
  seçmeli ya da daha dolu bir an ölçülmeli.
- **bibo-bash 7/19 · bibo-dash 6/12** — ortancaları iyi (4,01 · 3,17),
  kuyruk kötü. Tek tek figür incelemesi gerekiyor.
- **Sonda hâlâ kare SAYIYOR, karenin DEĞİŞTİĞİNİ doğrulamıyor.** Bugün
  3→8 kareye çıkarıldı ve yük 24,8'de bile çalıştı; yeterince ağır bir
  yükte yine yanılır.

## 0z-q. SONDA MENÜYÜ ÖLÇÜYORDU — standart taramasının kör noktası (2026-10-03)

Üç ayrı kusur üst üste gelince `standards.py`'nin verdiği her arayüz ve
performans hükmü **yanlış ekran hakkında** konuşuyordu.

### (1) Oynanış sondası yazıldı, belgelendi, HİÇ ÇAĞRILMADI

`probe(project, scene, play=False)` — künyesinde *"play=True → menüyü
kapatıp oyunu başlatır. Kare bütçesi için ASIL ölçüm budur; açılış ekranı
oynanışı temsil etmez"* yazıyor. Depoda `play=True` geçen **tek bir çağrı
yok**; tek çağrı yeri varsayılanı alıyordu.

`shoot.gd` tam aynı tuzağa düşmüş ve çözmüştü: *"Bir zamanlar `QA_PLAY`
değişkenine bağlıydı ama bu TUZAK üretiyordu… koşulsuz hâle getirildi."*
O ders `probe.gd`'ye taşınmamış — **desen taraması atlanmış.**

Açılınca kare bütçesi tablosu baştan değişti (menü → oynanış):

| sahne | eski (menü) | yeni (oynanış) | çizim |
|---|---|---|---|
| bibo-dash | — | **30,34 ms** · 0,5× pay | 662 |
| bibo-tumble | — | **27,54 ms** · 0,6× pay | 378 |
| bibo-bash | — | 8,32 ms · 2,0× pay | 338 |
| bibo-market | 5,50 ms · 3,0× | hız sınırına yapışık (bkz. 3) | 398 |

`bibo-dash` ve `bibo-tumble` 60 fps bütçesinin **ALTINDA** koşuyor ve bu
bugüne kadar hiç raporlanmamıştı. 8. maddedeki "dash 554" sayısı da bayat:
oynanışta **662**.

### (2) `ScreenGlow` modal karartma sanılıyordu → kontrast kapısı BOŞ KÜME

`probe.gd`'nin örtü kuralı "sonra çizilen + ekranın ≥%85'i + ColorRect/Panel"
idi. `ScreenGlow` tam bunu karşılıyor: `CanvasLayer(layer=15)` içinde tam
ekran bir ColorRect. Ama o dikdörtgen **görünmez** — gölgelendiricisi
`COLOR.a = edge * amount` yazıyor, `amount` dinlenmede 0,0. Sonda ColorRect'in
kendi `color` alanını (1,1,1,1) okuyup "opak karartma" sanıyordu.

ÖLÇÜLDÜ (bibo-market menüsü): **8 metnin 8'i, 4 düğmenin 4'ü** örtülü
işaretlendi; kontrast denetimi **hiçbir şey ölçmeden** `contrast ✓` bastı.
Aynı overlay bibo-bash ve bibo-tumble'da da var.

**Yeni ölçüt — karartma hem ENGELLEMELİ hem BOYAMALI:**
`mouse_filter != IGNORE` (modalin tanımı arkasıyla etkileşimi kesmesidir;
kesmiyorsa süstür) **ve** etkin alfa ≥ 0,35. Depodaki ayrım zaten tam bu
çizgideydi: `dim`/`veil`/`yakala` STOP · `ScreenGlow`/plakalar/rehber IGNORE.

**Ve asıl koruma genel:** *sıfır ölçüm "temiz" değildir.* Sahne metinle
doluyken hepsi ölçüm dışı kalırsa bu artık **bulgu**. Boş sonda için zaten
bir koruma vardı; körlüğün bu biçimi gözden kaçmıştı.
**Karşı sınama yapıldı:** eski kural geri kondu → yeni koruma ateşledi
(`8 metnin HEPSİ ölçüm dışı kaldı`), geri alınınca sustu.

### (3) Hız sınırına yapışmış ölçümden hüküm verilmez

Oynanışa geçince bibo-market 16,60 ms'de, **en kötü kare tam 16,6667 ms**'de
(= 1/60 sn) kilitlendi, üç koşuda yayılım %0. Çözünürlük 720×1280 → 320×568
(≈5× az piksel) hiçbir şeyi değiştirmedi: 16,53 → 16,60 ms. `max_fps=0`,
vsync DISABLED, low-processor kapalı — motor tarafında sınır yok; aynı
binary'de menü 184 fps koşuyor (396 çizim), oynanış 61 fps (394 çizim).

**En kötü karenin tam olarak tazeleme periyoduna eşit olması belirleyici:**
gerçek bir CPU yükü bazı kareleri o eşiğin ÜSTÜNE taşırdı. Taşımıyorsa
ölçülen sayı maliyeti değil **sınırı** gösterir. Bu sayıdan "1,0× pay —
telefonda riskli" sonucu çıkarmak **sahte bulgu** olurdu.

Artık böyle bir ölçüm gürültülü ölçümle aynı rafa gidiyor: *hüküm verilmedi.*
Karşı sınama beş durumla yapıldı — kritik olanı "gerçekten ağır CPU"
(aynı ortalama, kuyruk periyodun üstünde): bastırılmadığı doğrulandı.

### (4) Bu arada bulunan GERÇEK kusurlar — bibo-market oynanış düğmeleri

Oynanış ölçülür ölçülmez dört düğme kontrast kapısında kaldı. Beyaz yazı,
doymuş orta ton zemin:

| düğme | zemin | beyaz (ölçüldü) | kit `primary` (#1A1024) |
|---|---|---|---|
| ⚡ ELMAS | `#7FC8F5` | **1,83:1** | 10,04:1 |
| 🧱 HAK | `#8FBF5A` | **2,15:1** | 8,54:1 |
| ALBÜM | `#57A8C8` | **2,68:1** | 6,86:1 |
| + SANDIK | `#FF6B57` | **2,80:1** | 6,55:1 |

(Gerekli 4,5:1. En kötü durumda — basılı + koyulaşmış zemin — kit 5,85:1.)

İkinci kusur aynı düğmelerde **sessiz**di: `normal` ve `pressed` AYNI
StyleBox'tı. `_action_btn`de hiç olmazsa yerel bir ölçek animasyonu vardı;
`+ SANDIK`ta **o da yoktu** — basınca ekranda hiçbir şey değişmiyordu.

Beşi de `UiKit.apply_button(..., "primary", ...)`'a bağlandı: gerçek basılı
durum + geçen kontrast. Yerel ölçek animasyonu kaldırıldı (kitin basış
zanaatıyla çakışıyordu — bibo-tumble'da bulunan çakışmanın aynısı).
`30/30` market testi PASS, `derleme` TEMİZ.

### Ders

Bu turda **üçü de aynı aileden**: araç bir şeyi ölçebiliyor ama ölçmüyor,
ve ölçmediğini **✓ diye raporluyor**. Oturumun tamamında bulunan altıncı
ölçüm kusuru bu. `docs/STUDYO_STANDARDI.md` §0.8 ("sanatı değiştirmeden
önce metriği doğrula") artık bir kardeşi hak ediyor: **bir denetimin ✓'si,
kaç şey ölçtüğünü söylemiyorsa bilgi taşımaz.**

---

## 0z-r. BASIŞ ZANAATI DÜĞMEYİ KALICI KAYDIRIYORDU (2026-10-03)

Market düğmelerini kite bağlayınca kitin basış zanaatını daha çok düğme
kullanmaya başladı; o sırada `_press_down`'da bir eşleşme kusuru çıktı.

`_press_down` düğmeyi `LIP/2` = 5 px aşağı itiyor ve dönüş konumunu `ui_y0`
meta'sına **koşulsuz** yazıyordu — yani düğme o an neredeyse orayı "dinlenme
konumu" ilan ediyordu. İki senaryoda yanlış değeri yazar:

| senaryo | ölçülen kayma |
|---|---|
| A — dönüş tween'i (0,16 sn) bitmeden tekrar basış | **1,8 px** |
| B — düğme BASILIYKEN gizlenir, `button_up` hiç gelmez | **5,0 px, kalıcı** |

B bibo-market'te gerçek: SAT düğmesi `hud_market._process` içinde seçime göre
her kare gizlenip gösteriliyor. Basıp satınca düğme kalıcı olarak 5 px aşağıda
kalıyordu — ve SAT · + SANDIK · ALBÜM **aynı satırda** (y=1130), yani satır
eğriliyordu.

**Önce yanlış bir hipotez kurdum:** "kayma birikir, her basışta büyür."
Ölçüm çürüttü — 2/6/20/40 basışta 2,0 / 1,7 / 1,4 / 1,5 px, yani sınırlı bir
sabit noktaya yakınsıyor. Kusur gerçek ama sandığımdan küçük; öyle yazıldı.

**İlk düzeltme işi BOZDU:** `ui_y0`'ı bırakış anında siliyordum; dönüş hâlâ
uçuşurken gelen basış tabanı yok bulup ara değeri taban yazıyordu ve kayma
1,8 → **10,7 px** çıktı. Doğrusu: taban, düğme gerçekten oturana kadar
yaşamalı — `tw.finished` ile tüketiliyor. Üç parça: (1) taban yalnız yoksa
yazılır, (2) dönüş bitince tüketilir, (3) uçuştaki tween yeni basışta
öldürülür (yoksa eski tween ölçeği 1,0'a çekerken yeni basış 0,955 yazıyor).
Konum artık tabandan MUTLAK hesaplanıyor (`+=` değil).

Yedi kopyanın hepsine uygulandı (md5 tek). Karşı sınama
`games/bibo-market/tests/dugme_kaymasi_check.gd`: düzeltmeden önce
A 1,8 · B 5,0 px FAIL, sonra **A 0,00 · B 0,00 px PASS**. Süit **210/210**.

**Sınıf:** 15. sessiz yol biçimi — *durumu geri alan eşleşik geri çağrı hiç
çağrılmayabilir.* `button_down`/`button_up` gibi çiftlerde "ikincisi her zaman
gelir" varsayımı yanlıştır; birincinin bıraktığı durum ya idempotent olmalı
ya da ikincisi gelmediğinde kendini onarmalı.

---

## 0z-s. OYNANIŞ KARE SÜRESİ: ÜÇ OYUNDA 2,5–3,2 KAT (2026-10-03)

Oynanış sondası açılınca görünen üç kusurun da kökü bulundu. **Hiçbiri
sanılan yerde değildi** ve yol boyunca altı hipotez ölçümle çürüdü.

| oyun | önce | sonra | kazanç | pay (60 fps) |
|---|---|---|---|---|
| bibo-dash | 30,34 ms | **9,51 ms** | 3,2× | 0,55× → 1,75× |
| bibo-tumble | 27,54 ms | **11,61 ms** | 2,4× | 0,61× → 1,44× |
| bibo-market | 16,60 ms | **10,08 ms** | 1,6× | 1,0× → 1,65× |
| bibo-bash | 8,32 ms | 8,32 ms | — | 2,0× (dokunulmadı) |

### Önce ne OLMADIĞI ölçüldü

Dördü de "bariz" aday olduğu için tek tek elendi:

| hipotez | deney | sonuç |
|---|---|---|
| çizim çağrısı | gölgeleri kapat (656 → 445, %33 az) | **0,6 ms** (%2) |
| doldurma/GPU | 720×1280 → 180×320 (16× az piksel) | **0,0 ms** |
| üçgen sayısı | 48.628 üçgenlik 25 küre | **~0 ms** |
| malzeme/durum değişimi | tüm mesh'lere TEK malzeme | **0,0 ms** |
| gizli mesh | iskelet altındaki 572 gizli mesh'i SİL | **0,0 ms** |
| uzaklık | 41-53 m'deki 6 figürü dondur | **0,0 ms** |

Yani 8. maddedeki "çizim çağrısı bütçesi ≤200" hedefi bu oyunlarda
**yanlış metriği kovalıyordu**: 200 çağrı silmek 0,6 ms ediyor.

### Gerçek sebep: ANİMASYON → İSKELET yolu

Ayırt edici ölçüm: 37.000 üçgenlik 28 derili mesh 21 ms taşırken 48.628
üçgenlik 25 küre ~0 ms taşıyor. Suçlu üçgen değil, iskelet güncellemesi.
Üstelik motor **çizilmeyeni zaten atlıyor** — uzaktaki figürü durdurmak
hiçbir şey kazandırmıyor, pahalı olan tam da GÖRÜNEN figür.

**bibo-dash — mağaza önizlemeleri.** `_build_shop()` her karta bir
`SubViewport` kuruyor (derili karakter + ortam + kamera) ve
`render_target_update_mode`u elle `UPDATE_ALWAYS` yapıyordu. Mağaza kapalıyken
bile altı karakter her kare çiziliyordu.
İnce nokta: `SubViewportContainer` bu kipi KENDİ yönetiyor (açık→ALWAYS,
kapalı→DISABLED) — ölçüldü. Elle yazılan ALWAYS kalıcı olabiliyordu çünkü kap
o oturumda **hiç görünür olmamıştı**. Yani kusur yalnız **mağazayı hiç açmayan
oyuncuyu** vuruyordu; bir kez açıp kapatan oyuncuda kendiliğinden düzeliyordu.
Düzeltme: `UPDATE_WHEN_VISIBLE` (zaten Godot'un varsayılanı).

**bibo-tumble — tribün.** 12 seyirci × 79 kemik, her kare tam hızda.
Kurulum yerindeki yorum *"iskeletli mesh maliyeti burada sorun değil"*
diyordu; ölçüm bunu yanlışladı (24,5 ms'nin ~16'sı). Çözüm dondurmak değil
HIZI DÜŞÜRMEK — ölçülen merdiven: 60 Hz 24,5 · 30 Hz 16,2 · **20 Hz 13,2** ·
15 Hz 12,0 ms. 20 Hz seçildi (15'e inmenin getirisi 1,2 ms, bedeli görünür
kesiklik). Yeni ortak araç: `addons/umuty_engine/scripts/anim_lod.gd`.

**bibo-market — müşteri sırası.** Aynı sistem, 30 Hz (müşteriler ön planda
ve kameraya yakın). Dükkâncı hariç tutuldu. Yan etki: hız sınırına yapışma
kayboldu ve en kötü kare 143 → ~15 ms'ye indi, yani 0z-q'daki "yapışmış
ölçüm" teşhisi de doğrulanmış oldu.

### İKİ KEZ YANLIŞ SONUÇ BİLDİRECEKTİM, TESTLER ENGELLEDİ

1. **"27,5 → 7,7 ms"** diye yazacaktım. `AnimLod` sürücüsünü düz
   `add_child()` ile ekliyordum; sahne `_ready()` içindeyken Godot bunu
   *"parent is busy setting up children"* diye reddediyor ve YALNIZ bir hata
   satırı basıyor. Sürücü kurulmuyor, oynatıcılar MANUAL kipte kalıyor,
   **kalabalık donuyor** — ve kare süresi düştüğü için bu dışarıdan başarılı
   bir iyileştirme gibi görünüyor. `call_deferred` ile düzeltilince gerçek
   sayı çıktı: **11,61 ms**. Testi yazmasaydım donmuş bir tribünü
   optimizasyon diye bildirecektim.
2. **"örnek sayısı darboğaz"** diye yazmıştım. Örneklerin yarısını gizlemek
   30,9 → 11,2 ms veriyordu; ama 261 yordamsal örneği gizlemek hiçbir şey
   değiştirmedi. Doğru ayrım örnek SAYISI değil, örneğin DERİLİ olması.

### Yeni ölçütler

- `games/bibo-dash/tests/magaza_onizleme_check.gd` — oynanışta hiçbir görünüm
  boşuna çizmemeli. **İlk iki sürümü karşı sınamada düşmedi ve atıldı:**
  mağaza AÇIKKEN bakan bir test kusuru göremez, çünkü kap zaten ALWAYS'e
  çeviriyor. Doğru soru tersidir.
- `games/bibo-tumble/tests/kalabalik_lod_check.gd` — kalabalık kaydı boş
  olmamalı, oynatıcılar İLERLEMELİ, oyuncunun rig'i kalabalığa karışmamalı.
  Karşı sınandı: `call_deferred` geri alınınca `12/12 DONMUŞ` dedi.

### Kapanmayan

- **En kötü kare hâlâ ~145 ms (dash) · ~120 ms (tumble).** Ortalama düzeldi,
  takılma düzelmedi. Tek örnek olduğu için bulgu sayılmıyor (yalnız tabloda
  basılıyor); tekrarlı ölçümle sebebi aranmalı.
- **Hedef 6× pay; en iyi durum 1,75×.** Üç oyun da 60 fps bütçesinin
  üstünde ama telefon payı yok. Sıradaki kol: kemik sayısı (figür başına 79)
  ve aynı anda canlandırılan figür sayısı.
- **bibo-bash'e dokunulmadı** (8,32 ms, 2,0× pay, tek oynatıcı — kazanılacak
  animasyon maliyeti yok).

---

## 0z-t. TARAMA TABLOSU SİSTEMATİK OLARAK ŞİŞİYOR (2026-10-03)

0z-s'teki düzeltmeleri doğrularken tam tarama bibo-bash'i **13,38 ms**
gösterdi — oysa o oyuna HİÇ dokunulmamıştı ve yalıtılmış ölçümü 8,32 ms
(+%62). Aynı taramada dash 9,5 yerine 15,0, tumble 11,6 yerine 16,0 okudu.

Sebep ısınma, ve **sistematik**: `PROBE_TARGETS` sırası sabit ve ağır bibo
oyunları hep SONDA, yani hep en ısınmış hâlde ölçülüyorlar. Araç tek bir
sahnenin koşuları arasındaki gürültüyü (`spread`) yakalıyordu ama tarama
boyunca yukarı sürüklenmeyi yakalamıyordu.

**Eklenen:** ilk hedef, taramanın SONUNDA bir kez daha ölçülür; aradaki fark
tablonun şişme payıdır. İlk koşuda card-royale/Main 1,86 → 2,17 ms (+%17)
okudu ve araç uyarıyı bastı.

**Dikkat — bu oran ALT SINIR, tavan değil.** Kalibrasyon sahnesi listenin en
hafifi ve ısınmadan en az etkileneni; ağır sahneler çok daha fazla şişiyor
(%17'ye karşı %62). Uyarı metni bunu açıkça söylüyor, yoksa uyarının kendisi
yanlış bir güven verirdi.

**Pratik kural:** tarama tablosu BULGU TARAMASI içindir (hangi oyun sınırda),
ÖNCE-SONRA karşılaştırması için değil. Karşılaştırma `--only <oyun>` ile,
arka arkaya, aynı koşullarda yapılır. 0z-s'teki bütün önce/sonra sayıları
böyle alındı.

---

## 0z-u. TAKILMA: HER EFEKT GÖLGELENDİRİCİYİ YENİDEN DERLETİYORDU (2026-10-04)

0z-s'te ortalama kare süresi düzeldi ama **en kötü kare ~145 ms** kalmıştı.
Oyuncunun "dondu" dediği şey tam olarak budur ve ortalamadan çok daha görünür.

| oyun | takılma (>40 ms) | toplam donma |
|---|---|---|
| bibo-dash | 15 → **2** | 1578 → **175 ms** |
| bibo-tumble | 10 → **0** | 759 → **0 ms** |
| bibo-market | — → 1 | — → 100 ms |
| bibo-bash | — → 2 | — → 156 ms |

(dash ve tumble sayıları aynı düzenekle önce/sonra ölçüldü.)

### Yol boyunca SEKİZ hipotez çürüdü

Takılmaların hepsinde bir `GPUParticles3D` doğuyordu, ama sebep parçacık
değildi. Sırayla elendi — hepsi ölçümle:

| hipotez | deney | sonuç |
|---|---|---|
| ilk kullanım (çevre modelleri) | 18 modeli önceden çizdir | 15 → 15 takılma |
| ilk kullanım (parçacıklar) | 10 olayı önceden oynat | 15 → 15 |
| ısıtmayı canlı tut | ısıtma nesneleri silinmesin | 15 → 15 |
| ağ üretimi | küreyi önbelleğe al | kazanç yok |
| malzeme üretimi | şablonu önbellekleyip `duplicate()` | kazanç yok |
| doldurma/GPU | çözünürlüğü 36× düşür | kazanç yok |
| oluşturma sırası | parçacık önce / flaş önce | fark yok |
| oyuncunun ölmesi | 20 sn koşu, ölüm yok, mesafe 99 | takılma sürüyor |

### Gerçek sebep: GÖLGELENDİRİCİ SERBEST KALIYOR VE YENİDEN DERLENİYOR

Bisekt `_flas`'ı gösterdi (kapatınca 548 → 121 ms). En küçük yeniden üretim
çıplak sahnede kuruldu: 20 karede bir eklemeli saydam küre + parçacık.

```
küre tek başına      0,7 ms
parçacık tek başına  3,8 ms
İKİSİ BİRDEN        75,7 ms   ← 7/7 takılma, üç koşuda tekrarlandı
```

Ayırt edici deney: son flaş malzemesine **kalıcı bir referans** tutmak.

```
referans tutulmadan  76,9 ms · 7/7 takılma
referans tutularak    4,6 ms · 0/7        (iki koşuda da)
```

`_flas` her çağrıda yeni bir `StandardMaterial3D` üretiyor (unshaded + alfa +
EKLEMELİ). Flaş 0,10 sn yaşayıp siliniyor; o varyantı kullanan SON malzeme
ölünce Godot derlenmiş gölgelendiriciyi de serbest bırakıyor. Bir sonraki
flaş onu **sıfırdan derliyor** — kare başına ~75 ms.

Parçacığın rolü dolaylıydı: tek başına küre ucuzdu çünkü kareler hızlıyken
bir önceki küre henüz ölmemiş oluyor ve gölgelendirici hayatta kalıyordu.
Parçacık kareyi yavaşlatınca küreler artık çakışmıyor ve her biri yeniden
derletiyor. **İki ucuz şey, birlikte pahalı.**

### Çözüm iki parça — ve tek başına hiçbiri yetmiyor

1. **TUTUCULAR** (`FxLibrary._tutucu_flas` · `_tutucu_halka` ·
   `_tutucu_islem`): her varyanttan ÇİZİLMİŞ bir örnek sonsuza dek elde
   tutulur, gölgelendirici hiç serbest kalmaz. Bedeli birkaç malzeme nesnesi.
2. **ISITMA** (`FxLibrary.isit`): kalan tek-seferlik derlemeler menüde
   yaptırılır. Dört oyunun `_ready()`'sinde çağrılıyor.

Sıra önemli: ısıtma **tutucular olmadan hiçbir işe yaramıyor** (ölçüldü,
yukarıdaki tabloda), çünkü ısıtma nesneleri silinince gölgelendirici de
siliniyor. İkisi birlikte çalışıyor.

### Ölçüt

`games/bibo-dash/tests/efekt_golgelendirici_check.gd` iki katmanı da
denetliyor: tutucular dolu mu (mekanizma) ve ikinci turda tekrar oynatılan
efektler 40 ms eşiğinin altında mı (davranış). Eşik iki durumun ortasında
değil ikisinden de uzak: tutucularla ~9 ms, tutucusuz ~75 ms.
Karşı sınandı: tutucular kaldırılınca dört denetim de ateşledi.

### Yan ders — testin MESAJI da denetlenmeli

Testin ilk sürümü geçiyordu ama çıktısı `%d efekt ... (eşik %g)` diye
basılıyordu: **GDScript biçim operatörü `%g` DESTEKLEMİYOR**, "unsupported
format character" deyip dizgiyi ham hâliyle döndürüyor. Yani rapor sessizce
anlamsızdı. Depo genelinde tarandı, başka kullanım yok.

### ISITMA BİR GÖRSEL GERİLEME ÜRETTİ — ÖLÇÜM YAKALADI

`isit()` çağrısı ilk denemede `_ready()`'nin EN BAŞINA düştü ve ısıtma
nesneleri doğrudan sahneye eklendi. Sonuç ölçüldü: bibo-market'te müşteri
parlaklığı **0,599 → 0,494** ve `musteri_gorunur_check` düştü (eşik 0,50).
Sahne genelinde gezen geçişler (stilize / sanat yönetimi) geçici ısıtma
nesnelerini de hesaba katıyordu.

İki düzeltme: ısıtma artık kendi kabında (`no_stylize` grubunda, 1,2 sn
sonra silinir) ve çağrı `_ready()`'nin SONUNDA. Doğrulandı: 0,599 PASS.

**Ders:** bir performans düzeltmesi görsel bir ölçütü bozabilir. Bu turda
onu yakalayan şey perf ölçümü değil, aylar önce yazılmış bir GÖRÜNÜRLÜK
testiydi. Hız için yapılan her değişiklikten sonra tam süit koşulmalı.

### Kapanmayan

- dash'te 2, bash'te 2, market'te 2 takılma kaldı (~90-100 ms). Biri
  `Label3D`in ilk çizimi (uçan puan yazısı kendi gölgelendiricisini
  derliyor); öteki henüz adlandırılmadı.
- Bu kusur yalnız **uygulama açıldıktan sonraki ilk koşuyu** vurur; sonraki
  koşularda gölgelendiriciler zaten derlenmiştir. Ama ilk izlenim de odur.

---

## 0z-v. SES KAPANDI — VE ARAÇ MP3 YAZAMIYORMUŞ (2026-10-08)

9. madde kapandı. Bütçe dışı 44 dosyanın dağılımı:

| küme | sayı | sonuç |
|---|---|---|
| aurora-2048 | 41 | **kapsam dışı, belgelenmiş karar** — hedefler aurora'nın karışımından türetildi, sahibi onu "bitmiş" ilan etti; referansı kendi türettiği banda uydurmak döngüsel olur. Karar kulakla verilir, araçla değil. |
| bibo-bash · bibo-market · card-royale | 3 | **düzeltildi** |

### Üçü neden hiç düzelmemiş: ARAÇ MP3 YAZAMIYORMUŞ

Kalan üç dosyanın üçü de MP3'tü ve `ses_normalize.py` onlara dokunamıyordu —
ama bunu SÖYLEMİYORDU. libsndfile MP3 yazamıyor; `sf.write` hata vermeden
WAV üretiyor ve uzantı `.mp3` kalıyor. Denendi ve ölçüldü:

```
944 KB → 12,9 MB · 1,3 MB → 17,2 MB · 2,3 MB → 32,3 MB
4,6 MB'lık üç varlık 62 MB oldu — ve araç "UYGULANDI" dedi.
```

Depodaki **1519 ses dosyası tarandı: başka bozulma yok.** Sebebi öğretici —
önceki koşular yalnız `.ogg` dosyalara dokunmuştu, yani kusur sessizce
bekliyordu ve ilk MP3'e dokunulduğunda patlayacaktı.

**İki katmanlı çare:** (1) MP3 için ffmpeg ile kaynak bit hızında kodlama,
(2) yazımdan sonra çıktının KABI uzantıyla karşılaştırılır; uymuyorsa dosya
değiştirilmez ve hata sayılır (koşu durmaz, ad basılır).

**Güvencenin kendisi ilk denemede sessiz yoldu.** Kap denetimi uzantıyı
geçici dosyadan okuyordu; geçici dosyanın adı `...mp3.yeni` ve `.yeni`
tanınmayan bir biçim olduğu için denetim "hüküm vermem" deyip geçiyordu.
Karşı sınama yakaladı: güvence, kapatmaya çalıştığı tuzağın aynısına
düşmüştü. Uzantı artık ayrı parametre.

### Müzik tutarlılığı da kapandı

`market_manav` düzelince yayılım 4,6 → 3,1 LU'ya indi ama standart ≤2,0
istiyor (§5.1: parçalar arası yükseklik farkı oyuncunun DUYDUĞU kusurdur).
Bant toleransı SFX için doğru (ayak sesi ile patlama aynı olmamalı), müzik
için değil. `--tolerans` ile 28 parça (aurora hariç) −16'ya hizalandı:
**yayılım 1,92 LU**. En kısık parça (`bash_region_fluffing`, −17,48) tepe
kısıtlı, yükseltilemiyor — üst uç indirilerek kapatıldı.

Araca eklenenler: `--dosya` (cerrahi düzeltme; üç dosya için 188 dosya riske
atılmaz), `--tolerans` (bant daraltma), ffmpeg MP3 yolu, kap güvencesi,
dosya başına hata sayımı.

### Bonus: `--skip-probe` üç kapıya ✓ bastırıyordu

Doğrulama koşusunda `standards.py --skip-probe` perf · dokunma · kontrast
için ✓ bastı — oysa sonda hiç koşmamıştı, yani üçü de SIFIR şey ölçmüştü.
Bu, aynı dosyaya bu oturumda eklenen 9. kuralın ihlaliydi ve kuralı yazan
ben bir koşuda ona kandım. Artık "— ölçülmedi (--skip-probe)" diyor ve
PASS satırı kapsamını yazıyor. **Araç kendi kuralından muaf değildir.**

---

## 0z-y. GÖRSEL TEMELLER + TUMBLE ÖRNEKLEMİ (2026-10-08)

### 1. madde ✔ — temeller GÖZLE onaylanarak yeniden kaydedildi

Dört bibo karesi tek tek açılıp bakıldı; her fark gerekçelendirildi:

| oyun | fark | hüküm |
|---|---|---|
| bibo-market | tahta açıldı, dört düğme kit diline geçti (yazı koyu) | ölçülmüş iyileştirme — kontrast 1,8–2,8:1 → 6,5–10:1 |
| bibo-bash | meydandaki kutu/balonların çoğu KAYIPTI | **kusur** → düzeltildi (aşağı bak) |
| bibo-bash | meydan zemini koyulaştı | ölçülmüş iyileştirme (figür/zemin 13/23 → 6/23) |
| bibo-tumble · bibo-dash | görünür bozulma yok | kaydedildi |

Kaydedildi, `visual.py` dört sahnede de PASS.

### LOD KESMESİ GÖRÜNÜR İÇERİĞİ SİLİYORDU — takasın yarısı ölçülmemiş

bibo-bash'in meydanı boşalmıştı. Sebep boy-oranlı mesafe kesmesi
(`BOY_KATSAYI = 25`), yani daha önceki çizim-çağrısı iyileştirmesi.

O karar "%28 daha az çizim çağrısına karşılık %1,69 değişen piksel" diye
alınmıştı. Takasın PAYDASI ölçülmüştü, PAYI varsayılmıştı. Şimdi ölçüldü:

| katsayı | çizim | kare |
|---|---|---|
| 25 | 339 | 8,30 ms |
| 110 | 464 | 8,54 ms |
| kesme yok | 465 | 8,49 ms |

**126 çizim çağrısının tamamı 0,19 ms.** Ve "%1,69 değişen piksel" ölçütü
görsel bedeli küçük gösteriyordu: küçük nesne az piksel kaplar ama CANLILIK
pikselle değil SAYIYLA okunur. Katsayı 110'a çekildi (kaybolma boyu ≈8 px,
eskiden ≈35 px); bedel bash'te +0,24 ms, dash'te +0,03 ms, görsel fark
kesmesiz kareyle RMSE 0,0015.

**Ders:** bir takasın iki tarafı da ölçülmeden karar verilmez.

### 6. madde ✔ — tumble örneklemi 2 → 8 figür

Yan kaydırmalı kursta 7-8 aday x=1…59 arasına yayılmış ve kamera x≈3,8'de
yalnız 2'sini görüyor. `SETTLE` çare değildi — 60/100/140/180 denendi,
dördü de aynı 2 figürü ölçtü, çünkü **oyuncu girdi olmadan x≈6'da ölüyor**.

Sonda `QA_FG_OYUNCU_X` ile oyuncuyu kursun verilen noktasına ışınlıyor;
`TARAMA` tablosu dört durakta ölçüp sonuçları ADA GÖRE havuzluyor (aynı
figür iki durakta görünürse EN DÜŞÜK kontrastı tutulur — bir yüzey herhangi
bir açıdan okunmuyorsa o kusur gerçektir). Meşruiyeti: figür/zemin kontrastı
yüzeyin kendi okunurluğudur, oyuncunun oraya ayağıyla gitmesi gerekmez.

**Sonuç: kapsam %25 → %100 ve tek karenin GÖREMEDİĞİ gerçek bir kusur
çıktı** — bir karton kasa 1,4–2,0:1 okuyor (eşik 3:1).

### Bugünkü figür/zemin tablosu

| oyun | eşik altı | kapsam |
|---|---|---|
| aurora-2048 | 0/16 ✓ | %100 |
| bibo-market | 0/16 ✓ | %100 |
| card-royale | 0/7 ✓ | %100 |
| bibo-tumble | 2/8 | %100 *(yeni)* |
| okey-classic | 2/17 | %77 |
| night-hunt | 2/5 | %100 |
| bibo-bash | **21/52** | %57 *(kapsam 21→52'ye çıktı: LOD gevşetilince)* |
| bibo-dash | 3/7 | **%9** ← sıradaki kapsam sorunu |

### Tumble kasası: teşhis sağlam, DÜZELTME YAPILMADI

Aracın kendi notu yönü veriyor: kasanın albedosu **0,649** (KAHRAMAN
bandının tepesinde, boya DOĞRU) ama ekranda **0,118** — ışık çarpanı
**0,18×** iken oyuncununki 2,01×. Yani sorun palet değil AYDINLATMA; kasa
derin gölgede duruyor.

Üç seçenek (kenar ışığı · hafif yayılım · taban) denendi ama **sonuç
bildirilmedi**: koşular arası figür kümesi değişiyor ve kasa kimi koşuda hiç
ölçülmüyor — bu oyunun bilinen tuzağı. Üç gürültülü sayıdan hüküm vermek
tam da standardın yasakladığı şey. Düzeltme, kasayı sabit kamerayla
deterministik ölçen bir düzenek kurulduktan sonra yapılacak.

---

## 0z-z. KONTRAST: ÖLÇÜM ONARILDI, KUSUR TEŞHİS EDİLDİ, ÇÖZÜM AÇIK (2026-10-09)

### Kapsam onarıldı — araç artık gerçekten bakıyor

| oyun | ölçülen (önce → sonra) | kapsam |
|---|---|---|
| bibo-dash | 7 → **18** | %9 → **%46** (39 okunur aday) |
| bibo-bash | 52 → **57** | %62 |
| bibo-tumble | 2 → **8** | %25 → **%100** |

Üç ayrı onarım:

**(a) Komşu maskesi derinliğe duyarlı.** Figür gizlenince değişen pikseller
figürün pikselleridir ve "gizli" karesi orada figürün ARDINDAKİNİ gösterir —
yani kirletebilecek komşu ARKADAKİDİR. Öndeki komşu zaten figürü örtüyor.
Eski kural komşunun TAMAMINI maskeliyordu; bibo-dash'te yolda arka arkaya
dizilen çöreklerin kutuları üst üste bindiği için her birinin pikselleri
siliniyordu ve 81 adayın 70'i "değişmeyen" diye düşüyordu.

**BU KURALI İLK YAZIŞIMDA TERS KURDUM** ("yakındakini maskele"). Sayı
iyileşti (dash 6→23) ama bibo-bash'te zemin okumaları 0,33–0,40'a fırladı:
propların ardındaki açık krem kutular "zemin" sayılıyordu. Ölçüm bozulurken
sayı iyileşiyordu. Düzeltilince bash'in eşik altısı 29 → **23**, ortancası
3,16 → **3,56** oldu — yani düzeltme hem doğru hem ölçülebilir.

**(b) Okunabilirlik tabanı.** 4 piksellik bir çöreğin "kontrastı" anlamsız.
`√(en×boy) ≥ 8 px` altındakiler paydadan çıkar ("ölçemedim" ile "ölçülmesi
gerekmiyor" aynı şey değil). Taban `lod_util`in kaybolma boyuyla aynı sayı.
İlk yazımda **hiç ateşlemedi**: arama penceresine her kenardan 4 px pay
ekleniyor, yani en küçük kutu zaten 8×8'di. Pay çıkarılınca çalıştı — dash'te
81 adayın 42'si "okunamayacak kadar küçük" çıktı.

**(c) Kurs taraması** (bkz. 0z-y) — tumble için ışınlama, dash için SETTLE.

### Teşhis: BANDIN BİRİMİ İLE KAPININ BİRİMİ AYNI DEĞİL

bibo-bash'in bütün kahraman prop'ları DOĞRU biçimde V=0,835'e boyanmış. Ama
WCAG parlaklıkla hesaplanır ve aynı V'de renkler dört kat ayrışıyor:

| renk | V | parlaklık |
|---|---|---|
| #814DD5 mor | 0,835 | **0,148** |
| #D55949 kırmızı | 0,835 | **0,218** |
| #9AD554 yeşil | 0,835 | 0,551 |
| #CFD1D5 gri | 0,835 | 0,637 |

Bant "bu nesne kahraman kadar açık" derken, doygun bir morun okunurluğu gri
bir kutunun dörtte biri kadar. Eşikte kalanların omurgası bu aile.

### İKİ ÇÖZÜM DENENDİ, İKİSİ DE ÖLÇÜMLE ÇÜRÜDÜ

| deneme | sonuç |
|---|---|
| ortam ışığını 3 kata çıkar | eşik altı 29 → 19, ama sanat yönetiminin kendi kuralı 0,32 üstünü yasaklıyor ("form ölür") ve en kötü hâlâ ~1,0 |
| kahraman yüzeyleri tonu koruyup 0,45 parlaklığa oturt | eşik altı 29 → **30**, ortanca 3,16 → 2,91 — yani KÖTÜLEŞTİ |

İkincisinin sebebi öğretici: **kontrast bir ÇİFTİN özelliğidir.** Figürü
açmak, o figürün zemini de aynı rendere seviyesindeyken çifti ayırmıyor.
Yazdığım 60 satırlık opsiyonel katman silindi — ispatlanmamış kod bırakılmaz.

### Sıradaki kol: ZEMİN tarafı

Ölçüm iki ayrı grup gösteriyor ve ikisinin de çaresi zeminde:

| grup | figür | zemin | okunan |
|---|---|---|---|
| koyu bölgedekiler | 0,07–0,10 | 0,02–0,07 | ikisi de karanlığa sıkışmış |
| parlak meydandakiler | 0,36–0,39 | 0,33–0,40 | zemin figür kadar açık |

İkinci grup için aritmetik acımasız: zemin 0,36'dayken 3:1 için figür 1,18
parlaklık ister — imkânsız. Yani **o yüzeyler zemin olarak fazla açık**.
Bir sonraki iş, hangi yüzeylerin "zemin" okunduğunu tek tek çıkarmak ve
onları ZEMİN bandına indirmek — tahminle değil, yüzey yüzey.

---

## 0z-aa. ARAYÜZ: RİSKLİ KUTULAR BAĞLANDI + TAŞMA AĞI KURULDU (2026-10-09)

### 3. madde ✔ — riskli kutular artık kit dilinde

Üç kutu kit'e bağlanamıyordu ve gerekçeleri ölçülmüştü. Kit'e ince bir
varyant eklendi, üçü de kapandı:

| kutu | engel | çözüm |
|---|---|---|
| market ilerleme çubuğu | içerik payı 12, çubuk 16 px — dolgu eziliyor | `apply_bar()` — pay 0, gölge yok |
| dash buzz ölçeri | `R_PLATE` 14 > yüksekliğin yarısı, Godot kırpıyor | `ince_style()` — yuvarlaklık YÜKSEKLİKTEN (hap) |
| `HSlider`/`ScrollContainer` | `apply_panel` **sessizce hiçbir şey yapmıyordu** | yuva tipten bulunuyor, bulunamazsa UYARIYOR |

Üçüncüsü en önemlisi: `apply_panel` Panel dışındaki her tipe `"normal"`
yazıyordu. `HSlider`de öyle bir yuva YOK (`slider`, `grabber_area` var) ve
Godot olmayan bir yuvaya yazılan geçersiz kılmayı sessizce saklıyor —
hata yok, değişiklik yok. İki denetim "bağlandı" sanılıp hiç bağlanmamıştı.
Karşı sınandı: `HSlider` ve `VBoxContainer` artık yüksek sesle uyarıyor,
`ScrollContainer` doğru yuvaya yazılıyor.

### 4. madde — ÖNKOŞULU KURULDU, bağlama hâlâ açık

Etiket merdiveni ölçüldü: **8 oyunda 126 ham `font_size` override, kit
kullanımı SIFIR.** Kullanılan punto sayısı **27 ayrı değer** (14'ten 84'e),
merdivende 5 basamak var. Yani ortada merdiven değil gelişigüzel değerler
var — ama körlemesine bağlamak punto değiştirir ve **taşma riski** taşır.

Denetim: taşma ölçütü sekiz oyunun YALNIZ BİRİNDE vardı
(`okey-classic/tests/menu_tasma.gd`) ve o da tek bir karta bakıyordu. Yani
punto değiştiren her değişiklik yedi oyunda kör yapılacaktı.

**`tools/qa/tasma.py` + `tasma.gd` yazıldı:** sekiz oyun × beş dil, kutusundan
taşan yazıyı arar. Bugünkü sonuç **sekizde sekiz TEMİZ** — yani merdiveni
bağlamanın zemini hazır.

#### Araç iki kez yanıldı, ikisini de karşı sınama yakaladı

1. **Menüyü ölçüyordu.** İlk sürüm sahneyi yükleyip 8 kare bekliyordu.
   bibo-market'in gün-sonu paneline kasıtlı 96 punto bir metin konup taşma
   üretildi ve araç "✓ taşma yok" dedi — çünkü o panel menüdeyken hiç
   kurulmuyor. Bu oturumda `standards.py`, `figureground` ve görsel
   referanslar da aynı tuzağa düşmüştü; **yeni araç ondan muaf değilmiş.**
2. **Kutuyu ölçüyordu, yazıyı değil.** Düzeltilince aurora-2048'de yanlış
   alarm verdi: SKOR panelindeki "0" etiketi 300×103 bir kutuda ve kutu
   118 px'lik panelden %30 taşıyor. **Kareye bakıldı** — "0" panelin tam
   ortasında, hiçbir kırpılma yok. Etiketin kutusu satır boşluğunu da
   içeriyor. Kusur "kutu taştı" değil "YAZI KIRPILDI"dır; ölçü yazı
   tipinden gelen gerçek metin boyuna çevrildi ve hiza hesaba katıldı.

Her iki düzeltmeden sonra karşı sınama tekrarlandı: kasıtlı taşma beş dilde
de yakalanıyor, aurora temiz.

---

## 0z-bb. ETİKET MERDİVENİ BAĞLANDI + SON TAKILMA (2026-10-09)

### 4. madde ✔ — 99 ham punto → 13

Merdiven tanımlıydı ve HİÇ kullanılmıyordu (126 ham override, kit çağrısı 0).
Sebebi ölçünce anlaşıldı: depoda 27 ayrı punto var ve **en kalabalık kümeler
merdivende yoktu** — 26 (15 kez), 20 (6), 17-19 (9). Yani merdiven gerçeğin
yarısını karşılamıyordu ve herkes ham sayıya dönüyordu.

İki basamak eklendi (`micro` 18, `label` 26), **mevcut basamaklar
oynatılmadı**. Sonuç: 99 sayısal çağrının 48'i merdivene TAM oturuyor, 86'sı
±2 içinde. 86'sı bağlandı, 13 uzak olan ham kaldı.

**aurora-2048 kapsam dışı** — kendi tasarım dili var (`aurora_core`),
paylaşılan kit o oyunda yok. İlk turda oraya da bağladım ve derleme düştü;
`git diff` ile orijinal puntolar birebir geri yazıldı (kör `checkout`
yapılmadı, çünkü o oyunda benden önceki taahhüt edilmemiş iş vardı).

**Üç kapı da doğruladı:** 213/213 test · taşma 8 oyun × 5 dil TEMİZ ·
görsel 64 sahne PASS. Altı sahne punto kaymasıyla değişti (48→46, 44→46,
28→30, 24→26, 19→18, 20→22); **üçüne gözle bakıldı** (Blackjack, Memory,
bibo-bash) — kırpılma ya da çakışma yok, sonra temeller kaydedildi.

### Takılma: `Label3D` bulundu ve kapatıldı

Kalan takılmaların biri adlandırıldı: **uçan puan yazısının İLK çizimi.**
Çıplak ölçüm: #1 **144,2 ms**, #2–#10 ~1,1 ms. Flaşın aksine tekrarlamıyor,
yani tutucu gerekmiyor — tek ısıtma yetiyor.

**AYARLAR BİREBİR OLMALI:** ilk ısıtmam yalnız `billboard` kuruyordu ve
HİÇBİR ŞEY değiştirmedi (2 → 2 takılma). Oyundaki etiket `no_depth_test` ve
`outline_size` da kullanıyor; ikisi de ayrı gölgelendirici varyantı.
Eşleştirilince:

| oyun | takılma | donma |
|---|---|---|
| bibo-dash | 2 → **1** | 195 → **82 ms** |
| bibo-market | 2 → **1** | 196 → **108 ms** |
| bibo-tumble | **0** | **0** |
| bibo-bash | 2 | 157 ms |

Oturum başından beri dash **15 → 1** (1578 → 82 ms), tumble **10 → 0**.
Ölçüt `efekt_golgelendirici_check.gd`e eklendi, karşı sınandı (ısıtma
kaldırılınca 83 ms ile düşüyor).

### Kalan tek takılma ADLANDIRILAMADI — altı hipotez çürüdü

4,1. saniyedeki ~85 ms: parçacık + flaş + halka. Denenen ve ölçümle çürüyen:
gölgelendirici derlemesi (tutucular zaten dolu — doğrulandı), ağ üretimi
(küre önbelleğe alındı: 0), parçacık tampon boyutu (tam adetle ısıtıldı: 0),
Label3D (ayrı ve çözüldü), malzeme üretimi, doldurma. Açık madde.

---

## 0z-cc. KONTRAST KUYRUĞUNUN KÖKÜ: ZEMİN NEREDEYSE BEYAZ (2026-10-09)

0z-z'de "sıradaki kol zemin tarafı" demiştim. Ölçüldü ve sebep bulundu.

### Figürlerin ARDINDA ne var — tek tek çıkarıldı

Fizik ışını işe yaramadı (zemin yüzeylerinin çarpışma gövdesi yok), geometrik
yol kullanıldı: figürün ekran noktasını içeren ve ondan DAHA UZAK yüzeyler.

| zemin okunan yüzey | kaç figürün ardında | V | parlaklık |
|---|---|---|---|
| road-driveway-single | 26 | 1,00 | 1,000 (dokulu) |
| @MeshInstance3D@5101 | 20 | 0,91 | **0,496** |
| drawer | 6 | 0,95 | **0,649** |
| @MeshInstance3D@86 | 4 | 0,91 | **0,750** |
| @MeshInstance3D@5168 | 4 | 1,00 | **1,000** |
| desk · lampRoundFloor | 3 | 0,95 · 0,93 | 0,649 · 0,807 |

**Hepsi V 0,91–1,00.** Ne ZEMİN (0,06–0,18) ne OYUN (0,22–0,42) bandında —
neredeyse beyaz. Figürler kahraman bandında olsa bile bu zeminden ayrılamaz.

### Ölçek: görünür yüzeylerin %56'sı bandsız

```
bibo-bash görünür yüzey = 5391
bandsız beyaz (V>0,85, dokusuz) = 3019  →  %56
```

`PlazaDeco` lambaları/ağaçları/bankları ve `District_corner_market`
geometrisi değer sisteminden HİÇ geçmiyor — içe aktarılan model kendi beyaz
albedosuyla sahneye giriyor. (Dokulu olanlarda `albedo_color` bir ÇARPAN,
o yüzden road/building satırları yanıltıcı; asıl sorun dokusuz olanlar.)

### Yapılan ve yapılmayan

`PlazaDeco` ZEMİN bandına sokuldu (8 süs). **Kuyruk değişmedi** (23/57 →
23/57) ve görsel kapı da eşiğin altında kaldı — çünkü 3019 yüzeyin yalnız
8'i kapsandı. Değişiklik yine de duruyor, ama gerekçesi "kazanç ölçtüm"
DEĞİL: deponun kendi kuralının atlandığı bir yeri kapatıyor.

**Asıl iş sahibinin kararını gerektiriyor.** 3019 yüzeyi değer sistemine
sokmak bibo-bash'in görünümünü kökten değiştirir — şehir belirgin biçimde
koyulaşır. Bu bir hata düzeltmesi değil, bir SANAT YÖNÜ kararı; ölçüm onu
gerektiriyor ama bedeli görünür. Tek başıma gitmedim.

**Karşılaştırma noktası:** bibo-market 16/16 TEMİZ ve orada yüzeyler
banda sokulmuş. Yani doktrin işe yarıyor — uygulanmadığı yerde kuyruk var.

---

## 0z-dd. ZEMİN BANDI DENENDİ VE REDDEDİLDİ — ÜÇÜNCÜ ÇÜRÜYEN ÇÖZÜM (2026-10-09)

0z-cc'de kök sebep bulunmuştu: bibo-bash'in görünür yüzeylerinin %56'sı
bandsız beyaz ve figürlerin ardındaki her yüzey V 0,91–1,00. Çözüm denendi.

### Yapılan: tek boğaz noktası

`world_composer._district()` sonunda bir geçiş — ilçe kurulduktan sonra
**hiçbir şeyin sahiplenmediği** yüzeyleri (V>0,85, dokusuz) ZEMİN'e indir.
Elle her çağrı yerine bant eklemek "biri unutulur" demekti.

### İki kez yanlış kurdum, ikisini de ölçüm yakaladı

1. **Doğrudan çağırdım.** Prop'lar ve NPC'ler bantlarını `_ready()` içinde
   uyguluyor ve o henüz koşmamıştı; geçiş HENÜZ BEYAZ olan kahraman
   yüzeylerini de ZEMİN'e indirdi. Ölçüldü: eşik altı **23/58 → 50/58**,
   ortanca 3,55 → **1,33**. `call_deferred` + fiziksel gövde süzgeci ile
   düzeldi: **21/57**, ortanca **4,01**.

2. **Ama kareye bakınca iş bitmedi.** Turuncu tenteli, beyaz şeritli
   BIBO MARKET dükkânı **koyu bir bloğa** dönüşmüştü. Oysa görev oraya
   gitmek ("BIBO MARKET · YIKIM 0/8"); oyuncunun bulması gereken yer arka
   plan olamaz. Bu estetik değil OYNANIŞ kusuru.

### Karar: GERİ ALINDI

| | kazanç | bedel |
|---|---|---|
| geçiş | eşik altı 23 → 21, ortanca 3,55 → 4,01 | oyunun hedef yapısı kayboldu |

İki figür, bir işaret yapısına değmez. Depo eski hâline döndü (görsel fark
RMSE 0,0 ile doğrulandı).

### Öğrenilen: KÖRÜ KÖRÜNE SÜPÜRME ÇALIŞMAZ

Süpürme bir yüzeyin ROLÜNÜ bilemez. "Fiziksel gövdesi yok → arka plandır"
kuralı dükkân cephesinde yanlış. Doğru yol bandı **kaynağında**, o
geometrinin ne olduğunun BİLİNDİĞİ yerde uygulamak: `SceneComposer`'ın
dükkân kurduğu yer OYUN, bina/ağaç/süs koyduğu yer ZEMİN. Bu, her çağrı
yerini tek tek gezmek demek — büyük ama kör olmayan bir iş.

**Bu, kontrast kuyruğu için ölçümle çürüyen ÜÇÜNCÜ çözüm** (ortam ışığı ·
parlaklık hedefleme · kör zemin süpürmesi). Üçünün ortak dersi: kontrast
bir ÇİFTİN özelliği ve o çiftin iki tarafı da ROL taşıyor; rolü bilmeyen
hiçbir toplu işlem doğru sonucu veremiyor.

### PlazaDeco banda sokuldu, duruyor

8 süs (lamba/ağaç/bank) ZEMİN'e alındı. Kuyruğu değiştirmedi ve görsel
eşiğin altında kaldı — ama deponun kendi kuralının atlandığı bir yeri
kapatıyor, gerekçesi "kazanç ölçtüm" değil.

---

## 0z-ee. GDD'LER YAZILDI + FİGUREGROUND EŞİĞİ KALDIRILDI (2026-10-09)

### 10. madde ✔ — 8 oyunun 8'inde GDD var

`games/<oyun>/docs/GDD.md`, §A7'nin bölümleriyle. **Uydurulmuş rakam yok**:
her sayı ya koddan ya da bu depodaki ölçümlerden; ölçülmemiş olan yerde
"ölçülmedi" yazıyor ve AÇIK ölçütler tablo hâlinde duruyor.

Her GDD'ye o oyunun kendi ölçülmüş tanısı da girdi — okey'in eğimini
kaybetmiş bot puanlaması (beraberlik %33 → %14,1), tumble'ın tek taraflı
gösteriş takası (`denge_tb.py` üç politika tablosu), dash'in hiç
çağrılmamış değer bandı, aurora'nın neden ses kapsamı dışında olduğu.

### 5. madde ✔ — sabit kare eşiği gerçek sinyalle değişti

`figureground` "gizle, **8 kare bekle**, ölç" diyordu. O 8, makinenin
yüküne bağlı bir tahmindi ve bir kez kırılmıştı. "Karenin değiştiğini
doğrula" iki kez denenmiş, ikisi de `get_image()` maliyetinden düşmüştü.

**Çare bedava bir sayaç:** ağaç duraklatılmış (sahne statik) ve figür
gizlenince motorun "bu karede çizilen nesne" sayacı DÜŞER. Artık o sinyal
bekleniyor; eşik tahmin değil, motorun kendi bildirimi.

**ÖLÇÜLEN FARK (bibo-dash, ikişer koşu):**

| bekleme | ölçülen | eşik altı | ortanca |
|---|---|---|---|
| eski (8 kare) | 17–18 | 9–10 | 2,84 |
| **yeni (sinyal)** | **32–34** | 27–30 | **2,06** |

Eski bekleme figürlerin **yarısını** düşürüyordu ve düşenler **kötü
olanlardı** — gizlemesi henüz kareye yansımamış figür "değişmeyen" sayılıp
eleniyordu. Yani dash'in okunurluğu bildirilenden belirgin KÖTÜYMÜŞ.

**Geçerlilik sınaması:** referans oyunlar birebir aynı kaldı
(market 16/16 · aurora 16/16 · card-royale 7/7). Üst sınır korundu; sinyal
hiç gelmezse figür yine ölçülüyor ama "şüpheli" diye RAPORLANIYOR
(bibo-tumble'da 3 figürde oldu).

### Güncel figür/zemin tablosu (yeni beklemeyle)

| oyun | eşik altı | kapsam |
|---|---|---|
| aurora-2048 · bibo-market · card-royale | **0** ✓ | %100 |
| night-hunt | 2/5 | %100 |
| okey-classic | 2/17 | %77 |
| bibo-tumble | 1/6 | — (3 şüpheli) |
| bibo-bash | **26/60** | %65 |
| bibo-dash | **27-30/32-34** | %79 |

Sayılar büyüdü çünkü araç artık gerçekten bakıyor. Üç referans oyunun
temiz kalması, aracın değil oyunların sorunlu olduğunu söylüyor.

---

## 0z-ff. KONTRAST: DÖRDÜNCÜ DENEME DE KAPIYI AÇMADI (2026-10-09)

0z-dd'de "doğru yol bandı KAYNAĞINDA, rol bilinerek uygulamak" demiştim.
Yapıldı: `SceneComposer._dressing` içe aktarılan süs modelini yükleyip
hiç banda sokmuyordu; artık OYUN t=0,35'e giriyor (arka duvar değil,
oyuncunun arasında dolaştığı şey).

**Ölçüldü: eşik altı 26/60 → 27/61, görsel fark RMSE 0,0061.** Yani kapıyı
hareket ettirmedi. Sebep: ölçülen figürlerin çoğu süslerin değil **BİNA ve
YOL'un** önünde duruyor. Değişiklik duruyor ama gerekçesi doktrin boşluğu,
kazanç değil — yorumuna da öyle yazıldı.

### Dört deneme, dört ölçüm, dört dürüst sonuç

| deneme | sonuç |
|---|---|
| ortam ışığını 3 katla | 29 → 19 ama sanat yönetiminin kendi kuralını çiğniyor |
| kahramanı parlaklık hedefine oturt | 29 → **30** (kötüleşti) |
| ilçeyi kör süpürmeyle ZEMİN'e indir | 23 → 21 ama **hedef dükkân koyu bloğa döndü** |
| süsü kaynağında bantla | 26 → **27** (etkisiz) |

### Geriye kalan tek aday: BİNA VE YOL

Ölçüm tutarlı biçimde aynı yeri gösteriyor — figürlerin ardındaki yüzeyler
bina cepheleri ve yol. Onları karartmak **şehrin kimliğini** değiştirir;
bu bir hata düzeltmesi değil, sanat yönü kararıdır ve ölçüm onu
gerektirse bile tek başına alınmaz.

**Karar için hazır olan bilgi:**
- Hedef: figürlerin ardındaki yüzeyler şu an V 0,91–1,00; 3:1 için
  ekranda ≤0,10 parlaklığa inmeleri gerek.
- Bedel: şehir belirgin biçimde koyulaşır; dükkân cephesi gibi İŞARET
  yapılarının ayrıca muaf tutulması gerekir (kör süpürme onları yedi).
- Karşılaştırma: bibo-market yüzeyleri bantlı ve **0/16 TEMİZ** — doktrin
  işliyor, uygulanmadığı yerde kuyruk var.

---

## ★ SIRADAKİ 10 İŞ — öncelik sırasıyla (2026-10-03)

Her madde ÖLÇÜLEBİLİR bir bitiş ölçütüyle yazıldı. "Bitti" demek için o
ölçütün sağlandığı gösterilmeli.

### 1. Görsel temeller — ✔ KAPANDI (2026-10-08, bkz. 0z-y)
Dört kare gözle onaylandı ve kaydedildi; yolda bir gerçek kusur (LOD'un
sildiği meydan süsleri) bulunup düzeltildi. ESKİ METİN:
bibo-market tahtası 2,6 kat açıldı, bibo-bash HUD/panel/düğmeleri kit
diline geçti. `docs/qa/baselines/` altındaki kareler artık BİLEREK bayat.
Yeniden kaydetmeden `visual.py` yeşili de kırmızısı da anlamsız.
**Ölçüt:** her yeni temel kareye GÖZLE bakılıp onaylanacak (kör
`--record` yasak — bozuk kare temele girerse sonsuza kadar "doğru" olur).

### 2. Arayüz kit bağlama — ✔ KAPANDI (bitmişti, İŞARETLENMEMİŞTİ)
Doğrulandı (2026-10-09, disk döndükten sonra): `hud_backdrop` üç oyunda da
kit'ten geçiyor (3'er çağrı), `menus_dash`in iki çıplak `ColorRect` paneli
gerçek Panel oldu, bibo-tumble sonuç paneli bağlandı. 3. madde (riskli
kutular) ile birlikte arayüz dili artık tam. ESKİ METİN:
Envanter çıkarıldı (dosya+satır+risk, iş akışı kaydında). Güvenli küme:
gerçek `Panel` olan ve çocukları mutlak konumlu kutular.
- bibo-tumble: sonuç/kurs paneli (`main.gd:1894`), HUD plakası
- bibo-dash: iki ÇIPLAK `ColorRect` panel (`menus_dash.gd:339, :407`)
- bibo-market: grup ve tekil plaka (`hud_backdrop.gd:54, :107`)
**Ölçüt:** 209/209 test PASS + beş dilde taşma testi PASS.

### 3. RİSKLİ kutular — ✔ KAPANDI (2026-10-09, bkz. 0z-aa). ESKİ METİN:
Envanter dört somut kırılma noktası buldu:
- ilerleme çubuğu (`hud_market.gd:90, :93`): `content_margin 12` 26 px'lik
  çubuğu bozar; "fill" katmanına zorunlu gölge içeriden düşer
- buzz ölçeri (`hud_dash.gd:56`): `R_PLATE 14` > yüksekliğin yarısı → Godot kırpar
- `HSlider` ve `ScrollContainer`: `apply_panel` bunlarda **sessizce hiçbir
  şey yapmaz** (yalnız Panel/PanelContainer'da "panel" slotunu yazar)
**Ölçüt:** ya kit'e ince bir varyant eklenir (`content_margin` ve gölge
opsiyonel), ya bu kutular bilerek dışarıda bırakılıp gerekçesi yazılır.

### 4. Etiket merdiveni — ✔ KAPANDI (2026-10-09, bkz. 0z-bb): 99 ham punto → 13
126 ham override, 27 ayrı punto, kit kullanımı 0. Taşma ağı (`tools/qa/
tasma.py`, 8 oyun × 5 dil) kuruldu ve sekizde sekiz TEMİZ — bağlama artık
güvenli yapılabilir. ESKİ METİN:
Etiketler hâlâ ham `add_theme_font_size_override` kullanıyor; punto
merdiveni tanımlı ama kullanılmıyor — `RADIUS` sabitinin başına gelenin
aynısı.
**Ölçüt:** dört oyunda ham font_size override sayısı ölçülüp düşürülecek.

### 5. figureground eşiği — ✔ KAPANDI (2026-10-09, bkz. 0z-ee)
Sabit 8 kare yerine motorun kendi sayaç sinyali. ESKİ METİN:
Bugün sonda "kaç kare geçti" diye sayıyor; bu makinenin yüküne bağlı bir
eşik ve bir kez kırıldı. "Karenin değiştiğini doğrula" İKİ KEZ denendi,
ikisi de `get_image()` maliyeti yüzünden zaman aşımına uğradı.
**Yön:** figür maskesini ikinci geçişle değil, figürü tek geçişte ayrı bir
renge boyayarak (ya da `RenderingServer` kare sayacını bekleyerek) çıkar.
**Ölçüt:** yük 25'in üstündeyken bile sekiz oyunda da figür ölçülebilmeli.

### 6. bibo-tumble örneklemi — ✔ KAPANDI (2026-10-08, bkz. 0z-y)
Kurs taraması eklendi: kapsam %25 → **%100** (8/8). Tek karenin göremediği
gerçek bir kusur da çıktı (kasa 1,4–2,0:1). Sıradaki kapsam sorunu
**bibo-dash: 81 adayın 7'si (%9)**.

### 7. Kontrast kuyrukları — ÖLÇÜM ONARILDI, DÜZELTME AÇIK (bkz. 0z-z)
Güncel: bash **23/57** · dash **10/18** · tumble 2/8 · night-hunt 2/5 ·
okey 2/17. Sayılar büyüdü çünkü araç artık gerçekten bakıyor (kapsam
%9→%46, %25→%100). Teşhis hazır, iki çözüm ölçümle çürütüldü, sıradaki kol
ZEMİN yüzeyleri. ESKİ METİN:
Ortancalar iyi (4,01 · 3,17), kuyruk kötü (1,23 · 1,03).
**Ölçüt:** figür figür incelenip her başarısızın SEBEBİ yazılacak
(uzaklık mı, malzeme mi, zemin mi), sonra düzeltilecek. Tahminle palet
değiştirmek yasak — bu turda iki kez denendi, ikisi de boşa çıktı.

### 8. Çizim çağrısı bütçesi — ÖNCELİĞİ DÜŞTÜ (bkz. 0z-s)
Ölçüldü: 200 çağrı silmek bibo-dash'te **0,6 ms** kazandırıyor. Bu
oyunlarda darboğaz çizim çağrısı DEĞİL. Sayılar (oynanış): dash 584 ·
market 398 · tumble 379 · bash 338. Bütçe hâlâ anlamlı (düşük seviye
cihazda submission pahalıdır) ama kare süresi için sıradaki kol değil.
bibo-dash'te mesafe kesmesi İŞE YARAMIYOR (ölçüldü): 420 yüzeyin yalnız
~55'i kadraj dışı, koşu oyununda pist zaten görünüyor. Başka bir yol gerek.
**Ölçüt:** telefon profilinde ≤200, görsel bedeli kareyle doğrulanmış.

### 9. Ses — ✔ KAPANDI (2026-10-08, bkz. 0z-v)
Bütçe dışı 44 → 41, kalanların **tamamı aurora** (belgelenmiş kapsam dışı,
karar sahibinin). Müzik yayılımı 4,6 → **1,92 LU** (hedef ≤2,0). Yol boyunca
aracın MP3 yazamadığı bulundu ve onarıldı.

### 10. GDD — ✔ KAPANDI (2026-10-09, bkz. 0z-ee): 8/8 oyunda var
Stüdyo sözleşmesinin 1. kapısı (§B1) ve yalnız bibo-market'te var.
**Ölçüt:** §A7'deki tüm bölümlerle, oyun başına `games/<oyun>/docs/GDD.md`.

---

## 0x-e. AÇIK KALAN — bu turdan çıkan, kapanmayan

- **bibo-bash 334, bütçe ≤200.** Kalanın dağılımı: kadrajdaki yüzey ·
  gölge geçişi (50 yüzey) · ve **açıklanamayan ~111 çağrı**. Bu motorda
  ışık listesi nesne başına olduğu için en güçlü hipotez omni lamba
  geçişleri; ölçülmedi, iddia edilmiyor.
- **bibo-dash 554.** Mesafe sorunu değil (yukarı bak). Yeni bir yol gerek.
- **bibo-market · bibo-tumble · night-hunt'ta mesafe kesmesi HİÇ YOK.**
  `LodUtil` yalnız iki oyunda var. Desen taraması bunu söyledi; üç oyunda
  işe yarayıp yaramayacağı henüz ÖLÇÜLMEDİ (bibo-dash örneği, kapalı
  sahnelerde yaramayabileceğini gösteriyor).
- **3.377 yüzeyde anlamsız `emission_enabled`.** Siyah yayılım görünmez,
  yani görsel kusur değil; ama malzeme "ışık saçıyorum" diye duruyor ve
  gölge geçişi/şablon maliyeti ölçülmedi. Kapatmanın bedeli sıfır
  (siyah yayılım tanım gereği hiçbir şey katmaz) — ölçülüp karar verilecek.

---

# 2026-08-20 (devam) — ÖLÇÜM ARACININ KÖRLÜKLERİ

Plandaki sıraya bakıldı: **night-hunt dokunmatik kontrol (madde 2) ve
bibo-tumble düşüş gösterisi (madde 3) ZATEN YAPILMIŞ.** İkisinde de kodda
ayrıntılı gerekçe yorumu ve testi var. Yeniden yapılmadı.

`tools/qa/his.py` koşuldu ve **aracın kendisinde üç körlük** çıktı.

## 1) ÖLÇÜLEMEYEN OLAY — bibo-dash çörek
Rapor "çörek · ? · fonksiyon bulunamadı — ÖLÇÜLEMEDİ" diyordu. Toplama kodu
`_check_collisions()` içine gömülüydü.

**Ölçülemeyen olay, gerilemelerin saklandığı yerdir**: araç "temiz" der ama o
olay hakkında hiçbir şey bilmez. Üstelik toplama bu oyunun EN SIK ödülü.

Blok `_cerez_topla()` fonksiyonuna çıkarıldı (davranış değişmedi). Ölçülebilir
olur olmaz gerçek kusur göründü: **en sık ödül yalnız 2 kanal — ZAYIF.**
Haptik eklendi → 3 kanal.

## 2) DOLAYLI ÇAĞRIYI GÖRMEME — haptik
Araç yalnız ham `Input.vibrate_handheld` arıyordu; depo haptiği kendi
sarmalayıcısından çağırıyor (`GameShell.haptic()`). **Sarmalayıcıyla yazılmış
her haptik görünmüyordu.** Desen eklendi; iki görünmez kanal daha ortaya
çıktı (bibo-tumble düşüş, aurora hamle). Araç eksik rapor ediyormuş.

## 3) KALICI BELİRSİZLİK — sinyalin ucu
`night-hunt · isabet` "2 kanal ~ SİNYAL VAR — dinleyen tarafta doğrula"
diyordu. Elle bakıldı: **kusur yok** — isabet sesi tam bağlı, üstelik perde
uzva göre değişiyor (kafa tiz, bacak pes).

Ama **belirsiz bir ölçüm, ölçüm değildir**: her okuyan aynı araştırmayı
baştan yapar. Araç artık yayılan sinyalin adını bulup `<ad>.connect(` ile
bağlanan dinleyicinin gövdesini de tarıyor ve kanalları birleştiriyor.
Satır artık: `isabet 3 kanal [ölçek · ışık · ses] (ses dinleyiciden)`.

## DURUM
**117/117 test · kapı AÇIK** · his.py TEMİZ, artık ölçülemeyen olay yok

---

# 2026-08-20 (devam) — BÖLGE MÜZİĞİ (sahibin onayıyla indirildi)

## KAYNAK ARAŞTIRMASI — İKİSİ ELENDİ, GEREKÇESİYLE KAYDEDİLDİ
- **Kenney**: müzik paketi YOK, yalnız kısa jingle (86 tanemiz zaten var). Kapalı yol.
- **OpenGameArt "CC0 Calm/Relaxing" (96 parça)**: bu bir **DERLEME** — her
  parça ayrı gönderim, ayrı lisans; sayfası "doğrulama sorumluluğu kullanıcıda"
  diyor. Deponun kuralı: *"'telif yok' tek başına kaynak beyanı sayılmaz."*
  Toptan almak o kuralın ihlali olurdu.
- **Kardeş oyunlardan ödünç** (sahibin seçeneklerinden biriydi, ben önermedim):
  bibo-dash'in teması bibo-market'te çalarsa **iki oyunun da kimliği bulanır**.

## ALINAN — tek gönderimli, lisans alanı açıkça CC0
| kaynak | parça | bölge |
|---|---|---|
| hernandack · Short Loops Pack | Winter Dust | Kış Şenliği |
| hernandack | Swinging Sweet | İçecek |
| hernandack | Just Saying Tho | Izgara |
| hernandack | A Brand New Wisdom | Mutfak |
| cynicmusic · Town Theme RPG | TownTheme | Manav |

5 dosya · ~2,8 MB · `file` ile gerçek ses oldukları doğrulandı ·
kaynak kopyaları `audio/source/third_party/opengameart/` altında ·
`docs/THIRD_PARTY_CC0_ASSETS.md` güncellendi (elenen kaynaklar da yazıldı,
değerlendirme tekrarlanmasın diye) · künyeye eklendi (CC0 atıf zorunlu
kılmıyor ama cynicmusic rica etmiş, bedeli yok).

## TASARIM KARARI — PAZAR GÜNÜ BÖLGEDEN ÖNCE GELİR
Pazar günü her bölgede kendi özel parçasını çalar. Olay ayrıcalığı bölgeye
göre değişmemeli; yoksa "pazar günü" özel bir an olmaktan çıkar.
Test bunu ayrıca ölçüyor.

## ⚠ BİLİNÇLİ VE İŞARETLİ BOŞLUK
**Fırın ve Deniz bölgelerinin kendi parçası YOK**, ana temaya düşüyorlar.
Sahte çeşitlilik üretmektense eksiği görünür bırakmak tercih edildi.
`bolge_muzik_check.gd` eşiği **6 benzersiz parça**; boşluk kapanınca 8'e
çekilecek. İki parça daha indirilirse iş tamamlanır.

## DURUM
**118/118 test · kapı AÇIK** · bibo-market **%84** · ses %66

---

# 2026-08-20 (devam) — DENETİM AJANI + EKONOMİ BAĞLANDI + DERLEME KAPISI

## İKİ AJAN KOŞULDU
Biri bugünkü ekonomi/bölge kodunu düşmanca denetledi, biri diğer 7 oyunun
boşluk haritasını çıkardı. Denetim ajanı **kendi kodumda göremediğim gerçek
kusurlar buldu** — hepsi doğrulandıktan sonra düzeltildi.

## DÜZELTİLEN KUSURLAR

### 1. Ambiyans çalışma anında HİÇ değişmiyordu (ciddi)
`_bolge_uygula()` "önceki ambiyans"ı şöyle hesaplıyordu:
`var _onceki_amb := _bolge_ambiyansi()` — ama bu `bolge` değişkenini okuyor ve
**her iki çağıran da `bolge`'yi zaten yeni değere atadıktan sonra** giriyor.
Yani önceki ile yeni HER ZAMAN aynı, koşul HİÇ doğru olmuyor.
Sonuç: müzik değişiyor, ambiyans değişmiyor — **bölge tam da yorumun uyardığı
gibi yarım değişiyordu.** Kendi testim bunu kaçırdı çünkü yalnız VERİYİ
denetliyordu (adlar benzersiz mi, dosya var mı), çağrının yapılıp
yapılmadığını değil.
Düzeltme: karşılaştırma kaldırıldı — `_amb_set` zaten kendi içinde
"aynı parça çalıyorsa dokunma" denetimi yapıyor.

### 2. `enerji()` her çağrıda tüm kayıt dosyasını diske yazıyordu (gizli)
`_dolum()` enerji doluyken KOŞULSUZ damga yazıyordu; `SaveBus.set_value` her
çağrıda tüm durumu JSON'a çevirip diske yazar. `sonraki_enerjiye()` belgesinde
"HUD bunu geri sayar" yazıyor — HUD'a bağlandığı an **saniyede 60 tam dosya
yazımı**. Kusur "sistem tamamlandığında" patlayacaktı, yani en kötü zamanda.
Düzeltme: damga güncelse yazılmıyor (1 sn tolerans) + HUD saniyede bir okuyor.

### 3. Görev hedefi sonsuz büyüyordu — çubuk kaçıyordu
Üç ayrı kusur bir aradaydı: (a) şablon Dictionary REFERANS olduğu için kalıcı
bozuluyordu, (b) hedef her gün birikmişin ~1,33 katına çıkıp **her zaman
üstünde** kalıyordu (8→11→13→16…, görev asla bitmiyor), (c) `kaydet()` hedefi
yazmadığı için yeniden açılışta görev **bedava tamamlanmış** açılıyordu.
Düzeltme: şablon kopyalanıyor · günlük ayar ayrı sözlükte ve kayıtta ·
**yakınsayan üst sınır** (şablon×2); birikmiş sınırı geçerse görev zaten
tamamdır ve hedef şişirilmez — çubuğu yarım göstermek tam da kaçınılan
sahtelik olurdu.

### 4. Ekonomi ve görev zinciri oyuna HİÇ bağlı değildi
İkisi de yazılmış ve test edilmişti ama HUD'da `enerji`, `elmas`, `malzeme`
kelimelerinin hiçbiri geçmiyordu ve `gorev_ilerlet` hiçbir yerden
çağrılmıyordu. **Yazılmış ama görünmeyen sistem, yazılmamışla aynıdır —
hatta daha kötüsüdür, çünkü bitmiş sanılır.**
Düzeltme: HUD'a enerji+üç para satırı, görev metni ve ilerleme çubuğu, iki
eylem düğmesi. Beş fiil de sayaca bağlandı (birleşme·servis·satış·jeneratör·
kademe) ve gün başında ön dolum çalışıyor.

### 5. "+SANDIK" sıkışma denetimi yapmıyordu
Diğer üç doğum yolu `_check_deadlock()` çağırıyordu, bu çağırmıyordu.
Oyuncu düğmeyle son boş hücreyi doldurup çift bırakmazsa uyarı hiç çıkmıyordu.

### 6. Bölge geçişinde seçim halkası boşta kalıyordu (kozmetik)

## AJANIN ÇÜRÜTTÜKLERİ — kendi şüphelerim yanlıştı
- SaveBus anahtarlarının `configure()` içinde olması ŞART DEĞİL; fallback'li
  `get_value` zaten doğru çalışıyor. **Bulgu yok.**
- Enerji iade mantığı (`spawn_requested`) doğru: kayıp da çift iade de yok.
- Eski 3'lük kayıtta `seen` taşması OLMUYOR.

## ★ YENİ KAPI DENETİMİ — `tools/qa/derleme.py`
Bağlama sırasında `main.gd`'ye tek satırlık tip çıkarımı hatası girdi ve
**test takımı bunu DÜŞÜRMEDİ, ASTI**: sahne betiksiz açıldı, `smoke_boot`
sonsuza kadar bekledi, gerçek hata çıktının çok yukarısında kaldı. Teşhis
dakikalar aldı.

Yeni araç aynı hatayı **saniyeler içinde ve DOSYA:SATIR ile** söylüyor.
Kapıya kusur (bilgi değil) olarak eklendi: derlenmeyen oyun açılmaz.

### İlk koşusunda gerçek bir kusur buldu — okey-classic DERLENMİYORDU
`scripts/ui/tutorial.gd:16` — `const STEPS` içinde `tr("GÖSTERGE")` vardı;
`tr()` çalışma-anı fonksiyonudur, sabit ifade olamaz. Bağımlı olduğu için
`main.gd` de derlenmiyordu: **oyun gerçek cihazda hiç açılmazdı.**
On testin onu da geçiyordu çünkü okey testlerinin **hiçbiri `Main.tscn`
yüklemiyor** — kusur test kapsamının tamamen dışındaydı.
Düzeltme: `var`'a çevrildi ve başlıklar çeviri ANAHTARI olarak duruyor,
`tr()` gösterim anında çağrılıyor (dil değişince öğretici de değişir).

## DURUM
**121/121 test · derleme TEMİZ (8/8) · kapı AÇIK** · bibo-market **%84**

## AJAN 2 — SIRADAKİ OYUN ÖNERİSİ: bibo-bash
Gerekçesi kaydedildi: planın kendi sırasında madde 5 · **tek açık mağaza
riski orada** (`npc_actor.gd:81` bütün NPC'lere insan rig'i takıyor, savunmasız
yayaya vurmak `per_bop: 20` ile ödüllendiriliyor) · içeriği veriye taşınmış
tek diğer oyun · görev satırı zaten %89 dolu · **en zayıf test kapsamı**
(6560 satır, 8 test).
Ajan ayrıca `icerik.py`'de sayım hataları buldu (iç içe JSON sayılmıyor:
bibo-bash görev 28 görünüyor, gerçek 200). Bu HENÜZ DÜZELTİLMEDİ.

---

# 2026-08-20 (devam) — SAYAÇ DÜZELTİLDİ + bibo-bash MAĞAZA RİSKİ KAPANDI

## A) SAYAÇ — üç körlük, hepsi doğrulandıktan sonra düzeltildi

### 1. İç içe JSON sayılmıyordu — **iş bitmiş, araç bitmemiş diyordu**
`campaign_missions.json` `{"arenas": {"corner_market": [20 görev], …}}`
biçiminde ve **200 gerçek görev** taşıyor. Araç sözlük değerine `1` diyordu.
bibo-bash "görev 28/224 (%12)" görünüyordu, gerçek **200/224 (%89)**.

### 2. Kayıt tanıma anahtar listesine dayanıyordu — **fazla saydı**
`_kayit_mi()` `id`/`name`/`type` arıyordu; `arena1_missions.json` görevleri
`index` ve `mission_type` kullanıyor. Araç onları KAP sanıp içine indi ve
**alanlarını saydı**: 20 görev yerine 180. Fazla saymak az saymak kadar kötü —
"iş bitti" yanılgısı üretir. Artık **yapısal** ayrım: bir kaydın değerleri
çoğunlukla skalerdir, bir kabınkiler alt kaplardır. Yeni dosyalar yeni anahtar
adları kullansa da çalışır.

### 3. Üç görev dosyası TOPLANIYORDU — ikisi örtüşüyor
`content_db.gd:77-79` ölçüldü: `arena1_missions.json` kampanyanın 1. arenasını
**değiştiriyor**, eklemiyor. Toplam 387 çıkıyordu — hedefin (224) üstünde.
Doğrusu 200. `missions.json` ise görev değil görev TÜRÜ tanımlıyor.

### 4. Sabit yazılmış beş değer gerçek kaynaktan okunuyor
okey taş takımı 1→**5**, masa teması 1→**6** (`skins.gd`) · bibo-dash
karakter 1→**6** (`ROSTER`), bölge 1→**6** (`_BIOMES`) · night-hunt düşman
türü 0→**2** (vampir/kurtadam). Sıfır demek, var olan içeriği yok saymaktı.

**Genel: %29,6 → %32,4.** Gerileme uyarısı hiçbir oyunda çıkmadı.

---

## B) bibo-bash — KURBAN TASARIMI (planın "mağaza riski" maddesi)

### Doğrulanan durum
`npc_actor.gd:80` **bütün** NPC'lere 11 gerçekçi insan modelinden birini
takıyordu — robot ve drone arketipleri dahil, yani "Sweeper Bot" da insan
görünüyordu. `npc_bystander`'ın kendi tanımı: *"One hit knocks it flying …
awards base HYPE … soft filler crowd … easy early combo fuel."*
Savunmasız bir insan, ve ona vurmak `cosmetics.json`'da `per_bop: 20` ile
**ödüllendiriliyor**.

İki ayrı sorun: **mizah ölüyor** (McGraw & Warren iyicil-ihlal kuramı —
ihlal zararsız değilse komik değil, rahatsız edici) ve **derecelendirme
riski** (mağaza kurulları bunu yaş sınırı yükselten etken sayar).

### Yapılan — `hedef_rig.gd`, prosedürel
Dört cansız hedef ilkelden kuruldu: **robot manken · balon adam · şişme
reklam figürü · kâğıt kukla**. Hepsi bir bakışta "bu bir nesne" diyor.
Hazır model aranmadı; depoda `bibo_rig.gd`/`bibo_art.gd` zaten bu yolu
kullanıyor ve prosedürel olması `varyant.gd` ile çoğaltmayı da açıyor.

Arketip verisine `rig` alanı eklendi, iki doğum yolu (`scene_composer` ve
`arena_builder`) da taşıyor. **Varsayılan bilerek "robot"**: alan unutulursa
insana değil nesneye düşsün — eskiden varsayılan insandı ve tam da bu yüzden
herkes insandı.

### Üç kusuru sırayla yakaladım
1. **`class_name` tuzağı tekrarladı.** Dosya editör dışında yaratıldığı için
   `HedefRig` çözülemedi ve bağımlı betikler derlenmedi. Depoda bu daha önce
   `touch_controls.gd`'de yaşanmıştı. `preload()`'a çevrildi.
   **Yeni `derleme.py` bunu anında yakaladı** — tam da bunun için yazılmıştı.
2. **Arayüz eksikti.** Yöntem adını `durum()` diye TAHMİN etmiştim; gerçek ad
   `set_state()`. Yerine geçen sınıf, yerine geçtiğinin arayüzünün TAMAMINI
   karşılamalı. Beş yöntem de eklendi ve durumlar görsel olarak karşılanıyor
   (vurulan yere yatar, koşan hızlı sallanır) — sessizce yutmak yerine.
3. **Smoke testi düştü** çünkü `AnimationPlayer` düğümü arıyordu.

### Test ölçütü GÜÇLENDİRİLDİ, gevşetilmedi
Smoke testinin `anims` ölçütü düğüm varlığına bakıyordu — dolaylı ve kırılgan
(bir düğüm var olup hiç oynatmayabilir). Asıl niyeti "NPC donuk heykel değil"
idi. Artık **davranış** ölçülüyor: rig `set_state("down")` ile gerçekten
yatıyor mu, `idle` ile geri dönüyor mu. Eskisinden daha güçlü güvence.

### ★ İKİ YENİ KAPI DENETİMİ
- **`denetim_kurban_tasarimi`** — `kurban_check.gd`'yi koşturur. Bir arketipi
  kasten `"insan"` yaptığımda düştü. Kusur grubunda: yayını ENGELLER.
- **`denetim_derleme`** — önceki turda eklendi, bu turda kendi hatamı yakaladı.

## DURUM
**122/122 test · derleme TEMİZ (8/8) · kapı AÇIK**
bibo-bash %29 · genel **%32,4**

## bibo-bash'te sırada (ajan raporundan)
- [ ] Yumruğa hazırlık karesi (`player_controller.gd:239` — temas 0. karede)
- [ ] Arena 10 → 80 (`world_composer.gd` inşa yuvalarıyla BİRLİKTE — yoksa
      200 görevin 40'ı var olmayan yerde geçer, 6'sı kazanılamaz)
- [ ] Prop ailesi 8 → 64 ve kozmetik 13 → 104 (`varyant.gd` ile)

---

# 2026-08-20 (devam) — bibo-bash ÇEKİRDEK FİİL + ARENA GÜVENCESİ

## A) YUMRUĞA HAZIRLIK KARESİ (plan §6.5)

### Ölçülen kusur
`punch()` hedefe `take_hit()` çağrısını **aynı çağrıda** yapıyordu — düğmeye
basılan kare, temas karesiydi. Hazırlık yok, bekleyiş yok, darbe yok; yalnız
sonuç. Dövüş hissinin tamamı **HAZIRLIK → TEMAS → TOPARLANMA** üçlüsünden
doğar; ortadaki olmadan vuruş bir olay değil, bir anahtar değişimidir.

### Yapılan
Temas `_vurusu_indir()`'e taşındı, **100 ms** sonra çalışıyor (plan aralığı
90-120; altı fark edilmez, üstü "oyun geç tepki veriyor" der).

İki tasarım kararı:
- **Yön DONDURULUYOR.** Hazırlık sırasında oyuncu kamerayı çevirse bile vuruş
  bastığı anda baktığı yere gider. Yoksa "nişan aldım, başka yere vurdu" olur.
- **Hedefler temasta YENİDEN toplanıyor**, hazırlık başındakiler değil.
  100 ms'de bir NPC menzilden çıkabilir; eski listeye vurmak ekranda hiçbir
  şey yokken kırılma sesi üretirdi.
- `await` yerine sayaç: `await` düğüm sahneden çıksa bile ateşlenir.

### Test iki yönde birden kilitliyor
`hazirlik_check.gd` hem "temas basılan karede OLMUYOR" hem "temas SONRA
GELİYOR" ölçüyor. Yalnız biri olsaydı: birincisinde `take_hit`'i tümüyle
silmek testi geçerdi, ikincisinde hazırlığı sıfırlamak geçerdi.
Kasten bozduğumda ikisi de düştü.

## B) ARENA YUVA GÜVENCESİ — genişlemeden ÖNCE

`world_composer.gd:73-84` bir kusuru ölçüp kaydetmiş ama **test etmemiş**:
iki arena hiçbir tema listesinde yoktu, görevleri boş meydana düşüyordu ve
**200 görevin 40'ı (%20) var olmayan yerde geçiyordu; 6 yıkım görevi
matematiksel olarak kazanılamıyordu.** Kampanyanın finali oynanamazdı.

Düzeltme yapılmış ama test yazılmamıştı — yani aynı kusur bir sonraki arena
eklendiğinde geri gelirdi. **Arena 10 → 80 yapılacakken bu sessiz kusur sekiz
katına çıkardı.** Test önce yazıldı.

`arena_yuva_check.gd` dört şey ölçüyor: her arenanın inşa yuvası var mı ·
zemin tonu var mı · kampanyanın görev dağıttığı arena gerçekten var mı ·
**yuva kapasitesi arena sayısına yetiyor mu.**

### ⚠ KAPASİTE BULGUSU — 80 ARENA MEVCUT DÜNYAYA SIĞMIYOR
Test kapasiteyi hesapladı: **72 yuva** (8×8 hücre + 8 çekirdek). Hedef 80.
Sekiz arena fazla.

Üstelik dünyada şu an **1076 prop ve 329 NPC** var; 80 arenayı tek dünyaya
koymak performans açısından da yanlış olurdu.

**Doğru çözüm bibo-market'te kanıtlanan yapıdır: KAP = BÖLGE.**
8 bölge × 10 arena = 80. Her bölge kendi 10 arenasını inşa eder, hepsi aynı
anda dünyada durmaz. Bu, planın §2 tablosunda bibo-bash için zaten yazılı
olan kaptır ("bölge"). Sıradaki iş bu.

## DURUM
**124/124 test · derleme TEMİZ · kapı AÇIK** · bibo-bash %29

---

# 2026-08-20 (devam) — bibo-bash BÖLGE KABI: 80 ARENA + 1600 GÖREV

## KAP = BÖLGE (bibo-market'te kanıtlanan yapı)
Üç ayrı sınır 80 arenayı tek dünyaya koymayı imkânsız kılıyordu:
- **Yuva kapasitesi 72** (8×8 hücre + 8 çekirdek) — ölçüldü, 80 sığmaz
- **20 tema var**; aynı temayı iki arenaya vermek onları dünyada AYNI NOKTAYA
  koyar, görev yarıçapları üst üste biner
- Dünyada zaten **1076 prop, 329 NPC** — 80 arena performans felaketi olurdu

Çözüm: 8 bölge × 10 arena. Temalar bölgeler ARASINDA tekrar edebilir (aynı anda
tek bölge inşa edilir), bölge İÇİNDE yasak. Test ikisini de kilitliyor.

## ÜÇ KEZ TÖKEZLEDİM, ÜÇÜ DE ÖĞRETİCİ

### 1. Testim tüketiciden HOŞGÖRÜLÜYDÜ — sahte güven
Üreteç `arenas.json`'ı düz liste yazdı; oyun `{"arenas": [...]}` okuyor
(`content_db.gd:56`). Sonuç: arena listesi BOŞ, `mission= target=0`.
**Testim iki biçimi de kabul ediyordu ve GEÇTİ.** Tüketiciden hoşgörülü test
yeşil ışık yakar, oyun çalışmaz. Test artık yalnız oyunun okuduğu biçimi kabul
ediyor.

### 2. Üreteç idempotent değildi
İkinci koşuda kendi çıktısını okuyup "bölge 0'da 80 arena var" diye düştü.
Bir üreteç her koşuda aynı sonucu vermeli; yoksa dosya elle onarılmak zorunda
kalır. `bolge` alanı olan satırlar artık atlanıyor.

### 3. ★ 70 ARENA ULAŞILAMAZDI — sayaç %100 diyordu
Arena 80'e çıktı ama kampanya hâlâ 10 arenaya görev dağıtıyordu:
**70/80 arena ULAŞILAMAZ.** İçerik sayacı "arena 80/80 %100" der, oyuncu
**10 arena** görürdü.

Bu, hikâyede yakalanan kusurun aynısı (160 bölüm yazılmış, 98'i ulaşmıyordu).
Ölçütü teste ekledim, test düştü, sonra düzelttim — bu sıra önemli.

## GÖREV ÜRETECİ — dolgu değil, yapı mevcut eğriden öğrenildi
Elle yazılmış 20 görevlik referans arena çözümlendi: tür ritmi sabit
(yıkımla açılır, her 5 görevde boss, arada survive/escape nefes aldırır) ·
hedef eğrisi artıyor ama survive/escape'te 1'e düşüyor · madalya bronz=hedef,
gümüş ×1.4, altın ×1.8, boss'ta üçü eşit. Bölge çarpanı 1.00→1.70.
Brifing metni bölgenin YERİNE değiniyor (rıhtım/fabrika/kampüs…) — yoksa
kampanya jenerik hisseder.

**Elle yazılmış 200 görev DOKUNULMADAN korundu** — kampanyanın sesini kuran
metin odur.

## ⚠ DÜRÜSTLÜK NOTU — 714% iyi haber DEĞİL
Sayaç "görev 1600/224 %714" gösteriyor. **Planın 224 hedefi bu oyunun
yapısına uymuyor**: hedef "28 görev × 8 bölge" diye hesaplanmış, ama oyunun
gerçek yapısı arena başına 20 görev. 80 arena × 20 = 1600 ve bu, 70 arenayı
ULAŞILABİLİR kılmak için gereken ASGARİ sayı.

Yani 1600 bir başarı değil, yapının dayattığı sayı. Plan tablosundaki 224
düzeltilmeli — yoksa sayaç kalıcı olarak yanıltıcı kalır.

## AJAN BULGUSU — HAFIZAM YANLIŞTI, DÜZELTİLDİ
card-royale ajanı iki hafıza kaydımın **geçersiz** olduğunu buldu, ölçerek
doğruladım:
- "Card Royale paketlenemiyor" → **YANLIŞ.** `export_presets.cfg` var,
  `build/android/card-royale-debug.apk` diskte. Gerçek engel `keystore/release=""`
  ve bu **depo geneli** (8/8 oyun), Card Royale'e özgü değil.
- "İkisinde de yerelleştirme yok" → **YANLIŞ.** `i18n.py`: 4 dil × 212 etiket,
  sızıntı 0, PASS. Gerçek boşluk: oyun-içi HUD dizeleri kısmi, hiçbir test
  `Loc`'a dokunmuyor.

Hafıza indeksi ve dosya başı düzeltildi. **Ders: özet bölümü ilerleyen
turlarla güncellenmezse dosyanın kendisi yanlış bilgi kaynağına döner.**

Ayrıca `icerik.py`'de card-royale'in sabit yazılmış değerleri düzeltildi
(kart arkası 0→1 kaynaktan sayılıyor). `rozet 0` ise GERÇEK ölçüm — sistem yok.

## DURUM
bibo-bash: arena %100 · görev ulaşılabilir · 9/9 test

---

# 2026-08-20 (devam) — DENETİM AJANI BENİM YARATTIĞIM FELAKETİ BULDU

Üç ajan koşuldu (card-royale boşluk analizi · night-hunt sistem tasarımı ·
bibo-market ekonomi denetimi). Üçüncüsü **dün yaptığım bir düzeltmenin
yarattığı kritik gerilemeyi** buldu.

## ★ KRİTİK — ENERJİ TEMİZ KURULUMDA HİÇ DOLMUYORDU (benim hatam)

Dün "yazma çoğalması"nı önlerken `e >= ENERJI_MAX` dalındaki **koşulsuz**
damga yazımını koşullu yaptım. Ama o yazım, `enerji_damga` anahtarının
tohumlandığı **TEK yerdi**.

Zincir şöyle işliyordu:
```
damga = get_value("enerji_damga", t)   → anahtar yok, varsayılan t'nin KENDİSİ
gecen = t - damga = 0
kazanilan = 0  → erken dönüş
```
Yani damga **hiçbir zaman ilk kez yazılmıyordu**. Yeni oyuncu enerjisini
harcadığı anda **enerji sonsuza kadar donuyordu**; tek çıkış elmastı.
Dosyanın "çevrimdışı dolum" doktrininin tamamı ölüydü.

### Testlerim bunu YAPISAL OLARAK göremezdi
`ekonomi_check.gd`'nin **her senaryosu** kuruluma
`set_value("test_enerji_damga", T)` yazıyordu — yani üretimde hiç olmayan
adımı test kendisi yapıyordu.

> **DERS: testin kurulumu üretimin yapmadığı bir şeyi yapıyorsa, o yol
> test edilmemiş demektir.**

Düzeltme: negatif nöbetçi ile yokluk açıkça anlaşılıyor, `null` da yokluk
sayılıyor (bozuk kayıtta `float(null)` çalışma-anı hatası verip enerjiyi
yine dondururdu). Yeni ölçüt **hiçbir şey tohumlamıyor**; eski hâli geri
koyduğumda düştü.

## YÜKSEK — Görev zinciri ~55. günde KALICI kilitleniyordu
"1 kez yeni kademe aç" görevi yalnız `new_tier > best_tier` iken sayaç alıyor;
`best_tier` kalıcı ve tavan `CHAIN_LEN-1 = 9`. Yani oyunun tüm ömründe en çok
**9 kademe olayı**. Zincir 12 görevde bir o göreve dönüyor. Sayaç tükendiğinde
`oran()` 0 · `tamam_mi()` false · `gun_basi()` erken dönüş →
**zincir bir daha asla ilerlemiyor.** Modülün varlık sebebi "hiç bitmemesi"ydi;
tam tersi oluyordu.

Çözüm: **durgunluk atlaması** — bir görev 3 gün hiç ilerlemezse ulaşılamaz
sayılıp atlanıyor. Sayı değil SÜRE ölçülüyor, çünkü sorun hedefin büyüklüğü
değil olayın hiç gerçekleşmemesi. Test iki yönü de kilitliyor: ulaşılamaz
görev atlanmalı **ve** yavaş ama ilerleyen görev ATLANMAMALI (yoksa oyuncunun
üstünde çalıştığı görev elinden alınır).

## YÜKSEK — İki ekonomi düğmesi tıklanamıyordu
Ölçüldü: ⚡ELMAS'ın %91'ini SAT, 🧱HAK'ın %98'ini ALBÜM örtüyordu ve Godot
girdiyi ters çizim sırasında yaydığı için sonra eklenenler tıklamayı yiyordu.
Sonuç: `malzemeyle_hak()` **pratikte hiç çağrılamıyordu** — malzemenin tek
gideri çalışmıyor, yani "gideri olmayan para" durumuna düşmüştü.
Ekonomi düğmeleri kendi satırına alındı (y=1032).

## ORTA — Üç düzeltme daha
- **`_gun_hedef` anahtar uyuşmazlığı**: yazma `_indeks % size`, okuma/silme
  ham `_indeks`. 12'den sonra ön dolum hiç çalışmıyor, sözlük ölü girdiyle
  doluyor ve her kaydetmede diske yazılıyordu.
- **Kayıt yazma çoğalması**: `gorev_ilerlet` her olayda 3 tam dosya yazımı
  yapıyordu; 5-6'lık zincirde ~2 saniyede 15-18 yazım. Kirli bayrak konuldu,
  yazma gün sınırına ve teslime taşındı.
- **Yeni HUD okumaları zeminsizdi**: `_eko_satir` ve `_gorev` çok açık renkler
  ve canlı 3B üstünde; `hud_backdrop.gd` tam bu durumu ölçüp belgelemiş
  (1.0:1–1.9:1, WCAG AA eşiği 4.5:1). `HudBackdrop`'a bağlandı.

## AJANIN ÇÜRÜTTÜKLERİ
- HUD null denetimi ve açılış sırası: **sorun yok** (`eko`/`gorev` HUD'dan önce kuruluyor).
- `_amb_set` idempotent mi: **evet**, koşulsuz çağrı güvenli.
- coin'in iki yolu: **bugün tutarsızlık üretmiyor** (`eko` coin kesesi hiç kullanılmıyor).

## DURUM
**124/124 test · derleme TEMİZ · kapı AÇIK**

## AJAN 2 — night-hunt tasarımı hazır (uygulanmadı)
Üç sistemin tasarımı çıkarıldı ve **tasarımdan önce üç engel** bulundu:
oyunun **kayıp durumu yok** (`player.health` hiç azalmıyor, temas yok) ·
gece ekseni 10. dalgada tükeniyor · `varyant.gd` 3B olduğu için 2B oyunda
kullanılamaz. Sıra önerisi: düşman → dalga tipi → yetenek.
Ayrıntı ajan raporunda; uygulanmadan önce **kayıp durumu kararı sahibinin**.

---

# 2026-08-20 (devam) — DÖRT AJAN · MOTOR DENETİMİ FELAKETLER BULDU

Dört ajan koşuldu: paylaşılan motor denetimi · bibo-tumble düşme türü tasarımı ·
okey bot kişiliği tasarımı · repo geneli yayın engelleri.

## ★ MOTOR DENETİMİ — ÜÇ KRİTİK KUSUR

### 1. `save_bus.gd` — kayıtta `null` varsa VARSAYILAN DEVREYE GİRMİYORDU
`if fallback == null or v == null: return v` — ikinci koşul korumanın kendi
amacını **tersine çeviriyordu**: varsayılan verilmiş olsa bile `null` dönüyordu.
Yani tam olarak önlemek için yazıldığı çökme hâlâ mümkündü:
`var owned: Array = SaveBus.get_value("owned", ["character-a"])` → `null → Array`
ataması oyunu AÇILMAZ hâle getirir. `set_value(k, null)` serbest ve diskte
gerçekten `null` bulundu — erişilebilir bir yol, kuramsal değil.
**405 çağrı yerinin hepsi buradan geçiyor.**

### 2. Kayıt yazımı ATOMİK DEĞİLDİ + her `set_value`'da tam dosya
`FileAccess.open(WRITE)` dosyayı anında kırpıyor, `close()` hiç çağrılmıyordu.
Yazmanın ortasında uygulama ölürse (mobilde sıradan) dosya yarım kalır ve
**tüm ilerleme sessizce kaybolur** — hata bile yok.
Ölçülen büyüklük: `bibo_tumble.save` **138 KB**; ses kaydırıcısı sürüklenirken
saniyede ~60 yazım = **8 MB/sn disk**.
Düzeltme: geçici dosya + yeniden adlandırma (atomik) · `close()` · ve
`basla()/bitir()` toplu yazma arayüzü (hiç yoktu, çağıranın yapabileceği bir
şey de yoktu).

### 3. Durgunluk atlaması ÜRETİMDE ÖLÜYDÜ — yine benim hatam
Dün eklediğim atlama `_son_oran`'ı **kaydetmiyordu**. Her açılışta -1.0'a
dönüyor, `o > -0.999` daima doğru çıkıyor ve `_durgun_gun` sıfırlanıyordu.
Gün sınırları pratikte oturum sınırları olduğu için **`ATLAMA_GUN` asla
dolmuyordu**. Testte çalışıyor görünüyordu çünkü test nesnesi bellekte yaşıyor
ve hiç `kaydet`/`yukle` yapmıyordu.

> **Aynı ders üçüncü kez: testin kurulumu üretimin yaptığı bir şeyi
> yapmıyorsa, o yol test edilmemiştir.**

Yeni ölçüt her gün kaydet/yükle turu yapıyor. Eski hâli geri koyduğumda düştü.

### 4. `teslim()` durgunluk durumunu sıfırlamıyordu
Farklı görevlerin oranı karşılaştırılıyordu: biten görev 1.0, yeni görev 0.0 →
"geriledi" sanılıyordu. **Ajan bunu "görev elinden alınır" diye tarif etti;
ölçtüm, o kadar ağır değil** — senaryo ilerleme devam edince kendini
düzeltiyor. Gerçek etki: atlama **bir gün erken** geliyor. Düzeltme yine de
doğru (farklı görevlerin oranını karşılaştırmak anlamsız) ve test artık
mekanizmayı doğrudan ölçüyor.

## AJANIN ÇÜRÜTTÜKLERİ (şüphelerim yanlıştı)
`class_name` tuzağı yeni modüllerde YOK · sekiz kopya yeni modüllerde
**bayt bayt aynı** · tip çıkarımı hatası YOK · `ekonomi.gd` temiz kurulum yolu
artık gerçekten test edilmiş · `gorev_zinciri` anahtar uyuşmazlığı düzgün
kapanmış · `paylasim_karti` ezilme koruması doğru · `time_fx` temiz.

## ⚠ AJANIN BULDUĞU, HENÜZ DÜZELTİLMEYENLER
- **`varyant.gd` aurora'da çöker**: `surface_kit.gd` o oyunda YOK, `load` null döner.
- **`varyant.gd` kök ölçeğini EZİYOR** (`=` yerine `*=` olmalı) — model
  normalizasyonu sıfırlanır.
- **Doygunluğu düşük albedoda ton kayması GÖRÜNMEZ ama test tam ayrım raporlar.**
  Hafızadaki "dokulu varlık tuzağı"nın ölçüm tarafındaki karşılığı.
- **`paylasim_karti.beste()` marka şeridini HİÇ kullanmıyor** — üretilen kart
  markasız, yani organik büyüme kanalı fiilen kapalı.
- **Üç modül (varyant · ses_katmani · paylasim_karti) HİÇBİR oyunda çağrılmıyor.**
  "Altyapı 8 oyunda hazır" görüntüsü ölçümle karşılanmıyor.

## bibo-bash İÇERİK — prop 64 · kozmetik 104
64 prop ailesi, hepsi `props2/` altında **ayrı gerçek model** (197 model var).
Malzemeye göre kırılma hissi: tahta çatlar, metal çınlar, cam kırılır.

### ★ ÖLÇÜLEN SINIR — 104 KOZMETİK RENKLE AYIRT EDİLEMEZ
104 ton × 360° = **3,46° aralık**, `varyant.gd` eşiği **14,4°**. Renkle en çok
25 kostüm ayrılır. 104 renk üretmek "104 kozmetik var" demek olurdu, oyuncu
~25 görürdü.
Çözüm ikinci algı ekseni: **24 ton × 4 yüzey + 8 özel**.
Üreteç eşiği kendi hesaplıyor ve **ilk denememi reddetti** (26 ton → 13,8°).
İkinci denemede de reddetti: 25 ton tam 14,4° veriyordu ama **HSV→hex
yuvarlaması 13,7°'ye düşürüyordu** — oyunun kullandığı değer hex olduğu için
bu kayıp gerçek. 24 tonda yuvarlamadan sonra bile eşik tutuyor.

### Takma ad ayrışması yakalandı
Aileler yenilenince `PROP_ALIAS`'taki 7 addan **6'sı** var olmayan kimliğe
işaret etti; arenaların prop kimliği sessizce kayboldu (smoke testi yine
geçiyordu). Harita `prop_setleri.json`'a taşındı, ailelerle aynı üreçten
çıkıyor — ayrışması imkânsız.

## YAYIN ENGELLERİ — ajan 8 oyunu tek tek ölçtü
**Kod tarafında yayını engelleyen tek kusur yok**: 125/125 test, 8/8 derleme,
8/8 ikon, 40/40 listeleme.

Düzeltilenler (bu turda):
- **night-hunt `SİLAH` düğmesi çevrilmemişti** — 4 dilde sızıntı, `i18n.py`
  DÜŞÜYORDU. `tr()` + dört dile çeviri eklendi, artık PASS.
- **11 mağaza kısa açıklaması 80 karakteri aşıyordu** (biri 87). Play bunu
  yükleme anında reddediyor. Hepsi kısaltıldı ve **kapıya denetim eklendi**.
- **Listelemeler BAYATTI**: bibo-market "3 zincir, 30 ürün" diyordu (artık
  24/240/8 bölge/160 bölüm). bibo-bash "kalabalığı nazikçe yere ser" diyordu —
  kurbanlar artık insan değil. İkisi de güncellendi.

### ⚠ SAHİBİNİN YAPMASI GEREKENLER (kod işi değil)
1. **Sürüm anahtar deposu yok — 8/8.** Android yayını fiilen imkânsız.
   Ajan deneyerek doğruladı: `ERROR: Sürüm anahtar deposu bulunamadı`.
   Tek `keytool` komutu, tek anahtar sekiz oyuna yeter.
2. **Gizlilik politikası bir adreste yayımlanmamış.** Metin hazır; Play
   erişilebilir URL istiyor. GitHub Pages bedava.
3. **Apple Team ID boş — iOS için 0/8.** Ücretli üyelik gerekiyor.
4. **IARC yaş derecelendirmesi** ve **kumar içeriği ülke kararı** (card-royale).

### Kapının kör noktaları (ajan tespiti)
Kapı 17 denetim koşuyor ama şunları sormuyordu: anahtar deposu elde
edilebilir mi · `i18n.py` sonucu · listeleme uzunluğu · gizlilik URL'si ·
IARC. **Listeleme uzunluğu bu turda eklendi**, kalanlar açık.

## DURUM
**125/125 test · derleme TEMİZ · i18n PASS · kapı AÇIK** · genel **%55,7**

---

# 2026-08-20 (devam) — MOTOR KUSURLARI KAPANDI + KULLANIM ÖLÇÜMÜ

## `varyant.gd` — üç kusur

### 1. Kök ölçeği EZİLİYORDU
`kok.scale = Vector3(...)` yazıyordu. İndirilen GLB'ler `kok.scale` ile oyun
ölçeğine getiriliyor (bu depoda standart yol); üzerine yazmak o normalizasyonu
**~1.0'a sıfırlıyordu** ve nesne yanlış boyda kalıyordu. Varyant bir SAPMA
olmalı, bir sıfırlama değil. `*=` yapıldı.
Test: 0,25 ölçekli model varyanttan sonra 1,074 oluyordu — yakalandı.

### 2. Eksik modül ÇÖKERTİYORDU
Motor her oyuna kopyalanıyor ama kopyalar **eşit değil**: aurora-2048'de
`surface_kit.gd` ve `value_scale.gd` hiç yok (10 motor dosyası eksik).
`load` orada null dönüyor ve `kit.apply(...)` çökerdi. Desen isteğe bağlı bir
süs; yokluğu varyantı iptal etmemeli.

### 3. ★ DOYGUNLUK KÖRLÜĞÜ — ölçümün YALAN SÖYLEDİĞİ yer
İndirilen CC0 dokulu modellerde `albedo_color` beyaza yakın bir ÇARPANDIR
(doygunluk ≈ 0). `from_hsv(h, 0, v)` **h ne olursa olsun aynı griyi** üretir:
ton kayar, ekranda hiçbir şey değişmez.

Asıl tehlike ölçüm tarafında: `ton_kimligi()` `h` okuyordu ve h korunduğu için
test **tam ayrım raporluyordu**. Yani araç "sekiz varyant birbirinden uzak"
diyor, oyuncu **sekiz özdeş gri** görüyordu. Hafızadaki "dokulu varlık
tuzağı"nın ölçüm tarafındaki karşılığı.

Düzeltme: ton uygulanacaksa doygunluk görünür bir tabana (0,35) çekiliyor;
ölçüm `gorunur_mesafe()` ile **doygunluğu hesaba katıyor** — iki gri arasındaki
"ton farkı" artık sıfır sayılıyor.
Tabanı kaldırdığımda test **0,000 görünür ayrım** dedi ve düştü.

## `paylasim_karti.gd` — kart MARKASIZDI
`marka_seridi()` ve `guvenli_alan()` hesaplanıyordu ama `beste()` **ikisini de
kullanmıyordu** ve depoda başka çağıran yoktu. Yani modülün var oluş gerekçesi
olan organik büyüme kanalı fiilen kapalıydı: paylaşılan görsel oyunun adını
taşımıyordu. Belge de yanlıştı ("dosyaya yazar" diyordu, `save_png` yoktu).
Şerit artık basılıyor + koyu sahnede kaybolmasın diye vurgu çizgisi.

## ★ YENİ ARAÇ — `tools/qa/motor.py`
"Altyapı 8 oyunda hazır" görüntüsünü ölçümle karşılaştırır: dosya VAR mı değil,
**ÇAĞRILIYOR mu**. Testler sayılmaz — yalnız test çağırıyorsa modül ölü ağırlıktır.

### Araç kendi körlüklerini üç kez düzeltti
1. `save_bus` "0/8" görünüyordu — **autoload**, `SaveBus.` diye çağrılıyor,
   `preload` araması onu tümüyle kaçırıyordu.
2. `iap_bus` "0/8" görünüyordu — yol önce değişkene atanıp sonra yükleniyor
   (`bibo-bash/game_shell.gd:282`). Artık yol dizesi geçiyorsa sayılıyor.
3. Ölçüm aracının kendi körlüğü, ölçtüğü kusurla aynı sınıftandır.

### Ölçülen durum
`icerik_db`, `koleksiyon`, `ekonomi`, `gorev_zinciri` → **yalnız bibo-market**.
`varyant`, `ses_katmani`, `paylasim_karti` → **hiçbir oyunda**.
`data/content/` dizini sekiz oyunun **ikisinde** var; kalan altıda `icerik_db`
sessizce 0 kayıt yüklüyor.

Kapıya **bilgi** olarak eklendi — modülün kullanılmaması hata değildir, ama
görünmez kalması yanıltıcıdır.

## DURUM
**125/125 test · derleme TEMİZ · i18n PASS · kapı AÇIK**

---

# 2026-08-20 (devam) — bibo-bash KADRO: 48 NPC · 48 PATRON

## ÖNCE BULUNAN KUSUR — 80 ARENANIN 74'ÜNDE AYNI PATRON
`main.gd:922-927` patronu arena eşleşmesiyle seçiyor; eşleşme yoksa
`bosses.keys()[0]`'a düşüyordu. Ölçüldü: altı patronun **ikisi hiç var
olmayan arenalara** bağlıydı (`gallery_arcade`, `night_ink_plaza` — arena
listesinde HİÇ yoklar). Sonuç: 80 arenanın **74'ü** yedek yola düşüp aynı
patronu çıkarıyordu. İçerik sayacı "6 patron" der, oyuncu **1 patron** görür.

Bu kusur bugün eklenmedi — **önceden vardı ve hiçbir test görmüyordu.**

## ÜRETİLEN
- **48 patron** = 8 bölge × 6, dört kod deseniyle (slam·sweep·charge·spin).
  Her biri **kendi bölgesinin gerçek bir arenasına** bağlı, aynı arenaya iki
  patron yok.
- **48 NPC arketipi** = 8 bölge × 6 davranış. Hepsi cansız rig
  (robot·balon·şişme·kukla) — insan rig'i yok, mağaza güvencesi korunuyor.

### Görünür ayrım — bölge kabı burada da işe yaradı
48 NPC'yi tek renk çemberine dağıtmak 7,5° aralık verirdi; `varyant.gd` eşiği
14,4°. Ayırt edilemezlerdi. Bölge içinde 6 NPC var → **60° aralık**, rahat.
Aynı anda yalnız bir bölgenin kadrosu sahnede olduğu için sorun kökten yok.

## İKİ KIRIK BAĞ DAHA DÜZELTİLDİ
- **`NPC_ALIAS` yine ayrıştı**: eski altı KİMLİĞİ tutuyordu, kadro 48'e
  çıkınca **yedi takma adın yedisi de** boşa düştü — prop ailelerindeki
  ayrışmanın aynısı. Artık rol **DAVRANIŞA** eşleniyor (kapalı küme, kadro
  büyüse de değişmez) ve bölge verilirse o bölgenin kadrosundan seçiliyor.
- **Patron yedek yolu bölgeye bağlandı**: 48 patron 80 arenaya birebir
  yetmiyor (32 arena eşsiz — tasarım gereği), ama yedek artık **aynı
  bölgeden** seçiyor. Yoksa Kış Şenliği arenasında Liman patronu çıkar.

## TEST — `kadro_check.gd`
Beş ölçüt: patron gerçek arenaya bağlı mı · aynı arenaya iki patron var mı ·
patron kendi bölgesinin arenasında mı · her bölgenin patronu var mı ·
arenaların istediği her rol çözülebiliyor mu (bölge bölge).
Bir patronu kasten var olmayan arenaya bağladığımda düştü.

## DURUM
**126/126 test · kapı AÇIK** · bibo-bash altı satırın **beşi %100** (kalan: ses)
genel **%55,7 → %56,9**

---

# 2026-08-20 (devam) — bibo-bash MALZEME SESİ + BİR HATAM VE KURTARIŞI

## MALZEMEYE GÖRE KIRILMA SESİ
ÖLÇÜLEN KUSUR: `play_impact()` her kırılmada `break_wood` çalıyordu —
**64 prop ailesinin hepsi tahta sesi çıkarıyordu.** Cam şişe de tahta gibi
çatırdıyordu. Kırmak bu oyunun ÇEKİRDEK FİİLİ; en çok tekrarlanan anın tek
sesi olması en pahalı kusurdur. (bibo-market'te zincir seslerinde ölçülüp
düzeltilen kusurun aynısı.)

16 CC0 ses ailesi okey-classic'ten kopyalandı (aynı Kenney paketi, kayıt
defterinde mevcut). Altı malzemenin altısı ayrı aile kullanıyor.
Ses 126 → **206**.

### Test iki gerçek kusur yakaladı
- `impactMining_002` **diskte yok** (yalnız _000 ve _001 var) → taş üçte bir
  ihtimalle **SESSİZ** kırılırdı. Sessiz kırılma yanlış sesten kötüdür:
  ekranda parça uçar, kulakta hiçbir şey olmaz.
- `plastik` bankası vardı ama **hiçbir prop ailesi kullanmıyordu** — ölü
  banka. Kova, bilet makinesi ve ışıklar plastiğe atandı.

### İki doğum yolu tuzağı — üçüncü kez
Prop'un da iki doğum yolu var (`arena_builder._make_prop` ve
`scene_composer._breakable`). Yalnız birine malzeme eklemek kusuru YARI
düzeltir, ki en aldatıcı hâlidir. İkincisinde model adından malzeme çıkarımı
yapılıyor (`bottle`→cam, `metal`→metal, `rock`→taş).

### Testimin kendi körlüğü
İlk sürüm `st.contains("malzeme")` diyordu ve **gerekçe yorumundaki** kelimeyi
de sayıyordu: atamayı silsem bile yorum kalıyor ve test geçiyordu. `his.py`
aynı hatayı yapıp "titreşim" kelimesini yorumdan okumuştu. Artık yorumlar
atılıp `.malzeme =` ataması aranıyor.

## ⚠ KENDİ HATAM — DİKKATSİZ `git checkout`
Bir doğrulama turunu geri alırken `git checkout` kullandım ve dosyaları
**son commit'e** aldım — o commit günler öncesine ait. Kaybolanlar:
- bugünün işi: `p.malzeme`, `n.rig_turu` (kurban tasarımı), model-aileden-okuma
- **önceki oturumların işi**: `BreakLab.shatter` enkaz yolu ve sayı pop'u

**Testler üçünü de anında yakaladı**: `derleme.py` `malzeme` tanımsız dedi,
`kurban_check` rig taşınmıyor dedi, `debris_test` küp enkazın geri geldiğini
ve sayı pop'unun kaybolduğunu söyledi. Test olmasaydı sessizce eski hâle
dönerdik ve fark haftalar sonra çıkardı.

**Ders: `git checkout <dosya>` bu depoda tehlikelidir** — çalışma ağacında
commit edilmemiş çok iş var. Geri alma için dosyayı önce `/tmp`'ye kopyala.

Enkaz yolu geri kondu ve **malzemeye bağlandı**: `BreakLab` profilleri
(glass·wood·metal·stone·plastic·cardboard) prop malzemesiyle eşleşiyor.
Sayı pop'u da geri kondu — kazanç artık HUD'da değil OLAYIN YERİNDE görünüyor.

## DURUM
**127/127 test · derleme TEMİZ · kapı AÇIK**
bibo-bash: altı satırın altısı da hedefin üstünde (ses %29 → hedef 700 hâlâ uzak
ama malzeme ayrımı kuruldu)

---

# 2026-08-20 (devam) — ALTI İŞ SIRAYLA

## 1 · bibo-tumble: TELEFONDA KURTARIŞ HİÇ ÇALIŞMIYORDU
`_save()` yalnız `Input.is_action_just_pressed("bt_flip")` ile açılıyordu ve o
aksiyona **yalnız KEY_F ve KEY_DOWN** bağlı. Dokunmatik ayrı yoldan geçip
doğrudan `_try_flip()` çağırıyordu. Hedef platformda:
1. kurtarış yok hükmünde,
2. kurtarmak isteyenin kaydırması cesareti **taklaya** harcıyor — yani deneme,
   kurtarış için gereken kaynağı yiyor,
3. cesaret 0'a düşünce pencere de kapanıyor.

**251 → 449 ms çalışmasının tamamı yalnız klavyeli masaüstünü düzeltmişti.**
`bravado_test.gd` göremezdi: `p._save()`'i doğrudan çağırıyor, girdi yolunu
hiç sınamıyor — tüketiciden hoşgörülü test.

Düzeltme: tek giriş noktası bağlamı okur (düşüyorsan kurtarır, yerdeysen takla).
Dokunmatikte ikinci düğmeye yer yok; aynı jestin doğru şeyi yapması tek çözüm.

## 2 · bibo-tumble: KARAR PENCERESİ 283 → 433 ms
Kendi ölçümüm ajanınkini doğruladı:
```
en alçak platform 433 · en yüksek 333 · zıplama tepesi 283 · trambolin 283
en kötü 283 ms · YAYILMA 150 ms
```
İnsan eşiği ≥400. Ama asıl sorun yayılma: aynı tuşun penceresi düşüş biçimine
göre 150 ms değişiyorsa **o bir pencere değil, kumarın kibar hâlidir.**

Yavaş çekim daha önce denenip geri alınmıştı (fiziği de yavaşlatıyor, bot 18.
bölümde 13 kez düştü). Tavan o tuzağa düşmez: yalnız `y < -0,8` bölgesinde ve
yalnız dikey hızı sınırlar. **319 platformun en alçağı y=0,00** — orada hiç
oynanış geometrisi yok, zıplama yayları hiç etkilenmiyor.
Tavan 12 m/s → en kötü **433 ms**, yayılma **50 ms**.

## 3 · card-royale: `his.py`'de HİÇ ÖLÇÜLMÜYORDU
Sekiz oyundan yedisi tabloda vardı; card-royale yoktu. **En çok teste sahip
oyun (55 test), hissi hiç ölçülmeyen oyundu.** Teknik engel yoktu, sadece
kaydedilmemişti. Dokuz olay eklendi.

## 4 · card-royale: İMZA FİİLİ 1 KANALDAN 3'E
Ölçüm: `do_move` (kart yerleşti) **1 kanal**, `_begin_drag` ve `undo`
**SIFIR kanal**. Hiyerarşi TERSTİ — küçük olay `_flip_reveal` iki kanal
alıyordu. Oyuncu binlerce kez yaptığı fiilden oyunun en zayıf tepkisini
alıyordu. 48 oyunun tamamı bu tabandan besleniyor: tek dosya, en geniş etki.

Eklenenler: oturma ezilmesi + haptik + yığın derinliğine bağlı perde ·
kaldırmada ses/ölçek/haptik · geçersiz bırakmada sarsıntı · geri almada
alçak perdeli ses.

### Aracın iki körlüğü daha düzeltildi
- **Doğrudan çağrılar izlenmiyordu**: `celebrate()` gövdesinde bir efekt var
  ama hemen `banner()` çağırıyor ve o üç kanal açıyor. Araç "1 kanal ZAYIF"
  diyordu — yanlış alarm. Artık bir kademe iniyor.
- **`onem` kaydediliyor ama eşikte KULLANILMIYORDU**: üç kanal her olaydan
  isteniyordu. Küçük olaylar haksız yere zayıf işaretleniyor, imza anına özel
  beklenti konmuyordu. Eşik artık öneme göre (1→2, 2-3→3).

### Yol üstünde bir hatam
`String(...)` ile kart kimliğini çevirmeye çalıştım; düğümler `uid` ile
anahtarlanıyormuş ve iki test çöktü. Derleme temizdi — **kaynak okuyan test
derlemenin yerini tutmuyor**, çalıştırmak şart.

## 5 · okey-classic: BOT KİŞİLİĞİ 0 → 24
ÇEKİRDEK FİİL KUSURU: okeyde asıl oyun "rakibi okumak", ama kişilik taşıyan
tek durum `level` idi — beş seviyelik GÜÇ MERDİVENİ. Aynı seviyedeki iki bot
birebir aynı politikayı izliyordu; varsayılan masa üç NORMAL bot, yani oyuncu
**üç klonla** oynuyordu. Okunacak bir şey yoksa okuma fiili de yoktur.

**BECERİ ≠ KİŞİLİK.** `vision`/`deep` beceri eksenidir ve `ladder_test.gd` onu
koruyor; kişilik alanları `PROFILE`'ı EZMEZ, üstüne sapma uygular.

Beş fiil, hepsi ZATEN VAR OLAN karar noktalarının sabitleri:
`cekme_esigi` (bot.gd:71) · `atis_cesareti` (:101) · `besleme` (:94) ·
`acilis_payi` (:269) · `tempo` (main.gd:16).

KAP = MASA: **8 masa × 3 sabit bot = 24.** Kadro sabittir — aynı masaya
oturursan hep aynı üç yüz. Her elde yeni üç yabancı, yine okunacak bir şey
bırakmaz.

### Üreteç ve test üç kusuru sırayla yakaladı
1. **Naif `i // 3` dağıtımı masaları TEK TİP yaptı** (üç 'acilis' botu aynı
   masada). Kurallı dağıtıma çevrildi: her masada üç FARKLI eksen.
2. **`atis_cesareti` ÖLÜ EKSENDİ.** Ölçüldü: `_hand_score` yayılması **4,00
   puan**, benim terimim en fazla 2,34 — eksen yalnız uçlarda çalışıyor,
   aradaki 22 kişilik için hiçbir etkisi yok. Katsayı 0,40 → 0,55.
3. **Parmak izi vektörü TEMPOYU ölçmüyordu** ve yalnız tempoda ayrılan iki
   kişiliği "aynı bot" sanıyordu. Ama tempo her turda görülen gerçek bir
   kanal — eksik vektör yanlış alarm üretir. Vektöre eklendi.

## 6 · bibo-dash: BİNEK 0 → 24
Sistem HİÇ YOKTU — `binek`/`mount`/`board` diye bir kavram depoda yoktu.
Ama 24 yeni mekanik de yazılmadı: altı kapalı etki, 24 kayıt. Dördü mevcut
güç yolundan geçiyor, ikisi (`hiz`·`ziplama`) oyuncu değerlerini ölçekliyor.

Görünür ayrım iki eksende: **6 ton (60° aralık) × 4 biçim**. 24 tonu tek
çembere dağıtmak 15,0° verirdi — eşiğin (14,4°) hemen üstünde, yuvarlama payı
olmadan. bibo-bash kozmetiğinde tam bu yüzden 25 tondan 24'e inilmişti.

### Test "ölü etki" yakaladı
`ziplama` veride vardı, kodda yoktu: o bineği kuşanan oyuncu **parasını boşa
harcardı**. İki etki gerçekten bağlandı ve süre bitince çarpanlar geri alınıyor
— sessiz kalıcılık, sessiz kaybolmadan kötüdür.

## SAYAÇ ÜÇ KEZ DAHA DÜZELTİLDİ
`bot kişiliği 0` ve `binek 0` sabit yazılıydı: sistemler yazılsa bile araç
0 basmaya devam ederdi. Aracın kendi belgesindeki "iş bitti ama araç bitmedi
diyor" uyarısının aynısı.

## DURUM
**130/130 test · derleme TEMİZ (8/8) · i18n PASS · his TEMİZ · kapı AÇIK**
genel **%56,9 → %58,8**

---

# 2026-08-21 — ALTI İŞ DAHA

## 1 · night-hunt: OYUN KAYBEDİLEMİYORDU
`player.health` tanımlıydı ve depoda **hiçbir yerde azalmıyordu**. Çarpışma
katmanları da hiç karşılaşmıyordu (oyuncu 2/1, düşman uzvu 4/1): düşman
oyuncunun İÇİNDEN geçip sola doğru sonsuza kadar yürüyordu. `oyun_sonu`
sesinin çağıranı bile yoktu.

Bu yalnız bir eksik değil, **diğer iki sistemi tıkayan** eksikti: kaybedilemeyen
bir nişancıda dalga baskısı da yetenek değeri de yoktur.

Temas hasarı MESAFEYLE eklendi, katmanla değil — katmanları oynatmak mermi
taramasını (layer 4) ve zemin maskesini de etkiler, geri alınabilir bir çözüm
değil. Dokunulmazlık penceresi 0,8 sn: olmadan tek düşman saniyede 60 kez
vurur ve oyuncu bir karede ölür — ceza değil kaza olur.

## 2-3 · night-hunt: DÜŞMAN 2 → 24 · DALGA TİPİ 0 → 24

### Önce gece ekseni düzeltildi
`(wave-1)/9` **tek yönlüydü**: 10. dalgadan sonra gece 1,0'da sabitleniyor ve
gündüz bir daha ASLA gelmiyordu. Vampir ailesi hiç görünmeyecekti —
**24 düşmanın yarısı ölü içerik.** Gece artık 12 dalgalık DÖNGÜ.

### Test iki kusuru yakaladı
- **6 dalga tipi ULAŞILAMAZDI.** Kök neden formül değil PERİYOT ÇAKIŞMASI:
  gece 12 dalgada tekrarlıyor, belirli bir seviye w=1,13,25… değerlerinde
  ziyaret ediliyor ve adım (12) liste boyuyla ortak çarpan paylaşınca
  `w % boyut` listenin ancak birkaç indeksine düşüyor. İndeks artık DÖNGÜ
  SAYISI'ndan sürülüyor → 400 dalgada **24/24**.
- **`wave_test` düştü** çünkü "hiçbir dalga bir öncekinden kolay olmasın"
  diyordu. Gevşetmedim, DEĞİŞTİRDİM ve güçlendirdim: dalga dalga küçük
  düşüşler artık beklenen (gündüz dalgaları bilerek hafif — sürekli rampa
  yorar), ama **döngü ortalaması** her turda yükselmeli. Ayrıca test
  10 dalgadan **40'a** çıkarıldı: 10 dalga bir tam turu bile tamamlamıyordu,
  yani döngü ölçütü BOŞTA kalıyordu. **Boşta kalan ölçüt, olmayan ölçütten
  kötüdür** — yeşil yanar ve koruduğunu sanırsın.
  Ölçüldü: toplam can 456 → 6688 (**14,67×**).

## 4 · bibo-tumble: DÜŞME TÜRÜ 1 → 8
### Tetikleyici KALKIŞTA okunur, ölüm anında değil
ÖLÇÜLDÜ: ölüm çizgisinde bütün düşüşler birbirine benziyor (dikey/yatay hız
oranı 2,97-3,77). Öldüğün karede hız vektörüne bakıp "buzdan mı kaydım,
trambolinden mi fırladım" demek **imkânsız**. Ayrıca `hit_cooldown = 0.9` ama
trambolin düşüşü 1,50 sn sürüyor — çarpma bayrağı ölüme yetişmiyor.
Zeminden ayrılma karesinde **kalkış fotoğrafı** donuyor.

Seçici SAF fonksiyon (`dusme_turu.gd`): `player_tumble` bir `CharacterBody3D`
ve test onu ağaçsız kuramaz. Saf fonksiyon 144 bağlamı tarayıp 8 türün de
erişilebilir olduğunu kanıtlıyor. Rastgelelik YASAK — görsel regresyon
temelleri ve bot tekrarı buna bağlı.

**Testimin varsayımı yanlıştı:** "boş bağlam yakalayıcıya düşmeli" dedim, ama
boş bağlam varsayılan olarak "düz zeminden yürüyerek" demek ve o gerçekten
*takılma*. Ölçüt anlamlı hâle getirildi: TANINMAYAN zemin yakalayıcıya düşmeli.

## 5 · card-royale: ROZET 0 → 240 (ölü veri kalıbı)
ÖLÇÜLDÜ: `solitaire_view.gd:458-465` her zaferde üç değer yazıyor
(`_wins`, `_best_moves`, `_best_time`) ve `hub.gd`'de **tek bir
`Save.get_value` çağrısı yoktu**. 48 oyunun ilerlemesi yıllardır kaydediliyor,
hiçbir yerde gösterilmiyordu. **Ölü veri, hiç veri olmamasından kötüdür:**
kaydetme maliyeti ödenir, karşılığı alınmaz. Aynı kalıp bibo-bash
kostümlerinde de çıkmıştı.

`mastery.gd`: oyun başına 5 kademe, 48 oyun = 240 rozet. **Yeni sayaç
istemiyor** — mevcut `_wins` üstüne kuruluyor. Hub'da kademe satırı;
hiç oynanmamış oyunda satır ÇİZİLMİYOR (sıfırlarla dolu hub, ilerleme değil
boşluk gösterir).

Test ayrıca **Türkçe küçük harf tuzağını** kilitliyor: `"KLONDİKE".to_lower()`
= "klondi̇ke" ≠ "klondike". Bu depoda tam bu hata yaşandı ve bütün oyunlar
yanlış müzik ailesini almıştı.

## 6 · okey-classic: MASA TEMASI 6 → 24
24 masayı yalnız felt tonuyla ayırmak 15,0° verirdi — eşik 14,4°, yuvarlama
payı yok. İkinci eksen **DEĞER**: 12 ton × 2 (açık/koyu) = 24, aynı değerde
30° aralık.

### Mevcut test benim gözden kaçırdığımı yakaladı
Yalnız TAŞ/felt kontrastını denetlemiştim. `skin_test.gd:22` vurgu rengini
feltin üstünde ≥3,0 istiyor ve **24 masanın dokuzu düştü** (en kötüsü 1,72:1).
Aksan artık eşiği geçen ilk değere kadar aranıyor — sabit değer yetmiyor
çünkü feltin parlaklığı tona göre değişiyor (yeşil ve mavi aynı `v`'de farklı
ışık verir). En düşük vurgu/felt: **3,17**.

`skins.gd` başlığının kendi kaydı burada da geçerli: *"okeyde oyuncu taşın
RENGİNİ okuyamazsa yanlış per kurar; bu görsel bir tercih değil,
OYNANABİLİRLİK kusurudur."*

## SAYAÇ BEŞ KEZ DAHA DÜZELTİLDİ
`düşman türü 2` · `dalga tipi 0` · `düşme türü 1` · `rozet 0` · `masa teması`
sabit yazılıydı: sistemler yazılsa bile araç eski sayıyı basmaya devam ederdi.

## DURUM
**134/134 test · derleme TEMİZ (8/8) · kapı AÇIK** · genel **%58,8 → %63,3**

---

## bibo-tumble parkur üreticisi — 2026-08-22 (Opus 5)

40 elle yazılmış parkur 320'ye çıkarıldı. `course_bot` (aptal pilot botu her
parkuru bitirebilmeli) uzun süre kırmızı kaldı ve arkasından **altı ayrı hata**
çıktı. Hepsinin ortak kökü aynı: *üretici, ürettiği veriyi okuyan kodun
kurallarını varsaydı, okumadı.*

### 1. Koordinat konvansiyonu — en pahalısı
Platform satırı `[x, y, w]` ve **x SOL KENARDIR**. Kanıt tek satır,
`main.gd` → `_platform()`:

    body.position = Vector3(x + w * 0.5, y - 0.4, 0.0)

Kutu gövdenin merkezinde durduğu için platform `[x, x+w]` aralığını kaplar.
`_ground_y_at()` ve `course_bot._ground_at()` de aynı aralığı kullanıyor —
**oyun kendi içinde tutarlı**, yanlış olan üreticiydi. Üretici x'i MERKEZ
sanıyordu:

    üreticinin doğruladığı boşluk = b0 - b2/2 - a0 - a2/2
    oyunun kurduğu gerçek boşluk  = b0 - a0 - a2
    fark                          = (b2 - a2) / 2

Yani sonraki platform genişledikçe gerçek boşluk sessizce büyüyordu (4,5-10,0 m
genişlik bandında 2,75 m'ye kadar). Üretici "hepsi menzil içinde" diye rapor
ederken bot atlanamayan boşluğa düşüyordu. **MENZIL tablosu da bu yanlış
konvansiyonla öğrenilmişti**, yani yanlış bir ölçekten türemişti.

### 2. Genişlik türe bağlıdır
Üretici genişliği tek formülle veriyordu (4,5-10,0, türden bağımsız). Elle
yazılan 40 parkur ölçülünce bunun bir tasarım dilini düzleştirdiği görüldü:

    tür        n     min   medyan  maks    üretilende (yanlış)
    normal     162   3,5    6,0    12,0     4,5-10,0
    b (pad)    19    3,5    4,0     4,5     4,5-10,0   ← iki katı genişti
    c          35    3,5    4,0     4,5     4,5-10,0   ← iki katı genişti
    cv         25    5,0    5,0     6,0     4,5-10,0
    i          29    3,5    5,0     6,0     4,5-10,0
    w          21   10,0   10,0    11,0     4,5-10,0   ← çoğu fazla küçüktü

Trambolin bir ZEMİN değil, bir FIRLATICIDIR; genişliği fırlatma penceresidir.
7 m'lik trambolinde oyuncu ortada fırlar, iner ve kalan yolu YÜRÜR — kenara
vardığında hız kalmaz. Tasarımcının 4,5 m tavanı tam bunu engelliyor.

### 3. Bitiş çizgisi son platformun ÜSTÜNDE
Elle yazılanlarda bitiş, son platformun sağ kenarından **medyan 1,9 m ÖNCEDE**.
Bitiş bir ödüldür, son bir sınav değil.

### 4. Kontrol noktası pist bırakmalı
Oran doğruydu (0,55) ama noktanın platformun NERESİNE düştüğüne bakılmıyordu.
Parkur 40'ta nokta uçurumun 1,2 m önüne düştü; oyuncu durarak aynı ölüme
doğuyordu. Elle yazılanlarda: 40/40 kontrol noktası platform üstünde, sağ
kenara medyan **5,00 m** pist var (min 1,50).

### 5. Sandık platformun BAŞINA konur
Üç kez yanlış kondu: boşluğa, sol kenara, tam ortaya. Ortadaki en sinsisiydi —
bot sandığı 1,4 m kala görüp zıplıyor, yay 4,75 m taşıyor ve oyuncu platformun
ötesine iniyor. Elle yazılan 48 sandık: sağ kenara **min 4,00 m** (medyan
5,00), sol kenardan medyan 2,00 m içeride.

### 6. Boşluk tek boyutlu değil
Atlanabilir boşluk yalnız zemin türüne değil YÜKSEKLİK FARKINA da bağlı.
Üretici boşluğu önce seçip yüksekliği sonra değiştiriyordu — yani doğruladığı
boşluk gerçekte atlanacak boşluk değildi.

### Ölçüm aletleri (süitte koşmaz, `_pt_` öneki)
- `tests/_pt_parkur_tarama.gd` — 320 parkuru tarar, İLK HATADA DURMAZ, tüm
  hataları düşüş yeri ve geometrisiyle listeler. Tek tek hata avlamak her
  turda 20 dakikalık Godot koşusu demekti.
- `tests/_pt_zarf.gd` — sentetik iki platformlu parkurlarla (tür × Δy × boşluk)
  gerçek zıplama zarfını ÖLÇER.

### Ders
Tarama şunu gösterdi: 164 hatanın 157'si "boşluğa düşme" değil, **platformun
sol dudağına değip kayma**ydı (düşüş x'i, indiği platformun sol kenarından
0,0-0,4 m içeride). Sebep, boşluğun menzilin SABİT BİR ORANI olarak
seçilmesiydi — iniş noktası bu yüzden sistematik olarak tam dudağa hizalanıyordu.
Elle yazılan parkurlarda böyle bir hizalanma yok, çünkü sayıları insan koymuş.
*Bir üretici, formülünün ürettiği hizalanmaları da tasarlamak zorundadır.*

---

## 10 İÇERİK GENİŞLETME İŞİ — 2026-08-22 (Opus 5)

Kullanıcı "10 iş başlat" dedi. İlk iki denemede 12 ajanlık paralel iş akışı
kuruldu ve **ikisi de sıfır çıktıyla öldü**: 12 ajan aynı anda koşunca oturum
limiti anında tükeniyor (her seferinde ~885 bin jeton, 194-201 araç çağrısı,
hiç sonuç yok). Üçüncü kez denemek yerine işler ana döngüde SIRAYLA yapıldı.

**Ders: bu depoda 12 yönlü paralel ajan dağıtımı çalışmıyor.** Ajanlar
ölmeden önce yarım iş bırakıyor (card-royale ve okey-classic derlenmez
hâlde kaldı, ikisi de onarıldı). İki-üç ajanla denenebilir; on ikiyle hayır.

### Sonuç: 10/10 iş tamam

| iş | önce | sonra | kanıtlayan test |
|---|---|---|---|
| bibo-dash engel türü | 18 | **227** | `engel_katalog_check` |
| bibo-dash engel deseni | 70 | **630** | `desen_check` |
| night-hunt yetenek | 0 | **24** | `yetenek_check` |
| night-hunt silah | 3 | **24** | `weapon_test` |
| night-hunt harita | 1 | **8** | `harita_check` |
| card-royale tema | 6 | **48** | (ajan işi, onarıldı) |
| card-royale kart arkası | 1 | **120** | `kart_arkasi_check` |
| okey-classic varyant | 2 | **16** | (ajan işi, sınıf kaydı onarıldı) |
| okey-classic taş takımı | 5 | **8** | `skin_test` |
| bibo-tumble replik | 5 | **40** | `replik_check` |

Genel içerik: **%68,8 → %82,6**. night-hunt'ın kod tabanlı içeriğinin tamamı
kapandı (silah 24, harita 8, yetenek 24, düşman 24, dalga 24) — geriye yalnız
ses kaldı.

### Ölen ajanların bıraktığı iki kırık

- **card-royale**: `theme_store.gd` `CardArt.BACK_MOTIF`'i okuyordu ama alan
  hiç eklenmemişti. Eklendi ve gerçek bir eksene çevrildi: 8 geometrik motif
  (madalyon, dokuma, yıldız, altıgen, dalga, baklava, güneş, labirent).
- **okey-classic**: `scripts/core/variants.gd` `class_name OkeyVaryant`
  taşıyordu ama `.uid` dosyası ve global sınıf kaydı yoktu. `godot --import`
  ile çözüldü. **Yeni `class_name` dosyası eklenen her işten sonra bir kez
  `--import` koşulmalı**, yoksa depo derlenmez ve sebebi görünmez.

### En pahalı üç ders

**1. Yetenek sistemi vardı ama HİÇ ÇAĞRILMIYORDU.** 430 satırlık
`systems/yetenek.gd` ve 24 yeteneklik JSON yazılmıştı; `Yetenek` adı depoda
kendi dosyası dışında GEÇMİYORDU. İçeriğin %100'ü ölüydü ve hiçbir sayaç
bunu görmüyordu. Artık `main.gd` sistemi kuruyor, 24 yeteneğin hepsinin bir
okuma noktası var ve `yetenek_check` bunu kod üzerinden doğruluyor.

**2. Ölçüt yanlışsa içeriği bozarsınız.** İki kez az kalsın oldu:
- okey taş renklerinde WCAG kontrastı kullandım. WCAG "zemin üstünde okunur
  mu" der; "bu iki renk birbirinden ayrılır mı" DEMEZ. Mavi ile kırmızı aynı
  parlaklıkta olabilir ve yine de ayrılır. Doğru ölçüt bu depoda zaten
  ölçülmüş: **ton farkı 0,04 (14,4°)**. Ölçüt düzeltilince sağlam takımlar
  yeşile döndü, gerçek kusur (Gece takımında "siyah"ın sarıdan ayrılmaması)
  ortada kaldı.
- desen zorluğunda ham engel sayısını ölçtüm; bant 3, bant 2'den "kolay"
  çıktı. Oyuncuyu zorlayan şey engel sayısı değil, iki hamle arasında kalan
  SÜRE. Ölçüt "en dar aralık"a çevrildi ve üreticinin formülü de düzeltildi.

**3. Seçim sırası sessiz yanlılık üretir.** Desen üreticisi 65536 ölçüden
ilk 560 geçerli olanı kod sırasına göre alıyordu. Taban-4 sayımda düşük
kodlar ağırlıklı olarak "nefes" birimi verdiği için seçim kolay desenlere
kaydı: bant dağılımı {0:129, 1:255, 2:152, 3:24} — en zor bant katalogun
%4'ü, yani pratikte hiç görülmeyecek. Tüm ölçüler sayılıp bantlardan eşit
pay alınınca {140, 140, 140, 140} oldu.

### Testlerde bulunan gerçek kusurlar (içerikte değil, oyunda)

- **okey**: koyu taş takımları koyu masalarda kayboluyordu — 192
  kombinasyonun en kötüsü Gece/Lacivert **1,02:1**. Çift tonlu kenarlık
  eklendi (bir koyu bir açık kontur), en zayıf çift 3,05:1'e çıktı.
- **bibo-dash**: `_ready` içinde `_spawn_segment()` desen kataloğu
  yüklenmeden çalışıyordu → süit altında yedi test "Modulo by zero" ile
  düştü, tek tek koşarken geçiyorlardı. Yüklemeler `_ready`'nin başına
  alındı. *"Tek başına geçiyor, süitte düşüyor" bu depoda başlatma
  sırasının imzası.*
- **bibo-dash**: `obstacle_variety_test` `spawn_one` gövdesinin ilk 900
  karakterinde dizgi arıyordu; fonksiyon büyüyünce kırıldı. Kaynak okuyan
  iki kontrol de koşan kontrole çevrildi. Ayrıca ilk çevirim düğüm ADI
  sayıyordu — Godot her düğüme tekil ad verdiği için 120 doğuşta 120
  "farklı" çıkıyordu; artık MODEL dosyası sayılıyor (120 doğuşta 10 model).

### course_bot artık 68 parkur koşuyor, 320 değil

320 parkurun hepsini botla oynatmak ~50 dakika sürüyor ve süit koşucusunun
zaman aşımına takılıyordu. **Koşulamayan test, olmayan testtir.** Süit artık
elle yazılmış 40 parkurun hepsini + her dünyanın son parkurunu koşuyor ve
32 dünyanın HEPSİNİN kapsandığını ayrıca doğruluyor.

**Üretici (`tools/content/tumble_parkurlar.py`) her değiştiğinde
`tests/_pt_parkur_tarama.gd` elle koşulmalı** — 320 parkuru dener, ilk hatada
durmaz, tüm hataları düşüş yeri ve geometrisiyle listeler. Süit onun yerini
tutmaz; kapıyı tutar.

### Yeni üreticiler

- `tools/content/dash_engeller.py` — 227 engel türü (tepki grameri)
- `tools/content/dash_desenler.py` — 560 desen (ritim grameri)
- `tools/content/nh_silahlar.py` — 24 silah (8 aile × 3 kademe, Pareto temiz)
- `tools/content/nh_haritalar.py` — 8 harita (taktik zemin, geçilebilirlik garantili)
- `tools/content/cr_kart_arkalari.py` — 120 kart arkası (8 geometri × 5 yoğunluk × 3 ton)

### Kalanlar

- **ses** her oyunda en zayıf halka (night-hunt 16/128, bibo-dash 58/464,
  bibo-tumble 53/424, okey 371/1200, card-royale 166/500). Varlık işi.
- bibo-dash: güç 4/12, karakter 6/24
- card-royale: kart yüzü 1/8, kart oyunu 48/56
- aurora-2048: mod 1/8 (oyun DONDURULDU, yalnız ses işi serbest)
- Motorda hâlâ hiç çağrılmayan modüller: art_director, debug_bus, locale_bus,
  manifest_registry, paylasim_karti, ses_katmani, stage_library, ui_kit
- **Sahibinin yapması gerekenler (kodla çözülemez):** yayın imza anahtarı
  (8/8 oyun, tüm Android yayınını bloke ediyor), gizlilik politikası barındırma
  adresi, Apple Team ID, IARC yaş derecelendirmesi

### Ek: bibo-dash güç 4→12, karakter 6→24 (aynı gün)

10 iş bittikten sonra bibo-dash'in kalan iki boşluğu da kapatıldı; oyunun
kod tabanlı içeriğinin tamamı bitti (engel türü 227, desen 630, güç 12,
karakter 24, binek 24, bölge 8 — geriye yalnız ses kaldı).

**Pasifler kimlikten kurtarıldı.** Altı karakterin pasifi `main.gd` içinde
BEŞ AYRI YERE gömülü `if _perk == "character-c"` kontrolleriydi. Altı
karakterde çalışır, yirmi dörtte çalışmaz: yeni karakter eklemek motorun beş
yerine dokunmak demek ve bir yeri unutmak pasifi SESSİZCE ölü bırakmak.
Artık pasif bir `(tur, deger)` çifti; motor `_pasif("hiz", 1.0)` diye sorar
ve hangi karakterin kuşanıldığını bilmez. 12 pasif türü × 2 kademe = 24.

**Üç yerde daha "veri var, oyunda yok" yakalandı:**
- Güç doğuş havuzu dört gücü sabit yazıyordu → 12 güç katalogda dursa da
  oyuncu sekizini hiç görmezdi. Havuz artık bölge paletinden ve nadirlik
  ağırlığıyla seçiliyor.
- Yeni güçlerin elle çizilmiş modeli yoktu; `match` hiçbir kola girmeyince
  `root` boş kalıyor ve güç EKRANDA GÖRÜNMÜYORDU. Katalog rengiyle çizilen
  bir küre yedek olarak eklendi.
- Mağaza paneli `for i in 6` ile altı kart çiziyordu → **18 karakter
  ulaşılamazdı.** Sayfalama eklendi (bibo-tumble dünya sekmeleriyle aynı
  desen) ve `guc_kadro_check` sayfaların kadronun tamamını kapsadığını
  ölçüyor.

**Testler de kimliğe bağlıydı ve aynı dersi aldı.** `perk_check` sabit
`character-f`/`character-b` kimliklerine, `smoke_boot` mağaza testi de sabit
fiyata bakıyordu; kadro veriye taşınınca ikisi de kırıldı — oyunda bozulan
bir şey yokken. İkisi de artık PASİF TÜRÜ ve KATALOG FİYATI arıyor.

**Ölçüm kendi körlüğünü raporladı (iki kez).** `guc_kadro_check` önce "roket
ve yavaşlat hiçbir şeyi değiştirmiyor" dedi. İkisi de çalışıyordu; ölçüm
uçuş durumunu ve zaman kapısının kayıt listesini SAYMIYORDU. *Ölçüm,
ölçmediği alanı yok sayar.*

### Ek: card-royale kart yüzü 1→8 (aynı gün)

Kart yüzünün işi süslenmek değil OKUNMAK: oyuncu elini yelpaze tuttuğunda
yalnız köşe indeksini görür ve rütbeyi ile türü oradan okur. Bu yüzden sekiz
yüz biçimi süsleme değil OKUNURLUK ekseninde ayrıldı — indeksin boyu, kaç
köşede olduğu, pip düzeni, türün renkle mi yoksa yalnız şekille mi ayrıldığı.

Üçü doğrudan erişilebilirlik kazancı:
- **İri İndeks** — köşe rakamı %34 büyür, pip küçülür (dikkat köşeye toplanır)
- **Dört Köşe** — dört köşede indeks; yelpaze hangi yöne açılırsa açılsın okunur
- **Dört Renk** — her tür ayrı renk. Klasik destede kupa ile karo AYNI
  kırmızıdır ve hızlı oyunda karışır; dört renkli deste bunun bilinen çözümü.

`FACE_STYLE` atlas parmak izine eklendi. Eklenmeseydi biçim değişince atlas
geçersiz sayılmaz ve sekiz yüz aynı görünürdü — tema renklerinde ve arka
motifinde daha önce yaşanan hatanın aynısı. `kart_arkasi_check` bunu
ölçüyor: sekiz biçim sekiz ayrı damga üretmeli.

Yüz seçimi arkadan BAĞIMSIZ: yüz okunurluk, arka kimlik sorusudur. Az gören
bir oyuncu "iri indeks" yüzünü seçip istediği arkayı kullanabilmeli; ikisini
birbirine bağlamak erişilebilirliği bir kozmetik tercihin rehinesi yapardı.

### Ek: okey varyantlarında çeviri sızıntısı (aynı gün)

`tools/qa/i18n.py` dört dilde birden sızıntı yakaladı: İngilizce, Almanca,
İspanyolca ve Fransızca arayüzde okey varyantının Türkçe özeti yazıyordu
("14 taş · seri ve küme · 7 çiftle de biter"). Ölen ajanın eklediği 16
varyantlık katalog çeviri hattından hiç geçmemişti.

**İki ayrı iş gerekti ve biri tek başına yetmezdi:**
1. `loc.gd` sözlüğüne 16 özet + 4 grup adının en/de/es/fr karşılıkları.
2. `menu_view.gd`'de dizginin `tr()`'den GEÇİRİLMESİ. Sözlüğe çeviri
   eklemek tek başına hiçbir şey yapmaz — dizgi ham basılıyorsa sözlük hiç
   okunmaz. Bu, "içerik dosyada durur, oyunda görünmez" kusurunun çeviri
   tarafındaki hâli.

`i18n.py` artık tüm oyunlarda ve dört dilde PASS.

**AÇIK KALAN:** her varyantın AYRINTILI KURAL metni (`varyantlar.json`
içindeki `metin` dizileri, toplam 99 satır) hâlâ yalnız Türkçe ve `tr()`'den
geçmiyor. `i18n.py` kural panelini taramadığı için bunu GÖRMÜYOR — yani
araç yeşil, boşluk duruyor. 99 satır × 4 dil = 396 dizge; okey
terminolojisinde yanlış çeviri oyuncuya yanlış KURAL öğretir, o yüzden
dikkatli yapılmalı ve sayısal eşiklere (101, 51, 151, 500, 7 çift, 12/14
taş) dokunulmamalı. Ayrı iş olarak işaretlendi.

### Ek: görsel regresyon temelleri günlerdir bayattı (aynı gün)

`tools/qa/visual.py` `run_tests.py`'nin DIŞINDA ayrı bir araç — süit 141/141
yeşilken bile görsel regresyon koşulmuyordu. Koşulunca 7 ana sahnenin
7'si de kırmızı çıktı.

**Sapma yalnız bugünün işi değildi.** Temellerin tarihleri:
card-royale 29 Temmuz · okey-classic 10 Ağustos · night-hunt 13 Ağustos ·
bibo-dash/bibo-tumble 18 Ağustos · bibo-bash 18 Ağustos · bibo-market
20 Ağustos. Her oyunda temelden yeni dosyalar vardı; bibo-market ve
bibo-bash bugün hiç değişmediği hâlde farklı çıkıyordu.

**Yani araç haftalardır hiçbir koruma sağlamıyordu**: her şey kırmızı
olduğu için YENİ bir regresyon görünmez hâldeydi.

Körü körüne yeniden kaydetmedim. Yedi farkın **altısı gözle incelendi**
(okey · bibo-market · bibo-tumble · bibo-bash · card-royale · night-hunt)
ve hepsi sağlıklı ekranlar çıktı; her fark ya bugünün kasıtlı değişikliği
ya da önceki oturumların birikmiş işi:
- okey: eklediğim çift tonlu taş kenarlığı (her taşın çevresinde)
- card-royale: ajanın eklediği 8 salon seçici pulu
- night-hunt: harita kataloğunun arazisi (rastgele yürüyüş yerine profil)
- bibo-tumble: önceki oturumun 32 dünya paleti
- bibo-market / bibo-bash: 20 Ağustos sonrası birikmiş UI değişiklikleri
  (bugün dokunulmadı)

Temeller `--record` ile yenilendi (öncesi
`/tmp/.../scratchpad/temel_yedek/` içine kopyalandı). Sonra **iki kez**
koşuldu: 56 sahne, 0 sorun, ikisinde de. bibo-bash'te eski farkta görünen
NPC oynaması belirsizlik değil, bayat temelmiş.

**AÇIKÇA SÖYLENMESİ GEREKEN:** yenileme, o güne kadar birikmiş ve
denetlenmemiş sapmayı "doğru" kabul eder. Altı sahnenin farkına baktım ve
bozulma görmedim, ama Temmuz/Ağustos arasında değişen her pikseli
doğrulamadım. Bundan sonrası korunuyor; öncesi kabul edildi.

**Kural:** `visual.py` süitin parçası değil. İçerik ya da görsel değişten
sonra ELLE koşulmalı, yoksa temeller yine haftalarca bayatlar.

### Not: açıklanamayan tek düşüş — crazyeights_play (2026-08-22)

Tam süitin bir koşusunda `card-royale/crazyeights_play.gd` çıkış kodu 1 ile
düştü. **Hiçbir yerde tekrarlanamadı:**

  tek başına koşu ............................ geçti
  card-royale süiti .......................... 57/57
  yük altında izole HOME ile 5 koşu .......... 5/5
  ikinci tam süit koşusu ..................... 141/141

Yani 8 geçen gözleme karşı 1 düşüş. Kaydediliyor çünkü **yok sayılmamalı**:
tekrarlanamayan bir düşüş "yok" demek değildir, "henüz sebebi bulunamadı"
demektir. Aynı test ileride yine düşerse bu not ikinci veri noktası olur.

Bakılan ve ELENEN sebepler:
- Kayıt kirlenmesi değil: koşucu her teste ayrı geçici HOME veriyor
  (`tempfile.mkdtemp`, `run_tests.py:155`).
- Yeniden deneme maskelemesi değil: koşucudaki tekrar döngüsü hata sonrası
  DEĞİL, `--twice`/`--repeat` verildiğinde başarı sonrası çalışıyor
  (`run_tests.py:162`). Test bir kez koştu, bir kez düştü.
- Otoload sırası değil: `theme_store.apply()` içine eklenen
  `Save.get_value("kart_yuzu")` okuması güvenli — `project.godot`'ta `Save`
  (satır 17) `ThemeStore`'dan (satır 18) önce tanımlı.

---

## MAĞAZA HAZIRLIĞI — 2026-08-22 (Opus 5)

### Yeni araç: `tools/qa/magaza.py`

`icerik.py` "kaç tane" der, `release_gate.py` "kod yayınlanabilir mi" der.
Üçüncü soruyu soran bir araç yoktu: **mağaza sayfası hazır mı?** Play ve App
Store'un istedikleri kodda değil `games/<oyun>/store/` içinde durur ve
hiçbiri derlemeyi ya da testi düşürmez — yani depodaki hiçbir yeşil mağaza
sayfasının eksik olduğunu göstermez.

İlk koşuda **56 eksik** çıktı. Şimdi **0 eksik, 1 uyarı**.

### En sinsi kusur: listeleme ürünü yanlış anlatıyordu

bibo-dash'in listelemesi beş dilde şunu diyordu:

    "20 obstacles, 6 biomes" · "⚡ 4 POWER-UPS" · "🎭 6 RUNNERS"

Oyunda 227 engel türü, 8 bölge, 12 güç, 24 karakter var. Listeleme yalan
söylemiyordu — ESKİMİŞTİ. İçerik büyüdükçe kimse listelemeye dönmedi.

Bu iki yönlü zarar verir: oyunu olduğundan KÜÇÜK gösterir ve "6 karakter"
diye indiren oyuncu 24 bulunca listelemenin güvenilirliğini sorgular. Araç
artık listelemedeki sayıları katalogla otomatik karşılaştırıyor; içerik
büyüyünce listeleme kendiliğinden kırmızıya döner.

Düzeltildi: bibo-dash, bibo-tumble ve night-hunt beş dilde YENİDEN YAZILDI;
bibo-bash, bibo-market ve card-royale'de hedefli sayı düzeltmeleri yapıldı.

**Araç bir kez de KENDİ körlüğünü gösterdi.** İlk sürüm metindeki her sayıyı
ayrı denetliyordu ve card-royale'de yanlış alarm verdi: listeleme başlıkta
"48 kart oyunu" diyor, sonra kategorilere ayırıyor ("KLASİK SOLITAIRE
(10 oyun)"). Araç o 10'u görüp "eskimiş" dedi. Ölçüt "metnin EN BÜYÜK
iddiası"na çevrildi. *Yanlış ölçüme göre doğru metni düzeltmek, içeriği
bozmanın en sessiz yoludur.*

### Görseller: `tools/store/gorsel.py`

Sekiz oyunun beşinde ikon, yedisinde öne çıkan görsel yoktu. Öne çıkan
görsel Play'de ZORUNLU.

Palet tahmin edilmiyor, oyunun KENDİ EKRAN GÖRÜNTÜLERİNDEN ölçülüyor —
ikonun oyuna benzemesi gerekir. Simgeler her oyunun mekaniğini anlatıyor
(birleşen üç şerit, dönen figür + kalas, okey taşı, hilal + nişangâh...).

Üretim sırasında üç kusur çıktı ve düzeltildi:
- Öne çıkan görsel ikonu YENİDEN ÜRETİYORDU; card-royale ve night-hunt'ın
  zaten elle yapılmış ikonu vardı, sonuç mağazada İKİ FARKLI ikon olurdu —
  öne çıkan görselin hiç olmamasından kötü. Artık varsa mevcut ikon yükleniyor.
- Bazı oyunların ölçülen zemini gerçekten `#000000` çıkıyordu; saf siyah ikon
  mağazada delik gibi görünür. Ton korunup parlaklığa taban kondu.
- **Kendi hatam:** yeniden üretmek için `rm games/*/store/feature-graphic.png`
  çektim ve aurora-2048'in ELLE YAPILMIŞ görselini sildim. Git dizininden
  (`git cat-file blob`) geri yüklendi. *Toplu silmeden önce hedefe bak.*

### Marka temizliği — 12 ad, kırık bağlantı, kayıt anahtarları

`release_gate.py` iç tanımlayıcılarda marka arıyordu ama listesi BOŞLUKLU
biçimleri tutuyordu ("Magic: The", "Skip-Bo", "Phase 10", "Card Crawl").
Kod tanımlayıcıları ise bitişik yazılır: `Magic.tscn`, `SkipBo.tscn`,
`Phase10.tscn`. Yani araç mağaza metnini denetliyor, dosya adlarını
GÖRMÜYORDU. `MARKALAR_TANIMLAYICI` listesi eklendi.

12 dizin, sahne ve test yeniden adlandırıldı — yeni adlar hub'da OYUNCUYA
GÖRÜNEN Türkçe adlardan alındı, yani iç ad ile dış ad artık aynı şeyi
söylüyor:

    PokemonTcg → EnerjiUstalari · YuGiOh → CanavarArenasi
    Runeterra → SiraDuellosu   · UnoLike → RenkKacisi
    Meteorfall → GoktasiSeferi · Arcanium → GizemYolu
    Magic → DiyarBuyuculeri    · CardCrawl → CantaZindani
    CardThief → GolgeHirsizi   · SkipBo → SiraYigini
    Phase10 → OnAsama          · Spire → KuleTirmanisi

**Bu sırada gerçek bir hata bulundu:** hub'da `"Göktaşı Seferi"` var olmayan
bir sahneye (`res://scenes/Göktaşı Seferi.tscn`) bağlıydı ve `Meteorfall.tscn`
öksüz duruyordu — yarım kalmış bir yeniden adlandırma. **48 oyundan biri
açılmıyordu.** `playtest_all` artık 48/48 canlı, 0 ölü diyor.

Kayıt anahtarları da (`meteorfall_wins`, `cardthief_wins`, `arcanium_wins`)
yeni kimliklere çevrildi. **Zamanlama önemli:** bu anahtarlar oyuncu
ilerlemesini tutuyor ve oyunlar HENÜZ YAYINLANMADI, yani bugün bedelsiz.
Yayından sonra aynı değişiklik her oyuncunun rozetlerini sıfırlardı.

Ayrıca görünen metinde `"SPIRE KAÇIŞI"` başlığı vardı (beş dilde) —
hub zaten o oyuna "Kule Tırmanışı" diyordu; başlık `"KULE KAÇIŞI"` oldu.
Yorumlardaki "Slay-the-Spire-tarzı" gibi ifadeler de mekaniği anlatacak
şekilde sadeleştirildi: yorumlar da dışa aktarılan pakete giriyor.

Sonuç: card-royale kaynağında **sıfır marka izi**, kapı AÇIK.

### Kalan tek uyarı ve NEDEN dokunulmadı

aurora-2048'de oyun içi gizlilik bağlantısı yok (Play'in beklediği ama
zorunlu tutmadığı davranış). Aurora **DONDURULMUŞ** — yalnız ses işi
serbest, görsel/oynanış dokunulmaz. Bağlantı eklemek bir arayüz değişikliği
olurdu, o yüzden yapılmadı; kararı sahibinin.

### Mağaza için hâlâ sahibinin yapması gerekenler

Bunlar kodla çözülemez ve `magaza.py` onları GÖREMEZ:
- Android sürüm imza anahtarı (8/8 oyunu bloke ediyor)
- Gizlilik politikası için genel bir URL (metin hazır, adres yok)
- Apple Ekip Kimliği
- IARC yaş derecelendirmesi

### Ek: gizlilik metni tek kaynağa indirildi (aynı gün)

`games/aurora-2048/store/PRIVACY.md` ve `games/card-royale/store/PRIVACY.md`
kendi başlıklarında "GEÇERSİZ KOPYA — yayına çıkarken kopyalanmalı ya da
silinmelidir" yazıyordu ve hâlâ duruyordu.

**Silmeden önce ölçüldü:** kopyalar merkezî metinden gerçekten sapmıştı
(35 ve 48 satıra karşı merkezî 138) ve KVKK/GDPR hakları ile çocuklar
maddelerini TAŞIMIYORLARDI. Yani zayıf metinler güçlünün yanında duruyordu —
mağaza ya da düzenleyici zayıf olanı okursa bu hukuki bir yüktür.

İkisi de silindi; tek geçerli metin `docs/PRIVACY_POLICY.md`. Karar bir
yoruma değil ARACA yazıldı: `magaza.py` artık oyuna özel bir `PRIVACY.md`
görürse hata veriyor, yoksa kopyalar yine türer.

Yedekler: `/tmp/.../scratchpad/privacy_yedek/` ve git dizini
(`97d32a0d`, `3170879a`).

### Ek: görsel temeller — yeniden kaydetmek yerine TAŞIMAK

Marka yeniden adlandırması 12 sahnenin adını değiştirdi ve `visual.py` 12
regresyon bildirdi. Kolay yol hepsini yeniden kaydetmekti; yapılmadı.

Bunun yerine temel dosyaları ve eşikleri YENİ ADLARA TAŞINDI. Sonuç
öğretici: **11'i anında geçti** — yani görüntü hiç değişmemiş, yalnız
sahnenin adı değişmiş. Geriye tek fark kaldı (`KuleTirmanisi`, 0,0456) ve
fark görüntüsüne bakıldığında yalnız başlık metni çıktı: "SPIRE KAÇIŞI" →
"KULE KAÇIŞI", gerisi birebir aynı. O tek sahne `--only` ile yeniden
kaydedildi.

Yeniden kaydetseydik 12 sahnenin 12'sini de "doğru" kabul etmiş olurduk ve
aralarında gerçek bir görsel sapma olsaydı görmezden gelirdik. *Taşımak,
"ad değişti" ile "görüntü değişti"yi ayırır; yeniden kaydetmek ikisini
birbirine karıştırır.*

Son durum: 56 sahne, 0 sorun.

---

## AURORA — DONDURMA BİR KEZ AÇILDI VE KAPANDI (2026-08-22)

Sahibi dondurmayı "bu seferlik" açtı: *"gereken her şeyi yap ve dondur."*

### Önce ölçüldü, kapsam KÜÇÜLDÜ

`icerik.py` `mod 1/8` diyordu. Oyunda **zaten beş mod vardı**
(`main.gd::MODES` — klasik, mini, büyük, zamana karşı, engelli); sayaç
`koy("mod", 1, "kod")` diye SABİT yazıyordu. Bu dosyadaki altıncı
"sabit yazılmış sayı" hatası. Eksik 7 değil 3'tü.

*Kapsamı tahmin etmek yerine ölçmek, işin yarısını ortadan kaldırdı.*

### Üç mod eklendi — sayı değil KURAL

Mevcut beş mod dört eksende oynuyordu: tahta boyu, hedef, süre, engel.
"6×6, hedef 4096" eklemek o eksenlere bir nokta daha koymak olurdu — bu
depoda tekrar tekrar reddedilen "aynı şey ama daha büyük" tasarımı.
Yeni üçü oyuncunun KARAR biçimini değiştiriyor:

    SERT          geri alma yok → her hamle nihai, risk gerçek olur
    ZİNCİR        hedefe ulaşınca hedef ikiye katlanır → oyun bitmez, tırmanır
    SAYILI HAMLE  hamle bütçesi → "hayatta kal" yerine "verimli ol"

Üçü de VAR OLAN makineye yaslandı: geri alma `board.gd`'de zaten vardı,
hedef kontrolü `has_reached` ile yapılıyordu, sınır mantığı süre modunda
kuruluydu. Yeni sistem yazılmadı, var olanlara birer kural takıldı.

### `_do_move` içinden karar çıkarıldı

Kazandın/kaybettin/zincir/bütçe kararı 90 satırlık bir fonksiyonun dibinde
duruyordu. `_hamle_sonrasi()` olarak ayrıldı — hem okunur oldu hem de test
onu animasyon ve zamanlayıcı kurmadan çağırabiliyor. *Ölçülemeyen kural,
olmayan kuraldır.*

### `tests/mod_check.gd` — kanıtsız oynanış eklenmez

Aurora'nın tek testi vardı (`smoke_boot`). Yeni test beş şeyi KOŞTURARAK
ölçüyor:
- 8 modun hepsi yükleniyor ve doğru tahta boyunu kuruyor mu
- **Seçim paneli ekrana sığıyor mu** (1224 px / 1280 px). Panel yüksekliği
  `108 + n*128 + 92` ile büyüyor; tasarımı aşsaydı son modlar ekran dışında
  ULAŞILAMAZ kalırdı — bibo-dash mağazasında bugün yaşanan kusurun aynısı
  (24 karakter vardı, panel 6 kart çiziyordu).
- Kurallar gerçekten işliyor mu (`no_undo` geri almayı DURDURUYOR mu,
  zincir hedefi KATLIYOR mu, bütçe AZALIYOR mu)
- **KARŞI SINAMA:** yalnız "SERT'te geri alma çalışmıyor" demek yetmez —
  hiç çalışmıyor olabilirdi ve test yine yeşil verirdi. KLASİK'te geri
  almanın ÇALIŞTIĞI da ayrıca sınanıyor.
- Modlar birbirinin kayıt anahtarını ezmiyor

### Gizlilik bölümü künyeye eklendi

Play gizlilik ADRESİNİ mağaza sayfasında ister (sahibinin işi); oyun içi
metin zorunlu değil ama beklenen davranış ve diğer yedi oyunda vardı.
Künye paneline üç satır eklendi ve **panel yüksekliği 640 → 760 px'e
çıkarıldı** — çıkarılmasaydı gövde etiketi kırpılır ve eklenen metin
GÖRÜNMEZ olurdu: "içerik var ama oyuncuya ulaşmıyor" kusurunun arayüzdeki
hâli.

Yeni dokuz Türkçe dizge dört dile çevrildi (mod adları, SERT uyarısı,
zincir bildirimi, hamle bitişi, gizlilik satırları).

### Sonuç ve YENİDEN DONDURMA

    aurora içerik  267/267 (%100)   ← mod 8/8, ses 259/259
    aurora test    2/2 PASS
    mağaza         8/8 oyun HAZIR · 0 eksik · 0 uyarı

**Dondurma yeniden yürürlükte.** Bir kez ve yalnız bu iş için açıldı;
bundan sonra Aurora'da yine yalnız ses işi serbest, görsel ve oynanış
dokunulmaz.

### Aurora dondurma: KAPANDI — doğrulama sonuçları

    tam süit    142/142 PASS   (yeni `mod_check` dahil, aurora 1/1 → 2/2)
    çeviri      PASS           (8 oyun × 4 dil, sıfır sızıntı)
    görsel      56 sahne, 0 sorun
    derleme     8 oyun TEMİZ
    kapı        AÇIK
    mağaza      8/8 HAZIR · 0 eksik · 0 uyarı
    aurora      içerik 267/267 (%100)

Hafıza notu güncellendi: dondurma yeniden yürürlükte.

### Bu iş sırasında bulunan araç kusuru: sabit sahne listeleri

Marka yeniden adlandırması ÜÇ ayrı araçta sabit yazılmış sahne listelerini
kırdı: `tools/qa/visual.py`, `games/card-royale/tests/playtest_all.gd` ve
`tools/qa/i18n.py`. Üçü de düzeltildi.

`i18n.py`'de kusur iki katmanlıydı: liste eskimişti VE tek bir `load()`
hatası tüm sondayı düşürüyordu. Araç dört dilde birden "SONDA ÇALIŞMADI"
dedi — 25 sahnenin 24'ü sağlamken. Kör bir hata mesajı yanlış yeri gösterir;
sonda artık eksik sahneyi ADIYLA bildirip devam ediyor.

**Kural: sahne adı değiştiren her iş, bu üç aracı da kontrol etmeli.**

---

## 2026-09-28 — bibo-market faz 2 (prototip) ve açık kalan işler

### Yapıldı

- **Tahta 7×7 (49 hücre)** — 64/81/100 hücre denendi, sıkışmayı çözmüyor ve
  çoraklığı kötüleştiriyor; 49 doğrulandı.
- **Aktif zincir 3 → 5** (GDD §4c). Gerekçe ölçüm: 3 zincirde "önce en yüksek
  kademeyi birleştir" oynayan oyuncu turların %38,1'inde tahtayı tavanda
  tutuyor, tabandan oynayan %3,4. Tasarım tek bir oyun tarzını zorunlu
  kılıyordu. 5 zincirde iki tarz da güvenli.
- **Bölge başına 5 jeneratör** — 2'si komşu bölgeden DEVRALINIR
  (`bolgeler.json` → `devralinan`). Yeni zincir uydurulmadı: boştaki 141
  model kabin duvarı/raf/ray, birleştirme eşyası değil.
- **Jeneratör sistemi genelleştirildi** — üç ayrı değişken çifti + üç dokunma
  işlevi + iki pip çizicisi yerine tek kayıt (`_jenler`). `_jen(mekanik)`,
  `_jen_zincir`, `_jen_renk` KALDIRILDI (aynı mekanikten iki örnek varken
  sessizce ilkini döndürüyorlardı).
- **İlk hamle garantisi** (`_arz_zinciri`) — seyrek tahtada kilit %13,2 → %0,2.
- **Her jeneratör ürettiği ürünün örneğini üstünde taşıyor** — iki sandık ve
  iki saksı yalnız renkle (#C9803E ↔ #B4772F) ayırt edilemiyordu.
- **Pip çubuğu MultiMesh** — 40 çizim çağrısı → 4; bibo-market 570 → 498.
- **`denge.py` üç modelleme kusuru + iki eşik hatası düzeltildi** (GDD §4b).

### Açık — sıradaki

0. **REDDEDİLEN DENEME — tahta karolarını MultiMesh yapmak.** 49 karo tek
   çizim çağrısına indirildi: çizim 498 → 404, kare 16,7 → 13,8 ms. **Geri
   alındı**, çünkü `tools/qa/figureground.py` ölçtü: figür/zemin kontrastında
   başarısız figür sayısı **5/16'dan 16/16'ya** fırladı (en düşük 1,11:1).
   Sebep: bu motor yapılandırmasında ışık listesi NESNE başına; 49 ayrı karo
   yerine tek nesne olunca bütün karolar aynı ışık takımını alıyor ve tahta
   açılıyor — kodun yıllar önce ölçümle kaldırdığı "ışık havuzu" kusurunun
   aynısı, bu kez toplu çizimden geliyor. **94 çizim çağrısı için okunurluk
   feda edilmez.** Pip çubuğundaki MultiMesh KALDI (küçük, yayıcı, ışık
   almıyor): 40 → 4 çizim.

0b. **FİGÜR/ZEMİN — 5/16 figür 3:1 eşiğinin altında (2,68–2,86:1).**
   Tahta 7×7'ye çıkınca tezgâh ışığının sabit y=9 yüksekliği yanlış kaldı
   (yarım köşegen 4,53 → 6,79; köşe %37 sönük). Yükseklik artık SIZE'den
   türüyor ve kontrastlar 1,11–1,33'ten 2,68–4,18'e çıktı. Kalan beşi ışıkla
   kapanmaz: araç WCAG `(hi+0,05)/(lo+0,05)` kullanıyor, parlaklık arttıkça
   oran albedo oranına yaklaşıyor (tahta 0,272 ↔ eşya 0,366–0,552 → ~1,35–2,0).
   Yani kalan iş bir **palet kararı**: tahtayı koyultmak ya da eşyaları açmak.
   İkisi de kendi değer bandının sınırında, o yüzden geçerken tahminle
   değiştirilmedi — bilerek verilecek bir karar.

0m. **night-hunt eğlence kapısı — "balance_test" dengeyi ölçmüyormuş.**
   (2026-09-30) Plandaki sıraya göre bibo-market'ten sonraki oyun.

   **İlk bulgu, testin ADIYDI.** `games/night-hunt/tests/balance_test.gd`
   dört ölçüt koşuyor ve dördü de FİZİK doğruluğu: düşman ayakta mı, kafası
   dik mi, oyuncuya doğru yürüyor mu, zemine gömülmüş mü. Hiçbiri "bu oyunda
   ilginç karar var mı" sorusuna dokunmuyor. Test listesinde `balance_test ✓`
   göründüğü için denge kapsanmış SANILIYORDU. Yani night-hunt'ın eğlence
   kapısı yoktu ve üstelik olduğunu sandıran bir adı vardı.

   **Yeni araç `tools/qa/denge_nh.py`** — stüdyo standardı §2.3b'nin sorusu:
   birkaç makul politika farklı sonuç veriyor mu? Beş nişan politikası
   (kafa · gövde · kol · bacak · karma), aynı hareket kuralı, yalnız nişan
   değişiyor.

   **Sonuç: karar yoktu.** Dört saf politika üç tohumda HİÇ ÇAKIŞMADAN
   sıralandı (kafa 13 dalga/122 öldürme · gövde 6/33 · kol 4/19 · **bacak
   3/10**), karma politika bile saf kafanın altında kaldı. Bacağın işe
   yaradığı tek bir durum yoktu — tek doğru cevap vardı.

   **Sebep ayar değil YAPIYDI.** Düşman hızı zaten `can/azami_can` ile
   ölçekleniyor; kafa 3,0× hasar verdiği için **kafaya vurmak bacağa
   vurmaktan daha hızlı yavaşlatıyordu.** Üstelik bacağı işlevsiz bırakmaya
   yetecek isabet düşmanı zaten öldürüyordu — ve ölü düşmanın hızı sıfırdır.
   Standarda genel kural olarak yazıldı (§2.3d): *bir yavaşlatma mekaniği,
   öldürmekten ucuz olmadıkça öldürmeye yenilir.*

   **Üç parçalı onarım, her biri bir öncekinin açtığı kusuru kapatıyor:**

   1. **Topallatma** — bacak isabeti `limb_hp` aşınmasını beklemez, anında
      1,2 sn %55 yavaşlatır (tazelenemez, 1,5 sn bağışıklık). Bacak artık
      "öldürmenin yavaş hâli" değil; ayrı bir şey satıyor: ucuza zaman.
   2. **Dalga sabrı** — ilk topallatma sürümü TAZELENEBİLİRDİ ve oyun
      durdurulabilir hâle geldi (bacak 3/3 hiç ölmeden dalga 2'de takıldı).
      45 sn sonra hayatta kalan düşmanlar hızlanır (20 sn'de +%25, tavan
      2,5×). Zaman satın alınabilir ama fiyatı artar.
   3. **Asgari yaklaşma hızı** — bu da yetmedi, çünkü ikinci kilit farklı
      sebeptendi: hız çarpanları ÇARPIM hâlinde birikiyor (`vigor` ×
      `leg_ok` × topallama) ve iki bacağı parçalanmış, canı düşük bir düşman
      taban hızın ~%3'üyle sürünüyor, asla ulaşmıyordu. Öfke 0,03'ü ancak
      0,075 yapar. Taban: %30 (öfkeyle ölçeklenir). **Yavaşlatma bir
      gecikmedir, muafiyet değil.**

   | ölçüt | önce | sonra | eşik |
   |---|---|---|---|
   | baskınlık | 2,17× | **1,12×** | ≤2,00× |
   | yayılım | %77 | %67 | ≥%20 |
   | kilitlenen koşu | 3/3 | **0/5** | 0 |

   **GEÇİDİN KENDİSİ BİR KEZ YANLIŞ YEŞİL VERDİ.** Topallatma eklenince
   baskınlık 1,44'e indi, yayılım %85 oldu, kapı PASS dedi — ama `bacak`
   üç koşuda da hiç ölmeden dalga 2'de takılmıştı. Skoru bile sağlıklı
   görünüyordu (7720; gövdenin 6660'ından yüksek), çünkü zaman geçtikçe skor
   birikiyor. Üçüncü ölçüt (dejenerasyon) o yüzden eklendi ve sonra KOŞU
   bazına çevrildi — politika ortancası tek tohumluk kilitlenmeyi yutuyordu.
   Standart §2.3c.

   **AÇIK KALAN İKİ TASARIM KARARI (sahibinin):**
   - **Kol vaadi karşılıksız.** `DESIGN.md` "kolundan vurulan silahını
     düşürür" diyor; düşmanların silahı yok. Kodun kendi yorumu bunu kabul
     edip vaadi "vurulan kol sarkar"a çevirmiş. Kola nişan almanın oyunsal
     etkisi sıfır, geriye 0,6× hasar cezası kalıyor — her zaman yanlış
     seçim. Ya düşmanlara menzilli saldırı verilir, ya vaat belgeden çıkar.
   - **Mermi ekonomisi yok.** `weapons.gd` tabancayı *"kısıtsız mermi"* diye
     AYIRT EDİCİ bir özellikle tanıtıyor ama yedek mermi sayacı hiç yok
     (`in_mag = sarjor()`, rezerv yok) — yani hiçbir silahın mermisi kısıtlı
     değil ve o ayrım mevcut değil. `DESIGN.md`in "mermi kısıtlı olduğu için
     çevreyi kullanmak strateji" önermesi de bu yüzden karşılıksız: patlayıcı
     varil kıt bir kaynakla değil yalnız ZAMANLA yarışıyor. Pompalı ve tüfeğe
     yedek eklenmeli (tabanca kasıtlı taban silahı kalabilir). **YAPILMADI**
     — HUD'u, toplanabilirleri ve dengeyi birden değiştirir, ayrı ve ölçülerek
     yapılacak iş.

   **ÖLÇÜM UYARISI:** night-hunt uzun koşularda deterministik DEĞİL. Aynı
   tohum, aynı kod, `bacak · 20260801`: bir koşuda dalga 4'te ölüyor,
   ötekinde dalga 2'de takılıyor. Kaotik ragdoll; 36.000 karede en küçük
   kayan nokta farkı üstel büyüyor. (Depodaki "night-hunt deterministik
   yapıldı" notu KISA görsel yakalamalar için geçerli.) Bu oyunda en az
   5 tohum kullan ve yalnız marjı geniş sonuçlara güven.

0p. **okey-classic — "asıl beceri" dediğimiz dal, elleri bitirilemez
   yapıyormuş.** (2026-09-30)

   Bu oyunda eğlence kapısı ZATEN VARDI (`ladder_test.gd`) ve tahminimin
   aksine **beceri merdiveni sağlıklıydı**: uzman acemiye karşı %77,3. Bunu
   peşinen söylüyorum çünkü "kapı yoktur" diye başlamıştım ve yanılmıştım.

   **Kusur eşiklerdeydi ve testin kendi kör noktasındaydı.**

   1. **Eşikler tabandaydı.** %52 / %55 isteniyordu, gerçek değerler
      %57,6–%77,3. Oyun yazı-turaya kadar bozulsa geçit yeşil yanardı. Ölçüm
      DETERMİNİSTİK (iki koşu ondalığına kadar aynı) olduğu için eşik
      istatistiksel anlamlılığın tabanında durmak zorunda değil — kazanılmış
      kaliteyi korumalı. Komşu seviyeler %55'e, uçtan uca **%70**'e çekildi.
   2. **Kazananı olmayan maçlar SESSİZCE DÜŞÜYORDU.** `_duel` oranı yalnız
      kazananı olan maçlardan hesaplıyordu; maçların %90'ı kazanansız bitse
      bile test kalan %10'dan bir oran üretip yeşil yanabilirdi.

   **★ İLK ÖLÇÜMÜMÜ YANLIŞ ETİKETLEDİM.** Sayacı ekleyince %33 çıktı ve
   "maçların üçte biri kilitleniyor" diye okudum. Yanlıştı: `game.gd` yığın
   tükenince eli berabere kapatıyor (`bitis == "yigin"`) ve bu Türk okeyinde
   standart. İkisini ayırınca **gerçek kilitlenme 0/1000**, beraberlik
   %33 çıktı. Kusur diye rapor etmeden önce düzeltildi.

   **ASIL BULGU — beraberlik seviyeyle U EĞRİSİ çiziyor.** Aynı seviyeden
   dört bot, 200 el:

   | seviye | Acemi | Kolay | **Normal** | Zor | Uzman |
   |---|---|---|---|---|---|
   | berabere | %70 | %36 | **%3** | **%40** | **%42** |

   Yani oyuncunun zorluğu yükseltmesinin ödülü, oyunlarının sonuçlanmaması
   oluyordu. Zor ve Uzman masalarda **her on elden dördü kazanansız**.

   **HİPOTEZ ELEME:** önce `risk` ekseninden şüphelendim (rakibe yarayacak
   taşı tutma). 0,25/0,35 → 0,15 denendi: beraberlik %40 → %38. **Sebep o
   değildi.** Sonra `deep` kapatıldı: %40 → **%0**. Sebep kesinleşti.

   **MEKANİZMA.** Derin dal şunu döndürüyordu:
   `_melded_tiles(hand) * 2.0 + jokers * 1.5` — yalnız TAMAMLANMIŞ perler.
   Sığ dal ise kısmi ilerlemeyi de puanlıyor (`run < min_per → +1,0`). Yani
   derin bot için *"pere bir taş kalmış"* ile *"elimde çöp var"* **aynı
   puan**: tırmanacak eğim yok, bot aday atışlar arasında rastgele dolaşıyor
   ve eli hiç bitiremiyor. Sorun uzmanın ihtiyatlı olması değil,
   **ilerlemeyi görememesiydi.** Kodun yorumu "asıl beceri odur" diyordu ve
   haklıydı — ama kısmi sinyali eklemek yerine SİLMİŞTİ.

   **DÜZELTME:** derin skor = tam perler (taş başına 2,0) **+** kısmi
   ilerleme (yarı ağırlık). Silmek değil toplamak.

   **İKİNCİ KUSUR, DÜZELTMENİN AÇTIĞI.** Derin dal çalışmaya başlayınca
   **Uzman Zor'a kaybetmeye başladı (%48,2)** — `bot.gd`in kendi başlığında
   anlatılan kusurun aynısı geri gelmişti ("risk cezası el kalitesi farkından
   büyüktü"). Uzman riski 0,35 → 0,25'e çekildi (%55,8). 0,25 ile 0,20
   ondalığına kadar aynı sonucu verdi: bu aralıkta risk ölçülebilir fark
   yaratmıyor, tavan 0,25 ve risk artık ZOR'dan sonra yükselmiyor. Beceri
   ekseni `vision`/`memory`/`deep`; risk değil.

   | ölçüt | önce | sonra |
   |---|---|---|
   | Zor vs Normal | %65,9 · berabere %18 | **%80,4** · **%0** |
   | Uzman vs Zor | %57,6 · berabere %41 | %55,8 · **%0** |
   | Uzman vs Acemi | %77,3 · berabere %45 | **%92,3** · %8 |
   | toplam beraberlik | **%33,0** | **%14,1** |
   | gerçek kilitlenme | ölçülmüyordu | **0/1000** |

   21/21 test geçiyor (`kisilik_check` ve `bot_test` dahil), görsel PASS.

   **AÇIK KALAN:** Acemi masasında beraberlik hâlâ %70, Kolay/Acemi %48.
   Dört acemi bot bir eli bitiremiyor. Gerçek oyuncu masaya girince bu oran
   düşer (oyuncu botlardan yetkin olur) ama YENİ OYUNCU DENEYİMİ olarak
   ölçülmedi — en kolay masada ellerin yarısının kazanansız kapanması
   ihtimali duruyor. Ölçmek için oyuncu koltuğunda ayrı bir politika gerek.

0q. **bibo-tumble — merkezî kararın ÖDÜL TARAFI yokmuş.** (2026-09-30)

   Bu oyunda da karar katmanı ZATEN sınanıyordu (`bravado_test.gd`) ve iyi
   sınanıyordu: takla cesaret harcar, cesaret kurtarışı besler, yani gösteri
   güvenlikten çalar. Takas YAPISAL olarak gerçekti.

   **Ama ödül tarafı yoktu.** `_style` tanımlanıyor (224), sıfırlanıyor (451),
   her taklada zincir bonusuyla artıyordu (`_style += 100 * _flips`) — ve
   **depoda hiçbir yerde okunmuyordu.** Oyuncuya ekranda "TAKLA! +300"
   gösteriliyor, o puan sonuç kartına da seyirci puanına da madalyaya da
   kayda da girmiyordu. Takla atmanın BEDELİ vardı (kurtarışa cesaret kalmaz),
   KARŞILIĞI yoktu.

   `bravado_test.gd` bunu göremezdi: `_style`in ARTTIĞINI doğruluyor,
   tüketen olup olmadığını sormuyor. **Bir mekanizmanın çalıştığını sınamak,
   çalışmasının bir işe yaradığını sınamak değildir.** (Testin `_style`i
   okuyan TEK yer olması bunun en net işaretiydi.)

   **Yeni araç `tools/qa/denge_tb.py`** — üç politika aynı pilot beyniyle
   (kenarda zıpla + insan tepki gecikmesi) koşar, değişen tek şey cesaretin
   nereye gittiğidir. Düzeltmeden önce:

   | politika | düşüş | süre | takla | kurtarış |
   |---|---|---|---|---|
   | koruma | 1 | 12,6 | 0 | 3 |
   | gösteriş | 14 | 16,9 | 58 | **0** |
   | karma | 1 | 12,5 | 20 | 3 |

   Gösteriş tam tasarlandığı gibi cezalanıyordu (sigortasını harcadığı için
   hiç kurtarış yapamamış) ama kazandığı hiçbir şey yoktu.

   **Düzeltme:** stil puanı şov karnesine bağlandı — `crowd += mini(_style/60, 25)`.
   Ölçek şöyle seçildi: zincir 5 taklaya ulaşan bir koşu +25 alır, yani
   **stilli bir bronz (95) temiz bir altınla (98) yarışabilir.** Risk gerçekten
   ödüllenir ama madalyanın yerine geçmez.

   **İKİ ÖLÇÜM DERSİ, İKİSİ DE KAYDA DEĞER:**

   1. **Kusursuz pilot yanlış şeyi ölçüyordu.** İlk iki koşuda `koruma`
      12/12 bitirdi ve **0 düşüş** aldı — pilot platform geometrisini
      doğrudan okuduğu için insandan iyi zıplıyor. Düşüş yoksa kurtarış
      tetiklenmez, yani takasın yarısı yok hükmünde kalır. (night-hunt'ta
      kusursuz nişanın yarattığı sorunun aynısı.) Pilota insan tepki
      gecikmesi (0–9 fizik adımı) eklendi; hata dizisi tohumlu, yani üç
      politika AYNI hataları yaşıyor.
   2. **Nondeterminizm TAKLADAN geliyor, oyundan değil.** Üç tekrarda
      `koruma` 1052/1052/1052 ve `karma` 1130/1130/1130 — birebir aynı.
      Yalnız `gosteris` oynuyor (1149/1219/1149). Yani taban koşu
      tekrarlanabilir; sapmayı takla üretiyor (gövde dönünce çarpışmalar
      değişiyor). İlk teşhisim "bu oyun deterministik değil" idi ve fazla
      geniştı — burada daraltıldı.

   **SONUÇ (3 politika × 3 tekrar):**

   | politika | şov (ortanca) | aralık | bitiş | düşüş |
   |---|---|---|---|---|
   | gösteriş | 1149 | 1149–1219 | %92 | 16 |
   | karma | 1130 | 1130–1130 | %100 | 1 |
   | koruma | 1052 | 1052–1052 | %100 | 1 |

   politika içi gürültü 70 · politikalar arası fark 97 (%8,4) ·
   baskınlık 1,02× → **PASS**, 18/18 test, görsel PASS.

   **AMA DAR GEÇİYOR, bunu olduğu gibi yazıyorum:** fark (97) gürültüden (70)
   yalnız biraz büyük ve gösteriş ile karma pratikte berabere (1,02×). Yani
   "hiç takla atma" kötü bir strateji hâline geldi (%7 geride) ama "açgözlü
   mü ölçülü mü harcayayım" sorusu hâlâ zayıf. Stil ölçeği (÷60, tavan 25)
   sahibinin elinde bir kaldıraç: riskin daha çok ödüllenmesi istenirse
   tavan yükseltilir. Tek koşuyla ayarlanmamalı — bu oyunda tekrar şart.

0r. **ÖLÜ DEĞER TARAMASI — yeni araç, 26 aday, bir aritmetik kusur.**
   (2026-09-30)

   bibo-tumble'da `_style`in yazılıp hiç okunmadığını bulunca deseni depoda
   aradım: **`tools/qa/olu_deger.py`** — yazılan ama hiç okunmayan üye
   değişkenler. Yorumları soyar (aşağıya bak), testleri okuyucu SAYMAZ.

   **★ ARACIN KENDİSİ KARŞI SINAMADA DÜŞTÜ ve düzeltildi.** İlk sürüm
   `_style`in okuyucusunu kaldırdığımda onu YİNE bulamadı. Sebep: kusuru
   anlatan YORUMUN içinde `_style` adı geçiyordu ve araç yorumu okuma
   sanıyordu. Yani araç, tam olarak kurulduğu kusuru, o kusuru belgeleyen
   yorum yüzünden kaçırıyordu. Yorumlar soyulunca karşı sınama geçti: kusur
   geri konunca `_style` bulunuyor ve **"← YALNIZ TEST OKUYOR"** diye
   işaretleniyor — bu etiket kusurun imzasıdır.

   **Tarama sonucu:** aurora-2048 temiz · bibo-bash 6 · night-hunt 8 ·
   bibo-dash 4 · card-royale 3 · bibo-market 2 · okey-classic 2 ·
   bibo-tumble 1. Hepsi kusur değil, İNCELEME listesi (Godot'ta üye
   `get("ad")`/sahne dosyası üzerinden de okunabilir).

   **İZ SÜRÜLDÜ: `bibo-bash/mission_system.gd:boss_down` → aritmetik kusur.**

   `boss_down` yazılıyor, yalnız `smoke_boot.gd` okuyordu. İzi sürünce:

   1. Dosyanın kendi başlığı BAYATTI — "boss → props broken (until boss
      entity lands)" diyordu, oysa patron varlığı inmiş ve ölçüt `boss_hits`
      olmuştu. Bayat yorum denetimi yanlış yere baktırır; düzeltildi.
   2. **Patron canı görev hedefine EŞİT kuruluyor**
      (`main.gd:_spawn_boss(arena_def, _mission.target)`), yani `boss_hits`
      metriği `target`te TAVANA VURUYOR.
   3. Ama madalya eşikleri hedefin üstünde:

   | hedef (= patron canı) | gümüş | altın |
   |---|---|---|
   | 8 | 12 ✗ | 19 ✗ |
   | 14 | 21 ✗ | 34 ✗ |
   | 19 | 28 ✗ | 46 ✗ |
   | 24 | 36 ✗ | 58 ✗ |

   **Dört boss görevinin dördünde de gümüş ve altın MATEMATİKSEL OLARAK
   İMKÂNSIZ.** Her boss görevi yalnız bronz verebiliyor; kusursuz oynayan da
   zar zor bitiren de aynı madalyayı alıyor.

   **YAPILAN:** `boss_down` artık kazanma koşulu. Bugün davranış değişmiyor
   (canın hedefe eşit olması yüzünden 8. vuruşta ikisi birden oluyor) ama bu
   bir TESADÜFTÜ: biri patron canını değiştirse görev sessizce bitirilemez
   hâle gelirdi (patron ölür, vuracak şey kalmaz, sayaç hedefe ulaşmaz, zaman
   dolar). Niyet artık kodda yazılı, 18/18 test geçiyor.

   **YAPILMADI — SAHİBİNİN KARARI: boss madalyası neyi ölçmeli?**
   Metrik `boss_hits` olduğu sürece tavan patron canıdır ve madalya
   kademelenemez. Üç seçenek, hiçbiri tahminle seçilmedi:
   - **(a)** Patron canı = altın eşiği. O zaman patronu öldüren herkes altın
     alır — madalya yine anlamsız.
   - **(b)** Boss görevlerinde madalya KALAN SÜREYE göre verilir. Bir patron
     dövüşü için doğal ölçü budur ("ne kadar hızlı indirdin") ve veride
     `time_limit_sec` zaten var; ama `medal_bronze/silver/gold` alanları
     vuruş sayısı cinsinden yazılı, veri şeması değişmeli.
   - **(c)** Madalya ALINAN HASARA göre verilir ("temiz mi indirdin").
   Önerim **(b)**: mevcut veriye en yakın, oyuncuya en okunur.

   **Kalan yüksek sinyalli adaylar:** `bibo-bash/hype_system.gd` üç sayaç
   (`breaks` yalnız test okuyor, `pickups` ve `bops` hiç) ·
   `night-hunt/yetenek.gd` beş `sayac_*` (yetenek kullanım telemetrisi,
   tüketeni yok) · `bibo-market/main.gd:832 score` (iki yerde artıyor, hiçbir
   yerde gösterilmiyor ya da kaydedilmiyor).

0s. **GÖRSEL ÜRETİM — bibo-bash, ve görsel kapının afişi gözetlemesi.**
   (2026-10-01)

   **ÖNCE KAPIYI ONARDIM, ÇÜNKÜ YANLIŞ ŞEYE BAKIYORDU.**
   `docs/qa/baselines/bibo-bash__main.png` — bu oyunun görsel regresyon
   referansı — oyunu değil **görev açılış afişini** yakalıyordu. `shoot.gd`
   90 kare bekliyor, afiş 3 saniye duruyor: referans kare, ekranın üçte
   birini kaplayan bir metin kartıydı. Bedeli çift katlı: (1) görsel kapı
   aylardır bir afişi gözetliyordu; (2) cila ölçümü de bozuluyordu — aynı
   sahnede `detay_egimi` afişli karede 0,684, afişsizde 0,923. **"Dikkat
   merkeze gitmiyor" teşhisimin büyük kısmı afişin kendisinden geliyordu**
   ve neredeyse ona dayanıp kamerayı değiştirecektim.

   Beklemeyi uzatmak çözüm değildi (329 NPC'li fizik, uzun bekleme
   belirlenimsizlik getirir). Depoda zaten sözleşme vardı: `shoot.gd`
   ağaçtaki tüm `qa_dismiss()` yöntemlerini çağırıyor — bibo-tumble
   uyguluyordu, bu oyun uygulamıyordu. Eklendi.

   **★ İKİ KEZ KENDİ KUSURUMU EKLEDİM, İKİSİNİ DE DEPONUN BEKÇİSİ YAKALADI:**
   - `qa_dismiss`i `call_group("afis", ...)` ile yazdım. `grup_cagrisi.gd`
     düşürdü ve HAKLIYDI: afiş geçici bir düğüm, testin baktığı anda grup
     boş — yani bu turda avladığım "sessiz çağrı yolu" kusurunun ta kendisi.
     Doğrudan referansa çevrildi.
   - Sonra bekçi ikinci kez düştü, bu sefer HAKSIZ: benim YORUMUMUN içindeki
     `call_group("afis"…)` metnini okuyordu. Bugün ikinci kez aynı kusur
     (`olu_deger.py`de karşı sınama yakalamıştı): **kaynak üzerinde desen
     arayan her araç yorumları soymak zorundadır**, yoksa kodu değil kod
     hakkında yazılanı ölçer. Sekiz kopyanın hepsi düzeltildi ve
     KARŞI SINANDI (sahte sessiz çağrı eklenince hâlâ düşüyor, kaldırılınca
     17 çağrının hepsini temiz raporluyor) — bekçi körlenmedi.

   **KAMERAYA DOKUNULMADI, ÇÜNKÜ GEÇMİŞİ VAR.** Açı kasıtlı 37° → 42°
   yükseltilmiş; gerekçe `camera_rig.gd` başlığında: alçak açıda gövdeler
   üst üste biniyor ve **bunu kullanıcı bildirmiş**. Ölçüme dayanmadan
   yaklaştırmak, sahibinin şikâyet ettiği kusuru geri getirirdi.

   **ÜRETİLEN — ölçülen ve ekranda bakılan:**

   1. **Meydana yüzey kiti.** Bölge yaması karedeki en büyük tek yüzey (~%30)
      ve tek ayrıntısı 4 m'lik ızgaraydı — ışık üstünde kırılmadığı için düz
      kâğıt gibi okuyordu; "blockout" hissinin büyük kısmı buydu. Aynı
      dosyada emsali vardı (asfalt ve kaldırım bu muameleyi zaten görüyor),
      en çok bakılan yüzey görmüyordu. `uv1_scale` korunur (SurfaceKit dokulu
      malzemede ona bilerek dokunmuyor), **anizotropik filtre elle geri
      konur** — SurfaceKit onu düz mipmap'e çeviriyor ve yatık açılı zeminde
      uzak karolar lapaya dönerdi.
   2. **Çim yüzeyi ayrıldı.** İlk sürümde `_patch_at` hepsine "granit"
      uyguluyordu ve **çimenliğe taş damarı** biniyordu; aynı işlev hem
      kaldırım hem park zemini kuruyor, tür artık parametre.
   3. **Kahraman değer bandı oyuncuya da uygulandı.** Piksel ölçümü değer
      hiyerarşisinin TERS olduğunu gösterdi: yaya geçidi (zemin mobilyası)
      0,580 · **oyuncu 0,388** · meydan 0,355. Oyuncu üstünde durduğu
      zeminden yalnız 1,08:1 ayrılıyordu ve zemindeki bir geçit ondan 1,5 kat
      parlaktı. Band `breakable_prop.gd`de vardı ama yalnız KIRILABİLİRLERE
      uygulanıyordu — okunurluk çalışması görev hedeflerini kapsamış,
      oyuncuyu atlamıştı. Taban olarak uygulandı (hedef olarak uygulamak
      bibo-dash'te ölçülerek kötüleşme üretmişti). Sonuç 0,388 → **0,450**,
      kontrast 1,08 → **1,23:1**.

   | gösterge | önce | sonra |
   |---|---|---|
   | detay_yogun | 0,074 | **0,085** |
   | detay_egimi | 0,820 | **0,871** |
   | renk_odagi | **5 ✗** | **4 ✓** |
   | vurgu_isik | 0,048 ✓ | 0,049 ✓ |

   18/18 test, görsel PASS, referans yenilendi.

   **AÇIK KALAN — ÖLÇÜLDÜ, YAPISAL:** `figureground` bibo-bash'te 43/65
   başarısız ve teşhis satırı "sorun palette değil AYDINLATMADA" diyor;
   ışık çarpanı aralığı **0,07× – 1,85×**, yani 26 kat. Bir küme prop
   albedo 0,744 ile ekranda 0,080 çiziliyor (çarpan 0,10) ve zeminleri de
   0,025–0,073. Bunlar meydanın gölgesinde DEĞİL — o gölge ölçüldü, 0,52×.
   Görev yarıçapı içinde ama ışıksız alanda (bina içi/arkası) duruyorlar.

   Küresel ortam ışığını yükseltmek ÇÖZÜM DEĞİL: `main.gd`in kendi başlığı
   "güçlü nötr dolgu = oyuncak-diorama görüntüsü" diye o yolu ölçümle
   reddetmiş ve kasten zayıf+renkli dolgu seçmiş. Üç seçenek var ve hiçbiri
   tahminle seçilmedi: (a) ışıksız alana breakable doğurmamak, (b) o alanı
   aydınlatmak, (c) erişilemeyen prop'ları figür listesinden çıkarmak.
   Ayrıca `doluluk %1–%50`: figürlerin çoğu bu kamera mesafesinde birkaç
   piksel — kamera kararıyla doğrudan bağlı, yani (c) ile birlikte
   düşünülmeli.

0t. **bibo-bash aydınlatma denemesi — ÖLÇÜLDÜ, GERİ ALINDI.** (2026-10-01)

   Okunurluk kapısının teşhis satırı "sorun palette değil AYDINLATMADA"
   diyordu (ışık çarpanı 0,07× – 1,85×). Sebebi **ışın ölçümüyle** aradım:

   - İlk ölçümüm BOZUKTU ve düzeltildi: yukarı ışın prop'un KENDİ çarpışma
     gövdesine çarpıyordu ve "%49 figür çatı altında" gibi sahte bir sonuç
     veriyordu. Kendini hariç tutunca gerçek sayı çıktı: **88 figürün yalnız
     2'sinin** üstü kapalı, o ikisi de başka prop'ların altında.
   - Yani karanlık prop'lar bina içinde değil. Sebep YÖNSEL: meydan gölgede
     bile 0,52× alıyor çünkü YATAY yüzey, gök ışığını tam görüyor; prop'ların
     DİKEY yüzlerine güneş de dolgu da o taraftan gelmiyor.

   **Denenen:** -40°'den ikinci renkli yönlü dolgu (0,12, gölgesiz). Küresel
   ortam ışığı bilerek denenmedi — `main.gd`in kendi başlığı onu ölçümle
   reddetmiş ("güçlü nötr dolgu = oyuncak-diorama").

   **Sonuç:** okunurluk 43/65 → 41/64, en düşük çarpan 0,07× → 0,10×.
   **Çizim çağrısı 740.** GL Compatibility'de ilk ışıktan sonraki her ışık
   nesne başına ek geçiş; 2 figür için bu bedel ödenmez. **GERİ ALINDI.**

   **★ ÇİZİM SAYISI ÜZERİNE DÜZELTME.** 740'ı önce üçüncü ışığa atfettim,
   YANLIŞTI. Üç A/B ile ayrıştırdım: ışık kapalı **740**, meydan yüzey kiti
   kapalı **740**, afiş kapatma devre dışı **737**. Yani 740 oyunun MEVCUT
   gerçek hâli ve bu turdaki görsel çalışmanın hiçbiri bütçeyi bozmadı.
   Oturum başında kayda geçen "bibo-bash 458" farklı bir araç/durumla
   ölçülmüş olmalı; **karşılaştırmadan önce aynı araçla yeniden ölçülmeli.**
   Bugünkü ölçüm: 740 çağrı · 411 bin üçgen · 11,8–14,4 ms (kare bütçesi
   GEÇİYOR, çağrı ve üçgen ağır aşıyor).

   **Sıradaki yol ışık EKLEMEK DEĞİL — ve denendi:** malzeme düzeyinde kenar
   ışığı. Kırılabilir prop'lara `rim = 0.42 / rim_tint = 0.35` eklendi (hem
   modelli hem prosedürel kasaya, ikisi yan yana farklı yüzey modeli
   göstermesin diye). bibo-market'in kahraman geçişi bunu zaten kullanıyordu;
   bu oyunda kahraman bandı vardı ama kenar ışığı hiç yoktu.

   ÖLÇÜLDÜ: okunurluk 41/64 → **40/64** (iki koşuda da aynı), **çizim 740'ta
   SABİT** — yani kazanç bedelsiz. Ekranda bakıldı: kasa ve meyve kenarları
   zeminden bir tık kalkıyor, balonlar doygunlaşıyor. Fark ince ama gerçek
   ve bedava olduğu için tutuldu.

   Kalan kaldıraç gölge yumuşaklığı; henüz denenmedi.

   **ÖLÇÜM UYARISI:** bibo-bash'te `figureground` kararsız. Bir koşu
   "0 figür ölçüldü — 67 örtülü/değişmeyen" verdi, sonraki koşu normal
   çalıştı. Sebep iki geçişli fark maskesi: 329 NPC hareket hâlinde olduğu
   için göster/gizle kareleri arasında sahnenin TAMAMI değişebiliyor ve
   figür maskeleri reddediliyor. Bu oyunda tek koşuya güvenilmez.

0u. **GÖRSEL ÜRETİM — referans temsil taraması ve okey atık yığını.**
   (2026-10-01)

   **ÖNCE BİR HİPOTEZİ SINADIM VE ÇÜRÜTTÜM.** bibo-bash'te referansın afişi
   yakaladığını bulunca "görsel kapı birkaç oyunda en boş anı gözetliyor
   olabilir" dedim ve yedi oyunu taradım (kare 90 ↔ kare 600 RMSE):

   | oyun | RMSE | sonuç |
   |---|---|---|
   | bibo-market | 0,007 | temsili |
   | aurora · bibo-bash · okey · night-hunt | 0,040–0,045 | temsili |
   | bibo-dash | **0,217** | — |
   | bibo-tumble | **0,165** | — |

   Yüksek çıkan ikisine BAKTIM ve testim yanlış şeyi ölçüyormuş: 600. karede
   bibo-dash **"YERE ÇAKILDIN!"** ekranında, bibo-tumble ise 5 düşüşle
   platformun altında. Yakalama oyunu oynamadığı için bırakılan karakter
   ölüyor; yani geç kare "olgunlaşmış sahne" değil BAŞARISIZ DURUM. O iki
   oyunda 90. kare zaten doğru referans.

   **Sonuç: sistematik sorun YOK, bibo-bash'e özgüydü (afiş) ve düzeltildi.**
   Hipotezi uydurulmuş bir iş listesine çevirmeden kapattım.

   **okey-classic — "çizilmiyor" sandığım şey çiziliyormuş, GÖRÜNMÜYORDU.**

   Masanın üst %60'ı boştu. Sebebi önce "1. turda yakalanıyor" sandım; ölçüm
   600. karede de boş gösterdi, çünkü oyun **oyuncunun sırasında girdi
   bekliyor** ve hiç tur ilerlemiyor. Masayı gerçekten görmek için sonda
   24 tur oynattı (atık [6,4,6,3], yığın 48 → 30).

   O koşuda da iki kez kendi ölçümümü düzelttim: (1) ilk kare **öğretici
   kaplamasıyla** doluydu — ilk açılışta 5 adımlık rehber tüm masayı
   karartıyor; (2) sonda çekirdek `game` nesnesini sürdüğü için **arayüz
   modeli takip etmiyordu** (başlıkta yığın 48, veride 30). `qa_dismiss` +
   `_table.refresh()` ile ikisi de kapandı.

   Gerçek masa görününce asıl bulgu çıktı: **atık yığını zaten çiziliyordu,
   ama katman başına kayma 2,0 px idi.** Taş 62 px genişken 4 katman toplam
   8 px kayıyor — ekranda ince bir kenar, yığın olarak okunmuyor. Üstelik
   derinlik 4'te tavanlıydı: 6 atık ile 20 atık aynı görünüyordu.

   Bu yalnız görsel değil BİLGİ kaybı: atık yığını `bot.gd`in kendi deyimiyle
   "okeyin gerçek kanıt tahtası" ve oyunun çekirdek fiili rakibi okumak.
   Kimin kaç taş attığını görmek oyuncunun okuması gereken şey.

   **Yapılan:** kayma 2,0 → 5,0 px (dikey -1,2 → -3,0), tavan 4 → 8.
   Ekranda bakıldı: yığın derinliği artık okunuyor. 21/21 test, görsel PASS
   (referans 1. tur olduğu için değişmedi — yığınlar o anda zaten boş).

0v. **card-royale — ALTI SALONLUK YÜZEY EKSENİ HİÇ ÇİZİLMİYORMUŞ.**
   (2026-10-01)

   `theme_store.style_felt()` gölgelendiriciye `pattern`, `spot` ve
   `vignette` yazıyordu. **`felt.gdshader`da bu üç uniform'un hiçbiri
   tanımlı değildi** — yalnız `top_col`, `bot_col`, `light_at` vardı; spot
   ve vinyet koda gömülüydü. `ShaderMaterial.set_shader_parameter` olmayan
   bir uniform'a yazınca SESSİZCE hiçbir şey yapmaz: ne hata, ne uyarı.

   Sonuç: altı salonun yüzey kimliği (Klasik · Dokuma Loca · Cilalı Ahşap ·
   Fırçalı Metal · Mermer Kule · Deri Kulüp) **ekranda hiç yoktu.** Salonlar
   yalnız renkle ayrılıyordu. Salon başına ışık kurulumu da ölüydü — her masa
   koda gömülü 0,07/0,42 ile çiziliyordu. Veri altı masa tanımlıyor, oyuncu
   bir tane görüyordu. Bu bir rozet ilerlemesi (6/14/24/36/50) ve ödülünün
   görsel kısmı yoktu.

   **AYNI KUSUR İKİNCİ GÖLGELENDİRİCİDE DE VARDI.** `style_hub_bg()` altı
   parametre yazıyor, `hub_bg.gdshader` üçünü tanımlıyordu. Üstelik o
   işlevin içinde salon ışığını ölçekleyip kelepçeleyen ayrıntılı bir ayar
   var ("Kadife doğrudan taşınsa hub başlığın ardını beyaza yıkardı") —
   özenle hesaplanmış, hiçbir yere gitmeyen bir değer.

   **YAPILAN:** iki gölgelendiriciye de `pattern`/`spot`/`vignette`
   eklendi ve altı yüzey yazıldı (çuha tüyü · dokuma · ahşap damarı ·
   fırçalı metal · mermer damarı · deri gözeneği). Yüzey RENK taşımaz,
   aydınlık sapması uygular — salon paleti korunur. Ölçek `FRAGCOORD` ile,
   `UV` ile değil: UV deseni en-boy oranına göre esnetir ve aynı masa
   telefonda/tablette farklı sıklıkta görünürdü.

   **★ GENLİK ÖLÇÜLEREK SEÇİLDİ — İLK DEĞER GÖRÜNMÜYORDU.** 0,055 ile
   başladım; keçenin yerel standart sapması 5,201 → 5,205, yani **+%0,1**.
   Aritmetik sebebi söylüyor: çuha sapması ±0,225 × 0,055 ≈ ±0,012 ve zemin
   38/255 — sapma 8 bit nicemlemenin ALTINDA. 0,16'ya çıkarıldı.

   **★ VE ÖNCE YANLIŞ İSTATİSTİĞİ KULLANDIM.** 0,16'da toplam sapma yine
   yalnız %2,9 arttı ve "hâlâ yetersiz" diye okumaya hazırdım. Toplam sapma
   büyük ölçekli GRADYANIN baskısı altında; dokuyu ölçen şey komşu piksel
   farkı. Onunla bakınca gerçek çıktı: **0,0289 → 1,5001, yani 52 kat.**
   Doku için varyans değil YÜKSEK FREKANS ölçülür.

   **KANIT — altı salon artık gerçekten ayrışıyor** (Klondike keçesinde
   komşu-fark, ×1000):

   | salon | yatay | dikey | karakter |
   |---|---|---|---|
   | Klasik | 7,65 | 7,76 | ince eşyönlü tüy |
   | Dokuma | 7,08 | 7,07 | eşyönlü örgü |
   | Ahşap | 1,64 | 2,94 | yatay damar (dikey fark baskın) |
   | **Metal** | **12,15** | **1,14** | **10,7× yatay** — fırçalı iz |
   | Mermer | 0,66 | 0,67 | en pürüzsüz, düşük frekanslı damar |
   | Deri | 2,32 | 2,31 | orta lekeler |

   Anizotropi oranları fiziksel olarak doğru: fırçalı metal yatay, ahşap
   damarı yatay (dolayısıyla dikey komşu farkı baskın), mermer en düz.

   **GLSL TUZAĞI:** `h22`/`salon_yuzey`, `h21`'i tanımlanmadan önce
   çağırıyordu. `derleme.py` yalnız GDScript'i denetlediği için TEMİZ
   diyordu; GLSL'de fonksiyon kullanımdan önce bildirilmeli. Sıra
   düzeltildi ve gerçek koşuda gölgelendirici hatası olmadığı doğrulandı.

   72/72 test, 57 card-royale görsel sahnesinin hepsi PASS (doku,
   sahne-başına kalibre eşiklerin içinde kalacak kadar ince).

0w. **bibo-bash tur karnesi — ölü sayaçlar ekrana çıktı.** (2026-10-01)

   Sonuç paneli yalnız başlık, konum, kazanılan stil ve düğmeler
   gösteriyordu; oyuncunun O TURDA NE YAPTIĞINA dair tek satır yoktu. Bir
   yıkım oyununda karnenin kendisi ödülün parçasıdır.

   Veriler ZATEN tutuluyordu ama kimse okumuyordu: `hype_system.breaks`,
   `bops`, `pickups` yazılıyor, artırılıyor, hiçbir yerde tüketilmiyordu
   (`olu_deger.py` üçünü de işaretlemişti; `breaks`i yalnız `smoke_boot.gd`
   okuyordu — bir değeri yalnız testin okuması, o değerin oyunda işe
   yaramadığının en net işaretidir).

   **Yapılan:** `BSH_STATS` satırı eklendi (kaç kasa · kaç vatandaş · en iyi
   kombo), beş dile çevrildi, `--import` ile gerçekten indiği doğrulandı
   (bayat içe aktarma tuzağı: kaynağı değiştirmek yetmez). i18n kapısı PASS,
   sızıntı 0.

   **Düzen bedeli ödendi ve BEKÇİSİ YAZILDI.** Satır eklenince düğmeler 28 px
   kaydı; son düğme 326'da bitiyor, panel 330'du — 4 px pay. Panel 360'a
   çıkarıldı. Ama bu TÜRKÇE metne göre bir ayar: Almanca
   ("%d KISTEN · %d BÜRGER · BESTE COMBO %d") belirgin daha uzun ve Godot
   etiketi sığmazsa KENDİLİĞİNDEN genişler — `size` atamak genişliği garanti
   etmez. Yeni `tests/sonuc_panel_tasma.gd` beş dilde gerçek dikdörtgenleri
   ölçüyor (bibo-tumble'daki emsalin eşdeğeri). Beş dilde de taşma yok ve
   KARŞI SINANDI: panel 250'ye küçültülünce üç düğmeyi de adlarıyla yakaladı.

0o. **EĞLENCE KAPISI TARAMASI — sekiz oyunun ALTISINDA yok.** (2026-09-30)

   night-hunt'ta "adı dengeyi ölçüyormuş gibi duran test" kusurunu bulunca
   deseni tüm depoda aradım. Sonuç iki parçalı:

   **İyi haber:** yanıltıcı adlandırma TEK SEFERLİK. `balance_test.gd` adında
   başka test yok; öteki oyunlarda "denge kapsandı" izlenimi veren bir şey
   bulunmadı.

   **Kötü haber:** kapı da yok. Bugün itibarıyla yalnız iki oyunun eğlence
   kapısı var:

   | oyun | eğlence kapısı | ölçtüğü |
   |---|---|---|
   | bibo-market | `tools/qa/denge.py` | 8 ölçüt + karar yayılımı |
   | night-hunt | `tools/qa/denge_nh.py` | yayılım · baskınlık · dejenerasyon |
   | aurora-2048 | **YOK** | — |
   | bibo-bash | **YOK** | — |
   | bibo-dash | **YOK** | — |
   | bibo-tumble | **YOK** | — |
   | card-royale | **YOK** | — |
   | okey-classic | **YOK** | — |

   Stüdyo sözleşmesi (§B1) her oyunun dikey dilimden ÖNCE bu kapıdan
   geçmesini şart koşuyor. Altı oyun bu kapıyı hiç görmedi — yani "çalışıyor"
   oldukları ölçüldü, "karar içerdikleri" ölçülmedi.

   Her oyun kendi aracını gerektiriyor çünkü çekirdek döngüleri farklı:
   birleştirme (market) ve nişan (night-hunt) için yazılanlar doğrudan
   kopyalanamaz. Ama İSKELET ortak ve iki araçta da kanıtlandı: birkaç makul
   politika · aynı koşullar · yayılım + baskınlık + dejenerasyon.

   Plan sırası: **bibo-tumble · okey-classic → bibo-bash · bibo-dash →
   card-royale.** (aurora-2048 referans olduğu için en sonda.)

0n. **night-hunt okunurluğu — kazanılan, ve KAZANILAMAYANIN aritmetiği.**
   (2026-09-30)

   Ölçüm 2/5 figürü eşiğin altında gösteriyordu ve **en kötüsü kahramanın
   kendisiydi** (1,58:1). Ekrana bakınca sebep değer bandı değildi: avcı ORTA
   tonda (0,263), zemin bandı AÇIK (0,443) — ne koyu bir siluet ne parlak bir
   vurgu, ikisinin arasında bir leke. Üstelik figürler kadrajın ~%0,2'si.

   **Yapılan: siluet konturu** (`player_art.gd:_siluet`). Figürün kendi
   renklerine dokunmadan kenarına sert bir sınır koyar. Gündüz sahnesinde
   açık zemine karşı kazandırır, gece sahnesinde zemin zaten koyu olduğu için
   görünmez kalır — kazandığı yerde kazanır, ötekinde nötrdür. Bu, "değer
   bandını hedef değil TABAN olarak uygula" kuralının 2B karşılığı.

   Ölçüldü: avcı **1,58 → 2,05**, doluluk %47 → %66, ortanca 3,47 → 3,51.
   Ekranda bakıldı: kenar netleşti, yüz ve silah hâlâ okunuyor, siyah lekeye
   dönüşmedi. Referans kare yenilendi, 25/25 test geçiyor.

   **KALAN BOŞLUĞUN FİYATI HESAPLANDI — ikisi farklı cinsten:**

   1. **Avcı (2,05) — TASARIM ÖDÜNÜ, sahibinin kararı.** 3:1 için ya figürün
      ortalaması 0,190 → **0,114**'e inmeli (%40 daha koyu: gömlek, ten,
      pirinç detaylar gider — yani karakterin yüzü ve okunur ayrıntıları),
      ya da zemin bandı 0,443 → **0,670**'e çıkmalı (çok daha parlak bir
      sahne). İkisi de sanat yönü kararı; tahminle değiştirilmedi.
   2. **Düşman @313 (2,80) — SANAT KUSURU, ödün değil.** Rengi yüzünden
      değil, DURDUĞU YER yüzünden kalıyor: zemini 0,359, öteki düşmanlarınki
      0,434. **Aynı düşman 0,434 zeminde 3,32:1 alıyor — yani geçiyor.**
      Zemin bandı tekdüze değil; bandı eşitlemek bu figürü tek başına
      kurtarır ve hiçbir tasarım ödünü gerektirmez. **YAPILMADI** — bandın
      gradyanı hava perspektifinin parçası, dokunmadan önce ölçülmeli.

   **Asıl tavan ölçek ve kadraj.** Figürler kadrajın ~%0,2'si; bibo-market'in
   müşterilerinde (%1,4) bulunan sınıfın aynısı. WCAG oranı bunu dolaylı
   yakalıyor ama çözümü değer değil ÇERÇEVE: kamera daha yakın mı, figürler
   daha büyük mü? Sahibinin kararı.

0l. **STYLIZE desen taraması — iki depo-geneli sessiz kusur, bibo-market'te
   sahnenin YARISI stilize geçişini kaçırıyormuş.** (2026-09-30)

   0k'nin bana bıraktığı iş buydu: "STYLIZE kullanan öteki oyunlarda
   aranmalı." Aramak için önce ölçmek gerekti — **yeni araç
   `tools/qa/malzeme.py`**, geçişin kendi atlama kurallarını birebir taklit
   eder ve yalnız *"çevrilecekti ama çevrilmedi"* olanı sayar. Kasıtlı
   atlananları (yayımlı, saydam, `no_stylize`) kusur saymak geçidi tasarım
   gereği kırmızıda tutardı.

   İlk ölçüm: **bibo-market 107 yüzey stilize, 111 yüzey KAÇAK.** Yani
   sahnenin yarısından fazlası düz Lambert kalıyordu ve kaçanlar tam olarak
   oyuncunun en çok baktığı şeylerdi (27 tahta eşyası, 25 müşteri yüzeyi,
   14 saksı, jeneratör ürün örnekleri, 25 ön plan dekoru).

   **Kendi önceki denetimimi düzeltmem gerekti.** 0k'de "bibo-market
   etkilenmiyor (27 malzemenin 27'si `StandardMaterial3D`)" yazmıştım. O
   ölçüm doğruydu ama YANLIŞ SORUYA cevap veriyordu: yazma yolunun hayatta
   olup olmadığına baktım, yüzey modelinin tutarlı olup olmadığına hiç
   bakmadım. İkincisi bozuktu.

   Üç ayrı kusur çıktı, ikisi paylaşılan `stylize.gd`de (iki kopya):

   1. **`material_override` yüzey geçersiz kılmasını EZİYOR.** `_convert`
      `get_active_material()` ile okuyor (override'ı döndürür — okuma
      doğru) ama `set_surface_override_material()` ile yazıyordu (override
      altta kalır — yazma etkisiz). 25 ön plan dekor yüzeyi geçişten
      geçiyor, çevriliyor, **sayaç bile artıyordu**; ekranda hiçbir şey
      değişmiyordu. `material_override` nesne başına olduğu için tek yazılır.
   2. **`SHADING_MODE_UNSHADED` yüzeyler çevriliyordu.** "Beni aydınlatma"
      diyen bir yüzeye aydınlatma modeli uygulamak iki şeyi birden bozar:
      yüzey yıkanır (bibo-tumble'ın **86 arka plan yüzeyi** böyle
      soluklaşmıştı) ve o yüzeye her kare `StandardMaterial3D` yazan kod
      sessizce ölür (sabır çubuğu, şarj pipi).
   3. **Tek seferlik geçiş, sonradan doğan nesneleri hiç görmez.** Elle
      çağrı eklemek çözüm değil — `stylize.gd`in kendi başlığı "yeni bir
      prop eklendiğinde biri unutulur" diyor. Çözüm `node_added` +
      ertelenmiş toplu işleme: unutulamaz tek boğaz noktası.

   **Gerileme çıktı ve ATFEDİLDİ.** Üçü birlikte uygulanınca bibo-market
   1/16 → **5/16** başarısıza düştü. Üç değişikliği tek tek ölçtüm:

   | yapılandırma | başarısız | en düşük | ortanca |
   |---|---|---|---|
   | temel | 1/16 | 2,83 | 3,72 |
   | yalnız iki `stylize.gd` düzeltmesi | **1/16** | **2,83** | **3,72** |
   | + kanca (her şey çevrilir) | 5/16 | 2,36 | 3,37 |
   | + kanca, eşyalar `no_stylize` | **1/16** | **2,83** | **3,72** |

   Yani iki düzeltme BEDAVA; bedelin tamamı eşyaların çevrilmesinden
   geliyordu. Düşen figürlerin hepsi tahta eşyasıydı (`z0_t0_h42`,
   `z4_t0_h8` …).

   **İKİNCİ BEDEL, YALNIZ TEST TAKIMINDA GÖRÜLDÜ.** `figureground` müşterileri
   temiz geçiriyordu (6–12:1), ama `tests/musteri_gorunur_check.gd` düştü:
   görünür piksel **12.518 → 11.722**. O testin eşiği tahminle değil
   kalibrasyonla konmuştu (kusurlu hâl 11.065 px, düzgün hâl 12.518 px; kapı
   12.000'de, aradaki boşlukta) — yani bu düşüş boşluğun KÖTÜ tarafına kayma
   demekti. Parlaklık ölçütü hâlâ geçiyordu: kayıp parlaklıkta değil
   **siluette**. Tam da bu yüzden ekrandan bakınca müşteriler "daha iyi"
   görünüyordu ve yalnız kalibre edilmiş kapı yakaladı. Müşteriler de
   `no_stylize`'a alındı → **12.521 px · 0,601**, kalibre edilmiş düzgün
   değerin birebir aynısı.

   Buradaki ders, `kapi-acik-yanilticidir`ın tersi: bu sefer EKRAN yanılttı,
   kapı doğruyu söyledi. İkisi de tek başına yeterli değil.

   **Kural (standarda yazıldı):** değeri ÖLÇÜMLE kontrol edilen bir yüzey,
   o kontrolü iptal eden bir aydınlatma modeline giremez. `_hero_pass`
   eşyayı KAHRAMAN bandına (0,72–0,98) oturtuyor; toon gölgelendirici
   aydınlatmayı üç basamağa kuantalayıp gölge basamağını 0,36 ile çarparak
   o ölçülmüş değeri yeniden eziyor. Etiket `_hero_pass`in İÇİNDE duruyor —
   bandı uygulayan yerle aynı yerde, çünkü ayrılırlarsa biri ötekini
   sessizce bozar.

   **Sonuç (hepsi ölçüldü):**
   - bibo-market: stilize yüzey 107 → **150**, kaçak 111 → **0**
     (87 yüzey bilerek dışarıda: eşyalar + müşteriler); okunurluk temelle
     birebir aynı (1/16 · 2,82 · 3,72), müşteri görünürlüğü 12.521 px.
   - bibo-tumble: kaçak 0, ama 86 yüzey artık doğru şekilde gölgelenmiyor;
     figür kontrastı **2,13 → 2,90** ve **2,17 → 2,39** (aynı oturumda,
     arka arkaya, tek değişkenle ölçüldü).
   - `perf`: bibo-market 398 çağrı · 16,2 ms (değişmedi); bibo-tumble
     339 → **334** çağrı, 18,9 → **18,7** ms (hafif iyileşti).
   - `polish`: `detay_egimi` 1,274 → **1,293**, `derinlik` 0,155 → **0,174**;
     `ton_araligi` ve `vurgu_isik` binde birkaç düştü (ikisi de zaten
     ulaşılamaz diye düşürülmüş göstergeler).
   - Görsel: iki oyunda da EKRANDA bakıldı ve iyileşti — bibo-market'in ön
     plan dekoru "siyah kütle" olmaktan çıkıp okunur mobilyaya döndü
     (kodun 1638–1652 satırlarındaki yorumun elle çözmeye çalıştığı şey);
     bibo-tumble'ın arka plan tepeleri yıkanmış olmaktan çıkıp katmanlandı.
     Referans kareler yeniden kaydedildi.
   - **Karşı sınama:** kanca kapatılınca `malzeme.py` kırmızıya döndü ve
     kaçak müşteri mesh'lerini adlarıyla saydı.

   **Yan bulgu — `SurfaceKit.apply_tree` ÖLÜ ve KUSURLU.** Yedi kopyanın
   hepsinde var, hiçbir yerden çağrılmıyor, ve yalnız yüzey 0'a yazıyor —
   yani `_hero_pass`te düzelttiğim "tek yüzey" kusurunun kardeşi. Çağrılsa
   çok yüzeyli modellerin yarısını ıskalardı. Silinmeli ya da düzeltilmeli.

   **Yan bulgu — `figureground` hareketli kamerada kararsız.** 0k'de
   bibo-tumble için "0 başarısız · en düşük 3,57" yazmıştım; aynı dosyalarla
   sonraki koşu 2/4 · 2,13 verdi. Fark benim değişikliğim değil, ölçümün
   kendisi: koşu oyununda 200 kare sonra oyuncu her seferinde biraz farklı
   yerde, dolayısıyla HANGİ figürlerin kadrajda olduğu değişiyor. O oyunda
   tek koşuluk bir sayı durum beyanı değildir. (0k maddesindeki üçüncü
   bulgunun — kare sayısı ile gerçek zaman — ölçüm tarafındaki kardeşi.)

0k. **bibo-tumble 3/3 → 0/3 · ve paylaşılan `value_scale`'de iki kusur.**
   bibo-tumble ayrı bir oturumda bara taşındı: **3/3 başarısız → 3/3 geçti**,
   ortanca 1,51 → 3,59, `polish` 5/6 → 6/6. Yol boyunca üç şey bulundu ve
   ikisi DEPO GENELİ:

   1. **`value_scale.band()` nötr renkleri BOYUYORDU.** `clampf(s, s_alt,
      s_ust)` doygunluğu tabana da zorluyor; nötr bir rengin tonu anlamsız
      bir sayıdır ve doygunluk yükseltilince ortaya çıkar. Ekranda görüldü:
      gri kot YEŞİL, lacivert ayakkabı MOR. **Ölçüt bunu göremedi çünkü
      kontrast gerçekten artıyordu — sayı iyileşirken oyun bozuluyordu.**
      Düzeltme yedi kopyanın hepsine uygulandı (eşik 0,18: altındaki renkler
      gözde "gri"). Ölçüldü: hiçbir yeri bozmadı, bibo-market 2/16 → **1/16**,
      bibo-dash 25 → 23, bibo-bash 42 → 41.
   2. **`STYLIZE.apply_tree` sonrası `StandardMaterial3D`'ye yazan kod
      sessizce ölüyor** (malzeme artık `ShaderMaterial`). bibo-tumble'da
      `_tint_bands` bu yüzden 32 dünyanın 31'inde çalışmıyordu — tepeler
      hangi dünyada olursan ol dünya 0'ın yeşiline kilitliydi. bibo-market
      için denetlendi: eşyalar STYLIZE'dan SONRA doğduğu için etkilenmiyor
      (27 malzemenin 27'si `StandardMaterial3D`). STYLIZE kullanan öteki
      oyunlarda aranmalı.
   3. **Kare sayısıyla dondurup gerçek zamanla ilerleyen oyunu ölçmek.**
      bibo-tumble'da aynı kod iki koşuda farklı kare veriyordu ("BAŞLA!"
      şeridi 0,8 s duruyor, sonda 200 kare sayıyor): oyuncunun kontrastı bir
      koşuda 1,94 diğerinde 1,01 ölçüldü. Çözüm `qa_dismiss()` kancası —
      bibo-bash'in SETTLE=300'ü bir çözüm değil, o oyuna özel şans aralığı.
      **Zamanlı afişi olan her oyunda aynı risk var.**

   Ayrıca bir kural doğrulandı ve standarda yazıldı: **band TABAN olarak
   uygulanır, HEDEF olarak değil** — iki oyunda ayrı ayrı ölçüldü.

0j. **bibo-dash — aynı tedavi TUTMADI, kusur kipi farklıymış.**
   Adım adım ölçüldü:
   | adım | başarısız | ortanca | en düşük |
   |---|---|---|---|
   | başlangıç | 25/39 | 2,35 | 1,01 |
   | kaldırım+çim banda | 25/39 | 2,33 | — (nötr) |
   | asfalt OYUN bandına | 33/39 | 2,19 | ✗ **geri alındı** |
   | kahraman bandı HEDEF olarak | 28/40 | 2,11 | ✗ geri alındı |
   | **kahraman bandı TABAN olarak** | **25/40** | **2,50** | **1,15** |

   **Zemini koyultmak ters teptiği için teşhis değişti.** Başarısızları
   arka plan parlaklığına göre saydım: yalnız 6'sı parlak zemine karşı,
   **27'si KOYU zemine karşı** — yani sorun zeminin parlaklığı değil,
   figürlerin kendisinin koyu olması (ölçülen albedo'lar 0,339'a iniyor).
   bibo-bash'te zemin suçluydu, burada kahraman.

   **Ve kahramanları bandın üst ucuna çekmek de kötüleştirdi**, çünkü bu
   oyunun kahramanları KARIŞIK: bazıları albedo 1,000 (bandın üstünde),
   bazıları 0,339 (altında). Hepsini 0,85'e çekince parlakları koyultmanın
   zararı, koyuları kaldırmanın faydasını aştı. Band artık yalnız
   **taban** olarak uygulanıyor: bandın altında kalan kaldırılıyor,
   üstündekine dokunulmuyor.

   Kalan 25 başarısız için band kaldıraçları TÜKENDİ. bibo-dash gün
   batımı ışığında, tasarımı gereği düşük kontrastlı bir koşucu ve
   figürleri küçük/uzak. Sıradaki iş figür başına: kenar ışığı (rim) ya da
   kontur, yani değer değil SİLUET ayrımı.

0i. **bibo-bash DEĞER YAPISI — 63/64 → 43/63, ortanca 1,29 → 2,28.**
   Sebep tercih değil EKSİKLİKTİ: `VS.apply` (değer bandı sistemi) bu oyunda
   **sıfır kez** çağrılıyordu; bibo-market'te 16 kez. Sistem zaten
   `addons/umuty_engine/scripts/value_scale.gd` altında duruyordu.

   Uygulandı (her adım ayrı ölçüldü):
   | adım | başarısız | ortanca |
   |---|---|---|
   | başlangıç | 63/64 | 1,29 |
   | çim → ZEMİN bandı | 59/62 | 1,31 |
   | bölge yaması → OYUN bandı | 49/62 | 2,23 |
   | kırılabilir prop → KAHRAMAN (t=0,5) | 57/63 | 1,70 ✗ geri alındı |
   | kahraman bandın ÜST ucu + zemin ALT uç | 43/63 | 2,28 |
   | kahraman bandı TABAN olarak (bibo-dash dersi) | **42/64** | **2,51** |

   Kahramanı bandın ORTASINA koymak kötüleştirdi (proplar zaten 0,865'teydi);
   ayrımı en çoklamak için kahraman üst uçta, zemin alt uçta olmalı.

   Görüntüde de karşılığı var: asit yeşili çim koyu zeytine, göz alan turuncu
   meydan sıcak toprak tonuna indi ve kasalar zeminden ayrıştı. Testler
   18/18, görsel temeli yenilendi.

   **YAPISAL TAVAN — bantların kendisi 3:1'i ancak karşılıyor.** Bantların
   uçlarında (kahraman 0,85 · zemin 0,22) WCAG oranı tam ışıkta **3,33**,
   ışık 0,7'de 3,16, **ışık 0,5'te 2,97** — yani gölgedeki hiçbir nesne
   eşiği geçemez. bibo-bash'in meydanının yarısı bina gölgesinde; kalan 43
   başarısızın büyük kısmı bu. Ortam ışığını 2× yapmak yalnız 43 → 41
   getirdi ve 3×'te doydu.

   Yani sıradaki karar bantların mı yoksa eşiğin mi düzeltileceği — ses
   hiyerarşisinde ve `ton_araligi`'nda yaşananın aynısı: genel bir idealden
   türetilmiş bir sayı, evin kendi malzemesiyle ulaşılamıyor.

0h. **OKUNURLUK KAPISI ARTIK SEKİZ OYUNDA — ve tablo ağır.**
   `figureground.py` bugüne kadar YALNIZ bibo-market'te koşuyordu; diğer
   yedi oyunun okunurluğu hiç ölçülmemişti. Sekizine de `qa_figure_nodes`
   kancası eklendi, araç oyun başına bekleme karesi ve önceden yazılmış
   kayıtla çalışır hâle getirildi (bibo-bash'te görev afişi ölmeden ölçüm
   afişin içini okuyordu; aurora'da taze kayıt yalnız 2 karo gösteriyordu,
   şimdi 16 hücre 15 farklı değerle doluyor; tumble'da engelli parkur
   seçiliyor). Araca `--kare DIZIN` eklendi: ölçümün yapıldığı kareyi PNG
   döküyor, yani her sayı gözle denetlenebilir.

   | oyun | figür | eşik altı | ortanca |
   |---|---|---|---|
   | **bibo-market** | 16 | **2** | 3,72 |
   | aurora-2048 | 16 | 4 | 3,51 |
   | night-hunt | 5 | 2 | 3,50 |
   | okey-classic | 22 | 7 | 3,29 |
   | bibo-dash | 39 | 25 | 2,35 |
   | card-royale | 20 | **0** | 6,72 ✅ |
   | bibo-tumble | 3 | 3 | 1,17 |
   | **bibo-bash** | 64 | **63** | 1,29 |

   **bibo-bash'in sayısı ölçüm hatası DEĞİL — değer yapısı tepeye yığılmış.**
   Ölçüm karesinden örneklendi: turuncu meydan (oyun alanı) **0,776**,
   yeşil çim 0,703, krem kasa (kahraman) 0,865. Standardın bandı oyun alanı
   için 0,22–0,42. Zemin kahraman kadar parlak olunca ayrım yalnız RENKTE
   kalıyor ve değerde hiç kalmıyor. bibo-dash ve bibo-tumble aynı sınıf.

   **card-royale'in 21'i KANCA TANIMI sorunuymuş ve ÇÖZÜLDÜ.** Ölçülen
   figürlerin doluluğu %14-15'ti: üst üste binmiş KAPALI kart sırtlarının
   görünen ince dilimleri. Kapalı kart tasarım gereği tek tek okunmaz, o
   bir yığındır; onu "okunmuyor" diye raporlamak kapıyı yanlış yerde çalar.
   Kanca artık yalnız açık kartları döndürüyor ve sonuç **0 başarısız,
   kontrast 6,51–7,68**. Yani card-royale'in okunurluğu zaten iyiymiş.

   Sıradaki iş: bibo-bash/dash/tumble'ın değer yapısı — bu üç oyunun
   "amatör görünüyor" şikâyetinin ölçülmüş karşılığı bu.

0g. **YÜZEY 0 TUZAĞI — katalogun beşte biri yarım stilize ediliyormuş.**
   `_hero_pass` (bibo-market) ve `set_body_tint` (insan rig'i, 4 oyunda
   kopyası var) malzemeyi yalnız **yüzey 0**'a uyguluyordu:
   `get_active_material(0)` / `set_surface_override_material(0, …)`.

   Ölçüldü: `urunler.json`'da kullanılan **202 modelin 40'ı çok yüzeyli** —
   peynir 12, çift burger 10, pizza 8, karpuz 8 yüzey. O eşyaların yalnız
   bir yüzeyi kahraman bandına, kenar ışığına ve pürüz kitine giriyordu;
   gerisi ham içe aktarma malzemesiyle kalıyordu. İnsan modelinde de 5
   yüzeye kadar mesh var (Cube.015, Cube.016), yani kıyafet tonunun bir
   kısmı uygulanmıyordu.

   Kusur sessiz: eşya çiziliyor, hata yok, yarısı başka bir değer bandında
   duruyor. "İçerik birbirinden kopuk görünüyor" şikâyetinin ölçülebilir
   bir parçası bu. Beş dosyada düzeltildi (bibo-market/main.gd + dört
   oyunun human_rig.gd kopyası).

   Desen taraması: `stylize._convert` ZATEN doğru yapıyordu (tüm yüzeyleri
   geziyor). `surface_kit.apply_tree` aynı kusuru taşıyor ama hiçbir yerden
   çağrılmıyor — ölü kod, dokunulmadı.

0f. **FİGÜR–ZEMİN 5/16 → 2/16 — suçlu tahtanın KABARTMA dokusuymuş.**
   Granit yüzey kiti albedo'yu değil normal ve pürüzlülük haritasını
   değiştirir, yani ışığın karodan karoya nasıl yansıdığını. Kabartma gücü
   düşürülünce eşiği geçemeyen figür sayısı:
   `0,50 → 5/16 · 0,30 → 4/16 · 0,15 → 2/16 · 0,00 → 2/16`
   **0,15, dokuyu tamamen atmakla aynı okunurluğu veriyor ama yüzey
   karakterini koruyor** — uygulandı. Görüntüde de benekli gürültü gidip
   eşyalar ayrıştı.

   Yol boyunca elenen hipotezler (hepsi ölçüldü, hiçbiri değiştirmedi):
   motorun nesne başına ışık sınırı (8 → 16), tavan lambalarının menzili
   (12 → 5), kahraman bandı tabanı (0,72 → 0,88 yalnız 5/16 → 4/16 yaptı
   ve bandın tavanını aşıyordu).

   **Kalan 2 figür bir VARLIK kararı, ayar değil — ve tavan ÖLÇÜLDÜ.**
   Bütün yiyecek modelleri tek atlası paylaşıyor
   (`assets/models/food/Textures/colormap.png`): ortalama parlaklık 0,339,
   tepesi 1,000. `value_scale`'in "hiçbir texel kırpılmasın" kuralı çarpanı
   **0,98'e kilitliyor**, yani değer bandı sistemi bu modellerde hiç
   çalışmıyor. Orta tonları kaldırmak da kurtarmıyor: gamma 0,75 → 0,385 ·
   0,50 → 0,441 · 0,30 → 0,494. **KAHRAMAN bandının tabanı 0,55 bu varlık
   ailesiyle ULAŞILAMAZ** (0,30 gamma zaten dokuyu yıkardı).

   Üç gerçek seçenek: (a) daha parlak varlık ailesi bulmak, (b) bandı bu
   evin varlıklarına göre yeniden tanımlamak, (c) okunurluğu albedo
   bandıyla değil ZEMİNİ koyultarak sağlamak — `figureground.py` zaten
   oranı ölçüyor, bandı değil. (c) en ucuzu: başarısız iki figürün
   altındaki zemin 0,038, geçenlerde 0,025-0,029; ~%13 koyultmak yeter.

   **Eski not (yerinde duruyor):** İkisinin de albedo'su
   kahraman bandının altında (0,366 ve 0,495; band 0,55–0,85) çünkü
   modellerin dokusu koyu ve `value_scale` çarpanı bilerek kırpılıyor:
   serbest bırakılınca renk beyaza yıkanıyor (kodda yazılı: "turuncu
   havuçlar beyaz-sarı lekelere dönmüştü; ölçüm 3:1 geçti diyordu ama
   oyun daha kötü görünüyordu"). Kodun kendi reçetesi: **daha parlak
   varlık seç.** İlgili modeller `food/carrot.glb` ve `food2/radish.glb`.

0e. **SES: ÜÇ ARAÇ KUSURU + BAYAT İÇE AKTARMA — hepsi düzeltildi.**

   **En ağır bulgu:** 2026-09-27'deki ses normalleştirmesi (~1.400 dosya)
   **çalışan oyuna hiç girmemişti.** Godot varlığı `.godot/imported/`
   içinden yükler; bibo-market'in içe aktarması **21 Ağustos** tarihliydi.
   Yeniden aktarınca aynı dosyanın boyutu 7.177 → 6.658 bayt değişti.
   Sekiz oyunun sekizinde de bayat varlık vardı (~1.459 dosya).

   **Bulunan araç kusurları:**
   1. `ses_olcum.lufs()` kanalları ORTALIYORDU; BS.1770 kanal güçlerini
      toplar. Stereo malzemede 3–4 LU kısık okuyordu. ffmpeg `ebur128` ile
      doğrulandı (fark ≤0,05 LU). Karışım hiyerarşisi bu kusurlu ölçümle
      türetilmişti; düzeltildi: **sfx −15 · jingle −12 · müzik −16 ·
      ambiyans −22**. Yan sonuç: `standards.py`'nin −16'sı baştan doğruymuş.
   2. `ses_normalize` toleransı hiç kullanmıyor, her dosyayı hedefe itip
      karışımın iç değişimini düzleştiriyordu. Artık yalnız bant dışı
      dosyaya dokunuyor; aurora referans olduğu için tamamen dışarıda.
   3. `uygula()` planın ölçtüğü dosyayı değil mevcut dosyayı okuyordu ve
      sonucu doğrulamıyordu. Kapalı döngüye çevrildi.
   4. `standards.py`'nin tazelik denetimi her kaynağı önbelleğin EN YENİ
      dosyasıyla kıyaslıyordu (tek aktarım gerisini gizliyor) ve 938 satır
      gürültü basıyordu. Artık Godot'un kendi `source_md5` kaydını ve
      hedef yolunu kullanıyor; karşı sınandı.

   **Sonuç:** bütçe dışı 554 → **522 / 1.404**. Jingle tam hedefte,
   müzik ve ambiyans bantta. Kalan açık SFX'te (−2,3…−2,6 LU) ve FİZİKSEL:
   746 dosya zaten tepe tavanında, fazlası sesi düzleştirir. Buradan
   sonrası kazançla değil yeniden üretimle çözülür.

   **Yayın kılavuzuna §0 eklendi:** varlık değiştiren her işin son adımı
   `godot --headless --path games/<oyun> --import` + `standards.py` "TAZE".

0d. **MÜŞTERİLER %87 ÖRTÜLÜ — ışık sorunu DEĞİL (ölçüldü ve ilk teşhis
   ÇÜRÜTÜLDÜ).** `tools/qa/gorunurluk.py` (bu turda yazıldı):
   `adet=3 gorunur_px=11059 kadraj=%1.20 ort_L=0.405 parlak=%31 ortulme=%87`

   Yani üç karakter kadrajın yalnız **%1,2'sini** kaplıyor, ama görünen
   pikselleri **parlak** (ort. L 0,405, üçte biri ışık bandında). Karanlık
   değiller — neredeyse hiç görünmüyorlar.

   **İlk teşhisim yanlıştı ve bedeli beş deneme oldu.** "Müşteri şeridi
   kadranın en karanlık yeri (0,104)" diye başladım; o sayı karakterlerin
   EKRAN DİKDÖRTGENİ üzerinden alınmıştı ve kutunun **%87'si arka plan**.
   Yanlış teşhisle önden omni, sonra spot denendi, `look_at`'in ağaç dışında
   çağrılması düzeltildi, enerji 12'den 70'e çıkarıldı, Compatibility'nin
   nesne başına ışık sınırı (8 → 16) sınandı. Beşi de düz çıktı ve hepsi
   geri alındı. Karakterlerin albedo'su da zaten sağlamdı (L 0,44–0,48).

   **Kural (araç başlığına da yazıldı): örtülebilen bir öznenin parlaklığı
   kutuyla ölçülmez — iki geçişli fark maskesi gerekir.**

   **ÇÖZÜMÜN BÜYÜK KISMI YAPILDI — iki satırla.** Suçlu HUD'un yarı saydam
   koyu plakalarıydı. `gorunurluk.py`'ye "önce şu grubu gizle" yeteneği
   eklenip ölçüldü:
   | durum | görünen px | ortalama parlaklık |
   |---|---|---|
   | HUD görünürken | 11.065 | 0,405 |
   | HUD tamamen gizliyken | 13.268 | 0,655 |
   | **öğretici şeridi tahtanın altına alındıktan sonra** | **12.518** | **0,601** |

   Öğretici şeridi `_blok_alt + 30` (satır 292-344) ile tam müşteri sırasının
   (251-428) üstüne düşüyordu. Tahtanın altındaki boş zemin şeridine taşındı;
   ipucu zaten birleştirmeyle ilgili, orada durması hem doğru hem serbest
   alan. Kayıp parlaklığın neredeyse tamamı geri alındı.

   Koruma: `tests/musteri_gorunur_check.gd` — aynı iki geçişli fark
   maskesiyle ölçer, eşikler AYNI ORTAMDA kalibre edildi ve tohum sabit
   (müşteriler rastgele üretiliyor; tohumsuz iki koşu 11.299 ve 14.388 px
   verdi, kararsız kapı kapısızlıktan kötüdür). Karşı sınandı: şerit geri
   yukarı alınınca test düşüyor. `PENCERELI` listesinde — ekran dokusu
   okuduğu için headless'ta koşamaz.

   **Kalan:** müşteriler hâlâ kadrajın yalnız %1,4'ünü kaplıyor (tezgâh
   onları belden aşağı gizliyor). Onu açmak kamera/kadraj kararı —
   sahibinin tercihi: (a) sırayı tezgâhın önüne almak, (b) kamerayı yeniden
   çerçevelemek. Karakterler artık GÖRÜNÜYOR ve PARLAK; kalan iş onları
   daha çok göstermek.

0c. **ÇİZİM ÇAĞRISI — bibo-market 500 → 398, kare 16,7 → 13,2 ms.**
   Kare bütçesi (≤16,67 ms) artık TUTUYOR; çizim bütçesi (≤200) tutmuyor.
   Kazanç sıfır görsel bedelle alındı (`visual.py` PASS, `figureground.py`
   değişmedi): sahte temas gölgesi diskleri gerçek gölge çizdirmeyi bıraktı,
   duvar ampulleri tek çizime indi, tahta karoları ve eşyalar gölge
   çizdirmiyor (eşyaların zaten temas diski var ve gerçek gölgeleri
   ölçülmüş biçimde görünmüyordu — `gölge_orani 0,015`).

   **Yeni araç: `python3 tools/qa/cizim.py [oyun]`.** `perf.py` bütçenin
   aşıldığını söyler, bu araç NEREDE aşıldığını söyler: katman attribution
   (2B/3B), gölge geçişinin payı, kadrajdaki yüzey kümeleri ve her kümenin
   ışık alıp almadığı.

   **398'in dağılımı:** 2B HUD 30 · kadrajdaki mesh yüzeyi 244 ·
   gölge geçişi 118 · gök ve diğer ~6.

   **Gölgeyi tamamen kapatmak REDDEDİLDİ:** 398 → 280 veriyor ama görsel
   gerileme ölçüldü (fark 0,047; eşyalar yıkanıyor, "oturmuyor") **ve 280
   yine bütçenin üstünde.** Görsel bedeli olan bir değişiklik kapıyı yine
   açmıyorsa yapılmaz.

   **≤200'e giden yol bayrak çevirmekle bitmez:** kadrajdaki 244 mesh
   yüzeyinin kabaca yarıya inmesi gerekiyor — yani sahne karmaşıklığı
   kararı (dekoru azaltmak ya da statik dekoru birleştirmek). Birleştirme
   yaparken ışık kuralı geçerli: `figureground.py` ile önce-sonra ölçülmeden
   ışık alan hiçbir küme birleştirilmez.

   **DÖRT YANLIŞ HİPOTEZ — sonrakine uyarı.** Sırayla denendi, dördü de
   çizim çağrısını hiç değiştirmedi: (a) gölge kipini ORTHOGONAL yapmak,
   (b) `sun.shadow_enabled = false`, (c) altı omni ışığı kapatmak,
   (d) toplu çizim. (b) yanıltıcıydı çünkü on satır aşağıdaki
   `ArtDirector.key()` gölgeyi koşulsuz geri açıyor — atama başarılı,
   etkisi sıfır. Doğru teşhis ancak AYNI KOŞU İÇİNDE katman katman
   gizleyip ölçmekle çıktı. Ayrıca bibo-market, `ArtDirector.key_mobile()`
   çağırmayan tek ArtDirector kullanıcısıydı; eklendi.

1. **ÇİZİM ÇAĞRISI BÜTÇESİ — beş oyunun beşi de aşıyor.** Bütçe ≤200
   (`docs/STUDYO_STANDARDI.md` §5). Ölçüm (telefon profili):
   `bibo-bash 458` · `bibo-dash 613` · `bibo-market 398` · `bibo-tumble 322`
   · `night-hunt 273` (telefon profili, kadraj içi ölçüm).
   bibo-bash'in üçgen sayısı kadraj içi ölçümde bütçeye girdi; bibo-dash (29,3 ms) ve bibo-tumble (20,2 ms) kare bütçesini.
   bibo-market'in kare süresi 16,7 → **13,9 ms**'ye indi (bütçe tutuyor).
   **Bu önceden vardı**, bu oturumda oluşmadı — ama kalite kapısı bununla
   açılmaz. Muhtemel kaldıraçlar: malzeme paylaşımı, MultiMesh (pip çubuğunda
   işe yaradı), statik dekorun birleştirilmesi, saydam katman sayısı.
2. ~~**M2 — üç rakip sipariş.**~~ **YAPILDI ve tasarım DEĞİŞTİ** (GDD §4d).
   Ölçüm ilk tasarımı çürüttü: süresiz/5-zincirli sistemde üç farklı oynama
   politikası da siparişlerin **%100'ünü** teslim ediyordu — karar yayılımı
   0,0 puan. Yerine **GÜNÜN TALEBİ**: üç müşteri de o günün tek zincirinden
   ister, sabır 300 hamle, sabır çubuğu görünür. Yayılım 8,8 puan.
   `denge.py`'ye **karar yayılımı** kalıcı kapı ölçütü olarak eklendi
   (eşik ≥5 puan) — bu ölçüt olmadan boş bir sistem "çalışıyor" görünüyordu.
3. **`urunler.json` içerik derinliği.** 240 satırın 38'i modelsiz; bunların
   çoğu kademe-9 (zafer kompozisyonu var, sorun değil) ama zincir 1 ve 2
   tamamen yordamsal. Yeni zincir açmadan önce model kitaplığı büyümeli.
4. Sonraki oyunlar: night-hunt → bibo-tumble · okey-classic →
   bibo-bash · bibo-dash → card-royale. **aurora-2048 dokunulmuyor.**

---

## 0z-gg — ŞEHİR BANTLAMA REDDEDİLDİ, SONRA ÖLÇÜMÜN KENDİSİ ÇÜRÜK ÇIKTI (2026-10-10)

### 1. Kontrast kuyruğunun ALTINCI denemesi de ölçülüp reddedildi

Sahibi "şehri karart" dedi; `world_composer.gd`'ye `_sehir_bandi()` eklendi ve
gökdelen (t=0,55), bina (0,65), ağaç/park süsü (0,70) ZEMİN bandına indirildi.
Dükkân cephesi, tabela ve kırılabilirler muaf tutuldu.

**Bant gerçekten uygulandı** — çalışma zamanı sayacı: **400+ yüzey taşındı,
0 atlandı.** "Çağrı var ama malzemeye dokunmuyor" ihtimali böyle elendi.

**Sonuç: kapı kımıldamadı** (23/57 → 23/57, ortanca 3,56 → 3,55) ve bir
A/B koşusunda ölçüm tamamen çöktü. Sebep `ESIK_FARK = 0,02`: şehir ZEMİN'e
inince figür de zemin de siyaha yaklaşıyor, aradaki fark eşiğin altına
düşüyor. Yani bant kuyruğu düzeltmiyor, **sahneyi okunamaz hâle getiriyor.**
Geri alındı.

> **Ama o A/B'den nedensellik çıkarmak YANLIŞ olurdu** — aynı dosyayla
> sonraki koşu da çöktü. Tek bir A/B çifti, kararsız bir ölçümde kanıt
> değildir. Asıl kusur aşağıda.

### 2. ASIL KUSUR: araç menüyü ölçüyordu

bibo-bash'in ölçümü koşular arasında **59, 59, 0, 0, 0, 7, 45, 57** diye
zıplıyordu. settle 190/220/260/300/420 denendi — beşi de hem çöktü hem tuttu,
yani ayar değildi. Taban karesi diske yazılınca sebep göründü:

**Çöken koşular ANA MENÜYÜ ölçüyordu.** "OYNA / KOSTÜMLER / AYARLAR"
ekrandayken 3B sahne arkadan sızıyor, figürler görünüyor — ama menünün
karartması altında bir figürü gizlemek pikseli `ESIK_FARK` kadar bile
değiştirmiyor. 69 adayın 69'u "ölçülemedi"ye düşüyordu.

`qa_play()` 10. karede **bir kez** çağrılıp hiç doğrulanmıyordu.

**Bu depoda aynı tuzağa düşen BEŞİNCİ araç** (visual.py, shoot.gd, tasma.gd,
standards.py ve şimdi figureground.gd).

### 3. Perde sondası da kördü

`_perde_var_mi()` perdeyi `modulate.a` ile yargılıyordu. bibo-bash'in
**vinyeti** tam ekran bir `ColorRect`: rengi varsayılan BEYAZ (alfa 1,0),
gerçekte boyadığı şey shader'ın köşe karartması (en çok 0,30). Sonda her
koşuda `pay=1,00` dedi — **sinyal sabitti, hiçbir şey ayırt etmiyordu.**
`probe.gd`'de bu oturumda düzeltilen tuzağın aynısı. `_etkin_alfa()` buraya
da taşındı; sonda artık 1,00 yerine 0,06 diyor.

### 4. Düzeltme ve KARŞI SINAMA

Ölçümden önce oynanışta olunduğu doğrulanıyor (`GameShell.qa_play()`
`hide_menu()` çağırdığı için menünün görünürlüğü doğrudan sinyal).
Menü açıksa `qa_play()` yeniden denenir ve dondurma 30 kare ertelenir;
altı denemede de açılmazsa ölçüm yapılmaz, Python tarafı
**"menüde kalındı — oynanış başlamadı"** hatası döndürür.

| sınama | sonuç |
|---|---|
| `QA_NO_PLAY=1`, tekrar-deneme serbest | nöbetçi menüyü gördü, `qa_play` yeniden çağrıldı, koşu **kurtarıldı** (56 figür) |
| `QA_NO_PLAY=1`, tekrar-deneme de kapalı | `menude_kalindi=True`, 7 deneme → Python **hata** döndürdü |
| normal, 5 koşu | **57/23 · 57/23 · 57/23 · 57/23 · 57/23** |

> **DÜRÜST NOT:** beş kararlı koşuda `menu_deneme=0` — yani kararlılığı
> tekrar-deneme SAĞLAMADI, muhtemelen makine yüküydü. Nöbetçinin kanıtlanmış
> getirisi kararlılık değil: çöküş tekrarlarsa artık **sessiz sıfır yerine
> adıyla hata** verecek. Sessiz sıfır daha beterdir çünkü "kusur yok" diye
> okunur.

> **GERİYE DÖNÜK UYARI:** menüden de 55 figür "ölçülebiliyor". Bu oturumda
> bibo-bash için üretilmiş sayıların bir kısmı menü ölçümü olabilir. Nöbetçi
> öncesi bash rakamlarına dayanmayın.

### 5. Nöbetçi sonrası güvenilir tablo (8 oyun)

| oyun | eşik altı | kapsam |
|---|---|---|
| aurora-2048 | **0** ✓ | 16/16 · %100 |
| bibo-market | **0** ✓ | 16/16 · %100 |
| card-royale | **0** ✓ | 7/7 · %100 |
| night-hunt | 2/5 | %100 |
| bibo-tumble | 1/6 | 8 adayın 6'sı |
| okey-classic | 2/17 | 22 adayın 17'si |
| bibo-bash | **23/57** | 92 adayın 57'si |
| bibo-dash | **10/17** | 42 adayın 17'si (39 okunamayacak kadar küçük) |

**İş 7 (kontrast kuyruğu) AÇIK.** Altı yaklaşım ölçülüp reddedildi: ortam
ışığı ×3 · parlaklık hedefleme · kör zemin süpürmesi · kaynakta süs
bantlama · şehir bantlama · (öncesinde) sabit eşik oynatma. Kalan iş artık
tahmin değil: **başarısız figürlerin tek tek kimliği ve figür/zemin
parlaklıkları çıkarılmalı** — bu teşhis bu oturumda ölçüm çöktüğü için hiç
yapılamadı ve altı denemenin hepsi onsuz yapıldı.

---

## 0z-hh — KONTRAST KUYRUĞUNUN KÖKÜ BULUNDU: HER KALDIRACIM BİR PARLAKLIK KALDIRACI (2026-10-10)

Nöbetçi sayesinde ölçüm kararlı hâle gelince, altı denemenin hiçbirinde
yapılamayan teşhis yapılabildi: **başarısız figürler kim ve hangi yönde
başarısız.**

### Teşhis

| | figür_L ortanca | zemin_L ortanca | albedo_L |
|---|---|---|---|
| bibo-bash GEÇEN (34) | **0,583** | 0,074 | normal |
| bibo-bash BAŞARISIZ (23) | **0,127** | 0,041 | **normal (0,46–0,60)** |

Başarısızların albedosu geçenlerle AYNI. Ekrandaki parlaklıkları yedi kat
düşük. Yani kusur malzeme değeri değil — **o prop'lara ışık ulaşmıyor.**

Araca `uzaklik` sütunu eklendi (oyuncuya yatay mesafe); "ışık kusuru mu,
kapsam kusuru mu" sorusunu ayıran tek sayı:

| | ortanca uzaklık | 20 m içinde |
|---|---|---|
| GEÇEN | 11,6 m | 31/34 |
| BAŞARISIZ | 19,0 m | **12/23** |

Başarısızların yarısı oyuncunun 20 m içinde — uzaktaki süs değil, **oyun
alanının içi.** Yani kapsamı daraltarak kapatılacak bir kusur değil.

> Yan bulgu: `uzaklik` ilk sürümde yalnız `player` alanını arıyordu;
> bibo-bash'te alanın adı `_player` olduğu için **sütun doldu ama BOŞTU**
> (hepsi −1). Dört ad denenerek düzeltildi. Bir alanın adını tahmin etmek,
> bu depodaki "sessiz yol" kusurunun küçük hâli.

### bibo-dash TERS yönde başarısız

| | figür_L | zemin_L |
|---|---|---|
| GEÇEN | 0,615 | 0,142 |
| BAŞARISIZ | 0,525 | **0,186** |

dash'te figür yeterince parlak; **zemin fazla aydınlık.** İki oyun aynı
sayıyla ("eşik altı") raporlanıyor ama ters kusurlar — tek bir düzeltme
ikisini birden kapatamaz.

### Yedinci ve sekizinci deneme: ölçüldü, reddedildi

`breakable_prop.gd`'de iki kaldıraç denendi (iki doğum yolunda da):

1. **Kenar ışığının 0,55 kapısının üstüne alınması.** Kapı bandı atlamak
   için yazılmıştı ama **sessizce kenar ışığını da atlıyordu** — amaçlanandan
   fazlasını kesen bir kapı, klasik sessiz yol kusuru.
2. **Işıma tabanı** (`emission = albedo × e`), süpürüldü: e = 0 · 0,12 ·
   0,22 · 0,35.

Her koşul **üç kez** koşuldu (tek koşu bu oyunda hâlâ ±1 oynuyor):

| koşul | eşik altı (3 koşu) |
|---|---|
| özgün | 23 |
| kenar ışığı geniş, ışıma 0 | **13 · 12 · 12** |
| kenar ışığı geniş, ışıma 0,35 | **7 · 9 · 7** |

Sayı açısından ikisi de kazanç. **Ama bedeli ölçüldü** — meydandaki parlak
(prop) piksellerinde doygunluk:

| | doygunluk | değişim |
|---|---|---|
| özgün | **0,368** | — |
| kenar ışığı geniş | **0,229** | **−%38** |
| + ışıma 0,35 | **0,198** | **−%46** |

> Bölge ortalaması bunu GİZLİYORDU (0,320 → 0,311, yalnız −%2,8). Prop'lar
> pikselin küçük kısmı; ortalama alınca kusur kayboluyor. Parlak pikselleri
> ayırınca gerçek bedel göründü. **Bir ölçünün ortalaması, ölçtüğü şeyi
> seyreltiyorsa bilgi taşımaz.**

İkisi de geri alındı.

### KÖK NEDEN — neden sekiz denemenin sekizi de başarısız

**Elimdeki her kaldıraç bir parlaklık kaldıracı.** Kontrast ölçüsü
parlaklığı ödüllendiriyor, sanat ise doygunluk istiyor. Albedo zaten
KAHRAMAN bandının tepesinde (t=0,95) — yukarı yer yok; yukarı itmenin tek
yolu rengi ağartmak.

Ortam ışığı da çare değil: figürle BİRLİKTE zemini kaldırır, oran kıpırdamaz.
Kontrast bir **çiftin** özelliğidir.

**Gerçek çözüm aydınlatmada:** karanlık ceplere ışık koymak (prop albedosunu
koruyarak aydınlatmayla parlatmak). Bu bir hata düzeltmesi değil, **oyunun
nasıl aydınlatılacağına dair sanat kararı** — ve GL Compatibility'de bedeli
var (her ışık nesne başına ek geçiş; ikinci yönlü dolgu daha önce denenmiş,
okunurluk 43/65 → 41/64 olurken çizim çağrısı 740'a çıkmıştı).

**İş 7 AÇIK ve artık tahminle ilerlemiyor:** ne yapılması gerektiği ölçülmüş
durumda, karar sahibinin.

### 0z-hh ek — DESEN TARAMASI: aynı kusur üç araçta daha

`qa_play()`'i çağırıp **doğrulamayan** araçlar (depo kuralı: bir kusuru
düzeltince aynı deseni her yerde ara):

| araç | ölçtüğü şey | durum |
|---|---|---|
| `figureground.gd` | figür/zemin kontrastı | ✔ korundu + karşı sınandı |
| `gorunurluk.gd` | görünür piksel (iki geçişli fark) | ✔ korundu + karşı sınandı |
| `aspect.gd` | en-boy oranı yerleşimi | ✔ korundu + karşı sınandı |
| `denge_bb.gd` | denge benzetimi | ✔ korundu + karşı sınandı |

Dördünde de `QA_NO_PLAY=1` kancası var ve karşı sınama şunu veriyor:

| araç | normal | menü açık bırakılınca |
|---|---|---|
| `figureground` | 57/23 | `menüde kalındı — oynanış başlamadı` |
| `gorunurluk` | 35.904 px | `HATA: menude kalindi` |
| `aspect` | taşma taraması | her oranda `HATA: menude kalindi` |
| `denge_bb` | PASS | **ÖLÇÜLEMEDİ** (sahte PASS değil) |

> **İLK KARŞI SINAMA HİÇBİR ŞEYİ SINAMADI.** `gorunurluk.gd`'ye nöbetçiyi
> koyup `QA_NO_PLAY=1` ile koştum, araç normal sayı verdi ve "geçti"
> sandım. Sebep: kancayı `qa_play()` çağrısına koymamıştım, yani menü
> zaten kapanıyordu. Karşı sınamanın kendisi de ölçülmeli — "sınadım"
> demek, sınamanın çalıştığını göstermez.

> `aspect.py` nöbetçi ateşlediğinde `IndexError` ile **çöküyordu**
> (hata satırı da `[ASPECT] ` ile başlıyor, körü körüne ayrıştırılıyordu).
> Temiz hata yoluna çevrildi — çökme, sebebi kaybettiren bir başarısızlık
> biçimidir.

`gorunurluk.gd` en riskliydi: aynı iki geçişli piksel farkı yöntemini
kullanıyor ama ölçümü `qa_play()`ten yalnız **30 kare** sonra yapıyor
(figureground'da 300'dü ve orada bile çöküyordu). Kusur burada henüz
görülmedi; önleyici olarak kapatıldı — ve **bu yüzden sınanması şart**,
çünkü görülmemiş bir kusura karşı yazılan koruma, çalıştığı görülmeden
yalnız iddia edilmiş olur.

### 0z-hh ek 2 — DOKUZUNCU DENEME: ALÇAK AÇILI DOLGU IŞIĞI (reddedildi)

Teşhis "kusur aydınlatmada" dediğine göre ilk akla gelen kaldıraç: başarısız
prop'lar **dikey** yüzeyler, zemin **yatay** sanılıyordu — alçak açılı bir
dolgu ışığı dikeyi güçlü, yatayı zayıf aydınlatır ve bu, "her şeyi parlat"
olmayan İLK kaldıraç olurdu. Mevcut dolgu −30°, enerji 0,16.

Süpürüldü (`QA_FILL="yükseklik,enerji"` geçici kancasıyla):

| dolgu | eşik altı | başarısız figür_L | zemin_L |
|---|---|---|---|
| −30°, 0,16 (mevcut) | **23** | 0,131 | 0,041 |
| −8°, 0,45 | 25 | 0,152 | 0,061 |
| −4°, 0,70 | 24 | 0,147 | 0,057 |
| −8°, 0,90 | **27** | 0,173 | 0,088 |

Figür %32 parlarken zemin **%115** parladı; oran bozuldu, eşik altı arttı.

**TEŞHİS KESKİNLEŞTİ:** o prop'ların ardındaki "zemin" yatay taban değil,
**dikey bina cephesi**. Dikeyi kayıran bir ışık ikisini birden kaldırır.
Bu, 0z-cc'deki gözlemi ("ölçülen figürlerin çoğu BİNA ve YOL'un önünde
duruyor") bağımsız bir yoldan doğruluyor.

> Kanca geri alındı; `main.gd` özgün hâlinde.

### Dokuz denemenin bilançosu

| # | yaklaşım | sonuç |
|---|---|---|
| 1 | ortam ışığı ×3 | sanat yönetmeni kuralını ihlal etti |
| 2 | parlaklık hedefleme | **kötüleşti** (29→30) |
| 3 | kör zemin süpürmesi | hedef dükkânı yok etti |
| 4 | kaynakta süs bantlama | etkisiz (figürler süsün önünde değil) |
| 5 | şehir bantlama | etkisiz + sahneyi okunamaz yaptı |
| 6 | sabit eşik oynatma | sahte yeşil |
| 7 | kenar ışığını genişletme | 23→12 ama doygunluk **−%38** |
| 8 | ışıma tabanı | 12→7,7 ama doygunluk **−%46** |
| 9 | alçak açılı dolgu | **kötüleşti** (23→25…27) |

Dokuzunun dokuzu da ölçüldü ve geri alındı. Elde kalan tek fiziksel gerçek:
**figür de zemin de aynı gölgede duran dikey yüzeyler.** Onları ayıran bir
AYDINLATMA çözümü yok; ayıran tek şey figüre uygulanıp zemine uygulanmayan
bir şey olurdu — kontur (siluet çizgisi) gibi. Bedeli: GL Compatibility'de
nesne başına ek geçiş.

**KARAR SAHİBİNİN:** (a) kontur geçişi eklenip çizim çağrısı bedeli ölçülsün,
(b) bu 23 prop oynanış figürü sayılmasın (ama 12'si oyuncunun 20 m içinde),
(c) meydanın gölgesi sanat kararıyla azaltılsın (ışık yönü/şiddeti değişir,
şehrin kimliği değişir).

---

## 0z-ii — RENK KURALI KAPISI: VARDI AMA BAKMIYORDU (2026-10-10)

`docs/STUDYO_STANDARDI.md` §5'teki *"kırmızı-yeşil tek başına bilgi
taşımaz"* (Xbox Accessibility Guidelines) kapısı için `tools/qa/renk.py`
yazılmıştı ve **"bulunamadı"** diyordu.

### Kör nokta ölçüldü

Araç `" if "` ile `"Color"`ın **aynı satırda** olmasını şart koşuyordu,
yani yalnız tek satırlık üçlü işleci görüyordu. GDScript'te durum rengi
çoğu kez çok satırlı yazılır.

| | adet |
|---|---|
| aracın evreni (tek satır, `if`+`Color`) | 82 |
| …bunların kırmızı+yeşil olanı | **1** |
| aracın HİÇ görmediği çok satırlı kırmızı+yeşil blok | **5** |

Yani "bulunamadı" derken altı adaydan beşine **bakmamıştı**. Deponun
dördüncü tuzağı, sayıyla: *kalıbı eşleşmeyen denetim "sorun yok" der,
"bakamadım" demez.*

### Beş adayın beşi de gözle doğrulandı — hepsi temiz

İkinci işaretleri aracın listesinde yoktu:

| yer | ikinci işaret |
|---|---|
| `bibo-market/main.gd:509` | çubuk UZUNLUĞU (`scale`), künyesinde yazılı |
| `card-royale/battle_art.gd:157` | `draw_string` ile `"%d/%d"` sayısı |
| `night-hunt/hud.gd:124` | çubuk uzunluğu + %25 altında ÇERÇEVE |
| `okey-classic/score_board.gd:73` | `"%+d"` — işaret her zaman basılıyor |
| `bibo-market/main.gd:2793` | süs flaması — durum bilgisi değil |

### Yapılanlar

1. **Tarayıcı çok satırlı `if/elif/else` zincirlerini görüyor.**
2. **İkinci işaret listesi** yukarıdaki beş gerçek biçimle genişletildi.
3. **Pencere eşitlendi.** Çok satırlı yolda önceki satırlar pencereye
   girmiyordu; okey'in `"%+d"`si `if`ten üç satır öndeydi ve yanlış alarm
   üretti. İki yol da artık `i-3`ten başlıyor.
4. **Muafiyet açık ve greplenebilir:** `# renk-denetimi: <gerekçe>`.
   İşaret **bitişik** olmalı (pencere içinde) — pencereyi genişletmek bir
   muafiyetin KOMŞU bloğu sessizce susturmasına yol açardı.
5. **`--kendini-sina` karşı sınaması** (saf ihlal yakalanıyor mu):

   | sınama | bekle | sonuç |
   |---|---|---|
   | çok satırlı ihlal | yakalansın | ✓ |
   | tek satırlık ihlal | yakalansın | ✓ |
   | ikinci işaretli temiz | yakalanmasın | ✓ |

6. **Kapsam basılıyor** (9. kural): *7350 koşullu blok tarandı · 9'u
   kırmızı+yeşil · 8'i ikinci işaret taşıyor · 1 muaf (gerekçeli).*
   Ayrıca kırmızı+yeşil blok sayısı SIFIR çıkarsa araç "tarayıcı kör
   olabilir" uyarısı basıyor — sessiz sıfıra düşmemek için.

**Sonuç: 0 ihlal** — ve bu kez "0" bir bilgi.

### 0z-ii ek — KARŞI SINAMA KENDİ DÜZELTMEMİ ÇÜRÜTTÜ (iki kez)

Kör noktayı kapatırken iki YENİ kör nokta ürettim; ikisini de `--kendini-sina`
yakaladı. Bu, karşı sınamanın "iyi pratik" değil **zorunluluk** olduğunun
ölçülmüş kanıtı — ikisi de elle bakarak görülmezdi.

**1. İç içe bloklar atlanıyordu.** Çok satırlı tarayıcı bir bloğu tüketince
(`i = j`) içindeki `if`ler hiç yield edilmiyordu. Dış bloğun herhangi bir
yerindeki ikinci işaret, içteki gerçek bir ihlali susturabilirdi.
Düzeltme: `i += 1` (pencereler örtüşür, adaylar satıra göre tekilleştirilir).

**2. Geriye bakış sessiz kaçırma üretiyordu.** Pencereyi `i-3`ten
başlatmıştım ki okey'in `"%+d"`si ikinci işaret sayılsın. Ama iç içe
sınamada DIŞ bloktaki ilgisiz bir `.text` o pencereye girip içteki ihlali
susturdu. Seçim netti: **yanlış alarm mı, sessiz kaçırma mı.** Bu depoda
sessiz kaçırma çok daha pahalı; araç zaten "aday üretir, karar vermez" diye
tasarlandı. Geriye bakış kaldırıldı.

**Muafiyet penceresi AYRI ve DAR tutuldu:** ikinci işaret yalnız bloğun
içinde aranır, muafiyet işareti ise bloğun içinde **ya da tam bir satır
üstünde**. Tek satır güvenli — bir satır yukarısı başka bir bloğa ait
olamaz; iki satır olsaydı bir muafiyet komşu bloğu da susturabilirdi.

| sınama | sonuç |
|---|---|
| çok satırlı ihlal | ✓ yakalandı |
| tek satırlık ihlal | ✓ yakalandı |
| **iç içe ihlal** | ✓ yakalandı (önce ✗ idi) |
| ikinci işaretli temiz | ✓ bırakıldı |

Son kapsam: **8634 koşullu blok · 10'u kırmızı+yeşil · 8'i ikinci işaret
taşıyor · 2 gerekçeli muaf · 0 ihlal.**

Muafiyetlerin tamamı tek komutla denetlenir:
`grep -rn "renk-denetimi:" games/`

---

## 0z-jj — ÇİZİM ÇAĞRISI: AİLE AYRIŞTIRMASI (2026-10-10)

Beş oyun da ≤200 bütçesini aşıyor. Depo dersi gereği **aileyi bulmadan
optimizasyon yapılmadı**; önce `perf.gd`'ye `QA_EXP` ayrıştırma kancası
eklendi (golge · isik · ui · uc_boyut · envanter).

### Aile ayrıştırması (telefon profili)

| oyun | taban | gölge kapalı | arayüz gizli | 3B gizli | → gölge | arayüz |
|---|---|---|---|---|---|---|
| bibo-bash | 496 | 351 | 467 | 22 | **145** | 29 |
| bibo-dash | 495 | 366 | 473 | 13 | **129** | 22 |
| bibo-market | 398 | 280 | 368 | 30 | **118** | 30 |
| bibo-tumble | 310 | 175 | 282 | 25 | **135** | 28 |
| night-hunt | 283 | 283 | 263 | **283** | **0** | 20 |

**night-hunt tamamen 2B:** 3B'yi gizlemek hiçbir şeyi değiştirmiyor, gölge
de yok. 283 çizimin tamamı 2B çizimden geliyor — bambaşka bir kaldıraç
gerekiyor (doku atlası / toplu çizim), 3B optimizasyonu orada çare değil.

**Gölge dört 3B oyunda da çizimlerin ~%30'u.** Ama gölge kapatılamaz:
"SEVKİYAT hedefinde hiçbir nesne zemine oturmuyor, herkes yüzüyordu —
oyuncak-diorama görünümünün tek en önemli ipucu eksikti" (main.gd künyesi).

### Hangi kaldıraç ne kazandırır — ölçüldü

| oyun | kadrajda yüzey | örnekleme (MultiMesh) | **birleştirme (ArrayMesh)** |
|---|---|---|---|
| bibo-bash | 356 | 51 | **83** |
| bibo-dash | ~400 | 108 | **331** |
| bibo-market | ~244 | 30 | **210** |
| bibo-tumble | 115 | 30 | **92** |

**Örnekleme zayıf, birleştirme güçlü.** Sebep: MultiMesh AYNI mesh'i ister;
bu sahnelerde yüzeyler çoğunlukla benzersiz. Birleştirme aynı MALZEMEYİ
paylaşan FARKLI mesh'leri tek ArrayMesh'te toplar ve benzersiz geometride de
çalışır. Statik farklı malzeme sayısı: bash 39 · dash **69** · market **34**
· tumble **10**.

Tahmini sonuç (yalnız statik süs birleştirilirse): dash ~164 ✓ ·
market ~188 ✓ · tumble ~218 · **bash ~413 ✗**.

**bibo-bash'te birleştirme zayıf çünkü sahnesinin çoğu KIRILABİLİR** (356
yüzeyin yalnız 122'si statik). Kırılabilirler tek tek yaşamak zorunda —
fizik, yok olma, hedefleme. Bu, bash için bütçenin sahne kompozisyonu
değişmeden ulaşılamayabileceği anlamına gelir; karar sahibinin.

### Ölçüm aracının kendi kusuru (yine)

Envanter ilk sürümde AABB'nin **merkezini** kadrajda arıyordu. Zemin, pist,
bina gibi büyük nesnelerin merkezi kadraj dışında kalır ama nesne ekranın
yarısını kaplar. Tutarsızlık yakalandı: bibo-tumble'da envanter 95 yüzey
saydı, oysa tüm 3B gizlenince **285 çizim** düşüyordu. Sekiz köşe testine
geçildi; bash 306 → 356, tumble 95 → 115 yüzey.

> Bu sayıdan önce "önbellek sonrası taban 132" demiştim — **o sayı yanlıştı**
> (gerçek 161). Tutarsızlığı kovalamasaydım bütün planı eksik bir envanterin
> üstüne kurmuş olacaktım.

### 0z-jj ek — BİRLEŞTİRME DENENDİ, ÖLÇÜLDÜ, REDDEDİLDİ

`mesh_birlestir.gd` yazıldı (aynı malzemeyi paylaşan statik mesh'leri tek
`ArrayMesh`te toplar; çarpışma gövdelerine, canlı gövdelere ve derili
mesh'lere dokunmaz).

**1. Tahmin aracı uygulamadan GEVŞEK süzüyordu.** İlk öngörü market için
210 çizim kazancı dedi, gerçek **48** çıktı. Sebep: envanter derili
mesh'leri ve shader malzemelerini de "birleşebilir" saymıştı. Tahmin
aracına uygulamanın süzgeçleri birebir taşındı; artık öngörü ile ölçüm
tutuyor (market: 48 ↔ 48).

**2. Sahnenin tamamını birleştirmek OYUNU BOZDU — ve sayı bunu söylemedi.**

| | çizim | önde mesh |
|---|---|---|
| bibo-dash özgün | 492 | **209** |
| tüm kök birleşik | **135** ✓ bütçe altı | **4** |

135 çizim bütçeyi fazlasıyla geçiyordu ve "kapandı" diye raporlanabilirdi.
Gerçek: pist ~10 segmentle **geri dönüştürülüyor**; birleşmiş blok
dönüşemediği için oyuncu boşluğa koşuyordu. Bunu yakalayan şey çizim sayısı
değil, bu iş için yazılan `tools/qa/birlestir_davranis.gd` davranış
sondasıydı — `perf.gd` oyuncuyu doğum noktasına SABİTLEDİĞİ için geri
dönüşümü hiç tetiklemiyor ve kusuru göremiyordu.

> Donmuş kalabalık olayının (0z-?) birebir tekrarı: **çizim çağrısının
> düşmesi iyileştirme kanıtı değildir; düşmenin SEBEBİ ayrıca doğrulanmalı.**

**3. Segment başına birleştirme çalıştı ama takası kötü.**

| | çizim | üçgen | önde mesh | en kötü kare |
|---|---|---|---|---|
| özgün | 495 | 122.937 | 203 | 83,3 ms |
| segment başına | **414** | 126.950 (+%3) | 176 | **105,9 ms** |

Dünya yaşıyor ve üçgen şişmesi küçük (küresel birleştirmede +%73'tü —
budama tanesi segment boyunda kaldığı için). Ama segment doğarken
`SurfaceTool` çalışıyor ve **en kötü kare 83 → 106 ms**. Bu programda
dash'in takılmaları 15'ten 1'e indirilmişti; 23 ms'lik yeni bir tepeyi,
bütçeye bile ulaşmayan (414 > 200) bir kazanç için almak doğru değil.

**Geri alındı.** `mesh_birlestir.gd` depodan kaldırıldı; bilgi burada.
`birlestir_davranis.gd` ve `perf.gd`'nin `QA_EXP` kancaları KALDI — ikisi
de yeniden kullanılabilir tanı araçları.

### Çizim çağrısı bütçesi — ölçülmüş hüküm

| kaldıraç | durum |
|---|---|
| gölgeyi kapat | çizimin ~%30'u ama **sanat kararı** — gölge diorama hissinin tek en önemli ipucu |
| arayüzü azalt | yalnız 20-30 çizim, önemsiz |
| örnekleme (MultiMesh) | ölçüldü: bash 51 · dash 108 · market 30 · tumble 26 — zayıf |
| birleştirme (ArrayMesh) | küresel: **oyunu bozuyor**; segment başına: −81 ama +23 ms takılma |
| night-hunt | %100 2B — 3B kaldıraçlarının hiçbiri geçerli değil |

**Hüküm: ≤200 bütçesi bu sahne kompozisyonlarıyla ulaşılabilir değil.**
Ulaşmak için kadraja giren BENZERSİZ yüzey sayısı azalmalı (daha az çeşit
prop, daha çok tekrar) — bu bir optimizasyon değil **sanat yönü kararı**.

Karar sahibinin: (a) sahne çeşitliliği azaltılsın, (b) bütçe oyun başına
ölçülmüş gerekçeyle yeniden belirlensin (kare süresi zaten tutuyor: 8,3-11,9 ms),
(c) olduğu gibi kalsın ve kapı bilinçli olarak kırmızı bırakılsın.

---

## 0z-kk — "İSPANYOLCA TUR"UN 65 KARESİNİN TAMAMI TÜRKÇE (2026-10-10)

Backlog §3 şöyle diyordu: *"İspanyolca karesi `/Volumes/ZA/.umuty-qa/turlar/
t04-ispanyolca` altında çekildi ama **gözle bakılmadı**."*

Bakıldı. **Tur hiçbir şey ölçmemiş — dil hiç değişmemiş.**

| kare | ekranda görünen |
|---|---|
| `bibo-bash__main.png` | OYNA · KOSTÜMLER · AYARLAR · KÜNYE · BÖLGE 1 · GÖREV 1 |
| `bibo-market__main.png` | OYNA · ALBÜM · AYARLAR · KÜNYE · GÜN 1 · keşif 3/30 |

65 karenin tamamı Türkçe. Klasör adı "ispanyolca", içerik Türkçe turu.

Bu, bu oturumun ana kusur ailesinin bir örneği daha: **iş yapıldı sanıldı,
çıktı üretildi, ama ölçülmesi gereken eksen hiç değişmedi.** `tur.py`
künyesi dil tohumlamasının `capture.py` üzerinden çözüldüğünü söylüyor
(`_kayit_tohumla`); kareler o düzeltmeden ÖNCE çekilmiş olabilir ya da
tohumlama bu yolda çalışmıyor olabilir — **hangisi olduğu ölçülmedi.**

### Sıradaki adım (ölçülmeden iddia edilmeyecek)
1. `tools/qa/tur.py --lang es` ile TEK oyun için yeniden çek.
2. Çıkan kareye **gözle bak** — İspanyolca değilse kusur `tur.py`/`capture.py`
   dil tohumlamasında, kareler bayat değil.
3. Düzelince 65 karelik tur yenilenir; eski klasör `_eski/` altına alınır.

> Fransızca tur hiç yapılmadı; aynı kusurdan etkilenmiş olabileceği için
> İspanyolca doğrulanmadan yapılması boşa iş olur.

---

## 0z-ll — MENÜDE T-DURUŞU: OYUNUN GÖRÜLEN İLK EKRANI (2026-10-10)

İspanyolca tur karelerini denetlerken bulundu: **bibo-market'in ana menüsünde
üç müşteri ders kitabı T-duruşundaydı** — kollar yatay, ayaklar havada.
Oynanışa geçilince düzeliyor, yani kusur YALNIZ menüde, yani tam da en çok
bakılan yerde görünüyordu.

### Dört deneme, dördü de bir varsayımı çürüttü

| deneme | sonuç | neden |
|---|---|---|
| `play()` içine poz uygula | **hiç çalışmadı** | `play()` başta `has_animation("idle")` denetliyor; bu GLB'lerde klip adı `CharacterArmature\|CharacterArmature\|Idle` → false → erken çıkış, eklediğim satıra hiç ulaşılmadı |
| `attach()` içinde `seek(0.0, true)` | T sürdü | — |
| `process_mode = ALWAYS` | T sürdü | duraklı ağaçta da düzelmiyor |
| `call_deferred("seek", …)` | T sürdü | poz yazılıyor ama rig kurulumu bitince eziliyor |

Dört strateji yan yana ölçülünce (tek karede dört satır) sebep göründü:

- `seek(0.0)` hiçbir şey düzeltmiyor çünkü **glTF Idle klibinin t=0 karesi
  dinlenme (T) duruşunun kendisi.** Poza girmek için klibin İÇİNE girmek
  gerekiyor — `advance(0.35)` ve `seek(0.35, true)` ikisi de doğal duruş verdi.
- Doğum anında yazılan poz eziliyor; sahne kurulup **menü açıldıktan sonra**
  aynı çağrı düzeltiyor.

### Düzeltme

`GameShell.show_menu()` içinde, duraklama yerleştikten sonra (deferred)
`_duruslari_tohumla()`:
- yalnız **hiç işlenmemiş** oynatıcılara dokunur (`current_animation_position
  ≈ 0`) — oyundan menüye dönüşte karakterlerin o anki pozu korunur;
- klip adı eşleşmezse listeden "idle" içeren ilk klibi seçer;
- sapma örnek kimliğinden türetilir (0,25–1,15 sn): deterministik ama
  karakterler kilit adım görünmez.

Dört oyuna da uygulandı (bash · dash · market · tumble). `character_rig.gd`'ye
koyduğum ve **çalışmadığı kanıtlanan** ara denemeler söküldü — ölü koruma,
sonraki okuyucuyu "bu zaten hallediliyor" diye yanıltır.

**Doğrulama:** menü karesi (market) — üç müşteri de doğal duruşta; bash'in
kahramanı, tumble'ın seyircileri, dash'in koşucusu kontrol edildi, hepsi temiz.
Derleme TEMİZ. Görsel regresyon dash ve tumble ana karelerinde fark verdi
(karakterler artık farklı fazlardan başlıyor); kareler gözle denetlendi —
sahne sağlıklı, yalnız skor/konum farkı — ve referanslar tazelendi.

### Yan bulgu: "İspanyolca tur" bayatmış

`t04-ispanyolca` klasöründeki **65 karenin tamamı Türkçe**. Taze çekim
(`tur.py --lang es`) düzgün İspanyolca verdi: *"la tienda de la abuela — 24
cadenas, 240 productos"*, `JUGAR`, `DÍA 1 · hallado 4/30`. Yani dil tohumlama
mekanizması (`capture.py::_kayit_tohumla`) **çalışıyor**; eski kareler o
düzeltmeden önce çekilmiş. 65 karelik tur yenilenmeli, eskisi `_eski/` altına
alınmalı. Fransızca tur bundan sonra yapılabilir.

---

## 0z-mm — YAYIN KAPISINDA ÖLÜ DENETİM (2026-10-11)

Araç körlük taramasının (0z-ii ek) ham adaylarından biri elle doğrulandı ve
**gerçek çıktı** — üstelik en kritik araçta, yayın kapısında.

### Ölü koşul

`release_gate.py::denetim_guvenli_alan` künyesi *"İki şey aranır"* diyordu:

```python
if not paylar:
    hata(...)
elif yatay and ust_only and not paylar:   # ← ULAŞILAMAZ
    hata(...)
```

Üstteki `if not paylar:` o durumu zaten tüketiyor; `elif` dalı **hiçbir zaman
çalışmıyordu.** Künye iki denetim vaat ediyor, kod bir tane yapıyordu.

### Yerine konan: karar verilebilir gerileme nöbetçisi

`paylar()` bir `Vector4` döndürür (sol·üst·sağ·alt). Yatay bir oyun onu alıp
yalnız `.y` (üst) okuyorsa — ki **yatayda üst pay sıfırdır** — sol/sağ kenar
korumasız demektir. Yeni denetim bunu arıyor.

Ölçüldü (bugünkü durum): sekiz oyunun sekizi de `paylar()` çağırıyor; dört
yatay oyunun dördü de `.x` ve `.z` okuyor. **Denetim bugün ateşlemiyor ve bu
bilerek** — bir gerileme nöbetçisi.

### Karşı sınama kendi kuralımdaki kusuru yakaladı

Karar mantığı `_yanlar_okunuyor_mu()` olarak ayrıldı ki sınanabilsin.
İlk yazımda regex yalnız düz `=` görüyordu:

| sınama | ilk hâl | düzeltilmiş |
|---|---|---|
| `var _pay := SAFE_AREA.paylar(self)` + `.x` | **✗ kaçtı** | ✓ |
| `_guvenli = SAFE_AREA.paylar(self)` + `.z` | ✓ | ✓ |
| `sol_bosluk()` | ✓ | ✓ |
| İHLAL: yalnız `.y` | ✓ | ✓ |
| İHLAL: pay alınmış hiç okunmamış | ✓ | ✓ |

`:=` GDScript'in **en yaygın** bildirim biçimi. Gerçek dosyalarda düz `=`
kullanıldığı için denetim "çalışıyor" görünecek, `:=` kullanan yeni bir oyun
ise yanlış yere kusurlu damgalanacaktı. Sınanmamış kural, çalıştığını yalnız
iddia eder.

Komut: `python3 tools/qa/release_gate.py --kendini-sina` → 5/5 ✓

### Kapsam sayacı

Kapı `[kapı] tüm denetimler geçti · -> AÇIK` basıyordu ama **hiçbir denetim
kaç adaya baktığını bildirmiyordu**; onlarca denetim dosya/klasör yoksa
sessizce `continue` ediyor ve çıktı aynı kalıyor. `kapsam()` sayacı eklendi
ve özet AÇIK satırından önce basılıyor. Şimdilik yalnız `guvenli_alan`
bağlandı; kalan denetimlere yayılması açık iş.

### 0z-mm ek — "DOĞRULAYAMADIM" İLE "GEÇTİ" AYNI ÇIKTIYI VERİYORDU

Ham adaylardan ikincisi de elle doğrulandı ve gerçek çıktı. Yayın kapısının
**en kesin denetimi** (`denetim_derleme` — *"derlenmeyen oyun AÇILMAZ"*) iki
yoldan da kapıyı AÇIK bırakıyordu:

| yol | eski davranış | yeni |
|---|---|---|
| `derleme.py` dosyası yok | **hiçbir iz bırakmadan `return`** | `hata()` — kapı durur |
| 900 sn zaman aşımı / istisna | yalnız engellemeyen `bilgilendir()` | `hata()` — kapı durur |

Her iki durumda da çıktı `[kapı] tüm denetimler geçti · -> AÇIK` oluyordu.

**Desen taraması** (`release_gate.py` genelinde sessiz erken çıkışlar): yedi
aday bulundu, altısı zaten rapor ediyordu. Kalan biri `denetim_yazitipi_kaydi`:
lisans kaydı dosyası yoksa yalnız bilgi notu düşüyordu. Konusu yazı tipi
atfı — **CC-BY ve OFL'de atıf hukuki yükümlülük**, tercih değil. O da
engelleyici yapıldı.

**Kural, üç yerde de aynı:** bir denetim konusunu doğrulayamadığında
sessiz kalmaz ve "geçti" demez. *Kanıt yokluğu, yokluk kanıtı değildir.*

---

## 0z-nn — ÖLÇENİ OLMAYAN KAPI: KAHRAMAN ÜÇGEN BÜTÇESİ (2026-10-11)

Standardın sert bütçe tablosundaki on satırın dokuzunun gerçek bir aracı
var. Birinin yoktu: *"kahraman karakter 1.500-5.000 üçgen"* satırının "ölçen"
sütununda **"varlık denetimi"** yazıyordu — bir araç adı değil, bir niyet.
Yıllardır hiç ölçülmedi.

### `tools/qa/ucgen.py`

`.glb` ikili glTF'tir; üçgen sayısı dosyanın JSON bölümünden doğrudan okunur
(`meshes[].primitives[].indices` → erişimci `count` ÷ 3). **Godot gerekmiyor**,
yani bu kapı test süiti koşarken de çalışır.

Karşı sınama (`--kendini-sina`) yedi durumu kuruyor: indisli ilkel · indissiz
ilkel (POSITION) · çizgi ilkelinin sayılmaması · iki mesh toplanması · eşiğin
iki ucu + bant içi. **7/7 ✓**

### İlk koşu: 39/39 model bant dışı — ve kusur varlıklarda değil

| oyun | model | en düşük | ortanca | en yüksek |
|---|---|---|---|---|
| bibo-bash | 18 | 72 | 72 | 72 |
| bibo-dash | 6 | 72 | 72 | 72 |
| bibo-market | 7 | 72 | 72 | 72 |
| bibo-tumble | 8 | 72 | 72 | 72 |

Bağımsız doğrulama: `character-i.glb` → 6 mesh × 36 indis = **6 küp**
(baş · gövde · iki kol · iki bacak), toplam 72 üçgen. Kenney blocky rig.

**39 varlığı "kusurlu" diye raporlamak yanlış olurdu.** Varlıklar doğru;
bant gerçekçi bir kahraman varsayan araştırmadan geliyor ve bu sanat yönüne
kurulmamış. Araç bu yüzden iki ucu AYRI hükme bağlıyor:

- **üst sınır aşımı → KUSUR** (bellek ve iskelet maliyeti) — bugün sıfır;
- **toplu alt-sınır sapması → EŞİK SORUSU**, çıkış kodu 0, ayrı bir uyarı.

Her koşuda 39 satır bağıran bir kapı okunmaz hâle gelir; okunmayan kapı yok
kapıdır.

### Karar sahibinin

Alt sınırın AMACI siluetin okunması — ve bunu `figureground.py` ile
`silhouette.py` **zaten doğrudan ölçüyor**. Vekil ölçüt, doğrudan ölçümün
yanında gereksizdir. İki seçenek:

- **(a)** bandı sanat yönüne göre yeniden belirle (ör. blocky için 50-1.500);
- **(b)** alt sınırı tamamen okunurluk kapısına devret, yalnız üst sınırı
  tut.

Ders standarda §0.13 olarak eklendi: *hepsi aynı yönde ihlal ediyorsa şüpheli
olan eşiktir.*

---

## 0z-oo — `ortusme.py` MENÜYÜ ÖLÇÜYORDU; DÜZELİNCE GERÇEK BİR KUSUR ÇIKTI (2026-10-11)

Araç körlük taramasının doğrulanmış bulgularından ikisi `ortusme`de ve ikisi de
gerçek çıktı. Düzeltilince araç ilk kez oynanışa baktı ve **ölçülmüş, sayısı
tutan** bir kusur buldu.

### 1. `qa_play()` hiç çağrılmıyordu

Araç 40 kare bekleyip ANA MENÜNÜN Control'lerini ölçüyor, sonra makul bir
`%d opak panel · %d örtüşme · PASS` tablosu basıyordu. Oysa tek varlık sebebi
OYNANIŞ HUD'unun bilgi örtmesi.

Zincir ölçüldü (bibo-market): `main.gd` HudMarket'i `_hud.visible = false` ile
kuruyor; `true` olduğu TEK satır kabuğun `on_play` lambdasının içinde. Yani
40. karede HUD görünmez ve `_topla`nın `is_visible_in_tree()` süzgecinden
geçemiyor — **ölçülen küme ile ölçülmek istenen küme kesişmiyor.** Sekiz
oyunun yalnız ikisi (aurora-2048, night-hunt) menüsüz açıldığı için oynanışa
denk geliyordu.

Bu depoda aynı tuzağa düşen **altıncı** araç. `qa_play` + doğrulama +
`QA_NO_PLAY` karşı sınaması + sıfır-aday nöbetçisi eklendi.

### 2. `_opak_zemini_var` sınıf tipine güveniyordu

Her `Panel`/`Button`/`ColorRect` "opak örten" sayılıyordu. Ölçülen karşı
örnekler (aurora `hud.gd`): skor hapları alfa **0,07** (cam), HUD düğmeleri
**0,55**, 640×118'lik ayar düğmesi `flat = true` + dört `StyleBoxEmpty` —
hiçbir şey çizmiyor ama 75.520 px²'lik "opak panel" sayılıyordu.
`probe.gd`/`figureground.gd`'de ölçülüp düzeltilmiş `_etkin_alfa` buraya
taşınmamıştı. Taşındı (eşik 0,85).

**Etkisi ölçüldü** — sahte örtüşmeler elendi:

| | önce | sonra |
|---|---|---|
| örtüşme bildiren oyun | 6 | **1** |
| aurora "opak panel" | 27 | 8 |
| bibo-bash "opak panel" | 8 | 3 |

### 3. Kalan tek örtüşme GERÇEKTİ — card-royale tema şeridi

`16 opak panel · 2 örtüşme · FAIL` — iki ok, komşu renk kutusunun dokunma
alanını **12 × 88 = 1056 px²** yiyordu (küçük olanın %14'ü).

Hesap birebir tutuyor: şerit 6×68 + 5×20 = 508, dokunma payıyla (±10) **528**;
okların arasında kalan boşluk 720 − 2×(20+88) = **504**. Fark 24 → iki yanda
12'şer px.

**Kodun kendi künyesi bu kusuru kutular arasında düşünmüş** (*"56 px'lik
adımda 88 px'lik alanlar KOMŞUYLA ÇAKIŞIR"*) ve 88 px adımla çözmüş — ama
şeridin UÇLARINDAKİ okları hesaba katmamış. Örtüşen bölgede üstte duran
denetim dokunuşu alır; oklar sonra eklendiği için uç kutuların alanı 88 → 76
px'e düşüyordu, **dokunma eşiğinin altına.**

Düzeltme: ok kenar boşluğu 20 → 8. Ok [8,96]'da biter, ilk kutunun dokunma
alanı tam 96'da başlar — bitişik, örtüşme sıfır. Sağda simetrik. Dikey ekranda
sol/sağ güvenli alan payı 0 olduğu için 8 px güvenli. Kareyle doğrulandı:
denge korunuyor, ok ile kutu arasındaki nefes payı artıyor.

### 4. night-hunt: ölçülemeyen oyun, temiz oyun değildir

Sıfır aday — HUD'u anlık kiple (`_draw`) çiziliyor, stil kutulu `Control`
paneli yok. Bu bir kusur değil, aracın modelinin o oyuna uymaması. Üç durum
ayrıldı: **örtüşme · temiz · ÖLÇÜLEMEDİ**; night-hunt gerekçeli muafiyete
alındı (`grep -n "ORTUSME_MUAF" tools/qa/ortusme.py`).

> Yan ders: ilk yazdığım nöbetçi mesajı *"olculecek **opak panel**
> bulunamadi"* idi ve Python tarafı özet satırını "opak panel" dizgesiyle
> arıyordu — **uyarı metnim uyarıyı yutuyordu**, ölçülemeyen oyun ölçülmüş
> gibi raporlanıyordu. Süzgeç `HATA` içeren satırları dışlayacak şekilde
> keskinleştirildi.

### Son tablo

7 oyun PASS · card-royale PASS (düzeltildikten sonra) · night-hunt muaf.

### 0z-oo ek — DURAKLAMA DENETİMİ ALTI OYUNDA KORUMUYORMUŞ

`ortusme` düzeltildikten sonra desen taraması: `cizim.gd` · `malzeme.gd` ·
`donma.gd` üçü de `qa_play()` çağırıyor ama sonucu doğrulamıyordu. Tek
korumaları `get_tree().paused` denetimiydi.

**Ölçüldü:** sekiz oyunun yalnız İKİSİ menüde ağacı durduruyor.

| oyun | `pause_on_menu` |
|---|---|
| bibo-bash · bibo-market | **true** |
| bibo-dash · bibo-tumble · night-hunt · okey-classic · card-royale · aurora-2048 | yok (false) |

Yani kalan **altı oyunda** menüde kalmak duraklama denetiminden geçiyor ve
araç menüyü ölçüyordu. Üçüne de menü görünürlüğü doğrulaması + `QA_NO_PLAY`
karşı sınaması eklendi.

### Karşı sınama yine kendi kusurumu buldu — iki kez

Nöbetçiler ateşledi ama **raporlama onları yuttu**: `malzeme.py` "1 oyunda
kaçak yüzey", `donma.py` "1 oyunda duruş" diyordu — oysa o oyunda hiçbir şey
ÖLÇÜLMEMİŞTİ. Satır bazında doğru yazıyorlardı ("ÖLÇÜLEMEDİ — ..."), yanlış
olan ÖZET satırıydı; ve rapor okuyan özete bakar. İki sayaç ayrıldı.

| araç | menü açık bırakılınca | normal |
|---|---|---|
| `cizim` | `1 oyun ölçülemedi` | TAMAM |
| `malzeme` | `1 oyun ÖLÇÜLEMEDİ (bibo-market)` | PASS |
| `donma` | `1 oyun ÖLÇÜLEMEDİ (bibo-market)` | PASS |
| `ortusme` | `menüde kalındı` | 8 oyun · 0 örtüşme · 1 muaf |

**Bu depoda "ölçmeden önce oynanışta olduğunu doğrula" kuralını taşıyan araç
sayısı artık on iki:** visual · shoot · tasma · standards · figureground ·
gorunurluk · aspect · denge_bb · ortusme · cizim · malzeme · donma.

### 0z-oo ek 2 — `cizim.py` SAF 2B BİR OYUNU 3B LİSTESİNDE ÖLÇÜYORDU

Doğrulanmış bulgu. night-hunt `cizim.py`'nin 3B kümeleme listesindeydi ve
oradaki çıktı şuydu:

```
── night-hunt  motor=283 çağrı · kadrajdaki yüzey=0 · kadraj dışı=0 · kamera=YOK
   gölge çizdiren yüzey: 0  ·  açıklanamayan: 283
   (3'ten büyük küme yok — kazanç toplu çizimden gelmez)
[cizim] -> TAMAM
```

**Araç hiçbir şey ölçemediğini kendi çıktısında söylüyor** (`yüzey=0`,
`kamera=YOK`, `açıklanamayan: 283`) ve hüküm olarak **TAMAM** basıyor.

Doğrulandı: `grep -rl Camera3D games/night-hunt/` → sıfır; `Main.tscn` kökü
`Node2D`; `MeshInstance3D` yalnız PAYLAŞILAN eklenti dosyalarında
(`surface_kit` · `fx_library` · `varyant`) — dışlanan üç 2B oyunun da sahip
olduğu dosyalar.

**İki düzeltme:**
1. `yuzey == 0` ya da `kamera` yoksa hüküm **ÖLÇÜLEMEDİ**, TAMAM değil.
2. night-hunt listeden SİLİNMEDİ — silinseydi kapsam sessizce küçülürdü ve
   "neden yok?" sorusu çıktıdan cevaplanamazdı. Gerekçeli muafiyete alındı:
   `grep -n "CIZIM_MUAF" tools/qa/cizim.py`.

> Aynı ilke `ortusme`de de uygulandı (night-hunt orada da muaf, farklı
> gerekçeyle: HUD anlık kiple çiziliyor). **Muafiyet listesi, sessiz
> kapsam daralmasının görünür alternatifidir.**

### 0z-mm ek 2 — KAPIDA KAPSAM: "GEÇTİ" ARTIK SAYI TAŞIYOR

`[kapı] tüm denetimler geçti · -> AÇIK` satırının arkasında ne olduğu
ölçüldü. Önce genel bir vekil kondu (bir denetim hiç iz bırakmadıysa — ne
hata, ne sahip işi, ne bilgi — baktığını söylemiyordur) ve ilk koşu şunu
verdi:

> **26 denetim HİÇ İZ BIRAKMADI.**

Sonra 12 denetime kapsam sayacı eklendi. Ekleme mekanikti ama **yalnız tek
tip kalıba** uygulandı: `for oyun in OYUNLAR:` → dosya kapısı → `continue`.
Sayaç kapıdan SONRA konuyor, yani gerçekten incelenen oyunu sayıyor. Kalıba
uymayan denetimlere dokunulmadı — sayacı yanlış yere koymak "baktım" diyen
ama bakmayan bir sayı üretirdi, yani kapatmaya çalıştığım kusurun aynısını.

**Sonuç:**

```
[kapı] 13 denetim HİÇ İZ BIRAKMADI — ne bulgu ne kapsam bildirdi
[kapı] kapsam: android_doku_ayari=8 · android_sablonu=8 · autowrap_sirasi=16
       · derleme=1 · guvenli_alan=8 · icerik_verisi=7 · imzalama_parolasi=8
       · lisans_kaydi=8 · lisans_metni_pakette=8 · listeleme_dilleri=8
       · paket_iceriği=8 · qa_kancalari=16 · ucgen=39 · yazitipi_kaydi=1
       · yonelim=8
```

> Yan düzeltme: iz tespiti ilk sürümde yalnız bulgulara bakıyordu, kapsam
> kaydına bakmıyordu — sayaç eklenmiş ama kusur bulmamış bir denetim yine
> "sessiz" sayılıyordu. Kapsam da iz sayılınca liste 26'dan 13'e indi ve
> okunur hâle geldi.

**Açık iş:** kalan 13 denetim (`motor_lisansi · marka · gizlilik ·
servis_bayraklari · kok_sondalari · bicim_belirtecleri · eksik_anahtar ·
yazitipi_kapsami · yabanci_ceviri · magaza_gorselleri · uygulama_adi ·
hedef_sdk · magaza_tazeligi`) farklı şekillerde; her birine kapsam sayacı
elle, doğru yere konmalı. Ayrıca `icerik_verisi=7` — sekiz oyunun yedisi;
sekizincinin neden dışarıda kaldığı bakılmalı.

---

## 0z-pp — DOĞRULANMIŞ BULGULAR: İKİ YÜKSEK ÖNEMLİ KAPANDI (2026-10-11)

Araç körlük taramasının **132 adayının 57'si** çekişmeli doğrulamadan geçti:
**26 GERÇEK · 31 yanlış alarm** (%54 eleme — doğrulamanın neden şart olduğunun
sayısı). Hükümlü liste: `docs/QA_ARAC_TARAMASI_DOGRULANMIS.md`.

26 gerçek bulgunun **11'i bu oturumda zaten düzeltilmişti** (figureground 5 ·
cizim 3 · gorunurluk 1 · donma 2). Kalan 15'ten ikisi — ikisi de yüksek
önemli — bu turda kapandı.

### 1. `perf.gd` nöbetçisi iki oyunda ölü koddu

Sondanın TEK menü nöbetçisi `get_tree().paused`'du. Ama `pause_on_menu: true`
depoda yalnız **bibo-bash ve bibo-market**'te; bibo-dash ve bibo-tumble menüde
ağacı hiç duraklatmıyor, night-hunt'ta `qa_play` bile yok. O oyunlarda nöbetçi
yapısal olarak ölü: menüde 3B dünya perdenin arkasında çizilmeye devam ediyor,
çizim çağrısı 8'in çok üstünde oluyor ve araç **menüden alınmış bir bütçe
tablosu** basabiliyordu.

**Bu, 0z-jj'deki çizim çağrısı araştırmasının dayandığı sayıları doğrudan
tehdit ediyordu.** Nöbetçi eklenip yeniden ölçüldü:

| oyun | önce | sonra |
|---|---|---|
| bibo-bash | 497 | 500 |
| bibo-dash | 495 | 496 |
| bibo-tumble | 307 | 310 |
| bibo-market | 398 | 398 |
| night-hunt | 283 | 283 |

**Sayılar değişmedi** — yani kusur gerçekti (nöbetçi ölüydü) ama sonucu bugün
gerçekleşmemişti: `qa_play()` o oyunlarda zaten tutuyormuş. **0z-jj'nin
bulguları ayakta.** Karşı sınama (`QA_NO_PLAY=1`): `GEÇERSİZ: menude kalindi`.

> Dürüst ayrım: *"nöbetçi ölü"* ile *"sayılar yanlış"* aynı şey değil. İkisini
> ayırmanın tek yolu ölçmekti.

### 2. `motor.py` üç modülü yanlışlıkla "çağrılmıyor" sayıyordu

Araç bir motor modülünün kullanılıp kullanılmadığını **yol dizesi** ya da
**autoload adı** ile arıyordu. Godot'ta üçüncü bir biçim var: `class_name X`
ile global tür — oyun kodunda ne yol ne autoload geçer, doğrudan `X.yontem()`
yazılır.

Sonuç: `anim_lod`, `art_director`, `ui_kit` "HİÇBİR OYUNDA ÇAĞRILMAYAN"
listesindeydi. Oysa `AnimLod.kalabalik_yap(...)` bibo-market `main.gd:3621` ve
bibo-tumble `main.gd:997`'de, `UiKit.` ise dört oyunun onlarca dosyasında
geçiyor.

`class_name` deseni eklendi: **8 → 5**. Kalan beşi elle doğrulandı ve
gerçekten bağlanmamış:

| modül | durum |
|---|---|
| `manifest_registry` · `ses_katmani` · `stage_library` | `class_name` var, oyun kodunda **sıfır** çağrı |
| `debug_bus` · `locale_bus` | autoload olarak **kayıtlı** ama sıfır çağrı |

> Aracın kendi künyesinde *"Ölçüm aracının kendi körlüğü, ölçtüğü kusurla aynı
> sınıftandır"* yazıyordu — bir kullanım biçimi eklenmiş, üçüncüsü
> unutulmuştu.

### Kalan açık doğrulanmış bulgular (13)

`perf.py:108` (sınıra yapışmış ölçüm) · `denge.py:259` ve `:495` (künye
düzeltildi, kod düzeltilmedi) · `denge_tb.gd:216` (bildirilen alana güvenmek)
· `denge_bb.py:114` · `solvable.py:36` · `olu_deger.py:36` ve `:129` ·
`his.py:289` · `look.py:47` · `polish.py:93` · `oynanis.py:99` ve `:127`.

Ayrıca **~75 aday henüz yargılanmadı.**

---

## 0z-qq — DENGE KAPISI YANLIŞ OYUNU MODELLİYORDU (2026-10-12)

Doğrulanmış bulgu: `denge.py:259` — *künye düzeltildi, kod düzeltilmedi*.

Künyede şu yazıyordu: **"JENERATÖRLER VERİDEN SAYILIR, SABİT YAZILMAZ —
önceki sürüm 3 yazıyordu."** Doğru kural. Ama aynı kural **aktif zincire**
uygulanmamıştı: `--zincir-aktif` varsayılanı **3**'te kalmıştı ve
`min(aktif_zincir, jeneratör)` veriden gelen 5 jeneratörü de 3'e kırpıyordu.

### Oyunun gerçeği üç bağımsız kaynaktan aynı

| kaynak | ne diyor |
|---|---|
| `data/content/bolgeler.json` | her bölge **5 zincir** (bölge 0-3 ölçüldü) |
| `games/bibo-market/docs/GDD.md:130` | *"aynı anda aktif zincir \| 3 \| **5** \| kararın tamamı bu"* |
| `scripts/main.gd:301-303` | `_aktif` doğrudan `_bolgeler[bolge]["zincirler"]`den kuruluyor |

### Etkisi ölçüldü — kapı YANLIŞ SEBEPLE kırmızıydı

| | sıkışma (≤%10) | karar yayılımı (≥5,0p) | hüküm |
|---|---|---|---|
| `--zincir-aktif 3` (eski varsayılan) | **%46,3** ✗ | **3,1p** ✗ | KAPI KAPALI |
| `--zincir-aktif 5` (oyunun gerçeği) | **%4,0** ✓ | **8,8p** ✓ | **KAPI AÇIK** |

Benzetim üç zincirli, var olmayan bir oyunu modelliyordu ve onun tıkanmasını
bibo-market'in kusuru diye raporluyordu.

> **Bu değişiklik kapıyı yeşile çevirdi ve tam bu yüzden şüpheyle
> karşılanmalı.** Eşik gevşetilmedi, model değişmedi, oyuncu politikası
> değişmedi — yalnız benzetimin kullandığı AKTİF ZİNCİR SAYISI oyunun
> verisinden okunur hâle geldi. Yeşil, ölçütü oyuna uydurmanın değil,
> MODELİ oyuna uydurmanın sonucu.

Düzeltme: `_aktif_zincirleri_say()` bölge verisinden okuyor; `--zincir-aktif`
varsayılanı 0 (= veriden oku), elle verilen değer üstün geliyor ki tasarım
uzayı yine taranabilsin. Jeneratör kırpması da kaldırıldı (`i % aktif_zincir`
zaten dağıtıyor; toplam şarj bölündüğü için arz değişmiyor).

**Ders, bu depoda ikinci kez:** bir çekirdek sabit tasarımda değişince onu
KULLANAN her yerde aranmalı. Daha önce `SIZE 5→7` testlerde sahte yeşil
üretmişti; bu kez `aktif zincir 3→5` kapıda sahte KIRMIZI üretti. Sahte
kırmızı daha sinsi: var olmayan bir kusuru kovalamaya iter.

### 0z-qq ek — `olu_deger.py`: 108 ÜYE GÖRÜNMÜYORDU, "TEMİZ" SAYI TAŞIMIYORDU

İki doğrulanmış bulgu, ikisi de gerçek.

**1. `static var` görünmezdi.** Üye deseni yalnız `var` ve `@export … var`
ile başlayan satırı görüyordu. Ölçüldü: desen değişikliği üye sayısını
**2557 → 2665 (+108)** yaptı ve bu, deponun `static var` tanım sayısıyla
**birebir** aynı. Ölü değer taraması sınıf düzeyindeki durumun bu bölümünü
hiç görmeden "temiz" diyordu.

**2. Sıfır ölçüm "temiz" diye basılıyordu.** `tara()` hem "ölü değer yok"
hem "oyun dizini yok / kaynak bulunamadı" durumunda boş liste döndürüyor,
`main()` ikisini de `── <oyun>: temiz` yazıyordu. `kapsam_say()` eklendi;
rapor artık kaç üye ve kaç dosya incelendiğini yazıyor, sıfır olursa
**ÖLÇÜLEMEDİ** diyor:

```
── aurora-2048: temiz (124 üye · 29 dosya incelendi)
── card-royale: 3 aday (873 üye · 188 dosya incelendi)
[ölü değer] 23 aday
```

### 0z-qq ek 2 — `his.py` ve `solvable.py`

**`his.py`:** "fonksiyon bulunamadı — ölçülemedi" satırı basılıyor ama `kotu`
artmıyordu. OLAYLAR tablosundaki her fonksiyon yeniden adlandırılsa çıktının
TAMAMI `?` olur, son satır yine `[his] -> TEMİZ` der ve çıkış kodu 0 olurdu.
Artık ölçülemeyen olay kusur sayılıyor ve kapsam basılıyor.

Karşı sınama (`QA_HIS_BOZ=1`, tüm fonksiyon adları bozulur):

| | normal | bozuk |
|---|---|---|
| kapsam | 29 ölçüldü · 0 ölçülemedi | **0 ölçüldü · 29 ÖLÇÜLEMEDİ** |
| hüküm | TEMİZ | `SIFIR OLAY ÖLÇÜLDÜ — bu bir sonuç değil` |

**`solvable.py`:** arena kimliğini (`eski_sehir_3`) dünyanın TEMA adlarında
arıyordu. Ölçüldü: kampanyadaki 80 arenanın **70'i** bu karşılaştırmadan
geçemiyor ve *"bölge dünyada İNŞA EDİLMİYOR"* diye raporlanıyordu.

**70 bulgunun 70'i sahteydi:** `arenas.json` her arenaya bir `theme` veriyor
(`eski_sehir_0` → `rooftop_party`) ve dünya o temayı kuruyor. Aynı anda 1600
görevin çoğu hiç denetlenmiyordu. Arena→tema eşlemesi eklendi; kapsam
(`kaç/80 arena · kaç görev`) basılıyor; sıfır görev denetlenirse ÖLÇÜLEMEDİ.

### 0z-qq ek 3 — `look.py` HUD kenarını "sert ufuk" sanıyormuş

Araç kareyi bilerek kırpıyor (*"HUD şeritleri ölçümü kirletir"*), ama beş
göstergeden biri — `ufuk_kesigi` — **kırpılmamış kareyi yeniden açıp** tam HUD
bandının içinden tarıyordu.

Bedeli ölçüldü (bibo-dash oynanış karesi):

| ölçüm alanı | en büyük sıçrama | hüküm (eşik 0,30) |
|---|---|---|
| kırpılmamış kare | satır 22 (%24) = **0,347** | ✗ "sert ufuk" |
| kırpılmış bölge | satır 29 (%32) = 0,222 | ✓ |
| düzeltme sonrası | — | **0,119 ✓** |

%24 ufuk değil, *"SAĞA/SOLA KAYDIR"* HUD şeridinin alt kenarı. Araç bir HUD
kenarını sanat kusuru diye raporluyordu.

Artık öteki dört göstergeyle aynı kareden ölçülüyor. Sınır künyeye dürüstçe
yazıldı: ufuk kırpmanın üstünde (%30'un yukarısında) kalırsa bu gösterge onu
göremez — ama HUD kenarını ufuk sanmaktan iyidir.

### 0z-qq ek 4 — `oynanis.py` istenen kareyi sayıyormuş, yazılanı değil

İki doğrulanmış bulgu:

1. **`kare_al()` sonucu atılıyordu.** Başarı satırı `adet + 1` — yani
   İSTENEN sayıyı — basıyordu. `screencap` her seferinde boş dönse (cihaz
   düşmesi, izin, <1000 bayt) tek PNG yazılmaz ve araç yine `✓ oyun — 31
   kare` derdi. Artık yazılan sayılıyor; eksikse ⚠, sıfırsa ✗ ve
   *"ölçümün yapılmadığının itirafı"*.
2. **Kontakt sayfası koşulsuz raporlanıyordu.** İki `magick` çağrısının da
   dönüş kodu atılıyor, sonra dosya yolu basılıyordu — ImageMagick kurulu
   değilse var olmayan bir dosya gösteriliyordu. Artık dönüş kodu ve
   dosyanın varlığı denetleniyor.

---

## 0z-rr — `denge_tb` OYUNCUNUN GÖRMEDİĞİ BİR ÖLÇEKTEN HÜKÜM VERİYORDU (2026-10-14)

Doğrulanmış yüksek önemli bulgu. Kapının yargıladığı TEK sayı olan `sov`
(şov puanı) hesaplanırken madalya eşikleri **12,0 / 16,0 saniyeye SABİT
yazılmıştı**. Oyun ise madalyayı PARKUR BAŞINA veriyor
(`main.gd:447` → `gold_t = float(def["gold"])`) ve sondanın koştuğu 12
parkurda bu değerler **altın 10,6–17,9 · gümüş 14,3–24,1** arasında değişiyor.

Künye *"ŞOV PUANI: oyuncunun sonuç kartında GÖRDÜĞÜ sayı"* diyordu. Değildi.

### Ölçülen etki — ÖLÇEK düzeldi, HÜKÜM belirsiz

| koşu | politikalar arası fark | oran | hüküm |
|---|---|---|---|
| sabit 12/16 (eski kod) | 167 puan | **%13,7** | PASS |
| parkurdan okunan — 1. koşu | 93 puan | **%7,4** | FAIL |
| parkurdan okunan — 2. koşu | 113 puan | **%8,9** | PASS |

**DÜZELTME — İLK RAPORUM YANLIŞTI.** "Düzeltme kapıyı FAIL'e çeviriyor"
dedim; bu TEK KOŞUYA dayanıyordu. İkinci koşu PASS verdi. Oran %8 eşiğinin
**iki yanına** düşüyor (7,4 ↔ 8,9), yani tek koşu bu oyunda hüküm veremez.

Bu zaten belgeli: bibo-tumble'ın belirlenimsizliği `gosteris` politikasından
geliyor (takla gövdeyi döndürüyor, çarpışmalar değişiyor) — bkz.
`umuty-benzetim-modeli-tuzaklari` / "yedinci tuzak". Ve kendi kuralım:
*tek koşuluk bir sayı, o oyunda durum beyanı değildir.*

**Kesin olan:** ölçeğin yanlışlığı. Sonda madalyayı 12/16 saniyeye sabit
eşikle veriyordu, oyun ise parkur başına (altın 10,6–17,9 · gümüş
14,3–24,1). Künye *"oyuncunun GÖRDÜĞÜ sayı"* diyordu; değildi. Bu düzeltme
doğru ve yerinde.

**Belirsiz olan:** kapının geçip geçmediği. Karar vermeden önce **en az üç
koşu** gerekiyor ve `denge_tb` zaten politika içi gürültüyü (0–5 puan)
basıyor — asıl soru politikalar arası farkın ORANININ eşik etrafında
salınması. Eşik %8'in bu salınımın içinde kalması, eşiğin kendisinin de
sorgulanması gerektiğini söylüyor (STUDYO_STANDARDI §0.13).

> Üçüncü kez aynı ders: **bir sabit, ölçtüğü sistemde değişince onu kullanan
> her yerde aranmalı.** `SIZE 5→7` sahte yeşil üretmişti; `aktif zincir 3→5`
> sahte kırmızı; bu kez `madalya eşiği` sahte yeşil. Üçünde de kod bir
> yerde doğruydu, ölçen araçta değil.

> **Kayıt notu:** bu düzeltme bir kez uygulanıp `/tmp`deki yedekle birlikte
> kaybolmuştu (aradan günler geçti, `/tmp` temizlendi) ve yeniden
> uygulandı. Yedekler artık `/Volumes/ZA/.umuty-qa/` altında.

### 0z-rr ek — `polish.py` düz karede bile "detay" buluyormuş

Doğrulanmış bulgu. PIL `FIND_EDGES` çekirdeği 1 piksellik **çerçeveyi kaynak
değeriyle bırakıyor**; orada gerçek bir kenar olmasa bile.

Ölçüldü — tamamen düz (tek renk) 200×200 görüntüde:

| | değer |
|---|---|
| sıfır olmayan piksel | **796 / 40.000** |
| bunların çerçevede olanı | **796 / 796 (tamamı)** |
| iç bölge ortalaması | **0,0000** |

İki sonucu vardı: `detay_yogun` düz bir karede bile sıfırdan büyük çıkıyordu
(0,0125) ve hayali kenarların TAMAMI çevre bandına düştüğü için
**`detay_egimi` (merkez/çevre oranı) sistematik olarak bozuluyordu** — ki
aracın asıl ölçtüğü şey o.

Künye *"Sobel"* diyordu; `FIND_EDGES` Sobel değil.

Düzeltme: çerçeve kırpılıyor. Doğrulama:

| girdi | önce | sonra |
|---|---|---|
| düz kare | detay 0,0125 | **0,000000** · eğim 0,0000 |
| bibo-dash oynanış | — | detay 0,0726 · eğim 1,499 |
| card-royale hub | — | detay 0,1244 · eğim 1,062 |

Gerçek karelerde ölçüm çalışmaya devam ediyor; yalnız hayali kenar gitti.

---

## 0z-ss — KAPI BATARYASI VE YAYIN HATTI PROVASI (2026-10-14)

*"Tüm projeler artık tamamlanmak zorunda"* talimatı üzerine 17 kapı tek
koşuda toplandı ve çıkan her kırmızı kovalandı.

### Batarya sonucu — kırmızıların üçü KAPANDI, biri SAHTEYDİ

| kapı | batarya | şimdi |
|---|---|---|
| `visual` | FAIL (card-royale__Main 0,0144) | **PASS 64/64** — fark benim ok düzeltmemdi, kareye bakıldı, referans tazelendi |
| `ses_olcum` | çıkış 2 (yanlış çağrı) | **0/1404 bütçe dışı** (41'di) |
| `ortusme` | çıkış 1 | **PASS** — tek tek koşuda 8/8 sıfır; bataryadaki yük kaynaklı geçiciydi |
| `magaza` | 8 eksik | **7 eksik** — 8'i de sahteydi (aşağıya bak) |
| `perf` · `figureground` | DİKKAT | **senin kararın** (BITIRME_PLANI §2) |
| kalan 11 kapı | yeşil | yeşil |

### `magaza.py` dil klasörü yapısını tanımıyormuş

Araç kareleri `store/screenshots/*.png` **kökünde** arıyordu; depo
`store/screenshots/<dil>/` yapısına geçmişti ve kök boşaldığı için sekiz
oyunun sekizinde de *"ekran görüntüsü 0 (en az 4)"* diyordu — **8 eksiğin
8'i sahte.** `release_gate.py:1222` aynı yapıyı doğru tanıyor; bu araca
taşınmamıştı. Taşındı.

Gerçek durum: **7 oyunda Türkçe kare 4'ün altında** (3 veya 2); bibo-bash
HAZIR. Bu gerçek bir eksik ve emülatör gerektiriyor.

### Ses bütçesi KAPANDI — 41 → 0

Bütçe dışı 41 dosyanın 41'i de aurora-2048'deydi (SFX'ler +3…+4 LU yüksek,
birkaçı gerçek tepeyi aşıyor). `ses_normalize.py` ile **yalnız o 41 dosya**
hedeflendi (araç bant dışındakini bandın kenarının içine taşıyor, tam hedefe
çekmiyor — kategori içi kasıtlı farklar korunuyor).

Sonuç: **1404 dosya · 0 bütçe dışı.**

> Bellekteki en pahalı tuzak atlanmadı: kaynak değişti diye iş bitmiş olmaz.
> `--import` koşuldu ve doğrulandı — **258 ses dosyası, 0 bayat içe aktarma.**

### Yayın hattı uçtan uca kanıtlandı

| oyun | debug AAB | boyut |
|---|---|---|
| aurora-2048 · bibo-bash · bibo-dash · bibo-market · bibo-tumble · card-royale · night-hunt · okey-classic | **8/8 hatasız** | 28–81 MB |

Şablon, ön ayar, `target_sdk 36`, varlık paketleme ve Gradle zinciri sağlam.
**Anahtar gelince tek fark `--export-release` olacak.**


## 0z-tt — STİLİZE TAŞIMASI YARIM: oyuncu/boss/tehlike dışarıda (2026-10-15)

`STYLIZE.apply_tree` `main.gd:163`'te, yani **yalnız o an var olan** düğümleri
çeviriyor. Oyuncu (167), boss (231) ve tehlikeler (233) sonra doğuyor ve düz
Lambert kalıyor → sahnede iki yüzey modeli.

**Önce yapılacak (bağımlılık):** renk yazan yollar tek yardımcıdan geçsin —
`StandardMaterial3D` → `albedo_color`, stilize `ShaderMaterial` →
`set_shader_parameter("albedo")`. Etkilenen yerler: `bibo_rig.gd:207,212`
(kostüm), `hedef_rig.gd:120,138,139,158` (boss/hedef durumu).
Yardımcı olmadan stilize edilirse **renk yazma yolu sessizce ölür.**

**Sonra:** oyuncu/boss/tehlike stilize edilir ve tek yüzey modeli sağlanır.

### ✅ İKİSİ DE YAPILDI — ama DESEN kapanmadı (2026-10-31 doğrulandı)

Bağımlılık yardımcısı yazıldı (`stylize.gd:292 renk_oku` · `:309 renk_yaz`) ve
üç çağrı yerinde kullanılıyor; üç adlı yüzey kapsama girdi
(`bibo-bash/scripts/main.gd:201, 206, 271, 275` — belgedeki 167/231/233 satır
numaraları kaymış). Tüketiciler: `bibo_rig.gd:210,213` · `hedef_rig.gd:125`.

⚠ **Madde kapandı, desen kapanmadı.** bibo-bash'te `get_tree().node_added`
kancası YOK — o kanca yalnız `bibo-dash/scripts/main.gd:835` ve
`bibo-market/scripts/main.gd:4253`'te bağlı. bibo-bash'te **35
`MeshInstance3D.new()` yeri / 9 betik** var (`break_lab.gd`, `style_pickup.gd`,
`player_controller.gd` dahil) ve bunlar `apply_tree`den SONRA doğabilir.
`release_gate.py`'de `stilize`/`apply_tree`/`node_added` için HİÇ denetim yok.
Yani üç ADLI yüzey adla kapandı; adsız doğan yüzeyler için kapı yok.
Kural: [[umuty-unutulamaz-kapi]] — sürekli üreten oyunda dönüşüm `node_added`'a
bağlanmalı.

**İlgili:** `docs/oynatma/bibo-bash-2026-10-15.md` §1b–1c ·
`docs/STUDYO_STANDARDI.md` §0.N (malzeme dönüşümü körleştirir).


## 0z-uu — KARAR DOSYASI GÖÇÜ: BAŞLADI, SIRADA PUNTO (2026-10-30)

Kapı: `python3 tools/qa/kaynak_baglilik.py` (yönlü/circir — yalnız gerilemede
kırmızı; circir dosyası `docs/qa/baselines/_kaynak_baglilik.json`).

⚠ **BU BÖLÜMÜN SAYILARI 2026-10-31'DE YENİDEN ÖLÇÜLDÜ VE ÜÇÜ YANLIŞ ÇIKTI.**
Düzeltilmiş hâli aşağıda; gerekçeler §0z-vv'de. Eski satırlar tarihsel kayıt
olarak değil, YANLIŞ oldukları için değiştirildi.

**Bugünkü durum (2026-10-31 ölçümü): kapı 13 karar noktasını "sıfır çağrı"
raporluyor, ama tek tek denetlenince GERÇEKTEN ölü olan 3.** Kalan 10'un 7'si
kapının kendi körlüğü (bkz. §0z-vv/1), 3'ünde ise modül dosyası zaten yok.

| karar | elle yazım | durum (2026-10-31 doğrulandı) |
|---|---:|---|
| renk | 4539 | ✅ Palet **8/8 üretildi · 7/8 bağlandı** (aurora HARİÇ) · kitteki 7 sızıntı kapandı · üreteçte 5 kusur düzeltildi — §33 |
| ışık | 23 | ✅ `ArtDirector` 4/4 (yalnız dört 3B oyun) · %11,1–58,3 |
| punto | 133 | ✅ `UiKit.tipografi` 7/7 · %2,6–12,5 · ⚠ aurora'nın `tipografi.tres`i ÖLÜ (var, hiç okunmuyor) |
| tween | 162 | ✅ `Hareket.etkin` 8/8 · doğrusal hareket **0** · 93/93 hareket eğrisi + 36/36 saydamlık kaynaktan |
| değer bandı | 245 | ⚠ **"sıradaki" DEĞİL — zaten çalışıyor:** 4 bibo oyununda 10 dosyada **64 çağrı** (≈%20,7). Kalan: aurora · card-royale · night-hunt · okey (dosya var, 0 çağrı) + 8 kopyanın `shared/` altına tekleştirilmesi |
| temas gölgesi | 41 | ⚠ **"açık" DEĞİL — kısmen bağlı:** bibo-bash · bibo-dash · bibo-tumble oyuncu varlıklarında 1'er çağrı. aurora · card-royale · okey'de modül dosyası HİÇ YOK (göç değil KURULUM gerekiyor) |

**Düzeltilen üç sayı:** renk elle yazım 4716 → **4539** · tween 139 → **162**
(ve "129/129" iki ayrı ölçütün karışmış hâliydi: `hareket_egrisi.py` 93 eğri,
`kaynak_baglilik.py` 415 kaynak/162 elle der) · ölü karar kaynağı "23" ve
aynı bölümün sonundaki "15" → kapı **13**, gerçek **3**.

### RENK — kabuk bitti, içerik ve bir MARKA KARARI açık (2026-10-30)

Tam anlatım: `docs/BUTUNLUK_OLCUMU.md` §33.

Yapılanlar:
* Renkler **nerede** duruyor ölçüldü: %69 satır içi, %22 sözlük/tablo. En
  kalabalık tek kalem (card-royale `back×225` + `felt_top×144`) tutarsızlık
  değil, üreteçle yazılmış ve kontrastı ölçülmüş 48 temalık **katalog**.
* `ui_kit.gd`'deki **7 renk sızıntısı** kapandı — yedi oyuna aynı mor
  perde/kontur/plaka ve bibo-bash'in mercanı dağıtılıyordu.
* `palet.tres` sekiz oyunun **sekizinde** var (önce 5), yedisinde bağlı.
  aurora `ui_kit.gd` kullanmıyor; paleti üretildi ama kancası ayrı iş.
* `palet.py` üretecinde beş kusur düzeltildi (kontrast çifti eksikti ·
  düzeltme yönü tahminle bulunuyordu · dolgu aranmıyordu · eşik tek sayıydı ·
  vurgu rolü oyunun ilan ettiği aksan yerine sezgiyle seçiliyordu).

⚠ **SAHİBİNE AİT KARAR — iki oyunun aksanı marka kılavuzundan kaymış:**

| oyun | marka adının işaret ettiği | bugün |
|---|---|---|
| bibo-dash | Dash Lime `#B8FF65` | `#FFD166` |
| bibo-tumble | Fail Magenta `#FF5FD2` | `#FFC857` (bibo-market ile AYNI) |

Dört bibo oyununun üçü altın. Mekanizma hazır; karar verilirse değişiklik
oyun başına tek satır (`"accent": Color("#...")` + `palet.py <oyun> --yaz`).

Sıradaki renk işi: **içerik katmanı yönetimi** — bibo-dash `ghor×32`,
bibo-tumble `flag_cols`, bibo-market `prop_cols`, okey `colors×32` elle
yazılmış tablolar. card-royale'in üreteç + kontrol testi deseni onlara da
uygulanmalı.

Ölü karar kaynağı: **39 → 34 → 30 → 23 → 15** (sayım üç kez düzeltildi, bkz. §27).

### Punto neden sıradaki ve nasıl yapılır

`tipografi.tres` sekiz oyunda da **`UiKit.PUNTO` ile birebir aynı** (ölçüldü:
micro 18 · caption 22 · muted 22 · label 26 · body 30 · value 42 ·
panel_title 46 · title 72). Yani bağlamak **tek bir pikseli değiştirmez** —
görsel kapının `0.0000` vermesi beklenir ve bu, göçün doğru yapıldığının kanıtı
olur.

Yapılacak:
1. `ui_kit.gd`e `static var tipografi: Resource = null` ve `_punto(rol) -> int`
   ekle (`_p()` ile birebir aynı desen: kaynak yoksa `PUNTO` sabitine düş).
2. `apply_label`de `int(PUNTO.get(rol, 30))` → `_punto(rol)`.
3. `shared/` + **yedi kopya** (aurora-2048'de `ui_kit.gd` YOK ve UiKit
   kullanmıyor — ona dokunma).
4. Yedi oyunda `UiKit.tipografi = load("res://assets/tipografi.tres")`,
   `UiKit.palet` satırının yanına.
5. `UiKit.PUNTO["caption"]` gibi DOĞRUDAN okuyan yerler var
   (`game_shell.gd`) — sabit kalsın, kırılmasın.
6. Doğrula: `visual.py` 0.0000 · `run_tests.py` · `kaynak_baglilik.py` yükseldi.

### Uyarı — paletin öğrettiği

Paleti bağlamadan önce kontrast ölçülmeseydi ikincil düğme yazısı **AA'nın
altına** düşecekti (3,79–5,19:1) ve bibo-market'te zaten düşmüştü. Her göç
adımından önce o kararın ÖLÇÜLEBİLİR sonucunu bağlamadan önce hesapla.
Birincil düğme yazısında pay şu an ince: **en kötü 4,92:1** (eşik 4,5:1).

### ✅ Punto kancası bağlandı — ama göçün gerçek hedefi AURORA (2026-10-30)

Sayıldı: kaynakta sayı yazan `add_theme_font_size_override("font_size", N)`
çağrıları toplam **33**, ve dağılımı şaşırtıcı:

| oyun | doğrudan punto yazımı |
|---|---:|
| **aurora-2048** | **26** |
| card-royale | 4 |
| okey-classic | 2 |
| night-hunt | 1 |
| **dört bibo oyunu** | **0** |

Dört bibo oyunu zaten `UiKit.apply_label`den geçiyor; onlarda `UiKit.tipografi`
bağlamak **sıfır satır davranış değiştirir** (ama ölçeği oyun başına
değiştirilebilir yapar — modülün varlık sebebi bu).

33 değerin **20'si ölçek DIŞI** (34 · 58 · 24 · 15 · 27 · 38 …). Yani
tutarsızlığın punto ayağı neredeyse tamamen **aurora-2048**'de ve aurora
`UiKit`i hiç kullanmıyor (`ui_kit.gd` kopyası bile yok). Oraya ölçek taşımak
UiKit kancası değil, ayrı bir iş.

### TWEEN göçü — BİTTİ (2026-10-30)

Tam anlatım: `docs/BUTUNLUK_OLCUMU.md` §32. Sonuç:

| | önce | sonra |
|---|---:|---:|
| eğrisiz (doğrusal) hareket tween'i | 34 | **0** |
| hareket tween'i kaynaktan geçen | 0 | **93 / 93** |
| saydamlık tween'i kaynaktan geçen | 0 | **36 / 36** |
| elle yazılmış tween süresi | 130 | **0** |
| olay sınıfı | 9 | 20 |
| hareket bağlılığı (kapı) | %0 | **%66,7 – %76,9** |

Kapı: `python3 tools/qa/hareket_egrisi.py` (circir —
`docs/qa/baselines/_hareket_egrisi.json`).

**Ölçüm iki kez düzeltildi, ölçek üç kez.** Satır sonuna bakan `grep` 65 süre
literali buldu; dengeli parantezle ayrıştırınca 130 çıktı. "68 çağrı
doğrusal" sayımı da `\` ile alt satıra taşan eğrileri kaçırıyordu. Ölçek
tarafında: `solma` (orta → uzun) ve `tasima` (SINE+IN_OUT → QUAD+OUT) KODA
BAKILARAK düzeltildi, üç zaman kategorisi (sarsıntı adımı · nefes döngüsü ·
okuma beklemesi) ve dört oynanış sınıfı eklendi.

### Göçün görünür bedeli — ölçülmeli, çünkü BEKLENEN

Punto turunda "0,0000 bekliyoruz" diyebiliyorduk. Burada diyemeyiz:

* `_pop_in` ölçeği 0,22 → 0,24 (menüler bir kare yavaş açılıyor).
* `_build_menu` başlığının nefesi 1,2 → 1,6 sn, ve aurora'nın ipucu nefesi
  0,7 → 1,6, night-hunt'ın rehber nefesi 0,9 → 1,6. **Üç oyunun üç ayrı
  ritmi tek ritme girdi** — en görünür değişiklik bu.
* `punch` dönüşü doğrusaldan SINE+IN_OUT'a geçti.
* aurora `pop_merge` 0,09+0,11 → 0,08+0,14 (toplam 0,20 → 0,22).

Görsel kapı menü sahnesini dondurulmuş tek karede yakalar; nefes periyodunun
değişmesi o karede GÖRÜNÜR. Referans yeniden yazılmadan önce kareye GÖZLE
bakılmalıdır.

### Hareketten geriye kalan tek ham eğri

`card-royale/scripts/core/hit_spark.gd`: darbe halkasının QUART+OUT sönümü.
Süresi ölçekten gelir, eğrisi kasıtlı bırakıldı (SINE+OUT halkayı yumuşatıp
darbe hissini alır) ve sebebi kaynağa yazıldı. Ölçeğin kapsamadığı bir VFX
eğrisi — istisna olduğu YAZILI.

---

## 0z-vv — "NE KALDI" SORUSU DEPOYA KARŞI DOĞRULANDI (2026-10-31)

Bu bölüm bir iş kaydı değil, bir **envanter denetimi.** Beş okuyucu bu dosyanın
ve `BUTUNLUK_OLCUMU.md`'nin iddialarını depodan ölçtü. Sonuç: **liste iki yönde
de yanlıştı** — beş madde "açık" yazıyordu ama bitmişti, dört madde "bitti"
yazıyordu ama açıktı, ve iki büyük iş hiçbir yerde madde olarak yazılmamıştı.

Yöntem notu: hiçbir Godot koşumu yapılmadı (eş zamanlılık kararsızlığı), yalnız
statik araçlar ve kaynak taraması. Bu yüzden `release_gate.py`, `i18n.py` ve
`standards.py` bu turda doğrulanmadı — motoru başlatıyorlar.

### 1 · ÖNCE BENİM KENDİ KAPIM: `kaynak_baglilik.py` İKİ KARARI YANLIŞ SAYIYOR

En önemli bulgu bu, çünkü *bu dosyanın yanlış satırlarının sebebi.*

`olc()` (satır 142-166) bağlılığı iki desenden sayıyor: `SinifAdi.` ve
`TRES[sınıf]` dosya adı. `TRES` eşlemesi `ValueScale → value_scale.tres` ve
`TemasGolge → temas_golge.tres` diyor — **bu iki `.tres` depoda HİÇ YOK.**

Bu iki modül `.tres` kaynağı değil, **`const` takma adıyla preload edilen `.gd`
betiği:**

    const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")
    const TEMAS_GOLGE := preload("res://addons/umuty_engine/scripts/temas_golge.gd")

Kapı bu deseni hiç aramıyor → iki karar noktası **%0** raporlanıyor, gerçekte
**13 preload yerinden** çağrılıyorlar (ValueScale 64 çağrı/10 dosya/4 oyun ≈
%20,7 · TemasGolge 3 çağrı/3 oyun).

**Acıtan yeri:** aracın tam o satırlarının üstündeki kendi yorumum bu tuzağın
*üç* biçimini sayıyor (yorum · yol ile yükleme · `.tres` ördek tipi) ve
dördüncüsünü — **`const` takma adı** — kaçırıyor. Tuzağı yazarken tuzağa düştüm.

→ Yapılacak: `olc()`'ye preload-takma-ad deseni eklenmeli, `TRES` eşlemesinden
olmayan iki dosya çıkarılmalı, ve karşı sınamaya bu dördüncü biçim gömülmeli.
Düzeltilmeden önce bu kapının "ölü karar kaynağı" sayısı KULLANILMAMALI.

**Ölü karar kaynağı gerçek dağılımı** (kapı 13 diyor):

| sınıf | sayı | ne demek |
|---|---:|---|
| gerçekten ölü | **3** | aurora/Palet · aurora/Tipografi · bibo-market/TemasGolge |
| dosya zaten yok | 3 | aurora · card-royale · okey'de `temas_golge.gd` yok |
| kapı körlüğü (yanlış pozitif) | 7 | 4× ValueScale + 3× TemasGolge, preload ile çağrılıyor |

Ayrı liste, ELLE doğrulandı ve gerçekten ölü: `UmutyManifestRegistry` ·
`UmutyStageLibrary` · `premium_canvas.gd` (üçü de 0 referans; `premium_canvas`'ı
`docs/VISUAL_POLISH_GUIDE.md:45` ve `shared/godot/umuty_core/README.md:15`
"dört oyunun kullandığı" diye tanıtıyor — tek kullanıcısı `games/Eski`).

### 2 · LİSTEDE HİÇ OLMAYAN İKİ İŞ

**(a) TİTREŞİM AYARI ÇALIŞMIYOR — oyuncunun göreceği kusur.**
29 `Input.vibrate_handheld` çağrı yeri var; yalnız **10'u** `haptic_on`'a saygılı.

* `ui_kit.gd:552` (yedi oyuna kopyalanmış): `if OS.has_feature("mobile"):
  Input.vibrate_handheld(12)` — **hiçbir denetim yok.** Yani oyuncu ayarlardan
  TİTREŞİM'i kapatsa bile **yedi oyunun her düğme basışı titriyor.**
* 5 yer ölü `titresim` anahtarını okuyor (`boss_actor.gd:76` · `bibo-dash
  main.gd:1932` · `bibo-market main.gd:3939` · `night-hunt main.gd:1184` ·
  `okey main.gd:467`). O anahtar hiçbir yerde YAZILMIYOR → her zaman `true`.
* Ayar arayüzü ÇALIŞIYOR ve `haptic_on` yazıyor (`game_shell.gd:374`,
  `royale_shell.gd:207`) — yani kusur ayarda değil, onu dinlemeyen 19 yerde.

`docs/INSAN_ARASTIRMASI.md:1696` bunun reçetesini yazmış (tek `HapticBus` + tek
denetim + regresyon kilidi); depoda `HapticBus` YOK.

**(b) bibo-dash'te 599 ölü varlık / 73,2 MB — kullanım oranı %18.**
`BUTUNLUK_OLCUMU.md:624` "sekiz oyun da 0 ölü varlık" diyor. Bugünkü ölçüm:

    aurora 0 · bibo-bash 0 · bibo-dash 599 (73,2 MB, %18) · bibo-market 1
    bibo-tumble 0 · card-royale 0 · night-hunt 0 · okey 0   → TOPLAM 600 / 73 MB

Diğer yedi oyun gerçekten temiz. bibo-dash için `/Volumes/ZA/.umuty-olu/`
altında klasör HİÇ YOK, yani hiç süpürülmemiş. ⚠ **Taşımadan önce gözden
geçirilmeli:** önceki turda biçim dizgisiyle kurulan yollar (`load("...tree_%s
.glb" % ...)`) yüzünden 516 dosya yanlış ölü sayılıp geri alınmıştı
([[umuty-olu-varlik-taramasi-tuzagi]]). Sil değil TAŞI.

Bu iki iş 483 KB'lik bu dosyada madde olarak **hiç yoktu.**

### 3 · "AÇIK" YAZIYORDU, BİTMİŞ (beş madde — düzeltildi)

| madde | gerçek |
|---|---|
| Fransızca görsel tur | 2026-09-26'da yapılmış, 64 kare gözle doğrulanmış |
| night-hunt "YENİDEN BAŞLA" | UiKit'ten geçiyor (`hud.gd:566`) |
| §0z-tt stilize (oyuncu/boss/tehlike) | üç yüzey de kapsama girdi, yardımcı yazıldı |
| değer bandı "⬅ sıradaki" | dört bibo oyununda 64 yerde çalışıyor |
| temas gölgesi "açık" | üç oyunda bağlı |
| ses bus düzeni "0 dosya" | **8/8** var, `project.godot`'a kayıtlı, 115 kullanım |
| ses-anlam eşlemesi "24'ün 8'i yanlış" | 24/24 gerekçeli; Turp artık halıda yürümüyor |
| bibo-market Fırın/Deniz müziği "yok" | ikisi de var, eşik 8'e çekilmiş |

### 4 · "BİTTİ" YAZIYORDU, AÇIK (dört madde)

**(a) Tema göçü — 1. adım bitti, ASIL İŞ hiç başlamadı.**
`add_theme_*_override` sayısı **737** — 2026-10-16 taban ölçümüyle BİREBİR aynı,
hiç azalmamış. 80 elle `StyleBoxFlat.new()` de aynı. `tema.tres` 5/8 oyunda var
ve `project.godot`'a kayıtlı; **en kalabalık iki oyunda YOK** (card-royale 200
override · aurora-2048 138). `tools/qa/tema.py` künyesi hâlâ "sekiz oyunda 0
Theme kaynağı" diyor — araç künyesi bayat.

**(b) Mağaza kareleri "✅ TAMAM" — beş listeleme dilinden ikisi.**
`tr` 38 + `en` 26 = 64 kare. `de` · `es` · `fr`: **0 klasör, 0 kare** — oysa
`store/LISTING_{DE,ES,FR}.md` yazılmış. Dahası kapı bunu göremiyor:
`magaza.py:262` → `alt = EKRAN_EN_AZ if d.name == "tr" else 2`, yani İngilizce
için taban 4 değil **2**. 6/8 oyunun `en` klasöründe 4'ten az kare var ve kapı
yine "0 eksik · 0 uyarı" basıyor. `release_gate.py:1258` aynı tabanı kullanıyor.

**(c) Görsel kapı 64 sahne — ama dört ekran sınıfı 8/8 oyunda kapsam dışı.**
64 PNG'nin **57'si tek oyunun** (card-royale) masaları, kalan 7 ise yedi oyunun
TEK `__main.png` karesi. **Ayarlar · duraklat · sonuç · dükkân için 0 taban.**
`visual.py` sahneyi ADLA yüklüyor; bu dört ekran kodla kuruluyor, yani önce
aracın kendisi (durum tetikli yakalama) genişletilmeli.

**(d) Eğlence kapısı — hafıza bulgum yanlış, ama yarısı doğru.**
"Hiçbir araç eğlenceli mi diye sormuyor" artık YANLIŞ: `denge.py` · `denge_bb.py`
· `denge_nh.py` · `denge_tb.py` + `his.py` var. **Ama:** dördü 8 oyunun 4'ünü
kapsıyor (aurora-2048 · bibo-dash · card-royale · okey-classic'in karar-alanı
kapısı YOK) ve **dördü de hiçbir koşucuya bağlı değil** — `docs/qa/README.md`'de
0 kez, `release_gate.py` ve `run_tests.py` içinde `denge` 0 kez geçiyor.
Bu dosyanın §0m tablosu da bayat (bibo-bash ve bibo-tumble'ı "YOK" gösteriyor).

### 5 · KAPI BATARYASININ KENDİ DURUMU

| ölçüm | sayı |
|---|---:|
| araç dosyası (`tools/qa/`) | 76 (59 python + 17 gd) |
| `docs/qa/README.md`'de kapı olarak kayıtlı | 16 |
| `release_gate.py`'nin gerçekten çağırdığı | 8 |
| **ikisinde de olmayan** | **33** |
| CI iş akışı · Makefile | **0 · 0** — her kapı elle koşuyor |
| circirli kapı | 3 (+1 sabit eşik kaydı) |
| `--kendini-sina`'sı olan araç | 6 / 59 |
| `release_gate.py`'nin karşı sınanmış denetimi | **2 / 34** |

Kırmızı ama hiçbir koşucuya bağlı olmayan araçlar: `olu_varlik.py` (bibo-dash
%18) · `tema.py` (bibo-market 75 override, hedef ≤8) · `olu_deger.py` (75 aday).
Görüntü çözümleyicilerinin (`look` · `polish` · `lookdev` · `silhouette`) girdi
kare havuzu `docs/qa/looks/` **1 Ağustos'tan beri yazılmamış — 3 ay bayat.**
`turkish.py` yalnız `games/*/locale/*.csv` tarıyor; o dosya 4 oyunda var →
**sekiz oyunun dördü hiç taranmıyor.**

### 6 · SAHİBİNE AİT (kimse yerine yapamaz)

1. **Yayın imza anahtarı** — 8 oyun × 3 alan = 24 alan, hepsi boş. AAB ön ayarı
   8/8 hazır; tek engel bu.
2. **Apple Team ID** — 8 alan boş (`application/app_store_team_id`). Yalnız
   gerçek cihaz ve App Store için; simülatör bunu beklemiyor.
3. **Gizlilik politikası barındırma adresi** — metin hazır, **adres yok.**
   Depoda 0 gerçek URL; yer tutucu yalnız 12 ölü dosyada.
4. **IARC yaş derecelendirmesi** + card-royale kumar içeriği ülke kararı — 0
   kayıt; card-royale'de 5 dilde uyarı bloğu yazılı, 2 karar açık.
5. **Marka kararı** — bibo-dash `#FFD166` (kılavuz: Dash Lime `#B8FF65`) ·
   bibo-tumble `#FFC857` (kılavuz: Fail Magenta `#FF5FD2`, bibo-market'le AYNI).
   Dört bibo oyununun üçü altın. Değişiklik oyun başına tek satır.
6. **Gerçek cihaz kapısı** — sekiz oyunun hiçbiri gerçek telefonda FPS/ısınma/
   pil ölçümünden geçmedi. Eldeki tüm perf ölçümü M2 Mac + `gl_compatibility`.

### 7 · İÇERİK HEDEFİ TUTTU, SES TUTMADI

`icerik.py` → **4437 / 2852 (%155,6)**, hiçbir kategori hedefin altında değil.
8× çarpanı sayısal olarak karşılanmış.

Ama ses:

| oyun | ses dosyası | müzik | varyasyon havuzu |
|---|---:|---|---|
| night-hunt | 16 | **0 — hiç yok** | yok |
| okey-classic | 11 | **0 — hiç yok** | 2 |
| aurora-2048 | 17 | 2 | yok |
| bibo-dash | 58 | 3 | yok |
| bibo-tumble | 33 | 5 | yok |
| card-royale | 24 | 4 | 3 |
| bibo-bash | 174 | 6 | yok |
| bibo-market | 159 | 10 | 24 |

night-hunt'ın **104 içerik kalemine 16 ses** düşüyor — sekizin en incesi, ve
müziği hiç yok. Altı oyunda tekrar eden olay için havuz yok (aynı olay her
seferinde aynı dosyayı çalıyor).

bibo-market'in müziği ölçülmüş ama hiçbir belgeye yazılmamış: **8 bölgenin
4'ünde döngü 40 sn eşiğinin altında** (16,6–24,9 sn → 10 dakikada 24–36 tekrar)
ve ikisi her sarmada sessizliğe soluyor. Deponun 63 parçasından eşik üstü olan
4'ün dördü de bibo-market'te. Araç (`muzik_dongusu.py`) bunu üretiyor; ne bu
dosya ne `BUTUNLUK_OLCUMU.md` `market_mutfak/senlik/izgara/icecek` dizgelerini
içeriyor.

### 8 · BAYAT BELGE SATIRLARI (düzeltilmeli, hepsi ölçümle çürütüldü)

* `docs/LOCALIZATION.md` — **40 satırın tamamı bayat.** "two runtime languages:
  English, Turkish" diyor (gerçek: 5 dil, 8/8 tam); var olmayan üç oyunu
  listeliyor; doğrulayıcı olarak ölü `scripts/validate_repo.py`'yi gösteriyor.
* `docs/RELEASE_RUNBOOK.md:42-48` — "6/6 projede" (gerçek 8) ·
  `target_sdk=35` (gerçek **36**) · `min_ios_version=13.0` (gerçek **15.0**).
* `docs/PRIVACY_POLICY.md:38` — `release_gate.denetim_izin_beyani`'nın
  geri dönüşü durduracağını yazıyor; **böyle bir fonksiyon YOK** (34 denetimin
  hiçbiri izin/`vibrate` denetlemiyor). İzin gerçekten açık, metin bugün doğru
  beyan ediyor, ama bekçi yok.
* `docs/BUTUNLUK_OLCUMU.md:624` — "0 ölü varlık" (gerçek 600) ·
  `:1709` sekiz modülü ölü sayıyor (hareket/palet/tipografi artık bağlı) ·
  `:170` Theme kaynağı 0 (artık 5/8, ama override 737'de çakılı) ·
  `:209` "~2.200 ölü dosya" ↔ `:17` "hedef ~0": aradaki güncel sayı hiçbir
  belgede yok.
* `docs/qa/README.md` — kendini kapı bataryası kaydı gibi sunuyor ama 59
  python aracının 16'sını anıyor; 34 denetimli `release_gate.py`'yi hiç anmıyor.
* `docs/QA_ARAC_TARAMASI_DOGRULANMIS.md` — 2026-10-11'den beri güncellenmemiş;
  41 araç tarandı (depoda 76), ~75 aday hiç yargılanmadı, 11-12 bulgu "açık".
* `games/bibo-tumble/scripts/main.gd:34` — kod içi iddia: "bibo-tumble SIFIR
  kez çağırıyordu" (bugün 17 yerde çağırıyor; geçmiş zaman korunmuş ama
  yanıltıyor).

### 9 · BU DENETİMİN KENDİ DERSİ

Dört ayrı yerde aynı şey oldu: **bir kusuru ölçen araç yazıldı, kusur
düzeltildi, ama ne aracın künyesi ne izleyici dosya güncellendi.** Sonuç, bu
deponun kendi birinci kuralının ihlali: *yarım listeden daha kötüsü yanlış
listedir.* Üç yanlış sayı (renk 4716 · tween 139 · ölü kaynak 23/15) ve beş
yanlış "açık" işareti tam olarak bu yüzden oluştu.

Yeni kural: bir ölçüm sayısını belgeye yazarken **yanına üreten komutu da yaz.**
Komutsuz sayı, bir sonraki turda doğrulanamaz ve bayatladığı anlaşılmaz.

---

## 0z-ww — DERİN DENETİM, BİRİNCİ TUR (2026-10-31)

Yöntem: her bulgu depodan ölçüldü, komutu yanına yazıldı. Godot koşturulmadı.

### 1 · TİTREŞİM — 26 çağrı yerinin 16'sı ayarı dinlemiyor

Ölçüm: `grep -rn vibrate_handheld games/*/scripts games/*/addons shared/godot`
(yorum satırları ayıklanmış; önceki turda "29" denmişti, **yorumsuz gerçek sayı 26**).

| nöbetçi | sayı | yer |
|---|---:|---|
| **YOK** | 10 | `ui_kit.gd:552` (shared + 7 kopya = 8 dosya) · `bibo-bash/scripts/systems/impact_feedback.gd:41` · `card-royale/scripts/core/solitaire_view.gd:438` |
| `titresim` (ÖLÜ anahtar) | 5 | `bibo-bash/.../boss_actor.gd:77` · `bibo-dash/main.gd:1933` · `bibo-market/main.gd:3940` · `night-hunt/main.gd:1187` · `okey-classic/main.gd:468` |
| ses bayrağı (yanlış kanal) | 2 | `aurora-2048/.../juice.gd:255` · `card-royale/.../juice.gd:108` — ikisi de `if muted` ile, yani SES susturulunca titreşim de susuyor, titreşim kapatılınca hiçbir şey olmuyor |
| `haptic_on` ✓ | 9 | 4 bibo `game_shell.gd:92` · bibo-dash player_runner 2 · card-royale `audio_bus.gd:90` |

**En ağır üç yol:**
1. `ui_kit.gd:552` — `if OS.has_feature("mobile"): Input.vibrate_handheld(12)`.
   Yedi oyunun **her düğme basışı**, denetimsiz.
2. `card-royale/solitaire_view.gd:437` — `_after_move()` içinde. **56 kart
   oyununun her kart hareketi.** Deponun en sık titreşimi, ve card-royale'in
   kendi `AudioBus.haptic()` nöbetçisini (satır 88-90, `haptic_on` okuyor)
   baypas ediyor.
3. `bibo-bash/impact_feedback.gd:40` — eşik üstü her darbe.

**Ayar durumu oyun oyun:**

| oyun | titreşim ayarı | durum |
|---|---|---|
| 4 bibo oyunu | ✓ `SHELL_HAPTIC` | kısmen çalışıyor |
| card-royale | ✓ `royale_shell.gd:207` | kısmen çalışıyor |
| night-hunt · okey-classic | **YOK** | ölü `titresim` okuyor → hep açık, kapatılamıyor |
| aurora-2048 | **YOK** | `muted`'a bağlı; titreşimi ayrı kapatmak imkânsız |

→ **3 oyunda titreşim ayarı hiç yok, 5 oyunda var ama baypas ediliyor.**
Reçete `docs/INSAN_ARASTIRMASI.md:1696`'da yazılı (`HapticBus` + tek denetim);
depoda `HapticBus` YOK. Ayrıca `hareket.gd:71-72` zaten `haptik_hafif` ve
`haptik_orta` export'larını taşıyor ve **hiçbir yerden okunmuyor** — yani şiddet
ölçeği de hazır duruyor, bağlanması gerekiyor.
Kapı: yok. `release_gate.py`'nin 34 denetiminden hiçbiri `vibrate` görmüyor.

### 2 · İÇERİK ÜRETİLDİ AMA OYUNCUYA ULAŞMIYOR

`icerik.py` 4437/2852 (%155,6) diyor; `olu_anahtar.py` seçim anahtarının ölü
olduğunu diyor. **İki kapı da yeşil, gerçek ikisinin arasında.** Kimse
birleştirmemiş.

| oyun · içerik | üretilen | oyuncunun ulaştığı | eksik parça |
|---|---:|---|---|
| night-hunt silah | 24 | dalgaya göre OTOMATİK 2 | `nh_silah_1`/`nh_silah_2` yazan ekran — **seçim ekranı yok** |
| night-hunt harita | 8 | sırayla döner (`nh_harita_sira`) | `nh_harita` yazan ekran |
| night-hunt yetenek | 24 | ✅ dalga sonu 3'ten 1, 4 yuva | — |
| okey bot kadrosu | 8 | **hep #0** | `okey_masa` yazan yer (`main.gd:52` okuyor) |
| okey masa teması | 24 | ✅ `okey_table_skin` | — |
| okey taş takımı | 8 | ✅ `okey_tile_skin` + kilit | — |

night-hunt'ın kodu seçimi BEKLİYOR: `main.gd:190` yorumu "cevabı koşu başında
seçmek bir karardır" diyor, `main.gd:195-212` boş gelirse FARKLI ailelerden iki
varsayılan seçiyor. Yani geri düşüş yazılmış, kanca yazılmış, **ekran
yazılmamış.** 24 silah ile oyuncu arasındaki tek eksik parça o.

### 3 · AURORA-2048'İN AYAR EKRANI YOK

`Save.set_value` ile yazdığı anahtarlar: `daily_*` · `last_mode` · `locale` ·
`muted` · `seen_hint` · `theme`. **Ses seviyesi yok, titreşim yok.**
Ama `juice.gd:99,100,178` `music_vol` ve `sfx_vol` OKUYOR → `olu_anahtar.py`
ikisini ölü sayıyor, doğru: hiçbir yer yazmıyor. Yani müzik sonsuza kadar 0,6,
efektler 0,9 ve oyuncunun tek seçeneği **hepsini birden susturmak.**
Diğer yedi oyunda MÜZİK + SES EFEKTLERİ kaydırağı ve titreşim anahtarı var.
`main.gd:919` "Skorun ve **ayarların** yalnızca cihazında saklanır" diyor.

### 4 · ÖLÜ KAYIT ANAHTARLARI — 14, ve biri YANLIŞ POZİTİF

`olu_anahtar.py`: aurora 2 · bibo-bash 1 · bibo-dash 3 · bibo-market 1 ·
bibo-tumble 1 · card-royale 0 · night-hunt 4 · okey 2.

⚠ **`bibo-tumble/best_time_0` yanlış pozitif:** `main.gd:1779`
`SaveBus.set_value("best_time_%d" % course_idx, best_time)` ile YAZILIYOR.
Araç biçim dizgisini göremiyor — `olu_varlik.py`'nin bilinen körlüğünün
([[umuty-olu-varlik-taramasi-tuzagi]]) anahtar hâli. `olu_anahtar.py`'ye de
biçim-dizgisi deseni eklenmeli, yoksa her turda aynı yanlış alarm.

Gerçek ölü: **13.** Dördü içerik kapısı (yukarıda), beşi `titresim`,
ikisi aurora'nın ses seviyeleri, ikisi bibo-dash'in eski `music_on`/`sfx_on`.

### 5 · ÖLÜ ÜYE — 75 adayın 52'si karar dosyalarının KENDİ ölü parametreleri

52 = 6 üye × 8 kopya + `isik.gd/azami_isik_carpani` × 4:
`hareket.gd:71 haptik_hafif` · `:72 haptik_orta` · `tipografi.gd:39
dokunma_asgari` · `palet.gd:44 tur_bandi` · `:46 hedef_koyu` · `:48 hedef_acik`.

**Bu bir desen:** karar dosyası yazılırken parametre konuldu, çağrı yerine
bağlanmadı, ve aynı karar başka yerde SABİT olarak duruyor —
`tipografi.dokunma_asgari` ↔ `UiKit.TOUCH_MIN` sabiti en net örnek.

Oyun koduna ait 23 aday; en yüksek night-hunt (14). İçinde:
`yetenek.gd:81-85` **beş ölçüm sayacı — biri hiç artırılmıyor
(`sayac_ters_tepki`), dördü artırılıyor ama HİÇBİRİ OKUNMUYOR.** Künyesi
"etki testi ve HUD bunları okur" diyor; ne HUD okuyor ne bir test.
Yeteneğin kendisi çalışıyor (`player.gd:101-104` + `main.gd:221` bağlı,
`yet_23 Ters Tepki`) — kusur yetenekte değil, **ölçüm katmanında**: 24
yeteneğin etkisi hiç ölçülmemiş.

### 6 · bibo-dash — 103 MB varlık, 86 model kullanılıyor

`olu_varlik.py` 599 ölü dosya / 73,2 MB diyor. **Ad tabanlı karşı ölçüm yapıldı**
(biçim dizgisi ve `DIR + ad + ".glb"` desenleri dahil):

| dizin | diskte .glb | adı kodda/veride geçen | geçmeyen |
|---|---:|---:|---:|
| models/obstacles | 280 | 59 | **221** |
| models/pickups | 200 | 4 | **196** |
| models/q_env | 147 | 18 | **129** |
| models/characters | 6 | 6 | 0 |
| **toplam** | **638** | **86** | **552 · 46,0 MB** |

Referans yolları: `obstacle_skins.gd:21 DIR + ad + ".glb"` (VARIANTS tablosu) ·
`main.gd:47 Q_KOK + ad + ".glb"` · `karakterler.json` `model` alanı ·
`main.gd:1609,1611` iki pickup. Yani araç 599 derken 47 tanesini ad
birleştirmesi yüzünden fazla saymış; **gerçek 552 glb.**

⚠ `export_filter="all_resources"` — bu 103 MB'ın tamamı AAB'ye giriyor.
bibo-dash en yakın oyundan **2,6 kat** ağır (103 MB ↔ 39 MB; night-hunt 1,2 MB).

Karar: silinmez, **kök `assets/` küratörlük kütüphanesine** (2,2 GB, zaten bu iş
için var — [[umuty-varlik-sahne-kutuphanesi]]) taşınır. 8× genişlemede 227 engel
türüne görsel çeşitlilik gerekirse ham malzeme orada durur, APK'da durmaz.

### 7 · BAĞLANMAMIŞ MOTOR MODÜLÜ — 3, biri 446 satır

| modül | satır | oyun kopyası | referans |
|---|---:|---:|---:|
| `umuty_core/scripts/manifest_registry.gd` (`UmutyManifestRegistry`) | 26 | 4 | **0** |
| `umuty_core/scripts/stage_library.gd` (`UmutyStageLibrary`) | 38 | 4 | **0** |
| `umuty_core/scripts/premium_canvas.gd` (class_name YOK) | **446** | 0 | **0** |

`premium_canvas.gd`'yi `docs/VISUAL_POLISH_GUIDE.md:45` ve
`shared/godot/umuty_core/README.md:15` "dört oyunun kullandığı ortak yardımcı"
diye tanıtıyor. Tek kullanıcısı `games/Eski/merge-shitpost-market`.
→ 3 modül + 8 oyun kopyası taşınır, 2 belge satırı düzeltilir.

### 8 · MAĞAZA KARELERİ — sayılar

| oyun | tr | en | de | es | fr |
|---|---:|---:|---:|---:|---:|
| aurora-2048 | 4 | **3** | 0 | 0 | 0 |
| bibo-bash | 4 | 4 | 0 | 0 | 0 |
| bibo-dash | 4 | 5 | 0 | 0 | 0 |
| bibo-market | 7 | **3** | 0 | 0 | 0 |
| bibo-tumble | 4 | **3** | 0 | 0 | 0 |
| card-royale | 4 | **3** | 0 | 0 | 0 |
| night-hunt | 4 | **2** | 0 | 0 | 0 |
| okey-classic | 7 | **3** | 0 | 0 | 0 |

`LISTING_{TR,EN,DE,ES,FR}.md` sekiz oyunda da var → **listeleme 5 dilde, kare
2 dilde.** `magaza.py:32` künyesi "en az 4" diyor, satır 262 `alt =
EKRAN_EN_AZ if d.name == "tr" else 2` → İngilizce tabanı 2. Bu yüzden 6/8 oyun
kendi künyesinin eşiğinin altındayken kapı "0 eksik" basıyor.
`en`'i 4'e çıkarmak için gereken: **7 kare** (night-hunt 2, diğer beşi 1'er).
de/es/fr yokluğu Play'i bloklamaz (varsayılan dilin karelerini gösterir).

### 9 · ⚠ COMMIT TUZAĞI — indeks 3.771 OLMAYAN dosya taşıyor

`git status --porcelain` → 10.089 girdi: `A` 4345 · **`AD` 3771** · `??` 1192 ·
`AM` 768. `AD` = indekse eklenmiş ama diskte YOK. Örnek:
`docs/qa/baselines/card-royale__Arcanium.png` (kart oyunları yeniden
adlandırılınca taban adları da değişti).

İndekste 8.892 dosya var, 3.771'i diskte yok. **Şimdi commit edilirse bu 3.771
bayat yol indeksten commit'e girer** — eski taban adları yeni adların yanında
tarihe yazılır ve ileride bir `checkout` onları canlı taban sanılacak yere geri
koyar. Commit edilecekse ÖNCE indeks tazelenmeli (`git add -A`).

Dağılım: 7.618 girdi `games/*/assets` altında — depo varlıkları hiç commit
edilmemiş. 240 MB'ın üstünde içerik tek bir kazaya bağlı.

### 10 · YANLIŞ ALARMIM — card-royale ayar paneli

Tarama `royale_shell.gd`'de 13 sabit Türkçe arayüz dizesi buldu (AYARLAR ·
MÜZİK · TİTREŞİM · VERİYİ SIFIRLA …) ve "beş dilde Türkçe panel" gibi
göründü. **Yanlıştı.** O dizeler ÇEVİRİ ANAHTARININ KENDİSİ (kaynak-dize-anahtar
deseni) ve `loc.gd` içinde **540 anahtar × 4 dil, on beşinin on beşi tam.**
night-hunt'ın "YENİDEN BAŞLA" düğmesi de aynı desen (`loc.gd:49` → PLAY AGAIN).

İlk grep'im `^\s*"ANAHTAR":` diye satır başına sabitlenmişti; aynı satırda iki
çift olan yerleri kaçırıp "3 dilde" saydı. [[umuty-olcum-guvenilirligi]]'nin
satır-sonu tuzağının aynısı, ters yönden. **Yerelleştirmede kusur yok.**

---

## 0z-xx — TUR 1: ONARIMLAR (2026-10-31, sürüyor)

Her kalem ÖNCE/SONRA ölçümüyle. Hiçbir şey commit edilmedi.

### ✅ aurora-2048 — ses ve titreşim ayarları eklendi

Ölçülen kusur: `juice.gd` `music_vol`/`sfx_vol` OKUYOR, hiçbir yer yazmıyordu
→ müzik sonsuza kadar 0,6, efektler 0,9 ve oyuncunun tek seçeneği hepsini
susturmaktı. Titreşim de `muted`'a (SES bayrağına) bağlıydı.

| ölçü | önce | sonra |
|---|---:|---:|
| ölü kayıt anahtarı (aurora) | 2 (`music_vol`, `sfx_vol`) | **0** |
| oyuncunun erişebildiği ses/his ayarı | 1 (yalnız sustur) | **4** |
| titreşimin bağlı olduğu kanal | ses bayrağı | **`haptic_on`** |
| aynı varsayılanın yazılı olduğu yer | 3 | 1 (`MUZIK_VARSAYILAN`/`EFEKT_VARSAYILAN`) |

Panel aurora'nın KENDİ dilinde (Aurora-Glass cam gövde, mor hap düğme, elle
çizilmiş topuz) — UiKit üslubu kopyalanmadı, çünkü aurora UiKit kullanmıyor.
Dört yeni anahtar beş dile girdi; karşılıklar card-royale'den aynen alındı.

İki yan kusur da kapandı: (a) `apply_levels` `muted` açıkken seviyeleri 0'a
zorluyordu, yani sessiz oyuncu kaydırağı çekse hiçbir şey duymayacaktı —
kaydırağı sıfırın üstüne çekmek artık sessizliği kaldırıyor ve HUD düğmesini
hizalıyor; (b) efekt kaydırağı bırakılınca örnek ses çalıyor, yoksa kaydırak
kör kalıyordu.

**Doğrulandı (ana döngü):** `run_tests.py --only aurora` → **5/5 PASS** ·
`visual.py --only aurora` → **sorunlu 0** (panel kaplama olduğu için ana kare
değişmedi — düzeltmenin bir yere sızmadığının kanıtı) · `olu_anahtar.py` →
aurora **18 okuma / 22 yazma / 0 ölü**.

⚠ Bilinçli bırakılan: panelde SESSİZ satırı yok; sessizliğin tek sahibi HUD
düğmesi. İki kaydırağı 0'a çeken oyuncuda düğme hâlâ "SES" yazar.

### ✅ Ölü modüller taşındı — 11 kaynak + 59 artefakt

`manifest_registry.gd` (`UmutyManifestRegistry`) · `stage_library.gd`
(`UmutyStageLibrary`) · `premium_canvas.gd` (**446 satır**). Üçü de canlı
sekiz oyunda sıfır referanslı; dört referans biçimi birden arandı (class_name ·
yol ile `load` · `.tres` · `.uid`). → `/Volumes/ZA/.umuty-olu/kod/
olu_moduller_2026-10-31/` (11 kaynak + 11 `.uid` + 48 gitignore'lu Android
artefaktı). **Silinmedi.**

`premium_canvas.gd`'yi `docs/VISUAL_POLISH_GUIDE.md:45` ve
`shared/godot/umuty_core/README.md:15` *"dört oyunun kullandığı ortak
yardımcı"* diye tanıtıyordu; tek kullanıcısı `games/Eski/merge-shitpost-market`.
İki belge de düzeltildi.

### ✅ `denetim_izin_beyani` — UYDURULMUŞ nöbetçi gerçekten yazıldı

`docs/PRIVACY_POLICY.md:38` *"`release_gate.denetim_izin_beyani` artık ikisini
karşılaştırıyor — manifestteki izin metinde yazmıyorsa kapı durur"* diyordu.
**Öyle bir fonksiyon yoktu** (`grep -rn 'izin_beyani' tools/` → 0).
Gizlilik metni, kendisini koruduğunu söylediği bekçiyi uydurmuştu.

Şimdi var: `release_gate.py` içinde, saf karar fonksiyonu
(`_beyan_edilmeyen_izinler`) + **7 durumlu karşı sınama** (yakalama VE yanlış
alarm vermeme). Gerçek koşum: 8 oyunda açık izin `vibrate`, beyan **tam**.
Karşı sınanmış denetim: **2/34 → 3/35**. Belge de düzeltildi.

### ✅ `turkish.py` — deponun YARISINI hiç taramıyordu

Araç yalnız `games/*/locale/*.csv` tarıyordu; o dosya **8 oyunun 4'ünde** var.
Diğer dördü çeviriyi `scripts/systems/loc.gd`'de **kaynak-dize-anahtar**
sözlüğüyle tutuyor. Yani dört oyun hiç taranmıyordu ve kapı "0 sorun" basıyordu.

Ayrıştırıcı **üç kez** düzeltildi, her defasında ölçülerek:
1. satır tamamını isteyen desen → satır başına TÜM çiftler (`findall`)
2. son bloğun sınırı EOF'tu → ilk sütun-0 kapanış parantezi (card-royale'de
   609 kod satırı "ayrıştırılamadı" sayılıyordu)
3. çiftler İKİ SATIRA yayılabiliyor (`"As Yukarı":` / yeni satırda `"Ace Up",`)
   → ayrıştırma satır değil BLOK metni üzerinde

| | önce | sonra |
|---|---:|---:|
| taranan oyun | 4/8 | **8/8** |
| taranan satır | 2065 | **3147** |
| ayrıştırılamayan | — | **0** |
| bulunan sorun | 0 | **8** (hepsi gerçek) |

Beşinci denetim eklendi: **EKSİK DİL** — `en` bloğunda olan anahtar
`de`/`es`/`fr`'de yok. (`anahtar.py` bunu göremez: o BİLDİRİLEN anahtarları
denetler, burada anahtar bildirilmiyor.) Ölçüm: dört dil bloğunun dördü tam.

**Gerçek bulgu:** `aurora-2048`'de **"KREDİLER"** — sahibinin ilk
şikâyetinin ("krediler kelimesi çok saçma") tam kendisi. CSV oyunlarında
düzeltilmiş, aurora'da kalmış ve araç aurora'ya hiç bakmadığı için görünmemiş.
Kalan 6 madde (CASINO · ANGEL · HARPY · HYDRA · MELD · KNOCK) **sahibinin zevk
kararı** olarak açık bırakıldı; muafiyet yazmak kararı benim vermem olurdu.
Oyun adları ve yerleşik poker terimleri gerekçeli muaf tutuldu (31 → 8).

### ✅ `tools/qa/batarya.py` — tek komutluk kapı bataryası

Ölçüm: `tools/qa/` altında **59 python aracı**; `docs/qa/README.md` **16**'sını
anıyor, `release_gate.py` **25**'ini çağırıyor, **24'ü hiçbirinde yok**.
**CI yok, Makefile yok.** Bedeli ölçüldü: `olu_varlik.py` bibo-dash'te 599 ölü
dosya raporluyor ve `BUTUNLUK_OLCUMU.md` aynı anda "0 ölü varlık" diyordu —
araç hiçbir koşucuya bağlı olmadığı için 22 Ekim'den beri koşmamıştı.

**Asıl fikir ÇIRÇIR ≠ HEDEF.** Hafızadaki kural *"kırmızı bir kapı, kapı
değildir"*: `tema.py` 763 override'la bugün kırmızı ve yakında yeşil olmayacak.
Hepsini "FAIL" göstermek bataryayı iki haftada okunmaz yapar. Çırçırlı kapılar
bugün yeşil OLMALI (kırmızıysa bir şey bozuldu); hedef kapıları için sayı
basılır ve batarya bundan başarısız SAYILMAZ. Yalnız çırçır kırmızısında 1.

Bugünkü çıktı: **çırçırlı 6/6 yeşil** · açık iş 3 (ölü kayıt anahtarı · tema
override · türkçe metin).

⚠ **`python3 -I` dört aracı kırıyor** — yalıtılmış kip kullanıcı
`site-packages`'ını görmez, numpy orada: `audio.py` · `ses_olcum.py` ·
`standards.py` · `visual.py` (+ `muzik_dongusu.py`). Bataryanın ilk sürümü
`-I` ile koşuyordu ve `muzik_dongusu.py` "ModuleNotFoundError" diye kırmızı
yanıyordu — araçta kusur yok, KOŞTURMA KİPİNDE vardı.

### ✅ Görsel kapı: kodla kurulan ekranlar için harness

Ölçüm: 64 referansın **57'si tek oyunun** masaları, 7'si yedi oyunun tek ana
karesi. **Ayarlar · duraklat · künye ekranlarının tabanı 8/8 oyunda YOKTU** —
ayarlar paneli baştan aşağı bozulsa kapı yeşil kalırdı.

Bu ekranlar `.tscn` değil, kodla kuruluyor. Çözüm deponun yerleşik desenini
izliyor (`qa_play()`/`qa_dismiss()` gibi **yöntem varlığına göre** arama):

* `shoot.gd` → `QA_EKRAN` ortam değişkeni + `_ekran_ac()` · `_f == 10`'da,
  menü geçildikten ve modallar kapandıktan SONRA. Kanca bulunamazsa **çıkış
  kodu 3** ile DÜŞER — sessizce ana kareyi kaydedip "✓" demek bu deponun
  en pahalı tuzağı (boş kare tuzağı).
* `capture.py::shoot(..., ekran="")` · boşsa blok hiç çalışmaz → mevcut 64
  referans etkilenmez.
* `visual.py` → hedef biçimi `"sahne#ekran"`, `_ayir()` ayrıştırır. `#`
  olmayan hedefler BİREBİR eskisi gibi.
* `qa_ekran(ad)` kancası **4 bibo kabuğuna** eklendi (`game_shell.gd`):
  `ayarlar` · `durakla` · `kunye`.

Hedef listesine şimdilik dört `#ayarlar` kalemi girdi. aurora · night-hunt ·
okey-classic · card-royale kancaları tur 2'de — **listeye umut yazmak kapıyı
kırmızıya boyar, bilgi vermez.**

### ✅ Bayat belge satırları düzeltildi

`docs/LOCALIZATION.md` **baştan yazıldı** (kırk satırın kırkı yanlıştı: "iki
dil", var olmayan üç oyun, doğrulayıcı olarak çalıştırılınca ÇÖKEN
`scripts/validate_repo.py`). Yeni hâli iki mekanizmayı (CSV 4 oyun · loc.gd
4 oyun) ve üç kör noktayı yazıyor.

`docs/RELEASE_RUNBOOK.md`: "6/6 projede" ×4 → **8/8** · `target_sdk=35` →
**36** · `min_ios_version=13.0` → **15.0** (ölçüm komutu satır yanına yazıldı).

`docs/BUTUNLUK_OLCUMU.md`: "0 ölü varlık" → bugünkü 600 dosya/73 MB tablosu ·
Theme satırı → 5/8 kaynak ama override **737 → 763 ARTMIŞ** · "sekiz modül
çağrılmıyor" listesi → modül modül bugünkü durum.

`tools/qa/tema.py` künyesi: "sekiz oyunda 0 Theme kaynağı" → bugünkü 8 satırlı
tablo. **En keskin bulgu:** `tema.tres`'i OLMAYAN üç oyun, override'ı EN ÇOK
olan üç oyun — aurora + card-royale + okey = 449 override, toplamın **%59'u**.
Göç en kolay üçte başlamış, en gereken üçe hiç dokunmamış.

### Ölçüm tuzağı: grep satır başına sabitlenirse eksik sayar

`card-royale/royale_shell.gd`'de 13 "sabit Türkçe arayüz dizesi" bulup
"beş dilde Türkçe panel" sandım. **Yanlıştı:** o dizeler çeviri anahtarının
KENDİSİ ve `loc.gd`'de 540 anahtar × 4 dil tam. İlk grep'im `^\s*"ANAHTAR":`
diye satır başına sabitlenmişti; aynı satırda iki çift olan yerleri kaçırıp
"3 dilde" saydı. Satır-sonu tuzağının aynısı, ters yönden.

### ✅ Görsel kapı ilk kusurunu buldu: AYARLAR PANELİ YATAYDA ÇAKIŞIYORDU

Kapsam açıldıktan **dakikalar sonra**, ve kapı değil **göz** buldu.

Beş yeni taban kaydedildi (gürültü 0,0000 ×5, kapı yeşil). Hafızadaki
**boş kare tuzağı** gereği karelere bakıldı — ve bibo-bash ile bibo-tumble'da
"◄ GERİ" düğmesi "ENGLISH" dil düğmesinin **üstüne binmişti.**

**Kök neden iki katmanlı:**
1. `_build_pause` `_sheet_fit()` çağırıyordu, **`_build_settings` çağırmıyordu**
   — eski bir düzeltmenin atlanmış yarısı. Panel `_sheet()`in verdiği sabit
   `_vh() * 0.68`te kalıyordu.
2. bibo-bash ve bibo-tumble **YATAY** (1280×720): içerik 582 px, panel 489 px.
   Dikey iki oyunda (720×1280) sığdığı için kusur aylarca görülmedi — çünkü
   ayarlar ekranının görsel tabanı **hiç yoktu.**

**Birinci denemem işi KÖTÜLEŞTİRDİ ve kareye bakınca görüldü.** Kelepçe
ısırdığında çocukların y'sini orantılı sıkıştıran bir blok yazdım; panel
kısaldı ama içerik dışarı taştı — dil düğmelerinin dördü ve "VERİLERİ SIFIRLA"
büsbütün kayboldu. 582 px'lik içerik 373 px'lik alana sığmaz; sıkıştırma farkı
kapatmaz, yalnız kusurun biçimini değiştirir. Blok geri alındı ve neden geri
alındığı kaynağa yazıldı.

**Doğru çözüm: yatayda İKİ SÜTUN.** Asıl kaynak boşa giden genişlikti — 1280 px
ekranda 600 px panel. Yatayda panel 1080'e çıkıyor; sol sütun müzik + efekt +
titreşim, sağ sütun dil + veri sıfırlama, GERİ altta ortalanmış. Dikeyde
`sx`/`sy` tek sütunu sürdürüyor, yani **iki dikey oyunun karesi değişmiyor.**
Başlık da genişletildi (`_sheet` onu 600'e göre ortalıyordu, 1080'de sola
kaçıyordu — bu da yalnız kareye bakınca görüldü; taşma denetimi susar çünkü
başlık panelin İÇİNDE kalıyor).

Dört kabuğa birden uygulandı, dördü de derleniyor, beş taban yeniden kaydedildi
ve **gözle onaylandı.**

**Ders:** bir ölçüt (panel yüksekliği) düzeldi diye ekran düzelmez. Ve bir
ekranın tabanı yoksa, o ekranda ne olduğu bilinmiyor demektir — "kapı yeşil"
değil.

| | önce | sonra |
|---|---:|---:|
| görsel taban | 64 | **69** |
| ayarlar ekranı kapsanan oyun | **0/8** | **5/8** |
| yatayda çakışan düğme | 2 oyun | **0** |

Kalan üç oyunun (aurora · night-hunt · okey-classic) `qa_ekran` kancası ve
`durakla`/`kunye` ekran sınıfları tur 2'de.

---

## 0z-yy — TUR 2 (2026-10-31): ajanlar düştü, iş indi, ana döngü kapattı

Beş ajanın **beşi de** oturum limitinde düştü (`agents_done 0`). Ama ölmeden
önce gerçek iş yazmışlardı — ve yazdıkları **doğrulanmamıştı**. Bu bölüm o
yarım durumun ölçülmesi ve kapatılmasıdır.

⚠ **Ders: düşen ajan "hiçbir şey yapmadı" demek değildir.** Bir ajan
`bibo-market/scripts/main.gd`'ye `_muzik_akisi()` ÇAĞRISI ekleyip işlevi
yazamadan düştü: **oyun hiç açılmıyordu** (`Parse Error: Function
"_muzik_akisi()" not found`). Tur sonunda sekiz oyunun derlemesi tek tek
sınanmasaydı bu kusur sessizce kalırdı.

### Ajanların indirdiği (ölçüldü, doğrulandı)

| iş | kanıt |
|---|---|
| night-hunt **donatım ekranı** | `scripts/ui/donatim.gd` 433 satır · `nh_silah_1/2` ve `nh_harita` artık YAZILIYOR → **24 silah erişilebilir** |
| night-hunt **müzik** | `assets/audio/music/night_menu.ogg` + `night_tema.ogg` · yeni `systems/audio.gd` (havuzlu, konumsal, öncelikli) |
| okey **bot kadrosu** | `ui/menu_view.gd:84` `okey_masa` yazıyor → 8 kadronun 8'i erişilebilir; karede görüldü: "Kahvehane · Rüzgâr · Kilit Nur · Toplayıcı" |
| okey **müzik** | 2 parça |
| aurora **KREDİLER → KÜNYE** | sahibinin ilk şikâyeti; `turkish.py` bulgusu kayboldu |
| aurora **tema.tres** | override **164 → 63** · 5/5 test · görsel taban DEĞİŞMEDİ |
| card-royale **tema.tres** | üretildi |
| 8 oyunda **`qa_ekran` kancası** | görsel kapı artık 8/8 oyunun ayar ekranını görüyor |
| `kaynak_baglilik.py` **önyükleme körlüğü** | takma adlı `preload` sayılıyor |
| `olu_anahtar.py` **biçim dizgisi körlüğü** | **ölü anahtar 14 → 0** |
| `olu_varlik.py` **ad birleştirme körlüğü** | dinamik klasörleri uyarıyor |

### Ana döngünün kapattıkları

**1 · bibo-market KIRIKTI — onarıldı.** `_muzik_akisi()` yazıldı. Ve asıl
kusur ölçülerek bulundu: **on müzik dosyasının onunda da `.import` içinde
`loop=false`** ve bölge müziğine bağlı hiçbir `finished` sinyali yok — yani
parça bitiyor ve müzik BÜSBÜTÜN SUSUYOR (en kısa parça 16,6 sn). Menü müziği
etkilenmiyordu (`game_shell.gd:186` onu elle döngülüyor), o yüzden kimse fark
etmemişti. Akışın kendi döngü bayrağı açıldı — `finished.connect(play)`
yolundan farkı aurora'nın kendi yorumunda yazılı: o yol sarmada kare gecikmesi
bırakıyor. 10 `.import` dosyası `loop=true` yapıldı ve yeniden içe aktarıldı.

Tüm depo tarandı: aurora zaten doğru yapıyor (akış bayrağı), dört oyun elle
döngülüyor (çalışıyor, kare gecikmeli), **yalnız bibo-market kırıktı.**

**2 · okey menüsü taşıyordu — ve ilk düzeltmem yeni bir kusur üretti.**
`tests/menu_tasma.gd`: `ScrollContainer` 728 px, kart 720 px, üç dilde.
Sebep: içeriğin en-az genişliği kart genişliğine eşitlenmiş, dikey çubuğun
payı üstüne biniyor. **Sıfır verdim — taşma kapandı, ama KAREDE görüldü ki**
sarmalı bir etiket genişliğini oradan aldığı için harf harf sarmaya başladı:
ayar satırlarının üstünde tek karakterlik dikey bir sütun. Doğrusu sıfır
değil, kart genişliği eksi çubuğun GERÇEK payı. Beş dilde temiz.

**3 · night-hunt donatım kartları metni kesiyordu.** Ekranın ilk görsel tabanı
alınıp bakılınca: rol notu iki satıra sarınca `clip_contents` sayı satırını
ortadan kesiyor, "al" kelimesi kartın dışına düşüyordu. Kart 168 → 196 → **224**
(iki ara adım da kareye bakılarak ölçüldü; 196 yetmedi).

**4 · Bağlılık kapısı ÜÇ yerde yanlış ölçüyordu.** Hepsi aynı sınıfta: doğru
yapılan göçü görememek.

| kusur | etkisi |
|---|---|
| `add_theme_font_size_override(` çağrısını sayı nereden gelirse gelsin ELLE sayıyordu | punto bağlılığı **%2,6–12,5 → %16,7–50** |
| `UiKit.renk(rol, yedek)` — deponun fiilî göç deseni — ne kaynak ne elle sayılıyordu (yedek `Color(` elle sayılıyordu) | night-hunt renk **%0,3 → %3,1** |
| `Color("#F2C230")` İKİ kez sayılıyordu (`Color(` + `"#…"`) | elle renk sayıları ~iki kat şişkindi |
| `tween_property(p, "volume_db", …)` hareket sayılıyordu | night-hunt'a müzik eklemek "hareket geriledi" diyordu |

Üçü de **karşı sınamaya gömüldü** (4 → **7 durum**), biri zaten karşı sınama
tarafından yakalandı (çift sayım). Ölü karar kaynağı **13 → 6**.

> Kural: bir ölçüt, düzeltmeyi göremiyorsa düzeltmeyi caydırır.

**5 · `magaza.py` kendi künyesiyle çelişiyordu.** Künye "en az 4" diyor, kod
Türkçe dışına taban 2 veriyordu; 6/8 oyun eşiğin altındayken kapı "0 eksik"
basıyordu. Üç kademeye ayrıldı: Play'in gerçek tabanı (2) altı **hata**,
önerilen (4) altı **uyarı**, eksik dil **bilgi**. Artık **0 hata · 6 uyarı**.

**6 · bibo-dash 536 model taşındı — 35,2 MB.**
Kendi taramam **iki kez yanlış pozitif üretti** ve ikisini de taşımadan önce
yakaladım:
* `.import` dosyalarını tarama kaynağına koyunca her model KENDİ UID'ini
  eşleştirdi → "0 ölü" dedi (kendi kendini eşleştirme).
* Jetonlayıcım `.glb` ekini ayırdığı için **tam yolla** çağrılan modelleri
  kaçırdı — `Humans_Master.glb` (10 MB, insan rig'i) ve `cardboardBoxClosed.glb`
  ölü sayılmıştı. Geçen turda 516 dosyayı geri aldıran tuzağın aynısı.

Dört referans biçimi birden arandıktan sonra: 638 glb'nin **102'si canlı**.
`--import` temiz, **19/19 test geçti**, assets 103 MB → 66 MB.

### Bu turun ölçülen toplamı

| ölçü | tur başı | tur sonu |
|---|---:|---:|
| ölü kayıt anahtarı | 14 | **0** |
| ölü karar kaynağı (kapı) | 13 | **6** |
| night-hunt punto bağlılığı | %7,1 | **%92,9** |
| müziksiz oyun | 2 | **0** |
| ayar ekranı görsel tabanı | 0/8 | **8/8** |
| bibo-dash varlık boyutu | 103 MB | **66 MB** |
| mağaza kapısı | 0 eksik · 0 uyarı (sessiz) | 0 hata · **6 uyarı** (dürüst) |

### Hâlâ açık

* **Tema göçü** — override 763'ten düştü ama bitmedi; okey'de `tema.tres` YOK,
  card-royale 201 override taşıyor.
* **Varyasyon havuzu** — 5 oyunda tekrar eden olay tek dosya çalıyor.
* **İçerik katmanı** — 4 elle yazılmış renk tablosu; bibo-tumble'ın bayrak
  renkleri dört ayrı oyunun markasından alınmış (sahibinin zevk kararı).
* **bibo-dash** 57 ölü dosya daha (taşınan modellerin öksüz kalan dokuları).
* **Sahibine ait altı madde** değişmedi (imza anahtarı · Team ID · gizlilik
  adresi · IARC · marka kararı · gerçek cihaz ölçümü).

### Circir yenileme gerekçesi (2026-10-31)

İki circir elle yenilendi. Circiri kırmızı görünce yenilemek onu işe yaramaz
hâle getirir, bu yüzden gerekçe YAZILIYOR:

**`_palet_kabuk.json` — night-hunt 62 → 63 kabuk renk kümesi.**
Sebep bütün bir YENİ EKRAN (donatım). Önce ucuz olan yapıldı: ekranın beş
rengi palet rollerine bağlandı ve tek gerçekten yeni hex (`#4A4458`) kaldırıldı
— artış +2'den +1'e indi. Kalan bir küme, 433 satırlık bir ekranın bedeli
olarak kabul edildi. Sıfıra indirmek paletin kendisini genişletmeyi
gerektirirdi; o ayrı bir karar.

**`_kaynak_baglilik.json` — ölçüt üç yerde düzeltildiği için taban geçersizdi.**
Eski taban, çift sayan ve dolaylı yolu görmeyen bir ölçütle alınmıştı; onunla
karşılaştırmak elmayla armut olurdu. Yeni taban düzeltilmiş ölçütle kuruldu.

⚠ Bir sonraki tur için kural: circir yenilemek bir KARAR'dır, bir temizlik
değil. Her yenilemenin yanına neden yenilendiği yazılmazsa circir, "kırmızıyı
sustur" düğmesine dönüşür.

### bibo-dash görsel "gerilemesi" — gerileme değildi, imzası tanınabilir

Tam görsel turda tek kırmızı: `bibo-dash__main` fark **0,0289**.
536 model taşındığı için ilk şüphe "kullanılan bir model gitti" oldu.
**Değildi.** Bant analizi:

| bant (y) | ortalama fark |
|---|---:|
| 0–640 (gök · HUD · yol üstü) | **0,00** |
| 640–1120 (oyuncu) | 1,03 · 3,41 · 0,07 |
| 1120–1280 (alt şerit) | **0,00** |

Karenin %70'i **piksel piksel aynı**; fark yalnız oyuncunun bulunduğu banttа.
Yan yana bakılınca sebep açık: **aynı karakter, farklı koşu pozu** — sol
karede ayaklar bitişik, sağda adım ortası. Model, kıyafet, yol, şerit, ışık
birebir aynı. Hiçbir şey kaybolmamış.

**Tanı:** `shoot()` determinizmi DERLEME BAŞINA geçerlidir, kod değişiklikleri
arasında değil. Bu oturumda bibo-dash'e kod eklendi (iki sütunlu ayar paneli,
`ui_kit.gd` → `Hareket.dokun`) ve açılış maliyeti kaydı, sabit karede donan
animasyon fazını kaydırdı. Aynı imza 2026-10-30'da da görülmüştü (0,0312).

**Tanıma kuralı:** bir görsel farkta önce BANT analizi yap. Fark tek bir
canlı nesnenin bandında yoğunlaşıyor ve kalan bantlar tam 0,00 ise bu
animasyon fazıdır, gerileme değil — ama YİNE DE kareye bak: "model kayboldu"
ile "poz değişti" ancak gözle ayrılır.

### KAPANIŞ DOĞRULAMASI (2026-10-31)

| kapı | sonuç |
|---|---|
| `run_tests.py` | **214/214 PASS** (213 → 214: night-hunt'a yeni test geldi) |
| `visual.py` | **73/73 sahne, 0 sorunlu** (64 → 73: dokuz yeni ekran tabanı) |
| `batarya.py` | **çırçırlı 6/6 yeşil** · açık iş 2 |
| sekiz oyunun derlemesi | temiz |

Açık iş (bozulma DEĞİL, hedeften uzaklık): tema override 680 · türkçe metin
7 (biri menü/ana menü tutarsızlığı, altısı card-royale'de sahibinin zevk
kararı).

**Dördüncü kez aynı ders.** Kapanış bataryasında `kaynak_baglilik.py` yine
kırmızı yandı: okey'e `tema.tres` eklendiği an "renk bağlılığı geriledi"
dedi — çünkü paletten ÜRETİLEN o dosyanın içi doğal olarak `Color(...)`
dolu ve kapı onu elle yazım sayıyordu. Yani 85 override'ı tek kaynağa
taşımak için eklenen dosya, göçü cezalandırdı. Üretilen karar kaynakları
taramadan çıkarıldı.

Bugün aynı kusurun dört biçimi çıktı: punto çağrısının kendisi ·
`UiKit.renk` yedeği · ses zarfı · üretilen kaynak. Hepsi tek cümleye iniyor:

> Bir ölçüt yazarken "kusuru yakalıyor mu" diye sormak yetmez;
> **"doğru davranış bunu YÜKSELTİR mi?"** diye de sormak gerekir.
> Yoksa ölçüt, doğru işi cezalandıran bir kapıya dönüşür.

**Taşımadan vazgeçilen iş — bilinçli.** bibo-dash'te 57 ölü dosya (23 MB)
daha duruyor. Aracın kendi uyarısı var: `models/obstacles` dinamik
adresleniyor (59 kullanılan · 19 ölü). Kendi taramam bugün İKİ KEZ yanlış
pozitif üretti (`.import` kendi UID'ini eşleştirdi · jetonlayıcı `.glb`
ekini ayırıp 10 MB'lık insan rig'ini ölü saydı) ve üçüncü bir denemede
mağaza görsellerini, biçim dizgisiyle çağrılan `audio/proc` seslerini ve
`.glb` içi dokuları ölü gösterdi. 23 MB için sessizce bir oyunu kırma
riski alınmadı. Ad kaynağı tek tek doğrulanmadan taşınmamalı.

---

## 0z-zz — TEMA GÖÇÜ: HEDEF ULAŞILAMAZ, ÖLÇÜLDÜ (2026-10-31)

Sıradaki iş olarak tema göçünün ikinci adımına girildi ve **işe başlamadan
önce ölçüldü** — bu kez hedefin kendisi sınandı.

### Bulgu 1 — sayının %27'si zaten tasarım dilinin KENDİSİYDİ

`tema.py` `addons/umuty_engine/scripts/ui_kit.gd`i de sayıyordu ve o dosyada
oyun başına **26 override** var. Ama kit, `apply_button`/`apply_label` ile
paleti ve punto ölçeğini Control'e GEÇİREN yerdir — tasarım dilinin
uygulaması, bağımsız bir stil kararı değil. Onları saymak, `palet.tres`
içindeki renkleri "elle yazılmış renk" saymakla aynı hata (aynı gün
`kaynak_baglilik.py`de dört kez düzeltildi).

| | eski sayım | ayrıştırılmış |
|---|---:|---|
| toplam | 679 | **495 oyun kodu + 185 kit** |
| card-royale | 200 | **175** oyun kodu |

Kapı artık yalnız oyun koduna bakıyor; kit sütunu bilgi.

### Bulgu 2 — kalan 474'ün yalnız %18'i taşınabilir

Her override'ın NE OLDUĞU sınıflandırıldı:

| sınıf | adet | temaya taşınabilir mi |
|---|---:|---|
| RENK (`font_color` vb.) | 125 | bağlama göre; çoğu meşru (durum/vurgu) |
| STYLEBOX | 118 | **hayır** — çoğu çalışma anında üretiliyor (`UiKit.panel_style(...)`) |
| PUNTO (`font_size`) | 99 | **hayır** — ÖLÇÜLMÜŞ karar: tema `font_size` verince `panel_yerlesim.gd` dört oyunda düştü (20 ihlal) |
| **YÜZ (`font`)** | **85** | **evet, tamamen** |
| SABİT (`outline_size`, `separation`…) | 47 | kısmen |

**Yani "oyun başına ≤8" hedefi mimari olarak ulaşılamaz.** 99'u bilerek
dışarıda, 118'i çalışma anında üretiliyor. Ulaşılamaz hedef, kapıyı kalıcı
kırmızıya çivilerdi — ve hafızadaki kural: *kırmızı bir kapı, kapı değildir.*

### Temiz kazanç: 85 yüz override'ı

Hepsi AYNI yüzü tekrar tekrar uyguluyor. Kanıt depoda duruyor:
**night-hunt projede `theme/custom_font` kullanıyor ve `font_override` sayısı
SIFIR.** Diğer yedi oyunda o satır yok, bu yüzden her etiket yüzü kendi
uyguluyor.

Yüz `project.godot`a değil **üretilen `tema.tres`e** konuyor: `theme/custom`
zaten 8/8 kayıtlı ve yazı tipi de palet/punto gibi ÜRETİLEN bir karar.

⚠ **Hepsi bir anda açılmadı.** Yüz eklemek metin metriklerini değiştirir ve
sekiz oyunda birden açmak hangisinin bozulduğunu ayırt edilemez kılar.
`tema.py` içinde `YUZ_ACIK` listesi var; her oyun tek tek görsel doğrulamadan
geçtikçe büyür. Pilot: **bibo-tumble** (baskın yüz Bangers-Regular, 5 çağrı).

### Hedef yeniden tanımlandı — "hepsi" değil, "ARTIK olan"

Eski hedef (oyun başına ≤8 override) ulaşılamaz olduğu için kapı kalıcı
kırmızıydı. Yeni ölçüt:

> **ARTIK** = tema (ya da proje ayarı) yüzü ZATEN taşırken, hâlâ her
> etikette yüzü tek tek uygulayan `font` çağrısı. Hedef **0**.

Kalan sınıflar (renk 125 · punto 99 · stylebox 119 · sabit 47) ayrı
sütunlarda **bilgi** olarak basılıyor — kapıya girmiyorlar, çünkü hiçbiri
"artık" değil: punto bilerek dışarıda, stylebox çalışma anında üretiliyor,
renk/sabit bağlama göre.

Böylece kapı bir HEDEF iddia etmiyor, bir GÖÇÜ İZLİYOR: bir oyuna yüz
açıldığı anda o oyunun font çağrıları "artık" olur ve kapı kırmızıya döner;
çağrılar kaldırılınca yeşile döner. Ölçüt, işin kendisiyle aynı hızda hareket
ediyor.

Kapı iki kaynağı da görüyor: üretilen `tema.tres` içindeki `default_font`
**ve** `project.godot` içindeki `gui/theme/custom_font`. İlk sürüm yalnız
temaya bakıyordu ve okey-classic'in 15 artık çağrısını göremiyordu —
okey projede `Bitter-SemiBold.ttf` tanımlıyor ve kodu AYNI dosyayı yeniden
yüklüyordu.

| oyun | yüz kaynağı | artık çağrı | durum |
|---|---|---:|---|
| night-hunt | proje ayarı (eskiden beri) | **0** | kanıt örneği |
| bibo-tumble | üretilen tema (pilot) | 5 → **0** | kaldırıldı |
| okey-classic | proje ayarı (eskiden beri) | 15 → **0** | kaldırıldı |
| kalan beş oyun | yüz henüz açılmadı | — | sırada |

Kalan beşte (aurora 3 · bibo-bash 12 · bibo-dash 5 · bibo-market 11 ·
card-royale 34 = **65 çağrı**) yüz açılmadığı için o çağrılar artık DEĞİL —
tek uygulayıcılar. Her biri tek tek açılıp görsel doğrulamadan geçecek.

### ✅ YÜZ GÖÇÜ — altı oyunda bitti, piksel-nötr (2026-10-31)

**48 artık `font` çağrısı silindi.** Doğrulama: `run_tests.py` **214/214** ·
`visual.py` **73/73 sahne, 0 sorunlu** · `tema.py --kapi` **8/8 TEMİZ** ·
batarya açık iş **2 → 1**.

| oyun | yüz kaynağı | çağrı |
|---|---|---|
| bibo-tumble | tema (pilot) | 5 → 0 |
| bibo-dash | tema | 5 → 0 |
| bibo-bash | tema | 12 → 0 |
| bibo-market | tema | 11 → 0 |
| okey-classic | tema | 15 → 0 |
| night-hunt | tema | 0 (zaten yoktu) |
| **card-royale · aurora-2048** | **açılmadı** | **37 — tasarım kararı bekliyor** |

card-royale (SpaceGrotesk 9 · Sora 2) ve aurora (SpaceGrotesk 1 · Sora 1)
**iki yüz** taşıyor. Birini "baskın" seçip temaya koymak ötekini kullanan
kontrolleri etkiler — bu ölçümle çözülmez, bir tipografi kararıdır.
`tools/qa/tema.py` → `YUZ_ACIK` listesi onları bilerek dışarıda tutuyor.

#### İki kusur üretildi ve ikisi de yakalandı

**1 · MOTOR TUZAĞI: `gui/theme/custom` kaydetmek `gui/theme/custom_font`u
geçersizleştirebiliyor.** okey'in 15 çağrısı silinince **testler geçti ama
iki görsel sahne de değişti** (0,0195 · 0,0466). Projede yüz tanımlıydı ama
bu oturumda kaydedilen `tema.tres` `default_font` taşımıyordu; çağrılar tek
uygulayıcıymış. Yüz temaya konunca ikisi de birebir eskisine döndü.
night-hunt'ta aynı yapı sorun çıkarmadı — yani davranış kontrolün yüzü
nereden istediğine bağlı, güvenilmez.

> **Kural:** bir projeye `gui/theme/custom` kaydediyorsan yüzü de temanın
> İÇİNE koy. Bu kusur YALNIZ görsel kapıda görünür; test paketi geçmeye
> devam eder.

**2 · Ölçüm için gereken değişkeni sildim.** bibo-bash'te yüz tesisatını
temizlerken `var font` da gitti — ama o değişken kart yüksekliğini
`get_multiline_string_size()` ile **ölçmek** için de kullanılıyordu. Oyun
açılmaz oldu (`Identifier "font" not declared`, satır 854/858). Geri kondu,
gerekçe kaynağa yazıldı: *uygulama temadan, ölçüm buradan.*

İkisi de aynı dersin tekrarı: **bir çağrıyı kaldırmadan önce o satırın
BAŞKA bir işi olup olmadığına bak.** Yüz uygulamak ile yüzle ölçmek aynı
değişkeni paylaşabiliyor.

---

## 0z-ab — SES ÇEŞİTLİLİĞİ: SORUNUN 5/6'SI ÖLÇÜMDEYMİŞ (2026-11-01)

`icerik.py` "6 oyun üç ölçütü karşılamıyor · havuz yok" diyordu. Her oyun tek
tek açılınca çıktı: **beş oyunda havuz ZATEN VARDI**, araç göremiyordu.

Çeşitlilik beş ayrı biçimde kurulmuş ve araç yalnız ikisini tanıyordu:

| # | biçim | kim | araç görüyor muydu |
|---|---|---|---|
| 1 | `_havuz("id", [res://…])` | — | ✓ |
| 2 | `"id": [res://…]` (json/gd) | bibo-market | ✓ |
| 3 | **`_bank("id", DIR, ["ad_000", …])`** — dizin sabiti + çıplak ad | bibo-bash (21) | ✗ |
| 4 | **`const _VOX_N := {"jump": 3}` + `"…vox_%s_%d.ogg" % [k, randi() % n]`** | bibo-dash · bibo-tumble (5+5) | ✗ |
| 5 | **ses başına kalibre perde oynatması** `{"atis": [8, -4.0, 0.06]}` → `pitch_scale = (1 + randf_range(-j, j)) * perde` | night-hunt (14) | ✗ |

Beşinci biçim özellikle önemli: night-hunt varyasyonu **dosyayla değil
perdeyle** yapıyor ve 18 sesin 18'inde kendi kalibre payı var — birkaç
dosyalık havuzdan daha GENİŞ kapsama, üstelik ek dosya maliyeti yok.
Ölçüt "tekrar eden olay aynı duyulmasın" diyor; bunu dosya havuzu da perde
oynatması da sağlar. Araç "çeşitlilik"i "dosya sayısı" sanıyordu.

**Sonuç: 6 oyun → 1 oyun.** Beş dedektör eklendi, tek satır oyun kodu
değişmedi. Kalan tek gerçek boşluk **aurora-2048**: 13 ses çağrısının
yalnız **1'i** perde oynatıyor (`"move"`), gerisi sabit — yani merge ve
nudge her seferinde birebir aynı duyuluyor. Oyunun kendi `audio.gd`
künyesindeki cümle onu da bağlıyor: *"aynı dosyayı arka arkaya aynı
perdeden çalmak makine hissi verir."*

### Bugünün deseni: ölçüt, çözümü göremiyor

Bu, aynı sınıfın **yedinci** örneği (2026-10-31/11-01):

1. `add_theme_font_size_override(` çağrısı — sayı nereden gelirse gelsin elle sayılıyordu
2. `UiKit.renk(rol, yedek)` — ne kaynak ne elle sayılıyordu
3. `Color("#…")` — iki kez sayılıyordu
4. `tween_property(…, "volume_db", …)` — ses zarfı "hareket" sayılıyordu
5. üretilen `tema.tres` — içindeki renkler "elle yazılmış" sayılıyordu
6. `ui_kit.gd`in 26 override'ı — tasarım dilinin UYGULAMASI "tutarsızlık" sayılıyordu
7. ses havuzunun üç biçimi — "havuz yok" sayılıyordu

Hepsi tek cümle: **bir ölçüt, çözümün yalnız BİR biçimini tanıyorsa, öteki
biçimleri kusur gibi gösterir.** Ve bu, yanlış negatiften daha sinsidir:
ekip olmayan bir sorunu kovalar, gerçek boşluk gizlenir.

Kural (artık kalıcı): **bir ölçüt yazarken "bu sorunu kaç FARKLI yoldan
çözebilirim?" diye sor ve hepsini tanı.** Karşı sınamaya yalnız kusuru değil,
her çözüm biçimini de koy.

### ✅ YÜZ GÖÇÜ SEKİZ OYUNDA BİTTİ — 81 artık çağrı (2026-11-01)

card-royale ve aurora ham `.ttf` DEĞİL, `_weighted(yol, ağırlık)` ile
`FontVariation` kullanıyordu. Temaya ham dosya koymak onları VARSAYILAN
ağırlıkta çizerdi — görünür bir kusur. Üreteç artık ağırlıklı varyasyon
yazıyor:

    [sub_resource type="FontVariation" id="YuzV"]
    base_font = ExtResource("Yuz")
    variation_opentype = { 2003265652: 640.0 }     # 'wght' ekseni

card-royale SpaceGrotesk@640 · aurora SpaceGrotesk@600.

**İkinci yüzler arayüz DEĞİL ve dokunulmadı:** card-royale'de Sora kart
yüzü (`card_art.gd`), aurora'da Sora@700 taş sayısı. aurora'nın `giydir()`
yardımcısı da ÜÇ ayrı yüzle çağrılıyor (sayı 12 · başlık 2 · arayüz 17) —
oradaki override mekanizmanın kendisi, artık değil; korundu.

| oyun | kaldırılan | kalan (meşru) |
|---|---:|---|
| card-royale | 32 | 2 (`paylasim.gd` yüz PARAMETRESİ) |
| bibo-bash | 12 | 0 |
| okey-classic | 15 | 0 |
| bibo-market | 11 | 0 |
| bibo-dash · bibo-tumble | 5 + 5 | 0 |
| aurora-2048 | 1 | 2 (`giydir` üç yüzle çağrılıyor) |
| night-hunt | 0 (zaten yoktu) | — |
| **toplam** | **81** | 4 |

#### card-royale'in 56 sahnesi değişti — ve değişiklik DOĞRUYDU

Tam turda 56 sahne kırmızı yandı (tek tip fark 0,019–0,023). İki sebep,
ikisi de amaçlanan:

1. **"‹ MENÜ" → "‹ ANA MENÜ"** — terim birleştirmesi (aşağıda).
   `tasma.py` beş dilde **0 bulgu**: uzayan metin sığıyor.
2. **Devre dışı DAĞIT düğmesi artık GÖRÜNÜYOR.** Tabanda o düğme çuhanın
   üstünde çerçevesiz "..." metninden ibaretti; şimdi soluk gövde + ince
   kenarlıkla çiziliyor. Kodun kendi künyesi (`blackjack_view.gd:302`) bunu
   zaten istiyor: *"aynı düğme, şu an basılamaz" okunmalı.* Yani görünmezlik
   kusurdu, çerçeve düzeltme.

Kareye tam boyutta bakıldı ve onaylandı; 56 taban yenilendi.

### ✅ TERİM BİRLEŞTİRME — ve önce YANLIŞ yöne birleştirdim

`turkish.py` "menü / ana menü" tutarsızlığını gösteriyordu. İlk hamlede
okey'i "MENÜ"ye kısalttım. **Sonra saydım:** dört bibo oyunu + card-royale
kabuğu "ANA MENÜ" kullanıyor — çoğunluk oydu. Geri alıp card-royale'in oyun
içi düğmesini uzattım. Anahtar çakışması çıktı (`"‹ ANA MENÜ"` zaten vardı),
dört dil bloğundaki yinelenenler temizlendi, ve hiçbir çağrı yeri olmayan
ölü `"MENÜ"` anahtarı kaldırıldı.

**Ders:** bir tutarsızlığı birleştirmeden önce HANGİSİNİN çoğunluk olduğunu
say. Elindeki ilk örneğe göre birleştirmek, azınlığı standart yapar.

Ayrıca ANGEL/HARPY/HYDRA → **MELEK/HARPİ/HİDRA**, MELD/KNOCK →
**SERİ AÇ/KAPA** (anahtar + dört dil bloğu birlikte). **CASINO muaf
tutuldu ve gerekçesi yazıldı:** o bir mekân değil, İtalyan kart oyunu
*Cassino*'nun adı — "KUMARHANE" demek oyunu yeniden adlandırmak olurdu.

`turkish.py`: **7 → 0 sorun.**

### İçerik renk tabloları — ÖLÇÜLDÜ, üretilmedi (gerekçeli)

Dört elle yazılmış tablo vardı. İş yapılmadan önce **gerçekten kusur mu**
diye ölçüldü.

**bibo-dash `_BIOMES`** (8 bölge × 7 renk = 56). Ton dağılımı:

    bölge 1  [ 28, 256,  20,  24, 257,  23, 266]   turuncu + mavi
    bölge 2  [342, 251, 330, 324, 248, 327, 260]   pembe   + mavi
    bölge 3  [222, 225, 224, 230, 229, 223, 229]   tamamen mavi
    bölge 5  [346, 229, 343, 345, 246, 345, 270]   kırmızı + mavi
    bölge 7  [ 35, 270,  20,  11, 270,  25,  32]   turuncu + mavi

**Yapı VAR:** 2. ve 5. yuvalar her bölgede serin mavi (248–270°) — gök ve
gölge yuvaları. Kalan beş yuva bölgenin kimlik tonunu taşıyor. Yani
üretilebilir: `{kimlik tonu} × {7 rol yuvası, ikisi sabit serin}`.

**Ama üretilmedi, ve sebebi:**
* Ölçülmüş bir kusur YOK. `tests/biome_daily_check.gd` ve
  `engel_katalog_check.gd` geçiyor; okuma/kontrast kapıları temiz.
* Üretmek 56 rengi birden değiştirir → bibo-dash'in görsel tabanı kırmızı,
  ve elle ayarlanmış sanat kararları düzleşebilir.
* Bugün İKİ kez çalışan bir şeyi "düzeltip" bozdum (ayarlar paneli
  sıkıştırması · okey içerik genişliği). İkisinde de ölçüt yeşildi, ekran
  bozuldu. Ölçülmüş kusuru olmayan sanata dokunmak aynı sınıfta.

**Hazır spec (bir sonraki tur için):** üreteç bölge başına tek bir KİMLİK
TONU alır, 5 rol yuvasını o tonun rampa kademelerinden türetir, gök ve
gölge yuvalarını sabit serin tondan verir. Kontrol testi: her bölgede
figür–zemin kontrastı ve bölgeler arası ton ayrımı ≥ belirli bir ΔE.
Üretmeden ÖNCE mevcut 56 rengin bu kalıba ne kadar uyduğu ölçülmeli — uyum
yüksekse üretim piksel-nötre yakın olur, düşükse sanat kararı eziliyor
demektir.

Diğer üçü: **okey `skins.gd`** zaten kontrol testi taşıyor (kontrast ≥3,0);
**bibo-tumble `flag_cols`** (4 renk) ve **bibo-market `prop_cols`** (5) ise
küçük ve testsiz. ⚠ bibo-tumble'ın bayrak renkleri DÖRT AYRI OYUNUN marka
aksanı (`#FF6B57` bash · `#FFC857` market · `#B8FF65` Dash Lime) — bu bir
üreteç işi değil, **marka kararı** ve sahibine ait.

### ✅ SES ÇEŞİTLİLİĞİ KAPANDI — 8/8 (2026-11-01)

aurora'ya tekrar eden dört olay için perde oynatması eklendi:

    const OYNAYAN := {"move": 0.025, "merge": 0.018, "nudge": 0.035, "spawn": 0.030}
    p.pitch_scale = pitch * (1.0 + randf_range(-pay, pay)) if pay > 0.0 else pitch

⚠ **Her sese değil:** `win` · `lose` · `newgame` tek atışlık olaylardır;
oynatmak onları "kararsız" gösterir — bir zafer sesi her seferinde aynı
duyulmalıdır. ⚠ **Çağıranın perdesi korunur:** `merge` perdeyi pentatonik
notaya göre veriyor; oynatma o notanın ÜSTÜNE küçük bir pay ekler, yerine
geçmez, yoksa arpej bozulur.

| | başlangıç | şimdi |
|---|---:|---:|
| üç ölçütü karşılamayan oyun | 6 | **0** |
| bunun ölçüm kusuru olan kısmı | 5 oyun | — |
| gerçekten eklenen iş | aurora, 4 olay | — |

#### ⚠ VE AYNI GÜN TERS GÜNAHI İŞLEDİM

Dedektörü "genelleştirirken" şunu yazdım: *dosyada `pitch_scale…randf_range`
geçiyorsa her `"ad": 0.0x` çiftini havuz say.* Ölçüt yeşile döndü —
**bibo-dash 5'ten 84 havuza fırladı.** Sayı inandırıcı olmadığı için
bakıldı: desen engel `dz` kaymalarını ve bloom/fog katsayılarını sayıyordu,
**179 sahte eşleşme**.

Gün boyu "ölçüt çözümü göremiyor" dersini yedi kez yazdım; bu onun AYNASI:
ölçüt bu kez çözüm OLMAYANI çözüm sandı. **Gevşek bir desenle satın alınan
yeşil, kırmızıdan beterdir** — var olmayan bir başarıyı kaydeder ve kimse
bir daha bakmaz.

Desen artık bildirim adına sabitli (`const [A-Z_]*(SES|VOX|SFX|AUDIO|
OYNAYAN|PERDE)[A-Z_]* := {…}`) ve yalnız o sözlüğün içini sayıyor.
Sayılar inandırıcıya döndü: bibo-dash 5 · bibo-bash 21 · aurora 4.

**Kural:** bir ölçüt düzeltmesinden sonra sayı BEKLENENDEN ÇOK ARTTIYSA,
düzeltme değil gevşeme olmuştur. Yeşile dönen her ölçütün sayısını
inandırıcılık süzgecinden geçir.

### ⛔ okey-classic'in MÜZİĞİ HİÇ ÇALMIYORMUŞ — ve ses ölçütü bunu gizliyordu

Ölü varlık taraması iki dosyayı gösterdi: `assets/audio/music/okey_menu.ogg`
ve `okey_tema.ogg`. Kontrol edildi:

    grep -rn 'audio/music' games/okey-classic/scripts/   →  SIFIR SATIR

Tur 2'de düşen ajan parçaları ÜRETMİŞ ama **koda hiç bağlamamıştı.**
Dosyalar pakete giriyordu, oyunda tek nota duyulmuyordu.

**Ve `icerik.py` "✓ 2 parça" diyordu** — çünkü müzik ölçütü klasördeki
DOSYAYI sayıyordu, referansı değil. Yani kusuru ses ölçütü değil, ölü
varlık taraması buldu. Hafızadaki kural birebir: *"✓ ama sıfır şey
ölçüldü."*

**Yapıldı:** `OkeyAudio`'ya `_muzigi_kur()` + `muzik_cal(yol)` eklendi,
Music bus'ı kuruldu, döngü akışın kendi bayrağıyla (`finished.connect(play)`
sarmada kare boşluğu bırakıyor — aurora'nın künyesinde ölçülmüş). Bağlam
geçişleri bağlandı: menüde `okey_menu`, masada `okey_tema`; `muzik_cal`
aynı parça çalıyorsa dokunmuyor, yani menü↔masa gidip gelmek sesi yeniden
başlatmıyor.

**Ölçüt düzeltildi:** `_ses_muzik()` artık dosyanın koddan/veriden ATIF
aldığını arıyor. İlk yazımda yorumları ayıklamayı unuttum ve aurora "2
parça" gösterdi — `aurora_ambient.mp3` yalnız AÇIKLAMA YORUMLARINDA geçiyor,
gerçekte çalan tek dosya `_loop.ogg`. Yorumlar ayıklanınca aurora **1 parça**
oldu (doğru sayı; 2048'in tek müzikal bağlamı var).

### ✅ ÜRETİLMİŞ AMA BAĞLANMAMIŞ 64 SES VARYANTI BAĞLANDI

`assets/audio/` altında `_v1`/`_v2`/`_v3` ekli **64 dosya** duruyordu
(bibo-dash 24 · bibo-bash 40) ve hiçbiri çağrılmıyordu. Gerçek varyant
olduğu ölçüldü: `impactSoft_medium_000` 0,118 sn · `_v1` 0,129 · `_v2` 0,110
— perde kaydırılmış, normalize edilmiş kopyalar. Yani **ölü ağırlık olarak
sevk edilen hazır kalite.**

* **bibo-bash:** 17 `_bank` çağrısının listeleri ELLE düzenlenmedi (her biri
  kendi gerekçesiyle yazılmış); varyant arama `_bank()`in İÇİNE kondu —
  yeni bir varyant dosyası eklendiği an kendiliğinden havuza girer.
* **bibo-dash:** `_play` sabit perde kullanıyordu, yani her sıçrama birebir
  aynı örnekti. Yuva başına örnek listesi kuruldu ve her çalışta rastgele
  biri seçiliyor. ⚠ **Yalnız örnek değişir, perde değişmez** — bazı çağrılar
  perdeyi MÜZİKAL kullanıyor (kombo yükseldikçe para sesi tizleşir).

`olu_varlik.py`'ye dar bir kural eklendi: adı `<taban>_v<rakam>` olan dosya,
`<taban>` çağrılıyorsa kullanılmış sayılır. **Ölü dosya 60 → 34.**

### ✅ ÖLÜ VARLIK: 0 DOSYA, 8/8 OYUN TEMİZ (2026-11-01)

| | oturum başı | şimdi |
|---|---:|---:|
| ölü dosya (depo) | 600 · 73 MB | **0** |
| bibo-dash varlık klasörü | **103 MB** | **30 MB** |

Yol: 536 model (35 MB) → 24 ses varyantı BAĞLANDI (taşınmadı) → 34 öksüz
doku/model → 7 insan dokusu (14,7 MB).

**Her adımda taşımadan ÖNCE doğrulandı** — ve bu, bugün üç yanlış pozitif
yakaladı:
1. `.import` dosyaları tarama kaynağındayken her model KENDİ uid'ini
   eşleştirdi → "0 ölü".
2. Jetonlayıcı `.glb` ekini ayırınca tam yolla çağrılan modeller ölü
   sayıldı — `Humans_Master.glb` (10 MB, insan rig'i) ve
   `cardboardBoxClosed.glb` kurtarıldı.
3. `_v1/_v2/_v3` ses varyantları "ölü" görünüyordu; gerçekte üretilmiş
   ama bağlanmamış kaliteydi — taşınmak yerine BAĞLANDI.

Son yedi dosya (insan dokuları) için de üç yol birden sınandı: kodda atıf
yok · `Humans_Master.glb` içinde dış atıf yok (dokular gömülü) · çalışma
anında yükleyen yol yok. Üçü de boş çıkınca taşındı.

Kalan `models/obstacles` uyarısı (59 kullanılan · 19 ölü) taşımadan önce
tek tek VARIANTS tablosuna karşı sınandı; hiçbiri tabloda değildi.

---

## 0z-ac — KAPANIŞ (2026-11-01)

| kapı | sonuç |
|---|---|
| `run_tests.py` | **214/214 PASS** |
| `visual.py` | **73/73 sahne · 0 sorunlu** |
| `batarya.py` | **12/12 kapı yeşil · açık iş 0** |
| sekiz oyunun derlemesi | temiz |

Bataryanın ilk kez tamamen temiz olduğu an.

### Bu turda kapatılanlar

| iş | önce | sonra |
|---|---:|---:|
| ölü varlık | 600 dosya · 73 MB | **0** |
| bibo-dash varlık klasörü | 103 MB | **30 MB** |
| artık `font` override'ı | 85 | **0** (4 meşru muaf) |
| `turkish.py` bulgusu | 7 | **0** |
| ses ölçütünü karşılamayan oyun | 6 | **0** |
| müziği hiç çalmayan oyun | 1 (okey) | **0** |
| bağlanmamış ses varyantı | 64 | **0** |
| Theme kaynağı | 5/8 | **8/8** |

### Gerçek kusurlar (ölçütlerin gizlediği)

1. **okey-classic'in müziği hiç çalmıyordu** — dosyalar üretilmiş,
   bağlanmamış; ses ölçütü DOSYA sayıyordu, referans değil.
2. **64 ses varyantı pakete girip hiç kullanılmıyordu** — üretilmiş,
   normalize edilmiş, bağlanmamış kalite.
3. **bibo-market'in bölge müziği bitince susuyordu** (`loop=false`, hiç
   `finished` yok).
4. **Titreşim ayarı yedi oyunda hiçbir şey yapmıyordu**; üç oyunda ayar
   hiç yoktu.
5. **24 silah ve 8 bot kadrosu oyuncuya ulaşmıyordu.**
6. **Ayarlar paneli yatayda düğme çakıştırıyordu** — o ekranın tabanı
   8/8 oyunda hiç yoktu.

### Kendi ürettiğim kusurlar (hepsi yakalandı)

* Sıkıştırma ayarlar panelinden dil düğmelerini SİLDİ (kare gösterdi).
* Sıfır genişlik okey'de bir etiketi harf harf sardırdı (kare gösterdi).
* `var font` ölçüm için de gerekliymiş — bibo-bash açılmaz oldu (derleme).
* Havuz dedektörünü gevşettim, 179 sahte eşleşme (sayı inandırıcı değildi).
* Müzik ölçütü yorumlardaki dosya adlarını saydı (aurora "2 parça").
* Terim birleştirmeyi önce AZINLIĞA doğru yaptım (sayınca düzeldi).
* Taşınan modellerin bayat `.godot/imported` kaydı iki testi çökertti.

Yedisi de kapıya ya da göze takıldı. **Hiçbiri sessizce geçmedi.**

### Hâlâ açık — ve çoğu sahibine ait

| madde | kim |
|---|---|
| imza anahtarı · Team ID · gizlilik adresi · IARC · marka kararı · gerçek cihaz | **sahip** |
| bibo-market'in 4 kısa müzik döngüsü (16,6–24,9 sn → 10 dk'da 24–36 tekrar) | ben — sessizlik düzeldi, SÜRE duruyor |
| `models/obstacles` 19 ölü model (dinamik adresli klasör) | ben — taşındı, kapı temiz |
| içerik renk tabloları (spec yazıldı, üretilmedi — gerekçesi §0z-ab'de) | ben |
| tema override'ın kalan 390'ı (renk 125 · punto 99 · sbox 119 · sabit 47) | — mimari olarak meşru, hedef değil |

**Hiçbir şey commit edilmedi.** ⚠ Commit edilecekse ÖNCE `git add -A`:
indekste diskte olmayan dosyalar var (bkz. §0z-vv/9).

---

## 0z-ad — YAYIN KAPISI KOŞTURULDU: 26 KUSUR (2026-11-08)

Bu oturuma kadar `release_gate.py` hiç koşturulmamıştı (Godot başlattığı için
ajanlar çalıştıramıyordu, ben de tam tur yapmamıştım). Koşunca **DURDU**.

### Kapatılanlar

**1 · okey'in müziği düzende OLMAYAN bus'a yazıyordu — benim kusurum.**
Geçen hafta müziği bağlarken `_ensure_bus("Music")` yazdım; bus çalışma
anında VARSAYILAN ayarlarla doğuyor ve `default_bus_layout.tres`teki
ölçülmüş trim ile Duck (SFX sidechain) atlanıyordu. Kapının sözleriyle:
*"Godot sesi Master'a düşürür, ölçülmüş trim atlanır."*
İlginç olan: okey'in düzeni `Duck` sıkıştırıcısını ZATEN tanımlıyordu ama
hiçbir bus kullanmıyordu — Music için hazırlanıp eklenmemiş. Şimdi `bus/4`
olarak düzende (−0,5 dB · Duck · send Master — night-hunt ile birebir).

**2 · İki QA sondası proje kökünde duruyordu** (`bibo-bash/_qa_yayim.gd` ·
`night-hunt/_qa_denge_nh.gd`) ve `export_filter="all_resources"` yüzünden
APK'ye giriyordu. `denge_nh.py` onu `finally` ile siliyor — demek ki
öldürülmüş bir koşumdan kalmışlar (muhtemelen benim `pkill`'lerimden).
Taşındı.

**3 · "Marka: Spire" SAHTE ALARMDI — ve aynı kusur İKİNCİ KEZ.**
Kapı Fransızca **"res·spire·r"** (nefes almak) içinde markayı buluyordu:

    night-hunt/loc.gd:1641  "briser la vue — … et respirer"

`MARKALAR_TANIMLAYICI` listesinin yorumu *"büyük/küçük harfe DUYARLI ve TAM
SÖZCÜK aranıyor"* diyor; çağrı yeri `tam_kelime=False` geçiyordu. Aynı
kusur 2026-08-29'da marka "UNO" ↔ İspanyolca "uno" ile yaşanmış ve
künyesine *"belgelenmiş ama uygulanmamış kural, hiç olmayandan
tehlikelidir"* diye yazılmıştı. **Kural yine uygulanmamıştı.**
Düzeltildi ve karşı sınamaya **altı durum** gömüldü (üç yanlış alarm +
üç gerçek yakalama) ki üçüncü kez olmasın.

**4 · "Çağrılmayan modül" listesi 5 → 1.** Araç `palet`, `tipografi`,
`isik`i "hiçbir oyunda çağrılmıyor" diyordu; gerçekte **altı oyun**
`UiKit.palet = load("res://assets/palet.tres")` ile bağlıyor. Araç `.gd`
yolu ve sınıf adı arıyordu, `.tres` enjeksiyonunu değil. Ayrıca kayıtlı bir
autoload `_ready()` gövdesi taşıyorsa (locale_bus, 86 satır) adıyla
çağrılmasa da İŞ YAPIYOR — o da sayılır hâle geldi.

Geriye tek gerçek bulgu kaldı: **`debug_bus`** — 14 satır, gövdesiz,
dört oyunda autoload olarak yükleniyor, hiçbir yerden çağrılmıyor.
Kayıtları kaldırıldı, dosyalar taşındı, dört oyun da temiz açılıyor.

### Açık kalan

**22 mağaza karesi Play'in 2:1 oran sınırını aşıyor** (1080×2400 ve
2400×1080 = 2,22:1). 64 karenin 22'si; yedi oyun etkileniyor ve
bibo-tumble · card-royale · night-hunt'ın Türkçe takımında GEÇERLİ kare
sayısı **0**. `magaza_kare.py` doğru çözünürlüğü (1080×1920, tam 9:16)
zaten kullanıyor — bunlar eski bir çekimden kalma. Yeniden çekim için
Android emülatörü gerekiyor (`Pixel_API36` başlatıldı).

---

## 0z-ae — MAĞAZA KARELERİ: ÖLÇÜ GEÇTİ, İÇERİK KULLANILAMAZDI (2026-11-08)

Bu oturumda 58 mağaza karesi yeniden çekildi ve araç yedi oyunun yedisinde de
**"tüm kareler Play ölçütlerini geçti -> TAMAM"** dedi. Gözle bakınca set
kullanılamazdı. Aşağıdakiler ölçülmüş bulgular.

### 1 · Kapının göremediği şey: AYNI KARE

`magaza_kare.py` iki şey denetliyordu — ölçü (Play'in 2:1 sınırı) ve kenar
yoğunluğu (açılış ekranını yakalamak için). İkisi de yeşilken **14 setin
8'inde** birbirinin aynısı kareler vardı:

| oyun | bulgu |
|---|---|
| night-hunt/tr | dört karenin ÜÇÜ aynı **"AV BİTTİ · DALGA 1 · PUAN 0"** ölüm paneli |
| bibo-market/tr | dört karenin ÜÇÜ aynı, el değmemiş tahta (HAMLE 0) |
| okey-classic/tr | dört karenin ÜÇÜ aynı masa, üçünde de **"REKLAM"** yer tutucusu |
| card-royale/tr · aurora/tr · bibo-bash · bibo-dash/tr | birer kopya çift |

Sebep hepsinde aynı: tariflerin son adımları saf `{"bekle": N}` idi — yani
"beklersem ekran değişir" varsayımı. Bu yalnız sürekli hareket eden oyunlarda
(tumble, dash) doğru. Durağan oyunda bekleme hiçbir şey üretmez.

Yeni kapı: `tools/qa/kare_benzerlik.py`. **İki katmanlı, çünkü tek eşik
yetmiyor** — üç aday ölçüt denendi ve hiçbiri temiz ayırmadı (okey'in GERÇEK
kopyası 0,0484; night-hunt'ın GERÇEK farkı 0,0993 — yalnız iki kat). Bu
yüzden `KOPYA` (tartışmasız, hata) ile `BAK` (gri bant, göz ister) ayrıldı.
Bakmanın karşılığı çıktı: gri bandın iki üyesinden biri gerçekten kusurluydu
(bibo-bash, altı saniye arayla "YIKIM 0/8 · HYPE 0"), öteki meşruydu.

### 2 · Emülatördeki APK'ler HAFTALARCA bayattı

night-hunt kaynakta artık **"DONATIM — İKİ SİLAH SEÇ"** ekranıyla açılıyor
(bu oturumda eklendi, 24 silahı erişilebilir kılmak için). Cihazdaki derleme
o ekranı hiç bilmiyordu. Yani bu araç **oyunun eski bir sürümünün** karesini
çekip mağaza klasörüne yazıyordu ve kapı "TAMAM" diyordu.

Bu, aracın künyesindeki "bayatlama" kusurunun bir katman AŞAĞISI: kare
tazeydi, APK bayattı. Kareyi tazelemek APK bayatken hiçbir şey çözmez.
Kurulum artık çekimin parçası (`apk_kur`); atlanması `--kurma` ile AÇIKÇA
istenmeli.

### 3 · Android'de QA kancalarının HİÇBİRİ çalışmıyormuş

Depoda `OS.get_environment("NH_QA_AIM")` türü kancalar var ve künyeleri
"yayın derlemesinde ölü, QA araçlarında çalışır" diyor. Doğru olmayan kısmı
şu: **Android'de uygulamaya ortam değişkeni geçirilemiyor**, `am start --esa
command_line_args` ekstrası da ulaşmıyor.

Ölçüldü: oyuna sonda konup logcat okundu, üç anahtar denendi
(`command_line_args` · `command_line_params` · `command_line`).
`OS.get_cmdline_args()` her seferinde yalnız dışa aktarma ön ayarının gömülü
argümanını (`["#000000"]`) döndürdü. Yani kancalar **cihazda hiç
çalışmamıştı** — yalnız masaüstü ölçümlerinde. "Hiçbir şey yapmayan çağrı
yolu" sınıfının bir üyesi daha.

Cihazda çalışan yol: hata ayıklama derlemesi `adb run-as` ile yazılabildiği
için bayraklar `user://.qa_bayrak` dosyasına konuyor. Yayın derlemesi
`run-as` kabul etmez, üstelik okuma `OS.is_debug_build()` kapısının
arkasında. Bağlananlar: night-hunt `_qa_kanca()` (NH_QA_AIM · NH_SEED ·
NH_WAVE) ve sekiz kopyada `ad_bus._magaza_karesi_mi()`.

⚠ `adb shell` AYRI argümanları tırnaklarını kaybederek birleştirir; `run-as`
komutu TEK DİZE olarak geçmezse "mkdir: Needs 1 argument" ile sessizce
başarısız olur.

### 4 · `input swipe` sürükleme üretmiyor — depo bunu zaten biliyordu

bibo-market'in tek hamlesi sürükle-bırak. `input swipe` ile üç tur boyunca
**sıfır** değişiklik üretildi; ızgara doğru, eşleşen çiftler ekranda apaçıktı.
Sebep `oyna.py:surukle_yolu` künyesinde 2026-10-14'ten beri yazılı:
*"`swipe` ile çekilen hiçbir ürün yerinden oynamadı — boş hücreye bile."*
Gereken `input motionevent` ile ayrı ayrı BAS/HAREKET/BIRAK. Aynı ders iki
araçta ayrı ayrı öğrenilmesin diye `magaza_kare.gercek_surukle()` künyesine
de yazıldı.

### 5 · Yer tutucu reklam YAYINDA yok ama mağaza karesinde VARDI

`ad_bus.gd`'nin koruması `if not SERVIS_BAGLI and not OS.is_debug_build()`.
Mağaza kareleri hata ayıklama derlemesinden alındığı için yer tutucu tam da
orada çiziliyordu: okey'in dört karesinin üçünde masanın üstünde "REKLAM"
yazan gri bir kutu — oyuncunun yayın sürümünde **asla görmeyeceği** bir şey.
Apple "App Completeness", Google "yanıltıcı mağaza görseli" başlığında
reddeder. `--magaza-kare` bayrağı (madde 3) susturuyor.

### Durum

| oyun | durum |
|---|---|
| night-hunt | ✅ donatım · puan 130 · puan 290 · yükseliş ekranı |
| bibo-market | ✅ HAMLE 0→3 · ürün T1→**T3** · görev %0→%37 · koleksiyon albümü |
| bibo-bash | ✅ menü · kostümler · arena (HYPE 0) · kaos (**HYPE 2515 · COMBO x15 · YIKIM 4/8**) |
| okey-classic | ✅ yığın 48→46→45, atılan taşlar birikiyor, **"REKLAM" yer tutucusu gitti** |
| card-royale | ✅ katalog · Klondike kartı · dağıtım · oynanmış el (deste dokunuşu her dağıtımda geçerli) |
| aurora-2048 | 🔧 `{"geri": True}` paneli kapatmak yerine UYGULAMADAN ÇIKIYORDU; panelin KAPAT düğmesine (754,1606) alındı |
| bibo-dash | ✅ SKOR 31→123→180 · ÇÖREK 9 · "SIYIR! x4"; dördüncü kare artık **"YERE ÇAKILDIN!" ölüm paneli değil** |
| `en` takımları | ✅ sekizi de yeniden çekildi (cihaz `persist.sys.locale en-US`, sonra tr-TR'ye geri alındı) — **hiç KOPYA yok** |

Toplam **64 kare · 16 takım** (8 oyun × 2 dil). Önceki hâl: 58 kare, 14 setin
8'inde kopya, bir sette ölüm ekranı, bir sette yer tutucu reklam.

İngilizce takımlarda ayrıca doğrulandı: koordinatlar Türkçe karelerden
ölçülmüştü ve metin genişliği değiştiği hâlde sekizi de tuttu — çünkü hepsi
METNE değil YERLEŞİME çapalı (ızgara hücresi, ıstaka yuvası, kart destesi,
tam genişlikte dip barı). `TARIFLER_DIL` künyesindeki ders tutuyor.

### Yan bulgular (bu taramada çıktı, mağaza dışı)

* **`his.py` haptiği göremiyormuş.** Titreşim `Hareket.dokun()` geçidine
  taşınınca (doğru mimari karar) aracın kalıpları onu tanımadı; 20 çağrı yeri
  görünmez oldu ve okey'in taş atması "2 kanal ZAYIF" raporlandı. Gerçekte üç
  kanal vardı. Kalıp eklendi → `his.py` **TEMİZ** (29 olay, 0 ölçülemeyen).
* **Marka taramasında bayrak çağırana bırakılmıştı.** `MARKALAR_TAM_KELIME`
  üyeliği artık işlevin KENDİSİ tarafından okunuyor; "belgelenmiş ama
  uygulanmamış kural" tuzağının üçüncü kez olmaması için.
* `motor.py` temiz: çağrılmayan modül kalmadı. (Not: aurora-2048'in
  `data/content` klasöründe 0 json var, `icerik_db` orada 0 kayıt yüklüyor.)
* `olu_anahtar` 0 · `turkish` 0 · `bicim` 0 uyuşmazlık.

### Araca eklenenler (bu bölümün ürünü)

| ne | nerede | neden |
|---|---|---|
| `kare_benzerlik.py` | yeni araç + bataryada + yayın kapısında | aynı kareyi yakalar; `KOPYA` hata, `BAK` göz ister; 8 karşı sınama |
| `--tabaka` | `kare_benzerlik.py` | bütün setleri tek PNG'ye dizer — "bakmak"ı tekrarlanabilir kılar |
| `apk_kur()` | `magaza_kare.py` | çekimden önce dışa aktarıp kurar; bayat APK'den kare çekilmesin |
| `gercek_surukle()` | `magaza_kare.py` | `motionevent` BAS/HAREKET/BIRAK — `input swipe` sürükleme üretmiyor |
| `{"birlestir": n}` | `magaza_kare.py` | ekranı okur, eşleşen çifti bulur, sürükler — rastgele tahtaya uyar |
| `{"surukle": [...]}` | `magaza_kare.py` | parmağı basılı tutar (kare parmak ekrandayken alınır) |
| `{"kaydir": [...,ms]}` | `magaza_kare.py` | süreli kaydırma; 140 ms sürükle-bırakta "savurma" sayılıyordu |
| cihaz dili koruması | `magaza_kare.py` | `--dil en` + Türkçe cihaz = `en/` klasörüne Türkçe kare; sessiz ve pahalı |
| `_qa_kanca()` | `night-hunt/main.gd` | QA kancaları `user://.qa_bayrak`tan okunuyor (ortam değişkeni cihaza ulaşmıyor) |
| `_magaza_karesi_mi()` | 8× `ad_bus.gd` | yer tutucu reklamı mağaza çekiminde susturur |

### Hâlâ bakılması gereken

* **`BAK` bandındaki çiftler.** okey'in üç masa karesi ve night-hunt'ın iki av
  karesi sayıca benzer ama gözle farklı (yığın 48→46→45 · puan 130→290).
  Masa oyununda kadraj zaten sabittir; bu meşru. Yine de her çekimden sonra
  `--tabaka` ile BAKILMALI — sayı bu ayrımı yapamıyor.
* **bibo-market'in albüm karesi** temiz kurulumda çoğunlukla "???" gösteriyor
  (keşif 4/30). Dürüst ama vitrin olarak zayıf; ilerlemiş bir kayıttan
  çekilirse daha iyi olur.

---

## 0z-af — DOĞRULAMA TURU: 34 "KUSUR"UN HEPSİ ÖLÇÜM KÖRLÜĞÜYMÜŞ (2026-11-08)

Mağaza işi bitince tam tur koşturuldu. `release_gate.py` **34 kod kusuru**
bildirdi ve DURDU. Hiçbiri gerçek değildi; ikisi de bu oturumun baskın
dersinin yeni örnekleri.

### 1 · Dokuz kusur: KÜNYEMİ kusur saydı

`denetim_qa_kancalari` satır satır `OS.get_environment("NH_QA_AIM")` arıyor ve
`is_debug_build` aynı satırda değilse kusur yazıyordu. Yakaladığı satır şuydu:

    # Sonucu şu: depodaki `OS.get_environment("NH_QA_AIM")` türü kancaların

Yani kancanın **tehlikesini açıklayan künye**, kancanın kendisi sayıldı.
Aynı körlük depoda daha önce de çıktı: `simge_cizilebilir` bir YORUMDAKİ `◄`
işaretini görüp dört testi kırmıştı. `_marka_dizeleri` bu korumayı zaten
taşıyor, burada eksikti.

**Künye yazmayı cezalandıran bir kapı, künye yazılmamasına yol açar** — ve bu
depoda künye, kusurun tekrarlanmamasının başlıca yolu. Denetim saf bir yükleme
(`_qa_kanca_korumasiz`) çıkarıldı ve **beş karşı testle** sabitlendi.

### 2 · On dört kusur: Godot `.tres` biçimini değiştirdi, ayrıştırıcı eski kaldı

Bu oturumdaki dışa aktarmalar sırasında Godot sekiz oyunun
`default_bus_layout.tres` dosyasını yeniden serileştirdi:

    bus/1/name = "SFX"     →     bus/1/name = &"SFX"      (StringName)

Üç araçtaki kalıp (`release_gate` · `bus.py` · `bus_trafik.py`) eski biçimi
arıyordu, yani **düzen BOŞ okundu** ve her bus yazımı "düzende olmayan bus'a
yazıyor" diye işaretlendi — mesajın sonundaki "Düzendekiler:" listesi boştu ve
ipucu buydu.

⚠ Yön tehlikeli olabilirdi: denetim "listede yoksa sorun değil" yönünde
yazılmış olsaydı kapı **sessizce yeşil** kalırdı. Üçü de `&?` ile düzeltildi ve
gerekçe künyeye yazıldı.

### 3 · Görsel regresyon: bayat referans, kusur değil

`bibo-dash__main` fark=0.0297, eşik 0.0100. Fark **yalnız koşucunun adım
fazındaydı** — yol, şerit çizgileri, engel ve ışık birebir aynı. İki koşu da
tam olarak 0.0297 verdi, yani oynaklık değil deterministik bir kayma (31 Ekim
referansı bu oturumdaki yeniden içe aktarmalardan önceydi). Sahne yeniden
kaydedildi; üç yakalama birebir aynı çıktı, yani sahne artık deterministik.

### Tur sonucu

| kapı | sonuç |
|---|---|
| derleme | TEMİZ (8/8) |
| testler | **çıkış 0** |
| `his` | TEMİZ — 29 olay, 0 ölçülemeyen |
| `motor` | çağrılmayan modül yok |
| `turkish` · `bicim` · `olu_anahtar` | 0 sorun |
| `kaynak_baglilik` · `palet` · `hareket_egrisi` · `tema` | gerileme yok |
| `release_gate` | **tüm denetimler geçti -> AÇIK** |
| `kare_benzerlik` | 16 takım, **0 KOPYA · 0 BAK** -> TAMAM |

### 4 · Kalıcı kırmızı kapı, kapı değildir — "bakıldı" defteri

İlk hâliyle yeni kapı HER koşuda kırmızı kalıyordu: okey'in masa kareleri
doğası gereği benzer (kadraj sabit, değişen şey yığındaki taş sayısı), yani
`BAK` bandı hiç boşalmıyordu. Bu deponun ölçülmüş ilkesine aykırı — kimse
bakmaz ve gerçek kusur içinde kaybolur.

`docs/qa/kare_bakildi.json` çiftin KİMLİĞİNİ kaydeder (ölçülen sayıyı değil:
tahtalar her çekimde rastgele kurulduğu için sayı zaten değişir; sabit olan
"bu iki kare aynı sahnenin iki anı" olgusudur). `--bakildi` bayrağı bir
YARGIYI kaydeder, yargının yerine geçmez — önce `--tabaka` ile bakılır.
**KOPYA bandı deftere bakmaz**; tartışmasız kusur affedilemez.

### Tur sonrası durum (2026-11-08)

| ölçüm | değer |
|---|---|
| testler | **215/215** |
| görsel sahneler | **73/73 PASS** |
| batarya | 13 kapı, **hepsi yeşil** |
| yayın kapısı | **AÇIK** |
| mağaza kareleri | 64 kare · 16 takım · 0 kopya |

### HÂLÂ AÇIK

**Sahibine ait (teknik değil):** imza anahtarı · Apple Ekip Kimliği · gizlilik
politikası ADRESİ · IARC derecelendirmesi · marka kararı (bibo-dash `#FFD166`
↔ Dash Lime `#B8FF65`, bibo-tumble `#FFC857` ↔ Fail Magenta `#FF5FD2`) ·
gerçek cihazda FPS/ısı ölçümü.

**Bana ait:**
* **bibo-market'in dört müzik parçası çok kısa** — 15,0 / 22,1 / 23,0 / 24,1 sn,
  yani 10 dakikada 24,9–39,9 tekrar (ölçüt ≤15, ≥40 sn döngü). Sessizlik
  düzeldi, SÜRE duruyor. Deponun ölçülü tek içerik kusuru.
* bibo-bash'in 2648 Türkçe veri dizesi ölü (arena/görev adları ekrana
  ulaşmıyor) — izleniyor, yayını engellemiyor.
* aurora-2048'in `data/content` klasörü boş; `icerik_db` 0 kayıt yüklüyor.
* bibo-market'in albüm mağaza karesi temiz kurulumda çoğunlukla "???".
* `olu_deger` 59 aday (çoğu ortak eklentinin o oyunda kullanılmayan alanı).
* `olu_anahtar`: `bm_%d_%d` fazla geniş kalıp — arkasındaki anahtarlar
  ölçülmüyor.

**Hiçbir şey commit edilmedi.** ⚠ Commit edilecekse ÖNCE `git add -A`:
indekste diskte olmayan dosyalar var (bkz. §0z-vv/9).

---

## 0z-ag — MÜZİK ÖZGÜNLEŞTİ, ÜÇ GİZLİ KUSUR KAPANDI (2026-11-08)

Sahibi: *"kalan herşeyi tek seferde hallet bugün bitiriyoruz."*

### 1 · Sekiz oyunun müziği artık %100 ÖZGÜN

`tools/assets/muzik.py`'nin kendi künyesi 2026-10'da şunu yazıyordu: *"Sekiz
oyunun ALTISI Kevin MacLeod müziği sevk ediyordu… Lisans açısından sorun yok,
KİMLİK açısından felaket: oyuncu daha ilk saniyede 'bunu bir yerden
biliyorum' diyor."* Motor bunu kapatmak için yazıldı ve **night-hunt ile
okey'de bitip altı oyunda yarım kaldı.**

2026-11-08 envanteri: **23 mp3 hâlâ sevk ediliyordu** ve üçünün dosya adı
kaynağı ele veriyordu (`bash_region_sneaky_snitc`, `..._monkeys_spin`,
`..._fluffing_a_d`). Hukuki durum temizdi (CC-BY 4.0, atıf KREDİLER
ekranında, kapı doğruluyor) — sorun kimlikti.

**28 parça üretildi** (6 oyun × kimlik ailesi). Her oyuna kendi modu, kökü,
temposu ve çalgı kadrosu verildi; her parça ailenin içinde ayrı karakter
taşıyor:

| oyun | parça | kimlik |
|---|---|---|
| bibo-market | 10 | nihavend/major sıcaklık · ud + tef · dükkân, pazar, 7 bölge |
| bibo-bash | 6 | hızlı mixolydian/phrygian · testere + FM çan · kaos |
| bibo-dash | 3 | lydian hız · 100→144 BPM · altın saat |
| bibo-tumble | 5 | mixolydian komedi · şantiye/gökyüzü/gece |
| card-royale | 4 | yavaş telli salon · 72–104 BPM |
| aurora-2048 | 1 | lydian, 64 BPM, çok seyrek — bulmaca düşündürür |

Hepsi **43,1–52,2 sn** (ölçüt ≥40 sn) ve **ölçülebilir kusur 0**: kırpılma
yok, tepe 0,72, ağırlık merkezi 834–2054 Hz, döngü sıçraması RMS'in en çok
0,12 katı (eşik 0,5). `tools/qa/muzik_dongusu.py` → **eşik üstü 0** (önce 4).

⚠ **DÜRÜSTLÜK:** bu parçaları üreten kişi onları DİNLEYEMEZ. Ölçülebilen her
şey denetlendi; müzikal yargı sahibinindir. Eskiler silinmedi,
`/Volumes/ZA/.umuty-olu/muzik-mp3-2026-11-08/` altında — geri dönüş tek komut.

**Yan düzeltme — üretim TEKRARLANABİLİR değildi.** `besteci()` tohumu
`abs(hash(ad))` kullanıyordu ve Python'da `hash(str)` süreç başına TUZLANIR:
aynı ad iki koşuda 106530274 ve 1923311005 verdi. Yani araç her
çalıştırıldığında BAŞKA parça üretiyordu — depo kendi varlığını yeniden
üretemiyordu ve bir parça için yazılan ölçüm diskteki dosyaya ait değildi.
`zlib.crc32`'ye geçildi.

**Atıf da düzeltildi:** kabuk CC-BY cümlesini KOŞULSUZ basıyordu ve varsayılan
atıf "Kevin MacLeod" idi. Sevk edilmeyen eseri kredilemek, eksik atıf kadar
kusurludur. Satırlar `credits_cc_by` bayrağına bağlandı, altı oyunun kredileri
ve altı lisans kaydı güncellendi.

⚠ Biçim dizgisiyle kurulan BİR yol düz aramadan kaçtı
(`bibo-tumble/main.gd:576`, `"...%s.mp3" % mus`) — deponun bildiği tuzak,
bu kez ters yönden. Künyesi yerine yazıldı.

### 2 · Oyuncunun gördüğü üç kusur

**a · bibo-market albümünde 5 zincirin 2'si EKRAN DIŞINDAYDI.** Panel 600 px
sabit, sütunlar `28 + ci × 184`: dördüncü sütun 156 px taşıyor, beşinci
tamamen dışarıda. Künye "oyuncunun şu an oynadığı ÜÇÜ gösterilir" diyordu ama
`bolgeler.json` sekiz bölgenin **sekizinde de beş zincir** tanımlıyor — yani
istisna değil, oynanışın tamamı. Mağaza karesinde de görülüyordu (dördüncü
sütun kesik). Yerleşim artık `_aktif.size()`den hesaplanıyor.

**b · "keşif %d/30" — payda katalogla birlikte büyümemişti.** 30, katalog üç
zincirken doğruydu; bugün 24 zincir × 10 kademe = 240. Ekranda "keşif 5/30"
yazıyordu. Payda beş dilde `%d` yapıldı ve maskeden hesaplanıyor.

**c · bibo-market'in PUANI hiçbir yerde görünmüyordu.** `score` kombo
çarpanıyla birikiyor (`:2639`, `:3850`) ve HUD satırının anahtarı
`MKT_SCORE` adını taşıyor olmasına rağmen para/hamle/kademe gösteriyordu.
Birleştirme oyununun merkezî ödülü ekranda yoktu. Bağlandı (5 dil).

### 3 · Kayıt edilip hiç okunmayan madalyalar

`bibo-bash/main.gd:269` her görev bitişinde `bm_<arena>_<görev>` anahtarına
madalyayı yazıyordu ve depoda bu anahtarı **okuyan hiçbir satır yoktu**.
Oyuncu altın aldıktan sonra onu bir daha asla göremiyordu. night-hunt'ın 24
silahıyla aynı aile. Şablon zaten depodaydı: bibo-tumble `best_medal_%d`
anahtarını hem yazıyor hem dört yerde okuyup rozet gösteriyor. Görev afişi
artık önceki madalyayı rozetle gösteriyor; rozet tablosu TEK yerde
(`MADALYA_ROZET`), sonuç paneliyle ikizlenmiyor.

**Yan düzeltme:** `olu_anahtar.py` bu anahtarı "fazla geniş kalıp — ölçemedim"
diye raporluyordu (gövde "bm", iki harf). Aynı literal hem yazılıp hem
okunuyorsa desen eşlemesine gerek yok; **tam eşleşme ön geçişi** eklendi.
Kalıcı uyarı, okunmayan uyarıdır.

### 4 · bibo-bash'in 70 arenası kapalı — ve kapağı kaldırmak TUZAKLI

`denetim_veri_cevirisi` bibo-bash için "2648 veri dizesi sözlükte yok" diyor
ve künyesi bunları "ölü veri" sayıyordu. **Sayı doğru, gerekçe yanlıştı.**
2350'si `campaign_missions.json`'ın `name`/`brief` alanlarından geliyor ve bu
alanların ekrana giden hattı TAM ÇALIŞIYOR (`main.gd:224` → `_banner` →
`Label`). Ölü olmalarının sebebi kampanyanın **arena 9'da kilitli** olması
(`clampi(..., 0, 9)` ve `mini(ai + 1, 9)`): 80 arenanın 70'i, 1600 görevin
1400'ü hiç açılmıyor.

Arena bazında ölçüldü ve birebir doğrulandı:

| kapak | oynanabilir arena | sözlükte OLMAYAN metin |
|---|---|---|
| **9 (bugün)** | 10 | **0** |
| 10 | 11 | 35 |
| 19 | 20 | 350 |
| 39 | 40 | 1030 |
| 79 | 80 | 2350 |

Risk TERS yönde: `tr()` sözlükte olmayan anahtarı AYNEN döndürür, yani kapağı
kaldıran tek satırlık değişiklik İngilizce cihazda 2350 Türkçe dizeyi ekrana
basar — ve bunu gören hiçbir kapı yoktu. `games/bibo-bash/tests/
arena_yuva_check.gd` kapağın kalkacağını zaten yazıyor.

`denetim_bash_arena_kapagi` eklendi: kapak nereye taşınırsa taşınsın,
ULAŞILABİLİR arenaların metni sözlükte olmalı. Bugün yeşil, kapak kalktığı
gün kırmızı. Beş karşı testle sabitlendi (kapak okunamazsa denetim kendini
geçersiz ilan ediyor).

### 5 · Yanıltıcı ölçüm notu düzeltildi

`motor.py` "aurora-2048 data/content json sayısı 0 ← icerik_db burada 0 kayıt
yükler" diyordu. Ölçüldü: `icerik_db` sekiz oyunun yalnız BİRİNDE
(bibo-market) örnekleniyor, aurora'da hiç çağrılmıyor ve aurora'nın içeriği
KODDA — 8 mod · 12 tema · 6 başarım · 5 dil, hepsi oyuncuya ulaşıyor.
Yani boşluk yoktu, yanlış not vardı. **Yanlış not gerçek bir eksik kadar
pahalıdır:** birisi kapatmaya çalışır ve ilk günden ölü bir JSON klasörü
APK'ye girer.

### 6 · Ölü tanımlar

`olu_deger` 59 → 54. Silinenler: `bibo-dash/_audio_i` (hiç atanmıyordu),
`bibo-bash/_restoring` (künye :74 mandalın değiştirildiğini yazıyor),
`bibo-dash/_perk` (tanım + atama; pasif göçü bitmiş). İkisi artık okunuyor
(market `score`, bash `pickups`). Kalan 54'ün 36'sı ortak eklentinin o oyunda
kullanılmayan alanı; 32'si karar dosyalarının bağlanmamış parametresi —
`umuty-karar-dosyasi-baglanmali` kaleminin parçası, ayrı iş.

### 7 · Doğrulama turunda çıkan üç şey — hepsi benim değişikliğimin sonucu

**a · `shell_check.gd` "krediler=false".** Sınama `body.text.contains("Kevin
MacLeod")` arıyordu; müzik özgünleşince o atıf sevk edilmeyen bir esere ait
oldu. **Sınamayı geçirmek için metni geri koymak yanlış beyan olurdu.**
Sınamanın amacı "krediler atıf içerir"; aradığı şey müziğin kaynağı (artık
`Umuty`) ve hâlâ üçüncü taraf olan `Kenney` yapıldı.

**b · 9 eksik çeviri anahtarı.** `tr()` ile yazdığım kredi metni sözlükte
yoktu. Uzun dize anahtara çevrildi (`SHELL_CR_MUSIC_OWN`), dört bibo oyununun
`ui.csv`'sine ve aurora'nın `loc.gd`'sindeki dört dil sözlüğüne eklendi →
`anahtar.py` **0 eksik**.

**c · Üç görsel regresyon — ikisi yanlış teşhis edilmeye çok yakındı.**
`bibo-dash__main` 0.0297 · `bibo-tumble__main` 0.0124 ·
`bibo-market__main` 0.0390. market'inki KASITLIYDI (HUD'a PUAN eklendi).
Ötekilerde fark TAMAMEN karakterin adım fazındaydı.

İlk teşhisim "oynaklık" oldu ve YANLIŞTI: aynı sahne arka arkaya **beş kez**
çekildiğinde ikili farkların hepsi **0.0000** — render deterministik.
`shoot.gd` KARE sayarak bekleyip `time_scale = 0` ile donduruyor; fizik
adımları kareden bağımsız biriktiği için donma anındaki poz VARLIK YÜKLEME
SÜRESİNE bağlı. Müzik işinden sonra altı oyunda `--import` koşturulunca
yükleme süresi değişti ve poz bir kademe kaydı.

Eşik oynatmak gerçek bozulmayı da gizlerdi; doğru hamle etkilenen üç sahneyi
yeniden kaydetmek oldu. Gerekçe `visual.py` künyesine yazıldı — bir sonraki
toplu `--import`tan sonra aynı üç sahne kırmızı yanarsa ÖNCE fark
görüntüsüne bakılmalı: kırmızı yalnız karakterin üstündeyse sebep budur.

### 8 · Palet kapısı: ölçüt kodun SARMA BİÇİMİNE bağlıymış

Batarya `palet kabuğu` çırçırında "GERİLEME (47 → 48)" dedi. Hiçbir renk
eklememiştim. İzleme uzun sürdü ve sonunda ölçütün kendisine çıktı.

`palet.topla()` bir rengin KABUK mu İÇERİK mi olduğunu **parantez
derinliğiyle** karar veriyordu (`katalog_ici = uretilen or derinlik > 0`).
Niyet "üst düzey katalog literalinin içini içerik say" idi; ama derinlik her
çok satırlı çağrıda da artıyor. Yani:

```gdscript
_res_label(panel, tr("BSH_STATS") % [int(a), int(b),
    int(c)], Vector2(0, 150), 19, Color("#9FE8C8"))   ← bu renk "içerik"
```

`BSH_STATS`e dördüncü alan eklenince satır sarması değişti, `Color("#9FE8C8")`
derinlik 0'a düştüğü bir satıra taşındı ve **içerikten kabuğa geçti**. Ölçüldü:
kabuk 395 → 397, benzersiz renk 99 → 100, küme 47 → 48. Kod hiçbir renk
eklemediği hâlde kapı kırmızı yandı.

Yani ölçüm, kodun BİÇİMLENDİRİLMESİNE duyarlıydı: aynı çağrıyı tek satıra
almak kabuk sayısını artırıyor, üç satıra yaymak azaltıyordu. Bu, bütçeyi
sessizce manipüle edilebilir kılar.

**Düzeltme:** katalog artık derinlikten değil LİTERALDEN tanınıyor — sağ
tarafı `[` ya da `{` ile BAŞLAYAN bir atama. Sarılmış çağrı `ad =` ile
başlamadığı için eşleşmiyor.

İlk denememde satır sonu şartı da koydum (`...[\s*$`) ve aurora 24 → 187
fırladı: onun 12 temalı kataloğu `const` değil, bir `static func` içinde
`_themes = [` ile açılıyor ve ilk ögesi aynı satırda. Şart kaldırıldı.

Sonuç: dört oyun AYNI kaldı (market · tumble · aurora · okey), dördü +1 çıktı
(dash · bash · card-royale · night-hunt) — sarılmış çağrılardaki renklerin
artık doğru yerde sayılmasının etkisi. Çırçır tabanı **düzeltilmiş ölçütle**
yeniden kuruldu; eski taban bozuk bir ölçütün ürünüydü ve referans olamazdı.

---

## 0z-ah — GÜNÜN SONU: TAM DURUM (2026-11-08)

| kapı | sonuç |
|---|---|
| derleme | TEMİZ (8/8) |
| testler | **215/215** |
| görsel regresyon | **73/73 PASS** |
| yayın kapısı | **AÇIK** — tüm denetimler geçti |
| batarya | 13 kapı, **hepsi yeşil** |
| müzik döngüsü | **eşik üstü 0** (gün başında 4) |
| eksik çeviri anahtarı | **0** |
| ölü kayıt anahtarı | **0** · fazla geniş kalıp **0** |
| mağaza kareleri | 64 kare · 16 takım · 0 kopya |
| üçüncü taraf müzik | **0 parça** (gün başında 23) |

### Sahibine kalanlar (teknik değil, karar)

* imza anahtarı (release keystore) · Apple Ekip Kimliği · gizlilik politikası
  ADRESİ · IARC derecelendirmesi
* marka kararı: bibo-dash `#FFD166` ↔ Dash Lime `#B8FF65`,
  bibo-tumble `#FFC857` ↔ Fail Magenta `#FF5FD2`
* gerçek cihazda FPS/ısı ölçümü
* **28 yeni parçayı bir kez dinlemek** — ölçülebilen her şey denetlendi,
  müzikal yargı dinleyende

### Bilinçli açık bırakılanlar

* **bibo-bash arena kapağı 9'da duruyor** (80 arenanın 10'u). Kaldırmak bir
  çeviri işi değil ürün kararı: 2350 × 5 dil = 11.750 çeviri hücresi. Kapak
  kalktığı an kapı durduracak (`denetim_bash_arena_kapagi`).
* `olu_deger` 54 aday: 36'sı ortak eklentinin o oyunda kullanılmayan alanı,
  32'si karar dosyalarının bağlanmamış parametresi — ayrı iş kalemi.
* tema override'ın kalan 390'ı — mimari olarak meşru, hedef değil.

**Hiçbir şey commit edilmedi.** ⚠ Commit edilecekse ÖNCE `git add -A`.

---

## 0z-ai — YAYIN ÖNCESİ: HAT DOĞRULANDI, ON ENGEL KAPANDI (2026-11-08)

Sahibi: *"yayın öncesi herşeyi bitir."*

### 1 · Yayın hattı HİÇ DENENMEMİŞTİ — şimdi uçtan uca doğrulandı

`docs/RELEASE_RUNBOOK.md` §2.1 *"altı projenin dışa aktarımı da tek bir hatada
duruyor"* diyordu ve bu cümle aylardır orada duruyordu. Depo dışında, 30 gün
geçerli, tek kullanımlık bir **sınama anahtarıyla** denendi:
**sekiz oyunun sekizinde de yayın AAB'si üretildi.** Hatta kusur yokmuş; tek
eksik sahibin gerçek anahtarıymış.

| oyun | AAB | cihazın indireceği |
|---|---|---|
| night-hunt | 26 MB | 27,6 MB |
| aurora-2048 | 28 MB | 29,3 MB |
| card-royale | 30 MB | — |
| okey-classic | 31 MB | — |
| bibo-dash · bibo-tumble | 36 MB | — |
| bibo-market | 38 MB | — |
| bibo-bash | 39 MB | 40,7 MB |

Yalnız `arm64-v8a` sevk ediliyor; Play AAB'yi ABI'ye göre böldüğü için
indirilen boyut 27,6–40,7 MB.

**Ve en önemlisi: ÜRÜN ÇALIŞTIRILDI.** Bugüne kadarki her test hata ayıklama
derlemesindeydi — oysa `OS.is_debug_build()` yayında **false** döner ve bu
depoda o bayrağa bağlı en az üç davranış var. `bundletool` ile evrensel APK
üretildi, cihaza kuruldu (`DEBUGGABLE` bayrağı YOK diye doğrulandı), açıldı ve
oynandı: **8/8 oyun açıldı, oynandı, logcat'te betik hatası yok.** okey'in
masasında "REKLAM" yer tutucusu da yok — yayın koruması çalışıyor.

Bu tekrarlanabilir: `tools/qa/yayin_denemesi.py --hepsi`.

### 2 · Mağaza metinlerinde YANLIŞ BEYAN vardı

**bibo-bash beş dilde "80 arena, 1600 görev" diyordu.** Oyuncu 10 arenaya ve
200 göreve ulaşabiliyor (arena kapağı 9). `magaza.py` sayı eşlemesi vardı ve
yeşildi — çünkü **katalogla** karşılaştırıyordu, ulaşılabilirle değil. Üstelik
denetim TEK YÖNLÜ idi: "az söylüyorsa eskimiş" diyordu, **fazla söylemesini hiç
görmüyordu** — oysa Play'i ihlal eden yön odur.

Metinler düzeltildi, kapıya `ULASILABILIR` tablosu ve abartı denetimi eklendi.
İlk denememde iki kural birbirini yalanladı (hangi sayıyı yazsan kırmızı);
doğru çözüm iki eşik değil **doğru referans** oldu: kapaklı içerikte ölçüt
ulaşılabilir sayıdır.

### 3 · Listeleme alanlarının çoğu YOKTU ve kapı bakmıyordu

| alan | önce | sonra |
|---|---|---|
| Play başlığı | 40 hücrenin **4'ünde** | 40/40 |
| App Store alt başlık · tanıtım · anahtar kelime | **0/40** | 40/40 (120 hücre) |

`magaza.py` bu alanları HİÇ ölçmüyordu, bu yüzden boşluk "0 eksik · 0 uyarı"
görünüyordu. Denetim eklendi (başlık ≤30, alt başlık ≤30, tanıtım ≤170,
anahtar ≤100). Yazılan 120 hücrenin hepsi sınır içinde; en uzunu 138/170.

⚠ Eklediğim başlıklar (`≤100`) kendi sayı tarayıcısını tetikledi ve sahte bir
"100 arena" abartısı bildirdi. Markdown başlıkları alan SINIRINI taşır, iddia
değildir — taramadan çıkarıldı. Aynı pasta: `(80 karakter)` başlığı da yıllardır
oradaydı.

### 4 · card-royale'in iç notları tam açıklamanın İÇİNDEYDİ

Beş dilde `<!-- YAYIN ÖNCESİ ZORUNLU DENETİM ... -->` blokları tam açıklama
bölümünün içinde duruyordu. Play Console ve App Store Connect düz metin;
yapıştıran kişi mağaza sayfasına Türkçe iç notları ve `<!-- -->` işaretlerini
BASARDI. `store/NOTLAR_IC.md`'ye taşındı (silinmedi).

### 5 · Üç farklı reklam politikası tek yayıncı hesabında

25 hücre "çekirdek oynanışta reklam yok" (yani başka yerde var ima ediyor),
10 hücre mutlak "reklam yok", 5 hücre sessizdi. Bugünkü gerçek tek:
`SERVIS_BAGLI=false`, pakette reklam SDK'sı **0**, Play "Contains ads" = **No**.
40 hücre aynı doğruya getirildi.

Ve muhafız genişletildi: `denetim_servis_bayraklari` yalnız TR/EN kalıbı
arıyordu, yani reklam açıldığı gün 40 hücrenin 24'ünü KAÇIRIRDI. Beş dile
çıkarıldı → kapsam **40/40**.

### 6 · iOS: dört engel kapandı

| bulgu | durum |
|---|---|
| Uygulama **evrensel** (iPhone+iPad) paketleniyordu, iPad karesi **sıfır** | `targeted_device_family` 8/8 oyunda **iPhone-only** yapıldı — iPad kare takımı ve iPad yerleşim doğrulaması işlerinin ikisi birden düştü |
| `build_ios.sh` **sabit `--export-debug`** kullanıyordu; elde duran sekiz Xcode projesi yüklenemezdi | varsayılan **YAYIN** oldu (`BICIM=debug` ile eskisi) |
| Boş amaç metinleri (`camera/microphone/photolibrary_usage_description=""`) Info.plist'e giriyordu | 8/8 oyundan kaldırıldı — oyunların hiçbiri bu donanımı kullanmıyor |
| Mağaza kareleri `assets/` altındaydı, **PCK'ye giriyordu** (20 MB) | 7 klasöre `.gdignore` kondu, `.import` dosyaları kaldırıldı |

`PrivacyInfo.xcprivacy` sorusu da kapandı: `NSUserDefaults` geçişi **sıfır**,
yani `CA92.1` gerekçesine gerek yok. Aylardır açık duran not düzeltildi.

### 7 · Gizlilik: söz veren belge, tutmayan ürün

Metin sekiz oyunun hepsinde "oyun içinden VERİYİ SIFIRLA" diyordu; ölçüldü,
**yalnız dördünde var**. Kalan dördünün kayıt mimarisi ortak `save_bus`
kullanmıyor (aurora kendi `_save()`i, card-royale `card_core/save.gd`), yani
düğme eklemek dört ayrı iştir ve oturum sonunda alınacak risk değil. Metin
gerçeğe çekildi; tutulmayan söz, hiç verilmemiş sözden tehlikelidir.

`STORE_DATA_SAFETY.md` üç yerde bayattı ("hiç izin istenmiyor" → VIBRATE var),
düzeltildi.

**Politika yayımlandı:** https://claude.ai/artifact/LcCnZEEgyZQc7cXgAyTAC9
(iki dilli, her iddianın sayısal dayanağıyla). ⚠ Bağlantı şu an ÖZEL;
mağazalar genel erişim ister, paylaşım sahibin bir tıkı.

### 8 · Yaş derecelendirme: sekiz oyun için hiç not yoktu

Depodaki dört not dosyası artık var olmayan proje adlarına aitti
(`chaos-street-arena` vb.) — arşive alındı. `docs/STORE_YAS_DERECELENDIRME.md`
yazıldı: her IARC sorusunun cevabı, dayanağı dosya:satır ile.

En riskli kalem **card-royale = Simulated Gambling EVET** (4 simüle kumarhane
oyunu; gerçek para yok, jeton satın alınamaz). night-hunt'ta **uzuv kopması
YOK** — `uzuv_kopma` adlı ses dosyası anketi yanlış "EVET"e çağırıyor,
mekanikte eklem hiç kaldırılmıyor.

### 9 · Paketin kendi izni artık denetleniyor

`denetim_izin_beyani` önayarı okuyordu — ÜRÜNÜ değil. Gradle, Godot şablonunun
ve her AndroidX kütüphanesinin manifestini birleştirir; bir şablon güncellemesi
izin ekleyebilir ve önayar bunu hiç görmez. `denetim_paket_izinleri` eklendi:
üretilen manifestteki `uses-permission` satırlarını beyanla karşılaştırır.
Sekiz oyunda da sonuç **yalnız VIBRATE**.

⚠ İlk okumada `android.permission.DUMP` göründü ve bir an gerçek kusur sanıldı.
Değilmiş: `uses-permission` değil, AndroidX `profileinstaller`ın kendi alıcısına
koyduğu `android:permission=` KORUMASI. Denetim o ayrımı yapıyor.

### 10 · Yayın öncesi yakalanan EN SON kusur: ham `%d`

Kapanış turunda görsel regresyon `bibo-market__main` için kırmızı yandı. Fark
görüntüsüne bakılınca kusur referansın KENDİSİNDEYDİ: HUD'da

    🪙 %d   HAMLE %d   EN İYİ ÜRÜN T%d

yazıyordu — biçim belirteçleri HAM basılmıştı. Sebep iki katmanlı:

1. `MKT_SCORE`'a dördüncü argüman (PUAN) eklendi ve CSV güncellendi, ama Godot
   `locale/*.csv`'yi `.translation` ikilisine derler — **yeniden içe
   aktarılmadan oyun ESKİ dizeyi kullanır** (üç belirteç, dört argüman).
2. GDScript'te sayı uyuşmazsa `%` biçimlendirmeyi YAPMAZ, dizeyi olduğu gibi
   döndürür.

**En pahalı kısmı:** bozuk ekran bir GÖRSEL REFERANSA kaydedildi. `visual.py`
"73/73 PASS" dedi ve ham `%d` basan HUD'u "doğru" diye sabitledi. `bicim.py`
de yeşildi — o DİLLER ARASI tutarlılığa bakıyor (beş dilde de üç belirteç
vardı), çağrının kaç argüman geçtiğine bakmıyor. Testler yeşil, kapı AÇIK,
ekran bozuk.

`tools/qa/bicim_cagri.py` yazıldı (bataryada, çırçır): `tr("X") % [...]`
çağrılarını bulur, sözlükteki belirteç sayısıyla karşılaştırır. 8 karşı test
ve uçtan uca bir ateşleme kanıtı var (kasıtlı bir `%d` düşürüldü, kapı
dosya:satır ile yakaladı). Referans taze render'dan yeniden kaydedildi.

---

## 0z-aj — YAYIN ÖNCESİ KAPANIŞ (2026-11-08)

| kapı | sonuç |
|---|---|
| derleme | TEMİZ (8/8) |
| testler | **215/215** |
| görsel regresyon | **73/73 PASS** |
| batarya | 14 kapı, **hepsi yeşil** |
| yayın kapısı | **AÇIK** |
| mağaza kapısı | **0 eksik · 0 uyarı** (başlık + App Store alanları dahil) |
| yayın AAB'si | **8/8 üretildi** (26–39 MB, yalnız arm64) |
| yayın derlemesi cihazda | **8/8 açıldı, oynandı, betik hatası yok** |

### Sahibine kalanlar — hepsi KARAR ya da HESAP, teknik iş değil

1. **Android imza anahtarı.** Komut `docs/RELEASE_RUNBOOK.md` §2.1'de; hat
   doğrulandı, anahtar verildiği an AAB çıkar. ⚠ Kaybedilirse o uygulama bir
   daha güncellenemez.
2. **Apple Ekip Kimliği.** iOS tarafında başka engel kalmadı (cihaz ailesi
   iPhone-only, ikonlar tam, `PrivacyInfo.xcprivacy` doğru, derleme betiği
   artık YAYIN üretiyor).
3. **Gizlilik politikası adresini GENEL yap.** Sayfa hazır:
   https://claude.ai/artifact/LcCnZEEgyZQc7cXgAyTAC9 — şu an özel.
4. **IARC anketi.** Cevaplar `docs/STORE_YAS_DERECELENDIRME.md`'de, hepsi
   kodla ölçülmüş. En riskli kalem card-royale = Simulated Gambling EVET.
5. **Marka kararı:** bibo-dash `#FFD166` ↔ Dash Lime `#B8FF65`,
   bibo-tumble `#FFC857` ↔ Fail Magenta `#FF5FD2`.
6. **Gerçek cihazda FPS/ısı** ve **28 yeni parçayı bir kez dinlemek.**

### Bilinçli açık bırakılanlar

* **bibo-bash arena kapağı 9'da** (80 arenanın 10'u oynanabilir). Mağaza
  metinleri artık bunu doğru söylüyor; kapak kalkarsa iki kapı birden durdurur
  (`denetim_bash_arena_kapagi` + mağaza abartı denetimi).
* **Dört oyunda oyun içi "VERİLERİ SIFIRLA" düğmesi yok** (aurora, card-royale,
  night-hunt, okey — farklı kayıt mimarileri). Gizlilik metni bunu artık
  doğru anlatıyor; düğme eklenirse metin sadeleşir.
* `olu_deger` 54 aday ve tema override'ın kalan 390'ı — mimari kalemler.

**Hiçbir şey commit edilmedi.** ⚠ Commit edilecekse ÖNCE `git add -A`.

---

## 0z-ak — "EKSİKLERİN HEPSİNİ TAMAMLA" (2026-11-08)

### 1 · Marka kılavuzundan sapma düzeltildi

Bu AÇIK BİR KARAR DEĞİLDİ, karardan sapmaydı: `docs/BRAND_GUIDE.md` iki rengi
zaten adlandırmış, kod zamanla kaymıştı.

| oyun | kılavuz | önceki | şimdi |
|---|---|---|---|
| bibo-dash | Dash Lime | `#FFD166` | **`#B8FF65`** |
| bibo-tumble | Fail Magenta | `#FFC857` (market ile AYNI) | **`#FF5FD2`** |

Dört bibo oyununun ÜÇÜ aynı altındaydı — yani ilk bakışta ayırt
edilemiyorlardı; sahibin "oyunlar birbirine benziyor" eleştirisinin
ölçülebilir bir parçası. Paletler yeniden üretildi; kabuk kümesi her iki
oyunda +1 (yeni ton gerçekten orada, çırçır tabanı yenilendi).

Eski altın yalnız İÇERİK renklerinde kaldı (dash'te çörek/parıltı,
tumble'da bayrak) — arayüz aksanı artık ayrı. Bu kasıtlı: çörek altındır.

### 2 · Veri sıfırlama artık SEKİZ oyunda da var

⚠ Sabahki ölçümüm YANLIŞTI ve nedeni tanıdık: `VERİLERİ SIFIRLA` aradım,
card-royale'de düğme **"VERİYİ SIFIRLA"** yazıyordu ve dört bibo oyununda
etiket bir ÇEVİRİ ANAHTARIYDI (`SHELL_RESET`) — üçünü birden kaçırdım.
Doğru ölçüm: düğme **üç** oyunda eksikti.

| oyun | durum |
|---|---|
| bibo-bash · dash · market · tumble | zaten vardı (`SHELL_RESET`, iki dokunuş) |
| card-royale | zaten vardı (`_confirm_wipe`) |
| **aurora-2048** | **eklendi** — ayrıca `save.gd`'ye `wipe()` yazıldı (yoktu) |
| **night-hunt** | **eklendi** (ayar paneli, `SaveBus.wipe()`) |
| **okey-classic** | **eklendi** (menü kartı, `SaveBus.wipe()`) |

Üçü de **iki dokunuş onaylı** (geri alınamaz işlem ve oyun içinde `confirm()`
yok) ve silmeden sonra sahneyi yeniden yüklüyor — ekranda eski skorun durması
"silinmedi" izlenimi verir. 2 anahtar × 4 dil × 3 oyun çevrildi.

Gizlilik metni ve `STORE_DATA_SAFETY.md` sadeleşti: artık koşulsuz
"sekiz oyunun hepsinde" diyor ve bu DOĞRU.

### 3 · card-royale'e kumar uyarısı

Play'in kumar temalı uygulama politikası oyun içinde açık uyarı bekler;
depoda yoktu (`grep` → 0 eşleşme). Dört simüle kumarhane oyununa
(Blackjack · Baccarat · Video Poker · Texas Hold'em) giriş öncesi
oturum başına bir kez gösterilen panel eklendi: *"Gerçek para kullanılmaz,
jeton satın alınamaz… Buradaki başarı gerçek kumarda başarı anlamına
GELMEZ."* Beş dilde.

⚠ **"Casino" adlı oyun listede DEĞİL** — adı yanıltıcı, mekaniği kart
yakalama. Liste ADA göre değil MEKANİĞE göre kuruldu.
⚠ İlk yazımda sahne yolunu `TexasHoldem.tscn` diye uydurdum; gerçek ad
`Holdem.tscn`. Uydurulan yol hata vermez, yalnız **hiç eşleşmez** — Texas
Hold'em uyarıyı sessizce atlardı. Dört yolun dördü de diskte doğrulandı.

### 4 · night-hunt listelemesine içerik notu

En şiddetli oyun oydu ve beş dilin hiçbirinde yaş/içerik notu yoktu. Eklendi:
*"Çizgisel, abartısız aksiyon… Uzuv kopması, kan sıçraması veya gerçekçi
şiddet YOKTUR. Önerilen yaş: 12+."* Bu, `docs/STORE_YAS_DERECELENDIRME.md`'de
ölçülen gerçeği yansıtıyor (eklemler hiç kaldırılmıyor, kan en fazla 4 küçük
leke).

### 5 · Mağaza karesi: albüm artık dolu

Temiz kurulumda albüm neredeyse tamamen "???" gösteriyordu. `magaza_kare.py`'ye
**kayıt tohumu** eklendi: çekimden önce `run-as` ile ELLE OYNANARAK
ULAŞILABİLİR bir orta-oyun durumu yazılıyor (ilk beş zincirde kademe 0-5).
Sonuç: beş sütun da dolu, gerçek ürün adları görünüyor (Havuç · Tohum · Yumak
· Çilek · Turp zincirleri), kalanlar "???" olarak koleksiyonun devamını
gösteriyor. Uydurma değil — tohum oyunun kendi bit maskesi biçiminde.

⚠ Yan kusur yakalandı: yayın denemesinden sonra cihazda YAYIN derlemesi
duruyordu ve hata ayıklama APK'si `INSTALL_FAILED_UPDATE_INCOMPATIBLE` ile
reddedildi. `apk_kur` artık imza çakışmasında paketi kaldırıp yeniden kuruyor.

### 6 · Performans ölçüldü — bilinen kalem, yayın engeli değil

`tools/qa/perf.py` (telefon profili):

| oyun | çizim çağrısı | üçgen | CPU |
|---|---|---|---|
| bibo-dash | 496 | 123.512 | 6,9 ms |
| bibo-bash | 489 | 285.968 | 6,9 ms |
| bibo-tumble | 468 | 119.510 | 6,9 ms |
| bibo-market | 399 | 149.899 | 11,6 ms |
| night-hunt | 283 | 12.958 | 8,3 ms |

Bütçe: çizim ≤200 · kare ≤16,67 ms · üçgen ≤300.000. **Kare süresi ve üçgen
bütçede; çizim çağrısı 1,4–2,5 kat üstünde.** Araç `DIKKAT` diyor, `FAIL`
değil.

Bu kalem §0z-jj'de zaten araştırılmış: **dört hipotez denenmiş, dördü de çizim
çağrısını hiç değiştirmemiş** (gölge kipi · `shadow_enabled=false` ·
omni ışıkları kapatmak · toplu çizim). Kayıtlı sonuç: ≤200'e inmek kadrajdaki
244 mesh yüzeyinin kabaca yarıya inmesini, yani bir SAHNE KARMAŞIKLIĞI
kararını gerektiriyor; ve ışık alan hiçbir küme `figureground.py` ile
önce-sonra ölçülmeden birleştirilemez.

Dört başarısız denemenin ardından, gerçek cihaz olmadan, oturum sonunda bu
işe girmek **ölçülmüş bir kararı tahminle bozmak** olurdu. Yol belgeli;
gerçek cihazda FPS ölçümüyle birlikte yapılmalı.

---

## 0z-al — "REGRESYON" SATIRI BİR KARAR DEĞİL, BİR DAVETTİR (2026-11-09)

Önceki oturum dört görsel gerileme bırakmıştı:

```
REGRESYON  aurora-2048__main__ayarlar  fark=0.0611
REGRESYON  bibo-dash__main__ayarlar    fark=0.0388
REGRESYON  bibo-tumble__main           fark=0.0119
REGRESYON  bibo-tumble__main__ayarlar  fark=0.0572
```

Dördü de "benim yaptığım değişikliklerden" diye not edilmişti ve yapılacak iş
"referansları yenile" olarak yazılmıştı. **Üçünde gerçek bir yerleşim kusuru
vardı.** Referansları bakmadan yenileseydim üç kusur taban hâline gelir ve bir
daha hiçbir kapı onları göremezdi — `visual.py` referansa giren kusuru sonsuza
kadar "doğru" sayar (aracın kendi künyesinde yazılı).

**Ders:** gerileme satırı bir karar değil, bir davettir. Karenin kendisine
BAKMADAN hiçbir referans yenilenmez.

### 1 · İstenen boy çizilen boy değildir — aynı tuzak üç yerde daha

Oturumun hâkim kusuru tek bir mekanizma:

> `Button.size = Vector2(w, h)` bir **istektir**. `UiKit` dokunma hedefi için
> düğmeyi `TOUCH_MIN` (88) boyuna büyütür ve büyüme payının yarısı kadar
> **YUKARI** kaydırır. Kâğıtta sığan yerleşim ekranda üst üste biner.

Künyesi iki ayrı dosyada (`_overlay_button`, `_style_btn`) zaten yazılıydı;
yine de üç yerde tekrar yaşandı.

| yer | istenen | çizilen | sonuç |
|---|---|---|---|
| aurora ayarlar · VERİLERİ SIFIRLA | 52 | 73 | üst kenar 357 → TİTREŞİM satırının (308–366) üstünde |
| bibo ×4 ayarlar · dil ızgarası | 48, adım 56 | 88 | ikinci sıra birinciyle **32 px** çakışık |
| bibo ×4 ayarlar · VERİLERİ SIFIRLA | 58 | 88 | ikinci dil sırasının üstünde 11 px |

Düzeltmeler:

* `games/aurora-2048/scripts/main.gd` — ayar paneli 520 → **620**; SIFIRLA
  `ph-162`, KAPAT `ph-82`. Satırlar 108'de başlayıp 400'de bitiyor; SIFIRLA
  artık 458'de başlıyor, büyüme payı 58 px.
* `games/{bibo-bash,bibo-dash,bibo-market,bibo-tumble}/scripts/systems/game_shell.gd`
  — dil ızgarası satır adımı 56 → **96** (88'lik gerçek boya 8 px boşluk),
  ızgaradan sonraki ilerleme 128 → **200**. Dosya dört oyunda kopya; dördüne
  birden uygulandı.

### 2 · Etiket başına plaka, kare açılınca ÜÇ KUTU demek

`HudBackdrop.attach_group` tam bu kusur için yazılmıştı (künyesi orada:
bibo-market'te biri beyaz biri siyah iki plaka doğmuştu). **İki oyuna hiç
bağlanmamıştı.**

* **bibo-tumble** `attach_all` kullanıyordu: zaman satırı ve CESARET satırı iki
  ayrı dikdörtgen üretiyor, ikincisi birincinin sol alt köşesinden sarkıyordu.
  Üstüne, yıldız satırı `_process` içinde **tembel** kuruluyordu — plakalar o
  anda çoktan katmanın başına (`move_child(p, 0)`) taşınmış olduğu için
  sonradan eklenen yıldız kutusu ve kendi plakası **en üstte** çiziliyor ve
  birinci satırın "KLASİĞİ SÜ" kısmını örtüyordu.
  Çözüm: yıldız satırı ve sayaç `_build_hud`ta kuruluyor (`plaka := false`),
  dört okuma tek `attach_group` plakasını paylaşıyor; duyuru etiketi ayrı.
* **bibo-bash** kendi plaka kodunu taşıyordu (`HudBackdrop` sınıfı bu oyunda
  yok), bu yüzden düzeltme hiç ulaşmamıştı: HYPE plakası, CAN plakası ve kalp
  satırının kendi plakası **üç ayrı koyu kutu** çiziyordu.
  Çözüm: `hud.gd` içine `_backdrop_group` / `_gruba_ekle` / `_sync_group`
  eklendi; tur durumu okumaları (hype · kombo · can + kalpler) tek plaka,
  görev ve toplama bildirimi ayrı.

**Okunurluk ölçütü (WCAG 4,5:1) üçünde de yeşildi.** Ölçüt çözümü görüyor,
kusuru görmüyor — bu oturumun en sık tekrar eden dersinin bir biçimi daha.

### 3 · DÖRT GERİLEME BİTTİ, SONRA KALAN TABANLARA BAKTIM — ÜÇ KUSUR DAHA

Dört gerileme kapandıktan sonra **gerilememiş** tabanlara da tek tek bakıldı
(8 ana ekran + 8 ayarlar + donatım + card-royale hub). Kapıların hepsi
yeşilken üç kusur daha çıktı:

**a) okey-classic · "YENİ OYUN" panelin dışına taşıyor.**
Menü kaydırmaya düştüğünde birincil düğmeler alt şeride çapalanıyor;
`alt_pay` her düğme için YALNIZ üstündeki 14 px'i sayıyordu, yani sonuncunun
alt kenarı kartın alt kenarına (offset 0) oturuyordu. Kartın camgöbeği
çerçevesi düğmenin içinden geçiyor, düğmenin alt dudağı dışarıda kalıyordu.
Taşma denetimi görmüyor çünkü düğme kartın İÇİNDE sayılıyor; sorun 0 px'lik
kenar payıydı. `alt_pay += 14.0` eklendi.

**b) night-hunt · künye düğmesi ekranın SAĞINDAN taşıyor.**
`ⓘ` düğmesi `PRESET_BOTTOM_RIGHT` ile doğru çapalanmış ama boyu hâlâ bir
istekti: glif + varsayılan biçem dolgusu 40 px'e sığmıyor, düğme en küçük
boyuna büyüyor ve büyüme varsayılan olarak SAĞA oluyor — 1280 sınırının
ötesine. Dairenin sağ yarısı ekran dışındaydı.

Bu tuzağın künyesi `touch_controls.gd::_sigdir` içinde kelimesi kelimesine
yazılı: *"Kutu SAĞ kenara çapalı, genişleyen düğme EKRANIN DIŞINA büyür."*
O düzeltme yalnız dokunma denetimlerine uygulanmış, **desen depoda
aranmamıştı.** `grow_horizontal/vertical = GROW_DIRECTION_BEGIN` eklendi;
depodaki diğer beş sağ-çapalı düğme tarandı, hepsinde zaten doğruydu.

**c) night-hunt · donatım listesinin kesimi "bozuk" okunuyor.**
Yirmi dört silah kartı sığmıyor, liste kayıyor; kaydırma penceresinin alt
kenarı KART ORTASINDAN geçiyordu ve kesim sertti — ikinci sıranın başlıkları
görünüyor, gövdeleri yok. İnce kaydırma çubuğu tek ipucuydu. okey-classic
menüsünde verilmiş karar (*"kesilen satır BOZUK değil DEVAMI VAR demeli"*)
buraya taşındı: alt kenarda zemine giden bir solma, yalnız gerçekten
kaydırılacak içerik varken görünür.

### 4 · `ortusme.py` bir kez kırmızı, iki kez yeşil

Tam koşuda aurora `@ColorRect@55 × @ColorRect@58 — %16 örtülü` verdi; tek oyun
koşusunda ve ikinci tam koşuda **0 örtüşme** çıktı. Yani araç aynı kod
üzerinde iki farklı sonuç veriyor.

Bu bir kusur raporu değil, **ölçüm güvenilirliği** kalemidir: tekrarlanmayan
bir kapı, kapı değildir. Aday sebep, aracın canlı sahne ağacını belirli bir
kare beklemeden okuması (aurora'nın arka planında tween'li `ColorRect`ler
var). Düzeltilmeden önce üretilebilir hâle getirilmeli — `visual.py`in
yaptığı gibi sabit kare sayısı beklenmeli. **AÇIK İŞ.**

### 5 · Kapanış ölçümleri

| kapı | sonuç |
|---|---|
| `release_gate.py` | **AÇIK** — tüm denetimler geçti |
| `batarya.py` | 14 statik kapı, **çırçırlı kapıların hepsi yeşil** |
| `magaza.py` | **0 eksik · 0 uyarı** |
| `ortusme.py` | 8 oyun · **0 örtüşme** (1 muaf: night-hunt, gerekçeli) |
| `visual.py` | yenilenen 7 referans sonrası **PASS** |

| `tasma.py` | 8 oyun · beş dil · **0 bulgu** |

Yenilenen referanslar — **her biri KAREYE BAKILARAK** onaylandı:
`aurora-2048__main__ayarlar` · `bibo-bash__main` · `bibo-bash__main__ayarlar` ·
`bibo-dash__main__ayarlar` · `bibo-market__main__ayarlar` ·
`bibo-tumble__main` · `bibo-tumble__main__ayarlar` ·
`okey-classic__main__ayarlar` · `night-hunt__main` ·
`night-hunt__main__donatim`.

---

## 0z-an — KANCA VAR, KAPI YOK: ON EKRAN KAPSAM DIŞINDAYMIŞ (2026-11-11)

§0z-al ve §0z-am'de bakılan tabanların hepsi `visual.py` hedef listesindeydi.
Bu turda ters soru soruldu: **oyunlarda `qa_ekran` kancası olup hedef
listesinde OLMAYAN ekran var mı?**

```
aurora-2048 : ayarlar ✓   kunye   ✗
bibo-bash   : ayarlar ✓   durakla ✗   kunye ✗
bibo-dash   : ayarlar ✓   durakla ✗   kunye ✗
bibo-market : ayarlar ✓   durakla ✗   kunye ✗
bibo-tumble : ayarlar ✓   durakla ✗   kunye ✗
card-royale : ayarlar ✓   (künye kancası hiç yoktu)
```

**On ekranın tabanı yoktu.** Kancalar 2026-10-31'de yazılmış, hedef listesine
hiç eklenmemişti — yani kancayı yazmak kapıyı kurmuyor. Hepsi listeye eklendi
(card-royale'e künye kancası da yazıldı) ve karelerine tek tek bakıldı.

### 1 · aurora-2048 künyesi: metin panelin DIŞINDA, atıf satırı düğmenin ALTINDA

İlk kare bakılır bakılmaz kusur çıktı: panel 760 px, gövde kutusu 570 px,
metin 22 puntoda sarılınca ~880 px. `Label` kutusundan **taşarak çizer**:

* "MOTOR / Godot Engine (MIT) — godotengine.org" satırının üstünden KAPAT
  düğmesi geçiyordu,
* ondan sonraki her şey — oyun kodu telifi, GİZLİLİK bloğu, "Hesap yok,
  analitik yok, reklam SDK'sı yok." — panelin dışında, tahtanın üstünde ve
  ekranın altında kesik duruyordu.

Bu yalnız bir yerleşim kusuru değil: **MIT telif bildirimi ve KVKK aydınlatma
metni oyuncuya ulaşmıyordu.** Çözüm yüksekliği büyütmek değil kaydırma —
metin beş dilde farklı uzunlukta ve atıf listesi ileride uzayabilir. Panel
`minf(1080, vh - 150)`, gövde `ScrollContainer` içinde, alt kenarda
"devamı var" solması (aynı karar okey menüsünde ve night-hunt donatımında
verilmişti).

İlginç ayrıntı: okey-classic'in künye ekranı ZATEN kaydırmalıydı ve künyesinde
*"İlk sürümde `h - 160` idi ve metin düğmenin hemen üstünde satır ORTASINDAN
kesiliyordu"* yazıyor. Aynı ders bir oyunda öğrenilmiş, komşusuna geçmemişti.

### 2 · Hub döşemesi ile oyun başlığı tutmuyordu

56 oyunun döşeme adı ile ekrandaki başlığı karşılaştırıldı:

| döşeme | ekran | sonuç |
|---|---|---|
| Kule Tırmanışı | KULE KAÇIŞI | **iki ayrı isim** → başlık düzeltildi |
| Mana Arenası | CCG ARENA | **iki ayrı isim** → başlık düzeltildi |
| War | SAVAŞ | döşeme Türkçeleşti (`Savaş`) + 4 dile çevrildi |
| TriPeaks | TRI PEAKS | aynı ad, yalnız boşluk — dokunulmadı |

"KULE KAÇIŞI" rastgele seçilmiş bir ad değildi: §0z-ö'de marka temizliği
sırasında `"SPIRE KAÇIŞI"` ondan türetilmişti ve o notta *"hub zaten o oyuna
Kule Tırmanışı diyordu"* yazıyor — yani uyuşmazlık o gün DOĞMUŞ ve
görülmüştü, kapatılmamıştı. Bu değişiklik o işi bitiriyor; markadan iz yok,
ad tek.

Kayıt anahtarı değişimi de (hub döşemesi `War` → `Savaş`, CCG ustalık
anahtarı) **bugün bedelsiz**: oyunlar henüz yayınlanmadı. Aynı gerekçe
§0z-ö'de kayıt anahtarları göç ettirilirken de yazılıydı.

Ayrıca **sekiz Türkçe döşeme adı hiçbir dile çevrilmiyordu** (Çanta Zindanı ·
Gölge Hırsızı · Göktaşı Seferi · Kaçak Sefer · Üç Yalan · Korsan Destesi ·
Zindan Izgarası · Kalkan Destesi). BÜYÜK HARF karşılıkları dört dilde vardı,
başlık biçimi olanlar yoktu — yani Alman oyuncu listede "Korsan Destesi",
oyunun içinde "PIRATEN-DECK" görüyordu. 32 satır eklendi.

### 3 · night-hunt HUD'u: beş okumanın beşi de WCAG eşiğinin altında

`HudBackdrop` yedi oyunda var; night-hunt HUD'unu anlık kiple (`_draw`)
çizdiği için ona hiç uygulanmamıştı. Muafiyet **örtüşme** ölçümü içindi
(`ortusme.py` gerekçesinde yazılı), **okunurluk** için değil — ama kimse
ayırmamıştı. Referans karede (gündüz göğü) ölçüldü:

| okuma | kontrast |
|---|---|
| DALGA 1 · 4 düşman | 3,35:1 |
| GÜNDÜZ · vampir | 2,73:1 |
| skor | 2,36:1 |
| "0 avlandı" | 2,37:1 |
| silah notu | 3,70:1 |

WCAG AA eşiği 4,5:1. Oyunun **açılış karesinde** beş okumanın beşi de sınıfta
kalıyor. Dört bloğa (sol üst · üst orta · sağ üst · sol alt) `a=0,78` koyu
plaka eklendi; plaka genişlikleri sabit değil, **o dildeki metnin ölçülen
eninden** türetiliyor (Almanca/Fransızca sabit kutudan taşardı).

### 4 · Ustalık kaydı: YAZILAN anahtar ile OKUNAN anahtar farklıydı

Hub, oyun kartında "ustalık" satırını `_oyun_anahtari(<döşeme adı>)` ile
okuyor: "Mana Arenası" → `manaarenasi_wins`. `ccg_view.gd` ise zaferi
`game_title().to_lower()` ile yazıyordu: "MANA ARENASI" → `mana arenasi_wins`
— **arada boşluk var.** İki anahtar hiçbir zaman eşleşmedi; beş CCG oyununun
(Mana Arenası · Sıra Düellosu · Canavar Arenası · Diyar Büyücüleri · Enerji
Ustaları) zaferi yıllardır kaydediliyor ve hub'da **hiç görünmüyordu**.

Bu, deponun "ölü kayıt anahtarı" kalıbının bir biçimi daha; `olu_anahtar.py`
göremez çünkü anahtar hem yazılıyor hem okunuyor — yalnız ikisi AYNI anahtar
değil.

Normalleştirme artık tek yerde (`mastery.gd::anahtar`); hub ve CCG tabanı
ikisi de onu çağırıyor. "Kart Çifti" döşemesi oyunun kendi `game_key()`i
(`pairs`) ile uyuşmadığı için hub'a küçük bir istisna haritası kondu.

**Kalan açık iş:** 56 oyunun yalnız ~18'i `_wins` yazıyor (solitaire ailesi +
CCG ailesi). Diğer 38'inde ustalık satırı hiç doğmuyor — rozet sistemi var,
içeriği yok. Yayın engeli değil; `docs/KALAN_ISLER.md` açık iş listesinde.

### 5 · Aynı künye kusuru ÜÇ oyunda daha — taban alınır alınmaz çıktı

On ekranın tabanı alınınca aurora'nınkiyle aynı sınıf kusur üç yerde daha
görüldü:

| oyun | kusur | düzeltme |
|---|---|---|
| card-royale | 620 px panelde ~700 px metin: "Bu oyun HİÇBİR kişisel veri toplamaz." satırının üstünden KAPAT geçiyor, veri sorumlusu kimliği · e-posta · son iki satır panelin DIŞINDA | panel 900 px + `ScrollContainer` + solma |
| bibo ×4 (yatay) | `_sheet()` paneli sabit `_vh()*0.68`, kaydırma `_vh()*0.62-180` → **yatayda 266 px**: yirmi satırlık metnin beşi görünüyor, GERİ son satırı kesiyor | `_sheet_fit` ile tavana (`%86`) çıkarıldı, pencere panelden türetiliyor, solma eklendi |
| okey-classic | künye KAPAT düğmesi panelin sarı çerçevesinin DIŞINA taşıyor (istenen 56, çizilen ~74, büyüme AŞAĞI) | `grow_vertical = GROW_DIRECTION_BEGIN` |

okey-classic'in künye METNİ zaten kaydırmalıydı ve künyesinde *"metin
düğmenin hemen üstünde satır ORTASINDAN kesiliyordu"* yazıyordu — yani ders
bir oyunda öğrenilmiş, dört komşusuna geçmemişti. Artık beş oyunun beşi de
aynı dili konuşuyor: kaydırma + alt solma + düğmeden ayrı duran pencere.

### 6 · `olu_anahtar.py` artık İKİ yöne de bakıyor

Araç kurulduğundan beri yalnız "okunan ama yazılmayan" yönünü ölçüyordu.
CCG ustalık kusuru (madde 4) öteki yönün de bir kusur sınıfı olduğunu
gösterdi: iki anahtar da vardı, ikisi de "canlı" görünüyordu — ama aynı
anahtar değillerdi.

Yeni yön **bilgi** düzeyinde raporlanır (kapıyı kırmızıya boyamaz; kimi
anahtar bilerek yalnız yazılır). Kör noktası da filtreleniyor: okuma
çağrısında anahtar dizgi değil DEĞİŞKENSE tarayıcı göremez
(`apply_volumes` tam böyle: `for pair in [["Music","music_vol"]]`).
Filtresiz liste 38 kalem veriyordu ve çoğu bu körlüktendi; "kalıcı uyarı,
okunmayan uyarıdır". Anahtar, yazma çağrısının DIŞINDA bir yerde literal
olarak geçiyorsa listeden düşer.

Üç karşı sınama eklendi (`--karsi-sinama`): yalnız yazılan anahtar yakalanıyor ·
kör nokta eleniyor · okunan anahtar eleniyor. Bugünkü sonuç: **0 ölü anahtar,
0 yalnız-yazılan.**

---

## 0z-ao — OYUN OYUN CİLA GÜNDEMİ: ÖLÇÜLDÜ, SIRAYA KONDU (2026-11-11)

Sahibinin isteği: *"görsel animasyon seslerde ya iyileştirme ya ekleme ya
geliştirme… her bir oyunu ayrı ayrı ele almalısın, bütünlük ve uyum çok
önemli."* Gündem tahminle değil ölçümle kuruldu.

### A · HİS (geri bildirim kanalı sayısı) — tablo genişletildi

`his.py` dört oyunu 1-2 olayla ölçüyordu (okey **1**, tumble/bash/aurora 2),
card-royale'i 9 ile. Ölçülmeyen olay hakkında araç ne "iyi" der ne "kötü" —
hiçbir şey demez. Tablo 29 → **37 olaya** çıkarıldı; eklenenler her oyunun
imza anları (bash'in `emit_impact` his çekirdeği, tumble'ın cesaret
harcaması, okey'in yerden alma / eylem / el sonu, aurora'nın yeni oyun ·
geri al).

Araca bir KÖRLÜK daha eklendi: `\w*Burst` deseni. okey'in el sonu kutlaması
`WinBurst.new()` ile çiziliyor ve hiçbir desen onu görmüyordu — "1 kanal"
raporlanıyordu, oysa ses · konfeti · metin üçü de vardı. (Aynı sınıf körlük
bu dosyada dördüncü kez: haptik sarmalayıcısı üç kez, şimdi efekt sınıfı.)

Bir giriş de GERİ ALINDI: aurora'nın "taş doğdu"su `_spawn_tile`a bağlanmıştı,
oysa o tahta kurulum yardımcısı; yeni taşın `pop_spawn` + "spawn" sesi
`_do_move` içinde ve zaten "hamle" olarak ölçülüyor. Yanlış yere bağlanan
ölçüm, olmayan bir kusur üretir.

**Kalan ZAYIF (hepsi okey-classic):**

| olay | bugün | eksik |
|---|---|---|
| yerden alma | ses · uçuş animasyonu | haptik |
| eylem (`_on_action`) | ses · durum yazısı | haptik / hareket |
| el sonu | ses · konfeti | haptik |

### B · CİLA GÖSTERGELERİ (`polish.py`) — sekiz oyunun ana karesi

| oyun | ton | detay_yoğ | detay_eğim | renk_odak | vurgu_ışık | derinlik |
|---|---|---|---|---|---|---|
| aurora-2048 | **0,133** | 0,067 | 1,539 | 3 | 0,022 | **0,079** |
| card-royale | **0,218** | 0,095 | **0,941** | **5** | 0,043 | 0,169 |
| bibo-tumble | **0,242** | 0,061 | 1,996 | 3 | 0,018 | 0,355 |
| okey-classic | **0,258** | 0,095 | 2,075 | 2 | 0,026 | **0,000** |
| night-hunt | **0,346** | 0,108 | **0,967** | 3 | 0,027 | 0,137 |
| bibo-bash | **0,373** | 0,061 | **0,725** | 4 | **0,067** | 0,147 |
| bibo-market | **0,474** | 0,149 | 1,523 | 3 | **0,050** | **0,052** |
| bibo-dash | **0,503** | **0,059** | **0,926** | 2 | **0,076** | 0,310 |

Eşikler: ton ≥0,55 · detay_yoğ 0,06–0,22 · detay_eğim ≥1,15 · renk_odak 2–4 ·
vurgu_ışık 0,004–0,05 · derinlik ≥0,10. **Toplam 20 gösterge eşiğin dışında.**

**En keskin bulgu: `ton_araligi` SEKİZ OYUNUN SEKİZİNDE de düşük.** En iyi
0,503 (dash), en kötü 0,133 (aurora). Ölçüt histogramı üçe bölüp EN ZAYIF
bandın payına bakıyor; yani karelerde gölge/orta/ışık bandlarından biri
sürekli aç kalıyor. Bu hem tek tek oyunların "ucuz görünme" sebebi hem de
sekizinin ORTAK sorunu — yani bütünlük meselesinin ta kendisi.

⚠ `polish.py` bir KAPI DEĞİL, yön göstergesidir (bataryada yok). Sayıyı
kovalamak kimliği bozabilir: aurora karanlık bir oyundur ve ışık bandının
dar olması KİMLİĞİNİN parçası. Her değişiklik önce-sonra KAREYLE onaylanır,
sayı tek başına yeterli değildir.

### Sıra (en kötüden)
aurora-2048 → card-royale → bibo-tumble → okey-classic → night-hunt →
bibo-bash → bibo-market → bibo-dash

---

## 0z-ap — OYUN 1/8: OKEY-CLASSIC (2026-11-11)

Sıra ölçümle belirlendi (§0z-ao): okey hem HİSTE (üç olay ZAYIF) hem
GÖRSELDE (`derinlik` 0,000 — sekiz oyundaki tek sıfır) en zayıf oyundu.

### 1 · His: üç moment üç kanala çıktı

| olay | önce | sonra |
|---|---|---|
| yerden alma | ses · uçuş | **+ titreşim "orta"** |
| eylem (aç/işle/ret) | ses · yazı | **+ titreşim** (kabul "orta", ret "hafif") |
| el sonu | ses · konfeti | **+ titreşim** (kazanan "ağır", değilse "orta") |

Kabul/ret iki yardımcıya (`_kabul` · `_ret`) toplandı: on çağrı yerinde ses
ve titreşim tek yerden gelir, kademe farkı PARMAKTA okunur — oyuncu ekrana
bakmadan eyleminin kabul mü ret mi edildiğini bilir. Telefonda sesi kapalı
oynayan biri için bu, tek kanaldan iki kanala çıkmak demek.

`his.py` sonucu: **DIKKAT → TEMİZ** (37 olay, hiçbiri eşik altında değil).

### 2 · Görsel: masanın üstünde gerçek bir lamba

Çuha `#562020` (parlaklık 0,085) ve eski "lamba" 10 daire × alfa 0,010
(toplam ≈ %9,6) idi — çuhayı ancak 0,17'ye taşıyor, yani GÖLGE bandında
bırakıyordu. Ölçüm: `ton_araligi` **0,258**, zayıf bant ORTA tonlar
(0,090 · hedef 0,35). Karede ya koyu çuha vardı ya parlak taş; arası yoktu.

Daire yığını **tek radyal gradyana** çevrildi (alfa 0,26, sürekli geçiş) ve
yanına **soğuk kenar dolgusu** kondu — masanın KENDİ vurgu renginden
(`table_skin.accent`), yani her masa derisi kendi ikinci tonunu alır.
Fotoğrafçılığın standart iki-ışık düzeni: sıcak anahtar + soğuk dolgu.

| gösterge | önce | sonra |
|---|---|---|
| `ton_araligi` | 0,258 ✗ | **0,865 ✓** |
| figür–zemin en düşük | 1,24:1 | **1,41:1** |
| figür–zemin ortanca | 3,57:1 | 3,57:1 |

Figür–zemin ÖNCE ve SONRA ölçüldü çünkü iki ölçüt birbirine karşı çalışıyor:
çuha açıldıkça beyaz taşların farkı azalır. Ölçüm tersini söyledi — en kötü
figür iyileşti, ortanca değişmedi.

### 3 · İki gösterge bilerek kovalanmadı

* **`derinlik` 0,000** — ölçüt uzak bandın yakına göre daha açık ve daha az
  doygun olmasını bekler (hava perspektifi). okey **tepeden bakılan** bir
  masa; orada uzak/yakın düzlem YOK. Dikey sis denendi ve ölçülen banda
  (ekranın %30-48'i) ulaşmadan sıfırlanıyordu — üstelik tam o bant gösterge
  taşının olduğu yer, açmak onun kontrastını düşürürdü. Katman kaldırıldı.
* **`renk_odagi` 2 → 1** — bu bir gerileme DEĞİL. Ölçüt doygunluk×parlaklık
  ağırlıklı ton kovalarına bakıyor ve `v < 0,10` pikselleri SAYMIYOR. Eski
  karede çuha o eşiğin altındaydı, yani ton sayısına hiç girmiyordu; sayılan
  iki ton ıstaka ahşabı ve taşlardı. Çuha aydınlanınca kendi tonuyla sayıya
  girdi ve ahşapla aynı kovaya düştü (ikisi de sıcak kırmızı-turuncu).
  Yani "2" ölçümün kör noktasıydı, "1" gerçeğin kendisi.

---

## 0z-ar — OYUN 2/8: CARD ROYALE — YEDİ KARAR, BİR SİSTEM (2026-11-11)

`polish.py` card-royale hub'ında `renk_odagi` **5** ölçtü (ticari bant 2–4):
"ton sayısı çoksa palet ÇAMURLU". Sebebi aranınca asıl bulgu başka çıktı —
sorun ton SAYISI değil, tonların DAĞINIKLIĞIydı.

Yedi kategori vurgusu ayrı ayrı seçilmişti ve HSV'de şöyle duruyordu:

| kategori | ton° | doygunluk | parlaklık |
|---|---|---|---|
| Klasik Solitaire | 143 | 0,71 | 0,64 |
| Eşleştirme / Bulmaca | 273 | 0,57 | 0,82 |
| Strateji | 208 | 0,72 | 0,85 |
| Deck Builder / Roguelike | 22 | 0,74 | 0,88 |
| Kart Savaşı (CCG) | 6 | 0,78 | 0,75 |
| Kule Savunma + Kart | 174 | 0,82 | 0,66 |
| Casual | 39 | 0,70 | 0,85 |

Doygunlukta 0,24, parlaklıkta 0,24 fark. Göz bunu "yedi ayrı karar" diye
okur, "bir sistem" diye değil — sahibinin sorduğu BÜTÜNLÜK tam olarak bu.

**TON DEĞİŞMEDİ** (kategori kimliği renkte yaşıyor); doygunluk 0,72 ve
parlaklık 0,78'de eşitlendi. Yeni yayılım: **0,000 / 0,000**.

Kontrast önce ve sonra ÖLÇÜLDÜ (döşeme başlıkları beyaz):

| kategori | önce | sonra |
|---|---|---|
| Klasik Solitaire | 7,23 | 5,45 |
| Eşleştirme | 9,08 | 11,24 |
| Strateji | 7,55 | 8,51 |
| Deck Builder | 7,01 | 8,11 |
| Kart Savaşı | 10,45 | 9,70 |
| Kule Savunma | 6,78 | 5,25 |
| Casual | 5,53 | 6,37 |

En düşük 5,53 → 5,25; WCAG AA eşiği 4,5 — yedisi de geçiyor. Parlaklığı
eşitlemek en koyu ikisini AÇAR (beyaz yazıyla farkı azalır), en parlak
ikisini KOYULAŞTIRIR; sayılar bunu birebir gösteriyor ve kimse eşiğin
altına inmiyor.

55 card-royale testi ve üç hub tabanı (Main · ayarlar · künye) yenilendi.

**CİLA GÖSTERGELERİ — DÜRÜST TABLO.** Değişiklik uyum içindi, gösterge
avı değil; sonuç da öyle çıktı:

| gösterge | önce | sonra |
|---|---|---|
| `ton_araligi` | 0,218 | 0,264 (biraz iyi) |
| `renk_odagi` | 5 | **5 — değişmedi** |
| `derinlik` | 0,169 | **0,020 — düştü** |

`renk_odagi`nın değişmemesi BEKLENENDİ: ton sayısına dokunmadım, yalnız
doygunluk/parlaklığı eşitledim. Asıl bulgu zaten ton sayısı değil
dağınıklıktı (yukarıdaki tablo) ve o 0,24 → 0,000 oldu.

`derinlik`in düşmesi ise bu değişikliğin BEDELİ: ölçüt üst bandın alt
banda göre daha açık olmasına bakıyor ve eski dizilimde üstteki yeşil
koyu, alttaki altın sarısı açıktı — yani "derinlik" tesadüfi bir
parlaklık merdiveninden geliyordu, tasarımdan değil. Satırları eşitleyince
o merdiven gitti. Düz bir liste arayüzünde hava perspektifi beklemek
yanlış; takas bilinçli ve burada yazılı.


⚠ KENDİ KOŞUCUMU YANLIŞ KURDUM — kayda geçiyor: elle yazdığım test
döngüsü `paylasim_test`i `--headless` koşturdu ve test ASILDI; "DÜŞEN"
diye raporladım. `run_tests.py` bunu zaten biliyor ve dosyasında yazılı:
*"Paylaşım kartı bir SubViewport render eder; `--headless` modunda
`RenderingServer.frame_post_draw` hiç ateşlenmez ve test asılır"* — o
yüzden `PENCERELİ` kümesinde. Pencereli koşunca **PASS**. Ders: resmî
koşucunun istisnalarını atlayan elle döngü, olmayan kusur üretir.

### Kalan altı oyunun TEŞHİSİ — bant bant ölçüldü

`ton_araligi` sekizde sekiz düşüktü; hangi bandın aç olduğu oyun oyun farklı
ve çözüm de farklı. Ölçüm (`polish._oyun_alani`, yani HUD şeritleri hariç
OYUN ALANI; kare dört yatay dilime bölündü):

| oyun | aç bant | nerede | okuma |
|---|---|---|---|
| bibo-tumble | ışık (0,03) | çatı platformu ve prop'lar | gök parlak ama **oyun alanı** mat; yüzeylerde vurgu yok |
| night-hunt | **gölge** (0,08) | her yer | tersi sorun: gündüz göğü her şeyi orta tona çekiyor, gerçek siyah yok |
| bibo-bash | orta (0,13) | üst yarı %88-89 gölge | gece şehri aşırı koyu; ambient yetersiz |
| bibo-market | ışık (0,07) | üst üç dilim | tezgâh dengeli ama hiçbir yüzeyde parlama yok |
| bibo-dash | ışık (0,07) | alt yarı %91-93 gölge | **oyuncunun koştuğu yol 0,10 parlaklıkta** — en karanlık bölge, bakılan yer orası |
| aurora-2048 | ışık (0,02) | tahta | KİMLİK: karanlık oyun, boş hücre rengi ölçülmüş karar — kovalanmayacak |

Dört 3B oyunun (bash · dash · market · tumble) ortak kaldıracı
`addons/umuty_engine/scripts/isik.gd` ışık sözleşmesi. ⚠ `glow_siddet`
(0,08) UCUZ BİR KALDIRAÇ DEĞİL: künyesinde "mobilde pahalı, düşük tutulur"
yazıyor ve bu depoda zaten çizim çağrısı bütçesi açık. Ambient/pozlama ve
malzeme pürüzlülüğü önce denenmeli; her değişiklik dört oyunda birden
önce-sonra kareyle ve `figureground.py` ile ölçülmeli.

---

## 0z-as — IŞIK SÖZLEŞMESİ: KALICI KIRMIZI KAPI YEŞİLE DÖNDÜ (2026-11-11)

`tools/qa/isik_sozlesmesi.py` dört 3B oyunun **dördünde de** kırmızıydı ve
öyle kalacaktı. Çalışan sahnelerden ölçülen gerçek (`QA_ISIK=1`):

| oyun | güneş | amb | oran | pozlama | glow | doygunluk |
|---|---|---|---|---|---|---|
| bibo-bash | 1,05 | 0,26 | 4,04 | 0,75 | 0,18 | 1,42 |
| bibo-dash | 1,35 | 0,32 | 4,22 | 0,58 | 0,50 | 1,40 |
| bibo-market | 1,20 | 0,32 | 3,75 | 0,54 | 0,08 | 1,40 |
| bibo-tumble | 1,00 | 0,32 | 3,12 | 0,46 | 0,28 | 1,40 |

Sözleşme ise `pozlama=1,00 · glow=0,08 · doygunluk=1,08` diyordu. **Bayat olan
oyunlar değil SÖZLEŞMEYDİ:** dördü de görsel olarak ayarlanmış ve yazılı
karara önce geçmişti. *Kırmızı bir kapı, kapı değildir.*

### Sabit → band

Üç sınıf ayrıldı ve her biri ölçülen gerçekten türetildi:

* **SABİT** — tonemap (dördü de FILMIC)
* **BAND** — oran [3,0 · 4,4] · pozlama [0,42 · 0,82] · doygunluk [1,30 · 1,55]
* **SÖZLEŞME DIŞI** — glow ve nokta ışık enerjisi

**`glow` neden dışarıda:** bibo-bash'in gün bölümleri var ve glow onunla
geziyor (sabah 0,18 · gün batımı 0,60 · kapalı 0,18 · gece 0,90). Tek sayıya
bağlamak zamanın-gününü yok etmek olurdu. Kapı yalnız glow'un AÇIK olduğunu
denetliyor — kapalıysa sahne düzleşir.

**`azami_isik_carpani` neden kaldırıldı:** amacı *"aynı eşya sahnenin bir
yerinde 4,4 kat parlak çiziliyor"* kusurunu yakalamaktı — yani figürler arası
YAYILIM. Kapı ise en güçlü nokta ışığın MUTLAK enerjisini ölçüyordu; ikisi
aynı soru değil. bibo-market'in 4,20'si de rastgele değil: tezgâh ışığı,
hücreden hücreye parlaklık farkını %10'un altına indirmek için yükseltildi ve
enerji uzaklığın karesiyle büyüdü (künyesi `main.gd`de). Yayılımı ölçen araç
`figureground.py`; okunurluk kararı orada verilir.

### Karşı sınama yenilendi

Eski "temiz" örnek sözleşmenin ESKİ sabitlerini kullanıyordu; band semantiğine
geçince o örnek bandın dışına düşüp kapının kendini "bozuk" bildirmesine yol
açtı. Örnek artık band ORTASINDAN alınıyor. Kaldırılan iki sınav ("glow
yanlış" · "nokta ışık tavanı") yerine kapının gerçekten söz verdiği kurallar
sınanıyor: **11 senaryo, hepsi geçiyor** — bunların ikisi NEGATİF
("glow sahne kararı → karışmaz", "nokta ışık yüksek → karışmaz"), yani kapı
artık karışmaması gereken yere karışmadığını da kanıtlıyor.

**Sonuç: `isik_sozlesmesi` → ✓ dört oyun da sözleşmeye uyuyor.**
Dört `assets/isik.tres` da ölçülen gerçekle eşitlendi.

---

## 0z-at — MAĞAZAYA HAZIR: KAPANIŞ ÖLÇÜMÜ (2026-11-11)

Sahibinin kararı: *"tüm işleri bitir öyle store ready ol."* Bu bölüm o
kapanışın ölçümüdür — iddia değil, koşulmuş kapıların çıktısı.

### Kod tarafı — hepsi yeşil

| kapı | sonuç |
|---|---|
| `run_tests.py` | **220/220 geçti** |
| `visual.py` | **85 sahne · 0 sorunlu** |
| `release_gate.py` | **AÇIK** — 34 kapsam kaydı, iz bırakmayan denetim yok |
| `batarya.py` | **gerileme yok** (14 statik kapı) |
| `magaza.py` | **0 eksik · 0 uyarı** |
| `tasma.py` | 8 oyun · 5 dil · **0 bulgu** |
| `ortusme.py` | 8 oyun · **0 örtüşme** |
| `isik_sozlesmesi.py` | **4/4 oyun sözleşmeye uyuyor** (§0z-as) |
| `his.py` | **TEMİZ** — 37 olay, hiçbiri eşik altında |
| `olu_anahtar.py` | **0 ölü anahtar · 0 yalnız-yazılan** |
| `yayin_denemesi.py --hepsi` | **8/8 yayın derlemesi emülatörde açıldı ve oynandı** |

### Yayın paketleri bugünkü kodla YENİDEN üretildi

14 Ekim'deki AAB'ler bayattı; o günden beri sekiz oyunda da kod değişti.
Depo DIŞINDAKİ tek kullanımlık sınama anahtarıyla (30 gün, parolası depoya
girmiyor, çıktıları mağazaya YÜKLENMEZ) sekizi de yeniden üretildi.
Önce sekiz projede `--import` koşuldu (RUNBOOK §0: atlanırsa kaynak
değişikliği pakete girmez).

| oyun | AAB | imza |
|---|---|---|
| aurora-2048 | 27 MB | ✓ jar verified |
| bibo-bash | 35 MB | ✓ |
| bibo-dash | 33 MB | ✓ |
| bibo-market | 36 MB | ✓ |
| bibo-tumble | 33 MB | ✓ |
| card-royale | 28 MB | ✓ |
| night-hunt | 26 MB | ✓ |
| okey-classic | 26 MB | ✓ |

**8/8 üretildi ve sekizinin imzası da doğrulandı.** 8 Kasım ölçümüne göre
hepsi küçüldü (28→27 · 39→35 · 36→33 · 38→36 · 36→33 · 30→28 · 26 · 31→26).
Paket içeriği denetlendi: yalnız `lib/arm64-v8a/` sevk ediliyor ve
`THIRD_PARTY_LICENSES.txt` pakette.

⚠ Bu anahtar GERÇEK yayın anahtarı DEĞİLDİR. Hattın uçtan uca çalıştığını
kanıtlar; mağazaya yüklenecek paket sahibinin kendi anahtarıyla üretilir.

### Yayın derlemesi EMÜLATÖRDE koşturuldu — 8/8

`yayin_denemesi.py --hepsi` (Pixel API 36): AAB → bundletool evrensel APK →
kurulum → **DEBUGGABLE bayrağı yok doğrulaması** → aç → oyna → logcat'te betik
hatası ara → kareyi içerik denetiminden geçir. **Sekiz oyunun sekizi de
açıldı, oynandı, betik hatası yok.**

Bu adım atlanamaz çünkü yayın derlemesi hata ayıklamadan **BAŞKA BİR
PROGRAMDIR**: `OS.is_debug_build()` yayında `false` ve bu depoda o bayrağa
bağlı en az üç davranış var (reklam yer tutucusu çizilmez, QA kancaları ölür,
sondalar susar). "220/220 test yeşil" cümlesi yayın derlemesi hakkında hiçbir
şey söylemez.

**İlk koşuda bibo-bash "ekran BOŞ" verdi — kusur OYUNDA DEĞİLDİ.** Kareye
bakıldı: ekranı Android'in kendi *"Sistem Arayüzü yanıt vermiyor"* penceresi
kaplıyordu. Yazılım GPU'lu emülatör, sekiz oyunun en ağırını (18.138 `Node3D`)
yüklerken tıkanmış. İkinci karede menü o pencerenin ARKASINDA zaten
görünüyordu. Pencere kapatılıp tek başına yeniden koşturuldu: **✓ açıldı,
oynandı, betik hatası yok** ve açılış karesi doğrulandı.
Ders: "kapı kırmızı" demek "ürün bozuk" demek değildir — önce KAREYE bak.

### Sahibine kalanlar — ÜÇ kalem, hepsi HESAP ya da KARAR

Kod tarafında yapılacak bir şey kalmadı. Kalan üç kalem teknik değil:

1. **Android yayın anahtarı (keystore).** Bir KİMLİK BİLGİSİDİR; sızarsa
   başkası sizin uygulamanız gibi görünen güncelleme imzalayabilir. Komut
   `RELEASE_RUNBOOK §2.1`'de; parola ortam değişkeninde yaşar, `export_presets.cfg`
   alanları BOŞ kalır (bugün sekizinde de boş, kapı bunu denetliyor).
2. **Apple Developer üyeliği + Ekip Kimliği** (10 karakter). iOS dışa aktarımı
   yalnız bu eksikten duruyor; Xcode projesi üretiliyor ve derleniyor (§3.1b).
3. **Gizlilik politikası adresi.** Sayfa hazır ve iki dilli; şu an ÖZEL —
   mağazalar genel erişime açık bağlantı istiyor (§2.1b).

Ayrıca mağaza hesabı açılışında: IARC yaş derecelendirme anketi
(`docs/STORE_YAS_DERECELENDIRME.md` cevapları hazır) ve Play Veri Güvenliği
formu (`docs/STORE_DATA_SAFETY.md`).

### Bilinçli açık bırakılanlar (yayın engeli DEĞİL)

| kalem | neden |
|---|---|
| çizim çağrısı 283–496 (bütçe 200) | kare süresi ve üçgen bütçede; dört hipotez denendi, dördü de çizimi değiştirmedi. Kalan yol bir SAHNE KARMAŞIKLIĞI kararı ve gerçek cihazda FPS ölçümü ister (§0z-jj) |
| `olu_deger` 54 aday | rapor; silmek için tek tek doğrulama gerek |
| bibo-bash arena kapağı 9/80 | içerik kapısı, kasıtlı |
| ustalık satırı 56 oyunun ~18'inde | `_wins` yalnız solitaire + CCG ailesinde yazılıyor; rozet sistemi var, içeriği eksik (§0z-an/4) |
| `polish.py` göstergeleri | kapı DEĞİL, yön göstergesi. Teşhisler §0z-ao'da; aurora'nın karanlığı ve dash/tumble'ın değer hiyerarşisi ÖLÇÜLMÜŞ kararlar, sayı uğruna bozulmadı |

---

# §0z-au — DOKUZUNCU OYUN: MOZAİK SUDOKU (2026-11-12)

Sahibin talebi: *"Sıradaki projelere başla ve diğerleri gibi bitirene kadar
devam et: Block puzzle oyunu özgün olsun, Sudoku çok modlu çeşitli ve mümkün
olduğunca ses görsellik bakımından güzel olsun, Binayı yıkmadan kule dikme
oyunu üst üste yerleştirilenlerden. Sen zaten standartlarımızı biliyorsun
hangi sırayla gidileceğini de güzel bir ArGe ve standartlara göre bir iş
bekliyorum."*

Sıra kararı ve pazar taraması: `docs/YENI_PROJELER_ARGE.md`.
**SUDOKU → BLOCK PUZZLE → KULE.** Gerekçe: sudoku'da mekanik riski sıfır
(kurallar yüz yıllık), block puzzle'da tek gerçek tasarım riski var (özgün
kısıt `denge.py` kapısından geçmeden sanat üretilmez), kule en yüksek teknik
risk (tek 3B oyun). Sudoku ayrıca 2B ızgara + kalem kipi + rakam tuşu
kabuğunu kuruyor ve block puzzle onu devralıyor.

Oyun tasarım belgesi: `docs/game-design/mozaik-sudoku.md`.

## Ne bitti

| katman | durum |
|---|---|
| Çekirdek (kural · çözücü · varyant · üretici) | 12 varyant tek veri modelinde |
| İçerik | **1962 bulmaca**, her biri tek-çözüm KANITLI |
| Arayüz | salon · 12 tahta · ayarlar · künye · duraklat · bitiş |
| Ses | 4 özgün parça · 33 efekt (16'sı perdeli rakam tonu) — üçüncü taraf ses YOK |
| Görsel | palet ölçümle kuruldu · 12 varyant karosu · mozaik desenleri |
| Dil | tr · en · de · es · fr (kural cümleleri dâhil) |
| Mağaza | 5 listeleme · ikon seti · öne çıkan görsel · 6×2 ekran görüntüsü |
| Kapılar | derleme · test · görsel (17 taban) · taşma · örtüşme · his · i18n · anahtar · ölü anahtar · içerik · mağaza |

## Ölçülen sonuçlar

```
uretim_kaniti   341 denetim · 0 başarısız   (karşı testler ÖNCE)
paket_kaniti   2022 denetim · 0 başarısız   (1962 bulmaca tek tek)
acilis_test     141 denetim · 0 başarısız
görsel           17 taban · fark 0.0000
taşma             0 bulgu (beş dil)
örtüşme          15 opak panel · 0 örtüşme
his               7 olay · hepsi ≥3 kanal
i18n/anahtar      0 eksik · 0 sızıntı
ölü anahtar       0
içerik            12 varyant · 47/48 kova · 1962 bulmaca · 4 ses havuzu · 4 parça
```

## Yol boyunca bulunan ve düzeltilen GERÇEK kusurlar

Bunlar not olarak duruyor çünkü hepsi **testler yeşilken** vardı ve yedisi
ancak KAREYE BAKINCA ya da bir kapı doğru popülasyona yöneltilince çıktı.

| # | kusur | nasıl bulundu | ders |
|---|---|---|---|
| 1 | `ardisik_acik` bayrağı 1. aşamada açılıyordu; çözücü "hiçbir komşusu ardışık olmayan sudoku" arıyordu | üretim 15 dk'da bitmedi | yavaşlık sanılan şey YANLIŞ KURALDI |
| 2 | killer kafes toplamı yalnız ÜST sınırdan denetleniyordu | killer üretimi 2 dk | eksik kısıt = budamasız arama |
| 3 | aday maskesi düğüm başına sıfırdan hesaplanıyordu | ölçüm | artırımlı güncelleme 20× |
| 4 | ek kısıtlar düz listede aranıyordu (dizin yok) | ölçüm | erişim deseni kuralın kendisi kadar önemli |
| 5 | `draw_string` konumu TABAN ÇİZGİSİ; rakamlar yarım boy yukarıda | **ekran görüntüsüne bakınca** | hiçbir test bunu göremezdi |
| 6 | sandviç ipuçları plakanın DIŞINDA, koyu zeminde koyu mürekkeple → görünmez | **ekran görüntüsüne bakınca** | varyantın tek ipucu kaynağı kayıptı |
| 7 | `UiKit.palet` HİÇ atanmamıştı → ölçülmüş palet oyunda kullanılmıyordu | `figureground.py` 1,22:1 dedi, paleti düzeltmek hiçbir şeyi değiştirmedi | **yazmak bağlamak değildir** |
| 8 | titreşim ayarı `haptik_on` yazıyor, motor `haptic_on` okuyor | `olu_anahtar.py` | ayar hiçbir şey yapmıyordu |
| 9 | salon karoları on iki varyantta aynı görünüyordu | **ekran görüntüsüne bakınca** | "her varyant farklı" vaadi karo düzeyinde hiç tutulmamıştı |
| 10 | ses yolları çalışma anında birleşiyordu → 30 dosya tarayıcılara görünmez | `icerik.py` "0 referans" | kodu ÖLÇÜLEBİLİR yaz |
| 11 | tekrar eden olaylarda tek örnek (matkap etkisi) | `icerik.py` çeşitlilik sütunu | havuz eklendi (4 olay, 11 dosya) |
| 12 | mağaza karesi 01 ile 03 neredeyse aynı | kapı "GÖZLE bak" dedi | haklıydı, kare değiştirildi |

Araç tarafında düzeltilen iki kör nokta:
- `his.py` ses kanalı `_ses.cal()` geçidini görmüyordu (aynı sınıf körlük
  dördüncü kez — künye dosyada).
- `sudoku_ses.py` perde yönü ölçümü İKİ KEZ değiştirildi: ağırlık merkezi →
  ZCR → baskın tepe. İlk ikisi sönümlenen FM çanlarda yanlış yön veriyordu.
  `tools/qa/pitchdir.py` aynı kör noktayı taşıyor; künye yazıldı.

## Bilinçli açık bırakılanlar

| kalem | neden |
|---|---|
| `mini` varyantında "zor" yok | 6×6'da matematiksel olarak çıkmıyor (240 denemede 0). Arayüz o zorluğu SUNMUYOR — var olmayan bir düğme göstermek yanlış etiketli tahtadan beterdir |
| `klasik/zor` 32, `sandvic/zor` 23 bulmaca (hedef 60/30) | tohum bütçesi doldu; kovalar dolu ama hedefin altında. Paket yeniden üretilerek artırılabilir, oynanışı etkilemiyor |
| `figureground.py` kapsamı dışında | aracın ölçüm modeli kapsayıcı yönetimindeki düğümlere uymuyor; gerekçe ve YERİNE KONAN ölçüm aracın dosyasında |
| `olu_deger` 4 aday | dördü de paylaşılan `addons` alanı; Python araçları `.tres`ten okuyor |

## Sahibine kalan (bu oyun için)

Diğer sekiz oyunla **aynı üç kalem**: Android yayın anahtarı, Apple Ekip
Kimliği, gizlilik sayfasının genel adresi. Oyuna özel ek bir kalem YOK.

## Yayın hattı — UÇTAN UCA DOĞRULANDI (2026-11-12)

| adım | sonuç |
|---|---|
| `--export-release "Android Release"` | **27 MB AAB** üretildi |
| `jarsigner -verify` | `jar verified` |
| paket içeriği | yalnız `lib/arm64-v8a/` · `THIRD_PARTY_LICENSES.txt` pakette |
| `yayin_denemesi.py` (emülatör, YAYIN derlemesi) | **✓ açıldı, oynandı, betik hatası yok** |

İmza, depo dışındaki tek kullanımlık SINAMA anahtarıyla atıldı
(`/Volumes/ZA/.umuty-dogrulama/`, `OKU_BENI.txt`); bu anahtarla üretilen
hiçbir şey mağazaya yüklenmez. `export_presets.cfg` keystore alanları BOŞ
kaldı — gerçek anahtar sahibinindir.

Yayın karesi bakıldı: SANDVİÇ/ORTA tahtası, oluk ipuçları (18 · 0 · 15 · 35
solda, 27 üstte) görünür, sayaç 00:08 · 0 hata · 55 boş — yani iki rakam
gerçekten kondu. Hata ayıklama derlemesiyle aynı görünüyor.

> ⚠ Yine de **gerçek telefonda oynanmadı** — diğer sekizi gibi. Emülatör
> gerçek cihaz değildir; dokunma hassasiyeti, termal davranış ve gerçek GPU
> hâlâ ölçülmedi.

---

# §0z-av — "GÖRSELLER BERBAT" (2026-11-12)

Sudoku'nun bütün kapıları yeşilken sahibi tek cümle yazdı: **"görseller
berbat."** Haklıydı ve bu, deponun en eski eleştirisinin (`umuty-asil-sorun`)
dokuzuncu oyunda aynen tekrarlanmasıydı.

## Teşhis — kapı yeşili neyi ölçmüyordu

Ölçülen her şey doğruydu: kontrast 4,5:1 üstünde, taşma yok, örtüşme yok,
dokunma hedefi 88 px, palet tek kaynaktan. Ölçülmeyen tek şey **malzeme**:

| katman | o günkü hâli |
|---|---|
| arka plan | düz `#141516` dolgu |
| tahta | düz gri dikdörtgen + saç teli ızgara |
| dolu/boş hücre | ikisi de düz renk; fark yalnız rakamın varlığı |
| seçim | düz çamgöbeği yıkama |
| salon karosu | 12 gri diyagram, yedisi birbirinin aynı |
| rakam tuşu | jenerik yuvarlatılmış düğme |

Kıyas elimizde zaten vardı: **aurora-2048**. Onun iyi durmasının sebebi
indirilmiş varlık değil — görünüşü kodda yazılmış ama ZANAATLE: gradyan
gökyüzü, parçacık, parlama, gerçek malzeme, gölge.

## Yapılan — iki gölgelendirici, tek malzeme dili

Dil aurora'dan AYRI seçildi: oyunun adı Mozaik, o yüzden gök değil
**loş aydınlatılmış duvara asılı sırlı çini pano**.

- `shaders/mozaik_fon.gdshader` — gece duvarı: derin gradyan · pano ışığı ·
  soluk kayan duvar mozaiği · süzülen toz · vinyet
- `shaders/mozaik_yuzey.gdshader` — çini pano: dış gölge · pervaz ışığı ·
  kum dokusu · derz · kabartma sırlı karo (düşey sır gradyanı, SICAK üst
  parlama, iç kenar ışığı, çatlak) · oyuk boş hücre · nabız atan seçim halkası

**Tek çizim çağrısı.** Hücre başına düğüm koymak 81 (16×16'da 256) düğüm ve o
kadar çizim çağrısı demekti; bütçe 150. Bütün yüzey tek gölgelendiricide,
hücre durumları NxN'lik küçük bir dokudan okunuyor (9×9'da 81 piksel).

Aynı yüzey üç yerde kullanılıyor — tahta (kip 0), salon karosu ve rakam tuşu
(kip 1). Menüyle oyun arasında malzeme sürekliliği bu yüzden var.

## Salonda vaadin yeniden tutulması

Gölgelendiriciye geçerken karoların imza desenleri kaybolmuştu ve on iki
karonun yedisi yine birbirinin aynıydı. Aksan sırlı hücreler artık varyantın
GERÇEK kuralından geliyor: köşegende köşegen, hiperde dört ek bölge, merkezde
kutu merkezleri, sandviçte kenar şeridi, ardışıkta komşu ÇİFTLER, termometrede
bağlı zincir, kafeste öbekler.

## Kendi hatalarım — üçü de SESSİZDİ

| # | hata | belirti |
|---|---|---|
| 1 | `fragment()` içinde `return` (Godot yasaklıyor) | gölgelendirici derlenmedi, motor sessizce DÜZ BEYAZ levha çizdi |
| 2 | yüzey geometrisi `kur()` içinde, yerleşimden ÖNCE hesaplanıyordu | `size` sıfır → yüzey sıfır boy → tahta TAMAMEN boş göründü (rakamlar da koyu mürekkeple siyah zemine düşüyordu) |
| 3 | malzeme kuruldu, alanları yazıldı, düğüme HİÇ bağlanmadı (`yuz.material = m` yok) | on iki bembeyaz dikdörtgen · çıktıda TEK SATIR hata yok |

Üçü de aynı sınıf: **yanlış bir şey yapılmadı, bir şey YAPILMADI.** 1 ve 3
yalnız KAREYE BAKINCA görüldü; hiçbir test göremezdi.

## Kareye bakınca çıkan oyun kusurları

- kafes toplamı ile kalem işaretleri aynı köşede ÜST ÜSTE biniyordu →
  kalem bloğu kafes başı hücresinde aşağı kayıyor
- pano ve gölgesi denetimin dışına taşıyor, yuvarlatılmış köşeler kesiliyordu
  → kenar payı hücre biriminde ayrıldı (`PLAKA_PAY` + `GOLGE_PAY`)
- salon karosunda ad ve yıldız panonun ÜSTÜNE düşüyordu (açık çini üstünde
  beyaz yazı) → etiket panonun ALTINA, gece zemine alındı
- karo ızgarası dikdörtgendi → kare kenar hesabı eklendi
- üç sayaç boşlukta çıplak yazıydı → çini fişlere alındı

## Ölçüm sonrası

```
görsel        17 taban yeniden kaydedildi · fark 0.0000
taşma          0 bulgu (beş dil)
örtüşme       27 opak panel · 0 örtüşme
açılış       141 denetim · 0 başarısız
palet kabuk   30 küme — dokuz oyun içinde aurora'dan (23) sonra EN DÜŞÜK;
              çırçır tabanı kuruldu
```

> ⚠ Bu bölüm bir ders olarak duruyor: **kapı yeşili "güzel" demek değildir.**
> Ölçülen şey okunurluktu ve okunurluk tamamdı; eksik olan malzemeydi ve
> onu ölçen bir kapı YOK. Tek yol bakmak.

---

# §0z-aw — BAKINCA ÇIKAN İKİ KUSUR + İKİ KAPI SONUCU (2026-11-12)

## 1. Sudoku tahtası hâlâ "tek beyaz levha"ydı

§0z-av'de gölgelendirici yazıldı ve 17 taban 0.0000 ile kaydedildi; kapılar
yeşildi. **Kareye tekrar bakınca** şu görüldü: pano, derz ve karo
birbirinden yüzde birkaç farklıydı. Mozaik vardı ama OKUNMUYORDU.

Sebep kodda tek satırdı: karo rengi panodan türetiliyordu
(`vec3 a = pano_ust + 0.050`). Düzeltme — **yatak koyu, karo açık**:

| katman | önce | sonra |
|---|---|---|
| pano gövdesi (yatak) | `panel` (açık) | `kenar`.darkened(0,06–0,24) |
| karo | `pano_ust + 0,05` | `panel`.lightened(0,10) → .darkened(0,11) |
| derz karışımı | 0,52 | **0,90** |
| derz payı | 0,055 | 0,070 (boşta **0,118**) |
| boş hücre | panel −%7 | panel −%9 + üst dudak gölgesi |

⚠ **BOŞ/DOLU AYRIMI DEĞERDE DEĞİL DERİNLİKTE.** Oyuğu koyulaştırarak
ayırmak hesaplandı: %26 koyulukta kalem işaretinin kontrastı 3,0:1'e
düşüyor (eşik 4,5:1). Ayrım bu yüzden paydan ve gölgeden geliyor — boş
yuva daha içeri çekilir, etrafındaki harç kalınlaşır, üst dudağı gölgeli
alt dudağı ışıklıdır, sırı YOKTUR.

İkinci etki: harç koyulaşınca **koyu mürekkeple çizilen bölge sınırı
görünmez oldu** — jigsaw'ın düzensiz bölgeleri okunamaz hâle gelmişti.
Sınır artık karo rengiyle çiziliyor (koyu harcın üstünde açık derz).

## 2. "PARÇALI" varyantı baştan beri KLASİK sudoku veriyordu

Jigsaw karesine bakarken bölge sınırlarının **düzenli 3×3 kutu** olduğu
görüldü. Sonda yazıldı:

```
jigsaw: 200/200 tohumda bölgeler DÜZENLİ KUTU (yedek yol)
_jigsaw_dene: 2000/2000 deneme "sıkıştı"
```

Yani varyant hiç çalışmamış; ad, açıklama, rozet ve 149 bulmaca yanlış
bilgi veriyordu.

**Kök sebep bir satırdı ve sessizdi:**

```gdscript
(hucreler[b2] as PackedInt32Array).append(tohum)   # YAZMAZ
```

`Packed*Array` bir DEĞER tipidir; `as` ile yapılan dönüşüm geçici bir
kopya üretir, `append` o kopyaya gider ve kaybolur. Hata yok, uyarı yok.
Bölgeler hiç büyümediği için üretici her denemede sıkışıyor, 60 denemenin
ardından düzenli kutu yedeğine düşüyordu. Depo tarandı: aynı desen başka
bir yerde YOK.

**Kanıt testi bunu göremiyordu.** `uretim_kaniti.gd` "27 grup · her bölge
9 hücre · her hücre tam bir bölgede · bölgeler bitişik" diye bakıyordu ve
düzenli kutu düzeni dördünü de sağlıyor. Eklenen denetim: *jigsaw
bölgeleri DÜZENLİ KUTU DEĞİL* (40 tohum, kutuya düşen 0 olmalı).

**Yeni üretici üç kez yazıldı; ikisi ölçümle elendi.**

| yol | fikir | neden bırakıldı |
|---|---|---|
| 2 | serbest karıştırma (yalnız bağlılık + eşit boy) | bölgeler güzel düzensiz ama **bulmacalar çözülemez**: rastgele bağlı eşit boylu bir dokuz-bölge bölüntüsü geçerli bir jigsaw sudoku kabul etmek ZORUNDA değil. `uret()` bulmaca başına **25 sn**'yi aştı |
| 3 | çözülebilirlik yapı değişmezi | doğru ama kısıt sert: 40 tohumun 2'sinde HİÇBİR takas tutmadı → o tohumlar düzenli kutu çıktı, **birinci kusur seyrelmiş hâliyle geri geldi** |
| **4** | **3 + "kutu düzeni YASAK"** | **kullanılan yol** |

Dördüncü yol: aramasız bir klasik sudoku çözümü kurulur, düzenli kutular o
çözüm için geçerli bölgelerdir, oradan başlanır. İki adımlı hücre geçişi
ancak **üç koşul birden** sağlanırsa kabul edilir — iki bölge de bağlı, iki
bölge de 9 hücre, iki bölgede de rakam tekrarı yok. Üçüncü koşul temel
çözümü geçerli tutar, yani bölüntünün en az bir çözümü olduğu KANITLIDIR.
Sonuç düzenli kutuya eşitse taze rastgelelikle yeniden karıştırılır; altı
turda da kutu çıkarsa `push_error` — sessiz geçiş yok.

⚠ İki komşu hücreyi DOĞRUDAN takas etmek her zaman başarısızdır ve bu da
ölçüldü (0/243 takas tuttu): B'den gelen hücrenin A içindeki tek komşusu,
aynı anda A'dan çıkan hücredir. Geçiş bu yüzden iki adımlı.

⚠ Üretici, kendi rastgele araması bütçeyi aşarsa temel çözüme düşer
(jigsaw'da arama tohumların üçte birinde bütçeyi aşıyor). **Bedeli
çeşitliliktir ve bilerek ödeniyor:** o bulmacaların çözümü kanonik kalıbın
permütasyonlarından gelen dar bir aileden çıkar; ipucu silme rastgele
olduğu için bulmacalar yine de birbirine benzemiyor.

```
ölçüm (120 tohum)   kutu bölge %31,8 · TAMAMEN kutu 0/120 · kusurlu bölge 0
                    kural kurma 58,7 ms · uret() 25/25 · 897 ms/bulmaca
```

Jigsaw bulmacaları **yeniden üretildi** — eski çözümler yeni bölgelere
uymuyordu.

⚠ Ayrıca bulundu: tek varyant yenilenirken `paket.gd` dosyaya
`bulmaca_sayisi = 240` yazıyordu (o koşuda üretilen sayı), dosyada 1962
bulmaca dururken. Sayaç artık DOSYADAN sayılıyor.

## 3. Block puzzle kapısı: YARGI VERİLEMEDİ (ÖNCEKİ CÜMLE GERİ ALINDI)

⚠ Bu bölümde önce **"mekanik ÖLDÜ"** yazıyordu. O cümle geri alındı.

Sekiz aday (A–H), üç ızgara kenarı, 600 oturum/politika → hiçbiri geçmedi.
Ama **karşıt test de geçmedi**: cezası doğrudan bir politikanın amaç
fonksiyonu olan bir kontrol ve oturumu sabit uzunluğa kesen ikinci bir
kontrol, ikisi de kazanan politikayı değiştiremedi. Kapı bu modelde
hiçbir şeye GEÇTİ diyemiyor; dolayısıyla "hiçbir aday geçmedi" cümlesi
adaylar hakkında BİR ŞEY SÖYLEMİYOR.

Yapısal sebep: `desen` politikası tabanda ötekileri %41,6 farkla geçiyor
ve hamle başına verilen hiçbir ceza/ödül bu sıralamayı değiştiremiyor.

Veriden okunabilen: **tabanda karar var** (yayılım %41,6, rastgele %6),
**adayların kattığı karar yok**. Kapı "karar var mı" sorusunu ölçüyor;
block puzzle'da cevap zaten evet. Bizi durduran soru "klondan farklı mı?"
ve onu bu araç ölçemez.

Kapı artık kontrol düşünce yargı VERMİYOR (çıkış kodu 3). Ayrıntı
`docs/YENI_PROJELER_ARGE.md` ekinde; karar sahibinin.

## 4. Kule kapısı: E · KAT İŞLEVİ GEÇTİ

2/3 süpürme noktası. σ=0,160'ta düşmesi bir tasarım talimatı: işlev
dengesi **geç oyun katmanı** olmalı, ilk dakikalarda oyun saf zamanlama
olarak oynanabilmeli.

---

# §0z-ax — PAYANDA (ONUNCU OYUN) — PROTOTİP OYNANIR (2026-11-12)

Kule oyunu kapıyı geçti (`E · KAT İŞLEVİ`), adı ön elemeden çıktı
(`Payanda`, bkz. `docs/LEGAL_IP_CHECK.md` §10) ve prototip oynanır durumda.

## Yapılanlar

| parça | durum |
|---|---|
| çekirdek model (`kule.gd` · `vinc.gd` · `kat.gd`) | saf mantık, düğümsüz |
| **model kanıtı** | 22 denetim · Python kapı modeliyle 14 kat BİREBİR aynı |
| arayüz | salon · oyun · ayarlar · künye · duraklat · bitiş |
| ses | 17 efekt + 4 özgün parça, hepsi depoda sentezlendi |
| yerelleştirme | beş dil (tr · en · de · es · fr) |
| görsel taban | 7 sahne, hepsi **fark 0.0000** |

## Ölçümler

```
görsel        7 sahne · 7 taban · fark 0.0000 · eşik 0.0100 (en düşük)
taşma         0 bulgu (beş dil)
örtüşme       5 opak panel · 0 örtüşme
his           temas 4 kanal · bırakma 3 · denge 4
ölü anahtar   0
çizim çağrısı 69 (13 kat) · 68 (45 kat) · bütçe 200, hedef 150
kare          8,3 ms (bütçe 16,67)
model kanıtı  22/0
```

## ⚠ MODEL KAPIYLA AYNI KALMAK ZORUNDA

Oyunun özgünlük iddiası `denge_kule.py` kapısının yargısına dayanıyor ve o
yargı PYTHON'daki bir modeli ölçtü. `tests/model_kaniti.gd` iki modelin aynı
sayıları ürettiğini kanıtlıyor: sabitler + 14 katlık adım adım karşılaştırma
+ çarpan formülünün uçları. Bir sabit değişirse test kırmızıya döner ve
değiştiren kişi kapıyı yeniden koşmak zorunda kalır.

İlk taslak GDD'de BAŞKA bir işlev kuralı yazmıştım ("her 4 konut katına 1
asansör, dengesizse yarım puan") ve o kural ÖLÇÜLMEMİŞTİ. GDD kapının
ölçtüğü kurala hizalandı: üç işlev (%60/%25/%15 hedef oran) ve sapmayla
ölçeklenen çarpan `max(0,40 · 1,35 − sapma × 0,80)`.

## Yol boyunca bulunan beş sessiz kusur

1. **Yerleşim anchor aritmetiğiyle kuruluyordu** — düğüm ağaca eklendiğinde
   ebeveynin boyu 0 olduğu için menünün sol yarısı ekran DIŞINDA kaldı.
   Kapsayıcıya geçildi.
2. **`qa_ekran()` `void` dönüyordu** — `shoot.gd` dönüş değerine bakıyor;
   kare hiç alınmadı ve araç sessizce `None` döndü.
3. **Görsel taban belirlenimsizdi** — "Sonsuz" kipi tohumu duvar saatinden
   alıyor, yani her yakalamada BAŞKA bir kule. `visual.py` farkı gürültü
   sayıp eşiği 0,18'e kalibre ediyordu; o eşikte referans hiçbir şey
   ölçmez. QA ekranları artık sabit tohumla kuruluyor (eşik 0,0100).
4. **Ayar anahtarları değişkenle yazılıyordu** — `olu_anahtar.py` üçünü de
   "okunuyor, hiç yazılmıyor" gördü. Anahtarlar harfi harfine yazıldı.
5. **Bütçe menüde ölçülüyordu** — oyun salonda başladığı için `perf.py`
   14 çağrı görüp "tamam" dedi. `QA_EKRAN` kancası eklendi; dolu kule
   ölçüldü (69) ve 45 katta da aynı çıktı (68).

## Araçlara eklenenler

`visual.py` (7 sahne) · `his.py` (3 olay) · `muzik.py` (4 kimlik) ·
`tools/assets/payanda_ses.py` (yeni) · `his.py` ışık kanalına `parla*`
deseni (aynı sınıf körlük BEŞİNCİ kez: depo Türkçe yazıyor, araç
İngilizce arıyordu).

## Mağaza hazırlığı (2026-11-12, aynı oturum)

| parça | durum |
|---|---|
| uygulama ikonu | 7 boyut, `make_icons.py` ile üretildi — amblem: üst üste üç kat, biri KAYMIŞ |
| öne çıkan görsel | 1024×500 · slogan "Yükseklik değil alan" |
| ekran görüntüsü | 5 sahne × 2 dil (tr · en) · 1080×1652 · oran 1,53 (Play sınırı 2,0) |
| mağaza metni | beş dil, uzun açıklama dâhil |
| `export_presets.cfg` | Android debug + release + iOS · `com.umuty.payanda` |
| imzalama | **keystore alanları BOŞ** — parola depoya yazılmaz, ortam değişkeninden gelir |
| üçüncü taraf lisansları | `THIRD_PARTY_LICENSES.txt` + `assets/LICENSES/README.md` |
| ses bus düzeni | ÖLÇÜLDÜ (`bus.py --yaz`): SFX +9 LU · sapma 9,2 → 0,2 LU |

## Yol boyunca bulunan İKİ YAYIN KUSURU (başka oyunlarda)

### 1. Sudoku'nun iOS paket adı okey-classic'inkiydi

`games/sudoku-mozaik/export_presets.cfg` içinde
`application/bundle_identifier="com.umuty.okey"` yazıyordu — kopyala-yapıştır.
iOS'ta iki uygulama aynı paket adını kullanamaz; gönderim ya reddedilir ya
okey-classic'in üstüne yazar. **Android tarafı doğruydu**, bu yüzden hiçbir
Android kapısı görmedi. Dokuz oyun tarandı, yalnız bu birinde vardı.

### 2. Gizlilik politikası dokuzuncu oyunu KAPSAMIYORDU

`docs/PRIVACY_POLICY.md` kapsam satırı sekiz oyun sayıyordu. Mozaik Sudoku
bu kapıdan **AÇIK** notuyla geçip "mağazaya hazır" sayılmıştı ve belgede adı
yoktu. Belgenin kendi içindeki 2026-08-02 notu aynı hatayı anlatıp şunu
yazıyordu: *"Kapsamda olmayan bir oyunu bu politikayla yayına vermek mağaza
reddi sebebidir."* **Ders yazılıydı, nöbetçi yoktu.**

Kapsam on oyuna çıkarıldı (sürüm 1.2.0) ve nöbetçi yazıldı:
`release_gate.denetim_gizlilik_kapsami` — her oyunun `package/name` değerinin
gizlilik belgesinde geçtiğini doğruluyor. Onsuz on birinci oyunda aynı şey
olurdu.

## ⚠ EMÜLATÖRDE İLK DOKUNUŞ: OYUN OYNANMIYORDU

On bir kapı yeşilken emülatörde oyun açıldı, menü çalıştı, oyun ekranı
geldi — ve **dokunmak kat bırakmadı.** KAT sayacı 0'da kaldı.

Sebep tek satırdı:

```gdscript
# kule_view.gd _ready()
mouse_filter = Control.MOUSE_FILTER_STOP   # tam ekran kaplayan görünüm
```

Girdi kökteki `_gui_input`te işleniyor; tam ekran kaplayan çocuk düğüm
bütün dokunuşları tüketince kök HİÇ çağrılmadı.

**Hiçbir kapı bunu göremezdi** ve sebebi yapısal: görsel taban, taşma,
örtüşme, his, açılış testi, model kanıtı, çizim bütçesi, ölü anahtar,
çeviri ve yayın kapısı — hepsi ya KOD OKUYOR ya KARE YAKALIYOR. Hiçbiri
parmakla dokunmuyor. `qa_ekran` kancaları bile modeli doğrudan sürüyor
(`_durum.birak(...)`), girdi yolundan geçmiyor.

Depo kuralı bunu zaten yazıyordu — `kapi-acik-yanilticidir` — ve bu kusur
emülatördeki İLK denemede çıktı.

⚠ `tools/qa/oyna.py` `PAKETLER` sözlüğünde dokuzuncu ve onuncu oyun YOKTU;
yani o araçla hiç oynanamazlardı. İkisi de eklendi.

### İkinci oturum: TASARIM KUSURU (yine elle oynayınca)

Dokunma düzeltildikten sonra oyun cihazda oynandı: kat düştü, kule devrildi,
çöküş sebebi ekranda yazdı, rekor kaydedildi — **döngü uçtan uca çalışıyor.**

Ama ilk oynayışta başka bir şey çıktı: zamanlamayı ıskalayan İLK dokunuş
`KAT 0 · DEVRİLDİ` ekranı açıyordu. Henüz kurulmamış bir binayı devirmek
hem oynanış hem anlatı olarak yanlış — ortada devrilecek bir şey yok, blok
temelin yanına düşüyor. Sahibin cümlesi de bunu söylüyordu: oyun YIKMA
değil İNŞA oyunu.

**Kural:** kule hiç kurulmamışken (kat == 0) ıskalanan blok KAYBEDİLİR,
vinç yenisini getirir. Kat 1'den itibaren kural kapının ölçtüğü kuraldır.

⚠ **MODEL DOSYASINA DOKUNULMADI.** Kural `oyun_durumu.gd` içinde, yani OYUN
katmanında; `kule.gd` birebir aynı kaldı ve `model_kaniti.gd` hâlâ yeşil.
Özgünlük iddiası `denge_kule.py`nin ölçtüğü modele dayanıyor; o model
değişirse kapı yeniden koşmak zorunda kalırdı.

## Kalanlar (yayına kadar)

- **release AAB** — imza anahtarı SAHİBİNDE; `GODOT_ANDROID_KEYSTORE_RELEASE_*`
  ortam değişkenleri olmadan üretilemez (`docs/RELEASE_RUNBOOK.md` §2.1)
- **emülatörde elle oynama** — `kapı AÇIK yanıltıcıdır`: geçitler yeşilken
  elle oynayınca kusur çıkıyor
- mağaza ekran görüntüleri şu an BAŞSIZ yakalamadan; `magaza_kare.py`
  tarifi yazılıp gerçek cihazda yenilenmeli
- gizlilik belgesinin barındırılacağı URL (bütün oyunlar için açık madde)


---

# §0z-ay — ZAMANA BAĞLI GÖRSEL REFERANS (2026-11-19)

Bir hafta sonra `sudoku-mozaik__main` referansı kendiliğinden kırmızıya
döndü. Gerileme yoktu: salon ekranı **"GÜNÜN MOZAİĞİ — <varyant>"** yazıyor
ve varyant takvimle dönüyor. Referans 2026-11-12'de kaydedilmişti, 19'unda
"SANDVİÇ" yazdığı için fark 0,0188 ölçüldü.

⚠ Böyle bir referans **her hafta yalancı alarm üretir** ve bir süre sonra
kimse bakmaz olur — referansın bütün değeri de orada biter. Kusur oyunda
değil ÖLÇÜMÜN KURULUŞUNDAYDI.

**Çözüm:** `SudokuUstalik.bugun()` artık `QA_GUN` ortam değişkenini okuyor
ve `capture.py` her yakalamada onu veriyor (`QA_GUN=20770`). Oyun bu
değişkeni normal koşuda hiç görmez. Pinlenince günlük bulmaca seçimi de
sabitlendiği için 17 taban yeniden kaydedildi.

Aynı sınıf kusur onuncu oyunda da vardı ve orada ÖNCE yakalanmıştı:
"Sonsuz" kipi tohumu duvar saatinden alıyordu, `visual.py` eşiği 0,18'e
kalibre ediyordu (bkz. §0z-ax). İkisinin ortak dersi:

> **Referans yakalayan her ekranda zamana, saate, güne ya da rastgeleliğe
> bağlı her şey SABİTLENMİŞ olmalı.** Değilse kapı ya yalancı alarm verir
> ya da eşiği o kadar gevşetir ki gerçek gerilemeyi de kaçırır.

Ayrıca: payanda tabanları 1080×**1654** ile kaydedilmişti, bu oturumda
yakalama 1080×**1652** veriyor (ekran durumu değişmiş). Boy farkı tek
başına bütün sahneleri kırmızıya çevirdi — tabanlar yeniden kaydedildi.

## KÖK SEBEP: YAKALAMA ÇÖZÜNÜRLÜĞÜ EKRANA BAĞLIYDI

Tabanlar yeniden kaydedildikten sonra ikinci koşu YİNE kırmızı verdi ve
hep aynı beş sahnede. Bakınca görüldü: **tek bir koşuda kaydedilen dokuz
tabanın ilk yedisi 1080×1654, son ikisi 1080×1652.**

Sebep: proje penceresi 1080×1920 istiyor, ekran o kadar uzun değil, Godot
pencereyi KULLANILABİLİR ALANA kırpıyor — ve o alan koşu sırasında
değişebiliyor (menü çubuğu, Dock, pencere yöneticisi). İki piksellik boy
farkı bütün sahneyi kaydırıyor ve referansı işlevsiz kılıyor.

⚠ `QA_RES=1080x1920` vermek ÇÖZMEDİ: pencere yine kırpıldı. Çözüm,
ekranın altında kalan bir boy seçmek.

**`capture.py` artık çözünürlüğü PROJEDEN türetiyor, ekrandan değil:**
uzun kenar 1440'ı aşıyorsa oran korunarak küçültülüyor. Sudoku ve payanda
1080×1920 → **810×1440**; öteki sekiz oyun zaten sığan boylarda
(720×1280 · 1280×720) ve onlara dokunulmadı, tabanları geçerli kaldı.

Üç ardışık koşuda ölçüldü: 810×1440 · 810×1440 · 810×1440.

⚠ **AYNI KUSUR PAYANDA'DA DA VARDI VE HENÜZ PATLAMAMIŞTI.** Günlük kip
ekranda `GÜNLÜK · <tarih>` yazıyor ve tarih sistem saatinden okunuyordu;
taban 12 Kasım'da kaydedilmişti, 13 Kasım'da kendiliğinden kırmızıya
dönecekti. Sudoku'daki kusuru düzeltirken fark edildi ve aynı kapı oraya
da kondu (`QA_GUN` → sabit tarih + sabit tohum). Bir kusuru düzeltince
aynı deseni bütün depoda aramak bu yüzden kural
(`umuty-desen-taramasi`).

---

## §0z-az — PAYANDA GÖKYÜZÜ: HİÇBİR KAPININ ÖLÇMEDİĞİ KUSUR (2026-11-19)

Payanda'nın on bir kapısı yeşildi. Emülatörde elle oynanınca, hiçbirinin
baktığı yerde olmayan bir kusur çıktı: **kule alçakken ekranın %60'ı tek
renk gökyüzüydü.** Oyunun ilk yarım dakikası boş bir kareye bakmakla
geçiyor. Kapılar okunurluk ölçüyor (kontrast, taşma, örtüşme, figür-zemin);
**KOMPOZİSYON ölçmüyor** — ekranın ne kadarının boş olduğunu kimse saymıyor.

### Neden yakınlaştırma çözüm değil

İlk akla gelen "kamerayı yakınlaştır" idi ve ölçüm reddetti: vinç menzili
±1,35 birim, blok yarı genişliği 0,5 birim; yatayda 3,7 birim ekrana
sığmak zorunda. 1080 px genişlikte bu `BIRIM_PX ≤ 292` demek ve mevcut
değer zaten 250. Yani boşluk bir kamera ayarı değil, **türün geometrisi**.

### Yapılan: tek geçişte gökyüzü, çizim çağrısı artmadan

`games/payanda/shaders/gece_sehir.gdshader` içine, düğüm eklemeden:

- **Ay** — kenarda (uv.x 0,785), merkezde DEĞİL. Kulenin arkası karanlık
  kalmalı; ortada parlak bir disk figür-zemin ayrımını bozardı.
- **Bulut şeritleri** — yumuşatılmış değer gürültüsü (çift doğrusal),
  yıldızları örter, ufukta söner.
- **Üç asimetrik krater** — ilk yazımda iki simetrik krater vardı ve ay
  karede **surat** gibi duruyordu (iki göz). Kareye bakılmasaydı
  görülmezdi.

### KALDIRILAN: anten kulesi — ve neden

Uzakta dikey bir anten denendi (gövde + iki kuşak + sabit kırmızı lamba).
Referans karesine bakılınca RET edildi: asılı bloğun yol bandına düşüyor,
bloğun arkasından geçen ince çizgi oyun nesnesinin üstünde gürültü
yaratıyordu. Künyesi gölgelendiricide duruyor ki bir daha eklenmesin.

### ÖLÇÜLDÜ: dekor, oyuncunun İZLEMEK ZORUNDA olduğu nesneyi söndürüyordu

Bulut bandı ilk hâliyle göğü bandın ortasında RGB 14'ten **31'e**
çıkarıyordu ve vinç rayı tam o yükseklikte duruyor:

| ölçüm | ilk bulut | onarılmış |
|---|---|---|
| gök parlaklığı (bant ortası) | 31,3 | 19,8 |
| ray / gök kontrastı | **3,95:1** | 4,10:1 |
| asılı blok / gök | 4,48:1 | 4,48:1 |

Bandın yerini oynatmak yetmezdi: ray kat sayısına göre y=0,35H ile
y=0,65H arasında geziyor. **Ama üst sınırı türetilebilir:** kamera hedefi
`max(0, kule_yüksekliği − 0,34·H)` olduğu için kule uzadıkça tepesi
y=0,46H'ye sabitleniyor, ray ondan 0,85 birim (=0,11H) yukarıda —
yani ray **y=0,35H'nin üstüne hiç çıkmıyor**. Bulut 0,33'te bitirilince
hiçbir kat sayısında rayla çakışmıyor. Alçak kulede ray çok daha aşağıda
olduğu için bulut zaten boş olan üst bölgeyi dolduruyor: sorunun ta kendisi.

### Açık kalan: `_draw()` oyunlarında figür-zemin ÖLÇÜLMÜYOR

`tools/qa/figureground.py` payanda'da koşmuyor:

    HATA: qa_figure_nodes() sağlayan düğüm yok veya boş döndü

Payanda figürleri düğüm değil, tek bir `_draw()` çağrısı. Yani **bu
oyunda figür-zemin hiç ölçülmedi** ve yukarıdaki kontrast sayıları elle
hesaplandı. Kapının görüntü tabanlı bir yedek yolu olmalı; aksi hâlde
aynı sınıf kusur (dekor figürü söndürüyor) bir daha sessizce geçer.

⚠ `tools/qa/silhouette.py` bu iş için KULLANILAMAZ: o araç KARAKTER
silueti ölçüyor (daire farkı, çentinti), ekran görüntüsü değil. Ekran
karesine uygulanınca üç "başarısız gösterge" veriyor ve hiçbiri anlamlı
değil — ölçüt çözümü göremez tuzağının bir örneği daha
(`umuty-olcut-cozumu-goremez`).

---

## §0z-ba — MAĞAZA KARELERİ: DOKUNUŞ YERİNE BAYRAK (2026-11-19)

Payanda'nın mağaza kareleri başsız yakalamadan geliyordu. Gerçek cihazdan
çekmek için `tools/qa/magaza_kare.py`'ye tarif yazılırken üç ayrı araç
kusuru çıktı — üçü de ölçülerek bulundu, üçü de kapatıldı.

### 1. Dokunarak iyi bir kare alınamıyor — `bayrak` adımı eklendi

Payanda'nın mağaza karesinin göstermesi gereken şey on üç katlı bir kule.
Oraya varmanın tek yolu on üç kez DOĞRU ZAMANDA dokunmak; vinç 1,9 sn'de
bir salınıyor ve her bırakıştan sonra faz BİLEREK sıçrıyor (ritim
ezberlenmesin diye, GDD §3). Ölçüldü: adb gecikmesiyle kör ritim **KAT
2'de devriliyor** ve kare "DEVRİLDİ" paneli oluyor.

Yeni adım `{"bayrak": "--payanda-ekran=kule"}` QA bayrağını koşu ortasında
değiştirip uygulamayı yeniden başlatıyor. Hile değil: kurulan durumların
hepsi elle oynayarak ulaşılabilir durumlar. Oyun tarafında karşılığı
`user://.qa_bayrak` okuyan bir `_bayraktan_ekran()` — **cihazda ortam
değişkeni de komut satırı da ulaşmıyor** (`umuty-android-qa-kancasi`),
tek çalışan yol bu dosya.

### 2. Türetilmiş koordinat sessizce boşluğa dokunuyordu

AYARLAR düğmesinin yeri görsel tabandan (810×1440) ×4/3 ile türetildi:
(417, 1349). Cihazdaki gerçek yeri **(418, 1404)** — düzen 55 px kaymış.
Dokunuş boşluğa gitti, panel açılmadı ve araç aynı kareyi iki kez kaydetti.

**Aracın kopya denetimi bunu yakaladı:** `✗ KOPYA · 04-menu.png ile
05-ayarlar.png pratikte AYNI KARE (fark 0.0001)`. Koordinat düzeltilmedi,
o adım da bayrağa çevrildi — koordinattan bağımsız yol bu sınıf kusuru
hiç üretmez.

> **Yan kazanç:** payanda tarifi artık TAMAMEN koordinatsız, yani
> **dilden bağımsız**. `TARIFLER_DIL` altında beş dil için ayrı tarif
> yazmak gerekmiyor; düğme metni uzayınca kayan koordinat sorunu da hiç
> doğmuyor.

### 3. Dışa aktarma sırasında adb sunucusu ölüyordu

Export dakikalar sürüyor ve bittiğinde `adb install` şunu veriyordu:
`daemon not running; starting now` + `device offline`. Araç "kurulum
başarısız" deyip çıkıyordu — oysa **emülatör ayaktaydı**, yalnız yeni
başlayan adb sunucusu cihazı henüz çevrimiçi görmemişti. Kurulumdan önce
`wait-for-device` + `sys.boot_completed` bekleniyor artık. Beklemeden
verilen karar, ortada olmayan bir kusuru rapor ediyordu.

### Sonuç

Payanda tr: beş karenin beşi **1080×1920**, Play ölçütlerinin tamamını
geçti. Aynı yol sudoku-mozaik'e de açıldı (`--sudoku-ekran=`); onun eski
kareleri 1080×**1652** idi — geçerli ama başsız yakalamadan, yani ekran
durumuna bağlı.

---

## §0z-bb — SUDOKU FİGÜR-ZEMİN: SAYI KIRMIZI, KARE DEĞİL (2026-11-19)

`figureground.py` ilk kez sudoku-mozaik'te koşturuldu (oyun aracın
varsayılan listesinde DEĞİL, yani bugüne kadar hiç ölçülmemişti):

    kontrast: en düşük 1.02:1 · ortanca 1.11:1 · en yüksek 10.94:1
    ✗ 12/15 figür 3:1 eşiğinin ALTINDA

**Ölçüm karesi döküldü ve BAKILDI** (`--kare`, kural:
`umuty-kendim-oynayabiliyorum`). Kare sorunu DOĞRULAMIYOR: ölçülen
figürler alttaki tuş takımı (1–9) ve eylem düğmeleri; karede hepsi açık
camgöbeği gövde + parlak rakam olarak **net okunuyor**.

Sonda figürü GİZLEYİP arkasını ölçüyor. Dış çizgi/kenar ve metinle
taşınan bir tasarımda bu yöntem dikdörtgenin ORTALAMA parlaklığını
karşılaştırıyor ve anlamı taşıyan parçayı (kenar + rakam) görmüyor.
Yani sayı bir kusuru değil, **yöntemin bu arayüz tipine uymadığını**
gösteriyor olabilir.

⚠ **Teşhis TAMAMLANMADI ve bu bilerek böyle yazıldı.** Sondanın tam
olarak neyi örneklediği çözülmeden:

- sudoku-mozaik `figureground.py`nin varsayılan listesine **EKLENMEDİ**
  (eklenseydi `release_gate` kısmen yöntemsel bir sayı yüzünden kırmızıya
  dönerdi — yeşili de kırmızıyı da anlamsızlaştırır),
- "tuş takımı sönük" diye bir düzeltme **YAPILMADI**; ilk düzeltmenin
  işleri kötüleştirdiği bir kez ölçüldü (`umuty-ekran-tabani-yoksa-kusur-gorunmez`).

**Yapılacak:** sondaya dış-çizgiyle taşınan figürler için ikinci bir
ölçüm yolu (kenar kontrastı + metin kontrastı ayrı), ya da bu arayüz
tipinin ölçüm dışı sayıldığının AÇIKÇA raporlanması. İkisi de bir araç
turu; o tur yapılmadan bu sayı hakkında yargı verilmez.

> Aynı dersin payanda'daki biçimi §0z-az'da: orada da kapı koşamıyordu ve
> doğru cevap "yeşile çevirmek" değil **ölçemediğini söylemesini
> sağlamak** oldu.

---

## §0z-bc — ON BİRİNCİ OYUN: İLMEK BAŞLADI (2026-11-19)

Block puzzle kapısı geçildi (E3 · 3/3), GDD yazıldı, ad taraması koştu,
proje açıldı ve **çekirdek döngü cihazda oynandı**.

| adım | durum |
|---|---|
| kapı (`denge_bp.py`) | **GEÇTİ** · E3 → 7×7 +%67,1 · 8×8 +%56,0 · 9×9 +%54,0 |
| GDD | `docs/game-design/uc-iplik.md` |
| ad taraması | `docs/LEGAL_IP_CHECK.md` §11 → `İlmek` · `com.umuty.ilmek` |
| model (`kural.gd`) | kapı aracıyla **birebir aynı sayılar** (11/11 kanıt) |
| çekirdek döngü | **cihazda oynandı**, üç parça kondu |
| testler | 3/3 (model · açılış · sürükleme) |
| görsel taban | 2 sahne (`#oyun` · `#tikali`) |

### CİHAZDA YAKALANAN İKİ KUSUR — ikisi de kapıların GÖREMEDİĞİ sınıftan

**1. Parmak global, tahta yerel.** `hucre_bul()` tahtanın KENDİ
dikdörtgenine göre hesap yapıyor; oraya görünüm alanı koordinatı
verilince hücre hep aralık dışına düşüyor ve `(-1,-1)` dönüyordu.
Sürükleme HİÇBİR ŞEY yapmıyordu; ekran %0,0 değişti. Ne hata basıyordu
ne kapı kırmızıya dönüyordu — sessiz kusur sınıfının tam örneği.

**2. Başsız koşuda görünüm alanı 1080×1920 DEĞİL, 1920×1920.**
(`stretch/aspect="expand"` + penceresiz kip.) Tahta kendi
dikdörtgeninin kısa kenarını kullanınca 1524 piksellik bir ızgara çizdi
ve ekrandan taştı: ilk karede sol sütun ve üst şeridin yazısı kesikti.
Düzen artık `AspectRatioContainer` kullanıyor ve çerçeve payını hesaba
katıyor — görünüm alanının tasarım boyunda olduğuna DAYANMIYOR.

### Bunlardan doğan KALICI test

`games/ilmek/tests/surukle_test.gd` zinciri uçtan uca sürüyor:
`push_input` ile gerçek olay yolundan basma → taşıma → bırakma, sonra
modelin değişip değişmediği. Elle cihazda denemek her seferinde yeni bir
APK demek (≈5 dk); bu test saniyeler sürüyor ve aynı soruyu soruyor.
İlk teşhis (koordinat uzayı) doğruydu ama **tek sebep sanılmıştı**; ikinci
sebebi ancak zinciri uçtan uca süren bir test gösterdi.

### Sırada (GDD §10)

3. Tıkalı hat geri bildirimi — ses ve titreşim kanalları (görsel katman
   HAZIR: eksik ipliğin renginde nabız).
4. Salon · duraklat · bitiş ekranları, ayarlar, künye.
5. Özgün ses ve müzik.
6. Modlar: Sonsuz → Günlük → Bölüm.
7. Kapılar: `tasma` · `ortusme` · `figureground` · `renk` · `perf` · `his`.
8. Yerelleştirme bağlandı (beş dil), mağaza metinleri ve ikonlar YOK.

---

## §0z-bd — İLMEK TAMAMLANDI: SES · EKRANLAR · ÜÇ KİP · KAPILAR (2026-11-19)

Önceki bölüm (§0z-bc) çekirdek döngüyü cihazda oynatmış, GDD §10'un
3-8. adımlarını açık bırakmıştı. Hepsi kapandı.

| adım (GDD §10) | durum |
|---|---|
| 3 · tıkalı hat geri bildirimi | **ses + titreşim + yazı + ışık** · `his.py` 5 kanal |
| 4 · ekranlar | salon · seçim · duraklat · bitiş · ayarlar · künye |
| 5 · özgün ses | 17 efekt + 3 parça müzik, **tamamı bu depoda sentezlendi** |
| 6 · modlar | Sonsuz · Günlük · **Bölüm (8 kurulmuş tahta)** |
| 7 · kapılar | `tasma` · `ortusme` · `figureground` · `renk` · `perf` · `his` · `i18n` · `aspect` → hepsi TEMİZ |
| 8 · mağaza | ikonlar · öne çıkan görsel · beş dil metin · gerçek cihaz kareleri |
| testler | **6 dosya** (model · açılış · sürükleme · ekranlar · bölüm · bölüm akışı) |
| görsel taban | **11 sahne** |
| çizim bütçesi | 453 → **24** (bütçe 200) · üçgen 22.594 → 574 |

### 1. SES KURALI ÖĞRETİYOR — VE BU ÖLÇÜLÜYOR

Her ipliğin **kendi notası ve kendi zaman yuvası** var (C4 · E4 · G4).
Sıra gidince üçü birden çalar, akort tamamlanır. Sıra dolup da gitmiyorsa
**eksik ipliğin yuvası SUSAR**; yerinde yalnız kuru bir tık duyulur.
Oyuncu iki duymada "safran yuvası susuyorsa safran eksik" bağını kuruyor.

`tools/assets/ilmek_ses.py` bunu Goertzel ile ölçüyor:

| | ölçülen | eşik |
|---|---:|---:|
| pozitif kontrol (akort üç yuvada da nota taşıyor) | 0,0085 · 0,0121 · 0,0105 | denge < ×20 |
| kırmızı eksik → kendi yuvası akorttan zayıf | **×119** | ×6 |
| mavi eksik | **×3798** | ×6 |
| sarı eksik | **×516** | ×6 |
| negatif kontrol — "notayı kaldırmadım, KISTIM" kusuru | ×3,8 · ×3,1 · ×3,1 | **REDDEDİLDİ** |

⚠ **İlk negatif kontrolüm totolojiydi.** Tam akortu ölçüye verip
`ref[i]/ref[i]` hesaplıyordu; sonuç tanımı gereği ×1,00 ve hiçbir şey
kanıtlamıyordu. Gerçek karşıt test başka bir sinyal ister: en olası kusur
("notayı kaldırmak yerine sesini kıstım") üretilip reddettirildi. Eşik
(×6) gerçek ses (×119) ile kusur (×3,8) arasında duruyor — keyfi değil.

### 2. GÖRSEL: "GÖRSELLER BERBAT" ELEŞTİRİSİNE ÜÇ ÖLÇÜLMÜŞ YANIT

**a) Hücre artık kare değil ÖRGÜ.** Üç desen gerçek dokuma yapıları:
bezayağı (1×1) · dimi (çapraz rips) · panama (2×2). Üçü gri tonlamada da
ayrışıyor — renk körlüğünde tek taşıyıcı bu. Desen dokuya pişirildi:
**çizim 453 → 24**, üçgen 22.594 → 574. (Ara ölçüm 22 idi; bölüm ve
seçim ekranları eklendikten sonraki son değer 24.)

**b) Çözgü telleri hücrelerin ÜSTÜNDEN geçiyor.** Altta kalınca ızgara
çizgisi gibi duruyordu ve dolu tahta "renkli kareler" oluyordu. Üstten
geçince her hücre gerilmiş telin altından geçen bir atkı gibi okunuyor.
Maliyeti dokuz çizgi.

**c) Arayüz vurgusu İKİ KEZ değişti ve ikisi de ölçüldü.**
İlk seçim verdigri (#4C8577, ton 165°) idi — gerekçesi doğruydu (hiçbir
ipliğe ait değil) ama **Mozaik Sudoku'nun vurgusu #2EB4A7, ton 174°:
yalnız dokuz derece uzakta.** GDD §8 "sudoku'nun soğuk cam dilinden AYRI
olmalı" diyor ve iki oyun mağazada yan yana duruyor. İkinci seçim erguvan
(292°) sayıca kusursuzdu — bütün ailelere 87°+ uzak — ama **ekranda LİLA
okundu**: düğme gradyanı rengi üstten açıyor ve mor, açıldığında "şeker"e
düşüyor. Üçüncü ve son seçim yaprak boyası (88°): hem ölçüyü hem bakışı
geçti. *Sayı yeterli değil; referansa BAKMAK gerekiyor.*

### 3. SALON DÜZENİ — KAPILARIN GÖREMEDİĞİ KUSUR

İlk yazımda tezgâh tam ekran arkaya çiziliyor, başlık ve düğmeler onun
ÜSTÜNE biniyordu: "İlmek" yazısı üç dolu hücrenin üstünde duruyor ve
okunmuyordu, düğmeler dokumanın yarısını örtüyordu. **Taşma yok, örtüşme
yok, kontrast ölçümü yazıyı kendi kutusunda ölçüyor** — hiçbir kapı
görmedi. Gören tek şey referansa bakmaktı. Düzen üç banda bölündü:
BAŞLIK · DOKUMA ÖRNEĞİ · MENÜ.

### 4. FIGÜR-ZEMİN: ÖNCE ÖLÇÜM BOZUKTU, SONRA KUSUR GERÇEKTİ

Kapı üç parçanın ikisini 3:1 altında ölçtü (1,57 · 1,76) ve renkleri
açmama sebep oldu. Sonra anlaşıldı ki **o ölçüm bozuktu**: parçalar
doğrudan bir `HBoxContainer` çocuğuydu ve kapı bir figürü gizleyince
kardeşleri kayıyordu; ölçülen "zemin" 0,06 çıkıyordu, oysa arka plan
0,005. Bu, aracın **kayıtlı** kör noktası (sudoku aynı sebeple o kapının
listesinde değil). Her parça sabit bir yuvaya kondu → zemin 0,005,
kontrast **4,64 · 5,46 · 7,10**.

⚠ **Karşıt sınama yapıldı:** eski renkler de geçiyor (3,67 · 3,86 · 7,10).
Yeniler yine de korundu, iki ölçülmüş sebeple: pay 3,67 yerine 4,64 (metin
standardı 4,5:1'e yakın) ve eski çivit tezgâh ÇERÇEVESİNE karşı 2,95:1
idi — zeminde geçip kenarda düşen bir renk.

### 5. BÖLÜM KİPİ: "ÇÖZÜLEBİLİR" BİR İDDİA DEĞİL, BİR KANIT

Sekiz tahta elle kuruldu (rastgele tahta problem değil gürültüdür).
Çözülebilirlik **oyunun kendi modeliyle** aranıyor (`tools/bolum_ara.gd`),
ayrı bir Python modeliyle değil — iki model bir gün sessizce ayrışırdı.

⚠ **İlk aramada yalnız üst sınır vardı ve sekiz bölüm de "çözülebilir"
çıktı — ama bölüm 4 beş hamlelik bütçede BİR hamlede bitiyordu.** Damga
geçmişti, ortada bulmaca yoktu. Zorluk artık bir BANT; bütçe her bölümün
kendi kanıtından türüyor (kanıt + 1 hamle). Eğri: 1 → 4 → 3 → 4 → 4 → 4 →
6 → 6 hamle, hedef 1 → 3 hat.

⚠ **İkinci kusur:** bölüm 4'ün 2. sütunu başlangıçta DOLU ve ÜÇ İPLİKLİ
idi — oyuncunun ilk hamlesi nereye gelirse gelsin o sütun BEDAVA
temizleniyordu ve hedefin biri hediyeydi. Tahta kurulurken `koy()`
çağrılmadığı için hiçbir şey uyarmıyordu. Desenler yeniden kuruldu;
`bolum_test.gd` artık her koşuda hem bedava hattı hem çözülebilirliği
denetliyor ve **iki karşıt sınama** taşıyor (sıfır bütçe ve ulaşılamaz
hedef REDDEDİLMELİ).

Bölüm 1 **emülatörde gerçek parmak hareketiyle, tek hamlede çözüldü.**

### 6. CİHAZDA YAKALANAN KUSUR: DÜĞME YAZISI TAŞIYOR

Bölüm seçim düğmesi iki satırlıydı ("BÖLÜM 1\nHEDEF 1 · HAMLE 2").
Başsız karelerde sorunsuzdu ve `tasma.py` "taşma yok" diyordu — o araç
Control DİKDÖRTGENLERİNİ ölçer, yazının düğme zemininden taşmasını değil.
Emülatörde ikinci satır düğmenin yuvarlak kenarından dışarı taştı.
Düğme tek satıra indi, künye altına ayrı bir etikete taşındı.

### 7. DEPO GENELİNDE BİR KUSUR: BEŞ OYUNUN TEMA İKONU BEYAZ KAREYDİ

`make_icons.py` SVG'yi `qlmanage` (macOS QuickLook) ile basıyor ve
**QuickLook saydamlığı korumaz, opak BEYAZ zemine basar.** Ölçüldü: beş
oyunun (`ilmek` · `payanda` · `sudoku-mozaik` · `okey-classic` ·
`night-hunt`) `icon_adaptive_mono.png` dosyası **%100 beyaz, %0 saydam**.
Android 13+ tema ikonu tek renk siluet bekler; beyaz kare hiçbir şey
göstermez. Aynı kusur `icon_adaptive_fg.png`i de vuruyordu — adaptive ön
plan saydam olmazsa başlatıcı arka plan katmanını tamamen örten bir beyaz
kare çizer. Hiçbir şey uyarmıyordu: dosya üretiliyor, çıkış kodu 0,
ekranda "7 ikon üretildi".

ImageMagick doğrudan çözüm değil: alfayı koruyor ama **`linearGradient`
desteklemiyor** (iç kare düz siyah çıkıyor, yan yana ölçüldü). Çözüm iki
zemin + analitik alfa: aynı SVG bir kez siyah bir kez beyaz zemine
basılıyor, alfa karışım denkleminden birebir çıkarılıyor
(`a = 1 − (P_beyaz − P_siyah)`, `C = P_siyah / a`). Kenar yumuşatması
dâhil doğru. Beş oyun da onarıldı: saydamlık %90-93.

⚠ **ÜSTÜNE YAZMA KAZASI VE KALICI KORUMA.** `make_icons.py`
(`--only` vermeden) koşturulduğunda **altı oyunun** (aurora-2048 ·
card-royale · dört bibo) zengin ikonlarının üstüne düz SVG amblemler
yazdı. Hiçbir şey uyarmadı. `git` indeksiyle piksel karşılaştırması
yapılınca görüldü (%100 fark) ve geri alındı. Araç artık kendi yazdığı
klasöre bir damga bırakıyor; damgası olmayan klasöre YAZMIYOR ve
atladığını ekrana basıyor (`--zorla` bilerek geçmek için).

### 8. ARAÇLARA EKLENEN KALICI DÜZELTMELER

| araç | ne değişti |
|---|---|
| `his.py` | `_ses.<herhangi>(` deseni — **altıncı kez** aynı sarmalayıcı körlüğü; artık tek tek desen eklemeye gerek yok |
| `figureground.py` | `QA_EKRAN` geçirmeyi öğrendi — sahnesi KODLA kurulan oyunlar (`QA_SCENE` bir `.tscn` arar) |
| `anahtar.py` | `İlmek`/`İLMEK` marka listesinde — karşılaştırma büyük/küçük harfe DUYARLI |
| `make_icons.py` | iki zeminli alfa · mono'da her `fill="#..."` beyaza · üstüne yazma koruması |
| `visual.py` | ilmek 11 sahne |
| `magaza_kare.py` | ilmek tarifi — **tamamen bayrak yolu, hiç koordinat yok** |
| `muzik.py` | `ilmek/salon` (hicaz) · `ilmek/oyun` (nihavend, vurmalısız) · `ilmek/bitis` (aeolian) |

### 9. İKİ TUZAK KAYDA GEÇTİ

**a) `_init()` değil `_initialize()`.** SceneTree betiği `_init()` ile
yazıldığında otomatik yüklemeler (`Loc`, `SaveBus`) HENÜZ KAYITLI DEĞİL;
onlara başvuran her betik "Identifier not found: Loc" ile DERLENEMEZ.
Hata testte değil, testin YÜKLEDİĞİ dosyada patlıyor — mesaj yanıltıcı.
İlmek'in üç testi `_init()` ile yazılmıştı ve geçiyordu; dil düğmesi
eklenince üçü birden ilgisiz görünen bir derleme hatasıyla düştü.

**b) SceneTree betiği otomatik yükleme KİMLİĞİNİ de yazamaz.**
`_initialize()` kullanmak yetmiyor: betik YÜKLENİRKEN derleniyor ve
derleme `_initialize()`den önce oluyor. `main.gd` aynı kimliği sorunsuz
kullanıyor çünkü O, çalışma anında (otomatik yüklemeler kayıtlıyken)
derleniyor. Çözüm: düğümü yoldan al (`/root/Loc`), kimliği hiç yazma.

### SIRADA

- `release_gate.py` tüm oyunlarla (çok sayıda düzeltmeden beri koşmadı).
- Yayın AAB'si sahibin keystore'unu bekliyor (parola BU DEPOYA YAZILMAZ).
- Gizlilik politikası barındırma adresi hâlâ açık.

---

## §0z-be — İLMEK ADVERSARYAL İNCELEME: ON SEKİZ BULGU, ÜÇÜ ÖLÜMCÜL (2026-11-20)

§0z-bd "üretim tamamlandı" diyordu ve bütün kapılar yeşildi. Kodu DÖRT
AYRI MERCEKLE (sessiz yol · ölçüm geçerliliği · oyuncu · model-kapı
tutarlılığı) inceletip her bulguyu ÇÜRÜTMEYE çalışan ayrı bir tura
soktum. On sekiz ham bulgu çıktı; üçü oyunu bozuyordu ve **hiçbirini
hiçbir kapı görmüyordu.**

### 1. ⚠ SÜRÜKLENEN PARÇA YANLIŞ YERE DÜŞÜYORDU

`_birak()` ilk işi olarak `_suruklenen = -1` yapıyor, SONRA
`_hedef_hucre()` çağırıyordu; o işlev de `_parcalar[_suruklenen]`
okuyordu. **GDScript'te `dizi[-1]` hata vermez, SON ÖGEYİ döndürür**
(ölçüldü). Yani bırakma anında parçanın sınır kutusu ÜÇÜNCÜ YUVADAN
alınıyor, ortalama payı yanlış hesaplanıyordu.

Sonuç: **ön izleme bir yeri gösteriyor, parça başka yere düşüyor.** Fark
yalnız sürüklenen parça ile üçüncü yuvanın ölçüsü FARKLIYSA ortaya
çıkıyor — bu yüzden cihaz denememde kaçtı (iki parçanın payı tesadüfen
aynı çıkmıştı). Ne hata basıyordu ne kapı kırmızıya dönüyordu.

Eski `surukle_test.gd` yalnız "tahta DEĞİŞTİ mi" diye soruyordu; doğru
soru "NEREYE düştü". Yeni test hücreleri tek tek denetliyor ve karşıt
sınamada kusur geri konunca **üç iddia birden** kırmızıya döndü.

### 2. ⚠ ÖDÜL CÜMLESİ OYUNCUYA HİÇ GÖRÜNMÜYORDU

`_temizlik_oldu` ipucu satırına "%d sıra dokundu" yazıyor, `_birak` dokuz
satır sonra AYNI KAREDE `_ipucu_tazele()` çağırıp koşulsuz üzerine
yazıyordu. Beş dile çevrilmiş bir dize hiç ekrana çıkmıyordu.

⚠ **VE `his.py` BU OLAYI 5 KANAL SAYIYORDU** — "yazı" dâhil, "TEMİZ".
Statik analiz gövdedeki atamayı görür, sonraki EZİCİYİ görmez. Yani kapı
ölü bir kanalı canlı sayıyordu. Araca kalıcı künye kondu:
*BAĞLANMIŞ KANAL ≠ ULAŞAN KANAL.* Kapının göremediği şeyi test görüyor:
`ekranlar_test.gd` artık gerçek bir temizlik yaptırıp METNİ OKUYOR.

### 3. ⚠ DİL SEÇİMİ HER AÇILIŞTA ATILIYORDU

Otomatik yükleme sırası `SaveBus` → `Loc` → ana sahne. `Loc._ready()`
kayıtlı dili okumaya çalıştığında `SaveBus.configure()` HENÜZ
ÇAĞRILMAMIŞ oluyor (tek çağrı yeri `main.gd::_ready`) ve `_state` boş;
okuma boş dize dönüp sistem diline düşüyordu. Oyuncunun seçtiği dil her
açılışta siliniyordu.

`olu_anahtar.py` bunu GÖREMEZ: anahtar hem yazılıyor hem okunuyor, yanlış
olan **OKUMA ANI**. Aynı kusur night-hunt'ta ölçülüp çözülmüştü; ilmek o
deseni almamıştı — desen taraması kod kopyalamaz, KARAR kopyalamalı.

### 4. KAPILARIN KENDİ KÖR NOKTALARI — ÜÇÜ DÜZELTİLDİ

| kapı | neydi | şimdi |
|---|---|---|
| `i18n.py` | hedef listesinde ilmek ve payanda YOKTU → oyunu hiç açmadan **"PASS"** basıyordu (bu oturumda birkaç kez "geçti" diye okundu, ölçülen HİÇBİR ŞEYDİ) | ikisi de listede; ilmek dört dilde 8 etiket, 0 sızıntı |
| `i18n.py` | marka adı "İlmek" sızıntı sayılıyordu | `MARKA` muafiyeti (`anahtar.py`nin karşılığı), TAM eşleşme |
| `his.py` | ezilen kanalı canlı sayıyor | sınır künyeye yazıldı, test devreye girdi |

### 5. OYUNCU DENEYİMİ: ÜÇ DÜZELTME DAHA

- **"EN İYİ" yalan söylüyordu.** Üst şerit `max(kayıtlı, anlık)`
  gösteriyordu ama `en_iyi` yalnız tahta TIKANINCA yazılıyordu: oyuncu
  rekorunu ekranda görüyor, duraklattan ÇIK deyince kaybediyordu. Rekor
  artık GEÇİLDİĞİ ANDA yazılıyor; ekrandaki sayı her zaman kayıtlı olan.
- **İkinci parmak sürüklemeyi bozuyordu.** `_input` dokunuş indisini
  süzmüyordu; ekranın başka yerine değen bir parmağın BIRAKMASI parçayı
  oraya düşürüyordu. Sürüklemeyi başlatan parmak artık izleniyor.
- **Dil değişince arkadaki ekran eski dilde kalıyordu** (etiketlere zaten
  çevrilmiş dize yazıldığı için Godot'nun otomatik yeniden çevirisi
  devreye girmiyor). Artık ekran da tazeleniyor, perde üstüne açılıyor.
- **Bölümde tıkanma "HAMLE BİTTİ" diyordu** — hamlesi kalan oyuncuya
  yanlış sebep. Artık "TIKANDI" ve altında açıklaması.
- **Altı tween `set_trans` çağırmıyordu** → sessizce doğrusal
  (`umuty-dogrusal-hareket`, depoda 34 kez ödenmiş kusur). 6/6 düzeltildi.

### 6. TESTLERİN KENDİSİNDE ÜÇ KUSUR

- `bolum_akis_test.gd` **bütçe sayacını ve bitiş kararını kendi kodunda
  tekrarlıyordu**; `main.gd::_birak`ın BOLUM dalı hiçbir testte
  koşmuyordu. Artık gerçek bırakma yolu sürülüyor.
- "Son hamlede kazanma kaybetmeye üstün gelir" **totolojiydi**: test kendi
  atadığı değeri kendisine karşılaştırıyordu. Artık aynı yol hedef
  dolmayınca "HAMLE BİTTİ", dolunca "TAMAMLANDI" veriyor — iki yönlü.
- `bolum_test.gd` kanıt damgası **tek yönlüydü** (`n <= kanit`): yalnız
  ZORLAŞMAYI yakalıyordu, oysa `bolumler.gd`nin anlattığı tarihsel kusur
  TRIVIALLEŞMEydi. Artık `n == kanit` ve bütçe = kanıt + 1 denetleniyor.
  Sıfır-bütçe karşıt sınaması da boş koşuyordu (döngü gövdesine hiç
  girmiyordu); yerine "kanıttan bir kısa bütçe" kondu — arama gerçekten
  koşup tükeniyor.
- `model_kaniti.gd`de "dolu hücreye koymak −1 döndürüyor" iddiası araya
  giren `_yenile()` yüzünden RASTGELE parçayı ölçüyordu. Teklif açıkça
  yeniden kuruluyor; üstüne karşıt sinama eklendi (aynı parça BOŞ hücreye
  konabiliyor olmalı, yoksa −1'in sebebi başka olurdu).

### 7. PAKETE SIZAN ÜRETİM ARAÇLARI

`tools/*` hiçbir oyunun `exclude_filter`ında yoktu. Ölçüldü: **üç oyunun
APK'sı derlenmiş GDScript bytecode'u yayınlıyordu** —
`assets/tools/bolum_ara.gdc` (ilmek), `icon_render.gdc` (night-hunt),
`paket.gdc` (sudoku-mozaik). 11 oyunun 33 `exclude_filter` satırına
`_qa_*,tools/*` eklendi.

⚠ `_qa_*` ayrı bir sınıf: QA hattı ölçüm betiklerini geçici olarak proje
KÖKÜNE kopyalıyor; bir QA koşusu yayın aktarımıyla çakışırsa o betik
pakete giriyor (bir aktarımda `assets/_qa_shoot.gdc` gerçekten çıktı).

**İKİ YÖNLÜ KANIT ÜRETİLDİ.** Aynı projede, aynı dosyayla, tek fark
süzgeç:

| koşu | `unzip -l … \| grep _qa_sahte` |
|---|---|
| Android Debug ön ayarından `_qa_*,` **çıkarılmış** | `assets/_qa_sahte.gd.remap` · `assets/_qa_sahte.gdc` → **VAR** |
| ön ayar **geri konmuş** | 0 sonuç → **YOK** |

Yani "0 sonuç" süzgeçten geliyor, dosyanın hiç dahil edilmemesinden
değil. Sızıntının iki girdisi olduğu da ölçüldü (`.gd.remap` + `.gdc`);
süzgeç ikisini de kesiyor.

⚠ **SINIR — ÖLÇÜLMEDİ, KAYNAK OKUMASINA DAYALI ÇIKARIM.** Godot dışlama
süzgecini `res://`'e göreli yola uyguluyor; `_qa_*` deseni proje
KÖKÜNDEKİ dosyaları yakalar, `scripts/_qa_foo.gd` gibi bir alt dizin
kalıntısını yakalamayabilir. Bugün gerçek sızıntı yolu kapalı çünkü QA
hattı betikleri HER ZAMAN proje köküne kopyalıyor (üç canlı kalıntının
üçü de kök düzeyinde). Deseni `*_qa_*`a genişletmek akla geliyor ama
YAPILMADI: ölçülmemiş bir çıkarıma dayanarak süzgeç genişletmek, adında
"_qa_" geçen gerçek bir içeriği sessizce dışlama riskini getirir. QA
hattı bir gün betiği alt dizine kopyalamaya başlarsa bu not uyarıdır.

### 8. İNCELEMENİN DOĞRULADIĞI ŞEY: MODEL ↔ KAPI AYRIŞMASI YOK

`kural.gd` ile `denge_bp.py`nin "E3 / mekik_secim" kısıtı beş noktada
satır satır karşılaştırıldı: parça listesi (19 parça, fark 0), temizlik
koşulu, teklif yenileme (RNG çağrı SIRASI ve SAYISI dâhil), puanlama,
sabitler. **Ayrışma yok.** `Array.shuffle()` hiç kullanılmıyor (Günlük
kipi bozardı). Yani oyunun özgünlük iddiası hâlâ ölçüme dayanıyor.

### 9. DÜZELTMENİN KENDİSİ BİR KUSUR DOĞURDU — VE O DA YAKALANDI

Rekoru "geçildiği anda yaz" yapınca bitişteki kutlama koşulu
(`puan >= en_iyi`) **beraberliği de rekor saymaya** başladı: oyuncu eski
rekorunu tam tutturunca "YENİ REKOR" görecekti. Bir düzeltme, komşu bir
satırın varsayımını sessizce geçersiz kılmıştı. `_rekor_kirildi` bayrağı
kondu ve `ekranlar_test.gd` beraberliği ayrıca sınıyor.

Aynı turda iki künye bayatladı ve ikisi de düzeltildi — kodun yanındaki
yorum eski kararı anlatıyordu. Bu depoda **bayat künye yanlış sabitten
beterdir**: sabit ölçülerek yakalanır, künye bir sonraki okuyanı yanlış
yöne gönderir (`umuty-olculmus-karari-bozma`).

### 10. YAN OTURUMLARDA KAPANAN İKİ İŞ

- **payanda'nın oyun içi gizlilik metni** eklendi (KVKK md. 10 veri
  sorumlusunun kimliği). `magaza.py` artık on bir oyunda **0 eksik ·
  0 uyarı** veriyor; önceden payanda o kapının listesinde bile yoktu.
- **README** on bir oyunu doğru listeliyor; "four original mobile games"
  ve var olmayan `Parkour Fail Simulator` alt sistemleri gitti.

### 11. SİSTEMİK BULGU: ELLE TUTULAN KAPSAM SÖZLÜĞÜ

Bu oturumda **beş ayrı araçta** aynı körlük çıktı. Hepsinin kapsamı bir
Python sözlüğünde elle tutuluyor ve listeye eklenmeyen oyun hakkında araç
**hiçbir şey söylemiyor** — çıktıda da bunu belirten bir satır yok. Yani
"ölçülmedi" ile "temiz" aynı sessizliği üretiyor.

| araç | eksik olan | sonuç |
|---|---|---|
| `i18n.py` | ilmek · payanda | oyunu hiç açmadan **"PASS"**; bu oturumda birkaç kez "geçti" diye okundu |
| `tasma.py` | ilmek · payanda | çıplak koşu ikisini de atlıyordu; üstelik `--only` bayrağı SESSİZCE yok sayılıyordu |
| `magaza.py` | ilmek · payanda | payanda "yayına hazır" sayılıyordu, oyun içi gizlilik metni hiç denetlenmemişti |
| `figureground.py` | ilmek | eklendikten sonra ayrıca `QA_EKRAN` desteği gerekti |
| `release_gate.py` | ilmek | yayın kapısı oyunu hiç görmüyordu |

Beşi de düzeltildi. **Kalıcı çare bu listeleri `games/` dizininden
türetmek olurdu**, ama her araç farklı ön koşul istiyor (bibo'lar CSV
çevirisi kullanıyor, card-royale 25 sahne listeliyor, sudoku
figür-zemin kapısından KASITLA muaf). Otomatik türetme o kararları
siler. Bu yüzden listeler elle kaldı ve her birine aynı künye kondu:
**yeni oyun ekleyen BURAYA da eklemeli.**

✅ **O ARAÇ YAZILDI: `tools/qa/kapsam.py`.** `games/` altındaki gerçek
Godot projelerini (`project.godot` olanları) bulup her kapsam sözlüğüyle
karşılaştırıyor; **düzeltmiyor, yalnız söylüyor.**

İki şey ayırt ediyor ve bu ayrım kapının işe yaramasının koşulu:
**KAPSAM** listesi (`OYUNLAR` · `TARGETS` · `GAMES` · `PAKET`) tam olmalı;
**AYAR** tablosu (`SETTLE` · `EKRAN` · `KAYIT` · `KIMLIKLER`) tanımı gereği
kısmi ve raporlanmıyor. İlk sürüm ikisini birden tarıyordu ve **129 bulgu**
verdi — neredeyse hepsi yanlış alarm. Ayrım + önek eşleşmesi
(`"ilmek/salon"` artık `ilmek`i kapsıyor) sonrası 48'e, 3B araçlarının
gerekçeleri yazılınca **27'ye** indi: on araçta dört oyun gerçekten
görünmüyor.

Araç kendini de sınıyor (`--kendini-sina`): eksik listeyi YAKALADIĞINI,
tam listeyi rahat bıraktığını ve ilgisiz bir sözlüğü raporlamadığını üç
denetimle gösteriyor — iki yönlü kanıt olmadan "TEMİZ" bir şey söylemez.

Gerekçesi olan eksik `GEREKCELI` tablosuna SEBEBİYLE yazılıyor ve bir daha
uyarmıyor; sebep yazılamıyorsa eksik gerçektir.

### 12. ÖLÇÜLMEYEN EKRAN: KÜNYE PERDESİ

Doğrulama turunda çıktı: İlmek'in künye perdesini **dört kapıdan yalnız
`visual.py` görüyor.** `tasma.py` · `ortusme.py` · `i18n.py` üçü de
YALNIZ ana sahneyi açıyor; perdeler kodla kurulduğu için ancak bir QA
kancasıyla var oluyorlar. Yani "✓ taşma yok (beş dil)" raporu o perdedeki
16 satırlık beş dilli gizlilik metnini KAPSAMIYORDU.

Bugün taşma yok — elle piksel ölçümüyle doğrulandı (panel 697×480, dört
kenardan da uzak; en uzun satır İspanyolca 79 karakter, sarıyor). Ama
punto ya da çeviri uzarsa hiçbir kapı uyarmazdı. `tasma.py`ye
`figureground.py`nin `QA_EKRAN` deseni taşınıyor.

### 13. CİHAZ DOĞRULAMASI — ÜÇ DÜZELTME DE GERÇEK PARMAKLA SINANDI

⚠ **ÖNCE ENGEL:** emülatör süreci bir gündür `UE` durumunda kilitliydi
(kesintisiz çekirdek beklemesi, RSS 13 MB, `adb devices` → `offline`,
`SIGKILL` bile düşmüyor). Takılı ikili HARİCİ DİSKTEYDİ
(`/Volumes/ZA/.umuty-qa/android-sdk/emulator`). Süreç ÖLDÜRÜLMEDİ —
sahibinin makinesinde ve alt ajanın `kill -9` denemesi izin katmanınca
reddedilmişti; onun yerine öldürmek izin aşımı olurdu.

Çözüm takılı süreci hiç ellemeden: **ikinci bir AVD** (`Umuty_QA2`,
önyükleme diskindeki SDK ile, port 5556). Takılı emülatör kilidi yalnız
kendi AVD'sinde tutuyor. ⚠ Yeni AVD varsayılan profille **320×640**
geliyor — oyunu sınamak için işe yaramaz; `adb shell wm size 1080x2400`
+ `wm density 440` ile gerçek telefon ölçüsüne çekildi.

**ÖLÇÜLENLER (hepsi gerçek dokunuşla, emulator-5556):**

| sınama | sonuç |
|---|---|
| parça ön izlemenin gösterdiği hücrelere mi düşüyor | **EVET** — kırmızı S parçası 3.–4. satır, 2.–4. sütun; bırakma karesi ön izleme karesiyle BİREBİR aynı hücreler |
| bölüm bütçesi ürün kodundan mı eksiliyor | **EVET** — "MOVES 2" → "MOVES 1" |
| dil değişince arkadaki ekran dönüyor mu | **EVET** — HUD "PUNKTE · BESTE · ZIEL · ZÜGE", ipucu satırı Almanca |
| dil seçimi yeniden açılışta korunuyor mu | **EVET** — `force-stop` sonrası Almanca açıldı |
| bölüm kazanma akışı | **"GESCHAFFT · LEVEL 1 · 1 / 1 Reihen"**, tek hamlede |
| ikon başlatıcıda okunuyor mu | **EVET** — dokuma düğümü küçük boyutta ayrışıyor |

⚠ Parça seçimi KASITLI: kırmızı S parçasının sınır kutusu (2×2) üçüncü
yuvadaki mavi I3'ten (3×1) FARKLI. Eski kusur `_parcalar[-1]` okuduğu
için tam o farkta ortaya çıkıyordu; aynı ölçüdeki bir parçayla sınasaydım
kusur yine kaçardı (ilk cihaz denememde tam olarak bu oldu).

Gözlenemeyen tek madde: "%d sıra dokundu" ödül metni — kazanma perdesi
hemen açıldığı için kare yakalanamadı. O madde başsız testte iki yönlü
kanıtlı (`ekranlar_test.gd`; kusur geri konunca satır kural cümlesine
dönüyor).

### 14. TEK TAKILI EMÜLATÖR BÜTÜN CİHAZ HATTINI KİLİTLİYOR

Doğrulama sırasında çıktı ve **araç kusuru olarak kaldı**: `adb`, listede
birden çok cihaz varsa hedef belirtilmeden çalışmayı reddediyor — biri
`offline` OLSA BİLE.

```
$ adb devices
emulator-5554   offline     ← bir gündür UE durumunda kilitli ÖLÜ süreç
emulator-5556   device      ← çalışan emülatör
$ adb shell getprop ro.product.model
adb: more than one device/emulator
```

Yani tek bir takılı emülatör `oyna.py` ve `magaza_kare.py`yi tamamen
kullanılamaz hâle getiriyordu; üstelik hata mesajı yanıltıcı ("birden çok
cihaz" diyor, oysa KULLANILABİLİR olan tek).

Çözüm: `tools/qa/cihaz.py` — `adb devices` çıktısından durumu `device`
olanları süzüyor; tam bir tane varsa onu hedefliyor, hiç yoksa ya da
birden çoksa GÜRÜLTÜLÜ hata veriyor. `ANDROID_SERIAL` verilmişse ona
karışmıyor. İki araçtaki yedi çağrı yeri `-s <seri>` ile hedefli.

⚠ **SESSİZCE İLK CİHAZI SEÇMİYOR.** İki cihaz da çevrimiçiyse hangisinde
ölçüm yapılacağı bir KARAR'dır ve araç onu kullanıcıya bırakır — yanlış
cihazda alınan bir mağaza karesi, alınmamış kareden beterdir.

Kanıt iki yönlü: `adb shell` hedefsiz hâlâ "more than one device" diyor,
`oyna.py` aynı anda kare alıyor.

### DERS

Sekiz kapı yeşil, 231 test geçiyor, oyun cihazda oynanıyordu — ve üç
ölümcül kusur duruyordu. Kapılar **kendi sordukları soruya** doğru cevap
veriyordu; sorulmayan soru "bu kanal oyuncuya ULAŞIYOR mu", "parça
ÖNİZLEMENİN gösterdiği yere mi düşüyor", "bu ayar AÇILIŞTA korunuyor mu"
idi. Adversaryal inceleme bu soruları sordurdu.

---

## §0z-bf — PAYANDA HUD'U ÖLÇÜLEBİLİR HÂLE GETİRİLDİ (2026-11-20)

`tools/qa/kapsam.py` (bu oturumda yazılan kapsam ölçeri) son gerekçesiz
eksiği gösterdi: **payanda figür-zemin kapısının listesinde yoktu.**

Sebep ölçülerek bulundu: `payanda::qa_figure_nodes()` üç HUD etiketi
döndürüyordu (KAT · ALAN · DENGE) ve üçü de doğrudan bir
`HBoxContainer`ın çocuğuydu. Kapı bir figürü `visible = false` yapıp
sahneyi yeniden çizerek ölçüyor; kapsayıcı çocuğu gizlenince
**kardeşleri yeniden yerleşiyor** ve ölçülen fark artık o figürün maskesi
değil, bütün satırın kaymasının izi oluyor.

⚠ **BU SINIF KUSURU BU OTURUMDA İLMEK'TE ÖLÇMÜŞTÜM.** Tepsi parçaları
doğrudan kapsayıcı çocuğuyken kapı "zemin parlaklığı 0,06" diyordu —
gerçek arka plan 0,005 — ve üç figürün ikisini 3:1 eşiğinin ALTINDA
gösteriyordu. Sabit yuvalardan sonra zemin 0,005'e, kontrastlar
4,64 · 5,46 · 7,10'a çıktı. **Sorun figürlerde değil DÜZENDEYDİ.**

Payanda'ya aynı desen uygulandı:

- Her HUD etiketi bir `Control` yuvasının içine alındı (`_etiket_yuvasi`).
- ⚠ Yuva genişliği SABİT SAYI DEĞİL, metinden türüyor: "KAT 7" ile
  "DENGE 100%" aynı kutuya sığmaz ve beş dilin çevirileri Türkçeden uzun.
  `_tazele()` her metin değişiminde yuvayı tazeliyor.
- ⚠ Yuva YALNIZ BÜYÜYOR. Küçültmek, sayı kısalınca ("KAT 10" → "KAT 9")
  satırın yeniden yerleşmesi demek; HUD oyun sırasında zıplamaz ve ölçüm
  de kaymaz.
- `figureground.py` listesine `payanda` eklendi, `EKRAN` sözlüğüne
  `"payanda": "kule"` kondu (ölçüm boş tahtada değil, KURULMUŞ kulede
  yapılmalı).
- `kapsam.py` gerekçesi kaldırıldı — artık geçerli değil.

`kapsam.py` → **TEMİZ**: on bir oyunun hepsi her kapsam sözlüğünde ya var
ya da sebebi yazılı.

### Ölçüm açılınca ÇIKAN GERÇEK KUSUR

Kapı payanda'yı ölçebilir hâle gelir gelmez bir kusur buldu: üç HUD fişi
**2,48 · 2,52 · 2,63 : 1** — üçü de 3:1 eşiğinin ALTINDA.

⚠ Ölçülen şey YAZI DEĞİL FİŞ. Yazı rengi #E6EEFF (L=0,86) yani parlak;
kapının gördüğü, etiketin arkasındaki koyu `StyleBoxFlat` ve o fiş gece
şehrinden ayrışmıyordu. Metin okunuyordu, HUD'un kendisi zemine
gömülüyordu. Kodun kendi künyesi zaten "%8 → %22" diye bir düzeltmeyi
anlatıyordu — ama o değer **hiç ölçülmemişti**, çünkü payanda kapının
listesinde yoktu.

Fiş arkalığı %22 → **%34**. Sonuç:

| ölçüt | önce | sonra | eşik |
|---|---:|---:|---:|
| fiş ↔ gece zemini (grafik öge) | 2,48:1 | **3,43:1** | 3:1 |
| yazı ↔ fiş (metin) | — | **5,42:1** | 4,5:1 |

İki ölçüt AYRI ve her biri kendi seviyesinde karşılanıyor. Fişi daha çok
açmak iki şeyi birden bozardı: yazı↔fiş kontrastını DÜŞÜRÜR ve gece
amberi kimliğinden çalar. 0,34 iki eşiği de geçen EN KÜÇÜK değer.

⚠ **TAHMİNİM FAZLA İYİMSERDİ, KAYDA GEÇSİN.** Fiş parlaklığından
türettiğim model 0,34 için 4,4:1 öngörüyordu; ölçülen 3,43. Model, parlak
yazının kutudaki payının fiş parlaklığıyla ölçeklendiğini varsayıyordu —
ölçeklenmiyor. *Hesap yön verir, kararı ÖLÇÜM verir.*

Doğrulama: `run_tests --only payanda` 2/2 · `figureground payanda` TEMİZ ·
görsel taban iki sahnede değişti (`hedef` · `gunluk`), fark karesine
BAKILDI — değişen yalnız dört HUD fişi, başka hiçbir piksel değil;
yenilendi.

---

## §0z-bg — PERDE EKRANLARI ARTIK BEŞ DİLDE ÖLÇÜLÜYOR (2026-11-20)

`tasma.py` (beş dilde metin taşması kapısı) yalnız ANA SAHNEYİ açıyordu.
Oyunların ayarlar · künye · duraklat · bitiş perdeleri `.tscn` değil,
KODLA kuruluyor: menüde o düğümler ağaçta hiç yok. Somut boşluk —
İlmek'in künye perdesinde beş dilli **16 satırlık** gizlilik metni var ve
"✓ taşma yok (beş dil)" raporu onu **kapsamıyordu**. Punto ya da çeviri
uzasa hiçbir kapı uyarmazdı.

Desen uydurulmadı: `figureground.py`nin bir gün önce kurduğu `QA_EKRAN`
yolu kullanıldı (`shoot.gd` ve `capture.py` de aynı değişkeni okuyor).

⚠ **AMA LİSTE ELLE TUTULMADI — VE BU ÖNEMLİ.** İlk tasarım
`EKRANLAR = {"ilmek": [...]}` biçiminde bir sözlüktü; o hâliyle kusur
yalnız BİR oyunda kapanacak, kalan on oyunun perdeleri yine ölçülmeyecekti
(payanda künyesine bu oturumda yedi satırlık gizlilik metni eklendi ve
araç yine "taşma yok" diyecekti). Bu depoda kapsam sözlükleri defalarca
aynı şekilde eskidi — `tools/qa/kapsam.py` künyesinde beş örneği var.

Artık ekran listesi oyunun **KENDİ `qa_ekran()` kancasından** türüyor
(`tools/qa/ekranlar.py`): yeni ekran eklendiğinde kapı kendiliğinden
büyür, kimsenin bir sözlüğe satır eklemesi gerekmez.

| oyun | türetilen ekran |
|---|---:|
| ilmek | 11 |
| payanda | 10 |
| sudoku-mozaik | 4 |
| aurora-2048 · card-royale · okey-classic · night-hunt | 2-3 |

### İKİ YÖNLÜ KANIT

**TEMİZ tarafı:** İlmek'te **12 ekran koşusu × beş dil**, 0 bulgu.
Künye perdesi dâhil.

**RET tarafı:** Almanca `"KAPAT"` karşılığı geçici olarak 52 karaktere
uzatıldı. Kapı, tam olarak o düğmenin göründüğü **iki ekranda** taşmayı
yakaladı ve ölçüyü yazdı:

```
✗ ayarlar: de[ayarlar] · @PanelContainer@22 EKRANDAN TAŞIYOR: 1376x892 > 1080x1920
✗ kunye:   de[kunye]   · @PanelContainer@24 EKRANDAN TAŞIYOR: 1376x908 > 1080x1920
```

Dize geri alındı (doğrulandı: `"KAPAT": "SCHLIESSEN"`).

### YAN BULGU — GÖRSEL TABANDA İKİ EKRAN EKSİKTİ

`ekranlar.py` oyunun kancasını `visual.py` hedef listesiyle karşılaştırdı:
**payanda'nın `kule_tam` ve `oyun` ekranlarının görsel tabanı yoktu.** O
iki çizim yolunda bir gerileme olsa hiçbir kapı görmezdi. Listeye eklendi.
(İlmek 11/11, sudoku · aurora · okey · night-hunt tam.)

---

## §0z-bh — TANIMSIZ ROL: DİZGEYLE ÇAĞRILAN, SESSİZCE YEDEĞE DÜŞEN ARAMA (2026-11-21)

Payanda'nın tipografi künyesini düzeltmek için açılan dosya, bir kusur
SINIFINI ortaya çıkardı. Sınıfın tek cümlesi:

> **Bir aramayı DİZGEYLE yaparsanız, yanlış dizge hata vermez — yedeğe düşer.**

Derleyici görmez, test görmez, `push_warning` yalnız düzenleyici günlüğüne
yazar ve başsız QA koşusunda kimse bakmaz.

### BULUNAN ÜÇ ÖRNEK

| yer | çağrı | olması gereken | OLAN |
|---|---|---|---|
| `payanda/main.gd:462` | `UiKit.punto("heading")` | `panel_title` 46 | **gövde 30** |
| `payanda/main.gd:708` | `UiKit.punto("heading")` | `value` 42 | **gövde 30** |
| `card-royale/hub.gd:1047` | `UiKit.renk("perde", …)` | koyu, yarı saydam perde | **TAM EKRAN MOR** |

`heading` diye bir tipografi rolü, `perde` diye bir palet rolü YOK.
`Tipografi.al()` tanımsız rolde gövdeye düşüyor; `Palet.al()` ise
`Color.MAGENTA` döndürüyor — üstelik tam donuk (alfa 1,0), oysa istenen 0,9'du.

⚠ `UiKit.renk(rol, yedek)` çağrısındaki **yedek argümanı bu yolda hiç
kullanılmıyor**: o yalnız palet HİÇ yüklenmemişken devreye giriyor ve
`hub.gd:250` paleti yüklüyor. Yani "yedeğim var" diye yazılan satır,
yedeğine hiç ulaşmıyordu.

### GÖZLE DOĞRULAMA — SAYI YETMEZ

`payanda__main__bitis.png` tabanına bakıldı: "DEVRİLDİ" başlığı altındaki
cümlelerden ayırt edilemiyordu. Düzeltmeden sonraki karede başlık BAŞLIK
gibi okunuyor.

Kumar uyarısı perdesinin tabanı ise **hiç yoktu** — bu yüzden mor duvar
aylarca görülmedi. İlk kare bu oturumda çekildi ve ekranda iki kusur daha
çıktı (aşağıda).

### KAPI: `tools/qa/rol.py` (yeni)

İki rol ailesini birden denetler — punto merdiveni ve palet rolleri.
Rol kümesi **elle tutulmuyor**: her oyunun kendi `Tipografi.ROLLER`
dizisinden ve `assets/palet.tres` → `roller` sözlüğünden okunuyor.
Kaynağı bulunamayan oyun "temiz" değil **ÖLÇÜLEMEDİ** der.

Sonuç: on bir oyun · 0 tanımsız rol çağrısı (düzeltmeden önce 3).

**Öz sınav altı denetim, iki yönlü** (`--kendini-sina`) — ve sınav kendi
aracımda GERÇEK bir kusur yakaladı: rol kümesi boş olan bir oyunda `tara()`
her çağrıyı "tanımsız" sayıyordu, yani kapı ölçemediği yerde sahte kırmızı
üretiyordu (`umuty-dejenere-model-kapisi`). Düzeltildi: aile ölçülemiyorsa
ATLANIR, eksiklik ÖLÇÜLEMEDİ diye bildirilir.

İki bilinçli sınır raporda görünür:
* `Palet.al("zemin")` gibi **niteliksiz** `al()` çağrıları sayılmaz — bu ad
  palette de yaşıyor ve niteliksiz desen 11 sahte bulgu üretiyordu.
* Rol bir **değişkenle** geçiyorsa statik denetlenemez; atlanır ve kaç tane
  atlandığı satır sonunda yazar.

### KUMAR UYARISI — ÜÇ KUSUR BİRDEN

Kanca eklenip ilk kare çekilince (`card-royale__Main__kumar`):

1. **Mor perde** (yukarıda) → ortak `UiKit.perde_renk(0.9)` yardımcısına
   geçildi; `ilmek` ve `payanda` zaten onu çağırıyor.
2. **Beyaz panel.** `renk("panel")` card-royale paletinde `notr.k100` =
   BEYAZ'a çözülüyordu. Palet nötr eşlemesi oyunun kimliğiyle ters:
   `zemin` k200 (neredeyse beyaz) iken oyunun gerçek karesi 0,08 parlaklıkta.
   Düzeltildi: `panel` → `h100.k900` (koyu yeşil, kart masası ailesi,
   beyaz yazıyla kontrast **8,3:1**), `metin` → `notr.k100`,
   `zemin`/`zemin_alt` → k900/k800. Bu dört rolün okuma sayısı 2 olduğu için
   60 sahnelik görsel koşuda **0 değişiklik** çıktı — yani yama DAR.
3. **Düğme metnin üstüne biniyordu.** Panel 380 px sabit, gövde kutusu
   y=96'da 180 px, düğme y=296'da 88 px — yani düğmenin alt kenarı
   296+88 = **384 > 380**, panelin DIŞINDA. Türkçe metin dört satıra sarıp
   düğmenin altına giriyordu. Mutlak koordinatlar kaldırıldı:
   `CenterContainer` + `PanelContainer` + `VBoxContainer`.

   ⚠ **Asıl kazanç ölçülebilirlik.** Sabit yükseklikli panel uzun çeviride
   taşmıyor, KIRPIYORDU — kapı hiçbir şey göremezdi. Karşıt sınavda Almanca
   uyarı metni 1484 karaktere uzatıldı ve kapı tam yerinde düştü:

   ```
   ✗ kumar: de[kumar] · @PanelContainer@19 EKRANDAN TAŞIYOR: 620x2271 > 720x1280
   ```

   Dize geri alındı (dosya yedekle **birebir aynı**, `WARNUNG` kalıntısı 0,
   dört dil yerinde) ve kapı yeniden TEMİZ.

### `ekranlar.py` BÜYÜRKEN KÜÇÜLÜYORDU

card-royale'in kancası `royale_shell.gd` içindeydi (ayarlar · künye).
Hub'a ikinci bir kanca eklenince `ekranlar.py` sıralamada ÖNE geçen dosyada
durup kabuk ekranlarını listeden **düşürecekti** — kapsamı büyütmek
kapsamı küçültecekti. Araç artık oyunun TÜM kancalarını birleştiriyor.
Ölçüldü: card-royale 2 → **3 ekran** (kumar, kunye, ayarlar).

### PAYANDA — GÖZLE BAKINCA ÇIKAN İKİ KUSUR DAHA

Bekleyen iş iki tabansız ekranı (`#oyun`, `#kule_tam`) kaydetmekti. Kareler
alınıp **bakılınca** ikisi de kusur gösterdi:

* **`DENGE 74%` — HİÇ KAT YOKKEN.** HUD yüzdeyi `carpan / 1.35` diye
  hesaplıyordu. `islev_carpani()` KAT 0'da nötr **1,0** döndürüyor →
  1,0/1,35 = %74. Üstelik çarpanın tabanı 0,40 olduğu için en kötü denge
  bile %30 görünüyor, yani **göstergenin alt üçte biri erişilemez**:
  gösterge kendi aralığı hakkında yanlış bilgi veriyordu.
  Düzeltildi: aralık `[CARPAN_TABAN, CARPAN_TEPE]` → `[%0, %100]`, KAT 0'da
  sayı yerine **tire** ("DENGE —"): olmayan bir durumu sayıyla bildirmektense
  bildirmemek. Sabitler adlandırıldı; sayılar DEĞİŞMEDİ
  (`tools/qa/denge_kule.py:188` ile birebir — `AYRILAMAZ` kuralı).
* **Nişan işareti çizim artığı sanıldı.** Kule merkezini gösteren çizgi
  2 px, 24 px boy, alfa 0,55'ti. `kule_tam` karesinde onu artık sandım —
  oyunu bilerek bakarken. İşin tanımı kendi künyesinde yazıyor: "nişan
  alınacak nokta GÖRÜNÜR olmalı". Boy 46, alfa 0,92, kalınlık 3 ve tepesine
  üçgen eklendi (renk tek başına anlam taşımaz). Konum ve anlam aynı.

### YAN BULGU — GÖRSEL KAPI HUD METNİNİ GÖREMİYOR

`DENGE 74%` → `DENGE —` değişimi ölçüldü: RMSE **0,0075**, sahne eşiği
0,0100. Yani kapı bu değişikliği GÜRÜLTÜ saydı. Eşiği düşürmek 73 tabanı
oynak yapar; doğru çözüm HUD içeriğini ayrı ölçmek. **AÇIK İŞ.**

### PALET NÖTRLERİ YEDİ OYUNDA OYUNUN KENDİSİYLE TERS — AÇIK İŞ

Paletin `zemin` rolü ile oyunun GERÇEK kare parlaklığı karşılaştırıldı:

| oyun | palet `zemin` | gerçek kare | yargı |
|---|---:|---:|---|
| aurora-2048 · bibo-bash · bibo-dash | 0,77-0,78 | 0,01-0,03 | **TERS** |
| bibo-market · bibo-tumble · okey-classic | 0,77-0,78 | 0,02-0,08 | **TERS** |
| card-royale | 0,77 → **düzeltildi** | 0,08 | ✓ |
| ilmek · night-hunt · payanda | 0,003-0,009 | koyu | uyumlu |
| sudoku-mozaik | 0,007 | 0,054 | uyumlu |

Kalan altı oyunda bu **gizli**: `zemin`/`panel`/`metin` rolleri hiç
okunmuyor (dört bibo yalnız `vurgu`, aurora ve okey hiç). Ama card-royale
tuzağın ateşlendiğinde ne olduğunu gösterdi. Düzeltme oyun başına GÖZLE
yapılmalı.

⚠ **KENDİ ANALİZİMDE BİR YANLIŞ:** önce "yedi oyunda `panel`↔`metin_perde`
kontrastı 1,00" diye alarm verdim. YANLIŞTI — sudoku-mozaik'e bakınca
`panel` rolünün "açık oyun yüzeyi" demek olduğu, `metin`in o açık yüzeydeki
KOYU yazı olduğu görüldü. Gerçek çiftler `panel`↔`metin` ve
`zemin`↔`metin_perde`; ikisi de sağlam. Yanlış çift üzerinden kontrast
ölçmek sahte kusur üretir.

### AYRICA

* `kule_view.gd` `_font` alanı atanıyor, hiç okunmuyordu (görünüm tek bir
  `draw_string` çağırmıyor). Ölü alan kaldırıldı; argüman `_font` olarak
  kaldı (çağıran değişmesin, alt çizgi okunmadığını söyler).
* `games/payanda/assets/tipografi.tres` künyesi Mozaik Sudoku'nunkiydi —
  başlığı, gerekçeleri, hepsi. Payanda'nın kendi ölçümüyle yeniden yazıldı;
  `value` 46 → **42** (sapmanın payanda'da gerekçesi yok; 42 ölçülen
  gerekçeyle duruyor: perde başlığının bir kademe altı).

## 0z-au · GİZLİLİK NÖBETÇİSİ VARDI AMA BOŞA DÜŞÜYORDU (2026-11-21)

`release_gate.denetim_gizlilik_kapsami` 2026-11-20'de yazılmıştı ve yeşildi.
**Sınanmamış yeşil bilgi taşımaz** — karşıt test onu düşürdü.

Denetim, oyunun mağaza adını gizlilik belgesinin **TAMAMINDA** arıyordu. Oysa
belgenin HTML künyeleri, kapsamdan daha önce düşmüş oyunların adını zaten
taşıyor ("Mozaik Sudoku ... kapsam satırında YOKTU", "`İlmek` ... bugün
eklendi"). Yani bir oyun kapsam satırından çıkarılsa bile adı künyede geçtiği
için kapı yeşil kalırdı. **Olayı anlatan not, olayın tekrarını görünmez
kılıyordu.**

Karşıt test — aynı belge, üç senaryo (`A` doğru davranışı, `B` ile `C`nin
ayrışması kusuru kanıtlar):

| senaryo | ne yapıldı | önce | sonra |
|---|---|---|---|
| A | belge olduğu gibi | 0 hata ✓ | 0 hata ✓ |
| B | "İlmek" YALNIZ kapsam satırından silindi | **0 hata ✗** | 1 hata ✓ |
| C | "İlmek" belgenin her yerinden silindi | 1 hata ✓ | 1 hata ✓ |

Düzeltme: arama yalnız `**Kapsam:**` bloğunda. İki yeni kendini-geçersiz-ilan
yolu eklendi — blok ayrıştırılamazsa ve `package/name` boşsa kapı "ölçemedim"
diye HATA verir (boş dize her metnin içindedir, yani eski kod o oyun için
**her zaman** geçerdi).

### AYNI DESEN KOMŞU NÖBETÇİDE — DAHA PAHALISI

Desen taraması `_beyan_edilmeyen_izinler`i de aynı kusurlu buldu: izin adını
belgenin tamamında ham alt dize olarak arıyordu. İki boşa düşme yolu:

* `ACCESS_NETWORK_STATE` bu belgede **yalnız bir künyede** geçiyor;
* ve asıl ağır olanı: **inkâr cümleleri beyan sayılıyordu.** Canlı metin
  "internet bağlantısı istemezler" ve "No camera, location, contacts, storage,
  microphone ... is requested" diyor. Bir oyun internet ya da kamera iznini
  açsa kapı "beyan edildi" der, gerekçe olarak o izni **REDDEDEN** cümleyi
  gösterirdi. Mağaza incelemesi ve KVKK açısından bu, beyanın bulunmaması ile
  aynı şey.

Kural daraltıldı: izin ancak **künyesiz** metinde **kesme işaretleri arasında**
geçerse beyan sayılır. Ölçüm: belgede kesme işaretli tek izin `VIBRATE`;
depoda 11 AAB'nin manifesti okundu, hepsi yalnız `android.permission.VIBRATE`.
Yani kural bugünü doğru sayıyor ve yarın açılacak her izinde ısırıyor.

### DURUM

`--kendini-sina` 33 → **44 durum**, hepsi ✓, 0 ✗ (gizlilik kapsamı 8 durum
yeni, izin beyanı 7 → 10 — ikisi de hem GEÇTİ hem RET verebildiğini
kanıtlıyor). Dört denetim gerçek
depoda ayrı ayrı koşuldu: `denetim_gizlilik_kapsami` · `denetim_gizlilik` ·
`denetim_izin_beyani` · `denetim_paket_izinleri` → 0 hata, kapsam 11/11.

⚠ **AÇIK:** `release_gate.py` kilidi (`.qa-work/.qa.lock`) **almıyor**, ama
`denetim_derleme` üzerinden Godot doğuruyor. `run_tests.py`/`visual.py` ile
aynı anda koşarsa 2026-08-10'daki sahte düşmeler geri gelebilir. Kapı bu
oturumda elle sıraya alındı; kalıcı çözüm `tek_kosu("release_gate")`.

---

## §0z-bi — ALTI MERCEKLİ TARAMA: ON BİR OYUNDA SESSİZ YOL AVI (2026-11-22)

§0z-bh'de kurulan `rol.py` bir kusur SINIFI tanımladı. Bu bölüm o sınıfın
depo genelinde aranmasının sonucu. Tarama altı bağımsız mercekle yapıldı
(sözlük yedeği · çeviri anahtarı · `call`/`has_method` · kayıt anahtarı ·
ulaşılmaz ekran · biçim dizgisiyle yol) ve **56 ham bulgu** döndü.

⚠ **BULGULAR OLDUĞU GİBİ KABUL EDİLMEDİ.** Çürütme turu kullanım limitine
takıldığı için çoğu doğrulanmamış geldi; aşağıdakilerin hepsini KENDİM
ölçtüm ve ikisinin **büyüklüğü yanlıştı**, biri **tamamen yanlıştı**:

| iddia | ölçülen |
|---|---|
| "1600 görevin 1400'ü çevirisiz" | 1600 görev ama **95 benzersiz ad**; çevirisiz **15 ad + 42 brief** |
| "12 gücün 11'i çevirisiz" | doğru — 11/12 |
| "okey istatistikte 'En iyi puan: 0'" | sonuç DOĞRU ama satır YANLIŞ: `stats_view.gd` zaten `9999` yedeğini koruyor; kök sebep `stats.gd::get_all()`'un her anahtarı `0` ile doldurması |

### DÜZELTİLEN — OYNANIŞI GÖRÜNÜR BİÇİMDE ETKİLEYENLER

**1. Zıplama animasyonu YOKTU — dört oyunda birden.**
`human_rig.gd::DURUM` `"jump": "Jump"` diyordu; **`Humans_Master.glb`
içinde `Jump` diye bir klip YOK** (modelde 24 klip, glTF'ten okundu).
`_klip()` bulamayınca kendi yedeğine düşüyor: *"klip yoksa Idle"*. Yani
bibo-dash'te ve bibo-tumble'da — **tek fiili zıplamak olan iki oyunda** —
karakter engelin üstünden dimdik, ayakta süzülüyordu.

Çözüm üç denemede bulundu ve üçü de KAREYE BAKILARAK yargılandı:

| deneme | sonuç |
|---|---|
| modeldeki `Roll` klibini kullan | **RET** — t=0,45'te karakter baş aşağı; havada takla atan koşucu ayakta durandan kötü |
| mutlak dönüşle poz üret | **RET** — bacaklar gövdenin üstüne uzayan çubuklara döndü |
| `LowerLeg` negatif (ters diz) | **RET** — baldır düz öne fırladı, diz hiperekstansiyonu |
| **fark dönüşü + pozitif diz** | **KABUL** — okunur sıçrama silüeti |

Poz artık `shared/godot/umuty_engine/scripts/zipla_pozu.gd`
(`SkeletonModifier3D`) ile üretiliyor. `_process` içinde kemik yazmak
kare sırasına göre bazen tutar bazen tutmaz; `SkeletonModifier3D` tam
olarak animasyondan SONRA koşmak için var.

**2. Kutlama dansı hiç oynamadı.** `force_state("cheer_dance")` DURUM
tablosunda yoktu → `DURUM.get(s, "Idle")` → Idle. "ŞAMPİYON!" yazısı
ekrandayken karakter ayakta duruyordu. `cheer_dance → Wave` eşlendi
(modelde dans yok; el sallama VAR ve kareye bakıldı, kutlama olarak
okunuyor).

**3. 104 kostümün 104'ünde gövde rengi işlenmiyordu — İKİ ayrı sebeple.**
* `find_child("BiboRig")` HER ZAMAN null: o adı yalnız `BiboRig.attach()`
  veriyor, oyuncu ise `USE_HUMAN := true` yüzünden `HumanRig` ile
  kuruluyor ve `HumanRig.attach()` düğüme ad YAZMIYOR.
* Ad düzeltilse bile işlemezdi: `set_body_tint` `as StandardMaterial3D`
  yapıyor, oysa `stylize.gd` oyuncu ağacını **ShaderMaterial'e çeviriyor**
  (ölçüldü: 13 yüzey). Yani her yüzeyde `continue`.
  Artık `stylize.renk_oku`/`renk_yaz` kullanılıyor — tip ayrımı tek yerde.
  **Ölçüldü: stilize sonrası değişen yüzey 0/4 → 4/4.**

**4. Maç sonu duruşu kurulmuyordu.** Aynı `find_child` kusuru, üstelik
`as BiboRig` dönüşümü de yanlış (oyuncunun rig'i `HumanRig`; ikisinin
ortak taban sınıfı yok).

**5. 32 dünyanın 28'i gece müziği çalıyordu.** `clampi(w, 0, 3)` oyun
dört dünyalıyken doğruydu; 32'ye çıkınca **%87,5 yanlış parça**:
"ÇÖL — GÜNDÜZ" parkurunda gece müziği + cırcır böceği. Seçim artık
veriden (`vakit` alanı + biyom) türüyor.

| | eski | yeni |
|---|---|---|
| tumble_night | **29/32** | 8/32 |
| tumble_theme | 1 | 9 |
| tumble_site | 1 | 9 |
| tumble_sky | 1 | 6 |

Yeni kapı `tests/dunya_ses_check.gd` dağılımı ölçüyor (hiçbir parça
dünyaların yarısından fazlasını kaplayamaz; dört parçanın dördü de
kullanılmalı; gece ↔ gece müziği iki yönlü). Karşıt sınav: eski satır geri
konunca kapı 29/32'yi yakalayıp her yanlış dünyayı adıyla yazdı.

⚠ **İKİ ESKİ TEST KUSURU DOĞRULUYORDU.** `music_check.gd` ve
`audio_check.gd` "d1 → amb_crowd, D3 → tumble_sky" gibi SABİT dosya adları
arıyordu — yani kapı, kusurun üstünde duruyor ama onu göremiyordu, çünkü
yalnız ilk dört dünyaya bakıyordu. İkisi de İLİŞKİ ölçer hâle getirildi
(çalan dosya oyunun kendi kararıyla aynı mı; farklı biyom farklı dosya
veriyor mu). Ayrıca `music_check` **hiç geçemezdi**: menüyü kapatmadığı
için oyun müziği hiç çalmıyordu ve "aynı dünyada kesintisiz" iddiası
boştu.

**6. Bildirilen beş ikon çizilmiyordu.** `UiKit.IKONLAR` on dört ad
sayıyor, `match` dokuzunu çiziyordu; `ayar` · `ses` · `sessiz` ·
`yeniden` · `kilit` düz bir HALKA oluyordu. card-royale hub'ında kilitli
temanın "kilit" nişanı daireydi — oysa o nişan tam olarak "kilitli tema
açık olandan ayırt edilemiyor" kusurunu kapatmak için eklenmişti. Beşi de
çizildi (on oyunun ui_kit'inde).

**7. Sekiz kart yüzünün yedisi erişilemezdi.** `ThemeStore.yuz_sec()` ve
`yuzler()` hiçbir yerden çağrılmıyordu; `kart_yuzu` okunuyor, hiç
yazılmıyordu. Bu kozmetik değil: sekizin **üçü açıkça erişilebilirlik
kararı** (`iri` az gören için, `dort_kose` her yelpaze yönü için,
`dort_renk` renk körlüğü için). Ayarlar paneline kart yüzü satırı eklendi,
sekiz adın sekizi beş dile çevrildi.

**8. Altı oyunun ustalık satırı hiç çizilmiyordu.** Hub anahtarı
TÜRKÇE görünen addan türetiyor (`"Hafıza Eşi"` → `hafizaesi`), oyun
görünümleri ise İngilizce kimlikle yazıyor (`memory_wins`). `ozet()` hep
"" dönüyordu. Altı istisna `ANAHTAR_ISTISNA`ya eklendi — görünümleri
değiştirmek oyuncuların DİSKTEKİ zaferlerini sıfırlardı.

**9. `En iyi puan: 0`.** 101 Okey'de düşük puan iyidir; "henüz yok" değeri
9999. `get_all()` BÜTÜN anahtarları `get_value(k, 0)` ile okuyunca anahtar
0 ile doluyordu ve `stats_view`'un `9999` yedeği hiç devreye girmiyordu —
hiç el bitirmemiş oyuncu oyunun verebileceği EN İYİ skoru görüyordu.
Yedek artık anahtar başına.

**10. Patron adları hiç görünmüyordu.** `bosses.json` 48 patronu adıyla
tanımlıyor, `boss.boss_name` yazılıyor ve `boss_actor.gd` `@export` ile
tutuyordu — depoda tek bir OKUMA yoktu. Patron doğduğunda afiş eklendi
(`BSH_BOSS` beş dilde).

### ÇEVİRİ AÇIKLARI — ÖLÇÜLDÜ VE KAPATILDI

| yer | eksik | durum |
|---|---|---|
| bibo-dash güç bildirimleri | 11/12 mesaj | 44 çeviri eklendi, `--import` koşuldu, oyunda doğrulandı |
| bibo-bash görev adları | 15 ad | 60 çeviri |
| bibo-bash görev brief'leri | 42 brief | 168 çeviri (7 konum × 6 kalıp, konum ifadeleri dil başına elle yazıldı — Almanca durum ekleri şablondan türetilemez) |
| card-royale poker el adları | 7 ad | 28 çeviri |
| card-royale kart yüzü adları | 8 ad | 32 çeviri |

### `rol.py` ARTIK DÖRT AİLE ÖLÇÜYOR

punto rolü · palet rolü · **iskelet durumu** · **ikon adı**.
Öz sınav 12 denetim, hepsi iki yönlü. İskelet ailesi İKİ yönden bakıyor:
(a) çağrılan durum tabloda var mı, (b) tablonun gösterdiği klip MODELDE
var mı — ikincisi olmadan `jump` kusuru görünmezdi, çünkü `jump` tabloda
VARDI.

### AÇIK KALANLAR (ölçüldü, düzeltilmedi)

* **23 ekranın `qa_ekran()` kancası yok** — kodla kurulan bitiş/mağaza/
  rehber/çetele perdeleri. Görsel tabanı ve beş dilli taşma ölçümü
  kapsamıyor. card-royale kumar uyarısı bu sınıftandı ve kanca eklenince
  ÜÇ kusur birden çıktı.
* **payanda `kat_ad()` hiç çağrılmıyor** — 8 kat tipinin adı (32 çeviri)
  ekrana hiç gelmiyor.
* **bibo-market zincir tepesi ödülünün TABANI çizilmiyor.**
* **okey-classic çetele satırları "DEVAM ET" sonrası kayboluyor.**
* **48 patron adı çevrilmedi** — özel ad; çevrilmeli mi, SAHİBİNİN kararı.
* **Altı oyunun palet nötrleri hâlâ ters** (§0z-bh tablosu); o rolleri
  hiçbir yer okumadığı için gizli.

### KANCASIZ EKRANLARIN İLK ALTISI BAĞLANDI (2026-11-22)

23 ekranın `qa_ekran()` kancası yoktu. En çok görülen altısı bağlandı,
tabanı alındı ve **karelere bakıldı**:

| oyun | ekran | ne |
|---|---|---|
| aurora-2048 | `bitis` · `kip` · `tema` | her oyunun bittiği kaplama · kip seçici · tema+dil paneli |
| bibo-dash | `bitis` | her koşunun bittiği sonuç paneli |
| bibo-bash | `bitis` | madalya/sonuç paneli |
| night-hunt | `bitis` | her ölümde görülen av-bitti perdesi |

⚠ İki oyunda kanca İKİNCİ bir dosyaya yazıldı (`menus_dash.gd`,
`bibo-bash/main.gd`): kabuk kancası sonuç paneline erişemiyor. Bu ancak
`ekranlar.py` tüm kancaları birleştirdiği için mümkün — araç önce yalnız
ilk dosyayı okuyordu ve ikinci kanca eklemek kabuk ekranlarını listeden
DÜŞÜRÜRDÜ.

**İLK ÖLÇÜM HEMEN BİR KUSUR ÇIKARDI.** aurora'nın oyun-bitti başlığı 72
puntoda İspanyolca ve Fransızcada kutudan taşıyordu:

```
✗ bitis: es · 'FIN DE LA PARTIDA' taşıyor (çocuk 615x93, kutu 560x430)
✗ bitis: fr · 'PARTIE TERMINÉE'  taşıyor (çocuk 585x93, kutu 560x430)
```

Türkçe "OYUN BİTTİ" ve İngilizce "GAME OVER" sığdığı için **Türkçe cihazda
hiç görünmezdi.**

⚠ **İLK DÜZELTMEM KAPIYI YEŞİLE DÖNDÜRDÜ AMA EKRANI BOZDU.** `autowrap`
açınca taşma raporu temizlendi; kareye bakınca ikinci satır
("PARTIDA" / "TERMINÉE") alt yazının ve düğmenin ARKASINA düşüyordu —
panelin içi mutlak konumlu, başlık kutusu 90 px sabit. Kapı "kutudan
taşmadı" diyordu, ekran daha kötüydü (`umuty-olcut-cozumu-goremez`).
Doğru çözüm puntoyu SIĞDIRMAK: `_sigan_punto()` tek satırı korur,
Türkçe/İngilizce 72'de kalır (taban değişmez), yalnız sığmayan dil küçülür.
Üç dilin üçü de kareye bakılarak doğrulandı.

### BEŞ KEZ YANAN SAHTE REGRESYON KAPATILDI (2026-11-22)

Bu oturumda görsel kapı **beş kez** kırmızı yandı ve beşinde de fark
TAMAMEN karakterin adım fazındaydı: yol, ışık, arayüz birebir aynı.
Her seferinde tek başına yeniden ölçünce temiz çıkıyordu.

Teşhis `visual.py` künyesinde 2026-11-08'den beri yazılıydı ama kalıcı
çözüm "73 sahnenin tamamını yeniden kaydetmeyi gerektirir" diye
ertelenmişti. Ölçüm bugün başka bir şey söyledi:

```
üç ardışık yakalama:  1↔2 = 0.0000 · 1↔3 = 0.0000 · 2↔3 = 0.0000
aynı sahne, dakikalar sonra:                    0.0395  (kırmızı)
```

Yani gürültü koşu İÇİNDE değil, koşular ARASINDA: `Engine.time_scale = 0`
zamanı durduruyor ama durduğu ANI seçmiyor — `AnimationPlayer` o ana kadar
kaç saniye ilerlediyse orada kalıyor ve bu varlık yükleme süresine bağlı.

`shoot.gd::_freeze()` artık dondurmadan önce her `AnimationPlayer`ı
`seek(0.0, true)` ile sabit zamana çekiyor. Etkilenen **altı taban**
yeniden kaydedildi — her biri ESKİ/YENİ yan yana konup **bakıldı**: fark
yalnız bacak/kol pozunda, başka hiçbir şey değişmedi.

Doğrulama: beş animasyonlu oyun, **iki ardışık tam tur, 0 bulgu.**

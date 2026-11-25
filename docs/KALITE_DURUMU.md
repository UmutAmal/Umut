# Kalite durumu — sekiz oyun, kapı kapı

> Ölçüm tarihi **2026-10-01**. Her sayı bu depodaki araçlarla, bu tarihte
> yeniden ölçüldü; eski kayıtlardan kopyalanmadı. Ölçüm aracının kendisi
> hatalıysa o da aşağıda yazıyor.
>
> Karşılaştırma ölçütü `docs/STUDYO_STANDARDI.md`. Bu belge "ne kadar
> yakınız" sorusunun cevabıdır, bir iş listesi değil — iş listesi
> `KALAN_ISLER.md`.

---

## 0. ÖNCE BİR ÖLÇÜM DÜZELTMESİ — bu tablo öncekilerden farklı

`perf.gd` 12. karede oyuncuyu `Vector3(0, 2, 0)`'a ışınlıyordu. Gerekçe
makuldü (kamera sabit kalsın ki koşular karşılaştırılabilir olsun) ama
ışınlanan yer **dünya merkeziydi** — oyuncunun bulunmadığı, şehrin en yoğun
noktası. Aynı koşuda iki nokta ölçüldü:

| ölçüm noktası | çizim | üçgen |
|---|---|---|
| oyuncunun doğduğu yer (−28,0 · 1,7 · −19,0) | **461** | **278.134** |
| dünya merkezi (0 · 2 · 0) | 740 | 411.583 |

Bütçe, oyuncunun GÖRDÜĞÜNÜ ölçmek zorundadır. Ölçüm noktası doğum yerine
çekildi (hem temsili hem belirlenimci). **Sonuç: üçgen bütçesi beş 3B oyunun
beşinde de geçiyor** — eskiden bibo-bash "411 bin, aşıyor" diye kayıtlıydı,
gerçekte 294 bin.

---

## 1. SERT BÜTÇELER (§5)

### 1.1 Çizim · üçgen · kare süresi

| oyun | çizim (≤200) | üçgen (≤300k) | kare (≤16,67 ms) |
|---|---|---|---|
| night-hunt | 283 ✗ | 12.706 ✓ | **8,3 ✓** |
| bibo-tumble | 309 ✗ | 89.918 ✓ | 20,5 ✗ |
| bibo-market | 398 ✗ | 151.647 ✓ | 16,8 ✗ |
| bibo-bash | 503 ✗ | 294.150 ✓ | **14,5 ✓** |
| bibo-dash | 574 ✗ | 159.852 ✓ | 20,8 ✗ |

**Çizim çağrısı beş oyunda da aşılıyor** ve bu tek gerçek mühendislik borcu.
`cizim.py` güvenli kazancın yalnız **4 çağrı** olduğunu söylüyor: kümelerin
hepsi ışık alıyor ve bu motor yapılandırmasında ışık listesi nesne başına,
yani birleştirmek aydınlatmayı değiştirir (ölçüldü: bibo-market'te çizim
498→404 ama okunurluk 5/16 → 16/16). Ucuz çözüm yok; sahne karmaşıklığı
azaltılmalı.

Kare süresi üç oyunda aşılıyor — ama bu MASAÜSTÜ ölçümü. Gerçek telefonda
ne verdiği bilinmiyor (bkz. §4).

### 1.2 Ölçeni olmayan bütçeler

| bütçe | durum |
|---|---|
| bellek ≤1 GB (düşük) / ≤2 GB (orta) | **ÖLÇEN YOK** — `perf.gd` belleğe hiç bakmıyor |
| kahraman karakter 1.500–5.000 üçgen | **ÖLÇEN YOK** — varlık denetimi yazılmadı |
| çökmesiz oturum ≥%99,5 | **CİHAZ KOŞUSU YOK** |

### 1.3 Geçen bütçeler

- **Kırmızı-yeşil kuralı:** `renk.py` → tek başına renge dayanan koşullu
  bilgi bulunamadı. **PASS.**
- **Dokunma hedefi ≥88:** `UiKit.TOUCH_MIN` ile zorlanıyor, taşma testleri
  var (okey, tumble, ve bugün eklenen bibo-bash sonuç paneli).

---

## 1.4 CİHAZ GERÇEĞİ — İLK KEZ ÖLÇÜLDÜ (2026-10-02)

Bilgisayar erişimi açılınca Android emülatörü (Pixel API 36, **Android 16**)
kuruldu, bibo-market APK'sı dışa aktarılıp (102 MB hata ayıklama) yüklendi ve
gerçekten koşturuldu. Oyun kendi günlüğünü bastı: *"stilize yüzey: 118 malzeme
· board ready — items=16 day=1 customers=3"*.

| ölçüm | sonuç | bütçe | durum |
|---|---|---|---|
| **bellek (PSS)** | **244 MB** (RSS 340 MB) | ≤1 GB | **✓ rahat geçiyor** |
| ortanca kare | **16 ms (~62 FPS)** | ≤16,67 ms | **✓** |
| %90 yüzdelik | 19 ms | — | — |
| %99 yüzdelik | 27 ms | — | — |
| ≥33 ms takılma | **%0,56** | — | düşük |
| SurfaceFlinger janky kare | **0** | — | **✓** |
| düşen kare | **0** / 2385 | — | **✓** |
| çökme / ANR | **0** (3 dk 48 sn kesintisiz) | — | **✓** |

**Bu, daha önce ölçeni olmayan iki bütçeyi kapatıyor:** bellek ve çökmesiz
oturum. Masaüstünde 16,8 ms veren bibo-market cihazda 16 ms ortanca ile
koşuyor.

> **UYARI — bu emülatör, gerçek telefon değil.** GPU, M2 üstünde bir OpenGL
> çeviricisi; GPU'ya bağlı sayılar (özellikle 398 çizim çağrısının bedeli)
> gerçek düşük seviye bir Android telefonda DAHA KÖTÜ olur. Bellek, çökme ve
> mantık davranışı makul biçimde taşınır; kare süresi taşınmaz. Gerçek cihaz
> koşusu hâlâ gerekli — ama artık "hiç ölçülmedi" değil.

---

## 1.5 DONMA KAPISI — YENİ (2026-10-02)

Derleme temiz, testler yeşil, oyun açılıyor olabilir ve ekranda hiçbir şey
olmuyor olabilir. Bu oturumda üç biçimi ölçüldü ve **hiçbirini mevcut kapılar
görmedi**: night-hunt dalga 2'de kilitleniyordu, bibo-bash duraklı açılıyordu,
okey-classic hiç tur ilerletmiyordu. Üçü de çöküş değil **sessiz duruş**.

`tools/qa/donma.py` dört bağımsız işarete bakar: ağaç duraklı mı · fizik
ilerliyor mu · sahne değişiyor mu · çizim sürüyor mu. Kapının kendisi de
donamaz: her oyun 120 sn sert duvar saatiyle koşar, aşarsa "YANIT YOK".

**Sekiz oyunun sekizi de PASS** (fizik ilerlemesi +435 … +3564).

**★ Kapının kendi yanlış alarmı yakalandı:** ilk sürüm `--headless` koşuyordu
ve sekiz oyun da "ekran boş" verdi — başsız modda çizim zaten olmaz, o ölçüt
orada TANIMSIZ. Pencereli koşuya alındı. **Karşı sınandı:** menü geçişi
kapatılınca bibo-bash "ağaç ölçüm boyunca DURAKLI" diye yakalanıyor,
okey-classic doğru şekilde temiz kalıyor.

---

## 2. SES YÜKSEKLİĞİ — 1.404 dosyanın 522'si bütçe dışı

| oyun | bütçe dışı |
|---|---|
| okey-classic | **162** |
| bibo-market | 101 |
| bibo-bash | 99 |
| card-royale | 76 |
| aurora-2048 | 48 |
| bibo-tumble | 15 |
| bibo-dash | 14 |
| night-hunt | 7 |

Hedefler: sfx −15±2 · jingle −12±2 · müzik −16±2 · ambiyans −22±2 ·
tepe ≤−1 dBTP. Kalanların çoğu **kısık** yönde (−17…−22 LUFS arası UI
sesleri). Bu bir normalleştirme turu daha demek; ölçüm ve normalleştirici
hazır (`ses_olcum.py`, `ses_normalize.py`) ve ikisi de bu oturumda ffmpeg
`ebur128` ile doğrulandı.

---

## 3. OKUNURLUK (figür/zemin ≥3:1)

| oyun | eşik altı | ortanca | en düşük |
|---|---|---|---|
| **card-royale** | **0** | 6,69 | 6,26 |
| bibo-market | 1/16 | 3,72 | 2,83 |
| night-hunt | 2/5 | 3,51 | 2,05 |
| bibo-tumble | 2/3 | 1,07 | 1,06 |
| aurora-2048 | 4/16 | 3,52 | 2,03 |
| okey-classic | 7/22 | 3,29 | 1,00 |
| bibo-dash | 25/41 | 2,48 | 1,05 |
| bibo-bash | 42/65 | 2,33 | 1,04 |

**Uyarı — bibo-tumble sayısı güvenilir değil.** Aynı dosyalarla ayrı
koşular 0/3, 2/4 ve 2/3 verdi. Sebep hareketli kamera: `SETTLE` kare
sayısıyla dondurulurken oyuncu her koşuda biraz farklı yerde oluyor ve
HANGİ figürlerin kadrajda olduğu değişiyor. O oyunda tek koşu durum beyanı
değildir.

**bibo-bash ve bibo-dash'te sorun palet değil AYDINLATMA.** Araç bunu kendisi
söylüyor: ışık çarpanı figürler arasında 0,10×–1,87× arasında, yani 18 kat.
Meydan gölgede bile 0,52× alıyor (yatay yüzey, gök ışığını görür);
prop'ların DİKEY yüzlerine güneş de dolgu da gelmiyor. İkinci bir yönlü
dolgu denendi: okunurluk 43/65 → 41/64 ama **çizim 740'a fırladı** — geri
alındı. Bedelsiz kaldıraç (kenar ışığı) uygulandı, 1 figür kazandırdı.

---

## 4. EĞLENCE KAPISI (§2) — 8 oyunun 5'inde var

| oyun | araç | durum |
|---|---|---|
| bibo-market | `denge.py` | 8 ölçüt + karar yayılımı · **AÇIK** |
| night-hunt | `denge_nh.py` | baskınlık 2,17× → **1,12×** · kilitlenme 3/3 → **0/5** |
| okey-classic | `ladder_test.gd` | beraberlik %33 → **%14,1** · Zor/Normal %65,9 → %80,4 |
| bibo-tumble | `denge_tb.py` | yayılım %8,4 · **dar geçiyor** |
| bibo-bash | `denge_bb.py` | kontrol botu en iyinin %73'ü · **sınırda** |
| **bibo-dash** | — | **YOK** |
| **card-royale** | — | **YOK** |
| **aurora-2048** | — | **YOK** |

İki uyarı: bibo-tumble'da politikalar arası fark (97) politika içi gürültüden
(70) yalnız biraz büyük. bibo-bash'te oynamayan kontrol botu hâlâ en iyinin
%73'ünü alıyor (eşik %75) — para sömürüsü kapandı ama skor tam ayırt etmiyor.

---

## 5. AŞAMA KAPILARI (§B1) — en büyük boşluk burada

| kapı | durum |
|---|---|
| Konsept (1 sayfa) | yazılı değil |
| **GDD** | **8 oyunun 2'sinde**: bibo-market (`GDD.md`), night-hunt (`DESIGN.md`) |
| Prototip + eğlence kapısı | 5/8 (yukarı) |
| **İzlenen oynatma testi** | **HİÇ YAPILMADI** |
| Dikey dilim + kalite kapısı | kısmi |
| Alpha / Beta / sertifikasyon | başlanmadı |

**İzlenen oynatma testi standardın §2.2'si ve tek başıma kapatamam.**
Sözleşme şunu diyor: sahibi oynar, sorular ÖNCEDEN yazılır, ben izlerim ve
oyuncunun NEYİ ANLAMADIĞINI not ederim. Ölçüm bunun yerine geçmez — bu
oturumda ölçümün üç kez ekranla çeliştiği görüldü (afişi ölçmek, HUD'u
ölçmek, dünya merkezini ölçmek).

---

## 6. GEÇEN KAPILAR

- **Testler:** **207/207** (bibo-bash 19/19 — bugün eklenen sonuç paneli taşma bekçisi dahil)
- **Görsel regresyon:** 64/64 sahne
- **Yüzey modeli tutarlılığı** (`malzeme.py`): 5 3B oyunda da **PASS**
- **Yerelleştirme** (`i18n.py`): beş dilde sızıntı **0**
- **Derleme:** sekiz oyunda da **TEMİZ**

---

## 7. ÖZET — ne kadar yakınız

**Yakın olduğumuz yer:** doğruluk ve ölçüm altyapısı. Testler, görsel
regresyon, yerelleştirme, yüzey tutarlılığı, renk erişilebilirliği ve üçgen
bütçesi geçiyor. Bu oturumda sekiz ayrı "sessiz kusur" bulundu ve kapatıldı
(stilize geçişinin yarısı, ölü stil puanı, ölü salon yüzeyleri, kombo
çarpanının skoru boğması, derin el değerlendirmesinin eğimini kaybetmesi…).

**Uzak olduğumuz yer, üç başlık:**

1. **Çizim çağrısı.** Beş 3B oyunda da aşılıyor, ucuz kazanç yok, sahne
   karmaşıklığı işi gerekiyor.
2. **Cihaz gerçeği.** Çökmesiz oturum, telefonda kare süresi ve bellek —
   hiçbiri ölçülmedi. Masaüstündeki sayılar sevkiyat kararı için yeterli
   değil.
3. **İnsan yargısı.** İzlenen oynatma testi hiç yapılmadı ve altı oyunun
   tasarım belgesi yok. Ölçüm, "eğlenceli mi" sorusunu DESTEKLER, cevaplamaz.

**Bir de 522 ses dosyası** bütçe dışı — bu düz iş, aracı hazır.

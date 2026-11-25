# R3 — Okey/blok rakipleri + girdi enjeksiyonu laboratuvar notu

Tarih: 2026-11-25 · Cihaz: `Rakip_QA` (android-36 google_apis_playstore arm64-v8a, 1080×2400 @420dpi)
Kaynak: apkpure XAPK → `adb install-multiple` · Araçlar: `tools/rakip/olcum.py`, `tools/rakip/surukle.py`

> Her sayı bir araç çıktısından gelir. Ölçülemeyenler "ölçülemedi" olarak yazılıdır.

## Kurulum sonuçları

| Rakip | Paket | ABI | Kurulum | Soğuk açılış |
|---|---|---|---|---|
| Rummikub (The Original) | `com.rummikubfree` | arm64-v8a | kuruldu, oynandı | **687 ms** |
| Block Bash (Woodoku Blast) | `com.tripledot.blockbash` | arm64-v8a | kuruldu, açıldı | **620 ms** |
| 101 Okey Plus | `net.peakgames.Yuzbir` | arm64-v8a | kuruldu, açıldı | **1597 ms** |
| Okey Extra | `com.digitoygames.okeyextra` | **armeabi-v7a** | kurulamadı (`INSTALL_FAILED_NO_MATCHING_ABIS`) | — |
| Block Blast | `com.block.juggle` | **armeabi-v7a** | kurulamadı (aynı neden) | — |
| Woodoku | `com.tripledot.woodoku` | **armeabi-v7a** | kurulamadı (aynı neden) | — |

Emülatör arm64-v8a olduğu için yalnız armeabi-v7a paket sunan üç rakip kurulamadı. Aynı türden arm64 paketli alternatifler seçildi (1010!, Block Bash).

## Girdi enjeksiyonu — laboratuvarın en önemli bulgusu

Bu turda üç ayrı yöntem denendi ve **hangisinin neyi başardığı** ölçüldü:

| Yöntem | Dokunma | Kaydırma (swipe) | Sürükle-bırak (drag & drop) |
|---|---|---|---|
| `adb shell input tap` | **çalışıyor** | — | — |
| `adb shell input swipe` | — | **çalışıyor** (2048'de skor 0→20) | **bırakma kayboluyor** (hayalet önizleme kalıcı kalıyor) |
| `adb shell input motionevent DOWN/MOVE/UP` | çalışıyor | çalışıyor | bırakma kabul edilmiyor |
| `adb shell sendevent /dev/input/event1` | — | — | **SELinux engelliyor**: `u:r:shell:s0` yazamıyor (`Permission denied`) |
| `adb emu event send` (emülatör konsolu) | çalışıyor | çalışıyor | **bir kez kabul edildi**, sonra tekrarlanmadı; ayrıca olayları **stylus** olarak işaretliyor |

Sonuç: **Unity tabanlı oyunlarda sürükle-bırak, bu emülatörde güvenilir biçimde sürülemiyor.** 1010!, Block Bash ve Rummikub'da parça/taş bırakma gerçekleşmedi; hayalet önizleme doğru hücreye geldi ama bırakma olayı işlenmedi.

Yan bulgu: `adb emu event send` ile gönderilen dokunmalar **stylus** olarak yorumlanıyor ve Android'in "Try out your stylus" el yazısı paneli açılıyor. Bu panel metin girişini kilitliyor. Çözüm: `settings put secure stylus_handwriting_enabled 0` (uygulandı, doğrulandı).

Bu bulgu `tools/rakip/surukle.py` olarak kalıcılaştırıldı ve başına neden-sonuç notu yazıldı.

## Rummikub — ölçümler

| Ölçüm | Değer |
|---|---|
| Soğuk açılış | 687 ms |
| Kare hızı | ölçülemedi (`dumpsys gfxinfo framestats` boş — Unity/Vulkan) |
| Ekran | yatay 2400×1080 |
| Sol oyuncu sütunu | %15.0 |
| Üst ipucu kutusu | %6.0 |
| Sağ zamanlayıcı sütunu | %10.0 |
| Alt raf | %22.0 |
| Orta masa | %47.0 |

### Kontrast — 9/9 AA geçti

| Çift | Oran | Sonuç |
|---|---|---|
| Oyuncu adı / koyu lacivert pill | 6.59 | geçti |
| Taş sayısı 8 / pill | 17.86 | geçti |
| Zamanlayıcı 789 / beyaz kart | 15.44 | geçti |
| İpucu kutusu metni | 18.92 | geçti |
| SKIP TUTORIAL | 13.89 | geçti |
| Para sayacı 48 | 8.49 | geçti |
| Taş 12 (mavi) / taş zemini | 7.59 | geçti |
| Taş 5 (mavi) / taş zemini | 7.16 | geçti |
| Taş 4 (turuncu) / taş zemini | 6.77 | geçti |

**Bu turda ölçülen en erişilebilir rakip.** Sudoku.com 2/6, 2048 4/5, 1010! 2/3 AA altındaydı; Rummikub 0/9.

### Oynanış akışı (gözlenen)
1. Dil seçimi (ENGLISH) sol altta
2. `Please enter your player's name` — min 3 karakter
3. Sistem stylus paneli (kapatıldı)
4. Tahta: 4 oyuncu (Carlos, !Deidre!, natasha, Umuth) + taş sayıları + yıldız dereceleri
5. Sağ sütunda iki zamanlayıcı (789 tur / 777 toplam), altta `+` ve para sayacı
6. Alt rafta 14 taş: `12,5,4,12,6,7,12,11,5,7 / 2,8,8,9`
7. Eğitim: `The object of the game: To clear your rack of tiles` → `Wait for your turn` → `Arrange your tiles by runs`

### Tur akışı (ölçüldü)
- Carlos `7-8-9` kırmızı + `2` mavi oynadı → taş sayısı **14 → 8**
- Deidre ve natasha taş çekti → **14 → 15**
- Para sayacı **50 → 48** (iki tur geçince 2 azaldı)
- Sıra Umuth'a geçti, ipucu `Arrange your tiles by runs`

## Block Bash — ölçümler

| Ölçüm | Değer |
|---|---|
| Soğuk açılış | 620 ms |
| Kare hızı | 4 kare, %100 jank — **örneklem çok küçük, anlamsız** |
| Tahta | 8×8, 1032×1038 px, hücre 129×129 px |
| Üst HUD | %26.8 |
| Tahta | %43.3 |
| Alt parça alanı | %29.9 |

- Eğitim doğrudan tahta üzerinde: `Place the block in the gap and see what happens!`
- Hayalet önizleme sarı çerçeve ile hedef hücreleri işaretliyor — doğru hücrede önizleme oluştu
- Bırakma kabul edilmedi → skor/satır temizleme ölçülemedi
- Bir kez konsol ile bırakma kabul edildi, parça hedef satırın **bir altına** yerleşti (+1 satır kayma), sonra tekrarlanmadı

## 1010! — ölçümler (R1'de kuruldu, bu tur tamamlandı)

| Ölçüm | Değer |
|---|---|
| Soğuk açılış | 389 ms |
| Kare hızı | 1512 kare, %8.60 jank, p50 20 ms, p95 34 ms |
| Tahta | 10×10, 990×795 px, hücre 99×79.5 px (kare değil) |
| Üst / tahta / alt | %25.2 / %33.1 / %41.7 |
| Kontrast | skor 2.13, kupa 1.58 — ikisi de AA altı |

## 101 Okey Plus — durum

- Kuruldu, soğuk açılış **1597 ms** (ölçülen en yavaş rakip)
- Kare hızı: 2 kare — force-stop sonrası ölçüm, anlamsız
- Oyun içi ölçüm **yapılmadı**: bir sonraki turda açılıp oynanacak

## Bizimle kıyas

| Eksen | Rakip en iyi | Rakip en kötü | Bizim |
|---|---|---|---|
| Kontrast (AA altı çift) | 0/9 (Rummikub) | 4/5 (2048) | 0/103 (`kontrast.py`) |
| Soğuk açılış | 389 ms (1010!) | 1597 ms (101 Okey Plus) | **ölçülmedi** |
| Kare hızı (emülatör) | %3.28 jank (2048) | %17.9 (Sudoku.com) | **ölçülmedi** |
| HUD kaplama (tahta) | %43.8 (Sudoku.com) | %33.1 (1010!) | **ölçülmedi** (`hud.py` yok) |
| Animasyon eğrisi | ölçülmedi | ölçülmedi | 99 tween, 93 eased, 6 linear |
| Müzik döngüsü | ölçülmedi | ölçülmedi | 70 parça, 0 eşik aşımı |

Üç eksende rakip ölçüldü, biz ölçmüyoruz: **soğuk açılış, kare hızı, HUD kaplama**. Faz 0.1 (`hud.py`) ve `perf.py` bunları kapatacak.

## Sıradaki

1. 101 Okey Plus oyun içi ölçümü (açılış 1597 ms ölçüldü, oynanış bekliyor)
2. `hud.py` — 11 oyunumuz için HUD kaplama tablosu (Faz 0.1)
3. `perf.py` ile kendi oyunlarımızda kare hızı (Faz 0.1)
4. Sürükle-bırak ölçümü için fiziksel cihaz ya da `scrcpy` ile gerçek dokunma köprüsü

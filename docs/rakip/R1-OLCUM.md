# R1 — Rakip teardown laboratuvarı: kurulum ve ilk ölçümler

Tarih: 2026-11-25 · Cihaz: `Rakip_QA` (android-36 google_apis_playstore arm64-v8a, 1080×2400 @420dpi)
Kaynak: apkpure XAPK → `adb install-multiple` · Ölçüm aracı: `tools/rakip/olcum.py` + `adb`/`ffmpeg`

> Bu belgedeki her sayı bir araç çıktısından gelir. Ölçülemeyenler "ölçülemedi" olarak yazılıdır.
> Kare hızı değerleri **emülatör** değeridir; gerçek cihaz performansı değildir.

## Laboratuvar durumu

| Bileşen | Durum |
|---|---|
| Play Store sistem imajı | kuruldu (`system-images;android-36;google_apis_playstore;arm64-v8a`) |
| AVD | `Rakip_QA`, disk `/Volumes/ZA/.umuty-avd` (936 MB), 1080×2400 @420dpi, snapshot kapalı |
| Emülatör | `emulator-5556`, önyükleme 36.6 sn, `sys.boot_completed=1`, SDK 36 |
| Google hesabı | **yok** (`dumpsys account` → 0 hesap) — Play Store kurulumu bu yüzden kullanılmadı |
| Kurulum yolu | apkpure XAPK + `adb install-multiple` (hesap gerekmiyor) |
| Ölçüm aracı | `tools/rakip/olcum.py` (soğuk açılış, gfxinfo, screenrecord, kontakt sayfası, haptik) |

## Kurulan rakipler

| Rakip | Paket | Sürüm | ABI | Durum |
|---|---|---|---|---|
| Sudoku.com | `com.easybrain.sudoku.android` | 71101002 | arm64-v8a | kuruldu, oynandı |
| 2048 (Original) | `com.androbaby.original2048` | — | arm64-v8a | kuruldu, oynandı |
| 1010! Block Puzzle | `com.gramgames.tenten` | — | arm64-v8a | kuruldu, açıldı |
| Block Blast | `com.block.juggle` | — | **yalnız armeabi-v7a** | kurulamadı: `INSTALL_FAILED_NO_MATCHING_ABIS` |
| Woodoku | `com.tripledot.woodoku` | — | **yalnız armeabi-v7a** | kurulmadı (aynı neden) |
| Block Bash | `com.tripledot.blockbash` | — | arm64-v8a | indirildi, kurulmadı (sırada) |

Block Blast ve Woodoku yerine 1010! seçildi: aynı tür (blok istifleme), arm64 paketli.

## Ölçüm tablosu

| Ölçüm | Sudoku.com | 2048 | 1010! |
|---|---|---|---|
| Kare (toplam) | 56 | 1371 | 1512 |
| Janky kare | 10 (%17.9) | 45 (%3.28) | 130 (%8.60) |
| p50 | 25 ms | 25 ms | 20 ms |
| p90 | 40 ms | 34 ms | 29 ms |
| p95 | 46 ms | 40 ms | 34 ms |
| p99 | 53 ms | — | — |
| Üst HUD payı | %19.2 | %32.1 | %25.2 |
| Tahta payı | %43.8 | %40.4 | %33.1 |
| Alt HUD/reklam payı | %37.0 | %12.5 | %41.7 |
| Tahta ölçüsü | 1050×1050 (9×9) | 970×970 (4×4) | 990×795 (10×10) |
| En düşük metin kontrastı | 2.05 (Notes rozeti) | 1.39 (SCORE etiketi) | 1.58 (kupa 0) |
| AA altı çift sayısı | 2 / 6 | 4 / 5 | 2 / 3 |
| İlk oturumda reklam | yok (teklif modali var) | banner (menü + oyun) | banner (tutorial sırasında) |
| Açılıştan oyuna katman | 3 (onay, sistem balonu, kıdem sorusu) | 1 (menü) | 3 (Play Games, onay, tutorial) |

## Rakip başına bulgular

### Sudoku.com
- Tahta ekranın %43.8'i; alt bar (sayı pedi + araçlar) %37.
- Üst bar ikonları 23 dp — 48 dp dokunma eşiğinin altında.
- `Difficulty` / `Score` / `Mistakes` etiketleri **3.93** kontrast (AA eşiği 4.5).
- `Notes OFF` rozeti **2.05**.
- Zorluk kilitleri kıdem bazlı: 2 medium → Hard, 4 hard → Expert, 10 expert → Master, 14 master → Extreme.
- Oynanış: 2 doğru hamle → `2/43`, skor **85**, hata `0/3` → hamle başına ~42.5 puan.
- Yanlış hücreye yazınca balon ipucu: `Can't fill in a pre-filled cell` + hücreye ok.

### 2048 (Original)
- Tahta %40.4, üst blok %32.1 — üst blok tahtadan büyük.
- `SCORE` etiketi **1.39**, `SCORE` değeri **2.03**, `8` karesindeki beyaz rakam **1.72**, `4` karesi **3.83**.
- Banner reklam hem menüde hem oyunda, ekranın %12.5'i.
- Boyut seçimi (4×4 / 5×5 / 6×6 / 8×8) tek ekranda **canlı önizleme tahtalarıyla** — güçlü fikir.
- Oynanış: 8 kaydırma → skor 0 → **20**.

### 1010! Block Puzzle
- Tahta %33.1, alt boşluk %41.7 — ekranın üçte biri boş.
- Skor **2.13**, kupa **1.58** — beyaz zeminde neredeyse okunmuyor.
- Eğitim (tutorial) sırasında bile banner reklam; kreatif kendini yeniledi.
- Play Games girişi çıkıyor ama geri tuşuyla geçilebiliyor.
- 10×10 ızgara hücreleri 99×79.5 px — kare değil.
- Parça bırakma `adb input swipe` ve `input draganddrop` ile gerçekleşmedi; hayalet önizleme doğru hücreye geldi ama bırakma kabul edilmedi → **ölçülemedi**.

## Bizim oyunlarla kıyas (ölçülmüş eksenler)

| Eksen | Rakip en iyi | Bizim durum | Kaynak |
|---|---|---|---|
| En düşük metin kontrastı | 1.39 (2048) | `kontrast.py` 103 çift AA temiz | `tools/qa/kontrast.py` |
| Animasyon eğrisi | ölçülmedi (kare farkı analizi R2'de) | 99 tween, 93 eased, 6 linear | `tools/qa/hareket_egrisi.py` |
| Müzik döngüsü | ölçülmedi | 70 parça, 0 eşik aşımı | `tools/qa/muzik_dongusu.py` |
| HUD kaplama | %33.1–43.8 tahta | **ölçülmedi** — `hud.py` yok | — |
| Kare hızı | %3.28 jank (2048, emülatör) | **ölçülmedi** — `perf.py` var, koşulmadı | — |

İki eksende rakip bizden kötü (kontrast), iki eksende biz ölçmüyoruz (HUD, kare hızı). Faz 0.1 (`hud.py`) bu boşluğu kapatıyor.

## Sıradaki

1. Block Bash kurulumu + ölçümü (arm64, indirildi).
2. `olcum.py` soğuk açılış ayrıştırması düzeltilecek (`cmd package resolve-activity --brief`).
3. R3: okey rakipleri (101 Okey Plus, Okey Extra, Rummikub).
4. Faz 0.1: `hud.py` — 11 oyunumuz için HUD kaplama tablosu.

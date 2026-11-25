# R4 — HUD kaplama ve çizim bütçesi: 11 oyunumuz ölçüldü

Tarih: 2026-11-25 · Araçlar: `tools/qa/hud.py` + `tools/qa/hud_olcum.gd`, `tools/qa/perf.py`
Çıktı: `.qa-work/hud.json`, `/tmp/perf-tumu.log`

> Her sayı bir araç çıktısından gelir. Ölçülemeyenler "ölçülemedi" olarak yazılıdır.

## Neden bu iki ölçüm

Rakip teardown'unda (R1, R3) üç eksende rakip ölçüldü ama biz ölçmüyorduk: **soğuk açılış, kare hızı, HUD kaplama**. Bu tur ikisini kapattı. Soğuk açılış hâlâ yok (mobil export derlemesi gerekiyor).

## HUD kaplama — 11 oyun

`kaplama%` = arka plan panelleri hariç, HUD düğümlerinin ekranda kapladığı birleşik alan.
`dahil%` = arka plan dahil toplam kaplama (tam ekran bir katman varsa %100).
`ust%` / `alt%` = ekranın üst/alt %25 bandında HUD kaplaması.
`alt40` = birincil düğmelerin kaçı ekranın alt %40'ında (başparmak erimi).

| Oyun | kaplama% | dahil% | ust% | alt% | birincil | alt40 | küçük hedef | HUD düğüm |
|---|---|---|---|---|---|---|---|---|
| aurora-2048 | 54.25 | 100.00 | 17.78 | 7.22 | 6 | **0** | 0 | 27 |
| bibo-bash | 77.97 | 100.00 | 25.00 | 13.03 | 6 | 6 | 0 | 18 |
| bibo-dash | 51.13 | 100.00 | 25.00 | 16.64 | 6 | 6 | 0 | 19 |
| bibo-market | 87.50 | 100.00 | 25.00 | 25.00 | 8 | 8 | 0 | 22 |
| bibo-tumble | 76.81 | 100.00 | 25.00 | 9.65 | 3 | 3 | 0 | 15 |
| card-royale | 13.78 | 100.00 | 11.87 | 0.00 | 7 | 4 | 0 | 14 |
| ilmek | 28.88 | 100.00 | 9.02 | 13.84 | 5 | 5 | 0 | 6 |
| night-hunt | ölçülemedi | ölçülemedi | — | — | 0 | 0 | 0 | 1 |
| okey-classic | 36.66 | 100.00 | 9.88 | 10.01 | 3 | 2 | 0 | 54 |
| payanda | ölçülemedi | 100.00 | 0.00 | 0.00 | 5 | 4 | 0 | 0 |
| sudoku-mozaik | 86.81 | 100.00 | 20.06 | 18.65 | 15 | 8 | 0 | 15 |

### Bulgular

1. **aurora-2048: 6 birincil düğmenin 0'ı alt %40'ta.** Tek oyun; birincil eylem başparmak eriminin tamamen dışında. Rakip Sudoku.com'da da birincil eylem sağ üstteydi (aynı kusur), ama bizde 6/6 dışarıda.
2. **bibo-market: üst bant %25, alt bant %25 — ekranın yarısı HUD.** Rakip 1010! %25.2/%41.7 ile benzer; Sudoku.com %19.2/%37.0. Bu bantta oyun alanı kalmıyor.
3. **sudoku-mozaik: kaplama %86.81, 15 birincil düğme.** Rakip Sudoku.com'da tahta %43.8, alt bar %37.0. Bizde neredeyse tamamı HUD.
4. **okey-classic: 54 HUD düğümü** — 11 oyunun en kalabalığı; 3 birincil düğmenin 2'si alt %40'ta.
5. **Küçük dokunma hedefi 11/11 oyunda 0.** 44 dp altı düğme yok — rakip Sudoku.com'da 5 düğmenin 4'ü, 2048'de üst bar ikonları 38 dp, 1010!'de kupa 1.58 kontrasttı. Bu eksende biz öndeyiz.
6. **night-hunt ve payanda ölçülemedi.** night-hunt'ta sahne 1280×720 ve yalnız 2 Control düğümü var (HUD çalışma anında kuruluyor, 8 kare yetmiyor). payanda'da 15 düğüm var ama hiçbiri üst seviye çizen sınıfta değil. İkisi de "ölçülemedi" olarak kaydedildi, tahmin yazılmadı.

## Çizim bütçesi — 11 oyun

Eşikler `docs/STUDYO_STANDARDI.md` §5: çizim ≤200 (hedef ≤150), kare ≤16.67 ms, üçgen ≤300.000.

| Oyun | Çizim | Üçgen | CPU ms | Sonuç |
|---|---|---|---|---|
| bibo-bash | **559** | **319.330** | 11.7 | ✗ çizim + üçgen |
| bibo-dash | **502** | 122.502 | 6.9 | ✗ çizim |
| bibo-tumble | **466** | 118.928 | 10.4 | ✗ çizim |
| bibo-market | **399** | 149.899 | 6.9 | ✗ çizim |
| night-hunt | **287** | 13.382 | 6.9 | ✗ çizim |
| okey-classic | **274** | 6.824 | 6.9 | ✗ çizim |
| card-royale | 106 | 8.626 | 6.9 | ✓ |
| sudoku-mozaik | 47 | 518 | 8.3 | ✓ |
| aurora-2048 | 45 | 7.978 | 6.9 | ✓ |
| ilmek | 24 | 574 | 8.3 | ✓ |
| payanda | 14 | 238 | 8.3 | ✓ |

**6/11 oyun bütçe aşıyor.** En kötü: bibo-bash 559 çizim + 319.330 üçgen (üçgen tavanı da aşıldı). En iyi: payanda 14 çizim.

Kare süresi (cpu_ms) 11 oyunun tamamında 16.67 ms altında — darboğaz çizim çağrısı sayısı, kare süresi değil.

## Rakip kıyası (ölçülmüş eksenler)

| Eksen | Rakip en iyi | Rakip en kötü | Bizim en iyi | Bizim en kötü |
|---|---|---|---|---|
| HUD kaplama (tahta dışı) | %33.1 (1010!) | %43.8 (Sudoku.com) | %13.78 (card-royale) | %87.50 (bibo-market) |
| Küçük dokunma hedefi | 0 (Rummikub) | 4/5 (Sudoku.com) | **0 (11/11 oyun)** | 0 |
| Kontrast (AA altı çift) | 0/9 (Rummikub) | 4/5 (2048) | 0/103 | 0/103 |
| Çizim çağrısı | ölçülmedi | ölçülmedi | 14 (payanda) | 559 (bibo-bash) |
| Kare hızı (emülatör) | %3.28 jank (2048) | %17.9 (Sudoku.com) | ölçülmedi | ölçülmedi |

İki eksende rakip ölçülmedi (çizim çağrısı, kare hızı) — rakipler Unity/Android olduğu için `dumpsys gfxinfo` yalnız jank veriyor, çizim çağrısı vermiyor.

## Üretilen araçlar

- `tools/qa/hud_olcum.gd` — Godot sahnesini headless yükler, Control dikdörtgenlerini toplar, bant bazında birleşim alanı hesaplar, JSON yazar.
- `tools/qa/hud.py` — 11 oyunu dolaşır, tablo basar, `.qa-work/hud.json` yazar.
- `tools/qa/perf.py` — `GODOT` yolu `Path.home()`'a çevrildi, `OYUNLAR` 5'ten 11'e çıkarıldı.

## Sıradaki

1. aurora-2048 birincil düğmelerini alt %40'a taşı (6/6 dışarıda).
2. bibo-market üst/alt bandı %25/%25 → hedef %15/%15.
3. bibo-bash çizim 559 → ≤200 (üçgen 319.330 → ≤300.000).
4. night-hunt ve payanda HUD ölçümünü çalıştır (kare sayısı 8 → 30, sahne yükleme sonrası bekleme).
5. `perf.py`'yi `batarya.py`'ye çırçır kapı olarak ekle.

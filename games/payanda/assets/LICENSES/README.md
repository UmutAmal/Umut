# PAYANDA — VARLIK LİSANS KAYDI

Bu oyun **hiçbir üçüncü taraf görsel ya da ses dosyası sevk etmiyor.**
Kayıt, "ihlal yok" demek için değil **KANIT** için tutulur: okey-classic
371 ses dosyası sevk ederken hiç kaydı yoktu ve hepsi CC0 çıktı — yani
ihlal yoktu ama gösterilebilir bir kanıt da yoktu.

## Sevk edilen üçüncü taraf varlıklar

| varlık | lisans | kaynak | dosya |
|---|---|---|---|
| Space Grotesk | SIL OFL 1.1 | Florian Karsten, 2019 | `assets/fonts/spacegrotesk/` |

Lisans metninin tamamı pakete dâhildir: `assets/fonts/spacegrotesk/OFL.txt`

⚠ Bu yazı tipi aurora-2048 ve sudoku-mozaik'te de sevk ediliyor; YENİ bir
üçüncü taraf bağımlılığı eklenmedi. Seçim sebebi: tam Latin Genişletilmiş
kapsamı (Türkçe ğ/ş/İ/ı dâhil) ve ayırt edici rakamlar.

## Bu depoda üretilenler

| varlık | üretici | tekrarlanabilir mi |
|---|---|---|
| 4 müzik parçası | `tools/assets/muzik.py` | evet (ada bağlı sabit tohum) |
| 17 ses efekti | `tools/assets/payanda_ses.py` | evet (varyant başına sabit tohum) |
| uygulama ikonu (7 boyut) | `tools/assets/make_icons.py` | evet (SVG → PNG) |
| gece şehri arka planı | `shaders/gece_sehir.gdshader` | çalışma anında hesaplanır |
| kule · katlar · pencereler · vinç · arayüz | `scripts/ui/*.gd` `_draw()` | kodla çizilir |

İndirilmiş doku, model, parçacık ya da ses YOK. `assets/` altında yalnız
yazı tipi, palet/hareket kaynakları ve üretilmiş ses/ikon dosyaları var.

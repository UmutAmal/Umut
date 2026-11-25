# İLMEK — VARLIK LİSANS KAYDI

Bu oyun **tek bir üçüncü taraf varlık** sevk ediyor: yazı tipi. İndirilmiş
doku, model, parçacık ya da ses dosyası YOK.

Kayıt "ihlal yok" demek için değil **KANIT** için tutulur: okey-classic 371
ses dosyası sevk ederken hiç kaydı yoktu ve hepsi CC0 çıktı — yani ihlal
yoktu ama gösterilebilir bir kanıt da yoktu. Bu dosya 2026-11-22'de
`release_gate.denetim_lisans_kaydi` ilmek'i on bir oyunun **tek kayıtsızı**
olarak durdurduğu için yazıldı (öteki onunda kayıt vardı).

## Sevk edilen üçüncü taraf varlıklar

| varlık | lisans | kaynak | dosya |
|---|---|---|---|
| Space Grotesk | SIL OFL 1.1 | Florian Karsten, 2019 | `assets/fonts/spacegrotesk/` |

Lisans metninin tamamı pakete dâhildir: `assets/fonts/spacegrotesk/OFL.txt`
— OFL'in tek şartı budur ve `release_gate` onu ayrıca denetliyor.

⚠ Bu yazı tipi aurora-2048 · sudoku-mozaik · payanda'da da sevk ediliyor;
ilmek YENİ bir üçüncü taraf bağımlılığı eklemedi. Seçim sebebi: tam Latin
Genişletilmiş kapsamı (Türkçe ğ/ş/İ/ı dâhil) ve ayırt edici rakamlar.

## Bu depoda üretilenler

Hepsi depodaki araçlarla üretildi ve **tekrarlanabilir** (ada bağlı sabit
tohum); kaynak araç her satırda yazılı, yani iddia denetlenebilir.

| varlık | sayı | üretici |
|---|---|---|
| müzik parçası | 3 (`salon` · `oyun` · `bitis`) | `tools/assets/muzik.py` |
| ses efekti | 17 | `tools/assets/ilmek_ses.py` |
| uygulama ikonu | 7 PNG (uyarlanabilir ön/arka/mono dâhil) | `tools/assets/make_icons.py` |
| mağaza öne çıkan görseli | 1 (1024×500) | `tools/assets/store_art.py` |
| amblem ve arayüz | — | `scripts/**/*.gd` `_draw()` ile kodla çizilir |

`tools/assets/ilmek_ses.py` künyesinin ilk satırı bunu zaten beyan ediyor:
*"ÜÇÜNCÜ TARAF SES DOSYASI YOK."* Müzik tarafında `muzik.py` ilmek'in üç
parçasını mod/kök/bpm parametreleriyle tanımlıyor (`ilmek/salon`,
`ilmek/oyun`, `ilmek/bitis`) — ses efektleriyle aynı malzemeden, bir tel
sesinden türetiliyor.

## Kayıt dışı kalan dosyalar

`assets/` altındaki `palet.tres` · `hareket.tres` · `tipografi.tres` bu
oyunun kendi ölçülmüş tasarım kaynakları; varlık değil, karar dosyası.

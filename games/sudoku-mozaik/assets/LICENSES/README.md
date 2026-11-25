# Varlık Lisans Kaydı — Mozaik Sudoku

Depo kuralı: **sevk edilen her üçüncü taraf varlığın burada bir satırı olmalı.**
Yalnız şu lisanslar kabul edilir: **CC0-1.0, Public Domain/Unlicense,
OFL-1.1 (yazı tipi), CC-BY-4.0 (atıf zorunlu)**. NonCommercial, "yalnız kişisel
kullanım" ya da yeniden dağıtımı yasaklayan EULA reddedilir.

## Bu oyunda üçüncü taraf SES, GÖRSEL ya da İÇERİK YOK

Bu, sekiz oyundan farklı bir durum ve bilinçli: ses de bulmaca da bu depoda
üretildi. Tablo bu yüzden yalnız iki yazı tipinden oluşuyor.

| asset_id | dosya(lar) | kaynak | lisans | atıf | not |
|---|---|---|---|---|---|
| space_grotesk | assets/fonts/spacegrotesk/SpaceGrotesk.ttf | https://fonts.google.com/specimen/Space+Grotesk | OFL-1.1 | hayır (lisans metni pakette) | aurora-2048 ile AYNI dosya. Yeni bir üçüncü taraf varlık eklemeden tam Latin Genişletilmiş kapsamı (Türkçe ğ/ş/İ/ı dâhil, `fontTools` ile doğrulandı: 735 glif, eksik yok) ve ayırt edici rakamlar. Bu oyunda rakam okunurluğu oyunun kendisidir. |
| umuty_symbols | assets/fonts/umutysymbols/UmutySymbols.ttf | depoda üretildi (bkz. KAYNAK.md) | OFL-1.1 | hayır | Arayüz simgeleri. |

## Depoda ÜRETİLEN varlıklar (üçüncü taraf değil, kayıt için)

| ne | nerede | üreteç | tekrarlanabilir mi |
|---|---|---|---|
| 4 müzik parçası | assets/audio/music/*.ogg | `tools/assets/muzik.py` | evet — tohum addan `crc32` ile türer |
| 26 ses efekti | assets/audio/sfx/*.ogg | `tools/assets/sudoku_ses.py` | evet — sabit tohumlu gürültü |
| 1962 bulmaca | assets/content/bulmacalar.json | `tools/paket.gd` | evet — her kayıt tohumunu saklıyor |
| 7 ikon | assets/branding/*.png | `tools/assets/make_icons.py` | evet |
| palet · tipografi · hareket | assets/*.tres | `tools/qa/palet.py` ramp matematiği | kısmen (çapalar elle seçildi, künyesi dosyada) |

## Açık kalan
- Yok. Üçüncü taraf ses/görsel sevk edilmediği için atıf yükümlülüğü yalnız
  iki OFL yazı tipiyle sınırlı ve ikisinin de `OFL.txt` dosyası klasöründe
  duruyor (OFL'in tek şartı budur).

# OYNATMA RAPORU — card-royale · 2026-10-15

**Koşul:** D — ben oynadım (emülatör, `tools/qa/oyna.py`).

---

## 1. SONUÇ: KUSUR YOK

### Hub
"TÜM KART OYUNLARI · **56 OYUN**" — yedi kategori, sayılar toplamı tutuyor:
Klasik Solitaire 13 · Strateji 14 · Casual 9 · Deck Builder/Roguelike 7 ·
Eşleştirme/Bulmaca 5 · Kart Savaşı (CCG) 5 · Kule Savunma 3.
Masa rengi seçici (Klasik Salon — Klasik Yeşil) üstte, kategori kartları
ikon + renk kodlu. Temiz ve gezilebilir.

> Not: devir notlarında katalog **48 oyun** yazıyordu; bugün **56**.

### Oyun karuseli
Klondike kartı: K/Q/J görseli, açıklama ("Klasik tek-el solitaire. Renk
sırasına diz, dört temeli tamamla."), OYNA düğmesi, kategorideki 13 oyun
için 13 nokta, "< kaydır >" ipucu, "< KATEGORİLER" geri dönüşü.

### Klondike — oynandı ve çalışıyor
| eylem | sonuç |
|---|---|
| dağıtım | 7 sütun, doğru yüz-aşağı sayıları, 4 temel yuvası, deste+atık |
| desteden çevirme | 10♠ → 3♣ → 8♠ … her dokunuşta yeni kart |
| **sürükle-bırak** | **8♠ → 9♦ üstüne oturdu** (siyah-kırmızı dönüşümlü, doğru kaydırma) |
| sayaçlar | HAMLE 10 · SÜRE 2:48 |
| MENÜ / YENİ / GERİ AL | yerinde |

---

## 2. ⚠ YANLIŞ ALARMIM — "masa ekranın üstüne sıkışmış"

İlk karede tahta üst %25'e tıkışmış, kartlar üst üste binmiş görünüyordu;
ciddi bir yerleşim kusuru sandım.

**Değildi — dağıtım animasyonunun ortasıydı.** Beş saniye sonraki karede
yerleşim tamamen doğru: deste sol üstte, dört temel sağ üstte, yedi sütun
düzgün aralıklı.

Alttaki geniş boşluk da kusur değil: Klondike'ta sütunlar oyun ilerledikçe
**aşağı doğru büyür**, o alan onun için ayrılmış.

Bu, oturumdaki **altıncı** yanlış teşhisim ve hepsinin ortak kalıbı aynı:
**oturmamış bir kareden hüküm vermek.** Kural artık yazılı — bir görsel
iddia temiz ve oturmuş karede yeniden üretilmeden rapora girmiyor.

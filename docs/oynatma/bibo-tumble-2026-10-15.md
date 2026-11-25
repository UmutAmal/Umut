# OYNATMA RAPORU — bibo-tumble · 2026-10-15

**Koşul:** D — ben oynadım (emülatör, `tools/qa/oyna.py`).

---

## 1. SONUÇ: DOĞRULANMIŞ KUSUR YOK

Oynadığımda çalışan şeyler: menü · kurs yükleme · **otomatik koşu** ·
dokunuşla zıplama · düşüş sayacı · süre · cesaret yıldızları · takla ve
kurtarış sayaçları · spiker yorumları · duraklat · 320 kurs / 32 dünya
kataloğu · Türkçe arayüz.

Sahne okunaklı: platform siluetleri net, **sarı rampalar afford**
(buradan geç) veriyor, karakter yüksek kontrastlı turuncu, izleyici kitlesi
ve "ON AIR" tabelası "canlı yayın" fikrini taşıyor.

Girdi doğrulandı: hiç dokunmadan **15 düşüş**, dokunarak oynayınca **5**.

---

## 2. ⚠ YANLIŞ ALARMIM — "girdi olmadan sürekli düşüyor"

İlk gözlemim: *"4,7 saniyede DÜŞÜŞ 1, 38 saniyede DÜŞÜŞ 15 — oyuncu düz
zeminde dururken zemin altından çekiliyor."* Temiz koşuda da üretildi
(2,5 s → 1 düşüş, 25,4 s → 10 düşüş), yani **gözlem doğruydu**.

**Yorumum yanlıştı.** Cihaz telemetrisi (geçici `print`, logcat):

```
x=4.10  y=0.60  vx=6.00  vy=0.00  zemin=true
x=7.20  y=0.60  vx=6.00  vy=0.00  zemin=true
x=10.30 y=0.54  vx=6.00            zemin=false
x=13.03 y=-2.74 vx=6.00  vy=-12.00
>>> DÜŞÜŞ TETİKLENDİ
```

**`vx = 6.00` sabit — oyun OTOMATİK KOŞU.** Karakter zemini kaybetmiyor;
platformun ucundan koşarak çıkıyor çünkü ben zıplamıyordum. Oyun adı
zaten "CANLI YAYINDA PARKUR".

### Yol boyunca elenen üç hipotez
| hipotez | nasıl elendi |
|---|---|
| Emülatör yavaş, fizik sıçrayıp zemine saplanıyor | telemetri `delta=0.0167` — sıçrama yok |
| Doğum noktası **ufalanan platformda** | kurs taraması: kurs 0 "ÇATI KLASİĞİ" `ufalanan=0` |
| Hareketli platform altından kayıyor | kurs 0 `mover=0 wheel=0 crumble=0` |

Üçü de makuldü, üçü de ölçümle düştü.

---

## 3. KUSUR SAYMADIĞIM İKİ GÖZLEM

- **"ON AIR" rozeti alt başlığa değiyor.** Yakından bakınca metin
  ("CANLI YAYINDA PARKUR — 320 KURS, 32 DÜNYA") **tamamen okunuyor**;
  rozet yalnız koyu şeridin köşesine biniyor. Üstelik gördüğüm şey arayüz
  rozeti değil **sahnenin içindeki 3B tabela** — kabuğunki zaten
  kaldırılmış (`game_shell.gd:908` notu). Kozmetik.
- **Menü ve oynanış karanlık.** Öznel; ölçülmüş bir okunurluk eşiği
  aşılmıyor. Palet kararı olarak `docs/lookdev/` hedef karesine bırakılmalı.

---

## 4. YÖNTEM NOTU

Bu oturumda beşinci kez bir hipotezim ölçümle çürüdü. Değişen şey şu:
**bu sefer kusuru rapora yazmadan önce çürüttüm.** Gözlem (15 düşüş)
doğruydu, teşhis (zemin çekiliyor) yanlıştı; aradaki farkı yalnız cihazdan
okunan `vx` kapattı.

Kural: bir davranış "kusur" diye yazılmadan önce **oyunun o davranışı
kasıtlı olup olmadığı** sorulacak. Otomatik koşan bir oyunda hareketsiz
kalıp düşmek kusur değil, oynamamaktır.

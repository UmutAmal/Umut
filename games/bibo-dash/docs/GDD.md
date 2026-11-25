# bibo-dash — Tasarım Belgesi (GDD)

> `docs/STUDYO_STANDARDI.md` §A7'nin bölümleri. Her sayı koddan ya da
> ölçümden; ölçülmemiş olan yerde "ölçülmedi" yazıyor.

---

## 1. Oyun özeti

**Yüksek kavram.** Altın saatte bir şehir caddesinde sonsuz koşu: şerit
değiştir, çörek topla, engelden kay ya da atla, BUZZ'ı doldurup FEVER'a gir.

**Tür ve platform.** Üç şeritli sonsuz koşucu · mobil, DİKEY kadraj ·
tek oyuncu, oturum başına 1-3 dakika.

**Hedef oyuncu.** Tek elle, sırada beklerken oynanan refleks oyunu arayan
oyuncu.

**Çekirdek fantezi.** "Hız benim kontrolümde" — sıyırma ödüllendiriliyor,
yani oyuncu riski bilerek alıyor.

**Mevcut kapsam (koddan).** `SEG_LEN = 12` m'lik segmentler, `SEGS_AHEAD = 9`
segment önde; üç şerit (`LANES = [-2.2, 0, 2.2]`). Dünya geri dönüşüyor,
yani sahne sabit maliyette kalıyor. Bölge başına güç havuzu, nadirlik
ağırlıklı seçim.

---

## 2. Tasarım sütunları — somut ölçütlerle

| sütun | ölçüt | bugünkü değer |
|---|---|---|
| **Risk ödüllenmeli** | sıyırma BUZZ veriyor | `_add_buzz(11 × siyirma_odul)` |
| **Engel ZAMANINDA okunmalı** | figür/zemin ≥3:1 | **10/18 eşik altı** — AÇIK |
| **Akış kesilmemeli** | takılma yok | **1 takılma / 82 ms** (15'ten indi) |
| **60 fps payı** | ≥6× | 1,75× — AÇIK |
| **İlk hamle garanti** | ilk engel ≥150 m sonra | zorluk `cap` mesafeye bağlı: 150/400/700 |

---

## 3. Çekirdek döngü

```
koş → şerit seç → çörek topla / engelden kaç → BUZZ dolar →
FEVER → daha hızlı + daha çok puan → çarp → sonuç → yeniden
```

Oyuncunun kararı her an aynı: **güvenli şerit mi, çörekli şerit mi.**
Sıyırma BUZZ verdiği için üçüncü bir seçenek var — tehlikeye yaklaş ama
çarpma.

---

## 4. Mekanikler

1. **Şerit değiştirme** — sağa/sola kaydır.
2. **Zıplama ve kayma** — engel tipine göre doğru olan tek bir tanesi var.
3. **Çörek** — ana toplanabilir; değer ve BUZZ katkısı tipe göre
   (`deger` 1/3/8, `buzz` 1,5/5/13, `sans` 0,76/0,18/0,06 — koddan).
4. **BUZZ ve FEVER** — 100'de hazır; **kendiliğinden başlamıyor**, oyuncu
   tetikliyor (eski tasarımda otomatikti, değiştirildi).
5. **Güçler** — ~9 segmentte bir, bölge havuzundan nadirlik ağırlıklı.
6. **Görevler** — oturum içi üç hedef (kay / topla / atla).

---

## 5. Oyuncu eylemleri · kısıtlar · geri bildirim

| eylem | kısıt | geri bildirim |
|---|---|---|
| şerit değiştir | 3 şerit | gövde yatışı + kamera |
| zıpla | zeminde olmak | gölge + iniş tozu |
| kay | havada değilken | toz + silüet alçalması |
| topla | temas | uçan puan yazısı + BUZZ çubuğu |

---

## 6. İlerleme · ekonomi

- **Çörek** oturum içi puan; **rekor** kalıcı.
- **Karakter dükkânı** — altı kart, her biri canlı 3B önizleme, pasif
  yetenek (ör. `siyirma_odul`, `guc_sikligi`).
- **Reklam:** yalnız kayıpta, `ad_bus` sıklık sınırıyla.

**Ölçülmedi:** lavabo/musluk oranı.

---

## 7. Bölge yapısı ve tempo

Segment başına: asfalt + yol detayı + kaldırım + çim + sokak lambası +
şerit çizgileri. Üç segmentte bir yol kenarı dönüşümlü: bina / ağaç / araç.
Zorluk mesafeyle artıyor (150 m → cap 1, 400 → 2, 700 → 3).

---

## 8. Riskler ve AÇIK ölçütler

1. **Figür/zemin 10/18.** Bu oyunda değer bandı bir dönem HİÇ
   çağrılmıyordu (kod yorumu "bantta" diyordu, renkler elle seçilmişti ve
   tutmuyordu — asfalt 0,626 · çim 0,556, band 0,22–0,42). Düzeltildi ama
   kuyruk sürüyor.
2. **Kapsam %46** — 81 adayın 41'i okunamayacak kadar küçük (paydadan
   çıkarıldı), 22'si örtülü.
3. **Kare payı 1,75×.**
4. **Eğlence kapısı koşulmadı.**

---

## 9. Doğrulama

| kapı | durum |
|---|---|
| derleme · 19 test · görsel · taşma · ses | ✅ |
| okunurluk | ❌ 10/18 |
| kare payı | ❌ 1,75× |

# okey-classic — Tasarım Belgesi (GDD)

> `docs/STUDYO_STANDARDI.md` §A7'nin bölümleri. Sayılar koddan ve
> `denge` benzetimlerinden.

---

## 1. Oyun özeti

**Yüksek kavram.** Klasik Okey, üç bota karşı, masa başında.

**Tür ve platform.** Sıra tabanlı taş oyunu · mobil, DİKEY kadraj ·
tek oyuncu + 3 bot, el başına birkaç dakika.

**Hedef oyuncu.** Okey bilen oyuncu; kural öğretmeye değil iyi bir masaya
ihtiyacı var.

**Çekirdek fantezi.** "Elimi okuyorum." Değer, taşları gruplama kararında.

**Mevcut kapsam (koddan).** Masa, üç bot, tur akışı. Üç zorluk: Normal ·
Zor · Uzman. Bot gecikmesi kişilikten geliyor, yedek 0,75 sn.

---

## 2. Tasarım sütunları — somut ölçütlerle

| sütun | ölçüt | bugünkü değer |
|---|---|---|
| **Bot gerçekten oynamalı** | el sonuçlanma oranı | ✅ düzeltildi (aşağı bak) |
| **Taş okunmalı** | figür/zemin ≥3:1 | **2/17 eşik altı** — AÇIK |
| **Masa akıcı** | kare payı ≥6× | ölçülmedi (2B, perf tablosunda yok) |
| **Beş dilde taşmamalı** | taşma yok | ✅ |

---

## 3. Çekirdek döngü

```
taş çek → eli değerlendir → grupla → at → botlar oynar → el biter → puan
```

---

## 4. Ölçülmüş tanı — bot puanlaması EĞİMİNİ KAYBETMİŞTİ

Derin el değerlendirmesi (Zor/Uzman becerisi) şunu döndürüyordu:
`tamamlanmış_per × 2,0 + joker × 1,5` — **yalnız tamamlanmış perler.**
Sığ sürüm kısmi ilerlemeyi de puanlıyordu.

Sonuç bir **basamak fonksiyonu**: derin bot için "pere bir taş kalmış" ile
"elimde çöp var" aynı puan. Fonksiyon çalışıyor, sayı üretiyor, hata
vermiyor — ama tırmanacak eğim yok.

**Ölçülen bedel:** dört Zor botun masasında ellerin **%40'ı**, dört Uzman
botunkinde **%42'si** kazananı olmadan kapanıyordu (dört Normal botta %3).
Oyuncunun zorluğu yükseltmesinin ödülü, oyunlarının sonuçlanmamasıydı.

**Düzeltme** silmek değil TOPLAMAK oldu: tam perler ağır basar, kısmi
ilerleme yarı ağırlıkla eğimi verir. Sonuç: beraberlik **%33 → %14,1**,
Zor/Normal **%65,9 → %80,4**.

---

## 5. Oyuncu eylemleri · kısıtlar · geri bildirim

| eylem | kısıt | geri bildirim |
|---|---|---|
| taş çek | sıra | taş eline gelir |
| grupla | sürükle | grup vurgusu |
| at | elde fazla taş | atılan taş ortada |

---

## 6. İlerleme · ekonomi

Puan ve el geçmişi. Kalıcı ilerleme: zorluk seçimi.
**Ölçülmedi:** lavabo/musluk oranı (bu oyunda para ekonomisi yok).

---

## 7. Riskler ve AÇIK ölçütler

1. **Figür/zemin 2/17** (kapsam %77).
2. **Eğlence kapısı koşulmadı.**
3. Menü taşma testi bu oyunda VAR (`tests/menu_tasma.gd`) — depo geneli
   `tasma.py` sonradan yazıldı.

---

## 8. Doğrulama

| kapı | durum |
|---|---|
| derleme · 21 test · taşma · ses | ✅ |
| okunurluk | ❌ 2/17 |

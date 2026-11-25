# card-royale — Tasarım Belgesi (GDD)

> `docs/STUDYO_STANDARDI.md` §A7'nin bölümleri.

---

## 1. Oyun özeti

**Yüksek kavram.** Tek uygulamada bütün kart oyunları — solitaire'den
batağa, blackjack'ten kart savaşına.

**Tür ve platform.** Kart oyunu koleksiyonu · mobil, DİKEY kadraj ·
tek oyuncu (botlu masalar dâhil).

**Hedef oyuncu.** "Telefonumda bir kart oyunu olsun" diyen, ama hangisi
olduğunu önceden bilmeyen oyuncu. Koleksiyon, seçimi onun yerine yapmıyor
— hepsini veriyor.

**Çekirdek fantezi.** "Her kart oyunu cebimde ve hepsi aynı kalitede."

**Mevcut kapsam (koddan).** `scripts/games/` altında **56 oyun dosyası**.
Ortak çekirdek: yordamsal kart motoru (`card_art.gd`), ortak kabuk
(`royale_shell.gd`), hub.

---

## 2. Tasarım sütunları — somut ölçütlerle

| sütun | ölçüt | bugünkü değer |
|---|---|---|
| **Kart SIFIR varlıkla çizilmeli** | hiçbir kart görseli dosyadan gelmiyor | ✅ `card_art.gd` yordamsal + atlas |
| **Her oyun aynı kabuktan** | ortak menü/duraklat/ayar | ✅ `royale_shell` |
| **Kart okunmalı** | figür/zemin ≥3:1 | ✅ **0/7 TEMİZ** |
| **Her sahne 60 fps** | pay ≥6× | ✅ 8,8×–15,1× |
| **Beş dilde taşmamalı** | taşma yok | ✅ |

---

## 3. Çekirdek döngü

```
hub → oyun seç → el / tur oyna → sonuç → hub
```

Koleksiyonun döngüsü oyunun kendisinde değil SEÇİMDE: hub, oyuncunun
ruh hâline göre (hızlı / sabırlı / rekabetçi) bir oyun bulmasını sağlamalı.

---

## 4. Mekanikler — ortak çekirdek

1. **Yordamsal kart motoru.** Kart yüzleri kodla çiziliyor; atlas tek
   seferlik bir `SubViewport`ta üretilip serbest bırakılıyor.
2. **Oyun başına görünüm.** `*_view.gd` dosyaları ortak kabuğa oturuyor.
3. **Paylaşım.** `paylasim.gd` sonuç kartı üretiyor.

---

## 5. Oyuncu eylemleri · kısıtlar · geri bildirim

Oyuna göre değişir; ortak olan: kart sürükle/dokun, geri al, yeni el.
Dokunma hedefi 48 dp (ölçüldü, hepsi eşikte).

---

## 6. İlerleme · ekonomi

Oyun başına skor/rekor. Koleksiyon genelinde kilit açma.
**Ölçülmedi:** lavabo/musluk oranı.

---

## 7. Riskler ve AÇIK ölçütler

1. **56 oyun, 8 temsilci ölçülüyor.** `standards.py` tür başına bir
   temsilci sondalıyor (49 sahnenin hepsi ~10 dk sürerdi). Yani
   ölçümün kapsamı KOLEKSİYONUN TAMAMI DEĞİL — bilinçli bir sınır,
   ama sınır.
2. **Kumar içerikli oyunlar** (blackjack, baccarat, kumarhane) mağaza
   bayrağı ve yaş sınırı riski taşıyor — bkz. hukuki riskler notu.
3. **Eğlence kapısı koşulmadı.**

---

## 8. Doğrulama

| kapı | durum |
|---|---|
| derleme · 72 test · görsel (48 sahne) · taşma · ses | ✅ |
| okunurluk | ✅ 0/7 |
| kare payı | ✅ 8,8×–15,1× |

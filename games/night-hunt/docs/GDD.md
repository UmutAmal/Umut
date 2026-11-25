# night-hunt — Tasarım Belgesi (GDD)

> `docs/STUDYO_STANDARDI.md` §A7'nin bölümleri.

---

## 1. Oyun özeti

**Yüksek kavram.** Gece arazide dalgalar hâlinde gelen düşmanları,
NEREYE vurduğunun önemli olduğu bir atış sistemiyle durdur.

**Tür ve platform.** Dalga tabanlı atış · mobil · tek oyuncu.

**Hedef oyuncu.** Nişan ve hedef seçimi isteyen oyuncu.

**Çekirdek fantezi.** "İsabetin yeri sonucu değiştiriyor." Uzuv sistemi bu
vaadin taşıyıcısı: ışın taraması uzvu tespit ediyor, delme hesaplanıyor,
ses perdesi uzuv çarpanına bağlı (kafa vuruşu tiz).

**Mevcut kapsam (koddan).** Arazi, oyuncu, düşman dalgaları, atış çözümü.
`WAVE_BASE = 3`; `DALGA_SABRI = 45 sn` — bu süreye kadar öfke yok.

---

## 2. Tasarım sütunları — somut ölçütlerle

| sütun | ölçüt | bugünkü değer |
|---|---|---|
| **İsabetin YERİ önemli olmalı** | uzuv tespiti + delme | ✅ `ragdoll.limb_of()` |
| **Düşman okunmalı** | figür/zemin ≥3:1 | **2/5 eşik altı** — AÇIK |
| **Yavaşlatma öldürmekten ucuz olmalı** | bkz. §4 | ✅ ölçülerek düzeltildi |
| **Gece okunabilir olmalı** | kadrajda gölge bandı dolu | ✅ `frame_grade` |

---

## 3. Çekirdek döngü

```
dalga gelir → hedef seç → uzuv nişanla → vur / yavaşlat →
dalga biter → sonraki dalga daha kalabalık
```

---

## 4. Ölçülmüş tanı — YAVAŞLATMA MEKANİĞİ KURALI

Bu oyunda ölçüldü ve depo geneli bir kural doğdu: **öldürmekten ucuz
olmayan bir yavaşlatma, öldürmeye yenilir.** Oyuncu her zaman daha ucuz
olanı seçer; uzuv kırmanın maliyeti öldürmeninkine yakınsa mekanik ölür.

---

## 5. Oyuncu eylemleri · kısıtlar · geri bildirim

| eylem | kısıt | geri bildirim |
|---|---|---|
| nişan al | — | nişangâh |
| ateş et | şarjör | namlu ateşi + uzuv sesi (perde uzva bağlı) |
| uzuv kır | isabet yeri | kopma sesi + düşmanın hareketi değişir |

---

## 6. İlerleme · ekonomi

Dalga sayısı ve skor. **Reklam KASITLI YOK** (bkz. gelir kararları).

---

## 7. Riskler ve AÇIK ölçütler

1. **Figür/zemin 2/5** — örneklem küçük ama kapsam %100.
2. **Ragdoll + `time_scale = 0` tuzağı:** ölçüm araçları bu oyunda
   `paused = true` kullanmak zorunda; `time_scale = 0` altında uzuv
   dönüşümleri NaN oluyor (ölçüldü). `shoot.gd` hâlâ `time_scale`
   kullanıyor — görsel referansları aynı riski taşıyor, **açık madde**.
3. **Eğlence kapısı koşulmadı.**

---

## 8. Doğrulama

| kapı | durum |
|---|---|
| derleme · 25 test · taşma · ses | ✅ |
| okunurluk | ❌ 2/5 |

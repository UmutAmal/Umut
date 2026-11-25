# aurora-2048 — Tasarım Belgesi (GDD)

> `docs/STUDYO_STANDARDI.md` §A7'nin bölümleri.
> **Bu oyun deponun REFERANSIDIR** — ses hedefleri onun karışımından
> türetildi ve sahibi görünümünü "bitmiş" ilan etti. Değişiklikler
> bu yüzden başka oyunlardan daha temkinli yapılıyor.

---

## 1. Oyun özeti

**Yüksek kavram.** 2048, ama bir premium ürün gibi: Aurora-Glass kimliği,
cam yüzeyler, yıldız alanı, akışkan hareket.

**Tür ve platform.** Kaydırmalı birleştirme bulmacası · mobil, DİKEY ·
tek oyuncu, oturum başına birkaç dakika.

**Hedef oyuncu.** 2048'i bilen ama ucuz görünen kopyalarından bıkmış oyuncu.

**Çekirdek fantezi.** "Bu, 2048'in iyi yapılmış hâli." Fantezi
mekanikte değil SUNUMDA — tür zaten biliniyor, fark kalitede.

**Mevcut kapsam.** 4×4 tahta, skor + en iyi, geri alma, mod/tema/ses
seçenekleri.

---

## 2. Tasarım sütunları — somut ölçütlerle

| sütun | ölçüt | bugünkü değer |
|---|---|---|
| **Karo okunmalı** | figür/zemin ≥3:1 | ✅ **0/16 TEMİZ**, en düşük 3,61 |
| **Akıcı olmalı** | kare payı ≥6× | ✅ **10,3×** |
| **Kendi tasarım dili** | paylaşılan UiKit'e BAĞLI DEĞİL | ✅ `aurora_core` |
| **Ses referans** | hedefler buradan türetildi | ✅ |
| **Beş dilde taşmamalı** | taşma yok | ✅ |

---

## 3. Çekirdek döngü

```
kaydır → karolar birleşir → yeni karo doğar → tahta dolar →
hamle kalmazsa biter → en iyi skor
```

---

## 4. Mekanikler

1. **Kaydırma ve birleşme** — klasik 2048 kuralları.
2. **Geri alma** — bir hamle.
3. **Mod / tema** — görünüm ve kural varyantları.

---

## 5. İlerleme · ekonomi

Skor ve en iyi. Tema kilidi.

---

## 6. Riskler ve AÇIK ölçütler

1. **41 ses dosyası bant dışı** — ama **bilerek kapsam dışı**: hedefler
   aurora'nın kendi karışımından türetildi; referansı kendi türettiği
   banda uydurmak DÖNGÜSEL olur ve sahibinin iyi dediği tek karışımı
   bozar. Karar kulakla verilir, araçla değil — **sahibinin kararı**.
2. **Paylaşılan UiKit bağlanmadı ve bağlanmamalı** — kendi tasarım dili
   var. Etiket merdiveni turunda yanlışlıkla bağlandı ve derleme düştü;
   geri alındı.
3. **Eğlence kapısı koşulmadı.**
4. **Dondurma kaldırıldı** (2026-08-31): yayın öncesi hatasızlık için
   aurora da serbest, ama görünüm değişiklikleri hâlâ temkinli.

---

## 7. Doğrulama

| kapı | durum |
|---|---|
| derleme · 5 test · görsel · taşma | ✅ |
| okunurluk | ✅ 0/16 |
| kare payı | ✅ 10,3× |
| ses | ⚠️ 41 dosya bant dışı, bilerek |

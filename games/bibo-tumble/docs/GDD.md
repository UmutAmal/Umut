# bibo-tumble — Tasarım Belgesi (GDD)

> `docs/STUDYO_STANDARDI.md` §A7'nin bölümleri. Her sayı koddan ya da
> `denge_tb.py` benzetiminden.

---

## 1. Oyun özeti

**Yüksek kavram.** Canlı yayındaki bir parkur yarışmasında düşmeden —
ya da güzel düşerek — bitişe ulaş.

**Tür ve platform.** Yan kaydırmalı parkur/fail simülatörü · mobil, YATAY
kadraj · tek oyuncu, parkur başına ~15-30 sn.

**Hedef oyuncu.** Kısa, komik, tekrar oynanabilir başarısızlık arayan
oyuncu; "bir daha" döngüsü.

**Çekirdek fantezi.** "Düşsem bile seyirlik düşerim." Başarısızlık ceza
değil içerik — spiker yorumları (`ucma`, `carpma`, `takilma`, `takla`)
her düşüşü olaya çeviriyor.

**Mevcut kapsam (koddan).** Parkur platform dizisinden kuruluyor
(`plats`), kasalar `crates_x` noktalarında, kontrol noktası x=38.
Tribünde 12 seyirci. Hayalet yarışı: rekor koşu 0,1 sn örnekleniyor ve
sonraki koşuda yarı saydam bir Bibo o yolu koşuyor.

---

## 2. Tasarım sütunları — somut ölçütlerle

| sütun | ölçüt | bugünkü değer |
|---|---|---|
| **Tur içinde GERÇEK bir karar olmalı** | gösteriş ve güvenlik aynı kaynağı tüketmeli | ✅ cesaret sayaçları (aşağı bak) |
| **Tehlikeli zemin okunmalı** | figür/zemin ≥3:1 | **2/8 eşik altı** — AÇIK |
| **Akış kesilmemeli** | takılma yok | ✅ **0 takılma** (10'dan indi) |
| **60 fps payı** | ≥6× | 1,44× — AÇIK |
| **Başarısızlık eğlenceli olmalı** | her düşüş tipine ayrı yorum | ✅ dört tip |

---

## 3. Çekirdek döngü

```
koş → engel gör → takla at (şov) ya da güvenli geç →
düş / kurtar → bitiş ya da yeniden → hayaletinle yarış
```

**Turun tek gerçek kararı:** takla şov puanı veriyor, kurtarış düşüşün
SAYILMAMASINI sağlıyor — ikisi aynı kaynağı tüketiyor, yani oyuncu her
engelde "gösteri mi, güvenlik mi" diye seçiyor.

---

## 4. Mekanikler

1. **Zıplama** — dokun.
2. **Takla** — aşağı kaydır. Gövdeyi döndürür, çarpışmayı değiştirir;
   bu yüzden takla atan koşu **belirlenimsizdir** (ölçüldü: `koruma` ve
   `karma` politikaları birebir tekrarlanıyor, yalnız `gosteris` sapıyor).
3. **Kurtarış** — düşüşü iptal eder, cesaret kaynağını harcar.
4. **Tehlikeli zemin** — çürük çatı / hareketli platform. KAHRAMAN
   bandında (t=0,55), sağlam çatı OYUN'da (t=0,10) — ölçüm zorunlu kıldı:
   ikisi aynı bandda iken WCAG eşiğine **aritmetik olarak** ulaşılamıyordu
   (en iyi oran 1,38:1, eşik 3:1).
5. **Çark** — platformun üstünde dönen kol, ayrı figür.
6. **Hayalet** — rekor koşunun yolu.

---

## 5. Dengeleme — ölçülmüş, tahmin edilmemiş

`tools/qa/denge_tb.py`, 12 parkur, aynı hata dizisi:

| politika | düşüş | süre | takla | kurtarış |
|---|---|---|---|---|
| koruma | 1 | 12,6 sn | 0 | — |
| gösteriş | 14 | 16,9 sn | 58 | **0** |
| karma | 1 | 12,5 sn | 20 | — |

**Bulunan kusur:** gösteriş tam tasarlandığı gibi cezalanıyordu ama
kazandığı hiçbir şey yoktu — takas tek taraflıydı. Zincir ölçeği eklendi
(5 taklalık zincir +25).

**Gürültü ölçütü:** politika içi gürültü 70, politikalar arası fark 97 —
fark gürültüden yalnız biraz büyük, bu yüzden `denge_tb.py` tekrarlı
ölçümü ayrı bir geçme şartı olarak dayatıyor.

---

## 6. Oyuncu eylemleri · kısıtlar · geri bildirim

| eylem | kısıt | geri bildirim |
|---|---|---|
| zıpla | zemin teması | gölge + iniş tozu |
| takla | havada | dönen gövde + şov puanı + spiker |
| kurtar | cesaret kaynağı | ekran parlaması + "KURTARIŞ" |

---

## 7. İlerleme · ekonomi

- **Süre** ve **düşüş** oturum ölçütleri; **rekor** kalıcı.
- **Cesaret** tur içi kaynak.
- **Reklam KASITLI YOK** (bkz. gelir kararları).

---

## 8. Riskler ve AÇIK ölçütler

1. **Figür/zemin 2/8.** Bir karton kasa 1,4–2,0:1 okuyor; teşhis hazır
   (albedo 0,649 DOĞRU, ışık çarpanı 0,18× — sorun aydınlatma), düzeltme
   yapılmadı çünkü ölçüm koşular arası kararsız.
2. **Kare payı 1,44×.**
3. **Belirlenimsizlik taklaya ait** — taklalı politikalar tekrarlı
   ölçüm ister.
4. **Eğlence kapısı koşulmadı.**

---

## 9. Doğrulama

| kapı | durum |
|---|---|
| derleme · 19 test · görsel · taşma · ses · takılma | ✅ |
| okunurluk | ❌ 2/8 |
| kare payı | ❌ 1,44× |

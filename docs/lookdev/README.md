# LOOK-DEV — EV GÖRÜNÜŞÜ

**Tarih:** 2026-10-15 · **Durum:** aday — **sahibi onayı bekliyor**

`docs/SIRA_VE_SURE.md` Adım 1'in çıktısı. Eksik olan şey buydu: cila işinin
**kabul ölçütü**. Kapılar "kusurlu mu" diye soruyordu, "stilde mi" diye
sormuyordu; bitiş çizgisi tanımsız olduğu için cila hiç bitmedi.

---

## 1. HEDEF İCAT EDİLMEDİ — ÖLÇÜLDÜ

Sekiz oyunun oynanış karesi ölçüldü. Beklemediğim şey çıktı: **en güçlü dört
kare şaşırtıcı biçimde aynı değer yapısında.** Yani ev görünüşü zaten
vardı — yalnız yazılı değildi.

Referans dörtlü (oynanarak seçildi, `docs/oynatma/` raporlarına dayanıyor):

| | kare |
|---|---|
| ![](REFERANS-01-aurora-2048.png) | **aurora-2048** — oynatma turunun görsel olarak en güçlüsü |
| ![](REFERANS-02-card-royale.png) | **card-royale** — Klondike masası |
| ![](REFERANS-03-okey-classic.png) | **okey-classic** — okey masası |
| ![](REFERANS-04-bibo-dash.png) | **bibo-dash** — stilize taşımasından sonra |

### Bant
| ölçü | bant | ne demek |
|---|---|---|
| **koyu** (V<0.25) | 0.51 – 0.62 | karenin yarıdan fazlası koyu; görüntüyü çapalayan şey bu |
| **orta** (0.25≤V<0.60) | 0.25 – 0.40 | orta tonlar üçte bir; şişerse görüntü "sisli" olur |
| **açık** (V≥0.60) | 0.08 – 0.24 | açıklar azdır ve bu yüzden VURGU yapar |
| **doygunluk** (HSV S) | 0.41 – 0.64 | ne soluk ne çiğ |

Bant, dört referansı **tanım gereği içeride** bırakacak biçimde dışa
yuvarlandı (±0.005). Band dışına ±0.05 pay bırakılır: o paya düşen kare
`SINIRDA`, dışı `DIŞARIDA`.

---

## 2. ŞU ANKİ DURUM — `tools/qa/lookdev.py`

```
kare                 koyu  orta  açık  doygun  hüküm
aurora-2048          0.53  0.33  0.14    0.56  EVDE
card-royale          0.52  0.39  0.08    0.58  EVDE
okey-classic         0.61  0.29  0.10    0.42  EVDE
bibo-dash            0.51  0.26  0.23    0.63  EVDE
bibo-tumble          0.47  0.35  0.17    0.31  DIŞARIDA  ← doygunluk
bibo-market          0.37  0.53  0.10    0.55  DIŞARIDA  ← koyu, orta
bibo-bash            0.23  0.59  0.19    0.26  DIŞARIDA  ← koyu, orta, doygunluk
night-hunt           0.04  0.37  0.59    0.46  DIŞARIDA  ← koyu, açık
```

**Dört oyun evde, dört oyun dışarıda.** En kötü not **bibo-bash** — tam da
"ucuz duruyor, 2007 Flash oyunları daha güzel" denen oyun. Şikâyet artık
üç sayıya indirgendi:

- **koyu %23** (bant %51-62): görüntüyü çapalayan koyu alan yok
- **orta %59** (bant %25-40): her şey orta tonda — "sisli" hissin kaynağı
- **doygunluk 0.26** (bant 0.41-0.64): renk neredeyse yok

| sapan | eksik |
|---|---|
| ![](SAPAN-bibo-bash.png) | koyu · orta · doygunluk |
| ![](SAPAN-bibo-market.png) | koyu · orta |
| ![](SAPAN-bibo-tumble.png) | yalnız doygunluk |
| ![](SAPAN-night-hunt.png) | koyu · açık (⚠ GÜNDÜZ karesi, haksız karşılaştırma olabilir) |

---

## 3. BU KAPI NE ÖLÇMEZ — ve bunu söylemek zorunda

Kompozisyon · siluet okunurluğu · tipografi · animasyon · "güzel mi".

**Yeşil olması güzel olduğu anlamına gelmez.** Kırmızı olması ise görüntünün
ailenin dışına düştüğünü kesin söyler. Bu kapı sanat yönünün yerine geçmez;
sanat yönünün ÖLÇÜLEBİLİR yarısını tutar.

**Gündüz/gece uyarısı:** night-hunt karesi gündüz modundan alındı. Aynı
oyunun gece karesi bambaşka çıkar. Kareyi oyunu TEMSİL EDEN andan al.

---

## 4. SENİN KARARIN — üç seçenek

1. **Bandı onayla.** Dört oyun hedefi tanımlar, dört oyun ona çekilir.
   Sıradaki iş bibo-bash (üç sapma) → bibo-market (iki) → tumble (bir).
2. **Başka bir referans seç.** Dörtlüden biri senin hedefin değilse söyle;
   bandı kalan karelerden yeniden türetirim.
3. **Bandı reddet.** Hedef dışarıdan gelsin — bir rakip oyunun karesini ver,
   onu ölçüp bandı ondan kurarım.

Onaya kadar `lookdev.py` **bilgi** verir, kapı olarak koşulmaz.

---

## 5. ⚠ RAKİP ÖLÇÜMÜ BANDI ÇÜRÜTTÜ (2026-10-16)

Sahibi 3. seçeneği seçti: *"hedef kareler internetten bulunacak."*
Beş rakibin **resmî Google Play** sayfasından 25 kare indirildi ve aynı
ölçütle ölçüldü.

> **APK indirilmedi.** Üçüncü taraf aynalarından paket indirip cihazda
> çalıştırmak yapmadığım şeylerden; yayıncının kendi mağaza görselleri
> hedef için zaten doğru referans.

### Önce afişler ayıklandı
25 karenin **10'u pazarlama görseliydi** (logo + karakter afişi + kolaj).
Onları hedef saymak afiş sanatından bant kurmak olurdu. Kontakt sayfasıyla
tek tek sınıflandı; **yalnız 15 ham oynanış karesi** ölçüldü.

### Sonuç

| | koyu | orta | açık | doygunluk |
|---|---|---|---|---|
| **Ham rakip** (15 kare) | **0,08** (0,00–0,28) | 0,32 | **0,59** (0,13–0,92) | 0,44 |
| **Bizim bant** (§1) | **0,51–0,62** | 0,25–0,40 | **0,08–0,24** | 0,41–0,64 |

**Orta ton ve doygunluk neredeyse aynı. Boşluk tamamen KOYU/AÇIK
ekseninde — ve tam tersiyiz.**

| rakip | koyu | açık | bizim eş | bizim koyu | bizim açık |
|---|---|---|---|---|---|
| Travel Town | %1 | %87 | bibo-market | %37 | %10 |
| Merge Mansion | %9 | %55 | bibo-market | %37 | %10 |
| Stumble Guys | %1 | %76 | bibo-tumble | %47 | %17 |
| Subway Surfers | %4 | %61 | bibo-dash | %51 | %23 |
| Dead Trigger 2 | %21 | %35 | night-hunt | %4 | %59 |

Beş türün dördünde **oyunlarımız pazar liderinden çok daha koyu.**
night-hunt tersine dönüyor — o rakibinden AÇIK, ama rakibi bilerek karanlık
bir zombi nişancısı, yani tür geleneğine uyan o.

### Merge karşılaştırması — en büyük boşluk
![](KARSILASTIRMA-merge.png)

Sayıların yanında üç somut fark görünüyor:
1. **Tahta değeri** — açık krem vs koyu lacivert
2. **Ürün/hücre oranı** — ürün hücreyi DOLDURUYOR vs hücrenin ~%40'ı
3. **Doluluk** — tahta dolu vs 48 hücrenin ~14'ü

Üçüncüsü oynatma turunun bulgusunu açıklıyor: *"dokuz üründen birini bile
tanıyamadım."* Rakipte ürün büyük, konturlu ve açık zemin üstünde;
bizde küçük, konturcuz ve koyu zemine karışıyor.

### ⚠ "Aydınlık" otomatik olarak "iyi" değildir
Parlaklık bir **tür geleneği**. Dead Trigger 2 bilerek karanlık ve türünde
doğru. Bulgunun söylediği şey şu: **dört oyunumuz kendi türünün
geleneğinin çok dışında.** Bu bir kusur değil, bir KARAR — ama şu ana
kadar verilmemiş bir karar.

---

## 6. GÜNCEL ÖNERİ

§1'deki bant **kendi alışkanlığımızı** tarif ediyor, pazarı değil.
İki seçenek:

- **A — Pazar bandına geç.** Hedef: koyu %0-28, açık %13-92 (tür başına).
  bibo-market, bibo-tumble, bibo-dash aydınlatılır. En çok iş, en çok
  pazar uyumu.
- **B — Tür başına ayrı bant.** Her oyun KENDİ rakibinin bandına çekilir:
  merge ve koşu aydınlık, nişancı karanlık. Daha doğru, daha az toptan.

**Önerim B.** Tek bir ev bandı dayatmak night-hunt'ı yanlış yere çekerdi;
ölçüm zaten türler arası farkın gerçek olduğunu gösteriyor.

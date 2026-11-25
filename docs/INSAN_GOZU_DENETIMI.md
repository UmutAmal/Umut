# İNSAN GÖZÜ DENETİMİ — büyük stüdyo ölçütüyle

**Bu belge hata avı değildir.** Hata avı `docs/ELLE_TEST_BULGULARI.md`de: orada soru
"çalışıyor mu". Burada soru **"yeterince iyi mi"** — ilk otuz saniye, okunabilirlik,
geri bildirim, ödül ritmi, çağdaş görsel standart.

## Yöntem

Her bulgu üç adımda ilerler ve üçü de kayda geçer:

1. **İzlenim** — gözle ne görüyorum, tek cümle.
2. **Ölçüm** — o izlenimin sayısı. Sayısı olmayan izlenim tartışmaya açıktır;
   sayısı olan düzeltilir ve düzeldiği kanıtlanır.
3. **Karar** — düzelt, ya da "kusur değil" diye kapat.

**Ölçüm izlenimi ÇÜRÜTEBİLİR.** Bu turda tam olarak bu oldu: aurora'nın
"PARMAĞINI KAYDIR" ipucunu soluk sandım, 1.49:1 ölçtüm — sonra fark ettim ki
o yazının nabız animasyonu var ve kareyi **sönük evresinde** yakalamışım.
Tam alfada **8.74:1**, yani WCAG eşiğinin iki katı. Kusur değildi; ölçüm
olmasa "düzeltip" bozacaktım.

---

## aurora-2048

### ✓ DÜZELTİLDİ — boş hücreler ızgara gibi okunmuyordu

**İzlenim:** 4×4 tahta bir ızgara değil, belirsiz koyu bir dikdörtgen.
Oyuncu taşın nereye gidebileceğini gözüyle kestiremiyor.

**Ölçüm (cihazda):**
```
boş hücre (30,35,59) · tahta zemini (18,27,52) → kontrast 1.10:1
```

**Neden koyulaştırmak çözmüyor:** tahta zemininin parlaklığı 0.011. Siyah %50
bindirme bile ancak 1.13:1 veriyor — o yönde tavan yok.

**Karar:** ağırlık kenara verildi. Dolgu hafif kaldı (beyaz 0.05 → 0.11),
belirgin bir **kenarlık** eklendi (beyaz 0.20, 2 px). Izgara çizgiyle okunuyor,
taşlar baskın kalıyor — dolguyu açmak hücreleri dolu taşa benzetirdi.

Önce/sonra kareleri yan yana konunca fark kesin: solda hücreler zemine
karışıyor, sağda 4×4 kafes bir bakışta sayılıyor.

### ⚠ TASARIM NOTU — beş düğmelik sıra (karar senin)

Skorun hemen altında beş eşit ağırlıkta düğme var: `NEU · ZURÜCK · MODUS ·
THEMA · TON`. Bunlar aynı boyda, aynı renkte ve tahtadan önce geliyor —
oyuncunun gözü oyuna varmadan önce beş seçeneğe çarpıyor. Büyük stüdyo kalıbı
ikincil eylemleri tek bir ⚙ ardında toplar, ekranda en çok bir birincil eylem
bırakır. Ayrıca `ZURÜCK` (geri al) ile `NEU` (yeni oyun) yan yana: biri hamleyi
geri alır, öteki tüm oyunu siler.

Bunu **kendi başıma değiştirmedim** — yayın öncesi arayüz yeniden düzeni senin
kararın. İstersen ⚙ altına toplarım.

### ✗ KUSUR DEĞİL — tahtanın çevresindeki boşluk

İlk bakışta "tahta ekranın %43'ü, üstte %39 altta %18 boşluk" diye not ettim.
Koda bakınca gördüm ki tahta **kare** ve genişlikten ölçekleniyor, başlığın
altındaki alana da ortalanıyor. 2048'de ızgara kare olmak zorunda; 18.5:9 bir
telefonda artan dikey alan kaçınılmaz. Yanlış alarmdı.

---

## night-hunt

### ✓ DÜZELTİLDİ — ekranın üçte biri boş kahverengi doku

**İzlenim:** ekranın altını kaplayan traverse dokusu düz, tekrarlayan ve
İÇİNDE HİÇBİR ŞEY YOK — ne oynanış ne derinlik. Oyun ince bir şeritte geçiyor,
altındaki kalın bant yalnız doku.

**Karar:** `ZEMIN_ALTI_PAY` 180 → 100. Kazanılan yer gökyüzüne gidiyor; uçan
düşmanlar (Hayalet Uçan, Vampir Tırmanan) zaten orada yaşıyor, yani alan oyunun
ihtiyacı olan yere geçti. Önce/sonra yan yana konunca fark kesin: bant kalın bir
slabdan ince bir şeride iniyor, gökyüzü ve silüet nefes alıyor, karakterler
kadrajda yukarı çıkıyor.

> **Ölçüm burada BAŞARISIZ oldu, dürüstçe not ediyorum.** Bandı otomatik ölçmek
> için iki ayrı renk sezgisi yazdım; ikisi de saçma sonuç verdi (biri "önce %2,
> sonra %9" dedi — gözün gördüğünün tam tersi). Traverse dokusunda parlak
> vurgular olduğu için renk eşiği tutmuyor. Kanıt olarak **yan yana kare**
> kullanıldı; uydurma bir sayı yazmaktansa ölçemediğimi yazıyorum.

### ✗ KUSUR DEĞİL — iki izlenim ölçümle çürüdü

* "Düşmanlar arka plandaki binalara karışıyor" → ölçüldü: **9.02:1**. Vampirlerin
  beyaz yüzleri güçlü ayrım veriyor. Yanlış alarm.
* "Sağdaki yuvarlak düğmeler ekran kenarından kesiliyor" → ölçüldü: NACHLADEN
  dairesinin en sağ pikseli **x=2181**, ekran 2220. 39 px pay var, kesilmiyor.

---

## ÜRÜN DÜZEYİNDE EN AĞIR BULGU — dört oyun aynı oyun gibi görünüyor

Sekiz oyunun ilk açılış ekranları yan yana konunca şu çıkıyor: **bibo-dash,
bibo-market, bibo-tumble ve bibo-bash aynı menü şablonunu paylaşıyor.** Bulanık
bir 3B sahnenin üstünde koyu yuvarlak bir kart, sarı bir OYNA hapı, altında 3-5
tane birbirinin aynı koyu hap. Aynı köşe yarıçapı, aynı tipografi ağırlığı, aynı
oran, aynı yerleşim. Değişen tek şey başlık ve arka planın rengi.

Bu bir cila sorunu değil, **kimlik sorunu**. İki oyunu birden indiren oyuncu aynı
ekranı iki kez görüyor ve "bunlar aynı şablondan çıkmış" diye okuyor — ki doğru.
Büyük stüdyolar ortak ZANAAT paylaşır, ortak EKRAN paylaşmaz: Clash, Brawl ve
Hay Day aynı özenle yapılmıştır ama hiçbiri ötekinin menüsü değildir.

Bunu **kendi başıma yeniden tasarlamadım**: dört oyunun kimliği senin ürün
kararın ve yanlış yöne saatler harcamak istemiyorum. Kanıt olarak altı oyunun
ilk açılış kontakt sayfası gönderildi.

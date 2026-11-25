# SIRA VE SÜRE — ne, hangi sırayla, ne kadar

**Tarih:** 2026-10-14 · **Sebep:** *"kafana göre bir şeyler yaptın yine ama bana
hiç sıra süre açıklamıyorsun."* Haklı eleştiri. Bu belge sıranın tek kaynağı.

**Süre birimi: İŞ BLOĞU** = benim bir çalışma turum. Takvim günü vermiyorum,
çünkü süreyi benim hızım değil senin onay beklediğin noktalar belirliyor.
Onay gerektiren adımlar ✋ ile işaretli.

---

## 0. DURUM — sekiz oyun, görsel yüzey modeli

Gerçek ölçüm (2026-10-14, `find`/`grep` taraması):

| oyun | boyut | glb | gdshader | stilize çağrısı | görsel borç |
|---|---|---|---|---|---|
| bibo-bash | 3B | 881 | 1 | **✓ bugün kuruldu** | kalan: temas gölgesi |
| **bibo-dash** | 3B | 642 | **0** | **✗ YOK** | **en büyük tek açık** |
| bibo-market | 3B | 343 | 3 | ✓ | temas gölgesi |
| bibo-tumble | 3B | 568 | 3 | ✓ | temas gölgesi |
| night-hunt | **2B** | 0 | 0 | — (ilgisiz) | 2B stil katmanı |
| okey-classic | **2B** | 0 | 0 | — (ilgisiz) | 2B stil katmanı |
| aurora-2048 | 2B | 0 | 6 | — | yok (kendi kimliği var) |
| card-royale | 2B | 0 | 6 | — | yok (kendi kimliği var) |

### ⚠ KENDİ PLANIMI DÜZELTİYORUM

Sıkıştırmadan önceki son cümlem *"bibo-dash ve night-hunt'a aynı taşımayı
yapacağım"* idi. **night-hunt için bu yanlıştı.** Tarama gösteriyor: night-hunt'ta
0 glb, 0 Node3D dosyası var — oyun tamamen 2B. 3B toon gölgelendiricisinin
orada uygulayacağı bir yüzey yok. Taşısaydım 0 mesh dönüşür, sayaç 0 yazar,
ben "taşıdım" derdim ve hiçbir şey değişmezdi. Bu deponun en pahalı kusur
sınıfının tam örneği: *hiçbir şey yapmayan çağrı yolu.*

night-hunt ve okey-classic 2B olduğu için stil borçları **ayrı bir iş**
(adım 5) — aynı kaldıraç değil.

---

## 1. SIRA

Bağımlılığa göre dizildi. Bir adımın neden o sırada olduğu yazılı.

### Adım 1 — HEDEF KARE ✋ · 1 blok
`docs/lookdev/` yok. Yani bugüne kadar hiçbir cila işinin **kabul ölçütü**
olmadı: kapılar "kusurlu mu" diye soruyor, "stilde mi" diye sormuyor. Bu
yüzden cila işi hiç bitmiyor — bitiş çizgisi tanımsız.

- **Ne yaparım:** tek oyundan (bibo-bash) tek kare seçip üç varyant üretirim;
  ışık, gölge tonu, kenar, palet farklı. Üçünü yan yana koyarım.
- **Senin işin:** birini seçmek. "Bu" demen yeter.
- **Bitti tanımı:** `docs/lookdev/HEDEF_KARE.png` + onaylanmış sayısal ayar.
- **Neden ilk:** adım 3, 4 ve 5'in hepsi bu kareye nişan alacak. Bu olmadan
  yaptığım her cila işi tahmin olur — son üç haftanın özeti budur.

### Adım 2 — PALET DOSYASI · 1 blok
Onaylanan kareden 8+2 renk çıkarılır, oyun başına `palet.json`. Kapı: sahnedeki
renklerin %80'i palette olmalı. Bugün böyle bir kısıt yok, bu yüzden her yeni
prop paleti biraz daha dağıtıyor.

- **Bitti tanımı:** `games/<oyun>/art/palet.json` + `tools/qa/palet.py` kapısı,
  karşı sınamayla (paletsiz renk koyup kapının düştüğü görülerek).

### Adım 3 — bibo-dash STİLİZE TAŞIMA · 1 blok
Kanıtlanmış kaldıraç: aynı taşıma bibo-bash'te 6151 mesh dönüştürdü ve
depoda market/tumble'da zaten çalışıyor. 642 varlık düz Lambert ile çiziliyor.

- **Bitti tanımı:** dönüşen mesh sayısı > 0 **ve** öncesi/sonrası karesi
  yan yana, yolun/zeminin rengi bozulmamış (bash'te mavileşmişti).

### Adım 4 — TEMAS GÖLGESİ / AO · 2 blok
*"Nesneler havada duruyor"* hissinin teknik sebebi: hiçbir 3B oyunda temas
gölgesi yok. Toon gölgelendirici yüzeyi düzeltti ama nesneyi zemine
BAĞLAMIYOR. Dört 3B oyunun hepsinde aynı eksik.

- **Bitti tanımı:** `figureground` figür-zemin ayrımı ölçülebilir artmış,
  kare üstünde her prop'un altında gölge görünür.
- **Neden 4. sırada:** gölgenin rengi ve yoğunluğu adım 1'de onaylanan
  kareden gelir; önce yaparsam iki kez yapmam gerekir.

### Adım 5 — 2B STİL KATMANI (night-hunt · okey-classic) · 2 blok
3B kaldıracı burada geçersiz. 2B'de karşılığı: paletten gelen zemin/figür
değer ayrımı, kenar vurgusu, derinlik için katman bulanıklığı.

- **Bitti tanımı:** iki oyunun karesi logosuz hâlde birbirinden ve
  rakiplerden ayırt edilebilir.

### Adım 6 — AÇIK KUSURLAR · 1 blok
1. bibo-bash'te oyuncu karede **yere serilmiş** görünüyor (muhtemelen benim
   doğum-temizliği değişikliğim onu dayandığı nesneden mahrum bıraktı).
2. bibo-bash'te prop'lar hâlâ havada (birleşik AABB denemem geri alındı).
3. okey-classic `clear_selection()` düzeltmesi **derlendi ama cihazda
   doğrulanmadı** — tekrar oynatma Android ana ekranına düşmüştü.

### Adım 7 — SES YÜKSEKLİĞİ · 1-2 blok
`ses_olcum.py` var ama sekiz oyunun ses varlıkları **−16 LUFS / −1 dBTP**
yayın standardına göre hiç taranmadı. *"Cılız ses"* şikâyetinin ölçülebilir
kısmı burada.

### Adım 8 — MAĞAZA KARELERİ · 1 blok
7 oyun Play'in önerdiği 4 kareye çıkmak için 1-2 Türkçe kare eksik. Tarifler
hazır, `--dil tr` ile koşmak gerekiyor.

---

---

## 1b. DURUM GÜNCELLEMESİ — 2026-10-15

| adım | durum |
|---|---|
| **1 — hedef kare** | ✅ **YAPILDI, onayın bekleniyor.** Hedef icat edilmedi, deponun en güçlü dört karesinden ölçülerek türetildi. Kapı: `tools/qa/lookdev.py` (9/9 kendini sınama). Belge: `docs/lookdev/README.md`. Dört oyun EVDE, dört oyun DIŞARIDA. |
| 2 — palet dosyası | açık; **hedef kare onaylanmadan yapılmaz** — palet ondan türeyecek |
| 3 — bibo-dash stilize | ✅ yapıldı (unutulamaz kapı; segment başına 22-43 yüzey) |
| 4 — temas gölgesi / AO | açık |
| 5 — 2B stil katmanı | açık (night-hunt · okey-classic) |
| 6 — açık kusurlar | ✅ oynatma turunda üç oyunda bulundu ve düzeltildi |
| **7 — ses LUFS** | ✅ **KAPANDI.** 1404 dosya ölçüldü, **0 bütçe dışı**. Kapsam doğrulandı: depoda 1404 ses dosyası var, 1404'ü de ölçüldü. |
| **8 — mağaza kareleri** | ✅ **KAPANDI.** 8/8 oyunda 4+ Türkçe kare, hepsi içerik denetiminden geçti (ayrıntı %8,9-25,6). Kapı 0 eksik · 0 uyarı. **Yol boyunca araçta ve kapıda boş-kare kusuru bulundu ve ikisi de kapatıldı.** |
| 9 — yayın (anahtar) | en sonda, sahibi kararı |

### Oynatma turu — tamamlandı
Sekiz oyunun sekizi de oynandı: `docs/oynatma/README.md`.
Üç oyunda gerçek kusur bulundu ve düzeltildi; biri (bibo-market) oyunu
**tamamen oynanamaz** hâlde tutuyordu ve on yedi kapı yeşildi.

## 2. SENDE OLAN İŞ — tek kalem

| iş | süre | neden ben yapamam |
|---|---|---|
| **İzlenen oynatma testi** | 20 dk / oyun | Oyunu oynayamam, eğlenceyi ölçemem. Protokol: `docs/OYNATMA_TESTI.md` |

Adım 1'in onayı da sende — ama o sadece "bu" demek.

**Yayın anahtarı (keystore) artık bu listede DEĞİL.** Sahibi kararı
(2026-10-14): *"yayın anahtarı sadece bitince alınacak."* Doğru sıra bu —
anahtar bir kapı değil, **son düğme**. Yayın hattı `--export-debug` ile 8/8
kanıtlandı; anahtar gelince tek fark `--export-release` olur. Bunu bir daha
engel olarak anmayacağım; adım 9 olarak en sona yazıldı.

### Adım 9 — YAYIN (en son, 1-8 bitince)
İmzalı AAB + mağaza gönderimi. Anahtar bu adımın ilk dakikasında alınır.

---

## 3. HER TURDA SANA NE SÖYLEYECEĞİM

Şikâyetin usule dairdi, o yüzden usul de yazılı olsun:

1. **Tur başında:** "Adım N üzerinde çalışıyorum" — numara bu belgeden.
2. **Tur sonunda:** adım ilerledi mi, bitti mi, tıkandı mı; tek satır.
3. **Sıra dışına çıkarsam ÖNCE sebebini yazarım.** Bugüne kadarki asıl
   kusurum bu: sıra yoktu, bu yüzden her iş eşit acil görünüyordu ve
   kafama göre seçiyordum.
4. **Bir adım sende tıkanırsa** bekleyip durmam — sıradaki bağımsız adıma
   geçerim ve neyin beklediğini söylerim.

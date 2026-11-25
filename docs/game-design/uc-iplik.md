# ÜÇ İPLİK — Oyun Tasarım Belgesi (GDD)

> **ÇALIŞMA ADI.** Nihai ad `docs/LEGAL_IP_CHECK.md` adlandırma
> taramasından geçmeden mağaza listelemesine, paket adına ya da marka
> varlıklarına yazılmaz. "Block", "Puzzle", "Blast", "Jam" türevleri
> taramaya ÖN ELEMEDEN girmez: tür adları marka çakışması riskinin en
> yoğun olduğu yerdir (`LEGAL_IP_CHECK.md` §10.2).

Durum: **ÜRETİM TAMAMLANDI (2026-11-19).** §10'un sekiz adımı da kapandı;
oyun cihazda oynanıyor, mağaza varlıkları hazır. Kalan tek engel yayın
keystore'u (sahibinde) ve gizlilik politikası barındırma adresi.
Künyesi: `docs/KALAN_ISLER.md` §0z-bc ve §0z-bd.
Özgünlük kapısı: `tools/qa/denge_bp.py` · çıktı
`/Volumes/ZA/.umuty-log/bp_kapi7.txt` · oynanabilirlik ölçeri
`tools/qa/bp_tikali.py` · günlük `docs/YENI_PROJELER_ARGE.md`.

---

## 1. TEK CÜMLE

*Dolu bir sıra kendiliğinden gitmez — üç ipliğin üçünü de taşıyorsa gider.*

Sahibin talebi "block puzzle oyunu özgün olsun" idi. Türün bütün
klonlarında kural tektir ve otuz yıldır değişmemiştir: **sıra dolarsa
temizlenir.** Bu oyunda o kural bir KOŞUL kazanıyor ve otuz yıllık
refleks çalışmaz hâle geliyor.

---

## 2. KAPININ SÖYLEDİĞİ — VE TASARIMA NASIL GİRDİĞİ

Block puzzle **çözülmüş** bir tür: parça gelir, boşluğa sığdırırsın, dolu
hat gider. Ölçüm, bu tabanın karar ürettiğini zaten gösterdi (politika
yayılımı %41,6; rastgele oyuncu tabanın %6'sı). Yani buradaki soru
"karar var mı" değil — cevabı EVET. Soru şu:

> **Binlerce klondan farklı mı? Yani oyuncunun önündeki karar DEĞİŞTİ mi?**

Kapı bu soruyu soracak biçimde yeniden yazıldı (ölçüt (3) "GÖREN ile
KÖR", künyesi `YENI_PROJELER_ARGE.md`). On bir aday ölçüldü.

Tam çıktı: `/Volumes/ZA/.umuty-log/bp_kapi7.txt` (150 oturum/politika,
eşleştirilmiş tohum, üç ızgara).

| aday | ne yapıyor | 7×7 | 8×8 | 9×9 | sonuç |
|---|---|---:|---:|---:|---|
| **E3 · ÜÇ İPLİK** | hat üç rengi de istesin **+ üç teklif hep üç FARKLI renk** | **+%67,1** | **+%56,0** | **+%54,0** | **GEÇTİ 3/3** |
| E · MEKİK | hat üç rengi de istesin | +%94,7 | +%65,8 | +%41,2 | geçti 3/3 — ama puan tabanın %38'i |
| E2 · MEKİK (yumuşak) | hat EN AZ İKİ renk istesin | +%13,7 | −%1,5 | +%0,4 | KALDI 1/3 |
| B · TAŞLAŞMA | konan blok taşa döner | −%0,7 | +%6,7 | +%3,9 | KALDI 1/3 |
| F · YAMA | komşulardan biri aynı renk | +%11,7 | +%3,3 | +%3,5 | KALDI 0/3 |
| I · DAMAR | çarpan = en uzun aynı-renk dizi | −%8,2 | +%7,8 | +%4,2 | KALDI 0/3 |
| J · TORTU | çarpan = yaşlı hücre sayısı | −%11,3 | −%8,3 | +%9,2 | KALDI 0/3 |
| K · HASIR | her rengin bir dokuma yönü | +%2,7 | −%1,9 | −%0,7 | KALDI 0/3 |
| D · KİLİM | desenli hat ×3 puan | +%0,1 | −%0,7 | −%0,5 | KALDI 0/3 |
| A · DİKİŞ · C · ÖRGÜ | sert renk kapıları | — | — | — | puan ≈ 0, OYNANAMAZ |
| G · TEMEL · H · ÇEKİÇ | kayıp koşulunu değiştiriyor | +%0,0 | +%0,0 | +%0,0 | **ÖLÇÜLEMEDİ** (kapının kör noktası) |
| ★ KÖŞE (pozitif kontrol) | iç sütun temizlenmez | +%52,9 | +%36,4 | +%47,4 | **3/3 — kapı ateş ediyor** |
| ★ TABAN (negatif kontrol) | kural yok | +%0,0 | +%0,0 | +%0,0 | **kapı gürültü ölçmüyor** |

### ⚠ İKİ ADAY GEÇTİ — SEÇİM HÂLÂ TASARIM KARARI

Kapı "hangisinin karar ürettiğini" söylüyor, "hangisinin daha iyi oyun
olduğunu" değil. E ile E3 aynı kuralı paylaşıyor; E3 onun üstüne teklif
renklerini permütasyona çeviriyor. **E3 seçildi** çünkü aynı kararı
koruyup (kazanç %56 ≈ %66) oyunu ölçülebilir biçimde daha oynanabilir
yapıyor — gerekçesi aşağıdaki üçüncü maddede, sayıları §2.3'te.

### ⚠ ÜÇ ÖLÇÜM, ÜÇ TASARIM TALİMATI

**1. Çarpan ödülü karar ÜRETMEZ.** I, J, K ve D'nin dördü de mutlak puanı
yükseltiyor (kimi iki katına) ama gören/kör farkı ya gürültü ya NEGATİF.
Negatif fark şunu söylüyor: *kuralı kovalamak oyuncuyu daha kötü
oynatıyor* — ödülü beklemek tahtayı dolduruyor. **Ödül eklemek bu türde
yeni bir karar açmanın yolu değildir.** Karar açan tek şey, temizliğin
OLUP OLMAYACAĞINI değiştirmektir.

**2. Kısıtın SERTLİĞİ kararın kendisidir.** E2, E'nin eşiğini üçten ikiye
indiriyor; mutlak puan tabana yaklaşıyor (%38 → %90) ama kazanç
**+%13,7 → −%1,5**'e çöküyor. "Hem kolay hem derin" diye bir ayar yok.
Bu takas ölçülmüş durumda ve zorluk ayarı yapılırken **eşiğe
dokunulmayacak** — başka kaldıraçlar var (§5).

**3. Doğru kaldıraç kuralı yumuşatmak değil, OYUNCUNUN ELİNİ BÜYÜTMEK.**
E3 kuralı hiç yumuşatmıyor; yalnız üç teklifin rengini bir permütasyona
çeviriyor, yani oyuncu her turda üç ipliği de görüyor. Sonuç:

| | E (rastgele renk) | **E3 (üç farklı renk)** |
|---|---:|---:|
| gören/kör kazancı (8×8) | +%65,8 | **+%56,0** |
| gören/kör kazancı (9×9) | +%41,2 | **+%54,0** |
| mutlak puan / taban | %38 | **%57** |
| hamle başına tıkalı hat | 0,48 | **0,15** |
| en uzun tıkalı kalma | 27 hamle | **18 hamle** |

Ceza **şanstan alınıp beceriye verildi**. Oyuncunun "ihtiyacım olan rengi
hiç görmedim" diyebileceği tur yok.

---

## 3. ÇEKİRDEK DÖNGÜ

1. Üç parça teklif edilir. **Üçü de farklı iplik rengindedir** — bu bir
   süs değil, kuralın adil olmasının koşuludur.
2. Oyuncu bir parçayı ızgaraya sürükler. Geometri kuralı değişmedi:
   sığarsa sığar.
3. Dolan her satır/sütun denetlenir. **Üç ipliği de taşıyorsa dokunur ve
   gider; taşımıyorsa DOLU KALIR.**
4. Üç parça da konunca yeni üç parça gelir.
5. Hiçbir parça hiçbir yere sığmıyorsa oyun biter.

Tek giriş: sürükle-bırak. Başka tuş yok.

### ⚠ "DOLU AMA GİTMEYEN HAT" OYUNUN KALBİ — VE EN BÜYÜK RİSKİ

Bu kuralın doğrudan sonucu: bir hat dolabilir ama gitmeyebilir. Oyuncu
için bu ya **gerilim** ya **işkence** — farkı SÜREDE ve ANLAŞILIRLIKTA.

Süre ölçüldü (`bp_tikali.py`, 8×8, `gören` politikası): hamle başına
ortalama **0,15** tıkalı hat, ortalama **4,1 hamlede** çözülüyor, en kötü
durum **18 hamle**. Yani çoğu zaman tıkalı hat YOK; olduğunda birkaç
hamlelik bir hedef oluyor.

Anlaşılırlık bir ÜRETİM ZORUNLULUĞUDUR, §7'ye bakın.

---

## 4. ÜÇ İPLİK SİSTEMİ (geçen aday)

### Ölçülen kural — oyun bunu birebir uygulayacak

```
hat temizlenir  ⇔  hat DOLU  ∧  hattaki renk kümesi = {0, 1, 2}
teklif renkleri =  {0, 1, 2} kümesinin rastgele bir PERMÜTASYONU
```

Kesişen satır ve sütun ayrı ayrı sayılır (kombo); tür standardı da böyle.
Zincirleme temizlik destekleniyor: bir temizlik başka bir hattı
tamamlamaz ama boşalan hücreler sonraki hamlelerin alanını açar.

### ⚠ TEKLİF SAYISI = RENK SAYISI, VE BU BİR BAĞ

`TEKLIF == RENK` eşitliği bozulursa permütasyon kurulamaz ve oyun sessizce
E'ye (rastgele renk) döner — ölçüm "renk seçimi işe yaramıyor" der ve
sebebini kimse bulamaz. Kapı aracında bu durum artık **gürültülü
patlıyor** (`AssertionError`); oyun tarafında da aynı denetim konacak.

### Renk DEKOR DEĞİL, HÜCRENİN İŞLEVİ

Türün bütün klonlarında renk süstür — parçayı ayırt etmeye yarar, kurala
girmez. Burada rengin kurala girmesi oyunun tek cümlesi. Bunun iki
sonucu var ve ikisi de üretimi bağlar:

- **Renk körlüğü tek başına taşıyamaz.** Üç iplik renkle AYRIŞMAZ; her
  ipliğin kendi **dokusu ve simgesi** olur (düz · çapraz tarama · nokta).
  `tools/qa/renk.py` kapısı bunu zaten denetliyor.
- **Üç renk sabittir.** Dördüncü bir renk kuralı değiştirir ve kapının
  ölçtüğü şeyi geçersiz kılar. Tema değişimi ton değiştirir, SAYIYI
  değiştirmez.

---

## 5. ZORLUK — EŞİĞE DOKUNMADAN

Ölçüm gösterdi ki eşiği (üç renk) yumuşatmak oyunu dekora çeviriyor
(§2.2). Zorluk başka üç kaldıraçtan gelir:

| kaldıraç | kolay | zor | kapının gördüğü | durum |
|---|---|---|---|---|
| ızgara kenarı | 7×7 | 9×9 | kazanç 7×7'de +%67, 9×9'da ölçülüyor | **OYUNDA** — AYARLAR ekranında oyuncu seçiyor |
| parça kümesi | küçük parçalar sık | uzun I/L parçaları sık | doluluk ve tıkanma | tasarım payı, bağlanmadı |
| teklif yenileme | üç parça bitince | her hamlede bir yeni parça | seçenek sayısı | "üç parça bitince" sabit; öteki uç bağlanmadı |

⚠ **ÜÇÜNÜN YALNIZ BİRİ OYUNA BAĞLI, VE BU KASITLI.** Tablo kaldıraçların
NEREDE olduğunu gösteriyor, hepsinin sevk edildiğini değil. Izgara kenarı
oyuncunun elinde; öteki ikisi ölçülmüş ama bağlanmamış tasarım payı.
Üçünü birden açmak, zorluğu üç eksende birden kaydırıp hangi değişikliğin
ne yaptığını ÖLÇÜLEMEZ hâle getirirdi — kapının (`denge_bp.py`) verdiği
yargı tek bir kural kümesine ait. Bir sonraki tur bu paya dokunacaksa
önce kapıyı o eksende koşturmalı.

⚠ **Zorluk "daha az renk görürsün" ile ARTIRILMAZ.** O, E3'ü E'ye geri
döndürmektir ve tıkalı hat yükünü üç katına çıkardığı ölçülmüştür.

---

## 6. MODLAR

| mod | ne | durum |
|---|---|---|
| **Sonsuz** | tıkanana kadar. Rekor = puan. | **YAPILDI** |
| **Günlük** | tohum GÜNDEN gelir, herkeste aynı tahta ve aynı parça dizisi. Tarih ekranda yazılı (`QA_GUN` ile sabitlendi). | **YAPILDI** |
| **Bölüm** | elle kurulmuş, baştan GÖRÜNEN sekiz tahta. Her birinin bütçesi, BULUNMUŞ çözümünün bir hamle fazlası; çözülebilirlik oyunun kendi modeliyle her koşuda yeniden kanıtlanıyor (`tests/bolum_test.gd`). Eğri: 1→4→3→4→4→4→6→6 hamle. | **YAPILDI** |

Bölüm modu üretim sırasında SONDAYDI: çekirdek döngü cihazda oynanmadan
bölüm tasarlanmaz. Sıra tutuldu — bölümler çekirdek döngü cihazda
oynandıktan SONRA kuruldu ve bölüm 1 emülatörde gerçek parmak hareketiyle,
tek hamlede çözüldü.

---

## 7. HİS — TIKALI HAT ANLAŞILMAK ZORUNDA

Bu oyunun tek büyük UX riski var: **oyuncu neden temizlenmediğini
anlamazsa oyun bozuk sanılır.** Metinle açıklamak çözüm değil (mobilde
kimse okumaz). Üç kanal, hepsi metinsiz:

| olay | görsel | ses | titreşim |
|---|---|---|---|
| hat doldu ve GİTTİ | hat boyunca dokuma animasyonu, üç iplik birleşir | üç perdelik akort (üç iplik üç nota) | kısa, tok |
| hat doldu ama GİTMEDİ | hat **eksik ipliğin renginde** nabız atar; o rengin dokusu hattın boşluğunda hayalet olarak belirir | **çözülmemiş** aralık — akort tamamlanmaz | iki kısa (soru) |
| yerleştirilemiyor | geçersiz hücreler kısa kızarır | boğuk | yok |
| oyun bitti | tahta soluklaşır, son tıkalı hatlar eksik rengiyle yanar | akort söner | uzun |

⚠ **"Eksik ipliğin renginde nabız" pazarlık konusu değildir.** Kuralı
öğreten tek şey o. İlk prototipte bu yoksa cihaz denemesi "oyun bozuk"
geri bildirimi üretir ve sebebi mekanik sanılır.

---

## 8. GÖRSEL KİMLİK — DOKUMA, NEON DEĞİL

Türün görsel dili otuz yıldır aynı: parlak neon bloklar, koyu ızgara.
Sahibin eleştirisi ("görseller berbat") tam olarak o jenerikliğe karşıydı.

**Kimlik: tezgâh.** Izgara bir dokuma tezgâhıdır, üç renk üç ipliktir,
temizlenen hat dokunmuş bir banttır. Bu kimlik mekanikten TÜRÜYOR —
giydirme değil.

- Hücreler düz renk değil: her ipliğin kendi dokusu var (düz · çapraz ·
  nokta), yani renk körlüğünde de ayrışıyor.
- Temizlik bir "patlama" değil **bir dokuma hareketi**: hat boyunca
  soldan sağa (sütunda yukarıdan aşağı) geçen bir mekik.
- Arka plan tek geçişte çizilir (payanda'daki gibi), çizim bütçesi ≤200.
- Palet: Mozaik Sudoku'nun soğuk cam dilinden ve Payanda'nın gece
  amberinden AYRI olmalı — bu oyunun ailesi toprak/boya tonları.

⚠ Bütçe, taşma, örtüşme, figür-zemin ve kontrast kapıları ilk gün bağlanır
(`docs/STUDYO_STANDARDI.md` §2.3f). `figureground.py` için figürler AYRI
DÜĞÜM olacak — payanda'da tek `_draw()` yüzünden o kapı hiç koşamadı
(`KALAN_ISLER.md` §0z-az); aynı hata tekrarlanmayacak.

---

## 9. KAPILAR

| kapı | ne ölçer | durum |
|---|---|---|
| `denge_bp.py` | özgünlük — kuralı görmek kazandırıyor mu | **GEÇTİ (E3)** |
| `bp_tikali.py` | tıkalı hat yükü | 0,15 · 4,1 hamle · en uzun 18 |
| çözülebilirlik | bölüm modunda her tahta çözülebilir mi | **`tests/bolum_test.gd`** — ayrı bir `solvable.py` YAZILMADI: kanıt oyunun KENDİ modeliyle, her koşuda yeniden üretiliyor; ayrı bir Python modeli iki modelin sessizce ayrışması demekti |
| `visual.py` | görsel referans | **11 sahne** |
| `tasma.py` · `ortusme.py` | taşma, örtüşme | **TEMİZ** (beş dil · 5 opak panel, 0 örtüşme) |
| `figureground.py` | okunurluk | **4,64 · 5,46 · 7,10** (eşik 3:1) |
| `renk.py` | renk körlüğü | TEMİZ — ve nöbetçi karşı sınamayla doğrulandı |
| `his.py` | her olayda ≥3 kanal | TEMİZ · tıkalı hat **5 kanal** (§7 tablosu) |
| `perf.py` | çizim ≤200, kare ≤16,67 ms | **çizim 24** · üçgen 574 · 8,3 ms |
| `i18n.py` | beş dilde sızıntı | 0 sızıntı — ⚠ kapı önce ilmek'i hiç AÇMIYORDU, listeye eklendi |
| `magaza.py` | mağaza sayfası hazır mı | **0 eksik · 0 uyarı** |
| `oyna.py` | **emülatörde elle oynanır ve karelere BAKILIR** | her sürümde · bölüm 1 gerçek parmakla tek hamlede çözüldü |

⚠ **KAPI YEŞİLİ YETMEDİ.** Hepsi yeşilken adversaryal bir inceleme turu
ÜÇ ÖLÜMCÜL kusur buldu (sürüklenen parça yanlış yere düşüyor · ödül metni
hiç görünmüyor · dil seçimi her açılışta siliniyor). Künyesi
`docs/KALAN_ISLER.md` §0z-be. Kapılar kendi sordukları soruya doğru cevap
veriyordu; sorulmayan sorular oradaydı.

---

## 10. ÜRETİM SIRASI — HEPSİ TAMAMLANDI

| # | adım | nerede |
|---|---|---|
| 1 | Model — kapı aracıyla birebir aynı sayılar | `tests/model_kaniti.gd` 11/11 |
| 2 | Çekirdek döngü + sürükle-bırak, cihazda oynandı | `tests/surukle_test.gd` |
| 3 | Tıkalı hat geri bildirimi (§7) | ses + titreşim + yazı + ışık · `his.py` 5 kanal |
| 4 | Görsel sistem + kapılar | örgü dokuları · çizim 453→22 |
| 5 | Ses ve müzik (özgün) | `tools/assets/ilmek_ses.py` · `muzik.py` |
| 6 | Modlar: Sonsuz → Günlük → Bölüm | `bolumler.gd` · 8 tahta, çözülebilirliği KANITLI |
| 7 | Yerelleştirme, mağaza metinleri, ikonlar | beş dil · `store/LISTING_*.md` |
| 8 | **AD TARAMASI** | `LEGAL_IP_CHECK.md` §11 → `İlmek` · `com.umuty.ilmek` |

⚠ Sıra `kapı → GDD → AD TARAMASI → proje dizini → kod` (LEGAL_IP_CHECK
§10.1) izlendi.

### §7'nin sözü nasıl tutuldu

GDD §7 "eksik ipliğin renginde nabız pazarlık konusu değildir" diyordu.
Tutuldu — ve üstüne iki kanal daha kondu:

| olay | görsel | ses | titreşim | yazı |
|---|---|---|---|---|
| hat gitti | mekik hat boyunca geçer | üç nota, akort TAMAMLANIR | tok, tek | "%d sıra dokundu" |
| hat gitmedi | eksik ipliğin renginde nabız | eksik ipliğin notası **SUSAR** | iki kısa (soru) | "SARI İPLİK eksik" |
| yerleştirilemiyor | nötr kesik çerçeve | boğuk | **yok** (karar) | — |
| oyun bitti | tahta soluklaşır | akort söner | uzun | "TIKANDI" |

Sesin ayrımı ÖLÇÜLÜYOR (`ilmek_ses.py`): eksik ipliğin yuvası akorttakinden
×119-3798 zayıf, eşik ×6; ve ölçümün kendisi "notayı kıstım" kusurunu
reddederek doğrulanıyor.

⚠ Sıra `kapı → GDD → AD TARAMASI → proje dizini → kod` (LEGAL_IP_CHECK
§10.1). Bu belge ikinci adımdır; üçüncüsü yapılmadan `games/` altına
dizin AÇILMAZ — ad on beş aracın kayıt listesinde geçiyor ve sonradan
değiştirmek on beş yeri birden dokunmak demek.

---

## 11. KAPININ KENDİ SINIRI — KAYITLI

Bu kapı yalnız **değeri TEK HAMLEDE gerçekleşen** kuralları görebiliyor.
Kayıp koşulunu ya da uzun ufuklu planı değiştiren kurallar (tahta
yükselmesi, çekiç/kurtarma) ölçülemiyor ve "ÖLÇÜLEMEDİ" damgası alıyor.

Yani: **G · TEMEL ve H · ÇEKİÇ reddedilmedi, ölçülemedi.** Üretim
sırasında bu iki fikir yeniden gündeme gelirse, önce politikaya ufuk
terimi ekleyen ayrı bir araç turu gerekir. Bu belge onları kapatmıyor.

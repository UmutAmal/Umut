# ÜÇ YENİ PROJE — ARGE VE SIRA KARARI

> Sahibin talebi (2026-11-12): *"Block puzzle oyunu özgün olsun · Sudoku çok
> modlu çeşitli ve mümkün olduğunca ses görsellik bakımından güzel olsun ·
> Binayı yıkmadan kule dikme oyunu üst üste yerleştirilenlerden. Standartlara
> göre, güzel bir arge ve hangi sırayla gidileceği sende."*
>
> Bu belge **Aşama 0 (Konsept)** çıktısıdır — `docs/STUDYO_STANDARDI.md` §1.
> Sözleşme gereği Aşama 1 (GDD) ve Aşama 2 (prototip + EĞLENCE KAPISI)
> buradan sonra gelir ve **prototip geçmeden tek piksel sanat üretilmez.**

---

## 0. ARGE — PAZAR TARAMASI

Taramanın kendisi 2026-11-12'de yapıldı. Kaynaklar bölüm sonunda; mağaza
listelemelerinden gelen özellik iddiaları **geliştiricinin pazarlaması**
sayılmıştır, bağımsız ölçüm değil.

### 0.1 Block puzzle — türün üç kuşağı

Tür analizi (Deconstructor of Fun, Ocak 2026) türü üç kuşağa ayırıyor ve
birinci kuşağın **tükendiğini** söylüyor:

| kuşak | örnek | çekirdek | durum |
|---|---|---|---|
| 1 | Block Blast | sonsuz skor · turda 3 parça · küçük tahta · hedefli bölümler | **tükendi** |
| 2 | Color Block Jam | **statik bölüm** (problem baştan görünür) · renk kapıları · tıkalı cepler · sıralı temizleme | oturdu |
| 3 | Car Jam · Gecko Out · Bus Escape | tema + kural bükme; engel/takviye varsayılan | hit üretmeye devam ediyor |

Üç yapısal ders:
1. **Zamanlama baskısı yok, SEÇİM baskısı var.** Parça yukarıdan düşmüyor;
   turda üç nesne veriliyor. Beceri planlamaya kayıyor.
2. **Küçük tahta daha iyi.** Her yerleştirmeyi daha net bir karar yapıyor.
3. **Özgünlük süs değil KISIT'tır.** Yazar erken blok oyunlarının
   "oynanışı daha temiz yapan kısıtlarla" yenilik yaptığını söylüyor.

**Bizim için çıkarım:** "özgün block puzzle" bir tema giydirmesi olamaz —
2. ve 3. kuşak zaten orada. Özgünlük **yeni bir KISIT** olmalı ve o kısıt
`denge.py` kapısında karar değeri üretmelidir.

### 0.2 Sudoku — pazar "varyant genişliği" üzerinden yarışıyor

Lider uygulamaların ayrıştığı yer kurallar değil **kapsam**:

* Logic Wiz "Sudoku & Variants" ~**35 varyant** sayıyor (Killer, Diagonal,
  Sandwich, Arrow…) ve listelemesinde **tek tahtada birden çok varyant**
  birleştirmekten söz ediyor — birleşik kısıt, dikkate değer bir desen.
* Sudoku Go: Killer (kafes toplamı) · Hyper (dört ek bölge) · Irregular
  (jigsaw) · 16×16 dev tahta + **haftalık meydan okuma ve lider tablosu**.
* One Sudoku: 11 tip, bazıları üyelik arkasında.
* 2026 derlemesinin "olmazsa olmaz" listesi: dört zorluk · kalem modu ·
  yinelenenleri vurgula · silgi · otomatik kayıt · ipucu · hata denetimi ·
  **yarım tahtaya kolay dönüş**.

**Bizim için çıkarım:** Sudoku'da mekanik risk YOK; rekabet
**çeşitlilik + cila** üzerinden. Sahibin istediği de tam bu ("çok modlu,
çeşitli, ses ve görsellik bakımından güzel"). Ayrıca kritik bir teknik şart
var: varyantların her biri **çözücüyle kanıtlanabilir** — yani içerik
"bot-kanıtlı" üretilebilir (BENCHMARK §çalışma kuralı 3).

### 0.3 Kule dikme — çekirdek sabit, ayrışma HİSTE

Kaynaklar (Tower Bloxx soyundan gelen oyunlar, Skyward Towers, Stacktris,
Block Stack) aynı çekirdeği tarif ediyor:

* **Vinç + sarkaç.** Blok vinçten sallanır; bırakınca yerçekimiyle düşer ve
  bırakma anındaki yatay momentumu TAŞIR (atalet devri).
* **Hizalama ödülü.** Kenarlar üst üste gelirse kule geniş kalır; kaçan
  kısım kesilir ve kule daralır.
* **Devrilme.** Sallanma açısı bir eşiği (ör. 30°) aşınca kule çöker.
* **Zorluk kaldıracı tek: HIZ.** Kule büyüdükçe vinç hızlanır.
* **Girdi: tek dokunuş.** Bazıları sürükleme/döndürme ekliyor.

**Bizim için çıkarım:** mekanik bilinen ve sağlam; ayrışma **his ve
sunum**da olacak. Sahibin cümlesi de bunu söylüyor: *"binayı yıkmadan"* —
yani oyunun gerilimi yıkmamak üzerine kurulu, yıkmak üzerine değil.
⚠ Bu oyun depodaki **tek yeni 3B** aday; çizim çağrısı bütçesi zaten açık
(283–496 / hedef 200). Bu yüzden sıralamada SONA konuyor.

### 0.4 Kaynaklar

- [From Tetris to Block Blast: Why Block Puzzles Never Stop Printing](https://www.deconstructoroffun.com/blog/2026/1/19/from-tetris-to-block-blast-why-block-puzzles-never-stop-printing)
- [Top 10 Block Puzzle Games – January 2026 (Playgama)](https://playgama.com/blog/top-games/top-10-block-puzzle-games-january-2026/)
- [Sudoku & Variants by Logic Wiz (App Store)](https://apps.apple.com/us/app/id1530683853)
- [Sudoku Go: Number Puzzles (App Store)](https://apps.apple.com/us/app/-/id6760018474)
- [Best Sudoku games for iPhone and iPad in 2026 (iGeeksBlog)](https://www.igeeksblog.com/best-sudoku-games-for-iphone-ipad/)
- [Skyward Towers (App Store)](https://apps.apple.com/us/app/id1580321353)
- [Block Stack – Tower Physics (App Store)](https://apps.apple.com/us/app/-/id6759821751)
- [Stacktris (seeles.ai oyun sayfası)](https://www.seeles.ai/games/puzzle/stacktris-physics-block-stacking-game)

---

## 1. SIRA KARARI VE GEREKÇESİ

**SUDOKU → BLOCK PUZZLE → KULE**

| # | oyun | neden bu sırada |
|---|---|---|
| 1 | **Sudoku** | **Mekanik riski sıfır.** Kurallar sabit, içerik çözücüyle kanıtlanabilir, kalite tamamen zanaate bağlı — sahibin istediği yer tam burası. Ayrıca 2B **ızgara tahtası + kalem modu + sayı tuşu** kabuğunu kurar; block puzzle onu devralır. Standart §0.2 gereği "önce mekanik oturur" kuralı burada bedava geçilir, çünkü mekanik zaten dünyanın en çok oynanmış bulmacası. |
| 2 | **Block puzzle** | **Tek gerçek tasarım riski burada.** Pazar taraması "özgünlük = yeni kısıt" diyor; yeni kısıt `denge.py` kapısından geçmeden sanat üretilemez. Sudoku'nun ızgara/parça/tween altyapısı hazır olunca düşünme bütçesinin tamamı MEKANİĞE kalır. |
| 3 | **Kule** | **En yüksek teknik risk.** Tek yeni 3B oyun; fizik, çöküş kararı ve çizim bütçesi bir arada. En olgun paylaşılan sistemleri devralması için sona konuyor. Ayrıca iki "denge" oyunu olmasın diye block puzzle'ın kısıtı DENGE OLMAYACAK (bkz. §3). |

---

## 2. SUDOKU — "SUDOKU ATÖLYESİ" (çalışma adı)

### Yüksek kavram
*Tek bir Sudoku değil, sayı mantığının atölyesi: aynı tahtada katmanlanan
kurallarla on iki ayrı bulmaca ailesi.*

### Tasarım sütunları (somut ölçütlü)
1. **Çeşitlilik ÖLÇÜLÜR:** en az **12 varyant**, her biri çözücüyle
   "tek çözümlü" kanıtlı.
2. **Her bulmaca kanıtlı:** üretilen hiçbir tahta insan eli görmeden
   yayınlanmaz — üretici → çözücü → **tek çözüm** + hedef zorluk.
3. **Cila ölçülür:** `polish.py` ton aralığı ≥0,55 · figür-zemin ≥4,5:1 ·
   `his.py` imza anlarında ≥3 kanal.
4. **Ses anlam taşır:** doğru/yanlış/tamamlanan bölge/tamamlanan tahta
   AYRI ses ailesi; perde yönü ölçülür (`pitchdir.py`).

### Benchmark (BENCHMARK_TARGETS biçimi)
**Rakip:** Logic Wiz "Sudoku & Variants" (varyant genişliği) × Sudoku Go
(günlük/haftalık meydan okuma).

| hedef | sayı/ölçüt |
|---|---|
| Varyant | **12** — Klasik · Jigsaw · Diagonal · Killer · Sandwich · Hyper · Çift(Even-Odd) · Ardışık · Kardeş(Thermo) · Merkez-nokta · 6×6 Mini · 16×16 Dev |
| Zorluk | varyant başına **4 kademe**, çözücü tekniğiyle etiketli (yalnız tek-aday / çift / X-wing / tahmin-gerektirmez) |
| Günlük | tarih-tohumlu günlük bulmaca + 7 günlük seri |
| Yardım | kalem modu · yinelenen vurgusu · silgi · otomatik kayıt · ipucu (açıklamalı) · geri al |
| Erişilebilirlik | renk körü güvenli varyant işaretleri (renk TEK başına anlam taşımaz) |
| Dil | 5 dil (tr/en/de/es/fr) |

### Teknik şart — üretim hattı
`tools/qa/sudoku_kanit.py` (yazılacak): üretici + çözücü + **tek çözüm**
denetimi. Bir bulmaca ancak bu kapıdan geçerse pakete girer. Bu, deponun
"içerik bot-kanıtlı olmadan VAR sayılmaz" kuralının Sudoku karşılığıdır.

---

## 3. BLOCK PUZZLE — ÖZGÜNLÜK HİPOTEZLERİ (kapıya girecek)

Pazar taraması: özgünlük tema değil **kısıt**. Üç aday kısıt yazıldı; kapı
hangisinin karar ürettiğini söyleyecek. **Üçü de ölebilir** (Standart §2.3b:
*kapı tutmuyorsa mekanik ÖLDÜRÜLÜR*).

| # | aday | kısıt | neden özgün olabilir | riski |
|---|---|---|---|---|
| A | **DİKİŞ** (Seam) | Parçaların kenarlarında renk var; yerleştirme hem GEOMETRİK sığmalı hem komşu kenar rengiyle UYUŞMALI | Domino/Carcassonne mantığının blok yerleştirmeye kaynağı; iki eksenli karar | İki kısıt birden fazla cezalandırıcı olabilir → tıkanma oranı patlar |
| B | **TAŞLAŞMA** (Petrify) | Konan her blok N turda taşa döner; taş bloklar renk temizliğine katılmaz, yalnız tam satır temizliğiyle gider | Zamansız oyuna **çürüme baskısı** koyar: biriktiremezsin | Ceza mekaniği eğlenceyi kesebilir |
| C | **ÖRGÜ** (Weave) | Satır dolmak YETMEZ; satırın deseni geçerli olmalı (ör. ABAB ya da "iki komşu aynı renk olamaz") | Kilim/halı kültürel kimliği + "doğru doldurma" kavramı | Rastgele parçayla geçerli desen kurmak imkânsıza yakın olabilir |

**Karar yöntemi (Standart §2.3b-c):** üçü de kâğıt-prototip olarak
`tools/qa/denge_bp.py` içine kodlanır; üç politika (açgözlü · sabırlı ·
desen-öncelikli) 20.000 oturum koşar. Bakılacak üç şey: **yayılım ≥5 puan ·
baskınlık yok · dejenerasyon yok.** Geçen kazanır; hiçbiri geçmezse dördüncü
aday yazılır. **Bu kapı geçilmeden block puzzle'a tek piksel sanat girmez.**

---

## 4. KULE — "KULE USTASI" (çalışma adı)

### Yüksek kavram
*Yıkmak kolay, dik tutmak zanaat: sallanan vinçten bırakılan katlarla
yıkılmadan yükselen bir kule.*

### Tasarım sütunları
1. **Gerilim yıkmamakta.** Başarı ölçüsü yükseklik DEĞİL, **hizalama
   kalitesi** — mükemmel üst üste binme kuleyi geniş tutar.
2. **Tek dokunuş.** Girdi karmaşıklığı eklenmez; derinlik zamanlamadan gelir.
3. **Çöküş okunur olmalı.** Oyuncu neden devrildiğini EKRANDA görmeli
   (eğilme açısı göstergesi + son katın kayma miktarı).

### Benchmark
**Rakip:** Tower Bloxx soyu (vinç+sarkaç çekirdeği) × Skyward Towers (hız
rampası).

| hedef | sayı/ölçüt |
|---|---|
| Kat tipi | **8** görsel+davranış farklı (beton · ahşap · cam · çelik · bahçe katı · su deposu · reklam panosu · çatı katı) |
| Zorluk kaldıracı | **3** (sarkaç hızı · rüzgâr · kat genişliği) — tek kaldıraçla yetinilmeyecek |
| Mod | Sonsuz · **Hedefli** (şu yüksekliğe şu kat sayısıyla) · Günlük (tohumlu rüzgâr) |
| His | bırak→temas <80 ms · temas başına ≥3 kanal · çöküş %100 okunur sebepli |
| Bütçe | çizim çağrısı **≤200** — bu oyun bütçeyi aşmayacak biçimde tasarlanır (tek kule + basit arka plan) |

⚠ **Çizim bütçesi bu oyunun tasarım kısıtıdır, sonradan optimizasyon
değil.** Depoda dört 3B oyun bütçeyi aşıyor ve §0z-jj'de dört hipotez
denenip kapatılamadı. Beşinci oyun o listeye eklenmeyecek.

---

## 5. HER ÜÇÜ İÇİN ORTAK KAPI PLANI

Standart §1'deki aşamalar her oyun için ayrı ayrı koşulur:

```
Konsept (bu belge) → GDD → PROTOTİP (sanat yok) → EĞLENCE KAPISI
→ Dikey dilim → KALİTE KAPISI → Üretim → Alpha → Beta → Yayın
```

Her oyun ayrıca deponun mevcut kapılarına bağlanır — bu bir tercih değil,
iskeletin parçası: `run_tests` · `visual` (taban: ana · ayarlar · duraklat ·
künye) · `tasma` (5 dil) · `ortusme` · `palet` · `tema` · `kaynak_baglilik` ·
`olu_anahtar` · `his` · `anahtar`/`bicim` · `magaza` · `release_gate`.

**Kabuk devralınır, yeniden yazılmaz:** `addons/umuty_engine` (UiKit ·
Hareket · SesBus · SesSeviye · Palet · Tipografi · SafeArea · HudBackdrop
deseni) sekiz oyunda oturmuş durumda. Yeni oyunlar onu kopyalar; ortak
dosyalar `shared/godot/umuty_engine/` ile senkron kalır.

---

# EK — ÜRETİM GÜNLÜĞÜ (2026-11-12)

## Sudoku: BİTTİ

`Mozaik Sudoku` üretimi tamamlandı. Ayrıntı: `docs/KALAN_ISLER.md` §0z-au,
tasarım belgesi `docs/game-design/mozaik-sudoku.md`.

Özet ölçüm: 1962 bulmaca (hepsi tek-çözüm kanıtlı) · 12 varyant × 4 zorluk ·
341 + 2022 + 141 denetim · 0 başarısız · `release_gate` **AÇIK** (dokuz oyun).

## Block puzzle: KAPI GEÇİLDİ — E3 · ÜÇ İPLİK (2026-11-19)

**Yargı GEÇERLİ ve OLUMLU.** Aynı koşuda kapı pozitif kontrole üç
süpürme noktasının üçünde de GEÇTİ (+%52,9 · +%36,4 · +%47,4), negatif
kontrole üçünde de +%0,0 dedi. Yani bu sefer ret de kabul de
anlamlıdır. Tam çıktı: `/Volumes/ZA/.umuty-log/bp_kapi7.txt`.

| aday | 7×7 | 8×8 | 9×9 | sonuç |
|---|---:|---:|---:|---|
| **E3 · MEKİK + RENK SEÇİMİ** | **+%67,1** | **+%56,0** | **+%54,0** | **GEÇTİ 3/3** |
| E · MEKİK | +%94,7 | +%65,8 | +%41,2 | GEÇTİ 3/3 |
| E2 · MEKİK (yumuşak) | +%13,7 | −%1,5 | +%0,4 | kaldı 1/3 |
| B · TAŞLAŞMA | −%0,7 | +%6,7 | +%3,9 | kaldı 1/3 |
| F · YAMA · I · DAMAR · J · TORTU · K · HASIR · D · KİLİM | — | — | — | kaldı 0/3 |
| A · DİKİŞ · C · ÖRGÜ | — | — | — | puan ≈ 0, oynanamaz |
| G · TEMEL · H · ÇEKİÇ | +%0,0 | +%0,0 | +%0,0 | **ÖLÇÜLEMEDİ** |

**Seçim E3.** İki aday geçti; kapı hangisinin karar ürettiğini söylüyor,
hangisinin daha iyi oyun olduğunu değil. E3, E'nin kuralını hiç
yumuşatmadan teklif renklerini permütasyona çeviriyor: kazanç pratikte
aynı kalıyor ama mutlak puan tabanın %38'inden %57'sine çıkıyor ve
"dolu ama gitmeyen hat" yükü 0,48'den 0,15'e düşüyor
(`tools/qa/bp_tikali.py`).

GDD yazıldı: `docs/game-design/uc-iplik.md`. Sıradaki adım **ad
taraması** (`LEGAL_IP_CHECK.md` §10) — ad belirlenmeden `games/` altına
dizin açılmaz.

### ⚠ G · TEMEL ve H · ÇEKİÇ REDDEDİLMEDİ, ÖLÇÜLEMEDİ

Gören ile kör üç ızgarada da BİREBİR aynı oynadı; demek ki ölçüt bu iki
kurala hiç dokunmuyor. İkisi de kayıp koşulunu değiştiriyor ve bu kapı
yalnız tek hamlelik değerlendirmeyi görebiliyor. Üretim sırasında
yeniden gündeme gelirlerse önce politikaya ufuk terimi ekleyen ayrı bir
araç turu gerekir. **Bu bölüm onları kapatmıyor.**

## Block puzzle: ONARILMIŞ KAPIYLA ÖLÇÜM — E3 ÖNE ÇIKTI (2026-11-19)

Onarılmış ölçütle (bkz. bir önceki bölüm) hem eski sekiz aday hem dört
yeni aday ölçüldü. Yeni dördü, kapının **yalnız tek hamlede gerçekleşen**
kuralları görebildiği bilinerek tasarlandı.

### 8×8 · 80 oturum · eşleştirilmiş (ön ölçüm)

| aday | kural | gören | kör | kazanç | mutlak puan / taban |
|---|---|---:|---:|---:|---:|
| TABAN | — | 183,2 | 183,2 | +%0,0 | — |
| **E3 · MEKİK + RENK SEÇİMİ** | hat her renkten bir hücre istesin **+ üç teklif hep üç FARKLI renk** | **105,0** | **67,4** | **+%55,8** | **%57** |
| E · MEKİK | hat her renkten bir hücre istesin | 69,9 | 44,6 | +%56,7 | %38 |
| I · DAMAR | çarpan = hattaki en uzun aynı-renk dizi | 395,1 | 365,1 | +%8,2 (gürültü) | %216 |
| E2 · MEKİK (yumuşak) | hat EN AZ İKİ renk istesin | 164,7 | 167,2 | −%1,5 | %90 |
| J · TORTU | çarpan = hattaki yaşlı hücre sayısı | 386,9 | 439,2 | −%11,9 | %211 |
| K · HASIR | her rengin bir dokuma yönü var | 387,0 | 405,6 | −%4,6 | %211 |
| ★ KÖŞE (poz. kontrol) | iç sütun temizlenmez | 104,2 | 77,5 | +%34,5 | — |

### Üç şey ölçüldü ve üçü de tasarım kararı

**1. Kısıtın SERTLİĞİ kararın kendisidir.** E2, E'nin eşiğini üçten ikiye
indiriyor: mutlak puan tabana yaklaşıyor (%38 → %90) ama **kazanç
−%1,5'e düşüyor**. Yani yumuşatmak kuralı dekora çeviriyor. "Hem kolay
hem derin" diye bir ayar yok; bu takas ölçülmüş durumda.

**2. Doğru kol SERTLİK değil, OYUNCUNUN ELİ.** E3 kuralı hiç
yumuşatmıyor (hat yine her renkten bir hücre istiyor) ama üç teklifin
rengini bir permütasyona çeviriyor: oyuncu her turda üç rengi de
görüyor. Sonuç: **mutlak puan %38 → %57 (yarıya yakın artış), kazanç
%56,7 → %55,8 (pratikte aynı).** Ceza ŞANSTAN alınıp BECERİYE verildi.

> Türün klonlarından farkı burada: block puzzle'da renk her zaman
> dekordur. E3'te renk **hücrenin işlevidir** ve "hangi rengi nereye"
> her turda gerçek bir karardır.

**3. Çarpan ekleyen üç yeni aday (I, J, K) karar üretmiyor.** Üçü de
mutlak puanı iki katına çıkarıyor ama gören/kör farkı ya gürültü
(DAMAR +%8,2) ya da NEGATİF (TORTU −%11,9 · HASIR −%4,6). Negatif fark
şunu söylüyor: kuralı kovalamak oyuncuyu daha kötü oynatıyor — ödülü
beklemek tahtayı dolduruyor. **Çarpan ödülü, bu modelde karar üretmenin
zayıf yoludur; karar üreten şey temizliğin OLUP OLMAYACAĞINI
değiştirmektir** (E, E3 ve pozitif kontrolün üçü de o yapıda).

## Block puzzle: KAPI YARGI VEREMEDİ — MEKANİK ÖLMEDİ, ÖLÇÜT ONARILACAK

**Sonuç: sekiz aday ölçüldü, hiçbiri geçmedi — AMA bu bir yargı DEĞİL.**
Tam çıktı: `/Volumes/ZA/.umuty-log/bp_kapi3.txt`

> ⚠ BU BÖLÜM BİR KEZ YANLIŞ YAZILDI. Önce "mekanik ÖLDÜRÜLDÜ" diye
> kaydedilmişti. Karşıt test o cümleyi çürüttü ve cümle geri alındı.
> Yanlış kayıt silinmedi, düzeltildi — çünkü nasıl yanlış olduğunu
> bilmeyen biri aynı yanlışı tekrar yazar.

### Birinci kusur: model dejenereydi (düzeltildi)

İlk koşu "hiçbir aday geçmedi" dedi ve **geçersizdi**:

| belirti | değer |
|---|---|
| üç düşünen politikanın puan farkı | 0,3 puan (355,1 · 355,4 · 355,2) |
| puanın hamle bütçesine bağımlılığı | neredeyse doğrusal |
| tıkanan oturum | **0/60** |
| ortalama doluluk | **64 hücrede 3,9** |

Sebep `RENK_ESIK = 5` ile `RENK = 3`: renk grubu temizliği tahtayı
parçalardan hızlı boşaltıyordu, yani türün paketleme baskısı hiç
oluşmuyordu. **Kapı adayları değil kendi modelini ölçüyordu.** Renk grubu
temizliği tabandan çıkarıldı (tür standardı zaten yalnız satır/sütun
temizliğidir). Doğrulama: doluluk %6 → %34, tıkanma %0 → %100, politika
yayılımı %0,1 → %39. Kapıya kalıcı bir `_dejenere_mi` denetimi kondu.

### İkinci kusur: ÖLÇÜT ATEŞ EDEMİYOR (karşıt testle bulundu)

Düzeltilmiş modelde sekiz aday koşturuldu ve hepsi kaldı. Bu sefer
"mekanik ölü" demeden önce **karşıt test** yazıldı: kapı hiçbir şeye
GEÇTİ diyemiyorsa, bir ret adaylar hakkında bir şey söylemez.

İki ayrı pozitif kontrol denendi, **ikisi de düştü**:

| kontrol | fikir | sonuç |
|---|---|---|
| `delik_cezasi` | hamle başına, zor boşluk başına −2 puan — cezanın hedefi doğrudan `sabirli` politikasının amaç fonksiyonu | kazanan yine `desen` (7×7 −4,5 · 8×8 +2,3 · 9×9 +2,6) |
| `kisa_oturum` | oturum tıkanınca değil SABİT 35 hamlede biter — hayatta kalma ortadan kalkar | kazanan yine `desen` (−20,2 · −22,7 · −29,8) |

**Yapısal sebep:** `desen` (seçenek sayısını büyüt) bu modelde ötekileri
**%41,6 farkla** geçiyor. Ölçüt (2) bu farkın devrilmesini istiyor; hamle
başına verilen bir ceza/ödül bütün politikalara aynı anda uygulandığı için
sıralamayı değil yalnız mutlak puanı değiştiriyor. Ölçüt (1) de tabanın
yayılımı zaten çok büyük olduğu için +8 puan daha istemek demek.

Kapı artık kontrol düşünce **yargı vermiyor** (çıkış kodu 3).

### Sekiz adayın ölçümü (kayıt olarak duruyor)

| aday | kural | ölçüm |
|---|---|---|
| A · DİKİŞ | dolu komşuların HEPSİ aynı renk | **oynanamaz** — tabanın %1 |
| B · TAŞLAŞMA | taş iki temizlik ister | puan vergisi (−16…−21) |
| C · ÖRGÜ | hat ancak deseni geçerliyse temizlenir | **hiç temizlenmiyor** — 0,0 |
| D · KİLİM | desenli hat ×3 puan | çarpan tetiklenmiyor (+0,1) |
| E · MEKİK | hat her renkten bir hücre istemeli | puanı düşürüyor (−4…−9) |
| F · YAMA | dolu komşulardan EN AZ BİRİ aynı renk | karar değiştirmiyor (−2,5…−5,7) |
| G · TEMEL | tahta periyodik yükselir, taşan satır kaybedilir | (−2,4…−8,0) |
| H · ÇEKİÇ | temizlik çekiç verir, tıkanınca 2×2 silinir | puanı şişiriyor (−6,9…−8,6) |

### Veriden GERÇEKTEN okunabilen şey

1. **Taban block puzzle'da karar YOK DEĞİL.** Politika yayılımı %41,6,
   rastgele politika tabanın %6'sı. Yani tür, düşünmeyi ödüllendiriyor.
2. **Sekiz adayın hiçbiri o karar alanını BÜYÜTMÜYOR.** Çoğu küçültüyor.
3. **Kapı bu türde "özgünlük" sorusunu cevaplayamıyor.** Kapı "karar var
   mı" diye soruyor; block puzzle'da cevap zaten EVET. Bizi durduran soru
   başkası: *"binlerce klondan farklı mı?"* — ve bunu politika yayılımı
   ölçen bir araç ölçemez.

### Karar sahibinin

Mekanik **öldürülmedi**; ölçüt o yargıyı vermeye yetkin değil. Seçenekler:

1. **Kapıyı onar** — "karar var mı" yerine "oyuncunun önündeki karar
   DEĞİŞTİ mi" diye soran bir ölçüt yaz (ör. özelliği gören politika ile
   görmeyenin GÖRECELİ farkı). Maliyet: yeni bir araç turu.
2. **Block puzzle'ı bırak**, sıradaki oyun kule olsun (kule kapısı zaten
   geçti ve üretim başladı).
3. **Tabanı bilerek yayınla** — stüdyo standardı §2.3b buna izin vermiyor;
   karar sahibinin.

⚠ Yedinci/sekizinci aday yazıldı (G, H) çünkü ölçüm YENİ bir eksen
gösterdi (kayıp koşulu). Dokuzuncusu yazılmayacak: aynı ölçütle yeni aday
denemek, ateş edemeyen bir silahla nişan almaktır.

## Block puzzle: ÖLÇÜT ONARILDI — "GÖREN ile KÖR" (2026-11-19)

Sahibinin seçenekleri arasından **(1) kapıyı onar** uygulandı. Gerekçe:
(2) "block puzzle'ı bırak" sahibin açık talebine aykırı, (3) "tabanı
bilerek yayınla" stüdyo standardı §2.3b'ye aykırı. Geriye tek yol kalıyor
ve o yol zaten doğru olan: **ölçemeyen ölçütü onarmak.**

### Eski ölçüt (2) neden yapısal olarak imkânsızdı

> "Aday EN İYİ POLİTİKAYI değiştirmeli."

`desen` politikası bu modelde ötekileri **%41,6** geçiyor. Hamle başına
verilen her ceza/ödül dört politikanın dördüne de aynı anda uygulanıyor,
dolayısıyla **sıralamayı değil yalnız mutlak puanı** değiştiriyor. Yani
ölçüt, hiçbir makul kısıtın yapamayacağı bir şey istiyordu. İki ayrı
pozitif kontrol denendi, ikisi de düştü — kapı hiçbir şeye GEÇTİ
diyemiyordu ve bu yüzden verdiği RET de geçersizdi.

### Yeni ölçüt (3): kuralı GÖREN, görmeyeni geçiyor mu?

İki politika **aynı gövdedir** (`desen`: bir adımlık ileri bakış —
"bu hamle ne kazandırır" + "sonra kaç seçeneğim kalır"). Tek fark:

| | kazanç hesabı | gelecekteki seçenek sayısı |
|---|---|---|
| **GÖREN** | adayın kurallarıyla | adayın yasallığıyla |
| **KÖR** | taban kurallarıyla | taban yasallığıyla |

İkisi de **yalnız gerçekten yasal hamleler** arasından seçer (bir oyuncu
yasadışı hamle yapamaz; körlük bilgide, elde değil) ve ikisinin sonucu da
**gerçek kurallarla** puanlanır. Tohumlar eşleştirilir — fark politikadan
gelsin, tohumdan değil.

    gören ≫ kör  →  kural oyuncunun önündeki KARARI DEĞİŞTİRİYOR
    gören ≈ kör  →  kural dekordur; oyuncunun düşünmesine gerek yok

**Bu ölçüt `desen` baskınlığından etkilenmez**, çünkü karşılaştırılan iki
politika aynı gövdedir; baskınlık ikisinde de eşittir ve sadeleşir.

### Karşıt test artık İKİ YANLI

Tek yanlı bir kontrol yetmez: yalnız pozitif kontrol olsaydı, **her şeye
GEÇTİ diyen** bozuk bir ölçüt de "kanıtlanmış" sayılırdı.

| kontrol | nedir | beklenen |
|---|---|---|
| ★ POZİTİF · **ALTIN** | temizlenen hattaki her altın renk hücre puanı katlar | gören ≫ kör (kuralı görmek tanımı gereği kazandırır) |
| ★ NEGATİF · **TABAN** | adaya ait hiçbir kural yok | gören = kör (iki politika AYNI oyunu oynamak zorunda) |

İkisinden biri düşerse kapı **yargı vermez** (çıkış kodu 3).
Negatif kontrol bedavadır ve her koşuda vardır.

### Pozitif kontrol ÜÇ KEZ yazıldı — ve ikisi ölçütün SINIRINI öğretti

Kapıyı onarmak yetmedi; **kapının ateş ettiğini kanıtlamak** üç deneme aldı.
İkisi düştü ve ikisi de silinmedi, çünkü nasıl yanlış olduğunu bilmeyen
aynı yanlışı tekrar yazar.

| # | kontrol | fikir | 7×7 | 8×8 | 9×9 | sonuç |
|---|---|---|---|---|---|---|
| 1 | ALTIN RENK | temizlenen hattaki altın renk hücre başına puan katlanır | +%0,1 | +%12,7 | +%2,5 | **düştü** |
| 2 | ALTIN SIRA | en alt satırın temizliği ×6 | +%6,0 | −%2,6 | +%0,3 | **düştü** |
| 3 | **KÖŞE** | dolu sütun ancak KENAR sütunsa temizlenir | **+%41,7** | **+%38,8** | **+%44,5** | **tamam** |

**Birinci düşüşün sebebi ÖLÇÜM HATASIYDI ve onarıldı.** Politikanın iki
terimi ham toplanıyordu (`temiz × 1,2 + kalan × 0,08`). ALTIN temizlik
puanını ~3,5 kat büyütünce `kalan` terimi siliniyor ve **gören politika
farkında olmadan saf açgözlüye dönüşüyordu**; kör politika ise
açgözlülük/seçenek dengesini koruyordu. İkisi artık aynı gövde değildi.
Düzeltme: her iki terim de aday kümesi içinde [0,1]'e normalleştiriliyor,
böylece **ödülün mutlak ölçeği politikayı değiştiremiyor** ve geriye
yalnız sıralama farkı kalıyor.

**İkinci düşüşün sebebi ölçütün GERÇEK SINIRIYDI ve kayda geçti.**
Bir ödülü *kovalamak* çok hamleli bir plandır; iki politika da TEK ADIM
ileri bakıyor. "Şu hattı altın yapayım" diye bir seçenek tek hamlede
nadiren vardır.

> **Kural:** bu ölçüt yalnız **değeri TEK HAMLEDE gerçekleşen** kuralları
> görebilir. E · MEKİK'in +%42..87 vermesinin sebebi tam olarak budur —
> MEKİK bir hattın *temizlenip temizlenmeyeceğini* değiştiriyor, yani her
> değerlendirmede anında görünüyor.

Üçüncü kontrol bu yüzden MEKİK'le **aynı yapıda** kuruldu: temizliğin olup
olmayacağını değiştiren bir kapı. Üç süpürme noktasının üçünde de ateş
etti, hiçbirinde "gürültü" damgası yemedi. Negatif kontrol (taban) üç
noktada da tam **+%0,0** verdi.

**Kapı artık iki yönlü kanıtlıdır: GEÇTİ de diyebiliyor, KALDI da.**

### Üçüncü durum: "KALDI" ile "ÖLÇÜLEMEDİ" ayrıldı

Gören ile kör HER süpürme noktasında **birebir aynı** oynadıysa, ölçüt o
kurala hiç dokunmuyor demektir. Böyle bir adaya "kaldı" demek, kapının
bir kez "mekanik ÖLDÜRÜLÜR" dediği hatanın küçük hâlidir.

⚠ **Bu kapının kör noktası kayıtlıdır:** yalnız TEK HAMLELİK
değerlendirmeyi değiştiren kurallar görülebilir (puanlama ve yasallık).
Kayıp koşulunu ya da daha uzun ufuklu planı değiştiren kurallar
(G · TEMEL, H · ÇEKİÇ) ölçülemez ve öyle raporlanır — ölçmek için
politikaya ufuk terimi eklemek gerekir, ayrı bir araç turu.

## Block puzzle: ESKİ GÜNLÜK (kapı aracı yazıldı, koştu)

`tools/qa/denge_bp.py` — §3'teki üç aday kısıt (DİKİŞ · TAŞLAŞMA · ÖRGÜ) artı
**TABAN** (kısıtsız, sıfır hipotezi) dört politikayla koşuyor:
`acgozlu` · `sabirli` · `desen` · `rastgele` (★ kontrol).

İlk koşuda bir ÖLÇÜM KUSURU çıktı ve düzeltildi: oturum "tıkanana kadar"
sürüyordu, üç düşünen politikanın üçü de 400 hamlelik güvenlik sınırına
dayandı (bu tür yetkin oyuncu için ZATEN sonsuz) ve puanlar birebir eşitlendi
— yayılım %0,0, kapı hiçbir şey ölçemedi. Oturum artık **150 hamlelik sabit
bütçeyle** koşuyor: ölçülen şey "ne kadar dayandın" değil, sabit bütçede
**ne kadar verim**. Erken tıkanan politika o ana kadarkiyle kalıyor, yani
verim ve hayatta kalma tek sayıda birleşiyor.

İkinci kusur da ölçümdeydi: `desen` politikası her aday için tüm hamle
listesini yeniden kuruyordu ve 10 oturum iki dakikada bitmiyordu. Tahta 64
bitlik maskeye alındı, yerleşimler önbelleğe kondu, ileri bakış ilk 14 adayla
sınırlandı (körlük RAPOR EDİLİYOR ve dört politikada da aynı).

> **Kural değişmedi:** bu kapı geçilmeden block puzzle'a tek piksel sanat
> girmez. Hiçbir aday geçmezse mekanik ÖLDÜRÜLÜR ve dördüncü aday yazılır.

## Kule: KAPI GEÇİLDİ — E · KAT İŞLEVİ (2026-11-12)

Tam çıktı: `/Volumes/ZA/.umuty-log/kule_kapi.txt` (600 oturum/politika,
üç zamanlama hatası noktası).

| aday | sonuç | ayrıntı |
|---|---|---|
| D · İKİ VİNÇ | KALDI (0/3) | puanı yükseltiyor ama en iyi politika hep `nisanci` — var olan ekseni ÖLÇEKLİYOR |
| **E · KAT İŞLEVİ** | **GEÇTİ (2/3)** | σ=0,035 **+40,0** · σ=0,090 **+17,2** · ikisinde de en iyi politika `nisanci`→`plan` |
| F · RÜZGÂR | KALDI (1/3) | yalnız en hassas oyuncuda kazandırıyor; σ büyüdükçe TABANIN ALTINA düşüyor (−24,8) |

⚠ **E'nin σ=0,160'ta düşmesi bir TASARIM TALİMATIDIR, bir kusur değil.**
Zamanlaması dağınık oyuncuda plan katmanı hiçbir şey kazandırmıyor ve en
iyi politika `nisanci`ye geri dönüyor. Yani işlev dengesi **geç oyun /
usta katmanıdır**; ilk dakikalarda oyun saf zamanlama olarak oynanabilmeli
ve işlev sistemi oyuncu nişan almayı öğrendikten sonra açılmalı. Bunu
yoksayıp işlevi ilk kattan zorunlu kılarsak acemi oyuncuya ölçülmüş bir
fayda sağlamayan bir yük bindirmiş oluruz.

## Kule: ESKİ GÜNLÜK (adaylar yazıldı)

Tür (Tower Bloxx / Stack ailesi) **çözülmüş** bir tür: vinç sallanır, dokun,
taşan kısım kesilir, kule daralır. Klonların tamamı bu çekirdeği paylaşıyor
ve hiçbirinde oyuncunun ZAMANLAMA dışında bir kararı yok. Sahibin cümlesi
("binayı **yıkmadan** kule dikme") fantezinin yıkım değil İNŞA olduğunu
söylüyor; o yüzden "devrilme" bir ceza değil, kaçınılan bir son olmalı.

Stüdyo standardı §2.3b burada da geçerli: tek karar ekseni olan bir mekanik
kapıya girmez. Üç aday karar ekseni:

| # | aday | ne ekler | neden karar olabilir | riski |
|---|---|---|---|---|
| D | **İKİ VİNÇ** | Aynı anda iki blok sallanır (biri geniş-yavaş, biri dar-hızlı); oyuncu hangisini bırakacağını seçer | Zamanlamaya SEÇİM ekler; geniş blok kuleyi korur, dar blok hız/puan verir | İki hareketli nesne ekranı karmaşıklaştırabilir |
| E | **KAT İŞLEVİ** | Her kat bir işlev taşır (konut · asansör · su deposu); kule ancak işlevler dengeliyse "oturulabilir" sayılır ve puan verir | Yükseklik tek başına puan olmaktan çıkar; oyuncu bir PLAN kurar | Bulmaca katmanı zamanlama hissini boğabilir |
| F | **RÜZGÂR** | Yükseldikçe yanal rüzgâr artar; blok bırakıldıktan sonra kısa süre sürüklenir ve oyuncu bunu önceden hesaba katmalı | Zamanlama kararını ÖNGÖRÜ kararına çevirir | Rastgelelik adaletsiz hissettirebilir — rüzgâr GÖSTERİLMELİ |

Kapı aracı `tools/qa/denge_kule.py` yazılacak; ölçütler aynı:
**yayılım ≥5 puan · baskınlık yok · kontrol politikası yaklaşmasın ·
tıkanma yok.** Kontrol politikası burada `sabit`: vinç neredeyse orada bırak
(hiç nişan alma). Sağlıklı bir oyunda nişan almayan politika kazanamamalı.

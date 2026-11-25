# bibo-market — Tasarım Belgesi (GDD)

> `docs/STUDYO_STANDARDI.md` §4 şablonuna göre. Bu belgeyi yazan, sonucun
> ilk fikre uyduğunu garanti eder (Playrix ekip lideri sorumluluğu).
>
> **Durum:** taslak — sahibi onayı bekliyor. Onaylanmadan Aşama 2 (prototip)
> başlamaz.

---

## 1. Oyun özeti

| alan | içerik |
|---|---|
| **Yüksek kavram** | Nine'den kalan köşedeki dükkânı, ürünleri birleştirerek mahallenin merkezine çevir. |
| **Tür / platform** | Birleştirme (merge) · tek tahta · sipariş panosu · enerji ekonomisi · Android + iOS |
| **Hedef oyuncu** | Kısa oturumlarda düzenleme ve tamamlama hazzı arayan oyuncu. Motivasyon haritası (Quantic Foundry): **Tamamlama · Tasarım · Keşif** |
| **Çekirdek fantezi** | *"Elimdeki dağınık şeyler benim düzenimle değerli bir şeye dönüşüyor."* |
| **Kapsam** | 12 bölge · 40+ zincir · 7 kademe · aynı anda 5 aktif jeneratör |

---

## 2. Tasarım sütunları — somut ölçütlerle

| sütun | somut ölçüt |
|---|---|
| **Her hamle bir seçimdir** | Oyuncunun önünde ortalama **≥2 farklı** yapılabilir hamle olacak (`denge.py`) |
| **Beklemek kazandırır** | Hemen birleştirmek hiçbir zaman tek başına en iyi olmayacak |
| **Ödül görünür mesafede** | İlk tepe ödül **≤3 gün** |
| **Tahta hiç kilitlenmez** | Tıkanma yaşayan oturum **≤%5**, sıfır-hamle açılış **%0** |
| **Dönüşüm anlatır** | Her zincir tek bir hikâye anlatır; oyuncu N+1'i **tahmin edebilir** |

---

## 3. Çekirdek döngü

```
tahtada eşya üret  →  HANGİSİNİ birleştireceğine karar ver
        ↑                          ↓
   enerji / sandık  ←  siparişi karşıla  →  bölge ilerler, yeni zincir açılır
```

**Karar anı burası:** oyuncu üç rakip siparişe bakar, tahtadaki yerine ve
enerjisine bakar, **hangisinden vazgeçeceğine** karar verir.

---

## 4. Ölçülmüş tanı — neden yeniden tasarlanıyor

Mevcut oyunun sabitleriyle **20.000 oturum** benzetildi (`tools/qa/denge.py`):

| ölçüt | bugün | eşik |
|---|---|---|
| ortalama eşzamanlı seçenek | **0,24** | ≥2,0 |
| en çok eşzamanlı seçenek | **2,50** | ≥4,0 |
| sıfır hamleyle açılan oturum | **%66,1** | %0 |
| tıkanma yaşayan oturum | **%100** | ≤%5 |
| ilk tepe ödüle süre | **19,7 gün** | ≤3 gün |

**Kritik bulgu — tahta değil, beklemenin değeri.** Parametreler tek tek
denendi:

| kurulum | ort. seçenek | ödüle gün |
|---|---|---|
| 25 hücre · 10 kademe *(bugün)* | 0,24 | 19,69 |
| **49 hücre** · 10 kademe | 0,25 | 19,69 |
| **63 hücre** · 7 kademe | 0,25 | 2,46 |

Tahtayı 25'ten 63'e çıkarmak seçenek genişliğini **değiştirmiyor** (0,24 →
0,25). Sebep: hemen birleştirmek her zaman en iyi olduğu sürece seçenek
birikmiyor. Zincir boyu ise ödül mesafesini doğrudan çözüyor.

**Rakip değişmezi:** Travel Town, oyuncu döndüğünde tahtayı **her zaman
%20-25 boş** tutar; ilk birleştirme saniyeler içinde olur. Bizde açılışların
%66'sı hamlesiz. Tam tersi.

---

## 4b. BENZETİMLE DOĞRULANMIŞ YAPILANDIRMA

> **Bu bölüm 2026-09-28'de baştan yazıldı.** Önceki sürümün sayıları
> `denge.py`'nin üç modelleme kusurundan geliyordu ve yanlıştı. Kusurlar ve
> nasıl yakalandıkları aşağıda; sonuçları saklamak, sonraki kararı aynı
> hataya davet etmek olurdu.

### Modelin üç kusuru ve nasıl görüldükleri

Tasarım uzayı taranırken (zincir boyu × aktif zincir × arz) tablo kendini
ele verdi: **boy 7, 8 ve 10 için — ve arz ×1,0 ile ×1,5 için — maks seçenek,
tıkanma ve doluluk BİREBİR aynı çıkıyordu.** Bir parametre sonucu hiç
değiştirmiyorsa ya etkisizdir ya da model onu kullanmıyordur.

| kusur | belirti | düzeltme |
|---|---|---|
| **Doluluk oturumun SONUNDA ölçülüyordu** (`len(tahta)/kullanılır`). 600 tur, arz 332 — arz bitince açgözlü oyuncu tahtayı boşaltıyor; ölçülen sayı maraton kalıntısıydı. | arzı %50 artırmak doluluğu hiç değiştirmiyordu | tur boyunca ORTALAMA + ayrı bitiş ölçütü |
| **Oturum = bir GÜNÜN tüm arzı**, üstüne sabit 600 tur | gerçek oturum bu değil | arz oturumlara bölünür, tur arzdan türer |
| **Tohumlama `min(4, boy)`** ile sınırlıydı: 7, 8 ve 10 kademeli zincir aynı dört kutuya düşüyordu | "zincir uzayınca eşleşme düşer" iddiası HİÇ sınanmamıştı | kademe dağılımı geometrik, boy'a bağlı |

Ayrıca **tıkanma tanımı yanlıştı**: arz bitip tahta boşalınca oyuncu doğal
olarak durur — bu "enerjin bitti, yarın gel" tasarımının kendisidir, kilit
değil. Düzeltmeden önce her oturum %100 tıkanmış görünüyordu. Gerçek kilit
tahta DOLUYKEN birleşmenin kalmamasıdır.

### Eşiklerin kendisinde iki hata

**1. "Oturum doluluğu ≥%70 (Travel Town)" bir KATEGORİ HATASIYDI.**
Travel Town'ın %20-25 boşluk değişmezi *geri dönülen* tahta içindir.
Oynarken her birleştirme tahtadan bir eşya siler; hiçbir birleştirme
oyununda oturum ortalaması o bandı tutamaz. Doğru modelde sağlanamayan
eşik, tasarımın değil eşiğin yanlış olduğunu gösterir. Değişmezin korumak
istediği iki şey ayrı ayrı ölçülüyor artık:

- **çoraklık** — oturum biterken tahtada kalan, ≥%25 (açgözlü oyuncuya karşı)
- **sıkışma** — tahtanın tavanda olduğu an oranı, ≤%10 (sabırlı oyuncuya karşı)

Her eşik onu TETİKLEYECEK oyuncuya karşı ölçülür; ikisini ortalamak çıkan
sayıyı iki oyuncunun hiçbirini tarif etmez hâle getirirdi.

**2. Ödül hızı BANT olmalıydı, tavan değil.** Tek yönlü eşik "çok yavaş"ı
yakalıyor, "çok hızlı"yı kaçırıyordu: arz yükseltilince 7 kademeli zincir
tepe ödülü günde beş kez veriyordu (0,19 gün) ve kapı yine yeşildi. Günde
beş kez gelen tepe ödülü ödül değil sarf malzemesidir. Bant: **0,5–3 gün**.

### Doğrulanmış yapılandırma

| parametre | önceki | **doğrulanmış** | gerekçe |
|---|---|---|---|
| tahta | 25 hücre | **49 hücre (7×7)** | 64/81/100 hücre sıkışmayı çözmüyor, çoraklığı kötüleştiriyor |
| zincir boyu | 10 kademe | **10 kademe (değişmiyor)** | "10 → 7" ÇEKİLDİ: eski düşük arzda türetilmişti; yeni arzda 7 kademe tepe ödülü 0,19 günde veriyor |
| aynı anda aktif zincir | 3 | **5** | aşağıya bakınız — kararın tamamı bu |
| bölge başına jeneratör | 3 | **5** | 5 zinciri beslemek için; 2'si komşudan devralınır |
| günlük arz | 26 | **644** | 2 sandık + 2 saksı, zamanlı yenileme |

| ölçüt | değer | eşik |
|---|---|---|
| en çok eşzamanlı seçenek | 6,64 | ≥4 ✓ |
| sıfır hamleyle açılan oturum | %0 | ≤0 ✓ |
| tıkanma yaşayan oturum | %0 | ≤5 ✓ |
| ilk tepe ödüle süre | 0,80 gün | 0,5–3 ✓ |
| çoraklık (açgözlü) | %42,0 | ≥%25 ✓ |
| sıkışma (sabırlı) | %2,2 | ≤%10 ✓ |

**Kapı AÇIK.**

## 4c. AKTİF ZİNCİR 3 → 5 — kararın tamamı

Bu, tasarımın tek en büyük değişikliği ve gerekçesi tamamen ölçüm.

**Bulgu.** 3 aktif zincirde SABIRLI oyuncu turların **%38'inde** tahtayı
tavanda tutuyor. Açgözlü oyuncu aynı tahtada hiç sıkışmıyor (%0).

**Karşı sınama — sebep ne?** Birleştirme sırası değiştirildi:

| birleştirme kuralı | akt=3 | akt=5 | akt=8 |
|---|---|---|---|
| önce en YÜKSEK kademe | **%38,1** | %1,1 | %0,2 |
| önce en DÜŞÜK kademe | %3,4 | %0,0 | %0,0 |

Yani 3 zincirde tahta **yalnız tabandan yukarı oynayan oyuncuyu affediyor.**
Oysa siparişler oyuncuyu tepeye kovalıyor — tasarım, kendi ödül yapısının
teşvik ettiği oyun tarzını cezalandırıyordu. 5 zincirde her iki tarz da
güvenli. Bu bir denge ayarı değil, **strateji hoşgörüsü**: oyuncunun
seçtiği yol yüzünden cezalandırılmaması.

**Tahta büyütmek çözmüyor.** 100 hücrede bile akt=3 sıkışması %22,4 ve
çoraklık %12,3'e düşüyor — iki yönden birden kötüleşiyor.

**Koddaki eski uyarıyla çelişki yok.** `main.gd` "24 zincir → %67 kilit"
diyordu; o ölçüm 22 hücre ve 8 eşya içindi. Rejim farklı: 44 kullanılır
hücre ve 644/gün arzda sınır YUKARIDAN değil AŞAĞIDAN bağlıyor. Sınır artık
bant: **en az 4, en çok 5**, ve `aktif_sinir_check` ikisini de denetliyor —
24 zincirin %67,3 kilidi testte hâlâ yerinde duruyor.

**Yeni zincir UYDURULMADI.** 16 yeni zincir (bölge başına 2) 160 yeni ürün
demekti; boştaki 141 model kabin duvarı, raf ve ray — birleştirme eşyası
değil. Ayırt edilebilir çizilemeyen zincir içerik değil gürültüdür. Bunun
yerine **her bölge komşusundan 2 zincir devralır** (`bolgeler.json`
`devralinan` alanı) ve o zincirleri besleyen jeneratörler de gelir. Yan
faydası: bölge geçişi kesme yerine geçiş olur — kodun kendi belgelediği
"eski bölgenin eşyaları ölü ağırlık olur, tahta sessizce kilitlenir"
tuzağı yumuşar.

**İlk hamle garantisi — 5 zincirin bedeli ve ödemesi.** 5 zincir seyrek
tahtada kilit riskini artırıyor: 8 eşyada birleşebilir çift bulunmama
oranı %13,2. Bu yüzden rastgele doğum kanalı (`_arz_zinciri`) birleşme
mümkün değilken yalnız duran bir kademe-0 eşyanın zincirini doğurur —
kilit %13,2 → **%0,2**. Jeneratöre dokunmak KENDİ zincirini vermeye devam
eder; jeneratörün kimliği budur ve duruma göre değiştirmek oyuncunun
kurduğu güveni bozardı.

## 4d. M2 ÖLÇÜLDÜ — TASARIM ÇÜRÜDÜ VE YENİDEN YAZILDI

GDD'nin ilk M2'si: *"üç rakip sipariş: farklı zincir, farklı vade; üçünü
birden kovalamak imkânsız → oyuncu vazgeçeceğini seçer."* Benzetildi ve
**yanlış çıktı.**

### Önce yöntem düzeltildi

İlk ölçüm "beceri farkı = benim sezgisel politikam − açgözlü oyuncu" idi ve
her koşulda ~0 çıkıyordu. Sonra havuz daraltılınca **eksiye** düştü. Eksi
beceri imkânsız — ölçülen şey mekaniğin karar değeri değil, **benim
politikamın kalitesiydi.**

Doğru ölçü Sid Meier'in kendi ölçütü: **politikalar arası YAYILIM.** Farklı
makul oynayışlar aynı sonuca çıkıyorsa seçim yoktur; ayrışıyorsa vardır.
Üç politika koşuluyor: *açgözlü* (en yüksek kademeyi birleştir), *yayılan*
(üç siparişin zincirlerini besle), *odaklı* (tüm arzı en yakın siparişe).

Ayrıca modelin kendisi eksikti: arz "rastgele aktif zincirden bir eşya" diye
modellenmişti, yani oyuncunun arz üzerinde HİÇ kararı yoktu. Gerçekte her
jeneratör belirli bir zinciri besler — **Kasa'ya dokunmak Sandık'a
dokunmamak demektir.** Tahsis kararı budur ve model onu göremiyordu.

### Ölçüm (1.500 oturum)

| yapılandırma | açgözlü | yayılan | odaklı | **yayılım** |
|---|---|---|---|---|
| **bugünkü sistem** (5 zincir, süresiz) | %100,0 | %100,0 | %100,0 | **0,0 p** |
| günün talebi tek zincir · sabır 360 | %82,5 | %74,2 | %74,2 | 8,3 p |
| **günün talebi tek zincir · sabır 300** | **%80,4** | %71,3 | %71,3 | **9,1 p** |
| günün talebi tek zincir · sabır 240 | %77,5 | %71,4 | %71,4 | 6,1 p |

Bugünkü sistemde **üç politika da siparişlerin %100'ünü teslim ediyor.**
Hangi şekilde oynarsan oyna sonuç aynı — sipariş sisteminde hiç karar yok.
Sorun "vade eksikliği" değildi; vade eklemek de çözmüyordu (ayrı tarama:
sabır 400→30 arası yayılım ≤3 puan). **Sorun siparişlerin rekabet
etmemesiydi:** üç sipariş üç ayrı zincirde, üç ayrı jeneratörle beslenince
üç bağımsız iş olur. Rekabet, aynı kıt girdiyi paylaşınca doğar.

| sipariş havuzu (kaç farklı zincir) | yayılım |
|---|---|
| 5 | 1,7–2,5 p |
| 3 | 2,7–3,5 p |
| 2 | 6,0–6,6 p |
| **1** | **9,1–11,2 p** |

### Yeni tasarım — GÜNÜN TALEBİ

- **Bir gün, bir zincir.** Üç müşteri de o günün zincirinden ister, farklı
  kademelerde. Talep günden TÜRETİLİR (`(day-1) % aktif`), rastgele değil:
  "yarın ne gelecek" bilinebilir olmalı ki plan kararın parçası olsun.
- **Sabır 300 HAMLE** — duvar saatiyle değil. Saatle ölçmek telefonu
  bırakmayı cezalandırır ve enerji tasarımıyla çelişir.
- **Ceza yok.** Sabrı biten müşteri gider, yerine yenisi gelir. Kayıp zaten
  fırsat kaybı. Rahat bir birleştirme oyununda fazlası bıkkınlık üretir.
- **Sabır GÖRÜNÜR** — sipariş balonunun altında kısalan çubuk. Görünmeyen
  kısıt karar değil cezadır: oyuncu neden kaybettiğini göremezse "oyun beni
  cezalandırdı" der, "yanlış tercih yaptım" demez.

Öteki kapı ölçütleri bozulmuyor: çorak %37,3 · sıkışma %3,3 · maks seçenek
6,38. Koruma `tests/gunun_talebi_check.gd` — siparişler yeniden farklı
zincirlere dağıtılırsa ya da sabır kaldırılırsa test düşer. Test ayrıca
`moves += 1`'in yalnız `_hamle()` içinde yazılmasını da şart koşuyor: üç
ayrı yere dağılmış sayaç, sabrı birinde saymayı unutmaya açık kapıydı.

## 5. Mekanikler — sırayla, her biri öncekine bağlı

### ~~M1 — 3'lü/5'li kademe atlama~~ → **ELENDİ** (bkz. §4b)
Benzetim durumu kötüleştirdiğini gösterdi. Yerine geçen: **yoğunluk**
(arz + tahta + aktif zincir), §4b'deki doğrulanmış yapılandırma.
Kombo penceresi 2,5 → 8 sn ayrı bir madde olarak korunuyor; o eşyayı
tüketmiyor, yalnız ödüllendiriyor.

### M2 — ~~Üç rakip sipariş~~ → **GÜNÜN TALEBİ** ✅ YAPILDI (bkz. §4d)
Aynı anda **3 sipariş**, farklı zincirlerden, farklı vade ve ödülle.
Tahta ve enerji sınırlı olduğu için üçünü birden kovalamak **mümkün değil**.
Meier'in *"hiçbir seçenek açıkça en iyi değil"* şartı buradan gelir.

### M3 — Tahta 25 → 49 hücre + ilk hamle garantisi ✅ YAPILDI
- M1 ve M2 kurulduktan **sonra** uygulanır (önce yapmak boşa iş — ölçüldü).
- **Değişmez:** oturum açılışında tahta %20-25 boş değilse oyun düzeltir
  (emeklilik / depo).
- **İlk hamle garantilidir.** %66 ölü açılış biter.

### ~~M4 — Zincir 10 → 7 kademe~~ → **ÇEKİLDİ** (bkz. §4b)
- Tepe ödül 512 → **64 taban eşya**; ~20 gün → **2,5 gün**.
- Kaybedilen derinlik **genişlikle** karşılanır: 24 → **40+ zincir**,
  12 bölgeye dağıtılmış, aynı anda **5 aktif** (Travel Town: 82 jeneratör
  var, tahtada 5 çalışıyor).

---

## 6. Oyuncu eylemleri · kısıtlar · geri bildirim

| eylem | kısıt | geri bildirim | ödül / sonuç |
|---|---|---|---|
| Eşyayı sürükle | tahta hücresi boş olmalı | kaldırma + büyütme (`SURUKLE_KALDIR/BUYUT`) | konum değişir |
| İkiliyi birleştir | aynı zincir, aynı kademe | ses + parçacık + kademe ışığı | bir üst kademe |
| **Üçlüyü birleştir** | aynı anda 3 adet | **daha güçlü ses + ayrı efekt** | **bir kademe ATLAR** |
| Jeneratörü çalıştır | günlük hak ya da enerji | dolum halkası | taban eşya |
| Siparişi karşıla | istenen kademe tahtada | müşteri tepkisi + jingle | coin / malzeme / ilerleme |

**Ses hiyerarşisi** (`docs/STUDYO_STANDARDI.md` §5.1): SFX −15 LUFS ·
müzik −19 · ambiyans −25. *Mevcut SFX −23,5 LUFS, yani 8,5 LU kısık —
geri bildirim duyulmuyor. Yeniden kurulumda bu düzeltilir.*

---

## 7. İlerleme · ekonomi · bağımlılıklar

- **Para:** coin (yumuşak) · elmas (sert) · malzeme (inşa). Çift para kuralı
  sağlanıyor; **eksik olan lavabo/musluk oranı hedefi** — `denge.py` ile
  modellenecek.
- **Enerji:** 100 maks · 1/2 dk · tam dolum 3s20dk (Travel Town ve Merge
  Mansion ile birebir aynı — doğrulandı, değişmiyor).
- **Arz:** `gen_max() = GEN_MAX + 2×(gün−1)` + enerjiyle ek sandık.
  Gün 1'de 26 taban eşya/gün.
- **Bağımlılık:** bölge açılışı ↔ zincir açılışı ↔ sipariş kademesi.
  Aynı anda **5 aktif jeneratör**; gerisi depoya emekli edilir.

---

## 8. Bölge yapısı

12 bölge; her biri 4 zincir taşır, **kap kuralı** gereği içerik düz tabloya
değil bölgeye konur. Mevcut 160 hikâye bölümü bölgelere yeniden bağlanır.

| alan | kural |
|---|---|
| hedef | bölgenin sipariş zinciri tamamlanır |
| tempo | her 1-2 seviyede yeni sistem açılır, hiçbir seviye ödülsüz geçmez |
| risk | zincir anlamı bozulursa sezgi kaybolur (bkz. §9) |
| doğrulama | `denge.py` + `anlam.py` + izlenen oturum |

---

## 9. Riskler

| risk | karşı önlem |
|---|---|
| M1 olmadan M3 yapmak | Ölçüldü: tahta tek başına hiçbir şey değiştirmiyor. **Sıra zorunlu.** |
| Zincir anlamı bozulması | "Havuç → Elma" gibi rastgele diziler yasak; her zincir tek bir dönüşüm anlatır |
| 40+ zincirin tahtayı kilitlemesi | Aynı anda 5 aktif kuralı + depo; v1'de "24 zincir tek tahtada" tahtaları %37 kilitlemişti |
| Kademe azaltmanın derinliği düşürmesi | Genişlikle karşılanır (24 → 40+ zincir) |

---

## 10. Doğrulama

```bash
python3 tools/qa/denge.py --oyun bibo-market        # eğlence kapısı
python3 tools/qa/ses_olcum.py --hepsi --ozet        # ses hiyerarşisi
python3 tools/qa/perf.py bibo-market                # sert bütçeler
python3 tools/qa/renk.py --oyun bibo-market         # erişilebilirlik
python3 tools/qa/derleme.py && python3 tools/qa/run_tests.py
```

Ek olarak **izlenen oturum**: sahibi ≥20 dakika oynar, sorular önceden
yazılır, ben izlerim. 60 saniyelik kare dizisi kanıt sayılmaz.

---

## 11. KALİTE KAPISI DURUMU (2026-09-28 ölçümü)

Prototip aşaması kapandı: **eğlence kapısı sekiz ölçütün sekizinde açık.**
Dikey dilim için beş barın hepsi ölçüldü; tablo aşağıda, gerekçeler
`docs/KALAN_ISLER.md`'de.

| bar | ölçüm | durum |
|---|---|---|
| **1 · Sanat yönü** | `look` ufuk_kesiği 0,302 ✗ · `silhouette` çentinti 0,040 ✗ denge 0,032 ✗ · `polish` ton_aralığı 0,410 ✗ vurgu_ışık 0,051 ✗ · `figureground` **2/16** eşik altı (5/16'dan indi) · `renk` ✓ | **AÇIK DEĞİL** |
| **2 · Ses kimliği** | havuz ✓ (24 zincir × 5 örnek, perde kademeye ve komboya bağlı) · müzik ✓ (10 parça, bölge başına) | **AÇIK** |
| **3 · İçeriğin anlamı** | `icerik` hedefin %104'ü (24 zincir · 240 ürün · 40 jeneratör · 160 bölüm · 8 bölge) · aynı anda aktif zincir 5, testle bağlı | **AÇIK** |
| **4 · İlk oturum** | `his` olay başına ≥3 kanal ✓ · müşteri görünürlüğü ✓ (testle bağlı) · `oynanis` ölçülemedi (Android emülatörü gerekiyor) | **KISMEN** |
| **5 · Teknik** | derleme TEMİZ · test 28/28 · eğlence kapısı AÇIK · görsel 0 sorun · kare 13,2 ms ✓ · çizim 398 ✗ (bütçe 200) | **AÇIK DEĞİL** |

### Bar 1'in tek cümlelik teşhisi

Kare fazla karanlık: parlaklık dağılımı **gölge %78,8 · orta %15,4 ·
ışık %5,7** (hedef 22/35/14). Bağlayıcı kısıt ışık bandı ve onu tahta
dolduramaz — tahta zaten kendi değer bandının tabanında olmalı.

İlk teşhis müşteri şeridini suçluyordu ve **yanlıştı**: `gorunurluk.py` ile
ölçülünce karakterlerin görünen pikselleri parlak çıktı (ort. L 0,405, üçte
biri ışık bandında). Sorun karanlık değil, kadrajın yalnız %1,2'sini
kaplamaları — yani **%87 örtülme**. Beş aydınlatma denemesi bu yüzden düz
çıktı ve hepsi geri alındı.

Asıl suçlu HUD'un yarı saydam koyu plakalarıydı: öğretici şeridi tam müşteri
sırasının üstüne düşüyordu. Şerit tahtanın altına alınınca karakterlerin
görünen parlaklığı **0,405 → 0,601**, görünen alanı 11.065 → 12.518 px oldu
(HUD tamamen gizliyken tavan 0,655 / 13.268). `tests/musteri_gorunur_check.gd`
bunu kalıcı kılıyor. (bkz. KALAN_ISLER §0d)

### Ölçüm araçlarında bu turda düzeltilenler

- `tools/qa/cizim.py` **yeni** — çizim çağrısı kompozisyonu ve attribution.
- `tools/qa/gorunurluk.py` **yeni** — bir varlık ekranda gerçekten ne kadar
  görünüyor; örtülme oranını verir. Kutu izdüşümüyle ölçmenin beş yanlış
  hipoteze mal olduğu ölçüm hatasının kalıcı panzehiri.
- `tools/qa/icerik.py` — veri dosyalarındaki ses havuzlarını görmüyordu ve
  bibo-market'i haksız yere "havuz yok" işaretliyordu. Kırmızı yanan yanlış
  bir ölçüt, yeşil yanan kadar zararlı: işi olmayan bir soruna yönlendirir.
- `tools/qa/his.py` — jeneratör dokunma işlevinin eski adını (`_tap_generator`)
  arıyordu ve o olayı sessizce ÖLÇMÜYORDU.

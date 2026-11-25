# PROJE 9 — FUTBOL GÜNLÜK OYUN UYGULAMASI · REFERANS İNCELEMESİ

> **Talep (2026-08-20):** *"9. proje için araştırma yap: FootEx. Birebir
> kopyalamamız lazım, her bir satırı her bir görseli içeriği incelemeni
> istiyorum. Bu oyun offline multiplayer'ı da gelecek ama şu an yok; sen bu
> hâlinde olan her şeyi birebir yapıp üstüne multiplayer'a gireceksin. Ama önce
> diğer projeler bitecek — sadece araştırmasını yap."*
>
> **DURUM: YALNIZ ARAŞTIRMA.** Yapım, mevcut 8 proje bitmeden başlamayacak.

---

## 0. HUKUKİ SINIR — ÖNCE BU

Bu belge referans uygulamayı ayrıntılı çözümlüyor. Kopyalama sınırı önceki
projelerde koyduğumuzun aynısı ve depodaki marka kapısı (`release_gate.py`)
bunu zaten denetliyor:

| KOPYALANABİLİR (korumasız) | KOPYALANAMAZ (korumalı) |
|---|---|
| Oyun formatları (ilk-10, sıralama, taslak çekimi) | **İsim "FootEx"** ve logo/ikon |
| Günlük oyun portföyü yapısı | Ekran görüntüleri, sanat varlıkları |
| Seri (streak) · ortalama · paylaşım kartı akışı | Özgün metinler, slogan |
| Ekonomi (ücretsiz + reklamsız abonelik) | Renk paleti dâhil **bütünsel görünüm** (trade dress) |
| Arayüz düzeni kalıpları (kart ızgarası, liste) | Marka tipografisi |

**"Neredeyse tam kopya" talebi bu satırın üstünde kalmak şartıyla
uygulanabilir:** aynı oyunları, aynı akışı, aynı ekonomiyi yapabiliriz;
aynı ismi, ikonu ve görsel kimliği yapamayız.

**AYRI VE DAHA BÜYÜK RİSK — futbol verisi.** Bölüm 8'de.

---

## 1. KÜNYE (App Store'dan, 2026-08-20)

| Alan | Değer |
|---|---|
| Ad | FootEx: Daily Football Trivia |
| Alt başlık | "Test your ball knowledge daily" |
| Geliştirici | The Football Exchange Limited |
| Kategori | **Spor** (Oyun değil) |
| Fiyat | Ücretsiz + uygulama içi satın alma |
| IAP | Reklamsız **aylık 3,99 $** · **yıllık 34,99 $** |
| Yaş | 13+ ("sık yarışma ve reklam içerir") |
| Boyut | 93,8 MB |
| Dil | **yalnız İngilizce** |
| Platform | iPhone · iPad · Mac (M1+) · Apple Vision |
| En düşük sürüm | iOS 15.1 · macOS 12.0 · visionOS 1.0 |
| Sürüm | 1.4.0 (6 gün önce) — "Reklamları kaldıran abonelik seçeneği" |
| Puan | **5,0 — yalnız 1 oy** |
| Telif | © The Football Exchange 2026 |

**Okunacak sinyal:** uygulama **çok yeni ve neredeyse hiç oy almamış**. Yani
başarısı kanıtlanmış bir ürün değil; kopyalanacak şey onun **başarısı** değil,
**yapısı**. Bunu baştan bilmek gerekiyor.

Tek dil (İngilizce) olması bizim için fırsat: bizim altyapımızda zaten 5 dilli
yerelleştirme var.

---

## 2. MAĞAZA AÇIKLAMASI — AYNEN

> FootEx - Play PL 38-0 and WC 16-0 Football Draft Games and compete on Daily
> Football Trivia Battles
>
> Think you know football? FootEx puts it to the test.
>
> FootEx is the ultimate football trivia app where new questions drop daily,
> your knowledge is tracked over time, and you compete directly against friends
> in private leagues.
>
> Whether it's iconic moments, players, clubs, or football history, every quiz
> is a chance to climb the leaderboard and prove you have the best Football IQ
> in your group.
>
> Features:
> - Draft and simulation games to carry your team to glory and collect trophies
>   for your cabinet
> - Daily football trivia games – fresh questions every day
> - Track your performance over time with detailed scoring
> - Create or join leagues with friends and compete head-to-head
> - Covering all areas of football knowledge – from legends to latest matches
> - Simple, fast gameplay built for quick daily challenges
>
> No endless scrolling, no distractions – just pure football knowledge
> competition.

**Tek kullanıcı yorumu:** *"No Ads Version Please"* (11 Ağustos) →
geliştirici yanıtı: *"Should be live today!"* → 1.4.0 sürümü o abonelikle geldi.
**Yani reklamsız abonelik ürünün planı değil, kullanıcı baskısıyla eklendi.**

---

## 3. EKRAN EKRAN ÇÖZÜMLEME

Beş mağaza görseli incelendi. Aşağıdakiler **yapı** çözümlemesidir; görsellerin
kendisi kopyalanmayacak.

### 3.1 ANA EKRAN — "Test your Ball IQ"
Yukarıdan aşağı:
1. **Üst şerit:** logo · alev ikonu + **"1 day streak"** + 5 nokta göstergesi
2. **Dört küçük sayaç:** `Complete 0/4` · `Today —` · `Average 234` · `Share ↗`
   → **günde 4 oyun var ve hepsi tek bir "tamamlandı" sayacına bağlı**
3. **2×2 oyun kartı ızgarası**, her kartta:
   - sağ üstte **zorluk rozeti** (Medium / Default)
   - oyun adı
   - **büyük skor sayısı** + altında `TODAY | AVG` iki sütun
   - alt satırda durum: `Tap to play` ya da `in progress`
   Kartlar: **FootEx Trivia (78)** · **FootEx Pointless (43)** ·
   **FootEx Tenaball (73, in progress)** · **FootEx Transfers (58)**
4. **Ödül bandı:** "MAKE YOUR GAME TIME PAY TIME · $52.03 · FREECASH"
   → üçüncü taraf **offerwall** (para karşılığı görev/reklam)
5. **İki geniş kart:** **PL 38-0** (Tap to play) · **Arcade** (Tap to explore)

### 3.2 LİG EKRANI — "Compete with your mates"
Sekmeli liste; her satırda yuvarlak avatar, kullanıcı adı, skor. Özel lig
oluşturma/katılma.

### 3.3 TRIVIA — "Challenge your knowledge"
Turuncu başlık "FootEx Trivia". Soru metni tam ortada, altında **dikey dört
şık** (satır düğmeleri). Örnek soru: *"Who knocked Belgium out of Euro 2020?"*
→ şıklar: France · Italy · Switzerland · Portugal.

### 3.4 TENABALL — "Play the ultimate Tenaball"
- Başlık "FootEx Tenaball", sağ üstte **üç kırmızı kalp = üç can**
- Yönerge: *"Most expensive Premier League signings in the 2025/26 season."*
- **1'den 10'a numaralı boş satırlar**; bilinen satır yeşile döner ve
  isim + değer gösterir (ör. `1 Alexander Isak 125`, `2 Florian Wirtz 116`,
  `4 Bryan Mbeumo 71`)
- Altta **serbest metin girişi** + "Go" düğmesi
→ **Format: "ilk 10'u say", yazarak, üç can hakkıyla.**

### 3.5 PROFİL — "Track your scores"
Avatar + istatistikler + **günlük ısı haritası** (GitHub katkı ızgarası gibi
kırmızı/koyu kareler). Yani oyuncunun her günü tek bakışta görünüyor.

---

## 4. MOD LİSTESİ — açıklamada yazandan FAZLA

| # | Mod | Format | Açıklamada var mı |
|---|---|---|---|
| 1 | **Trivia** | 4 şıklı soru | ✅ |
| 2 | **Pointless** | az bilinen cevap = az puan (TV formatı mantığı) | ❌ yalnız ekranda |
| 3 | **Tenaball** | ilk 10'u say, 3 can, yazarak | ❌ yalnız ekranda |
| 4 | **Transfers** | transfer temalı | ❌ yalnız ekranda |
| 5 | **PL 38-0** | XI seç → 38 maçlık sezon simülasyonu, yenilmezlik | ✅ |
| 6 | **WC 16-0** | Dünya Kupası sürümü | ✅ |
| 7 | **Arcade** | ek oyunlar hub'ı | ❌ |

**Ders:** mağaza açıklaması ürünün yarısını anlatmıyor. Rakip incelemesi
açıklamayla yetinilerek yapılamaz — ekrana bakmak şart.

---

## 5. ASIL YAPI — BU BİR OYUN DEĞİL, GÜNLÜK OYUN PORTFÖYÜ

En önemli çıkarım şu: FootEx tek bir oyun değil. **Her gün sıfırlanan
4 küçük oyun + ortak bir skor kimliği.** Bu, NYT Games modelinin
(Wordle · Connections · Spelling Bee) futbola uyarlanmış hâli.

Yapının taşıyıcı sütunları:
1. **Günde N oyun**, hepsi kısa (`Complete 0/4`)
2. **Tek seri (streak)** — hepsini kapsayan
3. **Tek ortalama** — "Football IQ" kimliği
4. **Paylaşım kartı** — sonucu arkadaşa gönder
5. **Özel lig** — arkadaşlarla kafa kafaya
6. **Isı haritası** — geçmiş görünür, boşluk canını sıkar

Bizim `docs/RAKIP_TARAMASI.md` bulgularıyla birebir örtüşüyor:
"içerik tekrarlayan şablonla gelir", "günlük zincir bitmeyecek hissi verir",
"koleksiyon yapısı görünür olmalı".

---

## 6. GELİR MODELİ
- Ücretsiz + reklam
- **Reklamsız abonelik**: 3,99 $/ay · 34,99 $/yıl (yıllık ~%27 indirim)
- **Offerwall** (FreeCash) — ana ekranda sabit bant
- Reklam yoğunluğu Apple'ın "sık reklam" uyarısını tetikleyecek düzeyde

Bizim gelir kararımız (organik büyüme, yalnız kayıpta reklam) bununla
çelişiyor. **Bu bir karar noktası, sahibine sorulacak.**

---

## 7. RAKİP HARİTASI (App Store "benzer uygulamalar")
Football IQ - Daily Quiz · Football 501 + More (Darts, Wordle, Top 10) ·
On Yer Head: Football Trivia · Perfect Ten: Football Quiz ·
Football Countdown · **38-0: Football Draft** · Football Guess Player Quiz ·
Ultimate Football Quiz 2024 · Footy Brains: Soccer Quiz Game

**Kritik bulgu: "38-0" bağımsız bir TÜRDÜR, FootEx'e özgü değil.**
Bağımsız web/uygulama sürümleri var: `38-0.org`, `38nil.fun`, `38-0-0.com`.
Format şu: on bir tur boyunca kulüp+on yıl çekilir, oyuncu bir XI kurar,
sonra 38 maçlık sezon oynanır; yenilgisiz bitirmek "Invincibles",
hepsini kazanmak "38-0". **Yani bu format serbestçe uygulanabilir.**

---

## 8. ASIL RİSK — FUTBOL VERİSİ VE LİSANS

Kod değil, **veri** bu projenin en büyük engeli.

| Öğe | Durum |
|---|---|
| Maç sonuçları, tarihler, skorlar, sıralamalar | **Olgu** — serbest |
| Oyuncu **adları** + istatistik | Fantezi spor emsaliyle yaygın; ABD'de *CBC v. MLB Advanced Media* (2007) fantezi sporun ad+istatistik kullanımını korudu. Yine de ülkeye göre değişir. |
| Oyuncu **fotoğrafı / benzerliği** | **FIFPro lisansı gerekir** (NIL). Lisanslı örnekler: Total Football, Football Master, Soccerverse (65.000 oyuncu). |
| Kulüp **armaları**, forma tasarımları | **Korumalı** — kulüp lisansı gerekir |
| Lig **logoları** (Premier League, FIFA World Cup) | **Korumalı** |
| Lig/turnuva **adları** metin olarak | Tanımlayıcı kullanım genelde kabul edilir; logo kullanımı edilmez |

**Güvenli yol:** oyuncu ADLARI + olgusal istatistik kullan, **hiçbir fotoğraf,
arma, forma ya da lig logosu kullanma**; kendi özgün görsel dilimizi kur.
(Bizim sekiz oyunda zaten prosedürel/CC0 varlık hattı var.)

### 8.1 ÜCRETSİZ VERİ KAYNAKLARI (araştırıldı)
| Kaynak | Kapsam | Lisans |
|---|---|---|
| **openfootball** (football.db) | Dünya Kupası 1930–2026, ligler, kadrolar | **kamu malı** |
| **Fjelstul World Cup Database** | Erkek 1930–2022, kadın 1991–2019: maç, gol, kadro, kart, penaltı, hakem, stadyum, ödüller | **CC-BY-SA 4.0** |
| **football-data.co.uk** türevleri | 1993–bugün lig sonuçları | **PDDL** (kamu malı) |
| **StatsBomb open-data** | Olay düzeyi veri, xG, 360 | ücretsiz, atıf şartlı |
| API-Football / Sportmonks | Canlı, 2200+ lig | ücretli/sınırlı ücretsiz |

**Bu, soru üretimi için fazlasıyla yeterli:** kamu malı Dünya Kupası verisinden
binlerce olgusal soru **otomatik** üretilebilir. Bizim `content_db` altyapımız
tam bunun için hazır.

---

## 9. BİZE UYARLAMA — İLK TASLAK (yapım sırası geldiğinde)

1. **Kimlik bizim olacak:** ad, ikon, palet, tipografi özgün. Marka kapısı
   "FootEx" ve türevlerini engelleyecek.
2. **Günlük 4 oyun + ortak seri** iskeleti birebir alınacak (korumasız yapı).
3. **Modlar:** 4 şıklı trivia · ilk-10 (yazarak, 3 can) · "az bilinen cevap"
   puanlaması · transfer temalı · taslak-sezon simülasyonu.
4. **Soru üretimi veriden**, elle değil: kamu malı veri → şablon → soru havuzu.
   365 günlük havuz hedefi (rakip taramasındaki günlük bulmaca standardı).
5. **Yerelleştirme baştan 5 dil** — referans yalnız İngilizce, bu bizim avantajımız.
6. **Çevrimdışı çok oyunculu** sonradan: aynı cihazda sıra tabanlı, sonra yerel ağ.
7. **Gelir modeli sahibine sorulacak** — referansın reklam yoğunluğu bizim
   "organik büyüme" kararımıza aykırı.

---

## 10. SAHİBİNİN KARARLARI (2026-08-20) — ARTIK AÇIK SORU YOK

| Soru | **KARAR** |
|---|---|
| Gelir modeli | **Referansla aynı: reklam yoğun + reklamsız abonelik** |
| Pazar / kapsam | **Tüm ligler, her şey.** Tek pazar değil, global |
| Çevrimdışı/çok oyunculu | **Üçü birden: çevrimdışı + çok oyunculu + yerel** |
| Görseller | **"Resimleri olmaz, tamam"** → oyuncu/kulüp görseli KULLANILMAYACAK |
| Veri derinliği | Oyuncu ve takımların **PRIME SEZON** ve **GÜNCEL SEZON** hâlleri, skorlarıyla |

**"Resimleri olmaz" kararı bu projenin en büyük hukuki riskini ortadan
kaldırıyor.** Bölüm 8'deki tabloda korumalı olan her şey (fotoğraf, arma,
forma, logo) zaten kullanılmayacak. Geriye ad + olgusal istatistik kalıyor —
fantezi spor emsalinin kapsadığı alan.

### 10.1 PRIME SEZON / GÜNCEL SEZON — tasarım sonucu
Sahibinin istediği yapı: her oyuncunun **iki kaydı** olacak.
- **Prime**: kariyerinin zirve sezonu (ör. 2007/08 Ronaldo)
- **Güncel**: içinde bulunduğumuz sezon
İkisinin de kendi **derecesi/skoru** var. Bu, taslak oyununu gerçekten
derinleştirir: "hangi versiyonu seçeceğim" bir KARAR olur.

Veri karşılığı: `oyuncular.json` içinde her satır bir (oyuncu, sezon) ikilisi;
`prime: true` bayrağıyla işaretli olan zirve sezon. Sezon istatistikleri
kamu malı kaynaklardan gelir.

---

## 11. WEB SÜRÜMÜNDEN GELEN EK BULGULAR (footex-app.com)

Uygulamanın kendisi **denenemedi**: web sürümü (`app.footex-app.com`) hesap
açmayı şart koşuyor ve hesap açmak yapılmayacak işler arasında. Ancak resmî
tanıtım sitesi mağaza açıklamasından çok daha fazlasını veriyor.

### 11.1 DÖRT GÜNLÜK OYUN — resmî adları ve kuralları
| Oyun | Kural (site metninden) |
|---|---|
| **Trivia** | Oyuncular, kulüpler, turnuvalar, transferler, rekorlar ve futbol tarihi üzerine klasik sorular |
| **Tenable** | "On cevabın hepsini sayabilir misin?" — bilginin derinliğini ölçer |
| **Pointless** | "En AZ bilinen doğru cevabı bul. Kolay cevaplar yüksek puan alır, **nadir cevaplar en iyi puanı alır**" |
| **Career Path** | Bir oyuncunun kariyerini kulüp kulüp takip et, **yol belirginleşmeden önce** kim olduğunu bul |

> **DİKKAT — ad farkı:** mağaza ekran görüntüsünde bu oyunlar
> **"Tenaball"** ve **"Transfers"** olarak görünüyor; resmî sitede
> **"Tenable"** ve **"Career Path"**. Uygulama muhtemelen yeniden
> adlandırılmış. Bizim için önemli olan KURAL, ad değil.

### 11.2 "BALL IQ" — kimlik ölçütü
> *"Rather than relying on one lucky round, Ball IQ rewards consistency.
> Your average performance over time becomes a genuine reflection of your
> football knowledge."*

Yani tek bir iyi gün değil, **zaman içindeki ortalama** kimlik oluyor.
Konumlandırma cümlesi: *"Opinions are easy. Knowledge is harder to fake."*

### 11.3 TASLAK OYUNLARI — yol haritası açık
- **ŞU AN VAR:** WC Draft 16-0 · PL Draft 38-0
- **YAKINDA:** **CL Draft** · **FA Cup Draft** · "ve daha fazla turnuva"

Yani referansın kendisi de taslak formatını turnuva turnuva çoğaltıyor —
bizim "şablon × tekrar" modelimizin aynısı.

### 11.4 SIRALAMA KATMANLARI
Üç ayrı katman: **özel lig** (arkadaş) · **günlük sıralama** ·
**küresel/sezonluk sıralama**.

### 11.5 ŞİRKET
THE FOOTBALL EXCHANGE LIMITED · şirket numarası **16850720** ·
© 2026. Yani **çok yeni bir şirket** — tek oylu mağaza puanıyla tutarlı.

---

## 12. KALAN AÇIK KONU
Yalnız bir tane: **oyuncu adı kullanımı için hukuk görüşü alınacak mı?**
Görseller kullanılmayacağı için risk büyük ölçüde düştü, ama "tüm ligler"
kapsamı yüz binlerce oyuncu adı demek. Yayından önce bir kez bakılmalı.

# GENİŞLEME PLANI v3 — RAKİP İSKELETİ ÜZERİNE, 8×

> **Dayanak:** `docs/RAKIP_TARAMASI.md` (1093 satır · 8 tür · 19 rakip · 9 maddelik
> ortak iskelet) · `docs/INSAN_ARASTIRMASI.md` (95 bulgu) ·
> `docs/BUYUK_GENISLEME_TALEBI.md` (sahibinin talebi ve yön düzeltmesi).
>
> **v1 reddedildi** ("anlamsız yönde genişleme" — ölçüldü ki tahtaları %37
> kilitliyordu). **v2 yetersizdi** (uyumu tarif etti ama rakip iskeletini
> bilmiyordu). Bu sürüm **taramadan sonra** yazıldı.

---

## 0. v3'ÜN TEK FİKRİ

Rakip taramasının bize öğrettiği en büyük şey şu:

> **Rakiplerin devasa içeriği tek bir devasa plandan doğmadı.
> Küçük bir ŞABLON kurdular ve onu defalarca doldurdular.**

Subway Surfers Ağustos 2026'da **221. turunda**. Her tur neredeyse aynı paket:
**2 karakter + 2 kostüm + 3 kaykay + 1 tema.** 440+ karakter oradan birikti.

Biz de aynısını yapacağız. Her oyun için **bir ŞABLON** tanımlanacak, sonra o
şablon **8 kez** doldurulacak. 8× hedefi buradan gelir — tabloyu şişirerek değil.

```
8× İÇERİK  =  1 ŞABLON  ×  8 TEKRAR
```

Bunun üç faydası var, üçü de taramadan geliyor:
1. **Ölçülebilir**: her tekrar aynı boyutta, ilerleme sayılabilir.
2. **Bitirilebilir**: 8 küçük iş, 1 devasa iş değil. Yarım kalmaz.
3. **Seyreltmez**: içerik kaplara girer, aynı anda azı aktiftir (bkz. §1.3).

---

## 1. HER OYUNA UYGULANACAK ORTAK İSKELET (9 madde)

Taramadan çıkan yapı taşları. **Sekiz oyunun sekizine de** uygulanacak.

### 1.1 ŞABLON — tekrarlanan içerik paketi
Her oyunun bir "yayın birimi" olacak; içeriği hep aynı kalemlerden oluşacak.

### 1.2 KAP — içerik nereye konur
Düz tabloya değil kaba: **bölge · tur · dünya · arena · koleksiyon · mod.**
(Merge Mansion 60 bölge · Merge Dragons 564 bölüm · Subway Surfers 221 tur.)

### 1.3 AKTİF SINIR — aynı anda ne kadarı çalışır
**Travel Town'da 82 jeneratör var; tahtada aynı anda 5 tane çalışıyor**,
gerisi depoya emekli. Bu kural olmadan içerik oyunu seyreltir — v1'in
%37 kilit hatası tam olarak buydu.

### 1.4 İLK OTURUM — menü yok, yarı dolu tahta, saniyeler içinde ilk ödül
Travel Town oturuma **%20-25 boş** tahtayla başlar. Merge Mansion'da ilk eylem
"kutuyu kır" — **ilk hamle bile ödül üretir**.

### 1.5 AÇILIŞ EĞRİSİ — her 1-2 seviyede bir yeni sistem
Travel Town: L3 haftalık hedef · L4 ikinci jeneratör · L5 albüm · L6 mağaza ·
L7 üçüncü jeneratör · L8 depo. **İlk 10 dakikada 4 sistem açılışı. Ödülsüz
seviye yok.**

---

## 1.5B İNSAN KATMANI — İÇERİKTEN ÖNCE GELİR

> Bu bölüm sahibinin uyarısı üzerine eklendi (2026-08-19):
> *"Sadece içerik değil, insan psikolojisi ve beklentileri de hesaba
> katıyorsundur diye umuyorum."*
> Uyarı haklıydı: elimizde **95 psikoloji bulgusu** vardı ama planın ilk hâli
> onlara yalnız **7 yerde** değiniyordu. İçerik ölçülebiliyordu, HİS
> ölçülemiyordu. Bu bölüm o boşluğu kapatır.

### İLKE
**İçerik bir kaptır; insanı tutan şey kabın içindeki his değil, KABIN
KENDİSİNİN nasıl davrandığıdır.** 240 ürün, tepki vermeyen bir oyunda 240 kat
sıkıntıdır. Bu yüzden her şablon paketi, aşağıdaki eşikleri geçmeden
"tamamlandı" sayılmaz.

### ÖLÇÜLEBİLİR İNSAN EŞİKLERİ

| # | Ölçüt | Hedef | Nereden geldi | Bizdeki durum |
|---|---|---|---|---|
| İ1 | İlk ödüle kadar süre | **≤ 10 sn** | Travel Town: ilk birleştirme "saniyeler içinde" | ölçülmedi |
| İ2 | Ödüller arası boşluk | **30–90 sn** | casual tür standardı | bibo-market'te 45 sn ölü zaman var |
| İ3 | Karar penceresi | **≥ 400 ms** | insan görsel tepkisi ~250 ms + pay | bibo-tumble **251 ms** — kumar |
| İ4 | Komedi duraklaması | **500–800 ms** (tepe 650) | sahne komedisi ölçümü | bibo-tumble **0 ms** |
| İ5 | Sesin olaydan gecikmesi | **0,2–0,5 sn** | nörolojik tatlı nokta | düşüşte yanlış anda |
| İ6 | Olay başına geri bildirim kanalı | **≥ 3** (ses·görsel·hareket) | juice araştırması | birleşmede 3, kamera/haptik/zaman bağlı değil |
| İ7 | Yeni sistem açılış aralığı | **her 1–2 seviyede** | Travel Town L3→L8'de 4 sistem | açılış eğrisi hiç yok |
| İ8 | Günlük görev ön-tamamlanması | **%60–90** | Travel Town daily challenge | günlük görev yok |
| İ9 | Oturum başı tahta doluluğu | **%75–80** (yani %20–25 boş) | Travel Town | ölçülmedi |
| İ10 | Koleksiyon yapısı görünür mü | **evet** | Arizona Üniv. koleksiyon çalışması | albüm var, yapı görünmüyor |
| İ11 | Başarısızlık cezasının ağırlığı | **hafif** | McGraw & Warren iyicil-ihlal | tumble'da saat akıyor, seri sıfırlanıyor |
| İ12 | İlk oturumda SEÇİM sayısı | **≥ 1 gerçek seçim** | ilk oturum araştırması | oyuncuya seçim değil YAPILANDIRMA sunuluyor |

### BEKLENTİ YÖNETİMİ — oyuncunun kafasındaki söz

Araştırmanın en sık tekrarlanan bulgusu: oyuncu bir **söz** bekler ve o sözün
**tutulmasını** bekler.

1. **Görsel söz**: ekranda en parlak/en büyük şey, oyuncunun bakması gereken
   şey olmalı. *(Bizde sipariş diski en parlak nesneydi — düzeltildi.)*
2. **Mekanik söz**: bir şey vurulabilir/sürüklenebilir görünüyorsa öyle olmalı.
   *(Sürükle-bırak eklendi.)*
3. **Ritim sözü**: oyun bir tempo kurduysa onu korumalı; 45 saniyelik ölü zaman
   sözü bozar.
4. **Ceza sözü**: hata ağır cezalandırılmayacaksa, hiç cezalandırılmamalı —
   arada kalan ceza en kötüsüdür.
5. **İlerleme sözü**: "az kaldı" hissi görünür olmalı; koleksiyon güdüsünün
   ikinci şartı budur.

### KURAL
**Her şablon paketi bu 12 eşikle birlikte teslim edilir.** İçerik sayısı hedefi
tutup insan eşiği tutmuyorsa paket **tamamlanmamış** sayılır.
`tools/qa/icerik.py` "kaç tane" der; `tools/qa/his.py` "nasıl hissettiriyor"
sorusunun ölçülebilir kısmını yanıtlar.


### 1.6 EKONOMİ — sektör standardı sayılar
**1 enerji / 2 dakika · maks 100 · tam dolum 3 saat 20 dakika.**
Travel Town ve Merge Mansion birebir aynı. Uydurmaya gerek yok.
**Üçlü para**: yumuşak (coin) + sert (elmas) + inşa malzemesi.

### 1.7 GÜNLÜK ZİNCİR — bitmeyecek hissi
Travel Town: günde **9-35 görev**; bir sonraki görev, mevcut biterken
**zaten %60-90 tamamlanmış**. Liste değil, zincir.

### 1.8 KOLEKSİYON — yapı görünür, set bitmeye yakın
İnsan psikolojisi araştırması: koleksiyon güdüsü ancak **yapı görünürse** ve
**set tamamlanmaya yakınsa** çalışır. En iyi mobil oyunların ~%70'i koleksiyon
katmanı kullanıyor. **Her içerik ekinin albüm karşılığı olacak.**

### 1.9 KONTROL — aksiyon oyununda iki şema
Dead Trigger 2: varsayılan **otomatik ateş** (yalnız nişan al) · gelişmiş
ateş+ADS. Into the Dead 2: **ekranın sol yarısı hareket**.

---

## 2. ŞABLON TABLOSU — 8× BURADAN GELİYOR

| Oyun | ŞABLON (1 paket) | KAP | ×8 sonucu |
|---|---|---|---|
| **bibo-market** | 3 zincir (30 ürün) + 3 karakter + 1 jeneratör seti + 20 hikâye + 1 tema | **bölge** | 24 zincir · 240 ürün · 24 karakter · 160 hikâye · 8 bölge |
| **bibo-dash** | 3 karakter + 3 binek + 18 engel görünümü + 1 davranış + 1 tema + 70 desen | **tur** | 24 karakter · 24 binek · 144 engel · 8 davranış · 8 bölge · 560 desen |
| **bibo-tumble** | 40 parkur + 1 düşme türü + 5 replik + 3 kostüm + 1 tema | **dünya** | 320 parkur · 8 düşme türü · 40 replik · 24 kostüm · 8+4 dünya |
| **bibo-bash** | 28 görev + 10 arena + 6 NPC + 6 patron + 8 prop ailesi + 13 kozmetik | **bölge** | 224 görev · 80 arena · 48 NPC · 48 patron · 64 prop · 104 kozmetik |
| **card-royale** | 7 oyun + 6 tema + 15 kart arkası + 1 kart yüzü + 30 rozet | **koleksiyon** | 56 oyun · 48 tema · 120 arka · 8 yüz · 240 rozet |
| **okey-classic** | 2 varyant + 3 bot kişiliği + 1 taş takımı + 3 masa teması | **masa** | 16 varyant · 24 bot · 8 takım · 24 tema |
| **night-hunt** | 3 silah + 3 düşman + 1 harita + 3 dalga + 3 yetenek | **bölge** | **24 silah** · 24 düşman · 8 harita · 24 dalga · 24 yetenek |
| **aurora-2048** | 1 mod + istatistik + günlük havuz *(görsel dokunulmaz)* | **mod** | 8 mod |

> **Sahibinin "3'se 21 yap" örneği:** night-hunt'ta 3 silah vardı. Şablon 3 silah
> içeriyor, 8 kez tekrarlanıyor → **24 silah**. Hedef birebir tutuyor.

---

## 3. bibo-market — BÖLGE ŞABLONU

**Çekirdek fiil:** sipariş için birleştir.

### 3.1 Şablon: 1 BÖLGE PAKETİ
1. **3 ürün zinciri** (10 kademe) = 30 ürün
2. **3 kasabalı** (görsel + ses + istek eğilimi + 8 adımlı sadakat)
3. **1 jeneratör seti** (zincir başına 1)
4. **20 hikâye bölümü**
5. **1 tema** (görsel dil + ambiyans)
6. **5 sipariş tipi**

### 3.2 Aktif sınır — ÖLÇÜLDÜ
**Bir tahtada aynı anda yalnız 3-4 zincir çalışır.** Ölçüm (22 hücre, 120.000
deneme): 3 zincirde ortalama **5,14** birleşebilir çift ve **%0** kilit;
24 zincirde **0,91** çift ve **%37** kilit. Travel Town'ın "5 aktif jeneratör"
kuralının bizdeki karşılığı budur.

### 3.3 Bölgeler birbirini besler
Bir bölgenin üst kademe ürünü, diğerinin girdisi olur. Aynı mekanik hakkında
her bölgede yeni bir şey öğrenilir — **derinlik budur**.

### 3.4 Ürün tahtada birikmez, akar
Sipariş tamamlanınca ürün tahtadan çıkar; oyuncu tahtaya **%20-25 boş** döner.
**Bunu ölçen test yazılacak.**

### 3.5 Ekonomi
7. **Enerji: 1/2 dakika · maks 100 · tam dolum 3s20dk** (sektör standardı).
8. **Üçlü para**: coin + elmas + inşa malzemesi (bizde şu an tek para var).
9. **Değer katlanarak artacak** — servis `12×2^kademe`, satış `5×2^kademe`.
   *Kanıtlanmış kusur: şu an kademe 3'ten sonra üretmek ZARAR, ve
   birleştirmek satış değerini DÜŞÜRÜYOR.*
10. **"+ SANDIK" bedelli** (sahibinin kararı) + gösterge 10 bölmeli çubuk.

### 3.6 Bitmiş işler ✅
11. ~~Sürükle-bırak~~ · ~~komşuluk şartı~~ · ~~ilk hamle garantisi~~ ·
    ~~"HAMLE 6" hatası~~ · ~~kombo ölü kodu~~ · ~~figür–zemin kontrastı~~ ·
    ~~üst üste binen HUD~~ · ~~dev sipariş diskleri~~ · ~~tahtaya binen prop~~

---

## 4. bibo-dash — TUR ŞABLONU *(Subway Surfers iskeleti birebir)*

**Çekirdek fiil:** şeridi oku, tepki ver.

### 4.1 Şablon: 1 TUR PAKETİ
1. **3 karakter** (siluet + koşu animasyonu + küçük pasif fark)
2. **3 binek** (görünüm + 1 özel yetenek)
3. **1 tema/bölge** (sokak · çarşı · sahil · metro · park · gece · kar · çöl)
4. **1 yeni engel DAVRANIŞI** — asıl derinlik burada
5. **18 engel görünümü** (davranışa bağlı, süs değil)
6. **70 desen**
7. **1 meydan okuma tipi**

### 4.2 Engel davranışı 1 → 8 *(v2'den korunan doğru fikir)*
sabit · hareketli · gecikmeli · **sahte telegraf** · zincirli · daralan ·
hızlanan · seçmeli. *Aynı engel, farklı davranışla yeni bir karar üretir.*

### 4.3 Güç 4 → 12 *(32 DEĞİL)*
Subway Surfers'ta **5** güç var; Battlefield 4 dersi (88 silah, oyuncu boğuldu).
Çarpan karakter/binek eksenine gitti.

### 4.4 Aynı anda çalışan çoklu meydan okuma
Rakipte Marathon · Season · Tag Time Attack · Mystery Hurdles · One Run ·
Floor Is Lava aynı anda açık. Bizde hiç yok.

---

## 5. bibo-tumble — DÜNYA ŞABLONU

**Çekirdek fiil:** komik biçimde düş.

### 5.1 ÖNCE ÇEKİRDEK FİİL — içerikten ÖNCE
1. **DÜŞÜŞ GÖSTERİSİ.** Oyunun adını taşıyan 0,71 saniye ekranda **0 ms**
   kalıyor (`player_tumble.gd:224` düşer, `main.gd:1475` **aynı karede** ışınlar).
   Yapılacak: `Engine.time_scale=0.35` + **650 ms** gerçek-zaman bekleme +
   `HumanRig`'in zaten yazılı ama **hiç çağrılmayan** "Death" klibi
   (`human_rig.gd:64`).
2. **Kurtarış penceresi 251 ms → ~500 ms.** İnsan tepki süresi ~250 ms;
   şu an karar değil **kumar**.
3. **Seyirci tepki verir.** "ON AIR" çerçevesi kurulu, seyirci sessiz.
4. **Ceza hafifler** (McGraw & Warren: ağır ceza mizahı öldürür).
> *320 parkur, düşüş komik değilse 320 katı sıkıntıdır. Sıra önemli.*

### 5.2 Şablon: 1 DÜNYA PAKETİ
5. **10 parkur** · **1 düşme türü** · **5 replik** · **3 kostüm** · **1 tema**
6. Düşme türü 1 → 8: takılma · kayma · savrulma · çarpma · yuvarlanma · uçma ·
   takla · kafa üstü. Her türün kendi sesi, kamerası, repliği.
7. **Her parkur bir şaka kurulumu**: hangi düşme türünü tetiklediği tasarımda
   yazılı olacak.

---

## 6. bibo-bash — BÖLGE ŞABLONU

**Çekirdek fiil:** yık ve tepki gör.

### 6.1 Şablon: 1 BÖLGE PAKETİ
1. **10 arena** (+ gündüz/gece/yağmur/sis varyantı)
2. **28 görev** (8 aile: yıkım · süre · kaçış · patron · kurtarma · yarış ·
   toplama · koruma)
3. **6 NPC arketipi** · **6 patron** · **8 prop ailesi** · **13 kozmetik**

### 6.2 Rakipten alınan iki yapı
4. **Yıkım puanlanabilir beceri olacak** — Goat Simulator'ın kupa sistemi gibi.
   Şu an yıkım sadece oluyor, ödüllendirilmiyor.
5. **Toplanabilir → yeni oynanabilir form.** Kupa toplayınca yeni karakter açılır.

### 6.3 Tepki veren dünya
6. **Kırılan her şey tepki verir**: prop ailesi 8 → 64, her birinin kendi
   kırılma davranışı ve sesi.
7. **NPC oyuncuyu izler, kaçar, alkışlar, çeker.**
8. **Sonuç zinciri (domino)**: bir şeyi kırmak başkasını tetikler.

### 6.4 KURBAN TASARIMI DEĞİŞİYOR — mağaza riski
9. Gerçekçi çizilmiş **masum yaya** yerine abartılı hedefler: robot manken ·
   kâğıt kukla · balon adam · şişme reklam figürü.
   *Schadenfreude savunmasız kurbanda çalışmaz — hem mizah ölür hem
   derecelendirme riske girer.*

### 6.5 Hasar hissi
10. Yumruğa **hazırlık karesi** (temas şu an 0. karede), hit-stop eşiği
    (normal oynanışta hiç çalışmıyor), kamera tepkisi, haptik.

---

## 7. card-royale — KOLEKSİYON ŞABLONU

**Çekirdek fiil:** kart oyununda ustalaş.

### 7.1 Şablon: 1 KOLEKSİYON PAKETİ
1. **7 oyun** · **6 tema** · **15 kart arkası** · **1 kart yüzü** · **30 rozet**

### 7.2 Oyun sayısı değil USTALIK
2. Oyun 48 → **56** (yalnız gerçek klasikler; 384 oyun dünyada yok).
3. **Oyun başına 5 kademeli ustalık yolu** = 280 kademe.
4. İstatistik: kazanma oranı · en iyi süre · seri.

### 7.3 Rakipten alınan
5. **Günlük meydan okuma havuzu 365 gün** — rakiplerin ana elde tutma aracı.
6. **Tema 48 · kart arkası 120 · kart yüzü 8** (rakip: 150+ zemin, 100+ arka).
7. **Rozet 240**, koleksiyon albümüne bağlı.

---

## 8. okey-classic — MASA ŞABLONU

**Çekirdek fiil:** taşı ve rakibi oku.

### 8.1 Şablon: 1 MASA PAKETİ
1. **2 varyant** · **3 bot kişiliği** · **1 taş takımı** · **3 masa teması**

### 8.2 Bot kişiliği — çekirdek fiilin kendisi
2. **24 tanınır bot**: riskli · tutucu · blöfçü · sabırlı ...
   *Okey'in çekirdek fiili rakibi okumaktır; kişiliksiz bot bu fiili yok eder.*
3. **Bot repliği ve tepki sesi** — masayı canlı yapan şey bu.

### 8.3 Varyant 2 → 16
4. Yalnız **kararı değiştiren** varyantlar (Klasik · 101 · 51 · Çift Okey ·
   Eşli · Turbo · Solo · Zamanlı · Kör · Hızlı · Uzun · Puanlı · Turnuva ·
   Günlük · Elleşme · Kasa).
5. **Günlük bulmaca havuzu 365.**

---

## 9. night-hunt — AV BÖLGESİ ŞABLONU

**Çekirdek fiil:** duruma göre doğru silah.

### 9.1 ÖNCE: TELEFONDA OYNANAMIYOR — cevabı rakipte hazır
1. **Dokunmatik kontrol kodda HİÇ YOK.** Dead Trigger 2'nin çözümü:
   - **Varsayılan**: oyuncu yalnız NİŞAN ALIR, hedef artının altına girince
     **otomatik ateş**. Ateş düğmesi yok.
   - **Gelişmiş**: ateş düğmesi + nişan (ADS) düğmesi.
   - Into the Dead 2: **ekranın sol yarısı hareket**.
   *İçerik eklemeden önce bu.*

### 9.2 Şablon: 1 AV BÖLGESİ PAKETİ
2. **3 silah** · **3 düşman** · **1 harita** · **3 dalga tipi** · **3 yetenek**

### 9.3 Silah ve düşman EŞLEŞTİRİLMİŞ
3. Her düşmanın zayıf noktası belirli bir silah eksenine bakar (isabet ·
   menzil · atış hızı). Kodun kendi tasarım notu zaten diyor:
   *"en iyi silah yoktur; duruma göre doğru silah vardır."*
   **Silahı eşleşmeden çoğaltmak = Battlefield 4 hatası.**
4. Harita farklı mesafe/görüş dayatır → silah seçimi değişir.

---

## 10. aurora-2048 — MOD ŞABLONU *(görsel dondurulmuş)*

**Görsel ve oynanış değişmez.** Rakip taraması gösterdi ki 2048 uygulamaları
**tamamen görsel dokunmadan** büyüyor:

1. **8 mod**: Normal · Zamanlı · Hamleli · Zen · **Günlük Bulmaca (herkese aynı
   tahta)** · Fibonacci · Altıgen · Ters.
2. **Geri alma sözleşmesi**: Standart modda güçlendirici, Klasik modda **hiç yok**.
3. **Günlük ödül**: Geri Alma · Ekstra Hamle · Zaman Desteği.
4. İstatistik · başarım · sıralama.
5. Ses katmanı zenginleştirme (259 ses mevcut).

---

## 11. SIRA — NE ÖNCE

1. **Aşama 0 altyapı** — `content_db` sekiz oyuna · koleksiyon çerçevesi ·
   prosedürel varyant üreteci · `tools/qa/icerik.py` · ses katman motoru ·
   paylaşım/klip altyapısı. *Şablon sistemi bunlar olmadan çalışmaz.*
2. **night-hunt dokunmatik kontrol** — oynanamayan oyuna içerik eklenmez.
3. **bibo-tumble düşüş gösterisi** — en yüksek etki / en küçük iş.
4. **bibo-market bölge mimarisi + ekonomi** (ekonomi düzeltmesi yarım kaldı).
5. **bibo-bash kurban tasarımı + tepki sistemi** — mağaza riski.
6. Şablonların 8 tekrarı, oyun oyun.

## 12. KANIT
- `tools/qa/icerik.py` her kategoriyi sayar; bu belgedeki tablo **hedef**,
  araç **gerçek** sayıyı basar.
- **Her sayısal hedef benzetimle sınanır** — v1'in %37 kilidi gözden kaçmıştı.
- Testler · görsel regresyon · figür–zemin kontrastı geçmeye devam eder.
- **Ölçüt geçti demek güzel demek değildir** — her adımda kareye de bakılır.

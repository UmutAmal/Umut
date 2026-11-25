# İZLENEN OYNATMA TESTİ — ne olduğu, neden gerekli olduğu, nasıl koşulduğu

**Sözleşme yeri:** `docs/STUDYO_STANDARDI.md` §2.2 (Eğlence Kapısı'nın ikinci
parçası) · **Bugüne kadar koşulma sayısı: 0** · **Araç:**
`tools/qa/oynatma_kaydi.py`

---

## 1. NEDEN VAR — benim kapatamadığım tek boşluk

Depoda **44 ölçüm aracı** var. Hepsi tek bir soruyu soruyor: *"kusur var mı?"*
Hiçbiri şunu sormuyor: *"eğlenceli mi?"*

Bunun sonucu, son haftaların tam açıklaması:

> **On yedi kapı yeşil olabilir ve oyun sıkıcı olabilir.** Aralarında hiçbir
> çelişki yok. Ben kusursuzluğu ölçüyorum, sen eğlence istiyorsun; bunlar ayrı
> iki büyüklük.

*"Her seferinde ölçüm koşuyorsun, bu yüzden ilerlemiyoruz"* eleştirisinin
yapısal sebebi bu: ölçtüğüm şey, istediğin şey değildi. Ve bunu kendi başıma
ölçemem — oyunu oynayamam, can sıkıntısını hissedemem, bir şeyi anlamadığımı
fark edemem. **Bu kapı tasarımı gereği insan gerektirir.**

### Eğlence kapısının üç parçası — ikisi bende, biri sende

| parça | kim | sekiz oyunda durum |
|---|---|---|
| **2.1 Yazılı hipotez** — *"bu oyun şu sebeple eğlencelidir"*, tek test edilebilir cümle | ben yazarım | **2/8** (bibo-market, bibo-bash) → 6'sını ben yazacağım |
| **2.2 İzlenen oturum** | **sen oynarsın, ben izlerim** | **0/8** ← bu belge |
| **2.3 Benzetim** — 20.000 oturum, 8 ölçüt | ben koşarım | araç hazır, eşikler kalibre |

Benzetim *"oyuncu bir karar verebiliyor mu"* sorusunu matematikle cevaplar.
*"Verdiği karar hoşuna gitti mi"* sorusunu cevaplayamaz. Arada insan var.

---

## 2. NE DEĞİL

Bu "oyna da bir bak, beğendin mi" değil. Beğeni **işe yaramaz veri**: sen
oyunun sahibisin, her şeyin nerede olduğunu biliyorsun, zaten beğeniyorsun.

Ölçülen şey beğeni değil: **oyuncunun neyi ANLAMADIĞI.**

Valve'ın kuralı: *tasarım bir hipotezdir, oynatma testi bir deneydir.* Deneyin
çıktısı puan değil, **iş listesi**.

| işe yaramaz not | işe yarar not |
|---|---|
| "grafikler güzel" | "0:15'te iki kez sağa bastın, hiçbir şey olmadı, sonra ekrana dokundun" |
| "biraz sıkıcı" | "4:20–7:50 arası aynı üç hamleyi tekrar ettin, yeni hiçbir şey açılmadı" |
| "sipariş sistemi iyi" | "üç sipariş aynı anda duruyordu, sen hep en soldakini yaptın; diğer ikisine hiç bakmadın" |

Üçüncü satır neden kritik: bibo-market'in **bütün eğlence hipotezi** oyuncunun
*hangi siparişten vazgeçeceğine karar vermesi*. Eğer hep en soldakini
yapıyorsan, hipotez çürük — ve bunu yalnız izleyerek görebilirim.

---

## 3. KURALLAR — her birinin sebebi var

### 3.1 Sorular testten ÖNCE yazılır
Sonradan yazılan soru, gördüğün şeyi doğrulamak için yazılır. Valve'ın
gerekçesi: *altı ay sonra ekip kendi oyunundaki kafa karışıklığını göremez.*
Bu belgenin §5'i bibo-market için soruları **şimdiden** yazıyor.

### 3.2 Oynarken sana HİÇBİR ŞEY söylemem
Yardım ettiğim an veriyi yok ederim. Ölçülen şey tam olarak *yardım olmadan
anlamadığın şey*. Takılırsan takılman veridir — en değerli veri.

### 3.3 En az 20 dakika
60 saniye yalnız ilk ekranı gösterir. Oyunun gerçek sorunları —
tekrar hissi, ilerlemenin durması, ödülün anlamsızlaşması — **8–15. dakikada**
ortaya çıkar. Sözleşme bu yüzden *"60 saniyelik kare dizisi kanıt sayılmaz"*
diyor.

### 3.4 Yineleme ölçütü
Valve'ın cümlesi: **izlemek dayanılmaz derecede acı verici olmaktan çıkana
kadar yinele.** Bitiş çizgisi bu — bir puan değil.

---

## 4. ⚠ BU TESTİN BİZDEKİ ZAYIFLIĞI — kayda geçsin

Valve protokolü **ekip dışından** biri ister. Sen oyunun sahibi ve
tasarımcısısın. Yani:

- Nerede ne olduğunu biliyorsun → "anlamama" verisi zayıflar.
- Ne olması gerektiğini biliyorsun → eksiği zihninde tamamlarsın.

Üç seçenek, güçlüden zayıfa:

| # | kim oynar | gücü | maliyeti |
|---|---|---|---|
| **A** | Oyunu hiç görmemiş biri (ev halkı, arkadaş). Sen izler not alırsın, ben kaydı okurum. | **En güçlü** — gerçek protokol | başka bir insan gerekir |
| **B** | Sen oynarsın, protokole sıkı uyarak | orta | 20 dk |
| **C** | Haftalardır dokunmadığın bir oyunu sen oynarsın | B'den biraz iyi | 20 dk |

**Hangisi olursa olsun kayda yazılır.** B ile alınan sonucu A'dan gelmiş gibi
sunmayacağım — ölçümün hangi koşulda yapıldığını gizlemek, bu depoda
tekrar tekrar yanlış karar ürettirdi.

---

## 5. HAZIR SORU SAYFASI — bibo-market

**Hipotez (GDD §3'ten):** *"Bu oyun eğlencelidir çünkü oyuncu üç rakip
siparişe bakıp hangisinden VAZGEÇECEĞİNE karar verir."*

Test edilen şey bu tek cümle. Oyun eğlenceliyse vazgeçme kararı yaşanıyordur.

### Oynarken BENİM izlediklerim (sen bunlarla ilgilenme)

| # | gözlem | hipotez için anlamı |
|---|---|---|
| G1 | İlk anlamlı eyleme kaç saniyede ulaştın? | >60 sn ise giriş bozuk |
| G2 | Üç sipariş birden dururken kaçına baktın? | hep biri ise **hipotez çürük** |
| G3 | Hiç bir siparişten açıkça vazgeçtin mi? | hayır ise çekirdek karar yaşanmıyor |
| G4 | Kaç kez durakladın (>3 sn hiç girdi yok)? | durak = ya karar ya kafa karışıklığı |
| G5 | Tekrar eden hamle dizisi oluştu mu, kaçıncı dakikada? | tekrar başladığı an, tasarımın bittiği an |
| G6 | Beklemediğin bir şey olduğunda ne yaptın? | geri alma arıyor musun, yoksa kabulleniyor musun |
| G7 | Enerji bitti mi, bittiğinde ne yaptın? | kapanma noktası mı, tahammül noktası mı |

### Oturumdan SONRA senin cevaplayacakların — 7 soru, kısa cevap

1. **Oyunun amacı nedir?** (Tek cümle. "Bilmiyorum" geçerli ve değerli cevaptır.)
2. **Neyi anlamadın?** Ne olduğunu değil — *anlamadığın anı* söyle.
3. **Hangi an "işte bu" dedin?** Yoksa "yok" yaz.
4. **Hangi dakikada sıkıldın?** Yaklaşık dakika yeter.
5. **Üç siparişten birinden vazgeçtiğin bir an oldu mu?** Olduysa anlat.
6. **Bir daha oynar mıydın, neden?**
7. **Bir şeyi değiştirebilsen ne olurdu?**

> 1. ve 2. soru en önemlileri. Diğer beşi onları çerçeveler.

---

## 6. NASIL KOŞULUR — üç komut

### 1) Oyunu emülatörde/telefonda aç
Oyun **ön planda olmalı**; araç ana ekranı kaydetmeyi reddeder. (Sebep:
bellekteki gerçek vaka — okey-classic tekrar oynatması Android ana ekranına
düşmüştü ve "kayıt alındı" sanılmıştı.)

### 2) Kaydı başlat, sonra oyna
```bash
python3 tools/qa/oynatma_kaydi.py --oyun bibo-market --dakika 20
```
Araç üç sessiz başarısızlığı önler:
- **~180 sn screenrecord tavanı** → parçalara böler, **parça arası kayıp
  saniyeyi ölçer ve raporlar** (gizlemez).
- **Oyun ön plandan düşerse** (çökme / ana ekran) → oturumu **GEÇERSİZ**
  işaretler, çıkış kodu 1.
- **Dar önyükleme diski** → kayıt `/Volumes/ZA/.umuty-qa/oynatma/` altına
  yazılır, cihazdan her parça çekildikten sonra silinir.

Çıktı: `oturum.mp4` + üzerine saniye yazılmış inceleme kareleri.

### 3) 7 soruyu cevapla
Kaydın yanına `notlar.md` olarak koyarım, sen doldurursun.

### Sonra ben ne yaparım
Kareleri sırayla okur, **G1–G7'yi zaman damgasıyla** doldururum. Her kafa
karışıklığı anı numaralı bir tasarım işine dönüşür. Çıktı:
`docs/oynatma/<oyun>-<tarih>.md` — gözlem, sonuç, iş listesi, **ve testin
hangi koşulda (A/B/C) yapıldığı**.

---

## 7. ÖLÇEK — neden bugüne kadar hiç koşulmadı

8 oyun × 20 dk ≈ **3 saat**. Tek seferde istenince hiç yapılmadı. Doğrusu:

**Tek oyun, 20 dakika, bir kez.** Döngünün işlediği kanıtlanır, sonra tekrarlanır.

**Önerim: bibo-market.** Gerekçe — eğlence kapısının diğer iki parçası o oyunda
*zaten hazır*: hipotezi yazılı (GDD §3), benzetimi kalibre edilmiş (§4b).
İzlenen oturum eklenince **bir oyunda kapı uçtan uca kapanmış olur** ve
elimizde çalıştığı kanıtlanmış bir şablon olur. Diğer yedi oyun o şablonu
izler.

# Stüdyo Araştırması — gerçek stüdyolar bir oyunu nasıl üretiyor

> 2026-09-27. Sahibinin talimatı: *"tüm başarılı oyun stüdyolarını, yaptıkları
> tüm işleri, nasıl yaptıklarını araştır… en önemlisi gerçek oyun
> stüdyolarının bir oyunu sıfırdan nasıl ürettikleri. Onların standartlarının
> en iyilerini alıp kendimizin standartlarını sabitleyeceğiz."*
>
> Bu belge **kaynak ve gerekçe**dir. Bağlayıcı kural seti:
> `docs/STUDYO_STANDARDI.md`.

---

## 1. Üretim hattı — sekiz aşama (sektör ortak)

```
konsept → ön üretim → DİKEY DİLİM → üretim → alpha → beta → sertifikasyon
        → çıkış → live ops
```

| aşama | biten şey |
|---|---|
| Konsept | yüksek kavram, hedef oyuncu, çekirdek fantezi |
| Ön üretim | GDD, prototip, riskler çözülmüş |
| **Dikey dilim** | *"görünüşü, sesi ve oynanışıyla nihai oyun gibi"* tek kesit; hedef kalite barını tutturur. AAA'da **15-60 dakika** nihai kaliteye yakın oynanış |
| Üretim | tüm sistem ve içerik, yinelemeli sprintler |
| **Alpha** | **özellik tamam** — planlanan her özellik oyunda, cila eksik olabilir |
| **Beta** | **içerik tamam**, optimizasyon odaklı |
| Sertifikasyon / Gold | mağaza gerekleri, yayın adayı |
| Live ops | çıkış sonrası içerik döngüsü |

**Dikey dilimin ikinci işlevi çoğu kez unutulur:** yalnız kalite barını
kanıtlamaz, **GDD'nin ve takvimin prova koşusudur.** Ön üretimde görünmeyen
şeyler burada çıkar; kâğıtta harika duran tasarım oynandığında tutmuyorsa
orada anlaşılır.

*Kaynak:* [game-ace — full cycle](https://game-ace.com/blog/game-development-stages/) ·
[production pipeline](https://videogamedevelopmentauthority.com/game-development-production-pipeline) ·
[vertical slice](https://en.wikipedia.org/wiki/Vertical_slice) ·
[vertical slicing](https://hacknplan.com/blog/understanding-vertical-slicing)

---

## 2. Rockstar — kalite nasıl sabitleniyor

- **Ayrıntı üretimin her parçasında sorgulanır:** her bileşen *bütünle
  ilişkisi içinde* sorgulanır, denetlenir ve anlaşılır.
- **Her plan, standardı tutturana kadar tekrar tekrar gözden geçirilir ve
  yinelenir.** Plan bir kez yazılıp geçilen şey değildir.
- Take-Two CEO'su: *"Rockstar'ın cevabı mükemmeli aramaktır. Mükemmelden
  azına razı olmamak."*
- RDR2'de birden çok stüdyo paralel çalıştı (dünya kurulumu, animasyon,
  seslendirme, mocap, oynanış); her öğe standarda ulaşana kadar rafine edildi.
- **Dürüst not:** bu kültürün belgelenmiş maliyeti **crunch**. Standardı
  alıyoruz, çalışma biçimini değil.

**Çıkarım:** "bitti" kararı tarihe değil **bara** bağlanır; ve hiçbir parça
tek başına değil, bütünle ilişkisi içinde değerlendirilir.

*Kaynak:* [get2growth](https://get2growth.com/rockstar-games/) ·
[Take-Two "seek perfection"](https://sportskeeda.com/gta/news-rockstar-s-answer-just-seek-perfection-gta-6-publisher-discusses-hurdles-development-process) ·
[RDR2 development](https://ultimatepopculture.fandom.com/wiki/Development_of_Red_Dead_Redemption_2) ·
[crunch](https://kotaku.com/inside-rockstar-games-culture-of-crunch-1829936466)

---

## 3. Nintendo — eğlence bir özellik değil, ŞARTNAME

- **Iwata:** *"Bu iş eğlenceli değilse neden yapıyoruz?"* — **eğlence
  sonradan eklenen bir özellik değildir; bütün makinenin hizmet ettiği
  şartnamedir.**
- **Miyamoto: önce prototip, eğlenceyi BUL.** İçerik eğlenceden sonra gelir.
- **"Form işlevi izler"** — mekanik görünüşü belirler, tersi değil.
  Miyamoto'nun yaklaşımı endüstriyel tasarımdan gelir: *"ürün, sanat değil."*
- **Miyamoto'nun oynatma testi:** oyunu hiç bilmeyen birini bul, eline
  kumandayı ver, **arkasından hiçbir açıklama yapmadan izle**; neye nasıl
  tepki verdiğini ve **neyi anlamadığını** ayrıntısıyla not et.
- Tasarım çekirdeği: benzersiz bir fikirle başla · **"birincil eylem"e**
  odaklan · duygusal deneyim hedefle · oynatarak öğret · işleyeni tekrarla.

**Çıkarım:** bu programda dört kez "önce sanat ve ses" planı yazıldı ve
dördü de reddedildi. Sebebi burada yazılı: form işlevi izler.

*Kaynak:* [NYFA — Nintendo design](https://www.nyfa.edu/student-resources/nintendo-can-teach-us-game-design/) ·
[Iwata, Miyamoto'nun yöntemi](https://www.gamedeveloper.com/design/new-iwata-interview-tackles-miyamoto-s-method-nintendo-history) ·
[Iwata felsefesi](https://blakecrosley.com/blog/engineering-philosophy-satoru-iwata) ·
["ürün, sanat değil"](https://automaton-media.com/en/news/shigeru-miyamotos-background-in-industrial-design-explains-his-pragmatic-product-not-art-approach-to-making-games-nintendo-veteran-says/)

---

## 4. Supercell — "öldür" kapısı

- Döngü: **Build → Test → Refine → Test → Kill.** Prototiplerin çoğu geniş
  kitleyi hiç görmeden öldürülür; sektörün en seçici greenlight süreci.
- **Her sabah şirket geneline tüm oyunların metrikleri e-postalanır.** Eşiği
  tutturmayan kapatılır.
- Soft-launch bölgesel koşulur; **eşik tutmadan bir sonraki milestone
  verilmez.**
- **Squad Busters dersi:** beta yalnız çekirdek oynanışa baktı ve sadece D7'yi
  doğruladı; soft launch bir ay sürdü — uzun vadeli elde tutma ve para kazanma
  **hiç doğrulanmadı**. Oyun kapandı.

**Çıkarım:** eşiksiz ilerleme yok. Sahibi "konseptler kalsın" dediği için
konsept öldürmüyoruz — ama **özellik öldürmek zorundayız.**

*Kaynak:* [lean approach](https://www.pocketgamer.biz/the-lean-approach-to-game-development/) ·
[Mo.co launch felsefesi](https://naavik.co/digest/mo-co-and-supercells-new-launch-philosophy/) ·
[Squad Busters kapanışı](https://tech-insider.org/squad-busters-shutdown-supercell-2026/)

---

## 5. Soft-launch kapıları — sektör rakamları

| kapı | geçme eşiği | başarısızlık anlamı |
|---|---|---|
| D1 elde tutma | ≥%25 (casual/hybrid hedef **~%40**) | değer önerisi temelden bozuk |
| D7 elde tutma | ~%20 · **D7/D1 ≥0,4-0,5** | döngü ya da ilerleme sorunu |
| D30 | yüksek tek haneli | alışkanlık oluşmuyor |
| Çökmesiz oturum | ≥%99 (üst stüdyolar **%99,5+**) | ücretli kurulumda her çökme yanmış para |
| LTV:CAC | ≥**3:1** | ölçeklenemez |
| FTUE | öğretici tamamlama ve ilk "aha" anındaki düşüş | **en büyük düşüş = sıradaki tasarım işin** |

Karar çerçevesi: **GO** · **ITERATE** · **KILL**. Kural cümlesi:
***"feel is not a metric."***

*Kaynak:* [soft launch gates](https://game-developers.org/soft-launch-gates-the-data-driven-playbook-to-stop-scaling-leaky-games)

---

## 6. Valve — eğlence nasıl anlaşılır

- **Tasarım bir hipotezdir, oynatma testi bir deneydir.**
- Seviye tasarımcıları **her cuma** test eder; oturumda **ekip dışından** biri
  bulunur. 6-8 kişilik alt ekip, haftalık döngü.
- Yineleme ölçütü: ***"oynatma testini izlemek artık dayanılmaz derecede acı
  verici olmayana kadar."***
- **Sorular testten ÖNCE yazılır.** Altı ay sonra ekip kendi oyunundaki kafa
  karışıklığını göremez — testin sebebi tam olarak budur.
- **~10 oyuncu** kullanılabilirlik sorunlarını ve eğlence engellerini
  ortaya çıkarmaya yeter.

**Çıkarım:** bizim en büyük boşluğumuz. Oynatma testi protokolümüz yok.
**Sahibi hem yapımcı hem dış gözdür** ve bu rol yazılı hâle getirildi.

*Kaynak:* [Valve'ın gizli silahı](https://gmtk.substack.com/p/valves-secret-weapon) ·
[playtest pratiği](https://gamedesignskills.com/game-design/playtest/) ·
[Level Design Book](https://book.leveldesignbook.com/process/blockout/playtesting)

---

## 7. Playrix — mobil üretim yapısı

- **Özellik başına mini-ekip:** Ekip Lideri (mini-yapımcı rolündeki oyun
  tasarımcısı) + 0-2 programcı + 0-2 sanatçı (UI dahil) + 0-1 QA.
  Her mini-ekip kendi başına sonuç üretebilecek kadar donanımlı.
- **Ekip Lideri:** tasarım belgesini yazar · herkesin anladığından emin olur ·
  süreci denetler · sanata geri bildirim verir · yapımcıyla onaylatır ·
  dengeler · **sonucun ilk fikre uyduğunu garanti eder.**
- Akış: **FİKİR → Tasarım Belgesi → Üretim → İç İnceleme → DIŞ İnceleme →
  Gönderim.**

**Çıkarım:** birebir uyarlanabilir. Ben mini-ekibim; sahibi yapımcı ve dış
inceleme. Eksik olan tek şey **yazılı tasarım belgesi** — bugüne kadar
hiçbir oyunun GDD'si yoktu.

*Kaynak:* [Game design at Playrix](https://www.slideshare.net/SerbianGamesAssociation/game-design-at-playrix)

---

## 8. GDD — tasarım belgesi ne içerir

- Oyun özeti: yüksek kavram · tür ve platform · hedef oyuncu · çekirdek
  fantezi · mevcut kapsam
- **Tasarım sütunları — somut ölçütlerle**
- Çekirdek döngü
- Oyuncu eylemleri · kısıtlar · geri bildirim · durumlar · ödüller · sonuçlar
- İlerleme, ekonomi, kaynaklar, yetenekler ve **bağımlılıklar**
- Bölge: hedef · niyet · rota · blockout · tempo · riskler · doğrulama

**Milestone disiplini:** milestone'lar **son varlığa kadar özgül** olmalı.
Yayıncı parayı ancak önceden tanımlanmış ölçütleri karşılayan **çalışan
build** teslim edilince öder. Sıra: prototip → ilk oynanabilir → dikey dilim.

*Kaynak:* [modern GDD](https://www.codecks.io/blog/writing-modern-game-design-documents/) ·
[publisher milestones](https://salivity.github.io/game-development/article/publisher-milestones-in-game-development)

---

## 9. Performans bütçeleri — mobil sert sayılar

| ölçü | düşük seviye Android | orta seviye |
|---|---|---|
| kare süresi | **16,67 ms** (60 Hz) | aynı |
| çizim çağrısı | **<200** | **<100-150** |
| ekrandaki üçgen | ~50.000 (muhafazakâr) | modern orta seviye 300-500 bin |
| bellek | **<1 GB** (kullanılabilir <1,5 GB) | **<2 GB** |
| kahraman karakter | **1.500-5.000 üçgen** | aynı |

**Kritik:** modern GPU'da **çizim çağrısı, saydam katman overdraw'ı ve doku
belleği** üçgen sayısından pahalıya mal olur. "Az poligon" tek başına
optimizasyon değildir.

*Kaynak:* [poligon bütçeleri 2026](https://low-poly.com/blog/polygon-budgets-by-platform-2026) ·
[Android GPU/bellek](https://5stardesigners.com/blog/android-game-performance-optimization-gpu-memory-guide/) ·
[mobil poligon bütçesi](https://www.messypoly.com/learn/polygon-budgets-mobile-games)

---

## 10. Ses — yayın standardı

- **Mobil hedef: −16 LUFS** (AES tavsiyesi; üstüne çıkılmaz).
- Konsol referansı **−23 LUFS** (Sony / EBU R128), aralık −25…−20.
- **Gerçek tepe en çok −1 dBTP** (R128 üretim sınırı).
- Normalleştirme *dinamik aralığı artırma* imkânı verir: her şeyi duvara
  dayamak yerine kontrast kurulur. Mobilde dinamik aralık konsoldan dardır —
  oyun gürültülü ortamda, hoparlörden oynanır.

**Bizdeki boşluk:** hiçbir ses varlığında LUFS ölçümü yoktu. "Cılız ses"
şikâyetinin ölçülebilir kısmı büyük ihtimalle burada.

*Kaynak:* [yükseklik ve kulak yorgunluğu](https://mcvuk.com/development-news/audio-loudness-for-gaming-the-battle-against-ear-fatigue/) ·
[konsol/mobil aralıklar](https://designingsound.org/2013/02/20/different-loudness-ranges-for-console-and-mobile-games/) ·
[EBU R 128](https://en.wikipedia.org/wiki/EBU_R_128)

---

## 11. Erişilebilirlik — Xbox Accessibility Guidelines

- Metin **sans-serif** olmalı ya da seçenek sunulmalı.
- Metin/zemin kontrastı **≥4,5:1**, *tüm* zeminlere karşı.
- **Kırmızı-yeşil tek başına bilgi taşımaz** — renk daima ikinci bir işaretle
  (biçim, simge, yazı) birlikte.
- Altyazı/bildirim metni daha büyük olmalı: ekranda kısa kalır, hızlı
  okunabilmeli.
- Mobil dokunma hedefi boyutu ve yerleşimi için ayrı pratik seti var.

**Bizdeki durum:** dokunma eşiği (88) ve HUD kontrastı var; oyun ALANI
kontrastı `figureground.py` ile ölçülüyor (bibo-market 1,11:1 → 3,47:1).
**Kırmızı-yeşil kuralı hiç denetlenmiyor.**

*Kaynak:* [XAG 102](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/102) ·
[XAG 104 altyazı](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/104)

---

## 12. F2P ekonomi tasarımı

Dört parça: **para birimleri · musluklar (faucet) · lavabolar (sink) ·
dönüştürücüler.**

- **Musluk** ilerleme hızını belirler (bölüm bitirme, günlük giriş, görev,
  ödüllü reklam). **Lavabo** parayı geri alır.
- En az **çift para**: yumuşak + sert. Bedava oyuncunun her zaman kazanacak
  bir şeyi, ödeyen oyuncunun almaya değer bir şeyi olmalı.
- **Para akışı gerçekçi senaryolarla ZAMAN ÜZERİNDE modellenir; lavabo/musluk
  oranı hedefi belirlenir.**
- Sağlıklı ekonomi sade başlar: bir-iki net kaynak, **önemli** lavabolar,
  kasıtlı ilerleme yolu.
- Para kazanma baskısı **motivasyon** gibi hissedilmeli, engel gibi değil —
  farkı yaratan **tempo**dur.

**Bizdeki durum:** üç para var (coin · elmas · malzeme), enerji rakamları
rakiple birebir (100 maks, 1/2 dk, 3s20dk dolum). Ama **akış modellenmemiş**,
lavabo/musluk oranı yok.

*Kaynak:* [F2P ekonomi tasarımı](https://machinations.io/articles/game-economy-design-free-to-play-games) ·
[Unity ekonomi rehberi](https://unity.com/how-to/building-game-economy-guide-part-2) ·
[kalıcı F2P ekonomisi](https://mobilefreetoplay.com/bible/building-lasting-free-play-economy/)

---

## 13. HÂLÂ AÇIK OLAN KOLLAR

Bu tur **üretim yöntemini** kapattı. Açık kalanlar:

| kol | neden önemli |
|---|---|
| Stüdyo derinlemesine incelemeleri | Naughty Dog, FromSoftware, Blizzard, King, Habby, Voodoo — her birinin kendi disiplini var |
| Post-mortem'ler | Başarısızlık analizleri en öğretici kaynak |
| Live ops operasyon modeli | Sezon yapısı, etkinlik takvimi, içerik hattı temposu |
| Sanat üretim hattı | Stil kılavuzu → konsept → blockout → varlık → inceleme |
| QA ciddiyet modeli | Hata sınıflandırma (A/B/C), triyaj, cihaz matrisi |
| Anlatı ve ton kılavuzu | Beş dilde metin üretiyoruz, ton kuralı yok |

---

## İlgili depo belgeleri

- `docs/STUDYO_STANDARDI.md` — bu araştırmadan sabitlenen **bağlayıcı** kural seti
- `docs/RAKIP_TARAMASI.md` — 8 tür, 19 rakip, oyun başına iskelet ve envanter
- `docs/INSAN_ARASTIRMASI.md` — 6 açı, ~90 bulgu (oyuncu psikolojisi)
- `docs/ELLE_TEST_BULGULARI.md` — cihazda gözle bulunan kusurlar

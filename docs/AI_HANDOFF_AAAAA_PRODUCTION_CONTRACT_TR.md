# Umuty AI Devir Dosyası ve AAAAA Üretim Sözleşmesi

Oluşturulma tarihi: 2026-06-04 16:11:23 +0300

Bu dosya yeni bir sohbette, yeni bir ajanla veya başka bir geliştiriciyle projeye devam edilmeden önce okunması gereken ana yönlendirici belgedir. Bu dosya bir "özet geçelim" belgesi değildir. Bu dosya Umuty evreninin kalite sözleşmesi, çalışma tarzı, yapılmış işler, kalan işler, yasak yaklaşımlar, telif güvenliği, oyun bazlı büyütme hedefleri ve yeni ajanların projeye nasıl davranması gerektiğini anlatan devir anayasasıdır.

## En Kritik Talimat

Umuty projeleri küçük prototip, kısa deneme, "şimdilik çalışsın", "sonra güzelleştiririz" veya "azla yetinelim" mantığıyla ele alınmayacak. Hedef depodaki on bir oyunun (aurora-2048, bibo-bash, bibo-dash, bibo-market, bibo-tumble, card-royale, ilmek, night-hunt, okey-classic, payanda, sudoku-mozaik) ve gelecekte eklenecek her oyunun profesyonel, dolu, görsel olarak güçlü, ses olarak karakterli, eğlenceli, uzun ömürlü ve markete çıkabilecek seviyeye getirilmesidir.

Kalite hedefi: AAA, hatta kullanıcının ifadesiyle AAAAA seviyesine yaklaşan üretim disiplini.

Bu ifade tek başına sınırsız bütçeli stüdyo anlamına gelmez. Anlamı şudur:

- Ele alınan her bölüm yarım bırakılmadan, tüm katmanlarıyla tamamlanır.
- Görsel kalite küçük oyun bahanesiyle düşürülmez.
- Ses, animasyon, UI, içerik, zorluk, ödül, lokalizasyon, kayıt sistemi ve test birlikte düşünülür.
- Placeholder sadece geçici üretim aracıdır, final kabul edilemez.
- "Oyun çalışıyor" yeterli değildir; oyun güzel, anlaşılır, komik, tok, tatmin edici ve tekrar oynanabilir hissettirmelidir.
- Basitlik yalnızca kullanıcı deneyiminde olabilir; üretim kalitesi basit veya ucuz görünmemelidir.

## Kullanıcının Ana Niyeti

Kullanıcı mobil oyun üretimi konusunda kod bilgisi olmayan ama güçlü bir kalite beklentisi olan proje sahibidir. Bu yüzden yeni ajan kullanıcıya işi bırakmamalı, adımları kendisi yürütmeli, ne yaptığını açıkça yazmalı ve riskli kararları nazikçe açıklamalıdır.

Kullanıcının tekrar tekrar vurguladığı niyet:

- 8-17 yaş aralığında mobil oyun tüketen kitleye hitap eden hızlı, komik, trend hissi olan oyunlar.
- Shitpost, internet mizahı, absürt enerji ve paylaşılabilir komik anlar.
- Ancak telifli meme yüzleri, marka logoları, ünlü/streamer benzerlikleri, sosyal medya screenshotları, fan art veya şarkı kullanımı kesinlikle yok.
- Oyunlar kısa ve bir günde biten işler olmayacak.
- Her oyunda çok fazla içerik, görsel zenginlik, ses çeşitliliği, ödül, koleksiyon ve ilerleme hissi olacak.
- Kullanıcı "maliyet" konusunda hassas. İlk hedef backend, ücretli asset paketi, ücretli servis veya reklam ağı olmadan offline-first mobil ürünlerdir.
- App Store ve Google Play dışında zorunlu olmayan ücretlerden kaçınılır.
- Proje tek bir yerde düzenli tutulur. Şu an aktif tek proje konumu: `/Volumes/ZA/Umuty`.

## Aktif Tek Kaynak Konumu

Bu repo artık harici diskte devam etmelidir:

```text
/Volumes/ZA/Umuty
```

Eski iç disk çalışma alanı:

```text
/Users/macbook/Documents/New project
```

Bu eski konum byte doğrulama ve kontrol sonrası silinmiştir. Yeni ajanlar eski yoldan devam etmemeli, eski yolu yeniden oluşturmamalı, dosya ararken veya komut çalıştırırken `/Volumes/ZA/Umuty` kökünü kullanmalıdır.

Repo hedefi:

```text
https://github.com/UmutAmal/Umut
```

Repo slug `Umut` olarak kalabilir. Yayıncı/marka adı `Umuty` olarak kabul edilmiştir.

## Mutlak Yasak Yaklaşımlar

Aşağıdaki yaklaşım ve cümleler üretim felsefesi olarak yasaktır:

- "Azla yetinelim."
- "İdare eder."
- "Şimdilik böyle yapalım, sonra geliştiririz."
- "MVP diye basit bırakalım."
- "Görsel önemli değil, mekanik yeter."
- "Sesleri sonra koyarız."
- "Placeholder final gibi kalsın."
- "Bir iki bölüm yeter."
- "Telif kontrolünü sonra yaparız."
- "Tek dil yapıp sonra çeviririz."
- "Log yazmadan geçelim."
- "Validasyon çalışmadan tamam diyelim."
- "Mobil performansı en sona bırakalım."

Not: Gelecek genişleme planı yazmak yasak değildir. Yasak olan şey, ele alınan mevcut parçayı eksik bırakıp "sonra geliştiririz" diye kaliteyi ertelemektir. Her üretim dilimi kendi içinde markete yakışır kaliteye yaklaşmalıdır.

## Tek Dokunuşta Üst Seviye Kuralı

Bir ajan bir ekranı, sistemi, asset ailesini, oyun mekaniğini, stage paketini, karakteri, ses ailesini veya UI parçasını ele alıyorsa sadece çalıştırmakla yetinemez.

Ele alınan bölüm için minimum tamamlanma kapsamı:

- Oynanış davranışı tamamlanır.
- Görsel kimlik uygulanır.
- Animasyon, geçiş veya hareket hissi eklenir.
- Ses tepkisi veya müzik bağlantısı eklenir.
- Türkçe ve İngilizce metinler eklenir.
- Asset manifest/provenance kaydı yapılır.
- Save/unlock/reward etkisi varsa kayıt sistemiyle uyumlu yapılır.
- Mobil ekran oranı, güvenli alan ve dokunmatik deneyim düşünülür.
- QA/validator çalıştırılır.
- İş kaydına tarih, komut, değişen dosya, gerekçe, risk ve sonraki adım yazılır (kayıt yeri için aşağıdaki "Log Kuralı" bölümüne bak).

Bu kural, projenin yavaş ama sağlam büyümesi içindir. Hız için kalite kırpılmaz.

## Şu Ana Kadar Yapılmış Ana İşler

Genel repo ve marka:

- Ana marka `Umuty` olarak seçildi.
- JoltNoodle benzeri önceki kimliklerden uzaklaşıldı.
- Ana README, marka dokümanları, legal/IP notları ve repo setup dokümanları Umuty yönüne çekildi.
- `branding/` altında Umuty logo sistemi ve oyunlara ait alt-logo ailesi oluşturuldu.
- Store-safe oyun adları belirlendi:
- `Meme Dash Arena`
- `Merge Meme Market`
- `Parkour Fail Simulator`
- `Chaos Street Arena`
- Repo düzeni monorepo olarak kuruldu.
- Eski dört oyuna ayrı `LOG.md` dosyası verilmişti; bugün `games/*/LOG.md` YOKTUR, iş kaydı `docs/KALAN_ISLER.md`'dedir.
- Her anlamlı değişiklikte detaylı log tutma kuralı benimsendi.

Teknik temel:

- Godot hedefi `Godot 4.6.1` olarak planlandı.
- Her oyun ayrı Godot projesi olarak tutuluyor (bugün on bir oyun, hepsi `games/<slug>/` altında; emekli eski dört oyun `games/Eski/` altında).
- Ortak çekirdek `shared/godot/umuty_core` altında büyütülüyor.
- Ortak sistemler için temel kurgu oluşturuldu:
- save/load
- locale runtime
- stage library
- reward/unlock mantığı
- asset manifest kontrolü
- debug/QA yardımcıları
- Oyun stage verileri kod içine gömülmeden JSON/data odaklı yapıya taşındı.
- `python3 scripts/validate_repo.py` validatörü mevcut ve son kontrolde geçmiştir.

İçerik omurgası:

- Her oyun için `360` ana stage/görev hedefi oluşturuldu.
- Toplam ana içerik hedefi `1440` playable stage/görevdir.
- Her oyunda `content_expansion.json` ve `content_catalog.json` bulunur.
- Her oyunda `game_config.json` ve `stages.json` bulunur.
- Son validator sonucu: 360-stage data, manifestler, localization dosyaları, expansion blueprintleri ve content catalogları tutarlı.

Oyunlar:

- `Meme Dash Arena`: runner temelli kampanya, dünya/stage yapısı, mutator, skin/emote/trail yönü, stage mastery hedefleri.
- `Merge Meme Market`: merge puzzle, district/görev yapısı, item zinciri, order card, shop upgrade ve koleksiyon yönü.
- `Parkour Fail Simulator`: parkur/fail komedisi, zone/stage yapısı, medal, hızlı retry, ghost/fail gallery yönü.
- `Chaos Street Arena`: sandbox/brawler, map/mission yapısı, breakable prop, NPC, boss, freeplay ve komik kaos yönü.

Görsel ve ses tarafı:

- Repo-owned SVG moodboard ve prop sheet kaynakları `assets/source/` altında oluşturuldu.
- Audio source/rendered klasörleri oluşturuldu.
- Procedural/sentetik ses ve loop üretim yaklaşımı benimsendi.
- Görsel kalite için `docs/VISUAL_POLISH_GUIDE.md`, `docs/MEGA_PRODUCTION_ROADMAP.md`, `docs/TOOLING_PIPELINE.md`, `docs/COMPETITIVE_VISUAL_AUDIT.md` gibi yönlendirici dosyalar oluşturuldu.
- Store listing, screenshot ve export varlıkları için script altyapıları oluşturuldu.

Lokalizasyon:

- Oyunlar iki dilli olacak: Türkçe ve İngilizce.
- Yeni UI metinleri tek dilde bırakılmamalıdır.
- Dil değişimi oyun içinde görünür ve test edilebilir olmalıdır.

Mobil/QA:

- Android, iOS, Appium, Godot scene smoke, gameplay smoke, mobile export smoke ve store metadata kontrolleri için script altyapıları oluşturuldu.
- Sistem tarafında Godot kuruldu.
- Xcode kurulumu tamamlandı bilgisi kullanıcıdan geldi.
- Appium kurulumu yapıldı bilgisi kullanıcıdan geldi.
- Store-ready hedefine kadar Android/iOS test zinciri canlı tutulmalıdır.

Dosya taşıma:

- Proje harici diske taşındı.
- Eski ve yeni konum arasında proje dosyaları için byte/diff kontrolü yapıldı.
- `.git` dinamik metadata/socket farkları dışında proje içeriği uyumlu kabul edildi.
- Eski iç disk çalışma alanı silindi.
- Tek aktif kaynak `/Volumes/ZA/Umuty` olarak kabul edildi.

## Mevcut Repo Haritası

Kök yapı:

```text
assets/                        -> kaynak görseller, manifestler
audio/                         -> kaynak sesler, render edilmiş sesler, manifestler
branding/                      -> Umuty marka sistemi ve oyun logoları
docs/                          -> tasarım, legal, QA, üretim, store ve devir belgeleri
games/meme-dash-arena/         -> Oyun 1 doküman + Godot proje
games/merge-shitpost-market/   -> Oyun 2 doküman + Godot proje
games/parkur-fail-simulator/   -> Oyun 3 doküman + Godot proje
games/chaos-street-arena/      -> Oyun 4 doküman + Godot proje
scripts/                       -> jeneratörler, validatorler, QA scriptleri
shared/godot/umuty_core/       -> ortak Godot çekirdeği
store/                         -> store hazırlığı ve metadata
```

Önemli dokümanlar:

```text
README.md
CODEX_MASTER_PLAN.md
docs/MEGA_PRODUCTION_ROADMAP.md
docs/VISUAL_POLISH_GUIDE.md
docs/TOOLING_PIPELINE.md
docs/QA_TESTING.md
docs/LEGAL_IP_CHECK.md
docs/THIRD_PARTY_CC0_ASSETS.md
docs/LOCALIZATION.md
docs/SINGLE_SOURCE_OF_TRUTH.md
docs/AI_HANDOFF_AAAAA_PRODUCTION_CONTRACT_TR.md
```

Her ajan öncelikle bu dosyayı, sonra `README.md`, sonra `CODEX_MASTER_PLAN.md`, sonra `docs/MEGA_PRODUCTION_ROADMAP.md` dosyasını okumalıdır.

## Telif ve Legal Güvenlik Kuralları

Telif güvenliği pazarlık konusu değildir.

Kullanılabilir kaynak türleri:

- Repo içinde bizim ürettiğimiz orijinal assetler.
- CC0 assetler.
- Public domain assetler.
- OFL lisanslı fontlar.
- Kullanım sayfası, lisans sayfası, kaynak URL, indirme tarihi ve kullanım amacı manifestte kayıtlı olan güvenli üçüncü taraf kaynaklar.

Kullanılamaz kaynak türleri:

- CC-BY assetler.
- GPL, LGPL veya copyleft assetler.
- Lisansı belirsiz "no copyright" diye etiketlenmiş ama doğrulanmamış paketler.
- Gerçek meme yüzleri.
- Ünlü, streamer, influencer veya gerçek kişi benzerliği.
- Marka logoları.
- Fan art.
- Film, dizi, oyun, anime, çizgi film karakterleri.
- Sosyal medya screenshotları.
- Şarkılar, remixler, sample packleri veya lisanssız müzikler.
- Gerçek platform arayüzlerine benzeyen UI kopyaları.
- Başka oyunun ikon/sprite/ses hissini doğrudan taklit eden varlıklar.

Mizah güvenliği:

- Shitpost enerjisi serbesttir.
- Absürt nesneler, uydurma karakterler, hayali internet kültürü ve güvenli parodiler serbesttir.
- Gerçek meme adı/yüzü/markası yerine özgün, tuhaf, markasız ve repo-owned tasarımlar kullanılmalıdır.
- Mizah çocuk/ergen kitleye uygun, store-safe ve yaş derecelendirmesi açısından kontrollü olmalıdır.
- Küfür, nefret, taciz, ayrımcılık, politik sembol, gerçek kişiye saldırı veya riskli cinsel içerik kullanılmamalıdır.

## Asset Provenance Kuralı

Her runtime asset için kayıt gerekir.

Minimum provenance alanları:

- asset id
- oyun
- kaynak dosya
- export hedefi
- üretici veya kaynak
- lisans tipi
- oluşturma/indirme tarihi
- kullanım amacı
- runtime referansı
- legal durum

Manifest dışı asset ship edilemez. Build'e giren her asset manifestte görünmelidir. Manifestte olmayan ama projede kullanılan assetler validator hatası sayılmalıdır.

## İki Dil Kuralı

Her yeni metin Türkçe ve İngilizce eklenir.

Bu kapsama girenler:

- menü
- buton
- stage adı
- dünya/bölge/zone/map adı
- görev açıklaması
- ödül açıklaması
- tutorial
- debug dışı kullanıcıya görünen hata
- result screen
- unlock metni
- store-safe metadata taslakları
- settings
- dil değiştirici

Tek dilde eklenen kullanıcı metni tamamlanmış sayılmaz.

## Log Kuralı

Her anlamlı değişiklik `docs/KALAN_ISLER.md` dosyasına işlenir. Yalnız o dosyanın SON bölümü bugünü anlatır; eski satırlar bayattır.

Bu belge ilk yazıldığında her oyunun kendi `LOG.md` dosyası vardı ve değişiklik dört oyunu etkiliyorsa dört log birden güncelleniyordu (`games/meme-dash-arena/LOG.md`, `games/merge-shitpost-market/LOG.md`, `games/parkur-fail-simulator/LOG.md`, `games/chaos-street-arena/LOG.md`). Bu dört oyun emekli oldu ve `games/Eski/` altındadır; bugün depoda hiç `games/*/LOG.md` yoktur (ölçüm: `ls games/*/LOG.md`). Değişiklik birden çok oyunu ya da ortak sistemi etkiliyorsa etkilenen oyunların hepsi tek bir KALAN_ISLER girdisinde adıyla anılır.

Log formatında şu alanlar bulunmalıdır:

- tarih, saat, timezone
- ne yapıldı
- hangi komutlar çalıştırıldı
- komut çıktısı özeti
- hangi dosyalar değişti
- neden yapıldı
- riskler ve varsayımlar
- sıradaki adım

Log yazılmadan yapılan iş üretim hafızasına girmemiş sayılır.

## Validasyon ve QA Kuralı

Bir değişiklikten sonra mümkün olan en kapsamlı doğrulama yapılmalıdır.

Temel komut:

```bash
python3 scripts/validate_repo.py
```

Kapsama göre çalıştırılabilecek ek kontroller:

```bash
python3 scripts/check_asset_tooling.py
python3 scripts/check_single_source_ready.py
python3 scripts/run_godot_scene_smoke.py
python3 scripts/run_gameplay_smoke.py
python3 scripts/run_all_qa.py
python3 scripts/validate_mobile_exports.py
python3 scripts/validate_store_metadata.py
```

Android/iOS hedefi için:

- Godot export ayarları kontrol edilir.
- Android export smoke yapılır.
- iOS export veya Xcode smoke yapılır.
- Appium smoke testleri, cihaz/simülatör hazırsa çalıştırılır.
- FPS/RAM/dokunmatik gecikme gibi mobil kalite unsurları erken ölçülür.

Bir test çalıştırılamadıysa neden açıkça yazılır. Çalıştırmadan "geçti" denmez.

## Market Kalite Tanımı

Bir ekran screenshot-ready sayılmadan önce:

- Arka plan düz renk olmamalıdır.
- Foreground, midground ve background ayrımı olmalıdır.
- Işık, gölge, parıltı, doku veya atmosfer olmalıdır.
- UI paneli bilinçli tasarlanmış görünmelidir.
- Font ve ikon seçimi marka kimliğiyle uyumlu olmalıdır.
- Animasyon veya hareket hissi olmalıdır.
- Ses tepkisi olmalıdır.
- Mobil ekranda okunaklılık kontrol edilmelidir.
- Türkçe ve İngilizce metinler taşma yapmamalıdır.
- Store screenshot olarak bakıldığında "acemi prototip" hissi vermemelidir.

Bir gameplay sahnesi production-ready sayılmadan önce:

- Oynanabilir ve anlaşılır olmalıdır.
- Girdi tepkisi hızlı olmalıdır.
- Hit, fail, win, reward ve unlock anları hissedilir olmalıdır.
- Görsel olarak neyin tehlike, neyin ödül, neyin dekor olduğu hemen okunmalıdır.
- Ses katmanı oynanışla senkron olmalıdır.
- Stage zorluk eğrisi kasıtlı olmalıdır.
- Kayıt sistemiyle ilerleme korunmalıdır.
- En az bir smoke test bu davranışı kapsamalıdır.

## Her Oyun İçin Büyük Hedef

### 1. Meme Dash Arena

Kimlik:

Hızlı, neon, absürt, paylaşılabilir runner. Subway Surfers/Temple Run türünden öğrenir ama kopya değildir. Oyuncu koşar, stage hedeflerini tamamlar, mutatorlarla her bölüm farklı hisseder, skin/emote/trail toplayarak bağlanır.

Hedef içerik:

- 18 dünya x 20 stage = 360 stage.
- 36+ obstacle varyantı.
- 30+ mutator.
- 100+ skin/emote/trail/cosmetic.
- Campaign ana mod.
- Campaign sonrası endless mode.
- Stage mastery görevleri.
- Coin, unlock, koleksiyon ve kozmetik albüm.

Görsel hedef:

- Her dünya farklı skyline, renk paleti, ışık dili ve yol teması taşır.
- Runner artık düz çizim gibi görünmemeli; animasyonlu sprite/atlas hissi olmalı.
- Obstaclelar uzaktan okunabilir, gölgeli, outline'lı ve temaya bağlı olmalı.
- Coin/ödül toplama anları patlamalı, parlak ve tatmin edici olmalı.
- Mutator gelince ekran bunu hissettirmeli: renk shift, kart animasyonu, ses stinger, kısa UI uyarısı.

Ses hedef:

- Koşu loop'u hızla katmanlanır.
- Coin pickup varyantları vardır.
- Jump, slide, land, near miss, fail ve clear farklı hisseder.
- Mutator kartı geldiğinde kısa, özgün, komik ama güvenli stinger çalar.

Öncelikli büyük işler:

- Code-drawn karakter ve obstacle kalıntılarını production sprite/scene sistemine taşımak.
- Parallax background sistemini dünya bazlı genişletmek.
- Stage chunk composer'ı daha zeki yapmak ve imkansız kombinasyonları engellemek.
- 10 stage'i elle polish ederek kalite çıpası oluşturmak.
- Endless mode'u campaign sonrası açılan yan mod yapmak.
- Skin/trail/emote albümünü görsel olarak zenginleştirmek.

### 2. Merge Meme Market

Kimlik:

Absürt objeleri birleştirerek daha tuhaf, komik ve tatmin edici item zincirleri üreten merge puzzle. Düşük eforla ilerleme hissi verir ama item koleksiyonu, siparişler, board skinleri ve mağaza upgrade sistemi oyuncuyu uzun süre bağlar.

Hedef içerik:

- 18 district x 20 görev = 360 görev.
- 180+ özgün item icon.
- Order card sistemi.
- Shop upgrade ağacı.
- Koleksiyon albümü.
- Board skinleri.
- Görev tipleri: hedef ürün, hamle limiti, kilitli slot, hızlı sipariş, frozen slot, sticky slot, conveyor, sürpriz crate, joker, receipt bonus.

Görsel hedef:

- Board düz grid gibi değil, dokunulası bir oyuncak/mağaza vitrini gibi görünmelidir.
- Her district ayrı storefront, poster motifi, raf, kasa, ışık ve renk kimliği taşır.
- Item ikonları silüet olarak ayırt edilir olmalıdır.
- Merge anı pop, glow, sticker peel, receipt stamp gibi efektlerle tatmin edici olmalıdır.
- Order card ve result screen premium mobil puzzle hissi vermelidir.

Ses hedef:

- Merge pop tier'a göre değişir.
- Cash register, paper tick, sticker peel, item unlock ve order complete sesleri varyantlıdır.
- Rush order uyarısı sinir bozucu değil, anlaşılır ve komik olmalıdır.

Öncelikli büyük işler:

- 180 item icon için özgün, telifsiz, manifestli üretim pipeline'ını tamamlamak.
- İlk 10 görevi elle polish ederek merge hissini güçlendirmek.
- Board skin ve district görsellerini runtime'a bağlamak.
- Shop upgrade ağacını UI, save ve reward sistemiyle bağlamak.
- Koleksiyon albümünü iki dilli, görsel ve ödüllü yapmak.

### 3. Parkour Fail Simulator

Kimlik:

Only Up/parkur hissi ama daha kısa, hızlı retry'lı, komik fail odaklı, 2.5D kontrollü mobil parkur. Oyuncu düşer, güler, tekrar dener, medal ve ghost hedefiyle daha iyi koşar.

Hedef içerik:

- 18 zone x 20 stage = 360 stage.
- 70+ obstacle varyantı.
- Ghost replay.
- Fail gallery.
- Bronze/silver/gold medal sistemi.
- 40+ costume.
- Hızlı retry polish.
- Optional objectives: no checkpoint, under time, collect tokens, no fall, trick jump, risky route.

Görsel hedef:

- Parkurlar düz platformlardan oluşmamalıdır.
- Toy-city, rooftop, absürt stüdyo seti, neon sokak ve komedi parkur setleri gibi farklı zone kimlikleri olmalıdır.
- Karakter animasyonları squash/stretch, fail pose ve momentum hissi taşımalıdır.
- Düşüş/fail anı görsel olarak komik ama okunur olmalıdır.
- Medal ekranı ve ghost sistemi oyuncuyu tekrar denemeye çağırmalıdır.

Ses hedef:

- Jump, land, slip, bonk, spring, fan, zipline, medal, fail ve retry sesleri varyantlıdır.
- Fail sesleri gerçek kişi sesi gibi değil, sentetik/oyunlaştırılmış ve store-safe olmalıdır.

Öncelikli büyük işler:

- Obstacle scene ailesini genişletmek.
- Player hareket ve fail animasyonlarını production hissine taşımak.
- Ghost replay kaydı ve gösterimini tamamlamak.
- Fail gallery'yi görsel ve koleksiyon hissiyle bağlamak.
- İlk 10 stage'i yüksek kalite örnek stage olarak elle polish etmek.

### 4. Chaos Street Arena

Kimlik:

Sayko, komik, sandbox brawler. Oyuncu güvenli ve özgün bir şehir/arena ortamında NPC'ler, kırılabilir eşyalar, görevler, bosslar ve freeplay spawn menüsüyle kontrollü kaos üretir. Shitpost enerjisi vardır ama telifli meme/marka/gerçek kişi yoktur.

Hedef içerik:

- 18 map x 20 mission = 360 mission.
- Sandbox freeplay.
- Spawn menu.
- 120+ breakable prop.
- 24 NPC archetype.
- Boss phase sistemi.
- Debris, impact, Foley ve crowd katmanı.
- Görev tipleri: destroy score, escort chaos, escape, boss, survival, prop combo, crowd impress, protect object, moving hazard, arena control.

Görsel hedef:

- Her arena map farklı zemin, duvar, ışık, prop ailesi, crowd layer ve setpiece taşımalıdır.
- Breakable prop'lar intact, cracked, damaged, broken shards, debris fade aşamalarına sahip olmalıdır.
- Hit anları impact ring, debris, shake, flash ve ses senkronu ile güçlü hissettirmelidir.
- NPC'ler silüet ve hareketle ayrışmalıdır.
- Boss phase değişimi hem görsel hem ses hem UI ile okunmalıdır.

Ses hedef:

- En büyük ses bütçesi Chaos'ta olmalıdır.
- Glass, wood, metal, plastic, soft hit, wall hit, prop shatter, NPC reaction, crowd pulse, boss warning, spawn, throw ve combo sesleri gerekir.
- Her temel aksiyonun en az 3 varyant SFX'i olmalıdır, büyük hedef daha fazlasıdır.

Öncelikli büyük işler:

- Breakable prop sistemini materyal bazlı derinleştirmek.
- NPC archetype davranışlarını görsel/ses kimliğiyle ayırmak.
- Spawn menu ve sandbox freeplay'i market kalitesinde UI ile güçlendirmek.
- Boss phase ve arena setpiece sistemini tamamlamak.
- İlk 10 mission'ı chaos hissini gösteren kalite çıpası olarak elle polish etmek.

## Gelecekte Eklenecek Her Oyun İçin Kural

Umuty markası yalnız bugünkü on bir oyundan ibaret değildir. Yeni oyun eklenirse aşağıdaki kural seti aynen geçerlidir:

- Store-safe özgün isim.
- İki dil: Türkçe ve İngilizce.
- Ayrı oyun kimliği, ayrı logo, ayrı asset/audio kökü.
- Ortak core kullanımı.
- En baştan legal/provenance manifest.
- En baştan QA/validator entegrasyonu.
- En baştan mobil ekran ve performans düşüncesi.
- En baştan görsel kalite çıpası.
- Placeholder final kabul edilmez.
- Yeterli uzunlukta campaign/progression hedefi.
- Kullanıcıyı bağlayacak koleksiyon, ödül, mastery veya replay sistemi.

## İçerik Dolu Oyun Tasarım İlkeleri

Oyunlar uzun görünmek için sadece stage sayısı şişirmemelidir. Uzunluk kaliteyle desteklenmelidir.

Her oyun için doluluk katmanları:

- Ana campaign.
- Stage mastery.
- Koleksiyon albümü.
- Kozmetik unlock.
- Günlük olmayan, offline-friendly tekrar hedefleri.
- Alternatif mod veya freeplay.
- Difficulty curve.
- Reward pacing.
- Görsel tema çeşitliliği.
- Ses çeşitliliği.
- Yeni mekanik tanıtımları.
- Oyuncunun "bir bölüm daha" demesini sağlayan kısa vadeli hedef.
- Oyuncunun "bunu açacağım" demesini sağlayan orta vadeli hedef.
- Oyuncunun "bu oyunu bitirmedim" demesini sağlayan uzun vadeli hedef.

Stage üretiminde şu ayrım yapılmalıdır:

- Generated data: iskelet ve hacim sağlar.
- Authored polish: market kalitesini sağlar.
- Playtest: gerçek oynanabilirliği sağlar.

Sadece generated stage sayısı başarı değildir.

## Görsel Kaliteyi Büyütme Fikirleri

Tüm oyunlara uygulanabilecek görsel büyütme fikirleri:

- Ana karakterler için sprite sheet, idle/run/hit/win/fail animasyonları.
- Her oyuna özel renk paleti ve ışık dili.
- Parallax background.
- Ön plan dekorları.
- UI için özgün panel sistemi.
- Büyük result screen animasyonları.
- Unlock kartları.
- Koleksiyon albümü görselleri.
- Store screenshot sahneleri.
- UI icon set.
- Mikro efektler: glow, pulse, flash, shake, pop, ribbon, stamp, confetti.
- Motion trails.
- Hit rings.
- Debris.
- Soft shadow.
- Gradient overlay.
- Texture noise.
- Halftone veya sticker pattern.
- Map/district/world kimlik rozetleri.
- Stage preview kartları.
- Loading/tip ekranları.
- Safe-area uyumlu mobil HUD.
- Responsive portrait/landscape düzenleri.

Ancak bunlar rastgele eklenmemelidir. Her oyunun kendi kimliğine göre uygulanmalıdır.

## Ses Kalitesini Büyütme Fikirleri

Her oyun için ses bir sonradan eklenen detay değil, oyun hissinin yarısıdır.

Genel ses katmanları:

- UI click varyantları.
- Stage start.
- Stage clear.
- Fail.
- Reward.
- Unlock.
- Currency pickup.
- Ambient loop.
- Music loop.
- Action SFX.
- Rare event stinger.
- Warning stinger.
- Combo veya mastery stinger.

Sesler:

- Repo içinde üretilmeli veya güvenli lisansla kayıt altına alınmalıdır.
- Çok kısa, loop-friendly ve mobilde rahatsız etmeyecek şekilde mixlenmelidir.
- Aynı aksiyon için varyantlı olmalıdır.
- Kullanıcı ayarlarında mute/music/sfx kontrolleri olmalıdır.

## Store Ready Olmadan Önce Bitmesi Gerekenler

Store-ready hedefi aşağıdaki alanların tümünü kapsar:

- On bir oyunun her biri Godot içinde temiz açılır.
- On bir oyunun her biri Android ve iOS export zincirinde çalışır.
- On bir oyunun her biri en az 5 dakika oynanabilir smoke testten geçer.
- Ana menü, stage select, gameplay, result screen, settings ve language toggle tamamdır.
- Save/load kapanıp açılınca bozulmaz.
- Her oyunda 360 stage/görev veri olarak geçerlidir.
- En az ilk geniş stage paketi görsel/ses olarak elle polish edilmiştir.
- Placeholder final görseller kalmamıştır.
- Her oyun kendi logo, app icon, store icon ve screenshot sahnelerine sahiptir.
- Store metadata Türkçe/İngilizce hazırdır.
- Privacy policy metni hazırdır.
- Age rating kontrolü yapılır.
- Legal/provenance pass temizdir.
- Asset manifest dışı runtime asset yoktur.
- Performans mobilde kabul edilebilir düzeydedir.
- Crash, input gecikmesi, UI taşması ve localization eksikleri giderilir.

## Yeni Ajan İçin Çalışma Protokolü

Yeni sohbette projeye devam edecek ajan şu sırayla ilerlemelidir:

1. `/Volumes/ZA/Umuty` konumunda olduğunu doğrula.
2. Bu dosyayı oku.
3. `README.md`, `CODEX_MASTER_PLAN.md`, `docs/MEGA_PRODUCTION_ROADMAP.md`, `docs/QA_TESTING.md` dosyalarını oku.
4. `git status --short` ile kirli çalışma alanını gör, kullanıcı değişikliklerini geri alma.
5. Kapıları çalıştır: `tools/qa/release_gate.py` ve `tools/qa/batarya.py` (`scripts/validate_repo.py` ölü hattır, kullanma).
6. `docs/KALAN_ISLER.md`'nin SON bölümünü oku.
7. Yapılacak işi seçerken kalite çıtasını düşürme.
8. Bir oyuna dokunuyorsan `docs/KALAN_ISLER.md`'ye iş kaydı gir.
9. Ortak/core veya birden çok oyunu etkileyen değişiklikte etkilenen tüm oyunları aynı KALAN_ISLER girdisinde an.
10. Dosya oluşturma/düzenleme sonrası validator ve uygun QA scriptlerini çalıştır.
11. Kullanıcıya kısa ama net ne yaptığını anlat.

Yeni ajan "hepsini bitirdim" dememelidir; gerçekten store-ready kriterleri geçmedikçe bitmiş sayılmaz.

## Öncelikli Sıradaki İşler

Genel sıradaki büyük işler:

- Oyunların mevcut görsel seviyesini prototype çizimden production sprite/scene seviyesine taşımak.
- Her oyun için ilk 10 stage/görevi elle polish edilmiş kalite çıpası yapmak.
- Her oyun için ana karakter/prop/item/obstacle sprite atlaslarını üretmek.
- Audio variant paketlerini büyütmek.
- Android/iOS export ve Appium smoke testlerini gerçek cihaz/simülatör durumuna göre çalıştırmak.
- Store screenshot sahnelerini runtime assetlerle üretmek.
- Asset provenance ve legal check'i daha katı hale getirmek.
- Save migration testlerini eklemek.
- Difficulty curve ölçümü ve stage playtest notlarını başlatmak.
- UI ekranlarını daha profesyonel layout, motion ve feedback ile yeniden ele almak.

Oyun bazlı sıradaki işler:

- Meme: runner player scene, obstacle scene, parallax world backgrounds, mutator UI, first 10 polished stages.
- Merge: 180 item icon pipeline, tactile board VFX, district storefronts, order cards, shop upgrades, first 10 polished missions.
- Parkour: player motion/fail animation, obstacle scene family, ghost replay, fail gallery, first 10 polished stages.
- Chaos: breakable prop material system, NPC archetypes, spawn menu polish, boss phases, first 10 polished missions.

## Kullanıcıyla İletişim Tarzı

Kullanıcıya teknik karmaşa yığılmamalıdır. Ama kullanıcı detay istemiştir, bu yüzden önemli kararlar ve yapılan işler saklanmamalıdır.

İletişim kuralı:

- Kısa ara güncellemeler ver.
- Ne yaptığını sade anlat.
- Risk varsa açıkça söyle.
- Kullanıcıyı suçlama veya işi ona yıkma.
- Kod bilmediğini varsay, ama fikrini ve kalite beklentisini ciddiye al.
- "Bu olmaz" demeden önce güvenli alternatif üret.
- Telif, disk, silme, store, export gibi riskli konularda özellikle net ol.

## Kapanış Notu

Bu proje "küçük oyunlar yapalım" projesi olmaktan çıkmıştır. Umuty artık on bir ayrı mobil oyunu ve gelecekteki oyunları kapsayan uzun vadeli, disiplinli, telif güvenli, görsel olarak zengin ve içerik olarak dolu bir oyun üretim hattıdır.

Yeni ajan veya geliştirici bu dosyayı okuduğunda şunu anlamalıdır:

- Kullanıcı azla yetinmek istemiyor.
- Kullanıcı hızlı kapanış değil, güçlü sonuç istiyor.
- Kullanıcı görsel kaliteyi merkeze koyuyor.
- Kullanıcı sesin de görsel kadar önemli olduğunu söyledi.
- Kullanıcı oyunların hepsinin piyasadaki emsallerinden daha iyi görünmesini istiyor.
- Kullanıcı telif belası istemiyor.
- Kullanıcı her şeyin repo içinde, düzenli, loglu ve devam edilebilir olmasını istiyor.

Bu yüzden her adımda soru şudur:

```text
Bu yaptığımız parça gerçekten Umuty markasına yakışan, markete konabilecek, eğlenceli, dolu, profesyonel ve güvenli bir üretim mi?
```

Cevap hayırsa iş bitmemiştir.

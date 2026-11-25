# Umuty QA Altyapısı

Sıfır üçüncü-parti bağımlılık, tamamen yerel. On bir Godot projesini de kapsar
(2026-11-20'de `tools/qa/kapsam.py` ile doğrulandı: her kapsam listesi on bir
oyunu görüyor ya da eksiğin sebebi yazılı).

## Neden kendi aracımız

Araştırıldı (2026-07): mevcut üçüncü-parti seçeneklerin **hiçbiri** uymuyor —
GUT/gdUnit4 yalnız GDScript birim testi (zaten kapalı katman); Applitools/Percy/Chromatic
tarayıcı odaklı ve native uygulamayı test edemiyor, üstelik ücretli/bulut; Regression
**yalnızca Unity**; Razer QA Companion-AI bulut tabanlı önizleme, motor desteği belirsiz.
Projenin sıfır-bütçe ve yerel-çalışma kuralı bunların hepsini eliyor.

## TEK KOMUT — kapı bataryası (2026-10-31)

    python3 tools/qa/batarya.py           # 12 statik kapı, ~45 sn
    python3 tools/qa/batarya.py --liste   # ne koşacağını yaz, koşma
    python3 tools/qa/batarya.py --motor   # + motor araçları, SIRAYLA (yavaş)

**Neden yazıldı:** `tools/qa/` altında **59 python aracı** var; bu README
**16'sını** anıyor, `release_gate.py` **25'ini** çağırıyor ve **24'ü
hiçbirinde yok** — yazıldılar ve bir daha koşmadılar. Depoda **CI yok,
Makefile yok**. Ölçülen bedeli: `olu_varlik.py` bibo-dash'te 599 ölü dosya /
73 MB raporluyor ve `docs/BUTUNLUK_OLCUMU.md` aynı anda "0 ölü varlık"
diyordu — araç hiçbir koşucuya bağlı olmadığı için 22 Ekim'den beri hiç
koşmamıştı.

**ÇIRÇIR ≠ HEDEF — bataryanın asıl fikri bu.** Hafızadaki kural *"kırmızı bir
kapı, kapı değildir"*. Bazı kapılar bugün kırmızı ve yakında yeşil olmayacak
(`tema.py` 763 override, hedef ~0). Hepsini "FAIL" göstermek bataryayı iki
haftada okunmaz yapar. Bu yüzden:

| sınıf | anlamı | kırmızıysa |
|---|---|---|
| **ÇIRÇIR** | en iyi ölçümü saklar, yalnız gerilemede yanar | **bir şey BOZULDU** — önce bunu onar |
| **HEDEF** | mutlak hedefe bakar, bugün uzak olabilir | **açık iş** — bozulma değil |

Batarya yalnız ÇIRÇIR kırmızısında `1` döndürür.

⚠ **`python3 -I` dört aracı kırıyor.** Yalıtılmış kip kullanıcı
`site-packages`'ını görmez ve numpy orada: `audio.py` · `ses_olcum.py` ·
`standards.py` · `visual.py` (+ onları içe aktaran `muzik_dongusu.py`)
`ModuleNotFoundError` verir. Araçta kusur yok, koşturma kipinde var.
`tools/qa/` deponun kendi kodu — burada düz `python3` kullanılır.

Bugünkü batarya çıktısı (2026-10-31 sonu): **çırçırlı 6 kapının 6'sı yeşil**,
açık iş **2** (tema override · türkçe metin). Ölü kayıt anahtarı **14 → 0**.

Bu turda bataryanın yakaladıkları — hepsi gerçek, hiçbiri kendiliğinden
görünmedi:

| kapı | yakaladığı |
|---|---|
| `palet.py --kapi` | night-hunt'ın yeni donatım ekranı kabuk renk kümesini 62 → 64 çıkardı; ikisinden biri gerçekten yeni bir hex'ti ve kaldırıldı |
| `kaynak_baglilik.py` | night-hunt'ta üç karar noktasında gerileme — ve kovaladıkça kapının KENDİ ölçütünün dört yerde yanlış olduğu çıktı |
| `tests/menu_tasma.gd` | okey menüsü 728 > 720 px, üç dilde |
| `tests/simge_cizilebilir.gd` | dört oyun birden düştü: bir açıklama YORUMUNA yazdığım `◄` karakteri "ekran metni" sayıldı |
| `olu_varlik.py` | bibo-dash'te 599 ölü dosya, "0 ölü varlık" diyen belgeye karşı |

### Hâlâ hiçbir koşucuda olmayan araçlar (24)

Batarya 12'sini topladı. Kalanlar sınıflarıyla:

| araç | tip | neden henüz bağlanmadı |
|---|---|---|
| `denge.py` · `denge_bb.py` · `denge_nh.py` · `denge_tb.py` | **eğlence kapısı** | dördü de 8 oyunun 4'ünü kapsıyor (aurora · bibo-dash · card-royale · okey YOK); üçü Godot başlatıyor |
| `denge_bp.py` · `denge_kule.py` | **özgünlük kapısı** (yeni tür) | henüz oyunu olmayan iki tür için; saf Python, Godot istemez. Kapı ürün değil ADAY MEKANİK ölçer: aday ancak politika yayılımını tabandan ≥8 puan yukarı taşır VE en iyi politikayı değiştirirse geçer. `denge_bp.py` ayrıca yargı vermeden önce KENDİ tabanının dejenere olmadığını denetler (`_dejenere_mi`) — bu denetim yokken araç bir kez kendinden emin bir YANLIŞ yargı üretti |
| `his.py` | his ölçeri | olay başına geri bildirim kanalı ≥3; bağlanabilir |
| `look.py` · `polish.py` · `lookdev.py` · `silhouette.py` | görüntü çözümleyici | girdi kare havuzu `docs/qa/looks/` **1 Ağustos'tan beri yazılmamış — 3 ay bayat**; önce havuz tazelenmeli |
| `aspect.py` · `donma.py` · `gorunurluk.py` · `ortusme.py` · `tasma.py` · `solvable.py` · `perf.py` | motor | `--motor` listesine eklenebilir, sırayla |
| `oynanis.py` · `oynatma_kaydi.py` | cihaz | emülatör/telefon ister |
| `pitchdir.py` · `ses_olcum.py` | ses | ölçüm aracı, kapı değil |

## Kapsam ölçeri — `tools/qa/kapsam.py` (2026-11-20)

⚠ **Bu araç kusur aramaz; KAPININ KENDİSİNİ ölçer.**

Deponun ölçüm araçlarının çoğu hangi oyunu ölçeceğini elle tutulan bir
Python listesinden okuyor (`OYUNLAR`, `TARGETS`, `GAMES`, `PAKET`).
Listeye eklenmeyen oyun hakkında araç hiçbir şey söylemiyor ve çıktıda
bunu belirten bir satır da yok:

> **"ölçülmedi" ile "temiz" AYNI SESSİZLİĞİ üretiyor.**

2026-11-20'de tek oturumda beş araçta birden bulundu — `i18n.py` oyunu
hiç AÇMADAN "PASS" basıyordu, `magaza.py` yayına hazır sayılan bir oyunu
hiç denetlememişti. `kapsam.py` o turu tekrarlanabilir kılıyor.

```bash
python3 tools/qa/kapsam.py              # fark raporu
python3 tools/qa/kapsam.py --kendini-sina
```

İki sözlük türü ayrılıyor ve bu ayrım kapının işe yaramasının koşulu:

| tür | örnek | beklenti |
|---|---|---|
| **KAPSAM** listesi | `OYUNLAR` · `TARGETS` · `GAMES` · `PAKET` | TAM olmalı |
| **AYAR** tablosu | `SETTLE` · `EKRAN` · `KAYIT` · `KIMLIKLER` | tanımı gereği KISMİ, raporlanmaz |

İlk sürüm ikisini birden tarıyordu ve **129 bulgu** verdi; neredeyse hepsi
yanlış alarmdı. Bir denetim aracının kendi körlüğünü kusur diye
raporlaması gerçek kusurları gürültüye gömer.

⚠ **Araç DÜZELTMEZ.** Kapsam bir karardır: `sudoku-mozaik` figür-zemin
kapısından kasıtla muaf, `perf.py` yalnız 3B oyunları ölçüyor. Gerekçesi
olan eksik `GEREKCELI` tablosuna SEBEBİYLE yazılır ve bir daha uyarmaz;
sebep yazılamıyorsa eksik gerçektir.

## Tanımsız tipografi rolü — `tools/qa/rol.py` (2026-11-21)

⚠ **Rol adı merdivende yoksa çağrı ÇALIŞIR ve hiçbir şey yapmaz.**

`UiKit.punto("heading")` — `heading` diye bir rol yok. `Tipografi.al()`
tanımsız rolde `push_warning` basıp **gövdeye düşüyor**; `push_warning`
yalnız düzenleyici günlüğüne yazar, başsız QA koşusunda kimse görmez ve
hiçbir kapı DÜŞMEZ. `payanda`da iki yerde bulundu:

| yer | olması gereken | olan |
|---|---|---|
| perde başlığı (ayarlar · künye · duraklat · bitiş) | `panel_title` 46 | **30** |
| "YENİ REKOR" satırı (bitiş) | `value` 42 | **30** |

İkisi de gövde metniyle AYNI puntoya düşmüştü: `payanda__main__bitis.png`
referansına bakınca "DEVRİLDİ" başlığı altındaki cümlelerden ayırt
edilemiyor — ve bu hâl bir görsel referansa KAYDEDİLMİŞTİ.

```bash
python3 tools/qa/rol.py                 # on bir oyun
python3 tools/qa/rol.py payanda         # tek oyun
python3 tools/qa/rol.py --kendini-sina  # dört denetim, iki yönlü
```

Rol kümesi **elle tutulmuyor**: her oyunun kendi
`addons/umuty_engine/scripts/tipografi.gd` dosyasındaki `ROLLER` dizisinden
okunuyor (yedek: `UiKit.PUNTO`). Kaynağı bulunamayan oyun "temiz" değil
**ÖLÇÜLEMEDİ** der — `umuty-kapsam-sozlugu` tuzağına kapanmasın diye.

İki bilinçli sınır, raporda GÖRÜNÜR:

* `al("zemin")` gibi **niteliksiz** çağrılar sayılmaz — `al()` adı palette de
  yaşıyor ve niteliksiz desen 11 sahte bulgu üretiyordu.
* Rol bir **değişkenle** geçiyorsa (`apply_label(l, rol, …)`) statik
  denetlenemez; atlanır ve kaç tane atlandığı satırın sonunda yazar.

## Ekran metni tabanı — `tools/qa/metin.py` (2026-11-21)

⚠ **Piksel kapısının GÖREMEDİĞİ yazı değişimi.**

payanda HUD'unda "DENGE 74%" → "DENGE —" düzeltmesi yapıldı (KAT 0'da, yani
hiç kat yokken gösterge %74 denge bildiriyordu). Görsel kapının ölçtüğü fark
**RMSE 0,0075**; sahne eşiği 0,0100. Kapı değişikliği **gürültü saydı**.

Eşiği düşürmek yanlış çözüm: 73 taban oynak hâle gelir. Yazı pikselden ayrı
ölçülünce gürültü sorunu yok olur.

```bash
python3 tools/qa/metin.py                 # karşılaştır
python3 tools/qa/metin.py payanda         # tek oyun
python3 tools/qa/metin.py --record        # taban yaz (SONRA BAK)
python3 tools/qa/metin.py --kendini-sina  # 5 denetim, iki yönlü
```

İki denetim:

| ne | kapsam | neden |
|---|---|---|
| **metin listesi** | Türkçe | etiket kayboldu/değişti mi — yapısal |
| **ham biçim belirteci** | beş dil | ekranda `%d`/`%s` görünüyorsa biçimlendirme ÇÖKMÜŞ |

İkinci denetim `bicim.py`den farklı: o DİZELERİ, bu SONUCU ölçer. Depo o
kusuru bir kez görsel referansa kaydetti (`umuty-ceviri-belirteci`) ve dize
kapısı o sırada yeşildi.

İki tasarım kararı, ikisi de öz sınavla korunuyor:

* **Düğüm adı tabana yazılmaz.** Godot otomatik adları (`@Label@17`) koşular
  arasında değişiyor — `tasma.py` karşıt sınavında aynı düğüm bir koşuda
  `@PanelContainer@19`, başkasında `@22` göründü.
* **Rakam DİZİLERİ `#`e indirgenir.** İlk sürüm tek rakam indirgiyordu ve
  "KAT 5" → `KAT #` olurken "KAT 41" → `KAT ##` oluyordu: basamak sayısı
  değişince sahte kırmızı. Öz sınavın 2. denetimi yakaladı.

Ekran listesi `ekranlar.py`den gelir (oyunun kendi `qa_ekran()` kancası);
tabanı olmayan ekran "temiz" değil **TABAN YOK** der.

---

## Komutlar

```bash
python3 tools/qa/visual.py --record        # görsel referansları (yeniden) yaz
python3 tools/qa/visual.py                 # görsel regresyon (CI kipi)
python3 tools/qa/audio.py                  # ses doğrulama
python3 tools/qa/standards.py              # ölçülebilir standartlar (perf/dokunma/kontrast)
python3 tools/qa/standards.py --repeat 5   # perf gürültüsüne karşı daha çok koşu
python3 tools/qa/standards.py --skip-probe # yalnız ses + varlık tazeliği (hızlı)
python3 tools/qa/ab.py --project ... --file ... --configs '{...}'   # A/B perf karşılaştırması
python3 tools/qa/run_tests.py --repeat 3   # altı projenin test paketi, izole + tekrarlı
python3 tools/qa/i18n.py                   # her dilde çeviri kapsamı
python3 tools/qa/bus.py <oyun> --yaz       # ses bus düzenini LUFS'tan üret
python3 tools/qa/bus.py --kapi             # her kategori hedef yüksekliğinde mi
python3 tools/qa/bus_trafik.py             # oynatıcılar DOĞRU bus'a mı gidiyor (gerçek oturum)
python3 tools/qa/muzik_dongusu.py          # döngü sıklığı (müzik) + dikiş tıkı (ambiyans)
python3 tools/qa/kaynak_baglilik.py        # karar dosyaları OKUNUYOR mu (circir)
python3 tools/qa/isik_sozlesmesi.py        # dört 3B oyun aynı aydınlatmada mı (çalışma anı)
python3 tools/qa/hareket_egrisi.py         # ekranda ne kadar hareket DOĞRUSAL kalıyor (circir)
python3 tools/qa/palet.py --kapi           # KABUK renk kümesi (circir) · içerik ayrı sütun
python3 tools/qa/rol.py                    # tanımsız tipografi rolü (sessizce gövdeye düşen çağrı)
python3 tools/qa/metin.py                  # ekran metni tabanı + ham biçim belirteci (beş dil)
```

> `kaynak_baglilik.py` **yönlü** bir kapıdır: ölçülen en iyi bağlılığı
> `docs/qa/baselines/_kaynak_baglilik.json` içinde tutar ve yalnız
> GERİLEMEDE kırmızı yanar. Kurulduğunda 39 karar noktasının 39'u %0'dı —
> sabit eşikli olsa ilk günden kırmızı kalır ve okunmaz hâle gelirdi.
> (2026-10-30 sonu: hareket %66,7–76,9 · ışık %11–58 · punto %6–12,5 ·
> renk hâlâ ~%0; ölü karar kaynağı 39 → 15.)

> `palet.py --kapi` 2026-10-30'da **katmanlı ve yönlü** yapıldı. Eskiden tek
> sayı veriyor ve sekiz oyunu da kırmızı gösteriyordu (70–186 küme, hedef 12).
> Sayı doğruydu, soru yanlıştı: 12 bir KABUK bütçesidir, sayılan ise kabuk +
> İÇERİKTİ. card-royale'in 554 içerik rengi `theme_store.gd` içinde üreteçle
> yazılmış, kontrastı ölçülmüş 48 temalık bir katalog — onları 12'ye indirmek
> oyunu yoksullaştırırdı. İçerik artık ayrı sütunda BİLGİ olarak durur.
>
> Kabuk kümesi bugün 24–76, hedef 12. Oraya inmek aşamalı olduğu için kapı
> circirlidir: `docs/qa/baselines/_palet_kabuk.json` en iyi değeri tutar,
> kapı yalnız ARTIŞTA kırmızı yanar.

> `hareket_egrisi.py` **eğri** sayar, süre değil. `kaynak_baglilik.py`
> "kaynak çağrılıyor mu" diye sorar; hareket için asıl kusur sürenin elle
> yazılması değil, `set_trans` HİÇ ÇAĞRILMAMASIDIR — Godot bunu sessizce
> TRANS_LINEAR yapar. Yalnız uzayda yer değiştiren özellikler sayılır
> (`scale · position · rotation · offset · …`); `modulate` ayrı sütunda
> bilgi olarak durur, çünkü saydamlıkta doğrusal geçiş savunulabilir.
>
> ⚠ İki ölçüm tuzağı araca karşı sınama olarak gömüldü: (1) `\` ile alt
> satıra taşan `.set_trans` zincirleri BİRLEŞTİRİLMEZSE kapı kendi
> düzelttiği 32 çağrıyı kusur sayar; (2) yorumdaki örnek çağrı sayılırsa
> kapı kendi belgesinden kusur üretir.

> `isik_sozlesmesi.py` oyunu GERÇEKTEN açar. Statik tarama bu soruyu
> cevaplayamaz: `ArtDirector.grade()` kurulumdan sonra yazdığı için
> kaynaktaki sayılar ekrandakiyle tutmuyor (bibo-market kaynakta oran
> 1,18, çalışanda 3,75).

> `bus.py --kapi` ile `bus_trafik.py` **farklı soruları** sorar ve biri
> ötekinin yerine geçmez. İlki dosyaların yüksekliğini ölçer; ikincisi
> oynatıcıların nereye gittiğini. 2026-10-23'e kadar birincisi yeşildi ve
> dört bus (Ambiyans · Jingle · UI · Vox) **hiç ses taşımıyordu**. Ayrıca
> `release_gate.denetim_ses_bus_yonlendirme` statik olarak her `.bus = "X"`
> atamasının o oyunun düzeninde var olduğunu denetler — olmayan bir bus'a
> yazmak Godot'ta sesi sessizce Master'a düşürür.

---

## Kodla kurulan ekranları yakalama — `QA_EKRAN` (2026-10-31)

Görsel regresyonun kapsamı uzun süre **ana ekranla sınırlıydı**: 64 referansın
57'si card-royale masaları, 7'si yedi oyunun tek `__main.png` karesiydi.
Ayarlar · duraklat · künye ekranlarının tabanı **8/8 oyunda yoktu**.

Bu ekranlar `.tscn` değil — kodla kuruluyorlar, yani `QA_SCENE` ile
yüklenemezler. Çözüm deponun yerleşik desenini izliyor (`qa_play()` /
`qa_dismiss()` gibi **yöntem varlığına göre** arama):

| katman | ne yapar |
|---|---|
| `tools/qa/shoot.gd` | `QA_EKRAN` okur, `_f == 10`'da `_ekran_ac(root, ad)` ile ağaçta `qa_ekran` yöntemi olan düğümü arar |
| `tools/qa/figureground.py` | **2026-11-19'da eklendi.** `EKRAN` sözlüğünden `QA_EKRAN` geçirir. Önce yalnız `QA_SCENE` (bir `.tscn`) biliyordu; ilmek'in bütün ekranları tek `Main.tscn` içinde koddan doğduğu için araç ana sahneyi açıp SALONA düşüyor, orada ölçülecek figür bulamıyor ve "ÖLÇÜLEMEDİ" diyordu. Kanca yanlış değildi, AÇILAN EKRAN yanlıştı. |
| `tools/qa/capture.py` | `shoot(..., ekran="")` parametresini `QA_EKRAN` olarak geçirir |
| `tools/qa/visual.py` | hedef biçimi `"sahne#ekran"`; `_ayir()` ayrıştırır |
| oyun | `func qa_ekran(ad: String) -> bool` uygular |

**Sıra kritik:** `_f == 10`, yani menü geçildikten (`_f == 1`) ve modallar
kapandıktan (`_f == 8`) SONRA. Daha erken çağırmak panelin üstüne menüyü açık
bırakır.

**Kanca bulunamazsa yakalama ÇIKIŞ KODU 3 ile DÜŞER.** Sessizce ana kareyi
kaydedip "✓" demek bu deponun en pahalı tuzağıdır (boş kare tuzağı).
Bu yüzden `TARGETS` listesine **yalnız kancası yazılmış oyun** eklenir —
umut yazmak kapıyı kırmızıya boyar, bilgi vermez.

Yeni bir ekran eklerken:

    python3 tools/qa/visual.py --record --only <ekran-adı>

sonra **kareye GÖZLE bak.** Kapı "bu kare öncekiyle aynı mı" diye sorar,
"bu kare doğru mu" diye değil — ilk taban yanlışsa kapı yanlışı korur.
Bu kapsam açıldığı gün bulduğu ilk kusur, bibo-bash ve bibo-tumble'ın
ayarlar panelinde "◄ GERİ" düğmesinin "ENGLISH" düğmesinin üstüne binmesiydi
(yatay oyunlarda içerik 582 px, panel 489 px) — ve onu kapı değil **göz**
buldu.

Bugünkü kapsam: **69 taban** · ayarlar ekranı **5/8 oyunda**
(bibo-bash · bibo-dash · bibo-market · bibo-tumble · card-royale).

## Katman 1 — Görsel regresyon (`tools/qa/visual.py`)

54 sahnenin referans karesi `docs/qa/baselines/` altında; her koşuda yeniden yakalanıp
ImageMagick RMSE ile karşılaştırılır. Fark dosyaları `docs/qa/diffs/`.

**Ölçülmüş hassasiyet (720×1280):** aynı görüntü `0.000` · silinmiş bir kart köşe indeksi
`0.013` · farklı ekran `0.334`. Eşik **0.010**.

### Determinizm — bu katmanın ÖN ŞARTI
İlk deneme movie-maker kareleriyle yapıldı ve **işe yaramadı**: koşular arası gürültü
≈ `0.039`, gerçek regresyon sinyali ≈ `0.045` → sinyal/gürültü **1.2**. Küçültme kurtarmadı.

`tools/qa/shoot.gd` gürültüyü **0.0000**'a indirdi. Gereken **beş** ayak (biri eksik olunca
determinizm bozuluyor — hepsi ölçümle bulundu):

| # | Ayak | Neden gerekli (ölçülen belirti) |
|---|---|---|
| 1 | Determinizasyonu `_ready()` SONRASI yap | `_initialize`'da yapılırsa `_ready` RNG'yi eziyor |
| 2 | `_rng`'yi **iç nesnelerde de** tohumla | Aurora'nın `_board`'unun kendi RNG'si var → fark `0.1444` |
| 3 | Sıfırlama metodunu **sabit tohumla** çağır | SolitaireView'ün `_rng`'si yok, tohum Save'den (varsayılan 0 = **rastgele**) |
| 4 | `_shoe`/`_draw`/`_stock` dizilerini boşalt | VideoPoker zaten karışmış shoe'dan çekiyordu |
| 5 | Geçici `HOME` ile kayıt izolasyonu | Kalıcı değer ekrana sızıyor (`vpoker_bank` → sahte fark `0.066`) |

> **KRİTİK TUZAK:** `Deck.make_rng(0)` aslında `rng.randomize()` çağırır — "tohum 0"
> **rastgele** demektir.

---

## Katman 2 — Ses doğrulama (`tools/qa/audio.py`)

Godot Movie Maker video **ve PCM sesi** tek AVI'ye yazar; ses çıkarılıp ölçülür.
Kontroller: ses var mı · sessizlik oranı (< %60) · kırpılma (tepe < -1 dBFS) ·
seviye aralığı (-45 .. -8 dBFS).

> **KRİTİK TUZAK:** `--headless` ses sürücüsünü Dummy yapar → **her zaman sessiz kayıt**.

### Çözülen bulgu: miks tutarsızlığı
Kaynak ölçümü 22 müzik parçasında **14 LU** yayılım gösterdi (`bash_boss` -8.3,
`cr_solitaire` -13.5, `bash_menu` -21.5 LUFS). Hepsi `loudnorm=I=-16:TP=-1.5:LRA=11` ile
normalize edildi → **-16.7 .. -15.3 LUFS (1.4 LU)**. Oyun içi ölçümde Meteorfall
-44.5 → **-37.3 dBFS**, sessizlik %19 → %6.

> **KRİTİK TUZAK — VARLIK TAZELİĞİ:** Godot çalışma anında `.godot/imported/` okur.
> Normalize edilen müzikler **oyuna hiç ulaşmadı**; ölçüm normalizasyondan önceki değerlerin
> aynısını verdi. `godot --headless --path <proje> --import` şart. `standards.py` bunu
> artık otomatik denetler (`assets` başlığı).

---

## Katman 3 — Oynanış (mevcut test paketi)

`games/card-royale/tests/` altında 54 çalışan betik; `buttons_wired.gd` her sahnenin her
düğmesinin bağlı olduğunu, `playtest_all.gd` 48 oyunun canlılığını doğrular.

> Bu paket, `CardGameBase.button()`'ın geri-aramayı **hiç bağlamadığı** (27 oyunun tüm
> düğmeleri ölü) hatasından sonra eklendi. O hata görsel testlerden ve mantık testlerinden
> geçmişti; yalnız GERÇEK TIKLAMA yakaladı.

---

## Katman 4 — Ölçülebilir emsal vekilleri (`tools/qa/standards.py`)

"Emsal oyunlar kadar iyi mi?" otomatik ölçülemez — bu bir yargıdır ve kıyas materyali yok.
Ölçülebilen, emsalin sağladığı **yayımlanmış standartlardır**:

| Denetim | Eşik | Kaynak |
|---|---|---|
| Kare bütçesi | 16.7 ms; telefon payı için ≥ 6× | 60 fps |
| Dokunma hedefi | ≥ 44 dp (Material 48) | iOS HIG / Material |
| Metin kontrastı | 4.5:1 normal, 3:1 büyük (≥24 dp) | WCAG 2.1 AA |
| **Oyun alanı kontrastı** | **3:1** (`figureground.py`) | **WCAG 2.1 §1.4.11** |
| Ses yüksekliği | -16 LUFS ± 2 LU | mobil oyun pratiği |
| Varlık tazeliği | kaynak ≤ içe aktarım | Godot import önbelleği |

720 px taban genişlik ≈ 393 dp cihaz genişliğine eşlenir → **1 dp ≈ 1.832 px**, 48 dp ≈ 88 px.

### Katman 4b — Figür–zemin (`tools/qa/figureground.py`)

**Kapının kör noktasıydı.** Yukarıdaki kontrast denetimi yalnız METİN taşıyan
`Control` düğümlerinde ölçüyor: HUD yazısı okunuyor mu. OYUNUN KENDİSİ —
tahtadaki eşya, pistteki kahraman, zemindeki toplanabilir — hiç ölçülmüyordu.
"Piyasadaki oyunlar gibi görünmüyor" eleştirisini görecek tek bir sayı yoktu.

Sahneyi İKİ KEZ işler (figürler görünür / gizli), farkın belirgin olduğu
pikselleri gerçek figür maskesi alır, her figürü TAM OLARAK ÖRTTÜĞÜ zeminle
kıyaslar. Sabit bir daire örneklemek yanlış olurdu: eşyaların hücre doluluğu
%40 ile %100 arasında değişiyor.

```bash
python3 tools/qa/figureground.py bibo-market
```

Oyun bağlanması için kök düğüme `qa_figure_nodes() -> Array` eklenir; zemine
ait süslemeler (temas gölgesi gibi) `qa_zemin` grubuna girer.

**Bu aracın kendi iki ölçüm hatası — ikisi de ölçülerek yakalandı:**
1. *Temas gölgesi maskeye giriyordu.* Gölge figürün çocuğu olduğu için figür
   gizlenince o da gizleniyor; o piksellerde TAHTA TAHTAYLA kıyaslanıyor ve
   sonuç 1:1'e sulanıyordu. Çözüm: `qa_zemin` grubu ikinci geçişte görünür kalır.
2. *Eşik, okunmayan pikselleri eliyordu.* Maske eşiği yüksek olunca figürün
   zemine yakın değerdeki pikselleri sayılmıyor — yani ölçüm tam da sorunlu
   pikselleri dışarıda bırakıp kontrastı OLDUĞUNDAN İYİ raporluyordu (doluluk
   %58'den %18'e düştüğünde yakalandı). Çözüm: ölçüm süresince film tanesi
   kapatılır, eşik 0.06 → 0.02. Raporda **doluluk** sütunu bu yüzden var.

**Ve aracın göremediği şey:** kontrast yükselirken RENK bozulabilir. bibo-market'te
doku düzeltmesi serbest bırakılınca ölçüt "3:1 geçti" dedi, ama karede turuncu
havuçlar beyaz lekelere dönmüştü (albedo çarpanı 1.0'ı aşınca kanallar doyuyor).
Ölçüt asla ekranın yerine geçmez.

### ⚠ UZUN KOŞULARI BEKLERKEN — `pgrep` BEKLEYİCİSİ YAZMA

QA koşuları dakikalar sürüyor. "Bitmesini bekle" refleksi şu kalıbı
doğuruyor ve **bu kalıp asla çıkmaz**:

```bash
until ! pgrep -f 'run_tests' >/dev/null; do sleep 30; done; tail -14 cikti.txt
```

`pgrep -f` TAM KOMUT SATIRINA bakar ve bekleyicinin kendi komut satırı
`run_tests` metnini içerir — pgrep kendini bulur, koşul hiç yanlış olmaz.

**Ölçüldü (2026-10-01):** beş bekleyici kabuk birbirine ve kendilerine
kilitlenmişti. İkisi `run_tests|visual.py` deseniyle kendini buluyordu;
üçüncüsü onları bekliyordu; dördüncüsü `cizim` bekliyordu ama `cizim.py`
üçüncünün komut satırında geçtiği için o da kilitliydi. Sonuç: **çizim
analizi hiç başlamadı** ve dışarıdan "iş sürüyor" gibi göründü. Sistemde
0 Godot süreci vardı.

Sinsiliği: bazı bekleyiciler yine de tamamlanır (ön planda başlayıp zaman
aşımıyla arkaya alınanlar farklı davranır), yani kalıp "çalışıyor" sanılır.

**KURAL — bekleyici kabuk KURMA.** Uzun işi doğrudan arka planda başlat;
bittiğinde zaten bildirim gelir. Bekleyici her zaman gereksiz bir katmandır
ve bu katman kilitlenir.

Gerçekten yoklamak gerekiyorsa köşeli ayraç deseni kendi metnini eşlemez:

```bash
pgrep -f '[r]un_tests'
```

Canlı kalan bekleyicileri saymak için: `pgrep -f "until . pgrep"`.

### Katman 4c — Yüzey modeli tutarlılığı (`tools/qa/malzeme.py`)

**İkinci kör nokta.** `figureground.py` bir figürün OKUNUP okunmadığını ölçer;
hiçbir şey sahnenin TEK BİR YÜZEY MODELİYLE çizilip çizilmediğini ölçmüyordu.
`stylize.gd` bütün mesh'leri toon yüzeye çevirir ve bunu kurulumun sonunda TEK
SEFERDE yapar — o andan sonra doğan her nesne geçişi kaçırır. Kod bunu
bildirmez: geçiş çağrıldı, sayı yazdırıldı, geçti.

İlk ölçüm bibo-market'te **107 yüzey stilize, 111 yüzey kaçak** buldu; yani
sahnenin yarısından fazlası düz Lambert'ti ve kaçanlar tam olarak oyuncunun
en çok baktığı şeylerdi.

```bash
python3 tools/qa/malzeme.py bibo-market
```

Sonda, geçişin KENDİ atlama kurallarını birebir taklit eder ve yalnız
*"çevrilecekti ama çevrilmedi"* olanı sayar. Kasıtlı atlananları (yayımlı,
saydam, gölgelendirilmemiş, `no_stylize`) kusur saymak, geçidi tasarım gereği
kırmızıda tutardı. Bir oyunu geçişin dışında tutmak için `no_stylize` grubu
kullanılır ve grup ATA düğümde de geçerlidir.

**Bu aracın ortaya çıkardığı üç kusur** (`KALAN_ISLER.md` §0l): `material_override`
yüzey geçersiz kılmasını ezmesi · `SHADING_MODE_UNSHADED` yüzeylerin
çevrilmesi · tek seferlik geçişin sonradan doğanları hiç görmemesi.

**Karşı sınandı:** kanca kapatılınca geçit kırmızıya dönüp kaçak mesh'leri
adlarıyla saydı.

### Bu katmanın kendi ölçüm hataları (hepsi düzeltildi)

Ölçüm aracının kendisi de yanılabilir. Bulunanlar ve nedenleri:

1. **Kontrast, piksel yüzdeliğinden kestiriliyordu.** 180×74 bir düğmede yazı piksellerin
   ~%10'u olduğu için p5/p95 uçları hâlâ ARKA PLANI okuyor, kontrast `1.6:1` çıkıyordu;
   aynı kırpmanın gerçek uçları `[6,26,15]`–`[234,242,230]` (≈15:1) idi.
   → Yazı rengi artık **doğrudan temadan** okunuyor, yalnız zemin kestiriliyor.
2. **"Büyük metin" kutu yüksekliğinden belirleniyordu.** 40 px'lik bir etikette 22 px yazı
   olabilir. → Yazı tipi boyutu okunuyor.
3. **`TIME_PROCESS` "betik süresi" sanılmıştı.** Godot'ta bu bir idle karesinin TOPLAM CPU
   süresidir ve kare süresinden büyük değerler verir. → Darboğaz kararı için **kullanılmıyor**;
   yerine **çözünürlük deneyi** var (1/4 çözünürlükte koşup düşüşe bakmak).
4. **Kare süresi tek kaynaktan okunuyordu.** `dt` duvar saatiyle çapraz doğrulandı (eşleşti).
5. **Tek koşu geçersiz.** Aynı sahnenin ardışık koşuları %40–80 fark veriyor ve seri boyunca
   YUKARI sürükleniyor (Match3 4.04 → 5.65 ms). → `--repeat N`, koşular arası soğuma ve
   **en düşük değer** kullanılıyor; tabloda yayılım da gösteriliyor.
6. **Menü ölçülüyordu, oynanış değil.** → `play` kipi menüyü kapatıp oyunu başlatıyor.
   Bu eklendiğinde dash/tumble/market'in **oyun içi HUD**'unda 1.0–1.9:1 kontrastlar ortaya
   çıktı; eski sonda hiçbirini görmüyordu.
7. **Sevk edilmeyen yapılandırma ölçülüyordu.** Oyunlar render kalitesini
   `OS.has_feature("mobile")` ile dallandırıyor ve bu bayrak masaüstünde her zaman false.
   bibo-bash oynanışta masaüstü dalıyla **12.46 ms / 2936 çizim**, mobil dalıyla
   **5.97 ms / 321 çizim** — %52 fark. → `DeviceProfile.is_mobile()` yardımcısı eklendi,
   sonda `QA_MOBILE=1` ile **sevk edilen** yapılandırmayı ölçüyor.
8. **Boş sonda "temiz" sayılıyordu.** Yeni bir `class_name` eklenip proje yeniden içe
   aktarılmayınca `main.gd` derlenmedi ve **oyun hiç açılmadı**; sonda hiç öğe bulamadı ve
   rapor "0 bulgu → PASS" dedi. En ağır arıza en temiz sonucu üretiyordu.
   → Arayüz öğesi bulunamaması artık **bulgudur**.
9. **Modal örtü altındaki metin başarısız sayılıyordu.** bibo-market oynanışa bir hikâye
   diyaloğuyla başlıyor; o panelin karartması arkasındaki HUD'u da soluklaştırıyor ve
   "GÜN 1" 2.2:1 çıkıyordu — oysa metin modalin altında, okunması beklenmiyor.
   → Tam ekran karartıcıların altındaki öğeler `occluded` işaretlenip ayrı raporlanıyor.
10. **Dokunma alanı çakışması ham kesişimle bildiriliyordu.** Liste üstünde yüzen ⚙ gibi
    kasıtlı kalıplar her zaman biraz kesişir. → Alttaki hedefin **%25'inden fazlasını**
    yiyen örtüşme bildiriliyor.

### A/B ölçümü: sıra sonucu belirliyordu (`tools/qa/ab.py`)

"Değişikliği yap, ölç, karşılaştır" yöntemi bu depoda **sessizce yanlış** sonuç veriyordu.
bibo-bash'te dört render ayarı sabit sırayla üç tur ölçüldüğünde:

| yapılandırma | en iyi ms | "kazanç" |
|---|---|---|
| temel (1. ölçülen) | 6.07 | %0 |
| sis kapalı (2.) | 6.30 | **-%4** |
| gökyüzü düz (3.) | 7.38 | **-%22** |
| glow kapalı (4.) | 7.33 | **-%21** |

Özellik KAPATMAK oyunu "yavaşlatıyordu" — fiziksel olarak imkânsız. Sonucu belirleyen
yapılandırma değil **ölçüm sırasıydı**: makine tur boyunca ısınıyor, her turda ilk ölçülen
kazanıyor. Serpiştirme tek başına YETMEDİ, çünkü sıra her turda aynıydı.

Sırayı her turda döndürünce (her yapılandırma ortalama aynı konumda ölçülür) tablo düzeldi:
sis %4, gökyüzü %3, glow -%11 — hepsi gürültü bandında. `tools/qa/ab.py` bu döngüyü
(çoklu koşu + döndürülmüş sıra + en düşük + yayılım) hazır sunar ve `|kazanç| < yayılım`
olduğunda "gürültüdür" uyarısı basar.

> **DRIFT'E BAĞIŞIK SİNYAL:** çizim çağrısı ve üçgen sayısı zamanlamadan etkilenmez.
> Kart atlası kazancı (**821 → 10 çizim**) bu yüzden tartışmasızdı; bibo render ayarları
> (hepsinde 320 çizim) yalnız zamanlamaya kaldığı için sonuç vermedi.

### Dürüst sınırlar

- **Mutlak FPS telefonu temsil etmez.** Ölçüm bir M2 Mac'te, `gl_compatibility` ile yapılıyor.
  Anlamlı olan: sahneler arası KARŞILAŞTIRMA, çizim çağrısı sayısı ve değişikliğin ETKİSİ.
  Kesin karar ancak gerçek cihazda verilir.
- **Tam tarama sırasında mutlak ms şişer.** 13 sahnelik tarama makineyi doyuruyor; aynı sahne
  tek başına 4.04 ms iken taramada 5.92 ms okunabiliyor. Yayılım sütununa bakın.
- **Kontrast bir vekildir**: zemin, metin dikdörtgeninin medyan rengidir. Gradyanlı ya da
  desenli zeminlerde gerçek en-kötü nokta bundan kötü olabilir.
- **"Emsal kadar iyi mi"** ölçülmez; yalnız standardı geçip geçmediği ölçülür.

---

## Bu turda ölçümle bulunup düzeltilenler

| Bulgu | Ölçüm | Sonuç |
|---|---|---|
| Müzik yüksekliği tutarsız | 14 LU yayılım | 1.4 LU |
| Normalize ses oyuna ulaşmıyor | import önbelleği bayat | 6 proje yeniden içe aktarıldı |
| Kart çizimi kareyi yiyor | Spider 8.37 ms / 1992 çizim; düz dikdörtgen deneyi 1.05 ms → **%87'si kart** | doku atlası: **1.30 ms / 31 çizim** |
| Klondike aynı sorun | 5.52 ms / 1038 çizim | **1.21 ms / 25 çizim** |
| Hearts aynı sorun | 3.96 ms / 817 çizim | **1.01 ms / 12 çizim** |
| Match3 — atlas hiç uygulanmıyordu | 3.97 ms / 821 çizim | **1.08 ms / 10 çizim** |
| Dokunma hedefleri küçük | 24–40 dp (kart menüsü, oyun barları, bibo menüleri) | tümü **≥ 46 dp** |
| Menü kategori kartları düşük kontrast | 2.2–4.4:1 | **≥ 4.7:1** |
| bibo menü yazıları dünyanın üstünde kayboluyor | 1.4–3.7:1 | perde 0.72 → **≥ 4.6:1** |
| bibo oyun içi HUD zeminsiz | **1.0**–1.9:1 | plakalar → **≥ 4.5:1** |
| Aurora kutu yazısı sabit beyaz | 2.5:1 (gerek 3) | parlaklığa uyarlanır → **3.4:1** |
| bibo-bash perf | masaüstü dalı 12.46 ms | sevk edilen dal **5.97 ms / 321 çizim** |

> **Atlas'ın en sinsi hatası — `_direct` bayrağı STATİKTİ.** Atlas üretilirken (~3 kare)
> bu bayrak açık kalıyordu ve o pencerede çizilen **sahne** kartları da "atlasın içindeymiş"
> sanılıp vektör yoluna düşüyordu; üstelik `_ready()` onları `_live`'a eklemediği için atlas
> hazır olunca gönderilen `queue_redraw()` onlara hiç ulaşmıyor, sahne ömrü boyunca vektörde
> kalıyorlardı. Match3 tam olarak buydu: **821 çizim çağrısı, atlaslı ve atlassız ölçüm
> arasında fark YOK** (821 / 793). Klondike'ta kartlar pencereden önce çizildiği için sorun
> görünmüyordu — yani hata zamanlamaya bağlıydı ve sahneden sahneye değişiyordu.
> Bayrak düğüm-başına yapıldı: **Match3 3.97 ms / 821 çizim → 1.08 ms / 10 çizim.**
>
> Bunu bulmak beş yanlış hipotez aldı (sızan SubViewport, palet damgası, boyut anahtarı,
> toplu-çizim kırılması, kart dışı çizim). Çözen şey `_draw`'ın en başına konan koşulsuz
> iz oldu: 48 kartın yalnız 1'i `direct=false` ile çiziliyordu.

> **Atlas "ilk boyut kazanır" hatası:** ilk sürüm sahne başına TEK atlas üretiyordu.
> Match3 kartları KARE (104×104) çiziyor; başka bir boyut önce istenirse ızgaranın 48 kartı
> vektöre düşüyordu. Atlas artık boyuta göre sözlük (en fazla 3, bellek için). Bu düzeltme
> Hearts'ı 2.16 → 1.00 ms'ye indirdi.

> **Kart atlası doğrulaması:** 49 card-royale sahnesinin **48'i piksel-birebir aynı** kaldı
> (fark 0.0000); değişen tek sahne kasıtlı renk düzeltmesi yapılan `Ccg`. Yani hızlanma
> görsel bedel ödemeden geldi.

## Doğrulama durumu (bu turun sonunda)

| Kontrol | Sonuç |
|---|---|
| Görsel regresyon | **54/54 PASS** (tüm eşikler tabanda 0.010 → yakalama tam deterministik) |
| card-royale oyun testleri | **54/54 PASS** |
| Ses katmanı | **10/10 PASS** |
| Standartlar: dokunma / kontrast / ses / varlık | **tümü temiz** |
| Standartlar: kare bütçesi | 7 sahne hedef altında (aşağıya bakın) |
| 6 projede betik hatası | **0** |

## Açık kalan

- **bibo oyunları 2.0–3.0× pay** (sevk edilen mobil yapılandırmada, oynanış durumu).
  Ucuz kaldıraç ARANDI ve BULUNAMADI — ölçümle:
  · gölgeler zaten mobilde kapalı (en büyük kalem, 5.7 ms / %46 — oyunun kendi dallanması)
  · `scaling_3d_scale` etkisiz (5.97 → 5.36, gürültü içinde) — `gl_compatibility`
    işleyicisi 3B ölçeklemeyi desteklemiyor
  · sis / gökyüzü / glow kapatma: %3–%11, hepsi yayılımın altında → kaldıraç değil
  Kalan maliyet sahnenin kendi geometrisinde (aşırı-çizim, ayrık mesh'ler). Buradan öteye
  gitmek MultiMesh / mesh birleştirme gibi **sanat-düzeyi** çalışma ister; bu, ölçüm değil
  tasarım kararıdır ve projenin sahibine aittir.
- **Gerçek cihaz ölçümü yapılmadı** — FPS, ısınma ve pil ancak telefonda ölçülür.

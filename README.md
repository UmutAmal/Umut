# Umuty — mobil oyun deposu

Bu depo **on bir** mobil oyunun kaynağını tutar. Her oyun tek başına açılıp
çalışan ayrı bir Godot projesidir; oyunları birbirine bağlayan bir üst proje
ya da ortak derleme sistemi yoktur.

Listeyi doğrula: `ls games/`

Motor: proje dosyalarının tamamı `config/features=PackedStringArray("4.6")`
yazar; bu makinede yüklü sürüm `4.6.2.stable`. Hedefler Android ve iOS.

## Oyunlar

Klasör adı ile mağaza adı her zaman aynı değildir — aşağıdaki eşleme
`games/<klasör>/store/LISTING_TR.md` dosyalarından alınmıştır.

- **`aurora-2048` → Aurora 2048** · kaydırmalı birleştirme bulmacası ·
  2048'in bilinen kuralı, premium bir sunumla: aurora göğü, buzlu-cam
  mücevher taşları, akışkan hareket.
- **`bibo-bash` → Bibo Bash** · 3B yıkım/kapışma arenası ·
  Blip City'de domino yıkımı; kırılan her şey komşusuna sıçrar ve kimse
  incinmez — robotlar ile balon adamlar zıplayarak kalkar.
- **`bibo-dash` → Bibo Dash** · üç şeritli sonsuz koşucu ·
  gün batımı şehrinde koşu; engel bir süs değil bir soru — her bölge kendi
  engel dilini öğretir.
- **`bibo-market` → Bibo Market** · birleştirme (merge) oyunu ·
  nineden kalan köşedeki dükkânı, aynı iki ürünü birleştirerek mahallenin
  merkezine çevirmek.
- **`bibo-tumble` → Bibo Tumble** · yan kaydırmalı parkur/fail simülatörü ·
  canlı yayında parkur; düşmek ceza değil içerik, her takla alkış alır.
- **`card-royale` → Card Royale — 56 Kart Oyunu** · kart oyunu koleksiyonu ·
  solitaire'den batağa, pişti'den blackjack'e bütün kart oyunları tek
  uygulamada (`games/card-royale/scripts/games/` altında 56 oyun dosyası).
- **`ilmek` → İlmek** · blok bulmaca ·
  dolu bir sıra kendiliğinden gitmez: ancak üç ipliğin üçünü de taşıyorsa
  dokunur ve gider — yani renk süs değil, kuralın kendisi.
- **`night-hunt` → Night Hunt** · dalga tabanlı atış ·
  isabetin YERİ sonucu değiştirir (uzuv nişanı); gündüz vampirler, gece
  kurtadamlar gelir.
- **`okey-classic` → Okey Classic** · sıra tabanlı taş oyunu ·
  tek masada 16 okey varyantı, üç bota karşı, kuralı oyun içinde tam metin
  yazılı (`games/okey-classic/data/content/varyantlar.json` → 16 kayıt).
- **`payanda` → Payanda** · tek dokunuşluk inşa/zamanlama oyunu ·
  yıkmak kolay, dik tutmak zanaat: puan yükseklik değil yaşanabilir alandır.
- **`sudoku-mozaik` → Mozaik Sudoku** · sudoku/mantık bulmacası ·
  on iki varyant, her biri kendi ızgara geometrisiyle; her bulmacanın tek
  çözümü olduğu yayından önce makineyle kanıtlanmış
  (`games/sudoku-mozaik/assets/content/bulmacalar.json` → 12 varyant).

Tasarım belgeleri iki yerde durur: sekiz oyunda `games/<oyun>/docs/GDD.md`,
`payanda` · `sudoku-mozaik` · `ilmek` için `docs/game-design/` altında ve
**çalışma adlarıyla** — sırasıyla `kule-ustasi.md`, `mozaik-sudoku.md`,
`uc-iplik.md`. (`games/sudoku-mozaik/docs/` boştur; belgesi
`docs/game-design/mozaik-sudoku.md`'dir.)

### Emekli oyunlar

`games/Eski/` dört eski oyunu tutar: `meme-dash-arena`,
`merge-shitpost-market`, `parkur-fail-simulator`, `chaos-street-arena`.
Bunlar yayın hattında değildir, yayın kapılarının oyun listelerinde
geçmezler ve `games/<oyun>/godot/...` biçimindeki iç yollar yalnız onlarda
geçerlidir.

## Depo düzeni

```text
games/                 -> on bir oyun projesi + Eski/ (emekli dört oyun)
shared/godot/          -> umuty_engine (ortak çekirdek) + umuty_core (yalnız Eski)
assets/                -> kaynak görseller, indirilen kütüphaneler, manifestler
audio/                 -> ses kaynakları, işlenmiş çıktılar, manifestler
branding/              -> Umuty marka varlıkları + branding/games/
docs/                  -> tasarım, hukuk, QA, üretim belgeleri + game-design/
store/                 -> depo ortak mağaza verisi, gizlilik politikası, fontlar
tools/                 -> qa/ · assets/ · content/ · store/ (çalışan araçlar)
scripts/               -> eski üretim betikleri (bir kısmı ölü, aşağıya bak)
yedek/                 -> arşiv kopyaları
```

Bir oyunun içinde on bir oyunun **hepsinde** bulunanlar:

```text
games/<oyun>/
  project.godot  export_presets.cfg  icon.png
  default_bus_layout.tres  THIRD_PARTY_LICENSES.txt
  addons/    -> umuty_engine (+ aurora-2048'de aurora_core, card-royale'de card_core)
  android/   -> Android dışa aktarma dayanağı
  assets/    -> oyunun kendi varlıkları
  scenes/    scripts/
  store/     -> ikon, öne çıkan görsel, ekran görüntüleri, LISTING_<DİL>.md
  tests/     -> GDScript testleri
```

Oyuna göre değişenler: `data/` (7/11), `docs/` (9/11), `locale/` (6/11),
`shaders/` (5/11), `tools/` (5/11), `build/` (10/11, üretilir — kaynak değil).

## Ortak kod

- Her oyun ortak çekirdeği **kendi içinde** `addons/umuty_engine/` olarak
  taşır. Bu kopyalar birebir aynı değildir: oyunlar kendi ihtiyaçlarına göre
  betik ekler.
- `shared/godot/umuty_engine/` 11 dosyalık daha küçük bir ortak küme tutar.
  Yani bu dizin oyunların addons kopyalarının üst kümesi **değildir**;
  bir değişiklik kendiliğinden oyunlara geçmez.
- `shared/godot/umuty_core/` yalnız `games/Eski/` altındaki emekli oyunların
  `project.godot` dosyalarında geçer. Yayınlanacak on bir oyunun hiçbiri onu
  kullanmaz.

## Yerelleştirme

Her oyunun mağaza metni beş dilde yazılı: `LISTING_DE.md`, `LISTING_EN.md`,
`LISTING_ES.md`, `LISTING_FR.md`, `LISTING_TR.md` (11/11 oyunda beşi de var).
Ayrıntı: `docs/LOCALIZATION.md`.

## Denetim

Çalışan kapılar `tools/qa/` altındadır. Sık kullanılanlar:

```bash
python3 tools/qa/release_gate.py    # yayın öncesi kapı
python3 tools/qa/run_tests.py       # GDScript testleri
python3 tools/qa/anahtar.py         # eksik çeviri anahtarı
python3 tools/qa/magaza.py          # mağaza sayfası hazırlığı (sayıları katalogla karşılaştırır)
python3 tools/qa/icerik.py          # içerik sayımı
python3 tools/qa/oyna.py            # emülatörde gerçek dokunuşla oyna, kare al
python3 tools/qa/ios_sim.py         # iOS simülatöründe çalıştır
python3 tools/qa/batarya.py         # statik kapı bataryası (14 kapı, tek komut)
```

Araçların çoğu hangi oyunu ölçeceğini elle tutulan bir Python listesinden
okur ve listede olmayan oyun hakkında **hiçbir şey** söylemez — "ölçülmedi"
ile "temiz" aynı sessizliği üretir. Bunu ölçen kapı `tools/qa/kapsam.py`:

```bash
python3 tools/qa/kapsam.py          # her kapsam listesi her oyunu görüyor mu
```

2026-11-20'de koşuldu: **TEMİZ** — `release_gate.py` · `run_tests.py` ·
`magaza.py` listelerinin üçü de on bir oyunu sayıyor, kalan eksikler
gerekçeleriyle yazılı (örneğin `sudoku-mozaik` figür-zemin kapısından
kasıtla muaf).

⚠ "TEMİZ" **her kapı her oyunu ölçüyor** demek değil: `kapsam.py` yalnız
`OYUNLAR` · `TARGETS` · `GAMES` · `PAKET` · `PAKETLER` adlı sözlüklere bakıyor.
Başka adla tutulan kapsam listesi onun kör noktasıdır — ölçüldü (2026-11-20):
`tools/qa/icerik.py`'nin `HEDEF` sözlüğünde **dokuz oyun** var, `ilmek` ve
`payanda` YOK, ve `kapsam.py` bunu görmüyor.

⚠ `scripts/validate_repo.py` **ölüdür** — kendi başlığında yazılı
(2026-08-13). Emekli dört oyunu denetliyor, bugünkü ürün hakkında hiçbir şey
söylemiyor. Yerine `tools/qa/release_gate.py`. `scripts/run_all_qa.py` onu
çağırdığı için o da güvenilmez. Aynı sınıftan:
`scripts/validate_store_metadata.py` ve `scripts/validate_mobile_exports.py`
de emekli dört oyunun slug'larıyla çalışır — mağaza denetimi için
`tools/qa/magaza.py` kullanılır (o, on bir oyunu da kapsar).

⚠ `docs/QA_TESTING.md` ("four-game monorepo", 2026-06-04) ve
`docs/RELEASE_RUNBOOK.md` ("altı oyunun", 2026-07-29) bu README ile aynı
sınıftan bayattır; henüz düzeltilmedi.

> **2026-11-25 güncellemesi — yukarıdaki üç uyarı kapandı.**
> `scripts/run_all_qa.py` artık ölü doğrulayıcıları çağırmıyor; yerine
> `tools/qa/batarya.py` ve `tools/qa/release_gate.py` koşuyor (ölüler
> `--legacy-validators` ile yalnız bilgi amaçlı çağrılabilir).
> `docs/QA_TESTING.md` "Son güncelleme: 2026-11-20 · on bir oyun",
> `docs/RELEASE_RUNBOOK.md` "on bir oyunun mağazaya çıkışı · 2026-11-20"
> diyor — ikisi de düzeltilmişti, bayat olan bu README'nin notuydu.

## Durum ve kalan engeller

Günü güne tutulan kayıt `docs/KALAN_ISLER.md`'dir ve **en son bölüm**
geçerlidir (eski bölümler tarihsel kayıttır, bugünü anlatmaz).
2026-11-19 itibarıyla açık kalanlar:

- Yayın AAB'si sahibin keystore'unu bekliyor (parola bu depoya yazılmaz).
- Gizlilik politikası barındırma adresi belirlenmedi
  (`store/privacy-policy.tr.md`, `store/privacy-policy.en.md` hazır).
- `release_gate.py` tüm oyunlarla, çok sayıda düzeltmeden beri koşmadı.

## Belgeler

| belge | ne anlatır |
|---|---|
| `docs/KALAN_ISLER.md` | günü güne iş kaydı — son bölüm bugünü anlatır |
| `docs/STUDYO_STANDARDI.md` | üretim sözleşmesi: aşamalar, kapılar, kalite barları, GDD şablonu (§4) |
| `docs/game-design/` | payanda · sudoku-mozaik · ilmek tasarım belgeleri |
| `docs/LEGAL_IP_CHECK.md` | ad/marka taraması, paket adı kararları |
| `docs/LOCALIZATION.md` | dil kapsamı ve iki çeviri mekanizması (oyun sayısını "sekiz" yazar — bayat) |
| `docs/SINGLE_SOURCE_OF_TRUTH.md` | neyin Git'e girdiği, neyin girmediği |
| `docs/PRIVACY_POLICY.md` | gizlilik politikasının tek geçerli kaynağı |
| `docs/THIRD_PARTY_CC0_ASSETS.md` | dışarıdan gelen varlıkların lisans kaydı |

## Marka

Yayıncı adı `Umuty`. Varlıklar: `branding/logo-primary.svg`,
`branding/logo-mark.svg`, `branding/logo-app-icon.svg`,
`branding/logo-social-avatar.svg` ve oyun başına `branding/games/`.
Kurallar `docs/BRAND_GUIDE.md`'de.

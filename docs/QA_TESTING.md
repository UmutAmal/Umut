# Umuty QA — giriş noktası

Son güncelleme: 2026-11-20

Bu dosya kısa tutulur ve **ikinci bir kaynak olmaz**: QA altyapısının asıl
belgesi `docs/qa/README.md`'dir (katmanlar, eşiklerin gerekçeleri, her aracın
kendi ölçüm hataları ve düzeltmeleri orada). Burada yalnız "nereden
başlanır" yazılı.

## Tek komut

```bash
python3 tools/qa/batarya.py           # statik kapılar
python3 tools/qa/batarya.py --liste   # ne koşacağını yaz, koşma
python3 tools/qa/batarya.py --motor   # + motor araçları, SIRAYLA (yavaş)
```

2026-11-20'de `--liste` ölçümü: **14 statik kapı · 5 motor aracı.**

Batarya kapıları iki sınıfta koşar ve bu ayrım onun işe yaramasının koşulu:

| sınıf | anlamı | kırmızıysa |
|---|---|---|
| **ÇIRÇIR** | en iyi ölçümü saklar, yalnız gerilemede yanar | **bir şey BOZULDU** — önce bunu onar |
| **HEDEF** | mutlak hedefe bakar, bugün uzak olabilir | **açık iş** — bozulma değil |

Batarya yalnız ÇIRÇIR kırmızısında `1` döndürür. Gerekçesi
`docs/qa/README.md` ve `tools/qa/batarya.py` künyesinde.

## Kapsamın kendisi bir kapıdır

Araçların çoğu hangi oyunu ölçeceğini elle tutulan bir Python listesinden
okur (`OYUNLAR` · `TARGETS` · `GAMES` · `PAKET`). Listeye eklenmeyen oyun
hakkında araç hiçbir şey söylemez ve çıktıda bunu belirten bir satır yoktur:
**"ölçülmedi" ile "temiz" aynı sessizliği üretir.**

```bash
python3 tools/qa/kapsam.py            # fark raporu
python3 tools/qa/kapsam.py --kendini-sina
```

2026-11-20'de koşuldu → **TEMİZ**: on bir oyunun hepsi her kapsam
sözlüğünde ya var ya da sebebi yazılı. `release_gate.py` · `run_tests.py` ·
`magaza.py` listelerinin üçü de on bir oyunu sayıyor.

## Sık kullanılan tek tek kapılar

```bash
python3 tools/qa/release_gate.py      # yayın öncesi kapı
python3 tools/qa/release_gate.py --kendini-sina   # kapının KENDİ karşıt testi (44 durum)
python3 tools/qa/run_tests.py         # GDScript testleri
python3 tools/qa/derleme.py           # her oyun derleniyor mu (en ucuz, en sert)
python3 tools/qa/anahtar.py           # eksik çeviri anahtarı
python3 tools/qa/bicim_cagri.py       # çeviri belirteci ↔ çağrı argümanı
python3 tools/qa/magaza.py            # mağaza sayfası hazırlığı
python3 tools/qa/icerik.py            # içerik sayımı
python3 tools/qa/standards.py         # kare bütçesi · dokunma hedefi · kontrast · ses · tazelik
python3 tools/qa/oyna.py              # emülatörde gerçek dokunuşla oyna, kare al
python3 tools/qa/ios_sim.py           # iOS simülatöründe çalıştır
```

⚠ **`release_gate.py` kilidi almıyor** (`.qa-work/.qa.lock`), ama
`denetim_derleme` üzerinden Godot doğuruyor. `run_tests.py` ya da `visual.py`
koşarken kapıyı başlatmayın: 2026-08-10'da ölçülen sahte düşmeler geri gelir.
Elle sıraya almak için:

```bash
until [ ! -f .qa-work/.qa.lock ] && [ "$(pgrep -f '/godot ' | wc -l | tr -d ' ')" = "0" ]; do sleep 15; done; python3 tools/qa/release_gate.py
```

`ios_sim.py` oyun listesi tutmaz: `games/` altında `platform="iOS"` ön ayarı
olan her projeyi kendisi bulur, yani yeni oyun eklenince kendiliğinden
kapsar.

## İki koşturma kuralı

**1. Aynı anda tek Godot süreci.** Motor araçları kilidi
`.qa-work/.qa.lock` üzerinden alır (`tools/qa/lock.py`). İki araç aynı anda
motoru açarsa ölçüm gürültülü çıkar.

**2. `python3 -I` kullanma.** Yalıtılmış kip kullanıcının `site-packages`
dizinini görmez ve numpy orada: `audio.py` · `ses_olcum.py` ·
`standards.py` · `visual.py` (ve onları içe aktaran `muzik_dongusu.py`)
`ModuleNotFoundError` verir. `tools/qa/` deponun kendi kodudur — düz
`python3` ile koşulur.

## Rapor yerleri

| yer | ne tutar |
|---|---|
| `docs/qa/baselines/` | çırçır tabanları (`_*.json`) ve görsel regresyon referans kareleri |
| `docs/qa/looks/` | gözle bakılan örnek kareler ve ses örnekleri |
| `docs/qa/kare_bakildi.json` | mağaza karelerinin birbirine benzerlik kaydı |
| `docs/qa/diffs/` | regresyon farkları — **gitignore'da**, geçici |

## ⛔ Koşmayın: ölü doğrulayıcılar

`scripts/` altındaki eski hat emekli dört oyunun slug'larıyla çalışır
(`meme-dash-arena` · `merge-shitpost-market` · `parkur-fail-simulator` ·
`chaos-street-arena`, hepsi `games/Eski/` altında):

- `scripts/validate_repo.py` — kendi başlığında ölü ilan edilmiş (2026-08-13)
- `scripts/validate_mobile_exports.py`
- `scripts/validate_store_metadata.py`
- `scripts/run_all_qa.py` — yukarıdakileri çağırdığı için o da güvenilmez

Bu dosyanın 2026-11-20'ye kadarki gövdesi de o hattı anlatıyordu; silinmedi,
taşındı: `docs/qa/ARSIV_QA_2026-06_DORT_OYUN.md`. Tarihsel kayıttır,
içindeki komutlar koşulmamalı.

---

## Mozaik Sudoku — içerik kanıtı (2026-11-12)

Dokuzuncu oyun depoya iki yeni araç getirdi. İkisi de aynı soruya cevap
veriyor: **oyuncunun karşısına çıkan bulmaca gerçekten çözülebilir mi?**

```bash
python3 tools/qa/sudoku_kanit.py            # çekirdek kanıt (~2 dk)
python3 tools/qa/sudoku_kanit.py --paket    # paketteki 1962 bulmacayı da (~10 dk)
```

### Neden ayrı bir kapı gerekti

Bu depodaki en pahalı kusur sınıfı "üretilen ama ulaşılmayan içerik"ti
(night-hunt'ın 24 silahından 22'si). Sudoku'da aynı kusurun üç biçimi var ve
üçü de **ekran görüntüsünde görünmez**:

| kusur | oyuncu ne yaşar |
|---|---|
| iki çözümü olan bulmaca | doğru çözer, oyun "yanlış" der |
| hiç çözümü olmayan bulmaca | yirmi dakika boşa uğraşır |
| yanlış etiketli zorluk | "kolay" diye girdiği tahta uzman çıkar |

Elle oynamak da bulmaz: bir bulmaca doğru, bir sonraki bozuk olabilir.

### İki aşama

1. **`tests/uretim_kaniti.gd` — üreticiyi kanıtlar.** 12 varyant × 4 zorluk
   matrisi + karşı testler. ⚠ KARŞI TESTLER ÖNCE koşar ve düşerse üretim
   HİÇ ölçülmez: bozuk bir ölçüm aracı her şeyi onaylar. Karşı testler her
   ek kısıtı tek tek BOZAR (kafes toplamı +1, bir ardışık işareti silinir,
   termometre ters çevrilir, parite işareti çevrilir, sandviç ipucu kaydırılır)
   ve kanıt aracının bozulmayı GÖRMESİNİ şart koşar.
2. **`tests/paket_kaniti.gd` — paketi kanıtlar.** Üretici doğru çalışsa bile
   oyuncunun gördüğü şey PAKETTİR; arada base36 kodlaması, tohumdan yeniden
   türetme ve bayatlama var. Bu test paketteki her kaydı YÜKLEYİCİDEN geçirip
   yeniden çözer — yani oyuncunun göreceği yolu birebir koşar.

Son ölçüm: **341 + 2022 denetim · 0 başarısız.**

### Araç listelerine eklenenler

Yeni bir oyun depoya girdiğinde araçların oyun listelerine eklenmesi
GEREKİR; eklenmeyen oyun için araç "temiz" demez, HİÇBİR ŞEY demez.
Sudoku için dokunulanlar: `run_tests.py` · `visual.py` (17 hedef) ·
`tasma.py` · `ortusme.py` · `olu_deger.py` · `i18n.py` · `magaza.py` ·
`release_gate.py` · `icerik.py` · `his.py` · `palet.py` ·
`make_icons.py` · `make_presets.py` · `store_art.py`.

`figureground.py` BİLEREK eklenmedi — gerekçe aracın kendi dosyasında
yazılı (kapsayıcı yönetimindeki düğümleri ölçemiyor; rakam/hücre kontrastı
`tests/acilis_test.gd` içinde her koşuda paletten hesaplanıyor).

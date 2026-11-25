# Name and IP Screening Notes

## Purpose

This file records the current naming and asset-origin posture for the Umuty line.
It is not legal advice and does not replace formal trademark clearance before release.

## Date

- Checked on: `2026-03-26`
- Timezone: `+03`

## Final Brand Decision

- Selected publisher name: `Umuty`
- Remote repository target: `https://github.com/UmutAmal/Umut`
- Store-safe game naming policy accepted:
- `Meme Dash Arena`
- `Merge Meme Market`
- `Parkour Fail Simulator`
- `Chaos Street Arena`

## Preliminary Conflict Notes

- Earlier rejected names remain documented only for history.
- `Umuty` was screened as a lower-risk candidate than the previously discarded options discussed during the naming rounds.
- This is still a pre-clearance result, not a final registrability guarantee.

## Logo and Asset Copyright Posture

- Brand logos are original SVG artwork authored in this repository.
- Gameplay source art is required to stay in-repo under `assets/source/`.
- Audio source presets and rendered outputs are required to stay in-repo under `audio/source/` and `audio/rendered/`.
- No third-party meme faces, logos, song clips, stock packs, or scraped sprites may be shipped.

## Asset Provenance Rule

Every shipped asset must be traceable through a manifest entry containing:

- `asset_id`
- `game`
- `created_at`
- `source_path`
- `export_target`
- `license_status`
- `notes`

Approved default `license_status` for repo-authored content:

- `internal_original`

## Remaining Legal Risk

- Trademark conflicts can still surface during filing or store review.
- A formal clearance search should still be run before public launch in the intended software/game classes and target territories.

## Launch Gate Checklist

Before the first public release:

1. Run formal trademark clearance for `Umuty` and final store titles.
2. Reserve matching social/store handles where available.
3. Verify every shipped asset has a manifest record and internal source file.
4. Perform a final human review for profanity, copyright mimicry, and brand confusion.

---

# 2026-08-12 DENETİMİ — BU BELGE YANLIŞ OYUNLARI TARIYORDU

## Neden yeniden yazıldı

Yukarıdaki bölümler `Meme Dash Arena`, `Merge Meme Market`,
`Parkour Fail Simulator`, `Chaos Street Arena` adlarını tarıyor. **Bu dört oyun
depoda yok** (bugün `games/Eski/` altında). O gün yayınlanacak sekiz oyun
şunlardı ve hiçbiri yukarıda geçmiyor:

`card-royale` · `aurora-2048` · `bibo-dash` · `bibo-tumble` · `bibo-market` ·
`bibo-bash` · `okey-classic` · `night-hunt`

> ⚠ **GÜNCEL LİSTE (2026-11-20):** o günden sonra üç oyun eklendi ve
> yayınlanacak oyun sayısı **on bir**. Eklenenlerin ad taraması ayrı
> bölümlerde: `sudoku-mozaik` → §9 (`com.umuty.mozaiksudoku`) · `payanda` →
> §10.3 (`com.umuty.payanda`) · `ilmek` → §11.4-11.5 (`com.umuty.ilmek`).
> Yeni bir oyun bu
> belgeye girmeden mağaza listelemesine, paket adına ya da marka
> varlıklarına ad YAZILMAZ.

Yani "IP taraması yapıldı" kaydı vardı ama tarama gerçek ürünü hiç görmemişti.
Bu, belgenin varlığının denetim yerine geçmesine örnek — kayıt doğruydu, konusu
yanlıştı.

## BULUNAN GERÇEK İHLAL — düzeltildi

`card-royale` kataloğunda **kullanıcıya görünen** 18 oyun adı başkasının tescilli
markasıydı. Menüde (`scripts/hub/hub.gd`), oyun içi başlıkta
(`game_title()`), beş dilde çeviri tablosunda (`scripts/systems/loc.gd`) ve
**mağaza metninde** (`store/LISTING_TR.md`, `LISTING_EN.md`) geçiyordu.
Toplam 200 dize.

Marka sahipleri: Nintendo/The Pokémon Company, Konami, Blizzard, Riot Games,
Wizards of the Coast (Hasbro), Mattel (UNO · Skip-Bo · Phase 10), Mega Crit,
Tinytouchtales, Fabled Game ve diğer bağımsız yayıncılar.

**"tarzı" eki korumaz.** Aksine: markayı kendi ürününü tanımlamak için kullanmak
ticari kullanımdır. Nominatif adil kullanım savunması dardır ve ürün adı olarak
kullanmayı kapsamaz. Mağaza metninde geçmesi ayrıca ağırdır — inceleme
robotlarının ilk taradığı yer orasıdır ve Play "Fikri Mülkiyet" ile Apple 5.2
doğrudan uygulanır. Yaptırım uygulama kaldırma ve GELİŞTİRİCİ HESABI KAPATMADIR.

### Yapılan değişiklik
Adlar mekaniği anlatan, marka çağrıştırmayan adlarla değiştirildi:

| eski (marka) | yeni |
|---|---|
| Pokémon TCG tarzı | Enerji Ustaları |
| Yu-Gi-Oh! tarzı | Canavar Arenası |
| Hearthstone tarzı | Mana Arenası |
| Runeterra tarzı | Sıra Düellosu |
| Magic tarzı | Diyar Büyücüleri |
| Arcanium tarzı | Gizem Yolu |
| UNO tarzı | Renk Kaçışı |
| Skip-Bo tarzı | Sıra Yığını |
| Phase 10 tarzı | On Aşama |
| Spire Kaçışı | Kule Tırmanışı |
| Card Crawl | Çanta Zindanı |
| Card Thief | Gölge Hırsızı |
| Meteorfall | Göktaşı Seferi |
| Rogue Adventure | Kaçak Sefer |
| Indies' Lies | Üç Yalan |
| Pirates Outlaws | Korsan Destesi |
| Dungeon Cards | Zindan Izgarası |
| Card Guardians | Kalkan Destesi |

Beş dilin tamamında karşılıkları da değiştirildi; oyun içi başlıklar eskiden hiç
çevrilmiyordu (her dilde "POKEMON" yazıyordu), bu vesileyle çevrildi.
Doğrulama: 55/55 test geçti, depoda kullanıcıya görünen marka dizesi kalmadı.

**KAMU MALI ADLAR DOKUNULMADI** — bunlar marka değil, oyunun kendi adıdır:
Klondike · Spider · FreeCell · Pyramid · TriPeaks · Golf · Yukon · Canfield ·
Forty Thieves · Scorpion · Hearts · Spades · Batak · Pişti · Gin Rummy · Yaniv ·
Rummy 500 · Euchre · King · Texas Hold'em · Crazy Eights · Blackjack · Baccarat ·
Casino · War · Memory.

## AÇIK KALAN — İÇ DOSYA ADLARI

Sahne yolları hâlâ marka taşıyor: `res://scenes/PokemonTcg.tscn`,
`Runeterra.tscn`, `Arcanium.tscn`, `Pirates.tscn`, `IndiesLies.tscn`,
`RogueAdv.tscn` ve `scripts/games/` altındaki klasör adları.

**Ekranda görünmüyorlar**, yani ticari kullanım oluşturmuyorlar ve mağaza
incelemesi PCK açmıyor. Risk düşük ama sıfır değil. Değiştirilmedi çünkü 48
sahne dosyası, testler ve 48 görsel referans karesi birlikte yeniden
adlandırılmayı gerektiriyor — mekanik ama geniş bir iş. Yapılırsa
`tools/qa/visual.py` içindeki sahne listesi ve `docs/qa/baselines/*.png`
adları da güncellenmeli.

## AÇIK KALAN — BENİM KARAR VEREMEYECEĞİM

- **Resmî marka araştırması yapılmadı.** Yukarıdaki temizlik ihlali kaldırır ama
  yeni adların (`Enerji Ustaları`, `Mana Arenası`…) başkasının tescilinde
  olmadığını GARANTİ ETMEZ. Yayın öncesi hedef ülkelerde sınıf 9/41 taraması
  gerekir. Bu belge hukuki görüş değildir.
- **Kumar içeriği ülke kısıtı.** `card-royale` simüle kumarhane oyunları içeriyor;
  bazı ülkelerde bu kategori kısıtlıdır. Hangi ülkelerde yayımlanacağı ürün
  kararıdır.

---

## 2026-10-16 — Quaternius lisansı CC0'dan QAL v1.0'a geçti (doğrulandı)

**Kaynak:** <https://quaternius.com/license.html> — "Quaternius Asset License (QAL) v1.0,
Last updated: 8/28/2026". Sayfa canlı olarak okundu.

**Ne diyor:**
- Kişisel · eğitim · **ticari** kullanım serbest, **atıf gerekmez**.
- Varlıkları kullanma, kopyalama, **değiştirme**, bir Ürün'e dahil etme, o Ürün'ü
  yayınlama/dağıtma/satma — ücret, telif ve kredi yükümlülüğü yok.
- **Tek kısıt:** varlıkların **kendisini varlık olarak** yeniden satmak veya yeniden
  dağıtmak yasak.

**Bizim için sonuç — SORUN YOK, ama iki not:**

1. **Sevkiyat tamamen serbest.** Quaternius modellerini oyunlarımızın içinde
   dağıtmak lisansın açıkça izin verdiği şey. Atıf da gerekmiyor.

2. **Elimizdeki arşivler zaten CC0.** İndirilen paketlerin `License.txt` dosyaları
   CC0 diyor ve **CC0 geri alınamaz** — o nüshalar bizde CC0 olarak kalır.
   YENİ indirmeler QAL v1.0 kapsamına girer (yine de yeterli).

3. **⚠ Tek gerçek risk:** `assets/quaternius/` (1,5 GB kaynak dosya) ve
   `assets/quaternius_glb/` (162 MB) depo kökünde duruyor. **Bugün git'te DEĞİL**
   (`git ls-files assets/` → 0 dosya, durum `??`) ve **öyle kalmalı**.
   Depo herkese açık hâle gelir ve bu klasörler commit edilmiş olursa, bu
   QAL §3(a) anlamında "varlığı varlık olarak yeniden dağıtmak" sayılabilir.
   → `.gitignore`'a açıkça yazılacak.

**Tutarsızlık notu:** Quaternius'un kendi FAQ sayfası (`/faq.html`) hâlâ
"All models are under the CC0 License" diyor. Site kendi içinde çelişiyor.
Bağlayıcı metin olarak lisans sayfasını (QAL v1.0) esas aldık; her iki okumada da
bizim kullanımımız izinli.

---

# 9. MOZAİK SUDOKU — isim, içerik ve varyant adları (2026-11-12)

Dokuzuncu oyun depoya girerken üç ayrı soru soruldu. Üçünün de cevabı yazılı
olmalı, çünkü ikisi tam da "herkes yapıyor, sorun olmaz" denilen türden.

## 9.1 "Sudoku" sözcüğü kullanılabilir mi?

**Evet, ama marka ayağımız orada OLAMAZ.**

- "Sudoku" (数独) Japonya'da **Nikoli Co., Ltd.** adına tescillidir. Japonya
  DIŞINDA sözcük bulmaca türünün jenerik adı olarak kullanılıyor; Apple ve
  Google mağazalarında binlerce uygulama adında geçiyor.
- Jenerik bir tür adı tek başına marka koruması vermez ve tek başına marka
  ihlali de oluşturmaz. Risk, sözcüğün **ayırt edici unsur** gibi kullanılması
  ve başka bir markayla karışıklık yaratmasıdır.
- **Kararımız:** ayırt edici sözcük **"Mozaik"**. Mağaza adı `Mozaik Sudoku`,
  paket adı `com.umuty.mozaiksudoku`. "Sudoku" yalnız tanımlayıcı kullanımda.
- Not pakete de kondu: `games/sudoku-mozaik/THIRD_PARTY_LICENSES.txt`
  (TR + EN). Mağaza incelemesi sorduğunda hazır cevap orada.

> ⚠ Japonya pazarına açılma kararı verilirse bu madde YENİDEN okunmalı;
> orada "Sudoku" jenerik değil tescilli bir işaret.

## 9.2 Varyant adları marka mı?

**Hayır — tür adlarıdır.** "Killer", "Jigsaw", "Sandwich", "Windoku",
"Thermo", "Kropki" bulmaca topluluğunda kural setlerinin yerleşik adları;
hiçbiri bir yayıncının tescilli oyun markası değil. Yine de arayüzde
**Türkçe karşılıklar** kullanılıyor (Kafes · Parçalı · Sandviç · Hiper ·
Termometre · Ardışık), yani ekranda geçen ad bile tanımlayıcı.

## 9.3 Bulmaca içeriği nereden geliyor?

**Tamamı bu depoda üretildi.** Bu, telif açısından en önemli maddedir:
bulmaca kitaplarındaki ve bulmaca sitelerindeki ızgaralar çoğu yargı
alanında derleme/veritabanı hakkıyla korunur ve "ızgara kopyalamak"
gerçek bir ihlal sebebidir.

- Üretici: `games/sudoku-mozaik/scripts/core/uretici.gd`
- Paketleme: `games/sudoku-mozaik/tools/paket.gd` → 1962 bulmaca
- Kanıt: `games/sudoku-mozaik/tests/paket_kaniti.gd` — her bulmaca yeniden
  çözülüyor, tek çözümlü olduğu ve etiketinin ölçüm olduğu doğrulanıyor
- Tekrarlanabilirlik: her kayıt kendi tohumunu saklıyor; aynı tohum aynı
  bulmacayı yeniden kuruyor. Yani "nereden geldi" sorusunun cevabı
  gösterilebilir.

Hiçbir bulmaca kitabı, web sitesi, API ya da üçüncü taraf veri kümesi
kullanılmadı.

## 9.4 Ses ve görsel

Üçüncü taraf **ses dosyası yok** (bu bölüm yazıldığında depodaki diğer sekiz
oyundan farklı): dört müzik
parçası ve otuz üç efekt dosyası depoda sentezlendi. Görsellerin tamamı kodda
çizilyor ya da kodla üretiliyor (ikonlar dâhil). Geriye yalnız iki OFL yazı
tipi kalıyor ve ikisi de başka oyunlarda zaten sevk ediliyor.

**Sonuç: bu oyunda hukuki açık kalem YOK.** Kalan tek dikkat noktası 9.1'deki
Japonya istisnası.

---

# 10. KULE OYUNU — ad taraması YAPILMADI (2026-11-12, AÇIK MADDE)

Özgünlük kapısı geçildi (`E · KAT İŞLEVİ`) ve tasarım belgesi yazıldı
(`docs/game-design/kule-ustasi.md`). **Ad henüz taranmadı.** Bu madde,
taranmadan hiçbir yere ad yazılmaması için açık bırakılıyor.

## 10.1 Neden proje dizini henüz açılmadı

Depoda bir oyunun adı yalnız mağaza listelemesinde değil, **paket adında,
proje dizininde ve on beş aracın kayıt listesinde** geçiyor. Adı sonradan
değiştirmek bu on beş yeri birden dokunmak demek. Bu yüzden sıra:

```
kapı → GDD → AD TARAMASI → proje dizini → kod
```

## 10.2 Tarama kuralları (sahibin kararları)

- **Türkçe hissiyat + İngilizce söylenebilirlik.** Temel biçimde Türkçeye
  özgü karakter (ı · ş · ğ · ç · ö · ü) ARANMAZ; marka temel biçimi
  İngilizce klavyede yazılabilmeli. (Sahibin 2026-03-26 kararı.)
- **Tür adı ayırt edici unsur OLAMAZ.** "Tower", "Bloxx", "Stack" ve
  türevleri tek başına ya da ayırt edici konumda kullanılmaz: tür adı
  marka çakışmasının en yoğun olduğu yerdir. Mozaik Sudoku'daki çözümün
  aynısı geçerli — ayırt edici sözcük Türkçe, tür adı yalnız tanımlayıcı.
- **Sıfır risk garantisi VERİLEMEZ.** Web üzerinden yapılan tarama bir ön
  elemedir; kesin konum ancak başvuru, inceleme ve itiraz süreciyle
  oluşur. Bu, sahibine daha önce yazılı olarak bildirildi ve burada
  tekrarlanıyor.

## 10.3 ÖN ELEME KOŞTU (2026-11-12)

Sahibin 2026-03-26 kararındaki sıra uygulandı:
**1) uzun liste → 2) ÖNCE çakışma süzgeci → 3) ancak sonra kısa liste.**

### Uzun liste (Türkçe hissiyat · ASCII temel biçim · yapı anlamı)

`Payanda` · `Kubbe` · `Iskele` · `Kemer` · `Minare` · `Temel` · `Mimar` ·
`Sutun` · `Kiris` · `Dikme` · `Tugla` · `Harman` · `Baca` · `Dayanak` ·
`Usta` · `Kat Kat`

### Süzgeçten GEÇMEYENLER

| ad | neden elendi |
|---|---|
| `Kule` | Türkçe tür adı; ayırt edici olamaz. Ayrıca Play'de `com.berenkudaygorun.kule` paketi mevcut |
| `Kemer` | Antalya'da yerleşim adı — turizm markalarıyla karışma riski yüksek |
| `Temel` · `Usta` · `Baca` | günlük Türkçede fazla jenerik; ayırt edicilik zayıf |
| `Mimar` | "Mimar Sinan" çağrışımı; kurum adlarıyla karışma riski |
| `Minare` | dinî yapı çağrışımı — oyun bağlamında istenmeyen okuma riski |

### Süzgeçten GEÇENLER (ön elemeli, kesin değil)

| ad | anlam | app mağazası | şirket web izi | marka sinyali |
|---|---|---|---|---|
| **`Payanda`** | payanda / destek babası — *binayı ayakta tutan şey* | bulunamadı | bulunamadı | bulunamadı (üç ayrı arama) |
| `Kubbe` | kubbe | bulunamadı | bulunamadı | yalnız farklı yazımlı `KUBBLE` (ÖLÜ kayıt, ABD) |
| `Iskele` | iskele / yapı iskelesi | bulunamadı | bulunamadı | bulunamadı |

**Öneri: `Payanda`.** Anlamı oyunun fantezisinin tam karşılığı — sahibin
cümlesi "binayı YIKMADAN dik tutmak"tı; payanda tam olarak yıkılmayı
önleyen destektir. Tür adı hiçbir yerde ayırt edici konumda geçmiyor.

### ⚠ HUKUKİ GERÇEK — DEĞİŞMEDİ

**Web üzerinden yapılan hiçbir tarama sıfır risk garantisi veremez.** Bu
bölüm bir ÖN ELEMEDİR. Kesin konum ancak resmî veri tabanı taraması
(TÜRKPATENT · EUIPO · USPTO · WIPO), başvuru, inceleme ve itiraz süresiyle
oluşur. Bir kaynak bunu açıkça söylüyor: alan adı sorguları ve mağaza
taramaları *"kendi başlarına yeterli bir temizlik sağlayacak kadar geniş
değildir."*

### 10.4 Çalışma adı

Proje dizini ve paket adı için **`payanda`** kullanılacak
(`games/payanda`, `com.umuty.payanda`). Mağaza listeleme adı sahibin
onayına kadar `Payanda` olarak tutulur; onay gelmezse değişiklik
yalnız mağaza metnini etkiler, dizin ve paket adı KALIR — bu yüzden
seçim şimdi yapılıyor, sonra değil.

---

# 11. ÜÇ İPLİK (block puzzle) — AD TARAMASI (2026-11-19)

Sıra §10.1'deki gibi işletildi: **kapı → GDD → AD TARAMASI → proje
dizini → kod.** Kapı 2026-11-19'da geçildi (`denge_bp.py`, E3 aday,
3/3 süpürme noktası), GDD yazıldı (`docs/game-design/uc-iplik.md`),
şimdi üçüncü adım.

## 11.1 Uzun liste — mekanikten türeyen anlam alanı

Oyunun tek cümlesi *"dolu bir sıra üç ipliğin üçünü de taşıyorsa
gider"*. Anlam alanı **dokuma**: üç renk üç iplik, ızgara tezgâh,
temizlenen hat dokunmuş bir bant. Ad bu alandan geliyor — mekanikten
türüyor, giydirme değil (Payanda'da da aynı yol izlendi).

`Ilmek` · `Kirkit` · `Mekik` · `Dokuma` · `Tezgah` · `Argac` · `Atki` ·
`Motif` · `Kilim` · `Nakis` · `Ipek` · `Harman` · `Bukum` · `Sarma`

## 11.2 Süzgeçten GEÇMEYENLER

| ad | neden elendi |
|---|---|
| `Kilim` | gerçek bir ÜRÜN kategorisi; tekstilde marka yoğunluğu yüksek, karışıklık riski |
| `Dokuma` · `Tezgah` · `Harman` | günlük Türkçede fazla jenerik; ayırt edicilik zayıf (§10.2) |
| `Motif` | İngilizcede de aynı sözcük ve tasarım alanında jenerik |
| `Ipek` | yaygın bir KİŞİ ADI — gerçek kişilerle karışma riski |
| `Mekik` | "mekik dokumak"/"mekik koşusu" günlük kullanımda yaygın; ayrıca kapı aracında ADAYIN iç adı, karışıklık üretir |
| `Bukum` · `Nakis` · `Sarma` | temel biçimde Türkçe karakter kaybı anlamı bozuyor (Büküm · Nakış); `Sarma` ayrıca yemek adı |

## 11.3 Süzgeçten GEÇENLER (ön elemeli, KESİN DEĞİL)

Her ad için üç ayrı arama: uygulama mağazası · şirket web izi · marka
sinyali.

| ad | anlam | app mağazası | şirket web izi | marka sinyali |
|---|---|---|---|---|
| **`Ilmek`** | ilmek — halının/örgünün DÜĞÜMÜ, dokumanın en küçük birimi | bulunamadı | bulunamadı | bulunamadı (üç ayrı arama) |
| `Kirkit` | kirkit — atkıyı sıkıştıran dokuma tarağı | bulunamadı (en yakın: farklı yazımlı `Kirk Games`, `Kitka Games`, `klikit`) | bulunamadı | bulunamadı |
| `Argac` | argaç — atkı ipliği | bulunamadı | bulunamadı | bulunamadı |

## 11.4 ÖNERİ: `Ilmek`

- **Anlam mekaniğin birebir karşılığı.** Oyuncunun koyduğu her parça bir
  ilmek, tamamlanan her hat dokunmuş bir bant. Payanda'daki ilişkinin
  aynısı (payanda = yıkılmayı önleyen destek).
- **Temel biçim ASCII.** `Ilmek` İngiliz klavyesinde yazılabiliyor;
  mağazada `İlmek` olarak görünebilir, paket adı `com.umuty.ilmek`.
  (Mozaik Sudoku'da aynı ayrım uygulandı: `com.umuty.mozaiksudoku`.)
- **Tür adı hiçbir yerde ayırt edici konumda değil.** "Block", "Puzzle",
  "Blast", "Jam" türevleri adın hiçbir yerinde geçmiyor — §10.2'nin
  açık kuralı.
- **Aile tutarlı.** `Payanda` · `Mozaik Sudoku` · `İlmek`: üçü de Türkçe
  zanaat/yapı sözcüğü.

`Uc Iplik` (üç iplik) **marka olarak kullanılmayacak**: tanımlayıcı bir
sayı + jenerik bir ad, ayırt edicilik vermez. Slogan olarak kalabilir.

## 11.5 Çalışma adı

Proje dizini ve paket adı: **`games/ilmek`** · **`com.umuty.ilmek`**.
Mağaza listeleme adı sahibin onayına kadar `İlmek`. Onay gelmezse
değişiklik yalnız mağaza metnini etkiler; dizin ve paket adı KALIR —
ad araçların kayıt listelerinde geçtiği için seçim şimdi yapıldı.

### ⚠ ADIN GEÇTİĞİ YERLER (2026-11-19 itibarıyla, üretim bitti)

Üretim tamamlandığında ad **on dokuz araç dosyasında** kayıtlı hâle geldi.
Bir ad değişikliği bugün bu listenin tamamına dokunmak demektir; bölüm
başındaki "seçim şimdi yapılmalı" gerekçesi ölçülmüş durumda:

`assets/ilmek_ses.py` · `assets/make_icons.py` · `assets/muzik.py` ·
`assets/store_art.py` · `qa/anahtar.py` · `qa/denge_bp.py` ·
`qa/figureground.py` · `qa/figureground.gd` · `qa/his.py` · `qa/lock.py` ·
`qa/magaza.py` · `qa/magaza_kare.py` · `qa/olu_varlik.py` · `qa/oyna.py` ·
`qa/perf.gd` · `qa/run_tests.py` · `qa/visual.py` (ve dolaylı iki dosya).

Buna ek olarak: `games/ilmek/**` (proje), `docs/qa/baselines/ilmek__*`
(11 görsel taban), `games/ilmek/store/LISTING_*.md` (beş dil).

**MAĞAZA ADI DEĞİŞİRSE** yalnız `store/LISTING_*.md` dosyalarındaki
"uygulama adı" alanı ile `project.godot`taki `config/name` değişir; dizin,
paket adı ve yukarıdaki on dokuz kayıt DOKUNULMAZ kalır. Bu ayrım kasıtlı:
marka kararı teknik borç üretmesin.

## 11.6 ⚠ HUKUKİ GERÇEK — DEĞİŞMEDİ

**Web üzerinden yapılan hiçbir tarama sıfır risk garantisi veremez.**
Bu bölüm bir ÖN ELEMEDİR. Kesin konum ancak resmî veri tabanı taraması
(TÜRKPATENT · EUIPO · USPTO · WIPO), başvuru, inceleme ve itiraz
süreciyle oluşur. Sahibine daha önce yazılı olarak bildirildi ve burada
tekrarlanıyor.

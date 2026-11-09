# BÜTÜNLÜK ÖLÇÜMÜ — "her biri bağımsız" iddiasının sayısal hâli

> Tarih: 2026-10-16 · Yöntem: depo taraması, ölçüm betikleri
> `scratchpad/olcum/{renk_kumesi,ses_tini,glb_stil,kullanim,ses_kullanim,hareket_arayuz}.py`
>
> Sahibi şunu söyledi: *"her bir saydığım görseli sesi içeriği animasyonu oyundaki
> diğer kısımlarla çok uyumsuz, herbiri bağımsız."*
> Bu belge o cümleyi **ölçtü**. Sonuç: iddia doğru, ve tahmin edilenden ağır.

---

## 0. TEK CÜMLE

Sekiz oyunda **904 ayırt edilebilir renk**, **47 farklı animasyon süresi**,
**25 farklı font boyutu**, **0 Theme kaynağı**, **0 ses bus düzeni** ve
**~2.200 hiç kullanılmayan varlık dosyası** var. Bunlar bir stüdyonun sırasıyla
~80 renk, ~6 süre, ~7 font boyutu, 8 Theme, 8 bus düzeni ve ~0 ölü dosyasına karşılık gelir.

**Sorun varlıkların kalitesi değil. Hiçbir ortak karar dosyası olmaması.**

---

## 1. GÖRSEL — renk

Her `Color(...)`, `Color.ADI` ve `"#rrggbb"` sabiti toplandı, CIE-Lab'e çevrildi,
ΔE<6 (gözle ayırt edilebilirlik sınırı) ile tek-bağlantılı kümelendi.

| oyun | çağrı | benzersiz | **küme (ΔE<6)** | en büyük küme | tek üyeli küme |
|---|---:|---:|---:|---:|---:|
| aurora-2048 | 455 | 350 | **186** | 34 | 150 |
| bibo-bash | 582 | 215 | **95** | 24 | 70 |
| bibo-dash | 633 | 198 | **103** | 27 | 71 |
| bibo-market | 600 | 165 | **90** | 26 | 72 |
| bibo-tumble | 373 | 124 | **69** | 19 | 51 |
| card-royale | 1225 | 399 | **151** | 151 | 117 |
| night-hunt | 402 | 148 | **77** | 33 | 66 |
| okey-classic | 481 | 229 | **133** | 49 | 108 |
| **TOPLAM** | **4751** | **1828** | **904** | — | **705** |

**Okuma:**
- Hedef (üst düzey casual): oyun başına **8+2 renk**, %80 kapsam. Bizde en iyi oyun 69.
- **705 renk tek üyeli** — yani hiçbir yerde ikinci kez kullanılmamış. Bunlar palet
  kararı değil, o satırda verilmiş tek seferlik kararlar.
- "En büyük küme" sütunu birbirinin neredeyse aynısı olan renklerin sayısı:
  aurora-2048'de 34 renk gözle ayırt edilemeyecek kadar yakın ama ayrı ayrı yazılmış.
- **Palet dosyası yok.** Tek bir `.tres`/`.gd` renk kaynağı olsaydı bu sayı 8-12 olurdu.

---

## 2. GÖRSEL — 3B yüzey ve ölçek

glb JSON yığınları okundu (sınır kutusu, üçgen, malzeme, doku, PBR katsayıları).

### bibo-bash — aynı sahnede yan yana duran iki karakter kaynağı

| paket | glb | en büyük boyut | dosyadaki üçgen | **ekranda çizilen** | malzeme | doku | pürüzlülük |
|---|---:|---:|---:|---:|---:|---:|---|
| `characters` (Kenney Blocky) | 18 | 9,00 m | 72 | **72** | 1 | 1 | **1,00** |
| `humans` (Quaternius Modular) | 1 | 1,97 m | 83.775 | **5.240–11.108** | 37 | **0** | **0,69** |

> **Dikkat — dosya toplamı yanıltıcıdır.** `Humans_Master.glb` tek dosyada
> **12 karakter × 4 parça = 48 mesh** taşıyor; `human_rig.gd` bunların 44'ünü
> `visible = false` ile gizliyor (iskelet paylaşıldığı için silinmiyor — kodda
> belgelenmiş, doğru bir karar). Blender'da parça parça ölçtüm: karakter başına
> gerçek üçgen **5.240 (Worker) – 11.108 (King)**, ortalama **6.669**.

**Ekranda çizilen gerçek fark: 93 kat** (6.669 ÷ 72). 37 kat malzeme farkı.
Biri tek doku atlası kullanıyor, diğeri **hiç doku kullanmıyor** (39 düz renk malzemesi).
Sözleşmedeki kahraman bütçesi 1.500–5.000 üçgen: Kenney **20× altında**,
Quaternius **1,05–2,2× üstünde** (King 11.108 ile en ağır ihlal).

### Pürüzlülük — ölçülebilir "ayrı malzeme dünyası"

Paketler yüzeylerini üç ayrı sabitle tanımlıyor:

| değer | paketler | anlamı |
|---|---|---|
| **1,00** | Kenney'in tamamı (buildings, commercial, market, nature, roads, vehicles, parkour) | tamamen mat, hiç parlama yok |
| **0,50** | city, props2, pickups, obstacles (karışık) | yarı parlak |
| **0,69** | Quaternius humans, interior, q_env | ayrı bir yarı-mat |

Tek bir sahnede üç ayrı yüzey yasası çalışıyor. Işık bunların üçüne birden
farklı tepki veriyor — "yapıştırılmış" hissinin fizik kaynağı bu.

### Ölçek kaçağı

`bibo-dash/assets/models/q_env/`: aynı klasörde sınır kutusu **0,15 m ile 422,07 m**
arasında. Tek bir klasör 2.800 kat ölçek aralığı taşıyor.

---

## 3. SES — yükseklik ve tını

Her dosya 22.050 Hz mono çözüldü; spektral centroid (tını parlaklığı), RMS ve
kroma→ton merkezi ölçüldü.

### Oyun içi yükseklik uçurumu

| oyun | en sessiz kategori | en yüksek kategori | **fark** |
|---|---|---|---:|
| card-royale | casino −27,3 dBFS | jingles −11,1 | **16,2 dB** |
| okey-classic | casino −27,3 | jingles −12,9 | **14,4 dB** |
| bibo-market | impact −18,5 | jingles −11,1 | **7,4 dB** |
| night-hunt | (tek klasör) −20,3 | −2,5 | **17,8 dB** |

16 dB, algılanan yüksekliğin yaklaşık **3 katı** demek. Oyuncu bir UI sesinden
bir jingle'a geçtiğinde ses patlıyor. **Hiçbir oyunda `default_bus_layout.tres` yok** —
yani kategori başına seviye, ducking ve limiter mimarisi hiç kurulmamış.

### Tını uçurumu

| oyun | iki uç kategori | centroid |
|---|---|---|
| bibo-tumble | sfx 259 Hz ↔ jingles 2.212 Hz | **8,5×** |
| okey-classic | impact 1.013 Hz ↔ casino 4.415 Hz | **4,4×** |
| card-royale | music 1.269 Hz ↔ casino 4.415 Hz | **3,5×** |

`ui2` tek başına 347–7.306 Hz arasına yayılıyor: tek bir arayüz ailesi içinde
tok bir "tak" ile tiz bir "ziiing" yan yana duruyor.

### Ton merkezi — bibo-market'in 10 müzik parçası

`B, D, C, G, A, C, C, D, E, G` → **yedi farklı ton**.
Jingle'lar ayrıca `B, E, C, D`. Bir bölgede G'de müzik çalarken D'de bir jingle
girince ikisi çakışıyor. okey-classic'in 86 jingle'ı pratikte **12 tonun tamamına** yayılı.

---

## 4. İÇERİK — ses ve anlam birbirinden bağımsız

`bibo-market/data/content/sesler.json` 24 birleşme zincirinin her birine bir
Kenney ses ailesi atıyor. Eşleşme rastgele:

| zincir | ürün | çalan ses | ne duyuluyor |
|---:|---|---|---|
| 1 | **Tohum** | `footstep_grass` | çimende **yürüyen biri** |
| 4 | **Turp** | `footstep_carpet` | halıda **yürüyen biri** |
| 5 | **Kereviz Sapı** | `footstep_snow` | karda **yürüyen biri** |
| 8 | **Lolipop** | `impactGlass_light` | **cam kırılması** |
| 13 | **Çubuk** | `impactBell_heavy` | **çan** |

Bir market/merge oyununda iki turbu birleştirince **halıda ayak sesi** çıkıyor.
Ses dosyaları kusursuz (Kenney CC0, temiz kayıt); **eşleşme** anlamsız.
Bu, "içerik ile ses bağımsız" cümlesinin birebir kanıtı.

---

## 5. ANİMASYON — ortak zamanlama sözlüğü yok

178 tween çağrısında **47 farklı süre değeri**:

```
0,04  0,05  0,06  0,07  0,08  0,09  0,10  0,11  0,12  0,13  0,14  0,15  0,16
0,18  0,20  0,22  0,24  0,25  0,26  0,28  0,30  0,35  0,40  0,42  0,45  0,50
0,60  0,70  0,90  1,00  1,03  1,10  1,12  1,15  1,20  1,30  1,60  1,70  2,60 …
```

0,22 (×17) · 0,24 (×4) · 0,26 (×9) · 0,28 (×2) — **dört ayrı değer, gözle aynı süre.**
Bir stüdyo hareket ölçeği 4–6 kademedir (ör. 100/160/250/400/600 ms).

**Easing dağılımı:** `EASE_OUT ×72` · `EASE_IN_OUT ×8` · `EASE_IN ×3`.
`TRANS_BACK ×36` en çok kullanılan — bağlam ayırt edilmeden her yere zıplama eğrisi.

**AnimationTree: sekiz oyunda da 0.** İskelet animasyonu harmanlama (idle↔yürü↔koş),
geçiş süresi, root motion, IK ayak oturtma — hiçbiri yok.
Kenney karakterleri 486 animasyon klibi taşıyor, bunları harmanlayacak katman yok.

---

## 6. ARAYÜZ — 737 bağımsız stil kararı

> **2026-10-31 gün sonu:** göçün BİRİNCİ adımı sekiz oyunda da bitti —
> `tema.tres` 8/8 var ve `project.godot`'a kayıtlı. Bu adım KATMERLİDİR:
> mevcut override'lar daha özgül olduğu için Theme'i ezer, yani hiçbir ekran
> bu kayıtla değişmez. Değişen tek şey, bugüne dek Godot'un varsayılan
> temasını kullanan kontrollerin artık oyunun kendi diline girmesi.
>
> İKİNCİ adım (override'ları kaldırmak) yalnız aurora'da yapıldı: **164 → 63**
> (−101) ve görsel taban DEĞİŞMEDİ — yani 101 stil kararı tek kaynağa
> taşındı ve tek piksel oynamadı. Kalan yedi oyunda bu iş açık ve her biri
> ayrı ayrı görsel doğrulama ister.
>
> ⚠ Dikkat: sayı gün içinde ÖNCE ARTTI (737 → 763), çünkü yeni ekranlar
> (night-hunt donatım, okey kadro satırı, aurora ayarlar) eski alışkanlıkla
> yazıldı. Göç biterken bile yeni override üretiliyor; kapı olmadan bu
> görünmez.

| ölçü | değer | stüdyo karşılığı |
|---|---:|---|
| Theme kaynağı (`.theme`/`.tres`) | **0** → 2026-10-31 gün sonu: **8/8** ✓ | oyun başına 1 |
| `add_theme_*_override()` çağrısı | **737** → gün ortası 763 (artmıştı) → gün sonu **680** | ~0 |
| elle `StyleBoxFlat.new()` | **80** → 2026-10-31: **81** | Theme içinde ~10 |
| farklı font boyutu | **25** | 5–7 kademeli tip ölçeği |

Font boyutları: 14, 15, 20, 22, 24, **26**, 27, 28, 29, 30, 31, 34, 36, 38, 42,
46, **48**, 58, 64, 72, 78, 84, 96, 120, 128 px.
26 ve 48 gerçekten tekrar ediyor (12 ve 10 kez); kalan 23 değer birer ikişer.

---

## 7. ÖLÜ AĞIRLIK — sevk edilen ama kullanılmayan varlıklar

Kod/sahne/JSON taraması (dinamik dizin taraması yok — `DirAccess` yalnız
`user://` ve `assets/fonts` için kullanılıyor, doğrulandı).

### 3B model

| oyun | kullanılan / toplam | oran | en büyük ölü paket |
|---|---:|---:|---|
| **bibo-tumble** | **15 / 566** | **%3** | parkour 3/226 · nature 1/329 |
| bibo-dash | 92 / 639 | %14 | pickups 8/200 · obstacles 57/277 |
| bibo-bash | 145 / 858 | %17 | vehicles **0/156** · nature2 3/318 · roads 4/72 |
| bibo-market | 221 / 335 | %66 | festive 30/99 |

### Ses

| oyun | kullanılan / toplam | oran | tamamen ölü klasör |
|---|---:|---:|---|
| **okey-classic** | **11 / 371** | **%3** | — (hepsi kısmen) |
| aurora-2048 | 17 / 259 | %7 | `digital` **0/63** |
| card-royale | 24 / 166 | %14 | `casino` **0/55** ← kumarhane kart oyununda |
| bibo-bash | 47 / 206 | %23 | — |
| night-hunt | 16 / 16 | **%100** | — (yalnız 16 dosyası var) |

**Toplam ~2.200 ölü dosya.** APK'lar 80–144 MB; Ağustos yedeğindeki aynı oyunlar
28–32 MB idi. Büyümenin ana kalemi kullanılmayan varlık.

night-hunt'ın %100'ü bir başarı değil: **yoksulluk**. 16 ses dosyasıyla tutarlı olmak kolay.

---

## 8. BU ÖLÇÜMÜN SÖYLEDİĞİ

1. **Kalite sorunu değil, karar mimarisi sorunu.** Kenney ve Quaternius varlıkları
   tek tek iyi. Aralarında hiçbir ortak kural olmadığı için yan yana durunca bozuluyor.
2. **Eksik olan altı dosya:** palet · tip ölçeği · hareket ölçeği · Theme · bus düzeni ·
   ses-anlam eşleme kuralı. Altısı da bugün **yok**.
3. **Ölü ağırlık bir fırsat.** %3–17 kullanım demek, küratörlük zaten yapılmış demek —
   sadece yazıya dökülmemiş. Kullanılan 15–221 varlığı tek stile sokmak,
   881'i sokmaktan çok daha küçük bir iş.
4. **night-hunt ve okey-classic ayrı sınıfta.** Biri varlık yoksulu, diğeri
   %97 ölü ağırlık taşıyor. İkisi de "tutarsız" değil — **boş**.

---

*Bu belge ölçümdür, karar değil. Kararlar `docs/STUDYO_STANDARDI.md`'ye yazılacak.*

---

## 9. EK ÖLÇÜM — malzeme ihracatçısı ve metaliklik (2026-10-21)

### Bulgu: metalik malzemelerin tamamı TEK bir ihracatçıdan

Dört 3B oyunun 2.434 glb'sindeki **3.846 malzemenin** `metallicFactor` değeri
ve `asset.generator` alanı okundu.

| glTF ihracatçısı | malzeme | metalik (≥0,5) | oran |
|---|---:|---:|---:|
| **UniGLTF-1.27** | 1.400 | **1.400** | **%100** |
| UnityGLTF | 1.456 | 44 | %3 |
| Khronos Blender I/O v5.1.19 | 645 | 77 | %12 |
| UniGLTF-1.24 | 343 | 0 | %0 |
| Khronos Blender I/O v4.5.48 | 2 | 0 | %0 |

`metallicFactor` 3.846 malzemenin **3.732'sinde açıkça yazılı** — varsayılana
düşen yalnız 114 tane. Yani bu bir eksiklik değil, bir ihracatçı sürümünün
her malzemeye `metallicFactor: 1` yazması.

**Hangi paketler:** yalnız Kenney Nature Kit türevleri —
`bibo-bash/nature2` (329), `bibo-tumble/nature` (329), `bibo-bash/nature` (10),
`bibo-dash/nature` (2). Yani depodaki **her ağaç, kaya, çalı ve mantar ayna gibi.**

### ⚠ DÜZELTME: bu sayı ölü dosyalarla şişmiş

İlk okuma "%40 metalik, karanlığın sebebi bu" idi. **Yanlış.**
Aynı ölçüm yalnız **kodda adı geçen** modeller üzerinden tekrarlandı:

| oyun | tüm malzeme | metalik | oran | **kullanılan malzeme** | **metalik** | **oran** |
|---|---:|---:|---:|---:|---:|---:|
| bibo-bash | 1.298 | 728 | %56 | 237 | 66 | **%28** |
| bibo-tumble | 964 | 695 | %72 | 53 | 8 | **%15** |
| bibo-dash | 1.176 | 89 | %8 | 243 | 7 | **%3** |
| bibo-market | 408 | 9 | %2 | 281 | 9 | **%3** |
| **TOPLAM** | **3.846** | **1.521** | **%40** | **814** | **90** | **%11** |

`bibo-bash/nature2` 318 modelin 3'ünü, `bibo-tumble/nature` 329'un 1'ini kullanıyor.
Metalik ağaçların %99'u zaten ekrana hiç gelmiyor.

**Sonuç:**
- Metaliklik **gerçek ama küçük** bir sorun: ekranda 90 malzeme, hepsi düzeltilebilir
  (saatlik iş). Yalnız **bibo-bash %28 ile anlamlı**.
- **Karanlığın açıklaması DEĞİL.** bibo-market %37 koyu ama yalnız %3 metalik.
  Değer bandı sorununun sebebi başka yerde — ışık kurulumu, `shadow_depth`,
  ortam rengi ve arka plan. Orası ayrıca ölçülecek.
- Ders, hafızadaki kuralın tekrarı: **bir oran görünce önce paydayı sor.**
  Ölü dosyalar üzerinden hesaplanan her yüzde yanıltıcıdır
  (`umuty-olcum-guvenilirligi`, `umuty-olu-varlik-agirligi`).

### Yan bulgu: 37 malzeme ışığı tamamen yok sayıyor

`KHR_materials_unlit` uzantısı 37 malzemede var. Unlit yüzey hiçbir ışıktan,
gölgeden, ambient'ten etkilenmez — yanındaki nesne gün batımında turuncuya
dönerken o sabit kalır. Sayı küçük ama etki doğrudan "bağımsız duruyor" hissi.

---

## 10. IŞIK VE TONEMAP — değer bandının gerçek kaynağı (2026-10-21)

Metaliklik karanlığı açıklamadığı için ışık kurulumu ölçüldü.

| oyun | güneş enerjisi | ambient | tonemap | pozlama | etkin |
|---|---|---:|---|---:|---|
| bibo-bash | 0,78 – 1,30 (4 zaman ön ayarı) | 0,24 – 0,34 | **FILMIC** | **0,75** | 0,59 – 0,98 |
| bibo-dash | 1,10 | 0,42 | **FILMIC** | 1,0 | 1,10 |
| bibo-market | 0,65 | 0,55 | **FILMIC** | 1,0 | 0,65 |
| bibo-tumble | 0,85 | 0,50 | **FILMIC** | 1,0 | 0,85 |
| aurora-2048 · card-royale · night-hunt · okey-classic | — (2B, WorldEnvironment yok) | | | | |

### Okuma

1. **Dört 3B oyunun dördü de `TONE_MAPPER_FILMIC` kullanıyor.** Filmic sinematik
   bir eğridir: üst parlaklıkları bastırır, orta tonları aşağı çeker. Aydınlık
   casual görünüm veren oyunlar tipik olarak Linear ya da yüksek pozlamalı
   AgX/ACES kullanır. Bu **tek tek yanlış değil ama ortak bir karar da değil** —
   dördünde de aynı tonemapper var, altındaki sayılar ise birbirini tutmuyor.

2. **Etkin aydınlık 0,59 ile 1,10 arasında** — neredeyse iki kat fark.
   Ortak bir ışık sözleşmesi yok.

3. **bibo-bash'in 0,75 pozlaması KASITLI ve belgelenmiş.** Kodda şu yazıyor:
   *"0,50 / 0,75 / 1,00 çekildi ve GÖZLE bakıldı; 1,00'de çimen yeşil, meydan
   sıcak… Ölçüm değil göz karar verdi."* Ayrıca `QA_EXPO` / `QA_SUN` ortam
   değişkenleriyle kalibrasyon kancası var. Bu iyi bir pratik — **değiştirilecekse
   aynı yöntemle, gözle, yeniden kalibre edilerek değiştirilir.**

4. bibo-bash'teki `light_energy = 0.16` **dolgu ışığıdır, güneş değil.**
   (İlk okumada güneş sandım — düzeltildi.)

### Sonuç

Değer bandı farkının kaynağı malzeme değil **ışık sözleşmesinin yokluğu**.
Düzeltme tek tek sayı değiştirmek değil: dört oyunun paylaştığı tek bir
`isik_sozlesmesi.tres` (tonemapper + pozlama + güneş/ambient oranı + zaman
ön ayarları) ve onu zorlayan bir kapı. Her değişiklik `QA_EXPO`/`QA_SUN`
kancasıyla gözle doğrulanacak.

---

## 11. BULUNDU VE ONARILDI — 1.290 model var olmayan bir dokuyu arıyordu (2026-10-21)

### Bulgu

2.434 glb'nin **1.290'ı (%53)** `Textures/colormap.png` dosyasına göreli URI ile
başvuruyor ve **o dosya klasörde yok**. Godot dokuyu bulamayınca modeli
renksiz çiziyor.

| oyun / paket | glb | eksik doku |
|---|---:|---:|
| bibo-tumble/parkour | 228 | **228** |
| bibo-market/food2 | 200 | **200** |
| bibo-dash/pickups | 200 | **200** |
| bibo-bash/props2 | 197 | **197** |
| bibo-dash/obstacles | 280 | **168** |
| bibo-bash/vehicles | 157 | **157** |
| bibo-market/festive | 99 | **99** |
| bibo-bash/commercial2 | 41 | **41** |

### Bu, önceki turdaki oynatma bulgusunu birebir açıklıyor

Oynatma turunda bibo-market için şunu yazmıştım:
*"dokuz üründen birini bile tanıyamadım."*
Sebep arka plan kontrastı sanılmıştı. **Gerçek sebep: ürünlerin %96'sı dokusuz
çiziliyordu** — 24 zincirin 21'inde tek bir renkli model yok, kademe 0'dan 9'a
tüm eşyalar gri, ton 0°, doygunluk 0,00.

### Kök neden: araç düzeltildi, paketler yeniden çekilmedi

`tools/assets/fetch.py` içindeki `_glb_only()` filtresinin kendi açıklaması:

> *"KRİTİK: Kenney GLB'leri dokuyu GÖMMÜYOR… İlk sürüm yalnız `.glb` alıyordu ve
> modeller DOKUSUZ (bembeyaz) görünüyordu."*

Yani kusur bir kez bulunmuş ve **araç düzeltilmiş** — ama o filtreyle daha önce
indirilmiş paketler bir daha çekilmemiş. Klasik "aracı düzelttim, çıktıyı
düzeltmedim" boşluğu.

### Onarım — iki yöntem, ikisi de kimlik doğrulamalı

**Kural:** hedef klasördeki bir glb, kaynak pakette **bayt bayt aynı** bulunmadan
hiçbir atlas kopyalanmadı. (Yanlış atlas renkleri bozar.)

1. **Tek paketli beş klasör** (%100 kimlik eşleşmesi) → `Textures/colormap.png` kopyalandı:
   `food2`←food-kit · `festive`←holiday-kit · `vehicles`←toy-car-kit ·
   `commercial2`←city-kit-commercial · `pickups`←food-kit
2. **Karışık üç klasör** → her glb'nin kaynak paketi md5 ile bulundu, glb'nin
   **JSON yığınındaki `images[].uri`** cerrahi olarak paket adlı atlasa çevrildi
   (`colormap_holiday.png`, `colormap_survival.png`, …). **Geometri, malzeme ve
   animasyon dokunulmadı** — Blender'dan geçirmek malzeme adlarını değiştirirdi.
   - `props2` = holiday 99 + survival 78 + mini-arcade 20
   - `obstacles` = graveyard 90 + survival 78 (+ racing-kit 112: doku kullanmıyor, vertex rengi)
   - `parkour` = platformer 153 + castle 75

Kenney'in colormap'leri paket başına **farklı** (yalnız mini-arcade ↔ toy-car-kit aynı),
bu yüzden karışık klasörde tek atlas yeterli değildi.

### Sonuç — ölçüldü

```
URI doku referansi: 1449   EKSIK: 0        (önce: 1290 eksik)
tum glb'ler okunabiliyor — yapi saglam
```

Blender'da gözle doğrulandı: kırmızı elma, yeşil saplı turuncu havuç, yeşil karpuz,
pembe cupcake · kırmızı varil, silindir şapkalı kardan adam, yeşil arcade dolabı,
süslü yılbaşı ağacı, mor hava hokeyi masası · çimen yeşili blok, taş grisi duvar.

**Maliyet:** 7 png kopyası + 593 glb'de JSON yığını yeniden yazımı. Geometri değişmedi.
Tüm glb'ler git'te — `git checkout` ile geri alınabilir.

---

## 12. ONARIM SONRASI CANLI KARE — bibo-market, gerçek motor (2026-10-21)

`tools/qa/capture.py` ile Godot'ta 5 sn çalıştırıldı, 150. kare ölçüldü
(`docs/lookdev/SONRA-bibo-market-doku-onarimi.png`).

**Doku onarımı canlı:** ürünler artık turuncu, sarı, beyaz-kırmızı renklerde —
gri blob değil. Onarım motora ulaştı.

Aynı karede değer bandı bölge bölge ölçüldü:

| bölge | koyu | orta | açık | doygunluk | baskın tonlar |
|---|---:|---:|---:|---:|---|
| tahta (oyun alanı) | %8 | **%87** | **%5** | 0,56 | **180°** · 30° · 210° |
| menü düğmeleri | %50 | %48 | %2 | 0,43 | **240°** · 0° · 300° |
| dükkân (üst bant) | **%71** | %23 | %6 | 0,60 | **0°/30°** · 330° |
| **TÜM KARE** | **%49** | %42 | **%9** | 0,51 | 180° · 30° · 0° |
| **HEDEF (rakip ham kare)** | **%8** | %32 | **%59** | 0,44 | — |

### Üç bulgu, üçü de ölçülmüş

1. **Değer bandı tam ters.** Kare %49 koyu / %9 açık; hedef %8 / %59.
   En ağır bölge **dükkân bandı: %71 koyu.**
2. **Tahtada hiç açık değer yok** — %87 orta tonda sıkışmış, %5 açık.
   "Düz" hissinin sayısal hâli bu: kontrast yok, yalnız tek bir orta bant var.
3. **Tek karede üç ton ailesi:** tahta **180°** (turkuaz) · dükkân **30°** (amber) ·
   menü **240°** (mor). Denetim ajanının bulgusu bağımsız olarak doğrulandı.

Sıradaki iş bu üç sayıyı hedefe taşımak — ve ölçüt artık yazılı.

---

## 13. ÖLÜ KAYIT ANAHTARLARI — içerik veride var, oyunda yok (2026-10-21)

Sekiz oyun denetiminin **beşi bağımsız olarak aynı deseni** buldu: bir kayıt
anahtarı `get_value` ile okunuyor ama hiçbir yerde `set_value` edilmiyor.
Depo genelinde tarandı (`tools/qa/olu_anahtar.py`, karşı sınaması geçiyor):

| oyun | okunan | yazılan | **ölü** | anahtarlar |
|---|---:|---:|---:|---|
| night-hunt | 8 | 4 | **4** | `nh_harita` `nh_silah_1` `nh_silah_2` `titresim` |
| bibo-dash | 22 | 19 | **3** | `music_on` `sfx_on` `titresim` |
| aurora-2048 | 15 | 18 | **2** | `music_vol` `sfx_vol` |
| okey-classic | 4 | 2 | **2** | `okey_masa` `titresim` |
| bibo-bash · bibo-market · bibo-tumble | — | — | 1 her biri | `titresim` · `titresim` · `best_time_0` |
| card-royale | 26 | 26 | **0** | — |
| **TOPLAM** | | | **14** | |

### İki sınıf

**1 — İÇERİK KAPISI (4 anahtar, 2 oyun).** Arkasındaki içerik oyuncuya hiç ulaşmıyor.
- `nh_silah_1/2` okunuyor, yazılmıyor, silah seçim ekranı yok →
  night-hunt'ın **24 silahının 22'si (%91,7) erişilemez**
- `okey_masa` okunuyor, yazılmıyor →
  okey-classic'in **24 botundan 21'i, 8 kadrosundan 7'si erişilemez**

**2 — KALICI OLMAYAN AYAR (10 anahtar, 7 oyun).** Oyuncu ayarı değiştirir,
oyunu kapatır, ayar geri gelir.
- `titresim` **beş oyunda** · `music_on`/`sfx_on` bibo-dash'te
- `music_vol`/`sfx_vol` aurora-2048'de — üstelik **ses seviyesi ekranı hiç yok**,
  değerler kalıcı olarak varsayılanda (0,6 / 0,9) kilitli

### Yanlış pozitif tuzağı — ve nasıl yakalandı

İlk tarama `owned` anahtarını **beş oyunda ölü** gösterdi. Yanlıştı:
`save_bus.gd` içindeki bir **örnek yorum satırı**
(`#  var owned: Array = SaveBus.get_value("owned", ...)`) sayılmıştı.
Kapı artık yorumları ve üç-tırnaklı blokları ayıklıyor, yazma tarafında
`set_value` dışında `set_many({...})` da sayıyor.
İlk sayı 19'du, doğrusu **14**.

**Kapı:** `tools/qa/olu_anahtar.py` · karşı sınama: sahte bir ölü anahtar
enjekte edilip yakalandığı, kaldırılınca temizlendiği doğrulandı.

---

## 14. GÖÇ BAŞLADI — mor menü ailesi elendi (2026-10-22)

Adım 1'in altı karar dosyası üretildikten sonra ilk göç turu.

### Üç bağlama noktası

1. **Proje ayarı** — `gui/theme/custom="res://assets/tema.tres"` beş oyuna
   eklendi. Her `Control` temayı kod değişikliği olmadan devralıyor.
   Mevcut `add_theme_*_override` çağrıları temayı ezdiği için **bu adımda
   hiçbir ekran değişmedi** (kare kare doğrulandı) — yalnız bugüne dek Godot
   varsayılanını kullanan kontroller temaya girdi.
2. **`UiKit` palet kancası** — `static var palet` eklendi. Atanmazsa bugünkü
   davranış aynen sürer (geriye dönük uyumlu).
3. **`main.gd` açılışı** — `UiKit.palet = load("res://assets/palet.tres")`.

### Bulgu: üçüncü renk ailesi PAYLAŞILAN KİTTEN geliyormuş

Denetim "tek karede üç ton ailesi" demişti: tahta 180° turkuaz · dükkân 30°
amber · menü **240° mor**. Morun kaynağı tek tek oyunlar değil,
**yedi oyuna kopyalanmış `ui_kit.gd`** imiş:

```gdscript
_:   # secondary
    top = Color(0.22, 0.19, 0.34, 0.96)   # ton ≈253°
    b.add_theme_color_override("font_color", Color("#EDE7FF"))
```

`apply_button` 4 oyunda 16 yerden çağrılıyor. Yani tek bir dosyadaki üç sabit,
dört oyunun menüsünü paletlerinin dışına çıkarıyordu.

### İkincil düğme tasarımı — bir tur yanlış gitti

İlk düzeltme ikincil düğmeyi `zemin_alt` (= `notr.k100` = **saf beyaz**)
yaptı. Kare alınca görüldü: koyu sahnede beyaz düğmeler bağırıyor. Sebep
yapısal — palet **aydınlık bandı** hedefliyor, sahne henüz koyu (Adım 2
yapılmadı). İkisi faz dışı.

Doğru çözüm nötr değil **vurgu ailesinin derin tonu**: ikincil düğme
birincille *aynı aileden* olmalı (tek renk ailesi kuralı) ama değer olarak
net ayrışmalı. Üç yeni rol eklendi:
`dugme_ikincil` h040.k800 `#906D24` · `_ust` k700 `#B58A33` · `_yazi` k200 `#FFE2A5`

### Ölçülen sonuç

| | menü düğmeleri baskın ton | tüm karede ton ailesi (%8+ alan) |
|---|---|---|
| önce | **240° mor (%63)** | 0° · 30° · 180° · **240°** → **4 aile** |
| sonra | **30° amber (%68)** | 0° · 30° · 180° → **3 aile** |

Kalan 180° turkuaz tahtadır — Adım 2'nin (değer bandı) işi.

### Yan düzeltme: `Tipografi` üçüncü doğruluk kaynağı olacaktı

İlk sürümüm `font_size` literallerini sayıp kendi ölçeğini
(14·19·26·35·48·65·88·120) icat etmişti. İki hatası vardı:

- **Yanlış kanıt.** Ham `font_size` literalleri kuralın kendisi değil, onu
  DELEN istisnalar. Gerçek kural zaten `UiKit.PUNTO` içindeydi ve o da
  sayımla türetilmişti (26→15 kez · 30→13 · 22→9 …).
- **Yanlış birim.** `dokunma_asgari = 48` yazmıştım; oyunlar **720×1280
  tasarım tabanı** kullanıyor ve `UiKit.TOUCH_MIN = 88.0`.

Kaynak `UiKit.PUNTO` ile **8/8 rol birebir** aynı olacak şekilde yeniden
yazıldı. Theme de aynı birime çevrildi: düğme dokunma yüksekliği 90 ≥ 88,
boşluklar ızgaranın katı (16, 8'in katı — önce 22 idi ve kuralı deliyordu).

---

## 15. ADIM 2·3·7 — ışık sözleşmesi, palet rampası, ölü ağırlık (2026-10-22)

### Adım 2 — ışık sözleşmesi · ve BİR ÖNERİMİ GERİ ÇEKTİM

"Tahtayı aydınlat, %49 koyu / %9 açıktan rakip bandına çek" demiştim.
`main.gd`i okuyunca durdum: **koyu tahta kasıtlı ve ölçülmüş bir karar.**
Kodun kendi açıklaması:

> *"Eski albedo `#EADFC8` (parlaklık 0,87) idi; üzerinde duran eşyaların
> parlaklığı 0,45–0,70. Yani oyunun KAHRAMANI zemininden DAHA KOYUYDU…
> Bu projenin en ağır görsel hatası buradaydı."*

Işık havuzu ve dama deseni de ölçümle kaldırılmış (aynı eşya hücreden hücreye
**9,4 kat** parlaklık alıyordu). `figureground.py` bugün **TEMİZ**: 16 figürün
16'sı 3:1 üstünde, ortanca 6,90:1. Önerim çözülmüş bir kusuru geri getirirdi.

Rakip bandı (%8 koyu / %59 açık) **tüm kare** istatistiğidir, oyun yüzeyi
reçetesi değil. `main.gd` doğru sonuca zaten varmış: *"Tonal aralık oyun
alanından değil ÇEVREDEN gelmeli."*

Yapılan: `Isik` kaynak sınıfı + 4 oyuna `isik.tres`. Güneş/ambient **oranı**
1,8–3,2 bandına bağlandı (önce 1,18–2,62 arası dağınıktı); tonemapper ve
pozlama sabitlendi. Tahta rengine dokunulmadı. figure-ground TEMİZ kaldı.

Açık kalan: `figureground` şunu söylüyor ve hiçbir kapı zorlamıyor —
*"ışık çarpanı figürler arasında 3 kattan fazla değişiyor"* (0,99×–4,43×).
Sözleşme eşiği (`azami_isik_carpani = 2.0`) tanımlıyor, kapıya bağlanmadı.

### Adım 3 — palet rampası

`stylized_surface.gdshader`e üç uniform eklendi: `palette_ramp` ·
`palette_mix` (varsayılan **0,0 = kapalı**) · `palette_gamma`. Fragment'te
albedo Rec.709 luminansına indirgenip paylaşılan rampadan yeniden okunuyor.

Rampa **çok duraklı** üretiliyor — tek tonlu rampa her şeyi tek renge indirirdi:
serin k900 → vurgu k700 → **vurgu k500 (imza)** → vurgu k300 → nötr k100.
bibo-market: `#2E546B → #B58A33 → #FFC857 → #FFD98B → #FFFFFF`.

`Stylize.rampa_kur()` kancası 4 oyuna dağıtıldı; bibo-market 0,30 karışımla
bağlandı. **Etkisi sınırlı kaldı** ve sebebi ölçülü: bibo-market'te
malzemelerin yalnız **%19,5'i** stylize'dan geçiyor, 200 mesh bilinçli
`no_stylize` muaf. Rampanın değeri kapsama artmadan görünmez.

### Adım 7 — ölü ağırlık: 119 MB

| oyun | önce | sonra |
|---|---:|---:|
| bibo-dash | 103 MB | **30 MB** |
| bibo-bash | 61 MB | **39 MB** |
| bibo-tumble | 36 MB | **30 MB** |
| bibo-market | 43 MB | **38 MB** |
| okey-classic | 11 MB | **5,1 MB** |
| aurora-2048 | 10 MB | **6,1 MB** |
| card-royale | 18 MB | **15 MB** |
| **toplam** | **~283 MB** | **~164 MB** |

Silinmedi, depo dışına **taşındı** (`/Volumes/ZA/.umuty-olu/`) — geri alma tek `mv`.

#### İki kırılma, ikisi de yakalandı

1. **bibo-bash açılmadı** (337 hata) — ölü varlıkla ilgisi yoktu: rampa
   dağıtırken `stylize.gd`i ezmiş, `renk_oku`/`renk_yaz` fonksiyonlarını
   silmiştim. Commit edilmemişlerdi, git'te de yoktular. Çağrı yerlerinden
   yeniden yazıldı ve paylaşılan kite kalıcı olarak kondu.
2. **bibo-tumble kırıldı** — `load("res://assets/models/nature/tree_%s.glb" % …)`.
   **Biçim dizgisiyle kurulan yol**, regex göremez. Bu tek dosya değil bir
   SINIF: araç düzeltildi (biçim belirteci içeren bir `res://assets/…` yolu
   görülürse o klasörün tamamı kullanılmış sayılır) ve **516 dosya geri alındı**
   — bibo-bash'in yolları ve market modelleri, dört oyunun prosedürel sesi.
   Bunlar açılışta hata vermez, oyun ilerleyince kırılırdı.

Ders: ölü varlık taraması **statik literal aramasıyla güvenilir değil**.
Taşımak (silmek değil) bu yüzden doğru karardı.

**Son durum (o günkü):** sekiz oyun da 0 içe aktarma hatası · 0 çalışma
hatası · 0 ölü varlık. bibo-dash kare farkı onarım öncesi/sonrası **%0,237**.

⚠ **"0 ölü varlık" 2026-10-31'de ÇÜRÜTÜLDÜ.** O beyan o günden beri hiç
yeniden ölçülmedi, çünkü `olu_varlik.py` **hiçbir koşucuya bağlı değil**
(`docs/qa/README.md`'de 0 kez, `release_gate.py`'de 0 kez anılıyor).
Bugünkü ölçüm (`python3 -I tools/qa/olu_varlik.py`):

| oyun | kullanılan | ölü | oran | ölü MB |
|---|---:|---:|---:|---:|
| **bibo-dash** | 130 | **599** | **%18** | **73,2** |
| bibo-market | 406 | 1 | %100 | 0,0 |
| diğer altı | — | 0 | %100 | 0,0 |

Ad tabanlı karşı ölçüm yapıldı (araç `DIR + ad + ".glb"` desenini görmüyor):
638 glb'nin **86'sı** kodda/veride anılıyor, **552'si hiç anılmıyor (46 MB)**.
Yani araç 599 derken 47'sini fazla saymış — `obstacle_skins.gd:21 DIR` ve
`main.gd:47 Q_KOK` ad birleştirmesiyle yüklüyor. Bu, yukarıdaki dersin
("statik literal aramasıyla güvenilir değil") aracın KENDİSİNE uygulanmamış
hâli. `export_filter="all_resources"` olduğu için 103 MB'ın tamamı AAB'ye
giriyor; bibo-dash en yakın oyundan 2,6 kat ağır.

---

## 16. TEST TAKIMI YEDİ DÜŞÜŞ YAKALADI — hepsi benimdi (2026-10-22)

`run_tests.py`: **207/214**. Yedi düşüşün yedisi de bu oturumun değişikliklerinden.
Üç sınıf:

### 1 · Tema ÖLÇÜ veriyordu (4 oyun, `panel_yerlesim.gd`)

Tema `font_size`, iç pay ve kapsayıcı boşluğu veriyordu. Oyunun kendi
biçimlendirmesinden geçmeyen her Control'ün en küçük boyutu değişti; sabit
aralıklı panel düğmeleri **46 px bindi** ve panelden taştı. Tema kapatılınca
0 ihlal, açılınca 20 — deneyle doğrulandı.

**Kural:** *tema RENK verir, ÖLÇÜ vermez.* Ölçüyü `UiKit` sahipleniyor
(`PUNTO` + `apply_button(fs)` + `TOUCH_MIN` ile `custom_minimum_size`).
Tema ikinci bir ölçü kaynağı olunca iki kez uygulanıyor.
Düzeltildikten sonra dört oyun da TEMİZ.

### 2 · Ses benzersizliği TESTLİ bir kısıtmış (`zincir_sesi_check.gd`)

"Aynı malzeme aynı sesi çıkarabilir, bu tutarsızlık değil tutarlılıktır"
demiştim. **Yanlış** — test şunu şart koşuyor:

> *"zincir 7 ve 10 AYNI malzemeyi kullanıyor — kulakta ayırt edilemezler"*

Merge oyununda oyuncu hangi zincirin birleştiğini SESTEN anlamalı; bu bir
tutarlılık değil **okunurluk** kısıtı. Kısıt gereksiz değildi, **eski eşleme
kötüydü**: 26 aile 24 zincire yeter, yeter ki iyi dağıtılsın.

Yeni eşleme **hem benzersiz hem anlamlı** (24/24 ayrı aile, 13 değişti):
Yumurta→`impactGlass_medium` (kabuk çatlaması camsıdır) · Cam Bardak→
`impactBell_heavy` (kristal çınlaması) · Turp→`impactPlank_medium` (sebze
kasası). `footstep_carpet` ve `footstep_concrete` bilerek kullanılmıyor;
kalan üç ayak sesi savunulabilir (tohum→çim, çubuk→tahta, kar tanesi→kar).

### 3 · Ölü varlık taraması ÜÇ yanlış pozitif sınıfı üretti (bibo-dash)

Önce biçim dizgisi (`tree_%s.glb`), sonra glb'nin kendi doku bağımlılığı
(`billboardLow_tankcoBanner.png`), sonra düzeltmeden sonra bile kalan 665 hata.
**bibo-dash tamamen geri alındı** (1171 dosya).

**Net kazanç 283 MB → 244 MB (39 MB), 113 MB değil.**
Doğrulanmış 39 MB, testleri kıran 113 MB'dan iyidir.

---

## 17. PALET RAMPASI FİGÜR-ZEMİN İLE ÇATIŞIYOR — ölçüldü, kapatıldı (2026-10-22)

Rampa bağlandıktan sonra `figureground.py` **TEMİZ'den DIKKAT'e** düştü.
Karışım süpürüldü:

| karışım | en düşük kontrast | ortanca | sonuç |
|---:|---:|---:|---|
| **0,00** | **3,67:1** | 6,90:1 | ✓ 16/16 |
| 0,10 | 3,13:1 | 5,28:1 | ✓ 16/16 (pay yalnız 0,13) |
| 0,18 | 2,59:1 | 4,01:1 | ✗ 7/16 düştü |
| 0,30 | 1,82:1 | 2,53:1 | ✗ **10/16 düştü** |

### Sebep yapısal, ayar değil

bibo-market'in figür-zemin ayrımı **ton karşıtlığına** dayanıyor: tahta ~193°,
eşyalar ~20–40°. Bu `_build_board`'da ölçümle seçilmiş bir karar
(*"Yeni ton ~193°, yani eşyaların gerçek karşıtı. Ayrım artık hem değerde
hem tonda."*). **Tek aileli rampa her şeyi aynı tona çekince o karşıtlığı
siliyor** — yani rampa, tahtanın varlık sebebini yok ediyor.

0,10'da geçiyor ama payı 0,13 ve kazanılan bütünlük gözle zor seçiliyor.
0,54 kontrast karşılığında alınacak bir kazanç değil.

### Karar: katman KAPALI, altyapı duruyor

Rampa **0,0** ile bağlı; shader uniform'u, üretici ve kanca yerinde.
Doğru çözüm kapatmak değil **ton koruyan bir sürüm** yazmak: yeniden eşleme
aile İÇİNDE kalmalı (shade/tint normalizasyonu), tonu değiştirmemeli.
Gerekçe `main.gd`de ölçüm tablosuyla birlikte yazılı.

### Ders

"En büyük tek kazanç" diye gelen bir öneri, bu depoda üçüncü kez başka bir
ölçülmüş kararla takasa girdi. Kural artık yazılı:
**bir görsel katman açıldıktan sonra `figureground.py` koşturulmadan
"çalışıyor" denmez.**

---

## 18. DEĞER BANDI KAPALI BİR SİSTEM — beş kol ölçüldü (2026-10-22)

Sahibi "görünür iş" dedi, bibo-market'in değer bandına girdim. **Beş ayrı kol
denendi; beşi de ölçülmüş bir sınırda.**

### Önce: ölçtüğüm sayılar yanlıştı

`main.gd:1040`'ta `sun.light_energy = 0.65` yazıyor ve tonemap varsayılanı
okudum. **Üçü de üç satır sonra eziliyor:**

```gdscript
ArtDirector.grade(env, 0.54)      # pozlamayı 0.54 YAPAR (benim 1.0'ımı siler)
ArtDirector.key(sun, 1.20)        # güneşi max(mevcut, 1.20) YAPAR
# grade() içinde:  if env.ambient_light_energy > 0.32: → 0.32   ← AMBIENT TAVANLI
```

Gerçek değerler: **pozlama 0,54 · güneş 1,20 · ambient 0,32 tavanlı.**
`Isik` sözleşmem gereksiz bir dördüncü katmandı ve yazdığı her şey siliniyordu.
Depoda ışığı zaten `ArtDirector` sahipleniyor.

Pozlama oyun başına: bibo-tumble **0,46** · bibo-market **0,54** · bibo-dash **0,58**.

### Beş kol, beşi de sınırda

| kol | sonuç |
|---|---|
| **1 · tahtayı aydınlat** | Eski açık tahta "projenin en ağır görsel hatası"ymış; figür-zemin çöküyor. Kodda 80 satır gerekçe. |
| **2 · palet rampası** | 16 figürün 10'unu 3:1 altına düşürdü. Tahtanın tonu eşyaların karşıtı; rampa karşıtlığı siliyor. |
| **3 · ambient** | **0,42 → 2,50 yaptım: koyu %46 → %46.** Hiç değişmedi — `AMBIENT_MAX = 0.32` tavanı var. |
| **4 · pozlama** | 0,54→1,00: koyu %46→%35, açık %13→%28 — **hedefin (%15/%45) hâlâ uzağı**, ve 0,85'ten sonra kapı kırılıyor (2,81:1). |
| **5 · yayıcı dekor** | Kodda: *"denendi ve yanlış çıktı — dekor kahraman bandına tırmanıp ürünlerle yarıştı."* Sahnede 766 yüzeyin 6'sı yayıcı. |

### Bölge ölçümü sorunu tam yerinden gösteriyor

| bölge | alan | koyu | |
|---|---:|---:|---|
| üst şerit (3B) | %8 | **%100** | işlevi yok |
| tabela (UI) | %12 | **%89** | **pozlamaya bağışık** — UI tonemap'ten sonra çizilir |
| dükkân duvarı | %8 | %42 | |
| **TAHTA (oynanış)** | **%39** | **%9** | **rakip hedefi %8 — zaten tutuyor** |
| alt dekor | %11 | %66 | |
| düğme bandı (UI) | %22 | %29 | açık %50 — iyi |

**Oyun yüzeyi karanlık değil, hedefte.** Karanlığın tamamı çevreden
(%31 alan) ve onun %12'si pozlamaya bağışık UI.

Tahtanın sorunu koyuluk değil **düzlük**: %79 orta ton, %13 açık —
kontrast tek bantta sıkışmış.

### Sonuç: bu bir ayar değil, bir SANAT YÖNÜ kararı

bibo-market'in figür-zemini şu mantık üstüne kurulu:
**tahta sessiz orta ton, eşyalar en parlak şey.** Rakip bandı (%59 açık)
bunun tersini gerektirir: **aydınlık zemin, eşyalar doygunluk ve konturla
okunur.** İkisi aynı anda olmaz.

Yani rakip bandına geçmek bir parametre değil, oyunun aydınlatma kavramını
"gece dükkânı, eşyalar parlar"dan "gündüz dükkânı, eşyalar konturla okunur"a
**çevirmek** demek. Sahibinin kendi cümlesiyle: *"gerekirse kökten yeniden."*

Bu bir gün-blok işi değil; ve bir karar, bir ölçüm değil.

---

## 19. GÜNDÜZ DÖNÜŞÜMÜ — denendi, ölçüldü, geri alındı (2026-10-22)

Sahibi "kökten yeniden" dedi. Üç adımda denendi ve her adım ölçüldü.

| adım | KARE koyu/açık | TAHTA koyu/açık | figür-zemin |
|---|---|---|---|
| gece (başlangıç) | %46 / %13 | %11 / %12 | ✓ 16/16 · en düşük 3,67:1 |
| 1 · tahta `#3F5A63`→`#CFE0E4` | %45 / %13 | %8 / %12 | ✓ 16/16 |
| 2 · + `ArtDirector` kelepçeleri kalktı | %36 / %27 | **%1 / %45** | ✗ **9/16 düştü** |
| 3 · + `value_scale` gündüz bandı | — | tahta **BEYAZA PATLADI** | ✗ **16/16 düştü** |
| **hedef (rakip)** | **%8 / %59** | — | — |

### Ne öğrenildi

**Adım 1 tek başına işe yaramaz.** Albedo 0,89 ekranda 0,38 çiziliyor; pozlama
0,54 ve `AMBIENT_MAX = 0.32` tavanı onu eziyor. Renk değiştirmek yetmiyor,
kelepçeler kalkmalı.

**Adım 2 oyun yüzeyini gerçekten gündüze taşıdı** — tahta %1 koyu / %45 açık,
hedefe çok yakın. Yani yön DOĞRU ve ulaşılabilir.

**Adım 3 asıl eksik parçayı gösterdi:** eşya renkleri `value_scale`den değil
**ÜRÜN KATALOĞUNDAN** geliyor (240 ürün / 24 zincir). Bant çevirmesi yalnız
zemini çevirdi; eşyalar parlak kaldı, zemin beyaza patladı, kontrast çöktü.

### Eksik parça büyük ve belirli

Aydınlık zeminde okunurluk parlaklıkla değil **doygunluk + kontur** ile taşınır
(WCAG 1.4.11 görsel sınırı açıkça kabul eder). Bunun için gereken:

1. **240 ürünün değer/doygunluğu tersine tasarlanmalı** — bugün parlak ve orta
   doygun (albedo 0,17–0,41, ekranda 0,37–0,87); gündüzde orta-koyu ve çok
   doygun olmalı.
2. **`figureground.py` konturu ölçmeli.** Bugün saf parlaklık oranı ölçüyor ve
   kontur figür maskesine girip ortalamayı aşağı çekiyor — yani konturlu
   tasarımda yanıltıcı sayı veriyor. WCAG'e uygun ölçüm:
   `max(dolgu↔zemin, min(kontur↔zemin, kontur↔dolgu))`.
3. Tahta değeri klipslenmeden ~0,78'e oturtulmalı.

### Bırakılan altyapı — üçü de VARSAYILAN KAPALI

| parça | nerede | varsayılan |
|---|---|---|
| kontur geçişi (ters yüz, `next_pass`) | `shaders/kontur.gdshader` + `Stylize.kontur_kur()` | kalınlık 0 |
| oyun başına ambient tavanı | `ArtDirector.ambient_tavan` | 0 = eski sabit 0,32 |
| gündüz değer bandı | `ValueScale.kip = "gunduz"` | `"gece"` |

Kontur `next_pass` ile eklenir — ana malzemeye dokunmaz, bu yüzden
`StandardMaterial3D` bekleyen sistemleri körleştirmez (depo dersi).

**Depo gece hâline döndürüldü: figure-ground TEMİZ (16/16).**
Gerekçe ve ölçüm tablosu `main.gd` içinde `_build_board`a yazıldı.

---

## 20. KAPIYA KONTUR ÖĞRETİLDİ — cetvel artık doğru şeyi ölçüyor (2026-10-22)

Gündüz dönüşümünün önkoşuluydu: `figureground.py` **salt dolgu–zemin parlaklık
oranı** ölçüyordu. Aydınlık zeminli bir tasarımda okunurluğu kontur taşır ve
**WCAG 1.4.11 bunu açıkça kabul eder** — bir bileşen görsel SINIRIYLA da
kontrast şartını karşılayabilir. Eski ölçüm konturu figür maskesine katıp
ortalamayı aşağı çekiyordu, yani konturlu tasarımda yanıltıcı sayı veriyordu.

### Yeni ölçüm

Değişen piksel haritası iki aşamalı aşındırmayla **çekirdek** ve **kenar bandı**
(dış 2 px) olarak ayrılıyor:

```
etkin = max( dolgu↔zemin ,  min(kontur↔zemin, kontur↔dolgu) )
```

`min` zorunlu: bir sınırın geçerli olması için HEM zeminden HEM dolgudan
ayrışması gerekir. Rapora `kontrast_dolgu`, `kontrast_kontur` ve
`kontur_piksel` alanları eklendi.

### Karşı sınama

| durum | en düşük | ortanca | en yüksek | sonuç |
|---|---|---|---|---|
| eski araç, kontur yok | 3,67 | 6,90 | 8,74 | ✓ 16/16 |
| **yeni araç, kontur yok** | **3,06** | 7,37 | 9,40 | ✓ 16/16 |
| yeni araç, kontur 0,022 | 3,17 | 7,32 | 9,40 | ✓ 16/16 |
| **gündüz, kontur YOK** | — | — | — | ✗ **9/16 düştü** |
| **gündüz + kontur** | 1,68 | 3,16 | 5,36 | ✗ **6/16 düştü** |

Sayılar hafif kaydı (3,67→3,06) çünkü aşındırma kenar yumuşatma piksellerini
çekirdekten çıkarıyor — **daha katı** bir ölçüm, ve hâlâ 16/16 geçiyor.
Kontur açılınca kapı krediyi veriyor (3,06→3,17) ve gündüz tasarımında
düşen figür **9'dan 6'ya** iniyor. Cetvel çalışıyor.

### Gündüzün kalan engeli ölçüldü

Eşya renkleri `value_scale`den DEĞİL **modelin kendi dokusundan** geliyor
(Kenney colormap). Palet rampası doğru araç ama ulaşamıyor:

```
ölçüldü: 16 figür · ShaderMaterial 18 yüzey · StandardMaterial3D 39 yüzey
```

Yani eşya yüzeylerinin yalnız **üçte biri** stylize'dan geçiyor; rampa
karışımı 0,70 yapıldığında ölçüm **hiç değişmedi** (1,68/3,16/5,36 birebir aynı).

**Gündüz için sıradaki iş net:** stylize kapsamasını eşyalarda %100'e çıkarmak.
O olmadan ürün paleti çevrilemez, çevrilemeyince aydınlık zemin okunmaz.

**Depo gece hâlinde: figure-ground TEMİZ (16/16).**

---

## 21. GÜNDÜZ ZİNCİRİ TAMAMEN ÇÖZÜLDÜ — altıncı kol da ölçülmüş bir karar (2026-10-22)

Gündüzün kalan engeli "stylize kapsaması" sanılmıştı. 57 eşya yüzeyi sayıldı:

| | sayı | neden |
|---|---:|---|
| ShaderMaterial (çevrilmiş) | 18 | — |
| saydam | 16 | tasarımen atlanır |
| yayıcı | 1 | ışık kaynağı gölgelenmez |
| unshaded | **0** | hipotez yanlıştı |
| **düz Standard, çevrilmemiş** | **24** | ← araştırıldı |

Gecikmeli `apply_tree` yeniden koşturuldu: **0 çevirdi.** Zamanlama değil.

### Sebep: eşyalar BİLEREK muaf

`main.gd` `_hero_pass()` içinde:

```gdscript
n.add_to_group("no_stylize")
```

Gerekçesi aynı yerde yazılı ve ölçülmüş:

> *"ÖLÇÜLDÜ (figureground.py, 2026-09-30): stilize kancası açılıp eşyalar da
> çevrilince figür/zemin başarısızlığı **1/16 → 5/16**, en düşük oran
> 2.83 → 2.36'ya düştü… Değeri ölçümle kontrol edilen bir yüzey, o kontrolü
> iptal eden bir aydınlatma modeline giremez."*

Yani palet rampasının eşyalara ulaşamaması bir kusur değil, **ölçülmüş bir
tasarım kararı**. Altıncı kol da kapalı.

### Ve ikinci engel: band içi konum SABİT

```gdscript
var t: float = clampf(0.72 + float(tier) * 0.048, 0.72, 0.98)
```

`ValueScale.kip = "gunduz"` bandın ARALIĞINI değiştiriyor ama bu satır band
İÇİNDEKİ konumu sabitliyor ve 0,72 tabanı ölçümle seçilmiş
(*"T1 eşya bandın alt ucunda kalınca tahtayla arasındaki WCAG oranı 2,3:1'de
takılıyordu"*). Gündüz dönüşümü bu sabiti de çevirmek zorunda.

### Gündüz dönüşümünün TAM listesi (artık eksiksiz)

1. `ArtDirector.ambient_tavan = 0.85` + `grade(env, 0.95)` — **hazır**
2. tahta albedo açık + **klipslenmeden** (`#CFE0E4` beyaza patlıyordu)
3. `ValueScale.kip = "gunduz"` — **hazır**
4. `_hero_pass`'in `0.72 + tier*0.048` tabanı aşağı çevrilmeli ← **yeni**
5. eşyaların `no_stylize` muafiyeti kaldırılmalı VEYA kontur onların üstüne
   ayrı uygulanmalı ← **yeni, ve ölçülmüş bir kararı geri almak demek**
6. `Stylize.kontur_kur(0.022)` — **hazır**
7. kapının kontur farkındalığı — **hazır ve karşı sınaması geçti**

Yedinin dördü hazır, üçü açık. Açık olan üçü birbirine bağlı: eşya değeri,
muafiyet ve tahta klipslenmesi aynı anda çözülmeli.

**Depo gece hâlinde: figure-ground TEMİZ (16/16).**

---

## 22. GÜNDÜZ DÖNÜŞÜMÜ — yedi parça tamamlandı, yakınsamadı (2026-10-22)

Önceki turda eksik görünen üç parça da yazıldı ve ölçüldü.

### Yapılanlar

**`Stylize.kontur_ekle()`** — konturu ÇEVİRMEDEN ekler. Eşyalar
`_hero_pass` içinde bilerek `no_stylize`; o ölçülmüş kararı bozmadan
`next_pass` ile görsel sınır eklenir. Gece hâlinde doğrulandı: kontur
eşyalara ulaşıyor, kapı 16/16 TEMİZ kalıyor (ortanca 7,37→6,13 — kapı
konturu ayrı sayıyor).

**Bandlar geometrik kısıttan yeniden hesaplandı.** İlk gündüz bandım
(KAHRAMAN 0,32–0,56) ölçümle elendi: kontur dolgudan ayrışamıyordu (min 1,9:1).
Doğru hesap — zemin b, eşya i, kontur o doğrusal parlaklıkta:
`(b+0,05)/(o+0,05) ≥ 3` ve `(i+0,05)/(o+0,05) ≥ 3`.
b=0,60 → o ≤ 0,167 → i ≥ 0,40. Yani **eşya zeminden yalnızca BİRAZ koyu
olmalı**; ayrımı doygunluk ve kontur yapar. Band KAHRAMAN 0,56–0,74'e alındı.

**`_hero_pass`'in `0.72 + tier*0.048` sabiti değiştirilmesi GEREKMİYOR** —
`band()` onu bandın İÇİNDE konum olarak kullanıyor (`v = lerp(v_alt, v_ust, t)`),
yani band tablosu değişince eşya değeri de değişiyor. Önceki turdaki
"madde 4" çıkarımım yanlıştı.

### Sonuç: yakınsamadı

Altı kombinasyon denendi (pozlama 0,70/0,80/0,90 × kontur `#4A4038`/`#3A3028`):

| | tahta açık | klipsleme | en düşük kontrast |
|---|---|---|---|
| hepsi | %95–96 | **%29–30** | **1,26–1,44:1** · ✗ 16/16 |

Üç şey birden sabit kaldı:
- **Tahta rengi hiç etkilemiyor** — `kip="gunduz"` bandı dayatıyor, hex eziliyor
  (sistem doğru çalışıyor, benim müdahalem geçersiz)
- **%29 klipsleme pozlamadan bağımsız** — başka bir yerde doyuyor
- **Kontur kredisi gelmiyor** — küçük eşyalarda kenar bandı 12 pikselin altında
  kalıyor olabilir (ölçülmedi)

### Dürüst sonuç

Gündüz dönüşümü **parametre ayarıyla yakınsamıyor.** Yedi parçanın yedisi de
yazıldı, her biri tek tek doğrulandı, birlikte çalışmadı. Bu oyunun görsel
sistemi kendi içinde kapalı: figür-zemin parlaklık farkına kurulu ve o farkı
üreten şey tahtanın koyu olması.

Rakip bandına geçmek **sahnenin yeniden kurulmasını** gerektiriyor — tahta,
eşya modelleri, dekor ve aydınlatma birlikte tasarlanarak. Parametre değil,
yapım işi.

**Depo gece hâlinde: figure-ground TEMİZ (16/16).**
Bir yan hata yakalandı ve düzeltildi: geri alma regex'i tahta yerine TEZGÂH
rengini vurmuştu (`cmat` `#4A5238` → yanlışlıkla `#3F5A63`), geri alındı.

---

## 23. ADIM 4 — temas gölgesi üç oyuna taşındı (2026-10-23)

Sayıldı: `_contact_shadow` yalnız **bibo-market**'te vardı; bibo-bash,
bibo-dash ve bibo-tumble'da **0 çağrı**. Üç oyunda da nesneler zeminin
üstünde yüzüyordu.

`TemasGolge` paylaşılan modüle çıkarıldı (`temas_golge.gd`) ve boyut artık
nesnenin **kendi AABB'sinden** geliyor (araştırmanın önerisi: yarıçap =
0,75 × XZ sınır kutusu). bibo-market'teki iki ölçülmüş tuzak korundu:

1. **Disk ZEMİNDİR, figür değil** — `qa_zemin` grubuna girer; figür–zemin
   sondası ikinci geçişte onu görünür bırakır. Yoksa gölgenin pikselleri
   "figür" sanılır ve yüzey kendi gölgesiyle kıyaslanır.
2. **Sahte gölge gerçek gölge çizdirmez** — disk zaten gölgenin kendisi
   (ölçüldü: 19 disk × 2 geçiş = 36 bedava çizim çağrısı).

Bağlandı: bibo-bash oyuncu · bibo-dash koşucu · bibo-tumble oyuncu.
Üç oyun da 0 derleme/çalışma hatası.

### ⚠ Görsel doğrulama YAPILAMADI

bibo-tumble'ın yakalanan karesi **menü sahnesi** ve oradaki koşucu
`player_tumble.gd` örneği değil (menüde ayrı bir figür var). Ayak bölgesi
büyütülüp bakıldı: disk görünmüyor — ama bu karede zaten görünmemesi
bekleniyor.

Bağlantı yapıca doğru (çağrı rig takıldıktan hemen sonra, hata yok), ama
**oynanış karesinde görülmedi.** bibo-market'te aynı mekanizma çalışıyor ve
görünüyor; bu üçünde doğrulama açık kaldı.

NPC'lere eklenmedi: `npc_actor.gd`deki `HUMAN_RIG.attach` çağrısı **yorum
satırı** — eski bir yaklaşımın belgesi, NPC'ler o yoldan geçmiyor.

---

## 24. Adım 6b — ses bus'larının FİİLEN çalıştırılması (2026-10-23)

### Başlangıç durumu: altı bus tanımlı, dördü boş

`default_bus_layout.tres` sekiz oyunda yüklüydü ve `bus.py --kapi` her
kategorinin hedef LUFS'unda olduğunu söylüyordu. İki kapı da yeşildi. Ama
oyunlardaki ses oynatıcılarının **tamamı** `"Music"` ya da `"SFX"`e gidiyordu:

| oyun | Music | SFX | Ambiyans | Jingle | UI | Vox |
|---|---|---|---|---|---|---|
| sekiz oyun toplamı | 9 | 16 | **0** | **0** | **0** | **0** |

Yani kurulan karışım hiyerarşisi, hesaplanan trim'ler ve Music üzerindeki
yan-zincir kısma (ducking) **fiilen çalışmıyordu**. Kısma `sidechain = "SFX"`
dinliyordu: arayüz tıklaması müziği kısıyor, jingle (asıl kısması gereken ses)
hiç kısmıyordu.

### Ölçerken çıkan ÜÇ ayrı kusur

**(a) Kaydırıcı ölçülmüş trim'i siliyordu.** Yedi çağrı yerinin hepsi
`AudioServer.set_bus_volume_db(idx, linear_to_db(v))` yazıyordu. Bu çağrı
bus'ın mevcut değerini değiştirmez, **siler**. bibo-market'te SFX trim'i
+5.0 dB; oyun açılır açılmaz üzerine 0 dB yazılıyordu. Düzen yükleniyordu,
ayar işliyordu, hata yoktu — yalnız LUFS ölçümü boşa gidiyordu.

**(b) İki oyunda SFX bus'ı düzende HİÇ YOKTU.** aurora-2048 ve card-royale'in
tek bir SFX kategorisi dosyası yok (hepsi ui/ ve jingles/ altında), bu yüzden
yazıcı o bus'ı üretmiyordu. Ama iki oyunun da ses kaydırıcısı `"SFX"` arıyor:
`_ensure_bus("SFX")` düzenin **dışında** ölçülmemiş bir bus açıyordu ve Duck
efektinin yan-zinciri ona bağlanamıyordu.

**(c) Alt bus'lar Master'a gitse kaydırıcının dışında kalırdı.** Yönlendirmeyi
yapıp alt bus'ları Master'a bağlasaydım, kullanıcı efekt sesini kıstığında
ambiyans · jingle · arayüz · vokal **kısılmazdı**. Bu, değişikliğin kullanıcıya
doğrudan zarar vereceği tek yerdi; yönlendirmeden önce fark edildi.

### Kurulan hiyerarşi

```
Master ← Music  (Duck, yan-zincir SFX)
Master ← SFX ← Ambiyans · Jingle · UI · Vox
```

SFX artık **efekt ana bus'ı**: kaydırıcı ona yazar, dördü birden kapsar. SFX
her zaman üretilir, o kategoride dosya olmasa bile.

⚠ **Alt bus trim'leri GÖRELİ.** Ses SFX'ten geçerek çıktığı için onun trim'ini
bir kez daha yer. `alt_trim = (hedef − ölçülen) − sfx_trim`.

### Yazılan kod

| dosya | iş |
|---|---|
| `shared/.../ses_bus.gd` (`SesBus`) | yol → bus eşlemesi, `bus.py::bus_of` ile birebir; `ACIK` haritası ad kuralının göremediği dosyalar için |
| `shared/.../ses_seviye.gd` (`SesSeviye`) | kaydırıcı tabana **eklenir**; taban ilk yazmadan önce bir kez yakalanır |
| `tools/qa/bus.py` | hiyerarşiyi yazar, SFX'i her zaman üretir, göreli trim hesaplar, `ACIK` geçersiz kılma |
| `tools/qa/play.gd` | `QA_BUS=1` ile bus trafiği + atama doğruluğu örnekleyici |
| `tools/qa/bus_trafik.py` | yeni kapı |

Yönlendirme iki biçimde: **sabit akışlı havuzlarda kurulumda**
(`pl.bus = SesBus.bus(p)` — market/dash/tumble, her yuva tek dosyaya bağlı),
**paylaşımlı havuzlarda çalma anında** (`SesBus.yonlendir(p)` — aurora, okey,
card-royale, bash, market zincir havuzu).

### Doğrulama

Kapıyı ilk yazdığımda ölçütü "her bus trafik taşımalı" koymuştum ve
bibo-market **0/1 KIRMIZI** verdi: `taranan oynatıcı örneği=0`. Sebep
yönlendirme değil, **bayat içe aktarmaydı** — yeni `class_name`'ler
`global_script_class_cache.cfg`'de yoktu, `main.gd` ayrıştırma hatasıyla
düşüyordu. Sekiz projede `--import` sonrası çalıştı.

Ölçüt sonra ikiye ayrıldı, çünkü ilk hâli yanlış soruyordu:

* **atama doğruluğu** — akışı olan her oynatıcı için ölçülebilir, oynanışın
  nereye ulaştığından bağımsız. **Kapı budur.**
* **trafik** — 22 saniyelik rastgele oturumda birleşme hiç olmayabilir, jingle
  hiç çalmaz. Bilgi olarak yazılır, kapıya dahil değildir.

Sekiz oyun, gerçek girdi hattıyla (`Input.parse_input_event`) oynanan oturum:

| oyun | taranan örnek | uyumsuz | yeni bus'larda yakalanan trafik |
|---|---|---|---|
| aurora-2048 | 5.584 | **0** | UI 104 |
| bibo-bash | 2.255 | **0** | Ambiyans 273 |
| bibo-dash | 6.925 | **0** | UI 7, Jingle atandı |
| bibo-market | 5.997 | **0** | Ambiyans 96, UI 18, Jingle atandı |
| bibo-tumble | 6.410 | **0** | Ambiyans 249, Jingle 89, Vox 29 |
| card-royale | 4.960 | **0** | UI 927 |
| night-hunt | 1.860 | **0** | Ambiyans 599 (önce hepsi Master'a gidiyordu) |
| okey-classic | 491 | **0** | SFX 357 |

Kök taramaya geçildikten sonra yeniden ölçülen nihai tablo:

| oyun | uyumlu örnek | uyumsuz | çalma örneği |
|---|---|---|---|
| aurora-2048 | 6.013 | **0** | 844 |
| bibo-bash | 2.255 | **0** | 568 |
| bibo-dash | 6.925 | **0** | 116 |
| bibo-market | 5.997 | **0** | 339 |
| bibo-tumble | 6.410 | **0** | 648 |
| card-royale | 5.580 | **0** | 2.353 |
| night-hunt | 1.860 | **0** | 871 |
| okey-classic | 491 | **0** | 356 |
| **toplam** | **35.531** | **0** | **6.095** |

**8/8 TEMİZ.** Ayrıca sekiz oyunun hepsinde `BUS_SEVIYE_ILK` ile
`BUS_SEVIYE_SON` birebir aynı — yani oturum boyunca hiçbir kod düzenin
ölçülmüş tabanını ezmedi.

### Sıkılaştırılmış kapıyla son koşu

Denetim düzeltmelerinden sonra (ölçüte `çalma > 0` ve taban karşılaştırması
eklendi, night-hunt'ın 2D havuzu da yönlendirildi, bibo-bash'in vokali
bağlandı) sekiz oyun yeniden koşuldu:

**36.210 uyumlu örnek · 0 uyumsuz · 0 taban sapması · 6.441 gerçek çalma ·
8/8 TEMİZ.**

Taban denetimi karşı sınandı: bibo-market'in UI bus'ına çalışma anında
0,0 dB yazdırınca kapı `⚠ TABAN EZİLMİŞ UI: çalışma +0.0 ≠ düzen -6.0 ·
KIRMIZI` dedi; geri alınca temiz.

Trim'in ayardan sağ çıktığı ayrıca ölçüldü (girdi başlamadan alınan anlık
görüntü):

```
bibo-market  SFX=5.0  Music=0.1  Ambiyans=-3.2  Jingle=-5.9  UI=-6.0  Vox=-5.5
okey-classic SFX=5.8  (düzen tabanı 6.7 + 20·log₁₀(0.9) = 5.8 ✓)
aurora-2048  Music=-12.3  (taban 0.1 + 20·log₁₀(0.6) − 8.0 = -12.3 ✓)
```

Düzen değerleriyle birebir. Değişiklikten önce bu satır `SFX=0.0 Music=0.0`
olurdu.

### Ölçüm tuzağı — kapı iki kez yanlış cevap verdi

1. **"0 örnek ama TEMİZ değil"**: ilk koşuda altı bus da boş göründü; sebep
   yönlendirme değil, projenin hiç açılmamasıydı. Sondanın `taranan oynatıcı
   örneği=N` satırını yazması bunu ortaya çıkardı — bu satır olmasaydı
   "yönlendirme çalışmıyor" diye saatlerce yanlış yerde arardım.
2. **"aurora'da bütün bus'lar −80 dB"**: oturumun SONUNDAKİ değere bakıyordum
   ve sonda ekrandaki her düğmeye dokunuyor; **biri SES/SESSİZ düğmesiydi.**
   Kendi testim oyunu susturup sonra "ses yok" diye rapor ediyordu. Çözüm:
   seviye denetimi girdi başlamadan alınan anlık görüntüye bakıyor.

3. **"card-royale'de müzik yok"** — bu bir kusur sandım ve neredeyse öyle
   yazdım. Değildi: örnekleyici `_node`DAN (sahneden) iniyordu, oysa
   **autoload'lar sahnenin çocuğu değil KARDEŞİ** (`/root/AudioBus`).
   card-royale'in `_music`'i autoload'da duruyor, yani taramanın tamamen
   dışındaydı. `root`tan taramaya çevirince `cr_solitaire.mp3` 620 örnekle
   çaldığı görüldü. Sondanın kendisi kör noktası olan bir ölçüm, ölçtüğü
   sistemi suçluyordu.

### Son durum

Kök taramaya geçtikten sonra card-royale: **5.580 örnek · 0 uyumsuz ·
Music 620 çalma (cr_solitaire.mp3) · UI 625 çalma.** Seviyeler:
`Music=-8.8` = taban 0.3 + 20·log₁₀(0.7) − 6.0 ✓, `SFX=-0.9` = 0.0 +
20·log₁₀(0.9) ✓.

### Testin kendisi eski kusuru şart koşuyordu

Tam takım koştuğunda **213/214** verdi; düşen tek test
`bibo-tumble/tests/shell_check.gd`. İddiası şuydu:

```gdscript
absf(AudioServer.get_bus_volume_db(mi) - linear_to_db(0.4)) < 0.1
```

Yani Music bus'ı **tam olarak** kaydırıcı değerinde olmalıydı — bu, tabanın
silinmesini **şart koşmak** demek. bibo-tumble'da Music tabanı +0.5 dB; test
o 0.5'i yok saymayı zorunlu kılıyordu. Kusur teste yazılmıştı.

İddia sözleşmenin tamamını sınayacak şekilde yeniden yazıldı (taban dosyadan
okunur, sabit yazılmaz) ve **yeni bir denetim eklendi**: kaydırıcı 1.0 iken
bus düzendeki ölçülmüş değerinde mi? Eski kodda burası sessizce 0.0'a
düşüyordu.

Karşı sınama: `SesSeviye`'yi eski davranışa (tabanı sil) çevirince
`taban=false · FAIL · çıkış 1`; geri alınca `taban=true · PASS · çıkış 0`.

Düzeltme sonrası tam takım: **214/214 geçti · PASS** (card-royale 72/72 ·
aurora-2048 5/5 · bibo-dash 19/19 · bibo-tumble 19/19 · bibo-market 32/32 ·
bibo-bash 21/21 · okey-classic 21/21 · night-hunt 25/25).

**Desen taraması:** aynı varsayımı kodlayan başka test var mı diye sekiz
oyunun tüm testleri ve `tools/qa/*.gd` tarandı. `get_bus_volume_db` /
`linear_to_db` / `is_bus_mute` geçen tek başka yer
`bibo-dash/tests/ad_pause_check.gd` ve o bus 0'a (Master) bakıyor —
etkilenmiyor.

### Tam kapsam denetimleri

İki iddia hesapla doğrulandı, örneklemeyle değil:

**(A) GDScript ile Python aynı şeyi mi söylüyor?** `SesBus.bus()` mantığı
dosyadan okunup birebir taklit edildi ve `bus.py::bus_of()` ile **492 oyun-içi
ses dosyasının tamamında** karşılaştırıldı: **0 ayrım.** (Deponun tamamında
1404 ses var ama 1099'u `yedek/` altında, 71'i `audio/` ve `.tmp-*` altında —
hiçbiri paketlenmiyor. Yayınlanan kümenin **%100'ü** ölçüldü.)

**(B) Trim aritmetiği uçtan uca tutuyor mu?** Her oyun/kategori için
`ölçülen LUFS + kendi trim'i + üst bus'ların trim'i` hesaplandı ve hedefle
karşılaştırıldı: **34 çiftin 34'ü de ±0,05 LU içinde.** Göreli trim
mantığının doğru olduğunun kanıtı bu — örneğin okey-classic'te
Jingle −13,4 + (−5,3) + 6,7 = −12,0 = hedef.

### Kapatılan gizli kırılganlık

`bus_of` eşleşmeyi `str(p)` üzerinde yapıyordu — yani **deponun diskteki tam
yolunu** da tarıyordu. Depo bir gün `/Users/x/music/...` gibi bir dizine
taşınsaydı `"/music" in s` her dosya için doğru olur ve **492 sesin tamamı
Music bus'ına giderdi**; sessizce, hatasız. Godot tarafı `res://` gördüğü için
bu kusur yalnız Python'da oluşur ve iki taraf ayrışırdı. Eşleşme artık
`assets/audio/` altındaki göreli yolla sınırlı. Karşı sınandı: tuzak yol
`/Users/x/music/.../impact/impactWood_medium_000.ogg` → **SFX** (doğru).
Mevcut sekiz düzen yeniden üretildi, **sınıflandırmada tek değişiklik yok**.

### Bağımsız denetim — dört mercek, 34 aday bulgu

İş bittikten sonra değişiklik dört bağımsız mercekle tarandı (regresyon ·
kaçırılan oynatıcı · kopya kayması · sessiz yol) ve her bulgu ayrı bir
çürütücüye verildi. **Doğrulama ajanlarının 25'i kullanım sınırında öldü**,
yani üretilen 34 adayın yalnız 3'ü otomatik doğrulandı (üçü de çürütüldü:
`save_bus.gd` bayatlığı, `value_scale` ayrışması, kopya kapısı eksikliği —
üçü de bu değişiklikten önce var olan, depoda zaten kayıtlı borçlar).

Kalanları elle doğruladım. **Altı tanesi gerçek çıktı ve düzeltildi:**

**(1) `bus.py --kapi` sekiz oyunun altısına KIRMIZI diyordu.** Kapı HAM dosya
LUFS'unu ölçüp düzeni hiç okumuyordu — yani trim'in var oluş sebebi olan
düzeltmeyi görmezden geliyor, dolayısıyla trim'i İŞE YARAYAN her oyuna
kırmızı diyordu. Aynı dosyanın `rapor()` fonksiyonu doğrusunu zaten yapıyordu.
Kapı artık düzeni okuyup zinciri izliyor (`etkin_kazanc`): ham sapma 6,7 LU'ya
kadar çıkan sekiz oyunun hepsi **etkin 0,0 LU → 8/8 TEMİZ, 34 kategori**.
Karşı sınama: okey'in SFX trim'ini silince `etkin 6,7 → KIRMIZI`.

**(2) Trafik kapısı HİÇ SES ÇALMADAN yeşil yanabilirdi.** Ölçüt `uyum > 0`
idi; `uyum` sayacı çalmayan oynatıcıyı da sayıyor (atama doğruluğu çalmadan
ölçülebilir, bu kasıtlı). Oyun açılıp hiçbir ses çalmasa da kapı yeşil
yanardı. Ölçüte `ornek > 0` eklendi.

**(3) Trim'in korunduğu yazdırılıyordu ama karşılaştırılmıyordu.** Sonda
`BUS_SEVIYE_ILK/SON` satırlarını basıyordu ve ben onlara **gözle** bakmıştım.
Kapı artık `default_bus_layout.tres`i okuyup kaydırıcının dokunmadığı alt
bus'ları (Ambiyans · Jingle · UI · Vox) düzen değeriyle karşılaştırıyor.

**(4) Statik denetim yeni yönlendirmenin tamamını kaçırıyordu.** Yalnız
`\.bus = "X"` değişmez dizgisini arıyordu; bu değişikliğin getirdiği 17
çağrı (`SesBus.bus(...)`, `SesBus.yonlendir(...)`) desene uymuyordu. Daha
kötüsü: bus'ı **hiç atanmamış** bir oynatıcı — sessizce Master'a giden, hem
trim'i hem kaydırıcıyı atlayan asıl kusur sınıfı — hiçbir desene uymuyordu.
Denetim üç desene çıkarıldı ve `addons/` de taranıyor: **41 atama + 36
oynatıcı yaratma yeri**. İlk sürümü 8 yanlış alarm verdi (`ses_katmani.gd`
bus'ı bir *parametreden* atıyor); sezgi "tanımadığım biçimde atama" yerine
"hiç atama yok" olarak düzeltildi. Üç kusur sınıfıyla karşı sınandı.

**(5) `SesBus.yonlendir()` 2D/3D oynatıcıyı alamıyordu.** İmza
`AudioStreamPlayer` tipliydi; Godot'ta `AudioStreamPlayer2D/3D` ondan
TÜREMEZ (ortak ses üst sınıfı yok). night-hunt'ın 14 yuvalı havuzu tamamen
2D ve bu yoldan geçemiyordu. İmza tipsiz yapıldı (ördek tiplemesi) ve
night-hunt havuzu da artık çalma anında yönlendiriliyor. Aynı turda boş
`resource_path` koruması eklendi: bellekte üretilmiş bir akış `bus("")` ile
"SFX" döndürüp elle verilmiş doğru atamayı silerdi.

**(6) aurora'nın `duck()`'ı sözleşmeyi atlayan tek yazardı.** Üst üste binen
kısmada tabanı `linear_to_db(music_vol) - 8.0` ile yeniden hesaplıyordu —
`apply_levels`in ARTIK kullanmadığı formül, düzen trim'ini yok sayan.
Tek kaynağa bağlandı (`_dinlenme_db()`). Ayrıca kaydırıcı/kısma yarışı
kapatıldı: ayar değişince kısma tween'i öldürülüyor (kaydırıcı kullanıcının
açık isteği, kısma geçici efekt).

**(7) `bus.py --yaz` hedefsiz çağrılınca sessizce yalnız card-royale yazıyordu.**
Sekiz düzeni güncellediğini sanan biri tek düzen güncelliyordu. Artık hedef
zorunlu: oyun adı ya da `--hepsi`.

### Genişletilen denetim KENDİ yorumumu kusur sandı

Statik denetimi genişletir genişletmez dört oyunda yanlış alarm verdi:
*"`ses_bus.gd:69` düzende OLMAYAN bus'a yazıyor: Vox"*. O satır kod değil,
**benim künyemdeki örnekti**: `` ## atamayı (ör. `_vox.bus = "Vox"`) ... ``

Bu tuzak depoda **ikinci kez** yaşandı: `olu_anahtar.py` aynı kusuru
`save_bus.gd` yorumundaki `owned` örneğiyle yaşamış ve `yorumsuz()`
çözücüsünü yazmıştı. Aracı yeniden yazmak yerine o çözücü içe aktarılıp
kullanıldı — satır numaraları korunuyor (yalnız satır sonu kırpılıyor).

Son hâl: **42 atama (24 değişmez + 18 `SesBus` çağrısı) + 36 oynatıcı
yaratma yeri · 0 sorun**, gerçek kod kusuru hâlâ yakalanıyor.

**Ayrıca bibo-bash'in vokali ölü yoldu:** `_vox_play()` tanımlı, 13 vokal
dosyası paketlenmiş, **hiçbir yerden çağrılmıyor** — bash'in Vox bus'ı kalıcı
olarak boştu. Diğer üç bibo oyununun üçünde de kanca var (dash hit/cheer,
tumble sad/cheer, market curious/cheer); yalnız bash'te unutulmuş. Rig zaten
`_show_results`'ta "cheer_dance"/"sad"a geçiyordu; ses oraya bağlandı.

### Kendi künyemdeki doğrulanmamış iddia

`ses_bus.gd`'nin ilk künyesi gerekçe olarak şunu yazıyordu: *"arayüz tıklaması
bile müziği kısıyordu, buna karşılık jingle hiç kısmıyordu."* **Bu yanlıştı ve
ölçülmemişti** — değişiklikten önce jingle'lar da SFX havuzundaydı, yani onlar
da kısıyordu. Künye düzeltildi. Dürüst hâli: bu adımın kazancı kısma değil,
kategori başına trim ile ses ayarının dört kategoriye birden ulaşmasıdır;
kısma davranışının değişip değişmediği **ölçülmedi** ve Godot'ta
sıkıştırıcının alt bus karışımını görüp görmediği bus işleme sırasına bağlı.

### Bu adımın ortaya çıkardığı, ayrı ele alınacak iş

`addons/umuty_engine/scripts/ses_katmani.gd` (uyarlanabilir müzik katmanı
motoru) **sekiz oyunda da var, bir testi var, ama hiçbir oyun betiği onu
çağırmıyor.** Üstelik `shared/godot/umuty_engine/scripts/` altında **kaynağı
yok** — sekiz kopya ortak bir kaynaktan beslenmiyor. Ölü ama test edilen
sistem; 6b'nin kusuru değil, 6b'nin görünür kıldığı bir kusur.

---

## 25. Adım 8 — 2B yüzey: eksik olan varlık değil, EKRANA ULAŞMAYAN SİSTEMDİ (2026-10-23)

### Planın iddiası doğruydu ama teşhisi eksikti

`URETIM_SIRASI` §8 şöyle diyordu: *"Dört 2B oyunda tek bir oynanış dokusu yok —
her şey `_draw()` ile çiziliyor. Kenney UI Pack 2.0 (430 dosya) temin edildi."*

İlk yarısı birebir doğru çıktı. Dört 2B oyunun **her doku dosyası marka/mağaza
görseli**:

| oyun | doku dosyası | tamamı |
|---|---|---|
| aurora-2048 | 11 | `branding/` |
| card-royale | 11 | `branding/` |
| okey-classic | 12 | `branding/` |
| night-hunt | 9 | `branding/` |

Sıfır oynanış dokusu, sıfır arayüz dokusu. Ama **çözüm Kenney PNG'lerini içe
aktarmak değildi** — iki oyunda zaten yordamsal yüzey sistemi vardı:

* `okey-classic/scripts/ui/proc_tex.gd` (`OkeyTex`, 115 satır) — ahşap · çuha ·
  damask · taş, `FastNoiseLite` ile üretilip önbelleğe alınıyor, **çalışıyor**
  (taban karesinde bordo masadaki damask ve ahşap ıstaka görünüyor).
* `card-royale/shaders/felt.gdshader` — altı salon yüzeyi, shader'da.

Yani Adım 8'in gerçek işi varlık indirmek değil, **var olanı ekrana
ulaştırmak**tı.

### Ölü sistem taraması — dört 2B oyun

Her oyunda tanımlı `class_name`'ler, hem ADLA hem YOLLA aranarak tarandı
(yalnız adla aramak `preload("res://...")` kullanımını kaçırır):

| oyun | class_name | çağıranı olmayan |
|---|---|---|
| aurora-2048 | 7 | 1 — `DeviceProfile` (35 satır) |
| card-royale | 20 | 2 — **`YuzeyAlani` (230 satır)** · `DeviceProfile` |
| okey-classic | 30 | 2 — **`AvatarView` (50)** · **`IndicatorStand` (21)** |
| night-hunt | 15 | 0 |

⚠ **Bu listeyi ilk okuyuşumda `AvatarView` için yanlış hüküm verdim.**
Künyesi *"Gri kutu yerine bu var"* diyor ve taban karesinde panel sade
göründüğü için "yerine yazılan sınıf bağlanmamış, ekranda hâlâ gri kutu var"
diye yazmıştım. Kodu açınca tersi çıktı: `table_view._draw_seats()`
**`PlayerPlate`** kullanıyor ve onun künyesi neden değiştiğini yazıyor —
*"kullanıcı gerçek uygulama ekran görüntüleri gönderince yapı ortaya çıktı:
rakipler ıstaka değil, FOTOĞRAFLI İSİM LEVHASI olarak durur (avatar + ad +
süre çubuğu + puan)... levha dört bilgi birden taşır ve referansa uyar."*
Yani `AvatarView` unutulmuş değil, **yerine daha iyisi geçtiği için** ölü.

Üç ölü sınıfın üçü de farklı: biri YERİNE GEÇİLMİŞ (silinmeli), biri
BAĞLANMAMIŞ (bağlanmalı), biri belirsiz. "Çağıranı yok" tek başına hüküm
değil; her biri için yanındaki yorumu okumak gerekti.

### Bayat kanıt tuzağına düştüm ve ölçüm kurtardı

card-royale'in taban karesi (25 Eylül) masayı **düz yeşil gradyan** gösteriyor
ve "çuha dokusu yok" diye teşhis koymuştum. Yanlıştı: shader düzeltmesi
**1 Ekim**'de yapılmış. Taze kare alınca ince çuha tüyü görülüyor ve
shader'ın kendi künyesi varsayılanın kasıtlı olarak çok ince olduğunu
yazıyor ("desenler ilerleme ödülü").

**Kural:** dört haftalık bir referans karesinden bugünkü duruma teşhis
koyulmaz. Önce taze kare.

### ASIL BULGU — sekiz salonun ikisi ekranda YOKTU

`theme_store.SALONLAR` sekiz salon tanımlıyor ve `yuzey` alanına **0–7**
yazıyor. `felt.gdshader::surface()` ise yalnız **0–5** dalını taşıyordu;
uniform da `hint_range(0, 5)` idi. 6 ve 7 sessizce son `return`e — varsayılan
çuhaya — düşüyordu.

Düşen iki salon kataloğun **en üst iki ödülü**:

| salon | yüzey | rozet eşiği | ekranda çizilen |
|---|---|---|---|
| Kadife Gece | 6 | **68** | desen 0 (başlangıç çuhası) |
| Neon Cam | 7 | **90** | desen 0 (başlangıç çuhası) |

**48 temanın 12'si (çeyreği)** bu iki salonda. Yani rozet 90'a kadar oynayan
oyuncu, açtığı ödülün masasında başlangıç salonuyla aynı şeyi görüyordu.

Ne hata verir ne uyarı: değer uniform'a ulaşır, dal yoktur. Bu, bir üst
katmanda 2026-10-01'de yakalanan kusurun tam kardeşi (`set_shader_parameter`
olmayan bir uniform'a sessizce yazıyordu).

### İki yüzey yazıldı — ve ilk tur GÖZ tarafından reddedildi

Sistemin ayırt edici iki ölçütü YÖN (anizotropi) ve DÜZENLİLİK. Desen
matematiği Python'a birebir port edilip sekiz yüzeyin imzası ölçüldü.

**Birinci tur ölçütü GEÇTİ, göz REDDETTİ.** Kadife için ilk seçilen değerler
(0,30 / 1,80) mevcut altılıya 1,76 uzaklıktaydı — mevcut altılının kendi en
yakın çifti 0,92, yani fazlasıyla yeterli. Ama kareyi çizip bakınca kadife
fırçalı metalden ayırt edilemiyordu: ikisi de ince dikey çizgi. Ölçüt
"yumuşaklığı" (std 0,245 ↔ 0,341) ödüllendiriyor, göz DESEN GENİŞLİĞİNİ
görüyor.

İkinci tur geniş-leke bandında 16 aday süpürüldü ve adaylar **metal ile
derinin yanında çizilip bakıldı**. Son hâl:

**ÜÇ ÖLÇÜTÜN TANIMI (2026-10-30'da eklendi — eksikliği bir kez kusur üretti).**
256×256 piksel pencere, `surface()` çıktısı ham (genlik uygulanmadan):
`std` alanın standart sapması · `anizotropi` = (⟨|∂y|⟩ − ⟨|∂x|⟩) / (⟨|∂y|⟩ + ⟨|∂x|⟩)
· `düzenlilik` = **yalnız x ekseninde** piksel başına ortalama-kesme sayısı.
Komşu farkları **sarmasız** alınır (kenar sarılmaz). Bu tanımlarla
`felt.gdshader` aşağıdaki **24 sayının 24'ünü** de dört hane birebir üretir —
doğrulama betiği mezarlıkta (`yuzey_alani_2026-10-30/kaydirma_olc.py`).
⚠ Tanımı kendin yeniden yazarsan tablo "üremiyor" görünür: sarmalı komşuluk
Kadife'yi 0,041, iki eksen ortalaması Ahşap/Metal/Kadife'yi iki katına kadar
kaydırıyor. İkisini de bir kez yaşadım.

| yüzey | std | anizotropi | düzenlilik | yön |
|---|---|---|---|---|
| Klasik Çuha | 0,214 | −0,003 | 0,5007 | yönsüz |
| Dokuma | 0,318 | 0,000 | 0,2677 | yönsüz |
| Cilalı Ahşap | 0,383 | +0,309 | 0,0352 | yatay |
| Fırçalı Metal | 0,341 | −0,832 | 0,5076 | dikey |
| Mermer | 0,279 | +0,008 | 0,0250 | yönsüz |
| Deri | 0,251 | +0,007 | 0,1031 | yönsüz |
| **Kadife** (yeni) | 0,243 | −0,879 | 0,0591 | dikey |
| **Neon Cam** (yeni) | 0,658 | 0,000 | 0,0684 | yönsüz |

**Bu tablo 2026-11-01'den beri İKİ EKRANI birden tanımlıyor.**
`hub_bg.gdshader` sekiz dalın formülünü birebir taşıyor; yalnız karması
(`41.3/289.1`) ve genliği (×0,08 ↔ ×0,16) ayrı. Karma farkı yüzeyin karakterini
değil gerçeklemesini değiştiriyor: ham imzalarda sapma std ≤0,018 · anizotropi
≤0,029 · düzenlilik ≤0,018. Öncesinde hub 1, 2, 6 dallarında ikinci oktavı
atıyordu ve Ahşap +0,829 anizotropiyle tabloya hiç uymuyordu (§26d).

Kadife metalle aynı yönde ama **düzenliliği 8,6 kat düşük** (geniş ezik
bantlar ↔ ince sık çizgi) ve daha yumuşak. Neon cam setin en keskin yüzeyi
(std 0,658; ikinci en yüksek ahşap 0,383).

### Oyunda doğrulandı

Başsız Godot shader derlemez, bu yüzden pencereli yakalama yapıldı. Tema
kilidi (`theme_store._ready()` kilitli temayı 0'a düşürüyor — kasıtlı koruma)
yüzünden kayıt hem `theme_idx` hem rozet ile tohumlandı (20 oyun × 60 zafer
= 100 rozet > 90).

* **Yakut Neon** (tema 42, salon 7): yakut masada keskin cam paneli ızgarası ✓
* **Turkuaz Kadife** (tema 36, salon 6): turkuaz masada geniş dikey ezik
  kadife bantları ve hav parlaması ✓
* **Klasik** (tema 0): değişiklikten önceki kareyle karşılaştırıldı —
  **921.600 pikselin 1.807'si farklı (%0,2) ve tamamı y 1118–1141 bandında,
  yani SAAT RAKAMI.** Varsayılan yüzey bire bir aynı; yalnız 6 ve 7 dallarına
  dokunuldu.

### Kapı

`release_gate.denetim_salon_yuzeyi`: her `SALONLAR.yuzey` değerinin
gölgelendiricide bir dalı var mı, ve `hint_range` üst sınırı salonları
kapsıyor mu. 8 salon denetleniyor. Karşı sınandı: dal 7 kaldırılınca
*"Neon Cam salonu yüzey 7 istiyor ama o dalı taşımıyor"* diyor.

### Dört ölü sınıfın dördü de FARKLI çıktı

"Çağıranı yok" tek başına hüküm değil. Dördünün de yanındaki yorumu okuyunca
dört ayrı sonuç çıktı:

| sınıf | gerçek durum | yapılan |
|---|---|---|
| `IndicatorStand` (21) | **bağlanmamış** — `_draw_center`'ın künyesi "gösterge kaidesi"ni orta alanın parçası diye sayıyor ama çizilmiyordu | **bağlandı** |
| `AvatarView` (50) | **yerine geçilmiş** — `PlayerPlate` kullanıcının gönderdiği gerçek uygulama görüntülerinden türedi ve dört bilgi taşıyor (bu ikisini) | silinmedi, künyeye tarihçe yazıldı |
| `DeviceProfile` (35 × 2) | **kullanılmaması DOĞRU** — sınıf 3B render dallanması için; bu iki 2B oyunda tek `has_feature("mobile")` kullanımı HAPTİK kapısı ve onu `QA_MOBILE` ile devralmak sondayı masaüstünde titretirdi | künyeye yazıldı |
| `YuzeyAlani` (230) | **karar gerektiriyor** — ikizlik hiç kurulmamış | ayrı iş olarak işaretlendi |

`IndicatorStand` bağlandıktan sonra kareye bakıldı ve **ikinci bir kusur
görüldü**: "GÖSTERGE" etiketi kaidenin üst kenarından geçiyordu. Etiket
kaidenin yüksekliği kadar yukarı alındı; ikinci kare temiz.

### Açık kalan — bu adımın ortaya çıkardığı

1. ~~**`YuzeyAlani` (230 satır) ölü ve shader'la UYUMSUZ.**~~ **ÇÖZÜLDÜ
   2026-10-30 — bkz. §26d.** Üç yüzey sayısı (shader 8 · YuzeyAlani 4 ·
   SALONLAR 8) ikize değil, ölü dosyanın kaldırılmasıyla ikiye indirildi:
   ikizliğin kurulamayacağı ÖLÇÜLDÜ (desenler döşenmiyor; döşetmek §25'in
   ölçülmüş imzalarını bozar).
### Düğmeler: iki kusur, biri erişilebilirlik

Yakut ve turkuaz masaların kareleri alt sıradaki düğmeleri **yeşil**
gösteriyordu. Kaynak: `solitaire_view._hud_button`'da
`bg_color = Color(0.10, 0.34, 0.22)` — klasik yeşil temanın `felt_top`una
(#175030) elle yakınsanmış bir sabit; ayrıca `card_game_base` ve
`royale_shell` aynı sabiti `"#2F8F5B"` olarak taşıyordu. 48 tema masayı
değiştiriyor, düğmeler yeşil kalıyordu — programın çekirdek şikâyetinin
("her biri bağımsız") birebir örneği.

Ölçerken **ikinci ve daha ağır bir kusur** çıktı: düğme, üstünde durduğu
masadan ayırt edilmiyordu.

⚠ **Bu sayıyı iki kez YANLIŞ okudum.** Önce renk tablosundan `felt_bot`
üzerinden hesapladım (1,93:1), sonra "gerçek piksel" diye örneklediğim kutuya
düğmenin BEYAZ YAZISI girdi ve 3,25:1 çıkıp "GEÇER" dedim. Yazıdan uzak
şeritten ölçünce gerçek sayı göründü:

| tema | dolgu ↔ masa | hüküm |
|---|---|---|
| klasik | 1,88:1 | eşik altı |
| kadife | 2,06:1 | eşik altı |
| neon | 2,08:1 | eşik altı |

`Color(1,1,1,0.14)` kenarlığı sınırı taşımıyordu: kenar kesitinde masadan
dolguya **tek basamak** var (0,011 → 0,065), ara parlaklık yok.

**Yalnız dolguyu açmak çözmez.** Beyaz yazı (#EAF2E6, L=0,867) ile en koyu
masa (L=0,0044) arasında dolgunun sığması gereken aralık L ∈ [0,113 – 0,154];
48 tema için fazla dar. Bu yüzden sınır KENARLIKLA taşınıyor — temanın kendi
`border` rengi, tam alfa, 2 px.

Düzeltme sonrası gerçek piksel ölçümü:

| tema | kenar ↔ masa | yazı ↔ dolgu (48 tema en kötü) |
|---|---|---|
| klasik | **12,56:1** | 6,71:1 |
| kadife | **13,48:1** | — |
| neon | **15,37:1** | — |

### Burada ETKİSİZ bir düzeltme yazdım ve geri aldım

İlk turda "üç çağrı yerinin üçü de temaya bağlandı" diye yazdım. **Yanlıştı**,
üç ayrı sebeple:

1. **Düzenleme bozuktu.** `apply_button(b, <yeni renk>, …)` yazarken eski
   rengi silmemişim: `apply_button(b, Color(...), Color("#2F8F5B"), "secondary", …)`
   — iki renk argümanı, yanlış arite. İki dosyada birden.
2. **Arka plan işi düşmüştü.** `royale_shell` düzenlemesi `AssertionError`
   verdi, yani hiç yazılmadı; aynı komuttaki test koşusu da çalışmadı.
   "Testler koşuyor" dediğim şey koşmuyordu.
3. **Doğru yazılsa bile etkisiz olurdu.** `UiKit.apply_button`ın `"secondary"`
   dalı `accent` parametresini **hiç okumuyor** — rengi paletten alıyor
   (`_p("dugme_ikincil"…)`) ve card-royale'de `palet.tres` olmadığı için
   mor varsayılana düşüyor. Temadan renk geçirmek sessizce hiçbir şey yapar.

Üçüncüsü asıl bulgu: **imzada duran ama okunmayan parametre**, bu deponun en
pahalı kusur sınıfı. 23 `apply_button` çağrısının 10'u (3 açık `"secondary"`
+ 7 adsız) bu dala düşüyor. Düzeltmesi `ui_kit.gd`de ve 8 oyunu birden
etkiliyor — ayrı iş olarak işaretlendi, drive-by yapılmadı.

### Gerçek kopyalar bulundu ve düzeltildi

Desen taraması sabit yeşili **üç canlı kopyada** buldu; üçü de aynı yardımcının
kopyası ve `blackjack_view`'ın kendi künyesi kopyalamanın orada daha önce iki
kusur ürettiğini yazıyor (`tr()` eksikti, dokunma hedefi eksikti):

| dosya | durum |
|---|---|
| `solitaire_view._hud_button` | temaya bağlandı · ölçüldü 12,6–15,4:1 |
| `blackjack_view._btn` | temaya bağlandı · ekranda doğrulandı |
| `memory_view` | temaya bağlandı |
| `card_game_base.button` | `apply_button` yolu — etkisiz, geri alındı, not yazıldı |
| `royale_shell._style` | aynı · `_vurgu()` bırakıldı, düzeltme gelince hazır |

Blackjack kareleri yeniden alındı: klasik masada yeşil, yakut masada bordo
düğmeler, üçünde de görünür kenarlık.
5. **Ekranın %55'i boş** — Klondike kadrajında kartlar üst üçte birde,
   gerisi masa. Yerleşim işi, doku işi değil.

---

## 26. İki devredilen iş (2026-10-30)

### 26a — `UiKit.apply_button` aksanını okumaya başladı

**Kusur:** imzada `accent: Color` var, `"primary"` dalı onu kullanıyor,
`"secondary"` dalı **hiç okumuyordu** — rengi paletten alıp card-royale'de
(paleti olmayan oyun) mor varsayılana düşüyordu.

**Kapsam ölçüldü.** 23 çağrı: 11 `"primary"` · 4 `"secondary"` · 2 `"ghost"` ·
6 **değişken `kind`**. Son altısı önemli: aynı çağrı yeri bazen primary bazen
secondary oluyor, yani "adsız = secondary" saymak yanlıştı. Yok sayılan dala
**10 çağrı** düşüyor ve onunun **onu da anlamlı bir renk geçiriyor**:

| renk | kaynak |
|---|---|
| `#FFC857` | dört bibo oyununun `game_shell`'i |
| `#FFD166` | bibo-dash menüsü · okey duraklat |
| `#F2C230` | night-hunt dil düğmesi |
| `#FF6B57` | bibo-bash HUD (ZIPLA · YUMRUK) |
| tema masa rengi | card-royale ×2 |

On yerin ifade ettiği niyet yere düşüyordu. **Parametre kaldırılmadı, okunur
yapıldı.**

**Neden `accent.darkened()` DEĞİL.** İkincil gövdenin parlaklığı paletten
geliyor ve ölçülmüş (yazı kontrastı 12,70:1). Aksanı doğrudan koyultmak o
ölçümü bozar — 0,50 koyultmada `#FFD166` **4,43:1**'e, yani eşiğin altına
düşüyor. Bunun yerine `_aksan_tonu()`: **tonu ve doygunluğu aksandan,
parlaklığı tabandan** alır. Ölçüm, altı gerçek aksanın hepsinde ve dört
doygunluk kademesinde: **9,13 – 12,64:1** — paletin kendi değeriyle aynı
bantta. Doygunluk 0,55.

**Etki alanı 8 değil 7 oyun:** aurora-2048'de `ui_kit.gd` yok.

**Değişiklik GÖRÜLDÜ.** Geçen turun dersi uygulandı: `ui_kit`in eski ve yeni
sürümüyle bibo-bash oynanış karesi ayrı ayrı yakalandı. RMSE **0,0125**
(sıfır değil → etkili), fark **32.418 pikselde** ve tamamı düğme kutularında.
ZIPLA · YUMRUK · duraklat mordan mercan-sıcak tona geçti.

23 Ekim'de **etkisiz olduğu için geri alınan** iki satır artık işliyor:
`card_game_base` temaya bağlandı, `royale_shell._vurgu()` devreye girdi.

### 26b — `SesKatmani` depodan çıkarıldı

**Üç iddia da doğrulandı:** sekiz oyunda dosya var, sekizi **bayt bayt aynı**
(`f822aca5…`), `shared/` altında **kaynağı yok**, oyun betiklerinde **sıfır
çağrı**, ama bir testi var ve geçiyor.

**Karar: kaldır.** Çalıştıracak malzeme yok. Motor aynı parçanın EŞ UZUNLUKTA
katmanlarını ister (künyesi katmanların hiç durmamasını şart koşuyor, yoksa
faz kayar). Depodaki her müzik dosyasının süresi `ffprobe` ile ölçüldü:

| oyun | parça | süreler (sn) |
|---|---|---|
| bibo-market | 10 | 16,6 · 23,0 · 24,1 · 24,9 · 51,7 · 97,5 · 124,4 · 177,5 · 235,4 · 363,8 |
| bibo-bash | 6 | 67,4 · 87,0 · 107,1 · 125,1 · 136,6 · 165,4 |
| bibo-tumble | 5 | 67,4 · 117,6 · 125,1 · 136,6 · 205,1 |
| card-royale | 4 | 168,1 · 195,9 · 242,1 · 255,1 |
| bibo-dash | 3 | 80,2 · 214,8 · 233,8 |
| aurora-2048 | 2 | 117,0 · 122,1 |

**Bir oyunun içinde hiçbir iki parçanın süresi eşleşmiyor.** (bibo-bash ile
bibo-tumble arasındaki üç eşleşme aynı Kevin MacLeod parçalarının iki oyunda
yeniden kullanılması.) Bunlar katman değil ayrı parçalar — bibo-market'te
bölge başına bir tane. 16,6 saniyelik mutfak döngüsünü 363,8 saniyelik temanın
üstüne bindirmek katmanlama değil kakofoni olurdu.

**SİLİNMEDİ, TAŞINDI** → `/Volumes/ZA/.umuty-olu/kod/ses_katmani_2026-10-30/`
(motor + testi + gerekçe belgesi). İki dosya da git'te **izlenmiyordu** (`??`),
yani silinseydi geri getirilemezdi. Deponun kendi kuralı: `olu_varlik.py` da
taşır, silmez.

### Çözmeye çalıştığı sorun DURUYOR — ve şimdi ölçüldü

bibo-market müziği bölgeye göre seçip **döngüye sokuyor**. Dört bölgenin
parçası 25 saniyenin altında:

| bölge | parça | süre | 10 dakikada tekrar |
|---|---|---|---|
| Mutfak | market_mutfak.ogg | **16,6 sn** | **36** |
| Kış Şenliği | market_senlik.ogg | 23,0 sn | 26 |
| Izgara | market_izgara.ogg | 24,1 sn | 25 |
| İçecek | market_icecek.ogg | 24,9 sn | 24 |

Motorun uyardığı "matkap etkisi" bu bölgelerde ana temadakinden **20 kat**
daha sık. Katman motoru bunu çözmezdi; çözümü daha uzun parça ya da bölge
başına birden çok parça.

### Desen taraması iki kardeş modül ve bayat bir künye buldu

`tools/qa/motor.py` künyesinde *"üç modül — `varyant` · `ses_katmani` ·
`paylasim_karti` — hiçbir oyun kodundan çağrılmıyor"* yazıyordu. **İkisi
artık yanlış:** `varyant` card-royale'den, `paylasim_karti` yine
card-royale'den çağrılıyor. Yalnız `ses_katmani` gerçekten ölüydü.

Bu, aracın kendi dersinin ihlaliydi — "ölçümle karşılanmayan iddia" avlayan
bir aracın künyesi ölçülmemiş bir iddia taşıyordu. Künye düzeltildi ve sayı
yazmak yerine çıktıya yönlendiriyor.

Aracın o günkü çıktısı **sekiz modülün hiçbir oyundan çağrılmadığını** söylüyordu:
`debug_bus · hareket · isik · locale_bus · manifest_registry · palet ·
stage_library · tipografi`.

⚠ **2026-10-31'de yeniden ölçüldü — bu liste BAYAT:**

| modül | bugün |
|---|---|
| `hareket` | ✅ **8/8 bağlı** · doğrusal hareket 0 · 93/93 eğri kaynaktan |
| `palet` | ✅ **7/8 bağlı** (aurora hariç) |
| `tipografi` | ✅ **7/7 bağlı** (aurora'nın `tipografi.tres`i ölü) |
| `isik` | kısmen — yalnız bibo-market `isik.tres`i yüklüyor, oysa 4 oyunda sevk ediliyor |
| `locale_bus` | ✅ dört bibo oyununun `project.godot`'unda autoload |
| `debug_bus` | ölçülmedi |
| `manifest_registry` · `stage_library` | **gerçekten ölüydü** → `premium_canvas` ile birlikte 2026-10-31'de `/Volumes/ZA/.umuty-olu/kod/olu_moduller_2026-10-31/` altına taşındı (11 kaynak + 11 `.uid`) |

"187 tween süresi" ve "~4700 renk çağrısı" sayıları da bayat: tween göçü
bitti, renk için bugünkü sayı 4539.

### 26c — Kaldırılan motorun işaret ettiği sorun ölçüldü: `muzik_dongusu.py`

`SesKatmani` kaldırıldı ama **çözmeye çalıştığı sorun duruyordu** ve hiçbir
kapı onu ölçmüyordu. `audio.py` seviyeyi ve sürekliliği, `bus.py` yüksekliği,
`ses_olcum.py` LUFS'u ölçüyor; **tekrar sıklığını** ölçen yoktu — oysa bu
depoda bir kez elle yakalanmıştı (`ARASTIRMA` §3705, night-hunt, "ağır").

Yeni kapı iki şeyi uydurmadı:
* **Oturum penceresi 10 dakika** — `INSAN_ARASTIRMASI`'ndaki GameAnalytics
  ölçümünden (üst %25 oturum 8–9 dk, medyan 5–6 dk) ve §3705 aynı pencereyi
  kullandığı için birim değiştirilmedi.
* **Müzik eşiği 40 sn** — 30 parçanın süre dağılımındaki boşluğa kondu
  (…24,1 · 24,9 ‖ 51,7 · 67,4…), tıpkı figureground kapsam eşiğinin
  konulduğu gibi.

#### İlk sürüm 32 yanlış alarm verdi — eşik yanlıştı, varlıklar değil

Tek ölçütle koşunca **32 ambiyans dosyasının 32'si** birden işaretlendi.
Bu, 17. tuzağın tam tarifi: *ihlal oranı %100'e yaklaşıyorsa şüpheli olan
eşiktir.* 9,5 saniyelik bir KALABALIK UĞULTUSU, 9,5 saniyelik bir EZGİ ile
aynı şey değil; ambiyansta kulağı rahatsız eden tekrar değil **dikişteki
tık**'tır. §3705'in şikâyeti de zaten tekrar sayısı değil tıktı.

Ölçüt malzemeye göre ikiye ayrıldı:

| tür | ölçüt | gerekçe |
|---|---|---|
| Music | 10 dakikada ≤15 tekrar | ezgi tekrarı |
| Ambiyans | dikiş ≤1,0× | dosyanın KENDİ en sert geçişine oranla — kendi kendini normalleştirir, mutlak eşik gerekmez |

#### Sonuç: 63 parçada 9 bulgu (37 değil)

| bulgu | sayı | ölçüm |
|---|---|---|
| `amb_wind.ogg` dikişi | 4 oyunda aynı dosya | **2,17×** |
| `gece_ortam.ogg` dikişi | night-hunt | **1,57×** |
| bibo-market kısa döngüler | 4 parça | 24,1 – 36,1 tekrar/10 dk |

Yani gerçekte **2 bozuk ambiyans dosyası** (biri dört oyuna kopyalanmış) ve
**4 kısa müzik parçası**. Kalan 27 ambiyans dosyası temiz çıktı (0,35–0,9) —
naif eşiğin hepsini işaretlediği yerde.

⚠ §3705 night-hunt dikişini **44×** diye kaydetmiş; bugünkü ölçüm **1,57×**.
Ya dosya o tarihten sonra düzeltildi ya da iki ölçüm farklı şey sayıyor.
Güncel sayı budur; eski rakam belgede durmaya devam ediyor ve
doğrulanmadan kullanılmamalı.

#### Karşı sınama iki denemede doğru kuruldu

İlk denemem **yanlış kusur üretti**: dosyanın BAŞINI kısmak dikişi
yumuşatıyor (0,42 → 0,02), sertleştirmiyor. Sayı değişti diye "kapı
çalışıyor" deseydim yanlış yöne tepki veren bir ölçütü aklamış olurdum.
Doğru kusur: SONDAKİ solmayı kes (gerçek dünyada kırpılmış dışa aktarma
tam olarak bunu yapar) → **0,42 → 1,04**, eşiği aşıyor.

#### İki bozuk dikiş onarıldı — ve araç kendi sonucunu 6 kat iyi gösteriyordu

`tools/assets/dongu_dikisi.py`: son 0,25 sn'yi ilk 0,25 sn'nin üstüne
**eşit güç** çapraz-soldurur, kuyruğu atar. Dosya 0,25 sn kısalır.

| dosya | önce | sonra | LUFS kayması |
|---|---|---|---|
| `amb_wind.ogg` (4 oyun) | 2,17 | **0,30** | −37,1 → −37,2 |
| `gece_ortam.ogg` | 1,57 | **0,65** | −26,3 → −26,2 |

LUFS sapması 0,1 LU — bus trim'leri geçerli kalıyor (araç 0,5 LU'yu aşarsa
uyarıyor).

**Araç ilk koşusunda kendi sonucunu YANLIŞ bildirdi: "0,05".** O sayı
kodlamadan ÖNCEKİ float dizinin dikişiydi; Vorbis kayıplı olduğu için
çözülen DOSYA 0,30 çıkıyor. Yani araç ürünü değil niyeti ölçüyordu — bu
oturumda üçüncü kez aynı sınıf. Düzeltildi: artık yazdığı dosyayı okuyup
ölçüyor ve sonuç hâlâ eşik üstündeyse ayrıca uyarıyor. Kuru koşudaki sayı
`*` ile işaretleniyor ("gerçek sonuç biraz yüksek çıkar").

**İki ayrı koruma da ölçüldü.** (1) ffmpeg'de `libvorbis` yok; ilk deneme
beş dosyada da kodlamada düştü ve araç **hiçbirine dokunmadı** — yarım
yazılmış ses varlığı hiç düzeltilmemişten kötüdür. Kodlayıcı `soundfile`
(libsndfile → gerçek libvorbis) ile değiştirildi. (2) Yedek adlandırmada
hata yaptım: `p.parts[-4]` bu yolda "assets" demek ve dört oyunun aynı adlı
dosyası **tek yedeğe yazılıp üçü ezildi** (5 onarım, 2 yedek). Maliyeti
olmadı — dosyalar git indeksinde duruyor — ama hata kapatıldı (oyun adı
artık `games/` bileşeninden sonraki parçadan alınıyor).

⚠ Bir ayrıntı: git indeksindeki sürümün dikişi **1,83**, diskteki onarım
öncesi sürümün **2,17**. Yani diskteki dört kopya, indekse alındıktan sonra
ıraksamış. İndeks tek blob (`b1436d88…`) tutarken diskte dört farklı dosya
vardı. Geri alma gerekirse `/Volumes/ZA/.umuty-olu/ses_dikis_2026-10-30/`
altındaki disk yedeği (2,17) onarım öncesi gerçek hâldir; indeks sürümü
daha eski bir varyant.

**İçe aktarma TÜKETİCİDE doğrulandı.** `.import` dosyasının zaman damgası
kanıt değil — oyunun gerçekte ne yüklediği ölçüldü. Her oyunda akış açılıp
`get_length()` okundu:

| dosya | beklenen | oyunun yüklediği |
|---|---|---|
| `gece_ortam.ogg` | 10,25 | **10,251** |
| `amb_wind.ogg` | 9,25 | **9,251** |
| `amb_shop.ogg` (kontrol, dokunulmadı) | 9,50 | **9,501** |

Dokunulmamış kontrol dosyasının değişmemesi, ölçümün gerçekten dosyaya
baktığını da gösteriyor.

#### Üçüncü ölçüt: ÖLÜ BOŞLUK — ve iki kez eşik düzeltmesi

Dikiş onarıldıktan sonra `market_mutfak.ogg`'a bakarken ayrı bir kusur
görüldü: dosya **sessizliğe soluyor ve sonra baştan başlıyor**. Dikiş oranı
bunu GÖREMEZ (sessizlik→sessizlik pürüzsüz, basamak yok) ama döngüde her
16,6 saniyede bir ölü boşluk duyulur.

Ölçüt: son 0,5 sn'nin RMS'i / genel RMS. Eşik yine dağılımdaki boşluğa kondu
(0,00 · 0,01 ‖ 0,53 · 0,64 · 0,79 → **0,35**).

**İlk hâli 63 parçanın 29'unu işaretledi** — yani neredeyse her müzik parçası.
Sebep: bunların çoğu Kevin MacLeod kütüphane parçası ve yayımlanmış bir
parçanın düzgün bir kapanışı OLUR; kusur değil, normal. 17. tuzak yine:
*ihlal oranı yükseldiğinde şüphelenilecek olan eşiktir.* Doğru soru "soluyor
mu" değil **"ne sıklıkta soluyor"** — 364 saniyede bir duyulan kapanış sorun
değil, 16,6 saniyede bir duyulan matkap. Ölçüt tekrar sıklığıyla
birleştirildi: **29 → 8**.

#### Kendi onarımımın sınırı ölçümle göründü

Yeni ölçüt, 0,25 sn'lik çapraz-solmayla "onardığım" `amb_wind.ogg`'u da
işaretledi: **tık gitti ama solma kaldı** (kuyruk 0,17). Pencere süpürüldü:

| pencere | dikiş | kuyruk | süre |
|---|---|---|---|
| 0,25 sn | 0,05 | 0,17 | 9,25 s |
| 0,50 sn | 0,08 | 0,15 | 9,00 s |
| **1,00 sn** | **0,17** | **0,68** | **8,50 s** |
| 1,50 sn | 0,04 | 0,74 | 8,00 s |
| 2,00 sn | 0,02 | 0,93 | 7,50 s |

1,0 sn ikisini birden çözen en kısa pencere. Daha uzunu kuyruğu iyileştirir
ama dosyayı kısaltıp tekrar sıklığını artırır. Dört dosya **orijinalden**
yeniden işlendi (işlenmiş dosyayı tekrar işlemek kayıp biriktirirdi):
dikiş 2,17 → **0,51**, LUFS değişmedi (−37,1).

#### Son durum: 63 parçada 4 bulgu

Ambiyans tarafı **tamamen temiz**. Kalan dördü bibo-market'in kısa müzik
parçaları ve bu bir İÇERİK eksiği — işlemeyle çözülmez, daha uzun parça ya da
bölge başına birden çok parça gerekir:

| parça | tekrar/10dk | kuyruk |
|---|---|---|
| `market_mutfak.ogg` | 36,1 | 0,01 (ayrıca ölü boşluk) |
| `market_senlik.ogg` | 26,1 | 0,64 |
| `market_izgara.ogg` | 24,9 | 0,53 |
| `market_icecek.ogg` | 24,1 | 0,00 (ayrıca ölü boşluk) |

### 26d — `YuzeyAlani` kaldırıldı: ikizlik kurulamaz, ÖLÇÜLDÜ

**Soru devredildi** (§25, açık madde 1): `surface_field.gd` (230 satır) ölü ve
shader'la uyumsuz — silinecek mi, yoksa künyesinin anlattığı ikizlik
kurulacak mı? Üç yüzey sayısı yan yana duruyordu: **shader 8 · `AYAR` 4 ·
`SALONLAR` 8**.

**Ölü olduğu doğrulandı.** `YuzeyAlani` araması tek satır döndürüyor — kendi
`class_name` bildirimi. `surface_field` dizgisi depoda hiç geçmiyor (`preload`
yolu dahil). Çağıran yok, testi yok.

#### Künyedeki tasarım DOĞRU, ama desen ailesi artık o değil

Künye *"shader onu ÖRNEKLER ve test AYNI görüntüyü okur"* diyor ve gerekçesi
sağlam: kopyalanan ölçüt tüketiciden sapar (5. kural), başsız Godot
rasterleştirmediği için shader çıktısı testte okunamaz. Ama dosya **tamsayı
karma + 128 px döşeme** ile dört yüzey üretiyor (Keçe · Cila · Dokuma ·
Çelik); shader **`vnoise` + ekran uzayı** ile sekiz yüzey üretiyor. Aynı
sistemin iki sürümü değil, iki ayrı desen ailesi.

#### Shader matematiği Python'a yeniden porte edildi (eski port kaybolmuştu)

`std` **sekizde sekiz birebir**, anizotropi ±0,005 içinde çıktı — port
güvenilir. Sonra asıl soru ölçüldü: **desen bir karoya pişirilip döşenebilir
mi?** Shader `FRAGCOORD` ile ekran uzayında çalışıyor (künyesi gerekçesini
yazıyor: *"UV kullanmak deseni en-boy oranına göre esnetir"*) ve `vnoise`
latisi periyodik değil. Döşenmesi için `karo_px × frekans` tam sayı olmalı:

| yüzey | frekans | 128×frekans | döşeyen en yakın frekans | değişim |
|---|---|---|---|---|
| Dokuma | 0,500 | 64,00 | 0,500 | **+0,0%** |
| Çuha | 1,700 | 217,60 | 1,703 | +0,2% |
| Metal | 0,080 | 10,24 | 0,0781 | −2,3% |
| Neon Cam | 0,0455 | 5,82 | 0,0469 | +3,1% |
| Deri | 0,050 | 6,40 | 0,0469 | −6,3% |
| **Mermer** | 0,011 | 1,41 | 0,0078 | **−29,0%** |
| **Ahşap** | 0,012 | 1,54 | 0,0156 | **+30,2%** |
| **Kadife** | 0,006 | 0,77 | 0,0078 | **+30,2%** |

Sekiz yüzeyin **yalnız biri** (Dokuma) 128 px karoda olduğu gibi döşeniyor.
Kadife'nin öz uzunluğu **166,7 px**: karo bir çevrimin %77'sini bile
taşımıyor — *"y'de neredeyse hiç değişim yok"* olan kimliği karoya sığmıyor.
Latisi mod N sarmak da kurtarmıyor; sin/fract terimlerinin periyodu karoyu
bölmediği için (Dokuma 17,32 · Ahşap 4,48 · Neon Cam 5,82 — hiçbiri tam) karo
dikişindeki sıçrama iç gradyanın **9,2× – 20,1×**'i oluyor.

**Yani ikizliği kurmak frekansları değiştirmeyi gerektiriyor, bu da §25'te
korunması istenen ölçülmüş imzaları bozuyor.** Neon Cam'de 22 px'in döşeyen
karşılıkları 21,33 px (34 panel) ve 25,6 px (28 panel); 22 px değeri §25'e
göre **gözle** seçilmişti (16 px ölçütte daha uzaktı ama *"milimetrik kareli
kâğıt gibi"* göründüğü için reddedildi). İkizlik, uğruna sanat kararını geri
almaya değecek bir şey değil.

**Karar: kaldır, kapıyı tek kaynak say.** `SİLİNMEDİ, TAŞINDI` →
`/Volumes/ZA/.umuty-olu/kod/yuzey_alani_2026-10-30/` (dosya + `.uid` + dört
ölçüm betiği + `GEREKCE.md`). İki dosya da git'te **izlenmiyordu** (`??`),
silinseydi geri getirilemezdi — 26b'nin ve `olu_varlik.py`'nin kuralı.

#### Kapının karşı sınaması YAZILDI — §25'in cümlesi duran bir test değildi

§25'in "Kapı" başlığı *"Karşı sınandı: dal 7 kaldırılınca…"* diyor. Doğruydu,
ama o **o günün elle yapılmış tek seferlik denemesiydi**; `kendini_sina()`
yalnız güvenli alan nöbetçisini sınıyordu. `main()`in kendi künyesi
(STUDYO_STANDARDI §0.9) *"nöbetçilerin ateşlediğini kanıtlamadan asıl
taramanın 'geçti'si bilgi taşımaz"* diyor — ve `YuzeyAlani` kaldırıldıktan
sonra bu denetim sekiz salonun yüzey kimliğinin ekrana ulaşmasının **tek**
bekçisi. Sınanmamış tek bekçi, bekçisizlikten ayırt edilemez.

Dal mantığı saf bir yardımcıya çıkarıldı (`_yuzey_bosluklari`, dosya okumaz)
ve beş durum `--kendini-sina`ya eklendi — 2026-10-23 kusurunun kendisi dahil:

    [kapı] KARŞI SINAMA — salon yüzeyi nöbetçisi
      sekiz salon · sekiz dal · range 0-7          eksik=0/0 kelepçe=False ✓
      İHLAL: 6 ve 7 dalı yok (2026-10-23 kusuru)   eksik=2/2 kelepçe=False ✓
      İHLAL: dal var ama hint_range(0, 5) kelepçesi eksik=0/0 kelepçe=True  ✓
      İHLAL: hiç dal yok — hepsi varsayılana düşer eksik=7/7 kelepçe=False ✓
      dal fazlası sorun değil (9 dal, 8 salon)     eksik=0/0 kelepçe=False ✓

Canlı uçtan uca da doğrulandı: `felt.gdshader`ten 7. dal ve `hint_range(0, 7)`
geçici olarak kaldırıldı, kapı iki bulguyu verdi (*"Neon Cam salonu yüzey 7
istiyor ama o dalı taşımıyor"* + `hint_range` kelepçesi), shader bayt bayt
geri alındı.

#### Bu ararken ÇIKAN iki şey — biri kusur, biri BENİM HATAM

**1. ⚠ GERİ ALINDI — "§25'in üç `düzenlilik` değeri üremiyor" DEDİĞİM YANLIŞTI.**
Önce buraya, tablonun shader'dan sapmış olduğunu yazmıştım: Ahşap 0,0352 ·
Metal 0,5076 · Kadife 0,0591 üremiyor, Metal yedi pencere boyutunda 0,25–0,27
çıkıyor diye. **Sapan tablo değil, benim ölçütümdü.** İKİ tanımı birden kendim yeniden
yazmıştım: `düzenlilik` yalnız x ekseninin kesme oranı (`kx/n`), ben iki
ekseni ortalamıştım; `anizotropi` **sarmasız** komşu farkı istiyor, ben
sarmalı almıştım. Her iki tanım düzeltilince `felt.gdshader` tablonun **yirmi
dört sayısının yirmi dördünü** de dört hane birebir üretiyor (§25'e tanımlar
yazıldı, bir daha türetilmesin diye). Sapma gösteren üç yüzey tam olarak en
anizotropik üçüydü — iki ekseni ortalamak onlarda ölçütü yarıya indiriyor;
"yedi pencerede kararlı sapma" dediğim şey, sapmanın pencereye değil
TANIMA bağlı olduğunun imzasıydı ve ben onu tablonun suçu saydım.

Bu, kararı değiştirmiyor: `YuzeyAlani`yi kaldırma gerekçesi döşenebilirlik
ölçümüdür (sekiz desenin yedisi 128 px'e tam sığmıyor), tablonun güvenilirliği
değil. Ama buradaki "kopyalanan ölçüt zaten sapmış, 5. kural ikizliğe karşı
delil" cümlesi **düşüyor** — tablo sapmamıştı. Asıl ders daha keskin: ölçütü
yeniden yazan, TANIMINI da yeniden yazmış olabilir. Ben §25'i "üremiyor" diye
suçlarken, beşinci kuralın anlattığı kusuru tam olarak kendim işliyordum.

**2. İki gölgelendirici aynı salonu farklı matematikle çiziyor — SEKİZDE BİRİ.**
`hub_bg.gdshader` farklı bir karma kullanıyor (`41.3/289.1` ↔ felt'in
`12.9898/78.233`) ve 1, 2, 6 dallarında ikinci oktavı atıyor; künyesi bunu
kasıtlı yazıyor. Sekiz yüzey de ölçüldü: **kabahatli karma değil, Ahşabın
düşen "cila parlaması" terimi.** Hub'ın ahşabı anizotropi +0,829 (felt +0,309),
düzenlilik 0,0066 (felt 0,0352) — bir tarama satırında ortalamayı beş kat daha
az kesiyor: cilasız, düz bantlı. Öteki yedi yüzeyde sapma en çok 0,013; karma
farkı her yerde zararsız, aynı desenin başka gerçeklemesi.

**Onarım 2026-11-01'de UYGULANDI** (kullanıcı kararı): üç oktav hub'a geri
kondu, karma ve ×0,08 genlik hub'ın kendi kaldı. Ahşabın anizotropi sapması
**0,520 → 0,029**, düzenlilik sapması **0,0286 → 0,0051**; Dokuma'nın std
sapması 0,019 → 0,000. Formül farkı artık sıfır, kalan sapmanın tamamı karma:
hiç dokunulmayan beş dalda std ≤0,0085 · anizotropi ≤0,0131 · düzenlilik
≤0,0177, onarılan üç dalda ≤0,0181 · ≤0,0288 · ≤0,0120 — aynı bandın içi.
Eşik uydurmadan kurulan ölçüt bu: **onarılan dal, hiç dokunulmamış dalların
bandına düşüyor mu?** Frekansları eşitlemeye gerek yoktu.

⚠ Kadife'nin `düzenlilik` sapması bu onarımla hafifçe ARTTI (0,0066 → 0,0120).
Geri konan lif oktavı hub'ın karmasında başka gerçekleniyor; doğru formül
yine bu — ikinci oktavı felt taşıyor, hub taşımıyordu.

**Doğrulama betiğinin ilk hâli yanlış alarm verdi** ve bunu yazmak gerekiyor:
dal gövdelerini METİN olarak karşılaştırıyordum, 4/5/7 dalları "FARKLI" çıktı.
Üçünü de hiç ellemedim — fark yalnız biçim: felt ara değişken adlandırıyor
(`float cell = ...`), hub aynı ifadeyi satır içi yazıyor. Betik sayısal
değişmezlerin çoklu kümesini karşılaştıracak biçimde düzeltildi; Neon Cam
karma kullanmadığı için imzası dört hane BİREBİR aynı çıkıyor ve bağımsız
kanıt oluyor. Ders: metin karşılaştırması matematik karşılaştırması değildir.

Kapı bu kusurun hiçbir anında ateşlemedi ve ateşleyemezdi: dalın VARLIĞINI
denetliyor, imzasını değil — sekiz dal da yerindeydi. İmza kapısı yazmak ise
ölçütü tüketicisinden kopyalamak olur, yani yukarıdaki 1. maddede bedelini
ödediğim hata. `docs/KALAN_ISLER.md` madde 6 artık ikizliğin kendisi için
açık: doğru cevap kopyayı kaldırmak (`#include`), iki kopyayı karşılaştırmak
değil.

### 26e — Görsel taban kareleri bayat: 29 regresyon, benim değil

Düğme değişikliği kasıtlı bir görsel değişiklik olduğu için `visual.py`
koşuldu: **29 sahne REGRESYON**. Sessizce yeniden kaydetmek yerine kaymanın
KİME ait olduğu ölçüldü.

Elimde iki kare vardı: aynı sahne, biri ESKİ `ui_kit` ile, biri YENİ ile
(düğme değişikliğini doğrularken çekilmişti). İkisi de taban karesiyle
kıyaslandı:

| kare | taban karesinden fark |
|---|---|
| **eski** `ui_kit` ile | **0,17493** |
| **yeni** `ui_kit` ile | **0,17536** |

Benim değişikliğimin payı **0,0004** — eşiğin (0,010) kırkta biri.
Yani sahne, ben hiçbir şey yapmadan önce de taban karesinden 17 kat eşik
kadar uzaktı. Kayma bu oturumun biriken görsel işinden (palet, Theme, temas
gölgesi, yüzey, salon desenleri) geliyor; taban kareleri 25 Eylül–30 Eylül
tarihli.

**Yeniden KAYDEDİLMEDİ.** Taban karesini yenilemek "bugünkü görüntü doğrudur"
demektir ve 64 sahnenin hiçbiri bu gözle incelenmedi. Bu bir sahiplik kararı,
ölçüm kararı değil.


### 26f — Taban kareleri GERÇEKTEN bayat: gürültü sıfır, kayma gerçek

29 regresyonun "gerçek mi gürültü mü" olduğu, deponun kendi kuralıyla sınandı
(*aynı yapılandırmayı iki kez ölç*):

| ölçüm | sonuç |
|---|---|
| iki ardışık yakalama (bibo-bash) | **RMSE 0 — birebir aynı** |
| aynı yakalama ↔ taban karesi | **0,1754** |

Yakalama hattı kusursuz deterministik; fark gerçek. Geometrik kayma da değil
(±3 piksel süpürüldü, en iyi örtüşme dx=dy=0). Kanal ortalamaları
R −4,6 · G −2,5 · B +1,2 — serinleyen bir renk kayması, yani bu oturumun
palet/Theme/yüzey işinin toplamı.

**Ama göz fark görmüyor.** Sekiz sahnenin taban/şimdi karşılaştırması yan
yana konduğunda hiçbirinde gözle ayırt edilebilir bir bozulma yok. Yani
biriken değişiklik ölçülebilir ama görsel olarak zararsız — bu, re-record
kararını kolaylaştıran bilgi.

Fark dağılımı da tek sebep olmadığını gösteriyor:

| sahne | değişen piksellerin yeri |
|---|---|
| `card-royale__CanavarArenasi` | **%94 alt beşte bir** → düğme çubuğu |
| `card-royale__Holdem` | beş banda eşit yayılmış → düğme DEĞİL |
| `bibo-market__main` | %95 üst iki bant → düğme DEĞİL |

Yani "hepsi düğme değişikliği" demek yanlış olurdu; kontrol edildi.

**Taban kareleri hâlâ yenilenmedi** — karar sahibinindir.

---

## §27 — Karar dosyaları yazıldı, hiçbiri OKUNMUYOR (2026-10-30)

Bu belge (§18) sahibin "her biri bağımsız" teşhisini **karar dosyası eksikliğine**
bağlamıştı ve dosyalar yazıldı: `Palet` · `Tipografi` · `Hareket` · `Isik` ·
`TemasGolge` · `Stylize` · `FrameGrade` · `ValueScale`.

Bugün ölçüldü: **hiçbirini hiçbir oyun çağırmıyor.**

### Beni iki kez yanıltan sayım

İlk `grep` 8 `Hareket.`, 8 `Stylize.`, 7 `FrameGrade.` çağrısı buldu ve "kullanılıyor"
dedim. Hepsi **dosyanın kendi docstring'indeki kullanım örneğiydi**:

```
shared/.../hareket.gd:20:  ##  Hareket.uygula(tw, "ui_acilma").tween_property(...)
games/bibo-dash/.../hareket.gd:20:  ##  (aynı satırın kopyası)
```

Sekiz oyuna kopyalanmış bir docstring, sekiz "kullanım" gibi görünüyor. Yorumlar
ayıklanınca (`olu_anahtar.yorumsuz`) kalan: **sıfır**. Bu, aynı belgede §24'te
kaydedilen yanlış pozitifle birebir aynı desen — kendi yorumum kendi kapımı
kandırmıştı. Üçüncü kez olmasın diye kapıya karşı sınama olarak gömüldü.

### Sayımı ÜÇ KEZ düzeltmek zorunda kaldım

İlk üç sayım da yanlıştı ve üçünün sebebi de aynı: **kaynak dosyası, sınıf
adıyla aranınca görünmeyen yollardan kullanılıyor.**

1. **Yorum.** `grep "Hareket\."` 8 çağrı buldu; sekizi de aynı docstring'in
   sekiz oyuna kopyalanmış hâliydi. → yorumlar ayıklandı.
2. **Yol ile yükleme.** `AdBus` hiçbir yerde `AdBus.` diye çağrılmıyor ama
   card-royale onu `load("res://addons/.../ad_bus.gd").new()` ile kuruyor.
   İlk "ölü sınıf" listem reklam hattının tamamını ölü ilan edecekti.
3. **Kaynak örneği (`.tres`) + ördek tipi.** En sinsisi. bibo-market ışık
   sözleşmesini şöyle kullanıyor:

   ```gdscript
   var _isik: Resource = load("res://assets/isik.tres")
   _isik.uygula_gunes(sun)          # ortada hiç "Isik." yazmıyor
   UiKit.palet = load("res://assets/palet.tres")
   ```

   Yani "hiçbir oyun sözleşmeyi çağırmıyor" demek yanlıştı; doğrusu
   **sekiz oyundan biri çağırıyor.** Depoda 30 karar `.tres`i duruyor ve
   bunların yalnız **3'ünü** bir kod satırı yüklüyor (hepsi bibo-market'te).

### Düzeltilmiş ölçüm

| karar | kaynaktan geçen | elle yazılmış | bağlılık |
|---|---:|---:|---:|
| renk | 1 | 4377 | **%0,0** |
| punto | 0 | 133 | %0 |
| hareket (tween) | 0 | 162 | %0 |
| temas gölgesi | 0 | 41 | %0 |
| değer bandı | 0 | 245 | %0 |
| ışık | 17 | 23 | **%42,5** |

Işık tek istisna ve sebebi `ArtDirector` — ölçümle türetilmiş, gerçekten
çağrılan kaynak (bkz. §28). Oyun başına: bibo-bash %11 · bibo-dash %44 ·
bibo-market %50 · bibo-tumble %58.

**39 karar noktasının 34'ü tam olarak sıfır çağrı.** Teşhis doğru kondu,
reçete yazıldı, **ilaç bir oyunda içildi.**

### Kapı: `tools/qa/kaynak_baglilik.py`

Mutlak değil **yönlü (circir/ratchet)**: ölçülen en iyi bağlılığı
`docs/qa/baselines/_kaynak_baglilik.json` içinde tutar, yalnız **gerilemede**
kırmızı yanar. Sabit eşikli olsaydı ilk günden kırmızı kalırdı ve hafızadaki
kural işlerdi: *kırmızı bir kapı, kapı değildir.*

Karşı sınama dört şeyi doğrular: yüksek taban gerilemeyi görür · eşit taban
görmez · enjekte edilen çağrı oranı yükseltir · **yorum içindeki çağrı sayılmaz**.

### Kapsam hatası, ölçülerek düzeltildi

İlk sürüm `night-hunt`'ı 3B sanıp ışık satırına koydu; satır sıfır bölenle
sessizce düşüyordu. `Camera3D|DirectionalLight3D|Node3D` taraması `.tscn`'de
**sekiz oyunda da sıfır** verdi — çünkü 3B sahneler KODDA kuruluyor. `.gd`
eklenince: bibo-bash 120 · bibo-dash 120 · bibo-market 78 · bibo-tumble 52 ·
diğer dördü 0. 3B oyun sayısı **dört**.

---

## §28 — `Isik` sözleşmesi yazılmadan önce `ArtDirector` zaten vardı

`isik.gd` (2026-10-21) dört 3B oyunun ortak aydınlatma sözleşmesi olarak yazıldı.
Ama `art_director.gd` (2026-07-28) **aynı işi** yapıyordu, **ölçümle türetilmişti**
(`tools/qa/look.py`) ve **gerçekten çağrılıyordu** — dördünde de, 16 çağrı.

İki kaynak çelişiyor:

| | `Isik` (yazıldı, okunmadı) | `ArtDirector` (ölçüldü, çağrılıyor) | ÇALIŞANDA ölçülen |
|---|---|---|---|
| doygunluk | 1,08 | **1,40** | 1,40 · 1,40 · 1,40 · 1,42 |
| güneş tabanı | — | **1,00** | 1,05 · 1,35 · 1,20 · 0,90 |
| ambient tavanı | — | **0,32** | 0,26 · 0,32 · 0,32 · 0,52 |

Yani `Isik`i bağlamak, dört oyunda ölçülmüş bir kararı tahminle ezmek olurdu.
Hafızadaki kural: *sabiti değiştirmeden önce üstündeki yorumu oku; çoğu ölçülmüş
bir takas.* **`Isik` bağlanmadı.**

### Statik tarama bu soruyu CEVAPLAYAMAZDI

Kaynaktaki sayılar çalışandakiyle tutmuyor, çünkü `ArtDirector.grade()` sonradan
yazıyor:

| | kaynakta yazan | ÇALIŞANDA | |
|---|---|---|---|
| bibo-market güneş | 0,65 | **1,20** | belirteç tabanı uyguladı |
| bibo-market oran | 1,18 | **3,75** | |
| bibo-dash pozlama | (yok) | **0,58** | |

Statik bir araç bibo-market'i "oran 1,18, bandın çok altında" diye kırmızı
yakardı; gerçek 3,75 ve band içinde. Bu yüzden kapı (`tools/qa/isik_sozlesmesi.py`)
oyunu **gerçekten açar** (`play.gd` + `QA_ISIK=1`) ve çalışan `Environment` ile
`DirectionalLight3D`den okur. Rapor kaç `Node3D` görüldüğünü yazar: `ucb=0` →
*ölçmedim*, "uyuyor" değil.

---

## §29 — bibo-tumble: ölçülmüş düzeltme 32 dünyada geri alınıyordu

Çalışma anında ölçüldü: güneş **0,90** · ambient **0,52** · oran **1,73**.
Oysa `_build_world` şunları çağırıyor:

```gdscript
ArtDirector.grade(env, 0.46)   # ambient tavanı 0,32
ArtDirector.key(sun, 1.25)     # güneş tabanı 1,25
```

ve hemen üstünde kendi yorumu şunu diyor: *"ÖLÇÜLDÜ: karenin %92,8'i beyaza
yapışmıştı … nötr ortam ışığının 0,50'de kalmasıydı. Belirteç ikisini de
düzeltir."*

Düzeltme ekrana hiç ulaşmıyordu. `apply_world()` kurulumdan SONRA çalışıp ham
değerleri geri yazıyor:

```gdscript
_env_ref.ambient_light_energy = float(wdef["amb_e"])   # tavanı siler
_sun_ref.light_energy = float(wdef["sun_e"])           # tabanı siler
```

`dunyalar.json`daki **32 dünyanın 32'si** tavanın üstünde (0,48–0,62) ve dördünde
bir tanesi (d03, oran **0,89**) ambient'i güneşten GÜÇLÜ yapıyor — belirtecin
"nötr güçlü dolgu formu öldürür" diye adlandırdığı ortak hatanın ta kendisi.

**Düzeltme:** dünya değerleri belirteçten geçirildi (belirteç tabanlı/tavanlı
olduğu için dünyanın kararını ezmez, yalnız bandın dışına çıkmasını engeller).

| | önce | sonra |
|---|---|---|
| güneş | 0,90 | **1,00** |
| ambient | 0,52 | **0,32** |
| güneş/ambient oranı | 1,73 (band dışı) | **3,12** (band içi) |
| taban karesine RMSE | — | **0,0281** (görünür) |

### figureground bu değişikliği YARGILAYAMADI — ölçülen gürültü

Önce/sonra tek koşuyla karşılaştırdım ve kahramanın kontrastı 3,45 → 2,88
düşmüş göründü; neredeyse düzeltmeyi geri alıyordum. Aynı kodu üç kez
koşturunca sebep çıktı:

| | koşu 1 | koşu 2 | koşu 3 | ortanca |
|---|---|---|---|---|
| ÖNCE kahraman | 3,35 | 3,27 | 3,33 | **3,34** |
| SONRA kahraman | 2,88 | 3,54 | 3,58 | **3,54** |

Tek koşudaki yayılım (0,70) ölçmeye çalıştığım etkiden (0,57) **büyük**. Araç
sabit kare sayısında donduruyor; kahraman o anda koşu döngüsünün farklı bir
pozunda oluyor, figür listesi bile 7 ↔ 8 arasında değişiyor. Ortancalara
bakıldığında kahraman **iyileşiyor** (3,34 → 3,54), ama bu araçla tek koşuluk
bir önce/sonra karşılaştırması yapılamaz. Bu gürültü `figureground.py`
docstring'ine ölçülmüş hâliyle yazıldı.

Karar gözle de doğrulandı: arka plan bantları birbirinden daha iyi ayrışıyor,
kahraman en az eskisi kadar okunuyor, hiçbir yer siyaha ya da beyaza yapışmıyor.

---

## §30 — Paleti bağlamak, bağlamadan ÖNCE ölçüldü (2026-10-30)

Beş oyunda `assets/palet.tres` duruyor (ton ailesi × 9 kademe, 16 anlamsal rol)
ve yalnız bibo-market onu yüklüyor: `UiKit.palet = load("res://assets/palet.tres")`.
Diğer dördünde tek satır eksik.

### Önce iki tuzak arandı, biri bulundu

**1. Eksik rol = MACENTA.** `Palet.al()` tanımsız bir rol için `Color.MAGENTA`
döndürür. `UiKit` dört rol istiyor: `dugme_ikincil` · `dugme_ikincil_ust` ·
`dugme_ikincil_yazi` · `golge`. Beş palette de dördü tanımlı ve işaret ettikleri
ton aileleri mevcut — **tuzak yok**.

**2. Kontrast.** Bu tuzak GERÇEKTİ ve bağlamadan önce yakalandı:

| | yazı/gövde kontrastı |
|---|---|
| şu anki sabit mor (`#26213F` + `#EDE7FF`) | **12,70:1** |
| palet bağlanınca (k800 gövde + k200 yazı) | **3,79 – 5,19:1** |

Yani paleti olduğu gibi bağlamak **tutarlılığı artırırken okunurluğu WCAG AA'nın
(4,5:1) altına indirecekti** — üstelik bibo-market zaten bağlı olduğu için
**bu kusur bugün canlıda duruyordu: 3,79:1.**

### Çözüm: rolü kaydır, paleti değil

Rampanın tamamı tarandı ve 4,5:1'i aşan her kademe çifti bulundu. Üç rol birer
kademe kaydırıldı (gövde k800→**k900**, üst k700→**k800**, yazı k200→**k100**):

| oyun | aile | gövde | yazı | yazı/gövde |
|---|---|---|---|---|
| bibo-bash | h040 | `#564013` | `#F7E3B9` | **7,72:1** |
| bibo-dash | h000 | `#662016` | `#FCC4BD` | **7,76:1** |
| bibo-market | h040 | `#6B4F17` | `#FFEABF` | **6,39:1** (3,79'dan) |
| bibo-tumble | h020 | `#6B2903` | `#FFCCAF` | **7,47:1** |
| night-hunt | h040 | `#382A03` | `#E8D6A1` | **9,65:1** |

Sabit mordan (12,70:1) düşük ama o mor **hiçbir oyunun paletine ait değildi** —
"tek karede üç ton ailesi" bulgusunun üçüncü ailesiydi.

**Tablodaki değer bir TABANDIR, kesin değer değil.** Gövdenin TONU çağrı
yerindeki aksandan gelir (`_aksan_tonu`), PARLAKLIĞI paletten; yazı rengi
tamamen paletten. Aynı HSV parlaklığında sarı en aydınlık tondur, yani aksan
tonu sarıdan uzaklaştıkça gövde KOYULAŞIR ve kontrast **yükselir**. Ölçülen
6,39:1 bu yüzden en kötü durumdur.

### Bağlandı

Beş oyunun beşi de artık paletini yüklüyor (`bibo-bash · bibo-dash ·
bibo-market · bibo-tumble · night-hunt`). Ölü karar kaynağı sayısı 34 → **30**.

⚠ Oranın kendisi ÇAĞRI YERİ sayar, etki değil: tek bir `UiKit.palet = load(...)`
satırı o oyundaki bütün ikincil düğmeleri besler ama oranı 1 artırır. Oran bir
hedef değil bir YÖN ölçüsüdür (`kaynak_baglilik.py` docstring'inde de yazılı).

### İkinci kontrast yüzeyi: BİRİNCİL düğme yazısı

`golge` rolü yalnız gölge değil, **birincil düğmenin yazı rengidir**
(`_p("golge", Color("#1A1024"))`). Palet bağlanınca o da değişiyor:
`#1A1024` → `notr.k900` (oyuna göre `#171717`–`#2C2C2C`), yani biraz AÇILIYOR.

Varsayımsal bir kırmızı aksanla (`#E2564B`) beş oyunun dördü AA'nın altına
düşüyordu (3,72–4,17:1). Ama **gerçekte hangi aksanların geçildiği sayıldı** —
`apply_button(b, Color("..."))` çağrılarının tamamı:

| oyun | kullanılan aksanlar | eski | yeni |
|---|---|---|---|
| bibo-bash | `#FF6B57` `#FFC857` | 6,55:1 | **5,51:1** ✓ |
| bibo-dash | `#FFD166` | 12,74:1 | **9,84:1** ✓ |
| bibo-market | `#FF6B57` `#FFC857` | 6,55:1 | **4,92:1** ✓ |
| bibo-tumble | `#FF6B57` | 6,55:1 | **4,92:1** ✓ |
| night-hunt | `#F2C230` | 10,96:1 | **10,64:1** ✓ |

Hepsi AA üstünde ama **pay inceldi: en kötü 4,92:1, eşik 4,5:1.** Bundan sonra
birincil düğmeye daha koyu ya da daha kırmızı bir aksan geçilirse yazı eşiğin
altına düşer. Varsayımsal kırmızıyla ölçülen 3,72:1 bunun ne kadar yakın
olduğunu gösteriyor.

### Etki yarıçapı: yalnız DÜĞMELER

`UiKit`te paletten okuyan beş yer var ve beşi de `apply_button` içinde:
`golge` (birincil yazı) · `dugme_ikincil_ust` · `dugme_ikincil` (×2, gövde ve
dudak) · `dugme_ikincil_yazi`. Palet bağlamak başka hiçbir yüzeye dokunmaz.

Tek yan etki: eski sabitlerin alfası 0,96–0,98'di, palet renkleri tam opak
(1,0). Yani ikincil düğme %2–4 daha az saydam. Ölçülebilir ama görünür
olmayacak kadar küçük; kayıt edildi ki sonraki kare farkında şaşırtmasın.

### Görsel kapı yedi oyunda TEK EKRAN görüyor

Palet bağlandıktan sonra ölçülen kare farkları:

| oyun | fark | ne değişti |
|---|---|---|
| bibo-dash | 0,0353 | duraklat düğmesi + kare fazı |
| bibo-tumble | 0,0306 | ışık düzeltmesi (§29) |
| bibo-bash | 0,0165 | ZIPLA/YUMRUK düğmeleri |
| bibo-market | 0,0085 | eşiğin altında kaldı |
| **night-hunt** | **0,0000** | **hiç değişmedi** |

night-hunt `apply_button`ı BEŞ yerde çağırıyor (`hud.gd:466` ikincil düğme
dahil) ama hiçbiri açılış ekranında değil — hepsi ayar/duraklat panelinde.
Yani değişiklik doğru, **kapı göremiyor.**

`visual.py` kart oyunu dışındaki yedi oyunda **oyun başına tek sahne**
(`main`) yakalıyor. Ayar paneli, duraklat ekranı, sonuç ekranı, mağaza —
hiçbiri taban karesine sahip değil. Bu, kayıt sırasında ortaya çıkan
"20 card-royale sahnesinin hiç tabanı yokmuş" bulgusunun aynısı: araç yalnız
KENDİ listesini sayıyor, eksik olanı bildirmiyor.

---

## §31 — Punto göçü: değişmemesi gereken bir değişiklik (2026-10-30)

`tipografi.tres` sekiz oyunda da `UiKit.PUNTO` ile **birebir aynı** (micro 18 ·
caption 22 · muted 22 · label 26 · body 30 · value 42 · panel_title 46 ·
title 72). Bu, göçün doğruluğunu sınamak için ender bir fırsat verdi:

> **Doğru yapılmışsa görsel kapı 0,0000 demeli.** Sıfırdan farklı her sayı
> bir hatadır, bir iyileştirme değil.

Yapılan:
* `ui_kit.gd`e `static var tipografi` ve `_punto(rol)` eklendi; kaynak yoksa
  `PUNTO` sabitine düşer, yani **kısmi bağlama güvenlidir** (bağlanmamış bir
  sahne aynı değerleri kullanmaya devam eder).
* `shared/` + yedi kopya — dağıtımdan sonra sekizinin de md5'i aynı doğrulandı.
  (aurora-2048'de `ui_kit.gd` yok ve UiKit hiç kullanılmıyor; dokunulmadı.)
* Yedi oyunda `UiKit.tipografi = load("res://assets/tipografi.tres")`.
* `UiKit.PUNTO["caption"]` gibi DOĞRUDAN okuyan yerler (`game_shell.gd`)
  sabiti okumaya devam ediyor; kırılmadı.

### Göçün asıl hedefi aurora, ve orada UiKit yok

Kaynakta sayı yazan `add_theme_font_size_override("font_size", N)` çağrıları
sayıldı — toplam **33**:

| oyun | doğrudan punto yazımı |
|---|---:|
| **aurora-2048** | **26** |
| card-royale | 4 · okey-classic 2 · night-hunt 1 |
| **dört bibo oyunu** | **0** |

Dört bibo oyunu zaten `apply_label`den geçiyor. 33 değerin **20'si ölçek
DIŞI** (34 · 58 · 24 · 15 · 27 · 38 …) ve neredeyse tamamı aurora'da —
ama aurora `UiKit`i hiç kullanmıyor, `ui_kit.gd` kopyası bile yok. Yani
tipografi tutarsızlığının gövdesi bu kancayla kapanmaz; ayrı bir iş.

### Tahmin tuttu: 63/64 sahne **0,0000**

Punto göçünden sonra tam görsel kapı koşturuldu. 64 sahnenin **63'ü tam olarak
0,0000** — yani göç gerçekten davranış-nötr. Bu, "doğru yapıldıysa hiçbir şey
değişmemeli" tahmininin sınanması ve geçmesidir.

### Tek istisna bir TUZAK çıkardı: `shoot()` determinizmi DERLEMEYE BAĞLI

bibo-dash 0,0181 verdi. Punto değerleri sabitle birebir aynı olduğuna göre bu
imkânsız görünüyordu. İki yeni yakalama alındı:

    iki yeni yakalama arası ... 0.0000   (birebir aynı)
    her ikisi ↔ taban ......... 0.0181   (aynı fark)

Yani yakalama deterministik ve fark GERÇEK. Farkın nerede olduğuna bakıldı:

| bant (y) | değişen piksel |
|---|---|
| 0–640 (tüm HUD) | **%0,00** |
| 640–960 (kahraman) | %0,58 · %2,17 |
| 960–1280 | %0,02 |

Kutu: x 328–646, y 711–962 — **yalnız koşan kahraman.** Kareye bakıldı:
aynı kıyafet, aynı renk, aynı ışık, **farklı koşu pozu.**

**Sebep:** `shoot()` sabit bir kare sayısında donduruyor. `_ready`e eklenen tek
bir `load()` başlangıç maliyetini değiştiriyor ve donma anı koşu döngüsünün
başka bir fazına denk geliyor. Punto hiçbir şeyi değiştirmedi — HUD %0,00 bunu
kanıtlıyor; değişen sadece hangi karenin yakalandığı.

⚠ **Genel kural:** `shoot()` determinizmi AYNI DERLEME içindedir, kod
değişiklikleri arasında DEĞİL. Başlangıç maliyetini değiştiren her düzenleme,
hareketli bir sahnede görünüşle ilgisi olmayan bir "regresyon" üretebilir.
Kapı ikisini ayırt edemez; fark hangi BÖLGEDE diye bakmak ayırt eder.

---

## §32 — Tween göçü: ölçek önce DÜZELTİLDİ, sonra bağlandı (2026-10-30)

Punto göçü "tek piksel değişmemeli" diye başlamıştı ve öyle bitti. Tween
göçünün sözü bunun tam tersidir: **fark BEKLENİR**, çünkü düzeltilen şey
sürenin kendisi değil EĞRİSİDİR.

### Önce ölçüm — ve ölçümün ilk hâli yanlıştı

Satır sonuna bakan `grep` 65 süre literali buldu. Doğru sayı **130**: bir
`tween_property(...)` çağrısının ardından `.set_trans(...)` zincirlendiğinde
sayı satırın sonunda değil ORTASINDA kalıyor. Dengeli parantezle ayrıştıran
bir tarayıcı yazılınca gerçek tablo çıktı:

```
139 tween çağrısı · 130 literal süre · 34 farklı değer · 9 değişken/ifade
```

Aynı hata ikinci kez de vurdu: ilk "68 çağrı doğrusal" sayımı `\` ile alt
satıra taşan `.set_trans` zincirlerini göremiyordu. okey-classic'in üç
tween'i bu yüzden "doğrusal" görünüyordu; aslında eğrileri vardı. Düzeltilmiş
tarayıcı satır devamlarını birleştiriyor ve bunu bir karşı sınama ile
koruyor — **bu araç, kendi düzelttiği 32 çağrıyı kusur sayabilecek bir
hataya iki satır uzaklıktaydı.**

### Ölçek altı kademeyi kapsıyordu, ama üç zamanı kapsamıyordu

130 literalin **122'si** altı kademeden birine %35 içinde oturdu (ortalama
bağıl sapma %12). Oturmayan 8 çağrı rastgele değildi, üç kümedeydi ve
hiçbiri bir GEÇİŞ değildi:

| küme | adet | ne olduğu |
|---|---|---|
| 0,03–0,05 | 6 | ekran sarsıntısının TEK ADIMI |
| 1,60 | 2 | menü başlığının nefes DÖNGÜSÜ |
| 2,60 | 1 | bir uyarının OKUNMA süresi |

Üçü de ölçeğe zorlanmadı. Sarsıntı adımını `anlik`e (0,08) yuvarlamak
night-hunt'ın sarsıntısını 0,20 sn'den 0,40 sn'ye çıkarırdı — görünür biçimde
ağırlaşır. 2,6 sn ise bir hareket süresi değil; metnin uzunluğuna bağlı
olmalıdır, sabite değil (`okuma_suresi(metin)` bunu yapar).

### Sözlük UI'ya göre yazılmıştı, kod öyle değildi

İlk dokuz olay sınıfının altısı UI olayıydı. 139 çağrı sayılınca en kalabalık
hareketler UI değildi: 10 vuruş, 10 toparlanma, 12 belirme, 6 vurgu. Bunları
`ui_basma`ya zorlamak adlandırmayı yalan yapardı — bir yumruk düğmeye basmak
değildir. Sözlük 9 → 18 sınıfa çıktı; her yeni sınıfın gerekçesi kaynakta
ölçülen çağrı sayısıyla birlikte yazılı.

`solma` da ölçümle **düzeltildi**: `orta` (0,24) olarak yazılmıştı, oysa
depodaki 13 sönme çağrısının ortancası 0,45. Değer ölçeğin kendi içinden
seçilmişti, koddan değil. `uzun` (0,40) yapıldı.

### Doğrusal olmak bir karar olabilir — yazılıysa

Sarsıntı DOĞRUSAL kalmalıdır: rastgele iki nokta arasında eğri, titremeyi
yumuşatır ve sarsıntı olmaktan çıkarır. Bu yüzden `"sarsinti"` sınıfı
`TRANS_LINEAR` yazar. Fark şudur: **artık doğrusal, yazılmadığı için değil,
yazıldığı için doğrusal.**

### Cephe `UiKit`e kondu, sonra GERİ ALINDI

Erişimciler önce `UiKit`e konuldu — palet ve tipografi orada duruyordu,
tutarlı görünüyordu. İki ölçülebilir sebeple `Hareket` sınıfının kendisine
taşındı:

1. **aurora-2048'de `ui_kit.gd` YOK.** Sekiz oyunun yedisi bir biçimde, biri
   başka biçimde yazsaydı, göçün amacı olan tekliği göçün kendisi bozardı.
2. **`kaynak_baglilik.py` bağlılığı `Hareket.` deseniyle sayar.** Çağrı yeri
   `UiKit.sure(...)` yazdığı sürece kapı SIFIR görürdü — yapılan işi ölçen
   kapı, işi göremezdi. Ölçülmeyen iş yapılmamış sayılır.

### Ölçek iki kez daha DÜZELTİLDİ — kod ölçeğe değil, ölçek koda uydu

`solma` gibi `tasima` da yanlış yazılmıştı: SINE + EASE_IN_OUT. Oysa depodaki
yedi "bir şeyi yerine taşı" çağrısının **yedisi de** yavaşlayarak varıyordu
(QUAD+OUT ×5, CUBIC+OUT ×2); hiçbiri yavaş başlamıyordu. QUAD + EASE_OUT
yapıldı. İki düzeltmenin ortak kökü aynı: değerler ölçeğin kendi içinden
seçilmiş, koddan okunmamıştı.

Sonradan ölçülerek eklenen iki sınıf daha:

* `salinim` — bibo-market "kibar ret sallanması"nı **aynı dosyada iki kez**
  ayrı yazmıştı: `_wobble` 0,06·0,10·0,06 ve `try_serve` 0,08·0,12·0,08.
  Aynı hareket, iki zamanlama. Teşhisin ("her biri bağımsız") tek dosya
  içindeki hâli.
* `yukselis` — olayın yerinde beliren ve yükselerek sönen sayı. Dört oyunda
  var, üçünde zaten QUAD+OUT (0,70 · 0,70 · 0,60), biri doğrusaldı (0,90).

### Yapılan ve ölçülen

| | önce | sonra |
|---|---|---|
| eğrisiz (doğrusal) hareket tween'i | 34 | **0** |
| hareket tween'i kaynaktan geçen | 0 | **93 / 93** |
| saydamlık tween'i kaynaktan geçen | 0 | **36 / 36** |
| elle yazılmış tween süresi | 130 | **0** |
| ham `Tween.TRANS_*` çağrısı (oyun kodu) | 59 | **1** |
| olay sınıfı | 9 | 20 |
| `Hareket.etkin` bağlayan oyun | 0 | **8 / 8** |
| hareket bağlılığı (kapı) | %0 | **%66,7 – %76,9** |
| ölü karar kaynağı | 23 | **15** |

### Yirmi sınıfın altısının bugün çağıranı yok

`carpma · kutlama · sahne · ui_basma · ui_kapanma · yerlesme` — hiçbir çağrı
yeri yok. Bu bir kusur değil ama **söylenmesi gereken bir gerçek**: sözlüğün
%30'u bugün kullanılmıyor, yani ölçeğin o kısmı hâlâ koddan değil tasarımdan
geliyor. İki sebep var ve ikisi de ölçüldü:

* `ui_basma` — düğmeye basılınca ölçek TWEEN'SİZ atanıyor (`b.scale =
  Vector2(0.92, 0.92)`), geri dönüş tween'li. Yani basış anı zaten ani.
* `kutlama · sahne · yerlesme` — depoda karşılığı olan hareket yok. Kutlama
  dizileri parçacık ve ses ile yapılıyor, tam ekran sahne geçişi hiç yok.

Bu altısı, bir sonraki içerik turunda ya KULLANILACAK ya da SİLİNECEK.
Kullanılmayan bir sınıf, kullanılmayan bir karar dosyasının küçük hâlidir.

Kalan tek ham eğri `card-royale/hit_spark.gd`: darbe halkasının QUART+OUT
sönümü. Süresi ölçekten geliyor, eğrisi KASITLI yerinde bırakıldı ve sebebi
kaynağa yazıldı — SINE+OUT halkayı yumuşatır ve darbe hissini alır. Ölçeğin
kapsamadığı bir VFX eğrisidir; ölçeğe zorlanmadı, **istisna olduğu yazıldı.**

### Zaman olmayan iki sayı da düzeldi

`tween_interval` çağrıları hareket değildir ama aynı tutarsızlığı taşıyordu:

* **Okuma süresi** dört yerde sabitti (0,5 · 1,0 · 1,1 · 2,6) ve metnin
  uzunluğundan bağımsızdı. Artık `Hareket.okuma(metin)` — taban + karakter.
* **Parçacık temizlik gecikmesi** iki oyunda sabitti: aurora `lifetime 0,55`
  için 0,9 (pay 0,35), card-royale `lifetime 0,7` için 1,1 (pay 0,40). Aynı
  karar, iki sayı — ve ömür büyütülürse sabit gecikme parçacıkları
  **ortasında keser, kimse fark etmeden.** Artık
  `pt.lifetime + Hareket.sure("solma")`.

### Yeni kapı: `tools/qa/hareket_egrisi.py`

`kaynak_baglilik.py` "kaynak çağrılıyor mu" diye sorar. Hareket için asıl
soru bu değil: bir tween'in kusuru süresinin elle yazılması değil,
**eğrisinin hiç olmamasıdır**. Yeni kapı yalnız uzayda yer değiştiren
özellikleri sayar (`scale · position · rotation · offset · …`); `modulate`
ayrı sütunda bilgi olarak durur, çünkü saydamlıkta doğrusal geçiş yaygın ve
savunulabilir bir uygulamadır. Circir: ölçülen en düşük eğrisiz sayı
saklanır, kapı yalnız ARTIŞTA kırmızı yanar.

---

## §33 — Renk: kabuk ile içerik AYNI ŞEY DEĞİL (2026-10-30)

`palet.py --kapi` sekiz oyunun sekizini de kırmızı gösteriyordu: 4716 renk
kullanımı · 1825 benzersiz · **903 ΔE<6 küme**, hedef oyun başına 12. Bu sayı
doğru ama **soru yanlıştı.**

### Renkler nerede duruyor — ölçüldü

Satır bağlamıyla sınıflandırıldığında kullanımların **%65'i** bir arayüz
çağrısında değildi. Nerede olduklarına bakılınca üç yer çıktı:

```
anonim (satır içi)   1847  %69
sözlük anahtarı       589  %22     ← tema/dünya/skin tabloları
üye değişken          212  % 8
sabit (const)          18  % 0.7
```

En kalabalık tek kalem: card-royale'de `back×225` ve `felt_top×144`. Bunlar
`theme_store.gd` içinde `# <URETILEN_TEMALAR>` işaretli, bir üreteçle yazılmış,
kontrast oranları ÖLÇÜLMÜŞ 48 temalık bir katalog. Yani **tutarsızlık değil,
yönetilen içerik çeşitliliği.** Onları 12 renge indirmek oyunu yoksullaştırırdı.

Doğru ayrım şu:

| katman | ne | doğru hedef |
|---|---|---|
| **kabuk** | panel · düğme · yazı · kenar · perde · HUD | oyun başına ~10 belirteç, paletten |
| **içerik** | tema · dünya · kart arkası · taş · prop | çok olabilir, ama ÜRETİLMİŞ ve ÖLÇÜLMÜŞ olmalı |

card-royale içerik katmanını zaten yönetiyor (üreteç + `kart_arkasi_check.gd`).
Diğer yedi oyun yönetmiyor — asıl açık orada, renk SAYISINDA değil.

### Paylaşılan kit yedi oyuna aynı MORU dağıtıyordu

Kabuk tarafında kök sebep tek dosyadaydı. `ui_kit.gd` yedi oyuna kopyalanmıştır
ve içinde yedi gerçek renk kararı sabit yazılıydı:

| ne | eski değer | ne oldu |
|---|---|---|
| perde (tam ekran karartma) | `Color(0.03, 0.02, 0.07)` mor-siyah | **saf siyah** — ton taşımaz |
| simge plakası | `Color(0.05, 0.04, 0.10, 0.55)` mor | perde rengi |
| yazı konturu | `Color(0.05, 0.03, 0.1, 0.8)` mor-siyah | `golge` rolü |
| panel gölgesi | sabit siyah | `golge` rolü |
| hayalet düğme yazısı | `#CFC6E8` lavanta | `metin_perde` rolü (yeni) |
| pasif düğme yüzeyi | üç sabit gri | `kenar` rolünden türetilir |
| simge satırı varsayılanı | `#FF6B57` (bibo-bash'in mercanı) | `vurgu` rolü |

Perde için **bilerek palet rolü kullanılmadı**: perde bir yüzey değil bir
parlaklık işlemidir. Saf siyah yapı gereği ton taşımaz ve rampanın en koyu
kademesinden de koyudur. Ölçüldü: beyaz sahnede %62 alfayla panel/karartılmış
zemin kontrastı siyahta **5,74:1**, nötr k900'de (#222222) **4,55:1** — ikincisi
AA sınırına değiyor. Rol kullanmak karartmayı zayıflatırdı.

`metin_perde` rolü ise YENİ ve gerekçesi ölçülebilir: `metin`, uygulama
yüzeyine göre tanımlıdır ve aydınlık bir oyunda KOYU olur; perde ise her
bantta koyudur. Aynı rolü kullanmak aydınlık oyunlarda koyu-üstüne-koyu
üretirdi.

### Üreteç artefaktı düzeltiyordu, kendini değil

`dugme_ikincil_yazi` kontrastı §30'da beş `.tres` dosyasında ELLE
düzeltilmişti. Üreteç düzelmemişti: bir sonraki `--yaz` düzeltmeyi **sessizce
geri alacaktı** — ve bu tur tam olarak o oldu, fark diffte yakalandı.

Üç düzeltme yapıldı ve üçü de sabit değil ÖLÇÜM:

1. Denetlenen çiftlere `dugme_ikincil_yazi / dugme_ikincil` eklendi.
2. Düzeltme yönü artık türün bandından TAHMİN EDİLMİYOR; rampa taranıp
   AA'yı sağlayan kademeler arasından özgüne en yakını seçiliyor. Eski kod
   yönü `aydinlik`ten türetiyordu ve bu, zemini rampanın kendisinden gelen
   bir çift için yanlıştı.
3. Yazı tek başına yetmezse **dolgu da aranıyor**. bibo-market'te şarttı:
   altın ailesinin hiçbir kademesi k800 dolgu üstünde AA vermiyor (azami
   3,79). Dolgu k900'e inince 5,98 oldu.

Eşik artık çift başına yazılı: zemin üstü metin **4,5**, bir bileşenin kendi
dolgusu ile kendi yazısı **5,5**. İkincinin gerekçesi: iki renk aynı ton
ailesindense ayrışmayı taşıyan tek kanal parlaklıktır, oran vaat ettiğinden
düz okunur. Sekiz oyunun sonucu: **5,53 – 9,27**.

### Kimlik sayımla değil BEYANLA belirlenir

Üreteç `vurgu` rolünü "en doygun belirgin aile" sezgisiyle seçiyordu. Beş
oyunun dördünde bu, oyunun kendi kodunda İLAN ETTİĞİ aksanla çelişiyordu —
ikisi resmen takas olmuştu:

```
bibo-bash   ilan #FF6B57 (mercan)  ↔ sezgi #FFC857 (altın)
bibo-dash   ilan #FFD166 (altın)   ↔ sezgi #FF6B57 (mercan)
```

Artık üreteç oyunun kendi `scripts/` ağacından aksanı okuyor ve o ailenin
ÇAPASINI marka rengine koyuyor. Sıklık kaybeder: bibo-tumble'da ilan edilen
#FFC857 12 kez, en çok kullanılan #FFD166 24 kez geçiyordu; sıklığa uyulunca
palet oyunun kimliğini "daha sık yazılmış komşusuyla" değiştiriyordu.

⚠ **Paylaşılan dosyalar ilan sayılmaz.** `game_shell.gd` dört oyuna
kopyalanmıştır ve içinde `var _accent := Color("#FFC857")` yazar. Onu "ilan"
saymak, ölçülen kusuru paletin İÇİNE taşırdı.

Sonuç: ilan eden beş oyunun **beşinde** `palet.vurgu` = ilan edilen renk,
birebir. Yani aksanı paletten okumak tek piksel değiştirmez.

### Kontrast eşiği KROMA sorununu çözmez — gözle görüldü

Aksan ailesi marka rengine çapalanınca bibo-bash'in ikincil düğmeleri altın
ailesinden mercan ailesine geçti. Görsel kapı 0,0202 verdi; kareye bakılınca
görülen şey beklenen değildi:

```
dolgu  #812C20  (koyu mercan)
yazı   #F7C1B9  (açık pembe)     ← ölçülen oran 7,34:1, yani AA'nın çok üstü
```

**Oran geçiyordu ama kare ucuz duruyordu.** Pembe-üstüne-pembe, aradaki
parlaklık farkı ne olursa olsun DÜZ okunur: oran ton ve doygunluk farkını
saymaz. Bir paragraf önce yazdığım "aynı ailede eşiği 5,5'e çek" önlemi bunu
çözmez, çünkü sorun parlaklık değil **kroma**.

Doğru çözüm yapısaldır ve stüdyo düğmelerinin tamamında böyledir:

> **dolgu kimliği taşır (aksan ailesi) · yazı okunurluğu taşır (nötr)**

`dugme_ikincil_yazi` artık `notr.k100`. Sekiz oyunda sonuç 5,68 – 9,09 ve
kare gözle doğrulandı: beyaz yazı net, düğme marka renginde.

⚠ Bu, "kapı yeşil ama ürün kötü" sınıfının temiz bir örneği. Üç sayı
(4,32 → 7,34 → 9,09) hep yükseldi; aradaki 7,34 **en kötü görünen** hâldi.
Ölçü tek başına yön vermedi; yönü KAREYE BAKMAK verdi.

### Açık kalan ve SAHİBİNE AİT olan karar

`docs/BRAND_GUIDE.md` yedi renk sayıyor ve adları oyunlara işaret ediyor:
**Dash Lime** `#B8FF65` · **Merge Gold** `#FFC857` · **Fail Magenta**
`#FF5FD2` · **Signal Coral** `#FF6B57`. Bugünkü durum:

| oyun | marka adının işaret ettiği | bugün kullanılan |
|---|---|---|
| bibo-bash (chaos) | Signal Coral `#FF6B57` | `#FF6B57` ✓ |
| bibo-market (merge) | Merge Gold `#FFC857` | `#FFC857` ✓ |
| bibo-dash (dash) | **Dash Lime `#B8FF65`** | `#FFD166` ✗ |
| bibo-tumble (fail) | **Fail Magenta `#FF5FD2`** | `#FFC857` ✗ |

İki oyun kendi marka renginden kaymış ve biri (bibo-tumble) bibo-market'le
AYNI altını kullanıyor — dört oyunun üçü altın. Bu bir mühendislik kusuru
değil bir MARKA KARARI, bu yüzden tek taraflı değiştirilmedi. Mekanizma
hazır: her oyunun aksanı tek yerde ilan ediliyor, palet onu çapalıyor,
kabuk ondan besleniyor. Karar verilirse değişiklik oyun başına TEK SATIR.

# ÜRETİM SIRASI — bütünlük programı

> 2026-10-21 · Kaynaklar: [`BUTUNLUK_OLCUMU.md`](BUTUNLUK_OLCUMU.md) (ölçüm) ·
> [`ARASTIRMA_2026-10_BUTUNLUK.md`](ARASTIRMA_2026-10_BUTUNLUK.md) (10 alan, 207 bulgu, 77 kaynak)
>
> Sahibin talebi: görseli · sesi · içeriği · animasyonu rakip seviyesine çıkarmak;
> olmayanı o kalitede üretmek; kötü görüneni değiştirmek, gerekirse kökten yapmak.

---

## 0. YÖNETİCİ ÖZETİ — neden bu sıra

Ölçüm tek bir şey söylüyor: **sorun varlık kalitesi değil, ortak karar dosyalarının
yokluğu.** 1828 renk · 47 tween süresi · 25 font boyutu · 0 Theme · 0 bus düzeni.

Bundan iki kural çıkıyor ve sıranın tamamı bu ikisine dayanıyor:

1. **Karar dosyası olmadan varlık eklemek tutarsızlığı ARTIRIR.** Bugüne kadar
   21 paket indirildi, hepsi "daha fazla model"; bütünlük katmanı hiç alınmadı.
   Sonuç: ~2.200 ölü dosya ve 904 renk kümesi.
2. **DEĞER renkten önce gelir** (Riot'un kılavuz sırası: Gameplay → Value → Color
   → Shapes → Timing). Bizim ölçülen farkımız da renk değil değer: rakip %8 koyu /
   %59 açık, biz %49 koyu / %9 açık. Orta ton ve doygunluk zaten uyuyor.

**Bu yüzden önce altı karar dosyası, sonra değer bandı, sonra renk, en son içerik.**

---

## 1. SIRA

Süreler **iş bloğu** cinsinden (bir blok ≈ kesintisiz bir çalışma oturumu).
Her adımın sonunda bir **kapı** var; kapı geçmeden sonraki adım başlamaz.

### ✅ ADIM 0 — TAMAMLANDI (2026-10-21): eksik doku atlası
1.290 glb var olmayan `Textures/colormap.png` arıyordu; bibo-market'te ürünlerin
%96'sı gri bloptu. Kimlik doğrulamalı onarım yapıldı, `tools/qa/doku.py` kapısı
karşı sınamasıyla yazıldı. **EKSİK: 0.**

---

### ADIM 1 — Altı karar dosyası · **4 blok** · ⛔ her şeyin önkoşulu

> **DURUM 2026-10-22: ALTI DOSYA DA ÜRETİLDİ.**
> 1a palet 5/8 · 1b tipografi 8/8 · 1c hareket 8/8 · 1d tema 5/8 ·
> 1e bus düzeni 8/8 · 1f ses-anlam ✅ (bibo-market'e uygulandı)
>
> ⚠ **Kapılar hâlâ KIRMIZI ve bu doğru:** dosyalar var, kod henüz onlara
> göç etmedi (737 override duruyor). Göç Adım 1'in ikinci yarısı.
>
> **GÜNCELLEME 2026-10-30 — GÖÇ BAŞLADI, ve önce ÖLÇÜLDÜ.**
> Yeni kapı `tools/qa/kaynak_baglilik.py` dosyaların OKUNUP okunmadığını
> ölçüyor (yönlü/circir: yalnız gerilemede kırmızı). İlk ölçüm: **39 karar
> noktasının 34'ü sıfır çağrı.** Elle yazım: renk 4377 · tween 162 · punto 133.
>
> Bugün kapatılanlar:
> * **Palet 5/5 bağlandı** (`UiKit.palet = load(...)`) — önceden yalnız
>   bibo-market. Bağlamadan ÖNCE kontrast ölçüldü ve roller birer kademe
>   kaydırıldı; aksi hâlde ikincil düğme yazısı 3,79–5,19:1'e (AA altı)
>   düşecekti. Şimdi 6,39–9,65:1. Bkz. BUTUNLUK_OLCUMU §30.
> * **bibo-tumble ışığı** — `ArtDirector`ün ölçülmüş düzeltmesi `apply_world`
>   tarafından 32 dünyada geri alınıyordu. Oran 1,73 → 3,12. Bkz. §29.
> * **`Isik` bağlanMAdı, kasıtlı** — aynı kararı `ArtDirector` zaten ölçümle
>   veriyor ve çağrılıyor; ikisi çelişiyor. Bkz. §28.
>
> Kalan göç sırası (ucuzdan pahalıya): punto 133 → tween 162 → değer bandı
> 245 → renk 4377.

#### ✅ 1a — Palet (`tools/qa/palet.py` · `Palet` kaynak sınıfı)

Yapı: **ilkel rampa + anlamsal rol**, tasarım sistemlerinin standart ayrımı.
Ton ailesi × 9 kademe (k100 açık … k900 koyu), **çapa k500'de ve oyunun EN ÇOK
KULLANILAN rengidir, aynen korunur (ΔE=0)**. Kod ilkeli değil anlamsal rolü
kullanır (`p.al("vurgu")`), böylece tema değişince eşleme değişir rampa kalır.

Üç tasarım turu ölçülerek elendi:
1. Sıfırdan üretilen rampa → imza altını `#FFC857` ΔE=25 kaydırdı, **kimliği ezdi**
2. Çapa en açık kademede → üstünde yer kalmadı, açık kremler ΔE=19 kaydı
3. Çapa ortada ama 5 kademe → boşluklar büyük (`#E05858` ΔE=14,4)
4. **Çapa ortada, 9 kademe** → boşluklar kapandı

Kontrast üretim anında denetleniyor ve düzeltiliyor
(bibo-market `metin_soluk/zemin` 3,32 → 4,87; kademe k600→k700).

| oyun | kullanım | küme (ΔE<6) | göç: görünmez+fark edilmez | ağır |
|---|---:|---:|---:|---:|
| bibo-market | 596 | 90 | %47,8 | %12,1 |
| bibo-bash | 577 | 96 | %48,9 | %11,4 |
| bibo-tumble | 369 | 69 | %44,4 | %17,3 |
| bibo-dash | 630 | 103 | %40,8 | %14,1 |
| night-hunt | 399 | 76 | %47,1 | — |

**Yazıldı:** 5 oyuna `assets/palet.tres` + `addons/umuty_engine/scripts/palet.gd`.
Godot'ta doğrulandı: roller çözülüyor, `kaydir()` çalışıyor, tanımsız rol
sessizce yanlış renk vermek yerine MAGENTA'ya düşüp uyarıyor.

**⚠ aurora-2048 · card-royale · okey-classic AYRI ELE ALINACAK.** Göç etkisi
%34/%32/%32 ağır çıktı çünkü bu üçünde tema **zaten paletin kendisi**
(12 / 48 / 24 tema). Onları statik beş aileye zorlamak kimliklerini siler.
Doğru yol: tema rampayı besler, roller sabit kalır — `Palet.rampalar` zaten
çalışma anında değiştirilebilir. Bu, 1a'nın ikinci turu.

#### ✅ 1e — Ses bus düzeni (`tools/qa/bus.py`)

**İlk teşhisim yanlıştı.** "Dosyalar normalize edilmemiş, kategoriler arası
16 dB uçurum var" demiştim. Dosyalar normalize; `ses_olcum.py` 1404 dosyada
"0 bütçe dışı" diyor ve **haklı**. Kuralı: bir dosya ancak *yükselecek yeri
varsa* kısık sayılır. Ölçtüm: **25 casino dosyasının 24'ü −1 dBTP tavanına
0,3 dB'den yakın** ama hedefin 8 LU altında — transient ağırlıklı kart sesleri,
bütün enerji keskin bir tıkta. Dosya düzeyinde yükseltmek transienti ezer.

**Eksik olan dosya katmanı değil MİKS katmanıydı.** Ayrıca ölçtüğüm 16 dB
RMS'ti; LUFS'ta gerçek fark 12,1 LU.

Üretilen düzen: `Master` (limiter −1 dBTP) → `Muzik` (SFX'e sidechain ducking)
· `Ambiyans` · `Jingle` · `UI` · `Vox` · `SFX`. Bus kazancı transienti ezmeden
kategoriyi yükseltir; tavanı tek limiter korur.

| oyun | bus | hedeften azami sapma |
|---|---:|---|
| card-royale | 5 | 7,9 → **0,0** LU |
| okey-classic | 4 | 7,4 → **0,0** |
| bibo-bash | 7 | 5,6 → **0,0** |
| bibo-market | 7 | 4,9 → **0,0** |
| bibo-dash | 7 | 2,7 → **0,0** |
| bibo-tumble | 6 | 1,8 → **0,0** |
| night-hunt | 2 | 1,4 → **0,0** |
| aurora-2048 | 5 | 0,2 → **0,0** |

Ölçüt de düzeltildi: ilk sürüm *kategoriler arası yayılımı* ölçüyordu ve dört
bibo oyununda "düzelmedi" diyordu — yanlıştı, **hedeflerin kendisi 10 LU yayılı**
(jingle −12 … ambiyans −22), çünkü karma hiyerarşisi kasıtlıdır. Doğru soru:
her kategori *kendi* hedefinde mi?

Godot'ta doğrulandı: 5 bus yüklendi, Master'da limiter, Muzik'te ducking.

#### ✅ 1b — Tipografi ölçeği (`Tipografi` kaynak sınıfı)

25 farklı font boyutu → **8 kademeli ölçek**. Uydurulmadı: gözlemlenen iki
baskın değer **26px (×12)** ve **48px (×10)** çapa alındı, aralarına bir kademe
sığacak oran hesaplandı → r = (48/26)^(1/2) ≈ **1,359**. Ölçek o orandan iki
yöne açıldı: 14 · 19 · **26** · 35 · **48** · 65 · 88 · 120. Bugün en çok
kullanılan iki punto ölçeğin İÇİNDE, göç ikisinde de 0 fark üretir.

Dokunma hedefi **48** (Apple HIG 44pt · Material 48dp · WCAG 2.5.5 AAA 44×44'ün
en katısı). `yuvarla()` eski puntoyu ölçeğe çeker: 27→26 · 46→48 · 128→120.

#### ✅ 1c — Hareket ölçeği (`Hareket` kaynak sınıfı)

187 tween çağrısı / 47 farklı süre → **6 kademe**: 0,08 · 0,14 · 0,24 · 0,40 ·
0,70 · 1,20. Değerler ölçülen dağılımın yoğunlaştığı bantların ağırlık
merkezine oturdu.

Üstüne **9 olay sınıfı → (süre, trans, ease) üçlüsü**. Kod artık süreyi değil
olayı söylüyor: `Hareket.uygula(tw, "yerlesme")`.

İkinci bulgu ve düzeltmesi: **`set_trans` çağrılan 10 tween'de `set_ease`
çağrılmıyordu.** Godot'un varsayılanı `EASE_IN_OUT`'tur ve bu bir karar değil
UNUTMADIR — UI basmaları yavaş başlayıp yavaş bitiyordu. Artık her olay
tanımında ease AÇIKÇA yazılı.

`TRANS_SPRING` (sabit 11) Godot 4.6'da var ve depoda **hiç kullanılmamıştı** —
nesne yerleşmesi artık onu kullanıyor.

#### ✅ 1d — Theme (`tools/qa/tema.py`)

0 Theme kaynağı / **737 override** / 80 elle StyleBoxFlat.

Theme **elle yazılmıyor, paletten ve tipografiden TÜRETİLİYOR** — üçüncü bir
doğruluk kaynağı doğmasın diye. Palet değişince Theme yeniden üretilir.

12 UI tipi (Button · Label · Panel · LineEdit · ProgressBar · kapsayıcılar),
5 StyleBox, 31 tema özelliği. Godot'ta doğrulandı: düğme paletten altın zemin
(`ffc857`), punto t400=35, **dokunma yüksekliği 51 px** (48 tabanının üstünde).

#### ✅ 1f — Ses-anlam eşlemesi (`tools/qa/ses_anlam.py`)

**Önceki iddiamı düzelttim: eşleşme rastgele değildi.** 24 zincirin **15'i
malzeme olarak doğruydu** (Kaşık→impactMetal_light · Cam Bardak→impactGlass_heavy
· Boş Kutu→impactTin_medium · Kıyma→impactPunch_heavy). Gerçekten yanlış olan
8'di ve sebebi yapısal: **her zincire benzersiz bir aile zorlanmıştı**, 26 aile
24 zincire yetmeyince sebzelere ayak sesi düşmüştü.

Benzersizlik kısıtı kaldırıldı — aynı malzemedeki iki zincir aynı aileyi
paylaşabilir; bu tutarsızlık değil TUTARLILIKTIR. **10 zincir değişti**,
geriye tek ayak sesi kaldı: Kar Tanesi → `footstep_snow` (doğru).

Çeşitlilik korundu: altı yumuşak zincir tek sese düşmesin diye ağırlığa göre
ikiye ayrıldı (hafif: tohum/çilek/turp · ağır: havuç/ekmek/peynir).

Şema değişmedi, bu yüzden `main.gd`de kod değişikliği gerekmedi.

#### Kalan: GÖÇ

Dosyalar var, kod henüz kullanmıyor. Göç işleri:
- 737 `add_theme_*_override` → `tema.tres` (oyun başına ≤8)
- 4751 ham renk çağrısı → `palet.al(rol)`
- 187 tween süresi → `Hareket.uygula(tw, olay)`
- 3 tema-ağırlıklı oyun (aurora · card-royale · okey) için palet 2. tur


| # | dosya | bugün | hedef |
|---|---|---|---|
| 1a | `palet.tres` (oyun başına) | 904 renk kümesi | **≤12 küme**, en büyük 3'ü pikselin %80'i |
| 1b | `tip_olcegi.tres` | 25 font boyutu | **5–7 kademe** |
| 1c | `hareket_olcegi.tres` | 47 tween süresi | **5 süre** (0,10/0,20/0,35/0,50/0,90) + 6 olay-eğri eşlemesi |
| 1d | `tema.tres` (Theme) | 0 Theme · 737 override | **8 Theme**, override ≤60 |
| 1e | `default_bus_layout.tres` | 0 | Master→Müzik/Ambiyans/SFX/UI/Vox + SFX→Müzik ducking |
| 1f | `ses_anlam.json` kuralı | Turp→halı ayak sesi | her zincir malzemesine anlamlı aile |

**Kapı:** `grep` ile ham `Color(` ≤20 · `tween_property(...,<sayı>)` = 0 ·
`add_theme_*_override` ≤60 · `set_trans` sayısı == `set_ease` sayısı.

> **Neden ilk:** Bu altısı olmadan yapılan her görsel/ses işi bir sonraki turda
> yeniden dağılır. Sahibin "her biri bağımsız" cümlesinin birebir karşılığı bu altı
> boşluk.

---

### ✅/⚠ ADIM 2 — Işık sözleşmesi · **yapıldı, bir önerim geri çekildi**

> **"Tahtayı aydınlat" önerisi İPTAL.** `main.gd` koyu tahtanın (#3F5A63)
> ölçülmüş bir karar olduğunu yazıyor: eski açık tahta (#EADFC8, parlaklık
> 0,87) "bu projenin en ağır görsel hatası"ymış — eşyalar (0,45-0,70)
> zeminlerinden koyu kalıyormuş. Işık havuzu ve dama da ölçümle kaldırılmış
> (aynı eşya hücreden hücreye 9,4 kat parlaklık). `figureground.py` bugün
> TEMİZ: 16/16 figür 3:1 üstünde. Rakip bandı TÜM KARE istatistiğidir,
> oyun yüzeyi reçetesi değil.
>
> Yapılan: `Isik` sınıfı + 4 oyuna `isik.tres`. Güneş/ambient **oranı**
> 1,8–3,2 bandına bağlandı (önce 1,18–2,62 dağınık), tonemapper ve pozlama
> sabitlendi, tahtaya dokunulmadı. figure-ground TEMİZ kaldı.
>
> Açık: `azami_isik_carpani = 2.0` tanımlı ama kapıya bağlanmadı
> (ölçülen yayılım 0,99×–4,43×).

### ADIM 2b — çevre değer bandı (ESKİ ADIM 2) · **3 blok** · AÇIK

**Oyun: bibo-market** (ölçüldü: %49 koyu / %9 açık · hedef %8 / %59).

| iş | bugün | hedef |
|---|---|---|
| 2a | dükkân bandı **%71 koyu** | ≤%15 |
| 2b | tahtada açık değer **%5** | ≥%45 |
| 2c | tek karede **3 ton ailesi** (180° tahta · 30° dükkân · 240° menü) | **1 aile** + 1 aksan |
| 2d | ışık sözleşmesi yok (etkin aydınlık 0,59–1,10 dağınık) | `isik_sozlesmesi.tres`: tonemapper + pozlama + güneş/ambient oranı |

**Araç:** `QA_EXPO` / `QA_SUN` ortam değişkeni kancası zaten var — her değişiklik
gözle kalibre edilecek (bibo-bash'teki 0,75 pozlama kararı bu yöntemle alınmıştı).

**Kapı:** gri tonlamada aktör↔arka plan ortalama L* farkı ≥20 · koyu piksel ≤%15 ·
açık piksel ≥%45 · **post-process KAPALI nötr ışık karesinde** ölçülür
(LUT uyumsuzluğu maskeler, çözmez).

---

### ✅/⚠ ADIM 3 — Palet rampası · **altyapı yapıldı, kapsama açık**

> Shader'a üç uniform eklendi (`palette_ramp` · `palette_mix` varsayılan
> **0 = kapalı** · `palette_gamma`); rampa çok duraklı üretiliyor
> (`#2E546B → #B58A33 → #FFC857 → #FFD98B → #FFFFFF`); `Stylize.rampa_kur()`
> kancası 4 oyunda; bibo-market 0,30 karışımla bağlı.
>
> **Etkisi sınırlı ve sebebi ölçülü:** bibo-market'te malzemelerin yalnız
> **%19,5'i** stylize'dan geçiyor, 200 mesh bilinçli `no_stylize` muaf.
> Rampanın değeri kapsama artmadan görünmez — asıl iş orada.

### ADIM 3b — stylize kapsaması %19,5 → %100 · AÇIK

`stylized_surface.gdshader` rengin **ışığa tepkisini** düzeltiyor ama **rengin
kendisini** düzeltmiyor — palet rampası uniform'u yok. "Hangi renk" kararını hâlâ
indirilen Kenney/Quaternius paketi veriyor. 904 renk kümesinin tek yapısal sebebi bu.

- Luminans → 256×1 px rampa dokusu, 5 renk durağı, `palette_mix = 0.85`
- Kapsama: bugün 4/8 oyun → **8/8** (night-hunt'ta shader hiç yok)
- 2B için ayrı `stylized_flat.gdshader`, **aynı rampa kaynağından**

**Kapı:** sahnede ham `StandardMaterial3D` = 0 · ΔE<6 renk kümesi oyun başına ≤12.
**Tuzak:** `ShaderMaterial`'e çevirmek `StandardMaterial3D` bekleyen her sistemi
sessizce kapatır (depo dersi) — dönüşüm `node_added`'a bağlanacak, ata zincirinde
muafiyet aranacak.

---

### ADIM 4 — Temas gölgesi + AO · **2 blok**

Godot Compatibility'de **`Decal` çalışmıyor** — blob quad + vertex AO zorunlu.
XZ sınır kutusu ≥0,30 m olan her dinamik nesneye blob gölge.

**Kapı:** gölgesiz dinamik nesne = 0.

---

### ✅/⚠ ADIM 5 — Geçiş tablosu yapıldı · UAL retarget BLOKLU

> **UAL'ın 86 klibi bu rig'e retarget EDİLEMEZ.** Ölçüldü: UAL 65 kemik
> UE5 adlandırması (`calf_l`, `clavicle_l`), Humans_Master 79 kemik Blender
> adlandırması (`Abdomen`, `Foot.L`) — **ortak kemik 1 (%1,3)**. Daha ağırı:
> Humans_Master'da `Foot.L` bacak zincirinin değil doğrudan `Root`'un çocuğu
> (Quaternius'un ayrık-uzuv tasarımı), yani tam gövde animasyonu bacaklara
> temiz oturmaz. Araştırmanın "doğrudan retarget edilebilir" iddiası yanlış.
>
> **Yapılan — geçiş süresi tablosu (4 oyun).** Önce dördünde de tek sabit
> `_ap.play(klip, 0.12)` vardı; idle→walk ile run→jump aynı süreyle
> harmanlanıyordu. Artık geçişe göre: duruş↔yürüyüş 0,30 · yürüyüş↔koşu 0,20
> · →zıplama 0,06 · →vuruş 0,05 · →ölüm 0,18 · bilinmeyen 0,12.
> Godot'ta doğrulandı, dört oyun da 0 hata.

### ADIM 5b — AnimationTree + UAL retarget (Blender'da bake) · AÇIK

Depoda **86 kullanılmayan klip** duruyor: UAL1 (43) + UAL2 (43), ikisi de aynı
65 kemikli evrensel rig → doğrudan retarget edilebilir. Bugün sıfır satır kod çağırıyor.

| iş | bugün | hedef |
|---|---|---|
| 5a | `AnimationTree` **8 oyunda 0** | dört 3B oyuna `locomotion.tres`, 6 durum |
| 5b | tüm geçişler tek sabit `play(klip, 0.12)` | geçiş başına ayrı xfade (0,30/0,20/0,06/0,08) |
| 5c | `juice.gd` **iki uyumsuz kopya** | tek dosya `addons/umuty_engine/` altında |
| 5d | sarsıntı beyaz gürültüyle, roll yok | trauma² + FastNoiseLite Perlin + roll 2,5° |
| 5e | hit-stop uydurma (60 ms sabit) | Capcom tablosu: hafif 5/7 · orta 8/10 · ağır 10/12 kare (vuran/vurulan) |
| 5f | his modülü benimseme **%45** | **≥%92** (`docs/HIS_MATRISI.md`, otomatik doldurulur) |

**Eşleşme hazır:** `Slide_*`+`NinjaJump_*`→bibo-dash · `ClimbUp_1m`→bibo-tumble ·
`Melee_Hook`+`Sword_Regular_A/B/C`+`_Rec` toparlanma→bibo-bash ·
`Farm_Harvest`/`Chest_Open`→bibo-market · `Zombie_*`→night-hunt

---

### ✅/⚠ ADIM 6 — Bus düzeni canlı · yönlendirme açık

> 8 oyuna `audio/buses/default_bus_layout` proje ayarı eklendi. Gerçek
> açılışta doğrulandı: `Master`(limiter) → `Music`(ducking) · `Ambiyans` ·
> `Jingle` · `UI` · `Vox` · `SFX`, **yinelenen bus yok**.
>
> Bir çakışma yakalandı: ilk sürüm bus'a "Muzik" demişti ama
> `ensure_buses()` "Music" arıyor ve bulamayınca İKİNCİ bir bus ekliyordu.
> Adlar koda uyduruldu.
>
> Açık kalan kısım 6b'de kapatıldı.

### ✅ ADIM 6b — oynatıcıları yeni bus'lara yönlendir (TAMAM · 2026-10-23)

> Sekiz oyunun tamamı, **~34.500 oynatıcı örneğinde 0 yanlış atama**.
> Ayrıntılı ölçüm: `docs/BUTUNLUK_OLCUMU.md` §24.
>
> Ölçerken üç ayrı kusur çıktı ve üçü de düzeltildi:
> 1. **Kaydırıcı ölçülmüş trim'i siliyordu** — yedi çağrı yeri
>    `set_bus_volume_db` ile tabanın üzerine yazıyordu; `SesSeviye` artık
>    tabana EKLİYOR. (bibo-market SFX +5.0 dB fiilen 0'a düşüyordu.)
> 2. **aurora-2048 ve card-royale'de SFX bus'ı düzende yoktu** — ikisinin de
>    kaydırıcısı onu arıyordu; artık her zaman üretiliyor.
> 3. **Alt bus'lar Master'a gitse kaydırıcının dışında kalırdı** —
>    hiyerarşi `Master ← SFX ← Ambiyans · Jingle · UI · Vox` kuruldu,
>    alt trim'ler SFX'e göre GÖRELİ hesaplanıyor.
>
> Yeni kapılar: `tools/qa/bus_trafik.py` (gerçek oynama, atama doğruluğu +
> taban korunması) ve `release_gate.denetim_ses_bus_yonlendirme` (statik,
> 41 atama + 36 oynatıcı yaratma yeri, üç kusur sınıfıyla karşı sınandı).
>
> **Bağımsız denetim sonrası yedi düzeltme daha** (ayrıntı: BUTUNLUK_OLCUMU
> §24). En ağırı: `bus.py --kapi` ham dosya LUFS'una bakıp düzeni hiç
> okumuyordu ve **trim'i işe yarayan altı oyuna KIRMIZI diyordu**; artık
> zinciri izleyip etkin yüksekliği ölçüyor (8/8 TEMİZ, 34 kategori).
> Ayrıca bibo-bash'in vokali ölü yoldu (13 dosya paketli, sıfır çağrı) —
> bağlandı.

### ADIM 6c — ses kimliği (ton ve tını) · AÇIK

| iş | bugün | hedef |
|---|---|---|
| 6b | bibo-market'in 10 müziği **7 ayrı tonda** | oyun başına tek ton merkezi ailesi |
| 6c | tını yayılımı 8,5× (sfx 259 Hz ↔ jingle 2.212 Hz) | kategori başına centroid bandı |
| 6d | Turp → halı ayak sesi | `ses_anlam.json` eşleme kuralı (Adım 1f) |
| 6e | 3 oyunda parçacık **0** | her oyunda ≥6 (atlas hazır: 16 hücre, üretildi) |

---

### ✅ ADIM 7 — Ölü ağırlık: **283 MB → 164 MB** (TAMAM)

> 3115 dosya depo dışına **taşındı** (silinmedi). Sekiz oyun da
> 0 içe aktarma hatası · 0 çalışma hatası · 0 ölü varlık.
> bibo-dash 103→30 MB · bibo-bash 61→39 · okey-classic 11→5,1.
>
> **İki kırılma yakalandı:** (1) bibo-bash'in `stylize.gd`'sini rampa
> dağıtırken ezip `renk_oku`/`renk_yaz`'ı silmişim — yeniden yazıldı.
> (2) `load(".../tree_%s.glb" % …)` biçim dizgisi regex'e görünmüyor;
> araç düzeltildi ve **516 dosya geri alındı**.

### ADIM 7-eski (kapandı)

~2.200 kullanılmayan dosya. bibo-tumble 15/566 model · okey-classic 11/371 ses ·
card-royale `casino` 0/55. APK'lar 28 MB'den 144 MB'a bu yüzden çıktı.

**Kapı:** kullanım oranı ≥%80 · APK ≤100 MB.
**Sıra notu:** temizlik Adım 3'ten SONRA — hangi varlığın kalacağı palet
rampasından geçtikten sonra belli olur.

---

### ADIM 8 — UI dokusu ve 2B yüzey · **kısmen TAMAM (2026-10-23)**

Dört 2B oyunda **tek bir oynanış dokusu yok** — doğrulandı: 43 doku dosyasının
tamamı `branding/` altında, sıfır oynanış/arayüz dokusu.

**Ama çözüm Kenney PNG'lerini içe aktarmak değilmiş.** İki oyunda zaten
yordamsal yüzey sistemi var ve çalışıyor (`OkeyTex`: ahşap/çuha/damask/taş;
`felt.gdshader`: salon yüzeyleri). Eksik olan varlık değil, **ekrana ulaşmayan
bağlantılardı.** Ayrıntı: `BUTUNLUK_OLCUMU.md` §25.

Yapılanlar:
* **Sekiz salonun ikisi ekranda yoktu** — `SALONLAR` `yuzey` 0–7 atıyor,
  gölgelendirici 0–5 taşıyordu. Kadife Gece (rozet 68) ve Neon Cam (rozet 90),
  yani **48 temanın 12'si**, sessizce başlangıç çuhasına düşüyordu. İki yüzey
  yazıldı, süpürmeyle ölçüldü, oyunda doğrulandı. Yeni kapı:
  `release_gate.denetim_salon_yuzeyi` (karşı sınandı).
* **Düğmeler masadan ayırt edilmiyordu** — gerçek piksel ölçümü 1,88–2,08:1
  (WCAG 1.4.11 eşiği 3:1) ve `alpha 0.14` kenarlık ölçülebilir halka
  üretmiyordu. Tema `border` rengiyle 2 px kenarlık → **12,6–15,4:1**.
  Aynı turda düğme rengi temaya bağlandı (üç sabit `#2F8F5B` çağrı yeri).
* **`IndicatorStand` bağlandı** — `_draw_center`'ın künyesi "gösterge
  kaidesi"ni vaat ediyordu, çizilmiyordu.
* **Dört ölü sınıf** tek tek incelendi; dördü de farklı çıktı (bağlanmamış /
  yerine geçilmiş / doğru biçimde kullanılmayan / karar gerektiren).

**Reddedilen:** Kenney oyun kartları (64×64 piksel sanat) — card-royale'in şu anki
prosedürel çiziminden kötü olurdu. **Kenney UI Pack de kullanılmadı:** yordamsal
yüzey hem paletten besleniyor hem sıfır varlık ağırlığı taşıyor.

**2026-10-30'da kapatılan iki devredilen iş** (ayrıntı: BUTUNLUK_OLCUMU §26):
* `UiKit.apply_button` artık `accent`i okuyor — 10 çağrı yerinin ifade ettiği
  renk niyeti yere düşmüyor. Gövdenin TONU aksandan, PARLAKLIĞI paletten;
  yazı kontrastı altı gerçek aksanda 9,13–12,64:1 (paletin kendi değeriyle
  aynı bantta). bibo-bash oynanış karesinde görsel olarak doğrulandı.
* `SesKatmani` depodan çıkarıldı (silinmedi, `/Volumes/ZA/.umuty-olu/kod/`
  altına taşındı). Çalıştıracak katman dosyası yok: hiçbir oyunda iki
  parçanın süresi eşleşmiyor.

**Açık kalan:** night-hunt'ın düz gökyüzü/zemini · aurora'nın delik gibi duran
boş hücreleri · kadrajın %55'inin boş olması (yerleşim işi, doku işi değil) ·
`YuzeyAlani` kararı (ayrı oturumda) · **bibo-market'in dört bölgesinde müzik
25 sn'nin altında döngüye giriyor** (Mutfak 16,6 sn → 10 dakikada 36 tekrar).

---

### ADIM 9 — İçerik derinliği · **sürekli**

Rakip tek aylık güncellemeye 32 kozmetik + 1 mekanik + 8 etkinlik sığdırıyor;
bizde etkinlik sistemi yok. Subway Surfers 21 günlük sabit ritim, pencere başına
30+ içerik kalemi. **Tüm içerik `res://` içine gömülü** — bir rakam değiştirmek
mağaza güncellemesi gerektiriyor.

Bu adım 1–8 bitmeden başlamaz: içerik eklemek tutarsızlığı çoğaltır.

---

### ADIM 10 — Yayın anahtarı
Sahibin talimatı: **yalnız her şey bitince.**

---

## 2. TOPLAM

| adım | blok |
|---|---:|
| 1 karar dosyaları | 4 |
| 2 değer bandı (tek oyun look-dev) | 3 |
| 3 palet rampası | 3 |
| 4 temas gölgesi | 2 |
| 5 animasyon omurgası | 5 |
| 6 ses bütünlüğü | 3 |
| 7 ölü ağırlık | 2 |
| 8 UI dokusu | 3 |
| **ara toplam (bir oyun tam, diğerlerine şablon)** | **25** |
| 9 içerik | sürekli |

Adım 2 ve 3 **tek oyunda** (bibo-market) yapılır; kalan yedi oyun şablonu izler
(oyun başına ≈2 blok). Tüm depo: **25 + 14 ≈ 39 blok.**

---

## 3. HER TURDA RAPOR

Sahibin kuralı: *"bana hiç sıra süre açıklamıyorsun."* Bundan sonra her turda:
**hangi adım · ne ölçüldü · önce/sonra sayı · bir sonraki adım.**
Sayısız "iyileşti" yazılmaz.

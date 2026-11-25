# UMUTY GÖRSEL KALİTE — KARAR BELGESİ

**Tarih:** 2026-10-14 · **Kapsam:** 8 mobil oyun, Godot 4.6, GL Compatibility
**Durum:** Altı eksende araştırma tamamlandı. Bu belge o araştırmanın tek uygulanabilir planıdır ve **depoda ölçülerek** düzeltilmiş hâlidir.

> **Bu belge araştırma brifinglerinden iki yerde AYRILIR.** Brifingler iki şeyi yanlış varsaydı:
> (1) "görsel kalite için hiçbir kapı yok" — **yanlış**, `tools/qa/` altında `look.py`, `polish.py`, `figureground.py`, `silhouette.py`, `gorunurluk.py`, `malzeme.py`, `ucgen.py` var ve gerçekten piksel ölçüyorlar;
> (2) "tek master toon shader yazılmalı" — **zaten yazılmış**: `addons/umuty_engine/shaders/stylized_surface.gdshader` (toon rampası + ayrı gölge tonu + rim + bantlı specular + hemisferik ambient) ve `stylize.gd` onu sahnenin TAMAMINA uyguluyor.
> Gerçek kusur bu ikisinin **türevidir** ve aşağıda yazılı.

---

## 0. ÖLÇÜLEN GERÇEK DURUM (2026-10-14, depo taraması)

| Ölçüm | Sonuç |
|---|---|
| Godot sürümü | 8 projenin 8'i `config/features=PackedStringArray("4.6")` |
| `rendering_method` (masaüstü) | 8/8 `gl_compatibility` — örn. `games/bibo-bash/project.godot:38` |
| `rendering_method.mobile` | 8/8 `gl_compatibility` |
| `ssao_enabled` | **0 dosya** |
| `LightmapGI` | **0 dosya** |
| `ao_texture` | **0 dosya** |
| `detail_enabled` | **0 dosya** |
| `uv1_triplanar` | **0 dosya** |
| `adjustment_color_correction` (LUT) | **0 dosya** |
| `next_pass` (kontur) | **0 dosya** |
| `rim_enabled` | 31 dosya |
| `vertex_color_use_as_albedo` | **yalnız 2** canlı dosya (`bibo-dash/scripts/main.gd`, `bibo-market/scripts/main.gd`) |
| `stylized_surface.gdshader` kurulu | **yalnız 2 oyun**: `bibo-market`, `bibo-tumble` |
| `.gdshader` hiç olmayan 3B oyunlar | `bibo-bash`, `bibo-dash`, `night-hunt` |
| Elle yazılmış `.tscn` sayısı | bibo-bash **7**, card-royale 57, diğer altısı **1'er** |
| `.glb` varlık sayısı | bibo-bash **881**, bibo-dash 643, bibo-tumble 568, bibo-market 343, night-hunt/aurora/okey/card-royale 0 |
| `docs/qa/baselines/` | 65 dosya |
| `docs/lookdev/` | **YOK** |

Bu tablo belgenin geri kalanının dayanağıdır. Her iddia bu satırlardan birine bağlıdır.

---

## 1. TANI — Umuty neden rakiplerin çizgisinde değil

### 1.1 Ölçüt var, HEDEF yok. Kapılar "kusurlu mu" diye soruyor, "stilde mi" diye sormuyor.

`look.py` dört sanat yönü göstergesi ölçüyor (parlaklık_std, doygunluk, **golge_orani**, ufuk_kesigi). `polish.py` altı "tavan" göstergesi ölçüyor (ton_araligi, detay_yogun, detay_egimi…). `figureground.py` oyun alanını WCAG 3:1 ile ölçüyor. Bunlar gerçek araçlar ve gerçekten çalışıyorlar.

Eksik olan şey araç değil, **hedefin kendisi**: `docs/lookdev/` diye bir klasör yok. Yani bu göstergelerin eşikleri onaylı bir hedef görüntüden türetilmedi; "bariz kusur yok" tabanını ölçüyorlar. `polish.py` bunu kendi başlığında itiraf ediyor: "o beş ölçütü geçmek bir karenin ticari kalitede görünüyor olduğunu KANITLAMAZ."

Sonuç: cila işinin **kabul ölçütü yok**. Bu yüzden iş bitmiyor; bitip bitmediği bilinemiyor. Hafızadaki "kapı AÇIK yanıltıcıdır" notu burada birebir geçerli — ama bu kez sorun kapının boş olması değil, kapının **yanlış soruyu** sorması.

### 1.2 Çözüm yazılmış, sekiz oyuna taşınmamış. Bu bir desen taraması kusurudur.

`stylized_surface.gdshader` tam olarak araştırmanın "yazılmalı" dediği şeydir: basamaklı toon ışık düşüşü, **ayrı seçilen soğuk gölge tonu**, fresnel rim, bantlı specular, gök/zemin hemisferik ambient; üç hazır ayar (`gunduz`, `ic_mekan`, `gun_batimi`). `stylize.gd` onu sahnedeki her mesh'e uyguluyor ve `malzeme.py` kaçakları kapıya bağlıyor.

Bu altyapı **iki oyunda** var. En büyük iki 3B oyun — `bibo-bash` (881 glb) ve `bibo-dash` (643 glb) — ve `night-hunt`, hâlâ **düz `StandardMaterial3D` + Lambert** ile çiziliyor; o projelerde tek bir `.gdshader` dosyası yok.

"2007 flash oyunları daha güzel" cümlesinin birinci teknik karşılığı budur: şikâyet edilen oyunlar, çözümün kurulmadığı oyunlar. Hafızadaki **desen taraması** kuralı uygulanmamış: bir yerde çözülen kusur depoda aranmamış.

### 1.3 Palet bir dosya değil. Shader ışığı normalize ediyor, RENGİ hiçbir şey normalize etmiyor.

`stylize.gd`in kendi başlığı şunu söylüyor: "MEVCUT MALZEME KORUNUR: albedo rengi, dokusu ve UV ölçeği okunup gölgelendiriciye aktarılır." Yani **hangi renk** kararını hâlâ indirilen CC0 paketi veriyor. Shader "o rengin ışığa nasıl tepki verdiğini" düzeltiyor, rengin kendisini düzeltmiyor.

Bu yüzden shader'ın kurulu olduğu iki oyunda bile "ortak sanat yönü" tam oluşmuyor: değer yapısı birleşti, palet birleşmedi. Depoda `vertex_color_use_as_albedo` iki dosyada, `ao_texture` sıfır dosyada — yani **ramp × vertex AO** çarpımı, yani stilize yüzeyin ikinci ve üçüncü katmanı, hiç kurulmamış.

### 1.4 Temas kavramı hiç kurulmadı — ölçer var, mekanizma yok.

`look.py` zaten `golge_orani` ölçüyor ("nesneler ZEMİNE OTURUYOR mu? Temas gölgesi olmayan sahnede nesneler yüzer gibi durur"). Mekanizma tarafında ise: `ssao_enabled` 0, `ao_texture` 0, blob gölge bileşeni yok, `Decal` Compatibility'de zaten kullanılamaz ve yerine bir konvansiyon kurulmamış.

"Yaya geçidi zeminin üstünde yüzüyor" kusuru `games/bibo-bash/scripts/systems/world_composer.gd` içinde üretiliyor ve bir **ayar hatası değil, mimari boşluk**: projekte edilen bir yüzey yerine zeminin üstüne ayrı mesh konmuş. "Karakterler proplarla iç içe geçiyor" şikâyetinin görsel yarısı da aynı boşluk: değme noktasında hiç karanlık yok, o yüzden kesişme gözde çiğ duruyor.

### 1.5 Pişmiş ışık kapısını kendi elinizle kapattınız.

8 projenin 8'inde **masaüstü** satırı da `gl_compatibility`. Editör Compatibility'de koştuğu için `LightmapGI` pişirmesi için gereken RenderingDevice yok — yani Compatibility'nin kapalı tuttuğu her şeyin (SDFGI, VoxelGI, SSIL, hacimsel sis, PCSS) yerine geçecek **tek** teknik erişilemez durumda. Üstüne: altı oyunun sahnesi tek bir `.tscn` içinde, çalışma zamanında kodla kuruluyor → pişirilecek statik sahne de, gözle kadrajlanacak bir editör görünümü de yok.

`games/Eski/chaos-street-arena/godot/project.godot:26-27`'de doğru desen yazılıydı (`rendering_method="mobile"` + `.mobile="gl_compatibility"`). Doğru cevap bir kez bulunup kaybedilmiş.

---

### Üç soruya net cevap

| Soru | Cevap |
|---|---|
| **Sıra yanlış mıydı?** | **Hayır.** "Önce oyna, sonra art pass" stüdyoların da yaptığı şeydir. Yanlış olan iki şey: (a) sekiz oyunu **paralel** cilalamak, (b) onaylı bir hedef görüntü olmadan cilalamak. Sıra değil, **eşzamanlılık ve kabul ölçütü** yanlış. |
| **Varlık stratejisi mi yanlış?** | **Hayır, kullanım biçimi yanlış.** CC0 kitbash doğru karardır ve bırakılmayacak. Hata: paketleri **ham malzeme** değil **nihai sanat** gibi kullanmak — yeniden renklendirme yok, AO pişirme yok, texel/ölçek normalizasyonu yok. Daha fazla paket indirmek bu eksende durumu **kötüleştirir**. |
| **Teknik mi eksik?** | **Büyük ölçüde hayır.** Teknikler Compatibility'de mevcut, bir kısmı **zaten depoda yazılı**. Eksik olan: taşıma (1.2), palet dosyası (1.3), temas katmanı (1.4), pişirme yolu (1.5). Bu dördünün hiçbiri yeni araştırma istemiyor. |

**Tek cümlelik tanı:** Sanat yönü borcu var, teknik borç yok; borç "daha iyi varlık" ile değil **bir hedef görüntü, bir palet dosyası ve var olan shader'ın sekiz oyuna taşınması** ile kapanır.

---

## 2. SIRA — stüdyoların sırası, bizim yerimiz, nereden devam

### Stüdyoların sırası (üst düzey casual, doğrulanmış)

1. **Onaylı görsel hedef** — style frame / paintover: kompozisyon, palet, ışık niyeti tek karede kilitli.
2. **Kalibre lookdev sahnesi** — nötr sky, kilitli tonemap, 3:1 key:fill, gri + krom küre; her varlık aynı koşulda yargılanır.
3. **Vertical slice** — BİR sahne sevkiyat kalitesine çıkar; **saat maliyeti ölçülür**.
4. **Aritmetik** — o maliyet varlık/sahne sayısıyla çarpılır, kalan iş tahmin olmaktan çıkar.
5. **Ölçekleme** — onaylı lookdev sheet bağlayıcı referans olur; her yeni varlık ona karşı ölçülür.
6. **Günlük inceleme ritmi** — WIP üzerine paintover; "sıfat ile yönetim" yok.

### Bizim yerimiz

| Adım | Durum |
|---|---|
| 1. Onaylı görsel hedef | **YOK** (`docs/lookdev/` yok) |
| 2. Kalibre lookdev sahnesi | **YOK** |
| 3. Vertical slice | **YOK** — sekiz oyun paralel, hiçbirinde ölçülmüş sahne maliyeti yok |
| 4. Aritmetik | **YOK** — "ne kadar sürer" sorusunun cevabı bu yüzden hiç çıkmadı |
| 5. Ölçekleme | Ters yapıldı: sekiz oyun üretildi, referans sonradan arandı |
| 6. İnceleme ritmi | Kısmen var ama **ölçüm tabanlı**, hedef tabanlı değil |

Yani zincirin **1., 2., 3. ve 4. halkası hiç kurulmamış**; 5. halka onlar olmadan çalıştırılmış.

### Nereden devam edilecek — bağlayıcı karar

> **Sekiz oyunu paralel cilalamak BUGÜN DURUYOR.**
> Sıradaki iş: **bir oyun, bir ana sahne, sevkiyat kalitesi, ölçülmüş saat maliyeti, onaylı hedef görüntüsü.**

Sıra şudur ve atlanamaz:

```
0) Render yolu düzeltmesi (1 saat)         → masaüstü forward_plus, mobil gl_compatibility
1) Hedef görüntü + kalibre lookdev sahnesi → docs/lookdev/bibo-bash/{target,current}.png
2) Var olan shader'ı taşı                  → stylize + stylized_surface → bibo-bash
3) Palet rampası = TEK KAYNAK              → ramp atlası + vertex AO çarpımı
4) Temas katmanı                           → SSAO + bake AO + blob gölge
5) Yere oturtma taraması                   → raycast snap aracı + yaya geçidi konvansiyonu
6) Normal temizliği → kontur                (bu sırayla; tersi boşa iş)
7) Pişmiş ışık (LightmapGI)
8) LUT derecelendirme + 4x MSAA
9) MALİYET ÖLÇÜMÜ ve kalan 7 oyun için aritmetik
```

**9. adım bitmeden ikinci oyuna geçilmez.** Şu ana kadar hesaplanamamasının nedeni tam olarak bu adımın hiç yapılmamış olmasıdır.

---

## 3. TEK OYUNLA LOOK-DEV

### Hangi oyun: `bibo-bash`

| Gerekçe | Veri |
|---|---|
| Tek elle yazılmış sahneleri olan 3B oyun | **7** `.tscn` (diğer 3B oyunlar 1'er) — pişirme ve elle kompozisyonun ÖN KOŞULU |
| En büyük varlık kütüphanesi | **881** `.glb` — ramp/AO hattının gerçek maliyeti burada ölçülür |
| Bilinen somut kusurları barındırıyor | yaya geçidi: `scripts/systems/world_composer.gd` |
| Delta ölçülebilir | **sıfır** `.gdshader` → shader taşınınca fark saf ve ölçülebilir |
| Sahne tipi en çok kazandırır | sokak arenası = statik kabuk → lightmap'ten en yüksek getiri |

Reddedilenler: `bibo-market`/`bibo-tumble` (shader zaten var, delta küçük), `night-hunt` (0 glb, tamamen yordamsal — ikinci sıraya), `aurora-2048`/`okey-classic`/`card-royale` (2B/UI, bu eksenin dışında).

### Adımlar — her adımda NE GÖRÜNECEK

**Adım 0 — Render yolu (1 saat)**
`games/bibo-bash/project.godot:38` → `renderer/rendering_method="forward_plus"`, satır 39 `rendering_method.mobile="gl_compatibility"` kalır.
*Ne görünecek:* Oyunda hiçbir şey. Editörde pişirme ve Forward+ referansı açılır. Telefon derlemesi aynı yolda kalır — **AAB'yi al ve kare süresini ölç, değişmemiş olmalı.**

**Adım 1 — Hedef görüntü + kalibre lookdev sahnesi (1 gün)**
`docs/lookdev/bibo-bash/target.png` (style frame/paintover: kompozisyon + palet + ışık niyeti) ve `current.png` (`tools/qa/play.py` ile GERÇEK oyun videosundan çıkarılmış hero kare — `inspect.gd` karesi değil, `look.py` bu uyarıyı kendi başlığında veriyor). Ayrıca `res://lookdev/lookdev.tscn`: sabit kamera, kilitli tonemap, 3:1 key:fill, gri küre (roughness 0.5) + krom küre (metalness 1).
*Ne görünecek:* İlk kez **yan yana iki görüntü**. Bundan sonra her görsel iş "daha güzel oldu mu" ile değil bu karşılaştırmayla kabul edilir. `look.py`/`polish.py` eşikleri artık `target.png`'den türetilir — taban değil **hedef** ölçerler.

**Adım 2 — Var olan shader'ı taşı (1 gün)**
`addons/umuty_engine/shaders/stylized_surface.gdshader` + `scripts/stylize.gd` → bibo-bash; `gunduz` hazır ayarı; `no_stylize` grubu yayımlı/saydam yüzeyler için; `tools/qa/malzeme.py` ile kaçak sayısı **0** doğrulanır.
*Ne görünecek:* **Bu eksendeki en büyük tek görünür sıçrama.** Düz Lambert gidiyor: ışık basamaklı düşüyor, gölgeler griden mavi-mora kayıyor, her nesnenin siluetinde sıcak bir kenar ışığı var, parlamalar tek keskin vurgu oluyor. Aynı 881 varlık, "render" değil "illüstrasyon" gibi okuyor.

**Adım 3 — Palet rampası tek kaynak (2 gün)**
512×512 gradient atlası (satır satır açıktan koyuya, hue kaydırmalı); shader ALBEDO'yu malzemeden değil `texture(ramp, vec2(luminance_or_id, 0.0))` ile alır; ikinci rampa gölgeyi renklendirir; ID kanalı için vertex color. Blender'da `Vertex Oven` ile toplu **vertex AO** pişir, shader'da çarpan olarak oku (`vertex_color_use_as_albedo` ya da `COLOR.r`).
*Ne görünecek:* Farklı paketlerden gelen proplar **tek paleti konuşuyor**; "renksiz prop" bitiyor çünkü gölge ucu doygun soğuk, ışık ucu sıcak. İçbükey köşelerde ve temas noktalarında bedava karanlık çıkıyor; 72 üçgenlik kutu hacim kazanıyor.
*Tuzak:* Atlası/ramp'ı değiştirdikten sonra **`--import` çalıştır**. Yapmazsan oyun eski paleti kullanır ve işin tamamı sessizce kaybolur (hafızadaki "bayat içe aktarma" — bir ses işi bu yüzden tamamen gitti).

**Adım 4 — Temas katmanı (1 gün)**
`addons/umuty_engine/scripts/art_director.gd` içindeki `grade()`/ortam kurulumuna `env.ssao_enabled = true` (Radius 0.5–1.0, Intensity 1.5–2.0 ile başla). Yeniden kullanılabilir `GroundShadow` sahnesi: QuadMesh + unshaded/transparent malzeme, `RayCast3D` ile zemin normaline hizalama, yükseklikle alfa ve boyut sönümü.
*Ne görünecek:* Nesnelerin altında koyu bir halka; karakterler ve proplar **zemine yapışıyor**. `look.py`'nin `golge_orani` göstergesi ilk kez gerçek mekanizmayı ölçüyor (hedef 0.10+).
*Zorunlu doğrulama:* SSAO'nun Compatibility'de 4.6'ya geldiği **tablo bilgisidir**; açık/kapalı iki kareyi **gerçek Android cihazda** yan yana koy. Piksel farkı yoksa tablo yanlıştır ve plan B (bake AO + blob gölge) tek başına yürür.

**Adım 5 — Yere oturtma taraması (1 gün)**
GDScript editör aracı: `PhysicsRayQueryParameters3D` ile tek seferlik `snap_to_ground` geçişi. Yaya geçidi `world_composer.gd` içinde ayrı mesh olmaktan çıkar: ya zemin malzemesinde ikinci doku + dünya-uzayı maske (triplanar), ya zeminden 1 cm ofsetli unshaded quad + `render_priority`.
*Ne görünecek:* Hiçbir şey havada durmuyor; yaya geçidi yolun **yüzeyi** oluyor, üstünde duran bir levha değil. Mobil derinlik tamponu 24-bit olduğu için kamera döndükçe titreyen kenar da gidiyor.
*Desen taraması:* Bir yerde bulduğun yüzen nesne deseni diğer yedi oyunda da vardır — aracı hepsinde koştur, **kaç adayın kaçı ölçüldü** sayısını bas.

**Adım 6 — Normal temizliği, SONRA kontur (2 gün)**
Önce Blender'da weighted normals + silüet kenarlarına küçük bevel; yumuşak normalleri `ARRAY_CUSTOM0` kanalına pişir (ana malzeme sert normalleri korur). Sonra kontur: `next_pass` + `cull_front, unshaded` + `VERTEX += normalize(CUSTOM0.xyz) * width * COLOR.g`.
*Ne görünecek:* Siluetler küçük ekranda ve mağaza ikonunda ayrışıyor; genişlik vertex renkle yerel kontrollü olduğu için ne oyuncak ne görünmez.
*Sıra şarttır:* Normal işi bitmeden konturu takarsan Kenney blocky kutularında **köşelerde yarık** çıkar (resmî doküman birebir uyarıyor: ayrık tepe noktalı/flat shaded mesh'te Grow boşluk verir). Normal işi bitmeden harcanan her saat çöpe gider.

**Adım 7 — Pişmiş ışık (1-2 gün)**
Statik kabuğa UV2 (İçe Aktarma > Meshes > Light Baking = Static Lightmaps), `LightmapGI` pişir (editör artık Forward+), `*.unwrap_cache` sürüm kontrolünde, dinamikler için `LightmapProbe`.
*Ne görünecek:* Duvar dibi, saçak altı, sokak köşesi artık aynı parlaklıkta değil; renk sıçraması var; statik gölgeler yumuşak. Kare süresine neredeyse sıfır ekliyor.
*Doğrula:* Tabloya değil **telefon ekran görüntüsüne** bak (Compatibility'de lightmap görünmemesi ve yönlü ışığın pişmemesi yönünde bilinen hata kayıtları var). Pişirmeden sonra `--import`.

**Adım 8 — Derecelendirme + kenar yumuşatma (1 gün)**
33³ LUT üret, Texture3D olarak içe aktar, `env.adjustment_color_correction = lut` (`art_director.gd` zaten `adjustment_enabled/contrast/saturation` kuruyor — en güçlü aracı hiç açmamış). Project Settings > MSAA 3D = **4x**.
*Ne görünecek:* Tek tutarlı ton (gölgeler nötr değil hafif mavi-mor, orta tonlar sıcak); keskin diyagonal kenarlar ve ince kontur çizgilerindeki merdivenlenme gidiyor. Tile GPU'da 4x MSAA tipik %1-2.
*Doğrula:* Adjustments'in Compatibility'de etkili olduğu sürüm bağımlıdır — LUT'u yükle ve **gözle** doğrula; `adjustment_enabled` kapalıysa hiçbir `adjustment_*` özelliği etki etmez (sessiz başarısızlık).

**Adım 9 — MALİYET ÖLÇÜMÜ (yarım gün) — bu adım iş değil, KARAR**
Kaydedilecekler: adım adım harcanan gerçek saat; dokunulan varlık sayısı; `look.py` + `polish.py` + `figureground.py` önce/sonra sayıları; `target.png` ↔ `current.png` yan yana; telefonda kare süresi önce/sonra; 213 testin ve 8/8 AAB kapısının bozulmadığı.
*Çıktı:* Kalan 7 oyun için **aritmetik** tahmin ve hangi oyuna önce gidileceği kararı. Bu sayı elde olmadan "güzelleştirme ne kadar sürer" sorusu cevaplanamaz.

**Toplam:** 10-12 iş günü, tek oyun, tek ana sahne.

---

## 4. VARLIK STRATEJİSİ

### Karar: Mevcut CC0 kitbash ile DEVAM EDİLECEK. Değiştirilen şey varlık değil, **varlığın geçtiği kapı**.

Gerekçe ölçülmüş: `bibo-market` ve `bibo-tumble` aynı CC0 paketleriyle, aynı blocky geometriyle, yalnız bir yüzey modeli eklenerek diğer 3B oyunlardan görünür biçimde ayrılıyor. Yani kusur geometri ya da paket değil, yüzey ve palet kararının **hiç verilmemiş olması**. 72 üçgenlik mesh, ramp + bake AO + rampalı ışıkla pekâlâ ticari görünür.

### Kurulacak kapı (zorunlu geçiş hattı)

Her varlık — Kenney kutuları, indirilmiş proplar, Geometry Nodes çıktıları, AI dokuları — istisnasız bu beş adımdan geçer:

1. Ölçek normalizasyonu (referans karakter yüksekliği metre cinsinden sabit; her yeni mesh'in AABB'si ona oranla doğrulanır)
2. Palet rampasına yeniden renklendirme (albedo kararı **pakete değil ramp dosyasına** ait)
3. Vertex AO pişirme (`Vertex Oven` — UV unwrap gerekmez, saniyeler sürer)
4. Texel yoğunluğu bandı (aynı karede 512px ve 64px yoğunluk yan yana olmayacak)
5. `malzeme.py` kaçak sayısı 0 + `ucgen.py` kahraman bütçesi 1.500-5.000

**Tek soru:** "Bu, setin geri kalanıyla aynı sanatçıdan çıkmış olabilir mi?" Hayırsa ya yeniden stillendirilir ya **atılır**. Palet "bin istisnayla" ölür: indirilen bir varlığın renkleri "geçici olarak" bırakılırsa kapı kapanmıştır.

### Seçenekler ve lisans durumu

| Seçenek | Lisans | Karar |
|---|---|---|
| **Mevcut CC0 kütüphaneler** (Kenney, genel low-poly) | CC0 — atıf gerekmez | **DEVAM.** Yukarıdaki 5 adımlık kapıdan geçirilir. |
| **KayKit** (Kay Lousberg, 18 paket) | CC0 | **YENİ içerik için taban aile.** Tek sanatçı, tek rig (animasyonlar paketler arası taşınır) ve **zaten paylaşılan bir gradyan atlası** var — ramp tekniğinin doğal dili. |
| **Quaternius + Universal Animation Library** | CC0 | Karakter/modüler kıyafet ihtiyacında kullan; tek humanoid rig, retarget edilebilir. |
| **Synty POLYGON** | Ücretli: tek seferlik satın alma (süresiz) **ya da** abonelik (abonelik aktifken tüm kütüphane) | **ŞİMDİ DEĞİL.** Tek sanat yönü kutudan çıkıyor ama Unity/Unreal/FBX odaklı; Blender→glTF + materyal yeniden bağlama paket başına 2-4 saat. Ancak bir oyun **tam reskin** kararı alırsa gündeme gelir. |
| **AI 3B model (Meshy / Tripo)** | **ÜCRETSİZ KATMAN = CC BY 4.0 → ATIF ZORUNLU** | **YAYIN DERLEMELERİNDE YASAK.** Ücretsiz katmanla üretilmiş tek bir mesh sekiz AAB'den birinin içindeyse mağazada **atıfsız CC BY 4.0 ihlali** vardır — teknik değil hukuki kusur. `docs/LEGAL_IP_CHECK.md`'ye ayrı satır aç ve tara. Ücretli katman (özel sahiplik) tek seferlik hero prop için makul; kütüphane kurmak için yanlış araç. |
| **AI 2B (Scenario / Layer)** | Platforma göre; Layer ticari kullanım + BRIA "telif-güvenli" model iddiasında | **SIRA ŞART: önce palet + shader + sanat kitabı, SONRA AI.** Kayıtlı sınır: "tutarsız referans sanatı olan bir stüdyo, tutarsız bir eğitilmiş model alır." Bugün açarsanız tutarsızlığı endüstriyel ölçekte çoğaltırsınız. |
| **Poly Haven / ambientCG** | CC0 (atıf hukuki şart değil, nazik rica) | **HDRI → doğrudan kullan** (ortam ışığı/yansıma rengi). **4K PBR malzeme → doğrudan ASLA**; Blender'da pişirme kaynağı olarak kullan, trim sheet / ramp şeridine indir. |
| **Blender Geometry Nodes** (BRiCKiTECT, MBG) | Araca göre | Doluluk ve varyasyon için güçlü. **Zorunlu:** ihracattan önce modifier'ları realize et (yoksa boş mesh çıkar) ve onaylı varyantları **seed sabitleyerek** pişir (yoksa görsel regresyon testleri sahte kırmızı/yeşil üretir). |

### Yapılmayacaklar (bugünden itibaren)

- **Yeni varlık paketi indirilmeyecek** — bu eksende durumu kötüleştirir, kalabalığı artırır, kimliği artırmaz.
- AI 3B ücretsiz katman yayın derlemesine girmeyecek.
- Yüksek çözünürlüklü PBR doku doğrudan gömülmeyecek.

---

## 5. GODOT 4.6 GL COMPATIBILITY'DE NE MÜMKÜN

### Mümkün ve kullanılacak

| Teknik | Durum | Depodaki hâli |
|---|---|---|
| Toon/cel yüzey modeli, ayrı gölge tonu, bantlı specular, hemisferik ambient | **EVET** | `stylized_surface.gdshader` — **2/8 oyunda kurulu**, altısına taşınacak |
| Gradient/ramp palet atlası (tek doku, tüm oyun) | **EVET** (tek `albedo_texture`) | **yok** → Adım 3 |
| Vertex color (AO çarpanı, varyasyon) | **EVET** | `vertex_color_use_as_albedo` yalnız 2 dosyada; `Is sRGB` bayrağını doğrula |
| `ao_texture` / `detail_enabled` / `uv1_triplanar` / parallax / rim / clearcoat / billboard | **EVET** (`StandardMaterial3D`'de Compatibility'de kapalı olan **tek** şey Sub-Surface Scattering) | üçü de **0 dosya** → bedava kalite kaldıracı |
| **SSAO** | **EVET, 4.6'da geldi** (yalnız Radius + Intensity) — *cihazda doğrula* | **0 dosya** → Adım 4 |
| Glow | **EVET ama sakat** (Levels/Strength/Blend Mode/Mix/Map gizli; blend her zaman SCREEN) | `bibo-bash/scripts/main.gd:378` açık — **sanat yönünü buna bağlama**, ışıltıyı emission/dokuya taşı |
| Tonemapping + Adjustments + **3B LUT** | **EVET** (`adjustment_color_correction`, Texture3D, 17³/33³) — *sürüm bağımlı, gözle doğrula* | `adjustment_enabled/contrast/saturation` var, **LUT 0 dosya** |
| **LightmapGI** | **Pişirme: Forward+/Mobile donanımı. Gösterim: Compatibility'de EVET** | masaüstü satırı `gl_compatibility` → kapı **kapalı**, Adım 0 açar |
| Depth + Screen texture → tam ekran quad post-process | **EVET** (CompositorEffects yok, klasik yol açık) | kontur, yapay DOF, vinyet, posterize yazılabilir |
| Kontur — inverted hull / `next_pass` + Grow | **EVET** ama **düzgün normal şart** | `next_pass` **0 dosya**; blocky mesh'te normal işi yapılmadan yarık verir |
| MSAA 3D 4x | **EVET** (tile GPU'da tipik %1-2) | açılmamış; 8-12 ms kare süresinde ~5 ms boş bütçe var |
| Depth + Height fog | **EVET** | kullanılıyor (`fog_aerial_perspective`) |
| MultiMesh | **EVET** ama **tek nesne sayılır** → "mesh başına maks. ışık" TÜM MultiMesh'e uygulanır; bütçe dolunca kalan örnekler **hiç aydınlanma almaz** | hafızadaki "MultiMesh okunurluğu bozuyor" gözleminin teknik açıklaması bu. Bölgelere böl, AABB'yi elle ver, ışığı lightmap'e devret |
| Parçacık: GPUParticles3D + flipbook atlası | **EVET** (particle **trails** YOK) | `fx_library.gd` draw_pass mesh'ine malzeme atanmamış → renk rampası ve alfa sönümü **sessizce ölü**; `vertex_color_use_as_albedo` ZORUNLU ön koşul |

### Mümkün DEĞİL ve yerine ne konacak

| Yok | Yerine |
|---|---|
| **Decal node** | (a) Geçidi/lekeyi zemin dokusunun **içine** pişir, (b) zemin malzemesinde ikinci doku + dünya-uzayı maske / triplanar karışım (**önerilen**, z-çatışması tanım olarak oluşmaz), (c) son seçenek: `Sprite3D`/ince quad + küçük ofset + `render_priority`/`sorting_offset` |
| **SSIL, SDFGI, VoxelGI** | LightmapGI (pişmiş dolaylı ışık + renk sıçraması), bake AO, vertex AO |
| **PCSS yumuşak gölge** | 1 gölgeli DirectionalLight + agresif `Shadow Max Distance`; yumuşaklığı **pişmiş** gölgeden al; sertliği bir sanat yönü kararına çevir (keskin stilize gölge) |
| **DOF blur** | Tam ekran quad + yarım çözünürlük blur (mobilde ölç) ya da hiç — hava perspektifi sisi aynı işi daha ucuz yapar |
| **Hacimsel sis** | Depth + height fog (zaten kullanımda) |
| **Normal/Roughness buffer** | **Yalnız derinlik tabanlı** ekran efektleri yaz. Dikkat: `hint_normal_roughness_texture` Forward+ dışında **derleme hatası** verir; internetteki kontur/AO shader'larının çoğu bu yüzden derlenmez |
| **CompositorEffects** | Camera3D'ye child `MeshInstance3D` + `QuadMesh` (size 2, Flip Faces), `POSITION = vec4(VERTEX.xy, 1.0, 1.0);` (4.3+ ters-Z) |
| **FXAA / SMAA / TAA / debanding** | MSAA 3D 4x + dokulara gürültü pişirmek |
| **2D HDR / HDR çıkış / Auto Exposure** | Ölçülmüş sabit `tonemap_exposure` (`art_director.gd` zaten `look.py` ile tarıyor); UI parlaklığı için additive sprite katmanı |
| **Compute shader / RenderingDevice** | Her şey fragment shader'da |
| **Reflection probe > 2/mesh, projektör dokusu** | Matcap (view-space normal → doku lookup) — tek doku örneklemesi, ışık hesabı yok; parlak ikon/ürün yüzeyleri için |

### Compatibility ↔ Mobile renderer kararı

Bu takas şu an **ölçülmemiş bir varsayım** ve sekiz oyunu bağlıyor. Mobile'a geçerseniz kazanılan: DOF blur, MSAA 2D, Omni/Spot PCSS, CompositorEffects, particle trails, debanding, HDR 2D. Kaybedilen: **SSAO** (Mobile'da yok) ve Vulkan'ı olmayan düşük uçlu Android kuyruğu; web hedefi varsa Compatibility'den **hiç** çıkılamaz.

**Karar:** `night-hunt` üzerinde **1 günlük A/B** (iki AAB, iki cihaz, aynı karenin ekran görüntüleri: kare süresi, gölge kalitesi, banding, açılış süresi, eski cihazda açılıyor mu). Bu ölçüm yapılana kadar 8 oyun **Compatibility'de kalır**. Bu, programın en yüksek getirili 1 günlük işi olabilir — ama Adım 1-5 bitmeden yapılmaz, çünkü ölçülecek şey henüz ekranda yok.

### İki satır tuzak (yazılırken atlanırsa sessizce bozulur)

- **NDC farkı:** Compatibility OpenGL NDC (z ∈ [-1,1]) → `vec3 ndc = vec3(SCREEN_UV, depth) * 2.0 - 1.0;`. Forward+ sürümü (`vec3(SCREEN_UV * 2.0 - 1.0, depth)`) burada **sessizce yanlış** sonuç verir. `CURRENT_RENDERER == RENDERER_COMPATIBILITY` ile dallandır.
- **`OUTPUT_IS_SRGB` Compatibility'de true** (Forward+/Mobile'da false), `CLIP_SPACE_FAR` -1.0. Shader'da renk uzayı matematiği yapıyorsan ikisini de dallandır.

---

## 6. İLK HAFTA — yarın başlanacak beş iş

Her iş yarım-bir gün ve sonunda **görülebilir** bir fark bırakıyor. Sıra bağlayıcıdır.

### İş 0 (ön koşul, 1 saat) — Render yolu
`games/bibo-bash/project.godot:38` → `forward_plus`; satır 39 (`.mobile`) `gl_compatibility` kalır.
**Görülebilir fark:** Editörde Forward+ referansı ve pişirme yeteneği. Telefonda hiçbir değişiklik olmamalı — AAB al, kare süresini ölç, doğrula.

### İş 1 (yarım gün) — SSAO + 4x MSAA + önce/sonra hero kare
`art_director.gd`'nin ortam kurulumuna `env.ssao_enabled = true` (Radius 0.75, Intensity 1.75 ile başla); Project Settings > MSAA 3D = 4x. `tools/qa/play.py` ile bibo-bash hero karesini SSAO açık/kapalı iki kez al; **gerçek Android cihazda** yan yana koy ve kare süresini ölç.
**Görülebilir fark:** Nesnelerin değme noktalarında ilk kez karanlık; keskin diyagonal kenarlarda merdivenlenme gidiyor. `look.py`'nin `golge_orani` sayısı yükseliyor.
**Bu iş aynı zamanda bir doğrulamadır:** piksel farkı yoksa SSAO tablosu yanlıştır, plan B (bake AO + blob gölge) yürür. "Kapı AÇIK yanıltıcıdır" — tabloya değil ekrana bak.

### İş 2 (1 gün) — Var olan shader'ı bibo-bash'e taşı
`stylized_surface.gdshader` + `stylize.gd` → `games/bibo-bash/addons/umuty_engine/`; `gunduz` ayarı; yayımlı/saydam yüzeyler `no_stylize` grubuna; `python3 tools/qa/malzeme.py bibo-bash` → kaçak **0**.
**Görülebilir fark:** Haftanın en büyük sıçraması. Basamaklı ışık düşüşü, mavi-mora kayan gölgeler, her siluette sıcak kenar ışığı, tek keskin parlama. Hiçbir varlık değişmedi.
**Desen taraması:** Aynı taşıma `bibo-dash` (643 glb) ve `night-hunt` için de gerekli — bu hafta yapılmaz, Adım 9 maliyeti ölçülünce sıraya girer.

### İş 3 (yarım gün) — Hedefi dosyaya yaz: `docs/lookdev/bibo-bash/`
`target.png` (style frame/paintover: kompozisyon, palet, ışık niyeti) + `current.png` (İş 2 sonrası gerçek oyun karesi) + `res://lookdev/lookdev.tscn` (nötr sky, kilitli tonemap, 3:1 key:fill, gri + krom küre) + kayıtlı parametre dosyası.
**Görülebilir fark:** İlk kez bir **kabul ölçütü**. `look.py`/`polish.py` eşikleri artık `target.png`'den türetilir; kapı "kusurlu mu" yerine "hedefte mi" diye sorar. Bu adım olmadan kalan işin bittiğini kimse söyleyemez.

### İş 4 (1 gün) — `GroundShadow` bileşeni + yere oturtma aracı + yaya geçidi
Yeniden kullanılabilir `GroundShadow` sahnesi (QuadMesh + unshaded/transparent, `RayCast3D` hizalama, yükseklikle alfa/boyut sönümü, 1-2 cm ofset). GDScript editör aracı: tek seferlik `snap_to_ground`. `world_composer.gd`'deki yaya geçidi ayrı mesh olmaktan çıkar → zemin malzemesine maske veya 1 cm ofsetli unshaded quad + `render_priority`.
**Görülebilir fark:** Hiçbir şey havada durmuyor; yaya geçidi yolun yüzeyi oluyor; karakterler ve proplar zemine basıyor. Kodda hiçbir geometri yeniden modellenmedi.
**Hemen arkasından:** aracı sekiz oyunda koştur ve **kaç adayın kaçında** yüzen nesne bulunduğunu bas — "✓ ama sıfır şey ölçüldü" tuzağı tam burada.

### İş 5 (1 gün) — Palet rampası atlası + shader girdisi
512×512 gradient atlası (hue kaydırmalı, gölge ucu TEK hedef renge kilitli, basamaklı geçiş); `stylized_surface.gdshader`'a ramp girdisi; bibo-bash proplarının bir alt kümesini (önce 20-30 prop, sonra betikle toplu) ramp'a bağla. `Vertex Oven` ile vertex AO pişir ve çarpan olarak oku.
**Görülebilir fark:** Farklı paketlerden gelen proplar tek paleti konuşuyor; "renksiz prop" bitiyor; 72 üçgenlik kutular hacim kazanıyor. Ramp dosyasını değiştirince tüm sahne yeniden renkleniyor.
**Tuzak:** Atlası her değiştirdikten sonra **`--import`**. Yapmazsan oyun eski paleti kullanır ve günün işi sessizce kaybolur.

### Haftanın sonunda elde olacaklar

1. `docs/lookdev/bibo-bash/target.png` + `current.png` — ilk onaylı hedef ve ilk gerçek karşılaştırma
2. `before/after` hero kare çifti + telefonda ölçülmüş kare süresi (bütçe: 16.6 ms; başlangıç 8-12 ms)
3. SSAO'nun Compatibility'de gerçekten çalışıp çalışmadığına dair **ölçülmüş** cevap
4. İki yeniden kullanılabilir bileşen (`GroundShadow`, `snap_to_ground`) ve bir palet dosyası — sekiz oyunda ortak
5. `look.py` / `polish.py` / `figureground.py` önce-sonra sayıları ve harcanan saat kaydı → Adım 9 aritmetiğinin ilk yarısı

### Haftanın kuralları

- **213 test, 8/8 AAB ve yayın kapısı bozulmayacak.** Bozuluyorsa bu da ölçülmesi gereken bir maliyettir, gizlenmeyecek.
- **Sekiz oyun paralel cilalanmayacak.** Yalnız bibo-bash.
- **Yeni varlık indirilmeyecek.**
- Her gün sonunda `tools/qa/play.py` ile gerçek oyun karesi alınacak, `inspect.gd` karesiyle yetinilmeyecek.
- Her görsel kapı yeşile döndüğünde ilk soru: **kaç adayın kaçı ölçüldü?**
- Son doğrulama daima **gerçek cihazda, İngilizce dilde, elle oynayarak.**
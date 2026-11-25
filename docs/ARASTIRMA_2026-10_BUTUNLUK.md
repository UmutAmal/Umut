# AŞIRI KAPSAMLI ARAŞTIRMA — görsel · ses · içerik · animasyon bütünlüğü

> 2026-10-16/21 · Sahibin talebi: *"Aşırı kapsamlı bir araştırma ve toplama işlemine gir,
> ne gerekse temin et, sonra hedeflerimiz doğrultusunda devam et."*

> **10 araştırma alanı · 207 bulgu · 77 kaynak · 9 oyun denetimi**

> Ölçüm tarafı ayrı belgede: [`BUTUNLUK_OLCUMU.md`](BUTUNLUK_OLCUMU.md)

---


## 0. KRİTİK BULGULAR — alanlar arası, etkiye göre

| # | alan | bulgu | ölçülebilir eşik | maliyet |
|---:|---|---|---|---|
| 1 | 2B / UI / VFX / Tipogr | **Depoda sıfır Theme .tres var, buna karşılık 552 add_theme_*_override — Godot'un kendi belgesi bunun ** | Oyun başına 1 adet `res://ui/tema.tres` (project.godot `gui/theme/custom` ile bağlı). `add_theme_*_override` çağrı tavanı: oyun başına ≤ 20 ve YALNIZ `add_theme_constant_overr | gunler |
| 2 | 2B / UI / VFX / Tipogr | **Renk için tek kaynak yok: dört 2B oyunda 321 benzersiz Color literali — ve UiKit rengi KASITLI olara** | Oyun başına tek palet kaynağı (`res://ui/palet.tres` veya `class_name Palet` sabit bloğu): ≤ 10 ana + 2 vurgu = ≤ 12 renk. Oyun scriptlerinde ham `Color(` literali sayısı = 0  | gunler |
| 3 | Animasyon ve oyun hiss | **Sahne grafında SIFIR AnimationTree / AnimationPlayer: bütün geçişler tek sabit 0.12 s blend** | Dört 3B oyunda tek bir `AnimationNodeStateMachine` kaynağı (`locomotion.tres`), en az 6 durum (idle/walk/run/jump/fall/land) ve geçiş başına AYRI xfade: idle↔walk 0.30 s, walk | gunler |
| 4 | Animasyon ve oyun hiss | **Hareket belirteci (motion token) dosyası yok: 119 tween, 30'dan fazla dağınık süre sabiti** | Tek bir `shared/motion_tokens.tres` (Resource): SURE_KISA=0.10, SURE_ORTA=0.20, SURE_UZUN=0.35, SURE_SAHNE=0.50, SURE_KUTLAMA=0.90 — BEŞ değer, daha fazlası değil. Kodda bu be | gunler |
| 5 | Animasyon ve oyun hiss | **Skeleton3D GİZLİYKEN BİLE CPU yiyor — bizim kendi ölçümümüz bağımsız olarak doğrulanıyor** | AnimationTree'ye geçişten SONRA bibo-tumble/bash/dash/market oynanış karesi ≤ 16.7 ms (hedef cihaz, 60 fps). Aynı anda `active = true` olan AnimationMixer sayısı ≤ 12; geri ka | gunler |
| 6 | Animasyon ve oyun hiss | **Girdi→tepki penceresi hiç ölçülmemiş; eşik 100 ms ve bu alt sınır değil hedef** | Dokunma olayı ile ilk piksel değişimi arasındaki süre ≤ 2 kare (33 ms @60) — ölçüm: yüksek hızlı kamera yerine, dokunma anında `Time.get_ticks_usec()` damgası + ilk çizilen ka | gunler |
| 7 | Animasyon ve oyun hiss | **juice.gd İKİ AYRI KOPYA ve API'leri uyuşmuyor — sahibin teşhisinin en net kanıtı** | Depoda `juice.gd` adlı dosya sayısı = 1 (yalnız `addons/umuty_engine/scripts/` altında) ve sekiz oyunun hepsi onu autoload olarak kurar. Dosya adı veya sınıf adı tekrarı taram | gunler |
| 8 | Animasyon ve oyun hiss | **"30 küçük ayar" dersi: tek başına hiçbiri oyun değiştirmez, hepsi birlikte değiştirir** | `umuty_engine` içindeki altı his modülünün (anim_kit, anim_lod, time_fx, fx_library, shake_kit, haptik) BENİMSEME ORANI: şu an sırasıyla 4/8, 1/8, 3/8, 4/8, 0/8, 2/8 → hedef 8 | gunler |
| 9 | Sanat yönü ve görsel b | **Bölüm sırası tesadüf değil: DEĞER renkten ÖNCE gelir — bizim ölçülen uyumsuzluğumuz tam olarak değer** | Her oyun karesi için gri tonlamada: oynanış aktörleri ile arka planın ortalama L* farkı ≥ 20 L*. Koyu piksel oranı (L*<25) ≤ %15, açık piksel oranı (L*>75) ≥ %45 — yani bugünk | gunler |
| 10 | Sanat yönü ve görsel b | **Tek master/uber material kuralı — kurulu ama kapsama %50, night-hunt tamamen dışarıda** | stylized_surface kapsama oranı = %100 MeshInstance3D (şu an 4/8 oyun). Sahne içinde kalan ham StandardMaterial3D sayısı = 0. Kapı: tools/qa/malzeme.py'yi 8 oyunda da koştur, k | gunler |
| 11 | Sanat yönü ve görsel b | **EN BÜYÜK TEK KAZANÇ: luminans→palet rampası (gradient map). Shader'ımızda bu uniform YOK** | Oyun başına 1 adet 256×1 px rampa dokusu, 5 renk durağı (0, 0.25, 0.50, 0.75, 1.00). palette_mix varsayılanı 0.85 (yani kaynak rengin yalnız %15'i kalır). Hedef: ΔE<6 ile ölçü | gunler |
| 12 | Sanat yönü ve görsel b | **LUT ve post-process uyumsuzluğu MASKELER, çözmez — kabul kapısı nötr ışıkta verilmeli** | Her QA koşusunda İKİ kare alınır: (A) oyun hâli, (B) `env.adjustment_enabled=false`, tonemap=LINEAR, tek beyaz DirectionalLight 45°, sis kapalı. Bütünlük metrikleri (renk küme | saatler |
| 13 | Sanat yönü ve görsel b | **Temas gölgesi: Godot Compatibility'de Decal ÇALIŞMIYOR — konvansiyon zorunlu** | XZ sınır kutusu ≥ 0.30 m olan HER dinamik nesnede blob quad: yarıçap = 0.75 × XZ sınır kutusu, alpha 0.35, zeminden +0.01 m, unshaded + billboard kapalı. Statik propların %100 | gunler |
| 14 | Sanat yönü ve görsel b | **Ölçek ve oran ızgarası: aynı sahnede 9,00 m ile 1,97 m karakter yan yana duruyor** | Taban ızgara 1.00 m, alt ızgara 0.25 m. Tüm prop'ların konumu 0.25 m'ye snap. Karakter yüksekliği yalnız 2 sınıf: insan 1.80 m ±0.10, bibo 1.20 m ±0.10. Tek klasör içindeki en | gunler |
| 15 | Sanat yönü ve görsel b | **Renk disiplini: kaç renk, hangi oranda, hue sürüklenmesi ne kadar** | Oyun başına ΔE<6 ile ≤12 renk kümesi. Alan payı 60/30/10 ±%8. Bir renk ailesi içinde hue sürüklenmesi ≤ ±15°. Doygunluk bandı HSV S 0.35-0.75 (dışına çıkan piksel ≤%5). Değer  | haftalar |
| 16 | Sanat yönü ve görsel b | **Paylaşılan kaynak katmanı sıfır: repo genelinde 0 adet .tres — her karar kod içinde yeniden veriliyo** | Asgari kaynak seti: 1 × palette.tres (12 renk), 1 × palette_ramp.tres (GradientTexture1D, 5 durak), 1 × lut_umuty (Texture3D 33³), 8 × Theme, 8 × default_bus_layout.tres, 1 ×  | gunler |
| 17 | İÇERİK MİKTARI VE DERİ | **Rakip tek aylık güncellemeye 32 kozmetik + 1 yeni mekanik + 8 etkinlik sığdırıyor; bizde etkinlik si** | Ayda en az 1 sezon (28 gün) + aynı anda aktif en az 3 zamanlı etkinlik + sürüm başına en az 12 kozmetik. Şu an 8 oyunda da 0 sezon, 0 zamanlı etkinlik. | haftalar |
| 18 | İÇERİK MİKTARI VE DERİ | **Subway Surfers 2026'da 14 güncelleme, tam 21 günlük sabit ritim, 690 ayrı içerik olayı** | İçerik penceresi 21 gün (±0 gün sapma), pencere başına en az 30 içerik kalemi — bunun en az 24'ü mevcut varlığın yeniden sahnelenmesi olabilir, yalnız 6'sı yeni üretim. | gunler |
| 19 | İÇERİK MİKTARI VE DERİ | **Pazar ortalaması ayda 89 live-ops etkinliği; tür lideri 100'e çıkmış — bizim ölçümümüz 0** | Ayda 64 etkinlik örneği (hybridcasual tabanı). Bunun yalnız 1'i yeni tasarım olacak, 63'ü 5-8 şablonun tekrarı. Bizde şu an ayda 0. | haftalar |
| 20 | İÇERİK MİKTARI VE DERİ | **Playrix oranı: 300 seviyeye 16 mekanik (18,8 seviye/mekanik) — bizde bibo-bash 267 görev/tip, 14 kat** | İçerik birimi / mekanik oranı ≤ 45. bibo-bash şu an 267 — 1600 görevi korumak için mission_type sayısı 6'dan en az 36'ya çıkmalı, ya da görev sayısı 270'e inmeli. | haftalar |
| 21 | İÇERİK MİKTARI VE DERİ | **Playrix bütünlüğü bir ANA UYUMLULUK BELGESİ ile denetliyor: 'Ivy ve Honey asla birlikte çıkmaz'** | Oyun başına 1 uyumluluk matrisi dosyası + eşzamanlı ekranda en fazla 4 element ailesi. Yeni varlık kabul kapısı: renk/ölçek/detay üçlüsü mevcut kütüphaneye karşı denetlenmeden | gunler |
| 22 | İÇERİK MİKTARI VE DERİ | **Tüm içerik res:// içine gömülü — bir rakam değiştirmek için mağaza güncellemesi gerekiyor** | Etkinlik takvimi, fiyat, ödül ve açılış tarihleri istemci güncellemesi olmadan değiştirilebilir olmalı. Hedef: içerik değişiklik gecikmesi ≤24 saat (şu an mağaza inceleme süre | haftalar |
| 23 | İÇERİK MİKTARI VE DERİ | **İçerik üretim maliyeti: prop 100-800$, rigli karakter 1.000-6.000$ — bizim 2.434 glb'nin para karşıl** | Paylaşılan malzeme kütüphanesi: oyun başına ≤12 ana malzeme (.tres), her glb bu 12'den birine bağlanır. Şu an 0 .tres, 2.434 glb kendi gömülü malzemesiyle geliyor. | haftalar |
| 24 | İÇERİK MİKTARI VE DERİ | **BİZİM 8 OYUNUN İÇERİK SAATİ TABLOSU — ölçülen birimden türetilmiş tahmin** | Oyun başına hedef: ilk-geçiş içerik ≥8 saat VE içerik/mekanik oranı ≤45 VE en az 1 adet 28 günlük sezon penceresi. Şu an sekiz oyundan 2'si saat eşiğini, 1'i oran eşiğini, 0'ı | saatler |
| 25 | İÇERİK MİKTARI VE DERİ | **Live-ops içeriğinin %99'u yeni tasarım değil ŞABLON TEKRARI — yeni etkinlik lansmanı ayda yalnız 0,8** | Etkinlik şablonu sayısı: 6 (örn. yarış/sıralama, kopya-toplama, süreli meydan okuma, çift ödül, işbirliği turnuvası, sınırlı para birimi). Bu 6 şablonun tekrarıyla ayda 60+ et | haftalar |
| 26 | Ses tasarımı ve sonik  | **Sekiz oyunda SIFIR AudioEffect: ortak reverb yok, bu yüzden hiçbir ses aynı mekâna ait değil** | Her oyunda tam 1 adet `AudioEffectReverb`; parametre ailesi: 2B oyunlar room_size 0.4 / wet 0.08, 3B iç mekân 0.6 / 0.14, 3B dış mekân 0.8 / 0.10. Kapı: `grep -c AudioEffectRe | gunler |
| 27 | Ses tasarımı ve sonik  | **ASWG-R001: taşınabilir hedef −18 LKFS ±2 ve ≤ −1 dBTP; ölçüm 30 dakikalık GERÇEK oynanış boyunca, bü** | Yeni kapı: her oyun için 30 dakikalık otomatik oynanış kaydının entegre yüksekliği −18 LKFS ±2, gerçek tepe ≤ −1 dBTP, LRA 6–12 LU. Dosya başına mevcut hiyerarşi (SFX −15 / ji | gunler |
| 28 | Ses tasarımı ve sonik  | **30 müzik dosyasının TAMAMINDA loop=false — müzik `finished.connect(play)` ile döndürülüyor, her döng** | 30/30 müzik dosyasında `loop=true`; OGG/MP3'te `loop_offset` sıfırdan büyük ve döngü başı sessizliğine eşit (±5 ms). `finished.connect(play)` deseni depoda 0 kez. Döngü boşluğ | saatler |
| 29 | Ses tasarımı ve sonik  | **Master'da limiter yok ve kullanılması gereken sınıf değişti: `Limiter` kullanımdan kaldırıldı, `Hard** | 8/8 oyunda Master bus'ının son efekti `AudioEffectHardLimiter`, ceiling −1.0 dB. Master bus volume_db ≤ 0. 30 dakikalık oynanış kaydında gerçek tepe ≤ −1.0 dBTP, kırpma örneği | saatler |
| 30 | Ses tasarımı ve sonik  | **Ortak bus düzeni dosyası yok: her oyun bus'ları kod içinde, farklı yerlerde, farklı biçimde kuruyor** | Tek bir paylaşılan `shared/godot/umuty_core/audio/default_bus_layout.tres`, 8/8 oyunda aynı dosya: Master ← {Music, SFX ← {UI}, Ambience, Jingle}. Kod içinde `AudioServer.add_ | gunler |

## 0b. OYUN DENETİMİ KARARLARI

| oyun | karar | tutarsızlık | en ağır bulgu |
|---|---|---:|---|
| **aurora-2048** | agir_revizyon | 18 | PALET VE THEME KAYNAĞININ YOKLUĞU — 60 benzersiz sabit renk literali, 138 add_theme_*_override, 0 .tres. 12 temalı bir sistem yazılmış ama arayüzün hiçbir pikseli ona bağlı değil: tasarım tu |
| **bibo-bash** | agir_revizyon | 16 | FİGÜR DİLİ ÜÇE BÖLÜNMÜŞ — Oyuncu Quaternius gerçekçi insan (1,971 br, 37 malzeme, 24 klip), boss Kenney Blocky kutu figür (2,700 br, 1 malzeme, 27 klip), kalabalığın tamamı iskeletsiz prosed |
| **bibo-dash** | agir_revizyon | 15 | GÖLGELEME YOLU PARÇALANMASI — Sahnedeki 376 malzemenin yalnız 62'si (%16,5) stilize gölgelendiriciden geçiyor. Kahraman 0/142, çevre 1/121. Yani oyuncunun ekranın ortasında sürekli baktığı i |
| **bibo-market** | agir_revizyon | 17 | ÜRÜN SANATININ %96'SI YOK OLMUŞ VE KİMSE GÖRMEMİŞ — 202 ürün modelinin 194'ü dokusuz çiziliyor (food2/ ve festive/ klasörlerinde GLB'lerin aradığı Textures/colormap.png hiç yok). 24 zincirin |
| **bibo-market (merge / birleştirme — rakip: Travel Town) · /Volumes/ZA/Umuty/games/bibo-market** | agir_revizyon | 20 | ANİMASYON SİSTEMİ BAĞLI AMA ÇALIŞMIYOR — `_anims` dizisine her figür yazılıyor (main.gd:1384) ama dizi hiç okunmuyor; `AnimKit.Rig.guncelle()` tek kez bile çağrılmıyor. Ekrandaki 4 figürün 4 |
| **bibo-tumble** | agir_revizyon | 18 | 32 DÜNYA, 4 SES/REPLİK EŞLEMESİ — apply_world ve INTRO_LINES hâlâ eski 4 dünyalık tabloda clampi(w,0,3) ile çalışıyor. Çalışma anında doğrulandı: kurs 200 'ÇÖL — GÜNDÜZ' gece müziği (tumble_ |
| **card-royale** | agir_revizyon | 13 | Tema sistemi 12 oyunda KODLA KAPATILIYOR (battle_view.gd:63 felti queue_free ediyor; battle_view/battle_art/ccg_view'da ThemeStore referansı 0). 57 QA karesinin 13'ünde (%22,8) 48 temanın hi |
| **night-hunt** | agir_revizyon | 15 | İÇERİK SAYILARI SAHTE — 24 silahın 22'si (%91,7) oyuncuya hiç ulaşmıyor çünkü nh_silah_1/nh_silah_2 kayıt anahtarları okunuyor ama depoda hiçbir yerde yazılmıyor ve silah seçim ekranı yok (m |
| **okey-classic** | agir_revizyon | 16 | MENÜ KONTRASTI + YEŞİL KAPI YALANI — 24 masanın 12'sinde oyunun ilk gördüğü ekrandaki 52 px'lik "OKEY" başlığı 1.58–2.54:1 kontrastla çiziliyor; projenin kendi eşiği 3.0. tests/skin_test.gd  |

---

## 2B / UI / VFX / Tipografi varlık temini (aurora-2048, card-royale, okey-classic, night-hunt)

Dört 2B oyunda çalışma zamanında kullanılan TEK BİR oyun-içi sprite yok: yalnız marka ikonları + 2-3 ttf. Bu bir sınır değil, aslında butunluk için en iyi başlangıç noktası — ama tek kaynak dosyası olmadığı için tam tersine çalışıyor. Ölçtüm: depoda 0 adet Theme .tres, buna karşılık 8 oyunda 552 (yalnız dört 2B oyunda 401) `add_theme_*_override` çağrısı ve dört 2B oyunda 321 benzersiz `Color(...)` literali var. Yani "tema" diye bir şey yok; her ekran rengini ve puntosunu kendi yeniden icat ediyor — sahibin "her parça bağımsız" teşhisinin sayısal karşılığı tam olarak bu. Ortak `ui_kit.gd` (7 oyunda bayt bayt aynı, 732 satır) BİÇİMİ taşıyor ama kendi başlığında "TAŞINMAYAN: dolgu rengi, accent, yazı rampası, yazı tipi yüzü" diye yazıyor; aurora-2048 ise UiKit'i hiç çağırmıyor (0 çağrı). VFX tarafında dört 2B oyunda toplam 9 particle düğümü ve SIFIR particle dokusu var; night-hunt bir nişancı oyunu olduğu hâlde 0 motor particle'ı kullanıp elle yazılmış `spark.gd` ile idare ediyor. Varlık temini tarafında iyi haber: Kenney (CC0), Material Symbols (Apache-2.0), Phosphor (MIT) ile tek-stil, ticari-serbest, atıfsız bir UI/ikon/VFX/kart tabanı bugün kurulabilir; kötü haber: okey taşı için hiçbir serbest kaynak yok (prosedürel kalmalı) ve shared/ içindeki Fredoka değişken fontu Türkçe ğ Ğ İ ş Ş gliflerini TAŞIMIYOR.


### Bulgular


#### [kritik · gunler] Depoda sıfır Theme .tres var, buna karşılık 552 add_theme_*_override — Godot'un kendi belgesi bunun tutarlılığı bozduğunu söylüyor

Godot UI belgesi tema uygulamasını üç katmanda tanımlıyor: proje geneli (GUI > Theme > Custom), düğümün `theme` özelliği, ve yerel `add_theme_*_override()`. Belge yerel geçersiz kılmalar için aynen şunu diyor: 'Local overrides are less useful for the visual flair of your user interface, especially if you aim for consistency' ve bunları esas olarak yerleşim düğümlerinin separation/margin gibi değerleri için saklamayı öneriyor. Temalar ebeveynden çocuğa CASCADE eder ('they propagate from parent controls to their children'), yani tek dosyada bir değişiklik tüm ağacı dolaşır. Bizde o dosya hiç yok. Ölçüm (bugün, depodan): `find games -name '*.tres' -not -path '*/build/*' -not -path '*/addons/*'` → 0. `grep -rho 'add_theme_[a-z_]*override' games/*/scripts | wc -l` → 552. Dört 2B oyunda dağılım: add_theme_color_override 109, add_theme_stylebox_override 100, add_theme_font_size_override 93, add_theme_font_override 80, add_theme_constant_override 19 = 401. Oyun bazında: aurora-2048 137, card-royale 173, okey-classic 58, night-hunt 33. Bu 401 çağrının her biri potansiyel bir sapma noktası; hiçbiri merkezden değiştirilemez.


- **Eşik:** Oyun başına 1 adet `res://ui/tema.tres` (project.godot `gui/theme/custom` ile bağlı). `add_theme_*_override` çağrı tavanı: oyun başına ≤ 20 ve YALNIZ `add_theme_constant_override` (separation/margin) türünden. Yani 401 → ≤ 80 toplam, font/color/stylebox override sayısı → 0.

- **Bizde:** 0 Theme .tres; 401 override (4 2B oyun), 552 (8 oyun). Her ekran kendi stilini elle kuruyor.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html>


#### [kritik · gunler] Renk için tek kaynak yok: dört 2B oyunda 321 benzersiz Color literali — ve UiKit rengi KASITLI olarak dışarıda bırakıyor

`games/*/addons/umuty_engine/scripts/ui_kit.gd` (7 oyunda md5 olarak aynı dosya, 732 satır) ortak bir tasarım belirteci katmanı: GRID=8.0, R_PANEL=32, R_CARD=20, R_PILL=24, R_BUTTON=22, R_PLATE=14, BORDER=2, TOUCH_MIN=88.0, TYPE_TITLE/PRIMARY/SECONDARY/CAPTION = 76/42/30/22. Ama dosyanın kendi başlığında şu yazıyor: 'TAŞINAN ŞEY YALNIZ BİÇİMDİR... TAŞINMAYAN: dolgu rengi, accent, yazı rampası, yazı tipi yüzü. Bunlar oyunun KİMLİĞİ ve her çağrıda parametre kalır'. Sonuç ölçüldü: `grep -rhoE 'Color\(([0-9.]+, *){2,3}[0-9.]+\)|Color8?\("#?[0-9a-fA-F]{3,8}"\)' games/{aurora-2048,card-royale,okey-classic,night-hunt}/scripts | sort -u | wc -l` → 321 benzersiz renk literali; 8 oyunda 587. docs/STUDYO_STANDARDI.md zaten 'en çok 8 ana + 2 vurgu renk' kuralını yazmış (satır 396) ama bu kuralı uygulayan bir DOSYA yok, dolayısıyla denetlenemiyor. Biçim ortaklaştırıldı, renk ortaklaştırılmadı — 'her biri bağımsız' hissinin birinci kaynağı bu.


- **Eşik:** Oyun başına tek palet kaynağı (`res://ui/palet.tres` veya `class_name Palet` sabit bloğu): ≤ 10 ana + 2 vurgu = ≤ 12 renk. Oyun scriptlerinde ham `Color(` literali sayısı = 0 (palet dosyası hariç). 321 → 0. Kapı: `tools/qa/renk.py` bu sayımı basar, >0 ise kırmızı.

- **Bizde:** 321 benzersiz renk literali (4 2B oyun), 587 (8 oyun), 0 palet dosyası. UiKit rengi bilerek dışarıda bırakıyor.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html>


#### [yuksek · gunler] aurora-2048 ortak UI dilinin TAMAMEN dışında: UiKit çağrısı 0

`grep -rho 'UiKit\.[a-z_]*' games/<oyun>/scripts | wc -l` sonuçları: card-royale 29, bibo-market 27, bibo-bash 25, bibo-dash 25, bibo-tumble 20, okey-classic 17, night-hunt 14, **aurora-2048 0**. aurora'da `addons/umuty_engine/scripts/ui_kit.gd` dosyası bile yok (7 oyunda var, aurora'da yok). UiKit başlığı bunu açıkça yazıyor: 'AURORA HARİÇ: games/aurora-2048 kullanıcı tarafından bitmiş ilan edildi'. Fakat hafıza kaydı 'Aurora dondurması kaldırıldı (2026-08-31)' diyor — yani donma kalktı ama UiKit taşınması yapılmadı. Aurora aynı zamanda en çok override'a sahip 2B oyun (137). İronik olan: UiKit'in kendi yorumu Aurora'yı 'tasarım sistemi var gibi hissettiren' örnek olarak gösteriyor ('on üç ayrı çağrının aynı kurallara uymasından geliyor') — yani Aurora içeride tutarlı ama diğer yedi oyunla aynı dili konuşmuyor.


- **Eşik:** aurora-2048'de UiKit çağrısı ≥ 15 (diğer 2B oyunların bandı 14-29) ve ui_kit.gd md5'i diğer 7 ile aynı. Aurora'nın 137 override'ı ≤ 20'ye inmeli.

- **Bizde:** aurora-2048: 0 UiKit çağrısı, ui_kit.gd dosyası yok, 137 override.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html>


#### [yuksek · gunler] Kenney UI Pack — CC0, 430 dosya, atıf gerekmiyor: tek stilli 9-parça + ikon tabanı bugün alınabilir

kenney.nl/assets/ui-pack sayfası lisansı aynen 'Creative Commons CC0' olarak listeliyor ve Files alanında 430× gösteriyor. Kenney destek sayfası net: 'Yes, all game assets on the asset pages are public domain licensed (CC0)', 'You're free to use them, even in commercial projects' ve 'Attribution is not required'. Tek uyarı: Kenney'nin LOGOSU kendi resmi projelerine ayrılmış, onu kullanmayın. Bizim için kritik olan nokta şu: UiKit şu an `body_texture()` içinde 9-parça dokusunu RUNTIME'DA üretiyor (StyleBoxFlat gradyan desteklemediği için) ve `ikon()` ile 14 ikonu piksel piksel çiziyor (`_nokta`, `_cizgi`, `_kutu`). Bu çalışıyor ama ikon ailesi 14 ile sınırlı ve her yeni ikon GDScript işi. Kenney UI Pack 9-parça panel/düğme/kaydırıcı setini tek bir sanatçının elinden hazır veriyor — yani butunluk problemi için doğrudan ilaç. Format listesi sayfada YAZMIYOR (doğrulanamadı); Kenney'nin Boardgame Pack sayfasında 'vector files (24)' geçtiği için vektör kaynağının bu pakette de olması olası ama teyit edilmedi.


- **Eşik:** Tek paketten alınan UI parça sayısı ≥ 30 (panel, düğme 3 durum, kaydırıcı, onay kutusu, sekme, ilerleme çubuğu, çerçeve). İkinci bir UI paketinden parça alınması = 0 (tek stil kuralı). İndirme sonrası `docs/THIRD_PARTY_CC0_ASSETS.md`'ye kaynak URL + lisans + indirme tarihi satırı.

- **Bizde:** 0 adet UI sprite. Tüm panel/düğme runtime'da ImageTexture olarak üretiliyor; ikon ailesi 14 adetle sınırlı.

- **Kaynak:** <https://kenney.nl/support>


#### [yuksek · gunler] Kenney Particle Pack — CC0, 80 dosya, 512×512: bizim dört 2B oyunda SIFIR particle dokusu var

kenney.nl/assets/particle-pack: lisans 'Creative Commons CC0', Files 80×, Tile size 512 × 512, etiketler 'particle', 'shader', 'vfx'. Dosya türlerinin tam dökümü sayfada yok (doğrulanamadı). Bizdeki ölçüm: dört 2B oyunda particle düğümü sayısı aurora-2048 1, card-royale 8, okey-classic 0, night-hunt 0 — toplam 9; ve particle düğümlerine atanmış hiçbir doku yok (grep ile 0 eşleşme). night-hunt bir 2B NİŞANCI oyunu ve motorun particle sistemini hiç kullanmıyor; onun yerine elle yazılmış `scripts/entities/spark.gd` var. Bir nişancıda namlu alevi, kıvılcım, kan/toz, kabuk atma, patlama hepsi VFX dili; bunların her birinin ayrı ayrı elle yazılması tam olarak 'her biri bağımsız' sonucunu üretir.


- **Eşik:** Dört 2B oyunun tamamında particle dokusu TEK atlastan gelsin: 1 adet paylaşılan doku dosyası, oyun başına ≥ 4 efekt tipi (vuruş, toz, parıltı, ışıma). night-hunt'ta motor particle düğümü ≥ 6 (şu an 0). Atlasa eklenen ikinci bir stil ailesi = 0.

- **Bizde:** 9 particle düğümü, 0 particle dokusu. night-hunt 0 particle + elle yazılmış spark.gd.

- **Kaynak:** <https://kenney.nl/assets/particle-pack>


#### [yuksek · gunler] PNG'siz, paylaşılabilir particle dokusu: GradientTexture2D (radial) + NoiseTexture2D ile .tres olarak tek kaynak

Bizim gücümüz kod çizimi; bunu bırakmadan butunluk kurmanın yolu dokuyu KAYNAK DOSYASI yapmak. Godot `GradientTexture2D` bir renk geçişini 'different patterns such as a linear or a radial gradient' hâline getiriyor; radial dolgu modunda renkler 'linearly interpolated in a circular pattern' — yumuşak yuvarlak particle sprite'ının standart karşılığı. `use_hdr` açılırsa 'allows for glow effects to work if Environment.glow_enabled is true'. `NoiseTexture2D` ise FastNoiseLite ile 'fill the texture data of your desired size' yapıyor — duman/tozlu görünüm için. Önemli tuzak belgede yazılı: üretim iş parçacıklarında koşuyor, bu yüzden `Texture2D.get_image()` üretim bitmeden null dönebilir; çözüm `await texture.changed`. Kritik fark şu: bu iki sınıf RESOURCE'tur, yani `.tres` olarak diske yazılıp sekiz oyunda ÖNYÜKLENEBİLİR. Bugün kodda üretilen her doku çağrı yerine gömülü; .tres'e çıkarıldığı anda tek kaynak olur ve 'kıvılcım rengi' tek dosyadan değişir.


- **Eşik:** `shared/godot/umuty_core/vfx/` altında ≥ 5 adet `.tres` doku (yumusak_nokta, kivilcim, duman, halka, cizgi). Sekiz oyunda runtime'da Image/ImageTexture üretip particle'a veren kod yolu = 0. Her .tres'in rengi palet dosyasından türesin.

- **Bizde:** 0 particle dokusu, 0 .tres. UiKit dokuları (body_texture, ikon) runtime'da üretiliyor, diskte yok, paylaşılamıyor.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_gradienttexture2d.html>


#### [yuksek · gunler] Godot 4.6'da DPITexture: SVG'den çalışma zamanında yeniden rasterize edilen ikon + color_map ile tek kaynaktan renklendirme

Godot 4.6 sınıf referansı: DPITexture 'An automatically scalable Texture2D based on an SVG image' ve 'used to automatically re-rasterize icons and other texture based UI theme elements to match viewport scale and font oversampling'. DENEYSEL olarak işaretli ('may be changed or removed in future versions') — 4.5 beta'da SVGTexture adından yeniden adlandırılmış. Özellikler: `base_scale` (1.0 = özgün SVG boyutu), `color_map` (Color→Color sözlüğü ile dokunun renklerini YENİDEN EŞLER), `saturation`, ve `create_from_string()` (SVG kaynağını metin olarak verip doku üretme), `set_size_override()`. Bizim için iki şey çok değerli: (1) `color_map` tam olarak 'palet tek kaynak' kuralının ikonlardaki karşılığı — tek bir SVG seti, palet değişince tüm ikonlar değişir; (2) `create_from_string()` SVG'yi diske yazmadan kod içinde üretmeye izin veriyor, yani bugünkü prosedürel ikon alışkanlığımızı bırakmadan vektör kalitesine geçebiliriz. Risk: deneysel sınıf, 4.6'ya bağlıyız.


- **Eşik:** İkon seti tek kaynaktan: ≥ 24 ikon, hepsi aynı SVG ailesinden, hepsi tek `color_map` ile renklendirilir. 2048px'de kenar bulanıklığı yok (ekran görüntüsü kenar yoğunluğu testi). Deneysel sınıf riski için geri dönüş yolu: aynı SVG'lerden import-time PNG (Scale=2.0) üretme betiği hazır dursun.

- **Bizde:** 14 prosedürel ikon (UiKit.IKONLAR), piksel piksel `_nokta`/`_cizgi`/`_kutu` ile çiziliyor; vektör yok, color_map yok.

- **Kaynak:** <https://docs.godotengine.org/en/4.6/classes/class_dpitexture.html>


#### [yuksek · saatler] Material Symbols — Apache-2.0, üç değişken font (Outlined/Rounded/Sharp), FILL/wght/GRAD/opsz eksenleri, atıf gerekmiyor

google/material-design-icons deposu: 'We have made these icons available for you to incorporate into your products under the Apache License Version 2.0' ve 'Feel free to remix and re-share these icons and documentation in your products'. Atıf: 'We'd love attribution in your app's about screen, but it's not required'. Material Symbols üç değişken font olarak geliyor (Outlined, Rounded, Sharp) ve ayarlanabilir eksenleri Optical Size, Weight, Grade, Fill. Bizim için bu TAM OTURUYOR, çünkü zaten `UmutySymbols.ttf` adında bir PUA simge fontu taşıyoruz (56 glif, 8 oyunda da aynı, 4 Noto fontundan birleştirilmiş alt küme — docs/THIRD_PARTY_CC0_ASSETS.md satır 198-213). Yani ikon-font deseni zaten kurulu; eksik olan GENİŞLİK ve TEK AİLE. Material Symbols tek dosya + tek eksen takımı ile hem genişliği hem aile disiplinini veriyor: `wght` ekseni metin fontunun ağırlığıyla EŞLENEBİLİR, yani ikon ile yazı aynı kalınlıkta görünür — butunluk için en ucuz kazanç. Not: depoda SVG klasörü resmî değil, Google'ın denetlemediği üçüncü taraf npm paketi (@material-design-icons/svg) üzerinden geliyor; biz font yolunu kullanmalıyız.


- **Eşik:** Oyun başına 1 ikon fontu (Material Symbols tek stil: Rounded VEYA Outlined, ikisi birden DEĞİL). İkon `wght` değeri metin fontunun `wght` değerine eşit (±100). Kapsanan ikon sayısı ≥ 40 (şu an 14). Lisans: Apache-2.0 NOTICE metni THIRD_PARTY_LICENSES.txt'ye eklenmiş ve `include_filter="*.txt"` ile APK'ya girdiği doğrulanmış.

- **Bizde:** UmutySymbols.ttf, 56 glif, 8 oyunda aynı — ikon-font deseni var ama 14 UI ikonu ayrıca PİKSEL olarak çiziliyor; iki ayrı ikon kaynağı yan yana yaşıyor.

- **Kaynak:** <https://github.com/google/material-design-icons>


#### [yuksek · saatler] ÖLÇÜLDÜ: Fredoka değişken fontu Türkçe ğ Ğ İ ş Ş gliflerini TAŞIMIYOR — shared/ içinde duran bir mayın

fontTools ile depodaki 18 ttf'nin cmap'i tarandı ve beş dilin (tr/en/de/es/fr) kritik karakterleri + akıllı tırnak/tire/üç nokta kontrol edildi. Sonuç: `shared/godot/umuty_core/assets/fonts/fredoka/Fredoka-wdth-wght.ttf` — 320 glif, eksenler [wght, wdth], EKSİK: ğ Ğ İ ş Ş. Yani Türkçenin beş ayırt edici harfinin tamamı yok. Bugün hiçbir oyun bu fontu çağırmıyor (`grep -rln umuty_core games/*/project.godot games/*/scripts` → 0 sonuç), ama dosya paylaşılan çekirdekte duruyor ve 'ortak font ailesi' kurulurken ilk bakılacak yer orası. Diğerleri temiz: Sora 378 glif [wght] tam, SpaceGrotesk 735 [wght] tam, Bitter-SemiBold 977 tam, Oswald-Medium 850 tam, Bangers-Regular 557 tam, Baloo2[wght] 856 tam, Bungee-Regular 1082 tam. UmutySymbols 56 glif — tasarımı gereği simge fontu, metin yüzü değil (release_gate.py satır 956 bunu zaten biliyor).


- **Eşik:** Metin yüzü olarak kullanılan her fontta tr/en/de/es/fr kritik glif kapsamı %100 (çÇğĞıİöÖşŞüÜ äÄöÖüÜß áéíóúüñÑ¿¡ àâçéèêëîïôùûüÿœŒ) + tipografik noktalama “”‘’–—… %100. Kapsamı <%100 olan font sekiz oyunda da metin yüzü olarak atanamaz; ya alt-küme tamamlanır ya düşürülür. Kapı: fontTools cmap taraması, CI'da koşar.

- **Bizde:** Fredoka (shared/, kullanılmıyor): 5 Türkçe glif eksik. Kullanılan 7 metin fontu: hepsi %100 kapsamlı.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_fonts.html>


#### [yuksek · saatler] Aile disiplini yok: aurora ve card-royale AYNI iki nötr geometrik sans'ı (Sora + Space Grotesk) rolsüz taşıyor

Dört 2B oyunun font dağılımı: aurora-2048 = Sora + SpaceGrotesk + UmutySymbols; card-royale = Sora + SpaceGrotesk + UmutySymbols (aynı üçlü); okey-classic = Bitter-SemiBold + UmutySymbols; night-hunt = Oswald-Medium + UmutySymbols. Kod içinde font yolu referans sayımı: SpaceGrotesk 10, Sora 3, Bitter 1. Yani iki oyunda İKİ nötr geometrik sans var ama rol ayrımı tanımlı değil — Sora neredeyse hiç çağrılmıyor (3), SpaceGrotesk her yerde (10). İki benzer yüzün rolsüz yan yana durması 'her biri bağımsız' hissinin tipografideki tam karşılığı: okuyucu farkı göremez ama tutarsızlığı hisseder. Ayrıca okey-classic'te Bitter yalnız SemiBold statik dosyası olarak var (fvar yok) ve night-hunt'ta Oswald yalnız Medium statik — yani bu iki oyunda GERÇEK bold yok. Godot belgesi değişken font desteğini net tanımlıyor: 'Godot has full support for variable fonts' ve FontVariation `variation_opentype` ile `wght` ekseni ayarlanıyor; eksen yoksa `variation_embolden` SAHTE kalınlık üretiyor ve belge uyarıyor: 'Emboldened outlines can be self-intersecting', bu MSDF'yi ve TextMesh'i bozar. Depoda FontVariation kullanımı 9.


- **Eşik:** Oyun başına EN ÇOK 3 font dosyası ve rolleri yazılı: 1 metin ailesi (değişken, wght ekseni VAR), 1 display/başlık yüzü, 1 simge fallback. Aynı rolde iki yüz = 0. okey-classic ve night-hunt statik fontları değişken karşılıklarıyla (Bitter[wght], Oswald[wght]) değiştirilsin; `variation_embolden` kullanımı = 0.

- **Bizde:** aurora + card-royale: 2 nötr sans aynı rolde (Sora 3 çağrı, SpaceGrotesk 10). okey + night-hunt: statik tek ağırlık, gerçek bold yok. 9 FontVariation kullanımı.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_fontvariation.html>


#### [yuksek · gunler] Fallback font zinciri bizde zaten var ama yarım: UmutySymbols PUA deseni doğru, eksik glif tofu riski denetlenmiyor

Godot belgesi: 'Godot supports defining one or more fallbacks when the main font lacks a glyph to be displayed'; iki tipik kullanım Latin font + başka yazı sistemi (örn. Kiril) ve metin fontu + emoji/ikon fontu. İkon fontları fallback olarak çalışır çünkü 'they use the Unicode private use area'. Destekleyen font yoksa emoji 'tofu' olarak görünür. Bizdeki UmutySymbols.ttf tam bu desen: 56 glif, PUA, 8 oyunda da aynı dosya, 4 Noto fontundan birleştirilmiş alt küme. Desen doğru. Eksik olan iki şey: (1) hedef dillerimiz bugün tr/en/de/es/fr — hepsi Latin, yani Arapça/Kiril kapsam sorunu YOK (bibo-* ve night-hunt/okey-classic'te `locale/ui.csv` + 5 adet .translation dosyası ölçüldü: en, tr, de, es, fr). AMA aurora-2048 ve card-royale'de `locale/` klasörü HİÇ YOK — yani iki oyun yerelleştirilmemiş. (2) Hiçbir kapı 'bu dizgede gösterilemeyen glif var mı' diye sormuyor.


- **Eşik:** Sekiz oyunda da locale/ui.csv var ve 5 dil (en,tr,de,es,fr) eksiksiz — şu an 6/8. Tüm çeviri dizgelerindeki her karakter, o dizgeyi gösterecek font zincirinde KARŞILIĞI olan bir glife düşüyor: tofu sayısı = 0. Kapı: çeviri CSV'lerini font cmap'leriyle çaprazlayan betik (tools/qa/i18n.py genişletilir).

- **Bizde:** 6 oyunda 5 dil; aurora-2048 ve card-royale'de locale/ klasörü yok. Tofu denetimi yok.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_fonts.html>


#### [yuksek · saatler] Türkçe büyük harf tuzağı: Godot to_upper() belgesinde locale farkındalığı YAZMIYOR ve biz onu ÇEVRİLMİŞ metne uyguluyoruz

Godot String sınıf referansı `to_upper()` için yalnız 'Returns the string converted to UPPERCASE' diyor; locale farkındalığından, Türkçe noktalı/noktasız i'den ya da dile özgü büyütme kuralından HİÇ söz etmiyor. Yani Türkçe 'iyi' → 'İYİ' mi yoksa 'IYI' mı olduğu belgelenmemiş — doğrulanamadı. Depoda `to_upper()` kullanımı 11 adet ve bunların EN AZ ÜÇÜ doğrudan çevrilmiş metnin üstünde: `games/bibo-market/scripts/systems/hud_market.gd:300` → `tr(item_name).to_upper()`; `games/card-royale/scripts/hub/hub.gd:431` ve `:476` → `tr(String(entry["cat"])).to_upper()`. Eğer Godot ASCII kuralıyla büyütüyorsa Türkçe kullanıcı 'IYI'/'ISIK' görür — 20+ oyuncuya görünür, hafızadaki 'Kapı AÇIK yanıltıcıdır' sınıfından bir kusur, çünkü hiçbir test bunu yakalamaz. Not: kodda bu desenin daha önce ısırdığına dair yorumlar var (card-royale rogueadv_view.gd:160 'Eskiden burada _relic.to_upper() vardı ve oyuncu "RELİK: COIL"...'), yani ekip bu tuzağı biliyor ama tarama yapılmamış.


- **Eşik:** Headless Godot testi: `"iyi".to_upper()` sonucunun "İYİ" mi "IYI" mi olduğu YAZIYA DÖKÜLMÜŞ olacak. Sonuç "IYI" ise: `tr()` çıktısına uygulanan to_upper() sayısı = 0 (şu an ≥3); büyük harf gerekiyorsa çeviri dosyasında büyük harfli ayrı anahtar tutulur. Kapı: `grep -rn 'tr(.*).to_upper()'` → 0.

- **Bizde:** 11 to_upper() kullanımı, en az 3'ü çevrilmiş metin üstünde. Davranış ölçülmemiş.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_string.html>


#### [yuksek · gunler] Game UI Database bir VARLIK kaynağı değil, referans kaynağıdır — ve siteye doğrudan erişim engelleniyor (403)

gameuidatabase.com WebFetch ile çekilemedi (HTTP 403). Dolayısıyla indeks büyüklüğü, kullanım şartları ve ekran görüntülerinin lisans durumu BU OTURUMDA DOĞRULANAMADI. Bilinen şey şu: site ticari oyunlardan alınmış ekran görüntülerini indeksliyor; bu görüntüler ilgili yayıncıların telifindedir, kopyalanamaz. Yani bu kaynak yalnız 'rakip ne yapıyor' bakışı için kullanılabilir, varlık olarak değil — ve zaten docs/COMPETITIVE_VISUAL_AUDIT.md ile docs/RAKIP_TARAMASI.md (19 rakip) bu işi bir kez yapmış. Buradaki asıl değer şu ölçümde: geçen tur ölçülmüş rakip ham oynanış kareleri ort. %8 koyu / %59 açık; bizim oyunlar %37-51 koyu / %10-23 açık. Bu, UI arka plan değer bandının rakiplerden 4-6 kat daha koyu olduğunu söylüyor — ve koyu zeminde her rengin DOYGUNLUĞU farklı okunur, yani bizim 321 renk literali probleminin görünür etkisini büyütür. Bu yüzden palet kararının ilk maddesi 'arka plan değer bandı' olmalı.


- **Eşik:** UI arka plan değer bandı hedefi: koyu piksel oranı %37-51 → ≤ %25, açık piksel oranı %10-23 → ≥ %40. Ölçüm aracı: mevcut `tools/qa/look.py` / `figureground.py` ham oynanış karesi üzerinde koşar. Referans olarak alınan rakip ekran görüntüsü depoya KOPYALANMAZ (telif) — yalnız sayısal ölçüm kaydedilir.

- **Bizde:** Rakip ölçümü yapılmış (%8 koyu / %59 açık vs bizim %37-51 / %10-23) ama bu fark bir palet kararına dönüşmemiş.

- **Kaynak:** <https://www.gameuidatabase.com/>


#### [orta · gunler] Flipbook (sprite sheet) particle yolu Godot'ta hazır ama bizde hiç kullanılmıyor — ve mobilde bellek sınırı var

Godot 2B particle belgesi: 'To use an animation flipbook, you must create a new CanvasItemMaterial in the Material section', sonra Particle Animation açılıp H Frames / V Frames doku ızgarasına eşitleniyor; kareler 'played back, or chosen at random during emission'. Flipbook 'equivalent to a spritesheet for particles'. Kritik ayrıntı: dokunun arka planı siyahsa blend mode Mix yerine Add olmalı, yoksa kare kenarları görünür. Üretim tarafı: Blender duman/ateş simülasyonu görüntü dizisine render edilip ızgaraya diziliyor (Unity VFX Toolbox image sequencer kare sayısına göre en iyi ızgara oranını buluyor). AMA Unity'nin kendi yazısı uyarıyor: flipbook'lar bellek açısından pahalı ve yoğun hacimsel efektlerden çok arka plan/süs efektlerine uygun. Mobil hedefimiz için bu doğrudan bir bütçe kuralı: 8×8 × 512px = 4096×4096 doku, mobilde tek başına ~64 MB sıkıştırılmamış. Bizim 2B oyunlarımızda flipbook kullanımı 0.


- **Eşik:** Flipbook atlası başına üst sınır 2048×2048 (yani 4×4 @512 veya 8×8 @256), oyun başına en çok 1 flipbook atlası. VRAM artışı ≤ 8 MB (sıkıştırılmış). Arka planı siyah olan flipbook'ta blend mode Add doğrulanmış olacak (kare kenarı görünmeme testi).

- **Bizde:** 0 flipbook, 0 CanvasItemMaterial particle animasyonu.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/2d/particle_systems_2d.html>


#### [orta · saatler] Godot'un SVG desteğinin gerçek sınırları: ThorVG, import-time raster, metin PATH'e çevrilmeli, filtreler yok

Godot görüntü içe aktarma belgesi: 'By default, SVGs are rasterized at import-time'; render motoru ThorVG. SVG > Scale seçeneği var: 'The scale the SVG should be rendered at, with 1.0 being the original design size'. Sert sınırlar aynen yazılı: 'SVG feature support is limited; complex vectors may not render correctly' ve 'Text must be converted to paths; otherwise, it won't appear in the rasterized image'. Topluluk notu (doğrulanamadı, resmî değil): Blur, DropShadow gibi filtre efektleri yok sayılıyor. Karmaşık vektörler için belge Inkscape ile komut satırından PNG çıkarmayı öneriyor. Bizim için pratik sonuç: Figma/Illustrator'dan gelen hazır UI kiti SVG'leri doğrudan atılamaz; gölge ve bulanıklık içeren her parça ya PNG'ye pişirilecek ya StyleBox gölgesine çevrilecek. UiKit zaten gölgeyi kod tarafında (GOLGE, GOLGE_BOY_PANEL=26, GOLGE_KAY_PANEL=(0,10)) tanımlıyor — doğru karar, SVG'den gelmemeli.


- **Eşik:** İçe aktarılan her SVG için: metin katmanı sayısı 0 (hepsi path), filtre efekti sayısı 0. İçe aktarma sonrası ThorVG viewer ile görsel karşılaştırma yapılmış olacak. SVG > Scale ≥ 2.0 (mobil 3x ekran için). Farklı görünen SVG = Inkscape ile PNG'ye pişir.

- **Bizde:** Depoda yalnız `icon.svg` (marka) var; UI'da SVG kullanımı yok, dolayısıyla bu tuzaklar henüz yaşanmadı ama kit alınırsa ilk gün çarpacak.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html>


#### [orta · saatler] Lucide (ISC) ve Phosphor (MIT) — ikinci/üçüncü ikon seçenekleri, ama telif bildirimi KORUNMA şartı var

Lucide lisans sayfası: proje ISC lisanslı; Feather'dan türeyen 115 ikon ise MIT lisanslı. ISC metni 'use, copy, modify, and/or distribute this software for any purpose with or without fee' izni veriyor AMA telif ve izin bildirimlerinin kopyalarda korunmasını şart koşuyor; MIT'li Feather türevleri için bildirim 'in all copies or substantial portions of the Software' yer almalı. Phosphor Icons: @phosphor-icons/core LICENSE dosyası MIT, 'Copyright (c) 2023 Phosphor Icons'; ana sayfa '1,248 icons and counting' ve altı ağırlık diyor: Thin, Light, Regular, Bold, Fill, Duotone. Phosphor'un altı ağırlığı, değişken metin fontuyla ağırlık eşlemesi için Lucide'dan daha iyi. KARAR KURALI: üçünden BİRİ seçilecek, ikisi birden alınırsa butunluk problemini çoğaltmış oluruz — bu tam olarak bugün 3B tarafta 14 ayrı CC0 paketiyle yaşadığımız şeyin 2B tekrarı olur.


- **Eşik:** Seçilen ikon ailesi sayısı = 1 (sekiz oyunda da aynı). Seçilmeyen ailelerden depoya giren dosya sayısı = 0. ISC/MIT seçilirse telif bildirimi THIRD_PARTY_LICENSES.txt'de ve APK içinde doğrulanmış (include_filter testi).

- **Bizde:** İkon ailesi seçimi hiç yapılmamış; 14 ikon elle çiziliyor, 56 glif UmutySymbols'tan geliyor.

- **Kaynak:** <https://lucide.dev/license>


#### [orta · gunler] game-icons.net — ~4180 ikon ama CC BY 3.0: ATIF ZORUNLU, ve atıf SANATÇI BAZINDA

game-icons.net/about sayfası: ikonlar 'provided under the terms of the Creative Commons 3.0 BY license'. Sayfadaki yazar tablosu yaklaşık 4.180 ikona işaret ediyor (Lorc 1.429, Delapouite 2.022 başta). Atıf şartı: 'Credit the original author in your work', örnek biçim 'Icons made by {author}. Available on https://game-icons.net'. Format SVG; PNG yol haritasında, font formatı yok. Bu kart/okey/zar temalı ikonlar (kupa, maça, zar, jeton, kılıç, kalkan, iksir) için en zengin kaynak ve card-royale'deki 48 oyunun kategori ikonları için biçilmiş kaftan. AMA atıf YAZAR BAZINDA olduğu için künye ekranı şart — ve hafıza kaydı/THIRD_PARTY dosyası zaten şunu açık bırakmış: 'okey-classic ve night-hunt'ta oyun içi KÜNYE EKRANI yok'. Yani bu kaynağı almak, iki oyuna künye ekranı yapma işini ZORUNLU hâle getirir.


- **Eşik:** Kullanılan her game-icons ikonu için yazar adı kaydedilmiş (CSV/JSON manifest) ve oyun içi künye ekranında listelenmiş. Künye ekranı olmayan oyun sayısı = 0 (şu an 2). Alternatif: CC0 Kenney + Apache Material Symbols ile idare edip atıf yükünü sıfırlamak.

- **Bizde:** Kullanılmıyor. okey-classic ve night-hunt'ta oyun içi künye ekranı YOK — bu kaynak alınırsa önce o eksik kapanmalı.

- **Kaynak:** <https://game-icons.net/about.html>


#### [orta · saatler] SIL OFL 1.1 — fontu oyunla birlikte satmak serbest, ama lisans kopyası ZORUNLU ve font tek başına satılamaz

OFL 1.1 resmî metni: önsöz 'The fonts, including any derivative works, can be bundled, embedded, redistributed and/or sold with any software'. Şartlar: (1) 'Neither the Font Software nor any of its individual components, in Original or Modified Versions, may be sold by itself'; (2) paketlenme izni 'provided that each copy contains the above copyright notice and this license'; (3) Reserved Font Name kuralı — değiştirilmiş sürüm özgün adı kullanamaz, bu bizim için doğrudan geçerli çünkü `UmutySymbols.ttf` DÖRT Noto fontundan birleştirilmiş bir alt küme (docs/THIRD_PARTY_CC0_ASSETS.md satır 198); (5) 'must be distributed entirely under this license'. Ve kritik rahatlatıcı madde: lisans 'does not apply to any document created using the Font Software' — yani fontla çizilmiş oyun ekranı OFL'e tabi değil. Bizdeki durum iyi: her font klasöründe OFL.txt mevcut (sora, spacegrotesk, bitter, oswald, bangers, baloo2, bungee, fredoka, umutysymbols). Zaten çözülmüş bir tuzak da kayıtlı: `export_filter="all_resources"` düz .txt dosyalarını paketlemiyordu, sekiz oyunda `include_filter="*.txt"` eklendi. Açık risk: UmutySymbols Noto'dan türetilmiş ve Noto'nun Reserved Font Name'i varsa ad kuralı denetlenmeli.


- **Eşik:** Her .ttf'nin yanında OFL.txt var (şu an: var, 9/9). APK/IPA içinde OFL.txt sayısı = font sayısı (include_filter testiyle doğrulanmış). UmutySymbols'un kaynak Noto fontlarının Reserved Font Name tanımı kontrol edilmiş ve 'UmutySymbols' adının çakışmadığı yazılı olarak kaydedilmiş.

- **Bizde:** OFL.txt'ler yerinde, include_filter düzeltmesi yapılmış. UmutySymbols'un RFN denetimi kayıtlı değil.

- **Kaynak:** <https://openfontlicense.org/open-font-license-official-text/>


#### [orta · saatler] MSDF kart oyununda KULLANILMAMALI — Godot belgesi düşük uçlu mobilde maliyeti ve küçük puntoda bulanıklığı açıkça yazıyor

Godot font belgesi MSDF'yi şöyle tanımlıyor: 'Multi-channel signed distance field (MSDF) font rendering allows rendering fonts at any size, without having to re-rasterize them'. Avantajları: 'The font will always look crisp, even at huge sizes' ve büyük puntoda ilk karakter çiziminde daha az takılma. AMA dört sert sınır yazılı: (1) taban render maliyeti 'usually not noticeable on desktop platforms, but it can have an impact on low-end mobile devices'; (2) 'Fonts at small sizes will not look as clear as rasterized fonts, due to the lack of hinting'; (3) 'LCD subpixel optimization cannot be enabled for MSDF fonts'; (4) 'Fonts with self-intersecting outlines will not render correctly in MSDF mode' — bu doğrudan `variation_embolden` ile çakışıyor. Bizim card-royale'de kart yüzündeki indeks ve simgeler KÜÇÜK; okey-classic'te taş numaraları küçük. UiKit'in punto merdiveni TYPE_CAPTION=22'ye kadar iniyor ve kodda 14/15 gibi literal puntolar var (22 farklı punto değeri sayıldı). Yani MSDF bu iki oyunda zarar verir. Buna karşılık night-hunt/aurora'daki büyük skor rakamları MSDF'den kazanabilir — ama karma kullanım da bir tutarsızlık kaynağı.


- **Eşik:** MSDF yalnız ≥48 px kullanılan yüzlerde açık; <32 px görünen hiçbir yüzde MSDF yok. Oyun başına MSDF açık font sayısı ≤ 1. Düşük uçlu Android cihazda (hedef taban) MSDF açılınca kare süresi artışı ≤ 0.5 ms. Kullanılan benzersiz punto sayısı 22 → ≤ 6 (UiKit TYPE_* merdiveni: 76/42/30/22 + 2 ara).

- **Bizde:** MSDF kullanımı ölçülmedi; 22 farklı punto değeri sayıldı (14'ten 84'e), UiKit merdiveni 4 basamak tanımlıyor ama uyulmuyor.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_fonts.html>


#### [orta · gunler] Standart 52'lik deste: Kenney Boardgame Pack (CC0, 68 kart + 24 zar + 399 taş + 24 vektör) güvenli; Vectorized Playing Cards LGPL olduğu için RİSKLİ

OpenGameArt'taki Kenney Boardgame Pack: CC0, atıf gerekmiyor; içerik '19 different pieces in 7 colors and 3 styles' (399 taş), 24 zar (2 renk), 68 kart (farklı arkalar, güncellemeyle joker eklenmiş), jetonlar, 21 spritesheet ve 24 VEKTÖR dosyası. Kenney Playing Cards Pack ayrıca CC0, kenney.nl'de 270 dosya; OpenGameArt'taki yansımasında 270+ ayrı PNG + tilesheet, piksel sanatı etiketli. Buna karşılık en yaygın bilinen vektör deste olan Chris Aguilar'ın Vectorized Playing Cards'ı LGPL v3 — mobil kapalı kaynak bir uygulamada LGPL görsel varlık taşımak yeniden bağlama/değiştirme hakkı sorununu doğurur ve mağaza dağıtımında temiz değil; aynı şekilde ondan türeyen 'responsive playing cards' ve cardsJS de LGPL. Byron Knoll'un maça ası kamu malı olarak geçiyor ama tüm deste değil (doğrulanamadı). KARAR: card-royale için ya Kenney CC0 destesi ya da bugünkü prosedürel `card_art.gd` (881 satır) sürdürülür — LGPL deste ALINMAZ.


- **Eşik:** Depoya giren kart/zar/jeton varlıklarının lisansı yalnız CC0 veya kendi üretimimiz. LGPL/GPL lisanslı görsel varlık sayısı = 0 (kapı: lisans manifestinde LGPL dizgisi araması). Eğer Kenney destesi alınırsa: 52 kart + 2 joker + ≥2 arka = 56 varlık, tek paketten, ikinci kart stili = 0.

- **Bizde:** card-royale kartları tamamen prosedürel: `scripts/core/card_art.gd` 881 satır, oyunda 268 `draw_*` çağrısı (122 draw_rect, 103 draw_circle, 55 draw_string, 52 draw_colored_polygon...). 0 kart sprite'ı.

- **Kaynak:** <https://opengameart.org/content/boardgame-pack>


#### [orta · gunler] Okey taşı için serbest lisanslı HİÇBİR kaynak yok — prosedürel üretim doğru karar, ama tek kaynağa bağlanmalı

Arama sonucu net: Rummikub/okey taşı sprite'ı için CC0 ya da ticari-serbest bir paket bulunamadı. Bulunanlar: Pixel Perfect Ultimate Game Component Kit (CC0, 16x16 zar + jeton + oyuncu işaretleri, 'no repackaging and selling as an asset pack' şartıyla), Screaming Brain Studios Poker Pack (CC0, izometrik ve tepeden jeton + kart), Retro Puzzle Pack (CC-BY 4.0, zar + jeton + MAHJONG taşları — okeye en yakın şey ama atıf zorunlu ve mahjong taşı okey taşı değil). Yani okey-classic'in bugünkü prosedürel yolu (174 `draw_*` çağrısı, `scripts/ui/tile_view.gd`) tek doğru yol. Ama bu, butunluk için bir risk değil FIRSAT: taş üretimi zaten tek fonksiyondan geçiyorsa, palet ve yarıçap merdiveni tek yerden dayatılabilir. Ek olarak marka açısından avantaj: okey taşı görselinin tamamı bizim, telif sorusu yok. Bir uyarı: Rummikub bir TESCİLLİ MARKA; görsel benzetmeden ve isimden uzak durulmalı (docs/LEGAL_IP_CHECK.md kapsamı).


- **Eşik:** okey-classic'te taş çizimi TEK fonksiyondan geçsin (çağrı yeri ≥2 ise birleştir); taş rengi/yarıçapı palet + R_PLATE(14) sabitinden okunsun, literal = 0. Zar/jeton gerekirse Kenney Boardgame Pack CC0'dan, ikinci kaynak = 0.

- **Bizde:** okey-classic tamamen prosedürel: 174 draw_* çağrısı, 0 sprite, 0 .tres. Doğru yol ama palet bağı yok.

- **Kaynak:** <https://opengameart.org/content/2d-poker-pack>


#### [orta · saatler] Craftpix Freebies: ticari serbest ve atıfsız AMA yeniden dağıtım yasak — ve AI eğitimi açıkça yasaklanmış

craftpix.net/file-licenses: 2.1.1 'You are permitted to use the resources in any number of personal and commercial projects for yourself or a client'; 2.1 'No attribution or link back to this site is required'; proje sayısı sınırsız. Yasaklar: 2.2.1 'You can not redistribute the art or modified version of the art' ve kaynak dosyaların (PNG/JPG/EPS/AI) yeniden satışı. 3.1.1 ('Using for AI' başlığı altında) varlıkların 'may not be used, in whole or in part, for the purposes of training, fine-tuning' AI/ML sistemleri için kullanılamayacağını söylüyor ve bu 'whether provided as free or premium content' yani ücretsizler de dahil. Bizim için iki pratik sonuç: (1) oyun içinde kullanmak serbest, ama varlıkları açık bir depoda (GitHub) ham hâlde tutmak 'redistribute' sayılabilir — depomuz /Volumes/ZA'da yerel ama yayına açılırsa risk; (2) hafızadaki 'AI 2B (Scenario/Layer)' fikri bu varlıklarla model eğitmeyi KAPSAM DIŞI bırakır. CC0 (Kenney) bu iki sorunun ikisini de yaşatmaz — bu yüzden CC0 tercih edilmeli.


- **Eşik:** Depoya giren varlıkların ≥%90'ı CC0. CC0 olmayan (CC-BY, özel lisans) varlık sayısı ≤ 10 ve her biri için atıf + yeniden dağıtım kısıtı manifestte yazılı. Açık depoya konan CC0-olmayan ham varlık sayısı = 0.

- **Bizde:** 2B tarafta hiç indirilmiş varlık yok (temiz sayfa). 3B tarafta 14+ ayrı paket var — 2B'de aynı hatayı tekrarlamama fırsatı.

- **Kaynak:** <https://craftpix.net/file-licenses/>


#### [orta · gunler] AI görsel üretimi: Google Play'in AI politikası ÖNCEDEN PİŞİRİLMİŞ varlıkları kapsamıyor, Apple'da AI maddesi yok — asıl engel telif ve Steam beyanı

Google Play Developer Program Policy'nin AI-Generated Content bölümü terimi şöyle tanımlıyor: 'AI-generated content is content that is created by generative AI models based on user prompts' — örnekler metin sohbeti ve 'Image or video generated by AI based on text, image, or voice prompts'. Yani oyuna ÖNCEDEN gömülmüş AI varlıkları bu tanıma girmiyor (çıkarım; bölüm bunu açıkça ele almıyor). Zorunluluk şu: 'Apps that generate content using AI must contain in-app user reporting or flagging features' — çalışma zamanında üretim yapmayan bizim oyunlarımız için geçersiz. Play Console'da AI beyanı bu bölümde geçmiyor. Apple App Store Review Guidelines'ta generatif AI içeriğine dair madde YOK; geçerli olan 5.2.1 'Don't use protected third-party material such as trademarks, copyrighted works... without permission' ve 5.2 'Make sure your app only includes content that you created or that you have a license to use'. Steam ise farklı: Ocak 2026 revizyonundan sonra bile ÖN-ÜRETİLMİŞ içerik (doku, seslendirme, metin) için mağaza sayfasında açık beyan istiyor; arka plandaki 'verimlilik araçları' muaf. ABD Telif Ofisi'nin Ocak 2025 Bölüm 2 raporu: insan yazarlığı şart, tamamen AI üretimi eser telif korumasına girmiyor, 'prompts alone do not provide sufficient control' — yani AI ile ürettiğimiz kart arkası ya da ikonun üstünde telif iddiamız olmaz, rakip birebir kopyalayabilir.


- **Eşik:** Eğer AI görsel kullanılırsa: her varlık için model adı + prompt + tarih kaydı (manifest), insan müdahalesi (paintover/yeniden renklendirme) oranı ≥ %50 ve belgelenmiş. Steam'e çıkılırsa ön-üretilmiş AI beyanı işaretli. Telif iddiası gerektiren varlıklarda (logo, ikon, kart arkası) AI kullanımı = 0. SIRA KURALI: palet dosyası + tema .tres + sanat kitabı kilitlenmeden AI varlığı sayısı = 0.

- **Bizde:** AI görsel kullanılmıyor. docs/GORSEL_KALITE_KARAR_BELGESI.md satır 231 zaten kaydetmiş: 'tutarsız referans sanatı olan bir stüdyo, tutarsız bir eğitilmiş model alır'.

- **Kaynak:** <https://support.google.com/googleplay/android-developer/answer/17190352?hl=en>


#### [dusuk · gunler] Adobe Firefly 'ticari güvenli' iddiası ve kurumsal tazminat — ama beta çıktılar tazminat dışı ve eğitim verisi tartışmalı

Adobe'un resmî SSS'i ilk ticari Firefly modelinin 'licensed content, such as Adobe Stock, and public domain content where copyright has expired' üzerinde eğitildiğini söylüyor; beta olmayan çıktılar ticari kullanılabilir, BETA çıktılar ticari kullanılabilir ama TAZMİNAT KAPSAMI DIŞINDA. 2023'te duyurulan kurumsal teklif 'full indemnification for the content created' içeriyor; basın özetlerine göre üçüncü taraf fikri mülkiyet iddialarında hukuki savunma ve parasal zararı karşılıyor, ama kullanıcının yaptığı ekleme/değişiklikler kapsam dışı. Karşı bulgu: Haziran 2024'te bir Bloomberg incelemesi Firefly'ın eğitim setinde Adobe Stock'a yüklenmiş Midjourney üretimi görseller bulunduğunu bildirdi (ikincil kaynak, Adobe tam yanıt vermemiş). Bizim için sonuç: Firefly piyasadaki en düşük riskli AI görsel seçeneği, ama (a) tazminat kurumsal plana bağlı, (b) USCO kuralı gereği çıktının telifi yine bizde olmaz, (c) eğitim verisi tartışması tamamen kapanmış değil. 'Kullanılabilir mi?' sorusunun cevabı: evet ama SIRAYLA — önce palet/tema, sonra AI; ve asla logo/ikon/marka varlığında.


- **Eşik:** AI kullanılacaksa: yalnız beta-olmayan model çıktısı; kurumsal tazminat planı aktif değilse AI varlığı sayısı = 0. Üretilen her varlık palet dosyasının ≤12 rengine yeniden eşlenmiş (color_map veya posterize) ve farkı ölçülmüş (ΔE ortalaması ≤ 5).

- **Bizde:** Kullanılmıyor. Karar belgesinde 'SIRA ŞART' notu var ama ölçülebilir eşik yok.

- **Kaynak:** <https://www.adobe.com/vn_en/cc-shared/fragments/products/firefly/faq>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Kenney UI Pack](https://kenney.nl/assets/ui-pack) | CC0 1.0 Universal | evet | Sayfada 'Files 430×'. Düğme, panel, kaydırıcı, onay kutusu, sekme, çerçeve ve ikon setleri. Dosya formatları sayfada yaz | Kenney — düz renk, yuvarlatılmış köşe, kalın kenar, gölgesiz-sade. Biz | aurora-2048, card-royale, okey-classic, night-hunt |
| [Kenney destek/lisans sayfası (CC0 beya](https://kenney.nl/support) | CC0 1.0 Universal | evet | Beyan aynen: 'Yes, all game assets on the asset pages are public domain licensed (CC0)', 'You're free to use them, even  | — | sekiz oyun (lisans referansı) |
| [Kenney Particle Pack](https://kenney.nl/assets/particle-pack) | CC0 1.0 Universal | evet | Sayfada 'Files 80×', 'Tile size 512 × 512', etiketler particle/shader/vfx. Duman/kıvılcım/parıltı türlerinin dökümü sayf | Kenney VFX — yumuşak, nötr gri tonlu maskeler. Renk shader/paletten ge | night-hunt (öncelik: 0 particle), card-royale, aur |
| [Kenney Boardgame Pack](https://opengameart.org/content/boardgame-pack) | CC0 1.0 Universal | evet | 19 farklı taş × 7 renk × 3 stil = 399 taş, 24 zar (2 renk), 68 kart (farklı arkalar + joker), jetonlar, 21 spritesheet,  | Kenney tahta oyunu — düz, yüksek doygunluk, kalın kenar. card-royale'i | card-royale (kart, zar, jeton), okey-classic (zar, |
| [Kenney Playing Cards Pack](https://kenney.nl/assets/playing-cards-pack) | CC0 1.0 Universal | evet | Sayfada 'Files 270×'. OpenGameArt yansımasına göre 270+ ayrı PNG sprite + tilesheet. 'pixel' etiketli — piksel sanatı ol | Kenney piksel — depodaki hiçbir oyunun ailesi değil. YÜKSEK çarpışma r | card-royale (yalnız doğrulama sonrası) |
| [Kenney Input Prompts](https://kenney.nl/assets/input-prompts) | CC0 1.0 Universal | evet | 1500 dosya, 64×64 tile. Xbox/PlayStation/Switch/Steam Deck/Quest kumanda tuşları, klavye+fare, DOKUNMA HAREKETLERİ (touc | Kenney UI — UI Pack ile aynı aile, birlikte kullanılabilir. | okey-classic ve night-hunt (öğretici), card-royale |
| [Material Symbols (google/material-desi](https://github.com/google/material-design-icons) | Apache License 2.0 | evet | Üç değişken font: Outlined, Rounded, Sharp. Ayarlanabilir eksenler: Optical Size, Weight, Grade, Fill. Depoda font/ ve v | Material — nötr, geometrik, tek ağırlıkta tutarlı. Sora/Space Grotesk/ | sekiz oyun (tek ikon ailesi olarak) |
| [Lucide](https://lucide.dev/license) | ISC (Feather türevi 115 ikon: MIT) | evet | ISC metni 'use, copy, modify, and/or distribute this software for any purpose with or without fee' izni veriyor. Toplam  | Feather türevi — ince çizgi, tek ağırlık. Bizim UiKit'in kalın kenar ( | — (Material Symbols seçilirse kullanılmaz) |
| [Phosphor Icons](https://github.com/phosphor-icons/core/blob/main/LICENSE) | MIT ('Copyright (c) 2023 Phosphor  | evet | Ana sayfada '1,248 icons and counting', altı ağırlık: Thin, Light, Regular, Bold, Fill, Duotone. Webfont PUA kod noktala | Phosphor — yuvarlatılmış uçlu, dostane. Baloo2/Fredoka gibi yumuşak yü | — (yedek seçenek; Material Symbols ile BİRLİKTE ku |
| [game-icons.net](https://game-icons.net/about.html) | Creative Commons 3.0 BY | atif_ile | Yaklaşık 4.180 SVG ikon (yazar tablosu toplamı; Lorc 1.429, Delapouite 2.022 başta). Format SVG; PNG yol haritasında, fo | Çok yazarlı — kendi içinde TUTARSIZ. Tek yazar seçilmeden (örn. yalnız | card-royale (yalnız künye ekranı ve tek-yazar kura |
| [Screaming Brain Studios — 2D Poker Pac](https://opengameart.org/content/2d-poker-pack) | CC0 (sayfa beyanı: 'All assets in  | evet | İzometrik ve tepeden görünüm poker jetonları + kartlar, ayrıca özel jeton üretmek için şablonlar. | Düz vektörel — bizim 2B dilimize Kenney pikselden daha yakın. | card-royale (Holdem, Blackjack, Baccarat, Casino) |
| [Vectorized Playing Cards (Chris Aguila](https://mat.geogebra.org/material/show/id/FzmaZvg9) | LGPL v3 (readme: 'free software un | hayir | Tam 52'lik vektör deste (SVG). Türevleri (responsive-playing-cards, cardsJS, npm playing-cards-standard-deck) da LGPL. | Klasik Fransız destesi — görsel olarak iyi, hukuken riskli. | hiçbiri (yasak liste) |
| [Craftpix Freebies](https://craftpix.net/file-licenses/) | Craftpix özel lisansı (2.1.1 ticar | evet | Ücretsiz bölümde GUI kitleri, HUD paketleri, arka planlar. Sınırsız sayıda kişisel ve ticari proje; atıf gerekmiyor ('No | Değişken (paket paket farklı sanatçı) — tek paket kuralı mutlaka uygul | — (CC0 yeterliyse kullanılmaz) |
| [SIL Open Font License 1.1 resmî metni](https://openfontlicense.org/open-font-license-official-text/) | OFL 1.1 | evet | Önsöz: fontlar 'can be bundled, embedded, redistributed and/or sold with any software'. Şart 1: tek başına satılamaz. Şa | — | sekiz oyun (lisans referansı) |
| [Godot 4.6 DPITexture sınıf referansı](https://docs.godotengine.org/en/4.6/classes/class_dpitexture.html) | Godot MIT (motor özelliği, varlık  | evet | SVG tabanlı, çalışma zamanında yeniden rasterize edilen Texture2D. Özellikler: base_scale, color_map (Color→Color yenide | — | sekiz oyun (ikon yolu) |

### Bütünlük kuralları (denetlenebilir)

- TEK TEMA: Her oyunun tam olarak 1 adet `res://ui/tema.tres` dosyası olur ve `project.godot` içinde `gui/theme/custom` ile bağlanır. `add_theme_font_override`, `add_theme_color_override`, `add_theme_stylebox_override`, `add_theme_font_size_override` çağrı sayısı = 0. Yalnız `add_theme_constant_override` (separation/margin) serbest ve oyun başına ≤ 20. Bugünkü sayı: 552 (8 oyun) / 401 (4 2B oyun). Kapı betiği bu sayımı basar.
- TEK PALET: Oyun scriptlerinde ham `Color(...)` / `Color8(...)` literali = 0. Tüm renkler tek bir palet kaynağından (`res://ui/palet.tres` veya `class_name Palet`) okunur ve palet ≤ 10 ana + 2 vurgu = 12 renk içerir. Bugünkü sayı: 321 benzersiz literal (4 2B oyun), 587 (8 oyun). İstisna tanımlanmaz — docs/GORSEL_KALITE_KARAR_BELGESI.md'nin kendi uyarısı geçerli: 'Palet bin istisnayla ölür'.
- TEK BİÇİM, SEKİZDE SEKİZ: `ui_kit.gd` sekiz oyunda da aynı md5'e sahip olur ve her oyunda ≥ 14 çağrı alır. Bugün aurora-2048'de dosya YOK ve çağrı 0; diğer yedide 14-29 arası. Yarıçap merdiveni (R_PANEL 32 / R_CARD 20 / R_PILL 24 / R_BUTTON 22 / R_PLATE 14) dışında kullanılan köşe yarıçapı sayısı = 0.
- TEK İKON AİLESİ: Sekiz oyunda tek bir ikon kaynağı olur — ya Material Symbols (Apache-2.0, tek stil: Rounded VEYA Outlined) ya tek bir SVG seti (DPITexture + color_map). İkinci bir ikon ailesinden gelen varlık sayısı = 0. İkonun `wght` değeri metin fontunun `wght` değerine ±100 içinde eşlenir. Bugün iki kaynak yan yana yaşıyor: UmutySymbols (56 glif) + UiKit.IKONLAR (14 piksel-çizim ikon).
- ÜÇ FONT TAVANI, ROLLER YAZILI: Oyun başına en çok 3 ttf — 1 metin ailesi (DEĞİŞKEN, `wght` ekseni olacak), 1 display/başlık yüzü, 1 simge fallback. Aynı rolde iki yüz = 0 (bugün aurora ve card-royale'de Sora + Space Grotesk aynı rolde). `variation_embolden` kullanımı = 0 (MSDF ve TextMesh'i bozar, Godot belgesinde yazılı).
- GLİF KAPSAMI %100: Metin yüzü olarak atanan her fontun tr/en/de/es/fr kritik glifleri (çÇğĞıİöÖşŞüÜ äÄöÖüÜß áéíóúüñÑ¿¡ àâçéèêëîïôùûüÿœŒ) ve tipografik noktalama (“”‘’–—…) %100 kapsanır. Kapı: fontTools cmap taraması CI'da koşar. Bugün 7/7 kullanılan font temiz; `shared/.../Fredoka-wdth-wght.ttf` 5 Türkçe glif EKSİK ve metin yüzü olarak asla atanamaz.
- PUNTO MERDİVENİ: Kullanılan benzersiz font boyutu sayısı ≤ 6 ve hepsi UiKit TYPE_* merdiveninden (76/42/30/22 + en çok 2 ara basamak) gelir. Bugün sayılan: 22 farklı punto (14'ten 84'e). Literal punto = 0.
- TEK VFX KAYNAĞI: Particle dokuları `shared/godot/umuty_core/vfx/*.tres` altında ≥ 5 paylaşılan kaynak olarak durur (GradientTexture2D radial / NoiseTexture2D). Runtime'da Image üretip particle'a veren kod yolu = 0. Oyun başına en çok 1 flipbook atlası, atlas ≤ 2048×2048. night-hunt'ta motor particle düğümü ≥ 6 (bugün 0). Doku rengi palet dosyasından türer.
- LİSANS MANİFESTİ ZORUNLU VE PAKETTE DOĞRULANIR: Depoya giren her varlık için kaynak URL + lisans + indirme tarihi `docs/THIRD_PARTY_CC0_ASSETS.md`'ye yazılır. Varlıkların ≥ %90'ı CC0 olur. LGPL/GPL lisanslı GÖRSEL varlık sayısı = 0 (Vectorized Playing Cards dahil). CC-BY varlık alınırsa o oyunda oyun içi künye ekranı ZORUNLU — bugün okey-classic ve night-hunt'ta künye ekranı YOK. Lisans dosyalarının APK/IPA içine girdiği `include_filter` testiyle doğrulanır.
- TEK PAKET KURALI (3B'deki hatayı 2B'de tekrarlama): Bir işlev için (UI çerçevesi, ikon, particle, kart) yalnız TEK bir dış paket kullanılır. 3B tarafta 14+ ayrı CC0 paketi bugünkü uyumsuzluğun ölçülmüş sebebi; 2B tarafta henüz 0 dış paket var — bu temiz sayfa, ikinci paket eklendiği anda kaybedilir. Yeni varlık için tek soru: 'Bu, setin geri kalanıyla aynı sanatçıdan çıkmış olabilir mi?' Hayırsa ya yeniden stillendirilir ya atılır.
- AI SIRA KURALI: Palet dosyası + tema .tres + ikon ailesi kilitlenmeden üretilen AI varlığı sayısı = 0. Kullanılırsa: beta-olmayan model, model+prompt+tarih manifesti, çıktı paletin ≤12 rengine yeniden eşlenmiş (ΔE ort. ≤ 5), insan müdahalesi ≥ %50 belgelenmiş. Telif iddiası gereken varlıklarda (logo, mağaza ikonu, kart arkası) AI = 0 — USCO'ya göre salt AI çıktısı telif korumasına girmiyor.
- DEĞER BANDI HEDEFİ: Ham oynanış karelerinde koyu piksel oranı ≤ %25, açık piksel oranı ≥ %40. Bugünkü ölçüm %37-51 koyu / %10-23 açık, rakip ortalaması %8 koyu / %59 açık. Ölçüm `tools/qa/look.py` + `figureground.py` ile ham oyun karesinden (açılış ekranından DEĞİL — 'boş kare tuzağı' kaydı) alınır.
- İÇE AKTARMA KAPISI: Palet, atlas, SVG ya da font değiştirildikten sonra `--import` koşulur ve bu kapı betikte zorunludur. Koşulmazsa oyun eski varlığı kullanır ve günün işi sessizce kaybolur ('bayat içe aktarma' kaydı: bir ses işi tamamen bu yüzden gitti).
- ÇEVİRİ VE BÜYÜK HARF: Sekiz oyunda da `locale/ui.csv` + 5 dil (en,tr,de,es,fr) bulunur — bugün 6/8 (aurora-2048 ve card-royale'de locale/ klasörü YOK). `tr(...)` çıktısına uygulanan `to_upper()` sayısı = 0 (bugün ≥3) ve Godot'un Türkçe i/İ davranışı headless testle yazıya dökülmüş olur. Çeviri dizgelerindeki tofu (gösterilemeyen glif) sayısı = 0.

### Önerilen sıra

1. 1. (1 gün) PALET DOSYASINI YAZ — her 2B oyun için ≤12 renk (10 ana + 2 vurgu) tek kaynakta. Önce mevcut 321 literali kümele (en sık 12 rengi çıkar), sonra rakip değer bandı ölçümüne göre arka planı AÇ (koyu oranı %37-51 → ≤%25). Çıktı: `res://ui/palet.tres` + `tools/qa/renk.py`'ye 'ham Color literali = 0' kapısı. Bu olmadan diğer hiçbir madde kalıcı değil.
2. 2. (2 gün) TEMA .TRES ÜRET VE OVERRIDE'LARI SÖK — oyun başına tek `res://ui/tema.tres`, `project.godot` içinde bağlı. 401 override → ≤80 (yalnız constant). Önce en büyük iki oyundan başla: card-royale (173) ve aurora-2048 (137). Kapı: font/color/stylebox override sayısı = 0.
3. 3. (1 gün) AURORA-2048'İ ORTAK DİLE AL — `ui_kit.gd`'yi aurora'ya kopyala (7 oyunda md5 aynı), 137 override'ı UiKit çağrılarına çevir, ≥15 çağrıya çıkar. Sekiz oyun ilk kez aynı biçim dilini konuşur.
4. 4. (4 saat) PUNTO MERDİVENİNİ DAYAT — 22 farklı punto → ≤6, hepsi UiKit TYPE_* değerlerinden. Literal punto = 0. Tema .tres'te tanımlanır, kod punto vermez.
5. 5. (4 saat) FONT AİLE DİSİPLİNİ — oyun başına 3 dosya tavanı, roller yazılı. aurora ve card-royale'de Sora VEYA Space Grotesk'ten biri düşürülür. okey-classic (Bitter) ve night-hunt (Oswald) değişken sürümlerine geçer. `variation_embolden` kullanımı = 0. fontTools cmap kapısı CI'a eklenir (Fredoka'yı yakalar).
6. 6. (4 saat) TÜRKÇE BÜYÜK HARF TESTİ — headless Godot'ta `"iyi".to_upper()` çalıştır, sonucu yaz. 'IYI' çıkarsa `tr(...).to_upper()` desenini 3 yerden sök, büyük harfli dizgeyi çeviri dosyasına ayrı anahtar olarak koy. Kapı: `grep -rn 'tr(.*).to_upper()'` → 0. Bu, hiçbir testin yakalamadığı, Türk oyuncunun İLK ekranda göreceği bir kusur.
7. 7. (1 gün) İKON AİLESİNİ TEK KAYNAĞA İNDİR — Material Symbols (Apache-2.0, atıfsız, tek stil Rounded) seç, `wght` eksenini metin fontuna eşle, 14 piksel-çizim ikonu kaldır. Hedef kapsam ≥40 ikon. Alternatif yol: Godot 4.6 DPITexture + `color_map` ile tek SVG seti (deneysel sınıf riski için import-time PNG geri dönüş betiği hazır dursun).
8. 8. (1 gün) VFX TEK KAYNAK — `shared/godot/umuty_core/vfx/` altında ≥5 adet `.tres` (GradientTexture2D radial + NoiseTexture2D) üret, rengi paletten al. Dört 2B oyundaki 9 particle düğümünü bunlara bağla. Runtime Image üretimi = 0.
9. 9. (2 gün) NIGHT-HUNT VFX BORCU — nişancıda namlu alevi, kıvılcım, kan/toz, kabuk, patlama için motor particle düğümü ≥6 (şu an 0). Elle yazılmış `spark.gd` ortak .tres dokularına devreder. Bu, 'oyun hissi' farkının en görünür olduğu yer.
10. 10. (1 gün) LİSANS VE KÜNYE ALTYAPISI — okey-classic ve night-hunt'a oyun içi künye ekranı ekle. Bu yapılmadan CC-BY hiçbir kaynak (game-icons.net dahil) alınamaz. Lisans manifesti kapısı: varlık başına kaynak URL + lisans + tarih; LGPL görsel = 0.
11. 11. (1 gün) EKSİK YERELLEŞTİRME — aurora-2048 ve card-royale'e `locale/ui.csv` + 5 dil ekle (6/8 → 8/8). Ardından tofu denetimi: çeviri dizgelerini font cmap'leriyle çaprazla, gösterilemeyen glif = 0.
12. 12. (2 gün, İSTEĞE BAĞLI) DIŞ VARLIK — yalnız 1-11 bittikten sonra: Kenney UI Pack (CC0, 430 dosya) ve Kenney Boardgame Pack (CC0, 68 kart + 24 zar + 399 taş + 24 vektör) tek paket kuralıyla alınır ve hepsi palete yeniden renklendirilir. Palete uymayan parça ATILIR. Bu adım önce yapılırsa 3B tarafta 14 paketle yaşanan uyumsuzluk 2B'de tekrarlanır.
13. 13. (SONRA) AI GÖRSEL — palet + tema + ikon ailesi kilitli olmadan başlanmaz. Kilitliyse: beta-olmayan model, prompt/model/tarih manifesti, çıktı palete yeniden eşlenir (ΔE ort. ≤5), logo/mağaza ikonu/kart arkasında kullanılmaz (USCO: salt AI çıktısının telifi yok).

---

## Ses tasarımı ve sonik bütünlük (Godot 4.6, mobil, 8 oyun)

Depodan ölçtüğüm veri, sahibin teşhisini birebir doğruluyor: sorun tek tek seslerin kalitesi değil, aralarında hiçbir ortak akustik bağ olmaması. Sekiz oyunda SIFIR `AudioEffect` var — ne ortak reverb, ne limiter, ne sidechain compressor — yani her ses kendi "odasında" çalıyor ve Kevin MacLeod parçası ile Kenney tıklaması fiziksel olarak aynı mekâna ait değil; bu, bütünlüğün en ucuz ve en büyük kaldıracının hiç kullanılmadığı anlamına gelir. Otuz müzik dosyasının tamamında `loop=false`, `bpm=0`, `beat_count=0`; müzik `finished.connect(play)` ile döndürülüyor, yani her döngüde duyulur bir boşluk oluşuyor ve Godot 4.3+'ta gelen beat/bar senkronlu `AudioStreamInteractive` geçişleri metadata olmadığı için ÇALIŞAMAZ. Mevcut −16 LUFS kapısı dosya başına ölçüyor; sektörün tek resmi etkileşimli referansı olan ASWG-R001 ise taşınabilir platformlar için −18 LKFS ±2, ≤ −1 dBTP ve **30 dakikalık gerçek oynanış boyunca bütün karmanın** ölçülmesini istiyor — bizim hiç yapmadığımız ölçüm bu. Lisans tarafında FreePD'nin kapandığını doğruladım; yerine tek besteciden 200+ parçalık CC0 kütüphaneler (Abstraction) var ve bunlar bütünlük problemini kaynakta çözüyor, çünkü altı farklı besteci yerine tek bir enstrüman kadrosu ve tek bir mix karakteri getiriyorlar. Kevin MacLeod CC-BY olduğu için hem atıf yükümlülüğü hem de altı ayrı sonik dünya taşıyor; bu iki sorun aynı kararla çözülür.


### Bulgular


#### [kritik · gunler] Sekiz oyunda SIFIR AudioEffect: ortak reverb yok, bu yüzden hiçbir ses aynı mekâna ait değil

Depo taraması: `grep -rn -E "AudioEffect|Reverb|Limiter|Compressor|add_bus_effect" --include="*.gd" --include="*.tscn" games/ shared/` → 0 sonuç. Godot'ta bus efektleri mevcut ve listelenmiş: Amplify, BandLimitFilter, BandPassFilter, Capture, Chorus, Compressor, Delay, Distortion, EQ, EQ6, EQ10, EQ21, Filter, HardLimiter, HighPassFilter, HighShelfFilter, Limiter, LowPassFilter, LowShelfFilter, NotchFilter, Panner, Phaser, PitchShift, Record, Reverb, SpectrumAnalyzer, StereoEnhance. Sonik bütünlüğün tek en ucuz kaldıracı budur: farklı kaynaklardan gelen sesler ORTAK bir reverb kuyruğundan geçtiğinde kulak onları aynı mekâna yerleştirir. Uygulama: her oyunda `Reverb` adında bir bus açılır, `AudioEffectReverb` eklenir, `Master`'a gönderilir; SFX player'ları kuru sinyali `SFX` bus'ına, aynı anda bir kopyayı `Reverb` bus'ına yollar (Godot'ta bunun pratik yolu `SFX` bus'ına doğrudan düşük `wet` değerli bir reverb koymaktır, çünkü AudioStreamPlayer tek bus'a bağlanır). Oyun başına TEK reverb ayarı = oyun içi bütünlük; sekiz oyunda ortak bir `reverb_room_size` ailesi = stüdyo bütünlüğü.


- **Eşik:** Her oyunda tam 1 adet `AudioEffectReverb`; parametre ailesi: 2B oyunlar room_size 0.4 / wet 0.08, 3B iç mekân 0.6 / 0.14, 3B dış mekân 0.8 / 0.10. Kapı: `grep -c AudioEffectReverb` her oyun için = 1, wet değeri izinli üç değerden biri. Şu an: 0/8.

- **Bizde:** 8/8 oyunda hiç bus efekti yok. Kenney impact sesi, Kevin MacLeod parçası ve kendi prosedürel sesimiz üç ayrı akustik ortamdan geliyor ve hiçbiri ortak bir kuyrukla birleştirilmiyor.

- **Godot:** `AudioServer.add_bus_effect(bus_idx, AudioEffectReverb.new())`; `AudioEffectReverb.room_size/damping/wet/dry/predelay_msec`. Bus hiyerarşisi: `AudioServer.set_bus_send(idx, "Master")`, ses sağdan sola akar, döngü oluşamaz.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/audio/audio_effects.html>


#### [kritik · gunler] ASWG-R001: taşınabilir hedef −18 LKFS ±2 ve ≤ −1 dBTP; ölçüm 30 dakikalık GERÇEK oynanış boyunca, bütün karma üzerinde

Sony Worldwide Studios Audio Standards Working Group, ASWG-R001 v1.10 (Ağustos 2013) — etkileşimli eğlence için tek resmi yüksellik tavsiyesi. Madde 4: ev platformları −24 (±2) LKFS. Madde 5: "the Average Loudness Level of audio content within a title developed for portable SCE platforms should be normalized to a Target Level of -18 (±2) LKFS". Madde 7: azami gerçek tepe −1 dBTP (ITU-R BS.1770-3 + EBU Tech 3341 uyumlu ölçer). Madde 9: "audio content should be measured as a whole, and should not focus on dialogue, sound effects or music specifically". Madde 10: asgari 30 dakika, oyunun tüm farklı bölümlerinden temsili kesit. Madde 3: Loudness Range (LRA) EBU Tech 3342 ile ölçülmeli. LKFS ve LUFS aynı birimdir, dokümanın kendi notu bunu söylüyor. Bizim kapımız bunun yalnız bir parçasını yapıyor: `tools/qa/ses_olcum.py` DOSYA BAŞINA LUFS + dBTP ölçüyor; oyun çalışırken çıkan karmanın yüksekliği hiç ölçülmedi. Bu, hafıza notundaki "✓ ama sıfır şey ölçüldü" tuzağının ses hâli: 1.400+ dosya yeşil olabilir ve oyun yine de kulakta +6 LU patlayabilir, çünkü aynı anda müzik + 3 SFX + jingle çalıyor.


- **Eşik:** Yeni kapı: her oyun için 30 dakikalık otomatik oynanış kaydının entegre yüksekliği −18 LKFS ±2, gerçek tepe ≤ −1 dBTP, LRA 6–12 LU. Dosya başına mevcut hiyerarşi (SFX −15 / jingle −12 / müzik −16 / ambiyans −22) korunur ama artık TEK BAŞINA yeterli sayılmaz.

- **Bizde:** `tools/qa/ses_olcum.py` yalnız dosya başına LUFS ve dBTP ölçüyor (BS.1770 biquad'ları frekans alanında uygulayan saf-numpy uygulama). LRA fonksiyonu yok, çalışan karma ölçümü yok, 30 dakikalık oynanış kaydı yok.

- **Godot:** `AudioEffectRecord` Master bus'ına eklenip 30 dk otomatik oynanış kaydedilir (tools/qa/oyna.py zaten emülatörde oynatıyor), çıktı `ffmpeg -af ebur128=peak=true` ile I/LRA/TP olarak raporlanır. Alternatif: `AudioEffectSpectrumAnalyzer` ile canlı izleme.

- **Kaynak:** <http://gameaudiopodcast.com/ASWG-R001.pdf>


#### [kritik · saatler] 30 müzik dosyasının TAMAMINDA loop=false — müzik `finished.connect(play)` ile döndürülüyor, her döngüde duyulur boşluk var

Ölçüm: `grep -E "^loop=" games/*/assets/audio/music/*.import` → 30/30 `loop=false`, 30/30 `loop_offset=0`. Kod tarafında döngü sinyalle yapılıyor: `games/bibo-market/scripts/main.gd:4099` → `_music.finished.connect(_music.play)`, aynı desen `games/*/scripts/systems/game_shell.gd:120` içinde menü müziği için dört oyunda tekrar ediyor. Bu yol zorunlu olarak boşluk üretir: `finished` sinyali akış tükendikten sonra, bir ses tamponu sınırında yayılır; ardından `play()` çağrısı akışı 0'dan yeniden başlatır. Araya en az bir tampon süresi (tipik 512–1024 örnek @44.1 kHz ≈ 12–23 ms) girer. MP3'te buna kodlayıcı gecikmesi/dolgusu (encoder delay/padding) da eklenir — Godot `AudioStreamMP3.loop_offset` alanını tam bu yüzden sunar ve bizde 30/30 dosyada 0. Sonuç: her müzik döngüsünde tekrarlayan bir hıçkırık; bu, "parçalar birbirinden bağımsız" hissinin en doğrudan teknik sebeplerinden biri, çünkü döngü kesintisi müziği oyunun değil, dosyanın zamanına bağlıyor. Ayrıca Godot dokümanı uyarıyor: döngüye alınmış sesler için `finished` sinyali ZATEN yayılmaz — yani "doğru" çözüme (loop=true) geçildiğinde bu kod yolu sessizce ölür; desen taraması yapılmadan loop açılırsa müzik tamamen durur.


- **Eşik:** 30/30 müzik dosyasında `loop=true`; OGG/MP3'te `loop_offset` sıfırdan büyük ve döngü başı sessizliğine eşit (±5 ms). `finished.connect(play)` deseni depoda 0 kez. Döngü boşluğu ölçümü: iki ardışık döngü ekinde RMS düşüşü ≤ 1 dB, 50 ms penceresinde.

- **Bizde:** 30/30 `loop=false`, 30/30 `loop_offset=0`; en az 5 yerde `finished.connect(play)` ile elle yeniden başlatma.

- **Godot:** `.import` dosyasında `loop=true` + `loop_offset=<sn>`; `AudioStreamOggVorbis`/`AudioStreamMP3` ikisi de yalnız "loop begin" noktası destekler, "loop end" yoktur — bitiş için `beat_count` kullanılır. Değişiklikten sonra `--import` ZORUNLU (bayat içe aktarma tuzağı).

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_audio_samples.html>


#### [kritik · saatler] Master'da limiter yok ve kullanılması gereken sınıf değişti: `Limiter` kullanımdan kaldırıldı, `HardLimiter` kullanılmalı

Godot dokümanı `Limiter` için açıkça şunu söylüyor: "it is recommended to use the new hard limiter effect instead". Bizde ikisi de yok; Master bus'ında hiçbir efekt yok. Bu, ASWG-R001'in −1 dBTP tavanıyla doğrudan çelişiyor: dosyalarımız tek tek −1 dBTP altında olsa bile, müzik + 2 SFX + jingle aynı anda çaldığında toplam sinyal 0 dBFS'i aşıp kırpılır (clipping). Doküman ayrıca `Amplify` için "setting the volume level too high can digitally clip the sound" diye uyarıyor ve bus eğitiminde Master'ı 0 dB altında tutmayı söylüyor. ASWG-R001 maddesi (e) tam bu riski adlandırıyor: yeniden örnekleme ve süzme gibi gerçek zamanlı DSP tepe seviyelerini kayda değer biçimde yükseltebilir, bu yüzden pay bırakılmalıdır. Mobilde bu daha da kritik çünkü telefon hoparlörü kırpılmış sinyali hırıltı olarak verir ve bu, kulakta "ucuz oyun" sinyalidir.


- **Eşik:** 8/8 oyunda Master bus'ının son efekti `AudioEffectHardLimiter`, ceiling −1.0 dB. Master bus volume_db ≤ 0. 30 dakikalık oynanış kaydında gerçek tepe ≤ −1.0 dBTP, kırpma örneği sayısı 0.

- **Bizde:** Master bus'ında hiç efekt yok; kırpmaya karşı tek koruma dosya başına −1 dBTP kapısı, ki çakışan sesleri hiç hesaba katmıyor.

- **Godot:** `AudioEffectHardLimiter` (yeni sınıf), Master bus'ının EN SON efekti olarak eklenir. Eski `AudioEffectLimiter` kullanılmaz.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/audio/audio_effects.html>


#### [kritik · gunler] Ortak bus düzeni dosyası yok: her oyun bus'ları kod içinde, farklı yerlerde, farklı biçimde kuruyor

Depoda `default_bus_layout.tres` yok; genel olarak .tres kaynak dosyası SIFIR. Bus'lar kodda açılıyor: `games/aurora-2048/scripts/systems/juice.gd:77-80` (`AudioServer.add_bus(i)` + `set_bus_name` + `set_bus_send(i, "Master")`) ve `games/bibo-dash/scripts/main.gd:3211-3215` aynı işi farklı yazımla yapıyor. Depoda bus adı geçişleri: "Music" 35, "SFX" 34, "Master" 8. Yani stüdyoda yalnız iki alt bus var: Music ve SFX. Eksik olanlar: UI, Ambience, Jingle, Reverb (send). Bizim kendi `docs/STUDYO_STANDARDI.md` §5.1 zaten dört kategori tanımlıyor (SFX −15, Jingle −12, Müzik −16, Ambiyans −22 LUFS) ama motorda o kategorilere karşılık gelen bus YOK — yani standart ölçülüyor ama çalıştırılmıyor. Godot bus eğitimi yönlendirmeyi şöyle tarif ediyor: master dışındaki her bus çıkışını solundaki bir bus'a gönderir, ses sağdan sola akar, bu da yönlendirme döngülerini engeller.


- **Eşik:** Tek bir paylaşılan `shared/godot/umuty_core/audio/default_bus_layout.tres`, 8/8 oyunda aynı dosya: Master ← {Music, SFX ← {UI}, Ambience, Jingle}. Kod içinde `AudioServer.add_bus(` çağrısı 0. Bus adları ve sayıları 8 oyunda birebir aynı (hash karşılaştırması).

- **Bizde:** 0 .tres; bus'lar iki ayrı oyunda iki ayrı kod yoluyla çalışma zamanında açılıyor; yalnız Music ve SFX var; STUDYO_STANDARDI'ndaki Jingle ve Ambiyans kategorilerinin motorda karşılığı yok.

- **Godot:** `default_bus_layout.tres` + `project.godot` içinde `audio/buses/default_bus_layout` yolu. Proje başına tek dosya, `shared/`'dan sembolik bağ/kopya.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html>


#### [kritik · gunler] Kevin MacLeod CC-BY 4.0: 6 parça = 6 ayrı sonik dünya + zorunlu atıf metni; tek kararla ikisi birden çözülür

incompetech SSS'si atıf biçimini şu üç satır olarak veriyor: "<Başlık> Kevin MacLeod (incompetech.com)" / "Licensed under Creative Commons: By Attribution 4.0" / "https://creativecommons.org/licenses/by/4.0/". Video oyunları açıkça kapsanıyor ve atıfın genellikle ayarlar menüsündeki bir Credits ekranına konduğu söyleniyor; kredi verilemeyen durumlar için ücretli Standard License sunuluyor. Yani hukuken temiziz AMA iki maliyet var: (1) her oyunda görünür bir kredi ekranı zorunlu — mobilde ayarlar menüsünde, lokalize edilmiş; (2) ASIL SORUN bu değil: altı farklı parça altı farklı enstrüman kadrosu, altı farklı mix karakteri, altı farklı ton merkezi getiriyor. bibo-bash'te 13 müzik dosyası var (`bash_region_sneaky_snitc`, `bash_region_monkeys_spin`, `bash_region_fluffing_a_d` adlarından belli ki MacLeod kataloğundan) — tek oyunun içinde üç farklı bestecinin dünyası dolaşıyor. Bu, sahibin teşhisinin tam merkezi. Çözüm MacLeod'u atmak değil; TEK BİR kaynaktan tutarlı bir kadro seçmek.


- **Eşik:** Oyun başına müzik en fazla 2 farklı besteciden; stüdyo genelinde en fazla 3 besteci. Her oyunun müziklerinin ton merkezi (key) belgelenir ve aynı oyundaki parçalar arasında en fazla 1 beşli (perfect fifth) uzaklık. Tempo ailesi: oyun başına BPM aralığı ≤ ±25 BPM. Kapı: `docs/SONIK_PALET.md`'de her müzik dosyası için besteci / BPM / ton merkezi dolu; boş alan sayısı 0.

- **Bizde:** bibo-bash 13, bibo-market 20, bibo-tumble 10, card-royale 8, bibo-dash 6, aurora-2048 4 müzik dosyası — toplam 61 müzik dosyası, en az 4 farklı kaynaktan (Kevin MacLeod, hernandack, cynicmusic, +1). Hiçbirinin BPM'i veya ton merkezi kayıtlı değil (30/30 bpm=0). Kredi ekranı durumu ayrıca denetlenmeli.

- **Godot:** Motor işi değil; `.import` içindeki `bpm` alanı ton/tempo belgesinin makine tarafını taşır.

- **Kaynak:** <https://incompetech.com/music/royalty-free/faq.html>


#### [kritik · gunler] Tek besteciden 200+ parçalık CC0 kütüphaneler var — bütünlük problemini kaynakta çözen en ucuz hamle

Abstraction (Tallbeard Studios) müzik demeti: sayfa lisansı "CC-0 (Public Domain)" olarak gösteriyor, "All assets are available to use in any commercial or non-commercial project" diyor, değiştirmeye izin veriyor, atıf ZORUNLU DEĞİL ("It's not required" — isteğe bağlı kredi için "Abstraction" adı isteniyor). "Over 200 songs are included in this pack." Üreticiler NFT, AI/ML ve değiştirilmemiş varlığın doğrudan yeniden satışını onaylamadıklarını belirtiyor (yasak değil, tercih beyanı). İkinci paket "Three Red Hearts — Prepare to Dev" de CC-0 (Public Domain), ticari kullanım serbest, atıf gerekmez; etiketler chiptune/loop/music/video-game. Bunun bizim için değeri: 200+ parça TEK BESTECİDEN geliyor demek, aynı enstrüman kadrosu, aynı mix karakteri, aynı üretim estetiği demek — yani "her biri bağımsız" probleminin doğrudan panzehiri. Üstelik CC0 olduğu için MacLeod'un kredi ekranı yükümlülüğü de ortadan kalkar. Kenney Music Jingles ayrıca CC0 ve 85 dosya içeriyor; bu, sekiz oyunun ORTAK jingle ailesi için biçilmiş kaftan (zaten Kenney kullanıyoruz, yani UI sesleriyle aynı aileden gelir).


- **Eşik:** Müzik kaynağı sayısı 4+'tan ≤2'ye indirilir. Hedef: oyun başına 4–8 parça, hepsi aynı kütüphaneden. Jingle ailesi 8/8 oyunda aynı (Kenney Music Jingles, 85 dosya içinden seçilmiş 6–10 jingle). Kapı: `audio_assets.json`'da farklı `composer` değeri sayısı ≤ 2.

- **Bizde:** En az 4 ayrı kaynak (Kevin MacLeod CC-BY, hernandack CC0, cynicmusic CC0, +1) ve 61 müzik dosyası. Kenney Music Jingles kullanılıyor ama `docs/THIRD_PARTY_CC0_ASSETS.md` "Kenney music: no background-music packs exist, only Music Jingles" diyor — yani jingle zaten elimizde, ortak aile olarak sistemleştirilmemiş.

- **Godot:** İndirilen .ogg/.mp3 dosyaları `audio/source/third_party/abstraction/` altına, provenans manifest'e; `.import` içinde loop/bpm/beat_count doldurulur; `AudioStreamPlaylist` ile bağlanır.

- **Kaynak:** <https://tallbeard.itch.io/music-loop-bundle>


#### [yuksek · saatler] bpm=0 ve beat_count=0 (30/30): Godot'un beat/bar senkronlu adaptif müzik geçişleri bizde fiziksel olarak çalışamaz

`grep -h "^bpm=" games/*/assets/audio/music/*.import | sort | uniq -c` → 30 adet `bpm=0`; `beat_count=0` de 30/30. `AudioStreamInteractive.add_transition()` imzası şu: `add_transition(from_clip: int, to_clip: int, from_time: TransitionFromTime, to_time: TransitionToTime, fade_mode: FadeMode, fade_beats: float, use_filler_clip: bool = false, filler_clip: int = -1, hold_previous: bool = false)`. `TransitionFromTime` değerleri: `IMMEDIATE=0`, `NEXT_BEAT=1`, `NEXT_BAR=2`, `END=3`. `fade_beats` ise fade süresini VURUŞ cinsinden alır. Yani geçişin "müzikal" olmasını sağlayan her şey (sonraki vuruşta geç, sonraki ölçüde geç, 2 vuruşluk çapraz geçiş) akışın BPM'ini bilmeyi gerektirir. BPM 0 iken geriye yalnız `IMMEDIATE` ve `END` kalır; `IMMEDIATE` tam da bugün duyulan "kesip başka parçaya atlama" hissini verir. Bu, adaptif müziğe geçmeden ÖNCE kapatılması gereken bir ön koşul ve maliyeti bir dosya alanı doldurmaktan ibaret.


- **Eşik:** 30/30 müzik dosyasında `bpm > 0` ve `beat_count > 0`, `bar_beats` 3 veya 4. BPM tespiti ±1 BPM doğrulukla (ffmpeg/aubio ile ölçülüp elle doğrulanır). Kapı: bpm=0 olan müzik dosyası sayısı 0.

- **Bizde:** 30/30 `bpm=0`, `beat_count=0`. Hiçbir müzik dosyası tempo metadata taşımıyor.

- **Godot:** `AudioStreamMP3.bpm / beat_count / bar_beats` ve `AudioStreamOggVorbis` eşdeğerleri; `.import` dosyasına yazılır. `AudioStreamPlaylist.get_bpm()` çalan klibe göre BPM döndürür.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_audiostreaminteractive.html>


#### [yuksek · gunler] AudioStreamInteractive: yatay yeniden dizmenin (horizontal resequencing) motor içi tam karşılığı — ek kod gerektirmiyor

Godot 4.3'te eklendi (15 Ağustos 2024), 4.6'da mevcut. Özellikler: `clip_count` (varsayılan 0), `initial_clip` (0). Sabit: `CLIP_ANY = -1` — bir geçişi "herhangi bir klipten" veya "herhangi bir klibe" olarak tanımlamayı sağlar; 10 klipli bir oyunda 90 geçiş yazmak yerine tek kural yazılır. `TransitionToTime`: `SAME_POSITION=0` (eşit uzunlukta klipler için), `START=1`, `PREVIOUS_POSITION=2`. `FadeMode`: `DISABLED=0`, `IN=1`, `OUT=2`, `CROSS=3`, `AUTOMATIC=4` (doküman varsayılan olarak bunu öneriyor). `AutoAdvanceMode`: `DISABLED=0`, `ENABLED=1`, `RETURN_TO_HOLD=2` — `hold_previous` ile birlikte "stinger çal, sonra kaldığın yere dön" davranışını kodsuz verir. Çalışma zamanı kontrolü `AudioStreamPlaybackInteractive` üzerinden: `switch_to_clip(clip_index: int)`, `switch_to_clip_by_name(clip_name: StringName)`, `get_current_clip_index()`. Bizim oyunlara somut karşılığı: bibo-bash'te bölge müziği değişimi (bugün 13 ayrı mp3 arasında sert kesme), bibo-dash'te `_music.pitch_scale = 1.15` ile yapılan "fever" geçişi (main.gd:1829 — perdeyi yükseltmek müziği tonaliteden koparır), bibo-market'te 20 müzik dosyası arasındaki bölge geçişleri.


- **Eşik:** Müziği olan 6 oyunun 6'sında müzik geçişi `IMMEDIATE` değil; `NEXT_BAR` veya `END` ile, `fade_beats` 1–4 arası. Sert kesme (fade_mode=DISABLED + from_time=IMMEDIATE) sayısı 0. bibo-dash'te `pitch_scale` ile müzik hızlandırma 0 kez (yerine ayrı fever klibi).

- **Bizde:** Hiç kullanılmıyor. Depoda `AudioStreamInteractive` 0 kez geçiyor; müzik değişimi doğrudan `_music.play()` ile sert kesme, bibo-dash'te ise `pitch_scale=1.15` ile perdeyi kaydırma.

- **Godot:** `AudioStreamInteractive` kaynağı (.tres olarak kaydedilir — depoda şu an SIFIR .tres var, bu da ilk paylaşılan kaynak dosyamız olur), `AudioStreamPlayer.stream` olarak atanır, `player.get_stream_playback().switch_to_clip_by_name(&"fever")`.

- **Kaynak:** <https://godotengine.org/releases/4.3/>


#### [yuksek · gunler] AudioStreamSynchronized: dikey katmanlama (stem) için motor içi karşılık — MAX_STREAMS=32, çalışma zamanında katman sesi

Doküman: "a stream that can be fitted with sub-streams, which will be played in-sync" ve "The streams begin at exactly the same time when play is pressed, and will end when the last of them ends"; bir alt-akış döngüdeyse çalma devam eder. `MAX_STREAMS = 32`. API: `stream_count` (varsayılan 0), `set_sync_stream(index, stream)`, `get_sync_stream(index)`, `set_sync_stream_volume(index, volume_db)`, `get_sync_stream_volume(index)`. Casual mobilde pratikliği: EVET, ama maliyeti var — N katman = N eşzamanlı sıkıştırılmış akış çözme. Godot dokümanı tam burada uyarıyor: Ogg Vorbis "require significantly more processing power to play back" ve "unless playing dozens of compressed sounds at the same time on mobile/web platforms" ifadesiyle mobilde onlarca eşzamanlı sıkıştırılmış sesin sorun olduğunu söylüyor; MP3 için "MP3 is useful for mobile and web projects where CPU resources are limited" diyor. Yani 3 katman mobilde güvenli bölge, 8 katman değil. Bizim oyunlar için doğru tasarım: 3 katman (temel ritim + harmoni + yoğunluk), yoğunluk katmanı oyun durumuna göre −60 dB ile 0 dB arasında yumuşatılır. bibo-dash'in hız kademeleri, bibo-bash'in kavga yoğunluğu, bibo-market'in birleştirme serisi bunun doğal adayları.


- **Eşik:** Oyun başına en fazla 3 eşzamanlı müzik katmanı; katman geçişi 1 bar içinde (≥0.8 s, ≤2.5 s) tamamlanır; katman açılış/kapanış rampası lineer değil, −60 dB tabanlı; mobil cihazda 3 katman çalarken ses iş parçacığı CPU payı ≤ %4. Katmanlar aynı dosya uzunluğunda (±0 örnek).

- **Bizde:** Hiç yok. Müzik tek parça, tek seviye; yoğunluk değişimi yalnız parça değiştirerek veya perde kaydırarak (bibo-dash) yapılıyor.

- **Godot:** `AudioStreamSynchronized` + `set_sync_stream_volume(i, db)`; `create_tween().tween_method()` ile katman rampası. Katmanlar WAV değil Ogg Vorbis olmalı (boyut), ama 3'ten fazlası mobilde riskli.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html>


#### [yuksek · saatler] AudioStreamPlaylist: menü/ambiyans müziği için en ucuz tekrar kırıcı — MAX_STREAMS=64, fade_time varsayılan 0.3 s

Özellikler: `fade_time` (float, varsayılan 0.3) — bir akış biterken diğeri başlarken kullanılan fade süresi; doküman akışların sonunda biraz fazladan ses bulunmasını istiyor ki fade çalışabilsin. `loop` (bool, varsayılan true), `shuffle` (bool, varsayılan false — açıkken her çalma başında ve her döngüde yeniden karıştırılır), `stream_count` (int, 0). Metotlar: `get_bpm()`, `get_list_stream(index)`, `set_list_stream(index, audio_stream)`. Sabit: `MAX_STREAMS = 64`. Bizim için en değerli kullanım: okey-classic ve night-hunt'ta müzik dosyası SIFIR — bu iki oyun şu an tamamen sessiz müzikle çalışıyor. Tek besteciden alınmış 4–6 parçalık bir playlist, `shuffle=true` ve `fade_time=1.5` ile bu iki oyuna sıfır kodla sürekli müzik verir. Ayrıca bibo-market'in menü müziği için `finished.connect(play)` yerine doğrudan playlist konulabilir.


- **Eşik:** okey-classic ve night-hunt'ta ≥4 parçalık playlist; `fade_time` tüm oyunlarda aynı değerde (1.5 s önerilir, varsayılan 0.3 çok kısa — kesme gibi duyulur); `shuffle=true`. Aynı parçanın arka arkaya tekrarı 0.

- **Bizde:** okey-classic: 0 müzik dosyası / 371 SFX. night-hunt: 0 müzik dosyası / 16 SFX. İki oyun müziksiz; diğerlerinde playlist hiç kullanılmıyor.

- **Godot:** `AudioStreamPlaylist` .tres kaynağı; `set_list_stream(i, preload(...))`, `fade_time`, `shuffle`, `loop`.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_audiostreamplaylist.html>


#### [yuksek · gunler] Sidechain ducking motorda var ama 8 oyunun 7'sinde hiç yok; olan tek uygulama tween ile elle yapılıyor

`AudioEffectCompressor` özellikleri ve varsayılanları: `attack_us` 20.0 (aralık 20–2000 µs), `release_ms` 250.0 (20–2000 ms), `threshold` 0.0 dB (−60…0), `ratio` 4.0 (1–48), `gain` 0.0 dB (−20…+20), `mix` 1.0 (0 kuru – 1 ıslak), `sidechain` (StringName, boş) — eşik tespiti için kullanılacak bus adı. Doküman sidechain'i açıkça oyun karması için tarif ediyor: "This technique is common in video game mixing to decrease the volume of music and SFX while voices are being heard." Bizde tek ducking uygulaması `games/aurora-2048/scripts/systems/juice.gd:155` → `func duck(seconds := 1.4, depth_db := 9.0)`; `main.gd`'de çağrılar `duck(0.7, 6.0)`, `duck(0.9, 8.0)`, `duck(1.3, 10.0)`, `duck(1.8, 10.0)`. Bu yaklaşım iki yönden zayıf: (1) sabit süre/derinlik, SFX'in gerçek transientini takip etmez — Wwise tarafındaki yerleşik ayrım da tam bu: olay tabanlı ducking sabit bir düşüş uygular, sidechain ise öne çıkacak sesin transientlerini izler; (2) diğer 7 oyunda hiç yok, yani stüdyo genelinde tutarsız. Sayısal başlangıç değerleri (bizim içerik için türetilmiş, ölçülerek ayarlanacak): Music bus'ında sidechain = SFX, threshold −18 dB, ratio 4:1, attack 20 µs (varsayılan, hızlı), release 250–400 ms, böylece kısa bir tıklama müziği ~4–6 dB geri çeker ve 300 ms'de bırakır.


- **Eşik:** 8/8 oyunda Music bus'ında sidechain compressor; threshold −18 dB, ratio 4:1, attack 20 µs, release 300 ms (±50). Jingle çalarken müziğin ölçülen düşüşü 4–6 dB (şu an aurora'da 6–10 dB, çok derin). `duck()` tween çağrısı sayısı 0.

- **Bizde:** Yalnız aurora-2048'de, tween ile Music bus volume_db değiştirerek; derinlik 6–10 dB, süre 0.7–1.8 s. Diğer 7 oyunda ducking yok — jingle ile müzik üst üste biniyor.

- **Godot:** `AudioEffectCompressor.sidechain = &"SFX"`, Music bus'ına eklenir. `AudioServer.add_bus_effect()`.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_audioeffectcompressor.html>


#### [yuksek · gunler] Mobil hoparlör 500 Hz altını vermiyor: bas enerjisi boşa gidiyor, 700 Hz–1.5 kHz harmoniği bas hissini taşıyor

Telefon hoparlörlerinin tipik davranışı: yaklaşık 500 Hz altında sert düşüş, 3–9 kHz arasında yükselti; çoğu modern telefon hoparlörü 200 Hz altında zorlanır ve 100 Hz'de pratik olarak yoktur. Pratik sonuçlar: (1) bas içeriği 700 Hz–1.5 kHz bandında harmonik üreterek "hissettirilir"; (2) reverb/delay dönüşleri 200–400 Hz civarında high-pass edilir, yoksa küçük hoparlörde yalnız çamur olarak çıkar. Bir forum gözlemi iPhone eğrisinde ~750 Hz'de belirgin bir çıkıntı olduğunu ve 400 Hz high-pass ile dinlemenin iyi bir kontrol olduğunu söylüyor. UYARI — bu kaynaklar blog ve forum; telefon modelleri arasında büyük fark var, kesin bir ölçüm standardı değil, başlangıç değeri. Bizim için somut: 3B oyunlarda (bibo-bash çarpışma, bibo-tumble düşme) impact seslerinin ağırlığı büyük olasılıkla 60–150 Hz'de duruyor ve telefonda hiç duyulmuyor; aynı darbenin 800 Hz–1.2 kHz'de bir "gövde" katmanı olmadan mobilde zayıf kalır. Bu, sahibin "sesimiz cılız" şikâyetinin ölçülebilir kısmıdır ve LUFS ile yakalanamaz — LUFS K-ağırlıklı olduğu için 60 Hz'deki enerjiyi zaten düşük sayar ama sıfır saymaz.


- **Eşik:** Her SFX'te 300 Hz altı enerji payı ≤ %15 (FFT bant enerjisi ile ölçülür). Reverb bus'ında high-pass 250 Hz. Her impact sesinde 700 Hz–1.5 kHz bandında ölçülebilir gövde: o bandın enerji payı ≥ %20. Telefonda A/B: aynı ses hem referans kulaklıkta hem telefon hoparlöründe tanınabilir olmalı.

- **Bizde:** Hiçbir frekans bandı ölçümü yok; `ses_olcum.py` yalnız LUFS ve dBTP bakıyor. Hiçbir ses dosyasında high-pass uygulandığına dair iz yok. Mobil hoparlörde dinleme testi yok (emülatör ve iOS simülatör bilgisayar hoparlöründen çalıyor — bu da yanıltıcı).

- **Godot:** `AudioEffectHighPassFilter` (cutoff_hz) Reverb bus'ında; `AudioEffectEQ6/EQ10` ile mobil denetim preseti (geçici bir "telefon simülasyonu" bus'ı: 400 Hz high-pass + 8 kHz low-pass, yalnız test için). Varlık tarafında düzeltme ffmpeg ile kaynakta yapılır.

- **Kaynak:** <https://blog.landr.com/make-bass-audible-phone-speakers/>


#### [yuksek · gunler] SFX varyantı ve perde rastgeleleştirmesi 8 oyunun yalnız 3'ünde var; toplam 19 pitch_scale kullanımı

Ölçüm: `grep -rn "pitch_scale" --include="*.gd" games/` → 19 satır, bunların 4'ü arşivdeki `games/Eski/` içinde ve 3'ü müziğin perdesini değiştiriyor (SFX varyantı değil). Gerçek SFX perde rastgeleleştirmesi yalnız üç yerde: `games/night-hunt/scripts/systems/audio.gd:110` → `p.pitch_scale = clampf((1.0 + _rng.randf_range(-j, j)) * perde, 0.4, 3.0)`; `games/okey-classic/scripts/systems/audio.gd:85` → `randf_range(0.94, 1.06)`; `games/bibo-dash/scripts/main.gd:3303` → `_vox.pitch_scale = randf_range(0.97, 1.05)`. Yani aurora-2048, bibo-bash, bibo-market, bibo-tumble, card-royale'de perde rastgeleleştirmesi YOK — aynı tıklama her seferinde birebir aynı çalıyor. Uygulamacı kaynakları için ölçülmüş bir "ses yorgunluğu eşiği" BULAMADIM (bu alanda hakemli çalışma arama sonuçlarında çıkmadı — "dogrulanamadi"). Yaygın uygulamacı tavsiyeleri: 1–3 yarım ses aralığında kaydırma, sık duyulan sesler (ayak sesi, silah) için en az 3–5 varyant. Bir yarım ses = 2^(1/12) ≈ 1.0595 çarpanı; yani ±2 yarım ses ≈ `randf_range(0.891, 1.122)`. Okey-classic'in 0.94–1.06'sı ≈ ±1 yarım ses — makul ama tek başına yeterli değil; perde rastgeleleştirmesi tek başına doğal duyulmaz ve kulak yorgunluğu yapabilir, gerçek çözüm BİRDEN FAZLA KAYIT varyantıdır.


- **Eşik:** Saniyede 1'den fazla duyulabilen her olay için ≥3 ayrı dosya varyantı + ±1 yarım ses (0.944–1.059) perde ve ±1.5 dB hacim rastgeleleştirmesi. Aynı dosyanın ardışık iki kez seçilmesi yasak (son-çalınanı dışlayan seçici). Tekrar penceresi: aynı asset_id 120 ms içinde ikinci kez tetiklenemez (ses yorgunluğu + karma şişmesi koruması). Kapı: varyant sayısı <3 olan yüksek sıklıklı olay sayısı 0; perde rastgeleleştirmesi olmayan oyun sayısı 0 (şu an 5).

- **Bizde:** 5/8 oyunda hiç perde rastgeleleştirmesi yok. Varyant seçiminde "son çalınanı dışla" mantığı hiçbir oyunda yok. Tekrar penceresi (debounce) hiçbir oyunda yok.

- **Godot:** Paylaşılan `shared/godot/umuty_core/audio/sfx_bank.gd`: `cal(id, konum)` → varyant havuzundan son-çalınanı dışlayarak seçer, `pitch_scale` ve `volume_db` rastgeleleştirir, `_son_calma[id]` ile 120 ms penceresi uygular. Tek dosya, 8 oyunda ortak.

- **Kaynak:** <https://www.gamedeveloper.com/audio/the-power-of-pitch-shifting>


#### [yuksek · haftalar] Katmanlı SFX (transient + gövde + kuyruk) hiç yok: Kenney tek-katmanlı sesleri olduğu gibi kullanılıyor

Depoda SFX'ler tek dosya olarak çalınıyor; aynı olay için eşzamanlı birden çok katman çalan bir yapı yok. Katmanlı tasarımın sonik bütünlüğe katkısı doğrudan: TRANSIENT katmanı oyunun "kimliğini" taşır (hepsi aynı aileden gelir), GÖVDE katmanı malzemeyi anlatır (tahta/metal/cam), KUYRUK katmanı mekânı anlatır (ortak reverb ile birleşir). Üç oyunun üç farklı Kenney paketinden tek-katmanlı ses kullanması, tam olarak sahibin tarif ettiği "her biri bağımsız" hissini üretir. Godot'ta bunun motor içi karşılığı `AudioStreamSynchronized`: alt akışlar tam aynı anda başlar ve sonuncusu bitince biter, her katmanın kendi `volume_db`'si vardır (MAX_STREAMS=32). Yani katmanlı SFX için ayrı kod yazmaya gerek yok, kaynak olarak tanımlanır. Bizim için somut kural: her oyunun KENDİNE AİT tek bir transient ailesi olur (ör. bibo-bash için kısa, tok, 2–4 kHz tepe; aurora-2048 için yumuşak, 1–2 kHz tepe) ve o oyundaki HER önemli SFX bu transient katmanını paylaşır. Bu, 881 glb'li bir oyunda bile kulağa tek bir yapım gibi gelmeyi sağlar.


- **Eşik:** Her oyunda 1 transient ailesi, 3–5 dosya; oyunun önemli SFX'lerinin ≥%80'i bu aileden bir transient taşır. Katman sayısı olay başına 2–3 (mobil bütçe). Transient uzunluğu ≤ 40 ms, gövde 80–250 ms, kuyruk ortak reverb'den gelir (ayrı dosya değil).

- **Bizde:** 0 katmanlı SFX. Kenney Impact Sounds + Kenney Interface Sounds + prosedürel sesler tek katman olarak, doğrudan çalınıyor.

- **Godot:** `AudioStreamSynchronized` .tres olarak olay başına; veya ffmpeg ile üretim zamanında tek dosyaya pişirme (mobilde daha ucuz — 2 yerine 1 akış).

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html>


#### [orta · gunler] Frekans tahsisi (spectral carving): büyük yapımlarda hacim-ducking yerine BANT açma kullanılıyor

Audiokinetic'in Baldur's Gate 3 vaka çalışmasında anlatılan yaklaşım: karma kalabalıklaştığında klasik hacim tabanlı ducking mixi "EDM gibi" pompalayan bir şeye çeviriyor; Larian bunun yerine kritik sesler (büyüler) öne çıkacağı zaman belirli frekans bantlarını açıyor — örneğin büyüde bas algılandığında ambiyanstan bas frekansları çekiliyor. Ayrım şu: olay tabanlı ducking sabit bir düşüşü sabit bir süre uygular; sidechain ise öne çıkacak sesin transientlerini izler. DOĞRULAMA NOTU: Audiokinetic blog sayfası doğrudan çekilemedi (HTTP 403); bu bulgunun ayrıntıları arama sonucu özetinden alınmıştır, sayısal dB/Hz değeri kaynakta verilmemiştir — "dogrulanamadi" sayılmalıdır. Bizim için uygulanabilir sadeleştirilmiş hâli: Music bus'ına sidechain'li bir compressor yerine, Music bus'ına SFX ile tetiklenen bir bant düşüşü koymak Godot'ta doğrudan mümkün değil; ama pratik yaklaşım, müzik ve SFX'e SABİT ve birbirini tamamlayan EQ vermektir — müzik 1–3 kHz'de −2 dB çukur, SFX aynı bantta doğal olarak baskın. Bu, çalışma zamanı maliyeti olmayan ve bütünlüğü artıran statik bir çözüm.


- **Eşik:** Müzik bus'ında sabit EQ: 1.2–2.8 kHz bandında −2.0 dB (±0.5). SFX bus'ında aynı bantta düzlük (0 dB). Kapı: müzik + SFX aynı anda çalarken SFX'in o bantta tepe farkı ≥ 4 dB. Bu değerler bizim türetmemizdir, kaynakta sayısal karşılığı yoktur.

- **Bizde:** Hiç EQ yok; müzik ve SFX tam spektrumda çakışıyor. Bu yüzden Kenney tıklaması Kevin MacLeod parçasının içinde kayboluyor veya üstüne çıkıyor — ikisi arasında kasıtlı bir hiyerarşi yok.

- **Godot:** `AudioEffectEQ6` veya `AudioEffectEQ10` Music bus'ında; `set_band_gain_db(band, -2.0)`.

- **Kaynak:** <https://www.audiokinetic.com/learn/videos/CZ2tGrpi0Ww>


#### [orta · saatler] FreePD KAPANDI (doğrulandı) — 17 yıllık en büyük ücretsiz kamu malı müzik kaynağı artık yok

freepd.com bugün (2026-10-16) çekildiğinde şu metni veriyor: sitenin barındırılması ve bakımı durdu, "freepd.com is now permanently closed", 2008–2025 arası 17 yıl hizmet verdiği belirtiliyor. Sayfada artık hiçbir lisans metni YOK. Bunun bizim için iki sonucu var: (1) FreePD'ye dayanan herhangi bir mevcut varlığımız varsa provenansı (kaynak sayfası arşivi) artık canlı bağlantıyla doğrulanamaz — `docs/THIRD_PARTY_CC0_ASSETS.md` "'No copyright' is not accepted as a source claim by itself" diyor, bu kuralı FreePD kaynaklı her şey için yeniden denetlemek gerekir; (2) kamu malı müzik için yeni ana kaynak gerekiyor. Not: en.freepd.cn gibi aynaların CC0 iddiası var ama bunlar orijinal site değil, provenans zinciri kopuk — bizim standardımıza göre KABUL EDİLEMEZ.


- **Eşik:** Depoda FreePD kaynaklı varlık sayısı: denetlenip 0'a indirilir veya her biri için Wayback Machine arşiv bağlantısı + indirme tarihi `audio/manifest/audio_assets.json`'a yazılır. Kapı: `license_status` alanı boş veya kaynak sayfası 404 olan ses varlığı sayısı 0.

- **Bizde:** `docs/THIRD_PARTY_CC0_ASSETS.md` FreePD'den bahsetmiyor; mevcut kaynaklar Kenney, OpenGameArt (hernandack, cynicmusic) ve Kevin MacLeod. Ama manifest'te kaynak URL'si canlı doğrulanan bir kapı yok.

- **Godot:** Motor işi değil; `tools/qa/` altına bir lisans provenans doğrulayıcı (manifest'teki her kaynak URL'sine HEAD isteği) eklenir.

- **Kaynak:** <https://freepd.com/>


#### [orta · saatler] Pixabay CC0 DEĞİL — kendi lisansı var ve "standalone" yasağı içeriyor; CC0 varsayımı hatalı

Pixabay İçerik Lisansı özeti: ücretsiz kullanım var, atıf gerekmiyor ("Use Content without having to attribute the author"), uyarlama serbest. AMA: içeriği "on a Standalone basis" (dijital veya fiziksel) satmak veya dağıtmak YASAK; "Standalone" tanımı "no creative effort has been applied to the Content" ve içeriğin "remains in substantially the same form as it exists on our website" olması. Ayrıca tanınabilir marka/logo içeren içerik ticari mal veya hizmet için kullanılamaz; içerik ticari mal üzerine basılıp satılamaz; marka/ticaret adı olarak kullanılamaz. Özet sayfası oyun/uygulama kullanımını AÇIKÇA ele almıyor ve bağlayıcı olanın tam Terms of Service olduğunu söylüyor. Bizim standardımız (`docs/THIRD_PARTY_CC0_ASSETS.md`) tercih edilen temeli "CC0 1.0 / public domain equivalent" olarak sabitlediği için Pixabay bu çubuğun ALTINDA kalıyor: CC0 değil, geri alınamaz bir kamu malı feragati değil, ve lisans tek taraflı değişebilir. Karar: Pixabay'i müzik/SFX kaynağı olarak KULLANMA; kullanılacaksa ayrı bir lisans sınıfı açılıp her dosya için indirme tarihi + lisans metni anlık görüntüsü saklanmalı.


- **Eşik:** Depoda Pixabay kaynaklı ses varlığı sayısı: 0 (veya her biri için indirme tarihli lisans arşivi + `license_status: "pixabay_content_license"` etiketi ve LEGAL_IP_CHECK'te ayrı bölüm). Kapı: `license_status` değeri `internal_original | cc0_1_0 | ofl_1_1` dışında olan ses varlığı sayısı 0.

- **Bizde:** `docs/THIRD_PARTY_CC0_ASSETS.md` Pixabay'den bahsetmiyor; şu an kullanmıyoruz görünüyor. Risk, "ücretsiz müzik lazım" baskısıyla ileride eklenmesi.

- **Godot:** Motor işi değil; manifest şeması ve lisans doğrulayıcı kapısı.

- **Kaynak:** <https://pixabay.com/service/license-summary/>


#### [orta · gunler] Sonniss GDC Game Audio Bundle: GDC 2026 sürümü yayında, ücretsiz, atıfsız, ama AI/ML eğitimi ve kütüphane olarak yeniden satış yasak

sonniss.com/gameaudiogdc: "completely royalty-free for any commercial work", "No attribution is required", "on an unlimited number of projects for the rest of your lifetime"; medya üretimi (oyun, film, TV, etkileşimli projeler) için lisanslı. Yasaklar: AI/ML eğitimi ("Use for AI/ML training is strictly prohibited under our license terms"), ses efekti olarak yeniden satış ("Not as sound effects. That covers the original files and any edited or re-designed versions"), orijinalleri kendin kaydetmiş gibi göstermek. Bitmiş oyunun parçası olarak satmak SERBEST ("absolutely sell them as part of your finished game"). GDC 2015–2024 arası 8 koleksiyon, toplam ~207 GB; GDC 2025 sürümü YOK; GDC 2026 sürümü gdc.sonniss.com'da yayında: 7.47 GB+, 347+ dosya, birincil bağlantılar/Google Drive aynaları/resmi torrent üzerinden. Bizim için değeri: Kenney'in kısa, oyuncakımsı sesleri ile karıştırıldığında bütünlük BOZULUR — Sonniss profesyonel saha kayıtları, Kenney sentetik. Karar: Sonniss'i Kenney'in YANINA değil, YERİNE kullan ya da yalnız katmanlı SFX'in GÖVDE katmanı olarak kullan, transient Kenney/kendi ailemizden gelsin. Bu bir bütünlük kararıdır, lisans kararı değil.


- **Eşik:** Sonniss varlıkları yalnız gövde/kuyruk katmanı olarak, tek başına çalınan SFX olarak 0 kez. Lisans kaydı: `license_status: "sonniss_gdc_bundle"` + bundle yılı + indirme tarihi. AI/ML kullanımı: depoda bu dosyalarla model eğitimi yapan betik sayısı 0.

- **Bizde:** Kullanılmıyor. SFX kaynağımız Kenney Impact + Kenney Interface + kendi prosedürel sesimiz.

- **Godot:** Motor işi değil; `audio/source/third_party/sonniss/` + manifest; ffmpeg ile katman pişirme.

- **Kaynak:** <https://sonniss.com/gameaudiogdc>


#### [orta · saatler] Freesound CC0 kullanılabilir ama 2026'da GenAI tercih paneli eklendi — lisans artık tek başına yeterli bilgi değil

Freesound SSS: yükleyiciler üç lisanstan birini seçiyor — CC0, CC-BY 4.0, CC-BY-NC 4.0; eski sesler hâlâ Sampling+ taşıyabilir (CC bu lisansı emekliye ayırıyor). CC0 için: sesle "pretty much what you want" yapılabilir, satılabilir; tek kısıt yazar olduğunu iddia etmemek — atıf şartı listelenmiyor. ÖNEMLİ YENİ BİLGİ: Temmuz 2026'da bir "Generative AI preferences" paneli geldi; yükleyiciler lisansın ÜSTÜNE kısıt ekleyebiliyor (hiç ek tercih yok / yalnız açık kaynak modeller / yalnız ticari olmayan açık kaynak modeller / hiç üretken yapay zekâ yok) ve bu tercihler o kullanıcının TÜM seslerine uygulanıyor. Ayrıca yüksek hacimli indirme için API değil "Freesound Data Packs Portal" isteniyor. Bizim için sonuç: Freesound CC0 sesleri oyunda kullanmak serbest ve güvenli; ama (a) her ses için lisans alanının anlık görüntüsü saklanmalı (bizim mevcut kuralımız zaten bunu diyor: "use only individual sounds marked CC0 ... after per-sound provenance capture"), (b) bu seslerle herhangi bir ses üretim modeli eğitmek planlanıyorsa tercih paneli ayrıca kontrol edilmeli.


- **Eşik:** Freesound kaynaklı her ses için manifest'te: sound_id, yazar, lisans (yalnız `cc0_1_0`), indirme tarihi, sayfa anlık görüntüsü yolu. Eksik alanı olan varlık sayısı 0. Toplu indirme 0 (tek tek, provenansla).

- **Bizde:** `docs/THIRD_PARTY_CC0_ASSETS.md` Freesound'u "gelecek kaynak" olarak listeliyor ("use only individual sounds marked CC0"), şu an kullanılmıyor. Manifest şemasında `sound_id`/anlık görüntü alanı yok.

- **Godot:** Motor işi değil; manifest şeması genişletmesi.

- **Kaynak:** <https://freesound.org/help/faq/>


#### [orta · gunler] Kendi sesimizi üretmek: jfxr ve ChipTone çıktıları hukuken net; AudioStreamGenerator mobilde GDScript'ten riskli

jfxr (github.com/ttencate/jfxr) README'si net: "Any sound you create with jfxr is entirely yours" ve "you are free to use it in any way you like, including commercial projects"; atıf gerekmiyor. Kod lisansı üç maddeli BSD. `yarn build` sonrası `app/dist` yerel olarak çalıştırılabilir — yani çevrimdışı, tekrarlanabilir bir üretim hattı kurulabilir; ayrıca `lib/` altında npm'e yayınlanabilir bağımsız bir sentez kütüphanesi var (bu, SFX üretimini betikleştirmemizi mümkün kılar). ChipTone (sfbgames.itch.io/chiptone) lisansı: "All sounds created using ChipTone are FREE to use for any purpose, commercial or otherwise, under the CC0 licence"; itch sayfasının varlık lisansı alanı "Creative Commons Zero v1.0 Universal". Motor içi sentez tarafında Godot uyarıyor: `AudioStreamGenerator` performans kısıtları nedeniyle C# veya derlenmiş dilden kullanılmalı; GDScript'ten kullanılacaksa 11.025 Hz veya 22.050 Hz gibi düşük mix rate önerilir, ve tampon boşalırsa çalma durur ("cracking"). GDScript'te `push_frame` `push_buffer`'dan hızlı olabilir (diğer dillerde tersi). Bizim için karar: ÇALIŞMA ZAMANI sentezi yapma (mobilde riskli); bunun yerine ÜRETİM ZAMANI sentezi yap — jfxr'ın lib'i veya kendi numpy hattımız (`scripts/generate_night_hunt_audio.py` zaten numpy+ffmpeg kullanıyor) ile dosya üret, .ogg olarak gönder.


- **Eşik:** Çalışma zamanı `AudioStreamGenerator` kullanımı: 0. Üretim zamanı sentez: her üretilen ses için parametre dosyası (.json) depoda, yani ses YENİDEN ÜRETİLEBİLİR (`audio/source/*/\*.json` deseni zaten var). Kapı: `audio/rendered/` altındaki her dosyanın `audio/source/` altında bir kaynağı var; kaynaksız dosya sayısı 0.

- **Bizde:** `audio/source/*/*.json` + `audio/rendered/` hattı ZATEN kurulu (`audio/manifest/audio_assets.json` içinde `license_status: "internal_original"`, "Procedural synth placeholder generated in-repo"). Yani altyapı var, ama çıktılar "placeholder" olarak etiketlenmiş ve sonik palet kuralına bağlanmamış.

- **Godot:** Üretim: Python/numpy veya jfxr lib (Node). Motor: `AudioStreamGenerator` KULLANMA; `AudioStreamOggVorbis`/`AudioStreamWAV` ile önceden pişmiş dosya.

- **Kaynak:** <https://github.com/ttencate/jfxr>


#### [orta · saatler] Yapay zekâ ile ses üretimi: Stability Community License 1M$ eşiğine bağlı, MusicGen ağırlıkları ticari değil — ikisi de bizim CC0 çubuğumuzun altında

Stability AI Community License: Community katmanı "less than $1M in annual revenue" olanlar için; "For enterprise, API providers, and businesses with annual revenue exceeding $1M" Enterprise katmanı gerekiyor ve "Please contact Stability AI in order to purchase an Enterprise License" deniyor; atıf şartından bahsedilmiyor. Stability'nin kendi karşılaştırma sayfası film/TV/büyük stüdyo oyun haklarının barındırılan ürününde Enterprise plan gerektirdiğini söylüyor. Stable Audio Open'ın eğitim verisi Freesound'dan 472.618 ve Free Music Archive'dan 13.874 kayıt. MusicGen için kaynaklar ÇELİŞİYOR: bir rehber yayınlanan ağırlıkların CC-BY-NC 4.0 (ticari değil) olduğunu söylüyor, bir diğeri Meta'nın iç lisanslı müzik kütüphanesiyle eğitildiğini ve ticari kullanıma uygun olmadığını söylüyor — AudioCraft deposundaki model kartı doğrudan kontrol edilmeden KARAR VERİLEMEZ ("dogrulanamadi"). Ayrıca yapay zekâ çıktılarının telif edilebilirliği bu kaynaklarda ele alınmıyor. Bizim karar: üretilmiş müzik/SFX'i yayın hattına SOKMA. Gerekçe hukuki belirsizlik değil sadece — gelir eşiğine bağlı bir lisans, oyun tutarsa geriye dönük sorun yaratır ve bizim `docs/THIRD_PARTY_CC0_ASSETS.md` standardımız "geri alınamaz" temel istiyor. Ek risk: Sonniss ve Freesound lisansları kendi varlıklarıyla model eğitimini açıkça kısıtlıyor.


- **Eşik:** Yayına giden ses varlıklarında yapay zekâ üretimi payı: %0. Eğer ileride kullanılırsa: model adı + model kartı URL'si + lisans sürümü + üretim tarihi manifest'te zorunlu, ve lisans "gelir eşiğine bağlı" ise yayın öncesi hukuki inceleme zorunlu.

- **Bizde:** Yapay zekâ üretimi kullanılmıyor (manifest `internal_original` + CC0 kaynaklar). Risk, ses açığını hızlı kapatma baskısıyla ileride kullanılması.

- **Godot:** Motor işi değil; manifest şeması + `docs/LEGAL_IP_CHECK.md` bölümü.

- **Kaynak:** <https://stability.ai/license>


#### [orta · gunler] "Ses açık mı" verisi çelişkili: 2013'te %73 açık, 2022'de %8 açık — tasarım kuralı veriden değil, riskten türetilmeli

İki ana veri noktası birbirini neredeyse tam ters çeviriyor. (1) 2013, Appington/Amplify SDK telemetrisi: oyuncuların %73'ü sesi %10 ve üzerinde; ülkelere göre ABD %78, İngiltere %58, Çin ve Kore %90. (2) ~2022, TapResearch anketi, 2.400 kişi, "census balanced", tamamı mobil uygulama oyuncusu: "only 8% of gamers we surveyed said they play with game sound on" — ama aynı yazının sonucu "over 91% of the respondents indicated they play their games with sound off" diyor (%8 açık → %92 kapalı; iki rakam uyuşmuyor, yazı bunu çözmüyor). Diğer bulgular: %45 günde 6+ kez, %28 10+ oturum, %66 oturum başına 9+ dakika oynuyor; "58% of gamers who rarely or never have their device sound on" hiç oyun içi satın alma yapmamış — ama sesi açık olanlar için karşılaştırma rakamı VERİLMİYOR, yani bu korelasyon nedensellik kurmuyor. LoopMe anketi: mobil oyuncuların yalnız 1/5'i tam odaklı, %43'ü aynı anda TV izliyor, %18'i müzik dinliyor. SONUÇ: sesin elde tutmaya etkisi hakkında GÜVENİLİR bir ölçülmüş veri BULAMADIM — "dogrulanamadi". Doğru tasarım kuralı bu belirsizlikten çıkar: oyun sessizken TAM oynanabilir olmalı (her ses geri bildiriminin görsel karşılığı var), ses açıldığında ise ölçülebilir bir katma değer vermeli.


- **Eşik:** Sessiz oynanabilirlik kapısı: 8/8 oyunda, ses tamamen kapalıyken temel döngü tamamlanabiliyor; sesle verilen her kritik geri bildirimin (vuruş onayı, hata, birleşme, kazanma) görsel karşılığı var — eşleşmeyen geri bildirim sayısı 0. Ölçüm: oyun başına kritik olay listesi × {ses var mı, görsel var mı} tablosu, boş hücre 0.

- **Bizde:** Sessiz oynanabilirlik hiç test edilmemiş; `games/*/scripts/.../ad_bus.gd` yalnız reklam sırasında Master'ı susturuyor. Kalıcı sessiz modda oynanabilirlik kapısı yok.

- **Godot:** `AudioServer.set_bus_mute(0, true)` ile otomatik sessiz oynanış testi; mevcut `tools/qa/oyna.py` hattına bir "sessiz tur" eklenir.

- **Kaynak:** <https://blog.tapresearch.com/how-sound-preferences-impact-player-engagement>


#### [orta · saatler] Müzik formatı karışık (23 mp3 / 7 ogg) ve format seçimi gerekçesiz — Godot'un kendi tavsiyesi net

Ölçüm: `games/*/assets/audio/music/` altında 23 mp3, 7 ogg. Godot içe aktarma dokümanı: "Consider using WAV for short and repetitive sound effects, and Ogg Vorbis for music, speech, and long sound effects." MP3 için: "MP3 is useful for mobile and web projects where CPU resources are limited", "especially when playing multiple compressed sounds at the same time" ve "MP3 requires less CPU usage to play back compared to Ogg Vorbis". Ogg Vorbis için: "use a stronger compression that results in much smaller file size, but require significantly more processing power to play back". WAV: "lightweight to play back on the CPU (hundreds of simultaneous voices in this format are fine)" ama disk maliyeti yüksek. Döngü farkı: WAV döngü metadata'sı taşıyabilir; "Unlike WAV files, Ogg Vorbis and MP3 only support a 'loop begin' loop point, not a 'loop end' point." Karar matrisi bizim için: müzik → tek bir format (dikey katmanlama yapılacaksa MP3, çünkü 3 eşzamanlı akış çözülecek; yapılmayacaksa Ogg, çünkü boyut); kısa SFX → WAV (yüzlerce eşzamanlı ses sorunsuz, döngü metadata'sı var); uzun ambiyans → Ogg. Şu anki karışıklığın gerçek maliyeti tutarsızlıktan çok öngörülemezlik: hangi parçanın ne kadar CPU yediğini kimse bilmiyor ve döngü davranışı formata göre değişiyor.


- **Eşik:** Format kuralı: müzik ve >3 s sesler Ogg Vorbis (dikey katmanlama kullanan oyunlarda MP3), ≤3 s SFX WAV. Kapı: kuralı ihlal eden dosya sayısı 0. Oyun başına ses bütçesi: ≤30 MB (bu bizim mevcut belgemizde geçiyor), ölçülüp raporlanır.

- **Bizde:** 23 mp3 + 7 ogg müzik; SFX tarafında ogg/wav/mp3 karışık (oyun başına 16–371 dosya). Format seçimi için yazılı kural yok.

- **Godot:** `.import` dosyaları + `tools/assets/` altında bir format dönüştürücü; her değişiklikten sonra `--import` ZORUNLU.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_audio_samples.html>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Abstraction / Tallbeard Studios — Musi](https://tallbeard.itch.io/music-loop-bundle) | CC0 1.0 (sayfa: "CC-0 (Public Doma | evet | 200+ parça, tek besteciden, döngüye uygun oyun müziği. Sayfa: "All assets are available to use in any commercial or non- | Tek besteci (Abstraction) — tek enstrüman kadrosu, tek mix karakteri.  | Altı müzikli oyunun hepsi + müziksiz okey-classic  |
| [Tallbeard Studios — Three Red Hearts: ](https://tallbeard.itch.io/three-red-hearts-prepare-to-dev) | CC0 1.0 ("CC-0 (Public Domain)"; " | evet | Chiptune/loop oyun müziği paketi. Parça sayısı sayfada yazılı değil. Ticari kullanım serbest, değiştirme serbest, atıf g | Aynı stüdyo ailesi (Abstraction ile tutarlı) | card-royale, okey-classic, night-hunt |
| [Kenney — Music Jingles](https://kenney.nl/assets/music-jingles) | Creative Commons CC0 | evet | 85 dosya, kısa müzikal jingle. Kenney'in arka plan müziği paketi YOK, yalnız bu jingle paketi var. | Kenney — zaten kullandığımız Impact Sounds ve Interface Sounds ile AYN | 8/8 oyun (kazanma, kaybetme, ödül, seviye atlama) |
| [Kenney — Impact Sounds](https://kenney.nl/assets/impact-sounds) | Creative Commons CC0 | evet | 130 dosya. Sayfa yalnız CC0 etiketi gösteriyor; atıf veya ticari kullanım hakkında ek metin yok (CC0 zaten ikisini de se | Kenney sentetik aile | bibo-bash, bibo-tumble (zaten kullanılıyor) |
| [Sonniss — GDC Game Audio Bundle (2015–](https://sonniss.com/gameaudiogdc) | Sonniss GDC Bundle License (CC0 de | evet | 2015–2024 arası 8 koleksiyon ~207 GB; GDC 2026 sürümü gdc.sonniss.com'da 7.47 GB+ / 347+ dosya, ücretsiz. GDC 2025 sürüm | Profesyonel saha kaydı — Kenney'in sentetik ailesiyle KARIŞTIRILMAMALI | bibo-bash, bibo-tumble, night-hunt (ağırlık ve ger |
| [Freesound — yalnız CC0 işaretli sesler](https://freesound.org/help/faq/) | Ses başına: CC0 / CC-BY 4.0 / CC-B | evet | CC0 sesler ticari olarak kullanılıp satılabilir; tek kısıt yazar olduğunu iddia etmemek. 2026 Temmuz'da 'Generative AI p | Karışık — tek bir aile DEĞİL. Yalnız eksik varyantları tamamlamak için | Varyant açığı olan her oyun (ek crowd, whoosh, Fol |
| [ChipTone (SFB Games)](https://sfbgames.itch.io/chiptone) | Üretilen sesler CC0 1.0 ("All soun | evet | Tarayıcı tabanlı SFX üreteci. DAW öğrenmeden UI ve arcade sesleri üretmeyi sağlar. Atıftan sayfada bahsedilmiyor (CC0 za | KENDİ ailemizi üretmenin yolu — dışarıdan alınan karışık aileler yerin | 8/8 (ortak UI ailesi), aurora-2048 ve card-royale  |
| [jfxr (sfxr soyundan, açık kaynak)](https://github.com/ttencate/jfxr) | Kod: üç maddeli BSD. Üretilen sesl | evet | SFX üreteci. `yarn build` sonrası `app/dist` yerel çalıştırılabilir (çevrimdışı, tekrarlanabilir hat). `lib/` altında np | Tek parametre ailesiyle tutarlı SFX üretimi; mevcut `audio/source/*/*. | 8/8 — ortak UI ve geri bildirim ailesi |
| [Kevin MacLeod / incompetech (ŞU AN KUL](https://incompetech.com/music/royalty-free/faq.html) | CC-BY 4.0 (CC0 DEĞİL). Kredi veril | atif_ile | Zorunlu atıf biçimi üç satır: "<Başlık> Kevin MacLeod (incompetech.com)" / "Licensed under Creative Commons: By Attribut | ÇOK GENİŞ katalog — tam da sorunun kaynağı. Altı parça seçmek altı ayr | bibo-bash, bibo-dash, bibo-market, bibo-tumble, ca |
| [Pixabay Music (KULLANMA — uyarı kaydı)](https://pixabay.com/service/license-summary/) | Pixabay Content License — CC0 DEĞİ | dogrulanamadi | Ücretsiz kullanım var, atıf gerekmiyor, uyarlama serbest. AMA içeriği 'Standalone' (yaratıcı emek uygulanmamış, siteki h | Karışık, çok sayıda yükleyici — bütünlük açısından değersiz. | Hiçbiri — kullanılmaması önerilir |
| [FreePD (KAPANDI — tarihsel kayıt)](https://freepd.com/) | Artık sayfada lisans metni YOK | dogrulanamadi | 2008–2025 arası kamu malı müzik sunan site; bugün (2026-10-16) sayfa "freepd.com is now permanently closed" diyor, barın | — | Hiçbiri |

### Bütünlük kuralları (denetlenebilir)

- TEK BUS DÜZENİ: `shared/godot/umuty_core/audio/default_bus_layout.tres` sekiz oyunda birebir aynı dosya olarak kullanılır — Master ← {Music, SFX ← {UI}, Ambience, Jingle}. Denetim: 8 projenin `project.godot` dosyasındaki `audio/buses/default_bus_layout` değeri aynı, dosyanın sha256'sı aynı. Kod içinde `AudioServer.add_bus(` çağrısı sayısı 0.
- TEK REVERB, OYUN BAŞINA TEK AYAR: her oyunda tam 1 `AudioEffectReverb`, parametreleri üç izinli presetten biri (2B 0.4/0.08, 3B-iç 0.6/0.14, 3B-dış 0.8/0.10). Denetim: oyun başına AudioEffectReverb sayısı = 1 ve wet değeri izinli kümede. Reverb bus'ında 250 Hz high-pass zorunlu.
- MASTER ZİNCİRİ SABİT: her oyunda Master bus'ının son efekti `AudioEffectHardLimiter`, ceiling −1.0 dB; Master volume_db ≤ 0. Eski `AudioEffectLimiter` depoda 0 kez geçer. Denetim: 8/8 oyun, dosya karşılaştırması.
- MÜZİK METADATA TAM: her müzik dosyasının `.import` dosyasında `loop=true`, `loop_offset` döngü başı sessizliğine eşit (±5 ms), `bpm>0`, `beat_count>0`, `bar_beats` 3 veya 4. Denetim: `bpm=0` olan müzik dosyası sayısı 0 (bugün 30/30 ihlal).
- SİNYALLE DÖNGÜ YASAK: `finished.connect(` ile müzik yeniden başlatan kod deseni depoda 0 kez. Döngü motorun kendi döngü noktasıyla yapılır. Denetim: `grep -rn 'finished.connect' --include='*.gd' games/ | grep -i music` → 0 satır.
- BESTECİ SAYISI SINIRLI: oyun başına müzik en fazla 2 bestecidən, stüdyo genelinde en fazla 3. Her müzik dosyası için `audio/manifest/audio_assets.json` içinde `composer`, `bpm`, `key` alanları dolu. Denetim: boş alan sayısı 0, benzersiz composer sayısı ≤ 3.
- JINGLE AİLESİ ORTAK: kazanma/kaybetme/ödül jingle'ları sekiz oyunda tek bir aileden (Kenney Music Jingles, CC0, 85 dosya) seçilir; oyun kimliği parçanın kendisiyle değil, tempo ve ton merkezi seçimiyle verilir. Denetim: jingle dosyalarının kaynak paketi tek.
- TRANSIENT AİLESİ OYUNA AİT: her oyunun 3–5 dosyalık tek bir transient ailesi vardır ve o oyundaki önemli SFX'lerin ≥%80'i bu aileden bir transient taşır. Denetim: `audio_assets.json` içinde `transient_family` alanı; boş olan önemli SFX sayısı ≤ %20.
- VARYANT VE TEKRAR KURALI: saniyede 1'den fazla duyulabilen her olay için ≥3 dosya varyantı; seçici son çalınanı dışlar; perde ±1 yarım ses (0.944–1.059), hacim ±1.5 dB; aynı asset_id 120 ms içinde iki kez çalamaz. Tek paylaşılan `sfx_bank.gd` bunu uygular, oyun başına kopya kod yazılmaz. Denetim: varyantı <3 olan yüksek sıklıklı olay sayısı 0.
- DUCKING TEK YÖNTEM: müzik kısma yalnız Music bus'ındaki sidechain compressor ile yapılır (sidechain=SFX, threshold −18 dB, ratio 4:1, attack 20 µs, release 300±50 ms). Tween ile elle `volume_db` değiştiren `duck()` deseni 0 kez. Denetim: `grep -rn 'func duck'` → 0.
- FORMAT KURALI: müzik ve >3 s sesler Ogg Vorbis (dikey katmanlama kullanan oyunda MP3), ≤3 s SFX WAV. Denetim: kuralı ihlal eden dosya sayısı 0. Her format/kaynak değişikliğinden sonra `godot --import` ÇALIŞTIRILIR (bayat içe aktarma tuzağı — bir ses işi bu yüzden tamamen kaybolmuştu).
- MOBİL SPEKTRUM KURALI: her SFX'te 300 Hz altı enerji payı ≤ %15; her impact sesinde 700 Hz–1.5 kHz bandında enerji payı ≥ %20. Denetim: `ses_olcum.py`'ye bant enerjisi raporu eklenir, ihlal eden dosya listelenir.
- ÇALIŞAN KARMA ÖLÇÜLÜR: dosya başına LUFS kapısı TEK BAŞINA yeterli sayılmaz. Oyun başına 30 dakikalık otomatik oynanış kaydı alınır, ASWG-R001'e göre entegre yüksellik −18 LKFS ±2, gerçek tepe ≤ −1 dBTP, LRA 6–12 LU. Denetim: 8/8 oyun için güncel rapor dosyası var ve eşikler içinde.
- SESSİZ OYNANABİLİRLİK: ses tamamen kapalıyken temel döngü tamamlanabilir; sesle verilen her kritik geri bildirimin görsel karşılığı vardır. Denetim: oyun başına kritik olay × {ses, görsel} tablosunda boş hücre 0.
- LİSANS TEMELİ GERİ ALINAMAZ: ses varlıklarında `license_status` yalnız `internal_original`, `cc0_1_0` veya `ofl_1_1` olabilir. CC-BY (Kevin MacLeod), Pixabay Content License, Sonniss bundle ve yapay zekâ üretimi ayrı sınıftır ve her biri için indirme tarihi + lisans metni anlık görüntüsü + yükümlülük listesi zorunludur. Denetim: izinli küme dışında `license_status` taşıyan ve yükümlülük kaydı olmayan varlık sayısı 0.
- PROVENANS CANLI DOĞRULANIR: manifest'teki her kaynak URL'si periyodik olarak kontrol edilir (FreePD örneği: 17 yıllık kaynak kapandı ve sayfasında artık lisans metni yok). 404 veren kaynak için Wayback arşiv bağlantısı zorunlu. Denetim: doğrulanamayan kaynak sayısı 0.
- DESEN TARAMASI ZORUNLU: bir ses kusuru düzeltildiğinde aynı desen sekiz oyunda da aranır (bu taramada `finished.connect(play)` deseni 5+ yerde, `loop=false` 30/30 dosyada, sıfır AudioEffect 8/8 oyunda çıktı — hepsi kopyalanmış kusurlar).

### Önerilen sıra

1. 1) BUS İSKELETİ (1–2 gün, 8 oyun). Tek `default_bus_layout.tres`: Master ← {Music, SFX ← {UI}, Ambience, Jingle}. Master'ın son efekti `AudioEffectHardLimiter` ceiling −1.0 dB. Music bus'ına sidechain compressor (sidechain=SFX, threshold −18 dB, ratio 4:1, attack 20 µs, release 300 ms). Kod içindeki `AudioServer.add_bus(` çağrıları silinir. En yüksek etki/maliyet oranı burada: tek dosya, sekiz oyun, anında duyulur fark.
2. 2) ORTAK REVERB (1 gün). Oyun başına tam 1 `AudioEffectReverb`, üç preset ailesinden biri, Reverb yolunda 250 Hz high-pass. Bu tek adım 'her ses farklı yerden geliyor' hissini en çok azaltan şeydir, çünkü Kenney, MacLeod ve prosedürel seslerimizi aynı mekâna koyar.
3. 3) MÜZİK METADATA VE DÖNGÜ (yarım gün). 30/30 müzik dosyasında `loop=true` + doğru `loop_offset`, `bpm`, `beat_count`, `bar_beats`. `finished.connect(play)` deseni sekiz oyundan temizlenir. DİKKAT: loop açılınca `finished` sinyali yayılmaz — önce desen taraması yap, yoksa müzik sessizce durur. Sonra `godot --import` ZORUNLU.
4. 4) ÇALIŞAN KARMA ÖLÇÜMÜ (1–2 gün). `tools/qa/ses_olcum.py`'ye LRA eklenir; `tools/qa/oyna.py` hattına Master bus kaydı (`AudioEffectRecord`) bağlanır; oyun başına 30 dakikalık oynanış kaydının I / LRA / TP değerleri ASWG-R001'e göre raporlanır (−18 LKFS ±2, LRA 6–12 LU, ≤ −1 dBTP). Bu olmadan diğer tüm işler 'ölçülmeden yeşil' kalır.
5. 5) SONİK PALET BELGESİ (1 gün). `docs/SONIK_PALET.md`: oyun başına reverb preseti, transient ailesi, frekans tahsisi (müzik 1.2–2.8 kHz'de −2 dB çukur), BPM aralığı, ton merkezi, besteci listesi, jingle ailesi. Bu belge görsel taraftaki `GORSEL_KALITE_KARAR_BELGESI.md`'nin ses eşi olur ve bütünlük kurallarının denetlenebilir kaynağı haline gelir.
6. 6) PAYLAŞILAN SFX BANKASI (2–3 gün). Tek `shared/godot/umuty_core/audio/sfx_bank.gd`: varyant havuzu + son-çalınanı dışlama + perde (±1 yarım ses) ve hacim (±1.5 dB) rastgeleleştirmesi + 120 ms tekrar penceresi. Sekiz oyunda aynı dosya; şu an 5 oyunda hiç rastgeleleştirme yok.
7. 7) MÜZİK KAYNAĞINI TEKLEŞTİR (3–5 gün). Abstraction CC0 kütüphanesinden (200+ parça, tek besteci, atıf gerekmez) oyun başına 4–8 parça seçilir; besteci sayısı 4+'tan ≤2'ye iner. Aynı hamlede Kevin MacLeod CC-BY atıf yükümlülüğü azalır veya kalkar. okey-classic ve night-hunt'a `AudioStreamPlaylist` ile ilk müzik gelir (şu an 0 dosya).
8. 8) MOBİL SPEKTRUM DENETİMİ (2 gün). `ses_olcum.py`'ye bant enerjisi raporu: 300 Hz altı payı ≤ %15, impact seslerinde 700 Hz–1.5 kHz payı ≥ %20. İhlal eden dosyalar ffmpeg ile kaynakta düzeltilir. Ardından gerçek telefon hoparlöründe (emülatör değil) dinleme turu.
9. 9) ADAPTİF MÜZİK — DAR KAPSAM (3–5 gün). Yalnız iki oyunda pilot: bibo-dash'te `AudioStreamInteractive` ile normal→fever geçişi (`NEXT_BAR`, `FADE_AUTOMATIC`, `fade_beats=2`) — mevcut `pitch_scale=1.15` hilesi kaldırılır; bibo-bash'te `AudioStreamSynchronized` ile 3 katmanlı yoğunluk. Ölçülüp onaylanmadan diğer altı oyuna yayma.
10. 10) KATMANLI SFX (1–2 hafta). Oyun başına 3–5 dosyalık transient ailesi üretilir (jfxr/ChipTone ile, parametreleri depoda), gövde katmanı Kenney veya Sonniss'ten gelir, kuyruk ortak reverb'den. Önemli SFX'lerin ≥%80'i aileyi paylaşır. En pahalı iş; ilk dokuz adım bitmeden başlanmaz.
11. 11) SESSİZ OYNANABİLİRLİK KAPISI (1 gün). `AudioServer.set_bus_mute(0, true)` ile otomatik sessiz tur; her kritik sesli geri bildirimin görsel karşılığı tablolanır, eksikler kapatılır.
12. 12) LİSANS PROVENANS KAPISI (yarım gün). `audio_assets.json` şeması genişletilir (composer, bpm, key, transient_family, source_url, download_date, license_snapshot); her kaynak URL'sine periyodik HEAD kontrolü. FreePD'nin kapanması bu kapının neden gerektiğinin kanıtı.

---

## Godot 4.6 teknik sanat — bütünlüğü MOTORDA zorlayan mekanizmalar (GL Compatibility / mobil)

Depoyu taradım: SEKİZ oyunun da `renderer/rendering_method="gl_compatibility"`. Bu tek satır, araştırmanın geri kalanını belirliyor — Compatibility'de Decal, DOF, volumetrik sis, MSAA 2D, FXAA, SMAA, TAA, debanding, parçacık izleri, SSR, SSIL, SDFGI, VoxelGI, ışık projektörü, PCSS, subsurface, normal/roughness tamponu, compute shader, 2B HDR görüntü kapısı ve CompositorEffect'in HEPSİ kapalı; renk hassasiyeti RGBA8. Yani "AAA görünüm"ü motor efektiyle kovalamak bu yapılandırmada imkânsız; bütünlük yalnız TEK KAYNAKTAN SÜRÜLEN veri ile kurulabilir. Üç ölü yol ölçtüm: `lod_util.gd` ve `npc_actor.gd` üç yerde `VISIBILITY_RANGE_FADE_SELF` atıyor (Forward+ özel, Compatibility'de sert pop), `card-royale/project.godot:40` `msaa_2d=1` yazıyor (Compatibility'de desteklenmiyor), ve dört 3B oyunun 309 PNG dokusunun %100'ü Lossless içe aktarılmış (3B'de VRAM Compressed önerilir, 4:1 bellek farkı). Asıl yapısal bulgu: `addons/umuty_engine` her oyuna KOPYALANMIŞ ve ıraksamış (bibo-bash'e göre 24-36 dosya farkı, .uid'ler bile farklı) — sahibin "her parça bağımsız" teşhisinin motor katmanındaki kökü tam olarak bu. Çözüm üçlüsü: (1) `global uniform` + `RenderingServer.global_shader_parameter_set` ile tek sürücü, (2) tam-ekran dörtgen post-process LUT (Compatibility'de ÇALIŞIR, CompositorEffect çalışmaz) ile sekiz oyunu aynı renk dünyasına sokma, (3) `.tres` + Theme kaynağına geçiş (bugün 0 .tres, 737 `add_theme_*`/`theme_override` çağrısı).


### Bulgular


#### [kritik · gunler] Sekiz oyun da gl_compatibility — 20 motor özelliği KAPALI, bu bir karar değil kaza gibi duruyor

`grep renderer/rendering_method games/*/project.godot` → 8/8 oyunda `gl_compatibility`, `rendering_method.mobile` de aynı, `gl_compatibility/driver.android="opengl3"`. Resmî karşılaştırma tablosuna göre Compatibility'de ŞUNLAR YOK: Decal, ışık projektör dokusu, PCSS (omni/spot ve directional), VoxelGI, SSIL, SDFGI, volumetrik sis, SSR, MSAA 2D, TAA, FSR2, FXAA, SMAA, screen-space roughness limiter, subsurface scattering, normal/roughness tamponu, compute shader, debanding, variable rate shading, parçacık izleri, parçacık SDF çarpışması, alan derinliği bulanıklığı, 2B HDR görüntü kapısı, HDR çıkış, RenderingDevice erişimi, CompositorEffect. ÇALIŞANLAR: tonemap, glow (farklı uygulama), renk düzeltmeleri, derinlik/yükseklik sisi, SSAO (4.6'dan beri basitleştirilmiş), MSAA 3D, SSAA, tam-ekran dörtgen post-process, ReflectionProbe (mesh başına 2), LightmapGI (yalnız çizim). Renk hassasiyeti RGBA8 (düşük dinamik aralık), derinlik 24-bit ters-Z YOK, maliyet profili "düşük taban, yüksek ölçekleme". Karar noktası: Mobile işleyicisine geçmek Decal + FXAA + DOF + debanding + 2B HDR + parçacık izi açar ama RenderingDevice (Vulkan) zorunlu kılar; eski Android cihazlarda taban maliyet artar.


- **Eşik:** 8/8 oyun gl_compatibility; kapalı özellik sayısı 26. Karar kapısı: en düşük hedef cihaz Vulkan 1.0 destekliyorsa Mobile'a geç, yoksa Compatibility'de kal ve bu listeyi YASAK LİSTESİ olarak docs/STUDYO_STANDARDI.md'ye yaz (bugün yok).

- **Bizde:** 8/8 gl_compatibility. Hangi özelliğin neden kapalı olduğu hiçbir belgede yazmıyor; ekip (ve ajanlar) Forward+ varsayımıyla kod yazıyor — üç ölü yol bundan doğdu.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html>


#### [kritik · gunler] TEK LUT: sekiz oyunu aynı renk dünyasına sokmanın tek ucuz yolu — ve Compatibility'de doğru uygulama Environment DEĞİL, tam-ekran dörtgen

`Environment.adjustment_color_correction` iki biçim kabul eder: (a) yatay gradyan içeren Texture2D/GradientTexture1D — solda siyah, sağda beyaz, doğrusal gradyan hiçbir şey yapmaz; (b) 3B LUT — İçe Aktarma rıhtımında mod `Texture3D`'ye çevrilir ve yatay/dikey dilim sayısı girilir, girilmezse LUT HİÇ ETKİ ETMEZ. Önerilen çözünürlükler 17³, 33³, 51³, 65³; tek sayılar daha iyi aradeğerleme verir; renk düzeltmesi düşük frekanslı veri olduğu için düşük çözünürlük önerilir. Düzeltmeler tonemap SONRASI uygulanır. Resmî tablo Compatibility için "Color adjustments ✔️" diyor, ama 3B LUT yolunun Compatibility'de doğrulandığına dair açık bir resmî cümle BULAMADIM — bu noktada "doğrulanamadı", cihazda test şart. DAHA SAĞLAM MİMARİ: LUT'u Environment'a değil, tam-ekran dörtgene koy. Tablo "Fullscreen-quad custom post-processing ✔️" (Compatibility) / "CompositorEffects ❌" diyor. Yani `CanvasLayer(layer=128)` + `ColorRect(anchors=full)` + `canvas_item` shader'ı, `hint_screen_texture` ile ekranı okuyup `sampler3D` LUT'tan örnekler. Bu yol 3B oyunlarda DA 2B oyunlarda DA (aurora-2048, card-royale, okey-classic, night-hunt — hiçbirinde WorldEnvironment yok) birebir aynı çalışır. Bütünlük için kritik olan tam bu: aynı dosya, aynı kod, sekiz oyun.


- **Eşik:** 1 adet `umuty_master_lut.png` (33×33=1089×33 piksel şerit, Texture3D, horizontal slices=33), 8/8 oyunda aynı dosya, aynı `umuty_grade.gdshader`. Kapı: sekiz oyundan alınan açılış karesinde aynı 24-yamalı test kartı render edilip ΔE2000 ortalaması ≤ 2.0 olmalı (gözle ayırt edilemez eşiği). Dosya boyutu ≤ 150 KB (lossless PNG).

- **Bizde:** LUT yok. `adjustment_enabled=true` yalnız 4 3B oyunda, ve sadece `adjustment_contrast`/`adjustment_saturation` ile (bibo-bash: contrast 1.10, saturation 1.35-1.50 bölgeye göre DEĞİŞİYOR — yani bütünlüğü bozan yönde kullanılıyor). 4 2B oyunda hiç Environment yok.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html>


#### [kritik · saatler] SSAO Godot 4.6'dan beri Compatibility'de VAR (basitleştirilmiş) — temas gölgesi sorununun en ucuz motor cevabı ve bizde 0 oyunda açık

Resmî belge: "a simplified version of SSAO is available in the Compatibility renderer" (4.6'dan beri), "This implementation has a different look, but should perform significantly better on low-end devices compared to SSAO in Forward+" ve kritik kısıt: "When using the Compatibility renderer, only the Radius and Intensity parameters can be adjusted." 4.6 beta 1 notlarında GH-109447 "very simple SSAO in GLES3" olarak geçiyor. Dikkat: 4.4 belgelerinde SSAO Compatibility'de ❌ görünüyor — eski belgeye bakan bir ajan bu özelliği yok sanır. docs/GORSEL_KALITE_KARAR_BELGESI.md'deki "temas yok" teşhisinin doğrudan karşılığı budur: nesneler zeminin üstünde yüzüyor çünkü hiçbir yerde ortam oklüzyonu yok ve `stylized_surface.gdshader` hemisferik ambient'i düz ekliyor (oklüzyon bilgisi olmadan). SSAO + blob gölge ikilisi birlikte uygulanmalı; tek başına ikisi de yetmez.


- **Eşik:** 4 3B oyunda `env.ssao_enabled=true`, `ssao_radius` 0.6 m (karakter ayak izi ölçeği), `ssao_intensity` 1.4 — üçü de 4/4 oyunda AYNI. Kabul ölçütü: zemine değen nesnenin temas çizgisinde parlaklık düşüşü ≥ %18 (8-bit'te ≥ 46 seviye), kare süresi artışı ≤ 1.5 ms (orta seviye Android, 1080p).

- **Bizde:** `grep ssao_enabled games/` → 0 sonuç. Sekiz oyunun hiçbirinde SSAO yok. 4 3B oyunda WorldEnvironment var ama SSAO alanına hiç dokunulmamış.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html>


#### [kritik · gunler] Decal Compatibility'de YOK — resmî öneri Sprite3D; blob gölge mimarisi buradan kurulmalı

Resmî belge aynen: "Decals are only supported in the Forward+ and Mobile renderers, not the Compatibility renderer" ve hemen ardından "consider using Sprite3D as an alternative for projecting decals onto (mostly) flat surfaces". Yani `Decal` düğümü bizde hiçbir zaman çalışmayacak. Üç seçenek: (1) her hareketli aktöre `QuadMesh` + `StandardMaterial3D(shading_mode=UNSHADED, transparency=ALPHA, billboard=DISABLED, no_depth_test=false, render_priority=-1)` ile yarıçaplı alfa dokusu, zemine 0.02 m yukarıda, yere paralel; (2) MIT lisanslı `antzGames/Godot-Compatibility-Decal-Node` eklentisi — `DecalInstanceCompatibility` (MultiMeshInstance3D tabanlı) "thousands of decals with one draw call" iddiasında, ama normal/AO/roughness/emission dokusu DESTEKLEMİYOR, yalnız tam opak yüzeylere projekte ediyor ve unshaded; (3) beklemek — Compatibility decal desteği motora girdi ve 4.8 ile gelmesi bekleniyor (yüzey başına maks 8, kare başına varsayılan 64 decal). Bizim için doğru yol (1): tek `umuty_blob.gdshader` + tek doku, dört 3B oyunda aynı dosya. Blob gölgenin yarıçapı ve alfası YÜKSEKLİĞE bağlanmalı, yoksa zıplayan karakterin gölgesi onunla birlikte kalkar ve temas hissi yine kaybolur.


- **Eşik:** 4 3B oyunda tek paylaşılan `umuty_blob.gdshader`. Yarıçap = kapsül yarıçapı × clamp(1.6 − h/2.5, 0.7, 1.6); alfa = clamp(0.55 × (1 − h/2.0), 0.0, 0.55); h = zeminden yükseklik (m). Kapsama: hareketli aktörlerin %100'ü (bibo-bash NPC'leri dahil). Kare maliyeti: aktör başına 1 draw call, 60 aktörde ≤ 0.8 ms.

- **Bizde:** `grep -rn Decal games/` → 0 sonuç (8 oyunda). Blob gölge de yok. Dört 3B oyunda nesneler yüzüyor — docs/GORSEL_KALITE_KARAR_BELGESI.md'nin "temas yok" teşhisi tam olarak bu.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/3d/using_decals.html>


#### [kritik · gunler] global uniform + RenderingServer.global_shader_parameter_set: tek kaynaktan sekiz oyunu sürmenin motor mekanizması — bizde 0 kullanım

Shader'da `global uniform vec4 umuty_shadow_tint;` yazılır; isim Proje Ayarları > Shader Globals sekmesinde (büyük-küçük harfe duyarlı) önceden TANIMLANMIŞ olmalı yoksa shader derlenmez ve shader içindeki varsayılan değer yok sayılır. Çalışma zamanında `RenderingServer.global_shader_parameter_set("umuty_shadow_tint", Color(...))`. Belgenin kritik cümlesi: değer yazmak "can be done as often as needed without a performance cost, because it requires no CPU-GPU synchronization" — yani her karede değiştirmek bedava. Buna karşılık `global_shader_parameter_get()` "carries a large penalty" (render iş parçacığı senkronizasyonu) — okuma için bir autoload'da kopya tutulmalı. Globaller her shader türünde geçerli: canvas_item, spatial, particles, sky, fog. BU TAM OLARAK BİZE LAZIM OLAN ŞEY: `umuty_shadow_tint`, `umuty_rim_color`, `umuty_sky_color`, `umuty_ground_color`, `umuty_toon_steps`, `umuty_time_of_day` sekiz oyunda aynı adla tanımlanırsa, 3B `spatial` shader'ı ile 2B `canvas_item` shader'ı AYNI paletten beslenir — aurora-2048'in cam karosu ile bibo-bash'in binası ilk kez aynı dünyaya ait olur.


- **Eşik:** 8/8 oyunda aynı 6 global uniform adı ve aynı başlangıç değerleri (tek `umuty_globals.json`'dan üretilen `project.godot [shader_globals]` bloğu). Kapı: sekiz `project.godot`'un `[shader_globals]` bölümü bayt bayt aynı olmalı (`md5` karşılaştırması). `global_shader_parameter_get` çağrı sayısı sıcak döngüde 0.

- **Bizde:** `grep -rn "global_shader_parameter\|shader_globals" games/` → 0 sonuç. 24 .gdshader dosyasının hiçbirinde `global uniform` yok. Her shader kendi uniform'unu kendi kodundan alıyor; `stylize.gd` PRESETS'i GDScript Dictionary olarak 4 oyuna KOPYALANMIŞ.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html>


#### [kritik · gunler] ShaderMaterial körleşme tuzağının mimari cevabı: next_pass — bizde 0 kullanım

Deponun ölçtüğü ders (`stylize.gd` başlığında yazılı): StandardMaterial3D'yi ShaderMaterial ile DEĞİŞTİRİNCE `surface_kit.gd`'nin ürettiği normal_texture, normal_scale, roughness_texture, rim, metallic_specular ekrana HİÇ ulaşmadı — bütün bir yardımcı katmanın çıktısı çöpe gitti. Kodda hâlâ `_stilize(sm as StandardMaterial3D, p)` var; girdi zaten ShaderMaterial ise cast `null` verir ve işlev sessizce 0 döner. MİMARİ ÇÖZÜM: StandardMaterial3D'yi YERİNDE BIRAK, stilizasyonu `material.next_pass = shader_material` olarak ÜSTÜNE ekle. `next_pass` Material sınıfının özelliğidir, ikinci bir geçişte aynı geometriyi yeniden çizer; taban malzeme StandardMaterial3D olarak kalır, dolayısıyla `is StandardMaterial3D` sorgulayan her sistem (surface_kit, lod_util, value_scale, frame_grade) görmeye devam eder. Maliyeti: nesne başına bir ek draw call — bu yüzden next_pass yalnız gerçekten stilize edilecek yüzeylerde kullanılmalı, arka plan kütlesinde değil. İKİNCİ KORUMA: malzeme tipine bakan tüm sorgular tek bir `umuty_material.gd` yardımcısına toplanmalı (`taban(mi) -> StandardMaterial3D`, `stil(mi) -> ShaderMaterial`), böylece bir sonraki dönüşüm yine körleştirirse tek dosya düzeltilir.


- **Eşik:** `next_pass` kullanımı 0 → stilize edilen yüzeylerin ≥%80'inde. `is StandardMaterial3D` / `as StandardMaterial3D` doğrudan kullanımı depoda ≤ 2 yer (bugün taranmalı), geri kalanı `umuty_material.gd` üzerinden. Kapı: dönüşüm sonrası `surface_kit`'in ürettiği normal haritası sayısı ekranda > 0 (bugün 0 olduğu ölçüldü).

- **Bizde:** `grep -rn next_pass games/ --include="*.gd"` → 0 sonuç. `stylize.gd` hâlâ malzemeyi komple değiştiriyor; şu an shader'a elle normal girişi eklenerek yama yapılmış (kalıcı mimari değil).

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_material.html>


#### [kritik · haftalar] Theme kaynağı 0, theme_override çağrısı 737 — ve Godot'ta yerel override HER ZAMAN kazanır, yani tek dosyadan yönetmek şu an matematiksel olarak imkânsız

Godot'un tema öğesi çözümleme sırası (resmî): (1) kontrolün KENDİ yerel override'ı, (2) kontrolün `theme`'i — tip varyasyonu → sınıf adı → ata sınıf adları sırasıyla, sonra ağaçta YUKARI doğru her ata kontrolde aynı arama, (3) proje geneli tema (`gui/theme/custom`), (4) motorun varsayılan teması. Belge aynen: "Whenever a control has a local theme item override, this is the value that it uses" ve "not affecting anything else in the project, including this control's children". Yani `add_theme_color_override()` yazıldığı anda o kontrol temadan KOPAR. Depoda `add_theme_*`/`theme_override` sayımı: aurora-2048 138, card-royale 200, okey-classic 85, bibo-market 75, bibo-bash 71, night-hunt 59, bibo-dash 57, bibo-tumble 52 — TOPLAM 737. Theme kaynağı: 0. Doğru mimari: tek `umuty.theme` dosyası + tip varyasyonları (`BirincilButon` base_type=Button, `IkincilButon`, `BaslikEtiket`, `SayacEtiket`, `KartPanel`...). Varyasyon taban tipin üstüne yazar ("giving priority to the type variation") ve varyasyon başka varyasyonu genişletebilir — yani hiyerarşi kurulabilir. Kontrol tarafında tek satır: `theme_type_variation = "BirincilButon"`.


- **Eşik:** `add_theme_*` + `theme_override` toplam çağrı sayısı 737 → ≤ 40 (yalnız gerçekten tekil, animasyonlu durumlar). `gui/theme/custom` 8/8 projede dolu ve AYNI `umuty.theme` dosyasını gösteriyor. Tip varyasyonu sayısı ≥ 10. Kapı: `grep -rn "add_theme_" games/ --include="*.gd" | grep -v android/build | wc -l` ≤ 40.

- **Bizde:** 0 Theme kaynağı, 0 `.tres`, 737 yerel override, 8 projede `gui/theme/custom` boş. `ui_kit.gd` 732 satır ve 7 oyunda BİREBİR AYNI kopyalanmış — paylaşılan bir Theme'in GDScript'le taklidi, ama kaynak değil kod olduğu için editörde görülemiyor ve denetlenemiyor.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html>


#### [kritik · haftalar] Sıfır .tres: palet, eğri, gradyan ve ses havuzlarının hiçbiri kaynak değil — bütünlük denetlenemez hâlde

`find games shared -name "*.tres"` → 0. Sonuç: paylaşılan hiçbir malzeme, palet, animasyon eğrisi, gradyan veya ses havuzu YOK. Bugün bunların yerine sabit GDScript Dictionary'leri var: `stylize.gd` içindeki PRESETS (3 ön ayar × 11 alan, 4 oyuna kopyalanmış), `aurora-2048/scripts/theme.gd` içindeki tema tablosu, `bibo-bash/scripts/main.gd:340-349` içindeki 4 bölgelik glow/sis/doygunluk tablosu. Godot'un kaynak tipleri tam bu iş için var: `Curve`/`CurveTexture` (ivmelenme eğrileri — bugün 119 `create_tween` çağrısının her biri kendi `Tween.TRANS_*` seçimini yapıyor), `Gradient`/`GradientTexture1D` (renk rampaları, aynı zamanda 1B LUT olarak `adjustment_color_correction`'a verilebilir), `AudioStreamRandomizer` (ses havuzu — rastgele klip + perde aralığı tek kaynakta), ve özel `Resource` alt sınıfı (`UmutyPalette extends Resource` + `@export` alanları). Kaynak olmanın tek teknik üstünlüğü yok: (a) editörde görünür ve gözle denetlenebilir, (b) bir dosya, N oyun — git diff'te tek satır, (c) `.tres` metin olduğu için otomatik kapı yazılabilir, (d) `@tool` ile canlı önizleme.


- **Eşik:** En az 5 paylaşılan kaynak: `umuty_palette.tres` (12 renk), `umuty_easing.tres` (6 Curve), `umuty_gradients.tres` (4 Gradient), `umuty_sfx_pool.tres`, `umuty.theme`. 8/8 oyunda aynı dosya (md5 eşit). Sabit Dictionary olarak kalan palet/eğri tablosu sayısı 0. Kapı: `find games -name "*.tres" | wc -l` ≥ 5 ve her birinin 8 kopyası md5-eşit.

- **Bizde:** 0 .tres. 3 ayrı yerde sabit kodlanmış renk/değer tablosu; 119 `create_tween` çağrısı (aurora 16, bibo-bash 20, bibo-dash 12, bibo-market 16, bibo-tumble 12, card-royale 28, night-hunt 9, okey-classic 6) ve 0 AnimationTree — yani her animasyonun zamanlaması tek tek elle seçilmiş.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html>


#### [kritik · gunler] 2B oyunlarda motor glow'u İMKÂNSIZ: 2D HDR görüntü kapısı Compatibility'de yok — aurora ve card-royale sahte glow yapıyor, 3B oyunlar gerçek glow; tutarsızlık tam burada

Resmî tablo: "2D HDR viewport" → Compatibility ❌ (Mobile ✔, Forward+ ✔). Resmî belge 2B glow için `Rendering > Viewport > HDR 2D`'nin açılmasını, arka plan modunun Canvas yapılmasını ve Glow HDR Threshold'un düşürülmesini şart koşuyor. Biz Compatibility'de olduğumuz için aurora-2048 ve card-royale'de motor glow'u hiçbir ayarla açılamaz. İkisi de bunu kendi `canvas_item` shader'ında taklit ediyor: `aurora-2048/scripts/tile.gd` karonun etrafına `glow_pad = 24.0` piksel dolgu ekliyor ve `tile_glass.gdshader`'a `pad` parametresi geçiyor; `theme.gd` her tema için ayrı `glow_a` alfası tutuyor. Bu YANLIŞ DEĞİL — Compatibility'de tek doğru yol bu. Ama şu an 3B oyunlar motor glow'uyla (yayılma sabit, yalnız şiddet ayarlı), 2B oyunlar shader glow'uyla (yayılma 24 piksel sabit, alfa temaya göre değişken) parlıyor: iki ayrı fizik. Bütünlük çözümü: her iki tarafı da AYNI tam-ekran post-process geçişine taşımak (tablo: Compatibility'de tam-ekran dörtgen post-process ✔). O zaman glow da LUT de tek dosyadan gelir.


- **Eşik:** Glow yayılma yarıçapı 8/8 oyunda aynı ölçü biriminde ifade edilecek: ekran yüksekliğinin %'si (hedef %1.8, 1080p'de ~19 piksel). Eşik testi: sekiz oyundan alınan "tek parlak nokta" test karesinde glow profili yarı-genişliği birbirinden ≤ %15 sapsın.

- **Bizde:** 3B oyunlar: motor glow, intensity 0.18-0.9. 2B oyunlar: shader glow, `glow_pad=24.0` piksel sabit (çözünürlükten bağımsız — 720p'de ve 1440p'de farklı görünür, ayrı bir kusur). `hdr_2d` 8/8 projede ayarlanmamış (zaten etkisiz).

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html>


#### [kritik · haftalar] addons/umuty_engine her oyuna KOPYALANMIŞ ve ıraksamış — "her parça bağımsız" teşhisinin motor katmanındaki kökü

`games/<oyun>/addons/umuty_engine/scripts/` bibo-bash'te 24 .gd dosyası. bibo-bash'e göre fark sayısı: bibo-market 24, bibo-tumble 24, bibo-dash 25, card-royale 30, night-hunt 34, okey-classic 35, aurora-2048 36. Bazı dosyalar yalnız bibo-bash'te var (`art_director.gd`, `manifest_registry.gd`, `stage_library.gd`, `autoload/`), bazıları ise AYNI içerikte ama FARKLI `.uid` ile duruyor — yani Godot için bunlar aynı kaynak değil, sekiz ayrı kaynak. `ui_kit.gd` 7 oyunda birebir 732 satır (aurora-2048'de hiç yok; onun yerine `aurora_core` var). `stylized_surface.gdshader` 4 oyunda `diff -q` ile birebir aynı. Sonuç: bugün bir shader'ı veya bir ön ayarı düzeltmek 4-8 ayrı dosyayı elle düzeltmek demek; biri unutulursa oyunlar arası tutarsızlık doğar ve HİÇBİR KAPI bunu yakalamaz. Godot'ta doğru yapı: tek `shared/godot/umuty_engine/` dizini, her projeye sembolik bağ veya git submodule ile bağlanır; `.uid` dosyaları tek kaynaktan gelir. `shared/godot/umuty_core/` zaten var ama yalnız `games/Eski/` altındaki terk edilmiş proje onu kullanıyor — yani paylaşım altyapısı bir kez kurulmuş ve terk edilmiş.


- **Eşik:** Kopyalanmış motor dosyası sayısı (24 × 7 = ~168) → 24 (tek kaynak). Kapı: `tools/qa/` altına "paylaşılan dosya md5 eşitliği" testi — `shared/godot/umuty_engine/` altındaki her dosyanın 8 projedeki karşılığı md5-eşit olmalı, aksi 0 tolerans. Bugün böyle bir kapı YOK.

- **Bizde:** 8 ayrı kopya, 24-36 dosyalık ıraksama, farklı .uid'ler. `shared/godot/umuty_core/` yalnız terk edilmiş `games/Eski/merge-shitpost-market` tarafından referanslanıyor.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html>


#### [yuksek · saatler] VISIBILITY_RANGE_FADE_SELF üç yerde atanıyor ve HİÇBİR ŞEY yapmıyor — Forward+ özel

Resmî sınıf belgesi: `VISIBILITY_RANGE_FADE_SELF` ve `VISIBILITY_RANGE_FADE_DEPENDENCIES` için "Only supported when using the Forward+ rendering method." Compatibility'de yalnız `VISIBILITY_RANGE_FADE_DISABLED` davranışı vardır; o modda `visibility_range_*_margin` sönüm mesafesi DEĞİL histerezis mesafesi olur. Depoda üç atama: `games/bibo-bash/scripts/systems/lod_util.gd:119`, `games/bibo-dash/scripts/systems/lod_util.gd:119`, `games/bibo-bash/scripts/entities/npc_actor.gd:53`. Sonuç: LOD sınırında nesneler yumuşak sönmüyor, bir karede yok oluyor. Bu deponun adını koyduğu "sessiz yol kusuru" sınıfının ders kitabı örneği: hata yok, uyarı yok, test yeşil, ekranda pop var. Compatibility'de doğru çözüm: fade_mode'u DISABLED bırak, `visibility_range_end_margin`'i histerezis olarak kullan (pop'u yok etmez ama titremeyi yok eder) VE sönümü malzeme tarafında yap — `stylized_surface.gdshader`'a kameradan uzaklığa bağlı `ALPHA` veya dither kesmesi ekle (shader tarafı her işleyicide çalışır).


- **Eşik:** Ölü atama sayısı 3 → 0. Shader tarafı sönüm bandı: `visibility_range_end`'in son %12'sinde ALPHA 1.0→0.0. Kapı: `grep -rn "VISIBILITY_RANGE_FADE_SELF\|FADE_DEPENDENCIES" games/ --include="*.gd"` gl_compatibility projelerinde 0 satır dönmeli.

- **Bizde:** bibo-bash 13, bibo-dash 7 `visibility_range` kullanımı var; ikisinde de fade_mode Forward+ moduna ayarlı. bibo-market, bibo-tumble'da `visibility_range` HİÇ yok (568 ve 343 glb ile).

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_geometryinstance3d.html>


#### [yuksek · saatler] Glow Compatibility'de BAŞKA bir uygulama: Levels, Strength, Blend Mode, Mix, Map, Normalized özellikleri YOK

Resmî belge: "When using the Compatibility rendering method, glow uses a different implementation with some properties being unavailable" — gizlenen özellikler: Levels, Normalized, Strength, Blend Mode, Mix, Map, Map Strength. Çalışanlar: HDR Threshold, HDR Scale, Bloom, Intensity. Sonuç: Compatibility'de glow'un BOYUTU (yayılma yarıçapı) ayarlanamaz — tek etkileyen görüntü kapısı çözünürlüğüdür. Bu, "bütünlük" açısından doğrudan sonuç doğurur: bibo-bash dört bölgede `glow` 0.18 / 0.6 / 0.18 / 0.9 ve `bloom` 0.03 / 0.25 / 0.06 / 0.30 kullanıyor (main.gd:340-349). Yayılma sabit, yalnız şiddet değişiyor; 0.18 ile 0.9 arasındaki 5 kat fark aynı oyunun içinde iki farklı film gibi okur. Değer bandını daraltmak tek satırlık bir iş ve ölçülebilir.


- **Eşik:** Tüm oyunlarda `glow_intensity` ∈ [0.25, 0.45] (maks/min oranı ≤ 1.8, bugün 5.0), `glow_bloom` ∈ [0.05, 0.12] (bugün 0.03-0.30, oran 10.0), `glow_hdr_threshold` 8/8 oyunda AYNI tek değer. Kapı: `grep -rn "glow_intensity\|glow_bloom" games/ --include="*.gd"` çıktısındaki en büyük/en küçük oranı ≤ 1.8.

- **Bizde:** bibo-bash 4 bölgede 5 kat glow farkı, 10 kat bloom farkı. `ScreenGlow.pulse()` ayrıca 0.16-0.42 arası darbeler ekliyor. Diğer 3B oyunların glow değerleri ayrıca ölçülmeli. 2B oyunlarda motor glow'u hiç yok.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html>


#### [yuksek · gunler] instance uniform ile malzeme patlamasını durdurma — shader başına 16 sınır, Compatibility'de doku dizisi indeksleme kısıtı var

`instance uniform vec4 my_color : source_color = vec4(...);` — değer MALZEMEDE değil GeometryInstance3D'de tutulur, `node.set_instance_shader_parameter("my_color", v)` ile yazılır. Belge: "There is a practical maximum limit of 16 instance uniforms per shader"; doku ve dizi DESTEKLENMEZ, yalnız skaler ve vektör. Compatibility'ye özel kısıt: "Shaders compiled with GLSL versions below 4.0 cannot index a texture array with an instance uniform" — çözüm olarak `switch` önerilir. Ayrıca bir mesh birden çok malzeme kullanıyorsa ad/indeks/tip tam eşleşmedikçe ilk malzemenin parametreleri önceliklidir; `instance_index(0-15)` ile indeks elle sabitlenebilir. BİZE ETKİSİ: `stylize.gd::_convert` her yüzey için AYRI `ShaderMaterial` üretiyor. 881 glb'li bibo-bash'te bu, yüzlerce benzersiz malzeme demek; aynı shader'ı paylaşsalar bile her farklı malzeme ayrı draw call grubu açar. Doğru mimari: shader başına TEK ShaderMaterial (ön ayar başına 1, yani 3 tane), nesneye özgü renk/parlaklık farkları `instance uniform` ile.


- **Eşik:** Oyun başına benzersiz `ShaderMaterial` örneği ≤ 6 (bugün: yüzlerce). Instance uniform sayısı ≤ 16/shader. Kazanç ölçümü: Godot profilleyicide "Draw calls" sayacı bibo-bash açılış sahnesinde en az %40 düşmeli (ölçüm öncesi taban sayı kaydedilecek).

- **Bizde:** `grep -rn set_instance_shader_parameter games/` → 0. `stylize.gd::_stilize()` her çağrıda `ShaderMaterial.new()` üretiyor; 4 oyunda kopyası var.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html>


#### [yuksek · gunler] material_override yüzey geçersiz kılmasını EZER — bir kez ölçüldü ama depoda 415 çağrı daha var

`MeshInstance3D.material_override` NESNE başınadır ve `set_surface_override_material()` ile yazılan her şeyi ezer; `get_active_material()` ise override'ı döndürdüğü için OKUMA doğru, YAZMA etkisiz olur — hata yok, uyarı yok, sayaç bile artar. Bu kusur `tools/qa/malzeme.py` ile 2026-09-30'da bibo-market'in 25 ön plan yüzeyinde ölçülmüş ve `stylize.gd::_convert` içinde düzeltilmiş. Ama desen taraması yapılmamış: depoda `material_override` 149, `set_surface_override_material`/`surface_material_override` 266 çağrı var (android/build hariç). Aynı nesneye hem override hem surface_override yazan HER yol aynı sessiz kusuru taşır. Bu, MEMORY'deki "desen taraması" kuralının doğrudan uygulanması gereken yer.


- **Eşik:** Aynı MeshInstance3D'ye hem `material_override` hem `set_surface_override_material` yazan kod yolu sayısı: ölç → 0'a indir. Doğrulama aracı: çalışma zamanında sahneyi gezip `mi.material_override != null and mi.get_surface_override_material(i) != null` olan düğüm sayısını raporlayan test; kapı eşiği 0.

- **Bizde:** Tek bir yerde (`stylize.gd::_convert`) düzeltilmiş. Kalan 415 çağrı taranmamış. Dört 3B oyunda `_build_foreground` benzeri yollar `material_override` yazıyor.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_meshinstance3d.html>


#### [yuksek · gunler] MultiMesh yalnız bibo-market'te (12 çağrı) — 881/642/568 glb'li üç oyunda 0

`MultiMeshInstance3D` aynı mesh'in tüm kopyalarını tek draw call'da gönderir; resmî belge "useful to optimize the rendering of a high number of instances of a given mesh (for example trees in a forest or grass strands)" diyor. Compatibility'nin maliyet profili "low base cost, but high scaling cost" — yani draw call sayısı arttıkça en çok ACI ÇEKEN işleyici bizimki. Mobil CPU'ların çok sayıda küçük draw call göndermekte yavaş olduğu ayrıca belgeli. Depo durumu: bibo-market 12 MultiMesh kullanımı (343 glb ile en AZ varlığa sahip oyun), bibo-bash 0 (881 glb), bibo-dash 0 (642 glb), bibo-tumble 0 (568 glb). Bu ters orantı tek başına bir bulgu. UYARI: Occluder pişirme MultiMeshInstance3D'yi HESABA KATMAZ — yani MultiMesh'e geçirilen geometri occlusion culling'den düşer; ikisi birlikte planlanmalı. İkinci uyarı: MEMORY'deki "toplu çizim ve ışık" dersi — MultiMesh ışık alan yüzeyde okunurluğu bozmuştu; önce gölge çizdiren unshaded yüzeylere uygulanmalı.


- **Eşik:** Tekrar eden prop (çit, lamba, çöp kutusu, ağaç, yol çizgisi) için MultiMesh kapsama oranı ≥ %70. Ölçüm: Godot profilleyici "Draw calls" sayacı — bibo-bash açılış sahnesinde taban sayı kaydedilip %35 düşüş hedefi. Örnek sayısı ≥ 20 olan her mesh MultiMesh'e taşınacak (eşik: 20).

- **Bizde:** bibo-market 12, diğer 7 oyunda 0. En çok varlığa sahip bibo-bash'te hiç yok.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_multimeshinstance3d.html>


#### [yuksek · gunler] 309 3B dokunun %100'ü Lossless içe aktarılmış, yalnız 19'unda mipmap — 3B'de resmî öneri VRAM Compressed + mipmap

Ölçüm (android klasörleri hariç): bibo-bash 80 PNG / 80'i `compress/mode=0` (Lossless) / 8'inde mipmap; bibo-dash 96 / 96 / 11; bibo-market 59 / 59 / 0; bibo-tumble 74 / 74 / 0. VRAM Compressed (`compress/mode=2`) kullanan dosya sayısı: 0. Resmî belge: VRAM Compressed "the default and most common compression mode" DEĞİL — o Lossless'tır ve "default for 2D"dir; VRAM Compressed "Default for 3D" ve "Size on disk is reduced and video memory usage is also decreased considerably (usually by a factor between 4 and 6)". Somut sayı: 1024×1024 RGBA8 + mipmap → Lossless 5.33 MiB, VRAM Compressed 1.33 MiB. Mipmap için: "It's recommended to enable mipmaps in 3D", maliyeti "increase memory usage by roughly 33%", faydası "Textures will not become grainy in the distance". Mobil/web 4096×4096 üstü doku gösteremez. `import_etc2_astc=true` 8/8 projede açık — bu yalnız ETC2/ASTC ÜRETİMİNİ açar, dokunun VRAM modunda olmasını sağlamaz; ikisi karıştırılmış görünüyor. Yüksek kalite modu mobilde ASTC, varsayılan mod ETC2 kullanır. BÜTÜNLÜK BAĞI: mipmap'siz doku uzakta tanecikli, yakında net görünür — aynı sahnede iki farklı yüzey kalitesi, yani doğrudan "her parça bağımsız" hissi.


- **Eşik:** 3B yüzeye giden dokuların %100'ü `compress/mode=2` (VRAM Compressed) + `mipmaps/generate=true`. UI/ikon dokuları `compress/mode=0` + mipmap kapalı. Hiçbir doku 2048×2048'i aşmayacak (mobil güvenlik payı). Beklenen VRAM kazancı: 4:1 (opak RGB8'de 6:1). Kapı: `grep -L "compress/mode=2" $(find games/<3b-oyun>/assets -name "*.png.import")` boş dönmeli.

- **Bizde:** 309/309 Lossless, 19/309 mipmap, 0 VRAM Compressed. 4636 .import dosyası var — elle değiştirilemez, toplu yol şart (bkz. sonraki bulgu).

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html>


#### [yuksek · gunler] 4636 .import dosyasını toplu değiştirmenin resmî yolu: Project Settings > Import Defaults + çoklu seçim onay kutusu

Resmî belge: içe aktarma ayarı değiştirip Reimport'a basmak "will only be used for this asset and on future reimports" — yani dosya dosya. Toplu yol iki tane: (1) FileSystem rıhtımında "select every asset you want to reimport", o zaman her parametrenin yanında bir onay kutusu çıkar ve yalnız işaretlenenler hepsine uygulanır; (2) proje geneli: "the defaults for a resource type can be changed project-wide using the **Import Defaults** tab of the Project Settings dialog" — bu varsayılanlar `project.godot`'a yazılır ve YENİ içe aktarmaları etkiler. Ayrıca "Preset..." menüsüyle ayar kümesi kaydedilip temizlenebilir. `.import` dosyaları "contain important metadata" ve sürüm kontrolüne GİRMELİ; `.godot/` girmemeli (yer ve bant genişliği). Kaynağın MD5'i değişince otomatik yeniden içe aktarma olur. MEMORY'deki "bayat içe aktarma" dersiyle birleştir: kaynağı değiştirmek yetmez, `--import` koşmadan oyun eski varlığı kullanır — bir ses işi bu yüzden tamamen kaybolmuştu. Yani toplu değişiklik sonrası 8 projede `godot --headless --import` zorunlu bir adım, isteğe bağlı değil.


- **Eşik:** 8/8 `project.godot` dosyasında aynı Import Defaults bloğu (md5 eşit). Toplu değişiklik betiği: `tools/pipeline/import_defaults.py` → 4636 .import dosyasının hedeflenen alt kümesini değiştirir, ardından 8 projede `godot --headless --import` koşar ve `.godot/imported/` altındaki dosya sayısının değiştiğini DOĞRULAR (bugünkü kapılar bunu kontrol etmiyor). Kapı: içe aktarma sonrası beklenen dosya sayısı > 0.

- **Bizde:** 4636 .import dosyası, `[importer_defaults]` bölümü 8/8 projede YOK. Toplu değiştirme betiği yok. `--import` adımı MEMORY'de ders olarak var ama kapıya bağlanmamış.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/import_process.html>


#### [yuksek · haftalar] Compatibility'de mesh başına 8 omni/spot ışık ve GÖLGELİ ışıklar ÇOK GEÇİŞLİ — ışık sayısı doğrudan draw call çarpanı

Resmî tablo: Compatibility'de aydınlatma yaklaşımı "Single-pass forward; shadowed lights multi-pass" ve kritik not "Lights with shadows use a multi-pass approach and less accurate blending". Mesh başına maks 8 OmniLight/SpotLight (ayarlanabilir), maks 8 DirectionalLight. ReflectionProbe mesh başına yalnız 2 (Mobile'da 8, Forward+'ta sınırsız). LightmapGI "Rendering only" — Compatibility ışık haritası ÇİZEBİLİR ama PİŞİREMEZ ("Baking requires hardware with RenderingDevice support"), yani pişirme masaüstünde Forward+ ile yapılıp sonuç mobil projeye taşınabilir. Bu son nokta docs/GORSEL_KALITE_KARAR_BELGESI.md'nin "pişmiş ışık kapalı" teşhisinin ÇÖZÜMÜDÜR: statik geometri (binalar, yol, dükkân içi) LightmapGI ile masaüstünde pişirilir, mobilde bedavaya çizilir — Compatibility'de dolaylı aydınlatma elde etmenin tek yolu budur (VoxelGI ❌, SDFGI ❌, SSIL ❌). Gölgeli ışık sayısı ise sert bütçelenmeli: her gölgeli ışık o mesh için ek bir geçiş demektir.


- **Eşik:** Sahne başına gölge çizdiren ışık sayısı ≤ 1 (yalnız ana DirectionalLight). Mesh başına etkileyen omni/spot ≤ 4 (motor sınırı 8, yarısı güvenlik payı). Statik geometri için LightmapGI kapsama oranı ≥ %60, `lightmap_texel_size` 0.2 (bugünkü glb import değeri zaten 0.2). ReflectionProbe sahne başına ≤ 2.

- **Bizde:** LightmapGI kullanımı yok; glb import ayarlarında `meshes/light_baking=1` ve `lightmap_texel_size=0.2` var ama pişirme yapılmamış — yani altyapı hazır, adım atılmamış. Sahne başına gölgeli ışık sayısı ölçülmemiş.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html>


#### [orta · saatler] card-royale/project.godot'ta msaa_2d=1 — Compatibility'de MSAA 2D desteklenmiyor, ayar ölü

`games/card-royale/project.godot:40: anti_aliasing/quality/msaa_2d=1`. Resmî tablo: MSAA 2D → Compatibility ❌. Compatibility'de yalnız MSAA 3D ve SSAA (3B ölçek > 1.0) vardır. card-royale 2B bir oyun olduğu için MSAA 3D de ona hiçbir şey yapmaz — yani kart kenarlarındaki merdivenlenme için bu projede motor tarafı ÇÖZÜM YOK; tek yol çizim tarafı: `rendering/scaling_3d/scale` 2B'yi etkilemez, dolayısıyla kartlar `CanvasItem` shader'ında kendi kenar yumuşatmasını yapmalı (SDF tabanlı yuvarlak dikdörtgen + `smoothstep` 1.5 piksel bant) ya da kart yüzeyi `Sprite2D` yerine mipmap'li dokuya geçmeli. Aynı denetim 8 oyunun hepsinde yapılmalı: Compatibility'de anlamı olmayan her AA/post ayarı projeden silinmeli, çünkü duran ölü ayar bir sonraki ajana "AA açık" yalanını söylüyor.


- **Eşik:** Ölü proje ayarı sayısı 1 → 0. Kart kenarı: SDF `smoothstep` bandı 1.5 piksel (cihaz pikseli, `SCREEN_PIXEL_SIZE` ile ölçekli). 8/8 projede `anti_aliasing/*` bölümü denetlenecek.

- **Bizde:** card-royale'de 1 ölü ayar. Diğer 7 projede hiç AA ayarı yok (yani varsayılan: AA kapalı) — bu da bilinçli bir karar değil, boşluk.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html>


#### [orta · gunler] GPUParticles Compatibility'de resmî olarak GARANTİ EDİLMİYOR — Android gl_compatibility geçmişi var (GH-82419)

Resmî parçacık belgesi Compatibility işleyicisinden HİÇ söz etmiyor; yalnız "CPU particle systems are less flexible than their GPU counterpart, but they work on a wider range of hardware" ve "provide better support for older devices and mobile phones" diyor. Resmî işleyici tablosu Compatibility için "Particle trails ❌" ve "Particle SDF collision ❌" diyor — yani GPU parçacıkları ÇALIŞSA BİLE iz ve SDF çarpışması yok. Somut geçmiş: godotengine/godot#82419 — "Android Export, renderer gl_compatibility: glb with skeleton3d and GPUParticles3D invisible on the second run of the app", 4.1.1'de regresyon, Samsung A22/SM-T220 Android 13'te doğrulandı, bazı eski cihazlarda çöküyordu; geçici çözüm shader önbelleğini kapatmaktı (Calinou: her açılışta shader derleme takılması pahasına); PR #88573 ile 4.3'te kapandı. Bizim durumumuz tam bu kesişim: gl_compatibility + Android + Skeleton3D (4 oyunda `human_rig.gd`) + GPUParticles3D (8 oyunda `fx_library.gd:255`). 4.6'da düzelmiş olmalı ama bu KOMBİNASYON cihazda doğrulanmadan "çalışıyor" denemez. Üçüncü taraf kaynaklar Compatibility'de GPU parçacıklarının sessizce çalışmadığını iddia ediyor; resmî doğrulama bulamadım → doğrulanamadı.


- **Eşik:** Her 3B oyunda gerçek Android cihazda İKİ KEZ açılış testi: ikinci açılışta GPUParticles3D görünür parçacık sayısı > 0 ve rigged karakter görünür. Kapı: `tools/qa/` altına "ikinci açılış" testi eklenecek (bugün yok). Başarısızsa `fx_library`'de CPUParticles3D'ye düşme yolu; CPU parçacığında yayıcı başına aktif parçacık ≤ 400.

- **Bizde:** 8 oyunda 2'şer GPUParticles3D çağrısı (`fx_library.gd` kopyaları), CPUParticles 21 çağrı (bibo-dash 8, card-royale 8, bibo-bash 2, bibo-market 2, aurora 1). `fx_library.gd` 8 oyuna kopyalanmış. İkinci-açılış testi yok.

- **Kaynak:** <https://github.com/godotengine/godot/issues/82419>


#### [orta · saatler] Compatibility'de kenar yumuşatma için tek seçenek MSAA 3D + SSAA (scaling_3d/scale) — mobilde 2× MSAA tavanı

Resmî AA belgesi: MSAA "available in all renderers" (2×, 4×, 8×); TAA ve FSR2 "only available in the Forward+ renderer"; FXAA ve SMAA 1x "only available in the Forward+ and Mobile renderers, not the Compatibility renderer"; SSAA "available in all renderers" ve ayrı bir anahtarı yok — `Rendering > Scaling 3D > Scale`'i 1.0 üstüne çıkararak açılır (1.5 → 2.25× SSAA, 2.0 → 4× SSAA; 2.0 daha net çünkü donanımın iki-doğrusal süzgeci tam sayı katlarda temiz indirger). Mobil tavsiyesi aynen: "When targeting low-end platforms such as mobile or integrated graphics, FXAA is usually the only viable option" — ama FXAA bizde YOK. Devamı: "2× MSAA may be usable in some circumstances", "higher MSAA levels are unlikely to run smoothly on mobile GPUs". SSAA maliyeti tabloda "Very High". Yani Compatibility + mobil kombinasyonunda gerçekçi tek seçenek 2× MSAA 3D'dir ve o bile ölçülmeli. Bütünlük açısından: AA 8 oyunda AYNI olmalı, yoksa bir oyunun kenarları diğerinden sert okur.


- **Eşik:** 4 3B oyunda `rendering/anti_aliasing/quality/msaa_3d=1` (2×), 8/8 projede aynı değer. Kare bütçesi: 2× MSAA'nın maliyeti hedef cihazda ≤ 1.2 ms; aşarsa 0'a (kapalı) çekilir ve silüet okunurluğu rim ışığıyla telafi edilir. `scaling_3d/scale` mobilde 1.0'da kalacak (SSAA maliyeti "Very High").

- **Bizde:** 8 projenin 7'sinde hiç AA ayarı yok (varsayılan: kapalı), card-royale'de etkisiz bir `msaa_2d=1`. Yani AA konusunda bilinçli hiçbir karar alınmamış.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html>


#### [orta · gunler] Occlusion culling 0 kullanım — Compatibility desteği belgede YAZMIYOR (doğrulanamadı), ama yazılımsal olduğu için muhtemelen çalışır

Resmî belge yalnız Forward+ ve Mobile'dan söz ediyor; Compatibility hakkında tek cümle yok → doğrulanamadı. Belge "the greatest performance benefits can be observed when using the Mobile renderer" diyor çünkü Mobile'da derinlik ön-geçişi yok — Compatibility'de de yok, yani mantıken kazanç orada da yüksek olmalı, ama bunu CİHAZDA ölçmeden iddia etmem. Mekanizma CPU'da Embree ile yazılımsal rasterleştirme, dolayısıyla grafik API'sinden bağımsız. Açma: `Rendering > Occlusion Culling > Use Occlusion Culling` (Advanced açık olmalı), yeniden başlatma gerekmez. Pişirme: OccluderInstance3D + "Bake Occluders". KRİTİK KISITLAR: yalnız MeshInstance3D pişirilir — "MultiMeshInstance3D, GPUParticles3D, CPUParticles3D and CSG nodes are **not** taken into account" ve yalnız OPAK malzemeler sayılır. En etkili olduğu yer: çok odalı iç mekânlar, büyük duvar tipi engelleyiciler, küçük engellenen nesneler. Bizim oyunlarımızdan bibo-market (dükkân içi) ve bibo-bash (sokak, bina blokları) aday; bibo-dash (sonsuz koşu, açık koridor) ve bibo-tumble (parkur) muhtemelen kazanç vermez — belge "few occlusion culling opportunities" olan sahnelerde kurulum ve CPU maliyetinin değmeyebileceğini söylüyor.


- **Eşik:** Önce ÖLÇ: bibo-bash ve bibo-market'te occlusion culling açık/kapalı karşılaştırması, hedef cihazda kare süresi kazancı ≥ 1.5 ms olmalı; altındaysa KURMA (CPU maliyeti ve bakım yükü değmez). MultiMesh'e taşınan geometri occluder pişirmesinden düşeceği için iki iş birlikte planlanacak.

- **Bizde:** `grep -rn "occlusion\|OccluderInstance3D" games/` → 0 sonuç. 8 projede `use_occlusion_culling` ayarlanmamış.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/3d/occlusion_culling.html>


#### [orta · saatler] Mesh LOD açık ve üretiliyor ama lod_bias ve threshold_pixels hiç ayarlanmamış — varsayılan 1 piksel

glb içe aktarma ayarları doğru: `meshes/generate_lods=true`, `meshes/create_shadow_meshes=true`, `meshes/ensure_tangents=true` (4636 .import dosyasında). Resmî belge: "By default, mesh LOD generation happens automatically for imported 3D scenes (glTF, .blend, Collada, FBX)" — OBJ hariç. Ayar noktaları: GeometryInstance3D üzerindeki `lod_bias` (1.0'dan büyük → geçişler geç, kalite yüksek, başarım düşük; küçük → tersi) ve proje ayarı `Rendering > Mesh LOD > LOD Change > Threshold Pixels`, varsayılan 1 piksel, belge "tuned to look *perceptually* lossless" diyor. Bizde ikisi de hiç dokunulmamış. Mobilde 1 piksel eşiği muhafazakâr; 2-4 piksele çıkarmak gözle görülmeyen kayıpla üçgen sayısını düşürür. BÜTÜNLÜK BAĞI: `lod_bias` oyundan oyuna farklı olursa aynı Kenney varlığı bibo-bash'te ve bibo-dash'te farklı mesafede basitleşir — aynı binanın iki oyunda farklı silüeti olur. Tek değer, sekiz oyun.


- **Eşik:** `rendering/mesh_lod/lod_change/threshold_pixels` = 2.0, 4/4 3B oyunda aynı. `lod_bias` elle hiçbir yerde ayarlanmayacak (varsayılan 1.0) — istisna gerekiyorsa gerekçesi yazılacak. Kazanç ölçümü: profilleyicide "Primitives" sayacı, hedef ≥ %15 düşüş, görsel fark eşiği: 1080p karede piksel başına ortalama fark ≤ 2/255.

- **Bizde:** `generate_lods=true` (iyi), `threshold_pixels` 8/8 projede ayarlanmamış, `lod_bias` 0 kullanım. `lod_util.gd` kendi mesafe tabanlı görünürlük sistemini kuruyor (ve fade_mode'u Forward+ moduna ayarlıyor — bkz. 2. bulgu), yani motorun kendi mesh LOD'u ile elle yazılmış LOD sistemi YAN YANA çalışıyor; hangisinin ne yaptığı belgelenmemiş.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html>


#### [dusuk · saatler] Godot 4.6'nın glow kırılma değişikliği bizim DÖRT 3B oyunumuzu ETKİLEMEZ — yanlış alarmı şimdiden kapat

4.6 dev 2 duyurusu (GH-110671, Allen Pestaluky): "The first change was to blend glow before tonemapping for all rendering methods and blend modes (except soft light)" ve "The second change was adjusting the default blend mode from soft light to screen for all renderers". Duyuru açıkça şunu da yazıyor: bu davranış Compatibility'de ZATEN böyleydi ("While this was always the case in the Compatibility renderer, the functionality has been expanded"), ve varsayılan screen harmanı da Compatibility'de zaten vardı. Duyuru "This change technically breaks compatibility" ve "the previous behavior cannot be restored by simply adjusting settings" diyor — ama bu uyarı Forward+/Mobile projeleri içindir. Biz 8/8 Compatibility olduğumuz için 4.6'ya geçerken glow görünümümüz DEĞİŞMEZ. Bunu yazıya geçirmek, sonraki oturumda birinin "4.6 glow'u bozdu" diye saatlerce aramasını engeller. Tersine: ileride Mobile işleyicisine geçersek bu değişiklik görünümü değiştirir ve geri alınamaz — geçiş kararının maliyetine eklenmeli.


- **Eşik:** Compatibility'de beklenen görsel fark: 0. Doğrulama: 4.5 ve 4.6 ile aynı sahneden alınan karelerde piksel başına ortalama fark ≤ 1/255. Mobile'a geçiş senaryosunda bu kalem "glow yeniden derecelendirmesi: 1 gün" olarak bütçelensin.

- **Bizde:** Belgelenmemiş. Depoda 4.6 glow değişikliğine dair hiçbir not yok; bibo-bash'in 4 bölgelik glow tablosu yeniden ayarlanırsa gereksiz iş olur.

- **Kaynak:** <https://godotengine.org/article/dev-snapshot-godot-4-6-dev-2/>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Godot resmî 33×33×33 renk düzeltme LUT](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html) | Godot belgeleri CC BY 3.0 (metin)  | atif_ile | Nötr 33×33×33 LUT şeridi (1089×33 piksel). Texture3D'ye çevrilip horizontal slices=33 girilince değişiklik yapmaz; üzeri | Nötr/teknik — stil taşımaz, bizim paletimizi taşır | 8 oyunun hepsi (tek dosya) |
| [antzGames / Godot-Compatibility-Decal-](https://github.com/antzGames/Godot-Compatibility-Decal-Node) | MIT | evet | `DecalCompatibility` (MeshInstance3D tabanlı) ve `DecalInstanceCompatibility` (MultiMeshInstance3D tabanlı) düğümleri. G | Araç/eklenti — görsel stil taşımaz | bibo-bash, bibo-dash, bibo-market, bibo-tumble (bl |
| [godotshaders.com — Compatibility işley](https://godotshaders.com/shader/purps-compatibility-renderer-decal-shader/) | dogrulanamadi — site genelinde tek | dogrulanamadi | Compatibility işleyicisi için Forward+ Decal benzeri projeksiyon shader'ı. Yazarın kendi notu: blob gölge için en uygun  | Araç/referans | 4 3B oyun (referans olarak) |
| [Godot 4.6 dev 2 duyurusu — glow harman](https://godotengine.org/article/dev-snapshot-godot-4-6-dev-2/) | Godot sitesi içeriği — bilgi kayna | evet | Glow'un tonemap öncesi harmanlanmaya geçmesi ve varsayılan blend modunun screen olması. Compatibility'nin ZATEN böyle ol | Bilgi | bibo-bash, bibo-dash, bibo-market, bibo-tumble |
| [godotengine/godot#82419 — gl_compatibi](https://github.com/godotengine/godot/issues/82419) | Bilgi kaynağı | evet | 4.1.1 regresyonu, Samsung A22 / SM-T220 Android 13'te doğrulandı, bazı eski cihazlarda çöküyordu. Geçici çözüm: shader ö | Bilgi | bibo-bash, bibo-dash, bibo-market, bibo-tumble (Sk |

### Bütünlük kuralları (denetlenebilir)

- TEK İŞLEYİCİ KURALI: 8/8 proje aynı `renderer/rendering_method` değerini taşıyacak. Kapı: `md5` of `grep -h 'rendering_method' games/*/project.godot | sort -u` tek satır dönmeli. Bugün geçiyor (hepsi gl_compatibility) ama yazılı kural yok — değişirse kimse fark etmez.
- YASAK ÖZELLİK LİSTESİ: Compatibility'de çalışmayan 26 özellik docs/STUDYO_STANDARDI.md'ye yazılacak ve statik kapı olacak. `grep -rn 'VISIBILITY_RANGE_FADE_SELF|FADE_DEPENDENCIES|ssil_enabled|sdfgi_enabled|ssr_enabled|dof_blur|volumetric_fog|glow_blend_mode|glow_levels|glow_strength|glow_map|msaa_2d|screen_space_aa|use_taa|use_debanding|Decal\b|CompositorEffect|hdr_2d' games/ --include='*.gd' --include='*.godot'` → 0 satır. Bugün 4 ihlal var (3× fade_self, 1× msaa_2d).
- TEK LUT KURALI: `umuty_master_lut.png` 8/8 oyunda aynı dosya (md5 eşit) ve 8/8 oyunda aynı `umuty_grade.gdshader` ile uygulanacak. Kabul: sekiz oyunda render edilen 24-yamalı test kartında ΔE2000 ortalaması ≤ 2.0, maksimum ≤ 4.0.
- GLOBAL UNIFORM KURALI: renk/ton/zaman kararı veren her shader parametresi `global uniform` olacak; shader dosyasının içinde sabit renk YAZILMAYACAK. Kapı: `.gdshader` dosyalarında `vec3(`/`vec4(` ile başlayan sabit renk varsayılanı sayısı ≤ 3 (yalnız teknik sabitler). 8/8 `project.godot`'un `[shader_globals]` bloğu md5-eşit.
- SIFIR YEREL TEMA KURALI: `add_theme_*` + `theme_override` toplam çağrı sayısı ≤ 40 (bugün 737). `gui/theme/custom` 8/8 projede dolu ve aynı `umuty.theme`'i gösteriyor. Her yeni UI öğesi `theme_type_variation` kullanacak; yerel override eklemek için kod yorumunda gerekçe zorunlu.
- KAYNAK ZORUNLULUĞU: palet, ivmelenme eğrisi, gradyan, ses havuzu ve tema SABİT KODLANMAYACAK — `.tres` olacak. Kapı: `find games -name '*.tres' | wc -l` ≥ 5 ve paylaşılan her `.tres`'in 8 kopyası md5-eşit (bugün 0 .tres).
- PAYLAŞILAN DOSYA BÜTÜNLÜĞÜ: `shared/godot/umuty_engine/` altındaki her dosyanın 8 projedeki karşılığı md5-eşit olacak — .uid dahil. Tolerans 0. Bugün 24-36 dosya ıraksamış ve bunu ölçen hiçbir kapı yok.
- DOKU İÇE AKTARMA KURALI: 3B yüzeye giden doku → `compress/mode=2` + `mipmaps/generate=true`, istisnasız. UI/ikon → `compress/mode=0` + mipmap kapalı. Doku kenarı ≤ 2048. Kapı: 3B varlık dizinlerinde `grep -L 'compress/mode=2'` boş dönmeli (bugün 309/309 ihlal).
- İÇE AKTARMA TAZELİĞİ: kaynağı veya .import'u değiştiren her iş, 8 projede `godot --headless --import` koşmadan ve `.godot/imported/` değişimini doğrulamadan BİTMİŞ sayılmaz (MEMORY: bir ses işi tamamen bu yüzden kaybolmuştu).
- GLOW VE SİS BANDI: `glow_intensity` maks/min oranı ≤ 1.8, `glow_bloom` oranı ≤ 2.0, `adjustment_saturation` oranı ≤ 1.15, `fog_density` oranı ≤ 1.5 — oyun İÇİ ve oyunlar ARASI. Bugün bibo-bash tek başına 5.0 / 10.0 / 1.11 oranlarında.
- TEMAS KURALI: zemine değen her hareketli nesnede blob gölge; SSAO 4/4 3B oyunda aynı radius/intensity ile açık. Kabul: temas çizgisinde parlaklık düşüşü ≥ %18. Bugün 0 blob, 0 SSAO.
- DRAW CALL BÜTÇESİ: oyun başına benzersiz `ShaderMaterial` örneği ≤ 6; örnek sayısı ≥ 20 olan her mesh MultiMesh'e taşınacak. Profilleyici "Draw calls" sayacı her oyun için sabit bir üst sınıra bağlanacak (önce taban ölçülecek, bugün ölçülmemiş).
- CİHAZDA İKİ AÇILIŞ TESTİ: gl_compatibility + Android + Skeleton3D + GPUParticles3D kesişimi (GH-82419 geçmişi) nedeniyle her 3B oyun gerçek cihazda İKİ KEZ açılıp rigged karakter ve parçacıkların ikinci açılışta da göründüğü doğrulanacak. Bugün böyle bir test yok.

### Önerilen sıra

1. 1. İŞLEYİCİ KARARINI YAZ VE ÖLÜ YOLLARI TEMİZLE (saatler). docs/STUDYO_STANDARDI.md'ye "gl_compatibility — 26 yasak özellik" bölümü ekle. 3 `VISIBILITY_RANGE_FADE_SELF` atamasını ve `card-royale` `msaa_2d=1` ayarını kaldır. Yasak listesini `tools/qa/` altında statik grep kapısına bağla. En ucuz, en yüksek getirili iş: bundan sonraki her ajanın aynı tuzağa düşmesini engeller.
2. 2. TABAN ÖLÇÜMÜ AL (saatler). 8 oyunda açılış sahnesi için draw call, primitive, kare süresi, VRAM sayılarını kaydet. Bu yapılmadan sonraki hiçbir "%X kazanç" iddiası doğrulanamaz; MEMORY'deki "✓ ama sıfır şey ölçüldü" tuzağının tam yeri burası.
3. 3. SSAO AÇ + BLOB GÖLGE EKLE (günler). 4 3B oyunda aynı `ssao_radius=0.6`, `ssao_intensity=1.4`. Tek `umuty_blob.gdshader` + yüksekliğe bağlı yarıçap/alfa, hareketli aktörlerin %100'ünde. "Temas yok" teşhisinin doğrudan karşılığı ve Compatibility'de mevcut en ucuz iki kaldıraç.
4. 4. TEK LUT + TEK POST-PROCESS GEÇİŞİ (günler). `CanvasLayer(128)` + `ColorRect` + `umuty_grade.gdshader` + `umuty_master_lut.png` (33³). 8/8 oyuna aynı dosyalar. 3B/2B ayrımını kaldıran tek mekanizma; ΔE2000 ≤ 2.0 kapısıyla doğrula. Environment yolu yerine bunu seç — CompositorEffect Compatibility'de yok ama tam-ekran dörtgen var.
5. 5. GLOW/SİS/DOYGUNLUK BANTLARINI DARALT (saatler). bibo-bash'in 4 bölgelik 5× glow / 10× bloom farkını banda sok (oran ≤ 1.8 / ≤ 2.0). 2B tarafta `glow_pad`'i piksel sabitinden ekran yüksekliği yüzdesine çevir. 4. maddeden hemen sonra, çünkü LUT altındaki değerler önce oturmalı.
6. 6. GLOBAL UNIFORM KATMANINI KUR (günler). 6 global (`umuty_shadow_tint`, `umuty_rim_color`, `umuty_sky_color`, `umuty_ground_color`, `umuty_toon_steps`, `umuty_time_of_day`) 8/8 `project.godot`'ta aynı; `stylized_surface.gdshader` ve 2B shader'lar bunlardan beslensin. `stylize.gd` PRESETS Dictionary'si `.tres`'e taşınsın. Bu adım 7, 8 ve 9'un önkoşulu.
7. 7. MALZEME MİMARİSİNİ DÜZELT (günler). `next_pass` yoluna geç — StandardMaterial3D yerinde kalsın. Malzeme tipi sorgularını tek `umuty_material.gd` yardımcısına topla. Ön ayar başına TEK ShaderMaterial + `instance uniform` ile nesne farkları (≤ 6 benzersiz malzeme/oyun). `surface_kit`'in normal haritalarının ekrana ulaştığını ölç (bugün 0).
8. 8. 415 MATERIAL_OVERRIDE ÇAĞRISINI TARA (günler). MEMORY'deki "desen taraması" kuralını uygula: aynı nesneye hem override hem surface_override yazan her yolu bul ve kapat. Çalışma zamanı denetim testi yaz.
9. 9. DOKU İÇE AKTARMAYI TOPLU DÜZELT (günler). `tools/pipeline/import_defaults.py`: 3B dokular → VRAM Compressed + mipmap; UI → Lossless + mipmapsiz. `[importer_defaults]` 8/8 projeye yaz. Ardından `godot --headless --import` ve `.godot/imported/` değişim doğrulaması ZORUNLU (bayat içe aktarma dersi). Beklenen VRAM kazancı 4:1.
10. 10. MULTIMESH + MESH LOD EŞİKLERİ (günler). Örnek sayısı ≥ 20 olan mesh'leri MultiMesh'e taşı (önce gölge çizdiren unshaded yüzeyler — MEMORY'deki okunurluk dersi). `threshold_pixels=2.0` 4/4 3B oyunda. 2. maddedeki taban sayılarla karşılaştır.
11. 11. THEME KAYNAĞINA GEÇ (haftalar). Tek `umuty.theme` + ≥10 tip varyasyonu; 737 yerel override'ı ≤ 40'a indir; `gui/theme/custom` 8/8 projede dolu. En büyük iş kalemi ama UI bütünlüğünün tek gerçek çözümü — ve `ui_kit.gd`'nin 732 satırlık kod taklidini ortadan kaldırır.
12. 12. MOTORU TEK KAYNAĞA TAŞI (haftalar). `shared/godot/umuty_engine/` + 8 projeye submodule/symlink; .uid'ler tek kaynaktan. md5-eşitlik kapısı ekle. 11 ile birlikte "her parça bağımsız" teşhisinin yapısal kökünü kapatır.
13. 13. LIGHTMAPGI PİŞİRMESİ (haftalar). Statik geometriyi masaüstünde Forward+ ile pişir, mobilde Compatibility ile çiz ("Rendering only" — pişirme RenderingDevice ister). Compatibility'de dolaylı aydınlatma elde etmenin TEK yolu; kapsama ≥ %60, texel 0.2.
14. 14. CİHAZDA İKİ AÇILIŞ TESTİ + OCCLUSION ÖLÇÜMÜ (günler). GH-82419 kesişimini (Skeleton3D + GPUParticles + gl_compatibility + Android) gerçek cihazda doğrula. Occlusion culling'i bibo-bash ve bibo-market'te ölç; kazanç < 1.5 ms ise KURMA ve bunu yaz — kurulmayan şeyin gerekçesi de belgeye girer.

---

## İÇERİK MİKTARI VE DERİNLİĞİ — rakip ne kadar içerik taşıyor, biz ne kadar

Ham sayı olarak içerik açığımız sanıldığı kadar büyük değil: bibo-bash 1600 görev, bibo-tumble 320 parkur, bibo-market 240 ürün, card-royale 56 oyun taşıyor. Asıl açık EKSEN SAYISINDA: bibo-bash'in 1600 görevi yalnız 6 görev tipine, bibo-market'in 240 ürünü 24 zincirin HEPSİ tam 10 kademe olacak şekilde, bibo-tumble'ın "32 dünyası" 8 tema × 4 gün vaktine dağılıyor. Playrix yumuşak açılışta 300 seviyeye 16 ayrı mekanik koymuştu (18,8 seviye/mekanik); bizde bibo-bash 267 görev/tip ile bu oranın 14 katı tekrarda. İkinci ve daha büyük açık canlı içerik: ortalama mobil oyun ayda 89 live-ops etkinliği koşarken bizim SEKİZ oyunumuzda sezon/etkinlik sistemi SIFIR, üstelik tüm içerik JSON olarak res:// içine gömülü — tek bir içerik değişikliği için mağaza güncellemesi şart. Üçüncüsü: 2.434 glb 14 ayrı CC0 paketten geliyor ama paylaşılan .tres kaynak dosyası sayısı sıfır; sahibinin "her biri bağımsız" teşhisinin ölçülebilir karşılığı budur. İçerik eklemek değil, eklenen her birimi aynı kütüphaneden türetmek gerekiyor.


### Bulgular


#### [kritik · haftalar] Rakip tek aylık güncellemeye 32 kozmetik + 1 yeni mekanik + 8 etkinlik sığdırıyor; bizde etkinlik sistemi sıfır

Stumble Guys 0.102.0 (02.09.2026) sürüm notu tek seferde şunları ekliyor: 16 Stumbler (karakter derisi), 4 zafer animasyonu, 6 ayak izi, 6 emote = 32 kozmetik; 1 yeni YETENEK (Bumper Field — fizik nesnelerini iten gerçek bir mekanik, kozmetik değil); 8 ayrı tarihli etkinlik (Ability Showcase 3-7 Eyl, Lava Land Elimination 3-10 Eyl, Wacky Race Speedrun Leaderboard 10-17 Eyl, Volcano Block Dash 10-14 Eyl, September Crown Tournament 17-24 Eyl, Double Rewards 18-21 Eyl, Little Nightmares işbirliği 17-24 Eyl, Back to School para birimi etkinliği 24 Eyl-1 Eki); 2 üst üste binen sezon (Ranked Season 26: 3 Eyl-1 Eki = 28 gün; Clubs Season 15: 17 Eyl-15 Eki = 28 gün, kaydırılmış başlangıç); ve rütbe bandına göre DEĞİŞEN harita rotasyonu (Wood/Bronze 5 harita, Gold 4 harita, Master/Champion yalnız 4 Legendary harita). Yani aynı oyun, oyuncunun rütbesine göre farklı içerik gösteriyor. Bizim 8 oyunumuzda grep ile taranan sezon/etkinlik/battle-pass anahtar kelimeleri: aurora-2048 0, bibo-bash 0, bibo-dash 0, bibo-market 0, bibo-tumble 0, card-royale 0, night-hunt 0, okey-classic 0 dosya.


- **Eşik:** Ayda en az 1 sezon (28 gün) + aynı anda aktif en az 3 zamanlı etkinlik + sürüm başına en az 12 kozmetik. Şu an 8 oyunda da 0 sezon, 0 zamanlı etkinlik.

- **Bizde:** Sekiz oyunun hiçbirinde sezon, etkinlik takvimi veya zamanlı içerik yok. bibo-bash'te 104 kostüm var ama hepsi stil puanıyla açılıyor — zaman ekseni yok, dolayısıyla 'şimdi gir' sebebi yok.

- **Kaynak:** <https://www.stumbleguys.com/news/update102>


#### [kritik · gunler] Subway Surfers 2026'da 14 güncelleme, tam 21 günlük sabit ritim, 690 ayrı içerik olayı

Fandom'un 2026 zaman çizelgesi her World Tour sürümünün başlangıç ve bitiş tarihini veriyor: Hollywood 5 Oca-25 Oca, Winter Xtreme 26 Oca-15 Şub, London 16 Şub-8 Mar, Rome 9 Mar-29 Mar, Ireland 30 Mar-19 Nis, Tokyo 20 Nis-10 May, Copenhagen 11 May-31 May, Bali 1 Haz-21 Haz, Sydney 22 Haz-12 Tem, Paris 13 Tem-2 Ağu, Fantasy Fest 3 Ağu-23 Ağu, Cosmic Crossroads 24 Ağu-13 Eyl, Buenos Aires 14 Eyl-4 Eki, Transylvania 5 Eki-1 Kas. Araları TAM 21 gün — tek istisna son sürüm (28 gün). Aynı sayfadaki madde işaretli içerik satırları sayıldığında 2026'nın on ayında 690 ayrı yayın/yeniden-yayın olayı var; sürüm açılış günü başına ortalama 41 kalem (en düşük 34, en yüksek 46). Bu kalemlerin çoğu YENİ varlık değil, var olan karakter/board'un yeniden fiyatlandırılarak sahneye sürülmesi — yani içerik hacmi kadar İÇERİK DÖNDÜRME de ölçülebilir bir sistem.


- **Eşik:** İçerik penceresi 21 gün (±0 gün sapma), pencere başına en az 30 içerik kalemi — bunun en az 24'ü mevcut varlığın yeniden sahnelenmesi olabilir, yalnız 6'sı yeni üretim.

- **Bizde:** Hiçbir oyunda zaman penceresi kavramı yok. bibo-dash'in 24 karakteri ve 24 bineği ilk günden listede duruyor; döndürme, yeniden fiyatlandırma, sınırlı süre yok.

- **Kaynak:** <https://subwaysurf.fandom.com/wiki/2026>


#### [kritik · haftalar] Pazar ortalaması ayda 89 live-ops etkinliği; tür lideri 100'e çıkmış — bizim ölçümümüz 0

AppMagic LiveOps Report 2025 (Aralık 2024-Kasım 2025, ABD Android, ödeme yapmayan kullanıcılar): oyun başına aylık ortalama live-ops etkinliği yıl içinde 73'ten 89'a çıktı; Ekim'de 91 ile zirve yaptı. Yeni etkinlik LANSMANI ayrı ölçülüyor: proje başına ayda 0,8-0,9 yeni etkinlik. Yani 89'un büyük kısmı tekrar eden şablonlar, yalnız ~1'i yeni tasarım. Hybridcasual oyunlar ortalama 64 etkinlikle en altta; casual etkinlik yoğunluğu %15, hybridcasual %19 arttı. Merge-2 türünden Gossip Harbor 2025 3. çeyrekte ayda ~100 etkinliğe çıktı ve 770 milyon dolar geliri aştı; AppMagic bu tırmanışı 'aydan 20 etkinlikten 100 etkinliğe' diye adlandırıyor.


- **Eşik:** Ayda 64 etkinlik örneği (hybridcasual tabanı). Bunun yalnız 1'i yeni tasarım olacak, 63'ü 5-8 şablonun tekrarı. Bizde şu an ayda 0.

- **Bizde:** Etkinlik motoru yok. Günlük ödül benzeri kod 8 oyunda da 1-4 dosyada geçiyor ama takvime bağlı tekrar eden etkinlik şablonu hiçbirinde yok.

- **Kaynak:** <https://mobidictum.com/appmagic-liveops-report-2025/>


#### [kritik · haftalar] Playrix oranı: 300 seviyeye 16 mekanik (18,8 seviye/mekanik) — bizde bibo-bash 267 görev/tip, 14 kat daha tekrarlı

Playrix baş oyun tasarımcısı Aleksandr Shilyaev'in anlattığı rakamlar: Gardenscapes yumuşak açılışında (2016) 300 seviye ve 16 mekanik vardı; altı ay sonra 1.300 seviye ve 29 mekanik. Yani içerik 4,3 katına çıkarken mekanik 1,8 katına çıkmış — ama hiçbir noktada oran 45 seviye/mekaniği geçmemiş. Her güncelleme bir veya iki yeni mekanik ekliyor. Depomuzun ölçümü: bibo-bash/data/content/campaign_missions.json 80 arena × 20 görev = 1600 görev taşıyor, ama mission_type dağılımı yalnız 6 değer: destruction 394, combo 314, brawl 314, boss 246, escape 166, survive 166. Ortalama 267 görev/tip. bibo-tumble 320 parkur / 8 düşme türü = 40 parkur/tür (Playrix bandına yakın, tek sağlıklı oranımız). bibo-dash 560 desen / 8 bölge = 70 desen/bölge. bibo-market 240 ürün / 3 jeneratör mekaniği (sandık, saksı, fırın) = 80 ürün/mekanik.


- **Eşik:** İçerik birimi / mekanik oranı ≤ 45. bibo-bash şu an 267 — 1600 görevi korumak için mission_type sayısı 6'dan en az 36'ya çıkmalı, ya da görev sayısı 270'e inmeli.

- **Bizde:** bibo-bash 267:1 (hedefin 6 katı kötü), bibo-market 80:1, bibo-dash 70:1, bibo-tumble 40:1 (geçer). Yani en büyük içerik yığınımız aynı zamanda en tekrarlı olanı.

- **Kaynak:** <https://gameworldobserver.com/2019/09/27/playrix-levels-elements-match-3>


#### [kritik · gunler] Playrix bütünlüğü bir ANA UYUMLULUK BELGESİ ile denetliyor: 'Ivy ve Honey asla birlikte çıkmaz'

Aynı röportaj, sahibinin teşhis ettiği 'her şey birbirinden bağımsız' sorununun stüdyo çözümünü somut olarak veriyor. Playrix'in kuralları: (1) seviye tasarımcıları her seviyenin konumunu, zorluğunu, hedeflerini ve ELEMENT SAYISINI belirleyen bir ana belgeden çalışıyor; (2) bir seviyede EN FAZLA 3-4 element bulunur ('There should be no more than three or four elements per level'), istisna nadir; (3) hangi elementin hangisiyle yan yana gelemeyeceği ayrı bir ANA KOMBİNASYON BELGESİNDE tutuluyor — örnek olarak Ivy ile Honey'nin asla birlikte görünmediği veriliyor; (4) yeni bir element tasarlanırken beşinci aşama görsel: elementin bahçe/gerçek dünya bağlamında kalması ve RENK, ÖLÇEK, DETAY düzeyinin mevcut elementlere karşı denetlenmesi zorunlu; (5) her seviyenin bir merkezi fikri olmak zorunda; (6) her seviye booster'sız bitirilebilir olmalı. Depomuzda bu belgenin karşılığı sıfır: find ile taranan .tres kaynak dosyası 0, .theme dosyası 0. Yani paylaşılan palet, malzeme veya animasyon kütüphanesi yok — 2.434 glb ve tüm renk değerleri kodun içinde dağınık.


- **Eşik:** Oyun başına 1 uyumluluk matrisi dosyası + eşzamanlı ekranda en fazla 4 element ailesi. Yeni varlık kabul kapısı: renk/ölçek/detay üçlüsü mevcut kütüphaneye karşı denetlenmeden içeri alınmaz. Şu an 0 matris, 0 .tres.

- **Bizde:** 8 oyunda 0 .tres, 0 .theme. bibo-bash'te 64 prop ailesi ve 48 NPC arketipi var ama hangisinin hangisiyle aynı arenada bulunamayacağını söyleyen tek bir kural dosyası yok — arenas.json prop_mix alanı serbestçe karıştırıyor.

- **Kaynak:** <https://gameworldobserver.com/2019/09/27/playrix-levels-elements-match-3>


#### [kritik · haftalar] Tüm içerik res:// içine gömülü — bir rakam değiştirmek için mağaza güncellemesi gerekiyor

Depo taraması: 8 oyunda da içerik JSON'ları res://data/content/ altında paketin içinde; HTTPRequest/HTTPClient/remote_config/indirilebilir içerik yolu yalnız Godot'un kendi android/build test dosyalarında ve bibo-dash'in proc_tex.gd'sinde geçiyor — gerçek bir uzak yapılandırma yolu yok. Oysa live-ops tasarım kılavuzları içeriğin 'mümkün olduğunca bulutta' tutulmasını ve istemci güncellemesi gerektirmeden değiştirilebilmesini temel şart sayıyor; 2025'te stüdyolar ödül merdiveni, süreli görev, sezonluk ilerleme gibi YENİDEN KULLANILABİLİR BİLEŞENLERE kaydı ve çok başlıklı ekipler bunu ölçekte tutarlılığın şartı olarak gördü. Subway Surfers'ın 21 günlük ritmi mağaza güncellemesiyle yürütülemez; 2026'daki 690 içerik olayının ezici çoğunluğu sunucu tarafı yapılandırma.


- **Eşik:** Etkinlik takvimi, fiyat, ödül ve açılış tarihleri istemci güncellemesi olmadan değiştirilebilir olmalı. Hedef: içerik değişiklik gecikmesi ≤24 saat (şu an mağaza inceleme süresi kadar: 1-7 gün).

- **Bizde:** Sıfır uzaktan yapılandırma. Bir kostüm fiyatını değiştirmek bile yeni APK/IPA gerektiriyor. Bu, yukarıdaki tüm etkinlik/sezon önerilerini pratikte imkânsız kılan altyapı eksiği.

- **Kaynak:** <https://www.pocketgamer.biz/live-ops-in-2026-what-2025-revealed-and-how-studios-should-prepare/>


#### [kritik · haftalar] İçerik üretim maliyeti: prop 100-800$, rigli karakter 1.000-6.000$ — bizim 2.434 glb'nin para karşılığı 250.000$+ ama bütünlük bedeli ödenmedi

Dış kaynak fiyat kılavuzları: basit prop/düşük poligon varlık 100-800$, temel karakter 1.000-2.500$ (Rocketbrush 2025); başka bir kılavuzda prop 500-2.500$, karakter 1.000-6.000$, ortam 1.500-12.000$ (Pixune 2026); stüdyo konumuna göre oyun-hazır basit prop Kuzey Afrika'da 200-400$, Doğu Avrupa'da 350-700$, Batı ajanslarında 600-1.200$; tam rigli karakter sırasıyla 3.000-6.000$, 5.000-10.000$, 8.000-20.000$. Kısa animasyon klibi ayrı: 200-1.000$. Bizim 4 adet 3B oyunumuzda 2.434 glb var (bibo-bash 881, bibo-dash 642, bibo-tumble 568, bibo-market 343) ve md5 ile benzersiz içerik 2.405 — yani neredeyse hepsi farklı dosya. En düşük bantla (200$/prop) bu 480.000$'lık bir varlık kütüphanesi. CC0 olduğu için bedava alındı; ama fiyatın içinde ödenmeyen kısım TUTARLILIK: 14 ayrı paket, 14 ayrı sanat yönetmeni kararı. Stüdyoların bunu çözme yolu, onaylı kaynak varlıklardan kit-bashing ve PAYLAŞILAN MALZEME KÜTÜPHANELERİ — bizde .tres sayısı 0.


- **Eşik:** Paylaşılan malzeme kütüphanesi: oyun başına ≤12 ana malzeme (.tres), her glb bu 12'den birine bağlanır. Şu an 0 .tres, 2.434 glb kendi gömülü malzemesiyle geliyor.

- **Bizde:** 2.434 glb, 14 CC0 paketi, 0 paylaşılan malzeme kaynağı. Varlık sayısı rakip bandında ama sanat yönü 14 parçaya bölünmüş.

- **Kaynak:** <https://rocketbrush.com/blog/game-art-outsourcing-prices-complete-pricing-breakdown>


#### [kritik · saatler] BİZİM 8 OYUNUN İÇERİK SAATİ TABLOSU — ölçülen birimden türetilmiş tahmin

Depodan sayılan birimler ve makul oturum süreleriyle ilk-geçiş içerik tahmini (tahminler işaretli, ölçülmüş sayılar ham):

• bibo-tumble — ÖLÇÜLEN: 320 parkur, 32 dünya kaydı (8 benzersiz mekân), 8 düşme türü; parkur başına altın süre medyan 14 sn, gümüş 19 sn. TAHMİN: deneme+tekrar ile parkur başına ~60 sn → ~5,3 saat ilk geçiş. RAKİP: Stumble Guys 60+ harita (Xbox metni), 298 skin sayfası, 26. sıralı sezon, aylık 32 kozmetik → tüketilemez.
• bibo-bash — ÖLÇÜLEN: 80 arena, 1600 görev, 6 görev tipi, 48 patron, 104 kostüm, 48 NPC arketipi, 64 prop ailesi. Görev süre sınırı 120 sn. TAHMİN: ~40 saat ham, ama 267 görev/tip tekrarıyla algılanan içerik çok daha az. RAKİP: tür karşılığı taraması depoda yarım (RAKIP_TARAMASI.md 'yıkım' bölümü dürüst sınır notu taşıyor).
• bibo-dash — ÖLÇÜLEN: 560 desen, 227 engel, 24 karakter, 24 binek, 12 güç, 8 bölge. TAHMİN: 2 dakikalık koşuda ~30 desen görülür → ~19 koşuda desen havuzu tükenir ≈ 40 dakika benzersiz desen maruziyeti. RAKİP: Subway Surfers 330 karakter / 360 board sayfası, 2026'da 690 içerik olayı, 21 günlük sabit ritim.
• bibo-market — ÖLÇÜLEN: 24 zincir × 10 kademe = 240 ürün, 40 jeneratör (3 mekanik), 8 bölge, 160 hikâye düğümü, 12 görev, 24 ses. TAHMİN: ~8-12 saat. RAKİP: Merge Mansion tek alanda 255 göreve kadar, dış alanlar için ~1 yıl; Merge Dragons 595 nesne / 265 ejderha / 343 etkinlik; Gossip Harbor ekmek zinciri 15 kademe / 16.000 L1 eşya, ayda ~100 etkinlik.
• night-hunt — ÖLÇÜLEN: 8 harita, 24 dalga tipi, 24 düşman, 24 silah (8×3), 24 yetenek. TAHMİN: ~3-4 saat. RAKİP: Dead Trigger 2 5 kampanya / 10 bölge / 33 savaş alanı (kısmen doğrulanamadı).
• okey-classic — ÖLÇÜLEN: 16 varyant, 8 masa, 24 bot. Tur bazlı, teorik olarak sınırsız ama meta yok. RAKİP: 101 Okey Plus 6 giriş yolu + turnuva + etkinlik mini-oyunları + 28 dil (depodaki RAKIP_TARAMASI.md'den).
• card-royale — ÖLÇÜLEN: 56 oyun klasörü, 120 kart arkası. TAHMİN: ~15-25 saat. RAKİP: Solitaire Grand Harvest 18.000-20.000 seviye tahmini (doğrulanamadı), haftalık yeni seviye.
• aurora-2048 — ÖLÇÜLEN: 8 mod, 0 tema dosyası. TAHMİN: ~2-3 saat. RAKİP: 5-6 mod / 7 tahta boyu / 14-25 tema.

ÖZET: ham saat olarak bibo-bash ve card-royale rakip bandına yakın; bibo-dash, aurora-2048 ve night-hunt açık ara geride; bibo-market ve bibo-tumble ortada. Ama SEKİZİNDE DE eksik olan aynı şey: içeriği zamana yayan pencere (sezon/etkinlik) ve içeriği birbirine bağlayan meta.


- **Eşik:** Oyun başına hedef: ilk-geçiş içerik ≥8 saat VE içerik/mekanik oranı ≤45 VE en az 1 adet 28 günlük sezon penceresi. Şu an sekiz oyundan 2'si saat eşiğini, 1'i oran eşiğini, 0'ı pencere eşiğini geçiyor.

- **Bizde:** Yukarıdaki tabloda oyun oyun verildi. Hiçbir oyunda 'kaç saatlik içerik var' sorusu daha önce ölçülmemişti; bu tablo ilk ölçüm.

- **Kaynak:** <https://subwaysurf.fandom.com/wiki/2026>


#### [kritik · haftalar] Live-ops içeriğinin %99'u yeni tasarım değil ŞABLON TEKRARI — yeni etkinlik lansmanı ayda yalnız 0,8-0,9

AppMagic'in ayrıştırması bizim için en rahatlatıcı ve en yönlendirici veri: oyun başına ayda 89 etkinlik koşuyor ama YENİ etkinlik lansmanı ayda yalnız 0,8-0,9 (zirve Mart-Nisan). Yani 89 etkinliğin ~88'i önceden yazılmış 5-10 şablonun yeniden zamanlanması. Hybridcasual tarafında şablon dağılımı bile ölçülmüş: 'Core Duplicates' etkinliklerin %72'sinde, 'Race' %63'ünde görünüyor; Lava Quest baskın rekabet biçimi. Ko-op kullanımı Ocak 2025'e göre %16, Aralık 2024'e göre %36 artmış. Casual etkinliklerin ~%70'i ödeme yapan ve çekirdek oyunculara hedefleniyor. 2026 sektör değerlendirmesi aynı yönü doğruluyor: 2025 'şablon-güdümlü operasyona belirgin kayış' yılı oldu ve çok başlıklı ekipler şablonları ölçekte TUTARLILIĞIN şartı saydı. Bu, sahibinin bütünlük teşhisiyle doğrudan örtüşüyor: şablon hem üretim maliyetini hem de tutarsızlığı aynı anda düşürüyor.


- **Eşik:** Etkinlik şablonu sayısı: 6 (örn. yarış/sıralama, kopya-toplama, süreli meydan okuma, çift ödül, işbirliği turnuvası, sınırlı para birimi). Bu 6 şablonun tekrarıyla ayda 60+ etkinlik örneği üretilebilir. Yeni şablon üretim hızı: ayda 1'i geçmesin.

- **Bizde:** 0 şablon. Her yeni içerik fikri şu an sıfırdan kod yazmayı gerektiriyor — bu yüzden 8 oyunda da hiç etkinlik yapılmadı.

- **Kaynak:** <https://mobidictum.com/appmagic-liveops-report-2025/>


#### [yuksek · gunler] Subway Surfers tek sürümde 32 karakter + 22 board'u AYNI ANDA aktif tutuyor; katalog toplamı 330 karakter / 360 board

Transylvania 2026 sürüm kutusu o pencere boyunca erişilebilir olanları tek tek sayıyor: 32 karakter (Xoloko, Count Corvin, White Rabbit, Sean Snow, Mateo, Dan Under, Tutti, Zombie Jake, Mike, Dr. Flyman, Pumpkin Pete, Dummy, Manny, Scarlett, Olivia, Alma Brava, Bob The Blob, Thursday, Pins, Pink, Morgan, Cathy, Noel, King, Eddy, Soul, Wolf, Festive Tricky, Fantasma, Kedi, Ratak, Toaxx) ve 22 hoverboard. Aynı sayfa 8 eşzamanlı meydan okuma kabı listeliyor: Floor Is Lava, Plant Invasion, Marathon Challenge, Season Challenge, Special Challenge, Tag Time Attack, Mystery Hurdles, One Run Challenge. Fandom API categoryinfo ölçümü (16.10.2026): Category:Characters 330 sayfa + 39 altkategori, Category:Hoverboards 360 sayfa + 43 altkategori. Yani 14 yıllık birikim 330/360, ama oyuncuya her an gösterilen 32/22.


- **Eşik:** Aynı anda aktif kozmetik: 30-35 karakter sınıfı + 20-25 araç sınıfı. Aynı anda aktif meydan okuma kabı: 8. Bizde bibo-dash 24 karakter + 24 binek (yakın) ama 0 meydan okuma kabı.

- **Bizde:** bibo-dash 24 karakter + 24 binek + 12 güç taşıyor — bu sayı rakibin eşzamanlı aktif sayısına yakın. Eksik olan sayı değil, bu 24'ü dönüşümlü sahneleyen pencere ve 8 ayrı meydan okuma kabı.

- **Kaynak:** <https://subwaysurf.fandom.com/wiki/Subway_Surfers_World_Tour:_Transylvania_2026>


#### [yuksek · haftalar] Homescapes 21.100 seviye taşıyor ve haftada 50 yeni seviye ekliyor — içerik bir depo değil, bir hat

Homescapes wiki'sinin Levels sayfası (Eylül 2026 verisi): 'As of September 2026, there are over 21,000 levels. Currently, there are 21100 levels. Playrix releases up to fifty new levels every Thursday or Friday.' Yani haftada 50, yılda ~2.600 seviye. Aynı sayfa yapısal kuralları da veriyor: her seviyede en fazla 4 hedef; seviyeler yalnız bir kez geçilebilir (Olympus Cup veya one-shot seviyeler dışında tekrar oynanamaz); yeni elementler ESKİ seviyelere geri yedirilebiliyor ('Levels keep evolving, some new elements might be introduced in early levels for new players'). Bu son madde kritik: içerik hattı yalnız ileriye değil GERİYE de çalışıyor. Rusya'da seviyeler önce test edilip sonra diğer ülkelere açılıyor — yani bölgesel içerik testi standart.


- **Eşik:** Haftalık içerik akışı: en az 20 yeni birim/hafta (rakibin %40'ı). Eski içeriğe geri yedirme: her yeni mekanik, ilk 50 seviyenin en az 3'üne geriye dönük eklenir.

- **Bizde:** Hiçbir oyunda haftalık içerik hattı yok; içerik tek seferde yazıldı (JSON dosyalarının tarihleri 2026-08-28'de toplu). Geri yedirme mekanizması yok.

- **Kaynak:** <https://homescapes.fandom.com/wiki/Levels>


#### [yuksek · gunler] Gossip Harbor'ın zincirleri EŞİT UZUNLUKTA DEĞİL — bizim 24 zincirin HEPSİ tam 10 kademe

Deconstructor of Fun'ın Gossip Harbor analizi zincir asimetrisini sayılarla veriyor: ekmek zinciri 15 kademe ve en üst kademeyi üretmek için 16.000 adet 1. kademe eşya gerekiyor; patates zinciri 7 kademe ve en üst patates 64 adet 1. kademe eşya istiyor, ama %10'luk düşme şansı yüzünden pratikte ~640 enerji yakıyor. Sepet jeneratörü %90 ekmek / %10 patates veriyor. Her kademe maliyeti ikiye katlıyor ('a level seven item is twice as expensive as a level six item'). Jeneratör türleri de yapısal olarak farklı: ağaç jeneratörü ENERJİSİZ üretiyor, kabuklu deniz ürünü jeneratörü dokunuşla tükenen GEÇİCİ jeneratör doğuruyor, sipariş görev zincirlerinin kendi jeneratörleri var ve geç aşamada tek seferde yalnız 4 eşya üretip uzun bekleme koyuyor; bu görev zincirleri tahta alanının ~%15'ini işgal ediyor. Bizim ölçümümüz: bibo-market/data/content/urunler.json 24 zincir taşıyor ve zincir başına kademe dağılımı {0:10, 1:10, 2:10, ... 23:10} — yirmi dördünün de TAM 10 kademesi var. Jeneratör mekaniği 3 çeşit: sandık 9, saksı 16, fırın 15.


- **Eşik:** Zincir uzunluk dağılımı: en kısa ≤7, en uzun ≥14, standart sapma ≥2,5 kademe. Bizde şu an standart sapma 0,0. Jeneratör mekaniği en az 5 yapısal tip (enerjisiz, geçici/dokunuşlu, iç içe, birleşik, görev-özel).

- **Bizde:** 24 zincir × tam 10 kademe = 240 ürün. Tekdüze ızgara. Üç jeneratör mekaniği de aynı şekilde çalışıyor (enerji harca, eşya düş).

- **Kaynak:** <https://www.deconstructoroffun.com/blog/2024/8/19/finding-genre-success-the-case-of-gossip-harbor>


#### [yuksek · gunler] İlk oturum temposu ölçülmüş: 10. dakikada ilk mağaza teklifi, 2 oturumda 10. seviye, 1 saatte etkinlikler açılıyor

Deconstructor of Fun, Gossip Harbor'ın ilk oturum eğrisini dakikayla veriyor: oyuncu iki oturumda 10. seviyeye ulaşıyor; ilk mağaza teklifi yaklaşık 10. dakikada çıkıyor; etkinlikler yaklaşık bir saatlik etkin oyundan sonra açılıyor; jeneratör güçlendiricileri 15. seviyede, 4x seçeneği 40. seviyede kilidini açıyor. Sipariş bekleme süreleri bilinçli olarak oturumu ZOR siparişle bitirip sonraki oturumu KOLAY siparişle başlatacak şekilde ayarlanmış. Bağımsız ölçütler bu eğriyi destekliyor: ilk 'kazanma' anı 3 dakika içinde, çekirdek döngüye ulaşma 5 dakika içinde, eğitim tamamlama oranı ≥%75 hedefleniyor; GameAnalytics'in 2026 ölçütlerinde medyan oyun D1 tutma oranı ~%22, match/puzzle türlerinde %32'ye çıkıyor.


- **Eşik:** İlk kazanma ≤180 sn; çekirdek döngü ≤300 sn; ilk 20 dakikada oyuncuya gösterilen YENİ sistem sayısı ≥4 (rakipte: tahta, sipariş, enerji, mağaza, seviye, zincir açılışı = 6). Bizim 8 oyunumuzda bu sayı ölçülmedi.

- **Bizde:** Hiçbir oyunda ilk 20 dakikada açılan sistem sayısı sayılmadı. bibo-market'te 12 görev ve 24 zincir ilk dakikadan listede; kademeli açılış yok. aurora-2048'de 8 modun hepsi başta açık.

- **Kaynak:** <https://blog.playio.co/mobile-game-kpi-performance-goals-retention-strategy>


#### [yuksek · haftalar] Sezon tanımı ölçülebilir: 1 ay uzunluk, tüm hedefler için 21 gün oynama, günde 27 sipariş

Gossip Harbor sezonu bir ay sürüyor ve tüm hedefleri tamamlamak 21 GÜN oynamayı gerektiriyor — yani sezon kasıtlı olarak oyuncunun ayın üçte ikisini oynamasına ayarlanmış. Günlük hedefler iki ek görev artı döngüsel bir hedef içeriyor; son iki gün günlük toplamı 27 siparişe çıkaran 5 ek sipariş istiyor. Premium sezon geçişi 5$, yükseltilmiş seçenek 7,99$ (%50 sezon puanı bonuslu); ilk kademe 150 enerji veriyor; 100 enerji 100 sezon puanı üretiyor. Pazar genelinde sezon uzunluğu 4-12 hafta bandında, mobilde 4-8 hafta; battle pass medyan fiyatı 9,99$, giriş kademesi 5,99$. Stumble Guys tarafında ölçülen gerçek: Ranked Season 26 = 28 gün, Clubs Season 15 = 28 gün ama 14 gün kaydırmalı başlıyor — iki sezon üst üste biniyor, oyuncu hiçbir gün 'sezon arası' boşluğa düşmüyor.


- **Eşik:** Sezon 28 gün; tüm hedefler için gereken aktif gün 18-21; iki sezon en az 14 gün üst üste binecek şekilde kaydırılır (sıfır boşluk kuralı). Geçiş fiyatı 5,99-9,99$ bandı.

- **Bizde:** Sezon kavramı 8 oyunda da yok. Dolayısıyla üst üste binme, boşluk, kademe, fiyat da yok.

- **Kaynak:** <https://www.deconstructoroffun.com/blog/2024/8/19/finding-genre-success-the-case-of-gossip-harbor>


#### [yuksek · gunler] Merge türünde tek bir ALAN bizim tüm oyunumuzdan fazla görev taşıyor: Merge Mansion'da 189-255 görev/alan

Merge Mansion'ın tek alanı olan The Maze 255 görev taşıyor; bir başka alan için oyuncu raporu 189 görev veriyor ve 'çoğu yeni düşük jeneratör gerektirdiği için çok daha uzun sürüyor' diyor. Oyuncu anlatımı ölçek veriyor: 'after about a year of playing merge mansion, i have finally completed all the outside areas and have entered the mansion' — yani BİR YIL yalnız dış alanlar için. Alan sayısı kaynaklara göre 24-27 ile ~50-60 arasında değişiyor (topluluk kaynakları çelişiyor, kesin sayı doğrulanamadı). Merge Dragons tarafında Fandom API categoryinfo ölçümü (16.10.2026): Category:Objects 595 sayfa, Category:Dragons 265 sayfa, Category:Events 343 sayfa + 69 altkategori. Bizim bibo-market'imiz: 240 ürün, 40 jeneratör, 8 bölge, 12 görev TİPİ, 160 hikâye düğümü, 0 etkinlik.


- **Eşik:** Bölge başına görev sayısı ≥100 (rakip bandı 189-255). Bizde şu an bibo-market'te toplam 12 görev tipi var, bölge başına görev sayısı tanımlı değil. Hedef: 8 bölge × 100 görev = 800 görev, 12 görev tipinden üretilmiş.

- **Bizde:** bibo-market gorevler.json yalnız 12 görev taşıyor (birleşme 8, servis 3, satış 4 gibi tekil hedefler). Bölge başına görev ağacı yok.

- **Kaynak:** <https://merge-mansion.fandom.com/wiki/The_Maze>


#### [yuksek · gunler] Modüler kit ile içerik üretmek ölçülebilir hız kazandırıyor ama kit parçası tek seferlik varyant alırsa instancing sessizce bozuluyor

Modüler seviye tasarımı referansı, kit yaklaşımının ölçülmüş kazancını veriyor: bir kit iki ayda inşa edilmiş, diğer ekiplerin metriklerine karşı doğrulanmış ve stüdyonun seviyeleri bir ay erken bitirmesini sağlamış. Ama aynı alandaki prop-kit kılavuzu bizim depomuz için doğrudan uyarı taşıyor: kit parçaları küçük tek seferlik varyantlar aldığında instancing ve batching SESSİZCE bozuluyor; çözüm kit ızgarasını ve instancing'i baştan planlamak. Bu bizim 'malzeme dönüşümü körleştirir' ve 'toplu çizim ve ışık' notlarımızla aynı kusur sınıfı. Depomuzda prop_families.json 64 aile tanımlıyor ve prop_setleri.json 11 set — yani kit fikri KISMEN var ama ızgara ve malzeme hizalaması yok, çünkü .tres yok.


- **Eşik:** Kit ızgarası: tek bir hücre ölçüsü (örn. 1,0 m) tüm 3B oyunlarda ortak; kit parçası başına izin verilen malzeme sayısı 1; varyant üretimi yalnız malzeme parametresiyle, yeni mesh ile değil. Ölçüm: aynı kit içindeki çizim çağrısı sayısı parça sayısından bağımsız kalmalı (±%10).

- **Bizde:** 64 prop ailesi + 11 prop seti tanımlı; ortak ızgara ölçüsü belgelenmemiş, parça başına malzeme sayısı ölçülmedi, instancing doğrulaması yok.

- **Kaynak:** <https://nastyrodent.com/modular-prop-kits-for-games/>


#### [yuksek · haftalar] Kart türünde ölçek 56 oyun değil 18.000 seviye; bizim 56 oyunumuz farklı bir eksende kazanıyor ama meta katmanı sıfır

Solitaire Grand Harvest'in toplam seviye sayısı için kesin resmî rakam yok; topluluk tahminleri 10.000'in üstü ile 18.000-20.000 arasında değişiyor ve geliştirici mağaza metni HAFTALIK yeni seviye yayınladığını söylüyor (kesin sayı doğrulanamadı). Ölçek göstergesi: oyuncunun 'Crop 18' kilometre taşına ulaşması 321 seviye tamamlamayı gerektiriyor. Zynga Poker tarafında kaplar: Pot-Limit Omaha modu, 9 kişilik geleneksel masa + 5 kişilik hızlı masa, ortalama 5-8 dakika süren 3 kişilik Spin & Win turnuvaları, haftalık dönen etkinlikler (Cash Clash, Ladder of Loot, Quest for the Chest), hafta sonu Trillionaire Maker turnuvaları, günlük Zynga Poker Classic, ligler + liderlik tabloları, sezonluk Poker Suits ve Challenge Pass. Bizim card-royale'imiz scripts/games/ altında 56 oyun klasörü ve 120 kart arkası taşıyor — oyun ÇEŞİTLİLİĞİNDE rakibi açık ara geçiyoruz, ama 56 oyunu birbirine bağlayan tek bir meta ilerleme, turnuva, lig veya sezon yok.


- **Eşik:** 56 oyunu kapsayan tek meta ilerleme: en az 1 lig (haftalık), 1 günlük turnuva, 1 sezon geçişi. Oyun başına en az 3 zorluk/kural varyantı → 56 × 3 = 168 içerik kabı. Şu an 56 kap, 0 meta.

- **Bizde:** 56 oyun motoru + 120 kart arkası. Hiçbiri diğerine bağlı değil; bir oyunu bitirmek diğerinde hiçbir şey açmıyor. Sahibinin 'her biri bağımsız' teşhisinin en saf örneği bu oyun.

- **Kaynak:** <https://apps.apple.com/us/app/solitaire-grand-harvest/id1223338261>


#### [yuksek · gunler] 2B nişancı türünde rakip 5 kampanya / 10 bölge / 33 savaş alanı taşıyor; night-hunt'ta 8 harita ve haritalar yer değil GEOMETRİ adı taşıyor

Dead Trigger 2'nin yapısı: hikâye beş kampanyadan oluşuyor, her biri farklı bir kıtada geçiyor (Wikipedia). Üçüncü taraf listelemeleri 10 bölge ve 33 savaş alanı, 37 ila 70'in üzerinde silah, 600'ün üzerinde oynanış senaryosu veriyor — bu sayılar mağaza/indirme sitelerinden geldiği için kesin değil (doğrulanamadı); düşman toplamı hiçbir kaynakta verilmiyor, yalnız standart ve özel zombi ayrımı ile Kamikaze/Vomitron gibi patronlar belirtiliyor. Bizim night-hunt ölçümümüz: 8 harita, 24 dalga tipi, 24 düşman (ama hepsi tek alanda: 'aile' alanı dolu, tip/sınıf alanı yok), 24 silah = 8 aile × tam 3 kademe (nisan, saçma, delici, hızlı, ağır, patlayıcı, uzun, hafif), 24 yetenek. Bütünlük açısından asıl bulgu haritaların adlarında: Düzlük, Tepeler, Kanyon, Basamak, Çukur, Sırtlar, Duvar, Adalar — bunlar YER değil ARAZİ ŞEKLİ. Oyuncunun hatırlayacağı bir mekân yok; rakip her bölümü bir kıtaya bağlıyor.


- **Eşik:** Harita sayısı ≥16; her harita bir YER adı ve 1 cümlelik bağlam taşır (şu an 8 harita, 0'ı yer adı). Silah: 8 aile × 3 kademe oranı korunur ama her ailenin en az 1 BENZERSİZ kuralı olur (şu an 24 silah 10 sayısal alanla ayrışıyor, kural farkı yok).

- **Bizde:** 8 harita (yarısı rakibin), hepsi geometrik adlı. 24 silah temiz bir 8×3 ızgarası ama farklar yalnız sayısal (damage, rpm, pellets, spread). 24 düşman 'aile' ile gruplanmış, davranış alanı var — bu iyi.

- **Kaynak:** <https://en.wikipedia.org/wiki/Dead_Trigger_2>


#### [orta · gunler] bibo-tumble'ın '32 dünyası' aslında 8 tema × 4 gün vakti — benzersiz yer sayısı 8

dunyalar.json ölçümü: 32 dünya kaydı var ama adları ÇATILAR/ŞANTİYE/GÖKYÜZÜ/ORMAN/DENİZ/ÇÖL/BUZUL/VOLKAN × GÜNDÜZ/ALTIN SAAT/ALACAKARANLIK/GECE. Vakit dağılımı tam simetrik: gunduz 8, altin 8, alaca 8, gece 8. Benzersiz gökyüzü rengi 32 (her kayıt farklı renk taşıyor) ama benzersiz YER 8. Oyuncu açısından 320 parkur 8 mekânda geçiyor, aydınlatma değişiyor. Rakip tarafında Stumble Guys'ın Xbox mağaza listesi '+60 maps' diyor ve Fandom Category:Maps 32 sayfa, Category:Skins 298 sayfa, Category:Emotes 49 sayfa taşıyor. Aynı yanılsama bibo-bash'te de var: 80 arena 8 bölgeye dağılmış, arenas.json'da music_mood ve theme alanları arena başına tanımlı ama prop_mix yalnız 64 prop ailesinden karıştırıyor.


- **Eşik:** İçerik sayarken 'görsel varyant' ile 'yeni yer' ayrı sayılır. Hedef: benzersiz YER ≥16 (şu an 8), gün vakti varyantı bunun üstüne çarpan olarak eklenir. Gün vakti varyantı tek başına içerik sayılmaz.

- **Bizde:** Mağaza metni ve iç belgeler '32 dünya' diyor; ölçülen benzersiz mekân 8. Bu sayı mağaza sayfasına yazılırsa oyuncu yorumunda geri döner.

- **Kaynak:** <https://www.xbox.com/en-AU/games/store/stumble-guys/9n9l211hc9lq>


#### [orta · gunler] Rakip 2048 uygulamaları 5-6 mod / 7 tahta boyu / 14-25 tema taşıyor; aurora-2048'de 8 mod ve 0 tema dosyası var

Pazardaki 2048 varyantlarının ölçülen içerik kapları: bir uygulama Classic + Plus modları artı dört arcade modu (60 saniyelik Time Attack, 5x5 Huge tahta, No Mercy, hücre kapatan gezici karo 'Goose') ve 25 açılabilir tema sunuyor; bir diğeri 3x3-6x6 ızgaralar, farklı hedef karolar, Zen modu ve 5 tema; bir üçüncüsü 5 oyun modu, 4x4'ten 10x10'a 7 tahta boyu ve 14 tema. Aurora-2048'in MODES dizisi 8 kayıt taşıyor: classic 4x4/2048, mini 3x3/512, big 5x5/2048, blitz 4x4 süreli 180 sn, blocks 4x4 2 engelli, hard 4x4 geri-alma yok, chain 4x4 hedef katlanan, sayılı (hamle bütçeli). Mod sayısı rakip bandının ÜSTÜNDE ve kural eksenleri daha zengin (geri alma, hedef katlama, hamle bütçesi gerçek karar değişiklikleri). Eksik olan tema: depoda 0 .tres, 0 .theme dosyası var; renkler theme.gd içinde kodda.


- **Eşik:** Tema sayısı ≥14 (rakip medyanı), her tema ayrı bir kaynak dosyasında tanımlı. Şu an 8 mod (geçer) + 0 dosyalı tema (kalır).

- **Bizde:** 8 mod var, bu rakibi geçiyor. Tema altyapısı yok: theme.gd kodda sabit, tema ekleme kod değişikliği gerektiriyor. Aurora dondurması 2026-08-31'de kaldırıldığı için bu artık açık bir iş.

- **Kaynak:** <https://apps.apple.com/us/app/-/id1142572980>


#### [orta · gunler] King'in seviye hattı: her seviye ELLE yapılıyor, haftalık üretim ekibi var, AI yalnız taslak ve eski seviye iyileştirmesinde

King topluluk moderatörünün açıklaması: 'Every single level is hand crafted by a team of level designers that every week produce new levels, maintain live levels and improve old levels' — ekip çoğunlukla Stockholm'de, birkaç tasarımcı Berlin'de. Haftalık yayın hacmi için resmî rakam yok; topluluk/blog tahminleri Çarşamba günleri 3-4 bölüm × ~15 seviye = haftada 45-60 seviye diyor (doğrulanamadı). 2015 tarihli WSJ alıntısı ise iki haftada 15 seviye veriyor ve tasarımcı 'daha hızlı yapabilirdik ama kalite düşerdi' diyor — yani hız on yılda ~6 katına çıkmış. 2025'te Fortune, King'in seviye taslaklama ve ESKİ SEVİYELERİ YENİDEN İŞLEME için AI kullandığını, bunun elle yapılan birkaç yüz yerine haftada binlerce seviyeyi iyileştirmeye açtığını yazıyor. Bizim için ders: içerik hattının üç ayrı işi var — yeni üret, canlıyı bakımda tut, ESKİYİ İYİLEŞTİR. Bizde üçüncüsü hiç yok: 2026-08-28'de yazılan JSON'lar o günden beri hiç geri dönülmemiş içerik.


- **Eşik:** Haftalık içerik işinin dağılımı: %50 yeni, %25 canlı bakım, %25 eski içerik iyileştirmesi. Ölçüm: son 30 günde DEĞİŞTİRİLEN eski içerik birimi sayısı ≥20. Şu an 0.

- **Bizde:** İçerik JSON'ları toplu olarak tek tarihte yazıldı ve bir daha dokunulmadı. Eski içeriği iyileştirme döngüsü yok, dolayısıyla ilk 20 dakikadaki içerik hiç düzeltilmedi.

- **Kaynak:** <https://community.king.com/en/candy-crush-saga/discussion/330461/who-makes-the-levels>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Kenney — Prototype Textures + mevcut 1](https://kenney.nl/assets) | CC0 1.0 | evet | Depoda zaten kullanılan paketlerin kaynağı. YENİ varlık almak için değil, mevcut 2.434 glb'yi tek malzeme kütüphanesine  | Kenney düz-renk düşük poligon — depodaki baskın aile; ortak .tres kütü | bibo-bash, bibo-dash, bibo-market, bibo-tumble |
| [Quaternius — Ultimate Modular Men + çe](https://quaternius.com/) | CC0 1.0 | evet | Depoda kullanılan ikinci büyük aile. Modüler karakter parçaları, 104 kostüm ve 24 karakterin kaynağı. | Quaternius modüler düşük poligon — Kenney ailesinden FARKLI değer band | bibo-bash, bibo-tumble |
| [AppMagic LiveOps Report 2025 (tam PDF)](https://investgame.net/wp-content/uploads/2026/01/2026-01-15-LiveOps_Report_2025_EN.pdf) | yayıncı raporu — alıntı için atıf  | atif_ile | Etkinlik şablonu dağılımı, aylık etkinlik sayıları, tür kırılımları. 5. ve 6. maddelerdeki şablon setini tasarlarken bir | veri kaynağı, görsel aile değil | sekizi de |
| [Subway Surfers Fandom — 2026 içerik za](https://subwaysurf.fandom.com/wiki/2026) | CC BY-SA (Fandom) — veri alıntısı, | atif_ile | 21 günlük pencere ritmi ve pencere başına 34-46 içerik kalemi dağılımı. Sezon takvimi tasarlarken birebir kopyalanabilir | veri kaynağı, görsel aile değil | bibo-dash, bibo-tumble |

### Bütünlük kuralları (denetlenebilir)

- TEK KÜTÜPHANE KURALI — Oyun başına en fazla 12 ana malzeme .tres dosyası olur ve her glb bu 12'den birine bağlanır. Denetim: `find games/<oyun> -name '*.tres' | wc -l` sonucu 1-12 aralığında olmalı; şu an 8 oyunda da 0. İkinci denetim: malzemesi kütüphaneye bağlı olmayan glb sayısı 0 olmalı.
- UYUMLULUK MATRİSİ KURALI — Playrix'in 'Ivy ve Honey asla birlikte çıkmaz' belgesinin karşılığı. Oyun başına bir `uyum_matrisi.json` dosyası, hangi prop ailesinin / düşman ailesinin / zincirin hangisiyle aynı sahnede bulunamayacağını listeler. Denetim: sahne üreticisi (bibo-bash scene_composer.gd, bibo-market jeneratör yerleşimi) bu matrisi okumadan prop seçemez; testte yasaklı çift üreten tohum sayısı 0 olmalı.
- AYNI ANDA EN FAZLA 4 AİLE — Tek ekranda görünen prop/düşman/eşya AİLESİ sayısı 4'ü geçemez (Playrix'in seviye başına 3-4 element kuralı). Denetim: bibo-bash arenas.json'daki her arenanın prop_mix + npc_mix birleşik benzersiz aile sayısı ≤4; şu an denetlenmiyor, 64 aileden serbest karışım yapılıyor.
- İÇERİK/MEKANİK ORANI ≤45 — Bir içerik birimi (görev, parkur, seviye, desen) ile onu farklı kılan MEKANİK sayısının oranı 45'i geçemez (Playrix 1300/29 = 44,8). Denetim betiği: her oyunun içerik JSON'unda tip/mekanik alanının benzersiz değer sayısına bölünen toplam kayıt sayısı. Şu an: bibo-bash 267 (KALDI), bibo-market 80 (KALDI), bibo-dash 70 (KALDI), bibo-tumble 40 (GEÇTİ), night-hunt 3 (GEÇTİ).
- GÖRSEL VARYANT İÇERİK DEĞİLDİR — Gün vakti, renk tonu veya palet değişimi ayrı bir 'dünya/bölge/harita' olarak sayılamaz ve mağaza metnine yazılamaz. Denetim: bibo-tumble'ın 32 dünya kaydının benzersiz mekân sayısı 8; belgelerde ve mağaza metninde '32 dünya' değil '8 mekân × 4 vakit' yazılır.
- ZİNCİR ASİMETRİSİ KURALI — Birleştirme zincirlerinin uzunluğu tekdüze olamaz: en kısa ≤7 kademe, en uzun ≥14 kademe, standart sapma ≥2,5. Denetim: bibo-market urunler.json'da zincir başına kademe sayısının standart sapması şu an 0,0 (24 zincirin hepsi 10) — bu tek başına 'üretilmiş, tasarlanmamış' içeriğin kanıtı.
- YER ADI KURALI — Harita, arena, bölge veya dünya adları geometri değil MEKÂN belirtir ve her biri bir cümlelik bağlam taşır. Denetim: night-hunt haritalar.json'daki 8 adın 8'i geometrik (Düzlük, Tepeler, Kanyon, Basamak, Çukur, Sırtlar, Duvar, Adalar) — geometrik ad sayısı 0'a inmeli.
- TEK ŞABLON SETİ — 8 oyunun tamamı AYNI 6 etkinlik şablonunu paylaşır (yarış/sıralama, kopya-toplama, süreli meydan okuma, çift ödül, işbirliği turnuvası, sınırlı para birimi). Oyuna özel yeni şablon ayda en fazla 1. Denetim: shared/ altında tek bir etkinlik şablon modülü; oyun başına kopyalanmış etkinlik kodu satırı 0.
- SIFIR SEZON BOŞLUĞU — İki sezon en az 14 gün üst üste biner (Stumble Guys: Ranked 3 Eyl-1 Eki, Clubs 17 Eyl-15 Eki). Denetim: takvimde hiçbir gün 0 aktif sezon içermez.
- İÇERİK UZAKTAN DEĞİŞİR — Etkinlik takvimi, fiyat, ödül ve açılış tarihi istemci güncellemesi olmadan değişebilir olmalı; değişiklik gecikmesi ≤24 saat. Denetim: res:// içindeki içerik JSON'u yalnız VARSAYILAN değer taşır, canlı değer uzak yapılandırmadan gelir. Şu an uzak yapılandırma yolu 0.
- GERİ YEDİRME KURALI — Her yeni mekanik, ilk 50 içerik biriminin en az 3'üne geriye dönük eklenir (Homescapes: 'yeni elementler yeni oyuncular için erken seviyelere de eklenebilir'). Denetim: son 30 günde değiştirilen ESKİ içerik birimi sayısı ≥20; şu an 0.
- HAFTALIK İŞ DAĞILIMI — İçerik emeğinin %50'si yeni üretim, %25'i canlı bakım, %25'i eski içerik iyileştirmesi (King'in üç işi). Denetim: haftalık commit'lerde yalnız yeni içerik eklenen hafta sayısı ardışık 2'yi geçemez.

### Önerilen sıra

1. 1. (SAATLER) İÇERİK/MEKANİK ORAN DENETÇİSİ YAZ — tools/qa/ altına her oyunun içerik JSON'unu okuyup toplam birim / benzersiz tip oranını basan bir betik. Eşik 45. İlk çalıştırmada bibo-bash 267, bibo-market 80, bibo-dash 70 ile KALACAK; bu kapı yeşile dönene kadar yeni içerik eklenmez. Bu, 'içerik ekleyelim' refleksini en baştan durduran tek ucuz araç.
2. 2. (SAATLER) BENZERSİZ MEKÂN SAYIMI — bibo-tumble dunyalar.json ve bibo-bash arenas.json üzerinde 'görsel varyant mı, yeni yer mi' ayrımını yapan sayım. Mağaza metinlerinde ve docs/ içinde '32 dünya' gibi şişirilmiş sayıları gerçek sayıyla (8 mekân × 4 vakit) değiştir. Bu bir içerik işi değil dürüstlük işi ve mağaza yorumlarından gelecek bir kusuru önler.
3. 3. (GÜNLER) ORTAK .tres KÜTÜPHANESİ — shared/ altında oyun başına en fazla 12 ana malzeme kaynağı (.tres) ve 1 palet kaynağı kur; 2.434 glb'yi bu kütüphaneye bağla. Sahibinin bütünlük teşhisinin KÖK ÇÖZÜMÜ bu; 14 CC0 paketini tek sanat yönüne indirger. Tuzak: malzemeyi ShaderMaterial'e çevirme — depodaki not bunun StandardMaterial3D bekleyen sistemleri sessizce kapattığını ölçmüş (mesafe kesmesi 7838→2148). StandardMaterial3D kal.
4. 4. (GÜNLER) UYUMLULUK MATRİSİ — oyun başına uyum_matrisi.json: hangi prop ailesi / düşman ailesi / zincir hangisiyle aynı sahnede bulunamaz. bibo-bash scene_composer.gd ve bibo-market jeneratör yerleşimi bu dosyayı okumadan seçim yapamasın. Testte yasaklı çift üreten tohum sayısı 0 olmalı. Playrix'in tek somut bütünlük aracının birebir karşılığı.
5. 5. (GÜNLER) 6 ETKİNLİK ŞABLONU — shared/ altında tek bir etkinlik modülü: yarış/sıralama, kopya-toplama, süreli meydan okuma, çift ödül, işbirliği turnuvası, sınırlı para birimi. 8 oyunun tamamı aynı modülü kullansın. AppMagic verisi gösteriyor ki aylık 89 etkinliğin yalnız 0,8-0,9'u yeni tasarım — gerisi bu altı şablonun tekrarı. Bu, hem içerik hacmini hem tutarlılığı aynı hamleyle çözen en yüksek getirili iş.
6. 6. (GÜNLER) 28 GÜNLÜK SEZON KABI — tek sezon modülü, 28 gün, hedeflerin tamamı için 18-21 aktif gün, iki sezon 14 gün üst üste binecek şekilde kaydırmalı. Önce bibo-tumble ve bibo-dash'e tak (en çok kozmetiği olan iki oyun: 104 ve 48 kalem). Not: depodaki gelir kararı gereği tumble'da reklam KASITLI yok — sezon ödül eksenini reklamsız kurgula.
7. 7. (GÜNLER) ZİNCİR ASİMETRİSİ — bibo-market'in 24 zincirini 10-10-10 ızgarasından çıkar: en az 4 zincir ≤7 kademe, en az 4 zincir ≥14 kademe olsun; jeneratör mekaniğini 3'ten 5'e çıkar (enerjisiz üretici, dokunuşla tükenen geçici üretici ekle — Gossip Harbor'ın ağaç ve kabuklu deniz ürünü jeneratörlerinin karşılığı). Mevcut 240 ürünün çoğu korunur, yalnız dağılım değişir.
8. 8. (GÜNLER) bibo-bash GÖREV TİPİ GENİŞLETMESİ — 6 mission_type'ı en az 18'e çıkar (destruction/combo/brawl/escape/survive/boss'a koruma, eskort, zincirleme, zamanlı patron, sessiz, araçlı gibi kural farkları ekle). 1600 görevi korumak için oran 267'den 89'a düşer; 36 tipte eşik (45) geçilir. Bu, en büyük içerik yığınımızı gerçekten içerik yapan tek iş.
9. 9. (GÜNLER) night-hunt MEKÂN KİMLİĞİ — 8 haritanın geometrik adlarını yer adına çevir ve her birine 1 cümlelik bağlam yaz; harita sayısını 16'ya çıkar (mevcut 8 arazi şekli × 2 yer bağlamı ile ucuz). Ayrıca 8 silah ailesinin her birine 1 benzersiz KURAL ekle (şu an fark yalnız 10 sayısal alanda).
10. 10. (GÜNLER) aurora-2048 TEMA DOSYALARI — theme.gd'deki sabit renkleri 14 adet .tres tema kaynağına çıkar. Aurora dondurması 2026-08-31'de kaldırıldı, bu iş artık açık. 8 mod zaten rakibi geçiyor; tema tek eksik eksen. 3. maddedeki ortak kütüphaneyle aynı anda yapılırsa maliyet yarıya iner.
11. 11. (HAFTALAR) UZAKTAN YAPILANDIRMA — etkinlik takvimi, fiyat, ödül ve açılış tarihlerini res:// dışına taşı; res:// yalnız varsayılan taşısın. Değişiklik gecikmesi hedefi ≤24 saat. 5. ve 6. maddeler bu altyapı olmadan ayda bir mağaza sürümü gerektirir — yani pratikte ölü doğar. Hukuki not: uzak içerik mağaza veri güvenliği beyanını etkiler, docs/STORE_DATA_SAFETY.md güncellenmeli.
12. 12. (HAFTALAR) card-royale META BAĞI — 56 oyunu tek bir ilerlemeye bağla: haftalık lig + günlük turnuva + sezon geçişi. Şu an bir oyunu bitirmek diğerinde hiçbir şey açmıyor; sahibinin 'her biri bağımsız' teşhisinin en saf örneği bu oyun ve en ucuz düzeltmesi meta katman, yeni oyun değil.
13. 13. (HAFTALAR) HAFTALIK İÇERİK HATTI — %50 yeni / %25 canlı bakım / %25 eski içerik iyileştirmesi dağılımıyla haftalık ritim kur. Ölçüm: son 30 günde değiştirilen ESKİ içerik birimi ≥20 (şu an 0). Homescapes'in haftada 50 seviyesinin %40'ı (20 birim/hafta) gerçekçi hedef.

---

## KENDİ VARLIĞIMIZI ÜRETME ARAÇLARI — "olmayanı o kalitede üretmek" (Blender/bpy, prosedürel doku, retargeting, prosedürel ses, AI üretimi ve lisans, verimlilik)

Bu oturumda sadece web taraması yapmadım, depoyu da ölçtüm — ve sahibin "her şey birbiriyle uyumsuz" teşhisinin SAYISAL kökünü buldum: dört 3B oyundaki 2434 GLB içinde 3846 malzeme var, bunların 1521'i (%39.5) metallicFactor >= 0.5 ile geliyor; metalik yüzey diffuse/ambient ışığı reddettiği için tek yönlü ışık altında kararıyor — bu, geçen tur ölçülen "bizim oyunlar %37-51 koyu, rakipler %8" farkının birebir mekanik açıklaması. Dahası varlıklar BEŞ ayrı glTF üreticisinden geliyor (UnityGLTF 1449, UniGLTF-1.27 670, Blender I/O 5.1.19 190, UniGLTF-1.24 124, Blender 4.5.48 1) — yani beş ayrı malzeme/ölçek geleneği aynı sahnede yan yana duruyor, 37 malzeme ise KHR_materials_unlit ile ışığı tamamen yok sayıyor. İyi haber: bu düzeltilebilir ve UCUZ. Blender 5.1.1 headless ile import -> decimate(0.6) -> bevel -> tek paylaşılan malzeme -> GLB export zincirini depodaki gerçek dosyalarla ölçtüm: varlık başına 0.118 saniye, yani 2434 varlığın tamamı yaklaşık 5 dakika; sonucu yeniden içe aktarıp doğruladım (1174 -> 797 üçgen, "colormap" -> "UMUTY_SHARED", dosya boyutu %52 düştü). Godot tarafında ise hiç kullanılmayan iki yerleşik kapı var: EditorScenePostImport._post_import() ile 2434 kaynak dosyaya DOKUNMADAN stil dayatmak, ve BoneMap/SkeletonProfileHumanoid ile tek bir animasyon kütüphanesini dört 3B oyunun tüm karakterlerine paylaştırmak (depoda retargeting kullanımı: sıfır). Ses tarafında sfxr (MIT) ve Bfxr2 (MIT) algoritmaları mevcut generate_bibo_audio.py'nin üstüne doğrudan konabilir, müzik için SuperCollider'ın -N (NRT) kipi headless render verir. AI üretimi için net cevap: iç üretim aracı olarak kullanabiliriz, mağaza politikaları bunu yasaklamıyor; fakat salt-AI çıktısı ABD'de telifsizdir — bu yüzden her AI çıktısı insan eliyle seçilmeli, düzenlenmeli ve bizim palet/şablon sistemimizden geçirilmeli.


### Bulgular


#### [kritik · saatler] ÖLÇÜLDÜ: 3846 malzemenin 1521'i (%39.5) metalik — karanlık görüntünün kök nedeni

Dört 3B oyunun tüm GLB dosyalarının JSON yığınını ayrıştırdım (betik: /private/tmp/claude-501/-Volumes-ZA-Umuty/639579a3-92de-43d4-a7a1-ee3caa8e174b/scratchpad/glbscan2.py). Toplam 3846 malzeme; hiçbirinde pbrMetallicRoughness bloğu eksik değil, yani metallicFactor DEĞERLERİ bilinçli olarak yazılmış: 1521 malzemede metallicFactor >= 0.5. Oyun bazında (metallic, roughness) çiftleri: bibo-bash 725 adet (1.0, 1.0), bibo-tumble 695 adet (1.0, 1.0), bibo-dash 77 adet (1.0, 0.55) + 10 adet (1.0, 1.0), bibo-market 7 adet (1.0, 1.0). Godot belgeleri metalik davranışı şöyle tanımlıyor: 'The more reflective, the less diffuse/ambient light affects the material and the more light is reflected.' Mobil GL Compatibility'de güçlü bir ReflectionProbe/SDFGI ortamı olmadığı için yansıtacak bir şey yok — sonuç: yüzey kararır. Geçen tur ölçülen '%37-51 koyu piksel vs rakip %8' farkı tam olarak budur. Bu bir sanat tercihi değil, içe aktarma hatasıdır.


- **Eşik:** metallicFactor >= 0.5 olan malzeme sayısı: 1521 -> 0 (yalnız kasıtlı metal beyaz listesi, en fazla 40 malzeme). roughness bandı 0.55-0.95 arasına kilitlenir. Hedef: ham oynanış karesinde koyu piksel oranı %37-51 -> <= %15 (rakip ortalaması %8).

- **Bizde:** 1521 malzeme metalik; 1420'si tam (1.0, 1.0) yani hem tam metal hem tam pürüzlü — fizikî olarak anlamsız bir kombinasyon. Bu değerler hiç denetlenmiyor, hiçbir kapı bunu ölçmüyor.

- **Godot:** İki yol: (a) Blender toplu betiği ile GLB kaynaklarında metallic/roughness'i yeniden yaz; (b) daha ucuzu — EditorScenePostImport._post_import() içinde sahneyi gez, her StandardMaterial3D için metallic=0.0, roughness=clamp(r,0.55,0.95) ata. (b) kaynak dosyalara dokunmaz, 2434 GLB'yi yeniden işlemez.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html>


#### [kritik · gunler] ÖLÇÜLDÜ: Blender 5.1.1 headless toplu işlem varlık başına 0.118 saniye — 2434 GLB ≈ 5 dakika

Gerçek depo dosyalarıyla benchmark koştum (/private/tmp/claude-501/-Volumes-ZA-Umuty/639579a3-92de-43d4-a7a1-ee3caa8e174b/scratchpad/blendtest/bench.py). Zincir: bpy.ops.wm.read_factory_settings(use_empty=True) -> import_scene.gltf -> DECIMATE(ratio=0.6) -> BEVEL(width=0.004, segments=1, limit_method='ANGLE', angle_limit=30°) -> tüm mesh'lere tek paylaşılan malzeme -> export_scene.gltf(export_format='GLB', export_apply=True). 8 varlık / 0.94 s = varlık başına 0.118 s. bibo-bash örnekleri: building-type-a 98604 -> 46752 bayt, building-type-f 138536 -> 59928 bayt (ortalama %52 küçülme). Karakterler (armature'lü) daha yavaş: 0.274-0.282 s. Doğruluk kontrolü için çıktıları YENİDEN içe aktardım (verify.py): building-type-a 1174 -> 797 üçgen, building-type-f 1616 -> 993 üçgen, character-a 72 -> 42; malzeme adı her üçünde 'colormap'/'texture-a' -> 'UMUTY_SHARED'. Yani decimate de, malzeme birleştirme de GLB ihracatından sağ çıkıyor.


- **Eşik:** Tüm 3B kütüphanenin tek stile sokulması: 2434 varlık × 0.118 s ≈ 287 s tek çekirdekte. 8 paralel süreçle < 60 s. Boyut kazancı: 4 oyunun toplam GLB ağırlığında >= %40 düşüş hedefi.

- **Bizde:** Depoda tek bir toplu Blender betiği yok. tools/assets/ altında fbx_to_glb.py ve sweep_kenney.py var ama stil dayatan bir pas yok; varlıklar indirildiği gibi duruyor.

- **Godot:** Betik çıktıyı games/<oyun>/assets/models/ içine yazar, ardından ZORUNLU olarak /Users/macbook/.local/bin/godot --headless --import koşulur (bayat içe aktarma tuzağı). Blender çağrısı: /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python betik.py -- <args>

- **Kaynak:** <https://devtalk.blender.org/t/gltf-batch-export/16618>


#### [kritik · gunler] ÖLÇÜLDÜ: Varlıklar BEŞ ayrı glTF üreticisinden — beş ayrı malzeme geleneği aynı sahnede

GLB asset.generator alanını saydım: UnityGLTF 1449 malzeme, UniGLTF-1.27 670, Khronos glTF Blender I/O v5.1.19 190, UniGLTF-1.24 124, Khronos glTF Blender I/O v4.5.48 1. Her ihracatçının farklı varsayılanları var — UnityGLTF Unity Standard shader'ının metallic=1 varsayılanını taşır, UniGLTF (VRM dünyası) başka bir yoldan gelir, Blender I/O Principled BSDF'i haritalar. Ayrıca farklı malzeme ADI uzayları: bibo-bash 87 ayrı malzeme adı / 20 ayrı doku görüntüsü, bibo-dash 112 / 10, bibo-tumble 69 / 9, bibo-market 56 / 8. En yaygın doku dört oyunda da Kenney'in 'colormap' palet atlası (502 + 372 + 307 + 229 = 1410 malzeme) — yani varlıkların yaklaşık yarısı ZATEN tek palet üzerinde; geri kalan yarısı değil. Uyumsuzluğun yarısı tam olarak burada.


- **Eşik:** Oyun başına ayrı malzeme ADI sayısı: 87/112/69/56 -> her oyunda <= 8 (ör. surface_matte, surface_glossy, foliage, skin, metal_accent, emissive, glass, decal). Ayrı doku görüntüsü sayısı: 20/10/9/8 -> oyun başına <= 3 (palet atlası + normal + emissive).

- **Bizde:** Hiçbir denetim malzeme adı/doku sayısını ölçmüyor. 324 ayrı malzeme adı (çakışmalar dahil) hiçbir yerde kayıtlı değil.

- **Godot:** Godot'un 'Advanced Import Settings' penceresinde malzeme başına override yapılabilir ama 3846 malzeme için elle imkansız. Doğru yol EditorScenePostImport ile kod üzerinden eşleme tablosu: {eski_malzeme_adi -> umuty_yuzey_ailesi}.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html>


#### [kritik · haftalar] Godot'un yerleşik iskelet retargeting'i (BoneMap + SkeletonProfileHumanoid) — depoda SIFIR kullanım

Godot 4, gelişmiş içe aktarma menüsünde BoneMap kaynağı ile modelin kemiklerini standart bir SkeletonProfile'a eşler; SkeletonProfileHumanoid hazır profili ad örüntüsüyle otomatik eşleme yapar. Üç grup ayar var: (1) Remove Tracks — 'Except Bone Transform', 'Unimportant Positions', 'Unmapped Bones' (paylaşılan AnimationLibrary için açılır); (2) Bone Renamer — 'Rename Bones' profil adlarını uygular, 'Unique Node' Skeleton'a sabit ad verir, böylece iz yolları sahne hiyerarşisine bağlı kalmaz; (3) Rest Fixer — 'Overwrite Axis' kemik rest'lerini referans pozla (T-poz, +Z'ye bakar, +Y ebeveynden çocuğa) birleştirir, 'Normalize Position Tracks' hareketi Hips yüksekliğine (motion_scale) göre ölçekleyip farklı boylardaki karakterlerde ayak kaymasını azaltır, 'Fix Silhouette' A-poz modelleri T-poza çeker. Belgeler uyarıyor: modelin özgün rest'i önemliyse 'Overwrite Axis' korkunç sonuç verebilir. Depoda ölçtüm: .import dosyalarında 'retarget' geçen dosya sayısı 0, BoneMap/SkeletonProfile referansı 0.


- **Eşik:** Dört 3B oyunda TEK bir ortak AnimationLibrary (umuty_motion.res): en az 24 klip (idle/walk/run/jump/land/hit/win/lose × 3 varyant). Aynı klip 4 oyunda da oynatılabilmeli. Karakter başına ayrı animasyon dosyası sayısı: >= 1 -> 0.

- **Bizde:** Skeleton3D 3B oyun başına 1 dosya, AnimationTree SEKİZ OYUNDA DA SIFIR, animasyon 6-28 adet create_tween çağrısıyla kodda. Yani iki karakterin yürüyüşü birbirine benzemek ZORUNDA değil — kodda ayrı ayrı yazılmış.

- **Godot:** Doğrudan Godot özelliği. Akış: Kenney Blocky Characters + Quaternius Ultimate Modular Men için tek BoneMap üret -> Rename Bones + Overwrite Axis + Normalize Position Tracks aç -> animasyonları ayrı bir GLB'den AnimationLibrary olarak içe aktar -> AnimationPlayer.add_animation_library() ile dört oyunda paylaş.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.html>


#### [kritik · gunler] EditorScenePostImport._post_import() — 2434 kaynak dosyaya DOKUNMADAN stil dayatma

Godot belgeleri: düğüme bağlı olmayan bir betik yazılır, Import dock'ta 'Import Script > Path' alanına verilir. Betik '@tool' ile başlar, 'extends EditorScenePostImport' eder ve '_post_import(scene)' metodunu uygular; metot içe aktarılan kök düğümü alır ve DÖNDÜRMEK ZORUNDADIR, çünkü kullanılan sahne döndürülen sahnedir. Bu bizim için kritik: 3846 malzemenin metallic/roughness/unlit düzeltmesi, bevel/outline'ın karşılığı olan next_pass outline malzemesi, gölge ayarı ve ölçek normalizasyonu TEK bir .gd dosyasında toplanır; GLB kaynakları hiç değişmez, dolayısıyla Kenney/Quaternius güncellemesi geldiğinde iş kaybolmaz. Ayrıca glTF/FBX için 'Embedded Texture Handling > Extract Textures' dokuları dışarı çıkarır (palet atlasına geçiş için gerekli), Blender dosyaları için 'Export Materials' Placeholder / Export / Named Placeholder seçenekleri var.


- **Eşik:** Tek bir umuty_style_post_import.gd dosyası, dört 3B oyunun TÜM 3B içe aktarma varsayılanında etkin olacak. Kapsama: işlenen 3B sahne sayısı / toplam 3B sahne sayısı = %100. Kapıda ölçülecek: 'kaç adayın kaçı işlendi' (hafıza: '✓ ama sıfır şey ölçüldü' tuzağı).

- **Bizde:** Depoda hiç import script yok. Stil dayatması yalnızca sahne sahne, elle yapılıyor — bu yüzden yeni eklenen her varlık uyumsuz geliyor.

- **Godot:** Doğrudan Godot özelliği, ek araç gerekmez. Dosya: games/<oyun>/addons/umuty_engine/import/umuty_style_post_import.gd (umuty_engine addon'u zaten sekiz oyunda da senkron — stylized_surface.gdshader'ın 4 gerçek kopyası md5 olarak AYNI, 43fbbae95697b5bcefbcdcc1204849e1).

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html>


#### [kritik · haftalar] Palet dokusu (palette texture / gradient atlas) — varlıkların yarısı zaten üstünde, diğer yarısını taşımak

Stilize boru hatlarında bütünlüğü sağlayan standart teknik: yüzey detayını tamamen bırakıp her yüzeyi TEK bir palet görüntüsüne UV'lemek; UV adaları palet şeridine 'snap' edilir, renk değişimi tek PNG'den yönetilir. Kaynaklar üç yerleşim kipi sayıyor: şerit snap (düz atama), gradient yol (boynuz/nehir gibi eğriler), radyal (küre/falloff). Dışa aktarılan PNG Unity/Unreal/Godot'ta çalışır. Bizim için kritik ve ölçülmüş avantaj: Kenney 'colormap' atlası zaten 1410 malzemede kullanılıyor (bibo-bash 502, bibo-dash 372, bibo-market 307, bibo-tumble 229) — yani palet mimarisi varlıkların yaklaşık yarısında HAZIR. Yapılacak iş yeni bir sistem kurmak değil, kalan ~2400 malzemeyi (Quaternius, UniGLTF kaynaklı, düz renkli 'White'/'Black'/'grey'/'red' gibi adlar) aynı atlasa taşımak. Texel density için kaynaklar hedeften ±%25 toleransı pratik kural olarak veriyor, ada arası 2-4 px bleed öneriyor.


- **Eşik:** Oyun başına tek bir umuty_palette.png (1024×1024, 16×16 swatch ızgarası = 256 renk). Palet atlası kullanan malzeme oranı: bugün ~%37 (1410/3846) -> hedef >= %90. Texel density hedefi 512 px/m (arka plan) ve 1024 px/m (kahraman), tolerans ±%25.

- **Bizde:** GORSEL_KALITE_KARAR_BELGESI zaten 'palet dosya değil' teşhisini koymuş. Depoda 0 adet .tres var — yani paylaşılan palet/malzeme kaynağı dosya olarak HİÇ yok, renkler kodda ve varlık içinde dağınık.

- **Godot:** Blender'da bpy ile UV adalarını hedef swatch merkezine taşıyan betik (uv_layers.active.data[i].uv = swatch_center). Godot'ta tek bir StandardMaterial3D .tres (albedo_texture = umuty_palette.png, texture_filter = NEAREST) tüm mesh'lere atanır -> otomatik olarak draw call birleşmesi de gelir.

- **Kaynak:** <https://savedpixel.com/blog/trim-sheets-vs-texture-atlases-vs-palette-textures/>


#### [kritik · saatler] AI TELİF — NET CEVAP: salt-AI çıktısı ABD'de telifsizdir, insan katkısı korunur; bu yüzden AI'yı ÜRETİM ARACI olarak kullan, son eser olarak değil

ABD Telif Ofisi'nin AI raporunun 2. Bölümü (29 Ocak 2025): AI'yı yaratım sürecinde yardımcı olarak kullanmak veya AI üretimi malzemeyi daha büyük bir insan eserine dahil etmek telif edilebilirliği ENGELLEMEZ; Ofis AI çıktılarına ayrı koruma eklemek için mevcut hukuku değiştirmeyi reddetti; asıl sonuç, insan katkısının yeterli olup olmadığının VAKA BAZINDA değerlendirilmesi. Pratik çizgi: tamamen AI tarafından üretilen eserler, ayrıntılı prompt'lara rağmen telif edilebilir değil; seçme, düzenleme (arrangement) veya kayda değer değiştirme gibi insan katkıları vaka bazında korunabilir. 2025'teki bir karar bir çizgi romanın insan yazımı metnini ve bileşenlerin genel seçim/düzenlemesini tescil etti ama AI üretimi görselleri reddetti. Thaler davasında mahkemeler Telif Yasası'nın her uygun eserin ilk elde bir İNSAN tarafından yaratılmasını gerektirdiğine hükmetti; Yüksek Mahkeme 2 Mart 2026'da certiorari'yi reddetti. Bizim için sonuç: AI ile üretilmiş bir doku/ses/model TEK BAŞINA bizim mülkümüz olmaz — kimse onu kopyalarsa dava açamayız. Ama AI çıktısını kendi paletimize UV'leyip, kendi shader'ımızdan geçirip, kendi düzenlememiz içine yerleştirirsek o DÜZENLEME korunur.


- **Eşik:** AI kaynaklı her varlık için zorunlu insan pası: (a) umuty_palette.png'ye yeniden UV'leme, (b) tek paylaşılan malzemeye bağlanma, (c) ölçek normalizasyonu, (d) docs/ASSET_SOURCE_MATRIX.md'de 'ai_kaynakli: evet, insan_pasi: <pas listesi>' satırı. Ham AI çıktısının depoya doğrudan girmesi: 0 dosya.

- **Bizde:** Depoda AI üretimi varlık yok (ölçüldü: tüm GLB'ler Kenney/Quaternius üreticilerinden). docs/LEGAL_IP_CHECK.md var ama AI maddesi içermiyor.

- **Kaynak:** <https://www.copyright.gov/newsnet/2025/1060.html>


#### [yuksek · saatler] ÖLÇÜLDÜ: 37 malzeme KHR_materials_unlit — ışığı tamamen yok sayıyorlar, asla uyum sağlayamazlar

Taramada 37 malzemede KHR_materials_unlit uzantısı buldum. Unlit malzeme sahnedeki hiçbir ışıktan, gölgeden, ambient'ten etkilenmez; sabit albedo rengiyle çizilir. Yanındaki lit varlık gün batımında turuncuya dönerken unlit varlık aynı kalır — bu, 'her biri bağımsız' hissinin en doğrudan görsel sebebi. Üstelik gölge de üretmez/almaz, yani zemine oturmaz (GORSEL_KALITE_KARAR_BELGESI'ndeki 'temas yok' teşhisiyle aynı şey).


- **Eşik:** Unlit malzeme sayısı: 37 -> 0 (tek istisna: UI/billboard katmanı, ayrı klasörde ve beyaz listede). Her 3B varlığın gölge üretmesi: shadow_casting_setting = ON, hedef %100.

- **Bizde:** 37 unlit malzeme sahnelerde serbest dolaşıyor, hiçbir kapı saymıyor.

- **Godot:** Godot'ta unlit = StandardMaterial3D.shading_mode = SHADING_MODE_UNSHADED. _post_import() içinde tek satırla SHADING_MODE_PER_PIXEL'e çevrilir; ardından cast_shadow açılır. DİKKAT (hafıza): ShaderMaterial'e çevirmek StandardMaterial3D bekleyen sistemleri sessizce kapatıyor — bu yüzden unlit düzeltmesi StandardMaterial3D ÜZERİNDE yapılmalı, shader'a taşınmamalı.

- **Kaynak:** <https://registry.khronos.org/glTF/specs/2.0/glTF-2.0.html>


#### [yuksek · haftalar] Geometry Nodes ile modüler kit — ama glTF ihracatından önce MUTLAKA Realize Instances

Blender kılavuzu: instance'lar gerçek geometri değildir; 'Realize Instances' düğümü onları benzersiz geometriye çevirir (bellek maliyeti artar ama sonraki düğümler her kopyayı ayrı düzenleyebilir). Oyun motoru boru hatlarıyla ilgili bilinen tuzak: glTF ihracatçısı Geometry Nodes instance'larını DIŞA AKTARMAZ — önce realize edilmeli. Modüler bina üretiminde yaygın desen: basit bir hacim modellenir, yüzlere material ID atanır (duvar tipleri), sonra yüz normali/alanı/material ataması baz alınarak modüler parçalar instance edilir. Bizim için bu, bibo-bash'in sokak kaosu ve bibo-dash'in sonsuz koşu şeridi için sonsuz çeşitlilikte AMA tek stilde parça üretmenin yolu: parça kütüphanesi tek palet üstünde olduğu sürece üretilen her yeni bina otomatik uyumlu olur.


- **Eşik:** Oyun başına tek bir .blend kit dosyası, en az 40 modüler parça. Üretilen her varyantta: malzeme sayısı tam olarak 1, üçgen sayısı <= 1500 (ölçtüm: mevcut Kenney binaları 1024-1616 üçgen bandında), ihracat sonrası yeniden içe aktarma doğrulaması ZORUNLU (instance kaybı sessizdir).

- **Bizde:** Depoda hiç .blend kit yok; 2434 GLB indirilmiş hazır varlık. Yeni bir bina gerektiğinde ya indiriyoruz (yeni bir paket = yeni bir stil) ya hiç yapmıyoruz.

- **Godot:** Üretilen GLB'ler games/<oyun>/assets/models/generated/ altına; Godot'ta MultiMeshInstance3D ile yerleştirme. DİKKAT (hafıza): MultiMesh ışık alan yüzeyde okunurluğu bozuyor — önce gölge çizdiren unshaded yüzeylere bak.

- **Kaynak:** <https://docs.blender.org/manual/en/latest/modeling/geometry_nodes/instances.html>


#### [yuksek · saatler] TUZAK: Blender 4.1'de use_auto_smooth KALDIRILDI — bizde Blender 5.1.1 var, internetten kopyalanan her betik sessizce ölür

Blender geliştirici notları use_auto_smooth ve auto_smooth_angle özelliklerini KIRICI API değişikliği olarak listeliyor; keskinlik artık mesh verisinde değil, bir modifier/operatör ile kontrol ediliyor. Yerine 'Smooth by Angle' adlı bir node group asset geldi; betikte bu, mesh bayrağı set etmek yerine bu node group'u kullanan bir geometry-nodes modifier eklemek demek. Edit modda 'Set Sharpness by Angle' operatörü var. Ayrıca mesh'ler artık custom normal varsa onu her zaman kullanıyor. Bu bizim için somut risk: web'deki toplu-işlem betiklerinin ezici çoğunluğu 3.x döneminden ve use_auto_smooth içeriyor; bizim Blender sürümümüz 5.1.1 (build 2026-04-14). Böyle bir betik hata vermeden çalışır ama normal yumuşatma HİÇ uygulanmaz — tam olarak 'sessiz yol kusuru' sınıfı (hafıza).


- **Eşik:** Yazdığımız her bpy betiğinde: use_auto_smooth/auto_smooth_angle geçişi = 0. Betik sonunda doğrulama: işlenen her mesh'te 'Smooth by Angle' modifier'ı var mı -> %100. Ayrıca her toplu pasın ardından örnek 3 varlık YENİDEN içe aktarılıp üçgen/malzeme sayısı karşılaştırılacak (benim verify.py'de yaptığım gibi).

- **Bizde:** Henüz bpy betiğimiz yok, dolayısıyla henüz bu tuzağa düşmedik — ama ilk betikte düşeceğiz.

- **Godot:** Blender tarafı; Godot'a GLB olarak normal verisi taşınır. Alternatif: normal yumuşatmayı Blender'da hiç yapmayıp Godot'ta ArrayMesh üzerinde değil, doğrudan GLB'nin NORMAL accessor'ına güvenmek — ölçülmedi.

- **Kaynak:** <https://developer.blender.org/docs/release_notes/4.1/modeling/>


#### [yuksek · gunler] Material Maker 1.7 (MIT, Godot 4.5.1 üstünde) — Substance Designer'ın ücretsiz ve BİZE en yakın karşılığı

Material Maker açık kaynak, MIT lisanslı, düğüm tabanlı prosedürel malzeme aracı; 1.6 sürümü uygulamayı Godot Engine 4.5.1'e taşıdı, 1.7 ise 14 Temmuz 2026'da çıktı (Steam'de ilk sürüm; açık kaynak indirmeleri itch.io'dan Windows/macOS/Linux için sürüyor). 1.6 statik PBR malzemeler için glTF ihracatçısı ekledi ve Godot 4 ihracatındaki eksik ORM dokusu hatasını düzeltti; 1.7 Dynamic Sky malzemesi ekledi, export düğümlerinin subgraph içinde kullanılmasına izin verdi. Bizim için kritik uyum noktası: araç Godot ile aynı shader dilini ve aynı renk/gamma davranışını paylaşıyor, yani Material Maker'da gördüğün yüzey Godot'ta aynı çıkar — Substance/Blender zincirinde bu garanti yok. Kurulum zorluğu: düşük (tek dosya uygulama, bağımlılık yok). DOĞRULANAMADI: bazı kaynaklar Godot 4 shader export yolu olduğunu söylüyor ama resmi sürüm notlarında teyit edemedim.


- **Eşik:** Beş temel yüzey (beton, ahşap, kumaş, metal_vurgu, yaprak) tek bir .ptex grafik ailesinden üretilecek; hepsi aynı 3 gürültü düğümü ve aynı renk rampasını paylaşacak. Çıktı: 512×512 albedo + ORM, mobil bellek bütçesi varlık başına <= 1 MB.

- **Bizde:** Depoda 0 adet .tres, 40 adet .gdshader var ve 0 adet .gdshaderinc — yani paylaşılan shader parçası yok. Prosedürel doku üretim aracımız hiç yok; 2B oyunlarda png sayısı 9-12, her şey kodla çiziliyor.

- **Godot:** Material Maker'ın ürettiği PNG'ler doğrudan StandardMaterial3D'ye bağlanır (GL Compatibility uyumlu). Shader olarak değil DOKU olarak almak önemli — hafızadaki 'malzeme dönüşümü körleştirir' tuzağı (ShaderMaterial'e geçince mesafe kesmesi 7838'den 2148'e düşmüştü).

- **Kaynak:** <https://github.com/RodZill4/material-maker/releases>


#### [yuksek · gunler] Mocap lisans matrisi NET: Mixamo evet, CMU evet (satma yok), AMASS HAYIR

(1) MIXAMO — Adobe'nin resmi SSS'i karakterleri ve animasyonları kişisel, TİCARİ ve kâr amacı gütmeyen projelerde telifsiz (royalty free) kullanılabilir diyor. Tek ciddi kısıt yeniden dağıtım: ham karakter/animasyon verisini tek başına satmak veya dağıtmak yasak; bir oyunun içine gömülü göndermek serbest. Not: Enterprise/Federated ID'ler için kullanılamıyor ve Çin'de sunulmuyor. (2) CMU Graphics Lab Motion Capture Database — resmi bildirim veriyi araştırma projelerinde ücretsiz kılıyor ve ticari kullanıma da izin veriyor, tek kısıt veriyi dönüştürülmüş hâlde bile doğrudan YENİDEN SATMAK; yayın yapanlardan atıf ve bildirim isteniyor. DİKKAT: aynaların lisansı farklı olabiliyor — 4TU.ResearchData'daki FBX dönüşümü CC BY-NC 4.0 (ticari değil), HuggingFace aynası CC-BY-4.0 diyor; indirilen her aynanın kendi lisansı ayrıca kontrol edilmeli. (3) AMASS — açıkça ticari olmayan bilimsel araştırma lisansı; ticari ürüne dahil etmek, ticari hizmette kullanmak veya ticari amaçla başka eser üretmek YASAK; ticari lisans için ps-licensing@tue.mpg.de. AMASS CMU verisini içeriyor ama AMASS'ın kendi kısıtı bağlayıcı — yani CMU'yu AMASS üzerinden değil, CMU'dan almak gerekir.


- **Eşik:** docs/THIRD_PARTY_CC0_ASSETS.md'ye animasyon satırları eklenecek: kaynak, sürüm, indirme tarihi, lisans metninin yerel kopyası, ticari kullanım evet/hayır. AMASS kaynaklı dosya sayısı: 0 (kapıda grep ile denetlenecek).

- **Bizde:** Depoda hiç mocap yok; animasyon 6-28 create_tween çağrısı. Yani henüz lisans riski yok ama bu alana girerken ilk hata AMASS indirmek olurdu.

- **Godot:** Mixamo FBX -> Blender -> GLB (AnimationLibrary) -> Godot BoneMap retargeting. Mixamo'nun kendi iskeleti SkeletonProfileHumanoid otomatik eşlemesiyle uyumlu (İngilizce kemik adları).

- **Kaynak:** <https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html>


#### [yuksek · gunler] sfxr (MIT) ve Bfxr2 (MIT) algoritmaları — generate_bibo_audio.py'nin üstüne konacak hazır parametre uzayı

DrPetter'ın sfxr'ının kaynak kodu açık ve MIT özgür yazılım lisansı altında; 'istediğiniz her şey için kullanmakta özgürsünüz'. Bfxr, sfxr tabanlı açık kaynak bir araç; orijinal Flash/AIR deposu Apache License 2.0, ama Bfxr'ın yerini alan JavaScript yeniden yazımı bfxr2 MIT lisanslı. Diğer portlar: FigBug/bfxr C++ BSD-3-Clause, agateau/sfxr-qt MIT. Python portu bu aramada çıkmadı (doğrulanamadı) — ama algoritma zaten küçük: dalga biçimi (square/saw/sine/noise) + zarf (attack/sustain/punch/decay) + frekans slide/delta-slide + vibrato + arpej + LPF/HPF + rezonans + faz ofseti + repeat speed. Bizim generate_bibo_audio.py'de env(), voice(), chirp(), loopify(), noise_shaped() fonksiyonları ZATEN bu ailenin yarısını kuruyor (185 satır, numpy ile 44.1kHz mono, ffmpeg ile ogg). Eksik olan: sfxr'ın parametre UZAYI ve o uzayda tohum (seed) ile üretim — yani 'aynı aileden sonsuz varyant' yeteneği.


- **Eşik:** Tek bir umuty_sfx_params.json: oyun başına en fazla 6 ses AİLESİ (vurgu, toplama, hata, zafer, UI, ayak sesi), her aile için sabit dalga biçimi + sabit filtre + yalnız 3 serbest parametre (pitch ±2 yarım ton, decay ±%15, seed). Varyant üretimi: aile başına >= 8. Hedef: sekiz oyunda toplam ayrı SFX ailesi sayısı <= 12 (bugün: ölçülmedi, ama 1381 ogg dosyası var).

- **Bizde:** ogg sayıları: okey-classic 371, bibo-market 271, aurora-2048 258, bibo-bash 200, card-royale 162, bibo-dash 55, bibo-tumble 48, night-hunt 16 = 1381 dosya. 0 adet .tres yani paylaşılan ses kütüphanesi kaynağı yok. generate_sfx_variants.py (212 satır) ve generate_night_hunt_audio.py (348 satır) var ama ortak bir parametre uzayı yok — her oyun kendi sesini kendi betiğinde kuruyor.

- **Godot:** Godot'ta AudioStreamRandomizer ile tek düğümden varyant seçimi; ses yolları (Bus) hiyerarşisi docs/STUDYO_STANDARDI.md'deki karma hiyerarşisine bağlanır. Üretim sonrası ZORUNLU: --headless --import (hafıza: bir ses işi bayat içe aktarma yüzünden tamamen kaybolmuştu).

- **Kaynak:** <https://www.drpetter.se/project_sfxr.html>


#### [yuksek · haftalar] SuperCollider NRT (-N) — müziği headless, gerçek zamandan hızlı render etmenin resmi yolu

SuperCollider belgeleri: sunucu -N anahtarıyla başlatılırsa gerçek zamansız (NRT) kipte çalışır; 'olabildiğince hızlı veya gerektiği kadar yavaş' işler, yalnızca iş yüküne bağlıdır, ağ bağlantısı yoktur, çalışırken etkileşim yoktur ve komutları hazırlanmış bir OSC skor dosyasından alır. Belgelenen render yolu Score sınıfıdır: 'Score:-recordNRT' metodu çıktı yolunu, header/sample formatlarını, sunucu seçeneklerini ve süreyi alır ve NRT sunucu sürecini kendisi başlatır. Tam komut satırı (skor dosyası, çıktı yolu, örnek format argümanları) bu sayfada verilmiyor — recordNRT üzerinden gitmek gerekiyor. Lisanslar bu aramada resmi kaynaktan TEYİT EDİLEMEDİ: SuperCollider'ın GPL, Sonic Pi'nin MIT, Strudel'in AGPL olduğu bilgisi arama sonuçlarında 'kendi bilgim, doğrulayın' notuyla verildi — kullanmadan önce depolardan teyit şart. Strudel tarayıcıda Web Audio/Tone.js üzerinde çalışıyor ve OSC destekliyor, yani çıktıyı SuperCollider'a yönlendirmek mümkün.


- **Eşik:** Sekiz oyun için TEK bir müzik kimliği: ortak tempo ızgarası (ör. 120 BPM), ortak akort (A=440), ortak armonik dağarcık (tek mod), oyun başına yalnız enstrüman katmanı değişir. Render: 2 dakikalık parça <= 20 s CPU. Mevcut 6 ayrı Kevin MacLeod parçasının yerini alacak kendi parça sayısı: >= 8.

- **Bizde:** Müzik 6 ayrı Kevin MacLeod parçası (CC-BY) + Kenney jingle'ları + kendi prosedürel sesimiz — üç ayrı kaynak, üç ayrı tempo/akort/mix dünyası. Bu, sahibin 'her biri bağımsız' şikâyetinin ses tarafındaki tam karşılığı. tools/assets/muzik.py var ama ortak kimlik tanımı yok.

- **Godot:** Render edilen ogg'lar AudioStreamPlayer + AudioStreamInteractive ile katmanlanır. Ses ölçüm tuzakları hafızası geçerli: LUFS'ta kanal TOPLAMA (ortalama değil), kendi DSP'ni ffmpeg ebur128 ile doğrula, Vorbis aşımına dikkat.

- **Kaynak:** <https://doc.sccode.org/Guides/Non-Realtime-Synthesis.html>


#### [yuksek · saatler] ffmpeg filtre zincirleri — varyant üretiminin bedava ve bizde KURULU yolu (ffmpeg 9.0.1)

Resmî filtre belgeleri: 'atempo' perdeyi değiştirmeden tempoyu değiştirir, 'asetrate' perde ve hızı birlikte kaydırır; ikisi birlikte kullanılır (örn. asetrate=44100*3/4,atempo=4/3 süreyi koruyarak karakter değiştirir). atempo aralığı [0.5, 100.0]; 2'nin üstünde örnek atlar, bu yüzden büyük çarpanlarda zincirlenir (atempo=2.0,atempo=3.0). 'aecho' gecikme/sönüm listeleri alır: kısa gecikme metalik-robotik renk (aecho=0.8:0.88:6:0.4), uzun gecikme mekân/açık hava yankısı (aecho=0.8:0.9:1000:0.3). 'rubberband' perde ve tempoyu BAĞIMSIZ değiştirir ama derlemede librubberband gerekir. 'afftfilt' frekans alanında keyfi ifade uygular. Filtre sırası önemli: kayıpsız işlem kayıplı işlemden ÖNCE gelmeli, aksi hâlde sinyal bozulur. Toplu varyant üretimi için hazır bir reçete kaynaklarda YOK — bunu kendimiz yazacağız (bizde generate_sfx_variants.py zaten var, 212 satır).


- **Eşik:** Varyant parametre bandı SABİT ve kayıtlı olacak: pitch ±2 yarım ton (asetrate çarpanı 0.891-1.122), tempo ±%5, aecho gecikmesi oyun-mekânına göre 3 sabit değerden biri (iç mekân 25 ms, sokak 120 ms, açık alan 400 ms). Aynı mekândaki TÜM seslerin aynı aecho değerini kullanması: %100.

- **Bizde:** ffmpeg 9.0.1 kurulu. generate_sfx_variants.py pitch türevleri üretiyor ama mekân (reverb/echo) kimliği hiç yok — bu yüzden iç mekânda çalan ses ile sokakta çalan ses aynı 'oda'da duyuluyor. Ses tarafındaki 'bağımsızlık' hissinin ikinci kaynağı bu.

- **Godot:** Alternatif/tamamlayıcı: Godot'un kendi AudioEffectReverb'ünü Bus üzerinde kullanıp mekânı ÇALIŞMA ZAMANINDA uygulamak — o zaman tek kuru ses yeterli olur, dosya sayısı 1381'den çok aşağı iner. Hangisinin ucuz olduğu mobilde ÖLÇÜLMELİ.

- **Kaynak:** <https://manpages.debian.org/unstable/ffmpeg/ffmpeg-filters.1.en.html>


#### [yuksek · saatler] MAĞAZA POLİTİKASI — NET CEVAP: Google Play'in AI politikası bizi KAPSAMIYOR; Apple'ın AI maddesi hiç yok

Google Play'in resmî 'AI-Generated Content' politikası sayfasını okudum. Kapsam: metin/ses/görsel prompt girdisinin herhangi bir birleşiminden AI içerik ÜRETEN uygulamalar — AI sohbet etkileşimi merkezi özellik olan metin-metin chatbot'lar; metin/ses/görsel-görsel AI görsel üreten uygulamalar; gerçek kişilerin ses/video kaydını AI ile oluşturan uygulamalar. Gerekenler: geliştirici üretken AI uygulamasının saldırgan içerik üretmemesini sağlamakla yükümlü ve diğer Geliştirici Politika Merkezi kuralları geçerli. KAPSAM DIŞI: 'yalnızca AI üretimi içeriği barındıran ve AI ile içerik üretemeyen uygulamalar' hariç tutulmuş. Sayfada AI üretimi SANAT VARLIKLARININ beyanı veya etiketlenmesi HİÇ GEÇMİYOR; etiketlemeden hiç söz etmiyor ve geliştirme sırasında kullanılan AI araçlarına değinmiyor. Bizim oyunlarımız kullanıcıya üretim yapmıyor — AI yalnızca BİZİM üretim aracımız — dolayısıyla politika kapsamı dışındayız. Apple App Store Review Guidelines'ın tamamını taradım: üretken AI'ya ayrılmış bölüm YOK; tek açık AI referansı 5.1.2(i) (kişisel verinin üçüncü taraf AI ile paylaşımının açıkça bildirilmesi ve açık izin). Bizi ilgilendiren asıl maddeler 4.1 Copycats ('Kendi fikirlerinizi bulun... başka bir uygulamanın adında veya arayüzünde küçük değişiklikler yapıp kendinizinmiş gibi sunmayın'), 4.2 Minimum Functionality ve 4.3(b) Spam ('zaten yaygın olarak bulunandan ayırt edilemeyen uygulamalar göndermeyin'). ÖNEMLİ UYARI: bu iki sayfa dışındaki üçüncü taraf bloglar 'zorunlu AI etiketi', 'Play Console AI varlık beyanı', 'ihlalde 7-14 gün' gibi iddialar yapıyor — hiçbirini resmî kaynaktan doğrulayamadım, DOĞRULANAMADI sayın.


- **Eşik:** Oyunlarımızda kullanıcıya açık AI üretim özelliği: 0 (varsa politika kapsamına gireriz ve uygulama içi raporlama eklemek gerekir). Mağaza gönderiminden önce bu iki resmî sayfanın yeniden okunma tarihi docs/LEGAL_IP_CHECK.md'de kayıtlı ve 90 günden eski olmayacak.

- **Bizde:** docs/LEGAL_IP_CHECK.md'de AI politikası bölümü yok. Hafızadaki 'hukuki riskler' notu zaten asıl riskin teknik değil hukuki olduğunu söylüyor.

- **Kaynak:** <https://support.google.com/googleplay/android-developer/answer/14094294>


#### [yuksek · saatler] ÜRETİM MCP'si (creative_generate_*) — ticari kullanım hakkı PLANA bağlı, ücretsiz katmanda YOK

Bu oturumda bağlı olan creative_generate_image / creative_generate_video / creative_generate_speech / creative_design_voice araçları ElevenLabs tarafında çalışıyor. ElevenCreative Terms'e göre çıktı yalnızca planın ticari kullanıma izin verdiği yerde ticari olarak kullanılabilir. Resmî TTS SSS'i: kullanıcı ürettiği sesin sahipliğini korur, ancak TİCARİ KULLANIM HAKLARI yalnızca ücretli planlarda mevcuttur; ücretsiz plan ticari lisans içermez ve atıf eklemek bunu değiştirmez. Üçüncü taraf rehberler iki ek nokta söylüyor (DOĞRULANAMADI, resmî metinden teyit edilmedi): (a) sonradan yükseltme geriye dönük lisans vermiyor olabilir — ücretsizken üretilen dosyayı ücretli planda YENİDEN üretmek güvenli yol; (b) ücretli dönemde üretilen içerik abonelik bittikten sonra da süresiz ticari kullanılabilir. Ses klonlamada girdi materyalinin hakları ayrıca gerekiyor.


- **Eşik:** Depoya giren her MCP-üretimi varlık için docs/ASSET_SOURCE_MATRIX.md satırı: üretim tarihi, o tarihteki plan adı, ticari hak evet/hayır. Ücretsiz planda üretilmiş ve depoda duran dosya sayısı: 0.

- **Bizde:** Henüz MCP ile üretilmiş varlık depoda yok. Bu araçla üretime başlamadan ÖNCE plan durumunun doğrulanması gerekiyor — aksi hâlde yüzlerce dosya üretip hepsini atmak gerekebilir.

- **Kaynak:** <https://elevenlabs.io/creative-terms>


#### [yuksek · gunler] ÖLÇÜLDÜ: ölçek tutarsızlığı — bibo-dash'te medyanın 221 katı bir varlık var

Her GLB'nin POSITION accessor min/max değerlerinden ham mesh uzayındaki en büyük uzanımı hesapladım (/private/tmp/claude-501/-Volumes-ZA-Umuty/639579a3-92de-43d4-a7a1-ee3caa8e174b/scratchpad/glbscan3.py). Sonuçlar (min / p10 / medyan / p90 / max): bibo-bash 0.109 / 0.427 / 1.0 / 4.2 / 8.0 (p90/p10 = 9.8×); bibo-dash 0.074 / 1.0 / 1.0 / 2.747 / 221.396; bibo-market 0.386 / 1.0 / 1.0 / 1.483 / 8.0 (p90/p10 = 1.5×); bibo-tumble 0.109 / 0.281 / 1.0 / 1.398 / 8.0 (p90/p10 = 5.0×). UYARI: bu ham mesh uzayı ölçüsüdür, sahne düğümü ölçeği bunu düzeltiyor olabilir — düğüm dönüşümleriyle birlikte yeniden ölçülmeli. Yine de desen açık: bibo-market (p90/p10 = 1.5) tutarlı, bibo-bash (9.8) ve bibo-tumble (5.0) değil. Ölçek tutarsızlığı stilize oyunda doğrudan 'bu buraya ait değil' hissi üretir, çünkü kalınlık/bevel/doku yoğunluğu ölçekle birlikte ölçeklenir.


- **Eşik:** Oyun başına p90/p10 ham uzanım oranı <= 2.0 (bugün: 9.8 / 2.7 / 1.5 / 5.0). Dünya ölçeği sözleşmesi: 1 Blender birimi = 1 metre, karakter boyu 1.7-1.9 m, bevel genişliği SABİT 4 mm (ölçeğe göre değişmez — çünkü değişirse köşe vurgusu varlıktan varlığa farklı okunur).

- **Bizde:** Ölçek sözleşmesi yazılı değil, denetlenmiyor. Varlıklar 14+ ayrı pakettten geldiği için her paketin kendi ölçeği geçerli.

- **Godot:** _post_import() içinde AABB okunup hedef banda normalize edilebilir; veya Blender toplu pasında matrix_world ile ölçüp obj.scale ayarlanıp uygulanır (bu ölçüldü: pas başına 0.118 s).

- **Kaynak:** <https://docs.blender.org/manual/en/latest/modeling/geometry_nodes/instances.html>


#### [orta · saatler] Quixel Mixer KAPANDI (Şubat 2026) — boru hattını onun üstüne kurmayın; ArmorPaint'in ücretsizliği belirsiz

Epic, Quixel Mixer'ın son sürümü 2023.1'i Şubat 2026'da yayınladı. Güncelleme Mixer'ın çevrimdışı çalışmasını sağlıyor ama yeni özellik eklemiyor: gelecek güncelleme olmayacak, ürün desteği bitti, tüm çevrimiçi işlevsellik kaldırıldı. ArmorPaint için kaynaklar çelişiyor — Meshy 'ücretsiz (kendin derlersen) veya tek seferlik 19 dolar' diyor, AlternativeTo 'Ücretli ve Açık Kaynak' olarak listeliyor; açık kaynak derlemenin ücretsiz olup olmadığı bu kaynaklardan NETLEŞMİYOR (doğrulanamadı). Pratik sonuç: 2026'da ücretsiz ve sürdürülen tek ciddi prosedürel malzeme aracı Material Maker.


- **Eşik:** Boru hattımızda desteklenmeyen/terk edilmiş araç sayısı: 0. Her araç için son sürüm tarihi docs/TOOLING_PIPELINE.md'de kayıtlı olacak ve 6 aydan eski ise bayrak kalkacak.

- **Bizde:** docs/TOOLING_PIPELINE.md var ama araçların yaşam döngüsü durumu izlenmiyor.

- **Godot:** Doğrudan karşılığı yok; araç seçimi kararı.

- **Kaynak:** <https://www.cgchannel.com/2026/02/quixel-mixer-has-been-discontinued-get-the-final-version-for-free/>


#### [orta · saatler] Retargeting eklentisi satın almaya GEREK YOK — Godot tarafında yapmak Blender 5 uyumluluk riskini tamamen atlar

Auto-Rig Pro ücretli: Lite 25 dolar, Full 50 dolar (Superhive/Blender Market), ücretsiz sürümü yok; bir kaynak 29.09.2026 itibarıyla 50 dolar ve Blender 5.2'ye kadar destek diyor. Rokoko Blender eklentisi ÜCRETSİZ ve her mocap verisini her rig'e retarget edebiliyor, Mixamo/UE4 Mannequin/UE5 Manny ön ayarları var — ANCAK ana uyarı şu: eklenti en son Blender sürümüyle tam çalışacak şekilde henüz güncellenmemiş. Bizde Blender 5.1.1 kurulu, yani bu risk doğrudan bizi vuruyor. Rigify Blender ile birlikte geliyor ve ücretsiz ama elle rig. Sonuç: 50 dolar harcamak yerine retargeting'i Godot'un YERLEŞİK BoneMap sistemine taşımak hem bedava hem sürüm riski yok (bkz. ayrı bulgu).


- **Eşik:** Harcanan eklenti bütçesi: 0 TL. Blender'a bağımlı retargeting adımı sayısı: 0 (tüm retargeting Godot import'unda). Ayak kayması ölçütü: 'Normalize Position Tracks' açıkken farklı boylu iki karakterde ayak teması kare sayısı farkı <= 2 kare.

- **Bizde:** Hiç retargeting yok; Blender eklentisi de yok. Karar henüz verilmemiş — bu yüzden şimdi doğru yolu seçme şansımız var.

- **Godot:** docs/godotengine.org retargeting_3d_skeletons; Blender yalnızca FBX->GLB dönüştürücü olarak kullanılır, rig mantığına hiç karışmaz.

- **Kaynak:** <https://addons.cgdive.com/tools/rokoko-addon>


#### [dusuk · gunler] AI 3B üretimi: TRELLIS MIT (serbest), Hunyuan3D Community License (AB/BK/Güney Kore HARİÇ)

Microsoft TRELLIS ve TRELLIS.2 MIT lisanslı ve ticari kullanımda koşulsuz olarak tanımlanıyor; TRELLIS.2 4B parametreli, bir satıcı tek 24GB GPU'da 20 saniyenin altında 1536 çözünürlüklü varlık ürettiğini söylüyor, orijinal TRELLIS için asgari 16 GB VRAM veriliyor. Tencent Hunyuan3D'nin 2.x ve sonraki açık sürümleri Community License kullanıyor: bir rehbere göre AB, Birleşik Krallık ve Güney Kore'de geçerli DEĞİL; bu bölgeler dışında ve 1M MAU altında ticari kullanıma izin veriyor. TripoSR ve Stable Fast 3D MIT veya MIT'e yakın; SPAR3D, Stability Community License ile kuruluş 1M dolar yıllık gelire ulaşana kadar ticari olarak ücretsiz. UYARI: bu kaynakların hepsi satıcı blogu veya SEO rehberi, birincil lisans metni görülmedi — depoların LICENSE dosyaları okunmadan hiçbir model kullanılmamalı (DOĞRULANAMADI). Bizim için pratik değerlendirme: AI 3B çıktısı stilize/düşük poligon paletimize UYMAZ (fotogerçekçi, yüksek poligon, kendi dokusu), yani 'olmayanı üretmek' için en kötü araçlardan biri. Geometry Nodes kit + palet dokusu yolu hem bedava hem stil-tutarlı.


- **Eşik:** AI 3B kullanılacaksa: çıktı önce decimate ile <= 1500 üçgene, sonra umuty_palette.png'ye yeniden UV'lenmiş olacak, kendi dokusu SİLİNECEK. Bu üç pastan geçmemiş AI 3B varlık sayısı: 0. Hunyuan3D kullanımı: 0 (AB kullanıcısı riskinden dolayı).

- **Bizde:** Hiç AI 3B kullanılmıyor. İyi — çünkü stilimize uymazdı.

- **Kaynak:** <https://www.3daistudio.com/state-of-ai-3d-generation-2026>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Material Maker 1.7](https://github.com/RodZill4/material-maker/releases) | MIT | evet | Düğüm tabanlı prosedürel PBR malzeme üreteci. 1.6 ile Godot Engine 4.5.1'e taşındı, statik PBR için glTF ihracatçısı ve  | Prosedürel yüzey — Godot ile AYNI motor üstünde çalıştığı için renk/ga | bibo-bash, bibo-dash, bibo-market, bibo-tumble (3B |
| [sfxr (DrPetter)](https://www.drpetter.se/project_sfxr.html) | MIT | evet | Klasik prosedürel SFX üretecinin kaynak kodu ve parametre uzayı: dalga biçimi, attack/sustain/punch/decay zarfı, frekans | 8-bit/arcade ses ailesi — bizim mevcut Kenney Interface/Impact sesleri | Sekiz oyunun tamamı (UI ve etkileşim sesleri) |
| [Bfxr2](https://github.com/increpare/bfxr2) | MIT | evet | sfxr'ın genişletilmiş JavaScript yeniden yazımı; sfxr'ın üstüne ek dalga biçimleri ve karıştırma. Eski Flash/AIR Bfxr de | sfxr ile aynı aile; ek dalga biçimleri aynı parametre uzayı içinde kal | night-hunt (nişancı geri bildirimi), card-royale ( |
| [CMU Graphics Lab Motion Capture Databa](http://mocap.cs.cmu.edu/) | Serbest kullanım; veriyi (dönüştür | evet | Yürüme, koşma, zıplama, dövüş, düşme dahil geniş insan mocap arşivi. Bizim dört 3B oyunumuzun ihtiyacı olan temel hareke | Gerçekçi insan hareketi — stilize karakterlerimize uyması için zamanla | bibo-bash, bibo-dash, bibo-tumble (karakter hareke |
| [Mixamo (Adobe)](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html) | Adobe Mixamo şartları — kişisel, t | evet | Hazır retarget edilmiş karakter animasyonları, İngilizce standart kemik adlarıyla — Godot'un SkeletonProfileHumanoid oto | Yarı-gerçekçi insan hareketi; CMU'ya göre daha temizlenmiş ve döngüye  | bibo-bash, bibo-dash, bibo-tumble (umuty_motion An |
| [SuperCollider (NRT kipi)](https://doc.sccode.org/Guides/Non-Realtime-Synthesis.html) | GPL (doğrulanamadı — depodan teyit | dogrulanamadi | Gerçek zamansız sentez: sunucu -N anahtarıyla başlar, hazırlanmış OSC skorundan komut alır, gerçek zamandan hızlı render | Algoritmik müzik — tek tempo ızgarası, tek akort ve tek mod üstünde se | Sekiz oyunun tamamı (müzik kimliği) |
| [ffmpeg 9.0.1 ses filtreleri (bizde KUR](https://manpages.debian.org/unstable/ffmpeg/ffmpeg-filters.1.en.html) | LGPL/GPL (derlemeye göre) | evet | atempo (perdeyi bozmadan tempo, [0.5,100], 2 üstünde zincirle), asetrate (perde+hız birlikte), aecho (gecikme/sönüm list | Mekân akustiği ve varyant üretimi — 'tek mekân akustiği' kuralının uyg | Sekiz oyunun tamamı |
| [TRELLIS / TRELLIS.2 (Microsoft)](https://www.3daistudio.com/state-of-ai-3d-generation-2026) | MIT (satıcı blogundan; birincil LI | dogrulanamadi | Görsel-3B üretim modeli; TRELLIS.2 4B parametre, bir satıcı tek 24GB GPU'da <20 s'de 1536 çözünürlüklü varlık diyor, ori | Fotogerçekçi / yüksek poligon / kendi dokusuyla gelir — bizim stilize  | Hiçbiri (önerilmiyor) |

### Bütünlük kuralları (denetlenebilir)

- TEK YÜZEY AİLESİ KURALI — oyun başına en fazla 8 ayrı malzeme ADI ve en fazla 3 ayrı doku görüntüsü bulunabilir. Denetim: scripts/check_asset_tooling.py'ye GLB JSON yığınını ayrıştıran bir pas eklenir (kod hazır: scratchpad/glbscan.py), oyun başına distinct_materials ve distinct_images sayılır. Bugünkü değerler kapıya BAŞLANGIÇ olarak yazılır (87/112/69/56 ve 20/10/9/8) ve her commit'te ARTIŞ hatadır.
- METALİK YASAĞI — metallicFactor >= 0.5 olan malzeme sayısı 0 olmalıdır; istisna yalnız docs/ içinde adı adı listelenmiş en fazla 40 malzemedir. Denetim: GLB taraması + Godot sahne taraması, ikisi de. Bugün 1521 ihlal var; kapı kırmızı başlar ve sayı yalnız düşebilir.
- UNLIT YASAĞI — KHR_materials_unlit veya SHADING_MODE_UNSHADED kullanan 3B malzeme sayısı 0 olmalıdır (UI/billboard katmanı hariç, o da ayrı klasörde). Bugün 37 ihlal.
- TEK İHRACATÇI KURALI — depoya giren her yeni GLB, bizim Blender 5.1.1 toplu pasımızdan geçmiş olmalı, yani asset.generator alanı 'Khronos glTF Blender I/O v5.1.x' olmalıdır. Denetim: generator sayımı; bugün 5 ayrı üretici var (UnityGLTF 1449, UniGLTF-1.27 670, Blender I/O 5.1.19 190, UniGLTF-1.24 124, Blender 4.5.48 1), hedef tek üretici.
- ÖLÇEK SÖZLEŞMESİ — 1 birim = 1 metre; oyun başına ham uzanım p90/p10 oranı <= 2.0; bevel genişliği tüm varlıklarda sabit 4 mm. Denetim: glbscan3.py'nin kapıya bağlanması. Bugün: 9.8 / 2.7 / 1.5 / 5.0.
- TEK PALET KURALI — albedo rengi yalnız umuty_palette.png'den gelebilir; hiçbir malzeme baseColorFactor ile palet dışı renk tanımlayamaz. Denetim: baseColorFactor değerlerinin palet swatch merkezlerine en yakın mesafesi <= 2/255. Bugün palet atlası kullanım oranı %37 (1410/3846), hedef >= %90.
- TEK HAREKET KÜTÜPHANESİ — dört 3B oyun tek bir umuty_motion AnimationLibrary'den beslenir; oyun-özel animasyon dosyası sayısı 0. Denetim: AnimationPlayer'ların kullandığı kütüphane adlarının sayımı. Bugün AnimationTree sekiz oyunda da sıfır, animasyon 6-28 create_tween çağrısında — yani kural bugün %0 karşılanıyor.
- TEK MEKÂN AKUSTİĞİ — her ses, çaldığı mekânın üç sabit akustik profilinden (iç 25 ms / sokak 120 ms / açık 400 ms) birini kullanır; aynı mekândaki iki sesin farklı profil kullanması hatadır. Denetim: ses dosyası adlandırma şeması + Bus ataması taraması.
- TEK MÜZİK KİMLİĞİ — sekiz oyunda tek tempo ızgarası, tek akort, tek mod ailesi; oyun yalnız enstrüman katmanını değiştirir. Denetim: her müzik dosyasının BPM'i ve kök notası metadata'da kayıtlı, sapma hatadır. Bugün 3 ayrı kaynak (6 Kevin MacLeod parçası + Kenney jingle + kendi üretimimiz) ve sıfır kimlik tanımı.
- KAYNAK DOSYAYA DOKUNMA — stil dayatması EditorScenePostImport._post_import() içinde yapılır, GLB kaynakları değiştirilmez. Böylece Kenney/Quaternius güncellemesi işimizi silmez. Denetim: games/*/assets/models/ altındaki GLB'lerin md5'leri kilitlenir, değişiklik ancak bilinçli bir toplu pasla ve kayıtla olur.
- BAYAT İÇE AKTARMA KAPISI — varlık üreten/değiştiren her betik, sonunda 'godot --headless --import' koşmak ZORUNDADIR ve koştuğunu log'a yazmalıdır. Denetim: betik çıktısında import satırı yoksa kapı kırmızı. (Hafıza: bir ses işi tamamen bu yüzden kaybolmuştu.)
- SHADERMATERIAL FRENİ — hiçbir toplu pas StandardMaterial3D'yi ShaderMaterial'e ÇEVİREMEZ. Stil dayatması StandardMaterial3D özellikleri üzerinde yapılır; shader gerekiyorsa next_pass olarak eklenir. Denetim: dönüşümden önce/sonra mesafe kesmesi (distance_fade) ve gölge çizen yüzey sayısı karşılaştırılır, düşüş hatadır. (Hafıza: bash'te mesafe kesmesi 7838'den 2148'e düşmüştü.)
- KAPSAMA SAYACI — her kapı yalnız 'geçti/kaldı' değil, 'KAÇ ADAYIN kaçını ölçtüm' sayısını da basmak zorundadır. Sıfır aday ölçen yeşil kapı kırmızı sayılır. (Hafıza: ölçüm güvenilirliği — en sinsi tuzak '✓ ama sıfır şey ölçüldü'.)
- DESEN TARAMASI — bu bulgulardan herhangi biri bir oyunda düzeltildiğinde, aynı desen diğer yedi oyunda da aranacak ve sonuç sayıyla rapor edilecek.

### Önerilen sıra

1. 1) (SAATLER — en yüksek etki/maliyet oranı) Metalik düzeltmesi. EditorScenePostImport betiği yaz: tüm StandardMaterial3D'lerde metallic=0.0, roughness=clamp(r, 0.55, 0.95), SHADING_MODE_UNSHADED -> PER_PIXEL. Dört 3B oyunun import varsayılanına bağla. Ölçüm: 1521 metalik malzeme -> 0; ham oynanış karesinde koyu piksel %37-51 -> hedef <= %15. Bu TEK iş, rakiplerle aramızdaki en büyük ölçülmüş farkı kapatıyor.
2. 2) (SAATLER) Kapıyı kur: glbscan.py + glbscan2.py + glbscan3.py'yi scripts/check_asset_tooling.py'ye bağla. Oyun başına distinct_materials, distinct_images, metalik sayısı, unlit sayısı, p90/p10 ölçek oranı bas — ve MUTLAKA 'kaç adayın kaçı ölçüldü' sayacını bas. Bugünkü değerler başlangıç çizgisi olur, artış hata sayılır.
3. 3) (SAATLER) Lisans matrisini genişlet: docs/ASSET_SOURCE_MATRIX.md'ye ai_kaynakli / uretim_plani / insan_pasi / mocap_lisansi alanları; docs/LEGAL_IP_CHECK.md'ye AI bölümü (Telif Ofisi Part 2 + Thaler cert reddi + Play AI politikası kapsamı + Apple 4.1/4.3). ÜRETİME BAŞLAMADAN önce creative_* MCP'nin plan durumunu doğrula — ücretsiz planda üretilen hiçbir şey ticari kullanılamaz.
4. 4) (GÜNLER) Blender toplu pası yaz ve koş. Ölçülen zincir: import -> ölçek normalize -> decimate(0.6) -> bevel(4 mm, 30°) -> Smooth by Angle node group (use_auto_smooth DEĞİL, Blender 5.1.1) -> tek paylaşılan malzeme -> GLB export -> yeniden içe aktararak DOĞRULA -> godot --headless --import. Ölçülen maliyet: 2434 varlık ≈ 5 dakika tek çekirdekte. Çıktıyı ayrı klasöre yaz, kaynak GLB'lere dokunma.
5. 5) (GÜNLER) Tek palet: umuty_palette.png (1024×1024, 16×16 swatch). Kenney 'colormap' zaten 1410 malzemede kullanılıyor — onu temel al, kalan ~2400 malzemeyi bpy ile swatch merkezlerine yeniden UV'le. Hedef: palet kullanım oranı %37 -> >= %90. Bu adım bittiğinde dört 3B oyun tek bir renk dünyasında olur.
6. 6) (GÜNLER) Material Maker 1.7'yi kur (MIT, Godot 4.5.1 tabanlı, tek dosya). Beş temel yüzeyi (beton, ahşap, kumaş, metal_vurgu, yaprak) TEK grafik ailesinden üret — aynı gürültü düğümleri, aynı renk rampası. Çıktıyı DOKU olarak al, shader olarak değil (ShaderMaterial freni).
7. 7) (HAFTALAR) Hareket bütünlüğü: Mixamo'dan (ticari serbest, yeniden dağıtım yasak) 24 klip al -> Blender'da GLB'ye çevir -> Godot'ta BoneMap + SkeletonProfileHumanoid ile retarget (Rename Bones + Overwrite Axis + Normalize Position Tracks) -> tek umuty_motion AnimationLibrary -> dört 3B oyunda paylaş. Auto-Rig Pro'ya 50 dolar HARCAMA; Rokoko eklentisinin Blender 5 uyumu belirsiz, Godot tarafı bedava ve risksiz.
8. 8) (HAFTALAR) Ses bütünlüğü iki adımda: (a) sfxr/Bfxr2 (MIT) parametre uzayını generate_bibo_audio.py'nin üstüne koy — oyun başına <= 6 ses ailesi, aile başına >= 8 tohumlu varyant; (b) üç sabit mekân akustiği (iç 25 ms / sokak 120 ms / açık 400 ms) — önce Godot Bus reverb ile çalışma zamanında dene, ffmpeg ile pişirmeyi ancak ölçüm ucuz çıkarsa yap. LUFS ölçümünü ffmpeg ebur128 ile doğrula (kanal TOPLAMA, ortalama değil).
9. 9) (HAFTALAR) Müzik kimliği: SuperCollider NRT (-N / Score:-recordNRT) ile sekiz oyun için tek tempo ızgarası, tek akort, tek mod üstünde 8+ parça üret; oyun yalnız enstrüman katmanını değiştirsin. Kevin MacLeod parçalarını kademeli olarak değiştir (CC-BY atıfları kaldırılana kadar docs'ta kalsın).
10. 10) (HAFTALAR) Geometry Nodes modüler kit: bibo-bash sokağı ve bibo-dash şeridi için oyun başına tek .blend, >= 40 parça, tek palet üstünde. Realize Instances'ı glTF ihracatından ÖNCE uygulamayı unutma — yoksa geometri sessizce kaybolur. Bu adım bittiğinde 'olmayanı o kalitede üretmek' artık bir dilek değil, 5 dakikalık bir betik koşusu olur.

---

## RAKİP DERİN İNCELEME — görsel/ses/animasyon ÜRETİM İMZASI, oyun oyun (8 oyunumuz ↔ 15 doğrulanmış rakip)

Bu tur, rakip mağaza sayfalarından 15 oyunun ekran görüntülerini İNDİRİP KENDİ GÖZÜMLE İNCELEDİM ve aynı kareleri depomuzun kendi ölçerleriyle (tools/qa/look.py) + yeni yazdığım imza ölçeriyle sayısallaştırdım. En önemli sonuç NEGATİF ve sahibin teşhisini düzeltiyor: rakip karelerinin %90'ını kaplayan renk sayısı 10–14, bizimki 11–14 — AYNI. Rakiplerin hue ailesi sayısı bizden FAZLA (3,8 vs 2,9). Ekranlar arası palet kayması da bizde daha az (card-royale 57 ekranda 3,01; Travel Town 8 ekranda 4,09). Yani "uyumsuzluk" renk çeşitliliğinden DEĞİL. Ölçülen iki gerçek fark: (1) kenar/eklemlenme yoğunluğu rakip 0,140 — biz 0,085 (1,65×; rakip medyanı 0,143'ü 8 oyunumuzdan yalnız 1'i geçiyor), (2) açık değer bandı rakip %21,8 — biz %6,0 (3,64×). Bütünlüğün asıl taşıyıcısı ise palet değil DEĞİŞMEZLER: rakiplerde tek düğme malzemesi, tek kontur sözleşmesi, tek gölge tipi, tek isim-levhası biçimi, semantik renk rolü var. Bizde bu değişmezlerin dosyası yok: 8 oyunda 2.503 Color() çağrısı, 921 benzersiz sabit renk ve SIFIR .tres kaynağı; 8/8 AnimationTree yok; 0 bus layout; 4/8 oyunda art_director yok; bibo-market kardeş üç bibo oyununun Bangers'ı yerine Baloo2 kullanıyor.


### Bulgular


#### [kritik · gunler] ÖLÇÜLDÜ — Palet genişliği fark DEĞİL; kenar yoğunluğu ve açık değer bandı fark

15 rakip oyunun mağaza görsellerinden 12 oynanış/arayüz karesi indirildi ve aynı betikle ölçüldü. renk90 (karenin %90'ını kaplayan renk sayısı): rakip 10–14 (ort. 12,8), biz 11–14 (ort. 13,0) — fark YOK. hue_ailesi (>%5 kaplayan ton ailesi): rakip ort. 3,8, biz 2,9 — rakipler bizden DAHA ÇOK ton ailesi kullanıyor. Gerçek farklar: kenar yoğunluğu rakip ort. 0,140 (0,078–0,203) / biz 0,085 (0,055–0,145), oran 1,65×; açık bant (luma>0,70) rakip %21,8 / biz %6,0, oran 3,64×; koyu bant (luma<0,25) rakip %28,6 / biz %54,8. Yani kareler bizde daha dar değil, daha KOYU ve daha PÜRÜZSÜZ. Betik: scratchpad/imza.py; ham tablo yanıtın gövdesinde.


- **Eşik:** Oynanış karesinde kenar_yogunlugu ≥ 0,143 (rakip medyanı) VE acik_bant ≥ 0,15. Bugün 8 oyundan kenar eşiğini geçen: 1 (night-hunt 0,145). Açık bant eşiğini geçen: 0.

- **Bizde:** bibo-dash 0,055 · card-royale 0,059 · aurora-2048 0,067 · bibo-tumble 0,077 · bibo-market 0,088 · okey-classic 0,089 · bibo-bash 0,097 · night-hunt 0,145. Açık bant: 0,01–0,10.

- **Godot:** Kenar yoğunluğu: StandardMaterial3D.next_pass'e cull_front + vertex-normal şişirmeli ters kabuk (inverted hull) kontur shader'ı; 2B'de CanvasItemMaterial + Label/LabelSettings.outline_size. Açık bant: WorldEnvironment → Environment.tonemap_exposure + adjustment_enabled ile contrast, ayrıca sahnede en büyük yüzeyin (zemin/tahta) albedo değerini 0,70 üstüne çekmek. Ölçüm kapısı: tools/qa/look.py yanına kenar+bant ölçeri ekle.

- **Kaynak:** <https://play.google.com/store/apps/details?id=io.randomco.travel>


#### [kritik · gunler] bibo-market ← Travel Town: tahta KASTEN düşük kontrast, tüm doygunluk eşyada; her eşyada aynı açık kontur

Travel Town oynanış karesini kendi gözümle inceledim: 8 sütunluk tahta, hücreler iki neredeyse aynı ten tonunda dama deseni (çok düşük kontrast). Tahtadaki ~14 ayrı eşya silueti (flamingo, sera, saksı, balon, fırıldak, çelenk, çapa, salyangoz…) HER BİRİ aynı kalınlıkta krem/beyaz dış konturla kesilmiş ve her birinin altında yumuşak temas gölgesi var. Arka plan boyalı bahçe, ve yapraklar tahtanın ÖNÜNE biniyor (ön plan tıkacı = derinlik). Ölçüm: kenar 0,171 · açık bant 0,62 · koyu bant 0,01 · renk90=10. Bizim bibo-market: kenar 0,088 (1,94× düşük) · açık bant 0,06 (10× düşük) · koyu 0,45.


- **Eşik:** bibo-market oynanış karesinde: tahta zemini luma 0,70–0,85 bandında ve doygunluk ≤0,15; eşya ikonlarının doygunluğu ≥0,45; her eşyada 2–3 px (1080p'de) tek renkli dış kontur, kontur rengi TEK bir değişken; kenar_yogunlugu ≥0,15.

- **Bizde:** bibo-market 343 glb, stylized_surface.gdshader kurulu, ama kontur sözleşmesi yok (next_pass 0 dosya) ve tahta zemini koyu. 145 benzersiz sabit renk.

- **Godot:** Kontur: tek bir outline.gdshader + StandardMaterial3D.next_pass (Compatibility'de çalışır, Decal çalışmaz). Temas gölgesi: her eşyanın altına unshaded, transparent, yazma-kapalı (depth_draw_never) bir QuadMesh blob; Decal YOK. Tahta zemini: tek PanelContainer/MeshInstance3D + Theme'den gelen renk. Ön plan tıkacı: ayrı CanvasLayer (layer=1) üstünde yaprak Sprite2D'leri.

- **Kaynak:** <https://play.google.com/store/apps/details?id=io.randomco.travel>


#### [kritik · gunler] bibo-market ← Merge Mansion + Flambé: TEK düğme ailesi, TEK zamanlayıcı kabı, 12 arayüz öğesi

Merge Mansion ana ekranında saydım: 4 sayaç hapı (seviye rozeti, enerji, altın, elmas) + 8 düğme (ayar, etkinlik takvimi, mektup, albüm, bayrak, görev listesi, ev/oyna, dükkân). TAMAMI aynı malzeme: mavi yuvarlak kare + 3–4 px krem dış çizgi + beyaz glif. İçerik 12 farklı şey, kap TEK. Aynı biçimde 6 ayrı zamanlayıcı kartı (karakter portresi, futbol topu, karnaval çadırı, el feneri…) hepsi AYNI kapta: yuvarlak/oval altın çerçeve + altında krem hap + saat glifi + süre. Flambé (Microfun, Gossip Harbor'ın yayıncısı) aynı dili kullanıyor: gün sayacı, enerji+geri sayım, altın, elmas, dükkân, mavi ayar dişlisi. Kilitli içerik TEK bir muamele ile gösteriliyor: doygunluk düşürülmüş + karartılmış sahne + altın asma kilit.


- **Eşik:** 8 oyunun tamamında: oyun başına en fazla 1 adet StyleBoxFlat düğme ailesi (normal/hover/pressed/disabled 4 varyant) ve en fazla 1 adet sayaç-hapı stili. Theme (.tres) dosyası: bugün 0, hedef 8/8 (her oyunda 1). Arayüzde elle yazılmış add_theme_* çağrısı: hedef 0.

- **Bizde:** 8 oyunda .tres sayısı = 0, Theme kaynağı = 0. Arayüz renkleri GDScript'te sabit: bibo-market 145, card-royale 140, bibo-dash 170 benzersiz renk.

- **Godot:** games/<oyun>/ui/theme.tres (Theme kaynağı) + StyleBoxFlat (bg_color, border_width_*, border_color, corner_radius_*) + LabelSettings.tres (font, font_size, outline_size, outline_color). Theme'i root Control'e ata, alt düğmelerde override bırakma. Kilitli muamele: tek bir ShaderMaterial (grayscale+darken) + tek kilit ikonu sahnesi.

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.everywear.game5>


#### [kritik · gunler] bibo-dash ← Subway Surfers: oynanabilir şerit, karenin EN AÇIK ve EN DOYGUN büyük alanı

Subway Surfers oynanış karesini inceledim: gotik salon teması, mumlar, örtülü mobilyalar — ama koşu zemini turuncu/terrakota ve karedeki EN AÇIK, EN DOYGUN geniş yüzey. Mimari koyu mor-kahve, mobilya örtüleri soluk nane. Karakter zeminin üzerinde KOYU siluet: ayrım konturla değil DEĞERLE yapılıyor. Mesh'lerde kontur yok; gölgeleme düz fasetli. Altın paralar karedeki tek saf altın nesne, hafif emisyonla. HUD 3 öğe: duraklat (sol üst), skor+çarpan (sağ üst), para (altında). Alt yarıda sıfır arayüz. Ölçüm: açık bant 0,03 ama orta bant 0,69 — şerit orta-açık bantta ve çevreden ~2 kat parlak; hakim_hue 0,51 (tek ton ailesi doygun piksellerin yarısını alıyor).


- **Eşik:** bibo-dash oynanış karesinde: koşu şeridinin ortalama luması, kare ortalamasının ≥1,8 katı; oyuncu siluetinin şeride karşı WCAG kontrastı ≥3:1 (figureground.py zaten ölçüyor); HUD öğe sayısı ≤4; ekranın alt %35'inde kalıcı arayüz öğesi = 0.

- **Bizde:** bibo-dash koyu bant 0,61 · açık bant 0,08 · hakim_hue 0,80 · kenar 0,055 (8 oyunun EN DÜŞÜĞÜ). 642 glb, .gdshader yok, stylized_surface kurulu değil.

- **Godot:** Şerit için ayrı bir StandardMaterial3D (albedo luma 0,65–0,80, roughness 0,8); çevre mesh'lerine aynı shader'ın koyu preset'i. Değer ayrımını kodda değil Environment.adjustment_contrast + malzeme değerinde kur. HUD'u tek CanvasLayer'a topla, alt bölgeyi boş bırak (swipe kontrolü zaten var).

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.kiloo.subwaysurf>


#### [kritik · gunler] bibo-dash ← Talking Tom Gold Run: SEMANTİK renk sözleşmesi (yeşil=hat/güvenli, pembe=tehlike) + her nesnede elips temas gölgesi

Gold Run karesinde renk bir süs değil, KURAL: koşu zemini mor, şerit çizgileri ve hız çizgileri YEŞİL, tüm engeller (sallanan toplar, dev tokmak) PEMBE/magenta. Oyuncu bir saniyede "yeşil = geç, pembe = kaç" öğreniyor. Her engelin ve her karakterin altında yumuşak kenarlı koyu ELİPS gölge var — nesneler yüzmüyor. Hız hissi ekran-uzayı çizgisiyle değil ZEMİN düzlemindeki yeşil şeritlerle veriliyor. HUD sadece 2 öğe: üstte ilerleme hapı (ikon + 10/55) ve sağ üstte kapat. Ölçüm: hue_ailesi=2 (en dar palet), hakim_hue 0,71, koyu bant 0,49.


- **Eşik:** bibo-dash'te: tehlike nesnelerinin %100'ü TEK bir tehlike tonundan (±15° hue), toplama/güvenli nesnelerin %100'ü TEK bir güvenli tondan; bu iki tonun hue farkı ≥90°. Zeminde duran her dinamik nesnede blob gölge: hedef oran 100% (bugün bibo-dash'te 0).

- **Bizde:** Depoda blob/temas gölgesi bileşeni yalnız bibo-market/scripts/main.gd içinde geçiyor; bibo-dash dahil 7 oyunda yok. Tehlike/ödül renk sözleşmesi hiçbir oyunda dosyalanmamış.

- **Godot:** Tek bir BlobShadow sahnesi (QuadMesh + unshaded/transparent/depth_draw_never malzeme + alttaki yüzeye raycast ile hizalama), node_added sinyaline bağlanıp sürekli üretilen nesnelere otomatik takılır (hafızadaki "unutulamaz kapı" kuralı). Semantik renk: palette.tres içinde TEHLIKE ve GUVENLI Color alanları; malzeme atamaları bu alandan okunur.

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.outfit7.talkingtomgoldrun>


#### [kritik · haftalar] bibo-bash ← Stumble Guys + Human: Fall Flat: karakter kimliği SİLUET + TEK doygun giysi rengi; yüz/doku detayı yok

Human\: Fall Flat'te karakterler tamamen ÖZELLİKSİZ: düz beyaz/sarı/siyah kil gövdeler, yüz yok, doku yok, kontur yok; kimlik sadece siluet + tek giysi rengi (prenses sarı, korsan lacivert, penguen siyah-turuncu). Stumble Guys'ta aynı: tombul fasulye gövde, tek baskın kostüm tonu, yumuşak tek gölge. İkisinde de karakterler ÇEVRE paletinden renk alıyor ama daha YÜKSEK doygunluk ve daha AÇIK değerde — yani ayrışma ayrı palet ile değil, aynı paletin uç bandıyla sağlanıyor. Ölçüm: Human Fall Flat hue_ailesi=8, hakim_hue 0,20 (hiçbir ton baskın değil, ama değer bandı net üç katman: soluk gök / orta mor dağ / doygun ön plan).


- **Eşik:** bibo-bash'te: oyuncu+NPC gövde malzemesi sayısı ≤3 (taban kil, giysi, aksesuar); karakter başına baskın giysi rengi 1; karakterin ortalama doygunluğu, çevrenin ortalama doygunluğunun ≥1,5 katı; karakterin ortalama luması, altındaki zeminin ≥1,3 katı veya ≤0,7 katı (iki yönden biri, tutarlı).

- **Bizde:** bibo-bash 881 glb, 14 ayrı CC0 paketinden; Quaternius Ultimate Modular Men + Kenney Blocky Characters karışık. 127 benzersiz sabit renk. stylized_surface.gdshader bu oyunda KURULU DEĞİL, .gdshader dosyası yok.

- **Godot:** Önce stylized_surface.gdshader'ı bibo-bash'e taşı (desen taraması kuralı). Karakter: tek bir karakter_govde.gdshader + @export Color giysi_rengi; indirilen modellerin albedo dokularını kullanma, vertex renk + ramp ile boya (hafızadaki "dokulu varlık tuzağı"). Malzeme dönüşümünü node_added'a bağla, kare sonunda kuyruğu boşalt.

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.and.games505.humanfallflat>


#### [kritik · gunler] night-hunt ← Into the Dead 2: HUD tamamen BEYAZ, sıfır panel/çerçeve; sahne iki renkli duotone

Into the Dead 2 oynanış karesinde HUD tam 6 öğe ve HEPSİ saf beyaz glif/rakam — tek bir arka plan plakası, hap, çerçeve veya kontur YOK: mesafe (sol üst, ince rakam), öldürme sayısı (üst orta), iki silah yuvası + mermi, duraklat (sağ üst), el bombası sayısı (sağ), yeniden doldur ikonu (sağ). Sahne iki tonlu: sıcak amber/sepya gökyüzü + soğuk doygunluğu alınmış gri-yeşil figürler. Zombilerin TİŞÖRTLERİ (nane yeşili, soluk mavi) karedeki tek soğuk açık nota ve okunurluğu onlar taşıyor. Derinlik hava perspektifiyle: uzaktaki zombiler gök değerine doğru soluyor. Önplanda dev silah gövdesi karenin sağ-alt ~%35'ini kaplayıp ölçek veriyor. Ölçüm: hue_ailesi=2, hakim_hue 0,84 (tek ton ailesi doygun piksellerin %84'ü), koyu bant 0,66, kenar 0,098.


- **Eşik:** night-hunt'ta: HUD arka plan plakası sayısı = 0; HUD rengi tek değer (beyaz) + tek opaklık; sahne hakim_hue ≥0,60 (bugün 0,43); hedeflerin (avların) luması arka plandan ≥%40 ayrışsın. Koyu bant 0,25–0,60 bandına girsin (bugün 0,08).

- **Bizde:** night-hunt ölçümü: koyu 0,08 / orta 0,91 / açık 0,01 — kare neredeyse tamamen ORTA TON ÇORBASI, 8 oyun içinde en düz değer dağılımı. 16 ses dosyası (8 oyunun en azı, okey-classic'in 1/23'ü). art_director.gd bu oyunda YOK.

- **Godot:** 2B duotone: CanvasLayer üstünde tek bir ColorRect + ShaderMaterial (luma→iki renk arası lerp) veya Environment.adjustment_color_correction'a GradientTexture1D (Compatibility'de destekleniyor). Hava perspektifi 2B'de: mesafe katmanlarına modulate ile gök rengine doğru lerp. HUD: tek Theme, StyleBoxEmpty, LabelSettings tek dosya.

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.pikpok.dr2.play>


#### [kritik · gunler] card-royale ← MobilityWare Solitaire: rakam+sembol kartın ÜST %22'sinde tam okunur olmalı

MobilityWare karesinde ölçtüğüm düzen kuralı: üst üste binen sütunda her örtülü kartın yalnız üst ~%22'lik şeridi görünüyor; dolayısıyla rakam ve sembol TAMAMEN o şeridin içinde. Rakam kart genişliğinin ~%25-28'i, lacivert/kırmızı, sol üstte; sembol hemen altında. Boş temel yuvaları daha açık yeşil + 3 px beyaz yuvarlak kontur + hayalet "A" glifi — yani boş yuva da bir TASARIM, boşluk değil. Masa düz yeşil çuha, gradyan yok, gürültü yok. HUD panelsiz düz beyaz metin: Score / Time / Moves. Solitaire Cruise (Belka) ise aksi uçta: özel kartlar AYRI yüz rengiyle ayrışıyor (joker pembe kalpli yüz, +4 yeşil süslü yüz) — özel kart normal karttan RENKLE ayrılıyor, rozetle değil. Ölçüm: MobilityWare kenar 0,112 / renk90 12; Solitaire Cruise kenar 0,156 / hue_ailesi 3.


- **Eşik:** card-royale'de 48 oyunun tamamında: rakam+sembol kartın üst %22'si içinde %100 görünür; rakam yüksekliği kart yüksekliğinin ≥%18'i; boş yuva = kontur + hayalet glif (asla boş dikdörtgen); özel/joker kart yüz rengi normal karttan hue olarak ≥60° ayrı.

- **Bizde:** card-royale ölçümü: parlaklık_std 0,095 ✗ ve gölge_oranı 0,056 ✗ (look.py'de iki gösterge BAŞARISIZ — 8 oyun içinde tek), koyu bant 0,75, hakim_hue 0,90 (neredeyse tek renk), kenar 0,059 (8 oyunun en düşüğü). 57 elle yazılmış .tscn, 140 benzersiz sabit renk, 0 .tres — yani 48 oyunun kart görünümü 57 ayrı dosyada tekrarlanıyor.

- **Godot:** Tek Kart.tscn + kart_tema.tres (Resource: Color yuz, Color kirmizi, Color siyah, float rakam_oran, StyleBoxFlat yuva). 48 oyun bu tek sahneyi kullanır. Boş yuva: StyleBoxFlat (draw_center=false, border_width=3) + yarı saydam Label. Ölçüm kapısı: card-royale__*.png taban karelerine kenar+parlaklık_std eşiği ekle.

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.mobilityware.solitaire>


#### [kritik · gunler] BÜTÜNLÜĞÜN KÖKÜ ÖLÇÜLDÜ — 2.503 Color() çağrısı, 921 benzersiz sabit renk, 0 .tres

Depoyu taradım: 8 oyunun GDScript'inde toplam 2.503 Color()/Color8()/Color.SABIT çağrısı ve 921 benzersiz sabit renk değeri var; paylaşılan .tres kaynak sayısı 8 oyunda da SIFIR. Dağılım: card-royale 521 çağrı/140 renk, bibo-dash 386/170, bibo-market 367/145, bibo-bash 328/127, okey-classic 280/67, night-hunt 265/132, bibo-tumble 253/101, aurora-2048 103/39. Bu, "her parça bağımsız" şikâyetinin birebir sayısal karşılığıdır: tek kare 13 renk gösteriyor (rakiplerle aynı), ama o 13 renk HER EKRANDA BAŞKA 13, çünkü seçimi merkezi bir dosya değil 2.503 ayrı kod satırı yapıyor. Kare bazlı ölçüm bu kusuru GÖREMEZ — bu yüzden mevcut kapılar yeşil kalırken sahip uyumsuzluk görüyor.


- **Eşik:** Oyun başına GDScript'te sabit renk literali ≤20 (bugün 39–170); palette.tres sayısı 8/8 (bugün 0/8); renk okuyan her kod yolu kaynak üzerinden (grep ile denetlenebilir: Color( sayısı < 160 toplam).

- **Bizde:** Yukarıdaki sayılar bugünkü ölçüm. stylized_surface.gdshader ışığı normalize ediyor ama RENGİ hiçbir şey normalize etmiyor (GORSEL_KALITE_KARAR_BELGESI 1.3 ile tutarlı).

- **Godot:** class_name UmutyPalet extends Resource + @export Color alanları (zemin, tehlike, odul, ui_birincil, ui_kontur, metin_acik, metin_koyu...). games/<oyun>/art/palet.tres. Autoload bir Palet tekili ile erişim. Denetim: grep -c 'Color(' kapıya bağlanır.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html>


#### [kritik · saatler] LUT BOŞLUĞU — adjustment_color_correction Compatibility'de DESTEKLENİYOR ve 8/8 oyunda boş

Godot belgelerinden doğruladım: Compatibility (OpenGL) renderer'da Adjustments DESTEKLENİYOR; SSAO da destekleniyor; Decal, SSIL, SDFGI, VoxelGI, hacimsel sis, SSR desteklenmiyor; LightmapGI'nin RENDER'ı destekleniyor, yalnız PİŞİRME RenderingDevice donanımı istiyor. Environment.adjustment_color_correction bir Texture2D (GradientTexture1D = 1 boyutlu LUT) veya Texture3D alabiliyor ve yalnız adjustment_enabled true iken etkili. Depoda art_director.gd adjustment_enabled=true yapıyor ama SADECE contrast ve saturation ayarlıyor; color_correction hiçbir dosyada set edilmiyor. Üstelik art_director.gd yalnız 4 oyunda var (bibo-bash, bibo-dash, bibo-market, bibo-tumble); aurora-2048, card-royale, night-hunt, okey-classic'te YOK. 14 ayrı CC0 paketinden gelen rengi tek dosyada birleştirmenin en ucuz yolu tam olarak budur ve kullanılmıyor.


- **Eşik:** 8/8 oyunda bir GradientTexture1D LUT (.tres) Environment.adjustment_color_correction'a bağlı; LUT uygulandıktan sonra oyunun hakim_hue değeri ±0,05 bandında tekrarlanabilir olmalı. Bugün: 0/8 LUT, 4/8 art_director.

- **Bizde:** adjustment_color_correction = 0 dosya (depo denetimi ve bugünkü grep ile iki kez doğrulandı). ssao_enabled = 0 dosya — oysa Compatibility'de destekleniyor.

- **Godot:** WorldEnvironment → Environment: adjustment_enabled=true, adjustment_color_correction = GradientTexture1D (oyun başına 1 .tres). Texture3D LUT'un Compatibility'deki davranışı bu turda DOĞRULANAMADI — güvenli seçim GradientTexture1D. Ayrıca ssao_enabled=true + MSAA 3D 4x (ikisi de Compatibility'de destekli).

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html>


#### [kritik · gunler] SES İMZASI — 23 kat envanter uçurumu, neredeyse sıfır perde türevi, sıfır bus layout dosyası

Depoyu taradım: ses dosyası sayısı night-hunt 16, bibo-tumble 53, bibo-dash 58, card-royale 166, bibo-bash 206, aurora-2048 259, bibo-market 275, okey-classic 371. En zengin ile en fakir arasında 23,2 kat fark var — tek stüdyonun sekiz oyunu arasında. pitch_scale kullanımı oyun başına 1–4 çağrı: yani aynı ses defalarca AYNI perdeden çalıyor (tekrar yorgunluğu). default_bus_layout.tres: depoda HİÇ YOK, yani miks hiyerarşisi (müzik/sfx/ui/ambiyans duck'lama) dosyalanmamış. Karşı taraf: Fall Guys'ın ilk albümü 6 parça/17:50 ve her parça BİR ROL (menü, yarış, hayatta kalma, takım, final, zafer) — ses mimarisi içerik kabına göre yazılmış; sezon başına aynı temanın yeni aranjmanı (wiki'de 46. parçaya kadar kayıt). Ticari Okey SFX kütüphanesi 29 dosya/130+ ses (taş toplama, dökme, dizme, ıstakaya vurma, ahşap/plastik ıstaka ayrımı) — türün beklenen zenginlik bandı bu.


- **Eşik:** Oyun başına ses dosyası taban 60 (night-hunt bugün 16 → 3,75× eksik); tekrarlanan her SFX AudioStreamRandomizer ile ≥±2 yarım ton perde türevi; 8/8 oyunda default_bus_layout.tres (bugün 0/8) ve en az 4 bus (Master/Muzik/SFX/UI); müzik parça sayısı = oynanış kabı sayısı (Fall Guys kuralı).

- **Bizde:** Yukarıdaki sayılar. bus = satırı oyun başına 1–7 geçiyor ama bus düzeni dosyası yok, yani bus isimleri kodda sabit.

- **Godot:** default_bus_layout.tres (Project Settings → Audio → Bus Layout) + AudioEffectLimiter Master'da. Tekrarlı sesler: AudioStreamRandomizer (random_pitch 1.0±0.06, random_volume_offset_db ±2) .tres olarak. Müzik: her oynanış kabı için 1 AudioStream, geçişler AudioStreamPlayer + tween ile cross-fade. Hafızadaki bayat içe aktarma tuzağı: kaynağı değiştirince --import ÇALIŞTIR.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_audiostreamrandomizer.html>


#### [yuksek · saatler] ÖLÇÜLDÜ — Ekranlar arası palet kayması bir kusur DEĞİL (hipotez çürüdü)

"Her ekran başka renk" hipotezini test ettim: her karenin baskın 6 rengini 5 kademeli kovalara indirip bir oyunun TÜM ekranlarının birleşik kova sayısını saydım. Sonuç — card-royale 57 ekran → 18 ayrı kova, kayma katsayısı 3,01. Travel Town 8 ekran → 24 kova / 4,09. Stumble Guys 4,33. Merge Mansion 4,00. Solitaire Cruise 4,67. Subway Surfers 2,50. Yani rakipler ekrandan ekrana bizden DAHA ÇOK renk değiştiriyor ve bu onlara zarar vermiyor. Bu bulgu, "ortak palet dosyası yazınca uyumsuzluk biter" beklentisini tek başına geçersiz kılar: palet gerekli ama yeterli değil.


- **Eşik:** Kayma katsayısı tek başına kapı OLMAYACAK (rakip bandı 2,50–4,67, bizimki 3,01 zaten içinde). Kapıya konacak şey DEĞİŞMEZLER: tek düğme stili, tek kontur genişliği, tek gölge tipi, tek isim-levhası biçimi (aşağıdaki bulgular).

- **Bizde:** card-royale 3,01 (57 kare) · 8 oyunun tamamı 4,51 (64 kare) — rakip bandının içinde.

- **Godot:** Palet yine de dosyalaşmalı (custom Resource → palette.tres, @export Color alanları), ama kapı ölçütü olarak DEĞİL; amaç 921 sabit rengi tek kaynağa bağlamak. Kapı ölçütü Theme (.tres) ve LabelSettings (.tres) tekilliği olacak.

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.kitkagames.fallbuddies>


#### [yuksek · haftalar] bibo-dash/bibo-bash ← Subway Surfers: canlı etkinlik takvimi ~3 haftada bir şehir, mağaza sayfasında 4 eşzamanlı etkinlik

Bugün (2026-10-21) Subway Surfers mağaza sayfasında AYNI ANDA dört canlı etkinlik listeleniyor: "Reverse Challenge" (2 günde bitiyor), "Welcome to Transylvania!" (01/11'de bitiyor), "Season Hunt — Xoloko" ve "White Rabbit's Nightshade Outfit" (ikisi de 01/11). Uygulama 16 Ekim 2026'da güncellenmiş — beş gün önce. SYBO röportajında World Tour "üç haftada bir yeni şehir" olarak tanımlanıyor; Haziran 2025'te Barselona 201. World Tour olarak duyurulmuş. Yani görsel kimlik SABİT, tema DEĞİŞKEN: aynı tren, aynı şerit, aynı karakter iskeleti; değişen sadece doku seti + gökyüzü + süsleme.


- **Eşik:** bibo-dash için: tek bir tema kaynağı (tema.tres) değiştirilerek gökyüzü rengi + zemin dokusu + 6 süsleme prop'u + 1 müzik varyantı değişebilmeli; bir temanın üretim maliyeti ≤1 gün. Hedef: 6 tema, 21 günlük rotasyon.

- **Bizde:** bibo-dash'te tema kavramı yok; 642 glb tek havuzda. Aynı anda aktif etkinlik sayısı 0.

- **Godot:** Tema = custom Resource (tema.tres): @export Color gok_rengi, @export Texture2D zemin, @export Array[PackedScene] susler, @export AudioStream muzik_varyanti. WorldEnvironment.sky + zemin malzemesi + prop havuzu bu kaynaktan okunur. Tek bir .tres değiştirmek bütün sahneyi tema değiştirir.

- **Kaynak:** <https://www.pocketgamer.biz/subway-surfers-heads-to-barcelona-in-new-world-tour-event>


#### [yuksek · gunler] bibo-tumble ← Stumble Guys: isim levhası PANELSİZ, kontur tabanlı; vuruş geri bildirimi 3 katmanlı 2B sprite

Stumble Guys oynanış karesinde saydım: her oyuncunun üstünde beyaz metin + kalın SİYAH kontur (panel/arka plan YOK) — her zeminde okunuyor. Vurulan oyuncunun arkasında beyaz/sarı yıldız patlama sprite'ı; koşan oyuncuların ayağında beyaz toz bulutu; nişan alınan oyuncunun etrafında ince beyaz HALKA (dolgusuz). Üçü de 3B sahneye yerleştirilmiş 2B sprite, parçacık değil. HUD 6 küme: hedef afişi (kırmızı başlık + beyaz gövde, sol üst), eleme sayacı (AYNI bileşenin aynası, sağ üst), sol altta yarı saydam D-pad, sağ altta yarı saydam eylem düğmesi, ortada iki durum çubuğu (kalkan=mavi, enerji=yeşil; her birinin solunda yuvarlak ikon rozeti, sağında sayı). Ölçüm: kenar 0,203 (ölçtüğüm en yüksek), koyu bant 0,09, hue_ailesi 6.


- **Eşik:** bibo-tumble'da: TEK bir LabelSettings.tres tüm dünya-uzayı etiketlerini sürer (outline_size ≥6 px @1080p, outline_color tek değer); isim levhası arka planı = 0 panel. Vuruş anında en az 3 katman (patlama sprite + toz + kamera sarsıntısı) ve kenar_yogunlugu ≥0,15.

- **Bizde:** bibo-tumble kenar 0,077 (Stumble Guys'ın 2,6 katı altında), açık bant 0,02 (en düşük ikinci). LabelSettings/.tres = 0. shake geçen satır 13, hitstop/time_scale geçen satır 24.

- **Godot:** Dünya etiketi: Label3D (outline_size, outline_modulate, billboard=BILLBOARD_ENABLED, no_depth_test) veya Sprite3D; biçim tek bir LabelSettings.tres'ten. Vuruş sprite'ları: AnimatedSprite3D + SpriteFrames.tres (tek atlas, tek hız). Halka: ince torus yerine billboard Sprite3D (çizim çağrısı ucuz).

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.kitkagames.fallbuddies>


#### [yuksek · gunler] okey-classic ← Okey Extra: ÇİFT KODLAMA (rakam rengi + renkli nokta) ve eylem düğmeleri ıstakaya FİZİKSEL OLARAK yapışık

Okey Extra masa karesini inceledim: taşlar krem-beyaz, konturu YOK, altlarında yumuşak düşme gölgesi var. Rakam taşın yüksekliğinin ~%55'i. Kritik ayrıntı: renk İKİ KEZ kodlanmış — hem rakamın rengi (siyah/mavi/kırmızı/sarı) hem de rakamın altındaki renkli NOKTA. Renk körlüğüne ve küçük ekrana karşı yedekli. Istaka iki katlı, ahşap damarlı, metal uçluklu GERÇEK bir nesne; taşlar onun üstünde duruyor. "SORT RUNS / SORT PAIRS / RUN PAIRS" düğmeleri ıstakanın UÇLARINA yapışık koyu yeşil haplar — arayüz havada yüzmüyor, oyun nesnesine bağlı. Masada bedava atmosfer: ince belli çay bardağı+tabak, su bardağı, gül, hediye kutusu. Oyuncu levhaları: yuvarlak FOTOĞRAF avatar + koyu hapta ad ve altın skor. Ölçüm: kenar 0,196, hue_ailesi 4, parlaklık_std 0,265 (ölçtüğüm en yüksek ikinci).


- **Eşik:** okey-classic'te: her taşta renk bilgisi ≥2 kanaldan (rakam rengi + nokta/şerit); rakam yüksekliği taşın ≥%45'i; eylem düğmelerinin tamamı ıstaka kenarına ankrajlı (ekran köşesine değil); masada en az 4 atmosfer prop'u; kenar_yogunlugu ≥0,15.

- **Bizde:** okey-classic kenar 0,089 (Okey Extra'nın 2,2 katı altında), koyu bant 0,83 (8 oyunun en koyusu), açık bant 0,08. 371 ses dosyası (en zengin ses envanteri) ama 6 create_tween (en az animasyon). 67 benzersiz sabit renk, 0 .tres.

- **Godot:** Taş: tek bir Tas.tscn + TextureRect/Label; renk ve nokta tek palette.tres'ten. Istaka: Control hiyerarşisi (HBoxContainer) + ahşap NinePatchRect; düğmeler ıstakanın Control'ünün child'ı olarak ankrajlanır, ayrı CanvasLayer'a konmaz. Atmosfer prop'ları: statik Sprite2D, tek atlas.

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.digitoygames.okeyextra>


#### [yuksek · saatler] aurora-2048 ← 2048 Classic Puzzle: kutu rengi DEĞERİ KODLUYOR, tam 2 metin rengi, sıfır gölge/kontur

2048 Classic Puzzle karesinde sistem şu: zemin kırık beyaz, tahta ılık gri, kutular krem→sarı→turuncu tek yönlü bir DEĞER RAMPASI üzerinde. Düşük değerler (2, 4) neredeyse beyaz ve metni KOYU; yüksek değerler (32–1024) doygun turuncu ve metni BEYAZ. Yani tam iki metin rengi var ve eşik rampanın üzerinde sabit. Rakam basamağı arttıkça yazı küçülüyor (1024, 64'ten küçük puntoda). Kutularda kontur yok, gölge yok — sadece yuvarlatılmış dikdörtgen ve düz dolgu. Birleşmeye hazır iki 1024'ün arkasında yumuşak sıcak hale var (tek juice öğesi). Ölçüm: açık bant 0,70, koyu bant 0,00, renk90=10 (ölçtüğüm en dar palet, Travel Town ile berabere), hue_ailesi=2. look.py'de gölge_oranı 0,033 ✗ ve patlama 0,330 ✗ — ve bu KASITLI: düz 2B bulmacada temas gölgesi aranmaz.


- **Eşik:** aurora-2048'de: kutu renkleri tek bir Gradient üzerinde monoton artan luma/doygunluk; metin rengi tam 2 değer; eşik sabiti tek yerde; renk90 ≤11; açık bant ≥0,50 (bugün 0,05).

- **Bizde:** aurora-2048 koyu bant 0,77 / açık bant 0,05 — 2048 Classic'in tam TERSİ değer dağılımı. 39 benzersiz sabit renk, 0 .tres. look.py'de tüm göstergeler geçiyor, yani kapı AÇIK ama hedef yanlış (hafızadaki "kapı AÇIK yanıltıcıdır").

- **Godot:** Gradient kaynağı (.tres) + GradientTexture1D; kutu rengi = gradient.sample(log2(deger)/11). Metin rengi: tek eşik (gradient luma > 0,6 → koyu metin). card-royale ve aurora aynı Sora/SpaceGrotesk ailesini paylaştığı için tipografi .tres'i ortak olabilir.

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.estoty.game2048>


#### [yuksek · haftalar] ANİMASYON İMZASI — 8/8 AnimationTree yok; rakiplerde boşta duran karakter bile HER ZAMAN oynuyor

Depo gerçeği: AnimationTree 8 oyunda da SIFIR; AnimationPlayer geçen satır bibo-bash 24, bibo-dash 18, bibo-market 17, bibo-tumble 17, diğer dördünde 4'er; create_tween 6–28 çağrı. Yani hareket neredeyse tamamen tek seferlik tween. Rakip karelerinde gördüğüm imza bunun tersi: Travel Town'da müşteri karakterleri ve martı boşta bile hareketli; Merge Mansion'da altı zamanlayıcı kartının hepsi aynı nabız ritminde; Stumble Guys'ta koşan her oyuncunun ayağında sürekli toz üretiliyor; Gold Run'da sallanan toplar sürekli salınıyor. Kritik fark şu: tween BİR OLAYA tepki verir, AnimationTree bir DURUMU sürdürür. Bütünlük hissi "her şey aynı nabızda yaşıyor" demek; tek seferlik tween bunu üretemez. Not: Human: Fall Flat/Gang Beasts'in iç uygulaması için resmî geliştirici kaynağı BULUNAMADI; topluluk kaynakları keyframe yerine fizik tabanlı denge (pelvise yukarı itme + joint drive) tarif ediyor — doğrulanmadı sayılmalı.


- **Eşik:** Dört 3B oyunda (bibo-bash, bibo-dash, bibo-market, bibo-tumble) oyuncu ve NPC başına AnimationTree + AnimationNodeStateMachine: hedef 4/4 (bugün 0/4). Sahnede 2 saniye boyunca HİÇBİR hareket üretmeyen görünür karakter sayısı = 0. Ortak nabız: tüm boşta animasyonlar aynı taban periyotta (örn. 1,6 sn) veya onun tam katında.

- **Bizde:** AnimationTree 0/8. Skeleton3D 3B oyun başına 1 dosya. bibo-bash'te 24 AnimationPlayer satırı var ama blend/durum makinesi yok — geçişler kesme.

- **Godot:** AnimationTree + AnimationNodeStateMachine (idle/kos/zipla/dus/vurul) + AnimationNodeBlendSpace1D (hız). Geçiş süreleri tek bir .tres'ten okunsun ki dört oyunda aynı olsun. Tween yalnız arayüz juice'u için kalsın (Godot belgelerinin önerdiği iş bölümü).

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html>


#### [orta · gunler] bibo-tumble ← Fall Guys: eleme sunumu yavaş çekim DEĞİL, tam ekran tipografi damgası + duruma göre renk şeması

Depodaki RAKIP_TARAMASI.md zaten şunu kaydetmiş: Fall Guys 'Round Over Screen'de Qualified! mavi gövde+pembe kontur, Eliminated! aynı renkler ters, Round Over! siyah gövde+iki kontur, Winner! altın zemin+taç deseni+turuncu kontur; hiçbir rakipte doğrulanmış yavaş çekim tekrar yok. BUNUN ÜZERİNE KOYUYORUM: bu dört ekran TEK bir bileşenin dört veri satırıdır — aynı tipografi, aynı kontur kalınlığı, aynı giriş animasyonu; değişen sadece üç renk ve bir metin. Üretim imzası budur: dört ayrı ekran yapmak değil, bir bileşen + dört .tres satırı.


- **Eşik:** bibo-tumble'da sonuç ekranı sayısı = 1 sahne; durum sayısı ≥4 (nitelik kazandı / elendi / tur bitti / kazandı); durum başına tanım 1 Resource satırı (gövde rengi, kontur rengi, metin anahtarı, süre). Ekran süresi ≤1,2 sn, hotfix dersi: hızlı ve yakın plan.

- **Bizde:** bibo-tumble'da sonuç sunumu kod içinde; .tres ile veri sürülmüyor (0 .tres). Durum başına ayrı kod yolu riski var.

- **Godot:** SonucDamgasi.tscn (Label + LabelSettings) + sonuc_durumlari/*.tres (custom Resource: Color govde, Color kontur, StringName metin_anahtari, float sure). AnimationPlayer ile tek giriş animasyonu; durum sadece renk/metin değiştirir.

- **Kaynak:** <https://dotesports.com/fall-guys/news/fall-guys-hotfix-makes-elimination-screen-faster>


#### [orta · haftalar] okey-classic ← Digitoy/Mynet: TEK görsel aile, ÇOK mağaza kaydı — portföy stratejisi

Okey Extra'nın mağaza sayfasındaki "More by Digitoy Games" bölümü aynı yayıncının beş ayrı okey uygulamasını listeliyor: Can Okey, 101 Yüzbir Okey Extra, Tekel Okey, Rakkip Çanak Okey, artı Poker Extra. Hepsi aynı görsel aile, ayrı mağaza kaydı, ayrı anahtar kelime, ayrı oyuncu havuzu. Mynet'in Çanak Okey & 101'i (5 Mn+ indirme, 4,1) ayrıca aynı pazarı farklı bir koyu-masa estetiğiyle tutuyor (ölçüm: koyu bant 0,67, kenar 0,143). Okey Extra: 1 Mn+ indirme, 4,6 puan, 105 B yorum, son güncelleme 2 Şubat 2026. Depodaki tarama Zynga için aynı deseni kaydetmişti; BUNUN ÜZERİNE KOYUYORUM — bu desen iki ayrı yayıncıda bağımsız doğrulanıyor, yani tür normudur, tekil tercih değil.


- **Eşik:** okey-classic tek uygulamada kalacaksa: varyant sayısı ≥3 (101, Çanak, düz Okey) ve varyantlar arası PAYLAŞILAN görsel varlık oranı ≥%90 (taş, ıstaka, masa, avatar aynı; değişen yalnız kural ve skor paneli).

- **Bizde:** okey-classic tek varyant; paylaşılan varlık kütüphanesi .tres olarak dosyalanmamış (0 .tres), yani varyant eklenince kopyala-yapıştır riski yüksek (hafızadaki desen taraması kusuru).

- **Godot:** Kural motoru zaten ayrı; görsel katmanı tek sahne + varyant .tres (custom Resource: tas_sayisi, gosterge_var_mi, skor_tipi, masa_tema). Mağaza ayrımı istenirse Godot export preset'leri ile tek projeden çoklu paket.

- **Kaynak:** <https://play.google.com/store/apps/details?id=com.digitoygames.okeyextra>


#### [orta · saatler] TİPOGRAFİ KIRILMASI ÖLÇÜLDÜ — bibo-market kardeş üç bibo oyununun yazı tipini kullanmıyor

8 oyunun tüm yazı tipi dosyalarını md5 ile karşılaştırdım: 7 benzersiz yazı tipi var. UmutySymbols 8/8 oyunda AYNI (iyi — tek ortak değişmez). Ama görüntü yazı tipi ailesi kırık: Bangers-Regular bibo-bash, bibo-dash, bibo-tumble'da aynı; bibo-market ise Baloo2[wght] kullanıyor — dört kardeş bibo oyunundan biri farklı başlık tipografisiyle çıkıyor. aurora-2048 ve card-royale Sora + SpaceGrotesk'i paylaşıyor (tutarlı), okey-classic Bitter-SemiBold, night-hunt Oswald-Medium tek başına. Bu, sahibin "her biri bağımsız" teşhisinin en kolay doğrulanabilir ve en ucuz düzeltilebilir örneği.


- **Eşik:** Aile başına tek görüntü yazı tipi: bibo ailesi (4 oyun) = 1 görüntü tipi (bugün 2); bulmaca ailesi (aurora + card-royale) = 1 (bugün 2 tip ama ikisi de ortak — kabul); 8/8 oyunda UmutySymbols (bugün 8/8 ✓). LabelSettings .tres sayısı: hedef oyun başına ≥1, bugün 0.

- **Bizde:** bibo-market/assets/fonts/baloo2/Baloo2[wght].ttf · bibo-bash|dash|tumble/assets/fonts/bangers/Bangers-Regular.ttf (md5 d78984da…). Hafızadaki "değişken yazı tipi" tuzağı: Baloo2[wght] bir variable font, Godot'ta ek dikkat istiyor.

- **Godot:** games/<oyun>/ui/baslik.tres ve govde.tres (LabelSettings kaynakları: font, font_size, outline_size, outline_color, shadow). bibo-market'i Bangers'a taşı veya dört oyunu birden Baloo2'ye taşı — karar tek, uygulama dört dosya.

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_labelsettings.html>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Kenney varlık kitleri (City Suburban, ](https://kenney.nl/assets) | CC0 1.0 | evet | Depoda ZATEN kullanılan ana kaynak; bibo oyunlarındaki 2.434 glb'nin büyük kısmı buradan. Yeni indirme gerekmiyor — gere | Düşük poli, konturlu olmayan, düz renkli oyuncak-şehir ailesi. Kitler  | bibo-bash, bibo-dash, bibo-market, bibo-tumble |
| [Quaternius — Ultimate Modular Men ve ç](https://quaternius.com/) | CC0 1.0 | evet | Depoda zaten kullanılan karakter kaynağı. Modüler gövde parçaları, Human: Fall Flat tarzı 'özelliksiz gövde + tek giysi  | Kenney'den DAHA DETAYLI ve farklı değer bandında — iki kaynağın aynı k | bibo-bash (881 glb), bibo-dash |
| [Kevin MacLeod / Incompetech müzik kütü](https://incompetech.com/music/royalty-free/) | CC BY 4.0 | atif_ile | Depoda zaten 6 ayrı parça kullanılıyor. Fall Guys dersi şudur: parça sayısı değil, parça-ROL eşleşmesi önemli (menü / oy | Karışık; roller atanmadığı için bugün rastgele duruyor. Her oyunda tek | 8 oyunun tamamı |
| [Godot Environment / renderer belgeleri](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html) | CC BY 3.0 (Godot belgeleri) | evet | Bu turda doğrulandı: Compatibility'de SSAO, Adjustments, Glow, MSAA 3D ve LightmapGI RENDER'ı destekleniyor; Decal, SSIL | Teknik kaynak — 'hangi bütünlük aracı bizde gerçekten çalışır' sorusun | 8 oyunun tamamı |

### Bütünlük kuralları (denetlenebilir)

- DEĞİŞMEZ LİSTESİ DOSYADIR, GÖRÜŞ DEĞİL. Her oyunda tam şu altı .tres bulunacak: palet.tres, theme.tres, baslik.tres + govde.tres (LabelSettings), default_bus_layout.tres, lut.tres (GradientTexture1D). Denetim: `find games/<oyun> -name '*.tres' | wc -l >= 6`. Bugün 8/8 oyunda bu sayı 0.
- TEK KONTUR SÖZLEŞMESİ. Bir oyunda ya TÜM etkileşimli nesneler konturlu olacak ya da HİÇBİRİ. Karışık olmayacak. Denetim: next_pass kullanan MeshInstance3D oranı ya >=0,95 ya <=0,05; ara değer kapıyı kapatır.
- TEK TEMAS GÖLGESİ MEKANİZMASI. Zemine basan her dinamik nesnede BlobShadow bileşeni olacak, ekleme node_added sinyaline bağlanacak ve kare sonunda kuyruk boşaltılacak. Denetim: çalışma zamanında `gorunur_dinamik_nesne - blob_golge_sayisi == 0`. Decal kullanılmayacak (Compatibility'de desteklenmiyor).
- RENK KODDA SEÇİLMEZ. GDScript'te sabit renk literali oyun başına <=20. Denetim: `grep -rhoE 'Color\(|Color8\(' --include='*.gd' games/<oyun> | wc -l`. Bugün: 103–521 arası, toplam 2.503.
- İKİ SEMANTİK RENK ROLÜ ZORUNLU VE SABİT. Her aksiyon oyununda TEHLIKE ve ODUL/GUVENLI renkleri palet.tres'te tanımlı, hue farkı >=90°, ve bu rolleri kullanan nesnelerin %100'ü renklerini oradan alır. Denetim: tehlike/ödül prefab'larında sabit renk ataması = 0.
- HER OYUNDA TEK DÜĞME AİLESİ. StyleBoxFlat varyant sayısı <=4 (normal/hover/pressed/disabled). Denetim: theme.tres dışında `add_theme_stylebox_override` çağrısı = 0.
- AÇIK BANT TABANI. Her oynanış karesinde luma>0,70 piksel oranı >=0,15 (rakip ortalaması 0,218). Bugün 8/8 oyun bu eşiğin altında (0,01–0,10).
- KENAR/EKLEMLENME TABANI. Her oynanış karesinde kenar_yogunlugu >=0,143 (rakip medyanı). Bugün 8 oyundan 1'i geçiyor (night-hunt 0,145).
- SES YEDEKLİLİĞİ. İki saniyede ikiden fazla çalan her SFX bir AudioStreamRandomizer üzerinden gidecek (perde ±%6). Denetim: tekrarlı SFX'lerde doğrudan AudioStream ataması = 0.
- BOŞTA HAREKET KURALI. Görünür hiçbir karakter 2 saniye boyunca tamamen hareketsiz kalmayacak; tüm boşta animasyonlar ortak bir taban periyodun (1,6 sn) katında olacak. Denetim: AnimationTree sayısı 3B oyun başına >=1 (bugün 0).
- TİPOGRAFİ AİLESİ. Aynı marka ailesindeki oyunlar tek görüntü yazı tipi paylaşacak. Denetim: `find games -name '*.ttf' | xargs md5 -q | sort -u | wc -l` ile aile başına 1 görüntü tipi + 1 ortak sembol tipi. Bugün bibo ailesi 2 görüntü tipi kullanıyor (Bangers ×3, Baloo2 ×1).
- KAPI YANLIŞ SORUYORSA YEŞİL YALANDIR. look.py'nin beş göstergesini geçmek yeterli sayılmayacak; yeni kenar+bant ölçeri de kapıya bağlanacak. Kanıt: aurora-2048 look.py'nin tamamını geçiyor ama açık bandı 0,05 (rakip 0,70) ve kenarı 0,067 (8 oyunun en düşük üçüncüsü).

### Önerilen sıra

1. 1. (saatler) LUT + SSAO hattını 8/8 oyuna kur. Her oyuna lut.tres (GradientTexture1D) + Environment.adjustment_color_correction + ssao_enabled=true + MSAA 3D 4x. 14 ayrı CC0 paketinin rengini tek dosyada birleştirmenin en ucuz yolu budur ve bugün tamamen boş. art_director.gd'yi eksik dört oyuna taşı (desen taraması).
2. 2. (saatler) palet.tres + theme.tres + baslik/govde LabelSettings.tres'i 8/8 oyunda oluştur ve bibo-market'i Bangers'a taşı. Kapıya `grep -c 'Color('` eşiğini (oyun başına <=20) bağla. Bugünkü taban: 2.503 çağrı / 921 renk / 0 .tres.
3. 3. (saatler) Yeni kenar+bant ölçerini tools/qa/ altına al ve kapıya bağla: kenar_yogunlugu >=0,143 ve acik_bant >=0,15. Bu iki sayı ölçülen tek gerçek farktır; bugün 8 oyundan 1'i ve 0'ı geçiyor.
4. 4. (günler) BlobShadow bileşenini yaz ve node_added'a bağla; dört 3B oyunda zemine basan her dinamik nesneye otomatik tak. Decal kullanma (Compatibility'de yok).
5. 5. (günler) Tek outline.gdshader + next_pass sözleşmesini önce bibo-market'e uygula (Travel Town imzası: her eşyada aynı kontur, düşük kontrast tahta, açık bant 0,62). Ölçüp doğrulandıktan sonra bibo-tumble ve bibo-bash'e taşı.
6. 6. (günler) Değer yapısını ters çevir: bibo-dash'te koşu şeridini karenin en açık/en doygun geniş yüzeyi yap (Subway Surfers kuralı), night-hunt'ı duotone'a al (Into the Dead 2 kuralı, hakim_hue >=0,60), aurora-2048'i açık zemine taşı (2048 kuralı, acik >=0,50).
7. 7. (günler) Semantik renk sözleşmesini bibo-dash ve bibo-bash'e kur: TEHLIKE ve GUVENLI/ODUL renkleri palet.tres'te, hue farkı >=90°, kullanan nesnelerin %100'ü oradan okur (Gold Run kuralı).
8. 8. (günler) stylized_surface.gdshader'ı bibo-bash, bibo-dash ve night-hunt'a taşı. Malzeme dönüşümünü node_added'a bağla ve ata zincirinde muafiyet ara (hafızadaki 'malzeme dönüşümü körleştirir' ve 'unutulamaz kapı' tuzakları).
9. 9. (günler) card-royale'de tek Kart.tscn + kart_tema.tres'e geç; 57 elle yazılmış .tscn'i tek kaynağa bağla. Okunurluk kuralı: rakam+sembol kartın üst %22'sinde %100 görünür, rakam yüksekliği >=%18.
10. 10. (günler) okey-classic'te çift kodlamayı (rakam rengi + renkli nokta) ve ıstakaya ankrajlı eylem düğmelerini uygula; masaya 4 atmosfer prop'u koy (Okey Extra imzası, kenar 0,196).
11. 11. (günler) Ses tabanını düzelt: default_bus_layout.tres'i 8/8 oyuna koy, tekrarlı SFX'leri AudioStreamRandomizer'a al, night-hunt'ın 16 dosyalık envanterini en az 60'a çıkar. Kaynağı değiştirdikten sonra mutlaka --import çalıştır.
12. 12. (haftalar) AnimationTree + AnimationNodeStateMachine'i dört 3B oyuna kur; geçiş sürelerini tek .tres'ten oku. Boşta hareket kuralını uygula (2 sn hareketsiz görünür karakter = 0).
13. 13. (haftalar) bibo-dash için tema.tres mimarisi kur (gökyüzü + zemin + 6 süsleme + 1 müzik varyantı tek dosyadan); 6 tema, 21 günlük rotasyon hedefle (Subway Surfers World Tour kadansı).
14. 14. (haftalar) bibo-bash karakter kimliğini siluet + tek giysi rengine indirge; indirilen albedo dokularını kullanma, vertex renk + ramp ile boya (Human: Fall Flat / Stumble Guys imzası).
15. 15. (haftalar) okey-classic'e varyant mimarisi ekle (101 / Çanak / düz Okey), varyantlar arası paylaşılan görsel varlık oranı >=%90 (Digitoy ve Zynga'da bağımsız doğrulanan tür normu).

---

## 3B VARLIK TEMINI — tek stil ailesi, ticari kullanilabilir, AAA kalite

Sahibin teshisi dogru ama sebep varlik kaynaginda degil, varlik SOZLESMESINDE. Depodaki 2.434 glb'yi olctum: 881 .import dosyasinin 881'inde `nodes/root_scale=1.0` ve `import_script/path=""` — yani hicbir pakete ortak bir metre, ortak bir palet ya da ortak bir isimlendirme uygulanmamis; her paket kendi dunyasindan geldigi gibi sahneye giriyor. Sayisal kanit: Kenney blocky karakter 2.700 birim / 72 ucgen, Quaternius insan 1.971 birim / ~4.300 ucgen (60x yogunluk farki, 1.37x boy farki), Kenney City binasi medyan 1.093 birim (insan binadan 1.80x uzun). Renkte durum daha kotu: dort Kenney colormap atlasi 604 ayri renk tasiyor ve bunlarin yalnizca 29'u (yuzde 5) dort atlasta ortak; dokusuz 966 modelde 135 ayri baseColor var; "White" adli malzeme 6 farkli RGB. Toplam ~739 ayri albedo, 7 renklik marka paletine karsi. Yeni varlik satin almak bunu cozmez — cozum dort kalem: (1) import-zamani tek metre, (2) tek palet LUT'u, (3) tek Kenney "series" ailesine daralma, (4) depoda zaten duran ama hic kullanilmayan 86 retarget-hazir animasyonun AnimationTree'ye baglanmasi. Ucretli secenekler (Synty, Kitbash3D, Fab) bu dort kalemin hicbirini cozmez, yalnizca yeni bir karisim ekler.


### Bulgular


#### [kritik · gunler] Kenney'in RESMI "series" etiketi var — tek stil ailesi secmenin araci tam olarak budur

kenney.nl paket sayfalarinda her pakete bir seri etiketi basili. Dogrulanan seriler: City = 4 paket (Roads, Industrial, Commercial, Suburban). Mini = 7 paket (Skate, Dungeon, Forest, Market, Arcade, Characters, Arena). Modular = 3 paket (Cave Kit, Dungeon Kit, Space Kit). Transport = Car Kit. Seri etiketi olmayan paketler de var (Factory Kit, Platformer Kit, Cube Pets, Pirate Kit, Graveyard Kit, Fantasy Town Kit, Blaster Kit) — bunlar tanim geregi "ailesiz". City Kit (Roads) sayfasi hem CC0 lisansini hem "City" seri etiketini hem de kardes paketleri (Commercial, Suburban, Industrial, Road Textures) acikca listeliyor. Yani "hangi paketler ayni aileden" sorusunun resmi cevabi sitede yazili; biz bu bilgiyi hic kullanmamisiz.


- **Eşik:** Oyun basina en cok 2 Kenney serisi. Seri etiketi OLMAYAN paketlerden gelen model orani <= %10 (bugun bibo-bash'te seri disi paket orani yuksek: Furniture/Food/Survival/Holiday/Toy Car/Nature/Blocky Characters/Prototype Textures hicbirinin seri etiketi yok).

- **Bizde:** City serisinden 3 paket kullaniliyor (Suburban, Commercial, Roads) ama 4.'su (Industrial) alinmamis; yaninda seri etiketi olmayan en az 8 paket var (Furniture Kit, Food Kit, Survival Kit, Holiday Kit, Mini Arcade, Toy Car Kit, Nature Kit, Blocky Characters, Prototype Textures). Mini serisinden yalniz Mini Arcade alinmis, serinin diger 6 paketi yok.

- **Kaynak:** <https://kenney.nl/assets/series:City>


#### [kritik · gunler] Renk kaosunun sayisi: 739 ayri albedo, 7 renklik marka paletine karsi

2.434 glb'yi tarayip olctum. 1.410 model `Textures/colormap.png` adli Kenney palet atlasini kullaniyor; diskte 11 kopya var ama yalniz 4 ayri icerik (md5). Bu dort atlasi pure-python PNG cozucusuyle actim: her biri 512x512, her birinde ~250 ayri renk (>=64 piksel esigiyle), birlesim 604 renk, ama DORDUNDE DE ortak olan yalniz 29 renk — yani yuzde 5. Geri kalan 966 model hic dokusuz; onlarda 135 ayri baseColorFactor ve 157 ayri malzeme adi var. En somut ornek: Kenney atlaslarindaki cim yesili #61CB8B (H=144, S=0.52, V=0.80), dokusuz paketlerdeki "grass" malzemesi ise #73ECDC (H=172, S=0.51, V=0.93) — turkuaza kacik, DeltaH=28 derece, DeltaV=+0.13. Ayni adi tasiyan malzemeler bile tutarsiz: "White" 6 farkli RGB (#B3B3B3 ... #E6E6E6), "Black" 6, "Grey" 6, "wood" 2, "Glass" 2. Marka rehberinde ise toplam 7 hex var.


- **Eşik:** Sahnedeki ayri albedo degeri sayisi <= 48 (bugun ~739, 15x fazla). Ayni semantik ada sahip malzemeler arasi DeltaH <= 8 derece ve DeltaV <= 0.06 (bugun grass icin 28 derece / 0.13).

- **Bizde:** Dort 3B oyunda `addons/umuty_engine/shaders/stylized_surface.gdshader` var ve `stylize.gd` ile tum sahneye uygulaniyor — ama 20 uniform arasinda palet LUT'u/gradient ramp YOK. Yani "tek yuzey modeli" kurulmus, "tek palet" kurulmamis; 739 renk oldugu gibi ekrana ciziliyor.

- **Kaynak:** <https://savedpixel.com/blog/trim-sheets-vs-texture-atlases-vs-palette-textures/>


#### [kritik · gunler] Tek bir metre tanimi yok: 881/881 .import dosyasinda root_scale=1.0

glTF dugum hiyerarsisini uygulayarak gercek dunya-uzayi sinir kutularini hesapladim (naif accessor min/max yaniltici: Kenney kafa mesh'i 10x buyuk modellenip dugumde 0.1 ile kuculuyor). Dogru rakamlar: Kenney Blocky karakter 2.700 birim; Quaternius Humans_Master 1.971 birim (gercek metrik insan); Kenney City binasi medyan 1.093 birim (en buyugu 1.43); Kenney gokdelen maks 5.47; Quaternius q_env/Streets_all 11.00. Yani Kenney City Kit'in birimi metre degil, KARO. Sonuc: Quaternius insan, bir Kenney binasindan 1.80x uzun; bir Kenney gokdeleni 2.8 insan boyu. Godot tarafinda bunu duzeltecek tek dogru yer `nodes/root_scale` + `apply_root_scale` — 881 dosyanin 881'inde 1.0.


- **Eşik:** Tek birim sozlesmesi: 1 Godot birimi = 1 metre. Yetiskin karakter boyu 1.75 m +-0.05 (tum oyunlarda ayni). Kat yuksekligi 3.0 m +-0.2. Paket basina sabit `root_scale`; kodda elle yazilmis olcek carpani sayisi 0 (bugun en az 14).

- **Bizde:** Olcek duzeltmesi import'ta degil KODDA, elle, oyun oyun yapiliyor: bibo-bash `HUMAN_RIG.attach(_body,"character-a",1.55)`, bibo-dash 1.10, bibo-tumble 1.05, bibo-market `CharacterRig.attach(...,1.05)`. Ekrandaki insan boylari: 3.055 / 2.168 / 2.070 / 2.835 birim — dort oyun arasinda %48 yayilim. world_composer.gd binalari her ornek icin rastgele 2.6-3.4 arasi, ustelik Y'de ayrica 1.0-1.2 ile GERILEREK olcekliyor (`b.scale = Vector3(s, s*rng.randf_range(1.0,1.2), s)`).

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html>


#### [kritik · gunler] Poligon yogunlugu iki ayri aile uretiyor: 72 ucgen vs ~4.300 ucgen

Tum glb'lerin ucgen sayisini saydim. Kenney `character-a.glb` = 72 ucgen, 6 primitive, 1 malzeme. Quaternius `Humans_Master.glb` = 83.698 ucgen, 48 mesh, 142 primitive, 37 malzeme; mesh medyani 1.073 ucgen ve karakter basina 4 takilabilir parca kullanildigi icin ekranda gorunen insan yaklasik 4.300 ucgen. Oran ~60x. Dunya proplari medyani 132 ucgen (p90 = 588) — yani PROPLAR blocky dunyaya ait, KARAKTERLERDEN biri degil. Bir sahnede 72 ucgenlik kutu-insan ile 4.300 ucgenlik yumusak insan yan yana durdugunda hicbir shader bunu kurtarmaz; silueti goz ayirir.


- **Eşik:** Ayni sahnedeki karakterler arasi ucgen orani <= 3x (bugun 60x). Dunya proplari medyani <= 400 ucgen (bugun 132 — bu kalem saglikli). Mobil hedef: gorunen kare basina toplam <= 150k ucgen.

- **Bizde:** Dort 3B oyunda da `characters/` (Kenney, 72 tri) ve `humans/` (Quaternius, 83.698 tri) klasorleri birlikte sevk ediliyor. bibo-bash'te oyuncu Quaternius, boss (`boss_actor.gd:40`) Kenney — ayni karede.

- **Kaynak:** <https://quaternius.com/packs/ultimatemodularcharacters.html>


#### [kritik · gunler] AnimationTree sifir, ama 86 retarget-hazir animasyon zaten depoda duruyor

`assets/quaternius/Universal Animation Library[Standard]/Unreal-Godot/UAL1_Standard.glb` icinde 43 animasyon, `Universal Animation Library 2[Standard]/.../UAL2_Standard.glb` icinde 43 animasyon var — toplam 86, 65 eklemli evrensel insanimsi rig uzerinde. Her ikisinin `_RM` (root motion baked) varyanti da indirilmis. Ustelik `Humans_Master.glb`'nin kendi icinde 24 animasyon var (Punch_Left, Kick_Right, Roll, Run_Shoot, Sword_Slash, Death, Wave ...). Toplam 110 hazir animasyon. Depoda `AnimationTree` gecen tek dosya `games/okey-classic/.godot/editor/editor_layout.cfg` — yani sifir kullanim. Animasyon tamamen `create_tween` ile yapiliyor.


- **Eşik:** 3B oyun basina en az 1 `AnimationTree`, en az 6 durum (idle/walk/run/jump/hit/death), gecis suresi 0.12-0.20 s. Ekranda tween ile dondurulen karakter uzvu sayisi 0.

- **Bizde:** 8 oyunda AnimationTree = 0; 3B oyun basina Skeleton3D = 1 dosya; animasyon 6-28 create_tween cagrisiyla yapiliyor. 110 hazir animasyon kullanilmiyor.

- **Kaynak:** <https://quaternius.com/packs/universalanimationlibrary.html>


#### [kritik · gunler] Var olan 881 modeli tek stile sokmanin SINIRI: renk ve yuzey evet, siluet HAYIR

Retopo'suz yapilabilecekler (hepsi Godot icinde, GL Compatibility'de calisir): (1) tek master shader — ZATEN VAR, `stylized_surface.gdshader`; (2) palet LUT'u ile yeniden renklendirme — `albedo`yu bir 1D rampaya projelendiren `palette_lut : sampler2D` + `palette_mix` uniform'u; (3) outline — ters-normal kabuk ya da ekran uzayi; (4) bevel/normal yumusatma — import'ta normal yeniden hesaplama; (5) olcek normalizasyonu — `nodes/root_scale`; (6) pivot/origin duzeltme — `EditorScenePostImport._post_import()` icinde toplu. YAPILAMAYACAK olan: 72 ucgenlik kutu-insan ile 4.300 ucgenlik yumusak insani ayni siluete sokmak; Kenney binasinin 1.09 birimlik orantisini duzeltmek (olceklersen kapi/pencere oranlari insan olcusuyle uyumsuz kalir); kit parcalarinin pah genisligini esitlemek. SINIR TESTI: iki varligin ucgen/hacim yogunlugu orani 3x'i asiyorsa shader kurtarmaz — yeniden modelleme ya da aile degistirme gerekir.


- **Eşik:** Shader/palet yolu ile cozulecek kalem: 739 -> <=48 ayri albedo (olculebilir, gunler). Shader'in cozemeyecegi kalem: karakter ucgen orani 60x -> <=3x (yalniz aile degisimiyle, haftalar). Bu ikisini ayni ise listesine koymak hata olur.

- **Bizde:** Shader var, palet yok, outline yok, olcek normalizasyonu yok, pivot duzeltmesi yok, post-import betigi yok. Yani 6 kalemin 1'i yapilmis.

- **Kaynak:** <https://docs.godotengine.org/en/4.2/classes/class_editorscenepostimport.html>


#### [yuksek · saatler] Tekduze olmayan (non-uniform) rastgele olcek, kitin pah/kenar genisligini bozuyor

`games/bibo-bash/scripts/systems/world_composer.gd:313` binalari `Vector3(s, s*rng.randf_range(1.0,1.2), s)` ile olcekliyor. Modular kitlerin "tek elden cikmis" hissi, tum parcalarda AYNI pah genisligi ve AYNI duvar kalinligindan gelir. Y'de 1.0-1.2 arasi gerdiginizde dikey pahlar yatay pahlardan %20'ye kadar kalinlasir ve ayni kitten gelen iki bina farkli kitlerden gelmis gibi okunur. Ayni dosyada agaclar 2.0-3.4, park susleri 1.6-2.6 arasinda rastgele olcekleniyor; yani ayni agac modeli bir karede 0.89 birim, otekinde 1.51 birim.


- **Eşik:** Modular kit parcalarinda non-uniform olcek yasak (sx=sy=sz). Ayni modelin sahnedeki ornekleri arasindaki olcek orani <= 1.15x (bugun bina icin 3.4/2.6 = 1.31x ve Y'de ekstra 1.2x = toplam 1.57x).

- **Bizde:** Dort 3B oyunda da sahne besteciler rastgele olcek kullaniyor; bibo-bash'te en az 9 ayri `rng.randf_range` olcek cagrisi var.

- **Kaynak:** <https://kenney.nl/assets/city-kit-roads>


#### [yuksek · gunler] UAL rigi UE5 adlandirmasi, bizimki Blender adlandirmasi — 65 kemikten yalniz 1'i ortusuyor

Iki glb'nin skin.joints listesini karsilastirdim. UAL: pelvis, spine_01, clavicle_l, lowerarm_l, hand_l, calf_l, ball_l (Unreal Mannequin adlandirmasi, 65 eklem). Humans_Master: Hips, Abdomen, Chest, LowerArm.L, Foot.L, LowerLeg.L (Blender adlandirmasi, 79 eklem). Tam isim kesisimi: 1 (yalniz "Head"). Yani UAL animasyonlarini kendi karakterlerimize takmak icin Godot'un retarget zinciri ZORUNLU. Godot 4 yolu: Skeleton3D'ye `BoneMap` + `SkeletonProfileHumanoid` ata, Bone Renamer ile profil adlarina cevir, Rest Fixer'da `Overwrite Axis`'i ac (T-poz icin), `Normalize Position Tracks`'i acarak `motion_scale` uzerinden ayak kaymasini azalt. Godot dokumani uyariyor: Overwrite Axis, orijinal Bone Rest onemliyse "korkunc sonuc" uretebilir; A-poz modellerde `Fix Silhouette` acilmali ve ayak kemikleri `filter` dizisine konmali.


- **Eşik:** 2 adet `BoneMap` .tres (biri UE5 adlandirmasi, biri Blender adlandirmasi). Retarget sonrasi kosu dongusunde ayak kaymasi <= 2 cm/adim; profil diyagraminda kirmizi/macenta uyari sayisi 0.

- **Bizde:** Depoda `BoneMap` ya da `SkeletonProfile` iceren tek dosya yok; `.tres` kaynak dosyasi sayisi sifir. Retarget hic denenmemis.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.html>


#### [yuksek · saatler] Quaternius lisansi 2026-08-28'de CC0'dan ozel lisansa (QAL v1.0) gecti — geriye donuk degil

quaternius.com/license.html bugun "Quaternius Asset License (QAL) v1.0, last updated 8/28/2026" gosteriyor. Icerik: kisisel/egitim/ticari kullanim ucretsiz, atif gerekmez; AMA varliklari "standalone veya bundled asset product" olarak yeniden satmak/dagitmak yasak, ve fikri mulkiyet Quaternius'ta kaliyor — bu CC0 DEGIL. Kritik madde (Bolum 7): "Changes will not apply retroactively to Assets you've already obtained under an earlier version." Paket sayfalari (ornegin Universal Animation Library, Ultimate Modular Characters) ve indirilen arsivlerin icindeki License.txt hala CC0 diyor — iki kaynak celisiyor. Depodaki arsivlerimizi actim: `assets/quaternius/Ultimate Modular Men- Feb 2022/License.txt` ve `Universal Animation Library 2[Standard]/License.txt` acikca "CC0 1.0 Universal Public Domain Dedication" yaziyor.


- **Eşik:** 23 Quaternius klasorunun 23'unde: arsiv md5 + indirme tarihi + License.txt kopyasi kayitli olacak (bugun License.txt var, indirme tarihi + md5 yok). Bu uc satir olmadan yeni bir indirme YAPILMAYACAK.

- **Bizde:** Dort oyunda Quaternius varligi sevk ediliyor; `games/*/assets/models/humans/LICENSE.txt` CC0 diyor ve "2026-08-12'de resmi paket sayfasindan teyit edildi" notu dusulmus — QAL tarihinden (2026-08-28) ONCE. Yani bugunku durumumuz guvenli, ama kanit zinciri eksik (md5 yok). Yeni indirme yapilirsa QAL gecerli olur.

- **Kaynak:** <https://quaternius.com/license.html>


#### [yuksek · gunler] KayKit (Kay Lousberg): 18 paketlik TEK ELDEN CC0 aile, karakter animasyonlari dahil

kaylousberg.com/game-assets 18 paket listeliyor: Complete Collection, RPG Tools, Holiday Bits, Character Animations, Forest Nature, Platformer, Resource Bits, Block Bits, Medieval Hexagon, Characters: Skeletons, Characters: Adventurers, Dungeon Remastered, Halloween Bits, Restaurant Bits, Prototype Bits, Furniture Bits, Space Base Bits, City Builder Bits. Dungeon Remastered: ucretsiz katmanda 200+ varlik, "Extra" 7.95 USD'de 275+ varlik ve 6 alternatif doku, "Source" 11.95 USD. Lisans sayfada acik: "Free for personal and commercial use, no attribution required. (CC0)" — itch.io asset license alani "Creative Commons Zero v1.0 Universal". Formatlar .FBX / .GLTF / .OBJ. Character Animations paketi 29 animasyon, CC0, "compatible with all previous and future KayKit character assets" diyor — yani karakter + animasyon + cevre AYNI ELDEN. Bizim icin anlami: bibo-tumble (parkur) ve bibo-market (ic mekan) icin Kenney + Quaternius karisimina alternatif olarak tek aile.


- **Eşik:** Pilot olcum: bibo-tumble'in 228 parkur modelini KayKit Platformer + Prototype Bits ile degistir, ayni kareyi cek, ayri albedo sayisini ve karakter/prop ucgen oranini olc. Hedef: ayri albedo <= 48, karakter/prop ucgen orani <= 3x.

- **Bizde:** Depoda 0 KayKit varligi. 14+ paket kullaniliyor ama bu 18 paketlik tek-elden aile hic degerlendirilmemis.

- **Kaynak:** <https://kaylousberg.itch.io/kaykit-dungeon-remastered>


#### [yuksek · saatler] Poly Haven ve ambientCG: CC0 ve yeniden dagitima acik — ama MODEL icin degil, ISIK/ZEMIN icin

Poly Haven lisans sayfasi net: "Our assets are all licensed as CC0", "You can use our assets for any purpose", "You do not need to give credit", ve acikca "You can redistribute them" — sattiginiz bir urun icinde bile. Sinir: logo, avatar, ornek render ve metin CC0 degil; ayrica ToS izinsiz scraping'i yasakliyor (yani toplu indirme betigi yazmayacagiz). ambientCG de CC0: "free to use without attribution - even in commercial circumstances"; icerik PBR yuzeyler (atlas + decal), HDRI (ve HDRI element'leri), Substance dosyalari ve 3D varliklar/arazi. Bu ikisinin bizim icin degeri MODEL degil ISIK ve ZEMIN: dort 3B oyun tek bir HDRI ailesinden aydinlatilirsa, farkli paketlerden gelen yuzeyler ayni gokyuzunu yansitir ve bu tek basina bir butunluk katmani uretir.


- **Eşik:** 3B oyun basina 1 HDRI (veya tek ortak gradient sky), dort oyunda ayni aileden. Ortam isigi enerjisi (sky_energy) oyunlar arasi fark <= %10. stylized_surface'in `sky_color` / `ground_color` uniform'lari dort oyunda ayni degerde.

- **Bizde:** Depoda HDRI yok. `stylized_surface.gdshader` hemisferik ambient'i uniform ile aliyor (`sky_color` #8CB3F2 civari, `ground_color` #4D4238 civari) ama bu degerlerin dort oyunda ayni olup olmadigi kayit altinda degil — paylasilan .tres olmadigi icin de olamaz.

- **Kaynak:** <https://polyhaven.com/license>


#### [yuksek · gunler] Import boru hatti tamamen bos: 881/881 dosyada import_script boş, _subresources={}

`games/bibo-bash/assets/models/*/*.import` dosyalarinin tamaminda: `import_script/path=""` (881 kez), `_subresources={}` (881 kez), `nodes/root_scale=1.0` (881 kez), `nodes/apply_root_scale=true` (881 kez). Yani hicbir toplu islem import aninda yapilmiyor; tum malzeme donusumu RUNTIME'da `stylize.gd` sahne agacini gezerek yapiliyor. Godot'un dogru yolu `EditorScenePostImport`: `_post_import(scene)` imzali tool betigi, sahne kokunu alip degistirilmis halini dondurur. Bu tek yerde: paket basina olcek, malzeme adi -> palet eslemesi, pivot duzeltme, mesh yeniden adlandirma, gereksiz malzeme tekilestirme yapilabilir. Forum kaynaklarinin uyardigi tuzak: post-import'ta mesh seviyesinde yapilan malzeme degisiklikleri `.godot` klasorunde saklanir — klasor silinince geri doner; o yuzden `material_override` yerine kaynak uzerinde calisilmali ve her degisiklikten sonra `--import` kosulmali (depodaki "bayat ice aktarma" hafiza notuyla ayni tuzak).


- **Eşik:** Dort 3B oyunda da `import_script/path` dolu. Runtime'da malzeme donusumu icin gezilen dugum sayisi 0 (bugun sahne boyu). Her palet/atlas degisikliginden sonra `godot --headless --import` zorunlu; CI kapisi bunu dogrular.

- **Bizde:** Sifir post-import betigi; `stylize.gd` her sahne acilisinda tum agaci geziyor ve `StandardMaterial3D`'yi `ShaderMaterial`'e ceviriyor (hafizadaki "malzeme donusumu korlestirir" notunun kaynagi).

- **Kaynak:** <https://docs.godotengine.org/en/4.2/classes/class_editorscenepostimport.html>


#### [orta · saatler] Mixamo: ticari kullanim serbest gorunuyor ama bizim icin YANLIS arac — ve resmi metin dogrulanamadi

Adobe'nin kendi sayfalarina erisemedim (helpx.adobe.com/.../mixamo-faq.html HTTP 403, mixamo.com/faq HTTP 404) — yani resmi 2026 metni DOGRULANAMADI. Ikincil kaynaklarin ortak noktasi: karakterler ve animasyonlar kisisel/ticari/kar amaci gutmeyen projelerde telifsiz kullanilabiliyor, ama HAM dosyalarin bagimsiz varlik olarak yeniden dagitimi yasak. Bu yasak bizim icin belirleyici: depomuz ve ileride paylasilabilecek varlik klasorlerimiz "redistribution" sayilabilir. Godot tarafinda ayrica teknik tuzak var: Mixamo kemik adlari ":" iceriyor (mixamorig:Hips), Godot bunu `mixamorig_Hips` olarak sanitize ediyor ve BoneMap otomatik eslemesi takiliyor; ufbx importer mesh'leri dugum yerine DOGRUDAN olcekliyor, Blender varsayilan 100x export ettigi icin "FBX Units Scale" secenegi gerekiyor.


- **Eşik:** Politika: Mixamo kaynakli varlik sayisi = 0. Gerekce: ayni isi CC0 UAL (86 animasyon, zaten depoda) redistribution kisiti olmadan yapiyor.

- **Bizde:** Mixamo kullanilmiyor — bu dogru karar, ama yazili politika olarak kayitli degil; bir sonraki oturumda "animasyon lazim" deyip Mixamo'ya gidilmesi riski acik.

- **Kaynak:** <https://godotengine.org/article/introducing-the-improved-ufbx-importer-in-godot-4-3/>


#### [orta · saatler] Poly Pizza / Sketchfab / itch.io tekil modeller: "ucretsiz" CC0 demek degil, ve butunluk icin aktif zararli

Poly Pizza 10.700+ ucretsiz low-poly model sunuyor ve Google Poly arsivinin uzerine kurulmus. Google'in kendi lisans sayfasi orijinal Poly iceriginin CC-BY 3.0 oldugunu, ATIF gerektigini soyluyor — CC0 degil. Sketchfab tarafinda da benzer: CC0 ozel bir kategori ve 2020-2021 duyurularina gore CC0 adanmasi esas olarak kulturel miras kurumlarina acikti; ucretsiz indirilebilir modellerin cogunlugu CC-BY. 2026 durumu bu kaynaklardan DOGRULANAMADI. Ama bizim icin asil mesele lisans bile degil: tekil yazarlardan toplanan modeller tanim geregi 10 farkli stil demek — bizim bugunku hastaligimizi endustriyel olcekte cogaltir.


- **Eşik:** Politika: tekil-yazar kaynaklarindan (Poly Pizza, Sketchfab tek model, itch.io tekil varlik) import = 0. Yalniz tek elden, >=50 varlikli, ayni atlasi/paleti paylasan paketler alinir.

- **Bizde:** Bugun tekil import yok (iyi) ama yazili kural da yok; `docs/ASSET_SOURCE_MATRIX.md` bu kaynaklari "Tier C: per-asset legal read" diye isaretliyor — lisans acisindan dogru, STIL acisindan hic bahsetmiyor.

- **Kaynak:** <https://support.google.com/poly/answer/7418679>


#### [orta · haftalar] Ucretli secenekler: Synty tek-aile sorununu cozer ama bizim dilimizle carpisir; Kitbash3D ve Fab mobil icin yanlis

Synty POLYGON: syntystore.com'da Dungeon Pack 72.86 GBP (normal 145.71 GBP), Sci-Fi Worlds 488.68 GBP, abonelik 29.14 GBP/ay'dan basliyor; Unity Asset Store'daki ayni paketler 24.99-174.99 USD araliginda (indirimli). Synty'nin avantaji gercek: tek studyo, tek stil, yuzlerce paket — "tek aile" sorununu bir kalemde cozer. Dezavantaji: Synty'nin dili "stylized realistic low-poly", bizim dilimiz Kenney blocky; ikisini karistirmak bugunku hastaligin aynisidir, sadece pahalisi. Ayrica Synty lisansi (bundle'larda) koltuk basina olabiliyor — bu dogrulanmali. Kitbash3D Cargo: 708 USD/yil (KB3D kutuphanesi), 948 USD/yil (Greyscalegorilla ile bundle), takim 99 USD/kullanici/ay (4 koltuk min), ucretsiz Cargo hesabi yalniz KISISEL kullanim. Kitbash3D film/arch-vis yogunlugunda — mobil icin yanlis araç. Fab/Quixel: ucretsiz donem 2024 sonunda bitti; varliklar 0.99 USD'den, prosedurel kit 4.99 USD, paket 24.99 USD; 2024'te ucretsiz alinmis olanlar Fab Standard License altinda kaliyor.


- **Eşik:** Karar kurali: ucretli paket ancak su kosulda alinir — (a) tek studyodan, (b) >=300 varlik, (c) mevcut 8 oyunun EN AZ birinin TUM 3B setini tek basina karsiliyor, (d) ucgen medyani <= 600. Kismi satin alma (bir Synty paketi + mevcut Kenney) YASAK: yeni bir karisim demektir.

- **Bizde:** Bugun 0 TL odenmis, tamami ucretsiz/CC0. Ucretli gecis yapilacaksa bu bir OYUNUN TAMAMINI degistirmek demektir, karisima eklemek degil.

- **Kaynak:** <https://kitbash3d.com/pages/pricing>


#### [orta · saatler] Kategori kirliligi: yaris pisti parcalari `vehicles/` icinde, duz decal'lar `city/` icinde

bibo-bash/assets/models/vehicles icinde 157 glb var ve en buyugu `track-road-wide-corner-large.glb` (5.20 birim) — bu bir arac degil, Kenney Toy Car Kit'in PIST parcasi. Klasorun en buyuk kenar medyani 4.341 birim, ki arac icin fazla; cunku icerik karisik. `city/` klasorunun Y medyani 0.000 — icerigi `Decal_Crosswalk_Wide.glb` (11.42 birim genislik) gibi duz prototype decal'lar; bunlar "sehir modeli" degil, zemin kaplamasi. Klasor adi kaynak paketi ile ortusmeyince hem otomatik palet eslemesi hem de olcek normalizasyonu imkansizlasir: "vehicles klasorune 1 metre = 1 birim uygula" diyemezsiniz cunku icinde pist var.


- **Eşik:** Her klasor TEK kaynak pakete karsilik gelir ve klasorde bir `SOURCE.txt` bulunur (paket adi, seri etiketi, indirme tarihi, md5, lisans). Karisik klasor sayisi 0 (bugun en az 2: vehicles, city).

- **Bizde:** 33 model klasorunun hicbirinde kaynak paket kaydi yok; yalniz 12 klasorde LICENSE.txt var.

- **Kaynak:** <https://kenney.nl/assets/category:3D?sort=update>


#### [orta · saatler] Mesh adlari semantik degil: Humans_Master icinde 48 mesh "Cube.049" bicinde

`Humans_Master.glb`'nin 48 mesh'inin adlari Cube.025, Cube.039, Cube.049, Cube.211, Cube.220 ... bicinde. En buyugu 4.854 ucgen, medyan 1.073. Bu adlandirma ile: hangi mesh sapka, hangisi govde, hangisi bacak — kod bilemez; takilabilir parca sistemi kurulamaz; LOD secimi yapilamaz; malzeme adi -> palet eslemesi yapilamaz. Karsilastirma: dokusuz paketlerde malzeme adlari semantik (grass, dirt, stone, woodBark, leafsDark, road) — toplam 157 ad. Yani palet eslemesi icin kullanilabilecek SEMANTIK bilgi zaten var, ama en kritik varlikta (karakter) yok.


- **Eşik:** Her mesh adi `<aile>_<parca>_<varyant>` kalibinda (ornek: `human_torso_a`). Kaliba uymayan mesh orani <= %2 (bugun Humans_Master'da %100). Dogrulama: tek bir python betigi tum glb'leri gezip raporlar.

- **Bizde:** Adlandirma sozlesmesi yok; dolayisiyla toplu isleme ve palet eslemesi karakterlerde calismaz.

- **Kaynak:** <https://extensions.blender.org/add-ons/easymesh-batch-exporter/>


#### [dusuk · haftalar] Kendi uretimimiz (Blender + Geometry Nodes): modular kit gercekci, 881 modeli yeniden uretmek degil

Gerçekçi olan is akisi: blockout mesh'in yuzlerine duvar/pencere/cati parcasi yerlestiren Buildify tarzi bir GN agaci + `bpy` dongusuyle varyant basina GN girdisini degistirip her varyanti ayri GLB olarak export etmek. Kritik export hijyeni kaynaklarda tekrarlaniyor: GN modifier'i export ONCESI apply edilmeli, ve otomatik ucgenlemeye guvenmek yerine Group Output'tan hemen once bir Triangulate node'u konmali. Otomatik LOD icin onerilen yaklasim merge distance + minimum face size ile seviye basina %50 / %25 / %10 ucgen hedefi; ama kaynaklar otomatik decimation'un hangi detayin korunacagi uzerinde kontrol birakmadigi icin hatali olabilecegini soyluyor — Godot'un kendi `meshes/generate_lods` secenegi zaten acik ve bizde calisiyor, yani LOD'u Blender'da uretmeye gerek yok. Trim sheet / UV atlas icin TAM bir hazir boru hatti bulunamadi — bu parca elle kurulacak. Toplu export icin EasyMesh Batch Exporter LOD hiyerarsisi ve motor adlandirma sozlesmesi destekliyor.


- **Eşik:** Gercekci is yuku: 1 modular kit (~40 parca, tek palet, tek pah genisligi) = gunler. 881 modeli yeniden modellemek = haftalar+ ve GEREKSIZ. Oncelik: yeni model uretmek degil, var olanlari tek metre + tek palete sokmak.

- **Bizde:** Blender ile uretim hic denenmemis; `meshes/generate_lods=true` zaten acik (881/881), yani LOD tarafinda eksik yok. Trim sheet yok, ama Kenney atlasi zaten trim sheet islevi goruyor.

- **Kaynak:** <https://www.strayspark.studio/blog/blender-geometry-nodes-game-dev-2026>


#### [dusuk · haftalar] Insan uretimi araclar (Human Generator) bizim stilimize yanlis — ve GPL/ticari lisans ayrimi var

Human Generator (Blender eklentisi, Superhive): ticari lisans 128 USD, kisisel/portfolyo/egitim lisansi 68 USD, Blender 3.6-5.2 destegi, rigged, sac/kiyafet/yuz ifadesi/poz kutuphanesi uretiyor. Cikti FOTOGERCEKCI insan — bizim blocky/toon dunyamizla taban tabana zit. The Base Mesh ise 1250+ CC0 base mesh sunuyor, "100% Free. CC0 License", temel UV'ler dahil — ama bunlar heykeltiraslik icin BASE MESH, oyun varligi degil; bizim icin yalniz kendi karakterimizi modellerken baslangic noktasi olabilir. Polygon Runway ise varlik degil KURS satiyor (49-249 USD araliginda); varlik lisansi sayfada belirtilmiyor — varlik kaynagi olarak degerlendirilemez.


- **Eşik:** Karar: fotogercekci insan ureticisi satin alinmaz (stil carpismasi). Kendi karakter ailemiz gerekirse The Base Mesh (CC0) baslangic + tek pah genisligi + tek palet; hedef karakter basina <= 1.200 ucgen (Kenney 72 ile Quaternius 4.300 arasinda, prop medyani 132'ye yakin taraf).

- **Bizde:** Kendi karakter uretimi yok; iki yabanci karakter ailesi (72 tri ve 4.300 tri) yan yana sevk ediliyor.

- **Kaynak:** <https://superhivemarket.com/products/humgen3d>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Kenney — City serisi (4 paket)](https://kenney.nl/assets/series:City) | CC0 1.0 Universal (paket sayfasind | evet | City Kit (Roads) ~90 dosya, City Kit (Commercial), City Kit (Suburban), City Kit (Industrial) + Road Textures. Tek palet | Kenney City — ayni colormap atlasi, ayni pah genisligi, karo tabanli b | bibo-bash (ana sehir), bibo-dash (binalar). Eksik  |
| [Kenney — Mini serisi (7 paket)](https://kenney.nl/assets/series:Mini) | CC0 1.0 Universal | evet | Mini Skate, Mini Dungeon, Mini Forest, Mini Market, Mini Arcade, Mini Characters (25 dosya, animasyonlu, 2024), Mini Are | Kenney Mini — City'den AYRI bir aile; ikisini karistirmak stil karisim | Yalniz Mini Arcade kullaniliyor. Mini Market bibo- |
| [Kenney — Blocky Characters](https://kenney.nl/assets/blocky-characters) | CC0 1.0 Universal | evet | 20 dosya, animasyonlu, surum 2.0 ("Completely remade", orijinal 2016). Karakter basina 72 ucgen, 6 primitive, 1 malzeme, | Seri etiketi YOK — yani Kenney'in kendi siniflandirmasinda ailesiz bir | Dort 3B oyunda da `characters/` klasorunde (18+6+8 |
| [Kenney — Animated Characters 3](https://kenney-assets.itch.io/animated-characters-3) | CC0 1.0 (itch.io asset license ala | evet | Rigged model + 4 skin (insan/zombi, erkek/kadin) + 3 animasyon (Idle, Jump pozu, Running). Format GLB ve FBX oldugu ucun | Kenney "Animated Characters" grubu (kenney.nl'deki series:Animated-Cha | Kullanilmiyor |
| [Quaternius — 83 paket (Ultimate / Styl](https://quaternius.com/) | DIKKAT: Site genel lisansi 2026-08 | evet | 83 paket, 19'u "Ultimate" adli. Depomuzda 23 klasor: Ultimate Modular Men, Universal Base Characters, Stylized Nature Me | TEK AILE DEGIL — site paketleri Modular / Ghibli / Textured / Stylized | Dort 3B oyunda `humans/` (Ultimate Modular Men) ve |
| [Quaternius — Universal Animation Libra](https://quaternius.com/packs/universalanimationlibrary.html) | CC0 1.0 Universal (paket sayfasind | evet | UAL1: 43 animasyon; UAL2: 43 animasyon (olculdu, depodaki glb'lerden). 65 eklemli evrensel insanimsi rig, UE5 adlandirma | Rig-agnostik — herhangi bir karaktere retarget edilebilir, stil tasima | HICBIRI — `assets/quaternius/` altinda duruyor, 86 |
| [KayKit (Kay Lousberg) — 18 paket](https://kaylousberg.itch.io/kaykit-dungeon-remastered) | CC0 1.0 Universal; sayfa metni: "F | evet | 18 paket: Dungeon Remastered (ucretsiz 200+, Extra 275+ ve 6 alternatif doku 7.95 USD, Source 11.95 USD), Character Anim | TEK ELDEN tek aile — Character Animations paketi "compatible with all  | HICBIRI — depoda 0 KayKit varligi |
| [Poly Haven](https://polyhaven.com/license) | CC0 — "Our assets are all licensed | evet | HDRI, doku ve 3D model. Sinir: logo/avatar/ornek render/metin CC0 DEGIL; ToS izinsiz scraping'i yasakliyor (toplu indirm | Fotogercekci — MODEL olarak bizim toon dunyamiza uymaz; degeri HDRI ve | Kullanilmiyor; dort 3B oyun icin ortak HDRI kaynag |
| [ambientCG](https://ambientcg.com/) | CC0 — "free to use without attribu | evet | PBR yuzeyler (malzeme, atlas, decal), HDRI ve HDRI element'leri, Substance dosyalari, 3D varliklar ve arazi. Toplam sayi | Fotogercekci PBR — model olarak degil, zemin/decal/HDRI olarak kullani | Kullanilmiyor |
| [The Base Mesh](https://www.thebasemesh.com/) | CC0 — "100% Free. CC0 License" | evet | 1250+ base mesh, temel UV'ler dahil, "Clean Topology" (quad oldugu sayfada belirtilmemis). Format sayfada listelenmemis. | Notr base mesh — stil tasimaz, baslangic noktasidir | Kullanilmiyor |
| [Poly Pizza (Google Poly arsivi uzerine](https://poly.pizza/) | Karisik — Google Poly orijinali CC | atif_ile | 10.700+ ucretsiz low-poly model, v1.1 API'si var. | YOK — yuzlerce ayri yazar, tanim geregi stil karisimi | Kullanilmiyor — kullanilmamali |
| [Sketchfab — CC0 filtresi](https://sketchfab.com/blogs/community/refine-downloadable-model-searches-with-new-license-filters) | Karisik; CC0 ayri bir kategori. 20 | dogrulanamadi | Lisans filtresi + "Downloadable" anahtari; 2021'de 2000+ CC0 model, 600.000+ ucretsiz model. | YOK — tekil yazarlar | Kullanilmiyor — kullanilmamali |
| [Synty Studios — POLYGON serisi (UCRETL](https://syntystore.com/en-gb/products/polygon-dungeon-pack) | Ozel Synty lisansi; bazi bundle'la | dogrulanamadi | Dungeon Pack 72.86 GBP (normal 145.71 GBP), Sci-Fi Worlds 488.68 GBP, abonelik 29.14 GBP/ay'dan. Unity Asset Store'da ay | TEK STUDYO, TEK STIL — "stylized realistic low-poly"; yuzlerce paket a | Kullanilmiyor |
| [KitBash3D Cargo (UCRETLI)](https://kitbash3d.com/pages/pricing) | Her planda "full commercial licens | evet | KB3D kutuphanesi 708 USD/yil, Greyscalegorilla 468 USD/yil, bundle 948 USD/yil (ilk yil %20 indirim). Checkout sayfasi 5 | Fotogercekci / sinematik — mobil toon oyun icin yanlis aile | Kullanilmiyor |
| [Fab / Quixel Megascans (UCRETLI)](https://support.fab.com/s/article/Fab-Transition-FAQs) | Fab Standard License; 2024 sonunda | evet | 2024 sonunda ucretsiz donem bitti. Tekil varlik 0.99 USD'den, prosedurel kit 4.99 USD, paket 24.99 USD. Quixel Bridge em | Fotogercekci taranmis varlik — toon mobil icin yanlis | Kullanilmiyor |
| [Human Generator (Blender eklentisi, UC](https://superhivemarket.com/products/humgen3d) | Ticari lisans 128 USD, kisisel/por | evet | Fotogercekci insan uretimi: sac, kiyafet, yuz ifadesi, poz kutuphanesi, rigged. Blender 3.6-5.2. | Fotogercekci insan — bizim blocky/toon dunyamizla taban tabana zit | Kullanilmiyor |
| [Polygon Runway](https://polygonrunway.com/) | Varlik lisansi sayfada belirtilmem | dogrulanamadi | Blender kurslari: Become a 3D Illustrator 99 USD, Arcane House 89 USD, 3D Characters and Illustrations 198 USD, Car Adve | Kurs — varlik ailesi degil | Kullanilmiyor |
| [Blender Studio — acik projeler](https://studio.blender.org/projects/) | Sayfada lisans belirtilmemis (tari | dogrulanamadi | Filmler (Cowboi, Overgrown, Singularity 2026, Wing It! 2023) ve projeler (DOGWALK, Project Gold, Settlers). Settlers: "F | Proje basina farkli — tek aile degil | Kullanilmiyor |
| [Godot Asset Store](https://store.godotengine.org/) | Liste basina degisir (ornekler MIT | dogrulanamadi | Cogunlukla eklenti/sablon/arac. 3B etiketli ornekler: Blendkit (3D Asset Library), Starter Kit City Builder, Terrain3D.  | YOK | Kullanilmiyor |

### Bütünlük kuralları (denetlenebilir)

- TEK METRE: 1 Godot birimi = 1 metre. Her paket klasoru icin tek bir `nodes/root_scale` degeri .import dosyalarina yazilir ve `apply_root_scale=true` kalir. Denetim: tum .glb.import dosyalarinda root_scale degerleri klasor basina TEKIL olmali; kodda elle yazilmis olcek carpani (scale = Vector3(s,s,s) ve rig attach parametresi) sayisi 0 olmali. Bugun: 881/881 dosyada root_scale=1.0 ve kodda en az 14 elle carpan.
- TEK PALET: `stylized_surface.gdshader`'a `palette_lut : sampler2D` + `palette_mix : hint_range(0,1)` eklenir; `palette_mix >= 0.8`. Denetim betigi tum glb'lerden albedo/atlas renklerini cikarip sahnedeki AYRI albedo sayisini sayar: <= 48 olmali. Bugun 739 (604 Kenney atlas rengi + 135 dokusuz baseColor).
- TEK AILE: Oyun basina en cok 2 Kenney "series" etiketi; seri etiketi olmayan paketlerden gelen model orani <= %10. Denetim: her model klasorunde zorunlu `SOURCE.txt` (paket adi, seri etiketi, surum, indirme tarihi, arsiv md5, lisans URL'si); SOURCE.txt'si olmayan klasor sayisi 0.
- TEK SILUET YOGUNLUGU: Ayni sahnede gorunen iki karakterin ucgen orani <= 3x; karakter/prop ucgen orani <= 10x. Denetim betigi her sahnenin instantiate edilen model listesini gezip oranlari raporlar. Bugun karakterler arasi 60x (72 vs ~4.300).
- TEKDUZE OLCEK: Modular kit parcalarinda non-uniform olcek yasak (sx = sy = sz, tolerans %1). Ayni modelin sahnedeki ornekleri arasi olcek orani <= 1.15x. Denetim: world_composer/scene_composer dosyalarinda `Vector3(s, s*rng...` kalibi grep ile aranir, bulunan sayi 0 olmali.
- TEK GIRIS KAPISI: Tum toplu donusum (olcek, palet eslemesi, pivot, mesh yeniden adlandirma) `EditorScenePostImport._post_import()` icinde, import aninda yapilir. Runtime'da malzeme donusumu icin gezilen dugum sayisi 0. Denetim: `import_script/path` dort 3B oyunda da dolu; `stylize.gd`'nin agac gezme cagrisi kaldirilmis.
- KANIT ZINCIRI: Her ucuncu taraf paket icin dort satir zorunlu — kaynak URL, lisans metninin indirildigi tarih, arsiv md5, ve arsiv icindeki License.txt'nin kopyasi. Gerekce: Quaternius 2026-08-28'de CC0'dan QAL v1.0'a gecti ve degisiklik geriye donuk degil; indirme tarihi kaniti olmayan varlik savunulamaz. Denetim: 23/23 Quaternius klasoru + tum Kenney/diger klasorler icin tam.
- YENIDEN ICE AKTARMA: Atlas, palet LUT'u, .import ayari ya da post-import betigi her degistiginde `godot --headless --import` kosulur. CI kapisi, .import mtime'i kaynak dosyadan eski olan varlik sayisini sayar: 0 olmali. (Hafizadaki "bayat ice aktarma" tuzagi: bir ses isi tamamen bu yuzden kaybolmustu.)
- ADLANDIRMA: Her mesh adi `<aile>_<parca>_<varyant>` kalibinda. Kaliba uymayan mesh orani <= %2. Bugun Humans_Master'in 48 mesh'inin %100'u "Cube.NNN".
- KISMI SATIN ALMA YASAK: Ucretli bir paket (Synty vb.) ancak BIR OYUNUN TUM 3B setini tek basina karsiliyorsa alinir. Mevcut CC0 karisimina ucretli paket EKLEMEK yasaktir — bugunku hastaligin pahali versiyonudur.
- TEKIL MODEL YASAK: Poly Pizza / Sketchfab / itch.io tekil varlik import'u 0. Yalniz tek elden, >=50 varlikli, ortak atlas/palet paylasan paketler. Gerekce hem lisans (Google Poly orijinali CC-BY 3.0, atif sart) hem stil.

### Önerilen sıra

1. 1. TEK METRE (saatler, kritik). Paket basina `nodes/root_scale` degerlerini hesapla ve 881 .import dosyasina yaz: Kenney City (bina 1.093 br) icin ~2.75, Kenney Blocky karakter (2.700 br) icin 0.648 (-> 1.75 m), Quaternius Humans_Master (1.971 br) icin 0.888 (-> 1.75 m), q_env icin kendi carpani. Ardindan koddaki 14 elle olcek carpanini sil (bash 1.55, dash 1.10, tumble 1.05, market 1.05 ve world_composer'daki rastgele carpanlar). Dogrulama: dort oyunda ekrandaki insan boyu 1.75 m +-0.05 (bugun 3.055/2.168/2.070/2.835 br, %48 yayilim). Sonra `godot --headless --import`.
2. 2. NON-UNIFORM OLCEGI KALDIR (saatler, yuksek). `world_composer.gd:313` ve benzeri 9 cagri yerinde `Vector3(s, s*rng.randf_range(1.0,1.2), s)` -> `Vector3(s,s,s)` ve rastgele araligi 1.15x'e daralt. Bu, kit parcalarinin pah genisligini esitler ve "ayni kitten gelmis" hissini geri getirir.
3. 3. PALET LUT'U (gunler, kritik). `stylized_surface.gdshader`'a `palette_lut : sampler2D` + `palette_mix` ekle. 7 renklik marka paletinden 48 kademeli bir LUT uret (her marka rengi icin 6-7 deger basamagi). `palette_mix=0.85` ile 739 albedo -> <=48. Dort Kenney atlasini da LUT'tan gecirip yeniden pisir (UV'ler korunur, yalniz pikseller degisir). Her degisiklikten sonra `--import` — yoksa is sessizce kaybolur.
4. 4. POST-IMPORT BETIGI (gunler, yuksek). `EditorScenePostImport` turevi tek bir tool betigi yaz: (a) malzeme adi -> marka paleti eslemesi (157 semantik ad zaten var: grass, dirt, stone, woodBark, road ...), (b) pivot/origin duzeltme, (c) mesh yeniden adlandirma, (d) ayni renkteki malzemeleri tekillestirme. Dort 3B oyunun .import dosyalarinda `import_script/path` doldur. Boylece `stylize.gd`'nin runtime agac gezmesi kalkar.
5. 5. TEK KARAKTER AILESINE KARAR VER (gunler, kritik). Bugun 72 ucgenlik Kenney blocky ile ~4.300 ucgenlik Quaternius ayni karede. Iki yol var: (A) her yerde Quaternius (daha zengin animasyon, UAL ile uyumlu) ve Kenney karakterlerini sil; (B) her yerde Kenney Animated Characters / Mini Characters ailesi (CC0, 25 dosya, animasyonlu) ve Quaternius karakterlerini sil. Olcut: karakter/prop ucgen orani <=10x. Prop medyani 132 oldugu icin (B) daha tutarli; ama animasyon zenginligi (A)'da. Bir kare uret, yan yana bak, karari KILITLE.
6. 6. ANIMATIONTREE + BONEMAP (gunler, kritik). Humans_Master'in kendi 24 animasyonunu once bagla (retarget gerekmez, en hizli kazanc). Sonra UAL1+UAL2'nin 86 animasyonu icin iki `BoneMap` .tres uret (UE5 adlandirmasi ve Blender adlandirmasi), `SkeletonProfileHumanoid` ile otomatik esle, Bone Renamer + Rest Fixer (Overwrite Axis, T-poz) + Normalize Position Tracks ac. Dogrulama: profil diyagraminda kirmizi/macenta uyari 0, kosu dongusunde ayak kaymasi <= 2 cm/adim.
7. 7. KANIT ZINCIRI (saatler, yuksek). Her paket klasorune `SOURCE.txt`: paket adi, Kenney seri etiketi, surum, indirme tarihi, arsiv md5, lisans URL'si, License.txt kopyasi. Oncelik 23 Quaternius klasoru — cunku quaternius.com/license.html 2026-08-28'de CC0'dan QAL v1.0'a gecti ve degisiklik geriye donuk degil; bugunku kullanimimiz guvenli ama md5+tarih kaniti olmadan savunulamaz. `tools/qa/release_gate.py`'ye SOURCE.txt denetimi ekle.
8. 8. KLASOR HIJYENI (saatler, orta). `vehicles/` icindeki Toy Car Kit pist parcalarini `tracks/`'e, `city/` icindeki prototype decal'lari `decals/`'a tasi. Klasor = tek kaynak paketi kurali yoksa adim 1 ve 4 calismaz.
9. 9. ORTAK GOKYUZU (saatler, yuksek). Poly Haven veya ambientCG'den tek bir CC0 HDRI ailesi sec (ikisi de CC0, ticari kullanim ve yeniden dagitim serbest) ya da dort oyunda `stylized_surface`'in `sky_color`/`ground_color` degerlerini tek bir paylasilan kaynakta kilitle. Fark <= %10. Bu, farkli paketlerden gelen yuzeylerin ayni isigi yansitmasini saglar.
10. 10. KENNEY SERI TAMAMLAMA (saatler, orta). City Kit (Industrial) paketini al — City serisinin eksik 4. uyesi, CC0. Mini serisinden Mini Market ve Mini Characters'i degerlendir (bibo-market ve karakter ailesi icin). Seri etiketi OLMAYAN paketlerden gelen modelleri %10'un altina indir.
11. 11. KAYKIT PILOTU (gunler, orta). bibo-tumble'in 228 parkur modelini KayKit Platformer + Prototype Bits ile degistirip ayni kareyi cek. Olc: ayri albedo sayisi, karakter/prop ucgen orani, kenar yogunlugu. Tek-elden 18 paketlik CC0 aile, karisimi tamamen bitirme ihtimali olan tek ucretsiz secenek.
12. 12. UCRETLI SECENEK — SIMDILIK HAYIR (haftalar, dusuk). Synty (72.86-488.68 GBP/paket, 29.14 GBP/ay abonelik) tek-aile sorununu cozer ama "stylized realistic" dili bizim blocky dilimizle carpisir; kismi alim yeni bir karisim demektir. Kitbash3D (708-948 USD/yil) film/arch-vis yogunlugunda, mobil icin yanlis. Fab/Quixel ucretsiz donemi 2024 sonunda bitti. Adim 1-6 bitmeden hicbiri satin alinmamali — cunku bugunku sorun varlik eksikligi degil, sozlesme eksikligi.

---

## Animasyon ve oyun hissi (game feel / juice) — Umuty 8 oyun, Godot 4.6 GL Compatibility, mobil

Depoda animasyon altyapısı sanıldığı kadar boş değil: `addons/umuty_engine/` içinde `anim_kit.gd` (yay tabanlı squash/stretch + ikincil hareket), `anim_lod.gd` (20 Hz kalabalık LOD, ölçülmüş), `time_fx.gd` (çakışmaya dayanıklı hit-stop/yavaş çekim) ve `fx_library.gd` (beş katmanlı VFX) zaten yazılmış ve iyi belgelenmiş. Asıl problem KALİTE değil BENİMSEME ve TEKİLLİK: anim_kit 8 oyunun 4'ünde, time_fx 3'ünde, fx_library 4'ünde kullanılıyor; `juice.gd` aurora-2048 ve card-royale'de İKİ AYRI KOPYA olarak var ve API'leri uyuşmuyor (haptik varsayılanı birinde 16 ms, ötekinde 12 ms; sarsıntı yalnız birinde). Sahne grafında SIFIR `AnimationPlayer`, SIFIR `AnimationTree`, SIFIR `.tres` var — yani tek paylaşılan hareket sözlüğü yok; 119 tween çağrısı 30'dan fazla farklı süre sabitini koda gömüyor ve `human_rig.gd` bütün geçişleri tek bir sabit 0.12 s blend ile yapıyor. Dışarıdan iki büyük fırsat çıktı: Godot 4.6 IK'yi geri getirdi (TwoBoneIK3D/FABRIK3D/CCDIK3D — ayak oturtma artık mümkün) ve Quaternius Universal Animation Library 2 (Ocak 2026, 130+ CC0 animasyon) yayımlandı. Bütünlüğü sağlayacak şey yeni varlık değil, TEK BİR hareket belirteç dosyası (`motion_tokens.tres`) ve onu zorunlu kılan bir kapı.


### Bulgular


#### [kritik · gunler] Sahne grafında SIFIR AnimationTree / AnimationPlayer: bütün geçişler tek sabit 0.12 s blend

Depo taraması: `grep -rho 'type="AnimationPlayer"' games/*/scenes` → 0; `AnimationTree` → 0 (scenes+scripts). Dört 3B oyunun karakterleri `human_rig.gd` ile sürülüyor; animasyon `Humans_Master.glb` içinden `find_child("AnimationPlayer")` ile RUNTIME'DA bulunuyor ve `_ap.play(klip, 0.12)` ile oynatılıyor. Yani: (a) idle→walk→run→jump geçişlerinin HEPSİ aynı 0.12 s çapraz geçişi kullanıyor — oysa idle→walk uzun (0.25-0.35 s), run→jump kısa (0.05-0.08 s) olmalı; (b) geçiş koşulu yok, `travel()` yok, durum makinesi oyun kodunda string karşılaştırmasıyla taklit ediliyor; (c) blend süresi tek bir oyunun tek bir dosyasına gömülü, diğer üç oyun aynı sabiti kopyalamış. Godot resmi AnimationTree belgesi `AnimationNodeStateMachineTransition` üzerinde geçiş başına `xfade_time`, `xfade_curve`, `switch_mode` (Immediate/Sync/AtEnd), `priority`, `advance_condition` ve `advance_expression` sunuyor; `advance_expression` ile `velocity > 0` gibi ifadeler doğrudan yazılabiliyor ve `advance_expression_base_node` değişkenlerin tutulduğu düğümü gösteriyor.


- **Eşik:** Dört 3B oyunda tek bir `AnimationNodeStateMachine` kaynağı (`locomotion.tres`), en az 6 durum (idle/walk/run/jump/fall/land) ve geçiş başına AYRI xfade: idle↔walk 0.30 s, walk↔run 0.20 s, *→jump 0.06 s, fall→land 0.08 s. Kod içinde kalan sabit blend sayısı = 0. `AnimationNodeStateMachineTransition.xfade_time` varsayılanı 0.0'dır, yani her geçiş AÇIKÇA ayarlanmalı.

- **Bizde:** games/bibo-bash|dash|market|tumble/scripts/systems/human_rig.gd satır 342: `_ap.play(klip, 0.12)` — dört oyunda da aynı tek sabit. Sahne dosyalarında hiç AnimationPlayer/AnimationTree düğümü yok.

- **Godot:** AnimationTree + AnimationNodeStateMachine (root), AnimationNodeStateMachineTransition.xfade_time / xfade_curve / switch_mode / advance_expression, parameters/playback.travel(), AnimationMixer.callback_mode_process

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html>


#### [kritik · gunler] Hareket belirteci (motion token) dosyası yok: 119 tween, 30'dan fazla dağınık süre sabiti

Depo taraması: 8 oyunda toplam 119 `create_tween()` çağrısı; süre sabitleri 0.06, 0.07, 0.08, 0.09, 0.10, 0.12, 0.13, 0.14, 0.15, 0.16, 0.18, 0.20, 0.22, 0.24, 0.26, 0.28, 0.30, 0.35, 0.40, 0.45, 0.50, 0.60, 0.70, 0.90, 1.03, 1.10, 1.20, 1.60 — hiçbiri bir kaynaktan gelmiyor, hepsi elle. Easing dağılımı: EASE_OUT 72, EASE_IN_OUT 8, EASE_IN 3; TRANS_BACK 36, TRANS_QUAD 20, TRANS_SINE 19, TRANS_EXPO 7, TRANS_ELASTIC 7, TRANS_CUBIC 3, TRANS_QUART 1. Material Design 3 tam bir süre+eğri belirteç tablosu veriyor: short1-4 = 50/100/150/200 ms, medium1-4 = 250/300/350/400 ms, long1-4 = 450/500/550/700 ms, extra_long = 900/1400 ms; eğriler emphasized `cubic-bezier(0.2,0,0,1)`, emphasized_decelerate `(0.05,0.7,0.1,1)`, emphasized_accelerate `(0.2,0,1,1)`, standard_decelerate `(0,0,0,1)`, standard_accelerate `(0.3,0,1,1)`, legacy `(0.4,0,0.2,1)`. Bütünlük tam olarak burada kırılıyor: 0.22 ile 0.24 arasındaki fark kimsenin kararı değil, yazım kazası.


- **Eşik:** Tek bir `shared/motion_tokens.tres` (Resource): SURE_KISA=0.10, SURE_ORTA=0.20, SURE_UZUN=0.35, SURE_SAHNE=0.50, SURE_KUTLAMA=0.90 — BEŞ değer, daha fazlası değil. Kodda bu beş sabitin dışında literal süre sayısı = 0. Taramayla denetlenebilir: `grep -rE 'tween_property\([^)]*,\s*[0-9]' games/` sonucu 0 satır.

- **Bizde:** 119 tween çağrısı, 28+ ayrı süre sabiti, 0 adet .tres kaynak dosyası (find games -name '*.tres' → 0).

- **Godot:** Resource + @export (motion_tokens.tres), preload(), Curve + CurveTexture (sample_baked) özel eğriler için, Tween.tween_method ile Curve örneklemesi

- **Kaynak:** <https://docs.rs/material-rs/latest/src/material_rs/theme/motion.rs.html>


#### [kritik · gunler] Skeleton3D GİZLİYKEN BİLE CPU yiyor — bizim kendi ölçümümüz bağımsız olarak doğrulanıyor

`anim_lod.gd` yorumumuzda bibo-tumble karesinin 24.5 ms olduğu, 13 oynatıcıyı duraklatmanın kareyi 4.98 ms'ye indirdiği, uzaktaki figürleri durdurmanın HİÇBİR ŞEY kazandırmadığı yazıyor. Godot'nun kendi hata izleyicisinde aynı sınıf bulgular var: #108997 (4.5 beta) Skeleton3D düğümlerinin görünürlük ebeveyni veya görünürlük menzili ile GİZLENMİŞ olsalar bile hareket ederken ciddi CPU tükettiğini bildiriyor; #93568 (4.3 beta) iskeletli sahnede 30 ms'nin üzerinde CPU kare süresi, iskeletsiz kopyada ~3 ms ölçüyor ve işin çoğunu tek çekirdeğin yaptığını söylüyor; #101494'te AnimationTree ve AnimationPlayer'ın process mode'unu kapatmak ~2.4k örnekli sahnede büyük kazanç veriyor, GPU ayarları hiçbir şey değiştirmiyor; #65199'da AnimationTree'nin fizik geri çağrısını kullanması 107 kemikli iskelette sert düşüş yapıyor. Yani AnimationTree'ye geçerken `callback_mode_process` seçimi performansın kendisidir, bir detay değil.


- **Eşik:** AnimationTree'ye geçişten SONRA bibo-tumble/bash/dash/market oynanış karesi ≤ 16.7 ms (hedef cihaz, 60 fps). Aynı anda `active = true` olan AnimationMixer sayısı ≤ 12; geri kalanı anim_lod'un 20 Hz kuyruğunda. AnimationTree.callback_mode_process = ANIMATION_CALLBACK_MODE_PROCESS_IDLE (fizik DEĞİL) — fizik modu yalnız root motion kullanan oyuncu rig'inde. Geçiş öncesi/sonrası kare süresi aynı sahnede ölçülüp belgeye yazılacak.

- **Bizde:** anim_lod.gd yazılmış ve ölçülmüş ama `AnimLod` yalnız 3 yerde geçiyor, `anim_lod` string'i 0 yerde — yani fiilen bir oyunda kurulu. AnimationTree hiç yok, dolayısıyla callback_mode seçimi henüz yapılmamış bir karar.

- **Godot:** AnimationMixer.callback_mode_process (IDLE/PHYSICS/MANUAL), AnimationMixer.active, AnimationMixer.advance() (manuel kip), VisibleOnScreenNotifier3D, anim_lod.gd 20 Hz kuyruğu

- **Kaynak:** <https://github.com/godotengine/godot/issues/108997>


#### [kritik · gunler] Girdi→tepki penceresi hiç ölçülmemiş; eşik 100 ms ve bu alt sınır değil hedef

Steve Swink'in Game Feel tanımı gerçek zamanlı kontrolü düzeltme döngüsünün 100 ms'nin ALTINDA kalması olarak koyuyor; game feel'i gerçek zamanlı tepki + benzetilmiş uzay + cila üçlüsünün kesişimi sayıyor ve altı parçaya ayırıyor (girdi, tepki, bağlam, cila, metafor, kural). Mick West'in bandı daha dar: 50-100 ms "tight/responsive" hissettirir, ~200 ms'nin ötesi hantal. İnsan tarafında algıla-düşün-davran döngüsü ~240 ms. Mobilde bu bütçe daha da sıkıdır çünkü dokunmatik ekranın kendi gecikmesi (panel tarama + vsync) zaten 40-80 ms yiyebilir; yani oyunun kendi payı pratikte 30-50 ms'dir. Bizim sekiz oyunumuzda bu hiç ölçülmemiş ve ölçen bir araç yok (44 QA aracı var, hiçbiri gecikme ölçmüyor).


- **Eşik:** Dokunma olayı ile ilk piksel değişimi arasındaki süre ≤ 2 kare (33 ms @60) — ölçüm: yüksek hızlı kamera yerine, dokunma anında `Time.get_ticks_usec()` damgası + ilk çizilen karede ikinci damga, 200 örnek, p95 ≤ 50 ms. Yavaş çekim/hit-stop SIRASINDA bile girdi kaydı kabul edilmeli (giriş kuyruğu time_scale'den bağımsız). Bu ölçüm `tools/qa/` altında yeni bir kapı olacak.

- **Bizde:** Girdi gecikmesi ölçülmüyor. night-hunt/scripts/systems/touch_controls.gd tween kullanıyor ama tepki süresi bilinmiyor. Hit-stop sırasında girdinin ne olduğu test edilmemiş (Engine.time_scale girdi işlemeyi de yavaşlatır).

- **Godot:** Input.is_action_just_pressed + Time.get_ticks_usec(), Engine.time_scale'den bağımsız girdi tamponu, DisplayServer vsync ayarı, Performance.get_monitor(Performance.TIME_PROCESS)

- **Kaynak:** <https://en.wikipedia.org/wiki/Game_feel>


#### [kritik · gunler] juice.gd İKİ AYRI KOPYA ve API'leri uyuşmuyor — sahibin teşhisinin en net kanıtı

`games/aurora-2048/scripts/systems/juice.gd` 224 satır, `games/card-royale/scripts/systems/juice.gd` 129 satır; aynı adı taşıyorlar, aynı kavramı (ses + haptik + parçacık patlaması) sahipleniyorlar ama farklı dosyalar. aurora'da olan ve card-royale'de OLMAYAN: `bind()`, `begin_move()`, `merge_sound()`, `duck()`, `add_trauma()`, `nudge()`, `_process()` sarsıntı döngüsü, `apply_levels()`, `_ensure_bus()`, `_start_music()`. card-royale'de olan ve aurora'da OLMAYAN: `_havuz()` (ses havuzu). Ortak olanlar bile uyuşmuyor: `burst()` aurora'da `amount: int` zorunlu, card-royale'de `amount := 20` varsayılanlı; `haptic()` biri 16 ms biri 12 ms. Bu, "her bir görseli sesi içeriği animasyonu oyundaki diğer kısımlarla çok uyumsuz, herbiri bağımsız" teşhisinin tam olarak kod karşılığıdır: aynı kavram iki kez, iki farklı kararla yazılmış ve hangisinin doğru olduğunu söyleyen bir yer yok. Diğer altı oyunda ise hiç `juice.gd` yok — yani kavramın üçüncü bir durumu olarak "hiç yok" da mevcut.


- **Eşik:** Depoda `juice.gd` adlı dosya sayısı = 1 (yalnız `addons/umuty_engine/scripts/` altında) ve sekiz oyunun hepsi onu autoload olarak kurar. Dosya adı veya sınıf adı tekrarı taraması: aynı temel adı taşıyan ama içeriği farklı olan dosya çifti = 0. Bu tarama `tools/qa/` altında kapı olacak.

- **Bizde:** İki ayrı juice.gd (224 ve 129 satır), 15 ve 6 fonksiyon, ortak fonksiyonların imzaları farklı. aurora'da trauma sarsıntısı var, card-royale'de yok. Diğer altı oyunda juice.gd yok.

- **Godot:** addons/umuty_engine/ altında tek autoload (project.godot [autoload]), Resource (.tres) ile oyun başına yalnız PARAMETRE farkı, class_name ile tek sınıf adı

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_curve.html>


#### [kritik · gunler] "30 küçük ayar" dersi: tek başına hiçbiri oyun değiştirmez, hepsi birlikte değiştirir

Jan Willem Nijman'ın INDIGO Classes 2013'teki "The Art of Screenshake" sunumu sıkıcı bir yandan kaydırmalı nişancıyı alıp üzerinde 30 küçük değişiklik gösteriyor; Game Developer'ın özeti iki somut örnek veriyor: ekranı oyuncunun ATEŞ YÖNÜNÜN TERSİNE sarsmak, ve düşmanlara öldüklerinde %33 olasılıkla ZARARSIZ patlama vermek. İkinci örnek önemli çünkü oynanışa HİÇ dokunmuyor, yalnız izlemeyi heyecanlandırıyor — yani "içerik" eklemeden algılanan zenginlik üretiyor. Tam 30 maddenin listesi bulunamadı (sunum videosu ve slaytlar arşivde; DOĞRULANAMADI). Bizim bağlamımızda ders metodolojik: sekiz oyunda tek tek 30 ayar yapmak 240 ayar demektir ve bu yönetilemez; onun yerine bu 30 ayarın OYUN-BAĞIMSIZ olanları (sarsıntı yönü, rastgele varyasyon, flaş, hit-stop, haptik, sesin tonu) `umuty_engine` içinde TEK kez yazılıp sekiz oyunda açılmalı. Depo zaten bu yöne gitmiş (anim_kit, time_fx, fx_library) ama benimseme yarım kaldı.


- **Eşik:** `umuty_engine` içindeki altı his modülünün (anim_kit, anim_lod, time_fx, fx_library, shake_kit, haptik) BENİMSEME ORANI: şu an sırasıyla 4/8, 1/8, 3/8, 4/8, 0/8, 2/8 → hedef 8/8 hepsinde. Tek sayıyla: 48 hücrelik matriste dolu hücre sayısı 14/48 (%29) → ≥ 44/48 (%92). Bu matris `tools/qa/` altında otomatik taranacak ve eksik hücre kapıyı kırmızı yapacak.

- **Bizde:** Benimseme matrisi (ölçüldü): anim_kit bibo-bash/dash/market/tumble (4/8, 2'şer dosya); time_fx bibo-bash/dash/night-hunt (3/8); fx_library bibo-* (4/8); AnimLod 3 referans ~1/8; shake yalnız aurora (1/8, o da beyaz gürültü); haptik aurora+card-royale (2/8, farklı varsayılanlar).

- **Godot:** project.godot [autoload] ile tek kayıt noktası, addons/umuty_engine/ paylaşılan dizin, manifest_registry.gd (zaten var) ile modül envanteri

- **Kaynak:** <https://www.gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games>


#### [yuksek · saatler] Sarsıntı beyaz gürültüyle yapılıyor (Perlin değil) ve sönümleme referansın ~4 katı hızlı

`aurora-2048/scripts/systems/juice.gd` içinde trauma modeli var ve doğru kurulmuş (trauma karesi), ama iki parametre referanstan sapıyor. Bizde: `_trauma -= delta * 1.9` (tam travmanın tamamen sönmesi ~0.53 s), genlik `trauma² * 15.0` piksel, yön `randf_range(-amt, amt)` yani KARE BAŞINA BAĞIMSIZ beyaz gürültü. Squirrel Eiserloh'un GDC 2016 trauma modelini birebir uygulayan Bevy resmi örneği ise: `TRAUMA_DECAY_PER_SECOND = 0.5` (tam travma 2 s'de söner), `TRAUMA_EXPONENT = 2.0`, `MAX_TRANSLATION = 20.0 px`, `MAX_ANGLE = 10.0°` (dönme de var, bizde YOK), ve hareket 1B Perlin gürültüsüyle sürülüyor: `NOISE_SPEED = 20.0`, eksen başına tohum kayması 0.0 / 100.0 / 200.0. Fark gözle görülür: beyaz gürültü TİTREME (jitter) üretir ve kameranın "bozulduğu" hissini verir; Perlin SÜREKLİ bir sallanma üretir ve kameranın "sarsıldığı" hissini verir. Ayrıca bizde dönme (roll) bileşeni hiç yok — sarsıntının yarısı eksik.


- **Eşik:** Tek bir `ShakeKit` ile sekiz oyunda: trauma∈[0,1], üs 2.0, sönüm 0.8/s (mobilde 2 s fazla uzun; 1.25 s hedef), maksimum öteleme ekran kısa kenarının %2,2'si (1080p dikeyde ~24 px), maksimum roll 2.5° (mobil, 10° masaüstü değeri baş döndürür), gürültü `FastNoiseLite` 1B, hız 20.0, eksen tohumları 0/100/200. Beyaz gürültü çağrısı (`randf_range` ile kamera ofseti) depoda 0 kalmalı.

- **Bizde:** aurora-2048/scripts/systems/juice.gd:180-195 — trauma var ama beyaz gürültü, sönüm 1.9/s, roll yok. card-royale/scripts/systems/juice.gd'de sarsıntı HİÇ YOK. Diğer altı oyunda kamera sarsıntısı yok.

- **Godot:** FastNoiseLite (TYPE_PERLIN, get_noise_1d), Camera2D.offset / Camera3D.h_offset+v_offset, Node2D.rotation, Camera3D kök Node3D rotation.z

- **Kaynak:** <https://bevy.org/examples/camera/2d-screen-shake/>


#### [yuksek · saatler] Hit-stop süreleri uydurma; ticari referans ölçülmüş frame tabloları var ve VURAN ile VURULAN farklı süre alır

`time_fx.gd` mimari olarak doğru (kayıt listesi, en güçlü yavaşlatma kazanır, gerçek zaman ölçümü, PROCESS_MODE_ALWAYS) ama varsayılanları (`hit_stop(60 ms, 0.08)`) kaynaksız. Capcom beat'em-up'larından kare kare çıkarılmış tablo: Final Fight (1989) her vuruşta 6 kare; Captain Commando (1991) çoğunlukla 8 kare, ölümcül aşağı-hava vuruşunda 1 kare; Knights of the Round (1992) yerde 6, havada 7 kare; Warriors of Fate (1992) jab 5, ileri-hava 4, süper 2 kare/darbe; The Punisher (1993) VURAN ve VURULAN'ı AYIRIYOR — jab 6/8, cross 8/10, kombo bitirici 9/11, hava 10/11 kare. Street Fighter (1989) hiç hit-stop kullanmıyor. Sakurai'nin Famitsu yazısı hit-stop sırasında 4 karelik bir geçişle karakterin irkilme pozundan hasar animasyonuna aktığını ve iki dövüşçünün AYNI süre donduğunu anlatıyor. Anahtar desen: hit-stop süresi darbe gücüyle artar (4→11 kare bandı) ve vurulan taraf vurandan 2 kare FAZLA donar — bu asimetri "isabet aldım" okunurluğunu sağlar.


- **Eşik:** bibo-bash için güç kademesine bağlı tablo @60 fps: hafif 5 kare (83 ms) vuran / 7 kare (117 ms) vurulan; orta 8/10 kare (133/167 ms); ağır-bitirici 10/12 kare (167/200 ms); patron ölümü yavaş çekim 0.30 ölçek × 400 ms. night-hunt isabetinde 4 kare (67 ms). Üst sınır: tek bir hit-stop 200 ms'yi, bir saniye içindeki toplam donma 300 ms'yi aşmayacak.

- **Bizde:** time_fx.gd 8 oyunun 3'ünde yüklü (bibo-bash, bibo-dash, night-hunt); `hit_stop` 3 çağrı, `yavas` 8 çağrı. Güç kademesi yok, vuran/vurulan ayrımı yok, tek varsayılan 60 ms/0.08.

- **Godot:** Engine.time_scale (time_fx.gd kayıt listesi korunur), AnimationMixer.speed_scale (yalnız ilgili aktörü dondurmak için), Node.process_mode = PROCESS_MODE_ALWAYS

- **Kaynak:** <https://shane-sicienski.com/blog/blog-post-title-one-55pmn>


#### [yuksek · saatler] Yay/sönümleyici katsayıları kare hızına bağlı ve kaynaksız; halflife parametrizasyonu dt-bağımsız

`anim_kit.gd` içinde `sertlik := 140.0`, `sonum := 11.0` yazıyor ve yorum "140/11 ≈ hafif aşma + hızlı oturma" diyor — bu bir ölçüm değil, bir tahmin. Daniel Holden'ın (theorangeduck) "Spring-It-On" referansı bunun yerine YARI ÖMÜR (halflife) parametrizasyonu veriyor: `d = 4·ln2/(halflife+eps)`, `y = d/2 = ln2/halflife`, kritik sönümlü güncelleme `eydt = exp(-y·dt); j0 = x-g; j1 = v+j0·y; x = eydt·(j0+j1·dt)+g; v = eydt·(v-j1·y·dt)`. Üstel sönümleyicinin dt-bağımsız biçimi: `x = lerp(x, g, 1 - exp(-0.69314718056·dt/(halflife+eps)))` — çünkü `lerp(x,g,ft·damping)` biçimi `ft·damping > 1` olunca KARARSIZ olur, yani kare düşünce yay patlar. Mobilde kare süresi 16.7 ms ile 33 ms arasında gidip gelir; bizim mevcut biçimimiz bu salınımda farklı davranır. Ayrıca `lag = halflife/ln2` ile bir yayın ne kadar geriden geldiği SAYIYLA ifade edilebilir, yani "ne kadar gevşek" sorusu ölçülebilir hale gelir.


- **Eşik:** anim_kit'te sertlik/sönüm çifti yerine TEK parametre: yari_omur (saniye). Standart bant: gövde squash 0.055 s, eğilme/lean 0.090 s, ikincil parça (anten/kulak/pelerin) 0.130 s, kamera takip 0.110 s. ln2 sabiti 0.69314718056 tek yerde tanımlı. 30 fps'e düşen bir karede yay konumu 60 fps referansından %2'den fazla sapmayacak (birim test: aynı toplam dt'yi 1 adımda ve 4 adımda uygula, fark < %2).

- **Bizde:** games/*/addons/umuty_engine/scripts/anim_kit.gd: `sertlik := 140.0`, `sonum := 11.0`; dt-bağımsızlık testi yok; yalnız bibo-* dört oyunda, 2'şer dosyada kullanılıyor.

- **Godot:** GDScript içinde exp()/lerpf(); Tween.TRANS_SPRING (indeks 11) tek seferlik yaylar için; Tween.set_process_mode(TWEEN_PROCESS_PHYSICS) fizikle senkron yaylar için

- **Kaynak:** <https://theorangeduck.com/page/spring-roll-call>


#### [yuksek · gunler] Godot 4.6 IK'yi geri getirdi — ayak oturtma (foot planting) artık mümkün, bizde hiç yok

Godot 4.0'da eski IK sistemi KALDIRILMIŞTI; 4.4'te `LookAtModifier3D` ve `RetargetModifier3D`, 4.5'te `SpringBoneSimulator3D`, `BoneConstraint3D`, `AimModifier3D`, `ConvertTransformModifier3D`, `CopyTransformModifier3D` geldi; 4.6 ise tam IK ağacını ekledi: taban sınıf `IKModifier3D`, altında `TwoBoneIK3D` (bacak/kol gibi iki kemikli zincir) ve `ChainIK3D` → `SplineIK3D`, `IterateIK3D` → `FABRIK3D`, `CCDIK3D`, `JacobianIK3D`. Ayrıca `BoneTwistDisperser3D` ve `LimitAngularVelocityModifier3D` eklendi. Eski "magnet" seçeneği iki geçişli deterministik FABRIK ile taklit ediliyor. Performans notu: `IterateIK3D` deterministic AÇIKken kareler arası durum taşınmaz ve az yinelemede uç kemik hedefe hiç ulaşamayabilir; KAPALIyken durum taşınır ve sonunda ulaşır; deterministik mod büyük açısal hızlar üretebilir, bunu `LimitAngularVelocityModifier3D` yumuşatır. Bizim için doğrudan anlamı: bibo-tumble'da parkur basamaklarında ayak havada/gömülü duruyor, bibo-bash'te karakter eğimli kaldırımda düz duruyor — bunlar artık motor özelliğiyle çözülebilir. `SpringBoneSimulator3D` (4.5) ise anten/pelerin/saç için anim_kit'in elle yaptığı işi iskelet üzerinde yapar.


- **Eşik:** bibo-tumble ve bibo-bash'te: oynanışın %95'inde ayak tabanı ile zemin arasındaki dikey fark ≤ 2 cm (raycast ile ölçülür, şu an bu ölçüm hiç yok). TwoBoneIK3D başına kare maliyeti ≤ 0.05 ms; aynı anda IK çözülen karakter sayısı ≤ 4 (yalnız oyuncu + en yakın 3 NPC), geri kalanı IK'siz.

- **Bizde:** Depoda SkeletonIK3D / IKModifier3D / TwoBoneIK3D / SpringBoneSimulator3D / LookAtModifier3D hiç geçmiyor. Skeleton3D yalnız human_rig.gd içinden dolaylı erişiliyor (4 dosya).

- **Godot:** TwoBoneIK3D (ayak oturtma), LookAtModifier3D (baş/göz çevirme), SpringBoneSimulator3D (anten/pelerin), LimitAngularVelocityModifier3D (IK titremesini bastırma), SkeletonModifier3D.influence (yumuşak açma/kapama)

- **Kaynak:** <https://godotengine.org/article/inverse-kinematics-returns-to-godot-4-6/>


#### [yuksek · gunler] Anticipation (hazırlık) kare bütçesi tanımlı değil; oyuncu eylemi ile NPC eylemi AYNI bütçeyi alamaz

Game Anim (Jonathan Cooper) hazırlığı oyunlarda tartışmalı bir konu olarak tanımlıyor: tasarımcılar olabildiğince az, animatörler olabildiğince çok kare istiyor; çok az hazırlık hareketi ağırlıksız bırakıyor, çok fazlası tepkisiz hissettirip oyuncunun kontrol duygusunu alıyor. Aynı kaynak NPC eylemlerinde hazırlığın (telegraphing) BİLEREK DAHA UZUN olması gerektiğini, çünkü oyuncuya blok/kaçınma zamanı tanıdığını söylüyor. Sayısal bant ikincil kaynaklardan: oyuncu kontrollü eylemlerde 2-5 kare (33-83 ms @60), ağır saldırılarda 8-10 kare (133-167 ms); yayımlanmış demo makaralarında eylem kısmı çoğunlukla 3-8 kare (hazırlık ve devam hariç). Game Developer'ın 12 ilke yazısı squash&stretch'in yalnız birkaç kare sürmesini öneriyor (çarpışma kutusunun değişimini sınırlamak için) ve devam (follow-through) karelerinin oyun tepkiselliği için EN AZA indirilmesini söylüyor. Bizde bu bant hiç tanımlı değil ve human_rig klipleri hazır animasyonlardan geldiği için hazırlık kareleri oyun kodunun hiç bilmediği bir sayı.


- **Eşik:** Umuty bandı @60 fps: oyuncu hafif eylem hazırlık 3 kare (50 ms), oyuncu ağır eylem 7 kare (117 ms), NPC/patron telegraph 14-20 kare (233-333 ms, oyuncuya tepki penceresi). Devam (follow-through) oyuncuda ≤ 6 kare ve İPTAL EDİLEBİLİR olacak (girdi devam karelerinde kabul edilir). Squash&stretch süresi ≤ 5 kare. Girdi→ilk görsel değişim gecikmesi ≤ 2 kare (33 ms).

- **Bizde:** Hazırlık/devam kare bütçesi hiçbir belgede yok; bibo-bash saldırısı için ölçülmüş bir değer yok. anim_kit.gd hazırlık kavramını tanıyor (`zipla()` hazırlık+gerilme dürtüsü kuyruğa alıyor) ama kare cinsinden bir sayı vermiyor.

- **Godot:** AnimationNodeOneShot (fadein_time/fadeout_time, parameters/OneShot/request), Animation.track_set_key_time, AnimationNodeStateMachineTransition.switch_mode = SWITCH_MODE_AT_END (iptal edilemez pencere için), Input tamponlama (girdi kuyruğu)

- **Kaynak:** <https://www.gameanim.com/2019/05/15/the-12-principles-of-animation-in-video-games/>


#### [yuksek · gunler] Root motion hiç kullanılmıyor — ayak kayması (foot sliding) kaçınılmaz

Godot AnimationTree belgesi root motion'ı açıkça tarif ediyor: kök kemiği root motion izi olarak seçtiğinizde onun görsel hareketi iptal edilir, animasyon yerinde kalır; hareketi `get_root_motion_position()`, `get_root_motion_rotation()`, `get_root_motion_scale()` ile okursunuz ve karışmış (blend edilmiş) gerçek değer için `_accumulator` sürümlerini kullanırsınız; sonucu `CharacterBody3D.move_and_slide`'a beslersiniz. `RootMotionView` düğümü önizleme için zemin sağlar. Root motion olmadan karakterin ayakları zemine göre kayar: oyun karakteri 6 m/s ile taşır, animasyon klibi 4 m/s'lik adım atar, fark ayak kayması olarak okunur. Bu, "animasyon oyunun diğer kısımlarıyla uyumsuz" şikâyetinin en kolay görülen biçimidir ve bibo-dash (sonsuz koşu) ile bibo-bash'te doğrudan görünür. Ayrıca AnimationTree belgesi deterministik karışım için her izin tanımlı bir başlangıç değerine ihtiyaç duyduğunu, Skeleton3D izlerinde Bone Rest'in, diğerlerinde `RESET` animasyonunun ilk karesinin kullanıldığını, RESET'in TEK kare içermesi gerektiğini ve insansı modeller için T-poz içe aktarmanın önerildiğini söylüyor — rotasyon izleri başlangıç değerinden 180 dereceden fazla sapamaz.


- **Eşik:** bibo-dash ve bibo-bash'te: ayak temas karesinde ayağın dünya konumu ile zeminin bağıl hızı ≤ 0.15 m/s (şu an ölçülmüyor). Alternatif ve daha ucuz yol: klip oynatma hızını gerçek hıza bağla — `AnimationTree` içinde `TimeScale` düğümü veya BlendSpace1D ile hız→klip eşlemesi; bu durumda eşik: koşu klibinin adım frekansı ile karakter hızı arasındaki oran sabit kalacak (±%8). Her 3B oyunda bir `RESET` animasyonu olacak ve TEK kare içerecek.

- **Bizde:** root_motion_track hiç kullanılmıyor (AnimationTree yok). human_rig.gd `speed_scale` ile AnimationPlayer hızını ölçekliyor — bu doğru yönde bir çözüm ama hız→klip oranı hiç ölçülmemiş. RESET animasyonu yok.

- **Godot:** AnimationMixer.root_motion_track, get_root_motion_position_accumulator(), RootMotionView, AnimationNodeTimeScale, AnimationNodeBlendSpace1D, CharacterBody3D.move_and_slide

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html>


#### [yuksek · gunler] VFX kademe süreleri tanımsız; üç oyunda parçacık SIFIR

`fx_library.gd` ticari VFX'i amatörden ayıran beş şeyi doğru listeliyor (flaş karesi, şok dalgası, iki kademeli enkaz, ömür boyunca renk/boyut, olaya özgü yön dağılımı) ama SÜRELERİ vermiyor. Dış kaynaklar bir bant öneriyor: küçük bir darbe için toplam efekt ~0.2-0.4 s, flaş ilk 0.05-0.1 s içinde tepe yapıp sönüyor; kıvılcım ömürleri 0.1-0.4 s bandında kümeleniyor (tipik tarif: 0.2-0.4 s rastgele ömür, 0.5 s sistem süresi); flaş TAM darbe karesine oturmalı, hazırlık vuruşu haber vermeli, sönüm bir sonraki eyleme kadar temizlenmeli. Bizim dağılımımız ise şu: bibo-dash 8, card-royale 8, bibo-bash 2, bibo-market 2, aurora-2048 1, bibo-tumble 0, night-hunt 0, okey-classic 0 parçacık düğümü. Yani parkur oyununda (düşme!) ve 2B nişancıda (isabet!) hiç parçacık yok. Ayrıca `fx_library.gd` içeride `GPUParticles3D.new()` kuruyor (satır 255) ama bütün projeler `gl_compatibility` ile çalışıyor ve oyunlarda fiilen kullanılan sınıflar CPUParticles2D (9) ve CPUParticles3D (12) — yani kütüphane ile kullanım arasında sınıf uyumsuzluğu var. Resmi GPUParticles3D belgesi `emit_particle()`'ın yalnız Forward+ ve Mobile'da desteklendiğini, Compatibility'de DESTEKLENMEDİĞİNİ açıkça yazıyor.


- **Eşik:** Her darbe efekti üç kademeye bölünecek ve süreleri belgelenecek: hazırlık 0-50 ms, darbe flaşı 50-120 ms (tepe ilk 2 karede), dağılma 120-400 ms. Toplam ≤ 450 ms. Eşzamanlı aktif parçacık sistemi ≤ 8; sistem başına `amount` ≤ 64 (mobil, Compatibility). bibo-tumble, night-hunt, okey-classic'te sıfır olan parçacık sayısı > 0 olacak: bibo-tumble düşme tozu + çarpma, night-hunt isabet kıvılcımı + namlu flaşı, okey-classic taş koyma tozu. fx_library CPUParticles3D'ye çevrilecek (GPUParticles3D Compatibility'de emit_particle desteklemiyor — DOĞRULANDI).

- **Bizde:** fx_library 8 oyunun 4'ünde (bibo-*), 2'şer dosyada. GPUParticles3D kuruyor ama oyunlar CPUParticles kullanıyor. bibo-tumble/night-hunt/okey-classic'te parçacık düğümü sayısı 0.

- **Godot:** CPUParticles3D / CPUParticles2D (Compatibility için), one_shot, explosiveness, lifetime, Gradient + GradientTexture1D (ömür boyunca renk), Curve + CurveTexture (ömür boyunca boyut), OmniLight3D kısa flaş için

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_gpuparticles3d.html>


#### [yuksek · gunler] Quaternius Universal Animation Library 2 (Ocak 2026) — 130+ CC0 animasyon, depo bundan habersiz

`docs/ASSET_SOURCE_MATRIX.md` satır 136 Universal Animation Library'yi "gelecekteki 3B insansı poz referansı için" diye not etmiş; `human_rig.gd` yorumu ise UAL 1'i "çıplak taban mesh" olduğu için ELEMİŞ — ama bu eleme MODEL paketi (Universal Base Characters) için geçerliydi, ANİMASYON kütüphanesi için değil. Universal Animation Library 2, 23 Ocak 2026'da OpenGameArt'ta CC0 olarak yayımlandı: 130+ animasyon, evrensel insansı rig, Unreal/Godot/Unity uyumlu, 10.3 MB zip (universal_animation_library_2standard.zip). UAL 1 ise 120+ animasyon, CC0, FBX/GLB/Blend; itch.io listelemesi kişisel, eğitim ve TİCARİ projelerde serbest diyor ve Mixamo gibi yaygın rig'lerle uyumlu olduğunu belirtiyor. Not: Godot Asset Store'daki sürümün ÜCRETSİZ STANDARD varyant olduğu ve modellerin bir kısmını içerdiği yazıyor — tam set Pro/Source olarak satılıyor, yani "130+" ile ücretsiz indirilenin eşit olduğu DOĞRULANAMADI. Bizim `Humans_Master.glb` 24 animasyon taşıyor; 130+ CC0 klip, dört 3B oyunun her birine kendi hareket kimliğini verecek klip çeşitliliğini sağlar ve AnimationTree geçişine değecek içerik hacmi yaratır.


- **Eşik:** İndirilen zip'in içindeki animasyon sayısı SAYILACAK ve belgeye yazılacak (iddia 130+, doğrulanmadı). Kemik eşlemesi ölçülecek: UAL rig'i ile Humans_Master rig'i arasında birebir eşleşen kemik sayısı / toplam kemik — eşleşme < %90 ise RetargetModifier3D (Godot 4.4+) ile yeniden hedefleme kurulacak. Oyun başına kullanılacak klip bütçesi: bibo-bash 18, bibo-dash 10, bibo-tumble 14, bibo-market 10 — fazlası silinecek (içe aktarma süresi ve APK boyutu).

- **Bizde:** Humans_Master.glb: 48 mesh + 24 animasyon + iskelet, dört 3B oyunda paylaşılıyor. UAL2 depoda yok; ASSET_SOURCE_MATRIX UAL1'i yalnız "gelecek referans" olarak anıyor.

- **Godot:** glTF içe aktarma (Advanced Import Settings → Animation → Save to File olarak .res), RetargetModifier3D (4.4+), AnimationLibrary (.res) ve AnimationPlayer.add_animation_library() ile tek kütüphaneyi dört oyunda paylaşma

- **Kaynak:** <https://opengameart.org/content/universal-animation-library-2>


#### [orta · haftalar] İkincil hareketi iskelet üzerinde ÜCRETSİZ üretmenin yolu var: Velocity Skinning

Rohmer, Tarini, Kalyanasundaram, Moshfeghifar, Cani, Zordan (2021) "Velocity Skinning for Real-time Stylized Skeletal Animation": standart iskelet animasyonu + deri mesh'i + rig ağırlıkları girdisinden, iskelet hiyerarşisi boyunca DOĞRUSAL VE AÇISAL HIZLARDAN türetilen vertex deformasyonları üretiyor. İki çizgi-film etkisi: "squashy" (hıza göre ezilme-gerilme) ve "floppy" (gecikmeli sallanma). Kritik nokta: EK GİRDİ İSTEMİYOR — rig'lenmiş karakter yeni bir animasyona kendiliğinden tepki veriyor. CPU'da etkileşimli, GPU'da büyük mesh'lerde bile gerçek zamanlı. Bizim için neden önemli: `Humans_Master.glb` 48 mesh + 24 animasyon + iskelet taşıyor ve o 24 klip "generic"; üstüne hız tabanlı squashy/floppy koymak, 24 klibi 8 oyunda farklı hissettirmenin EN UCUZ yolu, çünkü karakter kimliği klipte değil TEPKİ KATSAYISINDA kodlanır. anim_kit.gd zaten yay tabanlı ikincil hareket yapıyor ama Node3D düzeyinde (anten, kulak) — iskelet vertex düzeyinde değil. Aynı hız girdisiyle sürülürlerse iki katman birbiriyle tutarlı olur; ayrı girdilerle sürülürlerse tam da sahibin şikâyet ettiği uyumsuzluk oluşur.


- **Eşik:** Dört 3B oyunda TEK bir hız kaynağı: `rig.hiz` (m/s) ve `rig.aci_hiz` (rad/s), anim_kit, squashy/floppy katsayısı ve kamera lean'i YALNIZ bu ikisinden beslenecek. Karakter kimliği üç sayıyla tanımlanacak: squashy_katsayi (0.0-0.35), floppy_yari_omur (0.08-0.20 s), lean_katsayi (0.0-0.25). GL Compatibility'de vertex shader maliyeti karakter başına ≤ 0.08 ms. Not: Godot'da hazır bir Velocity Skinning uygulaması YOK, kendi shader'ımızı yazmamız gerekir — doğrulandı.

- **Bizde:** anim_kit.gd Node3D düzeyinde yay/ikincil hareket yapıyor (sertlik 140/sönüm 11), bibo-* dört oyunda 2'şer dosyada. İskelet üzerinde hız tabanlı deformasyon yok. `_son_hiz` anim_kit içinde var ama oyunun kendi hız değişkeniyle paylaşılmıyor.

- **Godot:** Skeleton3D.get_bone_global_pose (hız türevi için), SkeletonModifier3D türevi özel düğüm, veya GL Compatibility uyumlu vertex shader (ShaderMaterial + skeleton matrisleri). UYARI: ShaderMaterial'e çevirmek StandardMaterial3D bekleyen sistemleri sessizce kapatır (depo hafızası).

- **Kaynak:** <https://arxiv.org/abs/2104.04934>


#### [orta · saatler] Haptik iki ayrı varsayılanla iki kopyada; iOS süreyi yoksayıyor, Android'de genlik ayarlanamıyor

`Input.vibrate_handheld` Android tarafında `createOneShot` çağırıyor ve 1-255 aralığında bir genlik kabul ediyor, ama Godot `DEFAULT_AMPLITUDE` geçiyor — yani GDScript'ten genlik AYARLANAMIYOR ve bazı cihazlarda çok sert çıkıyor (godot-proposals #9582, hâlâ açık). iOS tarafında SÜRE TAMAMEN YOKSAYILIYOR, sabit bir süre titreşiyor (godot PR #51953 notu). Android'de süre 0 geçmek eskiden çökmeye yol açıyordu. Godot'nun yerel titreşim deseni desteği yok; desen ancak coroutine/Timer ile ardışık çağrılarla taklit edilebilir. Bizim durumumuz bunun üstüne bir de tutarsız: aurora-2048 `juice.gd` varsayılanı `haptic(ms := 16)`, card-royale `juice.gd` varsayılanı `haptic(ms := 12)` — aynı studyonun iki oyunu aynı dokunma olayına farklı güçte titriyor ve bu kararın hiçbir yerde gerekçesi yok. Üstelik iOS'ta ikisi de AYNI hissedecek (süre yoksayılıyor), yani bu farkın tek etkisi Android'de tutarsızlık yaratmak.


- **Eşik:** Tek bir `HaptikKanali` (umuty_engine): üç kademe ve sadece üç — hafif 10 ms (UI dokunuşu), orta 20 ms (eşleşme/birleşme), sert 35 ms (kayıp/patlama). Saniyede en fazla 4 titreşim (spam koruması). iOS'ta süre yoksayıldığı için kademe farkı TEKRAR SAYISIYLA üretilecek (orta = 1 darbe, sert = 2 darbe 60 ms arayla) — bu platform farkı belgede yazılı olacak. Ayarlarda kapatma anahtarı zorunlu. Doğrudan `Input.vibrate_handheld` çağrısı depoda 0 kalacak (yalnız kanal içinden).

- **Bizde:** aurora-2048/scripts/systems/juice.gd:220 `haptic(ms := 16)`, card-royale/scripts/systems/juice.gd:104 `haptic(ms := 12)`. Diğer altı oyunda haptik hiç yok. Ayarlarda kapatma anahtarı doğrulanmadı.

- **Godot:** Input.vibrate_handheld(duration_ms), OS.get_name() ile platform dalı, Timer/await ile desen, kullanıcı ayarı (ConfigFile)

- **Kaynak:** <https://github.com/godotengine/godot-proposals/issues/9582>


#### [orta · saatler] TRANS_SPRING ve TRANS_BOUNCE hiç kullanılmıyor; tek imza TRANS_BACK'e sıkışmış

Godot Tween'de 12 geçiş tipi var: TRANS_LINEAR(0), SINE(1), QUINT(2), QUART(3), QUAD(4), EXPO(5), ELASTIC(6), CUBIC(7), CIRC(8), BOUNCE(9), BACK(10), SPRING(11) ve 4 ease tipi: EASE_IN(0), EASE_OUT(1), EASE_IN_OUT(2, set_ease çağrılmazsa VARSAYILAN), EASE_OUT_IN(3). TRANS_SPRING "bir yayın hedefe oturması gibi" hareket eder; TRANS_BOUNCE sonda sekerek durur. Bizim kullanımımız: TRANS_BACK 36, QUAD 20, SINE 19, EXPO 7, ELASTIC 7, CUBIC 3, QUART 1 — SPRING 0, BOUNCE 0, LINEAR 0, CIRC 0, QUINT 0. Yani 119 tween'in 36'sı (yaklaşık üçte biri) aynı "geri çekilip fırlama" imzasını kullanıyor ve bu sekiz oyunun hepsinde aynı. Bütünlük açısından bu iki yönlü bir problem: (a) stüdyonun TEK bir hareket imzası olmalı — bu iyi; (b) ama o imza her olaya uygulanırsa olaylar birbirinden ayırt edilemez hale gelir — kart dağıtmak ile kule yıkılmak aynı eğriyle olmamalı. Ayrıca `set_ease()` çağrılmazsa varsayılan EASE_IN_OUT'tur; kodda 102 trans ayarına karşı 83 ease ayarı var, yani ~19 tween'de ease sessizce IN_OUT kalıyor — bu bir karar değil, unutma.


- **Eşik:** Olay sınıfına göre sabit eşleme, altı sınıf: UI basma → TRANS_QUAD/EASE_OUT 0.10 s; UI açılma → TRANS_BACK/EASE_OUT 0.20 s; nesne yerleşme → TRANS_SPRING/EASE_OUT 0.35 s; ödül/kutlama → TRANS_ELASTIC/EASE_OUT 0.50 s; düşme/çarpma → TRANS_BOUNCE/EASE_OUT 0.35 s; sahne geçişi → TRANS_SINE/EASE_IN_OUT 0.50 s. `set_trans` çağrılan her tween'de `set_ease` de çağrılmış olacak (tarama: trans sayısı == ease sayısı). TRANS_BACK payı toplam tween'lerin %25'ini geçmeyecek.

- **Bizde:** 119 tween; TRANS_BACK 36 (%30), SPRING 0, BOUNCE 0. set_trans 102 / set_ease 83 → ~19 tween'de ease ayarlanmamış (sessizce EASE_IN_OUT).

- **Godot:** Tween.set_trans / set_ease, Tween.TRANS_SPRING (11), Tween.TRANS_BOUNCE (9), Tween.set_parallel / chain, Tween.bind_node (düğüm silinince tween ölür), Tween.set_pause_mode

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_tween.html>


#### [orta · gunler] Rakip imzası: beden hızı eyleme göre değişir, bacaklar ağırlık merkezinin GERİSİNDEN gelir

Subway Surfers Blast'ın karakter animasyonunu yapan stüdyo kendi sürecini anlatıyor: stepped (basamaklı) anahtar karelerle başlanıyor, sonra ara kareler, sonra cila. İki somut kural veriyorlar: (1) karakterin gövdesi eyleme göre hızlanıp yavaşlıyor ve bu hız eylemin harcadığı enerji, yerçekimi ve momentumla tanımlanıyor — yani sabit hızlı hareket yok; (2) üst üste binme (overlap) örnekleri olarak bacaklar ağırlık merkezinin BİRAZ GERİSİNDEN sürükleniyor. Cila geçişi ise şunları kapsıyor: Jake'in ayaklarının zeminle teması, ellerinin yerleşimi, kollarının/boynunun/kafasının uygulanan kuvvetlere tepkisi. Royal Match tarafında doğrulanmış bir teknik kaynak bulunamadı (DOĞRULANAMADI); ikincil analizler güçlendirme patlamalarının ve parça düşüşlerinin KISA tutulduğunu ve enkazın tahtayı boğmadan tatmin edecek kadar olduğunu söylüyor. Stumble Guys için animasyon analizi bulunamadı (DOĞRULANAMADI). Bizim için çıkarım nettir: rakibin imzası abartı MİKTARINDA değil, GECİKME YAPISINDA — gövde→uzuvlar arasında tutarlı bir faz farkı var. anim_kit.gd'nin `ikincil_ekle(n, gecikme := 0.12, salinim := 1.0)` imzası tam bunu yapabiliyor ama yalnız anten/kulak için kullanılıyor, uzuvlar için değil.


- **Eşik:** Dört 3B oyunda gövde→uzuv faz gecikmesi TEK bir tablodan gelecek: gövde 0 ms, kollar 60 ms, bacaklar 40 ms, baş 90 ms, aksesuar (anten/çanta) 130 ms. Koşu sırasında karakterin ileri hızı kare içinde sabit OLMAYACAK: adım temasında %-12, havada %+8 (ölçüm: pozisyon türevinin standart sapması / ortalama hız ≥ 0.06). Ayak temas karesinde zemine göre bağıl hız ≤ 0.15 m/s.

- **Bizde:** anim_kit.gd `ikincil_ekle` varsayılan gecikme 0.12 s, yalnız anten/kulak gibi küçük parçalarda. Uzuv faz gecikmesi yok. bibo_rig.gd 22 durum tanımlıyor ve `_feet` dizisiyle yürüyüş salınımı yapıyor ama hız modülasyonu yok. human_rig.gd klip hızını `speed_scale` ile ölçekliyor, faz bilgisi yok.

- **Godot:** anim_kit Rig.ikincil_ekle(gecikme), AnimationNodeBlendSpace1D (hıza göre klip karışımı), Skeleton3D bone pose override, SpringBoneSimulator3D (4.5+) aksesuarlar için

- **Kaynak:** <https://magnaludumcreatives.com/blog/the-character-animation-process-behind-subway-surfers-blast/>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Quaternius — Universal Animation Libra](https://opengameart.org/content/universal-animation-library-2) | CC0 | evet | 130+ insansı animasyon, evrensel insansı rig, Unreal/Godot/Unity uyumlu. Zip 10.3 MB (universal_animation_library_2stand | Quaternius düşük-poli stilize insansı — depodaki Ultimate Modular Men  | bibo-bash, bibo-dash, bibo-tumble, bibo-market (dö |
| [Quaternius — Universal Animation Libra](https://quaternius.itch.io/universal-animation-library) | CC0 | evet | 120+ animasyon, evrensel insansı rig, FBX + GLB + Blend. itch.io listelemesi kişisel/eğitim/ticari kullanımda serbest di | Quaternius stilize insansı — UAL2 ile aynı rig ailesi | bibo-bash, bibo-dash, bibo-tumble, bibo-market |
| [Mixamo (Adobe)](https://www.mixamo.com/) | dogrulanamadi | dogrulanamadi | Otomatik rig'leme + insansı animasyon kataloğu. Adobe hesabı gerekiyor, yalnız iki ayaklı insansı. | Mocap tabanlı gerçekçi insansı — bizim Quaternius stilize ailemizle UY | yok (önerilmiyor) |

### Bütünlük kuralları (denetlenebilir)

- TEK HAREKET SÖZLÜĞÜ: `shared/motion_tokens.tres` içinde BEŞ süre (0.10 / 0.20 / 0.35 / 0.50 / 0.90 s) ve ALTI olay-eğri eşlemesi tanımlı olacak. Denetim: `grep -rE 'tween_property\([^)]*,\s*[0-9]' games/` sonucu 0 satır; `grep -rE 'tween_(interval|property|method)' | grep -v MOTION\.` sonucu 0 satır.
- EASE ASLA SESSİZ KALMAZ: `set_trans()` çağrılan her tween'de `set_ease()` de çağrılacak (Godot varsayılanı EASE_IN_OUT'tur ve bu bir karar değil unutmadır). Denetim: depo genelinde `set_trans` sayısı == `set_ease` sayısı. Şu an 102 vs 83.
- TEK KAVRAM TEK DOSYA: Aynı temel adı taşıyan (juice.gd, rig.gd, shake.gd gibi) ama içerikleri farklı dosya çifti = 0. Paylaşılan davranış yalnız `addons/umuty_engine/` altında yaşar; oyunlar farkı YALNIZ bir `.tres` parametre kaynağıyla belirtir, kod kopyalayarak değil. Denetim: `find games -name '*.gd' | xargs -n1 basename | sort | uniq -d` sonucundaki her ad için diff == boş.
- ZAMAN TEK KAPIDAN: `Engine.time_scale` yalnız `time_fx.gd` içinde yazılır. Denetim: `grep -rn 'Engine.time_scale' games/ | grep -v time_fx.gd` sonucu 0 satır. (Bu kural zaten yazılmış, şimdi sekiz oyunda ZORUNLU olacak.)
- SARSINTI TEK MODELDEN: Kamera ofseti beyaz gürültüyle (`randf`/`randf_range`) ASLA sürülmez; yalnız trauma² + FastNoiseLite Perlin. Denetim: `grep -rn 'randf' games/ | grep -iE 'camera|shake|offset'` sonucu 0 satır.
- BENİMSEME MATRİSİ: 8 oyun × 6 his modülü = 48 hücrelik tablo `docs/HIS_MATRISI.md` içinde tutulur ve `tools/qa/` tarafından otomatik doldurulur. Dolu hücre oranı < %92 ise kapı KIRMIZI. Şu an %29.
- HAPTİK ÜÇ KADEME: 10 / 20 / 35 ms, sekiz oyunda aynı. Doğrudan `Input.vibrate_handheld` çağrısı yalnız kanal dosyasında. Denetim: `grep -rn 'vibrate_handheld' games/ | grep -v haptik` sonucu 0 satır. iOS'ta sürenin yoksayıldığı belgede yazılı olacak ve kademe farkı TEKRAR SAYISIYLA üretilecek.
- GEÇİŞ SÜRESİ AÇIK YAZILIR: `AnimationNodeStateMachineTransition.xfade_time` varsayılanı 0.0'dır; her geçişte AÇIKÇA ayarlanmış olacak. Kodda sabit blend süresi (`play(klip, 0.12)` gibi) 0 adet. Denetim: `grep -rnE '\.play\([^,)]+,\s*[0-9]' games/` sonucu 0 satır.
- HER OYUNDA RESET: Her 3B oyunun AnimationPlayer'ında TEK KAREli bir `RESET` animasyonu olacak (deterministik karışım için Godot'nun şartı). Denetim: dört 3B oyunda RESET var ve kare sayısı == 1.
- TEK HIZ KAYNAĞI: anim_kit squash/lean, kamera lean, klip hız ölçeği ve ikincil hareket YALNIZ `rig.hiz` ve `rig.aci_hiz` değişkenlerinden beslenir. İkinci bir hız hesabı türetilmez. Denetim: rig dosyalarında `velocity`/`hiz` türevi hesaplayan ikinci bir yer yok.
- KADEMELİ VFX: Her darbe efekti hazırlık (0-50 ms) / flaş (50-120 ms) / dağılma (120-400 ms) kademelerini taşır ve toplam ≤ 450 ms. Tek kademeli (yalnız parçacık püskürten) efekt sayısı 0. Denetim: fx_library tanım tablosunda her olayın üç kademesi dolu.
- PARÇACIK SIFIR OLMAZ: Hiçbir oyunda parçacık düğümü sayısı 0 olmayacak (şu an bibo-tumble, night-hunt, okey-classic sıfır). Compatibility renderer'da GPUParticles3D.emit_particle() DESTEKLENMİYOR — fx_library CPUParticles3D kullanacak.
- KARE BÜTÇESİ: AnimationTree'ye geçişten sonra dört 3B oyunun oynanış karesi ≤ 16.7 ms kalacak; eşzamanlı `active = true` AnimationMixer sayısı ≤ 12, gerisi anim_lod 20 Hz kuyruğunda. Geçiş öncesi/sonrası ölçüm aynı sahnede yapılıp belgeye yazılacak.
- GİRDİ GECİKMESİ ÖLÇÜLÜR: Dokunma → ilk piksel değişimi p95 ≤ 50 ms. Hit-stop veya yavaş çekim sırasında girdi kaydı KAYBOLMAZ (girdi tamponu `Engine.time_scale`'den bağımsız). Bu iki ölçüm yeni bir QA kapısı olacak — şu an 44 aracın hiçbiri gecikme ölçmüyor.

### Önerilen sıra

1. 1. (saatler) `shared/motion_tokens.tres` yaz: BEŞ süre + ALTI olay-eğri eşlemesi. Sekiz oyundaki 119 tween'i bu beş değere indir. Kapı: literal süre sayısı 0, set_trans sayısı == set_ease sayısı. — En yüksek etki/maliyet oranı; sahibin 'herbiri bağımsız' şikâyetinin en geniş yüzeyi.
2. 2. (saatler) `juice.gd`'yi tekilleştir: iki kopyayı `addons/umuty_engine/scripts/juice.gd` altında birleştir, farkları `.tres` parametresine indir, sekiz oyuna autoload olarak kur. Haptik üç kademeye (10/20/35 ms) sabitlenir.
3. 3. (saatler) `shake_kit.gd` yaz: trauma² + FastNoiseLite Perlin + roll; sönüm 0.8/s, maks öteleme ekran kısa kenarının %2,2'si, maks roll 2.5°. aurora'daki beyaz gürültüyü değiştir, sekiz oyuna kur. Kapı: kamera ofsetinde `randf` 0.
4. 4. (saatler) `time_fx` hit-stop tablosunu Capcom ölçümlerine oturt: hafif 5/7, orta 8/10, ağır 10/12 kare (vuran/vurulan), night-hunt 4 kare. Sekiz oyuna kur (3/8 → 8/8).
5. 5. (gunler) Benimseme matrisini (`docs/HIS_MATRISI.md`, 8×6) oluştur ve `tools/qa/` taramasına bağla. Hedef %29 → %92. Bu kapı olmadan sonraki adımlar yine yarım kalır.
6. 6. (saatler) Girdi gecikmesi ölçüm aracı: dokunma → ilk piksel, 200 örnek, p95. Hit-stop sırasında girdi kaybı testi. Bu olmadan 'his iyileşti' iddiası ölçülemez.
7. 7. (gunler) Üç boş oyuna (bibo-tumble, night-hunt, okey-classic) fx_library'yi kur ve kademeli efekt ekle; fx_library'yi CPUParticles3D'ye çevir (Compatibility'de GPUParticles3D.emit_particle desteklenmiyor).
8. 8. (gunler) Quaternius UAL2'yi indir, animasyon sayısını SAY, Humans_Master rig'iyle kemik eşlemesini ÖLÇ; eşleşme <%90 ise RetargetModifier3D kur. Oyun başına klip bütçesi: 18/10/14/10.
9. 9. (gunler) Dört 3B oyuna `locomotion.tres` AnimationNodeStateMachine kur: 6 durum, geçiş başına AYRI xfade (0.30/0.20/0.06/0.08), advance_expression ile koşullar. Her oyuna TEK KAREli RESET ekle. callback_mode_process = IDLE. Kare süresi önce/sonra ölç.
10. 10. (gunler) Root motion'ı bibo-dash ve bibo-bash'te aç (veya BlendSpace1D ile hız→klip eşlemesi); ayak-zemin bağıl hızı ≤ 0.15 m/s ölçütünü QA'ya ekle.
11. 11. (gunler) Godot 4.6 TwoBoneIK3D ile bibo-tumble ve bibo-bash'te ayak oturtma; LimitAngularVelocityModifier3D ile titreşimi bastır; aynı anda IK çözülen karakter ≤ 4. SpringBoneSimulator3D ile anten/çanta.
12. 12. (gunler) Anticipation/follow-through kare bütçesini belgele ve uygula: oyuncu 3/7 kare, NPC telegraph 14-20 kare, squash ≤ 5 kare, girdi→görsel ≤ 2 kare.
13. 13. (gunler) Gövde→uzuv faz tablosunu (0/60/40/90/130 ms) anim_kit'e bağla ve dört 3B oyunda uygula — rakip imzasının çekirdeği burada.
14. 14. (saatler) anim_kit'in sertlik/sönüm çiftini TEK yari_omur parametresine çevir (ln2 formülasyonu); dt-bağımsızlık birim testi ekle (1 adım vs 4 adım farkı < %2).
15. 15. (haftalar) Velocity Skinning benzeri hız tabanlı squashy/floppy deformasyonu — YALNIZ 1-14 bittikten ve ölçüldükten sonra. Godot'da hazır uygulaması yok, kendi shader'ımız gerekir ve ShaderMaterial'e geçmek StandardMaterial3D bekleyen sistemleri sessizce kapatır (depo hafızası).

---

## Sanat yönü ve görsel bütünlük — heterojen CC0 kaynağından tek bir bakış kurma

Asıl bulgu şu: bizde eksik olan sanat yönü FİKRİ değil, sanat yönünü varlığa ZORLA UYGULAYAN katman. Depoda `stylized_surface.gdshader` + `stylize.gd` + `ArtDirector` zaten var ama (a) 8 oyunun 4'ünde kurulu, night-hunt'ta hiç yok, (b) shader rengin ışığa tepkisini düzeltiyor, RENGİN KENDİSİNİ düzeltmiyor — paylaşılan bir palet rampası uniform'u yok, (c) `adjustment_color_correction` (Godot'un yerleşik 3B LUT'u) depoda 0 dosyada kullanılıyor, (d) repo genelinde 0 adet `.tres` var, yani paylaşılacak tek bir kaynak dosyası yok. Gerçek stüdyoların art bible'ı (League of Legends VFX kılavuzu, 37 slayt, altı bölüm) DEĞERİ renkten önce koyuyor; bizim ölçülen uyumsuzluğumuz da tam olarak değer bandında (rakip %8 koyu / %59 açık, biz %37-51 koyu / %10-23 açık). "Baştan üret" dışındaki uygulanabilir yol üç katmanlıdır ve üçü de kod işidir: luminans→palet rampası yeniden eşleme, tek global LUT, ve temas gölgesi konvansiyonu (Godot Compatibility'de Decal DESTEKLENMİYOR, bu yüzden blob quad + vertex AO şart). Kritik uyarı: LUT ve post-process uyumsuzluğu MASKELER, çözmez — kabul kapısı "nötr ışık, post-process kapalı" karede verilmelidir.


### Bulgular


#### [kritik · gunler] Bölüm sırası tesadüf değil: DEĞER renkten ÖNCE gelir — bizim ölçülen uyumsuzluğumuz tam olarak değerde

LoL kılavuzunun sırası Gameplay → Value → Color → Shapes → Timing. Değer (value) renkten önce gelir çünkü okunabilirlik hatalarının çoğu değer hatasıdır: arka plan oyuncu figürleriyle aynı parlaklık bandındaysa figür yutulur. Pratik denetim: ekran görüntüsünü gri tonlamaya çevirip bak (grayscale screenshot audit), ve 'squint test' — gözü kıs, sadece büyük şekiller ve değer kontrastı kalsın; görülen şey GERÇEK görsel hiyerarşidir. Oyun arka planı ancak değer ve doygunlukta geriye itildikten SONRA detay hak eder. Bizim ölçülen rakip farkımız (rakip %8 koyu/%59 açık, biz %37-51 koyu/%10-23 açık) bir renk sorunu değil, bir DEĞER BANDI sorunudur: biz koyuda yaşıyoruz, rakip açıkta. Orta ton ve doygunluğun uyması bunu doğruluyor.


- **Eşik:** Her oyun karesi için gri tonlamada: oynanış aktörleri ile arka planın ortalama L* farkı ≥ 20 L*. Koyu piksel oranı (L*<25) ≤ %15, açık piksel oranı (L*>75) ≥ %45 — yani bugünkü %37-51/%10-23'ten rakip bandına taşınma. Arka plan doygunluğu ön plandan ≥ %30 bağıl düşük.

- **Bizde:** tools/qa/look.py parlaklık_std ve doygunluk ölçüyor, figureground.py WCAG 3:1 ölçüyor; ama hiçbiri 'koyu/açık piksel oranı' hedefini zorlamıyor. Ölçülen değer bandı rakibin tam tersi.

- **Kaynak:** <https://bugnet.io/blog/readable-game-art-why-clarity-beats-detail>


#### [kritik · gunler] Tek master/uber material kuralı — kurulu ama kapsama %50, night-hunt tamamen dışarıda

Karışık paketleri tek görüntüye sokmanın birinci ve en ucuz yolu, tüm shader'ları tek bir özel shader ile değiştirmektir; bir Unity tartışmasında tek bir soft-light shader'a geçmenin uyumsuz propları tek başına belirgin biçimde bütünleştirdiği rapor ediliyor. 3DSkillUp'ın uyuşması gereken beş ekseni: şekil dili, palet, gerçekçilik seviyesi, KENAR İŞLEMESİ (edge treatment) ve yüzey detayı yaklaşımı. Bizde `stylized_surface.gdshader` (toon_steps 1-5, shadow_tint, rim, bantlı specular, hemisferik ambient) ve onu tüm sahneye uygulayan `stylize.gd` zaten yazılmış — ama kapsama yarım. Bu, hafızadaki 'desen taraması' kuralının uygulanmamış hâlidir: bir yerde çözülen kusur depoda aranmamış.


- **Eşik:** stylized_surface kapsama oranı = %100 MeshInstance3D (şu an 4/8 oyun). Sahne içinde kalan ham StandardMaterial3D sayısı = 0. Kapı: tools/qa/malzeme.py'yi 8 oyunda da koştur, kaçak sayısı 0 olmadan yeşil verme.

- **Bizde:** games/{bibo-bash,bibo-dash,bibo-market,bibo-tumble}/addons/umuty_engine/shaders/stylized_surface.gdshader var; night-hunt'ta .gdshader YOK ve scripts içinde hiç 'stylize' çağrısı YOK. aurora-2048 ve card-royale kendi 2B shader'larını kullanıyor (aurora.gdshader, tile_glass.gdshader, felt.gdshader, hub_bg.gdshader) — ortak bir 2B yüzey yasası yok.

- **Godot:** games/night-hunt/ içine addons/umuty_engine/shaders/stylized_surface.gdshader kopyala; main.gd'de sahne kurulduktan sonra Stylize.apply_tree(root, "gece") çağır. 2B tarafı için ayrı bir ortak `stylized_flat.gdshader` (aynı palet rampası + aynı gölge tonu) yaz ve aurora/card-royale/okey/night-hunt'ta kullan.

- **Kaynak:** <https://discussions.unity.com/t/assets-packs/912238>


#### [kritik · gunler] EN BÜYÜK TEK KAZANÇ: luminans→palet rampası (gradient map). Shader'ımızda bu uniform YOK

14 ayrı paketi tek palete sokmanın 'baştan üretme' dışındaki tek gerçek yolu budur: kaynak albedo'yu gri tonlamaya indir, sonra PAYLAŞILAN tek bir renk rampasından yeniden oku. Teknik 3B'de standarttır: gri değer aralıklarını renk aralıklarına çevirmek, aynı gri veriyi farklı rampalarla yeniden renklendirmeye izin verir ve doku belleğini düşürür. Sky: Children of the Light için anlatılan 'gradient trim sheet' aynı fikrin uç hâli: tek bir dokuyu değiştirerek eski varlıklar yeni palete alınıyor ve her bölüm bütünleniyor (bu, thatgamecompany'nin kendi birincil kaynağı değil, ikincil bir aktarım — DOĞRULANAMADI). Rampa tasarımı için pratik öneri: renk durakları 0, 1/4, 1/2, 3/4 ve 1'de. Stilize iş akışı ayrıca üç renk/gradient map kullanıyor (taban, orta ton, parlaklık) ve doygun bir AO haritasını çarparak GÖLGEYİ RENKLENDİRİYOR. Bizim shader'ımız albedo'yu olduğu gibi alıyor — 'hangi renk' kararını hâlâ indirilen Kenney/Quaternius paketi veriyor. BUTUNLUK_OLCUMU'ndaki 904 renk kümesi ve 705 tek-kullanımlık rengin tek yapısal sebebi budur.


- **Eşik:** Oyun başına 1 adet 256×1 px rampa dokusu, 5 renk durağı (0, 0.25, 0.50, 0.75, 1.00). palette_mix varsayılanı 0.85 (yani kaynak rengin yalnız %15'i kalır). Hedef: ΔE<6 ile ölçülen renk kümesi sayısı oyun başına 904 toplamdan ≤12'ye; en büyük 3 küme ekran pikselinin ≥%80'ini kaplasın.

- **Bizde:** stylized_surface.gdshader uniform listesi: albedo, albedo_texture, uv_scale, normal_texture, normal_strength, toon_steps, toon_softness, shadow_depth, shadow_tint, shadow_tint_mix, rim_*, spec_*, sky_color, ground_color, hemi_strength. PALET RAMPASI UNIFORM'U YOK. Repo genelinde .tres sayısı 0, yani paylaşılan rampa kaynağı da yok.

- **Godot:** stylized_surface.gdshader'a ekle: `uniform sampler2D palette_ramp : source_color, hint_default_white;` + `uniform float palette_mix : hint_range(0.0,1.0) = 0.85;`. fragment içinde: `vec3 src = albedo.rgb * texture(albedo_texture, uv).rgb; float lum = dot(src, vec3(0.2126,0.7152,0.0722)); vec3 pal = texture(palette_ramp, vec2(lum,0.5)).rgb; ALBEDO = mix(src, pal, palette_mix);`. Rampayı GradientTexture1D olarak 1 kez üret, `res://art/palette_<oyun>.tres` diye kaydet (ilk .tres dosyamız), stylize.gd PRESETS içinden ata. Materyal sınıfı başına palette_mix farklılaştır (zemin 0.95, karakter 0.60, UI props 0.85).

- **Kaynak:** <https://savedpixel.com/blog/gradient-mapping>


#### [kritik · saatler] LUT ve post-process uyumsuzluğu MASKELER, çözmez — kabul kapısı nötr ışıkta verilmeli

Bu, tüm cila planının en kolay kaçırılan kuralı. 3DSkillUp'ın testi nettir: varlıkları NÖTR IŞIK altında, POST-PROCESS KAPALI olarak yan yana koy; hâlâ tek takım gibi okunuyorlarsa tutarlılık yapının içinde demektir. The Orion Project geliştiricisi Synty'yi başka yayıncıların paketleriyle karıştırdıktan sonra tam olarak buna çarpmış: sorunun çözümü çözünürlük ya da shader numaraları değil, parçaların aynı dünyaya ait hissettirmesiymiş. Bizim riskimiz somut: LUT + contrast 1.10 + saturation 1.40 üç oyunda zaten var ve ÜSTÜNDEKİ kapılar (look.py, polish.py) GRADLANMIŞ kareyi ölçüyor. Yani bütünlük düzelmeden kapı yeşile dönebilir — hafızadaki 'kapı AÇIK yanıltıcıdır' tuzağının birebir hâli.


- **Eşik:** Her QA koşusunda İKİ kare alınır: (A) oyun hâli, (B) `env.adjustment_enabled=false`, tonemap=LINEAR, tek beyaz DirectionalLight 45°, sis kapalı. Bütünlük metrikleri (renk kümesi, değer bandı, pürüzlülük dağılımı) B karesinde ölçülür. A ile B arasındaki renk kümesi sayısı farkı ≤ %15 olmalı; daha büyükse post-process maskeliyor demektir.

- **Bizde:** tools/qa altındaki tüm görsel kapılar yalnız oyun hâli kareyi alıyor; nötr-ışık referans karesi diye bir şey yok.

- **Godot:** ArtDirector'e `static func neutral(env: Environment, sun: DirectionalLight3D) -> void` ekle; tools/qa/oyna.py ve ekran-kareleyici her sahnede ikinci bir kare için bu modu açsın (yalnız OS.is_debug_build() iken).

- **Kaynak:** <https://3dskillup.art/consistent-3d-asset-packs/>


#### [kritik · gunler] Temas gölgesi: Godot Compatibility'de Decal ÇALIŞMIYOR — konvansiyon zorunlu

Godot belgeleri açık: 'Decals are only supported in the Forward+ and Mobile rendering methods, not Compatibility.' Aynı şekilde SSAO, SSIL, SSR ve SDFGI yalnız Forward+'ta. Yani 8 oyunun 8'i gl_compatibility olduğu sürece hazır temas gölgesi tekniklerinin TAMAMI kapalı. Geriye iki uygulanabilir yol kalıyor: (1) dinamik nesnelerin altına unshaded, alpha'lı blob quad; bir forum tarifiyle 'nesnenin zemine değdiği yerde çok bulanık bir gölge yaması'; (2) statik proplar için AO'yu VERTEX RENGİNE pişirmek — doku maliyeti sıfır, düşük poligonlu stilize oyunlar için uygun, ama çözünürlük mesh yoğunluğuna bağlı. AO'nun bütünlüğe katkısı şu yüzden büyük: AO nesneleri içinde bulundukları dünyaya bağlar, yüzüyor gibi durmalarını engeller; temas gölgeleri genel AO'dan daha yerel ve daha kesin olduğu için 'floaty' hissi doğrudan onlar keser. Hiçbir kaynak 'en büyük tek kazanç' sıralaması yapmıyor — o iddia DOĞRULANAMADI; ama maliyet/etki oranının çok yüksek olduğu birden fazla kaynakta geçiyor.


- **Eşik:** XZ sınır kutusu ≥ 0.30 m olan HER dinamik nesnede blob quad: yarıçap = 0.75 × XZ sınır kutusu, alpha 0.35, zeminden +0.01 m, unshaded + billboard kapalı. Statik propların %100'ünde vertex AO (COLOR_0). Kapı: look.py golge_orani ≥ 0.10 (bugün bibo-dash 0.000, bibo-market 0.004, bibo-tumble 0.021).

- **Bizde:** ssao_enabled 0 dosya, ao_texture 0 dosya, Decal kullanılamaz. Blob benzeri bir şey yalnız games/bibo-market/scripts/main.gd içinde geçiyor — yani 1/8. vertex_color_use_as_albedo yalnız 2 canlı dosyada.

- **Godot:** addons/umuty_engine/scripts/ içine `contact_shadow.gd` ekle: QuadMesh + ShaderMaterial (unshaded, radyal alpha düşüşü), `node_added` sinyaline bağla (hafızadaki 'unutulamaz kapı' deseni) ki sürekli üreten sahnelerde hiçbir nesne atlanmasın. Vertex AO için Blender tarafında Cycles ile Color Attribute'a bake et (EEVEE vertex renk bake'i desteklemiyor) ya da Geometry Nodes Ambient Occlusion → Store Named Attribute ile toplu işle; Godot'ta malzemede vertex_color_use_as_albedo yerine shader'da `COLOR.r` ile ALBEDO'yu çarp.

- **Kaynak:** <https://docs.godotengine.org/en/4.4/classes/class_decal.html>


#### [kritik · gunler] Ölçek ve oran ızgarası: aynı sahnede 9,00 m ile 1,97 m karakter yan yana duruyor

Modüler ortam sanatında en yaygın taban 1 m ızgara, alt ızgara 0.5 m; Unity'nin kendi FPS Environment Assets kılavuzu World Grid Size = 1 m ve hareket artışı 0.25 m veriyor, örnek zemini 1.5 m küplerden 3 m karo olarak kuruyor. Bir Godot/Unity/Unreal kit'i her parçanın 1 m ızgaraya temiz oturduğunu ve isimlendirmenin ayak izine göre yapıldığını (FL_2X2, WL_1X4) belirtiyor. Polycount'taki pratisyen görüşü: bir set içinde ızgara boyutunu sürekli değiştirmek istenmez; birkaç parça ince snap kullanır, çoğunluk kaba snap'te kalır. Bizim ölçülen durumumuz bunun karşıtı: bibo-dash'in q_env klasöründe aynı klasör içinde 0,15 m ile 422,07 m arası sınır kutusu var (2.800 kat), ve bibo-bash'te Kenney Blocky karakteri 9,00 m iken Quaternius Modular insan 1,97 m — ikisi AYNI SAHNEDE. Bu, shader ya da palet ne yaparsa yapsın düzelmeyecek bir kusurdur, çünkü sorun geometrinin kendisinde.


- **Eşik:** Taban ızgara 1.00 m, alt ızgara 0.25 m. Tüm prop'ların konumu 0.25 m'ye snap. Karakter yüksekliği yalnız 2 sınıf: insan 1.80 m ±0.10, bibo 1.20 m ±0.10. Tek klasör içindeki en büyük/en küçük sınır kutusu oranı ≤ 50× (bugün 2.800×). İçe aktarma sonrası ölçek çarpanı her paket için TEK sabit olmalı, varlık başına değil.

- **Bizde:** bibo-dash/assets/models/q_env/ içinde 0,15 m – 422,07 m. bibo-bash'te Kenney characters 9,00 m / Quaternius humans 1,97 m. Ölçek normalizasyonu için hiçbir araç yok.

- **Godot:** tools/qa/olcek.py: her .glb'nin sınır kutusunu çıkar, sınıfına göre hedef yüksekliğe bölen bir ölçek çarpanı üret, .glb'nin .import dosyasına değil, bir `res://art/scale_map.tres` sözlüğüne yaz; sahne kurulurken Node3D.scale olarak uygula. Böylece --import gerektirmez (hafızadaki 'bayat içe aktarma' tuzağından kaçınır).

- **Kaynak:** <https://connect-prd-cdn.unity.com/20220414/707fa88c-c5cf-4613-bcc8-30e90dc61bbf/2020%20LTS%20-%20FPS%20Environment%20Assets%20Manual.pdf>


#### [kritik · haftalar] Renk disiplini: kaç renk, hangi oranda, hue sürüklenmesi ne kadar

60-30-10 kuralı (baskın %60, ikincil %30, vurgu %10) iç mimari ve grafik tasarım kaynaklarında tutarlı; OYUNA uygulandığına dair kaynak BULUNAMADI, yani 'casual mobilin ölçülmüş değeri' diye sunulamaz — bir tasarım kuralının oyuna taşınmasıdır. Kaynaklar ayrıca bunun ölçüm değil ORAN olduğunu ve gözün üstünde durduğu yüzeye göre sayılması gerektiğini söylüyor. Oyun tarafında doğrulanabilir tek şey niteliksel: Dream Games kendi Royal Match sayfasında 'hiçbir zaman fazla karikatürize ya da abartılı olmayan', 'keskin kenarsız, yumuşak eğrisel formlar' diyor; bir analiz Royal Match'in tahtasını hızlı okutmasını 'hem renkte hem ŞEKİLDE ayrışan parlak, doygun parçalara' bağlıyor. Supercell'in kendi içerik üretici kılavuzu da mobil ekranda detayın kaybolduğunu, bu yüzden cesur ve temiz şekiller ile canlı renkler önerdiğini söylüyor. Bizim ölçülen durumumuz bunun tam karşıtı: 904 küme, 705'i tek kullanımlık.


- **Eşik:** Oyun başına ΔE<6 ile ≤12 renk kümesi. Alan payı 60/30/10 ±%8. Bir renk ailesi içinde hue sürüklenmesi ≤ ±15°. Doygunluk bandı HSV S 0.35-0.75 (dışına çıkan piksel ≤%5). Değer bandı L* 25-85. Oynanış aktörü ile arka plan arasında ≥20 L* fark. Tek kullanımlık renk sayısı = 0 (her renk paletten gelir).

- **Bizde:** 8 oyunda toplam 904 renk kümesi, 705 tek üyeli. En iyi oyun (bibo-tumble) 69 küme. aurora-2048'de gözle ayırt edilemeyecek 34 renk ayrı ayrı yazılmış. 0 adet palet kaynağı dosyası.

- **Godot:** `res://art/palette.tres` — @export'lu bir Resource alt sınıfı (Palet extends Resource) içinde 12 adlandırılmış renk. Tüm Color(...) sabitleri bu kaynaktan okunacak. tools/qa/renk.py'yi kapıya bağla: kaynak dosyada geçen ama palette.tres'te olmayan her Color literali = ihlal.

- **Kaynak:** <https://www.dreamgames.com/games/royal-match>


#### [kritik · gunler] Paylaşılan kaynak katmanı sıfır: repo genelinde 0 adet .tres — her karar kod içinde yeniden veriliyor

Bu, yukarıdaki on yedi bulgunun hepsinin ORTAK SEBEBİ. Palet, rampa, LUT, Theme, ses bus düzeni, animasyon süresi — bunların hepsi Godot'ta bir Resource dosyasıdır ve bir kez yazılıp sekiz projede paylaşılır. Bizde sıfır tane var; sonuç 904 renk kümesi, 47 animasyon süresi, 25 font boyutu, 0 Theme. Shader'ın kurulu olduğu oyunlarda bile preset'ler GDScript sabit sözlüğü (PRESETS) içinde, yani editörde görülemiyor, karşılaştırılamıyor ve bir kapı tarafından okunamıyor. Bir sanat yönü belgesi, okunabilir bir kaynak dosyasına bağlanmadığı sürece denetlenemez.


- **Eşik:** Asgari kaynak seti: 1 × palette.tres (12 renk), 1 × palette_ramp.tres (GradientTexture1D, 5 durak), 1 × lut_umuty (Texture3D 33³), 8 × Theme, 8 × default_bus_layout.tres, 1 × anim_timings.tres (≤6 süre). Toplam ≥19 .tres (bugün 0). Kapı: kaynak kodda palette.tres dışından gelen Color literali sayısı = 0.

- **Bizde:** find games addons -name '*.tres' → 0 sonuç. stylize.gd PRESETS bir const Dictionary; art_director.gd sabitleri const float.

- **Godot:** addons/umuty_engine/resources/ klasörü aç. Palet için `class_name UmutyPalette extends Resource` + @export'lu 12 Color. stylize.gd PRESETS'i `StylePreset extends Resource` alt sınıfına taşı, PRESETS sözlüğünü o kaynakları yükleyen bir sözlüğe çevir. Her oyunda project.godot autoload ile tek yerden yükle.

- **Kaynak:** <https://docs.godotengine.org/en/4.4/classes/class_environment.html>


#### [yuksek · gunler] Gerçek art bible tek dosyadır ve altı bölümdür — bizde yedi ayrı belge, 2.328 satır, tek karar yok

Riot'un League of Legends VFX Style Guide'ı (2017) 37 slayt ve ALTI bölümdür: Overview, Gameplay, Value, Color, Shapes, Timing. Deck.gallery'deki slayt dökümü bölüm başlıklarını ve Teemo/Lux/Ziggs/Sion örnek sayfalarını listeliyor; tam deck ödeme duvarının arkasında olduğu için sayısal kuralları DOĞRULANAMADI. Topluluk kılavuzlarında tekrarlanan ortak iskelet: (1) Art Style Overview — 2B/2.5B/3B, gerçekçi/stilize/toon, ana kamera, atmosfer, şekil dili, malzeme; (2) Character Art — önce 'ana model' (oran, jest, ifade), sonra kahraman/düşman; (3) Color — swatch, hue, doygunluk ve bu seçimlerin GEREKÇESİ; (4) Environments; (5) UI; (6) Camera. Varlık listesi art bible'ın İÇİNDE DEĞİL, ayrı tutulur. Biz tam tersini yaptık: yedi belgeye dağıttık, hiçbirinde onaylı hedef görüntü yok.


- **Eşik:** 1 dosya, ≤6 bölüm, her bölümün sonunda (a) 1 sayısal kural, (b) 1 GEÇER ve 1 KALIR referans karesi. Toplam ≤400 satır. Varlık listeleri bu dosyanın DIŞINDA.

- **Bizde:** docs/ altında GORSEL_KALITE_KARAR_BELGESI (339), STUDYO_STANDARDI (667), COMPETITIVE_VISUAL_AUDIT (770), VISUAL_POLISH_GUIDE (155), AAA_GORSEL_PLANI (77), CREATIVE_BIBLE (97), BUTUNLUK_OLCUMU (223) = 2.328 satır, 7 dosya. docs/lookdev/ klasörü YOK — yani onaylı hedef görüntü hiç yok.

- **Kaynak:** <https://www.deck.gallery/league-of-legends-2017/>


#### [yuksek · saatler] Tek global LUT: Godot destekliyor, depoda 0 kullanım — ama Compatibility'de bantlaşma riski var

Godot Environment'ta `adjustment_color_correction` hem GradientTexture1D (1B) hem Texture3D (3B LUT) kabul ediyor ve 'yerleşik post-process color grading' için kullanılıyor; yalnız `adjustment_enabled` true iken etkili. Önerilen çözünürlükler 17³, 33³, 51³, 65³; tek sayılar daha iyi interpolasyon yapıyor, renk düzeltmesi düşük frekanslı veri olduğu için düşük çözünürlük tercih ediliyor. Texture3D içe aktarma modunu Import dock'ta elle ayarlamazsan LUT görüntüye HİÇ etki etmez (sessiz yol kusuru adayı). Riskler: Compatibility'de iç HDR kullanılmıyor ve renk hassasiyeti tüm yöntemlerin EN DÜŞÜĞÜ, Use Debanding yalnız Forward+ ve Mobile'da çalışıyor; çare gürültüyü dokulara pişirmek — bu teknik düşük renk hassasiyetinde bile çalışıyor. Önemli uyarı: Unreal belgeleri LUT'u 'kendi ekranında hızlıca bir görünümü hedeflemenin iyi yolu' diye tanımlıyor ama nihai ayarın renk düzeltme denetimleriyle yapılması gerektiğini, LUT'ta tutarlılığın kaybolduğunu söylüyor.


- **Eşik:** Oyun başına 1 adet 33×33×33 LUT (1089×33 px şerit), `adjustment_enabled=true`. 8 oyunun kalibrasyon karesinde ortalama hue ve doygunluk farkı ≤ ΔE 8. Bantlaşma kapısı: düz gökyüzü gradyanında ardışık 8 bitlik basamak sayısı ≤ 6 (aşarsa dokulara ±2/255 gürültü pişir).

- **Bizde:** `adjustment_color_correction` repoda 0 dosyada. Yalnız adjustment_contrast/saturation kullanılıyor: art_director.gd CONTRAST=1.10, SATURATION=1.40; bibo-bash main.gd 1.10, bibo-dash 1.06/1.22, bibo-tumble 1.16. Yani grading var, LUT yok — ve üç oyun birbirinden farklı sabitlerle çalışıyor.

- **Godot:** ArtDirector.grade() içine `env.adjustment_color_correction = preload("res://art/lut_umuty.tres")` ekle. LUT'u Godot'un kendi örnek projesinden (Calinou/godot-3d-lut-demo, MIT) üretilen nötr şeritten türet; .png'yi Import dock'ta Texture3D + yatay dilim 33 olarak işaretle, yoksa sessizce etkisiz kalır.

- **Kaynak:** <https://docs.godotengine.org/en/4.4/tutorials/3d/environment_and_post_processing.html>


#### [yuksek · haftalar] Üçgen bütçesi: aynı sahnede 72 ile 83.698 üçgenli iki karakter — 1.162 kat fark

Asset paketlerini karıştırmanın görsel bedeli yalnız renk değil, GERÇEKÇİLİK SEVİYESİ ve YÜZEY DETAYI YAKLAŞIMI'dır; 3DSkillUp'ın beş uyum ekseninden ikisi budur. Çok düşük poligonlu bir blok karakterin yanında 83 bin üçgenli, 37 malzemeli bir model durduğunda hiçbir shader ya da LUT bunu birleştiremez: siluetlerin kenar yoğunluğu farklıdır, ışık ikisine farklı okunur. Bizim sözleşmemizdeki kahraman karakter bütçesi 1.500-5.000 üçgen: Kenney 30 kat altında, Quaternius 17 kat üstünde. Ek olarak Quaternius modelinde 0 doku, 37 malzeme; Kenney'de 1 doku, 1 malzeme — biri dokulu, diğeri dokusuz bir dünya.


- **Eşik:** Kahraman karakter 1.500-5.000 üçgen. Prop 150-1.200. Bina 400-3.000. Bir KATEGORİ içindeki en yüksek/en düşük üçgen oranı ≤ 10× (bugün karakterde 1.162×). Model başına malzeme sayısı ≤ 4 (bugün Quaternius'ta 37).

- **Bizde:** bibo-bash: Kenney Blocky characters 18 glb / 72 üçgen / 1 malzeme / 1 doku / pürüzlülük 1,00; Quaternius Modular humans 1 glb / 83.698 üçgen / 37 malzeme / 0 doku / pürüzlülük 0,69.

- **Godot:** Blender toplu betiği ile Decimate (Collapse) uygula ve malzemeleri tek slot'a birleştir; sonra tekrar .glb olarak yaz. Godot tarafında import sonrası --import KOŞULMASI ZORUNLU (hafıza: bayat içe aktarma — kaynağı değiştirmek tek başına yetmez).

- **Kaynak:** <https://3dskillup.art/consistent-3d-asset-packs/>


#### [yuksek · saatler] Tek yüzey yasası: üç ayrı pürüzlülük sabiti aynı sahnede çalışıyor

Ölçülen durum: Kenney'in tamamı pürüzlülük 1,00 (tamamen mat), city/props2/pickups/obstacles 0,50 (yarı parlak), Quaternius humans/interior/q_env 0,69. Üç ayrı yüzey yasası demek, tek ışık kaynağının üç farklı cevap üretmesi demek — 'yapıştırılmış' hissinin fizik kaynağı budur ve renk düzeltmesiyle kapanmaz. Çözüm kaynaktaki pürüzlülüğü OKUMAMAK: master shader kendi bantlı specular'ını üretiyor zaten (spec_size, spec_strength, spec_color uniform'ları var), kaynaktaki PBR katsayılarını tamamen yok sayabilir. Bu aynı zamanda 'malzeme dönüşümü körleştirir' hafıza notunun tersine kullanımı: dönüşüm StandardMaterial3D bekleyen sistemleri kapattığı için dönüşüm yaparken o sistemlerin de shader uniform'u üzerinden sürülmesi gerekiyor.


- **Eşik:** Kaynak roughness/metallic HİÇ okunmaz. Tüm opak yüzeyler tek sınıfa düşer: spec_size 0.22 ±0.02, spec_strength 0.50 ±0.05. İstisna sınıfı 'metal' yalnız elle işaretlenmiş mesh'lerde ve toplam malzemelerin ≤%3'ünde. Kapı: sahnedeki benzersiz specular parametre kombinasyonu sayısı ≤ 3.

- **Bizde:** Paketler üç sabitle geliyor: 1,00 (Kenney), 0,50 (city/props2/pickups/obstacles), 0,69 (Quaternius). stylize.gd 'mevcut malzeme korunur' diyor — yani kaynak pürüzlülüğü hâlâ etkili olan yollar var.

- **Godot:** stylize.gd'de kaynak malzemeden YALNIZ albedo rengi + albedo dokusu + uv_scale okunsun (zaten öyle yazılmış); roughness/metallic/specular okunmasın ve PRESETS'teki spec_* değerleri koşulsuz uygulansın. Kaçakları yakalamak için tools/qa/malzeme.py'ye 'benzersiz specular kombinasyonu' sayacı ekle.

- **Kaynak:** <https://help.maxon.net/c4d/en-us/Content/_REDSHIFT_/html/Material%2BToon.html>


#### [yuksek · gunler] Işık rigi: tek yönlü anahtar + hemisferik dolgu — ArtDirector doğru yazılmış, 8 oyuna yayılmamış

Toon rampası için ışık TÜRÜ önemlidir: Maxon'ın toon belgeleri nokta/spot/sonsuz ışıkları tercih ediyor çünkü çıktı her zaman tonemap rampasıyla eşleşiyor; geniş alan ışığı rampayı bulandırıyor. Bizim ArtDirector'ümüz tam olarak doğru şeyi yapıyor ve dört ölçülmüş hatayı adıyla yazmış: (1) pozlama hiç ayarlanmamış → FILMIC + parlak ışık yüzeyleri beyaza yapıştırıyor, 'ışığı artırmak doygunluğu DÜŞÜRÜR'; (2) nötr güçlü ortam + zayıf güneş → her yüzey griye çekiliyor, form kalmıyor; (3) gölge kapalı/etkisiz → her şey yüzüyor; (4) sis yok ya da aşırı. Sabitler: CONTRAST 1.10, SATURATION 1.40, KEY_MIN 1.00, AMBIENT_MAX 0.32, FILL_ENERGY 0.16, SHADOW_DIST mobil 55 / masaüstü 130. Eksik olan: bu rig sekiz oyunun tamamında değil, ve güneşin AÇISI hiçbir yerde sabitlenmemiş — aynı ışık enerjisiyle farklı açı, farklı gölge yönü, farklı 'saat' demektir ve tek başına 'ayrı oyun' hissi üretir.


- **Eşik:** Güneş açısı sabit: yükseklik 48°, azimut 135° (gün batımı preset'inde 18°/285°). Anahtar:dolgu enerji oranı 6:1 (1.00 / 0.16 — zaten böyle). AMBIENT_MAX 0.32 aşılmaz. Gölge yumuşaklığı tek değer: shadow_blur 1.0. 8/8 oyunda ArtDirector.grade + ArtDirector.key çağrılmış olmalı (bugün 3/8).

- **Bizde:** art_director.gd yalnız bibo-bash, bibo-dash, bibo-tumble altında çağrılıyor; bibo-market, night-hunt, aurora, card-royale, okey dışarıda. Güneş açısı hiçbir yerde sabitlenmemiş. bibo-tumble'da patlama 0.928 ölçülmüştü (neredeyse tüm kare beyaz).

- **Godot:** ArtDirector'e `static func sun_rig(sun: DirectionalLight3D, preset: String) -> void` ekle; rotation_degrees'i preset'ten koşulsuz ata. Sekiz oyunun main.gd'sinde ortam kurulumundan sonra çağır. 2B oyunlarda karşılığı CanvasModulate + aynı gölge tonu rengi.

- **Kaynak:** <https://help.maxon.net/c4d/en-us/Content/_REDSHIFT_/html/Material%2BToon.html>


#### [yuksek · gunler] Silüet/okunurluk: yöntem belli, sayısal eşik sektörde yok — kendimiz koymalıyız

Yöntem standart ve eski: karakteri içi boşluksuz siyaha boya, hâlâ tanınıyor mu bak (Disney'in kendi sanat eğitimi materyali 'tamamen siyah kalemle doldur' diyor). Oyun tarafında bu çoklu mesafeye yayılıyor: karakter en uzak mesafede bile YALNIZ SİLUETLE tanınabilir olmalı; tanıma thumbnail boyutlu ikonlarda da hayatta kalmalı. Üç kademeli okuma kuralı: (1) küçük thumbnail'da siluet, (2) gözü kısınca renk blokları, (3) detay ancak ilk ikisini güçlendiriyorsa. 128 px gibi belirli bir ikon eşiği hiçbir kaynakta BULUNAMADI — aşağıdaki sayılar bizim kararımızdır. Arayüz tarafında ise doğrulanmış sayılar var: Game Accessibility Guidelines oyun metni için en az 4.5:1 kontrast oranını savunuyor; WCAG 2.1 AA normal metin 4.5:1, büyük metin ve arayüz bileşenleri 3:1.


- **Eşik:** 128 px yüksekliğe indirilmiş siyah siluette 5 kişiden ≥4'ü nesne sınıfını doğru adlandırmalı. Siluet doluluk oranı (ink coverage) %35-65 arası. İki farklı oynanış nesnesinin siluet IoU'su ≤ 0.60. Arayüz metni ≥4.5:1, arayüz bileşeni ve büyük metin ≥3:1. Oynanış alanı figür-zemin ≥3:1 (figureground.py'de zaten var).

- **Bizde:** tools/qa/silhouette.py ve figureground.py var ve gerçekten piksel ölçüyorlar, ama onaylı hedef görüntü (docs/lookdev/) olmadığı için eşikleri 'bariz kusur yok' tabanından türetilmiş. 128 px insan testi hiç yapılmadı.

- **Godot:** silhouette.py'ye 128 px küçültme + doluluk oranı + ikili IoU ekle. İnsan testi için tools/qa/oyna.py ile alınan karelerden bir contact sheet üret (hafızadaki 'kendim oynayabiliyorum' yolu).

- **Kaynak:** <https://gameaccessibilityguidelines.com/provide-high-contrast-between-text-ui-and-background>


#### [yuksek · gunler] Kaynak paket sayısını düşür: bir paket 'omurga' seçilir, diğerleri ona uydurulur

Paket karıştırmak mümkün ama bedeli renk düzeltme, yeniden ölçekleme ve malzemeleri baştan kurmaktır; Polylusion'ın önerisi BİR paketi referans/omurga seçip ondan dışarı doğru inşa etmek — üç paketi eşit ağırlıkta karıştırmak değil. The Orion Project geliştiricisi Synty'yi başka yayıncılarla karıştırınca stil çatışmasına çarpmış ve Synty varlıklarının 'görür görmez tanınması'nın asset-flip algısı açısından ayrı bir risk olduğunu belirtiyor — bizim için Kenney tam olarak aynı risktir, Kenney'in şehir ve mobilya kitleri binlerce indie oyunda görülmüş durumda. Bizim sayılarımız bu tavsiyenin çok uzağında: bibo-bash'te 14 ayrı model klasörü var.


- **Eşik:** Oyun başına ≤4 kaynak ailesi; 1 tanesi 'omurga' ilan edilir ve ekran alanının ≥%60'ını kaplar. Omurga dışı her varlık palette_mix ≥0.90 ile zorla palete çekilir. Hedef: bibo-bash 14→4, bibo-dash 9→4, bibo-market 6→3, bibo-tumble 6→3 klasör.

- **Bizde:** bibo-bash 14 model klasörü (buildings, characters, city, commercial, commercial2, env, humans, market, nature, nature2, props, props2, roads, vehicles), bibo-dash 9, bibo-market 6, bibo-tumble 6. Ayrıca BUTUNLUK_OLCUMU'na göre ~2.200 hiç kullanılmayan varlık dosyası var — yani klasörlerin bir kısmı zaten ölü ağırlık.

- **Godot:** Önce kullanım taraması: hangi .glb sahnede gerçekten yükleniyor. Kullanılmayanları sil (2.200 dosya). Kalanlarda omurga dışı aileleri palette_mix 0.90+ ve zorunlu ölçek normalizasyonundan geçir.

- **Kaynak:** <https://polylusion.com/blog/asset-packs-worth-using>


#### [orta · gunler] Texel density standardı: mobil stilize için 256 px/m, tolerans ±%25

Resmî bir standart YOK — kaynaklar hesaplayıcı, eğitim ve satış sayfaları ve sayılar değişiyor; bu açıkça söylenmeli. Toplanan aralıklar: mobil/düşük uç için 2.56 px/cm (= 256 px/m); bir başka kaynak 128-256 px/m ve 'bellek tavanı her şeyi belirler'; bir üçüncüsü indie/mobil için 256-512 texel/m. Büyük stilize ortamlar için 512 px/m; arka plan geometrisi 512, oynanış yüzeyleri 1024 px/m (PC/konsol), mobil için bunları yarıya indir. Beyond Extent'in derin incelemesi 2.56px/cm = 256px/m'yi birim örneği olarak veriyor ve trim sheet'lerde UV adalarını sahne yoğunluğuna uydururken sınırın tipik olarak '%25 yukarı ya da aşağı' olduğunu söylüyor. Tüm kaynakların ortak noktası: TEK bir hedef seçmek, tam sayıdan daha önemli. Bizim için kritik olan ikinci nokta: trim sheet eleştirisinde 'tüm trim'lerin aynı boyutta olması texel density'ye hiç kafa yorulmadığının göstergesi' deniyor ve dokuların yarıya/çeyreğe indiği düşük donanımda tutarsızlığın göze battığı uyarısı var — bizim Android düşük uç hedefimizde birebir geçerli.


- **Eşik:** Tüm 3B oyunlarda hedef 256 px/m, kabul bandı 192-320 px/m (±%25). Arka plan/uzak geometri 128 px/m. Kapı: oyun başına ölçülen mesh'lerin ≥%90'ı banda girmeli; banda girmeyen mesh listesi raporlanmalı.

- **Bizde:** Doku sayıları: bibo-bash 64, bibo-dash 58, bibo-market 30, bibo-tumble 31 png/jpg — 14/9/6/6 ayrı paketten gelme. Hiçbir texel density ölçümü yok; tools/qa altında böyle bir betik bulunmuyor. Yani bugün bu eksen HİÇ ÖLÇÜLMÜYOR.

- **Godot:** tools/qa/texel.py yaz: her .glb'nin JSON yığınından UV alanı ile dünya yüzey alanını çıkar, doku çözünürlüğüne böl, px/m döndür. Düzeltme Godot'ta değil Blender'da: UV adalarını ölçekle veya doku `Size Limit` içe aktarma seçeneğiyle kaynağı değiştirmeden küçült.

- **Kaynak:** <https://www.beyondextent.com/deep-dives/deepdive-texeldensity>


#### [orta · gunler] Normal map yok → kenar/bevel genişliği standardı tek okunurluk kaldıracı

Kenney paketlerinin çoğunda normal map yok ve bizim shader'da `normal_strength` varsayılanı 0.0. Normal map olmadan bir yüzeyin hacmini okutan tek şey SİLUET ve KENAR vurgusudur — bu yüzden kenar işlemesi (edge treatment), 3DSkillUp'ın eşleşmesi gereken beş ekseninden biri olarak ayrıca sayılıyor. Bevel genişliği paket paket farklıysa, aynı rim ışığı bir propta ince bir çizgi, diğerinde kalın bir hale üretir ve iki prop ayrı ellerden çıkmış gibi görünür. Sektörde yayınlanmış tek bir bevel genişliği sayısı BULUNAMADI — aşağıdaki eşik bizim türettiğimiz ve ölçülebilir olan bir karardır, sektör standardı diye sunulmamalı.


- **Eşik:** Mutlak bevel genişliği 0.015 m (1,5 cm), 2 segment, ≥0.30 m'lik tüm proplarda — yani büyük objede oransal olarak küçük, küçük objede büyük DEĞİL, her yerde aynı fiziksel genişlik. rim_power tüm oyunlarda sabit 3.0, rim_strength 0.50 ±0.05. Kapı: tools/qa/silhouette.py'ye kenar piksel kalınlığı dağılımı ekle; standart sapma ≤ 1.5 px.

- **Bizde:** normal_strength varsayılanı 0.0, normal map'li paket neredeyse yok. Kenar genişliği hiç ölçülmüyor. rim_strength preset'ler arasında 0.50-0.55 arası değişiyor.

- **Godot:** Blender'da Bevel modifier (Width Type = Offset, 0.015 m, Segments 2, Clamp Overlap açık) toplu uygula, sonra .glb yaz + godot --import. Alternatif/ek: stylized_surface.gdshader'a `next_pass` ters-yüz kontur ekle (depoda bugün next_pass 0 dosya) — tek genişlik tüm oyunlarda.

- **Kaynak:** <https://3dskillup.art/consistent-3d-asset-packs/>


#### [orta · gunler] 2024-2026 mobil casual: tek bir kazanan render yaklaşımı YOK — aile seçmek zorunlu

Hiçbir kaynak 'şu yaklaşım top-grossing'i kazandı' demiyor; bu DOĞRULANAMADI. Elde olanlar: (a) stilize PBR ve illüstratif görünümlerin 'zarif yaşlandığı ve iyi performans gösterdiği', yüksek sadakatli gerçekçiliğin key art'ı kazandığı ama OTURUMU okunabilirliğin kazandığı savı; (b) düz/çizgi film tarzının casual'ın varsayılanı olduğu, 2B'nin casual ve hyper-casual'da hâlâ baskın olduğu; (c) yarı-gerçekçi stilize 3B'nin 'premium mobil' konumu. Tek sayısal kırılım ESKİ: GameRefinery'nin 24 Mart 2021 tarihli analizinde ABD casual pazarında cartoon stilin payı %77'nin üzerinde, realistic %27 (Japonya casual'ında manga, Çin casual'ında cartoon baskın). Bu veri 2021, 2026 için kanıt değil. Pratik sonuç: trendi kovalamak yerine OYUN AİLESİ başına tek yaklaşım yazıp ona kilitlenmek. Bizim 3B ailesi için doğru seçim zaten yarı kurulu olan 'toon rampası + gradient map + hemisferik dolgu'dur; 2B ailesi için 'flat + aynı palet + aynı gölge tonu'.


- **Eşik:** Art bible'da 2 aile tanımlı: 3B ailesi (bibo-bash, bibo-dash, bibo-market, bibo-tumble) = toon rampası 3 basamak + palet rampası + hemisferik dolgu; 2B ailesi (aurora-2048, card-royale, okey-classic, night-hunt) = flat + aynı 12 renk + aynı gölge tonu Color(0.32,0.38,0.62). Aile dışı render yaklaşımı sayısı = 0.

- **Bizde:** 3B ailesinde 4/4 shader kurulu ama rampa yok; 2B tarafta aurora.gdshader, tile_glass.gdshader, felt.gdshader, hub_bg.gdshader birbirinden bağımsız yazılmış, night-hunt'ta hiç shader yok. Yani 2B ailesi diye bir şey yok.

- **Godot:** addons/umuty_engine/shaders/stylized_flat.gdshader yaz (aynı palet rampası uniform'u + aynı shadow_tint). card-royale'deki felt/hub_bg'yi bunun preset'i hâline getir; night-hunt ve okey-classic'e kur.

- **Kaynak:** <https://www.gamerefinery.com/popularity-mobile-game-art-styles-genres/>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Calinou/godot-3d-lut-demo](https://github.com/Calinou/godot-3d-lut-demo) | MIT (README: "Unless otherwise spe | evet | Godot 4 için çalışan 3B LUT color correction örnek projesi: lut_dramatic.png + .import dosyası (Texture3D içe aktarma ay | Nötr altyapı — stil taşımaz, yalnız kendi paletimizi uygular | 8 oyunun hepsi (ArtDirector.grade içinden) |
| [Vertex Oven (Blender eklentisi)](https://github.com/ForestKatsch/VertexOven) | GPL v3 (v0.1.4'te yayın öncesi GPL | evet | AO'yu doğrudan vertex renklerine pişiren Blender 2.80+ eklentisi; çoklu nesnede toplu bake, hangi renk kanalına yazılaca | 3B toon-rampa ailesi — temas/oyuk karanlığı katmanı | bibo-bash, bibo-dash, bibo-market, bibo-tumble (st |
| [Neutral LUT (Godot Asset Store)](https://store.godotengine.org/asset/nonormal/natural-lut/) | dogrulanamadi — ürün sayfası açılı | dogrulanamadi | Godot için hazır nötr/doğal LUT dokusu. Kendi LUT'umuzu üretirken başlangıç nötr şeridi olarak kullanılabilir. | Nötr altyapı | 8 oyunun hepsi (başlangıç noktası) |

### Bütünlük kuralları (denetlenebilir)

- TEK KAYNAK, TEK DOSYA: Her görsel karar bir .tres kaynağında yaşar, GDScript sabitinde değil. Denetim: `grep -rn 'Color(' games/*/scripts | grep -v palette.tres` sonucu 0 satır olmalı.
- PALETİ VARLIK DEĞİL BİZ SEÇERİZ: Hiçbir indirilen paketin albedo rengi doğrudan ekrana çıkmaz; her albedo luminansa indirgenip paylaşılan rampadan yeniden okunur (palette_mix ≥0.60). Denetim: shader'da palette_ramp uniform'u bağlı olmayan malzeme sayısı = 0.
- KAYNAK PBR OKUNMAZ: roughness, metallic ve specular kaynaktan hiç okunmaz; master shader kendi değerini koşulsuz uygular. Denetim: sahnedeki benzersiz specular parametre kombinasyonu ≤3.
- NÖTR IŞIK KAPISI: Bütünlük metrikleri post-process AÇIK karede değil, adjustment kapalı + tonemap LINEAR + tek beyaz ışıklı karede ölçülür. İki kare arası renk kümesi farkı >%15 ise post-process maskeliyor demektir, kapı KIRMIZI.
- HER NESNE ZEMİNE DEĞER: XZ sınır kutusu ≥0.30 m olan her dinamik nesnenin altında blob gölge quad'ı vardır ve bu `node_added` sinyaline bağlıdır, elle değil. Denetim: look.py golge_orani ≥0.10, 8/8 oyun.
- TEK IZGARA: Tüm yerleşim 0.25 m'ye snap, tüm karakter yüksekliği iki sınıftan biri (1.80 m / 1.20 m). Denetim: tek klasörde en büyük/en küçük sınır kutusu oranı ≤50×.
- TEK IŞIK SAATİ: Güneşin açısı preset başına sabittir (48°/135°), enerjisi değil açısı da kilitlenir. Denetim: DirectionalLight3D.rotation_degrees preset dışı değer alan sahne sayısı = 0.
- KATEGORİ İÇİ YOĞUNLUK FARKI ≤10×: Bir kategorideki en yüksek üçgen sayısı en düşüğün 10 katını geçemez; model başına malzeme ≤4.
- KENAR TEK GENİŞLİKTE: Bevel 0.015 m mutlak, 2 segment, ≥0.30 m tüm proplarda; rim_power tüm oyunlarda 3.0.
- DESEN TARAMASI ZORUNLU: Bir oyunda kurulan her görsel sistem aynı gün diğer yedisinde aranır. Kapı yeşile dönmeden önce 'kaç oyunda kurulu' sayısı raporlanır — 4/8 yeşil DEĞİLDİR.
- İÇE AKTARMA DOĞRULAMASI: Her .glb/doku değişikliğinden sonra `godot --headless --import` koşulur ve .godot/imported altındaki zaman damgası kontrol edilir; yoksa oyun eski varlığı kullanır.
- AİLE DIŞI RENDER YOK: 8 oyun iki aileden birine aittir (3B toon-rampa, 2B flat); üçüncü bir yaklaşım yazılmaz. Denetim: ortak shader'ı kullanmayan .gdshader dosyası sayısı = 0.

### Önerilen sıra

1. 1. (saatler) NÖTR IŞIK KAPISI: ArtDirector.neutral() ekle, QA kareleyiciyi her sahnede ikinci bir ham kare alacak şekilde değiştir. Bu ÖNCE yapılmalı — yoksa aşağıdaki işlerin hiçbirinin etkisi dürüst ölçülemez.
2. 2. (gunler) PALET KAYNAĞI: addons/umuty_engine/resources/palette.tres (12 renk) + palette_ramp.tres (GradientTexture1D, 5 durak). İlk .tres dosyalarımız. 904 renk kümesini hedef 12'ye indirecek tek altyapı.
3. 3. (gunler) RAMPA UNIFORM'U: stylized_surface.gdshader'a palette_ramp + palette_mix ekle, stylize.gd PRESETS'ten ata. Tek işle 14 paketin rengi birleşir. EN BÜYÜK TEK KAZANÇ.
4. 4. (gunler) TEMAS GÖLGESİ: contact_shadow.gd + node_added kancası, 8/8 oyun. Decal kullanılamadığı için blob quad + statik proplarda vertex AO. look.py golge_orani ≥0.10 kapısı.
5. 5. (gunler) KAPSAMA TAMAMLA: night-hunt'a stylized_surface kur; ArtDirector'ü 3/8'den 8/8'e yay; sun_rig() ile güneş açısını kilitle. Desen taraması kuralının uygulanması.
6. 6. (saatler) TEK YÜZEY YASASI: stylize.gd kaynak roughness/metallic/specular okumayı bıraksın; malzeme.py'ye benzersiz specular kombinasyonu sayacı.
7. 7. (saatler) GLOBAL LUT: 33³ LUT üret, ArtDirector.grade() içine bağla, Import dock'ta Texture3D işaretle (işaretlemezsen sessizce etkisiz kalır), bantlaşmayı kontrol et.
8. 8. (gunler) ÖLÇEK IZGARASI: tools/qa/olcek.py + scale_map.tres; q_env'deki 2.800× aralığı ≤50×'e indir, karakter yüksekliklerini iki sınıfa oturt.
9. 9. (gunler) ÖLÜ AĞIRLIK: ~2.200 kullanılmayan varlığı sil, oyun başına kaynak aile sayısını ≤4'e indir, omurga paketi ilan et.
10. 10. (gunler) 2B AİLESİ: stylized_flat.gdshader — aynı palet rampası ve aynı gölge tonu; aurora/card-royale/okey/night-hunt'ta kur.
11. 11. (gunler) SİLUET EŞİKLERİ: silhouette.py'ye 128 px testi, doluluk oranı ve ikili IoU; figureground.py'yi WCAG 4.5:1 metin / 3:1 bileşen eşiğine çek.
12. 12. (gunler) KENAR STANDARDI: Blender toplu bevel 0.015 m / 2 segment + godot --import; alternatif olarak next_pass kontur.
13. 13. (gunler) ART BIBLE: Yedi belgeyi tek dosyaya indir — Overview, Value, Color, Shapes, Light, Readability; her bölümde 1 sayısal kural + 1 GEÇER + 1 KALIR karesi. docs/lookdev/ klasörünü onaylı hedef karelerle doldur.
14. 14. (haftalar) ÜÇGEN NORMALİZASYONU: Quaternius modellerini 1.500-5.000 üçgene indir, malzemeleri ≤4 slota birleştir. En pahalı iş; yukarıdakilerin hepsi bittikten sonra yapılmalı çünkü etkisi en görünür olan değil.

---

## STÜDYO ÜRETİM HATTI — sanat/ses varlığının fikirden oyuna giriş yolu ve kalite denetim noktaları

Depoyu bugün ölçtüm: 4 adet 3B oyunda 2434 glb var ve bunların 781'i (≈%32) bayt bayt aynı dosyanın ikinci/üçüncü kopyası — bibo-bash/nature2 ile bibo-tumble/nature kümesi aynı md5, bibo-dash/pickups ile bibo-market/food2 aynı md5. Yani paylaşılan bir varlık kitaplığı yok; her oyun kendi kopyasını kendi klasör adıyla tutuyor. Sahibin "her şey birbirinden bağımsız" teşhisinin mekanik sebebi tek bir satırda görülüyor: 2434 .import dosyasının hepsinde `materials/extract=0`, `root_scale=1.0` ve `import_script/path=""` — yani içe aktarmada hiçbir normalleştirme yapılmıyor, her glb kendi gömülü malzemesini taşıyor (bibo-bash'te 1298 gömülü malzeme örneği, 67 ayrı renk/pürüzlülük/metaliklik üçlüsü) ve depoda paylaşılabilir tek bir .tres yok. Ölçek ve pivot sözleşmesi de yok: karakterler dört oyunda da tam 9.000 birim ve merkez pivotlu, `humans` 1.971 birim taban pivotlu, binalar 1.30 birim, bibo-dash/q_env arabaları 330–422 birim — en büyük ile en küçük yapı arasında 325× fark. Adlandırmada 2434 dosyanın 969'u (%39.8) baskın `kebab-lower` sözleşmesinin dışında, çünkü her satıcı paketinin kendi şeması (Kenney `tree_pineRoundD`, Quaternius `2Story_Stairs`) olduğu gibi içeri alınmış; `commercial2`, `props2`, `nature2`, `food2`, `jingles2`, `ui2` klasörleri "ikinci paketi yanına boşalt" davranışının izi. Bütünlüğü zorlaması gereken paylaşılan kitaplık `addons/umuty_engine` sekiz oyuna kopyalanmış ve sekizi de farklı md5; tam da görsel birleştirmeden sorumlu `stylize.gd` üç ayrı sürüme ayrılmış (220/241/160 satır). Beğenilen tek oyun olan aurora-2048'de bu kitaplığın bütünlük betiklerinin HİÇBİRİ yok — yani bütünlük, kit uygulayarak değil, tek elden yapılarak elde edilmiş. Son olarak assets/source'ta 16 SVG dışında hiçbir kaynak dosya yok: kendi .blend/.psd'miz sıfır, dolayısıyla türetilmiş hiçbir varlık yeniden üretilemiyor.


### Bulgular


#### [kritik · gunler] Içe aktarmada SIFIR normalleştirme: 2434 .import dosyası aynı kalıp, materials/extract=0

Godot'ta bir modelin malzemesi varsayılan olarak sahnenin içine gömülü gelir; düzenlenebilir ve PAYLAŞILABILIR hale gelmesi için içe aktarmada 'Extract Materials' ile dışarı çıkarılması gerekir (Godot dokümanı: dahili malzemeler kaynak sahne her yeniden içe aktarıldığında kaybolur; çıkarılmış malzemelere yapılan değişikliklerin üzerine yazılmaz). Depoda okunan her .import dosyasında (ör. games/bibo-bash/assets/models/characters/character-a.glb.import, games/bibo-dash/assets/models/q_env/Taxi.glb.import) üç satır aynı: materials/extract=0, nodes/root_scale=1.0, import_script/path="". Üçü birden şu demek: (a) hiçbir malzeme paylaşılamaz, (b) hiçbir model ölçeklenmez, (c) hiçbir içe aktarma betiği çalışmaz. Sonucu ölçtüm: bibo-bash'te 881 glb içinde 1298 gömülü malzeme örneği, 87 benzersiz malzeme ADI ve 67 benzersiz (baseColorFactor, roughness, metallic) üçlüsü var. Yani tek oyunda 67 ayrı yüzey tarifi, hiçbiri ortak bir kaynaktan gelmiyor.


- **Eşik:** Oyun başına benzersiz (baseColor, roughness, metallic) üçlüsü ≤ 12 (bugün bibo-bash 67, bibo-dash 108, bibo-tumble 61, bibo-market 53). Çıkarılmış .tres malzeme sayısı ≥ 12 ve < 24 (bugün 0). materials/extract=1 olan glb oranı ≥ %95 (bugün %0).

- **Bizde:** Dört 3B oyunun 2434 modelinin tamamı gömülü malzemeyle çalışıyor; depoda hiç .tres yok, dolayısıyla "şu malzemeyi değiştir, 300 model birden değişsin" mümkün değil.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html>


#### [kritik · gunler] Paylaşılan varlık kitaplığı yok: 2434 glb'nin 781'i aynı dosyanın ikinci kopyası

md5 ile taradım: games/*/assets/models altındaki 2434 glb içinde 781 fazladan kopya var (%32,1). Daha kötüsü, kümelerin TAMAMI isim değiştirerek çoğalmış: bibo-bash/assets/models/nature2 (329 dosya) ile bibo-tumble/assets/models/nature (329 dosya) küme md5'i birebir aynı (a42defbd...); bibo-dash/assets/models/pickups (200) ile bibo-market/assets/models/food2 (200) yine birebir aynı (0cd4e31b...). Aynı varlık iki oyunda iki ayrı adla duruyor, bu yüzden birinde yapılan bir düzeltme diğerine asla geçmiyor. Studyolarda bunun karşılığı kaynak sanat dosyalarının ayrı bir depoda tek nüsha tutulup oyun deposuna yalnız optimize edilmiş dışa aktarımların girmesidir.


- **Eşik:** Oyunlar arası çift md5 sayısı = 0 (bugün 781). Tek bir assets/lib/ altında ortak kümeler, oyunlarda yalnız sembolik bağ/alt modül referansı. Depo glb sayısı 2434 → ≤ 1700.

- **Bizde:** Her oyun kendi kopyasını kendi klasör adıyla taşıyor; ortak bir kitaplık dizini yok (assets/ altında yalnız satıcı paketleri: kenney, quaternius, quaternius_glb).

- **Kaynak:** <https://thedigitalspell.com/game_developers_vcs/>


#### [kritik · gunler] Ölçek sözleşmesi yok: karakter 9.000 birim, bina 1.30 birim, araba 422 birim — 325× fark

Her glb'nin JSON parçasındaki POSITION erişimcisinin min/max değerlerinden sınırlayıcı kutu hesapladım. Klasör medyanları (en büyük eksen, birim): bibo-bash/characters 9.000 (18/18 dosya tam 9.000), humans 1.971, buildings 1.300, commercial 2.084, roads 1.000, nature2 1.000, vehicles 4.341; bibo-dash/q_env medyan 2.383 ama maksimum 422.072 — NormalCar1.glb ve Taxi.glb 422.07, SUV 420.93, SportsCar2 392.65, Cop 373.05 birim. İçe aktarmada root_scale=1.0 olduğu için bu farklar motora aynen giriyor ve sahnede elle telafi ediliyor (character_rig.gd:13 `char_scale: float = 1.3`, `feet_y: float = -0.7`). Sektör kontrol listelerinde bu maddenin adı 'units/scale' ve 1 m referans nesnesiyle sınanır; dışa aktarımda bir kez düzeltilmesi önerilir.


- **Eşik:** 1 birim = 1 metre. İnsan boyu modeller 1.60–1.95 birim (bugün karakterler 9.000). Tek bir kategori klasöründe en büyük/en küçük en-boy oranı ≤ 8× (bugün q_env 2911×, vehicles 21×). Sahne kodunda sabit telafi çarpanı sayısı = 0 (bugün en az 3: char_scale 1.3, feet_y -0.7, ts/s).

- **Bizde:** Ölçek sahnede elle çarpanla düzeltiliyor; aynı sahnedeki iki insan ailesi (characters 9.000 merkez-pivot, humans 1.971 taban-pivot) farklı sözleşmeden geliyor.

- **Kaynak:** <https://sunstrikestudios.com/en/blog/3d-game-art-outsourcing-guide/>


#### [kritik · gunler] Bütünlüğü zorlayan paylaşılan kitaplık sekiz kopyaya ayrılmış; stylize.gd üç ayrı sürüm

addons/umuty_engine sekiz oyunun her birine kopyalanmış ve sekiz farklı küme md5'i veriyor (aurora 28 dosya, bibo-* 56, card-royale 40, night-hunt/okey 42). .uid dosyaları zaten projeye özgüdür, onları ayıklayınca gerçek kod kayması kalıyor: `scripts/stylize.gd` ÜÇ sürüm (bibo-bash 220 satır / bibo-dash 241 satır / bibo-tumble ve bibo-market 160 satır), `scripts/anim_kit.gd` İKİ sürüm. bibo-dash'teki fazladan 21 satır yeni bir ön ayar (`kosu_altin_saat`) ekliyor — yani her oyun kendi görsel ayarını paylaşılan dosyanın İÇİNE yazmış, dışına değil. Görsel bütünlükten sorumlu dosyanın kendisi çatallanınca bütünlük mekanizması çalışamaz. Tutarlılık sisteminin en az bir denetim noktası ENTEGRASYONDAN SONRA olmalı: temsilci bir parti varlığın motor içinde, gerçek ışık ve son işlem altında birlikte incelenmesi.


- **Eşik:** addons/umuty_engine içindeki .gd/.gdshader dosyalarının oyunlar arası benzersiz sürüm sayısı = 1 (bugün stylize.gd 3, anim_kit.gd 2). Ön ayarlar paylaşılan dosyada değil, oyun başına ayrı bir veri dosyasında. CI'da 'kitaplık kayması' kapısı.

- **Bizde:** Kitaplık git alt modülü/sembolik bağ değil, kopyala-yapıştır; sekiz kopya bağımsız evrilmiş.

- **Kaynak:** <https://nastyrodent.com/visual-consistency-across-the-aaa-production-pipeline/>


#### [kritik · haftalar] Beğenilen oyunda bütünlük kitinin HİÇBİRİ yok — kit bütünlük üretmiyor, tek elden yapım üretiyor

Hangi bütünlük betiğinin hangi oyunda olduğunu çıkardım. stylize.gd ve art_director.gd yalnız dört bibo oyununda var; surface_kit.gd, value_scale.gd, frame_grade.gd, fx_library.gd, anim_kit.gd, ui_kit.gd yedi oyunda var ama aurora-2048'de YOK. Yani sahibin beğendiği tek oyun, bütünlük kitinin hiçbirini kullanmayan oyun. Bu, kitin işe yaramadığını değil, kitin heterojen varlık yığınının ÜSTÜNE sonradan sürüldüğünü gösterir. Küçük ekiplerde ölçülen aynı hata: iki kişilik bir ekibin sanat yönetmeni, 'aynı iki kişi olduğu için uyumlu görünecekti' varsayımını sonradan 'bir hata' diye niteliyor ve 'kendi işimin güne göre ne kadar farklı görünebileceğini fena halde hafife almıştım' diyor. Tek kişi olmak bütünlük garantisi değildir; yazılı kural ve denetim noktası gerekir.


- **Eşik:** Her oyun aynı bütünlük betik kümesini kullanır: kapsama oranı 8/8 (bugün stylize/art_director 4/8, surface_kit/value_scale/frame_grade/fx_library/anim_kit/ui_kit 7/8). Ya da betikler kaldırılır ve kural yazıya döner — ikisinin arası (bazı oyunda var, bazısında yok) yasak.

- **Bizde:** Kit kısmi uygulanmış; aurora elle tutarlı, bibo'lar kitle tutarlı olmaya çalışıyor, ikisi birbirine benzemiyor.

- **Kaynak:** <https://itch.io/devlog/242179/devlog-09-reflections-on-our-art-direction.amp>


#### [kritik · gunler] Otomatik varlık doğrulayıcı yok; sektörde bu bir iş tanımı maddesi

tools/ altında 70+ Python/GDScript QA betiği var (standards.py, ses_olcum.py, silhouette.py, renk.py, malzeme.py, audit_skins.py ...) ama adında/işinde varlık doğrulaması (isim, ölçek, pivot, UV, poligon, doku çözünürlüğü) olan tek araç yok; audit_skins.py yalnız bozuk FBX→GLB deri aktarımını yakalıyor. Sektörde bu açık bir rol: Keywords Studios ilanı 'adlandırma sözleşmelerini, iskelet standartlarını, rig bütünlüğünü ve performans bütçelerini zorlayan doğrulama araçları kur' diyor; Hangar 13 lead ilanı 'varlık sürümleme, içerik doğrulama ve otomatik derleme için en iyi pratikleri belirle' diyor; Larian ilanı 'tüm oyun içi sanat varlıkları için teknik ve kalite standartlarını tanımla, kur ve ZORLA' diyor. Unreal'de bu Data Validation eklentisiyle yapılır ve testler hem artist gönderim yapmadan önce yerel olarak hem de sürüm kontrolüne gönderimde sunucu tarafında koşar.


- **Eşik:** tools/qa/varlik_dogrula.py: 7 kural (ad deseni, ölçek bandı, pivot sınıfı, benzersiz md5, doku çözünürlük kademesi, gömülü malzeme sayısı, yinelenen ad). 2434 varlığın %100'ü taranır, ihlal sayısı yayın öncesi = 0. Koşma süresi ≤ 60 sn. git pre-commit kancasına bağlı.

- **Bizde:** Yok. Bu yüzden yukarıdaki altı kusurun hiçbiri bir kapıda yakalanmadı.

- **Kaynak:** <https://apply.workable.com/keywords-intl1/j/B22F523F85>


#### [kritik · gunler] Kabul kapısı yok: her varlık motora incelenmeden giriyor — 16 maddelik denetim listesi şablonu mevcut

Depoda bir varlığın oyuna alınmasından önce geçtiği hiçbir kabul adımı yok (tools/ altında varlık doğrulayıcı sıfır, docs/STUDYO_STANDARDI.md aşamaları tarif ediyor ama varlık düzeyinde onay listesi yok). Yayımlanmış, sayıyla çalışan bir şablon var: sanat kitabı denetim listesi 16 evet/hayır maddesi, puanlama yok — tuval ölçüsü sınıfa uygun mu, doygunluk katman bandında mı, kapalı dış hat iç çizgilerden kalın mı, malzeme bölgesi başına ≤4 ton, karakterde pişmiş gölge yok, arayüzde saf siyah/saf beyaz yok, ekranda en fazla 1 vurgu rengi, siluet testini geçiyor mu, en karanlık ve en aydınlık sahnede okunuyor mu, adlandırma sözleşmesine uyuyor mu, konsept ve referans sayfası saklandı mı. Ölçüm yöntemi de verilmiş: görüntü 192×192'ye indirilip HSV'ye çevrilir, alfa>200 pikseller ortalanır. Ayrıca sayısal ayrışma kuralı: karakter, içinde durduğu odanın ortalama doygunluğunun EN AZ İKİ KATI olmalı; değilse karakter parlatılmaz, oda doygunluğu düşürülür.


- **Eşik:** 16 maddelik kontrol listesi docs/VARLIK_KABUL_LISTESI.md olarak yazılır; yeni giren her varlık için doldurulur. Karakter/zemin doygunluk oranı ≥ 2.0× (bugün ölçülmedi). Siluet testi: %100 siyah doldurulmuş varlık 3 saniyede doğru adlandırılır. Oda doygunluğu tavanı %31, karakter bandı %42–56.

- **Bizde:** Varlıklar indirildiği gibi klasöre kopyalanıyor; hiçbiri bir listeden geçmiyor.

- **Kaynak:** <https://blog.makko.ai/game-art-bible-template/>


#### [kritik · gunler] Godot'ta içe aktarma normalleştirmesi mümkün: Import Defaults + _post_import kancası

Üç mekanizma var ve üçü de bizde kullanılmıyor. (1) Proje Ayarları > Import Defaults sekmesi kaynak türü başına proje geneli varsayılan belirler; Preset menüsü hazır ayar kümeleri sunar ve varsayılanlar kaydedilip temizlenebilir. (2) Advanced Import Settings > Actions > Extract Materials malzemeyi dışarı .tres olarak çıkarır — çıkarıldıktan sonra kaynak sahne yeniden içe aktarıldığında Godot bu malzemelere yapılan değişikliklerin üzerine YAZMAZ; malzeme 'Placeholder' yapılırsa yüzey yuvaları korunur ve farklı malzemeler atanabilir. (3) `@tool extends EditorScenePostImport` ile yazılan bir betik import_script/path'e bağlanır, `_post_import(scene)` ile içe aktarılan kök düğümü alır ve DEĞİŞTİRİLMİŞ sahneyi döndürür — ölçek normalleştirme, pivot taşıma, malzeme atama burada otomatik yapılabilir. Toplu iş için EditorScenePostImportPlugin'in _pre_process/_post_process kancaları var.


- **Eşik:** import_script/path dolu olan glb oranı ≥ %95 (bugün %0). Betik üç kuralı uygular: (a) kategoriye göre root_scale ile 1 birim = 1 m, (b) zemine oturan kategorilerde pivot tabana, (c) malzeme adı eşleşirse paylaşılan .tres'e bağla. 2434 dosyanın yeniden içe aktarımı tek komutla ve ≤ 20 dk.

- **Bizde:** Üç mekanizmanın üçü de boş: Import Defaults ayarlanmamış, materials/extract=0, import_script/path="".

- **Kaynak:** <https://docs.godotengine.org/en/stable/classes/class_editorscenepostimport.html>


#### [kritik · saatler] Teknik sanat rolü: bütünlüğü kim zorlar — ad değil, ADLANDIRILMIŞ KAPI SAHİBİ

Tutarlılık sisteminin yedi kapısı ve her birinin sahibi tarif ediliyor: konsept-3B sadakati (siluet/oran kayması), lookdev doğrulaması (onaylı kıyas render'ına karşı), kahraman karşılaştırması (yeni varlık eşleştirilmiş ışık ve kamerada kahraman varlıkla yan yana — başarısızlık işareti: 'başka bir oyundan gelmiş gibi okunuyor'), renk ve değer doğrulaması (renk betiği, palet kısıtı, korunan renkler), motor içi teknik çapraz kontrol (varlıklar hedef ışık altında BİRLİKTE), çok-satıcılı çapraz kontrol (aynı stil kılavuzuna rağmen çıktıların ayrışması), kurtarma denetimi. Belgenin tek kuralı şu: her kapının bir BÖLÜM değil, ADI olan bir sahibi olmalı; en tepede tek bir görsel otorite bulunmalı. Bizde tek kişi olduğu için sahip zaten belli — eksik olan kapının kendisi ve kaydı. Aynı belge çok kaynaklı üretimin başarısızlık biçimlerini de sayıyor: geri bildirimin parçalanması, aynı kılavuzun farklı yorumlanması, referans çürümesi (değişiklik her kaynağa ulaşmaz), kayda geçmemiş gayri resmi istisnalar — 14+ paketle çalışırken bizim durumumuz bire bir bu.


- **Eşik:** Yedi kapıdan en az üçü yazılı ve kayıtlı: (1) kahraman karşılaştırması, (2) motor içi parti incelemesi, (3) renk/değer doğrulaması. Her kapı için tarih, varlık listesi, karar (geçti/kaldı) docs/ altında kayıt. Entegrasyon SONRASI parti incelemesi ayda en az 1 kez, parti ≥ 12 varlık.

- **Bizde:** Kapı yok, kayıt yok; varlıklar tek tek değerlendiriliyor ve ancak oyunda yan yana gelince uyumsuzluk görülüyor — belgenin tam olarak uyardığı hata.

- **Kaynak:** <https://nastyrodent.com/visual-consistency-across-the-aaa-production-pipeline/>


#### [yuksek · gunler] Pivot sözleşmesi yok: aynı klasörde hem taban hem merkez pivot

Sınırlayıcı kutunun alt Y değerini ölçtüm (|min_y| < 0.01 ise taban pivot). bibo-bash/vehicles: 157 modelin 107'si taban, 50'si merkez pivotlu — TEK klasörün içinde iki sözleşme. characters: 18/18 merkez pivot, geri kalan her klasör ağırlıklı taban pivot. nature2: 298 taban / 29 merkez. props2: 177 taban / 15 merkez. Pivot yerleşimi işleve göre belirlenir (proplar tabanda, karakterler ayakta, modüler parçalar oturma köşesinde) ve 'pivot positions' sektör teslim-onay listelerinin sabit maddesidir. Merkez pivotlu bir prop zemine konduğunda yarısı yere gömülür; kodda bunun telafisi feet_y gibi sihirli sayılarla yapılıyor.


- **Eşik:** Zemine oturan kategorilerde (buildings, props, nature, roads, vehicles, obstacles, parkour, food) taban-pivot oranı ≥ %98 (bugün vehicles %68, nature2 %91, props2 %92, characters %0). Bir klasörde karışık pivot = kapı kırmızı.

- **Bizde:** Düzeltme içe aktarmada değil, oyun kodunda yapılıyor (character_rig.gd feet_y=-0.7), yani her yeni kullanım yerinde yeniden yapılması gerekiyor.

- **Kaynak:** <https://sunstrikestudios.com/en/blog/3d-game-art-outsourcing-guide/>


#### [yuksek · saatler] Adlandırma: 2434 dosyanın %39,8'i baskın sözleşmenin dışında — her satıcının şeması olduğu gibi içeride

Dosya adı desenlerini saydım: kebab-lower 1465, 'diğer' (Kenney'in snake+camelCase melezi) 631, snake_lower 216, Pascal_Snake 121, karışık 1. Örnekler: `ground_pathCornerSmall`, `tree_pineRoundD`, `plant_bushTriangle`, `fence_simpleDiagonal` (Kenney); `1Story_RoundRoof_Mat`, `2Story_Stairs`, `2Story_Sign_Mat` (Quaternius); `building-type-a`, `present-b-rectangle` (bizim). Yani 14+ paketin her biri kendi adlandırma dünyasını getirmiş ve hiçbiri çevrilmemiş. Gerçek stüdyolarda içe aktarma hattının ilk denetimi isim doğrulamasıdır (InnoGames'in Unity hattı adlandırma doğrulaması ve basit hataları erken yakalayan akıl sağlığı kontrolleri içerir); Keywords Studios'un teknik sanatçı ilanı doğrudan 'adlandırma sözleşmelerini zorlayan doğrulama araçları yaz' diyor.


- **Eşik:** Tek sözleşme (`kategori-ad-varyant.glb`, kebab-lower) uyum oranı ≥ %99 (bugün %60,2). İsim doğrulayıcı CI'da kırmızı veriyor. Aynı ad farklı içerik sayısı = 0 (bugün bibo-bash 3, bibo-dash 3, bibo-tumble 2).

- **Bizde:** tools/ altında 70+ QA betiği var ama hiçbiri varlık adı/ölçek/pivot denetlemiyor; 'valid/lint/doğrula' adlı araç sayısı 0.

- **Kaynak:** <https://blog.innogames.com/building-a-custom-asset-pipeline-for-a-unity-project/>


#### [yuksek · saatler] Klasör adlarındaki '2' eki bir sorunun belirtisi — evet, ve ölçülebilir bir belirti

Sorunun cevabı net: `commercial2`(41), `props2`(197), `nature2`(329), `food2`(200), `jingles2`, `ui2` klasörleri kategori değil, PAKET sınırıdır. Kanıt: games/bibo-bash/assets/models/commercial ve commercial2 klasörlerinin ikisinde de `building-a.glb` ve `building-c.glb` adlı dosyalar var — aynı kategori, iki paket, iki klasör. Aynı şekilde bibo-market/food (8 dosya, medyan 0.476) ile food2 (200 dosya, medyan 0.440) aynı şeyin iki paketi. Stüdyo klasör yapısı kategoriye göre standartlaştırılır, kaynağa göre değil; Kenney'in kendi paketleri de yalnız kendi aileleri içinde birleşmek üzere tasarlanmıştır (roguelike karakterleri 'zaten dahil olan Roguelike paketine uyar' diye duyurulur), aileler arası değil.


- **Eşik:** Sayı ekli klasör sayısı = 0 (bugün 6). Klasör adı yalnız kategori (vehicles, props, nature, buildings, food, characters) ve her kategoride tek stil ailesi. Kategori başına stil ailesi sayısı = 1 (bugün bibo-bash/nature'da en az 2: Kenney Nature + Quaternius).

- **Bizde:** Paket sınırı klasör adına sızmış; iki paket yan yana durduğu için sahnede iki stil yan yana geliyor — sahibin 'birbiriyle uyumsuz' dediği şey bu.

- **Kaynak:** <https://kenney.nl/assets>


#### [yuksek · gunler] Kaynak dosya YOK: assets/source'ta 16 SVG var, kendi .blend/.psd'miz sıfır

assets/source altında toplam 16 dosya var, hepsi .svg (ui-kit.svg, runner-hero.svg, arena-kit.svg, premium-*-v2.svg vb.) ve klasör adları eski proje adlarıyla (chaos-street-arena, meme-dash-arena, merge-meme-market, parkour-fail-simulator) — yani güncel sekiz oyunun adıyla bile eşleşmiyor. Depoda 6474 .blend var ama hepsi satıcı paketinin içinde (assets/quaternius/...). Bize ait tek bir .blend, .psd, .aseprite veya .kra yok. Sonuç: hiçbir türetilmiş varlık yeniden üretilemez — bir ağacın rengini değiştirmek istesek kaynağı olmadığı için glb'yi elle kurcalamak zorundayız. Yaygın pratik kaynak dosyaları (.psd/.blend/.kra) ayrı bir depoda, oyun deposunda yalnız optimize edilmiş dışa aktarımları (.png/.fbx/.ogg) tutmaktır; binary'ler Git LFS ile izlenir ve geçmişte duranlar için `git lfs migrate` gerekir.


- **Eşik:** Bizim ürettiğimiz her türetilmiş varlığın kaynağı var: kaynaklı varlık oranı ≥ %95 (bugün, bizim ürettiklerimiz için ≈%0 — 16 SVG dışında). assets/source klasör adları güncel 8 oyunla birebir eşleşir (bugün 4/4 eski ad).

- **Bizde:** Kaynaksız; bir varlığı değiştirmek = yeniden indirmek veya elden geçirmek.

- **Kaynak:** <https://gamedevcheatsheet.com/git-gamedev>


#### [yuksek · gunler] Doku çözünürlüğünde yedi kademe; mobilde 2048'lik normal haritalar duruyor

games/*/assets/models altındaki 121 doku dosyasını sips ile ölçtüm: 1024×1024 → 72 dosya, 512×512 → 14, 2048×2048 → 13, 1×1 → 8, 256×128 → 7, 128×128 → 4, 256×256 → 3. Yedi ayrı kademe. 2048'liklerin hepsi bibo-dash/assets/models/humans altında Quaternius kaynaklı: T_Hair_1_Normal.png, T_Superhero_Male_Normal.png, T_Superhero_Female_Roughness.png vb. Aynı sahnede 1×1 piksellik düz renk dokusuyla 2048'lik normal harita yan yana duruyor. Ayrıca 2434 modele karşılık yalnız 121 doku var: bibo-bash'te 881 glb'nin 528'inde görüntü referansı var, 353'ünde yok — yani tek sahnede iki ayrı yüzeyleme ailesi (dokulu atlas vs. yalnız baseColorFactor). Texel yoğunluğu bir varlık kümesi boyunca tutarlı kalmalıdır ve kategori + kamera mesafesine göre kademeli bir aralık olarak belgelenir; entegrasyondan sonra motor içinde partiyle kontrol edilir.


- **Eşik:** Mobilde en fazla üç kademe: 1024 (karakter/kahraman), 512 (prop/çevre), 256 (ikincil). 2048 sayısı = 0 (bugün 13). 1×1 dolgu doku sayısı = 0 (bugün 8). Bir sahnede dokulu/dokusuz model oranı ya ≥%90 ya ≤%10 (bugün bibo-bash %60/%40 — en kötü durum).

- **Bizde:** Kademe kuralı yok; .import'ta lightmap_texel_size her dosyada 0.2 — kategoriye göre kademelendirilmemiş.

- **Kaynak:** <https://nastyrodent.com/visual-consistency-across-the-aaa-production-pipeline/>


#### [yuksek · saatler] Ses karma hiyerarşisi dosyada değil kodda; default_bus_layout.tres sekiz oyunda da yok

Godot'ta veri yolu düzeni res://default_bus_layout.tres dosyasına otomatik kaydedilir ve Master'ın altındaki yollar oraya yazılır; her AudioStreamPlayer hedef yolunu ADIYLA seçer, yolun adı değişirse bağ kopar ve ses Master'a düşer. Depoda .tres sayısı sıfır, yani hiçbir oyunda bu dosya yok. Yollar çalışma anında kodla kuruluyor (aurora-2048/scripts/systems/juice.gd:78-80 AudioServer.add_bus / set_bus_name / set_bus_send). Oyun başına ölçüm: aurora, bibo-bash, bibo-tumble, bibo-market, card-royale birer add_bus; bibo-dash iki; okey-classic yalnız 'SFX' (Music yolu YOK); night-hunt sıfır add_bus ve hiç bus ataması yok — 15 sesinin hepsi doğrudan Master'a gidiyor, yani kullanıcı müziği kısamaz, duck/sidechain yapılamaz. Yayınlanmış yükseklik hedefi Sony ASWG-R001: taşınabilir için ≈-18 LUFS, gerçek tepe ≤ -1 dBTP.


- **Eşik:** Sekiz oyunda da res://default_bus_layout.tres var ve aynı dört yolu içeriyor: Master > Music, SFX, UI, Ambience (bugün 0/8). night-hunt'ta bus ataması olmayan AudioStreamPlayer sayısı = 0 (bugün hepsi). Master çıkışı ≤ -1 dBTP, müzik -19 LUFS, sfx/jingle -15 LUFS, ambiyans -25 LUFS (STUDYO_STANDARDI §5.1), yol başına sapma ≤ 2 LU.

- **Bizde:** Karma hiyerarşisi kodda, sürümlenebilir bir kaynak dosyada değil; iki oyun eksik hiyerarşiyle çalışıyor.

- **Kaynak:** <https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html>


#### [yuksek · gunler] Casual mobilde sanat hattının kısaltılmış hali: 12 adımın 4'ü atlanır, ama ATLANAN ADIM KAPIYI ATLAMAZ

Tam hat şu sırayla tanımlanıyor: keşif (referans, sanat sütunları, teknik bütçeler, kabul ölçütleriyle sanat kitabı) → motorda doğrulama (seri üretimden önce 2-3 temsil varlık, 1-2 hafta) → üretim (konsept, blockout, high-poly, low-poly/retopo, UV, bake, doku, rig/skin, LOD, çarpışma, motora aktarım, motor kurulumu) → QA ve teknik onay. Casual/stylized düşük poligonlu üretimde pratikte atlanan dört adım: high-poly heykel, normal harita bake, karmaşık UV açma (atlas/düz renk yeter) ve çoklu LOD; low-poly akışı 'referans → blockout → topoloji → UV → düz renk/palet doku → dışa aktarım' şeklinde kısalıyor. ATLANMAYAN: keşif ve sanat kitabı, motorda doğrulama partisi, QA/teknik onay. Bizde tam tersi oldu — atlanmaması gereken üçü atlandı, zaten gerekmeyen dördü de yapılmadı.


- **Eşik:** Her yeni varlık kümesi için önce 2-3 adet temsil varlık motorda, hedef ışık ve son işlem altında doğrulanır; onay gelmeden küme içeri alınmaz. Doğrulama partisi boyutu 2-3, süre ≤ 2 gün. Poligon bütçesi: basit prop 300–1500 üçgen.

- **Bizde:** 14+ paket toplu halde kopyalandı; hiçbirinde temsil varlık doğrulaması yapılmadı. Bugünkü dağınıklık bunun doğrudan sonucu.

- **Kaynak:** <https://pixune.com/blog/low-poly-game-art-guide/>


#### [orta · saatler] Ses adlandırmada beş ayrı şema; UCS gibi bir sözleşme hiç uygulanmamış

1381 .ogg + 23 .mp3 saydım. Adlar beş ayrı dünyadan: Kenney Impact (`impactPunch_medium_002.ogg`, `impactWood_light_002_v1.ogg`), Kenney Music Jingles (`jingles_SAX10.ogg`, `jingles_NES05.ogg`, `jingles_PIZZI14.ogg`), Kenney Digital (`powerUp9.ogg`, `phaserDown2.ogg`), Kenney UI (`confirmation_001_v2.ogg`, `click_001_v2.ogg`), bizim kebab (`card-slide-1.ogg`) ve night-hunt'ın düz Türkçe şeması (`atis_pompali.ogg`, `uzuv_kopma.ogg`, `isabet_varil.ogg`). Ses kitaplıkları için kamuya açık bir standart var: UCS (Universal Category System), dosya adı kalıbı `CatID_FXName_CreatorID_SourceID` ve CatID listeden değiştirilmeden en başa yazılır; v8.2 sürümünde 82 üst kategori / 753 alt kategori. Bu uygulanmadığı için 'aynı türden ses' aramak imkânsız ve pitch türevleri (_v1/_v2) ayrı bir kuralla değil elle üretilmiş.


- **Eşik:** UCS uyumlu ad oranı ≥ %95 (bugün %0). Kalıp: `CatID_Aciklama_UMUTY_<oyun>.ogg` (ör. `IMPTWood_KutuKirilma_UMUTY_bibobash.ogg`). Oyun başına farklı adlandırma şeması sayısı = 1 (bugün depoda 5).

- **Bizde:** Her paketin adı olduğu gibi; night-hunt tamamen ayrı bir dilde ve klasörsüz.

- **Kaynak:** <https://www.spencerbruce.com/blog1/2025/10/3/understanding-the-universal-category-system-ucs>


#### [orta · saatler] Ses klasör yapısı sekiz oyunda sekiz farklı; night-hunt'ta klasör bile yok

assets/audio altındaki klasörleri karşılaştırdım: aurora-2048 {digital, jingles, jingles2, music, ui, ui2}; bibo-bash {jingles, music, proc, sfx, ui}; bibo-dash {jingles, music, proc, sfx, ui}; bibo-tumble {jingles, music, proc, sfx} — ui YOK; bibo-market {impact, jingles, jingles2, music, proc, ui}; card-royale {casino, jingles, music, ui, ui2}; okey-classic {casino, impact, jingles, ui} — music YOK; night-hunt: hiç alt klasör yok, 15 ogg dosyası kökte düz duruyor. Yine '2' eki (jingles2, ui2) ikinci paketin yanına boşaltıldığının izi. Stüdyo pratiğinde klasör yapısı varlık kategorisine göre standartlaştırılır ve içe aktarma hattının doğruladığı şeylerden biridir.


- **Eşik:** Sekiz oyunda tek şema: assets/audio/{music, sfx, ui, ambience, jingle}. Uyum 8/8 (bugün 0/8). '2' ekli ses klasörü = 0 (bugün 4).

- **Bizde:** Her oyun kendi yapısını kurmuş; ortak bir ses kitaplığı dizini yok.

- **Kaynak:** <https://blog.innogames.com/building-a-custom-asset-pipeline-for-a-unity-project/>


### Temin kaynakları

| kaynak | lisans | ticari | ne var | stil ailesi | hangi oyun |
|---|---|---|---|---|---|
| [Universal Category System (UCS) v8.2 k](https://www.spencerbruce.com/blog1/2025/10/3/understanding-the-universal-category-system-ucs) | kamu malı (public domain) girişim | evet | 82 üst kategori, 753 alt kategori ve eşanlamlılar; dosya adı kalıbı CatID_FXName_CreatorID_SourceID. 1404 ses dosyamızın | ses kitaplığı adlandırma sözleşmesi (görsel/sonik stil değil, sınıflan | - |
| [SFXnamer — UCS uyumlu dosya adı üretec](https://sfxnamer.vercel.app/) | dogrulanamadi | dogrulanamadi | Ücretsiz çevrimiçi UCS ad üreteci. 1404 dosyalık toplu yeniden adlandırma için elle kullanılabilir; ama bizim durumumuzd | araç — adlandırma | - |
| [Netflix UnrealValidationFramework](https://github.com/Netflix-Skunkworks/UnrealValidationFramework) | açık kaynak (Netflix-Skunkworks) | evet | Varlık doğrulama çatısının API yapı taşları. Godot'ta doğrudan kullanılamaz ama kural/sonuç/seviye modeli tools/qa/varli | araç — teknik sanat doğrulama deseni | - |
| [Kenney varlık paketleri (CC0)](https://kenney.nl/assets) | CC0 1.0 Universal | evet | Zaten kullandığımız 11+ paketin kaynağı. Kritik not: paketler yalnız KENDİ aileleri içinde birleşmek üzere tasarlanmış ( | Kenney düşük poligon / düz renk atlas ailesi — bizim 2434 modelimizin  | - |
| [Sanat kitabı şablonu — ölçülebilir kur](https://blog.makko.ai/game-art-bible-template/) | dogrulanamadi | dogrulanamadi | docs/VARLIK_KABUL_LISTESI.md'nin iskeleti: 16 evet/hayır maddesi, doygunluk bantları (karakter %42–56, oda tavanı %31),  | üretim sözleşmesi şablonu — stil ailesi bağımsız | - |

### Bütünlük kuralları (denetlenebilir)

- TEK KİTAPLIK: Aynı varlık iki oyunda iki ayrı dosya olarak duramaz. Kural: games/*/assets/models altında oyunlar arası yinelenen md5 sayısı = 0. Ortak varlıklar /assets/lib/<kategori>/ altında tek nüsha; oyunlar oradan referans alır. (Bugün 781 fazladan kopya.)
- TEK ÖLÇEK: 1 Godot birimi = 1 metre. İnsan boyu modeller 1.60–1.95 birim. Her kategori klasöründe en büyük/en küçük en-boy oranı ≤ 8×. Sahne kodunda sabit ölçek telafi çarpanı yazmak yasak — düzeltme içe aktarmada yapılır. (Bugün karakterler 9.000, arabalar 422.07.)
- TEK PİVOT: Zemine oturan her kategoride (buildings, props, nature, roads, vehicles, obstacles, parkour, food, interior) taban-pivot oranı ≥ %98. Bir klasörde karışık pivot bulunması kapıyı kırmızı yapar.
- TEK AD DESENİ: Tüm 3B varlıklar `kategori-ad-varyant.glb`, kebab-lower; tüm sesler `CatID_Aciklama_UMUTY_<oyun>.ogg` (UCS CatID listesinden). Uyum ≥ %99. Satıcı adı asla olduğu gibi içeri alınmaz, içe aktarmada çevrilir.
- KLASÖR = KATEGORİ, PAKET DEĞİL: Sayı ekli klasör adı (commercial2, props2, nature2, food2, jingles2, ui2) yasak; sayı eki = sıfır. Her kategoride tek stil ailesi.
- PAYLAŞILAN MALZEME ZORUNLU: materials/extract=1 olan glb oranı ≥ %95; oyun başına benzersiz (baseColor, roughness, metallic) üçlüsü ≤ 12; paylaşılan .tres malzeme sayısı 12–24 arası. Bir glb'nin kendi gömülü malzemesiyle oyuna girmesi yasak.
- ÜÇ DOKU KADEMESİ: Yalnız 1024 (karakter), 512 (prop/çevre), 256 (ikincil). 2048 = 0, 1×1 dolgu = 0. Bir sahnede dokulu/dokusuz model oranı ya ≥%90 ya ≤%10 — ortası (bugün bibo-bash %60/%40) yasak.
- KİTAPLIK ÇATALLANAMAZ: addons/umuty_engine içindeki her .gd/.gdshader dosyasının oyunlar arası benzersiz sürüm sayısı = 1. Oyuna özel ön ayar paylaşılan dosyanın içine değil, oyun başına ayrı veri dosyasına yazılır. (Bugün stylize.gd 3 sürüm, anim_kit.gd 2 sürüm.)
- KİT YA HEP YA HİÇ: Bir bütünlük betiği ya 8/8 oyunda kullanılır ya hiçbirinde. Kısmi kapsama (bugün stylize/art_director 4/8, surface_kit ve beşi 7/8) yasak — yarım uygulanan kit, uygulanmamış kitten daha kötü sonuç veriyor.
- SES HİYERARŞİSİ DOSYADA: Sekiz oyunda da res://default_bus_layout.tres var ve aynı dört yolu içerir: Master > Music, SFX, UI, Ambience. Bus ataması olmayan AudioStreamPlayer sayısı = 0. Yükseklik: müzik -19, sfx/jingle -15, ambiyans -25 LUFS; tepe ≤ -1 dBTP; yol başına sapma ≤ 2 LU.
- KAYNAK DOSYASI OLMADAN VARLIK YOK: Bizim ürettiğimiz her türetilmiş varlığın (.glb/.png/.ogg) kaynağı assets/source/<oyun>/ altında durur ve yeniden üretilebilir. Kaynaklı varlık oranı ≥ %95.
- İÇE AKTARMA NORMALLEŞTİRİR: import_script/path dolu olan glb oranı ≥ %95. Betik üç şeyi zorlar: kategoriye göre metre ölçeği, zemin kategorilerinde taban pivot, ad eşleşiyorsa paylaşılan .tres malzemeye bağlama.
- KAPI YAZILI VE KAYITLI: Ayda en az bir kez, en az 12 varlıklık bir parti motor içinde hedef ışık ve son işlem altında BİRLİKTE incelenir; tarih, varlık listesi, geçti/kaldı kararı docs/ altında kaydedilir. Tek tek bakmak bütünlüğü ölçmez.
- KABUL LİSTESİ 16 MADDE: Yeni giren her varlık docs/VARLIK_KABUL_LISTESI.md'yi doldurmadan motora girmez. İçinde sayısal olanlar: malzeme bölgesi başına ≤4 ton, ekranda ≤1 vurgu rengi, arayüzde saf siyah/saf beyaz yok, karakter doygunluğu zemin doygunluğunun ≥2.0 katı, oda doygunluk tavanı %31, karakter bandı %42–56.
- YAPILAMAYAN KURAL KURAL DEĞİLDİR: Yukarıdaki her maddenin tools/qa/varlik_dogrula.py içinde bir karşılığı olacak; araç 2434 varlığın %100'ünü ≤60 sn'de tarar ve git pre-commit kancasına bağlanır. Denetlenmeyen kural tercihtir, kural değil.
- DOĞRULAMA PARTİSİ ÖNCE: Yeni bir paket/küme içeri alınmadan önce ondan 2-3 temsil varlık motorda doğrulanır (süre ≤2 gün). Onay gelmeden kümenin tamamı kopyalanamaz — 14+ paketin toplu kopyalanması bugünkü dağınıklığın doğrudan sebebi.

### Önerilen sıra

1. 1. (saatler) tools/qa/varlik_dogrula.py yaz — 7 kural: ad deseni, ölçek bandı, pivot sınıfı, oyunlar arası yinelenen md5, doku çözünürlük kademesi, gömülü malzeme sayısı, aynı ad/farklı içerik. Önce SADECE RAPOR versiyonu koş ve bugünkü taban çizgisini dondur (781 kopya, 969 ad ihlali, 325× ölçek yayılımı, 67 malzeme tarifi). Kural yazmadan önce ölçmek şart — aksi halde eşiğin kendisi yanlış olur.
2. 2. (saatler) docs/VARLIK_SOZLESMESI.md yaz: 1 birim = 1 m, kebab-lower ad deseni, zemin kategorilerinde taban pivot, üç doku kademesi (1024/512/256), sayı ekli klasör yasak, UCS tabanlı ses adı. Her maddenin karşısına varlik_dogrula.py'deki kural adı yazılacak — denetlenmeyen madde yazılmayacak.
3. 3. (saatler) Sekiz oyuna res://default_bus_layout.tres ekle: Master > Music, SFX, UI, Ambience. night-hunt'ın 15 sesini bus'lara bağla (şu an hepsi Master'a gidiyor), okey-classic'e Music yolu ekle. Bu, tek dosyayla kapanan en ucuz ve en duyulur iş.
4. 4. (günler) İçe aktarma normalleştirme betiği: @tool extends EditorScenePostImport, import_script/path'e bağla. Üç şey yapsın — (a) kategoriye göre root_scale ile metre ölçeği (karakterler 9.000 → 1.80, q_env arabaları 422 → 4.5), (b) zemin kategorilerinde pivot tabana, (c) materials/extract=1. Sonra TÜM projeyi --import ile yeniden içe aktar. UYARI: bayat içe aktarma tuzağı — .import değişmeden oyun eski varlığı kullanmaya devam eder.
5. 5. (günler) Paylaşılan malzeme kitaplığı: çıkarılan malzemeleri ad/renk eşleştirerek 12–24 adet .tres'e indir (bugün bibo-bash 67 ayrı tarif). Paletin kendisi bir dosya olacak. Bu, sahibin 'her şey birbirinden bağımsız' teşhisine doğrudan vuran iş.
6. 6. (günler) Yinelenen varlıkları tekilleştir: /assets/lib/<kategori>/ kur, nature2≡nature ve pickups≡food2 gibi birebir aynı kümeleri tek nüshaya indir, oyunlarda referansa çevir. 781 fazladan kopya → 0. Aynı işte sayı ekli klasörleri (commercial2, props2, nature2, food2, jingles2, ui2) kategoriye göre birleştir.
7. 7. (günler) addons/umuty_engine'i tek nüshaya indir (git alt modülü veya /shared/godot altına taşıma). stylize.gd'nin üç sürümünü birleştir; oyuna özel ön ayarları (ör. kosu_altin_saat) paylaşılan dosyadan çıkarıp oyun başına veri dosyasına al. CI'ya 'kitaplık kayması = kırmızı' kapısı ekle.
8. 8. (saatler) Ses adlarını UCS kalıbına çevir (CatID_Aciklama_UMUTY_<oyun>.ogg) ve klasör şemasını sekiz oyunda aynı dörde indir (music/sfx/ui/ambience). Yeniden adlandırma betiği .import dosyalarını da taşımalı, yoksa her ses yeniden içe aktarılır.
9. 9. (günler) 2048'lik 13 dokuyu 1024'e, 1×1 dolguları kaldır; lightmap_texel_size'ı kategoriye göre kademelendir. Hedef: üç kademe, 2048 = 0.
10. 10. (saatler) docs/VARLIK_KABUL_LISTESI.md — 16 evet/hayır maddesi (doygunluk bandı, ≤4 ton, ≤1 vurgu rengi, saf siyah/beyaz yok, siluet testi 3 sn, en karanlık+en aydınlık sahnede okunurluk, ad sözleşmesi, kaynak dosya saklandı mı). Doygunluk ölçümü 192×192'ye indirip HSV ortalaması alarak otomatikleştirilebilir — tools/qa/renk.py zaten var, üstüne bu bandı ekle.
11. 11. (haftalar) Bütünlük kiti kararı: stylize.gd + art_director.gd ya 8/8 oyuna yayılacak ya tamamen kaldırılacak. Kararı vermeden önce aurora-2048'i (kitin HİÇBİRİNİ kullanmayan, beğenilen tek oyun) kıyas kahramanı say ve diğer yedisini onun ışık/doygunluk/ton profiline karşı ölç.
12. 12. (saatler, sürekli) Ayda bir, en az 12 varlıklık parti motor içinde hedef ışık ve son işlem altında BİRLİKTE incelenecek; tarih + varlık listesi + geçti/kaldı kararı docs/ altına yazılacak. Tek tek bakmak uyumsuzluğu göstermiyor — bugünkü durumun kanıtı bu.

---

# OYUN DENETİMLERİ


## aurora-2048 — karar: **agir_revizyon**

aurora-2048 2B/prosedürel bir oyun: 0 glb, 0 .tres, tüm görsel iki gdshader + 15 StyleBoxFlat + 12 ColorRect ile kodla çiziliyor. Motor katmanı (board.gd, save.gd, loc.gd) ölçülerek sağlam çıktı — yerelleştirme 79 anahtar × 5 dil, 0 eksik; jingle/müzik yüksekliği stüdyo tablosuna uyuyor (-12,0 / -16,7 LUFS, tepe ≤ -1,1 dBTP). Tutarsızlık SUNUM KATMANINDA ve tek bir kökten geliyor: paylaşılan hiçbir kaynak dosyası yok. Palet dosyası yok (60 benzersiz sabit renk literali, 0 .tres), Theme kaynağı yok (138 add_theme_*_override), animasyon sabit dosyası yok (11 create_tween / 30 adım / 18 farklı süre / 15 adım easing'siz), default_bus_layout.tres yok (iki bus çalışma anında kodla kuruluyor), ses seviyesi tablosu yok (8 SFX ham kaynak seviyesinde, telafi 8 ayrı çağrı yerinde sihirli sayı). Sonuç ölçülebilir: 12 temalı palet sistemi var ama arayüzün hiçbir pikseli ona bağlı değil — tasarım tuvalinin %57,7'si tema-kör mor; aynı nesne (karo) üç farklı yuvarlaklıkla çiziliyor; tek bir "uçan etiket" deseni beş kez ayrı sayılarla yazılmış; 259 ses dosyasının 13'ü çalıyor; en sık ve en önemsiz olay (buton tıklaması) oyunun en yüksek sesi.


**Varlık envanteri:** 3B VARLIK YOK: `find . -name '*.glb'` → 0. Oyun içi her görsel prosedürel: 2 gdshader (aurora.gdshader 43 satır, tile_glass.gdshader 58 satır) + 15 StyleBoxFlat.new() + 12 ColorRect.new(). İçe aktarılan .tres/.theme/.material kaynak: 0.

SES — 4 ayrı yukarı-akım paketi, 6 klasöre dağılmış, 259 dosya:
· Kenney "Interface Sounds" → assets/audio/ui/ (6 dosya) VE assets/audio/ui2/ (100 dosya) — AYNI paketin iki kopyası; 6 dosya adı her ikisinde de var ve bayt bayt aynı (boyut/süre/mean dB birebir; yalnız ogg konteyner üstverisi farklı). Ses bankası ikisinden KARIŞIK besleniyor: `move` ui/'den, `nudge` ui2/'den.
· Kenney "Music Jingles" → assets/audio/jingles/ (2 dosya) VE assets/audio/jingles2/ (86 dosya) — yine iki kopya, 2 dosya birebir aynı. `win` jingles/'den, `lose` jingles2/'den.
· Kenney "Digital Audio" → assets/audio/digital/ (63 dosya) — kodda SIFIR referans, tamamı ölü.
· Kevin MacLeod "Deep Haze" (CC-BY 4.0, tek besteci) → assets/audio/music/ (aurora_ambient.mp3 + ondan türetilmiş aurora_ambient_loop.ogg).
Kullanılan: 13 / 259 (%95,0 ölü, 2,65 MB). Teknik karışım: müzik 48 kHz stereo, SFX'lerin tamamı 44,1 kHz; kullanılan 12 dosyanın 5'i mono, 7'si stereo.

YAZI TİPİ — 3 dosya, 6 yukarı-akım aile, 2 kaynak:
· Sora (Google Fonts OFL) — wght 700, main.gd:122
· Space Grotesk (Google Fonts OFL) — wght 600, main.gd:123
· UmutySymbols.ttf — Noto Emoji + Noto Sans Math + Noto Sans Symbols 2 + Noto Sans Symbols'tan `fontTools.merge` ile birleştirilmiş 56 simge (assets/fonts/umutysymbols/KAYNAK.md). Bu ÜÇÜNCÜ yazı tipi ne assets/LICENSES/README.md'de ne oyun içi kredilerde (main.gd:893 "Sora · Space Grotesk — OFL") geçiyor.

PNG — 9 marka görseli + icon.svg. Oyun içi hiçbir doku yok; 9 PNG'nin 6'sı (açılış + simge varyantları) referanslı, 3'ü ölü. Ayrıca mağaza pazarlama kareleri assets/ altında duruyor (assets/branding/store/phone_1-2.png, 1,45 MB) ve `export_filter="all_resources"` + `exclude_filter="tests/*,docs/*,store/*"` ile dışlanmadığı için oyuncunun cihazına iniyor.

TOPLAM ÖLÜ YÜK: 2,65 MB ses + 1,94 MB pazarlama/ölü PNG = 4,59 MB; assets/ toplamı 10 MB → paketlenen varlıkların %46'sı hiç kullanılmıyor.


**Gerekçe:** KÖKTEN YENİDEN DEĞİL, çünkü ölçülen çekirdek sağlam ve atılacak bir şey yok: board.gd (225 satır) kurallı ve geri alma yığınlı, save.gd tek-kare yazma birleştirmesiyle çalışıyor, loc.gd 79 anahtar × 5 dilde 0 eksikle kapanıyor (koddaki 55 çevrilebilir dizenin tamamı sözlükte), iki shader (aurora + tile_glass) oyunun kimliğini gerçekten taşıyor, müzik döngü dikişi ölçülerek onarılmış (-16,7 LUFS, tepe -1,7 dBTP), jingle'lar -12,0 LUFS, 8 mod ve 12 tema veri olarak zaten düzgün modellenmiş. Bunları silmek ölçülmüş iyi işi çöpe atmak olur.

YAMA YETMEZ, çünkü bulguların yedisi tek tek düzeltilebilecek kusurlar değil, EKSİK OLAN DOSYALAR: palet kaynağı yok (60 literal), Theme kaynağı yok (138 override), animasyon sabit dosyası yok (18 süre), default_bus_layout.tres yok, ses olay tablosu yok (9 sihirli dB), ortak UI fabrikası yok (5 kaplama 5 kez, 1 etiket deseni 5 kez). Bir dosyanın yokluğu yamayla kapanmaz — 60 rengi tek tek değiştirmek 60 yeni karar demektir ve bir sonraki ekran yine 61. rengi uydurur. Depodaki ölçüm de bunu söylüyor: assets/LICENSES, GORSEL_KALITE_KARAR_BELGESI §1.3 (\"palet bir dosya değil\") ve BUTUNLUK_OLCUMU aynı kökü başka oyunlarda da işaret ediyor; yani bu bir aurora kusuru değil, depo genelinde kopyalanmış bir desen (bkz. desen taraması kuralı).

AĞIR REVİZYONUN KAPSAMI — eklenecek 5 dosya, dokunulacak 2 dosya:
1. `palet.tres` + AuroraTheme'a UI rol anahtarları (yuzey, yuzey_kenar, metin_bas, metin_ikincil, vurgu, uyari, oyun_cercevesi) → 60 literal 6 role iner, tahta çerçevesi ve engel tema ile döner.
2. `aurora.theme` + `UiKit` fabrikası (buton, hap, panel, kaplama, ucan_etiket) → 138 override ~15'e iner, 5 kaplama ve 5 etiket deseni teke iner, 10 köşe yarıçapı 3'e, 16 punto 6'ya.
3. `hareket.gd` sabitleri (HIZLI 0,12 / NORMAL 0,20 / YAVAS 0,35 + GIRIS/CIKIS/SUREKLI eğrileri) → 18 süre 3'e, LINEAR kaçakları kapanır, 8 geçişsiz duruma 0,18 sn giriş/çıkış eklenir.
4. `default_bus_layout.tres` (Master / Music / SFX / UI) + ayar ekranına iki sürgü → ölü music_vol/sfx_vol canlanır.
5. `ses_tablosu.tres` (olay → dosya → hedef seviye → varyant listesi) + 13 dosyaya tek seferlik normalizasyon geçişi → 16,0 dB'lik ters yayılım hiyerarşiye oturur, 2 sessiz duck kapanır, varyant 1'den 3'e çıkar (havuzda 246 ölü dosya zaten var).
Ayrıca küratörlük yaması: ui2/jingles2 tekilleştirme, digital/ silme, exclude_filter'a assets/branding/store/* — 4,59 MB paket küçülmesi.
Ölçülebilir kapı: revizyon sonrası (a) sabit renk literali ≤10, (b) Theme dışı override ≤20, (c) farklı tween süresi ≤4, (d) oyun içi etkin SFX seviyesi yayılımı ≤6 dB ve sıralama doğru, (e) ölü paketlenmiş varlık ≤%5, (f) açılış karesi koyu piksel oranı ≤%60. Bu altı sayı tutmadan iş bitmiş sayılmaz.


| eksen | şiddet | bulgu | kanıt | ölçüm | çözüm |
|---|---|---|---|---|---|
| gorsel | **kokten** | Palet bir DOSYA değil. 12 temalı AuroraTheme yalnız aurora zeminini ve karo gradyanını besliyor; arayüzün tamamı dağınık sabit renk literalleriyle boyanmış ve hiçbiri temayı bilmiyor. HUD'da AuroraTheme sözcüğü hiç geçmi | `grep -rhoE 'Color\([^)]*\)' --include='*.gd' scripts addons / sort -u → 60 benzersiz liter` | 60 benzersiz sabit renk literali · 0 palet kaynağı (.tres) · tema-duyarlı betik 3 (theme.gd, tile.gd, backgrou | YENİDEN YAPIM. 60 literali tek tek değiştirmek yama değil 60 ayrı karar demek; aynı hata bir ay sonra 61. renkle geri gelir. Tek `palet.tres` + `Auror |
| arayuz | **kokten** | Theme kaynağı yok, her denetim elle giydiriliyor. Beş tam ekran kaplama beş ayrı yerde sıfırdan kuruluyor ve hiçbiri diğerine benzemiyor. | `find . -name '*.tres' -o -name '*.theme' → 0; grep -rhoE 'add_theme_[a-z_]*_override' → 13` | 0 Theme kaynağı / 138 override · 5 kaplamada 3 farklı karartma alfası (0,72 / 0,75 / 0,88), 2 farklı panel ren | YENİDEN YAPIM. Tek `aurora.theme` + `UiKit.kaplama(baslik, govde)` fabrikası. 138 override'ı tek tek hizalamak iki hafta sürer ve bir sonraki ekran yi |
| gorsel | **agir** | Tahta çerçevesi, 16 boş yuva ve engel panelleri sabit mor; 12 temanın 5'inde zeminle ton çatışması var. Orman temasında yeşil bir aurora üzerinde MOR bir tahta duruyor. | `scripts/main.gd:190 `s.bg_color = Color(0.09, 0.075, 0.17, 0.55)` (hue 249°); scripts/main` | Çerçeveyle hue farkı >30° olan tema: 5/12 (Okyanus 38°, Buz 37°, Lav 111°, Orman 143°, Altın 153°). Tema-kör k | Bulgu 1'in palet dosyasına bağlanırsa YAMA (3 satır). Tek başına yamalamak anlamsız — palet dosyası olmadan yine sabit bir renk seçmiş olursunuz. |
| gorsel | **agir** | Stilize cam/aurora dili yalnız 2 yüzeyde var; diğer 25 yüzey düz dolgu. Aynı ızgaranın içinde cam mücevher karonun yanında ışıksız düz gri engel paneli duruyor. | `grep -rn ShaderMaterial scripts → yalnız scripts/tile.gd:25 ve scripts/systems/background.` | Shader'dan geçen yüzey 2 (zemin + karo) · geçmeyen yüzey 25 (15 StyleBoxFlat + 10 ColorRect). Karo 7 shader et | YENİDEN YAPIM — tek bir `yuzey.gdshader` (buzlu cam + iç kenar + isteğe bağlı hale) yazılıp hap/buton/panel/engel/yuva hepsi ondan geçmeli. Yamayla 25 |
| gorsel | **agir** | Oyunun kendi tonu kendi içinde kayıyor: açılış karesi neredeyse tamamen siyah, dolu tahta karesi yarı yarıya. Ekranın altında kalıcı ölü bant var. | `ffmpeg -i docs/qa/baselines/aurora-2048__main.png -pix_fmt rgb24 -f rawvideo → piksel sayı` | Aynı oyunun iki karesi arasında koyu piksel farkı 36,0 puan (89,3 → 53,3). Rakip ham oynanış ortalaması %8 koy | YENİDEN YAPIM — kompozisyon kararı: tahta dikeyde ortalanmıyor (HEADER_H=400 sabit + alt 60 payı), alt bant hiçbir şeye ayrılmamış. Ton hedefi (koyu % |
| arayuz | **agir** | İki ayrı buton dili ve işleyen/işlemeyen basma geri bildirimi. Üstelik aynı 230 px'lik başlık bandında skor hapları neredeyse görünmezken butonlar dolu mor. | `scripts/systems/hud.gd:115-126 (dolgu Color(0.42,0.30,0.72,0.55), 2px kenarlık, normal/hov` | Dolgu alfası 0,55 vs 0,90 (%64 fark) · kenarlık 2px vs 0px · punto 26 vs 34 · kaplama butonlarında basma geri  | Bulgu 6'nın Theme kaynağına bağlanırsa YAMA; ayrı yamalamak üçüncü bir buton dili üretir. |
| animasyon | **agir** | Ortak animasyon sözlüğü yok. Her hareket kendi süresini ve eğrisini kendi satırında uyduruyor; yarısı hiç eğri vermediği için Godot varsayılanı LINEAR ile oynuyor ve BACK/QUAD yaylanmaların yanında mekanik duruyor. | `Tüm tween çağrılarının çıkarımı (scripts/main.gd:678,679,708,709,710,711,733,734,746 · hud` | 11 create_tween · 30 tween adımı · 18 farklı süre (0,09 / 0,11 / 0,12 / 0,13 / 0,16 / 0,18 / 0,20 / 0,22 / 0,2 | YENİDEN YAPIM — `hareket.gd` sabit dosyası (HIZLI 0,12 / NORMAL 0,20 / YAVAS 0,35 + GIRIS=BACK_OUT, CIKIS=QUAD_IN, SUREKLI=SINE) ve 30 adımın hepsinin |
| animasyon | **agir** | Tek bir "uçup kaybolan etiket" deseni BEŞ kez ayrı ayrı yazılmış; hiçbir ikisi aynı sayıları kullanmıyor ve ikisi farklı yazı ailesi kullanıyor. Ayrıca ikisi aynı anda var olan iki ayrı "ipucu" sistemi. | `scripts/main.gd:661 `_float_text` (Sora 38, yalnız 0,70 sn kayma+solma) · main.gd:690 `_ba` | 5 uygulama · 5 farklı başlangıç ölçeği (0,1 / 0,5 / 0,6 / 0,85 / –) · 4 farklı zirve (1,1 / 1,12 / 1,15 / 1,20 | YENİDEN YAPIM — tek `UiKit.ucan_etiket(metin, rol)` fonksiyonu; roller: puan / kilometre / uyari / ipucu. Beş yeri ayrı ayrı hizalamak altıncısını eng |
| animasyon | **agir** | Oyunun EN BÜYÜK arayüz olayları geçişsiz: beş kaplamanın, tema değişiminin ve tahtanın yeniden kurulmasının hiçbirinde tween yok — tek karede yerinde beliriyorlar. Dahası kaplama açılınca animasyonlu zemin tamamen kapatı | `create_tween sayımı: _build_overlay(590-661)=0, _show_theme_picker(751-834)=0, _show_credi` | 8 büyük durum geçişinde 0 ms animasyon (karşılaştırma: +4 puanlık skor yazısı 0,70 sn alıyor). Zemin kapanınca | YAMA (geçişler için: ortak `UiKit.kaplama_ac/kapat` 0,18 sn alfa+ölçek) ama zemin kapatma kuralı YENİDEN tasarlanmalı — şu anki kural tasarruf için gö |
| ses | **agir** | Ses normalizasyon geçişi hiç yapılmamış. Jingle'lar ve müzik stüdyo tablosuna uyuyor ama bu bizim işimiz değil — Kenney paketi zaten -12,0 LUFS geliyor. Sekiz SFX ham kaynak seviyesinde duruyor ve telafi sekiz ayrı çağrı | `ffmpeg ebur128/volumedetect: bong_001(button) mean -13,3 dB · maximize_006(newgame) -13,2 ` | Etkin oyun içi seviye: button -13,3 dB (10 çağrı yeri) > win -15,0 > lose -16,2 > merge -17,3 > move -24,1 > s | YENİDEN YAPIM — 13 dosyaya tek seferlik normalizasyon geçişi (kısa SFX için tepe/RMS hedefi, LUFS değil) + `ses_tablosu.tres` ile olay→dosya→seviye eş |
| ses | **agir** | Ses–anlam eşlemesi dağılmış: tek bir dosya dört farklı anlama biniyor, iki anda iki ses aynı karede üst üste çalıyor, iki anda ise müzik boşuna kısılıyor (duck var, ses yok). Hiçbir olayın varyantı yok. | ``merge` dosyası dört yerde: scripts/systems/juice.gd:137 merge_sound (gerçek birleşme), ma` | 11 ses kimliği / 22 çağrı yeri · olay başına varyant 1 (yalnız merge perde değiştiriyor, 259 dosyalık havuz du | YAMA — ses tablosu (bulgu 11) kurulduktan sonra 6 satır: afişten merge'ü çıkar, chain/moves bitişine kendi sesini ver, milestone ve daily'nin çift ses |
| gorsel | **orta** | Oyunun TEK nesnesi — karo — üç yerde üç farklı yuvarlaklıkla çiziliyor. Mod seçicideki önizleme ızgarası keskin köşeli kareler gösteriyor; oyun ise yuvarlak karolardan oluşuyor. | `scripts/tile.gd:49 `corner = cell_size * 0.16`; scripts/main.gd:962 `sst.set_corner_radius` | 3 farklı yuvarlaklık oranı: %0 (mod önizleme) · %16 (tahta karosu) · %25 (tema örneği). Ayrıca tahta köşesi sa | YAMA — tek bir `UiKit.kose(boyut)` yardımcısı ve önizlemelerde ColorRect yerine Panel+StyleBoxFlat. 20 satırlık iş. |
| ses | **orta** | Ses mimarisi diske yazılmamış ve seviye ayarı ölü yol: iki bus çalışma anında kodla yaratılıyor, default_bus_layout.tres yok, UI ile oynanış sesi aynı fader'da. music_vol/sfx_vol üç yerde okunuyor, hiçbir yerde yazılmıyo | `find . -name 'default_bus_layout*' → 0 sonuç; scripts/systems/juice.gd:74-80 `_ensure_bus(` | 2 bus, 0 kaynak dosyası, 0 efekt (limiter/compressor eklenemiyor) · 2 ayar parametresi: 3 okuma / 0 yazma · te | YAMA (bus layout .tres + ayar ekranına iki sürgü) + ses_katmani.gd'nin bağlanması YENİDEN YAPIM işi (parçanın katmanlara ayrılması gerekir). |
| icerik | **orta** | Mod seçicideki sekiz karttan altısı birebir aynı resmi gösteriyor. Önizleme yalnız tahta boyutuna bakıyor; modu mod yapan kural (süre, engel, geri alma yok, zincir, hamle bütçesi) hiç çizilmiyor. | `scripts/main.gd:1159-1168 — önizleme döngüsünün tek değişkeni `var n := int(MODES[i]["size` | 8 modun 6'sı (KLASİK, ZAMANA KARŞI, ENGELLİ, SERT, ZİNCİR, SAYILI HAMLE) aynı 4×4 nokta ızgarasını çiziyor — k | YAMA — her moda bir kural rozeti (saat / tuğla / kilitli ok / zincir / sayaç) ve engelli modda önizlemeye iki koyu hücre. 40 satır. |
| icerik | **orta** | Renk merdiveni 2048'de bitiyor ama ilerleme 8192'ye kadar sürüyor. 4096 ve üstü her karo 2048'in paletiyle çiziliyor; buna karşılık punto merdiveni 10000+ için dal içeriyor ve iki tema 4096/8192'de açılıyor. Üstüne "Tüm  | `scripts/theme.gd:10 `_VALS := [2,4,8,16,32,64,128,256,512,1024,2048]`; scripts/theme.gd:11` | 11 karo rengi / sınırsız değer merdiveni · 4096, 8192, 16384 karolarının üçü de aynı renk · başarım eşiği 4096 | YAMA — _VALS'a 4096/8192/16384 eklenip üç çift hex yazılması ve başarım eşiğinin `AuroraTheme` içinden hesaplanması (azami unlock). 15 satır. |
| arayuz | **orta** | Üç geçici etiket skor haplarının ve başlığın üstüne düşüyor; konumları birbirinden habersiz sabit sayılarla verilmiş. | `Bant geometrisi: hud.gd:34 başlık y=52 h=80 (52..132) · hud.gd:45-46 haplar y=150 h=118 (1` | 3 geçici etiketin 3'ü de kalıcı bir arayüz öğesiyle çakışıyor; en kötüsü `hint()` 34 px yüksekliğinin %100'ü h | YAMA — tek bir "bildirim yuvası" (haplarla butonlar arası y=272..296 boş şerit) ve beş etiketin oraya alınması. |
| gorsel | **orta** | Yazı tipi rolleri karışmış: sayı yazı tipi (Sora) metin için, arayüz yazı tipi (Space Grotesk) başlık için kullanılıyor ve aynı satırın iki yarısında iki farklı aile duruyor. | `assets/LICENSES/README.md "Sora — Used for tile numbers", "Space Grotesk — Used for title/` | 3 yazı ailesi paketleniyor · sayı yazı tipi 10 metin öğesinde kullanılıyor (karo sayısı dışında 9'u metin) · 1 | YAMA (rol atamalarını düzeltmek) ama kalıcı olması için bulgu 6'daki Theme kaynağına bağlanmalı — yoksa bir sonraki ekranda yine elle seçilir. |
| ses | **orta** | Varlık küratörlüğü yapılmamış: aynı CC0 paketi iki klasörde iki kez duruyor, ses bankası ikisinden karışık besleniyor, bir paketin tamamı ölü ve pakete mağaza pazarlama kareleri giriyor. Lisans/kaynak belgesi de kodla uy | `md5 karşılaştırması: ui/ ve ui2/ ortak 6 dosya adı, boyut/süre/mean dB birebir aynı (yalnı` | 259 ses dosyası / 13 kullanılıyor = %95,0 ölü, 2,65 MB · 8 birebir yinelenen dosya · 1 paket (63 dosya, 987 KB | YAMA — ui2/jingles2'yi tek klasöre indirip ui/jingles kopyalarını sil, digital/'i kaldır, exclude_filter'a `assets/branding/store/*` ve ölü ikonları e |

**En kötü üç:**

1. PALET VE THEME KAYNAĞININ YOKLUĞU — 60 benzersiz sabit renk literali, 138 add_theme_*_override, 0 .tres. 12 temalı bir sistem yazılmış ama arayüzün hiçbir pikseli ona bağlı değil: tasarım tuvalinin %57,7'si (531.640/921.600 px²) tema-kör mor ve 12 temanın 5'inde zeminle hue farkı 30°'nin üstünde (Orman 143°, Altın 153°). Sahibin "her biri bağımsız" teşhisinin tek numaralı sayısal karşılığı bu.
2. SES KARMA HİYERARŞİSİNİN YOKLUĞU — jingle ve müziğin stüdyo tablosuna uyması bizim işimiz değil, Kenney paketinin kendi normalizasyonu (-12,0 LUFS); 8 SFX ham kaynak seviyesinde (mean -13,3 … -22,9 dB) ve telafi 9 ayrı çağrı yerinde elle yazılmış dB sayısı. Sonuç ters sıralama: en sık (10 çağrı) ve en önemsiz olay "buton" -13,3 dB ile oyunun en yüksek sesi, kazanma fanfarından 1,7 dB, hamle sesinden 10,8 dB yüksek. Üstüne 6 duck çağrısının 2'si hiç ses çalmıyor (müzik 8-10 dB, 2 sn boşuna kısılıyor) ve olay başına varyant sayısı 1 — 259 dosyalık havuz dururken.
3. ORTAK HAREKET SÖZLÜĞÜNÜN YOKLUĞU — 11 create_tween, 30 adım, 18 farklı süre, 5 TRANS/EASE kombinasyonu, 15/30 adım hiç eğri vermiyor (LINEAR). Tek bir "uçan etiket" deseni beş kez ayrı sayılarla yazılmış (5 başlangıç ölçeği, 4 zirve, 5 çıkış süresi, 2 yazı ailesi). Buna karşılık oyunun EN BÜYÜK sekiz durum geçişinde (5 kaplama + tema değişimi + tahta yeniden kurulumu) 0 ms animasyon var ve kaplama açılınca arka plan tek karede L≈27,3'ten L≈9,0'a düşüyor — beş kaplamanın dördünde, krediler ekranında değil.

## bibo-bash — karar: **agir_revizyon**

Depo ölçüldü (881 glb, 206 ses, 8.133 satır GDScript, 11 içerik JSON). Teşhis doğrulandı ama kök sebep sanıldığı yerde değil: varlıkların kalitesi değil, HER EKSENDE TEK BİR DOĞRULUK KAYNAĞININ OLMAMASI ve iyi yazılmış sistemlerin CANLI YOLDAN BAYPAS EDİLMESİ. Üç ayrı figür dili aynı karede duruyor (oyuncu=Quaternius HumanRig 1,97 br · boss=Kenney Blocky CharacterRig 2,7 br · kalabalık=prosedürel HedefRig, iskeletsiz) ve dördüncüsü (BiboRig, 411 satır) ölü. Model aileleri beş ayrı birim sözleşmesinden geliyor (1 br = 1 m ile 1 br ≈ 3,5 m arası, 3 m'lik ve 5 m'lik iki ayrı sokak ızgarası). Ses tarafında AudioDirector'ün 6 malzeme bankasının 5'i, BreakLab'in 8 enkaz profilinin 7'si ERİŞİLEMEZ: canlı yoldaki 28 kırılabilir modelin 28'i de "tahta" döndürüyor. 104 kostümün 104 benzersiz tint_hex'i ekrana HİÇ ulaşmıyor, çünkü main.gd var olmayan bir düğüm adını arıyor. Varlık havuzunun %93,5'i (824 glb / 18,2 MB) ve seslerin ~%77'si ölü. .tres/.theme/default_bus_layout.tres sayısı sıfır; 214 benzersiz renk, 26 punto, 15 tween süresi, 6 köşe yarıçapı kodda dağınık.


**Varlık envanteri:** assets/LICENSES/README.md'de 29 tablo satırı ve 22 benzersiz kaynak URL'si var; bunlar 21 AYRI varlık paketine karşılık geliyor: Kenney City Suburban (buildings/ 6, env/ 2), City Commercial (commercial/ 10 + commercial2/ 41), City Roads (roads/ 72), Furniture Kit (props/ 11), Food Kit (market/ 16), Survival+Holiday+Mini Arcade karışımı (props2/ 197, ÜÇ ayrı colormap atlası ile), Nature Kit (nature/ 10 + nature2/ 329), Toy Car Kit (vehicles/ 157), Blocky Characters (characters/ 18 + 18 ayrı texture-a..r png), Prototype Textures (textures/ground2 67 png), Quaternius Ultimate Modular Men (humans/Humans_Master.glb 10,3 MB tek dosya = tüm model baytının %33'ü), ambientCG Asphalt026C, Poly Haven dikhololo_night HDRI, Google Fonts Bangers, UmutySymbols. KAYIT DIŞI 22. aile: assets/models/city/ — 11 glb (Decal_*/Sidewalk_*_3m adlandırması, Kenney'nin küçük-harf-tireli şemasına hiç benzemiyor), License.txt YOK, README'de satırı YOK, 8 doku PNG'sinin 8'i de 1x1 piksel yer tutucu (250 B). README'de kayıtlı `assets/audio/music/market_loop.wav` dosya sisteminde YOK. Doku atlası sayımı: 10 ayrı Textures/ klasöründe 7 BENZERSİZ colormap md5'i + 18 karakter dokusu → yani on bir ayrı pişmiş renk paleti aynı sahnede. Ses: 3 kaynak ailesi (Kenney Impact 140 ogg + Kenney Interface 21 ogg + Kenney Jingles 18 ogg), 1 besteci (Kevin MacLeod, 6 mp3 CC-BY, 9,2 MB) ve kendi prosedürel üretimimiz (proc/ 21 ogg). Toplam 206 ses, 11,1 MB.


**Gerekçe:** Kökten yeniden yapım DEĞİL, çünkü ölçüm motor katmanının sağlam olduğunu gösteriyor: stylize.gd toon yüzey modeli, break_lab.gd'nin 8 malzeme profili, anim_kit.gd'nin yay tabanlı ikincil hareketi, ui_kit.gd'nin tip ölçeği ve StyleBox dili, audio_director.gd'nin katmanlı banka mimarisi, world_composer'ın 480 br'lik şehri — hepsi yazılmış ve çalışıyor. Müzik karması zaten standartta (6 parça -16,4..-17,5 LUFS, 1,1 dB yayılım). İçerik hacmi de gerçek: 80 arena, 1.600 görev, 104 kostüm, 64 prop ailesi, 48 boss, 19 blueprint. Yani sıfırdan yazılacak bir oyun yok.

Yama da YETMEZ, çünkü ölçülen 15 kusurun 5'i (palet, ölçek, figür dili, Theme, bus düzeni) tek tek düzeltilemez: hepsinin ortak sebebi KARAR DOSYASININ YOKLUĞU. Depoda 0 .tres var; bu yüzden 214 renk, 26 punto, 15 tween süresi ve 5 birim sözleşmesi "bozulmuş" değil, hiç tanımlanmamış. Bir tanesini elle uyumlamak bir sonraki ekranda yeniden bozulur — nitekim bozulmuş: dört ayrı kusurun yanında "bu düzeltildi" diyen ayrıntılı yorum var ve dördü de canlı yolda hâlâ kırık (ses malzemesi 28/28 tahta, enkaz 1/8 profil, 104 kostüm 0 etki, score_pop ölü). Yorumların doğru söylemesi için kusurun ikinci bir doğum yolundan kaçmaması gerekiyordu; iki doğum yolu olduğu sürece her yama yarım kalır.

AĞIR REVİZYONUN KAPSAMI (ölçülen sıraya göre):
1. ALTI KARAR DOSYASI yazılsın ve kod yalnız onlardan okusun: palette.tres (6 çıpa × 4 değer basamağı), umuty.theme (tip ölçeği 7 basamak + panel/buton varyantları), motion.gd (5 süre + 3 eğri), default_bus_layout.tres (Master/Music/SFX/UI/Ambience + limiter + sidechain), scale_table.tres (1 br = 1 m, paket başına tek normalizasyon çarpanı), material_tags (tek etiket → ses + enkaz + HUD).
2. FİGÜR KATMANI TEK AİLEYE indirilsin (bu kısım gerçekten yeniden yapım): bibo_rig.gd ve character_rig.gd silinsin, boss ve oyuncu kalabalıkla aynı dile geçsin, tek AnimationTree kurulsun.
3. İKİ DOĞUM YOLUNDAN BİRİ SİLİNSİN: ArenaBuilder+prop_families mı, SceneComposer+MODEL_INFO mu — biri seçilsin, diğeri depodan çıksın. Aynı kural _malzeme_tahmin vs guess_material ve score_pop vs _sayi_pop için de uygulansın.
4. ÖLÜ VARLIK TEMİZLİĞİ: 824 glb / 18,2 MB ve ~159 ses dosyası çıkarılsın; 11 pişmiş renk paleti 2-3'e insin.
5. KAPILAR: run_tests'e dört ölçüm kapısı eklensin — çıplak Color() literali yasak, punto yalnız PUNTO'dan, her MODEL_INFO girdisinde malzeme alanı zorunlu, kare parlaklık dağılımı (koyu ≤%20 / açık ≥%35).

Maliyet tahmini: ~8.133 satırın ~2.000'i dokunulacak (ölü 411+96+81 satır silinir, ~600 satır çağrı yeri karar dosyalarına bağlanır, ~900 satır figür katmanı yeniden yazılır) + 6 yeni kaynak dosyası. Kökten yeniden yapım bunun 4-5 katı olurdu ve zaten doğru çalışan motor katmanını da atardı.

AÇIK RİSK (yama kapsamı dışı, ayrıca karar gerekir): assets/models/city/ klasörü lisans kütüğünde kayıtlı değil, License.txt'si yok ve 8 doku PNG'sinin hepsi 1x1 piksel yer tutucu — yayın öncesi ya kaynağı belgelenmeli ya depodan çıkarılmalı. Ayrıca README'de kayıtlı assets/audio/music/market_loop.wav dosya sisteminde yok.


| eksen | şiddet | bulgu | kanıt | ölçüm | çözüm |
|---|---|---|---|---|---|
| gorsel | **kokten** | Aynı karede ÜÇ ayrı figür dili çalışıyor, dördüncüsü ölü. Oyuncu Quaternius Ultimate Modular Men (gerçekçi oranlı, 37 malzeme, 24 klip), boss Kenney Blocky Characters (kutu figür, 1 malzeme, 27 klip), kalabalığın tamamı  | `scripts/entities/player_controller.gd:88 HUMAN_RIG.attach(_body,"character-a",1.55) · scri` | 4 rig sistemi / 1.077 satır (human_rig 371 + bibo_rig 411 + hedef_rig 253 + character_rig 42); ekranda eşzaman | YENİDEN YAPIM. Figür katmanı tek aileye indirilmeli; yama ile çözülmez çünkü sorun parametre değil, üç ayrı sanat yönü. Önerilen: kalabalık+boss+oyunc |
| gorsel | **kokten** | Model aileleri BEŞ ayrı birim sözleşmesinden geliyor; tek bir dünya ölçeği tablosu yok, her çağrı yeri kendi sihirli çarpanını yazıyor. Bir Kenney banliyö BİNASI doğal boyutta 0,83 br yüksek iken bir Kenney blok KARAKTER | `GLB düğüm dönüşümleri okunarak ölçüldü (scratchpad/glbworld.py): humans/Humans_Master.glb=` | 5 birim sözleşmesi; doğal boyut aralığı 0,191 br – 3,01 br = 15,8x; elle yazılmış ölçek çarpanı 11 ayrı yerde, | YENİDEN YAPIM. docs/ÖLÇEK_SÖZLEŞMESİ.md + `scale_table.tres`: 1 birim = 1 metre sabitlenir, her paket ailesi için TEK normalizasyon çarpanı tabloya ya |
| ses | **kokten** | Malzemeye göre kırılma sesi sistemi CANLI YOLDA ÇALIŞMIYOR. SceneComposer._malzeme_tahmin() 15 anahtar kelime arıyor ama canlı MODEL_INFO'daki 28 modelin HİÇBİRİ bu anahtarlardan birini içermiyor; hepsi varsayılana ("tah | `scripts/systems/scene_composer.gd:257-266 anahtar listesi [bottle,window,light,metal,bucke` | 28/28 model (%100) → 'tahta'; 6 malzeme bankasının 5'i (15 ogg dosyası) erişilemez; oyunun ÇEKİRDEK FİİLİ olan | YAMA + VERİ. _malzeme_tahmin tamamen silinsin; malzeme MODEL_INFO girdisine açık alan olarak yazılsın (28 satır elle etiketleme) ve bir test MODEL_INF |
| icerik | **kokten** | 104 kostümün GÖRSEL YÜZÜ EKRANA HİÇ ULAŞMIYOR. _apply_costume() oyuncunun altında 'BiboRig' adlı bir düğüm arıyor; o adı yalnız bibo_rig.gd:48 yazıyor, oysa USE_HUMAN sabiti true olduğu için her zaman HumanRig takılıyor  | `scripts/main.gd:763 'var prig := _player.find_child("BiboRig", true, false)' ve :764-765 s` | 104 kostüm × 104 benzersiz tint_hex = 0 ekran etkisi; ayrıca `yuzey` (4 değer) ve `flair` (12 değer) alanları  | YAMA (tek satır) + ARDINDAN YENİDEN YAPIM. Acil yama: human_rig.gd attach() içinde r.name = "Rig" ve main.gd'de ada göre değil GRUBA göre arama. Ama a |
| gorsel | **kokten** | Tek bir palet dosyası yok. 31 betikte 279 Color() çağrısı, 214 benzersiz RGB değeri var ve bunların 189'u renkli; 15 derecelik 24 ton kovasının 22'si dolu. Yani oyunun 'renk kimliği' pratikte tüm renk çemberi. Üstelik bi | `grep -rn 'Color(' scripts addons --include='*.gd' → 279 (main.gd 51, ui_kit.gd 32, world_c` | 214 benzersiz renk (hedef: 12-16 marka çıpası + türevleri) · 22/24 ton kovası dolu (hedef ≤6) · 3 rakip palet  | YENİDEN YAPIM. docs/PALET.md + `palette.tres` (Resource): 6 marka çıpası × 4 değer basamağı = 24 isimli renk. Tüm Color() literalleri bu kaynaktan oku |
| ses | **agir** | Tek bir default_bus_layout.tres yok; bus mimarisi kodda iki isimle (Music, SFX) çalışma zamanında kuruluyor. UI, ambiyans, vokal ve müzik aynı iki bus'ı paylaşıyor; ducking yalnız müzikte elle -18 dB yazmayla yapılıyor,  | `project.godot'ta audio/buses ayarı yok, depoda default_bus_layout.tres yok (find çıktısı b` | 2 bus (hedef en az 5: Master/Music/SFX/UI/Ambience); 0 AudioStreamPlayer3D / 13 AudioStreamPlayer; 0 bus efekt | YENİDEN YAPIM (küçük ama yapısal). default_bus_layout.tres oluşturulsun: Master(Limiter) ← Music(Compressor, sidechain SFX) ← SFX ← UI ← Ambience. Dar |
| ses | **agir** | Aynı ROLDEKİ sesler arasında ölçülen seviye farkı kabul edilemez. Ambiyans döngülerinde ortalama seviye farkı 18,8 dB: bölge değiştirince ortam sesi birden ~19 dB sıçrıyor. Kırılma bankaları arasında 8,3 dB fark var: bez | `ffmpeg volumedetect ölçümü: amb_wind -11,5 / amb_shop -11,8 / amb_city -12,2 dB'e karşı am` | Ambiyans ortalama yayılımı 18,8 dB (hedef ≤3 dB) · kırılma bankası yayılımı 8,3 dB (hedef ≤2 dB) · vokal-darbe | YAMA. docs/SES_SEVIYE_SOZLESMESI.md + tek seferlik toplu normalizasyon betiği: ambiyans -24 LUFS, kırılma tepe -3 dBTP ve ortalama -20±2 dB, vokal tep |
| animasyon | **agir** | Ortak animasyon sabiti dosyası yok. 25 tween_property çağrısında 15 farklı süre ve 6 farklı trans/ease kombinasyonu var; 25 çağrının 14'ü (%56) hiç easing kullanmıyor (doğrusal). Aynı JEST üç ayrı yerde üç farklı süreyle | `scripts/main.gd:887,888,1038,1149 · game_shell.gd:209,210,779,780 · bibo_rig.gd:241-244 · ` | 25 tween · 15 benzersiz süre (hedef ≤5) · 6 trans/ease kombinasyonu · %56 easing'siz · 0 ortak sabit dosyası · | YAMA + KÜÇÜK YENİDEN YAPIM. `addons/umuty_engine/scripts/motion.gd` tek hareket dili: SURE_ANLIK=0.08, SURE_HIZLI=0.16, SURE_NORMAL=0.24, SURE_YAVAS=0 |
| animasyon | **agir** | Oyuncu, boss ve kalabalık ÜÇ AYRI animasyon teknolojisiyle hareket ediyor. Oyuncu: iskelet klip (Quaternius 24 klip) + prosedürel ikincil yay (anim_kit). Boss: iskelet klip (Kenney 27 klip), anim_kit YOK. Kalabalık: iske | `scripts/entities/player_controller.gd:89 _anim = ANIM_KIT.tak(_rig) — ANIM_KIT'in TEK çağr` | 3 animasyon teknolojisi / 3 varlık sınıfı; anim_kit 1/3 varlıkta; AnimationTree 0; harmanlanan geçiş 0; kalaba | YENİDEN YAPIM (figür katmanıyla birlikte). Tek rig ailesine inildikten sonra tek AnimationTree (StateMachine) + anim_kit herkeste. Yamayla boss'a anim |
| icerik | **agir** | Varlık havuzunun %93,5'i ölü. 881 glb'nin yalnız 57'si canlı yolda yükleniyor. vehicles/ (157), nature2/ (329), commercial2/ (41), props2/ (197), city/ (11) ve roads/'un 72'sinin 70'i hiç örneklenmiyor. props2/'nin 197 m | `grep ile canlı yol taraması (world_composer.gd + scene_composer.gd + human_rig.gd + main.g` | 824 ölü glb / 18,2 MB (bayt olarak %58,1) · 18 Kenney karakterinin 17'si ölü · 206 sesin ~159'u (%77) adı kodd | YAMA (silme) + KÜRATÖRLÜK KARARI. Önce ArenaBuilder/prop_families mi yoksa SceneComposer/MODEL_INFO mu yaşayacak kararı verilsin — İKİSİ birden yaşaya |
| icerik | **agir** | 80 arena ve 1.600 görev yazılmış ama ekranda YALNIZ 4 görsel/işitsel kimlik var; üstelik erişilebilir arena sayısı 10'da kilitli. Bölge ortamı, ambiyans ve müzik üçü de arena_index % 4 ile seçiliyor, yani arena 1, 5 ve 9 | `scripts/main.gd:130 'arena_index = clampi(..., 0, 9)' · main.gd:354 'DISTRICT_ENV[arena_in` | 80 arena → 10 erişilebilir → 4 görsel kimlik (20x daralma); 19 scene_blueprint tema / 4 ortam; 48 boss / 1 bos | YENİDEN YAPIM (veri değil, eşleme). bolgeler.json'daki 8 bölge DISTRICT_ENV'e birebir bağlansın ve her bölge kendi ışık+sis+gök+ambiyans+müzik+prop se |
| gorsel | **agir** | Stilize yüzey kapısı çalışma zamanı doğumlarını kaçırıyor. STYLIZE.apply_tree dünya kurulduktan sonra bir kez çalışıyor, sonra yalnız oyuncu/boss/tehlike ayrı kapıdan geçiyor. Ama ENKAZ ve JETON çalışma zamanında kendi S | `scripts/main.gd:111,191 apply_tree · main.gd:196,261,265 _stilize_et yalnız 3 çağrı (oyunc` | Çalışma zamanı mesh doğum yolu 3 adet (enkaz iri parça, enkaz ince saçılma, jeton); stilize kapısından geçen 0 | YAMA. Dönüşüm node_added sinyaline bağlansın (depo hafızasındaki 'unutulamaz kapı' deseni) — tek yer, bir daha kaçırılamaz. Çağrı başına kapı eklemek  |
| arayuz | **agir** | Tek bir Theme kaynağı yok; depoda .theme/.tres sayısı sıfır, project.godot'ta gui/theme ayarı yok, bunun yerine 71 adet theme_override çağrısı var. 26 farklı punto kullanılıyor; UiKit.PUNTO 7 basamaklı bir tip ölçeği tan | `find . -name '*.theme' -o -name '*.tres' (/.godot hariç) → 0 sonuç · grep theme_override/a` | 0 Theme kaynağı / 71 theme_override · 26 punto (hedef ≤7) · 6 köşe yarıçapı, 2'si token dışı · 7 panel yüzeyi, | YENİDEN YAPIM. Tek `umuty.theme` kaynağı: Label/Button/Panel varyantları tip adıyla tanımlansın, kod yalnız theme_type_variation atasın. 71 override'ı |
| gorsel | **agir** | BreakLab'in 8 malzemeye özel enkaz profili yazılmış ama canlı yolda yalnız 1'i çalışıyor. BreakLab.guess_material() (90 anahtar kelimelik sınıflandırıcı) HİÇ ÇAĞRILMIYOR; breakable_prop bunun yerine BL_MALZEME sözlüğüyle | `grep -rn 'guess_material' scripts → yalnız tanım (break_lab.gd:198), 0 çağrı · scripts/ent` | 8 enkaz profili yazılmış / 1'i erişilebilir (%12,5); guess_material 90 anahtar kelime, 0 çağrı; elma, pizza, s | YAMA. İki sınıflandırıcıdan biri silinsin (BreakLab.guess_material kalsın, SceneComposer._malzeme_tahmin gitsin), malzeme etiketi tek yerden okunsun v |
| gorsel | **agir** | Yayın temel karesi ölçüldü: sahne rakiplerden 6,3 kat daha koyu ve 14 kat daha az açık. Rakip ham oynanış kareleri ort. %8 koyu / %59 açık; bu karede %50,0 koyu / %4,2 açık. p95 parlaklık 0,679 — kare hiçbir yerde gerçek | `docs/qa/baselines/bibo-bash__main.png (1280x720) doğrudan PNG çözülerek ölçüldü, 3 piksel ` | koyu %50,0 (rakip %8, fark 6,3x) · açık %4,2 (rakip %59, fark 14x) · p95 parlaklık 0,679 (hedef ≥0,90) · doygu | YAMA (değer bandı) ama palet dosyasına BAĞLI. Ortam pozlaması ve zemin albedo'su yükseltilmeden kare açılmaz; ancak değer bandını tek tek yüzeyden aya |
| arayuz | **orta** | Aynı olay için İKİ ayrı sayı-pop uygulaması var ve İYİ OLANI ölü. score_pop.gd (81 satır; kademeli gecikme, ease-out kübik yükseliş, okunurluk için ölçülmüş pixel_size) hiçbir yerden çağrılmıyor; ekranda görünen breakabl | `grep -rn 'olustur(' scripts → yalnız scripts/ui/score_pop.gd:39 (tanım, çağrı yok) · scrip` | 2 uygulama / 1 olay; 5 parametrenin 5'i farklı; 81 satır ölü kod; dünya yazısı ile HUD yazısı 2 farklı yazı ti | YAMA. score_pop.gd canlı yola bağlansın, _sayi_pop silinsin, Label3D'ye _ui_font atansın. Aynı deseni (iyi sistem yazılmış, canlı yol baypas ediyor) d |

**En kötü üç:**

1. FİGÜR DİLİ ÜÇE BÖLÜNMÜŞ — Oyuncu Quaternius gerçekçi insan (1,971 br, 37 malzeme, 24 klip), boss Kenney Blocky kutu figür (2,700 br, 1 malzeme, 27 klip), kalabalığın tamamı iskeletsiz prosedürel ilkel; dördüncü rig (BiboRig, 411 satır) ölü. Kanıt: player_controller.gd:88, boss_actor.gd:40, npc_actor.gd:105, bibo_rig.gd:46. Oyuncunun gözünün en çok durduğu üç nesne üç ayrı oyundan gelmiş gibi duruyor; tek bir başka kusur bu kadar görünür değil.
2. TEK DOĞRULUK KAYNAĞI HİÇBİR EKSENDE YOK — depoda 0 .tres, 0 .theme, 0 default_bus_layout.tres, 0 AnimationTree. Karşılığında: 214 benzersiz renk / 31 dosya, 26 punto, 15 tween süresi, 6 köşe yarıçapı, 5 model birim sözleşmesi, 2 bus. Tutarsızlık rastgele değil yapısal: her yeni ekran kendi rengini, puntosunu ve süresini doğuruyor çünkü okuyacağı bir dosya yok.
3. İYİ YAZILMIŞ SİSTEMLER CANLI YOLDAN BAYPAS EDİLİYOR — dört doğrulanmış örnek: (1) 6 ses malzeme bankasının 5'i erişilemez, 28/28 model 'tahta' döndürüyor (scene_composer.gd:257); (2) 8 enkaz profilinin 7'si erişilemez, guess_material 0 çağrı (break_lab.gd:198); (3) 104 kostümün tint'i hiç uygulanmıyor çünkü main.gd:763 var olmayan 'BiboRig' düğümünü arıyor; (4) kademeli sayı-pop (score_pop.gd, 81 satır) ölü, kaba olanı çalışıyor. Her dördünün de yanında kusurun 'düzeltildiğini' söyleyen bir yorum var — yani denetim yorumlara güvenirse kusuru göremez.

## bibo-dash — karar: **agir_revizyon**

bibo-dash'in tutarsızlığı "kötü varlık" sorunu değil; TEK BİR KARENİN İÇİNDE DÖRT AYRI GÖLGELEME YOLU çalışıyor. Godot'ta ölçüldü (headless probe): kahramanın 142 malzemesinin 0'ı, 18 çevre modelinin 121 malzemesinin 1'i, engel varyantlarının 103 malzemesinin 51'i, toplanabilirlerin 10'unun 10'u stilize gölgelendiriciden geçiyor. Sahne genelinde kapsam 62/376 = %16,5. Sebep varlıkların kalitesi değil, İÇE AKTARMA VARSAYILANLARI: Quaternius dosyaları alphaMode=MASK ile geldiği için `stylize._stilize` onları saydam sayıp atlıyor (stylize.gd:170), Kenney Racing Kit dosyaları emission_energy=1.00 ile geldiği için yayılımlı sayılıp atlanıyor (stylize.gd:166). Aynı engel türünün (ör. "barrier") bir varyantı biyom ışığına tepki veriyor, diğeri kendi ışığını üretip geceyi yok sayıyor — 17 engel ailesinin 8'i bu şekilde karışık. Renk tarafında palet dosyası yok: 115 benzersiz hex'in 88'i (%77) kodda SADECE BİR KEZ geçiyor. Ses tarafında bus düzeni dosyası yok, iki ayrı yerde elle kuruluyor, 11 oynatıcının 10'una hiç volume_db yazılmıyor — karışım dosyaların ham seviyesi (RMS yayılımı 11,3 dB) ve oyunun EN SIK sesi olan çörek, bankadaki en sessiz dosya (-26,2 dB RMS, 0,100 s, MONO) ve arayüz tıklamasıyla AYNI dosya. Animasyonda ortak zamanlama sabiti yok: 7 tween, 9 farklı süre, 5 trans/ease bileşimi; aynı jest (panel açılışı) iki farklı tarifle yazılmış. Dünyada idle yok — 58 engel modeli ve 18 çevre modeli taşıma bandında duran ölü geometri. Ayrıca iki gerçek kusur doğrulandı: 7. ve 8. biyomda ambiyans dizisi taşıyor (Godot ile teyit edildi) ve `flap` hareketli 27 engel türünün ~%91'i hiç dalgalanmıyor.


**Varlık envanteri:** MODELLER — 642 glb/gltf, 103 MB, EN AZ 9 AYRI CC0 PAKETİNDEN:
· assets/models/obstacles/ 280 dosya, 7,9 MB — Kenney Graveyard Kit (91) + Survival Kit (80) + Racing Kit (112) karışık, tek klasörde;
· assets/models/pickups/ 200 dosya, 4,4 MB — Kenney Food Kit;
· assets/models/q_env/ 147 dosya, 21 MB — Quaternius Ultimate Textured Buildings;
· assets/models/humans/ 3 dosya, 55 MB — Quaternius Ultimate Modular Men (Humans_Master.glb 10,3 MB + UAL1_Standard.glb 7,6 MB + Superhero_Male gltf);
· assets/models/characters/ 6 dosya, 1,1 MB — Kenney Blocky Characters;
· assets/models/buildings/ 2 + nature/ 2 — Kenney City Suburban;
· assets/models/props/ 3 — Kenney Furniture Kit + Food Kit (donut);
· assets/models/market/ — BOŞ klasör.
ADLANDIRMA iki ayrı aileye bölünmüş: obstacles/ içinde 104 camelCase (Racing/City) + 142 kebab-case (Survival/Graveyard) + 34 diğer. Ham birim ölçeği de ayrışıyor: kebab ailesinin medyan en büyük boyutu 0,500 birim, camelCase ailesinin 1,000 birim, tek-kelime ailesinin 0,391 — 2,6× fark. Doku geleneği de ayrı: kebab ailesinin 28/28'inde gömülü colormap atlası var, camelCase ailesinin yalnız 4/17'sinde.
KULLANIM: 642 modelin 562'si (%87,5 · 34,75 MB) hiç yüklenmiyor. obstacles %79,3 ölü, pickups %99,0 ölü (200'den 2'si kullanılıyor), q_env %87,8 ölü (147'den 18'i), characters %100 ölü (CharacterRig çağrılmıyor), humans yedek paketleri %100 ölü (7,3 MB).
SES — 58 dosya, 8,3 MB, 5 AYRI KAYNAK: Kevin MacLeod CC-BY 3 parça (dash_theme/menu/fever, mp3, 48 kHz) · Kenney Impact Sounds 18 · Kenney Interface Sounds 8 · Kenney Music Jingles 8 · kendi prosedürel üretimimiz 21 (13 vox + 8 ambiyans, ogg, 44,1 kHz). 58 dosyanın 24'ü (%41) `_v1/_v2/_v3` perde türevi ve kodda HİÇ geçmiyor.
PAYLAŞILAN KAYNAK: .tres/.theme/.material/.res dosyası SIFIR. default_bus_layout.tres YOK. Palet dosyası depoda hiç yok (`find -name '*palet*'` yalnız ekran görüntüsü buluyor).


**Gerekçe:** KÖKTEN YENİDEN DEĞİL, çünkü ölçülen her kök kusur ÜRETİM HATTINDA, oyunun kendisinde değil. Oyun mantığı sağlam ve pahalı: 227 davranış türü + 630 desen + 8 biyom + 24 karakter + 24 binek + 12 güç veride duruyor ve motor bunları doğru okuyor; dönüşümlü engel seçimi (main.gd:610-646) 'bazı türler hiç çıkmıyor' sınıfını zaten çözmüş; stilize kapısı node_added'e bağlanmış (main.gd:793-829) ve doğru çalışıyor; UiKit 732 satırlık gerçek bir tasarım sistemi. Bunları atmak, çalışan şeyi atmak olur.

YAMA DA YETMEZ, çünkü bulguların dördü tek tek satır düzeltmesiyle kapanmıyor, bir GEÇİŞ gerektiriyor: (1) 376 malzemenin 314'ü içe aktarma varsayılanı yüzünden sanat yönünün dışında — bu bir .import normalleştirme hattı + depo genelinde --import yeniden çalıştırma demek (bayat içe aktarma tuzağı: kaynağı değiştirmek yetmiyor); (2) 88 tek kullanımlık renk, bir palet dosyası YAZMAK ve 222 çağrıyı role bağlamak demek; (3) 11 oynatıcının 10'una seviye vermek, bir bus düzeni kaynağı + ses-anlam eşleme dosyası yazmak demek; (4) 9 tween süresi ve 13 punto, UiKit'e zamanlama/tipografi belirteci eklemek demek. Depoda bu dört dosyanın HİÇBİRİ yok (docs/BUTUNLUK_KARAR_DOSYALARI teşhisiyle birebir örtüşüyor).

Ağır revizyonun sırası ve beklenen etkisi, ölçülen sayılarla:
1. İçe aktarma normalleştirmesi (MASK→OPAQUE, emission→0) → stilize kapsamı %16,5 → ~%100. TEK BAŞINA en büyük kazanç; 'her biri bağımsız' hissinin yarısı burada kapanır.
2. palet.gd + UiKit.SURE/EGRI + ses_eslemesi.gd → 88 tek kullanımlık renk → ~16 rol, 9 tween süresi → 4, 13 punto → 7, 10 seviyesiz oynatıcı → 0.
3. default_bus_layout.tres + ducking + limiter → RMS yayılımı 11,3 dB → hedef ±2 dB.
4. Varlık küratörlüğü: 642 modelden 562'si (%87,5 · 34,75 MB) zaten ölü. Tek paket ailesine (Kenney kebab ailesi, 142 dosya, 28/28 tutarlı doku atlası) indirilip ~120 modele çıkılsın — hem APK küçülür hem aile içi yüzey karışıklığı (17 ailenin 8'i) biter.
5. İki küçük gerçek kusur: main.gd:1690 ambiyans dizisi (2 eleman), _fit_model birleşik AABB (7 satır), 'Sheet'/'Steam' isimle arama yerine işaretçi düğüm.
6. Ölü kod ve varlık silme: BiboRig+CharacterRig 436 satır, 8,4 MB yedek insan paketi, 24 kullanılmayan ses türevi.

main.gd'nin 3436 satırı yeniden yazılmıyor; değişen şey o satırların NEREDEN renk/süre/seviye okuduğu. Bu yüzden karar: ağır revizyon.


| eksen | şiddet | bulgu | kanıt | ölçüm | çözüm |
|---|---|---|---|---|---|
| gorsel | **kokten** | Tek karede dört ayrı gölgeleme yolu çalışıyor. Kahraman ve bütün çevre, Godot'un varsayılan StandardMaterial3D yolundan; toplanabilirler ve engellerin yarısı özel stilize gölgelendiriciden ışıklanıyor. Sebep varlık kalit | `godot --headless --script stil_probe.gd çıktısı: 'KAHRAMAN Humans_Master.glb malzeme=142 /` | Sahne geneli stilize kapsamı 62/376 malzeme = %16,5. Kahraman 0/142 (%0). Çevre 1/121 (%0,8). Engel varyantlar | YAMA (ama tek yerden). Üç satırlık bir içe aktarma normalleştirme geçişi: (1) tools/assets içinde bir post-import betiği ya da .import `_subresources` |
| gorsel | **kokten** | Palet dosyası yok; renk her çağrı yerinde yeniden icat ediliyor. Kodda 222 Color() çağrısı, 150 benzersiz literal, 115 benzersiz hex var ve bunların 88'i (%77) depoda SADECE BİR KEZ geçiyor. 71 ayrı StandardMaterial3D.ne | `grep -roh 'Color(' --include='*.gd' scripts/ / wc -l → 222. grep -roh '"#[0-9A-Fa-f]\{6,8\` | 115 benzersiz hex, 88'i tek kullanımlık (%77). 71 bağımsız malzeme tanımı. 0 paylaşılan kaynak dosyası. main.g | YAMA + yeni dosya. Tek bir `palet.gd` (ya da .tres) sabit dosyası: ~16 rol rengi (zemin, gökyüzü, kahraman, engel-tehlike, engel-güvenli, ödül, HUD-ze |
| gorsel | **agir** | Model ölçeği üç ayrı birim geleneğinden geliyor ve `_fit_model` bunu SADECE İLK MESH'İN AABB'siyle düzeltiyor. Çok parçalı modellerde ilk parça tüm nesneyi temsil etmiyor, dolayısıyla nesne vaat edilen kutudan taşıyor. Ü | `scripts/main.gd:3177-3188 `_fit_model` → `var mi := _first_mesh(inst)` yalnız ilk MeshInst` | Ham birim medyanı: kebab ailesi 0,500 · camelCase ailesi 1,000 · tek-kelime 0,391 (2,6× yayılım, ham aralık 0, | YAMA. (1) `_fit_model` içinde `_first_mesh` yerine tüm alt ağacın birleşik AABB'si hesaplansın (7 satır). (2) 1,8× / 1,45× gerinmeler tekdüze ölçek +  |
| gorsel | **agir** | Aynı engel türünün varyantları iki farklı yüzey diliyle çiziliyor: 17 engel ailesinin 8'i hem stilize gölgelendiriciden geçen hem de kendi ışığını üreten (emission=1.00) modeller barındırıyor. Oyuncu 'barrier' gördüğünde | `godot --headless stil_probe3.gd çıktısı: '58 varyant — malzeme=103 stilize=51 (49.5%) yayi` | 17 ailenin 8'i (%47) karışık yüzey dili barındırıyor. 66 varyant örneğinin 22'si (%33) stilize dışı. Her engel | YAMA (birinci bulgunun içe aktarma düzeltmesiyle 51 yayılımlı malzeme otomatik kapanır) + KÜRATÖRLÜK KARARI: kod_payi 0.18 → 0.0 yapılsın, kod ilkelle |
| ses | **agir** | Karışım dosyaların ham seviyesine bırakılmış. 11 AudioStreamPlayer'ın 10'una hiç volume_db yazılmıyor; yalnız müzik (-12), vox (-6) ve ambiyans (-14) seviyelendirilmiş. Sonuç: oyunun EN SIK duyulan sesi olan çörek toplam | `scripts/main.gd:3220-3230 ses bankası kurulumu — `for p in banks: var pl := AudioStreamPla` | 10/11 oynatıcıda seviye yok. SFX RMS yayılımı 11,3 dB (-14,9 → -26,2). Çörek (-26,2 dB) zıplamadan (-15,7 dB)  | YAMA. Banka dizisine her giriş için hedef dB ekle ({yol, db}) ve kurulumda uygula — 10 satır. Hedef: tüm SFX -16 ±1 dB RMS'e normalize, çörek -14 (en  |
| ses | **agir** | Arayüz tıklaması ile çörek toplama AYNI SES DOSYASINA bağlı; ayrıca zıplama, kayma ve hasar üçü de aynı Kenney 'impactSoft_medium' üçlüsünden geliyor — yani oyunun beş farklı olayı iki timbre ailesiyle anlatılıyor. Ses-a | `scripts/main.gd:3259-3261 `const SES_ADI := { "ui_click": 0, "coin": 0, ... }` — ikisi de ` | 5 olay (arayüz, çörek, zıplama, kayma, hasar) 2 timbre ailesinden. 2/58 dosya mono, 56 stereo. click_002.ogg 1 | YAMA + küçük üretim. SES_ADI'da coin'e kendi dosyası verilsin; zıplama bir yay/hava sesi, kayma bir sürtünme sesi olsun (Kenney Impact yerine kendi pr |
| ses | **agir** | Bus mimarisi kaynak dosyası değil; iki ayrı yerde ÇALIŞMA ZAMANINDA elle kuruluyor ve yalnız iki bus var. Arayüz tıklaması, Bibo vokalleri, ambiyans döngüsü ve çarpışma darbeleri hepsi tek 'SFX' bus'ına gidiyor; hiçbir A | `find -name '*bus_layout*' → SIFIR (depo genelinde hiçbir oyunda yok). Çift kurulum: script` | 2 bus (Music, SFX), 0 bus efekti, 0 bus düzeni kaynağı, 2 çift kurulum noktası. 4 ses sınıfı (UI/vox/ambiyans/ | YAMA. default_bus_layout.tres yazılsın: Master ← Music, SFX, UI, Ambience, Voice. Müzik, vox çaldığında -4 dB ducking; SFX bus'ına limiter. İki elle k |
| ses | **agir** | 7. ve 8. biyomda ambiyans değiştirici ÇALIŞMA ZAMANI HATASI veriyor: altı elemanlı dizi, en fazla 7 olabilen indeksle okunuyor. 2700 m sonrası ambiyans hiç değişmiyor ve her biyom geçişinde hata basılıyor. | `scripts/main.gd:1690 `_amb_set(["amb_city","amb_city","amb_crickets","amb_rain","amb_dawn"` | 8 biyom, 6 ambiyans girdisi. 2/8 biyom (%25) hatalı — 2700 m ve 3150 m'de. Oyunun tam da en yeni iki bölgesi ( | YAMA — iki eleman eklenecek (tünel için amb_wind, otoyol için amb_city ya da amb_crowd); zaten kullanılmayan üç ambiyans dosyası tam buraya oturuyor.  |
| animasyon | **agir** | Ortak zamanlama sabiti yok. 7 create_tween noktasında 13 tween_property çağrısı, 9 farklı süre ve 5 farklı trans/ease bileşimi var. AYNI JEST iki farklı tarifle yazılmış: panel açılışı game_shell'de 0,22 s + başlangıç öl | `Süreler: bibo_rig.gd:224 (0,07) · bibo_rig.gd:226 (0,12) · menus_dash.gd:499 ve game_shell` | 7 tween, 13 tween_property, 9 benzersiz süre, 5 trans/ease bileşimi, 3 farklı pop-in başlangıç ölçeği. 0 payla | YAMA + yeni dosya. UiKit'e `SURE := {"pop":0.22, "fade":0.14, "vurgu":0.18, "nefes":1.4}` ve `EGRI := {...}` eklensin, 13 çağrı oraya bağlansın. İki m |
| animasyon | **agir** | Dünyada idle yok: 58 engel modeli ve 18 çevre modeli (binalar, ağaçlar, kayalar, arabalar) tamamen hareketsiz geometri. İskelet animasyonu yalnız kahramanda var. Dahası, iki hareket türü (`flap`, `steam`) GLB modelli eng | `scripts/main.gd:2050 `var sheet := node.get_node_or_null("Sheet") as Node3D; if sheet:` ve` | 76 kod çizimi ilkel mesh'e karşı 5 GLB yükleme noktası. 0 AnimationTree. İskelet animasyonu 1 varlıkta (kahram | KISMİ YENİDEN YAPIM. 'Sheet'/'Steam' gibi isimle arama kırılgan — hareket sözleşmesi modelden bağımsız olmalı: `_fit_model` her engele bir `_hareketli |
| icerik | **agir** | Davranış kataloğu zengin, görsel katalog değil: 227 engel türü ve 630 desen var ama bunlar yalnız 58 silüete ve 12 görsel aileye iniyor. Oyuncu ~5 dakikalık toplam koşuda oyunun BÜTÜN farklı sanatını görmüş oluyor; sonra | `data/content/engeller.json: 227 engel, 8 bölge; aile dağılımı birds 32, laundry 29, crate ` | 227 davranış türü → 58 görsel (%26 görsel ayırt edilebilirlik). 630 desen, 8 biyom, 24 karakter, 24 binek, 12  | KÜRATÖRLÜK KARARI (yama değil, yeniden yapım da değil). Sorun 'az içerik' değil, GÖRSEL AYIRT EDİLEBİLİRLİĞİN davranış çeşitliliğinin dörtte biri olma |
| ses | **orta** | Ses kütüphanesinin %41'i erişilemez. 24 perde türevi (_v1/_v2/_v3) hiç referans edilmiyor; 13 Bibo vokalinin 7'si (zıplama 3, üzgün 2, meraklı 2) hiç çalınmıyor — zıplama oyunun en sık hamlesi olmasına rağmen karakter zı | `Dosya adı taraması: 58 ses dosyasının 24'ü (_v1/_v2/_v3) kodda geçmiyor. grep -rn '_vox_pl` | 24/58 dosya (%41) hiç yüklenmiyor. 7/13 vokal (%54) hiç çalmıyor. 3/8 ambiyans (%38) erişilemez. 8 ambiyans do | YAMA. _vox_play("jump") zıplama yoluna, ("sad") oyun sonuna, ("curious") menü boşta kalmasına bağlansın (3 satır). Perde türevleri ya rastgele seçiciy |
| animasyon | **orta** | Üç karakter animasyon sistemi yan yana duruyor, ikisi ölü. BiboRig (394 satır, 6 mesh, ezilme/gerilme durum makinesi) tek bir sabitle kapatılmış; CharacterRig (42 satır) ve onun 6 Kenney Blocky karakteri hiçbir yerden ça | `scripts/entities/player_runner.gd:53 `const USE_HUMAN := true`, :243 `_rig = HUMAN_RIG.att` | 3 rig sistemi, 1 aktif. Ölü rig kodu 394 + 42 = 436 satır. Ölü karakter varlığı 6 dosya / 1,1 MB. Ayrıca human | YAMA (silme). Karar verilip biri seçilsin: ya BiboRig maskot kimliği olarak geri gelsin ya da 436 satır + 8,4 MB silinsin. İki rig'i 'yedekte duruyor' |
| arayuz | **orta** | Theme kaynağı yok; yüzeylerin %36'sı tasarım belirtecini atlıyor. 28 yüzey oluşturma noktasının 10'u UiKit'in yarıçap merdivenine hiç uğramıyor (7 ham ColorRect — köşesiz, kenarsız; 3 ham StyleBoxFlat). Beş farklı panel  | `find -name '*.tres' -o -name '*.theme' → SIFIR. grep 'Theme.new()/theme = ' scripts/ → SIF` | 0 Theme kaynağı. 28 yüzey noktası, 12'si UiKit'ten (%43), 10'u tamamen dışında (%36). 5 farklı panel alfası. 3 | YAMA. 7 ColorRect → UiKit.panel_style'lı Panel; 3 ham StyleBoxFlat → UiKit.ince_style; 5 alfa → UiKit'teki perde merdivenine (0,72 / 0,75 / 0,88) indi |
| arayuz | **orta** | İki paralel menü sistemi aynı anda yaşıyor ve her birinin kendi `_label` yardımcısı, kendi panel tarifi, kendi başlık boyutu var. Punto merdiveni tanımlı ama 13 farklı punto kullanılıyor ve bunların 9'u merdivende yok. | `scripts/main.gd:907-909 ikisini birden kuruyor: `_menus = MenusDash.new()` ve `_shell = Ga` | 2 menü sistemi (591 + 1027 satır), 3 _label yardımcısı. 13 benzersiz punto, 9'u merdiven dışı (16, 19, 24, 40, | YAMA. Bir menü sistemi seçilsin (game_shell daha eksiksiz: ayarlar, künye, çeviri anahtarları, menü müziği), menus_dash yalnız mağaza/sonuç/duraklatma |

**En kötü üç:**

1. GÖLGELEME YOLU PARÇALANMASI — Sahnedeki 376 malzemenin yalnız 62'si (%16,5) stilize gölgelendiriciden geçiyor. Kahraman 0/142, çevre 1/121. Yani oyuncunun ekranın ortasında sürekli baktığı iki şey (koşan karakter ve etrafındaki şehir) oyunun sanat yönünün TAMAMEN DIŞINDA kalıyor; yalnız çörekler ve engellerin yarısı stilize. Sahibin 'her biri bağımsız' teşhisinin ölçülebilir karşılığı tam olarak budur ve sebebi varlık kalitesi değil, iki içe aktarma varsayılanı: Quaternius'ta alphaMode=MASK, Kenney Racing Kit'te emission_energy=1.00. Kanıt: godot --headless stil_probe.gd; kural stylize.gd:166 ve :170.
2. PALET YOKLUĞU — 115 benzersiz hex rengin 88'i (%77) kodda sadece bir kez geçiyor; 71 bağımsız StandardMaterial3D tanımı var; depoda tek bir .tres/.theme/palet dosyası yok. Renk kararı 222 ayrı çağrı yerinde yeniden veriliyor, dolayısıyla hiçbir iki yüzey aynı sözlükten konuşmuyor. main.gd 3436 satır ve 125 Color() barındırıyor ama UiKit'i sıfır kez çağırıyor — yani tasarım sistemi yazılmış, oyunun ana dosyası imzalamamış.
3. KARIŞIM KARARSIZLIĞI — Ses karışımı dosyaların ham seviyesine bırakılmış: 11 oynatıcının 10'una volume_db hiç yazılmıyor, bus düzeni kaynağı yok (iki ayrı yerde elle kuruluyor), tek bir AudioEffect yok. Ölçülen SFX RMS yayılımı 11,3 dB ve oyunun EN SIK sesi (çörek, -26,2 dB, 0,100 s, MONO) bankadaki en sessiz dosya — üstelik arayüz tıklamasıyla AYNI dosya (SES_ADI'da ui_click ve coin ikisi de indeks 0). Zıplama, kayma ve hasar da tek bir Kenney üçlüsünden geliyor. Beş farklı olay iki timbre ile anlatılıyor.

## bibo-market — karar: **agir_revizyon**

bibo-market'te sorun tek tek varlığın kalitesi değil, aralarında HİÇBİR paylaşılan kaynak olmaması: depoda 0 adet .tres/.theme dosyası var (palet yok, tema yok, ses bus düzeni yok, animasyon sabiti yok). Her karar kodda tek tek, kendi yerel ölçütüyle alınmış; ölçütlerin her biri yerel olarak doğru, toplamı tutarsız. En ağır bulgu ölçülerek kanıtlandı: 202 ürün modelinin 194'ü (%96) DOKUSUZ — assets/models/food2/ ve assets/models/festive/ klasörlerinde GLB'lerin URI ile aradığı Textures/colormap.png dosyası hiç yok, bu yüzden 24 zincirin 21'i tamamen gri bloblar olarak çiziliyor (ton 0°, doygunluk 0.00, kademe 0→9 arası parlaklık farkı yalnız %7,8). Oyun alanı 200,9° soğuk mavi, dükkân 21,6° sıcak amber, menü düğmeleri 252,4° mor — tek karede üç ayrı renk ailesi. Ses tarafında aynı eylem (birleştirme) zincire göre 14,0 dB farkla çalıyor ve 86 ses dosyası (1,6 MB) hiç referans edilmiyor. Animasyon tarafında belgelenmiş "nefes alma" sistemi hiç çalışmıyor: AnimKit rig'leri _anims dizisine ekleniyor ama guncelle() hiçbir zaman çağrılmıyor. 33 test dosyasının HİÇBİRİ albedo_texture denetlemiyor — bu yüzden %96'lık doku kaybı tüm kapıları yeşil geçti.


**Varlık envanteri:** ALTI AYRI 3B STİL AİLESİ, İKİ SATICI + PROSEDÜREL (343 glb, 43 MB):
1) Kenney Food Kit — assets/models/food/ (8 glb, 13–115 KB, DOKULU: Textures/colormap.png mevcut)
2) Kenney Food Kit (genişletme) — assets/models/food2/ (200 glb, 3–115 KB, DOKUSUZ: Textures/ klasörü YOK)
3) Kenney Holiday Kit — assets/models/festive/ (99 glb, 2,6–93 KB, DOKUSUZ: Textures/ klasörü YOK)
4) Kenney Blocky Characters — assets/models/characters/ (7 glb, hepsi ~113,6 KB, DOKULU — ama ÖLÜ KOD, bkz. USE_HUMAN)
5) Quaternius Ultimate Modular Men — assets/models/humans/Humans_Master.glb (1 dosya, 10.316.704 bayt = ortanca eşyanın 874 katı)
6) Quaternius Ultimate House Interior Pack - June 2020 — assets/models/interior/ (28 glb, DOKU YOK, düz renk malzeme, PascalCase_adlandırma; LİSANS KAYDINDA HİÇ YOK)
+ Prosedürel geometri: BiboRig (394 satır), _make_flower / _make_craft / _make_feast, ProcTex.wood/granit

BEŞ AYRI SES KAYNAK AİLESİ (275 dosya, 2 besteci):
1) Kenney Impact Sounds — assets/audio/impact/ (130 dosya, 1,7 MB; sesler.json üzerinden 120'si kullanılıyor)
2) Kenney Interface Sounds — assets/audio/ui/ (24 dosya; kodda 6'sı adlandırılmış)
3) Kenney Music Jingles — assets/audio/jingles/ (4) + assets/audio/jingles2/ (86 dosya, 1,6 MB — SIFIR REFERANS)
4) Kevin MacLeod CC-BY — market_menu/sunday/theme/manav .mp3 (4 dosya, 97,5–363,8 s)
5) Umuty prosedürel — assets/audio/proc/ (21 vox+ambiyans) + 6 adet market_*.ogg müzik döngüsü (16,6–51,7 s)

YAZI TİPİ: Baloo2[wght].ttf (arayüz) + UmutySymbols.ttf (ikon yedeği). Kayıtta yazan Bangers-Regular.ttf diskte YOK.

KAYIT DEFTERİ GERÇEKLE UYUŞMUYOR: assets/LICENSES/README.md başlığı "Asset License Register — Bibo Bash" (yanlış oyun). Kayıttaki 10 yol diskte yok (models/buildings, models/props, models/env, models/commercial, models/nature, models/market, textures/ground, textures/sky, audio/sfx, fonts/bangers); diskteki interior/ ve jingles2/ kayıtta hiç geçmiyor.


**Gerekçe:** KÖKTEN YENİDEN DEĞİL: oyunun omurgası sağlam ve ölçülebilir biçimde iyi yapılmış. İçerik koda değil veriye taşınmış (240 ürün / 24 zincir / 8 bölge / 40 jeneratör / 160 hikâye sahnesi JSON'da, 5 dile çevrilmiş, 33 regresyon testi var). Ekonomi üç para birimiyle kurulu ve her birinin kaynağı/gideri tanımlı. Müzik seviye hizalaması gerçekten iyi (10 parça 0,7 LU içinde). Birleştirme mantığı, enerji dengesi ve jeneratör ritmi 20.000 oturumluk benzetimle ayarlanmış. Bunları atmak ölçülen değeri çöpe atmak olur.

YAMA YETMEZ: 16 bulgunun 3'ü kökten, 9'u ağır. Ama asıl mesele sayıda değil YAPIDA: depoda 0 adet paylaşılan kaynak dosyası var (.tres/.theme = 0, default_bus_layout.tres yok, palet dosyası yok, animasyon sabiti yok). Bu yüzden her karar — tahtanın rengi, panelin tonu, eşyanın değeri, sesin seviyesi, tween'in süresi — kendi yerel ölçütüyle ayrı ayrı alınmış. Kodda bunun kanıtı bol: 97 benzersiz hex (66'sı tek kullanımlık), 49 theme_override + 0 Theme, 12 benzersiz tween süresi, 2 ses bus'ında 4 ses rolü, 2 rakip yazı puntosu merdiveni. 16 bulguyu tek tek yamalamak bir sonraki turda aynı dağılmayı üretir, çünkü dağılmaya izin veren boşluk kapanmamış olur.

AĞIR REVİZYONUN KAPSAMI (sunum katmanı yeniden kurulur, oyun katmanına dokunulmaz):
1. `assets/palet.tres` — değer bandı × ton penceresi tek kaynak; main.gd'deki 121 Color() çağrısı oradan okur; çıplak hex'i reddeden lint kapısı.
2. `assets/market.theme` — Main.tscn kökünde; 49 theme_override silinir; UiKit yalnız accent'e bağlı dinamik parçayı üretir.
3. `default_bus_layout.tres` — Master → Music/Ambience/SFX/UI/Voice; game_shell.gd:69-83'teki çalışma anı bus yaratma yolu kaldırılır; sesler.json'a zincir başına `db` alanı (şu an 14,0 dB fark var).
4. Varlık hattı: 2 × colormap.png kopyalanır + `godot --import` (hafıza notu 'bayat içe aktarma'), interior/ lisans defterine işlenir, jingles2/ ya bağlanır ya silinir, ölü rig'ler ve 7 karakter GLB'si çıkarılır.
5. `_fit_model` birleşik AABB'ye geçer (6 satır, _all_meshes zaten var), 39 model doğru boyuta oturur.
6. AnimKit `tak()` Node döndürür ve kendi _process'inde çalışır — çağrıyı unutmak imkânsız hâle gelir; aynı desen bibo-tumble'da da düzeltilir.
7. Stilize/band çatışması çözülür: değer bandı shader uniform'una taşınır, %52,8'lik no_stylize muafiyeti kalkar, tek aydınlatma modeli kalır.
8. Dört yeni kapı: ürün dokusu, ürün dünya boyutu, kare başına ton kovası sayısı, mağaza karesi tekrarı.

Bu paket sanat varlıklarını değiştirmiyor, aralarındaki SÖZLEŞMEYİ kuruyor — sahibin teşhisi ('her biri bağımsız') tam olarak o sözleşmenin yokluğunu tarif ediyor.


| eksen | şiddet | bulgu | kanıt | ölçüm | çözüm |
|---|---|---|---|---|---|
| gorsel | **kokten** | Ürün modellerinin %96'sı DOKUSUZ çiziliyor: food2/ ve festive/ klasörlerindeki 299 GLB, gömülü olmayan `Textures/colormap.png` URI'sini arıyor ama o klasörlerde Textures/ dizini hiç yok. Godot sessizce dokusuz içe aktarı | `ls: `assets/models/food2/Textures` YOK, `assets/models/festive/Textures` YOK, `assets/mode` | 194/202 ürün modeli dokusuz = %96,0. 21/24 zincirde (%87,5) tek bir dokulu model yok. Kademe 0→9 renk aralığı  | Dosya kopyalama kısmı yama (2 × colormap.png + godot --import). Ama ASIL ÇÖZÜM YENİDEN YAPIM: hiçbir kapı bunu yakalamadığı için varlık hattının kendi |
| gorsel | **kokten** | Tek karede üç ayrı renk ailesi: oyun alanı soğuk mavi, dükkân/karakterler sıcak amber, menü düğmeleri mor. Tahtanın soğuk tonu (#3F5A63) bilerek seçilmiş ve gerekçesi main.gd:1200-1210'da yazılı — 'eşyaların tonu ~20–40° | `games/bibo-market/store/screenshots/tr/01-tezgah.png üzerinde piksel ölçümü: TAHTA ort RGB` | Tek karede 3 ton ailesi, aralarında 179° (amber↔mavi) ve 231° (amber↔mor) fark. Canlı sahne ölçümü (headless,  | Yeniden yapım. Yama olmaz çünkü tahtanın rengi bir ÖLÇÜM ZİNCİRİNİN sonucu; tek bir hex değiştirmek figür-zemin kapısını kırar. Tek bir `palet.tres` k |
| animasyon | **kokten** | Belgelenmiş 'nefes alma / ikincil hareket' sistemi HİÇ ÇALIŞMIYOR. main.gd:1376 `_canlandir()` her dükkâncı ve müşteri için AnimKit rig'i yaratıp anten/kol düğümlerini kaydediyor ve `_anims` dizisine ekliyor — ama `_anim | ``grep -n '_anims\b' scripts/main.gd` → yalnız iki satır: 1150 (`var _anims: Array = []`) v` | Çağrılması gereken 1 metod, 0 çağrı. Etkilenen figür sayısı: 1 dükkâncı + sıradaki tüm müşteriler (main.gd:365 | Yama (tek satır: _physics_process içinde `for e in _anims: e.a.guncelle(delta)`) AMA sınıfı yeniden yapım gerektiriyor: hafıza notundaki 'sessiz yol k |
| gorsel | **agir** | `_fit_model()` modelin yalnızca İLK mesh'inin AABB'sini ölçüp tüm modeli ona göre ölçekliyor. Çok parçalı modellerde (pizza 8 mesh, karpuz 8, burger 6, pasta 6) ölçek referansı yanlış seçiliyor ve eşya hedef kutusunun ka | `scripts/main.gd:4053-4065 `_fit_model()` — `var mi := _first_mesh(inst)` ... `var s: float` | 202 ürün modelinin 39'u (%19,3) çok mesh'li ve yanlış ölçekleniyor. En kötüler: Pasta (cake.glb) 2,60×, Doğum  | Yama yeter: `_fit_model` içinde `_all_meshes()` ile birleşik AABB hesapla (fonksiyon main.gd:1992'de ZATEN VAR, _hero_pass kullanıyor). 6 satırlık değ |
| gorsel | **agir** | Stilize gölgelendirici sahnenin yalnızca beşte birini kapsıyor; geri kalan düz StandardMaterial3D ile çiziliyor. Yani aynı karede İKİ AYRI aydınlatma modeli var: toon (üç basamaklı kuantalama) ve Lambert. `no_stylize` mu | `Godot headless, Main.tscn 20 kare çalıştırıldı: "SAHNE: MeshInstance3D=379  no_stylize MUA` | 150/769 malzeme ShaderMaterial = %19,5 stilize kapsama. 200/379 mesh (%52,8) açıkça muaf. 25/769 malzemede (%3 | Yeniden yapım. Mevcut kurgu çelişkili: değer bandı (StandardMaterial3D üzerinde çalışır) ile toon shader birbirini iptal ediyor, çözüm olarak yarısı m |
| gorsel | **agir** | Paylaşılan hiçbir görsel kaynak dosyası yok: depoda 0 adet .tres/.theme/.res. Renk, 97 ayrı hex olarak koda gömülü ve 66'sı yalnız BİR kez kullanılıyor — yani bir palet değil, 97 ayrı tekil karar. Tek 'palet' sayılabilec | ``find . \( -name '*.tres' -o -name '*.theme' \) -not -path './.godot/*' / wc -l` → 0. `gre` | 0 paylaşılan kaynak dosyası. 97 benzersiz hex, bunların 66'sı (%68) tek kullanımlık. 197 Color() çağrısı, 121' | Yeniden yapım. Tek tek hex'leri değiştirmek bir sonraki turda yine dağılır. `assets/palet.tres` (Resource alt sınıfı) oluşturulup main.gd'deki 121 Col |
| gorsel | **agir** | Lisans kayıt defteri yanlış oyunun defteri ve gerçekle uyuşmuyor. Başlık 'Bibo Bash'; kayıtta listelenen 10 varlık yolu bibo-market diskinde hiç yok; buna karşılık diskte duran ve oyunda KULLANILAN Quaternius House Inter | `assets/LICENSES/README.md:1 "# Asset License Register — Bibo Bash". Yok olan kayıtlı yolla` | Kayıttaki 22 satırın 10'unun yolu diskte yok (%45 ölü kayıt). Diskteki 6 model ailesinden 1'i (interior, 28 mo | Yama + otomasyon. Defteri elle düzeltmek yetmez; `tools/assets/` altında disk↔defter çapraz denetimi yapan bir kapı gerekli (her glb/ogg bir kayıt sat |
| ses | **agir** | Aynı eylemin (birleştirme) sesi zincire göre 14,0 dB farkla çalıyor. sesler.json yalnız {zincir, aile, dosyalar} alanlarını taşıyor; kazanç/volume alanı YOK. Çalma yolunda da yalnız pitch_scale ayarlanıyor, volume_db hiç | `data/content/sesler.json alanları: ['aile','dosyalar','zincir'] — kazanç alanı yok. script` | En sessiz zincir (1, ÇİÇEK) ile en yüksek zincir (0, GIDA) arası 14,0 dB — kabaca 5 kat algılanan ses farkı. V | Yama yeter ama veri şemasına dokunur: sesler.json'a zincir başına `db` alanı eklenip hedef −18 dB'ye hizalanmalı (ya da dosyalar ffmpeg loudnorm ile ç |
| ses | **agir** | Karma hiyerarşisi yok. default_bus_layout.tres dosyası yok, project.godot'ta [audio] bölümü yok; bus'lar çalışma anında game_shell.gd içinde kodla yaratılıyor ve yalnız İKİ tane: Music ve SFX. Ambiyans döngüsü, Bibo voka | ``find . -name 'default_bus_layout*'` → boş. `grep -A5 '\[audio\]' project.godot` → bölüm y` | 2 bus, 4 farklı ses rolü. 13 AudioStreamPlayer örneği (AudioStreamPlayer2D/3D = 0, yani konumsal ses hiç yok). | Yeniden yapım. `default_bus_layout.tres` oluşturulup Master → Music / Ambience / SFX / UI / Voice hiyerarşisi kurulmalı, SFX üzerine Music'i kısan bir |
| animasyon | **agir** | Tek bir oyunda ÜÇ ayrı karakter rig sistemi var ve ikisi ölü kod. `const USE_HUMAN := true` (main.gd:1148) sabiti BiboRig (prosedürel maskot, 394 satır) ve CharacterRig (Kenney Blocky, 42 satır) yollarını tamamen kapatıy | `scripts/main.gd:1148 `const USE_HUMAN := true`. main.gd:1365-1366 `var krig: Node3D = (HUM` | 3 rig sistemi, 2'si ölü = 436 satır erişilemez kod (bibo_rig.gd 394 + character_rig.gd 42). 1,2 MB erişilemez  | Yama yeter: USE_HUMAN dalı ve ölü rig'ler silinmeli, kullanılmayan 7 karakter GLB'si çıkarılmalı. Ama dikkat — BiboRig silinirse Bibo maskotu da gider |
| arayuz | **agir** | Tema kaynağı hiç yok; arayüz 49 ayrı theme_override çağrısıyla kuruluyor. Paylaşılan UiKit kısmen kullanılıyor (5 apply_button, 5 panel_style/apply_panel) ama onun yanında 7 adet elle yazılmış StyleBoxFlat var. Sonuç pan | ``find . \( -name '*.tres' -o -name '*.theme' \) -not -path './.godot/*'` → 0. `grep -rho '` | 0 Theme kaynağı, 49 theme_override, 7 elle StyleBox, 10 UiKit çağrısı (yani stillerin %41'i paylaşılan katmanı | Yeniden yapım. UiKit'in kendi dosya başındaki yorumu (ui_kit.gd:36-60) bu teşhisi ZATEN koymuş ('13 reçete · 10 ayrı köşe yarıçapı') ve biçim katmanın |
| icerik | **agir** | İçerik hacmi büyük ama görsel karşılığı yok ve sonuna ulaşmak gerçekçi değil. 240 ürün / 24 zincir / 8 bölge / 40 jeneratör / 160 hikâye sahnesi (422 diyalog satırı) / 12 görev var. Ancak 38 ürünün (%15,8) hiç modeli yok | `data/content/urunler.json: 240 kayıt, 202'sinde `model` alanı, 38'inde yok. Modelsiz zinci` | 240 ürün, 24 zincir × 10 kademe; 38 modelsiz (%15,8); 202 modelli ama 194'ü dokusuz. Son bölge (Kış Şenliği) g | Yama yeter (içerik kendisi sağlam ve veriye taşınmış — bu iyi yapılmış). Asıl iş görsel: 38 modelsiz ürüne model bulunmalı (Quaternius Nature Crops ve |
| icerik | **agir** | 33 test dosyası var ve HİÇBİRİ model dokusu denetlemiyor. Bu yüzden ürün sanatının %96'sının kaybolması bütün kapıları yeşil geçti. Mağaza görselleri de aynı kör noktadan etkilenmiş: tr/02-gun.png ile tr/03-siparis.png B | ``ls tests/*.gd / wc -l` → 33. `grep -rn 'albedo_texture' tests/` → sıfır satır. tests/icer` | 33 test, 0 doku kapısı, 0 ürün-dünya-boyutu kapısı, 0 renk-ailesi kapısı. Mağaza: tr'de 7 kare, 2'si bayt bayt | Yeniden yapım (kapı hattı). Hafıza notu 'kapı AÇIK yanıltıcıdır' burada birebir doğrulandı: 33 yeşil test, oyunun %96'sı gri. Yeni kapılar: (1) her ür |
| ses | **orta** | 86 ses dosyası (assets/audio/jingles2/, 1,6 MB) depoda duruyor ve HİÇBİR kodda, JSON'da veya yapılandırmada referans edilmiyor. Paketlenip kullanıcıya iniyor ama hiç çalınmıyor. Buna karşılık gerçekten kullanılan jingle  | ``grep -rn 'jingles2' --include='*.gd' --include='*.json' --include='*.cfg' --include='*.py` | 86/275 ses dosyası (%31,3) hiç referanssız. Boyut: 1,6 MB. Buna 7 Kenney karakter modeli (1,2 MB, ölü kod yolu | Yama yeter: ya jingles2'den zafer/başarı anlarına 4-6 ses seçilip sesler.json benzeri bir tabloya bağlanmalı, ya da dizin silinmeli. Ama desen taramas |
| ses | **orta** | Müzik iki ayrı besteciden, iki ayrı formatta ve yapı olarak uyumsuz: 4 adet Kevin MacLeod mp3'ü (97,5–363,8 saniyelik tam besteler, CC-BY) ile 6 adet kendi prosedürel ogg döngümüz (16,6–51,7 saniye). Bölge değiştikçe oyu | `ffmpeg ebur128 + ffprobe: market_theme.mp3 −16,4 LUFS 363,8 s · market_sunday.mp3 −16,5 LU` | 10 parça, 2 besteci, 2 format (4 mp3 + 6 ogg). Süre oranı 363,8 / 16,6 = 21,9×. LUFS yayılımı 0,7 LU (İYİ — bu | Yama yeter kısa vadede (kısa döngüleri 60–90 saniyeye uzatmak), ama uzun vadede tek bir müzikal kimlik kararı gerekli: ya 8 bölgenin hepsi MacLeod'dan |
| animasyon | **orta** | Ortak bir animasyon zamanlama sabiti yok; 20 tween_property çağrısı 12 ayrı süre kullanıyor. Aynı jest iki yerde farklı zamanlamayla kopyalanmış: 'sallama' hareketi main.gd:3307-3310'da 0,06+0,10+0,06 = 0,22 s, main.gd:3 | `scripts/main.gd:3307-3310 vs scripts/main.gd:3780-3783 (aynı rotation:z üçlemesi, farklı s` | 11 create_tween, 20 tween_property, 12 benzersiz süre, 4 benzersiz TRANS/EASE kombinasyonu, 0 paylaşılan sabit | Yama yeter: UiKit'e TYPE_* yanında bir `SURE := {"pop": 0.22, "sallama": 0.26, "solma": 0.45, "nefes": 1.2}` ve `EGRI := {...}` sözlüğü eklenip 20 çağ |
| arayuz | **hafif** | İki rakip yazı puntosu merdiveni aynı dosyada: UiKit.PUNTO sözlüğü (72/46/42/30/26/22/18) ve UiKit.TYPE_* sabitleri (TYPE_TITLE=76, TYPE_PRIMARY=42, TYPE_SECONDARY=30, TYPE_CAPTION=22). Başlık için 72 mi 76 mı belirsiz.  | `addons/umuty_engine/scripts/ui_kit.gd:255-258 `const PUNTO := {"title": 72, "panel_title":` | 2 rakip merdiven, 1 çakışma (72 vs 76 başlık). PUNTO'da 8 rol ama 7 benzersiz değer (caption ve muted ikisi de | Yama yeter: TYPE_* sabitleri silinip PUNTO tek kaynak yapılmalı, main.gd:2772 PUNTO'ya bağlanmalı, apply_button'ın punto parametresi rol adı almalı (s |

**En kötü üç:**

1. ÜRÜN SANATININ %96'SI YOK OLMUŞ VE KİMSE GÖRMEMİŞ — 202 ürün modelinin 194'ü dokusuz çiziliyor (food2/ ve festive/ klasörlerinde GLB'lerin aradığı Textures/colormap.png hiç yok). 24 zincirin 21'inde tek bir renkli model yok; kademe 0'dan 9'a kadar tüm eşyalar #c3c3c3 ile #d7d7d7 arasında, ton 0°, doygunluk 0,00 — yani oyunun bütün ilerleme hissi 10 kademede %7,8 parlaklık farkına inmiş, kademe 6-7-8-9 ise birebir aynı. Kaynak dosyalar depoda duruyor (/Volumes/ZA/Umuty/assets/kenney/food-kit/colormap.png) ama 33 testin hiçbiri albedo_texture denetlemediği için bütün kapılar yeşil.
2. TEK KAREDE ÜÇ RENK AİLESİ, ÜÇÜ DE AYRI BİR ÖLÇÜTÜN KAZANANI — oyun alanı 200,9° soğuk mavi, dükkân ve karakterler 21,6–28,2° sıcak amber, menü panelleri 247–255° mor. Tahtanın mavisi bilinçli seçilmiş ve gerekçesi kodda 11 satır yazılı ('eşyaların tonu 20–40°, tahta onun karşıtı olmalı') — ama o önerme artık yanlış, çünkü eşyaların %96'sının tonu 0°. Canlı sahnede 594 dokusuz malzeme 9 ayrı ton kovasına dağılmış, %31,3'ü baskın aile dışında. Her karar tek başına ölçüldü ve doğruydu; hiçbiri diğerine bakmadı — paylaşılan bir palet kaynağı olmadığı için (depoda 0 adet .tres) bakamazdı da.
3. BELGELENMİŞ CANLILIK SİSTEMİ ÇALIŞMIYOR, İSKELE OLARAK DURUYOR — main.gd'de 27 satır yorum dükkâncının ve müşterilerin nasıl nefes aldığını anlatıyor; _canlandir() her figür için AnimKit rig'i kuruyor ve _anims dizisine ekliyor; ama _anims hiçbir yerde okunmuyor ve AnimKit'in belgesinin açıkça şart koştuğu guncelle() çağrısı hiçbir karede yapılmıyor (bibo-dash ve bibo-bash yapıyor, bibo-market ve bibo-tumble yapmıyor). Yanında aynı oyunda üç karakter rig sistemi var ve ikisi USE_HUMAN := true yüzünden tamamen erişilemez: 436 satır ölü kod ve 1,2 MB hiç yüklenmeyen (üstelik oyundaki ender DOKULU olan) karakter modeli.

## bibo-market (merge / birleştirme — rakip: Travel Town) · /Volumes/ZA/Umuty/games/bibo-market — karar: **agir_revizyon**

Depo ölçüldü (web araştırması yapılmadı). Tek tek varlıkların kalitesi değil, aralarındaki bağ sorunlu — ve sorunun kökü varlık değil, OLMAYAN PAYLAŞILAN KAYNAK DOSYALARI: oyunda .tres/.theme/.res sayısı SIFIR, palet dosyası yok, animasyon sabiti dosyası yok, default_bus_layout.tres yok. Bunun yerine 110 benzersiz hex renk (48'i birbirinden gözle ayırt edilemez), 13 ayrı punto, 15 ayrı tween süresi, 9 ayrı köşe yarıçapı, 24 farklı Kenney ses ailesi tek bir "birleşme" eylemine dağılmış durumda. İki yapısal bulgu en ağırı: (1) `_anims` dizisine yazılıyor ama HİÇ OKUNMUYOR — yani AnimKit'in nefes/ezilme-gerilme/ikincil hareket sistemi ekrandaki 4 figürün 4'ünde de çalışmıyor, üstelik aradığı düğüm adları ("ArmL/ArmR") modelde hiç yok ("UpperArm.L"); (2) USE_HUMAN := true olduğu için oyunun adını taşıyan Bibo maskotu (bibo_rig.gd, 394 satır, 22 durum) hiç ekrana gelmiyor, yerine 83.698 üçgenli Quaternius insanları duruyor ve o modelin 24 klibinin 11'i silah/dövüş animasyonu. Görsel kimlik de ölçümle çelişiyor: kodda en çok kullanılan iki renk sıcak altın (#FFC857 22 kez, #FFD166 16 kez) ama ekranın en büyük yüzeyi olan 7×7 tahta soğuk mavi (#3F5A63, yayınlanan karede ölçülen #37535C) ve yayınlanan mağaza karesi %77,7 koyu / %5,9 açık — rakip ortalaması %8 koyu / %59 açık. Tek tutarlı eksen müzik seviyesi: 10 parça −15,8…−16,5 LUFS (0,7 LU yayılım).


**Varlık envanteri:** 3B: 343 glb, 6 klasör, en az 5 AYRI kaynak ailesi — (1) Kenney Food Kit: assets/models/food (8) + assets/models/food2 (200), ikisinin colormap.png'si BAYT AYNI (md5 5d05c98adbb1a749dab658e0c3d838a9), ort. 173-578 üçgen; (2) Kenney Holiday Kit: assets/models/festive (99), colormap.png FARKLI (md5 424e7b3559ee5ce3d7073e5859a46551), ort. 287 üçgen; (3) Quaternius iç mekân: assets/models/interior (28), gömülü doku SIFIR, ort. 1,96 malzeme, ort. 246 üçgen — kodda 5 düz kahverengiyle (#4A3826/#53412E/#413221/#3F5730/#574434) material_override ile eziliyor (main.gd:1730); (4) Kenney Blocky Characters: assets/models/characters (7 glb, 72 üçgen/model, 18 adet 1024² doku) — USE_HUMAN=true olduğu için ERİŞİLEMEZ; (5) Quaternius Ultimate Modular Men: assets/models/humans/Humans_Master.glb, 83.698 üçgen, 37 malzeme, 24 animasyon, 1 Skeleton3D, 128 düğüm. Üçgen oranı 72 ↔ 83.698 = 1.162×. Ses: 275 dosya, en az 9 ayrı kaynak — Kevin MacLeod (3 mp3, CC-BY), hernandack + cynicmusic + MintoDog + Brandon Morris (6 bölge ogg'u, main.gd:973 künyesinden), Kenney Impact Sounds (130), Kenney Interface Sounds (24), Kenney Music Jingles (4+86), kendi prosedürel üretimimiz (21 proc). 2B: fonts 2 (Baloo2 + UmutySymbols), png 32 (28'i model atlası). .tres/.theme/.res: 0. Ölü varlık: 112/343 glb (%32,7) hiçbir dosyada adı geçmiyor (+ characters'ın 7'si erişilemez dalda = toplam %34,7); 116/275 ses dosyası (%42,2) atıfsız (jingles2 85/86, ui 18/24, jingles 3/4, impact 10/130).


**Gerekçe:** Kökten yeniden yapım GEREKMİYOR, çünkü sağlam olan katman gerçekten sağlam ve ölçülebilir: birleşme mantığı, 240 ürünlük veri kataloğu (eksik model 0 — her 'model' alanı diskteki gerçek bir dosyaya çözülüyor), 8 bölge / 40 jeneratör / 160 hikâye kaydı, 5 dil × 1013 satır yerelleştirme (boş hücre 0), kayıt sistemi, 66 test dosyası, ve ölçülü kararlar (figür-zemin kontrast tabloları, tahta değeri için 5 noktalı ölçüm tablosu, müzik seviyesi 10 parçada −15,8…−16,5 LUFS / 0,7 LU yayılım). Bunlar atılacak iş değil. Yama da yetmiyor, çünkü 20 bulgunun 14'ü tek bir çağrı yerinde değil, OLMAYAN BİR KAYNAK DOSYASINDA kök salıyor: 110 renk tek tek düzeltilemez, bir palet dosyası gerekir; 24 ses ailesi tek tek kısılamaz, bir ses-anlam + bus düzeni dosyası gerekir; 15 tween süresi tek tek hizalanamaz, bir hareket sabitleri dosyası gerekir; 9 köşe yarıçapı tek tek yuvarlanamaz, bir Theme kaynağı gerekir. Üstelik dört bulgu 'yama' kategorisine hiç girmiyor: (a) Bibo maskotunun ekranda olmaması bir kod hatası değil, verilmemiş bir kimlik kararı; (b) Humans_Master'ın dövüş animasyon kütüphanesi bir ayar değil, yanlış varlık seçimi; (c) festive paketinin ayrı colormap'i ve interior paketinin dokusuzluğu bir parametre değil, küratörlük hatası; (d) lisans kaydının başka oyuna ait olması teknik değil hukuki risk. Somut iş sırası: 1) Kimlik kararı (Bibo mı, insanlar mı) — her şey buna bağlı; 2) Altı paylaşılan kaynak dosyası yazılır (palet.tres, umuty.theme, hareket.gd, default_bus_layout.tres, ses_anlam.json, yuzey_sozlesmesi.md) ve sekiz oyun için ortak kılınır; 3) `_anims` döngüsü ve düğüm adı eşlemesi düzeltilir + aynı desen 7 oyunda taranır; 4) Varlık küratörlüğü: 112 atıfsız glb ve 116 ölü ses silinir, festive/interior yüzey rejimine alınır, 38 modelsiz ürün mevcut havuzdan doldurulur; 5) Tahta rengi sıcak banda alınır, mağaza kareleri yeniden çekilir; 6) Lisans kaydı gerçek dosya ağacından betikle yeniden üretilir. Tahmini kapsam: main.gd'nin ~%12'si (4208 satırın ~500'ü) + 6 yeni paylaşılan dosya + varlık temizliği; oyun mantığına dokunulmuyor.


| eksen | şiddet | bulgu | kanıt | ölçüm | çözüm |
|---|---|---|---|---|---|
| animasyon | **kokten** | AnimKit nefes/ezilme-gerilme/yaslanma/ikincil-hareket sistemi tamamen ölü: `_canlandir()` her figür için `ANIM_KIT.tak(rig)` çağırıp sonucu `_anims` dizisine koyuyor, ama `_anims` dizisi kodun HİÇBİR yerinde okunmuyor —  | `scripts/main.gd:1150 (`var _anims: Array = []`) ve scripts/main.gd:1384 (`_anims.append(..` | 4/4 figürde prosedürel animasyon = 0 kare; ölü parametre sayısı 2 (nefes, t); ölü kod 120 satır (anim_kit.gd R | YAMA (tek dosya): main.gd'ye `_process(delta)` içinde `for e in _anims: e.a.guncelle(delta)` eklemek yeterli. Ama DESEN TARAMASI şart — aynı 'tak() ça |
| gorsel | **kokten** | Palet dosyası yok; renk her çağrı yerinde gözle seçilmiş. Kodda 352 `Color(` çağrısı, 110 BENZERSIZ hex sabit var; tek başına main.gd 121 çağrı / 65 benzersiz hex taşıyor. Renklerin 48 ÇİFTİ birbirinden gözle ayırt edile | ``grep -rhoE '"#[0-9A-Fa-f]{6}"' --include='*.gd' scripts/ addons/ / sort -u / wc -l` → 110` | 110 benzersiz hex · 48 ayırt edilemez çift · 2,29× redundans · 0 palet kaynağı | YENİDEN YAPIM (yeni dosya): games/_shared/palet.tres + addons/umuty_engine/scripts/palet.gd. 110 renk 24-32 jetonla (rol adlı: zemin/oyun/kahraman/vur |
| gorsel | **kokten** | Aynı karede dört ayrı yüzey rejimi var. (a) Kenney Food Kit atlası: food + food2, colormap.png'leri BAYT AYNI — 208 model tutarlı. (b) Kenney Holiday Kit: festive, colormap.png FARKLI md5 — 30 ürün başka bir atlastan, ya | `md5: food/Textures/colormap.png = food2/Textures/colormap.png = 5d05c98adbb1a749dab658e0c3` | 4 yüzey rejimi; 2 ayrı colormap atlası; toon kapsamı 107/218 yüzey (%49,1) | YENİDEN YAPIM (yüzey kiti + küratörlük): tek bir yüzey sözleşmesi dosyası (hangi sınıf hangi shader'dan geçer, hangi atlası kullanır). festive atlası  |
| icerik | **kokten** | Oyunun adını taşıyan maskot hiç ekrana gelmiyor. `const USE_HUMAN := true` olduğu için `BiboRig.attach()` çağrılarının ikisi de (main.gd:1366 dükkâncı, main.gd:3639 müşteri) erişilemez `else` dalında. bibo_rig.gd 394 sat | `scripts/main.gd:1148 (`const USE_HUMAN := true`), :1365-1366, :3632-3639 · scripts/systems` | ölü rig kodu 436 satır (394+42); ölü varlık 7 glb + 11 yetim doku = 1,2 MB; VARIANTS listesi %61 hayalet (11/1 | YENİDEN YAPIM (kimlik kararı): ya Bibo maskotu geri getirilir ve Quaternius insanları çıkarılır (marka tutarlılığı, 8 oyunda ortak maskot), ya da Bibo |
| animasyon | **agir** | İkincil hareket düğüm adları modelle hiç eşleşmiyor — sessiz hiçbir şey yapmayan yol. `_canlandir` ikincil parçayı 'Antenna', 'Anten', 'ArmL', 'ArmR' adlarıyla arıyor; bu adlar prosedürel BiboRig'in adları. Sahnede kulla | `scripts/main.gd:1380-1383 (`for ad in ["Antenna", "Anten", "ArmL", "ArmR"]`) · Humans_Mast` | 0/4 ad eşleşmesi, 4/4 figürde ikincil hareket = kapalı | YAMA: ad listesine Quaternius kalıbı eklenir (UpperArm.L/R) VEYA daha doğrusu ad yerine `find_children('*Arm*', 'Node3D')` ile desen araması. Ama kalı |
| animasyon | **agir** | 18 animasyon durumu tanımlı, 1'i kullanılıyor; 24 iskelet klibinin 1'i oynuyor. Tüm oyunda tek `set_state` çağrısı var (dükkâncıya 'idle'). Müşteriler doğduktan sonra HİÇ durum değiştirmiyor — sipariş alırken, memnun ayr | ``grep -n 'set_state' scripts/main.gd` → tek satır: scripts/main.gd:1367 · scripts/systems/` | kullanılan durum 1/18 (%5,6); oynatılan klip 1/24 (%4,2); türe uymayan klip 11/24 (%45,8) | YENİDEN YAPIM (varlık tarafı): merge oyununa dövüş rig'i takılmaz. Ya Quaternius'un sivil klip seti seçilir (Idle/Idle_Neutral/Walk/Wave/Interact = 5  |
| gorsel | **agir** | Oyunun kimliği ile ekranda baskın renk ters: kodda en çok kullanılan iki renk sıcak altın #FFC857 (22 kez) ve #FFD166 (16 kez), GameShell accent'i de #FFC857 — ama ekranın en büyük yüzeyi olan 7×7 oynanış tahtası SOĞUK M | `scripts/main.gd:1241 (`mat.albedo_color = Color("#3F5A63")`), scripts/main.gd:1165 (`#4A52` | vurgu rengi ile oynanış yüzeyi arasında ton farkı 156-167°; üç ana yüzeyin ton açıları: 30° / 75° / 197° | YAMA + karar belgesi: tahta hücresi sıcak banda alınır (#8A6A4A ailesinden, değer VS.Band.OYUN'da kalır). Ama tek başına yama yetmez — hangi yüzeyin h |
| gorsel | **agir** | 240 ürünün 38'i (%15,8) modelsiz ve prosedürel primitiflerle çiziliyor — ve bunlar en kötü yerlerde: ÇİÇEK zincirinin 10 kademesinin 10'u, ZANAAT zincirinin 10'unun 10'u modelsiz; ayrıca 16 zincirin 9. (en üst, ödül) kad | `data/content/urunler.json: 240 kayıt, 202'sinde 'model' alanı var, 38'inde yok — modelsiz ` | 38/240 ürün (%15,8) modelsiz; 2/24 zincir (%8,3) tamamen modelsiz; 16/24 zincirin tepe kademesi modelsiz | YAMA (varlık): assets/models/food2 içinde zaten 27 ATIFSIZ model duruyor, festive'de 68 — modelsiz 38 kaydın büyük kısmı mevcut havuzdan doldurulabili |
| ses | **agir** | TEK bir oyun eylemi (birleşme) 24 farklı Kenney ses ailesine dağıtılmış ve hiçbirinde seviye düzeltmesi yok. Tepe seviyeler hepsinde ~−1,1 dBFS olduğu için 'normalize' görünüyor, ama ALGISAL seviye 15,12 dB aralığa yayıl | `data/content/sesler.json: 24 zincir × 5 dosya aile eşlemesi · ffmpeg volumedetect ölçümü (` | 24 aile; algısal seviye yayılımı 15,12 dB; aynı eylem içinde maks fark 14,02 dB; seviye düzeltmesi 0/24 | YAMA (veri): sesler.json'a aile başına `trim_db` alanı + ölçülen LUFS'tan türetilmiş değerler. Ama asıl çözüm SES-ANLAM dosyası (yeniden yapım): hangi |
| ses | **agir** | Ses anlamı eylemle uyuşmuyor: 24 birleşme zincirinin 4'ü AYAK SESİ (footstep_grass, footstep_carpet, footstep_snow, footstep_wood), 2'si YUMRUK (impactPunch_medium, impactPunch_heavy), 1'i KAZMA (impactMining). Yani sıca | `data/content/sesler.json: zincir 1=footstep_grass, 4=footstep_carpet, 5=footstep_snow, 22=` | 7/24 zincir (%29,2) semantik olarak eyleme uymuyor | YENİDEN YAPIM (küratörlük): Kenney Impact Sounds'un 130 dosyasından merge'e uygun olanlar (soft/plate/wood/glass/tin) seçilir, footstep ve punch ailel |
| ses | **agir** | Ambiyans tek sabit kazançla çalıyor ama dosyalar arasında 18,8 dB RMS farkı var. `_amb_set(..., -18.0)` her bölgede aynı −18 dB'yi uyguluyor; oysa amb_shop −11,8 dBFS RMS, amb_city −12,2, amb_wind −11,5 iken amb_crickets | `scripts/main.gd:4103 (`_amb_set(_ba if _ba != "" else "amb_shop", -18.0)`) ve scripts/main` | 8 ambiyans dosyası arasında 18,8 dB RMS yayılımı; bölgeler arası etkin ambiyans farkı 18,5 dB | YAMA: ambiyans dosyaları −20 LUFS'a normalize edilir (kendi betiğimizle üretildiler, yeniden render edilebilir) + --import zorunlu. UYARI: bayat içe a |
| ses | **agir** | Karma hiyerarşisi yok: default_bus_layout.tres dosyası yok, bus'lar çalışma anında kodla yaratılıyor ve SFX, vokal, ambiyans ÜÇÜ DE aynı 'SFX' bus'ına gidiyor. Oyuncu ses ayarından SFX'i kısınca ambiyans ve karakter voka | ``find . -name '*bus_layout*' -not -path './.godot/*'` → BOŞ · scripts/systems/game_shell.g` | 3 ses sınıfı 1 bus'ta; 0 bus düzeni kaynağı; aynı rolde 2,0 dB tutarsızlık; 0 çapraz geçiş | YENİDEN YAPIM (yeni dosya): default_bus_layout.tres — Master / Music / SFX / Ambience / Voice + Music'e duck sidechain. Sekiz oyunda ortak olmalı; tek |
| arayuz | **agir** | Theme kaynağı sıfır; her şey theme_override ile. 75 theme_override çağrısı (scripts/ 49 + addons/ 26) ve StyleBoxFlat 8 ayrı yerde elden kuruluyor. Sonuç: 9 farklı köşe yarıçapı dolaşımda — UiKit kendi merdivenini tanıml | ``find . \( -name '*.tres' -o -name '*.theme' \) -not -path './.godot/*'` → BOŞ; `grep -rn ` | 0 Theme kaynağı; 75 override; 9 farklı köşe yarıçapı; 13 farklı punto, 6'sı (24/38/40/48/76/120) merdiven dışı | YENİDEN YAPIM (yeni dosya): games/_shared/umuty.theme + tek punto merdiveni (TYPE_ sabitleri PUNTO'ya katlanır). Ham sayılar jetonla değiştirilir. Tek |
| gorsel | **agir** | Yayınlanan mağaza görselleri tutarsız ve biri çift: tr/02-gun.png ile tr/03-siparis.png BAYT BAYT AYNI (md5 6c636c60496b853f969e875ae9fbfd8b) — aynı kare iki mağaza yuvasında. Aynı klasörde üç dosya 1080×2400, üç dosya 7 | ``md5 store/screenshots/tr/*.png` → 02-gun.png ve 03-siparis.png aynı · `sips -g pixelWidth` | 1 çift dosya; 3 farklı çözünürlük; koyu oranı %77,7 (hedef ≈ %8-15), açık oranı %5,9 (hedef ≈ %40-59) | YENİDEN YAPIM: mağaza kare hattı tek çözünürlükte yeniden çekilir; ama asıl iş görselin kendisinde — ekran %78 koyu olduğu sürece hangi çözünürlükte ç |
| gorsel | **agir** | Varlık lisans kaydı BAŞKA OYUNA ait ve gerçeği anlatmıyor. assets/LICENSES/README.md'nin başlığı 'Asset License Register — Bibo Bash'; kayıtta geçen 10 yol bu depoda yok (assets/fonts/bangers, models/buildings, models/pr | `assets/LICENSES/README.md:1 ('Asset License Register — Bibo Bash') · yol denetimi: 10/10 l` | kayıttaki 10 yolun 10'u geçersiz; kayıtsız gerçek klasör 3 (244 dosya); License.txt kapsama 3/10 klasör; müzik | YENİDEN YAPIM (belge): oyuna özel lisans kaydı sıfırdan, gerçek dosya ağacından üretilir (betikle, elle değil). Bu teknik değil HUKUKİ risk — CC-BY at |
| ses | **orta** | 275 ses dosyasının 116'sı (%42,2) hiçbir dosyada adı geçmiyor — 1,38 MB ölü. En büyük yığın jingles2: 86 dosyanın 85'i atıfsız (1,10 MB) ve bu klasör assets/LICENSES/README.md'de HİÇ kayıtlı değil. ui klasöründe 24 dosya | `Atıf taraması (tüm .gd/.json/.tscn): impact 10/130 ölü, ui 18/24, jingles 3/4, jingles2 85` | 116/275 dosya (%42,2) ölü = 1,38 MB; jingles2 %98,8 ölü | YAMA: ölü dosyalar silinir (toplu indirme küratörlük değil). jingles2 ya kullanılır ya gider; lisans kaydına eklenmesi şart. |
| icerik | **orta** | İçeriğin tamamını görmek pratikte imkânsız: katalog 24 zincir × 10 kademe = 240 ürün, 8 bölge, 12 görev, 160 hikâye kaydı, 40 jeneratör. Ama bölgeler BOLGE_GUN = [1, 21, 41, 61, 81, 101, 121, 141] günlerinde açılıyor ve  | `scripts/main.gd:150 (`const BOLGE_GUN := [1, 21, 41, 61, 81, 101, 121, 141]`) · scripts/ma` | 8. bölge için 10.430 müşteri servisi; görev havuzu yalnız 12 (13. günden sonra tekrar); tüm içerik ≈ 29-100 sa | YAMA (eğri ayarı): BOLGE_GUN aralığı 20 günden 8-10 güne indirilir, day_target eğrisi logaritmik yapılır. Görev havuzu 12'den en az 40'a çıkarılmalı ( |
| icerik | **orta** | HUD oyuncuya yanlış sayı gösteriyor ve bu yanlış BEŞ dile birden gömülmüş: istatistik satırı 'keşif %d/30' diyor, ama paydaki 30 sabit metinde yazılı, pay ise 24 zincirin tamamı üzerinden sayılıyor — yani sayaç 240'a kad | `locale/ui.csv:86 — `MKT_STATS,GÜN %d · 🪙 %d · keşif %d/30` (tr/en/de/es/fr beşinde de sabi` | payda 30, gerçek 240 (8× hata), 5 dilde; albümde 2/5 sütun (340 px) panel dışında; CHAIN_NAMES kapsama 3/24 (% | YAMA: MKT_STATS'a ikinci %d eklenir ve `_zincir_sayisi() * CHAIN_LEN` geçilir; albüm paneli genişletilir veya sayfalanır; CHAIN_NAMES katalogdan türet |
| animasyon | **orta** | Ortak animasyon zamanlaması yok: 16 create_tween çağrısında 15 FARKLI süre (0,06 / 0,07 / 0,08 / 0,10 / 0,12 / 0,13 / 0,14 / 0,16 / 0,22 / 0,24 / 0,26 / 0,34 / 0,40 / 0,45 / 1,20 s) ve 5 farklı eğri (TRANS_BACK ×5, SINE  | ``grep -rn 'create_tween' scripts/ addons/ / wc -l` → 16; süre ve eğri dökümü: scripts/main` | 15 benzersiz süre / 16 çağrı; 5 TRANS × 2 EASE = 6 kullanılan kombinasyon; aynı jest için 2 farklı zamanlama ( | YENİDEN YAPIM (yeni dosya): addons/umuty_engine/scripts/hareket.gd — SURE = {pop: 0.22, sars: 0.08, sonuk: 0.40, nefes: 1.20} + EGRI rolleri. 16 çağrı |
| arayuz | **hafif** | Kit kendi 8 px ızgara kuralını tutmuyor. UiKit.GRID := 8.0 'tüm boşluklar bunun katı' diyor; ama hud_market'teki 6 etiket konumunun 5'i 8'in katı değil (y = 18, 76, 124, 172, 210) ve 10 boyut değerinin 7'si katı değil (2 | `addons/umuty_engine/scripts/ui_kit.gd:26 (`const GRID := 8.0 # tüm boşluklar bunun katı`) ` | ızgara uyumu: konumlarda 1/6 (%16,7), boyutlarda 3/10 (%30) | YAMA: değerler en yakın 8 katına yuvarlanır + bir test (ızgara kapısı) eklenir. Kural denetlenmiyorsa kural değildir. |

**En kötü üç:**

1. ANİMASYON SİSTEMİ BAĞLI AMA ÇALIŞMIYOR — `_anims` dizisine her figür yazılıyor (main.gd:1384) ama dizi hiç okunmuyor; `AnimKit.Rig.guncelle()` tek kez bile çağrılmıyor. Ekrandaki 4 figürün 4'ünde nefes, ezilme/gerilme, yaslanma ve ikincil hareket SIFIR. Üstüne `_canlandir` ikincil parçayı 'ArmL/ArmR' adıyla arıyor, modelde adlar 'UpperArm.L/LowerArm.R' — 0/4 eşleşme. İki ayrı sessiz-yol kusuru üst üste: kod var, yorumlar sistemin çalıştığını anlatıyor, hiçbir piksel kıpırdamıyor.
2. KİMLİK ÇELİŞKİSİ — 'Bibo Market' adlı, 'ninenin dükkânı' alt başlıklı, sıcak-altın vurgu rengi (#FFC857, kodda 22 kez) seçilmiş bir oyunda: Bibo maskotu HİÇ ekrana gelmiyor (USE_HUMAN=true, bibo_rig.gd 394 satır ölü), yerinde 83.698 üçgenli Quaternius insanları var ve o modelin 24 animasyon klibinin 11'i silah/dövüş (Gun_Shoot, Sword_Slash, Punch, Kick, Death). Ekranın en büyük yüzeyi olan tahta ise soğuk mavi (#3F5A63, ton 197° — vurgu renginden 156° uzak) ve yayınlanan mağaza karesi %77,7 koyu / %5,9 açık, rakip ortalaması %8 koyu / %59 açık. Oyunun söylediği şey ile gösterdiği şey aynı değil.
3. PAYLAŞILAN KAYNAK DOSYALARININ TAMAMEN YOKLUĞU — depoda .tres/.theme/.res sayısı SIFIR, palet dosyası yok, animasyon sabiti yok, default_bus_layout.tres yok. Boşluğu 110 benzersiz hex renk (48'i ΔE<6 ile gözle ayırt edilemez, 2,29× redundans), 75 theme_override, 9 köşe yarıçapı, 13 punto (6'sı kit merdiveni dışı), 15 tween süresi, ve tek bir 'birleşme' eylemine dağılmış 24 ses ailesi (algısal seviye yayılımı 15,12 dB, 7'si semantik olarak yanlış: ayak sesi, yumruk, kazma) dolduruyor. Sahibin 'her biri bağımsız' teşhisi tam olarak budur ve tek tek varlıkları değiştirerek çözülmez.

## bibo-tumble — karar: **agir_revizyon**

bibo-tumble'ın altyapısı (320 kurs verisi, 32 dünya paleti, 5 dil, 43 test, UiKit) sağlam; kırık olan şey VERİ KATMANI İLE SUNUM KATMANI ARASINDAKİ BAĞ. Dünya tanımı 32'ye çıkarılmış ama ses/replik eşleme tabloları eski 4 dünyalık düzende kalmış: `clampi(w, 0, 3)` yüzünden 320 kursun 280'i (%87,5) gece müziği + cırcır böceği ambiyansıyla, 300'ü (%93,75) yanlış sunucu repliğiyle çalışıyor — çalışma anında doğrulandı (kurs 200 "ÇÖL — GÜNDÜZ" → tumble_night.mp3 + amb_crickets + "BÜYÜK FİNAL KOKUYOR!"). İkinci kök sorun karakter paketinin seçimi: tek-tuşlu zıplama oyununda oyuncunun `Humans_Master.glb` dosyasında "Jump" klibi YOK; `_klip()` sessizce Idle'a düşüyor, yani zıplama, düşme ve bitiriş kutlaması aynı ayakta duruş klibini oynatıyor (çalışma anında doğrulandı). Üçüncüsü küratörlük: 568 glb'nin 563'ü (%99,1 dosya / 9,2 MB) hiç yüklenmiyor; parkur çeşitliliği için indirilen 228 castle+platformer modeli sıfır referanslı; 8 isimli biyom (ÇATILAR/ŞANTİYE/GÖKYÜZÜ/ORMAN/DENİZ/ÇÖL/BUZUL/VOLKAN) tek bir Kenney banliyö evi, iki çim ağacı ve bir karton kutuyla kuruluyor — fark yalnız tint. Mevcut ses ve müzik testleri bu çöküşü GÖREMİYOR, çünkü ikisi de yalnız 0-3 dünyalarını yokluyor: kapı yeşil, içerik kırık.


**Varlık envanteri:** KAYNAK PAKETLERİ (assets/LICENSES/README.md, 22 satır): 3B model için 6 ayrı aile — Kenney City Suburban (buildings/, 1 dosya), Kenney Furniture Kit (props/, 1), Kenney Blocky Characters (characters/, 8), Kenney Castle Kit + Kenney Platformer Kit (parkour/, 228 karışık), Kenney Nature Kit (nature/, 329), Quaternius Ultimate Modular Men (humans/Humans_Master.glb, 1). Toplam 568 glb / 19,6 MB. MÜZİK: tek besteci — Kevin MacLeod (CC-BY), 5 parça. SFX: Kenney Impact Sounds (21 ogg, 12'si perde türevi) + Kenney Music Jingles (6 ogg, 4'ü türev). ÖZGÜN: scripts/generate_bibo_audio.py ile üretilen 21 proc dosyası (13 vox + 8 ambiyans). YAZI TİPİ: Bangers (OFL) + UmutySymbols; LilitaOne Türkçe glif eksiğinden terk edilmiş. DOKU: 33 png/jpg, 22'si model atlası. GERÇEKTE KULLANILAN: yalnız 5 glb (Humans_Master, building-type-a, tree_default, tree_fat, cardboardBoxClosed) + 32 kod primitifi (15 BoxMesh, 9 CylinderMesh, 4 SphereMesh, 2 PrismMesh, 1 Torus, 1 Plane). Yani ekranda 3 ayrı üslup ailesi yan yana: Quaternius insan (1,97 birim boy, 24 klipli iskelet), Kenney düşük-poli mimari/bitki (kendi atlası, 0,83-1,71 birim), ve dokusuz motor primitifleri (keskin kenar, düz albedo). .tres kaynak dosyası SIFIR — paylaşılan palet/malzeme/animasyon/Theme kütüphanesi yok.


**Gerekçe:** KÖKTEN YENİDEN DEĞİL, çünkü temel sağlam ve ölçülebilir: 320 kurs verisi (2836 platform satırı, 40'ı el yapımı), 32 dünya paleti (32 benzersiz gök rengi, her biri 11 alanlı), 5 dil çevirisi, 43 test dosyası, çalışan fizik/kamera/hayalet/madalya sistemi, UiKit + GameShell ortak kabuğu, 8 düşüş türü × 5 sunucu repliği (doğru kurulmuş ve tests/replik_check.gd ile kilitli). Bunların hiçbirini atmak gerekmiyor. YAMA DA YETMEZ, çünkü en ağır dört bulgu dosya düzeltmesiyle kapanmıyor: (1) ses/replik eşlemesi veri katmanına taşınmalı ve 3 müzik + biyom başına ambiyans üretilmeli — tablo düzeltmek 20 satır ama varlık eksiği gerçek; (2) zıplama klibi yok, bu bir kod hatası değil VARLIK SEÇİMİ hatası — karakter paketi değişmeli ya da dört klip üretilmeli; (3) 8 biyom için gerçek dekor setleri bağlanmalı (iyi haber: parkour/ ve nature/ klasörlerinde kar blokları, kaya, kaktüs, uçurum, mantar zaten indirilmiş durumda — seçilip bağlanmaları gerekiyor); (4) tek palet/Theme/bus-layout dosyası sıfırdan yazılmalı (depoda 0 .tres var). AYRICA ÖLÇÜM ALTYAPISI DA REVİZE EDİLMELİ: iki ses kapısı 320 kursun 6'sını yokluyor (%1,9) ve kırık olan 280 kursa hiç bakmıyor; kapılar düzeltilmeden yapılan hiçbir onarım doğrulanamaz. Tahmini sıra: önce kapıları 0-31 dünyaya genişlet (yarım gün), sonra ses/replik eşlemesini veriden kur (1 gün), sonra zıplama klibi (2-3 gün, varlık işi), sonra biyom dekor bağlama (3-5 gün), paralelde palet/Theme/bus dosyaları (1-2 gün).


| eksen | şiddet | bulgu | kanıt | ölçüm | çözüm |
|---|---|---|---|---|---|
| ses | **kokten** | 32 dünya tanımlı ama müzik ve ambiyans eşlemesi 4 girişlik dizilerde kilitli: apply_world içinde clampi(w, 0, 3). 4'ten büyük indeksli her dünya tumble_night.mp3 + amb_crickets.ogg alıyor. ÇÖL — GÜNDÜZ, ORMAN — GÜNDÜZ, B | `scripts/main.gd:552-555 — mus = ["tumble_theme","tumble_site","tumble_sky","tumble_night"]` | 320 kursun 280'i (%87,5) aynı müzik+ambiyans çiftinde; doğru eşleşen kurs sayısı 20/320 (%6,25). 32 benzersiz  | YAMA YETER ama tablo veriden gelmeli: dunyalar.json her dünyada zaten 'ton_indeks' (0-7) ve 'vakit' (gunduz/altin/alaca/gece) taşıyor. apply_world bu  |
| icerik | **kokten** | Sunucu giriş replikleri de aynı eski 4 dünyalık tabloda: INTRO_LINES 4 set × 3 replik = 12 replik, seçim clampi(course_idx/10, 0, 3). Dünya isimleri 32'ye çıkarken replikler güncellenmemiş. Sonuç: oyuncu çatıda koşarken  | `scripts/main.gd:249-255 (INTRO_LINES, 4 alt dizi) ve scripts/main.gd:529 — var intro: Arra` | 300/320 kurs (%93,75) dünya adıyla çelişen replikle açılıyor. 32 dünya adı vs 12 replik: dünya başına 0,375 re | YAMA YETER: replikleri dunyalar.json içine taşı (her dünya için 3 replik = 96 dize) ve locale/ui.csv'ye beş dilde ekle. Mevcut FAIL_LINES zaten 8 tür  |
| animasyon | **kokten** | Tek-tuşlu zıplama oyununda oyuncunun zıplama animasyonu YOK. Humans_Master.glb 24 klip içeriyor ve içlerinde 'Jump' bulunmuyor; DURUM sözlüğü 'jump'→'Jump' ve 'fall'→'Jump' diyor, _klip() eşleşme bulamayınca sessizce Idl | `Humans_Master.glb glTF animations listesi (24 klip): Death, Gun_Shoot, HitRecieve, HitReci` | Oyunun 4 duygusal anından 3'ü (zıplama, düşüş, kutlama) aynı Idle klibini oynatıyor. 24 klibin 11'i dövüş/sila | YENİDEN YAPIM gerekir — yama bunu kapatamaz. Karakter paketi bu oyun için yanlış seçilmiş (dövüş paketi, parkur oyununda). İki yol: (a) Quaternius'un  |
| gorsel | **agir** | 568 glb dosyasının 563'ü (%99,1) hiçbir koddan referanslanmıyor. Parkur engel çeşitliliği için indirildiği LICENSES/README.md'de yazılı olan 228 castle+platformer modeli sıfır kez yükleniyor; 329 nature modelinin yalnız  | `grep -rhoE 'res://assets/models/[...]' --include='*.gd' scripts addons → yalnız 5 yol: bui` | 563/568 dosya ölü = 9,2 MB / 19,6 MB (%46,9 bayt). parkour/ 228 dosya 5,28 MB · nature/ 327 dosya 3,02 MB · ch | YAMA (silme) + YENİDEN YAPIM (küratörlük). Ölü 563 dosyayı depodan çıkarmak tek başına tutarlılığı artırmaz, yalnız yanlış bolluk hissini kaldırır. As |
| icerik | **agir** | Sekiz isimli biyom (ÇATILAR, ŞANTİYE, GÖKYÜZÜ, ORMAN, DENİZ, ÇÖL, BUZUL, VOLKAN) tek bir model setiyle kuruluyor: bir Kenney banliyö evi, iki çim ağacı, bir karton kutu. Dünyaya bağlı model seçimi kodda SIFIR satır — far | `scripts/main.gd:1162 load("res://assets/models/buildings/building-type-a.glb") — koşulsuz,` | 8 biyom × 0 biyoma-özel model. 32 dünya için 3 benzersiz prop mesh'i. data/content/dunyalar.json'da dünya başı | YENİDEN YAPIM: dunyalar.json'a 'dekor' alanı (model yol listesi) eklenmeli ve _build_course bunu okumalı. Varlık zaten depoda — nature/ 329 dosyada ka |
| gorsel | **agir** | Model aileleri arasında doğal (import) ölçek 10,8× farklı ve kod bunu nesne başına ad-hoc çarpanlarla kapatıyor. Sonuçta dünya ölçeği tutarsız: arka plandaki EV, oyuncudan yalnız 1,05-1,45 kat yüksek kalıyor, AĞAÇLAR ise | `glTF POSITION accessor min/max ölçümü: character-a.glb (Kenney Blocky) 8,0×9,0×8,0 · Human` | Ham ölçek aralığı 0,281 → 9,0 birim = 32× fark; insan figürleri arasında 9,0 / 1,971 = 4,57×. Sahnedeki sonuç: | YAMA + sözleşme: tek bir 'dünya ölçek birimi' kararı (1 birim = 1 metre) ve her içe aktarılan modelin .import dosyasında ya da tek bir ölçek tablosund |
| ses | **agir** | Sekiz ambiyans döngüsü iki ayrı seviye ailesinden geliyor ve hepsi aynı sabit -14 dB'de çalınıyor. amb_city/amb_shop/amb_wind tepe -1,0..-1,1 dBFS / RMS -11,5..-12,2 dB iken amb_crickets/amb_crowd/amb_dawn/amb_festival/a | `ffmpeg -af volumedetect ölçümü (assets/audio/proc/): amb_wind peak=-1.0 rms=-11.5 · amb_ci` | Dünya 0→1 geçişinde ambiyans RMS +15,3 dB · dünya 2→3 geçişinde -18,8 dB. Sekiz dosyanın RMS yayılımı 18,8 dB  | YAMA: sekiz ambiyans dosyasını tek bir hedefe normalize et (ffmpeg loudnorm, -26 LUFS integrated önerisi — ambiyans yatağı müziğin 10-12 dB altında ka |
| gorsel | **agir** | Tek bir palet kaynağı yok. Depoda .tres/.theme dosyası SIFIR; renkler 17 ayrı .gd dosyasına dağılmış 245 Color( çağrısında yaşıyor. 78 benzersiz hex dizesinin 57'si (%73) yalnız BİR kez geçiyor — yani renklerin dörtte üç | `find . \( -name '*.tres' -o -name '*.theme' \) -not -path './.godot/*' / wc -l → 0. grep -` | 0 palet dosyası · 78 hex + 62 sayısal literal = 140 renk kararı · 57 tek kullanımlık (%73 of hex) · en çok tek | YAMA (mekanik) ama kararın kendisi YENİDEN: önce 12-16 renklik bir palet .tres'i tanımlanmalı (dünya paletleri zaten dunyalar.json'da — onlar kalır, a |
| gorsel | **agir** | Günün saati yalnız RENK olarak var; ışık GEOMETRİSİ 32 dünyada aynı. Güneş açısı tek bir yerde sabit yazılı ve apply_world hiç dokunmuyor — ALTIN SAAT'te de, GECE'de de güneş 50° yükseklikte duruyor, gölgeler aynı yöne a | `scripts/main.gd:808 sun.rotation_degrees = Vector3(-50.0, -25.0, 0.0) — _build_environment` | Güneş yükseklik açısı varyansı 32 dünyada 0°. Toplam ışık (sun_e+amb_e): gündüz 1,42 · gece 1,17 → yalnız %17, | YAMA: dunyalar.json'a 'sun_rot' (yükseklik/azimut) ve 'grade'/'stylize' ön ayar adı alanları ekle; apply_world bunları uygulasın. Ön ayarlar ZATEN YAZ |
| gorsel | **agir** | Stilize yüzey dili sahnenin %28'ini atlıyor ve atladığı şeylerden biri oyuncunun ÇARPTIĞI tek prop: karton kasa. Sebebi bir içe aktarma bayrağı — Kenney modelinin malzemesinde emission_enabled=true (enerji 1.00) geliyor  | `Çalışma anı ölçümü (godot --headless, Main.tscn): GORUNUR yuzey: stilize=273 duz=106. Düz ` | 379 görünür yüzeyin 106'sı (%28,0) stilize kabuğun dışında. Kasa: 4 yüzey, 2 ayrı koruma tarafından atlanıyor, | YAMA: cardboardBoxClosed.glb içe aktarımında emission kapatılmalı (ya da _band_uygula/_stilize eşiği, glTF'ten gelen emissiveFactor=0 olan ama bayrağı |
| icerik | **agir** | 320 kurs var ama oynanış çeşitliliği kurs başına tek numaraya indirgenmiş: 290 kursta (%90,6) yalnızca TEK tip özel platform bulunuyor, 13 kursta hiç yok, yalnız 17 kursta (%5,3) iki veya daha fazla tip karışıyor. Platfo | `data/content/parkurlar.json çözümlemesi (python): 320 kurs · 2836 platform satırı · tür da` | 290/320 kurs tek numaralı (%90,6) · 1872/2836 platform düz (%66,0) · 25/2836 hareketli (%0,9) · 6 engel tipi + | YAMA (üreteç ayarı): kurs üreteci kurs başına en az iki tür karıştırmalı ve ilerledikçe tip sayısını artırmalı (dünya 0-1: 1 tip, dünya 2-4: 2 tip, dü |
| ses | **agir** | Ses kapıları yeşil ama kırık olan %87,5'i hiç yoklamıyor. audio_check.gd ve music_check.gd yalnız clampi'nin geçerli olduğu 0-3 aralığındaki dünyaları sınıyor (kurs 0, 2, 12, 22, 24, 35) — yani eşlemenin çöktüğü dünya 4- | `tests/music_check.gd:22-35 — _m.select_course(22) → tumble_sky bekleniyor (dünya 2) · sele` | 43 test dosyası var; ses eşlemesini sınayan 2 test toplam 6 kurs yokluyor = 320'nin %1,9'u. Test edilen en yük | YAMA: her iki test de dünya indeksini 0..31 üzerinde dolaşmalı ve her dünya için (a) müzik dosyasının dünya adıyla uyumlu olduğunu, (b) ambiyansın ben |
| ses | **orta** | Ses karma hiyerarşisi hiçbir dosyada tanımlı değil: default_bus_layout.tres yok, project.godot'ta bus ayarı yok. Bus'lar çalışma anında kodla yaratılıyor. Karma değerleri beş ayrı yere dağılmış ve birbirini tutmuyor: oyu | `find . -name 'default_bus_layout*' → sonuç yok (depo genelinde de yok). grep 'bus_layout' ` | 0 bus layout dosyası, 2 çalışma-anı bus, 5 ayrı dosyada 5 farklı sabit seviye. Menü-oyun müzik dikişi 2 dB. Zı | YAMA: default_bus_layout.tres oluştur (Master → Music, SFX, Vox, Amb), tüm sabit dB değerlerini o dosyaya taşı, koddaki ham volume_db atamalarını sil. |
| ses | **orta** | Varyant havuzları üretilmiş ama bağlanmamış. 21 sfx dosyasının yalnız 5'i, 6 jingle'ın yalnız 2'si koddan referanslanıyor; _v1/_v2 perde türevleri (12 sfx + 4 jingle = 16 dosya) hiçbir yerde yüklenmiyor. Vokal tarafında  | `grep -rhoE 'res://assets/audio/[...]' --include='*.gd' scripts addons → sfx'ten yalnız imp` | sfx 16/21 ölü (%76) · jingle 4/6 ölü (%67) · vokal 8/13 ölü (%62). Toplam 53 ses dosyasının 28'i (%53) hiç çal | YAMA: zıplama ve çarpma vokallerini player_tumble.gd'deki mevcut çağrı noktalarına bağla (jump: satır 393 force_state("jump") yanına, hit: satır 366 o |
| arayuz | **orta** | Theme kaynağı kullanılmıyor — hiçbir Control'e theme atanmıyor, her şey 52 theme_override çağrısıyla kuruluyor. Bunun sonucu: iki ayrı vurgu rengi (menü kabuğu altın #FFC857, oyun içi düğmeler mercan #FF6B57), dört ayrı  | `grep -rn '\.theme\s*=' --include='*.gd' scripts addons → sonuç yok. grep -rn 'add_theme_.*` | 0 Theme kaynağı · 52 override · 2 vurgu rengi · 4 panel zemini (alfa 0,88-0,97 arası, 3 farklı ton) · 3 kontur | YAMA: tek bir tumble.theme kaynağı üret, panel/düğme/etiket stillerini oraya koy, 52 override'ı 1 theme atamasına indir. Vurgu rengi TEK olmalı — hang |
| animasyon | **orta** | Ortak animasyon zamanlama sabiti yok. 12 create_tween çağrısı 7 dosyaya dağılmış; kullanılan süre 13 farklı değer, easing 6 farklı TRANS/EASE kombinasyonu. Aynı işi yapan iki panel açılışı bile farklı: main.gd paneli 0,2 | `grep -rn 'create_tween' --include='*.gd' scripts addons / wc -l → 12 (main.gd 3, game_shel` | 12 tween · 14 farklı süre · 6 easing kombinasyonu · 0 ortak sabit dosyası · 0 AnimationTree · 1 karışım süresi | YAMA: addons/umuty_engine/scripts/anim_kit.gd zaten var ama bu oyunda yalnız preload ediliyor (player_tumble.gd:80), hareket sabitleri oradan gelmiyor |
| animasyon | **orta** | Sahne 572 görünmez mesh düğümü taşıyor. Humans_Master.glb (10,3 MB) 11 karakter × 4 parça yuvasını tek dosyada tutuyor; HumanRig karışım seçiminden sonra kullanılmayan parçaları gizliyor ama düğümler ağaçta kalıyor. 13 f | `Çalışma anı ölçümü: OYUNCU RIG: gorunur mesh=4 (stilize=4) gizli mesh=44 toplam=48. Sahne ` | 849 MeshInstance3D'nin 572'si (%67,4) görünmez. Oyuncu rigi başına 48 düğümün 44'ü (%91,7) gizli. | YAMA: HumanRig.attach seçilmeyen parçaları hide() yerine queue_free() ile silmeli (ya da kullanılan parçaları ayrı bir sahneye çıkarmalı). Bu bir GÖRS |
| gorsel | **orta** | Hayalet (rekor koşusu) oyuncudan FARKLI bir rig ailesiyle çiziliyor: oyuncu HumanRig (Quaternius iskeletli insan), hayalet BiboRig (kodla çizilen küre+kapsül gövde). İkisi yan yana koşuyor ve aynı figürün iki kopyası olm | `scripts/main.gd:501 var grig: Node3D = BiboRig.attach(_ghost_rig, "character-a", 1.15) · s` | Aynı karede 2 rig ailesi, ölçek farkı 1,15 vs 1,05 (%9,5). Hayalet yalnız rekor varken görünür (main.gd:498 _g | YAMA: hayaleti de HUMAN_RIG.attach ile kur, mevcut saydam/unshaded malzeme geçersiz kılmasını aynen uygula. ~6 satır. Desen taraması: 'bir rig ailesin |

**En kötü üç:**

1. 32 DÜNYA, 4 SES/REPLİK EŞLEMESİ — apply_world ve INTRO_LINES hâlâ eski 4 dünyalık tabloda clampi(w,0,3) ile çalışıyor. Çalışma anında doğrulandı: kurs 200 'ÇÖL — GÜNDÜZ' gece müziği (tumble_night.mp3) + cırcır böceği ambiyansı + 'BÜYÜK FİNAL KOKUYOR!' repliğiyle açılıyor. 320 kursun 280'inde (%87,5) ses, 300'ünde (%93,75) replik dünyayla çelişiyor. Oyuncunun ilk 40 kurstan sonra gördüğü her şey yanlış atmosferde. Kanıt: scripts/main.gd:529, 552-555; çalışma anı çıktısı.
2. ZIPLAMA OYUNUNDA ZIPLAMA ANİMASYONU YOK — Humans_Master.glb'nin 24 klibi arasında 'Jump' bulunmuyor; human_rig.gd:252-264'teki sessiz yedek zıplamayı, düşüşü ve bitiriş kutlamasını Idle'a düşürüyor. Çalışma anında doğrulandı: jump→Idle, fall→Idle, cheer_dance→Idle. Oyunun tek fiili ve üç duygusal anı aynı ayakta duruş. Karakter paketi (dövüş odaklı: 24 klibin 11'i silah/yumruk/tekme) bu oyun için baştan yanlış seçilmiş.
3. KÜRATÖRLÜK DEĞİL TOPLU İNDİRME — 568 glb'nin 563'ü (%99,1 dosya, 9,2 MB) hiç yüklenmiyor; parkur çeşitliliği için indirilen 228 castle+platformer modeli sıfır referanslı; 8 isimli biyom (ÇATILAR'dan VOLKAN'a) tek bir banliyö evi, iki çim ağacı ve bir karton kutuyla kuruluyor. Dünyaya bağlı model seçimi kodda 0 satır. Kanıt: grep 'res://assets/models' → 5 yol; scripts/main.gd:1162, 1179, 1094.

## card-royale — karar: **agir_revizyon**

56 oyunu tek uygulamada toplayan, 22.897 satır GDScript'lik, resim varlığı OLMAYAN (kartlar card_art.gd içinde _draw ile çiziliyor) prosedürel bir kart motoru. Çekirdek güçlü: CardArt 881 satır, 8 kart yüzü biçimi, 48 tema, 8 salon, 120 kart arkası, 5 dil, ortak PUNTO punto merdiveni. Sorun sahibin dediği yerde: TEK TEK PARÇALAR DEĞİL, ARALARINDAKİ BAĞ. Ölçüldü — uygulamada tek bir .tres/.theme kaynağı YOK (0 adet), 199 ham theme_override var; 381 benzersiz hex renk (tema kataloğu hariç 142, algısal ayırt edilebilen yalnız 91) ve bunların içinde EV PALETİNDEN BAĞIMSIZ ikinci bir aile (flatuicolors tipi 28 renk, 17 dosya) dolaşıyor; 56 oyunun 12'si (BattleView+CcgView) oyuncunun açtığı 48 temayı kodla SİLİYOR (battle_view.gd:63); 3 ayrı kart çizim dili, 5 ayrı düğme reçetesi (3'ünde basılma tepkisi sıfır), 2 ayrı HUD yerleşimi (başlık y=34 ile y=1064) var; 166 ses dosyasının yalnız 19'u (%11,4) kodda geçiyor ve bir KART oyununda Kenney Casino Audio paketinin 55 kart/jeton sesi SIFIR kez çağrılıyor — kart koyma sesi arayüz onay bipi; 45 tween çağrısının 23'ü eğrisiz (doğrusal), 22 farklı süre, ortak animasyon sabiti dosyası yok; 56 oyunun 56'sında boşta (idle) animasyon yok. Bütünlüğü taşıyacak ortak altyapı depoda ZATEN VAR ama bağlı değil: addons/umuty_engine'deki 20 modülün 13'ü bu oyunda 0 referans.


**Varlık envanteri:** 3B VARLIK: 0 glb (bu oyun 2B/prosedürel). OYUNA GİREN RESİM VARLIĞI: pratikte 0 — 149 png'nin 114'ü docs/screenshots, 21'i store/screenshots (ikisi de export exclude_filter ile dışlanmış), kalan 12'si yalnız marka: icon.png + assets/branding/{icon_192,icon_512,icon_1024,icon_adaptive_bg/fg/mono,acilis,feature_1024x500}.png. Yani assets/LICENSES/README.md'nin "Card art — 100% ORIGINAL, procedural, no third-party images" iddiası DOĞRULANDI. · YAZI TİPİ: 3 ttf / 2 metin ailesi — Sora (OFL, kart indeksleri, card_art.gd:232) ve Space Grotesk (OFL, tüm arayüz, 5 ayrı dosyada aynı _weighted(...,640) kopyası) + UmutySymbols (ikon yedeği). · SES: 166 dosya / 13,81 MB, DÖRT AYRI KAYNAK AİLESİ — (1) Kevin MacLeod CC-BY 4 mp3 (12,06 MB; "Fireflies and Stardust", "Thinking Music", "Marty Gots a Plan", "Casa Bossa Nova"), (2) Kenney Interface Sounds 106 ogg (assets/audio/ui 6 + ui2 100), (3) Kenney Casino Audio 55 ogg (assets/audio/casino), (4) Kenney NES jingle 1 ogg. Kodda referanslanan: 19/166 = %11,4. Ölü: 147 dosya / 1,65 MB ve export_filter="all_resources" olduğu için APK'ya giriyorlar. · ORTAK KOD KİTAPLIĞI: addons/umuty_engine 20 modül — yalnız ui_kit (29 kullanım) ve ad_bus (19) bağlı; anim_kit, ses_katmani, surface_kit, fx_library, value_scale, time_fx, anim_lod, frame_grade, icerik_db, ekonomi, iap_bus, gorev_zinciri, zaman_kapisi = 0 referans. · PAYLAŞILAN KAYNAK DOSYASI: .tres/.theme/default_bus_layout.tres → HEPSİ SIFIR.


**Gerekçe:** KÖKTEN YENİDEN DEĞİL, çünkü çekirdek gerçekten iyi ve ölçülebilir şekilde çalışıyor: card_art.gd 881 satırlık prosedürel kart çizici 8 okunurluk odaklı yüz biçimi ve 112 px LOD eşiğiyle düşünülmüş; ThemeStore 48 tema × 8 salon × 120 arka üretiyor ve solitaire ailesinde (13 oyun, 57 karenin 44'ü) tutarlı tek bir yeşil çuha dili kuruyor; loc.gd 2.733 satırla 5 dil taşıyor; hub ekranı (docs/qa/baselines/card-royale__Main.png) zaten tek bir görsel dilde. Klondike karesi yayına hazır görünüyor. Bunu atmak 22.897 satırın çalışan kısmını çöpe atmak olur.

YAMA DA YETMEZ, çünkü ölçülen kusurların tamamı aynı tek nedenden geliyor ve o neden bir hata değil, bir EKSİK DOSYA sınıfı: depoda palet, punto, kutu merdiveni, hareket merdiveni, ses-anlam tablosu ve bus düzeni için TEK BİR kaynak dosyası yok (.tres 0, .theme 0, default_bus_layout.tres 0). Bu yüzden 142 renk, 10 yarıçap, 22 tween süresi, 5 düğme reçetesi ve 7 ses olayı 60 ayrı dosyada bağımsız doğmuş. Dosyalar yazılmadan yapılacak her düzeltme 61'inci bağımsız parçayı üretir — nitekim dosyaların kendi yorumları bunu itiraf ediyor (blackjack_view.gd:266 "bu yardımcı ortak CardGameBase.button()'ın KOPYASI", card_game_base.gd:231 "bu satır eksikti → 27 oyunun TÜM butonları tıklamaya cevap vermiyordu").

AĞIR REVİZYONUN KAPSAMI ve sırası (ölçülen büyüklükleriyle):
1) Karar dosyaları yazılır — palet (142 renk → ≤24 belirteç), punto (PUNTO zaten var, 10 ham sayı ona çekilir), kutu merdiveni (10 yarıçap → 5), hareket merdiveni (22 süre → 5-6, 23 eğrisiz çağrı doldurulur), ses-anlam tablosu (7 olay → ~18 olay, olay başına tek hedef dB), default_bus_layout.tres.
2) BattleView/CcgView ailesi (12 oyun) ThemeStore'a ve CardArt'a bağlanır — battle_view.gd:63'teki felt silme kaldırılır, BattleArt'ın 26 sabit rengi tema değişkenlerine türetilir. Bu kalem tek başına "yeniden yapım"dır ve flatuicolors ailesinin 28 rengini uygulamadan çıkarır.
3) Ses bankası Kenney Casino Audio'ya taşınır (55 kullanılmayan ogg devreye girer, 147 ölü dosyanın geri kalanı silinir, 1,65 MB APK'dan düşer), 105 elle yazılmış vol_db/pitch değeri tablodan okunur, GAME_FAMILY 47→56 tamamlanır.
4) Üç yardımcı düğme kopyası ve 5 _weighted kopyası tek fonksiyona indirilir; tek Theme kaynağı kurulur; HUD şeridi tek yerden tanımlanır (başlık 1030 px'lik konum farkı kapanır).
5) Ortak boşta-hareket katmanı eklenir (bugün 56/56 oyunda 0).

Kapsam tahmini: dokunulacak dosya ~60 (65 renkli dosya ∪ 36 ölçek dosyası ∪ 17 Flat-UI dosyası), yeni kaynak dosya ~8, silinecek ölü varlık 147. Oyun MANTIĞI (kural motorları, 56 oyunun kuralları, rummy/poker/trick çekirdekleri) hiç ellenmez — bu yüzden "kökten yeniden" değil, "ağır revizyon".


| eksen | şiddet | bulgu | kanıt | ölçüm | çözüm |
|---|---|---|---|---|---|
| gorsel | **kokten** | Tema sistemi 56 oyunun 12'sinde tamamen kapalı: BattleView.battle_bg() ortak çerçevenin ThemeStore'lu feltini kod ile siliyor, BattleArt da sabit palet kullanıyor. Oyuncu 48 temadan birini açıp kuşanıyor, 12 oyunda hiçbi | `scripts/core/battle_view.gd:63-65 → 'for c in get_children(): if c is ColorRect: c.queue_f` | 57 QA karesinin baskın ton kovası ölçüldü (48px küçültme, HLS, doygunluk>0.18): 44 kare 120° (yeşil çuha), 13  | yeniden yapım: battle/CCG ailesinin zemin+kart katmanı ThemeStore'a bağlanmalı. Yama yetmez çünkü BattleArt'ın 26 sabit rengi tema değişkenlerine karş |
| gorsel | **kokten** | Aynı uygulamada iki bağımsız palet ailesi dolaşıyor: ev paleti (sıcak krem/altın/yeşil) ve CCG/savaş oyunlarına kopyalanmış flatuicolors tipi doymuş palet. Hiçbir palet dosyası yok. | `grep -rlE '#(C0392B/8E44AD/2E86C1/F1C40F/E67E22/16A085/2ECC71/34495E/2C3E50/7B241C/922B21/` | Depoda 381 benzersiz hex renk; tema kataloğu (theme_store.gd 229, kart_arkalari.json 18) hariç 142 benzersiz r | yama yetmez: tek bir palet kaynağı (renk belirteçleri) kurulup 142 renk ≤24 belirtece indirilmeli, CCG havuzlarının renk alanı yeniden türetilmeli. |
| gorsel | **kokten** | Üç ayrı kart çizim dili aynı uygulamada: temalı krem oyun kartı, sabit kahverengi savaş kartı, düz gri CCG kutusu. Oyuncu hub'dan iki oyuna girince iki farklı uygulamadaymış gibi oluyor. | `scripts/core/card_art.gd (881 satır, 8 yüz biçimi, 120 arka, ThemeStore'lu) · scripts/core` | Taban sınıf dağılımı (56 oyun): CardGameBase 22, SolitaireView 13, BattleView 8, TrickGame 5, CcgView 4, Node2 | yeniden yapım: savaş/CCG kartı CardArt'ın üzerine bir katman olarak yeniden kurulmalı (çerçeve+arka+yüz CardArt'tan, ikon+istatistik üstte). Aksi hald |
| ses | **kokten** | Bir KART oyununda kart sesi yok. Kart koyma/çevirme/dağıtma sesleri Kenney Interface Sounds'un arayüz bip'lerinden türetilmiş; tam bu iş için indirilmiş Kenney Casino Audio paketinin 55 kart/jeton sesi (card-shuffle, car | `grep -rho 'res://assets/audio/[^"]*' --include='*.gd' → 19 benzersiz yol. grep -rn 'audio/` | 166 ses dosyasının 19'u (%11,4) kullanılıyor; 147 dosya / 1,65 MB ölü ve paketleniyor. Kullanılmayan casino pa | yeniden yapım: ses-anlam tablosu (olay→örnek ailesi) kurulup kart/jeton olayları casino paketine taşınmalı, NES jingle'ı ailesine uygun kazanma sesler |
| gorsel | **kokten** | Bütünlüğü taşıyacak ortak altyapı depoda zaten var ama card-royale'in %65'i onu kullanmıyor; tutarsızlığın KÖKÜ bu — her dosya kendi küçük sistemini yeniden yazıyor ve kopyalanan kod kusurları da kopyalıyor. | `addons/umuty_engine 20 modül; sıfır referanslı 13: anim_kit, anim_lod, ekonomi, frame_grad` | 20 ortak modülün 13'ü (%65) 0 referans. UiKit 29 kullanımın 24'ü yalnız PUNTO sözlüğü; biçim katmanı (panel_st | yeniden yapım: önce karar dosyaları (palet, punto, kutu merdiveni, hareket merdiveni, ses-anlam tablosu, bus düzeni) yazılır, SONRA 56 oyun bunlara ba |
| gorsel | **agir** | Kart dünya ölçeği merdivensiz: 18 farklı kart genişliği. Prosedürel çizicinin 'zengin detay' eşiği (112 px) boyut bildirimlerinin %81'ini dışarıda bırakıyor, yani kâğıt dokusu/iç cetvel/figür oyunların çoğunda HİÇ çizilm | `36 dosya kart boyu bildiriyor; 50,0 (bosluklar_view.gd:6) → 150,0 (memory_view.gd:8). card` | 18 benzersiz genişlik (50/62/64/76/78/80/84/88/92/96/100/108/122/128/130/132/140/150) = 3,0× yayılım. ≥112 px  | yama: 18 genişlik 4-5 basamaklı bir ölçek merdivenine indirilir, kenar/yarıçap/gölge w'ye oranlanır, LOD eşiği merdivenin basamaklarına hizalanır. |
| arayuz | **agir** | Tek bir Theme kaynağı yok; her kutu elle. Beş ayrı düğme reçetesi var ve üçünde basılma durumu normal durumla AYNI StyleBox — yani uygulamanın en çok basılan düğmeleri dokunmaya hiç tepki vermiyor, CCG ailesinin düğmeler | `0 adet .tres/.theme dosyası (find -name '*.tres' -o -name '*.theme' → boş). 199 add_theme_` | 5 düğme reçetesi; 3'ünde basılma geri bildirimi 0 px. Köşe yarıçapı 10 ayrı değer kullanılmış (11,12,14,16,18, | yama + küçük yeniden yapım: tek bir Theme kaynağı (.tres) + UiKit'in kutu merdiveni zorunlu kılınır; dört kopya düğme yardımcısı tek fonksiyona indiri |
| arayuz | **agir** | HUD iki ayrı yerleşime bölünmüş: solitaire ailesinde oyun adı EKRANIN ALTINDA küçük ve altın, diğer 43 oyunda EKRANIN ÜSTÜNDE büyük ve krem. MENÜ düğmesi de iki ayrı yerde ve iki ayrı boyutta. | `scripts/core/card_game_base.gd:66-74 → position Vector2(0,34), font_size UiKit.PUNTO['pane` | Başlık Y farkı 1030 px (1280 px tasarım kutusunun %80,5'i), punto farkı 16 (46 vs 30), iki ayrı renk. MENÜ düğ | yama: tek bir HUD şeridi (başlık + istatistik + eylem çubuğu) tanımlanıp iki taban sınıfın ikisi de ona bağlanır; konum/punto/renk tek yerden gelir. |
| ses | **agir** | Karma tablosu yok: aynı olay her oyunda elle uydurulmuş farklı seviye ve perdeyle çalınıyor; üstelik çeşitlilik havuzlarının İÇİNDE bile ses seviyesi ve süresi tutarsız — juice.gd kendi yazdığı kabul ölçütünü kendi havuz | `grep -rho 'juice\.play([^)]*)': place → 5 ayrı vol_db (-3/-4/-5/-6/varsayılan 0) ve 11 ayr` | Havuz içi yayılım: place 3,6 dB seviye + 1,86× süre; deal 2,5 dB. Olaylar arası: stock↔invalid 8,3 dB. Müzik:  | yama: default_bus_layout.tres + olay başına tek hedef seviye tablosu; örnekler ffmpeg ile ±1 dB bandına normalize edilir, 105 çağrı noktasındaki elle  |
| animasyon | **agir** | Ortak hareket dilbilgisi yok: 45 tween çağrısında 22 farklı süre ve 9 TRANS/EASE kombinasyonu var, üstelik 23 çağrıda hiç eğri verilmemiş (Godot varsayılanı doğrusal). Yani hareketin yarısı yumuşatılmış, yarısı mekanik.  | `Süreler: 0.02/0.04/0.05/0.08/0.09/0.10/0.12/0.15/0.16/0.20/0.22/0.26/0.28/0.30/0.34/0.40/0` | 45 çağrı noktası, 22 benzersiz süre, 9 trans/ease kombinasyonu, 23/45 (%51,1) eğrisiz. Ortak animasyon sabiti  | yama: 5-6 basamaklı süre merdiveni (ör. 80/120/180/260/400 ms) + 3 eğri rolü (giriş/çıkış/vurgu) tek dosyada tanımlanır, 45 çağrı ona bağlanır; eğrisi |
| animasyon | **agir** | Boşta (idle) animasyon 56 oyunun 56'sında yok. Oyuncu dokunmayı bıraktığı anda ekran tamamen donuyor; rakip (Solitaire Grand Harvest) sürekli ortam hareketi gösteriyor. | `grep 'func _process/func _physics_process' → oyun tarafında 6 adet: solitaire_view.gd:554 ` | 56/56 oyunda kart/masa/HUD için boşta hareket = 0. Döngüsel hareketi olan düğüm sayısı: 1 (ThreatGlow) ve yaln | yeniden yapım değil ama yeni iş: ortak bir 'nefes' katmanı (seçili kartta ±%1,5 ölçek 2,4 s, çuhada çok yavaş ışık kayması, stok destesinde hafif salı |
| ses | **orta** | 56 oyunun 9'u müzik ailesi tablosunda yok ve sessizce 'casual' lounge parçasına düşüyor — dosyanın kendi yorumu bu tuzağı yazmış ama tablo 47'de kalmış. | `scripts/systems/audio_bus.gd:18-42 GAME_FAMILY. Eşleşmeyenler: baccarat, blackjack, crazye` | GAME_FAMILY 47 giriş · scripts/games altında 56 klasör → 9 oyun (%16,1) yanlış aile. Dağılım: solitaire 18, ba | yama: oyun kayıt tablosu tek kaynağa bağlanır (hub kataloğu + müzik ailesi aynı dosyadan okunur), eşleşmeyen anahtar derleme zamanı hatası olur. |
| icerik | **orta** | İçerik hacmi gerçek ama derinlik 22× dalgalanıyor ve kozmetik ekonomi içeriğin kendisiyle uyumsuz: son kart arkası, uygulamada kazanılabilecek TÜM rozetin %85'ini istiyor. | `Oyun başına satır: 27 (scripts/games/siraduellosu — 8 kartlık POOL + 3 override) … 591 (sc` | 56 oyun / 7 taban sınıf; satır yayılımı 27-591 = 21,9×; 22 oyun 150 satırın altında. İçerik: 48 tema + 8 salon | yama: rozet eğrisi gerçek üst sınıra (280) göre yeniden ölçeklenir; 22 ince oyuna ya ikinci bir kural ekseni verilir ya da aile içinde varyant olarak  |

**En kötü üç:**

1. Tema sistemi 12 oyunda KODLA KAPATILIYOR (battle_view.gd:63 felti queue_free ediyor; battle_view/battle_art/ccg_view'da ThemeStore referansı 0). 57 QA karesinin 13'ünde (%22,8) 48 temanın hiçbiri görünmüyor, bu karelerde açık piksel oranı tam 0,0%. Oyuncu 2.800 galibiyetle açtığı kozmetiği oyunların dörtte birinde göremiyor — bu, hem içerik ekonomisini hem görsel kimliği aynı anda yıkıyor.
2. KART OYUNUNUN KART SESİ YOK. 166 ses dosyasının yalnız 19'u (%11,4) kodda geçiyor; tam bu iş için indirilmiş Kenney Casino Audio'nun 55 kart/jeton sesi (card-shuffle, card-place×4, card-slide×8, chips-stack×6) SIFIR kez çağrılıyor ama APK'ya giriyor. 'Kart koydum' sesi bir arayüz onay bipi (ui/confirmation_001). 56 oyunun tamamı için toplam 7 ses olayı ve 16 kazanmada tek bir NES jingle'ı var. Üstelik aynı olay oyundan oyuna 5 ayrı seviye/11 ayrı perdeyle çalınıyor, havuzun içinde 3,6 dB ve 1,86× süre yayılımı var.
3. TEK KAYNAK DOSYASI YOK, 199 ham override VAR. 0 adet .tres/.theme/default_bus_layout; 381 benzersiz hex renk (katalog hariç 142, algısal ayırt edilebilen 91 → 51'i kaza kopyası); 10 ayrı köşe yarıçapı, 5 ayrı düğme reçetesi (3'ünde basılma tepkisi 0 px), 2 ayrı HUD yerleşimi (başlık y=34 vs y=1064), 22 ayrı tween süresi ve 45 tween'in 23'ü eğrisiz. Ortak altyapı depoda duruyor ama 20 modülün 13'ü bu oyunda 0 referans. Sahibin 'her parça bağımsız' teşhisinin sayısal karşılığı tam olarak budur.

## night-hunt — karar: **agir_revizyon**

night-hunt'ın tutarsızlığı diğer yedi oyundan FARKLI bir kökten geliyor: bu oyunda karıştırılmış CC0 paketi YOK (assets/LICENSES/README.md: "bu oyunda üçüncü taraf varlık YOK"; 0 glb, 0 oyun-içi png, 16 .ogg'un tamamı tek bir DSP betiğinden). Yani "her varlık ayrı bir aileden" teşhisi burada varlık düzeyinde geçersiz — tutarsızlık KODUN İÇİNDE üretilmiş. Ölçülenler: 140 benzersiz sabit renk ifadesi (87 hex + 53 sayısal), 0 adet .tres/.theme/.material kaynağı, 0 Theme, 59 theme_override; tek bir renk/tip/hareket sözleşme dosyası yok. Üstüne iki AYRI makine üretimi renk çarkı (24 düşman × 15° hue, 24 yetenek × 6 hue) kodun el yazması paletiyle hiç kesişmiyor. İçerik tarafında sayılar gerçek değil: 24 silahın 22'si oyuncuya hiç ulaşmıyor (nh_silah_1/2 okunuyor ama depoda hiçbir yerde yazılmıyor), 24 düşmanın `davranis`/`olcek`/`zayif_eksen`/`aile` alanlarının HİÇBİRİ okunmuyor, 3 düşman ailesinin biri (hayalet, 8 kayıt) hiç çizilmiyor. Seste bus mimarisi yok, her olay için tam 1 dosya var (0 varyant) ve 10,5 sn'lik ortam döngüsünün dikişi dosyanın kendi p99.9 komşu-örnek farkının 44 katı. Animasyonda AnimationPlayer/AnimationTree/Skeleton2D sıfır; 6 çizim sınıfının 5'inde idle yok. Son olarak oyunun adı Night Hunt ama mağazadaki 6 karenin HİÇBİRİ gece değil ve 4 Türkçe kare birbirinden yalnız %2,1–3,6 piksel farkıyla ayrılıyor.


**Varlık envanteri:** TEK KAYNAK AİLESİ — bu oyun bir "paket karışımı" değil. assets/LICENSES/README.md (2026-08-13 denetimi): "bu oyunda üçüncü taraf varlık YOK". Doğruladım: `find assets -type f` toplam 48 dosya. Dağılım: (1) 16 adet .ogg — hepsi /Volumes/ZA/Umuty/scripts/generate_night_hunt_audio.py tarafından üretilmiş, tek DSP ailesi (noise+env+sweep+growl, 348 satır), üretici dosya adlarıyla birebir eşleşiyor; (2) 8 adet marka .png (yalnız ikon/açılış/mağaza görseli — oyun içinde kullanılmıyor); (3) 2 yazı tipi: assets/fonts/oswald/Oswald-Medium.ttf (OFL) + assets/fonts/umutysymbols/UmutySymbols.ttf (OFL). 3B model: 0 glb. Oyun-içi doku: 0. Müzik bestecisi: 0 — Kevin MacLeod parçası yok, hiçbir müzik parçası yok; "müzik" yerine 10,5 sn'lik tek bir gece_ortam.ogg döngüsü var. SFX paketi: 0 (Kenney yok). Tüm görsel kodda: scripts/systems/{backdrop,terrain_art,lighting}.gd + scripts/entities/{player_art,limb_art,barrel_art,spark}.gd içinde _draw() ile. SONUÇ: karışan şey varlık ailesi değil, KOD İÇİNDEKİ SÖZLEŞME AİLELERİ — 140 sabit renk, 2 makine üretimi renk çarkı (dusmanlar.json + yetenekler.json), 2 ayrı tip ölçeği (UiKit.TYPE_* ve UiKit.PUNTO) + 5 ham draw_string puntosu, 4 ayrı düğme geometrisi, 4 ayrı StyleBox tanım yeri. Ayrıca paylaşılan motorun (addons/umuty_engine, 4333 satır) 2586 satırı (%59,7) bu oyunda ölü — ses karma katmanı ses_katmani.gd dahil.


**Gerekçe:** KÖKTEN YENİDEN DEĞİL, çünkü atılacak olan şey iyi: 13.903 satırın omurgası sağlam ve test edilmiş. Aktif ragdoll (ragdoll.gd, 507 satır — kinematik gövde + fizik uzuvlar, uzuv bazlı hasar, sönümleme ve eklem sertliği ölçülerek ayarlanmış), dalga/gece döngüsü, 24 testlik kapı seti (tests/, 29 dosya) ve kod-çizimli sanatın sıfır lisans riski taşıyan yapısı korunmaya değer. Üstelik night-hunt'ın tutarsızlığı diğer yedi oyundan farklı olarak KARIŞIK VARLIK PAKETİNDEN GELMİYOR — bu oyunda üçüncü taraf varlık yok (0 glb, 0 oyun-içi png, 16 ses tek bir üretici betikten). Yani "varlıkları yeniden küratörle" işi burada yok; atılacak varlık da yok.

YAMA DA YETMEZ, çünkü 15 bulgunun 5'i kökten ve bunların hiçbiri tek satırlık bağlama hatası değil: düzeltilecek olan şeyler ORTADA YOK. Palet dosyası yok (0 .tres), Theme yok, hareket sabitleri yok, bus düzeni yok, hayalet silueti yok, silah seçim ekranı yok, 8 düşman davranışının 7'si yok, ses varyantı yok. Var olmayan bir şey yamalanmaz; yazılması gerekir. Kanıt olarak: 0 .tres kaynağı, 0 Theme, 0 AnimationPlayer, 0 bus ataması, 1,00 varyant/olay, %17 idle kapsaması.

ÖLÇÜLEN İŞ HACMİ. Dokunulacak satır: ~184 Color( çağrısı + 20 font_size yeri + 13 tween_property + 59 theme_override + 4 StyleBox kurulum yeri + 3 sanat dosyası (terrain_art 103, backdrop 166, limb_art 177) + içerik boru hattı (main.gd'de ~6 nokta, ragdoll.gd build imzası) + ses üreticisinde varyant döngüsü + 5 yeni sözleşme dosyası. Kabaca 1.100–1.400 satır dokunulmuş kod ve ~700 satır yeni yapım; 13.903 satırın %10–15'i. Sıfırdan yeniden yazmak 29 test kapısını ve ölçülerek ayarlanmış fiziği çöpe atar, karşılığında hiçbir şey kazandırmaz.

SIRA (bağımlılık sırasına göre, her adımın sonunda ölçülebilir eşik):
1. palet.tres/palet.gd — en çok 24 token; kapı: scripts/ altında 'Color("#' veya 'Color(0.' literali = 0 satır.
2. tip ölçeği birleştirme (UiKit.TYPE_* ile PUNTO tek ölçeğe) + Theme kaynağı; kapı: add_theme_*_override sayısı 59'dan ≤ 10'a, benzersiz köşe yarıçapı 10'dan ≤ 4'e.
3. HUD okunurluk: her HUD grafiği kendi zemininde ≥ 3,0:1 (şu an can 1,39:1, OTO 1,18:1, mermi 2,18:1); gündüz ve gece ayrı ayrı ölçülecek — tek renk iki durumu karşılamıyor.
4. içerik boru hattı: kind←aile, olcek←veri, davranis←durum makinesi, nh_silah_1/2 yazan seçim ekranı; kapı: her JSON alanı için ≥ 1 okuma yeri (şu an dusmanlar.json'un 13 alanından 3'ü okunuyor), erişilebilir silah ≥ 12/24.
5. ses: default_bus_layout.tres + olay başına ≥ 3 varyant + döngü dikişi ≤ 3× p99.9 (şu an 44,3×); etkin yükseklik yayılımı ≤ 6 dB (şu an 10,5 dB).
6. hareket sözleşmesi (5 süre basamağı + rol başına easing) ve idle kanalı; kapı: idle'lı çizim sınıfı ≥ 5/6 (şu an 1/6), varsayılan doğrusal tween oranı ≤ %20 (şu an %80).
7. gündüz paletinin yeniden türetilmesi + mağaza yakalama kapısı: gece faktörü > 0,6, kareler arası fark ≥ %15, kenar yoğunluğu ≥ %4 (şu an en/01-av %2,90 ile geçememiş ama yine de mağazaya girmiş — kapının kendisi de onarılmalı).

Adım 1 ve 2 yapılmadan 3–7 arasındaki hiçbir iş kalıcı olmaz: ortak referans yokken her düzeltme yeni bir sabit doğurur. Bu yüzden iş "ağır revizyon" — mevcut gövdeyi koruyup altına hiç var olmamış beş sözleşme dosyasını koymak.


| eksen | şiddet | bulgu | kanıt | ölçüm | çözüm |
|---|---|---|---|---|---|
| gorsel | **kokten** | Palet dosyası YOK. Renkler 140 ayrı sabit olarak koda gömülü, iki farklı yazımla (hex string ve float demeti) ve hiçbir isimli token yok. Aynı rol için birden çok değer dolaşıyor: beyaz 16 farklı alfa ile, 'koyu panel ze | `find . -name '*.tres' -o -name '*.theme' -o -name '*.material' (.godot/build/android hariç` | 140 benzersiz sabit renk / 0 palet kaynağı. 87 hex'in 39'u tek bir hue kovasında (30–59°, kehribar ailesi) — y | YENİDEN YAPIM. games/night-hunt/data/palet.tres (veya palet.gd const sözlüğü) oluşturulacak; en çok 24 isimli token (gece_gok_ust/alt, zemin_yuzey/gov |
| gorsel | **kokten** | Üç düşman ailesinden biri hiç çizilmiyor ve siluet, kaydın kendi ailesinden DEĞİL, gece oranından seçiliyor. Yani adı 'Hayalet Tank' olan, ton_hex'i hayalet ailesinden gelen bir düşman ekranda kurtadam ya da vampir olara | `scripts/entities/limb_art.gd:15 `enum Kind { VAMPIR, KURTADAM }` — iki değer. grep -rn 'ha` | 3 aile tanımlı (kurt 8, vampir 8, hayalet 8 kayıt), 2 siluet kodlanmış → 24 düşmanın 8'i (%33) hiçbir zaman ke | YAMA + YENİDEN YAPIM karışık. Bağlama hatası yama (main.gd:460'ı `e.kind = AILE_KIND[kayit.aile]` yapmak tek satır). Ama 'hayalet' siluetinin KENDİSİ  |
| arayuz | **kokten** | Can çubuğu — oyunun en kritik okumalı öğesi — kendi gökyüzüne karşı 1,39:1 kontrastta; deponun kendi ölçütü 3,0:1 ve bu ölçüt başka bir oyunda zaten uygulanmış durumda. Üstelik kullanılan yeşil (#4CAF50) Material Design  | `scripts/ui/hud.gd:125 `ct = Color("#F2C230").lerp(Color("#4CAF50"), ...)`. Ölçüm (games/ni` | Can 1,39:1 (ölçütün %46'sı), OTO dolgusu 1,18:1 (%39), mermi 2,18:1 (%73). Üçü de 3,0:1 altında. Grafik ölçütü | YENİDEN YAPIM (küçük ama yapısal). Üç şey birden gerekiyor: (1) #4CAF50 paletten atılıp oyunun kendi 'sağlıklı' tonuyla değiştirilmeli; (2) her HUD öğ |
| icerik | **kokten** | 24 silahın 22'si oyuncuya hiç ulaşmıyor. Kayıt anahtarları `nh_silah_1` ve `nh_silah_2` okunuyor ama depoda HİÇBİR yerde yazılmıyor ve silah seçim ekranı yok; varsayılan seçici her zaman katalog sırasının ilk iki farklı  | `scripts/main.gd:185-186 `var _bir := String(SaveBus.get_value("nh_silah_1", ""))` / `nh_si` | 24 silahtan 2'si erişilebilir (%8,3). 8 aile × 3 kademenin 6 ailesi hiç görülmüyor. 'acilis_dalga' kademeleri  | YENİDEN YAPIM. Koşu öncesi silah seçim ekranı yok — yazılması gerekiyor (HUD'da menü hiç yok; hud.gd:177 notu 'bu oyunda duraklatma menüsü ya da herha |
| icerik | **kokten** | 24 düşmanın davranış çeşitliliği tamamen ölü: `davranis` (8 farklı değer), `zayif_eksen` (3) ve `aile` (3) alanlarının hiçbiri koda ulaşmıyor. Veride 'bolunen', 'kalkanli', 'patlayan', 'surunen', 'ziplayan', 'zirhli' yaz | `grep -rn '"davranis"\/davranis\/bolunen\/kalkanli\/kosan\/patlayan\/surunen\/ziplayan\/zir` | dusmanlar.json'da 13 alan var, kodda 3'ü okunuyor (%23). Veride 8 davranış sınıfı, oyunda 1 davranış (yürü-tak | YENİDEN YAPIM. Sekiz davranışın her biri ActiveRagdoll için ayrı bir durum makinesi — 'bolunen' ölünce iki küçük düşman doğurur, 'patlayan' temasta _o |
| gorsel | **agir** | Oyunun el yazması paletiyle hiç kesişmeyen İKİ ayrı makine üretimi renk çarkı veride duruyor ve ekrana basılıyor: düşmanlar 15°'lik adımlarla 24 hue'luk tam bir gökkuşağı, yetenekler 6 hue × 4 parlaklık kademesi. Üstelik | `data/content/dusmanlar.json ton_hex: #9E5656(h0) #7A4737(h14) #C6A98B(h31) ... #C68B9A(h34` | Kod paletinin hue histogramı (30° kova): 0°:10, 30°:39, 120°:2, 180°:5, 210°:10, 240°:14, 270°:8, 300°:1, 330° | YENİDEN YAPIM (veri üreticisi + çizim birlikte). tools/content/ altındaki üreticiler düşman/yetenek tonlarını paletten SEÇMELİ (en çok 6 aile rengi ×  |
| gorsel | **agir** | Düşman verisindeki `olcek` alanı (1.0–1.7 arası 6 değer) hiçbir kod tarafından okunmuyor; ragdoll gövde ölçüleri sabit kodlu. 'Tank' ile 'Ergen' ekranda aynı boyda. | `grep -rn 'olcek' --include='*.gd' scripts => 0 eşleşme. scripts/entities/ragdoll.gd:171-18` | 24 düşmanın 12'sinin veride ölçeği 1.6–1.7, yani %60–70 daha büyük olmaları gerekiyor; ekranda 24'ünün de gövd | YAMA yeterli ama tek satır değil: ragdoll.gd:163 build() imzasına `olcek` eklenip spec'teki 6 Vector2 ve 5 eklem konumu çarpılmalı, kütleler olcek^2 i |
| ses | **agir** | Bus mimarisi yok. 15 havuz oynatıcısı + ortam oynatıcısının hiçbirine bus atanmıyor, default_bus_layout.tres yok, project.godot'ta bus ayarı yok. Üstelik deponun paylaşılan ses karma katmanı (ses_katmani.gd, bus parametr | `ls games/night-hunt/default_bus_layout.tres => yok. grep -n 'bus' project.godot => yalnız ` | 0 bus ataması / 16 oynatıcı. 0 bus düzeni kaynağı. Oyuncu müzik ile efekti ayrı kısamıyor; ortam sesi yalnız k | YENİDEN YAPIM (küçük). default_bus_layout.tres: Master > {Muzik, SFX, UI, Ortam}; audio.gd'de havuz SFX'e, _amb Ortam'a gitmeli; Ortam'a patlama tetik |
| ses | **agir** | Her olay için tam BİR dosya var; sıfır varyant. 24 silah 3 atış sesini paylaşıyor, 24 düşmanın tek ölüm sesi ve tek isabet sesi var. Tekdüzeliğe karşı tek savunma rastgele perde kaydırması ve en çok duyulan seste bu yaln | `grep ile her ses adının çağrı yerleri: atis_tabanca/atis_pompali/atis_tufek yalnız veri al` | 15 olay / 15 dosya = 1,00 varyant/olay (hedef sektör normu 3–5). atis_tabanca jitter 0,06 → ±1,01 yarım ton. E | YENİDEN YAPIM (üretici elde, maliyet düşük). scripts/generate_night_hunt_audio.py zaten tohum parametreli (noise(n, seed, ...)); her olay için 3–4 toh |
| ses | **agir** | Tek 'müzik' olan 10,5 saniyelik gece ortam döngüsünün dikişinde duyulur bir tık var: döngü başı/sonu arasındaki örnek atlaması, dosyanın kendi en sert geçişinin 44 katı. Üretici betikte doğru bir çapraz-solma işlevi var  | `ffmpeg ile 44,1 kHz ham çözüm + örnek analizi (gece_ortam.ogg): komşu örnek farkı medyan 0` | Dikiş 0,289 tam ölçek (RMS 0,580 olan bir sinyalde). 10,501 sn'de bir tekrar → 10 dakikalık oturumda 57 tık, 2 | YENİDEN YAPIM. İki iş birden: (1) üretici çıktısını Vorbis kodlayıcı dolgusuna karşı korumak — ya .wav'ı loop_offset ile içe aktarmak ya da dikiş nokt |
| animasyon | **agir** | Ortak hareket sözleşmesi yok ve animasyon neredeyse hiç yok. AnimationPlayer, AnimationTree, Skeleton2D, Bone2D, AnimatedSprite2D, SpriteFrames: hepsi SIFIR. Geriye 9 create_tween kalıyor; 13 tween_property'nin 10'u vars | `grep -rn 'AnimationPlayer\/AnimationTree\/Skeleton2D\/Bone2D\/SpriteFrames\/AnimatedSprite` | 0 AnimationPlayer / 0 AnimationTree / 0 iskelet. 13 tween_property, 11 farklı süre (0,03–0,90 s, oran 30×), 4  | YENİDEN YAPIM. Bir hareket sözleşmesi dosyası gerekiyor: en çok 5 süre basamağı (anlık 0,08 / hızlı 0,16 / normal 0,24 / yavaş 0,40 / nefes 0,90) ve r |
| animasyon | **agir** | Dünyadaki altı çizim sınıfından beşinde idle hareketi yok. Gökyüzü, ay, şehir silueti, zemin, variller ve DÜŞMANLAR tamamen hareketsiz duruyor; tek idle oyuncuda ve o da ±1,6 piksel. | `_process + queue_redraw taraması: scripts/entities/player_art.gd:18-20 (var) ve scripts/en` | 6 çizim sınıfı, 1 idle (%17). Genlik 1,6 px / oyuncu gövde yüksekliği ~60 px = %2,7; frekans 2,4 rad/s = 0,38  | YENİDEN YAPIM. Hareket sözleşmesiyle birlikte her çizim sınıfına bir idle kanalı eklenmeli: düşman nefes (±2–3 px, 0,5 Hz, uzuv hasarıyla düzensizleşe |
| arayuz | **agir** | Theme kaynağı yok; her şey theme_override. Dört ayrı yerde elle StyleBox kuruluyor ve dört farklı köşe yarıçapı çıkıyor — ayrıca paylaşılan UiKit'in KENDİ İÇİNDE iki çelişen tip ölçeği ve altı ayrı yarıçap sabiti var. HU | `grep -rn 'Theme.new\/\.theme\/set_theme' scripts scenes addons => 0. add_theme_*_override ` | 0 Theme kaynağı / 59 override. Köşe yarıçapı: oyunda kullanılan 4 değer (18, 20, 48 ve UiKit üzerinden gelenle | YENİDEN YAPIM. Tek bir tema kaynağı (.tres) + UiKit'teki iki tip ölçeğinin birleştirilmesi + HUD'un canvas yazılarının da aynı ölçekten okuması gereki |
| gorsel | **agir** | Oyunun adı Night Hunt ama mağazadaki altı karenin hiçbiri gece değil; dördü de aynı 1. dalga eğitim karesinin kopyası ve biri aslında kararmış bir oyun-sonu ekranı. Kareler isimlerinin vaat ettiği şeyi göstermiyor. | `Parlaklık histogramı (PIL ile): tr/00-rehber %4,3 koyu / %95,1 orta / ort-parlaklık 0,452;` | 6 karenin 6'sı gündüz (gece faktörü ~0; backdrop.gd:51 gök #2E86C8 → #070518 lerp'inin gündüz ucu). 4 TR kares | YENİDEN YAPIM. İki ayrı iş: (1) mağaza yakalama işi (scripts/run_store_live_capture_jobs.py) kareyi gece faktörü > 0,6 ve dalga ≥ 5 koşullarında almal |
| gorsel | **orta** | Paylaşılan motorun yarıdan fazlası bu oyunda ölü ağırlık, üstelik ölenler arasında tutarlılığı sağlaması gereken modüller var: ses karma katmanı, yüzey kiti, değer ölçeği, animasyon kiti ve FX kütüphanesi. Yani oyun 'ort | `addons/umuty_engine toplam 4333 satır. Gerçekten referans alınanlar: UiKit (class_name, 14` | 2586 / 4333 satır ölü = %59,7. Ölenler arasında tutarlılık altyapısı: ses_katmani.gd (bus'lu müzik katmanlama, | YAMA + karar. Önce karar: bu modüllerin hangileri 2B'ye uygun? fx_library.gd ve surface_kit.gd 3B (Vector3, albedo_color, StandardMaterial3D) — night- |

**En kötü üç:**

1. İÇERİK SAYILARI SAHTE — 24 silahın 22'si (%91,7) oyuncuya hiç ulaşmıyor çünkü nh_silah_1/nh_silah_2 kayıt anahtarları okunuyor ama depoda hiçbir yerde yazılmıyor ve silah seçim ekranı yok (main.gd:185-186; simülasyon: dalga 1/6/13/24'ün dördünde de taşınan çift aynı: nisan_1 + sacma_1). Aynı anda 24 düşmanın `davranis` (8 değer), `olcek` (6 değer), `zayif_eksen` (3) ve `aile` (3) alanlarının HİÇBİRİ okunmuyor; 3 aileden 'hayalet' (8 kayıt) hiç çizilmiyor ve siluet kaydın ailesinden değil gece oranından seçiliyor (main.gd:460). Net sonuç: 'oyunda 24 silah, 24 düşman, 24 dalga tipi, 24 yetenek' diyen içerik tablosu ekranda 2 silah, 2 siluet, 1 davranış ve tek bir gövde ölçüsü olarak çıkıyor.
2. TEK KAYNAK HİÇ YOK — palet, tip ölçeği, hareket sabiti, bus düzeni ve Theme dosyalarının BEŞİ de yok (.tres/.theme/.material sayısı: 0). Yerlerini 140 benzersiz sabit renk (87 hex + 53 float; tek başına kehribar ailesinin 39 el yazması türevi, beyazın 16 farklı alfası, 'koyu panel'in 10 farklı değeri), 59 theme_override, 3 çelişen tip sistemi (UiKit.TYPE_* ile UiKit.PUNTO + 5 ham canvas puntosu), 10 farklı köşe yarıçapı sabiti ve kodla hiç kesişmeyen 2 makine üretimi renk çarkı (24 düşman hue'su 15° adımlarla, 24 yetenek hue'su 6×4) almış. Bu yüzden tutarsızlık rastgele değil YAPISAL: ortak bir referans olmadığı için her yeni çizim kaçınılmaz olarak yeni bir aile kuruyor.
3. OYUNUN KENDİ KİMLİĞİ EKRANDA YOK ve okunurluk kendi ölçütünü geçmiyor — adı Night Hunt olan oyunun mağazadaki 6 karesinin 6'sı da parlak mavi gündüz (ort-parlaklık 0,452–0,457), 4 Türkçe kare birbirinden yalnız %2,1–3,6 piksel farkıyla ayrılıyor (yani 4 farklı sahne değil 1 sahne), en/01-av.png ise %98 koyu ve kenar yoğunluğu %2,90 ile deponun kendi %4 içerik eşiğinin altında kalan bir oyun-sonu karesi. Aynı karede can çubuğu (Material Green 500 #4CAF50, oyunun paletinde başka hiç geçmiyor) kendi gökyüzüne karşı 1,39:1 kontrastta — deponun tests/ikon_dolgu.gd içinde yazılı ölçütü 3,0:1 ve bu ölçütü night-hunt'ta ölçen tek bir test yok. Sesin tarafı da aynı: 0 müzik parçası, tek sürekli katman 10,5 sn'lik bir döngü ve o döngünün dikişi kendi p99.9 komşu-örnek farkının 44 katı (10 dakikada 57 duyulur tık).

## okey-classic — karar: **agir_revizyon**

Okey-classic'in ÇEKİRDEĞİ (kural motoru, bot, per çözücü, 16 varyant, 5 dil, 21 test) sağlam; kırık olan SUNUM KATMANI ve o katman yapısal olarak kırık: depoda tek bir palet, tipografi, hareket, ses-anlam ya da Theme dosyası YOK (0 adet .tres/.theme). Bunun yerine 276 Color() çağrısı / 193 benzersiz hex, 16 ayrı punto, 17 ayrı _draw sınıfı, 9 elle kurulmuş StyleBoxFlat ve 58 add_theme_* override var. En sert kanıt: oyunun kendi 3.0 kontrast eşiği 24 masanın 12'sinde menü başlığında 1.58–2.54:1 ile ÇİĞNENİYOR, ama `tests/skin_test.gd` "296 denetim · 0 sorunlu" diyor — çünkü 296 adayın hiçbiri menü kartı değil. Vurgu rengi 6 pencerede masadan geliyor, 9 çağrı noktasında #FFD166 sabitlenmiş, yuvarlak eylem düğmeleri turuncu sabit, "sıra sende" parlaması yeşil sabit, konfeti 6 renkli sabit liste: aynı anlam için 5 ayrı renk ailesi. Ses tarafında 371 dosya sevk ediliyor, 11'i çalınıyor (%2,96); 8 olay 4 ayrı Kenney paketinden geliyor, spektral merkezleri 224 Hz ile 5744 Hz arasına yayılıyor ve ses her dört uçuş çağrısında görüntüden 280 ms ÖNDE. Animasyon tarafında oyunun kendi malı tek bir create_tween var; AnimationPlayer/AnimationTree/iskelet/idle sıfır — ölçüldü, elin %18-34'ünde ekranda hiçbir piksel kımıldamıyor. İçerik tarafında 24 bot ve 8 kadro yazılmış, `okey_masa` anahtarı hiç YAZILMADIĞI için 21 bot ve 7 kadro oyuncuya hiç görünmüyor.


**Varlık envanteri:** İKİ BOYUTLU OYUN — 0 glb/3B model, 0 oynanış dokusu. Her yüzey kodla çiziliyor (scripts/ui/proc_tex.gd: ahşap/çuha/damask/taş yüzeyi prosedürel).

ÜÇÜNCÜ TARAF PAKET SAYISI = 4, hepsi Kenney, hepsi CC0-1.0 (kanıt: games/okey-classic/assets/LICENSES/README.md). Tek bir üretici — bu oyunun varlık karışımı depodaki 3B oyunlardan (14+ paket) çok daha disiplinli:
  · Kenney Interface Sounds  — assets/audio/ui/      100 ogg
  · Kenney Music Jingles     — assets/audio/jingles/  86 ogg
  · Kenney Impact Sounds     — assets/audio/impact/  130 ogg
  · Kenney Casino Audio      — assets/audio/casino/   55 ogg
  TOPLAM 371 ogg · APK içinde 4.767.729 bayt (4,55 MB) (`unzip -l build/android/okey-classic-debug.apk | grep oggvorbisstr`)
  BESTECİ: YOK. Bu oyunda hiç müzik yok (`grep -rni 'music|müzik' scripts/` → 0 satır). Kevin MacLeod parçaları okey'e hiç girmemiş.

YAZI TİPİ = 2:
  · assets/fonts/bitter/Bitter-SemiBold.ttf (OFL-1.1) — project.godot:49 ile KÜRESEL tema yazı tipi, tek kaynak. Bu depodaki en temiz tipografi kararı.
  · assets/fonts/umutysymbols/UmutySymbols.ttf (4 ayrı Noto OFL yazı tipinden 56 simge birleştirilmiş) — simge yedeği.

GÖRSEL DOSYA = 12 PNG (9 markalama ikonu + 3 mağaza karesi), 0'ı oynanışta kullanılıyor. assets/branding/store/phone_{1,2,3}.png ÜÇÜ DE AYNI DOSYA (md5 fa05b49f4430defa725babb5abed5ed1) ve üçü de APK'ya giriyor (3 × 880.962 bayt = 2,64 MB).

PAYLAŞILAN KAYNAK DOSYASI = 0. Hiç .tres, hiç .theme, hiç .res. Sahne dosyası 1 tane ve 7 satır (scenes/Main.tscn — yalnız bir Node2D + betik). Yani oyunun TAMAMI 78 .gd dosyasında, 14.307 satırda yaşıyor ve hiçbir tasarım kararı veriden gelmiyor.

MOTOR EKLENTİSİ: addons/umuty_engine/scripts/ altında 20 dosya sevk ediliyor, 5'i kullanılıyor (ui_kit, simge_yedegi, safe_area, ad_bus, frame_grade). 15'i hiç referans edilmiyor = 2.662 satır ölü kod (fx_library 426, value_scale 351, gorev_zinciri 264, surface_kit 208, ekonomi 206, varyant 204, anim_kit 143, koleksiyon 138, icerik_db 136, paylasim_karti 128, ses_katmani 120, anim_lod 110, iap_bus 107, time_fx 101, zaman_kapisi 20).


**Gerekçe:** KÖKTEN YENİDEN DEĞİL — çünkü çekirdek ölçülmüş ve sağlam. scripts/core/ (game 574 + meld 465 + bot 498 + variants 167 + tile 82 + deck 64 = 1.850 satır) 16 kural setini, beş kademeli bot merdivenini ve per çözücüyü taşıyor; docs/GDD.md §4'te ölçülmüş bir denge düzeltmesi var (beraberlik %33 → %14,1, Zor/Normal %65,9 → %80,4) ve 200 elin 200'ü sonuçlanıyor (bu oturumda doğrulandı). scripts/systems/loc.gd 1.693 satırla beş dili taşıyor, 21 test dosyası koşuyor. Bu katman atılırsa haftalar gider ve sahibin şikâyetinden hiçbiri çözülmez — şikâyet oynanışla ilgili değil.

YAMA YETMEZ — çünkü kusurlar yerel değil, YAPISAL. Yamalanacak dosya yok: 0 palet, 0 tipografi dosyası, 0 hareket sabiti dosyası, 0 ses-anlam haritası, 0 bus layout, 0 Theme (`find . -name '*.tres' -o -name '*.theme'` → boş). Bu yüzden "bir rengi düzelt" demek 276 Color() çağrısından birini düzeltmek demek; 193 benzersiz hex, 16 punto ve 17 ayrı _draw sınıfı aynı kalır. Kanıt olarak iki örnek: (a) 12/24 masa kontrastı tek tek elle düzeltilse bile 25. masa eklendiğinde kural yine yok, çünkü kuralı tutan dosya yok; (b) UiKit zaten biçim sözleşmesini YAZMIŞ (panel_style, R_PANEL/R_CARD/R_PILL, BORDER, GOLGE merdiveni) ama okey'de 0 kez çağrılıyor — yani "sözleşme yaz" adımı denenmiş ve bağlanmadığı için işe yaramamış.

AĞIR REVİZYON = sunum katmanını beş yeni tek-kaynak dosyasının üstüne yeniden kurmak, çekirdeğe dokunmamak:
  1. PALET — rol → renk + izinli zemin + asgari kontrast; 24 masa ve 8 taş skini buradan TÜRETİLİR, elle yazılmaz. Kabul ölçütü: 24×(menü kartı, çuha, levha, düğme) kombinasyonunun tamamı ≥ 3.0 (metin ≥ 4.5), ve kapı "kaç adayın kaçı ölçüldü" raporlar.
  2. TİPOGRAFİ — tek merdiven + draw_string sarmalayıcısı. Kabul ölçütü: ekranda çizilen benzersiz punto 16 → ≤ 7, merdiven dışı sabit 0.
  3. HAREKET — süre merdiveni (örn. 0,12 / 0,22 / 0,34) + easing rolleri + boşta nefes kuralı. Kabul ölçütü: benzersiz süre 9 → ≤ 4; iki düğme ailesi aynı basılma dilini kullanır; el başına donuk kare süresi 19,6 sn → ≤ 5 sn.
  4. SES-ANLAM — olay → aile → hedef gürlük. Kabul ölçütü: 8 olay tek foley ailesinden; kaynak RMS yayılımı 15,3 dB → ≤ 3 dB; çağrı tarafındaki 8 elle dB ofseti → 0; uçuş sesi tween bitişine bağlı (280 ms → 0); bus 1 → 3.
  5. ARAYÜZ BİÇİMİ — Theme kaynağı + rol tabanlı kutu üreteci. Kabul ölçütü: 58 override → ≤ 10; 17 _draw sınıfı ortak yuvarlak-kutu yardımcısını kullanır.
Yanında üç ucuz bağlama işi: okey_masa seçicisi (21 bot açılır), ton_hex/etiket okunması, 2.733 satır ölü kodun ve 360 ölü sesin export'tan çıkarılması (APK'dan ~4,5 MB ses + 2,64 MB yinelenen mağaza karesi düşer).

Dokunulmayacaklar: scripts/core/*, scripts/systems/{loc,save_game,stats}.gd, data/content/*.json, tests/ içindeki kural/bot testleri. Yani değişen 14.307 satırın yaklaşık 4.400'ü (sunum + ölü kod); kuralın, botun, çevirinin, kaydın tek satırı değişmiyor.


| eksen | şiddet | bulgu | kanıt | ölçüm | çözüm |
|---|---|---|---|---|---|
| gorsel | **kokten** | Menü başlığı 24 masanın 12'sinde okunmuyor — ve oyunun KENDİ kapısı bunu yeşil geçiyor. menu_view.gd:101 kart zeminini Color(felt).darkened(0.42) yapıyor, menu_view.gd:112 başlığı ("OKEY", 52 px) Color(accent) ile yazıyo | `Godot içinde OkeySkins.contrast ile doğrulandı: Erguvan 1.58 · Lavanta 1.61 · Gül Kurusu 1` | 12/24 masa, 1.58–2.54:1; projenin kendi eşiği 3.0, WCAG AA 4.5. Kapı 296 aday ölçüyor, menü kartı bunların 0'ı | YENİDEN YAPIM. Yama yetmez çünkü eksik olan değer değil DOSYA: accent'in hangi zeminlerde kullanılabileceğini söyleyen bir palet sözleşmesi yok. Tek b |
| gorsel | **kokten** | Aynı anlam ("bu seçili / sıra bunda / bu önemli") beş ayrı renk ailesiyle anlatılıyor ve hiçbiri diğerini bilmiyor. Taş seçimi sabit altın, taşın etrafındaki halka masa accent'i, rakip levhasının sıra parlaması sabit yeş | `tile_view.gd:77 Color("#FFD166") · pick_ring.gd:11 Color(accent) (table_view.gd:255 ile ma` | Vurgu rengini masadan alan 6 pencere (table_view, rack_frame, meld_area, pick_ring, self_timer, indicator etik | YENİDEN YAPIM. 276 çağrıyı tek tek yamalamak aynı dağınıklığı farklı değerlerle yeniden üretir. Rol tabanlı tek palet dosyası (vurgu/uyarı/olumlu/nötr |
| icerik | **kokten** | 24 bot kişiliği ve 8 masa kadrosu yazılmış; oyuncu bunların 3'ünü ve 1'ini görebiliyor. `okey_masa` kayıt anahtarı main.gd:52'de OKUNUYOR ama depoda hiçbir yerde YAZILMIYOR — menüdeki "MASA" seçicisi görsel skini (okey_t | ``grep -rn 'okey_masa' --include='*.gd' .` → tek satır: scripts/main.gd:52. menu_view.gd:57` | 21/24 bot (%87,5) ve 7/8 kadro (%87,5) ulaşılamaz. Ulaşılamayan masalar: Çay Bahçesi, Emekli Kulübü, Sahil Kır | YAMA (menüye kadro seçici + _save_prefs'e okey_masa). Ama aynı desen depoda aranmalı: "okunan ama hiç yazılmayan kayıt anahtarı" sınıfı bir sessiz yol |
| icerik | **agir** | botlar.json'da her botun görsel ve sözel kimliği yazılmış, ikisi de hiç okunmuyor; ekrana üç sabit renk çiziliyor. table_view.gd:296 `var tones := ["#C0392E", "#2E6BC0", "#7A4FB0"]` — bu üç renk ayrıca taş mürekkebi pale | ``grep -rn 'ton_hex' --include='*.gd' .` → 0 satır. Alan bazlı sayım: etiket 0 kez, ton_hex` | 24 bot × 4 kullanılmayan alan = 96 yazılmış değer ekrana hiç ulaşmıyor. 24 benzersiz ton_hex (H=4°-322°, S=23- | YAMA (tones dizisini kaldır, kişilikten ton_hex oku). Küçük iş, büyük kazanç — ama kalıcı çözüm "veri dosyasındaki her alan en az bir yerde okunuyor m |
| gorsel | **agir** | Oyunda iki ayrı geometri dilbilgisi yan yana çalışıyor ve ortak dilbilgisi dosyası hiç çağrılmıyor. 17 özel _draw sınıfı yalnız draw_rect kullanıyor (Godot'ta KÖŞESİZ dikdörtgen), Control panelleri ise 22/24/28 px ve hap | ``grep -rhoE 'draw_[a-z_]+\(' scripts / sort / uniq -c` → draw_rect 62 çağrı. Köşe yarıçapı` | 17 _draw sınıfı × 0 yuvarlaklık · 8 StyleBox × 3 farklı yarıçap (22/24/28) + hap. Oyunun ana nesnesi (taş, 62× | YENİDEN YAPIM. draw_rect'ten yuvarlak köşe çıkmaz; 17 sınıfın ortak bir çizim yardımcısına (yuvarlatılmış kutu + kenar bandı + gölge merdiveni) taşınm |
| gorsel | **agir** | Tipografi merdiveni var ama ekranın çoğu onu kullanmıyor: UiKit.PUNTO yedi kademe tanımlıyor, okey bunun beşini kullanıyor ve yanına on bir sabit punto ekliyor. draw_string ailesi (tuval çizimi) merdiveni HİÇ bilmiyor. | `ui_kit.gd:255-258 PUNTO = {title 72, panel_title 46, value 42, body 30, label 26, caption ` | Ekranda fiilen çizilen 16 benzersiz punto: 13,14,15,16,17,18,20,22,24,26,28,30,34,36,42,52. Bunların 5'i merdi | YENİDEN YAPIM (tek tipografi dosyası + draw_string sarmalayıcısı). Yalnız sabitleri PUNTO'ya çevirmek yetmez, çünkü draw_string çağrıları merdiveni ça |
| ses | **agir** | 371 ses dosyası sevk ediliyor, 11'i çalınıyor; üstelik bu 11'i dört ayrı Kenney paketinden ve iki ayrı ses dünyasından (kaydedilmiş foley + chiptune) geliyor. Taşa ait tek ses 224 Hz'de, geri kalan her şey 1600-5744 Hz'd | `scripts/systems/audio.gd:19-31 BANK — place=impact/impactWood (Impact Sounds), pick=casino` | 11/371 = %2,96 kullanım; 360 ölü dosya ≈ 4,49 MB APK yükü. 8 olay / 4 kaynak paketi. Spektral merkez yayılımı  | YENİDEN YAPIM. Bir ses-anlam dosyası (olay → aile → hedef gürlük → izinli spektral bant) yazılıp 11 ses tek aileden yeniden seçilmeli; kullanılmayan 3 |
| ses | **agir** | Karma kalibrasyonu yok: her çağrı noktası kulaktan bir dB tahmin etmiş. Aynı olay ("place") dört ayrı ses seviyesinde çalınıyor, kaynak dosyaların kendi RMS'i de 15,3 dB yayılıyor ve ikisi birbirini düzeltmiyor. | `ffmpeg volumedetect: card-shuffle −30,8 dB · card-slide-1 −27,4 · click_001 −26,2 · card-s` | Kaynak RMS yayılımı 15,3 dB. Aynı olay için 4 farklı ofset (−2/−3/−4/−7), toplam 8 elle ayarlanmış dB değeri.  | YENİDEN YAPIM. Tüm bank tek hedef gürlüğe (örn. −20 dBFS RMS, tepe ≤ −1 dBTP) normalize edilip çağrı tarafındaki tüm ofsetler silinmeli; rol farkı bus |
| ses | **agir** | Ses mimarisi tek otobüs: "SFX". Müzik otobüsü, arayüz otobüsü, karma hiyerarşisi ve default_bus_layout.tres yok. Oyuncu arayüz tıklamasını taş sesinden ayrı kısamıyor; zaten oyunda hiç müzik de yok. Motorda uyarlanabilir | `audio.gd:42 `_ensure_bus("SFX")`, :54 `p.bus = "SFX"`, :72-74 tek bus seviyesi. `find . -n` | 1 bus (hedef: en az 3 — Master/Music/SFX, tercihen +UI). 0 müzik parçası, 0 bus layout kaynağı, 120 satır ölü  | YAMA (bus layout .tres + Music/UI otobüsleri + ses_katmani'nın bağlanması). Yapısal iş ama küçük; asıl karar müzik eklenip eklenmeyeceği. |
| animasyon | **agir** | Oyunun kendi malı TEK bir tween var ve boşta hiçbir şey kımıldamıyor. 0 AnimationPlayer, 0 AnimationTree, 0 Skeleton3D, 0 animasyon sabit dosyası. Üstelik rakip levhalarının süre çubukları hiç dolmuyor: bot sırasındayken | ``grep -rn create_tween scripts addons` → 6 (1'i okey'in: table_view.gd:539; 2'si ui_kit dü` | Benzetimle ölçüldü (200 el, OkeyGame+OkeyBot): el başına 103,1 hamle = 51,6 oyuncu turu, 38,7'si bot. Bot turu | YENİDEN YAPIM. Tek bir hareket sözleşmesi dosyası (süre merdiveni + easing rolleri + boşta nefes/parıltı kuralı) ve tüm pencerelerin ona bağlanması ge |
| arayuz | **agir** | Tema kaynağı yok; her pencere kendi biçimini elle kuruyor. Ayrıca iki pencere TAMAMEN ölü: AvatarView (yuvarlak, accent halkalı, 50 satır) hiç örneklenmiyor ve onun yerine PlayerPlate'in KARE portresi çiziliyor; Indicato | ``find . -name '*.tres' -o -name '*.theme'` → 0. 58 add_theme_* override 4 dosyada (menu_vi` | 0 Theme · 58 override · 9 StyleBox · 37 stil çağrı noktası. 2 ölü arayüz sınıfı (71 satır) + 15 ölü motor modü | YENİDEN YAPIM. Bir Theme kaynağı + rol tabanlı StyleBox üreteci kurulup 37 çağrı noktası oraya bağlanmalı; ölü sınıflar silinmeli (hangisinin doğru ol |
| gorsel | **agir** | Oyun portföyün en karanlığı ve rakiplerden en uzağı. Varsayılan masa (masa_t00_koyu, çuha #562020, V=%34) üstüne frame_grade "masa" profili (güç 0,58, köşe solukluğu 0,22) bir vinyet daha biniyor; sonuç neredeyse ışıksız | `project.godot:20 boot_splash + skins.gd:19-21 ilk masa #562020. main.gd:152 `FRAME_GRADE.k` | store/screenshots/tr: 00-menu %68,8 koyu / %3,3 açık · 01-masa, 02-el, 03-tur %73,3 koyu / %5,6 açık. Görev me | YENİDEN YAPIM (değer bandı kararı). Vinyeti kısmak tek başına yetmez; çuha/kenar/levha üçlüsünün parlaklık merdiveni palet dosyasında yeniden belirlen |
| animasyon | **orta** | Ses görüntüden 280 ms önde: dört uçuş noktasının dördünde de taşın düşme sesi, taş daha HAREKET ETMEDEN çalınıyor. table_view.gd:530 uçuş süresi 0,28 sn; ses her seferinde tween'den önceki satırda. | `main.gd:443 `_audio.play("place", -3.0)` → :447 `_table.fly(...)`. main.gd:696 `play("pick` | 280 ms ses-görüntü kayması × 4 çağrı noktası. Ölçülen el başına 51,6 oyuncu turu → elde ~52 kez yaşanıyor. İns | YAMA (sesi tween'in bitiş geri çağrısına bağla ya da uçuşu sesten 0,28 sn önce başlat). Desen taraması gerekir: aynı 'önce ses, sonra hareket' sırası  |
| animasyon | **orta** | İki düğme ailesinin basılma hissi birbiriyle alakasız: menü düğmesi 420 ms'lik iki aşamalı elastik oturma yapıyor, oyun içi yuvarlak düğme 3 piksel anında kayıyor ve hiç tween kullanmıyor. Ortak süre/easing sabiti olmadı | `ui_kit.gd:449-454 `tween_property(b,"position:y",y0,0.16).set_trans(TRANS_BACK).set_ease(E` | 0,42 sn elastik vs 0,00 sn anında = aynı üründe iki basılma dili. 9 süre / 6 easing kombinasyonu / 0 sabit dos | YAMA (round_button'ı aynı tween diline çek). Ama süre ve easing merdiveni dosyaya alınmadan yine kayar. |
| arayuz | **orta** | Aynı bilginin üç ayrı sunumu tek karede duruyor ve tasarım belgesi ürünle çelişiyor. Üst rakip levhası YATAY (avatar solda, ad sağda, "PUAN 0" rozeti), yan levhalar DİKEY (90° döndürülmüş ad, çıplak "0"). Kendi süre şeri | `player_plate.gd:38 `size = Vector2(72,250) if side != TOP else Vector2(280,74)`; :63 `_bad` | Aynı veri (puan) 2 biçimde, aynı veri (kalan süre) 2 renk ailesinde. GDD 2 temel maddede üründen sapıyor (kadr | YAMA (levha rozetlerini ve süre rengini birleştir, GDD'yi güncelle, iOS yönlerini eşitle). Düşük maliyet, doğrudan görünür kazanç. |
| icerik | **orta** | Kozmetik içeriğin tamamını görmek 11-22 saat sürüyor ve bu sürenin ödülü yarısı bozuk olan masalar. Son masa 710 el istiyor; buna karşılık elin %18-34'ü donuk kare ve müzik yok. | `skins.gd unlock eşikleri: masa 0,5,15,30,50,80,115,150,185,220,255,290,325,360,395,430,465` | İçerik: 16 varyant · 24 masa skini · 8 taş skini · 24 bot (3'ü erişilebilir). Ölçülen el süresi: 58 sn (oyuncu | YAMA (eşikleri kısalt ya da ilerlemeyi ele değil el+varyant çeşitliliğine bağla). Ama 1. bulgu düzelmeden eşik kısaltmak sorunu HIZLANDIRIR: oyuncu bo |

**En kötü üç:**

1. MENÜ KONTRASTI + YEŞİL KAPI YALANI — 24 masanın 12'sinde oyunun ilk gördüğü ekrandaki 52 px'lik "OKEY" başlığı 1.58–2.54:1 kontrastla çiziliyor; projenin kendi eşiği 3.0. tests/skin_test.gd "296 denetim · 0 sorunlu" diyerek bunu YEŞİL geçiyor, çünkü 296 adayın hiçbiri menü kartı değil. En kötü olmasının sebebi hem en görünür yüzey olması hem de ölçüm güvenilirliğini çürütmesi: bu kapı yeşilken bu oyunun görsel kalitesi hakkında hiçbir iddiaya güvenilemez.
2. BEŞ AYRI VURGU AİLESİ, SIFIR PALET DOSYASI — "seçili/sıra sende/önemli" anlamı beş alakasız renkle anlatılıyor (taşta sabit altın #FFD166, halkada masa accent'i, levhada sabit yeşil, düğmede sabit turuncu, konfetide 6 renkli sabit liste) ve 193 benzersiz hex'i bağlayan tek bir palet kaynağı yok. Sahibin "her biri bağımsız" teşhisinin ölçülmüş hâli tam olarak budur; 276 Color() çağrısını tek tek yamalamak aynı dağınıklığı yeniden üretir.
3. VERİ YAZILMIŞ, EKRANA HİÇ ULAŞMIYOR — 24 bot kişiliği + 8 kadro yazılmış, `okey_masa` anahtarı main.gd:52'de okunup hiçbir yerde yazılmadığı için 21 bot ve 7 kadro ulaşılamaz; ton_hex/etiket/beceri/baskin_eksen alanları kodda 0 kez okunuyor ve ekrana 3 sabit renk çiziliyor. Buna 371 ses dosyasından 11'inin çalınması (%2,96) ve 2.733 satır ölü sunum kodu eklenince ortaya çıkan tablo şu: bu oyunun içeriği yapılmış ama BAĞLANMAMIŞ.
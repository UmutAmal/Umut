# QA ARAÇ KÖRLÜK TARAMASI — DOĞRULANMIŞ BULGULAR

2026-10-11. 41 araç tarandı → **132 aday**. Bunların **57'si** çekişmeli
doğrulamadan geçti: **26 GERÇEK · 31 yanlış alarm**. Kalan ~75 aday
henüz yargılanmadı (oturum sınırı); ham liste
`docs/QA_ARAC_TARAMASI_HAM.md`.

> Yanlış alarm oranı %54 — yani **doğrulama şart**. Doğrulayıcı her
> iddiada dosyayı baştan okuyup telafi aradı.

## Araç başına

| araç | gerçek bulgu | bu oturumda düzeltildi mi |
|---|---|---|
| `figureground` | 5 | ✅ menü doğrulaması · perde sondası · uzaklık sütunu (0z-gg/0z-hh) |
| `cizim` | 3 | ✅ menü doğrulaması + sıfır-yüzey hükmü + 2B muafiyeti (0z-oo ek/ek2) |
| `oynanis.py` | 2 | — açık |
| `denge.py` | 2 | — açık |
| `olu_deger.py` | 2 | — açık |
| `gorunurluk` | 1 | ✅ menü doğrulaması + QA_NO_PLAY (0z-hh ek) |
| `look` | 1 | — açık |
| `perf.gd` | 1 | — açık |
| `perf.py + perf.gd` | 1 | — açık |
| `donma.py + donma.gd` | 1 | ✅ menü doğrulaması + ÖLÇÜLEMEDİ ayrımı (0z-oo ek) |
| `donma.py` | 1 | ✅ menü doğrulaması + ÖLÇÜLEMEDİ ayrımı (0z-oo ek) |
| `his.py` | 1 | — açık |
| `polish.py` | 1 | — açık |
| `motor.py` | 1 | — açık |
| `solvable.py` | 1 | — açık |
| `denge_bb.py` | 1 | — açık |
| `denge_tb` | 1 | — açık |

## Bulgular (önem sırasına göre)

### `cizim` — menuyu-olcmek · önem: yuksek

**Yer:** `/Volumes/ZA/Umuty/tools/qa/cizim.gd:51`

**İddia:** cizim.gd `qa_play()`i çağırıp DOĞRULAMIYOR; nöbetçisi `get_tree().paused` ve bu sinyal yapısal olarak ölü — `qa_play()` ilk işi olarak `paused = false` yapıyor, menü de zaten çoğu oyunda ağacı duraklatmıyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU. /Volumes/ZA/Umuty/tools/qa/cizim.gd:46-61 sunulan parçayla harfi harfine aynı; qa_play() tek karede (frame 10) bir kez çağrılıyor, bulunup bulunmadığı bile bir değişkene yazılmıyor, dönüşü doğrulanmıyor. games/bibo-market/scripts/systems/game_shell.gd:53-55 doğrulandı (`get_tree().paused = false` qa_play'in İLK satırı; bash/dash/tumble kopyalarında da aynı satır 53'te) ve show_menu() satır 285-286 `get_tree().paused = bool(_cfg.get("pause_on_menu", false))` yapıyor.

KANITTA BİR HATA VAR, AMA HÜKMÜ DEĞİŞTİRMİYOR: iddia `pause_on_menu`un depoda YALNIZ bibo-bash'te açık olduğunu söylüyor — YANLIŞ. games/bibo-market/scripts/main.gd:930 da `"pause_on_menu": true` veriyor. Yani nöbetçi 5 hedefin 2'sinde (bash, market) CANLI, 3'ünde (dash, tumble, night-hunt) ÖLÜ. 'Yapısal olarak ölü' ifadesi abartılı; 'hedeflerin %60'ında ölü' doğru.

NIGHT-HUNT'TA ÇAĞRI TAMAMEN BOŞA GİDİYOR: `grep -rn "func qa_play"` tüm depoda yalnız dört bibo game_shell.gd:53 ve games/okey-classic/scripts/ui/menu_view.gd:405 veriyor — night-hunt'ta qa_play YOK. Ayrıca night-hunt scriptlerinde hiç `get_tree().paused` yok, yani nöbetçi orada da hiç ateşlenemez.

TELAFİ ARADIM, YOK: cizim.gd'de menü görünürlüğüne bakan tek satır yok (dosyada 'menu' yalnız GECERSIZ metninde geçiyor). İkinci nöbetçi `cagri < 8` ayırt edemiyor — docs/KALITE_DURUMU.md:38 night-hunt'ı 283 çağrıda ölçüyor, menüde de 3…

**Önerilen düzeltme:** figureground.gd'nin çözümünü aynen taşı: (1) frame 10'da qa_play bulunan düğümü `_kabuk`a sakla, hiç bulunamazsa `[CIZIM] GECERSIZ: qa_play bulunamadi` bas ve çık (night-hunt'ı yakalar); (2) frame 149'daki `paused` kontrolünü MENÜ GÖRÜNÜRLÜĞÜ kontrolüyle değiştir (`_kabuk.get("_menu").visible`), paused kontrolünü ek sinyal olarak bırak; (3) menü hâlâ açıksa qa_play'i yeniden çağır, ölçüm karelerini 30 kare ertele, altı denemeden sonra `[CIZIM] GECERSIZ: menude kalindi deneme=N` basıp ölçmeyi reddet; (4) nöbetçiyi sınamak için `QA_NO_PLAY` ortam değişkenini ekle.

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması + sıfır-yüzey hükmü + 2B muafiyeti (0z-oo ek/ek2)

---

### `perf.gd` — menuyu-olcmek · önem: yuksek

**Yer:** `/Volumes/ZA/Umuty/tools/qa/perf.gd:346`

**İddia:** perf.gd'nin TEK menu nobetcisi `get_tree().paused` — ama hedef bes oyunun IKISINDE menu agaci hic duraklatmiyor. bibo-dash ve bibo-tumble menude otururken nobetci gecer, cizim cagrisi 8'in uzerinde olur (3B dunya perdenin arkasinda cizilmeye devam ediyor), `_gecerli = true` olur ve perf.py menuden alinmis bir butce tablosu basar.

**Doğrulayıcının gerekçesi:** GÖZÜMLE DOĞRULADIM — kanıt birebir var, telafi arayışı ise iddiayı GÜÇLENDİRDİ.

1) SUNULAN KANIT GERÇEK. /Volumes/ZA/Umuty/tools/qa/perf.gd 402 satır, baştan sona okudum. Satır 345-347 birebir iddiadaki gibi (`if _f == 149:` / `if root.get_tree().paused:` / GECERSIZ print). Dosyada `_menude_mi` benzeri İKİNCİ bir menü nöbetçisi YOK (grep: 0 eşleşme). Diğer atıflar da doğru: games/bibo-dash/scripts/systems/game_shell.gd:296 ve bash/market/tumble'da :286 `get_tree().paused = bool(_cfg.get("pause_on_menu", false))`. `"pause_on_menu": true` depoda yalnız games/bibo-bash/scripts/main.gd:103 ve games/bibo-market/scripts/main.gd:930. bibo-dash main.gd:842 ve bibo-tumble main.gd:372 GameShell.attach çağrılarının cfg sözlüklerini satır satır okudum: ikisinde de `pause_on_menu` anahtarı YOK → varsayılan false → menüde ağaç duraklı DEĞİL. Nöbetçi bu iki oyunda yapısal olarak ölü kod.

2) MENÜDE DÜNYA GERÇEKTEN ÇİZİLİYOR (yani `cagri < 8` ikinci kapısı da korumuyor). Bunu iddianın gösterdiği satırdan bağımsız doğruladım: bibo-tumble main.gd:421 künyesi "kabuk menüsü: sahne arkada yaşar, countdown OYNA'yı bekler"; dash main.gd'de dünya (_spawn_segment döngüsü, _build_environment) GameShell.attach'tan ÖNCE _ready içinde kuruluyor; dash'in kullandığı sahne düzeni game_shell.gd:891 `_build_menu_sahne` künyesinde "dünya üst yarıda açık kalmaya devam ediyor" yazıyor. Menüde çizim çağrısı 8'in ç…

**Önerilen düzeltme:** cizim.gd'de 2026-10-11'de yazılmış düzeltmeyi perf.gd'ye birebir taşı (yeni kod icat etmeye gerek yok, kopyalanacak kaynak hazır):

1. perf.gd'ye alan ekle: `var _kabuk: Node = null` (cizim.gd:56).
2. cizim.gd:59-65'teki `_menude_mi()` işlevini aynen kopyala — `_kabuk.get("_menu")` bir Control ise `is_visible_in_tree()` döndürür. Bu sinyal `pause_on_menu`'den BAĞIMSIZ, çünkü `GameShell.qa_play()` (bibo-dash/tumble game_shell.gd:53) `hide_menu()` çağırıyor.
3. perf.gd:77-83'teki frame-10 bloğunda kabuğu sakla ve karşı sınama kancasını ekle (cizim.gd:70-78 ile aynı): `_kabuk = n` ve `if OS.get_environment("QA_NO_PLAY") == "": n.call("qa_play")`. `bulundu` mantığı ve night-hunt muafiyeti (perf.

---

### `perf.py + perf.gd` — sinira-yapismis-olcum · önem: yüksek

**Yer:** `/Volumes/ZA/Umuty/tools/qa/perf.py:108`

**İddia:** `cpu_ms` KAPISI yuku degil VSYNC PERIYODUNU olcuyor. perf.gd vsync'i ve fps sinirini kaldirmiyor, bes projenin hicbiri vsync_mode/max_fps ayari icermiyor (Godot varsayilani: vsync acik), dolayisiyla `_t += d` ile toplanan delta ekran tazeleme periyoduna cakili. Esik KARE_MS = 16.67 ise tam olarak 60 Hz periyodunun kendisi.

**Doğrulayıcının gerekçesi:** Kanıtın tamamı birebir doğrulandı: /Volumes/ZA/Umuty/tools/qa/perf.py:48 `KARE_MS = 16.67`; perf.py:108-109 kapı; perf.gd:386-394 `_t += d` / `(_t/_n)*1000.0`; perf.gd ve perf.py içinde `max_fps|vsync|VSYNC` için SIFIR eşleşme; /Volumes/ZA/Umuty/tools/qa/probe.gd:48-51 tam tersini yapıyor (`Engine.max_fps = 0` + `VSYNC_DISABLED`); beş hedef projenin project.godot [display] bloklarında vsync/max_fps anahtarı yok (Godot varsayılanı: Enabled); perf.py:66'da `--headless` de yok, yani gerçek pencere ve gerçek takas var (perf.gd tuzak 3 bunu kendisi anlatıyor).

TELAFİ ARADIM — bulamadım, tersine depo kusuru İKİ bağımsız yerden doğruluyor:
(1) /Volumes/ZA/Umuty/tools/qa/standards.py:318-335 — 'HIZ SINIRINA YAPIŞMIŞ ÖLÇÜM' künyesi bu olguyu ÖLÇMÜŞ ('en kötü kare tam 16,6667 ms = 1/60 sn'de kilitlendi, çözünürlüğü 5× düşürmek değiştirmedi') ve doktrini yazmış: 'Böyle bir ölçümden hüküm verilmez; ne geçer ne kalır — bilinmiyor denir.' Hatta `hiz_sinirina_yapismis()` dedektörü var. perf.py bu dedektörü ne uyguluyor ne anıyor; `worst_ms` basmadığı için uygulanamaz da.
(2) /Volumes/ZA/Umuty/docs/KALITE_DURUMU.md:36-42 — bu aracın 2026-10-01'de ÜRETTİĞİ sayılar: night-hunt 8,3 ms; bibo-bash 14,5; bibo-market 16,8; bibo-tumble 20,5; bibo-dash 20,8. 1000/120 = 8,3333: yani en HAFİF sahne (283 çizim, 12.706 üçgen, 2B oyun) tam olarak bir tazeleme periyoduna oturmuş; diğerleri 8,33/16,67/25,0 k…

**Önerilen düzeltme:** İki seçenekten biri: (a) perf.gd._initialize'a probe.gd:50-51'in aynısını ekle (`Engine.max_fps = 0` + `window_set_vsync_mode(VSYNC_DISABLED)`), cpu_ms yanında worst_ms/p95_ms de bas, ve perf.py'de standards.py'nin `hiz_sinirina_yapismis()` süzgecini uygula: ölçüm periyoda yapışıksa geçti/kaldı değil 'BİLİNMİYOR' yaz. (b) Serbest koşu ölçümü yazılana kadar cpu_ms kapısını perf.py:108-109'dan kaldırıp sayıyı yalnız bilgi olarak bas; aynı anda STUDYO_STANDARDI §5'teki 'ölçen: perf.py' satırını ve KALITE_DURUMU'ndaki üç '✗' işaretini düzelt (onlar ölçülmemiş bir büyüklükten verilmiş hükümler).

---

### `motor.py` — dar-kalip · önem: yüksek

**Yer:** `/Volumes/ZA/Umuty/tools/qa/motor.py:95`

**İddia:** Kunye "UC CAGRI BICIMI DE SAYILIR" diyor ama kodda yalnizca IKI desen uretiliyor: yol-dizesi ve autoload adi. Godot 4'te en yaygin bicim olan `class_name` kuresel erisimi (`UiKit.button(...)`) hic aranmiyor. Aracin "olu" dedigi sekiz modulun ALTISI class_name beyan ediyor.

**Doğrulayıcının gerekçesi:** GERÇEK — ve iddia sahibinin sandığından DAHA KÖTÜ. (a) Sunulan kod birebir doğru: motor.py:95-98 yalnız iki desen üretiyor (yol-dizesi + autoload küresel adı) ve 84-94 arası künye başlığı gerçekten 'ÜÇ ÇAĞRI BİÇİMİ DE SAYILIR' diyor; üçüncü biçim (yol dizesi değişkene atanıp load edilmesi) yine aynı yol-dizesi deseniyle sayılıyor, yani üç BİÇİM iki DESENLE karşılanıyor — class_name küresel erişimi hiçbir desende yok. (b) İddianın 'Olculdu' satırı ('bugün hiçbir oyun bunu...') YANLIŞ: aracı içe aktarıp ölü listeyi yeniden hesapladım, sonra her ölü modülün class_name'ini games/<oyun>/scripts altında yorum-olmayan satırlarda aradım. Sonuç: ui_kit GERÇEKTE 7/8 oyunda çağrılıyor (araç 0/8 diyor), art_director 4/8 (araç 0/8), anim_lod 2/8 (araç 0/8). Somut satırlar — games/okey-classic/scripts/main.gd:282 'UiKit.apply_button(pb, Color("#FFD166"), "ghost", _font, 24)', games/bibo-tumble/scripts/main.gd:997 'AnimLod.kalabalik_yap(fan)', games/bibo-dash/scripts/main.gd:1064 'ArtDirector.grade(env, 0.58)', games/bibo-market/scripts/main.gd:3621 'AnimLod.kalabalik_yap(node, 30.0)'. Hepsi TARANAN dizinin (scripts/) içinde, yani kusur kapsam değil DESEN eksikliği. (c) TELAFİ YOK, aksine yayılmış: tools/qa/release_gate.py:788-808 motor.py'yi koşup 'ÇAĞRILMAYAN MODÜL' satırını bilgi olarak basıyor, ve docs/KALAN_ISLER.md:297-303 'Sekiz modül kopyalanmış ama hiçbir oyun çağırmıyor: art_directo…

**Önerilen düzeltme:** cagriliyor_mu()'ya üçüncü deseni ekle: modülün kendi dosyasındaki `^class_name\s+(\w+)` beyanını oku ve `\bAd\s*[.(]` desenini listeye kat. moduller() yalnız stem döndürdüğü için modül yolunu da veren bir yardımcı gerekiyor (ör. `modul_yolu(oyun, modul)`). Ayrıca autoload olarak kayıtlı modüller (bibo-bash/dash/market/tumble'da DebugBus, LocaleBus) hiç çağrılmasa bile Godot tarafından başlatılıyor — raporda 'çağrılmıyor' ile 'autoload, açılışta yüklenir' ayrı gösterilmeli. Düzeltme sonrası docs/KALAN_ISLER.md:297-303 listesi ve release_gate özeti yenilenmeli.

---

### `denge.py` — kunye-duzeltildi-kod-duzeltilmedi · önem: yüksek

**Yer:** `/Volumes/ZA/Umuty/tools/qa/denge.py:259`

**İddia:** Satır 115-119'daki künye notu 'JENERATÖRLER VERİDEN SAYILIR, SABİT YAZILMAZ — önceki sürüm 3 yazıyordu, bölge başına jeneratör 5'e çıkınca arzı yanlış hesaplardı' diyor. Ama benzetimdeki jeneratör ÖRNEĞİ ve aktif zincir sayısı hâlâ sabit 3'te kilitli: `--zincir-aktif` varsayılanı 3 ve `min()` veriden gelen 5'i kırpıyor.

**Doğrulayıcının gerekçesi:** Satır 259 ve 480-481 birebir var. jeneratorler.json bölge 0'da beş jeneratör BEŞ AYRI zinciri besliyor (zincir 0,1,2,3,4), yani veride aktif zincir sayısı 5; main.gd 301-305 `_aktif`i bölge verisinden kuruyor ([0,1,2] yalnız geri düşüş). GDD §4b 'doğrulanmış yapılandırma' tablosu: 'aynı anda aktif zincir 3 → **5**', 'bölge başına jeneratör 3 → **5**'. §4c'nin başlığı doğrudan 'AKTİF ZİNCİR 3 → 5 — kararın tamamı' ve 3 zincirde sabırlı oyuncunun turların %38'inde tavanda kaldığı orada yazılı — benim ürettiğim yanlış kırmızının tam kendisi. Kendi ölçümüm (2000 oturum, gerçek sabitler): aktif=3 → tavan_ani %45,9 ✗ · KAPI KAPALI; aktif=5 → tavan %3,95 ✓ · bitiş %42,2 · maks 6,66 · yayılım 9,0 → KAPI AÇIK. GDD §4b'nin kayıtlı kapı tablosu (maks 6,64 · çorak %42,0 · sıkışma %2,2) aktif=5 koşumuyla örtüşüyor, aktif=3 ile örtüşmüyor: kayıtlı sayılar elle `--zincir-aktif 5` verilerek alınmış, varsayılan güncellenmemiş. Telafi yok: `--zincir-aktif` tüm depoda yalnız denge.py'de geçiyor, hiçbir belge/çağıran onu 5 vermiyor, künyedeki kullanım örnekleri de bayrağı hiç geçmiyor. Yani belgelenen komut, GDD'nin 'Kapı AÇIK' diye kaydettiği tasarım için kapıyı kapatıyor. Bu, satır 115-119'daki künyenin 'sabit 3 yazmak yanlıştı' dediği desenin aynısı: veriden gelen 5, satır 259'daki min() ile 3'e kırpılıyor. Kusur sessiz değil ama yanlış: STUDYO_STANDARDI §2.3b 'kapı tutmuyorsa mekanik ÖLDÜRÜLÜR…

**Önerilen düzeltme:** Aktif zincir sayısı da veriden türetilsin: jeneratorler.json'da bölge 0'ın FARKLI `zincir` değerleri sayılsın (=5) ve `--zincir-aktif` varsayılanı o olsun, bayrak geçersiz kılma olarak kalsın. Yardım metni düzeltilsin — değer 'aynı anda aktif zincir'dir, 'bölge başına jeneratör' değil; veride ikisi ayrı sayılardır (5 zincir; 2 sandık + 2 saksı + 1 fırın). Başlığa 'aktif zincir 5 (veriden)' basılsın. Aynı düzeltmede `_jeneratorleri_say` 'firin' mekaniğini hiç saymadığı için fırın kapasitesinin arz()'a girmemesi de ele alınmalı.

---

### `denge_bb.py` — sifir-olcum-yesil (nobetcinin kendisi kayboluyor) · önem: orta (otomatik koşucuya bağlanırsa yüksek)

**Yer:** `/Volumes/ZA/Umuty/tools/qa/denge_bb.py:114`

**İddia:** Aracın tüm varlık sebebi olan `hava` KONTROL politikası ölçülemezse (zaman aşımı, çökme, menüde kalma) kontrol ölçütü SESSİZCE geçiyor: `ozet.get("hava", 0.0)` sıfır döndüğü için 'oynamayan bot en iyinin %0'ini alıyor' sayılıyor ve araç '✓ oynamayan bot geride kalıyor / PASS' basıyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU ve sonucu KENDİ GÖZÜMLE gördüm. Dosya 144 satır, baştan sona okundu; gösterilen her satır yerinde: 85-87 `if d is None: print(... ÖLÇÜLEMEDİ); continue`, 96-98 `r = veri[pol]; if not r: continue`, 104-105 `gercek = {...if k in GERCEK}` / `if len(gercek) < 2`, 114 `kontrol = ozet.get("hava", 0.0) / max(...)`, 127 `if kontrol > ESIK_KONTROL`, 130 `for x in veri.get("hava", [])`, 136-140 `✓ ... / PASS`. GERCEK = [yakin, degerli, kombo] (satır 42, yorumu: 'kontrol dışındakiler'), yani ölçülemezlik kapısı kontrolü KASTEN kapsamıyor ama yerine konan bir kontrol kapısı YOK.

TELAFİ ARADIM, BULAMADIM: (a) denge_bb.py hiçbir koşucuya bağlı değil — tools/qa/run_tests.py ve tools/qa/release_gate.py içinde 'denge' hiç geçmiyor (grep: sıfır eşleşme), yani çağıran tarafın kontrolü yok. (b) Depodaki tek karşı sınama docs/KALAN_ISLER.md:7700 '| denge_bb | PASS | ÖLÇÜLEMEDİ (sahte PASS değil) |' — ama o sınama QA_NO_PLAY=1 ile yapılmış, o da ortam değişkeni olduğu için DÖRT politikanın HEPSİNİ birden düşürüyor; o durumda len(gercek) < 2 kapısı ateşliyor ve gerçekten ÖLÇÜLEMEDİ çıkıyor. YALNIZ `hava` düşerse hiçbir kapı yok — karşı sınama bu senaryoyu hiç denemiş değil. (c) Dosyada, denge_bb.gd künyesinde ya da STUDYO_STANDARDI.md §2.3c'de 'kontrol ölçülemezse ne olur' diye yazılmış bilinçli bir karar YOK (§2.3c yalnız gürültü ölçütünün koşulluluğunu yazıyor). (d) Kardeş araç…

**Önerilen düzeltme:** Satır 104-107'deki kapının yanına kontrolü ZORUNLU kıl: `if not veri.get("hava"): print("\n[denge_bb] -> ÖLÇÜLEMEDİ (KONTROL politikası 'hava' hiç ölçülemedi — sıfır hipotezi olmadan bu kapı bir şey söylemez)"); return 1`. Ayrıca satır 114'teki `ozet.get("hava", 0.0)` savunmasız varsayılanı kaldırılıp `ozet["hava"]` yapılmalı — eksik kontrolün sessizce 0.0'a düşmesi mümkün olmasın. İkincil: kosu() içinde `r.returncode` ve ayrıştırılamayan çıktı ayırt edilerek ÖLÇÜLEMEDİ satırına SEBEP yazılmalı (zaman aşımı / çökme / menüde kalma).

---

### `denge_tb` — bildirilen-alana-guvenmek + sabit-yazilmis-esik · önem: yuksek

**Yer:** `/Volumes/ZA/Umuty/tools/qa/denge_tb.gd:216`

**İddia:** Kapının yargıladığı TEK sayı olan `sov`, sondada yeniden yazılmış bir formül ve madalya eşikleri 12,0/16,0 saniyeye SABİT yazılmış. Oyun madalyayı parkur başına `gold_t`/`silver_t` ile veriyor ve sondanın koştuğu 12 parkurda bu değerler 10,6–17,9 (altın) ve 14,3–24,1 (gümüş) arasında. Künye 'ŞOV PUANI: oyuncunun sonuç kartında GÖRDÜĞÜ sayı' diyor; değil.

**Doğrulayıcının gerekçesi:** GERÇEK — kanıtın her parçası birebir doğrulandı ve telafi YOK.

(1) Kod birebir var: denge_tb.gd:216-217 tam olarak `var m: int = 98 if float(r["t"]) <= 12.0 else (85 if float(r["t"]) <= 16.0 else 70)` / `sov += maxi(m - int(r["f"]) * 5, 35) + mini(int(r["stil"]) / 60, 25)`. Oyun tarafı da birebir: main.gd:782-788 `medal_for()` → gold_t/silver_t; main.gd:1778 `crowd = {ALTIN:98, GÜMÜŞ:85, BRONZ:70} - fails*5`, main.gd:1779 `maxi(crowd,35)`, main.gd:1803 `crowd += mini(_style/60, 25)`; main.gd:452-453 `gold_t = float(def["gold"])`. Formülün KALAN her parçası (fails*5, 35 tabanı, stil/60 kapağı 25) birebir aynı — sapan TEK şey madalya eşiği.

(2) Sayılar doğru: parkurlar.json'u okudum, COURSES[i] == parkurlar[i] (main.gd:90-103, yalnız `ad`→`name` eşitlemesi var). Sondanın 12 parkuru: gold 10,6–17,9 / silver 14,3–24,1. Hepsinde sabit 12,0/16,0 ile çakışmıyor.

(3) Hatayı ÖLÇTÜM (saf Python, Godot yok): 12 parkurun 12'sinde de ayrışma penceresi var, parkur başına hata 15–28 puan. Daha kötüsü, HATANIN İŞARETİ PARKURA GÖRE DEĞİŞİYOR: #120/#216/#280/#296'da sonda +15 fazla veriyor, #152/#168/#184/#248'de 28 puan EKSİK veriyor. Yani ortak bir kayma (offset) değil — politikalar farklı sürelerde koştuğu için (kayıtlı ölçüm: koruma 12,6 sn · gösteriş 16,9 sn · karma 12,5 sn) farklı pencerelere düşüyorlar ve sapma POLİTİKAYA GÖRE farklılaşıyor. t≈16,5 sn (gösteriş'in bandı) #152/#168/#184…

**Önerilen düzeltme:** Eşikleri sonuç kaydına, kaydın oluştuğu anda yaz — `_yaz()`te `_m` artık başka parkurda olduğu için sonradan okunamaz. denge_tb.gd:153 ve 162'deki iki `_sonuc.append(...)` sözlüğüne `"g": float(_m.gold_t), "s": float(_m.silver_t)` ekle; satır 216'yı `var m: int = 98 if float(r["t"]) <= float(r["g"]) else (85 if float(r["t"]) <= float(r["s"]) else 70)` yap. Daha sağlamı: `_m.medal_for(float(r["t"]))` çağrısını aynı append anında yapıp madalya dizesini kaydet — böylece formül oyunda tek yerde kalır ve bir daha ayrışmaz. Düzeltmeden sonra %8,4'lük yayılımın hâlâ eşiği geçip geçmediği YENİDEN ölçülmeli; KALITE_DURUMU.md:178 satırı bu sayıya dayanıyor.

---

### `cizim` — sifir-olcum-yesil · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/cizim.py:40`

**İddia:** night-hunt 3B listesinde ama SAF 2B bir oyun; cizim.py onda sıfır yüzey ölçüp 'TAMAM' basıyor. Dışlama gerekçesi kendi kardeş aracıyla çelişiyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU. cizim.py:38-40 sunulan parçayla aynı: yorum yalnız üç 2B oyunu (okey-classic, card-royale, aurora-2048) dışlıyor, OYUNLAR listesi night-hunt'ı içeriyor.

NIGHT-HUNT'IN SAF 2B OLDUĞUNU KENDİM DOĞRULADIM, iddiadan daha geniş kapsamla: `grep -rl Camera3D games/night-hunt/` → TÜM oyun dizininde sıfır sonuç. games/night-hunt/scenes/Main.tscn kökü `[node name="Main" type="Node2D"]`. `grep -rl MeshInstance3D games/night-hunt/` → yalnız addons/umuty_engine/scripts/{surface_kit,fx_library,varyant}.gd. Bunların paylaşılan kitaplık dosyası olduğunu md5 ile kanıtladım: surface_kit.gd night-hunt ile DIŞLANAN card-royale'de bayt bayt aynı (4230cb89222359f4514903243dbe0c7f); aurora-2048 surface_kit.gd'yi hiç taşımıyor bile. night-hunt'ın kendi scriptleri surface_kit/fx_library'yi hiç çağırmıyor (yalnız main.gd:466'da varyant.gd'ye bir YORUM göndermesi var).

KARDEŞ ARAÇ ÇELİŞKİSİ DOĞRULANDI: tools/qa/figureground.gd:103-104 'Sekiz oyunun DÖRDÜ saf 2B (aurora-2048, card-royale, night-hunt, okey-classic)' diyor — cizim.py üçünü sayıyor, night-hunt'ı 3B sanıyor.

SIFIR-ÖLÇÜM ZİNCİRİNİ UÇTAN UCA İZLEDİM: paused nöbetçisi ateşlenemez (night-hunt hiç duraklamıyor) → `cagri < 8` geçer (docs/KALITE_DURUMU.md:38 night-hunt'ı 283 çağrıda ölçüyor) → `_gecerli = true` → _rapor() (cizim.gd:299) `find_children("*", "GeometryInstance3D", …)` ile HİÇBİR ŞEY bulamaz → toplam_yuzey=0, list…

**Önerilen düzeltme:** night-hunt'ı OYUNLAR listesinden çıkar ve yorumu kardeş araçla hizala ('Sekiz oyunun dördü saf 2B: aurora-2048, card-royale, night-hunt, okey-classic'). AYRICA, dışlama listesine güvenmeyi bırak: _rapor() `toplam_yuzey == 0 and multi == 0` iken `[CIZIM] GECERSIZ: hic GeometryInstance3D yok — 2B oyun mu?` basıp çıksın, cizim.py bunu kusur sayıp 'TAMAM' demesin. Böylece yarın başka bir oyun 2B'ye dönse de araç kendini yakalar. (Aynı liste malzeme.py:34'te de var — desen taraması gerekir.)

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması + sıfır-yüzey hükmü + 2B muafiyeti (0z-oo ek/ek2)

---

### `cizim` — sessiz-yutma · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/cizim.py:90`

**İddia:** Sondanın 'sayılmayan sınıf' ve attribution satırlarını Python koşucusu HİÇ BASMIYOR. Sondanın en pahalı dersi ('Sayılmayan şey yok sayılmaz — SINIFIYLA raporlanır') çıktıya ulaşmıyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU. cizim.gd:348-349 `sayilmayan sinif=` satırını basıyor; 124-131 `attribution hepsi=… yalniz3b=… yalniz2b=… yalniz_gunes=… omni=…`, `golgesiz=%d` ve `meshsiz=%d gizlenen_mesh=%d` satırlarını basıyor. cizim.py:90-116 gerçekten yalnız beş kalıp seçiyor.

SÜZGEÇLERİ ELLE DEĞİL, SİMÜLE EDEREK DOĞRULADIM: sondanın bastığı on satır tipini cizim.py'nin beş süzgecinden geçirdim (saf Python). Hiçbirine uymayan beş satır çıktı: `attribution hepsi=…`, `golgesiz=398`, `meshsiz=… gizlenen_mesh=…` ve her `sayilmayan sinif=…` satırı. Özellikle dikkat ettim: `"golgesiz_yapilabilir="` süzgeci `golgesiz=398` satırını EŞLEMİYOR, ve `" kume "` süzgeci başlıktaki `kume=57` alanını EŞLEMİYOR — yani iddia sahibinin ayrımı doğru.

TELAFİ ARADIM: ham satırları döken bir yol YOK. `satir` listesi yalnız 85, 90-91, 95, 101, 108'de süzülerek kullanılıyor, başka print yok. Dahası satır 79 `--` ile başlayan argümanları ayıklıyor ama o bayrakları HİÇ OKUMUYOR: `--ham`/`--verbose` yazsan sessizce yutulur (bu da ayrı bir ölü yol). docs/ içinde `grep -rn "sayilmayan sinif"` tek bir koşu çıktısı bulmuyor — satırlar bugüne dek hiçbir belgeye ulaşmamış, yani teşhis ham stdout'tan elle okunarak yapılmış.

BİLİNÇLİ KARAR DEĞİL: iki dosyada da bu satırların kasten atlandığına dair hiçbir not yok; cizim.gd:311-317 tam tersini savunuyor ('Sayılmayan şey yok sayılmaz — SINIFIYLA raporlanır').

AMA BİR …

**Önerilen düzeltme:** cizim.py'ye iki satır ekle: (1) `for s in satir: if 'sayilmayan sinif=' in s: print('   SAYILMAYAN: ' + s.split('] ',1)[1])` — açıklanamayan farkın failini doğrudan yaz; (2) `attribution`, `golgesiz=` ve `meshsiz=` satırlarını tek bir 'katman dağılımı' satırında bas (2B HUD / yalnız 3B / gölge geçişi / mesh dışı), çünkü bunlar kunyedeki '398'in dağılımı' tablosunun ta kendisi. Daha sağlamı: süzgeç listesini beyaz liste yapmayı bırak — eşlenmeyen her `[CIZIM]` satırını `(islenmeyen) …` önekiyle dök, böylece sondaya yarın eklenen bir print sessizce kaybolmaz. Ayrıca satır 79'daki ayıklanıp hiç okunmayan `--` bayraklarını ya işle ya kaldır.

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması + sıfır-yüzey hükmü + 2B muafiyeti (0z-oo ek/ek2)

---

### `figureground` — dar-kalip · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/figureground.py:379`

**İddia:** Havuzlu yolda kapsam oranının PAYDASI farklı koşuların sayılarından karıştırılıyor: `aday` ve `atlanan_kucuk` ayrı ayrı MAX alınıp birbirinden çıkarılıyor, PAY ise tüm durakların BİRLEŞİMİ. Kapsam %100'ü aşabilir, dolayısıyla KAPSAM_ESIK kapısı tam da onun için yazıldığı iki oyunda etkisizleşir.

**Doğrulayıcının gerekçesi:** DOĞRULANDI VE SESSİZ. figureground.py:264-267 her durakta `aday = max(aday, ...)` ve `atlanan_kucuk = max(atlanan_kucuk, ...)` yapıyor — iki AYRI koşunun iki AYRI sayısının maksimumları. 272-276 ise PAY'ı ada göre BİRLEŞTİRİYOR (`havuz[ad] = f`). main'de 379-380 `aday = max(0, aday - kucuk)` ve 481 `kapsam = len(f) / max(1, aday)`. Yani oran, payı BİRLEŞİM, paydası iki bağımsız büyüklüğün durak-bazlı maksimumları olan tanımsız bir kesir; iki sapma da AYNI YÖNE, kapsamı ŞİŞİRME yönüne çalışıyor (en büyük pay, en küçük payda). `atlanan_kucuk`un duraktan duraka değiştiği aracın kendi künyesinden belli (gd:218-235: figür boyu kamera konumuna bağlı; dash'te 81 adayın yarısı 6 px'in altında). Kapı etkisi gerçek: KAPSAM_ESIK = 0.50 (py:480-496) bu depoda 'ölçülmeyen figür geçti sayılamaz' kuralını uygulayan TEK yer ve TARAMA yalnız kapsamı en kötü iki oyunu içeriyor (bibo-tumble, bibo-dash). Sessizlik: şişmiş oran 0,50'yi geçerse çıktı '✓ ... adayın %Xi ölçüldü' satırına düşer, hiçbir uyarı basılmaz. TELAFİ ARADIM, YOK: ne bir tavan (`min(1.0, ...)`), ne durak sayısına göre normalizasyon, ne de 'pay paydadan büyük' kontrolü var; py:381 `if aday > len(f) or kucuk` koşulu tersi durumda da (len(f) > aday) 'aday 21 figürün 44 tanesi ölçüldü' gibi saçma bir satır basar ama bunu kusur olarak işaretlemez. DÜRÜST SINIR: en son kayıtlı koşu (docs/KALAN_ISLER.md:7560-7563) bugün maskelemiyor — …

**Önerilen düzeltme:** Havuzlu yolda oran, havuzla AYNI uzaya kurulmalı: ya payda da BİRLEŞİM olsun (her durağın aday/küçük KÜMELERİNİ ad bazında havuzla, sayıları değil), ya da kapsam durak başına hesaplanıp EN KÖTÜ durak hükme girsin (havuzlamanın 'en kötü okuma tutulur' felsefesiyle tutarlı olan budur). Ucuz emniyet kemeri olarak py:481'den sonra `if len(f) > aday: print('  ! KAPSAM TANIMSIZ: pay (birleşim) paydadan (durak maksimumu) büyük')` ve kapsamı kapı için 1,0'a kırpmak yerine HATA say.

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması · perde sondası · uzaklık sütunu (0z-gg/0z-hh)

---

### `figureground` — ortalama-seyreltir · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/figureground.gd:1049`

**İddia:** `doluluk` paydasına KUTU_PAYI dolgusu dahil: arama penceresi her kenardan 4 px şişirildiği hâlde doluluk ham kutu alanına bölünüyor. Aynı dosya eleme sınamasında dolguyu açıkça çıkarıyor — doluluk'ta çıkarmıyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU, ARİTMETİK TUTUYOR. figureground.gd:1048-1049 `"kutu_piksel": r.size.x * r.size.y` ve `"doluluk": float(n) / float(maxi(r.size.x * r.size.y, 1))` — payda HAM arama penceresi. Kutu her iki yolda da dört yandan KUTU_PAYI kadar şişiriliyor: 3B'de 442-443 (`mn -= Vector2(KUTU_PAYI, KUTU_PAYI)` / `mx += ...`), 2B'de 458-459; KUTU_PAYI = 4 (241). Aynı dosya okunabilirlik elemesinde dolguyu BİLEREK düşüyor (824-826, gerekçesi 239-241: 'pay yüzünden en küçük kutu 8×8 oluyordu ve eşik hiç ateşlemiyordu'). Yani yazar dolgunun ölçüyü bozduğunu BİR YERDE görmüş, doluluk paydasında görmemiş. Tavan analitik: n ≤ en·boy, payda (en+8)(boy+8) → 16×16 figürde doluluk ≤ 256/576 = %44; 48×48'de %73; 100×100'de %86. Yani py:450-451'in bastığı '%40 – %100 yayılım' ve py:20-22'nin onu 'eşyaların ölçekleri normalize edilmemiş' diye yorumlaması, yayılımın bir kısmını BOY'a bağlı ölçüm artefaktından alıyor. TELAFİ KISMİ: künye 117-121 kutunun geniş tutulmasının bilinçli olduğunu ve dar kutunun 'dolulugu sahte biçimde düşürdüğünü' yazıyor — ama dolgunun KÜÇÜK figürleri BÜYÜKLERDEN daha çok cezalandırdığını, yani figürler arası karşılaştırmayı bozduğunu hiçbir yerde yazmıyor. Önemi sınırlayan iki gerçek: (a) doluluk hiçbir kapıya girmiyor, yalnız basılıyor (py:444, 450-451), yani sahte PASS/FAIL üretmiyor; (b) 'maske daraldı mı' kullanımında (aynı figürün koşular arası karşılaştırması)…

**Önerilen düzeltme:** `doluluk`u dolgusuz pencereye böl: `float(n) / float(maxi((r.size.x - 2*KUTU_PAYI) * (r.size.y - 2*KUTU_PAYI), 1))` (kırpma yüzünden negatife düşebileceği için `maxi` ile korunmalı), ya da iki sayıyı birden yaz (`doluluk_ham`, `doluluk_dolgusuz`). Payda değişirse py:20-22 ve gd:69-70'teki yorumlardaki '%40–%100' bandı da yeniden ölçülüp güncellenmeli, yoksa künye-kod farkı bu kez doluluk tarafında doğar.

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması · perde sondası · uzaklık sütunu (0z-gg/0z-hh)

---

### `gorunurluk` — sessiz-yutma · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/gorunurluk.py:69`

**İddia:** Hata süzgeci yanlış yazılmış: 'proje yok', 'zaman aşımı' ve 'çıktı yok' durumlarının ÜÇÜ DE kusur sayılmıyor ve araç 0 (PASS) dönüyor. Yalnız 'HATA' içeren satır yakalanıyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU. /Volumes/ZA/Umuty/tools/qa/gorunurluk.py:69 tam olarak `if "HATA" in s or "yok" in s.split()[0:1]:` — sunulan parça dosyada aynen var. `kosu()` üç Python tarafı hata dizgesi döndürüyor: satır 36 'proje yok', satır 46 'zaman aşımı', satır 55 'çıktı yok'. Süzgeci saf Python ile kendim koşturdum (Godot yok): 'proje yok' -> first=['proje'] -> False, 'zaman aşımı' -> ['zaman'] -> False, 'çıktı yok' -> ['çıktı'] -> False; yalnız 'HATA:...' True. `kusur` 0 kalıyor ve satır 73 `return 1 if kusur else 0` ile çıkış kodu 0 (PASS). DAHASI: ikinci koşul BÜTÜNÜYLE ÖLÜ KOD — `kosu()`'nun döndürebildiği hiçbir değerde ilk sözcük 'yok' olamaz (gorunurluk.gd:112 ve 127 hata satırlarını '[GOR] HATA: ...' ile basıyor, yani 'HATA' koluna düşüyor; ölçüm satırı 'adet=...' ile başlıyor). TELAFİ YOK — üç ayrı yerde aradım: (a) ÇAĞIRAN TARAF: `grep -rn gorunurluk` tüm depoda hiçbir .py çağırıcı bulmuyor; release_gate.py, run_tests.py ve standards.py bu aracı hiç anmıyor, yani çıkış kodunu düzelten bir sarmalayıcı yok (bu aynı zamanda iddianın 'bir kapı çağırırsa' kısmını bugün için koşullu bırakıyor). (b) TEST: aracı sınayan hiçbir dosya yok; games/bibo-market/tests/musteri_gorunur_check.gd yalnız yorumda araçla ÖLÇÜLMÜŞ eşikleri anıyor, aracın çıkış kodunu sınamıyor. (c) BİLİNÇLİ KARAR DEĞİL, tersine depo standardının İHLALİ: üç gün sonra yazılan kardeş araç tools/qa/ortusme.py ayn…

**Önerilen düzeltme:** Beyaz liste mantığına geç (ortusme.py'nin modeli): ölçüm satırı 'adet=' ile başlamıyorsa ÖLÇÜM YAPILMAMIŞTIR, kusurdur. Satır 69'u şöyle değiştir: `if not s.startswith("adet="):  kusur += 1; print(f"  {oyun:<14} ÖLÇÜLEMEDİ — {s}")`. Ölü ikinci koşulu (`"yok" in s.split()[0:1]`) tamamen kaldır. Özete `{kusur} ÖLÇÜLEMEDİ` sayacı ekle ve ortusme.py'deki 'ölçülemeyen oyun TEMİZ sayılmaz' satırını buraya da koy; gerekçeli muafiyet gerekirse ORTUSME_MUAF gibi greplenebilir bir sözlükle yap.

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması + QA_NO_PLAY (0z-hh ek)

---

### `look` — kunye-kod-farki · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/look.py:47`

**İddia:** Künye HUD şeritlerinin ölçümü kirlettiğini söyleyip kareyi kırpıyor, ama `ufuk_kesigi` göstergesi KIRPILMAMIŞ kareyi yeniden açıp tam HUD bandının içinden tarıyor. Beş göstergeden dördü kırpılmış karede, biri kırpılmamış karede ölçülüyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU. look.py:31-32'de crop((0, h*0.30, w, h*0.92)) var ve yorum HUD'u gerekçe gösteriyor; look.py:47'de `full = Image.open(path)...resize((160,90))` ile KARE YENİDEN AÇILIYOR; look.py:55'te tarama `range(8,60)` — yani tam karenin %8,9–%67,8 aralığı. Dört gösterge kırpılmış `small` üzerinden, `jump` tam kare üzerinden ölçülüyor. KENDİ GÖZÜMLE DOĞRULADIM (saf Python, Godot yok): `python3 tools/qa/look.py docs/qa/baselines/bibo-dash__main.png` → ufuk_kesiği 0.349 ✗, diğer dördü ✓. 160x90 satır profilinde en büyük sıçrama y=22→23 (0.672→0.323); kareyi görsel olarak açtım: orası gökyüzü değil, tam genişlikteki siyah 'SAĞA/SOLA KAYDIR → ŞERİT DEĞİŞTİR' öğretici bandının üst kenarı (karenin ~%25'i). Aynı ölçüyü kırpılmış bantta (0.30h–0.92h) hesaplayınca 0.054 ✓ çıkıyor — yani ✗/✓ kararını HUD veriyor. İkinci örnek: bibo-market__main.png → 0.299, tepe y=16 (%18, HUD bandı); sahne içi değer 0.078. Bu, GÖKYÜZÜ OLMAYAN kapalı bir dükkân sahnesi, üstelik games/bibo-market/docs/GDD.md:361 'look ufuk_kesiği 0,302 ✗'i AÇIK bir sanat yönü kusuru olarak kaydetmiş. TELAFİ ARADIM, YETERLİ DEĞİL: (a) tools/qa/inspect.gd:69-79 QA_NOHUD=1 ile tüm CanvasLayer'ları gizliyor ve yorumu tam da bu kusuru anlatıyor ('ölçülen 0.54'ün kaynağı gökyüzü değil, görev banner'ının kendi kenarıydı') — ama bu OPT-IN bir ortam değişkeni, depoda QA_NOHUD'u ayarlayan tek bir çağıran yok (grep: yalnız i…

**Önerilen düzeltme:** Satır profilini aynı kırpılmış karede (veya en azından taramayı kırpma sınırından başlatarak) hesapla: `full` yerine `im`/`small` kullan, ya da `range(8,60)` yerine kırpma üst sınırına denk gelen satırdan başla. Ölçek değişeceği için 0.30 eşiği yeniden kalibre edilmeli (bibo-dash: 0.349 → 0.054). Kırpmak ufku kaçırma riski taşıyorsa alternatif: en büyük sıçrama kırpma çizgisinin ÜSTÜNDE bulunduğunda değeri ✗ saymak yerine 'HUD?' diye işaretle ve künyeye QA_NOHUD=1 şartını yaz.

---

### `donma.py + donma.gd` — yazilmis-ama-hic-cagrilmamis-bayrak · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/donma.py:94`

**İddia:** Sonda `kabuk=<true/false>` (qa_play bulundu mu) alanini basiyor; donma.py bu alani HIC OKUMUYOR. Boylece "oyun hic baslatilmadi" bilgisi uretiliyor ve atiliyor. card-royale'de qa_play HIC YOK: donma.py oyun katalogu ekranini olcup yesil veriyor.

**Doğrulayıcının gerekçesi:** GERÇEK — ama sunulan kanıt satır numaraları BAYAT ve iddianın çerçevesi yanlış; mekanizma yine de kendi gözümle doğrulandı.

KANIT DENETİMİ (satırlar tutmuyor, içerik tutuyor):
· İddia "donma.gd:92-94" diyor; o satırlar `n.call("qa_play")` / `_basladi = true` / `break`. Sunulan print GERÇEKTE /Volumes/ZA/Umuty/tools/qa/donma.gd:127-129'da. İddia "donma.py:94-97 — okunan tüm alanlar" diyor; okuma bloğu GERÇEKTE donma.py:98-101. Tarama dosyası (docs/QA_ARAC_TARAMASI_HAM.md) donma.gd'nin ESKİ sürümüne karşı yazılmış: aynı dosyadaki bir başka iddia "grep -c QA_NO_PLAY tools/qa/donma.gd -> 0" diyor, oysa güncel donma.gd:91'de QA_NO_PLAY VAR. Yani kanıt alıntıları güvenilmez; hükmü dosyanın güncel halinden kurdum.

DOĞRULANANLAR (hepsi güncel kod):
1. `kabuk=` alanı yalnız donma.gd:127'de üretiliyor; `grep -rn "kabuk="` kod tarafında başka hiçbir yerde geçmiyor (ikinci isabet tarama belgesinin kendisi). donma.py'de `kabuk` yalnız künye prozasında (satır 10, 17) geçiyor, OKUNMUYOR. Okunan dört alan: duraklı · dugum_sabit · cizim_sifir · fizik_ilerleme (donma.py:98-101).
2. Aracın "oynanış başladı mı" doğrulaması `_menude_mi()` (donma.gd:71-80 + 122-125) ve KABUK YOKSA ÖLÜ: `if _kabuk == null ... return false`. `_kabuk` yalnız `has_method("qa_play")` olan düğümle dolduruluyor (donma.gd:88-89).
3. card-royale'de qa_play/qa_dismiss HİÇ YOK: `grep -rn "qa_play\|func qa_dismiss" games/card…

**Önerilen düzeltme:** İki parça, tek desen (ortusme.py'de zaten uygulanmış deseni donma'ya taşı):
(a) SAHNE HEDEFİ: donma.py'ye play.py:38-47'deki TARGETS kalıbını ekle — (proje, sahne) çiftleri ve `QA_SCENE` ortam değişkeni; donma.gd `_initialize`'da main_scene yerine `OS.get_environment("QA_SCENE")` boş değilse o sahneyi yüklesin. card-royale için en az temsilci küme (Klondike · Spider · Hearts · Blackjack · Ccg) koşulsun, `Main` ayrı satır olarak kalsın.
(b) KABUK-YOK NÖBETÇİSİ: donma.gd `kabuk=false` iken, oyun belgeli "menüsüz açılır" muafiyetinde (aurora-2048, night-hunt — gerekçesi docs/KALAN_ISLER.md §0z-oo'da ölçülü) DEĞİLSE `[DONMA] GECERSIZ: kabuk yok — oynanisa girilemedi` bassın. donma.py o satırı za

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması + ÖLÇÜLEMEDİ ayrımı (0z-oo ek)

---

### `his.py` — sifir-olcum-yesil · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/his.py:289`

**İddia:** "fonksiyon bulunamadi — olculemedi" durumu kusur SAYILMIYOR (`kotu` artmiyor) ve rapor kac adayin kacini olctugunu hic soylemiyor. OLAYLAR tablosundaki her fonksiyon yeniden adlandirilsa cikti tamamen "?" olur ve son satir "[his] -> TEMIZ" der, cikis kodu 0 olur.

**Doğrulayıcının gerekçesi:** Sunulan kod birebir doğru (his.py:288-292 ve 324-328) ve KARŞI SINAMA kusuru doğruladı: his.py içe aktarılıp OLAYLAR tablosundaki 29 fonksiyon adının hepsi var olmayan adlarla değiştirildi → çıktı 29 satır '? ... ölçülemedi', son satır '[his] -> TEMİZ', dönüş kodu 0. Hiyerarşi denetimi (bulundu filtresi yüzünden) ve ZAMAN denetimi (metin taraması olduğu için hâlâ geçiyor) kurtarmıyor. TELAFİ ARANDI, BULUNAMADI: (a) depo genelinde his.py'yi çağıran tek yer release_gate.py (hiçbir test onu çağırmıyor); (b) release_gate'in his bloğu yalnız '[his] ->' özet satırını ve '✗ ZAYIF' satırlarını topluyor — '?' satırları kapıya hiç ulaşmıyor (not: iddia bunu release_gate.py:778-782 diye gösteriyor, dosya bugün 18:08'de başka bir oturumda değiştiği için satırlar kaydı; mantık şimdi 812 ve 821'de, özü aynı); (c) künyede yazılı bilinçli karar yalnız 'şüpheli durumda "?" basılır, sıfır sayılmaz' (satır 42) — yani ZAYIF dememe kararı belgeli, ama kapsamı raporlamama ve hükme katmama kararı belgeli DEĞİL. Aksine depo bu kusurun İKİ kez gerçekleştiğini ve ikisinde de gerçek bir eksiklik sakladığını kendi kaydediyor: docs/KALAN_ISLER.md:4829-4838 (bibo-dash 'çörek' ölçülemiyordu; ölçülebilir olunca 'en sık ödül yalnız 2 kanal — ZAYIF' çıktı) ve games/bibo-market/docs/GDD.md:394 (araç jeneratörün eski adını arıyordu, olayı sessizce ölçmüyordu). Aynı kayıt kuralı da yazmış: 'Ölçülemeyen olay, geril…

**Önerilen düzeltme:** İki küçük değişiklik, ikisi de main() içinde: (1) bulundu=False satırları için ayrı bir sayaç tut (`olculemedi += 1`) ve hükme kat — ya `kotu`ya ekle ya da hükmü 'EKSİK ÖLÇÜM' yap; (2) kapsamı ÖZET SATIRINA yaz, çünkü release_gate zaten tam o satırı grepliyor, böylece düzeltme kapıya kendiliğinden taşınır: print("\n[his] -> %s   (%d/%d olay ölçüldü; eşik: önem 1 → ≥2, önem 2-3 → ≥3)" % (hukum, olculen, toplam)). Böylece indeks 2'deki ifade kusuru da aynı satırda kapanır.

---

### `oynanis.py` — sessiz-yutma · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/oynanis.py:127`

**İddia:** Kontakt sayfasi uretimi iki `magick` cagrisinin da donus kodunu atiyor ve sonra dosya yolunu KOSULSUZ basiyor. ImageMagick kurulu degilse ya da hata verirse hicbir dosya olusmaz, arac yine "kontakt sayfasi: <yol>" der.

**Doğrulayıcının gerekçesi:** KOD BİREBİR DOĞRU (117-127: iki magick çağrısının dönüş kodu da atılıyor, stderr yakalanıp yutuluyor, 127'deki print KOŞULSUZ, `hedef.exists()` hiç yok). AMA İDDİANIN ASIL TETİKLEYİCİSİ YANLIŞ: "ImageMagick kurulu değilse" durumunu denedim (PATH=/usr/bin:/bin) — `subprocess.run` capture_output'a rağmen FileNotFoundError fırlatıyor, tam izsürüm basıp 1 ile çıkıyor. Yani o yol SESSİZ DEĞİL, azami gürültülü. GERÇEK SESSİZ YOL magick KURULU ama HATA VERİYORSA ve onu kendi gözümle ürettim: dizine bir geçerli PNG + bir bozuk 2 KB'lik PNG (kare_al'ın <1000 bayt eşiğini geçer, mesela cihaz aktarım ortasında düşerse tam bunu yazar) koydum → iki magick çağrısı da sessizce başarısız oldu, yeni dosya üretilmedi, araç "· kontakt sayfası: <yol>" bastı ve çıkış 0 oldu. DAHA KÖTÜSÜ, İDDİADAN DA AĞIR: o yoldaki dosya SİLİNMEDİĞİ için ÖNCEKİ KOŞUNUN sayfası orada kalıyor ve yeni koşunun ürünü gibi raporlanıyor — testimde dosya içeriği hâlâ "BAYAT-ESKI-SAYFA" idi. Sebep: 74-75 temizliği yalnız `dizin` içindeki `*.png`'leri siliyor, `hedef` ise bir üst dizinde (`CIKTI / f"{oyun}-sayfa.png"`). Bunun DEPODA GERÇEK ÖRNEĞİ VAR: /Volumes/ZA/.umuty-qa/oynanis/bibo-market dizini BOŞ (28 Eyl) ama bibo-market-sayfa.png (25 Eyl) hâlâ orada duruyor — yani künyede yazılı yolda şu an hiçbir kareye karşılık gelmeyen bir sayfa var. Üstüne main() 143-144 sayfala'yı kos() 1 dönse bile koşulsuz çağırıyor. Telafi ar…

**Önerilen düzeltme:** Ürünü üretmeden önce temizle, dönüş kodlarını kontrol et, var olduğunu doğrulamadan bildirme:

    hedef = CIKTI / f"{oyun}-sayfa.png"
    hedef.unlink(missing_ok=True)          # bayat sayfa asla yeni gibi görünmesin
    ...
    r = subprocess.run([...], capture_output=True, text=True)
    if r.returncode != 0:
        print(f"  ✗ kontakt sayfası üretilemedi: {r.stderr.strip()[:200]}")
        return
    ...
    if not hedef.exists():
        print("  ✗ kontakt sayfası yazılamadı")
        return
    print(f"  · kontakt sayfası: {hedef}")

Ayrıca main()'de kos() 1 döndüyse sayfala çağrılmasın.

---

### `solvable.py` — yarim-kapsam + donmus-kapsam-sayisi · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/solvable.py:36`

**İddia:** Araç dünya tarafında yalnız `WorldComposer.OUTER_THEMES` (20 tema) sayıyor, ama kampanya artık 80 arenaya yayılmış 394 yıkım görevi içeriyor. Denetlenen görev sayısı aracın yazıldığı günkü 44'te DONMUŞ; 350 yıkım görevi (%89) hiç sınanmıyor ve 70 arena yanlışlıkla 'dünyada İNŞA EDİLMİYOR' diye bildiriliyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU ve kendi ölçümümle uyuşuyor. Sonda satır 36 `for t in WorldComposer.OUTER_THEMES:` ve satır 44 `out[String(t)] = say` → avail sözlüğü TEMA ile anahtarlanıyor (20 anahtar). Python satır 84 `have = avail.get(arena)` → kampanya ARENA ID ile anahtarlı. ÖLÇTÜM (saf Python, Godot yok): campaign_missions.json 80 arena · 1600 görev · 394 destruction; world_composer.gd OUTER_THEMES 20 tema; arena id ↔ tema kesişimi TAM 10 (apartment_lobby, arcade_hall, back_alley_block, corner_market, final_neon_block, food_court, office_floor, parking_lot, rooftop_party, tiny_gym); ölçülen destruction 44, ölçülemeyen 350; kesişim dışı arena 70. Yani satır 98'in bastığı '44 yıkım görevi denetlendi' sayısı 394'ün %11'i, ve 70 arena için satır 86 'bölge dünyada İNŞA EDİLMİYOR' diye YANLIŞ bildiriyor — o arenalar inşa EDİLİYOR, sadece tema adı altında.

KÖK NEDEN İDDİADAN FARKLI (ama iddiayı çürütmüyor, güçlendiriyor): sayı 'donmuş' değil, ANAHTAR UZAYI UYUŞMUYOR. arenas.json artık her arenaya `theme` ve `bolge` alanı veriyor: 80 arena = 8 bölge × 10 arena, 20 tema bölgeler arasında TEKRAR KULLANILIYOR (ör. arcade_hall 5 arenada). main.gd:155 `_mission.origin = WorldComposer.district_pos(theme)` olduğu için tema başına kırılabilir sayımı doğru BİRİMDİR — bozuk olan tek şey birleştirme: arena id yerine arenas.json'dan arena→tema eşlemesi okunmalı.

TELAFİ ARADIM, YOK: (a) arena_yuva_chec…

**Önerilen düzeltme:** measure() sonucunu olduğu gibi bırak (tema başına sayım doğru birim), ama main() içinde birleştirmeyi tema üzerinden yap: arenas.json'u oku, `arena_tema = {a['id']: a['theme'] for a in arenas}` kur, satır 84'ü `have = avail.get(arena_tema.get(arena))` yap. 'İNŞA EDİLMİYOR' dalını yalnız temasız/yuvasız arenaya sakla. Ek olarak kapsamı ÇIKTIDA göster: 'X/Y yıkım görevi denetlendi (%Z)' bas ve denetlenen oran %100 değilse kapsam eksikliğinin kendisini FAIL say — sessiz daralmayı kapatan kısım bu.

---

### `olu_deger.py` — dar-kalip · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/olu_deger.py:36`

**İddia:** Üye tanımı deseni yalnız `var` ve `@export ... var` ile BAŞLAYAN satırı görüyor; `static var` biçimi tamamen görünmez. Depoda 108 `static var` tanımı var ve hiçbiri incelenmiyor, hiçbiri sayılmıyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU. Satır 36 dosyada aynen `UYE = re.compile(r'^(?:@export[^\n]*\s+)?var\s+([A-Za-z_]\w*)', re.M)`. `grep -rc --include="*.gd" '^static var ' games/` = 108, oyun dağılımı iddiadakiyle birebir aynı (aurora 4 · bash 15 · dash 11 · market 12 · tumble 12 · royale 30 · night-hunt 12 · okey 12). `games/bibo-tumble/scripts/entities/player_tumble.gd:436` gerçekten `static var _dusme_veri: Array = []`. `@onready` gerçekten depoda 0.

KÖRLÜK KANITLANDI (karşı sınama, Godot'suz): aracı import edip `REPO`yu geçici bir ağaca çevirdim; aynı dosyaya hem `var _normal_puan` hem `static var _statik_puan` koydum, ikisi de yalnız `+=` ile yazılıyor. Çıktı: `[('games/sinama/scripts/x.gd', '_normal_puan', 3, False)]` — aynı kusur `static var` olarak yazılınca araç HİÇ SES ÇIKARMIYOR.

TELAFİ ARADIM, YOK: `grep -rn static tools/` depo genelinde TEK satır döndürmüyor — hiçbir QA aracı static üyeye bakmıyor. olu_deger.py hiçbir kapıda referanslanmıyor (`grep -rn olu_deger` yalnız kendi docstring'i + KALAN_ISLER anlatısı), yani çağıran taraf kontrolü de yok. Künye yalnız 'YANLIŞ POZİTİF BEKLENİR' diyor (yanlış NEGATİF kapsamından söz etmiyor); satır 35 yorumu kapsamı 'girintisiz var / @export var' diye tarif ediyor ama `static var`ın ölçülüp bilinçle dışarıda bırakıldığına dair tek cümle yok. docs/KALAN_ISLER.md 0r maddesi (aracın doğum kaydı) da static'ten hiç söz etmiyor. Yani bilinçl…

**Önerilen düzeltme:** İki satır birlikte değişmeli, yoksa yama SESSİZ HİÇBİR ŞEY yapar: (1) satır 36 → `r'^(?:@export[^\n]*\s+)?(?:static\s+)?var\s+([A-Za-z_]\w*)'`; (2) satır 103-104'teki kendi-tanımı atlaması `sade.startswith("static var " + ad)` koşulunu da içermeli. ÖLÇTÜM: yalnız 36'yı yamalayıp koştuğumda planladığım ölü `static var` YİNE bulunmadı — çünkü tanım satırının kendisi (`static var _statik_puan: int = 0`) ne `var ad` ile başlıyor ne YAZMA_SABLON'a uyuyor, dolayısıyla 'okundu' sayılıyor. Yama sonrası karşı sınama şart: ölü static üye bulunmalı, 108 mevcut static üye (ölçüldü) aday çıkmamalı.

---

### `olu_deger.py` — sifir-olcum-yesil · önem: orta

**Yer:** `/Volumes/ZA/Umuty/tools/qa/olu_deger.py:129`

**İddia:** `tara()` hem 'ölü değer yok' hem 'oyun dizini yok / kaynak bulunamadı' durumunda boş liste döndürüyor, `main()` ikisini de '── <oyun>: temiz' diye basıyor. Rapor hiçbir yerde KAÇ üye incelendiğini yazmıyor, dolayısıyla sıfır aday ile mükemmel rapor ayırt edilemiyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU. Satır 73-75 `kok = REPO / "games" / oyun` / `if not kok.is_dir(): return []`; satır 127-130 `b = tara(oyun)` / `if not b: print(f"\n── {oyun}: temiz"); continue`; satır 137 `return 0` — aynen var, main()'de başka dönüş yolu yok.

ÜÇ DURUMU DA ÖLÇTÜM (aracın kendi main()'ini yakalanmış stdout ile çağırdım, Godot yok):
- `tara("bibo-markat")` (tek harf yazım hatası) → `[]`, main() `── bibo-markat: temiz` basıyor.
- Oyun dizini VAR ama kod `src/` altına taşınmış (scripts/scenes/addons yok) → `_kaynaklar` boş liste, SIFIR dosya okunuyor, çıktı yine `── bosoyun: temiz`.
- Gerçek oyun: `tara("aurora-2048")` → 0 aday, çıktı `── aurora-2048: temiz` — oysa aracın kendi UYE deseniyle 110 üye incelendi. Sekiz oyunda toplam 1933 üye (iddiadaki 1906, `__`/len<3 süzgeci uygulanmış hâli; fark önemsiz) taranıyor ve bu sayı çıktının HİÇBİR yerinde yok. Yani 'kusursuz tarama' ile 'hiç tarama yapılmadı' çıktıdan ayırt edilemiyor.

TELAFİ ARADIM, YOK: hiçbir kapı/betik olu_deger.py'yi çağırmıyor (`grep -rn olu_deger` → yalnız kendi docstring'i ve docs anlatıları), bu yüzden argümanı doğrulayan bir çağıran taraf yok; main() bilinmeyen oyun adını hiç denetlemiyor; test yok. Künyede gerekçe de yok. Tersine: aynı depodaki `tools/qa/release_gate.py` BAŞLIĞI tam bu kusuru yaşanmış bir felaket olarak kaydediyor — eski iki doğrulayıcı depoda OLMAYAN dört oyuna bakıyordu ve 'denetim va…

**Önerilen düzeltme:** `tara()` sayıyı da döndürsün (ör. `(bulgu, incelenen_uye, dosya_sayisi)`), main() her satırda bastırsın: `── aurora-2048: temiz (110 üye / 23 dosya tarandı)`. Bilinmeyen/boş hedef ayrı ele alınsın: `kok.is_dir()` yanlışsa ya da `_kaynaklar()` boşsa `── X: TARANMADI — games/X yok ya da scripts/scenes/addons bulunamadı` yazılsın ve bu durumda `main()` 2 döndürsün (bulgu sayısı için değil, ÖLÇÜLEMEDİ için). Aynı deseni tara: `grep -rn 'is_dir()' tools/qa/*.py` — motor.py:82, ucgen.py:115, icerik.py:637/660, magaza.py:346, bicim.py:68, anahtar.py:305 aynı 'yok → sessizce geç' biçimini kullanıyor, hangilerinin çıktısı kapsamı bastırıyor diye ayrıca denetlenmeli.

---

### `figureground` — cagrilmayan-bayrak · önem: düşük

**Yer:** `/Volumes/ZA/Umuty/tools/qa/figureground.py:387`

**İddia:** `bekleme_asimi` ÖLÜ ALAN: Python onu okuyup üzerine uyarı basıyor ama sonda JSON'a HİÇ YAZMIYOR. 'ölçüm şüpheli' uyarısı hiçbir koşulda ateşlenemez.

**Doğrulayıcının gerekçesi:** KANIT DOĞRU, ZARAR DEĞİL. figureground.gd:1053-1068 `_bitir()` tam dokuz anahtar yazıyor (figurler, menude_kalindi, menu_deneme, aday, atlanan_kutu, atlanan_piksel, atlanan_kucuk, perde_pay, perde_ad) — `bekleme_asimi` yok. Depo taraması: tüm depoda yalnız figureground.py:252, 268, 280, 387; hiçbir .gd'de yok. Havuzlu yolda `+=` ile toplanıyor, havuzsuz yolda `kosu()` ham JSON'u döndürüyor, ikisinde de `.get(...,0)` = 0, yani 387-393'teki uyarı ulaşılamaz. AMA iddianın 'NEDEN ÖNEMLİ'si ÇÜRÜK: bayrağın ölçeceği 'sinyal gelmedi' DURUMU artık kodda YOK. figureground.gd:871-878 sayaç yaklaşımının (RENDER_TOTAL_OBJECTS_IN_FRAME) ölçülüp ÇÜRÜDÜĞÜNÜ yazıyor ('sayaç HİÇ DEĞİŞMİYOR, 12 kare boyunca 551'de kaldı') ve 159-177 görüntü karşılaştırmalı iki denemenin de zaman aşımına uğradığını kaydediyor. Sabit 20 karelik beklemede her figür aynı yolu izliyor; bekleme yetmediğinde figür `_olc`'ün `n < 12` koluna düşüp `atlanan_piksel` olarak SAYILIYOR (gd:1027-1032), Python onu 'örtülü/değişmeyen' diye BASIYOR (py:382-386) ve KAPSAM_ESIK kapısına giriyor (py:480-496). Yani 'ölçüm şüpheli oldu ama çıktı mükemmel ölçümden ayırt edilemiyor' yolu kapalı. Kalan şey: çürütülmüş bir yaklaşımdan artakalmış, hiçbir koşulda çalışmayan 7 satır ölü Python dalı.

**Önerilen düzeltme:** figureground.py:252, 268, 280 ve 387-393'ü sil (ya da gd tarafında gerçekten bir 'bekleme aşımı' sayacı yazılacaksa `_bitir()` sözlüğüne ekle). Ölü dal bırakmak, okuyana var olmayan bir nöbetçi vaat ediyor.

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması · perde sondası · uzaklık sütunu (0z-gg/0z-hh)

---

### `figureground` — kunye-kod-farki · önem: düşük

**Yer:** `/Volumes/ZA/Umuty/tools/qa/figureground.gd:848`

**İddia:** Künye 'KARE SAYMAK YERİNE KARENİN DEĞİŞTİĞİNİ DOĞRULA' diyor ve iki sabit adlandırıyor (`ASGARI_DEGISIM`, `AZAMI_BEKLEME`); kodda ne o mekanizma ne o sabitler var — ölçüm düpedüz sabit 20 kare bekliyor.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU, ETKİSİ YALNIZ BELGE. figureground.gd:848-863 bloğu şimdiki zamanda 'Artık kutunun içindeki pikseller ... ayrılana kadar beklenir' diyor ve iki sabit adlandırıyor; `grep -rn 'ASGARI_DEGISIM\|AZAMI_BEKLEME'` tüm depoda YALNIZ 859 ve 862'yi (yorumun kendisini) ve tarama belgesini buluyor. Kod 882-893'te `match _adim: 0 → gizle · 20 → ölç+göster · 23 → sıfırla` ile düpedüz sabit sayaç; dosyada hiçbir piksel-değişimi bekleme mekanizması yok (`grep -n '_adim'` → 158, 773, 804, 882, 889, 892). Yani blok, geri alınmış bir denemeden artakalmış ÖLÜ KÜNYE. TELAFİ GÜÇLÜ AMA TAM DEĞİL: hemen altındaki 864-881 bloğu doğruyu söylüyor ('eşik hâlâ bir tahmin — ama ÖLÇÜLMÜŞ bir tahmin: 8 yetmiyor, 20 yetiyor'), üstündeki 830-847 asıl çözümün açık madde olduğunu yazıyor ve başlıktaki 159-177 iki uygulamanın da zaman aşımıyla elendiğini kaydediyor. Üç blok arasında sıkışmış tek yanlış blok okuyanı 'yük sorunu kapandı' sanmaya zorlamıyor; ama var olmayan iki sabiti arayan bir bakımcının zamanını yiyor ve ölçüm davranışını yanlış anlatıyor. Kusur gerçek, ama kod davranışına etkisi SIFIR.

**Önerilen düzeltme:** 848-863 bloğunu sil; 864-881 zaten doğru gerekçeyi taşıyor. Aynı temizlikte figureground.gd:767'deki bayat 'altı kare' ifadesi de 'yirmi dört kare' olmalı (bkz. indeks 6).

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması · perde sondası · uzaklık sütunu (0z-gg/0z-hh)

---

### `figureground` — dar-kalip · önem: düşük

**Yer:** `/Volumes/ZA/Umuty/tools/qa/figureground.gd:670`

**İddia:** `QA_FG_OYUNCU_X` işınlaması oyuncu alanı olarak YALNIZ `player` adını tanıyor; aynı dosya 28 satır sonra dört ad deniyor ve orada 'bir alanın adını tahmin etmek sessiz yol kusurudur' diye yazıyor.

**Doğrulayıcının gerekçesi:** DOĞRULANDI: SESSİZ, ETKİSİZ, BUGÜN UYKUDA. gd:670-677 ışınlama yalnız `n.get("player")` deniyor; bulamazsa hiçbir şey yapmıyor, hiçbir şey basmıyor, `hx` verilmiş olmasına rağmen sessizce geçiyor. Aynı dosya 28 satır sonra (694-700) `for alan in ["player", "_player", "oyuncu", "_oyuncu"]` kullanıyor ve gerekçesini yazıyor: 'OYUNCU ADI OYUNDAN OYUNA DEĞİŞİYOR. `player` tek başına aranınca bibo-bash'te hiç bulunamadı (orada alan `_player`) ... Bir alanın adını tahmin etmek, bu depodaki "sessiz yol" kusurunun küçük hâli.' Yani dosya kuralı YAZMIŞ ve 28 satır yukarıda KENDİSİ ihlal ediyor. Alan adları doğrulandı: games/bibo-tumble/scripts/main.gd:280 `var player: PlayerTumble`, games/bibo-dash/scripts/main.gd:479 `var player: PlayerRunner`, games/bibo-bash/scripts/main.gd:52 `var _player: CharacterBody3D`. BUGÜN ATEŞLENMEME SEBEBİ İKİ KAT: ışınlama yalnız `QA_FG_OYUNCU_X` boş değilken, o da yalnız float duraklarda doluyor (py:256-259) → TARAMA'da float duraklar yalnız bibo-tumble'da var, onun alanı da `player`. bibo-dash int duraklar (settle) kullanıyor, yani hiç ışınlanmıyor. TELAFİ ARADIM, YOK: ışınlamanın işe yarayıp yaramadığını kontrol eden hiçbir kol, hiçbir uyarı, havuzlamada 'duraklar aynı kümeyi döndürdü' sınaması yok (py:272-276 yalnız birleştiriyor). Önemi düşük tutan tek şey bugün tetiklenmemesi; ama kusur ailesinin kanonik biçimi (hiçbir şey yapmayan çağrı yolu) ve bir…

**Önerilen düzeltme:** gd:670-677'de 694-700'ün aynı ad listesini kullan: `for alan in ["player", "_player", "oyuncu", "_oyuncu"]` ile ara, bulamazsan SUS DEĞİL — `print("[FG] UYARI: QA_FG_OYUNCU_X verildi ama oyuncu alanı bulunamadı; ışınlama yapılmadı")` bas ve bunu JSON'a `isinlama_yapilmadi: true` olarak yaz ki Python havuzlamada 'bu durak varsayılan kareyi ölçtü' diyebilsin. Tek bir ad listesi iki yerde kopyalanmasın diye listeyi dosya başında sabit yap.

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması · perde sondası · uzaklık sütunu (0z-gg/0z-hh)

---

### `donma.py` — kunye-kod-farki · önem: düşük

**Yer:** `/Volumes/ZA/Umuty/tools/qa/donma.py:15`

**İddia:** Kunye sert duvar saatinin `alarm` ile kuruldugunu soyluyor; kodda `alarm` (ve `signal` modulu) hic yok — tek mekanizma `subprocess.run(timeout=...)`.

**Doğrulayıcının gerekçesi:** KANIT DOĞRU, DAVRANIŞ KUSURU YOK — yalnız belge kusuru. Doğruladım: `grep -rn "alarm\|signal" tools/qa/donma.py` → sadece iki yorum satırı (16 ve 55); `import signal` yok, `signal.alarm` yok, run_tests.py:121'deki `perl -e "alarm N; exec @ARGV"` sarmalayıcısı donma.py'de yok. Tek mekanizma donma.py:56-61'deki `subprocess.run(..., timeout=DUVAR_SN)` + `except subprocess.TimeoutExpired`. Yani künyenin PARANTEZİ (`alarm`) yanlış; künyenin VAADİ ise birebir kodda: sert duvar saati (satır 39-40 `DUVAR_SN = 120`, "Aşarsa DONMUŞTUR"), süre dolunca sürecin öldürülmesi (`subprocess.run` zaman aşımında çocuğa SIGKILL atar) ve "YANIT YOK" hükmü (satır 61, py:95 `✗`, olculemeyen, çıkış 1). İddia sahibinin "pratik sonucu" ise ÇÜRÜDÜ: (a) "bekleyen bir kabuk bırakılmaz" cümlesi torun sürecinden değil, docs/qa/README.md:139-171'deki `pgrep` bekleyici-kabuk dersinden söz ediyor ("beş bekleyici kabuk ... kendilerini eşleyip sonsuza kilitlendi") — donma.py `shell=True` kullanmıyor, argv listesiyle koşuyor, yani hiç kabuk doğmuyor ve bekleyici kabuğa ihtiyaç bırakmıyor; (b) torun süreci riski bu depoda gerçekleşemiyor: `grep -rn "OS.execute\|OS.create_process\|OS.shell_open" games/` → SIFIR sonuç, yani Godot sondası boruları tutacak bir alt süreç doğurmuyor, dolayısıyla kill sonrası `communicate()` asılması senaryosu yok. Geriye tek kalan: künyeyi okuyan kişinin kardeş araçtaki (run_tests.py) God…

**Önerilen düzeltme:** donma.py:15-16'daki `(\`alarm\`)` ifadesini gerçek mekanizmayla değiştir: `(\`subprocess.run(timeout=DUVAR_SN)\`)`. İstenirse run_tests.py:121'deki kemer-askı desenini buraya da taşı: `["perl", "-e", f"alarm {DUVAR_SN}; exec @ARGV", "--", str(GODOT), ...]` ve `timeout=DUVAR_SN + 20` — böylece künyedeki kelime de doğru olur ve sinyalle ölüm `returncode < 0` olarak ayrışır.

> ✅ **Bu oturumda düzeltildi:** menü doğrulaması + ÖLÇÜLEMEDİ ayrımı (0z-oo ek)

---

### `polish.py` — dar-kalip · önem: düşük

**Yer:** `/Volumes/ZA/Umuty/tools/qa/polish.py:93`

**İddia:** Kenar olcumu PIL `FIND_EDGES` ile yapiliyor ve PIL bu filtrede 1 piksellik CERCEVEYI kaynak degeriyle birakiyor. Sonuc: tamamen duz bir goruntu bile `detay_yogun = 0.0125` veriyor ve hayali kenarlarin TAMAMI cevre bandina dustugu icin `detay_egimi` tek yonlu olarak dusuyor. Kunye "Sobel" diyor, kod Sobel degil.

**Doğrulayıcının gerekçesi:** KENDİ ÖLÇÜMÜMLE doğrulandı (/usr/bin/python3, PIL 11.3.0): Image.new('L',(40,40),180).filter(FIND_EDGES) 1 piksellik çerçeveyi kaynak değerinde bırakıyor (köşe 180, üst/sağ/alt satırlar 180), '>34' sayısı 156 = 4*40−4, iç bölge (1,1,39,39) 0/1444. polish.py'nin KENDİ akışını düz 1080x1920 karede koşturdum: detay_yogun=0.01246, m_yogun=0.0, c_yogun=0.016615, egim=0.0 — iddia edilen sayıların tamamı birebir. 320x320'de 1276 piksellik çerçevenin HEPSİ çevre bandına düşüyor. İki ölçülmüş sonuç: (a) YANLIŞ GEÇİŞ — merkezinde gerçek detay olan sentetik karem 0.0694 ✓ ölçülürken çerçevesiz gerçek değeri 0.0576 ✗; artefakt +0.01246, yani 0.06 tabanının %21'i, dolayısıyla gerçek yoğunluğu 0.0475–0.06 olan kareler 'bandın içinde' bildiriliyor. (b) detay_egimi tek yönlü bastırılıyor: aynı karede 4.98 ölçülen, 9.38 çerçevesiz. Deponun KENDİ kayıtlı chaos ölçümünde (detay_yogun 0,085 / detay_egimi 0,871 — docs/KALAN_ISLER.md:6779) +0.0166 çevre yanlılığını çıkarınca oran ≈1,07'ye çıkıyor; yani artefakt 1.15 eşiğine kalan mesafenin yaklaşık %40'ını tek başına üretiyor. Künye de yanlış: PIL FIND_EDGES 3x3 sekiz-komşu Laplace çekirdeğidir, Sobel değil (satır 18). TELAFİ ARANDI, BULUNAMADI: FIND_EDGES depoda SADECE burada kullanılıyor (desen taraması: tek eşleşme), hiçbir yerde çerçeve kırpılmıyor, polish.py'yi kapsayan test yok, ve STUDYO_STANDARDI.md:419-431 detay_egimi'nin TÜR sınırını ('mer…

**Önerilen düzeltme:** detay() içinde çerçeveyi at ama merkez bandı koordinatlarını kaydırma: `small = im.resize((322,322))` yapıp `e = _kenar(small).crop((1,1,321,321))` ile iç 320x320'yi al (böylece (80,80,240,240) merkez bandı aynı kalır). Alternatif ve künyeyi doğrulayan yol: gerçek 3x3 Sobel'i elle uygula. Satır 18'deki 'Sobel' kelimesi ya düzeltilmeli ya kod Sobel yapılmalı. UYARI: düzeltme kayıtlı tüm değerleri kaydırır — 0.06 tabanı ve 1.15 bandı sekiz referans kareden YENİDEN türetilmelidir, yoksa eski kayıtlarla yeni ölçümler karşılaştırılamaz (bu, mevcut durumun neden tolere edilebilir olduğunun da açıklaması).

---

### `oynanis.py` — sifir-olcum-yesil · önem: düşük

**Yer:** `/Volumes/ZA/Umuty/tools/qa/oynanis.py:99`

**İddia:** `kare_al()` basari/basarisizlik donduruyor ama her iki cagri yerinde de SONUC ATILIYOR; basari satiri ISTENEN kare sayisini basiyor. screencap her seferinde bos donse (cihaz dusmesi, izin, <1000 bayt) tek PNG yazilmaz ve arac yine "✓ oyun — 31 kare" der.

**Doğrulayıcının gerekçesi:** KANIT BİREBİR DOĞRU. 61-66 (kare_al bool döner), 99+104 (iki çağrı da dönüşü atar), 74-75 (eski PNG'ler silinir), 112-114 (sayfala boş dizinde sessiz döner) dosyada aynen var; 106'daki satır `adet + 1`, yani İSTENEN sayıyı basıyor. KENDİ GÖZÜMLE ÜRETTİM: screencap'i boş döndüren bir adb vekili ile kos() çağırdım → diske 0 PNG yazıldı, ekrana "✓ aurora-2048 — 31 kare" bastı, dönüş kodu 0. kare_al'ın bool dönüşü tam bu kontrol için yazılmış ama hiçbir yerde okunmuyor ve künyede (18-23, iki ölçüm disiplini maddesi) bunu haklı çıkaran tek kelime yok — yani bilinçli karar DEĞİL, eksik bağlanmış dönüş. ÖNEMİ DÜŞÜREN İKİ TELAFİ (iddia sahibinin atladığı): (1) İddianın adını verdiği "cihaz düşmesi" tetikleyicisi aslında kareden ÖNCEki iki kapıda GÜRÜLTÜLÜ yakalanıyor — tamamen ölü adb ile denedim: 82-87 kapısı "✗ aurora-2048 — başlatılacak etkinlik bulunamadı" basıp 1 döndü; 94-97 (mCurrentFocus) kapısı da adb boş dönünce aynı şekilde 1 döner. Sessiz pencere yalnızca cihaz/exec-out ÇEKİM SIRASINDA (60 sn) bozulursa açılıyor; adb hiç yoksa FileNotFoundError ile çöküyor, disk dolarsa write_bytes OSError ile çöküyor. (2) Aracı hiçbir betik/CI çağırmıyor (depo genelinde tek çağrı künyedeki elle komutlar; run_tests.py'de yok) ve tam başarısızlıkta sayfala hiç satır basmıyor, yani "✓ 31 kare" sonrası "· kontakt sayfası" satırının YOKLUĞU zayıf da olsa bir sinyal. Yine de rapor satırı gerçekl…

**Önerilen düzeltme:** kare_al dönüşlerini say, gerçek sayıyı bas, sıfırda başarısız ol:

    yazilan = 1 if kare_al(dizin / "00-menu.png") else 0
    ...
    for i in range(1, adet + 1):
        time.sleep(ara)
        yazilan += 1 if kare_al(dizin / f"{i:02d}.png") else 0
    kabuk("shell", "am", "force-stop", paket)
    if yazilan == 0:
        print(f"  ✗ {oyun} — screencap hiç kare vermedi; dizin boş")
        return 1
    if yazilan < adet + 1:
        print(f"  ! {oyun} — {adet + 1} kare istendi, {yazilan} alındı")
    print(f"  ✓ {oyun} — {yazilan} kare -> {dizin}")

---

### `denge.py` — kunye-duzeltildi-kod-duzeltilmedi + tahmin-uygulamadan-gevsek · önem: düşük

**Yer:** `/Volumes/ZA/Umuty/tools/qa/denge.py:495`

**İddia:** `--arz-carpan` arzın yalnız dörtte birini ölçekliyor: zamanlı yenileme kanalı (arzın %74,5'i) hiç çarpılmıyor. Dolayısıyla künyenin 'arz ×1→×20 — hiçbiri değiştirmiyor' sonucu — 'ortalama eşzamanlı seçenek'in bağlayıcı ölçüt olmaktan ÇIKARILMASININ gerekçesi — hiç yapılmamış bir denemeye dayanıyor.

**Doğrulayıcının gerekçesi:** Kod ve sayılar birebir doğrulandı: arz() dört kanal topluyor, bibo-market gerçek sabitlerinde kapasite=144 · yenileme=480 · enerjiyle=20 · TOPLAM=644 ve yenileme toplamın %74,5'i; main() 495-500 yalnız gen_taban/saksi/enerji_max'i çarpıyor, gen_regen/saksi_regen'e dokunmuyor → ×0,5 gerçekte ×0,87, ×2 → ×1,25, ×5 → ×2,02, ×20 → ×5,84. 496-497'deki künye notu yalnız saksıyı 'düzelttim' diyor ve asıl kanalı hiç anmıyor; bayrağın adı ile etkisi uyuşmuyor ve bunu söyleyen bir uyarı yok — bu yüzden gerçek, ama ÖNEMİ DÜŞÜK. İddianın 'NEDEN ÖNEMLİ'si çürük: tam çarpanı (regen dahil) elle uygulayıp ölçtüm — ort_secenek ×0,25'te 0,817, ×1'de 0,588, ×5'te 0,517, ×20'de 0,504; maks_secenek tüm aralıkta 6,5-6,7'de sabit. Yani 'arz ×1→×20 ortalamayı değiştirmiyor' sonucu tam denemede de geçerli, yüksek arzda daha da güçlü. Üstelik deneme GERÇEKTEN yapılmış: sabitler oyunda değişti ve gün-1 arzı 26/47 → 644 oldu (GDD §4b tablosu); o gerçek aralıkta ort_secenek 0,595 → 0,588. Dolayısıyla ölçütün bağlayıcılıktan düşürülmesi kararının yeniden açılması gerekmiyor; düzeltilecek olan bayrağın kendisi. Bayrak kapı girdisi de değil, künyesinde açıkça 'tasarım denemesi'.

**Önerilen düzeltme:** `--arz-carpan` uygulanırken zamanlı kanal da ölçeklenmeli: `s["gen_regen"] /= a.arz_carpan` ve `s["saksi_regen"] /= a.arz_carpan` (istenirse `gen_artis` de çarpılmalı). Alternatifi bayrağı gerçek etkisine göre adlandırmak (`--kapasite-carpan`) ve 496-497'deki 'düzelttim' notunu gerçeğe çekmek. Her iki hâlde başlığa etkin çarpan basılmalı: 'istenen ×20 · etkin ×5,84'.

---


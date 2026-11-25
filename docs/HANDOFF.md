# DEVİR-TESLİM REHBERİ — Umuty Oyunları

> **Bu projeyi devralan HERKES (insan veya AI) önce bu dosyayı okumalı.**
> Tek kaynak: `docs/AAA_PROGRAM_PLAN.md` (tam geçmiş+durum). Kısa özet burada.
> Kullanıcı kuralları kalıcı hafızada da var: sıfır bütçe (yalnız CC0/OFL/PD + lisans kaydı),
> Godot kilitli, hedef platform MOBİL, 11 oyun bağımsız kimlikli (bkz. aşağıdaki liste), TR arayüz,
> her değişiklik smoke ile DOĞRULANIR, kredi tasarrufu (screenshot/video az, emülatör %80'de).

> **BUGÜN (2026-11-20): depoda ON BİR oyun var**, her biri `games/<slug>/` altında ayrı bir Godot projesi:
> aurora-2048 · bibo-bash · bibo-dash · bibo-market · bibo-tumble · card-royale · ilmek · night-hunt ·
> okey-classic · payanda · sudoku-mozaik (ölçüm: `ls games/`, `Eski` hariç). Aşağıdaki tablo ve
> oyun-başına notlar yalnız DÖRT bibo oyununu anlatır (2026-07 tarihli kayıt); diğer yedisi için
> güncel iş kaydı `docs/KALAN_ISLER.md`'nin SON bölümüdür, kapılar `tools/qa/release_gate.py` ve
> `tools/qa/batarya.py`. Mağaza/hukuk/yayın için giriş noktaları: `README.md`, `docs/QA_TESTING.md`.

## Projeler (games/ altında; ESKİ monorepo oyunlarına DOKUNMA: meme-dash-arena,
## merge-shitpost-market, parkur-fail-simulator, chaos-street-arena = arşiv/park)

| Proje | Tür / Kimlik | Durum | Öncelik |
|---|---|---|---|
| `bibo-dash` | Portre runner / 🌅 sunset + BUZZ-FEVER (TitanOne) | BENCHMARK KAPALI (2026-07-16); v1.0.0; 5/6 karakter perki kodda doğrulandı | kullanıcı yan-yana testi |
| `bibo-tumble` | Yatay parkur / 📺 TV şov (Bangers'a geçti) | BENCHMARK KAPALI: 40 kurs bot 40/40, ghost, şov raporu; v1.0.0 | kullanıcı yan-yana testi |
| `bibo-market` | Portre merge / 🧺 cozy müşteri servisi (Baloo2) | BENCHMARK KAPALI: 20 bölüm hikâye, resto 12, pazar event; v1.0.0 | kullanıcı yan-yana testi |
| `bibo-bash` | 3D şehir sandbox / ☀️ oyuncak diorama (Bangers) | BENCHMARK KAPALI + kostüm sistemi CANLI (2026-07-22, aşağıda); v1.0.0 | kullanıcı yan-yana testi |

**Durum tek kaynağı:** `docs/BENCHMARK_TARGETS.md` (bibo oyunlarının dört tablosu kapalıydı; 2026-07 kaydı). O günkü kalan tek insan işi:
kullanıcının 15 dk yan-yana testleri → notlar cila dalgalarına girer. Sonra SON FAZ (tüm oyunlar
birlikte): reklam/IAP + gizlilik/KVKK + AAB. Sürüm TEK KAYNAK: project.godot `config/version`
(=1.0.0, export preset version/name ile eşit; menü etiketi ProjectSettings'ten okur).

## Komutlar (Godot 4.6.2: `/Users/macbook/.local/bin/godot`)

```bash
# çalıştır
godot --path games/bibo-dash
# smoke test (HER değişiklikten sonra; exit 0 = PASS)
rm -f "$HOME/Library/Application Support/Godot/app_userdata/<Oyun Adı>/<id>.save"  # save'li testler için
godot --headless --path games/bibo-dash --import          # YENİ dosya/class_name sonrası ŞART
godot --headless --path games/bibo-dash -s res://tests/smoke_boot.gd
# APK (keystore/SDK editor_settings-4.6.tres'te hazır)
godot --headless --path games/bibo-dash --export-debug "Android Debug" build/android/X.apk
# emülatör (yalnız %80+ projede): memory'deki "Mobil test hattı" notunu izle
#   Pixel_3a_API_33, -gpu host (swiftshader ASLA), stayon+WAKEUP şart, logcat -s godot
```

## Mimari desen (dört bibo oyununda aynı; diğer yedi oyunun yapısı için `games/<slug>/` ve KALAN_ISLER son bölüm)
- `scripts/main.gd` = dünya kurulumu + durum makinesi; `scripts/entities/` oyuncu/aktörler;
  `scripts/systems/` = HUD/menü/tracker + ortak: `character_rig.gd` (Kenney animasyonlu
  karakterler, 27 klip), `vfx.gd`, (bash'te) `impact_feedback/audio_director/world_composer`.
- `addons/umuty_engine` = SaveBus/LocaleBus/DebugBus (autoload). SaveBus.configure(id, defaults)
  ÖNCE çağrılır, sonra get/set_value.
- İçerik veri-güdümlü (bash: data/content/*.json + scene_blueprints).
- Asset ekleme: SADECE kenney.nl (HTML'den zip URL kazı) / Google Fonts raw / ambientCG /
  Poly Haven; her eklemede `assets/LICENSES/README.md`'ye satır ekle.

## Bilinen tuzaklar (zaman kaybetme)
- GDScript `:=` çıkarımı Variant'ta PATLAR → dict/Variant ifadelerinde açık tip yaz
  (`var x: bool = ...`). En sık kırılan şey bu.
- Yeni class_name eklediysen smoke'tan ÖNCE `--import` çalıştır (yoksa "Identifier not found").
- Test scriptleri (SceneTree -s) autoload'ı isimle göremez → `root.get_node("/root/SaveBus")`.
- Headless kare süreleri değişken → testte zaman/mesafe eşiklerini gevşek tut.
- Ekran görüntüsü/video: pencereyi `open` ile kapatma yarışına sokma; video için Movie Maker
  (`--write-movie f.png --fixed-fps 30`) kullan (odak/AppNap sorunu yok).
- Workflow'lar oturum limitinde ÖLÜR ve sonuç kaybolur → kritik üretim inline.
- FONT KURALI (fontTools cmap taramasıyla kesinleşti): LilitaOne'da Ş/ş/İ/Ğ/ğ, TitanOne'da İ
  YOK → Türkçe metin SADECE Bangers veya Baloo2 (ikisi TAM). LilitaOne artık kullanılmıyor.
  Godot 4: UNSHADED materyal emission RENDER ETMEZ.
- macOS'ta `timeout` yok → `perl -e 'alarm N; exec @ARGV' -- cmd`.

## Oyun-başına notlar (dört benchmark da KAPALI — kalan tek şey kullanıcı testi)
- **Dash:** karakter mağazası/equip UI VAR (menus_dash.gd, `equipped` SaveBus), 5 perkin 5'i
  kodda işleniyor (b: her 10. çörek, c: mıknatıs+3sn, d: kalkan, e: fever, f: hız).
  `tests/daily_dump.gd` TEST DEĞİL — günlük determinizm karşılaştırma aracı (PASS basmaz).
- **Tumble:** tuzaklar: sync_to_physics gövdeye fizik-dışı transform SESSİZCE yok sayılır;
  Godot aktivitesi `am start` ile AÇILMAZ (not exported) → monkey -c LAUNCHER; seyirci
  varyantları YALNIZ paketli GLB'lerden; "No loader" hatası gerçek eksik-asset sinyali olabilir.
- **Market:** smoke'taki `mp` kontrolü bitişik-hücre merge olasılığıdır; KİRLİ SAVE ile
  `day=9` yüklenir ve mp=false sahte FAIL üretir (aşağıdaki save-silme kuralı).
- **Bash (2026-07-22 kostüm+müzik cilası):** stil-puanı cüzdanı `bash_style_total`
  (görev sonu hype skoru; won tam / fail yarı), menüde KOSTÜMLER paneli (12 kostüm 4×3;
  cosmetics.json'da 12 var — 7+ perk'siz yalnız-görsel), seçim = SaveBus + reload
  (perk `*=` çarpanları reapply'da ÇİFT uygulanır → canlı-uygulama YASAK),
  `BiboRig.set_body_tint()` kostüm rengini gövdeye işler (kanıt: Volt → #57E3FF materyalde).
  Bölge-özel müzik: REGION_MUSIC[4] (Run Amok / Monkeys / Fluffing / Sneaky, 112k mp3;
  lisans README + credits_extra güncel); pitch-scale hilesi kalktı; boss override sürer.

## TEST KOŞMA KURALI (2026-07-22'de yeniden yendik!)
Smoke'lar temiz save VARSAYAR. Kirli save ile: tumble `select_course` kilit testi sapar →
`_movers[0]` boş-dizi crash; market `day=9` yüklenir → mp=false. HER testten önce:
`rm -f "$HOME/Library/Application Support/Godot/app_userdata/<Oyun Adı>/<id>.save"`
Dört oyunun tam seti temiz save ile 21/21 PASS (2026-07-22).
- SES: 4 oyunda gerçek müzik = Kevin MacLeod CC-BY 4.0 (atıf her assets/LICENSES/README.md'de;
  mağaza fazında in-app credits ZORUNLU). FreePD.com KALICI KAPALI — CC0 müzik için artık yok.
  incompetech URL deseni: https://incompetech.com/music/royalty-free/mp3-royaltyfree/<Ad>.mp3
- Not: sistem diski dolabiliyor — Movie Maker karelerini /Volumes/ZA/Umuty/.tmp-frames/
  altına yaz (gitignore'da); ~/Library/Caches/Godot şişerse temizlenebilir.

- **Tumble yakalama kancası:** `TUMBLE_COURSE=<i>` env + movie-maker = istenen kursun kare kanıtı. Kilit açma timer İÇİNDE olmalı: `_ready` başında set edilen SaveBus değerini gövdedeki configure diskten geri eziyor (select_course sessizce reddeder — iki tur yedik).
- **Tumble çark kuralı:** çark platformu w≥10, süpürme-sonu→sağ kenar ≥3.3m; bonk = 0.9m geri-itme + 0.45s stun (fail değil). Mover'a atlayış hep y+0.4 statik basamaktan (D1 VİNÇ BAHÇESİ geometrisi kanon).
- **Görsel regresyon tuzağı (Tumble'dan ders):** platform 'kenar şeridi' tam kapak çıktı — palet değişiklikleri üstte GÖRÜNMÜYORDU. Renk doğrulaması gözle değil piksel-örneklemeyle (PIL getpixel) yapılır; beklenen hex ile karşılaştır.
- **Tumble boşluk kuralı ek:** cv+ bandından HAREKETLİ (mover) hedefe ≤4.0 (statik hedef ≤4.6 kalır).
- **GDScript tuzağı (Dash'ten):** `const` dizilere runtime `append` SESSİZCE başarısız olur — hata yok, dizi değişmez. Testler üretim API'siyle veri doğurmalı (spawn_one gibi), sabitleri mutasyonla değil.

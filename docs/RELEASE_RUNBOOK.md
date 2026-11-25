# Umuty — Yayın Çalıştırma Kılavuzu (Android + iOS)

Bu belge on bir oyunun mağazaya çıkışı için **kalan adımları** ve her adımın
**neden gerekli olduğunu** anlatır. Kod tarafındaki hazırlık tamamlandı; aşağıdaki
iki şey **yalnız hesap sahibi tarafından** yapılabilir çünkü kimlik bilgisi içerir.

Durum tarihi: 2026-11-20 · Godot 4.6.2 · Xcode 27.2

---

## 0. HER PAKETTEN ÖNCE — VARLIKLARI YENİDEN İÇE AKTAR

```bash
for g in aurora-2048 bibo-bash bibo-dash bibo-market bibo-tumble \
         card-royale ilmek night-hunt okey-classic payanda sudoku-mozaik; do
  godot --headless --path games/$g --import
done
python3 tools/qa/standards.py     # hepsi "TAZE" olmalı
```

**Neden bu madde en başta:** Godot varlığı kaynaktan değil
`.godot/imported/` içinden yükler. Kaynağı değiştirmek tek başına hiçbir şey
yapmaz; yeniden aktarma yalnız editör açılınca ya da `--import` ile olur.
`-s script` ile koşmak da aktarmaz.

**Ölçülen olay (2026-09-28):** bibo-market'in 251 ses dosyası 27 Eylül'de
yeniden normalleştirilmişti; `.godot/imported` ise **21 Ağustos** tarihliydi.
Yeniden aktarınca aynı dosyanın boyutu **7.177 → 6.658 bayt** değişti — oyun
aylardır eski sesi çalıyordu ve ~1.400 dosyalık ses yüksekliği çalışması
pakete hiç girmemişti. Sekiz oyunun sekizinde de bayat varlık vardı.

`standards.py`'nin tazelik denetimi bunu kaçırıyordu (her kaynağı önbelleğin
EN YENİ dosyasıyla kıyaslıyor, 938 satır gürültü basıyordu); düzeltildi ve
karşı sınandı. Artık ölçüt Godot'un kendi `source_md5` kaydı.

---

## 1. Hazır olanlar (kod tarafı tamam)

> ⚠ **2026-11-20'de yeniden ölçüldü.** Tablo "8/8" diyordu; proje sayısı
> artık **11** (`payanda` 2026-11-12, `ilmek` 2026-11-19 eklendi). Aşağıdaki
> her satır bugün on bir projede tek tek sayıldı.
> Üreten komutlar:
> `grep -m1 'target_sdk\|min_sdk\|min_ios_version' games/*/export_presets.cfg`
> · `grep -c 'export_format=1\|use_gradle_build=true' games/*/export_presets.cfg`
> · `ls -d games/*/android/build`
> · `find games/<oyun>/assets/branding -name 'icon_*.png'`
>
> (2026-10-31'deki önceki düzeltme "6/6" diyen dört satırı ve
> `target_sdk=35` · `min_ios 13.0` iddiasını düzeltmişti.)

| şey | durum |
|---|---|
| Android Release preset (AAB) | **11/11** projede var — `export_format=1`, `use_gradle_build=true` |
| Android Gradle derleme şablonu | **11/11** projede kurulu (`games/*/android/build`, gitignore'da) |
| iOS preset | **11/11** projede var — Xcode projesi üretir |
| Uygulama ikonları | **11/11** oyun için üretildi: `assets/branding/` altında `icon_1024` (App Store), `icon_512` (Play), `icon_192` (launcher), `icon_adaptive_fg/bg/mono` (432 uyarlanabilir) |
| Mağaza ikonu + öne çıkan görsel | **11/11** oyunda `store/icon-512.png` + `store/feature-graphic.png` |
| Gizlilik bildirimi | Godot iOS dışa aktarımında `PrivacyInfo.xcprivacy` otomatik üretiliyor |
| Yerelleştirme | 5 dil (tr/en/de/es/fr) — iOS `.lproj` klasörlerine olduğu gibi geçiyor |
| Hedef API | Android **`target_sdk=36`**, `min_sdk=24` · iOS **`min_ios_version=15.0`** |

**Doğrulandı:** iOS dışa aktarımı gerçek bir Xcode projesi üretiyor
(`.xcodeproj` + `.xcframework` + `MoltenVK` + `.pck`) ve `gl_compatibility`
derleyicisi iOS'ta REDDEDİLMİYOR — dışa aktarma yalnız Ekip Kimliği eksikliğinden
duruyor.

---

## 2. Sizin yapmanız gerekenler

### 2.1 Android — sürüm anahtar deposu (keystore)

> ✅ **HAT UÇTAN UCA DOĞRULANDI — son ölçüm 2026-11-11.** Depo dışında tek
> kullanımlık bir sınama anahtarıyla **sekiz oyunun sekizinde de yayın AAB'si
> üretildi ve sekizinin imzası `jarsigner -verify` ile doğrulandı.** Yani bu
> bölümün eskiden söylediği "altı projenin dışa aktarımı hatada duruyor" artık
> doğru değil: hattın kendisinde kusur yok, **tek eksik sizin gerçek
> anahtarınız.** Sınama anahtarı depoya girmedi ve hiçbir çıktısı
> yayımlanmayacak (`/Volumes/ZA/.umuty-dogrulama/`, 30 gün geçerli).
>
> Ölçülen çıktılar (2026-11-11, önce sekiz projede `--import`):
> aurora 27 · bash 35 · dash 33 · market 36 · tumble 33 · card-royale 28 ·
> night-hunt 26 · okey 26 MB. (8 Kasım'a göre sekizi de küçüldü.)
> Paket içeriği: yalnız `lib/arm64-v8a/`, `THIRD_PARTY_LICENSES.txt` pakette.
>
> ⚠ **Bu ölçüm o günün SEKİZ oyununu kapsıyor.** `payanda` (2026-11-12) ve
> `ilmek` (2026-11-19) listeye sonradan girdi; ikisinin yayın AAB'si bu
> uçtan uca denemeden GEÇMEDİ. Ön ayarları hazır (yukarıdaki tablo 11/11),
> ama "üretildi ve imzası doğrulandı" cümlesi onlar için henüz yazılamaz.

Anahtar verilmediğinde dışa aktarma şu hatada durur:
`Kod İmzalama: Sürüm anahtar deposu bulunamadı, dışa aktarılamıyor.`

Anahtar deposu bir **kimlik bilgisidir** ve parolası vardır; bu yüzden onu ben
oluşturmadım. Şu komutu **siz** çalıştırın (parolayı komut sorunca girin):

```bash
keytool -genkeypair -v -keystore ~/umuty-release.keystore -alias umuty -keyalg RSA -keysize 4096 -validity 10000
```

> ⚠ Bu dosyayı ve parolasını **kaybetmeyin**. Google Play bir uygulamanın sonraki
> güncellemelerini yalnız aynı anahtarla imzalanmışsa kabul eder; kaybederseniz o
> uygulamayı bir daha güncelleyemezsiniz. Depoya **koymayın** — `.gitignore`'da değil,
> tamamen depo dışında tutun.

### ⛔ PAROLAYI `export_presets.cfg` İÇİNE **YAZMAYIN**

Bu kılavuz daha önce parolayı doğrudan `export_presets.cfg` içine yazdırıyordu.
**O talimat tehlikeliydi ve kaldırıldı.** Sebebi 2026-08-12 denetiminde ölçüldü:

- `export_presets.cfg` **git tarafından izleniyor** (`git ls-files` ile
  doğrulandı: aurora-2048, bibo-dash, bibo-market, bibo-tumble, card-royale).
- `.gitignore`'da keystore/parola için hiçbir kalıp yoktu (eklendi).
- Yani talimat harfiyen uygulansa imzalama parolası **commit'e girerdi**. Depo
  GitHub'a gönderildiği an (`docs/REPO_SETUP.md` bunu hedefliyor) parola herkese
  açık olur ve **git geçmişinden silmek de yetmez** — commit'i alan herkeste kalır.
- Sonucu ağırdır: sızan release keystore + parola ile bir başkası **sizin
  uygulamanız gibi görünen güncelleme imzalayabilir**. Google Play güncellemeyi
  yalnız aynı anahtarla imzalanmışsa kabul ettiği için, anahtar sizin kimliğinizdir.

### Doğru yol: ortam değişkeni

Parola diske hiç yazılmaz, yalnız derleme yapan kabuk oturumunda yaşar:

```bash
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$HOME/umuty-release.keystore"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="umuty"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="<parolanız>"
```

`export_presets.cfg` içindeki `keystore/release*` alanları **BOŞ KALIR** — bugün
on birinde de boş (2026-11-20'de sayıldı), öyle kalmalı. Godot bu
değişkenleri okuyup imzalar.

> Parolayı kabuk geçmişine de düşürmemek için komutun başına bir BOŞLUK koyun
> (zsh'de `setopt HIST_IGNORE_SPACE` gerekir) ya da parolayı bir parola
> yöneticisinden okutun. Parolanızı bu depoya, bir belgeye ya da bir sohbete
> yazmayın — gerekmiyor.

Sonra AAB üretimi:

```bash
/Users/macbook/.local/bin/godot --headless --path games/bibo-bash --export-release "Android Release" build/android/bibobash-release.aab
```

### 2.1b Gizlilik politikası adresi — SAYFA HAZIR, PAYLAŞIM SİZDE

Metin 2026-11-08'de yayımlanabilir bir sayfaya dönüştürüldü:

    https://claude.ai/artifact/LcCnZEEgyZQc7cXgAyTAC9

İki dilli (TR/EN), her iddianın sayısal dayanağı sayfanın içinde. Şu an
**ÖZEL**; mağazalar genel erişime açık adres istiyor, yani sayfanın Paylaş
menüsünden "bağlantısı olan herkes" yapılmalı. Kendi alan adınıza koymak daha
iyidir — kaynak her hâlükârda `docs/PRIVACY_POLICY.md`.

### 2.2 iOS — Apple Developer hesabı ve Ekip Kimliği

Dışa aktarma şu hatada duruyor: `App Store Ekip Kimliği belirtilmemiş.`

Gerekenler:
1. **Apple Developer Program** üyeliği (yıllık ücretli). Onsuz App Store'a gönderim yok.
2. Üye olduktan sonra Ekip Kimliğiniz (10 karakterli) developer.apple.com hesap
   sayfasında görünür. Her projede `export_presets.cfg` → `iOS` bölümüne yazın:
   `application/app_store_team_id="XXXXXXXXXX"`
3. Xcode'da hesabınızla oturum açın (Settings → Accounts) ki imzalama profilleri insin.

Sonra Xcode projesi üretimi ve arşivleme:

```bash
/Users/macbook/.local/bin/godot --headless --path games/bibo-bash --export-release "iOS" build/ios/BiboBash.xcodeproj
```

Ardından üretilen `.xcodeproj`'i Xcode'da açıp **Product → Archive** ile gönderin.

---

## 3. Bu Mac'te ÖLÇÜLEN engeller (yayını durdurmuyor, doğrulamayı durduruyor)

### 3.1 ÇÖZÜLDÜ — iOS Simulator çalışıyor

> ⚠ **2026-11-20'de yeniden ölçüldü.** Bu bölüm "`xcrun simctl` yanıt
> vermiyor, `sudo xcodebuild -runFirstLaunch` gerekiyor" diyordu. **Artık
> doğru değil** ve bu engel yayın hattından düşmüştür.

Ölçüm: `xcrun simctl list devices available` normal dönüyor ve iOS 27.0
çalışma zamanı kurulu (iPhone 18 Pro · 18 Pro Max · 17e · Air · 17).
Xcode sürümü **27.2** (Build 27B52).

Oyunları simülatörde koşturan araç:

```bash
python3 tools/qa/ios_sim.py
```

Apple **Ekip Kimliği gerekmez** — Team ID yalnız gerçek cihaza imzalı
kurulum ve App Store yüklemesi için gerekir; simülatöre kurulum imza
istemez.

### 3.1b ÇÖZÜLDÜ — Xcode projesi artık derleniyor

Godot'un ürettiği Xcode projesi Xcode 26.6 ile olduğu gibi DERLENMİYORDU:

```
Undefined symbols for architecture arm64:
  "value witness table for Builtin.NativeObject" ... GeneratedAssetSymbols.o
```

Xcode 15+ varlık kataloğu için Swift sembol dosyası üretiyor; Godot'un hedefi hiçbir
Swift kütüphanesi bağlamadığı için bağlama düşüyordu. Yedi deneme sonrası çözüm tek
bir ayar: `ASSETCATALOG_COMPILER_GENERATE_ASSET_SYMBOLS=NO`.

**Doğrulandı — üretilen paket:** arm64 ikili · `com.umuty.bibotumble` · sürüm 1.0.0 ·
gömülü ikonlar (`AppIcon60x60@2x.png`, `Assets.car`) · `PrivacyInfo.xcprivacy` ·
beş dilin `.lproj` klasörü · derlenmiş açılış ekranı. İmza dışında eksik yok.

Zincir betiğe alındı: `tools/assets/build_ios.sh <oyun>`

⚠ Tuzak: aynı türetilmiş-veri kökünde daha önce simülatör derlemesi yapıldıysa
bağlayıcı simülatör dylib'ini kapıyor. Betik her koşuda temizler.

### 3.2 Godot'un iOS simülatör kütüphanesi x86_64-only

`ios.zip` şablonundaki dilim `ios-arm64_x86_64-simulator` diye ADLANDIRILMIŞ ama
`lipo -info` ile ölçüldüğünde **yalnız x86_64** içeriyor:

```
libgodot.a is architecture: x86_64        (ios-arm64_x86_64-simulator dilimi)
libgodot.a is architecture: arm64         (ios-arm64 dilimi — CİHAZ, doğru)
```

Sonuç: Godot'un hazır şablonuyla Apple Silicon Mac'te simülatör hedefi
**arm64 olarak derlenemez**; `-arch arm64` bağlama adımında
`Undefined symbols for architecture arm64` verir.

> ⚠ **"`-arch x86_64` derle, Rosetta ile koştur" çözümü ARTIK GEÇERSİZ.**
> Bu bölüm eskiden onu öneriyordu. Ölçüldü: **iOS 27 çalışma zamanı x86_64
> uygulamayı reddediyor** ("geliştirici güncellemeli").

Bugünkü çözüm `tools/qa/ios_sim.py` içinde yazılı ve otomatik: motorun
simülatör kitaplığı arm64 olarak kaynaktan derlenip
(`platform=ios target=template_debug arch=arm64 ios_simulator=yes`)
xcframework'ün simülatör dilimine `lipo -create` ile eklenir. Derlenmiş
kitaplık depo DIŞINDA tutulur:
`/Volumes/ZA/.umuty-qa/ios/libgodot.ios.template_debug.arm64.simulator.a`.
**Yalnız simülatör dilimi değişir**; cihaz (`ios-arm64`) dilimi resmî kalır.

**Bu, mağazaya çıkışı etkilemez** — gönderim `ios-arm64` cihaz dilimini
kullanır ve o dilim doğru.

---

## 4. Henüz yapılmamış olanlar

> ⚠ **2026-11-08'de bu bölüm BAŞTAN ÖLÇÜLDÜ.** Dört maddenin üçü artık
> geçerli değildi; liste güncellenmeseydi var olmayan işler için zaman
> harcanırdı. Aşağıda yalnız ÖLÇÜLMÜŞ gerçek durum var.

| eski madde | bugünkü ölçüm |
|---|---|
| "5 oyunda öne çıkan görsel eksik, card-royale'de hiç kare yok" | ❌ **artık doğru değil** — 11/11 oyunda `store/feature-graphic.png` var; 22 takımda 94 mağaza karesi (sekiz oyun 4+4, `ilmek`/`payanda`/`sudoku-mozaik` 5+5). `tools/qa/magaza.py` → **0 eksik · 0 uyarı** (2026-11-20) |
| "arayüzde gizlilik politikası bağlantısı yok" | ❌ **artık doğru değil** — 11/11 oyunun `scripts/` ağacında gizlilik metni/bağlantısı geçiyor (`magaza.py` metin denetimi; dört bibo oyununda kaynak `game_shell.gd` → `SHELL_PRIVACY`) |
| "reklam / uygulama içi satın alma altyapısı yok" | ✅ **hâlâ doğru ve KASITLI** — `ad_bus.SERVIS_BAGLI = false`, sıfır ağ çağrısı, tek izin `VIBRATE`. Gelir modeli eklenirse gizlilik metni ve izinler yeniden yazılmalı |
| "`export_filter=all_resources` ölçülmedi" | ✅ **ÖLÇÜLDÜ, SORUN DEĞİL** (aşağıda) |

### `export_filter="all_resources"` — ölçüm sonucu

Yayın AAB'leri açılıp içerik tartıldı:

| oyun | varlık (sıkıştırılmamış) | ortak (sıkıştırılmış) | arm64 kitaplık | **cihazın indireceği** |
|---|---|---|---|---|
| bibo-bash | 16,3 MB | 17,0 MB | 23,7 MB | **40,7 MB** |
| aurora-2048 | 3,5 MB | 5,7 MB | 23,7 MB | **29,3 MB** |
| night-hunt | — | 3,9 MB | 23,7 MB | **27,6 MB** |

İki sonuç:

1. **Ağırlığın tamamına yakını motor kitaplığı**, varlık değil. `all_resources`
   yerine hedefli dışlama yapmak en iyi ihtimalle birkaç MB kazandırır ve
   oyunlar model yollarını çalışma anında dizeyle kurduğu için (bağımlılık
   taraması onları göremez) **kırılma riski taşır.** Değmez.
2. **Yalnız `arm64-v8a` sevk ediliyor** — x86_64/armeabi-v7a yok. Play AAB'yi
   ABI'ye göre böldüğü için indirilen boyut 27,6–40,7 MB; hücresel indirme
   sınırlarının çok altında.

Not: bu sayılar 2026-11-08'deki ölü varlık temizliğinden SONRAKİ hâldir
(~2200 dosya depo dışına alınmıştı).


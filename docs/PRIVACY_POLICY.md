<!-- ═══════════════════════════════════════════════════════════════════════════
     BU DOSYA TEK GEÇERLİ KAYNAKTIR (2026-08-12 denetimi)
     ═══════════════════════════════════════════════════════════════════════════

     Depoda SEKİZ ayrı gizlilik belgesi bulundu:
       docs/PRIVACY_POLICY.md            ← BU DOSYA, tek geçerli olan
       store/privacy-policy.tr.md · store/privacy-policy.en.md
       store/{chaos-street-arena,meme-dash-arena,merge-shitpost-market,
              parkur-fail-simulator}/privacy.json   ← ESKİ oyun adları, geçersiz
       games/aurora-2048/store/PRIVACY.md · games/card-royale/store/PRIVACY.md
     Çelişen metinlerin yayımlanması uyum riskidir; yayına ÇIKARKEN yalnız bu
     dosyanın içeriği kullanılmalı, ötekiler ya buraya yönlendirmeli ya silinmeli.

     ── VERİ SORUMLUSU BİLGİLERİ DOLDURULDU (2026-08-13) ──
       [x] Veri sorumlusu : Umut Amal
       [x] Ülke           : Türkiye
       [x] İletişim       : umutamalusa@gmail.com
     Sahibi tarafından verildi ve dört yerde birden yazıldı (TR §6, TR künye,
     EN §6, EN künye). Değişirse DÖRDÜNÜ birden güncelle — biri eskide kalırsa
     aydınlatma metni kendi içinde çelişir.

     ── REKLAM SERVİSİ BAĞLANDIĞI GÜN BU BELGE YANLIŞ BEYANA DÖNER ──
     Aşağıdaki §1 ve §2 "reklam ve analitik içermezler", "reklam ya da analitik
     SDK'sı yok" diyor. BUGÜN DOĞRU: kodda yalnız yer tutucu var, gerçek AdMob
     bağlı değil. Ama gelir kararı (docs/KALAN_ISLER.md §5) kayıpta video reklam
     yönünde ve `ad_bus.gd` kancaları yerinde duruyor.
     AdMob bağlandığında ŞUNLAR EKLENMEK ZORUNDA:
       · reklam kimliği toplandığı (Android AAID / iOS IDFA),
       · Google'ın veri işleyici sıfatı ve AB aktarımı,
       · AB kullanıcıları için onay (UMP/CMP) mekanizması,
       · Play "Veri Güvenliği" formu ve Apple gizlilik etiketi ile TUTARLILIK,
       · §2'deki izin cümlesi.
         2026-08-12'de "hiçbir izin yok" yazıyordu ve o gün doğruydu.
         **2026-09-24'te YANLIŞ BEYANA DÖNDÜ**: dokunsal geri bildirim için
         sekiz oyunun ikişer Android ön ayarına `permissions/vibrate=true`
         eklendi ve metin güncellenmedi. Bir tarama yakaladı, düzeltildi.
         Ders: izin eklemek TEK BAŞINA bir kod değişikliği değil, bir BEYAN
         değişikliğidir.
         ✅ **2026-11-08: NÖBETÇİ ARTIK GERÇEK.** `release_gate.denetim_izin_beyani`
         yazıldı ve `denetim_paket_izinleri` eklendi — ikincisi ÜRETİLEN AAB'nin
         manifestindeki `uses-permission` satırlarını beyanla karşılaştırır
         (önayarı değil, ürünü). Aşağıdaki eski uyarı tarihsel kayıt olarak
         duruyor.
         ⚠ **2026-10-31 (TARİHSEL): o gün bu satır bir NÖBETÇİ UYDURUYORDU.** Burada
         `release_gate.denetim_izin_beyani`'nın "artık ikisini karşılaştırdığı"
         yazılıydı; **öyle bir fonksiyon YOK.** Ölçüm:
         `grep -rn 'izin_beyani' tools/` → 0 eşleşme ·
         `grep -n 'vibrate\|permissions/' tools/qa/release_gate.py` → 0.
         release_gate'in 34 `denetim_` fonksiyonundan hiçbiri izin denetlemiyor.
         Beyan bugün DOĞRU (satır 73-76, 119 `VIBRATE`'i yazıyor) ama onu
         koruyan bekçi mevcut değil — yani aynı hata bir daha yapılabilir ve
         yine hiçbir kapı görmez. **Gerçek bir `denetim_izin_beyani` yazılmalı:**
         sekiz oyunun Android ön ayarlarındaki `permissions/*=true` kalemlerini
         bu dosyanın metniyle karşılaştıran bir denetim.
         AdMob ayrıca `INTERNET` ve `ACCESS_NETWORK_STATE` izinlerini ZORUNLU
         kılar; reklam eklendiği an bu cümle yine güncellenmelidir.
     Metni güncellemeden reklamlı sürüm yayımlamak YANLIŞ BEYANDIR.
     ═══════════════════════════════════════════════════════════════════════════ -->

# Gizlilik Politikası / Privacy Policy

**Kapsam:** Card Royale · Aurora 2048 · Bibo Dash · Bibo Tumble · Bibo Market ·
Bibo Bash · Okey Classic · Night Hunt · Mozaik Sudoku · Payanda · İlmek
**Sürüm:** 1.3.0 · **Son güncelleme:** 2026-11-20

<!-- KAPSAM DÜZELTİLDİ (2026-08-02): sekiz oyun var ama bu belge altısını
     sayıyordu; Okey Classic ve Night Hunt kapsam dışında kalmıştı. Kapsamda
     olmayan bir oyunu bu politikayla yayına vermek mağaza reddi sebebidir. -->

<!-- ⚠ KAPSAM YİNE GERİDE KALDI — VE AYNI SEBEPLE (2026-11-12).
     Yukarıdaki not 2026-08-02'de yazıldı ve dersi açıkça söylüyordu:
     "kapsamda olmayan bir oyunu bu politikayla yayına vermek mağaza reddi
     sebebidir." Buna rağmen DOKUZUNCU oyun (Mozaik Sudoku) yayın kapısından
     AÇIK notuyla geçti ve bu belgede adı YOKTU. Onuncu oyunun (Payanda)
     mağaza dosyaları yazılırken fark edildi.

     Sebep yapısal: kapsam listesi bir METİN ve hiçbir kapı onu oyun
     listesiyle karşılaştırmıyor. Aynı sınıf kusur bu dosyada bir kez daha
     yazılı duruyor (satır 44-54: "nöbetçi uyduruyordu"). Bir beyanı
     korumanın tek yolu onu ÖLÇEN bir denetim yazmaktır.

     YAPILACAK: `release_gate` içine `denetim_gizlilik_kapsami` — `games/`
     altındaki her oyunun adının bu belgenin kapsam satırında geçtiğini
     doğrulayan bir denetim. Onsuz bu satır on birinci oyunda yine
     geride kalır. -->

<!-- ⚠⚠ ÖNGÖRÜ GERÇEKLEŞTİ (2026-11-20). Yukarıdaki not "onsuz bu satır
     ON BİRİNCİ OYUNDA YİNE GERİDE KALIR" diyordu. Tam olarak o oldu:
     `İlmek` (11. oyun, 2026-11-19) kapsam satırında YOKTU; bugün eklendi.
     Denetim hâlâ yazılmadığı için üçüncü kez geride kalacak.

     AYNI TARAMADA DAHA AĞIR BİR KUSUR BULUNDU — §3'teki silme vaadi.
     Belge "oyun içinden VERİLERİ SIFIRLA ile temizleyebilirsiniz" diye
     söz veriyordu ve kapsamı "on oyunun hepsi" (TR) / "all eight games"
     (EN) yazıyordu; iki sayı birbirini de tutmuyordu. ÖLÇÜLDÜ: oyun içi
     sıfırlama denetimi SEKİZ oyunda var (aurora-2048 · bibo-bash ·
     bibo-dash · bibo-market · bibo-tumble · card-royale iki dokunuş
     onayıyla `SaveBus.wipe()` çağırıyor; night-hunt `scripts/ui/hud.gd`
     ve okey-classic `scripts/ui/menu_view.gd` kendi uygulamasıyla),
     ÜÇ OYUNDA YOK: `ilmek` · `payanda` · `sudoku-mozaik`.

     Bu dosyanın kendi künyesi (satır 148-166, `save_bus.gd`) bu sınıfı
     şöyle tarif ediyor: "KVKK ve GDPR'de silme hakkının BİR MEKANİZMASI
     olmalı; çalışmayan düğme bu yükümlülüğü karşılamaz ve yanlış
     beyandır." Olmayan düğme de karşılamaz.

     ✅ ÇÖZÜLDÜ AYNI GÜN (2026-11-20). Metni kısmak yerine eksik denetim
     üç oyuna da EKLENDİ; §3 yeniden "hepsinde" diyor. Eklenen:
     `ilmek` ve `payanda` → `scripts/main.gd::_ayarlar_ac()`,
     `sudoku-mozaik` → aynı işlev, hepsi iki dokunuş onaylı ve beş dilde.

     NASIL DOĞRULANDI (üç ayrı ölçüm, "derleniyor" hiçbir şey kanıtlamaz):
       1. `tools/qa/derleme.py` → beş oyun da TEMİZ.
       2. Başsız sonda: `save_bus.gd` örneklenip gerçek kod yolu koşuldu —
          `has_method("wipe")` doğru, kayıt dosyası yazıldı, `wipe()` sonrası
          dosya YOK, değer varsayılana döndü, bellekteki durum BOŞ. Üçünde de.
       3. `sudoku-mozaik` ayarlar ekranının karesi alınıp GÖZLE bakıldı:
          düğme "DİL" ile "KAPAT" arasında, öteki satırlarla aynı boyda,
          çakışma ve yukarı kayma yok.

     ⚠ BU KÜNYEDE ÖNCE YANLIŞ BİR SATIR VARDI (2026-11-21'de düzeltildi).
     "ilmek ve payandada ayarlar ekranının kancası yok, o paneller
     ölçülmüyor" yazıyordu — İKİSİ DE YANLIŞTI. Sebep: `qa_ekran()`
     gövdesinin yalnız ilk 26 satırı okunmuştu, `"ayarlar"` kolu daha
     aşağıdaydı. Ölçülen doğru durum: her üç oyunda da `qa_ekran("ayarlar")`
     VAR ve üçü de `tools/qa/visual.py` TARGETS listesinde `#ayarlar` olarak
     kayıtlı; yani panel görsel gerileme kapısının kapsamında.
     Üç ekranın karesi de alınıp GÖZLE denetlendi: düğme DİL ile KAPAT
     arasında, öteki satırlarla aynı boyda, çakışma ve taşma yok. -->

<!-- ✅ NÖBETÇİ ARTIK VAR — VE ÖNCE BOŞA DÜŞÜYORDU (2026-11-21).
     Yukarıdaki YAPILACAK kapandı: `release_gate.denetim_gizlilik_kapsami`
     `games/` altındaki on bir oyunun MAĞAZA ADINI (`export_presets.cfg`
     → `package/name`) bu belgenin kapsam satırıyla karşılaştırıyor.

     AMA YEŞİLİ SINANMAMIŞTI, VE SINANDIĞINDA DÜŞTÜ. Denetim adı belgenin
     TAMAMINDA arıyordu. Oysa bu künyeler, kapsamdan düşmüş oyunların adını
     zaten taşıyor ("Mozaik Sudoku", "`İlmek` ... kapsam satırında YOKTU").
     Yani bir oyun kapsam satırından çıkarılsa bile adı KÜNYEDE geçtiği
     için kapı yeşil kalıyordu: olayı ANLATAN not, olayın tekrarını
     GÖRÜNMEZ kılıyordu. Karşıt test (aynı belge, üç senaryo):
         A  belge olduğu gibi                       → 0 hata  (doğru)
         B  "İlmek" YALNIZ kapsam satırından silindi → 0 hata  ✗ KUSUR
         C  "İlmek" belgenin her yerinden silindi    → 1 hata  (doğru)
     Düzeltmeden sonra: A=0, B=1, C=1. Arama artık yalnız kapsam bloğunda
     ve blok ayrıştırıcısı `kendini_sina()` içinde sekiz durumla sınanıyor.

     AYNI DESEN KOMŞU NÖBETÇİDE DE BULUNDU — daha pahalısı.
     `_beyan_edilmeyen_izinler` (izin beyanı denetimi) de izin adını belgenin
     tamamında ham alt dize olarak arıyordu. İki yolla boşa düşüyordu:
       · `ACCESS_NETWORK_STATE` bu belgede YALNIZ bir künyede geçiyor;
       · ve asıl ağır olanı, İNKÂR CÜMLELERİ beyan sayılıyordu — canlı metin
         "internet bağlantısı istemezler" ve "No camera, location, contacts,
         storage, microphone ... is requested" diyor. Yani bir oyun internet
         ya da kamera iznini açsa kapı "beyan edildi" der ve gerekçe olarak
         o izni REDDEDEN cümleyi gösterirdi.
     Kural daraltıldı: izin ancak KÜNYESİZ metinde KESME İŞARETLERİ arasında
     geçerse beyan sayılır (`VIBRATE`). Ölçüm: bu belgede kesme işaretli tek
     izin `VIBRATE`, ve depoda da 11/11 oyun yalnız `VIBRATE` talep ediyor
     (11 AAB'nin manifesti okundu: hepsi `android.permission.VIBRATE`, başka
     izin yok) — yani kural bugünü doğru sayıyor, yarın açılacak her yeni
     izinde ısırıyor. Karşıt test on durumla `kendini_sina()` içinde. -->


> ⚠️ **HÂLÂ YAPILACAK: BU BELGEYİ BİR ADRESTE YAYIMLA.** Veri sorumlusu bilgileri
> dolduruldu, ama Google Play uygulama listelemesinde bu belgeye **erişilebilir bir URL**
> ister. Belgeyi bir sayfaya (ör. GitHub Pages) yayımlayıp adresi Play Console'a
> ve App Store Connect'e gir. Metnin kendisi hazır; eksik olan yalnız barındırma.

---

## TÜRKÇE

### 1. Kısaca
Bu oyunlar **hiçbir kişisel veri toplamaz, saklamaz veya aktarmaz.** Hesap açmanız
gerekmez, internet bağlantısı istemezler, reklam ve analitik içermezler.

### 2. Bu iddianın dayanağı
Uygulamaların kaynak kodunda:
- ağ çağrısı yapan hiçbir bileşen yok (`HTTPRequest`, `HTTPClient`, `WebSocket` vb. **0** kullanım),
- reklam ya da analitik SDK'sı **yok** (AdMob, Firebase, vb.),
- Android paketleri **tek bir izin** talep eder: `VIBRATE` (titreşim).
  Kamera, konum, rehber, depolama, mikrofon, kişiler — **hiçbiri yok**.
  `VIBRATE` Android'de "normal" izin sınıfındadır: kullanıcıya sorulmaz, hiçbir
  veriye erişmez, yalnız cihazın titreşim motorunu çalıştırır. Oyun içindeki
  dokunsal geri bildirim için kullanılır ve ayarlardan kapatılabilir.

### 3. Cihazınızda saklananlar
Oyun ilerlemeniz **yalnızca cihazınızda** tutulur:
- en yüksek skorlar, açılan temalar/karakterler, ayarlar (ses seviyesi, titreşim, dil),
  bölüm/görev ilerlemesi.

Bu veriler uygulamanın özel alanında (`user://`) saklanır, başka uygulamalar erişemez ve
hiçbir sunucuya gönderilmez. **Uygulamayı kaldırdığınızda bu veriler de silinir** —
bu, kapsamdaki on bir oyunun hepsi için geçerlidir ve verinizi silmenin her
oyunda çalışan yoludur.

Bunun yanında **on bir oyunun hepsinde** oyun içinden ayarlar →
**VERİLERİ SIFIRLA** ile de temizleyebilirsiniz (iki dokunuş onayı ister;
geri alınamaz). Card Royale'de aynı işlev ayrı bir onay penceresiyle sorulur
(VAZGEÇ / SİL).

### 4. Çocuklar
Oyunlar veri toplamadığı için 13 yaş altı kullanıcılardan da veri toplanmaz.

### 5. Üçüncü taraflar
Uygulamalar üçüncü taraf servislerle veri paylaşmaz. **Müzik tamamen özgündür**
(© Umuty, kod ile bestelendi); ses efekti, model ve yazı tipi varlıkları açık
lisanslıdır (CC0 / OFL-1.1); atıflar oyun içinde ⚙ → **KREDİLER** ekranında
gösterilir.

### 6. Haklarınız (KVKK / GDPR)
Kişisel veri işlenmediği için erişim, düzeltme, silme veya taşınabilirlik talepleri için
işlenecek bir kayıt bulunmamaktadır. Yine de sorularınız için: umutamalusa@gmail.com.

### 7. Değişiklikler
Bu politika değişirse güncel sürüm aynı adreste yayımlanır ve "son güncelleme" tarihi
değiştirilir. Veri toplamaya başlayan bir sürüm yayımlanırsa, politika **yayından önce**
güncellenir.

**Veri sorumlusu:** Umut Amal · Türkiye · umutamalusa@gmail.com

---

## ENGLISH

### 1. In short
These games **collect, store and transmit no personal data.** No account is required,
no internet connection is needed, and there are no ads or analytics.

### 2. Basis for this claim
In the applications' source code:
- there is no networking component (`HTTPRequest`, `HTTPClient`, `WebSocket`: **0** uses),
- there is **no** advertising or analytics SDK (AdMob, Firebase, etc.),
- the Android packages request exactly **one permission**: `VIBRATE`.
  No camera, location, contacts, storage, microphone or contacts permission is
  requested. `VIBRATE` is a "normal" permission on Android: it is not prompted
  for, it grants access to no data, and it only drives the device's vibration
  motor. It is used for in-game haptic feedback and can be switched off in the
  settings.

### 3. What is stored on your device
Your progress is kept **only on your device**: high scores, unlocked themes/characters,
settings (volume, haptics, language) and level/mission progress.

This is stored in the app's private area (`user://`), is not accessible to other apps and
is never uploaded. **Uninstalling the app deletes it** — this holds for all eleven
games in scope and is the way to erase your data that works in every one of them.

In addition, **all eleven games** let you clear it at any time from
settings → **RESET DATA** inside the game (it asks for a second tap to
confirm; the action cannot be undone). In Card Royale the same action is
confirmed through a separate dialog (CANCEL / DELETE).

### 4. Children
Because the games collect no data, no data is collected from users under 13 either.

### 5. Third parties
The apps share no data with third-party services. **The music is fully original**
(© Umuty, composed in code); sound effects, models and fonts are openly licensed
(CC0 / OFL-1.1); attributions are shown in-game under ⚙ → **CREDITS**.

### 6. Your rights (GDPR / KVKK)
As no personal data is processed, there are no records to access, rectify, erase or port.
For questions nonetheless: umutamalusa@gmail.com.

### 7. Changes
If this policy changes, the current version is published at the same address and the
"last updated" date is revised. If a release begins collecting data, this policy will be
updated **before** that release ships.

**Controller:** Umut Amal · Türkiye · umutamalusa@gmail.com

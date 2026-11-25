# ELLE TEST BULGULARI — 2026-08-29/30

Oyunlar Android emülatöründe (Pixel, 1080×2220, `-gpu host`) **gerçekten
oynanarak** incelendi. Her madde ya cihazda görüldü ya da headless ölçümle
sayısal olarak kanıtlandı. **Tahmine dayanan hiçbir madde yok** — doğrulanamayan
şüpheler en altta ayrı başlıkta.

Cihaz dili İngilizceye alındı; yerelleştirme kusurlarının çoğu ancak böyle görünür.

---

## 1 · Duraklatma panelinde GERİ düğmesi panelden taşıyordu

**Oyunlar:** bibo-bash · bibo-dash · bibo-market · bibo-tumble (dördü de)

Cihazda görüldü: panelin sarı çerçevesi GERİ düğmesinin ortasından geçiyordu.
Headless ölçüm (`tests/panel_yerlesim.gd`):

```
ÖNCE:  panel=518   GERİ altı=522     → 4 px taşma
SONRA: panel=560   GERİ altı=550     → 10 px pay
```

**Kök neden — iki sabit varsayımın çakışması.** `_style_btn` düğmeyi dokunma
hedefi için 64→88 px büyütüyor ve dengelemek için `position`ı yukarı kaydırıyor.
`_sheet_fit` ise düğmeyi *tasarım* yüksekliğine (60) göre yeniden konumlandırıp
bu dengelemeyi siliyordu.

**Düzeltme:** `_style_btn` tasarım ölçüsünü `ui_tasarim` üstverisinde saklıyor;
`_sheet_fit` kaymayı yeniden uyguluyor.

## 2 · Duraklatma düğmeleri 10 px üst üste biniyordu

**Oyunlar:** dördü de · aynı ölçümle bulundu

Satır aralığı 78 px, gerçek düğme yüksekliği 88 px. Ölçülen tabanlar/tepeler:
`92→180`, `170→258`, `248→336`, `326→414` — her komşu çifti **10 px** biniyor,
yani kenara yapılan dokunuş yanlış düğmeye gidiyordu.

Kodun kendi yorumu bu tuzağı zaten yazmış ("aksi halde 88 px'lik alanlar
KOMŞUYLA ÇAKIŞIRDI") ama duraklatma paneline uygulanmamıştı.

**Düzeltme:** `const SATIR_ARA := 92.0`. Ölçüm sonrası boşluk: her arada +4 px.

**Regresyon kilidi:** `tests/panel_yerlesim.gd` (4 oyunda) — gerçek
dikdörtgenleri ölçer, taşma ve çakışmayı reddeder.

## 3 · bibo-tumble HUD'unda sayaçlar yıldızların altında kalıyordu

Cihazda "FLIP 0" ve "SAVE 0" okunamıyordu; yıldız rozetleri üstlerine biniyordu.

**Kök neden:** yine iki sabit varsayım. (a) Sayaçlar tek `Label` içinde ELLE
BOŞLUKLA hizalanıyordu (`"CESARET" + 12 boşluk + "TAKLA %d ..."`); (b) yıldız
satırı etikete göre **sabit +118 px**'e konuyordu. İkisi de Türkçe "CESARET"
genişliğine ayarlıydı; İngilizcede sözcük "NERVE"e kısalınca hizalama kaydı.

**Düzeltme:** boşlukla hizalama kaldırıldı; sözcük genişliği `get_string_size`
ile ölçülüp yıldızlar ve sayaç ona göre diziliyor. Yeni anahtarlar:
`TMB_BRV_WORD`, `TMB_BRV_COUNT`.

## 4 · Oyun HUD'u ana menünün ardında duruyordu

**Oyunlar:** bibo-bash · bibo-market

bibo-dash ve bibo-tumble HUD'u menüde gizliyor ("HUD menüde susar"); diğer
ikisinde bu kural eksikti. Cihazda market menüsünde "⚡", "WALK", "+ SANDIK" ve
"ALBÜM" tuşları kartın çevresinde okunur hâldeydi.

Perde `MOUSE_FILTER_STOP` olduğu için dokunma geçmiyor — **kusur görsel,
işlevsel değil.** (İlk gözlemimde "etkileşimli" demiştim; perdeyi okuyunca
yanlış olduğu görüldü.)

**Düzeltme:** HUD gizli doğuyor, `on_play` kancasında görünür oluyor.

## 5 · Ayarlarda AÇIK/KAPALI her dilde Türkçe kalıyordu

**Oyunlar:** dördü de. `"%s: %s" % [caption, "AÇIK" ...]` — İngilizce arayüzde
"MUSIC: AÇIK". `SHELL_ON` / `SHELL_OFF` anahtarları `ui.csv`'de beş dilde zaten
vardı, yalnızca bu çağrı yerinde kullanılmamıştı.

## 6 · okey-classic: KURALLAR düğmesi menü kartından taşıyordu

Ölçüldü (`tests/menu_tasma.gd`): Türkçede düğme **196 px** çiziliyor (istenen
150 değil), sağ kenar `726 > kart 720`.

**Kök neden:** Godot düğmesi metin sığmazsa kendiliğinden genişler; `size` ve
`custom_minimum_size` atansa bile. Genişlik dile göre değiştiği için sabit
varsayılamaz. Yazı tipiyle elle ölçüm de yetmedi (biçem dolgularını saymıyor).

**Düzeltme:** `get_combined_minimum_size()` — Godot'un yetkili hesabı — ile
sağa hizalama. Test 5 dilde de taşma olmadığını doğruluyor.

## 7 · okey-classic: çevrilmemiş menü metinleri

| Yer | Sorun |
|---|---|
| `menu_view.gd:144` | `"KURALLAR"` anahtarı **hiçbir dilde yoktu** |
| `menu_view.gd:139` | `"🔒 %d kural seti kilitli — %s"` **hiçbir dilde yoktu** |
| `menu_view.gd:152` | `"BOT %d"` ve zorluk adları (Acemi…Uzman) ham Türkçe |
| `stats_view.gd:43,45,46` | üç satır ham; **kardeş satırları `tr()` kullanıyordu** |
| `stats_view.gd:49` | `"%d dk"` ham |
| `player_plate.gd:63` | `"PUAN %d"` — rakip levhasında |
| `variants.gd:161` | kilit cümlesi + grup adı ham |
| `main.gd:369,371` | `"berabere"`, `"Bot %d"`, `"Bot %d oynuyor"` — durum çubuğu |
| `table_view.gd:391` | `"GERİ AL"` ham; **üç kardeşi `tr()` kullanıyordu** |

`variants.gd` statik bir işlev: `tr()` oradan çağrılamıyor
("Cannot call non-static function"). `TranslationServer.translate()` kullanıldı.

## 8 · okey-classic: duraklatma menüsü perde yığıyordu

`pause_menu.gd:91` — `_build_inner()` yalnız `_panel`i siliyordu ama `_build()`
tam ekran bir `dim` ColorRect (alfa 0.76) daha ekliyor. **Her ses açma/kapama
basışı bir perde daha yığıyordu**; ekran giderek kararıyordu.

## 9 · okey-classic: "1 days in a row"

Günlük bonus satırı `%d gün üst üste` kalıbını dört dile birebir çevirmişti;
seri 1 iken İngilizce "1 days in a row" okunuyordu. Bonus değeri
`min(2+seri, 10)` olduğu için hep ≥3 — orada çoğul sorunu yok.

**Düzeltme:** 1'de de doğru okunan kalıplar (`%d-day streak`, `Serie %d`,
`racha de %d`, `série de %d`).

## 10 · bibo-market: 22 HUD mesajı + 250 içerik adı çevrilmemişti

`flash_merge` ile basılan 18 benzersiz mesaj (22 çağrı) ham Türkçeydi —
oyunun en çok okunan geri bildirimi.

Ayrıca `main.gd:473` ürün adını zaten `tr()`'den geçiriyordu, **ama karşılıklar
`ui.csv`'de yoktu**: 240 ürün + 8 bölge + 12 görev + 24 jeneratör adı her dilde
Türkçe kalıyordu. 250 benzersiz ad × 4 dil eklendi.

Görev ve bölge adları gösterim anında `tr()`'siz basılıyordu; sarıldı.
`_zincir_ad()` yedek dalı da `tr()`'siz idi ve `"ZİNCİR %d"` anahtarsızdı.

## 11 · Ölü ikiz: `_grow_touch`

Dört kabukta `_grow_touch` + `TOUCH_MIN_PX := 88.0` **tanımlı ama hiç
çağrılmıyor**; canlı kaynak `UiKit.TOUCH_MIN`. Aynı sayı iki yerde yazılı
olduğu için sonraki okuyucu yanlış kopyayı düzeltebilirdi. Ölü kopya silindi.

---

## Yanlış alarmlar — kayda geçirildi ki tekrar aranmasın

- **aurora-2048** (`KREDİLER`, `YENİ`, `GERİ`, `MOD`, `TEMA`, `KAPAT`):
  `_button` ve `_overlay_button` içeride `tr()` çağırıyor. Kusur yok.
  *(Aurora zaten DONDURULMUŞ; yalnız ses işi serbest.)*
- **card-royale** (10 dize): `_hud_button`, `_label`, `_btn` içeride `tr()`
  çağırıyor **ve** anahtarların dördü de en/de/es/fr'de mevcut. Kusur yok.
- **bibo-market `"BİBO MARKET"`** (`main.gd:2258`): dükkân tabelasında
  `Label3D`. Marka adı — çevrilmemesi doğru.
- **bibo-bash HUD'u "etkileşimli"** sanmıştım: perde `MOUSE_FILTER_STOP`,
  dokunma geçmiyor. Yalnız görsel kusurdu.

## Henüz doğrulanmadı

- `docs/KUSUR_TARAMASI.md`'deki ajan bulgularının işaretsiz maddeleri.
- bibo-bash, bibo-market ve night-hunt için ajan taraması oturum limitinde
  öldü; bu üçü elle taranmalı.

---

## AURORA-2048 — DONDURULMUŞ, DÜZELTİLMEDİ (kullanıcı kararı bekliyor)

`umuty-aurora-freeze-visuals`: aurora görsel/oynanış olarak DONDURULDU, yalnız
ses işi serbest. Bu oturumda dondurma **yalnız açılış ekranı için** açıldı.
Aşağıdakiler doğrulanmış kusurlardır ama **görsel/metin değişikliği gerektirir**,
bu yüzden dokunulmadı.

### Kod okunarak DOĞRULANDI

| Yer | Kusur |
|---|---|
| `systems/hud.gd:136` | `_toggle_mute()` metni `_mute_btn.text = _mute_glyph()` ile **doğrudan** yazıyor ve `tr()`'yi atlıyor. Düğme kurulumda `_button()` içinden çevriliyor; ilk basıştan sonra **beş dilde de** ham "SESSİZ"/"SES" kalıyor. |
| `main.gd:1287,1289` | **Önce biçimlendir sonra çevir** hatası: `"Bugün %d taşına ulaş" % t` önce `%d`'yi dolduruyor, sonra sonuç `tr()`'ye veriliyor. Sözlükteki anahtar `%d` içerdiği için **asla eşleşmez**; günlük görev satırı hiçbir dilde çevrilmez. |

### Ajan taramasından, henüz doğrulanmadı (18 madde)

Ölü kod (`main.gd:478`, `main.gd:427`, `board.gd:83`), eskimiş sayılar
(`main.gd:1163` tema eşiği, `main.gd:1142` mod sayısı), yanlış anda etkin
denetimler (`main.gd:446/462/484`), kırpılmayan etiketler (`hud.gd:57`,
`main.gd:1035/870/613`) ve `tr()`'siz dizeler (`main.gd:504/1043/1133/1135/1138`,
`hud.gd:132/163`). Tam liste: `docs/KUSUR_TARAMASI.md`.

**Karar gerekiyor:** aurora'nın dondurması bu kusurlar için açılsın mı?

---

## İKİNCİ TUR — ajan taramasından doğrulananlar

Ajan taramasının (`docs/KUSUR_TARAMASI.md`) maddeleri tek tek okunarak/ölçülerek
sınandı. Ajan, benim bağımsız olarak bulduğum **iki** kusuru (tumble yıldız
ofseti, ölü `_grow_touch`) da bulmuştu; bu güvenilirliğini artırdı — ama yine de
her madde ayrıca doğrulandı ve **ikisi çürütüldü**.

### 12 · okey: yuvarlak eylem düğmelerinde metin dört dilde taşıyordu

`round_button.gd` metni `draw_string(..., -1, fs)` ile çiziyordu: ne sarma ne
kırpma. Genişliği kendisi ölçüp ORTALADIĞI için uzun metin dairenin **iki
yanından birden** taşıyor.

ÖLÇÜLDÜ (`tests/yuvarlak_dugme_tasma.gd`, 5 dil × 6 düğme):

```
ÖNCE:  16 taşma. En kötüsü fr "OUVRIR AVEC DES SUITES" = 195 px, daire 80 px.
       Türkçe 0 taşma — bu yüzden hiç görülmemiş.
ARA:   sarma + punto küçültme  → 3 taşma
SONRA: 3 uzun çeviri kısaltıldı → 0 taşma
```

Düzeltme iki katmanlı: düğme artık boşluktan iki satıra sarıyor ve sığana kadar
puntoyu 11'e indiriyor (yarınki uzun bir çeviri de bozamaz); ayrıca fr "OUVRIR
SUITES"/"OUVRIR PAIRES" ve de "ORDNEN" olarak kısaltıldı.

> **Testin kendisinde bulunan tuzak:** ilk sürüm `_initialize()` içinde ölçüyordu
> ve orada `tr()` HENÜZ ÇEVİRMİYOR (`Loc` autoload'ının `_ready`i çalışmamış).
> Test beş dilde de Türkçeyi ölçüp "taşma yok" diyordu. Ölçüm birkaç kare
> beklenecek biçimde düzeltildi — o zaman 16 taşma ortaya çıktı.

### 13 · okey: çetele ve istatistik duraklatma perdesinin ARKASINDA açılıyordu

Duraklatma katmanı 30, çetele 25, istatistik 26. İkisi de duraklatma menüsünden
açılıyor (`main.gd:292-293`) ama altta çiziliyordu: **iki menü öğesi fiilen
çalışmıyordu** — oyuncu basıyor, ekranda hiçbir şey değişmiyor. 32/33'e alındı.

### 14 · okey: masa skinlerinin adları renkleriyle uyuşmuyordu

24 masa skininin rengi düzenli bir **ton çemberi** (12 ton × 2 parlaklık), adları
ise başka bir paletten. Ölçüldü:

| Ad | Renk | Gerçek ton |
|---|---|---|
| Klasik **Yeşil** | `#562020` | kırmızı |
| Gece **Mavisi** | `#9E6262` | pembe |
| **Zümrüt** | `#9E9E62` | haki |
| **Antrasit** | `#9E8062` | ten |
| **Nar** | `#20563B` | camgöbeği |
| **Safir** | `#562056` | macenta |

24 adın tamamı gerçek tonuna göre yeniden adlandırıldı (renkler DEĞİŞMEDİ —
görsel kimlik ve görsel referanslar korundu). Ayrıca 24 masa + 8 taş adının
**21'i ve 6'sı çevrilmemişti**; hepsi dört dile çevrildi.

### 15 · okey: rakip adları içerik dosyasında duruyordu ama ekrana çıkmıyordu

`data/content/botlar.json` 24 botu **adı** ("Kartal") ve kişilik etiketiyle
tanımlıyor; oyun bunu `_kisilik()` ile zaten yüklüyordu. Masadaki levhalarda ve
çetele başlıklarında yine de "Bot 1/2/3" yazıyordu. İkisi de gerçek ada bağlandı;
veri yoksa `tr("Bot %d")`ye düşer.

### 16 · okey: mağaza açıklaması katalogun çok gerisindeydi

`project.godot` "Normal Okey ve 101 Okey … dört zorluk" diyordu. Gerçek: **16
kural seti**, **beş** zorluk (`LEVEL_NAMES` 5 öğe), 24 masa + 8 taş teması.
Açıklama gerçek varyant adlarıyla güncellendi.

### 17 · bibo-tumble: 280 parkur + 32 dünya adı çevrilmemişti

320 parkurun 40'ı el yazımı ve çevriliydi; kalan 280'i `<YER> <BÖLÜM>` üretimi.
Ayrıştırıldı (28 yer × 10 bölüm, **artık sıfır**), parçalar çevrilip 280 ad
bileşimle üretildi. 32 dünya adı da (8 tema × 4 zaman) aynı yolla. Ayrıca üç
duyuru anahtarı (`TAKLA! +%d`, `KURTARIŞ! …`, `CESARET +1`) `ui.csv`'de yoktu.

### 18 · bibo-tumble: madalya iç kimliği HUD'a ham basılıyordu

Sonuç kartı `tr(medal)` yapıyor, HUD satırı atlamıştı: İngilizcede
"BEST 12.3s · **ALTIN**".

### 19 · bibo-tumble: dil değişince panel ve dünya-uzayı etiketi eski dilde kalıyordu

Godot bir Control'ün metnini yalnız ÇEVRİLMEMİŞ ANAHTAR olarak saklandığında
yeniden çevirir; `tr(...)` ile yazılan ZATEN ÇEVRİLMİŞ dize yeniden çevrilmez.
Kabuk dil değişiminde kendi arayüzünü kuruyor ama oyunun kendi paneli ve hayalet
`Label3D`'si dahil değildi. `NOTIFICATION_TRANSLATION_CHANGED` kancası eklendi.

### 20 · night-hunt: 141 içerik adı + 4 dokunma düğmesi çevrilmemişti

Cihazda İngilizce arayüzde yan yana "**ŞARJ**" (Türkçe) ve "WEAPON" (İngilizce)
duruyordu. `touch_controls.gd` düğme metinlerini **hiç `tr()` olmadan** yazıyordu
(ATEŞ/ŞARJ/OTO/ELLE). Ayrıca silah, yetenek, düşman, dalga ve harita adları —
**141 dize** — `hud.gd:89` zaten `tr()`'den geçirdiği hâlde sözlükte yoktu.
Hepsi dört dile çevrildi (564 giriş).

### 21 · night-hunt: ekranın %46'sı boş zemin dolgusuydu

Yatay kamera sınırı konmuştu, **dikey konmamıştı**. ÖLÇÜLDÜ (emülatör
ekran görüntüsü, üç ayrı sütun): zemin çizgisinin altı ekranın **%46,1**'i.
İçinde oynanacak hiçbir şey yok; üstelik uçan düşmanlar gökyüzünde.
`limit_bottom` eklendi (`ZEMIN_ALTI_PAY = 180`).

CİHAZDA ÖLÇÜLEN SONUÇ — aynı üç sütun, yeniden derlenmiş APK:

```
ÖNCE : %46,1   (zemin çizgisi ekranın ortasında)
SONRA: %31,4   (gökyüzü ve şehir silueti açıldı)
```

Hedef %25 idi; ulaşılan %31,4. Fark, oyuncunun kadrajdaki dikey yeri ile
zemin payının aynı sabitten türemesinden geliyor — daha da düşürmek oyuncuyu
ekranın altına itiyordu. %31,4 oynanabilir alanı %54'ten %69'a çıkarıyor.

### 22 · Dört bibo oyununda ayar başlıkları ham Türkçeydi

`MÜZİK` / `SFX` / `TİTREŞİM` ve `AÇIK` / `KAPALI` — `SHELL_*` anahtarları
`ui.csv`'de beş dilde zaten vardı, çağrı yerlerinde kullanılmamıştı.

---

## ÇÜRÜTÜLEN ajan bulguları

| İddia | Ölçüm |
|---|---|
| bibo-tumble `main.gd:1619` — sonuç kartındaki düğme Fransızcada panelden taşar | `tests/sonuc_panel_tasma.gd`: **beş dilde de taşma yok** |
| bibo-tumble `main.gd:1722` — dünya sekmesinde iç kısaltma | Sekme 70 px; tam dünya adı ("ROOFTOPS — DAY") zaten sığmaz. Kısaltma DOĞRU tasarım. Yalnız harfi ("D") çevrilebilir yapıldı. |

---

## 23 · `course_bot` YÜK ALTINDA kod kusuru olmadan düşüyordu

Son tam koşuda `bibo-tumble/course_bot.gd` "course 32 STUCK" verdi. Bunu
regresyon sanmadan önce **yalıtıp üç kez koşturdum**:

```
süit koşusu : course 32 STUCK  falls=13
yalıtık #1  : course 18 STUCK  falls=13
yalıtık #2  : course 11 STUCK  falls=13
```

**Üç koşu, üç FARKLI kurs.** Parkur üretimi tohumlu (`rng.seed = 42`,
`7 + course_idx`), yani kurslar belirlenimci — kararsızlık koddan değil.

**Kök neden:** test `Engine.time_scale = 3.0` ile koşuyor, yani her gerçek
saniyede 3 simülasyon saniyesi ister → kare başına ~3× fizik adımı. Godot bunu
`max_physics_steps_per_frame` ile **sınırlar (varsayılan 8)**. Makine yüklüyken
kare uzuyor, gereken adım 8'i aşıyor, **fazlası atılıyor**: dünya botun
beklediğine göre ileri sıçrıyor, bot kenarı ıskalıyor ve düşüyor.

Aynı koşuda kurs 9'un **11 düşüşle** bittiği görüldü — bütçe 12. Yani birkaç
kurs zaten sınırda; yük tek bir düşüş eklediğinde eşik aşılıyor.

**İLK DENEME YANLIŞTI — kayda geçiyor.** `Engine.max_physics_steps_per_frame`
128'e çıkarıldı. Sonuç DAHA KÖTÜ oldu:

```
düzeltme sonrası #1 : course 11 STUCK
düzeltme sonrası #2 : course  4 STUCK      ← daha da erken
```

Sebep: sınır yükselince Godot tek karede 128 fizik adımı koşabiliyor, ama
botun beyni `_process`'teydi — yani o ~2 simülasyon saniyesi boyunca bot
**hiç karar veremiyordu**. Bir yük artefaktı başka bir yük artefaktıyla
değiştirilmişti.

**GERÇEK DÜZELTME:** botun beyni `_process`'ten **`_physics_process`**'e
taşındı. Fizik adımı sabittir; bot artık her adımda karar verir ve render
kare hızından tümüyle bağımsızdır. Yüksek adım sınırı artık zararsız — hatta
yararlı: kare başına çok adım koşulur (hızlı) ve bot her adımı görür.

**DOĞRULAMA — kasten AĞIR YÜK altında:**

```
öncesi (3 koşu) : course 32 · course 18 · course 11   → üç farklı kurs
sonrası (2 koşu): PASS · PASS                          → 68 parkur, 32 dünya
```

Sonraki iki koşu, makinede **12 eşzamanlı Godot süreci** varken yapıldı —
oturumun en ağır yükü. Önceki kararsızlık tam da bu koşulda ortaya çıkıyordu.

> Bu, [[umuty-olcum-guvenilirligi]] belleğindeki desenin bir örneği daha:
> **doğrulanmamış bir ölçüme güvenme.** "Kod kusuru olmadan düşen test" hem
> yanlış alarm üretir hem de gerçek kusuru gizler.

---

## GÖRSEL REFERANSLAR — üç regresyonun hepsi KASITLI

`visual.py` üç sahnede fark bildirdi. Fark görüntüleri tek tek incelendi:

| Sahne | Fark | Neyin sonucu |
|---|---|---|
| `night-hunt__main` | 0.1241 | **Yalnız zemin bandı** aşağı kaydı; gökyüzü ve silueti aynı → §21 kamera sınırı |
| `okey-classic__main` | 0.0140 | **Yalnız üç rakip levhası**; masa, taşlar, düğmeler aynı → §15 gerçek bot adları |
| `bibo-tumble__main` | 0.0314 | **Yalnız CESARET satırı**; sahnenin geri kalanı aynı → §3 yıldız/sayaç yerleşimi |

Üçü de cihazda ayrıca gözle doğrulandı. Referanslar yeniden kaydedildi.

---

## 24 · Menü kartı içeriğe göre boyutlanmıyordu (dört bibo oyunu)

Cihazda bibo-bash'te KÜNYE düğmesinin **ortasından kart çerçevesi geçiyordu**.

Bu, testin ilk hâlinin GÖREMEDİĞİ bir kusurdu ve nedeni öğretici: `panel_yerlesim.gd`
headless koşuyor, headless kök pencere ise **kare** (1280×1280). Kart
`_vh() * 0.74` ile boyutlandığı için karede 947 px yer var ve hiçbir şey
taşmıyor. Cihazda (yatay 1280×720) kart 533 px'e düşüyor ve taşma orada oluşuyor.

**Testi düzeltmek iki aşama gerektirdi** (ilk denemem tek aşamalıydı, işe yaramadı):

1. `_initialize()` içinde boyutu zorlamak YETMİYOR — sahne yüklenince Godot
   boyutu 1280×1280'e **geri alıyor** (ölçüldü).
2. Ölçüm anında zorlamak da YETMİYOR — kart zaten yanlış boyutta kurulmuş olur.

Çözüm: boyutu zorla, sonra kabuğa arayüzü `_rebuild(true)` ile **yeniden
kurdur**. Ancak o zaman ölçüm cihazdakiyle aynı oluyor:

```
kart altı = 626.4   ·   KÜNYE düğmesinin altı = 659.6   → 33 px TAŞMA
```

**Düzeltme:** `_menu_kart_sigdir()` — duraklatma panelindeki `_sheet_fit`
desenini menü kartına taşır; kart aşağı doğru içeriği kapsayacak kadar büyür,
ekran dışına çıkmaz.

### 24b · Kartı düzeltince sürüm satırı EKRANDAN taştı

Aynı kök, farklı belirti: yığın uzayınca `_ver_y = maxf(_vh()-46, y+36)`
709.6'ya iniyor, 24 px'lik yazı 733'te bitiyor — ekran 720. Cihazda
"UMUTY · v1.0.0" yarısı kesikti.

**Düzeltme:** yığının BAŞLANGICI artık içerikten türetiliyor —
`y = maxf(başlık_altı, minf(_vh()*0.38, _vh() - 28 - alt_pay - yığın))`.
Satır adımı (92) kısaltılmıyor: dokunma hedefi 88 px, altına inmek §2'deki
çakışmayı geri getirirdi.

Test artık hem KARTA hem EKRANA göre denetliyor. Her iki düzeltme de
**karşı-denetimle** kanıtlandı (düzeltme kapatılınca test düşüyor, açılınca
geçiyor) ve cihazda gözle doğrulandı.

---

## 25 · okey: "YENİ OYUN" düğmesi EKRANIN DIŞINDAYDI

Oyunun **birincil eylemi** kısmen dokunulamaz hâldeydi.

```
kart yüksekliği = 691.2 (tavan: size.y * 0.96)
gereken içerik  = 790
"YENİ OYUN" mutlak altı = 776.4   >   ekran 720   → 56 px DIŞARIDA
```

Kart zaten içeriğe göre büyüyordu ama `size.y * 0.96` tavanı var. Menü satır
sayısı duruma göre değişiyor (kayıt varsa "KALDIĞIN YERDEN DEVAM", bazen günlük
bonus satırı, dil seçici), yani tavanı aşmak **istisna değil normal** bir durum.

Satır aralığını sıkıştırmak seçenek değildi: düğmeler dokunma hedefi tabanında
(88 px) ve daraltmak §2'deki komşu-çakışmasını geri getirirdi.

**Düzeltme:** içerik tavanı aşarsa kart `ScrollContainer`'a sarılır. Sığıyorsa
kaydırma çubuğu hiç görünmez, davranış değişmez.

**Cihazda doğrulandı:** kaydırma çubuğu kartın sağında beliriyor; yukarı
kaydırınca "NEW GAME" tam görünür hâle geliyor.

**Regresyon kilidi:** `tests/menu_dikey.gd` — kuralı şöyle koyar: *kartın
içindeki her Control ya karta sığar, ya da kaydırılabilir bir kabın içindedir.*
Kaydırılabilirse kabın kartı doldurduğu ve içerik yüksekliğinin en derin satırı
kapsadığı ayrıca doğrulanır (yoksa alt satırlara yine ulaşılamaz).
Karşı-denetimle kanıtlandı.

> **Bu kusur, ölen bir iş akışı ajanının geride bıraktığı sonda dosyası
> sayesinde bulundu.** Ajanlar oturum limitine takılıp sonuç döndüremeden
> öldüler (bkz. [[umuty-paralel-ajan-limiti]]), ama `tests/` altında bıraktıkları
> `_zz_dikey.gd` "menü kartında DİKEY taşma var mı?" diye soruyordu — benim
> `menu_tasma.gd` testim yalnız YATAY taşmaya bakıyordu. Sondanın kendi ölçümü
> görüntü-alanı tuzağına düştüğü için geçersizdi; ama SORUSU doğruydu.
>
> Aynı sondalardan biri (`_zz_freed_probe.gd`) hiç `quit()` çağırmıyordu ve
> `run_tests.py`'nin SKIP listesi (`_pt_`, `shot`, `gallery`) `_zz_` önekini
> kapsamadığı için **süiti asıyordu** — doğrulama koşularının neden
> bitmediğinin açıklaması buydu. Dört sonda da silindi.

---

## ÖLÜ KOD — doğrulandı ama KASTEN BIRAKILDI

Ajan taramasının H-sınıfı maddeleri tek tek sayıldı; hepsi gerçekten ölü
(depoda yalnız kendi tanımları geçiyor):

| Yer | Durum |
|---|---|
| `okey/scripts/ui/avatar_view.gd` — `AvatarView` | 1 geçiş (kendi `class_name`'i) |
| `okey/scripts/ui/indicator_stand.gd` — `IndicatorStand` | 1 geçiş |
| `okey/scripts/main.gd:50` — `okey_masa` kaydı | yalnız OKUNUYOR, hiç yazılmıyor |
| `okey/scripts/systems/skins.gd` — `unlocked_tables` / `unlocked_tiles` | 1'er geçiş |
| `okey/scripts/ui/table_view.gd` — `stock_clicked` sinyali | hiç emit edilmiyor, hiç bağlı değil |
| `okey/scripts/core/tile.gd` — `label()` | taşın okunur adını üretir, çağrılmıyor |

**Neden silinmedi:** bunlar oyuncuya görünmez ve hiçbir şeyi bozmuyor. Uzun bir
oturumun sonunda, son doğrulamanın hemen öncesinde altı şeyi silmek fayda değil
RİSK ekler. Ayrı bir temizlik turunda ele alınmalı.

**Karşılaştırma:** `_grow_touch` SİLİNDİ, çünkü o yalnız ölü değil **yanıltıcıydı**:
canlı `UiKit.TOUCH_MIN` ile aynı sayıyı (88) ikinci bir yerde tanımlıyordu ve
sonraki okuyucu yanlış kopyayı düzeltebilirdi.

> `tile.gd::label()` ayrıca bir FIRSAT: taşın okunur adını ("kırmızı 7") zaten
> üretiyor ve dört dile çevrili. Ekran okuyucu desteği eklenirse hazır kaynak.

---

## YANLIŞ ALARM — "iki dil bir arada" (kayda geçiyor)

bibo-dash'te menüyü İNGİLİZCE, ayarlar panelini TÜRKÇE gördüm ve "aynı
uygulamada iki dil" diye not aldım. **Yanlıştı.**

İki ekran görüntüsü **farklı uygulama durumlarındandı** (rekor 213 vs 259 —
yani farklı kayıt). Aynı açılıştan alınan menü + ayarlar çifti **tutarlı**
(ikisi de Türkçe). Headless ölçüm de doğruladı:

```
[dil] TranslationServer=tr · SaveBus locale=tr
[dil] ayarlar -> AYARLAR, ◀ GERİ, MÜZİK, SES EFEKTLERİ, TİTREŞİM: AÇIK
[dil] menü    -> BIBO DASH, OYNA ▶, GÜNLÜK KOŞU, KARAKTERLER, AYARLAR
```

`game_shell.attach()` sırası da doğru: `TranslationServer.set_locale()` 94.
satırda, tüm kurulumlar 99-102'de.

**Ders:** iki ayrı ana ait ekran görüntülerini karşılaştırmak sahte kusur
üretir. Karşılaştırma **tek bir açılıştan** olmalı.

### Ama bu aramadan gerçek bir DOĞRULAMA çıktı

Dil İngilizceye çevrilip ayarlar yeniden açıldı:

```
ÖNCE (kod):  "%s: %s" % [caption, "AÇIK"]      → "VIBRATION: AÇIK"
SONRA (cihaz): "VIBRATION: ON"                  ✓
```

Panelin tamamı İngilizceye döndü (SETTINGS · MUSIC · SFX · LANGUAGE ·
RESET DATA · ◀ BACK), yani §22'deki düzeltme **ve** dil değişiminde
`_rebuild(true)` ile yeniden kurulum cihazda kanıtlandı.

---

## 26 · Süiti asan şey: `tests/` altında kalan sonda dosyaları

Doğrulama koşuları saatlerce bitmiyordu. Sebep kodda değildi:

`tests/` altında **`quit()` çağırmayan** bir sonda dosyası duruyordu
(`_zz_freed_probe.gd`, ölen iş akışı ajanlarından kalma). `run_tests.py`'nin
SKIP listesi yalnız `_pt_`, `shot`, `gallery` biliyordu; `_zz_` öneki bir TEST
sanılıp koşuluyor ve asılıyordu.

Aynı taramada iki artık daha bulundu: `card-royale/tests/_audit_probe.gd`,
`night-hunt/tests/_tmp_corpse.gd`. Üçü de silindi.

**Sağlamlaştırma:** `run_tests.py` artık **alt çizgiyle başlayan hiçbir dosyayı
toplamıyor**. Depoda alt çizgi zaten "tek başına anlamlı değil" demekti
(`_pt_*` parçaları); kural genelleştirildi, böylece geride kalan bir sonda bir
daha süiti asamaz.

> Bu, oturumun en pahalı ölçüm kusuruydu: gerçek bir kod sorunu yokken saatler
> "test koşuyor" diye bekleyerek geçti. [[umuty-olcum-guvenilirligi]]'nin bir
> örneği daha — **ölçüm düzeneğinin kendisi de kusurlu olabilir.**

---

## 27 · card-royale: HUD tasarım kutusuna çakılıydı, ekranın %15'i boştu

Card Royale emülatörde **hiç kurulu değildi**; "bütün oyunları dene" için
kurulup Klondike oynandı.

Gerdirme kipi `canvas_items` + `expand` (sekiz oyunun hepsinde aynı). Bu kipte
18.5:9 bir telefonda görüntü alanı `viewport_height` (1280) değil **~1480
tasarım birimi** olur. `solitaire_view.gd` HUD'u ise sabit y'lere yazıyordu
(başlık 1064 · sayaç 1116 · düğmeler 1180) — yani 1280'lik kutunun dibine.

CİHAZDA ÖLÇÜLDÜ (1080×2220, aynı sütun):

```
ÖNCE : düğme şeridinin altı ekranın %84.6'sında  → altında %15 boş yeşil
SONRA: %98.2                                      → boşluk yok
```

**Düzeltme:** `bar` bir `CanvasLayer`; `bar.offset.y = maxf(0, gerçek_h - 1280)`
ile içindeki her şey birlikte gerçek dibe iner. Tasarım kutusundan kısa bir
ekranda kayma sıfırdır — 16:9'da davranış aynen korunur.

**Kapsam:** `solitaire_view.gd` (13 solitaire oyununun tabanı) ve
`memory_view.gd`. Aynı sabit `1180` ikisinde de vardı.

### Düzeltilmeyen gözlem — kart boyutu

Klondike'ta kartlar ekranın üst ~%28'ine sığışmış, ortada geniş boş alan var.
Bunun bir kısmı MEŞRU: Klondike sütunları açıldıkça aşağı uzar ve yer gerekir.
Kartları büyütmek 18 oyunu ve 66 görsel referansı etkileyen bir TASARIM kararı,
tek bir hata değil — bu yüzden dokunulmadı, gözlem olarak bırakıldı.

### 27b · card-royale hub: ekranın alt %13,6'sı BOYASIZDI

Aynı kök, daha görünür belirti. `hub.gd::_build_bg()`:

```gdscript
r.set_anchors_preset(Control.PRESET_FULL_RECT)
r.size = DESIGN                      # ← çapaların hesabını EZİYOR
```

Çapa varken `size` atamak, `_alt_yazi`de görülen tuzağın aynısı. Zemin
`DESIGN.y` = 1280 tasarım biriminde bitiyor; `expand` gerdirmesiyle 18.5:9
telefonda görüntü alanı ~1480 birim ve fark **hiç boyanmıyor**.

CİHAZDA ÖLÇÜLDÜ (yeşil zeminin bittiği satır):

```
ÖNCE : tasarım birimi 1279  (= DESIGN.y)  → ekranın alt %13,6'sı koyu bant
SONRA: tasarım birimi 1480                → %0,0
```

Ayrıca kategori listesi de `DESIGN.y - 274` ile boyutlanıyordu (1256'da
bitiyor). Şu an 7 kategori olduğu için görünür bir etkisi yoktu ama liste
uzayınca uzun telefonlarda gereksiz kaydırma çıkarırdı; o da gerçek yükseklikten
türetildi.

> **Desen:** bugün düzeltilen kusurların çoğu tek bir cümleyle özetlenebilir —
> *sabit bir sayı, değişken bir gerçekliğin yerine kullanılmış.* Tasarım kutusu
> yerine ekran, tasarım yüksekliği yerine `_vh()`, tasarım genişliği yerine
> `get_combined_minimum_size()`, Türkçe metin genişliği yerine ölçülen genişlik.

---

## 28 · Sekiz oyunda 52 EKSİK ÇEVİRİ ANAHTARI

card-royale'in CCG ekranında cihazda görülen `"MANA 1 — MINION OYNA"` tek bir
kusur değil, bir sınıfın ucuydu: `tr("...")` çağrılıyor ama **anahtar sözlükte
yok**. O zaman `tr()` sessizce HAM DİZEYİ döndürür — derleme de testler de
görmez, oyun çalışır, yalnız o metin **beş dilde de Türkçe** kalır.

Somut örnek: sözlükte `"MINION OYNA"` vardı ama kod **bileşik** anahtarı
(`"MANA %d — MINION OYNA"`) arıyordu. Parça çevrili, bütün değil.

`tools/qa/anahtar.py` yazıldı — her oyunun kaynağındaki `tr("düz metin")`
anahtarlarını o oyunun sözlüğüne karşı arar:

```
İLK TARAMA: 52 eksik anahtar
  card-royale 37 · bibo-dash 5 · night-hunt 5 · okey 4 · bibo-bash 1
SONRA      :  0
```

night-hunt'ın 5'i **yanlış sarmalamaydı**: telif metni, e-posta ve dosya adı
(`Godot Engine (MIT)`, `umutamalusa@gmail.com`, `THIRD_PARTY_LICENSES.txt`)
`tr()` ile sarılıydı. Bunlar her dilde AYNEN kalmalı — `tr()` kaldırıldı.

videopoker'da `tr("%s%s")` vardı: çevrilen şey BİÇİM KALIBIYDI, asıl çevrilmesi
gereken el adı hiç çevrilmiyordu. Düzeltildi.

## 29 · card-royale: ham etiket atamaları ve çevrilmeyen kart adları

`anahtar.py` yalnız `tr()` çağrılarını görür. `tr()` HİÇ çağrılmayan yerler ayrı
tarandı ve 17 ham atama bulundu — hepsi oyun içi durum satırları:

```
_pstat.text = "SEN ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d"     (pirates)
_score.text = "SEN: %d      AI: %d      STOK: %d"           (crazyeights)
_pstat.text = "SEN  ♥ %d      MANA %d/%d"                   (ccg)
...
```

> **Neden ilk tarayıcım kaçırdı:** Türkçeye özgü harf (ğüşıöç) arıyordu.
> "SEN", "STOK", "SKOR", "KOZ", "POT" bu harflerin hiçbirini içermiyor —
> night-hunt'ta "OTO"/"ELLE"yi kaçırmasıyla aynı kör nokta. İkinci tarayıcı
> harfe değil ATAMA BİÇİMİNE bakıyor.

Ayrıca **kart adları hiç çevrilmiyordu**: 76 ad 14 oyun dosyasında Türkçe
tanımlı, `battle_art.gd` bunları `draw_string` ile HAM basıyordu. Sözlükte
zaten karşılığı olan 41 ad bile ekrana Türkçe çıkıyordu — çünkü çeviri yolu
yoktu. Çeviri **çizim noktasına** kondu (statik bağlam olduğu için
`TranslationServer.translate`); tek düzeltme 40+ kart oyununu kapsıyor.
Eksik 35 ad da dört dile çevrildi.

**CİHAZDA DOĞRULANDI** (CCG ekranı, İngilizce):

```
ÖNCE : "MANA 1 — MINION OYNA"  ·  "SEN ♥ 30"  ·  kartlar: EJDER, DEV, KURT
SONRA: "MANA 1 — PLAY A MINION" · "YOU ♥ 30"  ·  kartlar: DRAGON, GIANT, WOLF
```

**İki denetim de kapıya bağlandı** (`anahtar.py` ve `bicim.py`), ikisi de
karşı-denetimle kanıtlandı: bozuk bir anahtar/sıra konunca kapı KAPANIYOR.

### 29b · Ham atama taraması sekiz oyuna genişletildi

`.text = "..."` / `_msg = "..."` deseni tüm oyunlarda arandı. Sonuç:

| Oyun | Bulgu | Karar |
|---|---|---|
| **bibo-dash** | `"WIPEOUT!"` iki yerde ham | **DÜZELTİLDİ** — çevirisi `ui.csv`'de ZATEN vardı (tr "YERE ÇAKILDIN!", es "¡TE CAÍSTE!") ama kullanılmıyordu |
| bibo-bash | `"HYPE %d"` | sözlükte yok → kasıtlı tema terimi, dokunulmadı |
| bibo-tumble | `"ON AIR"` | 3B stüdyo tabelası, sözlükte yok → kasıtlı |
| bibo-market | `"BİBO MARKET"` | dükkân tabelası, marka adı → kasıtlı |
| **aurora-2048** | `"En iyi: %d"` · `"REKOR!"` · `"COMBO ×%d"` | **GERÇEK kusur ama DONDURULMUŞ** — düzeltilmedi |

Ayırt edici ölçüt basit: **karşılığı sözlükte var mı?** Varsa kullanılmıyor
demektir (kusur); yoksa çevrilmemesi kasıtlıdır (tema/marka terimi).

---

## YERELLEŞTİRME TARAMALARI NEREDE DURDU — sonraki kişi için

§28-29'dan sonra üç geniş tarama daha koşuldu ve **hiçbiri yeni kusur
bulmadı.** Sayılar aldatıcı olduğu için ham hâlleriyle kaydediliyor:

| Tarama | Ham bulgu | Gerçek kusur | Neden ham sayı yanıltıcı |
|---|---|---|---|
| Sözlükte karşılığı olan her ham dize | **663** | 0 | Çoğu VERİ TABLOSU TANIMI — kaynak dize zaten anahtarın kendisi; çeviri gösterim noktasında oluyor (`bot.gd` `LEVEL_NAMES`, `weapons.gd`, `urunler.json` adları) |
| Gösterim yardımcılarına ham dize | **93** | 0 | Yardımcıların çoğu İÇERİDE `tr()` çağırıyor (`button`, `_hud_button`, `banner`, aurora `_button`) |
| "Çevirmeyen" yardımcılara ham dize | **31** | 0 | `celebrate()` → `banner()` → `tr(text)`: tek adım DOLAYLILIK sınıflandırıcıyı yanılttı |

**Kural:** bu depoda yerelleştirme iki geçerli biçimden biriyle yapılır —
(a) çağıran `tr()` sarar, ya da (b) yardımcı içeride `tr()` çağırır. Bir tarama
bunlardan hangisinin geçerli olduğunu bilmeden çalışırsa yüzlerce yanlış alarm
üretir.

**Gerçekten işe yarayan iki denetim kapıya bağlandı** ve karşı-denetimden geçti:

- `tools/qa/anahtar.py` — `tr()` çağrılan anahtar sözlükte VAR MI (52 → 0)
- `tools/qa/bicim.py` — yer tutucu SIRASI/TÜRÜ kaynakla aynı mı (1 → 0)

Bu ikisi mekanikleştirilebilir kısmı kapsıyor. Kalan risk **ham atama**
(`\.text = "..."`) ve o da elle tarandı — bulunan tek gerçek kusur bibo-dash'in
kullanılmayan "WIPEOUT!" çevirisiydi (§29b).

---

## 30 · card-royale: kalabalık eller ekranın İKİ YANINDAN taşıyordu

Hearts açılır açılmaz görüldü: 13 kartlık standart el ekranın sol ve sağ
kenarından kırpılıyordu (cihazda iki kenarda da kart beyazı ölçüldü).

Formül eli `n-1` ADIM + BİR TAM KART kadar yer kaplatıyor ama bölen `n` idi —
**son kartın genişliği hesaba katılmamıştı**:

```
ESKİ:  step = (720 - 30) / 13      = 53.1   →  el  -4.5 .. 724.5   (eni 720)
YENİ:  step = (720 - 30 - 92) / 12 = 49.8   →  el  15.0 .. 705.0
```

Az kartlı ellerde sığdığı için (n=8'de 12..708) hiç fark edilmemişti. Kusur
ancak **dolu bir elde** ortaya çıkıyor — yani Hearts/Spades ailesinde İLK
DAĞITIMDA.

**Formülün 13 KOPYASI vardı**: 2 çekirdek (`trick_game.gd`, `battle_view.gd`)
+ 11 oyun görünümü (casino, ccg, crazyeights, ginrummy, kuletirmanisi, onasama,
pisti, renkkacisi, rummy500, sirayigini, yaniv). Hepsi düzeltildi.

**Regresyon kilidi:** `tests/el_yerlesimi.gd` — kopyaları **kaynaktan okur**
(eski bölen deseni `maxi(n, 1)` var mı) ve düzeltilmiş formülü üç kart
boyutunda sayısal olarak sınar. Yeni bir kopya eklenirse ya da biri eski hâline
dönerse yakalar; karşı-denetimde tek bir geri alınmış kopyayı adıyla ve
satırıyla bildirdi.

> Bugünün deseninin en saf örneği: **sabit bir sayı (720) doğru ama BÖLME
> yanlıştı.** Kusur ancak sınırda (dolu el) görünür hâle geliyor.

---

## 31 · card-royale: alt şerit 36 dosyada tasarım kutusuna asılıydı

§27'de `solitaire_view` HUD'u düzeltilmişti; taramada aynı desenin **36 dosyada
daha** olduğu çıktı. Her oyun görünümü alt şeridi (durum satırı + düğmeler)
`Vector2(260, 1104)` gibi 1280'lik TASARIM KUTUSU sabitleriyle yerleştiriyordu.

CİHAZDA ÖLÇÜLDÜ (blackjack, 1080×2220): düğme şeridinin altı **%84,2** —
solitaire oyunları düzeltmeden sonra **%98,2**'de. Yani aynı uygulamanın kendi
oyunları arasında tutarsızlık.

**Düzeltme:** `CardGameBase.alt_y(y)` ortak yardımcısı — `y + max(0, gerçek_h −
1280)`. 36 dosyada 76 konum ona bağlandı. 16:9'da kayma sıfırdır, davranış
aynen korunur.

Yalnız ALT öğelere uygulandı: blackjack'in `_info` durum yazısı ekranın
ORTASINDA (y=470) ve yerinde kalmalı — tüm katmanı kaydırmak onu da iterdi.

### KENDİ HATAM — cihaz olmasa göremezdim

Toplu değişiklikte `card_game_base.gd`'yi **kapsam dışı bıraktım**. Sonuç:
o dosyadaki MENU düğmesi (y=1196) yerinde kaldı, diğer öğeler +200 kaydı ve
Hearts'te **sıra bozuldu** — MENU, durum yazısının üstüne çıkıp onunla çakıştı:

```
BEKLENEN : TRICKS…  ·  NEW  ·  MENU
OLAN     : MENU(1196)  ·  TRICKS(1230)  ·  NEW(1304)
```

**Derleme TEMİZDİ.** Kusur ancak cihaz karesine bakınca göründü. Temel sınıf da
bağlanıp yeniden doğrulandı; iki kalıtım dalı da (TrickGame, BattleView)
cihazda tek tek kontrol edildi.

> Bu, oturumun ana dersinin kendi üzerimde tekrarı: **yeşil geçit doğru
> yerleşim demek değil.** Bkz. [[kapi-acik-yanilticidir]].

### 31b · Görsel referanslar kusuru ONAYLIYORDU

§30'un el yerleşimi düzeltmesinden sonra **17 görsel referans** değişti. Fark
görüntüleri tek tek incelendi: hepsinde kırmızı yalnız EL KARTLARINDA, düğmeler
ve durum satırları değişmemiş — yani kayma kasıtlı.

Ama esas gözlem şu: **eski referanslar kusurun kendisini kaydetmişti.** Hearts
referansında 13 kartlık el iki kenardan kırpılmış hâlde duruyordu ve görsel
denetim yıllardır ona bakıp "değişiklik yok" diyordu.

> Piksel-farkı denetimi **DEĞİŞİMİ** yakalar, **YANLIŞI** değil. Referans neyi
> kaydettiyse onu onaylar. Bu yüzden bir referans ilk kez kaydedilirken —
> ya da bir regresyon "kasıtlı" diye tazelenirken — kareye GERÇEKTEN bakmak
> gerekir. Bu oturumda 17 referans tazelendi; her biri önce fark görüntüsüyle,
> beşi ayrıca cihazda doğrulandı.

---

# YAYIN TURU — 2026-08-31

Kullanıcı sekiz projeyi de piyasaya sürme kararı aldı, **aurora dondurmasını
kaldırdı** ve "uzun süre güncelleme alamayabilirler, en ufak hataya yer yok"
dedi. Bu bölüm o turun bulgularıdır.

## 32 · SESSİZCE DÜŞEN GRUP ÇAĞRILARI — üç oyunda, biri ÇOK ağır

`get_tree().call_group("x", "y", ...)` hedef grup BOŞSA ya da yöntem YOKSA
**hiçbir şey yapmaz ve hata da vermez.** Derleme temiz, testler yeşil, oyun
çalışıyor — ama özellik yok.

`tests/grup_cagrisi.gd` yazıldı (sekiz oyuna da kuruldu): kaynaktaki her
`call_group` çağrısını bulur, o gruba eklenen düğüm var mı ve yöntem sahnede
tanımlı mı diye bakar. İlk taramada **üç oyunda** sessiz çağrı çıktı.

### 32a · night-hunt: YETENEK SİSTEMİ TÜMÜYLE ERİŞİLEMEZDİ

Oturumun en ağır bulgusu.

```
yetenek.gd          430 satır · 24 yetenek · tohumlu bağlamsal teklif üretimi
guc()/etkin()       24 çağrı yerine bağlı — etkiler TAMAMEN hazır
yetenek_check.gd    var ve GEÇİYOR (sistemi YALITILMIŞ olarak sınıyor)

sec() / birak()     HİÇBİR YERDEN ÇAĞRILMIYOR
call_group("hud","yukselis_ac")   grup boş + yöntem yok → sessizce düşüyor
hud.gd              yükseltme arayüzü YOK
```

Yani oyuncu **tek bir yetenek bile alamıyordu**. Her dalga sonunda üç teklif
hesaplanıp çöpe atılıyordu. İlerleme sistemi ölüydü ve hiçbir geçit bunu
göremiyordu — çünkü çalışma anında hata üretmiyor.

**Yapılan:** eksik olan tek şey seçim arayüzüydü; kuruldu.
`hud.gd::yukselis_ac()` üç kartlı bir ekran açar (yeteneğin kendi rengi, simgesi,
adı, açıklaması, durum etiketi), oyun seçim boyunca durur, seçim `sec()`'e
gider. Yuva doluysa (SLOT=4) ikinci aşama açılır ve `birak()` ile değiş tokuş
yapılır. Arayüze anahtar değil KAYIT gönderilir; HUD veri dosyasını tanımaz.

**Kanıt:** `tests/yukselis_akisi.gd` uçtan uca sınar — teklif → ekran → 3 kart →
seçim → kuşanma → dolu yuvada değiş tokuş → kartlar ekrana sığıyor mu.
Karşı-denetimde grup üyeliği kaldırılınca test düşüyor. Ekran ayrıca headless
kare alınarak GÖZLE incelendi.

### 32b · bibo-dash: menü tıklama sesi hiç çalmıyordu

Üç yerde (`menus_dash.gd` ×2, `hud_dash.gd` ×1)
`call_group("audio", "play", "ui_click", ...)` çağrılıyordu ama "audio" grubuna
kimse eklenmiyordu. Ses bankası indeksliydi (`_play(idx)`), menüler ADLA
çağırıyordu. Çağrı yerlerine dokunulmadı: `main.gd` gruba eklendi ve
ad→indeks karşılığıyla genel bir `play(ad, pitch)` verildi.

### 32c · aurora: iki oyuncu mesajı hiç görünmüyordu

`call_group("hud", "hint", ...)` iki yerde — ZİNCİR modunda yeni hedef ve
SERT MOD'da "geri alma yok". Ne grup üyesi ne `hint()` vardı. SERT MOD'da geri
al'a basan oyuncu **hiçbir tepki almıyordu**; kural öğretilmiyordu.
`Hud.hint()` eklendi (`flash_combo` deseni: kısa ömürlü etiket, yaylanır, solar).

## 33 · aurora: dondurma kalkınca düzeltilen beş kusur

| Yer | Kusur |
|---|---|
| `hud.gd` sessiz düğmesi | `_toggle_mute()` metni DOĞRUDAN yazıp `tr()` yolunu atlıyordu — ilk basıştan sonra beş dilde de Türkçe. **Cihazda görüldü:** `NEW · UNDO · MODE · THEME · SESSİZ` → şimdi `MUTED` |
| `main.gd:1287,1289` | **Önce biçimlendir sonra çevir**: `"Bugün %d taşına ulaş" % t` sonucu `tr()`'ye veriliyordu; sözlük anahtarı `%d` içerdiği için ASLA eşleşmez |
| `main.gd:1043` | `"En iyi: %d"` ham — çevirisi dört dilde VARDI, kullanılmıyordu (mod seçim ekranındaki sekiz kartın hepsinde) |
| `hud.gd:163` | `"REKOR!"` ham — çevirisi vardı |
| `hud.gd:184` | `"COMBO ×%d"` ham — çevirisi vardı |

Sessiz düğmesinde çeviri **kaynağa değil çağrı yerlerine** kondu: `_button()`
kurulumda zaten `tr()` uyguluyor, kaynakta da çevirmek metni İKİ KEZ çevirirdi.

## 34 · ATILIP HİÇBİR YERE BAĞLANMAYAN SİNYALLER

`call_group`'un kardeşi: bir sinyal `emit` edilir ama hiçbir yere `connect`
edilmemiştir. Yine sessiz — derleme temiz, test yeşil, özellik yok.

Tarama sekiz oyunda koşuldu. Çoğu bilinen ölü modül (`iap_bus`, `ad_bus`
servise bağlı değil; `locale_bus` hiç kullanılmıyor). Ama **night-hunt'ta dört
oyun-mantığı sinyali** bağsızdı; ikisi gerçek kusurdu:

### 34a · Oyuncu CANINI GÖREMİYORDU

`player.gd` canı tutuyor (100), hasar alıyor, sıfırda ölüyor ve bunu
`hasar_aldi` ile duyuruyordu. Sinyal **hiçbir yere bağlı değildi** ve
`hud.gd`'de can/hp/health geçen TEK BİR SATIR yoktu.

Yani oyuncu ne kadar canı kaldığını göremiyor, **aniden ölüyordu.** Dalga
hayatta kalma oyununda bu her saniye hissedilen bir eksik.
(`player.gd:18`'deki not canın hiç azalmadığı ESKİ kusuru anlatıyor — hasar
düzeltilmiş ama gösterge hiç eklenmemiş.)

**Yapılan:** mermi FİŞEK olarak çizildiği için can ÇUBUK olarak çizildi — iki
farklı biçim, bakışta karışmaz. Renk canla birlikte kayar; **iki aşamalı**
(yeşil→kehribar→kırmızı), çünkü doğrudan yeşil→kırmızı karışımı ortada
çamurumsu kahve veriyordu ve "tehlike" okunmuyordu (kareye bakılınca görüldü).
%25 altında çubuğa kırmızı çerçeve gelir.

### 34b · Yetenek kuşanınca geri bildirim yoktu

`yetenek_kusanildi` atılıyordu, kimse dinlemiyordu: seçim sonrası tek geri
bildirim ekranın kapanmasıydı. §32c'de eklenen `hint()`'e bağlandı —
"KUŞANILDI: Uzun Namlu".

### 34c · Cihaz olmasa göremeyeceğim kusur — AUTO düğmesi HUD'un üstündeydi

Can çubuğunu ekleyince cihazda **AUTO düğmesinin altında kaldığı** görüldü.
Ölçüldü: düğme (24,24)+120×64, mermi fişekleri (26,26)'dan başlıyor.

Yani **mermi göstergesi de HER ZAMAN o düğmenin altındaydı** — bu benim
eklediğim değil, önceden var olan bir kusur. Headless karede dokunma
denetimleri hiç çizilmediği için görsel geçit bunu ASLA göremezdi.

Düğme sol sütunun altına alındı (24, 116). Niyet korundu: şema anahtarı
ayarlara gömülmedi, ekranda kaldı.

## 35 · İKON DOLGUSU DELİKLİYDİ — kalp, yıldız ve oyna üçgeni

`UiKit.ikon()` dolu şekilleri "kenardan merkeze ince çizgi yelpazesi" ile
dolduruyordu. Yelpaze arada boşluk bırakır. Dokular ÜRETİLİP ölçüldü:

```
kalp    en_alfa=0.79   TAM OPAK PİKSEL = 0
yildiz  en_alfa=0.79   TAM OPAK PİKSEL = 0
oyna    en_alfa=0.78   TAM OPAK PİKSEL = 0
(çizgi ikonları — kapat/onay/artı/geri/duraklat — 1.00, sağlam)
```

Bu üçü şunları çiziyor: **bibo-bash'in CAN kalpleri**, **bibo-tumble'ın CESARET
yıldızları** ve menülerdeki **oyna üçgeni**.

Erişilebilirlik etkisi hesaplandı (mercan `#FF6B57`, kendi plakası üstünde):

```
ÖNCE  (alfa 0.79) → kalp (214,100,82)  kontrast 2.65:1   ✗ WCAG grafik 3.0:1
SONRA (tam opak)  → kalp (255,107,87)  kontrast 3.42:1   ✓
```

Yani dolgu kusuru canı erişilebilirlik eşiğinin ALTINA düşürüyordu.

**Düzeltme:** üç yardımcı da `_dolu_cokgen()` ile nokta-çokgen taramasına
çevrildi (2×2 örneklemeyle kenar yumuşatma). Yedi `ui_kit.gd` kopyasının
hepsine uygulandı. Cihazda doğrulandı: dolu kalp tam **(255,107,87)**, plakasına
karşı **3.42:1**.

**Regresyon kilidi:** `tests/ikon_dolgu.gd` (7 oyunda) — dokuyu ÜRETİP ölçer,
koda bakmaz: dolu şekiller tam opak olmalı ve kapsanan alanın yarısından çoğu
opak olmalı.

### KENDİ OKUMA HATAM — kayda geçiyor

Kalpleri ilk gördüğümde "soluk" sandım ve kontrastı **1.12:1** ölçtüm. Cihaza
geçici bir günlük satırı koyup logcat'ten okuyunca gerçek ortaya çıktı:

```
[HPTANI] hud_ready oyuncu=VAR
[HPTANI] hp=5 max=5     ← ilk doldurma DOĞRU
[HPTANI] hp=4 … 3 … 2 … 1 … 0     ← 4 saniyede öldü
```

Kalpler soluk değil **BOŞTU**: ben denetimlere dokunmazken oyuncu ölüyordu.
1.12:1 ölçümüm boş kalplerin (alfa 0.22) kontrastıydı — tasarımın değil.

Dolgu kusuru yine de gerçekti ve bağımsızdı; ama **doğru sayıyı ancak doğru
durumu yakalayınca aldım.** Ekran görüntüsü bir ANIN kanıtıdır; hangi an
olduğunu bilmeden ölçmek yanlış sonuç verir.

## 36 · aurora: dil düğmesi son tema satırının ÜSTÜNE biniyordu

Cihazda görüldü: tema seçicide **"ENGLISH" düğmesi "Retro" temasının renk
örneklerini örtüyordu.**

Aritmetik:

```
panel yüksekliği : ph = 94 + satır*(kart+16) + 82      ← alt pay 82
içerik biter     : ph - 82
dil düğmesi      : ph - 138 .. ph - 82                  ← 56 px YUKARIDAN başlıyor
KÜNYE / KAPAT    : ph - 70  .. ph - 10
düğmelerin yeri  : 128 px   ·   ayrılan pay: 82 px      → 56 px çakışma
```

Çakışma tam olarak dil düğmesinin boyu kadar. Tema sayısı arttıkça satır sayısı
artıyor ama pay sabit — bu yüzden kırılgan.

**Düzeltme:** pay 82 → 150 (en üstteki düğmenin payı 138 + 12 px nefes).
Cihazda doğrulandı: 12 tema da tam görünür, düğmeler ayrı.

**Regresyon kilidi:** `tests/panel_cakisma.gd` — panelin TÜM çocuklarının gerçek
dikdörtgenlerini karşılaştırır; düğme-içerik kesişimi ve panelden taşma arar.
Karşı-denetimde pay 82'ye döndürülünce "'TÜRKÇE' düğmesi ... 250×40 px
çakışıyor" diyor.

> **Testin kendisinde iki tuzak yaşandı, ikisi de kayda değer:**
> 1. `_process` içinde `await` kullanıp hemen `return true` dönmek ana döngüyü
>    beklemeden kapatıyor — test HİÇ ÇIKTI VERMEDEN bitiyordu. Kare sayacı
>    kullanıldı.
> 2. Panel `_overlay` (CanvasLayer, katman 20) içinde kuruluyor; sahne kökünden
>    aramak OYUN TAHTASINI buluyordu ve test **boşa geçiyordu**:
>    "0 düğme · 0 içerik öğesi · çakışma yok". Boşa geçen test olmayandan
>    kötüdür — bu yüzden her yeni test karşı-denetimden geçiriliyor.

## 37 · İLK AÇILIŞ — sekiz oyun, temiz kurulum

Şimdiye kadar hep KAYITLI veriyle test edilmişti; oysa her yeni oyuncu temiz
kurulumla başlar. `adb shell pm clear` ile sekiz oyunun da verisi silinip
yeniden açıldı ve logcat Godot hatası için tarandı.

**Sonuç: sıfır çökme, sıfır `SCRIPT ERROR`, sekizinde de doğru İngilizce
arayüz.** (Çıkan tek "hata" satırları Android sistem uyarılarıydı —
`ShortcutService`, `StyleResolver` — oyunlarla ilgisi yok.)

İlk açılış ekranları tek tek incelendi: aurora "SWIPE TO PLAY" ipucunu
gösteriyor, okey menüsü ve günlük bonusu doğru, bibo'ların dördü de sıfırlanmış
sayaçlarla (`RECORD 0`, `1/320 COURSES OPEN`, `DISTRICT 1 · MISSION 1`,
`DAY 1 · found 3/30`) açılıyor, card-royale hub'ı 56 oyunu listeliyor.

## 38 · card-royale: 40 DÜĞME TAŞMASI — beş dilde ölçülünce

Şimdiye kadar arayüzler hep TEK dilde ölçülüyordu. Metin dile göre uzar;
`tests/dil_tasma.gd` yazıldı: kaynaktaki her `button(...)` çağrısının metnini
beş dilde ölçüp istenen genişliğe sığıp sığmadığına bakar.

```
İLK TARAMA: 63 düğme × 5 dil → 40 TAŞMA
   fr 15 · es 12 · de 8 · en 4 · tr 1
en kötüleri:
   de 'STAPEL NEHMEN'  243 px > 180    fr 'SE COUCHER'      198 px > 150
   fr 'CHANGER DE POSITION' 317 > 280  es 'TERMINAR TURNO'  259 px > 240
```

Yani Türkçede ve İngilizcede bile taşma vardı; Fransızca ve İspanyolca en kötüsü.

**Kök neden:** düğmeler SABİT genişlikle kuruluyor (`Vector2(180, 74)`) ama
Godot düğmesi metin sığmazsa KENDİLİĞİNDEN genişler — sabit genişlik bir
garanti değil, yalnız bir dilek. Uzun çeviri komşu düğmeye taşıyordu.

**Düzeltme:** ortak `CardGameBase.sigdir_punto()` — metin sığana kadar punto
26'dan 15'e iner. **Yerleşim sabit kalır, metin küçülür**; kısaltma ya da "..."
yok, çünkü düğmenin ne yaptığı okunmalı. `button()` ve `_hud_button()` ikisi de
kullanıyor (27+13 oyunun ortak çubuğu).

15 puntoda bile sığmayan **iki** Fransızca karşılık kısaltıldı:
`DÉFAUSSER + PIOCHER` → `DÉFAUSSE + PIOCHE`, `PIOCHER DANS LE STOCK` →
`PIOCHER AU STOCK`.

```
SONRA: 63 düğme × 5 dil · hepsi sığıyor
```

**Cihazda doğrulandı** (Almanca): `< MENÜ · NEU · RÜCKGÄNGIG` — 180 px düğmede
200 px olan `RÜCKGÄNGIG` artık tam sığıyor, komşusuyla çakışmıyor.
Karşı-denetimde sığdırma kuralı kapatılınca test 40 taşmayı geri buluyor.

## 39 · bibo kabukları da beş dilde ölçülüyor artık

`tests/panel_yerlesim.gd` (4 oyun) tek dilde ölçüyordu; beş dile yayıldı —
her dilde `_rebuild(true)` ile arayüz yeniden kurulup duraklatma paneli ve menü
kartı yeniden ölçülüyor. Dördü de temiz.

> **Boşa geçme koruması eklendi:** dil gerçekten değişmiyorsa döngü aynı
> yerleşimi beş kez ölçüp "temiz" derdi. Test artık bir düğme metnini her dilde
> toplayıp **en az ikisinin farklı olmasını** şart koşuyor; değilse
> "DİL DEĞİŞMİYOR — test boşa geçiyor" diyip düşüyor.

## 40 · night-hunt: OYUN 1. DALGADA SONSUZA KİLİTLENİYOR *(en ağır bulgu)*

Emülatörde night-hunt elle oynandı. 1. dalgada dört vampir göründü, oyuncuya
doğru yürüdü, **yanından geçti ve ekrandan kayboldu.** Sonra hiçbir şey olmadı:

```
üst çubuk :  WELLE 1 · 4 Gegner      (hiç ilerlemedi)
orta      :  0 · "0 erlegt"          (hiç ölüm sayılmadı)
sol üst   :  can çubuğu TAM YEŞİL    (kimse oyuncuya vurmadı)
mermi     :  12 → 4                  (ateş edildi, kimse ölmedi)
```

Oyun ne kazanılabiliyor ne kaybedilebiliyordu. Otuz dakika beklense de aynı.
**Mağazaya bu hâlde çıksa oyunun tamamı oynanamazdı.**

### Kök neden 1 — DONUK KONUM

`ragdoll.gd` yürürken **gövdeyi** (`bodies[TORSO]`, bir `RigidBody2D`) öteler;
uzuvlar ona bağlı olduğu için düşman ekranda yürür. Ama ragdoll **düğümünün
kendi dönüşümü doğduğu yerde donuk kalır.** `main.gd` on ayrı yerde düğümün
konumunu okuyordu ve bunların dördü doğrudan oynanışı belirliyordu:

| okuyan | sonuç |
|---|---|
| `_temas_hasari()` | düşman oyuncunun içinden geçiyor, hiç hasar vermiyor |
| `_hedef_nisanda()` | otomatik ateş düşmana değil **doğuş noktasına** kilitleniyor |
| savurma yeteneği | kuşatmayı hiç saymıyor, yetenek hiç tetiklenmiyor |
| ağır darbe geri itmesi | görünmeyen düğümü itiyor, düşman kıpırdamıyor |

Başsız ölçüm farkı tam olarak gösterdi (9.9 s benzetim):

```
düğüm  700  790  880  970      ← main.gd bunu okuyordu
gövde  315  219  495  399      ← düşman GERÇEKTE burada
```

Düzeltme: `torso_position()` zaten vardı ama hiç kullanılmıyordu; on çağrı
yerinin hepsi ona çevrildi. Geri itme için `geri_it()` eklendi — itme TÜM
uzuvlara uygulanır, yalnız gövdeye uygulamak iskeleti gererdi.

### Kök neden 2 — TAKİP YOK

`walk_dir` doğuşta `-1` (sola) atanıp **bir daha hiç değişmiyordu.** Oyuncu bir
engel değil; düşman içinden geçip sonsuza kadar sola yürüyor. Dalganın bittiği
`live == 0` ile anlaşıldığı ve kaçan düşman `alive` kaldığı için **dalga bir
daha asla bitmiyordu.**

Düzeltme: `_dusman_takip()` her karede `walk_dir`i oyuncuya çevirir. 40 px'lik
ölü bant titremeyi keser (o mesafede zaten 34 px'lik temas hasarı devrede).

### Ölçüt

`tests/dusman_takip.gd` üç şeyi birden ölçer, üçü de gerçek oynanış ölçütü:
yaklaşma, geride kalmama, temas hasarı.

```
ÖNCE : en yakın düşman 700 px'te DURUYOR · geride 0 · can hiç düşmüyor
SONRA: 678 px → 3 px · en geride 41 px · can düştü=true
```

### Bunun bir yan sonucu

Bu oyunun yükseliş (upgrade) sistemi dalga bitince açılıyor. Dalga hiç bitmediği
için **35 numaralı bulguda kurulan yükseliş seçici hiç ekrana gelemiyordu.**
İki kusur birbirini gizliyordu: biri düzeltilmeden ötekinin düzeldiği
görülemezdi.

## 41 · night-hunt: dokunma düğmeleri ekrandan taşıyor *(dile bağlı)*

`touch_controls.gd` düğmeleri daire olarak kurulur: 96×96 kutu, köşe yarıçapı
48. Ama `Button` metin sığmazsa **kendiliğinden genişler** — `custom_minimum_size`
yalnız bir ALT sınırdır. İki sonucu birden vardı:

1. **Daire yamuluyordu.** 96 geniş kutuda 48 yarıçap daire; 138 geniş kutuda
   hap. Üç düğmeden biri hap, ikisi daire.
2. **Ekran dışına taşıyordu.** Kutu sağ kenara çapalı (`PRESET_BOTTOM_RIGHT`,
   x = −96−24), yani genişleyen düğme sağa doğru büyüyor.

```
tr ŞARJ        sığıyor
en WEAPON      100 px  > 96
es RECARGAR    117 px  > 96
fr RECHARGER   132 px  > 96
de NACHLADEN   138 px  > 96
```

Türkçe cihazda görünmeyen bir kusur, Alman oyuncunun ekranının dışına taşıyordu.

**Düzeltme:** yerleşim sabit kalır, punto küçülür (22 → en az 12); `clip_text`
son güvence. Cihazda doğrulandı: Almanca `NACHLADEN` · `WAFFE` · `FEUER` üçü de
tam daire, hepsi sığıyor.

### Aynı düzeltmenin ikinci kazancı — dil değişince güncellenmiyorlardı

Düğmeler `b.text = tr("ŞARJ")` ile kuruluyordu: `tr()` sonucu **donmuş bir
dizedir**, oyuncu oyun içinde dili değiştirince Godot onu bir daha çeviremez.
Artık HAM ANAHTAR yazılıyor ve `Control` her dil değişiminde kendi çeviriyor;
`NOTIFICATION_TRANSLATION_CHANGED` gelince punto yeniden hesaplanıyor.

Cihazda künye panelinden 🌐 ile İngilizce → Almanca geçildi: HUD'un tamamı
(`WELLE 1 · 4 Gegner`, `TAG · Vampir`, `0 erlegt`, `Pistole`) ve üç dokunma
düğmesi anında Almancaya döndü.

## 42 · Ölçüm aracının kendisi: iki kör nokta

**(a) `i18n.py` ham `text` özelliğini okuyordu.** Godot `Control`ları metni
çizerken `atr()`den geçirir; düğmeye ham anahtar yazmak (41'deki DOĞRU kalıp)
araç tarafından "sızıntı" sayılıyordu — dört dilde dört sahte bulgu. Araç artık
`atr()` ile **ekranda ne yazıyorsa onu** okuyor. Gerçek sızıntıyı kaçırmaz:
karşılığı olmayan anahtar `atr()`den de Türkçe çıkar (karşı-denetimle
doğrulandı).

**(b) Sızıntı alfabesi yalnız KÜÇÜK harflerdi** (`ğıİş`) — oysa bu depodaki
düğme etiketlerinin neredeyse hepsi BÜYÜK HARF. Karşı-denetimde ölçüldü: bir
düğmeye `ŞIĞIRTMAÇ` yazıldı, araç **sıfır** sızıntı bildirdi. Yani çevrilmemiş
büyük harfli bir etiket sessizce geçiyordu. Alfabeye `Ğ` ve `Ş` eklendi;
noktasız büyük `I` bilerek dışarıda (İngilizce/Almanca onu meşru kullanır).
Genişletilmiş alfabeyle sekiz oyun yeniden tarandı: gizli sızıntı yok.

## 43 · night-hunt: ölünce ekranda HİÇBİR ŞEY belirmiyor

40 numaralı kusur düzeltilip temas hasarı çalışmaya başlayınca ilk kez
ölünebildi — ve ölümün de bozuk olduğu görüldü. Cihazda can çubuğu boşaldı,
oyuncu yere düştü, oyun dondu. Skor yok, "yeniden başla" yok, çıkış yok:
**oyuncunun tek seçeneği uygulamayı zorla kapatmaktı.**

`main.gd` şunu yazıyordu:

```gdscript
if _hud and _hud.has_method("oyun_sonu"):
    _hud.oyun_sonu(wave, score)
set_process(false)
```

`hud.gd`'de **`oyun_sonu()` diye bir yöntem yoktu.** `has_method()` koruması
çağrıyı sessizce yutuyor: ne hata, ne uyarı. `call_group` ile aynı sınıf hata
(bkz. 35 numara, yükseliş seçici) — bu depoda üçüncü kez.

**İki kusur birbirini gizliyordu.** Temas hasarı bozuk olduğu için oyuncu hiç
ölemiyordu; ölemediği için ölüm ekranının yokluğu hiç görülemiyordu. Kapı
ikisinde de yeşil yanıyordu.

**Düzeltme:** `oyun_sonu()` yazıldı — AV BİTTİ · DALGA %d · PUAN %d · EN İYİ
DALGA %d ve basılabilir bir YENİDEN BAŞLA düğmesi; dünya duraklatılır.
`has_method()` koruması bilerek KALDIRILDI: yöntem bir gün yeniden kaybolursa
sessizce değil gürültüyle bildirilsin.

### Yan bulgu: en iyi dalga hiç kaydedilmiyordu

`nh_en_iyi_dalga` iki yerde **okunuyordu** — `Weapons.acik(...)` (silah kilidi)
ve `Terrain.acik(...)` (harita kilidi) — ama **hiçbir yerde yazılmıyordu.**
Yani ikisi de sonsuza kadar 1'de kalıyor; oyuncu ne yeni silah ne yeni harita
açabiliyordu. İçerik vardı, kapısı yoktu. Kayıt koşunun bittiği ana eklendi.

**Ölçüt:** `tests/olum_akisi.gd` ölümü oyunun kendi yolundan zorlar ve dört
şeyi ölçer: panel var mı · içinde dalga ve puan YAZIYOR mu · düğme BAĞLI mı ·
en iyi dalga kaydedildi mi. Karşı-denetimde `oyun_sonu` yeniden gizlendi ve
test cihazdaki belirtiyi birebir yeniden üretti.

## 44 · night-hunt: her ölümde çalışma-anı hatası — hiçbir ölüm sayılmıyordu

Ölüm ekranı düzeltilip yeniden oynanınca cihaz günlüğü şunu verdi:

```
E godot : SCRIPT ERROR: Trying to assign value of type 'int' to a variable
          of type 'Dictionary'.
E godot :    at: _on_enemy_died (res://scripts/main.gd:981)
```

`yetenek.olum_bildir()` `[mermi, can]` yani `[int, float]` döndürüyordu;
`main.gd` ise sözlük listesi bekleyip `var od: Dictionary = odul` yazıyordu.
**İki taraf sözleşme üzerinde anlaşmamıştı.** `Array` tipsiz olduğu için
derleme temiz geçiyordu.

GDScript hatayı o satırda **keser**; işleyicinin gerisi hiç çalışmaz:

```gdscript
for odul in yetenek.olum_bildir():
    var od: Dictionary = odul        ← BURADA KESİLİYOR
...
kills += 1                            ← hiç çalışmadı
score += 100                          ← hiç çalışmadı
_hud.set_score(score, kills)          ← hiç çağrılmadı
```

Cihazda görülen belirti tam olarak buydu: **31 isabet → SCORE 310, ama
"0 hunted".** Puan yalnız isabetten geliyordu; tek bir ölüm sayılmamıştı.
Ölümün ağır çekimi, sarsıntısı ve titreşimi de aynı satırın arkasındaydı —
oyunun "imza anı" olarak tarif edilen şey hiç oynamıyordu.

**Bu depoda dördüncü sessiz-yol kusuru:** `call_group` boş gruba, `has_method`
olmayan yönteme, ve şimdi **sinyal işleyicisinde çalışma-anı hatası** — üçü de
oyunu çökertmez, yalnız o çağrıyı sessizce yarıda keser.

**Düzeltme:** sözleşme sözlük tarafında sabitlendi (`{"tur": …, "miktar": …}`),
gerekçesi `yetenek.gd`'de künyelendi.

**Ölçüt:** `tests/olum_sayimi.gd` düşmanı oyunun kendi yolundan öldürür
(`hit()` → `die()` → `died` sinyali) ve `kills`/`score`/HUD'un ilerlediğini
ölçer.

> **Test ilk yazımında BOŞA GEÇİYORDU.** Tek düşman öldürüyordu; ödüller ise
> "her 2." ve "her 3." ölümde veriliyor, yani ilk ölümde liste BOŞ dönüyor ve
> tip uyuşmazlığı hiç ortaya çıkmıyordu — bozuk sözleşmeyle bile test geçti.
> Dörde çıkarıldı; karşı-denetim artık cihazdaki hatayı birebir üretiyor:
> `2. ölümde KILLS İLERLEMEDİ: 1 → 1`.

## 45 · SEKİZ OYUNUN HEPSİNDE titreşim izni eksik — haptik tamamen ölü

Aynı günlük taramasında, saniyede birkaç kez:

```
W Godot : SecurityException: VIBRATE permission not found. Make sure it is
          declared in the manifest or enabled in the export preset.
```

Sekiz oyunun sekizi de `Input.vibrate_handheld()` çağırıyor — isabet, ölüm,
patlama, eşleşme, birleşme anlarında — ama **hiçbirinin export ön ayarında
`permissions/vibrate` yoktu.** Yani dokunsal geri bildirim kanalının tamamı
sessizce yok sayılıyordu; kod vardı, izin yoktu.

Bu, `his.py` ile ölçülüp ayarlanmış (12–45 ms, iOS için süre-bağımsız
tasarlanmış) bir kanalın **cihazda hiç çalışmaması** demek.

**Düzeltme:** sekiz oyunun her iki Android ön ayarına (Debug + Release)
`permissions/vibrate=true` eklendi.

| oyun | haptik çağrısı | izin (önce → sonra) |
|---|---|---|
| aurora-2048, card-royale, okey-classic, night-hunt | var | yok → **var** |
| bibo-dash, bibo-tumble, bibo-market, bibo-bash | var | yok → **var** |

## 46 · night-hunt: dünyanın altında ölüm düzlemi yok — kilidin ikinci biçimi

40 numaralı kusur düzeltildikten sonra oyun yeniden açıldı ve bu kez **kanyon
haritası** geldi: zemin kesintili, plato aralarında dipsiz boşluklar var.

`ragdoll.gd` zemin ışını boş dönünce "düşmeye başla" diyor:

```gdscript
else:
    # zemin yok (uçurum) — düşmeye başla
    torso.global_position = from + Vector2(0.0, 380.0 * delta)
```

Ama **düşüşün bir sonu yoktu.** `player.gd` de aynı: `is_on_floor()` false
olduğu sürece yerçekimiyle iniyor, hiçbir tabana çarpmıyor.

İki ayrı kilit:

| düşen | sonuç |
|---|---|
| **düşman** | `alive` kalır → `live` asla 0 olmaz → **dalga hiç bitmez** |
| **oyuncu** | ne ölür ne yere değer → **oyun sessizce donar** |

Bu, 40 numaradaki kilidin **haritaya bağlı ikinci biçimi**: orada düşman
oyuncunun yanından geçip gidiyordu, burada altından. İlk düzeltme (takip AI)
bunu çözmez — takip eden düşman da uçuruma yürüyebilir.

**Düzeltme:** `_ucurum_denetimi()` — `ground_y()` en alçak zemini `y = 0` verir
(yukarısı negatif), kameranın alt sınırı 180'dir; 600 ikisinin de çok altında.
Oraya düşen düşman dalgadan **düşülür** (puan vermez — öldürülmedi, kayboldu),
düşen oyuncu **ölür**.

Oyuncu için ayrı bir `ucuruma_dustu()` yazıldı: `hasar_al()` dokunulmazlık
penceresinde erken dönüyor, yani vurulduktan hemen sonra düşen oyuncu o yoldan
ölemezdi. Uçurum ölümü dokunulmazlığı ve dolum siperini **aşar**.

**Ölçüt:** `tests/ucurum.gd` ikisini de dipsiz boşluğa atar. Karşı-denetimde
denetim kaldırıldı ve test kilidi birebir yeniden üretti:
`DÜŞEN DÜŞMAN HÂLÂ SAYILIYOR (1) — dalga hiç bitmez`.

## 47 · night-hunt: telefonda "PRESS R TO RELOAD" yazıyordu

Mermi bitince HUD sol üstte `R İLE DOLDUR` / `PRESS R TO RELOAD` yazıyordu —
**bir klavye ipucu.** Telefonda R tuşu yok; oyuncu, mermisi bittiği en kritik
anda kendisinde bulunmayan bir tuşu gösteren bir yazı görüyordu.

İpucu artık cihaza göre: `DisplayServer.is_touchscreen_available()` doğruysa
sağ alttaki düğmeyi gösteren `ŞARJA BAS` / `TAP RELOAD` / `NACHLADEN TIPPEN` /
`TOCA RECARGAR` / `APPUYEZ RECHARGER`, değilse eski klavye ipucu.

Sekiz oyunun tamamı bu sınıf için tarandı (`BOŞLUK|TUŞ|KLAVYE|FARE|TIKLA|R İLE|
WASD|ENTER|ESC` düzeniyle): başka klavye/fare ipucu yok.

## 48 · night-hunt: otomatik ateş, düşman YAKLAŞTIKÇA çalışmayı bırakıyordu

Otomatik şema bu oyunun **varsayılan** kontrol şeması: oyuncu yalnız nişan alır,
tetiği oyun çeker (`touch_controls.gd` künyesi, Dead Trigger 2 araştırması).
Tetiği `_hedef_nisanda()` çekiyor ve ölçütü tek başına **açısal** bir koniydi
(7°).

Emülatörde ölçüldü: yatay nişanla üç tur boyunca **sıfır isabet**, şarjör dolu,
oyuncu öldü. Nedeni başsız ölçümle bulundu — düşmanın gövdesi oyuncunun
merkezinden **her zaman 24 px yukarıda**, ve sabit bir dikey kaymanın açısı
mesafe küçüldükçe **büyür**:

```
uzaklık 663 px → 2.1°   ✓ koninin içinde
uzaklık 210 px → 6.6°   ✓ sınırda
uzaklık 159 px → 8.7°   ✗ DIŞARIDA
uzaklık  66 px → 21.3°  ✗ çok dışarıda
```

Yani otomatik ateş tam gerektiği anda — düşman üstüne gelirken — susuyordu.

**Düzeltme:** kural artık "ya/ya da". Ya açısal koninin içinde (uzak menzilde
7° ≈ 81 px yanal, hassasiyet korunur), ya da nişan ışınına **dik uzaklık**
gövde yarıçapından (52 px) küçük. Arkaya ateş edilmez (`cosa <= 0` elenir).

**Ölçüt:** `tests/oto_nisan.gd` tek düşmanı 500→45 px arasında sekiz mesafeye
taşır, nişanı yatay tutar ve her mesafede hedefin tanınmasını şart koşar; ayrıca
45° yukarıdaki düşmanın **reddedildiğini** ölçer (kuralın her şeye "evet"
dememesi). Karşı-denetim cihazdaki belirtiyi birebir üretti:
`YAKINDA HEDEF TANINMIYOR: 160 px, 110 px, 70 px, 45 px`.

### Cihazda sonuç

Aynı adb girdisiyle, düzeltmeden önce ve sonra:

```
ÖNCE : WAVE 1 · 0 hunted · SCORE 0     (şarjör dolu, oyuncu öldü)
SONRA: WAVE 2 · 7 hunted · SCORE 1330  (dalga ilerledi, yükseliş açıldı)
```

## 49 · night-hunt: haritanın kenarı görünmez bir uçurumdu

Ölçüldü (başsız): oyuncu x = 140'ta doğuyor, arazi 0'da bitiyor, **orada duvar
yok.** Sola yürüyen oyuncu **x = −238'e** kadar gidip düşüyordu — üstelik kamera
`limit_left = 0`'da durduğu için düşüş **ekran dışında** kalıyor: oyuncu iki
saniye sola yürüyor ve neden öldüğünü göremiyordu.

Haritanın ORTASINDAKİ uçurumlar bilerek ölümcül (46 numara) — onlar tasarım.
Haritanın KENARI ise eksik sınırdı. `_kenar_duvari()` oyuncuyu arazi içinde
tutar; ayrıca düşman doğuş noktası da arazi içine kırpıldı (oyuncu sağ uca
dayanırsa düşmanlar boşlukta doğup uçuruma iniyor, dalga hiç savaşılmadan
"temizlenmiş" sayılıyordu).

```
ÖNCE : gezilen [-238 .. 140]   oyuncu düştü ve öldü
SONRA: gezilen [  36 .. 3324]  arazi [0 .. 3360], oyuncu hayatta
```

**Ölçüt:** `tests/kenar_duvari.gd`.

> **Testin sırası düzeltildi.** İlk yazımında "oyuncu yürüdü mü" koruması sınır
> denetimlerinden ÖNCE geliyordu; duvar kaldırılınca oyuncu 378 px yürüyüp
> ölüyor ve bir daha yürüyemiyor, test de "boşa geçiyor" diyerek ASIL kusuru
> (kenarda duvar yok) hiç bildirmiyordu. Yanlış teşhis, teşhissizlikten kötüdür.

## 50 · YÜKSELİŞ KARTLARINDA METİN KARTIN DIŞINA TAŞIYOR — satır sırası kusuru

Yükseliş paneli beş dilde çizdirilip incelendi. Fransızca "Canon Long" kartının
açıklaması **kartın sağ kenarından taşıp iki kartın arasına** yazıyor ve son
kelime kesiliyordu.

**Kök neden — SATIR SIRASI.** `Control.set_size()` verilen değeri
`get_combined_minimum_size()` ile **alttan kırpar**. Autowrap KAPALIYKEN bir
`Label`ın en küçük genişliği metnin **tek satırlık** genişliğidir:

```gdscript
acik.text = tr(...)                        # uzun Fransızca metin
acik.size = Vector2(g - 32.0, 90.0)        # 268 istendi
acik.autowrap_mode = AUTOWRAP_WORD_SMART   # ARTIK ÇOK GEÇ
```

Ölçüldü: **istenen 268, gerçek 346.** Sonradan autowrap açmak en küçük boyu 1'e
indirir ama **boyutu geri küçültmez.** Türkçe/İngilizce/Almanca metinler 268'e
sığdığı için kusur yalnız Fransızcada görünüyordu.

**Ölçüt:** `tests/yukselis_kart_tasma.gd` kataloğun **24 yeteneğinin hepsini**
beş dilde kart olarak açar (tek koşu yalnız üç teklif gösterir — kataloğun
sekizde biri) ve her etiketin kartın içinde kaldığını ölçer. Karşı-denetim eski
sırayı geri koyunca **Almanca 5, İspanyolca 3+** kart daha taştı: gözle görülen
tek Fransızca kart, buzdağının görünen kısmıymış.

### Aynı kusur beş oyunda daha vardı

Depo bu satır sırası için tarandı; `games/Eski/` dışında **beş** şipping kod
yolu aynı hatayı yapıyordu — hepsi uzun, çok satırlı metinler (künye, hikâye,
duyuru):

| dosya | düğüm |
|---|---|
| aurora-2048 · main.gd | gizlilik paneli gövdesi |
| bibo-bash · main.gd | kart etiketi |
| bibo-dash · hud_dash.gd | duyuru (toast) |
| bibo-market · main.gd | hikâye satırları |
| card-royale · royale_shell.gd | künye gövdesi |

Beşi de düzeltildi ve kusur **kapıya** bağlandı: `release_gate.py ·
denetim_autowrap_sirasi` aynı düğümde `.autowrap_mode`u `.size`dan sonra yazan
her satırı reddediyor. Karşı-denetimde tek satır geri alındı, kapı kapandı.

**Neden kapıda, testte değil:** kusur DİLE BAĞLI. Türkçe metin kutuya sığdığı
için geliştirme sırasında hiç görünmez; yalnız çeviri uzayınca patlar. Kaynakta
yakalamak, beş dilde ekran çizip bakmaktan çok daha ucuz.

## 51 · night-hunt: yetenek "durum" etiketleri hiç çevrilmemişti

Aynı beş dilli çizimde görüldü: kartların altındaki durum etiketleri —
`Kuşatma`, `Mesafe`, `Ayakta`, `Dayanıklı`, `Karanlık`, `Mühimmat` — Almanca ve
Fransızca kartlarda da **Türkçe** kalıyordu. Yetenek ADI ve AÇIKLAMASI
çevriliyken.

Kod doğruydu (`tr(String(kayit.get("durum_ad", "")))`); eksik olan sözlüktü.
`anahtar.py` bunu göremez, çünkü ölçtüğü şey `tr("düz metin")` çağrılarıdır —
buradaki argüman çalışma anında JSON'dan geliyor. Altı etiket beş dile çevrildi.

## 52 · QA SONDALARI YAYIMLANAN APK'NİN İÇİNE GİRMİŞ

`has_method("X")` çağrılarının tamamı tarandı (110 çağrı) ve karşılığı olmayan
32 tanesi incelendi. Çoğu yanlış alarmdı (`get_root` motorun kendi yöntemi;
`basla`/`bitir` aurora ve card-royale'de zaten çağrılmayan ölü bir kod
yolunda). Ama tarama **başka bir şeyi** ortaya çıkardı: iki oyunun **kökünde**
beş tane tek seferlik QA sondası duruyordu — ve APK'lerin içine girmişlerdi.

```
card-royale.apk : assets/_qa_probe.gdc     assets/_probe_sig.gdc
bibo-dash.apk   : assets/_dash_metric.gdc  assets/_probe.gdc  assets/_aabb.gdc
```

`export_filter="all_resources"` kökteki her `.gd`yi toplar; `exclude_filter`
yalnız `tests/*, docs/*, store/*, *.md` diyor. Sondalar oyuna hiçbir yerden
bağlı değil: ölü ağırlık ve QA kancalarının sevkiyata sızması.

**Neden birikiyorlar:** `standards.py` ölçüm için `probe.gd`yi projenin köküne
`_qa_probe.gd` adıyla kopyalar ve `finally` ile siler — ama süreç öldürülürse
(alarm/SIGKILL) `finally` çalışmaz ve dosya kalır. Bu depoda aynı sınıf bir
artık (`_zz_freed_probe.gd`) test süitini **saatlerce** askıda bırakmıştı.

**Düzeltme:** beşi de silindi, `.gitignore`a kural eklendi ve kapıya
`denetim_kok_sondalari` bağlandı — proje kökündeki her `_*.gd` yayını durdurur.
Karşı-denetimde boş bir `_qa_probe.gd` yaratıldı, kapı kapandı.

## 53 · aurora-2048: İSTATİSTİK panelinde İngilizce arayüzde Türkçe metin

Sekiz oyunun tamamı emülatörde temiz kurulumla açılıp maymun testinden geçirildi
(140 dokunuş, sabit tohum). **Sekizinde de sıfır `SCRIPT ERROR`, sıfır
`USER ERROR`, sıfır `VIBRATE` uyarısı.** Ama aurora'nın İSTATİSTİK panelinde
İngilizce cihazda üç Türkçe satır kaldı:

```
Games played     0
Toplam hamle     0      ← Total moves
Toplam birleşme  0      ← Total merges
Daily streak     0 gün  ← 0 days
```

İlk ikisi `_stat_row(panel, y, "Toplam hamle", …)` ile geçiyordu; `_stat_row`
etiketi `tr()`den geçiriyor ama sözlükte karşılık YOKTU. Üçüncüsü
(`"%d gün" % streak`) hiç `tr()`den geçmiyordu.

**Neden iki araç da göremedi:**
* `anahtar.py` yalnız `tr("düz metin")` çağrılarını tarıyordu; buradaki metin
  bir YARDIMCI FONKSİYONA argüman olarak gidiyor.
* `i18n.py` oyunu her dilde açıp ekrandaki etiketleri okuyor — ama bu panel
  ancak bir düğmeye basınca DOĞUYOR, açılıştaki sahnede yok.

İkisinin **ortak kör noktası**. Aynı kör nokta night-hunt yükseliş kartlarındaki
`durum_ad` etiketlerini de gizlemişti (51 numara).

## 54 · Ölçüm aracı: `anahtar.py` iki büyük kör noktasıyla çalışıyormuş

**(a) ÇEVİREN YARDIMCILARA GEÇEN METİNLER.** Araç artık önce *çeviren
yardımcıları* buluyor (gövdesinde kendi parametresini `tr()`den geçiren
fonksiyonlar), sonra o fonksiyona düz metin veren her çağrıyı sözlükte arıyor.
İlk taramada aurora'nın iki eksik anahtarını ve card-royale'de dokuz oyun
başlığını buldu.

**(b) TÜM DİLLER TEK KÜMEDE BİRLEŞTİRİLİYORDU** — aracın en ağır kusuru.
Bir anahtar dört dilin üçünde varsa küme onu "var" sayıyor, eksik olan dördüncü
dil sessizce Türkçe kalıyordu. Karşı-denetimde ölçüldü: aurora sözlüğünden
`"Toplam hamle"` **yalnız İngilizce bloğundan** silindi ve araç **sıfır eksik**
bildirdi. Artık her dil ayrı denetleniyor ve rapor eksik dili adıyla söylüyor:

```
scripts/main.gd:1156  tr('Toplam hamle')  → eksik dil: en
```

CSV kullanan dört bibo oyununda ayrıca **boş hücre** de eksik sayılıyor
(anahtarın satırda bulunması yetmez). Karşı-denetim: `ui.csv`de tek bir
İngilizce hücre boşaltıldı, araç `SHELL_PLAY → eksik dil: en` dedi.

Güçlendirilmiş araçla sekiz oyun yeniden tarandı: **0 eksik anahtar.**

## 55 · card-royale: dokuz oyun başlığı hiçbir dile çevrilmemişti

Yeni yardımcı taraması `_chrome("…")` ile kurulan 25 ekran başlığından
dokuzunun sözlükte hiç bulunmadığını gösterdi. Kalan 16'sı (Türkçe adlar)
çevriliydi — yani kural "başlıklar çevrilir", dokuzu unutulmuş.

Uluslararası adı zaten yerel ad olanlar korundu, olmayanlara gerçek yerel
karşılık verildi — ekran başlığı ve hub adı **birlikte**, yoksa hub'da
"Crazy Eights" yazarken oyun ekranında "Mau-Mau" yazardı:

| kaynak | de | es | fr |
|---|---|---|---|
| CRAZY EIGHTS | MAU-MAU | OCHO LOCO | HUIT AMÉRICAIN |
| GIN RUMMY | GIN ROMMÉ | GIN RUMMY | GIN-RAMI |
| VIDEO POKER | VIDEOPOKER | VIDEOPÓQUER | VIDÉO POKER |
| BACCARAT | BACCARA | BACARÁ | BACCARA |
| CCG ARENA | SAMMELKARTEN-ARENA | ARENA DE CARTAS | ARÈNE DE CARTES |
| RUMMY 500 | ROMMÉ 500 | RUMMY 500 | RAMI 500 |
| TRIPLE MATCH | DREIERPAAR | TRÍO | TRIPLÉ |
| CASINO | CASSINO | CASSINO | CASSINO |
| TEXAS HOLD'EM | *(aynı)* | *(aynı)* | *(aynı)* |

## 56 · Üç ölü sinyal kaldırıldı

Sekiz oyunun tüm `signal` tanımları, bağlantılarıyla karşılaştırıldı. Reklam ve
satın alma otobüsleri (zaten kullanılmayan modüller) dışında dört ölü sinyal
çıktı ve dördü de kaldırıldı:

| sinyal | durum |
|---|---|
| `hud.yeniden_basla` | atılıyor, dinleyen yok — düğme zaten sahneyi yeniden yüklüyor |
| `yetenek.yukselis_hazir` | atılıyor, dinleyen yok — `main.gd` dönüş değerini kullanıyor |
| `ragdoll.limb_hit` | her isabette atılıyor, dinleyen yok — geri bildirim zaten `aci_verdi` seslerinde |
| `table_view.stock_clicked` | ne atılıyor ne bağlanıyor (okey) |

Aynı bilgiyi iki yoldan duyurmak, yollardan biri sessizce ölünce fark
edilmeyen kusurların kaynağıdır — bu oturumda tam olarak bu sınıftan **dört**
kusur çıktı (`call_group`, `has_method`, sinyal işleyicisinde tip hatası,
donuk konum okuma).

## 57 · bibo-market: İngilizce cihazda üç Türkçe metin

Maymun testinin karesinde görüldü:

```
8 ürün birleştir  0%      ← Merge 8 items
⚡ ELMAS                   ← ⚡ GEM
🧱 HAK                     ← 🧱 CLAIM
```

**Görev metninin karşılığı `ui.csv`de ZATEN VARDI** ("8 ürün birleştir" →
"Merge 8 items") ama `_gorev.text` ham veriyi yazıyordu — `tr()`den hiç
geçmiyordu. Ekonomi düğmelerinin iki etiketi ise sözlükte hiç yoktu;
`MKT_BTN_GEM` ve `MKT_BTN_CLAIM` anahtarlarıyla beş dile eklendi.

**Neden `i18n.py` göremedi:** "ELMAS" ve "HAK" Türkçeye özgü harf içermiyor
(hepsi düz Latin). Sızıntı ölçütü Türkçe harflere dayandığı için bu iki kelime
görünmezdi. 42-b numarada büyük harfler eklenmişti; bu ise ölçütün SINIRI —
Latin-harfli Türkçe kelimeler o yolla asla yakalanamaz.

**Bu yüzden kaynak tarafında yeni bir ölçüt eklendi** (bkz. 58).

## 58 · aurora-2048: ZAFER EKRANI her dilde Türkçeydi

Yeni "ham metin" taraması buldu:

```gdscript
_build_overlay("%d!" % _target, "Muhteşem — hedefe ulaştın!",
               "DEVAM ET", "YENİ OYUN", true)
```

`_build_overlay`in diğer **dört** çağrı yeri `tr()` kullanıyor; yalnız bu biri
ham Türkçe geçiyordu. Karşılıklar sözlükte zaten vardı. Yani oyunun **en önemli
anı** — 2048 taşına ulaşma ekranı — İngilizce, Almanca, İspanyolca ve Fransızca
cihazlarda Türkçe açılıyordu.

`i18n.py` göremez: o kaplama ancak hedef taşa ULAŞILINCA doğar, açılış
sahnesinde yoktur.

### Ölçüt: `anahtar.py` artık ham metni de arıyor

Araç önce *çevirmeyen yardımcıları* buluyor (parametresini `tr()`siz doğrudan
`.text`e yazan fonksiyonlar), sonra o fonksiyona düz metin veren her çağrıyı ve
her `X.text = "..."` atamasını bildiriyor.

Yanlış alarmlar iki kuralla eleniyor: biçim belirteçleri (`%d`, `%.2f`) ve
BBCode etiketleri (`[center]`) ölçmeden önce çıkarılıyor; marka adları
(`AURORA 2048`, `CARD ROYALE`, `ON AIR`, duraklat simgesi `II` …) açık bir
listede — her girdi "bu dize bilerek çevrilmiyor" KARARIDIR.

Sekiz oyun tarandı: aurora'nın zafer ekranı dışında ham metin yok.

## 59 · bibo-bash: OYUNCU SONSUZ ÖLÜM SARMALINDA *(oynanışı bitiren kusur)*

Emülatörde 1. görev oynandı ve HUD kalpleri piksel piksel örneklendi. Hem
**dururken** hem **koşarken** aynı sonuç:

```
dolu kalp:  2 · 0 · 1 · 2 · 0 · 1 · 2 …      (sonsuz döngü)
```

Oyuncu bir kez düştükten sonra **bir daha 5 cana çıkamıyor.** Sayılar
birbirini kesiyordu:

| değer | süre |
|---|---|
| düşman teması | 1 hasar / 0.6 sn (oyuncunun dokunulmazlık penceresi) |
| kalkma canı | 2 → tam **1.2 sn** ömür |
| kalkma dokunulmazlığı | 1.2 sn |
| yerde yatma | 1.6 sn |

Yani kalabalıktaki oyuncu **1.2 sn korunuyor, 1.2 sn yaşıyor, 1.6 sn yerde
yatıyor** ve baştan başlıyor. Üstelik oyunda **başka hiçbir iyileşme yok** —
ne can toplanabiliri, ne yenilenme; `apply_perk("hp")` yalnız kostümle bir kez
çalışıyor. Döngüyü kırmak için oyuncunun yapabileceği hiçbir şey yoktu.

**Düzeltme:** kalkma **tam canla**, dokunulmazlık 1.2 → **2.0 sn**. Düşmenin
cezası zaten 1.6 sn yerde yatmak ve süreli görevde kaybedilen zamandır; üstüne
"bir daha asla toparlanamazsın" eklemek cezayı geri dönülemez kılıyordu.

**Cihazda doğrulandı** — aynı adb girdisiyle, düzeltmeden önce ve sonra:

```
ÖNCE : 2 · 0 · 1 · 2 · 0 · 1 · 2 · 0     (tavan 2)
SONRA: 3 · 0 · 3 · 5 · 2 · 5 · 0 · 4     (tavan 5, toparlanıyor)
```

**Ölçüt:** `tests/olum_sarmali.gd` oyuncuyu iki kez düşürür ve her seferinde
tam canla + bir temas döngüsünden uzun korumayla kalktığını ölçer.
Karşı-denetimde eski sayılar geri konunca test
`1. turda EKSİK CANLA KALKTI: 2/5 — sarmal geri gelir` diyor.

> Yan not: `npc_actor.gd`in başlığında **"Store-safe: no damage dealt to the
> player yet"** yazıyordu — oysa düşmanlar hasar veriyor. Eski yorum, kodu
> okuyan herkesi yanlış yönlendiriyordu; düzeltildi.


---

# BU TURUN ÖZETİ (2026-08-31)

Dondurma kaldırıldıktan sonra sekiz oyunun tamamı emülatörde **elle oynanarak**
tarandı. 37–63 arası 27 başlık; bunların **23'ü düzeltilen kusur**, 4'ü ölçüm
araçlarının kendi kör noktalarıydı.

## Oynanışı bitiren kusurlar (mağazaya bu hâlde çıksa oyun oynanamazdı)

| # | oyun | kusur |
|---|---|---|
| 40 | night-hunt | dalga hiç bitmiyor — oyun 1. dalgada sonsuza kilitleniyor |
| 43 | night-hunt | ölünce ekranda hiçbir şey belirmiyor, oyun donuyor |
| 44 | night-hunt | her ölümde çalışma-anı hatası; hiçbir ölüm sayılmıyor |
| 46 | night-hunt | uçurumun dibi yok; düşen düşman ve oyuncu sonsuza düşüyor |
| 48 | night-hunt | otomatik ateş, düşman yaklaşınca çalışmayı bırakıyor |
| 49 | night-hunt | haritanın kenarı görünmez bir uçurum |
| 59 | bibo-bash | oyuncu sonsuz ölüm sarmalında; bir daha tam cana çıkamıyor |
| 60 | okey | oyunu başlatan düğme ilk bakışta görünmüyor (kaydırmanın altında) |

## Cihazda görünen, başsız testte görünmeyen kusurlar

41 (düğmeler ekran dışına taşıyor · dile bağlı) · 45 (sekiz oyunda titreşim
izni yok) · 47 (telefonda klavye ipucu) · 50 (kart metni dışarı taşıyor ·
dile bağlı) · 51, 53, 55, 57, 58, 62 (çeviri sızıntıları) · 52 (QA sondaları
APK'ye sızmış) · 56 (ölü sinyaller) · 61 (sahte "REKLAM" kutusu yayında da
çiziliyor).

## Ölçüm aracının kendi kusurları (en pahalıları)

- **42** `i18n.py` ham `text` okuyordu (doğru kalıbı sızıntı sayıyordu) ve
  sızıntı alfabesi yalnız küçük harfliydi — BÜYÜK harfli çevrilmemiş etiket
  sessizce geçiyordu.
- **54** `anahtar.py` (a) çeviren yardımcılara giden metni göremiyordu,
  (b) **tüm dilleri tek kümede birleştiriyordu** — bir dilde eksik anahtar
  görünmüyordu, (c) `tr()`den hiç geçmeyen ham metni aramıyordu.
- **63** `derleme.py` çözülemeyen hedefte sessizce "TEMİZ" diyordu; gerçek bir
  `Parse Error`ı bu yüzden gizledi.
- **50/52** kapıya iki yeni denetim eklendi: `denetim_autowrap_sirasi` ve
  `denetim_kok_sondalari`. İkincisi doğrulama turunda gerçekten yakaladı
  (unutulan `card-royale/_qa_dil.gd`).

## Yöntem notu

Her kusur için **karşı-denetim** yapıldı: düzeltme geri alınıp testin/kapının
gerçekten düştüğü görüldü. Bu tur boyunca üç test ilk yazımında **boşa
geçiyordu** (ölçtüğünü sandığı şeyi ölçmüyordu) ve karşı-denetim olmasa üçü de
yeşil yanacaktı:

- `olum_sayimi.gd` — tek düşman öldürüyordu; ödüller "her 2./3. ölümde"
  verildiği için tip uyuşmazlığı hiç tetiklenmiyordu.
- `kenar_duvari.gd` — "yürüdü mü" koruması sınır denetiminden ÖNCEydi; duvar
  yokken oyuncu düşüp ölüyor ve test asıl kusuru bildirmeden "boşa geçiyor"
  diyordu.
- `yukselis_kart_tasma.gd` — tek turun üç teklifini ölçüyordu; kataloğun
  24 yeteneğine çıkarılınca Almanca ve İspanyolcada 8 taşma daha çıktı.
- `menu_birincil_gorunur.gd` — `_build()` çocukları `queue_free()` ile siliyor
  ve silinme kare sonunda oluyor; kurup aynı karede ölçmek ESKİ kartı buluyordu
  (üç ekran oranı da aynı sayıyı verdi).

**Sekiz oyun da temiz kurulumla açılıp maymun testinden geçirildi
(140 dokunuş, sabit tohum): sıfır `SCRIPT ERROR`, sıfır `USER ERROR`.**

---

## 60 · okey: OYUNU BAŞLATAN DÜĞME İLK BAKIŞTA GÖRÜNMÜYORDU

Temiz kurulumla açıldığında menü kartında GAME / BOT 1-2-3 / TABLE / LANGUAGE /
TILES satırları ve günlük bonus görünüyor — **"YENİ OYUN" görünmüyordu.** Kart
içeriğe göre büyüyor ama ekran tavanına takılınca kaydırmaya dönüyor ve düğme
listenin en altında olduğu için kaydırma penceresinin ALTINDA kalıyordu. Tek
ipucu ince bir kaydırma çubuğuydu.

Kaydırma daha önceki bir taşmayı çözmüştü; **bu kusuru ise kaydırmanın kendisi
yaratmıştı.** Düzeltme, uzun listelerin standart çözümü: liste kayar, birincil
eylem sabit bir alt şeritte durur. Cihazda doğrulandı — NEW GAME artık kartın
altında sabit; ayarlar arkasından kayıyor.

**Ölçüt:** `tests/menu_birincil_gorunur.gd` üç ekran oranında düğmenin
(a) kaydırmanın içinde OLMADIĞINI, (b) kartın görünür dikdörtgeninde TAM
durduğunu ölçüyor. Karşı-denetimde düğme yeniden kaydırmaya sokuldu ve test
`'YENİ OYUN' KAYDIRMANIN İÇİNDE — ilk bakışta görünmez` dedi.

> **Testin ilk yazımı boşa geçiyordu.** `_build()` çocukları `queue_free()`
> ile siliyor ve silinme KARE SONUNDA oluyor; kurup aynı karede ölçmek ESKİ
> kartı buluyordu (üç ekran oranı da aynı sayıyı verdi: 617..1453). Kurulum ve
> ölçüm ayrı karelere alındı, silinmeye kuyruklanmış düğümler atlandı.

## 61 · okey: SAHTE "REKLAM" KUTUSU MASANIN ORTASINDA — yayın derlemesinde de

İlk elde, gösterge taşının üstüne binen, "REKLAM" yazan bir kutu belirdi.

`ad_bus.gd`'de ARA REKLAM yer tutucusu doğru korunuyordu:

```gdscript
if not SERVIS_BAGLI and not OS.is_debug_build():
    reklam_kapandi.emit(); return        # yayında hiç çizilme
```

ama **BANT yer tutucusunda (`_bant_goster`) bu koruma YOKTU.** Yani sahte
reklam kutusu yayın derlemesinde de çıkardı. Ara reklamın künyesi bunun
sonucunu zaten yazıyor: *Apple "App Completeness" (yer tutucu/işlevsiz
içerik), Google "kullanıcıyı yanıltan içerik" kapsamında REDDEDER.* Eksik olan,
aynı satırın burada da olmasıydı.

Düzeltme: aynı koruma banda da eklendi; hata ayıklama derlemesinde çizilmeye
devam eder (akışı görmek için), döngü de sürer.
Bant kodu yalnız okey'de var — diğer yedi kopyada `_bant_goster` yok.

## 62 · okey: ÖĞRETİCİNİN NEREDEYSE TAMAMI ÇEVRİLMEMİŞTİ

Oyunu ilk açan oyuncunun gördüğü **ilk metin** öğreticidir. İngilizce cihazda
kutunun başlığı "INDICATOR" yazarken gövdesi ham Türkçeydi:

```
INDICATOR
Bu taşın BİR ÜSTÜ o elin okeyidir. Okey her taşın yerine geçer.
                                        1 / 5  ·  devam için dokun
```

İki ayrı sebep:
1. `_draw()` yalnız `st["t"]`yi `tr()`den geçiriyordu, `st["d"]`yi değil; adım
   sayacı da ham Türkçe bir dizeydi.
2. Ölçüldü: **beş başlığın DÖRDÜ ve beş açıklamanın HEPSİ** dört hedef dilin
   hiçbirinde yoktu. Yalnız "GÖSTERGE" çevriliydi — o da bu yüzden İngilizce
   görünüyordu.

11 metin × 4 dil eklendi; açıklamalarda geçen düğme adları her dilin kendi
karşılığıyla yazıldı (DİZ → SORT / ORDNEN / ORDENAR / TRIER).

**Ölçüt:** `tests/ogretici_ceviri.gd` her adımın başlığını ve açıklamasını dört
dilde Türkçesiyle karşılaştırıyor; aynıysa "çevrilmemiş" diyor.
Kardeşi `night-hunt/tests/yetenek_ceviri.gd` aynı ölçütü 24 yeteneğin üç
alanına uyguluyor (288 ölçüm).

Bu iki test, iki aracın da göremediği yeri kapatıyor: metin bir VERİ
TABLOSUNDAN geliyor (`STEPS` dizisi, `yetenekler.json`), yani `tr("düz metin")`
taraması göremez; ekranda `draw_string` ile ya da bir modalda çizildiği için
`i18n.py`nin sahne taraması da göremez.

## 63 · Ölçüm aracı: `derleme.py` çözülemeyen hedefte SESSİZCE "TEMİZ" diyordu

`derleme.py` `--` ile başlamayan her argümanı bir oyun ADI sanıyor. Bu oturumda
defalarca `derleme.py --project games/okey-classic` yazdım; geriye
`"games/okey-classic"` kalıyor ve yol `games/games/okey-classic` oluyor. Godot
böyle bir proje bulamıyor, hiçbir damga basmıyor ve araç **TEMİZ** diyordu.

Gerçek sonuç: `menu_view.gd`de gerçek bir `Parse Error` varken araç "TEMİZ"
dedi; hata ancak testi elle koşturunca çıktı — ve tam doğrulama turunu
düşürdü. **Boşa geçen bir denetim, olmayan denetimden kötüdür.**

Düzeltme: hedefin `project.godot`u yoksa artık açıkça hata veriyor.


---

## CİHAZDA SON DOĞRULAMA — sekiz oyunun sekizi de elle oynandı

Bütün düzeltmeler yeniden derlenip emülatöre kurulduktan sonra tek tek elle
oynandı. Her satır ekran görüntüsüyle doğrulandı:

| oyun | ne yapıldı | sonuç |
|---|---|---|
| **aurora-2048** | kaydırmalarla oynandı, İSTATİSTİK açıldı | SCORE 55 · COMBO ×3 · panel tam İngilizce (`Total moves`, `Total merges`, `0 days`) |
| **card-royale** | hub → CLASSIC SOLITAIRE → Klondike, desteden kart çekildi | 56 oyun listeleniyor, Klondike açılıyor, deste J♦ dağıttı |
| **okey** | menü açıldı, YENİ OYUN'a basıldı, el başladı | NEW GAME artık kartın altında **sabit**; el açıldı, gösterge 9 |
| **night-hunt** | dalga oynandı, mermi bitirildi | WAVE 2 · 7 hunted · SCORE 1330 · **TAP RELOAD** (eskiden "PRESS R TO RELOAD") |
| **bibo-dash** | kaydırmalarla koşuldu | SCORE 66 · DONUTS 2 · HP ♥♥♥ okunur · görevler İngilizce |
| **bibo-tumble** | parkur oynandı | TIME 23.7s · FALLS 9 — dokunma karakteri gerçekten oynatıyor |
| **bibo-market** | görev satırı ve ekonomi düğmeleri | **Merge 8 items 0%** · **⚡ GEM** · **🧱 CLAIM** (üçü de Türkçeydi) |
| **bibo-bash** | görev oynandı, can izlendi | kalpler `3·0·3·5·2·5·0·4` — tavan 2 değil **5**, sarmal kırıldı |

Ayrıca sekizi de temiz kurulumla maymun testinden geçirildi (140 dokunuş, sabit
tohum): **sıfır `SCRIPT ERROR`, sıfır `USER ERROR`, sıfır `VIBRATE` uyarısı.**

## SON DOĞRULAMA TURU — 2026-08-31

Bütün düzeltmeler yerindeyken, temiz bir turda:

```
DERLEME   sekiz oyun                          TEMİZ
SÜİT      card-royale 70 · aurora 4 · dash 16 · tumble 17
          market 24 · bash 16 · okey 19 · night-hunt 24
          190/190                             PASS
ÇEVİRİ    sekiz oyun × beş dil                PASS
BİÇİM     14 156 çeviri, 0 uyuşmazlık         PASS
ANAHTAR   0 eksik anahtar (dil dil denetim)   PASS
GÖRSEL    64 sahne, 0 regresyon               PASS
KAPI      tüm denetimler                      AÇIK
```

Oturum başındaki süit **177 test**ti; bu turda **13 yeni davranış ölçütü**
eklendi ve hepsi ilk koşuda değil, **karşı-denetimden geçtikten sonra** kabul
edildi (kusuru geri koy → testin düştüğünü gör → düzeltmeyi geri getir).

| yeni test | neyi kilitliyor |
|---|---|
| `night-hunt/dusman_takip.gd` | takip · yaklaşma · temas hasarı |
| `night-hunt/ucurum.gd` | düşen düşman dalgadan düşer, düşen oyuncu ölür |
| `night-hunt/kenar_duvari.gd` | haritanın kenarı duvar, uçurum değil |
| `night-hunt/oto_nisan.gd` | otomatik ateş yakın mesafede de çalışır |
| `night-hunt/olum_akisi.gd` | ölüm ekranı · en iyi dalga kaydı |
| `night-hunt/olum_sayimi.gd` | her ölüm sayılır (sinyal işleyicisi kesilmez) |
| `night-hunt/dokunma_dugme_tasma.gd` | dokunma düğmeleri beş dilde kutusunda |
| `night-hunt/yukselis_kart_tasma.gd` | 24 kart × 5 dil, metin kartın içinde |
| `night-hunt/yetenek_ceviri.gd` | 24 yetenek × 3 alan × 4 dil çevrili |
| `bibo-bash/olum_sarmali.gd` | düşen oyuncu tam canla kalkar |
| `okey/menu_birincil_gorunur.gd` | "YENİ OYUN" ilk bakışta görünür |
| `okey/ogretici_ceviri.gd` | öğreticinin her satırı dört dilde |
| `okey/menu_dikey.gd` *(güncellendi)* | kaydırma sabit şeridin altına girmez |

Kapıya iki denetim eklendi: `denetim_autowrap_sirasi` (dile bağlı metin
taşmasını kaynakta yakalar) ve `denetim_kok_sondalari` (QA sondasının APK'ye
sızmasını durdurur — bu turda **gerçekten yakaladı**).

Üç ölçüm aracı düzeltildi: `i18n.py` (ekranda görüneni okuyor, alfabe büyük
harfleri de kapsıyor), `anahtar.py` (yardımcılara giden metin · ham metin ·
**dil dil** denetim) ve `derleme.py` (çözülemeyen hedefte artık sessizce
"TEMİZ" demiyor).

---

## 64 · `play.gd` BAŞSIZ KOŞUNCA HİÇBİR DÜĞMEYE BASMIYOR — kendi ölçümüm boşa geçti

card-royale'in 57 oyunundan elle yalnız 3'ünü oynamıştım; kalan 54'ü ölçmek için
depodaki oynama botunu (`play.gd`) bütün sahnelere sürdüm. Sonuç ürkütücü
göründü: **37 oyun 16 eylemde yalnız 1 durum değişimi** bildiriyordu.

Doğru değildi. Botu `--headless` ile koşturmuştum.

`Input.parse_input_event()` ile gönderilen dokunuş GUI'ye ancak bir görüntü
sunucusu varsa ulaşır. Başsızda sürücü çalışır, günlük yazar, ÖZET basar — ama
**hiçbir düğmeye basmaz.** Aynı dokunuş, aynı koordinat, iki kip:

```
--headless : SONRA → ÇEK(kapalı) · DUR(kapalı) · DAĞIT    (hiçbir şey olmadı)
pencereli  : SONRA → ÇEK · DUR · ...(kapalı)              (el dağıtıldı)
```

Üstelik başsızda görüntü alanı **1280×1280** çıkıyor, pencerelide 720×1280 —
koordinatlar tasarım kutusuyla bile uyuşmuyor.

`play.gd`in künyesi zaten "pencereli koşulur" diyordu; ben okumadan koşturdum.
Ama sürücünün SESSİZCE masum bir rapor üretmesi de kabul edilemez: boşa geçen
ölçüm, olmayan ölçümden kötüdür — yeşil yanar ve koruduğunu sanırsın. Sürücü
artık başsız koşuda **çalışmayı reddediyor**:

```
HATA: play.gd --headless ile koşulamaz (dokunuş GUI'ye ulaşmaz).
```

### Gerçek sonuç — 56 kart oyunu, pencereli tarama

```
eylem=16 · hata=0 · durum değişimi 3–16 arası      (56 sahnenin hepsi)
```

**Sıfır çalışma-anı hatası; her oyun gerçek girdiye tepki veriyor.**

En düşük iki oyun tek tek sondayla denetlendi ve ikisi de sağlam çıktı:

* **Memory (3/16)** — bot 0.75 sn'lik "eşleşmedi" kilidinde ve zaten açık
  kartlara dokunuyor; ikisi de `tap()`in DOĞRU davranışı. Doğrudan ölçüm:
  `tap(0)→first=0 · tap(1)→moves=1,busy · tap(2)→yok sayıldı · tap(3)→busy
  çözüldü,first=3 · tap(4)→moves=2` ve `new_game()` sayaçları sıfırlıyor.
* **Blackjack (4/16)** — DAĞIT'a basınca ÇEK/DUR açılıyor, dağıtım düğmesi
  kapanıyor; el birkaç eylemde bitiyor.

### Bu taramanın KANITLAMADIĞI şey

Oyun başına ~14 saniyelik rastgele ama kurallı girdi. "Açılıyor, çökmüyor,
gerçek dokunuşa tepki veriyor" der. **"Kazanılabiliyor" ya da "puanlama doğru"
DEMEZ.** 56 oyunun kural doğruluğu hâlâ elle ya da çözücü testleriyle
ölçülmeyi bekliyor.

---

# GÖZLE TUR PROGRAMI — 27 tur, her turda başka bir mercek

Kullanıcı isteği: "her şeye gözle tekrar tekrar bak, 27 kere baştan sona".
Aynı ekrana aynı koşulda 27 kez bakmak 27 kez aynı şeyi görmektir; bu yüzden
her tur **farklı bir eksende** yapılıyor: beş dil, dört en-boy oranı, oyun
durumları, modal katmanlar, temalar, derin ilerleme.

Araç: `tools/qa/tur.py` — 64 ekranı (card-royale'in 57 sahnesi + yedi oyun)
verilen dil/çözünürlükte çizdirip **kontakt sayfaları** üretir; şüpheli hücre
tam boyutta açılır. `shoot.gd`e `QA_LANG` ve `QA_RES` düğmeleri eklendi.

> **Aracı kurarken bir kusur çıktı:** `QA_LANG=de` verilip sahne
> `_initialize()`te kurulunca kare TÜRKÇE çıkıyordu — `Loc` autoload'ının
> `_ready()`i sonra çalışıp ayarın üstüne yazıyor. Sahne artık dil
> kurulduktan SONRA açılıyor.
>
> **Bilinen sınır:** dört bibo oyunu `Loc` kullanmıyor; kabuk kayıtta tercih
> yoksa işletim sisteminin dilini okuyor ve bu Mac Türkçe. `LANG`/`LC_ALL`
> vermek de yetmedi (macOS Godot sistem tercihini okuyor). O dördünün DİL
> turu emülatörde yapılıyor — cihazda İngilizce doğrulandı.

## 1. TUR — İngilizce, varsayılan oran (64 ekran)

**14 kusur; 13'ü çeviri sızıntısı, 1'i yerleşim.** Hepsi card-royale'de ve
hepsi ekranda GÖRÜNÜR — ama hiçbirini iki çeviri aracı da yakalayamamıştı,
çünkü metin ya oyun görünümünün içinde `draw_string` ile çiziliyor ya da
çalışma anında veriden birleştiriliyor.

### Sınıf A — şablon çevrildi, ARGÜMAN çevrilmedi

| ekran | görünen | olması gereken |
|---|---|---|
| Baccarat | `BET: OYUNCU` | `BET: PLAYER` |
| King | `EL ALMAZ · PENALTY YOU:0` | `NO TRICKS · …` |

`tr("BAHİS: %s") % names[_pick]` — şablon `tr()`den geçiyor, içine konan değer
geçmiyor. Deponun kendi künyesinin 3. sızıntı sınıfı.

### Sınıf B — rozetin ALT YAZISI hiç çevrilmiyordu

`battle_art.gd` rozet BAŞLIĞINI `TranslationServer.translate()`ten geçiriyor
ama ALT YAZIYI ham basıyordu. Sonuç: rozetin üstü "ENEMY", altı "niyet".
Beş oyunda birden: GoktasiSeferi · GolgeHirsizi · IndiesLies · Pirates ·
RogueAdv. Ayrıca `NÖBETÇİ` ve `DÜŞMAN` sözlükte hiç yoktu.

`IndiesLies` ayrıca **biçimlendirip sonra çevirmeye** çalışıyordu:
`translate("DÜŞMAN 1")` — anahtar `"DÜŞMAN %d"`, biçimlenmiş hâli sözlükte yok.

### Sınıf C — `extra_stat()` ham Türkçe anahtar:değer döndürüyordu

| ekran | görünen | olması gereken |
|---|---|---|
| CanavarArenasi | `konum:ATK` | `stance:ATK` |
| DiyarBuyuculeri | `arazi:bos` | `land:none` |
| EnerjiUstalari | `enerji:hazir` | `energy:ready` |

### Sınıf D — kart satırı etiketleri

`Pirates` `2 mermi` → `2 ammo` · `IndiesLies` `TÜM 4` → `ALL 4` ·
`CantaZindani` `🗡 yok` → `🗡 none`

### Yerleşim — TEN PHASES'te yazı kartların ÜSTÜNE biniyordu

Durum yazısı y=452'de, stok ve atık kartları y=440–549 bandında. Cümlenin son
kelimesi 10♦ kartının üstünde okunmaz hâldeydi. Yazı 348'e alındı (rakip eli
258'de bitiyor, kartlar 440'ta başlıyor — ikisinin ortasındaki boşluk).

**Eklenen çeviri:** 21 anahtar × 4 dil. Hepsi yeniden çizdirilip gözle
doğrulandı.

---

# İKİNCİ GÖRSEL TUR — ALMANCA CİHAZ (2026-09-24)

Emülatör Almancaya alındı ve sekiz oyun yeniden açıldı. Almanca seçilmesinin
sebebi rastgele değil: en uzun karşılıklar ve `ß` bu dilde çıkıyor. Türkçe
geliştirme cihazında görünmeyen kusurların çoğu burada göründü.

## 65 · `ß` TÜMÜ-BÜYÜK YAZI TİPİNDE OKUNMUYOR — üç oyunun AÇILIŞ EKRANINDA

bibo-bash'in alt başlığı ekranda **`SÜRES CHAOS IN BLIP CITY`** diye okunuyordu.
CSV doğruydu: `süßes Chaos`. Eksik anahtar yok, biçim belirteci tutuyor,
`i18n.py` temiz, `anahtar.py` temiz. Hiçbir metin aracı bunu göremez çünkü
**kusur dizede değil GLİFTE**.

Bangers tümü-büyük bir afiş yazı tipi: küçük harfleri de BÜYÜK çiziyor. `ß`nin
o yuvada büyük karşılığı olmadığı için el yazısı biçimi kalıyor ve büyük
harflerin arasında `R` ya da `B` diye okunuyor.

**İlk varsayımım yanlıştı ve ölçüm çürüttü.** "Küçük çiziliyor, cüce kalıyor"
diye düşünüp glif yüksekliklerini ölçtüm:

| glif | sınır kutusu yüksekliği |
|---|---|
| `X` | 739 birim |
| `ß` | 752 birim |

`ß` büyük harften **daha uzun**. Sorun boyut değil biçim — yani ölçülebilir bir
eşik kurulamaz. Kural açık yazıldı: tümü-büyük yazı tipi kullanan oyunda
Almanca metin `ß` içermez, `ss` yazılır (Duden, `ß` bulunmadığında bunu kabul
eder).

`ẞ` (U+1E9E, büyük eszett) seçenek değil: Bangers'ta var ama LilitaOne ve
TitanOne'da YOK. Yazı tipine bağlı bir çözüm, yazı tipi değişince kırılır.

Düzeltilen: bibo-bash, bibo-dash, bibo-tumble — 36 hücre.
**bibo-market'e dokunulmadı**: onun yüzü Baloo 2, gerçek küçük harfi var ve
`ß` doğru çiziliyor. Aynı depoda iki farklı doğru: kural yazı tipine bağlı.

Denetim: `release_gate.denetim_yazitipi_kapsami` — hangi oyunun tümü-büyük
olduğunu LİSTEDEN değil, yazı tipini açıp `x/X` glif yüksekliği oranından
buluyor (Bangers 1.00, TitanOne 0.82, Baloo 2 0.77, Sora 0.74).

## 66 · LilitaOne'da Türkçe `Ğ ğ İ Ş ş` HİÇ YOK, TitanOne'da `İ` yok

Aynı denetimin ikinci yarısı: her oyunun metinlerinde geçen her harf, o oyunun
yazı tipinde var mı? LilitaOne'da beş Türkçe harf, TitanOne'da `İ` eksik.
Eksik glif çökmez — motor yedek yazı tipinden alır ve kelimenin ortasındaki
tek harf başka bir yüzden gelir.

Bu iki yazı tipi zaten hiçbir yerden çağrılmıyordu (bkz. 67), silindi.

## 67 · BEŞ YAZI TİPİ PAKETE GİRİYOR AMA HİÇBİR YERDEN ÇAĞRILMIYOR — üstelik künyede sayılıyor

| oyun | kullanılmayan | durum |
|---|---|---|
| bibo-dash | lilitaone, titanone | 108 KB ölü |
| bibo-tumble | lilitaone | 40 KB ölü |
| bibo-market | bangers | 104 KB ölü |
| bibo-bash | luckiestguy | **klasör BOŞ — hiç dosya yok** |

Künye listesi `assets/fonts/` klasörlerini TARAYARAK üretiliyor. Bir önceki
düzeltme "elle yazılan liste bayatlamıştı" diye diskten okumaya geçmişti —
eksik sayma sorununu çözdü ama FAZLA sayma sorununu yarattı. bibo-bash künyede
"Luckiestguy"a teşekkür ediyordu; öyle bir dosya hiç yoktu.

Ölü klasörler silindi; disk artık kullanılanla aynı, tarama doğru.

## 68 · DÖRT OYUNUN SÖZLÜĞÜNDE BİRBİRİNİN METİNLERİ VARDI — 1045 satır, birbirinden sapmış

bibo-market'in `ui.csv`sinde `BSH_SUB` vardı — bibo-bash'in alt başlığı:

```
market : "süßes Chaos in Blip City — 80 Missionen, 4 Bezirke"     ← ESKİ
bash   : "süßes Chaos in Blip City — 1600 Missionen, 8 Bezirke"   ← GÜNCEL
```

Market bu satırı hiç okumuyor, yani ekranda bir kusur yok. Tehlike bakımda:
dört kopyadan biri güncellenince diğer üçü eskide kalıyor ve **doğru
görünüyorlar**. `anahtar.py` buna "0 eksik anahtar" der — eksik yok, FAZLA var.

| oyun | önce | sonra | silinen |
|---|---|---|---|
| bibo-bash | 437 | 254 | 183 |
| bibo-dash | 449 | 123 | 326 |
| bibo-market | 700 | 454 | 246 |
| bibo-tumble | 778 | 488 | 290 |

**Silme ölçütü kanıta bağlandı**: anahtar KENDİ oyununun hiçbir dosyasında
geçmiyor AMA başka bir bibo oyununda birebir geçiyorsa, o satır oraya ait
değil. Hiçbirinde geçmeyen 15-16 satıra DOKUNULMADI — onlar kodda `%d` ile
kurulan dizeler olabilir (ör. `"YUMRUK USTASI +%25 güç"`), silinirse çeviri
kaybolurdu. Silinen 1045 satırın hiçbirinin kendi oyununda iskelet eşleşmesi
olmadığı ayrıca doğrulandı.

Denetim: `release_gate.denetim_yabanci_ceviri`.

## 69 · night-hunt: Almanca `NACHLADEN` 22 puntodan **13 puntoya** düşüyordu

Sağ alttaki üç dokunma düğmesi 96 px daire. Bir önceki düzeltme metin sığmayınca
düğmeyi büyütmek yerine PUNTOYU küçültüyordu. Ölçüldü:

| dil | etiket | punto |
|---|---|---|
| tr | ŞARJ | 22 |
| en | RELOAD / WEAPON | 21 / 19 |
| es | RECARGAR | 16 |
| fr | RECHARGER | 14 |
| **de** | **NACHLADEN** | **13** |

Sütunda üç düğme var; Almancada ortadakinin yazısı diğer ikisinin yarısı
kadar. Sığıyor ama bakımsız duruyor.

Asıl kısıt "kutu 96 px olmalı" değil, "kutu ekran dışına taşmamalı"ydı. Kutu
sağ kenara çapalı olduğu için **sola** büyüyebilir. Genişlik artık o dildeki
en uzun etiketten hesaplanıp üçüne birden veriliyor: punto sabit 22, üç düğme
aynı boyda. Türkçede üçü de daire, Almancada üçü de hap.

`tests/dokunma_dugme_tasma.gd` üç yeni ölçüt aldı: (a) sütundaki düğmeler eşit
genişlikte mi, (b) punto hiç küçüldü mü, (c) sağ kenar aşılıyor mu.

**Testin kendisinde de bir kusur vardı:** şema düğmesini GENİŞLİKTEN tanıyordu
("120 px'lik tek düğme odur"). Sütun genişliği artık dile göre değiştiği için
Almancada üç düğmeyi birden şema düğmesi sanıp metinlerini `"OTO"` yapıyor,
sonraki dillerde gerçek etiketleri değil `"OTO"`yu ölçüyordu — sessizce boşa
geçen bir test. Kimlikten tanımaya geçildi.

## 70 · Ölçüm aracı: `run_tests.py --only <eşleşmeyen>` → **"0/0 geçti → PASS"**

`--only dokunma_dugme_tasma` yazdım, koşucu PASS dedi. Süzgeç PROJE adında
arıyor, test adında değil; hiçbir proje eşleşmedi, sıfır test sıfır hata verdi,
sonuç yeşil. Arkasında hiçbir şey olmayan bir kapı.

Artık `total == 0` açıkça FAIL ve süzgecin ne aradığını söylüyor.

## 71 · okey menüsü: KURALLAR düğmesi kilit satırının ÜSTÜNE biniyordu

Kilit satırı (`_alt_yazi`) kutusu `y + 24`, yani TEK SATIRLIK kuruluyordu.
Türkçe tek satıra sığıyor; Almanca *"12 Regelsätze gesperrt — Gewinne in der
Gruppe GRUNDLAGEN eine Runde in 2 Varianten"* İKİ satır oluyor ve `Label`
varsayılan olarak kırpmadığı için kutusunun dışına çiziliyordu.

Yükseklik `get_combined_minimum_size()` ile sorulamaz — sarma genişliği
yerleşimde belli oluyor, biz kurarken ölçmek zorundayız.
`Font.get_multiline_string_size()` tam bunun için var.

İkinci kat aynı kusur: KURALLAR düğmesi 46 px isteniyor ama `UiKit` dokunma
tabanına (88) büyütüp yukarı kaydırıyor; `y += 52` yetmiyordu.

## 72 · okey seçicileri: her satırın okları BİR SONRAKİ satıra 22 px biniyordu

`_picker` satırın iki ucuna 56×54 "ghost" düğme koyuyor. `UiKit` ikisini de
88×88'e büyütüyor; satır adımı 66 px. Altı satır boyunca birbirine yapışmış
koyu oval bir zincir çıkıyordu — düğme gibi değil, çizim hatası gibi.

Satır artık dokunma tabanı boyunda (88) kuruluyor ve `‹ değer ›` üçlüsü tek bir
**hapın** içinde. `UiKit`in "ghost" biçemi de burada yanlıştı: adı hayalet ama
dolu gövde çiziyor, satırın en dikkat çeken ögesi DEĞER değil OKLAR oluyordu.
Ok düğmeleri saydam yapıldı, dokunma alanı 88 kaldı.

## 73 · okey: menü uzun, kesim sert — "devamı var" işareti yoktu

Kaydırma penceresinin alt kenarı satırın ortasından geçiyor, yarım harfler
kalıyordu. Kesim doğal ama sert kesim "çizim bozuldu" diye okunuyor. Alt
kenara karta doğru koyulaşan bir geçiş kondu.

**Burada bir varsayımım daha çürüdü.** "İçerik `gereken - alt_pay` yazıyor,
demek ki son satırlara hiç ulaşılamıyor" diye düşündüm ve ölçtüm
(`tests/menu_erisilebilir.gd`, 1280×520): kaydırma içindeki en alttaki öğe
914 px'de bitiyor, içerik boyu 940 px. **Erişilmezlik yoktu** — çıkarılan
`alt_pay`, `y`ye dahil olan ama artık alt şeritte duran birincil düğmelerin
boyu. Değişiklik geri alındı; test kaldı (kasten 0.6 ile bozulunca 350 px'lik
erişilmez bölgeyi doğru bildiriyor).

## 74 · okey `assets/fonts/ui.ttf` ARIYORDU — öyle bir dosya hiç yoktu

```gdscript
var fp := "res://assets/fonts/ui.ttf"
if ResourceLoader.exists(fp):
    _font = load(fp)
```

Klasör boştu. Koruma yüzünden hata yok, oyun sessizce Godot'un varsayılan
yazı tipiyle çalışıyordu — **sessiz yol kusurunun dört biçiminden dördüncüsü**.
Üstelik künye paneli "— YAZI TİPİ — SIL Open Font License" diyordu: var olmayan
bir esere teşekkür.

night-hunt'ta ise yazı tipi hiç yoktu; `hud.gd` doğrudan
`ThemeDB.fallback_font` kullanıyordu.

Sekiz oyunun altısında markalı bir yüz var (Bangers, Baloo 2, Sora, Space
Grotesk); bu ikisi varsayılanla çıkıyordu.

| oyun | yeni yüz | gerekçe |
|---|---|---|
| okey-classic | **Bitter** 600 | Dilim tırnaklı. Okey bir kahve oyunu; taşların RAKAMLARI ekranın en çok okunan ögesi ve tırnaklı rakamlar hem basılı kutu oyunu hissi veriyor hem 6/8/9'u ayırıyor. |
| night-hunt | **Oswald** 500 | Sıkışık, gergin, teknik — gece avı için. |

İkisi de OFL, Türkçe kapsamı tam (glif taraması ile doğrulandı).

## 75 · DEĞİŞKEN YAZI TİPİ TUZAĞI: Bitter'ın öntanımlı örneği **Thin (100)**

Değişken yazı tipini `load()` ile alıp kullanmak, onu ÖNTANIMLI örneğiyle
kullanmak demek. Depodaki dört değişken yüzün öntanımlıları:

| yazı tipi | eksen | öntanımlı | kullanan |
|---|---|---|---|
| Bitter | 100–900 | **100 Thin** | okey (yeni) |
| Space Grotesk | 300–700 | **300 Light** | aurora, card-royale |
| Sora | 100–800 | 400 Regular | aurora, card-royale |
| Baloo 2 | 400–800 | 400 Regular | bibo-market |
| Oswald | 200–700 | 400 Regular | night-hunt (yeni) |

Bitter doğrudan yüklenseydi oyun saç teli inceliğinde yazıyla açılırdı.
`bitter_600.tres` bir `FontVariation`; ağırlığı 600'e sabitliyor.

**Space Grotesk aurora ve card-royale'de sabitlenmeden yükleniyor, yani her
yerde Light çiziliyor.** Bu bilerek mi yapıldı, gözden mi kaçtı — cihazda
bakılacak (açık madde).

## 76 · `UiKit.TOUCH_MIN` büyütmesi yeni menülerde hizayı bozuyordu

`_style_btn`, istenen boyu 88 px'in altındaysa düğmeyi büyütüyor **ve büyütme
kadar yukarı/sola kaydırıyor**. Yeni yazdığım dört menüde ikincil düğmelere
58–64 px istenmişti; ekranda 88 oluyor ve 12–15 px kayıyorlardı. tumble'da
ikincil haplar OYNA'nın altından taşıyordu (cihazda görüldü).

Dördünde de hesap baştan `UiKit.TOUCH_MIN` ile yapılıyor.

## Ölçümün çürüttüğü dört izlenim

Bu turda gözle "kusur" dediğim dört şey ölçünce kusur çıkmadı. Kayda geçiyorum
çünkü düzeltseydim çalışan şeyleri bozacaktım.

| izlenim | ölçüm | sonuç |
|---|---|---|
| okey menüsünün gri etiketleri kontrastsız | SPIEL 7.15 · kilit satırı 4.72 · GRUNDLAGEN 11.26 | hepsi WCAG üstü |
| night-hunt'ın yuvarlak düğmeleri sağ kenardan kesiliyor | daire sağ kenarı 2182, ekran 2220 | 38 px pay var, kesilmiyor |
| okey menüsünün son satırlarına kaydırarak ulaşılamıyor | içerik 940, en alt öğe 914 | ulaşılıyor |
| Bangers'ta `ß` cüce kalıyor | ß 752, X 739 | `ß` daha UZUN; sorun boyut değil biçim |

---

# MAĞAZA UYUMU TARAMASI (2026-09-24)

Bu bölümdeki altı bulgu bir iş akışı taramasından çıktı. **İş akışı oturum
limitine takıldı: 14 ajandan 13'ü öldü, yalnız mağaza-uyumu tarayıcısı bitti ve
hiçbir doğrulayıcı koşamadı.** Yani "0 onaylandı" sonucu "hepsi çürütüldü"
demek DEĞİL, "hiçbiri doğrulanmadı" demek. Altısını da elle ölçtüm; altısı da
gerçek çıktı.

## 77 · SEKİZ OYUN DA `targetSdk 35` — Play 31 Ağustos 2026'dan beri 36 istiyor

Kaynaktan doğrulandı (developer.android.com/google/play/requirements/target-sdk):

> Yeni uygulamalar ve güncellemeler (telefon/tablet/katlanabilir):
> **Android 16 — API 36** veya üstü.

Bugün 24 Eylül 2026. Sekiz oyunun sekizi de 35 hedefliyordu; **hiçbiri
yüklenemezdi.** Play Console'dan 1 Kasım 2026'ya kadar süre uzatımı istenebilir
ama bu bir erteleme, çözüm değil.

Yapılanlar:
  · `platforms;android-36` ve `build-tools;36.0.0` kuruldu
  · sekiz `config.gradle`: `compileSdk`/`targetSdk` 35→36, `buildTools` 36.0.0
  · sekiz `export_presets.cfg`: iki ön ayarda da `target_sdk="36"`, `min_sdk="24"`
  · **hata ayıklama ön ayarı `use_gradle_build=true` yapıldı.** Sebep önemli:
    o ön ayar önceden HAZIR ŞABLON kullanıyordu ve hazır şablonun hedefi 35'te
    çakılı. Yani emülatörde denediğim her şey 35 hedefliydi; yayına giden
    sürümün davranışını hiç görmüyordum. Godot bunu açıkça söylüyor:
    *"En Küçük SDK yalnızca Gradle Derlemesi etkinleştirildiğinde geçersiz
    kılınabilir."*
  · Doğrulama artık dosyadan değil ÇIKTIDAN: `aapt2 dump badging` →
    `targetSdkVersion:'36'`
  · Android 16 (API 36) emülatör imajı kuruldu ve yeni bir AVD açıldı —
    önceki emülatör Android 13'tü, yani API 36 davranış değişiklikleri
    (zorunlu kenardan-kenara çizim gibi) orada hiç görünmezdi.

Godot 4.6.2 bu hedefi "test edilmemiş" diye uyarıyor; bu yüzden sekiz oyun da
gerçek API 36 cihazında yeniden açıldı.

## 78 · bibo-dash'in YÜKLENEBİLİR TEK BİR EKRAN GÖRÜNTÜSÜ YOKTU

Play telefon ekran görüntüsünde uzun kenarın kısa kenarın iki katını aşmasına
izin vermiyor (16:9 – 9:16 aralığı). Emülatör 1080×2220 → 2.06:1.

| oyun | kare | geçerli | sonuç |
|---|---|---|---|
| **bibo-dash** | 5 | **0** | yayımlanamaz (en az 2 gerekli) |
| **bibo-bash** | 4 | **1** | yayımlanamaz |
| aurora-2048 | 11 | 10 | 1 kare reddedilir |
| bibo-market | 4 | 3 | 1 kare reddedilir |
| bibo-tumble | 5 | 4 | 1 kare reddedilir |
| card-royale · night-hunt · okey-classic | — | hepsi | temiz |

Reddedilen karelerin hepsi "device" önekli, yani emülatörden alınmış. Gerçek
bir telefon oranı (20:9) ama Play'in ekran görüntüsü kuralı onu kapsamıyor.

## 79 · aurora-2048'in öne çıkan görselinde ALFA KANALI vardı

Play öne çıkan görselde (1024×500) saydamlık kabul etmiyor. Saydam pikseller
aurora'nın kendi koyu zeminine (#080A18) düzleştirildi; beyaza düzleştirmek
oyunun kimliğini bozardı.

## 80 · GİZLİLİK METNİ YANLIŞ BEYANA DÖNMÜŞTÜ — hem de bu oturumda, benim yüzümden

Metin şöyle diyordu:

> Android paketleri **hiçbir izin talep etmez** (kamera, konum, rehber,
> depolama dahil).

Bu cümle 12 Ağustos'ta doğruydu. Dokunsal geri bildirim için sekiz oyunun
ikişer Android ön ayarına `permissions/vibrate=true` eklendi ve metin
güncellenmedi. Yani yayın öncesi tarama sırasında **ben** yanlış bir hukuki
beyan ürettim.

Ders kayda geçti: izin eklemek tek başına bir kod değişikliği değil, bir BEYAN
değişikliğidir. Metin düzeltildi (TR ve EN): tek izin `VIBRATE`, Android'in
"normal" izin sınıfında, kullanıcıya sorulmaz, hiçbir veriye erişmez,
ayarlardan kapatılabilir.

## 81 · okey-classic telefonda "Okey", mağazada "Okey Classic" görünüyordu

Diğer yedi oyunda uygulama adı ile mağaza başlığı birebir aynı; bu bir tercih
değil sapmaydı. `config/name` "Okey Classic" yapıldı.

## Bu turda eklenen kapı denetimleri

| denetim | ne yakalar |
|---|---|
| `denetim_yazitipi_kapsami` | metindeki harf yazı tipinde yok · tümü-büyük yüzde `ß` |
| `denetim_yabanci_ceviri` | bir oyunun sözlüğünde başka oyunun metni |
| `denetim_yazitipi_kaydi` | pakete giren yazı tipi lisans kaydında yok / kayıtta olup diskte yok / `OFL.txt` eksik |
| `denetim_magaza_gorselleri` | en-boy > 2:1 · kenar 320–3840 dışı · geçerli kare < 2 · öne çıkan görselde alfa · yanlış ölçü |
| `denetim_uygulama_adi` | telefondaki ad ≠ mağaza başlığı |

Beşi de kasten bozulup ateşlediği görülerek doğrulandı; "denetim yazdım, temiz
dedi" yeterli değil — temiz diyen denetimin yanlış bakıyor olma ihtimali bu
depoda defalarca gerçekleşti (bkz. §63, §70).

## 82 · ANDROID 15+ CİHAZDA HER EMOJİ GÖRÜNMEZ OLUYOR — sekiz oyunda birden

Android 16 (API 36) emülatöründe bibo-dash'in menüsünde şunu gördüm:

```
beklenen : RECORD 0  ·  🍩 0
ekranda  : RECORD 0  ·     0
```

okey'de kilit satırının başındaki 🔒 tamamen yoktu. Android 13 emülatöründe
ikisi de çiziliyordu.

Cihazda `/system/fonts/NotoColorEmoji.ttf` **duruyor** — dosya eksik değil.
Android 15'ten beri Noto Color Emoji COLRv1 biçiminde ve Godot 4.6.2'nin
FreeType yapılandırması o biçimi çizemiyor. Sistem yedeğine düşen her emoji
SESSİZCE kayboluyor: hata yok, uyarı yok, yalnız boşluk. **Sessiz yol kusuru
sınıfının beşinci biçimi**: bu kez yol motorun içinde.

Etkilenenlerin bir kısmı süs değil, ANLAM taşıyor:

| oyun | simge | kaybedilen |
|---|---|---|
| night-hunt | 🌐 | dil düğmesi — boş bir düğme kalıyor |
| okey-classic | 😄 😅 🔥 🤔 👏 | emoji çubuğu — beş boş düğme |
| okey-classic | 🔒 🎁 | kilit ve günlük bonus işaretleri |
| bibo-dash | 🍩 | madeni para sayacı |
| bibo-market | 🪙 💎 🧱 🌱 | kaynak göstergeleri |
| card-royale | ⚔ 🛡 🗡 🔫 💧 | kart rozetleri |

**ÇÖZÜM — SİSTEME GÜVENME, TAŞI.** Dört OFL yazı tipinden yalnız gerçekten
kullanılan **56 simge** alınıp tek dosyada birleştirildi ve her oyunun kendi
yazı tiplerine YEDEK olarak bağlandı:

| kaynak | alınan |
|---|---|
| Noto Emoji (statik wght 400) | 46 emoji |
| Noto Sans Math | `─` `→` `✓` `⌐` |
| Noto Sans Symbols 2 | `✕` `★` `◆` `◇` `▸` |
| Noto Sans Symbols (statik) | `ⓘ` |

865 KB → **22,6 KB**. Tek renk oluşu bu oyunların düz renkli arayüzlerine
renkli emojiden daha çok yakışıyor; ve artık her Android sürümünde, her
üreticide aynı çiziliyor.

### Bu işte çıkan üç ayrı tuzak

**1. `.import` içinden yedek bağlanamıyor.** `fallbacks=[uid://…]` yazıp
yeniden içe aktardım; `FontFile.fallbacks` boş geldi. Çalışan yol kaynağı
yükleyip özelliği koddan atamak.

**2. Bağladım, hemen silindi.** Atamadan sonra `fallbacks.size() == 1`
ölçülüyordu ama fonksiyon dönünce yerel değişken kapsam dışı kalıyor,
`Resource` sayacı sıfırlanıyor, kaynak ÖNBELLEKTEN DÜŞÜYOR ve bir sonraki
`load()` temiz bir örnek veriyordu. Çözüm: `static var _tutulan` ile
kaynakları canlı tutmak. Hata çıkmıyordu — iş yapılıp anında geri alınıyordu.

**3. Testin ilk sürümü hiçbir şey ölçmüyordu.** Yalnız `ui.csv` ve `loc.gd`
tarıyordu; aurora ve night-hunt "0 simge" deyip GEÇTİ — oysa night-hunt'ın
dil düğmesi 🌐, aurora'nın görev zinciri → kullanıyor ve ikisi de sözlükte
değil, doğrudan kodda. Test tüm `scripts/` ve `addons/` ağacını tarayacak
şekilde yeniden yazıldı; o zaman 5 simge daha eksik çıktı (★ ◆ ◇ ▸ ⓘ ⌐).

Test ayrıca **sistem yedeğini kapatıyor** (`allow_system_fallback = false`).
Açık bırakılsaydı macOS'un emoji yazı tipi devreye girer ve test burada her
zaman geçer, cihazda her zaman bozuk kalırdı.

## 83 · Kapı denetimi kendi eklediğim yazı tipini "eksik" sandı

`denetim_yazitipi_kapsami`, `UmutySymbols.ttf`i birincil yüz sanıp "0 1 2 3
A B C… yok" diye oyun başına ~100 sahte hata üretti. Doğru: o bir YEDEK,
tasarımı gereği yalnız simge taşır. Muafiyet elle listelenmedi —
`simge_yedegi.gd`nin kendi `YOL` sabitinden okunuyor; yol değişirse denetim
kendiliğinden uyar.

## 84 · `panel_yerlesim.gd` yeni menülerde "her düğme taşıyor" dedi

Test en geniş `Panel`i "menü kartı" sayıp bütün düğmelerin onun içinde
kalmasını istiyordu. Dört bibo oyununun menüsü artık kartsız (sahne / vitrin /
yayın / afiş) ve test market'te TABELA LEVHASINI kart sanıyordu. Yanlış olan
düzen değil, testin varsayımıydı — okey'deki `menu_dikey.gd` ile aynı sınıf.

Kart denetimi artık yalnız `menu_layout == "kart"` iken koşuyor; EKRAN taşması
denetimi her düzende koşmaya devam ediyor. Kartsız düzende en az iki düğme
ölçülmüş olması şart — yoksa test sessizce boşa geçerdi.

## Android 16 (API 36) uyumu — sekiz oyunun sekizi de açılıyor

Yeni bir AVD kuruldu (Android 16, 1080×1920, 420 dpi) ve sekiz oyun temiz
kurulumla açıldı: **sekizi de ön plana geliyor, hiçbirinde çökme ya da ANR
yok.** `logcat` temiz.

İki harness tuzağı da kayda geçsin:
  · `monkey` bu imajda `-5` ile ölüyor; başlatma `am start` + `cmd package
    resolve-activity` ile yapılmalı (etkinlik adı `GodotAppLauncher`,
    `GodotApp` değil ve dışa aktarılmamış).
  · İlk açılışta sistemin "Viewing full screen" onayı oyunun üstüne biniyor;
    kare almadan önce kapatılmalı, yoksa her ekran görüntüsü o pencereyi
    gösterir.

## 85 · VERİ DOSYASINDAKİ METİN ÇEVİRİ HATTININ DIŞINDA KALIYOR — üç oyunda

Cihazda (Android 16, İngilizce arayüz) bibo-bash'in kostüm paneli — ana menüden
**iki dokunuş ötede** — baştan sona Türkçeydi:

```
MAT KIZIL          DOKUN → KUŞAN
PARLAK KIZIL       KİLİT: 250 STİL P.
```

Perk sütunu daha da kötüydü: `BALANCED` (sözlükte olan) ile `HIZ`, `KOMBO`,
`MENZİL` (olmayan) **yan yana** duruyordu. Yalnız başlık ve KAPAT düğmesi
İngilizceydi.

Aynı sınıf bibo-dash'te de: 24 karakterin **20'sinin** yeteneği çevrilmemişti
(kadro 6'dan 24'e çıkarken yeni 18'i sözlüğe hiç girmemiş), ve 24 binek adı ile
6 etki adı `tr()`den **hiç geçmiyordu** — bir binek kuşanınca ekranda
"Şimşek Kaykay — MIKNATIS!" yazıyordu.

**NEDEN HİÇBİR ARAÇ GÖRMEDİ:** `anahtar.py` koddaki `tr("düz dize")`
çağrılarını tarar, `i18n.py` sözlükleri karşılaştırır. Buradaki dizeler kodda
değil `data/content/*.json` içinde ve `tr()`ye DEĞİŞKEN olarak geliyor. İki
araç da doğru çalışıyordu ve ikisi de kör noktadaydı.

Düzeltilen: bibo-bash 110 satır (104 kostüm adı + 6 perk + 3 durum),
bibo-dash 50 satır (20 yetenek + 24 binek + 6 etki). Kostüm adları bileşik
olduğu için (4 yüzey × 24 renk) 36 kelimenin çevirisinden üretildi; İspanyolca
ve Fransızcada sıfat SONRA geliyor ve bu da hesaba katıldı.

Yeni denetim `denetim_veri_cevirisi` bu sınıfı tarıyor: Türkçeye özgü harf
içerip sözlükte olmayan veri dizelerini sayıyor. Sonuç kapıyı durdurmuyor
(bazı dizeler bilerek çevrilmez — "Sabırlı Nedim" bir özel ad), ama artık
görünür:

| oyun | Türkçe görünüp sözlükte olmayan veri dizesi |
|---|---|
| bibo-bash | 2648 (çoğu arena/görev adı — ekranda görünmüyor, ölü veri) |
| bibo-market | 96 (**hikâye bölüm başlıkları — ekranda GÖRÜNÜYOR**) |
| card-royale | 90 (kart arkası adları) |
| bibo-dash | 43 (engel/güç adları) |
| okey-classic | 28 (bot adları — özel ad) |
| night-hunt | 8 (yalnız yorum satırlarında) |

**AÇIK KALAN:** bibo-market'in 160 hikâye bölümü. `show_story()` her oyun
gününde bir bölüm açıyor ve panel `tr("MKT_CHAPTER") % [n, tr(başlık)]`
basıyor — yani ilk günden itibaren her dilde Türkçe başlık görünüyor. 160
başlık + ~480 diyalog satırı = ~640 dize. Ölçüldü ve kayda geçti; çevirisi
ayrı bir iş.

## 86 · bibo-market HUD'unda görev satırı plakadan kesiliyordu

"Merge 8 items 0%" satırının ortasından panel kenarı geçiyordu. `HudBackdrop`
plakayı `l.size` ile boyutluyor; kaba konmamış bir `Label`in `size`ı yerleşim
oturana kadar küçük kalabiliyor. Ölçü artık `size` ile
`get_combined_minimum_size()`in büyüğü. Aynı kusur üç oyunun tekil `attach()`
yolunda da vardı, üçü de düzeltildi.

## 87 · aurora panel düğmeleri 3 px dışarı taşıyordu — ve kurulum anında ölçmek ÇÖZMEDİ

`tests/panel_cakisma.gd`: KREDİLER ve KAPAT düğmelerinin altı 919, panel dibi
916. İstenen boy 60, çizilen 73.

İlk düzeltmem kurulum anında gerçek boyu ölçüp konumu geri çekmekti. **İşe
yaramadı ve sebebi öğreticiydi:** `add_child` anında en küçük boy **31**
görünüyor; 73'e ancak yerleşim oturduktan sonra çıkıyor. Yani doğru an yok.

Çözüm hesaplamak değil, büyümenin YÖNÜNÜ değiştirmek:
`grow_vertical = GROW_DIRECTION_BEGIN`. Düğme büyürse yukarı büyür, alt kenarı
yerinde kalır. Ne zaman büyüdüğünü bilmek gerekmiyor.

## 88 · Kendi yazdığım mağaza aracı yanlış oyunun karesini kaydetti — ve "TAMAM" dedi

`magaza_kare.py` ilk koşumunda 13 karenin 13'ünü de "Play ölçütlerini geçti"
diye onayladı. Kareler geçerli ölçüdeydi. İçerikleri tamamen yanlıştı:
`bibo-dash/store/screenshots/01-menu.png` dosyasında **bibo-bash'in kostüm
paneli** vardı.

Sebep: araç uygulamayı `monkey` ile başlatıyordu ve `monkey` bu Android 16
imajında çıkış kodu -5 ile ölüyor. Hiçbir şey başlamıyor, `screencap` ekranda
ne varsa onu alıyor, ölçü denetimi de geçiyor.

Bu, bu oturumda gördüğüm en iyi "yeşil yalan" örneği: araç ölçtüğünü
söylediği şeyi ölçmüyordu ve sonucu onaylıyordu. İki güvence eklendi:
  1. Başlatma `am start` + `cmd package resolve-activity` ile (etkinlik adı
     `GodotAppLauncher`; sabit yazılan `GodotApp` dışa aktarılmamış).
  2. Kare almadan önce `mCurrentFocus` okunup **o paketin önde olduğu**
     doğrulanıyor; değilse kare alınmıyor ve hata sayılıyor.

Yanlış kareler silindi; silinmiş olan tek GEÇERLİ kare
(`bibo-bash/01-mission-clear.png`, 1280×720) git index'inden geri alındı.

## 89 · bibo-bash'in KOSTÜM PANELİ AÇILIYOR AMA KAPANMIYOR — oyuncu sıkışıyor

Cihazda (Android 16) KOSTÜMLER'e bastım, panel açıldı, KAPAT'a üç kez
dokundum — hiçbir şey olmadı. Geri tuşu da Godot varsayılanıyla **oyundan
çıkıyor**. Yani oyuncu panele girince çıkamıyor; tek yol uygulamayı öldürmek.
Çökme yok, hata yok, logcat temiz. Panel çizilip ölü duruyor.

**ÜÇ AYRI KUSUR ÜST ÜSTE BİNMİŞTİ** ve her biri tek başına paneli bozuyordu:

**1. Duraklamış ağaçta girdi yok.** bibo-bash `pause_on_menu: true` ile
açılıyor; menü açıkken kabuk `get_tree().paused = true` yapıyor. Kabuk kendi
düğümlerini `PROCESS_MODE_ALWAYS` ile kuruyor ama `main.gd`den açılan panel
varsayılanı devralıyor (PAUSABLE) → **105 düğmenin 105'i girdi almıyor.**
Aynısı bibo-market'in albüm panelinde de vardı.

**2. Açılış tween'i donuyor.** Panel `scale 0.88 → 1.0` ile açılıyor ama tween
de duraklamış ağaçta duruyor. Ölçüldü: `scale=(0.88, 0.88)`, hiç 1.0 olmuyor.
Sonuç iki katlı: panel küçük görünüyor VE her çocuğun dokunma alanı çizildiği
yerden **56 piksel** kayıyor. Kabuğun kendi `_pop_in`i bunu zaten biliyordu
(`tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)`), `main.gd` bilmiyordu.

**3. 104 kostüm 700 piksellik panele sığmıyor.** Yorum "4 sütun kompakt ızgara
(12 kostüm 720p'ye sığar)" diyordu ve o gün doğruydu. Katalog 12'den 104'e
çıkınca ızgara 26 satır oldu; son satırın y'si 70 + 25×172 = **4370**. `Panel`
varsayılan olarak KIRPMAZ, yani kartlar ekranın her yerine taşıyordu ve
104 kostümün 88'i hiç görünmüyordu. Bu, dash'te kadro 6'dan 24'e çıkınca
yaşananın aynısı: içerik büyüdü, kap büyümedi.

Çözüm: `ScrollContainer` + sabit alt şeritte KAPAT + panel ölçüsü ekrandan
türetiliyor (`min(1010, vw-88) × min(700, vh-88)` — eskiden sabit 1010×700'dü
ve 720 yüksekliğinde tasarım alanında üstten alttan yalnız 10'ar piksel boşluk
bırakıyordu; cihazda çerçeve y=15'ten y=1064'e dayanıyordu).

Yeni test `menu_panel_isler.gd` (bash + market): menü ağacı gerçekten
duraklatıyor mu, panel `PROCESS_MODE_ALWAYS` mı, ve **her düğme
`can_process()` diyor mu**. Sonuncusu şart: `process_mode` alanına tek başına
bakmak yetmez, araya PAUSABLE bir düğüm girerse yine ölür. Karşı sınamayla
doğrulandı — düzeltme kaldırılınca test "105/105 düğme işlemiyor" diyor.

## 90 · bibo-market'in 160 bölümlük hikâyesi her dilde TÜRKÇE görünüyordu

`show_story()` her oyun gününde bir bölüm açıyor — yani oyuncu **ilk günden**
itibaren görüyor. Panel `tr("MKT_CHAPTER") % [n, tr(başlık)]` basıyor ve altına
üç diyalog satırı koyuyor, hepsi `tr()`den geçiyor. Ama hiçbiri sözlükte yoktu:
veri `data/content/hikaye.json` içinde ve `anahtar.py` koddaki düz dizeleri
tarıyor.

Ölçüldü: **160 bölüm başlığı + 419 tekil diyalog satırı.** Hepsi dört dile
çevrildi (~2300 çeviri). Karakter adları tutarlı karşılıklarla:
Dede Tohum → Grandpa Seed / Opa Samen / Abuelo Semilla / Papy Graine,
Nine → Granny / Oma / Abuela / Mamie, Muhtar → Headman / Ortsvorsteher /
Alcalde / Maire. Özel adlar (Bibo, Koko, Pixel, Su, Mayıs, Demir, Deniz)
olduğu gibi bırakıldı.

## 91 · Mağaza karesi aracı yanlış oyunun ekranını kaydetti — ve onayladı

`magaza_kare.py` ilk koşumda 13 karenin 13'ünü "Play ölçütlerini geçti" diye
onayladı. Ölçüleri geçerliydi; içerikleri yanlıştı —
`bibo-dash/store/screenshots/01-menu.png` dosyasında **bibo-bash'in kostüm
paneli** vardı. Sebep: uygulama `monkey` ile başlatılıyordu ve `monkey` bu
Android 16 imajında çıkış kodu -5 ile ölüyor; hiçbir şey başlamıyor,
`screencap` ekranda ne varsa onu alıyor.

İki güvence eklendi: başlatma `am start` + `cmd package resolve-activity` ile,
ve kare almadan önce `mCurrentFocus` okunup o paketin önde olduğu
doğrulanıyor. Ayrıca ilk açılışta sistemin "Viewing full screen" onayı
kapatılıyor.

**Sonuç:** bibo-dash 5 geçerli kare (1080×1920), bibo-bash 4 geçerli kare
(1920×1080), aurora/market/tumble'ın geçersiz "device" kareleri yenilendi.
İki oyun da artık Play'in "en az 2 geçerli görsel" şartını karşılıyor.

## 92 · MAĞAZA KARELERİNİN NEREDEYSE TAMAMI TÜRKÇEYDİ — varsayılan listeleme İngilizce

Sekiz oyunun mağaza karelerini yan yana koyunca çıktı:

| oyun | kare | Türkçe |
|---|---|---|
| card-royale | 8 | **8** ("KLASİK SOLITAIRE", "GERİ AL", "HAMLE", "KRUPİYE", "BAHİS") |
| aurora-2048 | 11 | **10** ("SKOR", "EN İYİ", "TEMA SEÇ", "GÜNLÜK TAMAMI!") |
| okey-classic | 4 | **4** |
| bibo-tumble | 5 | **4** ("VİNÇ BAHÇESİ", "ÇATI KLASİĞİ", "GÜMÜŞ MADALYA") |
| bibo-market | 4 | **3** ("GÜN 1 — MÜŞTERİ 0/5", "KOLEKSİYON ALBÜMÜ") |
| night-hunt | 4 | 0 (karanlık sahneler, metin yok) |

Play kareleri **dil başına** alır ama depoda hepsi tek klasördeydi; yani
İngilizce, Almanca, İspanyolca ve Fransızca listelemelerin hepsi Türkçe
arayüz gösterecekti.

**Ve karışıklığı ben derinleştirdim:** bugün İngilizce cihazda çektiğim
kareleri aynı klasöre koyunca tumble'da 1 İngilizce + 4 Türkçe, market'te
1 + 3, aurora'da 1 + 10 oldu. Tek dilli yanlış bir takımdan daha kötüsü
karışık bir takımdır.

Yapı `store/screenshots/<dil>/` oldu; mevcut Türkçe kareler `tr/` altına
taşındı (atılmadı — Türkçe listeleme için doğrular), İngilizce takım
`magaza_kare.py` tarifleriyle yeniden çekildi. `denetim_magaza_gorselleri`
artık her dil klasörünü ayrı denetliyor ve **`en/` eksikse kapıyı DURDURUYOR**
(varsayılan listeleme dili o); diğer diller bilgi seviyesinde.

## 93 · Kapı kendi yeni kodumu yakaladı — `autowrap_mode` sırası

night-hunt'ın ilk oturum rehberini yazarken `kap.size`ı `kap.autowrap_mode`dan
ÖNCE atamıştım. `denetim_autowrap_sirasi` bunu satır numarasıyla bildirdi:

> `touch_controls.gd:560 — kap.autowrap_mode .size'dan (satır 557) SONRA
> yazılıyor; kutu uzun çeviride büyür ve metin dışarı taşar`

Türkçede sığıyordu, Almanca "halten — die Waffe feuert von selbst" ile
taşardı. Denetimi yazan kişi de aynı tuzağa düşüyor — kapının değeri tam
olarak bu.

---

# İLK 30 SANİYE DENETİMİ (2026-09-24)

Kullanıcının istediği soru: *oyunu ilk açan kişi ne görüyor, ne yapması
gerektiğini nereden anlıyor, ilk ödülü kaç saniyede alıyor?*

Yöntem: temiz kurulum (`pm clear`), oyunu aç, **hiçbir şeye dokunmadan**
saniye saniye bak. Dokunmamak önemli — çünkü oyunu ilk açan kişi de ne
yapacağını bilmiyor.

## night-hunt — SIFIR ATIŞ, TAM ŞARJÖR, ÖLÜM (§74)

| an | ekran |
|---|---|
| 14. sn | şarjör 12/12, can YEŞİL tam |
| 21. sn | şarjör **12/12**, can TURUNCU %35 |
| 28. sn | "JAGD VORBEI" — dalga 1, puan 0 |

**Şarjörden tek mermi eksilmedi.** Sebep kusur değil tasarım: varsayılan şema
otomatik ateş ve otomatik ateş `nisan_var` şartına bağlı — silah, oyuncu SAĞ
yarıda parmak tutarken ateş ediyor. Bu doğru bir karar, yoksa oyun kendini
oynar.

Kusur olan şey: bunu söyleyen hiçbir şey yoktu. Üstelik denetimler ilk
dokunuşa kadar GİZLİ ve otomatik şemada ateş düğmesi de gizli — yani ilk
açılışta görünen tek denetim AUTO düğmesi. Oyuncu boş bir ekrana bakıp
ölüyordu.

Eklenen: iki bölgeyi adıyla gösteren ve KULLANILDIKÇA sönen ilk oturum
rehberi. Sol yarı kullanılınca sol yazı, sağ yarı kullanılınca sağ yazı
gidiyor; ikisi de kullanılınca kayda yazılıyor ve bir daha çıkmıyor. Süre
dolduğu için sinen rehber "öğrenildi" SAYILMIYOR — oyuncu bir dahaki
açılışta yine görüyor.

Cihazda doğrulandı (Android 16): "MOVE · JUMP / hold, drag up" ve
"AIM / hold — the gun fires itself".

## 94 · Mağaza tarifleri DİLE BAĞLI — Türkçe cihazda İngilizce tarif çöktü

bibo-dash'in İngilizce tarifi Türkçe cihazda çalışmadı: menü karesi alındı,
sonraki dört dokunuş boşa gitti ve uygulama ön plandan düştü
("ön planda değil, kare alınmadı" ×4).

Sebep basit ama kolay kaçırılıyor: ikincil hapların genişliği METİNDEN
ölçülüyor (menüyü öyle yazdım), dolayısıyla "CHARACTERS" ile "KARAKTERLER"
aynı yerde DEĞİL. Sabit piksel koordinatı yazan her tarif tek dilde geçerli.

İki sonuç:
  1. `magaza_kare.py`ye **dile özel tarif** desteği eklendi (`TARIFLER_DIL`).
  2. Kural: tarifler mümkün olduğunca DİLDEN BAĞIMSIZ ögelere dokunmalı —
     tam genişlikteki OYNA barı gibi. Türkçe dash tarifi yalnız onu kullanıyor
     ve üç kare de temiz çıktı.

Ayrıca kendi harness'ımda bir tuzak daha: **aynı anda iki cihaz işi
koşturulamaz.** okey'in 40. saniye karesinde bibo-dash'in sıçrama ekranı
çıktı, çünkü iki arka plan işi emülatörü paylaşıyordu. Cihaz işleri SIRAYLA
koşulmalı.

## İlk 30 saniye — aurora-2048, okey-classic, card-royale

| oyun | ilk görülen | ne yapacağı belli mi | 30 sn'de ne oluyor |
|---|---|---|---|
| aurora-2048 | tahta + skor + beş etiketli düğme + **"PARMAĞINI KAYDIR"** | evet, açık yazıyor | hiçbir şey — sıra tabanlı, baskı yok ✓ |
| okey-classic | menü + **"YENİ OYUN"** birincil düğmesi | evet, tek belirgin eylem | menü bekliyor ✓ |
| card-royale | 7 kategori, her birinde oyun sayısı | evet, liste kendini anlatıyor | liste bekliyor ✓ |

Üçünde de oyuncu ne yapacağını ekrandan okuyor ve hiçbiri oyuncuyu
cezalandırmıyor. night-hunt'ın aksine (§74) burada bir boşluk yok.

## İlk 30 saniye — kalan beş oyun

| oyun | ilk görülen | ne yapacağı belli mi |
|---|---|---|
| bibo-market | vitrin menüsü + tam genişlikte **OYNA** | evet ✓ |
| bibo-tumble | yayın menüsü + **OYNA** | evet ✓ |
| bibo-bash | afiş menüsü + sağ altta **OYNA** | evet ✓ |
| bibo-dash | koşu menüsü + dipte **OYNA** barı | evet ✓ |
| card-royale | 7 kategori, her birinde oyun sayısı | evet ✓ |

Yedi oyunun yedisinde ilk ekranda tek bir belirgin birincil eylem var ve
oyuncu cezalandırılmıyor. Boşluk yalnız night-hunt'taydı (§74) ve kapatıldı.

## 95 · card-royale'in kategori listesi uzun telefonda ekranı doldurmuyordu

1080×2400 bir cihazda yedi kategori döşemesi ekranın %72'sinde bitiyor ve
altında ~300 tasarım birimi koyu boş bant kalıyordu. Kaydırma alanı zaten
gerçek yüksekliği kullanıyordu (kod bunu daha önce çözmüş); kusur içerik
eksikliği değil, yerleşimin uzun ekranı KULLANMAMASI.

Döşeme boyu artık alandan türetiliyor: yedi tanesi alanı doldurana kadar
büyüyor, üst sınır 168 birim. 16:9'da hesap eski değeri (116) verdiği için
davranış korunuyor; 20:9'da dokunma hedefleri büyüyor ve bant kayboluyor.

## 96 · SOĞUK AÇILIŞ: üç ölçüm aracı da yanlış ölçtü, doğru cevap GÖZLE bulundu

"Oyuncu kaç saniyede oynayabiliyor?" sorusu için üç betik yazdım. **Üçü de
yanlış ölçtü** ve üçü de kendinden emin bir sayı verdi.

| deneme | sinyal | sonuç | neden yanlış |
|---|---|---|---|
| 1 | ilk KARE DEĞİŞİMİ | 4–8 sn | sıçrama ekranının KENDİSİ animasyonlu |
| 2 | dört KÖŞE farklı mı | tumble 40,9 sn · altı oyun "ölçülemedi" | o oyunların menüsünün de köşeleri koyu (yıldız alanı, koyu masa, dip taraması) |
| 3 | piksellerin %55'i sıçrama ZEMİN RENGİ mi | ilk kurulum 4,1 · ikinci 9,6 | ilkin ikinciden hızlı çıkması imkânsız — Android'in kendi açılış animasyonu "menü" sanılıyor |

İkinci ölçümün verdiği **40,9 saniye** yanlıştı ve o sayıyı kullanıcıya
söyledim. Düzeltme aşağıda.

**DOĞRU CEVAP GÖZLE BULUNDU.** Temiz kurulumdan sonra iki saniyede bir kare
alıp diziyi bir kâğıt gibi okudum (bibo-tumble):

| yoklama | ~saniye | ekran |
|---|---|---|
| 1 | 0 | başlatıcı |
| 2 | 2 | Android'in kendi açılış animasyonu |
| 3 | 4 | siyah |
| 4 | 6 | Godot sıçrama ekranı |
| **5** | **8** | **MENÜ** |
| 6–18 | 10–36 | menü, sabit |

Yani **soğuk açılış sorunu YOK**: en ağır 3B oyun bile temiz kurulumdan
sonra ~8 saniyede menüye geliyor. Daha önce "18. saniyede hâlâ sıçrama
vardı" diye okuduğum kare de yanıltıcıydı — o koşuda emülatörde AYNI ANDA
başka bir cihaz işi vardı ve makineyi paylaşıyorlardı.

**Ders üç katlı:**
1. Ölçtüğünü sandığın şeyle ölçtüğün şey aynı olmayabilir.
2. İki ölçüm çelişince önce ÖLÇÜME bakılır, koda değil.
3. Otomatik sinyal kurmak zorsa **bakmak** meşru bir yöntemdir ve bu
   oturumda defalarca tek doğru cevabı o verdi. 18 karelik bir dizi, üç
   betikten daha hızlı ve daha kesin sonuç verdi.

Ayrıca: **aynı anda iki cihaz işi koşturulmamalı.** Bu oturumda iki kez
bozuk veri üretti — okey'in 40. saniye karesinde bibo-dash'in sıçrama
ekranı çıktı, ve yukarıdaki "18. saniye" yanılgısı.

---

## 97 · İSPANYOLCA TUR ÇEKİLMİŞ AMA BAKILMAMIŞTI — ve bakınca ölçüm aracı çöktü

`/Volumes/ZA/.umuty-qa/turlar/t04-ispanyolca` altında 65 kare aylardır
duruyordu; `docs/KALAN_ISLER.md` "çekildi ama **gözle bakılmadı**" diye
yazıyordu. Bakıldı. Sekiz ana menünün **dördü tamamen Türkçe** çıktı:
bibo-bash, bibo-dash, bibo-market, bibo-tumble. "OYNA", "KOSTÜMLER",
"GÜNLÜK HEDİYE", "AYARLAR", "KÜNYE" — İspanyol oyuncunun göreceği ekran.

İlk tepki "dört oyunun İspanyolcası yok" olurdu. **Değildi.** `ui.csv`
beş sütunlu (`keys,tr,en,de,es,fr`) ve `ui.es.translation` üretiliyor.
Kusur ÖLÇÜM ARACINDAYDI — üstelik `tur.py` kendi başlığında bunu yazıyordu:
"dört bibo oyununda dil ekseni bu araçla ölçülemez".

### Sınır gerçekti ama kapatılabilirmiş

Zincir şöyleydi ve iki halkası da kırıktı:

| halka | ne yapması bekleniyordu | gerçekte |
|---|---|---|
| `capture.py` → `LANG`/`LC_ALL` | Godot cihaz dilini oradan okusun | macOS'ta Godot POSIX yerelini değil **sistem tercihini** okur; etkisiz |
| `shoot.gd` → `SaveBus.set_value("locale", dil)` | oyuncu dil seçmiş gibi olsun | oyun `_ready`inde `SaveBus.configure("bibo_dash", {...})` çağırıyor; `configure` `_game_id != game_id` görüp `load_state()` ile `_state`i **baştan kuruyor** ve yazdığımız değeri siliyor |

İkinci halka özellikle sinsi: `shoot.gd`de "Tercihi kayda yazmak, oyuncunun
dil seçmiş olmasıyla aynı şey" diye bir yorum vardı. Doğru bir cümle, ama
**o kod yolu hiç çalışmıyordu** ve yorum çalıştığını iddia ediyordu. Yani
sessiz yol kusurlarının altıncı biçimi: *doğruluğu yorumla ilan edilmiş,
hiç ölçülmemiş kod.*

### Çözüm ve karşı sınama

`capture.py::_kayit_tohumla` kum havuzundaki gerçek kayıt dosyasını önceden
yazıyor:

    $HOME/Library/Application Support/Godot/app_userdata/<config/name>/<oyun_id>.save
    {"locale": "es"}

`<config/name>` `project.godot`tan, `<oyun_id>` oyunun kendi
`SaveBus.configure("<id>", …)` çağrısından okunuyor — elle tutulan eşleme
tablosu yeni oyun eklenince sessizce eskirdi.

Karşı sınama yapıldı: aynı komut, önce ve sonra.

| | başlık | düğmeler |
|---|---|---|
| önce | ALTIN SAAT KOŞUSU — 227 ENGEL, 8 BÖLGE | OYNA · GÜNLÜK KOŞU · KARAKTERLER · AYARLAR · KÜNYE |
| sonra | CARRERA DORADA — 227 OBSTÁCULOS, 8 DISTRITOS | JUGAR · CARRERA DIARIA · PERSONAJES · AJUSTES · CRÉDITOS |

Dört oyunun dil turu artık masaüstünde yapılabiliyor; `tur.py` başlığındaki
sınır kaldırıldı ve `shoot.gd`deki yanlış yorum düzeltildi.

### Neredeyse uydurduğum bulgu

İspanyolca karede alt başlığı "221 OBSTÁCULOS" diye okudum ve "diller arası
sayı tutarsızlığı" diye yazmaya başlamıştım. Kırpıp %300 büyütünce **227**
olduğu görüldü; `ui.csv` de 227 diyor. Düşük çözünürlükte okunan rakam
bulgu değildir.

---

## 98 · iOS'TE SEKİZ OYUN HİÇ ÇALIŞTIRILMAMIŞTI — ve gerekçe yanlıştı

`docs/KALAN_ISLER.md` aylardır şunu yazıyordu: **"Apple Team ID — iOS için
0/8"**, sahip bekleyen madde. Bu, iOS'te hiçbir şey yapılamayacağı
anlamında okunuyordu. **Yanlış okumaydı.**

Team ID yalnız iki şey için gerekir: gerçek cihaza imzalı kurulum ve App
Store yüklemesi. **Simülatöre kurulum imza istemez.** Yani sekiz oyunun
iOS'te nasıl göründüğü bugüne kadar bakılabilirdi ve bakılmamıştı.

Üç engel vardı, üçü de aşıldı:

### 1. Godot dışa aktarmayı reddediyor

`ERROR: Cannot export project with preset "iOS": App Store Ekip Kimliği
belirtilmemiş.` Doğrulama alanın İÇERİĞİNE değil yalnız boş olup olmadığına
bakıyor. `tools/qa/ios_sim.py` dışa aktarma süresince `SIMULATOR0` yazıp
**`finally` bloğunda geri alıyor**; `--dogrula` ile depoda boş kaldığı
denetlenebiliyor.

### 2. Resmî şablonun simülatör kitaplığı yalnız x86_64

Bu, Godot 4.6.2'nin kendi paketindeki bir kusur:

    libgodot.ios.debug.xcframework/Info.plist
      SupportedArchitectures = [arm64, x86_64]     ← iddia
    lipo -info .../ios-arm64_x86_64-simulator/libgodot.a
      Non-fat file: ... is architecture: x86_64    ← gerçek

Apple Silicon Mac'te simülatör arm64 koşar, bağlama şöyle düşer:

    Undefined symbols for architecture arm64: "_main"

x86_64 derleyip Rosetta ile koşmak da çözüm değil: iOS 27 çalışma zamanı
x86_64 paketi *"Uygulamanın Güncellenmesi Gerekiyor"* diye reddediyor.

Eksik dilim **kaynaktan derlendi** (Godot 4.6.2 kaynağı, `scons platform=ios
target=template_debug arch=arm64 ios_simulator=yes`, 7 dk 08 sn, 182 MB) ve
`/Volumes/ZA/.umuty-qa/ios/` altına kondu. Araç dışa aktarımdan sonra
xcframework'ün **yalnız simülatör dilimini** `lipo -create` ile
arm64+x86_64 yapıyor; cihaz dilimi resmî kalıyor, yayın derlemesi
etkilenmiyor.

### 3. Kendi aracımda iki kusur — ikisi de "başarılı" diyordu

| kusur | neden geçti | düzeltme |
|---|---|---|
| `if "arm64" in lipo_ciktisi` | çıktı dosya YOLUNU da içeriyor, yol `ios-arm64_x86_64-simulator/...` — x86_64'lük kitaplık için bile eşleşiyor | `_mimariler()` yalnız `:`den sonrasını ayıklıyor |
| `.app` klasörü var mı | xcodebuild bağlama düşse bile klasörü bırakıyor; içinde ikili yok | artık `.app/<hedef>` DOSYASI aranıyor |

İkincisi olmasa hata simülatöre kurarken çıkacaktı: *"aurora2048.app is
missing its bundle executable"*. Araç "derlendi" demişti.

**Sonuç: Aurora 2048 iOS 27 simülatöründe (iPhone 18 Pro, arm64) açıldı ve
menüsü doğru çizildi.** Programın iOS ayağı ilk kez gerçekten koştu.

---

## 99 · iOS GÜVENLİ ALANI ÖLÇÜLDÜ — ve dört oyun onu hiç uygulamıyor

`safe_area.gd` sekiz oyunun sekizinde de duruyor. **Yalnız dördü çağırıyor**
(bibo-bash/dash/market/tumble, o da sadece duraklat düğmesi için).
Çağırmayanlar: **aurora-2048, card-royale, okey-classic, night-hunt** —
üstelik dosyanın kendi belgesi `ust_bosluk()` için "(bkz. night-hunt)"
diyor. Yani yardımcı night-hunt İÇİN yazılmış ve night-hunt kullanmıyor.

Değerler artık tahmin değil. iPhone 18 Pro / iOS 27 üzerinde çalışan bir
sonda (`tools/qa/ios_probe/`) ekrana yazdı:

| ölçüm | değer |
|---|---|
| OS | iOS / arm64 |
| ekran | 1206 × 2622 (ölçek 3.00, dpi 458) |
| pencere | 1206 × 2622 |
| görüntü alanı (tuval) | 720 × 1565 |
| `get_display_safe_area()` | konum (0, 186), boyut 1206 × 2334 |
| **tuval biriminde üst pay** | **111.0** |
| **tuval biriminde alt pay** | **60.9** |
| sol / sağ pay | 0 / 0 |
| `safe_area.gd` kapısı (`pencere < ekran`) | **false → kod çalışır** |

Üç şey birden çıkıyor:

1. **`safe_area.gd` iOS'te doğru çalışıyor.** Kapı geçiyor, oran doğru,
   piksel→tuval dönüşümü gerekiyor (1206 px → 720 tuval). Kodda sorun yok;
   sorun ÇAĞRILMAMASI.
2. **Üst 111 tuval birimi kullanılamaz.** Aurora'nın "AURORA 2048" başlığı
   tam o bandın içinde çiziliyor — gerçek telefonda Dynamic Island'ın
   altında kalır.
3. **Alt 60.9 tuval birimi de kullanılamaz** (ana ekran çubuğu). Ekranın
   en altına dayanan her şey — bibo-dash'in OYNA çubuğu gibi — o çubukla
   çakışır.

Tasarım çözünürlüğü 720×1280 ama iOS'te görüntü alanı **720×1565** çıkıyor.
Yani ekran tasarlanandan %22 daha uzun: dikey yerleşimi sabit sayıya
bağlayan her ekranın iOS'te ayrıca bakılması gerekiyor.

---

## 100 · SEKİZ OYUNUN YERLEŞİMİ GÜVENLİ ALANA ALINDI — ve yatayda hiç uygulanmıyordu

§99'da ölçülen paylar sekiz oyuna da uygulandı. Üç ayrı kusur sınıfı çıktı.

### (a) Hiç uygulamayan dört oyun

`aurora-2048`, `card-royale`, `okey-classic`, `night-hunt` `safe_area.gd`'yi
hiç çağırmıyordu. Yapılanlar:

| oyun | ne değişti |
|---|---|
| aurora-2048 | HUD bir `CanvasLayer`; `offset.y` üst paya ayarlandı (tek satır, bütün başlık/skor/düğme bloğu birlikte iner). `_compute_layout` tahtayı artık üst VE alt payı bilerek ortalıyor — yoksa 16:9 kısa ekranda başlık tahtanın üstüne binerdi. |
| card-royale | `_content` üst pay kadar aşağı; zemin ve parıltılar KAYDIRILMADI (ekranın tamamını boyamalılar). Liste yüksekliği üst+alt payı düşüyor. |
| okey-classic | Menü kartı ekrana değil GÜVENLİ ALANA ortalanıyor. Kartın dibindeki sabit şerit "YENİ OYUN" taşıyor — yani oyunun birincil eylemi ana ekran çubuğunun altındaydı. |
| night-hunt | HUD `_draw()` ile çiziyor ve dört kenara da yapışık: `26.0` sabitleri `sol/ustp/sagk/altk` değişkenlerine çevrildi. Dokunma denetimleri (sağ alt sütun, sol üst şema anahtarı) ve ⓘ künye düğmesi de paya alındı. |

### (b) Dört bibo oyununda pay VARDI ama yatayda ETKİSİZDİ

Duraklat düğmesi şöyleydi:

    var _ust := SAFE_AREA.ust_bosluk(self)
    _pause_btn.offset_top = 14.0 + _ust

Doğru görünüyor ve **yatay oyunlarda hiçbir şey yapmıyor**: yatayda üst pay
0, tehlike YANLARDA (sol/sağ 111). bibo-bash ve bibo-tumble yatay; ikisinde
de duraklat düğmesi sağ üstte, yuvarlatılmış köşenin altındaydı. Kod vardı,
yorum vardı, ölçüm yoktu.

`safe_area.gd` artık tek kaynaktan dört kenarı birden veriyor
(`paylar() -> Vector4`); `ust_bosluk`/`alt_bosluk`/`sol_bosluk`/`sag_bosluk`
onun ince sarmalayıcıları. Üç ayrı yerde aynı dönüşümü yazmak, birini
düzeltip ötekini unutmanın kısa yoluydu.

Dört menü düzeni (`afis`, `yayin`, `sahne`, `vitrin`) de kenar paylarını
kullanacak şekilde düzeltildi: zemin/tarama katmanları TÜM EKRANI kaplamaya
devam ediyor, yalnız içerik içeri alınıyor. Zemini de içeri almak üstte
boyanmamış bant bırakırdı — bu depoda daha önce iki kez olan kusur.

### (c) Ölçmeden "düzelttiğim" bir şey daha kötü oldu

card-royale'de alt başlık "TÜM KART OYUNLARI · 56 OYUN" başlığın üstüne
biniyordu. y=108'i **128 yaptım**. Karede bakınca: alt başlık bu sefer TEMA
PİLLERİNİN altında kaldı (piller y=150'de sabit). Sabit sayı, sabit sayıyla
kavga eder.

Doğru çözüm ölçmekti: başlığın gerçek satır yüksekliği yazı tipinden okunuyor
(`Font.get_height(58)`) ve alt başlık, tema satırı, tema adı ve liste hep
ondan türetiliyor (42 / 92 / 142 aralıklarıyla — özgün 108/150/200/250
düzeninin birebir aynısı). Yazı tipi değişirse düzen kendini düzeltir.

### (d) Yatay oyunlar telefonun TEK yönünde açılıyordu

Dört yatay oyunun `Info.plist`i yalnız `UIInterfaceOrientationLandscapeLeft`
bildiriyordu (iPad'de yalnız `LandscapeRight`). Yani telefonu ters çeviren
oyuncuda oyun dönmüyor, baş aşağı kalıyor. Kaynağı `project.godot`:
`window/handheld/orientation=0` (yalın "landscape").

Değer **4 (`sensor_landscape`)** yapıldı ve dışa aktarılan plist'ten
doğrulandı — artık hem iPhone hem iPad için ikisi birden yazılıyor:

    UISupportedInterfaceOrientations = [LandscapeLeft, LandscapeRight]

Dikey oyunlar 1'de bırakıldı: iPhone'da baş aşağı dikey Apple'ın kendi
uygulamalarında da yok.

### Doğrulama

202/202 test PASS, `derleme.py` TEMİZ, ve düzeltmeler iOS 27 simülatöründe
KAREYLE doğrulandı (önce/sonra): aurora'nın başlığı çentik bandının altına
indi, night-hunt'ın dört köşesi de güvenli alana girdi, okey'in "YENİ OYUN"
düğmesi ana ekran çubuğunun üstüne çıktı.

### Sekiz oyunun sekizi de KAREYLE doğrulandı

| oyun | yön | doğrulanan |
|---|---|---|
| aurora-2048 | dikey | başlık çentik bandının altında, tahta yeniden ortalandı |
| card-royale | dikey | başlık + alt başlık + tema pilleri çakışmasız, dişli sağ altta |
| bibo-dash | dikey | başlık ve OYNA barı güvenli alanda |
| bibo-market | dikey | tabela 111 birim aşağıda, dip yazısı çubuğun üstünde |
| bibo-bash | yatay | başlık, ikincil liste ve OYNA bloğu sol/sağ 111'in içinde |
| bibo-tumble | yatay | alt üçlü şeridin tamamı güvenli alanda |
| night-hunt | yatay | dört köşe de içeri alındı (mermi, dalga, silah, ⓘ) |
| okey-classic | yatay | "YENİ OYUN" ana ekran çubuğunun üstüne çıktı |

### Ölçüm notu — iOS'te açılış süresi BU KOŞUDAN ÇIKARILAMAZ

Simülatördeki kareler **hata ayıklama** derlemesi: ikili 81 MB, simgeler
soyulmamış ve simülatörde GL sürücüsü donanım değil. Ölçülen menüye-varış
süreleri:

| oyun | süre (simülatör, hata ayıklama) |
|---|---|
| aurora-2048 · card-royale · okey-classic · night-hunt | ~20–25 sn |
| bibo-dash | ~2 dk |
| bibo-bash | 105–120 sn (12 karelik dizi) |
| bibo-tumble | 165–300 sn |
| **bibo-market** | **240–300 sn** |

bibo-market bir süre "asılı kaldı mı" diye şüphelendim; **değildi.** Süreç
canlıydı (`launchctl list` PID veriyordu), günlükte çökme yoktu, ses motoru
kurulmuştu; yalnız yükleniyordu. 300. saniyede menü geldi.

Bu sayılar **cihaz performansı hakkında hiçbir şey söylemez** ve öyle rapor
edilmemelidir; Android'de aynı oyunlar (yayın derlemesi, gerçek cihaz)
~8 saniyede menüde (§96). Gerçek iOS açılış süresi ancak yayın derlemesiyle
GERÇEK CİHAZDA ölçülebilir — o da Apple Team ID'ye bağlı.

---

## 101 · OYNA'YA BASTIKTAN SONRAKİ İLK DAKİKAYA İLK KEZ BAKILDI — bibo-dash

Depodaki "ilk 30 saniye" denetimi MENÜDE duruyordu ("tek bir belirgin birincil
eylem var mı?" — sekiz oyunda da vardı). Oyuncunun kalıp kalmayacağını
belirleyen yer ise menü değil, **OYNA'ya bastıktan sonraki ilk dakika**. O
dakikaya bugüne kadar yalnız night-hunt'ta bakılmıştı (§74).

Yeni araç: `tools/qa/oynanis.py` — temiz kurulumla açar, birincil düğmeye
basar, iki saniyede bir kare alır ve kontakt sayfası üretir. bibo-dash'te
31 karelik dizi iki gerçek kusur gösterdi. İkisi de hiçbir testi düşürmüyor.

### (a) Sol üst HUD: tek bilgi bloğu DÖRT çakışan dikdörtgene bölünmüştü

`HudBackdrop.attach_all()` **etiket başına** bir plaka takıyor. bibo-dash'in
sol üst köşesinde üç etiket var (SKOR · ÇÖREK+REKOR · CAN) ve `UiKit.
ikon_satiri` kalplere DÖRDÜNCÜ bir plaka ekliyor (mavimsi, farklı tonda).
Sonuç: farklı genişlikte, birbirinin yuvarlak köşesini kesen dört
dikdörtgen. Okunaklı ama **bitmemiş** duruyor.

Zaten `attach_group` vardı (bibo-market'te aynı kusur için yazılmış) ama
bibo-dash'in kopyasında yoktu — yalnız bir yorumda adı geçiyordu. Porte
edildi, blok tek plakaya alındı, kalplerin kendi plakası kapatıldı
(`ikon_satiri(..., plaka=false)`).

### (b) "TEKRAR KOŞ" ekranın EN GÖRÜNMEZ şeyiydi

Ölüm ekranındaki iki düğme Godot'un **varsayılan `Button` temasıyla**
çiziliyordu: koyu panelin üstünde koyu gri, küçük puntolu, çerçevesiz.
Menüdeki OYNA ise kalın, sarı, yuvarlak bir blok.

Bir koşu oyununda oturum sayısını belirleyen tek düğme "tekrar"dır. Burada
görünmüyordu. Kök sebep `menus_dash._btn`: `Button.new()` + yazı tipi, başka
hiçbir şey — `UiKit.apply_button` hiç çağrılmıyordu. Aynı yardımcı duraklatma
panelini ve ayarları da kuruyor, yani **oyun içi arayüzün tamamı temasızdı.**

`_btn` artık `UiKit.apply_button` kullanıyor ve "TEKRAR KOŞ" birincil stille
çiziliyor. Karşılaştırma karesi alındı: düğme artık menüdeki OYNA ile aynı
dilde.

### (c) Oyun içi HUD çentik payını bilmiyordu

§100 kabuğu (menü + duraklat düğmesi) düzeltmişti; **oyun içi HUD ayrı bir
`CanvasLayer`** ve payı hiç okumuyordu. Skor sol ÜST köşede, coşku ölçeri ve
yetenek düğmeleri DİPTE — iPhone dikeyde ikisi de kullanılamaz bandın içinde.
`hud_dash.gd` artık `SafeArea.paylar()` okuyor ve üst küme + dip öğeleri paya
göre yerleşiyor.

### Ölçüm notu

Dizi HİÇBİR OYUNCU GİRDİSİ OLMADAN alındı: OYNA'ya basılıyor, sonrası
otomatik. Bu bilinçli — "oyuncu hiçbir şey yapmazsa ne görür" sorusu ilk
dakikanın en sert testidir. bibo-dash'te koşu ~30 saniye sürüyor, skor
0 → 256 çıkıyor, iki ipucu ("SAĞA/SOLA KAYDIR", "YUKARI KAYDIR → ZIPLA")
ve bir görev tamamlanması görünüyor. Yani **ilk dakikanın oynanış tarafı
sağlam**; kusurlar sunumdaydı.

---

## 102 · İLK DAKİKA DENETİMİ KALAN YEDİ OYUNDA — üç oyunda kontrol HİÇ ÖĞRETİLMİYORDU

`tools/qa/oynanis.py` ile sekiz oyunun hepsinde aynı ölçüm yapıldı: temiz
kurulum, OYNA'ya bas, **hiçbir şeye dokunma**, 60 saniye boyunca 2–3 saniyede
bir kare. Sonuç tablosu:

| oyun | ilk 60 saniyede ne oluyor | kontrol öğretiliyor mu |
|---|---|---|
| bibo-dash | ipuçları çıkıyor, skor 0→256, ~30 sn'de ölüm | **evet** (kaydırma ipuçları) |
| bibo-bash | görev afişi, sonra ekranda joystick + ZIPLA/YUMRUK | **evet** (denetimler görünür) |
| night-hunt | §74 rehberi, dalga bitiyor, sonuç paneli | **evet** |
| okey-classic | 5 adımlık öğretici kaplama | **evet** |
| card-royale | kategori → karusel → OYNA | gerek yok (liste arayüzü) |
| aurora-2048 | tahta ve "PARMAĞINI KAYDIR" ilk ekranda | **evet** |
| **bibo-tumble** | spiker esprileri, karakter tekrar tekrar takılıyor | **HAYIR** |
| **bibo-market** | **20 karenin 20'si birebir aynı** | **HAYIR** |

### bibo-tumble — iki hareketin ikisi de görünmez

Kontrol iki şeyden ibaret ve ikisi de ekranda yazmıyor:

    DOKUN          → zıpla
    AŞAĞI KAYDIR   → takla / kurtarış

İkincisi özellikle bulunamaz: hiçbir oyuncu kendiliğinden "aşağı kaydır"
denemez. Yani oyunun KURTARMA mekaniği pratikte kapalıydı. 60 saniyelik dizide
karakter yedi kez düştü ve spiker bunu esprilerle karşıladı ("AYAĞINA AYAĞI
TAKILDI!", "HİÇBİR ENGEL YOKTU! YEMİN OLSUN!") — mizah yumuşatıyor ama
öğretmiyor.

### bibo-market — oyunun TEK fiili hiç söylenmiyor

Yirmi karenin yirmisi birebir aynı çıktı. Ekranda dağınık sekiz ürün, dört
renkli düğme ve "8 ürün birleştir %0" yazan bir görev satırı var. Görev satırı
**hedefi** söylüyor, **yöntemi** söylemiyor: "aynı iki ürünü üst üste sürükle"
cümlesi hiçbir yerde geçmiyor. Birleştirme oyunlarında bu fiil öğrenilmeden
oyun başlamaz; Merge Dragons ve Travel Town ilk oturumu elle tutarak geçirir.

### Çözüm — night-hunt'ta (§74) kanıtlanmış desen ikisine de uygulandı

Her satır KENDİ hareketi kullanılınca söner; kullanılmazsa süre dolunca
kendiliğinden gider (tumble 20 sn, market 25 sn). **"Öğrenildi" kaydı yalnız
hareket GERÇEKTEN yapılınca yazılır** — sürenin dolması öğrenmek değildir,
oyuncu bir dahaki açılışta yine görür.

Çeviriler beş dile de yazıldı (`TMB_TIP_JUMP`, `TMB_TIP_FLIP`,
`MKT_TIP_MERGE`); `i18n.py` PASS, `anahtar.py` 0 eksik.

### Yine bir sabit sayı kusuru — ve yine kareye bakınca çıktı

market'in ipucunu `y = 196` diye yazdım. Cihazda bakınca yazı ikinci HUD
plakasının ("8 ürün birleştir %0") tam üstüne binmişti: o blok
`_eko_satir` (172) + `_gorev` (210) + ilerleme çubuğu ile ~262'de bitiyor.
Konum artık bloğun ALTINDAN türetiliyor (`_gorev_cubuk` konumu + boyu + 30) ve
yazı diğer HUD okumalarıyla aynı plaka dilini kullanıyor. Satır eklenirse
kendiliğinden aşağı kayar.

Bu oturumda aynı hatayı üçüncü kez yaptım (card-royale alt başlığı, market
ipucu) ve üçünde de **kareye bakmak** yakaladı. Sabit sayı, sabit sayıyla
kavga eder; ölçüp türetmek ikisini de bitirir.

### card-royale — dişli kategori döşemesinin üstünde asılıydı

⚙ düğmesi alt-sağa çapalıydı ama hub'ın kategori listesi ekranın dibine kadar
uzuyor; dişli her zaman bir döşemenin sağ kenarına biniyordu. Liste boyunu
kısaltmak çözmez — döşeme boyu alandan türetildiği için liste yine dolar.
Hub'da dişli **sağ ÜST** köşeye alındı (orası boş: başlık ortalanmış).
Oyun sahnelerinde alt-sağda kalmaya devam ediyor; orada üst-sağ dolu
(solitaire'in temel yuvaları).

---

## 103 · GÖRSEL REGRESYON 60 SAHNEDE PATLADI — 52'si tek bir 17 pikselden

Bu oturumun değişikliklerinden sonra `visual.py` **64 sahnenin 60'ında**
regresyon bildirdi. İlk izlenim "her şeyi bozdum" olurdu. Değildi; iki ayrı
sebep vardı ve ikisi de ölçümle ayrıldı.

### (a) 52 kart sahnesi — kendi eklediğim 17 piksel

card-royale'in tüm oyun sahneleri **tam olarak 0.0104** fark veriyordu. Aynı
sayının kırk sahnede tekrar etmesi tek bir ortak öğeyi işaret eder. Fark
görüntüsüne bakıldı: kırmızı olan tek yer sağ alttaki ⚙ düğmesiydi.

Sebep: dişliyi mutlak konumdan ÇAPAYA geçirirken (§102) şişirilmiş dokunma
kutusunu görünen karenin yerine koydum.

    eski:  position.y = 1002 - PAD   → 88 px'lik kutu 985'te, GÖRÜNEN kare 1002'de
    yeni:  offset_top = -278         → 88 px'lik kutu 1002'de, görünen kare 1019'da

Yani dişli 17 piksel aşağı kaymıştı. Dokunma hedefi için büyütülmüş kutu ile
görünen kutu aynı şey değildir — bu depoda `_style_btn` künyesinde de yazılı
bir tuzak (§76). Sayı görünen kutunun eski yerinden geri hesaplandı
(`-207`), ve FreeCell karesi referansla **birebir aynı** çıktı (RMSE 0).
Tek düzeltme 52 regresyonu birden kapattı.

### (b) 8 ana sahne — referanslar eskimiş

Kalan sekizi (yedi oyunun ana sahnesi + card-royale hub'ı) gerçekten
değişmişti: bu oturumun HUD/menü düzeltmeleri ve önceki oturumun işleri.
Referans seti o işlerden ÖNCEYE aitti.

Kabul etmeden önce iki şey ölçüldü:

1. **Yakalama deterministik mi?** Aurora iki kez üst üste çekildi: RMSE
   **0 (0)** — bit birebir aynı. Yani fark gürültü değil, gerçek.
2. **Yeni kare doğru mu?** Sekizinin sekizi de tam boyutta gözle incelendi
   (ve aynı ekranlar Android cihazında + iOS simülatöründe de doğrulandı).

Ancak ondan sonra `visual.py --record` koşuldu. Şimdi: **64 sahne, 0 sorun.**

### Ders

"Altmış regresyon" panikletici bir sayıdır ve yanlış okunmaya açıktır. Doğru
ilk soru "kaç tane?" değil, **"kaç FARKLI sebep?"** oldu: aynı ondalık sayının
kırk sahnede tekrar etmesi tek sebebi ele verdi. Fark görüntüsüne bakmak
(yine bakmak) sebebi on saniyede gösterdi.

Bir de şu: referans kabul etmeden önce yakalamanın deterministik olduğunu
kanıtlamak gerekiyor. Gürültülü bir ölçümde "referansı güncelle" demek,
ölçümü tamamen işlevsiz bırakmanın en kolay yoludur.

---

## 104 · ANDROID'DE "GÜVENLİ ALAN" DURUM ÇUBUĞUNU DA SAYIYOR — ölçü çentik olmalı

§100'de çentik payı sekiz oyuna uygulandı ve iOS'te doğrulandı. Android
tarafında "emülatörde çentik yok, pay 0 çıkar" diye **varsaydım.** Yanlıştı ve
kanıtı beklenmedik bir yerden geldi: card-royale'in yeniden üretilen mağaza
karesinde dokunuş koordinatları ıskaladı, araç "TAMAM" dedi ama kare tema
pilini ve yanlış kategoriyi gösteriyordu.

Aynı sonda (`tools/qa/ios_probe/`) bu kez **Android'e** kuruldu:

| ölçüm | Android 16 emülatörü (1080×2400) |
|---|---|
| `get_display_safe_area()` | (0, **128**) + 1080 × 2272 |
| tuval biriminde üst pay | **85.3** |
| `get_display_cutouts()` | `[(492, 0) 118 × 128]` — ortada delik kamera |
| `SafeArea.paylar()` | (0, 85.33, 0, 0) |

128 piksel = 85.3 tuval birimi = kareye bakınca görülen kaymanın tam değeri
(128 px). Yani kayma gerçekti ve **doğruydu**: emülatörün ekranında ortada
128 piksellik bir delik kamera var, oradaki içerik kapanır.

### Ama Android'de ölçüyü `safe_area` vermemeli

İki değer bu cihazda aynı çıktı (128) ve bu bir rastlantı. `get_display_safe_area()`
Android'de **durum çubuğunu da** güvensiz sayar; oyunlar tam ekran çalıştığı
için o çubuk ekranda yoktur. Çentiksiz bir telefonda o ölçü, hiçbir şeyi
korumayan 85 birimlik ölü bir bant açardı.

`get_display_cutouts()` ise fiziksel olarak ekranı kapatan dikdörtgenleri
verir: çentiksiz cihazda boş döner (pay 0), çentikli telefonda gerçek
geometriyi verir. `safe_area.gd` artık Android'de bu listeyi okuyor
(`_android_guvenli`), iOS'te `get_display_safe_area()` kalıyor — orada böyle
bir API yok ve gerekmiyor, çünkü iOS'un bildirdiği alan zaten fiziksel
kapanmayı (Dynamic Island + yuvarlak köşeler + ana ekran çubuğu) anlatıyor.

### Bunun mağaza karelerine bedeli

Kaymadan sonra `magaza_kare.py` tarifleri eskidi. card-royale'inki yeniden
ölçüldü: kategoriye dokunuş 460 → **662**, karuseldeki OYNA 1470 → **1580**.
Üç kare yeniden üretildi ve **içerikleri gözle doğrulandı** — araç yalnız
ölçü ve odak denetliyor, hangi ekranın kaydedildiğini denetlemiyor (§88, §91).

Ayrıca karusel ekranında "‹ KATEGORİLER" hapı başlığın alt kenarını kesiyordu
(y=108 sabit, başlık harfleri ~119'a iniyor). O da ölçülen başlık altından
(`_ust_blok`) türetildi — bu oturumda aynı kalıbın dördüncü örneği.

---

## 105 · MAĞAZA KLASÖRLERİNDE TAZE VE BAYAT KARELER YAN YANA DURUYORDU

`store/screenshots/tr/` klasörleri taranınca çıktı: sekiz oyunun **altısında**
aynı klasörde hem bugünün kareleri hem aylar öncesinin kareleri duruyordu.

| oyun | bayat kare | en eski tarih |
|---|---|---|
| aurora-2048 | 8 | **4 Temmuz** |
| card-royale | 7 | 29 Ağustos |
| bibo-tumble | 4 | 12 Temmuz |
| bibo-market | 3 | 15 Temmuz |
| night-hunt | 4 | 10 Ağustos |
| okey-classic | 3 | 10 Ağustos |

4 Temmuz tarihli kareler **1 Ağustos'taki insan-karakter geçişinden önce**
çekilmiş; yani artık var olmayan bir oyunu gösteriyorlar. Bu tam olarak
`tools/store/ekran.py` künyesinde yazılı "bayatlama" kusuru — bir kez
bulunmuş, bir oyunda düzeltilmiş, klasörlerin geri kalanı taranmamış.

`denetim_magaza_gorselleri` bunu göremez: yalnız ÖLÇÜ bakıyor ve bayat bir
kare de geçerli ölçüde olabilir.

### İki taraflı kapatıldı

1. **Araç klasörü sahipleniyor.** `magaza_kare.py` artık her koşumdan önce
   hedef klasördeki PNG'leri `store/screenshots/_eski/<dil>/` altına taşıyor.
   Silmiyor — geri dönülebilir kalsın — ama yayına giden klasörde yalnız o
   koşumun ürettiği kareler kalıyor. İlk koşumda **53 bayat kare** arşivlendi.
2. **Kapıya tazelik denetimi eklendi** (`denetim_magaza_tazeligi`). Mutlak
   tarihe bakmak kırılgan olurdu (depo kopyalanınca `mtime` sıfırlanır);
   bunun yerine **aynı klasördeki kareler arasındaki yaş farkına** bakılıyor.
   Hepsi tek koşumdan geliyorsa fark dakikalarla ölçülür; haftalarla ölçülen
   fark klasörün karışık olduğunu söyler. Bilgi düzeyinde — sinyal kırılgan,
   yayını durdurmamalı ama görünmeli.

### Yeniden üretilen 24 karenin İÇERİĞİ gözle denetlendi

Araç yalnız ölçü ve odak doğruluyor (§88, §91). Gözle bakınca iki şey çıktı:

- **aurora `02-temalar` tema seçiciyi hiç açmamıştı.** Dokunuş (735, 513)
  çentik payından sonra boşluğa düşüyordu; kare bir öncekinin neredeyse
  kopyasıydı. Düğme satırı 1080×1920 karesinde ölçüldü → (731, **616**).
- Tema seçici açılınca **yeni bir kusur görünür oldu:** "TÜRKÇE" ve
  "KREDİLER" hapları arasında **1 piksel** vardı, yuvarlak köşeleri birbirine
  değiyor ve tek bir bozuk şekil gibi okunuyorlardı. Sebep `_overlay_button`
  künyesinde zaten yazılı: istenen boy 56/60, ÇİZİLEN ~73, ve büyüme yukarı
  doğru. Dil düğmesi 22 px yukarı alındı, panel payı 150 → 190 büyütüldü
  (yoksa düğme son tema satırının üstüne binerdi — o kusur bir kez yaşandı).

İkisi de yalnız KAREYE BAKINCA görüldü; hiçbir test, hiçbir kapı denetimi
düşmüyordu.

### Ek — kapı da eşzamanlı QA koşumundan etkileniyor

Bu turda kapı bir kez **DURDU** dedi:

    ✗ games/card-royale/_qa_shoot.gd — proje kökünde QA sondası; silinmeli

Gerçek bir kusur değildi: kapıyı `visual.py` HÂLÂ KOŞARKEN başlatmıştım.
`capture.py` sondayı proje köküne kopyalar ve iş bitince siler; kapı tam o
aralıkta baktı. `run_tests.py` bu tuzağı başlığında yazıyor ("ikinci bir QA
koşumuyla aynı anda çalışırsa testler KOD KUSURU OLMADAN düşer") — aynısı
kapı için de geçerliymiş. Tek başına koşturulunca **AÇIK**.

Bu oturumda üçüncü kez: aynı anda iki iş koşturmak bu depoda her seferinde
yanlış veri üretti (iki cihaz işi, iki QA koşumu, bir de kapı + görsel).

---

## 106 · İSPANYOLCA VE FRANSIZCA İLK KEZ GERÇEKTEN GÖRÜLDÜ — ikisi de temiz

§97'de `capture.py`'nin dil tohumlama kusuru düzeltilmişti; o düzeltme
"araç artık çalışıyor" demekti, "içerik doğru" demek değil. Bu turda ikisi de
BAKILDI.

**İspanyolca (t08)** — dört bibo oyununun menüsü. Hepsi tam çeviri, taşma yok:
"CARRERA DORADA — 227 OBSTÁCULOS, 8 DISTRITOS" · "la tienda de la abuela —
24 cadenas, 240 productos" · "PARKOUR EN DIRECTO — 320 PISTAS, 32 MUNDOS" ·
"DULCE CAOS EN BLIP CITY — 1600 MISIONES, 8 DISTRITOS".

**Fransızca (t09)** — 64 sahnenin tamamı, bu dilde İLK tur. Sekiz ana ekranın
sekizi de temiz: "COURSE DORÉE" · "la boutique de mamie" · "PARKOUR EN DIRECT
— 320 PARCOURS, 32 MONDES" · "DOUX CHAOS À BLIP CITY — 1600 MISSIONS,
8 QUARTIERS" · "TOUS LES JEUX DE CARTES · 56 JEUX" · "VAGUE 1 · 4 ennemis".

Fransızca genelde Almancadan sonra en uzun dil ve taşma için asıl sınavdır;
hiçbir düğmede, hiçbir alt başlıkta kırpılma çıkmadı. Tek tipografik kusur
okey'in kural satırında: "…gagne une manche dans 2 / variantes" — son satırda
tek kelime kalıyor. Kusur değil, çirkinlik; not edildi.

**Beş dilin beşi de artık görülmüş durumda:** tr, en, de (önceki turlar),
es, fr (bu tur).

---

## 107 · iPAD'DE HİÇ BAKILMAMIŞTI — card-royale'in sağ çeyreği SİMSİYAHTI

Sekiz oyunun iOS ön ayarı `targeted_device_family=2` (iPhone **ve** iPad)
bildiriyor. iPad'de bugüne kadar bir kez bile açılmamıştı. iPad Pro 13" /
iOS 27'de açıldı.

Telefonla iPad arasındaki fark şu: tasarım kutusu 720×1280 ve gerdirme
`canvas_items` + `expand`. Telefonda oran daha uzun olduğu için görüntü alanı
**720 birim geniş** kalır ve yalnız yükseklik büyür. iPad 4:3 olduğu için alan
**~966 birime** çıkar — yani ilk kez YATAY büyüme oluyor.

| oyun | iPad'de görülen |
|---|---|
| **card-royale** | İçerik solda 720 birimlik şeritte; sağdaki ~246 birim **simsiyah**. Tema pilleri siyahın üstünde havada duruyor. |
| **aurora-2048** | Zemin tam ekranı kaplıyor (shader `PRESET_FULL_RECT`), ama tahta ve başlık sola yapışık. |
| okey-classic (yatay) | Sorun yok — `MenuBackdrop` tam dikdörtgen çapalı. |

Kök sebep card-royale'de tek satır:

    r.size = Vector2(DESIGN.x, maxf(DESIGN.y, ekran.y))

Yükseklik bir kez düzeltilmiş (künyesi duruyor: "zemin tasarım kutusuna değil
EKRANA göre"), **genişlik `DESIGN.x`te unutulmuş.** Telefonda ikisi eşit
olduğu için beş yıl görünmez; iPad'de anında çıkıyor.

Düzeltme: zemin gerçek alanı kaplıyor, ve tasarım şeridi yatayda ORTALANIYOR
(`_yatay_orta`). aurora'da da aynı ortalama uygulandı (HUD `CanvasLayer`
`offset.x`, tahta `_board_x0`). Telefonda `_yatay_orta` sıfır — davranış
birebir aynı kalıyor. İkisi de iPad karesiyle doğrulandı.

---

## 108 · 48 TEMANIN 40'I ERİŞİLEMEZDİ — ve doğru API yazılmış, hiç bağlanmamıştı

iPad karesinde tema pilleri ekranın iki yanından da taşıyordu. Sebebi
sayıldığında kusur iPad'e özgü çıkmadı, **her cihazda** varmış:

    n     = ThemeStore.count() = 48
    şerit = 48×68 + 47×20 = 4204 birim
    ekran = 720 birim
    x0    = (720 - 4204) / 2 = -1742

Yani 48 pillik şerit iki yandan da ekranın dışına taşıyor ve oyuncu yalnız
ortaya denk gelen **~8 tanesini** görüyor. Kaydırma yok, ok yok, ipucu yok:
kalan **40 masa teması erişilemez.** Mağaza metni "48 masa teması" diyor.
(bibo-bash'in 88 kostümünün erişilemez olmasıyla aynı sınıf — §89.)

En can sıkıcı yanı: **doğru API zaten yazılmıştı.**

    ## Görüntülenen salonun 6 global tema indeksi — hub'ın çizdiği AKTİF KÜME.
    func aktif_kume() -> PackedInt32Array:

`aktif_kume`, `set_salon`, `salon_adi`, `salon_sayisi` — dördünün de **sıfır
çağrısı** vardı. Yazılmış, künyesinde "hub'ın çizdiği" diye belgelenmiş, hiç
bağlanmamış bir sistem. Sessiz yol kusurlarının bir biçimi daha: *var olan ama
kimsenin çağırmadığı doğru çözüm.*

Artık salon başına **6 pil** çiziliyor (6×68 + 5×20 = 508 birim, rahat sığar),
iki yanda ‹ › okları var ve altta salon adı yazıyor ("Klasik Salon — Klasik
Yeşil"). Cihazda doğrulandı: › okuna basınca salon "Weave Lounge"a geçti ve
altı pil o salonun temalarına döndü. Sekiz salon × 6 tema = 48, hepsi
erişilebilir.

### iPad ekseni artık masaüstünde ölçülebiliyor

iOS simülatöründe iPad karesi almak oyun başına 2–6 dakika sürüyor (hata
ayıklama derlemesi, yazılım GL). Aynı durumu masaüstünde saniyeler içinde
üreten bir yol var ve zaten elimizdeydi:

    python3 tools/qa/tur.py --res 1032x1376 --etiket t10-tablet

1032×1376 iPad Pro 13"ün nokta ölçüsü; `expand` gerdirmesi görüntü alanını
960×1280'e çıkarıyor — iPad'deki durumun aynısı. Dört dikey oyunun dördü de
bu eksende doğrulandı:

| oyun | tablet oranında |
|---|---|
| card-royale | zemin tam genişlik, şerit ortalı, tema satırı ‹6 pil› ✓ |
| aurora-2048 | başlık, skor ve tahta ortalı ✓ |
| bibo-dash | zaten görüntü alanına göre yerleşiyor — beş düğme tek sıraya yayılıyor ✓ |
| bibo-market | dükkân tam genişlik, ızgara ortalı, dört düğme yayılmış ✓ |

bibo-dash ayrıca GERÇEK iPad simülatöründe de doğrulandı. bibo-market
simülatörde 6 dakikada menüye gelmedi (§100 ölçüm notu), o yüzden tablet
doğrulaması masaüstü oranından yapıldı — hangi yolla ölçüldüğü burada yazılı
olsun diye not edildi.

---

## 109 · BİR KUSURU DÜZELTİNCE AYNI DESENİ ARAMAK — beş sınıf, dört gerçek iz

Bu oturumda bulunan kusurların her biri TEK örnekte yakalandı. Asıl soru
sorulmamıştı: *aynı desen başka nerede?* `/Volumes/ZA/.umuty-qa/gecici/desen.py`
beş sınıfı sekiz oyunun tamamında taradı. Araç yalnız ADAY üretir; her aday
gözle doğrulandı ve yanlış alarmların neden yanlış olduğu aşağıda yazılı.

| desen | aday | gerçek | yanlış alarm nedeni |
|---|---|---|---|
| stilsiz düğme | 18 | **2** | `_style()`, `OkeyRoundButton` gibi kendi çizen yardımcılar |
| çevrilmemiş veri dizesi | 9 | **1** | `_cfg["title"]` oyun adı, özel isim — çevrilmez |
| tasarım kutusu sabiti | 16 | **5** | başlık genişliği gibi kasıtlı tam-genişlik kullanımları |
| ölü API | 383 → 95 | **6** | `addons/` paylaşılan kitaplık; her oyun tümünü kopyalıyor |
| dokunma eşiği altı | 27 | 2 (düzeltildi) | çoğu `apply_button`/`_style_btn` ile zaten şişiriliyor |

### (a) En büyüğü: 56 kart oyununun zemini iPad'de yarım boyanıyordu

§107'de hub'ın zemin genişliğini düzelttim. Tarama aynı yarım düzeltmenin
**beş dosyada daha** olduğunu gösterdi — ve o beş dosya bütün kart
oyunlarının ortak çerçevesi:

    battle_view · card_game_base · solitaire_view · blackjack_view · memory_view

Beşinde de yorum aynı şeyi söylüyor — *"zemin tasarım kutusuna değil GERÇEK
EKRANA göre"* — ve beşinde de yalnız **yükseklik** düzeltilmiş, genişlik
720'de bırakılmış. Telefonda ikisi eşit olduğu için görünmez.

FreeCell tablet oranında ölçüldü (`tur.py --res 1032x1376`): çuha **%75'te
bitiyor**, sağdaki %24 koyu bant, dişli o bandın içinde yüzüyor. Beş dosya da
düzeltildi, aynı kare yeniden çekildi: bant yok.

**Ortalama BİLEREK yapılmadı.** İçeriği ortalamak için görünümü kaydırmak
gerekir, ama `_input` olayın **görüntü alanı koordinatını** kullanıyor
(`_pick(event.position)`) ve kart konumları görünümün yerel uzayında. Görünümü
kaydırmak sürüklemeyi tam o kadar kaydırırdı — 56 oyunda birden, sessizce.
Doğru yol her görünümde koordinat dönüşümü (`make_input_local`), bu da ayrı ve
tek tek doğrulanması gereken bir iş. `docs/KALAN_ISLER.md`'ye gerekçesiyle
yazıldı.

### (b) card-royale'de kilitli tema, açık temadan ayırt edilemiyordu

`set_index()` kilitli temada `false` döner ve hiçbir şey yapmaz — ama hub
dönüş değerini **yok sayıp** `reload_current_scene()` çağırıyordu. Oyuncu
kilitli pile basınca ekran bir titriyor, tema değişmiyor, sebebini söyleyen
hiçbir şey yok. Pilin görüntüsü de açık olanla birebir aynıydı.

§108'de salon gezinmesini bağladığımdan beri oyuncu kilitli salonlara kolayca
girebiliyor, yani bu sessiz yol artık SIK karşılaşılan bir yol oldu — kendi
düzeltmem başka bir kusuru görünür hâle getirdi.

Şimdi: kilitli piller soluk + kilit simgeli, salon satırı `🔒 Fırçalı Metal —
24 ROZET` diyor, kilitli pile basınca `KİLİTLİ — 24 ROZET GEREKLİ (şu an 0)`
çıkıyor ve anlamsız sahne yeniden yüklemesi yok. Üçü de cihazda doğrulandı.
`salon_kilitli`, `salon_esigi`, `tema_adi` — üçü de zaten yazılmış, künyesinde
"hub bunu kullanır" diyen, sıfır çağrısı olan fonksiyonlardı.

### (c) night-hunt künye panelinin iki düğmesi de temasızdı

Sonuç panelindeki "YENİDEN BAŞLA" ile birebir aynı kusur, aynı dosyada.
`UiKit.apply_button` ile stillendi ve yükseklik 50 → 88 (dokunma eşiği).

### (d) Kendi düzeltmemin açtığı delik: 🌐 hiç çizilmedi — ve test bunu göremiyordu

Künye düğmelerini stillendirirken `UiKit.apply_button(dil, ..., _font, 22)`
yazdım. Cihazda bakınca dil düğmesinde **yalnız "TÜRKÇE"** vardı; başındaki
🌐 yoktu. Küre (U+1F310) simge alt kümesinde **var** — yani eksik glif değil.

Sebep: `simge_yedegi.kur()` yedeği varlık yazı tiplerine ve
`gui/theme/custom_font`a bağlıyor, ama **`ThemeDB.fallback_font`'a
bağlamıyordu.** night-hunt'ın HUD'u tam olarak onu kullanıyor
(`_font = ThemeDB.fallback_font`). Düğmeye açıkça o yazı tipini verene kadar
delik görünmüyordu: tema üzerinden çizilen ⓘ düğmesi hep doğru görünüyor.

Yani kusur "emoji yok" değil, **"hangi yazı tipiyle çizdiğine bağlı"** —
sessiz yolların en sinsi biçimi. Sekiz oyunun `simge_yedegi.gd` kopyasında da
düzeltildi.

**Testin kör noktası da kapatıldı.** `tests/simge_cizilebilir.gd` "paket
İÇİNDE bir yerde çizilebiliyor mu" diye soruyordu; simge başka bir yazı
tipiyle eşleşince PASS veriyordu. Artık motorun varsayılan yazı tipini de ayrı
denetliyor. **Karşı sınama yapıldı:** düzeltme geri alındığında test tam doğru
mesajla düşüyor —

    ✗ night-hunt/simge_cizilebilir.gd: [simge] `simge_yedegi.kur()` yedeği
      ThemeDB.fallback_font'a da bağlamalı.

— geri yüklenince 202/202 PASS. Bu, oturumda düzeltilen bir kusurun test
tarafından gerçekten kilitlendiğinin kanıtı; "test geçiyor" tek başına
kanıt değil.

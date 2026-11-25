# KUSUR TARAMASI — 2026-08-30 güncellendi

bibo-dash **elle oynanarak** bulunan sekiz kusur sınıfı, kalan oyunlarda
statik olarak arandı (ajan taraması). Altı oyun hedeflendi; **üçü tamamlandı**,
üçü (bibo-bash, bibo-market, night-hunt) oturum limitine takıldı.

> Bu liste bir AJAN çıktısıdır ve tek başına kanıt değildir.
>
> **✅ DÜZELTİLDİ** — elle doğrulandı ve giderildi.
>
> **✖ ÇÜRÜTÜLDÜ** — ölçümle yanlış olduğu gösterildi.
>
> **işaretsiz** — henüz doğrulanmadı; doğru çıkacağını VARSAYMA.
>
> aurora-2048 maddeleri DONDURMA nedeniyle kasten ele alınmadı.
>
> Ölçüm sayıları ve ayrıntı: `docs/ELLE_TEST_BULGULARI.md`.

## Sınıflar

- **A** — TAZELENMEYEN ETİKET — dil değişince eski dilde kalır
- **B** — tr() OLMADAN KULLANICI DİZESİ
- **C** — İÇ KİMLİK EKRANA BASILIYOR
- **D** — PANEL KABUĞUN ARKASINDA AÇILIYOR
- **E** — METİN TAŞMASI / ÇAKIŞMASI
- **F** — YANLIŞ ANDA ETKİN DENETİM
- **G** — ESKİMİŞ SAYI / TUTARSIZ VERİ
- **H** — ÖLÜ KOD YOLU

---

## aurora-2048 — 22 bulgu (16 kesin)

### B · `main.gd:504`
```gdscript
_build_overlay("%d!" % _target, "Muhteşem — hedefe ulaştın!", "DEVAM ET", "YENİ OYUN", true)
```
Kazanma ekranının alt başlığı tr() olmadan geçiliyor ve _build_overlay onu doğrudan sub.text'e yazıyor (satır 558), bu yüzden İngilizce/Almanca/İspanyolca/Fransızca arayüzde zafer metni Türkçe kalır — oysa çevirisi sözlükte hazır duruyor.

### B · `main.gd:1287`
```gdscript
return {"type": "tile", "target": t, "label": "Bugün %d taşına ulaş" % t}
```
Sözlük anahtarı "Bugün %d taşına ulaş" iken burada %d ÖNCE doldurulup sonra _stat_row içinde tr() çağrıldığı için arama her zaman ıskalar ve günlük görev satırı bütün dillerde Türkçe kalır.

### B · `main.gd:1289`
```gdscript
return {"type": "merges", "target": n, "label": "Bugün %d birleşme yap" % n}
```
Aynı biçimlendir-sonra-çevir hatası: tek günaşırı alternatif olan birleşme görevi de İstatistik panelinde her dilde Türkçe görünür.

### B · `main.gd:1043`
```gdscript
bl.text = "En iyi: %d" % int(Save.get_value("best_%s" % MODES[i]["id"], 0))
```
Mod seçim ekranındaki her kartın rekor satırı tr() olmadan yazıldığı için sekiz modun hepsinde "En iyi: 1234" yabancı dilde de Türkçe kalır (çevirisi sözlükte var).

### B · `main.gd:1133`
```gdscript
var dval := "TAMAM" if _is_daily_done() else "%d/%d" % [...]
```
Günlük görev tamamlandığında değer alanına yazılan "TAMAM" hem tr() ile sarılmamış hem de hiçbir dil tablosunda bulunmuyor; İstatistik panelinde her dilde Türkçe görünür.

### B · `main.gd:1135`
```gdscript
_stat_row(panel, y, "Günlük seri", "%d gün" % _effective_streak()); y += 56
```
_stat_row yalnız etiketi tr()'den geçiriyor, değeri geçirmiyor; bu yüzden seri satırı yabancı dilde "Daily streak — 5 gün" gibi karışık çıkar.

### B · `main.gd:1138` (olası)
```gdscript
_stat_row(panel, y, "Toplam hamle", str(_sget("stat_moves"))); y += 46
```
"Toplam hamle" ve bir alt satırdaki "Toplam birleşme" tr() ile sarılı olmalarına rağmen en/de/es/fr tablolarının hiçbirinde yok, bu yüzden İstatistik panelinde bu iki satır her dilde Türkçe kalır (koddaki diğer 75 anahtarın hepsi karşılanıyor).

### B · `hud.gd:163`
```gdscript
l.text = "REKOR!"
```
Rekor kırıldığında çakan etiket tr() ile sarılmadığı için, sözlükte "RECORD!"/"REKORD!"/"¡RÉCORD!" çevirileri hazır olmasına rağmen yabancı dilde "REKOR!" yazar.

### B · `hud.gd:132`
```gdscript
_mute_btn.text = _mute_glyph()
```
Ses düğmesinin metni kurulumda tr() ile yazılıyor ama basıldığında ham dizeyle üzerine yazılıyor; İngilizce arayüzde "SOUND" düğmesine basan oyuncunun düğmesi Türkçeye döner ve bir daha İngilizceye geri gelmez.

### B · `hud.gd:136`
```gdscript
return "SESSİZ" if _muted else "SES"
```
"SESSİZ" hiçbir dil tablosunda yok, bu yüzden sesi kapatan oyuncu beş dilin hepsinde Türkçe "SESSİZ" yazan bir düğme görür.

### E · `main.gd:613`
```gdscript
l.position = Vector2(0, _board_top - 98.0)   # _banner
```
Kilometre taşı/günlük afişi tahtanın 98 px üstünde 92 px yükseklikte duruyor, ZAMANA KARŞI sayaç etiketi ise 96 px üstünde 48 px yükseklikte (satır 1248) — ikisi de tam ortalı olduğundan süre modunda 128/256/512'ye ulaşınca afiş geri sayımın tam üstüne biner.

### E · `main.gd:1035` (olası)
```gdscript
nm.size = Vector2(sz.x - 170, 44)
```
Mod kartındaki ad etiketi yalnız 390 px ve kırpma yok; İspanyolca "MOVIMIENTOS CONTADOS" ya da Fransızca "CONTRE LA MONTRE" gibi uzun çeviriler 34 px yazıyla sağdaki tahta önizlemesinin altına taşar.

### E · `main.gd:870` (olası)
```gdscript
ll.text = "%d" % AuroraTheme.unlock_tile(i)
```
Kilitli tema kartında açılış sayısı (0,6) konumunda sağa dayalı çiziliyor, tema adı ise (16,8) konumunda 254 px genişlikte sola dayalı — "Coucher de soleil" gibi uzun çevirilerde ad ile sayı aynı satırda çakışır.

### E · `hud.gd:57` (olası)
```gdscript
_button("GERİ", Vector2(168, 300), Vector2(122, 84), func(): undo_pressed.emit())
```
Düğme 122 px genişliğinde ve _button'da ne clip_text ne autowrap_mode var; İspanyolca "DESHACER" 26 px yazıyla düğmeyi taşırıp 9 px yanındaki MOD düğmesinin üstüne sarkar.

### F · `main.gd:446`
```gdscript
func _on_new_game() -> void:
```
SAYILI HAMLE modunda hamle bütçesi bitip "YENİ OYUN"a basıldığında _moves_left sıfırlanmadığı için (yalnız _load_mode:937'de sıfırlanır) yeni oyunun İLK hamlesi anında "HAMLE BİTTİ" ekranını geri getirir; mod başka bir moda geçilene dek oynanamaz hâle gelir.

### F · `main.gd:484`
```gdscript
if _overlay: _overlay.queue_free(); _overlay = null
```
ZAMANA KARŞI modunda "SÜRE DOLDU" ekranı açıkken GERİ düğmesi hâlâ etkin olduğu için panel kapanır ama _timed_ended true kaldığından sayaç bir daha hiç işlemez — oyuncu süresiz bir süre modunda oynamaya devam eder.

### F · `main.gd:462`
```gdscript
if _timed:\n\t\t_time_left = _time_total\n\t\t_timed_ended = false
```
_on_new_game yalnız süre durumunu sıfırlıyor; ZİNCİR modunda büyütülmüş _target ve _zincir_basamak sıfırlanmadığı için "YENİ OYUN" boş bir tahtaya eski yükseltilmiş hedefle başlar ve taç efekti/kazanma koşulu yanlış eşikte çalışır.

### G · `main.gd:1163`
```gdscript
_ach_row(panel, y, "Tüm temaları aç", _best_tile >= 4096); y += 44
```
theme.gd artık 12 tema içeriyor ve en yüksek açılış eşiği "Altın" için 8192; 4096 eşiği katalogun gerisinde kaldığından oyuncu bir tema hâlâ kilitliyken "Tüm temaları aç" başarımını yeşil yanmış görür.

### G · `main.gd:1142` (olası)
```gdscript
_stat_row(panel, y, "Rekor 4×4", str(_sget("best_classic"))); y += 46
```
Katalog sekiz moda çıktı ve bunların altısı 4×4 (classic/blitz/blocks/hard/chain/moves) ama İstatistik yalnız üç rekor satırı gösteriyor; "Rekor 4×4" hangi modu kastettiğini söylemiyor ve beş modun rekoru kaydedildiği hâlde hiç görünmüyor.

### H · `board.gd:83` (olası)
```gdscript
func can_undo() -> bool:
```
scripts/ ağacında hiçbir yerden çağrılmıyor; GERİ düğmesi geri alınacak hamle yokken de tıklanabilir kalıyor ve oyuncu geri bildirim olarak yalnız hata sesi duyuyor.

### H · `main.gd:478`
```gdscript
get_tree().call_group("hud", "hint", tr("SERT MOD: geri alma yok"))
```
Depoda hiçbir düğüm "hud" grubuna eklenmiyor ve Hud sınıfının hint() işlevi yok, bu yüzden SERT modda GERİ'ye basan oyuncu hiçbir açıklama görmez — düğme sessizce hiçbir şey yapmaz.

### H · `main.gd:427`
```gdscript
get_tree().call_group("hud", "hint",  tr("ZİNCİR %d — yeni hedef %d") % [...])
```
Aynı ölü çağrı yolu: ZİNCİR modunda hedefe ulaşılıp hedef ikiye katlandığında oyuncuya yeni hedefin ne olduğu hiç bildirilmez, oyun sessizce devam eder.

---

## bibo-tumble — 21 bulgu (16 kesin)

### A · `main.gd:1617` ✅ DÜZELTİLDİ
```gdscript
var again := _panel_btn(tr("TMB_AGAIN"), Vector2(36.0, 150.0), Vector2(196.0, 66.0))
```
Metin yalnız _build_hud()'da (bir kez, _ready'den) yazılıyor ve düğme yerel değişkende tutulduğu için hiçbir yerden yeniden yazılamaz — ayarlardan dil değiştiren oyuncu sonuç kartında "TEKRAR"ı eski dilde görür.

### A · `main.gd:1619` ✅ DÜZELTİLDİ
```gdscript
_next_btn = _panel_btn(tr("TMB_NEXT"), Vector2(248.0, 150.0), Vector2(196.0, 66.0))
```
_refresh_panel_buttons() bu düğmenin yalnız visible/disabled alanlarını tazeliyor, .text'i hiç yazmıyor; dil değişince "SONRAKİ KURS" eski dilde kalır.

### A · `main.gd:445` ✅ DÜZELTİLDİ
```gdscript
gl.text = tr("REKOR")
```
Hayaletin 3B etiketi yalnız kurs yüklenirken bir kez yazılıyor; duraklatma → ayarlar yolundan dil değiştirilirse hayaletin üstündeki yazı kurs yeniden yüklenene kadar eski dilde kalır.

### B · `main.gd:1394` ✅ DÜZELTİLDİ
```gdscript
tr(String(COURSES[course_idx]["name"])), time_run, fails,
```
HUD'daki kurs adı: 320 parkurun 280'inin ui.csv'de karşılığı yok, İngilizce/Almanca oynayan oyuncu ekranın sol üstünde sürekli Türkçe ad görür (ör. "LUNAPARK UZUN ATLAYIŞ").

### B · `main.gd:459` ✅ DÜZELTİLDİ
```gdscript
_announce("%s\n%s" % [tr(String(def["name"])), tr(String(intro[course_idx % intro.size()]))], 1.6)
```
Kurs girişindeki büyük duyuruda da aynı çevrilmemiş 280 parkur adı ekranın ortasına Türkçe basılır.

### B · `main.gd:1406` ✅ DÜZELTİLDİ
```gdscript
_announce(tr("TAKLA! +%d") % (100 * _flips), 0.7)
```
"TAKLA! +%d" anahtarı locale/ui.csv'de yok; takla attığında her dilde ekranın ortasında Türkçe "TAKLA! +100" yazar.

### B · `main.gd:1412` ✅ DÜZELTİLDİ
```gdscript
_announce(tr("KURTARIŞ! Düşüş sayılmadı"), 1.0)
```
Anahtar ui.csv'de yok; kurtarış yapan yabancı oyuncu "KURTARIŞ! Düşüş sayılmadı" cümlesini Türkçe görür.

### B · `main.gd:1424` ✅ DÜZELTİLDİ
```gdscript
_announce(tr("CESARET +1"), 0.7)
```
Anahtar ui.csv'de yok; cesaret kazanma duyurusu her dilde Türkçe çıkar.

### B · `main.gd:933` (olası)
```gdscript
tm.text = "ON AIR"
```
Sahnedeki 3B tabelada İngilizce metin sabit; Türkçe arayüzde de İngilizce durur (TV şovu dekoru olduğu için kasıtlı olabilir).

### B · `mini_settings.gd:88` ✅ DÜZELTİLDİ
```gdscript
b.text = "%s: %s" % [caption, "AÇIK" if bool(SaveBus.get_value(key, true)) else "KAPALI"]
```
Ham Türkçe "AÇIK/KAPALI" ve 66-70. satırlardaki "MÜZİK/SFX/TİTREŞİM" tr() olmadan yazılıyor; dosya bugün ölü olduğu için ekrana çıkmıyor ama yeniden bağlanırsa her dilde Türkçe görünür.

### C · `main.gd:1396` ✅ DÜZELTİLDİ
```gdscript
("· %s" % best_medal) if best_medal != "" else ""]
```
HUD'a kaydedilen iç kimlik ("ALTIN"/"GÜMÜŞ"/"BRONZ") ham basılıyor; oysa aynı değer sonuç kartında tr(medal) ile çevriliyor — İngilizce arayüzde rekor satırı "BEST 12.4s · ALTIN" olur.

### C · `main.gd:1722` ✖ ÇÜRÜTÜLDÜ (ölçümle)
```gdscript
wt.text = ("▸D%d%s" if dw == _panel_world else "D%d%s") % [dw + 1, cup]
```
Sekmede dünyanın görünen adı yerine iç kısaltma yazılıyor: data/content/dunyalar.json'daki 32 "name" alanı ("ÇATILAR — GÜNDÜZ" vb.) scripts/ içinde hiç okunmuyor, üstelik "D" harfi Türkçe "Dünya"dan geliyor ve çevrilmiyor.

### E · `main.gd:1389` ✅ DÜZELTİLDİ
```gdscript
_brv_box.position = _bravado_label.position + Vector2(118.0, 3.0)
```
Yıldız satırı (3×24 + 2×4 = 80 px) etiketin üstüne SABİT 118 px ofsetle konuyor, ama boşluk çevrilen dizenin içine gömülü: Almanca "MUT            SALTO %d" karşılığında ilk kelime çok kısa olduğu için "SALTO" yıldızların altında kalır.

### E · `main.gd:1644` (olası)
```gdscript
var wt := _panel_btn("", Vector2(80.0 + float(t) * 78.0, 236.0), Vector2(70.0, 50.0))
```
Dünya sekmeleri 70 px geniş ve aralarında 8 px var; 1722'de yazılan "▸D32🏆" 26 punto + emoji yedek yazı tipiyle 70 px'i aşıyor ve Button'da ne clip_text ne autowrap_mode olduğu için düğme büyüyüp komşu sekmenin üstüne taşar.

### E · `main.gd:1619` ✅ DÜZELTİLDİ
```gdscript
_next_btn = _panel_btn(tr("TMB_NEXT"), Vector2(248.0, 150.0), Vector2(196.0, 66.0))
```
Düğme 196 px, panel 480 px ve x=248'de başlıyor; Fransızca "PARCOURS SUIVANT" / İspanyolca "SIGUIENTE PISTA" 26 puntoda sığmıyor, clip_text yok — metin düğmeyi büyütüp panel kenarına dayanır.

### F · `main.gd:1519`
```gdscript
_panel.visible = true
```
Sonuç kartı açılırken kabuğun duraklat düğmesi etkin kalıyor (main.gd'de _shell yalnız 314 ve 364'te kullanılıyor); oyuncu bitişten sonra duraklata basınca CanvasLayer 25'teki duraklatma paneli sonuç kartının üstüne biner ve ağaç durduğu için kartın TEKRAR/SONRAKİ düğmeleri de tepkisiz kalır.

### G · `main.gd:458`
```gdscript
var intro: Array = INTRO_LINES[clampi(course_idx / 10, 0, 3)]
```
INTRO_LINES katalogu 4 dünyada donmuş, oysa dunyalar.json'da 32 dünya var: 40. kurstan sonrasında (280 parkur) sunucu hep gece replikleri söyler — güpegündüz lunapark kursunda "IŞIKLAR YANDI, GECE BİZİM!" duyurusu çıkar.

### H · `character_rig.gd:2`
```gdscript
class_name CharacterRig
```
Dosyanın tamamı ölü: CharacterRig yalnız main.gd:834'teki bir YORUM satırında geçiyor (seyirci HumanRig'e taşınmış), attach/play/variant_for hiçbir yerden çağrılmıyor.

### H · `game_shell.gd:631` ✅ DÜZELTİLDİ
```gdscript
func _grow_touch(b: Button, st: StyleBoxFlat, size: Vector2) -> void:
```
Hiçbir yerden çağrılmıyor; dokunma hedefi büyütmesi artık _style_btn içine (satır 654-659) gömülü — buradaki TOUCH_MIN mantığını düzelten kişi düğme boyutlarının değişmediğini görür.

### H · `human_rig.gd:297`
```gdscript
func set_body_tint(c: Color) -> void:
```
Tüm depoda yalnız tanımı var, tek bir çağrısı yok — karakter/seyirci renklendirmesini buradan denemek sonuçsuz kalır.

### H · `mini_settings.gd:11`
```gdscript
static func attach(host: Node, font_path := "", gear_pos := Vector2(-1, -1)) -> MiniSettings:
```
Dosyanın tamamı ölü: MiniSettings adı scripts/, scenes/, tests/ ve project.godot içinde hiç geçmiyor (oyun GameShell kullanıyor) — buradaki ⚙ ayar panelini düzelten kişi ekranda hiçbir değişiklik göremez.

---

## okey-classic — 25 bulgu (24 kesin)

### B · `variants.gd:161` ✅ DÜZELTİLDİ
```gdscript
return "%s grubundan %d varyantta el kazan" % [onceki, GEREKEN_GALIBIYET]
```
Menüdeki kilit satırının içine giren metin ham Türkçe (grup adı da tr()'siz): İngilizce arayüzde "🔒 12 rule sets locked — TEMEL grubundan 2 varyantta el kazan" çıkar.

### B · `main.gd:371` ✅ DÜZELTİLDİ
```gdscript
var kim := tr("SENİN SIRAN") if game.turn == seat else "Bot %d oynuyor" % game.turn
```
Masanın sürekli görünen durum şeridi: sıra bottayken "Bot 2 oynuyor" ham Türkçe basılır, oyunun en çok okunan yazısı yabancı dilde Türkçe kalır.

### B · `main.gd:369` ✅ DÜZELTİLDİ
```gdscript
else ("berabere" if game.winner < 0 else "Bot %d" % game.winner))
```
El bitiş şeridinde kazanan adı ham basılıyor: "berabere" ve "Bot 2" çevrilmez, üstelik loc.gd'de "Bot %d kazandı" karşılığı zaten varken kullanılmıyor.

### B · `menu_view.gd:152` ✅ DÜZELTİLDİ
```gdscript
y = _picker(card, y, "BOT %d" % (b + 1), OkeyBot.LEVEL_NAMES, int(_levels[b]),
```
Zorluk adları bot.gd:25'teki ham Türkçe dizi ("Acemi","Kolay","Normal","Zor","Uzman") olarak basılıyor, tr()'den geçmiyor ve loc.gd'de karşılıkları da yok — beş dilde de Türkçe görünür.

### B · `player_plate.gd:63` ✅ DÜZELTİLDİ
```gdscript
_badge(Vector2(size.x - 92.0, 54.0), "PUAN %d" % score)
```
Karşı rakibin levhasındaki puan rozetinde "PUAN" ham Türkçe basılıyor; loc.gd'de "PUAN:" ile başlayan kural metinleri çevrili ama bu etiket sözlükte yok.

### B · `stats_view.gd:43` ✅ DÜZELTİLDİ
```gdscript
["Oynanan el", str(hands)],
```
İstatistik tablosunun 7 satırından üçü (43 "Oynanan el", 45 "En iyi puan", 46 "En uzun seri") ve 49'daki "%d dk" tr()'siz; hemen yanlarındaki satırlar tr() ile sarılı, yani tabloda yarısı çevrilmiş yarısı Türkçe görünür.

### B · `stats_view.gd:71`
```gdscript
tr("Sonraki taş skini «%s» — %d el sonra") % [ad, nxt - hands],
```
Kalıp tr()'den geçiyor ama içine konan skin adı (satır 67, ham `t["ad"]`) geçmiyor; menu_view.gd:199 aynı adı tr() ile basıyor, yani İngilizce ekranda "Next tile skin «Fildişi»" gibi karışık bir satır çıkar.

### B · `table_view.gd:391` ✅ DÜZELTİLDİ
```gdscript
[tr("İŞLE"), "", "isle"], ["GERİ AL", "", "geri_al"]]
```
Aynı dizideki üç kardeşi tr() ile sarılıyken GERİ AL ham bırakılmış (çevirisi loc.gd'de UNDO/ZURÜCK/DESHACER/ANNULER olarak VAR); 101 masasında geri alma düğmesi yabancı dilde Türkçe kalır.

### B · `table_view.gd:416`
```gdscript
b1.setup(Vector2(78.0, y), 38.0, tr("DİZ"), "otomatik", _font)
```
Klasik masada DİZ düğmesinin başlığı çevriliyor ama hemen altındaki alt yazı "otomatik" ham Türkçe kalıyor.

### B · `tutorial.gd:120`
```gdscript
draw_multiline_string(f, Vector2(bx + 20.0, by + 62.0), String(st["d"]),
```
Öğreticinin BAŞLIĞI 91. satırda tr()'den geçiyor ama AÇIKLAMA metinleri (STEPS "d", satır 34-43) hiç geçmiyor; İngilizce/Almanca/İspanyolca/Fransızca arayüzde ilk açılış öğreticisinin gövdesi tamamen Türkçe çıkar.

### B · `tutorial.gd:123`
```gdscript
var adim := "%d / %d  ·  devam için dokun" % [_i + 1, STEPS.size()]
```
Öğreticinin her adımında görünen ilerleme satırı tr()'siz; yandaki "ATLA ✕" düğmesi (satır 134) tr() ile sarılı olduğu hâlde bu satır Türkçe kalır.

### C · `main.gd:820` ✅ DÜZELTİLDİ
```gdscript
sb2.setup(_score_rows, game.scores, [tr("SEN"), "Bot 1", "Bot 2", "Bot 3"],
```
Çetele sütun başlıkları koltuk numarası; masadaki botların botlar.json'daki gerçek adları burada da kullanılmıyor ve "Bot 1/2/3" tr()'den de geçmiyor.

### C · `table_view.gd:290` ✅ DÜZELTİLDİ
```gdscript
pl.setup(places[i][0] as Vector2, int(places[i][1]), "Bot %d" % p,
```
Levhaya koltuk numarası basılıyor; oysa data/content/botlar.json'daki görünen adlar ("Kartal", "Sabırlı Nedim", "Şimşek") main.gd:165'te bot.kisilik'e yükleniyor ve hiç ekrana gitmiyor — oyuncu rakiplerini ayırt edemez.

### D · `main.gd:292` ✅ DÜZELTİLDİ
```gdscript
pm.show_scores.connect(func() -> void: show_scoreboard())
```
Duraklatma katmanı 30, çetele 25 / istatistik 26 / künye 26 — üçü de duraklatma panelinin ARKASINDA açılır; oyuncu ÇETELE, İSTATİSTİK ve KÜNYE düğmelerine basınca hiçbir şey olmaz (komşu ANA MENÜ düğmesi _close_pause() çağırıyor, bu üçü çağırmıyor).

### E · `pause_menu.gd:91` ✅ DÜZELTİLDİ
```gdscript
_panel.queue_free()
```
Ses düğmesine her basışta _build() yeni bir tam ekran karartma (ColorRect, alfa 0.76) ekliyor ama eskisi hiç silinmiyor — yalnız _panel siliniyor; oyuncu SES'e üç kez basınca masa neredeyse simsiyah olur.

### E · `round_button.gd:61` ✅ DÜZELTİLDİ
```gdscript
draw_string(f, Vector2(c.x - w * 0.5, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
```
Yazı 80 px çaplı daireye ortalanıyor, ne sarılıyor ne kırpılıyor: "OPEN WITH RUNS" / "MIT REIHEN ÖFFNEN" / "OUVRIR AVEC DES SUITES" düğmeden taşar ve merkezleri 94 px arayla duran komşu düğmenin yazısıyla çakışır (Türkçede "SERİ AÇ" sığdığı için görünmez).

### F · `main.gd:228` (olası)
```gdscript
pb.pressed.connect(_open_pause)
```
Duraklat düğmesi el bittikten sonra da etkin kalıyor; _on_hand_end 2,6 sn sonra çeteleyi katman 25'te açtığı için o aralıkta duraklatmaya basan oyuncu katman 30'daki menüyü görür ve çetele arkasında görünmez kalır.

### G · `project.godot:16` ✅ DÜZELTİLDİ
```gdscript
config/description="Offline Türk Okeyi — Normal Okey ve 101 Okey, ... dört zorluk seviyesi."
```
Açıklama katalogun gerisinde: data/content/varyantlar.json'da 2 değil 16 kural seti var ve bot.gd:25'te 4 değil 5 zorluk kademesi var (Acemi/Kolay/Normal/Zor/Uzman).

### G · `skins.gd:19` ✅ DÜZELTİLDİ
```gdscript
{"id": "masa_t00_koyu", "ad": "Klasik Yeşil", "felt": "#562020", "rail": "#280A0A",
```
Masa skini adları renkleriyle tutmuyor: "Klasik Yeşil" koyu KIRMIZI (#562020), "Zümrüt" zeytin yeşili-sarı (#9E9E62), "Nar" yeşil (#20563B), "Kiraz" mor (#3B2056); ayrıca vurgu renkleri altın yerine camgöbeği/macenta (#70F9F9, #F970F9) — oyuncu menüde seçtiği rengi masada göremez.

### H · `tile.gd:63`
```gdscript
func label() -> String:
```
Taşın okunur adını ("kırmızı 7") üreten tek işlev hiçbir yerden çağrılmıyor; loc.gd'deki "kırmızı/sarı/mavi/siyah" çevirileri de bu yüzden hiç kullanılmıyor.

### H · `main.gd:50`
```gdscript
var mi: int = int(SaveBus.get_value("okey_masa", 0)) if has_node("/root/SaveBus") else 0
```
"okey_masa" tüm depoda yalnız BURADA okunuyor, hiçbir yerde yazılmıyor (menüde masa seçici yok): data/content/masalar.json'daki 8 masanın 7'si ve 24 botun 18'i oyuna hiç çıkmıyor, oyuncu hep masa_0 kadrosuyla oynar.

### H · `skins.gd:216`
```gdscript
static func unlocked_tables(hands_played: int) -> Array:
```
unlocked_tables ve unlocked_tiles (219) hiçbir yerden çağrılmıyor; menu_view.gd:165 ve 198 kilit hesabını satır içinde tekrar yazıyor, yani bu iki işlevi düzeltmek menüyü etkilemez.

### H · `avatar_view.gd:16`
```gdscript
func setup(at: Vector2, tone_: String, who_: String, tiles_: int, active_: bool,
```
AvatarView sınıfı (rakip portresi + ad) hiçbir yerden new()'lenmiyor; masada PlayerPlate kullanılıyor — buraya yazılacak bir düzeltme ekranda hiçbir şey değiştirmez.

### H · `indicator_stand.gd:1`
```gdscript
class_name IndicatorStand
```
"Gösterge kaidesi" widget'ı hiçbir yerden örneklenmiyor; table_view.gd:183 göstergeyi kaidesiz çiziyor, yani bu dosyadaki çizim koduna dokunmak ekranı değiştirmez.

### H · `table_view.gd:15`
```gdscript
signal stock_clicked()
```
Bu sinyal hiç emit edilmiyor ve hiçbir yere bağlı değil; yığından çekme main.gd:684'te ekran MERKEZİNE 90 px yarıçaplı bir daireyle yapılıyor, oysa deste merkezin 140 px SOLUNA çiziliyor — oyuncu görünen desteye dokununca çoğunlukla hiçbir şey olmaz, boş çuhaya dokununca taş çeker.

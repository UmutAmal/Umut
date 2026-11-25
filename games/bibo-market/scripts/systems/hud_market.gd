extends CanvasLayer
class_name HudMarket
## Portrait merge HUD: goal, score, spawn button, merge toasts, win panel.

const FONT_PATH := "res://assets/fonts/baloo2/Baloo2[wght].ttf" # Market's cozy face

## ── İLK OTURUM REHBERİ ─────────────────────────────────────────────────────
##
## ÖLÇÜLDÜ (2026-09-25, emülatör, temiz kurulum, 60 sn kare dizisi): OYNA'ya
## basıldı ve hiçbir şeye dokunulmadı. **Yirmi karenin yirmisi de birebir
## aynı.** Ekranda dağınık sekiz ürün, dört renkli düğme ve "8 ürün birleştir
## %0" yazan bir görev satırı var — ama oyunun TEK fiilini ("aynı iki ürünü
## üst üste sürükle") söyleyen hiçbir şey yok.
##
## Birleştirme oyunlarında bu fiil öğrenilmeden hiçbir şey olmaz; Merge
## Dragons ve Travel Town ilk oturumu elle tutarak geçirir. Görev satırı
## HEDEF söyler, YÖNTEM söylemez.
##
## night-hunt (§74) ve bibo-tumble ile aynı desen: ilk birleştirmede söner,
## sönünce kayda yazılır, kullanılmazsa süre dolunca kendiliğinden gider.
const REHBER_ANAHTAR := "mkt_birlestirme_ogrenildi"
const REHBER_SURE := 25.0

var _rehber: Label = null
var _rehber_sayac := 0.0

var _goal: Label
var _score: Label
var _toast: Label
var _panel: Panel
var _win_label: Label
var _font: Font
var _toast_t := 0.0
var _sell_btn: Button
## ── EKONOMİ VE GÖREV SATIRI (denetimde eksik bulundu) ──────────────────────
## Ekonomi modülü yazılmış ve test edilmişti ama HUD'da `eko`, `enerji`,
## `elmas`, `malzeme` kelimelerinin hiçbiri geçmiyordu: oyuncu enerjisini de
## paralarını da HİÇ göremiyordu. Yazılmış ama görünmeyen sistem, yazılmamış
## sistemle aynı şeydir — hatta daha kötüsüdür, çünkü bitmiş sanılır.
var _eko_satir: Label
var _gorev: Label
var _gorev_cubuk: ProgressBar
var _enerji_btn: Button
var _hak_btn: Button

func _ready() -> void:
	add_to_group("hud")
	if ResourceLoader.exists(FONT_PATH):
		_font = load(FONT_PATH)
	# ── SATIR ARALIĞI: ETİKETLER BİTİŞİKTİ, PANELLERİ ÜST ÜSTE BİNİYORDU ─────
	#
	# `_goal` y=18 ve punto 38 → satır yüksekliği ~46 px, yani 64'te bitiyor.
	# `_score` de tam 64'te başlıyordu: aralarında SIFIR boşluk. Etiketlerin
	# kendi arka planı yok ama HUD kabuğu her satırın arkasına dolgulu bir panel
	# çiziyor; dolgu kadar üst üste biniyorlar ve ekranda "GÜN 1 — MÜŞTERİ 0/5"
	# paneli alttaki satırın başını kapatıyordu.
	#
	# Aralık satır yüksekliğine göre veriliyor, göz kararıyla değil:
	# 38 punto ≈ 46 px + 12 px dolgu payı → 76. 30 punto ≈ 36 px + 12 → 124.
	# YAZI RENKLERİ AÇIK OLDU: eskiden hedef satırı KOYU (#10141F) idi ve
	# `HudBackdrop` kuralı gereği arkasına BEYAZ plaka doğuyordu; hemen altındaki
	# skor satırı ise açık sayıldığı için SİYAH plaka alıyordu. İki plaka hem
	# çakışıyor hem de biri beyaz biri siyah olduğu için kadrajda iki ayrı nesne
	# gibi duruyordu. Tek koyu plaka + açık yazı: hem çakışma biter hem HUD tek
	# bir blok gibi okunur.
	_goal = _label(Vector2(24.0, 18.0), 38, Color("#FFF2D8"))
	_score = _label(Vector2(24.0, 76.0), 30, Color("#FFD9A0"))
	_toast = _label(Vector2(24.0, 124.0), 30, Color("#FF6B57"))
	# ENERJİ + ÜÇ PARA tek satırda: dört ayrı sayıya dört ayrı satır vermek
	# HUD'u sayı duvarına çevirir. Simgeler ayrımı zaten taşıyor.
	# 172: `_toast` y=124 + 30 punto satır yüksekliği (~36) + 12 dolgu.
	# 168 kullanılırsa toast'un plakasıyla 4 px binişiyor.
	_eko_satir = _label(Vector2(24.0, 172.0), 26, Color("#BFE8FF"))
	# GÖREV: metin + çubuk. Çubuk şart — "bitmeyecek" hissi ilerlemenin
	# GÖRÜNMESİNDEN doğar, sayı okumaktan değil.
	_gorev = _label(Vector2(24.0, 210.0), 24, Color("#FFE2A8"))
	# ── ÇUBUĞUN YERİ YAZININ GERÇEK BOYUNDAN GELİR ─────────────────────────
	# Çubuk y=240'a SABİT konmuştu; görev yazısı y=210'da ve 24 punto.
	# "24 punto ≈ 30 px" varsayımı yanlış: Baloo 2'nin satır yüksekliği daha
	# büyük ve yazı 240'ı geçiyor. Cihazda ölçüldü (Android 16): ilerleme
	# çubuğu "Merge 8 items 0%" satırının ALT YARISININ üstüne biniyordu.
	# Yazı tipinden ölçmek dile ve yazı tipine göre kendiliğinden doğru kalır.
	var _gf: Font = _font if _font else ThemeDB.fallback_font
	var _gh: float = maxf(30.0, _gf.get_height(24))
	_gorev_cubuk = ProgressBar.new()
	_gorev_cubuk.position = Vector2(24.0, 210.0 + _gh + 6.0)
	_gorev_cubuk.custom_minimum_size = Vector2(320.0, 16.0)
	_gorev_cubuk.max_value = 1.0
	_gorev_cubuk.show_percentage = false
	# ── ÇUBUK KİT DİLİNE BAĞLANDI (2026-10-09) ────────────────────────────
	# Elle kurulmuş iki StyleBoxFlat idi. Kit'e bağlanmamasının sebebi
	# ölçülmüştü: `panel_style` içerik payı 12 veriyor ve 16 px'lik çubukta
	# dolgu katmanını eziyordu. Kit'e `apply_bar()` eklendi — pay sıfır,
	# gölge kapalı, yuvarlaklık YÜKSEKLİKTEN (hap biçimi).
	UiKit.apply_bar(_gorev_cubuk, Color(0.10, 0.08, 0.06, 0.85),
		Color("#FFC857"), 16.0)
	add_child(_gorev_cubuk)

	var spawn := Button.new()
	spawn.text = tr("+ SANDIK")
	spawn.position = Vector2(250.0, 1130.0)
	spawn.custom_minimum_size = Vector2(220.0, 84.0)
	# ── İKİ KUSUR BİRDEN, İKİSİ DE ÖLÇÜLDÜ ────────────────────────────────
	#
	# 1. BASIŞIN GÖRSEL KARŞILIĞI YOKTU: `normal` ve `pressed` AYNI
	#    StyleBox'tı (`sst` iki kez verilmişti) ve bu düğmede `_action_btn`in
	#    ölçek animasyonu da yok. Yani oyuncu basınca ekranda HİÇBİR ŞEY
	#    değişmiyordu. Sessiz kusur: hata yok, test yok.
	# 2. YAZI KONTRASTI SINIFTA KALIYORDU: #FFFFFF yazı #FF6B57 zeminde
	#    ÖLÇÜLDÜ 2,80:1 (WCAG AA eşiği 4,5:1). Kitin "primary" tonu yazıyı
	#    #1A1024 yapıyor → aynı zeminde 6,55:1, basılı hâlde bile 5,85:1.
	#
	# Kit ikisini birden çözüyor: gerçek basılı durum (dudak yutulması +
	# içerik kayması + yaylanarak dönüş + parlama) ve geçen kontrast.
	UiKit.apply_button(spawn, Color("#FF6B57"), "primary", _font, 30)
	add_child(spawn)
	_eko_dugmeleri()
	spawn.pressed.connect(func() -> void:
		var w := _world()
		if w:
			w.spawn_requested())   # BEDELLİ: sandığın hakkını harcar

	_rehberi_kur()
	_sell_btn = _action_btn(tr("SAT"), Vector2(40.0, 1130.0), Color("#8FBF5A"))
	_sell_btn.visible = false
	_sell_btn.pressed.connect(func() -> void:
		var w := _world()
		if w:
			w.sell_selected())
	var album_btn := _action_btn(tr("ALBÜM"), Vector2(500.0, 1130.0), Color("#57A8C8"))
	album_btn.pressed.connect(func() -> void:
		var w := _world()
		if w:
			w.show_album())

	_panel = Panel.new()
	_panel.visible = false
	_panel.position = Vector2(110.0, 480.0)
	_panel.custom_minimum_size = Vector2(500.0, 260.0)
	# ── GÜN SONU PANELİ GODOT VARSAYILAN TEMASINDAYDI ─────────────────────
	#
	# Bu panel ve düğmesi hiçbir stylebox almıyordu, yani oyuncu gün sonunda
	# motorun gri varsayılan panelini ve gri varsayılan düğmesini görüyordu —
	# oyunun geri kalanıyla hiç ilgisi olmayan bir kutu. Kusur SESSİZ: hata
	# yok, test yok, yalnız o ekrana gelindiğinde görünüyor. (Aynı desen
	# `hud_dash.gd:163-176`'da da var ama orası ÖLÜ kod; burası CANLI —
	# `main.gd:3700` `show_day_done` çağırıyor.)
	UiKit.apply_panel(_panel, Color(0.10, 0.08, 0.16, 0.96), "panel")
	add_child(_panel)
	_win_label = _label(Vector2(40.0, 30.0), 40, Color("#FF6B57"), _panel)
	var next := Button.new()
	next.text = tr("YENİ GÜN")
	next.position = Vector2(150.0, 150.0)
	next.custom_minimum_size = Vector2(200.0, 70.0)
	UiKit.apply_button(next, Color("#FFC857"), "primary", _font, 30)
	_panel.add_child(next)
	next.pressed.connect(func() -> void:
		_panel.visible = false
		var w := _world()
		if w:
			w.next_day())
	# HUD okumaları dünyanın üstünde zeminsiz duruyordu (ölçüldü: 1.0–1.9:1).
	# HEDEF + SKOR TEK PLAKA PAYLAŞIR; toast ayrı kalır çünkü gelip gidiyor ve
	# ortak dikdörtgene katılsaydı plaka her mesajda zıplardı.
	HudBackdrop.attach_group(self, [_goal, _score])
	HudBackdrop.attach(self, _toast)
	# ── YENİ OKUMALAR DA ZEMİNE BAĞLANIR (denetimde eksik bulundu) ────────
	# `_eko_satir` (#BFE8FF) ve `_gorev` (#FFE2A8) çok açık renkler ve
	# doğrudan canlı 3B dükkânın üstünde duruyor. `hud_backdrop.gd` başlığı
	# tam bu durumu ölçüp belgelemiş: zeminsiz açık yazı 1.0:1–1.9:1
	# kontrast veriyor, WCAG AA eşiği 4.5:1. Bağlanmazsa bugün eklenen iki
	# okuma, daha önce ÖLÇÜLÜP DÜZELTİLMİŞ bir kusuru geri getirir.
	HudBackdrop.attach_group(self, [_eko_satir, _gorev, _gorev_cubuk])

func _action_btn(text: String, pos: Vector2, col: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = Vector2(180.0, 84.0)
	# ── KİT DİLİ: BASILI DURUM + GEÇEN KONTRAST ───────────────────────────
	#
	# Eskiden `normal` ve `pressed` AYNI StyleBox'tı; basışın tek karşılığı
	# aşağıdaki yerel ölçek animasyonuydu. Yazı #FFFFFF'ti ve ÖLÇÜLDÜ:
	#   SAT #8FBF5A 2,15:1 · ALBÜM #57A8C8 2,68:1 · ⚡ELMAS #7FC8F5 1,83:1
	# (gerekli 4,5:1). Bu üç düğme oynanış karesinde sonda tarafından
	# ölçüldü — menüyü değil OYUNU ölçmeye başlayınca ortaya çıktılar.
	# Kitin "primary" tonuyla yazı #1A1024 olur: sırasıyla 8,54 · 6,86 ·
	# 10,04:1; en kötü durumda (basılı + koyulaşmış zemin) 6,10:1.
	#
	# YEREL ÖLÇEK ANİMASYONU KALDIRILDI — kitin basış zanaatı zaten ölçek +
	# konum + parlama yapıyor; ikisi üst üste binince düğme iki ayrı tween
	# tarafından çekiştiriliyor. Aynı çakışma bibo-tumble'da da bulunmuştu.
	UiKit.apply_button(b, col, "primary", _font, 30)
	add_child(b)
	return b

func _label(pos: Vector2, size: int, color: Color, parent: Node = null) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	(parent if parent else self).add_child(l)
	return l

func _world() -> Node:
	return get_tree().get_first_node_in_group("world")

## Ekonomi düğmeleri en alta, sandığın yanına. Nadir kullanılan eylemler
## başparmağın yolunda durmamalı ama saklı da olmamalı.
func _eko_dugmeleri() -> void:
	# ── ÇAKIŞMA DÜZELTİLDİ (denetimde ölçüldü) ────────────────────────────
	# İki düğme de y=1130'daydı ve var olan düğmelerin ALTINDA kalıyordu:
	#   ⚡ELMAS 24-204  ·  SAT 40-220   → %91 örtüşme
	#   🧱HAK  496-676  ·  ALBÜM 500-680 → %98 örtüşme
	# Godot girdiyi ters çizim sırasında yayar; SAT ve ALBÜM sonra
	# eklendiği için ÜSTTE kalıp tıklamayı yiyorlardı. Sonuç:
	# `malzemeyle_hak()` pratikte hiç çağrılamıyordu — yani malzemenin
	# TEK gideri çalışmıyordu ve "gideri olmayan para" durumuna düşmüştü.
	# Ekonomi düğmeleri kendi satırına (y=1032) alındı.
	_enerji_btn = _action_btn(tr("MKT_BTN_GEM"), Vector2(24.0, 1032.0), Color("#7FC8F5"))
	_enerji_btn.pressed.connect(func() -> void:
		var w := _world()
		if w != null:
			w.elmasla_enerji())
	_hak_btn = _action_btn(tr("MKT_BTN_CLAIM"), Vector2(516.0, 1032.0), Color("#8FBF5A"))
	_hak_btn.pressed.connect(func() -> void:
		var w := _world()
		if w != null:
			w.malzemeyle_hak())


func _process(delta: float) -> void:
	if _rehber != null and _rehber_sayac > 0.0:
		_rehber_sayac -= delta
		if _rehber_sayac <= 0.0:
			_rehberi_bitir(false)
	if _sell_btn:
		var w := _world()
		_sell_btn.visible = w != null and w.selected >= 0 \
			and w.grid[w.selected] != null and not w.grid[w.selected].has("gen")
	var w := _world()
	if w == null:
		return
	_goal.text = tr("MKT_GOAL") % [w.day, w.served, w.day_target]
	# ── PUAN HUD'A BAĞLANDI (2026-11-08) ──────────────────────────────────
	# `main.gd:856 var score` kombo çarpanıyla birikiyor (`:2639` ve `:3850`)
	# ama HİÇBİR YER OKUMUYORDU — `tools/qa/olu_deger.py` ölü değer saydı.
	# Üstelik bu satırın anahtarı `MKT_SCORE` adını taşıyor ve puan dışında
	# her şeyi gösteriyordu: para, hamle, kademe. Birleştirme oyununun
	# merkezî ödülü ekranda yoktu; kombo çarpanının (`:2628` künyesi, bir kez
	# zaten onarılmış) oyuncuya dönen bir karşılığı da olmuyordu.
	_score.text = tr("MKT_SCORE") % [w.score, w.total_coins, w.moves, w.best_tier + 1]
	_eko_guncelle(w)
	if _toast_t > 0.0:
		_toast_t -= delta
		if _toast_t <= 0.0:
			_toast.text = ""

## ── EKONOMİ SATIRI ────────────────────────────────────────────────────────
##
## GERİ SAYIM BURADA HESAPLANMAZ, OKUNUR — ve bir tuzağı var:
## `Ekonomi.sonraki_enerjiye()` içinde `enerji()` çağırıyor, o da çevrimdışı
## dolumu uygular ve KAYIT YAZABİLİR. HUD saniyede 60 kez çağırırsa saniyede
## 60 tam dosya yazımı olur (mobilde takılma + flash aşınması). Çekirdek
## tarafında gereksiz yazma engellendi; burada da saniyede birden sık
## okumuyoruz. İki kat koruma, çünkü bu kusur sessizdir.
var _eko_t := 0.0
var _enerji_kesit := 0
var _sonraki_kesit := 0.0

func _eko_guncelle(w: Node) -> void:
	if w.get("eko") == null:
		return
	var e = w.eko
	_eko_t -= get_process_delta_time()
	if _eko_t <= 0.0:
		_eko_t = 1.0
		_enerji_kesit = int(e.enerji())
		_sonraki_kesit = float(e.sonraki_enerjiye())
	var ek := ""
	if _enerji_kesit < 100:
		ek = "  (%d sn)" % int(ceil(_sonraki_kesit))
	_eko_satir.text = "⚡ %d/100%s    💎 %d    🧱 %d" % [
		_enerji_kesit, ek, int(e.para("elmas")), int(e.para("malzeme"))]

	# GÖREV ZİNCİRİ
	if w.get("gorev") == null:
		return
	var g = w.gorev
	var t: Dictionary = g.etkin()
	if t.is_empty():
		return
	var oran: float = g.oran()
	# GÖREV ADI ÇEVRİLİR. Ham hâliyle yazılıyordu; `ui.csv`de karşılığı ZATEN
	# VARDI ("8 ürün birleştir" → "Merge 8 items") ama `tr()`den geçmediği için
	# hiç kullanılmıyordu. İngilizce cihazda görev satırı Türkçe kalıyordu
	# (2026-08-31, emülatörde görüldü). Etiket `Label` değil `_label()` ile
	# kurulmuş bir `Label` — ama metin ÇALIŞMA ANINDA veriden geliyor, yani
	# Godot'un kendi çevirisi de devreye giremez.
	_gorev.text = "%s  %d%%" % [tr(String(t.get("ad", ""))), int(oran * 100.0)]
	_gorev_cubuk.value = oran


func flash_merge(item_name: String) -> void:
	_toast.text = "%s!" % tr(item_name).to_upper()   # sabit mesajlar tek kapıdan çevrilir
	_toast_t = 1.2

func show_day_done(day: int, coins: int) -> void:
	_win_label.text = tr("MKT_DAY_DONE") % [day, coins]
	_panel.visible = true
	_panel.pivot_offset = _panel.custom_minimum_size * 0.5
	_panel.scale = Vector2(0.85, 0.85)
	_panel.modulate.a = 0.0
	var ptw := _panel.create_tween()
	ptw.set_parallel(true)
	ptw.tween_property(_panel, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
	ptw.tween_property(_panel, "modulate:a", 1.0, Hareket.sure("belirme")) \
		.set_trans(Hareket.gecis("belirme")).set_ease(Hareket.yumusama("belirme"))



## ── REHBER ─────────────────────────────────────────────────────────────────

func _rehberi_kur() -> void:
	if bool(SaveBus.get_value(REHBER_ANAHTAR, false)):
		return
	var en: float = get_viewport().get_visible_rect().size.x
	if en <= 1.0:
		en = 720.0
	_rehber = Label.new()
	_rehber.text = tr("MKT_TIP_MERGE")
	# ── KONUM SAYIYLA DEĞİL BLOKTAN TÜRETİLDİ ──────────────────────────────
	# İlk denemede y=196 yazdım ve cihazda bakınca gördüm: yazı ikinci HUD
	# plakasının ("8 ürün birleştir %0") TAM ÜSTÜNE bindi. Plaka bloğu
	# `_eko_satir` (172) + `_gorev` (210) + ilerleme çubuğu (≈246+16) ile
	# ~262'de bitiyor; 196 onun ortasıydı. Sabit sayı yerine bloğun altından
	# türetiliyor — satır eklenirse kendiliğinden aşağı kayar.
	# ── ŞERİT AŞAĞI ALINDI — MÜŞTERİLERİ KARARTIYORDU (ölçüldü) ───────────
	# Eski yer `_blok_alt + 30` ≈ satır 292-344 idi ve müşteri sırası tam
	# orada duruyor (251-428). `tools/qa/gorunurluk.py` farkı ölçtü:
	#   HUD görünürken  müşteri 11.065 px · ort. parlaklık 0,405
	#   HUD gizliyken   müşteri 13.268 px · ort. parlaklık 0,655
	# Yani HUD plakaları karakterlerin %17'sini örtüyor ve kalanı **%38
	# karartıyor** — yarı saydam koyu plaka tam üstlerine düşüyordu.
	# Uzun süre bunu AYDINLATMA sorunu sandım ve beş deneme boşa gitti;
	# karakterler zaten parlak (0,655), üstleri kapalıydı.
	#
	# Yeni yer tahtanın ALTINDAKİ boş zemin şeridi. İpucu zaten birleştirmeyle
	# ilgili: tahtanın yanında durması hem doğru hem serbest alan.
	# Düğme satırından TÜRETİLİR ki satır taşınırsa şerit de taşınsın.
	var _dugme_ust: float = _enerji_btn.position.y if _enerji_btn != null else 1032.0
	_rehber.position = Vector2(0.0, _dugme_ust - 68.0)
	_rehber.size = Vector2(en, 52.0)
	_rehber.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rehber.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	_rehber.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
	# Ahşap dükkân zemini açık: konturusuz beyaz yazı orada kayboluyor.
	_rehber.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_rehber.add_theme_constant_override("outline_size", 6)
	_rehber.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rehber)
	# Yazı canlı 3B dükkânın üstünde; ahşap zemin açık renkli. Diğer HUD
	# okumalarıyla aynı plaka dili kullanılıyor, kontrast tartışması bitiyor.
	HudBackdrop.attach(self, _rehber, 0.72, Vector2(10.0, 6.0))
	_rehber_sayac = REHBER_SURE


## `main.gd` ilk başarılı birleştirmede çağırır.
func rehber_ogrenildi() -> void:
	_rehberi_bitir(true)


func _rehberi_bitir(ogrenildi: bool) -> void:
	if _rehber == null:
		return
	if ogrenildi:
		# SÜRE DOLMASI ÖĞRENMEK DEĞİLDİR: yalnız gerçekten birleştirdiyse
		# kayda yazılır, yoksa oyuncu bir dahaki açılışta yine görür.
		SaveBus.set_value(REHBER_ANAHTAR, true)
		SaveBus.save_state()
	var l := _rehber
	_rehber = null
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 0.0, Hareket.sure("solma")) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
	tw.tween_callback(l.queue_free)

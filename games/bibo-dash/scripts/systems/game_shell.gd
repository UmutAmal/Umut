class_name GameShell
extends CanvasLayer

## YÜZ TEMADAN: üretilen `assets/tema.tres` artık `default_font`
## taşıyor (tools/qa/tema.py → `YUZ_ACIK`). Her etikette yüzü tek tek
## uygulamak gereksizdi; depoda 85 böyle çağrı vardı ve hepsi AYNI
## yüzü yeniden uyguluyordu. Kanıt: night-hunt yüzü projede
## tanımlıyor ve `font_override` sayısı SIFIR. bibo-tumble'da
## piksel-nötr doğrulandı (19/19 test · 2/2 görsel sahne 0 fark).

const SAFE_AREA := preload("res://addons/umuty_engine/scripts/safe_area.gd")

## ── ÇENTİK / ANA EKRAN ÇUBUĞU PAYI (sol, üst, sağ, alt — tuval birimi) ─────
## `_ready`de bir kez okunur; menü ve duraklat düğmesi bunu kullanır.
## iPhone 18 Pro / iOS 27'de ölçülen değerler:
##   dikey  → üst 111.0, alt 60.9   (bibo-dash, bibo-market)
##   yatay  → sol/sağ 111.0, alt 35.8   (bibo-bash, bibo-tumble)
## Çentiksiz cihazda dördü de 0 ve yerleşim birebir eskisi gibi kalır.
var _pay := Vector4.ZERO

## Yazı tipi klasör adı → eserin GERÇEK adı. Atıfta ad doğru yazılmalı.
const ADLAR := {
	"bangers": "Bangers", "baloo2": "Baloo 2", "lilitaone": "Lilita One",
	"titanone": "Titan One", "sora": "Sora", "spacegrotesk": "Space Grotesk",
}
## DÖRT OYUNUN ORTAK KABUĞU (FAZ K): ana menü + gerçek ayarlar ekranı (ses
## SEVİYELERİ, dil, titreşim, veri sıfırlama) + pause + oyun içi KREDİLER
## (CC-BY atıfları = lisans yükümlülüğü). Host oyuna cfg ile giydirilir:
##   GameShell.attach(host, {
##     "title": "BIBO TUMBLE", "subtitle": "...", "accent": Color(...),
##     "font": "res://...ttf", "on_play": Callable, "on_restart": Callable,
##     "extra_buttons": [{"label": "...", "cb": Callable}],
##     "stats": Callable -> String, "credits_extra": String })
## SaveBus anahtarları: music_vol / sfx_vol (0-1), haptic_on, locale.

const LOCALES := [["tr", "Türkçe"], ["en", "English"], ["de", "Deutsch"],
	["es", "Español"], ["fr", "Français"]]

var _cfg: Dictionary
var _font: Font
## Yapılandırma okunana kadarki yer tutucu; `_kur` içinde hemen
## `vurgu` rolüyle değiştirilir (statik `UiKit.palet` üye başlatma
## anında henüz atanmamış olabilir, bu yüzden burada sabit durur).
var _accent := Color("#FFC857")
var _menu: Control
var _settings: Control
var _credits: Control
var _pause_panel: Control
var _pause_btn: Button
var _stats_label: Label
var _menu_music: AudioStreamPlayer

## QA: menüyü kapatıp oyunu başlat — OYNA düğmesinin yaptığının aynısı.
##
## NEDEN VAR: `tools/qa/visual.py` referans kareleri MENÜYÜ yakalıyordu.
## Beş 3B oyunun beşinde de referans ana menü karesiydi; oyun ekranı görsel
## regresyon kapsamının TAMAMEN DIŞINDAYDI. Menü arkasından sızan 3B sahne
## sayesinde kısmi fark üretiyordu, o kadar — yani "görsel regresyonu yakalar"
## denen katman asıl oynanışı hiç korumuyordu.
##
## Bu yöntem yalnız `QA_PLAY` ortam değişkeni ayarlıyken çağrılır
## (bkz. tools/qa/shoot.gd). Normal oyunda hiçbir yerden çağrılmaz.
func qa_play() -> void:
	get_tree().paused = false
	hide_menu()
	var cb := _cfg.get("on_play") as Callable
	if cb.is_valid():
		cb.call()


## QA: KODLA KURULAN EKRANI AÇ — görsel regresyon kapsamı için.
##
## NEDEN VAR (2026-10-31): `docs/qa/baselines/` altında 64 referans vardı ve
## 57'si tek oyunun (card-royale) masalarıydı, 7'si yedi oyunun TEK ana
## karesiydi. **Ayarlar · duraklat · sonuç · dükkân ekranlarının tabanı sekiz
## oyunun sekizinde de YOKTU** — yani ayarlar paneli baştan aşağı bozulsa
## görsel kapı yeşil kalırdı. Beş dilde çekilen turlar da ana ekranları
## yakalıyor, bu dört ekranı değil.
##
## Bu ekranlar `.tscn` değil, kodla kuruluyor; `QA_SCENE` ile yüklenemezler.
## Çözüm `qa_play()`/`qa_dismiss()` ile aynı desen: `tools/qa/shoot.gd`
## ağaçta `qa_ekran` YÖNTEMİ olan düğümü arar (sınıf adına göre değil —
## `GameShell` her oyunda ayrı bir kopya).
##
## DÖNÜŞ: ekran gerçekten açıldıysa true. Tanımadığı ad için false döner ve
## `shoot.gd` aramaya devam eder; hiçbir düğüm açamazsa yakalama çıkış kodu
## 3 ile DÜŞER — sessizce ana kareyi kaydedip "✓" demek, bu deponun en
## pahalı tuzağı (bkz. docs/KALAN_ISLER.md "boş kare tuzağı").
##
## Normal oyunda hiçbir yerden çağrılmaz.
func qa_ekran(ad: String) -> bool:
	match ad:
		"ayarlar":
			if _settings == null:
				return false
			get_tree().paused = false
			if _menu != null:
				_menu.visible = false
			if _pause_panel != null:
				_pause_panel.visible = false
			if _credits != null:
				_credits.visible = false
			_settings.visible = true
			return true
		"durakla":
			if _pause_panel == null:
				return false
			if _menu != null:
				_menu.visible = false
			if _settings != null:
				_settings.visible = false
			_pause_panel.visible = true
			return true
		"kunye":
			if _credits == null:
				return false
			if _menu != null:
				_menu.visible = false
			if _settings != null:
				_settings.visible = false
			_credits.visible = true
			return true
	return false


static func attach(host: Node, cfg: Dictionary) -> GameShell:
	var sh := GameShell.new()
	sh._cfg = cfg
	host.add_child(sh)
	return sh

static func ensure_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
			AudioServer.set_bus_send(AudioServer.get_bus_index(bus_name), "Master")
	apply_volumes()

## Kayıtlı SEVİYELERİ bus'lara uygula (0 = tam kısık; toggle değil gerçek seviye).
static func apply_volumes() -> void:
	for pair in [["Music", "music_vol"], ["SFX", "sfx_vol"]]:
		var idx := AudioServer.get_bus_index(pair[0])
		if idx == -1:
			continue
		var v := clampf(float(SaveBus.get_value(pair[1], 1.0)), 0.0, 1.0)
		# Kaydırıcı düzenin ölçülmüş tabanına EKLENİR, onu silmez (SesSeviye).
		# Alt bus'lar (Ambiyans · Jingle · UI · Vox) SFX'e gönderdiği için
		# "SFX" tek çağrısı dördünü birden kapsıyor.
		SesSeviye.uygula(pair[0], v)

static func haptic(ms: int) -> void:
	if OS.has_feature("mobile") and bool(SaveBus.get_value("haptic_on", true)):
		Input.vibrate_handheld(ms)

func _ready() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS   # pause menüsü donmuş ağaçta da işler
	GameShell.ensure_buses()
	# MASTER SES PROFİLİ: hoparlör/kulaklık filtresi kayıttan uygulanır.
	# `ensure_buses` sonrası çağrılır çünkü Master bus'ın var olması gerekir.
	SesProfil.kayittan(SaveBus)
	_pay = SAFE_AREA.paylar(self)
	# İLK AÇILIŞTA CİHAZIN DİLİNİ KULLAN.
	# Eskiden kayıtlı tercih yoksa KOŞULSUZ "tr" seçiliyordu: oyun beş dilde yayınlansa da
	# Alman/İspanyol/Fransız oyuncu Türkçe arayüzle karşılaşıyor ve çoğu ayarı hiç bulmuyordu.
	# Kayıtlı tercih varsa ona DOKUNULMAZ — oyuncunun seçimi her zaman üstündür.
	var _saved: String = String(SaveBus.get_value("locale", ""))
	if _saved == "":
		var _sys := OS.get_locale_language()          # "de_DE" değil, yalın "de"
		_saved = _sys if _sys in ["tr", "en", "de", "es", "fr"] else "en"
		SaveBus.set_value("locale", _saved)
	TranslationServer.set_locale(_saved)
	# ── YEDEK AKSAN OYUNUN KENDİ PALETİNDEN ────────────────────────────
	# Burada `Color("#FFC857")` yazıyordu ve bu dosya DÖRT OYUNA
	# kopyalanmıştır: yapılandırmasında aksan vermeyi unutan her oyun
	# sessizce bibo-market'in altınını giyiyordu. Yedek artık oyunun
	# kendi `vurgu` rolü — palet üreteci onu oyunun İLAN ETTİĞİ marka
	# rengine çapalıyor, yani dördünde de bugünkü renk birebir korunur.
	_accent = _cfg.get("accent", UiKit.renk("vurgu", Color("#FFC857")))
	var fp := String(_cfg.get("font", ""))
	if fp != "" and ResourceLoader.exists(fp):
		_font = load(fp)
	_build_menu()
	_build_settings()
	_build_credits()
	_build_pause()
	var mm := String(_cfg.get("menu_music", ""))
	if mm != "" and ResourceLoader.exists(mm):
		_menu_music = AudioStreamPlayer.new()
		_menu_music.bus = "Music"
		_menu_music.stream = load(mm)
		_menu_music.volume_db = -12.0
		_menu_music.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_menu_music)
		_menu_music.finished.connect(_menu_music.play)


## ÇIKIŞTA MÜZİĞİ SERBEST BIRAK — SES AKIŞI SIZINTISI.
##
## ÖLÇÜLDÜ: sekiz oyunun YEDİSİ kapanışta şu hatayı veriyordu:
##     ERROR: 1 resources still in use at exit
##     Resource still in use: res://assets/audio/music/<oyun>_menu.mp3
##     Leaked instance: AudioStreamPlaybackMP3 - Reference count: 1
## Sebep: menü müziği ÇALAR durumda kalıyor; çalan bir `AudioStreamPlayer`
## çalma nesnesine referans tutar ve düğüm ağaçtan koparken bu referans
## çözülmüyor. `finished → play` bağlantısı müziği sonsuz döngüde tuttuğu için
## akış hiç durmuyor.
##
## TEK BAŞINA KÜÇÜK GÖRÜNÜR AMA BİRİKİR: bibo-bash yeniden başlatmada
## `get_tree().reload_current_scene()` çağırıyor. Her yeniden yüklemede bir
## akış daha sızarsa bellek oyun boyunca büyür — mobilde bu, uzun oturumda
## uygulamanın işletim sistemi tarafından öldürülmesi demektir.
func _exit_tree() -> void:
	if _menu_music:
		# SIRA ÖNEMLİ: önce döngü bağlantısını kes, sonra durdur, sonra akışı bırak.
		# Önce durdurursak `finished` tetiklenip müziği yeniden başlatabilir.
		if _menu_music.finished.is_connected(_menu_music.play):
			_menu_music.finished.disconnect(_menu_music.play)
		_menu_music.stop()
		_menu_music.stream = null

func _vw() -> float:
	return get_viewport().get_visible_rect().size.x

func _vh() -> float:
	return get_viewport().get_visible_rect().size.y

## ---- ANA MENÜ: oyun sahnesi arkada yaşar, kabuk üstte nefes alır ----

## ── MENÜ DÜZENİ OYUNA GÖRE ─────────────────────────────────────────────────
##
## Dört bibo oyunu AYNI menüyü kullanıyordu: bulanık sahnenin üstünde ortalanmış
## koyu bir kart, sarı bir OYNA hapı, altında birbirinin aynı koyu haplar. Aynı
## oran, aynı köşe yarıçapı, aynı tipografi. İki oyunu birden indiren oyuncu
## aynı ekranı iki kez görüyordu (2026-09-24, insan gözü denetimi, kontakt
## sayfasıyla kanıtlandı).
##
## Büyük stüdyolar ortak ZANAAT paylaşır, ortak EKRAN paylaşmaz. Bu yüzden düzen
## artık `_cfg["menu_layout"]` ile seçiliyor ve her oyun türüne uygun olanı alır.
## Okunurluk kazanımları (perde 0.72, WCAG ölçümleri, taşma düzeltmeleri) her
## düzende korunur — kimlik değişir, standart değişmez.
func _build_menu() -> void:
	_menu = Control.new()
	_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_menu)
	if String(_cfg.get("menu_layout", "kart")) == "sahne":
		_build_menu_sahne()
		return
	var veil := ColorRect.new()
	# KARARTMA PERDESİ — ÖLÇÜLMÜŞ DEĞER, göz kararı değil.
	# Menü yazıları CANLI 3B DÜNYANIN üstünde duruyor; zemin sahneye göre değişiyor ve
	# ölçümde #9A8065 / #828172 gibi orta tonlara denk geliyordu. Sonuç: başlık 1.4–2.8:1,
	# alt satırlar 1.7–2.2:1 — WCAG AA'nın (4.5:1) çok altında, yani yazı sahnede kayboluyor.
	# a=0.42'den GERİ HESAPLANDI: perdenin altındaki ham zemin neredeyse BEYAZ (sRGB 0.998) —
	# yani parlak bir sahne. Bu yüzden 0.60 bile yetmedi (başlık 2.0:1'de kaldı).
	# Gereken: zemin sRGB ≤ 0.30 → a ≥ 0.72. Bu değerde başlık 3.4:1, gövde metni 6.5:1.
	# Dünya hâlâ görünür ama menü okunur — mobil menülerin standart karartma oranı.
	veil.color = Color(0.06, 0.05, 0.12, 0.72)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_menu.add_child(veil)

	# MENÜ KARTI — içerik doğrudan canlı dünyanın üstünde yüzüyordu.
	# Perde (a=0.72) okunurluğu kurtarıyor ama menü hâlâ "oyunun üstüne yazılmış yazı"
	# gibi duruyordu; AAA menülerinde içerik BİR YÜZEYİN üstünde oturur. Kart hem
	# hiyerarşiyi hem de dokunma alanının nerede bittiğini gözle belli eder.
	var card := Panel.new()
	# ÇAPA KULLANMA: `PRESET_CENTER` konumu ÇAPAYA GÖRELİ yapıyor ve mutlak hesabı
	# bozuyordu — kart ekranın sağ altında beliriyordu. Sol-üst (varsayılan) çapada
	# `position` doğrudan piksel konumudur.
	var card_w: float = minf(_vw() * 0.86, 560.0)
	var card_h: float = _vh() * 0.74
	card.position = Vector2(_vw() * 0.5 - card_w * 0.5, _vh() * 0.5 - card_h * 0.5)
	card.custom_minimum_size = Vector2(card_w, card_h)
	card.size = Vector2(card_w, card_h)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# ── KİT DİLİ: BİÇİM ORTAK, RENK OYUNA AİT ────────────────────────────
	# Yarıçap 34 ve 24 gibi elden yazılmış değerler dört oyunda dokuz ayrı
	# köşe yarıçapı üretiyordu; aurora'nın tutarlılığı tam olarak bunun
	# yokluğundan geliyor. Dolgu ve kimlik rengi (accent) PARAMETRE kalır.
	card.add_theme_stylebox_override(
		"panel", UiKit.panel_style(Color(0.08, 0.07, 0.15, 0.88), "panel",
								   Color(_accent, 0.34)))
	_menu.add_child(card)

	var cx := _vw() * 0.5
	# Başlık için aksanın HAFİF açığı: bibo-bash'in aksanı (#FF6B57) perdeli zeminde bile
	# 3:1 sınırının altında kalıyordu (ölçüldü 2.98). lightened(0.15) marka kimliğini
	# korur ve dördünde de 3.4:1+ verir. Perdeyi daha da koyultmak menüyü boğardı.
	var title := _label(_menu, String(_cfg.get("title", "BIBO")), Vector2(cx - 300.0, _vh() * 0.16), 78, _accent.lightened(0.15), 600.0)
	title.pivot_offset = Vector2(300.0, 40.0)
	var tw := title.create_tween()
	tw.set_loops()
	tw.tween_property(title, "scale", Vector2(1.03, 1.03), Hareket.sure("nefes_dongu")) \
		.set_trans(Hareket.gecis("nefes_dongu")).set_ease(Hareket.yumusama("nefes_dongu"))
	tw.tween_property(title, "scale", Vector2.ONE, Hareket.sure("nefes_dongu")) \
		.set_trans(Hareket.gecis("nefes_dongu")).set_ease(Hareket.yumusama("nefes_dongu"))
	_label(_menu, tr(String(_cfg.get("subtitle", ""))), Vector2(cx - 300.0, _vh() * 0.16 + 92.0), 24, Color("#F2ECFF"), 600.0)
	# ── YIĞININ BAŞLANGICI İÇERİKTEN TÜRETİLİR ─────────────────────────────
	# `y = _vh() * 0.38` sabitti; yığın ise `extra_buttons` sayısına göre uzuyor.
	# YATAY oyunlarda (_vh() ≈ 720) fazladan bir düğmeyle yığın 673'te bitiyor,
	# sürüm satırı `maxf(_vh()-46, y+36)` = 709.6'ya düşüyor ve 24 px'lik yazı
	# 733'te bitiyor — EKRANIN ALTINDAN taşıyor. Cihazda "UMUTY · v1.0.0"
	# yarısı kesik çıkıyordu. Kart taşmasıyla AYNI kök: sabit ritim, değişken
	# içerik.
	#
	# Gereken yükseklik önden hesaplanır ve başlangıç yukarı çekilir. Satır
	# adımı (92) KISALTILAMAZ: dokunma hedefi 88 px, altına inmek komşu
	# düğmelerin çakışması demektir (bkz. SATIR_ARA notu).
	var _ek_sayi: int = (_cfg.get("extra_buttons", []) as Array).size()
	var _yigin: float = 104.0 + 20.0 + 92.0 * float(_ek_sayi + 2)
	var _alt_pay: float = 36.0 + 28.0          # istatistik satırı + sürüm satırı
	var _tavan: float = _vh() * 0.16 + 130.0   # başlık + alt başlık altı
	var y: float = maxf(_tavan, minf(_vh() * 0.38, _vh() - 28.0 - _alt_pay - _yigin))
	# HİYERARŞİ: OYNA birincil (doygun aksan, koyu yazı, büyük), gerisi ikincil.
	_menu_btn(tr("SHELL_PLAY"), Vector2(cx - 190.0, y), Vector2(380.0, 104.0), 44,
		func() -> void:
			get_tree().paused = false
			hide_menu()
			(_cfg.get("on_play") as Callable).call(),
		"primary")
	y += 124.0
	for eb in _cfg.get("extra_buttons", []):
		var cb: Callable = eb["cb"]
		_menu_btn(tr(String(eb["label"])), Vector2(cx - 170.0, y), Vector2(340.0, 68.0), 28, func() -> void:
			cb.call())
		y += 92.0
	_menu_btn(tr("SHELL_SETTINGS"), Vector2(cx - 170.0, y), Vector2(340.0, 68.0), 28, func() -> void:
		_settings.visible = true)
	y += 92.0
	_menu_btn(tr("SHELL_CREDITS"), Vector2(cx - 170.0, y), Vector2(340.0, 68.0), 28, func() -> void:
		_credits.visible = true)
	y += 92.0
	_stats_label = _label(_menu, "", Vector2(cx - 300.0, y), 22, Color("#FFFFFF"), 600.0)
	# sürüm tek kaynak: project.godot config/version (export preset de 1.0.0 ile eşit)
	# ── SÜRÜM SATIRI İSTATİSTİK SATIRINA ÇAKIŞIYORDU ─────────────────────
	# Sürüm ekranın DİBİNE sabitti (`_vh() - 46`), istatistik satırı ise düğme
	# yığınıyla birlikte aşağı iniyor. YATAY ekranda (1080 px yükseklik) ikisi
	# aynı yere denk geldi ve üst üste binip okunamaz hâle geldi — cihazda
	# "DISTRUMUTY · VMISSION 1" diye çıktı. DİKEY ekranda (2220 px) araları
	# açık olduğu için hiç fark edilmemiş; kusur yalnız yatay oyunlarda görünür.
	# Dibe yaslanır ama istatistiğin altına asla çıkmaz.
	var _ver_y: float = maxf(_vh() - 46.0, y + 36.0)
	_label(_menu, "Umuty · v" + str(ProjectSettings.get_setting("application/config/version", "1.0")), Vector2(cx - 300.0, _ver_y), 16, Color(1, 1, 1, 1.0), 600.0)
	_menu_kart_sigdir(card, y + 36.0)


## ── MENÜ KARTI İÇERİĞE GÖRE BÜYÜR ──────────────────────────────────────────
##
## `card_h = _vh() * 0.74` İÇERİKTEN TÜRETİLMİYORDU. Düğme yığını ise
## `extra_buttons` sayısına göre uzuyor. YATAY oyunlarda (_vh() ≈ 720) bu ikisi
## çakışıyordu — ÖLÇÜLDÜ (bibo-bash, tests/panel_yerlesim.gd):
##
##     kart altı = 626.4   ·   KÜNYE düğmesinin altı = 659.6   → 33 px TAŞMA
##
## Cihazda kart çerçevesi KÜNYE düğmesinin ortasından geçiyordu. Dikey
## oyunlarda (_vh() ≈ 1280) sığdığı için hiç görülmemişti — `_ver_y`
## çakışmasıyla aynı desen: kusur yalnız yatayda ortaya çıkıyor.
##
## Duraklatma paneli bunu `_sheet_fit` ile zaten çözüyordu; menü kartında
## karşılığı yoktu. Kart YUKARI DEĞİL AŞAĞI büyür (başlık yerinde kalsın) ve
## ekranın dışına taşmaz.
func _menu_kart_sigdir(card: Panel, icerik_alt: float) -> void:
	var gereken: float = icerik_alt + 24.0 - card.position.y
	if gereken <= card.size.y:
		return
	var azami: float = _vh() - 8.0 - card.position.y
	card.size = Vector2(card.size.x, minf(gereken, azami))
	card.custom_minimum_size = card.size

func show_menu() -> void:
	# pause_on_menu: dünyası state-kapısız oyunlar (Bash/Market) menüde ağacı durdurur
	get_tree().paused = bool(_cfg.get("pause_on_menu", false))
	if _cfg.has("stats"):
		_stats_label.text = String((_cfg.get("stats") as Callable).call())
	_menu.visible = true
	_pause_btn.visible = false
	if _menu_music:
		get_tree().call_group("game_music", "stop")
		_menu_music.play()
	_pop_in(_menu)
	# ── MENÜDE T-DURUŞU — POZ, DURAKLAMA YERLEŞTİKTEN SONRA TOHUMLANIR ────
	#
	# ÖLÇÜLEN KUSUR (2026-10-10, bibo-market ana menü karesi): üç müşteri
	# ders kitabı T-duruşundaydı. Oyunun GÖRÜLEN İLK EKRANI bu.
	#
	# Sebep iki katmanlı ve ikisi de ölçüldü:
	#   1. glTF Idle klibinin **t=0 karesi dinlenme (T) duruşunun kendisi**;
	#      `seek(0.0)` bu yüzden hiçbir şey düzeltmiyor. Klibin İÇİNE
	#      girmek gerekiyor (0,35 sn doğal duruş veriyor).
	#   2. Doğum anında yazılan poz EZİLİYOR. `CharacterRig.attach()` içinde
	#      doğrudan da, `call_deferred` ile de denendi — ikisi de kareyi
	#      değiştirmedi. Oysa sahne kurulup menü açıldıktan SONRA aynı çağrı
	#      düzeltiyor (bağımsız sondayla kanıtlandı).
	#
	# Bu yüzden tohumlama, duraklamanın yerleştiği tek doğru yere kondu.
	# YALNIZ hiç işlenmemiş oynatıcılara dokunulur (`konum ≈ 0`): oyundan
	# menüye dönüşte karakterlerin o anki pozu korunur.
	call_deferred("_duruslari_tohumla")

## Hiç işlenmemiş AnimationPlayer'ları klibin içine taşır (bkz. show_menu).
func _duruslari_tohumla() -> void:
	var kok := get_tree().current_scene
	if kok == null:
		kok = get_tree().root
	for n in kok.find_children("*", "AnimationPlayer", true, false):
		var ap := n as AnimationPlayer
		if ap == null or not is_instance_valid(ap):
			continue
		if ap.current_animation == "":
			for ad in ap.get_animation_list():
				if String(ad).to_lower().contains("idle"):
					ap.play(ad)
					break
		if ap.current_animation == "":
			continue
		if ap.current_animation_position > 0.001:
			continue              # zaten işlenmiş — pozuna dokunma
		var uz := 1.0
		var a := ap.get_animation(ap.current_animation)
		if a != null:
			uz = maxf(a.length, 0.1)
		# Sapma örnek kimliğinden: deterministik ama karakterler kilit
		# adım görünmesin.
		var t := 0.25 + fmod(float(absi(ap.get_instance_id()) % 97) * 0.037, 0.9)
		ap.seek(minf(t, uz * 0.9), true)


## Duraklat düğmesini dışarıdan gizle/göster.
##
## NEDEN: koşu bitip oyun-sonu paneli açıldıktan SONRA duraklat düğmesi hâlâ
## etkin kalıyordu. Cihazda görüldü — ölüm ekranının ("YENİ REKOR!! SKOR 259")
## ÜSTÜNE duraklat paneli bindi. Bitmiş bir koşuyu duraklatmak anlamsız ve iki
## panel üst üste gelince oyuncu hangisinin geçerli olduğunu bilemiyor.
func duraklat_dugmesi(gorunur: bool) -> void:
	if _pause_btn and is_instance_valid(_pause_btn):
		_pause_btn.visible = gorunur


func hide_menu() -> void:
	_menu.visible = false
	_pause_btn.visible = true
	if _menu_music:
		_menu_music.stop()
		get_tree().call_group("game_music", "play")

## ---- AYARLAR: seviye slider'ları + dil + titreşim + sıfırlama ----

func _build_settings() -> void:
	_settings = _sheet(tr("SHELL_SETTINGS"))
	var panel := _settings.get_node("Panel") as Panel
	# ── YATAYDA İKİ SÜTUN ──────────────────────────────────────────────────
	#
	# ÖLÇÜLDÜ (2026-10-31, ayarlar ekranının İLK görsel tabanı alınınca
	# GÖZLE görüldü): bibo-bash ve bibo-tumble YATAY (1280×720). Tek sütun
	# içerik 582 px; panel `_vh()*0.68` = 489 px. İçerik sığmıyordu ve
	# GERİ düğmesi, ENGLISH dil düğmesinin ÜSTÜNE biniyordu. Dikey iki
	# oyunda (720×1280) sığdığı için kusur aylarca görülmedi — çünkü ayarlar
	# ekranının görsel tabanı HİÇ YOKTU.
	#
	# Sıkıştırma DENENDİ ve geri alındı (bkz. `_sheet_fit`): 582'yi 373'e
	# sığdırmak içeriği kesiyor. Asıl kaynak yatayda BOŞA GİDEN GENİŞLİK:
	# 600 px panel, 1280 px ekranda. İki sütun hem sığdırıyor hem de
	# yatay ekranın kendi oranına uyuyor.
	var yatay := _vw() > _vh()
	var sutun_w := 520.0
	if yatay:
		panel.size = Vector2(1080.0, panel.size.y)
		panel.position = Vector2(_vw() * 0.5 - 540.0, panel.position.y)
		# BAŞLIK DA GENİŞLEMELİ: `_sheet` onu 600'e göre ortalıyor
		# (`_plabel(..., 600.0, true)`), panel 1080 olunca başlık sola
		# kaçıyor. Kareye bakılınca görüldü — ölçüt göremez, başlık
		# panelin İÇİNDE kaldığı için taşma denetimi de susar.
		for ch0 in panel.get_children():
			var lbl := ch0 as Label
			if lbl != null and lbl.text == tr("SHELL_SETTINGS"):
				lbl.size = Vector2(1080.0, lbl.size.y)
				lbl.custom_minimum_size = Vector2(1080.0, lbl.custom_minimum_size.y)
	var y := 110.0
	y = _volume_row(panel, y, tr("SHELL_MUSIC"), "music_vol")
	y = _volume_row(panel, y, tr("SHELL_SFX"), "sfx_vol")
	# titreşim
	var hbtn := _panel_btn(panel, "", Vector2(40.0, y), Vector2(520.0, 62.0), 26)
	var hrefresh := func() -> void:
		hbtn.text = "%s: %s" % [tr("SHELL_HAPTIC"), tr("SHELL_ON") if bool(SaveBus.get_value("haptic_on", true)) else tr("SHELL_OFF")]
	hbtn.pressed.connect(func() -> void:
		SaveBus.set_value("haptic_on", not bool(SaveBus.get_value("haptic_on", true)))
		hrefresh.call())
	hrefresh.call()
	y += 78.0
	# ── SARSINTI AÇMA/KAPAMA ────────────────────────────────────────────────
	# Hareket duyarlılığı (vestibular) olan oyuncular için kamera sarsıntısı
	# kapatılabilir olmalı; 2026'da erişilebilirlik beklentisi bu. Titreşimden
	# AYRI bir anahtar: titreşim cihazı, sarsıntı KADRAJI oynatır.
	var sbtn := _panel_btn(panel, "", Vector2(40.0, y), Vector2(520.0, 62.0), 26)
	var srefresh := func() -> void:
		sbtn.text = "%s: %s" % [tr("SHELL_SHAKE"), tr("SHELL_ON") if bool(SaveBus.get_value("sarsinti_on", true)) else tr("SHELL_OFF")]
	sbtn.pressed.connect(func() -> void:
		SaveBus.set_value("sarsinti_on", not bool(SaveBus.get_value("sarsinti_on", true)))
		srefresh.call())
	srefresh.call()
	y += 78.0
	# ── SES PROFİLİ: HOPARLÖR / KULAKLIK ───────────────────────────────────
	# Telefon hoparlörü 200 Hz altını vermez; bas ağırlıklı miks orada boğuk
	# duyulur. Hoparlör profili bası keser ve 3 kHz'i vurgular (bkz. SesProfil).
	var pbtn := _panel_btn(panel, "", Vector2(40.0, y), Vector2(520.0, 62.0), 26)
	var prefresh := func() -> void:
		var p := str(SaveBus.get_value("ses_profili", "kulaklik"))
		pbtn.text = "%s: %s" % [tr("SHELL_PROFILE"),
			tr("SHELL_PROFILE_SPK") if p == "hoparlor" else tr("SHELL_PROFILE_HP")]
	pbtn.pressed.connect(func() -> void:
		var p := str(SaveBus.get_value("ses_profili", "kulaklik"))
		var yeni := "kulaklik" if p == "hoparlor" else "hoparlor"
		SaveBus.set_value("ses_profili", yeni)
		SesProfil.uygula(yeni)
		prefresh.call())
	prefresh.call()
	y += 78.0
	# ── REKLAMSIZ SÜRÜM ─────────────────────────────────────────────────────
	#
	# `IapBus` altyapısı vardı ama oyuncunun göreceği hiçbir yer yoktu — yani
	# satın alınabilir bir ürün teknik olarak mevcut, ticari olarak yoktu.
	#
	# BURAYA KONDU çünkü ayarlar paneli, oyuncunun "şu reklamlar" diye
	# düşündüğü anda gittiği yerdir. Ana menüye koymak satış baskısı gibi
	# okunur; oyun içine koymak oynanışı keser.
	#
	# SATIN ALINDIYSA DÜĞME KAYBOLMAZ, TEŞEKKÜRE DÖNÜŞÜR: alınmış bir ürünün
	# düğmesini gizlemek, oyuncuda "para gitti, karşılığı nerede" hissi yaratır.
	# ── MAĞAZA BAĞLI DEĞİLKEN SATIN ALMA BLOĞU HİÇ ÇİZİLMEZ ─────────────────
	#
	# Burada yalnız dosyanın varlığına bakılıyordu; dosya her zaman var olduğu
	# için düğmeler HER DERLEMEDE görünüyordu. Oysa arkalarında çalışan bir
	# mağaza yok: "REKLAMSIZ SÜRÜM" ödemesiz bayrak yakıyor, "GERİ YÜKLE" ise
	# gövdesi `pass` olan bir işlevi çağırıp hiçbir şey yapmıyordu. Apple
	# işlevsiz özelliği (App Completeness) inceleme aşamasında reddeder.
	# `MAGAZA_BAGLI` true olduğunda blok kendiliğinden geri gelir.
	# `load(yol).SABIT` YAZILAMAZ: GDScript sabiti derleme anında çözmeye çalışıp
	# "Identifier not declared" ayrıştırma hatası verir (ölçüldü, 3 test düştü).
	# Betik sabitleri çalışma anında ancak sabit haritasından okunur.
	var iap_yol := "res://addons/umuty_engine/scripts/iap_bus.gd"
	var iap_acik := false
	if ResourceLoader.exists(iap_yol):
		var _sbt = load(iap_yol)
		iap_acik = bool(_sbt.get_script_constant_map().get("MAGAZA_BAGLI", false))
	if iap_acik:
		var iap = load(iap_yol).new()
		var alindi: bool = iap.sahip_mi(iap.URUN_REKLAMSIZ)
		var rbtn := _panel_btn(panel,
			tr("SHELL_NOADS_OWNED") if alindi else tr("SHELL_NOADS"),
			Vector2(40.0, y), Vector2(520.0, 58.0), 24)
		if alindi:
			rbtn.disabled = true
			rbtn.modulate = Color(0.62, 0.90, 0.66)
		else:
			rbtn.modulate = Color(1.0, 0.86, 0.45)
			rbtn.pressed.connect(func() -> void:
				# TODO(mağaza-servisi): burada gerçek satın alma akışı açılacak.
				# Şimdilik yerel işaretleme; `IapBus.satin_al` tek nokta.
				var i2 = load(iap_yol).new()
				i2.satin_al(i2.URUN_REKLAMSIZ)
				i2.free()
				_rebuild(true))
		iap.free()
		y += 74.0
		# GERİ YÜKLE — App Store bu düğme OLMADAN uygulamayı REDDEDER.
		# Cihaz değiştiren oyuncu satın aldığını geri alabilmeli.
		var gbtn := _panel_btn(panel, tr("SHELL_RESTORE"),
			Vector2(40.0, y), Vector2(520.0, 50.0), 20)
		gbtn.modulate = Color(0.82, 0.82, 0.88)
		gbtn.pressed.connect(func() -> void:
			var i3 = load(iap_yol).new()
			i3.geri_yukle()
			i3.free()
			_rebuild(true))
		y += 66.0
	# ── İKİNCİ SÜTUN BURADA BAŞLAR (yalnız yatayda) ───────────────────────
	# Dikeyde `sx`/`sy` tek sütunu sürdürür, yani davranış BİREBİR eskisi
	# gibi kalır ve iki dikey oyunun karesi değişmez.
	var sut1_alt := y
	var sx := 40.0
	var sy := y
	if yatay:
		sx = 560.0
		sy = 110.0
	# dil seçici
	_plabel(panel, tr("SHELL_LANG"), Vector2(sx, sy), 22, Color("#FFFFFF"))
	# ARALIK 36 → 52: ekranda "DİL / LANGUAGE" etiketinin ALT KISMINI ilk sıra
	# dil düğmeleri kesiyordu (bibo-market ayarlar karesinde görüldü). Etiket
	# 22 punto ve düğme yüksekliği 48; 36 piksel iki öğeyi çakıştırıyordu.
	# Aynı dosya dört oyunda kopya olduğu için düzeltme dördüne birden uygulandı.
	sy += 52.0
	var cur := String(SaveBus.get_value("locale", "tr"))
	var lang_btns: Array = []
	for li in LOCALES.size():
		var code: String = LOCALES[li][0]
		# SATIR ADIMI 56 → 96 (2026-11-09). İSTENEN BOY ÇİZİLEN BOY DEĞİL:
		# `_style_btn` dokunma hedefi için düğmeyi `UiKit.TOUCH_MIN` (88) boyuna
		# BÜYÜTÜR ve büyüme payının YARISI kadar YUKARI kaydırır. İstenen 48,
		# çizilen 88, kayma 20 → birinci sıra sy-20..sy+68, ikinci sıra 56 adımla
		# sy+36..sy+124 oluyordu: 32 pikseli ÜST ÜSTE. Ekranda ESPAÑOL/FRANÇAIS
		# satırı TÜRKÇE/ENGLISH satırının üstüne biniyordu (bibo-dash ayarlar
		# karesi, 2026-11-09). 96 adım 88'lik gerçek boya 8 px boşluk bırakır.
		var lb := _panel_btn(panel, String(LOCALES[li][1]), Vector2(sx + float(li % 3) * 178.0, sy + float(li / 3) * 96.0), Vector2(166.0, 48.0), 20)
		lang_btns.append(lb)
		lb.pressed.connect(func() -> void:
			SaveBus.set_value("locale", code)
			TranslationServer.set_locale(code)
			_rebuild(true))
		lb.modulate = Color(1, 1, 1, 1.0 if code == cur else 0.55)
	# 128 → 200: iki dil sırasının GERÇEK tabanı sy+164 (yukarıdaki künye).
	# Eski 128 ile SIFIRLA düğmesi (o da 58 istenip 88 çizilen, 15 px yukarı
	# kayan bir düğme) sy+113'te başlıyor ve ikinci dil sırasının üstüne
	# 11 piksel biniyordu. 200 ile üst kenarı sy+185 olur, araya 21 px girer.
	sy += 200.0
	# veri sıfırlama (iki dokunuş onayı)
	var rbtn := _panel_btn(panel, tr("SHELL_RESET"), Vector2(sx, sy), Vector2(sutun_w, 58.0), 24)
	rbtn.modulate = Color(1.0, 0.6, 0.6)
	var armed := [false]
	rbtn.pressed.connect(func() -> void:
		if not armed[0]:
			armed[0] = true
			rbtn.text = tr("SHELL_RESET_ARM")
		else:
			_verileri_sil()
			get_tree().paused = false
			get_tree().reload_current_scene())
	# ── PANELİ İÇERİĞE GÖRE BOYUTLANDIR ────────────────────────────────────
	# `_build_pause` bunu 2026'da zaten yapıyordu (satır ~697) ama AYARLAR
	# SAYFASI ATLANMIŞTI: panel `_sheet()`in verdiği sabit `_vh()*0.68`te
	# kalıyordu. Dikeyde (1280) sığıyor, YATAYDA (720) sığmıyordu — ve kusur
	# ancak ayarlar ekranının ilk görsel tabanı alınıp KAREYE BAKILINCA
	# görüldü (GERİ düğmesi ENGLISH'in üstüne biniyordu).
	# İçerik tabanı İKİ SÜTUNUN DERİNİ. Tek sütunda `sut1_alt` zaten `sy`den
	# küçük kalır, yani dikeyde sonuç eskisiyle aynı sayıyı verir.
	_sheet_fit(_settings, maxf(sut1_alt, sy) + 58.0)

## Dil değişti: kabuğu yeni dilde yeniden kur (menü/ayarlar görünürlüğü korunur).
func _rebuild(reopen_settings: bool) -> void:
	var menu_open := _menu.visible
	var paused_now := get_tree().paused
	for c in get_children():
		c.queue_free()
	_build_menu()
	_build_settings()
	_build_credits()
	_build_pause()
	_menu.visible = menu_open
	if menu_open and _cfg.has("stats"):
		_stats_label.text = String((_cfg.get("stats") as Callable).call())
	_pause_btn.visible = not menu_open and not paused_now
	_pause_panel.visible = paused_now and not reopen_settings
	if reopen_settings:
		_settings.visible = true

func _wipe_fallback() -> void:
	for k in ["course_unlocked", "course_current"]:
		SaveBus.set_value(k, 0)

## Seviye satırı: etiket + değer + slider (bırakınca kalıcı, anında duyulur).
func _volume_row(panel: Panel, y: float, caption: String, key: String) -> float:
	_plabel(panel, caption, Vector2(40.0, y), 24, Color("#F2ECFF"))
	var val := _plabel(panel, "", Vector2(470.0, y), 24, _accent)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = clampf(float(SaveBus.get_value(key, 1.0)), 0.0, 1.0)
	slider.position = Vector2(40.0, y + 34.0)
	slider.custom_minimum_size = Vector2(520.0, 24.0)
	panel.add_child(slider)
	var refresh := func() -> void:
		val.text = "%d" % int(slider.value * 100.0)
	slider.value_changed.connect(func(v: float) -> void:
		SaveBus.set_value(key, v)
		GameShell.apply_volumes()
		refresh.call())
	refresh.call()
	return y + 76.0

## ---- KREDİLER: atıflar oyunun İÇİNDE (CC-BY yükümlülüğü) ----

func _build_credits() -> void:
	_credits = _sheet(tr("SHELL_CREDITS"))
	var panel := _credits.get_node("Panel") as Panel
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(30.0, 96.0)
	scroll.custom_minimum_size = Vector2(540.0, _vh() * 0.62 - 180.0)
	panel.add_child(scroll)
	var body := Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(520.0, 0.0)
	body.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
	body.add_theme_color_override("font_color", Color("#E8E2F8"))
	# KREDİ METNİ ÇEVRİLİR. Eskiden tek parça Türkçe sabit dizeydi: oyun beş dilde
	# yayınlanmasına rağmen krediler her dilde Türkçe görünüyordu. Metin kodda satır
	# satır birleştirilir — CSV'de kaçış dizisi (\n) davranışına güvenmek yerine
	# her satır ayrı anahtar, böylece çeviri dosyası da okunur kalır.
	# NOT: CC-BY lisans cümlesi ve URL bilinçli olarak İNGİLİZCE bırakıldı — lisans
	# adı ve bağlantısı resmî biçimiyle verilmelidir.
	body.text = "\n".join([
		String(_cfg.get("title", "BIBO")),
		tr("SHELL_CR_BY"), "",
		tr("SHELL_CR_MUSIC"),
		# ── CC-BY SATIRLARI ARTIK KOŞULLU ─────────────────────────────────
		#
		# Bu iki satır KOŞULSUZ basılıyordu ve varsayılan atıf "Kevin MacLeod"
		# idi. 2026-11-08'de sekiz oyunun müziği `tools/assets/muzik.py` ile
		# ÖZGÜN üretildi; ödünç parça kalmadı. Koşulsuz basılan bir CC-BY
		# cümlesi artık YANLIŞ BEYAN olurdu: oyun, sevk etmediği bir eseri
		# kredilemiş olur. Atıf metni eksik olmak kadar FAZLA olmak da kusurdur.
		#
		# Bayrak `credits_cc_by`: CC-BY bir varlık geri gelirse oyun kendi
		# yapılandırmasında açar, kabuk değişmez.
		String(_cfg.get("credits_extra",
			tr("SHELL_CR_MUSIC_OWN"))),
	] + ([
		"Licensed under Creative Commons: By Attribution 4.0",
		"https://creativecommons.org/licenses/by/4.0/",
	] if bool(_cfg.get("credits_cc_by", false)) else []) + [
		"",
		tr("SHELL_CR_ART"), tr("SHELL_CR_ART_1"), tr("SHELL_CR_ART_2"), "",
		tr("SHELL_CR_FONTS"), _yazi_tipleri(), "",
		tr("SHELL_CR_ENGINE"), "Godot Engine (MIT) — godotengine.org", "",
		tr("SHELL_CR_THANKS"), "",
		# GİZLİLİK OYUN İÇİNDE GÖRÜNÜR OLMALI. docs/PRIVACY_POLICY.md vardı ama
		# oyunun HİÇBİR yerinde bağlantısı yoktu; Play ve App Store listeleme
		# sayfasında URL isterken KVKK aydınlatma yükümlülüğü de uygulamanın
		# kendi içinde erişilebilir bir metin bekler. İddialar koddan doğrulandı:
		# sıfır ağ çağrısı, sıfır Android izni, kayıtlar yalnız yerelde.
		"— " + tr("SHELL_PRIVACY") + " —",
		tr("SHELL_PRIVACY_1"),
		tr("SHELL_PRIVACY_2"),
		tr("SHELL_PRIVACY_3"),
		# ── VERİ SORUMLUSU KİMLİĞİ OYUN İÇİNDE DE GÖRÜNMELİ ─────────────────
		# KVKK aydınlatma yükümlülüğü (md. 10) veri sorumlusunun KİMLİĞİNİ
		# bildirmeyi ister; "veri toplamıyoruz" demek bu maddeyi karşılamaz,
		# çünkü oyuncunun başvuracağı bir muhatap yine belli olmalı. Mağaza
		# listelemesindeki politika URL'si tek başına yeterli sayılabilir ama
		# uygulamanın içinde de bulunması hem daha doğru hem inceleme dostu.
		tr("SHELL_PRIVACY_4"),
	])
	scroll.add_child(body)
	# ── KÜNYE PANELİ EKRANIN İZİN VERDİĞİ KADAR YÜKSEK OLMALI ─────────────
	#
	# `_sheet()` paneli SABİT `_vh() * 0.68` kuruyor ve kaydırma penceresi de
	# `_vh() * 0.62 - 180` ile hesaplanıyordu. YATAYDA (720 px) bu 266 px
	# ediyor: yirmi satırlık künye metninin ancak BEŞ satırı görünüyordu ve
	# GERİ düğmesi son görünen satırı kesiyordu (kareye bakılınca görüldü,
	# 2026-11-11 · docs/qa/baselines/bibo-bash__main__kunye). Lisans ve KVKK
	# metninin okunabilir olması gereken ekran buydu.
	#
	# `_sheet_fit` zaten "içeriğe göre boyutlandır, ekranın %86'sında durdur"
	# işini yapıyor ve GERİ düğmesini yeni tabana indiriyor — ayarlar sayfası
	# onu kullanıyordu, künye sayfası ATLANMIŞTI. Tavan yüksekliği istiyoruz
	# (metin her zaman uzun), bu yüzden tavana denk gelen içerik tabanı
	# veriliyor; kaydırma penceresi SONRA panelin gerçek boyundan türetilir.
	_sheet_fit(_credits, _vh() * 0.86 - 116.0)
	scroll.position = Vector2(30.0, 96.0)
	# 96 üst başlık payı · 110 alt şerit (GERİ düğmesi `h - 84`te, boyu ~74).
	scroll.custom_minimum_size = Vector2(540.0, maxf(140.0, panel.size.y - 206.0))
	scroll.size = scroll.custom_minimum_size
	# ── KESİLEN SATIR "BOZUK" DEĞİL "DEVAMI VAR" DEMELİ ───────────────────
	# Pencere alt kenarı satırın ORTASINDAN geçiyor; sert kesim "çizim
	# bozuldu" gibi okunuyor, ince çubuk ise gözden kaçıyor. Aynı karar
	# okey-classic menüsünde, night-hunt donatımında ve iki künye ekranında
	# verildi — kabuk da aynı dili konuşsun.
	var solma := TextureRect.new()
	solma.texture = _dikey_gecis(Color(0.10, 0.08, 0.18, 0.0),
								 Color(0.10, 0.08, 0.18, 0.97))
	solma.stretch_mode = TextureRect.STRETCH_SCALE
	solma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	solma.position = Vector2(scroll.position.x, scroll.position.y + scroll.size.y - 34.0)
	solma.size = Vector2(scroll.size.x, 34.0)
	panel.add_child(solma)

## Dikey geçiş dokusu — "listenin devamı var" işareti için.
func _dikey_gecis(ust: Color, alt: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, ust)
	g.set_color(1, alt)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0.0, 0.0)
	t.fill_to = Vector2(0.0, 1.0)
	t.width = 8
	t.height = 64
	return t


## ---- PAUSE: gerçek mola menüsü ----

func _build_pause() -> void:
	_pause_btn = Button.new()
	# ÇİZİLMİŞ İKON — metin değil.
	#
	# Duraklat düğmesi "II" harfleriyle çiziliyordu. Yazı tipine bağlı, ölçekte
	# hizası kayan ve her şeyden önce "ikon yapılmamış" diyen bir çözüm.
	# `UiKit.ikon()` ikonu kodla çizer: kenar yumuşatmalı, ölçekten bağımsız
	# keskin, paletle uyumlu, sıfır varlık dosyası.
	# ÖLÇÜ ÖLÇÜMLE BÜYÜTÜLDÜ: 40 px ikon 64 px düğmenin ancak beşte birini
	# kaplıyordu ve soluk okunuyordu. Dokunmatik hedefte ikon, düğme alanının
	# yaklaşık yarısını kaplamalı; küçük ikon "bir şey unutulmuş" hissi verir.
	_pause_btn.icon = UiKit.ikon("duraklat", 56, Color("#F5F7FC"))
	# ── SAĞ ÜSTE ÇAPAYLA — MUTLAK KONUMLA DEĞİL ────────────────────────────
	#
	# BULUNAN HATA: konum `Vector2(_vw() - 78.0, 14.0)` idi. Bu hesap düğmenin
	# 64 piksel geniş olacağını varsayıyor (78 = 64 + 14 kenar boşluğu). Ama
	# düğme İKON VE DOLGUYLA BİRLİKTE gerçekte 100×88 çiziliyor; fazladan 36
	# piksel sağa taşıyor ve düğmenin sağ kenarı EKRANIN DIŞINDA kalıyordu.
	#
	# Ölçüldü (tools/qa/aspect.py): dört bibo oyununda da, denenen ALTI ekran
	# oranının altısında da tam 22 piksel taşma. Oran değişince taşma
	# değişmiyor — yani bu bir en-boy sorunu değil, tasarım çözünürlüğünde bile
	# var olan bir yerleşim hatası. Kareye bakıldığında görüldü: düğmenin sağ
	# yuvarlak köşesi yok, ekran kenarına dayanmış, duraklat çubukları merkezden
	# kaymış duruyor.
	#
	# ÇÖZÜM ÇAPA + SOLA BÜYÜME: düğme sağ kenara çapalanır ve `GROW_DIRECTION_
	# BEGIN` ile en küçük boyutu aşarsa SOLA doğru büyür. Böylece gerçek boyutu
	# ne olursa olsun ekranın içinde kalır; ayrıca ekran döndüğünde ya da farklı
	# çözünürlükte kendiliğinden doğru yere oturur (mutlak konum bunu yapmaz).
	_pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_pause_btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	# ── ÇENTİK PAYI ─────────────────────────────────────────────────────────
	# Düğme SAĞ ÜST köşede — çentiğin/delik kameranın tam oturduğu bant.
	# `SafeArea` masaüstünde 0 döner (etkisiz), cihazda gerçek payı verir.
	# ── YALNIZ ÜST PAYI ALMAK YATAYDA HİÇBİR ŞEY YAPMIYORDU ────────────────
	# Ölçüldü (iPhone 18 Pro / iOS 27): YATAY modda güvenli alan
	# (186,0)+2250×1146 → tuval biriminde **üst 0, sol 111, sağ 111, alt 35.8**.
	# Yani `ust_bosluk()` yatay oyunlarda 0 döner ve düğme sağ üstte,
	# çentiğin/yuvarlatılmış köşenin tam altında kalırdı. bibo-bash ve
	# bibo-tumble yatay; ikisinde de öyleydi. Artık dört kenar da okunuyor.
	_pause_btn.offset_left = -78.0 - _pay.z
	_pause_btn.offset_right = -14.0 - _pay.z
	_pause_btn.offset_top = 14.0 + _pay.y
	_pause_btn.offset_bottom = 78.0 + _pay.y
	_pause_btn.custom_minimum_size = Vector2(64.0, 64.0)
	_pause_btn.visible = false
	_style_btn(_pause_btn, 28)
	add_child(_pause_btn)
	_pause_btn.pressed.connect(toggle_pause)
	_pause_panel = _sheet(tr("SHELL_PAUSE"))
	var panel := _pause_panel.get_node("Panel") as Panel
	var names := [tr("SHELL_RESUME"), tr("SHELL_RESTART"), tr("SHELL_SETTINGS"), tr("SHELL_MENU")]
	var cbs: Array = [
		func() -> void: toggle_pause(),
		func() -> void:
			get_tree().paused = false
			_pause_panel.visible = false
			(_cfg.get("on_restart", _cfg.get("on_play")) as Callable).call(),
		func() -> void:
			# AYARLAR DURAKLATMA PANELİNİN ÜSTÜNE ÇIKAR.
			# `_settings` `_pause_panel`den ÖNCE kurulduğu için düğüm sırasında
			# altta kalıyordu: "AYARLAR"a basınca ayarlar açılıyor ama duraklatma
			# paneli önünde duruyor ve ekranda iki panel üst üste görünüyordu.
			# Görünürlük doğruydu, ÇİZİM SIRASI yanlıştı.
			_settings.visible = true
			_settings.move_to_front(),
		func() -> void:
			get_tree().paused = false
			_pause_panel.visible = false
			show_menu(),
	]
	for i in names.size():
		var cb: Callable = cbs[i]
		var b := _panel_btn(panel, names[i], Vector2(40.0, 104.0 + float(i) * SATIR_ARA), Vector2(520.0, 64.0), 26)
		b.pressed.connect(func() -> void: cb.call())
	# Panel dört düğmeye göre daralır — sabit yükseklik 384 px boşluk bırakıyordu.
	_sheet_fit(_pause_panel, 104.0 + float(names.size() - 1) * SATIR_ARA + 64.0)

func toggle_pause() -> void:
	var pausing := not get_tree().paused
	get_tree().paused = pausing
	_pause_panel.visible = pausing
	if pausing:
		_pop_in(_pause_panel)

## ---- ortak parçalar ----

## Tam ekran karartma + başlıklı panel + GERİ; "sheet" deseni tüm alt ekranlarda.
## Paneli İÇERİĞE GÖRE boyutlandır.
##
## NEDEN: `_sheet()` panel yüksekliğini `_vh() * 0.68` olarak SABİT veriyordu —
## içerik ne olursa olsun. Ayarlar ekranı için doğruydu, duraklatma menüsü için
## değil: dört düğme 402 pikselde bitiyor, GERİ düğmesi 786'da duruyordu ve
## arada 384 piksellik (panelin ~%30'u) bomboş bir alan kalıyordu. Ekranda
## "yarım kalmış arayüz" gibi okunuyor.
##
## Panel yüksekliği içerik + üst/alt dolgu kadar olur, ortaya hizalanır ve GERİ
## DURAKLATMA SATIR ARALIĞI. 78 px idi; düğmeler 64 px isteniyor ama dokunma
## hedefi için 88 px'e büyüyor, yani komşu düğmeler 10 px ÜST ÜSTE BİNİYORDU —
## kenara yapılan dokunuş yanlış düğmeye gidiyordu. Ölçüldü: konumlar 92/170/248/326,
## tabanlar 180/258/336/414. Aralık gerçek yükseklikten (88) küçük olamaz.
const SATIR_ARA := 92.0


## düğmesi yeni tabana taşınır. ALT SINIR var (240): çok az içerikli bir panel
## sıkışık görünmesin. ÜST SINIR var (%86): uzun listeler ekranı taşırmasın.
func _sheet_fit(sheet: Control, icerik_alt: float) -> void:
	var panel := sheet.get_node_or_null("Panel") as Panel
	if panel == null:
		return
	var gereken := icerik_alt + 116.0
	var h: float = clampf(gereken, 240.0, _vh() * 0.86)
	panel.size = Vector2(panel.size.x, h)
	panel.position = Vector2(panel.position.x, _vh() * 0.5 - h * 0.5)
	# ⚠ SIKIŞTIRMA DENENDİ VE GERİ ALINDI (2026-10-31).
	# Kelepçe ısırdığında çocukların y'sini orantılı sıkıştıran bir blok
	# yazıldı; KARE ÇEKİLİP BAKILINCA daha kötü olduğu görüldü: panel
	# kısaldı ama içerik dışarı taştı, dil düğmelerinin dördü ve "VERİLERİ
	# SIFIRLA" büsbütün kayboldu. 582 px'lik içerik 373 px'lik kullanılabilir
	# alana SIĞMAZ; sıkıştırma bu farkı kapatamaz, yalnız kusurun biçimini
	# değiştirir. Doğru çözüm yatayda İKİ SÜTUN (bkz. `_build_settings`).
	# Ders: ölçüt (panel yüksekliği) düzeldi diye ekran düzelmez.
	# GERİ düğmesi panelin yeni tabanına iner. Adıyla değil METNİYLE bulunuyor
	# çünkü `_panel_btn` düğmeye ad vermiyor; metin `_sheet` içinde yazılıyor.
	for ch in panel.get_children():
		var b := ch as Button
		if b != null and b.text == tr("SHELL_BACK"):
			# ÖLÇÜLDÜ (cihazda görüldü, headless'ta doğrulandı): panel 518 px iken
			# GERİ'nin altı 522 px'e düşüyordu — düğme sarı çerçeveden taşıyordu.
			# Sebep: burada konum TASARIM yüksekliğine (60) göre yazılıyor ama
			# düğmenin GERÇEK yüksekliği dokunma hedefi için 88'e büyütülmüş.
			# `_style_btn`in uyguladığı dengeleme kayması yeniden uygulanır.
			var tas: Vector2 = b.get_meta("ui_tasarim") if b.has_meta("ui_tasarim") \
				else b.custom_minimum_size
			# x SABİT 190 DEĞİL: yatayda panel iki sütun için genişliyor
			# (bkz. `_build_settings`) ve 190 artık orta değil, sol çeyrek.
			var gx: float = panel.size.x * 0.5 - tas.x * 0.5
			b.position = Vector2(gx, h - 84.0) - (b.custom_minimum_size - tas) * 0.5


func _sheet(title_text: String) -> Control:
	var sheet := Control.new()
	sheet.visible = false
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sheet)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.03, 0.09, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	sheet.add_child(dim)
	var panel := Panel.new()
	panel.name = "Panel"
	panel.position = Vector2(_vw() * 0.5 - 300.0, _vh() * 0.16)
	panel.size = Vector2(600.0, _vh() * 0.68)
	# Kit dili (bkz. menü kartı). TON "panel", "card_selected" DEĞİL:
	# aurora'nın dilbilgisinde 3 px kenar yalnız SEÇİLİ öğenin işaretidir ve
	# sayfa paneli seçili bir şey değil. İlk yazımda kalın kenarı korumak
	# için seçim tonunu kullanmıştım; bu, kuralı taşırken kuralın anlamını
	# bozmak olurdu — üstelik sayfa paneli menü kartından BÜYÜK olduğu hâlde
	# daha az yuvarlak kalıyordu (r20 vs r32), yani hiyerarşi ters dönüyordu.
	panel.add_theme_stylebox_override(
		"panel", UiKit.panel_style(Color(0.10, 0.08, 0.18, 0.97),
								   "panel", _accent))
	sheet.add_child(panel)
	_plabel(panel, title_text, Vector2(0.0, 26.0), 40, _accent, 600.0, true)
	var back := _panel_btn(panel, tr("SHELL_BACK"), Vector2(190.0, panel.size.y - 84.0), Vector2(220.0, 60.0), 26)
	back.pressed.connect(func() -> void: sheet.visible = false)
	return sheet

func _label(parent: Control, text: String, pos: Vector2, size: int, col: Color, w := 0.0) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	if w > 0.0:
		l.custom_minimum_size = Vector2(w, 0.0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.1, 0.8))
	l.add_theme_constant_override("outline_size", 3)   # kontur/yazı oranı ~%10
	parent.add_child(l)
	return l

func _plabel(panel: Control, text: String, pos: Vector2, size: int, col: Color, w := 0.0, center := false) -> Label:
	var l := _label(panel, text, pos, size, col, w if center else 0.0)
	return l

func _menu_btn(text: String, pos: Vector2, size: Vector2, fs: int, cb: Callable,
		kind := "secondary") -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = size
	_style_btn(b, fs, size, kind)
	_menu.add_child(b)
	b.pressed.connect(cb)
	return b

func _panel_btn(panel: Control, text: String, pos: Vector2, size: Vector2, fs: int) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = size
	_style_btn(b, fs, size)
	panel.add_child(b)
	return b

## DÜĞME BİÇİMİ — ARAYÜZ KİTİNE DEVREDİLDİ.
##
## ESKİ HÂL: tek düz renk (#292148) + 2 px çerçeve + basınca %6 küçülme. Menü
## ekran görüntülerinde en çok "amatör" hissi veren şey buydu — düğmenin gövdesi
## yok, ışık yok, basılma karşılığı yok ve OYNA ile KÜNYE aynı ağırlıkta.
## Yeni hâl `UiKit`ten gelir: 9-parça gövde dokusu (dikey geçiş + alt dudak + üst
## iç parlaklık), basınca dudağın yutulması, ve birincil/ikincil ayrımı.
## Gerekçeler `addons/umuty_engine/scripts/ui_kit.gd` başında.
func _style_btn(b: Button, fs: int, size := Vector2.ZERO, kind := "secondary") -> void:
	# Dokunma hedefi büyütmesi StyleBox marjıyla yapılıyordu; kit dokulu StyleBox
	# kullandığı için büyütmeyi düğmenin kendi minimum boyutundan yapıyoruz.
	if size != Vector2.ZERO:
		var pad := Vector2(maxf(0.0, (UiKit.TOUCH_MIN - size.x) * 0.5),
						   maxf(0.0, (UiKit.TOUCH_MIN - size.y) * 0.5))
		if pad.x > 0.0 or pad.y > 0.0:
			b.position -= pad
			b.custom_minimum_size = size + pad * 2.0
			# TASARIM ÖLÇÜSÜ SAKLANIR. Büyütme düğmeyi hem BÜYÜTÜR hem YUKARI/SOLA
			# KAYDIRIR. Sonradan konumu yeniden yazan her yer (bkz. `_sheet_fit`)
			# bu kaymayı bilmezse dengeleme silinir ve düğme kabından TAŞAR.
			b.set_meta("ui_tasarim", size)
	UiKit.apply_button(b, _accent, kind, _font, fs)

func _pop_in(panel: Control) -> void:
	panel.pivot_offset = Vector2(_vw() * 0.5, _vh() * 0.5)
	panel.scale = Vector2(0.9, 0.9)
	panel.modulate.a = 0.0
	var tw := panel.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(panel, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
	tw.tween_property(panel, "modulate:a", 1.0, Hareket.sure("belirme")) \
		.set_trans(Hareket.gecis("belirme")).set_ease(Hareket.yumusama("belirme"))


## "VERİLERİ SIFIRLA" gerçekten her şeyi silsin.
##
## ── ESKİ HÂLİ SÖZ VERİP TUTMUYORDU ─────────────────────────────────────────
## Şöyle yazılmıştı:
##     SaveBus.wipe() if SaveBus.has_method("wipe") else _wipe_fallback()
## `SaveBus.wipe()` DİYE BİR METOT YOKTU, yani her seferinde yedek yola
## düşülüyordu — o da yalnız "course_unlocked" ve "course_current" anahtarlarını
## sıfırlıyordu. Skor, karakter, jeton, ayar, günlük hediye, reklam sayacı:
## hepsi yerinde kalıyordu. `docs/PRIVACY_POLICY.md` ise oyuncuya "oyun içinden
## VERİYİ SIFIRLA ile silebilirsiniz" diye söz veriyor; çalışmayan düğme KVKK ve
## GDPR'nin istediği silme mekanizmasını karşılamaz.
##
## Artık üç yerin ÜÇÜ de siliniyor. Kayıt tek dosyada değil:
##   · SaveBus kaydı        → ilerleme, skor, ayarlar
##   · user://reklam.cfg    → reklam sayaçları (ad_bus.gd, SaveBus yoksa)
##   · user://satinalma.cfg → satın alma bayrağı (iap_bus.gd, SaveBus yoksa)
## Yalnız birini silmek "verinizi sildik" demeyi haklı çıkarmaz.
func _verileri_sil() -> void:
	if SaveBus.has_method("wipe"):
		SaveBus.wipe()
	else:
		_wipe_fallback()
	for yol in ["user://reklam.cfg", "user://satinalma.cfg"]:
		if FileAccess.file_exists(yol):
			var d := DirAccess.open("user://")
			if d:
				d.remove(yol.get_file())


## Künyede sayılacak yazı tiplerini DİSKTEN oku.
##
## ── ELLE YAZILAN LİSTE BAYATLAMIŞTI ────────────────────────────────────────
##
## Burada sabit bir dize vardı: "Bangers, Baloo 2 (SIL Open Font License)".
## Dört bibo oyununda da aynıydı ama YALNIZ BİRİNDE doğruydu (bibo-market).
## Gerçek durum:
##   bibo-bash   → Bangers                          (Baloo 2 yok, boşuna sayılmış)
##   bibo-dash   → TitanOne, LilitaOne, Bangers     (ikisi hiç sayılmamış)
##   bibo-tumble → LilitaOne, Bangers               (LilitaOne sayılmamış)
##   bibo-market → Baloo2, Bangers                  (doğru)
##
## Yani künye hem kullanılmayan bir yazı tipini sayıyor hem kullanılan ikisini
## atlıyordu. OFL bunu İHLAL saymaz — OFL'in şartı lisans metninin yazı tipiyle
## BİRLİKTE dağıtılmasıdır ve `OFL.txt` dosyaları her klasörde duruyor
## (dışa aktarıma da alındı: `include_filter="*.txt"`). Ama künye yanlış bilgi
## vermemeli: kullanmadığın bir esere teşekkür etmek de, kullandığını atlamak da
## kayıt hatasıdır.
##
## ÇÖZÜM LİSTEYİ ÜRETMEK: `assets/fonts/` taranır, klasör adları okunur. Yeni
## bir yazı tipi eklendiğinde künye kendiliğinden doğru kalır — elle güncelleme
## unutulamaz çünkü elle güncelleme yok.
func _yazi_tipleri() -> String:
	var adlar: Array[String] = []
	var d := DirAccess.open("res://assets/fonts")
	if d:
		d.list_dir_begin()
		var ad := d.get_next()
		while ad != "":
			if d.current_is_dir() and not ad.begins_with("."):
				# Klasör adı → GÖRÜNEN AD. `capitalize()` tek başına yetmiyor:
				# "lilitaone" → "Lilitaone" çıkıyor, oysa yazı tipinin gerçek adı
				# "Lilita One". Bunlar başkasının eserinin adı; atıfta doğru
				# yazılmalı. Bilinenler eşlenir, bilinmeyen `capitalize()`e düşer.
				adlar.append(String(ADLAR.get(ad, ad.capitalize())))
			ad = d.get_next()
		d.list_dir_end()
	adlar.sort()
	if adlar.is_empty():
		return "SIL Open Font License"
	return ", ".join(adlar) + " (SIL Open Font License)"


## ═══════════════════════════════════════════════════════════════════════════
## "SAHNE" DÜZENİ — koşu oyunları için (bibo-dash)
## ═══════════════════════════════════════════════════════════════════════════
##
## Koşu oyununun menüsü HAREKET söylemeli. Ortalanmış koyu bir kart durgunluk
## söyler; tür liderleri (Subway Surfers, Alto's Odyssey, Temple Run) kartı hiç
## kullanmaz: dünya açıkta kalır, başlık köşeye yaslanır, OYNA başparmağın
## olduğu yere — ekranın DİBİNE — tam genişlikte oturur.
##
## OKUNURLUK NASIL KORUNUYOR: düz perde yerine İKİ DEĞERLİ TARAMA (scrim) var.
## Üstte ve altta koyu bantlar, ortada saydam. Yazı yalnız bantların üstünde
## duruyor, yani kontrast düz perdedeki kadar; ama dünyanın ortası görünür
## kalıyor ve menü "oyunun kapağı" gibi okunuyor, "oyunun üstündeki pencere"
## gibi değil.
func _build_menu_sahne() -> void:
	var vw := _vw()
	var vh := _vh()
	var kenar := maxf(36.0, vw * 0.06)
	# Zemin (tarama) tüm ekranı kaplar; yalnız İÇERİK çentik payı kadar içeri
	# alınır. Dikey iPhone'da üst 111.0, alt 60.9 tuval birimi kullanılamaz.
	var ksol := kenar + _pay.x
	var ksag := kenar + _pay.z

	# ── TARAMALAR ──────────────────────────────────────────────────────────
	# Godot'ta gradyan bir ColorRect'e doğrudan verilemez; iki `TextureRect` +
	# `GradientTexture2D` kullanılıyor. Üst bant başlığı, alt bant eylemleri
	# taşıyor; ikisinin de koyu ucu 0.88 — düz perdenin 0.72'sinden KOYU, yani
	# kontrast kaybı yok (ölçülen değerler `_build_menu` künyesinde).
	_menu.add_child(_tarama(Vector2(vw, vh * 0.30), true))
	# ── ALT BANT: İLK DENEMEDE ÇOK ZAYIFTI ─────────────────────────────────
	# vh*0.54'ten başlıyor ve 0.92'ye çıkıyordu; cihazda bakınca ikincil
	# düğmeler hâlâ AYDINLIK yolun üstünde yüzüyordu — yazı okunuyordu (kendi
	# düğme zeminleri var) ama kompozisyon dağınıktı: karakterin bacakları
	# hapların arasından geçiyordu. Bant 0.46'dan başlıyor ve tam koyuluğa
	# daha erken varıyor; içerik bir zemine oturuyor, dünya üst yarıda açık
	# kalmaya devam ediyor.
	var alt := _tarama(Vector2(vw, vh * 0.54), false)
	alt.position = Vector2(0.0, vh * 0.46)
	_menu.add_child(alt)

	# Dokunuşun oyuna sızmaması için görünmez bir yakalayıcı.
	var yakala := Control.new()
	yakala.set_anchors_preset(Control.PRESET_FULL_RECT)
	yakala.mouse_filter = Control.MOUSE_FILTER_STOP
	_menu.add_child(yakala)
	_menu.move_child(yakala, 0)

	# ── BAŞLIK SOLA YASLI ──────────────────────────────────────────────────
	# Ortalanmış başlık simetriktir, simetri durağandır. Sola yaslı başlık
	# okuma yönüyle aynı yöne bakar ve koşu hissini destekler.
	var bas := _label(_menu, String(_cfg.get("title", "BIBO")),
		Vector2(ksol, vh * 0.085 + _pay.y), 82, _accent.lightened(0.15), 0.0)
	bas.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var tw := bas.create_tween()
	tw.set_loops()
	tw.tween_property(bas, "modulate:a", 0.82, Hareket.sure("nefes_dongu")) \
		.set_trans(Hareket.gecis("nefes_dongu")).set_ease(Hareket.yumusama("nefes_dongu"))
	tw.tween_property(bas, "modulate:a", 1.0, Hareket.sure("nefes_dongu")) \
		.set_trans(Hareket.gecis("nefes_dongu")).set_ease(Hareket.yumusama("nefes_dongu"))
	var altb := _label(_menu, tr(String(_cfg.get("subtitle", ""))),
		Vector2(ksol, vh * 0.085 + _pay.y + 96.0), 24, Color("#F2ECFF"), 0.0)
	altb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	# ── ALTTAN YUKARI KURULUR ──────────────────────────────────────────────
	# Yığın DİPTEN kurulur: OYNA başparmak bölgesinde sabit kalsın, ikincil
	# eylemler onun üstüne binsin. Böylece düğme sayısı değişince kayan şey
	# birincil eylem DEĞİL, ikincil sıra olur. (`_build_menu`deki taşma
	# kusurlarının kökü tam tersiydi: yığın yukarıdan kuruluyordu.)
	var y := vh - 34.0 - _pay.w
	_label(_menu, "Umuty · v" + str(ProjectSettings.get_setting(
		"application/config/version", "1.0")), Vector2(ksol, y - 4.0), 15,
		Color(1, 1, 1, 0.55), 0.0).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	y -= 30.0

	var oyna_h := 116.0
	y -= oyna_h
	_menu_btn(tr("SHELL_PLAY"), Vector2(ksol, y), Vector2(vw - ksol - ksag, oyna_h), 46,
		func() -> void:
			get_tree().paused = false
			hide_menu()
			(_cfg.get("on_play") as Callable).call(),
		"primary")
	y -= 18.0


	# ── İKİNCİL EYLEMLER: SIĞDIĞI KADAR YAN YANA, TAŞARSA ALT SATIRA ───────
	# Sabit sütun sayısı yazmak, düğme adı uzayan dilde (Almanca) taşma demek.
	# Genişlik metinden ölçülür ve satır dolunca alta inilir.
	var eylemler: Array = []
	for eb in _cfg.get("extra_buttons", []):
		eylemler.append([tr(String(eb["label"])), eb["cb"]])
	eylemler.append([tr("SHELL_SETTINGS"),
		func() -> void: _settings.visible = true])
	eylemler.append([tr("SHELL_CREDITS"),
		func() -> void: _credits.visible = true])

	var f: Font = _font if _font else ThemeDB.fallback_font
	# Yükseklik UiKit.TOUCH_MIN'in (88 px) ALTINA İNEMEZ: `_style_btn` küçük
	# düğmeyi dokunma eşiğine BÜYÜTÜR ve büyütme kadar YUKARI KAYDIRIR. 60
	# istenirse ekranda 88 olur ve 14 px yukarı taşınır — yan yana dizilen
	# iki sıra birbirini tutmaz. Cihazda görüldü: ikincil haplar OYNA'nın
	# altından taşıyordu. İstenen boy eşiğin altındaysa hesap en baştan
	# eşikle yapılır.
	var h := UiKit.TOUCH_MIN
	var ara := 12.0
	var satirlar: Array = []
	var satir: Array = []
	var en := 0.0
	for e in eylemler:
		var w: float = maxf(132.0, f.get_string_size(String(e[0]),
			HORIZONTAL_ALIGNMENT_CENTER, -1.0, 24).x + 40.0)
		if satir.size() > 0 and en + ara + w > vw - ksol - ksag:
			satirlar.append([satir, en]); satir = []; en = 0.0
		en += (ara if satir.size() > 0 else 0.0) + w
		satir.append([e[0], e[1], w])
	if satir.size() > 0:
		satirlar.append([satir, en])
	satirlar.reverse()
	for sr in satirlar:
		y -= h
		var toplam: float = float(sr[1])
		var x: float = ksol + (vw - ksol - ksag - toplam) * 0.5
		for d in sr[0]:
			var cb: Callable = d[1]
			_menu_btn(String(d[0]), Vector2(x, y), Vector2(float(d[2]), h), 24,
				func() -> void: cb.call())
			x += float(d[2]) + ara
		y -= ara
	# İstatistik satırı yığının EN ÜSTÜNDE: OYNA ile hapların arasına sıkışınca
	# hem okunmuyor hem de birincil eylemi ikincilden ayıran boşluğu yiyordu.
	y -= 34.0
	_stats_label = _label(_menu, "", Vector2(ksol, y), 22,
		Color(1, 1, 1, 0.92), vw - ksol - ksag)


## Tek yönlü koyu gradyan: `ust` ise yukarısı koyu, değilse aşağısı koyu.
func _tarama(boy: Vector2, ust: bool) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0.055, 0.045, 0.11, 0.88 if ust else 0.0))
	g.set_color(1, Color(0.055, 0.045, 0.11, 0.0 if ust else 0.92))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 8
	t.height = 256
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	var r := TextureRect.new()
	r.texture = t
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.size = boy
	r.custom_minimum_size = boy
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

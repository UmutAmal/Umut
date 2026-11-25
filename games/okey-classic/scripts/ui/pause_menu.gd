class_name OkeyPause
extends Control

## YÜZ PROJE AYARINDAN: `project.godot` → `gui/theme/custom_font`
## zaten `Bitter-SemiBold.ttf` veriyor ve bu dosyalar AYNI yüzü
## elle yeniden uyguluyordu (15 çağrı). Depoda 85 böyle çağrı vardı;
## night-hunt proje yüzünü tanımladığı için sayısı SIFIR — kanıt oydu.
## Kaldırma piksel-nötr olmalı; `visual.py --only okey` ile doğrulanır.
## OYUN İÇİ MENÜ — duraklat, ses, çetele, ana menü.
##
## FONKSİYONEL BOŞLUKTU: masaya girdikten sonra oyundan ÇIKMANIN hiçbir yolu yoktu.
## Ses açıp kapatmak, çeteleye bakmak, ana menüye dönmek — hiçbiri mümkün değildi.
## Uygulamayı kapatmaktan başka çıkış olmaması, mobil oyunda en sert kusurlardandır.
##
## Duraklatma OYUNU DONDURUR: menü açıkken tur zamanlayıcısı durur, aksi hâlde
## oyuncu menüye bakarken süresi biter ve otomatik hamle yapılır.

signal resume()
signal show_scores()
signal show_stats()
signal to_menu()
signal sfx_toggled(on: bool)
signal show_legal()

var accent := "#FFD166"
var sfx_on := true
var _font: Font
var _panel: Panel

func setup(accent_: String, sfx: bool, font: Font = null) -> void:
	accent = accent_
	sfx_on = sfx
	_font = font
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()

func _build() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.size = size
	dim.color = Color(0.02, 0.04, 0.03, 0.76)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var w := 420.0
	# 470 → 540: KÜNYE & GİZLİLİK düğmesi eklendi. Düğmeler y=82'den başlayıp
	# 64 yükseklikle ilerliyor; altıncısı y=436'da bitiyor (500) ve eski panel
	# yüksekliğine SIĞMIYORDU — panel büyütülmeden düğme paneli taşardı.
	var h := 540.0
	_panel = Panel.new()
	_panel.position = Vector2(size.x * 0.5 - w * 0.5, size.y * 0.5 - h * 0.5)
	_panel.size = Vector2(w, h)
	_panel.custom_minimum_size = _panel.size
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.11, 0.09, 0.99)
	st.set_corner_radius_all(24)
	st.border_color = Color(accent)
	st.set_border_width_all(2)
	st.shadow_color = Color(0, 0, 0, 0.55)
	st.shadow_size = 22
	_panel.add_theme_stylebox_override("panel", st)
	add_child(_panel)

	var title := Label.new()
	title.text = tr("DURAKLATILDI")
	title.size = Vector2(w, 40.0)
	title.position = Vector2(0.0, 22.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	title.add_theme_color_override("font_color", Color(accent))
	_panel.add_child(title)

	var y := 82.0
	_btn(tr("DEVAM ET"), y, "primary", func() -> void: resume.emit())
	y += 82.0
	_btn(tr("ÇETELE"), y, "secondary", func() -> void: show_scores.emit())
	y += 68.0
	_btn(tr("İSTATİSTİK"), y, "secondary", func() -> void: show_stats.emit())
	y += 68.0
	_btn(tr("SES: AÇIK") if sfx_on else tr("SES: KAPALI"), y, "secondary", func() -> void:
		sfx_on = not sfx_on
		sfx_toggled.emit(sfx_on)
		for c in _panel.get_children():
			c.queue_free()
		_build_inner())
	y += 68.0
	_btn(tr("KÜNYE & GİZLİLİK"), y, "secondary", func() -> void: show_legal.emit())
	y += 68.0
	_btn(tr("ANA MENÜ"), y, "ghost", func() -> void: to_menu.emit())

## Ses düğmesi yazısı değişince paneli yeniden kur.
##
## ── KARARTMA BİRİKİYORDU ─────────────────────────────────────────────────
## `_build()` tam ekran bir karartma (`ColorRect`, alfa 0.76) ekliyor ve onu
## `self`in çocuğu yapıyor; buradaki yeniden kurma ise YALNIZ `_panel`i
## siliyordu. Ses düğmesine her basışta bir karartma daha ekleniyor, hiçbiri
## silinmiyordu: üç basıştan sonra ekran neredeyse tamamen kararıyor ve
## oyuncu altındaki masayı göremiyor. Panel değil, TÜM çocuklar silinmeli.
func _build_inner() -> void:
	for c in get_children():
		c.queue_free()
	_build()

func _btn(txt: String, y: float, kind: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = txt
	b.position = Vector2(40.0, y)
	b.custom_minimum_size = Vector2(_panel.size.x - 80.0, 64.0)
	b.size = b.custom_minimum_size
	b.focus_mode = Control.FOCUS_NONE
	UiKit.apply_button(b, Color(accent), kind, _font, 24)
	b.pressed.connect(cb)
	_panel.add_child(b)

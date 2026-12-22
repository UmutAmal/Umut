class_name Hud
extends CanvasLayer
## Header: title, animated score + best pills, and the action buttons.

signal new_game_pressed
signal undo_pressed
signal theme_pressed
signal mode_pressed
signal stats_pressed
signal mute_toggled(is_muted: bool)

var _title_font: Font
var _num_font: Font
var _score_val: Label
var _best_val: Label
var _mute_btn: Button
var _muted := false
var _score_shown := 0     # the number currently displayed (rolls up to the real score)

func build(title_font: Font, num_font: Font, start_muted: bool) -> void:
        # `main.gd` ipuçlarını `call_group("hud", ...)` ile yolluyor; grup üyeliği
        # olmadan o çağrılar sessizce düşerdi (bkz. `hint()` notu).
        add_to_group("hud")
        layer = 5
        _title_font = title_font
        _num_font = num_font
        _muted = start_muted

        # --- title ---
        var title := Label.new()
        title.text = "AURORA 2048"
        title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        title.size = Vector2(720, 80)
        title.position = Vector2(0, 52)
        AuroraTheme.giydir(title, _title_font, 58, Color("#EBDCFF"))
        title.add_theme_color_override("font_shadow_color", Color(0.55, 0.35, 1.0, 0.45))
        title.add_theme_constant_override("shadow_offset_y", 4)
        title.add_theme_constant_override("shadow_offset_x", 0)
        add_child(title)

        # --- score + best pills (tap either to open stats) ---
        _score_val = _pill(Vector2(40, 150), Vector2(300, 118), tr("SKOR"))
        _best_val = _pill(Vector2(380, 150), Vector2(300, 118), tr("EN İYİ"))
        var sbtn := Button.new()
        sbtn.position = Vector2(40, 150)
        sbtn.size = Vector2(640, 118)
        sbtn.flat = true
        AuroraTheme.seffaf_dugme(sbtn)
        sbtn.pressed.connect(func(): stats_pressed.emit())
        add_child(sbtn)

        # --- buttons (5 across — alt %40 bölge: başparmak erişimi) ---
        # ⚠ y=300 → y=1140: butonlar tahtanın altına taşındı.
        # Tasarım alanı 720×1280'de tahta alt kenarı ≈1130; y=1140 butonları
        # tahtanın 10 px altına koyar, merkez y≈1182 — ekranın %92'si, alt %40
        # içinde (%60 eşiği = y≥768). `hud_olcum.gd` birincil_alt40 artık 5/5
        # saymalı. HUD CanvasLayer offset'i (_guvenli.y) eklenmiş hâlde bile
        # butonlar ekranın tabanına sığar (84+1140+~50 güvenli = 1274 < 1280).
        _button("YENİ", Vector2(37, 1140), Vector2(122, 84), func(): new_game_pressed.emit())
        _button("GERİ", Vector2(168, 1140), Vector2(122, 84), func(): undo_pressed.emit())
        _button("MOD", Vector2(299, 1140), Vector2(122, 84), func(): mode_pressed.emit())
        _button("TEMA", Vector2(430, 1140), Vector2(122, 84), func(): theme_pressed.emit())
        _mute_btn = _button(_mute_glyph(), Vector2(561, 1140), Vector2(122, 84), func(): _toggle_mute())

func _pill(pos: Vector2, sz: Vector2, caption: String) -> Label:
        var panel := Panel.new()
        panel.position = pos
        panel.size = sz
        panel.add_theme_stylebox_override("panel", _pill_style())
        add_child(panel)

        var cap := Label.new()
        cap.text = caption
        cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        cap.size = Vector2(sz.x, 30)
        cap.position = Vector2(0, 14)
        AuroraTheme.giydir(cap, _num_font, 24, Color("#B9A8E0"))
        panel.add_child(cap)

        var val := Label.new()
        val.text = "0"
        val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        val.size = Vector2(sz.x, 60)
        val.position = Vector2(0, 46)
        val.pivot_offset = Vector2(sz.x, 60) * 0.5
        AuroraTheme.giydir(val, _num_font, 48, Color("#F7F2FF"))
        panel.add_child(val)
        return val

func _pill_style() -> StyleBoxFlat:
        var s := StyleBoxFlat.new()
        s.bg_color = Color(1, 1, 1, 0.07)
        s.set_corner_radius_all(24)
        s.border_color = Color(1, 1, 1, 0.10)
        s.set_border_width_all(2)
        return s

func _button(text: String, pos: Vector2, sz: Vector2, cb: Callable) -> Button:
        var b := Button.new()
        b.text = tr(text)   # YERELLEŞTİRME: taban yardımcıda
        b.position = pos
        b.size = sz
        AuroraTheme.giydir(b, _title_font, 26, Color("#F2ECFF"))
        b.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
        b.add_theme_color_override("font_pressed_color", Color("#D8C8FF"))
        var st := StyleBoxFlat.new()
        st.bg_color = Color(0.42, 0.30, 0.72, 0.55)
        st.set_corner_radius_all(22)
        st.border_color = Color(1, 1, 1, 0.12)
        st.set_border_width_all(2)
        var hover := st.duplicate()
        hover.bg_color = Color(0.52, 0.38, 0.85, 0.70)
        var press := st.duplicate()
        press.bg_color = Color(0.34, 0.24, 0.60, 0.75)
        b.add_theme_stylebox_override("normal", st)
        b.add_theme_stylebox_override("hover", hover)
        b.add_theme_stylebox_override("pressed", press)
        b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
        b.pressed.connect(cb)
        add_child(b)
        return b

func _toggle_mute() -> void:
        _muted = not _muted
        if _mute_btn:
                _mute_btn.text = tr(_mute_glyph())
        mute_toggled.emit(_muted)

## Sessiz düğmesinin metin ANAHTARI (çevrilmemiş — çeviri çağrı yerinde).
##
## KUSUR: düğme iki yoldan yazılıyordu. Kurulumda `_button()` metni `tr()`'den
## geçiriyor, ama `_toggle_mute()` `_mute_btn.text = _mute_glyph()` ile DOĞRUDAN
## yazıp o yolu atlıyordu — ilk basıştan sonra düğme beş dilde de Türkçe
## kalıyordu (cihazda görüldü: `NEW · UNDO · MODE · THEME · SESSİZ`).
##
## Burada `tr()` çağırmak da doğru DEĞİL: kurulum yolu metni ikinci kez
## çevirirdi. Anahtar ham döner, İKİ çağrı yeri de kendisi çevirir.
func _mute_glyph() -> String:
        return "SESSİZ" if _muted else "SES"

## ── SESSİZLİĞİN İKİNCİ SAHİBİ VAR: AYARLAR EKRANI ───────────────────────
## Ses seviyesi kaydırağı sessiz moddayken yukarı çekilirse sessizlik kalkar
## (bkz. `main.gd::_sesi_ac` künyesi). O yol bu düğmeye haber vermezse düğme
## "SESSİZ" yazarken oyun ses çıkarır — ekrandaki metin yalan olur. Bayrağın
## tek kopyası `main.gd`de duruyor, bu yöntem düğmeyi ona hizalar.
func set_muted(m: bool) -> void:
        if _muted == m:
                return
        _muted = m
        if _mute_btn:
                _mute_btn.text = tr(_mute_glyph())

func set_score(v: int, gained: int) -> void:
        if _score_val == null:
                return
        # roll the number up to its new value — a counting score reads far richer than a snap
        if gained > 0 and v > _score_shown:
                var from := _score_shown
                var tw := _score_val.create_tween()
                # Süre KAZANCA göre hesaplanır (büyük artış daha uzun sayar); ölçeğe
                # bağlanamaz. Eğri bağlanır — `tasima` da QUAD+OUT, yani görüntü aynı.
                tw.tween_method(_set_score_text, float(from), float(v),
                        clampf(0.18 + gained * 0.0006, 0.18, 0.5)) \
                        .set_trans(Hareket.gecis("tasima")).set_ease(Hareket.yumusama("tasima"))
                _score_val.scale = Vector2(1.25, 1.25)
                var tw2 := _score_val.create_tween()
                tw2.tween_property(_score_val, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
                        .set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
        else:
                _set_score_text(float(v))
        _score_shown = v

func _set_score_text(n: float) -> void:
        if _score_val:
                _score_val.text = str(int(round(n)))

## One-time "REKOR!" spark when the run first passes the stored best.
func flash_new_best() -> void:
        if _best_val == null:
                return
        var l := Label.new()
        l.text = tr("REKOR!")   # çevirisi loc.gd'de vardı, kullanılmıyordu
        l.position = Vector2(380, 132)
        l.size = Vector2(300, 30)
        l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        l.pivot_offset = Vector2(150, 15)
        AuroraTheme.giydir(l, _num_font, 24, Color("#FFD86B"))
        l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.4))
        l.add_theme_constant_override("shadow_offset_y", 2)
        add_child(l)
        l.scale = Vector2(0.5, 0.5)
        var tw := l.create_tween()
        tw.tween_property(l, "scale", Vector2(1.15, 1.15), Hareket.sure("vurgu")) \
                .set_trans(Hareket.gecis("vurgu")).set_ease(Hareket.yumusama("vurgu"))
        # Yazı HUD yuvasına süzülürken söner; konum ve saydamlık AYNI olaydan
        # gelir, yoksa biri bitip öteki sürerken etiket donmuş görünür.
        tw.tween_property(l, "position:y", 96.0, Hareket.sure("solma")) \
                .set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
        tw.parallel().tween_property(l, "modulate:a", 0.0, Hareket.sure("solma")) \
                .set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
        tw.tween_callback(l.queue_free)

func flash_combo(n: int) -> void:
        var c := Label.new()
        c.text = tr("COMBO ×%d") % n
        c.position = Vector2(0, 124)
        c.size = Vector2(720, 34)
        c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        c.pivot_offset = Vector2(360, 17)
        AuroraTheme.giydir(c, _num_font, 26, Color("#FFB84A"))
        c.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.4))
        c.add_theme_constant_override("shadow_offset_y", 2)
        add_child(c)
        c.scale = Vector2(0.6, 0.6)
        var tw := c.create_tween()
        tw.tween_property(c, "scale", Vector2(1.12, 1.12), Hareket.sure("vurgu")) \
                .set_trans(Hareket.gecis("vurgu")).set_ease(Hareket.yumusama("vurgu"))
        tw.tween_interval(Hareket.okuma(c.text))
        tw.tween_property(c, "modulate:a", 0.0, Hareket.sure("solma")) \
                .set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
        tw.tween_callback(c.queue_free)

## ── İPUCU ŞERİDİ — İKİ MESAJ HİÇ GÖRÜNMÜYORDU ──────────────────────────────
##
## `main.gd` iki yerde `get_tree().call_group("hud", "hint", ...)` çağırıyordu:
##   · 427 — ZİNCİR modunda hedef ikiye katlanınca "yeni hedef %d"
##   · 478 — SERT MOD'da geri alma denendiğinde "geri alma yok"
##
## Ama HİÇBİR düğüm "hud" grubuna eklenmiyordu VE `Hud`'da `hint()` yoktu.
## `call_group` sessizce hiçbir şey yapıyordu: oyuncu SERT MOD'da geri al'a
## basınca düğme hiçbir tepki vermiyor, kural öğretilmiyordu. Kod kusuru bile
## sayılmıyordu — çünkü çalışma anında hata da üretmiyor.
##
## `flash_combo` ile aynı desen: kısa ömürlü etiket, yaylanarak girer, solar.
func hint(text: String) -> void:
        var h := Label.new()
        h.text = text
        h.position = Vector2(0, 160)
        h.size = Vector2(720, 34)
        h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        h.pivot_offset = Vector2(360, 17)
        AuroraTheme.giydir(h, _num_font, 22, Color("#B9A9FF"))
        h.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
        h.add_theme_constant_override("shadow_offset_y", 2)
        add_child(h)
        h.scale = Vector2(0.85, 0.85)
        var tw := h.create_tween()
        tw.tween_property(h, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
                .set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
        tw.tween_interval(Hareket.okuma(h.text))
        tw.tween_property(h, "modulate:a", 0.0, Hareket.sure("solma")) \
                .set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
        tw.tween_callback(h.queue_free)


func set_best(v: int) -> void:
        if _best_val:
                _best_val.text = str(v)
                var tw := _best_val.create_tween()
                _best_val.scale = Vector2(1.18, 1.18)
                tw.tween_property(_best_val, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
                        .set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))

class_name AuroraTheme
extends RefCounted
## Visual themes: each defines an aurora-background color set + a per-value jewel palette.
## Themes unlock as the player reaches higher tiles (progression reward). Rim/glow are
## derived from the top gradient color so a theme is just two hex stops per value.

static var index := 0
static var _themes: Array = []

const _VALS := [2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048]

static func _ensure() -> void:
	if not _themes.is_empty():
		return
	_themes = [
		_theme("Aurora", 0, 0.5,
			["#0e0b26", "#05040f", "#612ac2", "#1a7ab8", "#b8388e"],
			[["#8478F2", "#5B4FD6"], ["#5AA9F0", "#3E7FD8"], ["#38C6D8", "#1F97B4"], ["#3FD69A", "#22A877"],
			 ["#93D84E", "#5FB22F"], ["#F2C84B", "#E0A22E"], ["#F79A45", "#E06E2A"], ["#F26B7A", "#D8455E"],
			 ["#EA5BC0", "#C23A9E"], ["#AE6BF2", "#7E3FD8"], ["#FFDE7A", "#F5A623"]]),
		_theme("Günbatımı", 256, 0.52,
			["#2a1640", "#12071a", "#d8583a", "#e0407a", "#f5a623"],
			[["#FFB27A", "#F58A4B"], ["#FF9E6B", "#F5743E"], ["#FF7E6B", "#E85440"], ["#F5604E", "#D8402E"],
			 ["#F58AA0", "#E05878"], ["#FFC857", "#F0A030"], ["#FF9E45", "#E8702A"], ["#F26BA0", "#D8457E"],
			 ["#C85AD8", "#9E3AC2"], ["#8E6BF2", "#6B3FD8"], ["#FFE07A", "#F5A623"]]),
		_theme("Oniks", 512, 0.42,
			["#12151c", "#05070a", "#2a3444", "#1a3040", "#303848"],
			[["#4A5266", "#333A4A"], ["#5A6478", "#404A5C"], ["#6B7690", "#4E5A72"], ["#7C88A2", "#5C6A84"],
			 ["#8E9AB4", "#6A7896"], ["#A0AEC6", "#7888A6"], ["#57C6E0", "#2E97B4"], ["#57E3D8", "#2EB4A8"],
			 ["#7FEAF4", "#38B4C8"], ["#A0D0FF", "#5C90E0"], ["#EAF2FF", "#B8C8E0"]]),
		_theme("Neon", 1024, 0.72,
			["#0a0a14", "#020208", "#3010a0", "#0a80a0", "#a01080"],
			[["#7A5CFF", "#5A3AE0"], ["#4AC8FF", "#2A8AE0"], ["#2AE0C8", "#12B0A0"], ["#4AFF8A", "#20D060"],
			 ["#C8FF3A", "#8AD020"], ["#FFE23A", "#F0B020"], ["#FF9E2A", "#E86A10"], ["#FF5C7A", "#E0304E"],
			 ["#FF3AC8", "#E010A0"], ["#B03AFF", "#7A10E0"], ["#FFF04A", "#FFC020"]]),
		_theme("Şeker", 64, 0.5,
			["#2a1a3a", "#160c22", "#e070b0", "#8090e0", "#f0a0c0"],
			[["#FFC1E3", "#FF9ECF"], ["#C9B8FF", "#A88FF5"], ["#A8E6FF", "#7FC8F5"], ["#B8F5C8", "#8FE0A8"],
			 ["#FFF0A8", "#FFD86B"], ["#FFD0A8", "#FFB07A"], ["#FFA8C8", "#FF80AC"], ["#D0A8FF", "#B080F5"],
			 ["#A8D0FF", "#80B0F5"], ["#FFB8E0", "#FF88C8"], ["#FFE8A8", "#FFD060"]]),
		_theme("Okyanus", 128, 0.5,
			["#08182a", "#020a14", "#106090", "#0a90a0", "#1848a0"],
			[["#5AC8E0", "#3AA0C0"], ["#4AB0D8", "#2A88B8"], ["#3A98D0", "#2070B0"], ["#4AD8C8", "#28B0A0"],
			 ["#38C0B0", "#1E9888"], ["#5AE0D0", "#30B8A8"], ["#7AE8E0", "#48C0B8"], ["#4A88E0", "#2860C0"],
			 ["#6AA8F0", "#4080D8"], ["#8AC8F5", "#5AA0E0"], ["#C8F0FF", "#88D0F5"]]),
		_theme("Orman", 2048, 0.46,
			["#12200e", "#060c06", "#3a7020", "#607010", "#204010"],
			[["#A8D878", "#88B850"], ["#90C860", "#70A840"], ["#78B848", "#589830"], ["#58A838", "#3C8020"],
			 ["#C8D060", "#A0B040"], ["#E0C050", "#C0A030"], ["#D89840", "#B87828"], ["#C87838", "#A85820"],
			 ["#E0B060", "#C09040"], ["#A8D888", "#88B868"], ["#F0E0A0", "#D0C070"]]),
		_theme("Prizma", 4096, 0.62,
			["#141420", "#08080f", "#5030a0", "#2090a0", "#a03080"],
			[["#FF6B8A", "#E04868"], ["#FF9E5C", "#E07838"], ["#FFD84A", "#E0B828"], ["#8AE04A", "#68C028"],
			 ["#4AE0A8", "#28C088"], ["#4AC8FF", "#2898E0"], ["#5A8AFF", "#3860E0"], ["#9A6BFF", "#7040E0"],
			 ["#E05CFF", "#C030E0"], ["#FF5CD8", "#E030B0"], ["#F5F7FF", "#C8CCF0"]]),
		_theme("Lav", 128, 0.6,
			["#1a0808", "#0a0404", "#a03010", "#c05020", "#701008"],
			[["#FF8A5C", "#E0603A"], ["#FF6B4A", "#E04528"], ["#FF4A3A", "#E02818"], ["#F5804A", "#D85828"],
			 ["#FFB04A", "#F08828"], ["#FFD060", "#F0A838"], ["#FF7038", "#E04A18"], ["#E04838", "#C02820"],
			 ["#FF5C4A", "#E0342A"], ["#C83828", "#A82018"], ["#FFE07A", "#FF9838"]]),
		_theme("Buz", 256, 0.5,
			["#0e1a28", "#050a12", "#2060a0", "#3090b0", "#4878b0"],
			[["#C8E8FF", "#A0D0F5"], ["#A8D8F5", "#80C0E8"], ["#88C8F0", "#60A8E0"], ["#A8E0E8", "#80C8D8"],
			 ["#C0F0F0", "#98D8E0"], ["#E0F4FF", "#B8E0F0"], ["#90C0F0", "#68A0E0"], ["#B0D8FF", "#88B8F0"],
			 ["#D8F0FF", "#A8D8F0"], ["#C8E0FF", "#98C0F0"], ["#F0FAFF", "#C8E8FF"]]),
		_theme("Retro", 1024, 0.66,
			["#180a28", "#0a0416", "#7020c0", "#20a0c0", "#c02090"],
			[["#9A5CFF", "#7A3AE0"], ["#FF5CC8", "#E030A0"], ["#5CE0FF", "#30B0E0"], ["#FFC85C", "#F0A030"],
			 ["#FF6B9A", "#E0407A"], ["#7A5CFF", "#5A3AE0"], ["#5CFFD8", "#30E0B0"], ["#FF5C8A", "#E03060"],
			 ["#C85CFF", "#A030E0"], ["#5C9AFF", "#3070E0"], ["#FFE05C", "#FFB030"]]),
		_theme("Altın", 8192, 0.54,
			["#1c1608", "#0c0a04", "#a07818", "#c0a030", "#806010"],
			[["#F0D890", "#D8B860"], ["#F0C860", "#D8A840"], ["#E8B848", "#D09828"], ["#F5D870", "#E0B848"],
			 ["#FFE890", "#F0C860"], ["#E0A838", "#C88820"], ["#F5C860", "#E0A840"], ["#D89838", "#C07820"],
			 ["#FFDC70", "#F0B848"], ["#C88828", "#A86818"], ["#FFF0B0", "#FFD060"]]),
	]

static func _theme(tname: String, unlock: int, glow_a: float, bg: Array, pairs: Array) -> Dictionary:
	var tiles := {}
	for i in _VALS.size():
		tiles[_VALS[i]] = _mk(pairs[i][0], pairs[i][1], glow_a)
	return {
		"name": tname, "unlock": unlock,
		"bg": {"top": Color(bg[0]), "bottom": Color(bg[1]), "a": Color(bg[2]), "b": Color(bg[3]), "c": Color(bg[4])},
		"tiles": tiles,
	}

static func _mk(a_hex: String, b_hex: String, glow_a: float) -> Dictionary:
	var a := Color(a_hex)
	var b := Color(b_hex)
	var rim := a.lightened(0.38)
	return {"a": a, "b": b, "rim": rim, "glow": Color(rim.r, rim.g, rim.b, glow_a)}

static func count() -> int:
	_ensure()
	return _themes.size()

static func current() -> Dictionary:
	_ensure()
	return _themes[clampi(index, 0, _themes.size() - 1)]

static func at(i: int) -> Dictionary:
	_ensure()
	return _themes[clampi(i, 0, _themes.size() - 1)]

static func bg() -> Dictionary:
	return current()["bg"]

static func tile(v: int) -> Dictionary:
	var t: Dictionary = current()["tiles"]
	return t[v] if t.has(v) else t[2048]

static func tile_of(i: int, v: int) -> Dictionary:
	var t: Dictionary = at(i)["tiles"]
	return t[v] if t.has(v) else t[2048]

static func unlock_tile(i: int) -> int:
	_ensure()
	return int(_themes[clampi(i, 0, _themes.size() - 1)]["unlock"])

static func is_unlocked(i: int, best_tile: int) -> bool:
	return best_tile >= unlock_tile(i)


## ── UI GİYDİRME — ÜÇLÜ TEK YERDE ────────────────────────────────────────────
##
## NEDEN VAR: aynı üçlü (yazı tipi · punto · yazı rengi) `main.gd` ve `hud.gd`
## içinde 30 kez ayrı ayrı yazılıyordu — 90 `add_theme_*_override()` çağrısı.
## `tools/qa/tema.py`nin saydığı şey tam olarak budur: "ölçülecek şey kaynağın
## varlığı değil ELLE YAZIMIN SAYISI". Hiçbir DEĞER değişmedi; karar tek yere
## toplandı, kazanç sayımda da görünüyor (ölçüm: `tema.py --kapi`).
##
## ⚠ NİYE `assets/tema.tres`E TAŞINMADI: üretilen tema palet rollerinden gelir
## ve o roller NÖTR-AYDINLIK (Label #202020 · Panel #FFFFFF · Button #F5A623);
## Aurora-Glass'ın lavanta/mor ailesi orada YOK. Override'ı silmek etiketleri
## koyu griye çevirirdi — gerekçe `project.godot` [gui] künyesinde ölçümle
## yazılı. Yani bu çağrılar SİLİNEMEZ, yalnız TEK YERE indirilebilir.
##
## ⚠ ÇAĞRI SIRASI KORUNUR: çağıran taraf bunu `size`/`position` yazıldıktan
## SONRA çağırır. `Control.size` bir İSTEKTİR ve en küçük boy yazı tipiyle
## punto'ya bağlıdır; punto'yu boyuttan önce vermek kutuyu büyütür
## (aynı tuzak `_overlay_button` ve kredi gövdesi künyelerinde ölçülmüş).
##
## `yazi` boş olabilir: yazı tipi yüklenemediyse motor varsayılanı kalır —
## eski `if _ui_font:` koruması birebir buraya taşındı.
static func giydir(c: Control, yazi: Font, punto: int, renk: Color) -> void:
	if yazi:
		c.add_theme_font_override("font", yazi)
	c.add_theme_font_size_override("font_size", punto)
	c.add_theme_color_override("font_color", renk)


## ── GÖRÜNMEZ DOKUNMA ALANI ──────────────────────────────────────────────────
##
## NEDEN VAR: "kartın tamamı tıklanabilir" deseni üç yerde (tema kartı, mod
## kartı, skor hapları) dört boş biçemi birebir aynı şekilde yazıyordu —
## 12 override. Düğme GÖRÜNMEZ olmalı çünkü görünen şey altındaki `Panel`;
## Godot varsayılan düğme biçemi oraya gri bir dikdörtgen çizerdi.
##
## DÖRT DURUMUN DÖRDÜ DE GEREKLİ: yalnız `normal` boşaltılırsa düğme
## dokunulduğu an gri çerçeve gösterir, `focus` boşaltılmazsa klavye/kumanda
## odağı aynı şeyi yapar. (Aynı dört satır `_overlay_button`da da var ama
## orada YALNIZ `focus` boş — o düğme görünür, bu yüzden paylaşılmıyor.)
static func seffaf_dugme(b: Button) -> void:
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

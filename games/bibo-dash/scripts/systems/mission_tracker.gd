extends Node
class_name MissionTracker
## Subway-Surfers-style layered missions: 3 concurrent goals ride on top of the
## endless run. Complete all in a set -> mission level up (score multiplier).
## Progress persists across runs (SaveBus).

signal mission_done(text: String)
signal set_level_up(level: int)

## The pool cycles; targets scale with mission_level so it never runs dry.
const POOL := [
	{ "type": "donuts", "base": 15, "text": "%d donut topla" },
	{ "type": "near_miss", "base": 8, "text": "%d kez sıyır (near-miss)" },
	{ "type": "jump_clear", "base": 6, "text": "%d kasanın üstünden atla" },
	{ "type": "slide_clear", "base": 5, "text": "%d bariyer altından kay" },
	{ "type": "distance", "base": 300, "text": "Tek koşuda %dm koş" },
	# "FEVER yak" ARTIK YANLIŞ: ölçer dolunca kendiliğinden bir şey olmuyor,
	# oyuncu ATILIM ya da ZİYAFET olarak HARCIYOR. Görev metni oyunun gerçekte
	# ne yaptığını anlatmalı; yoksa oyuncu olmayan bir düğmeyi arar.
	{ "type": "fever", "base": 1, "text": "%d kez yeteneğini harca" },
]

var level := 1
var active: Array = [] # 3 x {type, target, progress, text}

func _ready() -> void:
	add_to_group("missions")
	level = int(SaveBus.get_value("mission_level", 1))
	var saved: Array = SaveBus.get_value("mission_active", [])
	if saved is Array and saved.size() == 3:
		active = saved
	else:
		_deal()

func _deal() -> void:
	active.clear()
	var idx: Array = []
	for i in POOL.size():
		idx.append(i)
	idx.shuffle()
	for i in 3:
		var def: Dictionary = POOL[idx[i]]
		var target := int(def["base"]) * level
		# ŞABLON SAKLANIR, BİÇİMLENMİŞ METİN DEĞİL. Eskiden burada
		# `String(def["text"]) % target` biçimlenip KAYDA yazılıyordu; görev
		# metni o anki dilde donuyor ve oyuncu dili değiştirince eski dilde
		# kalıyordu (üstelik kayıt Türkçeyse Almanca oyunda Türkçe görünüyordu).
		# Şablonu saklayıp çizim anında `metin()` ile çevirmek bunu kökten
		# çözer ve eski kayıtlarla da uyumludur.
		active.append({ "type": def["type"], "target": target, "progress": 0,
			"text": String(def["text"]) })
	_save()


## Görev satırını O ANKİ dilde üretir.
## ESKİ KAYIT UYUMU: eski kayıtlarda `text` zaten biçimlenmiş (içinde "%d"
## yok). O durumda biçimleme atlanır — yoksa `%` işleci çalışma anında hata
## verir ve oyun görev panelinde çöker.
static func metin(m: Dictionary) -> String:
	var sablon := String(m.get("text", ""))
	var cev := TranslationServer.translate(sablon)
	if not cev.contains("%d"):
		return cev
	return cev % int(m.get("target", 0))

func on_event(type: String, amount := 1) -> void:
	var all_done := true
	for m in active:
		if m["progress"] < m["target"]:
			if m["type"] == type:
				if type == "distance":
					m["progress"] = maxi(m["progress"], amount) # single-run best
				else:
					m["progress"] = mini(m["progress"] + amount, m["target"])
				if m["progress"] >= m["target"]:
					mission_done.emit(metin(m))
			if m["progress"] < m["target"]:
				all_done = false
	_save()
	if all_done and active.size() == 3:
		level += 1
		SaveBus.set_value("mission_level", level)
		set_level_up.emit(level)
		_deal()

func score_multiplier() -> float:
	return 1.0 + float(level - 1) * 0.1 # each set makes every run richer

func _save() -> void:
	SaveBus.set_value("mission_active", active)

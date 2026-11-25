extends SceneTree
## SONUÇ KARTI TAŞMA ÖLÇÜMÜ — beş dilde. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Sonuç paneline TUR KARNESİ satırı eklendi (`BSH_STATS`: kaç kasa, kaç
## vatandaş, en iyi kombo) ve düğmeler 28 px aşağı kaydı. Panel yüksekliği
## 330 → 360 yapıldı ama bu TÜRKÇE metne göre bir ayardır: Almanca
## ("%d KISTEN · %d BÜRGER · BESTE COMBO %d") ve Fransızca belirgin daha uzun.
##
## Godot etiketi/düğmesi metin sığmazsa KENDİLİĞİNDEN genişler — yani `size`
## atamak genişliği GARANTİ ETMEZ. Taşma yalnız o dilde, yalnız o ekranda
## görünür; Türkçe koşan bir geliştirici asla fark etmez. Bu yüzden ölçüm
## beş dilde GERÇEK dikdörtgenler üzerinden yapılır.
const DILLER := ["tr", "en", "de", "es", "fr"]
var _i := 0
var _f := 0
var _m: Node
var _hata := 0

func _initialize() -> void:
	_kur()

func _kur() -> void:
	TranslationServer.set_locale(DILLER[_i])
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)
	_f = 0

func _panel_bul() -> Panel:
	var kat = _m.get("_results")
	if kat == null or not is_instance_valid(kat):
		return null
	for c in (kat as Node).get_children():
		if c is Panel:
			return c as Panel
	return null

func _process(_d: float) -> bool:
	_f += 1
	if _f < 20:
		return false
	if _f == 20:
		# Kazanılmış bir tur sonucu zorla açılır — oynamadan panel görülmez.
		_m.call("_show_results", true, "gold")
		return false
	if _f < 26:
		return false
	var p := _panel_bul()
	if p == null:
		print("[sonuç] %s: panel açılmadı" % DILLER[_i])
		_hata += 1
	else:
		for c in p.get_children():
			if not (c is Control):
				continue
			var r := (c as Control).get_rect()
			if r.position.x < -1.0 or r.position.y < -1.0 \
				or r.end.x > p.size.x + 1.0 or r.end.y > p.size.y + 1.0:
				print("[sonuç] %s: %s panelden taşıyor — %s (panel %s)"
					% [DILLER[_i], c.name, str(r), str(p.size)])
				_hata += 1
	_m.queue_free()
	_m = null
	_i += 1
	if _i >= DILLER.size():
		print("[sonuç] %s" % ("beş dilde de taşma yok" if _hata == 0 else "%d taşma" % _hata))
		quit(0 if _hata == 0 else 1)
		return true
	_kur()
	return false

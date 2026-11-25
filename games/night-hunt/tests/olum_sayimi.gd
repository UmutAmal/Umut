extends SceneTree
## ÖLÜM SAYILIYOR MU — düşman öldüğünde ne oluyor?
##
## BULUNAN KUSUR (2026-08-31, cihaz günlüğünden):
##
##     SCRIPT ERROR: Trying to assign value of type 'int' to a variable of
##     type 'Dictionary'.   at: _on_enemy_died (res://scripts/main.gd:981)
##
## `yetenek.olum_bildir()` `[mermi, can]` yani `[int, float]` döndürüyordu;
## `main.gd` ise sözlük listesi bekleyip `var od: Dictionary = odul` yazıyordu.
## `Array` tipsiz olduğu için DERLEME TEMİZ GEÇİYORDU — hata yalnız bir düşman
## öldüğünde, çalışma anında patlıyordu. GDScript o satırda KESİYOR, yani
## `kills += 1`, `score += 100` ve `_hud.set_score()` HİÇ ÇALIŞMIYORDU.
##
## Cihazda görülen belirti: 31 isabet → SCORE 310, ama "0 hunted". Puan yalnız
## isabetten geliyordu; tek bir ölüm sayılmamıştı.
##
## DERS: `_on_enemy_died` bir SİNYAL işleyicisidir. Sinyal işleyicisindeki
## çalışma-anı hatası oyunu çökertmez, yalnız o çağrıyı yarıda keser — yani
## SESSİZDİR. Bu depoda üçüncü sessiz-yol kusuru (`call_group`, `has_method`,
## şimdi de sinyal işleyicisi).
##
## Test düşmanı OYUNUN KENDİ YOLUNDAN öldürür (`hit()` → `die()` → `died`
## sinyali) ve sayaçların gerçekten ilerlediğini ölçer. Exit 0 = PASS.
var _m: Node
var _f := 0

func _initialize() -> void:
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	var dusmanlar: Array = _m.get("enemies")
	if dusmanlar.is_empty():
		print("[sayım] düşman yok — ölçüm boşa geçiyor"); quit(1); return true
	var hud = _m.get("_hud")
	if hud == null:
		print("[sayım] hud yok"); quit(1); return true

	# ── YETENEK ÖDÜL YOLUNU DA ZORLA ───────────────────────────────────────
	# Ödül dalları yalnız ilgili yetenek kuşanılmışsa çalışır. Kuşanılmazsa
	# `for` döngüsü boş döner ve tip uyuşmazlığı ORTAYA ÇIKMAZ — test o hâlde
	# boşa geçerdi. İkisi de kuşandırılır.
	var yet = _m.get("yetenek")
	var kusanildi := 0
	if yet != null:
		for a in ["geri_kazanim", "kan_bedeli"]:
			if bool(yet.call("sec", a)):
				kusanildi += 1
	if kusanildi == 0:
		print("[sayım] ödül yeteneği kuşanılamadı — tip yolu ölçülemez")
		quit(1)
		return true

	# ── DÖRT ÖLÜM, TEK DEĞİL ───────────────────────────────────────────────
	# Ödüller "her kaçıncı ölümde" kuralına bağlı: geri kazanım her 2., kan
	# bedeli her 3. ölümde. Tek düşman öldürmek boş bir ödül listesi döndürür
	# ve tip uyuşmazlığı HİÇ ORTAYA ÇIKMAZ — karşı-denetimde ölçüldü, bozuk
	# sözleşmeyle bile test geçiyordu. En az dört ölüm iki dalı da tetikler.
	var hata := 0
	var oldurulen := 0
	for kurban in dusmanlar.duplicate():
		if not is_instance_valid(kurban) or not bool(kurban.get("alive")):
			continue
		var k0 := int(_m.get("kills"))
		var s0 := int(_m.get("score"))
		kurban.call("hit", 0, 100000.0, Vector2.ZERO)
		if bool(kurban.get("alive")):
			continue
		oldurulen += 1
		if int(_m.get("kills")) != k0 + 1:
			print("[sayım] %d. ölümde KILLS İLERLEMEDİ: %d → %d" % [
				oldurulen, k0, int(_m.get("kills"))])
			hata += 1
		if int(_m.get("score")) <= s0:
			print("[sayım] %d. ölümde SCORE İLERLEMEDİ: %d → %d" % [
				oldurulen, s0, int(_m.get("score"))])
			hata += 1
	if oldurulen < 4:
		print("[sayım] yalnız %d düşman öldürülebildi — ödül dalları tetiklenmez" % oldurulen)
		quit(1)
		return true

	# HUD gerçekten haberdar edildi mi? (İşleyici yarıda kesilirse edilmez.)
	if int(hud.get("_kills")) != int(_m.get("kills")):
		print("[sayım] HUD HABERSİZ: hud=%d gerçek=%d" % [
			int(hud.get("_kills")), int(_m.get("kills"))])
		hata += 1

	if hata > 0:
		print("[sayım] %d kusur" % hata); quit(1); return true
	print("[sayım] %d ölüm sayıldı · kills=%d score=%d · HUD güncel · %d ödül yeteneği kuşanıldı"
		% [oldurulen, int(_m.get("kills")), int(_m.get("score")), kusanildi])
	quit(0)
	return true

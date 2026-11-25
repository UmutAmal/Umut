extends SceneTree
## OTOMATİK ATEŞ YAKINDA ÇALIŞIYOR MU?
##
## Otomatik şema bu oyunun VARSAYILAN kontrol şeması: oyuncu yalnız nişan alır,
## tetik oyundadır (`touch_controls.gd` künyesi, Dead Trigger 2 araştırması).
## Tetiği `_hedef_nisanda()` çekiyor.
##
## BULUNAN KUSUR (2026-08-31): ölçüt tek başına AÇISAL bir koniydi (7°). Ama
## düşmanın gövdesi oyuncunun merkezinden HER ZAMAN 24 px yukarıda; sabit bir
## dikey kaymanın açısı ise mesafe küçüldükçe BÜYÜR:
##
##     663 px → 2.1° ✓ | 210 px → 6.6° ✓ | 159 px → 8.7° ✗ | 66 px → 21.3° ✗
##
## Yani otomatik ateş, düşman yaklaştıkça — tam gerektiği anda — çalışmayı
## bırakıyordu. Emülatörde ölçüldü: yatay nişanla üç tur, SIFIR isabet, şarjör
## dolu, oyuncu öldü.
##
## Test oyuncuyu ve TEK bir düşmanı elle konumlandırır, nişanı YATAY tutar ve
## düşmanı uzaktan yakına yürütür. Ölçüt: menzil içindeki HER mesafede hedef
## tanınmalı. Exit 0 = PASS.
const MESAFELER := [500.0, 400.0, 300.0, 210.0, 160.0, 110.0, 70.0, 45.0]
## Gövdenin oyuncu merkezine göre dikey kayması — ölçülmüş değer.
const DY := -24.0

var _m: Node
var _f := 0

func _initialize() -> void:
	_m = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	var p = _m.get("player")
	var dusmanlar: Array = _m.get("enemies")
	if p == null or dusmanlar.is_empty():
		print("[oto] oyuncu ya da düşman yok — ölçüm boşa geçiyor"); quit(1); return true

	# TEK düşman kalsın: ötekiler yanlışlıkla koniye girip testi boşa geçirmesin.
	var hedef = dusmanlar[0]
	var tek: Array = [hedef]
	_m.set("enemies", tek)

	p.set("aim", Vector2.RIGHT)          # YATAY nişan — oyuncunun doğal duruşu
	var px: Vector2 = p.global_position
	var menzil: float = float(p.get("weapon").get("range", 400.0))

	var basarisiz: Array[String] = []
	for uz in MESAFELER:
		if uz > menzil:
			continue
		# Gövdeyi (ve tüm uzuvları) istenen yere taşı: `torso_position()`
		# gövdeyi okur, düğümü değil.
		var hedef_nokta := px + Vector2(uz, DY)
		var kayma: Vector2 = hedef_nokta - hedef.call("torso_position")
		for b in hedef.get("bodies"):
			b.global_position += kayma
		if not bool(_m.call("_hedef_nisanda")):
			basarisiz.append("%.0f px" % uz)

	# KARŞI ÖLÇÜM: kural her şeye "evet" demiyor olmalı. Düşman AÇIKÇA nişanın
	# dışındayken (yukarıda ve uzakta) hedef SAYILMAMALI — yoksa test, otomatik
	# ateşi her zaman açan bozuk bir kuralı da geçirirdi.
	var uzak := px + Vector2(300.0, -300.0)
	var k2: Vector2 = uzak - hedef.call("torso_position")
	for b in hedef.get("bodies"):
		b.global_position += k2
	var yanlis_pozitif := bool(_m.call("_hedef_nisanda"))

	var hata := 0
	if not basarisiz.is_empty():
		print("[oto] YAKINDA HEDEF TANINMIYOR: %s" % ", ".join(basarisiz))
		hata += 1
	if yanlis_pozitif:
		print("[oto] YANLIŞ POZİTİF: 45° yukarıdaki düşman da hedef sayıldı")
		hata += 1
	if hata > 0:
		print("[oto] %d kusur" % hata); quit(1); return true
	print("[oto] %d mesafenin hepsinde hedef tanındı · nişan dışı düşman reddedildi"
		% MESAFELER.size())
	quit(0)
	return true

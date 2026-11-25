extends SceneTree
## UÇURUM — dünyanın altında ölüm düzlemi var mı?
##
## CİHAZDA GÖRÜLDÜ (2026-08-31, kanyon haritası): zemin kesintili, aralarında
## dipsiz boşluklar var. `ragdoll.gd` zemin bulamayınca "düşmeye başla" diyor
## ve SONSUZA KADAR düşüyor; `player.gd` de `is_on_floor()` false olduğu sürece
## yerçekimiyle iniyor. Hiçbiri bir tabana çarpmıyor, çünkü taban yoktu.
##
## İki ayrı kilit üretiyordu:
##   · Düşen DÜŞMAN `alive` kalır → `live` asla 0 olmaz → dalga hiç bitmez.
##     (Bu, `dusman_takip.gd`'deki kilidin haritaya bağlı İKİNCİ biçimi:
##     orada düşman yanından geçip gidiyordu, burada altından.)
##   · Düşen OYUNCU ne ölür ne yere değer → oyun sessizce donar, oyuncunun
##     tek çıkışı uygulamayı zorla kapatmak.
##
## Test ikisini de dipsiz boşluğa ELLE atar ve oyunun tepki verdiğini ölçer.
## Exit 0 = PASS.
var _m: Node
var _f := 0
var _asama := 0
var _dusman_gitti := false

func _initialize() -> void:
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false

	if _asama == 0:
		var dusmanlar: Array = _m.get("enemies")
		if dusmanlar.is_empty():
			print("[uçurum] düşman yok — ölçüm boşa geçiyor"); quit(1); return true
		var once := _canli_sayisi()
		if once == 0:
			print("[uçurum] canlı düşman yok — ölçüm boşa geçiyor"); quit(1); return true
		# Bir düşmanı dipsiz boşluğa at: TÜM uzuvları birden, yoksa eklemler
		# gövdeyi geri çeker ve düşüş hiç gerçekleşmez.
		var kurban = dusmanlar[0]
		for b in kurban.get("bodies"):
			b.global_position += Vector2(0.0, 4000.0)
		_asama = 1
		return false

	if _asama == 1:
		# Birkaç kare: `_process` uçurum denetimini çalıştırsın, `queue_free`
		# sıraya girsin ve ağaçtan gerçekten çıksın.
		_asama = 2
		return false

	if _asama == 2:
		var dusmanlar2: Array = _m.get("enemies")
		var hayalet := 0
		for e in dusmanlar2:
			if is_instance_valid(e) and bool(e.get("alive")) \
					and float(e.call("torso_position").y) > 600.0:
				hayalet += 1
		if hayalet > 0:
			print("[uçurum] DÜŞEN DÜŞMAN HÂLÂ SAYILIYOR (%d) — dalga hiç bitmez" % hayalet)
			quit(1)
			return true
		_dusman_gitti = true
		# Şimdi oyuncuyu at.
		var p = _m.get("player")
		if p == null:
			print("[uçurum] oyuncu yok"); quit(1); return true
		if bool(p.get("down")):
			print("[uçurum] oyuncu zaten ölü — ölçüm boşa geçiyor"); quit(1); return true
		# Dokunulmazlık penceresini AÇIK bırak: uçurum ölümü onu AŞMALI.
		p.set("_dokunulmaz", 99.0)
		p.global_position += Vector2(0.0, 4000.0)
		_asama = 3
		return false

	if _asama == 3:
		_asama = 4
		return false

	var p2 = _m.get("player")
	var hata := 0
	if not bool(p2.get("down")):
		print("[uçurum] OYUNCU DÜŞTÜ AMA ÖLMEDİ — dünyanın altında sonsuza kadar iniyor")
		hata += 1
	var hud = _m.get("_hud")
	if hud != null:
		var kok = hud.get("_sonuc_kok")
		if kok == null or not is_instance_valid(kok):
			print("[uçurum] uçurum ölümünde SONUÇ PANELİ AÇILMADI")
			hata += 1
	if not _dusman_gitti:
		print("[uçurum] düşman aşaması hiç ölçülmedi")
		hata += 1
	if hata > 0:
		print("[uçurum] %d kusur" % hata); quit(1); return true
	print("[uçurum] düşen düşman dalgadan düştü · düşen oyuncu öldü · sonuç paneli açıldı")
	quit(0)
	return true


func _canli_sayisi() -> int:
	var n := 0
	for e in _m.get("enemies"):
		if is_instance_valid(e) and bool(e.get("alive")):
			n += 1
	return n

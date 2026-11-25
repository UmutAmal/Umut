extends SceneTree
## DOKUNMATİK KONTROL GERÇEKTEN ÇALIŞIYOR MU. Exit 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## 2026-08-19'a kadar bu oyun TELEFONDA HİÇ OYNANAMIYORDU: hareket, zıplama,
## nişan, ateş, şarjör ve silah değiştirmenin tamamı klavye/fareye bağlıydı.
## Dokunmatik katman eklendi. "Eklendi" demek yetmez — girdiden davranışa kadar
## zincirin çalıştığı ölçülmeli, yoksa mağazaya oynanamayan bir oyun gider.
##
## Test GERÇEK girdi olayları üretir (`InputEventScreenTouch`/`Drag`), sahte
## çağrı yapmaz. Zincirin herhangi bir halkası kopuksa yakalar.
##
## ── ÖLÇÜM TUZAĞI (ilk yazımda düşüldü) ─────────────────────────────────────
## `Input.parse_input_event()` olayı ANINDA işlemez; olay kuyruğa girer ve BİR
## SONRAKİ karede dağıtılır. İlk sürümde olay gönderilip AYNI karede sonuç
## okundu ve altı denetim birden "çalışmıyor" dedi — oysa kod doğruydu, ölçüm
## erkendi. Bu yüzden test artık ADIM ADIM, kare kare ilerler: bir karede olay
## gönderilir, sonraki karede sonucu okunur.
##
## İKİNCİ TUZAK: dokunma (`ScreenTouch`) ile sürükleme (`ScreenDrag`) AYNI
## karede gönderilirse sürükleme düşüyor — motor, o parmağın basılı olduğunu
## henüz bilmiyor. Gerçek parmak da böyle davranmaz zaten: önce basar, sonra
## kaydırır. Bu yüzden basma ve sürükleme AYRI adımlarda.
##
## ÜÇÜNCÜ TUZAK — DEPONUN BİLİNEN ARTEFAKTI: headless Godot görünür alanı
## **1280×1280** diye bildirir; gerçek pencere 1280×720'dir. Test noktalarını
## bildirilen yüksekliğin %70'ine koyunca (y=896) dokunuşlar PENCERENİN DIŞINA
## düşüyor ve motor onları sessizce atıyordu. Üç denetim birden "çalışmıyor"
## dedi; oysa aynı mantık doğrudan çağrıldığında yatay=1.000 veriyordu — yani
## kod doğruydu, TEST noktası yanlıştı. Noktalar artık tasarım yüksekliğine
## (project.godot: 720) göre seçiliyor.
##
## ── AYRICA: İKİ ŞEMA ───────────────────────────────────────────────────────
## Rakip taramasından gelen karar: varsayılan şemada tetik OYUNDA (nişan hedefin
## üstündeyken otomatik ateş), gelişmiş şemada oyuncuda. İkisi de sınanır.

var _f := 0
var _adim := 0
var _m: Node
var _t = null
var _oyuncu: Node
var _ekran: Vector2
var _sol: Vector2
var _sag: Vector2
var _n1 := Vector2.ZERO
## ZIPLAMA SİNYALLE GÖZLENİR, BAYRAKLA DEĞİL.
## `player.touch_jump` bayrağı `_physics_process` sonunda TÜKETİLİYOR (doğru
## davranış: zıplama bir kez olur). Test bir sonraki karede baktığı için bayrak
## çoktan sıfırlanmış oluyordu ve "zıplatmadı" diyordu — oysa zıplamıştı.
## Sinyal tüketilmez; gözlem noktası burasıdır.
var _ziplama_geldi := false
var _hatalar: Array[String] = []


func _initialize() -> void:
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _dokun(index: int, pos: Vector2, basildi: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = basildi
	Input.parse_input_event(e)


func _surukle(index: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	Input.parse_input_event(e)


## Her adım BİR kare sürer: önce önceki adımın sonucu okunur, sonra yeni olay
## gönderilir. Böylece olay kuyruğunun bir kare gecikmesi hesaba katılmış olur.
func _process(_d: float) -> bool:
	_f += 1
	if _f < 20:
		return false
	if _t == null:
		_t = _m.get("_touch")
		_oyuncu = _m.get("player")
		if _t == null:
			print("[touch] HATA: dokunmatik katman hiç kurulmamış")
			quit(1)
			return true
		_t.connect("jump_pressed", func() -> void: _ziplama_geldi = true)
		_ekran = root.get_viewport().get_visible_rect().size
		# Yükseklik tasarım değerinden alınır (bkz. ÜÇÜNCÜ TUZAK); genişlik
		# bildirilen değerden, çünkü sol/sağ bölge ayrımı ona göre yapılıyor.
		var tasarim_y: float = float(ProjectSettings.get_setting(
			"display/window/size/viewport_height", 720))
		_sol = Vector2(_ekran.x * 0.15, tasarim_y * 0.60)
		_sag = Vector2(_ekran.x * 0.80, tasarim_y * 0.50)

	match _adim:
		0:
			_dokun(0, _sol, true)          # önce bas
		1:
			_surukle(0, _sol + Vector2(140.0, 0.0))   # sonra kaydır
		2:
			if float(_t.get("yatay")) < 0.5:
				_hatalar.append("sağa sürükleme yürütmedi (yatay=%.2f)" % float(_t.get("yatay")))
			_surukle(0, _sol - Vector2(140.0, 0.0))
		3:
			if float(_t.get("yatay")) > -0.5:
				_hatalar.append("sola sürükleme yürütmedi (yatay=%.2f)" % float(_t.get("yatay")))
			_surukle(0, _sol + Vector2(8.0, 0.0))
		4:
			if absf(float(_t.get("yatay"))) > 0.001:
				_hatalar.append("ölü bölge çalışmıyor: 8 piksel titreme yürüttü")
			_ziplama_geldi = false
			_surukle(0, _sol - Vector2(0.0, 120.0))
		5:
			if not _ziplama_geldi:
				_hatalar.append("yukarı savurma zıplatmadı")
			_dokun(0, _sol, false)
		6:
			if absf(float(_t.get("yatay"))) > 0.001:
				_hatalar.append("parmak kalkınca yürüme durmadı")
			_dokun(1, _sag, true)
		7:
			if not bool(_t.get("nisan_var")):
				_hatalar.append("sağ bölgeye dokunma nişanı açmadı")
			_n1 = _t.get("nisan_dunya")
			_surukle(1, _sag + Vector2(120.0, 0.0))
		8:
			if _n1.distance_to(_t.get("nisan_dunya")) < 1.0:
				_hatalar.append("nişan sürüklemeyle hareket etmedi")
			_dokun(1, _sag, false)
		9:
			if bool(_t.get("nisan_var")):
				_hatalar.append("parmak kalkınca nişan kapanmadı")
			# ── İKİ ŞEMA ───────────────────────────────────────────────────
			if not bool(_t.get("otomatik_ates")):
				_hatalar.append("varsayılan şema OTOMATİK olmalıydı (rakip standardı)")
			_t.call("sema_degistir")
			if bool(_t.get("otomatik_ates")):
				_hatalar.append("şema anahtarı çalışmadı")
			_t.call("sema_degistir")
			# ── OTOMATİK ATEŞ ──────────────────────────────────────────────
			_m.call("_spawn_wave")
		10:
			var dusmanlar: Array = _m.get("enemies")
			var hedef: Node2D = null
			for e in dusmanlar:
				if is_instance_valid(e) and bool(e.get("alive")):
					hedef = e
					break
			if hedef == null:
				_hatalar.append("canlı düşman yok — otomatik ateş sınanamadı")
			else:
				# DÜŞMANI MENZİL İÇİNE AL. Doğan düşman silah menzilinin
				# (tabanca 520 px) dışında olabiliyor ve otomatik ateşin
				# menzil dışında TETİKLENMEMESİ doğru davranıştır — testin
				# onu ihlal etmesi ölçümü değil kodu yanlış gösterirdi.
				var menzil: float = float(_oyuncu.get("weapon").get("range", 400.0))
				hedef.global_position = _oyuncu.global_position \
					+ Vector2(menzil * 0.4, -20.0)
				_oyuncu.call("aim_at", hedef.global_position)
				if not bool(_m.call("_hedef_nisanda")):
					_hatalar.append("nişan düşmanın üstündeyken otomatik ateş tetiklenmedi")
				_oyuncu.call("aim_at", _oyuncu.global_position
					- (hedef.global_position - _oyuncu.global_position))
				if bool(_m.call("_hedef_nisanda")):
					_hatalar.append("nişan TERS yöndeyken otomatik ateş tetiklendi")
		_:
			if _hatalar.is_empty():
				print("[touch] PASS — yürüme · ölü bölge · zıplama · nişan · iki şema · otomatik ateş")
				quit(0)
			else:
				for h in _hatalar:
					print("[touch] HATA: %s" % h)
				quit(1)
			return true
	_adim += 1
	return false

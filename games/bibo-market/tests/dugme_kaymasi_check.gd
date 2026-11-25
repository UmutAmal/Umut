extends SceneTree
## BASIŞ ZANAATI KONUM KAYDIRMASI DENETİMİ.
##
## `UiKit._press_down` düğmeyi `LIP/2` = 5 px aşağı iter ve dönüş konumunu
## `ui_y0` meta'sına yazar; `_press_up` 0,16 sn'lik bir tween ile geri getirir.
## Sorun: `_press_down` `ui_y0`'ı KOŞULSUZ yazıyor, yani o an düğme NEREDEYSE
## orayı "dinlenme konumu" ilan ediyor. İki senaryoda yanlış değeri yazar:
##
##   A. HIZLI ARD ARDA BASIŞ — dönüş tween'i bitmeden gelen basışta
##      `position.y` tween ORTASINDA bir ara değerdir.
##      ÖLÇÜLDÜ: kayma 2/6/20/40 basışta 2,0 / 1,7 / 1,4 / 1,5 px —
##      yani BİRİKMİYOR, ~2 px'lik bir sabit noktaya yakınsıyor. (İlk
##      tahminim "sınırsız birikir" idi; ölçüm bunu çürüttü.)
##
##   B. BASILIYKEN GİZLENME — `button_up` hiç gelmez, `ui_y0` tüketilmez.
##      bibo-market'te gerçek: SAT düğmesi `hud_market._process` içinde
##      her kare seçime göre gizlenip gösteriliyor. Bir sonraki basış zaten
##      kaymış konumu taban alır → kayma TAM 5 px'e oturur ve kalır.
##
## Bedeli hizalama: SAT · + SANDIK · ALBÜM aynı satırda (y=1130). Biri
## dokunulup öteki dokunulmayınca satır eğri durur. Sessiz kusur.
##
## Exit 0 = PASS.
const TUR := 6
const PAY := 0.6          # px — tween bitişindeki sayısal artık için
var _f := 0
var _b: Button            # A senaryosu
var _g: Button            # B senaryosu
var _y0 := 0.0
var _gy0 := 0.0
var _tur := 0
var _bekle := 0
var _asama := 0

func _initialize() -> void:
	var kok := Control.new()
	root.add_child(kok)
	_b = _kur(kok, 200.0)
	_g = _kur(kok, 400.0)
	_y0 = _b.position.y
	_gy0 = _g.position.y

func _kur(kok: Control, y: float) -> Button:
	var b := Button.new()
	b.text = "SINA"
	b.position = Vector2(100.0, y)
	b.custom_minimum_size = Vector2(180.0, 84.0)
	kok.add_child(b)
	UiKit.apply_button(b, Color("#FF6B57"), "primary", null, 30)
	return b

func _process(_d: float) -> bool:
	_f += 1
	if _f < 4:
		return false
	if _asama == 0:
		# ── A: hızlı ard arda basış ────────────────────────────────────────
		# Dönüş tween'i 0,16 sn; turlar arası yalnız 2 kare (~0,03 sn), yani
		# sonraki basış tween TAM ORTASINDA geliyor.
		if _tur < TUR:
			if _bekle > 0:
				_bekle -= 1
				return false
			_b.button_down.emit()
			_b.button_up.emit()
			_tur += 1
			_bekle = 2
			return false
		# ── B: basılıyken gizlenme, sonra yeniden basış ────────────────────
		_g.button_down.emit()
		_g.visible = false          # button_up HİÇ gelmez
		_g.visible = true
		_g.button_down.emit()       # ikinci basış: taban zaten kaymış
		_g.button_up.emit()
		_asama = 1
		_bekle = 40                 # tween'lerin bitmesi için bol pay
		return false
	if _bekle > 0:
		_bekle -= 1
		return false
	var ka: float = absf(_b.position.y - _y0)
	var kb: float = absf(_g.position.y - _gy0)
	var hata := 0
	if ka > PAY:
		print("[dugme] A: %d hızlı basıştan sonra %.1f px kaymış (y %.1f → %.1f)"
			% [TUR, ka, _y0, _b.position.y])
		hata += 1
	if kb > PAY:
		print("[dugme] B: basılıyken gizlenen düğme %.1f px kaymış (y %.1f → %.1f)"
			% [kb, _gy0, _g.position.y])
		hata += 1
	if hata > 0:
		print("[dugme] %d senaryoda kayma — `ui_y0` tüketilmiyor/korunmuyor" % hata)
		quit(1)
		return true
	print("[dugme] A %.2f px · B %.2f px (pay %.1f) -> PASS" % [ka, kb, PAY])
	quit(0)
	return true

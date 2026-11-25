extends SceneTree
## EFEKT GÖLGELENDİRİCİLERİ YENİDEN DERLENMEMELİ.
##
## ── ÖLÇÜLEN KUSUR ────────────────────────────────────────────────────────
## Her efekt patlamasında kare **~75 ms** donuyordu. Koşunun ilk saniyelerinde
## 15 donma, toplam 1,58 sn. Sebep: `_flas` her çağrıda yeni bir
## `StandardMaterial3D` üretiyor (unshaded + alfa + EKLEMELİ); flaş 0,10 sn
## yaşayıp siliniyor ve o varyantı kullanan son malzeme ölünce Godot
## derlenmiş gölgelendiriciyi de serbest bırakıyor. Sonraki flaş sıfırdan
## derliyor.
##
## Çare `FxLibrary`'deki TUTUCULAR: her varyanttan çizilmiş bir örnek sonsuza
## dek elde tutulur. Ölçüldü: 15 donma / 1578 ms → 2 / 172 ms.
##
## ── BU TEST NEYİ KORUYOR ─────────────────────────────────────────────────
## Tutucular silinirse ya da bir yenileme sırasında atlanırsa kusur SESSİZCE
## geri gelir: hata yok, test yok, yalnız oyun ilk saniyelerde donar. İki
## katman denetlenir:
##   1. MEKANİZMA — efekt oynatıldıktan sonra tutucular dolu olmalı.
##   2. DAVRANIŞ — arka arkaya oynatılan efektlerin maliyeti eşiğin altında
##      kalmalı. Eşik (40 ms) iki durumun ORTASINDA değil, ikisinden de
##      uzak seçildi: tutucularla ~4 ms, tutucusuz ~75 ms.
##
## YAN DERS: ilk yazımda mesajlarda `%g` kullandım; GDScript biçim operatörü
## onu DESTEKLEMİYOR ve "unsupported format character" deyip dizgiyi HAM
## hâliyle döndürüyor. Test geçiyordu ama çıktısı `%d efekt ... (eşik %g)`
## diye basılıyordu — yani rapor sessizce anlamsızdı. Bir testin mesajı da
## denetlenmelidir.
##
## Exit 0 = PASS.
const FX := preload("res://addons/umuty_engine/scripts/fx_library.gd")
const OLAYLAR := ["darbe", "cam", "metal", "tas", "odul", "patlama", "kritik"]
const ARA := 12
const ESIK_MS := 40.0
var _kok: Node3D
var _f := 0
var _sira := 0
var _ms: Array = []

func _initialize() -> void:
	seed(12345)
	var kok := Node3D.new()
	root.add_child(kok)
	_kok = kok
	var kam := Camera3D.new()
	kam.position = Vector3(0.0, 1.2, 6.0)
	kam.current = true
	kok.add_child(kam)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
	kok.add_child(l)
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

var _l3d_ms := 0.0
var _l3d_kare := -1

func _process(dt: float) -> bool:
	_f += 1
	# Isıtmadan SONRA bir Label3D doğur ve sonraki karenin maliyetini ölç.
	if _f == 6:
		FX.isit(_kok, Vector3(0.0, 0.0, -3.0))
		return false
	if _f == 14:
		var y := Label3D.new()
		y.text = "+10"
		y.font_size = 48
		y.pixel_size = 0.01
		y.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		y.no_depth_test = true
		y.outline_size = 4
		y.position = Vector3(0.0, 1.0, 0.0)
		_kok.add_child(y)
		_l3d_kare = _f
		return false
	if _l3d_kare > 0 and _f == _l3d_kare + 1:
		_l3d_ms = dt * 1000.0
	if _f < 20:
		return false
	# İki tur: birincisi ısınma (ilk derleme kaçınılmaz), ikincisi ÖLÇÜLÜR.
	if (_f - 20) % ARA == 0 and _sira < OLAYLAR.size() * 2:
		FX.oynat(_kok, Vector3(0.0, 1.0, 0.0), String(OLAYLAR[_sira % OLAYLAR.size()]),
			Color(1, 0.8, 0.4), Vector3.UP, 1.0)
		_ms.append(-1.0)
		_sira += 1
		return false
	if _ms.size() > 0 and float(_ms[-1]) < 0.0:
		_ms[-1] = dt * 1000.0
	if _sira < OLAYLAR.size() * 2 or (_f - 20) % ARA != ARA - 1:
		return false

	var hata := 0
	# 0) LABEL3D ISITMASI — uçan puan yazısının İLK çizimi 144 ms
	#    ÖLÇÜLDÜ (çıplak sahne): #1 144,2 ms · #2–#10 ~1,1 ms. Oyun içinde
	#    bu, oyuncunun ilk çöreği topladığı ana denk geliyordu.
	#    AYARLAR BİREBİR OLMALI: ilk ısıtmam yalnız `billboard` kuruyordu ve
	#    hiçbir şey değiştirmedi — oyundaki etiket `no_depth_test` ve
	#    `outline_size` da kullanıyor, ikisi de ayrı gölgelendirici varyantı.
	if _l3d_ms > ESIK_MS:
		print("[efekt] ısıtmadan sonra ilk Label3D %.0f ms (eşik %.0f) — "
			% [_l3d_ms, ESIK_MS] + "ısıtma oyundaki ayarlarla eşleşmiyor")
		hata += 1
	# 1) MEKANİZMA
	if FX._tutucu_flas == null:
		print("[efekt] flaş tutucusu BOŞ — gölgelendirici her patlamada "
			+ "yeniden derlenecek")
		hata += 1
	if FX._tutucu_halka == null:
		print("[efekt] halka tutucusu BOŞ — aynı kusur halka için geçerli")
		hata += 1
	if (FX._tutucu_islem as Dictionary).is_empty():
		print("[efekt] parçacık işlem tutucusu BOŞ")
		hata += 1
	# 2) DAVRANIŞ — ikinci tur
	var kotu := 0
	var en := 0.0
	for i in _ms.size():
		if i < OLAYLAR.size():
			continue
		en = maxf(en, float(_ms[i]))
		if float(_ms[i]) > ESIK_MS:
			kotu += 1
	if kotu > 0:
		# NOT: GDScript biçim operatörü `%g` DESTEKLEMİYOR — kullanınca
		# "unsupported format character" hatası basıp dizgiyi ham hâliyle
		# döndürüyor, yani mesaj sessizce bozuluyor. `%.0f` kullanılır.
		print("[efekt] ikinci turda %d/%d efekt %.0f ms'yi aştı (en kötü %.0f ms) — "
			% [kotu, OLAYLAR.size(), ESIK_MS, en]
			+ "gölgelendirici yeniden derleniyor demektir")
		hata += 1
	if hata > 0:
		quit(1)
		return true
	print("[efekt] %d efekt tekrar oynatıldı, en kötü %.1f ms (eşik %.0f) -> PASS"
		% [OLAYLAR.size(), en, ESIK_MS])
	quit(0)
	return true

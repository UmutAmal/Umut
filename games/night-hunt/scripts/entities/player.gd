class_name HunterPlayer
extends CharacterBody2D
## OYUNCU — nişan al, ateş et, hareket et.
##
## Oyuncu ragdoll DEĞİL: referansta da oyuncu kontrollü, düşmanlar ragdoll. Sebep
## oynanış: ragdoll bir karakteri hassas nişan almak için kontrol etmek sinir
## bozucudur. Fizik gösterisi DÜŞMANDA olmalı, kontrol oyuncuda.

signal fired(from: Vector2, dir: Vector2, weapon: Dictionary)
signal weapon_changed(weapon: Dictionary)
signal ammo_changed(in_mag: int, mag: int, reloading: bool)
## Boş tetik ve şarjör: ses sistemi bunlara bağlanır. Oyuncu sınıfı sesi
## KENDİ çalmaz — ses tek bir sistemden geçer, yoksa öncelik ve havuz yönetimi
## dağılır ve aynı anda onlarca ses üst üste biner.
signal dry_fired()
## ── KAYIP DURUMU (2026-08-20) ──────────────────────────────────────────────
##
## ÖLÇÜLEN KUSUR: `health` tanımlıydı ve depoda **hiçbir yerde azalmıyordu**.
## Çarpışma katmanları da hiç karşılaşmıyordu: oyuncu katman 2 / maske 1,
## düşman uzvu katman 4 / maske 1. Yani düşman oyuncunun İÇİNDEN geçip sola
## doğru sonsuza kadar yürüyordu. `audio.gd:37`'de tanımlı `oyun_sonu` sesinin
## çağıranı bile yoktu.
##
## Kaybedilemeyen oyunda dalga baskısı da yetenek değeri de yoktur: "kalkan"
## neyi engelleyecek, "can" neyi koruyacak? Bu yüzden dalga ve yetenek
## sistemleri bunun ÜSTÜNE kurulur — önce bu.
signal hasar_aldi(kalan: float)
signal oldu()
signal reload_started()
## Vurulunca çevreye şok dalgası (yetenek: ters_tepki). Patlamayı sahne kurar.
signal ters_tepki_istendi(konum: Vector2, yaricap: float, hasar: float)

const SPEED := 210.0
const JUMP := -470.0
const GRAV := 1400.0

var weapon: Dictionary = Weapons.hepsi()[0]
var weapon_i := 0
var in_mag := 12
var reloading := false
var aim := Vector2.RIGHT
## Dokunmatik katmanın yazdığı değerler. Katman yoksa ikisi de etkisiz kalır.
var touch_axis := 0.0
var touch_jump := false
var health := 100.0

## Yükseliş sistemi. `main.gd` kurulumda bağlar; null kalırsa oyuncu
## yeteneksiz oynar ve aşağıdaki her çağrı silahın özgün sayısını verir.
var yetenek = null

## Koşuda taşınan silahlar (en çok 2). Boşsa katalogun tamamı kullanılır —
## eski davranış korunur, yani bu alan yazılmadan da oyun çalışır.
var tasinan: Array = []


## `etkin()` sarmalayıcı: sistem bağlı değilse kapalı değeri döndürür.
## Her çağrı noktasında `if yetenek != null` yazmak kodu okunmaz yapardı.
func _y(anahtar: String, alan: String, kapali: float) -> float:
	return kapali if yetenek == null else yetenek.etkin(anahtar, alan, kapali)
const CAN_MAX := 100.0
## Temas hasarından sonra kısa dokunulmazlık. Olmadan tek bir düşman saniyede
## 60 kez vurur ve oyuncu bir karede ölür — ceza değil, kaza olur.
const DOKUNULMAZLIK := 0.8
var _dokunulmaz := 0.0
var down := false
var _cool := 0.0
var _reload_t := 0.0
var _recoil := 0.0

func _ready() -> void:
	var col := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 11.0
	cap.height = 52.0
	col.shape = cap
	add_child(col)
	var art := PlayerArt.new()
	art.name = "Art"
	add_child(art)
	collision_layer = 2
	collision_mask = 1
	_equip(0)

## Temas hasarı. `main.gd` her karede mesafeye göre çağırır.
##
## Katman değiştirmek yerine mesafe kullanılıyor: fizik katmanlarını oynatmak
## mermi taramasını (`layer 4`) ve zemin maskesini de etkiler; ölçülebilir ve
## geri alınabilir bir çözüm değil. Mesafe hem deterministik hem test edilebilir.
func hasar_al(miktar: float) -> void:
	if down or _dokunulmaz > 0.0 or miktar <= 0.0:
		return
	# DOLUM SİPERİ: dolum yaparken gelen hasar azalır. Dolum bu oyunun en
	# savunmasız anı; yeteneğin çözdüğü DURUM tam olarak bu.
	if reloading:
		miktar *= _y("dolum_siperi", "carpan", 1.0)
	health = maxf(health - miktar, 0.0)
	# ÇEVİK AYAK: hasar sonrası dokunulmazlık penceresi uzar.
	_dokunulmaz = DOKUNULMAZLIK * _y("cevik_ayak", "dokunulmazlik", 1.0)
	# TERS TEPKİ: vurulduğunda çevreye şok. Sistem değil sahne işi olduğu
	# için sinyalle main.gd'ye bırakılıyor.
	if yetenek != null and yetenek.var_mi("ters_tepki"):
		# ÖLÇÜM SAYACI: `sayac_ters_tepki` tanımlıydı ama HİÇ ARTIRILMIYORDU,
		# yani "etki testi ve HUD bunları okur" künyesi bu beş sayaçtan biri
		# için baştan karşılıksızdı — yetenek çalışıyor, çalıştığı ölçülemiyor.
		# Sayım sistemin kendi dosyasında kalıyor (öteki dördü gibi); burada
		# yalnız OLAY bildiriliyor.
		yetenek.ters_tepki_bildir()
		ters_tepki_istendi.emit(global_position,
			yetenek.guc("ters_tepki", "yaricap", 150.0),
			yetenek.guc("ters_tepki", "hasar", 20.0))
	hasar_aldi.emit(health)
	if health <= 0.0:
		# ── İKİNCİ NEFES BAĞLANDI ───────────────────────────────────────────
		#
		# `yetenek.gd::ikinci_nefes_kullan()` künyesi "`player.hasar_al()`
		# çağırır; true dönerse oyuncu ölmez" diyordu ama depoda o çağrının
		# ÇAĞIRANI YOKTU: yetenek kuşanılabiliyor, kartı görünüyor, hiçbir şey
		# yapmıyordu. `sayac_nefes` de bu yüzden hiç artamıyordu.
		#
		# Can oranı KATALOGDAN (`can_orani`), buradan değil: dengeyi veri
		# tutuyor, kod yalnız uyguluyor.
		if yetenek != null and yetenek.ikinci_nefes_kullan():
			health = CAN_MAX * yetenek.guc("ikinci_nefes", "can_orani", 0.35)
			# Dönüşün bir PENCERESİ olmalı: aynı karede ikinci temas tekrar
			# öldürürse yetenek oyuncuya hiçbir şey vermez.
			_dokunulmaz = maxf(_dokunulmaz, DOKUNULMAZLIK)
			hasar_aldi.emit(health)
			return
		down = true
		oldu.emit()


## UÇURUMA DÜŞTÜ — dokunulmazlığı ve siperleri AŞAR.
##
## `hasar_al()` dokunulmazlık penceresinde erken döner; uçurum ölümü buradan
## geçseydi oyuncu vurulduktan hemen sonra düşerse sonsuza kadar düşmeye devam
## ederdi. Haritada uçurumlar var (kanyon haritası, 2026-08-31'de emülatörde
## görüldü) ve dünyanın altında ölüm düzlemi YOKTU: düşen oyuncu ne ölüyor ne
## yere değiyordu — oyun sessizce kilitleniyordu.
func ucuruma_dustu() -> void:
	if down:
		return
	health = 0.0
	down = true
	hasar_aldi.emit(health)
	oldu.emit()


## Şarjöre mermi ekle — yetenek ödülleri (`olum_bildir`) buradan geçer.
## Şarjör kapasitesini AŞMAZ: "mühimmat" yeteneği boşluğu kapatmak içindir,
## sonsuz mermi vermek için değil; sınırsız şarjör mühimmat kararını yok eder.
## Şarjör kapasitesi — GENİŞ ŞARJÖR yeteneğiyle büyür.
## Tek fonksiyon: kapasiteyi soran her yer buradan geçmeli, yoksa yetenek
## bazı yollarda etkili bazı yollarda etkisiz olur ve oyuncu neye
## güveneceğini bilemez.
func sarjor() -> int:
	return int(round(float(weapon["mag"]) * _y("genis_sarjor", "carpan", 1.0)))


func mermi_ekle(adet: int) -> void:
	if down or adet <= 0:
		return
	in_mag = mini(in_mag + adet, sarjor())
	ammo_changed.emit(in_mag, sarjor(), false)


func iyilesme(miktar: float) -> void:
	if down:
		return
	health = minf(health + miktar, CAN_MAX)
	hasar_aldi.emit(health)


## ── KOŞU SİLAHLARINI KUŞAN ─────────────────────────────────────────────────
##
## `tasinan`ı doğrudan yazmak YETMİYORDU: `weapon` kurulumda atanan
## `Weapons.hepsi()[0]`da kalıyor ve `_equip()` bir daha çağrılmıyordu. Yani
## donatım ekranında seçilen silah oyuncunun ELİNDE OLMUYORDU; ancak silah
## değiştirince kümeye giriliyordu. Tek kapı: kümeyi yaz ve İLKİNİ kuşan.
## `weapon_changed` / `ammo_changed` sinyalleri `_equip` içinden atıldığı için
## HUD da kendiliğinden güncellenir.
func kusan(liste: Array) -> void:
	if liste.is_empty():
		return
	tasinan = liste
	_equip(0)


func _equip(i: int) -> void:
	# KAP: koşuda TAŞINAN silahlar arasında geçilir, katalogun tamamında
	# değil. 24 silah arasında tuşla dolaşmak seçim değil, envanter gezmektir.
	var kume: Array = tasinan if not tasinan.is_empty() else Weapons.hepsi()
	weapon_i = wrapi(i, 0, kume.size())
	weapon = kume[weapon_i]
	in_mag = sarjor()
	reloading = false
	_reload_t = 0.0
	weapon_changed.emit(weapon)
	ammo_changed.emit(in_mag, sarjor(), false)

func _physics_process(delta: float) -> void:
	if _dokunulmaz > 0.0:
		_dokunulmaz -= delta
	if down:
		return                        # ölü oyuncu hareket etmez, ateş etmez
	if not is_on_floor():
		velocity.y += GRAV * delta
	# HAREKET: klavye VE dokunmatik. İkisi de aynı anda bağlı kalır —
	# dokunmatik eklerken masaüstünü kırmak, çözdüğümüzden büyük bir sorun
	# yaratırdı (tüm QA ve testler klavyeyle koşuyor).
	var ax := Input.get_axis("ui_left", "ui_right")
	if absf(ax) < 0.01:
		ax = touch_axis
	# ÇEVİK AYAK: taban hız çarpanı.
	velocity.x = ax * SPEED * _y("cevik_ayak", "hiz_carpan", 1.0)
	if (Input.is_action_just_pressed("ui_up") or touch_jump) and is_on_floor():
		# SIÇRAYIŞ: zıplama gücü artar — kalabalığın üstünden çıkmak,
		# "kuşatma" durumunun konumsal cevabı.
		velocity.y = JUMP * _y("sicrayis", "zipla_carpan", 1.0)
	touch_jump = false
	move_and_slide()

	# GERİ TEPME OYUNCUYU İTER: pompalıyla ateş etmek konumunu bozar. Bu, "hangi
	# silahla nereden ateş edeyim" sorusunu gerçek bir karar yapar.
	if _recoil > 0.0:
		velocity.x -= aim.x * _recoil
		_recoil = maxf(_recoil - delta * 900.0, 0.0)

	_cool = maxf(_cool - delta, 0.0)
	if reloading:
		_reload_t -= delta
		if _reload_t <= 0.0:
			reloading = false
			in_mag = sarjor()
			ammo_changed.emit(in_mag, sarjor(), false)
	var art := get_node_or_null("Art")
	if art:
		(art as PlayerArt).aim = aim
		(art as PlayerArt).moving = absf(velocity.x) > 10.0
		art.queue_redraw()

func aim_at(world_pos: Vector2) -> void:
	var d := world_pos - global_position
	if d.length() > 4.0:
		aim = d.normalized()

func try_fire() -> bool:
	if _cool > 0.0 or reloading:
		return false
	if in_mag <= 0:
		dry_fired.emit()
		start_reload()
		return false
	in_mag -= 1
	_cool = Weapons.interval(weapon)
	_recoil = float(weapon["recoil"]) * 0.012
	ammo_changed.emit(in_mag, sarjor(), false)
	fired.emit(muzzle(), aim, weapon)
	return true

func start_reload() -> void:
	if reloading or in_mag >= sarjor():
		return
	reloading = true
	reload_started.emit()
	# HIZLI EL: dolum süresi kısalır (çarpan < 1).
	_reload_t = float(weapon["reload"]) * _y("hizli_el", "carpan", 1.0)
	ammo_changed.emit(in_mag, sarjor(), true)

func cycle_weapon(step := 1) -> void:
	_equip(weapon_i + step)

func muzzle() -> Vector2:
	return global_position + aim * 30.0 + Vector2(0.0, -6.0)

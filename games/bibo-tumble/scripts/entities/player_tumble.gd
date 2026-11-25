extends CharacterBody3D
class_name PlayerTumble


## ── KURTARIŞ PENCERESİ — ÖLÇÜLEREK GENİŞLETİLDİ ─────────────────────────────
## Eski eşik y=-2.5 idi. g=24 ile pencere: sqrt(2·6/24) - sqrt(2·2.5/24)
## = 0,707 - 0,456 = **0,251 saniye**. İnsanın görsel tepki süresi ~250 ms.
## Yani pencere tepki süresine EŞİTTİ: bu bir karar değil, yazı-turaydı.
## Eşik -0,8'e alındı → pencere **449 ms**. Zamana DOKUNULMADAN, yalnız
## geometriyle. (Yavaş çekimle açmak denendi ve ölçüm reddetti: parkur botu
## 18. bölümde takıldı, çünkü zaman ölçeği fiziği de değiştiriyor.)
const ZAMAN := preload("res://addons/umuty_engine/scripts/zaman_kapisi.gd")

const TEMAS_GOLGE := preload("res://addons/umuty_engine/scripts/temas_golge.gd")
const KURTARIS_Y := -0.8

## ═══════════════════════════════════════════════════════════════════════════
## DÜŞÜŞ HIZI TAVANI — KARAR PENCERESİNİ 400 ms'NİN ÜSTÜNE ÇIKARIR
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLDÜ (60 Hz, yarı-örtük Euler, g=24, kurtarış -0,8, ölüm -6,0):
##
##     en alçak platformdan yürüyerek   433 ms
##     en yüksek platformdan yürüyerek  333 ms
##     zıplama tepesinden               283 ms
##     trambolinden                     283 ms
##     → en kötü 283 ms · YAYILMA 150 ms
##
## İnsan eşiği (plan İ3) **≥400 ms**. Ama asıl sorun yayılma: aynı tuşun
## penceresi nasıl düştüğüne göre 150 ms değişiyorsa bu bir pencere değil,
## kumarın daha kibar hâlidir.
##
## Daha önce yavaş çekim DENENDİ VE GERİ ALINDI (bkz. `_physics_process`
## içindeki not): `Engine.time_scale` fiziği de yavaşlatıyor ve parkur botu
## 18. bölümde 13 kez düştü. Bir okunurluk düzeltmesi oynanışı bozamaz.
##
## Tavan o tuzağa düşmez: yalnız `y < KURTARIS_Y` bölgesinde ve yalnız DİKEY
## hızı sınırlar. Ölçüldü: **319 platformun en alçağı y=0,00** — kurtarış
## eşiğinin altında hiçbir oynanış geometrisi yok. Zıplama yayları, boşluk
## kuralları ve iniş mesafeleri hiç etkilenmiyor.
##
##     tavan 13 m/s → en kötü 400 ms · yayılma 67 ms
##     tavan 12 m/s → en kötü 433 ms · yayılma 50 ms   ← seçilen
##     tavan 11 m/s → en kötü 467 ms · yayılma 33 ms   (düşüş fazla yavaşlar)
const DUSUS_HIZ_TAVANI := 12.0
## Komedi duraklaması. 500–800 ms aralığının ortası.
##
## SABİT DEĞİL DEĞİŞKEN — bilerek. Testler oyunun MANTIĞINI tek karede
## sınıyor (`p._physics_process()` doğrudan çağrılıyor, ağaç zamanlayıcısı
## çalışmıyor). Gösteriyi sıfırlayabilmek, mantık testinin gösteriden
## bağımsız kalmasını sağlar. Gösterinin KENDİSİ ayrı bir testle sınanır.
var dusus_gosteri_ms := 650.0

## GERÇEK MODELLENMİŞ + ANİMASYONLU KARAKTER.
## `BiboRig` (kod-çizimi küreler) yerine `HumanRig` (44 modüler parça,
## 14.641 kombinasyon, 24 anahtarlanmış animasyon). Arayüz aynı olduğu için
## takas tek satır; `false` yapmak eski Bibo'ya döndürür.
const USE_HUMAN := true
const HUMAN_RIG := preload("res://scripts/systems/human_rig.gd")
## DEĞER BANDI: kahramanın değeri sahnenin en üstünde durmalı — bkz. `_ready`.
const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")
## Auto-running parkour Bibo: one input (jump) with buffer + coyote time.
## Falling = comedic fail; respawn is instant.

signal failed
signal finished
## CESARET harcandı: "takla" (halka almak için) veya "kurtarış" (düşüşten dönmek için).
## Ana sahne bunu duyup puanı/HUD'u günceller — oyuncunun seçimi görünür olsun diye.
signal bravado_spent(kind: String)

@export var run_speed := 6.0
@export var jump_velocity := 9.5

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 24.0)
## TİP KALDIRILDI: `BiboRig` olarak yazılıydı, `HumanRig` atanamıyordu.
## İki rig aynı ARAYÜZÜ paylaşıyor ama ortak taban sınıfları yok; tip
## belirtmeden bırakmak takası mümkün kılıyor. (bibo-bash'te de aynısı.)
var _rig
## ANİMASYON ZANAATI: ezilme/gerilme, hazırlık, aşma, ikincil hareket.
## Rig şimdiye kadar yalnız poz değiştiriyordu; canlı hissi pozlar ARASINDA doğar.
const ANIM_KIT := preload("res://addons/umuty_engine/scripts/anim_kit.gd")
var _anim
var _jump_buffer := 0.0
var _coyote := 0.0
var _done := false
var _dead := false
var running := false # the show starts on "GO!"
var finish_x := 999999.0

func _ready() -> void:
	add_to_group("player")
	# ÖLÇEK 0.95 → 1.05: kamerayı yaklaştırmak tek başına yetmedi. 8.0 m'nin
	# altına inmek ileri görüşü engel tepkisi için fazla kısıyordu (bkz.
	# main.gd kamera notu), kalan büyütme figürden alındı.
	_rig = HUMAN_RIG.attach(self, "character-a", 1.05) if USE_HUMAN else BiboRig.attach(self, "character-a", 1.15)
	# ── TEMAS GÖLGESİ ───────────────────────────────────────────
	# GL Compatibility'de `Decal` yok ve yönlü ışığın gölgesi bu
	# sahnelerde pratikte görünmüyor (bibo-market'te ölçüldü:
	# gölge_orani 0,015 — kadranın %1,5'i). Nesne zeminin
	# üstünde YÜZÜYOR görünüyordu. Disk `qa_zemin` grubuna girer:
	# figür–zemin sondası onu ZEMİN sayar, yoksa yüzey kendi
	# gölgesiyle kıyaslanır ve kontrast olduğundan iyi ölçülür.
	TEMAS_GOLGE.ekle(self)
	# AYAK HİZASI ÖLÇEKLE BİRLİKTE İNER: rig büyüyünce ayaklar zemine
	# gömülüyordu. −0.6 değeri 0.95 ölçeğe aitti; oran korunuyor.
	_rig.position.y = -0.6 * (1.05 / 0.95)   # capsule center -> feet on the floor
	_rig.rotation.y = -PI / 2.0      # face +X: the run direction (side-view profile)
	# ── KAHRAMAN BANDI — BANDIN ÜST UCU ───────────────────────────────────
	#
	# Oyuncu karedeki TEK kahramandır; değer hiyerarşisinin tepesi onundur.
	# Bandın ortası (t=0.5) DEĞİL üst ucu (t=0.95) seçildi: bibo-bash'te ortaya
	# koymak sonucu KÖTÜLEŞTİRDİ, çünkü ayrım bandın adından değil bandlar
	# ARASINDAKİ MESAFEDEN geliyor — kahraman üstte, oyun alanı ortada, çevre
	# altta durmalı.
	#
	# ÖLÇÜLEN SEBEP: oyuncunun albedosu 0.467, altındaki çatı yüzeyi ekranda
	# 0.746 idi. Kahraman zemininden KOYUYDU; `value_scale.gd::audit` bunu en
	# ağır hata olarak yazar. Rig yalnız GÖRÜNEN mesh'leri boyar ve malzemeyi
	# kopyalar — aynı GLB'yi tribündeki seyirciler de kullanıyor.
	# Bandın üst YARISI (0.55–1.00 dilimi): en açık parça bandın tepesine
	# oturur, en koyu parça yine OYUN bandının üstünde kalır. Aralığı tek
	# noktaya indirmek figürün iç ayrımını siliyordu (bkz. `deger_bandi`).
	if _rig.has_method("deger_bandi"):
		_rig.deger_bandi(VS.Band.KAHRAMAN, 0.55, 1.0)
	_rig.set_state("idle")
	_anim = ANIM_KIT.tak(_rig)
	for ad in ["Antenna", "Anten", "ArmL", "ArmR"]:
		var n: Node = _rig.find_child(ad, true, false)
		if n is Node3D:
			_anim.ikincil_ekle(n as Node3D, 0.12, 1.0)

## ── CESARET: TUR İÇİ KARAR ──────────────────────────────────────────────────
##
## SORUN (ölçüldü): bu oyunda tur içinde SIFIR karar vardı. Koşucu kendi
## koşuyor, tek girdi zıplama ve o da "doğru anda bas" refleksi. Oyuncu izliyor.
## `bravado_spent` sinyali dosyada tanımlıydı ama HİÇ YAYILMIYOR ve HİÇ
## DİNLENMİYORDU — karar katmanı tasarlanmış, yapılmamıştı.
##
## ÇÖZÜM: tek bir kaynak (CESARET) ve onu harcamanın İKİ AYRI yolu:
##   TAKLA    — havadayken ikinci basış. Puan ve stil kazandırır, havada kalışı
##              uzatır; ama cesareti bitirir.
##   KURTARIŞ — düşerken basış. Düşüşü iptal eder, seni son güvenli zemine
##              geri koyar ve BAŞARISIZLIK SAYILMAZ.
## Aynı kaynağı tükettikleri için her takla, bir sonraki hatanın bedelini
## ödemekten vazgeçmek demektir. "Şimdi gösteri mi yapayım, yoksa canımı mı
## saklayayım" sorusu turun her saniyesinde canlı kalır.
var bravado := 1
var bravado_max := 3
## Havada takla atıldı mı (tur başına bir kez, üst üste dönmeyi engeller).
var _flipping := false

## ── KALKIŞ FOTOĞRAFI — DÜŞME TÜRÜNÜN TEK GÜVENİLİR KAYNAĞI ─────────────────
##
## ÖLÇÜLDÜ: ölüm çizgisinde bütün düşüşler birbirine benziyor (dikey/yatay hız
## oranı 2,97-3,77). Yani öldüğün karede hız vektörüne bakıp "buzdan mı kaydım,
## trambolinden mi fırladım" demek İMKÂNSIZ. Ayrıca `hit_cooldown = 0.9` ama
## trambolin düşüşü ölüme kadar 1,50 sn sürüyor — çarpma bayrağı ölüme
## yetişmiyor.
##
## Bu yüzden zeminden AYRILDIĞIN karede bir fotoğraf donuyor ve tür seçimi
## onun üstünden yapılıyor.
const DUSME_TURU := preload("res://scripts/systems/dusme_turu.gd")
var _son_zemin := "duz"
var _kalkis := {}
var _hava_t := 0.0
var son_dusme_turu := "kafa_ustu"
var _flip_t := 0.0
## Son güvenli zemin — KURTARIŞ buraya döndürür.
var _safe := Vector3(1.0, 1.5, 0.0)

var _speed_mult := 1.0
var hit_cooldown := 0.0   # çark sektirmesi sonrası kısa dokunulmazlık
var _stun := 0.0          # sektirme yavaşlatması   # buz 1.25× / konveyör ±0.38× — havada son değer korunur (momentum)

func _physics_process(delta: float) -> void:
	if _done or _dead or not running:
		return
	hit_cooldown = maxf(hit_cooldown - delta, 0.0)
	_stun = maxf(_stun - delta, 0.0)
	if not is_on_floor():
		velocity.y -= _gravity * delta

	# buffered + coyote jump (feel spec)
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	_coyote = 0.1 if is_on_floor() else maxf(_coyote - delta, 0.0)
	if Input.is_action_just_pressed("bt_jump"):
		_jump_buffer = 0.14
	# TAKLA AYRI GİRDİDİR.
	# İlk denemede havadaki `bt_jump` basışını taklaya çevirmiştim; bu ZIPLAMA
	# TAMPONUNU bozdu. Tampon, oyuncunun inişten hemen ÖNCE bastığı zıplamayı
	# saklayıp yere değince uygulayan şeydir ve bu oyunun hissinin temeli.
	# Ölçümle yakalandı: bot 8. kursta aynı noktada 13 kez düştü ve sıkıştı.
	# Aynı tuşu iki iş için kullanmak, birini kaçınılmaz olarak bozar.
	if Input.is_action_just_pressed("bt_flip"):
		_try_flip()
	if _jump_buffer > 0.0 and _coyote > 0.0:
		_jump_buffer = 0.0
		_coyote = 0.0
		velocity.y = jump_velocity
		if _anim:
			_anim.zipla(1.0)
		Vfx.burst(get_parent(), global_position - Vector3.UP * 0.5, Color("#F5F7FC"), "dust")
		get_tree().call_group("world", "sfx_jump")

	# ZEMİN MEKANİKLERİ: buz hızlandırır (1.25×), konveyör iter/çeker (±2.5 m/s).
	# Yerdeyken hedefe yumuşak geç; havada çarpan DONAR → zıplama menzili zemine göre değişir.
	if is_on_floor():
		var target := 1.0
		var kol := get_last_slide_collision()
		if kol and kol.get_collider():
			var col_obj := kol.get_collider() as Object
			# ZEMİN TÜRÜ SAKLANIR — kalkış fotoğrafı bunu kullanır.
			if col_obj.has_meta("ice"):
				target = 1.25
				_son_zemin = "ice"
			elif col_obj.has_meta("conv"):
				target = 1.0 + float(col_obj.get_meta("conv")) * (2.5 / run_speed)
				_son_zemin = "conv"
			elif col_obj.has_meta("bounce"):
				_son_zemin = "bounce"
			elif col_obj.has_meta("crumble"):
				_son_zemin = "crumble"
			elif col_obj is AnimatableBody3D:
				_son_zemin = "mover"
			else:
				_son_zemin = "duz"
		if _stun > 0.0:
			target *= 0.25   # çark yedin: kısa süre sürünürsün (komik ceza)
		_speed_mult = lerpf(_speed_mult, target, clampf(delta * 9.0, 0.0, 1.0))
	velocity.x = run_speed * _speed_mult
	velocity.z = 0.0
	var was_air := not is_on_floor()
	# İNİŞ ŞİDDETİ: `move_and_slide()` çarpma anında dikey hızı sıfırlıyor,
	# yani önce saklamak şart. (Aynı tuzağa bibo-dash'te de düşmüştüm.)
	var _son_dusus: float = velocity.y
	# ÖLÜM BÖLGESİNDE DÜŞÜŞ HIZI TAVANI — karar penceresini açar.
	# Yalnız burada; oynanış geometrisi bu bölgenin üstünde (en alçak
	# platform y=0,00) olduğu için zıplama ve iniş matematiği korunur.
	if global_position.y < KURTARIS_Y and velocity.y < -DUSUS_HIZ_TAVANI:
		velocity.y = -DUSUS_HIZ_TAVANI
	move_and_slide()
	# ── KALKIŞ FOTOĞRAFI DONAR ─────────────────────────────────────────────
	# Zeminden AYRILDIĞIN kare: bundan sonrası havadır ve ölüm çizgisinde
	# bütün düşüşler birbirine benzer (ölçüldü). Tür ancak burada seçilebilir.
	if not was_air and not is_on_floor():
		_kalkis = {
			"zemin": _son_zemin,
			"kalkis_vy": velocity.y,
			"zipladi": _jump_buffer > 0.0 or velocity.y > 1.0,
			"sersem": _stun > 0.0 or hit_cooldown > 0.0,
			"takla": _flipping,
			"hava_sure": 0.0,
		}
		_hava_t = 0.0
	elif not is_on_floor():
		_hava_t += delta
	else:
		_hava_t = 0.0
	# TRAMBOLİN: pad'e inen koşucu otomatik fırlar (zıplamadan güçlü, ~9m menzil)
	if is_on_floor() and velocity.y <= 0.0:
		var kol := get_last_slide_collision()
		if kol and kol.get_collider() and (kol.get_collider() as Object).has_meta("bounce"):
			velocity.y = jump_velocity * 1.4
			if _anim:
				# TRAMBOLİN daha güçlü fırlatır; gerilme de daha güçlü olmalı,
				# yoksa aynı zıplama gibi okur ve pad'in farkı kaybolur.
				_anim.zipla(1.5)
			Vfx.burst(get_parent(), global_position - Vector3.UP * 0.4, Color("#FF7A2E"), "spark")
			get_tree().call_group("world", "sfx_jump")
			if _rig:
				_rig.set_state("jump")
	if was_air and is_on_floor():
		if _anim:
			_anim.in_(clampf(absf(_son_dusus) / 9.0, 0.4, 1.8))
		# touchdown: dust + a wood thud (rooftop planks)
		Vfx.burst(get_parent(), global_position - Vector3.UP * 0.5, Color("#EFE9DA"), "dust")
		get_tree().call_group("world", "sfx_land")
	# TAKLA DÖNÜŞÜ: görsel karşılığı olmayan bir yetenek oyuncuya ulaşmaz.
	if _flipping:
		_flip_t -= delta
		if _rig:
			_rig.rotation.x -= TAU * delta / 0.55
		if _flip_t <= 0.0 or is_on_floor():
			_flipping = false
			if _rig:
				_rig.rotation.x = 0.0
	if _rig and not _flipping:
		_rig.set_state("run" if is_on_floor() else "jump")
	# GÜVENLİ ZEMİN KAYDI: kurtarış buraya döndürür. Yalnız yerdeyken ve
	# ilerlerken güncellenir; havada güncellenirse boşluğun üstüne dönersin.
	if is_on_floor() and global_position.x > _safe.x:
		_safe = global_position + Vector3.UP * 0.6

	if global_position.x >= finish_x:
		_done = true
		if _rig:
			_rig.set_state("idle")
		finished.emit()
	elif _kurtaris_penceresi():
		# KURTARIŞ PENCERESİ: daha düşmedin ama düşüyorsun. Bu aralıkta basmak
		# cesaret harcayıp seni kurtarır. Pencere olmasaydı kurtarış otomatik
		# bir güvenlik ağı olurdu — yine karar değil, sigorta.
		# KURTARIŞ da aynı ayrı girdiyi kullanır: düşerken "takla" basmak,
		# bağlam gereği kurtarış demektir. İki ayrı tuş öğrenmek gerekmez.
		# PENCERE YAVAŞ ÇEKİMLE AÇILIR — ölçülen kusurun asıl çözümü.
		# Eşiği yukarı taşımak tek başına yetmezdi: düşüş hızlanarak sürüyor,
		# yani kazanılan her metre giderek daha az zaman veriyor. Zamanı
		# yavaşlatmak pencereyi DOĞRUDAN uzatır ve üstelik anı görünür kılar.
		#
		# ── YAVAŞ ÇEKİM BURADAN KALDIRILDI — OYNANIŞI BOZUYORDU ─────────────
		# İlk çözüm pencereyi yavaş çekimle açıyordu. Ölçüm reddetti:
		# parkur botu 18. bölümde takıldı, 13 kez düştü ve geçemedi.
		# Sebep açık — zamanı yavaşlatmak FİZİĞİ de yavaşlatıyor, yani
		# oyuncunun her düşüşe yaklaşmasında sıçrama mesafeleri değişiyordu.
		# Bir okunurluk düzeltmesi, oynanışı bozma hakkına sahip değil.
		#
		# Pencere artık GEOMETRİYLE açılıyor: eşik -2,5'ten -0,8'e alındı.
		# Serbest düşüşte t=sqrt(2y/g) olduğundan pencere 251 ms'den
		# **449 ms**'ye çıkıyor — insan tepki süresinin (~250 ms) belirgin
		# üstünde, ve zamana hiç dokunmadan.
		if Input.is_action_just_pressed("bt_flip"):
			_save()
	if global_position.y < -6.0 and not _done and not _dead:
		_dead = true
		# ── DÜŞME TÜRÜ SEÇİLİR ─────────────────────────────────────────────
		# Kalkış fotoğrafından, saf fonksiyonla. `_flipping` ölüm anında da
		# okunur: takla düşüş sırasında da yapılabiliyor ve oyuncunun SEÇİMİ
		# her zaman zeminden daha okunur olmalı.
		_kalkis["takla"] = _flipping or bool(_kalkis.get("takla", false))
		_kalkis["hava_sure"] = _hava_t
		son_dusme_turu = DUSME_TURU.tur_sec(_kalkis, _dusme_tanimlari())
		_dusus_gosterisi_baslat()
		# BAŞARISIZLIK ANINDA BİLDİRİLİR, GECİKMEZ. Yalnız YENİDEN DOĞUŞ
		# bekler (bkz. `main.gd::_on_fail`). Sayaçları da geciktirmek yanlış
		# olurdu: oyun durumu ile ekranda görünen şey ayrışırdı.
		failed.emit()

## ═══════════════════════════════════════════════════════════════════════════
## DÜŞÜŞ GÖSTERİSİ — OYUNUN ADINI TAŞIYAN AN
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLEN KUSUR: düşüş g=24 ve eşik y=-6.0 ile **0,71 saniye** sürüyor, ama
## ekranda kaldığı süre **0 ms** idi. `failed.emit()` çıkıyor ve `main.gd`
## AYNI KAREDE `player.respawn(...)` çağırıyordu. Oyunun adı "tumble" —
## yani düşmek — ve düşüş hiç görünmüyordu.
##
## Üstelik `HumanRig`'de düşüş için bir klip ZATEN TANIMLI ("down" → "Death",
## `human_rig.gd:64`) ama düşüş yolundan hiç çağrılmıyordu. Varlık depodaydı,
## kullanılmıyordu.
##
## KOMEDİ DURAKLAMASI 650 ms: sahne komedisinde ölçülen aralık 500–800 ms,
## kahkaha zirvesi kurulum bittikten ~650 ms sonra. 250 ms'lik sapma şakayı
## bozuyor — yani bu sayı keyfi değil.
##
## Süre GERÇEK zamanda beklenir (`ignore_time_scale = true`): yavaş çekim
## sürerken ölçekli bir zamanlayıcı 0.35 hızda üç katına uzardı.
func _dusus_gosterisi_baslat() -> void:
	if dusus_gosteri_ms <= 0.0:
		return                       # gösteri kapalı (testler bunu kullanır)
	running = false
	if _rig:
		_rig.force_state("down")     # depoda duran ama hiç çağrılmayan klip
	ZAMAN.al(self).yavas(dusus_gosteri_ms, 0.35)


## Çark çarpması: düşürmez — komikçe sektirir + 0.6s yavaşlatır (ceza = zaman).
func wheel_bonk() -> void:
	if _anim:
		_anim.darbe(1.3)          # çark yedin: iki yönlü sarsıntı
	hit_cooldown = 0.9
	_stun = 0.45
	global_position.x -= 0.9   # geri savrulma: kenar zıplamasına yavaş girmesin diye pist açar
	velocity.y = 5.5
	if _rig:
		_rig.one_shot("bonk", 0.7)   # v3: yıldızlar dönüyor

## Havada takla: cesaret harcar, havada kalışı uzatır, stil puanı verir.
func _try_flip() -> void:
	if _flipping or bravado <= 0 or _done or _dead:
		return
	bravado -= 1
	_flipping = true
	_flip_t = 0.55
	# HAVADA KALIŞ UZAR: takla yalnız süs olsaydı kimse riski almazdı. Uzayan
	# menzil, taklayı bir "kısayol" hâline getirir ve seçimi cazip kılar.
	velocity.y = maxf(velocity.y, 0.0) + jump_velocity * 0.42
	Vfx.burst(get_parent(), global_position, Color("#FFD166"), "star")
	bravado_spent.emit("takla")

## Düşerken kurtarış: cesaret harcar, son güvenli zemine döndürür, DÜŞÜŞ SAYILMAZ.
func _save() -> void:
	if bravado <= 0:
		return
	if _dead or _done:
		return
	bravado -= 1
	global_position = _safe
	velocity = Vector3(run_speed * 0.5, jump_velocity * 0.7, 0.0)
	_flipping = false
	if _rig:
		_rig.rotation.x = 0.0
		_rig.force_state("jump")
	Vfx.burst(get_parent(), global_position, Color("#57E3FF"), "spark")
	bravado_spent.emit("kurtaris")

## Cesaret kazan (ana sahne çağırır: temiz iniş serisi, halka, çarktan sıyırma).
func gain_bravado(n := 1) -> void:
	bravado = mini(bravado + n, bravado_max)

func jump_pressed() -> void:
	_jump_buffer = 0.14

## ═══════════════════════════════════════════════════════════════════════════
## DOKUNMA GİRDİSİ — BAĞLAMA GÖRE KURTARIŞ YA DA TAKLA
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLEN KUSUR — TELEFONDA KURTARIŞ HİÇ ÇALIŞMIYORDU.
##
## Kurtarış yalnız `Input.is_action_just_pressed("bt_flip")` ile açılıyordu
## (satır 214) ve o aksiyona `main.gd:719-727` **yalnız KEY_F ve KEY_DOWN**
## bağlıyor. Dokunmatik ayrı yoldan geçiyor (`main.gd:1727`): aşağı kaydırma
## doğrudan `flip_pressed()` → `_try_flip()` çağırıyordu.
##
## Sonuç, hedef platformda (Android/iOS):
##   1. `_save()` HİÇ çağrılmıyordu — kurtarış mekaniği yok hükmünde;
##   2. kurtarmak isteyen oyuncunun aşağı kaydırması cesareti **taklaya**
##      harcıyordu — yani deneme, kurtarış için gereken kaynağı yiyordu;
##   3. cesaret 0'a düşünce kurtarış penceresi de kapanıyordu.
##
## Yani 251 ms → 449 ms çalışmasının tamamı yalnız klavyeli masaüstünü
## düzeltmişti. `bravado_test.gd` bunu göremezdi çünkü `p._save()`'i
## DOĞRUDAN çağırıyor — girdi yolu hiç sınanmıyordu.
##
## Düzeltme: tek giriş noktası bağlamı okur. Düşüyorsan kurtarır, yerdeysen
## takla atar. İki ayrı jest öğretmek yerine aynı jestin doğru şeyi yapması,
## dokunmatikte tek doğru çözümdür — ekranda ikinci bir düğmeye yer yok.
func flip_pressed() -> void:
	if _kurtaris_penceresi():
		_save()
		return
	_try_flip()


## Düşme türü tanımları — bir kez yüklenir.
static var _dusme_veri: Array = []

func _dusme_tanimlari() -> Array:
	if not _dusme_veri.is_empty():
		return _dusme_veri
	var f := FileAccess.open("res://data/content/dusme_turleri.json", FileAccess.READ)
	if f == null:
		return []
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Dictionary:
		_dusme_veri = (v as Dictionary).get("turler", [])
	return _dusme_veri


## Kurtarış penceresi açık mı — `_physics_process` ile AYNI koşul.
## Tek yerde tanımlı olması şart: iki kopya olsaydı biri güncellenmeden kalır
## ve dokunmatik ile klavye farklı davranırdı.
func _kurtaris_penceresi() -> bool:
	return global_position.y < KURTARIS_Y and bravado > 0 \
		and not _dead and not _done

func respawn(pos: Vector3) -> void:
	global_position = pos
	_safe = pos
	_flipping = false
	if _rig:
		_rig.rotation.x = 0.0
	velocity = Vector3.ZERO
	_dead = false
	_done = false
	if _rig:
		_rig.force_state("run")

func is_done() -> bool:
	return _done

func is_dead() -> bool:
	return _dead

class_name Juice
extends Node
## Game-feel bus: audio, trauma screen-shake, particle bursts, haptics.

## MÜZİK DÖNGÜSÜ ONARILDI.
## ÖLÇÜLDÜ: `aurora_ambient.mp3` (artık yok, bkz. aşağı) 122.07 sn ve SONUNDA 3.04 SANİYE DİJİTAL SESSİZLİK var
## (ffmpeg silencedetect: 119.03 → 122.07). Üstelik döngü `finished` sinyaliyle yeniden
## `play()` çağırarak kuruluyordu; bu kod tarafında ayrıca gecikme ekler. Sonuç: her iki
## dakikada bir müzik ~3 saniye tamamen kesiliyordu.
## ÇÖZÜM: sondaki sessizlik kırpıldı, ardından son 2 sn ilk 2 sn'nin üzerine ÇAPRAZ
## KARIŞTIRILDI (acrossfade) — döngü dikişi duyulmaz. Ölçüm: sessizlik bölgesi 1 → 0,
## dikişte RMS oranı 0.94× (seviye sıçraması yok), yükseklik aynı (-15.6 LUFS).
const MUSIC := "res://assets/audio/music/aurora_ambient_loop.ogg"

## ── VARSAYILAN SEVİYELER: TEK YER ────────────────────────────────────────
## Aynı iki sayı ÜÇ yerde okunuyor: `apply_levels`, `_dinlenme_db` ve ayarlar
## ekranının kaydırak kurulumu. Üçüne elle yazılırsa biri değişip ikisi kalır
## ve panel, bus'ın GERÇEK seviyesinden FARKLI bir yüzde gösterir — oyuncu
## kaydırağa dokunmadan "yanlış" görür. Müziğin 0,6'da başlaması ölçülmüş bir
## karar (efektlerin altında kalsın diye ayrıca -8 dB ofset var).
const MUZIK_VARSAYILAN := 0.6
const EFEKT_VARSAYILAN := 0.9

## Majör pentatonik — birleşmeler NOTA gibi duyulsun diye. Doğrusal pitch (eski hâl)
## akortsuz/ucuz duyuluyordu; pentatonikte hangi iki nota üst üste gelirse gelsin uyumlu.
const PENTA := [1.0, 1.122, 1.260, 1.498, 1.682]

var muted := false

## ── TİTREŞİM SES DEĞİL: AYRI KANAL ────────────────────────────────────────
## `haptic()` eskiden `muted` bayrağına bakıyordu — yani oyuncu sesi kapatınca
## titreşim de kapanıyordu, hiç istemediği hâlde. İkisi farklı duyu ve farklı
## ortam: toplu taşımada "ses kapalı + titreşim açık" en sık kullanılan
## birleşim. Tek bayrak bunu İMKÂNSIZ kılıyordu.
## Anahtar adı card-royale ile AYNI (`haptic_on`) — aynı ayar iki oyunda iki ad
## taşımasın; ayarın anlamı oyundan oyuna değişmez.
var haptic_on := true
var shake_target: Node2D
var particle_parent: Node2D

var _bank: Dictionary = {}       # id -> AudioStream (kaynak)
var _pool: Array = []            # havuzlanmış tek-atım player'lar
var _pool_i := 0
var _music: AudioStreamPlayer
var _chain := 0                  # aynı hamledeki ardışık birleşme sayacı (yükselen arpej)
var _trauma := 0.0
var _base_pos := Vector2.ZERO
var _nudge := Vector2.ZERO   # directional board impulse (swipe weight), decays to zero

func _ready() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")
	# SES HARİTASI — her seçim ÖLÇÜMLE gerekçelendirildi (tools/qa/pitchdir.py perde yönü,
	# ffmpeg volumedetect seviye/süre). Kulakla değil sayıyla seçildi.
	_load("move", "res://assets/audio/ui/select_001.ogg")
	# GEÇERSİZ HAMLE: eskiden `select_002` idi — yani NORMAL BİR SEÇİM SESİ. Oyuncu
	# hamlesi reddedildiğinde ödül tonu duyuyordu. `error_003` perde yönü ALÇALAN
	# (0.59×, 0.53 sn) — "olmadı" der.
	_load("nudge", "res://assets/audio/ui2/error_003.ogg")
	_load("merge", "res://assets/audio/ui/confirmation_001.ogg")
	# DOĞMA: eski `click_001` ortalama -26.4 dB idi ve üstüne -12 dB ile çalınıyordu
	# → fiilen duyulmuyordu. `pluck_002` (-21.7 dB) ve seviye -6 dB'ye çekildi.
	_load("spawn", "res://assets/audio/ui2/pluck_002.ogg")
	# BUTON: eski `click_002` YALNIZCA 0.010 SANİYE (441 örnek) idi — oyundaki ~10 buton
	# çağrısının hepsi neredeyse duyulmuyordu. `bong_001` 0.12 sn ve cam tınılı;
	# Aurora-Glass kimliğiyle uyumlu.
	_load("button", "res://assets/audio/ui2/bong_001.ogg")
	_load("toggle", "res://assets/audio/ui/toggle_001.ogg")
	_load("win", "res://assets/audio/jingles/jingles_NES00.ogg")
	# KAYIP: eski `jingles_HIT00` perde yönü YÜKSELEN (1.30×) ve yalnız 0.28 sn — yani
	# kaybetme sesi ÖDÜL gibi duyuluyordu, karakteri TERSTİ. `STEEL01` ALÇALAN (0.47×)
	# ve 1.11 sn; yenilgiye ağırlık verir.
	_load("lose", "res://assets/audio/jingles2/jingles_STEEL01.ogg")
	# YENİ SESLER — bu anlar tamamen SESSİZDİ:
	#   kilometre taşı: `_show_milestone` yalnız görsel afiş gösteriyordu (128/256/512/1024'e
	#     ilk ulaşma sessizdi). `HIT06` perde yönü YÜKSELEN (1.94×).
	#   geri alma: başarılı geri alma `toggle` çalıyordu — ayar sesiyle karışıyordu.
	#   yeni oyun: hiç sesi yoktu. `maximize_006` YÜKSELEN (1.85×).
	_load("milestone", "res://assets/audio/jingles2/jingles_HIT06.ogg")
	_load("undo", "res://assets/audio/ui2/back_003.ogg")
	_load("newgame", "res://assets/audio/ui2/maximize_006.ogg")
	# HAVUZ: eskiden ses başına TEK player vardı → hızlı birleşmeler birbirini KESİYORDU
	# (kaskad birleşmede yalnız son ses duyuluyordu). 12'li havuz katmanlanmayı sağlar.
	for _i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_start_music()
	haptic_on = bool(Save.get_value("haptic_on", true))
	apply_levels()

func _ensure_bus(nm: String) -> void:
	if AudioServer.get_bus_index(nm) >= 0:
		return
	var i := AudioServer.bus_count
	AudioServer.add_bus(i)
	AudioServer.set_bus_name(i, nm)
	AudioServer.set_bus_send(i, "Master")

func _start_music() -> void:
	if not ResourceLoader.exists(MUSIC):
		return
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	var st: AudioStream = load(MUSIC)
	# Akışın KENDİ döngü bayrağı: `finished` → `play()` zinciri kare gecikmesi ekliyordu.
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	elif st is AudioStreamMP3:
		(st as AudioStreamMP3).loop = true
	_music.stream = st
	add_child(_music)
	_music.play()

## Kayıtlı seviyeleri bus'lara uygular (0 = tam sessiz). Ayarlar ekranı bunu çağırır.
func apply_levels() -> void:
	var mv := float(Save.get_value("music_vol", MUZIK_VARSAYILAN))
	var sv := float(Save.get_value("sfx_vol", EFEKT_VARSAYILAN))
	if muted:
		mv = 0.0
		sv = 0.0
	# ── YARIŞ KAPATILDI ──────────────────────────────────────────────────
	# Müzik bus'ının iki sahibi var: kaydırıcı (burası) ve kısma tween'i
	# (`duck`). Tween 0,9 saniye boyunca bus'a ham dB yazıyor ve bittiği yer
	# BAŞLADIĞI andaki dinlenme seviyesi. Oyuncu tam o aralıkta ses ayarını
	# değiştirirse yazdığı değer tween'in bir sonraki adımında ezilir ve müzik
	# ESKİ seviyede kalır — bir sonraki jingle'a kadar. Kaydırıcı kullanıcının
	# açık isteği, kısma geçici bir efekt: çakışmada kaydırıcı kazanır.
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	# Kaydırıcı düzenin ölçülmüş tabanına EKLENİR, onu silmez (SesSeviye).
	# -8 dB müziğin efektlerin altında kalması için kasıtlı bir ofset.
	SesSeviye.uygula("Music", mv, -8.0)
	SesSeviye.uygula("SFX", sv)

## ── AYAR YAZMA: TEK KAPI ─────────────────────────────────────────────────
## NEDEN BURADA: `apply_levels()` seviyeleri KAYITTAN okuyor. Kaydırağı yazan
## taraf kaydı güncelleyip `apply_levels()` çağırmayı atlarsa değer diske
## gider ama bus ESKİ seviyede kalır: ayar "çalışıyor" görünür, hiçbir şey
## değişmez (bu deponun en pahalı kusur sınıfı — sessiz yol). İki adım
## ayrılamayacak şekilde tek fonksiyona kondu; ayarlar ekranı yalnız bunu
## çağırır ve seviye AYNI KAREDE duyulur.
func set_music_vol(v: float) -> void:
	Save.set_value("music_vol", clampf(v, 0.0, 1.0))
	apply_levels()

func set_sfx_vol(v: float) -> void:
	Save.set_value("sfx_vol", clampf(v, 0.0, 1.0))
	apply_levels()

## Kaydırak KURULUM değerleri. Panel kendi varsayılanını yazmasın diye okuma
## da buradan verilir: yazma ve okuma aynı dosyada, aynı sabitle.
func muzik_seviyesi() -> float:
	return clampf(float(Save.get_value("music_vol", MUZIK_VARSAYILAN)), 0.0, 1.0)

func efekt_seviyesi() -> float:
	return clampf(float(Save.get_value("sfx_vol", EFEKT_VARSAYILAN)), 0.0, 1.0)

## Titreşim bus'a yazılmaz; yalnız bayrak + kayıt (bkz. `haptic_on` künyesi).
func set_haptic(on: bool) -> void:
	haptic_on = on
	Save.set_value("haptic_on", on)

func _load(id: String, path: String) -> void:
	if ResourceLoader.exists(path):
		_bank[id] = load(path)

func bind(shake: Node2D, particles: Node2D) -> void:
	shake_target = shake
	particle_parent = particles
	if shake:
		_base_pos = shake.position

## ── TEKRAR EDEN OLAYIN PERDESİ OYNAR ──────────────────────────────────────
##
## ÖLÇÜLDÜ (2026-11-01): aurora'nın 13 ses çağrısından YALNIZ BİRİ perde
## oynatıyordu (`"move"`, `randf_range(0.98, …)`); gerisi sabit. Yani bir
## oturumda yüzlerce kez duyulan `merge` ve `nudge` her seferinde BİREBİR
## aynı örneği aynı perdeden çalıyordu. Bu deponun kendi ses künyesi bunu
## kusur sayıyor: *"aynı dosyayı arka arkaya aynı perdeden çalmak MAKİNE
## hissi verir"* (`night-hunt/scripts/systems/audio.gd`).
##
## ⚠ HER SESE DEĞİL: `win` · `lose` · `newgame` tek atışlık olaylardır ve
## oynatmak onları "kararsız" gösterir — bir zafer sesi her seferinde aynı
## duyulmalıdır. Oynatma yalnız TEKRAR EDEN olaylara uygulanır.
##
## ⚠ ÇAĞIRANIN PERDESİ KORUNUR: `merge` perdeyi notaya göre veriyor
## (pentatonik arpej, bkz. `merge_sound`). Oynatma o notanın ÜSTÜNE küçük
## bir pay ekler, onun yerine geçmez — yoksa arpej bozulur.
const OYNAYAN := {"move": 0.025, "merge": 0.018, "nudge": 0.035, "spawn": 0.030}


func play(id: String, pitch := 1.0, vol_db := 0.0) -> void:
	if muted or not _bank.has(id) or _pool.is_empty():
		return
	var p: AudioStreamPlayer = _pool[_pool_i]
	_pool_i = (_pool_i + 1) % _pool.size()
	p.stream = _bank[id]
	var pay: float = float(OYNAYAN.get(id, 0.0))
	p.pitch_scale = pitch * (1.0 + randf_range(-pay, pay)) if pay > 0.0 else pitch
	p.volume_db = vol_db
	# Havuz paylaşımlı: bus çalma anında akışın yoluna göre seçilir (SesBus).
	SesBus.yonlendir(p)
	p.play()

## Yeni hamle başladı — birleşme zinciri sıfırlanır (arpej her hamlede baştan yükselir).
func begin_move() -> void:
	_chain = 0

## BİRLEŞME SESİ: taşın değeri pentatonik derecesini, aynı hamledeki sıra ise ek yükselişi
## belirler. Sonuç: tek birleşme temiz bir nota, kaskad birleşme yükselen bir arpej.
func merge_sound(value: int) -> void:
	var steps := int(round(log(float(maxi(value, 2))) / log(2.0))) - 1   # 2→0, 4→1, 8→2 …
	# BASAMAK = kaskad içindeki sıra → her hamlede KESİNTİSİZ yükselen arpej.
	# (Değeri basamağa katmak sarmada sesi alçaltıyordu; taş değeri artık yalnız
	#  genel parlaklığı hafifçe yükseltir.)
	var deg := _chain % PENTA.size()
	var oct := floori(float(_chain) / float(PENTA.size()))
	var pitch: float = float(PENTA[deg]) * pow(2.0, float(oct)) * (1.0 + float(steps) * 0.025)
	_chain += 1
	play("merge", clampf(pitch * 0.86, 0.55, 2.6), -3.0)

var _duck_tween: Tween

## MÜZİK KISMA (ducking) — jingle çalarken müzik geri çekilir.
##
## NEDEN: kazanma/kaybetme/kilometre taşı jingle'ı müziğin ÜSTÜNE biniyordu; iki melodi
## aynı anda çalınca ikisi de bulanıklaşıyor ve o anın ağırlığı kayboluyordu. Yayın
## kalitesinde standart çözüm: jingle süresince müziği kıs, sonra yumuşakça geri getir.
## ── DİNLENME SEVİYESİ TEK YERDEN HESAPLANIR (2026-10-23) ─────────────────
## Eskiden iki ayrı hesap vardı ve ikisi ayrışmıştı:
##   · normal yol  : `AudioServer.get_bus_volume_db(mi)` — o anki değer
##   · üst üste binen kısma: `linear_to_db(music_vol) - 8.0` — ELLE formül
## İkincisi `apply_levels`in ARTIK kullanmadığı formüldü: düzenden gelen
## ölçülmüş trim'i (`SesSeviye.taban("Music")`) yok sayıyordu. Yani ikinci bir
## jingle ilkinin kısması bitmeden gelirse müzik, tween sonunda YANLIŞ bir
## seviyeye oturuyordu ve bir sonraki `apply_levels` çağrısına kadar orada
## kalıyordu. Birinci yol da güvenli değil: kısma SÜRERKEN okunursa kısılmış
## değeri "dinlenme" sanar ve her jingle müziği biraz daha aşağı iterdi.
##
## Çözüm: dinlenme seviyesi her zaman sözleşmeden türetilir — `apply_levels`
## ne yazıyorsa o. Tek kaynak, kısmanın hangi anında olursak olalım doğru.
func _dinlenme_db() -> float:
	var mv := float(Save.get_value("music_vol", MUZIK_VARSAYILAN))
	if muted or mv <= 0.001:
		return -80.0
	return SesSeviye.taban("Music") + linear_to_db(mv) - 8.0


func duck(seconds := 1.4, depth_db := 9.0) -> void:
	var mi := AudioServer.get_bus_index("Music")
	if mi < 0 or muted:
		return
	var base := _dinlenme_db()
	if base <= -79.0:
		return                                  # müzik zaten kapalı
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	AudioServer.set_bus_volume_db(mi, base - depth_db)
	_duck_tween = create_tween()
	_duck_tween.tween_interval(seconds)
	_duck_tween.tween_method(
		func(v: float) -> void: AudioServer.set_bus_volume_db(mi, v),
		base - depth_db, base, 0.9)

func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)

## A directional shove of the board in the swipe direction — gives a plain slide weight.
func nudge(dir: Vector2, amount := 7.0) -> void:
	_nudge += dir.normalized() * amount

func _process(delta: float) -> void:
	if shake_target == null:
		return
	# compose the trauma shake and the directional nudge into one offset from base
	var off := Vector2.ZERO
	if _trauma > 0.0:
		_trauma = maxf(_trauma - delta * 1.9, 0.0)
		var amt := _trauma * _trauma * 15.0
		off += Vector2(randf_range(-amt, amt), randf_range(-amt, amt))
	if _nudge.length() > 0.4:
		off += _nudge
		_nudge = _nudge.lerp(Vector2.ZERO, clampf(delta * 12.0, 0.0, 1.0))
	else:
		_nudge = Vector2.ZERO
	if off != Vector2.ZERO or shake_target.position != _base_pos:
		shake_target.position = _base_pos + off

func burst(pos: Vector2, color: Color, amount: int) -> void:
	if particle_parent == null:
		return
	var pt := CPUParticles2D.new()
	pt.position = pos
	pt.one_shot = true
	pt.emitting = true
	pt.amount = maxi(amount, 4)
	pt.lifetime = 0.55
	pt.explosiveness = 0.92
	pt.direction = Vector2(0, -1)
	pt.spread = 180.0
	pt.initial_velocity_min = 90.0
	pt.initial_velocity_max = 240.0
	pt.gravity = Vector2(0, 340.0)
	pt.scale_amount_min = 2.0
	pt.scale_amount_max = 5.5
	pt.color = color
	particle_parent.add_child(pt)
	var tw := pt.create_tween()
	# Temizlik gecikmesi ÖMÜRDEN TÜRER. Sabit 0,9 yazılmıştı; `pt.lifetime`
	# 0,55 olduğu için pay 0,35 oluyordu, card-royale'de ise 0,7/1,1 → 0,40.
	# Aynı karar iki oyunda iki sayı. Üstelik ömür büyütülürse sabit gecikme
	# parçacıkları ORTASINDA keser — kimse fark etmeden.
	tw.tween_interval(pt.lifetime + Hareket.sure("solma"))
	tw.tween_callback(pt.queue_free)

## Titreşim YALNIZ kendi anahtarına bakar; `muted` SES kanalının bayrağıdır
## (bkz. `haptic_on` künyesi — yanlış kanala bağlıydı).
func haptic(ms := 16) -> void:
	if not haptic_on:
		return
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)

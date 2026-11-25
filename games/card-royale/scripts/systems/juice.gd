class_name Juice
extends Node
## Shared game-feel bus for every card game: pooled one-shot SFX (pitch/volume per call),
## particle bursts, and haptics. Cards live and die fast, so audio players are pooled.

var muted := false
var particle_parent: Node2D

var _bank: Dictionary = {}      # id -> Array[AudioStream] (çeşitlilik havuzu)
var _son: Dictionary = {}       # id -> son çalan indeks (tekrarı önler)
var _pool: Array = []           # AudioStreamPlayer round-robin
var _pi := 0

## ── ÇEŞİTLİLİK HAVUZLARI (2026-08-29) ────────────────────────────────────
##
## SORUN: tek bir oturumda `place` 43 kez, `stock` 24 kez çalıyordu ve HER
## SEFERİNDE AYNI DOSYAYDI. Perde yığın derinliğine göre değişiyordu ama örnek
## aynı kaldığı için kulak tekrarı yakalıyor — 56 oyunluk bir uygulamada bu
## matkap etkisi yapar.
##
## KAYNAK ZATEN DEPODAYDI: `assets/audio/ui2` altında 100 dosya duruyordu ve
## KODDAN SIFIR REFERANSI vardı — indirilmiş, APK'ya giriyor, hiç çalmıyordu.
## Yeni indirme yok; var olan kullanıldı.
##
## HANGİSİNİN KARDEŞ OLDUĞU ÖLÇÜLDÜ, VARSAYILMADI (ffmpeg volumedetect):
##
##   select  0.043 · 0.043 · 0.383 · 0.383 · 0.383 · 1.944 · 0.047 · 0.047 sn
##   click   0.100 (-26.4 dB) · 0.010 (-14.6) · 0.010 (-18.6) · 0.010 (-11.6)
##
## REDDEDİLENLER ve NEDENİ:
##   · select_003..006 — 0.383 ve 1.944 sn. `select_006` mevcut sesin 45
##     KATI uzunlukta; dağıtım kaskadında iki saniyelik bir ses çalardı.
##   · ui2/click_* — mevcut `click_001`den 10 kat kısa ve 8-15 dB DAHA
##     YÜKSEK. Havuza atmak deste sesini rastgele zıplatırdı.
## Bu ölçüm yapılmasaydı "155 dosyayı bağladım" denip duyulur bir kusur
## eklenmiş olurdu. `stock` ve `invalid` bilerek TEK KALDI.
func _ready() -> void:
	# ölçülen kardeşler: 0.043–0.047 sn bandı
	_havuz("deal", ["res://assets/audio/ui/select_001.ogg",
		"res://assets/audio/ui2/select_002.ogg",
		"res://assets/audio/ui2/select_007.ogg",
		"res://assets/audio/ui2/select_008.ogg"])
	# ölçülen kardeşler: 0.139 sn, seviye yayılımı 2.2 dB
	_havuz("flip", ["res://assets/audio/ui/toggle_001.ogg",
		"res://assets/audio/ui2/toggle_002.ogg",
		"res://assets/audio/ui2/toggle_003.ogg"])
	# EN ÇOK ÇALAN SES (43×/oturum) — en çok çeşitliliği hak eden bu
	_havuz("place", ["res://assets/audio/ui/confirmation_001.ogg",
		"res://assets/audio/ui2/confirmation_002.ogg",
		"res://assets/audio/ui2/confirmation_003.ogg",
		"res://assets/audio/ui2/confirmation_004.ogg"])
	_load("stock", "res://assets/audio/ui/click_001.ogg")
	_load("invalid", "res://assets/audio/ui/click_002.ogg")
	_load("button", "res://assets/audio/ui/select_002.ogg")
	# ── KALDIRMA SESİ (2026-08-20) ────────────────────────────────────────
	# `_begin_drag` SIFIR kanaldı: kart parmağa yapışırken hiçbir tepki yoktu.
	# Ayrı bir dosya indirmek yerine mevcut `toggle_001` yüksek perdeyle
	# kullanılıyor — "kaldırma" ile "çevirme" akraba sesler olmalı, ikisi de
	# kartın havalanması. Yeni varlık indirmeden bir kanal açılıyor.
	_load("lift", "res://assets/audio/ui/toggle_001.ogg")
	_load("win", "res://assets/audio/jingles/jingles_NES00.ogg")
	for _i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"          # gerçek SFX bus'ı → ayarlardaki efekt seviyesi buradan işler
		add_child(p)
		_pool.append(p)

func _load(id: String, path: String) -> void:
	if ResourceLoader.exists(path):
		_bank[id] = [load(path)]


## Var olan dosyalardan bir çeşitlilik havuzu kurar. Olmayan yol sessizce
## atlanır — eksik varlık oyunu çökertmemeli.
func _havuz(id: String, yollar: Array) -> void:
	var akislar: Array = []
	for yol in yollar:
		if ResourceLoader.exists(String(yol)):
			akislar.append(load(String(yol)))
	if not akislar.is_empty():
		_bank[id] = akislar


func play(id: String, pitch := 1.0, vol_db := 0.0) -> void:
	if muted or not _bank.has(id):
		return
	var akislar: Array = _bank[id]
	var i := 0
	if akislar.size() > 1:
		# ÜST ÜSTE AYNI ÖRNEK ÇALMAZ. Saf rastgele seçimde dört sesli bir
		# havuzda arka arkaya aynı dosyanın gelme olasılığı %25'tir ve kulak
		# tam o tekrarı yakalar — çeşitlilik eklenmiş ama duyulmamış olur.
		i = _son.get(id, -1)
		while i == int(_son.get(id, -1)):
			i = randi() % akislar.size()
		_son[id] = i
	var p: AudioStreamPlayer = _pool[_pi]
	_pi = (_pi + 1) % _pool.size()
	p.stream = akislar[i]
	p.pitch_scale = pitch
	p.volume_db = vol_db
	# Havuz paylaşımlı: bus çalma anında akışın yoluna göre seçilir (SesBus).
	SesBus.yonlendir(p)
	p.play()

## ── YANLIŞ KANAL DÜZELTİLDİ (2026-10-31) ───────────────────────────────────
##
## ESKİ HÂLİ: `if not muted and OS.has_feature("mobile")`. Haptik SES
## bayrağına bağlıydı ve sonuç iki yönlü yanlıştı:
##   · oyuncu SESİ kısınca titreşim de susuyordu (istemediği şey oldu)
##   · oyuncu TİTREŞİMİ kapatınca HİÇBİR ŞEY olmuyordu (istediği şey olmadı)
## Ayarlar ekranındaki "TİTREŞİM" satırı (`royale_shell.gd:207`)
## `AudioBus.haptic_on`u yazıyor; bu yol onu hiç görmüyordu. Oyunun kendi
## DOĞRU nöbetçisi `audio_bus.gd:88-90` zaten vardı — bu işlev onu baypas
## ediyordu, yani kusur eksiklik değil İKİ AYRI YOL olmasıydı.
##
## Artık tek geçitten geçiyor ve kademe ADIYLA isteniyor.
func haptik(kademe := "hafif") -> bool:
	return Hareket.dokun(kademe)


## GERİYE DÖNÜK İMZA — kaldırılmadı, çünkü ham ms ile çağıran iki dosya
## (`scripts/games/memory/memory_view.gd:110`,
##  `scripts/games/kuletirmanisi/kuletirmanisi_view.gd:85`) bu göçün kapsamı
## dışında ve onlara dokunmadan da geçide sokulmaları gerekiyordu. Çözüm:
## ms'yi KAPIDA ölçeğin en yakın kademesine çevirmek. Yeni kod `haptik(kademe)`
## çağırmalı; bu imza bir köprü, hedef değil.
func haptic(ms := 12) -> void:
	Hareket.dokun(Hareket.haptik_kademe(ms))

func burst(pos: Vector2, color: Color, amount := 20) -> void:
	if particle_parent == null:
		return
	var pt := CPUParticles2D.new()
	pt.position = pos
	pt.one_shot = true
	pt.emitting = true
	pt.amount = maxi(amount, 4)
	pt.lifetime = 0.7
	pt.explosiveness = 0.9
	pt.direction = Vector2(0, -1)
	pt.spread = 180.0
	pt.initial_velocity_min = 120.0
	pt.initial_velocity_max = 320.0
	pt.gravity = Vector2(0, 480.0)
	pt.scale_amount_min = 3.0
	pt.scale_amount_max = 7.0
	pt.color = color
	particle_parent.add_child(pt)
	var tw := pt.create_tween()
	# Temizlik gecikmesi ÖMÜRDEN TÜRER (bkz. aurora-2048/juice.gd aynı yer).
	tw.tween_interval(pt.lifetime + Hareket.sure("solma"))
	tw.tween_callback(pt.queue_free)

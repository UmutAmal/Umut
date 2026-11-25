extends Node2D

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")

const AD_BUS := preload("res://addons/umuty_engine/scripts/ad_bus.gd")

## KADRAJ DERECELENDİRMESİ — vinyet + köşe soluklaştırma + ayrık tonlama.
## Ölçüm altı oyunun altısında da histogramın GÖLGE bandının boş olduğunu
## gösterdi; siyah çıpası olmayan görüntü ne kadar renk katılırsa katılsın
## "yıkanmış" görünür. Bkz. addons/umuty_engine/scripts/frame_grade.gd
const FRAME_GRADE := preload("res://addons/umuty_engine/scripts/frame_grade.gd")
## Okey — ana sahne. Masa, botlar ve tur akışı.
##
## SORUMLULUK AYRIMI: bu dosya YALNIZ akışı sürer (kimin sırası, bot ne zaman
## oynar, ekran ne zaman yenilenir). Kurallar `scripts/core/`da, çizim
## `scripts/ui/`da. Bu ayrım v1.1'de ağ katmanını eklemeyi mümkün kılan şey.

## ── TEMPO ARTIK KİŞİLİK BAŞINA ─────────────────────────────────────────────
## Bu sabit üç botun da hızını aynı yapıyordu. Tempo, HER TURDA çalışan tek
## kanal — hem normal hem 101 varyantında görülür/duyulur, yani kişiliğin en
## ucuz ve en sürekli göstergesi. Sabit yalnız yedek olarak duruyor.
const BOT_DELAY := 0.75      # yedek: kişilik yoksa bu kullanılır

## ── BOT KADROSU — MASAYA BAĞLI, RASTGELE DEĞİL ────────────────────────────
##
## Rastgele seçim kişiliğin tek amacını yok eder: bir rakibi okumayı öğrenmek
## için onunla TEKRAR TEKRAR oturmak gerekir. Her elde yeni üç yabancı = yine
## okunacak bir şey yok. Bu yüzden kadro MASAYA sabittir: "Kahvehane"ye
## oturursan hep aynı üç yüz. Öğrenilebilirliğin bedeli budur.
var _botlar_veri: Array = []
var _masalar_veri: Array = []

func _kadro_yukle() -> void:
	for ad in ["botlar", "masalar"]:
		var f := FileAccess.open("res://data/content/%s.json" % ad, FileAccess.READ)
		if f == null:
			continue
		var v = JSON.parse_string(f.get_as_text())
		f.close()
		if v is Dictionary:
			if ad == "botlar":
				_botlar_veri = (v as Dictionary).get("botlar", [])
			else:
				_masalar_veri = (v as Dictionary).get("masalar", [])


## Etkin masanın kadrosundaki `koltuk`. Kadro yoksa boş sözlük — bot
## varsayılanlarla oynar, oyun durmaz.
func _kisilik(koltuk: int) -> Dictionary:
	if _botlar_veri.is_empty() or _masalar_veri.is_empty():
		return {}
	var mi: int = int(SaveBus.get_value("okey_masa", 0)) if has_node("/root/SaveBus") else 0
	mi = clampi(mi, 0, _masalar_veri.size() - 1)
	var kadro: Array = (_masalar_veri[mi] as Dictionary).get("kadro", [])
	var i := koltuk - 1
	if i < 0 or i >= kadro.size():
		return {}
	for b in _botlar_veri:
		if String((b as Dictionary).get("id", "")) == String(kadro[i]):
			return b
	return {}

var game: OkeyGame
var bots: Array = []
var seat := 0
var _table: OkeyTableView
var _status: Label
var _font: Font
var _busy := false
## GERİ AL için ıstaka düzeni geçmişi (en fazla 20 adım)
var _undo: Array = []

## ── TUR ZAMANLAYICISI ────────────────────────────────────────────────────────
##
## Levhalarda yeşil çubuk ÇİZİLİYORDU ama hiç işlemiyordu — hep dolu duruyordu.
## Zamanlayıcı iki iş yapar:
##   1. BASKI — okey turnuvada süreli oynanır; süresiz tur oyunu tembelleştirir
##   2. TIKANMA ÖNLEME — oyuncu ekranı açık bırakıp giderse masa sonsuza kadar bekler
## Süre dolunca oyuncu adına OTOMATİK hamle yapılır (çek + en zayıf taşı at),
## çünkü eli iptal etmek diğer üç oyuncuyu cezalandırır.
const TURN_SECONDS := 20.0
var _turn_left := TURN_SECONDS

## ÇETELE — el el puan geçmişi. Maçın anlamı bu tabloda.
var _score_rows: Array = []

var _menu: OkeyMenu
var _menu_layer: CanvasLayer
var _audio: OkeyAudio

var _ads: Node
## GÜNLÜK SERİ + HAFTALIK MEYDAN OKUMA — `addons/umuty_engine/scripts/`
## altındaki iki saf mantık sınıfı (11 oyunda aynı md5). El bitince işlenir.
var seri: RefCounted = null
var etkinlik: RefCounted = null

func _ready() -> void:
	# ── SİMGE YEDEĞİ ────────────────────────────────────────────────────
	# Android 15+ renkli emoji yazı tipini Godot çizemiyor; simgeler
	# ekranda SESSİZCE kayboluyor. Pakete konan tek-renk simge yüzü her
	# yazı tipine yedek olarak bağlanır. (bkz. simge_yedegi.gd)
	SIMGE_YEDEGI.kur()
	# ── TİPOGRAFİ ÖLÇEĞİ BAĞLANIR ───────────────────────────────────────
	# Değerler `UiKit.PUNTO` sabitiyle BİREBİR aynı, yani bu satır tek pikseli
	# değiştirmez; kattığı şey ölçeğin oyun başına DEĞİŞTİRİLEBİLİR olması.
	# Kaynak atanmayan bir sahne sabitle çalışmaya devam eder (`_punto` düşer),
	# bu yüzden kısmi bağlama güvenlidir.
	# Palet 2026-10-30'da bu iki oyun için de üretildi. Kapsamı DAR ve
	# bilinir: `UiKit` paleti yalnız ikincil düğmede, perde/gölge/kontur
	# ve pasif düğme yüzeyinde okur. Tema kataloğu (THEMES) dokunulmaz.
	UiKit.palet = load("res://assets/palet.tres")
	UiKit.tipografi = load("res://assets/tipografi.tres")
	Hareket.etkin = load("res://assets/hareket.tres")
	# ── SERİ + MEYDAN OKUMA YÜKLENİR (işlenmez) ─────────────────────────
	# İşleme el bitiminde (`_on_hand_end`). Burada yalnız kayıt okunur:
	# menüyü açıp kapatan oyuncuya hak etmediği seri verilmemeli.
	seri = load("res://addons/umuty_engine/scripts/seri.gd").sozlukten(
		_sb_get("seri", {}))
	etkinlik = load("res://addons/umuty_engine/scripts/etkinlik.gd").sec(
		load("res://addons/umuty_engine/scripts/etkinlik.gd").hafta_anahtari(
			Time.get_date_string_from_system()))
	etkinlik.yukle(_sb_get("etkinlik", {}), etkinlik.anahtar)
	# REKLAM: masa bandı (kullanıcının özel isteği). SAĞ ÜST, bot panelleri
	# arasındaki boşlukta (`ad_bus.BANT_KONUM = (844, 120)`, 1280×720 tuval).
	# Künye "sol üst" diyordu — oynarken görüldü, yanlıştı. 25 sn görünür /
	# 45 sn gizli, ilk 20 saniye hiç çıkmaz. Bkz. ad_bus.gd masa bandı bölümü.
	_ads = AD_BUS.new()
	add_child(_ads)
	_ads.bant_baslat(self)
	# ── YAZI TİPİ: BITTER, AĞIRLIĞI SABİTLENMİŞ ─────────────────────────────
	# Burada `assets/fonts/ui.ttf` aranıyordu. O dosya HİÇ YOKTU — klasör boştu.
	# `ResourceLoader.exists()` koruması yüzünden hiçbir hata çıkmıyor, oyun
	# sessizce Godot'un varsayılan yazı tipiyle çalışıyordu. Sekiz oyunun
	# altısında markalı bir yazı tipi var, bu ikisinde yoktu; künye paneli ise
	# "SIL Open Font License" diye var olmayan bir yazı tipini sayıyordu.
	#
	# BITTER SEÇİLDİ: dilim tırnaklı (slab) bir yüz. Okey bir kahve oyunu;
	# taşların üstündeki RAKAMLAR ekranın en çok okunan ögesi ve tırnaklı
	# rakamlar hem basılı bir kutu oyunu hissi veriyor hem 6/8/9'u birbirinden
	# net ayırıyor. Türkçe kapsamı tam (ı İ ğ Ğ ş Ş ç ö ü — glif taraması
	# `release_gate.denetim_yazitipi_kapsami` ile doğrulandı).
	#
	# AĞIRLIK DOSYAYA SABİTLENDİ, MOTORA BIRAKILMADI: Bitter DEĞİŞKEN bir yazı
	# tipiydi ve öntanımlı örneği wght=100 — THIN. Doğrudan yüklenince oyun saç
	# teli inceliğinde yazıyla açılıyordu (cihazda görüldü).
	#
	# Önce doğru yol denendi: `FontVariation` + `variation_opentype`.
	# **Godot 4.6.2'de bu çalışmıyor.** Ölçüldü:
	#     desteklenen eksen : { 2003265652: (100, 900, 100) }
	#     wght=100 → "OKEY" 128.0 px
	#     wght=900 → "OKEY" 128.0 px      ← hiç değişmiyor
	#     variation_embolden = 0.6 → 129.0 px   ← bu çalışıyor
	# Yani eksen uygulanmıyor; dize anahtarı da tam sayı etiket de fark etmiyor.
	# (Aynı tuzak Space Grotesk'te de var: öntanımlı 300/Light — aurora ve
	# card-royale onu sabitlemeden yüklüyor, yani her yerde Light çiziliyor.)
	#
	# ÇÖZÜM: değişken yazı tipi yayın öncesi `fontTools` ile wght=600'e
	# örneklenip STATİK dosya olarak paketlendi. OFL değişikliğe izin veriyor;
	# Bitter'ın saklı adı "Bitter Pro" ve bu ad kullanılmıyor. Motorun eksen
	# desteğine hiç bağımlılık kalmadı.
	var fp := "res://assets/fonts/bitter/Bitter-SemiBold.ttf"
	if ResourceLoader.exists(fp):
		_font = load(fp)
	_audio = OkeyAudio.new()
	add_child(_audio)
	_show_menu()

## MENÜ ÖNCE AÇILIR: oyun doğrudan masaya düşmez. Sebep — kullanıcının istediği üç
## ayar (varyant, bot başına zorluk, skinler) oyun BAŞLAMADAN seçilmeli; masaya
## düşüp sonra ayar aramak mobilde en sık şikâyet edilen akıştır.
	# KADRAJ DERECELENDİRMESİ — ölçüm bu sahnenin orta tonlara sıkıştığını
	# gösterdi (gölge 0.058 · orta 0.809 · ışık 0.133). Masa oyununda kadraj
	# zaten tahtayla sınırlı; "masa" hazır ayarı dar ve yumuşak vinyet verir,
	# taşların kenarını yemez ama masaya derinlik ve çerçeve kazandırır.
	# 2B oyun: post etki dünyanın ÜSTÜNDE (katman 1), menülerin ALTINDA (10+).
	var _fg := FRAME_GRADE.kur(self, "masa", true)
	# KATMAN 5: bu projede masa ve el de kanvas katmanlarında duruyor (varsayılan 1).
	# Post etki 1'de kalınca onların ALTINDA çiziliyor ve hiçbir etkisi olmuyordu —
	# ölçüm önce/sonra birebir aynı çıktı, hata da uyarı da vermeden.
	# 5: tahtanın üstünde, menü (10) ve duraklatma (30) katmanlarının altında.
	_fg.layer = 5

func _show_menu() -> void:
	# Menüye dönüşte menü parçası; `muzik_cal` aynı parça çalıyorsa
	# dokunmaz, yani menü↔masa gidip gelmek sesi yeniden başlatmaz.
	if _audio:
		_audio.muzik_cal(OkeyAudio.MUZIK_MENU)
	# Masa bandı menüde susar: konumu menü kartının sağ kenarına denk geliyor
	# ve KURALLAR düğmesini örtüyordu (yanlışlıkla tıklama riski, bkz. ad_bus).
	if _ads:
		_ads.call("bant_menu_durumu", true)
	_menu_layer = CanvasLayer.new()
	_menu_layer.layer = 10
	add_child(_menu_layer)
	_menu = OkeyMenu.new()
	_menu_layer.add_child(_menu)
	_menu.setup(_font)
	_menu.start_game.connect(_on_start)
	_menu.continue_game.connect(_on_continue)

## QA koşumu ve otomatik oynatıcı bu adı arar (diğer altı oyunda da aynı sözleşme).
## Menüyü kapatır ve kayıtlı ayarlarla oyunu başlatır.
func hide_menu() -> void:
	if _menu == null:
		return
	var sb = get_node_or_null("/root/SaveBus")
	var lv: Array = [OkeyBot.Level.NORMAL, OkeyBot.Level.NORMAL, OkeyBot.Level.NORMAL]
	var v := OkeyGame.Variant.NORMAL
	if sb:
		var stored = sb.call("get_value", "okey_levels", [])
		if stored is Array and (stored as Array).size() == 3:
			lv = (stored as Array).duplicate()
		v = int(sb.call("get_value", "okey_variant", OkeyGame.Variant.NORMAL))
	_on_start({"variant": v, "levels": lv})

func _hide_menu() -> void:
	if _ads:
		_ads.call("bant_menu_durumu", false)
	if _menu_layer:
		_menu_layer.queue_free()
		_menu_layer = null
		_menu = null

func _on_start(cfg: Dictionary) -> void:
	_hide_menu()
	OkeySave.clear()
	game = OkeyGame.new()
	game.setup(randi(), int(cfg.get("variant", OkeyGame.Variant.NORMAL)), 0)
	_audio.play("deal", -6.0, false)     # dağıtım hışırtısı
	# Masaya geçince parça değişir; menü parçası masada çalmaya devam
	# ederse iki bağlam tek sesle karışır.
	_audio.muzik_cal(OkeyAudio.MUZIK_MASA)
	_kadro_yukle()
	bots = []
	var lv: Array = cfg.get("levels", [])
	for i in 4:
		# koltuk 0 insan; botlar 1-2-3 sırasıyla menüdeki üç seçiciden gelir
		var l: int = int(lv[i - 1]) if i >= 1 and i - 1 < lv.size() else OkeyBot.Level.NORMAL
		var bot := OkeyBot.new(l, i * 97 + 3)
		# KİŞİLİK BECERİNİN ÜSTÜNE BİNER; `l` (oyuncunun menüden seçtiği
		# zorluk) korunur. İki eksen ayrı kaldığı sürece çakışmazlar.
		bot.kisilik = _kisilik(i)
		# KURAL SETİ BOTA DA GİDER: bot hangi oyunu oynadığını bilmezse per
		# tanımı klasik kalır ve el hiç bitmez (çökme yok, sessiz kilit).
		bot.kural = game.meld_kural()
		bots.append(bot)
	_hand_start_ms = Time.get_ticks_msec()
	_build_ui()
	_maybe_tutorial()
	_advance()

func _on_continue() -> void:
	_hide_menu()
	_new_or_continue()
	_build_ui()
	_advance()

func _new_or_continue() -> void:
	var saved := OkeySave.load_game()
	if saved.has("game"):
		# KAYITTAN DEVAM: masa aynen kaldığı yerden gelir
		game = saved["game"]
		bots = []
		var lv: Array = saved.get("bots", [])
		for i in 4:
			var bl := OkeyBot.new(int(lv[i]) if i < lv.size() else OkeyBot.Level.NORMAL, i * 97 + 3)
			bl.kisilik = _kisilik(i)
			bl.kural = game.meld_kural()
			bots.append(bl)
		# ⚠ EL SATIRLARI DA GERİ YÜKLENİR — YAZILIYOR AMA OKUNMUYORDU.
		# `okey_rows` her el sonunda diske yazılıyordu (bu dosyada, 991)
		# ve hiçbir yerden OKUNMUYORDU. "DEVAM ET" ile dönen oyuncu
		# çetelede el-el dökümü BOŞ görüyordu; toplamlar `game.scores`
		# içinden geldiği için eksiklik yalnız dökümdeydi — yani veri
		# diskteydi, ekrana hiç ulaşmıyordu
		# (`umuty-olu-kayit-anahtari`nin ters yönü: yazılan ama okunmayan).
		var sb3 = get_node_or_null("/root/SaveBus")
		if sb3 != null:
			var ham = sb3.call("get_value", "okey_rows", [])
			if ham is Array:
				_score_rows = (ham as Array).duplicate()
		return
	game = OkeyGame.new()
	game.setup(randi(), OkeyGame.Variant.NORMAL, 0)
	bots = []
	for i in 4:
		var bn := OkeyBot.new(OkeyBot.Level.NORMAL, i * 97 + 3)
		bn.kisilik = _kisilik(i)
		bn.kural = game.meld_kural()
		bots.append(bn)

func _build_ui() -> void:
	var hands_played := int(_sb_get("okey_hands", 0))
	var tbl := OkeySkins.table_by_id(String(_sb_get("okey_table_skin", "klasik_yesil")))
	var tls := OkeySkins.tile_by_id(String(_sb_get("okey_tile_skin", "fildisi")))
	var layer := CanvasLayer.new()
	add_child(layer)
	_table = OkeyTableView.new()
	_table.seat = seat
	_table.size = get_viewport_rect().size
	layer.add_child(_table)
	# Rakip adları botlar.json'dan; kişilik verisi yoksa koltuk numarasına düşer.
	var _adlar: Array = ["", "", "", ""]
	for _k in range(1, 4):
		var _kd: Dictionary = _kisilik(_k)
		# ── BOT ADI DA ÇEVİRİ HATTINDAN GEÇER ──────────────────────────────
		# 24 bot adı `data/content/botlar.json` içinde Türkçe duruyor ve
		# masadaki levhalarla skor tablosunda HAM basılıyordu: İngilizce
		# arayüzde oyuncu "Sabırlı Nedim" ve "Ölçülü Sema" görüyordu.
		# `anahtar.py` göremez — dize kodda değil veri dosyasında.
		_adlar[_k] = tr(String(_kd.get("ad", "")))
	_table.rakip_adlari = _adlar
	_table.setup(game, tbl, tls, _font)
	_table.tile_clicked.connect(_on_tile)
	_table.discard_clicked.connect(_on_take_discard)
	_table.tiles_reordered.connect(_on_reorder)
	_table.action.connect(_on_action)

	# DURAKLAT DÜĞMESİ — masadan çıkışın tek yolu. Yoksa oyuncu uygulamayı
	# kapatmaktan başka bir şey yapamaz.
	var pb := Button.new()
	pb.text = "II"
	pb.position = Vector2(_vw() - 76.0, 18.0)
	pb.custom_minimum_size = Vector2(58.0, 58.0)
	pb.size = pb.custom_minimum_size
	pb.focus_mode = Control.FOCUS_NONE
	UiKit.apply_button(pb, Color("#FFD166"), "ghost", _font, 24)
	pb.pressed.connect(_open_pause)
	layer.add_child(pb)

	# EMOJİ ÇUBUĞU — masadaki tek sosyal katman. Rakipler bot ama tepki VERİRLER.
	var eb := EmoteBar.new()
	eb.setup(Vector2(22.0, get_viewport_rect().size.y - 150.0), "#FFD166", _font)
	eb.picked.connect(_on_emote)
	layer.add_child(eb)

	_status = Label.new()
	_status.position = Vector2(36, 30)
	_status.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
	_status.add_theme_color_override("font_color", Color("#FFFFFF"))
	layer.add_child(_status)
	_update_status()

func _vw() -> float:
	return get_viewport_rect().size.x

## Duraklatma menüsünü aç.
## Oyuncu emoji attı: kendi üstünde göster, sonra BOTLAR karşılık versin.
##
## Bot tepkisi duruma bağlı: önde olan sevinir, geride olan üzülür. Rastgele emoji
## atmak "bot" olduklarını hatırlatır; duruma uygun tepki masayı canlı hissettirir.
func _on_emote(e: String) -> void:
	_pop_emote(seat, e)
	_audio.play("click", -8.0)
	for p in [1, 2, 3]:
		var delay := 0.35 + float(p) * 0.28
		get_tree().create_timer(delay).timeout.connect(func() -> void:
			if game == null:
				return
			var mine := int(game.scores[seat])
			var theirs := int(game.scores[p])
			var cevap := "😄"
			if String(game.kural.get("puanlama", "el")) == "ceza":
				# ceza kipinde DÜŞÜK puan iyidir
				cevap = "😅" if theirs > mine else "🔥"
			else:
				cevap = "🔥" if theirs > mine else "😅"
			if e == "🤔":
				cevap = "🤔"
			_pop_emote(p, cevap))

func _pop_emote(player: int, e: String) -> void:
	if _table == null:
		return
	var pop := EmotePop.new()
	_table.add_child(pop)
	pop.start(_table.seat_pos(player) + Vector2(0.0, -46.0), e, _font)

func _open_pause() -> void:
	if _paused:
		return
	_paused = true
	_pause_layer = CanvasLayer.new()
	_pause_layer.layer = 30
	add_child(_pause_layer)
	var pm := OkeyPause.new()
	_pause_layer.add_child(pm)
	pm.setup("#FFD166", float(_sb_get("okey_sfx", 0.9)) > 0.01, _font)
	pm.resume.connect(_close_pause)
	pm.show_scores.connect(func() -> void: show_scoreboard())
	pm.show_stats.connect(func() -> void: _show_stats())
	pm.show_legal.connect(func() -> void: _show_legal())
	pm.sfx_toggled.connect(func(on: bool) -> void:
		var sb = get_node_or_null("/root/SaveBus")
		if sb:
			sb.call("set_value", "okey_sfx", 0.9 if on else 0.0)
			sb.call("save_state")
		_audio.apply_levels())
	pm.to_menu.connect(func() -> void:
		_close_pause()
		OkeySave.store(game, bots.map(func(b): return (b as OkeyBot).level))
		get_tree().reload_current_scene())

## İLK OYUNDA ÖĞRETİCİ. Bir kez gösterilir; bir daha rahatsız etmez.
## QA: açık öğretici kaplamasını kapat.
##
## NEDEN VAR: görsel regresyon referansı menüyü geçtikten sonra ÖĞRETİCİ
## kaplamasında ("GÖSTERGE — 1/5, devam için dokun") takılıyordu. Kaplama
## dokunuş beklediği için yakalama yine oynanışı değil bir paneli ölçüyordu.
## `tools/qa/shoot.gd` bu yöntemi YÖNTEM VARLIĞINA göre arar; normal oyunda
## hiçbir yerden çağrılmaz. Öğreticinin "görüldü" kaydını YAZMAZ — QA koşusu
## oyuncunun kaydını değiştirmemeli.
func qa_dismiss() -> void:
	if _tut_layer and is_instance_valid(_tut_layer):
		_tut_layer.queue_free()
		_tut_layer = null
		_paused = false


## QA: KODLA KURULAN EKRANI AÇ — görsel regresyon kapsamı için.
##
## NEDEN VAR (2026-10-31): `docs/qa/baselines/` altındaki referanslar oyun
## başına TEK ana kare. Ayarlar · duraklat · sonuç ekranlarının tabanı sekiz
## oyunun sekizinde de yoktu — yani ayar satırları baştan aşağı bozulsa görsel
## kapı yeşil kalırdı. Bu ekranlar `.tscn` değil kodla kurulduğu için
## `QA_SCENE` ile yüklenemezler; `tools/qa/shoot.gd` ağaçta `qa_ekran`
## YÖNTEMİ olan düğümü arar (sınıf adına göre değil — okey `GameShell`
## kullanmıyor, dört bibo oyunundaki kanca buraya ulaşmıyor).
##
## ⚠ OKEY'DE "AYARLAR" AYRI BİR PANEL DEĞİL. Ayarlar ana menü kartının
## satırlarıdır. Bu yüzden kanca menüyü YENİDEN AÇAR: `shoot.gd` 1. karede
## `qa_play()` ile menüyü geçip masayı yakalıyor, yani 10. karede menü artık
## ağaçta YOK. Menüyü açmadan `true` dönmek, masanın karesini "ayarlar" diye
## kaydetmek olurdu — sessizce yanlış referans, kapının hiç fark etmeyeceği
## türden.
##
## Sonra liste SONA itilir (`OkeyMenu.qa_ayarlar`): kart ekran tavanına
## takılınca satırlar kaydırmaya giriyor ve ilk kare yalnız üst satırları
## (OYUN · BOT) gösteriyor. KADRO ve TİTREŞİM satırları kadrajın dışında
## kalırdı — tam olarak korumaya almak istediğimiz iki satır.
##
## DÖNÜŞ: ekran gerçekten açıldıysa true. Tanımadığı ad için false döner ve
## `shoot.gd` aramaya devam eder; hiçbir düğüm açamazsa yakalama çıkış kodu 3
## ile DÜŞER — sessizce ana kareyi kaydedip "✓" demek bu deponun en pahalı
## tuzağı (bkz. docs/KALAN_ISLER.md "boş kare tuzağı").
##
## Normal oyunda hiçbir yerden çağrılmaz.
func qa_ekran(ad: String) -> bool:
	match ad:
		"ayarlar":
			# Üstteki katmanlar önce iner: duraklatma 30, öğretici 28, menü 10.
			# Menüyü açıp duraklatmayı açık bırakmak menünün ÜSTÜNE panel
			# çizerdi ve kare yine ayarları göstermezdi.
			qa_dismiss()
			_close_pause()
			if _menu == null or not is_instance_valid(_menu):
				_show_menu()
			if _menu == null:
				return false
			_menu.visible = true
			_menu.qa_ayarlar()
			return true
		"durakla":
			# DURAKLATMA VE KÜNYE EKRANLARININ DA TABANI OLMALI (2026-11-11).
			# Kanca yazmak kapıyı kurmuyor; tabanı olmayan ekranda ne olduğu
			# BİLİNMEZ. Aurora'nın künyesinde tam bu boşlukta bir kusur
			# bulundu (metin panelden taşıyor, KAPAT atıf satırını örtüyor).
			qa_dismiss()
			if _menu != null and is_instance_valid(_menu):
				_menu.visible = false
			_close_pause()
			_open_pause()
			return _pause_layer != null
		"kunye":
			qa_dismiss()
			_close_pause()
			if _menu != null and is_instance_valid(_menu):
				_menu.visible = false
			_show_legal()
			return true
	return false


var _tut_layer: CanvasLayer

func _maybe_tutorial() -> void:
	var sb = get_node_or_null("/root/SaveBus")
	if sb == null or bool(sb.call("get_value", "okey_tutorial_done", false)):
		return
	_paused = true
	var layer := CanvasLayer.new()
	layer.layer = 28
	add_child(layer)
	_tut_layer = layer          # qa_dismiss() bunun üzerinden kapatır
	var tut := OkeyTutorial.new()
	layer.add_child(tut)
	tut.setup("#FFD166", _font)
	tut.finished.connect(func() -> void:
		_paused = false
		layer.queue_free()
		var sb2 = get_node_or_null("/root/SaveBus")
		if sb2:
			sb2.call("set_value", "okey_tutorial_done", true)
			sb2.call("save_state"))

## İstatistik ekranını aç.
func _show_stats() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 33   # duraklatma (30) üstü — bkz. show_scoreboard notu
	add_child(layer)
	var sv := OkeyStatsView.new()
	layer.add_child(sv)
	sv.setup(OkeyStats.get_all(), "#FFD166", _font)
	sv.closed.connect(func() -> void: layer.queue_free())

func _close_pause() -> void:
	_paused = false
	if _pause_layer:
		_pause_layer.queue_free()
		_pause_layer = null

func _sb_get(k: String, d):
	var sb = get_node_or_null("/root/SaveBus")
	return sb.call("get_value", k, d) if sb else d

func _update_status() -> void:
	if _status == null or game == null:
		return
	if game.phase == OkeyGame.Phase.FINISHED:
		# ── HAM TÜRKÇE, OYUNUN EN ÇOK OKUNAN YAZISINDA ───────────────────
		# Kalıplar tr()'den geçiyordu ama İÇLERİNE konan parçalar geçmiyordu:
		# "berabere" ve "Bot %d" ham Türkçe basılıyordu. Masanın durum şeridi
		# her turda okunur; yabancı dilde oynayan oyuncu buradan Türkçe görür.
		_status.text = tr("EL BİTTİ — kazanan: %s") % (tr("SEN") if game.winner == seat
			else (tr("berabere") if game.winner < 0 else tr("Bot %d") % game.winner))
		return
	var kim := tr("SENİN SIRAN") if game.turn == seat else tr("Bot %d oynuyor") % game.turn
	var ne := tr("taş çek") if game.phase == OkeyGame.Phase.DRAW else tr("taş at")
	_status.text = tr("%s — %s   ·   yığın %d") % [kim, ne, game.stock.size()]

## İnsan: eldeki taşa dokundu → atış aşamasındaysa at.
func _on_tile(index: int) -> void:
	if _busy or game.turn != seat or game.phase != OkeyGame.Phase.DISCARD:
		return
	var thrown: OkeyTile = game.hands[seat][index]
	var from_p: Vector2 = _table.rack_slot_pos(index)
	if game.discard(seat, index):
		_audio.play("place", -3.0)      # taş ıstakaya/masaya çarpar
		_table.clear_selection()
		_after_move()
		# ATIŞ ANİMASYONU: taş ıstakadan atış yığınına uçar
		_table.fly(thrown, from_p, _table.discard_pos(seat))
		# ── DOKUNSAL ONAY ───────────────────────────────────────────────────
		# Ölçüldü (`tools/qa/his.py`): taş atma oyuncunun en sık yaptığı eylem
		# ve tepki bütçesi en düşük olanlardan biriydi. Okey masasında taşın
		# tahtaya "tık" diye oturması fiziksel bir histir; telefonda o hissin
		# tek karşılığı titreşimdir.
		#
		# ── GEÇİTTEN GEÇER, DOĞRUDAN TİTRETMEZ ────────────────────────────
		#
		# ⚠ TUZAK — ANAHTAR `titresim` DEĞİL `haptic_on`: burada okunan
		# anahtar `titresim`di ve DEPODA HİÇBİR YER ONU YAZMIYORDU
		# (`tools/qa/olu_anahtar.py` ölçtü: 1 okuma, 0 yazma). Varsayılan
		# `true` olduğu için titreşim hep açıktı ve oyuncunun kapatma yolu
		# YOKTU. Ad `haptic_on` seçildi çünkü bibo-dash'in `game_shell.gd`i
		# bu adı zaten kullanıyor; beşinci bir ad uydurmak aynı ayarı iki
		# kere yazmak demekti. Yazan yer: `menu_view.gd` TİTREŞİM satırı.
		#
		# AMA ANAHTARI DOĞRU OKUMAK YETMİYOR. Elle yazılan her denetim
		# ZAMANLA AYRIŞIR: `hareket.gd`nin künyesi depoda 26 canlı
		# `Input.vibrate_handheld` çağrısından yalnız 9'unun ayara saygılı
		# olduğunu ölçtü — üç ayrı kusur sınıfı (denetimsiz · ölü anahtar ·
		# yanlış kanal). Bu satır o 9'dan biriydi, yani BUGÜN doğruydu;
		# sorun doğruluğun KOPYALANMASININ garanti olmaması.
		#
		# `Hareket.dokun()` o geçit: ayarı da (`haptic_on`), platformu da
		# (`OS.has_feature("mobile")`) TEK yerde denetler. İkincisi burada
		# EKSİKTİ — masaüstünde `vibrate_handheld` zararsız bir boş çağrı,
		# yani görünür bir kusur değildi, ama geçidin iki kapısı var ve
		# birini elle tekrar yazmak diğerini de elle tekrar yazmak demek.
		#
		# "hafif" = `hareket.tres::haptik_hafif` = 10 ms — bu satırın
		# ELLE yazdığı değerin aynısı. Yani his DEĞİŞMİYOR; değişen şey
		# 10'un bir ÖLÇEK kademesi olması. Kademe seçimi ölçülmüş:
		# taş atma oyuncunun en sık yaptığı eylem (`tools/qa/his.py`) ve
		# saatlerce oynanan bir masa oyununda uzun titreşim yorucu olur —
		# sıklık yüksek, genlik düşük. Ölçeğin en alt kademesi.
		Hareket.dokun("hafif")

## ISTAKA SIRALAMASI — oyuncunun kendi düzeni. Kurallara etkisi YOKTUR; yalnız
## oyuncunun perlerini gözüyle takip etmesi içindir. Bu yüzden sıra/aşama kontrolü
## yapılmaz: oyuncu bot oynarken bile taşlarını dizebilmelidir.
func _on_reorder(from_i: int, to_i: int) -> void:
	var h: Array = game.hands[seat]
	if from_i < 0 or from_i >= h.size() or to_i < 0 or to_i >= h.size():
		return
	_undo.append(h.duplicate())
	if _undo.size() > 20:
		_undo.pop_front()
	var t = h.pop_at(from_i)
	h.insert(to_i, t)
	_table.clear_selection()
	_table.refresh()
	OkeySave.store(game, bots.map(func(b): return (b as OkeyBot).level))

## 101 EYLEM DÜĞMELERİ.
##
## Bu düğmeler ÇİZİLİYDİ AMA BAĞLI DEĞİLDİ. Oyuncu SERİ AÇ'a basıyor, hiçbir şey
## olmuyordu — 101 fiilen oynanamıyordu. Her düğmenin gerçek bir kural karşılığı var:
##   seri_ac  : seçili taşlardan per kur, toplam ≥101 ise masaya aç
##   cift_ac  : seçili taşlardan ≥5 çift kur, masaya aç
##   isle     : seçili taşı masadaki uygun bir pere ekle (açılmış olmak şart)
##   geri_al  : son ıstaka düzenlemesini geri al
## ── KURAL YANITINI DUYUR VE HİSSETTİR ─────────────────────────────────────
##
## okey masasında oyuncunun her eylemi ya KABUL edilir ya REDDEDİLİR. İkisi de
## bir sesle ve bir durum satırıyla bildiriliyordu; `his.py` ölçtü: "eylem"
## olayı 2 kanal (ses · yazı) — ZAYIF. Telefonda sesi kapalı oynanan bir masa
## oyununda geri bildirim TEK kanala düşüyor ve oyuncu düğmeye bastığını bile
## anlamıyor.
##
## Titreşim üçüncü kanal. Kademe farkı KASITLI: kabul "orta", ret "hafif" —
## fark parmakta okunur ve oyuncu ekrana bakmadan hangisi olduğunu bilir.
## (Kademeler `hareket.tres`ten gelir; ham ms yazılmaz — bkz. `_on_tile`.)
func _kabul(ad: String, db: float) -> void:
	_audio.play(ad, db)
	Hareket.dokun("orta")

func _ret(mesaj: String) -> void:
	_audio.play("error", -4.0)
	Hareket.dokun("hafif")
	_flash(mesaj)

func _on_action(kind: String) -> void:
	# DİZ ve GERİ AL her iki varyantta çalışır; açma/işleme yalnız 101'de.
	if kind == "diz":
		_auto_arrange()
		return
	if kind == "geri_al":
		if not _undo.is_empty():
			game.hands[seat] = (_undo.pop_back() as Array).duplicate()
			_table.clear_selection()
			_table.refresh()
			_audio.play("click", -6.0)
		return
	# AÇMA/İŞLEME yalnız açılışı olan varyantlarda anlamlı. Eşikler VARYANTTAN
	# gelir: 30 · 51 · 101 · 151 — sabit 101 yazmak dört varyantı yanlış oynatır.
	if not game.acilis_var():
		return
	match kind:
		"seri_ac":
			var groups := _best_runs(game.hands[seat])
			# SONRADAN AÇMA: baraj bir kez geçildiyse aynı düğme yeni per serer.
			if bool(game.opened[seat]):
				if not game.sonradan_acma_var():
					return
				var serildi := false
				for g in groups:
					if game.lay_meld(seat, g):
						serildi = true
				if serildi:
					_kabul("place", -2.0)
					_after_move()
				else:
					_ret(tr("SERİLECEK TAM PER YOK"))
				return
			var baraj := game.acilis_baraji()
			var total := 0
			for g in groups:
				total += game.meld_value(g)
			if total < baraj:
				_ret(tr("AÇMAK İÇİN %d PUAN GEREK — elinde %d") % [baraj, total])
				return
			if game.open_melds(seat, groups):
				_kabul("place", -2.0)
				_after_move()
		"cift_ac":
			var cift_esik := game.cift_acilis()
			if cift_esik <= 0:
				_ret(tr("BU OYUNDA ÇİFTTEN AÇILMAZ"))
				return
			var pairs := _best_pairs(game.hands[seat])
			if pairs.size() < cift_esik:
				_ret(tr("ÇİFTTEN AÇMAK İÇİN %d ÇİFT GEREK — elinde %d")
					% [cift_esik, pairs.size()])
				return
			if game.open_pairs(seat, pairs):
				_kabul("place", -2.0)
				_after_move()
		"isle":
			var idx := _table.selected_index()
			if idx < 0:
				_flash(tr("ÖNCE İŞLENECEK TAŞI SEÇ"))
				return
			if _try_meld(idx):
				_kabul("place", -3.0)
				_after_move()
			else:
				_ret(tr("BU TAŞ MASADAKİ HİÇBİR PERE UYMUYOR"))
		"diz":
			_auto_arrange()
		"geri_al":
			if _undo.is_empty():
				return
			game.hands[seat] = (_undo.pop_back() as Array).duplicate()
			_table.clear_selection()
			_table.refresh()
			_audio.play("click", -6.0)

## TAŞLARI OTOMATİK DİZ.
##
## Gerçek okey uygulamalarında en çok kullanılan düğme budur. Sebebi: oyuncu her
## çektiği taştan sonra elini yeniden düzenler ve bunu elle yapmak 15 taşta
## yorucudur. Dizme kurallara ETKİ ETMEZ — yalnız görsel sıralamadır.
##
## Sıra: önce TAM PERLER (seri, sonra küme), sonra ikili adaylar, en son tek taşlar.
## Böylece oyuncu bakınca "neyim tam, neyim eksik" sorusunu bir bakışta görür.
func _auto_arrange() -> void:
	var hand: Array = (game.hands[seat] as Array).duplicate()
	_undo.append((game.hands[seat] as Array).duplicate())
	if _undo.size() > 20:
		_undo.pop_front()
	var out: Array = []
	# 1) tam perler
	var runs := _best_runs(hand)
	for g in runs:
		for t in g:
			out.append(t)
			hand.erase(t)
	# 2) ikili adaylar: aynı renk ardışık ya da aynı sayı farklı renk
	var i := 0
	while i < hand.size():
		var a := hand[i] as OkeyTile
		var mate := -1
		for j in range(i + 1, hand.size()):
			var b := hand[j] as OkeyTile
			if a.is_joker(game.joker_ref()) or b.is_joker(game.joker_ref()):
				continue
			var ardisik: bool = a.color == b.color and absi(a.number - b.number) == 1
			var ayni: bool = a.number == b.number and a.color != b.color
			if ardisik or ayni:
				mate = j
				break
		if mate >= 0:
			out.append(hand[i])
			out.append(hand[mate])
			hand.remove_at(mate)
			hand.remove_at(i)
		else:
			i += 1
	# 3) jokerler sona değil BAŞA yakın dursun — en değerli taş gözden kaçmamalı
	var jokers: Array = []
	var rest: Array = []
	for t in hand:
		if (t as OkeyTile).is_joker(game.joker_ref()):
			jokers.append(t)
		else:
			rest.append(t)
	rest.sort_custom(func(x, y):
		var xa := x as OkeyTile
		var ya := y as OkeyTile
		if xa.color != ya.color:
			return xa.color < ya.color
		return xa.number < ya.number)
	out.append_array(jokers)
	out.append_array(rest)
	game.hands[seat] = out
	_table.clear_selection()
	_table.refresh()
	_audio.play("pick", -8.0)
	OkeySave.store(game, bots.map(func(b): return (b as OkeyBot).level))

## Eldeki taşlardan en iyi seri/küme kümesini kur (açma için).
## Eldeki tam perler — BOTUN TOPLAYICISIYLA AYNI.
##
## Burada ayrı bir tarayıcı vardı ve iki kusuru birden taşıyordu:
##   1) yalnız ÜÇLÜ buluyordu (dörtlü/beşli dalı `continue` ile ölüydü), yani
##      10-11-12-13 serisini 10-11-12 diye alıp 13'ü boşta bırakıyordu
##   2) kural setini bilmiyordu, yani Dörtlü Okey'de geçersiz üçlü öneriyordu
## İki per toplayıcı tutmak, birinin kuralı unutması demektir. Tek kapı:
## botun `perleri_topla` yöntemi. Oyuncunun eli botunkiyle aynı mantıkla dizilir.
func _best_runs(hand: Array) -> Array:
	var b: OkeyBot = bots[seat] if seat < bots.size() and bots[seat] != null \
		else OkeyBot.new(OkeyBot.Level.UZMAN, 1)
	b.kural = game.meld_kural()
	return b.perleri_topla(hand, game.joker_ref())

## Eldeki birebir aynı taş çiftleri.
func _best_pairs(hand: Array) -> Array:
	var pool: Array = hand.duplicate()
	var out: Array = []
	var i := 0
	while i < pool.size():
		var a := pool[i] as OkeyTile
		var found := -1
		for j in range(i + 1, pool.size()):
			var b := pool[j] as OkeyTile
			if a.is_joker(game.joker_ref()) or b.is_joker(game.joker_ref()):
				continue
			if a.color == b.color and a.number == b.number:
				found = j
				break
		if found >= 0:
			out.append([pool[i], pool[found]])
			pool.remove_at(found)
			pool.remove_at(i)
		else:
			i += 1
	# artan jokerler tek kalan taşları çifte tamamlar
	for t in pool:
		if (t as OkeyTile).is_joker(game.joker_ref()):
			for u in pool:
				if u != t and not (u as OkeyTile).is_joker(game.joker_ref()):
					out.append([u, t])
					break
			break
	return out

## Seçili taşı masadaki uygun bir pere ekle.
func _try_meld(hand_index: int) -> bool:
	for owner in 4:
		var groups: Array = game.melds[owner]
		for gi in groups.size():
			if game.add_to_meld(seat, owner, gi, hand_index):
				return true
	return false

## Kısa bilgi şeridi — kural reddettiğinde SEBEBİNİ söyler.
## Sessizce reddetmek oyuncuya "oyun bozuk" dedirtir.
func _flash(msg: String) -> void:
	if _status:
		_status.text = msg
		get_tree().create_timer(2.2).timeout.connect(func() -> void: _update_status())

## İnsan: soldakinin attığını almak istiyor.
func _on_take_discard() -> void:
	if _busy or game.turn != seat or game.phase != OkeyGame.Phase.DRAW:
		return
	var taken: OkeyTile = game.left_discard(seat)
	var src: Vector2 = _table.discard_pos((seat + 3) % 4)
	if game.draw_discard(seat):
		_audio.play("pick", -5.0)
		# YERDEN ALMAK BİR KARARDIR, rutin bir çekiş değil: oyuncu yığından
		# kör çekmek yerine görünen taşı seçiyor. `his.py` bu olayı 2 kanalla
		# (ses · uçuş) ZAYIF ölçtü; titreşim kararı parmakta onaylar.
		# Kademe "orta": taş atmadan (hafif) ağır, el sonundan (ağır) hafif.
		Hareket.dokun("orta")
		_after_move()
		_table.fly(taken, src, _table.rack_end_pos())

func _process(delta: float) -> void:
	if game == null or game.phase == OkeyGame.Phase.FINISHED or _menu != null:
		return
	# DURAKLATMA ZAMANI DA DURDURUR: menüye bakarken süresi bitip otomatik hamle
	# yapılması, oyuncunun en haklı şikâyet edeceği davranış olurdu.
	if _paused:
		return
	# yalnız İNSANIN sırası sayılır; bot hamleleri zaten gecikmeli
	if game.turn != seat:
		_turn_left = TURN_SECONDS
		if _table:
			_table.turn_progress = 1.0
		return
	_turn_left = maxf(_turn_left - delta, 0.0)
	if _table:
		_table.turn_progress = _turn_left / TURN_SECONDS
		_table.refresh_timer()
	if _turn_left <= 0.0:
		_auto_play()

## Süre dolunca oyuncu adına en zararsız hamleyi yap.
func _auto_play() -> void:
	_turn_left = TURN_SECONDS
	if game.turn != seat:
		return
	if game.phase == OkeyGame.Phase.DRAW:
		if not game.draw_stock(seat):
			game.draw_discard(seat)
		_audio.play("pick", -6.0)
		_after_move()
		return
	var b: OkeyBot = bots[seat] if seat < bots.size() else OkeyBot.new(OkeyBot.Level.NORMAL, 1)
	var idx := b.choose_discard(game.hands[seat], game.indicator)
	if game.discard(seat, idx):
		_audio.play("place", -4.0)
		_flash(tr("SÜRE DOLDU — otomatik oynandı"))
		_after_move()

func _unhandled_input(e: InputEvent) -> void:
	# YIĞINDAN ÇEKME: masanın ortasına dokunmak. Ayrı bir düğme koymak yerine
	# gerçek masadaki gibi "yığına uzan" jesti.
	if _busy or game == null or game.turn != seat or game.phase != OkeyGame.Phase.DRAW:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var p: Vector2 = (e as InputEventMouseButton).position
		if p.distance_to(get_viewport_rect().size * 0.5) < 90.0:
			var sp: Vector2 = _table.stock_pos()
			if game.draw_stock(seat):
				_audio.play("pick", -5.0)
				var got: OkeyTile = game.hands[seat][-1]
				_after_move()
				_table.fly(got, sp, _table.rack_end_pos())

func _after_move() -> void:
	_turn_left = TURN_SECONDS       # her hamlede süre sıfırlanır
	_table.refresh()
	_update_status()
	OkeySave.store(game, bots.map(func(b): return (b as OkeyBot).level))
	if game.phase == OkeyGame.Phase.FINISHED:
		_on_hand_end()
		return
	_advance()

## Sıra bottaysa oynat.
func _advance() -> void:
	if game.phase == OkeyGame.Phase.FINISHED or game.turn == seat:
		_update_status()
		return
	_busy = true
	# TEMPO kişilikten: "Şimşek" 0,42 sn, "Ağır Abi" 1,20 sn. Her turda
	# çalışan tek kanal olduğu için kişiliğin en sürekli göstergesi.
	var _kt: float = BOT_DELAY
	if seat < bots.size() and bots[seat] != null:
		_kt = float((bots[seat].kisilik as Dictionary).get("tempo", BOT_DELAY))
	await get_tree().create_timer(clampf(_kt, 0.30, 1.40)).timeout
	var p: int = game.turn
	var bot: OkeyBot = bots[p]
	if game.phase == OkeyGame.Phase.DRAW:
		var t: OkeyTile = game.left_discard(p)
		if t != null and bot.want_discard(game.hands[p], t, game.indicator):
			game.draw_discard(p)
		elif not game.draw_stock(p):
			game.draw_discard(p)
	else:
		for b in bots:
			(b as OkeyBot).note_seen(game.left_discard(p))
		# 101: bot önce AÇILMAYI, sonra İŞLEMEYİ dener, en son taş atar.
		# Bu sıra önemli: açılmadan işlenemez, işlemeden atmak eli boşa harcar.
		if game.acilis_var():
			bot.hoard_high = not bool(game.opened[p])
			_bot_acilis(p, bot)
		var bi := bot.choose_discard(game.hands[p], game.indicator)
		var btile: OkeyTile = game.hands[p][bi]
		game.discard(p, bi)
		_audio.play("place", -7.0)       # bot hamlesi daha sessiz — insanınki öne çıksın
		_table.refresh()
		_table.fly(btile, _table.seat_pos(p), _table.discard_pos(p))
	_busy = false
	_table.refresh()
	_update_status()
	if game.phase == OkeyGame.Phase.FINISHED:
		_on_hand_end()
		return
	_advance()

## Botun masa hamleleri: açılma, sonradan serme ve işleme.
## Eşikler VARYANTTAN gelir; bu fonksiyon artık 101'e özel değildir.
func _bot_acilis(p: int, bot: OkeyBot) -> void:
	if not bool(game.opened[p]):
		var plan := bot.plan_open(game.hands[p], game.indicator,
			func(g): return game.meld_value(g),
			game.acilis_baraji(), game.cift_acilis())
		match String(plan.get("kind", "")):
			"seri":
				game.open_melds(p, plan["groups"])
			"cift":
				game.open_pairs(p, plan["groups"])
		return
	# SONRADAN AÇMA açıksa elindeki tam perleri masaya serer — masa oyununun
	# (Masa Okeyi, 500 Okey) asıl hamlesi budur, işlemeden önce gelir.
	if game.sonradan_acma_var():
		for g in bot.perleri_topla(game.hands[p], game.indicator):
			game.lay_meld(p, g)
		if game.phase == OkeyGame.Phase.FINISHED:
			return
	# açılmışsa işlemeyi dene (birden fazla taş işleyebilir)
	for _try in 4:
		var idx := bot.plan_meld(game.hands[p], game.indicator,
			func(i): return _bot_can_add(p, i))
		if idx < 0:
			break
		var placed := false
		for owner in 4:
			var groups: Array = game.melds[owner]
			for gi in groups.size():
				if game.add_to_meld(p, owner, gi, idx):
					placed = true
					break
			if placed:
				break
		if not placed:
			break

func _bot_can_add(p: int, hand_index: int) -> bool:
	if hand_index < 0 or hand_index >= (game.hands[p] as Array).size():
		return false
	var t: OkeyTile = game.hands[p][hand_index]
	for owner in 4:
		for g in game.melds[owner]:
			var test: Array = (g as Array).duplicate()
			test.append(t)
			if OkeyMeld.is_valid_meld(test, game.joker_ref(), game.meld_kural()):
				return true
	return false

## El sonunda çeteleye satır ekle ve tabloyu göster.
func _record_hand() -> void:
	var before: Array = _prev_scores.duplicate() if _prev_scores.size() == 4 else [0, 0, 0, 0]
	var row: Array = []
	for i in 4:
		row.append(int(game.scores[i]) - int(before[i]))
	_score_rows.append(row)
	_prev_scores = (game.scores as Array).duplicate()
	var sb = get_node_or_null("/root/SaveBus")
	if sb:
		sb.call("set_value", "okey_rows", _score_rows.duplicate())
		# ⚠ `okey_totals` YAZILMIYOR ARTIK — HİÇ OKUNMUYORDU.
		# Toplamlar zaten `game.scores` içinde ve `OkeySave` oyunun
		# KENDİSİNİ kaydediyor; ikinci bir kopya tutmak her el iki diske
		# yazma maliyeti ödeyip karşılığında hiçbir şey vermiyordu.
		# "Ölü veri, hiç veri olmamasından KÖTÜDÜR" — depo bu cümleyi
		# card-royale hub künyesinde de taşıyor.
		# `tools/qa/olu_anahtar.py` bu yönü (yazılan ama okunmayan) artık
		# dolaylı `call("set_value", …)` biçiminde de görüyor.
		sb.call("save_state")

var _prev_scores: Array = [0, 0, 0, 0]
var _paused := false
var _hand_start_ms := 0
var _pause_layer: CanvasLayer

## Çeteleyi aç.
## ÇETELE VE İSTATİSTİK DURAKLATMANIN ÜSTÜNE ÇIKAR.
## Duraklatma katmanı 30; çetele 25 ve istatistik 26 idi. İkisi de duraklatma
## menüsünden açılıyor (`pm.show_scores` / `pm.show_stats`, bkz. 292-293) ama
## ALTTA çiziliyorlardı: oyuncu düğmeye basıyor, ekranda hiçbir şey değişmiyor.
## Aynı kusuru bibo-market'in dükkânında da görmüştük — görünürlük doğru,
## ÇİZİM SIRASI yanlış.
func show_scoreboard() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 32
	add_child(layer)
	var sb2 := OkeyScoreBoard.new()
	layer.add_child(sb2)
	# Sütun başlıkları ham "Bot 1/2/3" idi. Artık masadaki levhalarla AYNI
	# kaynağı kullanır (botlar.json'daki gerçek ad); veri yoksa "Bot %d"ye düşer.
	var _bas: Array = [tr("SEN")]
	for _k in range(1, 4):
		var _ad := tr(String((_kisilik(_k) as Dictionary).get("ad", "")))
		_bas.append(_ad if _ad != "" else tr("Bot %d") % _k)
	sb2.setup(_score_rows, game.scores, _bas,
			  int(game.kural.get("eleme", 0)), "#FFD166", _font)
	sb2.closed.connect(func() -> void: layer.queue_free())

func _on_hand_end() -> void:
	_record_hand()
	# İSTATİSTİK: 101'de "en iyi puan" EN DÜŞÜK puandır — amaç puanı düşürmektir.
	var pair_win: bool = String(game.open_kind[seat]) == "cift" \
		and game.winner == seat
	OkeyStats.record_hand(game.winner == seat, int(game.scores[seat]), pair_win,
		float(Time.get_ticks_msec() - _hand_start_ms) / 1000.0)
	# EL SONU SESİ: kazanan sen misin? Perde yönü ölçüyle seçildi (yükselen=zafer).
	_audio.play("win" if game.winner == seat else "lose", 0.0, false)
	# ELİN SONU OYUNUN DUYGUSAL ZİRVESİ. `his.py` 2 kanal (ses · konfeti)
	# ölçtü. Kazanırken "ağır", kaybederken/beraberede "orta": aynı anın iki
	# farklı sonucu PARMAKTA da ayrışmalı, yoksa titreşim yalnız "bir şey
	# oldu" der, NE olduğunu söylemez.
	Hareket.dokun("agir" if game.winner == seat else "orta")
	# KUTLAMA — referans uygulamalarda el bitince ekran kutlar; bende hiçbir şey
	# olmuyordu. Kazanma anı oyunun duygusal zirvesi ve geri dönüş sebebidir.
	var burst := WinBurst.new()
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	layer.add_child(burst)
	if game.winner == seat:
		burst.start("OKEY!", tr("Eli sen kazandın"), "#FFD166", _font)
	elif game.winner < 0:
		burst.start(tr("BERABERE"), tr("Yığın bitti"), "#9FB8D8", _font)
	else:
		burst.start(tr("EL BİTTİ"), tr("Bot %d kazandı") % game.winner, "#C8D2E0", _font)
	var sb = get_node_or_null("/root/SaveBus")
	if sb:
		sb.call("set_value", "okey_hands", int(_sb_get("okey_hands", 0)) + 1)
		# ── ÖĞRENME KADEMESİ — KAZANILAN VARYANT KAYDEDİLİR ─────────────────
		#
		# ⚠ BU SATIR OLMADAN 16 KURAL SETİNİN 12'Sİ SONSUZA KADAR KİLİTLİYDİ.
		# `menu_view.gd:53` `okey_kazanilan`ı OKUYOR ve kademeyi ondan
		# hesaplıyor (`OkeyVaryant.acik_gruplar`), ama DEPODA HİÇBİR YER O
		# ANAHTARI YAZMIYORDU — `tools/qa/olu_anahtar.py` dolaylı çağrıları
		# görmeye başlayınca ölçüldü. Sonuç: liste hep boş, açık grup hep 0,
		# yani 4 grubun 4 varyantı dışındaki 12'si (%75) erişilemezdi.
		# `okey_masa` ile AYNI kusur sınıfı: okunan ama yazılmayan anahtar =
		# arkasındaki içerik yok.
		#
		# ÇEŞİT SAYILIR, SAYI DEĞİL (bkz. `variants.gd:acik_gruplar`): aynı
		# varyantı beş kez kazanmak kademe atlatmaz, bu yüzden liste KÜME gibi
		# tutulur — tekrar eklenmez.
		if game.winner == seat:
			var kz = _sb_get("okey_kazanilan", [])
			var liste: Array = (kz as Array).duplicate() if kz is Array else []
			var vid := String(game.kural.get("id", ""))
			if vid != "" and not liste.has(vid):
				liste.append(vid)
				sb.call("set_value", "okey_kazanilan", liste)
		sb.call("save_state")
		# ── GÜNLÜK SERİ + HAFTALIK MEYDAN OKUMA ─────────────────────────
		# El bitince işlenir. Okey'de "koşu" bir EL'dir; skor ise 101'in tersine
		# DÜŞÜK puandır, bu yüzden meydan okumaya PUAN değil KAZANILAN EL
		# sayısı verilir — yüksek puan burada başarısızlıktır.
		if seri != null:
			var sr: Dictionary = seri.isle(Time.get_date_string_from_system())
			if sr["degisti"]:
				sb.call("set_value", "seri", seri.sozluk())
				if sr["dondurma_kullanildi"]:
					_status.text = tr("SERİ KORUNDU: %d ★") % int(sr["seri"])
				elif sr["dondurma_kazanildi"]:
					_status.text = tr("DONDURMA KAZANDIN ★")
				elif int(sr["odul"]) > 0:
					_status.text = tr("%d GÜNLÜK SERİ! 🎉") % int(sr["odul"])
		if etkinlik != null:
			etkinlik.ekle("kosu", 1)
			var er: Dictionary = etkinlik.ekle("skor", 1 if game.winner == seat else 0)
			var odul: int = etkinlik.odul_al()
			sb.call("set_value", "etkinlik", etkinlik.sozluk())
			if odul > 0:
				_status.text = tr("HAFTALIK ÖDÜL: +%d") % odul
			elif er["yeni_tamam"]:
				_status.text = tr("HAFTANIN GÖREVİ TAMAM! ★")
	# EL SONUNDA ÇETELE AÇILIR — oyuncu ne olduğunu görmeden yeni el başlamamalı
	get_tree().create_timer(2.6).timeout.connect(func() -> void: show_scoreboard())
	# EL BİTİNCE KAYIT SİLİNİR — yarım el yoksa "devam et" göstermek yanıltıcı olur
	OkeySave.clear()


## KÜNYE VE GİZLİLİK EKRANI.
##
## ── NEDEN EKLENDİ ──────────────────────────────────────────────────────────
##
## Denetimde iki eksik birden çıktı ve ikisi de aynı ekranla kapanıyor:
##
## 1) GİZLİLİK — okey'de oyun içi gizlilik metni HİÇ YOKTU (dört bibo oyununda
##    ve card-royale'de var). KVKK md. 10 veri sorumlusunun KİMLİĞİNİ
##    bildirmeyi ister; "veri toplamıyoruz" demek bunu tek başına karşılamaz,
##    oyuncunun başvuracağı bir muhatap belli olmalı.
##
## 2) MOTOR LİSANSI — Godot MIT telif bildirimi okey ve night-hunt'ta hiçbir
##    yerde görünmüyordu. Paket içindeki `THIRD_PARTY_LICENSES.txt` lisans
##    şartını karşılıyor ama oyuncunun ulaşabileceği bir yerde olması hem
##    daha doğru hem mağaza incelemesi açısından daha güvenli.
func _show_legal() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 26                     # çetele/istatistik ile aynı düzey
	add_child(layer)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.04, 0.03, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(dim)

	var w := 720.0
	var h := 560.0
	var panel := Panel.new()
	panel.position = Vector2(640.0 - w * 0.5, 360.0 - h * 0.5)
	panel.size = Vector2(w, h)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.11, 0.09, 0.99)
	st.set_corner_radius_all(24)
	st.border_color = Color("#FFD166")
	st.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", st)
	layer.add_child(panel)

	var baslik := Label.new()
	baslik.text = tr("KÜNYE & GİZLİLİK")
	baslik.position = Vector2(0.0, 20.0)
	baslik.size = Vector2(w, 40.0)
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	baslik.add_theme_color_override("font_color", Color("#FFD166"))
	panel.add_child(baslik)

	var kaydir := ScrollContainer.new()
	kaydir.position = Vector2(40.0, 76.0)
	# Kaydırma alanı KAPAT düğmesinden yeterince önce bitmeli. İlk sürümde
	# `h - 160` idi ve metin düğmenin hemen üstünde satır ORTASINDAN kesilip
	# yarım harfler bırakıyordu (kareye bakılınca görüldü). 190 boşluk, kesimi
	# düğmeden uzaklaştırıp okunur bir kenar bırakıyor.
	kaydir.size = Vector2(w - 80.0, h - 190.0)
	panel.add_child(kaydir)

	var metin := Label.new()
	metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	metin.custom_minimum_size = Vector2(w - 100.0, 0.0)
	metin.add_theme_font_size_override("font_size", UiKit.PUNTO["micro"])
	metin.add_theme_color_override("font_color", Color("#E8F0E8"))
	# CC-BY gibi atıf isteyen bir varlık YOK (sesler Kenney CC0) — bu yüzden
	# burada "atıf" değil BİLGİLENDİRME veriliyor. Lisans adları ve bağlantıları
	# resmî biçimiyle, çevrilmeden bırakılır.
	metin.text = "\n".join([
		tr("— GİZLİLİK —"),
		tr("Bu oyun HİÇBİR kişisel veri toplamaz."),
		tr("İnternet bağlantısı kullanılmaz; analiz yoktur."),
		tr("Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider."),
		"",
		tr("Veri sorumlusu: Umut Amal · Türkiye"),
		"umutamalusa@gmail.com",
		"",
		tr("— MOTOR —"),
		"Godot Engine (MIT) · godotengine.org",
		"Copyright (c) 2014-present Godot Engine contributors.",
		"Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.",
		"",
		tr("— SES —"),
		tr("Kenney.nl — CC0 1.0 (atıf gerekmez)"),
		tr("Arayüz, jeton, çarpma ve ortam sesleri."),
		"",
		tr("— YAZI TİPİ —"),
		"SIL Open Font License",
		"",
		tr("Tam lisans metinleri uygulamayla birlikte gelir:"),
		"THIRD_PARTY_LICENSES.txt",
		"",
		tr("— OYUN —"),
		tr("© Umuty — kural motoru, botlar ve görseller özgün."),
	])
	kaydir.add_child(metin)

	var kapat := Button.new()
	kapat.text = tr("KAPAT")
	kapat.position = Vector2(w * 0.5 - 110.0, h - 74.0)
	kapat.custom_minimum_size = Vector2(220.0, 56.0)
	kapat.size = kapat.custom_minimum_size
	# ── BÜYÜME YUKARI ─────────────────────────────────────────────────────
	# `size` bir İSTEKTİR: `UiKit.apply_button` dudak + yazı dolgusuyla düğmeyi
	# 56'dan büyük çizer ve büyüme varsayılan olarak AŞAĞI olur. Panelin
	# dibine konan düğme bu yüzden sarı çerçevenin DIŞINA taşıyordu (kareye
	# bakılınca görüldü: 2026-11-11, docs/qa/baselines/okey-classic__main__kunye).
	# Aynı tuzağın künyesi `game_shell.gd::_overlay_button` ve
	# `_style_btn` içinde yazılı; bu düğmeye uygulanmamıştı.
	kapat.grow_vertical = Control.GROW_DIRECTION_BEGIN
	kapat.focus_mode = Control.FOCUS_NONE
	UiKit.apply_button(kapat, Color("#FFD166"), "primary", _font, 22)
	kapat.pressed.connect(func() -> void: layer.queue_free())
	panel.add_child(kapat)

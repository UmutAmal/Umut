class_name OkeyMenu
extends Control

## YÜZ PROJE AYARINDAN: `project.godot` → `gui/theme/custom_font`
## zaten `Bitter-SemiBold.ttf` veriyor ve bu dosyalar AYNI yüzü
## elle yeniden uyguluyordu (15 çağrı). Depoda 85 böyle çağrı vardı;
## night-hunt proje yüzünü tanımladığı için sayısı SIFIR — kanıt oydu.
## Kaldırma piksel-nötr olmalı; `visual.py --only okey` ile doğrulanır.
## ANA MENÜ — varyant, BOT BAŞINA zorluk, skinler, kayıttan devam.
##
## TASARIM KARARI — ZORLUK BOT BAŞINA: kullanıcı "zorluklar ayrı ayrı ayarlanabilecek"
## dedi. Tek bir "masa zorluğu" kaydırıcısı yapmak daha kolay olurdu ama istenen bu
## değil: oyuncu masaya bir acemi, bir normal, bir uzman oturtabilmeli. Üç ayrı
## seçici bu yüzden var.

signal start_game(cfg: Dictionary)
signal continue_game()

var _font: Font
## KATALOG İNDEKSİ (0 = Klasik, 1 = 101). Eski kayıtlarla uyumlu.
var _variant := OkeyGame.Variant.NORMAL
## EL KAZANILAN VARYANT id'LERİ — öğrenme kademesi bundan hesaplanır.
var _kazanilan: Array = []
var _levels := [OkeyBot.Level.NORMAL, OkeyBot.Level.NORMAL, OkeyBot.Level.NORMAL]
var _table_i := 0
var _tile_i := 0
## SEÇİLİ BOT KADROSU (`masalar.json` indeksi) — `okey_masa` anahtarı.
## ⚠ `_table_i` İLE AYNI ŞEY DEĞİL: `_table_i` masanın GÖRSEL temasını
## (`okey_table_skin`, 24 tema), bu ise masada OTURAN ÜÇ RAKİBİ seçer.
var _masa_i := 0
## TİTREŞİM — `haptic_on` anahtarı (bibo-dash `game_shell.gd` ile aynı ad).
var _titresim := true
var _masalar: Array = []
var _botlar: Array = []
var _kadro_okundu := false
## Seçici satırının boyu = dokunma tabanı. `UiKit` bundan küçük istenen her
## düğmeyi buna BÜYÜTÜP yukarı kaydırdığı için, satırı baştan bu boyda kurmak
## tek tutarlı yol (bkz. `_picker`).
const SAFE_AREA := preload("res://addons/umuty_engine/scripts/safe_area.gd")

## Çentik payı (sol, üst, sağ, alt — tuval birimi); yatayda sol/sağ 111, alt 35.8.
var _guvenli := Vector4.ZERO
const SATIR_BOY := 88.0

var _rows: Control
## AYAR SATIRLARININ KAYDIRMA PENCERESİ — yalnız içerik karta sığmayınca kurulur
## (bkz. `_build()` TAVANA TAKILAN İÇERİK). `qa_ekran("ayarlar")` bunun üzerinden
## listeyi sona iter; normal oyunda okunmaz.
var _kaydir: ScrollContainer = null

func setup(font: Font = null) -> void:
	_font = font
	size = get_viewport_rect().size
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_load_prefs()
	_build()

func _load_prefs() -> void:
	var sb = Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")
	if sb == null:
		return
	_variant = int(sb.call("get_value", "okey_variant", OkeyGame.Variant.NORMAL))
	var kz = sb.call("get_value", "okey_kazanilan", [])
	if kz is Array:
		_kazanilan = (kz as Array).duplicate()
	# KİLİTLİ VARYANT SEÇİLİ KALMASIN: kayıt eski bir kademede kaldıysa ya da
	# veri dosyası küçüldüyse oyuncu oynayamayacağı bir kural setiyle başlardı.
	if not OkeyVaryant.acik_mi(_variant, _kazanilan):
		_variant = 0
	var lv = sb.call("get_value", "okey_levels", [])
	if lv is Array and (lv as Array).size() == 3:
		_levels = (lv as Array).duplicate()
	_table_i = int(sb.call("get_value", "okey_table_i", 0))
	_tile_i = int(sb.call("get_value", "okey_tile_i", 0))
	_masa_i = int(sb.call("get_value", "okey_masa", 0))
	_titresim = bool(sb.call("get_value", "haptic_on", true))

func _save_prefs() -> void:
	var sb = Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")
	if sb == null:
		return
	sb.call("set_value", "okey_variant", _variant)
	sb.call("set_value", "okey_levels", _levels.duplicate())
	sb.call("set_value", "okey_table_i", _table_i)
	sb.call("set_value", "okey_tile_i", _tile_i)
	sb.call("set_value", "okey_table_skin", String(OkeySkins.TABLES[_table_i]["id"]))
	sb.call("set_value", "okey_tile_skin", String(OkeySkins.TILES[_tile_i]["id"]))
	# ── BU İKİ SATIR OLMADAN ARKASINDAKİ İÇERİK ULAŞILAMAZDI ───────────────
	# `main.gd:_kisilik()` kadroyu `okey_masa`dan, `main.gd` titreşimi
	# `haptic_on`dan OKUYOR; ikisini de hiçbir yer YAZMIYORDU
	# (`tools/qa/olu_anahtar.py` ölçtü). Okunan ama yazılmayan anahtar =
	# arkasındaki içerik yok sayılır: 8 kadronun 7'si, 24 botun 21'i
	# erişilemezdi ve titreşim kapatılamıyordu.
	sb.call("set_value", "okey_masa", _masa_i)
	sb.call("set_value", "haptic_on", _titresim)
	sb.call("save_state")

func _build() -> void:
	# KADRO VERİSİ `setup()`TA DEĞİL BURADA OKUNUYOR: testlerin bir kısmı
	# (`menu_birincil_gorunur.gd`) `setup()` çağırmadan doğrudan `_build()`
	# çağırıyor. Veri orada okunsaydı o testlerde kadro satırı HİÇ kurulmaz
	# ve satırın ölçülmediği fark edilmezdi. Bayrak, seçici her dokunuşta
	# `_build()` çağırdığı için dosyanın tekrar tekrar okunmasını önler.
	if not _kadro_okundu:
		_kadro_okundu = true
		_kadro_yukle()
	for c in get_children():
		c.queue_free()
	# ⚠ SERBEST BIRAKILAN DÜĞÜME TUTUNMA: aşağıdaki `queue_free()` bir önceki
	# kurulumun `ScrollContainer`ını da siliyor. Alan sıfırlanmazsa `qa_ekran`
	# ölü bir düğüme yazar — `is_instance_valid` ile yakalanır ama sessizce
	# hiçbir şey yapmaz, yani kare ayar satırlarını GÖSTERMEZ ve kapı yine
	# yeşil kalır (bu deponun "boş kare tuzağı").
	_kaydir = null
	var tbl: Dictionary = OkeySkins.TABLES[_table_i]
	# ARKA PLAN: düz renk yerine masanın kendi dokusu — menü ile masa aynı mekân
	# gibi okunsun. Kullanıcı ilk sürümü "çok basit" diye reddetti; sebebi buydu.
	var bg := MenuBackdrop.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.size = size
	bg.tone = String(tbl["rail"])
	bg.felt = String(tbl["felt"])
	bg.accent = String(tbl["accent"])
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var card := Panel.new()
	# ── ÇENTİK / ANA EKRAN ÇUBUĞU ──────────────────────────────────────────
	# Kart tüm EKRANA göre ortalanıyordu. iPhone'da alttaki 35.8 tuval birimi
	# ana ekran çubuğunun altında kalıyor ve kartın en altındaki sabit şerit —
	# yani "YENİ OYUN", oyunun BİRİNCİL EYLEMİ — çubuğun altına giriyor.
	# iOS 27 / iPhone 18 Pro karesinde görüldü. Ortalama artık GÜVENLİ ALANA
	# göre; çentiksiz cihazda dördü de 0 ve davranış birebir aynı.
	_guvenli = SAFE_AREA.paylar(self)
	var kul_y: float = size.y - _guvenli.y - _guvenli.w
	var kul_x: float = size.x - _guvenli.x - _guvenli.z
	var w: float = minf(kul_x * 0.86, 720.0)
	var h: float = kul_y * 0.86
	card.position = Vector2(_guvenli.x + kul_x * 0.5 - w * 0.5,
		_guvenli.y + kul_y * 0.5 - h * 0.5)
	card.size = Vector2(w, h)
	card.custom_minimum_size = card.size
	var st := StyleBoxFlat.new()
	st.bg_color = Color(String(tbl["felt"])).darkened(0.42)
	st.set_corner_radius_all(28)
	st.border_color = Color(String(tbl["accent"]))
	st.set_border_width_all(2)
	st.shadow_color = Color(0, 0, 0, 0.55)
	st.shadow_size = 26
	st.shadow_offset = Vector2(0, 8)
	card.add_theme_stylebox_override("panel", st)
	add_child(card)

	var y := 26.0
	_title(card, "OKEY", 52, Color(String(tbl["accent"])), y)
	y += 78.0

	# ── VARYANT — KAP İLKESİ ─────────────────────────────────────────────────
	#
	# Katalogda 16 kural seti var; seçicide AYNI ANDA HEPSİ DURMAZ. Dört öğrenme
	# kademesi vardır ve her kademe bir öncekinden iki FARKLI varyantta el
	# kazanınca açılır. On altı kural setini ilk ekranda yan yana dizmek içerik
	# değil gürültüdür: oyuncu "101 Okey" ile "Çift 101 Okey" arasındaki farkı
	# ancak ikisini de oynayacak kadar kural bildiğinde görebilir.
	var acik: Array = OkeyVaryant.acik_varyantlar(_kazanilan)
	var v_adlar: Array = []
	var v_index: Array = []
	for v in acik:
		v_adlar.append(tr(String((v as Dictionary).get("ad", ""))))
		v_index.append(int((v as Dictionary).get("index", 0)))
	var secili: int = maxi(v_index.find(_variant), 0)
	var kural := OkeyVaryant.kural(_variant)
	var grup_ad := ""
	for gr in OkeyVaryant.gruplar():
		if int((gr as Dictionary).get("no", -1)) == int(kural.get("grup", 0)):
			grup_ad = String((gr as Dictionary).get("ad", ""))
	y = _picker(card, y, tr("OYUN"), v_adlar, secili,
		func(i: int) -> void:
			_variant = int(v_index[i])
			_save_prefs()
			_build())
	# ÖZET + KADEME: hangi kural seti, hangi kademede. Seçici tek satır ad
	# gösteriyor; oyuncu "Renk Okeyi"nin ne demek olduğunu adından bilemez.
	# ── ÇEVİRİ HATTINDAN GEÇMELİ ──────────────────────────────────────────
	# İlk sürüm özeti HAM basıyordu ve `tools/qa/i18n.py` bunu dört dilde
	# birden sızıntı olarak yakaladı: İngilizce arayüzde "14 taş · seri ve
	# küme..." yazıyordu. Sözlüğe çeviri eklemek tek başına yetmez; dizgi
	# `tr()`'den GEÇMEZSE sözlük hiç okunmaz.
	var _oh: float = _alt_yazi(card,
		"%s  ·  %s" % [tr(grup_ad), tr(String(kural.get("ozet", "")))],
		y - 12.0, Color(String(tbl["accent"])))
	y += _oh - 10.0
	# KİLİT SEBEBİ YAZILIR. Sessizce eksik göstermek "oyun bozuk" dedirtir;
	# oyuncu kaç kural setinin kaldığını ve nasıl açılacağını görmeli.
	var kilitli: int = OkeyVaryant.sayi() - acik.size()
	if kilitli > 0:
		var sonraki := ""
		for v2 in OkeyVaryant.hepsi():
			if not OkeyVaryant.acik_mi(int((v2 as Dictionary).get("index", 0)), _kazanilan):
				sonraki = OkeyVaryant.kilit_metni(int((v2 as Dictionary).get("index", 0)))
				break
		var _kh: float = _alt_yazi(card,
			tr("🔒 %d kural seti kilitli — %s") % [kilitli, sonraki],
			y - 12.0, Color(1, 1, 1, 0.55))
		y += _kh - 10.0
	# KURALLAR: 16 kural setinin metni oyun içinde OKUNABİLİR olmalı. Menüde
	# yalnız ad göstermek "içerik var ama ulaşılamıyor" durumudur.
	# GENİŞLİK SABİT VARSAYILAMAZ. Düğmeye 150 px veriliyordu ama Godot metin
	# sığmazsa düğmeyi BÜYÜTÜR: Türkçe "KURALLAR" 196 px çiziliyor ve sağ kenar
	# 726 > kart 720 oluyordu — düğme kartın dışına taşıyordu (ölçüldü:
	# tests/menu_tasma.gd). Metin dile göre değiştiği için tek doğru yol
	# genişliği ÖLÇÜP sağa hizalamak.
	# Yazı tipiyle elle ölçmek YETMEZ: düğmenin gerçek en küçük genişliği metnin
	# yanı sıra BİÇEM DOLGULARINI da içeriyor (elle ölçüm 150 dedi, çizilen 196).
	# Yetkili değer Godot'un kendi hesabı; düğme eklendikten sonra sorulur.
	# BİÇEM SATIRLARLA AYNI DİLDE OLMALI. "ghost" koyu dolu bir gövde çiziyor;
	# yeni satır haplarının yanında yabancı duruyordu — geniş boş bir bantta
	# tek başına duran koyu bir kutu. Aynı çerçeveli-saydam dile çekildi.
	var _kb := _cizgi_dugme(card, tr("KURALLAR"),
		func() -> void: _kural_goster(_variant))
	var _kgen: float = maxf(150.0, _kb.get_combined_minimum_size().x)
	# YÜKSEKLİK DE ÖLÇÜLÜR. 46 isteniyor ama `UiKit` dokunma tabanına (88)
	# büyütüyor VE büyüme kadar yukarı kaydırıyor; `y += 52` bu düğmeye yer
	# açmaya yetmiyordu. Cihazda önce kilit satırının, düzeltildikten sonra
	# BOT 1 satırının üstüne biniyordu. Yer açma miktarı düğmenin GERÇEK
	# boyundan gelmeli.
	var _kboy: float = maxf(46.0, _kb.get_combined_minimum_size().y)
	_kb.position = Vector2(card.size.x - _kgen - 40.0, y - 10.0)
	y += _kboy + 6.0

	# ── BOT BAŞINA ZORLUK ────────────────────────────────────────────────────
	for b in 3:
		var bi := b
		# Etiket de zorluk ADLARI da ham Türkçeydi: yabancı dilde oynayan
		# oyuncu menüde "BOT 1 · Acemi/Kolay/Normal/Zor/Uzman" görüyordu.
		var seviye_adlari: Array = []
		for sa in OkeyBot.LEVEL_NAMES:
			seviye_adlari.append(tr(String(sa)))
		y = _picker(card, y, tr("BOT %d") % (b + 1), seviye_adlari, int(_levels[b]),
			func(i: int) -> void:
				_levels[bi] = i
				_save_prefs()
				_build())

	# ── BOT KADROSU — MASADA KİM OTURUYOR ────────────────────────────────────
	#
	# ÖLÇÜLDÜ (`tools/qa/olu_anahtar.py`): `main.gd:_kisilik()` kadroyu
	# `okey_masa` anahtarından OKUYOR, hiçbir yer YAZMIYORDU. Yani
	# `data/content/masalar.json` içindeki 8 kadronun 7'si ve 24 botun 21'i
	# oyuncuya HİÇ ulaşmıyordu; oyuncu hep `_masalar[0]` ("Kahvehane") ile,
	# aynı üç yüzle oynuyordu. Dosya duruyor, test geçiyor, içerik yok —
	# "sessiz yol kusurları"nın içerik katmanındaki hâli.
	#
	# ⚠ MASA TEMASI DEĞİL: aşağıdaki MASA satırı `okey_table_skin` (24 görsel
	# tema), TAŞ satırı `okey_tile_skin` (8 taş takımı) yazar. KADRO bunlardan
	# AYRI bir karardır — masanın görünüşü değil, masada OTURANLAR. İkisini
	# tek satıra bağlamak, tema seçince rakiplerin değişmesi demekti.
	#
	# ALTINA ÜÇ RAKİBİN ADI YAZILIR: kadro adı ("Gece Masası") kimin oturduğunu
	# söylemez. Kişilik öğrenilecek bir rakibi seçmek, ancak kimi seçtiğini
	# görüyorsan bir seçimdir (bkz. `main.gd` BOT KADROSU bölümü).
	if not _masalar.is_empty():
		_masa_i = clampi(_masa_i, 0, _masalar.size() - 1)
		var k_adlar: Array = []
		for m in _masalar:
			k_adlar.append(tr(String((m as Dictionary).get("ad", ""))))
		y = _picker(card, y, tr("KADRO"), k_adlar, _masa_i,
			func(i: int) -> void:
				_masa_i = i
				_save_prefs()
				_build())
		var ozet := _kadro_ozeti(_masa_i)
		if ozet != "":
			var _kah: float = _alt_yazi(card, ozet, y - 12.0, Color(1, 1, 1, 0.62))
			y += _kah - 10.0

	# ── SKİNLER ──────────────────────────────────────────────────────────────
	var hands := 0
	var sb = Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")
	if sb:
		hands = int(sb.call("get_value", "okey_hands", 0))
	var t_names: Array = []
	for t in OkeySkins.TABLES:
		var kilit: bool = int(t["unlock"]) > hands
		t_names.append(("🔒 " if kilit else "") + tr(String(t["ad"])))
	y = _picker(card, y, tr("MASA"), t_names, _table_i,
		func(i: int) -> void:
			if int(OkeySkins.TABLES[i]["unlock"]) <= hands:
				_table_i = i
				_save_prefs()
				_build())
	# ── DİL SEÇİCİ ──────────────────────────────────────────────────────────
	#
	# NEDEN EKLENDİ: oyun beş dile çevrildi ama seçici YOKTU — `Loc` yalnız
	# açılışta cihazın dilini alıyordu. Cihazı Türkçe olan oyuncu oyunu başka
	# dilde göremiyor, tersi de geçerli. Çeviri var ama ulaşılamıyorsa yok
	# sayılır.
	#
	# SEÇİM SONRASI MENÜ YENİDEN KURULUR (`_build()`): Godot düz `Label.text`
	# anahtarlarını dil değişince kendisi çevirir, AMA `%` ile biçimlenmiş
	# metinler (günlük bonus satırı gibi) atama anında sabitlenir ve
	# kendiliğinden güncellenmez. Yeniden kurmak ikisini de doğru yapar.
	var loc := get_node_or_null("/root/Loc")
	if loc:
		var kodlar: Array = loc.get("LOCALES")
		var adlar: Array = []
		for k in kodlar:
			adlar.append(String(loc.get("LOCALE_NAMES")[k]))
		var simdiki: int = kodlar.find(String(loc.get("locale")))
		y = _picker(card, y, tr("DİL"), adlar, maxi(0, simdiki),
			func(i: int) -> void:
				loc.call("set_locale", String(kodlar[i]))
				_build())

	var s_names: Array = []
	for t in OkeySkins.TILES:
		var kilit2: bool = int(t["unlock"]) > hands
		s_names.append(("🔒 " if kilit2 else "") + tr(String(t["ad"])))
	y = _picker(card, y, tr("TAŞ"), s_names, _tile_i,
		func(i: int) -> void:
			if int(OkeySkins.TILES[i]["unlock"]) <= hands:
				_tile_i = i
				_save_prefs()
				_build())

	# ── TİTREŞİM ─────────────────────────────────────────────────────────────
	#
	# OKEY'DE TİTREŞİM AYARI HİÇ YOKTU. `main.gd` taş atılınca 10 ms titretiyor
	# ve anahtarı okuyor, ama anahtarı yazan yer olmadığı için oyuncunun bunu
	# kapatma yolu da yoktu. Masa oyunu saatlerce oynanır: kapatılamayan bir
	# titreşim pili ve sabrı tüketir, üstelik sessizdir — hiçbir test görmez.
	#
	# Anahtar `haptic_on`; bibo-dash `game_shell.gd`de kurulu ortak ad. Okey
	# `GameShell` kullanmıyor, bu yüzden satır elle kuruluyor ama ANAHTAR AYNI
	# kalıyor: aynı ayarın oyun başına ayrı adı olması, taşınan her kodun
	# sessizce yeniden kırılması demek.
	y = _picker(card, y, tr("TİTREŞİM"), [tr("AÇIK"), tr("KAPALI")],
		0 if _titresim else 1,
		func(i: int) -> void:
			_titresim = (i == 0)
			_save_prefs()
			_build())

	# ── VERİLERİ SIFIRLA — İKİ DOKUNUŞ ONAYI ────────────────────────────────
	#
	# `docs/PRIVACY_POLICY.md` oyuncuya yerel kaydını oyun içinden
	# silebileceğini söylüyor. 2026-11-08'de ölçüldü: okey'de böyle bir düğme
	# YOKTU — dört bibo oyununda (`SHELL_RESET`), card-royale'de ve aynı gün
	# aurora ile night-hunt'ta vardı, yalnız burada eksikti. Tutulmayan söz,
	# hiç verilmemiş sözden tehlikelidir: KVKK/GDPR'nin istediği silme
	# mekanizmasını çalışmayan bir vaat karşılamaz.
	#
	# İKİ ADIM ŞART: geri alınamaz ve `confirm()` yok. İlk dokunuş düğmeyi
	# UYARIYA çevirir, ikincisi siler. Masa oyununda biriken istatistik ve
	# skin kilidi saatlerin karşılığıdır; tek dokunuşla silinmemeli.
	# ⚠ DÜĞME DİZİDE TUTULUR — YEREL DEĞİŞKENDE TUTULAMAZ.
	# GDScript lambda'sı yerel değişkeni OLUŞTURULMA ANINDA değere göre
	# yakalar. Lambda `_cizgi_dugme` çağrısının İÇİNDE yazıldığı için `_silb`
	# o an `null`du ve lambda `null` yakalıyordu: `if _silb` hiç tutmuyor,
	# UYARI METNİ HİÇ GÖRÜNMÜYORDU — yani iki dokunuş onayının ilk adımı
	# oyuncuya görünmüyor, ikinci dokunuş uyarısız siliyordu. Ölçüldü
	# (2026-11-20, başsız sonda). Diziler REFERANSLA taşınır; `hazir[1]`
	# lambda kurulduktan sonra atanır ve içeriden görünür.
	var _sil_hazir := [false, null]
	_sil_hazir[1] = _cizgi_dugme(card, tr("VERİLERİ SIFIRLA"), func() -> void:
		if not _sil_hazir[0]:
			_sil_hazir[0] = true
			if _sil_hazir[1] != null:
				_sil_hazir[1].text = tr("EMİN MİSİN? DOKUN")
			return
		var _sb := get_node_or_null("/root/SaveBus")
		if _sb and _sb.has_method("wipe"):
			_sb.call("wipe")
		# Kayıt gidince menü varsayılanlarla kurulmalı; ekranda eski
		# istatistiğin durması "silinmedi" izlenimi verir.
		get_tree().reload_current_scene())
	# RENK EKLENMEDİ: ayırt edicilik METİNDEN geliyor (iki dokunuş onayı
	# zaten uyarı metnini gösteriyor). Yeni bir ton eklemek kabuk palet
	# kümesini büyütürdü; `_cizgi_dugme` zaten sönük bir çerçeve çiziyor
	# ve bu satır menünün geri kalanıyla aynı dilde kalıyor.
	# ⚠ YUKARI KAYMA TUZAĞI (bu dosyanın KURALLAR künyesinde yazılı):
	# `_cizgi_dugme` 63 px istiyor, `UiKit` dokunma tabanına (88) BÜYÜTÜYOR
	# ve büyüme kadar YUKARI kaydırıyor. İlk yazımda düğme 25 px yukarı
	# kayıp TİTREŞİM satırının üstüne bindi (görsel regresyon 0,0842 ile
	# yakalandı). Çözüm düğmeyi baştan taban boyunda istemek: büyüme yok,
	# kayma yok.
	(_sil_hazir[1] as Button).custom_minimum_size = Vector2(300.0, SATIR_BOY)
	var _silb_d := _sil_hazir[1] as Button
	var _silboy: float = maxf(SATIR_BOY, _silb_d.get_combined_minimum_size().y)
	_silb_d.position = Vector2(40.0, y)
	y += _silboy + 12.0

	# ── GÜNLÜK BONUS ─────────────────────────────────────────────────────────
	# Menüde gösterilir çünkü oyuncunun ilk gördüğü ekran burasıdır. Ödül "el
	# kredisi": oyunda para ekonomisi yok, oyuncuyu geri getiren şey skin
	# kilitlerinin hızlanması.
	var daily := OkeyStats.daily_check()
	if bool(daily.get("claimed", false)):
		var db := Label.new()
		db.text = tr("🎁 GÜNLÜK BONUS  ·  %d gün üst üste  ·  +%d el") \
			% [int(daily["streak"]), int(daily["bonus"])]
		db.size = Vector2(card.size.x, 30.0)
		db.position = Vector2(0.0, y)
		db.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		db.add_theme_font_size_override("font_size", UiKit.PUNTO["micro"])
		db.add_theme_color_override("font_color", Color("#7DE8A0"))
		card.add_child(db)
		y += 34.0

	# ── DÜĞMELER ─────────────────────────────────────────────────────────────
	y += 8.0
	var _birincil: Array[Control] = []
	if OkeySave.has_save():
		# KAYITTAN DEVAM yalnız kayıt VARSA görünür — boş düğme sunmak yanıltıcıdır
		_birincil.append(_button(card, tr("KALDIĞIN YERDEN DEVAM"),
			Vector2(40.0, y), Vector2(w - 80.0, 74.0),
			Color(String(tbl["accent"])), "primary", func() -> void: continue_game.emit()))
		y += 88.0
	_birincil.append(_button(card, tr("YENİ OYUN"), Vector2(40.0, y), Vector2(w - 80.0, 74.0),
		Color(String(tbl["accent"])), "primary" if not OkeySave.has_save() else "secondary",
		func() -> void:
			_save_prefs()
			start_game.emit({"variant": _variant, "levels": _levels.duplicate()})))
	y += 74.0

	# ── KART YÜKSEKLİĞİ İÇERİĞE GÖRE ─────────────────────────────────────────
	#
	# Kart yukarıda `size.y * 0.86` ile SABİT kuruluyordu. Dil seçici satırı
	# eklenince içerik bir satır uzadı ve "YENİ OYUN" düğmesi kartın alt
	# kenarından TAŞTI (kareye bakılınca görüldü — düğme panel çerçevesinin
	# dışına çıkmıştı).
	#
	# Sabit yükseklik, satır sayısı değiştiği anda kırılan bir varsayımdır:
	# kayıt varsa "KALDIĞIN YERDEN DEVAM" da ekleniyor, günlük bonus satırı
	# bazen çıkıyor. İçeriğe göre ölçmek bu üç durumu da kendiliğinden doğru
	# yapar. Ekrandan taşmaması için üst sınır da konuyor.
	var gereken: float = y + 28.0
	card.size.y = minf(gereken, kul_y * 0.96)
	card.custom_minimum_size = card.size
	card.position.y = _guvenli.y + kul_y * 0.5 - card.size.y * 0.5

	# ── TAVANA TAKILAN İÇERİK KAYDIRILIR ───────────────────────────────────
	#
	# Üstteki hesap kartı içeriğe göre büyütüyor AMA `size.y * 0.96` tavanı var.
	# İçerik tavanı aşınca kart büyüyemiyor ve taşan satırlar EKRANIN DIŞINA
	# çıkıyordu. ÖLÇÜLDÜ (1280×720 görüntü alanı):
	#
	#     kart yüksekliği = 691.2 (tavan)   ·   gereken = 790
	#     "YENİ OYUN" mutlak altı = 776.4   >   ekran 720   → 56 px DIŞARIDA
	#
	# Oyunun BİRİNCİL EYLEMİ kısmen dokunulamaz hâldeydi. Menü satır sayısı
	# duruma göre değişiyor (kayıt varsa "KALDIĞIN YERDEN DEVAM", bazen günlük
	# bonus satırı), yani tavanı aşmak istisna değil NORMAL bir durum.
	#
	# Satır aralığını sıkıştırmak seçenek DEĞİL: düğmeler dokunma hedefi
	# tabanında (88 px) ve daraltmak komşu satırların çakışması demek.
	# Doğru çözüm uzun listelerin standart çözümü: KAYDIRMA. İçerik sığıyorsa
	# kaydırma çubuğu hiç görünmez, davranış değişmez.
	if gereken > card.size.y + 0.5:
		# ── BİRİNCİL DÜĞMELER KAYDIRMANIN İÇİNE GİRMEZ ─────────────────────
		#
		# Kaydırma taşmayı çözdü ama YENİ bir kusur açtı: "YENİ OYUN" listenin
		# EN ALTINDA olduğu için kaydırma penceresinin ALTINDA kalıyordu.
		# Cihazda ölçüldü (2026-08-31, temiz kurulum, 2220×1080): oyunu ilk
		# açan oyuncu ekranda GAME/BOT/TABLE/LANGUAGE/TILES satırlarını ve
		# günlük bonusu görüyor; **oyunu başlatan düğmeyi görmüyor.** İnce
		# kaydırma çubuğu tek ipucu ve kolayca gözden kaçıyor.
		#
		# Uzun listelerin standart çözümü: liste kayar, BİRİNCİL EYLEM sabit
		# bir alt şeritte durur. Böylece "başlat" her zaman görünür ve
		# ayarlar istendiği kadar uzayabilir.
		# YÜKSEKLİKLER ÇAPADAN ÖNCE OKUNUR: `set_anchors_preset` çağrıldığı anda
		# `size` yeniden hesaplanır ve sonra okunan değer artık düğmenin boyu
		# değildir. (İlk yazımda böyleydi ve düğme 836 px'e gerildi.)
		var boylar: Array[float] = []
		var alt_pay := 0.0
		for b in _birincil:
			var bh: float = maxf(b.size.y, b.custom_minimum_size.y)
			if bh <= 0.0:
				bh = 74.0
			boylar.append(bh)
			alt_pay += bh + 14.0
		# ── İKİ AYRI SAYI: `alt_pay` İLE `serit_boy` ──────────────────────
		# `alt_pay` birincil düğmelerin `y` AKIŞINDA kapladığı yerdir; aşağıda
		# `gereken - alt_pay` ile kaydırma İÇERİĞİNDEN düşülür (artık şeritte
		# duruyorlar, içerikte değil). `serit_boy` ise şeridin EKRANDA kapladığı
		# yer: düğmelerin ALTINDA da 14 px boşluk bırakır.
		#
		# NEDEN AYRI (2026-11-09): tek sayı kullanıp `alt_pay`a 14 eklemek
		# düğmeyi doğru yere koydu ama kaydırma içeriğini de 14 px KISALTTI;
		# `tests/menu_dikey.gd` anında yakaladı: "en derin satır 1254.4 >
		# içerik 1243.4". Ekranda görünen kusur (düğme çerçeveden taşıyor)
		# ile akıştaki sayı FARKLI şeyler — biri yerleşim, öteki içerik boyu.
		#
		# Düzeltilen kusur: `alt_pay` her düğme için YALNIZ ÜSTÜNDEKİ 14 px'i
		# sayıyordu, sonuncunun alt kenarı kartın alt kenarına (offset 0)
		# oturuyordu. Kareye bakılınca görüldü
		# (docs/qa/baselines/okey-classic__main__ayarlar): kartın camgöbeği
		# çerçevesi "YENİ OYUN"un içinden geçiyor, düğmenin alt dudağı dışarıda
		# kalıyordu. Taşma denetimi göremez: düğme kartın İÇİNDE sayılıyor,
		# sorun 0 px'lik kenar payıydı.
		var serit_boy := alt_pay + 14.0
		var icerik := Control.new()
		# ── ÖLÇÜM BİR VARSAYIMI ÇÜRÜTTÜ ────────────────────────────────────
		# `gereken - alt_pay` ilk bakışta iki kere kısaltma gibi duruyor:
		# pencere zaten `offset_bottom = -alt_pay` ile kısalıyor. "Son satırlar
		# erişilmez" diye düşünüp `gereken + 16` yaptım ve ölçtüm
		# (`tests/menu_erisilebilir.gd`, 1280×520): kaydırma içindeki en alttaki
		# öğe 914 px'de bitiyor, eski formülün verdiği içerik boyu 940 px.
		# Yani erişilmezlik YOKTU — çıkarılan `alt_pay`, `y`ye dahil olan ama
		# artık `icerik`te DEĞİL alt şeritte duran birincil düğmelerin boyu.
		# Formül doğru; değiştirmek sona boşluk eklerdi. Eski hâline döndü.
		# ── GENİŞLİK: KART EKSİ KAYDIRMA ÇUBUĞU ───────────────────────────
		# ÖLÇÜLDÜ (2026-10-31, `tests/menu_tasma.gd`): en-az genişlik
		# `card.size.x` (720) verilince `ScrollContainer` dikey çubuğun
		# payını da EKLİYOR ve kap 728'e büyüyor — karttan 8 px taşma,
		# üç dilde birden.
		#
		# ⚠ SIFIR VERMEK ÇÖZÜM DEĞİL, DENENDİ VE KAREDE GÖRÜLDÜ: taşma
		# kapandı ama sarmalı etiketlerden biri genişliğini buradan aldığı
		# için HARF HARF sarmaya başladı — ayar satırlarının üstünde tek
		# karakterlik dikey bir sütun belirdi. Yani ölçüt (taşma) yeşile
		# döndü, ekran bozuldu. Aynı dersin ikinci kez tekrarı
		# (bkz. game_shell.gd `_sheet_fit` içindeki sıkıştırma notu).
		#
		# Doğrusu: kart genişliğinden ÇUBUĞUN GERÇEK payını düş. Çubuk
		# ancak kap ağaca girince var olur, bu yüzden değer aşağıda,
		# `card.add_child(kaydir)` sonrasında yazılır. Buradaki ilk değer
		# yalnız yüksekliği kurar.
		icerik.custom_minimum_size = Vector2(card.size.x, gereken - alt_pay)
		icerik.mouse_filter = Control.MOUSE_FILTER_PASS
		var kaydir := ScrollContainer.new()
		kaydir.set_anchors_preset(Control.PRESET_FULL_RECT)
		kaydir.offset_bottom = -serit_boy
		kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		for c in card.get_children():
			if c in _birincil:
				continue
			card.remove_child(c)
			icerik.add_child(c)
		kaydir.add_child(icerik)
		card.add_child(kaydir)
		card.move_child(kaydir, 0)          # şerit kaydırmanın ÜSTÜNDE kalsın
		# Çubuk artık var: içeriğin enini onun payı kadar daralt. Böylece
		# kap kartı taşırmaz ve sarmalı etiketler gerçek genişliği görür.
		var cubuk := kaydir.get_v_scroll_bar()
		var pay: float = cubuk.get_combined_minimum_size().x if cubuk != null else 0.0
		if pay <= 0.0:
			pay = 12.0                      # çubuk henüz ölçülmediyse güvenli varsayılan
		icerik.custom_minimum_size = Vector2(card.size.x - pay, gereken - alt_pay)
		_kaydir = kaydir                    # qa_ekran("ayarlar") bunu kullanır

		# ── KESİLEN SATIR "BOZUK" DEĞİL "DEVAMI VAR" DEMELİ ────────────────
		# Kaydırma penceresinin alt kenarı satırın ORTASINDAN geçiyor; cihaz
		# karesinde TAŞLAR satırı yarım harflerle kesiliyordu. Kesim doğal
		# (liste kayıyor) ama SERT bir kesim "çizim bozuldu" gibi okunuyor.
		# Listenin devam ettiğini söyleyen standart işaret: alt kenarda karta
		# doğru koyulaşan bir geçiş. Kaydırma çubuğu da ipucu ama 2 px ve
		# kolayca gözden kaçıyor; solma her bakışta görünür.
		var solma := TextureRect.new()
		solma.texture = _dikey_gecis(Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.55))
		solma.stretch_mode = TextureRect.STRETCH_SCALE
		solma.mouse_filter = Control.MOUSE_FILTER_IGNORE
		solma.set_anchors_preset(Control.PRESET_BOTTOM_WIDE, true)
		solma.offset_left = 2.0
		solma.offset_right = -2.0
		solma.offset_top = -serit_boy - 46.0
		solma.offset_bottom = -serit_boy
		card.add_child(solma)
		card.move_child(solma, 1)           # kaydırmanın üstünde, şeridin altında
		# Düğmeleri kartın ALT kenarına çapala: kart yüksekliği cihaza göre
		# değişiyor, mutlak y yazmak yeniden kayma demek olurdu.
		var yy := -serit_boy + 14.0
		for i in _birincil.size():
			var b: Control = _birincil[i]
			var bh: float = boylar[i]
			b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT, true)
			b.offset_left = 40.0
			b.offset_right = 40.0 + (w - 80.0)
			b.offset_top = yy
			b.offset_bottom = yy + bh
			yy += bh + 14.0

## QA: menüyü geç, oyunu başlat — "YENİ OYUN" düğmesinin yaptığının aynısı.
##
## NEDEN VAR: görsel regresyon referansı okey'de MENÜYÜ yakalıyordu. Bu oyun
## `GameShell` kullanmadığı için oradaki `qa_play()` kancası buraya ulaşmıyor.
## `tools/qa/shoot.gd` kancayı YÖNTEM VARLIĞINA göre arar, sınıf adına göre değil —
## bu yüzden aynı adı taşıyan bu yöntem yeterli. Normal oyunda çağrılmaz.
func qa_play() -> void:
	start_game.emit({"variant": _variant, "levels": _levels.duplicate()})


## QA: AYAR SATIRLARINI KADRAJA GETİR — `main.gd::qa_ekran("ayarlar")` çağırır.
##
## NEDEN GEREKLİ: okey'de "ayarlar ekranı" diye ayrı bir panel YOK; ayarlar ana
## menü kartının satırlarıdır (OYUN · BOT 1-3 · KADRO · MASA · DİL · TAŞ ·
## TİTREŞİM). Kart içeriğe göre büyüyor ama ekran tavanına takılınca liste
## KAYDIRMAYA giriyor ve ilk kare yalnız ÜST satırları gösteriyor. Yani
## `okey-classic__main.png` referansı KADRO ve TİTREŞİM satırlarını hiç
## görmüyor — tam olarak bu oturumda eklenen iki satır korumasız kalırdı.
##
## Listeyi sona itmek bu yüzden ölçümün kendisi: alt satırlar bozulsa kapı
## kırmızı yanmalı.
##
## ⚠ NEDEN KARE BEKLENİYOR: `ScrollContainer.scroll_vertical` ATANIRKEN
## kaydırma çubuğunun aralığına KIRPILIR ve o aralık YERLEŞİM geçtikten sonra
## belli olur. Aynı karede yazılsa değer 0'a kırpılır, kare üst satırları
## gösterir ve yakalama "✓" der — düzeltmeye çalıştığımız kusurun aynısı.
## `shoot.gd` bu çağrıyı 10. karede yapıyor ve 90. karede donduruyor; iki kare
## beklemek bütçenin içinde.
##
## Normal oyunda hiçbir yerden çağrılmaz.
func qa_ayarlar() -> void:
	if _kaydir == null or not is_instance_valid(_kaydir):
		return                       # içerik sığıyor: satırlar zaten kadrajda
	for _i2 in 2:
		await get_tree().process_frame
	if not is_instance_valid(_kaydir):
		return
	var cb := _kaydir.get_v_scroll_bar()
	if cb == null:
		return
	_kaydir.scroll_vertical = int(maxf(0.0, cb.max_value - cb.page))


## KADRO VERİSİ — `main.gd:_kadro_yukle()` ile AYNI iki dosya.
##
## NEDEN BURADA DA OKUNUYOR: menü `main.gd`ye bağlı değil (`OkeyMenu` tek
## başına kurulabiliyor, testler böyle kuruyor) ve kadronun ADLARI yalnız bu
## dosyalarda var. Veriyi `main.gd`den sinyalle istemek menüyü sahneye bağımlı
## kılardı; JSON okuması bir kere yapılıyor (bkz. `_kadro_okundu`).
##
## Dosya yoksa diziler BOŞ kalır ve kadro satırı HİÇ KURULMAZ — oyun durmaz,
## yalnız seçim sunulmaz. Sunulamayan bir seçeneği boş gösterip oyuncuyu
## tıklatmak, hiç göstermemekten kötüdür.
func _kadro_yukle() -> void:
	for ad in ["botlar", "masalar"]:
		var f := FileAccess.open("res://data/content/%s.json" % ad, FileAccess.READ)
		if f == null:
			continue
		var v = JSON.parse_string(f.get_as_text())
		f.close()
		if v is Dictionary:
			if ad == "botlar":
				_botlar = (v as Dictionary).get("botlar", [])
			else:
				_masalar = (v as Dictionary).get("masalar", [])


## Seçili kadronun üç rakibinin adı — ÇEVRİLMİŞ hâlde.
##
## ⚠ `tr()`DEN GEÇMELİ: bot adları `botlar.json`da Türkçe duruyor ve
## `loc.gd`de beş dile çevrili. Ham basılsaydı İngilizce arayüzde "Kartal"
## yazardı — `tools/qa/i18n.py` bunu sızıntı olarak yakalar (ölçülen tuzak:
## sözlüğe çeviri eklemek yetmez, dize `tr()`den geçmezse sözlük okunmaz).
func _kadro_ozeti(mi: int) -> String:
	if mi < 0 or mi >= _masalar.size():
		return ""
	var kadro: Array = (_masalar[mi] as Dictionary).get("kadro", [])
	var adlar := PackedStringArray()
	for kid in kadro:
		for b in _botlar:
			if String((b as Dictionary).get("id", "")) == String(kid):
				adlar.append(tr(String((b as Dictionary).get("ad", ""))))
				break
	return "  ·  ".join(adlar)


func _title(p: Control, txt: String, fs: int, col: Color, y: float) -> void:
	var l := Label.new()
	l.text = txt
	l.position = Vector2(0.0, y)
	l.size = Vector2(p.size.x, float(fs) + 8.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	p.add_child(l)

## Yatay seçici: ‹ etiket ›. Liste seçici yerine bunu kullanmanın sebebi tek
## dokunuşla değişmesi — mobilde açılır liste iki dokunuş ve bir kapatma demektir.
func _picker(p: Control, y: float, label: String, options: Array, current: int,
		on_pick: Callable) -> float:
	# ── NEDEN HAP ───────────────────────────────────────────────────────────
	# Önceki hâl: satırın iki ucunda 56×54 istenen iki "ghost" düğme. `UiKit`
	# dokunma tabanı 88 px olduğu için ikisi de 88×88'e BÜYÜYOR ve büyüme
	# kadar yukarı kayıyor. Satır aralığı 66 px'ti — yani her düğme bir
	# sonraki satırın düğmesiyle 22 px ÇAKIŞIYORDU. Cihaz karesinde altı
	# satır boyunca birbirine yapışmış koyu oval bir zincir görünüyor; düğme
	# gibi değil, çizim hatası gibi duruyor.
	#
	# Dokunma tabanını küçültmek çözüm değil (parmak ıskalar). Doğru çözüm
	# satırı hedefe göre kurmak: ‹ değer › üçlüsü TEK bir hapın içinde,
	# satır adımı da hapın boyundan geliyor. Böylece hem çakışma imkânsız
	# hem de dokunulabilir alan ne olduğu belli bir kap hâline geliyor.
	var l := Label.new()
	l.text = label
	l.position = Vector2(40.0, y + (SATIR_BOY - 26.0) * 0.5)
	l.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
	l.add_theme_color_override("font_color", Color(1, 1, 1, 0.62))
	p.add_child(l)

	var hap_x := 190.0
	var hap_en: float = p.size.x - hap_x - 40.0
	var hap := Panel.new()
	hap.position = Vector2(hap_x, y)
	hap.size = Vector2(hap_en, SATIR_BOY)
	hap.custom_minimum_size = hap.size
	hap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hst := StyleBoxFlat.new()
	hst.bg_color = Color(1, 1, 1, 0.05)
	hst.border_color = Color(1, 1, 1, 0.14)
	hst.set_border_width_all(1)
	hst.set_corner_radius_all(int(SATIR_BOY * 0.5))
	hap.add_theme_stylebox_override("panel", hst)
	p.add_child(hap)

	var val := Label.new()
	val.text = String(options[clampi(current, 0, options.size() - 1)])
	val.position = Vector2(hap_x + SATIR_BOY, y)
	val.size = Vector2(hap_en - SATIR_BOY * 2.0, SATIR_BOY)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	val.clip_text = true
	val.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	val.add_theme_color_override("font_color", Color("#FFFFFF"))
	p.add_child(val)

	var n: int = options.size()
	_ok_dugme(p, "\u2039", Vector2(hap_x, y),
		func() -> void: on_pick.call((current - 1 + n) % n))
	_ok_dugme(p, "\u203A", Vector2(hap_x + hap_en - SATIR_BOY, y),
		func() -> void: on_pick.call((current + 1) % n))
	return y + SATIR_BOY + 12.0

## Seçicinin altına küçük açıklama satırı.
## Dönüş: etiketin SARMA SONRASI gerçek yüksekliği. Çağıran `y`yi bununla
## ilerletir — sabit bir sayıyla değil.
##
## OLAY: burada `offset_bottom = y + 24` yazıyordu, yani kutu TEK SATIRLIK.
## Çağıran da `y`yi 14 px ilerletiyordu. Türkçe kilit satırı tek satıra sığdığı
## için sorun görünmüyordu; Almanca "12 Regelsätze gesperrt — Gewinne in der
## Gruppe GRUNDLAGEN eine Runde in 2 Varianten" İKİ SATIR oluyor ve `Label`
## kutusunun dışına taşarak çiziliyor (varsayılan olarak kırpılmaz). Cihaz
## karesinde ikinci satır KURALLAR düğmesinin altından geçiyordu.
##
## Yükseklik `get_combined_minimum_size()` ile SORULAMAZ: sarma genişliği
## yerleşim sırasında belli oluyor, biz ise kurarken ölçmek zorundayız.
## `Font.get_multiline_string_size()` tam olarak bunun için var — genişliği
## verirsin, sarılmış boyu döndürür.
func _alt_yazi(p: Control, txt: String, y: float, col: Color) -> float:
	var l := Label.new()
	l.text = txt
	# ── GENİŞLİK ÇAPAYLA VERİLİR, ELLE DEĞİL ───────────────────────────────
	# `position` + `size` atamak YETMİYOR: çapaları eşit olmayan bir Control'ün
	# boyutu `_ready()` sonrası EZİLİYOR (Godot bunu uyarı olarak da basıyor).
	# Sonuç: `autowrap` sınırı bilmediği için etiket TEK SATIR genişliğine
	# şişiyordu. ÖLÇÜLDÜ (tests/menu_tasma.gd): Almanca kilit satırı 718 px'e
	# çıkıp x=40'tan başlayınca sağ kenar 758 > kart 720 oluyordu.
	# Çapa verilince genişliği YERLEŞİM hesaplıyor ve sarma gerçekten sınır
	# içinde çalışıyor.
	l.anchor_left = 0.0
	l.anchor_right = 1.0
	l.offset_left = 40.0
	l.offset_right = -40.0
	var f0: Font = _font if _font else ThemeDB.fallback_font
	var boy: float = maxf(24.0, f0.get_multiline_string_size(
		txt, HORIZONTAL_ALIGNMENT_CENTER, p.size.x - 80.0, 15).y)
	l.offset_top = y
	l.offset_bottom = y + boy
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(l)
	return boy

## KURAL METNİ PANELİ — o varyantın tam kuralı satır satır.
##
## NEDEN AYRI EKRAN: kural metni 6-7 satır ve menüde yer yok. Kuralı yazıp
## oyuncuya göstermemek, varyantı "yeni bir tema" seviyesine düşürür — oyuncu
## neyin değiştiğini bilmeden oynarsa 16 kural seti tek oyun gibi hissedilir.
func _kural_goster(index: int) -> void:
	var k := OkeyVaryant.kural(index)
	var kat := CanvasLayer.new()
	kat.layer = 40
	add_child(kat)
	var kaplama := ColorRect.new()
	kaplama.color = Color(0, 0, 0, 0.72)
	kaplama.set_anchors_preset(Control.PRESET_FULL_RECT)
	kaplama.size = size
	kat.add_child(kaplama)
	var w: float = minf(size.x * 0.9, 700.0)
	var pnl := Panel.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#121722")
	st.set_corner_radius_all(22)
	st.border_color = Color("#FFD166")
	st.set_border_width_all(2)
	pnl.add_theme_stylebox_override("panel", st)
	kaplama.add_child(pnl)
	var y := 22.0
	var bas := Label.new()
	bas.text = tr(String(k.get("ad", "")))
	bas.position = Vector2(24.0, y)
	bas.size = Vector2(w - 48.0, 40.0)
	bas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bas.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	bas.add_theme_color_override("font_color", Color("#FFD166"))
	pnl.add_child(bas)
	y += 52.0
	for satir in (k.get("metin", []) as Array):
		var l := Label.new()
		l.text = "· " + tr(String(satir))
		l.position = Vector2(26.0, y)
		l.size = Vector2(w - 52.0, 0.0)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", UiKit.PUNTO["micro"])
		l.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
		pnl.add_child(l)
		# YÜKSEKLİK METİNDEN ÖLÇÜLÜR: sabit satır yüksekliği uzun kuralı keserdi
		# ve oyuncu kuralın yarısını görürdü.
		var h: float = maxf(l.get_minimum_size().y, 22.0)
		l.size.y = h
		y += h + 8.0
	y += 8.0
	var kapat := Button.new()
	kapat.text = tr("KAPAT")
	kapat.position = Vector2(w * 0.5 - 90.0, y)
	kapat.custom_minimum_size = Vector2(180.0, 54.0)
	kapat.size = kapat.custom_minimum_size
	kapat.focus_mode = Control.FOCUS_NONE
	UiKit.apply_button(kapat, Color("#FFD166"), "primary", _font, 22)
	kapat.pressed.connect(func() -> void: kat.queue_free())
	pnl.add_child(kapat)
	y += 74.0
	pnl.size = Vector2(w, y)
	pnl.custom_minimum_size = pnl.size
	pnl.position = Vector2(size.x * 0.5 - w * 0.5, maxf(size.y * 0.5 - y * 0.5, 10.0))

func _button(p: Control, txt: String, pos: Vector2, sz: Vector2, accent: Color,
		kind: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = pos
	b.custom_minimum_size = sz
	b.size = sz
	b.focus_mode = Control.FOCUS_NONE
	UiKit.apply_button(b, accent, kind, _font, 26 if kind != "ghost" else 30)
	b.pressed.connect(cb)
	p.add_child(b)
	return b


## İki renk arasında dikey geçiş dokusu. Menüde yalnız kaydırma solmasında
## kullanılıyor; `GradientTexture2D` tek satırda kurulabilsin diye ayrıldı.
func _dikey_gecis(ust: Color, alt: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, ust)
	g.set_color(1, alt)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0.0, 0.0)
	t.fill_to = Vector2(0.0, 1.0)
	t.width = 8
	t.height = 64
	return t


## Seçicinin ok düğmesi: 88×88 dokunma alanı, GÖRÜNÜRDE yalnız ok.
##
## `UiKit`in "ghost" biçemi burada yanlış seçimdi: adı hayalet ama dokulu bir
## gövde çiziyor. Hapın içinde iki ucun her biri koyu, dolu bir kare olarak
## çıkıyordu — satırın en dikkat çeken ögesi DEĞER değil OKLAR oluyordu.
## Doğru denge: dokunma alanı büyük kalsın, boya gitsin, ok parlasın.
func _ok_dugme(p: Control, ok: String, pos: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = ok
	b.position = pos
	b.custom_minimum_size = Vector2(SATIR_BOY, SATIR_BOY)
	b.size = b.custom_minimum_size
	b.focus_mode = Control.FOCUS_NONE
	var bos := StyleBoxEmpty.new()
	b.add_theme_stylebox_override("normal", bos)
	b.add_theme_stylebox_override("focus", bos)
	var basili := StyleBoxFlat.new()
	basili.bg_color = Color(1, 1, 1, 0.14)
	basili.set_corner_radius_all(int(SATIR_BOY * 0.5))
	b.add_theme_stylebox_override("pressed", basili)
	var uzerinde := StyleBoxFlat.new()
	uzerinde.bg_color = Color(1, 1, 1, 0.07)
	uzerinde.set_corner_radius_all(int(SATIR_BOY * 0.5))
	b.add_theme_stylebox_override("hover", uzerinde)
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	b.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 1))
	b.add_theme_font_size_override("font_size", UiKit.PUNTO["value"])
	b.pressed.connect(cb)
	p.add_child(b)
	return b


## Çerçeveli saydam düğme — seçici haplarıyla aynı görsel dil.
func _cizgi_dugme(p: Control, txt: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(150.0, SATIR_BOY * 0.72)
	b.focus_mode = Control.FOCUS_NONE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 1, 1, 0.05)
	st.border_color = Color(1, 1, 1, 0.16)
	st.set_border_width_all(1)
	st.set_corner_radius_all(int(SATIR_BOY * 0.36))
	st.content_margin_left = 22.0
	st.content_margin_right = 22.0
	b.add_theme_stylebox_override("normal", st)
	var st2 := st.duplicate() as StyleBoxFlat
	st2.bg_color = Color(1, 1, 1, 0.13)
	b.add_theme_stylebox_override("pressed", st2)
	b.add_theme_stylebox_override("hover", st2)
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.88))
	b.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
	b.pressed.connect(cb)
	p.add_child(b)
	return b

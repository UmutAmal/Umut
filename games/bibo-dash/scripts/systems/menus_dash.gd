extends CanvasLayer
class_name MenusDash
## Session flow UI: main menu (title/start/shop), character shop (donut economy),
## results screen, pause. Gameplay HUD lives in HudDash; this layer owns states.

const FONT_PATH := "res://assets/fonts/bangers/Bangers-Regular.ttf"

var _font: Font
var _menu: Control
var _shop: Control
var _results: Control
var _pause_panel: Control
var _pause_btn: Button
var _menu_donuts: Label
var _results_label: Label
var _results_title: Label
## Sonuç panelinin düğmeleri: dil değişince yeniden yazılabilmesi için tutulur.
var _results_tekrar: Button = null
var _results_menu: Button = null
var _gift_btn: Button
var last_was_record := false
var _shop_cards: Array = []
## ── MAĞAZA SAYFALI ─────────────────────────────────────────────────────────
## Panel altı kart çiziyordu ve kadro altı karakterken bu yetiyordu. Kadro
## 24'e çıkınca 18 karakter ULAŞILAMAZ hâle geldi: katalogda var, sayaçta
## var, mağazada yok. Bu depoda aynı kusur 98 hikâye bölümünde, 70 arenada
## ve 6 dalga tipinde yaşandı.
##
## Çözüm kartı çoğaltmak değil SAYFALAMAK: altı kart bir sayfa, oklarla
## gezilir. bibo-tumble'daki dünya sekmeleriyle aynı desen — kap ilkesi
## arayüzde de geçerli, aynı anda az şey göster.
const SAYFA_KART := 6
var _shop_sayfa := 0
var _shop_sayfa_etiket: Label = null
## Başlık referansı: dil değişince yeniden yazılabilmesi için tutuluyor.
var _shop_baslik: Label = null
var _shop_kapat: Button = null
## Mağaza önizleme figürleri — yavaşça dönerler, canlı dursun.
var _shop_rigs: Array = []
const HUMAN_RIG := preload("res://scripts/systems/human_rig.gd")

func _ready() -> void:
	add_to_group("menus")
	process_mode = Node.PROCESS_MODE_ALWAYS # works while tree is paused
	if ResourceLoader.exists(FONT_PATH):
		_font = load(FONT_PATH)
	_build_menu()
	_menu.visible = false   # ana menü artık GameShell'de — eski menü emekli
	_build_shop()
	_build_results()
	_build_pause()
	_pause_btn.visible = false

func _world() -> Node:
	return get_tree().get_first_node_in_group("world")

## ---- MENU ----

func _build_menu() -> void:
	_menu = Control.new()
	add_child(_menu)
	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.09, 0.24, 0.35) # dusk veil
	bg.size = Vector2(720.0, 1280.0)
	_menu.add_child(bg)
	var title := _label(_menu, Vector2(120.0, 180.0), 84, Color("#FFD166"))
	title.text = "BIBO DASH"
	var sub := _label(_menu, Vector2(150.0, 290.0), 26, Color("#FF9E6B"))
	sub.text = tr("altın saat koşusu")
	_menu_donuts = _label(_menu, Vector2(240.0, 380.0), 30, Color("#F5F7FC"))
	_btn(_menu, tr("DSH_RUN"), Vector2(210.0, 530.0), Vector2(300.0, 110.0), start_run)
	_btn(_menu, tr("DSH_DAILY"), Vector2(210.0, 660.0), Vector2(300.0, 80.0), func() -> void:
		SaveBus.set_value("daily_next", true)
		start_run())
	_btn(_menu, tr("DSH_CHARS"), Vector2(210.0, 760.0), Vector2(300.0, 80.0), func() -> void:
		_pop_in(_shop)
		_refresh_shop())
	_gift_btn = _btn(_menu, tr("DSH_GIFT_AMT"), Vector2(210.0, 860.0), Vector2(300.0, 70.0), claim_gift)

## Günde bir hediye — geri gelmek için küçük bir sebep.
##
## ── SAAT HİLESİNE KARŞI ÜÇ KATMAN ──────────────────────────────────────────
##
## BULUNAN İSTİSMAR: eskiden yalnız takvim gününe bakılıyordu
## (`last_gift != bugün` ise hediye ver). Telefonun tarihini bir gün ileri alan
## oyuncu hediyeyi tekrar tekrar alıyordu — 50 çörek, sınırsız, saniyeler içinde.
##
## ÇEVRİMDIŞI OYUNDA TAM KORUMA YOKTUR. Cihazın saatinden başka zaman kaynağı
## yok; sunucu olmadan "gerçekten bir gün geçti mi" sorusu kesin cevaplanamaz.
## Amaç kusursuzluk değil, istismarı BEDAVA ve GÖRÜNMEZ olmaktan çıkarmak:
##
##   1) GÜN DEĞİŞMELİ — eski kural, olduğu gibi duruyor.
##   2) EN AZ 20 SAAT GEÇMELİ. Yalnız tarihe bakmak, saati 23:59'a alıp bir
##      dakika beklemeyi yeterli kılıyordu. 20 saat (24 değil) seçildi çünkü
##      farklı saat dilimine giden ya da her akşam aynı saatte oynayan gerçek
##      oyuncu cezalandırılmamalı.
##   3) SAAT GERİ ALINIRSA HEDİYE YOK. Kayıtlı zaman gelecekteyse bu ancak
##      saatin oynatılmasıyla olur. Değer SIFIRLANMAZ — sıfırlansaydı
##      "ileri al, hediyeyi kap, geri al" döngüsü serbest kalırdı. Oyuncu
##      gerçek zaman kayıtlı zamanı geçene kadar bekler.
func claim_gift() -> void:
	var today := Time.get_date_string_from_system()
	if String(SaveBus.get_value("last_gift", "")) == today:
		return
	var son := float(SaveBus.get_value("last_gift_ts", 0.0))
	var simdi := float(Time.get_unix_time_from_system())
	if son > 0.0:
		if simdi < son:
			return                      # saat geri alınmış: gerçek zaman yetişene kadar yok
		if simdi - son < 20.0 * 3600.0:
			return                      # gün değişmiş ama 20 saat dolmamış
	SaveBus.set_value("last_gift_ts", simdi)
	SaveBus.set_value("last_gift", today)
	SaveBus.set_value("total_donuts", int(SaveBus.get_value("total_donuts", 0)) + 50)
	_gift_btn.visible = false
	_menu_donuts.text = "🍩 %d" % int(SaveBus.get_value("total_donuts", 0))
	get_tree().call_group("audio", "play", "ui_click", 1.5)

func show_menu() -> void:
	_pop_in(_menu)
	_results.visible = false
	_shop.visible = false
	_pause_btn.visible = false
	_menu_donuts.text = "🍩 %d" % int(SaveBus.get_value("total_donuts", 0))
	# Düğme, `claim_gift()` ile AYNI kuralı uygulamalı. Aksi hâlde 20 saat
	# dolmadığında düğme görünüp basılınca hiçbir şey olmuyor — oyuncu bunu
	# hata sanır. Tek kaynak: `_hediye_hazir()`.
	_gift_btn.visible = _hediye_hazir()

## Mağaza açılırken KABUK MENÜSÜ GİZLENMELİ.
##
## CİHAZDA GÖRÜLDÜ: KARAKTERLER'e basınca mağaza ana menünün ARKASINDA
## açılıyordu — menü panelinin ardından karakter kartları hayalet gibi
## seçiliyordu. Sebep katman: kabuk `CanvasLayer` 25'te, mağaza ise oyun
## sahnesinin içinde; kabuk her zaman üstte çizilir. Yanındaki GÜNLÜK KOŞU
## düğmesi zaten `_shell.hide_menu()` çağırıyordu, bu düğme atlanmış.
##
## Başlık da her açılışta yeniden yazılıyor: `_build_shop` uygulama
## açılışında bir kez koşuyor ve o an hangi dil geçerliyse başlık orada
## donuyordu (Türkçe arayüzde "CHARACTERS" görünüyordu).
signal magaza_kapandi

func open_shop() -> void:
	_pop_in(_shop)
	# SABİT ETİKETLERİN HEPSİ TAZELENİR. Başlık düzeltilmişti ama "KAPAT"
	# düğmesi hâlâ kuruluş dilinde kalıyordu (Türkçe arayüzde "CLOSE").
	# Etiketi tek tek kovalamak yerine mağaza her açılışta yeniden yazılıyor.
	if _shop_baslik and is_instance_valid(_shop_baslik):
		_shop_baslik.text = tr("KARAKTERLER")
	if _shop_kapat and is_instance_valid(_shop_kapat):
		_shop_kapat.text = tr("SHELL_CLOSE")
	_refresh_shop()

func start_run() -> void:
	_menu.visible = false
	_shop.visible = false
	var w := _world()
	if w:
		w.begin_run()

## ---- SHOP ----

func _build_shop() -> void:
	_shop = Control.new()
	_shop.visible = false
	add_child(_shop)
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.07, 0.18, 0.92)
	bg.position = Vector2(40.0, 160.0)
	bg.size = Vector2(640.0, 900.0)
	_shop.add_child(bg)
	_shop_baslik = _label(_shop, Vector2(220.0, 190.0), 40, Color("#FFD166"))
	_shop_baslik.text = tr("KARAKTERLER")
	for i in 6:
		var card := Button.new()
		card.position = Vector2(80.0 + float(i % 2) * 300.0, 280.0 + float(i / 2) * 220.0)
		card.custom_minimum_size = Vector2(260.0, 180.0)
		card.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		card.add_theme_font_size_override("font_size", UiKit.PUNTO["micro"])
		# SARMA + KIRPMA: sağa yaslamak çakışmayı çözdü ama uzun satırlar
		# ("DAHA YÜKSEK ZIPLAR") kartın SAĞ kenarından taşıyordu — Button
		# varsayılan olarak metni ne sarar ne kırpar, taşan kısım komşu
		# kartın üstüne gider. İkisi birlikte gerekiyor: sarma satırı böler,
		# kırpma bölünemeyen tek kelimeyi sınırda tutar.
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.clip_text = true
		var kart_st := StyleBoxFlat.new()
		kart_st.bg_color = Color(0.08, 0.06, 0.14, 0.85)
		kart_st.set_corner_radius_all(14)
		kart_st.content_margin_left = 108.0
		kart_st.content_margin_right = 12.0
		card.add_theme_stylebox_override("normal", kart_st)
		card.add_theme_stylebox_override("hover", kart_st)
		card.add_theme_stylebox_override("pressed", kart_st)
		_shop.add_child(card)
		# ── CANLI KARAKTER ÖNİZLEMESİ ──────────────────────────────────────
		# Mağazada yalnız yazı vardı; oyuncu ne satın aldığını GÖRMÜYORDU.
		# Kostüm bir görsel üründür — görülmeden satılmaz.
		# Her kart kendi küçük 3B görünümünü taşıyor: karakter idle pozunda
		# duruyor ve yavaşça dönüyor.
		var vpc := SubViewportContainer.new()
		vpc.stretch = true
		# ── ÖNİZLEME METNİN ÜSTÜNE BİNİYORDU ────────────────────────────
		# Kart metni Button'ın KENDİ metni ve 260 px'lik kartın tamamına
		# ortalanıyor; önizleme ise soldaki 120 px'i kaplıyordu. Cihazda
		# görüldü: "DAHA HIZLI KOŞAR" satırının başı figürün altında kalıp
		# "D HA HIZLI KOŞAR" diye okunuyordu. Önizleme daraltıldı ve metin
		# sağa yaslanıp sol boşluk verildi; ikisi artık çakışmıyor.
		vpc.position = Vector2(8.0, 12.0)
		vpc.custom_minimum_size = Vector2(92.0, 142.0)
		vpc.size = Vector2(92.0, 142.0)
		vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(vpc)
		var vp := SubViewport.new()
		vp.size = Vector2i(120, 150)
		vp.transparent_bg = true
		vp.own_world_3d = true
		# ── OYNANIŞIN EN BÜYÜK TEK MALİYETİ BURADAYDI ──────────────────
		#
		# `UPDATE_ALWAYS` demek "mağaza kapalıyken bile her kare yeniden
		# çiz" demek. Her kart kendi 3B sahnesini taşıyor: DERİLİ bir
		# karakter + ortam + kamera. `_build_shop()` `_ready()` içinde
		# koşuyor ve bu görünümler hiç serbest bırakılmıyor — yani oyuncu
		# koşarken arka planda bir düzine karakter boşuna deri dönüşümünden
		# geçiyordu.
		#
		# ÖLÇÜLDÜ (oynanış, telefon profili): 28 derili mesh gizlenince kare
		# 31,2 → 9,8 ms. Üçgen suçlu DEĞİL — 48.628 üçgenlik 25 küre ~0 ms
		# maliyet taşırken 37.000 üçgenlik 28 derili mesh 21 ms taşıyor;
		# fark CPU deri dönüşümü. Çizim çağrısı da suçlu değil: 200 çağrı
		# silmek (gölgeler) yalnız 0,6 ms kazandırdı.
		#
		# `UPDATE_WHEN_VISIBLE` zaten SubViewport'un VARSAYILANIDIR; bu satır
		# doğru varsayılanı bozuyordu. Karakterler yavaşça dönüyor ama dönüş
		# yalnız mağaza AÇIKKEN görünür — orada da WHEN_VISIBLE her kare
		# çizer. Yani görsel olarak hiçbir kayıp yok.
		vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
		vpc.add_child(vp)
		# ışık: menüde sahne ışığı yok, kendi ışığını taşımalı
		var env := WorldEnvironment.new()
		var e := Environment.new()
		e.background_mode = Environment.BG_CANVAS
		e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		e.ambient_light_color = Color(1.0, 0.97, 0.92)
		e.ambient_light_energy = 1.25
		env.environment = e
		vp.add_child(env)
		var holder := Node3D.new()
		vp.add_child(holder)
		var rig = HUMAN_RIG.attach(holder, "character-%s" % char(97 + i), 0.62)
		holder.rotation.y = PI          # yüzü kameraya dönsün
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 2.1
		cam.position = Vector3(0.0, 0.85, 3.0)
		cam.current = true
		vp.add_child(cam)
		_shop_rigs.append(holder)

		var idx := i
		# Sayfa kayması burada da uygulanmalı: kart 0'a basmak her sayfada
		# aynı karakteri satın alıyorsa sayfalama görsel bir yalandır.
		card.pressed.connect(func() -> void:
			_buy_or_equip(_shop_sayfa * SAYFA_KART + idx))
		_shop_cards.append(card)
	# ── SAYFA OKLARI ──────────────────────────────────────────────────────
	_btn(_shop, "‹", Vector2(80.0, 960.0), Vector2(70.0, 70.0), func() -> void:
		_shop_sayfa -= 1
		_refresh_shop())
	_shop_sayfa_etiket = _label(_shop, Vector2(170.0, 975.0), 30, Color("#FFD166"))
	_shop_sayfa_etiket.text = "1 / 1"
	_btn(_shop, "›", Vector2(250.0, 960.0), Vector2(70.0, 70.0), func() -> void:
		_shop_sayfa += 1
		_refresh_shop())
	_shop_kapat = _btn(_shop, tr("SHELL_CLOSE"), Vector2(400.0, 960.0), Vector2(200.0, 70.0), func() -> void:
		_shop.visible = false
		magaza_kapandi.emit())

func _refresh_shop() -> void:
	var w := _world()
	if w == null:
		return
	var owned: Array = SaveBus.get_value("owned", ["character-a"])
	var equipped := String(SaveBus.get_value("equipped", "character-a"))
	var total := int(SaveBus.get_value("total_donuts", 0))
	var toplam: int = (w.ROSTER as Array).size()
	var sayfa_adet: int = maxi(1, int(ceil(float(toplam) / float(SAYFA_KART))))
	_shop_sayfa = clampi(_shop_sayfa, 0, sayfa_adet - 1)
	if _shop_sayfa_etiket:
		_shop_sayfa_etiket.text = "%d / %d" % [_shop_sayfa + 1, sayfa_adet]
	for i in _shop_cards.size():
		var gercek: int = _shop_sayfa * SAYFA_KART + i
		var card: Button = _shop_cards[i]
		# Son sayfa dolmayabilir: fazladan kart gizlenir, boş kart gösterip
		# oyuncuyu tıklatmak yanlış olurdu.
		card.visible = gercek < toplam
		if gercek >= toplam:
			continue
		var r: Dictionary = w.ROSTER[gercek]
		# Kartın figürü kuşanılacak karakterin modelini göstermeli; sayfa
		# değişince model de değişir, yoksa oyuncu hep aynı altı figürü görür.
		if i < _shop_rigs.size():
			var holder: Node3D = _shop_rigs[i]
			var istenen := String(r.get("model", r.get("id", "character-a")))
			if String(holder.get_meta("model", "")) != istenen:
				for c in holder.get_children():
					c.queue_free()
				HUMAN_RIG.attach(holder, istenen, 0.62)
				holder.set_meta("model", istenen)
		var id := String(r["id"])
		# ── ALAN ADLARI: ESKİ KADRO "name"/"perk", KATALOG "ad"/"pasif_ad" ──
		# Kadro koddan veriye taşınırken alan adları Türkçeleşti. İki adı da
		# okumak, aynı bilgiyi iki anahtara YAZMAKTAN iyidir: yazsaydık
		# ikisinin sessizce ayrışmasını beklerdik.
		# ── AD DA ÇEVRİLİR ────────────────────────────────────────────────
		# `perk` `tr()`den geçiyordu, `ad` GEÇMİYORDU. İngilizce mağaza
		# karesinde görüldü: yetenekler "RUNS FASTER / JUMPS HIGHER" diye
		# doğru çevrilmiş, isimler "Zıpzıp Pro", "Kayık Kral", "Bibo Usta"
		# diye Türkçe kalmıştı. 24 karakterin 24'ü beş dile yazıldı; zaten
		# uluslararası olanlar (Bibo, Pixel, Koko, Dizzy, Mango, Turbo) her
		# dilde aynı satırla duruyor — "çevrilmedi" ile "çevirisi aynı"
		# arasındaki farkı sözlükte GÖRÜNÜR tutmak için.
		var kad := tr(String(r.get("ad", r.get("name", "?"))))
		var perk := String(r.get("pasif_ad", r.get("perk", "")))
		if id == equipped:
			card.text = "%s\n%s\n%s" % [kad, tr(perk), tr("[SEÇİLİ]")]
		elif owned.has(id):
			card.text = "%s\n%s\n%s" % [kad, tr(perk), tr("SEÇ")]
		else:
			card.text = "%s\n%s\n🍩 %d%s" % [kad, tr(perk), int(r["price"]), "" if total >= int(r["price"]) else tr(" (yetmez)")]

func _buy_or_equip(i: int) -> void:
	var w := _world()
	if w == null:
		return
	var r: Dictionary = w.ROSTER[i]
	var id := String(r["id"])
	var owned: Array = SaveBus.get_value("owned", ["character-a"])
	var total := int(SaveBus.get_value("total_donuts", 0))
	if owned.has(id):
		SaveBus.set_value("equipped", id)
	elif total >= int(r["price"]):
		total -= int(r["price"])
		owned.append(id)
		SaveBus.set_value("total_donuts", total)
		SaveBus.set_value("owned", owned)
		SaveBus.set_value("equipped", id)
		get_tree().call_group("audio", "play", "ui_click", 1.3)
	_menu_donuts.text = "🍩 %d" % int(SaveBus.get_value("total_donuts", 0))
	_refresh_shop()

## ---- RESULTS ----

func _build_results() -> void:
	_results = Control.new()
	_results.visible = false
	add_child(_results)
	# ── ÇIPLAK `ColorRect` → GERÇEK PANEL ───────────────────────────────
	# Sonuç ekranının zemini köşesiz, kenarsız, gölgesiz düz bir dikdörtgendi
	# — oyunun geri kalanıyla hiçbir dil ortaklığı yoktu. Çocukları `bg`nin
	# değil `_results`ın altında olduğu için iç kenar boşluğu hiçbir şeyi
	# itmez; dönüşüm geometrik olarak güvenli.
	var bg := Panel.new()
	UiKit.apply_panel(bg, Color(0.1, 0.07, 0.18, 0.9), "panel")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.position = Vector2(60.0, 320.0)
	bg.size = Vector2(600.0, 560.0)
	_results.add_child(bg)
	_results_title = _label(_results, Vector2(200.0, 350.0), 52, Color("#FF6B57"))
	_results_title.text = tr("WIPEOUT!")
	_results_label = _label(_results, Vector2(120.0, 450.0), 30, Color("#F5F7FC"))
	_results_tekrar = _btn(_results, tr("DSH_AGAIN"), Vector2(120.0, 740.0), Vector2(220.0, 84.0), func() -> void:
		SaveBus.set_value("quick_restart", true)
		var w := _world()
		if w and w.daily_mode:
			SaveBus.set_value("daily_next", true)   # günlük moddan tekrar = yine günlük
		get_tree().reload_current_scene())
	_results_menu = _btn(_results, tr("DSH_MENU"), Vector2(390.0, 740.0), Vector2(200.0, 84.0), func() -> void:
		get_tree().reload_current_scene())

## ⚠ İKİNCİ QA KANCASI — HER KOŞUNUN BİTTİĞİ EKRANIN TABANI YOKTU.
##
## Oyunun öteki kancası `game_shell.gd` içinde (ayarlar · duraklat · künye)
## ama sonuç paneli BU dosyada ve kabuk ona erişemiyor. İki kancanın bir
## arada çalışması `tools/qa/ekranlar.py`nin tüm kancaları birleştirmesiyle
## mümkün oldu (araç önce yalnız İLK dosyayı okuyordu ve ikinci kanca
## eklemek kabuk ekranlarını listeden DÜŞÜRÜRDÜ).
##
## Sabit sayılar: skor/çörek oyundan gelirse taban her koşuda değişir ve
## referans kendiliğinden kırmızıya döner (`umuty-zamana-bagli-referans`).
func qa_ekran(ad: String) -> bool:
	if ad != "bitis":
		return false
	show_results(0, 0, 0, 0, false)
	return _results != null and _results.visible


func show_results(score: int, run_donuts: int, best: int, total_donuts: int, new_record := false) -> void:
	_pause_btn.visible = false
	# ── KABUĞUN DURAKLAT DÜĞMESİ DE KAPANMALI ────────────────────────────
	# İKİ AYRI duraklat düğmesi var: buradaki (`_pause_btn`) ve kabuğunki
	# (CanvasLayer 25). Yalnız buradaki gizleniyordu; cihazda ölüm ekranının
	# ÜSTÜNE kabuğun duraklat paneli açılabiliyordu — iki panel üst üste.
	# İlk denememde düzeltmeyi `hud_dash.show_game_over()` içine koymuştum,
	# ama orası HİÇ ÇAĞRILMIYOR ve cihazda hiçbir şey değişmedi. Doğru yer
	# burası: sonucu gösteren tek yol.
	var d := _world()
	if d and d.get("_shell") != null:
		var s = d.get("_shell")
		if s.has_method("duraklat_dugmesi"):
			s.call("duraklat_dugmesi", false)
	# Düğme etiketleri kuruluş dilinde donuyordu (Türkçe arayüzde
	# "RUN AGAIN" / "MENU"). Panel her açılışta yeniden yazılıyor.
	if _results_tekrar and is_instance_valid(_results_tekrar):
		_results_tekrar.text = tr("DSH_AGAIN")
		UiKit.apply_button(_results_tekrar, Color("#FFD166"), "primary", _font, 30)
	if _results_menu and is_instance_valid(_results_menu):
		_results_menu.text = tr("DSH_MENU")
	last_was_record = new_record
	_results_title.text = tr("YENİ REKOR!!") if new_record else tr("WIPEOUT!")
	_results_title.add_theme_color_override("font_color", Color("#FFD166") if new_record else Color("#FF6B57"))
	_results_label.text = tr("DSH_SCORE_FMT") % [score, best, run_donuts, total_donuts]
	_pop_in(_results)

## Günlük koşu tablosu: bugünün top-5'i + bu koşunun sırası.
func show_daily(top: Array, sc: int) -> void:
	var rank := top.find(sc) + 1
	var lines: String = tr("DSH_DAILY_FMT") % rank
	for i in mini(top.size(), 3):
		lines += "\n  %d) %d" % [i + 1, int(top[i])]
	_results_label.text += lines

## ---- PAUSE ----

func _build_pause() -> void:
	_pause_btn = Button.new()
	# ÖLÇÜ ÖLÇÜMLE BÜYÜTÜLDÜ: 40 px ikon 64 px düğmenin ancak beşte birini
	# kaplıyordu ve soluk okunuyordu. Dokunmatik hedefte ikon, düğme alanının
	# yaklaşık yarısını kaplamalı; küçük ikon "bir şey unutulmuş" hissi verir.
	_pause_btn.icon = UiKit.ikon("duraklat", 56, Color("#F5F7FC"))
	_pause_btn.position = Vector2(630.0, 16.0)
	_pause_btn.custom_minimum_size = Vector2(70.0, 70.0)
	_pause_btn.visible = false
	add_child(_pause_btn)
	_pause_btn.pressed.connect(_toggle_pause)
	_pause_panel = Control.new()
	_pause_panel.visible = false
	add_child(_pause_panel)
	# Aynı dönüşüm (bkz. sonuç ekranı künyesi): çıplak `ColorRect` → Panel.
	var bg := Panel.new()
	UiKit.apply_panel(bg, Color(0.1, 0.07, 0.18, 0.92), "panel")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.position = Vector2(110.0, 380.0)
	bg.size = Vector2(500.0, 560.0)
	_pause_panel.add_child(bg)
	var t := _label(_pause_panel, Vector2(260.0, 408.0), 44, Color("#FFD166"))
	t.text = tr("SHELL_PAUSE")
	_btn(_pause_panel, tr("SHELL_RESUME"), Vector2(150.0, 486.0), Vector2(420.0, 76.0), _toggle_pause)
	# GERÇEK AYARLAR: müzik / sfx / titreşim ayrı ayrı, kalıcı
	_setting_btn(Vector2(150.0, 580.0), tr("SHELL_MUSIC"), "music_on", func(on: bool) -> void:
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), not on))
	_setting_btn(Vector2(150.0, 660.0), tr("SHELL_SFX"), "sfx_on", func(on: bool) -> void:
		AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), not on))
	_setting_btn(Vector2(150.0, 740.0), tr("SHELL_HAPTIC"), "haptic_on", func(_on: bool) -> void:
		pass)   # oyuncu titreşimi SaveBus'tan okur
	_btn(_pause_panel, tr("DSH_TO_MENU"), Vector2(150.0, 836.0), Vector2(420.0, 70.0), func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene())

## Durumu üstünde yazan kalıcı toggle ("MÜZİK: AÇIK").
func _setting_btn(pos: Vector2, caption: String, key: String, apply: Callable) -> void:
	var b := _btn(_pause_panel, "", pos, Vector2(420.0, 66.0), func() -> void: pass)
	var refresh := func() -> void:
		# AÇIK/KAPALI HAM TÜRKÇEYDİ — İngilizce arayüzde "MUSIC: AÇIK" çıkıyordu.
		# Anahtarlar (SHELL_ON / SHELL_OFF) ui.csv'de zaten beş dilde vardı,
		# yalnızca burada kullanılmamıştı.
		b.text = "%s: %s" % [caption,
			tr("SHELL_ON") if bool(SaveBus.get_value(key, true)) else tr("SHELL_OFF")]
	b.pressed.connect(func() -> void:
		var on := not bool(SaveBus.get_value(key, true))
		SaveBus.set_value(key, on)
		apply.call(on)
		refresh.call())
	refresh.call()

func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	if paused:
		_pop_in(_pause_panel)
	else:
		_pause_panel.visible = false

## ---- helpers ----

func _label(parent: Node, pos: Vector2, size: int, color: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l

## 3A UI dili: her panel ekran merkezinden yaylanarak açılır (pause'da bile işler).
func _pop_in(panel: Control) -> void:
	panel.visible = true
	panel.pivot_offset = Vector2(360.0, 640.0)
	panel.scale = Vector2(0.85, 0.85)
	panel.modulate.a = 0.0
	var tw := panel.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(panel, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
	tw.tween_property(panel, "modulate:a", 1.0, Hareket.sure("belirme")) \
		.set_trans(Hareket.gecis("belirme")).set_ease(Hareket.yumusama("belirme"))

## ── OYUN İÇİ DÜĞMELER MOTORUN VARSAYILAN TEMASINDAYDI ─────────────────────
##
## CİHAZDA GÖRÜLDÜ (Android 16, 2 sn aralıklı oynanış dizisi): ölüm ekranındaki
## "TEKRAR KOŞ" ve "ANA MENÜ" düğmeleri koyu panelin üstünde **koyu gri, küçük
## puntolu, çerçevesiz** duruyordu — Godot'un varsayılan `Button` teması.
## Menüdeki OYNA ise kalın, sarı, yuvarlak bir blok (`UiKit.apply_button`).
##
## Neden ciddi: bir koşu oyununda oturum sayısını belirleyen tek düğme
## "tekrar"dır. Burada ekrandaki EN GÖRÜNMEZ şeydi. Aynı `_btn` duraklatma
## panelini ve ayarları da kuruyor, yani bütün oyun içi arayüz temasızdı.
##
## `kind` verilmezse ikincil; ölüm ekranının "tekrar"ı birincil çağırıyor.
func _btn(parent: Node, text: String, pos: Vector2, size: Vector2, cb: Callable,
		  kind := "secondary", fs := 26) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = size
	parent.add_child(b)
	UiKit.apply_button(b, Color("#FFD166"), kind, _font, fs)
	b.pressed.connect(cb)
	# basınca ezil, bırakınca yaylan — dokunulmuş his
	b.button_down.connect(func() -> void:
		b.pivot_offset = size * 0.5
		b.scale = Vector2(0.92, 0.92))
	b.button_up.connect(func() -> void:
		var tw := b.create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(b, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
			.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma")))
	return b


## ── ÖNİZLEME İSKELETLERİ MAĞAZA KAPALIYKEN DE OYNUYORDU ────────────────────
##
## `render_target_update_mode` düzeltmesi görünümlerin ÇİZİLMESİNİ durdurdu
## ama `AnimationPlayer` bundan habersiz: görünmeyen altı karakter oynatıcısı
## çalışmaya devam ediyordu.
##
## DÜRÜST NOT — BU DEĞİŞİKLİĞİN ÖLÇÜLEN KAZANCI SIFIR.
## Beklenti 2 ms'ydi; ölçüm 9,49 → 9,51 ms verdi, yani fark yok. Sebebi
## sonradan anlaşıldı: Godot, çizilmeyen bir mesh'in iskelet güncellemesini
## ZATEN atlıyor (aynı davranış bibo-tumble'da da ölçüldü — 41-53 m uzaktaki
## altı figürü durdurmak hiçbir şey kazandırmamıştı). Beklenen 2 ms aslında
## OYUNCUNUN kendi rig'indenmiş ve o durdurulamaz.
##
## Yine de kalıyor, iki gerekçeyle: (1) görünmeyen bir figürü canlandırmak
## tanım gereği israftır ve bugünkü kazancın sıfır olması o motor
## davranışına BAĞIMLI kalmayı haklı çıkarmaz; (2) bedeli kare başına bir
## bool karşılaştırması — görünürlük değişmedikçe hiçbir şey yapmıyor.
## Ölçüm buraya yazıldı ki bir sonraki okuyan aynı yolu tekrar kazmasın.
##
## `active` kullanılıyor, `pause()` değil: `active = false` karışımı tamamen
## devre dışı bırakır ve `true` olunca klip kaldığı yerden sürer.
var _shop_anim := true

func _shop_anim_ayarla(ac: bool) -> void:
	if ac == _shop_anim:
		return
	_shop_anim = ac
	for h in _shop_rigs:
		if is_instance_valid(h):
			_anim_ayarla(h, ac)

func _anim_ayarla(n: Node, ac: bool) -> void:
	if n is AnimationPlayer:
		(n as AnimationPlayer).active = ac
	for c in n.get_children():
		_anim_ayarla(c, ac)

func _process(delta: float) -> void:
	# ÖNİZLEME DÖNÜŞÜ: duran bir figür kataloğu ölü görünür. Yavaş dönüş
	# hem kostümün arkasını gösterir hem menüyü canlı tutar.
	_shop_anim_ayarla(_shop != null and _shop.visible)
	if _shop == null or not _shop.visible:
		return
	for h in _shop_rigs:
		if is_instance_valid(h):
			(h as Node3D).rotation.y += delta * 0.5


## Hediye alınabilir mi? `claim_gift()` ile aynı üç katmanı uygular.
func _hediye_hazir() -> bool:
	if String(SaveBus.get_value("last_gift", "")) == Time.get_date_string_from_system():
		return false
	var son := float(SaveBus.get_value("last_gift_ts", 0.0))
	if son <= 0.0:
		return true
	var simdi := float(Time.get_unix_time_from_system())
	if simdi < son:
		return false
	return simdi - son >= 20.0 * 3600.0

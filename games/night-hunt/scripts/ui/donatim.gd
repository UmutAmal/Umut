extends Control
## DONATIM EKRANI — koşu başlamadan önce İKİ SİLAH ve HARİTA seçilir.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLDÜ (`tools/qa/olu_anahtar.py`, 2026-10-31): `nh_silah_1`, `nh_silah_2`
## ve `nh_harita` kayıt anahtarları `main.gd`de OKUNUYOR ama depoda HİÇBİR
## YERDE yazılmıyordu. Yani üçü de her koşuda "" dönüyor ve:
##
##   · 24 silahın 22'si (%91,7) oyuncuya HİÇ ulaşmıyordu — her koşuda aynı
##     varsayılan ikili (`nisan_1` + `sacma_1`) kuşanılıyordu.
##   · 8 harita yalnız `nh_harita_sira` ile sırayla dönüyordu; oyuncunun
##     "bu haritada oynamak istiyorum" diyebileceği hiçbir yol yoktu.
##
## Geri düşüş vardı, kanca vardı, kilit sistemi (`Weapons.acik`) vardı —
## EKRAN YOKTU. Bu dosya o ekran. Depo hafızasındaki en pahalı kusur sınıfı
## tam olarak bu: içerik üretilir, sayaç yeşil olur, oyuncu hiç görmez.
##
## ═══════════════════════════════════════════════════════════════════════════
## KİLİT KOŞULU YAZILIR, KİLİTLİ İÇERİK GİZLENMEZ
## ═══════════════════════════════════════════════════════════════════════════
##
## okey-classic `stats_view.gd:61` dersi: "Kilit koşulu görünmezse oyuncu
## skinleri keyfi sanır". Kilitli silah ve harita listeden ÇIKARILMAZ; kilit
## koşuluyla (hangi dalgada açılacağı) gösterilir. Göremediği ödülün peşine
## düşen oyuncu yoktur.
##
## ═══════════════════════════════════════════════════════════════════════════
## AYNI AİLEDEN İKİ SİLAH ENGELLİ
## ═══════════════════════════════════════════════════════════════════════════
##
## `main.gd` varsayılan ikiliyi FARKLI ailelerden seçiyor ve gerekçesini
## yazıyor: "aynı ailenin iki kademesini taşımak 'iki silah' hissi vermez,
## aynı cevabın iki tonu olur". Oyuncunun seçimi de aynı kurala uyar: aynı
## aileden ikinci silaha basmak seçimi değiştirmez, UYARI yazar. Kuralı
## sessizce uygulamak (seçimi gizlice değiştirmek) oyuncuyu kör bırakırdı.
##
## ═══════════════════════════════════════════════════════════════════════════
## HARİTA: "SIRAYLA" BİR SEÇENEK OLARAK KALIR
## ═══════════════════════════════════════════════════════════════════════════
##
## Otomatik döndürme ÖLÇÜLMÜŞ bir karardı (`main.gd` harita notu): "böylece
## oyuncu hepsini görür ve hiçbir harita ölü içerik olarak kalmaz". O kararı
## bozmamak için döndürme KALDIRILMADI — listenin BAŞINDAKİ seçenek oldu ve
## varsayılan o. Oyuncu açıkça bir harita seçmedikçe davranış bugünküyle
## birebir aynı kalır.
##
## ═══════════════════════════════════════════════════════════════════════════
## YERLEŞİM ÇAPA VE KAPSAYICIYLA, `_vp` İLE DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
##
## `hud.gd` künye notu: `get_viewport_rect().size` bir ANLIK değerdir ve ona
## yaslanan mutlak piksel konumu cihazdan cihaza kayar (ölçüldü: künye düğmesi
## ekranın altına düşmüştü). Bu ekran baştan sona kapsayıcı (`VBoxContainer`,
## `HFlowContainer`, `ScrollContainer`) kullanır: sütun sayısını ve kaydırmayı
## motor hesaplar, kod hiçbir yerde ekran boyutuna bakmaz.

## ═══════════════════════════════════════════════════════════════════════════
## `class_name` YOK — BİLEREK
## ═══════════════════════════════════════════════════════════════════════════
##
## Genel sınıf adları `.godot/global_script_class_cache.cfg` dosyasından
## okunuyor ve o dosya ancak proje İÇE AKTARILINCA güncelleniyor. Testler
## `godot --path games/night-hunt -s res://tests/...` ile motoru editörsüz
## açıyor: yeni bir `class_name` önbellekte OLMADIĞI için tanınmaz ve onu
## kullanan dosya AYRIŞTIRMA HATASI verir. Depo hafızasındaki "bayat içe
## aktarma" tuzağının sınıf-adı biçimi bu.
##
## Bu yüzden `touch_controls.gd` ile aynı desen: ad yok, çağıran taraf
## `preload("res://scripts/ui/donatim.gd")` ile yüklüyor.

const SAFE_AREA := preload("res://addons/umuty_engine/scripts/safe_area.gd")

## Oyuncu "AVA ÇIK"a bastı: seçim KAYDEDİLDİ, koşu kurulabilir.
signal hazir()

## Kart ölçüleri — dokunma hedefi `UiKit.TOUCH_MIN`den (88) büyük kalsın.
const KART_G := 292.0
## 168 → 196 → 224 (2026-10-31): ekranın İLK görsel tabanı alınıp KAREYE
## BAKILINCA görüldü — rol notu iki satıra sarınca `clip_contents` sayı
## satırını ortadan kesiyordu ("120 hasar · 300 px · 85 atış/dk" kartın alt
## kenarında yarım kalıyor, "al" kelimesi kartın DIŞINA düşüyordu). Kırpma
## kararı doğru (iki kartın arasına yazmaktan iyi) ama kart, en uzun
## içeriğe göre ölçülmemişti.
##
## 196 YETMEDİ (yine kareye bakılarak görüldü): "Tabanca"nın rol notu İKİ
## satıra sarıyor ve sayı satırını dışarı itiyordu — yani en bilgi yoğun
## satır, en uzun açıklamalı kartta kayboluyordu. Ölçü artık EN UZUN
## içeriğe göre: ad + aile + İKİ satır rol notu + sayı satırı.
## Kart ızgarası zaten kayan bir listede, bu yüzden büyütmenin bedeli yok.
##
## ⚠ Beş dilde rol notu daha da uzayabilir. Üç satıra çıkarsa aynı kusur
## döner; kalıcı çözümü yükseklik değil, notu iki satıra KELEPÇELEMEKTİR.
const KART_Y := 224.0
## Döndürme seçeneğinin kimliği. Boş dize DEĞİL: "henüz karar vermedim" ile
## "döndürmeyi SEÇTİM" aynı şey değil ve kayıt ikisini ayırt edebilmeli.
const SIRAYLA := "sirayla"

var _dalga := 1
## En çok iki silah kimliği. Sıra anlamlı: üçüncü seçimde EN ESKİ düşer.
var _secili: Array[String] = []
var _harita_sec := SIRAYLA
var _harita_secenek: Array[String] = []
var _kartlar: Dictionary = {}            # silah kimliği -> Button
var _uyari: Label
var _harita_dugme: Button
var _harita_taktik: Label
var _ava: Button
var _font: Font


## Ekranı kurar. Düğüm AĞACA EKLENDİKTEN SONRA çağrılmalı: çentik payı
## (`SAFE_AREA.paylar`) ağaç dışında Vector4.ZERO döner ve pay sessizce
## kaybolurdu.
func kur(dalga: int) -> void:
	_dalga = maxi(1, dalga)
	_font = ThemeDB.fallback_font
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Seçim sırasında dünya durur; ekranın kendisi duraklamadan etkilenmez
	# (`yukselis_ac` ile aynı desen).
	process_mode = Node.PROCESS_MODE_ALWAYS

	var zemin := ColorRect.new()
	zemin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	zemin.color = Color(0.02, 0.02, 0.05, 0.97)
	zemin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(zemin)

	var pay := SAFE_AREA.paylar(self)
	var marj := MarginContainer.new()
	marj.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	marj.add_theme_constant_override("margin_left", int(24.0 + pay.x))
	marj.add_theme_constant_override("margin_top", int(16.0 + pay.y))
	marj.add_theme_constant_override("margin_right", int(24.0 + pay.z))
	marj.add_theme_constant_override("margin_bottom", int(16.0 + pay.w))
	add_child(marj)

	var kutu := VBoxContainer.new()
	kutu.add_theme_constant_override("separation", 8)
	marj.add_child(kutu)

	kutu.add_child(_baslik_satiri())
	_uyari = _satir("", UiKit.punto("micro"), UiKit.renk("vurgu_koyu", Color("#C08A18")))
	kutu.add_child(_uyari)
	kutu.add_child(_silah_alani())
	kutu.add_child(_harita_alani())
	kutu.add_child(_alt_satir())
	_yenile()


func _baslik_satiri() -> Control:
	return _satir(tr("DONATIM — İKİ SİLAH SEÇ"), UiKit.punto("label"),
		UiKit.renk("metin", Color("#F2EEE6")))


func _satir(metin: String, punto: int, renk: Color) -> Label:
	var l := Label.new()
	# ── SIRA KRİTİK: AUTOWRAP VE PUNTO, BOYUTTAN ÖNCE ───────────────────────
	# `yukselis_kart_tasma.gd` ölçümü: autowrap kapalıyken bir `Label`ın en
	# küçük genişliği metnin TEK SATIRLIK genişliğidir ve sonradan autowrap
	# açmak BOYUTU geri küçültmez (istenen 268, gerçek 346 ölçülmüştü).
	# Burada boyutu kapsayıcı veriyor; yine de sıra korunuyor ki desen
	# kopyalanırken tuzak da kopyalanmasın.
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", punto)
	l.add_theme_color_override("font_color", renk)
	l.text = metin
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## ── SİLAH KARTLARI ─────────────────────────────────────────────────────────
## `HFlowContainer` sütun sayısını genişliğe göre KENDİ hesaplar: telefonda
## iki, tablette dört sütun çıkar ve kod hiçbir yerde çözünürlük bilmez.
func _silah_alani() -> Control:
	# ── SARMAL: KAYDIRMA + "DEVAMI VAR" SOLMASI ───────────────────────────
	# Yirmi dört silah kartı dört sütuna sığmıyor; liste kayıyor. Kaydırma
	# penceresinin alt kenarı KART ORTASINDAN geçiyor ve kesim SERT olduğu
	# için kareye bakınca "çizim bozuldu" gibi okunuyordu (2026-11-09,
	# docs/qa/baselines/night-hunt__main__donatim: ikinci sıra kartların
	# başlıkları görünüyor, gövdeleri yok). İnce kaydırma çubuğu tek ipucu
	# ve kolayca gözden kaçıyor. Aynı karar okey-classic menüsünde verildi
	# (bkz. `menu_view.gd` "KESİLEN SATIR ... DEVAMI VAR DEMELİ").
	var sarmal := Control.new()
	sarmal.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sarmal.mouse_filter = Control.MOUSE_FILTER_PASS
	var kaydir := ScrollContainer.new()
	kaydir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var akis := HFlowContainer.new()
	akis.add_theme_constant_override("h_separation", 12)
	akis.add_theme_constant_override("v_separation", 12)
	akis.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydir.add_child(akis)
	sarmal.add_child(kaydir)
	# Solma zeminle aynı renge gider: ekran kendi zemininde (0.02,0.02,0.05)
	# erir, araya yabancı bir siyah şerit girmez.
	var solma := TextureRect.new()
	solma.texture = _dikey_gecis(Color(0.02, 0.02, 0.05, 0.0),
								 Color(0.02, 0.02, 0.05, 0.95))
	solma.stretch_mode = TextureRect.STRETCH_SCALE
	solma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	solma.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	solma.offset_top = -44.0
	solma.offset_bottom = 0.0
	sarmal.add_child(solma)
	# SOLMA KOŞULLU: liste sığıyorsa (tablet, az silah) alt kenarı karartmak
	# bilgi değil kir olur. Çubuk ancak kap ağaca girince anlam kazandığı
	# için görünürlük sinyalle tazelenir.
	var cubuk := kaydir.get_v_scroll_bar()
	if cubuk != null:
		var tazele := func() -> void:
			solma.visible = cubuk.value + cubuk.page < cubuk.max_value - 1.0
		cubuk.changed.connect(tazele)
		cubuk.value_changed.connect(func(_v: float) -> void: tazele.call())
		tazele.call()
	else:
		solma.visible = false
	# AÇIK OLANLAR ÖNCE: kilitli kartlar listenin altına düşsün, oyuncu
	# kaydırmadan seçebileceklerini görsün.
	var acik := Weapons.acik(_dalga)
	var acik_id: Dictionary = {}
	for w in acik:
		acik_id[String((w as Dictionary)["id"])] = true
	for w in acik:
		akis.add_child(_kart(w as Dictionary, false))
	for w in Weapons.hepsi():
		var wd: Dictionary = w
		if not acik_id.has(String(wd["id"])):
			akis.add_child(_kart(wd, true))
	_varsayilani_sec(acik)
	return sarmal


## Dikey geçiş dokusu — "listenin devamı var" işareti için.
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


## Açılışta bir ikili SEÇİLİ gelir. İki sebep:
##   1. Kayıtta bir seçim varsa oyuncu onu görür — ekran her koşuda kararını
##      sıfırlamaz.
##   2. Kayıt boşsa `main.gd`nin varsayılanıyla AYNI ikili seçilir, yani
##      "AVA ÇIK"a tek dokunuş bugünkü davranışı verir. İlk koşuda oyuncu
##      sekiz aileyi tanımadan seçim yapmaya zorlanmaz.
func _varsayilani_sec(acik: Array) -> void:
	for anahtar in ["nh_silah_1", "nh_silah_2"]:
		var id := String(SaveBus.get_value(anahtar, ""))
		if id == "" or _secili.has(id):
			continue
		for w in acik:
			if String((w as Dictionary)["id"]) == id:
				_secili.append(id)
	var i := 0
	while _secili.size() < 2 and i < acik.size():
		var wd: Dictionary = acik[i]
		i += 1
		if not _aile_dolu(String(wd.get("aile", ""))):
			_secili.append(String(wd["id"]))
	_harita_sec = String(SaveBus.get_value("nh_harita", SIRAYLA))


func _aile_dolu(aile: String) -> bool:
	for s in _secili:
		if String(Weapons.by_id(s).get("aile", "")) == aile:
			return true
	return false


## Tek silah kartı: ad, aile, rol notu, sayılar — kilitliyse kilit koşulu.
##
## `b.text` BOŞ BIRAKILIR ve içerik çocuk etiketlerle çizilir. Sebep
## ölçülmüştü (`dokunma_dugme_tasma.gd`): `Button` metni sığmazsa kutuyu
## KENDİLİĞİNDEN büyütür, `custom_minimum_size` yalnız ALT sınırdır. Metin
## düğmenin kendi metni olmadığı sürece kart boyu dile bağlı kaymaz.
## ── RENKLER PALETTEN, YEDEĞİ ESKİ DEĞER ──────────────────────────────────
## `UiKit.renk(rol, yedek)` paleti okur; `palet.tres` bağlı değilse YEDEK
## döner, yani piksel değişmez. Elle `Color("#…")` yazmak bu ekranı paletin
## dışında bırakıyordu — `kaynak_baglilik.py` night-hunt'ın renk bağlılığında
## gerilemeyi bu yüzden gördü (yeni ekran, eski alışkanlık).
func _kart(w: Dictionary, kilitli: bool) -> Control:
	var id := String(w["id"])
	var b := Button.new()
	b.text = ""
	b.custom_minimum_size = Vector2(KART_G, KART_Y)
	b.focus_mode = Control.FOCUS_NONE
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	# Taşma GÖRÜNMESİN: beş dilde metin uzunluğu değişiyor ve kırpmak, iki
	# kartın arasına yazmaktan iyidir (aynı kusur yükseliş kartlarında
	# Fransızcada yaşandı).
	b.clip_contents = true
	b.disabled = kilitli
	if not kilitli:
		b.pressed.connect(func() -> void: _silah_bas(id))
	_kartlar[id] = b

	var ic := MarginContainer.new()
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ic.add_theme_constant_override("margin_left", 14)
	ic.add_theme_constant_override("margin_top", 10)
	ic.add_theme_constant_override("margin_right", 14)
	ic.add_theme_constant_override("margin_bottom", 10)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ic)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(v)

	var ad := _satir(tr(String(w.get("ad", ""))), UiKit.punto("caption"),
		Color(1, 1, 1, 0.42) if kilitli else UiKit.renk("metin", Color("#F2EEE6")))
	ad.name = "Ad"
	v.add_child(ad)

	var aile := _satir(tr(Weapons.aile_ad(String(w.get("aile", "")))),
		UiKit.punto("micro"), UiKit.renk("vurgu_koyu", Color("#C08A18")) if not kilitli else Color(1, 1, 1, 0.30))
	v.add_child(aile)

	var rol := _satir(tr(String(w.get("not", ""))), UiKit.punto("micro"),
		Color(1, 1, 1, 0.34) if kilitli else UiKit.renk("metin_soluk", Color("#B9B4C6")))
	v.add_child(rol)

	var sayi := _satir(tr("%d hasar · %d px · %d atış/dk") % [
			int(round(Weapons.atis_hasari(w))),
			int(round(float(w.get("range", 0.0)))),
			int(round(float(w.get("rpm", 0.0))))],
		UiKit.punto("micro"), Color(1, 1, 1, 0.30) if kilitli else Color(1, 1, 1, 0.52))
	v.add_child(sayi)

	if kilitli:
		# KİLİT KOŞULU AÇIKÇA YAZILIR (bkz. dosya başı notu).
		v.add_child(_satir(tr("DALGA %d'DE AÇILIR")
			% int(w.get("acilis_dalga", 1)), UiKit.punto("micro"),
			UiKit.renk("vurgu_koyu", Color("#C08A18"))))
	return b


## ── HARİTA SATIRI ──────────────────────────────────────────────────────────
func _harita_alani() -> Control:
	_harita_secenek.clear()
	_harita_secenek.append(SIRAYLA)
	for h in Terrain.acik(_dalga):
		_harita_secenek.append(String((h as Dictionary)["id"]))
	# Kayıttaki seçim artık açık değilse (kayıt elle bozulmuş olabilir)
	# döndürmeye dönülür; oyun boş bir seçimle açılmaz.
	if not _harita_secenek.has(_harita_sec):
		_harita_sec = SIRAYLA

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var satir := HBoxContainer.new()
	satir.add_theme_constant_override("separation", 12)
	satir.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(satir)

	var etiket := _satir(tr("HARİTA"), UiKit.punto("micro"), UiKit.renk("metin_soluk", Color("#B9B4C6")))
	etiket.custom_minimum_size = Vector2(120.0, 0.0)
	etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	satir.add_child(etiket)

	_harita_dugme = Button.new()
	_harita_dugme.custom_minimum_size = Vector2(320.0, UiKit.TOUCH_MIN)
	_harita_dugme.focus_mode = Control.FOCUS_NONE
	_harita_dugme.process_mode = Node.PROCESS_MODE_ALWAYS
	_harita_dugme.clip_text = true
	# Punto ÖLÇEKTEN: elle 22 yazmak `kaynak_baglilik.py`de bağlılığı düşürür
	# ve ölçeği oyun başına değiştirilebilir olmaktan çıkarır.
	UiKit.apply_button(_harita_dugme, UiKit.renk("vurgu", Color("#F2C230")), "secondary", _font,
		UiKit.punto("caption"))
	_harita_dugme.pressed.connect(_harita_ilerle)
	satir.add_child(_harita_dugme)

	_harita_taktik = _satir("", UiKit.punto("micro"), Color(1, 1, 1, 0.52))
	v.add_child(_harita_taktik)

	# KİLİTLİ HARİTALAR tek satırda, koşullarıyla: oyuncu neyin peşinde
	# olduğunu bilsin (kilit koşulu notu — dosya başı).
	var kilit: Array[String] = []
	for h in Terrain.haritalar():
		var hd: Dictionary = h
		if int(hd.get("acilis_dalga", 1)) > _dalga:
			kilit.append(tr("%s (dalga %d)") % [tr(String(hd.get("ad", ""))),
				int(hd.get("acilis_dalga", 1))])
	if not kilit.is_empty():
		v.add_child(_satir(tr("KİLİTLİ HARİTALAR") + ": " + " · ".join(kilit),
			UiKit.punto("micro"), Color(1, 1, 1, 0.38)))
	return v


func _harita_ilerle() -> void:
	var i := _harita_secenek.find(_harita_sec)
	_harita_sec = String(_harita_secenek[(i + 1) % _harita_secenek.size()])
	_yenile()


func _alt_satir() -> Control:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	_ava = Button.new()
	_ava.text = tr("AVA ÇIK")
	_ava.custom_minimum_size = Vector2(320.0, UiKit.TOUCH_MIN)
	_ava.focus_mode = Control.FOCUS_NONE
	_ava.process_mode = Node.PROCESS_MODE_ALWAYS
	_ava.clip_text = true
	UiKit.apply_button(_ava, UiKit.renk("vurgu", Color("#F2C230")), "primary", _font,
		UiKit.punto("label"))
	_ava.pressed.connect(_ava_cik)
	h.add_child(_ava)
	return h


func _silah_bas(id: String) -> void:
	if _secili.has(id):
		_secili.erase(id)
		_yenile()
		return
	var aile := String(Weapons.by_id(id).get("aile", ""))
	if _aile_dolu(aile):
		# Kural sessizce uygulanmaz, YAZILIR (dosya başı notu).
		_uyari.text = tr("AYNI AİLEDEN İKİ SİLAH TAŞINMAZ")
		return
	if _secili.size() >= 2:
		_secili.remove_at(0)          # en eski seçim düşer
	_secili.append(id)
	_yenile()


## Seçim durumunu kartlara, harita düğmesine ve "AVA ÇIK"a yansıtır.
func _yenile() -> void:
	for id in _kartlar.keys():
		var b: Button = _kartlar[id]
		if not is_instance_valid(b):
			continue
		var secili := _secili.has(String(id))
		var kilitli: bool = b.disabled
		var ton := UiKit.renk("vurgu", Color("#F2C230")) if secili else (
			# Yedek YENİ BİR HEX DEĞİL: palet bağlıyken `kenar` rolü zaten
			# okunuyor, yedek yalnız paletsiz hâl için. Buraya `#4A4458`
			# yazmak night-hunt'ın kabuk renk kümesini bir artırıyordu
			# (`palet.py --kapi` circiri yakaladı) — oysa kilitli hâlin
			# nötrünün açık tonu aynı işi görüyor ve yeni renk eklemiyor.
			Color(1, 1, 1, 0.12) if kilitli else UiKit.renk("kenar", Color(1, 1, 1, 0.22)))
		for durum in ["normal", "hover", "pressed", "disabled"]:
			var st := StyleBoxFlat.new()
			st.bg_color = Color(0.12, 0.10, 0.06, 0.98) if secili \
				else Color(0.07, 0.07, 0.11, 0.96)
			st.set_corner_radius_all(UiKit.R_CARD)
			st.border_color = ton
			st.set_border_width_all(UiKit.BORDER_SEL if secili else UiKit.BORDER)
			b.add_theme_stylebox_override(durum, st)
	# HARİTA DÜĞMESİ
	if _harita_dugme != null:
		if _harita_sec == SIRAYLA:
			_harita_dugme.text = tr("SIRAYLA")
			_harita_taktik.text = tr("her koşuda başka harita")
		else:
			var hd: Dictionary = {}
			for h in Terrain.haritalar():
				if String((h as Dictionary)["id"]) == _harita_sec:
					hd = h
			_harita_dugme.text = tr(String(hd.get("ad", _harita_sec)))
			_harita_taktik.text = tr(String(hd.get("taktik", "")))
	# AVA ÇIK: iki silah seçilmeden koşu başlamaz, çünkü eksik yuva
	# `main.gd`nin geri düşüşüne gider ve oyuncunun KARARI sessizce silinir.
	if _ava != null:
		_ava.disabled = _secili.size() < 2
	if _uyari != null and _secili.size() < 2:
		_uyari.text = tr("İKİ SİLAH SEÇ")
	elif _uyari != null:
		_uyari.text = ""


func _ava_cik() -> void:
	if _secili.size() < 2:
		return
	# TEK TEK `set_value`: `set_values()` toplu yazar ama `olu_anahtar.py`
	# yalnız `set_value`/`set_many` desenlerini sayıyor. Üç anahtarın yazıldığı
	# DENETLENEBİLİR kalsın diye tek tek yazılıyor — ölçülemeyen düzeltme,
	# bir sonraki denetimde yeniden "ölü anahtar" diye bildirilir.
	SaveBus.set_value("nh_silah_1", String(_secili[0]))
	SaveBus.set_value("nh_silah_2", String(_secili[1]))
	SaveBus.set_value("nh_harita", _harita_sec)
	hazir.emit()


## QA / test kancası: ekranı koddan sürmek için. Dokunma benzetimi yerine
## doğrudan çağrı — `tests/donatim_akisi.gd` bunu kullanıyor.
func qa_sec(id: String) -> void:
	_silah_bas(id)


func qa_secili() -> Array:
	return _secili.duplicate()


func qa_onayla() -> void:
	_ava_cik()

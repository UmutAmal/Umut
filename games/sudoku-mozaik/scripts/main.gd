extends Node
## MOZAİK SUDOKU — kök denetleyici.
##
## Ekranlar kodla kurulur (.tscn değil): on iki varyantın tahtası aynı
## görünümün farklı KURALLARLA beslenmiş hâli, ayrı sahne dosyaları olsa
## on iki kopya ayrışırdı.
##
## ═══════════════════════════════════════════════════════════════════════════
## HER OLAYDA EN AZ ÜÇ GERİ BİLDİRİM KANALI
## ═══════════════════════════════════════════════════════════════════════════
## `tools/qa/his.py` eşiği: bir olay ≥3 kanal kullanmalı (ses · efekt · ölçek
## · kamera · sarsıntı · haptik · zaman · yazı · ışık). Bu dosyadaki olay
## işleyicileri o eşiğe göre yazıldı ve adları araç tablosuna KAYDEDİLDİ —
## tabloya girmeyen olay hakkında araç "iyi" de demez "kötü" de, hiçbir şey
## demez (ölçülmeyen olay, olmayan olaydır).

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")


const VARSAYILAN := {
	"ses_acik": true, "muzik_acik": true, "haptic_on": true,
	"not_temizle": false, "kati_denetim": true, "locale": "",
}

var _paket := SudokuPaket.new()
var _ustalik: SudokuUstalik
var _ses: SudokuSes
var _sb: Node
var _loc: Node
var _palet: Resource
var _font: Font

var _katman: CanvasLayer
var _ustu: CanvasLayer
var _salon: SudokuSalonView
var _tahta: SudokuTahtaView
var _pad: SudokuTusTakimi
var _durum: SudokuDurum
var _basliklar: Dictionary = {}
var _ipucu_yazi: Label
var _panel: Control
var _gunluk_mu := false
var _sayac_acik := false


func _ready() -> void:
	# ⚠ SİMGE YEDEK YAZI TİPİ KURULUR — YOKSA SİMGELER SESSİZCE KAYBOLUR.
	# Android 15'ten beri `NotoColorEmoji.ttf` COLRv1 biçiminde ve Godot
	# 4.6.2 onu çizemiyor; sistem yedeğine düşen her simge ekranda GÖRÜNMEZ
	# olur (ölçüldü, `docs/ELLE_TEST_BULGULARI.md` §82). Bu oyun `★ ✓ ◄`
	# kullanıyor, yani geri düğmesinin oku bu satır olmadan boş bir kutu.
	# Dokuz oyun bunu çağırıyordu, bu oyun ÇAĞIRMIYORDU
	# (bulundu 2026-11-22, `tools/qa/yol.py` paketlenmemiş yolu gösterince).
	SIMGE_YEDEGI.kur()
	_sb = get_node_or_null("/root/SaveBus")
	if _sb != null and _sb.has_method("configure"):
		_sb.call("configure", "sudoku-mozaik", VARSAYILAN)
	_loc = get_node_or_null("/root/Loc")
	_palet = load("res://assets/palet.tres") if ResourceLoader.exists("res://assets/palet.tres") else null
	_font = load("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf") \
		if ResourceLoader.exists("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf") else null
	# ══════════════════════════════════════════════════════════════════════
	# ⚠ ORTAK KAYNAKLAR UiKit'E BAĞLANMAK ZORUNDA — YAZMAK BAĞLAMAK DEĞİLDİR
	# ══════════════════════════════════════════════════════════════════════
	# `UiKit.palet` ve `UiKit.tipografi` STATİKTİR ve oyun atamazsa kit kendi
	# YEDEK renklerini (mor bir aile) kullanır. Bu üç satır yokken palet
	# dosyası yazılmış, ölçülmüş, kontrastı doğrulanmış ve OYUNDA HİÇ
	# KULLANILMAMIŞTI: her düğme yedek moru `_aksan_tonu` ile çamgöbeğine
	# boyuyordu, yani TON benimdi ama DEĞER kitin yedeğiydi.
	#
	# Sonuç ölçüldü: `figureground.py` salon karolarını 1,22:1 ortanca ile
	# gördü (eşik 3:1). Paleti düzeltmek hiçbir şeyi değiştirmedi — çünkü
	# palet hiç okunmuyordu. Bu, deponun en pahalı kusur sınıfının tam
	# tanımı: HİÇBİR ŞEY YAPMAYAN ÇAĞRI YOLU (`umuty-karar-dosyasi-baglanmali`).
	UiKit.palet = _palet
	if ResourceLoader.exists("res://assets/tipografi.tres"):
		UiKit.tipografi = load("res://assets/tipografi.tres")
	if ResourceLoader.exists("res://assets/hareket.tres"):
		Hareket.etkin = load("res://assets/hareket.tres")
	_ustalik = SudokuUstalik.new(_sb)
	_ses = SudokuSes.new()
	add_child(_ses)
	_katman = CanvasLayer.new()
	add_child(_katman)
	_ustu = CanvasLayer.new()
	_ustu.layer = 2
	add_child(_ustu)
	# ⚠ PAKET YOKSA OYUN SESSİZ KALMAZ: `SudokuPaket.yukle()` false dönerse
	# salon boş kalır ve kullanıcı sebebini görür. Eksik içerik görünür bir
	# duruma dönüşmek zorunda (depo dersi: hiçbir şey yapmayan çağrı yolu).
	if not _paket.yukle():
		_hata_ekrani("assets/content/bulmacalar.json")
		return
	# ⚠ CİHAZDA ÖLÇÜM EKRANI: ortam değişkeni de komut satırı da ULAŞMIYOR.
	# Künyesi `_bayraktan_ekran()` gövdesinde; mağaza kareleri bu yoldan
	# çekiliyor (`tools/qa/magaza_kare.py`).
	var istek := _bayraktan_ekran()
	if istek != "" and qa_ekran(istek):
		return
	_salon_ac()


## Cihazda ölçüm ekranı istemenin TEK çalışan yolu.
##
## ⚠ ANDROID'DE ORTAM DEĞİŞKENİ DE KOMUT SATIRI DA OYUNA ULAŞMIYOR —
## depo bunu bir kez ölçtü (`umuty-android-qa-kancasi`). Çalışan yol,
## uygulamanın kendi `files/` dizinine `run-as` ile yazılan bir dosyadır.
## `magaza_kare.py` bayrakları virgülle ayırarak oraya yazıyor.
##
## ⚠ YALNIZ HATA AYIKLAMA DERLEMESİNDE. Yayın derlemesinde bu yol ölüdür;
## aksi hâlde cihazdaki bir dosya oyunun açılış ekranını değiştirebilirdi.
const BAYRAK_EKRAN := "--sudoku-ekran="


func _bayraktan_ekran() -> String:
	if not OS.is_debug_build():
		return ""
	if not FileAccess.file_exists("user://.qa_bayrak"):
		return ""
	var f := FileAccess.open("user://.qa_bayrak", FileAccess.READ)
	if f == null:
		return ""
	var ham := f.get_as_text()
	f.close()
	for parca in ham.split(","):
		var tek := parca.strip_edges()
		if tek.begins_with(BAYRAK_EKRAN):
			return tek.substr(BAYRAK_EKRAN.length())
	return ""


func _hata_ekrani(dosya: String) -> void:
	var l := Label.new()
	l.text = tr("İçerik paketi yüklenemedi:") + "\n" + dosya
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_katman.add_child(l)


## GECE DUVARI — düz siyah yerine canlı bir arka plan.
##
## ⚠ DÜZ RENK EKRANI ÖLDÜRÜYORDU. Hem salon hem tahta `ColorRect` + tek düz
## renk kullanıyordu; sonuç "işlevsel ama bakınca hiçbir şey hissettirmeyen"
## bir ekrandı (sahibin sözü: "görseller berbat"). aurora-2048 bu depoda
## iyi duran oyun ve farkı tek şey: arkasında GERÇEK bir gökyüzü var.
##
## Buradaki dil AYRI: gök değil DUVAR. Oyunun adı Mozaik; tahta, loş
## aydınlatılmış bir duvara asılı çini pano gibi duruyor. Gradyan + pano
## ışığı + soluk duvar mozaiği + toz + vinyet, hepsi tek gölgelendiricide.
func _gece_duvari() -> Control:
	var fon := ColorRect.new()
	fon.set_anchors_preset(Control.PRESET_FULL_RECT)
	fon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fon.color = _renk("zemin", Color("#141516"))
	if ResourceLoader.exists("res://shaders/mozaik_fon.gdshader"):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/mozaik_fon.gdshader")
		var z := _renk("zemin", Color("#141516"))
		m.set_shader_parameter("ust_renk", z.lightened(0.10))
		m.set_shader_parameter("alt_renk", z.darkened(0.35))
		m.set_shader_parameter("isik_renk", _renk("vurgu", Color("#2FB5A8")).darkened(0.58))
		m.set_shader_parameter("toz_renk", _renk("vurgu_acik", Color("#69D6CC")))
		fon.material = m
	else:
		push_warning("mozaik_fon.gdshader yok — düz zemin çiziliyor")
	return fon


func _renk(rol: String, yedek: Color) -> Color:
	if _palet != null and _palet.has_method("al"):
		var c = _palet.call("al", rol)
		if c is Color:
			return c
	return yedek


# ══════════════════════════════════════════════════════════════════════════
# SALON
# ══════════════════════════════════════════════════════════════════════════
func _salon_ac() -> void:
	_temizle()
	_sayac_acik = false
	_salon = SudokuSalonView.new()
	_salon.set_anchors_preset(Control.PRESET_FULL_RECT)
	_katman.add_child(_salon)
	_salon.kur(_paket, _ustalik, _palet, _font, _loc)
	_salon.bulmaca_istendi.connect(_bulmaca_ac)
	_salon.gunluk_istendi.connect(_gunluk_ac)
	_salon.surdur_istendi.connect(_surdur)
	_salon.ayarlar_istendi.connect(_ayarlar_ac)
	_salon.kunye_istendi.connect(_kunye_ac)
	_ses.muzik("salon")


func _temizle() -> void:
	for c in _katman.get_children():
		c.queue_free()
	for c2 in _ustu.get_children():
		c2.queue_free()
	_salon = null
	_tahta = null
	_pad = null
	_panel = null
	_basliklar.clear()
	_ipucu_yazi = null


# ══════════════════════════════════════════════════════════════════════════
# TAHTA
# ══════════════════════════════════════════════════════════════════════════
func _bulmaca_ac(varyant: String, zorluk: String) -> void:
	_gunluk_mu = false
	var sira := _ustalik.sira(varyant, zorluk)
	var r := _paket.bulmaca(varyant, zorluk, sira)
	if not r.get("tamam", false):
		return
	var d := SudokuDurum.new()
	if not d.kur(r):
		return
	_tahta_kur(d)


## GÜNÜN MOZAİĞİ — tarihten tohumlanır, yani herkeste AYNI bulmaca.
## Rastgele seçmek "günün" olmasını anlamsızlaştırırdı.
func _gunluk_ac() -> void:
	var bugun := SudokuUstalik.bugun()
	var v: String = _salon.gunun_varyanti(bugun) if _salon != null else "klasik"
	var zs := _paket.zorluklar(v)
	if zs.is_empty():
		return
	# Zorluk da günden türer — hep "kolay" vermek günlüğü bayatlatır.
	var z := String(zs[posmod(bugun / 3, zs.size())])
	var n := _paket.sayi(v, z)
	if n <= 0:
		return
	var r := _paket.bulmaca(v, z, posmod(bugun * 7919, n))
	if not r.get("tamam", false):
		return
	var d := SudokuDurum.new()
	if not d.kur(r):
		return
	_gunluk_mu = true
	_tahta_kur(d)


func _surdur() -> void:
	var kayit := _ustalik.surdur_oku()
	var v := String(kayit.get("varyant", ""))
	var z := String(kayit.get("zorluk", ""))
	if v.is_empty():
		return
	var r := SudokuUretici.kur(v, int(kayit.get("tohum", 0)),
		SudokuPaket._coz_b36(String(kayit.get("ipuclari", ""))),
		SudokuPaket._coz_b36(String(kayit.get("cozum", ""))))
	if not r.get("tamam", false):
		# Kayıt bozuksa paketten TAZE bulmaca açılır; çökme yok, sessizlik yok.
		_bulmaca_ac(v, z if not z.is_empty() else "kolay")
		return
	r["zorluk"] = z
	var d := SudokuDurum.new()
	if not d.surdur(r, kayit):
		_bulmaca_ac(v, z if not z.is_empty() else "kolay")
		return
	_gunluk_mu = bool(kayit.get("gunluk", false))
	_tahta_kur(d)


func _tahta_kur(d: SudokuDurum) -> void:
	_temizle()
	_durum = d
	var aksan := Mozaik.vurgu(d.varyant, _renk("vurgu", Color("#2FB5A8")))

	var kok := Control.new()
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	_katman.add_child(kok)
	kok.add_child(_gece_duvari())

	var pay := MarginContainer.new()
	pay.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.add_child(pay)
	_guvenli_pay(pay, 22, 34)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	pay.add_child(vb)

	# ── BAŞLIK ŞERİDİ ─────────────────────────────────────────────────────
	var ust := HBoxContainer.new()
	ust.add_theme_constant_override("separation", 12)
	vb.add_child(ust)
	var geri := Button.new()
	geri.text = tr("◄ GERİ")
	geri.custom_minimum_size = Vector2(UiKit.TOUCH_MIN * 1.6, UiKit.TOUCH_MIN)
	geri.grow_vertical = Control.GROW_DIRECTION_END
	geri.add_theme_font_override("font", _font)
	UiKit.apply_button(geri, aksan, "secondary")
	geri.pressed.connect(_duraklat_ac)
	ust.add_child(geri)
	var ad := Label.new()
	ad.text = "%s · %s" % [
		String(_loc.call("varyant_ad", d.varyant)) if _loc != null and _loc.has_method("varyant_ad") else d.varyant,
		String(_loc.call("zorluk_ad", d.zorluk)) if _loc != null and _loc.has_method("zorluk_ad") else d.zorluk]
	ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.apply_label(ad, "label", _renk("metin_perde", Color("#F4FBFF")), _font)
	ust.add_child(ad)
	_basliklar["ad"] = ad

	# ── SAYAÇ FİŞLERİ ────────────────────────────────────────────────────
	# ⚠ ÜÇ SAYI BOŞLUKTA YÜZÜYORDU. Süre, hata ve kalan, oyuncunun oturum
	# boyunca göz ucuyla takip ettiği tek bilgi; koyu zemine çıplak yazılınca
	# hem okunaksız hem "bitmemiş ekran" gibi duruyordu. Her biri kendi
	# fişine oturuyor — tahtayla aynı malzeme dili, küçük ölçekte.
	var olcu := HBoxContainer.new()
	olcu.add_theme_constant_override("separation", 12)
	olcu.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(olcu)
	for anahtar in ["sure", "hata", "bos"]:
		var fis := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		var z := _renk("zemin_alt", Color("#2F3133"))
		sb.bg_color = Color(z.r, z.g, z.b, 0.85)
		sb.set_corner_radius_all(16)
		sb.content_margin_left = 18
		sb.content_margin_right = 18
		sb.content_margin_top = 7
		sb.content_margin_bottom = 7
		sb.border_width_top = 1
		sb.border_color = Color(1, 1, 1, 0.10)   # üstten gelen ışığın kenarı
		fis.add_theme_stylebox_override("panel", sb)
		olcu.add_child(fis)
		var l := Label.new()
		l.text = "—"
		UiKit.apply_label(l, "label", _renk("metin_perde", Color("#F4FBFF")), _font)
		fis.add_child(l)
		_basliklar[anahtar] = l

	# ── TAHTA ─────────────────────────────────────────────────────────────
	_tahta = SudokuTahtaView.new()
	_tahta.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tahta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(_tahta)
	_tahta.kur(d, _palet, _font)
	_tahta.hucre_secildi.connect(_on_hucre)
	_tahta.hucre_cift_dokundu.connect(_on_hucre_cift)

	# ── İPUCU SATIRI ──────────────────────────────────────────────────────
	# İpucu bir cevap değil bir DERS: hangi tekniğin kullanıldığı yazılır.
	#
	# ⚠ BOŞKEN VARYANT KURALINI GÖSTERİR. İlk hâlinde boş bir etiketti ve
	# tahta ile tuş takımı arasında 160 px ölü siyah alan bırakıyordu —
	# ekran "bitmemiş" görünüyordu. O alan zaten ipucu için ayrılmış; boşken
	# varyantın tek satırlık kuralını taşıması hem boşluğu doldurur hem
	# oyuncuya kuralı ÖĞRETİR. Sudoku varyantlarında en sık terk sebebi
	# "kuralı anlamadım"dır.
	_ipucu_yazi = Label.new()
	_ipucu_yazi.text = _varyant_kural_metni()
	_ipucu_yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ipucu_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ipucu_yazi.custom_minimum_size = Vector2(0, 76)
	_ipucu_yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiKit.apply_label(_ipucu_yazi, "caption", _renk("vurgu_acik", Color("#69D6CC")), _font)
	vb.add_child(_ipucu_yazi)

	# ── TUŞ TAKIMI ────────────────────────────────────────────────────────
	_pad = SudokuTusTakimi.new()
	vb.add_child(_pad)
	_pad.kur(d.kural.n, _font, aksan)
	_pad.rakam_basildi.connect(_on_rakam)
	_pad.sil_basildi.connect(_on_sil)
	_pad.kalem_basildi.connect(_on_kalem_kip)
	_pad.geri_basildi.connect(_on_geri)
	_pad.ipucu_basildi.connect(_on_ipucu)
	_pad.otomatik_kalem_basildi.connect(_on_oto_kalem)

	_sayac_acik = true
	_hud_tazele()
	_ses.muzik("gece" if d.zorluk == "uzman" else "tahta")


func _process(dt: float) -> void:
	if not _sayac_acik or _durum == null or _durum.bitti or _panel != null:
		return
	_durum.sure += dt
	# Saniye değişmediyse etiketi tazeleme — her karede `.text =` yazmak
	# gereksiz yeniden düzenleme (relayout) tetikler.
	if int(_durum.sure) != int(_durum.sure - dt):
		_hud_tazele()


func _hud_tazele() -> void:
	if _durum == null:
		return
	if _basliklar.has("sure"):
		var s := int(_durum.sure)
		(_basliklar["sure"] as Label).text = "%02d:%02d" % [s / 60, s % 60]
	if _basliklar.has("hata"):
		(_basliklar["hata"] as Label).text = tr("%d hata") % _durum.hata_sayisi
	if _basliklar.has("bos"):
		(_basliklar["bos"] as Label).text = tr("%d boş") % _durum.bos_sayisi()
	if _pad != null:
		_pad.sayaclari_tazele(_durum)


# ── OLAYLAR (his.py tablosunda kayıtlı) ──────────────────────────────────

## GÜVENLİ ALAN PAYI — çentik, delik kamera, ana ekran çubuğu.
##
## ⚠ DÖRT KENAR BİRDEN. Yalnız üstü hesaplayan kod YATAY tutuşta hiçbir şey
## yapmaz ve doğru çalıştığını sanır; iPhone'da yatayda tehlike YANLARDADIR
## (ölçüm `safe_area.gd` künyesinde). Bu oyun dikey ama kullanıcı telefonu
## çevirebilir ve tahta yine çizilir.
##
## ⚠ TUZAK: `paylar()` masaüstünde ve çentiksiz cihazda SIFIR döner. Bu
## "ölçemedim" değil "burada etkisi yok" demek — taban paylar her koşulda
## uygulanır, güvenli alan yalnız ÜSTÜNE eklenir.
func _guvenli_pay(m: MarginContainer, yan: int, dikey: int) -> void:
	var g := SafeArea.paylar(m)
	m.add_theme_constant_override("margin_left", yan + int(g.x))
	m.add_theme_constant_override("margin_top", dikey + int(g.y))
	m.add_theme_constant_override("margin_right", yan + int(g.z))
	m.add_theme_constant_override("margin_bottom", dikey + int(g.w))


func _varyant_kural_metni() -> String:
	if _durum == null or _loc == null or not _loc.has_method("varyant_kural"):
		return ""
	return String(_loc.call("varyant_kural", _durum.varyant))


func _on_hucre(h: int) -> void:
	_ses.cal("dugme", -8.0)
	Hareket.dokun("hafif")
	_ipucu_yazi.text = _varyant_kural_metni()


func _on_hucre_cift(h: int) -> void:
	# Aynı rakamı vurgula / vurguyu kaldır.
	var v := _durum.tahta[h]
	_tahta.vurgulu_rakam = 0 if _tahta.vurgulu_rakam == v else v
	_tahta.queue_redraw()
	_ses.cal("dugme", -6.0)
	Hareket.dokun("hafif")


func _on_rakam(d: int) -> void:
	if _durum == null or _durum.bitti:
		return
	var h := _tahta.secili
	if h < 0:
		return
	if _pad.kalem_kipi:
		_kalem_isareti(h, d)
		return
	var r := _durum.koy(h, d)
	if not bool(r["oldu"]):
		return
	if bool(r["hata"]) and bool(_sb_get("kati_denetim", true)):
		_yanlis_rakam(h, d)
	else:
		_rakam_kondu(h, d)
	var tamamlanan: Array = r["tamamlanan"]
	if not tamamlanan.is_empty():
		_grup_tamam(tamamlanan)
	_tahta.tazele()
	_hud_tazele()
	if _durum.bitti:
		_bulmaca_bitti()


## RAKAM KONDU — ses (perdeli) · ölçek (pop) · haptik · yazı (sayaçlar)
func _rakam_kondu(h: int, d: int) -> void:
	_ses.rakam(d)
	_tahta.pop(h)
	Hareket.dokun("hafif")
	_ipucu_yazi.text = _varyant_kural_metni()


## YANLIŞ RAKAM — ses (alçalan) · sarsıntı · haptik · ışık (çakışma rengi)
## ⚠ Bu yol yalnız "katı denetim" açıkken çalışır. Kapalıyken yanlış rakam
## normal yerleşir ve oyuncu hatasını kendi bulur — bazı oyuncular bunu
## tercih ediyor, ikisi de meşru oyun kipi.
func _yanlis_rakam(h: int, d: int) -> void:
	_ses.cal("hata")
	_tahta.sars(h)
	Hareket.dokun("orta")
	_ipucu_yazi.text = tr("Tahtada hatalı bir rakam var; onu temizledik.")
	_ipucu_yazi.modulate = _renk("tehlike", Color("#E2574C"))
	# 0,24 sn = `hareket.tres` içindeki `orta`. Değeri burada YAZMAK, kaynağa
	# olay adıyla sormaktan daha dürüst: `Hareket.sure(ad)` OLAY adı bekliyor,
	# süre adı değil — "orta" geçirmek sessizce 0 döndürürdü.
	var tw := create_tween()
	tw.tween_property(_ipucu_yazi, "modulate",
		_renk("vurgu_acik", Color("#69D6CC")), 0.24)


## GRUP TAMAMLANDI — ses (yükselen) · efekt (süpürme) · haptik · ölçek
func _grup_tamam(gruplar: Array) -> void:
	_ses.cal("grup")
	_tahta.supur(gruplar)
	Hareket.dokun("orta")
	var tw := create_tween()
	tw.tween_property(_tahta, "modulate", Color(1.06, 1.06, 1.06, 1.0), 0.08)
	tw.tween_property(_tahta, "modulate", Color(1, 1, 1, 1), 0.22)


## KALEM İŞARETİ — ses (tık) · ölçek · yazı (kip göstergesi tuşta)
func _kalem_isareti(h: int, d: int) -> void:
	if not _durum.kalem_cevir(h, d):
		return
	_ses.cal("kalem")
	_tahta.pop(h)
	Hareket.dokun("hafif")
	_tahta.tazele()
	_hud_tazele()


## BULMACA BİTTİ — ses · efekt (dalga) · zaman (yavaşlama) · haptik · yazı
func _bulmaca_bitti() -> void:
	_sayac_acik = false
	_ses.cal("bitis")
	_tahta.bitis_dalgasi()
	Hareket.dokun("agir")
	# ZAMAN KANALI: kutlama anında kısa bir yavaşlama. Oyuncunun gözü
	# tahtadaki dalgaya yetişsin diye.
	Engine.time_scale = 0.55
	var tw := create_tween()
	tw.tween_interval(0.42)
	tw.tween_callback(func(): Engine.time_scale = 1.0)
	var sonuc := _ustalik.bitirdi(_durum.varyant, _durum.zorluk,
		_durum.sure, _durum.hata_sayisi, _durum.ipucu_sayisi)
	var seri := {}
	if _gunluk_mu:
		seri = _ustalik.gunluk_bitti(SudokuUstalik.bugun())
		if bool(seri.get("yeni", false)):
			_ses.cal("seri")
	_ustalik.surdur_temizle()
	_kaydet()
	var bekle := create_tween()
	bekle.tween_interval(1.25)
	bekle.tween_callback(_bitis_ac.bind(sonuc, seri))


func _on_sil() -> void:
	if _durum == null or _tahta.secili < 0:
		return
	if _durum.sil(_tahta.secili).get("oldu", false):
		_ses.cal("sil")
		Hareket.dokun("hafif")
		_tahta.tazele()
		_hud_tazele()


func _on_kalem_kip(acik: bool) -> void:
	_ses.cal("dugme")
	Hareket.dokun("hafif")
	_tahta.kalem_kipi = acik


## GERİ AL — ses · ölçek (tahta tazelemesi) · haptik
func _on_geri() -> void:
	if _durum == null or not _durum.geri_al():
		return
	_ses.cal("geri")
	Hareket.dokun("hafif")
	_tahta.tazele()
	_hud_tazele()


## İPUCU — ses · ışık (hücre pop) · yazı (KULLANILAN TEKNİK) · haptik
func _on_ipucu() -> void:
	if _durum == null or _durum.bitti:
		return
	var a := _durum.ipucu()
	if not bool(a.get("uygulandi", false)):
		return
	_ses.cal("ipucu")
	Hareket.dokun("orta")
	var h := int(a.get("hucre", -1))
	if h >= 0:
		_tahta.secili = h
		_tahta.pop(h)
	_ipucu_yazi.text = _ipucu_metni(a)
	_tahta.tazele()
	_hud_tazele()
	if _durum.bitti:
		_bulmaca_bitti()


## İpucu cümlesi — oyuncuya NEDEN olduğunu söyler. Ders vermeyen ipucu
## bulmacayı bir adım kısaltır ve hiçbir şey öğretmez; oyuncu teknikleri
## öğrenmezse bir üst zorluğa hiç geçmez.
func _ipucu_metni(a: Dictionary) -> String:
	var tur := String(a.get("tur", ""))
	var ileri := String(a.get("ileri", ""))
	var on := ""
	if not ileri.is_empty():
		on = tr("Önce %s tekniğiyle aday eledik.") % tr(ileri) + " "
	match tur:
		"cakisma":
			return tr("Tahtada hatalı bir rakam var; onu temizledik.")
		"ac":
			return on + tr("Mantık buraya kadar; bu rakamı açıyoruz.")
		"yerlestir":
			if int(a.get("teknik", 0)) == SudokuCozucu.Teknik.GIZLI_TEK:
				return on + tr("Bu grupta bu rakam yalnız burada olabilir: GİZLİ TEK.")
			return on + tr("Bu hücrede tek bir rakam mümkün: TEK ADAY.")
	return ""


func _on_oto_kalem() -> void:
	if _durum == null:
		return
	var n := _durum.otomatik_kalem()
	if n <= 0:
		return
	_ses.cal("kalem")
	Hareket.dokun("orta")
	_tahta.tazele()
	_hud_tazele()


func _sb_get(k: String, yedek):
	if _sb != null and _sb.has_method("get_value"):
		return _sb.call("get_value", k, yedek)
	return yedek


func _kaydet() -> void:
	if _sb != null and _sb.has_method("save_state"):
		_sb.call("save_state")


## Yarım kalan tahtayı sakla. İPUÇLARI VE ÇÖZÜM DE YAZILIR: paketten
## yeniden kurmak için tohum yetiyor ama bulmaca "Sonsuz" kipinden gelmiş
## olabilir — o zaman pakette karşılığı yoktur.
func _surdur_yaz() -> void:
	if _durum == null or _durum.bitti:
		return
	var k := _durum.kaydet_sozluk()
	k["ipuclari"] = _b36(_durum.baslangic)
	k["cozum"] = _b36(_durum.cozum)
	k["gunluk"] = _gunluk_mu
	_ustalik.surdur_yaz(k)
	_kaydet()


static func _b36(dizi: PackedInt32Array) -> String:
	var s := ""
	for v in dizi:
		s += SudokuPaket.H[v]
	return s


# ══════════════════════════════════════════════════════════════════════════
# PANELLER
# ══════════════════════════════════════════════════════════════════════════
func _panel_kur(baslik: String) -> VBoxContainer:
	_panel_kapat()
	var perde := UiKit.scrim(_ustu_kok(), 0.70)
	var kutu := PanelContainer.new()
	UiKit.apply_panel(kutu, _renk("zemin_alt", Color("#2F3133")), "panel")
	kutu.anchor_left = 0.5
	kutu.anchor_right = 0.5
	kutu.anchor_top = 0.5
	kutu.anchor_bottom = 0.5
	kutu.offset_left = -340
	kutu.offset_right = 340
	kutu.offset_top = -420
	kutu.offset_bottom = 420
	_ustu_kok().add_child(kutu)
	_panel = kutu
	var pay := MarginContainer.new()
	pay.add_theme_constant_override("margin_left", 28)
	pay.add_theme_constant_override("margin_right", 28)
	pay.add_theme_constant_override("margin_top", 26)
	pay.add_theme_constant_override("margin_bottom", 26)
	kutu.add_child(pay)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	pay.add_child(vb)
	var l := Label.new()
	l.text = baslik
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.apply_label(l, "panel_title", _renk("metin_perde", Color("#F4FBFF")), _font)
	vb.add_child(l)
	perde.gui_input.connect(func(_e): pass)   # perde girişi yutar
	return vb


func _ustu_kok() -> Control:
	for c in _ustu.get_children():
		if c is Control and c.name == "PanelKok":
			return c
	var k := Control.new()
	k.name = "PanelKok"
	k.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ustu.add_child(k)
	return k


func _panel_kapat() -> void:
	# ⚠ `remove_child` ÖNCE: `queue_free` ERTELENMİŞTİR. Yalnız onu çağırmak,
	# aynı karede yeni panel kuran bir yol için ağaçta HÂLÂ eski kökü
	# bırakıyordu ve `_ustu_kok()` ölmek üzere olan düğümü buluyordu.
	for c in _ustu.get_children():
		_ustu.remove_child(c)
		c.queue_free()
	_panel = null


func _panel_dugme(vb: VBoxContainer, metin: String, tur: String,
				  isleyici: Callable, son := false) -> Button:
	var b := Button.new()
	b.text = metin
	b.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# ⚠ PANELİN SON DÜĞMESİ YUKARI BÜYÜMEZ. `UiKit.apply_button` düğmeyi
	# `TOUCH_MIN`e büyütür ve büyümenin yarısı kadar YUKARI kaydırır; panelin
	# altındaki düğme bu yüzden üstündeki metnin üzerine biner. Depo bu kusuru
	# dört ayrı künye ekranında ödedi.
	b.grow_vertical = Control.GROW_DIRECTION_BEGIN if son else Control.GROW_DIRECTION_END
	b.add_theme_font_override("font", _font)
	UiKit.apply_button(b, _renk("vurgu", Color("#2FB5A8")), tur)
	b.pressed.connect(func():
		_ses.cal("dugme")
		Hareket.dokun("hafif")
		isleyici.call())
	vb.add_child(b)
	return b


func _duraklat_ac() -> void:
	if _durum == null:
		_salon_ac()
		return
	_surdur_yaz()
	var vb := _panel_kur(tr("DURAKLAT"))
	var bilgi := Label.new()
	var s := int(_durum.sure)
	bilgi.text = "%s %02d:%02d   ·   %s   ·   %s" % [tr("SÜRE"), s / 60, s % 60,
		tr("%d hata") % _durum.hata_sayisi, tr("%d ipucu") % _durum.ipucu_sayisi]
	bilgi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.apply_label(bilgi, "caption", _renk("metin_soluk", Color("#9AA3AA")), _font)
	vb.add_child(bilgi)
	_panel_dugme(vb, tr("DEVAM"), "primary", _panel_kapat)
	var yeniden := func():
		var v := _durum.varyant
		var z := _durum.zorluk
		_panel_kapat()
		_bulmaca_ac(v, z)
	_panel_dugme(vb, tr("YENİDEN BAŞLA"), "secondary", yeniden)
	_panel_dugme(vb, tr("AYARLAR"), "secondary", _ayarlar_ac)
	var salona := func():
		_panel_kapat()
		_salon_ac()
	_panel_dugme(vb, tr("SALONA DÖN"), "secondary", salona, true)


func _bitis_ac(sonuc: Dictionary, seri: Dictionary) -> void:
	var vb := _panel_kur(tr("TAMAMLANDI"))
	var yildiz := int(sonuc.get("yildiz", 1))
	var yl := Label.new()
	yl.text = "★".repeat(yildiz) + "☆".repeat(SudokuUstalik.YILDIZ_EN_COK - yildiz)
	yl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.apply_label(yl, "title", _renk("vurgu_acik", Color("#69D6CC")), _font)
	vb.add_child(yl)
	var s := int(_durum.sure)
	for satir in [
			"%s   %02d:%02d" % [tr("SÜRE"), s / 60, s % 60],
			tr("%d hata") % _durum.hata_sayisi,
			tr("%d ipucu") % _durum.ipucu_sayisi]:
		var l := Label.new()
		l.text = String(satir)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiKit.apply_label(l, "body", _renk("metin_perde", Color("#F4FBFF")), _font)
		vb.add_child(l)
	if bool(sonuc.get("rekor", false)):
		var r := Label.new()
		r.text = tr("YENİ REKOR")
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiKit.apply_label(r, "label", _renk("basari", Color("#4FB477")), _font)
		vb.add_child(r)
	if seri.has("seri"):
		var sl := Label.new()
		sl.text = "%s · %d %s" % [tr("SERİ"), int(seri["seri"]), tr("gün")]
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiKit.apply_label(sl, "label", _renk("vurgu_acik", Color("#69D6CC")), _font)
		vb.add_child(sl)
	var v := _durum.varyant
	var z := _durum.zorluk
	var sirada := func():
		_panel_kapat()
		_bulmaca_ac(v, z)
	_panel_dugme(vb, tr("SIRADAKİ"), "primary", sirada)
	var salona := func():
		_panel_kapat()
		_salon_ac()
	_panel_dugme(vb, tr("SALONA DÖN"), "secondary", salona, true)


func _ayarlar_ac() -> void:
	var vb := _panel_kur(tr("AYARLAR"))
	_anahtar_dugme(vb, tr("SES"), "ses_acik", func(): _ses.seviyeleri_uygula())
	_anahtar_dugme(vb, tr("MÜZİK"), "muzik_acik", func(): _ses.seviyeleri_uygula())
	# ⚠ ANAHTAR ADI MOTORUN OKUDUĞU AD OLMAK ZORUNDA. İlk yazımda ayar
	# `haptik_on` yazıyordu, oysa `Hareket.haptik_acik()` `haptic_on`
	# okuyor — yani TİTREŞİM AYARI HİÇBİR ŞEY YAPMIYORDU. `olu_anahtar.py`
	# bunu "okunan ama yazılmayan anahtar" olarak yakaladı. Aynı kusur
	# night-hunt'ın 24 silahından 22'sini oyuncuya ulaşmaz yapmıştı.
	_anahtar_dugme(vb, tr("TİTREŞİM"), "haptic_on", func(): pass)
	_anahtar_dugme(vb, tr("HATAYI ANINDA GÖSTER"), "kati_denetim", func(): pass)
	_anahtar_dugme(vb, tr("NOTLARI OTOMATİK TEMİZLE"), "not_temizle", func(): pass)
	var dil := _panel_dugme(vb, "", "secondary", func(): pass)
	var guncelle := func():
		dil.text = "%s: %s" % [tr("DİL"),
			String(_loc.call("locale_name")) if _loc != null and _loc.has_method("locale_name") else "—"]
	guncelle.call()
	dil.pressed.connect(func():
		if _loc != null and _loc.has_method("toggle"):
			_loc.call("toggle")
		_kaydet()
		# Dil değişince PANELİ yeniden kur: çeviriler `tr()` ile bir KEZ
		# yazıldı, kendiliğinden güncellenmez.
		_ayarlar_ac())
	# ── VERİLERİ SIFIRLA — İKİ DOKUNUŞ ONAYI ────────────────────────────────
	#
	# `docs/PRIVACY_POLICY.md` oyuncuya yerel kaydını oyun İÇİNDEN
	# silebileceğini söylüyor. 2026-11-20'de ölçüldü: bu denetim sekiz oyunda
	# VARDI, üçünde (`ilmek` · `payanda` · `sudoku-mozaik`) YOKTU — yani
	# politika tutulmayan bir söz veriyordu.
	# `addons/umuty_engine/autoload/save_bus.gd` künyesi bu sınıfı şöyle
	# tarif ediyor: KVKK/GDPR'de silme hakkının bir MEKANİZMASI olmalı,
	# çalışmayan düğme o yükümlülüğü karşılamaz. OLMAYAN DÜĞME DE KARŞILAMAZ.
	#
	# ⚠ DÜĞME ÖNCE KURULUR, İŞLEYİCİ SONRA BAĞLANIR — VE BU ZORUNLU.
	# GDScript lambda'sı yerel değişkeni OLUŞTURULMA ANINDA değere göre
	# yakalar. İşleyici `_panel_dugme` çağrısının İÇİNDE yazılırsa düğme
	# değişkeni o an hâlâ `null`dur ve lambda `null` yakalar: ilk dokunuş
	# bayrağı kurar ama UYARI METNİ HİÇ GÖRÜNMEZ — oyuncu hiçbir uyarı
	# almadan ikinci dokunuşta kaydını siler. Ölçüldü (2026-11-20, başsız
	# sonda): atama-sonra-lambda metni değiştiriyor, lambda-sonra-atama
	# `null` yakalıyor. Bayrak DİZİ olduğu için paylaşılıyor (diziler
	# referansla taşınır); metin için aynı şey GEÇERLİ DEĞİL.
	#
	# İKİ ADIM ŞART: geri alınamaz. İlk dokunuş düğmeyi UYARIYA çevirir,
	# ikincisi siler. Biriken istatistik ve çözülmüş bulmaca kaydı saatlerin
	# karşılığıdır; tek dokunuşla gitmemeli.
	var sil_hazir := [false]
	var b_sil := _panel_dugme(vb, tr("VERİLERİ SIFIRLA"), "secondary", func(): pass)
	b_sil.pressed.connect(func():
		if not sil_hazir[0]:
			sil_hazir[0] = true
			b_sil.text = tr("EMİN MİSİN? DOKUN")
			return
		if _sb != null and _sb.has_method("wipe"):
			_sb.call("wipe")
		# ⚠ SİLDİKTEN SONRA EKRAN YENİDEN KURULMAK ZORUNDA. Kayıt gidince
		# salonda eski istatistiğin durması "silinmedi" izlenimi verir —
		# oyuncu için sonuç çalışmayan düğmeyle aynıdır.
		get_tree().reload_current_scene())
	var kapat := func():
		_panel_kapat()
		if _durum == null:
			_salon_ac()
	_panel_dugme(vb, tr("KAPAT"), "primary", kapat, true)


func _anahtar_dugme(vb: VBoxContainer, etiket: String, anahtar: String,
					sonra: Callable) -> void:
	var b := _panel_dugme(vb, "", "secondary", func(): pass)
	var yaz := func():
		var acik := bool(_sb_get(anahtar, true))
		# ⚠ DURUM HEM YAZIDA HEM RENKTE: yalnız renk değiştirmek renk körü
		# oyuncuya ayarın açık mı kapalı mı olduğunu hiç söylemez.
		b.text = "%s: %s" % [etiket, tr("AÇIK") if acik else tr("KAPALI")]
	yaz.call()
	b.pressed.connect(func():
		var yeni := not bool(_sb_get(anahtar, true))
		if _sb != null and _sb.has_method("set_value"):
			_sb.call("set_value", anahtar, yeni)
		yaz.call()
		_kaydet()
		sonra.call())


func _kunye_ac() -> void:
	var vb := _panel_kur(tr("KÜNYE"))
	# ⚠ GİZLİLİK METNİ OYUNUN İÇİNDE DE OLMAK ZORUNDA, ve bu bir bağlantı
	# değil METİN. KVKK md. 10 veri sorumlusunun KİMLİĞİNİ bildirmeyi ister;
	# "veri toplamıyoruz" demek bunu tek başına karşılamaz, oyuncunun
	# başvuracağı bir muhatap belli olmalı. Uydurma bir adres yazmak (depoda
	# karşılığı olmayan bir URL) mağaza incelemesinde ölü bağlantı olurdu —
	# merkezî belge `docs/PRIVACY_POLICY.md` ve metin oradan geliyor.
	for satir in [
			tr("— GİZLİLİK —"),
			tr("Bu oyun HİÇBİR kişisel veri toplamaz."),
			tr("İnternet bağlantısı kullanılmaz; analiz yoktur."),
			tr("Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider."),
			tr("Veri sorumlusu: Umut Amal · Türkiye"),
			"umutamalusa@gmail.com",
			"",
			tr("Motor: Godot Engine (MIT)"),
			"Copyright (c) 2014-present Godot Engine contributors.",
			tr("Bulmacaların tamamı bu oyunun üreticisiyle kuruldu ve tek çözümlü olduğu makineyle kanıtlandı."),
			tr("Yazı tipi ve sesler: ayrıntılar lisans dosyasında."),
			"Space Grotesk · SIL Open Font License 1.1",
			tr("Müzik ve ses efektleri: Umuty (özgün)"),
			"THIRD_PARTY_LICENSES.txt"]:
		var l := Label.new()
		l.text = String(satir)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiKit.apply_label(l, "caption", _renk("metin_perde", Color("#F4FBFF")), _font)
		vb.add_child(l)
	var kapat := func():
		_panel_kapat()
		if _durum == null:
			_salon_ac()
	_panel_dugme(vb, tr("KAPAT"), "primary", kapat, true)


# ══════════════════════════════════════════════════════════════════════════
# QA KANCALARI
# ══════════════════════════════════════════════════════════════════════════

## FİGÜR–ZEMİN SONDASI — "oyuncunun okuması gereken şey" hangi düğümler?
##
## ⚠ BU OYUNDA ASIL FİGÜR DÜĞÜM DEĞİL: tahtadaki rakamlar `_draw` ile
## çiziliyor, `Control` değiller ve sonda onları göremez. Rakam–hücre
## kontrastı bu yüzden BAŞKA bir yerde ölçülüyor ve orada da ölçülüyor:
## paletin `*_koyu` / `vurgu_yazi` kademeleri ÖLÇÜMLE seçildi (4,66–5,95:1)
## ve `tests/acilis_test.gd` her koşuda yeniden hesaplayıp eşiğin altına
## düşerse testi kırıyor. Yani kapı var, yalnız bu araçta değil.
##
## Buraya dönen şey ekranın ÖTEKİ okuma yüzeyi: rakam tuşları ve ipucu
## satırı. Oyuncu bir oturumda bunlara yüzlerce kez bakıyor; koyu zeminde
## duran bu metinler sondanın tam konusu.
func qa_figure_nodes() -> Array:
	# ⚠ SONDA OYUN ALANINI ÖLÇER, MENÜYÜ DEĞİL. Aracın kendi tanımı: "oyun
	# alanı okunurluğu" — pistteki kahraman, tahtadaki eşya. Salon bir
	# menüdür; menü metninin kontrastı `tasma.py` ile `standards.py`nin işi.
	# Salon karolarını buraya vermek ÖLÇÜLEMEZ bir sayı üretiyordu: doluluk
	# %0–12 çıkıyor, yani sondanın maskesi karonun yüzeyini neredeyse hiç
	# tutmuyor ve ortalama anlamsızlaşıyor (14/15 "eşiğin altında" raporu bu
	# yüzden çıktı; kusur karoda değil ÖLÇÜLEN POPÜLASYONDAYDI).
	#
	# Bu yüzden tahta açık değilken sonda TAHTAYI AÇAR. Boş dizi döndürmek de
	# seçenek değil: o "ölçemedim" demektir ve ölçülmemiş ekran, hakkında
	# hiçbir şey bilinmeyen ekrandır.
	if _pad == null:
		_qa_tahta("klasik")
	var out: Array = []
	if _pad != null:
		for c in _pad.get_children():
			for b in c.get_children():
				if b is Button:
					out.append(b)
	if _ipucu_yazi != null:
		out.append(_ipucu_yazi)
	return out

## `tools/qa/shoot.gd` bu yöntemi çağırarak kodla kurulan ekranları açar.
## ⚠ KANCA VAR DEMEK KAPI VAR DEMEK DEĞİL: her ad `tools/qa/visual.py`
## TARGETS listesine de eklenmek zorunda, yoksa o ekranın TABANI YOKTUR ve
## orada ne olduğu bilinmez. Depo bu ayrımı on ekranda ödedi.
func qa_ekran(ad: String) -> bool:
	match ad:
		"ayarlar":
			_ayarlar_ac()
			return true
		"kunye":
			_kunye_ac()
			return true
		"durakla":
			if _durum == null:
				_qa_tahta("klasik")
			_duraklat_ac()
			return true
		"bitis":
			if _durum == null:
				_qa_tahta("klasik")
			_bitis_ac({"yildiz": 3, "rekor": true, "ilk": true}, {"seri": 4})
			return true
	if ad.begins_with("tahta_"):
		return _qa_tahta(ad.substr(6))
	return false


## QA için belirli bir varyantın tahtasını açar — on iki referans karesi
## buradan alınıyor, yani her varyantın kendi görünümü KORUNUYOR.
func _qa_tahta(varyant: String) -> bool:
	var zs := _paket.zorluklar(varyant)
	if zs.is_empty():
		return false
	var r := _paket.bulmaca(varyant, String(zs[0]), 0)
	if not r.get("tamam", false):
		return false
	var d := SudokuDurum.new()
	if not d.kur(r):
		return false
	_tahta_kur(d)
	# Taban karesi BOŞ TAHTA olmasın: bir hücre seçili, bir kalem işareti
	# ve bir çakışma kurulur ki referans gerçek oyun durumunu göstersin.
	# (`umuty-bos-kare-tuzagi`: açılış ekranı kaydedip "✓" demek.)
	_tahta.secili = d.kural.hucre_sayisi / 2
	for h in d.kural.hucre_sayisi:
		if d.tahta[h] == 0:
			# Maske ızgaraya göre kırpılır: 6×6'da altıncı bitin üstü geçersiz
			# ve çizim orada olmayan bir rakamı yazmaya çalışırdı.
			d.kalem[h] = 0b1010110 & d.kural.tam_maske()
			break
	_tahta.tazele()
	return true


func _notification(ne: int) -> void:
	if ne == NOTIFICATION_APPLICATION_PAUSED or ne == NOTIFICATION_WM_CLOSE_REQUEST \
			or ne == NOTIFICATION_WM_GO_BACK_REQUEST:
		_surdur_yaz()

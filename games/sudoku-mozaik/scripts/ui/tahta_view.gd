class_name SudokuTahtaView
extends Control
## TAHTA — oyunun bakılan yüzü.
##
## ═══════════════════════════════════════════════════════════════════════════
## ÇİZİM SIRASI BİR KARAR, RASTGELE DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
##   1. plaka            — koyu gecede duran aydınlık yüzey
##   2. mozaik derzleri  — varyantın parmak izi (çok soluk, 1 çizim çağrısı)
##   3. bölge boyaması   — alternasyon; jigsaw sınırı boyamayla da okunur
##   4. ek bölgeler      — köşegen / hiper / merkez boyaması
##   5. vurgular         — seçili hücre, aynı satır/sütun/bölge, aynı rakam
##   6. ek kısıt çizimi  — kafes · termo · ardışık · parite · sandviç
##   7. ızgara           — hücre ince, BÖLGE SINIRI kalın
##   8. rakamlar         — verilmiş koyu · oyuncu vurgulu · çakışan tehlikeli
##   9. kalem işaretleri
##  10. animasyonlar     — yerleşme, sarsıntı, grup süpürmesi, bitiş dalgası
##
## ⚠ VURGU RAKAMLARIN ALTINDA. Üstünde çizmek metin kontrastını düşürür ve
## `tasma.py`/`figureground.py` kapılarını kırmızıya çeker; depo bu hatayı
## daha önce bir kez ödedi (`umuty-gorsel-katman-kapi-sirasi`).
##
## ⚠ KIRMIZI-YEŞİL TEK BAŞINA ANLAM TAŞIMAZ. Çakışan hücre hem renk hem
## BİÇİM alır (köşe çentiği); tamamlanan grup hem renk hem HAREKET alır
## (süpürme). Renk körlüğü bir uç durum değil, ölçülebilir bir kitle.

signal hucre_secildi(hucre: int)
signal hucre_cift_dokundu(hucre: int)

const CIZGI_INCE := 1.0
const CIZGI_KALIN := 3.5
const CERCEVE := 4.0
## Sandviç ipuçları ızgaranın DIŞINDA durur; o varyantta sol ve üstte
## hücre genişliğinin bu katı kadar oluk ayrılır.
const SANDVIC_OLUK := 0.82
## Panonun ızgaradan taşma payı ve gölgenin panodan taşma payı (hücre birimi).
## İkisi `_izgara_rect` ve `_yuzey_tazele` tarafından AYNI kaynaktan okunur;
## ayrı yazılsa biri değişince öteki unutulur ve pano yine kesilir.
const PLAKA_PAY := 0.20
const GOLGE_PAY := 0.55
const KALEM_SUTUN := {6: 3, 9: 3, 16: 4}

var durum: SudokuDurum
var secili := -1
var kalem_kipi := false
## Aynı rakamı vurgula (çift dokunuşla açılır/kapanır).
var vurgulu_rakam := 0

var _font: Font
var _p                      # Palet kaynağı (tipsiz: addons sınıfı)
var _vurgu := Color("#2FB5A8")
## Vurgu tonunun YAZI kademesi — oyuncu rakamı bununla yazılır.
var _vurgu_yazi := Color("#116A62")
var _bolge_ton := PackedInt32Array()
var _derz := PackedVector2Array()
var _cakisma := PackedInt32Array()
## hücre → kalan pop süresi
var _pop := {}
## hücre → kalan sarsıntı süresi
var _sars := {}
## grup indeksi → süpürme ilerlemesi 0..1
var _supurme := {}
var _bitis := 0.0
var _son_dokunma := 0.0
var _son_hucre := -1
## Yuvarlatılmış kutu önbelleği (renk|yarıçap → StyleBoxFlat).
var _yuv_onbellek: Dictionary = {}
## Kafes toplamının yazıldığı hücreler — kalem işareti orada aşağı kayar.
var _kafes_basi: Dictionary = {}

## ── ÇİNİ YÜZEY ───────────────────────────────────────────────────────────
## Pano, derz, kabartma karo, oyuk hücre, vurgu ve seçim halkası TEK çizim
## çağrısında bir gölgelendiriciden geliyor (`shaders/mozaik_yuzey.gdshader`).
## `show_behind_parent` ile bu düğüm EBEVEYNİN `_draw()`İNDEN ÖNCE çiziliyor;
## yani rakamlar ve süslemeler yüzeyin ÜSTÜNDE kalıyor. Bu satır olmadan
## çocuk düğüm her şeyin üstüne biner ve tahta bomboş görünür.
const YUZEY_GOLGE_PAY := 0.055      ## gölgenin taşabilmesi için dış pay (UV)
var _yuzey: ColorRect
var _yuzey_mat: ShaderMaterial
var _durum_doku: ImageTexture
var _durum_im: Image


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	_yuzey = ColorRect.new()
	_yuzey.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_yuzey.show_behind_parent = true
	_yuzey.color = Color(1, 1, 1, 1)
	add_child(_yuzey)
	if ResourceLoader.exists("res://shaders/mozaik_yuzey.gdshader"):
		_yuzey_mat = ShaderMaterial.new()
		_yuzey_mat.shader = load("res://shaders/mozaik_yuzey.gdshader")
		_yuzey.material = _yuzey_mat
	else:
		# Gölgelendirici yoksa yüzey GÖRÜNMEZ olur, oyun yine oynanır ama
		# bunu sessizce geçmek "çalışıyor" sanılmasına yol açar.
		push_warning("mozaik_yuzey.gdshader yok — çini yüzey çizilmiyor")
		_yuzey.visible = false


## `palet` Palet kaynağı (ya da null), `font` tahta yazı tipi.
func kur(d: SudokuDurum, palet, font: Font) -> void:
	durum = d
	_p = palet
	_font = font if font != null else ThemeDB.fallback_font
	_vurgu = Mozaik.vurgu(d.varyant, _renk("vurgu", Color("#2FB5A8")))
	# Varyantın ton kaydırması YAZI kademesine de uygulanır — yoksa oyuncu
	# rakamı tüm varyantlarda aynı renkte kalır ve kimlik yarım görünür.
	_vurgu_yazi = Mozaik.vurgu(d.varyant, _renk("vurgu_yazi", Color("#116A62")))
	_bolge_ton = Mozaik.bolge_tonlari(d.kural)
	# ⚠ KAFES TOPLAMI OLAN HÜCREDE KALEM AŞAĞI KAYAR. Toplam hücrenin sol
	# üst köşesinde, kalem ızgarası da sol üstten başlıyordu: killer
	# tahtasında ikisi ÜST ÜSTE binmişti (ekran görüntüsünde "18" ile
	# "2 3" iç içe). İkisi de oyuncunun okuması gereken bilgi.
	_kafes_basi.clear()
	for kf in d.kural.kafesler:
		var hc: PackedInt32Array = kf["hucreler"]
		var ilk := hc[0]
		for h2 in hc:
			if h2 < ilk:
				ilk = h2
		_kafes_basi[ilk] = true
	_derz = Mozaik.derzler(Mozaik.desen_no(d.varyant), d.tohum)
	secili = -1
	vurgulu_rakam = 0
	_pop.clear()
	_sars.clear()
	_supurme.clear()
	_bitis = 0.0
	tazele()


func tazele() -> void:
	if durum != null:
		_cakisma = durum.cakismalar()
	_yuzey_tazele()
	queue_redraw()


## Durum dokusunu yeniden kurar ve gölgelendirici alanlarını yazar.
## ⚠ Doku NxN — 9×9'da 81 piksel. Her hamlede yeniden kurmak bedava sayılır;
## alternatifi 81 düğümü tek tek güncellemekti.
func _yuzey_tazele() -> void:
	if durum == null or _yuzey == null or _yuzey_mat == null:
		return
	var k := durum.kural
	var n := k.n
	if _durum_im == null or _durum_im.get_width() != n:
		_durum_im = Image.create(n, n, false, Image.FORMAT_RGBA8)
		_durum_doku = ImageTexture.create_from_image(_durum_im)
	for h in k.hucre_sayisi:
		var v := durum.tahta[h]
		var r := 0.0
		if v != 0:
			if _cakisma.size() == k.hucre_sayisi and _cakisma[h] == 1:
				r = 1.0
			elif durum.verilmis(h):
				r = 0.33
			else:
				r = 0.66
		var g := 0.0
		if h == secili:
			g = 1.0
		elif secili >= 0 and _ayni_hat(h, secili):
			g = 0.5
		var b := 1.0 if (vurgulu_rakam > 0 and v == vurgulu_rakam) else 0.0
		var a := 0.0
		for gi in _supurme.keys():
			var ilerleme := clampf(float(_supurme[gi]), 0.0, 1.0)
			var liste: PackedInt32Array = k.gruplar[int(gi)]
			var idx := -1
			for j in liste.size():
				if liste[j] == h:
					idx = j
					break
			if idx < 0:
				continue
			var payda := float(maxi(liste.size() - 1, 1))
			var yakin := 1.0 - clampf(absf(float(idx) / payda - ilerleme) * 3.0, 0.0, 1.0)
			a = maxf(a, yakin)
		_durum_im.set_pixel(h % n, h / n, Color(r, g, b, a))
	_durum_doku.update(_durum_im)

	var gr := _izgara_rect()
	var b_px := _hucre_boy()
	# Pano, ızgaradan bir miktar taşar; yüzey düğümü panodan da taşar ki
	# GÖLGE sığsın (gölge dikdörtgenin dışına çizilemez).
	var pano := gr.grow(b_px * PLAKA_PAY)
	var dis := pano.grow(b_px * GOLGE_PAY)
	_yuzey.position = dis.position
	_yuzey.size = dis.size
	var bs := dis.size
	if bs.x <= 0.0 or bs.y <= 0.0:
		return
	_yuzey_mat.set_shader_parameter("n", float(n))
	_yuzey_mat.set_shader_parameter("durum", _durum_doku)
	_yuzey_mat.set_shader_parameter("hucre_px", b_px)
	_yuzey_mat.set_shader_parameter("pano_min",
		(pano.position - dis.position) / bs)
	_yuzey_mat.set_shader_parameter("pano_boy", pano.size / bs)
	_yuzey_mat.set_shader_parameter("izgara_min",
		(gr.position - dis.position) / bs)
	_yuzey_mat.set_shader_parameter("izgara_boy", gr.size / bs)
	_yuzey_mat.set_shader_parameter("koseler", (b_px * 0.30) / maxf(bs.x, 1.0))
	# ── YATAK KOYU, KARO AÇIK ────────────────────────────────────────
	# Karo rengi panodan TÜRETİLMİYOR artık. Türetildiğinde pano, derz
	# ve karo birbirinden yüzde birkaç farklı oluyordu ve tahta tek bir
	# beyaz levha gibi okunuyordu. Gerekçenin tamamı gölgelendiricinin
	# başında.
	var _panel := _renk("panel", Color("#D8DEE2"))
	var _yatak := _renk("kenar", Color("#666A6D"))
	_yuzey_mat.set_shader_parameter("pano_ust", _yatak.darkened(0.06))
	_yuzey_mat.set_shader_parameter("pano_alt", _yatak.darkened(0.24))
	_yuzey_mat.set_shader_parameter("karo_ust", _panel.lightened(0.10))
	_yuzey_mat.set_shader_parameter("karo_alt", _panel.darkened(0.11))
	_yuzey_mat.set_shader_parameter("derz_renk", _renk("metin", Color("#16202B")).lerp(_yatak, 0.30))
	# ⚠ OYUK AÇIK KALIR. Koyulaştırmak kalem işaretlerini eşiğin altına
	# düşürüyor; ayrım değerde değil gölgede (gölgelendiricide).
	_yuzey_mat.set_shader_parameter("oyuk_renk", _panel.darkened(0.09))
	_yuzey_mat.set_shader_parameter("aksan", _vurgu)
	_yuzey_mat.set_shader_parameter("tehlike", _renk("tehlike", Color("#E2574C")))
	_yuzey_mat.set_shader_parameter("basari", _renk("basari", Color("#4FB477")))


func _renk(rol: String, yedek: Color) -> Color:
	if _p != null and _p.has_method("al"):
		var c = _p.call("al", rol)
		if c is Color:
			return c
	return yedek


# ── GEOMETRİ ─────────────────────────────────────────────────────────────

## Izgaranın çizildiği kare — oluk ve çerçeve payı düşülmüş.
func _izgara_rect() -> Rect2:
	if durum == null:
		return Rect2()
	var n := durum.kural.n
	var oluk := SANDVIC_OLUK if durum.kural.sandvicli_mi() else 0.0
	# ⚠ PANO VE GÖLGE DE YER KAPLAR. İlk yazımda ızgara denetimin tamamına
	# yayılıyordu; pano ızgaradan 0,20 hücre, gölge ondan 0,55 hücre daha
	# taşıyor ve ikisi de ekranın DIŞINA düşüyordu — panonun yuvarlatılmış
	# köşeleri sol ve sağda kesiliyordu. Kenar payı hücre biriminde ayrılır.
	var kenar_pay := (PLAKA_PAY + GOLGE_PAY) * 2.0
	var birim := minf(size.x / (n + oluk + kenar_pay),
					  size.y / (n + oluk + kenar_pay))
	var tam := birim * (n + oluk + kenar_pay)
	var o := Vector2((size.x - tam) * 0.5, (size.y - tam) * 0.5)
	var bas := o + Vector2(birim * (oluk + kenar_pay * 0.5),
						   birim * (oluk + kenar_pay * 0.5))
	return Rect2(bas, Vector2(birim * n, birim * n))


func _hucre_boy() -> float:
	if durum == null:
		return 0.0
	return _izgara_rect().size.x / float(durum.kural.n)


func hucre_rect(h: int) -> Rect2:
	var g := _izgara_rect()
	var b := _hucre_boy()
	var n := durum.kural.n
	return Rect2(g.position + Vector2((h % n) * b, (h / n) * b), Vector2(b, b))


func _hucre_at(pos: Vector2) -> int:
	if durum == null:
		return -1
	var g := _izgara_rect()
	if not g.has_point(pos):
		return -1
	var b := _hucre_boy()
	var t := int((pos.x - g.position.x) / b)
	var s := int((pos.y - g.position.y) / b)
	var n := durum.kural.n
	if s < 0 or s >= n or t < 0 or t >= n:
		return -1
	return s * n + t


# ── GİRDİ ────────────────────────────────────────────────────────────────

func _gui_input(e: InputEvent) -> void:
	if durum == null:
		return
	var basti := false
	var p := Vector2.ZERO
	if e is InputEventScreenTouch and (e as InputEventScreenTouch).pressed:
		basti = true
		p = (e as InputEventScreenTouch).position
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
			and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		basti = true
		p = (e as InputEventMouseButton).position
	if not basti:
		return
	var h := _hucre_at(p)
	if h < 0:
		return
	accept_event()
	var simdi := Time.get_ticks_msec() / 1000.0
	# ÇİFT DOKUNUŞ: aynı hücreye 0,32 sn içinde. Eşik ölçülmüş bir takas —
	# daha kısası kaçırılır, daha uzunu iki ayrı seçimi birleştirir.
	if h == _son_hucre and simdi - _son_dokunma < 0.32:
		_son_dokunma = 0.0
		hucre_cift_dokundu.emit(h)
	else:
		_son_dokunma = simdi
		_son_hucre = h
		secili = h
		hucre_secildi.emit(h)
	queue_redraw()


# ── ANİMASYON ────────────────────────────────────────────────────────────

func pop(h: int) -> void:
	_pop[h] = 0.22


func sars(h: int) -> void:
	_sars[h] = 0.30


func supur(gruplar: Array) -> void:
	for g in gruplar:
		_supurme[int(g)] = 0.0


func bitis_dalgasi() -> void:
	_bitis = 0.001


func _process(dt: float) -> void:
	var canli := false
	for h in _pop.keys():
		_pop[h] = float(_pop[h]) - dt
		if float(_pop[h]) <= 0.0:
			_pop.erase(h)
		canli = true
	for h2 in _sars.keys():
		_sars[h2] = float(_sars[h2]) - dt
		if float(_sars[h2]) <= 0.0:
			_sars.erase(h2)
		canli = true
	for g in _supurme.keys():
		_supurme[g] = float(_supurme[g]) + dt / 0.45
		if float(_supurme[g]) >= 1.0:
			_supurme.erase(g)
		canli = true
	if _bitis > 0.0:
		_bitis += dt / 1.30
		if _bitis >= 1.0:
			_bitis = 0.0
		canli = true
	if canli:
		queue_redraw()


# ── ÇİZİM ────────────────────────────────────────────────────────────────

func _draw() -> void:
	if durum == null or durum.kural == null:
		return
	# ⚠ YÜZEY GEOMETRİSİ BURADA KURULUR, `kur()` İÇİNDE DEĞİL.
	# `kur()` denetim ağaca eklenmeden/yerleşim yapılmadan önce çağrılıyor;
	# o anda `size` sıfır, dolayısıyla `_izgara_rect()` de sıfır. Yüzey
	# dikdörtgeni sıfır boyla kuruluyor ve EKRANDA HİÇBİR ŞEY ÇIKMIYORDU —
	# üstelik sessizce: rakamlar da koyu mürekkeple siyah zemine çizildiği
	# için tahta tamamen boş görünüyordu. `_draw()` yerleşimden SONRA
	# çalışır; 81 piksellik doku güncellemesi burada bedava sayılır.
	_yuzey_tazele()
	var k := durum.kural
	var g := _izgara_rect()
	var b := _hucre_boy()
	var yuzey := _renk("panel", Color("#E8EEF2"))
	var metin := _renk("metin", Color("#16202B"))
	var kenar := _renk("kenar", Color("#9FB3BF"))
	# ⚠ DOLGU ROLÜ ≠ YAZI ROLÜ. `tehlike`/`basari` k500 tonları hücre DOLGUSU
	# için doğru; aynı tonla RAKAM yazmak kontrastı 2,6:1'e düşürüyor
	# (ölçüldü). Paletteki `*_koyu` eşleri yazı için var.
	var tehlike := _renk("tehlike", Color("#E2574C"))
	var tehlike_yazi := _renk("tehlike_koyu", Color("#9A332B"))
	var basari := _renk("basari", Color("#4FB477"))

	# ── 1–5. KATMANLAR ARTIK GÖLGELENDİRİCİDE ────────────────────────────
	# Plaka, mozaik derzi, bölge boyaması, vurgular ve seçim halkası
	# `shaders/mozaik_yuzey.gdshader` içinde TEK çizim çağrısında çiziliyor
	# (`_yuzey`, `show_behind_parent`). Burada yeniden çizmek hem çift
	# katman hem bütçe israfı olurdu.
	#
	# NEDEN TAŞINDI: düz `draw_rect` katmanlarıyla kurulan yüzeyin ekranda
	# karşılığı DÜZ GRİ BİR DİKDÖRTGENDİ — malzeme yok, derinlik yok, ışık
	# yok. Sahibin "görseller berbat" demesinin ölçülebilir karşılığı tam
	# buydu. Gölgelendirici panoya kalınlık, karolara kabartma ve sır,
	# boş hücreye oyuk, seçime parlayan halka veriyor.

	# 6 — EK KISIT ÇİZİMİ
	_ciz_parite(k, b, metin)
	_ciz_kafes(k, b, metin)
	_ciz_termo(k, b)
	_ciz_ardisik(k, b, metin)
	_ciz_sandvic(k, g, b, metin)

	# 7 — BÖLGE SINIRLARI
	# Hücre derzi ARTIK GÖLGELENDİRİCİDE (karolar panoya gömülü çiziliyor,
	# aralarındaki boşluk derzin kendisi). Burada yalnız BÖLGE sınırı kalın
	# çizgiyle vurgulanıyor — jigsaw'ın düzensiz bölgeleri ancak böyle okunur.
	# ⚠ BÖLGE SINIRI AÇIK RENK. Harç koyulaşınca (gölgelendirici
	# künyesine bak) koyu mürekkeple çizilen sınır görünmez oldu —
	# jigsaw'ın düzensiz bölgeleri okunamaz hâle gelmişti. Sınır artık
	# karo rengiyle çiziliyor: koyu harcın üstünde açık bir derz.
	var kalin := Color(yuzey.r, yuzey.g, yuzey.b, 0.72)
	var n := k.n
	# Bölge sınırları: iki komşunun bölgesi farklıysa o kenar kalın.
	# ⚠ Hücre bazlı, kutu bazlı DEĞİL — jigsaw'da kutu diye bir şey yok.
	for h5 in k.hucre_sayisi:
		var s := h5 / n
		var t2 := h5 % n
		var r2 := hucre_rect(h5)
		if t2 + 1 < n and not k.ayni_bolge(h5, h5 + 1):
			draw_line(Vector2(r2.end.x, r2.position.y), Vector2(r2.end.x, r2.end.y),
					  kalin, CIZGI_KALIN)
		if s + 1 < n and not k.ayni_bolge(h5, h5 + n):
			draw_line(Vector2(r2.position.x, r2.end.y), Vector2(r2.end.x, r2.end.y),
					  kalin, CIZGI_KALIN)
	draw_rect(g, kalin, false, CERCEVE)

	# 8 — RAKAMLAR + 9 — KALEM
	var punto := int(b * 0.56)
	var kalem_punto := int(b * 0.24)
	for h6 in k.hucre_sayisi:
		var v := durum.tahta[h6]
		var r3 := hucre_rect(h6)
		var kay := Vector2.ZERO
		if _sars.has(h6):
			var f := float(_sars[h6]) / 0.30
			kay.x = sin(f * TAU * 3.0) * b * 0.07 * f
		if v == 0:
			_ciz_kalem(h6, r3, kalem_punto, metin)
			continue
		var olcek := 1.0
		if _pop.has(h6):
			var fp := float(_pop[h6]) / 0.22
			olcek = 1.0 + 0.22 * fp * fp
		var renk := metin
		if _cakisma.size() == k.hucre_sayisi and _cakisma[h6] == 1:
			renk = tehlike_yazi
			# BİÇİM de taşır: köşe çentiği
			var c := r3.position + Vector2(r3.size.x - b * 0.06, b * 0.06)
			draw_colored_polygon(PackedVector2Array([
				c, c + Vector2(-b * 0.20, 0), c + Vector2(0, b * 0.20)]), tehlike)
		elif not durum.verilmis(h6):
			renk = _vurgu_yazi
		_ciz_rakam(v, r3.get_center() + kay, int(punto * olcek), renk,
				   durum.verilmis(h6))

	# 10 — BİTİŞ DALGASI
	if _bitis > 0.0:
		var m := g.get_center()
		var en_uzak := g.size.length() * 0.5
		var yaricap := _bitis * en_uzak * 1.15
		for h7 in k.hucre_sayisi:
			var d := hucre_rect(h7).get_center().distance_to(m)
			var yakin := 1.0 - clampf(absf(d - yaricap) / (b * 1.6), 0.0, 1.0)
			if yakin > 0.0:
				draw_rect(hucre_rect(h7),
						  Color(_vurgu.r, _vurgu.g, _vurgu.b, 0.55 * yakin), true)


func _ayni_hat(a: int, b2: int) -> bool:
	var k := durum.kural
	for gi in k.hucre_gruplari[a]:
		if gi >= k.bolge_son:
			continue           # ek bölgeler vurguya girmez — ekran kalabalıklaşır
		for h in k.gruplar[gi]:
			if h == b2:
				return true
	return false


## 16×16'da rakam yerine harf: 10→A … 16→G. İki haneli sayı hücreye sığmaz
## ve okunurluğu bozar (ölçülen: 16 px altına düşüyordu).
static func etiket(d: int) -> String:
	if d <= 9:
		return str(d)
	return char("A".unicode_at(0) + d - 10)


## METNİ MERKEZE ORTALAR.
##
## ⚠ `draw_string` KONUMU TABAN ÇİZGİSİDİR (baseline), kutunun sol üstü DEĞİL.
## İlk yazımda konum "merkez − yarı yükseklik + pay" diye hesaplanmıştı ve
## sonuç ekran görüntüsünde apaçıktı: her rakam kendi hücresinin yarım boy
## YUKARISINA düşüyor, ızgara çizgisinin üstüne biniyordu. Testlerin hiçbiri
## bunu göremezdi — tahta "çizildi", rakam "yazıldı", hepsi doğru çalıştı.
## Yalnız BAKINCA görünen bir kusur (`umuty-kendim-oynayabiliyorum`).
##
## Doğrusu: taban_y = merkez.y + (çıkış − iniş) / 2
func _yaz_ortali(metin: String, merkez: Vector2, punto: int, renk: Color,
				 kalin := false) -> void:
	var g := _font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, punto).x
	var taban := merkez.y + (_font.get_ascent(punto) - _font.get_descent(punto)) * 0.5
	var p := Vector2(merkez.x - g * 0.5, taban)
	if kalin:
		# Verilmiş rakam: yarım piksel kaydırılmış ikinci geçişle ağırlaşır.
		# Ayrı bir kalın yazı tipi yüklemek yerine — depo yazı tipi kaydını
		# tek kaynakta tutuyor ve her yeni dosya lisans kaydına da giriyor.
		draw_string(_font, p + Vector2(1.1, 0), metin, HORIZONTAL_ALIGNMENT_LEFT,
					-1, punto, renk)
	draw_string(_font, p, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, punto, renk)


func _ciz_rakam(d: int, merkez: Vector2, punto: int, renk: Color, kalin: bool) -> void:
	_yaz_ortali(etiket(d), merkez, punto, renk, kalin)


func _ciz_kalem(h: int, r: Rect2, punto: int, metin: Color) -> void:
	if durum.kalem[h] == 0:
		return
	var n := durum.kural.n
	var sut: int = int(KALEM_SUTUN.get(n, 3))
	var satir := int(ceil(float(n) / float(sut)))
	# Kafes toplamı olan hücrede kalem bloğu üstten pay alır.
	var ust_pay := 0.30 if _kafes_basi.has(h) else 0.0
	# Kalem işareti de YAZIDIR — koyu eş kullanılır (künyesi `_draw`de).
	var bilgi := _renk("bilgi_koyu", Color("#514491"))
	var c := Color(bilgi.r, bilgi.g, bilgi.b, 0.95)
	for d in range(1, n + 1):
		if not durum.kalem_var(h, d):
			continue
		var i := d - 1
		var m := r.position + Vector2(
			r.size.x * (float(i % sut) + 0.5) / float(sut),
			r.size.y * (ust_pay + (1.0 - ust_pay)
				* (float(i / sut) + 0.5) / float(satir)))
		_yaz_ortali(etiket(d), m, punto, c)


# ── EK KISIT ÇİZİMLERİ ───────────────────────────────────────────────────

## ÇİFT-TEK: çift hücre dolu yuvarlak kare, tek hücre halka. Renk tek başına
## ayırt etmiyor — biçim ayırıyor.
func _ciz_parite(k: SudokuKural, b: float, metin: Color) -> void:
	for h in k.hucre_sayisi:
		var ct := k.cift_tek[h]
		if ct == 0:
			continue
		var r := hucre_rect(h).grow(-b * 0.17)
		var c := Color(metin.r, metin.g, metin.b, 0.16)
		if ct == 1:
			_yuvarlak(r, b * 0.10, c)
		else:
			draw_arc(r.get_center(), r.size.x * 0.5, 0.0, TAU, 28, c,
					 maxf(2.0, b * 0.045))


## KILLER: kafes sınırı içe çekilmiş kesikli çizgi + sol üst hücrede toplam.
func _ciz_kafes(k: SudokuKural, b: float, metin: Color) -> void:
	if k.kafesler.is_empty():
		return
	var c := Color(metin.r, metin.g, metin.b, 0.62)
	var kalinlik := maxf(1.5, b * 0.030)
	var ic := b * 0.11
	for kf in k.kafesler:
		var hc: PackedInt32Array = kf["hucreler"]
		var kume := {}
		for h in hc:
			kume[h] = true
		var en_kucuk := hc[0]
		for h2 in hc:
			if h2 < en_kucuk:
				en_kucuk = h2
		for h3 in hc:
			var r := hucre_rect(h3).grow(-ic)
			var s := h3 / k.n
			var t := h3 % k.n
			if not kume.has(h3 - k.n) or s == 0:
				_kesikli(Vector2(r.position.x, r.position.y),
						 Vector2(r.end.x, r.position.y), c, kalinlik, b)
			if not kume.has(h3 + k.n) or s == k.n - 1:
				_kesikli(Vector2(r.position.x, r.end.y),
						 Vector2(r.end.x, r.end.y), c, kalinlik, b)
			if not kume.has(h3 - 1) or t == 0:
				_kesikli(Vector2(r.position.x, r.position.y),
						 Vector2(r.position.x, r.end.y), c, kalinlik, b)
			if not kume.has(h3 + 1) or t == k.n - 1:
				_kesikli(Vector2(r.end.x, r.position.y),
						 Vector2(r.end.x, r.end.y), c, kalinlik, b)
		# TOPLAM: kafesin sol üst hücresinde, küçük puntoyla, arkasında yüzey
		# plakasıyla. Plaka hem kontrastı garantiler hem kesikli çizgiyi
		# toplamın arkasında KESER — basılı killer sudoku'nun yaptığı şey.
		# ⚠ Plaka hücrenin İÇİNDE kalmalı: ilk yazımda hücre köşesinden
		# taşıyor ve komşu kafesin kenarını yiyordu.
		var punto := maxi(int(b * 0.25), 11)
		var s2 := str(int(kf["toplam"]))
		var olc := _font.get_string_size(s2, HORIZONTAL_ALIGNMENT_LEFT, -1, punto)
		var kr := hucre_rect(en_kucuk)
		var plaka := Rect2(kr.position + Vector2(b * 0.055, b * 0.045),
						   Vector2(olc.x + b * 0.11, b * 0.30))
		draw_rect(plaka, _renk("panel", Color("#D8DEE2")), true)
		_yaz_ortali(s2, plaka.get_center(), punto, metin)


## TERMOMETRE: ampul + boru. Ampul YOLUN BAŞINDA — oyuncu artış yönünü
## ampulden okur, yoksa termometre yönsüz bir şerit olur.
func _ciz_termo(k: SudokuKural, b: float) -> void:
	if k.termolar.is_empty():
		return
	var c := Color(_vurgu.r, _vurgu.g, _vurgu.b, 0.34)
	for yol in k.termolar:
		var pts := PackedVector2Array()
		for h in yol:
			pts.append(hucre_rect(h).get_center())
		if pts.size() >= 2:
			draw_polyline(pts, c, b * 0.30)
		draw_circle(pts[0], b * 0.30, c)


## ARDIŞIK: işaretli komşu çiftin ortasına nokta.
func _ciz_ardisik(k: SudokuKural, b: float, metin: Color) -> void:
	if not k.ardisik_acik:
		return
	var c := Color(metin.r, metin.g, metin.b, 0.80)
	for ci in k.ardisik:
		var a := hucre_rect(int(ci[0])).get_center()
		var d := hucre_rect(int(ci[1])).get_center()
		var m := (a + d) * 0.5
		draw_circle(m, b * 0.085, _renk("panel", Color("#E8EEF2")))
		draw_circle(m, b * 0.065, c)


## SANDVİÇ: ızgara dışındaki olukta satır/sütun toplamı.
func _ciz_sandvic(k: SudokuKural, g: Rect2, b: float, metin: Color) -> void:
	if not k.sandvicli_mi():
		return
	var punto := maxi(int(b * 0.34), 13)
	# Oluk plakanın bir parçası; yazı tahtadaki rakamlarla aynı mürekkep
	# ama biraz daha hafif, çünkü ipucu rakam DEĞİL.
	var c := Color(metin.r, metin.g, metin.b, 0.88)
	for s in k.n:
		if k.sandvic_satir[s] < 0:
			continue
		_yaz_ortali(str(k.sandvic_satir[s]),
			Vector2(g.position.x - b * SANDVIC_OLUK * 0.5,
					g.position.y + (s + 0.5) * b), punto, c)
	for t in k.n:
		if k.sandvic_sutun[t] < 0:
			continue
		_yaz_ortali(str(k.sandvic_sutun[t]),
			Vector2(g.position.x + (t + 0.5) * b,
					g.position.y - b * SANDVIC_OLUK * 0.5), punto, c)


# ── ÇİZİM YARDIMCILARI ───────────────────────────────────────────────────

func _kesikli(a: Vector2, b2: Vector2, c: Color, kalinlik: float, birim: float) -> void:
	var toplam := a.distance_to(b2)
	if toplam <= 0.0:
		return
	var yon := (b2 - a) / toplam
	var adim := birim * 0.16
	var x := 0.0
	while x < toplam:
		var y := minf(x + adim * 0.55, toplam)
		draw_line(a + yon * x, a + yon * y, c, kalinlik)
		x += adim


## YUVARLATILMIŞ DİKDÖRTGEN — TEK GEÇİŞTE.
##
## ⚠ İlk yazım gövdeyi üç dikdörtgen + dört daire olarak çiziyordu. Opak
## renkte doğru görünüyor; YARI SAYDAM renkte ÇAKIŞMALAR KOYULAŞIYOR, çünkü
## her parça alfayı bir kez daha karıştırıyor. Ekran görüntüsünde çift-tek
## varyantının parite karelerinin dört köşesinde koyu benekler olarak
## göründü (kare alfa 0,16 ile çiziliyor, köşelerde iki kat).
##
## `StyleBoxFlat` yuvarlatılmış dikdörtgeni TEK geçişte çiziyor; alfa her
## pikselde bir kez uygulanıyor. Kutu önbelleğe alınır: her karede yeni
## `StyleBoxFlat` ayırmak çizim döngüsünde gereksiz çöp üretir.
func _yuvarlak(r: Rect2, yaricap: float, c: Color) -> void:
	var y := minf(yaricap, minf(r.size.x, r.size.y) * 0.5)
	if y <= 0.5:
		draw_rect(r, c, true)
		return
	var anahtar := "%s|%d" % [c.to_html(), int(y)]
	var sb: StyleBoxFlat = _yuv_onbellek.get(anahtar, null)
	if sb == null:
		sb = StyleBoxFlat.new()
		sb.bg_color = c
		sb.set_corner_radius_all(int(y))
		sb.anti_aliasing = true
		_yuv_onbellek[anahtar] = sb
	draw_style_box(sb, r)

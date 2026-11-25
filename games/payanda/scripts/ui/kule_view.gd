class_name PayandaKuleView
extends Control
## KULE GÖRÜNÜMÜ — TEK `_draw()`, TEK GÖLGELENDİRİCİ, DÜĞÜM YOK.
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ ÇİZİM BÜTÇESİ (≤200) BU OYUNUN TASARIM KISITIDIR, SONRADAN
## OPTİMİZASYON DEĞİL (GDD §8)
## ═══════════════════════════════════════════════════════════════════════════
## Depoda dört 3B oyun bütçeyi aşıyor ve §0z-jj'de dört hipotez denenip
## kapatılamadı. Beşinci oyun o listeye eklenmeyecek. Bunun mimarideki
## karşılığı: kat başına düğüm YOK. Altmış kat, altmış `Node2D` demek
## olurdu; hepsi burada tek `_draw()` içinde çiziliyor ve arka plan tek
## gölgelendirici. Pencereler, gölgeler, vinç, halat — hepsi aynı çağrıda.
##
## ⚠ EKRAN DIŞI KATLAR ÇİZİLMEZ. Kule 60 kata çıkabiliyor; görünür pencere
## ~12 kat. Geri kalanı atlamak bir optimizasyon değil, kat sayısının
## sınırsız olduğu bir oyunda TEK uygulanabilir yol.
##
## ⚠ GÖLGELENDİRİCİ HATALARI SESSİZDİR (`umuty-golgelendirici-sessiz-hatalari`):
## üç biçimi var ve üçü de hiçbir hata üretmez — `fragment()` içinde
## `return` (düz beyaz levha), geometri yerleşimden ÖNCE kurulursa (boş
## ekran), malzeme düğüme bağlanmazsa (düz beyaz dikdörtgen). Bu dosyada
## geometri `_draw()` içinde kuruluyor ve `yuz.material = m` satırı
## aşağıda, bilerek göz önünde.

const BIRIM_PX := 250.0           ## 1 model birimi kaç piksel
const KAT_PAY := 2.0              ## katlar arası ince boşluk (px)
const GORUNUR_KAT := 14           ## ekranda en çok kaç kat çizilir
## ⚠ VİNÇ KULEDEN YETERİNCE YÜKSEKTE OLMALI. İlk değer 0,22 idi ve asılı
## kat, temelin hemen yanında duruyordu: ne düşüş görünüyordu ne de hangi
## bloğun asılı olduğu anlaşılıyordu. 0,85 birimde düşüş okunur bir yay
## çiziyor ve bırak→temas süresi (0,26 sn) bir ANLAM kazanıyor.
const VINC_YUKSEK := 0.85         ## vincin kule tepesinden yüksekliği (birim)
const ASILI_PAY := 0.34           ## asılı katın raydan sarkma payı (birim)

var kule: PayandaKule
var vinc: PayandaVinc
var tipler: Array = []            ## kat sırasına göre tip indeksi
var dusen_kat := -1               ## şu an düşmekte olan katın tipi (-1 yok)
var dusme_t := 0.0                ## 0 → 1 düşüş ilerlemesi
var dusme_x := 0.0
var sarsinti := 0.0
## Kanca az önce açıldı — kısa görsel geri bildirim (saniye).
var kanca_acildi := 0.0


## Kanca parlaması — bırakmanın GÖRSEL karşılığı.
## ⚠ Girdinin karşılığı 0 ms'de başlamalı (GDD §7). Düşüş animasyonu
## 260 ms sürüyor; o beklenirse oyun "gecikmeli" hissedilir. Bu parlama
## dokunuşla AYNI karede başlar.
func parlat(sure := 0.18) -> void:
	kanca_acildi = sure

var _p                            ## palet
var _yuzey: ColorRect
var _yuzey_mat: ShaderMaterial
var _kamera_y := 0.0              ## yumuşatılmış kamera kaydırması
## Gölgelendiriciye verilen zaman — yerleşik sayaç yerine. Künyesi
## `shaders/gece_sehir.gdshader` içinde: ölçüm belirlenimli olsun diye.
var _zaman := 0.0


func _ready() -> void:
	# ⚠ GÖRÜNÜM DOKUNUŞU YUTMAMALI. Burada `MOUSE_FILTER_STOP` yazıyordu
	# ve oyun CİHAZDA OYNANAMIYORDU: tam ekran kaplayan bu düğüm bütün
	# dokunuşları tüketiyor, kökteki `_gui_input` hiç çağrılmıyordu.
	# Kat bırakılamıyordu — KAT sayacı 0'da kalıyordu.
	#
	# ⚠ HİÇBİR KAPI BUNU GÖRMEDİ: görsel taban, taşma, örtüşme, his, açılış
	# testi, çizim bütçesi, yayın kapısı — hepsi yeşildi. Çünkü hepsi ya
	# kod okuyor ya kare yakalıyor; hiçbiri PARMAKLA DOKUNMUYOR. Deponun
	# kuralı bu yüzden var: `kapi-acik-yanilticidir` — geçitler yeşilken
	# elle oynanacak. Bu kusur emülatörde ilk denemede çıktı.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)
	# ── ARKA PLAN: TEK GÖLGELENDİRİCİ ────────────────────────────────────
	_yuzey = ColorRect.new()
	_yuzey.show_behind_parent = true
	_yuzey.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_yuzey.set_anchors_preset(Control.PRESET_FULL_RECT)
	_yuzey.color = Color(0.05, 0.06, 0.09)
	add_child(_yuzey)
	if ResourceLoader.exists("res://shaders/gece_sehir.gdshader"):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/gece_sehir.gdshader")
		# ⚠ MALZEME DÜĞÜME BAĞLANIYOR. Bu satır bir kez unutuldu ve ekranda
		# düz beyaz dikdörtgenler çıktı; çıktıda tek satır hata yoktu.
		_yuzey.material = m
		_yuzey_mat = m


## ⚠ `font` ARGÜMANI ARTIK OKUNMUYOR VE BU KASITLI. Önceden `_font`
## alanına yazılıyordu ama bu görünüm HİÇ YAZI ÇİZMİYOR (`draw_string`
## yok): alan atanıyor, hiçbir yerde okunmuyordu. Ölü alan, kule
## görünümünün kat etiketi çizdiğini SANDIRIYORDU — etiketler HUD'da,
## `main.gd` içinde. Argüman çağıran taraf değişmesin diye duruyor;
## alt çizgi okunmadığını SÖYLER.
func kur(k: PayandaKule, v: PayandaVinc, palet, _font: Font) -> void:
	kule = k
	vinc = v
	_p = palet
	tipler.clear()
	_kamera_y = 0.0
	queue_redraw()


func _renk(rol: String, yedek: Color) -> Color:
	if _p != null and _p.has_method("al"):
		var c = _p.call("al", rol)
		if c is Color:
			return c
	return yedek


func _process(dt: float) -> void:
	if sarsinti > 0.0:
		sarsinti = maxf(0.0, sarsinti - dt * 3.2)
	if kanca_acildi > 0.0:
		kanca_acildi = maxf(0.0, kanca_acildi - dt)
	# ── KAMERA ───────────────────────────────────────────────────────────
	# ⚠ KULE EKRANI DOLDURMALI. İlk yazımda kamera kulenin TAM boyunu takip
	# ediyordu: tepe hep aynı yerde kalıyor ama üstünde ekranın %60'ı boş
	# gökyüzü duruyordu ve kule alt kenardan taşıyordu. Doğrusu, kule
	# ekranın belli bir oranını geçene kadar kamerayı HİÇ oynatmamak;
	# sonra yalnız taşan kadarını kaydırmak.
	# Yumuşak takip şart: ani sıçrama oyuncunun nişanını bozar.
	var hedef: float = _kamera_hedefi()
	_kamera_y = lerpf(_kamera_y, hedef, clampf(dt * 6.0, 0.0, 1.0))
	_zaman += dt
	if _yuzey_mat != null:
		_yuzey_mat.set_shader_parameter("zaman", _zaman)
		_yuzey_mat.set_shader_parameter("kaydir", _kamera_y / BIRIM_PX)
		_yuzey_mat.set_shader_parameter("yukseklik_px", size.y)
		_yuzey_mat.set_shader_parameter("genislik_px", size.x)
	queue_redraw()


## Kameranın oturması gereken yer.
func _kamera_hedefi() -> float:
	return maxf(0.0, _kule_yuksekligi() - size.y * 0.34)


## Kamerayı HEDEFİNE ANINDA oturt.
##
## ⚠ GÖRSEL REFERANS İÇİN ŞART. Kamera kareden kareye yumuşatılıyor
## (`lerp`) ve bu, oynarken doğru ama ÖLÇERKEN belirlenimsiz: aynı sahne
## iki koşuda farklı bir kaydırmada yakalanıyor, `visual.py` farkı
## GÜRÜLTÜ sayıp sahne eşiğini 0,17'ye kalibre ediyor. O kadar yüksek bir
## eşik referansı işlevsiz kılar — gerçek bir gerileme de altında kalır.
## Depo bu tuzağı night-hunt'ta bir kez ödedi (künyesi `capture.py`de).
func kamerayi_otur() -> void:
	_kamera_y = _kamera_hedefi()
	queue_redraw()


## Kulenin piksel cinsinden toplam yüksekliği.
func _kule_yuksekligi() -> float:
	if kule == null:
		return 0.0
	var h := 0.26 * BIRIM_PX     # temel
	for i in kule.katlar.size():
		h += float(PayandaKat.YUKSEKLIK[int(kule.katlar[i]["tip"])]) * BIRIM_PX + KAT_PAY
	return h


## Model x → ekran x
func _ekran_x(mx: float) -> float:
	return size.x * 0.5 + mx * BIRIM_PX


## Zemin çizgisinin ekrandaki y'si (kamera kaydırmasıyla aşağı iner).
func _zemin_y() -> float:
	return size.y * 0.80 + _kamera_y


func _draw() -> void:
	if kule == null or vinc == null:
		return
	var sars := Vector2(sin(sarsinti * 42.0) * sarsinti * 9.0, 0.0)
	var zemin := _zemin_y() + sars.y
	var aksan := _renk("vurgu", Color("#E0A33E"))
	var metin := _renk("metin", Color("#F2F4F7"))
	var kenar := _renk("kenar", Color("#2A3140"))

	# ── 1. ZEMİN ─────────────────────────────────────────────────────────
	# ⚠ ZEMİN KOYU OLMALI. İlk yazımda `kenar.darkened(0.45)` ile çizildi
	# ve ekranın alt dörtte biri AÇIK GRİ bir levha oldu: hem şehir
	# siluetini örttü hem gecenin içinde yabancı durdu. Zemin, gökyüzünün
	# en koyu tonundan da koyudur — ışık yukarıdan gelir.
	if zemin < size.y + 40.0:
		# ⚠ DÜZ RENK ÖLÜDÜR — depo bunu pahalıya öğrendi
		# (`umuty-gorsel-malzeme-kapisi`: bütün kapılar yeşilken sahibi
		# "görseller berbat" dedi). Zemin tek bir siyah dikdörtgendi ve
		# ekranın alt altıda biri ölü bir blok olarak duruyordu.
		# Şimdi: ufuktan uzaklaştıkça koyulaşan ıslak asfalt + kulenin
		# SOLUK YANSIMASI + ufuk çizgisi.
		var zc := _renk("zemin", Color("#0B0E14")).darkened(0.35)
		var yuk := size.y - zemin + 40.0
		# ⚠ BANTLAR BİTİŞİK OLMALI. İlk yazımda bant yüksekliği ile adım
		# aralığı tutmuyordu ve aralarda gölgelendirici sızıyordu: zemin
		# yatay ÇİZGİLİ göründü. Bant i, [i/n, (i+1)/n] aralığını kaplar
		# ve bir piksel BİNDİRİR.
		var adim := 10
		for i in adim:
			var t0 := float(i) / float(adim)
			var t1 := float(i + 1) / float(adim)
			var band := Rect2(0.0, zemin + yuk * t0, size.x,
					yuk * (t1 - t0) + 1.0)
			# Ufka yakın bant ŞEHİR IŞIĞINI taşır, uzak bant kararır.
			var bc := zc.lerp(_renk("vurgu", Color("#E0A33E")).darkened(0.58),
					(1.0 - t0) * 0.26)
			draw_rect(band, bc.darkened(t0 * 0.55), true)
		# Kulenin ıslak zemindeki yansıması — aşağı indikçe sönen, hafifçe
		# yanlara dağılan soluk bir iz. Yansıma, kulenin bir YERDE
		# durduğunu söyleyen en ucuz işarettir.
		var yans := mini(kule.katlar.size(), 5)
		var ry := zemin
		for i in yans:
			var kd2: Dictionary = kule.katlar[kule.katlar.size() - 1 - i]
			var tip2 := int(kd2["tip"])
			var hh: float = float(PayandaKat.YUKSEKLIK[tip2]) * BIRIM_PX * 0.55
			var yayil := 4.0 + float(i) * 3.0
			var rr := Rect2(_ekran_x(float(kd2["sol"])) - yayil + sars.x, ry,
					(float(kd2["sag"]) - float(kd2["sol"])) * BIRIM_PX
					+ yayil * 2.0, hh)
			if rr.position.y > size.y:
				break
			var a := 0.16 * (1.0 - float(i) / float(maxi(yans, 1)))
			var kc := _kat_renk(tip2)
			draw_rect(rr, Color(kc.r, kc.g, kc.b, a), true)
			ry += hh
		# Ufuk çizgisi: şehir ışığının zemine vuran yansıması. İnce açık
		# çizgi, kulenin "oturduğu" yeri okunur kılar.
		draw_line(Vector2(0.0, zemin), Vector2(size.x, zemin),
				_renk("vurgu", Color("#E0A33E")).darkened(0.30), 2.0)

	# ── 2. TEMEL ─────────────────────────────────────────────────────────
	# ⚠ OYUN BİR TEMELLE BAŞLAR. İlk yazımda tahta boştu: oyuncunun
	# nişan alacağı hiçbir şey yoktu ve ilk kat boşluğa düşüyordu.
	# Model (`kule.gd`) zaten ±0,5 aralığıyla BAŞLIYOR — o aralık temelin
	# ta kendisidir, yalnız çizilmiyordu. Burada çiziliyor; modele
	# dokunulmuyor, yani kapı karşılaştırması bozulmuyor.
	var temel_h := 0.26 * BIRIM_PX
	var temel_sol := -PayandaKule.TABAN_GENISLIK * 0.5
	var temel_r := Rect2(_ekran_x(temel_sol) + sars.x, zemin - temel_h,
			PayandaKule.TABAN_GENISLIK * BIRIM_PX, temel_h)
	var tc := _renk("panel", Color("#55607A")).darkened(0.42)
	draw_rect(temel_r, tc, true)
	draw_rect(Rect2(temel_r.position, Vector2(temel_r.size.x, 4.0)),
			tc.lightened(0.40), true)
	draw_rect(temel_r, tc.darkened(0.45), false, 2.0)

	# ── 3. KATLAR ────────────────────────────────────────────────────────
	# Aşağıdan yukarı yığ; ekran dışına çıkanı ATLA.
	var y := zemin - temel_h
	var bas: int = maxi(0, kule.katlar.size() - GORUNUR_KAT)
	# Alttaki görünmez katların yüksekliğini bir kerede topla.
	for i in bas:
		y -= float(PayandaKat.YUKSEKLIK[int(kule.katlar[i]["tip"])]) * BIRIM_PX + KAT_PAY
	for i in range(bas, kule.katlar.size()):
		var kd: Dictionary = kule.katlar[i]
		var tip := int(kd["tip"])
		var h: float = float(PayandaKat.YUKSEKLIK[tip]) * BIRIM_PX
		y -= h + KAT_PAY
		if y > size.y or y + h < -40.0:
			continue
		_ciz_kat(kd, Rect2(_ekran_x(float(kd["sol"])) + sars.x, y,
				(float(kd["sag"]) - float(kd["sol"])) * BIRIM_PX, h), i)

	var tepe_y := y
	# ── 4. DÜŞEN KAT ─────────────────────────────────────────────────────
	if dusen_kat >= 0:
		var dh: float = float(PayandaKat.YUKSEKLIK[dusen_kat]) * BIRIM_PX
		var bas_y: float = tepe_y - BIRIM_PX * (VINC_YUKSEK - ASILI_PAY) - dh
		var son_y: float = tepe_y - dh - KAT_PAY
		var dy := lerpf(bas_y, son_y, clampf(dusme_t, 0.0, 1.0))
		var dr := Rect2(_ekran_x(dusme_x - PayandaKule.TABAN_GENISLIK * 0.5),
				dy, PayandaKule.TABAN_GENISLIK * BIRIM_PX, dh)
		_ciz_kat({"tip": dusen_kat, "islev": 0, "carpan": 1.35}, dr, 0)

	# ── 5. VİNÇ ──────────────────────────────────────────────────────────
	_ciz_vinc(tepe_y, aksan, kenar)

	# ── 6. HİZALAMA GÖSTERGESİ ───────────────────────────────────────────
	# ⚠ SAYI DEĞİL ÇUBUK. Beklenen genişliği sayıyla göstermek zamanlamayı
	# aritmetiğe çevirir; oyuncu ekrana değil rakama bakar.
	_ciz_hizalama(tepe_y, aksan, metin)


## Tek kat — malzeme, pencere, temas gölgesi.
func _ciz_kat(kd: Dictionary, r: Rect2, sira: int) -> void:
	if r.size.x <= 0.5:
		return
	var tip := int(kd["tip"])
	var govde := _kat_renk(tip)
	# Gövde gradyanı: üstü açık, altı koyu — ışık yukarıdan.
	draw_rect(r, govde, true)
	var ust := Rect2(r.position, Vector2(r.size.x, r.size.y * 0.34))
	draw_rect(ust, govde.lightened(0.12), true)
	var alt := Rect2(r.position + Vector2(0.0, r.size.y * 0.74),
			Vector2(r.size.x, r.size.y * 0.26))
	draw_rect(alt, govde.darkened(0.22), true)
	# Üst kenar ışığı: katın KALINLIĞI buradan okunur.
	draw_line(r.position + Vector2(0.0, 1.0),
			r.position + Vector2(r.size.x, 1.0), govde.lightened(0.45), 2.0)
	# Dış çizgi — gece zemininde silueti ayırır.
	draw_rect(r, govde.darkened(0.55), false, 2.0)

	# ── PENCERELER: PUAN SAYIYLA DEĞİL IŞIKLA OKUNUR ──────────────────────
	# İşlev dengesi arttıkça daha çok pencere yanar (GDD §8). Oyuncu
	# dengesini ekranın parlaklığından anlar.
	if bool(PayandaKat.PENCERE[tip]) and r.size.x > 26.0 and r.size.y > 22.0:
		var carpan := float(kd.get("carpan", 1.0))
		var oran := clampf((carpan - 0.40) / (1.35 - 0.40), 0.0, 1.0)
		# ⚠ PENCERELER İKİ SIRA VE DÜZENSİZ. Tek sıra eşit aralıklı
		# dikdörtgen ekranda BARKOD gibi okunuyordu — her kat birbirinin
		# kopyası. İki sıra + kattan türeyen düzensiz yanma deseni, altmış
		# katlık bir kuleyi tekrardan kurtarıyor.
		var say := int(r.size.x / 20.0)
		var pw := 7.0
		var sira_say := 2 if r.size.y > 46.0 else 1
		var ph := minf(9.0, (r.size.y * 0.52) / float(sira_say) - 3.0)
		var bosluk := (r.size.x - float(say) * pw) / float(maxi(say + 1, 1))
		var isik := _renk("vurgu", Color("#E0A33E"))
		var k := maxi(sira, 0)
		for sr in sira_say:
			for j in say:
				# Hangi pencerenin yanacağı KATA ve SIRAYA bağlı, kareye
				# değil: her karede değişen bir ışık deseni titrer ve
				# dikkati kuleden çalar.
				var tohumsal := float((j * 7 + k * 13 + sr * 29) % 17) / 17.0
				if tohumsal > oran:
					continue
				var px := r.position.x + bosluk + float(j) * (pw + bosluk)
				var py := r.position.y + r.size.y * 0.22 \
						+ float(sr) * (ph + 4.0)
				var pr := Rect2(px, py, pw, ph)
				# Sıcaklık da değişir: her pencerenin arkasında aynı ampul
				# yok. Tek renk ışık "LED şerit" gibi duruyordu.
				var t := float((j * 5 + k * 11 + sr * 7) % 7) / 7.0
				var pc := isik.lerp(_renk("vurgu_acik", Color("#F2C98A")), t)
				draw_rect(pr, pc, true)
				draw_rect(pr.grow(1.5), Color(pc.r, pc.g, pc.b, 0.20), true)

	# ── İŞLEV ROZETİ ─────────────────────────────────────────────────────
	# Renk TEK BAŞINA anlam taşımaz: her işlevin ayrı BİÇİMİ var.
	if sira >= 0 and r.size.x > 34.0:
		_ciz_islev(int(kd.get("islev", 0)),
				Vector2(r.position.x + 13.0, r.get_center().y), r.size.y)


## İşlev rozeti — renk + BİÇİM (kırmızı-yeşil körlüğü için).
func _ciz_islev(islev: int, m: Vector2, h: float) -> void:
	var rr := minf(7.0, h * 0.24)
	match islev:
		0:  # KONUT — dolu kare
			draw_rect(Rect2(m - Vector2(rr, rr), Vector2(rr * 2.0, rr * 2.0)),
					_renk("basari", Color("#6FBF73")), true)
		1:  # ASANSÖR — dikey çizgi (yukarı-aşağı hareket)
			draw_line(m - Vector2(0.0, rr), m + Vector2(0.0, rr),
					_renk("bilgi", Color("#6FA8DC")), 3.0)
		2:  # SU — daire
			draw_circle(m, rr * 0.85, _renk("vurgu_acik", Color("#8FD6CE")))


func _kat_renk(tip: int) -> Color:
	# Tipler paletten TÜRETİLİR, elle renk yazılmaz — `kaynak_baglilik`
	# kapısı tek kaynak ister.
	var taban := _renk("panel", Color("#55607A"))
	match tip:
		PayandaKat.Tip.BETON: return taban
		PayandaKat.Tip.AHSAP: return taban.lerp(Color(0.52, 0.36, 0.22), 0.55)
		PayandaKat.Tip.CAM: return taban.lerp(Color(0.38, 0.58, 0.68), 0.55)
		PayandaKat.Tip.CELIK: return taban.lerp(Color(0.62, 0.66, 0.72), 0.45)
		PayandaKat.Tip.BAHCE: return taban.lerp(Color(0.30, 0.52, 0.32), 0.55)
		PayandaKat.Tip.PANO: return taban.lerp(Color(0.56, 0.30, 0.42), 0.50)
		PayandaKat.Tip.CATI: return taban.lerp(Color(0.72, 0.62, 0.38), 0.50)
		_: return taban.lerp(Color(0.34, 0.44, 0.60), 0.45)


func _ciz_vinc(tepe_y: float, aksan: Color, kenar: Color) -> void:
	var ray_y := tepe_y - BIRIM_PX * VINC_YUKSEK
	if ray_y < -60.0:
		return
	# Ray — iki şeritli: üstü ışık alan, altı gölgede. Tek çizgi "tel"
	# gibi duruyordu; vinç rayı bir KİRİŞTİR, kalınlığı olmalı.
	var sol_x := _ekran_x(-PayandaKule.VINC_MENZIL - 0.35)
	var sag_x := _ekran_x(PayandaKule.VINC_MENZIL + 0.35)
	draw_rect(Rect2(sol_x, ray_y - 5.0, sag_x - sol_x, 10.0),
			kenar.darkened(0.25), true)
	draw_rect(Rect2(sol_x, ray_y - 5.0, sag_x - sol_x, 3.0),
			kenar.lightened(0.45), true)
	# Ray ayakları: havada duran bir ray sahte görünür.
	for ux in [sol_x + 6.0, sag_x - 12.0]:
		draw_rect(Rect2(ux, ray_y - 5.0, 6.0, 26.0), kenar.darkened(0.35), true)
	# Araba + halat. Halatın eğimi salınım HIZINDAN gelir: dikey duran bir
	# halat vinci ölü gösterir.
	var vx := _ekran_x(vinc.x())
	var egim := vinc.hiz_orani() * 14.0
	draw_rect(Rect2(vx - 11.0, ray_y - 9.0, 22.0, 15.0),
			kenar.lightened(0.30), true)
	draw_rect(Rect2(vx - 11.0, ray_y - 9.0, 22.0, 4.0),
			kenar.lightened(0.62), true)
	# Kanca açıldı: araba kısa süre PARLAR ve boşalan halat geri fırlar.
	# Girdinin görsel karşılığı — düşüş animasyonundan önce gelir.
	if kanca_acildi > 0.0:
		var g := kanca_acildi / 0.18
		draw_rect(Rect2(vx - 13.0, ray_y - 11.0, 26.0, 19.0),
				Color(aksan.r, aksan.g, aksan.b, 0.75 * g), false, 3.0)
		draw_line(Vector2(vx, ray_y), Vector2(vx, ray_y + 18.0 * g),
				Color(aksan.r, aksan.g, aksan.b, 0.6 * g), 2.0)
	if dusen_kat < 0:
		var asili_y := ray_y + BIRIM_PX * ASILI_PAY
		draw_line(Vector2(vx, ray_y), Vector2(vx + egim, asili_y),
				aksan, 2.0)
		var g := PayandaKule.TABAN_GENISLIK * BIRIM_PX
		var h: float = float(PayandaKat.YUKSEKLIK[_siradaki_tip()]) * BIRIM_PX
		var r := Rect2(vx + egim - g * 0.5, asili_y, g, h)
		# Asılı kat parlak çizilir (`carpan` 1,35 = tam denge): oyuncunun
		# gözü oraya gitmeli, orası KARAR anıdır.
		_ciz_kat({"tip": _siradaki_tip(), "islev": _siradaki_islev,
				"carpan": 1.35}, r, 0)
		# Halatın ucunda kanca
		draw_rect(Rect2(vx + egim - 5.0, asili_y - 7.0, 10.0, 8.0),
				aksan.darkened(0.2), true)


var _siradaki_islev := 0
var _siradaki_tip_i := 0


func siradaki_ayarla(tip: int, islev: int) -> void:
	_siradaki_tip_i = tip
	_siradaki_islev = islev


func _siradaki_tip() -> int:
	return _siradaki_tip_i


## Hizalama çubuğu — bırakılırsa ne kadar genişlik kalacağını gösterir.
func _ciz_hizalama(tepe_y: float, aksan: Color, metin: Color) -> void:

	var beklenen := kule.tahmin(vinc.x())
	var oran := clampf(beklenen / PayandaKule.TABAN_GENISLIK, 0.0, 1.0)
	# ⚠ ÇUBUK ÜSTTE, KULENİN ÜSTÜNDE DEĞİL. Altta çizildiğinde kule
	# büyüyünce ARKASINDA kalıyordu — gösterge görünmezse gösterge değildir.
	var w := 300.0
	var h := 14.0
	var x := (size.x - w) * 0.5
	var y := 104.0
	draw_rect(Rect2(x, y, w, h), metin.darkened(0.72), true)
	# ⚠ RENK TEK BAŞINA ANLAM TAŞIMAZ: çubuğun UZUNLUĞU asıl göstergedir,
	# renk yalnız ikinci kanaldır.
	var renk := _renk("tehlike", Color("#D96B5A")).lerp(
			_renk("basari", Color("#6FBF73")), oran)
	draw_rect(Rect2(x, y, w * oran, h), renk, true)
	# Kule merkezinin işareti: nişan alınacak nokta GÖRÜNÜR olmalı.
	#
	# ⚠ GÖRÜNÜR DEĞİLDİ (düzeltildi 2026-11-21). Eski hâli 2 px kalınlıkta,
	# 24 px boyunda, alfa 0,55 bir çizgiydi ve `payanda__main__kule_tam`
	# tabanına bakınca onu ÇİZİM ARTIĞI sandım — oyunu bilerek baktığım
	# hâlde. İşaretin işi "nişan alınacak noktayı göstermek"; okunmayan
	# gösterge gösterge değildir (aynı cümle `_ciz_hizalama` künyesinde de
	# var ve orada çubuk tam bu yüzden üste taşınmış).
	#
	# Değişen YALNIZ okunurluk: konum (`kule.merkez()`) ve anlam aynı.
	#   · boy 24 → 46 px, kulenin içine 14 px giriyor (nereye ait olduğu
	#     belli olsun diye; havada duran çizgi artık sanılıyordu)
	#   · alfa 0,55 → 0,92 · kalınlık 2 → 3
	#   · tepesine küçük bir ÜÇGEN: renk tek başına anlam taşımaz, biçim
	#     de taşımalı (deponun renk körlüğü kuralı)
	var mx := _ekran_x(kule.merkez())
	var mr := Color(aksan.r, aksan.g, aksan.b, 0.92)
	draw_line(Vector2(mx, tepe_y - 32.0), Vector2(mx, tepe_y + 14.0), mr, 3.0)
	draw_colored_polygon(PackedVector2Array([
			Vector2(mx - 7.0, tepe_y - 32.0),
			Vector2(mx + 7.0, tepe_y - 32.0),
			Vector2(mx, tepe_y - 20.0)]), mr)

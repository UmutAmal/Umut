extends Control
## İLMEK — KÖK DENETLEYİCİ.
##
## ⚠ SÜRÜKLEME KÖKTE. Parça düğümleri yalnız "tutuldum" diye haber verir;
## parmağın izini ve bırakmayı BU dosya izler. Sürüklemeyi parçanın
## içinde tutmak, parmak parçanın dışına çıkar çıkmaz olayların kesilmesi
## demekti — ve parça zaten tanımı gereği TAHTAYA, yani kendi dışına
## sürükleniyor.
##
## ⚠ TAHTA GÖRÜNÜMÜ DOKUNUŞU YUTMAZ (`MOUSE_FILTER_IGNORE`). Payanda'da
## tam ekran bir görünüm STOP'tu ve ON BİR KAPI YEŞİLKEN oyun cihazda
## oynanamıyordu (`umuty-dokunusu-yutan-gorunum`). Aynı hata burada
## tekrarlanmasın diye künye her iki dosyada da duruyor.
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ GERİ BİLDİRİM KANALLARI BU DOSYADA AÇIKÇA DURUYOR — SAKLANMIYOR
## ═══════════════════════════════════════════════════════════════════════════
## Her olayın ses · titreşim · yazı · ışık kanalları olay işleyicisinin
## GÖVDESİNDE görünür. Bunları tek bir `his()` sarmalayıcısına saklamak
## daha "temiz" görünürdü ama iki şeyi birden bozardı: (1) hangi olayda
## titreşim OLMADIĞI bir tasarım kararıdır ve okunabilir kalmalı
## (geçersiz hamlede yok — GDD §7), (2) `tools/qa/his.py` kanalları
## fonksiyon gövdesinden sayıyor; sarmalayıcıya saklanan kanal ÖLÇÜLEMEZ.
## Depo bu körlüğü beş kez ödedi (künyesi `his.py` içinde).

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")
const Kural := preload("res://scripts/core/kural.gd")
const TahtaView := preload("res://scripts/ui/tahta_view.gd")
const ParcaView := preload("res://scripts/ui/parca_view.gd")
const Ses := preload("res://scripts/systems/ses.gd")
const Bolumler := preload("res://scripts/core/bolumler.gd")

enum Ekran {SALON, SECIM, OYUN}
enum Kip {SONSUZ, GUNLUK, BOLUM}

const QA_TOHUM := 20261119
## Izgara kenarı — GDD §5'in BİRİNCİ zorluk kaldıracı. ⚠ Eşiğe (üç iplik)
## dokunulmaz; zorluk buradan ve parça kümesinden gelir.
const IZGARA_SECENEK: Array[int] = [7, 8, 9]
const IZGARA_VARSAYILAN := 8

var _palet
var _font: Font
var _sb: Node
var _ses: IlmekSes

var _kural: IlmekKural
var _tahta: IlmekTahtaView
var _parcalar: Array = []
var _puan_etiket: Label
var _rekor_etiket: Label
var _ipucu: Label
var _bolum_etiket: Label
var _dur_dugme: Button
var _katman: CanvasLayer
var _ustu: CanvasLayer
var _perde: Control

var _ekran := Ekran.SALON
var _kip := Kip.SONSUZ
var _bitis_gosterildi := false
## Bu oyunda rekor GERÇEKTEN kırıldı mı (künyesi `_tazele` içinde).
var _rekor_kirildi := false
## Bölüm kipi durumu
var _bolum_no := 0
var _kalan_hamle := 0
var _temizlenen := 0

## Sürükleme durumu
var _suruklenen := -1
## ⚠ PARMAĞIN PARÇA İÇİNDEKİ TUTUŞ NOKTASI SAKLANMIYOR — VE BU BİR KARAR.
## Bir ara `_tutus_yerel` diye bir alan vardı: parçanın neresinden
## tutulduğunu kaydediyordu ama HİÇBİR YERDE OKUNMUYORDU (`olu_deger.py`
## yakaladı). Yerleşim tutuş noktasından değil, parçanın parmağın
## ETRAFINDA ORTALANMASINDAN hesaplanıyor (`_hedef_hucre`) — dokunmatikte
## doğru olan bu: oyuncu parçayı kenarından tutsa bile parça parmağın
## altında dengeli durur. Alan kaldırıldı; `tutuldu` sinyali yerel
## konumu hâlâ taşıyor çünkü ileride bir "tutuş animasyonu" için gerekli
## olabilir ve sinyal parametresi bedava.
## ⚠ SÜRÜKLEMEYİ BAŞLATAN PARMAĞIN İNDİSİ. Dokunmatik ekranda ikinci bir
## parmak ekrana değip kalkarsa, indis süzülmediğinde o parmağın BIRAKMASI
## sürüklemeyi O PARMAĞIN KONUMUNDA bitiriyordu: oyuncu parçayı tahtanın
## bir yerine taşırken ekranın başka bir yerine dokunması parçayı oraya
## düşürüyordu. Fare olaylarında indis yoktur; −1 "fare" anlamına geliyor.
var _parmak_no := -1


func _ready() -> void:
	# ⚠ SİMGE YEDEK YAZI TİPİ KURULUR — YOKSA SİMGELER SESSİZCE KAYBOLUR.
	# Android 15'ten beri `NotoColorEmoji.ttf` COLRv1 biçiminde ve Godot
	# 4.6.2 onu çizemiyor; sistem yedeğine düşen her simge ekranda GÖRÜNMEZ
	# olur (ölçüldü, `docs/ELLE_TEST_BULGULARI.md` §82). Bu oyun `→ ◄ ★`
	# kullanıyor, yani geri düğmesinin oku bu satır olmadan boş bir kutu.
	# Dokuz oyun bunu çağırıyordu, bu oyun ÇAĞIRMIYORDU
	# (bulundu 2026-11-22, `tools/qa/yol.py` paketlenmemiş yolu gösterince).
	SIMGE_YEDEGI.kur()
	_sb = get_node_or_null("/root/SaveBus")
	if _sb != null and _sb.has_method("configure"):
		# ⚠ ANAHTARLAR BİR KEZ VE HARFİ HARFİNE. `haptic_on` motorun
		# okuduğu addır (`Hareket.haptik_acik()`); bir harf farkı titreşim
		# ayarını sessizce ÖLDÜRÜR (`umuty-olu-anahtar`).
		_sb.call("configure", "ilmek", {"en_iyi": 0, "ses_acik": true,
				"muzik_acik": true, "haptic_on": true, "locale": "",
				"izgara": IZGARA_VARSAYILAN, "bolum_acik": 0})
		# ⚠ DİLİ BURADA YENİDEN UYGULA — VE BU BİR KUSURDAN SONRA.
		# Otomatik yükleme sırası `SaveBus` → `Loc` → ana sahne.
		# `Loc._ready()` kayıtlı dili OKUMAYA çalıştığında `configure()`
		# HENÜZ ÇAĞRILMAMIŞ oluyor (tek çağrı yeri tam burası) ve `_state`
		# boş; `get_value("locale")` boş dize dönüyor, Loc sistem diline
		# düşüyor. Yani oyuncunun seçtiği dil HER AÇILIŞTA atılıyordu.
		# Diskteki değer bir kare sonra belleğe geliyor ama onu kimse
		# uygulamıyordu.
		# `olu_anahtar.py` bunu GÖREMEZ: anahtar hem yazılıyor hem
		# okunuyor; yanlış olan OKUMA ANI. Aynı kusur night-hunt'ta
		# ölçülüp çözülmüştü, ilmek o deseni almamıştı.
		var kayitli_dil := String(_sb.call("get_value", "locale", ""))
		if kayitli_dil != "" and kayitli_dil != Loc.locale:
			Loc.set_locale(kayitli_dil)
	_palet = load("res://assets/palet.tres") \
			if ResourceLoader.exists("res://assets/palet.tres") else null
	_font = load("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf") \
			if ResourceLoader.exists("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf") \
			else null
	# ⚠ ORTAK KAYNAKLAR UiKit'E BAĞLANMAK ZORUNDA — YAZMAK BAĞLAMAK DEĞİLDİR.
	# `UiKit.palet` statiktir; oyun atamazsa kit kendi YEDEK renklerini
	# kullanır ve ölçülmüş palet hiç okunmaz. Sudoku'da bu tam olarak oldu:
	# palet dosyası yazılmış, kontrastı doğrulanmış ve OYUNDA HİÇ
	# KULLANILMAMIŞTI (`umuty-karar-dosyasi-baglanmali`).
	UiKit.palet = _palet
	if ResourceLoader.exists("res://assets/tipografi.tres"):
		UiKit.tipografi = load("res://assets/tipografi.tres")
	if ResourceLoader.exists("res://assets/hareket.tres"):
		Hareket.etkin = load("res://assets/hareket.tres")

	anchor_right = 1.0
	anchor_bottom = 1.0
	_katman = CanvasLayer.new()
	add_child(_katman)
	_ustu = CanvasLayer.new()
	_ustu.layer = 2
	add_child(_ustu)
	_ses = Ses.new()
	add_child(_ses)

	var istek := OS.get_environment("QA_EKRAN")
	if istek == "":
		istek = _bayraktan_ekran()
	if istek != "" and qa_ekran(istek):
		return
	_salona_don()


## Cihazda ölçüm ekranı istemenin TEK çalışan yolu — künyesi payanda'da
## ve `umuty-android-qa-kancasi` kaydında. Ortam değişkeni de komut satırı
## da Android'de oyuna ULAŞMIYOR.
const BAYRAK_EKRAN := "--ilmek-ekran="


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


# ── EKRANLAR ───────────────────────────────────────────────────────────────
func _temizle() -> void:
	_perde_kapat()
	for c in _katman.get_children():
		c.queue_free()
	for c in _ustu.get_children():
		c.queue_free()
	_parcalar = []
	_tahta = null
	_puan_etiket = null
	_rekor_etiket = null
	_ipucu = null
	_bolum_etiket = null
	_dur_dugme = null
	_suruklenen = -1
	_parmak_no = -1


func _zemin_kur() -> Control:
	var kok := Control.new()
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_katman.add_child(kok)
	var zemin := ColorRect.new()
	zemin.color = _renk("zemin", Color(0.086, 0.067, 0.055))
	zemin.set_anchors_preset(Control.PRESET_FULL_RECT)
	zemin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(zemin)

	# ── ÇENTİK / ANA EKRAN ÇUBUĞU PAYI — TEK YERDE ──────────────────────────
	#
	# OLAY (2026-11-22): `release_gate.denetim_guvenli_alan` ilmek'i on bir
	# oyunun TEK aykırısı olarak durdurdu — hiçbir betik `SafeArea.paylar()`
	# çağırmıyordu, yani çentiğin ve alttaki ana ekran çubuğunun altına
	# çizilen her şey ya kesiliyor ya parmakla erişilemiyordu. Risk soyut
	# değil: oyun ekranının ÜST ŞERİDİNDE puan, en iyi skor ve DURAKLAT
	# düğmesi var; duraklat tam sağ üstte, yani çentiğin oturduğu bantta.
	#
	# PAY NİYE ZEMİNE DEĞİL İÇERİĞE UYGULANIYOR: `zemin` tam ekran kalmalı,
	# yoksa çentiğin yanlarında SİYAH BANTLAR doğar — arka plan rengi
	# ekranın tamamını doldurmaya devam ediyor, yalnız OKUNAN ve DOKUNULAN
	# katman içeri çekiliyor. İkisi aynı düğüm olsaydı biri ötekini bozardı.
	#
	# TEK YER OLMASININ SEBEBİ: üç ekran da (`_salona_don`, `_bolumler`,
	# `_oyna`) sütununu bu işlevin döndürdüğü düğüme ekliyor. Payı burada
	# uygulamak üçünü birden kapsar; üç yere ayrı ayrı yazmak, birini
	# düzeltip ötekini unutmanın kısa yolu olurdu (aynı ders `safe_area.gd`
	# künyesinde `ust_bosluk` için yazılı).
	#
	# Mevcut `offset_top = 96 / 120 / 40` gibi sayılar KALDI ve anlamları
	# değişti: artık ekran kenarından değil GÜVENLİ ALANIN kenarından
	# ölçülüyorlar. Çentiksiz cihazda ve masaüstünde `paylar()` sıfır
	# döndürür, yani yerleşim bugünküyle bire bir aynı kalır.
	var icerik := Control.new()
	icerik.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icerik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(icerik)
	# `paylar()` ağaca girmemiş düğüm için Vector4.ZERO döndürür — bu yüzden
	# çağrı add_child'DAN SONRA. Sırayı ters yazmak kusur üretmez, sessizce
	# HİÇBİR ŞEY YAPMAZ; bu deponun en pahalı kusur sınıfı tam olarak bu.
	var pay := SafeArea.paylar(icerik)
	icerik.offset_left = pay.x
	icerik.offset_top = pay.y
	icerik.offset_right = -pay.z
	icerik.offset_bottom = -pay.w
	return icerik


## SALON — oyunun ilk izlenimi.
## ⚠ SALON BİR MENÜ DEĞİL, OYUNUN KAPAK RESMİ. Sahibin eleştirisi
## ("görseller berbat") tam olarak jenerik menülere karşıydı: burada
## tezgâhın kendisi çiziliyor ve üç iplik, oyunun kuralını daha ilk
## saniyede gösteriyor.
func _salona_don() -> void:
	_temizle()
	_ekran = Ekran.SALON
	_kural = null
	_ses.muzik("salon")

	var kok := _zemin_kur()

	# ⚠ SALON ÜÇ BANDA BÖLÜNDÜ — VE BU BİR KUSURDAN SONRA.
	# İlk yazımda tezgâh TAM EKRAN arkaya çiziliyor, başlık ve düğmeler
	# onun ÜSTÜNE biniyordu. İlk yakalanan karede "İlmek" yazısı üç dolu
	# hücrenin üstünde duruyordu ve okunmuyordu; düğmeler dokumanın
	# yarısını örtüyordu. Kapılar bunu GÖRMEZ (taşma yok, örtüşme yok,
	# kontrast ölçümü yazıyı kendi kutusunda ölçer) — gören tek şey
	# referansa BAKMAKTI (`umuty-kendim-oynayabiliyorum`).
	#
	# Düzen artık dikey üç bant: BAŞLIK · DOKUMA ÖRNEĞİ · MENÜ. Dokuma
	# hiçbir yazının altında kalmıyor, hiçbir yazı onun üstünde durmuyor.
	var sutun := VBoxContainer.new()
	sutun.set_anchors_preset(Control.PRESET_FULL_RECT)
	sutun.offset_left = 44
	sutun.offset_right = -44
	sutun.offset_top = 96
	sutun.offset_bottom = -72
	sutun.add_theme_constant_override("separation", 10)
	sutun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(sutun)

	# ── BANT 1: AD VE TEK CÜMLE ──────────────────────────────────────────
	var baslik := Label.new()
	# ⚠ "İlmek" ÇEVRİLMEZ — markanın kendisi. Anlamı künyede, her dilde.
	baslik.text = "İlmek"
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.apply_label(baslik, "title", _renk("metin", Color(0.957, 0.925, 0.878)))
	sutun.add_child(baslik)

	var alt := Label.new()
	alt.text = tr("Bir sıra ancak üç ipliği de taşıyorsa gider.")
	alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.apply_label(alt, "caption", _renk("metin_soluk", Color(0.667, 0.608, 0.533)))
	sutun.add_child(alt)

	# ── BANT 2: DOKUMA ÖRNEĞİ — OYUNUN KAPAK RESMİ ───────────────────────
	# ⚠ BU SÜS DEĞİL, KURALIN KENDİSİ. Örnekte TAMAMLANMIŞ bir sıra (üç
	# ipliği de taşıyan) ve TIKALI bir sıra yan yana duruyor; oyuncu
	# düğmeye basmadan önce kuralı görüyor.
	var kare := AspectRatioContainer.new()
	kare.ratio = 1.0
	kare.stretch_mode = AspectRatioContainer.STRETCH_FIT
	kare.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kare.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sutun.add_child(kare)
	var tezgah := TahtaView.new()
	tezgah.kural = _salon_tahtasi()
	tezgah.salon_kipi = true
	kare.add_child(tezgah)

	var rekor := Label.new()
	rekor.text = "%s %d" % [tr("EN İYİ"), _kayit_i("en_iyi")]
	rekor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rekor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.apply_label(rekor, "caption", _renk("vurgu", Color(0.357, 0.439, 0.267)))
	sutun.add_child(rekor)

	# ── BANT 3: MENÜ ─────────────────────────────────────────────────────
	_salon_dugme(sutun, tr("SONSUZ"), "primary").pressed.connect(func():
		oyuna_gir(Kip.SONSUZ))
	_salon_dugme(sutun, tr("GÜNLÜK")).pressed.connect(func():
		oyuna_gir(Kip.GUNLUK))
	_salon_dugme(sutun, tr("BÖLÜM")).pressed.connect(_secime_gir)

	var alt_sira := HBoxContainer.new()
	alt_sira.alignment = BoxContainer.ALIGNMENT_CENTER
	alt_sira.add_theme_constant_override("separation", 14)
	alt_sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sutun.add_child(alt_sira)
	var b_ayar := _dugme_yap(tr("AYARLAR"))
	b_ayar.custom_minimum_size = Vector2(236, UiKit.TOUCH_MIN)
	b_ayar.pressed.connect(_ayarlar_ac)
	alt_sira.add_child(b_ayar)
	var b_kunye := _dugme_yap(tr("KÜNYE"))
	b_kunye.custom_minimum_size = Vector2(236, UiKit.TOUCH_MIN)
	b_kunye.pressed.connect(_kunye_ac)
	alt_sira.add_child(b_kunye)


## Salonun arkasındaki tezgâh — oynanmayan, yalnız BAKILAN bir dokuma.
## ⚠ SABİT: salon görsel tabana giriyor; rastgele olsaydı referans her
## koşuda kendiliğinden kırmızıya dönerdi (`umuty-zamana-bagli-referans`).
## ⚠ DESEN ÜÇ İPLİĞİ DE GÖSTERİR. Salon oyunun kapak resmi; kuralın üç
## rengi burada görünmezse kapak oyunu anlatmıyor demektir.
func _salon_tahtasi() -> IlmekKural:
	var k := Kural.new()
	k.kur(77001, 8)
	# Satır 2: ÜÇ İPLİĞİ DE taşıyan dolu bir sıra → GİDERDİ.
	# Satır 4: dolu ama yalnız İKİ iplik → TIKALI, kuralın görünür hâli.
	# Geri kalanı serbest dokuma: tahta boş durmasın, desen okunsun.
	var tam := [0, 1, 2, 0, 1, 2, 0, 1]
	var tikali := [0, 1, 0, 1, 0, 1, 0, 1]
	for t in k.en:
		k.tahta[2 * k.en + t] = tam[t]
		k.tahta[4 * k.en + t] = tikali[t]
	var serbest := [
		[0, 1, 0], [0, 2, 1], [1, 0, 2], [1, 6, 0], [1, 7, 1],
		[5, 0, 2], [5, 1, 0], [6, 2, 1], [6, 3, 2], [5, 6, 1],
		[6, 7, 0], [3, 0, 1], [3, 7, 2],
	]
	for h in serbest:
		k.tahta[int(h[0]) * k.en + int(h[1])] = int(h[2])
	return k


func _salon_dugme(sutun: VBoxContainer, metin: String, tur := "secondary") -> Button:
	var b := _dugme_yap(metin, tur)
	b.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN + 12)
	sutun.add_child(b)
	return b


## BÖLÜM SEÇİMİ — kaçıncı bölümdeyiz, hangisi açık.
## ⚠ KİLİT GÖRÜNÜR OLMALI, GİZLİ DEĞİL. Kilitli bölüm SİLİNMEZ, SÖNÜK
## çizilir ve "KİLİTLİ" yazar: oyuncu önünde ne olduğunu görsün.
func _secime_gir() -> void:
	_temizle()
	_ekran = Ekran.SECIM
	_kural = null
	var kok := _zemin_kur()
	var sutun := VBoxContainer.new()
	sutun.set_anchors_preset(Control.PRESET_FULL_RECT)
	sutun.offset_left = 56
	sutun.offset_right = -56
	sutun.offset_top = 120
	sutun.offset_bottom = -90
	sutun.add_theme_constant_override("separation", 14)
	sutun.alignment = BoxContainer.ALIGNMENT_CENTER
	sutun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(sutun)

	var baslik := Label.new()
	baslik.text = tr("BÖLÜM")
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.apply_label(baslik, "panel_title",
			_renk("metin", Color(0.957, 0.925, 0.878)))
	sutun.add_child(baslik)
	var alt := Label.new()
	alt.text = tr("Tahta hazır. Kaç hamlede çözersin?")
	alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.apply_label(alt, "caption",
			_renk("metin_soluk", Color(0.667, 0.608, 0.533)))
	sutun.add_child(alt)

	# ⚠ KÜNYE DÜĞMENİN İÇİNDE DEĞİL ALTINDA — VE BUNU CİHAZ GÖSTERDİ.
	# İlk yazımda düğme iki satırlıydı ("BÖLÜM 1\nHEDEF 1 · HAMLE 2").
	# Başsız karelerde sorunsuz görünüyordu ve `tasma.py` "taşma yok"
	# diyordu — o araç Control DİKDÖRTGENLERİNİ ölçer, yazının düğme
	# zemininden taşmasını değil. Emülatörde elle oynayınca ikinci satır
	# düğmenin yuvarlak kenarından DIŞARI taştı ve yarısı kesildi.
	# (`umuty-kapi-acik-yanilticidir`: geçitler yeşilken elle oynayınca
	#  oyuncuya görünür kusur çıkıyor.)
	# Düğme tek satır, künye altında ayrı bir etiket: yazı metriklerine
	# hiç güvenmeyen düzen.
	var acik := _kayit_i("bolum_acik")
	var cerceve := PanelContainer.new()
	UiKit.apply_panel(cerceve, _renk("zemin_alt", Color(0.141, 0.110, 0.090)))
	cerceve.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sutun.add_child(cerceve)
	var ic := MarginContainer.new()
	for kenar in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		ic.add_theme_constant_override(kenar, 22)
	cerceve.add_child(ic)
	var izgara := GridContainer.new()
	izgara.columns = 2
	izgara.add_theme_constant_override("h_separation", 16)
	izgara.add_theme_constant_override("v_separation", 14)
	ic.add_child(izgara)
	for i in Bolumler.sayi():
		var kunye: Dictionary = Bolumler.kunye(i)
		var kilitli: bool = i > acik
		var hucre := VBoxContainer.new()
		hucre.add_theme_constant_override("separation", 2)
		izgara.add_child(hucre)
		var b := _dugme_yap(tr("BÖLÜM %d") % (i + 1),
				"primary" if i == acik else "secondary")
		b.custom_minimum_size = Vector2(236, UiKit.TOUCH_MIN)
		b.disabled = kilitli
		if not kilitli:
			var no := i
			b.pressed.connect(func(): oyuna_gir(Kip.BOLUM, 0, no))
		hucre.add_child(b)
		var alt_yazi := Label.new()
		# ⚠ KİLİT YAZIYLA DA SÖYLENİYOR, YALNIZ SOLUKLUKLA DEĞİL: solukluk
		# tek başına renk körü ya da parlak ekranda okunmaz.
		alt_yazi.text = tr("KİLİTLİ") if kilitli else \
				("%s %d · %s %d" % [tr("HEDEF"), int(kunye["hedef"]),
						tr("HAMLE"), int(kunye["hamle"])])
		alt_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		alt_yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UiKit.apply_label(alt_yazi, "micro",
				_renk("metin_soluk", Color(0.667, 0.608, 0.533)))
		hucre.add_child(alt_yazi)

	_salon_dugme(sutun, tr("◄ GERİ")).pressed.connect(_salona_don)


func oyuna_gir(kip := Kip.SONSUZ, tohum := 0, bolum := -1) -> void:
	_temizle()
	_ekran = Ekran.OYUN
	_kip = kip
	_bitis_gosterildi = false
	_rekor_kirildi = false
	_bolum_no = maxi(bolum, 0)
	_temizlenen = 0
	_kural = Kural.new()
	if _kip == Kip.BOLUM:
		# ⚠ TAHTA `kur()`DAN SONRA YAZILIR — tohum yalnız PARÇA DİZİSİNİ
		# belirler. Künyesi `bolumler.gd` içinde; kanıt bu sıraya bağlı.
		var kunye: Dictionary = Bolumler.kunye(_bolum_no)
		_kural.kur(int(kunye["tohum"]), Bolumler.IZGARA)
		Bolumler.tahtayi_yaz(_kural, _bolum_no)
		_kalan_hamle = int(kunye["hamle"])
	else:
		_kural.kur(tohum if tohum != 0 else _tohum(), _izgara())
		_kalan_hamle = 0
	_ses.muzik("oyun")

	var kok := _zemin_kur()

	var sutun := VBoxContainer.new()
	sutun.set_anchors_preset(Control.PRESET_FULL_RECT)
	sutun.offset_left = 28
	sutun.offset_right = -28
	sutun.offset_top = 40
	sutun.offset_bottom = -32
	sutun.add_theme_constant_override("separation", 18)
	sutun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(sutun)

	# ── ÜST ŞERİT ────────────────────────────────────────────────────────
	var ust := HBoxContainer.new()
	ust.add_theme_constant_override("separation", 14)
	ust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sutun.add_child(ust)
	_puan_etiket = _fis(tr("PUAN"))
	_rekor_etiket = _fis(tr("EN İYİ"))
	ust.add_child(_puan_etiket)
	ust.add_child(_rekor_etiket)
	var bosluk := Control.new()
	bosluk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bosluk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(bosluk)
	if _kip == Kip.GUNLUK:
		var gun := _fis(_gun_etiketi())
		UiKit.apply_label(gun, "caption",
				_renk("vurgu", Color(0.357, 0.439, 0.267)))
		ust.add_child(gun)
	elif _kip == Kip.BOLUM:
		_bolum_etiket = _fis("")
		UiKit.apply_label(_bolum_etiket, "caption",
				_renk("vurgu", Color(0.357, 0.439, 0.267)))
		ust.add_child(_bolum_etiket)
	_dur_dugme = _dugme_yap(tr("DURAKLAT"))
	var b_dur := _dur_dugme
	b_dur.custom_minimum_size = Vector2(UiKit.TOUCH_MIN * 2.6, UiKit.TOUCH_MIN)
	b_dur.pressed.connect(_durakla_ac)
	ust.add_child(b_dur)

	# ── TAHTA ────────────────────────────────────────────────────────────
	# ⚠ KARE KAPSAYICI ŞART, "minf(size.x, size.y)" YETMEZ.
	# Ölçüldü (2026-11-19): BAŞSIZ koşuda görünüm alanı 1080×1920 DEĞİL,
	# 1920×1920 çıkıyor (`stretch/aspect="expand"` + penceresiz kip).
	# Tahta kendi dikdörtgeninin kısa kenarını kullanınca 1524 piksellik
	# bir ızgara çizdi ve ekrandan TAŞTI; ilk yakalanan karede sol sütun
	# ile üst şeridin yazısı kesikti. Düzen görünüm alanının TAM OLARAK
	# tasarım boyunda olduğuna DAYANAMAZ — cihaz çeşitliliği de aynı şeyi
	# söylüyor. `AspectRatioContainer` kareliği motora bırakıyor.
	var kare := AspectRatioContainer.new()
	kare.ratio = 1.0
	kare.stretch_mode = AspectRatioContainer.STRETCH_FIT
	kare.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kare.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sutun.add_child(kare)
	_tahta = TahtaView.new()
	_tahta.kural = _kural
	kare.add_child(_tahta)

	# ── İPUCU SATIRI — YAZI KANALI ───────────────────────────────────────
	# ⚠ METİN TEK BAŞINA ÖĞRETMEZ, AMA ÜÇÜNCÜ KANAL OLARAK İŞE YARAR.
	# Asıl öğreten şey tıkalı hattın EKSİK İPLİK renginde nabız atması
	# (görsel) ve o ipliğin notasının SUSMASI (ses); bu satır ikisini
	# DOĞRULAR. Üç kanal aynı cümleyi kurunca oyuncu bağı kurar.
	_ipucu = Label.new()
	_ipucu.text = tr("Bir sıra ancak üç ipliği de taşıyorsa gider.")
	_ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ipucu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ipucu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.apply_label(_ipucu, "caption",
			_renk("metin_soluk", Color(0.667, 0.608, 0.533)))
	sutun.add_child(_ipucu)

	# ── TEPSİ ────────────────────────────────────────────────────────────
	var tepsi := HBoxContainer.new()
	tepsi.alignment = BoxContainer.ALIGNMENT_CENTER
	tepsi.add_theme_constant_override("separation", 16)
	tepsi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sutun.add_child(tepsi)
	# ⚠ HER PARÇA SABİT BİR YUVANIN İÇİNDE — VE BU BİR ÖLÇÜM GEREĞİ.
	# Parçalar doğrudan `HBoxContainer`ın çocuğu olduğunda, bir tanesini
	# gizlemek KARDEŞLERİNİ YENİDEN YERLEŞTİRİYOR. `figureground.py`
	# figürü `visible = false` yapıp sahneyi yeniden çizerek ölçüyor;
	# kardeşler kayınca ölçtüğü fark artık o figürün maskesi değil,
	# bütün satırın kaymasının izi oluyor. Kapı 1,97:1 ve 2,23:1 gibi
	# sayılar üretiyordu ve "zemin" parlaklığını 0,06 ölçüyordu — oysa
	# arka plan neredeyse siyah (0,006). Yani sayılar yanlıştı.
	#
	# Bu, aracın KAYITLI kör noktası: sudoku-mozaik aynı sebeple o kapının
	# listesinde değil (künyesi `figureground.py` içinde). Orada çözüm
	# ölçümü başka yere taşımaktı; burada çözüm DÜZENİ düzeltmek, çünkü
	# parçalar gerçekten ayrı düğümler ve ölçülebilir olmaları gerekiyor.
	# Sabit yuva gizlemeyi yerel kılıyor: parça kaybolur, yuva durur.
	for i in Kural.TEKLIF:
		var yuva := Control.new()
		yuva.custom_minimum_size = Vector2(0, 240)
		yuva.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		yuva.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tepsi.add_child(yuva)
		var pv := ParcaView.new()
		pv.set_anchors_preset(Control.PRESET_FULL_RECT)
		pv.tutuldu.connect(_parca_tutuldu)
		yuva.add_child(pv)
		_parcalar.append(pv)

	_tazele()
	_ipucu_tazele()


func _izgara() -> int:
	var n := _kayit_i("izgara")
	return n if n in IZGARA_SECENEK else IZGARA_VARSAYILAN


## Günlük kipte tohum GÜNDEN gelir: herkeste aynı tahta ve aynı parça dizisi.
## ⚠ `QA_GUN` SABİTLEYİCİ. Tarih görsel tabana giriyor; sistem saatinden
## okunursa referans bir hafta sonra kendiliğinden kırmızıya döner —
## sudoku'da tam olarak bu oldu (`umuty-zamana-bagli-referans`).
func _tohum() -> int:
	if _kip == Kip.GUNLUK:
		if OS.get_environment("QA_GUN") != "":
			return 20260101
		var g := Time.get_date_dict_from_system(true)
		return int(g["year"]) * 10000 + int(g["month"]) * 100 + int(g["day"])
	return int(Time.get_unix_time_from_system()) ^ (randi() & 0xFFFF)


func _gun_etiketi() -> String:
	if OS.get_environment("QA_GUN") != "":
		return "2026-01-01"
	var g := Time.get_date_dict_from_system(true)
	return "%04d-%02d-%02d" % [int(g["year"]), int(g["month"]), int(g["day"])]


func _fis(metin: String) -> Label:
	var l := Label.new()
	l.text = metin
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.apply_label(l, "body", _renk("metin", Color.WHITE))
	return l


func _renk(rol: String, yedek: Color) -> Color:
	return UiKit.renk(rol, yedek)


# ── PERDELER ───────────────────────────────────────────────────────────────
func _dugme_yap(metin: String, tur := "secondary") -> Button:
	var b := Button.new()
	b.text = metin
	b.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
	# ⚠ BÜYÜME AŞAĞI: `UiKit.apply_button` düğmeyi TOUCH_MIN'e büyütür ve
	# büyümenin YARISI kadar YUKARI kaydırır; depo bu tuzağı beş ayrı yerde
	# ödedi (`umuty-dokunma-hedefi`).
	b.grow_vertical = Control.GROW_DIRECTION_END
	UiKit.apply_button(b, _renk("vurgu", Color(0.357, 0.439, 0.267)), tur, _font)
	b.pressed.connect(_dugme_sesi)
	return b


## Düğme sesi — ses + titreşim tek yerde; her düğme buraya bağlanıyor.
func _dugme_sesi() -> void:
	_ses.dugme()
	Hareket.dokun("hafif")


func _perde_kur(baslik: String) -> VBoxContainer:
	_perde_kapat()
	_perde = Control.new()
	_ustu.add_child(_perde)
	_perde.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_perde.mouse_filter = Control.MOUSE_FILTER_STOP
	var fon := ColorRect.new()
	_perde.add_child(fon)
	fon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fon.color = UiKit.perde_renk(0.80)
	fon.mouse_filter = Control.MOUSE_FILTER_STOP

	# ⚠ PANEL İÇERİĞİNE GÖRE BÜYÜR, SABİT BOYLA DEĞİL. Beş dilin
	# çevirileri Türkçeden uzun; sabit yükseklik birinde boşluk, ötekinde
	# taşma demek (`tasma.py` beş dili de ölçüyor).
	var orta := CenterContainer.new()
	_perde.add_child(orta)
	orta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	orta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Perde `_ustu` katmanında, yani `_zemin_kur()`un çentik payının DIŞINDA.
	# Pay burada da uygulanıyor ama YALNIZ ortalayıcıya: `_perde` ve `fon`
	# tam ekran kalmalı, çünkü ikisi de MOUSE_FILTER_STOP ile alttaki oyunu
	# kapatıyor. İçeri çekilseler kenar şeridine düşen dokunuş oyuna
	# GEÇERDİ — perdenin tek işi bunu engellemek.
	#
	# ÖNLEM, ÖLÇÜLMÜŞ BİR KUSUR DEĞİL: panel 640 birim genişlikte ve 1080
	# birimlik tuvalde ortada, yani yan paylardan uzak. Dikeyde içeriğine
	# göre büyüyor; uzun çevirilerde (beş dil) çentiğe yaklaşabilir. Pay
	# sıfır olan cihazda ve masaüstünde bu satırlar yerleşimi değiştirmez.
	var pay_perde := SafeArea.paylar(orta)
	orta.offset_left = pay_perde.x
	orta.offset_top = pay_perde.y
	orta.offset_right = -pay_perde.z
	orta.offset_bottom = -pay_perde.w
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	UiKit.apply_panel(panel, _renk("zemin_alt", Color(0.141, 0.110, 0.090)))
	orta.add_child(panel)

	var ic := MarginContainer.new()
	ic.add_theme_constant_override("margin_left", 30)
	ic.add_theme_constant_override("margin_right", 30)
	ic.add_theme_constant_override("margin_top", 28)
	ic.add_theme_constant_override("margin_bottom", 28)
	panel.add_child(ic)
	var sutun := VBoxContainer.new()
	sutun.add_theme_constant_override("separation", 16)
	sutun.alignment = BoxContainer.ALIGNMENT_CENTER
	ic.add_child(sutun)

	var b := Label.new()
	b.text = baslik
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.apply_label(b, "panel_title", _renk("metin", Color(0.957, 0.925, 0.878)))
	sutun.add_child(b)
	return sutun


func _perde_kapat() -> void:
	if _perde != null:
		_perde.queue_free()
		_perde = null


func _perde_dugme(sutun: VBoxContainer, metin: String, tur := "secondary") -> Button:
	var b := _dugme_yap(metin, tur)
	sutun.add_child(b)
	return b


func _perde_yazi(sutun: VBoxContainer, metin: String, rol := "body") -> Label:
	var l := Label.new()
	l.text = metin
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiKit.apply_label(l, rol, _renk("metin_soluk", Color(0.741, 0.690, 0.616)))
	sutun.add_child(l)
	return l


func _ayarlar_ac() -> void:
	var s := _perde_kur(tr("AYARLAR"))
	# ⚠ ANAHTARLAR DÖNGÜDEN DEĞİL, TEK TEK VE HARFİ HARFİNE YAZILIR.
	# Değişkenle kurulan anahtar hiçbir tarayıcıya görünmez;
	# `tools/qa/olu_anahtar.py` onu "okunuyor, hiç yazılmıyor" diye
	# raporlar ve ayar sessizce ölür (`umuty-olu-anahtar`).
	var b_ses := _perde_dugme(s, "")
	_ayar_yaz(b_ses, "ses_acik", "SES")
	b_ses.pressed.connect(func():
		_kayit_yaz("ses_acik", not _kayit_b("ses_acik"))
		_ayar_yaz(b_ses, "ses_acik", "SES")
		_ses.seviyeleri_uygula())
	var b_muzik := _perde_dugme(s, "")
	_ayar_yaz(b_muzik, "muzik_acik", "MÜZİK")
	b_muzik.pressed.connect(func():
		_kayit_yaz("muzik_acik", not _kayit_b("muzik_acik"))
		_ayar_yaz(b_muzik, "muzik_acik", "MÜZİK")
		_ses.seviyeleri_uygula())
	var b_hap := _perde_dugme(s, "")
	_ayar_yaz(b_hap, "haptic_on", "TİTREŞİM")
	b_hap.pressed.connect(func():
		# ⚠ ANAHTAR ADI MOTORUNKİYLE BİREBİR: `Hareket.haptik_acik()` tam
		# olarak "haptic_on" okuyor. Bir harf farkı ayarı ölü bırakır.
		_kayit_yaz("haptic_on", not _kayit_b("haptic_on"))
		_ayar_yaz(b_hap, "haptic_on", "TİTREŞİM"))
	# ⚠ IZGARA ZORLUK KALDIRACIDIR, EŞİK DEĞİL (GDD §5). Üç renk kuralı
	# ayarlanamaz; ölçüm onu yumuşatmanın oyunu dekora çevirdiğini
	# gösterdi (E2 adayı: kazanç +%13,7 → −%1,5).
	var b_izgara := _perde_dugme(s, "")
	_izgara_yaz(b_izgara)
	b_izgara.pressed.connect(func():
		var i := IZGARA_SECENEK.find(_izgara())
		_kayit_yaz("izgara", IZGARA_SECENEK[(i + 1) % IZGARA_SECENEK.size()])
		_izgara_yaz(b_izgara))
	var dil := _perde_dugme(s, "%s · %s" % [tr("DİL"), Loc.locale_name()])
	dil.pressed.connect(func():
		# ⚠ ARKADAKİ EKRAN DA YENİLENMELİ. Etiketlere ZATEN ÇEVRİLMİŞ dize
		# yazılıyor (`l.text = tr(...)`), yani Godot'nun otomatik yeniden
		# çevirisi devreye girmiyor; yalnız perdeyi yeniden kurmak altta
		# eski dilde bir ekran bırakıyordu. Perde, ekran yeniden kurulduktan
		# SONRA açılıyor ki oyuncu ayarlarda kalsın.
		Loc.toggle()
		match _ekran:
			Ekran.SALON:
				_salona_don()
			Ekran.SECIM:
				_secime_gir()
			Ekran.OYUN:
				_hud_dili_tazele()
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
	# İKİ ADIM ŞART: geri alınamaz ve onay kutusu yok. İlk dokunuş düğmeyi
	# UYARIYA çevirir, ikincisi siler. Sonsuz kipin en iyisi ve açılan
	# bölümler saatlerin karşılığıdır; tek dokunuşla gitmemeli.
	#
	# ⚠ SİLDİKTEN SONRA EKRAN YENİDEN KURULMAK ZORUNDA. Kayıt gidince ekranda
	# eski en iyi skorun durması "silinmedi" izlenimi verir — oyuncu için
	# sonuç çalışmayan düğmeyle aynıdır.
	var sil_hazir := [false]
	var b_sil := _perde_dugme(s, tr("VERİLERİ SIFIRLA"))
	b_sil.pressed.connect(func():
		if not sil_hazir[0]:
			sil_hazir[0] = true
			b_sil.text = tr("EMİN MİSİN? DOKUN")
			return
		if _sb != null and _sb.has_method("wipe"):
			_sb.call("wipe")
		get_tree().reload_current_scene())
	_perde_dugme(s, tr("KAPAT"), "primary").pressed.connect(_perde_kapat)


## ⚠ DURUM YAZIYLA DA TAŞINIR, YALNIZ RENKLE DEĞİL: renk körü oyuncuya
## açık/kapalı farkı yalnız renkle söylenemez.
func _ayar_yaz(b: Button, anahtar: String, etiket: String) -> void:
	b.text = "%s · %s" % [tr(etiket),
			tr("AÇIK") if _kayit_b(anahtar) else tr("KAPALI")]


func _izgara_yaz(b: Button) -> void:
	b.text = "%s · %d×%d" % [tr("IZGARA"), _izgara(), _izgara()]


## ⚠ GİZLİLİK METNİ OYUNUN İÇİNDE DE OLMAK ZORUNDA — VE BU BİR BAĞLANTI
## DEĞİL, METİN. KVKK md. 10 veri sorumlusunun KİMLİĞİNİ bildirmeyi ister;
## "veri toplamıyoruz" demek bunu tek başına karşılamaz, oyuncunun
## başvuracağı bir muhatap belli olmalı. Uydurma bir adres yazmak (depoda
## karşılığı olmayan bir URL) mağaza incelemesinde ÖLÜ BAĞLANTI olurdu.
## Tek geçerli kaynak `docs/PRIVACY_POLICY.md`; buradaki metin onunla aynı
## şeyi söylüyor ve `tools/qa/magaza.py` oyun içinde bu metnin VARLIĞINI
## denetliyor.
##
## ⚠ ÖVÜNME DEĞİL KANIT: "sekiz bölümün çözülebilirliği kanıtlandı" satırı
## bir pazarlama cümlesi değil; `tests/bolum_test.gd` her koşuda sekizini
## yeniden çözüyor. Depoda karşılığı olmayan bir iddia künyeye yazılmaz.
func _kunye_ac() -> void:
	var s := _perde_kur(tr("KÜNYE"))
	for satir in [
			tr("İlmek: dokumanın en küçük birimi — halının düğümü."),
			"",
			tr("— GİZLİLİK —"),
			tr("Bu oyun HİÇBİR kişisel veri toplamaz."),
			tr("İnternet bağlantısı kullanılmaz; analiz yoktur."),
			tr("Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider."),
			tr("Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz."),
			tr("Veri sorumlusu: Umut Amal · Türkiye"),
			"umutamalusa@gmail.com",
			"",
			tr("Motor: Godot Engine (MIT)"),
			tr("Müzik ve ses efektleri: Umuty (özgün)"),
			tr("Sekiz bölümün çözülebilirliği oyunun kendi modeliyle kanıtlandı."),
			tr("Yazı tipi ve sesler: ayrıntılar lisans dosyasında."),
			"Space Grotesk · SIL Open Font License 1.1",
			"THIRD_PARTY_LICENSES.txt"]:
		var l := _perde_yazi(s, String(satir), "micro")
		if String(satir).begins_with("—"):
			l.modulate = _renk("vurgu", Color(0.357, 0.439, 0.267))
	_perde_dugme(s, tr("KAPAT"), "primary").pressed.connect(_perde_kapat)


func _durakla_ac() -> void:
	if _ekran != Ekran.OYUN:
		return
	var s := _perde_kur(tr("DURAKLAT"))
	_perde_dugme(s, tr("DEVAM"), "primary").pressed.connect(_perde_kapat)
	_perde_dugme(s, tr("YENİDEN")).pressed.connect(func():
		oyuna_gir(_kip, 0, _bolum_no))
	_perde_dugme(s, tr("AYARLAR")).pressed.connect(_ayarlar_ac)
	_perde_dugme(s, tr("ÇIK")).pressed.connect(func():
		if _kip == Kip.BOLUM:
			_secime_gir()
		else:
			_salona_don())


# ── SÜRÜKLEME ──────────────────────────────────────────────────────────────
func _parca_tutuldu(i: int, yerel: Vector2, parmak_no := -1) -> void:
	if _kural == null or _kural.bitti or _perde != null:
		return
	if i < 0 or i >= _parcalar.size():
		return
	var pv: IlmekParcaView = _parcalar[i]
	if pv.parca < 0 or pv.soluk:
		return
	_suruklenen = i
	_parmak_no = parmak_no
	_ses.al()
	Hareket.dokun("hafif")


func _input(e: InputEvent) -> void:
	if _suruklenen < 0 or _tahta == null:
		return
	# ⚠ BAŞKA PARMAĞIN OLAYI YOK SAYILIR (künyesi `_parmak_no` yanında).
	if e is InputEventScreenDrag \
			and (e as InputEventScreenDrag).index != _parmak_no:
		return
	if e is InputEventScreenTouch \
			and (e as InputEventScreenTouch).index != _parmak_no:
		return
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		_onizle(_parmak(e))
	elif (e is InputEventMouseButton and not (e as InputEventMouseButton).pressed) \
			or (e is InputEventScreenTouch and not (e as InputEventScreenTouch).pressed):
		_birak(_parmak(e))


func _parmak(e: InputEvent) -> Vector2:
	if e is InputEventMouseMotion:
		return (e as InputEventMouseMotion).global_position
	if e is InputEventMouseButton:
		return (e as InputEventMouseButton).global_position
	if e is InputEventScreenDrag:
		return (e as InputEventScreenDrag).position
	if e is InputEventScreenTouch:
		return (e as InputEventScreenTouch).position
	return Vector2.ZERO


## Parmağın altındaki hücre — AMA PARÇANIN SOL ÜSTÜ DEĞİL.
## ⚠ PARMAK PARÇAYI ÖRTER. Yerleşim noktası parmağın BİRAZ ÜSTÜNE
## alınıyor; yoksa oyuncu nereye koyduğunu göremez. Bu bir süs değil,
## dokunmatik yerleştirmenin temel kuralı.
## ⚠ PARÇA İNDİSİ ARGÜMANLA GELİR, `_suruklenen`DEN OKUNMAZ — VE BU BİR
## KUSURDAN SONRA. İlk yazımda işlev `_parcalar[_suruklenen]` okuyordu;
## `_birak` ise ilk işi olarak `_suruklenen = -1` yapıp SONRA bu işlevi
## çağırıyordu. GDScript'te `dizi[-1]` hata vermez, SON ÖGEYİ döndürür
## (ölçüldü) — yani bırakma anında parçanın ölçüsü ÜÇÜNCÜ YUVADAN
## alınıyordu. Sonuç: ön izleme doğru yeri gösteriyor, parça BAŞKA yere
## düşüyor; fark yalnız sürüklenen parça ile üçüncü yuvanın sınır kutusu
## FARKLIYSA ortaya çıkıyor, bu yüzden elle denemede kolayca kaçıyor
## (cihaz denememde ikisinin ölçüsü tesadüfen aynı kolona denk geldi).
## Ne hata basar ne kapı kırmızıya döner — sessiz yol kusuru.
func _hedef_hucre(parmak: Vector2, parca_i := -1) -> Vector2i:
	var ix: int = parca_i if parca_i >= 0 else _suruklenen
	if ix < 0 or ix >= _parcalar.size():
		return Vector2i(-1, -1)
	var pv: IlmekParcaView = _parcalar[ix]
	var o := pv.olcu()
	# ⚠ PARMAK GLOBAL, TAHTA YEREL — VE BU KUSUR CİHAZDA YAKALANDI.
	# `hucre_bul()` tahtanın KENDİ dikdörtgenine göre hesap yapıyor; buraya
	# görünüm alanı koordinatı verilince hücre hep aralık dışına düşüyor ve
	# `(-1,-1)` dönüyordu. Sonuç: sürükleme hiçbir şey yapmıyordu, hiçbir
	# kapı bunu görmedi ve ilk cihaz denemesinde ekran %0,0 değişti.
	# Künye burada duruyor çünkü dönüşümü unutmak sessiz bir kusurdur:
	# ne hata basar ne de kapı kırmızıya döner.
	var yerel := _tahta.get_global_transform().affine_inverse() * parmak
	var h := _tahta.hucre_bul(yerel - Vector2(0.0, _tahta._hucre * 0.9))
	if h.x < 0:
		return h
	# Parçayı parmağın etrafında ORTALA.
	return Vector2i(h.x - (o.x - 1) / 2, h.y - (o.y - 1) / 2)


func _onizle(parmak: Vector2) -> void:
	var pv: IlmekParcaView = _parcalar[_suruklenen]
	var h := _hedef_hucre(parmak)
	if h.x < -3 or h.y < -3:
		_tahta.onizleme = {}
	else:
		_tahta.onizleme = {"parca": pv.parca, "iplik": pv.iplik,
				"s": h.x, "t": h.y,
				"gecerli": _kural.sigar_mi(pv.parca, h.x, h.y)}
	_tahta.queue_redraw()


# ── OLAYLAR VE KANALLARI ───────────────────────────────────────────────────
## Parça bırakıldı. ⚠ KANALLAR BURADA GÖRÜNÜR (künye dosya başında).
func _birak(parmak: Vector2) -> void:
	var i := _suruklenen
	_suruklenen = -1
	_parmak_no = -1
	_tahta.onizleme = {}
	var pv: IlmekParcaView = _parcalar[i]
	# ⚠ İNDİS AÇIKÇA GEÇİLİYOR: `_suruklenen` bir satır yukarıda −1 oldu.
	var h := _hedef_hucre(parmak, i)
	if h.x < 0 or not _kural.sigar_mi(pv.parca, h.x, h.y):
		_gecersiz_bildir(pv)
		return
	var p := _kural.koy(i, h.x, h.y)
	if p < 0.0:
		_gecersiz_bildir(pv)
		return
	# KANAL 1 ses · KANAL 2 titreşim · KANAL 3 ölçek (boşalan yuva çöker)
	_ses.yerlesti()
	Hareket.dokun("hafif")
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(pv, "scale", Vector2(0.86, 0.86), 0.07)
	tw.tween_property(pv, "scale", Vector2.ONE, 0.10)
	for hat in _kural.son_temizlenen:
		_tahta.mekik_at(hat)
	var olay_yazdi := false
	if not _kural.son_temizlenen.is_empty():
		_temizlik_oldu(_kural.son_temizlenen.size())
		olay_yazdi = true
	elif not _kural.son_tikali.is_empty():
		var eksik: Array[int] = _kural.eksik_iplikler(_kural.son_tikali[0])
		if not eksik.is_empty():
			_tikali_bildir(eksik[0])
			olay_yazdi = true
	_temizlenen += _kural.son_temizlenen.size()
	if _kip == Kip.BOLUM:
		_kalan_hamle -= 1
	_tazele()
	# ⚠ OLAY YAZDIYSA İPUCUNU EZME — VE BU BİR KUSURDAN SONRA.
	# İlk yazımda `_ipucu_tazele()` burada KOŞULSUZ çağrılıyordu ve
	# `_temizlik_oldu`nun dokuz satır önce AYNI KAREDE yazdığı ödül
	# cümlesini ("%d sıra dokundu") siliyordu. Beş dile çevrilmiş o dize
	# oyuncuya HİÇ görünmüyordu. Dahası `his.py` "hat gitti" olayında
	# `yazı` kanalını SAYIYORDU: statik analiz gövdedeki atamayı görüyor,
	# sonraki eziciyi görmüyor — yani kapı ölü bir kanalı yeşil sayıyordu.
	# Metin, olayın kendi zamanlayıcısıyla geri dönüyor (`_ipucu_birak`).
	if not olay_yazdi:
		_ipucu_tazele()
	# ⚠ SIRA ÖNEMLİ: ÖNCE KAZANMA. Son hamlede hem hedef tamamlanıp hem
	# bütçe bitebilir; o anda "hamle bitti" demek oyuncunun kazandığı
	# bölümü elinden almaktır.
	if _kip == Kip.BOLUM and not _bitis_gosterildi:
		var hedef: int = int(Bolumler.kunye(_bolum_no).get("hedef", 1))
		if _temizlenen >= hedef:
			_bolum_bitti(true)
			return
		if _kalan_hamle <= 0 or _kural.bitti:
			# ⚠ SEBEBİ DOĞRU SÖYLE. Tahta tıkandıysa oyuncunun hamlesi
			# kalmış olabilir; ona "HAMLE BİTTİ" demek yanlış bilgi verir
			# ve neyi yanlış yaptığını aramasına yol açar.
			_bolum_bitti(false, _kural.bitti and _kalan_hamle > 0)
			return
		return
	if _kural.bitti and not _bitis_gosterildi:
		_bitis_ac()


## Hat dokundu ve GİTTİ — oyunun ödül anı.
## ⚠ EN ÇOK KANAL BU OLAYDA. `his.py` hiyerarşiyi de ölçüyor: büyük olay
## küçüğünden DAHA ÇOK kanal almalı, yoksa oyuncu yanlış şeyi öğrenir.
func _temizlik_oldu(kac: int) -> void:
	_ses.temizlendi(kac)
	Hareket.dokun("sert" if kac >= 2 else "orta")
	if _ipucu != null:
		_ipucu.text = tr("%d sıra dokundu") % kac
		_ipucu.modulate = _renk("vurgu", Color(0.357, 0.439, 0.267))
		var tw := create_tween()
		tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(_ipucu, "modulate", Color.WHITE, 0.45)
		_ipucu_birak(1.6)


## ⚠ OYUNUN EN ÖNEMLİ GERİ BİLDİRİMİ — PAZARLIK KONUSU DEĞİL (GDD §7).
## Hat DOLU ama gitmedi. Dört kanal aynı cümleyi kurar:
##   ses       → eksik ipliğin NOTASI susar (yuvası boş geçer)
##   titreşim  → İKİ KISA darbe: bir SORU, bir hata sesi değil
##   yazı      → "SARI İPLİK eksik" (renk körlüğünde tek taşıyıcı)
##   ışık      → yazı eksik ipliğin renginde yanar, tahtada hat nabız atar
func _tikali_bildir(eksik: int) -> void:
	_ses.tikali(eksik)
	_titresim_soru()
	if _ipucu != null:
		_ipucu.text = tr("%s eksik") % Loc.iplik_ad(eksik)
		_ipucu.modulate = TahtaView.IPLIK_RENK[eksik]
		var tw := create_tween()
		tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(_ipucu, "modulate", Color.WHITE, 0.7)


## İKİ KISA DARBE — "bir şey eksik" ritmi.
## ⚠ TEK UZUN DARBE "YANLIŞ YAPTIN" DER. Oyuncu yanlış yapmadı; kural
## böyle. Fark kasıtlı ve GDD §7 tablosunda yazılı ("iki kısa (soru)").
## ⚠ İKİNCİ DARBE GERÇEK BİR BEKLEMEDEN SONRA: aynı karede iki
## `vibrate_handheld` tek darbeye dönüşür (ikincisi birincinin üstüne
## yazar) ve soru ritmi hiç duyulmaz — sessiz bir yol kusuru.
func _titresim_soru() -> void:
	Hareket.dokun("hafif")
	var agac := get_tree()
	if agac == null:
		return
	await agac.create_timer(0.13).timeout
	Hareket.dokun("hafif")


## Buraya konmaz. ⚠ TİTREŞİM YOK, VE BU BİR KARAR (GDD §7). Her olaya
## titreşim koymak titreşimi anlamsızlaştırır; ceza sinyali oyuncunun
## denemesini cezalandırırdı.
func _gecersiz_bildir(pv: IlmekParcaView) -> void:
	_ses.gecersiz()
	pv.modulate = Color(1.0, 1.0, 1.0, 0.55)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(pv, "modulate", Color.WHITE, 0.22)
	_tahta.queue_redraw()


func _bitis_ac() -> void:
	_bitis_gosterildi = true
	var puan := int(_kural.puan)
	# ⚠ REKOR `_tazele()` İÇİNDE, GEÇİLDİĞİ ANDA YAZILIYOR; burada yalnız
	# KUTLAMA kararı veriliyor ve karar BAYRAKTAN okunuyor.
	# Ara bir sürümde "puan >= en_iyi" yazıyordu ve YANLIŞTI: rekor anında
	# yazıldığı için o ifade BERABERLİĞİ de rekor sayıyordu — oyuncu eski
	# rekorunu tam tutturunca "YENİ REKOR" görüyordu. Bayrak yalnız rekor
	# GERÇEKTEN kırıldığında kalkıyor.
	var rekor: bool = _rekor_kirildi
	_ses.bitti()
	Hareket.dokun("agir")
	_ses.muzik("bitis")
	if rekor:
		_ses.rekor()
	var s := _perde_kur(tr("TIKANDI"))
	_perde_yazi(s, tr("Hiçbir parça sığmıyor."))
	var l := _perde_yazi(s, "%s %d · %s %d"
			% [tr("PUAN"), puan, tr("HAMLE"), _kural.hamle], "body")
	l.modulate = _renk("metin", Color(0.957, 0.925, 0.878))
	if rekor:
		var r := _perde_yazi(s, tr("YENİ REKOR"), "panel_title")
		r.modulate = _renk("vurgu", Color(0.357, 0.439, 0.267))
		var tw := create_tween()
		tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(r, "scale", Vector2(1.06, 1.06), 0.18)
		tw.tween_property(r, "scale", Vector2.ONE, 0.18)
	_perde_dugme(s, tr("TEKRAR DENE"), "primary").pressed.connect(func():
		oyuna_gir(_kip))
	_perde_dugme(s, tr("ÇIK")).pressed.connect(_salona_don)


## Bölüm bitti — kazandı ya da bütçe tükendi.
## ⚠ KAYBETMEK CEZA DEĞİL. "HAMLE BİTTİ" diyor, "başarısız" demiyor; ve
## tahtanın son hâli ekranda duruyor ki oyuncu nerede şaştığını görsün.
func _bolum_bitti(kazandi: bool, tikandi := false) -> void:
	_bitis_gosterildi = true
	var kunye: Dictionary = Bolumler.kunye(_bolum_no)
	var hedef: int = int(kunye.get("hedef", 1))
	if kazandi:
		_ses.temizlendi(2)
		Hareket.dokun("sert")
		# ⚠ AÇILAN BÖLÜM YALNIZ İLERİ GİDER. `set_value` ile doğrudan
		# yazmak, eski bir bölümü tekrar oynayınca ilerlemeyi GERİ alırdı.
		if _bolum_no + 1 > _kayit_i("bolum_acik"):
			_kayit_yaz("bolum_acik", _bolum_no + 1)
	else:
		_ses.bitti()
		Hareket.dokun("agir")
	_ses.muzik("bitis" if not kazandi else "salon")
	var baslik: String = tr("TAMAMLANDI")
	if not kazandi:
		baslik = tr("TIKANDI") if tikandi else tr("HAMLE BİTTİ")
	var s := _perde_kur(baslik)
	if tikandi:
		_perde_yazi(s, tr("Hiçbir parça sığmıyor."))
	var l := _perde_yazi(s, "%s · %s" % [tr("BÖLÜM %d") % (_bolum_no + 1),
			tr("%d / %d sıra") % [_temizlenen, hedef]], "body")
	l.modulate = _renk("metin", Color(0.957, 0.925, 0.878))
	if kazandi:
		var tw := create_tween()
		tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(l, "scale", Vector2(1.06, 1.06), 0.18)
		tw.tween_property(l, "scale", Vector2.ONE, 0.18)
		if _bolum_no + 1 < Bolumler.sayi():
			_perde_dugme(s, tr("SONRAKİ"), "primary").pressed.connect(func():
				oyuna_gir(Kip.BOLUM, 0, _bolum_no + 1))
	_perde_dugme(s, tr("YENİDEN")).pressed.connect(func():
		oyuna_gir(Kip.BOLUM, 0, _bolum_no))
	_perde_dugme(s, tr("ÇIK")).pressed.connect(_secime_gir)


# ── TAZELEME ───────────────────────────────────────────────────────────────
func _tazele() -> void:
	if _kural == null:
		return
	if _puan_etiket != null:
		_puan_etiket.text = "%s %d" % [tr("PUAN"), int(_kural.puan)]
	if _rekor_etiket != null:
		# ⚠ GÖSTERİLEN REKOR KAYDEDİLMİŞ OLMAK ZORUNDA.
		# İlk yazımda satır `max(kayıtlı, anlık)` gösteriyordu ama `en_iyi`
		# yalnız tahta TIKANINCA yazılıyordu. Oyuncu rekorunu ekranda
		# görüyor, duraklattan ÇIK diyor ve gördüğü sayı kayboluyordu —
		# ekranda yazanla kayıtta olan ayrışıyordu. Artık rekor geçildiği
		# ANDA yazılıyor; ekrandaki sayı her zaman kayıtlı olan.
		# ⚠ SONSUZ/GÜNLÜK'E ÖZEL: bölüm kipinde puan bir başarı ölçüsü
		# değil (hedef hat sayısı), rekor listesine girmez.
		var p_an := int(_kural.puan)
		if _kip != Kip.BOLUM and p_an > _kayit_i("en_iyi"):
			_kayit_yaz("en_iyi", p_an)
			# ⚠ KUTLAMA KARARI BURADA ALINIR, BİTİŞTE DEĞİL.
			# Rekor artık geçildiği ANDA yazıldığı için bitişte
			# "puan >= en_iyi" demek BERABERLİĞİ de rekor sayardı
			# (oyuncu eski rekorunu tam tutturunca "YENİ REKOR" görürdü).
			# Bayrak, rekorun bu oyunda GERÇEKTEN kırıldığını söylüyor.
			_rekor_kirildi = true
		_rekor_etiket.text = "%s %d" % [tr("EN İYİ"), _kayit_i("en_iyi")]
	if _bolum_etiket != null and _kip == Kip.BOLUM:
		var kunye: Dictionary = Bolumler.kunye(_bolum_no)
		_bolum_etiket.text = "%s · %s %d · %s %d" % [
				tr("BÖLÜM %d") % (_bolum_no + 1),
				tr("HEDEF"), int(kunye.get("hedef", 1)),
				tr("HAMLE"), _kalan_hamle]
	for i in _parcalar.size():
		var pv: IlmekParcaView = _parcalar[i]
		var p: int = _kural.teklif[i] if i < _kural.teklif.size() else -1
		var ip: int = _kural.renkler[i] if i < _kural.renkler.size() else 0
		# ⚠ "YERİ YOK" GÖRÜNÜR OLMALI. Oyuncu her parçayı tek tek tahtaya
		# sürükleyip denemek zorunda kalmamalı; sığmayan parça SÖNÜK çizilir.
		pv.kur(i, p, ip, p >= 0 and not _kural.yeri_var_mi(i))
	if _tahta != null:
		_tahta.queue_redraw()


## Olay metnini `sure` saniye sonra bırak — satır tahtanın durumuna döner.
## ⚠ TAHTAYI YENİDEN OKUYOR, ESKİ METNİ SAKLAMIYOR: bekleme sırasında
## oyuncu başka hamle yapmış olabilir ve saklanan metin o anda YANLIŞ olur.
func _ipucu_birak(sure: float) -> void:
	var agac := get_tree()
	if agac == null:
		return
	var hedef := _ipucu
	await agac.create_timer(sure).timeout
	if is_instance_valid(hedef) and hedef == _ipucu:
		_ipucu_tazele()


## Oyun ekranındaki sabit yazıları yeniden kur — dil değişince çağrılır.
## ⚠ OYUN EKRANINI YENİDEN KURMUYORUZ: tahta ve teklifler oyuncunun
## oyunudur, dil düğmesi onu sıfırlayamaz. Yalnız YAZILAR tazeleniyor.
func _hud_dili_tazele() -> void:
	if _dur_dugme != null:
		_dur_dugme.text = tr("DURAKLAT")
	_tazele()
	_ipucu_tazele()


## İpucu satırı — tahtada tıkalı hat VARSA onu, yoksa kuralı yazar.
func _ipucu_tazele() -> void:
	if _ipucu == null or _kural == null:
		return
	var tik: Array = _kural.tikali_hatlar()
	if tik.is_empty():
		_ipucu.text = tr("Bir sıra ancak üç ipliği de taşıyorsa gider.")
		return
	var eksik: Array[int] = _kural.eksik_iplikler(tik[0])
	if not eksik.is_empty():
		_ipucu.text = tr("%s eksik") % Loc.iplik_ad(eksik[0])


# ── KAYIT ──────────────────────────────────────────────────────────────────
func _kayit_i(anahtar: String) -> int:
	if _sb != null and _sb.has_method("get_value"):
		return int(_sb.call("get_value", anahtar, 0))
	return 0


func _kayit_b(anahtar: String) -> bool:
	if _sb != null and _sb.has_method("get_value"):
		return bool(_sb.call("get_value", anahtar, true))
	return true


func _kayit_yaz(anahtar: String, deger) -> void:
	if _sb != null and _sb.has_method("set_value"):
		_sb.call("set_value", anahtar, deger)


# ── ÖLÇÜM KANCASI ──────────────────────────────────────────────────────────
## ⚠ BOOL DÖNDÜRMEK ZORUNDA. `shoot.gd` dönüşe bakıyor; void dönen kanca
## "ekran açılamadı" sayılıyor ve kare hiç alınmıyor.
##
## ⚠ BU ADLARIN `tools/qa/visual.py` HEDEF LİSTESİNDE DE OLMASI GEREKİR.
## Kanca tek başına bir kapı değildir; listelenmeyen ekran hiç ölçülmez.
func qa_ekran(ad: String) -> bool:
	match ad:
		"salon":
			_salona_don()
			return true
		"oyun":
			oyuna_gir(Kip.SONSUZ, QA_TOHUM)
			return true
		"tikali":
			# Kuralın görünür olduğu ekran: dolu ama GİTMEYEN bir sıra.
			# ⚠ BOŞ KARE TUZAĞI: "ekran açıldı" demek "ekranda bir şey var"
			# demek değil; referans oyunun TEK CÜMLESİNİ göstermeli
			# (`umuty-bos-kare-tuzagi`).
			oyuna_gir(Kip.SONSUZ, QA_TOHUM)
			var n: int = _kural.en
			for t in n:
				_kural.tahta[t] = 0 if t < n / 2 else 1
			_tazele()
			_ipucu_tazele()
			return true
		"gunluk":
			oyuna_gir(Kip.GUNLUK)
			return true
		"secim":
			# Bölüm seçimi AYRI bir çizim yolu: kilitli/açık düğmeler,
			# ilerleme durumu. Listelenmezse hiç ölçülmez.
			# ⚠ İLERLEME SABİTLENİYOR. Ekran kayıttan besleniyor; oyuncunun
			# (ya da bir testin) ilerlemesi referansı değiştirirdi ve taban
			# kendiliğinden kırmızıya dönerdi — sudoku'da tarih yüzünden
			# tam olarak bu yaşandı (`umuty-zamana-bagli-referans`).
			# Değer 2: karede hem AÇIK hem KİLİTLİ düğme görünsün.
			_kayit_yaz("bolum_acik", 2)
			_secime_gir()
			return true
		"bolum":
			oyuna_gir(Kip.BOLUM, 0, 3)
			return true
		"bolum_bitti":
			oyuna_gir(Kip.BOLUM, 0, 0)
			_temizlenen = int(Bolumler.kunye(0).get("hedef", 1))
			_bolum_bitti(true)
			return true
		"ayarlar":
			oyuna_gir(Kip.SONSUZ, QA_TOHUM)
			_ayarlar_ac()
			return true
		"kunye":
			_salona_don()
			_kunye_ac()
			return true
		"durakla":
			oyuna_gir(Kip.SONSUZ, QA_TOHUM)
			_durakla_ac()
			return true
		"bitis":
			oyuna_gir(Kip.SONSUZ, QA_TOHUM)
			# Tahtayı tıka: hiçbir parça sığmasın.
			for h in _kural.tahta.size():
				_kural.tahta[h] = h % Kural.RENK
			_kural.bitti = true
			_bitis_ac()
			return true
	return false


## `tools/qa/figureground.py` için: oyuncunun İZLEDİĞİ figürler.
## ⚠ BOŞ DİZİ DÖNDÜRMEK "KANCA YOK" DEMEKTEN BETERDİR: kapı koşar,
## hiçbir şey ölçmez ve YEŞİL yanar. Payanda'da tam olarak bu oldu
## (`docs/KALAN_ISLER.md` §0z-az).
func qa_figure_nodes() -> Array:
	var out: Array = []
	for pv in _parcalar:
		if pv != null and is_instance_valid(pv):
			out.append(pv)
	return out

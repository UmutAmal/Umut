class_name PayandaSes
extends Node
## SES — oyunun duyulan tarafı.
##
## ═══════════════════════════════════════════════════════════════════════════
## TEMAS SESİ HİZALAMAYI SÖYLER — VE BU BİR OYNANIŞ KARARI
## ═══════════════════════════════════════════════════════════════════════════
## Bu oyunda oyuncunun bildiği tek şey "ne kadar iyi hizaladım". Ekranda
## bunun göstergesi var (çubuk), ama ses de TAŞIMALI: mükemmel oturan kat
## TOK ve alçak, kayan kat SÜRTÜNMELİ ve tiz duyulmalı. Oyuncu ekrana
## bakmadan, yalnız kulağıyla, hizalamasının iyi olup olmadığını anlar.
##
## Karşılığı kodda: `temas(oran)` tek bir dosya çalmaz; hizalama oranına
## göre bankadan seçer ve perdeyi kaydırır.
##
## ⚠ BUS'LAR DÜZENDEN GELİR, ÇALIŞMA ANINDA YARATILMAZ. Çalışma anında
## `AudioServer.add_bus()` ile doğan bus VARSAYILAN ayarlarla gelir ve
## `default_bus_layout.tres`teki ÖLÇÜLMÜŞ trim ile Duck (SFX sidechain)
## atlanır. `release_gate.py` bunu denetliyor. Aşağıdaki `_bus_var` yalnız
## SAVUNMA (düzen hiç yüklenemezse).
##
## ⚠ YOLLAR TAM YAZILIR, PARÇA BİRLEŞTİRİLMEZ. Biçim dizgisiyle kurulan yol
## depodaki hiçbir tarayıcıya görünmez: `icerik.py` "0 referans" der,
## `olu_varlik.py` dosyaları "ölü" sayıp sildirir
## (`umuty-olu-varlik-taramasi-tuzagi`). Bedeli birkaç uzun satır.

const BANK := {
	"birak": ["res://assets/audio/sfx/birak_1.ogg",
			  "res://assets/audio/sfx/birak_2.ogg"],
	"temas_iyi": ["res://assets/audio/sfx/temas_iyi_1.ogg",
				  "res://assets/audio/sfx/temas_iyi_2.ogg",
				  "res://assets/audio/sfx/temas_iyi_3.ogg"],
	"temas_orta": ["res://assets/audio/sfx/temas_orta_1.ogg",
				   "res://assets/audio/sfx/temas_orta_2.ogg"],
	"temas_kotu": ["res://assets/audio/sfx/temas_kotu_1.ogg",
				   "res://assets/audio/sfx/temas_kotu_2.ogg"],
	"kesil": ["res://assets/audio/sfx/kesil_1.ogg",
			  "res://assets/audio/sfx/kesil_2.ogg"],
	"denge": ["res://assets/audio/sfx/denge.ogg"],
	"devrildi": ["res://assets/audio/sfx/devrildi.ogg"],
	"dugme": ["res://assets/audio/sfx/dugme_1.ogg",
			  "res://assets/audio/sfx/dugme_2.ogg"],
	"hedef": ["res://assets/audio/sfx/hedef.ogg"],
	"rekor": ["res://assets/audio/sfx/rekor.ogg"],
}
const MUZIK := {
	"salon": "res://assets/audio/music/payanda_salon.ogg",
	"oyun": "res://assets/audio/music/payanda_oyun.ogg",
	"yuksek": "res://assets/audio/music/payanda_yuksek.ogg",
	"bitis": "res://assets/audio/music/payanda_bitis.ogg",
}
const HAVUZ := 8

var _bank: Dictionary = {}
var _havuz: Array = []
var _i := 0
var _sira: Dictionary = {}
var _muzik: AudioStreamPlayer
var _muzik_ad := ""
var _sb: Node


func _ready() -> void:
	_sb = get_node_or_null("/root/SaveBus")
	_bus_var("SFX")
	_bus_var("Music")
	for ad in BANK:
		var liste: Array = []
		for y in BANK[ad]:
			if ResourceLoader.exists(String(y)):
				liste.append(load(String(y)))
		if not liste.is_empty():
			_bank[ad] = liste
	for _j in HAVUZ:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_havuz.append(p)
	_muzik = AudioStreamPlayer.new()
	_muzik.bus = "Music"
	add_child(_muzik)
	seviyeleri_uygula()


func _bus_var(ad: String) -> void:
	if AudioServer.get_bus_index(ad) >= 0:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, ad)
	AudioServer.set_bus_send(i, "Master")


## ⚠ HAVUZDAN SEÇİM SIRAYLA, RASTGELE DEĞİL. Rastgele seçim aynı örneği
## arka arkaya iki-üç kez verebiliyor ve tam da kaçınmak istediğimiz
## "matkap" etkisini üretiyor.
func cal(ad: String, db := 0.0, perde := 1.0) -> void:
	var liste = _bank.get(ad, null)
	if liste == null or (liste as Array).is_empty():
		return
	var k := int(_sira.get(ad, 0))
	_sira[ad] = (k + 1) % (liste as Array).size()
	var p: AudioStreamPlayer = _havuz[_i]
	_i = (_i + 1) % _havuz.size()
	p.stream = (liste as Array)[k]
	p.volume_db = db
	p.pitch_scale = clampf(perde, 0.5, 2.0)
	p.play()


## TEMAS — hizalama oranı (0 kötü … 1 mükemmel) sesi SEÇER ve PERDELER.
## Üç ayrı banka + perde kayması: ses, ekrandaki çubuğun söylediğini
## bağımsız bir kanaldan tekrar söyler (GDD §7, olay başına ≥3 kanal).
func temas(oran: float) -> void:
	var o := clampf(oran, 0.0, 1.0)
	var ad := "temas_kotu"
	if o > 0.86:
		ad = "temas_iyi"
	elif o > 0.55:
		ad = "temas_orta"
	# Kötü hizalama TİZ, iyi hizalama ALÇAK duyulur.
	cal(ad, -1.0, 1.18 - o * 0.26)
	if o < 0.86:
		# Kesilen parçanın sesi AYRI bir olay: ne kadar kesildiyse o kadar
		# yüksek. Oyuncu kaybettiği şeyi duyar.
		cal("kesil", -8.0 + (1.0 - o) * 7.0, 1.0 + (1.0 - o) * 0.2)


func muzik(ad: String) -> void:
	if _muzik_ad == ad and _muzik.playing:
		return
	var yol: String = String(MUZIK.get(ad, ""))
	if yol.is_empty() or not ResourceLoader.exists(yol):
		return
	var akis = load(yol)
	if akis is AudioStreamOggVorbis:
		(akis as AudioStreamOggVorbis).loop = ad != "bitis"
	_muzik_ad = ad
	_muzik.stream = akis
	_muzik.play()


func muzik_durdur() -> void:
	_muzik_ad = ""
	_muzik.stop()


## ⚠ OKUNAN ANAHTAR YAZILIR DA. Ayar ekranı aynı anahtarları kullanır;
## biri okuyup öteki yazmazsa ayar HİÇBİR ŞEY YAPMAZ ve bunu hiçbir test
## görmez (`umuty-olu-anahtar`: night-hunt'ın 24 silahından 22'si bu
## yüzden erişilemezdi).
func seviyeleri_uygula() -> void:
	var ses_acik := true
	var muzik_acik := true
	if _sb != null and _sb.has_method("get_value"):
		ses_acik = bool(_sb.call("get_value", "ses_acik", true))
		muzik_acik = bool(_sb.call("get_value", "muzik_acik", true))
	var i_sfx := AudioServer.get_bus_index("SFX")
	if i_sfx >= 0:
		AudioServer.set_bus_mute(i_sfx, not ses_acik)
	var i_mus := AudioServer.get_bus_index("Music")
	if i_mus >= 0:
		AudioServer.set_bus_mute(i_mus, not muzik_acik)

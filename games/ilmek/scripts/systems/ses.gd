class_name IlmekSes
extends Node
## İLMEK — SES VE TİTREŞİM.
##
## ═══════════════════════════════════════════════════════════════════════════
## BU DOSYA BİR GERİ BİLDİRİM KATMANI DEĞİL, KURALIN KENDİSİDİR
## ═══════════════════════════════════════════════════════════════════════════
## GDD §7'nin tek büyük riski: *oyuncu neden temizlenmediğini anlamazsa
## oyun bozuk sanılır.* Bu dosya o cümleyi metinsiz söyleyen iki kanalı
## (ses + titreşim) taşıyor; üçüncüsü görsel katmanda (`tahta_view.gd`,
## eksik ipliğin renginde nabız).
##
## ⚠ HER İPLİĞİN KENDİ NOTASI VE KENDİ ZAMAN YUVASI VAR.
##     iplik 0 kırmızı → C4 · 1. yuva
##     iplik 1 mavi    → E4 · 2. yuva
##     iplik 2 sarı    → G4 · 3. yuva
## Hat gidince üçü de çalar (akort TAMAMLANIR). Hat dolu ama gitmiyorsa
## eksik ipliğin yuvası SUSAR — yerinde yalnız kuru bir tık duyulur.
## Oyuncu iki duymada "sarı yuva susuyorsa sarı eksik" bağını kurar.
##
## ⚠ BU AYRIM ÜRETİMDE ÖLÇÜLÜYOR, UMUT EDİLMİYOR:
## `tools/assets/ilmek_ses.py` eksik ipliğin yuvasındaki enerjiyi Goertzel
## ile ölçüp akortla karşılaştırıyor (ölçülen ×119 · ×3798 · ×516, eşik
## ×6) ve ÖLÇÜMÜN KENDİSİNİ de sınıyor: "notayı kaldırmadım, kıstım"
## kusurunu üretip reddettiriyor (×3,1 → RET). Tek yönlü geçen bir ölçüm
## yargı değildir (`umuty-karsit-test-kapisi`).
##
## ⚠ YOLLAR TAM YAZILIR, PARÇA BİRLEŞTİRİLMEZ. Biçim dizgisiyle kurulan
## yol depodaki hiçbir tarayıcıya görünmez: `icerik.py` "0 referans" der,
## `olu_varlik.py` dosyaları ölü sayıp sildirir
## (`umuty-olu-varlik-taramasi-tuzagi`).
##
## ⚠ BUS'LAR DÜZENDEN GELİR. Çalışma anında `AudioServer.add_bus()` ile
## doğan bus VARSAYILAN ayarlarla gelir ve `default_bus_layout.tres`teki
## ÖLÇÜLMÜŞ trim (SFX +9,0 dB) ile Duck atlanır. `_bus_var` yalnız savunma.

const BANK := {
	"al": ["res://assets/audio/sfx/al_1.ogg",
		   "res://assets/audio/sfx/al_2.ogg"],
	"yerlesti": ["res://assets/audio/sfx/yerlesti_1.ogg",
				 "res://assets/audio/sfx/yerlesti_2.ogg",
				 "res://assets/audio/sfx/yerlesti_3.ogg"],
	"gecersiz": ["res://assets/audio/sfx/gecersiz_1.ogg",
				 "res://assets/audio/sfx/gecersiz_2.ogg"],
	"dugme": ["res://assets/audio/sfx/dugme_1.ogg",
			  "res://assets/audio/sfx/dugme_2.ogg"],
	"akort": ["res://assets/audio/sfx/akort_1.ogg",
			  "res://assets/audio/sfx/akort_2.ogg"],
	"seri": ["res://assets/audio/sfx/seri.ogg"],
	"bitti": ["res://assets/audio/sfx/bitti.ogg"],
	"rekor": ["res://assets/audio/sfx/rekor.ogg"],
	# ⚠ EKSİK İPLİĞE GÖRE ÜÇ AYRI DOSYA. Tek bir "hata" sesi olsaydı
	# oyuncu "gitmedi"yi duyardı ama "NEDEN gitmedi"yi duymazdı; oyunun
	# öğretmesi gereken şey tam olarak ikincisi.
	"tikali_0": ["res://assets/audio/sfx/tikali_0.ogg"],
	"tikali_1": ["res://assets/audio/sfx/tikali_1.ogg"],
	"tikali_2": ["res://assets/audio/sfx/tikali_2.ogg"],
}
const MUZIK := {
	"salon": "res://assets/audio/music/ilmek_salon.ogg",
	"oyun": "res://assets/audio/music/ilmek_oyun.ogg",
	"bitis": "res://assets/audio/music/ilmek_bitis.ogg",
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
## "matkap" etkisini üretiyor — bu oyunda parça koyma sesi bir oturumda
## yüzlerce kez duyuluyor.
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


# ── OLAYLAR — YALNIZ SES ───────────────────────────────────────────────────
## ⚠ TİTREŞİM BU DOSYADA DEĞİL, OLAYIN KENDİSİNDE (`main.gd`).
##
## İlk yazımda `Hareket.dokun()` çağrıları buradaydı ve mimari olarak
## düzgün görünüyordu ("his katmanı tek yerde"). İki sebeple taşındı:
##
##  1. TİTREŞİM KARARI OLAYA AİTTİR, SES BANKASINA DEĞİL. "Geçersiz
##     hamlede titreşim YOK" bir tasarım kararıdır (GDD §7) ve ses
##     dosyalarının yanında değil, olayın yanında okunmalı.
##  2. ÖLÇÜLEBİLİRLİK. `tools/qa/his.py` olay başına KAÇ KANAL
##     bağlandığını fonksiyon GÖVDESİNDEN okuyor. Kanallar sarmalayıcının
##     içine saklanırsa araç "1 kanal" der; bu, ölçümü yanıltmak için
##     kod yazmak değil, ölçülemez kod yazmaktır. Depo aynı sınıf körlüğü
##     beş kez ödedi (künyesi `his.py` içinde).
##
## Buradaki işlevler yalnız DOĞRU ÖRNEĞİ seçer; kanal kararı çağıranda.
func al() -> void:
	cal("al", -3.0)


func yerlesti() -> void:
	cal("yerlesti")


## Buraya konmaz — BOĞUK (GDD §7). ⚠ Tiz bir "hata" sesi değil: oyuncu
## bir şey deniyor, suç işlemiyor.
func gecersiz() -> void:
	cal("gecersiz", -2.0)


## Hat dokundu ve GİTTİ — akort tamamlanır. `kac` birden fazlaysa
## (kesişen satır + sütun) ikinci, daha tiz bir akort da duyulur.
func temizlendi(kac: int) -> void:
	if kac >= 2:
		cal("seri")
	else:
		cal("akort")


## ⚠ OYUNUN EN ÖNEMLİ SESİ — PAZARLIK KONUSU DEĞİL (GDD §7).
## Hat DOLU ama gitmedi: eksik ipliğin YUVASI susar.
func tikali(eksik_iplik: int) -> void:
	# ⚠ ANAHTAR DİZGİSİ BİÇİMLE KURULMUYOR. `"tikali_%d" % i` yazsaydım
	# `icerik.py` üç dosyayı da "0 referans" sayar, `olu_varlik.py` ölü
	# bilip sildirirdi (`umuty-olu-varlik-taramasi-tuzagi`).
	match eksik_iplik:
		0:
			cal("tikali_0", -1.0)
		1:
			cal("tikali_1", -1.0)
		2:
			cal("tikali_2", -1.0)


func bitti() -> void:
	cal("bitti")


func rekor() -> void:
	cal("rekor")


func dugme() -> void:
	cal("dugme", -4.0)


# ── MÜZİK ──────────────────────────────────────────────────────────────────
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

class_name SudokuSes
extends Node
## SES — oyunun duyulan tarafı.
##
## ═══════════════════════════════════════════════════════════════════════════
## RAKAM TONLARI PENTATONİK, VE BU BİR OYNANIŞ KARARI
## ═══════════════════════════════════════════════════════════════════════════
## Sudoku'da oyuncu saniyede iki tuşa basabiliyor. Rastgele ya da diyatonik
## perdelerde bu gürültüdür; PENTATONİK dizide hangi iki nota üst üste gelirse
## gelsin uyumlu kalır (dizide yarım ses ve artık dörtlü yok). Tonlar
## `tools/assets/sudoku_ses.py` ile ÜRETİLDİ — hiçbir hazır paket "aynı
## dizide, art arda basıldığında uyumlu kalan N nota" vermiyor.
##
## ⚠ BUS'LAR DÜZENDEN GELİR, ÇALIŞMA ANINDA YARATILMAZ. Çalışma anında
## `AudioServer.add_bus()` ile doğan bus VARSAYILAN ayarlarla gelir ve
## `default_bus_layout.tres`teki ÖLÇÜLMÜŞ trim ile Duck (SFX sidechain)
## atlanır. `release_gate.py` bunu denetliyor; depo bu kusuru bir kez ödedi.
## Aşağıdaki `_bus_var` yalnız SAVUNMA (düzen hiç yüklenemezse).
##
## ⚠ HAVUZ ŞART. Tek oynatıcı olsaydı hızlı ardışık rakam sesleri BİRBİRİNİ
## KESERDİ; oto-not bir karede onlarca hücre değiştiriyor.

## ⚠ YOLLAR TAM YAZILIR, PARÇA BİRLEŞTİRİLMEZ.
##
## İlk yazımda yollar `SFX_YOL + BANK[ad]` diye çalışma anında birleşiyordu.
## Kod çalışıyordu ama depodaki HİÇBİR tarayıcı bu dosyaları göremiyordu:
## `icerik.py` "0 referans — tarama kapsamı dışı" dedi, `olu_varlik.py` da
## otuz ses dosyasını "ölü varlık" sayardı. Deponun bildiği bir tuzak
## (`umuty-olu-varlik-taramasi-tuzagi`): biçim dizgisiyle kurulan yol
## görünmez olur, sonra birisi "kullanılmıyor" diye siler.
##
## Çözüm aracı değiştirmek değil KODU ÖLÇÜLEBİLİR yazmaktır. Tam yol yazmanın
## bedeli birkaç uzun satır; kazancı her tarayıcının dosyaları görmesi.
## ÇEŞİTLİLİK HAVUZU — tekrar eden olay birden çok dosyaya bağlanır.
##
## Bir oturumda arayüz tıkı binlerce, karo sesi yüzlerce kez çalıyor. Aynı
## dalga biçimini üst üste duymak kulakta "matkap" etkisi yapıyor. Havuzlu
## olaylar sıklıklarına göre seçildi; nadir olaya varyant koymak paketi
## boşuna büyütür.
const BANK := {
	"koy": ["res://assets/audio/sfx/koy_1.ogg",
			"res://assets/audio/sfx/koy_2.ogg",
			"res://assets/audio/sfx/koy_3.ogg"],
	"dugme": ["res://assets/audio/sfx/dugme_1.ogg",
			  "res://assets/audio/sfx/dugme_2.ogg",
			  "res://assets/audio/sfx/dugme_3.ogg"],
	"kalem": ["res://assets/audio/sfx/kalem_1.ogg",
			  "res://assets/audio/sfx/kalem_2.ogg",
			  "res://assets/audio/sfx/kalem_3.ogg"],
	"hata": ["res://assets/audio/sfx/hata_1.ogg",
			 "res://assets/audio/sfx/hata_2.ogg"],
	"sil": ["res://assets/audio/sfx/sil.ogg"],
	"grup": ["res://assets/audio/sfx/grup.ogg"],
	"bitis": ["res://assets/audio/sfx/bitis.ogg"],
	"ipucu": ["res://assets/audio/sfx/ipucu.ogg"],
	"geri": ["res://assets/audio/sfx/geri.ogg"],
	"seri": ["res://assets/audio/sfx/seri.ogg"],
}
const MUZIK := {
	"salon": "res://assets/audio/music/sudoku_salon.ogg",
	"tahta": "res://assets/audio/music/sudoku_tahta.ogg",
	"gece": "res://assets/audio/music/sudoku_gece.ogg",
	"bitis": "res://assets/audio/music/sudoku_bitis.ogg",
}
## Rakam tonları — on altı dosya, tam yolla. Döngüyle kurulan yol yine
## görünmez olurdu; liste uzun ama ÖLÇÜLEBİLİR.
const RAKAM_YOL := [
	"res://assets/audio/sfx/rakam_01.ogg", "res://assets/audio/sfx/rakam_02.ogg",
	"res://assets/audio/sfx/rakam_03.ogg", "res://assets/audio/sfx/rakam_04.ogg",
	"res://assets/audio/sfx/rakam_05.ogg", "res://assets/audio/sfx/rakam_06.ogg",
	"res://assets/audio/sfx/rakam_07.ogg", "res://assets/audio/sfx/rakam_08.ogg",
	"res://assets/audio/sfx/rakam_09.ogg", "res://assets/audio/sfx/rakam_10.ogg",
	"res://assets/audio/sfx/rakam_11.ogg", "res://assets/audio/sfx/rakam_12.ogg",
	"res://assets/audio/sfx/rakam_13.ogg", "res://assets/audio/sfx/rakam_14.ogg",
	"res://assets/audio/sfx/rakam_15.ogg", "res://assets/audio/sfx/rakam_16.ogg",
]
const HAVUZ := 12

var _bank: Dictionary = {}
var _rakam: Array = []
var _havuz: Array = []
var _i := 0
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
	for y2 in RAKAM_YOL:
		var ys := String(y2)
		_rakam.append(load(ys) if ResourceLoader.exists(ys) else null)
	for _j in HAVUZ:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_havuz.append(p)
	_muzik = AudioStreamPlayer.new()
	_muzik.bus = "Music"
	# ⚠ DÖNGÜ AKIŞIN KENDİ BAYRAĞIYLA. `finished.connect(play)` zinciri
	# sarmada bir kare boşluk bırakıyor (aurora'nın künyesinde ölçülmüş).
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
## "matkap" etkisini üretiyor. Sıra ile dönmek o olasılığı sıfırlar.
var _sira: Dictionary = {}

func cal(ad: String, db := 0.0) -> void:
	var liste = _bank.get(ad, null)
	if liste == null or (liste as Array).is_empty():
		return
	var k := int(_sira.get(ad, 0))
	_sira[ad] = (k + 1) % (liste as Array).size()
	var p: AudioStreamPlayer = _havuz[_i]
	_i = (_i + 1) % _havuz.size()
	p.stream = (liste as Array)[k]
	p.volume_db = db
	p.play()


## Rakam tonu — perde rakamı gösterir, yani ses de bilgi taşır.
func rakam(d: int, db := -2.0) -> void:
	var i := clampi(d - 1, 0, _rakam.size() - 1)
	if i < 0 or _rakam[i] == null:
		cal("koy", db)
		return
	var p: AudioStreamPlayer = _havuz[_i]
	_i = (_i + 1) % _havuz.size()
	p.stream = _rakam[i]
	p.volume_db = db
	p.play()


## Müzik değiştir. Aynı parça çalıyorsa DOKUNMAZ — yeniden başlatmak
## oyuncuya "bir şey bozuldu" hissi verir.
func muzik(ad: String) -> void:
	if _muzik_ad == ad and _muzik.playing:
		return
	var yol: String = String(MUZIK.get(ad, ""))
	if yol.is_empty():
		return
	if not ResourceLoader.exists(yol):
		return
	var akis = load(yol)
	if akis is AudioStream:
		# Döngü bayrağı AKIŞTA: Vorbis akışı kendi başına döner, kare boşluğu
		# olmaz. `bitis` parçası döngüsüz (tek kutlama).
		if akis is AudioStreamOggVorbis:
			(akis as AudioStreamOggVorbis).loop = ad != "bitis"
	_muzik_ad = ad
	_muzik.stream = akis
	_muzik.play()


func muzik_durdur() -> void:
	_muzik_ad = ""
	_muzik.stop()


## Ayarlardan gelen ses/müzik açık-kapalı durumunu uygular.
## ⚠ Okunan anahtar YAZILIR DA: ayar ekranı aynı anahtarları kullanıyor,
## biri okuyup öteki yazmazsa ayar hiçbir şey yapmaz (`umuty-olu-anahtar`).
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

class_name NightAudio
extends Node
## SES SİSTEMİ — havuzlu, konumsal, öncelikli.
##
## NEDEN TEK SİSTEM: her düğümün kendi `AudioStreamPlayer`ını kurması iki sorun
## doğurur. (1) Aynı anda on düşman ölürse on ses üst üste biner ve çıkış
## kırpılır; (2) sesler ne zaman kesileceğini bilmez. Burada sabit bir havuz
## var: boş oynatıcı yoksa, YENİ ses eskisinden ÖNCELİKLİYSE en düşük öncelikli
## olanı devralır. Böylece patlama sesi asla bir ayak sesine kurban gitmez.
##
## KONUMSAL: dünya sesleri `AudioStreamPlayer2D` ile çalınır. Ekranın sağında
## patlayan varil sağdan duyulur — oyuncu bakmadığı yönü DUYARAK öğrenir.
## Bu bir süs değil, gece oyununda bilgi kanalıdır.
##
## PERDE OYNATMA: aynı dosyayı arka arkaya aynı perdeden çalmak "makine" hissi
## verir. Her çalışta küçük rastgele perde/ses kaydırması uygulanır.

const DIR := "res://assets/audio/"
const POOL := 14

## ad -> [öncelik, temel_ses_dB, perde_oynaması]
const SES := {
	"atis_tabanca":  [8, -4.0, 0.06],
	"atis_pompali":  [8, -3.0, 0.05],
	"atis_tufek":    [8, -3.5, 0.05],
	"sarjor":        [5, -8.0, 0.03],
	"bos_tetik":     [4, -12.0, 0.04],
	"isabet_et":     [6, -7.0, 0.12],
	"isabet_tas":    [5, -10.0, 0.14],
	"isabet_varil":  [6, -7.0, 0.10],
	"patlama":       [10, -1.0, 0.07],
	"uluma":         [7, -6.0, 0.09],
	"tislama":       [6, -9.0, 0.10],
	"olum":          [6, -6.0, 0.13],
	"uzuv_kopma":    [5, -8.0, 0.15],
	"dalga_basi":    [9, -5.0, 0.02],
	"oyun_sonu":     [10, -3.0, 0.0],
}

var _streams := {}
var _pool: Array[AudioStreamPlayer2D] = []
var _prio: Array[int] = []
var _amb: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	for ad in SES.keys():
		var s: AudioStream = load(DIR + ad + ".ogg")
		if s != null:
			_streams[ad] = s
	for i in POOL:
		var p := AudioStreamPlayer2D.new()
		# BUS: hiç atanmamıştı, yani tüm atış/vuruş sesleri doğrudan Master'a
		# gidiyordu ve `default_bus_layout.tres`teki ölçülmüş SFX trim'i hiç
		# uygulanmıyordu. Havuzdaki akış her çağrıda değişir; yine de bu
		# oyunun havuz seslerinin tamamı SFX kategorisinde (ortam ayrı).
		p.bus = "SFX"
		# MENZİL: 1280 px genişlikte bir kadran var; 1400 px'te ses tükenirse
		# ekran kenarındaki olay duyulmaz hâle gelir.
		p.max_distance = 2200.0
		p.attenuation = 1.2
		add_child(p)
		_pool.append(p)
		_prio.append(-1)
		p.finished.connect(_free_slot.bind(i))
	# ORTAM: ayrı ve sürekli. Havuzdan yer kapmaz, yoksa bir patlama gece
	# sesini kesebilirdi.
	_amb = AudioStreamPlayer.new()
	var a: AudioStream = load(DIR + "gece_ortam.ogg")
	if a != null:
		if a is AudioStreamOggVorbis:
			(a as AudioStreamOggVorbis).loop = true
		_amb.stream = a
		# Ortam kendi bus'ında: ad kuralı "gece_ortam" dosyasını göremiyor,
		# bu yüzden `bus.py::ACIK` ve `SesBus.ACIK` onu açıkça işaretliyor.
		# Ölçüm: -26.3 LUFS, hedef -22 → bus +4.3 dB taşıyor.
		_amb.bus = SesBus.bus(a.resource_path)
		_amb.volume_db = -60.0
		add_child(_amb)
		_amb.play()
	# MÜZİK: ortamdan SONRA kurulur ki iki blok birbirine karışmasın.
	# (Kurulum yazıp çağırmamak bu deponun en sık kusuru — bkz. yetenek
	# sisteminin `main.gd`de hiç çağrılmadığı dönem.)
	_muzigi_kur()

func _free_slot(i: int) -> void:
	_prio[i] = -1

## Dünyada bir noktada ses çal. `at` boşsa ekran merkezinden çalar.
## `perde`: 1.0 = tabloda tanımlı doğal perde. Sıfırdan farklıysa rastgele
## titreşimin ÜSTÜNE çarpan olarak biner.
##
## NEDEN EKLENDİ: araştırma bulgusu — "ses tek katman, SABİT PERDE, üstelik
## yanlış anda". Perde bir bilgi kanalıdır: nereye vurduğun (kafa tiz, bacak
## pes), kombonun kaçıncı adımında olduğun, düşmanın ne kadar hasarlı olduğu.
## Sabit perdede bu bilginin tamamı kayboluyordu.
func play(ad: String, at := Vector2.INF, vol_off := 0.0, perde := 1.0) -> void:
	if not _streams.has(ad):
		return
	var cfg: Array = SES[ad]
	var prio: int = int(cfg[0])
	var slot := -1
	for i in _pool.size():
		if _prio[i] < 0:
			slot = i
			break
	if slot < 0:
		# HAVUZ DOLU: en düşük öncelikliyi bul; yeni ses ondan üstünse devral.
		var low := 0
		for i in _pool.size():
			if _prio[i] < _prio[low]:
				low = i
		if _prio[low] >= prio:
			return                      # daha önemli sesleri kesmeyiz
		slot = low
	var p := _pool[slot]
	p.stream = _streams[ad]
	p.volume_db = float(cfg[1]) + vol_off
	var j: float = float(cfg[2])
	# Rastgele titreşim TEKDÜZELİĞİ kırar, `perde` ise BİLGİ taşır. İkisi
	# çarpılır: bilgi korunur, tekdüzelik yine kırılır.
	p.pitch_scale = clampf((1.0 + _rng.randf_range(-j, j)) * perde, 0.4, 3.0)
	if at == Vector2.INF:
		p.position = Vector2.ZERO
		p.attenuation = 0.0
	else:
		p.global_position = at
		p.attenuation = 1.2
	_prio[slot] = prio
	# Havuzun akışı her çağrıda değişiyor (15 dosya, 14 yuva). Bugün hepsi SFX
	# kategorisinde, ama kurulumdaki sabit atamaya güvenmek bir gün yeni bir
	# ses eklenince sessizce yanlış bus'a giderdi — kural tek yerde dursun.
	SesBus.yonlendir(p)
	p.play()

## Gece ortamı: `night` 0→1 arttıkça belirginleşir. Gece bu oyunda mekanik;
## sesin de bunu anlatması gerekir, yoksa oyuncu değişimi yalnız HUD'dan görür.
func set_night(night: float) -> void:
	if _amb == null:
		return
	_amb.volume_db = lerpf(-34.0, -13.0, clampf(night, 0.0, 1.0))


# ═══════════════════════════════════════════════════════════════════════════
# MÜZİK
# ═══════════════════════════════════════════════════════════════════════════
#
# ÖLÇÜLDÜ (2026-10-31): bu oyunda 16 ses efekti ve SIFIR müzik dosyası vardı —
# 104 içerik kalemine 16 ses, sekiz oyunun EN İNCESİ. Gece temalı bir
# nişancıda müziğin yokluğu bir süs eksiği değil, TÜRÜN TEMEL ARACININ
# yokluğu: gerilim müzikle kurulur, ses efektiyle yalnız DOĞRULANIR.
#
# PARÇALAR İNDİRİLMEDİ, ÜRETİLDİ. `tools/assets/muzik.py` bu depoya ait özgün
# bir sentez motoru ve night-hunt kimliği ORADA ZATEN TANIMLIYDI
# (`KIMLIKLER["night-hunt"]` — frigyen · 74 BPM · 16 ölçü · boğuk testere bas
# + seyrek FM çan + kick). Yani varlık değil ÇAĞRI eksikti: üretece night-hunt
# satırı yazılmış, hiç koşturulmamıştı. Hazır telifsiz parça sevk etmemenin
# gerekçesi o dosyanın başında yazılı ve lisans değil KİMLİK sorunu.
#
# ÖLÇÜM (üreteç kendi raporluyor, `/Volumes/ZA/.umuty-log/nh_muzik.log`):
#   süre 51,9 sn · tepe 0,72 · dikiş 0,0212 (eşik 0,05) · ölçülebilir kusur yok
# Bus tarafı: `tools/qa/bus.py night-hunt` → Music ölçülen −15,5 LUFS, hedef
# −16, trim −0,5 ("zaten hedefte"). MÜZİKAL yargı dinleyende — bu dosyayı
# yazan sesi duyamaz ve duyuyormuş gibi yapmıyor.
#
# ⚠ TUZAK — ÜRETEÇ VARSAYILAN HÂLDE TEKRARLANABİLİR DEĞİL.
# Besteci `np.random.default_rng(abs(hash(ad)) % 2**31)` ile tohumlanıyor ve
# Python'da `hash(str)` HER SÜREÇTE yeniden tohumlanır. Aynı komut iki koşumda
# İKİ FARKLI parça yazar. İki bağlamın ayrışması tam bundan yararlanıyor, ama
# dosyaları yeniden üretmek isteyen kişi tohumu SABİTLEMEK ZORUNDA:
#     PYTHONHASHSEED=1 python3 tools/assets/muzik.py --oyun night-hunt \
#       --cikti games/night-hunt/assets/audio/music/night_tema.ogg
#     PYTHONHASHSEED=2 python3 tools/assets/muzik.py --oyun night-hunt \
#       --cikti games/night-hunt/assets/audio/music/night_menu.ogg
# Tohum verilmezse parça sessizce değişir ve "neden başka duyuluyor"
# sorusunun izi kalmaz.
#
# ⚠ BAYAT İÇE AKTARMA: yeni `.ogg` eklendiğinde Godot `--import` koşmadan
# oyun ESKİSİNİ (ya da hiçbirini) kullanır. Bkz. 'motor_dogrulamasi'.
#
# BAĞLAMLAR — YALNIZ İKİSİ, KASITLI:
#   · "menu"  → donatım ekranı. Bu oyunun TEK menü yüzeyi (ayrı ana menü yok).
#   · "dalga" → koşu.
#   · ""      → sus. Ölümde müzik ÇEKİLİR: `oyun_sonu` çalgısı zaten çalıyor ve
#               ölüm anında sessizlik müzikten güçlüdür.
# "dalga arası" AYRI PARÇA ALMADI: yükseliş kartları koşunun İÇİNDE, birkaç
# saniyelik bir karar anında açılıyor; orada parça değiştirmek dikişi duyulur
# hâle getirir ve kazancı yoktur. "boss" bağlamı YOK çünkü bu oyunda patron
# yok (`grep -rni "boss\|patron" scripts/` → sıfır eşleşme).
## ⚠ YOLLAR TAM YAZILI, `DIR + "..."` DEĞİL: sabit bir sözlükte dizgi
## birleştirmenin sabit ifade sayılıp sayılmadığı Godot sürümüne bağlı ve
## burada hata DERLEME hatası olur — oyun HİÇ açılmaz. Tekrar, o riskten iyi.
const MUZIK := {
	"menu":  "res://assets/audio/music/night_menu.ogg",
	"dalga": "res://assets/audio/music/night_tema.ogg",
}

## Çapraz solma süresi (sn). İKİ OYNATICI kullanılıyor, tek oynatıcıyla
## "sustur → akışı değiştir → başlat" yapılsaydı aradaki karede SESSİZLİK
## duyulurdu; menüden koşuya geçiş tam o anda oluyor ve boşluk kesinti gibi
## algılanır.
const MUZIK_SOLMA := 1.2

## Çalan müziğin hedef gürlüğü (dB). 0 KASITLI: kategori dengesi bus'ta,
## ÖLÇÜMDEN geldi (Music trim −0,5 dB). Burada ikinci bir kazanç yazmak
## ölçülmüş dengeyi bozar ve iki yerde iki doğru olurdu.
const MUZIK_DB := 0.0

var _muzik: Array[AudioStreamPlayer] = []
var _muzik_aktif := -1          # şu an çalan oynatıcının indisi (-1 = yok)
var _muzik_baglam := ""
var _muzik_tw: Tween = null


## Müzik oynatıcıları. `_ready()`in sonunda çağrılır.
func _muzigi_kur() -> void:
	for i in 2:
		var p := AudioStreamPlayer.new()
		# ⚠ BU SATIR OLMADAN MENÜ MÜZİĞİ HİÇ ÇALMAZ — VE HATA DA VERMEZ.
		# Donatım ekranı `get_tree().paused = true` yapıyor (bkz. main.gd
		# `_donatim_ac()` künyesi: ekran TÜM ağacı durduruyor). Godot
		# duraklatılan düğümün ses akışını da durdurur. Yani oynatıcı
		# eklenmiş, bus'a yönlenmiş, akış yüklü — ve sessiz olurdu. Tam
		# olarak bu deponun "sessiz yol kusurları" sınıfı.
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		p.volume_db = -60.0
		add_child(p)
		_muzik.append(p)


## Bağlamı değiştir. Aynı bağlam iki kez istenirse HİÇBİR ŞEY yapılmaz —
## parça baştan başlamaz. Bu önemli: `_kosuyu_kur()` yeniden çağrılabilen bir
## yol ve her çağrıda müziği sıfırlamak döngünün ortasında kesinti duyururdu.
##
## Tanınmayan ad SUSTURUR ve uyarır: sessizce yoksaymak, bağlam adını yanlış
## yazan bir çağrı yerini telefona kadar taşırdı.
func muzik(baglam: String) -> void:
	if baglam == _muzik_baglam:
		return
	if baglam != "" and not MUZIK.has(baglam):
		push_warning("NightAudio: tanımsız müzik bağlamı '%s'" % baglam)
		baglam = ""
	_muzik_baglam = baglam
	_muzik_uygula()


## Ayar değişti; çalan müziği yeni duruma getir. Künye panelindeki anahtar
## bunu çağırır (bkz. hud.gd `muzik_ayari_degisti` işareti).
##
## NEDEN AYRI İŞLEV: `muzik()` aynı bağlam için erken dönüyor, yani ayar
## değişince onu çağırmak hiçbir şey yapmazdı — anahtar AÇIK/KAPALI yazar,
## müzik olduğu gibi devam ederdi. Ayarın yalan söylediği klasik yol.
func muzik_yenile() -> void:
	_muzik_uygula()


## `music_on` — okunan VE yazılan anahtar. Varsayılan AÇIK: yeni bir ayarın
## kendiliğinden bir kanalı KAPATMAMASI gerekir (aynı yön kararı
## `hareket.gd::haptik_acik()` künyesinde yazılı).
func _muzik_acik() -> bool:
	return bool(SaveBus.get_value("music_on", true))


func _muzik_uygula() -> void:
	if _muzik.size() < 2:
		return
	var hedef := _muzik_baglam if _muzik_acik() else ""
	if _muzik_tw != null and _muzik_tw.is_valid():
		_muzik_tw.kill()
	_muzik_tw = create_tween()
	# ⚠ TWEEN DURAKLAMADA DA KOŞMALI. Donatım ekranı ağacı durduruyor ve solma
	# tam o sırada başlıyor; varsayılan kipte tween donar, müzik −60 dB'de
	# ASILI KALIR. "Ekledim, çalmıyor" kusurunun ikinci biçimi — oynatıcının
	# `PROCESS_MODE_ALWAYS` olması tek başına YETMEZ, gürlüğü süren şey tween.
	_muzik_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_muzik_tw.set_parallel(true)

	# ── ÇIKAN OYNATICI ──────────────────────────────────────────────────────
	# ⚠ ESKİ İNDİS, SIFIRLAMADAN ÖNCE ALINIR. İlk yazımda `_muzik_aktif` önce
	# −1 yapılıyordu ve bir sonraki satırdaki `1 if _muzik_aktif == 0 else 0`
	# HER ZAMAN 0 veriyordu: giren ve çıkan AYNI oynatıcı oluyordu, yani
	# çapraz solma diye bir şey yoktu — iki tween aynı `volume_db` alanını
	# çekiştirirdi. Ses tarafında bu "bazen çalmıyor" olarak görünürdü.
	var eski_i := _muzik_aktif
	if eski_i >= 0:
		var eski := _muzik[eski_i]
		# ⚠ `set_trans` AÇIKÇA YAZILI. Çağrılmayan tween SESSİZCE doğrusaldır
		# (bkz. docs/KALAN_ISLER "doğrusal hareket" — depoda 34 yol böyleydi).
		# SINE seçildi: dB'de doğrusal solma sonda birden kesilmiş gibi
		# duyulur, çünkü kulak dB'yi doğrusal algılamaz.
		_muzik_tw.tween_property(eski, "volume_db", -60.0, MUZIK_SOLMA) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		# ⚠ `chain()` DEĞİL, GECİKMELİ ÇAĞRI. `set_parallel(true)` ile
		# `chain()` yazmak sonraki TÜM adımları solmanın ARKASINA alır ve
		# giren parça 1,2 sn geç başlar — çapraz solma yine kaybolur.
		# Gecikmeli geri çağrı paralel kipte doğru anı verir.
		_muzik_tw.tween_callback(eski.stop).set_delay(MUZIK_SOLMA)

	_muzik_aktif = -1
	if hedef == "":
		return

	# ── GİREN OYNATICI ──────────────────────────────────────────────────────
	# Çıkanın DİĞERİ seçilir, böylece iki akış gerçekten üst üste biner.
	var yeni_i := 1 if eski_i == 0 else 0
	var p := _muzik[yeni_i]
	var yol := String(MUZIK[hedef])
	var ak: AudioStream = load(yol)
	if ak == null:
		# Dosya yoksa oyun DURMAZ ama kusur günlüğe düşer. En olası sebep
		# içe aktarımın koşmamış olması — uyarı bunu açıkça söylüyor, yoksa
		# "müzik yok" ile "müzik bozuk" ayırt edilemez.
		push_warning("NightAudio: müzik yüklenemedi — %s (Godot --import koştu mu?)" % yol)
		return
	if ak is AudioStreamOggVorbis:
		(ak as AudioStreamOggVorbis).loop = true
	p.stream = ak
	# BUS TEK KAYNAKTAN SORULUR: adı elle "Music" yazmak yerine yol → bus
	# kuralı kullanılıyor, böylece `tools/qa/bus.py` ile ayrışamaz
	# (bkz. SesBus künyesi: "bu eşleme bus.py::bus_of ile birebir aynı olmalı").
	p.bus = SesBus.bus(yol)
	p.volume_db = -60.0
	p.play()
	_muzik_tw.tween_property(p, "volume_db", MUZIK_DB, MUZIK_SOLMA) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_muzik_aktif = yeni_i

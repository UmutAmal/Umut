extends Node
## ZAMAN KANALI — hit-stop ve yavaş çekim, ÇAKIŞMAYA DAYANIKLI.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN AYRI BİR MODÜL
## ═══════════════════════════════════════════════════════════════════════════
##
## Ölçüm (`tools/qa/his.py`, 2026-08-19): **sekiz oyunun altısında
## `Engine.time_scale` HİÇ kullanılmıyor.** Yani hit-stop, komedi duraklaması
## ve yavaş çekim fiziksel olarak imkânsız. Geri bildirim kanallarından biri
## tamamen kapalı duruyor.
##
## Kullanan tek oyunda (bibo-bash) ise ÜÇ AYRI YERDEN yarışıyor
## (`hype_system.gd`, `boss_actor.gd`, `impact_feedback.gd`) ve hepsi işini
## bitirince **koşulsuz `Engine.time_scale = 1.0`** yazıyor. Sonuç:
##
##   patron yavaş çekimi başlar (0.30) → araya küçük bir hit-stop girer →
##   hit-stop biter ve zamanı 1.0'a çeker → PATRON YAVAŞ ÇEKİMİ ÖLÜR.
##
## Yani en görkemli an, en sıradan an tarafından kesiliyor. Bu modül o sınıf
## hatayı imkânsız kılar.
##
## ═══════════════════════════════════════════════════════════════════════════
## NASIL ÇALIŞIR
## ═══════════════════════════════════════════════════════════════════════════
##
## Her etki bir KAYIT olarak listeye girer: {olcek, bitis_ms}. Kare başına:
##   · süresi dolan kayıtlar atılır,
##   · kalanların EN KÜÇÜK ölçeği uygulanır (en güçlü yavaşlatma kazanır),
##   · hiç kayıt kalmazsa zaman 1.0'a döner.
## Kimse "bitirdim, 1.0 yap" demez; yalnız kendi kaydını bırakır.
##
## SÜRE GERÇEK ZAMANDA ÖLÇÜLÜR (`Time.get_ticks_msec`). Bu şart: ölçekli
## zamanla ölçseydik, 0.2 hızda çalışan bir yavaş çekim kendi süresini beş
## katına uzatırdı — yavaşlattıkça uzayan, uzadıkça yavaşlatan bir döngü.
##
## FİZİK ADIMI DA ÖLÇEKLENİR: `Engine.time_scale` fiziği de yavaşlatır, bu
## istenen davranıştır (ragdoll yavaşlar). Ama çok düşük ölçekte fizik
## çözünürlüğü düşer; bu yüzden taban 0.05 ile sınırlı.

const EN_DUSUK := 0.05

var _kayitlar: Array = []


func _ready() -> void:
	# Zaman durduğunda bu düğüm çalışmaya devam etmeli, yoksa kendi kaydını
	# temizleyemez ve oyun sonsuza kadar yavaş kalır.
	process_mode = Node.PROCESS_MODE_ALWAYS


## HIT-STOP: çok kısa, sert duraklama. Vuruşun "değdiği" hissini veren şey budur.
## Nişancı ve dövüş oyunlarında tipik aralık 40–120 ms; 60 ms iyi bir taban.
func hit_stop(sure_ms := 60.0, olcek := 0.08) -> void:
	ekle(olcek, sure_ms)


## YAVAŞ ÇEKİM: görkemli an. Ölüm, patlama, son vuruş.
func yavas(sure_ms := 320.0, olcek := 0.35) -> void:
	ekle(olcek, sure_ms)


## Ham kayıt ekleme. `sure_ms` GERÇEK zamandır, ölçekli değil.
func ekle(olcek: float, sure_ms: float) -> void:
	_kayitlar.append({
		"olcek": clampf(olcek, EN_DUSUK, 1.0),
		"bitis": Time.get_ticks_msec() + int(maxf(sure_ms, 1.0)),
	})
	_uygula()


func _process(_d: float) -> void:
	if _kayitlar.is_empty():
		return
	var simdi := Time.get_ticks_msec()
	var kalan: Array = []
	for k in _kayitlar:
		if int(k["bitis"]) > simdi:
			kalan.append(k)
	if kalan.size() != _kayitlar.size():
		_kayitlar = kalan
		_uygula()


func _uygula() -> void:
	if _kayitlar.is_empty():
		# YALNIZ BURADA 1.0'a dönülür: hiç etkin kayıt kalmadığında.
		# Tek tek etkilerin "işim bitti" deyip zamanı düzeltmesi, başkasının
		# süren etkisini keserdi — bu modülün var oluş sebebi tam olarak bu.
		Engine.time_scale = 1.0
		return
	var en: float = 1.0
	for k in _kayitlar:
		en = minf(en, float(k["olcek"]))
	Engine.time_scale = en


## Acil durum: menüye çıkış, sahne değişimi, oyun sonu. Her şeyi temizler.
func sifirla() -> void:
	_kayitlar.clear()
	Engine.time_scale = 1.0

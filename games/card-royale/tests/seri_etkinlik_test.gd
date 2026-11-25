extends SceneTree
## SERİ + MEYDAN OKUMA KÖPRÜSÜ SINAMASI — ters skor ve idempotent ödül.
##
## Oyun açılmaz: köprü saf mantıktır, sahte bir kayıt nesnesi yeter.
## Sınanan en kritik şey TERS SKOR: solitaire'de az hamle başarıdır, köprü
## hamle sayısını `SKOR_TAVANI - hamle` diye çevirmezse meydan okuma ters
## çalışır ve kötü oyun "daha iyi" sayılır.

var _gecti := 0
var _kaldi := 0


class SahteKayit:
	var d := {}
	func _init(v: Dictionary) -> void:
		d = v
	func get_value(k: String, varsayilan = null):
		return d.get(k, varsayilan)
	func set_value(k: String, v) -> void:
		d[k] = v


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
	else:
		_kaldi += 1
		print("  ✗ %s" % ad)


func _initialize() -> void:
	var K = load("res://scripts/systems/seri_etkinlik.gd")
	_say("seri_etkinlik.gd yüklendi", K != null)
	if K == null:
		_bitir()
		return

	# ── İLK ZAFER: SERİ 1, KAYIT YAZILIR ─────────────────────────────────
	var k := SahteKayit.new({})
	var r: Dictionary = K.isle_zafer(k, 80)
	_say("seri 1 oldu", int(r["seri"]) == 1)
	_say("seri kayda yazıldı", k.d.has("seri") and int(k.d["seri"]["gun"]) == 1)
	_say("etkinlik kayda yazıldı", k.d.has("etkinlik"))

	# ── TERS SKOR: AZ HAMLE DAHA YÜKSEK PUAN ─────────────────────────────
	# Dönüşüm ayrı fonksiyonda sınanır: bu haftanın görevi `skor` türünde
	# değilse köprü üzerinden ölçülemez (bkz. seri_etkinlik.gd künyesi).
	_say("az hamle daha yüksek puan", K.puan(40) > K.puan(300))
	_say("tavan 500 - 40 = 460", K.puan(40) == 460)
	_say("tavan 500 - 300 = 200", K.puan(300) == 200)
	_say("aşırı hamle 0'a kırpılır", K.puan(9999) == 0)
	_say("negatif hamle tavana eşit", K.puan(-5) == 500)

	# ── AYNI GÜN İKİNCİ ZAFER: SERİ DEĞİŞMEZ ─────────────────────────────
	var g := SahteKayit.new({})
	K.isle_zafer(g, 50)
	var r2: Dictionary = K.isle_zafer(g, 50)
	_say("aynı gün seri artmaz", int(g.d["seri"]["gun"]) == 1)
	_say("aynı gün mesaj yok", str(r2["mesaj"]) == "")

	# ── ÖDÜL: TÜRE GÖRE BEKLENTİ ─────────────────────────────────────────
	# `kosu`/`skor`/`toplam` türleri beş zafere kadar dolar; `seri` türü
	# GÜN sayısına bağlıdır ve aynı gün beş zafer onu ilerletmez — bu doğru
	# davranış, testin beklentisi türe göre kurulmalı.
	var E = load("res://addons/umuty_engine/scripts/etkinlik.gd")
	var tur: String = E.sec(E.hafta_anahtari(Time.get_date_string_from_system())).tur
	var o := SahteKayit.new({})
	var odul_toplam := 0
	var ilerledi := false
	for i in 5:
		var rr: Dictionary = K.isle_zafer(o, 60)
		odul_toplam += int(rr["odul"])
		if o.d.has("etkinlik") and int(o.d["etkinlik"].get("ilerleme", 0)) > 0:
			ilerledi = true
	_say("beş zaferde ilerleme birikti (%s)" % tur, ilerledi)
	if tur == "seri":
		_say("seri görevi aynı gün dolmaz", odul_toplam == 0)
	else:
		_say("beş zafere kadar ödül yok", odul_toplam == 0)
		var son: Dictionary = K.isle_zafer(o, 60)
		_say("ödül bir kez gelir", int(son["odul"]) > 0 or str(son["mesaj"]) != "")

	# ── BOZUK KAYIT ÇÖKMEZ ───────────────────────────────────────────────
	var b := SahteKayit.new({"seri": "bozuk", "etkinlik": 42})
	var rb: Dictionary = K.isle_zafer(b, 10)
	_say("bozuk kayıt çökmez", rb.has("mesaj"))

	# ── NULL KAYIT ÇÖKMEZ ────────────────────────────────────────────────
	var rn: Dictionary = K.isle_zafer(null, 10)
	_say("null kayıt güvenli", str(rn["mesaj"]) == "" and int(rn["odul"]) == 0)

	_bitir()


func _bitir() -> void:
	print("[seri_etkinlik] %d/%d geçti" % [_gecti, _gecti + _kaldi])
	print("[seri_etkinlik] -> " + ("PASS" if _kaldi == 0 else "FAIL"))
	quit(0 if _kaldi == 0 else 1)

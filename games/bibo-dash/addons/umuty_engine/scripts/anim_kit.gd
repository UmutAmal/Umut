extends RefCounted
## Umuty — ANİMASYON ZANAATI KİTİ.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Bu projelerdeki rig'ler POZ DEĞİŞTİRİYOR: "koş" durumundan "zıpla" durumuna
## geçiyor ve o kadar. Bir nesnenin canlı hissettirmesini sağlayan şey poz
## değil, POZLAR ARASINDA OLAN ŞEYDİR. Klasik animasyonun on iki ilkesinden
## dördü tam olarak bunu tarif eder ve dördü de burada eksikti:
##
##   EZİLME/GERİLME (squash & stretch)
##     Kütle korunur: nesne yassılırken genişler, uzarken incelir. Hacim sabit
##     kalmazsa lastik gibi görünür. Zıplamanın hissi buradan gelir — ivme
##     görünür hâle gelir.
##
##   HAZIRLIK (anticipation)
##     Her eylem ters yönde küçük bir hareketle başlar. Zıplamadan önce çömelme,
##     yumruktan önce geri çekilme. Hazırlık yoksa eylem "aniden ışınlandı" gibi
##     okunur ve oyuncu onu göremeden biter. OYNANIŞ AÇISINDAN DA ÖNEMLİ:
##     hazırlık, rakibe/oyuncuya okunabilirlik verir.
##
##   DEVAM/AŞMA (follow-through & overshoot)
##     Hareket hedefte durmaz, biraz aşar ve geri oturur. Duran her şey tam
##     hedefte kilitlenirse mekanik görünür.
##
##   İKİNCİL HAREKET (secondary motion)
##     Ana gövde hareket ederken ona bağlı parçalar GECİKMELİ takip eder:
##     kulak, anten, saç, pelerin. Tek başına bu, statik bir modeli bile canlı
##     gösterir ve maliyeti neredeyse sıfırdır.
##
## ═══════════════════════════════════════════════════════════════════════════
## TASARIM: DURUM DEĞİL, DÜRTÜ
## ═══════════════════════════════════════════════════════════════════════════
##
## Bu kit "animasyon durumu" tutmaz; oyunun zaten bildiği olaylara TEPKİ üretir.
## `zipla()` çağrıldığında bir hazırlık + gerilme dürtüsü kuyruğa girer, sonra
## kendi kendine sönümlenir. Böylece oyun mantığına animasyon durumu sızmaz ve
## herhangi bir düğüme sonradan takılabilir.
##
## Sönümleme kritik sönümlü yay ile yapılır: aşma miktarı ve oturma süresi
## fizikten gelir, elle yazılmış eğri tablolarından değil. Bu, farklı şiddetteki
## olayların (küçük zıplama / büyük düşüş) doğru orantıda tepki vermesini sağlar.

## Bir düğüme takılan canlı animasyon durumu.
class Rig:
	var hedef: Node3D
	## Ölçek yayı: (mevcut, hız). 1.0 = normal hacim.
	var _ez := 0.0            # + gerilme, − ezilme
	var _ez_hiz := 0.0
	## Eğilme yayı — yatay ivmeye tepki (yaslanma).
	var _egim := 0.0
	var _egim_hiz := 0.0
	## İkincil parçalar: [{düğüm, gecikme, salınım, faz}]
	var _ikincil: Array = []
	var _temel_olcek := Vector3.ONE
	var _son_hiz := Vector3.ZERO
	## Yay katsayıları. Sertlik yükseldikçe daha hızlı oturur; sönüm düştükçe
	## daha çok salınır. 140/11 ≈ hafif aşma + hızlı oturma (canlı ama gergin değil).
	var sertlik := 140.0
	var sonum := 11.0
	## EZİLME/GERİLME TAVANI — figür türüne göre.
	##
	## Bu kit yuvarlak bir maskot için ayarlanmıştı: küre gerilince komik durur,
	## çünkü zaten şekilsizdir. İNSAN FİGÜRÜNDE aynı miktar iskeleti bozuyor —
	## ekranda bacaklar uzayıp karakter erimiş gibi görünüyordu. Anatomisi olan
	## bir figürde ilke terk edilmez, ÖLÇEĞİ küçültülür.
	var tavan := 0.45

	func _init(n: Node3D) -> void:
		hedef = n
		if n:
			_temel_olcek = n.scale

	## Ana gövdeye bağlı, gecikmeli takip edecek parça ekle (kulak, anten, saç).
	func ikincil_ekle(n: Node3D, gecikme := 0.12, salinim := 1.0) -> void:
		if n == null:
			return
		_ikincil.append({"n": n, "gec": gecikme, "sal": salinim,
						 "aci": 0.0, "hiz": 0.0,
						 "temel": n.rotation})

	## EZİLME/GERİLME dürtüsü. `+` gerilme (yukarı uzama), `−` ezilme (yassılma).
	func durt(miktar: float) -> void:
		_ez_hiz += miktar

	## HAZIRLIK + gerilme: zıplama. Önce çömel, sonra fırla.
	##
	## Tek bir gerilme dürtüsü yeterli değil — hazırlık olmadan zıplama
	## "ışınlanma" gibi okunur. Çömelme çok kısa (0.08 s) olmalı; uzun olursa
	## girdi gecikmesi gibi hissedilir ve oynanışa zarar verir.
	func zipla(guc := 1.0) -> void:
		_ez_hiz -= 9.0 * guc          # hazırlık: kısa çömelme
		if hedef:
			var t := hedef.create_tween()
			t.tween_interval(0.08)
			t.tween_callback(func() -> void: _ez_hiz += 26.0 * guc)

	## İNİŞ: sert ezilme + geri yaylanma. Şiddet düşüş hızıyla ölçeklenir.
	func in_(sertlik_carpani := 1.0) -> void:
		_ez_hiz -= 30.0 * sertlik_carpani

	## DARBE: iki yönlü sarsıntı — vurulma, çarpma.
	func darbe(guc := 1.0) -> void:
		_ez_hiz -= 18.0 * guc
		_egim_hiz += 22.0 * guc

	## Her karede çağrılır. `hiz` dünya hızı (yaslanma ve ikincil hareket için).
	func guncelle(delta: float, hiz := Vector3.ZERO) -> void:
		if hedef == null or not is_instance_valid(hedef):
			return
		# ── EZİLME/GERİLME YAYI ──────────────────────────────────────────────
		_ez_hiz += (-sertlik * _ez - sonum * _ez_hiz) * delta
		_ez += _ez_hiz * delta
		_ez = clampf(_ez, -tavan, tavan * 1.22)
		# HACİM KORUNUR: y uzarsa x ve z daralır. Bu olmadan nesne büyüyüp
		# küçülür ("balon"), ezilme/gerilme gibi okunmaz.
		var sy: float = 1.0 + _ez
		var sxz: float = 1.0 / sqrt(maxf(sy, 0.05))
		hedef.scale = Vector3(_temel_olcek.x * sxz, _temel_olcek.y * sy,
							  _temel_olcek.z * sxz)

		# ── YASLANMA: yatay ivmeye tepki ─────────────────────────────────────
		var ivme := (hiz - _son_hiz) / maxf(delta, 0.0001)
		_son_hiz = hiz
		var hedef_egim: float = clampf(-ivme.x * 0.0016, -0.30, 0.30)
		_egim_hiz += (sertlik * 0.55 * (hedef_egim - _egim) - sonum * 0.85 * _egim_hiz) * delta
		_egim += _egim_hiz * delta
		hedef.rotation.z = _egim

		# ── İKİNCİL HAREKET: gecikmeli takip ────────────────────────────────
		# Parça, ana gövdenin eğimini GECİKMELİ izler ve aşar. Gecikme yoksa
		# parça gövdeye yapışık görünür ve hiçbir şey kazandırmaz.
		for p in _ikincil:
			var n: Node3D = p["n"]
			if not is_instance_valid(n):
				continue
			var hedef_aci: float = -_egim * float(p["sal"]) - _ez * float(p["sal"]) * 0.8
			var k: float = 1.0 / maxf(float(p["gec"]), 0.01)
			p["hiz"] += (k * k * (hedef_aci - float(p["aci"]))
						 - 2.0 * k * 0.55 * float(p["hiz"])) * delta
			p["aci"] = float(p["aci"]) + float(p["hiz"]) * delta
			var t: Vector3 = p["temel"]
			n.rotation = Vector3(t.x + float(p["aci"]) * 0.6, t.y, t.z + float(p["aci"]))


## Bir düğüme rig tak. Dönen nesne her karede `guncelle()` çağrılmalı.
static func tak(n: Node3D) -> Rig:
	return Rig.new(n)

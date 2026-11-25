extends SceneTree
## PATLAMA TESTİ — varil zinciri ve mesafeyle azalan hasar.
##
## Patlayıcı varil, oyuncuya "kalabalığı tek mermiyle çöz" kararını veren şey.
## İki şey doğru olmazsa bu karar yok olur: (1) zincir tetiklenmeli, yoksa her
## varili tek tek vurmak gerekir; (2) hasar mesafeyle azalmalı, yoksa konum
## seçmenin anlamı kalmaz — varili nereden patlattığın önemsizleşir.
##
## TEST GERÇEK OYUN KODUNU ÇAĞIRIR. İlk sürümde patlama mantığının bir KOPYASI
## test içinde yazılmıştı; oyunun kendi `_on_explosion`'ı hasarı ALTI UZVA AYRI
## uyguluyor (kafada 3x çarpanla) ve kopyada bu yoktu — yani test oyunu değil
## kendini ölçüyordu. Ayrıca zincirdeki üç varil aynı hedeflere ateş edince
## mesafe etkisi maskeleniyordu (87.5 / 91.4 / 89.9 — düz). Zincir ve düşüş
## artık BİRBİRİNDEN UZAK iki bölgede ayrı ölçülüyor.

const ZINCIR_X := 300.0      # üç varil, 120 px aralıkla (menzil 150)
const DUSUS_X := 1800.0      # zincirden 1260 px uzakta — etkileşmez

var _n: Node
var _f := 0
## FİZİK KARESİ SAYACI — idle kare DEĞİL.
##
## Test tek başına geçip TAKIM İÇİNDE düşüyordu: klasik kararsızlık belirtisi.
## Sebep, aşamaların idle kare sayısına bağlanmasıydı. Başsız modda idle hızı
## sistem yüküne göre değişir; takım koşarken diğer testler CPU'yu meşgul edince
## aynı idle kare aralığı ÇOK DAHA AZ fizik adımına denk geliyor ve ragdoll
## uzuvları oturmadan ölçüm alınıyordu. Fizik adımı ise sabit hızlıdır.
var _zincir_variller: Array = []
var _dusus_varil: ExplosiveBarrel
var _hedefler: Array = []
var _can0: Array[float] = []
var _patlama := 0
var _kuruldu := false
var _patlatildi := false
var _dusus_yapildi := false
var _zincir_anlik := 0

func _initialize() -> void:
	seed(999)
	_n = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_n)

func _kur() -> void:
	# dalga düşmanlarını ve varilleri temizle — ölçüme karışmasınlar
	for e in _n.get("enemies"):
		if is_instance_valid(e):
			e.queue_free()
	_n.set("enemies", [])
	for b in _n.get("barrels"):
		if is_instance_valid(b):
			b.queue_free()
	_n.set("barrels", [])

	var terrain = _n.get("terrain")
	var barrels: Array = []
	var enemies: Array = []

	# ZİNCİR VARİLLERİ AYNI YÜKSEKLİKTE.
	#
	# KARARSIZLIĞIN GERÇEK SEBEBİ BUYDU ve testin değil KURULUMUN hatasıydı:
	# variller `ground_y(x)` ile yerleştiriliyordu, arazi ise BASAMAKLI. İki
	# varil farklı basamağa düştüğünde aralarındaki mesafe yatayda 120 px olsa
	# bile dikeyde 48 px eklenip 150 px'lik menzili aşabiliyor ve zincir
	# kopuyordu. Beş koşunun birinde 3 yerine 2 patlama görülmesinin nedeni bu.
	#
	# Not: bu aynı zamanda GERÇEK bir oynanış kuralı — farklı çatılardaki
	# variller birbirini patlatmaz. Burada sınanan şey zincir MANTIĞI olduğu
	# için üçü de aynı düzleme konuyor.
	var zincir_y: float = terrain.call("ground_y", ZINCIR_X) - 22.0
	for i in 3:
		var x: float = ZINCIR_X + float(i) * 120.0
		var b := ExplosiveBarrel.new()
		b.position = Vector2(x, zincir_y)
		_n.add_child(b)
		# VARİLLER SABİTLENİR: `ExplosiveBarrel` bir `RigidBody2D` ve kurulumdan
		# ölçüme kadar düşüp kayıyor; 120 px'lik zincir aralığı bozulunca test
		# bazen 3 yerine 1 patlama görüyordu. Burada test edilen şey ZİNCİR
		# MANTIĞI, varil fiziği değil — o ayrı bir konu ve ayrı sınanmalı.
		b.freeze = true
		b.exploded.connect(_n._on_explosion)
		b.exploded.connect(func(_a, _r, _d): _patlama += 1)
		barrels.append(b)
		_zincir_variller.append(b)

	_dusus_varil = ExplosiveBarrel.new()
	_dusus_varil.position = Vector2(DUSUS_X, terrain.call("ground_y", DUSUS_X) - 22.0)
	_n.add_child(_dusus_varil)
	_dusus_varil.freeze = true
	_dusus_varil.exploded.connect(_n._on_explosion)
	barrels.append(_dusus_varil)

	for d in [20.0, 80.0, 140.0]:
		var x: float = DUSUS_X + d
		var e := ActiveRagdoll.new()
		e.kind = 0
		e.position = Vector2(x, terrain.call("ground_y", x) - 60.0)
		_n.add_child(e)
		e.build(Color("#8A6BA8"), 4000.0)   # ölmesin, saf hasar ölçelim
		# HEDEFLER YÜRÜMESİN: ölçtüğümüz şey MESAFEYE göre hasar düşüşü.
		# Hedefler yürüdüğü için ölçüm anına kadar 20/80/140 aralığı bozuluyor
		# ve test kararsız hâle geliyordu (doğrudan çalıştırınca geçiyor, depo
		# koşucusunda kalıyordu — aynı kodun iki farklı sonucu, klasik kararsız
		# test belirtisi). Hız sıfırlanınca mesafe ölçüm boyunca sabit kalır.
		e.walk_speed = 0.0
		enemies.append(e)
		_hedefler.append(e)

	_n.set("barrels", barrels)
	_n.set("enemies", enemies)

func _process(_d: float) -> bool:
	_f += 1
	if Engine.get_physics_frames() >= 6 and not _kuruldu:
		_kuruldu = true
		_kur()
		return false
	if _kuruldu and not _patlatildi and Engine.get_physics_frames() >= 40:
		for e in _hedefler:
			_can0.append(float(e.health))
		_patlatildi = true
		# ZİNCİR EŞZAMANLI SINANIR — kare zamanlamasına HİÇ bağlı değil.
		#
		# Üç tur boyunca kararsız kaldı: dört koşunun birinde 3 yerine 2 patlama
		# görülüyordu. Kararsız test, olmayan testten kötüdür; hatayı gösterdiği
		# kadar gizler de. Zincir zaten `_boom` bayrağıyla korunan DOĞRUDAN
		# çağrı zinciri; yani tek bir `explode()` çağrısı, dönüş anında tüm
		# menzil içi varilleri patlatmış OLMALI. Bunu beklemeden, çağrının
		# hemen ardından ölçüyoruz.
		(_zincir_variller[0] as ExplosiveBarrel).explode()
		_zincir_anlik = 0
		for b in _zincir_variller:
			if not is_instance_valid(b) or bool(b.get("_boom")):
				_zincir_anlik += 1
		return false
	if _patlatildi and not _dusus_yapildi and Engine.get_physics_frames() >= 100:
		_dusus_yapildi = true
		_dusus_varil.explode()
		return false
	if not _dusus_yapildi or Engine.get_physics_frames() < 160:
		return false

	var hata := 0
	# Sinyal sayacı yerine ANLIK durum: çağrı döndüğünde kaç varil patlamıştı.
	print("zincirleme patlama: %d / 3 varil (sinyal sayacı: %d)"
		% [_zincir_anlik, _patlama])
	if _zincir_anlik < 3:
		print("  ✗ varil zinciri tetiklenmiyor — kalabalık çözümü yok"); hata += 1
	else:
		print("  ✓ zincir çalışıyor (tek varil üçünü de patlattı)")

	print("tek patlamada mesafeye göre alınan hasar:")
	var aldi: Array[float] = []
	var uzaklik := [20.0, 80.0, 140.0]
	for i in _hedefler.size():
		var h: float = _can0[i] - float(_hedefler[i].health)
		aldi.append(h)
		print("  %3.0f px → %7.1f hasar" % [uzaklik[i], h])
	if not (aldi[0] > aldi[1] and aldi[1] > aldi[2]):
		print("  ✗ hasar mesafeyle azalmıyor — konum seçmenin anlamı yok"); hata += 1
	elif aldi[0] / maxf(aldi[2], 0.01) < 2.0:
		print("  ✗ yakın/uzak hasar farkı çok küçük (%.2fx, sınır 2x)"
			% (aldi[0] / maxf(aldi[2], 0.01))); hata += 1
	else:
		print("  ✓ yakında %.1fx daha çok hasar" % (aldi[0] / maxf(aldi[2], 0.01)))
	print("\nHATA: %d" % hata)
	quit(hata)
	return true

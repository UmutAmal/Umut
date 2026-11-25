extends SceneTree
## ENGEL KATALOĞU: 227 TÜRÜN HEPSİ OYUNCUYA ULAŞIYOR VE HER BİRİ ADİL Mİ?
## Çıkış 0 = PASS.
##
## ── NEDEN BU TEST BÖYLE YAZILDI ────────────────────────────────────────────
##
## "227 tür var" bir kanıt DEĞİLDİR. Bu depoda tam olarak şu üç hata yaşandı
## ve üçü de sayı sayan testlerden geçti:
##   · 98 hikâye bölümü hiç açılmıyordu (bölge kilidi kapalıydı)
##   · 70 arena hiç görünmüyordu (görev üretimi onları kapsamıyordu)
##   · 6 dalga tipi hiç çıkmıyordu (periyot çakışması)
## Sayaç üçünde de yeşildi. Bu yüzden buradaki sorular şunlar:
##
##   A. ERİŞİLEBİLİRLİK — katalogdaki HER tür, bir bölgede gerçekten seçilebiliyor mu?
##   B. YÖNLENDİRME     — desenler kataloğa gidiyor mu, yoksa eski sabit
##                        adlarda mı kalıyor? (katalog dosyada durur, oyunda görünmez)
##   C. ADALET          — doğru hamle engeli GEÇİYOR mu, hamlesiz kalmak ÇARPIYOR mu?
##                        İkisi de gerekli: geçilemeyen engel kadar
##                        KAÇINILAMAYAN engel de bozuktur. Yalnız birincisini
##                        sınayan bir test, oyuncuya hiç dokunmayan hayalet
##                        engelleri yeşil gösterir.
##   D. BÖLGE KAPSAMI   — motorun bölge sayısı ile kataloğun bölge sayısı
##                        tutuyor mu? Tutmazsa son bölgelerin türleri ölü içeriktir.

var _f := 0
var _m: Node
var _hatalar: Array[String] = []
var _asama := 0

# A/B için toplananlar
var _gorulen := {}          # tür id -> true
var _desenden_gelen := 0
var _desen_toplam := 0

# C için sıra
var _sira: Array = []
var _si := 0
var _adalet_gecen := 0
var _adalet_carpan := 0


func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)


func _bitir() -> bool:
	if _hatalar.is_empty():
		print("[engel-katalog] PASS · %d tür · %d bölge · adalet: %d geçti / %d çarptı"
			% [_m._engel_tur.size(), _m._engel_bolge.size(),
			   _adalet_gecen, _adalet_carpan])
		quit(0)
	else:
		for h in _hatalar:
			print("FAIL: " + h)
		quit(1)
	return true


func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		_m.begin_run()
		return false
	if _f < 8:
		return false

	match _asama:
		0:
			_katalog_var_mi()
			_asama = 1
		1:
			_a_erisilebilirlik()
			_asama = 2
		2:
			_b_yonlendirme()
			_asama = 3
		3:
			_d_bolge_kapsami()
			_sira = _m._engel_tur.keys()
			_sira.sort()
			_asama = 4
		4:
			# ADALET her kare BİR tür sınar: çarpışma kontrolü oyuncunun
			# gerçek durumunu okuduğu için türleri tek karede yığmak
			# birbirlerinin sonucunu kirletir.
			if _si >= _sira.size():
				_asama = 5
			else:
				_c_adalet(String(_sira[_si]))
				_si += 1
		_:
			return _bitir()
	return false


## Katalog gerçekten yüklendi mi. Boş katalogla koşan bir test, hiçbir şey
## bulamadığı için yeşil verir — "boşta kalan ölçüt" tuzağı.
func _katalog_var_mi() -> void:
	if _m._engel_tur.is_empty():
		_hatalar.append("engeller.json yüklenmedi — katalog boş")
	elif _m._engel_tur.size() < 144:
		_hatalar.append("katalogda %d tür var, hedef 144" % _m._engel_tur.size())


## ── A) HER TÜR SEÇİLEBİLİYOR MU ────────────────────────────────────────────
## Seçici dönüşümlü çalışıyor; bölgedeki tür sayısı kadar çevirirsek o
## bölgenin tüm türlerini görmüş olmamız GEREKİR. Görmüyorsak seçici bazı
## türleri atlıyordur.
func _a_erisilebilirlik() -> void:
	for b in range(_m._engel_bolge.size()):
		var kume: Array = _m._engel_bolge[b]
		if kume.is_empty():
			_hatalar.append("bölge %d boş — o bölgede hiç engel doğmaz" % b)
			continue
		# Her iki hamle için de bölgedeki tür sayısının iki katı kadar çevir:
		# fazladan tur, dönüşümün gerçekten sarmaladığını da gösterir.
		for dodge in ["jump", "slide"]:
			for _i in range(kume.size() * 2):
				var tid: String = _m._engel_sec(dodge, b, 3, true)
				if tid != "":
					_gorulen[tid] = true
	var kacan: Array = []
	for tid in _m._engel_tur.keys():
		if not _gorulen.has(tid):
			kacan.append(tid)
	if not kacan.is_empty():
		_hatalar.append("%d tür hiçbir bölgede seçilemiyor (ölü içerik): %s"
			% [kacan.size(), str(kacan.slice(0, 6))])


## ── B) DESENLER KATALOĞA GİDİYOR MU ────────────────────────────────────────
## Katalog yüklense ve seçici çalışsa bile, `_spawn_pattern` eski sabit adları
## kullanmaya devam ediyorsa oyuncu tek bir yeni tür GÖRMEZ. Bu testin
## olmadığı bir dünyada A maddesi yeşil, oyun eski hâlinde kalırdı.
func _b_yonlendirme() -> void:
	for b in range(_m._engel_bolge.size()):
		_m._biome_idx = b
		for pi in range(_m.PATTERNS.size()):
			_temizle()
			_m._spawn_pattern(pi, _m.player.position.z - 40.0)
			for o in _m._obstacles:
				_desen_toplam += 1
				if _m._engel_tur.has(String(o["kind"])):
					_desenden_gelen += 1
					_gorulen[String(o["kind"])] = true
	_temizle()
	if _desen_toplam == 0:
		_hatalar.append("desenlerden hiç engel doğmadı — ölçüt boşta kaldı")
	elif _desenden_gelen * 100 / _desen_toplam < 80:
		_hatalar.append("desenlerin ürettiği engellerin yalnız %%%d'i katalogdan (en az %%80) — eski sabit adlar hâlâ baskın"
			% (_desenden_gelen * 100 / _desen_toplam))


## ── TESTİN KENDİ KİRLENMESİ ────────────────────────────────────────────────
## İlk sürüm her karede bir tür sınıyordu ve ikinci adımda oyuncuyu
## kaydırıyordu. Kayma 0,55 saniye sürer (`player_runner.slide()`), zıplama
## ise bir yay boyunca havada tutar. Sonuç: BİR SONRAKİ türün "hamlesiz"
## sınavı, oyuncu hâlâ kayarken/havadayken koşuyordu ve bütün kayma türleri
## "oyuncuya dokunmuyor" diye kırmızı verdi.
##
## Bu bir oyun hatası değil, TEST hatasıydı — ve tam olarak bu depodaki
## "testin kurulumu üretimin yapmadığı bir şeyi yapıyorsa o yol test
## edilmemiştir" dersinin aynadaki hâli: testin ARTIĞI, ölçtüğü şeyi bozuyordu.
## Her sınav artık oyuncunun NÖTR olmasını bekler.
## BEKLEMEK DEĞİL SIFIRLAMAK. Kaymanın bitmesini beklemek 227 tür × 33 kare
## eder ve testi dakikalarca sürdürür; üstelik `take_hit()` bir dokunulmazlık
## penceresi (`_iframe`) açtığı için ARDIŞIK sınavlar birbirini yalancı
## "hayalet engel" hâline getirir, canlar bitince de oyuncu kalıcı olarak
## düşer ve test ASILIR.
##
## Ölçütü de cana değil `o["hit"]` kaydına bağlıyoruz: `_check_collisions`
## o bayrağı kalkandan ve dokunulmazlıktan ÖNCE koyuyor, yani "engel oyuncuya
## değdi mi" sorusunun tek dürüst cevabı orada.
func _notr_yap() -> void:
	var p = _m.player
	p._hp = p.max_hp
	p._down = false
	p._iframe = 0.0
	p._slide_t = 0.0
	p._fly_t = 0.0
	p._y_vel = 0.0
	p.position.y = 0.0
	p.lane = 1
	_m._shield = false
	_m._atilim_t = 0.0


## ── C) ADİL Mİ: DOĞRU HAMLE GEÇER, HAMLESİZ ÇARPAR ─────────────────────────
func _c_adalet(tid: String) -> void:
	var t: Dictionary = _m._engel_tur[tid]
	var dodge := String(t["kacis"])

	# 1) HAMLESİZ → ÇARPMALI
	_temizle()
	_notr_yap()
	var o1: Dictionary = _m.spawn_one(tid, 1, _m.player.position.z, false)
	o1["z"] = _m.player.position.z
	o1["lane"] = 1
	if String(o1.get("anim", "")) == "bounce":
		# Zıplayan top TEPEDEYKEN bilerek geçirir (oyunun kuralı). Çarpma
		# sınavı için alçak fazına sabitle — yoksa test topun fazına göre
		# rastgele yeşil/kırmızı verir.
		o1["t"] = 0.0
		(o1["node"] as Node3D).position.y = 0.0
	_m._check_collisions()
	if not bool(o1["hit"]):
		_hatalar.append("%s: hamlesiz oyuncuya HİÇ dokunmuyor — hayalet engel" % tid)
	else:
		_adalet_carpan += 1

	# 2) DOĞRU HAMLE → GEÇMELİ
	_temizle()
	_notr_yap()
	var o2: Dictionary = _m.spawn_one(tid, 1, _m.player.position.z, false)
	o2["z"] = _m.player.position.z
	o2["lane"] = 1
	if dodge == "jump":
		_m.player.jump()
		# `jump()` yalnız dikey HIZ verir; `airborne()` ise y > 0,35 arar.
		# Aynı karede çarpışmayı sınarken oyuncu henüz yerdedir. Gerçek
		# oyunda zıplama yayın tepesinde engelle buluşur; test o ANI kurar.
		_m.player.position.y = 1.2
	else:
		_m.player.slide()
	_m._check_collisions()
	if bool(o2["hit"]):
		_hatalar.append("%s: doğru hamle (%s) yapıldığı hâlde çarpıyor — geçilemez engel"
			% [tid, dodge])
	else:
		_adalet_gecen += 1
	_temizle()


## ── D) MOTORUN BÖLGE SAYISI KATALOĞUNKİYLE TUTUYOR MU ──────────────────────
## Katalog 8 bölgeye tür dağıtıyorsa motor da 8 bölge sunmalı. Motor 6'da
## kalırsa son iki bölgenin bütün türleri ölü içeriktir ve hiçbir sayaç bunu
## görmez.
func _d_bolge_kapsami() -> void:
	var motor: int = _m._BIOMES.size()
	var katalog: int = _m._engel_bolge.size()
	if motor < katalog:
		_hatalar.append("motorda %d bölge var, katalog %d bölgeye tür atıyor — son %d bölgenin türleri hiç doğmaz"
			% [motor, katalog, katalog - motor])
	if _m.BIOME_LINES.size() < motor:
		_hatalar.append("BIOME_LINES %d metin taşıyor, %d bölge var — dizi taşar"
			% [_m.BIOME_LINES.size(), motor])
	# Bölge eşiği: en son bölgeye makul bir mesafede ULAŞILABİLMELİ.
	# Ulaşılamayan bölge, olmayan bölgedir.
	var son: int = _m._biome_at(100000.0)
	if son != motor - 1:
		_hatalar.append("100 km koşulsa bile son bölgeye (%d) ulaşılmıyor, %d'de kalıyor"
			% [motor - 1, son])


func _temizle() -> void:
	for o in _m._obstacles:
		var n = o["node"]
		if n != null and is_instance_valid(n):
			n.queue_free()
	_m._obstacles.clear()
	for c in _m._coins:
		var n2 = c["node"]
		if n2 != null and is_instance_valid(n2):
			n2.queue_free()
	_m._coins.clear()

class_name HumanRig
extends Node3D
## GERÇEK MODELLENMİŞ + ANİMASYONLU KARAKTER (BiboRig'in yerine geçer).
##
## ═══════════════════════════════════════════════════════════════════════════
## İLK SEÇİMİM YANLIŞTI — VE NEDEN
## ═══════════════════════════════════════════════════════════════════════════
##
## Önce `Universal Base Characters` + `Universal Animation Library` çiftini
## seçtim; iskelet uyumunu ölçtüm, 65/65 kemik birebir eşleşiyordu. Ölçüm
## doğruydu ama YANLIŞ SORUYA cevap veriyordu: "animasyon takılıyor mu" diye
## sordum, "bu model oyunda kullanılabilir mi" diye sormadım.
##
## Cevap hayırdı — o dosyalar modüler kostüm için hazırlanmış ÇIPLAK TABAN
## MESH'lerdi. Ekran görüntüsünde de öyle çıktı.
##
## `Ultimate Modular Men` paketini "62 kemik, uyumsuz" diye elemiştim.
## Uyumsuzluk gerçekti ama ÖNEMSİZDİ: o paketin KENDİ animasyonları var.
## `Humans_Master.glb` tek dosyada 48 mesh + 24 animasyon + iskelet taşıyor.
##
## ═══════════════════════════════════════════════════════════════════════════
## YAPI
## ═══════════════════════════════════════════════════════════════════════════
##
## Dosyada ON BİR giyimli karakter üst üste duruyor, her biri dört parça.
## Bir karakteri göstermek, ONUN parçalarını bırakıp diğerlerini gizlemek
## demek. Silmek yerine `visible = false`: iskelet paylaşıldığı için silme
## riskli, gizleme ise çizim maliyetini zaten sıfırlıyor.
##
## ARAYÜZ BİLEREK `BiboRig` İLE AYNI — oyun kodunda tek satır değiştirerek
## takas edilir, beğenilmezse tek satırla geri dönülür.

const MODEL := "res://assets/models/humans/Humans_Master.glb"
## DEĞER BANDI — `deger_bandi()` için. Rig hem oyuncuyu hem tribünü çiziyor ve
## ikisi AYNI bandda olamaz: biri kahraman, öteki çevre.
const VALUE_SCALE := preload("res://addons/umuty_engine/scripts/value_scale.gd")

## ═══════════════════════════════════════════════════════════════════════════
## BOLLUK: PARÇALAR KARIŞTIRILIR
## ═══════════════════════════════════════════════════════════════════════════
##
## Dosyada on bir HAZIR karakter var ama parçalar birbirinden bağımsız:
## `Casual_Body`, `Farmer_Legs`, `Punk_Head`, `Swat_Feet` aynı iskeleti
## paylaşıyor, yani KARIŞTIRILABİLİR. Hazır on bir yerine
##   11 gövde × 11 bacak × 11 kafa × 11 ayak = 14.641 farklı karakter
## çıkıyor — hiç ek varlık indirmeden, hiç ek disk harcamadan.
##
## Bu yalnız çeşitlilik değil, OYNANIŞ da: kalabalık sahnelerde (bibo-bash
## sokakları, bibo-market müşterileri) her figürün farklı olması dünyayı
## canlı gösterir. Aynı üç modelin tekrarı, kalabalığı "kopya ordusu" yapar.
##
## Karışım TOHUMLA belirlenir: aynı tohum her zaman aynı karakteri verir.
## Böylece oyuncunun seçtiği kostüm kalıcıdır ve kayıttan yüklenince değişmez.
const KARAKTERLER := ["Casual", "Casual2", "Adventurer", "Worker", "Punk",
					  "Suit", "Farmer", "Beach", "King", "Swat", "SpaceSuit"]
## Parça yuvaları. `Pants` bazı karakterlerde `Legs` yerine geçiyor; ikisi de
## denenip hangisi varsa o alınır.
const YUVALAR := ["Body", "Head", "Legs", "Feet"]
const PARCALAR := ["Body", "Feet", "Head", "Legs", "Pants"]

## Oyun durumu → animasyon adı. Eşleme oynanışa göre: koşu oyununda "run"
## yürüyüş değil KOŞUDUR. Klip yoksa `_klip()` Idle'a düşürür.
const DURUM := {
	"run": "Run", "run_fast": "Run", "walk": "Walk",
	# ⚠ "Jump" DİYE BİR KLİP YOK — ÖLÇÜLDÜ (model 24 klip taşıyor).
	# Eskiden burada `"jump": "Jump"` yazıyordu; `_klip()` bulamayıp kendi
	# yedeğine (Idle) düşüyordu, yani ZIPLAMA AYAKTA DURMA oynatıyordu ve
	# bunu hiçbir kapı görmüyordu. Artık taban AÇIKÇA Idle; havadaki duruş
	# `zipla_pozu.gd` (SkeletonModifier3D) ile ÜRETİLİYOR. Eşleme yalanmıyor,
	# kapı (`tools/qa/rol.py`) klibin varlığını denetliyor.
	"jump": "Idle", "fall": "Idle", "slide": "Roll", "crouch": "Idle_Neutral",
	# Kutlama: modelde dans klibi yok, el sallama VAR ve kareye bakıldı —
	# kaldırılmış kol kutlama olarak okunuyor. `force_state("cheer_dance")`
	# eskiden tabloda hiç yoktu ve sessizce Idle oynuyordu.
	"cheer_dance": "Wave", "sad": "Idle_Neutral",
	"idle": "Idle", "idle_look": "Idle_Neutral", "idle_bounce": "Wave",
	"down": "Death", "bonk": "HitRecieve", "hit": "HitRecieve_2",
	"punch": "Punch_Left", "punch2": "Punch_Right", "kick": "Kick_Left",
	"interact": "Interact", "shoot": "Gun_Shoot",
}


## ── GEÇİŞ SÜRESİ TABLOSU (2026-10-22) ───────────────────────────────────────
##
## ÖNCESİ: `_ap.play(klip, 0.12)` — DÖRT oyunda da tek sabit. Yani
## idle→walk ile run→jump aynı 0,12 s ile harmanlanıyordu. Oysa bunlar zıt
## şeyler: duruş değişimi YUMUŞAK olmalı (gözü yormasın), eyleme giriş
## KESKİN olmalı (tepki gecikmesin). Tek sayı ikisini de ortalamaya mahkûm
## ediyordu; oyun hem hantal hem titrek hissettiriyordu.
##
## Godot'un `AnimationNodeStateMachineTransition.xfade_time` varsayılanı 0.0'dır
## ve her geçişte AÇIKÇA ayarlanması gerekir — sabit tek sayı o kararın hiç
## verilmemiş hâliydi.
##
## Sayılar oynanış sınıfından türer, keyfi değil:
##   duruş↔yürüyüş  0,30  — oyuncu ritmi değiştiriyor, göz takip etsin
##   yürüyüş↔koşu   0,20  — aynı ailede hız değişimi
##   → zıplama      0,06  — girdiye ANINDA karşılık (≈4 kare @60)
##   düşüş→iniş     0,08  — temas keskin okunmalı
##   → darbe/vuruş  0,05  — vuruş anı harmanla yumuşatılmaz
##   → ölüm         0,18  — tek yumuşak çıkış
const GECIS := {
	"idle>walk": 0.30, "walk>idle": 0.30,
	"idle>run": 0.26, "run>idle": 0.30,
	"walk>run": 0.20, "run>walk": 0.20,
	"run>run_fast": 0.16, "run_fast>run": 0.16,
	"jump": 0.06, "fall": 0.06, "slide": 0.08,
	"bonk": 0.05, "hit": 0.05,
	"punch": 0.05, "punch2": 0.05, "kick": 0.05, "shoot": 0.05,
	"down": 0.18, "interact": 0.14,
}
const GECIS_VARSAYILAN := 0.12


## İki durum arasındaki harman süresi. Önce yönlü çift (`a>b`), sonra yalnız
## hedef durum, sonra varsayılan aranır.
static func gecis_suresi(onceki: String, sonraki: String) -> float:
	var cift := "%s>%s" % [onceki, sonraki]
	if GECIS.has(cift):
		return float(GECIS[cift])
	if GECIS.has(sonraki):
		return float(GECIS[sonraki])
	return GECIS_VARSAYILAN

var state := "idle"
var _skel: Skeleton3D
var _ap: AnimationPlayer

## ── ANİMASYON HIZI — RİG ARAYÜZÜ TEKDÜZE OLMALI ────────────────────────────
##
## ÖLÇÜLDÜ (2026-09-30): `BiboRig`de `speed_scale` vardı, `HumanRig`de YOKTU
## ve iki oyun ona yazıyordu — iki FARKLI biçimde bozularak:
##
##   · bibo-bash `player_controller.gd:281` doğrudan atıyor
##     (`_rig.speed_scale = ...`) → insan rig'li karakterlerde HER KARE
##     "Invalid assignment of property" hatası. Koşu animasyonu hiç
##     hızlanmıyor, üstelik hata günlüğü dolduğu için başka hatalar maskeleniyor.
##   · bibo-tumble `main.gd:494` `grig.set("speed_scale", 1.0)` ile yazıyor.
##     `Object.set()` olmayan özelliğe SESSİZCE hiçbir şey yapmaz — ne hata
##     ne uyarı. Aynı kusur, hiç görünmeyen hâli.
##
## Kusurun kökü kod değil ARAYÜZ: iki rig aynı yerde kullanılıyorsa aynı
## yüzeyi sunmalı. Özellik eklendi ve GERÇEKTEN uygulanıyor — `AnimationPlayer`
## hızı ölçekleniyor, yani hızlı koşarken animasyon da hızlanıyor.
var speed_scale := 1.0:
	set(v):
		speed_scale = v
		if _ap != null and is_instance_valid(_ap):
			_ap.speed_scale = v
var _mesh_ler: Array = []
var _tek_t := 0.0
var _tek_sonrasi := "idle"
## ── HAVADA DURUŞ ───────────────────────────────────────────────────────────
## Modelde `Jump` klibi YOK (ölçüldü: 24 klip, hiçbiri o değil) ve `_klip()`
## bulamayınca Idle'a düşüyordu — yani zıplama AYAKTA DURMA oynatıyordu.
## Poz artık üretiliyor (`zipla_pozu.gd`, künyesi orada).
const ZIPLA_POZU := preload("res://addons/umuty_engine/scripts/zipla_pozu.gd")
## Renk okuma/yazma tek kaynaktan: malzeme tipi ayrımı `stylize.gd`de.
const STILIZE := preload("res://addons/umuty_engine/scripts/stylize.gd")
const HAVA_DURUMLARI := ["jump", "fall"]
const POZ_HIZ := 9.0          ## karışım hızı (1/s) — kalkış/iniş sert olmasın
var _poz: SkeletonModifier3D = null


static func attach(parent: Node3D, char_id := "character-a", rig_scale := 1.0) -> HumanRig:
	var r := HumanRig.new()
	r.scale = Vector3.ONE * rig_scale
	parent.add_child(r)
	r._kur(char_id)
	return r


func _kur(char_id: String) -> void:
	if not ResourceLoader.exists(MODEL):
		push_warning("HumanRig: model yok — %s" % MODEL)
		return
	var kar := (load(MODEL) as PackedScene).instantiate()
	# ── YÖN DÜZELTMESİ ──────────────────────────────────────────────────────
	# Model kendi ileri yönü olarak +Z kullanıyor; bu oyunlarda koşu yönü −Z.
	# Düzeltmeden karakter YÜZÜ KAMERAYA DÖNÜK biçimde ilerliyordu, yani
	# geri geri koşuyordu. Animasyon doğru oynuyordu — yalnız model ters
	# duruyordu, bu yüzden testlerde yakalanmadı; ancak gözle görülür.
	kar.rotation.y = PI
	add_child(kar)
	_skel = kar.find_child("Skeleton3D", true, false) as Skeleton3D
	_ap = kar.find_child("AnimationPlayer", true, false) as AnimationPlayer
	# ⚠ HAVADA DURUŞ DEĞİŞTİRİCİSİ İSKELETİN ÇOCUĞU OLMALI.
	# `SkeletonModifier3D` yalnız `Skeleton3D`in doğrudan çocuğuyken
	# `_process_modification()` çağrılır; başka yere eklenirse SESSİZCE
	# hiçbir şey yapmaz — tam da bu dosyanın düzelttiği kusur sınıfı.
	if _skel != null:
		_poz = ZIPLA_POZU.new()
		_skel.add_child(_poz)
	# `char_id` oyunlarda "character-a".."character-l" biçiminde geliyor.
	# Harf sırasını listeye eşliyoruz; mevcut kostüm/perk sistemi hiç
	# değişmeden çalışmaya devam ediyor.
	var idx := 0
	var son := char_id.substr(char_id.length() - 1, 1)
	if son.length() == 1 and son >= "a" and son <= "z":
		idx = (son.unicode_at(0) - "a".unicode_at(0)) % KARAKTERLER.size()
	# KARIŞIM: her yuva için ayrı karakterden parça seçilir. `char_id` tohum
	# görevi görüyor, yani aynı kimlik her zaman aynı figürü üretir.
	var karisim: Dictionary = _karisim_uret(char_id, idx)
	_sec_karisim(kar, karisim)
	# `force_state` ŞART, `set_state` DEĞİL.
	#
	# `state` değişkeni zaten "idle" ile başlıyor; `set_state("idle")` çağrısı
	# `s == state` kontrolüne takılıp ERKEN DÖNÜYOR ve hiçbir klip oynatılmıyor.
	# Sonuç: karakter T-POZUNDA donuyor. Oyunda fark edilmedi çünkü oyun hemen
	# `set_state("run")` çağırıyor ve o farklı bir durum; ama duran bir karakter
	# (menü, kalabalık NPC, mağaza önizlemesi) T-pozunda kalırdı.
	force_state("idle")


## Tohumdan parça karışımı üret.
##
## `saf` true ise karıştırma yapılmaz — oyuncunun kilitli/satın aldığı kostüm
## bozulmasın diye. Kalabalık NPC'lerde karışım açık, oyuncuda kapalı olmalı;
## oyuncunun kostümü bir ÖDÜLDÜR, rastgele üretilmiş olmamalı.
func _karisim_uret(tohum: String, temel: int, saf := false) -> Dictionary:
	var out := {}
	if saf:
		for y in YUVALAR:
			out[y] = String(KARAKTERLER[temel])
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(tohum)
	for y in YUVALAR:
		out[y] = String(KARAKTERLER[rng.randi() % KARAKTERLER.size()])
	return out


## Karışıma göre parçaları göster. Her yuvadan tek parça görünür.
func _sec_karisim(kok: Node, karisim: Dictionary) -> void:
	_mesh_ler.clear()
	var istenen := {}
	for y in karisim.keys():
		istenen[String(karisim[y]) + "_" + String(y)] = true
		# `Legs` yoksa `Pants` denenir — Farmer gibi karakterlerde ad farklı.
		if String(y) == "Legs":
			istenen[String(karisim[y]) + "_Pants"] = true
	for mi in _tum_mesh(kok):
		var n: String = String((mi as Node).name)
		var bizim: bool = istenen.has(n)
		(mi as MeshInstance3D).visible = bizim
		if bizim:
			(mi as MeshInstance3D).extra_cull_margin = 4.0
			_opaklastir(mi as MeshInstance3D)
			_mesh_ler.append(mi)
	if _mesh_ler.is_empty():
		push_warning("HumanRig: karışım boş çıktı, ilk karaktere düşülüyor")
		_sec(kok, String(KARAKTERLER[0]))


## Tek karakterin parçalarını göster (yedek yol).
func _sec(kok: Node, ad: String) -> void:
	_mesh_ler.clear()
	for mi in _tum_mesh(kok):
		var n: String = String((mi as Node).name)
		var bizim := false
		for p in PARCALAR:
			if n == ad + "_" + String(p):
				bizim = true
				break
		(mi as MeshInstance3D).visible = bizim
		if bizim:
			# ── GÖRÜŞ ALANI KIRPMA DÜZELTMESİ ───────────────────────────────
			# Deriye bağlı (skinned) mesh'lerde Godot'un hesapladığı sınırlayıcı
			# kutu DİNLENME POZUNA ait ve bu dosyada bozuk geliyor: ölçüldüğünde
			# (2.0, 1.0, 0.0) — yani DERİNLİĞİ SIFIR. Motor bu kutuyu kadranın
			# dışında sayıp mesh'i eliyor ve karakter EKRANDA HİÇ GÖRÜNMÜYOR.
			# Hata vermiyor, uyarı vermiyor; sadece yok.
			# `extra_cull_margin` kutuyu şişirerek elemeyi engeller. Maliyeti
			# yok denecek kadar az: tek karakter için birkaç metreküp.
			(mi as MeshInstance3D).extra_cull_margin = 4.0
			_opaklastir(mi as MeshInstance3D)
			_mesh_ler.append(mi)
	if _mesh_ler.is_empty():
		# GÜVENLİ DÜŞÜŞ: ad eşleşmezse hiçbir şey görünmez kalırdı. Görünmez
		# oyuncu, kırık oyundan beterdir — çünkü hata vermez.
		push_warning("HumanRig: '%s' bulunamadı, ilk karaktere düşülüyor" % ad)
		for mi in _tum_mesh(kok):
			if String((mi as Node).name).begins_with(String(KARAKTERLER[0]) + "_"):
				(mi as MeshInstance3D).visible = true
				_mesh_ler.append(mi)


## SAYDAMLIK KAPATILIR — GÖRÜNMEZLİĞİN GERÇEK SEBEBİ BUYDU.
##
## FBX içe aktarımı malzemeleri `TRANSPARENCY_ALPHA_SCISSOR` (mod 2) ile
## kuruyor. Bu modda alfa değeri eşiğin ALTINDA kalan her piksel atılır;
## dokusuz/alfasız bir malzemede bu, MESH'İN TAMAMININ yok olması demek.
## Ekranda hiçbir şey yoktu, hata da uyarı da yoktu.
##
## Bu karakterlerin saydam parçası yok — hepsi opak giysi ve ten. Saydamlığı
## kapatmak hem sorunu çözer hem de çizimi hızlandırır (opak geçiş daha ucuz).
func _opaklastir(mi: MeshInstance3D) -> void:
	for i in mi.get_surface_override_material_count():
		var m: Material = mi.get_active_material(i)
		var sm: StandardMaterial3D = m as StandardMaterial3D
		if sm == null:
			continue
		var k := sm.duplicate() as StandardMaterial3D
		k.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		k.alpha_scissor_threshold = 0.0
		# ALFA KANALI DA TEMİZLENİR: albedo alfası 0 gelmişse opak modda bile
		# bazı yollarda sorun çıkarır.
		k.albedo_color = Color(k.albedo_color.r, k.albedo_color.g, k.albedo_color.b, 1.0)
		mi.set_surface_override_material(i, k)


func _tum_mesh(n: Node) -> Array:
	var out: Array = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_tum_mesh(c))
	return out


## Klip adını çöz. Dosyadaki adlar "CharacterArmature|...|Idle" gibi önekli.
func _klip(ad: String) -> String:
	if _ap == null:
		return ""
	var liste := _ap.get_animation_list()
	for a in liste:
		if a == ad or a.ends_with("|" + ad) or a.ends_with("/" + ad):
			return a
	# YEDEK: klip yoksa Idle. Hiç oynatmamak karakteri T-pozunda dondurur ve
	# bu, yanlış animasyondan çok daha kötü görünür.
	for a in liste:
		if a.ends_with("Idle"):
			return a
	return String(liste[0]) if liste.size() > 0 else ""


func set_state(s: String) -> void:
	if state == "down":
		return
	# ÖLÜM HER ZAMAN KAZANIR — tek seferlik klip onu bloke etmemeli.
	# `BiboRig`de böyle bir koruma yoktu; davranış farkı takas edilebilirliği
	# bozar ve `smoke_boot` bunu yakalamıştı.
	if s == "down":
		_tek_t = 0.0
		state = s
		_oynat(s, false)
		return
	if _tek_t > 0.0 or s == state:
		return
	state = s
	_oynat(s, true)


func force_state(s: String) -> void:
	state = s
	_tek_t = 0.0
	_oynat(s, true)


func one_shot(s: String, dur := 0.7) -> void:
	_tek_sonrasi = "idle" if state == "down" else state
	_tek_t = dur
	_oynat(s, false)


func punch() -> void:
	one_shot("punch", 0.55)


func _oynat(s: String, dongu: bool) -> void:
	if _ap == null:
		return
	var klip := _klip(String(DURUM.get(s, "Idle")))
	if klip == "":
		return
	var a := _ap.get_animation(klip)
	if a:
		a.loop_mode = Animation.LOOP_LINEAR if dongu else Animation.LOOP_NONE
	# Harman süresi GEÇİŞE göre; tek sabit değil (bkz. GECIS tablosu).
	_ap.play(klip, gecis_suresi(state, s))


func _process(delta: float) -> void:
	# Havada duruş karışımı — durum değişince sert geçmesin.
	if _poz != null:
		var hedef := 1.0 if state in HAVA_DURUMLARI else 0.0
		var a: float = _poz.get("agirlik")
		if not is_equal_approx(a, hedef):
			_poz.set("agirlik", move_toward(a, hedef, POZ_HIZ * delta))
	if _tek_t > 0.0:
		_tek_t -= delta
		if _tek_t <= 0.0:
			_oynat(_tek_sonrasi, true)
			state = _tek_sonrasi


## ── DEĞER BANDI — RİGİN GÖRÜNEN TÜM YÜZEYLERİ ─────────────────────────────
##
## NEDEN RİGİN İÇİNDE: karakterin hangi mesh'lerinin görünür olduğunu yalnız
## rig bilir (`_mesh_ler`, karışım seçiminden sonra doluyor). Dışarıdan tüm
## ağacı gezmek gizli parçaları da boyardı — bedava değil, çünkü her boyama
## malzemeyi kopyalıyor.
##
## TÜM YÜZEYLER: `Humans_Master.glb` içinde beş yüzeye kadar mesh var; yalnız
## yüzey 0'ı boyamak karakteri yarı stilize bırakır ve HATA VERMEZ —
## `set_body_tint` bu dersi zaten yemişti, band da aynı tuzağın içinden geçiyor.
##
## Malzeme KOPYALANIR: aynı GLB'yi tribündeki 12 seyirci de kullanıyor.
## Paylaşılan kaynağa yazmak oyuncuyu boyarken seyirciyi de boyardı.
## ── İÇ DEĞER YAPISI KORUNUR — TEK `t` KARAKTERİ DÜZLEŞTİRİYORDU ──────────
##
## İlk sürüm rigin HER yüzeyine aynı `t`yi veriyordu. Ölçüt iyileşti
## (kontrast 1,12 → 2,64) ama KAREYE BAKINCA hata görüldü: karakterin koyu
## pantolonu, açık gömleği ve teni aynı değere çıktı; figür içindeki bütün
## ayrım silindi ve ortaya tek parça neon bir silüet çıktı. `value_scale.gd`
## bunu zaten yazıyor: "Bandlar ARALIK verir, tek değer değil... yoksa sahne
## poster gibi düzleşir."
##
## Doğrusu: figürün KENDİ değer sırasını koru, sırayı bandın penceresine
## ölçekle. Böylece hem kahraman sahnenin en açık öğesi olur, hem de kıyafet
## katmanları birbirinden ayrılmaya devam eder.
##
## `t_alt`/`t_ust` bandın hangi diliminin kullanılacağını söyler. Tek renkli
## bir rigde (bütün yüzeyler aynı parlaklıkta) bölme sıfıra düşer; o durumda
## üst uca sabitlenir — kahraman hep en açık kalır.
func deger_bandi(band: int, t_alt := 0.55, t_ust := 1.0) -> void:
	# 1. GEÇİŞ: rigin mevcut değer aralığını ölç.
	var en_az := 1.0
	var en_cok := 0.0
	for mi in _mesh_ler:
		var yuzey: int = maxi((mi as MeshInstance3D).get_surface_override_material_count(), 1)
		for y in yuzey:
			var sm := (mi as MeshInstance3D).get_active_material(y) as StandardMaterial3D
			if sm == null:
				continue
			var l := sm.albedo_color.get_luminance()
			en_az = minf(en_az, l)
			en_cok = maxf(en_cok, l)
	var aralik: float = en_cok - en_az
	# 2. GEÇİŞ: her yüzeyi kendi sırasına göre bandın dilimine yerleştir.
	for mi in _mesh_ler:
		var yuzey: int = maxi((mi as MeshInstance3D).get_surface_override_material_count(), 1)
		for y in yuzey:
			var m: Material = (mi as MeshInstance3D).get_active_material(y)
			var sm: StandardMaterial3D = m as StandardMaterial3D
			if sm == null:
				continue
			var oran: float = 1.0 if aralik < 0.02 \
				else clampf((sm.albedo_color.get_luminance() - en_az) / aralik, 0.0, 1.0)
			var kopya := sm.duplicate() as StandardMaterial3D
			VALUE_SCALE.apply(kopya, band, lerpf(t_alt, t_ust, oran))
			_notru_koru(kopya, sm.albedo_color)
			(mi as MeshInstance3D).set_surface_override_material(y, kopya)


## ── NÖTR YÜZEY NÖTR KALIR — BANDIN DOYGUNLUK TABANININ SESSİZ ZARARI ──────
##
## `value_scale.gd::band()` doygunluğu bandın penceresine KELEPÇELER ve
## KAHRAMAN bandının tabanı 0.45. Dokulu malzemede bu tuzak zaten biliniyor
## (modülün kendi notu: beyaz çarpan kırmızıya boyanıyor); DOKUSUZ ama NÖTR
## renklerde aynı tuzak açık kalmıştı.
##
## GÖZLE YAKALANDI: karakterin gri kot pantolonu YEŞİL, lacivert-beyaz
## ayakkabısı MOR çıktı. Sebep: gri bir rengin "tonu" anlamsız bir sayıdır
## (doygunluk sıfıra yakınken hue gürültüdür). Tabanı 0.45'e çekmek o
## gürültüyü gerçek bir renge çevirir — yani modül, tasarımcının hiç
## seçmediği bir rengi üretir.
##
## Ölçüt bunu görmez: kontrast gerçekten artar. Bu yüzden kural sayıdan değil
## KAREDEN geldi. Değer yine banda taşınır (bandın asıl işi odur); yalnız
## kaynak nötrse doygunluk kaynağınki kalır.
##
## Eşik 0.18: bunun altında renk "gri/bej" diye okunur, üstünde gerçek bir
## renk kararıdır ve bandın onu güçlendirmesi doğrudur.
static func _notru_koru(hedef: StandardMaterial3D, kaynak: Color) -> void:
	if kaynak.s >= 0.18 or hedef.albedo_texture != null:
		return
	var c := hedef.albedo_color
	hedef.albedo_color = Color.from_hsv(c.h, kaynak.s, c.v, c.a)


func set_body_tint(c: Color) -> void:
	for mi in _mesh_ler:
		# ── TÜM YÜZEYLER ──────────────────────────────────────────────────
		# Yalnız yüzey 0 boyanıyordu. `Humans_Master.glb` içinde 5 yüzeye
		# kadar mesh var (Cube.016, Cube.015); o parçalarda tonun yarısı
		# uygulanıyor, yarısı uygulanmıyordu. Görsel olarak "bazı kıyafet
		# parçaları tona girmiyor" diye çıkar ve sebebi görünmez.
		var yuzey: int = maxi((mi as MeshInstance3D).get_surface_override_material_count(), 1)
		for y in yuzey:
			var m: Material = (mi as MeshInstance3D).get_active_material(y)
			if m == null:
				continue
			# ── MALZEME TİPİ NE OLURSA OLSUN BOYANIR ─────────────────────
			# ⚠ ESKİ HÂLİ `as StandardMaterial3D` yapıp null gelince
			# `continue` diyordu. `stylize.gd` oyuncu ağacını
			# `ShaderMaterial`e ÇEVİRİYOR (`apply_tree` →
			# `set_surface_override_material`), yani kostüm tonu için
			# yazılmış her satır stilize edilmiş bir karakterde SESSİZCE
			# atlanıyordu — ton hiçbir yüzeye işlemiyordu
			# (`umuty-malzeme-donusumu-korlestirir`).
			#
			# Tip ayrımı EL İLE YAPILMAZ: `stylize.gd` bunun için zaten
			# `renk_oku`/`renk_yaz` taşıyor ve `renk_yaz` yazamadığında
			# `false` dönüyor — sessiz başarısızlık görünür olsun diye.
			# İkinci bir kopya tip bilgisi yazmak, er geç ayrışacak bir
			# ikinci doğruluk kaynağı olurdu.
			var kopya := m.duplicate() as Material
			# TON KATILIR, EZİLMEZ: model kendi kıyafet renklerini taşıyor.
			# %45 ton katınca karakter tek düze turuncuya boyanmıştı
			# (ekrandan görüldü); ton bir VURGU olmalı, boya değil.
			if not STILIZE.renk_yaz(kopya,
					STILIZE.renk_oku(kopya, Color.WHITE).lerp(c, 0.12)):
				continue
			(mi as MeshInstance3D).set_surface_override_material(y, kopya)

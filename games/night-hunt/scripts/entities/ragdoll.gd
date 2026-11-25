class_name ActiveRagdoll
extends Node2D
## AKTİF RAGDOLL — projenin farkı burada.
##
## REFERANSTA düşman iki hâlde bulunur: "yürüyen sprite" ya da "ölü ragdoll". Arası
## yoktur. Bizde düşman DAİMA fizik gövdesidir:
##   · yaşarken uzuvlara hedef açıya doğru tork uygulanır → ayakta durur, yürür
##   · vuruldukça tork KATSAYISI düşer → sendeler, tökezler, dizi bükülür
##   · ölünce katsayı 0 → saf ragdoll, ek kod yok
## Sendeleme için ayrı animasyon YAZILMAZ; canın düşmesi torku düşürür ve fizik
## gerisini kendi yapar. Bu, hasarın GÖRÜNÜR olmasını sağlar.
##
## UZUV YAPISI (6 gövde, 5 eklem):
##       kafa
##        │
##      gövde ──┬── sağ kol
##        │      └── sol kol
##      ┌─┴─┐
##   sol bacak  sağ bacak
##
## MİMARİ — KİNEMATİK GÖVDE + FİZİK UZUVLAR
##
## İlk denemem tüm uzuvları serbest `RigidBody2D` yapıp gövdeyi TORKLA ayakta
## tutmaktı. Üç tur ölçüm sonunda çalışmadığı kanıtlandı: dikeylik 11–14 px'te
## kalıyordu, oysa iskelet geometrisi 30 px'e izin veriyor — yani ragdoll her
## seferinde çöküyordu. Tork tek başına bir gövdeyi yerçekimine karşı ayakta
## tutamıyor; gerçek motorlarda bunun için ayrı bir çözücü var.
##
## GERÇEK OYUNLARIN YOLU: gövde YAŞARKEN kinematiktir (fizik onu itmez, kod
## sürer), uzuvlar ona eklemle bağlı serbest fizik gövdeleridir. Sonuç:
##   · yaşarken : gövde dik ve yürüyor, kol/bacak fizikle savruluyor → CANLI
##   · hasarlı  : uzuv torku düşüyor → uzuvlar sarkıyor, sendeleme görünüyor
##   · ölünce   : gövde `freeze = false` → HER ŞEY ragdoll, tek satır
## Bu, hem kararlı hem de istediğimiz üç hâli tek mekanizmayla veriyor.
##
## PD KONTROLÜ: uzuvlara `tork = kp*(hedef−açı) − kd*açısal_hız`. Yalnız P terimi
## uzuvları hedefin çevresinde sonsuza kadar salındırır; D terimi söndürür.

signal died()
## Uzuv canı sıfırlandı — o uzuv işlevini kaybetti. Sesi ve geri bildirimi
## sahne tarafı çalar; ragdoll kendi sesini çalmaz (tek ses sistemi kuralı).
signal limb_broken(limb: int)
## Vuruş yendi — konum ve uzuv çarpanıyla. Ses sistemi buna bağlanır; ragdoll
## sesi KENDİ çalmaz (bu depoda ses tek bir sistemden geçer, yoksa öncelik ve
## havuz yönetimi dağılır).
signal aci_verdi(konum: Vector2, carpan: float)

enum Limb { HEAD, TORSO, ARM_L, ARM_R, LEG_L, LEG_R }

const LIMB_NAMES := ["kafa", "gövde", "sol_kol", "sağ_kol", "sol_bacak", "sağ_bacak"]
## Uzva göre hasar çarpanı — kafaya vurmak ödüllendirilir, kol/bacak yavaşlatır.
const LIMB_DAMAGE := {Limb.HEAD: 3.0, Limb.TORSO: 1.0, Limb.ARM_L: 0.6,
					  Limb.ARM_R: 0.6, Limb.LEG_L: 0.7, Limb.LEG_R: 0.7}

## PD katsayıları. Ölçümle ayarlandı (ragdoll_test): kp düşükse düşman ayakta
## kalamıyor, yüksekse fizik değil animasyon gibi katı duruyor.
const KP := 46.0
const KD := 7.5
## KOLUN UZANMA AÇISI (rad). Kol sarkma dengesinden UZAK bir hedefi tutmalı;
## yoksa "kolu tutuyor" ile "kol sarkıyor" ekranda aynı görünür ve uzuv hasarı
## görünmez kalır. 1,15 rad (66°) ile el yürüyüş yönüne doğru uzanır.
const ARM_REACH := 1.15

## ── TOPALLATMA — BACAK NİŞANINI BİR KARARA ÇEVİREN ŞEY ──────────────────────
##
## ÖLÇÜLDÜ (`tools/qa/denge_nh.py`, 2026-09-30): dört saf nişan politikası
## üç tohumda da HİÇ ÇAKIŞMADAN sıralandı — kafa 13 dalga / 122 öldürme,
## gövde 6/33, kol 4/19, **bacak 3/10**. Karma politika (uzakta kafa, yakında
## bacak) da saf kafanın altında kaldı (9/60). Yani bacağın işe yaradığı tek
## bir durum bile yoktu: karar diye bir şey yoktu, tek doğru cevap vardı.
##
## SEBEP YAPISALDI, AYAR DEĞİL. Yukarıdaki `vigor` (can/azami can) düşmanı
## zaten yavaşlatıyor ve kafa 3,0 çarpanla vurduğu için **kafa nişanı
## bacaktan DAHA HIZLI yavaşlatıyordu**. Üstelik bacağı işlevsiz bırakmak
## `limb_hp`yi 100'den 0'a indirmeyi gerektiriyor (tabancayla ~4 isabet) ve
## o 4 isabet kafaya gitseydi düşman çoktan ÖLMÜŞ olurdu — ölü düşmanın hızı
## sıfırdır. Bir "yavaşlatma" mekaniği, öldürmekten UCUZ olmadıkça öldürmeye
## yenilir.
##
## ÇÖZÜM: bacak isabeti artık `limb_hp` aşınmasını BEKLEMEZ; tek isabet anlık
## ve kısa süreli bir topallama uygular. Böylece bacak "öldürmenin yavaş hâli"
## olmaktan çıkıp AYRI BİR ŞEY satar: ucuza zaman. Kalabalık bastırdığında bir
## mermiyle 1,6 saniye almak, üç mermiyle bir düşman öldürmekten farklı bir
## karardır — tasarımın (`DESIGN.md`) baştan vaat ettiği karar da buydu.
## İLK DENEME FAZLA GÜÇLÜYDÜ VE ÖLÇÜMLE GERİ ALINDI. 1,6 sn / %65 yavaşlama
## tazelenebilir olunca sürekli ateş = SÜREKLİ yavaşlama demekti: `bacak`
## politikası üç koşuda da hiç ölmedi ama **dalga 2'de 8 öldürmeyle takıldı**.
## Oyuncu ölümsüz, oyun ilerlemiyor — bu bir strateji değil kilitlenme. (Geçit
## bunu ilk sürümde göremedi; `denge_nh.py`ye üçüncü ölçüt o yüzden eklendi.)
##
## DÜZELTME: topallama TAZELENMEZ ve bittikten sonra kısa bir bağışıklık var.
## Bir bacak isabeti bir kez zaman satın alır; ikincisini almak için beklemek
## gerekir. Üst sınır: sürekli ateşte bile zamanın 1,2/(1,2+1,5) = %44'ünde
## yavaş, gerisinde normal — yani ortalama ~%24 yavaşlama, kilitlenme değil.
const TOPAL_SURE := 1.2      # sn — bir bacak isabetinin satın aldığı zaman
const TOPAL_CARPAN := 0.45   # yürüme hızı çarpanı (%55 yavaşlama)
const TOPAL_BEKLEME := 1.5   # sn — bittikten sonra yeniden topallatılamaz
## Gövdenin ayaklardan olması gereken yükseklik ve destek katsayısı.
## Ölçümle ayarlandı: düşük STAND_KP'de düşman çöküyor, yüksekte zıplıyor.
## GÖVDE MERKEZİNİN ZEMİNDEN YÜKSEKLİĞİ — geometriden hesaplandı:
##   gövde merkezi yerel y = -16
##   bacak merkezi yerel y = +14, yarı-yükseklik 20 → ayak ucu yerel y = +34
##   aradaki mesafe = 34 − (−16) = 50 px
## İlk sürümde 34 yazmıştım; bacaklar zemine 16 px GÖMÜLÜYOR, çarpışma onları
## yukarı itiyor ve duruş bozuluyordu (ölçüldü: dikeylik 23 px).
const STAND_HEIGHT := 50.0
## KALDIRMA KATSAYISI: 26'da kuvvet gövdenin KENDİ AĞIRLIĞINDAN azdı
## (40 × 26 × 3.4 = 3536 < 3.4 × 1400 = 4760) — kafa ve kolları da taşıması
## gerektiği hâlde kendi ağırlığını bile kaldıramıyordu.
const STAND_KP := 120.0

var max_health := 100.0
var health := 100.0
var walk_dir := -1.0            # -1 sola, +1 sağa
var walk_speed := 62.0
var alive := true
## Uzuv hasarı — her uzvun kendi bütünlüğü. 0 olursa o uzuv işlevini kaybeder.
var limb_hp := {}
## Kalan topallama süresi (sn). Bacak isabetinde `TOPAL_SURE`'ye kurulur.
var _topal_t := 0.0
## Yeniden topallatılabilmesine kalan süre (sn) — tazelenmeyi engeller.
var _topal_bekle := 0.0
## Dalga uzadıkça büyüyen saldırganlık çarpanı — `main.gd` yazar.
##
## TOPALLATMANIN ZORUNLU TAMAMLAYICISI. Topallatma oyuncuya ZAMAN satar;
## satılan şeyin fiyatı sabitse oyuncu sonsuz zaman alır ve oyun durur —
## ölçüldü: bacak politikası hiç ölmeden dalga 2'de takılıyordu. Öfke,
## zamanın fiyatını yükseltir: bekleyebilirsin, ama bedava değil.
var ofke := 1.0

## ── ASGARİ YAKLAŞMA HIZI — "ULAŞAMAYAN DÜŞMAN" KİLİDİ ───────────────────────
##
## Hız çarpanları ÇARPIM hâlinde birikiyor: `vigor` (can) × `leg_ok` (bacak
## sağlığı) × topallama. Üçü birden düşünce çarpım sıfıra yaklaşıyor ve ağır
## yaralı bir düşman ARTIK HİÇ VARAMIYOR.
##
## ÖLÇÜLDÜ (`denge_nh.py`, 5 tohum): bacak-spam politikasında oyuncu dalga
## 2'de 8 düşman öldürüp takılıyordu — son düşman iki bacağı da parçalanmış
## hâlde (`leg_ok` tabanı 0,15) ve canı düşük (`vigor` ~0,2) olduğu için
## taban hızın ~%3'üyle sürünüyor, oyuncuya asla ulaşmıyordu. Oyuncu
## kaybedemiyor, dalga ilerlemiyor. Dalga sabrı (öfke) bunu AZALTTI ama
## çözmedi: 2,5× çarpan bile 0,03'ü 0,075 yapıyor.
##
## Kural: bir düşman ne kadar yaralı olursa olsun, VARABİLECEK kadar hızlı
## kalır. Yavaşlatma bir gecikmedir, bir muafiyet değil.
const ASGARI_HIZ := 0.30   # taban hızın oranı — öfkeyle birlikte ölçeklenir

var bodies: Array = []          # Limb sırasında RigidBody2D
var joints: Array = []
var _target_angles := []
var _tone := Color("#8A6BA8")
## Göz parıltısı şiddeti — gece 1'e yaklaşır, gündüz sönük. Sahne tarafından set edilir.
var eye_glow := 0.0:
	set(v):
		eye_glow = v
		if bodies.size() > 0 and is_instance_valid(bodies[0]):
			var e := (bodies[0] as Node).get_node_or_null("EyeGlow")
			if e:
				(e as PointLight2D).energy = v
## Düşman türü — LimbArt.Kind. Siluet buna göre değişir.
var kind := 0

func build(tone: Color, hp := 100.0) -> void:
	_tone = tone
	max_health = hp
	health = hp
	for i in 6:
		limb_hp[i] = 100.0
	# ── gövdeler ─────────────────────────────────────────────────────────────
	# boyutlar: insan oranına yakın ama fizik için sadeleştirilmiş
	var spec := [
		# KAFA ÖLÇÜSÜ: r=15 gövde yarı-genişliğine (13) eşitti; ekran görüntüsünde
		# oransız, "oyuncak" gibi okunuyordu. r=11.5 insan oranına yakın.
		[Limb.HEAD,   Vector2(0.0, -48.0), Vector2(11.5, 11.5), 1.0],
		[Limb.TORSO,  Vector2(0.0, -16.0), Vector2(13.0, 22.0), 3.4],
		[Limb.ARM_L,  Vector2(-13.0, -18.0), Vector2(5.0, 17.0), 0.7],
		[Limb.ARM_R,  Vector2(13.0, -18.0), Vector2(5.0, 17.0), 0.7],
		[Limb.LEG_L,  Vector2(-6.0, 14.0), Vector2(6.0, 20.0), 1.1],
		[Limb.LEG_R,  Vector2(6.0, 14.0), Vector2(6.0, 20.0), 1.1],
	]
	for s in spec:
		var b := RigidBody2D.new()
		b.mass = float(s[3])
		b.position = s[1] as Vector2
		b.gravity_scale = 1.0
		if int(s[0]) == Limb.TORSO:
			# GÖVDE YAŞARKEN KİNEMATİK: fizik onu itmez, `_physics_process` sürer.
			b.freeze = true
			b.freeze_mode = RigidBody2D.FREEZE_MODE_KINEMATIC
		# SÖNÜMLEME: sönümsüz uzuvlar sonsuza kadar sallanır ve ragdoll "lastik"
		# gibi görünür. Açısal sönümleme özellikle gerekli.
		b.linear_damp = 0.6
		b.angular_damp = 2.2
		b.contact_monitor = true
		b.max_contacts_reported = 2
		# UZUVLAR BİRBİRİYLE ÇARPIŞMAZ.
		# İlk sürümde maske kendi katmanını da içeriyordu ve altı İÇ İÇE kapsül
		# birbirini itiyordu; çözücü kilitlendi ve ragdoll HİÇ HAREKET ETMEDİ
		# (ölçüldü: ölü gövde 160 karede 0 px düştü). Ragdoll'da uzuvların
		# birbirine çarpmaması standart uygulamadır — eklemler zaten tutar.
		b.collision_layer = 4          # düşman uzvu (mermi bunu tarar)
		b.collision_mask = 1           # yalnız dünya/zemin
		var col := CollisionShape2D.new()
		var cap := CapsuleShape2D.new()
		cap.radius = (s[2] as Vector2).x
		cap.height = (s[2] as Vector2).y * 2.0
		col.shape = cap
		b.add_child(col)
		# DERİNLİK SIRASI: arka kol/bacak gövdenin ALTINDA, ön uzuvlar ÜSTÜNDE,
		# kafa en üstte. Hepsi aynı düzlemde çizilince altı uzuv tek leke gibi
		# okunuyordu (ekran görüntüsüyle doğrulandı). Arka uzuvlar ayrıca
		# koyulaştırılır — 2B karakterde derinliğin standart okuma ipucu budur.
		var back: bool = int(s[0]) == Limb.ARM_L or int(s[0]) == Limb.LEG_L
		b.z_index = (-1 if back else (2 if int(s[0]) == Limb.HEAD else 1))
		var art := LimbArt.new()
		art.limb = int(s[0])
		art.half = s[2] as Vector2
		art.tone = _tone
		art.kind = kind
		art.facing = walk_dir
		art.back = back
		# GÖZ PARILTISI: yalnız kafada. Karanlıkta düşmanı gözlerinden bulmak
		# bu oyunun imzası olmalı — HUD işareti değil, dünyanın kendi bilgisi.
		if int(s[0]) == Limb.HEAD:
			var eye := NightLighting.make_light(
				Color(1.0, 0.35, 0.22) if kind == 1 else Color(0.95, 0.25, 0.30),
				# YARIÇAP: 0.62 (≈80 px) tüm gövdeyi, 0.15 (≈19 px) ise kafanın
				# tamamını (yarıçap 11.5) turuncuya boyuyordu — kurtadam kırmızı
				# maske gibi görünüyordu. 0.055 (≈7 px) yalnız göz çukuru kadar.
				0.0, 0.055)
			eye.position = Vector2(0.0, -4.5)
			eye.name = "EyeGlow"
			b.add_child(eye)
		b.add_child(art)
		b.name = "Limb%d" % int(s[0])
		add_child(b)
		bodies.append(b)
		_target_angles.append(0.0)
	# ── eklemler ─────────────────────────────────────────────────────────────
	_join(Limb.HEAD, Limb.TORSO, Vector2(0.0, -36.0))
	_join(Limb.ARM_L, Limb.TORSO, Vector2(-11.0, -30.0))
	_join(Limb.ARM_R, Limb.TORSO, Vector2(11.0, -30.0))
	_join(Limb.LEG_L, Limb.TORSO, Vector2(-6.0, 2.0))
	_join(Limb.LEG_R, Limb.TORSO, Vector2(6.0, 2.0))

func _join(a: int, b: int, at: Vector2) -> void:
	var j := PinJoint2D.new()
	j.position = at
	# GÖRELİ YOL: `bodies[a].get_path()` düğüm ağaca girmeden çalışmıyor ve
	# `-s` sürücüsünde `add_child` ertelenebiliyor ("Cannot get path of node as it
	# is not in a scene tree"). Eklem de uzuvlarla AYNI ebeveynin çocuğu olduğu
	# için göreli yol her durumda geçerli ve ağaç durumundan bağımsız.
	j.node_a = NodePath("../Limb%d" % a)
	j.node_b = NodePath("../Limb%d" % b)
	# YUMUŞAKLIK: sert eklem ragdoll'u iskelet gibi katı yapar; softness eklemin
	# bir miktar açılmasına izin verir ve darbe hissini taşır.
	# SERTLİK: 0.9 çok gevşekti — eklemler açıldıkça gövde çöküyordu (ölçüldü:
	# dikeylik 13 px, oysa duruş geometrisi 30 px). 0.15 darbe hissini korur ama
	# iskeleti dağıtmaz.
	j.softness = 0.15
	add_child(j)
	joints.append(j)

func _physics_process(delta: float) -> void:
	if bodies.is_empty():
		return
	# TORK KATSAYISI CANLA ÖLÇEKLENİR: sendeleme buradan doğar.
	# Ayrı "sendeleme animasyonu" yazmıyoruz — can düştükçe uzuvlar hedefini
	# tutamıyor ve tökezleme kendiliğinden çıkıyor.
	var vigor: float = 0.0 if not alive else clampf(health / max_health, 0.0, 1.0)
	if vigor <= 0.0:
		return
	# ── YÜRÜYÜŞ FAZI DUVAR SAATİNDEN DEĞİL FİZİK ADIMINDAN ──────────────────
	#
	# Burada `Time.get_ticks_msec()` vardı: oyunun açılışından beri geçen
	# GERÇEK süre. İki ayrı sorun üretiyordu.
	#
	# 1) OYUNDA: bacak salınımı simülasyondan kopuyordu. Fizik sabit adımla
	#    ilerler; oyun takılırsa ya da yavaş telefonda kare düşerse duvar saati
	#    ilerlemeye devam eder ve bacaklar gövdenin gerçekte gittiği yolla
	#    uyuşmayan bir hızda sallanır.
	# 2) TESTTE: aynı kare numarasına farklı sürelerde varıldığı için referans
	#    kare makinenin o anki hızını da saklıyordu. Görsel regresyon bunu
	#    tekrar tekrar 0.0135'lik "regresyon" olarak bildirdi — oysa kodda
	#    hiçbir değişiklik yoktu.
	#
	# `Engine.get_physics_frames()` fizik adımını sayar: deterministik, ve
	# tam olarak simülasyonun ilerlediği kadar ilerler. Tüm ragdoll'lar eskisi
	# gibi aynı fazda kalır (ortak sayaç), yani görünüş kurgusu korunur.
	var t := float(Engine.get_physics_frames()) / float(Engine.physics_ticks_per_second)
	# yürüyüş: bacaklar ters fazda salınır
	# ADIM GENLİĞİ: 0.55 rad (31°) fazla genişti — bacaklar o kadar açılınca gövde
	# ayaklardan yükseklik kaybediyor (ölçüldü: dikeylik 23 px, geometri 30'a izin
	# veriyor). 0.34 rad (19°) sürüklenen bir yaratık için hem doğal hem duruşu korur.
	var swing := sin(t * 5.2) * 0.34
	_target_angles[Limb.TORSO] = 0.0
	_target_angles[Limb.HEAD] = 0.0
	# KOLLAR YÜRÜYÜŞ YÖNÜNE UZANIR: hedef, kolun yerçekimi denge açısına eşit
	# olursa hasarlı kol ile sağlam kol aynı yerde durur ve fark okunmaz.
	# Uzanan siluet ayrıca "üstüne geliyor" okumasını güçlendirir.
	var reach: float = -walk_dir * ARM_REACH
	_target_angles[Limb.ARM_L] = reach - swing * 0.6
	_target_angles[Limb.ARM_R] = reach + swing * 0.6
	# UZUV HASARI YÜRÜYÜŞE YANSIR: hasarlı bacak hedefini tutamaz → topallama
	_target_angles[Limb.LEG_L] = swing * _limb_factor(Limb.LEG_L)
	_target_angles[Limb.LEG_R] = -swing * _limb_factor(Limb.LEG_R)

	# ── BOYUN: TERS SARKAÇ, PD İLE TUTULAMAZ ─────────────────────────────────
	# Boyun pimi kafa merkezinin 14 px ALTINDA. Yerçekimi torku m·g·d = m·13720,
	# PD torku ise KP·m = m·46 — üç yüz kat zayıf. Ekran görüntüsünde kafalar
	# yana devrilmiş çıktı. KP'yi 42000'e çıkarmak sayıyı kurtarır ama sönümleme
	# sabitini de elle uydurmak gerekir ve eklem "yaylı" görünür.
	# GÖVDEDEKİ ÇÖZÜMÜN AYNISI: canlıyken kod sürer, ölünce fizik alır. Üstelik
	# tutuş gücü `vigor` ile ölçeklenir → AĞIR HASARLI DÜŞMANIN KAFASI DÜŞER.
	# Bu bir kusur değil, hasarın görünür olması demek.
	var head: RigidBody2D = bodies[Limb.HEAD]
	var hold: float = clampf(vigor * _limb_factor(Limb.HEAD), 0.0, 1.0)
	if hold > 0.02:
		# `head.rotation = ...` YAZILAMAZ: `RigidBody2D` dondurulmamışken fizik
		# sunucusu dönüşümü her adımda geri yazar, atama sessizce yok sayılır.
		# Ölçümle yakalandı: gözler dikey sıralanmıştı, yani kafa 90° dönüktü.
		# AÇISAL HIZ ise sunucuya geçer — hedefe doğru hız veriyoruz.
		var herr: float = angle_difference(head.rotation, 0.0)
		head.angular_velocity = lerp(head.angular_velocity, herr * 16.0, hold * 0.7)

	# ── KOLLAR: OMUZ DA TERS SARKAÇ, PD İLE TUTULAMAZ ────────────────────────
	# Boyunla birebir aynı sorun; ölçümle yakalandı. Omuz pimi kol merkezinin
	# 12,2 px ÜSTÜNDE: yerçekimi torku m·g·d = 0,7·1400·12,2 ≈ 11 950/rad iken
	# PD torku KP·m = 46·0,7 = 32/rad — 370 KAT zayıf. Yani hedef açı yazılıyordu
	# ama kol onu hiç tutmuyor, ikisi de sarkma dengesinde salınıyordu (ölçüldü:
	# sağlam kolun hedef hatası 0,245 rad, hasarlı kolunki 0,284 rad — arada
	# yalnız %16). "Kolundan vurulan silahını düşürür" vaadi ekranda yoktu.
	# BOYUNDAKİ ÇÖZÜMÜN AYNISI: canlıyken kod açısal hızı sürer, ölünce fizik
	# alır. Tutuş gücü `vigor · uzuv katsayısı` ile ölçeklendiği için VURULAN KOL
	# DÜŞER — hasarın görünür olması tam olarak budur.
	for arm in [Limb.ARM_L, Limb.ARM_R]:
		var ab: RigidBody2D = bodies[arm]
		var ahold: float = clampf(vigor * _limb_factor(arm), 0.0, 1.0)
		if ahold > 0.02:
			var aerr: float = angle_difference(ab.rotation, float(_target_angles[arm]))
			# 14 ve 0,6: boyundaki 16/0,7 çiftinden bir tık yumuşak. Kol omuzdan
			# sallanan bir uzuv; boyun kadar katı tutulursa yürüyüş mekanik görünür.
			ab.angular_velocity = lerp(ab.angular_velocity, aerr * 14.0, ahold * 0.6)

	for i in bodies.size():
		var b: RigidBody2D = bodies[i]
		var err: float = _target_angles[i] - b.rotation
		# ÖLÇEK: `apply_torque` zaten kare boyunca integre edilir. İlk sürümde
		# `* 60.0 * delta * 60.0` yazmıştım — bu delta=1/60'ta 60 KAT büyütme
		# demek. Uzuvlar hedefe yaklaşmak yerine savruluyordu ve ragdoll ayakta
		# duramıyordu (ölçüldü: dikeylik 14 px, geometri 30 px'e izin veriyor).
		var torque: float = (KP * err - KD * b.angular_velocity) * b.mass * vigor \
			* _limb_factor(i)
		b.apply_torque(torque)
	# ── GÖVDE SÜRÜŞÜ (kinematik) ─────────────────────────────────────────────
	# Gövde fizikle değil kodla hareket eder: zemini bulur, üstünde durur, yürür.
	# Böylece "ayakta kalma" bir fizik yarışı olmaktan çıkar ve GARANTİ olur.
	var torso: RigidBody2D = bodies[Limb.TORSO]
	var leg_ok: float = (_limb_factor(Limb.LEG_L) + _limb_factor(Limb.LEG_R)) * 0.5
	# yürüyüş hızı cana ve bacak sağlığına bağlı — topallama buradan
	if _topal_t > 0.0:
		_topal_t = maxf(_topal_t - delta, 0.0)
	if _topal_bekle > 0.0:
		_topal_bekle = maxf(_topal_bekle - delta, 0.0)
	var speed: float = walk_speed * vigor * leg_ok * ofke \
		* (TOPAL_CARPAN if _topal_t > 0.0 else 1.0)
	# TABAN: çarpımların birikip sıfıra inmesini engeller (bkz. ASGARI_HIZ).
	speed = maxf(speed, walk_speed * ASGARI_HIZ * ofke)
	var step := Vector2(walk_dir * speed * delta, 0.0)
	# zemin takibi: gövdenin altına ışın at, bulduğu yüzeyin STAND_HEIGHT üstünde dur
	var space := torso.get_world_2d().direct_space_state
	var from := torso.global_position + step
	var q := PhysicsRayQueryParameters2D.create(from, from + Vector2(0.0, 260.0), 1)
	var hit := space.intersect_ray(q)
	if hit:
		var want_y: float = float(hit["position"].y) - STAND_HEIGHT
		# yumuşak takip: ani sıçrama olmasın, rampalarda süzülsün
		var ny: float = lerpf(torso.global_position.y, want_y, clampf(delta * 9.0, 0.0, 1.0))
		torso.global_position = Vector2(from.x, ny)
	else:
		# zemin yok (uçurum) — düşmeye başla
		torso.global_position = from + Vector2(0.0, 380.0 * delta)
	# gövde dik durur; sendeleme cana bağlı küçük salınımla gösterilir
	torso.rotation = sin(t * 5.0) * (1.0 - vigor) * 0.35

## Uzvun işlev katsayısı: 100 HP → 1.0, 0 HP → 0.15 (tamamen ölü değil, sarkıyor).
func _limb_factor(limb: int) -> float:
	return clampf(float(limb_hp.get(limb, 100.0)) / 100.0, 0.15, 1.0)

## Bir uzva isabet.
func hit(limb: int, damage: float, impulse: Vector2) -> void:
	if not alive:
		# ÖLÜ RAGDOLL DA TEPKİ VERİR — vurduğun ceset savrulur. Referansta bu var
		# ve oyunun "mayhem" hissinin yarısı buradan gelir.
		if limb < bodies.size():
			(bodies[limb] as RigidBody2D).apply_central_impulse(impulse * 0.6)
		return
	var mult: float = float(LIMB_DAMAGE.get(limb, 1.0))
	health -= damage * mult
	if (limb == Limb.LEG_L or limb == Limb.LEG_R) and _topal_bekle <= 0.0:
		# ANLIK: `limb_hp` aşınmasını beklemez. Bacağın sattığı şey hasar
		# değil ZAMAN; zamanı peşin vermezse hiç veremez (bkz. TOPAL_SURE).
		# TAZELENMEZ: bekleme sıfırlanmadan ikinci isabet etki etmez, yoksa
		# sürekli ateş düşmanı kalıcı olarak yavaşlatır ve oyun durur.
		_topal_t = TOPAL_SURE
		_topal_bekle = TOPAL_SURE + TOPAL_BEKLEME
	var prev: float = float(limb_hp.get(limb, 100.0))
	limb_hp[limb] = maxf(prev - damage * 1.6, 0.0)
	# UZUV BU VURUŞLA ÇÖKTÜ: sınırı GEÇTİĞİ AN bildir, her vuruşta değil.
	# Aksi hâlde sıfırdaki uzva her ek isabet aynı sesi tekrar tetiklerdi.
	if prev > 0.0 and float(limb_hp[limb]) <= 0.0:
		limb_broken.emit(limb)
	if limb < bodies.size():
		(bodies[limb] as RigidBody2D).apply_central_impulse(impulse)
		# HASAR GÖRÜNÜR OLMALI: `LimbArt.damage` yara izlerini çiziyor ama
		# kimse ona yazmıyordu — alan tanımlıydı, hep 0 kalıyordu. Vuruş
		# yaranın yerini göstermezse oyuncu nereye isabet ettiğini bilemez.
		var la := (bodies[limb] as Node).get_node_or_null("LimbArt")
		if la == null:
			for ch in (bodies[limb] as Node).get_children():
				if ch is LimbArt:
					la = ch
					break
		if la:
			(la as LimbArt).damage = 1.0 - float(limb_hp[limb]) / 100.0
			(la as LimbArt).queue_redraw()
			# ── VURUŞ PARLAMASI ────────────────────────────────────────────
			# Ölçüldü (`tools/qa/his.py`): düşmanın vuruş tepkisi TEK kanaldı.
			# Yara izi kalıcı bir iz bırakıyor ama VURUŞ ANINI göstermiyor —
			# oyuncu "değdi mi?" sorusuna ancak can çubuğuna bakarak cevap
			# verebiliyordu. Kısa beyaz parlama o soruyu anında kapatır.
			#
			# Süre 90 ms: fark edilecek kadar uzun, hızlı ateşte yanıp sönen
			# bir stroboskopa dönmeyecek kadar kısa.
			var art := la as CanvasItem
			art.modulate = Color(2.4, 2.2, 2.0)
			var tw := art.create_tween()
			tw.tween_property(art, "modulate", Color.WHITE, Hareket.sure("toparlanma")) \
				.set_trans(Hareket.gecis("toparlanma")).set_ease(Hareket.yumusama("toparlanma"))
	# ── ACI SESİ ────────────────────────────────────────────────────────────
	# Düşman vurulduğunda ses ÇIKARMIYORDU; yalnız ölürken çıkarıyordu. Aradaki
	# fark oyuncunun en çok ihtiyaç duyduğu bilgidir: "isabet etti ama ölmedi".
	# Ses düşmandan gelir, oyuncudan değil — yön bilgisi de taşır.
	aci_verdi.emit(torso_position(), mult)
	if health <= 0.0:
		die(impulse)

func die(impulse := Vector2.ZERO) -> void:
	if not alive:
		return
	alive = false
	# TORK KESİLİR — başka hiçbir şey yapmaya gerek yok, fizik gerisini halleder.
	# ÖLÜM TEK SATIR: gövde donu kalkar, artık her şey fizik.
	for b in bodies:
		var rb := b as RigidBody2D
		rb.freeze = false
		rb.angular_damp = 0.8
		rb.apply_central_impulse(impulse * 0.35)
	# EKLEMLER GEVŞER: ölü gövde "cansız" görünmeli. Sert eklemlerle ceset
	# manken gibi dik kalıyordu (ölçüldü: ölü dikeylik 17 px, yaşayanın %74'ü).
	for j in joints:
		(j as PinJoint2D).softness = 1.6
	died.emit()

## Hangi uzva isabet etti? (mermi çarpma gövdesinden uzva çevirme)
func limb_of(body: Node) -> int:
	for i in bodies.size():
		if bodies[i] == body:
			return i
	return Limb.TORSO

## ═══════════════════════════════════════════════════════════════════════════
## DÜŞMANIN GERÇEK YERİ BU — `global_position` DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
##
## Bu düğümün kendi dönüşümü doğuştaki yerinde DONUKTUR ve bir daha hiç
## değişmez. Yürüyüş `_physics_process` içinde GÖVDEYİ (`bodies[TORSO]`)
## öteler; uzuvlar da ona bağlı olduğu için düşman ekranda yürür. Yani
## `düğüm.global_position` düşmanın DOĞDUĞU yeri söyler, BULUNDUĞU yeri değil.
##
## 2026-08-31'de cihazda oynanınca çıktı: `main.gd` on ayrı yerde düğümün
## konumunu okuyordu ve bunların dördü OYNANIŞI belirliyordu —
##   · temas hasarı → düşman içinden geçiyor, oyuncu hiç hasar almıyor
##   · otomatik ateş → nişan düşmana değil DOĞUŞ NOKTASINA kilitleniyor
##   · savurma yeteneği → kuşatmayı hiç saymıyor
##   · ağır darbe geri itmesi → görünmeyen düğümü itiyor, düşman kıpırdamıyor
## Sonuç: 1. dalgadaki dört vampir oyuncunun yanından geçip gitti, kimse
## ölmedi, kimse vurulmadı ve oyun sonsuza kadar 1. dalgada kilitlendi.
## Başsız ölçümde 9.9 s sonra düğümler 700/790/880/970 px'te dururken gövdeler
## 315/219/495/399 px'teydi — fark ölçülebilir ve büyüktü.
##
## GEREKÇE (neden düğüm senkronlanmıyor): uzuvlar bu düğümün ÇOCUĞU olan
## `RigidBody2D`'ler. Ebeveyn dönüşümünü oynatmak fizik gövdelerini de taşır,
## yani senkron bir çift sayım üretir. Doğru arayüz budur: konumu SORAN
## herkes buradan sorar.
func torso_position() -> Vector2:
	return (bodies[Limb.TORSO] as RigidBody2D).global_position if not bodies.is_empty() \
		else global_position


## GERİ İTME — "ağır darbe" yeteneği düşmanı geriye savurur.
##
## Eskiden `rag.global_position += d * geri` yazıyordu: donuk düğümü itiyordu,
## yani hiçbir şey olmuyordu. İtme TÜM uzuvlara birden uygulanır; yalnız
## gövdeyi itmek iskeleti gererdi.
func geri_it(oteleme: Vector2) -> void:
	for b in bodies:
		(b as RigidBody2D).global_position += oteleme

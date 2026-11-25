extends SceneTree
## PERFORMANS ÖLÇÜM KOŞUMU — çizim çağrısı ve CPU kare süresi.
##
## ═══════════════════════════════════════════════════════════════════════════
## BU DOSYA DÖRT TUZAĞIN ÜSTÜNE KURULDU. HEPSİ GERÇEKTEN YAŞANDI.
## ═══════════════════════════════════════════════════════════════════════════
##
## 1) MENÜ TUZAĞI — en sinsisi.
##    Oyunlar menüde ağacı DURAKLATIYOR; duraklatılmış ağaçta hiçbir şey
##    simüle edilmez. Ölçüm menüde takılırsa 6.9 ms gibi harika bir sayı
##    çıkar ve bu "oyun çok hızlı" değil "oyun hiç çalışmıyor" demektir.
##    Bir ölçüm turunun çoğu koşusu buna takıldı, sonuçlar 10 kat oynadı ve
##    ben oynamayı gerçek sanıp bibo-bash'te olmayan bir çöküş "buldum".
##    ÇÖZÜM: aşağıdaki GEÇERLİLİK DENETİMİ. Ağaç duraklıysa ya da sahnede
##    varlık yoksa ölçüm GEÇERSİZ ilan edilir, sayı basılmaz.
##
## 2) TOHUM TUZAĞI.
##    Dünya `_ready()` içinde rastgele üretiliyor. Tohum sahne kurulduktan
##    SONRA atanırsa geç kalınır: her koşu farklı şehir üretir ve farklı
##    sahneler karşılaştırılır. "Gölgeyi kapatınca yavaşladı" gibi imkânsız
##    sonuçlar buradan çıktı. Tohum `_initialize` içinde, instantiate'ten
##    ÖNCE atanmalı.
##
## 3) PENCERE TUZAĞI — macOS'a özgü.
##    Arka planda kalan pencerenin çizimi işletim sistemi tarafından kısılıyor.
##    AYNI yapılandırma bir koşuda 29,5 bir koşuda 7,5 FPS verdi. Pencereli
##    FPS bu makinede ÖLÇÜLEMEZ. Bu yüzden asıl ölçüt FPS değil ÇİZİM
##    ÇAĞRISI: o sayı deterministik, koşudan koşuya ±%1 oynuyor.
##
## 4) PROFİL TUZAĞI.
##    Masaüstünde gölge menzili 130 m, telefonda 55 m. Masaüstü sayısına
##    bakıp telefon için karar verilemez: ölçüldü ki aynı sahne masaüstünde
##    6150, telefonda 2217 çağrı üretiyor. Telefon hedefse `QA_MOBILE=1`.

var _f := 0
var _t := 0.0
var _n := 0
var _gecerli := false

var _sabit_konum := Vector3.ZERO
var _sabit_var := false


## ── MERKEZ NOKTASI TESTİ BÜYÜK MESH'LERİ KAÇIRIYOR ────────────────────
##
## İlk sürüm AABB'nin MERKEZİNİ kadrajda arıyordu. Zemin, pist, bina gibi
## büyük nesnelerin merkezi çoğu zaman kadraj DIŞINDA kalır ama nesne
## ekranın yarısını kaplar. Tutarsızlık ölçümle yakalandı: bibo-tumble'da
## envanter 95 yüzey saydı, oysa tüm 3B gizlenince 285 çizim düşüyordu.
## Sekiz köşeden biri bile kadrajdaysa nesne çizilir.
func _kadrajda(kam: Camera3D, mi: MeshInstance3D) -> bool:
	if kam == null:
		return true
	var ab := mi.get_aabb()
	var t := mi.global_transform
	for i in 8:
		var k := ab.position + Vector3(
			ab.size.x * float(i & 1),
			ab.size.y * float((i >> 1) & 1),
			ab.size.z * float((i >> 2) & 1))
		if kam.is_position_in_frustum(t * k):
			return true
	return kam.is_position_in_frustum(t * (ab.position + ab.size * 0.5))


var _bekle_sonra_yaz := false
var _kabuk: Node = null


## Menü görünür mü? `GameShell.qa_play()` `hide_menu()` çağırır.
func _menude_mi() -> bool:
	if _kabuk == null or not is_instance_valid(_kabuk):
		return false
	var mn = _kabuk.get("_menu")
	if mn is Control:
		return (mn as Control).is_visible_in_tree()
	return false


func _initialize() -> void:
	# Tohum sahne kurulmadan ÖNCE (bkz. tuzak 2).
	seed(12345)
	root.add_child(load(ProjectSettings.get_setting("application/run/main_scene")).instantiate())


func _process(d: float) -> bool:
	_f += 1
	if _f == 10:
		var bulundu := false
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				_kabuk = n
				# QA_NO_PLAY: nöbetçinin karşı sınaması.
				if OS.get_environment("QA_NO_PLAY") == "":
					n.call("qa_play")
				bulundu = true
				break
		# Kanca YOKLUĞU geçersizlik değildir: night-hunt gibi menüsüz oyunlar
		# doğrudan oynanışta başlıyor. Asıl denetim aşağıda, 149. karede.
		if not bulundu:
			print("[PERF] not: qa_play kancasi yok — oyun menüsüz varsayildi")
	if _f == 12:
		# ── OYUNCU DOĞDUĞU YERE SABİTLENİR, DÜNYA MERKEZİNE DEĞİL ───────────
		#
		# Gerekçe doğruydu: kameranın gördüğü geometri değişirse çizim çağrısı
		# da değişir ve karşılaştırma anlamını yitirir. AMA sabitlenen nokta
		# `Vector3(0, 2, 0)` idi — dünya merkezi, yani oyuncunun hiç
		# bulunmadığı bir yer.
		#
		# ÖLÇÜLDÜ (bibo-bash, 2026-10-01, aynı koşuda iki nokta):
		#   doğum yeri (-28,0 · 1,7 · -19,0) : 461 çağrı · 278.134 üçgen
		#   dünya merkezi (0 · 2 · 0)        : **740 çağrı · 411.583 üçgen**
		#
		# Yani bütçe kapısı, oyuncunun 34 m uzağındaki yoğun şehir merkezine
		# ışınlanmış bir kamerayı ölçüyordu. Üçgen bütçesi (300 bin) gerçekte
		# GEÇİLİYOR (278 bin), kayıtlarda ise aşılmış görünüyordu.
		#
		# Bütçe, oyuncunun GÖRDÜĞÜNÜ ölçmek zorundadır. Doğum noktası hem
		# temsilidir hem belirlenimcidir (tohum sabit, yerleşim veriden), yani
		# karşılaştırılabilirlik kaybolmaz — kazanılan şey geçerliliktir.
		var pl := get_first_node_in_group_safe("player")
		if pl is Node3D:
			_sabit_konum = (pl as Node3D).global_position
			_sabit_var = true
	# Koşucu oyunlarda oyuncu ilerler; ölçüm penceresi boyunca doğum
	# noktasında TUTULUR, yoksa kadraj kayar ve sayı koşudan koşuya değişir.
	if _sabit_var:
		var pl2 := get_first_node_in_group_safe("player")
		if pl2 is Node3D:
			(pl2 as Node3D).global_position = _sabit_konum
	## ── AYRIŞTIRMA DENEYLERİ (QA_EXP) ────────────────────────────────────
	##
	## Çizim çağrısı bütçesi beş oyunda da aşılıyor ama HANGİ AİLE ürettiği
	## ölçülmeden yapılacak her optimizasyon kumardır (depo dersi: altı
	## "bariz" hipotez sırayla çürümüştü). Bu kanca aileleri tek tek
	## söndürüp farkı ölçmeyi sağlar:
	##   golge   — tüm gölgeler kapalı (GL Compatibility'de ayrı geçiş)
	##   isik    — yönlü olmayan tüm ışıklar silinir (nesne başına ek geçiş)
	##   ui      — tüm CanvasLayer gizli (arayüz çizimleri)
	##   uc_boyut— tüm VisualInstance3D gizli (kalan sayı arayüz tabanıdır)
	if _f == 100:
		var exp := OS.get_environment("QA_EXP")
		if exp != "":
			for n in root.find_children("*", "Node", true, false):
				match exp:
					"golge":
						if n is GeometryInstance3D:
							(n as GeometryInstance3D).cast_shadow = \
								GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						elif n is Light3D:
							(n as Light3D).shadow_enabled = false
					"isik":
						if n is Light3D and not (n is DirectionalLight3D):
							(n as Light3D).visible = false
					"ui":
						if n is CanvasLayer:
							(n as CanvasLayer).visible = false
					"uc_boyut":
						if n is VisualInstance3D:
							(n as VisualInstance3D).visible = false
			if exp == "birlestir":
				# ── BİRLEŞTİRMEYİ YERİNDE SINA ───────────────────────────
				# Oyuna bağlamadan ÖNCE kazancı ve bedelini ölç. Üç sayı
				# birlikte okunur: çizim DÜŞMELİ, üçgen DEĞİŞMEMELİ
				# (geometri kaybolmadı), çarpışma DEĞİŞMEMELİ (duvarlar
				# durduruyor). Yalnız çizime bakmak, geometriyi silmekle
				# aynı raporu verirdi.
				var yol := "res://addons/umuty_engine/scripts/mesh_birlestir.gd"
				if not ResourceLoader.exists(yol):
					print("[BIRLESTIR] arac yok: ", yol)
				else:
					var once_c := int(Performance.get_monitor(
						Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
					var once_u := int(Performance.get_monitor(
						Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
					var once_s := root.find_children(
						"*", "CollisionShape3D", true, false).size()
					var MB = load(yol)
					var hedefler: Array[Node3D] = []
					var kk := OS.get_environment("QA_BIRLESTIR_KOK")
					if kk != "":
						for n5 in root.find_children(kk, "Node3D", true, false):
							hedefler.append(n5 as Node3D)
					if hedefler.is_empty():
						for c5 in root.get_children():
							if c5 is Node3D:
								hedefler.append(c5 as Node3D)
					var top := {"birlesen": 0, "cizim": 0}
					for h in hedefler:
						var pz := OS.get_environment("QA_PARCA")
						var r5: Dictionary = MB.birlestir(
							h, float(pz) if pz != "" else 16.0)
						top["birlesen"] += int(r5["birlesen"])
						top["cizim"] += int(r5["cizim"])
					print("[BIRLESTIR] kok=%d birlesen_yuzey=%d yeni_mesh=%d"
						% [hedefler.size(), top["birlesen"], top["cizim"]])
					print("[BIRLESTIR] eleme=", MB.ELEME)
					print("[BIRLESTIR] ONCE cizim=%d ucgen=%d carpisma=%d"
						% [once_c, once_u, once_s])
					_bekle_sonra_yaz = true
			if exp == "envanter":
				# ÇİZİMLER KAÇ FARKLI (mesh, malzeme) ÇİFTİNDEN GELİYOR?
				# Tekrar yüksekse MultiMesh/örnekleme büyük kazanç verir;
				# düşükse o yol kapalıdır ve başka kaldıraç aranmalı.
				# Bu sayı olmadan "MultiMesh'e geçelim" bir tahmindir.
				var cift := {}
				var gorunur := 0
				var yuzey := 0
				# KADRAJ DIŞI MESH ÇİZİLMEZ. `is_visible_in_tree()` yalnız
				# ağaçtaki görünürlüğü söyler; budanmış nesneler de true
				# döner. İlk ölçümde 6331 "görünür" mesh saydım ama gerçek
				# çizim 871'di — yani envanter çizilmeyen şeyi sayıyordu
				# ve hangi kaldıracın işe yarayacağı hakkında yanlış bilgi
				# verirdi. Kamera kadrajı şart.
				var kam := root.get_viewport().get_camera_3d()
				for n in root.find_children("*", "MeshInstance3D", true, false):
					var mi := n as MeshInstance3D
					if mi.mesh == null or not mi.is_visible_in_tree():
						continue
					if not _kadrajda(kam, mi):
						continue
					gorunur += 1
					var ns: int = maxi(1, mi.mesh.get_surface_count())
					yuzey += ns
					for y in ns:
						var mat = mi.get_active_material(y)
						var anahtar := "%s|%s" % [
							mi.mesh.resource_path if mi.mesh.resource_path != "" \
								else str(mi.mesh.get_rid()),
							(mat.get_rid() if mat != null else 0)]
						cift[anahtar] = int(cift.get(anahtar, 0)) + 1
				# ── AYNI GÖRÜNEN AMA AYRI KAYNAK OLAN MALZEMELER ─────────
				# Depo değer bandı ve yüzey kiti için her yüzeyde
				# `mat.duplicate()` yapıyor. İki kasa birebir aynı işlemden
				# geçse bile AYRI malzeme kaynağı oluyor ve motor onları
				# toplu çizemiyor. Bu sayı, bir malzeme ÖNBELLEĞİNİN ne
				# kadar kazandıracağını söyler — önbelleği yazmadan önce.
				var imza := {}
				for n2 in root.find_children("*", "MeshInstance3D", true, false):
					var mi2 := n2 as MeshInstance3D
					if mi2.mesh == null or not mi2.is_visible_in_tree():
						continue
					if not _kadrajda(kam, mi2):
						continue
					for y2 in maxi(1, mi2.mesh.get_surface_count()):
						var m2 = mi2.get_active_material(y2)
						if not (m2 is StandardMaterial3D):
							continue
						var sm := m2 as StandardMaterial3D
						var k2 := "%s|%.3f|%.3f|%s|%s|%d" % [
							sm.albedo_color, sm.roughness, sm.metallic,
							sm.albedo_texture.resource_path if sm.albedo_texture else "-",
							sm.emission if sm.emission_enabled else Color(0,0,0,0),
							int(sm.shading_mode)]
						imza[k2] = int(imza.get(k2, 0)) + 1
				var fazla := 0
				for k3 in imza:
					fazla += int(imza[k3]) - 1
				print("[ENVANTER2] farkli_malzeme_imzasi=%d  ayni_imzadan_fazla_kaynak=%d"
					% [imza.size(), fazla])

				# ── ÖNBELLEK SONRASI ÖRNEKLEME TABANI ────────────────────
				# Malzeme paylaşımı TEK BAŞINA çizim çağrısını düşürmez
				# (Godot 4'te iki MeshInstance3D iki çizimdir). Kazanç
				# ancak MultiMesh ile gelir ve MultiMesh aynı (mesh,
				# malzeme) çiftini ister. Bu sayı, önbellekten SONRA
				# örneklemenin indirebileceği TABANI verir — yolun değip
				# değmeyeceğini yazmadan önce söyler.
				var cift2 := {}
				for n3 in root.find_children("*", "MeshInstance3D", true, false):
					var mi3 := n3 as MeshInstance3D
					if mi3.mesh == null or not mi3.is_visible_in_tree():
						continue
					if not _kadrajda(kam, mi3):
						continue
					for y3 in maxi(1, mi3.mesh.get_surface_count()):
						var m3 = mi3.get_active_material(y3)
						var mi_yol: String = mi3.mesh.resource_path if \
							mi3.mesh.resource_path != "" else str(mi3.mesh.get_rid())
						var ms := "-"
						if m3 is StandardMaterial3D:
							var s3 := m3 as StandardMaterial3D
							ms = "%s|%.3f|%.3f|%s|%d" % [s3.albedo_color,
								s3.roughness, s3.metallic,
								s3.albedo_texture.resource_path if s3.albedo_texture else "-",
								int(s3.shading_mode)]
						cift2["%s##%s" % [mi_yol, ms]] = true
				print("[ENVANTER3] onbellek_sonrasi_farkli_cift=%d (ornekleme tabani)"
					% cift2.size())

				# ── NE KADARI MULTIMESH'E ALINABİLİR? ────────────────────
				# Kırılabilir prop ve NPC tek tek yaşamak zorunda (fizik,
				# yok olma, hedefleme). MultiMesh yalnız STATİK süse
				# uygulanabilir. Bu ayrım yapılmadan "195 çizim kazanırız"
				# demek, ulaşılamayan bir sayıyı vaat etmek olurdu.
				var st_cift := {}
				var st_yuzey := 0
				for n4 in root.find_children("*", "MeshInstance3D", true, false):
					var mi4 := n4 as MeshInstance3D
					if mi4.mesh == null or not mi4.is_visible_in_tree():
						continue
					if not _kadrajda(kam, mi4):
						continue
					# canlı/kırılabilir bir gövdenin altında mı?
					var canli := false
					var ata: Node = mi4.get_parent()
					while ata != null:
						if ata is RigidBody3D or ata is CharacterBody3D \
								or ata is AnimatableBody3D:
							canli = true
							break
						ata = ata.get_parent()
					if canli:
						continue
					# TAHMİN, UYGULAMANIN SÜZGEÇLERİNİ BİREBİR UYGULAMALI.
					# İlk sürüm derili mesh'leri ve shader malzemelerini de
					# "birleşebilir" saydı ve bibo-market için 210 çizim
					# kazancı vaat etti; gerçek 48 çıktı. Bir tahmin aracı,
					# uygulamadan DAHA GEVŞEK süzerse vaat ettiği sayı
					# ulaşılamaz olur ve plan onun üstüne kurulur.
					if mi4.skin != null:
						continue                  # derili mesh birleşmez
					for y4 in maxi(1, mi4.mesh.get_surface_count()):
						var m4 = mi4.get_active_material(y4)
						if not (m4 is StandardMaterial3D):
							continue              # imzalanamaz, birleşemez
						var yol4: String = mi4.mesh.resource_path if \
							mi4.mesh.resource_path != "" else str(mi4.mesh.get_rid())
						var s4 := m4 as StandardMaterial3D
						var ms4 := "%s|%.3f|%.3f|%s|%d" % [s4.albedo_color,
							s4.roughness, s4.metallic,
							s4.albedo_texture.resource_path if s4.albedo_texture else "-",
							int(s4.shading_mode)]
						st_cift["%s##%s" % [yol4, ms4]] = true
						st_yuzey += 1
				print("[ENVANTER4] statik_yuzey=%d statik_farkli_cift=%d kazanc=%d"
					% [st_yuzey, st_cift.size(), st_yuzey - st_cift.size()])
				# BİRLEŞTİRME TABANI: örnekleme aynı mesh'i ister, BİRLEŞTİRME
				# istemez — aynı malzemeyi paylaşan FARKLI mesh'ler tek
				# ArrayMesh'te toplanabilir. Benzersiz geometride çalışan tek
				# kaldıraç budur, tabanı da malzeme sayısıdır.
				var st_mal := {}
				for k5 in st_cift:
					st_mal[String(k5).split("##")[1]] = true
				print("[ENVANTER5] statik_farkli_MALZEME=%d (birlestirme tabani, kazanc=%d)"
					% [st_mal.size(), st_yuzey - st_mal.size()])

				var tekrarli := 0
				var tekrarli_cizim := 0
				for k in cift:
					if int(cift[k]) > 1:
						tekrarli += 1
						tekrarli_cizim += int(cift[k])
				print("[ENVANTER] gorunur_mesh=%d yuzey=%d farkli_cift=%d "
					% [gorunur, yuzey, cift.size()]
					+ "tekrarlanan_cift=%d bu_ciftlerin_cizimi=%d"
					% [tekrarli, tekrarli_cizim])
	# 150. kareye kadar ısınma sayılmaz: sahne kurulumu ve gölge önbelleği.
	if _f == 149:
		# ── `paused` NÖBETÇİSİ İKİ OYUNDA ÖLÜ KOD ────────────────────────
		#
		# BULUNDU (2026-10-11, araç körlük taraması — DOĞRULANDI): bu
		# sondanın TEK menü nöbetçisi `get_tree().paused` idi. Ama
		# `pause_on_menu: true` depoda YALNIZ bibo-bash ve bibo-market'te;
		# bibo-dash ve bibo-tumble menüde ağacı HİÇ duraklatmıyor,
		# night-hunt'ta `qa_play` bile yok. O oyunlarda nöbetçi yapısal
		# olarak ölü: menüde otururken 3B dünya perdenin arkasında
		# çizilmeye devam ediyor, çizim çağrısı 8'in çok üstünde oluyor ve
		# araç MENÜDEN alınmış bir bütçe tablosu basıyordu.
		#
		# Bu, bu oturumdaki çizim çağrısı araştırmasının (KALAN_ISLER
		# 0z-jj) dayandığı sayıları doğrudan etkiliyordu.
		if _menude_mi():
			print("[PERF] GECERSIZ: menude kalindi — oynanis baslamadi")
			quit()
			return true
		if root.get_tree().paused:
			print("[PERF] GECERSIZ: agac duraklatilmis — menude takilmis (bkz. tuzak 1)")
			quit()
			return true
		# GRUP ADINA DA MESH TİPİNE DE GÜVENİLMEZ: night-hunt hiç grup
		# kullanmıyor VE `Node2D` tabanlı (hiç `MeshInstance3D` yok);
		# bibo-market yalnız "world" grubunu kullanıyor. Hem 2B hem 3B'de
		# geçerli tek ölçüt ÇİZİM ÇAĞRISININ KENDİSİ: sahne kurulup çiziliyorsa
		# bu sayı sıfırdan büyüktür, kurulmadıysa değildir.
		if OS.get_environment("QA_EXP") == "birlestir" or \
				OS.get_environment("QA_DAVRANIS") != "":
			# ── SAYI DEĞİL DAVRANIŞ ──────────────────────────────────────
			# Çizim çağrısının düşmesi iyileştirme KANITI DEĞİLDİR: dünya
			# kurulmayı bıraktığında da düşer. Bu depoda bir kez yaşandı
			# (kalabalık dondu, kare 27,5 → 7,7 ms "iyileşti"). Oyuncunun
			# ilerlemesi ve segment sayısı, dünyanın hâlâ yaşadığını
			# söyleyen bağımsız iki sayıdır.
			var pl3 := get_first_node_in_group_safe("player")
			var pz3 := (pl3 as Node3D).global_position.z if pl3 is Node3D else NAN
			var seg := -1
			for n6 in root.find_children("*", "Node", true, false):
				var sv = n6.get("_segments")
				if sv is Array:
					seg = (sv as Array).size()
					break
			print("[DAVRANIS] oyuncu_z=%.2f segment=%d mesh=%d" % [pz3, seg,
				root.find_children("*", "MeshInstance3D", true, false).size()])
		if _bekle_sonra_yaz:
			print("[BIRLESTIR] SONRA cizim=%d ucgen=%d carpisma=%d"
				% [int(Performance.get_monitor(
						Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
					int(Performance.get_monitor(
						Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
					root.find_children("*", "CollisionShape3D", true, false).size()])
		var cagri := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		if cagri < 8:
			print("[PERF] GECERSIZ: cizim cagrisi %d — sahne kurulmamis" % cagri)
			quit()
			return true
		_gecerli = true
	if _f > 150:
		_t += d
		_n += 1
	if _f == 450:
		if _gecerli and _n > 0:
			print("[PERF] cizim=%d ucgen=%d cpu_ms=%.1f fps=%.1f" % [
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
				(_t / _n) * 1000.0, _n / _t])
		quit()
		return true
	return false


func get_first_node_in_group_safe(g: String) -> Node:
	var arr := root.get_tree().get_nodes_in_group(g)
	return arr[0] if not arr.is_empty() else null

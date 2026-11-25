extends RefCounted
class_name LodUtil
## Mobile draw-call discipline: everything gets a visibility range so the GPU
## only draws what's near. A 480m city must never be fully drawn on a phone.

## KESME MESAFESİ NESNENİN BOYUYLA ORANTILIDIR — `end_dist` artık TAVAN.
##
## ÖLÇÜLEN SORUN (bibo-bash, telefon profili): motor 460 çağrı, bunun
## 299'u KADRAJDAKİ yüzey. Yani toplu çizim kusursuz olsa bile ≤200 bütçesi
## tutmaz; sorun birleştirme değil, KADRAJDA FAZLA NESNE OLMASI. Kadrajdaki
## 299 yüzeyin yaklaşık yarısı sokak süslemesiydi: 34 karton kutu, 19 şezlong,
## 10 saksı, 6 sandalye. Hepsi düz 80-90 m'de kesiliyordu — yarım metrelik
## bir kutu, on metrelik bir binayla aynı mesafeye kadar çiziliyordu.
##
## NEDEN BOY ORANTILI: nesnenin ekranda kapladığı piksel boy/mesafe ile
## orantılı. 70° dikey görüş açısı ve 1080 piksel yükseklikte bir piksel
## ≈0,00113 radyan; S metrelik nesne D metrede ≈885·S/D piksel kaplar.
## Yani sabit bir piksel eşiği, sabit bir "boy katsayısı" demek:
## D = 885·S/piksel. BOY_KATSAYI 34 ≈ 26 piksel eşiği — bir telefonda
## nesnenin ne olduğunun anlaşılamadığı boy.
##
## GÖRSEL BEDELİ NEDEN DÜŞÜK: tavan korunur, yani BÜYÜK nesne (bina, ağaç,
## yol parçası, zemin) tam eskisi gibi 80-90 m'de kesilir — siluet ve şehir
## hissi değişmez. Kaybolan yalnız, zaten tanınamayacak kadar küçülmüş
## süsleme. `ASGARI_MESAFE` ise hiçbir şeyin oyuncunun burnunun dibinde
## kaybolmamasını garanti eder.
##
## Bu, `no_shadow_small`'daki ilkenin aynısıdır: ölçüt NESNENİN BOYU, ismi
## değil — yeni eklenen her varlık kendiliğinden doğru davranır.
## ── KATSAYI 25 → 110 (2026-10-04): DAYANDIĞI VARSAYIM ÇÜRÜDÜ ─────────────
##
## 25, "%28 daha az çizim çağrısına karşılık %1,69 değişen piksel" takasıyla
## seçilmişti. Takasın PAYDASI ölçülmüştü, PAYI ölçülmemişti: çizim
## çağrısının kare süresine ne kadar mal olduğu varsayılmıştı.
##
## 2026-10-04'te ölçüldü ve varsayım yanlış çıktı. bibo-bash, telefon
## profili, oynanış:
##     katsayı   çizim   kare süresi
##        25      339      8,30 ms
##        45      425      8,42 ms
##        70      455      8,67 ms
##       110      464      8,54 ms
##     kesme yok  465      8,49 ms
## Yani 126 çizim çağrısının TAMAMI 0,19 ms ediyor (%2). Aynı gün bibo-dash
## ve bibo-tumble'da da doğrulandı: bu motorda darboğaz çizim çağrısı değil
## (bkz. `docs/KALAN_ISLER.md` 0z-s).
##
## GÖRSEL BEDEL İSE SANILANDAN BÜYÜKTÜ. "%1,69 değişen piksel" küçük
## görünüyor ama GÖZLE BAKILINCA bibo-bash'in meydanı boşalmıştı: balonların
## ve kutuların çoğu yoktu. Küçük nesne az piksel kaplar ama CANLILIK
## pikselle değil SAYIYLA okunur — yüzde ölçütü bu farkı göremiyor.
##
## 110 seçildi: `D = 885·S/piksel` formülüne göre kaybolma boyu ≈ 8 piksel,
## yani nesnenin ne olduğunun gerçekten anlaşılamadığı boy. (25 ≈ 35 px'ti —
## hâlâ apaçık görünen bir nesne.) Bedeli bash'te +0,24 ms, dash'te +0,03 ms;
## karşılığında kesmesiz kareyle görsel fark RMSE 0,0015, yani sıfır.
##
## DERS: bir takasın iki tarafı da ölçülmeden karar verilmez. Burada sayısal
## taraf ölçülmüş, maliyet tarafı varsayılmıştı — ve yanlıştı.
##
## ÖLÇÜMÜN SINIRI — DÜRÜSTÇE: bu rakamlar SABİT bir kareden alındı. Agresif
## kesmenin asıl bedeli hareket hâlindeki POP'tur ve durağan kare onu
## ölçemez. Bu yüzden pop, ölçülen bir şey olarak değil, SÖNÜMLEME PAYI
## büyütülerek karşılanıyor (aşağı bakınız).
const BOY_KATSAYI := 110.0
const ASGARI_MESAFE := 14.0

## SÖNÜMLEME PAYI — küçük nesnede büyük, tavana dayananlarda eski hâli.
##
## Pay, nesnenin kaybolmadan önce kaç metre boyunca saydamlaşacağını söyler.
## Eski %10, 14 m'de kesilen bir süsleme için 1,4 m demekti: koşan oyuncu
## bunu yarım saniyede geçer, yani sönümleme görülmez ve nesne POP yapar.
## %35, aynı nesneye 4,9 m'lik bir geçiş verir.
##
## PAYIN MALİYETİ VAR VE İLK VARSAYIMIM YANLIŞTI — ÖLÇÜLDÜ:
## "Godot geriye doğru sönümler, en uzak mesafe değişmez" diye yazmıştım.
## Değil: nesne `visibility_range_end + margin` mesafesine KADAR çiziliyor,
## sönümleme o aralıkta oluyor. Payı %10'dan %35'e çıkarmak bibo-bash'te
## çizimi 331'den 392'ye ÇIKARDI — kazancın %37'si pay yüzünden yandı.
##
## Bu yüzden eşik, payın İÇİNE alınarak yazılır: nesne `katsayı × boy`
## mesafesinde TAMAMEN kaybolsun isteniyorsa `visibility_range_end`
## oraya değil, `katsayı × boy / (1 + pay)` noktasına konur. Böylece
## sönümleme 18,5×boy'da başlar, 25×boy'da biter — ölçülen kesme mesafesi
## korunur, geçiş uzar, çizim kazancı yerinde kalır.
const SONUM_PAYI := 0.35

## Stilize yüzey gölgelendiricisinin yolu (bkz. `_isik_sacan`).
const STILIZE_SHADER := "res://addons/umuty_engine/shaders/stylized_surface.gdshader"

## Recursively set distance culling on every mesh under `node`.
##
## `_olcek` ÖZYİNELEMEDE BİRİKTİRİLİR: ağın AABB'si kendi yerel uzayındadır,
## ekrandaki boyu ise ATALARININ ölçeğinden de etkilenir. main.gd meydan
## halkasını `n.scale = 2.2` ile büyütüyor ve ölçek glb'nin İÇİNDEKİ
## MeshInstance3D'de değil, onun ATASINDA duruyor — yalnız `m.scale`'e
## bakmak o ağacı 2,2 kat küçük sanıp erken kesmeye yol açardı.
static func cull(node: Node, end_dist: float, _olcek := Vector3.ONE) -> void:
	var olcek := _olcek
	if node is Node3D:
		olcek = _olcek * (node as Node3D).scale
	if node is GeometryInstance3D:
		var g := node as GeometryInstance3D
		var uzak := end_dist
		var mi := g as MeshInstance3D
		if mi != null and mi.mesh != null and not _isik_sacan(mi):
			var b: Vector3 = mi.mesh.get_aabb().size * olcek
			var en_uzun := maxf(b.x, maxf(b.y, b.z))
			uzak = clampf(BOY_KATSAYI * en_uzun, ASGARI_MESAFE, end_dist)
		if uzak < end_dist:
			# Boy yüzünden erken kesilen nesne: TAM KAYBOLMA noktası `uzak`.
			var son := uzak / (1.0 + SONUM_PAYI)
			g.visibility_range_end = son
			g.visibility_range_end_margin = son * SONUM_PAYI
		else:
			# Tavana dayanan büyük nesne: davranış eskisiyle birebir aynı.
			g.visibility_range_end = end_dist
			g.visibility_range_end_margin = end_dist * 0.1
		g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	for c in node.get_children():
		cull(c, end_dist, olcek)

## Also disable shadow casting on cheap dressing (props/trees) for mobile GPUs.
static func no_shadow(node: Node) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in node.get_children():
		no_shadow(c)


## KÜÇÜK NESNELERİN GÖLGESİNİ KAPAT — boyuta göre, isme göre değil.
##
## NEDEN İSİM LİSTESİ DEĞİL: sokak süslemesi 70'ten fazla farklı model
## kullanıyor (kutu, sandalye, saksı, masa, çekmece...). İsim listesi hem
## eksik kalır hem her yeni varlıkta güncellenmeyi unutturur. Boyut ölçütü
## kendiliğinden doğru olanı yapar: yeni eklenen küçük bir prop da kapsanır.
##
## NEDEN GÖRSEL BEDELİ DÜŞÜK: gölgenin ekrandaki büyüklüğü nesnenin
## büyüklüğüyle orantılı. Yarım metrelik bir kutunun gölgesi telefonda birkaç
## piksel; bina ya da karakter gölgesi ise sahnenin oturmasını sağlayan şey —
## bu yüzden EŞİĞİN ÜSTÜ DOKUNULMADAN BIRAKILIR.
##
## `esik` metre cinsinden; nesnenin en uzun kenarı bundan küçükse gölge kapanır.
## EŞİK NEDEN 1.6 m — ÖLÇÜLEREK SEÇİLDİ, GÖZE GÖRE DEĞİL
## Telefon profilinde bibo-bash çizim çağrısı:
##     kapalı 2147 · 1.2 m 1568 · 1.6 m 1575 · 2.5 m 1447 · 4.0 m 1411
## Kazancın neredeyse tamamı ilk basamakta geliyor; 1.6'dan 4.0'a çıkmak
## yalnız 164 çağrı daha kazandırıp GÖRÜNEN nesnelerin gölgesini almaya
## başlıyor. 1.6 m ayrıca ilkeli bir sınır: BİR İNSANDAN KÜÇÜK olan gölge
## atmaz, insan ve bina atar — yani sahneyi oturtan gölgeler yerinde kalır.
static func no_shadow_small(node: Node, esik := 1.6) -> void:
	if node is MeshInstance3D:
		var m := node as MeshInstance3D
		if m.mesh != null:
			var b: Vector3 = m.mesh.get_aabb().size * m.scale
			if maxf(b.x, maxf(b.y, b.z)) < esik:
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in node.get_children():
		no_shadow_small(c, esik)

## IŞIK SAÇAN YÜZEY BOY KURALININ DIŞINDADIR.
##
## YAKALANAN KUSUR (kod yazıldıktan sonra, ölçümden ÖNCE): sokak lambasının
## DİREĞİ 4,2 m, BAŞI 0,5 m. Boy kuralı direği 90 m'de, başı 14 m'de kesiyor
## — yani 15 metre öteden bakan oyuncu, ucu KOPMUŞ direkler ve altlarında
## kaynağı görünmeyen ışık havuzları görecekti. Omni ışık `GeometryInstance3D`
## olmadığı için kesilmiyor, bu yüzden havuz yerinde kalıyordu.
##
## KURAL (istisna listesi değil, ilke): PARLAK bir yüzey açısal boyunun çok
## ötesinden okunur — gece bir metrelik lamba kilometrelerce öteden görülür.
## Yani "ekranda kaç piksel" ölçütü ışık saçan yüzey için geçersizdir.
## Oyunda parlayan şey ayrıca çoğu kez bir İŞARETTİR (lamba, güç, hedef);
## işareti uzaktan silmek oynanışı da bozar.
##
## `ShaderMaterial` DIŞARIDA BIRAKILIR: yayılım yapıp yapmadığı kodla
## bilinemez, bu yüzden güvenli taraf seçilir (kesme yok).
##
## ÖLÇÜT `emission_enabled` BAYRAĞI DEĞİL, GERÇEK PARLAKLIKTIR — ÖLÇÜLDÜ:
## bibo-bash sahnesinde 3.856 yüzeyde bayrak açık, ama **3.377'sinin yayılım
## RENGİ SİYAH** — yani hiç ışık saçmıyorlar. (glb'den gelen bir kalıntı:
## `lampRoundFloor`, `bench`… hepsi e=0,000.) Bayrağa bakan ilk sürüm bu
## 3.377 yüzeyi de muaf tuttu ve kazancın 87 çağrısını geri verdi
## (327 → 414). Gerçekten parlayan yalnız 479 yüzey var.
##
## EŞİK VERİDEKİ BOŞLUKTAN GELİYOR, GÖZDEN DEĞİL: etkin parlaklık dağılımı
##     0,00 → 3.377 yüzey · 0,00-0,05 → 0 yüzey · 0,05-0,20 → 211
##     0,20-0,50 → 62 · ≥0,50 → 206
## Sıfır ile gerçek yayıcılar arasında BOŞ bir bant var; eşik oraya konur.
const YAYILIM_ESIGI := 0.02

static func _isik_sacan(mi: MeshInstance3D) -> bool:
	for i in mi.get_surface_override_material_count():
		var m := mi.get_active_material(i)
		if m == null:
			continue
		# ── STİLİZE YÜZEY IŞIK SAÇMAZ — TANIMI GEREĞİ ──────────────────────
		#
		# ÖLÇÜLEN REGRESYON (2026-10-15, `tests/lod_kurali.gd` A/B):
		#   stilize kapalı → 8312 yüzeyin 7838'ine mesafe kesmesi · PASS
		#   stilize açık   → yalnız 2148'ine · 5690 "bilinmeyen" · FAIL
		# Yani `stylize.gd` bash'e taşındığında bu satırın altındaki
		# "Standard değilse ışık saçıyordur" varsayımı sahnenin %70'inde
		# mesafe kesmesini SESSİZCE KAPATTI. Kapı bunu FAIL olarak gösterdi
		# ama asıl zarar testte değil, her mesafeden çizilen 5690 yüzeyde.
		#
		# Varsayım temkinliydi ve stilize'den ÖNCE doğruydu: bilinmeyen bir
		# malzemeyi yanlışlıkla kesmektense çizmek yeğdi. Artık bilinen bir
		# tür daha var: `stylize.gd` IŞIK SAÇAN MALZEMEYİ ASLA ÇEVİRMEZ
		# (bkz. `_stilize()` içindeki emission kontrolü), dolayısıyla bir
		# stilize malzemesi görmek "bu yüzey ışık saçmıyor" demektir.
		var shm := m as ShaderMaterial
		if shm != null and shm.shader != null \
				and shm.shader.resource_path == STILIZE_SHADER:
			continue
		var sm := m as StandardMaterial3D
		if sm == null:
			return true
		if not sm.emission_enabled:
			continue
		var c := sm.emission
		var parlaklik := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
		if parlaklik * sm.emission_energy_multiplier >= YAYILIM_ESIGI:
			return true
	return false

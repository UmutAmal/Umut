class_name ZiplaPozu
extends SkeletonModifier3D
## HAVADA DURUŞ — MODELDE OLMAYAN ZIPLAMA ANİMASYONUNUN YERİNE.
##
## NEDEN VAR — ÖLÇÜLDÜ, TAHMİN EDİLMEDİ (2026-11-22)
## ═══════════════════════════════════════════════════════════════════════
## `human_rig.gd::DURUM` şunu diyor: `"jump": "Jump", "fall": "Jump"`.
## **`Humans_Master.glb` içinde `Jump` diye bir klip YOK** — modelde 24 klip
## var ve hiçbiri o değil (ölçüldü: glTF animasyon adları okundu). `_klip()`
## bulamayınca YEDEĞE düşüyor:
##
##     # YEDEK: klip yoksa Idle. Hiç oynatmamak karakteri T-pozunda dondurur
##
## Sonuç: **dört bibo oyununda da zıplama AYAKTA DURMA animasyonu oynatıyor.**
## bibo-dash ve bibo-tumble'da zıplamak oyunun TEK fiili; karakter engelin
## üstünden dimdik süzülüyor. Hiçbir kapı göremezdi: klip çalıyor, hata yok,
## yanlış klip (`umuty-sessiz-yol-kusurlari`).
##
## NEDEN BAŞKA BİR KLİP DEĞİL
## ══════════════════════════
## Modeldeki adaylar KAREYE BAKILARAK elendi (`/Volumes/ZA/.umuty-log/poz_hepsi.png`):
##   · `Roll` → tam takla. t=0,45'te karakter BAŞ AŞAĞI. Havada takla atan
##     bir koşucu, ayakta duran koşucudan daha kötü görünüyor.
##   · `Walk` · `Idle_Neutral` → ayakta; bugünkü kusurun aynısı.
##   · `Wave` → el sallama; kutlama için doğru, zıplama için değil.
## Yani modelde havada duruş YOK. Doğru çözüm pozu ÜRETMEK.
##
## NEDEN `SkeletonModifier3D`
## ══════════════════════════
## `AnimationPlayer` iskeleti HER KARE yazıyor. `_process` içinde
## `set_bone_pose_rotation` çağırmak kare sırasına göre bazen tutar bazen
## tutmaz — sessiz, oynak bir kusur olurdu. `SkeletonModifier3D` tam olarak
## animasyondan SONRA koşmak için var (`_process_modification`), yani poz
## her karede üstüne yazılır.
##
## KARIŞIM (`agirlik`) 0 → poz yok, 1 → tam poz. Kalkış/iniş arasında
## yumuşatmak çağıranın işi; burada yalnız poz tanımlı.

## Kemik adları `Humans_Master.glb` iskeletinden (ölçüldü: 21 kemik).
## ⚠ Bulunamayan kemik SESSİZCE atlanmaz — `eksik_kemikler` doldurulur ve
## `rig_poz_check.gd` testi onu okur. Bu dosyanın var olma sebebi tam olarak
## "sessizce hiçbir şey yapan kod yazmamak".
const POZ := {
	## ⚠ HER SAYI KAREYE BAKILARAK SEÇİLDİ, HESAPLA DEĞİL — ve iki deneme
	## ÇÖPE GİTTİ:
	##   1. Mutlak dönüş (fark yerine): bacaklar gövdenin üstüne uzayan
	##      çubuklara döndü.  → dur_kiyas.png
	##   2. `LowerLeg` NEGATİF: diz ters yöne, baldır düz öne fırladı —
	##      diz hiperekstansiyonu. → dur3_kiyas.png
	## Doğru işaret POZİTİF: baldır uyluğun arkasına katlanıyor.
	"UpperLeg.L": Vector3(-58.0, 0.0, 0.0),   ## ön dizi göğse çek
	"UpperLeg.R": Vector3(-22.0, 0.0, 0.0),   ## arka bacak daha az — makas
	"LowerLeg.L": Vector3(72.0, 0.0, 0.0),    ## baldırı arkaya katla
	"LowerLeg.R": Vector3(38.0, 0.0, 0.0),
	"UpperArm.L": Vector3(-46.0, 0.0, -20.0), ## kollar yukarı-dışarı
	"UpperArm.R": Vector3(-46.0, 0.0, 20.0),
	"LowerArm.L": Vector3(-30.0, 0.0, 0.0),
	"LowerArm.R": Vector3(-30.0, 0.0, 0.0),
	"Chest": Vector3(-11.0, 0.0, 0.0),        ## hafif öne eğil
}

@export_range(0.0, 1.0) var agirlik := 0.0

var eksik_kemikler: Array[String] = []
var _idx: Dictionary = {}
var _hazir := false


func _hazirla(sk: Skeleton3D) -> void:
	_hazir = true
	eksik_kemikler.clear()
	for ad in POZ:
		var i := sk.find_bone(String(ad))
		if i < 0:
			eksik_kemikler.append(String(ad))
			continue
		_idx[ad] = i


func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	if not _hazir:
		_hazirla(sk)
	if agirlik <= 0.001:
		return
	var a := clampf(agirlik, 0.0, 1.0)
	for ad in _idx:
		var i: int = _idx[ad]
		var d: Vector3 = POZ[ad]
		# ⚠ MUTLAK DÖNÜŞ DEĞİL FARK DÖNÜŞÜ — İLK YAZIMIM BUNU YANLIŞ YAPTI.
		# `set_bone_pose_rotation(i, hedef)` kemiğin YEREL dönüşünü komple
		# değiştirir; dinlenme yönü hesaba katılmadığı için bacaklar gövdenin
		# üstüne doğru uzayan çubuklara döndü, bir kol yana fırladı (kare:
		# /Volumes/ZA/.umuty-log/dur_kiyas.png, ilk deneme). "Dizi 70° bük"
		# demek, o kemiğin KENDİ ekseninde 70° ÇEVİRMEK demektir — yani
		# animasyonun yazdığı dönüşle ÇARPMAK.
		var fark := Quaternion.from_euler(Vector3(deg_to_rad(d.x) * a,
				deg_to_rad(d.y) * a, deg_to_rad(d.z) * a))
		sk.set_bone_pose_rotation(i, sk.get_bone_pose_rotation(i) * fark)

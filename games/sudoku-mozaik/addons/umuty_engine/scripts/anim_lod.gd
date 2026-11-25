class_name AnimLod
extends Node
## KALABALIK ANİMASYON LOD'U — arka plan figürleri düşük hızda ilerletilir.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — ÖLÇÜLDÜ, TAHMİN EDİLMEDİ
## ═══════════════════════════════════════════════════════════════════════════
##
## bibo-tumble oynanış karesi 24,5 ms'ti (60 fps bütçesi 16,7). Maliyet
## sanıldığı yerlerin HİÇBİRİNDE değildi — dört hipotez sırayla ÇÜRÜDÜ:
##
##   · çizim çağrısı?  200 çağrı silmek (gölgeler) 0,6 ms kazandırdı
##   · doldurma/GPU?   16× daha az piksel hiçbir şeyi değiştirmedi
##   · üçgen sayısı?   48.628 üçgenlik 25 küre ~0 ms taşıyor
##   · gizli mesh?     iskelet altındaki 572 gizli mesh'i SİLMEK 0 ms kazandırdı
##
## Maliyet ANİMASYON→İSKELET yolundaydı: 13 oynatıcıyı duraklatmak kareyi
## 24,5 → 4,98 ms'ye indiriyordu. Uzaklık da belirleyici değildi — 41-53 m
## uzaktaki 6 figürü durdurmak HİÇBİR ŞEY kazandırmadı, yakındaki 8'i
## durdurmak 16 ms kazandırdı. Yani motor zaten görünmeyeni atlıyor; pahalı
## olan tam da GÖRÜNEN figür.
##
## Dolayısıyla doğru kol "uzağı dondur" değil, HIZI DÜŞÜR:
##
##   | kalabalık hızı | kare süresi |
##   |---|---|
##   | her kare (~60 Hz) | 24,5 ms |
##   | 30 Hz | 16,2 ms |
##   | **20 Hz** | **13,2 ms** |
##   | 15 Hz | 12,0 ms |
##
## 20 Hz seçildi: kazancın büyük kısmı alınıyor ve 15 Hz'e inmenin getirisi
## yalnız 1,2 ms iken arka plan hareketi gözle kesikleşmeye başlıyor.
## OYUNCUNUN KENDİ RIG'İ ASLA BURAYA GİRMEZ — o tam hızda kalır.
##
## ═══════════════════════════════════════════════════════════════════════════
## SESSİZ YOL RİSKİ VE NASIL KAPATILDI
## ═══════════════════════════════════════════════════════════════════════════
##
## Oynatıcı MANUAL kipe alınınca kendi kendine ilerlemez: sürücü yoksa
## kalabalık DONAR ve hata vermez — tam olarak bu deponun en pahalı kusur
## sınıfı. Bu yüzden `kalabalik_yap()` sürücüyü KENDİ KURAR; kaydolup
## sürücüyü unutmak mümkün değil. Ölçüt: `tests/kalabalik_lod_check.gd`.
const GRUP := "anim_kalabalik"
const SURUCU_ADI := "AnimLodSurucu"
const VARSAYILAN_HZ := 20.0

var hz := VARSAYILAN_HZ
var _birikim := 0.0

## `kok` altındaki tüm AnimationPlayer'ları kalabalığa alır ve sürücünün
## var olduğundan emin olur. Rig tipinden bağımsızdır — `HumanRig`,
## `BiboRig`, elle kurulmuş bir model, hepsi aynı yoldan geçer.
static func kalabalik_yap(kok: Node, lod_hz := VARSAYILAN_HZ) -> int:
	if kok == null or not is_instance_valid(kok):
		return 0
	var n := _kaydet(kok)
	if n > 0:
		_surucu_kur(kok, lod_hz)
	return n

static func _kaydet(n: Node) -> int:
	var say := 0
	if n is AnimationPlayer:
		var ap := n as AnimationPlayer
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		if not ap.is_in_group(GRUP):
			ap.add_to_group(GRUP)
		say += 1
	for c in n.get_children():
		say += _kaydet(c)
	return say

static func _surucu_kur(n: Node, lod_hz: float) -> void:
	var t := n.get_tree()
	if t == null:
		# Ağaç dışında kaydedilmiş: sürücü kurulamaz ve kalabalık donar.
		# Sessizce geçilmez.
		push_warning("AnimLod: düğüm ağaçta değil, sürücü kurulamadı — "
			+ "kalabalık animasyonu DONAR")
		return
	var kok: Node = t.current_scene if t.current_scene != null else t.root
	if kok.get_node_or_null(NodePath(SURUCU_ADI)) != null:
		return
	var s := AnimLod.new()
	s.name = SURUCU_ADI
	s.hz = lod_hz
	# ── ERTELENMİŞ EKLEME ŞART ──────────────────────────────────────────
	# Kalabalık çoğu zaman sahnenin `_ready()`i içinde kuruluyor; o sırada
	# üst düğüm "busy setting up children" durumunda ve düz `add_child()`
	# BAŞARISIZ OLUYOR. Godot bunu yalnız bir hata satırı basarak geçer:
	# sürücü kurulmaz, oynatıcılar MANUAL kipte kalır ve KALABALIK DONAR —
	# üstelik kare süresi DÜŞTÜĞÜ için bu, dışarıdan başarılı bir
	# iyileştirme gibi görünür. Ölçüm bu tuzağa bir kez düştü; testi
	# yazmasaydım "27,5 → 7,7 ms" diye bildirecektim.
	kok.add_child.call_deferred(s)

func _process(dt: float) -> void:
	_birikim += dt
	var adim := 1.0 / maxf(1.0, hz)
	if _birikim < adim:
		return
	var gecen := _birikim
	_birikim = 0.0
	# BİRİKEN SÜRE İLERLETİLİR, SABİT ADIM DEĞİL: sabit adım kullanılsaydı
	# kare hızı değiştikçe kalabalık ağır çekim ya da hızlı çekim oynardı.
	for n in get_tree().get_nodes_in_group(GRUP):
		var ap := n as AnimationPlayer
		if ap != null and is_instance_valid(ap) and ap.is_playing():
			ap.advance(gecen)

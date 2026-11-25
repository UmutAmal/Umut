extends Label3D
## SAYI POP'U — kırınca kazancın olayın olduğu yerde havada belirmesi.
##
## NEDEN GEREKLİ: yıkım oyunlarında anlık geri bildirim eğlencenin çekirdeğidir.
## Oyuncu vurduğu şeyin DEĞERİNİ görmezse hangi propu kırmanın işe yaradığını
## öğrenemez ve yıkım rastgele bir gürültüye dönüşür. HUD'daki toplam sayaç bunu
## vermez — kazanç, gözün zaten baktığı yerde görünmeli.
##
## NEDEN KENDİ `_process`i:
## İlk sürüm `create_tween()` ile kurulmuştu ve ekran görüntüsünde etiketlerin
## alfası hep 0.00 çıkıyordu. Tween'i suçlamıştım; ÖLÇÜM BUNU ÇÜRÜTTÜ — asıl
## sebep AĞACIN DURAKLATILMIŞ olmasıydı (QA betiği menüyü kapatıyor ama
## `get_tree().paused` değerini kaldırmıyordu), yani zamana bağlı hiçbir şey
## ilerlemiyordu. Tween de aynı sebeple duruyordu.
## Yine de bu sürüm korunuyor: zamanlama üç aşamalı (bekle → yüksel → sön) ve
## doğrudan yazmak, paralel adımda aynı özelliğe iki tweener bağlamaktan hem
## daha kısa hem de test edilebilir (`_t` alanı dışarıdan okunabiliyor).
##
## GECİKME NEDEN VAR: zincirleme çöküşte komşu proplar 0.15 s ritmiyle kırılıyor
## ve dokuz pop aynı anda belirince okunamaz bir yığın oluşuyordu (ekran
## görüntüsünde "+5055" ve "YIKARBETON" olarak yakalandı). Sırayla belirince göz
## her sayıyı ayrı okuyabiliyor ve yıkım "sayılıyor" hissi veriyor.

const BEKLE_ADIM := 0.085     # kademeler arası gecikme
const KADEME := 8             # kaç kademe sonra başa döner
const YUKSELIS := 2.1         # metre
const SURE := 0.95            # yükseliş süresi
const SON_BASLA := 0.45       # yükselişin neresinde sönmeye başlar

## Tüm proplar paylaşır: her yeni pop bir sonraki kademeye düşer.
static var _kademe := 0

var _bekle := 0.0
var _t := 0.0
var _bas := Vector3.ZERO
var _renk := Color("#FFD873")
var _kontur := Color(0.05, 0.03, 0.10, 0.95)

static func olustur(parent: Node, at: Vector3, deger: int, etiket: String) -> Label3D:
	var p = (load("res://scripts/ui/score_pop.gd") as GDScript).new()
	p.text = "+%d\n%s" % [deger, etiket]
	p.font_size = 128
	p.outline_size = 34
	p.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	p.no_depth_test = true
	# BOYUT ÖLÇÜMLE BÜYÜTÜLDÜ: 0.0032'de pop'lar ekranda okunamayacak kadar
	# küçüktü ve JUMP/PUNCH düğmelerinin altında kayboluyordu.
	p.pixel_size = 0.0062
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_to_group("__pop")
	_kademe = (_kademe + 1) % KADEME
	p._bekle = float(_kademe) * BEKLE_ADIM
	parent.add_child(p)
	# YATAY KAYDIRMA: konuma bağlı SABİT bir kaydırma (rastgele değil — aynı
	# prop hep aynı yerde belirsin) yığılmayı ayrıca dağıtır.
	var jit := Vector3(
		fposmod(at.x * 7.3, 1.0) - 0.5, 0.0,
		fposmod(at.z * 5.1, 1.0) - 0.5) * 1.6
	p._bas = at + Vector3.UP * 1.15 + jit
	p.global_position = p._bas
	p.modulate = Color(p._renk.r, p._renk.g, p._renk.b, 0.0)
	p.outline_modulate = Color(p._kontur.r, p._kontur.g, p._kontur.b, 0.0)
	return p

func _process(delta: float) -> void:
	if _bekle > 0.0:
		_bekle -= delta
		return
	_t += delta
	var k: float = clampf(_t / SURE, 0.0, 1.0)
	# yükseliş: hızlı başlar, yavaşlar (ease-out kübik)
	var e: float = 1.0 - pow(1.0 - k, 3.0)
	global_position = _bas + Vector3(0.0, YUKSELIS * e, 0.0)
	# alfa: 0.08 s'de belirir, SON_BASLA'dan sonra söner
	var a: float = clampf(_t / 0.08, 0.0, 1.0)
	if _t > SON_BASLA:
		a *= clampf(1.0 - (_t - SON_BASLA) / (SURE - SON_BASLA + 0.35), 0.0, 1.0)
	modulate = Color(_renk.r, _renk.g, _renk.b, a)
	outline_modulate = Color(_kontur.r, _kontur.g, _kontur.b, a * 0.95)
	if _t >= SURE + 0.35:
		queue_free()

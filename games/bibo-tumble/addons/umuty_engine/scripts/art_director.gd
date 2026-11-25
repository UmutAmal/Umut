class_name ArtDirector
extends RefCounted

# ── QA KANCALARI YALNIZ HATA AYIKLAMA DERLEMESİNDE OKUNUR ───────────────────
#
# Bu dosyadaki `OS.get_environment(...)` çağrıları geliştirme/ölçüm kancasıdır.
# Denetimde bulundu: yayın koduna gömülü duruyorlardı ve bazıları oynanışı
# doğrudan değiştiriyordu — `TUMBLE_COURSE` kayda `course_unlocked` yazıp TÜM
# bölümleri kalıcı açıyor, `NH_QA_AIM` nişanı devralıp otomatik ateş ediyor,
# `DASH_DIST` mesafeyi ileri sarıyor.
#
# GERÇEKÇİ CİDDİYET: normal bir Android/iOS cihazında kullanıcı uygulamaya
# ortam değişkeni geçiremez (kök ya da adb gerekir), yani telefonda pratik bir
# istismar değildi. Ama masaüstü dışa aktarımında tek satırlık bir kabuk
# komutuyla çalışır ve her hâlükârda hata ayıklama kancasının yayın
# derlemesinde durmasının bir gerekçesi yok.
#
# `OS.is_debug_build()` editörden/kaynaktan koşarken true döner, dışa
# aktarılmış YAYIN derlemesinde false. Böylece QA araçları (tools/qa/*)
# çalışmaya devam eder, oyuncunun eline geçen sürümde kanca ölüdür.
#
# ⚠ AMA YALNIZ MASAÜSTÜNDE. Ölçüldü (2026-11-08, emülatöre sonda konarak):
# Android'de uygulamaya ortam değişkeni GEÇİRİLEMİYOR ve `am start --esa
# command_line_args` ekstrası da ulaşmıyor (üç anahtar denendi). Yani
# buradaki kancalar CİHAZDA HİÇ ÇALIŞMAZ — masaüstü Godot koşumlarında
# çalışır. Cihazda bayrak gerekiyorsa yol `user://.qa_bayrak` dosyasıdır;
# örneği `night-hunt/scripts/main.gd:_qa_kanca()`.
## Umuty — SANAT YÖNÜ BELİRTECİ ve DENETLEYİCİSİ.
##
## NEDEN VAR: dört oyun da bağımsız ortam kurulumu yazmıştı ve dördü de AYNI dört
## hatayı yapıyordu. `tools/qa/look.py` ile ölçüldü (2026-07-28):
##
##   oyun            parlaklık_std  doygunluk  gölge_oranı  patlama
##   bibo-bash            0.206       0.095       0.108      0.603
##   bibo-dash            0.031       0.430       0.000      0.000
##   bibo-tumble          0.060       0.203       0.021      0.928   ← neredeyse tüm kare beyaz
##   bibo-market          0.082       0.253       0.004      0.396
##   hedef                0.16+       0.28+       0.10+      <0.08
##
## ORTAK HATALAR:
##  1) POZLAMA HİÇ AYARLANMAMIŞ (varsayılan 1.0). FILMIC + parlak ışık + açık renkli
##     malzeme üst üste gelince yüzeyler beyaza yapışıyor; renk de detay da ölüyor.
##     Sezgiye aykırı ama ölçülmüş sonuç: IŞIĞI ARTIRMAK DOYGUNLUĞU DÜŞÜRÜR.
##  2) ORTAM IŞIĞI NÖTR GRİ ve GÜÇLÜ (#CDD2DC @0.50 gibi), GÜNEŞ ZAYIF (0.65–0.85).
##     Nötr güçlü dolgu her yüzeyi griye çeker ve gölgeyi doldurur → form kalmaz.
##     Doğrusu: GÜÇLÜ RENKLİ ANAHTAR + ZAYIF GÖK MAVİSİ DOLGU.
##  3) GÖLGE YA KAPALI YA ETKİSİZ. Gölge, nesnenin zemine oturduğunu söyleyen tek
##     ipucudur; yoksa her şey yüzer.
##  4) SİS YA YOK (ufuk bıçakla kesilir) YA DA AŞIRI (bibo-dash 0.01 → tüm sahne tek
##     turuncu bulamaç). Sis derinlik satar, boya değildir.
##
## KULLANIM: ortam kurulduktan SONRA `ArtDirector.grade(env, poz)` ve
## `ArtDirector.key(sun)` çağırılır. `audit()` ihlalleri metin listesi döndürür.
##
## AURORA HARİÇ: `games/aurora-2048` kullanıcı tarafından bitmiş ilan edildi; orada
## yalnız ses çalışması yapılır, bu belirteç oraya UYGULANMAZ.

const CONTRAST := 1.10
const SATURATION := 1.40
const FOG_SKY_AFFECT := 0.55      # gök sisten etkilenmezse ufuk keskin bir çizgi kalır
const AERIAL := 0.35
const KEY_MIN := 1.00             # anahtar ışık alt sınırı
const AMBIENT_MAX := 0.32         # nötr dolgu üst sınırı — üstü formu öldürür

## Oyun kendi tavanını koyabilir (0 = varsayılanı kullan). Gündüz sahneler
## için gerekli: form gölgeden değil konturdan gelir.
static var ambient_tavan: float = 0.0
const FILL_ENERGY := 0.16
const SHADOW_DIST_MOBILE := 55.0
const SHADOW_DIST_DESKTOP := 130.0

## Renk derecelendirmesi. `exposure` oyuna göre kalibre edilir (tools/qa/look.py ile
## taranır: patlama < 0.08 olan en yüksek değer seçilir).
static func grade(env: Environment, exposure: float) -> void:
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = exposure
	# QA kalibrasyon kancası — üretimde ortam değişkeni tanımlı değildir
	if (OS.get_environment("QA_EXPO") if OS.is_debug_build() else "") != "":
		env.tonemap_exposure = float((OS.get_environment("QA_EXPO") if OS.is_debug_build() else ""))
	env.adjustment_enabled = true
	env.adjustment_contrast = CONTRAST
	if env.adjustment_saturation < SATURATION:
		env.adjustment_saturation = SATURATION
	if env.fog_enabled:
		env.fog_sky_affect = FOG_SKY_AFFECT
		# HAVA PERSPEKTİFİ: TABAN DEĞER, ÜST SINIR DEĞİL.
		#
		# Bu satır eskiden koşulsuz atama yapıyordu ve SESSİZ BİR EZME üretiyordu:
		# bibo-bash `main.gd` içinde 0.72 yazıyor, hemen ardından `grade()` çağırıyor
		# ve değer 0.35'e geri dönüyordu. Ekranda hiçbir fark olmuyordu; ölçüm iki
		# koşuda birebir aynı sayıyı verdiği için sorun uzun süre fark edilmedi.
		#
		# Doygunluk zaten üç satır yukarıda bu deseni kullanıyor ("daha yükseği
		# varsa dokunma"). Belirtecin işi bir TABAN garanti etmektir; oyunun
		# ölçerek seçtiği daha güçlü bir değeri geri almak değil.
		if env.fog_aerial_perspective < AERIAL:
			env.fog_aerial_perspective = AERIAL
	# ── AMBIENT TAVANI ARTIK OYUN BAŞINA ───────────────────────────────
	# Sabit 0.32 tavanı "nötr dolgu formu öldürür" gerekçesiyle konmuştu ve
	# GECE/İÇ MEKÂN sahneleri için doğru. Ama GÜNDÜZ bir sahnede form gölgeden
	# değil KONTURDAN gelir; orada 0.32 tavanı aydınlığı imkânsız kılıyor.
	# Ölçüldü (bibo-market): ambient 0.42→2.50 yapıldı, koyu oran %46→%46.
	# Tavan yüzünden hiçbir şey değişmiyordu.
	var tavan := ambient_tavan if ambient_tavan > 0.0 else AMBIENT_MAX
	if env.ambient_light_energy > tavan:
		env.ambient_light_energy = tavan

## Anahtar ışık: güçlü, renkli, gölgeli.
static func key(sun: DirectionalLight3D, energy := KEY_MIN) -> void:
	sun.light_energy = maxf(sun.light_energy, energy)
	if (OS.get_environment("QA_SUN") if OS.is_debug_build() else "") != "":
		sun.light_energy = float((OS.get_environment("QA_SUN") if OS.is_debug_build() else ""))
	sun.shadow_enabled = true
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.4
	var mob := false
	if Engine.has_singleton("DeviceProfile"):
		mob = false
	sun.directional_shadow_max_distance = SHADOW_DIST_DESKTOP

## Mobilde gölge mesafesini kısar (maliyet gölge geçişinin tekrar çizimindedir).
static func key_mobile(sun: DirectionalLight3D) -> void:
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = SHADOW_DIST_MOBILE

## Soğuk dolgu ışığı — anahtarın karşısından, gölgeleri ölü siyah bırakmaz.
static func fill_light(parent: Node) -> DirectionalLight3D:
	var f := DirectionalLight3D.new()
	f.rotation_degrees = Vector3(-30.0, 140.0, 0.0)
	f.light_energy = FILL_ENERGY
	f.light_color = Color("#CFE6FF")
	f.shadow_enabled = false
	parent.add_child(f)
	return f

## DENETLEYİCİ — kurulan ortam belirtece uyuyor mu? İhlal listesi döndürür.
static func audit(env: Environment, sun: DirectionalLight3D) -> PackedStringArray:
	var bad := PackedStringArray()
	if env.tonemap_exposure > 0.75:
		bad.append("pozlama %.2f — 0.75 üstü açık yüzeyleri beyaza yapıştırır" % env.tonemap_exposure)
	if env.ambient_light_energy > AMBIENT_MAX:
		bad.append("ortam ışığı %.2f — %.2f üstü aydınlatma formunu siler" % [env.ambient_light_energy, AMBIENT_MAX])
	if sun.light_energy < KEY_MIN:
		bad.append("anahtar ışık %.2f — %.2f altında gölge/aydınlık farkı oluşmaz" % [sun.light_energy, KEY_MIN])
	if not sun.shadow_enabled:
		bad.append("gölge kapalı — nesneler zemine oturmuyor, hepsi yüzüyor")
	if env.background_mode == Environment.BG_COLOR:
		bad.append("arka plan düz renk — gökyüzü yok, ufuk boşluğa açılıyor")
	if env.fog_enabled and env.fog_density > 0.006:
		bad.append("sis yoğunluğu %.4f — sahneyi tek renge boyuyor" % env.fog_density)
	return bad

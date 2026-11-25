extends CanvasLayer
## `class_name` KULLANILMIYOR: global sınıf adı ancak proje yeniden içe
## aktarıldıktan sonra çözülüyor ve statik `kur()` işlevi kendi adına başvurduğu
## için kayıt tamamlanmadan derleme hatası veriyordu ("Identifier not found:
## FrameGrade"). `preload`/`load` ile bağlanmak kayıttan bağımsızdır.
## Umuty — KADRAJ DERECELENDİRMESİ (son-işlem katmanı).
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR: ÖLÇÜLEN EN BÜYÜK ORTAK KUSUR
## ═══════════════════════════════════════════════════════════════════════════
##
## Altı oyunun gerçek oyun karelerinde parlaklık histogramı üç banda ayrıldı
## (gölge < 0.25, orta 0.25–0.65, ışık > 0.65). Sonuç:
##
##   oyun            gölge    orta     ışık
##   bibo-market     0.000    0.117    0.883   ← hiç koyu piksel YOK
##   bibo-bash       0.074    0.379    0.546   ← neredeyse hiç koyu yok
##   night-hunt      0.433    0.539    0.027   ← hiç parlak yok
##   bibo-dash       0.546    0.383    0.071   ← hiç parlak yok
##   sağlıklı hedef   ~0.22    ~0.35    ~0.14
##
## ORTAK BULGU: hiçbir sahnede ÜÇ BAND BİRDEN dolu değil. Özellikle GÖLGE BANDI
## sistematik olarak boş. Bir görüntüyü "ucuz", "yıkanmış", "amatör" gösteren
## şey tam olarak budur: SİYAH ÇIPASI YOK. Fotoğrafçılıkta buna "siyah noktası
## olmayan görüntü" denir ve düzeltilmediğinde ne kadar renk katarsanız katın
## görüntü sisli kalır.
##
## Bu 3B sahnede malzeme albedosunu düşürerek TAM olarak çözülemez: ortam ışığı
## ve gökyüzü, koyu albedoyu da orta tona kaldırır (bibo-market'te albedo 0.12'ye
## indirildiği hâlde ekranda 0.30–0.45 çıktı). Gerçek oyunlar bu yüzden siyah
## ucu SON-İŞLEMDE kurar.
##
## ═══════════════════════════════════════════════════════════════════════════
## KATMAN NE YAPAR
## ═══════════════════════════════════════════════════════════════════════════
##
## 1. VİNYET — kenarlara doğru koyulaşma. Üç işi birden yapar:
##      · histogramın gölge bandını doldurur (siyah çıpası)
##      · kadrajı çerçeveler, gözü merkeze — yani oynanışa — çeker
##      · ekran kenarındaki HUD'ın arkasını koyultup okunurluğu yükseltir
##    Zayıf vinyet (alfa 0.30, geç başlayan geçiş) hiçbirini yapmaz; ölçülen
##    karede fark edilebilir bile değildi.
##
## 2. KÖŞE DOYGUNLUK DÜŞÜŞÜ — kenarlarda renk azalır. Gerçek objektiflerin
##    davranışı budur ve merkezdeki rengi daha canlı gösterir (karşıtlık).
##
## 3. AYRIK TONLAMA (split-tone) — gölgeler hafif SOĞUK, ışıklar hafif SICAK.
##    Sinema ve ticari oyun derecelendirmesinin belkemiği. Tek renkli bir
##    sahneyi bile "yönetilmiş" gösterir, çünkü ton karşıtlığı derinlik okur.
##
## 4. FİLM TANESİ — çok hafif. Düz gradyanlardaki bantlaşmayı kırar; mobil
##    ekranlarda 8-bit gradyan bantları belirgindir ve "ucuz" okur.
##
## ═══════════════════════════════════════════════════════════════════════════
## KULLANIM
## ═══════════════════════════════════════════════════════════════════════════
##
##   var g := FrameGrade.new()
##   g.guc = 0.72          # vinyet şiddeti
##   add_child(g)
##
## HUD'IN ALTINDA kalmalı (`layer` HUD'ınkinden küçük). Arayüz metinlerinin
## üstüne vinyet düşerse okunurluk DÜŞER; oysa amaç tersi.

## Vinyet şiddeti 0–1. 0.55 altı fark edilmez, 0.85 üstü tünel etkisi yapar.
@export var guc := 0.68
## Vinyetin başladığı yarıçap (0 = merkez, 1 = köşe). Küçük değer daha dar kadraj.
@export var baslangic := 0.34
## Merkez noktası — oynanış ekranın ortasında değilse kaydırılır.
@export var merkez := Vector2(0.5, 0.48)
## Köşelerde doygunluk kaybı 0–1.
@export var kose_soluk := 0.35
## Ayrık tonlama: gölge rengi ve ışık rengi.
@export var golge_tonu := Color(0.06, 0.09, 0.20)
@export var isik_tonu := Color(1.00, 0.93, 0.78)
@export var ton_gucu := 0.16
## Film tanesi miktarı — 0.03 üstü görünür gürültü olur.
@export var tane := 0.014

const KOD := """
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float guc = 0.68;
uniform float baslangic = 0.34;
uniform vec2 merkez = vec2(0.5, 0.48);
uniform float kose_soluk = 0.35;
uniform vec3 golge_tonu = vec3(0.06, 0.09, 0.20);
uniform vec3 isik_tonu = vec3(1.0, 0.93, 0.78);
uniform float ton_gucu = 0.16;
uniform float tane = 0.014;

float luma(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }

// Basit karma-tabanlı gürültü: doku gerektirmez, her karede aynıdır (titremez).
float gurultu(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec3 c = texture(SCREEN_TEXTURE, SCREEN_UV).rgb;

	// ── AYRIK TONLAMA: gölgeler soğur, ışıklar ısınır ──────────────────────
	// Ağırlık parlaklığa göre: karanlık pikselde gölge tonu, parlakta ışık tonu.
	float l = luma(c);
	vec3 ton = mix(golge_tonu, isik_tonu, smoothstep(0.15, 0.85, l));
	// çarpımsal karışım rengi kirletmez, yalnız eğilim verir
	c = mix(c, c * ton * 1.55, ton_gucu);

	// ── VİNYET ────────────────────────────────────────────────────────────
	// En-boy düzeltmesi: dikey ekranda düzeltmesiz vinyet OVAL olur ve üst-alt
	// kenarları hiç karartmaz — tam da gölge bandını dolduramamasının sebebi.
	vec2 d = SCREEN_UV - merkez;
	vec2 boyut = vec2(textureSize(SCREEN_TEXTURE, 0));
	float en_boy = boyut.x / max(boyut.y, 1.0);
	d.x *= max(en_boy, 1.0);
	d.y *= max(1.0 / max(en_boy, 0.0001), 1.0);
	float r = length(d) * 1.42;                 // köşede ~1.0
	float v = smoothstep(baslangic, 1.02, r);

	// köşede doygunluk düşer — objektif davranışı, merkezi daha canlı gösterir
	float gri = luma(c);
	c = mix(c, vec3(gri), v * kose_soluk);

	// karartma: çarpımsal, siyaha doğru. Toplamsal karartma rengi griye çeker.
	c *= 1.0 - v * guc;

	// ── FİLM TANESİ ───────────────────────────────────────────────────────
	// Yalnız orta tonlarda: gölgede gürültü kirli, ışıkta görünmez.
	float n = (gurultu(SCREEN_UV * boyut) - 0.5) * tane;
	c += n * smoothstep(0.05, 0.5, gri) * (1.0 - smoothstep(0.6, 0.95, gri));

	COLOR = vec4(c, 1.0);
}
"""

var _rect: ColorRect


## Katman numarası. VARSAYILAN YOK — oyuna göre verilmeli.
##
## KRİTİK VE ÖĞRENİLDİ: bu katman `-1`e sabitlenmişti ve 3B oyunlarda çalışıyordu
## (3B görüntü tüm kanvas katmanlarından ÖNCE çizilir, dolayısıyla -1 bile onun
## üstüne gelir). Ama 2B oyunlarda DÜNYANIN KENDİSİ `layer 0` kanvasındadır;
## -1'de duran bu katman ekranı BOŞ yakalayıp üstüne opak boyuyor ve oyun
## tamamen kayboluyordu (night-hunt ve bibo-bash ekranı düz gri çıktı).
## Kural: katman DÜNYANIN ÜSTÜNDE, HUD'IN ALTINDA olmalı.
@export var katman := -1

func _ready() -> void:
	layer = katman
	_rect = ColorRect.new()
	# `set_anchors_preset` YALNIZ ÇAPAYI ayarlar, kenar boşluklarını DEĞİL —
	# boyut (0,0)'da kalır ve katman hiçbir şey çizmez. Sessizce başarısız olur:
	# hata yok, uyarı yok, sadece etkisi yok. okey-classic'te ölçüm önce/sonra
	# birebir aynı çıkınca yakalandı. İkisini birden yapan API bu.
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = KOD
	var m := ShaderMaterial.new()
	m.shader = sh
	_rect.material = m
	add_child(_rect)
	uygula()


## Ayarları gölgeleyiciye geçir. Değer değiştirildiğinde yeniden çağırılır.
func uygula() -> void:
	if _rect == null or _rect.material == null:
		return
	var m := _rect.material as ShaderMaterial
	m.set_shader_parameter("guc", guc)
	m.set_shader_parameter("baslangic", baslangic)
	m.set_shader_parameter("merkez", merkez)
	m.set_shader_parameter("kose_soluk", kose_soluk)
	m.set_shader_parameter("golge_tonu", Vector3(golge_tonu.r, golge_tonu.g, golge_tonu.b))
	m.set_shader_parameter("isik_tonu", Vector3(isik_tonu.r, isik_tonu.g, isik_tonu.b))
	m.set_shader_parameter("ton_gucu", ton_gucu)
	m.set_shader_parameter("tane", tane)


## ⚠ HANGİ OYUNA UYGULANIR — TEMAYA GÖRE DEĞİL, ÖLÇÜME GÖRE.
##
## Bu araç bir görüntünün GÖLGE BANDINI doldurur. Dolayısıyla yalnız o bandı
## BOŞ olan sahnelerde doğrudur. Bunu tema ile karıştırmak pahalıya patladı:
## "gece" sahnesi diye night-hunt'a uygulandığında gölge oranı 0.433'ten
## 0.974'e fırladı — kadranın tamamı karardı ve oyun okunamaz hâle geldi.
## Oysa night-hunt'ın sorunu gölge eksikliği DEĞİL, IŞIK eksikliğiydi (ışık
## bandı 0.027).
##
## KARAR KURALI (tools/qa/polish.py çıktısına bakarak):
##   gölge < 0.12  → bu aracı uygula, sahne siyah çıpasından yoksun
##   gölge > 0.30  → UYGULAMA. Sorun ters yönde; kahraman/ışık bandını yükselt
##   arada         → zayıf ayarla (guc ≤ 0.40) ve yeniden ölç
##
## Uygulamadan önce ölçüm, uyguladıktan sonra yeniden ölçüm zorunludur.
## Bu araç "her sahneyi güzelleştiren filtre" DEĞİLDİR.
##
## Hazır ayar. Oyunun paletine göre ayrık tonlama yönü değişir.
##
## `tur`:
##   "sicak"  — sıcak paletli gündüz sahneleri (market, bash, dash)
##   "gece"   — gece sahneleri; gölgeler daha derin mora çekilir
##   "masa"   — tepeden bakan masa/tahta oyunları; vinyet daha dar, tane yok
static func kur(parent: Node, tur := "sicak", iki_boyut := false) -> CanvasLayer:
	var g = (load("res://addons/umuty_engine/scripts/frame_grade.gd") as GDScript).new()
	# 2B oyunlarda dünya kanvas katmanındadır; post etki onun ÜSTÜNDE olmalı.
	g.katman = 1 if iki_boyut else -1
	match tur:
		"gece":
			g.guc = 0.74
			g.baslangic = 0.30
			g.golge_tonu = Color(0.05, 0.06, 0.22)
			g.isik_tonu = Color(0.98, 0.90, 0.80)
			g.ton_gucu = 0.20
		"masa":
			# Masa oyununda kadraj zaten tahta ile sınırlı; güçlü vinyet
			# kartların/taşların kenarını yer. Dar ve yumuşak tutulur.
			g.guc = 0.58
			g.baslangic = 0.42
			g.kose_soluk = 0.22
			g.ton_gucu = 0.12
			g.tane = 0.0
		_:
			# ÖLÇÜMLE AYARLANDI: 0.68 güç + 0.34 başlangıç ile gölge bandı 0.434'e
			# fırladı (hedef ~0.22) ve kadran fazla karardı. Vinyet siyah çıpayı
			# kurmalı, sahneyi yutmamalı.
			g.guc = 0.50
			g.baslangic = 0.46
	parent.add_child(g)
	return g

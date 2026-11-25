shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// ═══════════════════════════════════════════════════════════════════════════
// UMUTY — STİLİZE YÜZEY GÖLGELENDİRİCİSİ
// ═══════════════════════════════════════════════════════════════════════════
//
// NEDEN VAR
// ---------
// Bu depodaki altı oyunun her yüzeyi düz `StandardMaterial3D` ile çiziliyordu.
// Ton aralığı, değer yapısı ve kadraj derecelendirmesi düzeltildikten sonra bile
// görüntü "ucuz" kalıyordu — çünkü asıl fark RENKTE değil, YÜZEYİN IŞIĞI NASIL
// KIRDIĞINDA. Düz Lambert gölgelendirme her nesneyi mat plastik gibi gösterir;
// kaç metrik geçerseniz geçin bu değişmez.
//
// Stilize mobil oyunların (Alto's Odyssey, Monument Valley, Sky, Two Dots)
// hiçbirinde sanatçı ordusu yoktur; TUTARLI BİR YÜZEY MODELİ vardır. Bu
// gölgelendirici o modeli kurar ve tek bir yerden bütün oyuna uygular.
//
// BEŞ KATMAN
// ----------
// 1. TOON RAMPASI — ışık sürekli değil BASAMAKLI düşer. Elle boyanmış hissi
//    buradan gelir; gerçekçi degrade "render" gibi, basamaklı gölge "illüstrasyon"
//    gibi okur. Basamak sayısı ve yumuşaklığı ayarlanabilir; 2–3 basamak mobilde
//    en okunaklısıdır.
//
// 2. GÖLGE RENGİ AYRI SEÇİLİR — gerçek hayatta gölge, nesnenin renginin koyusu
//    değildir; gökyüzünden gelen mavi dolgu ışığıyla SOĞUR. Gölgeyi ayrı bir
//    tonla boyamak, tek başına bile sahneyi "yönetilmiş" gösterir. Amatör
//    render ile sanat yönü arasındaki en görünür fark budur.
//
// 3. KENAR IŞIĞI (rim/fresnel) — nesnenin siluetini arka plandan ayırır. Mobil
//    ekranda küçük görünen nesnelerin okunmasını sağlayan en ucuz numara.
//    Kamera yönüne dik yüzeylerde parlar.
//
// 4. BANTLI SPECULAR — parlaklık da basamaklı. Sürekli specular "ıslak plastik"
//    okur; tek keskin vurgu ise elle çizilmiş parlama gibi durur.
//
// 5. GÖKYÜZÜ YANSIMASI (hemisferik ambient) — yukarı bakan yüzeyler gök rengini,
//    aşağı bakanlar zemin rengini alır. Bu, ortam ışığını düz gri bir katkı
//    olmaktan çıkarıp MEKÂNA ait bir şey yapar. Tek satırlık maliyeti vardır,
//    etkisi büyüktür.
//
// PERFORMANS: hepsi piksel başına birkaç çarpma. `gl_compatibility` işleyicisinde
// çalışır, doku örneklemesi eklemez. Kare bütçesi bu projede öncelik değil ama
// yine de mobil dostu tutuldu.

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, hint_default_white;
uniform vec2 uv_scale = vec2(1.0, 1.0);

// ── PALET RAMPASI (2026-10-22) ──────────────────────────────────────────────
//
// NEDEN: bu gölgelendirici rengin IŞIĞA TEPKİSİNİ düzeltiyordu ama RENGİN
// KENDİSİNİ düzeltmiyordu. "Hangi renk" kararını hâlâ indirilen Kenney ya da
// Quaternius paketi veriyordu. Ölçülen 904 renk kümesinin ve 705 tek-kullanımlık
// rengin tek yapısal sebebi buydu.
//
// NASIL: kaynak albedo luminansa indirgenir, sonra PAYLAŞILAN tek bir renk
// rampasından yeniden okunur. On dört ayrı paketi tek palete sokmanın
// "baştan üret" dışındaki tek gerçek yolu budur.
//
// VARSAYILAN KAPALI (`palette_mix = 0.0`): bu değişiklik hiçbir sahneyi
// kendiliğinden değiştirmez. Oyun rampayı bağlayıp karışımı açtığında devreye
// girer; böylece önce/sonra karesi ölçülebilir.
uniform sampler2D palette_ramp : source_color, hint_default_white;
uniform float palette_mix : hint_range(0.0, 1.0) = 0.0;
// Luminans eğrisi: 1.0 doğrusal. <1 koyu ucu açar, >1 açık ucu bastırır.
uniform float palette_gamma : hint_range(0.4, 2.5) = 1.0;

// ── NORMAL HARİTA — VARSAYILAN KAPALI ────────────────────────────────────────
//
// NEDEN SONRADAN EKLENDİ: `surface_kit.gd` üç yordamsal normal haritası
// (puruz/granit/cizik) ve pürüzlülük değişimi üretiyor, ama bu gölgelendiricide
// normal girişi YOKTU. `stylize.gd::_convert()` malzemeyi komple
// `ShaderMaterial` ile değiştirdiği için SurfaceKit'in ürettiği her şey —
// normal_texture, normal_scale, roughness_texture, rim, metallic_specular —
// stylize kullanan iki oyunda (bibo-market, bibo-tumble) ekrana HİÇ ulaşmıyordu.
// Bütün bir yardımcı katmanın çıktısı çöpe gidiyordu.
//
// GÜVENLİK: `normal_strength` varsayılanı 0.0, yani normal harita VERİLMEYEN
// hiçbir malzeme etkilenmez. `_convert()` yalnız kaynak malzemede gerçekten
// normal harita varsa bu değerleri geçer. Böylece mevcut görüntü birebir korunur
// ve kazanç yalnız SurfaceKit uygulanmış yüzeylerde ortaya çıkar.
// NOT: `hint_normal` ile `hint_default_transparent` BİRLEŞTİRİLEMEZ —
// Godot 'Redefinition of hint' der, gölgelendirici DERLENMEZ ve sahne
// komple gri yedek malzemeye düşer. (Bir kez yaşandı; içe aktarma
// '0 hata' dediği için fark edilmedi — içe aktarma gölgelendirici
// DERLEMEZ. Doğrulama: godot --quit-after 30 çıktısında SHADER ERROR ara.)
// Bağlanmamış `hint_normal` örnekleyicisinin varsayılanı zaten düz
// normaldir (0.5, 0.5, 1.0), yani ek ipucuna gerek yok.
uniform sampler2D normal_texture : hint_normal;
uniform float normal_strength : hint_range(0.0, 2.0) = 0.0;

// ── TOON RAMPASI ──────────────────────────────────────────────────────────
uniform int toon_steps : hint_range(1, 5) = 3;
// Basamak kenarının yumuşaklığı. 0 = sert kesim (grafik roman), 0.15 = yumuşak.
uniform float toon_softness : hint_range(0.0, 0.4) = 0.06;
// Gölgenin ne kadar koyu olduğu. 1.0 = tam siyah, 0.45 = okunur gölge.
uniform float shadow_depth : hint_range(0.0, 1.0) = 0.45;
// GÖLGE TONU — nesnenin renginin koyusu DEĞİL, ayrı bir soğuk ton.
uniform vec4 shadow_tint : source_color = vec4(0.32, 0.38, 0.62, 1.0);
uniform float shadow_tint_mix : hint_range(0.0, 1.0) = 0.55;

// ── KENAR IŞIĞI ───────────────────────────────────────────────────────────
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float rim_strength : hint_range(0.0, 2.0) = 0.55;
uniform vec4 rim_color : source_color = vec4(1.0, 0.93, 0.80, 1.0);
// Kenar ışığı yalnız IŞIK GÖREN tarafta mı parlasın? Gerçekçi olan budur;
// kapalı olduğunda nesne kendi kendine parlıyormuş gibi durur.
uniform float rim_light_bias : hint_range(0.0, 1.0) = 0.55;

// ── BANTLI SPECULAR ───────────────────────────────────────────────────────
uniform float spec_size : hint_range(0.0, 1.0) = 0.22;
uniform float spec_strength : hint_range(0.0, 2.0) = 0.5;
uniform vec4 spec_color : source_color = vec4(1.0);

// ── GÖKYÜZÜ YANSIMASI ─────────────────────────────────────────────────────
uniform vec4 sky_color : source_color = vec4(0.55, 0.70, 0.95, 1.0);
uniform vec4 ground_color : source_color = vec4(0.30, 0.26, 0.22, 1.0);
uniform float hemi_strength : hint_range(0.0, 1.0) = 0.30;

varying vec3 v_normal_world;

void vertex() {
	UV = UV * uv_scale;
	v_normal_world = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	vec3 base = albedo.rgb * tex.rgb;

	// PALET RAMPASI — luminanstan paylaşılan rampaya yeniden eşleme.
	// Doğrusal-ışık luminansı (Rec.709) kullanılır; algısal parlaklık budur.
	if (palette_mix > 0.001) {
		float lum = clamp(dot(base, vec3(0.2126, 0.7152, 0.0722)), 0.0, 1.0);
		lum = pow(lum, palette_gamma);
		vec3 ramped = texture(palette_ramp, vec2(lum, 0.5)).rgb;
		base = mix(base, ramped, palette_mix);
	}

	// HEMİSFERİK ORTAM: yukarı bakan yüzey göğü, aşağı bakan zemini yansıtır.
	// `v_normal_world.y` -1..1 → 0..1 eşlenir.
	float up = v_normal_world.y * 0.5 + 0.5;
	vec3 hemi = mix(ground_color.rgb, sky_color.rgb, up);
	base = mix(base, base * hemi * 1.7, hemi_strength);

	// NORMAL HARİTA: yalnız güç > 0 iken örneklenir. Godot `NORMAL_MAP`i
	// teğet uzayda bekler ve `NORMAL`i kendisi günceller; `light()` içindeki
	// toon rampası da böylece kabartmayı görür.
	if (normal_strength > 0.001) {
		NORMAL_MAP = texture(normal_texture, UV).rgb;
		NORMAL_MAP_DEPTH = normal_strength;
	}

	ALBEDO = base;
	ROUGHNESS = 1.0;   // ışık modelini tamamen biz sürüyoruz
	SPECULAR = 0.0;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);

	// ── TOON RAMPASI ──────────────────────────────────────────────────────
	// Sürekli `ndl`yi basamaklara böl. `toon_softness` basamak kenarını
	// yumuşatır; 0'da sert kesim, yüksekte gerçekçiye yaklaşır.
	float t = clamp(ndl, 0.0, 1.0);
	float steps = float(toon_steps);
	float quantized = floor(t * steps) / steps;
	float next = quantized + 1.0 / steps;
	float frac_pos = fract(t * steps);
	float soft = smoothstep(0.5 - toon_softness * steps, 0.5 + toon_softness * steps, frac_pos);
	float ramp = mix(quantized, next, soft);
	ramp = clamp(ramp, 0.0, 1.0);

	// GÖLGE TONU: karanlık taraf soğuk bir renge kayar. Sadece koyulaştırmak
	// "kirli" görünür; ton kaydırmak "yönetilmiş" görünür.
	vec3 lit = ALBEDO * LIGHT_COLOR * ATTENUATION;
	vec3 shadowed = ALBEDO * mix(vec3(1.0), shadow_tint.rgb, shadow_tint_mix)
					* (1.0 - shadow_depth);
	vec3 col = mix(shadowed, lit, ramp);

	// ── BANTLI SPECULAR ───────────────────────────────────────────────────
	// Yarı-vektör açısı belli bir eşiği geçerse TEK KESKİN vurgu. Sürekli
	// specular ıslak plastik okur; keskin vurgu elle çizilmiş parlama gibi.
	vec3 h = normalize(VIEW + LIGHT);
	float ndh = max(dot(NORMAL, h), 0.0);
	float spec = smoothstep(1.0 - spec_size - 0.02, 1.0 - spec_size + 0.02,
							pow(ndh, 8.0));
	col += spec_color.rgb * spec * spec_strength * ATTENUATION * ramp;

	// ── KENAR IŞIĞI ───────────────────────────────────────────────────────
	// Kameraya dik yüzeyler parlar. `rim_light_bias` ile ışık gören tarafa
	// ağırlık verilir; yoksa nesne arkadan da parlar ve hayalet gibi durur.
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	float side = mix(1.0, clamp(ndl, 0.0, 1.0), rim_light_bias);
	col += rim_color.rgb * fres * rim_strength * side;

	DIFFUSE_LIGHT += col;
}

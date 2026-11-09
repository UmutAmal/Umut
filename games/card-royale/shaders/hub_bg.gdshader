shader_type canvas_item;
// Card Royale ana menü atmosferi: temalı gök→zemin gradyanı + üst spotlight (başlık/kahraman
// ardında) + hafif kayan ışıltı bandı + ince grain + sinematik vignette. Tema renkleri vec4
// source_color olarak gelir (Color-native → temalar kesin uygulanır).

uniform vec4 top_col : source_color = vec4(0.09, 0.30, 0.19, 1.0);
uniform vec4 bot_col : source_color = vec4(0.03, 0.10, 0.07, 1.0);
uniform vec4 glow_col : source_color = vec4(1.0, 0.85, 0.45, 1.0);

// ── SALON KİMLİĞİ ARTIK HUB'A DA GELİYOR ───────────────────────────────────
//
// ÖLÇÜLEN KUSUR (2026-10-01): `theme_store.style_hub_bg()` altı parametre
// yazıyordu, bu gölgelendiricide ÜÇÜ tanımlıydı. `pattern`, `spot` ve
// `vignette` yazılıyor, Godot sessizce yutuyordu — ne hata ne uyarı.
//
// Bedeli yalnız görsel değil: o işlevin içinde salon ışığını ölçekleyip
// kelepçeleyen ayrıntılı bir ayar var ("Kadife doğrudan taşınsa hub başlığın
// ardını beyaza yıkardı") ve o özenli hesap HİÇBİR YERE gitmiyordu. Aynı
// kusur `felt.gdshader`da da vardı; ikisi de burada kapatıldı.
uniform int pattern : hint_range(0, 7) = 0;   // SALONLAR 0-7 atıyor
uniform float spot : hint_range(0.0, 1.0) = 0.42;
uniform float vignette : hint_range(0.0, 1.0) = 0.55;

float h21(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }

// Salon yüzeyi — hub'da felt'ten DAHA HAFİF uygulanır: burada okunması
// gereken şey başlık ve kart yelpazesi, masa değil.
float h22(vec2 p) {
	vec2 i = floor(p);
	vec2 fp = fract(p);
	fp = fp * fp * (3.0 - 2.0 * fp);
	float a = h21(i);
	float b = h21(i + vec2(1.0, 0.0));
	float c = h21(i + vec2(0.0, 1.0));
	float d2 = h21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, fp.x), mix(c, d2, fp.x), fp.y);
}

float salon_yuzey(vec2 px, int kind) {
	if (kind == 1) {
		float a = sin(px.x * 0.85) * sin(px.y * 0.85);
		return a * 0.6 + (h22(px * 0.5) - 0.5) * 0.5;
	}
	if (kind == 2) {
		float warp = h22(vec2(px.x * 0.012, px.y * 0.05)) * 6.0;
		float grain = sin(px.y * 0.22 + warp);
		return grain * 0.55 + (h22(px * 0.9) - 0.5) * 0.25;   // cila parlaması
	}
	if (kind == 3) { return (h22(vec2(px.x * 2.6, px.y * 0.08)) - 0.5) * 1.6; }
	if (kind == 4) { return (abs(sin((h22(px * 0.011) * 2.0 + h22(px * 0.035)) * 3.14159)) - 0.5) * 0.9; }
	if (kind == 5) { return (h22(px * 0.05) - 0.5) * 1.1 + (h22(px * 0.9) - 0.5) * 0.35; }
	// 6 ve 7 — KARDEŞ GÖLGELENDİRİCİYLE BİRLİKTE EKLENDİ (2026-10-23).
	// `felt.gdshader` sekiz dal taşırken burası altıda kalsaydı Kadife Gece ve
	// Neon Cam salonları MASADA görünür, ANA MENÜDE görünmezdi — aynı salon iki
	// ekranda iki farklı yüzey.
	if (kind == 6) {
		float sweep = h22(vec2(px.x * 0.085, px.y * 0.006));
		float fibre = h22(vec2(px.x * 1.60, px.y * 0.06));
		return (sweep - 0.5) * 1.30 + (fibre - 0.5) * 0.10;
	}
	if (kind == 7) {
		vec2 g = abs(fract(px / 22.0) - 0.5);
		return (1.0 - smoothstep(0.30, 0.48, max(g.x, g.y))) * 1.60 - 0.67
			+ sin((px.x + px.y) * 0.010) * 0.18;
	}
	return (h22(px * 1.7) - 0.5) * 1.0;
}


void fragment() {
	vec2 uv = UV;
	vec3 col = mix(top_col.rgb, bot_col.rgb, smoothstep(-0.15, 1.12, uv.y));
	// üst spotlight (başlık + kahraman kart yelpazesi ardında)
	float d = distance(uv * vec2(1.0, 1.25), vec2(0.5, 0.30) * vec2(1.0, 1.25));
	col += glow_col.rgb * (1.0 - smoothstep(0.0, 0.52, d)) * spot;
	// yavaş kayan ışıltı bandı (yaşam hissi, çok hafif)
	float band = sin(uv.y * 5.0 - TIME * 0.22) * 0.5 + 0.5;
	col += glow_col.rgb * band * 0.014;
	// ince grain
	col += (h21(floor(uv * vec2(340.0, 600.0))) - 0.5) * 0.018;
	// salon yüzeyi — felt'teki 0,16'nın yarısı: hub'da masa değil başlık okunur
	col *= 1.0 + salon_yuzey(FRAGCOORD.xy, pattern) * 0.08;
	// sinematik vignette
	col *= 1.0 - smoothstep(0.42, 1.12, distance(uv, vec2(0.5, 0.5))) * vignette;
	COLOR = vec4(col, 1.0);
}

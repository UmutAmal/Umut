shader_type canvas_item;
// MOZAİK SUDOKU — GECE DUVARI
//
// Oyunun adı "Mozaik" ve ekranın arkası düz siyahtı: oyun ölü görünüyordu.
// Bu gölgelendirici arkaya bir DUVAR koyar — çini panonun asıldığı, loş
// aydınlatılmış bir yüzey. Üç katman, hepsi döngüsüz (telefon için ucuz):
//
//   1. derin gradyan        — yukarıda çamgöbeği-indigo, aşağıda neredeyse siyah
//   2. pano ışığı           — tahtanın arkasında yumuşak sıcak havuz
//   3. duvar mozaiği hayali — çok soluk, yavaş kayan büyük kare örgü
//   4. toz                  — seyrek, yukarı süzülen zerreler
//   5. vinyet               — bakışı tahtaya çeker
//
// aurora-2048'in şerit gölgelendiricisiyle AYNI TEKNİK, AYRI DİL: orada gök
// kuşağı, burada taş duvar. Zanaat ortak, kimlik ayrı.

uniform vec3 ust_renk : source_color = vec3(0.043, 0.098, 0.110);
uniform vec3 alt_renk : source_color = vec3(0.020, 0.039, 0.047);
uniform vec3 isik_renk : source_color = vec3(0.090, 0.290, 0.275);
uniform vec3 toz_renk : source_color = vec3(0.60, 0.92, 0.88);
uniform float isik_y = 0.46;      // pano ışığının merkezi
uniform float hiz = 0.05;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.13, 289.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME * hiz;

	// 1 — derin gradyan
	vec3 col = mix(ust_renk, alt_renk, smoothstep(0.0, 1.0, uv.y));

	// 2 — pano ışığı: tahtanın arkasında duran yumuşak havuz
	float d = distance(uv * vec2(1.0, 1.35), vec2(0.5, isik_y * 1.35));
	col += isik_renk * exp(-d * d * 7.0) * 0.85;

	// 3 — duvar mozaiği hayali. Düz çizgi değil: derzler hafif kırık, çünkü
	//     mozaik düzgün ızgara değildir — kırıklık kimliğin kendisi.
	vec2 g = uv * vec2(9.0, 14.0) + vec2(sin(uv.y * 3.1 + t) * 0.06, t * 0.12);
	vec2 f = abs(fract(g) - 0.5);
	float derz = smoothstep(0.47, 0.5, max(f.x, f.y));
	col += vec3(0.055, 0.105, 0.100) * derz * (0.55 + 0.45 * smoothstep(1.0, 0.1, uv.y));

	// 4 — toz: yukarı süzülen zerreler, her biri kendi fazında parlıyor
	vec2 sp = floor((uv + vec2(0.0, -t * 0.28)) * vec2(90.0, 160.0));
	float sh = hash(sp);
	float zerre = step(0.9965, sh);
	float titre = 0.45 + 0.55 * sin(TIME * 1.7 + sh * 40.0);
	col += toz_renk * zerre * titre * 0.5;

	// 5 — vinyet
	float vig = distance(uv, vec2(0.5, isik_y));
	col *= 1.0 - vig * 0.62;

	COLOR = vec4(col, 1.0);
}

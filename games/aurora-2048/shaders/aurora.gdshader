shader_type canvas_item;
// Flowing aurora over a deep indigo night. Cheap enough for mobile:
// a few layered sine "ribbons" + soft vignette + faint star hash. No loops.

uniform vec3 top_col : source_color = vec3(0.055, 0.045, 0.150);
uniform vec3 bottom_col : source_color = vec3(0.020, 0.020, 0.055);
uniform vec3 aur_a : source_color = vec3(0.38, 0.16, 0.72);
uniform vec3 aur_b : source_color = vec3(0.10, 0.48, 0.78);
uniform vec3 aur_c : source_color = vec3(0.72, 0.22, 0.58);
uniform float speed = 0.14;

float ribbon(vec2 uv, float y, float t, float freq, float amp, float thick) {
	float w = sin(uv.x * freq + t) * amp + sin(uv.x * freq * 1.7 + t * 1.3) * amp * 0.5;
	float d = abs(uv.y - (y + w));
	return smoothstep(thick, 0.0, d);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.13, 289.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	vec3 col = mix(top_col, bottom_col, uv.y);
	float t = TIME * speed;

	col += aur_a * ribbon(uv, 0.34, t, 6.0, 0.045, 0.17) * 0.55;
	col += aur_b * ribbon(uv, 0.52, t * 1.15 + 2.0, 5.0, 0.055, 0.19) * 0.48;
	col += aur_c * ribbon(uv, 0.70, t * 0.8 + 4.0, 7.0, 0.038, 0.15) * 0.42;

	// faint drifting stars in the upper sky, each twinkling on its own phase
	vec2 sp = floor((uv + vec2(t * 0.01, 0.0)) * 220.0);
	float sh = hash(sp);
	float star = step(0.995, sh) * smoothstep(0.55, 0.0, uv.y);
	float twinkle = 0.45 + 0.55 * sin(TIME * 2.1 + sh * 40.0);
	col += vec3(star) * (0.30 + 0.55 * twinkle);

	// soft vignette to frame the board
	float vig = distance(uv, vec2(0.5, 0.44));
	col *= 1.0 - vig * 0.55;

	COLOR = vec4(col, 1.0);
}

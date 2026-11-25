shader_type canvas_item;
// Frosted-glass jewel tile: rounded-rect body with a vertical gemstone gradient,
// glossy top highlight, inner rim light, and a soft colored outer glow (halo).
// Drawn on a ColorRect sized (cell + 2*pad) so the halo can spill past the body.

uniform vec2 rect_size = vec2(180.0, 180.0);
uniform float corner = 22.0;
uniform float pad = 22.0;
uniform vec4 color_a : source_color = vec4(0.48, 0.43, 0.94, 1.0);
uniform vec4 color_b : source_color = vec4(0.36, 0.31, 0.84, 1.0);
uniform vec4 rim : source_color = vec4(0.62, 0.55, 1.0, 1.0);
uniform vec4 glow : source_color = vec4(0.62, 0.55, 1.0, 0.5);
uniform float phase = 0.0;   // per-tile offset so glints sweep as a wave
uniform float crown = 0.0;   // 1.0 = target-tier jewel: breathes + brighter halo

float rrect(vec2 p, vec2 half_size, float r) {
	vec2 d = abs(p) - (half_size - vec2(r));
	return length(max(d, vec2(0.0))) - r;
}

void fragment() {
	vec2 px = UV * rect_size;
	vec2 center = rect_size * 0.5;
	vec2 p = px - center;
	vec2 body_half = center - vec2(pad);
	float d = rrect(p, body_half, corner);        // <0 inside the tile body

	float aa = 1.5;
	float body = 1.0 - smoothstep(-aa, aa, d);

	// vertical gemstone gradient across the body
	float gy = clamp((px.y - pad) / max(1.0, rect_size.y - pad * 2.0), 0.0, 1.0);
	vec3 col = mix(color_a.rgb, color_b.rgb, gy);

	// glossy top sheen
	col += smoothstep(0.42, 0.0, gy) * 0.20;

	// slow diagonal glass glint; per-tile phase turns it into a wave across the board.
	// crown tiles glint harder — the sweep reads as a jewel catching light.
	float m = fract((UV.x + UV.y) * 0.5 - TIME * 0.16 + phase);
	col += exp(-pow((m - 0.5) * 9.0, 2.0)) * (0.13 + crown * 0.16);

	// crown tiles breathe: a soft pulsing wash that makes the goal jewel feel earned
	float pulse = 0.5 + 0.5 * sin(TIME * 3.0 + phase * 6.283);
	col += rim.rgb * crown * pulse * 0.22;

	// inner rim light hugging the border
	float inner = clamp(smoothstep(0.0, 7.0, -d) - smoothstep(7.0, 15.0, -d), 0.0, 1.0);
	col += rim.rgb * inner * (0.40 + crown * 0.30);

	// soft outer glow outside the body — brighter + pulsing for crown tiles
	float halo = clamp(1.0 - smoothstep(0.0, pad, d), 0.0, 1.0);
	float halo_a = halo * glow.a * (1.0 - body) * (1.0 + crown * (0.5 + pulse * 0.5));

	vec3 out_rgb = mix(glow.rgb, col, body);
	float out_a = clamp(max(body, halo_a), 0.0, 1.0);
	COLOR = vec4(out_rgb, out_a);
}

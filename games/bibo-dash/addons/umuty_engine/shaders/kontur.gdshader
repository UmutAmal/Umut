// KONTUR GEÇİŞİ — ters yüz büyütme (inverted hull outline).
//
// NEDEN VAR
// =========
// bibo-market'in figür-zemini bugün SALT PARLAKLIK farkına dayanıyor:
// tahta ekranda 0,04–0,08, eşyalar 0,37–0,87. Bu "gece dükkânı, eşyalar
// parlar" mantığı ve kendi içinde tutarlı — ama rakip bandı (%59 açık)
// AYDINLIK zemin istiyor ve o zaman parlaklık farkı tek başına 3:1'i
// tutturamaz (açık tahta 0,82 · eşya 0,45 → 1,74:1).
//
// Aydınlık zeminde okunurluğu KONTUR taşır. WCAG 1.4.11 bunu açıkça kabul
// eder: bir bileşen görsel sınırıyla da kontrast şartını karşılayabilir.
// Travel Town, Royal Match ve Gossip Harbor'ın tamamı bunu kullanır.
//
// YÖNTEM
// ======
// Ters yüz (inverted hull): nesne normal yönünde büyütülüp ÖN yüzleri
// atılarak ikinci bir geçişte çizilir; geriye yalnız dış kenar kalır.
// Godot'ta `next_pass` ile uygulanır — ANA MALZEMEYE DOKUNULMAZ, bu yüzden
// `StandardMaterial3D` bekleyen sistemleri körleştirmez (depo dersi).
//
// GL Compatibility'de çalışır: yalnız vertex kaydırma + cull_front gerekir.
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled, depth_draw_opaque;

// Kalınlık DÜNYA birimindedir, piksel değil — küçük eşya ile büyük prop
// aynı kalınlıkta kontur alsın diye. Perspektifte uzaktaki incelir.
uniform float kalinlik : hint_range(0.0, 0.08) = 0.012;
uniform vec4 renk : source_color = vec4(0.12, 0.09, 0.07, 1.0);
// Ortografik kamerada mesafe ölçeklemesi gereksiz; açıkken perspektifte
// kontur uzakta incelmez (sabit dünya kalınlığı).
uniform bool mesafeye_gore = false;

void vertex() {
	float k = kalinlik;
	if (mesafeye_gore) {
		vec4 gorus = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		k *= clamp(-gorus.z * 0.06, 0.6, 2.2);
	}
	VERTEX += normalize(NORMAL) * k;
}

void fragment() {
	ALBEDO = renk.rgb;
	ALPHA = renk.a;
}

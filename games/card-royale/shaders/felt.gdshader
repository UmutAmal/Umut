shader_type canvas_item;
// Casino felt: dikey gradyan + spot ışık + vinyet + SALON YÜZEYİ.
//
// ═══════════════════════════════════════════════════════════════════════════
// NEDEN YÜZEY DESENİ EKLENDİ — BÜTÜN BİR İLERLEME EKSENİ ÇİZİLMİYORDU
// ═══════════════════════════════════════════════════════════════════════════
//
// ÖLÇÜLEN KUSUR (2026-10-01): `theme_store.style_felt()` şu üç parametreyi
// yazıyordu — `pattern`, `spot`, `vignette` — ve bu gölgelendiricide O
// UNIFORM'LARIN HİÇBİRİ YOKTU. `ShaderMaterial.set_shader_parameter` olmayan
// bir uniform'a yazınca SESSİZCE hiçbir şey yapmaz: ne hata, ne uyarı.
//
// Sonuç: altı salonun yüzey kimliği (Klasik · Dokuma Loca · Cilalı Ahşap ·
// Fırçalı Metal · Mermer Kule · Deri Kulüp) ekranda hiç yoktu; salonlar
// yalnız RENKLE ayrılıyordu. Salon başına ışık kurulumu (spot 0,05–0,16,
// vinyet 0,24–0,55) da ölüydü — her masa koda gömülü 0,07/0,42 ile çiziliyordu.
// Veri altı farklı masa tanımlıyor, oyuncu bir tane görüyordu.
// `theme_store.gd`in kendi başlığı bu ekseni anlatıyor; uygulaması eksikti.
//
// ÖLÇEK FRAGCOORD İLE: UV kullanmak deseni en-boy oranına göre esnetir ve
// aynı masa telefonda/tablette farklı sıklıkta görünür. Piksel koordinatı
// deseni cihazdan bağımsız sabit tutar.

uniform vec3 top_col : source_color = vec3(0.09, 0.30, 0.19);
uniform vec3 bot_col : source_color = vec3(0.03, 0.14, 0.09);
uniform vec2 light_at = vec2(0.5, 0.30);
// hint_range 0–7: SALONLAR sekiz yüzey atıyor. 0–5 ile bırakmak düzenleyicide
// kelepçeliyor ve eksik dalı gizliyordu.
uniform int pattern : hint_range(0, 7) = 0;
uniform float spot : hint_range(0.0, 0.4) = 0.07;
uniform float vignette : hint_range(0.0, 0.8) = 0.42;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// Yumuşatılmış gürültü — tek örnek yerine dört köşe karışımı, bant oluşmaz.
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Salon yüzeyi — dönen değer [-1, 1] aralığında bir AYDINLIK SAPMASI.
// Renk taşımaz: salonun kendi paleti korunur, yalnız yüzey hissi eklenir.
float surface(vec2 px, int kind) {
	if (kind == 1) {
		// DOKUMA: çapraz iplik — iki yönde ince tarama, kesişimde düğüm.
		float a = sin(px.x * 0.85) * sin(px.y * 0.85);
		return a * 0.6 + (vnoise(px * 0.5) - 0.5) * 0.5;
	}
	if (kind == 2) {
		// CİLALI AHŞAP: yatay damar; gürültüyle bükülmüş çizgiler + cila parlaması.
		float warp = vnoise(vec2(px.x * 0.012, px.y * 0.05)) * 6.0;
		float grain = sin(px.y * 0.22 + warp);
		return grain * 0.55 + (vnoise(px * 0.9) - 0.5) * 0.25;
	}
	if (kind == 3) {
		// FIRÇALI METAL: yalnız YATAY yönde yüksek frekans — anizotropik iz.
		return (vnoise(vec2(px.x * 2.6, px.y * 0.08)) - 0.5) * 1.6;
	}
	if (kind == 4) {
		// MERMER: düşük frekanslı damar; iki ölçek üst üste, keskin uçlu.
		float v = vnoise(px * 0.011) * 2.0 + vnoise(px * 0.035);
		return (abs(sin(v * 3.14159)) - 0.5) * 0.9;
	}
	if (kind == 5) {
		// DERİ: hücresel lekeler — iri gürültü üstüne ince gözenek.
		float cell = vnoise(px * 0.05);
		float pore = vnoise(px * 0.9);
		return (cell - 0.5) * 1.1 + (pore - 0.5) * 0.35;
	}
	// ── 6 ve 7: ÖLÇÜLEN KUSUR (2026-10-23) ────────────────────────────────
	// `SALONLAR` sekiz salon tanımlıyor ve `yuzey` alanına 0–7 yazıyor, ama bu
	// fonksiyonda yalnız 0–5 dalı vardı. 6 ve 7 sessizce SON return'e, yani
	// varsayılan çuhaya düşüyordu. Düşen iki salon kataloğun EN ÜST iki ödülü:
	// Kadife Gece (rozet 68) ve Neon Cam (rozet 90). Rozet 90'a kadar oynayan
	// oyuncu, başlangıç salonuyla aynı masayı görüyordu.
	//
	// Bir üst katmanda aynı kusur 2026-10-01'de yakalanmıştı: `set_shader_
	// parameter` OLMAYAN bir uniform'a yazınca sessizce hiçbir şey yapmıyordu.
	// Burada uniform var, değer geliyor — eksik olan DAL. Aynı sessizlik.
	//
	// İki yeni imza, mevcut altıyla çakışmayacak biçimde seçildi (sistemin
	// ayırt edici iki ölçütü YÖN ve DÜZENLİLİK): kadife DİKEY yönlü +
	// düzensiz, neon cam ise DÜZENLİ ızgara + keskin kenar. Altı yüzeyin
	// hiçbiri bu iki kutuda değildi.
	// ⚠ İKİSİNİN DE SAYILARI SÜPÜRMEYLE SEÇİLDİ, GÖZLE DEĞİL. İlk yazdığım
	// değerler sistemin KENDİ iki ölçütünde çakışıyordu: kadife YATAY çıkıyordu
	// (ahşapla aynı çeyrek) ve neon cam mermere en yakın çiftti. Desen
	// matematiği Python'a port edilip 32 aday ölçüldü; aşağıdakiler mevcut altı
	// yüzeye en uzak olanlar. Mevcut altılının kendi en yakın çifti
	// (Çuha ↔ Metal) 0,92 uzaklıkta; bu ikisi 1,76 ve 1,10.
	if (kind == 6) {
		// KADİFE: EZİK KADİFE — geniş, yumuşak, DİKEY bantlar.
		//
		// ⚠ İKİ TUR SÜRDÜ VE BİRİNCİSİNİ GÖZ REDDETTİ. İlk ölçülen değer
		// (0,30 / 1,80) ayırt edicilik ölçütünü 1,76 ile GEÇİYORDU ama kareye
		// bakınca fırçalı metalden ayırt edilemiyordu: ikisi de ince dikey
		// çizgi. Ölçüt "yumuşaklığı" (std 0,245 ↔ 0,341) ödüllendiriyor, göz
		// DESEN GENİŞLİĞİNİ görüyor. Bu depodaki kural burada da geçerli:
		// ölçüt yeşil yanıyor diye sanat kararı verilmez.
		//
		// İkinci tur geniş-leke bandında süpürüldü (16 aday) ve adaylar metal
		// ile derinin yanında ÇİZİLİP bakıldı. Seçilen: x'te 0,085 (≈22 bant),
		// y'de 0,006 (neredeyse hiç değişim) → uzun dikey ezikler. Mesafe 1,12;
		// mevcut altılının kendi en yakın çifti 0,92.
		float sweep = vnoise(vec2(px.x * 0.085, px.y * 0.006));
		float fibre = vnoise(vec2(px.x * 1.60, px.y * 0.06));
		return (sweep - 0.5) * 1.30 + (fibre - 0.5) * 0.10;
	}
	if (kind == 7) {
		// NEON CAM: panel ızgarası. Birleşim çizgileri KESKİN (dar smoothstep),
		// aralardaki cam neredeyse düz; tek yumuşak bileşen diyagonal yansıma.
		// Ayırt edici imza KESKİNLİK: std 0,658 — setin en yükseği, ikincisi
		// ahşap 0,383. 22 piksel periyot 720 px genişlikte ~33 panel demek;
		// 16 px ölçümde biraz daha uzaktı ama milimetrik kareli kâğıt gibi
		// görünüyordu.
		vec2 g = abs(fract(px / 22.0) - 0.5);
		float line = 1.0 - smoothstep(0.30, 0.48, max(g.x, g.y));
		float sheen = sin((px.x + px.y) * 0.010) * 0.18;
		return line * 1.60 - 0.67 + sheen;
	}
	// 0 — KLASİK ÇUHA: desen değil TÜY. Çok ince, çok düşük genlikli gürültü.
	// Varsayılan salon "desensiz" olmalı (desenler ilerleme ödülü) ama DÜZ
	// YEŞİL DİKDÖRTGEN de olmamalı: çuha dokusu masayı kumaş yapar, kimliğini
	// değiştirmeden. İlk izlenim oyunun en düz hâli olmamalı.
	return (vnoise(px * 1.7) - 0.5) * 1.0;
}

void fragment() {
	vec2 uv = UV;
	vec3 col = mix(top_col, bot_col, uv.y);
	col += (1.0 - smoothstep(0.0, 0.85, distance(uv, light_at))) * spot;
	// Yüzey sapması aydınlığa uygulanır, renge değil — palet bozulmaz.
	// ── GENLİK ÖLÇÜMLE SEÇİLDİ ──────────────────────────────────────────────
	// İlk değer 0,055 idi ve EKRANDA HİÇ GÖRÜNMEDİ. Ölçüldü: keçe bölgesinin
	// yerel standart sapması 5,201 → 5,205, yani **+%0,1**. Sebep aritmetik:
	// çuha sapması ±0,225 × 0,055 ≈ ±0,012 ve zemin 38/255 parlaklıkta —
	// sapma 8 bit nicemlemenin ALTINDA kalıyor, hiçbir piksel değişmiyor.
	// Bir dokuyu "ince olsun" diye kısmak, görünmez yapmakla aynı şey değildir;
	// görünürlük sınırı ölçülmeden seçilen genlik kör bir tahmindir.
	col *= 1.0 + surface(FRAGCOORD.xy, pattern) * 0.16;
	col *= 1.0 - distance(uv, vec2(0.5, 0.5)) * vignette;
	COLOR = vec4(col, 1.0);
}

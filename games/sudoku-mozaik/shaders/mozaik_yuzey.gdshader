shader_type canvas_item;
// MOZAİK SUDOKU — ÇİNİ PANO YÜZEYİ
//
// NEDEN TEK GÖLGELENDİRİCİ, 81–256 DÜĞÜM DEĞİL
// Her hücreye bir `ColorRect` + malzeme koymak 81 (16×16'da 256) düğüm ve o
// kadar çizim çağrısı demek; bütçe 150. Panonun TAMAMI — dış gölge, kenar
// pervazı, derz, kabartma sırlı karo, oyuk boş hücre, vurgu, seçim halkası —
// TEK çağrıda burada çiziliyor. Üstüne `_draw()` yalnız rakamları, kalem
// işaretlerini, bölge sınırlarını ve varyant süslemelerini koyuyor.
//
// Hücre durumları küçük bir NxN dokudan okunuyor; tahta değişince yalnız o
// doku güncelleniyor (81 piksel), gölgelendirici değişmiyor.
//
// DURUM DOKUSU KANALLARI (nearest filtre, NxN):
//   R  0.00 boş · 0.33 verilmiş · 0.66 oyuncu · 1.00 çakışan
//   G  vurgu: 0.0 yok · 0.5 aynı satır/sütun/bölge · 1.0 seçili
//   B  aynı rakam vurgusu (0..1)
//   A  grup süpürme parlaması (0..1)

uniform sampler2D durum : filter_nearest, repeat_disable;
uniform float n = 9.0;

// Pano ve ızgaranın bu dikdörtgen içindeki yeri (UV). Dışta kalan şerit
// GÖLGEDİR — gölge dikdörtgenin dışına taşamayacağı için pay orada bırakılır.
uniform vec2 pano_min = vec2(0.06, 0.06);
uniform vec2 pano_boy = vec2(0.88, 0.88);
uniform vec2 izgara_min = vec2(0.10, 0.10);
uniform vec2 izgara_boy = vec2(0.80, 0.80);

// ── PANO (YATAK) VE KARO AYRI RENKLERDİR — VE BU BİR DÜZELTMEDİR ────────
// İlk yazımda karo rengi panodan türetiliyordu (`pano_ust + 0.050`). Sonuç
// ekranda şuydu: pano, derz ve karo birbirinden yüzde birkaç farklıydı ve
// tahta TEK BİR BEYAZ LEVHA gibi okunuyordu — mozaik yok, kabartma yok.
// Kareye bakmadan görülmedi, çünkü ölçülen şey okunurluktu ve okunurluk
// zaten tamamdı (bkz. `umuty-gorsel-malzeme-kapisi`).
//
// Artık YATAK (pano gövdesi + derz) orta-koyu, KARO açık: çini karolar koyu
// harca gömülüdür. Değer bandı kararı BOZULMADI — `assets/palet.tres`
// "orta" bandı seçerken "koyu gecede duran AYDINLIK TAHTA" diyor; tahta
// hâlâ aydınlık, çünkü alanın çoğunu karolar ve oyuklar kaplıyor. Değişen
// şey tahtanın İÇ değer aralığı.
uniform vec3 pano_ust : source_color = vec3(0.560, 0.590, 0.605);
uniform vec3 pano_alt : source_color = vec3(0.455, 0.485, 0.500);
uniform vec3 karo_ust : source_color = vec3(0.900, 0.918, 0.930);
uniform vec3 karo_alt : source_color = vec3(0.775, 0.805, 0.825);
uniform vec3 derz_renk : source_color = vec3(0.372, 0.402, 0.422);
uniform vec3 oyuk_renk : source_color = vec3(0.700, 0.730, 0.752);
uniform vec3 aksan : source_color = vec3(0.184, 0.710, 0.659);
uniform vec3 tehlike : source_color = vec3(0.886, 0.341, 0.298);
uniform vec3 basari : source_color = vec3(0.310, 0.705, 0.467);
uniform float hucre_px = 100.0;
uniform float koseler = 0.035;     // pano köşe yarıçapı (UV)

// ── İKİ KİP: OYUN TAHTASI (0) · SALON KAROSU (1) ─────────────────────────
// Salon duvarındaki on iki karo, oyun tahtasıyla AYNI malzemeden olmalı —
// yoksa menü ve oyun iki ayrı oyun gibi görünür (ilk hâlinde tam olarak
// öyleydi: tahta çini pano, salon düz dikdörtgen). Tek fark, salonda
// B ve A kanallarının BÖLGE SINIRINI taşıması: orada "aynı rakam" ve
// "grup süpürmesi" diye bir şey yok, ama jigsaw'ın düzensiz bölgeleri
// karoda da okunmak zorunda.
//   kip 0 → B = aynı rakam vurgusu · A = grup süpürmesi
//   kip 1 → B = sağ kenar bölge sınırı · A = alt kenar bölge sınırı
uniform int kip = 0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float rkare(vec2 p, vec2 yari, float r) {
	vec2 d = abs(p) - (yari - vec2(r));
	return length(max(d, vec2(0.0))) - r;
}

void fragment() {
	// ⚠ `fragment()` İÇİNDE `return` YASAK (Godot: "Using 'return' in the
	// 'fragment' processor function is incorrect"). İlk yazım erken çıkışla
	// kurulmuştu; gölgelendirici DERLENMEDİ ve motor sessizce düz beyaz bir
	// dikdörtgen çizdi — ekranda tahta bembeyaz bir levha oldu. Akış bu
	// yüzden dallarla kuruluyor.
	vec2 uv = UV;

	// ── PANO SİLUETİ VE DIŞ GÖLGE ────────────────────────────────────────
	vec2 pm = pano_min + pano_boy * 0.5;
	vec2 pyari = pano_boy * 0.5;
	float dp = rkare(uv - pm, pyari, koseler);
	float aa = max(1.4 / max(hucre_px * n, 1.0), 0.0012);
	float pano = 1.0 - smoothstep(-aa, aa, dp);

	// Gölge panonun biraz aşağısına düşer — ışık yukarıdan.
	float dg = rkare(uv - pm - vec2(0.0, 0.012), pyari, koseler);
	float golge = clamp(1.0 - smoothstep(0.0, 0.055, dg), 0.0, 1.0);
	golge = pow(golge, 1.7) * 0.55;

	vec3 col = vec3(0.0);
	float alfa = golge * (1.0 - pano);

	if (pano > 0.004) {
		// ── PANO GÖVDESİ ─────────────────────────────────────────────────
		float py = clamp((uv.y - pano_min.y) / max(pano_boy.y, 1e-5), 0.0, 1.0);
		col = mix(pano_ust, pano_alt, smoothstep(0.0, 1.0, py));
		col += (hash(floor(uv * 640.0)) - 0.5) * 0.015;      // ince kum dokusu
		// üst kenarda pervaz ışığı — panonun kalınlığı buradan okunuyor
		float pervaz = clamp(smoothstep(0.0, 0.006, -dp) - smoothstep(0.006, 0.016, -dp), 0.0, 1.0);
		col += vec3(1.0) * pervaz * 0.30;
		alfa = max(pano, golge);

		// ── IZGARA ───────────────────────────────────────────────────────
		vec2 guv = (uv - izgara_min) / izgara_boy;
		if (guv.x >= 0.0 && guv.x <= 1.0 && guv.y >= 0.0 && guv.y <= 1.0) {
			vec2 hucre_uv = guv * n;
			vec2 hid = floor(hucre_uv);
			vec2 ic = fract(hucre_uv);
			vec4 st = texture(durum, (hid + 0.5) / n);

			float tur = st.r;
			float vurgu = st.g;
			float ayni = st.b;
			float supurme = st.a;

			// ⚠ PAY TÜRE GÖRE DEĞİŞİR. Eşit payla boş yuva ile oturmuş karo
			// ekranda AYNI şey gibi görünüyordu (kareye bakınca görüldü;
			// hiçbir kapı bunu ölçmüyor). Boş yuva daha içeri çekilince
			// etrafındaki harç kalınlaşır ve hücre bir DELİK gibi okunur.
			float pay = tur < 0.16 ? 0.118 : 0.070;
			vec2 p = ic - 0.5;
			float d = rkare(p, vec2(0.5 - pay), 0.12);
			float caa = 1.6 / max(hucre_px, 1.0);
			float govde = 1.0 - smoothstep(-caa, caa, d);

			// DERZ: karo dışı koyulaşır, üstte karonun gölgesi — karolar
			// harca GÖMÜLÜDÜR. Karışım 0,52 → 0,90: eski değerde derz
			// yataktan ayırt edilemiyor, mozaik tek levha gibi okunuyordu.
			float derz = 1.0 - govde;
			col = mix(col, derz_renk, derz * 0.90);
			col -= vec3(derz * smoothstep(0.52, 0.12, ic.y) * 0.090);

			if (tur < 0.16) {
				// BOŞ HÜCRE: oyuk — karonun henüz konmadığı yuva.
				// ⚠ BOŞ/DOLU AYRIMI DEĞERDE DEĞİL DERİNLİKTE. Oyuğu
				// koyulaştırarak ayırmak HESAPLANDI: %26 koyulukta kalem
				// işaretinin kontrastı 3,0:1'e düşüyor (eşik 4,5:1). Oyuk bu
				// yüzden açık kalır; farkı gölge veriyor — üstten gölge,
				// alttan sıçrama ışığı, kenarda iç gölge, sır YOK.
				vec3 oyuk = oyuk_renk;
				// ⚠ GÖLGE KENARDA, ORTADA DEĞİL. Oyuğun ortası kalem
				// işaretlerinin zeminidir; oraya gölge koymak kontrastı
				// düşürür (hesaplandı: %20 gölgede 2,65:1). Derinliği üst
				// dudaktaki gölge ile alt dudaktaki ışık veriyor.
				oyuk -= vec3(smoothstep(0.17, 0.0, ic.y) * 0.185);
				oyuk += vec3(smoothstep(0.87, 1.0, ic.y) * 0.085);
				float ic_golge = clamp(smoothstep(0.0, 0.050, -d)
					- smoothstep(0.050, 0.13, -d), 0.0, 1.0);
				oyuk -= vec3(ic_golge * 0.075 * smoothstep(0.75, 0.05, ic.y));
				col = mix(col, oyuk, govde);
			} else {
				// DOLU HÜCRE: sırlı karo — düşey sır gradyanı, üst parlama,
				// iç kenar ışığı. Verilmiş karo mat taş; oyuncu karosu aksan
				// sırlı ve parlak.
				vec3 a = karo_ust;
				vec3 b = karo_alt;
				float ek = 0.0;
				if (tur > 0.85) {
					a = mix(a, tehlike, 0.40);
					b = mix(b, tehlike, 0.52);
					ek = 0.10;
				} else if (tur > 0.50) {
					a = mix(a, aksan, 0.28);
					b = mix(b, aksan, 0.40);
					ek = 0.13;
				}
				vec3 karo = mix(a, b, smoothstep(0.0, 1.0, ic.y));
				// Üst parlama SICAK: sır hiçbir zaman nötr beyaz yansıtmaz,
				// lamba ışığını taşır. Nötr parlama çiniyi plastikleştiriyordu.
				karo += vec3(0.098, 0.090, 0.076) * smoothstep(0.44, 0.0, ic.y);
				float ickenar = clamp(smoothstep(0.0, 0.05, -d) - smoothstep(0.05, 0.14, -d), 0.0, 1.0);
				karo += vec3(1.0) * ickenar * (0.30 + ek);
				// Alt iç kenarda ince koyu çizgi: karonun KALINLIĞI ancak
				// alt kenarı koyulaşınca okunur.
				karo -= vec3(ickenar * smoothstep(0.55, 1.0, ic.y) * 0.17);
				float catlak = smoothstep(0.986, 1.0, hash(floor(guv * 190.0 + hid * 7.0)));
				karo -= vec3(catlak * 0.055);
				col = mix(col, karo, govde);
			}

			// ── BÖLGE SINIRI (yalnız salon karosunda) ────────────────────
			if (kip == 1) {
				// Sağ/alt kenara yakın bir şerit koyulaşır: derz kalınlaşmış
				// gibi okunur ve düzensiz bölgeler tek bakışta ayrılır.
				float sag = st.b * smoothstep(0.78, 1.0, ic.x);
				float alt = st.a * smoothstep(0.78, 1.0, ic.y);
				col = mix(col, derz_renk * 0.55, clamp(sag + alt, 0.0, 1.0) * 0.85);
			}

			// ── VURGULAR ─────────────────────────────────────────────────
			float hat = step(0.25, vurgu) * (1.0 - step(0.75, vurgu));
			col = mix(col, mix(col, aksan, 0.15), hat);
			if (kip == 0) {
				col = mix(col, mix(col, aksan, 0.26), ayni);
			}
			if (vurgu > 0.75) {
				col = mix(col, mix(col, aksan, 0.28), govde);
				float halka = clamp(smoothstep(0.0, 0.035, -d) - smoothstep(0.035, 0.090, -d), 0.0, 1.0);
				float nabiz = 0.72 + 0.28 * sin(TIME * 3.4);
				col += aksan * halka * 1.20 * nabiz;
			}
			// GRUP SÜPÜRMESİ: tamamlanan hat boyunca geçen ışık
			if (kip == 0) {
				col += basari * supurme * 0.85;
			}
		}
	}

	COLOR = vec4(col, alfa);
}

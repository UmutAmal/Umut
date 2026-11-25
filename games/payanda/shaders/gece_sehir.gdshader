shader_type canvas_item;
// PAYANDA — GECE ŞEHRİ ARKA PLANI
//
// NEDEN GÖLGELENDİRİCİ, NEDEN DÜZ RENK DEĞİL
// Depo bunu bir kez pahalıya öğrendi (bkz. `umuty-gorsel-malzeme-kapisi`):
// bütün kapılar yeşilken sahibi "görseller berbat" dedi ve haklıydı —
// ölçülen şey okunurluktu, eksik olan MALZEMEydi. Düz renk bir zemin,
// kontrastı ne olursa olsun, ÖLÜ görünür.
//
// Burası tek çizim çağrısında bir gece şehri kuruyor: yükseklik gradyanı,
// ufukta şehir ışığı havuzu, iki kat paralaks silüet, yıldızlar ve kuleye
// düşen ışık. Düğüm sayısı SIFIR — çizim bütçesi (≤200) bu oyunun tasarım
// kısıtı, sonradan optimizasyon değil (GDD §8).
//
// ⚠ `fragment()` İÇİNDE `return` YASAK (Godot: "Using 'return' in the
// 'fragment' processor function is incorrect"). Gölgelendirici derlenmez ve
// motor SESSİZCE düz beyaz bir dikdörtgen çizer. Akış dallarla kuruluyor.

uniform vec3 gok_ust : source_color = vec3(0.035, 0.047, 0.078);
uniform vec3 gok_alt : source_color = vec3(0.098, 0.113, 0.157);
uniform vec3 ufuk_isik : source_color = vec3(0.392, 0.310, 0.196);
uniform vec3 silue_uzak : source_color = vec3(0.063, 0.075, 0.110);
uniform vec3 silue_yakin : source_color = vec3(0.035, 0.043, 0.067);
uniform float kaydir = 0.0;        // kule yükseldikçe kamera yukarı kayar
// ── ZAMAN YERLEŞİK SAYAÇTAN DEĞİL, DIŞARIDAN GELİR ─────────────────────
// `Engine.time_scale = 0` tween ve `_process`i dondurur ama gölgelendirici
// sayacını DONDURMAZ. Yıldız parıltısı o sayaçla sürülünce aynı sahne iki
// koşuda farklı yakalanıyor ve `visual.py` farkı GÜRÜLTÜ sayıp sahne
// eşiğini 0,21'e kalibre ediyordu — o kadar yüksek bir eşik referansı
// işlevsiz kılar, gerçek bir gerileme de altında kalır. Zaman artık oyun
// tarafından besleniyor; time_scale 0 olunca yıldızlar da duruyor.
uniform float zaman = 0.0;
uniform float yukseklik_px = 1920.0;
uniform float genislik_px = 1080.0;

float hash11(float p) {
	return fract(sin(p * 127.1) * 43758.5453);
}

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Çift doğrusal yumuşatılmış değer gürültüsü — bulut için.
// ⚠ Hücre hash'i DOĞRUDAN kullanılırsa bulut değil DAMA TAHTASI çıkar;
// yıldızlarda aynı tuzağa bir kez düşüldü (yukarıdaki künye).
float gurultu(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Basamaklı şehir silueti: her sütun kendi yüksekliğini hash'ten alır.
// Gürültü değil BİNA olsun diye sütun genişliği sabit ve kenarlar keskin.
float silue(float x, float olcek, float tohum, float taban) {
	float s = x * olcek;
	float sut = floor(s);
	float h = hash11(sut + tohum) * 0.55 + 0.25;
	// Her binanın üstünde küçük bir çatı çıkıntısı: düz üstler ölü durur.
	float cikinti = step(0.72, hash11(sut * 1.7 + tohum)) * 0.06;
	return taban + h * 0.22 + cikinti;
}

void fragment() {
	vec2 uv = UV;
	// Kaydırma: kule yükseldikçe arka plan YAVAŞ kayar (paralaks).
	float y = uv.y;

	// ── GÖKYÜZÜ ──────────────────────────────────────────────────────────
	vec3 col = mix(gok_ust, gok_alt, smoothstep(0.0, 1.0, y));

	// Ufuk ışık havuzu: şehir, gökyüzünün altını SICAK boyar.
	float havuz = smoothstep(0.42, 1.0, y);
	col += ufuk_isik * pow(havuz, 2.2) * 0.42;

	// ── AY ───────────────────────────────────────────────────────────────
	// ⚠ ÜST ÜÇTE BİR BOŞTU. Emülatörde elle oynayınca görüldü: kule
	// alçakken ekranın %60'ı tek renk gökyüzüydü ve oyunun ilk otuz
	// saniyesi BOŞ bir kareye bakmakla geçiyordu. Ay bir ODAK noktası
	// koyuyor ve gökyüzüne ölçek veriyor.
	//
	// ⚠ AY KULENİN ÜSTÜNDE DEĞİL, KENARDA. Merkezde parlak bir disk
	// figür-zemin ayrımını bozardı (`tools/qa/figureground.py` ölçüyor):
	// kule ekranın ortasında duruyor ve arkası KARANLIK kalmalı.
	float en_boy = yukseklik_px / max(genislik_px, 1.0);
	vec2 ay_fark = vec2(uv.x - 0.785, (y - (0.112 + kaydir * 0.012)) * en_boy);
	float ay_r = length(ay_fark);
	float ay_disk = 1.0 - smoothstep(0.0485, 0.0515, ay_r);
	// Üç soluk krater: düz bir daire ay değil, PUL gibi durur.
	// ⚠ SİMETRİK İKİ KRATER YÜZ OKUNUR. İlk yazımda ikisi de üst yarıda
	// ve eşit uzaklıktaydı; yakalanan karede ay GÖZLERİ olan bir surat
	// gibi duruyordu. Üç krater, farklı yarıçap, hiçbiri eşleşmiyor.
	float kr = (1.0 - smoothstep(0.0, 0.021, length(ay_fark - vec2(0.015, 0.006))))
		* 0.46
		+ (1.0 - smoothstep(0.0, 0.012, length(ay_fark - vec2(-0.008, -0.019))))
		* 0.34
		+ (1.0 - smoothstep(0.0, 0.008, length(ay_fark - vec2(-0.021, 0.013))))
		* 0.28;
	vec3 ay_renk = mix(vec3(0.90, 0.92, 0.97), vec3(0.74, 0.77, 0.86),
		clamp(kr, 0.0, 1.0));
	float hale = pow(1.0 - smoothstep(0.0485, 0.30, ay_r), 2.6);
	col += vec3(0.38, 0.46, 0.66) * hale * 0.26 * (1.0 - havuz);
	col = mix(col, ay_renk, ay_disk * (1.0 - havuz * 0.75));

	// ── BULUT ŞERİTLERİ ──────────────────────────────────────────────────
	// Yatay EZİLMİŞ gürültü: bulut yuvarlak değil şerittir. Çok düşük
	// kontrast — amaç derinlik, dikkat değil.
	vec2 b_uv = vec2(uv.x * 3.0 + zaman * 0.0045, y * 9.5 + kaydir * 0.055);
	float bulut = gurultu(b_uv) * 0.62 + gurultu(b_uv * 2.3 + 5.0) * 0.38;
	bulut = smoothstep(0.53, 0.88, bulut);
	// ── BULUT BANDI VİNÇ RAYINA DOKUNMAZ ────────────────────────────────
	// ⚠ ALT SINIR 0,33 BİR SAYI DEĞİL, BİR TÜREV. Kamera hedefi
	// `max(0, kule_yüksekliği - 0.34*H)` olduğu için kule uzadıkça
	// kulenin tepesi y=0,46H'ye SABİTLENİYOR; ray ondan 0,85 birim
	// (=0,11H) yukarıda, yani ray y=0,35H'nin ÜSTÜNE hiç çıkmıyor.
	// Bulut 0,33'te tamamen bitiyorsa rayla hiçbir kat sayısında
	// çakışmaz. Alçak kulede ray çok daha aşağıda (y≈0,65) olduğu için
	// bulut zaten boş olan ÜST bölgeyi dolduruyor — sorunun ta kendisi.
	//
	// Bu sınır olmadan ölçüldü: bandın ortası göğü RGB 14'ten 31'e
	// çıkarıyor ve ray/gök kontrastı 5,9:1 → 3,95:1'e düşüyordu.
	// Oyuncunun İZLEMEK ZORUNDA olduğu nesne dekor yüzünden sönüyordu.
	bulut *= smoothstep(0.015, 0.13, y) * (1.0 - smoothstep(0.21, 0.33, y));
	// ⚠ BULUT GÖĞÜ NE KADAR AYDINLATIRSA VİNÇ O KADAR SÖNER — ÖLÇÜLDÜ.
	// İlk değerler (0,125→0,205 ve karışım 0,58) bandın ortasında göğü
	// RGB 14'ten 31'e çıkarıyordu ve vinç rayı tam o yükseklikte duruyor:
	// ray/gök kontrastı 5,9:1'den 3,95:1'e düştü. Oyuncunun İZLEMEK
	// ZORUNDA olduğu nesne, dekor yüzünden söndü.
	//
	// Bantın yerini değiştirmek çözüm değil: ray kat sayısına göre
	// y=0,35 ile y=0,65 arasında geziyor, sabit hiçbir bant ondan
	// kaçamaz. Doğrusu bulutu KARARTMAK — gece bulutu zaten gökten çok
	// parlak değildir; doku versin, parlaklık vermesin.
	vec3 bulut_renk = mix(vec3(0.082, 0.094, 0.132), vec3(0.132, 0.143, 0.186),
		smoothstep(0.06, 0.34, y));
	// Ayın yakınındaki bulut kenarı hafifçe aydınlanır — AMA AZ.
	bulut_renk += vec3(0.07, 0.08, 0.105) * pow(1.0 - smoothstep(0.05, 0.42, ay_r), 2.0);
	col = mix(col, bulut_renk, bulut * 0.56);

	// ── YILDIZLAR ────────────────────────────────────────────────────────
	// Yalnız üst yarıda ve ufuk ışığı arttıkça SÖNER — gerçek gökyüzünde
	// şehir ışığı yıldızları yutar. Sabit yıldız alanı sahte görünür.
	// ⚠ IZGARA İNCE OLMALI. İlk yazımda 70×124'tü ve yıldızlar ekranda
	// 15 piksellik KARELER olarak çıktı — yıldız değil, bozuk doku gibi.
	// Izgara sıklaştı (260×460) ve yıldızın kendisi hücrenin ortasında
	// küçük bir noktaya indirildi.
	vec2 gs = uv * vec2(260.0, 460.0) + vec2(0.0, kaydir * 0.15);
	vec2 g = floor(gs);
	vec2 ic = fract(gs) - 0.5;
	float yh = hash21(g);
	float nokta = 1.0 - smoothstep(0.08, 0.30, length(ic));
	// ⚠ BULUT YILDIZI ÖRTER. Bulutun üstünde parlayan yıldız, bulutu
	// bulut olmaktan çıkarır — gökyüzü iki ayrı KATMAN gibi durmalı.
	float yildiz = step(0.992, yh) * nokta
		* (1.0 - havuz) * smoothstep(0.55, 0.0, y) * (1.0 - bulut * 0.92);
	float parilti = 0.65 + 0.35 * sin(zaman * 1.7 + yh * 40.0);
	// Parlaklık da hash'ten: hepsi aynı parlaklıkta olursa gökyüzü
	// basılı bir desen gibi durur.
	col += vec3(0.78, 0.82, 0.95) * yildiz * parilti
		* (0.35 + 0.65 * fract(yh * 37.0));

	// ── UZAK SİLUET ──────────────────────────────────────────────────────
	float ux = uv.x + kaydir * 0.035;
	float uy = silue(ux, 9.0, 3.1, 0.62);
	float uzak = smoothstep(uy - 0.004, uy + 0.004, y);
	col = mix(col, silue_uzak, uzak);
	// Uzak binaların pencereleri: seyrek, soluk, SABİT (uzakta kimse
	// ışık açıp kapatmaz — hareket dikkati kuleden çalar).
	vec2 up = floor(vec2(ux * 9.0 * 7.0, (y - uy) * 46.0));
	float upen = step(0.88, hash21(up + 11.0)) * uzak;
	col += vec3(0.65, 0.55, 0.33) * upen * 0.16;

	// ── BURADA BİR ANTEN KULESİ VARDI, KALDIRILDI ───────────────────────
	// ⚠ TEKRAR EKLEMEDEN ÖNCE OKU. Uzakta dikey bir anten denendi (gövde
	// + iki kuşak + sabit kırmızı lamba) ve referans karesine bakılınca
	// RET edildi: x=0,158'de asılı bloğun yol bandına düşüyor, bloğun
	// arkasından geçen ince çizgi oyun nesnesinin ÜSTÜNDE gürültü
	// yaratıyordu. x'i sola almak onu vinyetin içine gömüyor, yukarı
	// almak kat sayısına göre bazen rayın altında bırakıyor.
	//
	// Boş gökyüzü sorununu ay ve bulut zaten çözdü; anten yalnız dikkat
	// topluyordu. Bir kule dikme oyununda gökyüzü SAKİN olmalı — göz
	// vinçte kalsın. (Karar 2026-11-19, kareye bakılarak.)

	// ── YAKIN SİLUET ─────────────────────────────────────────────────────
	float nx = uv.x + kaydir * 0.075;
	float ny = silue(nx, 5.0, 17.7, 0.76);
	float yakin = smoothstep(ny - 0.003, ny + 0.003, y);
	col = mix(col, silue_yakin, yakin);
	vec2 np = floor(vec2(nx * 5.0 * 6.0, (y - ny) * 34.0));
	float npen = step(0.9, hash21(np + 47.0)) * yakin;
	col += vec3(0.72, 0.60, 0.36) * npen * 0.22;

	// ── KULEYE DÜŞEN IŞIK ────────────────────────────────────────────────
	// Ekranın ortasında dikey bir aydınlık koridor: kule orada duruyor ve
	// zemin ondan AYRILMALI. Figür-zemin ayrımı bir kapı ölçütüdür
	// (`tools/qa/figureground.py`), sonradan eklenen bir parlaklık değil.
	float koridor = 1.0 - smoothstep(0.0, 0.42, abs(uv.x - 0.5));
	col += vec3(0.10, 0.12, 0.16) * pow(koridor, 2.0) * 0.55;

	// ── VİNYET ───────────────────────────────────────────────────────────
	vec2 d = uv - 0.5;
	float vin = 1.0 - smoothstep(0.34, 0.86, length(d * vec2(1.0, 0.62)));
	col *= mix(0.72, 1.0, vin);

	COLOR = vec4(col, 1.0);
}

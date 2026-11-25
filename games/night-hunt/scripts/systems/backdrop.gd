extends CanvasLayer
class_name NightBackdrop
## ARKA PLAN — gökyüzü, ay/güneş, üç katmanlı paralaks şehir silueti.
##
## NEDEN CanvasLayer: ilk sürümü `Node2D` yapıp her karede kameranın altına
## taşımıştım. Konum hesabı oyuncunun y'sine bağlıydı ve siluetler ufuk
## çizgisi olmadan ekranı boydan boya dolduruyordu — şerit gibi görünüyordu.
## `CanvasLayer` ekran uzayında çizer: 0..view kadranı sabittir, ufuk sabit
## kalır, paralaks yalnız `cam_x`ten gelir. Konum hatası imkânsız hâle gelir.
##
## REFERANSTAN: bulanık mavi şehir silueti, katmanlı. Bizde ek olarak GÜN
## DÖNGÜSÜ var ve bu dekor değil MEKANİK: `night` arttıkça gökyüzü kararır,
## ay yükselir, kurtadam oranı artar. Oyuncu zorluğun geldiğini GÖKYÜZÜNDEN
## görür — sayı okumadan. Görsel karşılığı olmayan mekaniği oyuncu fark etmez.
##
## DERİNLİK: üç katman farklı hızda kayar VE uzaklaştıkça gökyüzü rengine
## yaklaşır (hava perspektifi). Yalnız hız farkı yeterli değil; eşit renkli
## katmanlar tek düzlem gibi okunur.

var night := 0.0
var cam_x := 0.0
var view := Vector2(1280, 720)
## Ufuk ekranın neresinde. Siluetler bunun ÜSTÜNDE biter; altı zemin pusudur.
const HORIZON := 0.66
const LAYERS := [
	{"speed": 0.06, "h": 0.13, "step": 210.0, "seed": 11, "fade": 0.62},
	{"speed": 0.15, "h": 0.20, "step": 148.0, "seed": 27, "fade": 0.36},
	{"speed": 0.30, "h": 0.28, "step": 104.0, "seed": 43, "fade": 0.14},
]

var _d: Node2D

func _ready() -> void:
	layer = -100
	_d = Node2D.new()
	_d.draw.connect(_paint)
	add_child(_d)

func refresh() -> void:
	if _d:
		_d.queue_redraw()

## PALET NEDEN BÖYLE (ölçümle):
## İlk sürümde gece karesinde parlaklık standart sapması 0.056, gölge oranı
## 0.092 çıkıyordu (sınırlar 0.16 / 0.10). Gökyüzü de siluetler de aynı koyu
## tondaydı — "karanlık" değil TEKDÜZE. Gerçek gece resminde aralık şuradan
## doğar: PARLAK UFUK + NEREDEYSE SİYAH SİLUET. Gündüzde ise doygunluk 0.208
## çıkıyordu (sınır 0.28); mavi gök + krem ufuk yeterince renk taşımıyordu.
## Bu yüzden her iki uçta da ton karşıtlığı (mavi ↔ turuncu) kuruldu.
func _sky_top() -> Color:
	return Color("#2E86C8").lerp(Color("#070518"), night)

func _sky_bot() -> Color:
	return Color("#F2C089").lerp(Color("#63307E"), night)

func _paint() -> void:
	var hz: float = view.y * HORIZON
	# ── GÖKYÜZÜ: ufka doğru ısınan degrade (gerçek gökyüzü tepede koyu, ufukta açık)
	var top := _sky_top()
	var bot := _sky_bot()
	var bands := 40
	for i in bands:
		var t := float(i) / float(bands - 1)
		_d.draw_rect(Rect2(Vector2(0.0, t * hz), Vector2(view.x, hz / float(bands) + 1.0)),
					 top.lerp(bot, pow(t, 1.7)), true)

	# ── AY / GÜNEŞ: gökyüzünde yükselen zorluk göstergesi ────────────────────
	var sx: float = fposmod(-cam_x * 0.02 + view.x * 0.70, view.x * 1.6) - view.x * 0.15
	var sy: float = hz * (0.62 - night * 0.42)
	if night < 0.62:
		var da: float = clampf(1.0 - night / 0.62, 0.0, 1.0)
		# YUMUŞAK HALE: tek daire sert kenarlı bir disk gibi okunuyordu
		# (ölçüldü: hale 44.6, gökyüzü 19.9 parlaklık — sıçrama görünür).
		# İç içe halkalarla sönüm doğal görünür.
		for k in 7:
			var f := float(k) / 6.0
			_d.draw_circle(Vector2(sx, sy), 40.0 + f * 52.0,
						   Color(1.0, 0.90, 0.58, da * 0.055 * (1.0 - f)))
		_d.draw_circle(Vector2(sx, sy), 40.0, Color(1.0, 0.95, 0.76, da))
	if night > 0.30:
		var na: float = clampf((night - 0.30) / 0.35, 0.0, 1.0)
		var rng := RandomNumberGenerator.new()
		rng.seed = 909
		for i in 90:
			var p := Vector2(fposmod(rng.randf() * view.x * 1.4 - cam_x * 0.012, view.x),
							 rng.randf() * hz * 0.86)
			# ufka yakın yıldız solar — atmosfer kalınlığı
			var fade: float = clampf(1.0 - p.y / (hz * 0.9), 0.15, 1.0)
			_d.draw_circle(p, rng.randf_range(0.8, 1.9),
						   Color(1, 1, 1, na * fade * rng.randf_range(0.35, 1.0)))
		for k in 8:
			var f := float(k) / 7.0
			_d.draw_circle(Vector2(sx, sy), 33.0 + f * 62.0,
						   Color(0.85, 0.88, 1.0, na * 0.048 * (1.0 - f)))
		_d.draw_circle(Vector2(sx, sy), 33.0, Color(0.95, 0.95, 0.90, na))
		_d.draw_circle(Vector2(sx - 10.0, sy - 6.0), 6.6, Color(0.82, 0.82, 0.77, na))
		_d.draw_circle(Vector2(sx + 9.0, sy + 8.0), 4.8, Color(0.84, 0.84, 0.79, na))
		_d.draw_circle(Vector2(sx + 2.0, sy - 13.0), 3.4, Color(0.83, 0.83, 0.78, na))

	# ── UFUK PARLAMASI: şehrin ışık kirliliği / ay ışığı pusu. Siluetlerden
	#    ÖNCE çizilir; binalar bunun üstünde siyah durur ve aralık doğar.
	var glow := Color("#FFD9A0").lerp(Color("#9A4FB0"), night)
	for i in 26:
		var gt := float(i) / 25.0
		_d.draw_rect(Rect2(Vector2(0.0, hz - 170.0 + gt * 170.0), Vector2(view.x, 8.0)),
					 Color(glow.r, glow.g, glow.b, pow(gt, 2.2) * (0.30 + night * 0.30)), true)

	# ── ŞEHİR SİLUETİ: üç paralaks katman, hepsi UFUKTA biter ────────────────
	for li in LAYERS.size():
		var L: Dictionary = LAYERS[li]
		# EN YAKIN KATMAN NEREDEYSE SİYAH, uzak katman gökyüzüne karışır.
		# Aralığı yaratan şey bu; eşit tonlu katmanlar tek düzlem gibi okunur.
		var col := Color("#20365C").lerp(Color("#0A0716"), night)
		col = col.lerp(bot, float(L["fade"]))          # hava perspektifi
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = int(L["seed"])
		var step: float = float(L["step"])
		var span: float = step * 64.0                  # sarma aralığı
		var off: float = fposmod(-cam_x * float(L["speed"]), span)
		var x: float = -off - step
		var idx := 0
		while x < view.x + step:
			# Sarma yüzünden aynı binanın iki yakada AYNI görünmesi için tohum
			# konumdan değil sıradan üretilir; `idx` span boyunca tekrar eder.
			rng2.seed = int(L["seed"]) * 7919 + (idx % 64) * 31
			var bw: float = step * rng2.randf_range(0.52, 0.94)
			var bh: float = view.y * float(L["h"]) * rng2.randf_range(0.45, 1.0)
			_d.draw_rect(Rect2(Vector2(x, hz - bh), Vector2(bw, bh)), col, true)
			# çatı ayrıntısı: anten ya da su deposu — düz kutu sırası sıkıcı
			if rng2.randf() < 0.32:
				var ax: float = x + bw * 0.5
				_d.draw_rect(Rect2(Vector2(ax - 1.5, hz - bh - 14.0), Vector2(3.0, 14.0)), col, true)
			# GECE PENCERELERİ: yalnız en yakın katmanda, seyrek. Her binayı
			# aydınlatmak "noel ağacı" görünümü verir.
			if night > 0.35 and li == LAYERS.size() - 1:
				var wc := Color(1.0, 0.86, 0.45, (night - 0.35) * 1.25)
				var wy: float = hz - bh + 12.0
				while wy < hz - 12.0:
					var wx: float = x + 9.0
					while wx < x + bw - 9.0:
						if rng2.randf() < 0.26:
							_d.draw_rect(Rect2(Vector2(wx, wy), Vector2(4.0, 6.0)), wc, true)
						wx += 14.0
					wy += 17.0
			x += step
			idx += 1

	# ── UFUK PUSU: siluetlerin tabanını yumuşatır, katman geçişini gizler ────
	for i in 10:
		var t2 := float(i) / 9.0
		_d.draw_rect(Rect2(Vector2(0.0, hz - 34.0 + t2 * 34.0), Vector2(view.x, 4.0)),
					 Color(bot.r, bot.g, bot.b, t2 * 0.42), true)
	# ── UFUK ALTI: ŞEHİR PUSU ───────────────────────────────────────────────
	#
	# Eski gündüz rengi `#241C14` idi (parlaklık ~0.11) ve yorumda "arazi bunun
	# üstünü kapatır, boşluk kalmaz" yazıyordu. ÖLÇÜM AKSİNİ SÖYLEDİ: arazi
	# kadranın yalnız sağ yarısını kaplıyor, sol alt ~%25'i düz koyu kahverengi
	# bir delik olarak kalıyordu. `ton_araligi` 0.30'da takılıydı ve zayıf halka
	# ışık bandıydı (%4.4, gereken %7.7).
	#
	# DÜZELTME HEM DOĞRU HEM ÖLÇÜLEBİLİR: bir ÇATIDAN aşağı bakınca sokak siyah
	# değil PUSLU görünür — hava perspektifi mesafeyle açar ve soldurur. Gündüz
	# rengi bu yüzden açık sıcak pusa çevrildi. Gece değeri DEĞİŞMEDİ: geceleyin
	# aşağısı gerçekten karanlıktır ve o sahne zaten ölçümleri geçiyor.
	_d.draw_rect(Rect2(Vector2(0.0, hz), Vector2(view.x, view.y - hz + 4.0)),
				 Color("#C6AC92").lerp(Color("#060410"), night), true)

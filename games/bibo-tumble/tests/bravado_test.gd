extends SceneTree
## CESARET TESTİ — "tur içinde sıfır karar" sorununun ölçüsü.
##
## Bu oyunda koşucu kendi koşuyordu ve tek girdi "doğru anda zıpla" refleksiydi;
## oyuncunun tur boyunca verdiği bir SEÇİM yoktu. `bravado_spent` sinyali
## dosyada tanımlıydı ama hiç yayılmıyor, hiç dinlenmiyordu — karar katmanı
## tasarlanmış ama yapılmamıştı.
##
## SINANAN: tek kaynak (CESARET) iki farklı şekilde harcanıyor ve harcamalar
## GERÇEKTEN farklı sonuç veriyor mu? Aynı kaynağı tükettikleri için her takla,
## bir sonraki hatanın bedelini ödemekten vazgeçmek demek olmalı — asıl karar bu.

var _m: Node
var _f := 0
var _sinyaller: Array = []

func _initialize() -> void:
	seed(778899)
	_m = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 12:
		return false
	var hata := 0
	var p = _m.get("player")
	if p == null:
		print("  ✗ oyuncu yok")
		quit(1)
		return true
	p.bravado_spent.connect(func(k): _sinyaller.append(String(k)))
	p.running = true

	# ── 1. SİNYAL ARTIK GERÇEKTEN YAYILIYOR MU ──────────────────────────────
	p.bravado = 2
	p.velocity = Vector3(6.0, 1.0, 0.0)
	p.global_position = Vector3(10.0, 8.0, 0.0)     # havada
	var y_once: float = p.velocity.y
	p._try_flip()
	print("takla sonrası: cesaret=%d dikey hız %.2f → %.2f sinyal=%s"
		% [p.bravado, y_once, p.velocity.y, str(_sinyaller)])
	if _sinyaller.size() != 1 or _sinyaller[0] != "takla":
		print("  ✗ `bravado_spent` yayılmıyor — katman hâlâ ölü kod")
		hata += 1
	elif p.bravado != 1:
		print("  ✗ takla cesaret harcamıyor")
		hata += 1
	elif p.velocity.y <= y_once + 0.5:
		print("  ✗ takla havada kalışı uzatmıyor — yalnız süs olur, kimse risk almaz")
		hata += 1
	else:
		print("  ✓ takla cesaret harcıyor ve menzil kazandırıyor")

	# ── 2. KAYNAK BİTİNCE İKİNCİ TAKLA OLMAMALI ────────────────────────────
	p._flipping = false
	p._try_flip()          # cesaret 1 → 0
	var say_once: int = _sinyaller.size()
	p._flipping = false
	p._try_flip()          # cesaret 0 → olmamalı
	if _sinyaller.size() != say_once:
		print("  ✗ cesaret yokken de takla atılıyor — kaynak anlamsız")
		hata += 1
	else:
		print("  ✓ cesaret bitince takla atılamıyor (kaynak gerçek)")

	# ── 3. KURTARIŞ DÜŞÜŞÜ İPTAL EDİYOR MU ─────────────────────────────────
	var dustu := [false]
	p.failed.connect(func(): dustu[0] = true)
	p.bravado = 1
	p._flipping = false
	p._dead = false
	p._safe = Vector3(20.0, 3.0, 0.0)
	p.global_position = Vector3(21.0, -3.0, 0.0)     # düşüyor
	p._save()
	print("kurtarış sonrası: konum %s cesaret=%d düşüş sayıldı mı=%s"
		% [str(p.global_position.round()), p.bravado, str(dustu[0])])
	if p.bravado != 0:
		print("  ✗ kurtarış cesaret harcamıyor")
		hata += 1
	if dustu[0]:
		print("  ✗ kurtarışa rağmen düşüş sayıldı")
		hata += 1
	if p.global_position.y < 0.0:
		print("  ✗ kurtarış güvenli zemine döndürmüyor")
		hata += 1
	if p.bravado == 0 and not dustu[0] and p.global_position.y > 0.0:
		print("  ✓ kurtarış düşüşü iptal etti ve kaynağı tüketti")

	# ── 4. ASIL TAKAS: TAKLA HARCARSAN KURTARIŞA KALMAZ ────────────────────
	# Bu maddenin geçmemesi, iki yeteneğin birbirinden bağımsız olduğu anlamına
	# gelir — o zaman "gösteri mi güvenlik mi" diye bir soru olmaz ve karar
	# ortadan kalkar.
	p.bravado = 1
	p._flipping = false
	p._dead = false
	p.global_position = Vector3(30.0, 8.0, 0.0)
	p._try_flip()                       # gösteriyi seçtin
	var kurtarabilir: bool = p.bravado > 0
	print("bir cesaretle takla atıldıktan sonra kurtarış hakkı: %s" % str(kurtarabilir))
	if kurtarabilir:
		print("  ✗ takla ve kurtarış aynı kaynağı tüketmiyor — takas yok, karar yok")
		hata += 1
	else:
		print("  ✓ takla, kurtarış hakkını harcıyor — takas gerçek")

	# ── 5. BECERİ KAYNAĞA DÖNÜŞÜYOR MU ─────────────────────────────────────
	# Kaynak yenilenmezse bir turda en fazla bir karar verilir; döngü canlı
	# kalmaz. Temiz iniş serisi cesaret kazandırmalı.
	_m._clean_streak = 0
	p.bravado = 0
	for i in 3:
		_m._reward_clean_landing()
	print("3 temiz inişten sonra cesaret: %d" % p.bravado)
	if p.bravado < 1:
		print("  ✗ beceri cesarete dönüşmüyor — kaynak yenilenmiyor")
		hata += 1
	else:
		print("  ✓ temiz iniş serisi cesaret kazandırıyor")

	# ── 6. STİL PUANI TAKLAYI ÖDÜLLENDİRİYOR MU ────────────────────────────
	var s_once: int = int(_m.get("_style"))
	_m._on_bravado("takla")
	_m._on_bravado("takla")
	var s_sonra: int = int(_m.get("_style"))
	print("stil puanı: %d → %d (art arda takla zinciri)" % [s_once, s_sonra])
	if s_sonra <= s_once:
		print("  ✗ takla puan getirmiyor")
		hata += 1
	else:
		print("  ✓ takla zinciri puanı büyütüyor")

	print("\nHATA: %d" % hata)
	quit(hata)
	return true

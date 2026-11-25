extends SceneTree
## HUD PANELLERİ BİRBİRİNİ YA DA OYUN ALANINI ÖRTÜYOR MU.
##
## NEDEN BU ÖLÇÜM VAR
## ──────────────────
## Referans karelere GÖZLE bakıldığında bibo-market'te iki HUD panelinin hem
## birbirini hem müşteri sırasını örttüğü görüldü. Bu bir ZEVK meselesi değil,
## düpedüz yerleşim kusuru: soldaki müşteri panelin altında kalıyor, yani
## oyuncu oynarken bilgi KAYBEDİYOR.
##
## Bu sınıf kusur hiçbir çalışma zamanı denetimine takılmaz — hata yok, çökme
## yok, test yeşil. Yalnız ekranda görünür. Ve yalnız O DİLDE, O çözünürlükte
## görünebilir, yani geliştirici kendi makinesinde fark etmeyebilir.
##
## ÖLÇÜLEN ŞEY: görünür, OPAK (modulate.a yüksek) `Control` dikdörtgenlerinin
## birbiriyle kesişimi. Kesişim alanı küçük panelin alanının `ESIK`inden
## büyükse bildirilir.
##
## NEDEN SADECE OPAK: karartma katmanı (dim), tam ekran kaplar ve bilerek
## örter — onu kusur saymak aracı gürültüye boğar.
## ── KAPSAMA KUSUR DEĞİLDİR — İLK SÜRÜM TAM BUNU KARIŞTIRDI ──────────────
##
## İlk koşu SEKİZ OYUNUN SEKİZİNDE de "FAIL" dedi. Sekizde sekizin düşmesi,
## kusur bulunduğunun değil ÖLÇÜTÜN YANLIŞ OLDUĞUNUN işaretidir. Çıktıdaki
## desen bunu açıkça gösterdi: okey-classic'teki 20 "örtüşme"nin çoğu
##     @Panel@20 × @Button@23 — %100 örtülü
## biçimindeydi; yani KENDİ PANELİNİN ÜSTÜNDE DURAN DÜĞME. Bu, arayüzün
## normal kompozisyonu. Ata-torun denetimi vardı ama düğme panelin ÇOCUĞU
## olmak zorunda değil — kardeş olarak üstüne konabiliyor ve denetimi atlıyor.
##
## DOĞRU AYRIM: küçük olan büyüğün İÇİNDE TAMAMEN duruyorsa bu KAPSAMADIR
## (panel + üstündeki düğme) ve beklenen şeydir. Şüpheli olan, birbirinden
## bağımsız iki panelin KISMİ kesişmesi — biri ötekinin bir kısmını kesiyor,
## bir kısmı dışarıda kalıyor. Oyuncunun bilgi kaybettiği hâl budur.
const ESIK := 0.08          ## kısmi kesişme, küçük panelin yüzde kaçını yerse kusur
const ASGARI_ALAN := 2000.0 ## bundan küçük parçalar (ikon, rozet) sayılmaz
## KAPSAMA PİKSELLE DEĞİL ORANLA ÖLÇÜLÜR.
## İlk sürüm 1,5 px tolerans kullanıyordu ve birkaç piksel kaymış kutuları
## "kısmi kesişme" sayıyordu: okey-classic'te `@Button@58 × @Panel@43 —
## %98 örtülü` satırı tam buydu. %98 örtülü bir şey kısmi kesişme değildir,
## kaymış bir kapsamadır. Ölçüt artık alan oranı: küçük olanın %95'i
## büyüğün içindeyse bu KAPSAMADIR.
const KAPSAMA_ORANI := 0.95

var _m: Node
var _bekle := 40

func _initialize() -> void:
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)

## ── MENÜYÜ ÖLÇÜYORDU — ÇAĞRI HİÇ YOKTU (bulundu 2026-10-11) ──────────────
##
## Bu araç `qa_play()`i HİÇ çağırmıyordu: 40 kare bekleyip ANA MENÜNÜN
## Control'lerini ölçüyor, sonra "%d opak panel · %d örtüşme · PASS" diye
## makul bir tablo basıyordu. Oysa aracın tek varlık sebebi OYNANIŞ HUD'unun
## müşteri sırasını örtüp örtmediği.
##
## Zincir ölçüldü (bibo-market): `main.gd` HudMarket'i kurup
## `_hud.visible = false` yapıyor; `true` olduğu TEK satır kabuk cfg'sinin
## `on_play` lambdasının içinde. Yani oyun başlamadan HUD görünmez ve
## `_topla`nın `is_visible_in_tree()` süzgecinden geçemiyor — ölçülen küme
## ile ölçülmek İSTENEN küme kesişmiyor. Sekiz oyunun yalnız ikisinde
## (aurora-2048, night-hunt) menüsüz açıldığı için oynanışa denk geliyordu.
##
## Bu depoda aynı tuzağa düşen ALTINCI araç (visual · shoot · tasma ·
## standards · figureground · ve bu). Kural: ÖLÇMEDEN ÖNCE OYNANIŞTA
## OLDUĞUNU DOĞRULA (STUDYO_STANDARDI §0.10).
var _kabuk: Node = null
var _menu_deneme := 0


## Menü görünür mü? `GameShell.qa_play()` `hide_menu()` çağırdığı için
## menünün görünürlüğü doğrudan ve oyundan bağımsız sinyaldir.
func _menude_mi() -> bool:
	if _kabuk == null or not is_instance_valid(_kabuk):
		return false
	var mn = _kabuk.get("_menu")
	if mn is Control:
		return (mn as Control).is_visible_in_tree()
	return false


func _process(_d: float) -> bool:
	_bekle -= 1
	if _bekle == 30:
		for n in _m.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				_kabuk = n
				# QA_NO_PLAY: nöbetçinin karşı sınaması — menüyü bilerek
				# açık bırakır. Sınanmamış nöbetçi, nöbet tuttuğunu yalnız
				# iddia eder.
				if OS.get_environment("QA_NO_PLAY") == "":
					n.call("qa_play")
				break
		return false
	# Oynanışa geçildi mi? Geçilmediyse yeniden dene ve ölçümü ertele.
	if _bekle <= 1 and _menude_mi():
		_menu_deneme += 1
		if _menu_deneme <= 6:
			if _kabuk != null and is_instance_valid(_kabuk) \
					and OS.get_environment("QA_NO_PLAY") == "":
				_kabuk.call("qa_play")
			_bekle = 20
			return false
		print("[ORTUSME] HATA: menude kalindi — oynanis baslamadi")
		quit(1)
		return true
	if _bekle > 0:
		return false
	var adaylar: Array = []
	_topla(_m, adaylar)
	# SIFIR ADAY BULGUDUR. Hiçbir aday toplanmadıysa bu "örtüşme yok" değil,
	# ölçümün hiç yapılmadığının itirafıdır (STUDYO_STANDARDI §0.9).
	if adaylar.is_empty():
		print("[ORTUSME] HATA: sifir aday — olculecek opak panel bulunamadi")
		quit(1)
		return true
	adaylar.sort_custom(func(a, b): return a["alan"] > b["alan"])

	var bulgular: Array[String] = []
	for i in adaylar.size():
		for j in range(i + 1, adaylar.size()):
			var a: Dictionary = adaylar[i]
			var b: Dictionary = adaylar[j]
			# Biri ötekinin atasıysa örtüşme normaldir (kap ve içeriği).
			if a["dugum"].is_ancestor_of(b["dugum"]) or b["dugum"].is_ancestor_of(a["dugum"]):
				continue
			var kesisim: Rect2 = (a["r"] as Rect2).intersection(b["r"])
			if kesisim.size.x <= 0.0 or kesisim.size.y <= 0.0:
				continue
			var alan := kesisim.size.x * kesisim.size.y
			var kucuk: float = minf(a["alan"], b["alan"])
			# KAPSAMA: küçük olanın neredeyse tamamı büyüğün içinde →
			# normal kompozisyon (panel + üstündeki düğme).
			if alan / kucuk >= KAPSAMA_ORANI:
				continue
			if alan / kucuk >= ESIK:
				bulgular.append("%s  ×  %s  —  küçük olanın %%%.0f'i örtülü (%.0f px²)"
					% [a["ad"], b["ad"], 100.0 * alan / kucuk, alan])

	for b in bulgular:
		push_error("[ortusme] " + b)
	print("[ortusme] %d opak panel · %d örtüşme · %s"
		% [adaylar.size(), bulgular.size(), "PASS" if bulgular.is_empty() else "FAIL"])
	quit(1 if bulgular.size() > 0 else 0)
	return true

func _topla(n: Node, cik: Array) -> void:
	var c := n as Control
	## ── `visible` DEĞİL `is_visible_in_tree()` ───────────────────────────
	## Godot'ta görünürlük HİYERARŞİKTİR: atası gizli bir düğümün kendi
	## `visible` alanı `true` olabilir ama ekranda çizilmez. `visible`e
	## bakmak, kapalı menüdeki düğmeleri açık sayıp onları oyun içi
	## düğmelerle "örtüşüyor" diye raporlar — bibo-market'te iki düğmenin
	## %95 örtüştüğü satırlar tam olarak buydu.
	##
	## Bu, AYNI OTURUMDA `figureground.gd`'de düzelttiğim kusurun ta
	## kendisi; yeni araca yazarken tekrarladım. Hiyerarşik görünürlük bu
	## depoda iki kez ısırdı — bundan sonra `visible` okuyan her QA kodu
	## şüphelidir.
	if c != null and c.is_visible_in_tree() and c.modulate.a > 0.85:
		var r := c.get_global_rect()
		var alan := r.size.x * r.size.y
		# Tam ekranı kaplayan kaplar (karartma, kök) örtme amaçlıdır.
		var ekran := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width", 720),
							 ProjectSettings.get_setting("display/window/size/viewport_height", 1280))
		var tam_ekran := r.size.x >= ekran.x * 0.95 and r.size.y >= ekran.y * 0.95
		if alan >= ASGARI_ALAN and not tam_ekran and _opak_zemini_var(c):
			cik.append({"ad": String(c.name), "r": r, "alan": alan, "dugum": c})
	for k in n.get_children():
		_topla(k, cik)

## YALNIZ KENDİ ZEMİNİNİ ÇİZEN KAP SAYILIR.
## Saydam bir `VBoxContainer` çocuklarının üstünde durur ama hiçbir şeyi
## ÖRTMEZ. Örten şey, arkasını kapatan bir panel/arka plandır.
## ── SINIF TİPİ "ÖRTÜYOR" DEMEK DEĞİLDİR ──────────────────────────────────
##
## Eski sürüm yalnız TÜRE bakıyordu: her `Panel`/`Button`/`ColorRect` opak
## örten sayılıyordu. Ölçülen karşı örnek (aurora-2048 `hud.gd`):
##   · skor hapları `StyleBoxFlat` bg_color alfa **0,07** — camdır, örtmez;
##   · HUD düğmeleri alfa **0,55** — yarı saydam;
##   · 640×118'lik ayar düğmesi `flat = true` + dört durumda `StyleBoxEmpty`
##     — HİÇBİR ŞEY çizmez ama 75.520 px²'lik "opak panel" sayılıyordu.
##
## Aynı körlük `probe.gd` ve `figureground.gd`'de ölçülüp düzeltilmişti
## (`_etkin_alfa`); buraya taşınmamıştı. Taşındı.
##
## Eşik 0,85: bir yüzey arkasındakini GERÇEKTEN gizliyorsa örter. Daha
## düşük alfalı yüzeyin arkası okunur, yani bilgi kaybı yoktur.
const ORTME_ALFASI := 0.85


func _etkin_alfa(c: Control) -> float:
	var a := c.modulate.a * c.self_modulate.a
	if c is ColorRect:
		return a * (c as ColorRect).color.a
	if c is Panel or c is PanelContainer or c is Button:
		# Düğmenin zemini `normal` kutusunda, panelinki `panel` kutusunda.
		var sb: StyleBox = null
		for ad in ["panel", "normal"]:
			sb = c.get_theme_stylebox(ad)
			if sb != null:
				break
		if sb == null or sb is StyleBoxEmpty:
			return 0.0
		if sb is StyleBoxFlat:
			return a * (sb as StyleBoxFlat).bg_color.a
		return a
	if c is TextureRect:
		return a if (c as TextureRect).texture != null else 0.0
	if c is NinePatchRect:
		return a if (c as NinePatchRect).texture != null else 0.0
	return a


func _opak_zemini_var(c: Control) -> bool:
	if not (c is Panel or c is PanelContainer or c is ColorRect
			or c is NinePatchRect or c is Button or c is TextureRect):
		return false
	return _etkin_alfa(c) >= ORTME_ALFASI

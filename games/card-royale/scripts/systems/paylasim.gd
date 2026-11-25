class_name Paylasim
extends RefCounted
## PAYLAŞIM KARTI — oyun anını oyuncunun ULAŞABİLECEĞİ bir dosyaya yazar.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU KADAR GEÇ BAĞLANDI
## ═══════════════════════════════════════════════════════════════════════════
##
## `addons/umuty_engine/scripts/paylasim_karti.gd` aylardır depodaydı ve
## bağlanmamıştı. Sebep sanılanın aksine kod değil, ULAŞILABİLİRLİKTİ: modül
## bir Image üretiyor ama nereye yazılacağı çağıranın işi ve Godot'ta işletim
## sistemi paylaşım sayfası YOK. Dosya oyuncunun göremediği bir yere
## yazılırsa "paylaş" düğmesi vardır, paylaşılan bir şey yoktur.
##
## CİHAZDA ÖLÇÜLDÜ (Android 13, 2026-08-29) — dört yol denendi:
##
##   user://              → /data/data/<paket>/files/   yazılır ama GİZLİ
##   SYSTEM_DIR_PICTURES  → HATA 1 (scoped storage kapatıyor)
##   SYSTEM_DIR_DOWNLOADS → /storage/emulated/0/Download/   ✓ YAZILIR
##   SYSTEM_DIR_DOCUMENTS → /storage/emulated/0/Documents/  ✓ YAZILIR
##
## İndirilenler seçildi: her telefonda "Dosyalar" uygulamasından tek dokunuşla
## açılır, kullanıcının kaydedilen dosyayı aramaya alıştığı yerdir ve oradan
## sistemin kendi paylaş menüsüne verilir. Eklenti gerektirmez.
##
## Masaüstünde aynı çağrı kullanıcının İndirilenler klasörünü verir — aynı kod
## iki platformda da doğru yere yazar.

## `paylasim_karti.gd` bir `class_name` TAŞIMIYOR, o yüzden preload şart.
## Derleme aracı bu ayrıştırma hatasını görmedi ("TEMİZ" dedi) — hata ancak
## betik GERÇEKTEN yüklendiğinde çıktı. Ders: derlemenin temiz demesi, her
## betiğin yüklendiği anlamına gelmiyor.
const KART := preload("res://addons/umuty_engine/scripts/paylasim_karti.gd")

const CERCEVE := Vector2i(1080, 1920)      # 9:16 hikâye
const SERIT_ORAN := 0.11

## Kaynağın ALT bu kadarı kırpılır. NEDEN: oyunun kendi HUD çubuğu (başlık +
## hamle/süre + düğmeler) ekranın altındadır ve marka şeridi tam onun üstüne
## oturur. Kırpılmazsa kartta oyun adı İKİ KEZ görünür ve alttaki satır
## şeritle KESİLİR — ölçüldü, ilk üretilen kartta tam olarak böyle çıktı.
## Solitaire tahtalarında o bölge zaten boş çuha; oynanıştan bir şey gitmez.
const HUD_KIRP := 0.20


## Kartı besteler ve yazar. Başarılıysa MUTLAK YOLU döndürür, yoksa "".
##
## `kaynak` ekrandan yakalanan görüntü, `baslik` oyunun adı, `alt` skor/süre
## gibi tek satırlık özet.
static func yaz(kaynak: Image, baslik: String, alt: String,
		yazi_tipi: Font = null) -> String:
	if kaynak == null:
		return ""
	var kirpik := _hud_kirp(kaynak)
	# ── DOLDUR DEĞİL SIĞDIR ──────────────────────────────────────────────
	# `DOLDUR` çerçeveyi doldurur ama TAŞAN KENARLARI KIRPAR. Ölçüldü: 720
	# genişlikteki tahta 1080×1920 çerçeveye doldurulunca soldaki ve sağdaki
	# sütunlar kesildi — kart oyununda tahtanın tamamı görünmezse paylaşılan
	# görsel oyunu YANLIŞ anlatır. `SIGDIR` her şeyi gösterir, boşluğu bant
	# rengiyle doldurur.
	#
	# Bant rengi kaynağın KENDİ kenarından örnekleniyor: sabit koyu bant,
	# yeşil çuhanın yanında görünür bir çerçeve olarak duruyordu.
	var bant := kirpik.get_pixel(2, 2)
	var kart := KART.beste(kirpik, "hikaye", KART.SIGDIR, bant)
	var yol := _hedef_yolu(baslik)
	# ── METİN GÖRÜNTÜYE ÇİZİLEMEZ, SAHNEDE ÇİZİLİR ───────────────────────
	# `Image` üstüne yazı basmanın yolu yok; yazı ancak bir viewport'ta
	# render edilir. Bu yüzden kart bir SubViewport'ta kurulup oradan
	# alınıyor — marka şeridi ve metin böylece GERÇEKTEN karta giriyor.
	var vp := SubViewport.new()
	vp.size = CERCEVE
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var tex := TextureRect.new()
	tex.texture = ImageTexture.create_from_image(kart)
	tex.size = Vector2(CERCEVE)
	vp.add_child(tex)
	_serit_yaz(vp, baslik, alt, yazi_tipi)
	# AWAIT ŞART. `_viewportu_yaz` içinde `await` var; beklemeden çağırmak
	# bir coroutine nesnesi döndürür ve o nesne HER ZAMAN doğru sayılır —
	# yani yazma başarısız olsa bile bu işlev yolu döndürürdü ve oyuncuya
	# var olmayan bir dosya bildirilirdi. Sessiz başarısızlığın ders kitabı
	# örneği; `await` olmadan bu satır ölçmeden "oldu" der.
	var oldu: bool = await _viewportu_yaz(vp, yol)
	return yol if oldu else ""


## Oyunun kendi HUD çubuğunu kartın dışında bırakır.
static func _hud_kirp(kaynak: Image) -> Image:
	var h := int(float(kaynak.get_height()) * (1.0 - HUD_KIRP))
	if h <= 0:
		return kaynak
	return kaynak.get_region(Rect2i(0, 0, kaynak.get_width(), h))


## Dosya adı ASCII'ye indirgenir. Türkçe harfler dosya sisteminde ve paylaşım
## hedeflerinde sorun çıkarıyor: "umuty-kuşatilmiş-kale.png" üretilmişti —
## hem büyük/küçük harf dönüşümü Türkçe İ/ı kuralıyla bozuluyor hem de bazı
## uygulamalar adı kırpıyor.
static func _ascii(s: String) -> String:
	var esle := {"ç": "c", "ğ": "g", "ı": "i", "ö": "o", "ş": "s", "ü": "u",
		"Ç": "c", "Ğ": "g", "İ": "i", "Ö": "o", "Ş": "s", "Ü": "u", "I": "i"}
	var out := ""
	for i in s.length():
		var k := s[i]
		k = String(esle.get(k, k)).to_lower()
		out += k if (k >= "a" and k <= "z") or (k >= "0" and k <= "9") else "-"
	while out.contains("--"):
		out = out.replace("--", "-")
	return out.strip_edges(true, true).lstrip("-").rstrip("-")


static func _hedef_yolu(baslik: String) -> String:
	var dizin := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if dizin == "":
		dizin = "user://"
	var ad := _ascii(baslik)
	# Dosya adında tarih YOK: aynı oyunun kartı her seferinde ÜSTÜNE yazılır.
	# Alternatifi, oyuncunun İndirilenler klasörünü onlarca dosyayla
	# doldurmaktı — paylaşmak istediğini bulamaz hâle gelirdi.
	return dizin.path_join("umuty-%s.png" % ad)


static func _serit_yaz(vp: SubViewport, baslik: String, alt: String,
		yazi_tipi: Font) -> void:
	var y := int(float(CERCEVE.y) * (1.0 - SERIT_ORAN))
	var b := Label.new()
	b.text = baslik
	b.position = Vector2(0, y + 22)
	b.size = Vector2(CERCEVE.x, 76)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_font_size_override("font_size", 64)
	b.add_theme_color_override("font_color", Color("#FFD98A"))
	if yazi_tipi:
		b.add_theme_font_override("font", yazi_tipi)
	vp.add_child(b)
	var a := Label.new()
	a.text = alt
	a.position = Vector2(0, y + 104)
	a.size = Vector2(CERCEVE.x, 56)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	a.add_theme_font_size_override("font_size", UiKit.PUNTO["value"])
	a.add_theme_color_override("font_color", Color(1, 1, 1, 0.86))
	if yazi_tipi:
		a.add_theme_font_override("font", yazi_tipi)
	vp.add_child(a)


## SubViewport'u ağaca takıp bir kare bekler, sonra dosyaya yazar.
## Ağaca TAKILMADAN render edilmez — bu, sessiz başarısızlığın en olası yeri.
static func _viewportu_yaz(vp: SubViewport, yol: String) -> bool:
	var kok := Engine.get_main_loop()
	if not (kok is SceneTree):
		return false
	var agac := kok as SceneTree
	agac.root.add_child(vp)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	agac.root.remove_child(vp)
	vp.queue_free()
	if img == null:
		return false
	return img.save_png(yol) == OK

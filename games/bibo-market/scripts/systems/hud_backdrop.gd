class_name HudBackdrop
extends RefCounted
## HUD okunabilirliği: her metin okumasının arkasına yarı saydam koyu plaka.
##
## NEDEN GEREKLİ — ölçüm, tahmin değil (tools/qa/standards.py, oynanış sondası):
## HUD etiketleri CANLI OYUN DÜNYASININ üstünde, arkalarında hiçbir zemin olmadan duruyordu.
## Ölçülen kontrast oranları: SKOR 1.0:1 · ÇÖREK/REKOR 1.4:1 · HP 1.9:1 · görev listesi 1.3:1
## (WCAG AA eşiği 4.5:1). 1.0:1 demek yazının zeminden AYIRT EDİLEMEDİĞİ demek — parlak bir
## sahnede okuma tamamen kayboluyor. Bu, yalnız OYNANIŞ durumunu ölçmeye başlayınca ortaya
## çıktı; menü ekranını ölçen eski sonda hiçbirini görmüyordu.
##
## a=0.82: zemin sRGB'yi ~0.18'e indirir; en koyu HUD yazısı (#FF6B57, kırmızı HP) bile
## 5.3:1 verir. Daha açık bir plaka kırmızıyı geçiremiyordu, yazıyı açmak ise "hasar"
## okumasının anlamını zayıflatırdı.

## Katmanın DOĞRUDAN çocuğu olan Label'ların arkasına plaka takar.
## Plakalar katmanın en başına eklenir (çizim sırası = çocuk sırası) → yazının ALTINDA kalır.
##
## NEDEN YALNIZ DOĞRUDAN ÇOCUKLAR: dünyanın üstünde "yüzen" okumalar katmanın doğrudan
## çocuğudur; bir Panel/Control içine yerleştirilmiş yazıların ZATEN zemini vardır
## (ör. tumble'ın sonuç paneli). Ağacın tamamını gezmek onlara ikinci bir koyu plaka
## ekleyip görünümü bozardı. Sorunlu ölçümlerin hepsi doğrudan çocuktu:
## @CanvasLayer/@Label — dash, tumble ve market'te aynı desen.
static func attach_all(layer: Node, alpha := 0.82, pad := Vector2(14.0, 6.0)) -> void:
	for c in layer.get_children():
		if c is Label:
			attach(layer, c as Label, alpha, pad)

## BİRDEN ÇOK OKUMA İÇİN TEK PLAKA.
##
## NEDEN GEREKLİ — karede gözle görüldü, sonra sebebi bulundu: `attach()` plaka
## rengini ETİKET BAŞINA seçiyor (açık yazı → koyu plaka, koyu yazı → açık
## plaka). Kural tek başına doğru, ama üst üste duran iki okumaya ayrı ayrı
## uygulanınca bibo-market'te BİRİ BEYAZ BİRİ SİYAH iki panel doğdu; ikisi
## çakıştı, üstelik beyaz olan arkadaki dükkâncının kafasını kesiyordu.
## Sahibinin "üst üste biniyor" şikâyetinin bir parçası tam olarak buydu.
##
## Aynı bloktaki okumalar TEK bir dikdörtgen paylaşmalı: hem çakışma imkânsız
## hale gelir, hem HUD tek bir nesne gibi okunur. Grup plakası her zaman KOYUDUR;
## dolayısıyla gruptaki yazılar açık renk olmalıdır (çağıran bunu sağlar).
static func attach_group(layer: Node, labels: Array, alpha := 0.82,
						 pad := Vector2(16.0, 8.0)) -> void:
	var gecerli: Array = []
	for l in labels:
		# `Label` şartı kaldırıldı: aynı bloktaki ilerleme çubuğu da plakanın
		# içinde kalmalı. Cihazda görev çubuğu plakanın ALTINDA, arka planın
		# üstünde asılı duruyordu — aynı bilgi bloğunun yarısı kutuda, yarısı
		# dışarıda. `sync` zaten yalnız `Control` özellikleri kullanıyor.
		if l is Control and is_instance_valid(l):
			gecerli.append(l)
	if gecerli.is_empty():
		return
	var p := Panel.new()
	# Kit dili (bkz. `attach` künyesi). Grup plakası her zaman KOYU: birden
	# çok okumayı tek zemine alıyor ve o okumalar karışık renkte olabilir.
	p.add_theme_stylebox_override(
		"panel", UiKit.panel_style(Color(0, 0, 0, alpha), "plate"))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(p)
	layer.move_child(p, 0)
	var sync := func() -> void:
		if not is_instance_valid(p):
			return
		var mn := Vector2(1e9, 1e9)
		var mx := Vector2(-1e9, -1e9)
		var goruntu := false
		for l in gecerli:
			if not is_instance_valid(l):
				continue
			if not l.is_visible_in_tree():
				continue
			# Boş etiket plakayı büyütmemeli; etiket olmayan (çubuk gibi)
			# denetimlerde metin kavramı yok, görünür olması yeter.
			if l is Label and (l as Label).text.strip_edges() == "":
				continue
			goruntu = true
			# ── `size` TEK BAŞINA YETMİYOR ──────────────────────────────────
			# Kaba konmuş olmayan bir `Label`in `size`ı yerleşim oturana kadar
			# 0 kalabiliyor; plaka o an hesaplanırsa metnin ÜSTÜNDEN kesiyor.
			# Cihazda görüldü (Android 16, bibo-market): görev satırı
			# "Merge 8 items 0%" plakanın alt kenarından yarıdan kesiliyordu.
			# Yetkili ölçü ikisinin BÜYÜĞÜ: yerleşim oturmuşsa `size`, henüz
			# oturmamışsa yazı tipinden hesaplanan en küçük boy.
			var gercek := Vector2(
				maxf(l.size.x, l.get_combined_minimum_size().x),
				maxf(l.size.y, l.get_combined_minimum_size().y))
			mn = mn.min(l.global_position)
			mx = mx.max(l.global_position + gercek)
		p.visible = goruntu
		if goruntu:
			_ekrana_sigdir(p, mn - pad, mx + pad)
	for l in gecerli:
		l.item_rect_changed.connect(sync)
		l.visibility_changed.connect(sync)
		l.draw.connect(sync)
	sync.call()


## ── PLAKA EKRANI AŞMAZ — İKİ DOĞUM YOLU DA BUNU KULLANIR ───────────────
##
## Plaka, etiketin sınır kutusu + `pad`. Etiket ekranın TAMAMINI kaplayınca
## pad plakayı iki yandan dışarı itiyor: ölçüldü (`tools/qa/aspect.py`,
## 2026-10-10) — bibo-market ALTI en-boy oranının altısında da 10 px
## taşıyordu. Etiket içeride kalıyor ama plakanın yuvarlatılmış köşeleri
## ekran kenarında kesiliyor ve kusur gibi okunuyor.
##
## Kusur ancak `aspect.gd` oynanışı doğrulamaya başlayınca göründü; daha
## önce MENÜ taranıyordu (bkz. KALAN_ISLER 0z-hh).
##
## TEK YERDE: `attach` ve `attach_group` iki ayrı doğum yolu. İlk düzeltmeyi
## yalnız birine koydum ve kapı hâlâ taşıyor dedi — bu depoda iki doğum
## yolundan birinin unutulması en sık tekrar eden kusur.
static func _ekrana_sigdir(p: Panel, ust_sol: Vector2, alt_sag: Vector2) -> void:
	var ekran := p.get_viewport_rect().size
	ust_sol.x = maxf(ust_sol.x, 0.0)
	ust_sol.y = maxf(ust_sol.y, 0.0)
	alt_sag.x = minf(alt_sag.x, ekran.x)
	alt_sag.y = minf(alt_sag.y, ekran.y)
	p.position = ust_sol
	p.size = (alt_sag - ust_sol).max(Vector2.ZERO)


static func attach(layer: Node, l: Label, alpha := 0.82, pad := Vector2(14.0, 6.0)) -> void:
	if l == null or not is_instance_valid(l):
		return
	var p := Panel.new()
	var st := StyleBoxFlat.new()
	# PLAKA RENGİ YAZIYA GÖRE SEÇİLİR — sabit koyu plaka HATALI olurdu.
	# bibo-market'in hedef okuması KOYU yazı kullanıyor (#10141F); arkasına siyah plaka
	# koymak kontrastı düzeltmek yerine YOK EDERDİ. Açık yazı → koyu plaka, koyu yazı →
	# açık plaka. Eşik 0.5 parlaklık.
	var fg := l.get_theme_color("font_color")
	if fg.get_luminance() > 0.5:
		st.bg_color = Color(0, 0, 0, alpha)
	else:
		st.bg_color = Color(1, 1, 1, minf(0.92, alpha + 0.06))
	# ── KİT DİLİ, TEK KAYNAKTAN ─────────────────────────────────────────
	# Eski yorum "menü kartıyla aynı yuvarlaklık ve gölge" diyordu ama
	# DEĞERLER TUTMUYORDU: menü kartı r34 + gölge 26@(0,10), buradaki r14 +
	# gölge 8@(0,3). Kurala uyulduğu SANILIYORDU. Artık biçim gerçekten tek
	# yerden (`UiKit.panel_style`) geliyor ve "plate" tonu zaten r14 +
	# gölge 8@(0,3) demek — tek fark gölge alfası 0,42 → 0,50.
	#
	# DOLGU PARAMETRE KALIR: yukarıdaki ölçülmüş mantık (açık yazı → koyu
	# plaka, koyu yazı → BEYAZ plaka) aynen korunur; kit rengi ezmez.
	p.add_theme_stylebox_override("panel", UiKit.panel_style(st.bg_color, "plate"))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(p)
	layer.move_child(p, 0)
	# SİNYALE BAĞLI, `_process` DEĞİL: oyunlar menüde/duraklamada ağacı durduruyor;
	# kare-başına eşitleme o durumlarda ÇALIŞMAZ ve plaka hiç boyutlanmaz (ölçüldü:
	# bibo-bash'te HP menüde 3.6:1'de kalmıştı, oyunda 5.3:1 iken).
	# `item_rect_changed` duraklamadan etkilenmez ve kare-başına maliyet bırakmaz.
	var sync := func() -> void:
		if not is_instance_valid(p) or not is_instance_valid(l):
			return
		var on := l.is_visible_in_tree() and l.text.strip_edges() != ""
		p.visible = on
		if on:
			# Aynı gerekçe (bkz. `attach_group`): yerleşim oturmamışsa `size`
			# 0 kalıyor ve plaka metni kesiyor.
			var boy := Vector2(
				maxf(l.size.x, l.get_combined_minimum_size().x),
				maxf(l.size.y, l.get_combined_minimum_size().y))
			_ekrana_sigdir(p, l.global_position - pad,
				l.global_position + boy + pad)
	l.item_rect_changed.connect(sync)
	l.visibility_changed.connect(sync)
	# `draw` DA GEREKLİ: Label'ın "metin değişti" sinyali yok. Boyutu SABİTLENMİŞ bir
	# etikette (ör. 680×84 toast) metin değişince dikdörtgen DEĞİŞMEZ → `item_rect_changed`
	# hiç tetiklenmez → plaka görünmez kalır. Ölçüldü: dash'in ipucu satırı bu yüzden
	# 1.0:1'de takılı kalmıştı. Çizim sinyali metin her güncellendiğinde gelir.
	l.draw.connect(sync)
	sync.call()

extends SceneTree
## MENÜDEKİ HER SATIRA KAYDIRARAK ULAŞILABİLİYOR MU?
##
## OLAY: `menu_view.gd` uzun listeyi `ScrollContainer`a alıyor ve birincil
## düğmeleri sabit bir alt şeritte tutuyor. İki ayrı kısaltma birden
## uygulanmıştı:
##     pencere:  offset_bottom = -alt_pay
##     içerik:   custom_minimum_size.y = gereken - alt_pay
## `ScrollContainer`ın kaydırabileceği en fazla miktar `içerik − pencere`
## olduğu için, içerikten de `alt_pay` düşülünce en alttaki `alt_pay`
## piksellik bölüm HİÇBİR kaydırma konumunda görünmüyordu. Cihaz karesinde
## son görünen satır (TAŞLAR) yarısından kesiliyordu ve altındakiler yoktu.
##
## Çökme yok, hata yok, kapılar yeşil — ayar erişilmez. Sessiz yol kusuru.
##
## ÖLÇÜT: kaydırma sonuna kadar itildiğinde, kaydırma içindeki EN ALTTAKİ
## çocuğun alt kenarı görünür pencerenin içinde kalmalı.
##
## Exit 0 = PASS.
## Görüntü alanı KASITLI KISA: kaydırma yolu ancak içerik karta sığmayınca
## kuruluyor. Tam boy bir pencerede test hiçbir şey ölçmeden "temiz" derdi —
## bu deponun en pahalı kusur sınıfı tam olarak o.
const EKRAN := Vector2i(1280, 520)

var _f := 0
var _mv: Node = null

func _process(_d: float) -> bool:
	_f += 1
	if _f == 1:
		root.set_size(EKRAN)
		return false
	if _f == 2:
		_kur()
		return false
	if _f < 5:
		return false
	_olc()
	return true


func _kur() -> void:
	var betik := load("res://scripts/ui/menu_view.gd")
	if betik == null:
		print("[erisim] menu_view.gd yüklenemedi")
		quit(1)
		return
	_mv = betik.new()
	if _mv.get_script() == null:
		print("[erisim] menu_view betiksiz geldi (ayrıştırma hatası?)")
		quit(1)
		return
	root.add_child(_mv)
	if _mv is Control:
		(_mv as Control).set_anchors_preset(Control.PRESET_FULL_RECT)
		(_mv as Control).size = Vector2(EKRAN)
	_mv.call("setup", null)


func _olc() -> void:
	var kaydir: ScrollContainer = _bul(_mv)
	if kaydir == null:
		# BU BİR BAŞARI DEĞİL: ölçülecek yol hiç kurulmamış demektir.
		print("[erisim] KAYDIRMA KURULMADI — %dx%d penceresinde bile liste sığdı; "
			% [EKRAN.x, EKRAN.y] + "test ölçmeden geçemez")
		quit(1)
		return

	var icerik: Control = kaydir.get_child(0) as Control
	if icerik == null:
		print("[erisim] kaydırma içeriği yok")
		quit(1)
		return

	var en_alt := 0.0
	var ad := ""
	for c in icerik.get_children():
		if c is Control:
			var r := (c as Control)
			var b: float = r.position.y + maxf(r.size.y, r.custom_minimum_size.y)
			if b > en_alt:
				en_alt = b
				ad = r.get_class() + ":" + String(r.get("text") if r.get("text") != null else "")
	var icerik_boy: float = icerik.custom_minimum_size.y
	if en_alt > icerik_boy + 0.5:
		print("[erisim] ERİŞİLMEZ: en alttaki öğe %.0f px'de bitiyor ama kaydırma "
			% en_alt + "içeriği %.0f px — aradaki %.0f px'e hiç ulaşılamaz (%s)"
			% [icerik_boy, en_alt - icerik_boy, ad])
		quit(1)
		return
	print("[erisim] içerik %.0f px, en alttaki öğe %.0f px'de bitiyor · hepsine ulaşılıyor"
		% [icerik_boy, en_alt])
	quit(0)


func _bul(n: Node) -> ScrollContainer:
	if n is ScrollContainer:
		return n as ScrollContainer
	for c in n.get_children():
		var r := _bul(c)
		if r != null:
			return r
	return null

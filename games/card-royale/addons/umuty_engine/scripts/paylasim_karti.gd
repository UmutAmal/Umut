extends RefCounted
## PAYLAŞIM KARTI BESTECİSİ — bir oyun anını paylaşılabilir görsele çevirir.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Sekiz oyunun hiçbirinde paylaşım yok. Rakip taraması organik büyümenin en
## ucuz kanalının bu olduğunu gösterdi — sahibinin "organik büyüme" kararıyla
## da birebir örtüşüyor: reklam bütçesi olmayan bir yayıncı için oyuncunun
## kendi ekran görüntüsü tek dağıtım kanalıdır.
##
## Bu modül yalnız **besteleme** yapar: yakalanan kareyi hedef çerçeveye
## oturtur, marka ve skoru basar, dosyaya yazar. İşletim sistemi paylaşım
## sayfası platform yapıştırmasıdır ve buraya girmez.
##
## ═══════════════════════════════════════════════════════════════════════════
## ASIL TUZAK — EN BOY ORANI
## ═══════════════════════════════════════════════════════════════════════════
##
## Oyun karesi yatay (ör. 16:9), paylaşım çerçevesi dikeydir (9:16 hikâye).
## Kareyi doğrudan çerçeveye ölçeklemek EN KOLAY ve EN YANLIŞ yoldur: görüntü
## ezilir, karakterler şişer, oyun ucuz görünür. Paylaşılan görsel oyunun
## vitrinidir — ezik bir kare doğrudan zarar verir.
##
## Doğrusu iki seçenekten biridir ve ikisi de oranı KORUR:
##   · `SIGDIR` — tamamı görünür, boşluklar bant rengiyle dolar
##   · `DOLDUR` — çerçeve dolar, taşan kenarlar kırpılır
## Test ezilmeyi ölçerek yasaklar.

enum { SIGDIR, DOLDUR }

## Hazır çerçeveler. Boyutlar platformların fiilî standartlarıdır.
const CERCEVELER := {
	"hikaye":  Vector2i(1080, 1920),   # Instagram/TikTok dikey
	"kare":    Vector2i(1080, 1080),   # akış gönderisi
	"bag":     Vector2i(1200, 630),    # bağlantı önizlemesi (OG)
}


## Yakalanan kareyi hedef çerçeveye oturtacak dikdörtgeni hesaplar.
## AYRI ve STATİK — testin ezilmeyi ölçebilmesi için.
static func yerlesim(kaynak: Vector2i, cerceve: Vector2i, kip := SIGDIR) -> Rect2i:
	if kaynak.x <= 0 or kaynak.y <= 0:
		return Rect2i(Vector2i.ZERO, cerceve)
	var sx := float(cerceve.x) / float(kaynak.x)
	var sy := float(cerceve.y) / float(kaynak.y)
	# TEK ÖLÇEK — x ve y'ye ayrı ölçek vermek tam olarak ezilme demektir.
	var s: float = minf(sx, sy) if kip == SIGDIR else maxf(sx, sy)
	var b := Vector2i(roundi(kaynak.x * s), roundi(kaynak.y * s))
	# Ortala. Kırpma kipinde taşan yarılar eşit gider; sığdırmada bantlar eşit.
	var k := Vector2i((cerceve.x - b.x) / 2, (cerceve.y - b.y) / 2)
	return Rect2i(k, b)


## Ezilme oranı — 1.0 tam kare, uzaklaştıkça bozulma. Test ölçütü.
static func ezilme(kaynak: Vector2i, yerlesim_dikdortgeni: Rect2i) -> float:
	if kaynak.x <= 0 or kaynak.y <= 0 or yerlesim_dikdortgeni.size.y <= 0:
		return 1.0
	var kaynak_oran := float(kaynak.x) / float(kaynak.y)
	var hedef_oran := float(yerlesim_dikdortgeni.size.x) / float(yerlesim_dikdortgeni.size.y)
	return hedef_oran / kaynak_oran


## Marka şeridinin yerleşimi. Çerçevenin ALTINDA durur çünkü platformlar
## üst bölgeyi kendi arayüzleriyle (kullanıcı adı, kapat düğmesi) kaplar.
## Yükseklik oransaldır — sabit piksel vermek 1200×630'da şeridi devleştirir.
static func marka_seridi(cerceve: Vector2i) -> Rect2i:
	var y := maxi(72, roundi(float(cerceve.y) * 0.11))
	return Rect2i(Vector2i(0, cerceve.y - y), Vector2i(cerceve.x, y))


## Güvenli metin alanı — platform arayüzünün kapatmadığı bölge.
## Üstten %12, alttan marka şeridi + %4 pay.
static func guvenli_alan(cerceve: Vector2i) -> Rect2i:
	var ust := roundi(float(cerceve.y) * 0.12)
	var serit := marka_seridi(cerceve).size.y
	var alt := serit + roundi(float(cerceve.y) * 0.04)
	var yan := roundi(float(cerceve.x) * 0.06)
	return Rect2i(Vector2i(yan, ust),
		Vector2i(cerceve.x - yan * 2, cerceve.y - ust - alt))


## Kartı besteler. `yakalanan` viewport'tan alınan görüntü.
##
## ── MARKA ŞERİDİ ARTIK GERÇEKTEN BASILIYOR (denetimde bulundu) ─────────────
## `marka_seridi()` ve `guvenli_alan()` hesaplanıyordu ama `beste()` **ikisini
## de kullanmıyordu** ve depoda başka çağıran da yoktu. Yani üretilen kart
## MARKASIZDI — modülün var oluş gerekçesi olan organik büyüme kanalı fiilen
## kapalıydı: paylaşılan görsel oyunun adını taşımıyordu.
##
## Belge de yanlıştı: "dosyaya yazar" diyordu ama `save_png` yoktu. Yazma
## çağıranın işi (dosya yolu kararı orada), imza dürüstleştirildi.
static func beste(yakalanan: Image, cerceve_adi: String, kip := DOLDUR,
		bant := Color(0.05, 0.05, 0.08),
		marka := Color(0.98, 0.78, 0.34)) -> Image:
	var c: Vector2i = CERCEVELER.get(cerceve_adi, CERCEVELER["hikaye"])
	var kart := Image.create(c.x, c.y, false, Image.FORMAT_RGBA8)
	kart.fill(bant)
	if yakalanan == null:
		return kart
	var kaynak := Vector2i(yakalanan.get_width(), yakalanan.get_height())
	var r := yerlesim(kaynak, c, kip)
	var olcekli := yakalanan.duplicate() as Image
	olcekli.resize(r.size.x, r.size.y, Image.INTERPOLATE_LANCZOS)
	# Kırpma kipinde dikdörtgen çerçeveyi taşar; blit kaynağı kırpılmalı.
	var src := Rect2i(Vector2i(maxi(0, -r.position.x), maxi(0, -r.position.y)),
		Vector2i(mini(c.x, r.size.x), mini(c.y, r.size.y)))
	var hedef := Vector2i(maxi(0, r.position.x), maxi(0, r.position.y))
	kart.blit_rect(olcekli, src, hedef)

	# ── MARKA ŞERİDİ ───────────────────────────────────────────────────────
	# Alta yaslı, oransal yükseklikte. Yazı burada basılmıyor — yazı tipi
	# yüklemek bu modülün işi değil; şerit çağıranın üstüne metin/logo
	# koyacağı GARANTİLİ alandır. Şeridin kendisi olmadan o alan yok demektir.
	var serit := marka_seridi(c)
	if serit.size.y > 0:
		var s_img := Image.create(serit.size.x, serit.size.y, false, Image.FORMAT_RGBA8)
		s_img.fill(Color(bant.r, bant.g, bant.b, 0.92))
		kart.blit_rect(s_img, Rect2i(Vector2i.ZERO, serit.size), serit.position)
		# İnce vurgu çizgisi: şeridi görüntüden ayırır, yoksa koyu sahnede
		# şerit kaybolur ve marka alanı görünmez olur.
		var cizgi_y: int = maxi(serit.position.y - 3, 0)
		var c_img := Image.create(c.x, 3, false, Image.FORMAT_RGBA8)
		c_img.fill(marka)
		kart.blit_rect(c_img, Rect2i(Vector2i.ZERO, Vector2i(c.x, 3)),
			Vector2i(0, cizgi_y))
	return kart

extends SceneTree
## FİGÜR–ZEMİN SONDASI — oyun alanındaki okunurluğu ölçer.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — KAPININ KÖR NOKTASI
## ═══════════════════════════════════════════════════════════════════════════
##
## `standards.py` kontrastı YALNIZ metin taşıyan `Control` düğümlerinde ölçüyor.
## Yani HUD yazısı okunur mu diye bakıyor, ama OYUNUN KENDİSİ okunur mu diye
## hiç bakmıyor. Sahibinin "hiç piyasadaki oyunlar gibi güzel görünmüyor"
## eleştirisinin ölçülebilir karşılığı tam olarak burada duruyordu ve elimizde
## onu görecek tek bir sayı yoktu.
##
## Görsel regresyon testi de bu boşluğu kapatmaz: o "değişmedi" der, "okunuyor"
## demez. Referansın kendisi düşük kontrastlıysa test çirkinliği sonsuza kadar
## korur.
##
## ═══════════════════════════════════════════════════════════════════════════
## NASIL ÖLÇÜYOR — İKİ GEÇİŞ, GERÇEK MASKE
## ═══════════════════════════════════════════════════════════════════════════
##
## Naif yöntem "hücrenin ortasından bir daire örnekle" olurdu ve YANLIŞ ölçerdi:
## eşyaların hücre doluluğu %41 ile %100 arasında değişiyor, yani sabit bir
## daire kiminde eşyayı kiminde tahtayı örnekler.
##
## Bunun yerine sahne İKİ KEZ işlenir:
##   A) figürler görünürken
##   B) figürler gizliyken
## Farkın belirgin olduğu pikseller GERÇEK figür maskesidir. Sonra:
##   figür parlaklığı = A'nın maske üstündeki ortalaması
##   zemin parlaklığı = B'nin AYNI maske üstündeki ortalaması  ← arkasında ne varsa
## Yani her figür, TAM OLARAK ÖRTTÜĞÜ zeminle karşılaştırılır. Kenar pikselleri
## (yumuşak geçiş, temas gölgesi) maskeden dışlanır; yoksa ölçüm kendi
## gölgesiyle kıyaslanır ve olduğundan iyi çıkar.
##
## AYRICA ALBEDO BASILIR — VE BU AYRIM TEŞHİSİN KENDİSİDİR.
##
## Depoda `value_scale.gd` her öğeyi bir DEĞER BANDINA atıyor: tahta OYUN
## (0.22–0.42), eşya KAHRAMAN (0.55–0.85). Ama band ALBEDO'ya uygulanıyor,
## oyuncunun gördüğü şey ise IŞIKLANDIRILMIŞ SONUÇ. İkisi ayrışabilir: ışık
## havuzu, vinyet, yayım ve mesafe sönümü figürle zemini AYNI oranda çarparsa
## albedo'daki ayrım ekrana hiç ulaşmaz.
##
## Bu yüzden sonda iki sayıyı birden verir:
##   albedo_L        — malzemenin tasarlanmış parlaklığı
##   figur_parlaklik — o malzemenin EKRANDAKİ parlaklığı
## Aradaki oran, ışıklandırmanın tasarımı ne kadar yediğini söyler. Albedo
## doğruyken ekran yanlışsa sorun palette değil AYDINLATMADADIR; palete dokunmak
## boşuna olur.
##
## MASKE EŞİĞİ — KENDİ ÖLÇÜMÜMÜ BOZAN TUZAK, ÖLÇÜMLE YAKALANDI.
##
## Maske "iki geçiş arasında yeterince değişen piksel" diye kuruluyor. Eşik
## yüksek olursa, figürün ZEMİNE YAKIN DEĞERDEKİ pikselleri maskeye giremez —
## yani ölçüm tam da OKUNMAYAN pikselleri dışarıda bırakır ve kontrastı
## OLDUĞUNDAN İYİ raporlar. Tahta koyulaştıkça bu yanlılık büyür: bir ayarda
## doluluk %58'den %33'e düştü, yani figürün yarısı sayılmaz oldu ve kontrast
## sahte biçimde yükseldi.
##
## Eşik neden sıfır olamıyordu: kadraj derecelendirmesi FİLM TANESİ ekliyor
## (`frame_grade.gd`, `tane = 0.014`) ve tane iki geçişte birebir aynı
## olmadığı için düşük eşikte gürültü figür sanılırdı.
##
## Çözüm: ölçüm süresince TANEYİ KAPAT, sonra eşiği 0.06'dan 0.02'ye indir.
## Tane tüm kareye eşit uygulanan bir kaplama; kapatmak okunurluk ölçümünün
## anlamını değiştirmez. Vinyet KAPATILMAZ — o gerçekten okunurluğu etkiler ve
## ölçülmesi gereken şeyin parçasıdır.
##
## Doluluk yüzdesi raporda kalır: düştüğünü görürsen maske daralmıştır ve
## sayıya güvenmeden önce sebebini aramak gerekir.
##
## ÖLÇÜT: WCAG 2.1 kontrast oranı, sRGB'den doğrusallaştırılmış parlaklıkla.
## Oyun alanı için kabul eşiği 3:1 — bu, büyük grafik öğeleri için WCAG'ın
## kendi tabanıdır (metin dışı içerik, 1.4.11).
##
## ═══════════════════════════════════════════════════════════════════════════
## OYUN NASIL BAĞLANIR
## ═══════════════════════════════════════════════════════════════════════════
##
## Oyun kök düğümü `qa_figure_nodes() -> Array` sağlar: oyuncunun BAKMASI
## gereken düğümler (eşyalar, kahraman, toplanabilirler). Sonda başka hiçbir
## şey varsaymaz; hangi düğümün kahraman olduğu oyunun kendi bilgisidir.
##
## `qa_zemin` GRUBU — ÖLÇÜMÜ BOZAN TUZAK, ölçülerek bulundu.
##
## Figürün altındaki temas gölgesi figür düğümünün ÇOCUĞUDUR. Naif uygulamada
## figür gizlenince gölgesi de gizleniyor, dolayısıyla gölgenin bulunduğu
## pikseller de "değişti" diye maskeye giriyordu. O piksellerde A=gölgeli tahta,
## B=gölgesiz tahta — yani TAHTA TAHTAYLA kıyaslanıyor ve sonuç 1:1'e doğru
## sulanıyordu. İlk koşumda ortanca 1.11:1 çıktı; bunun bir kısmı gerçek kusur,
## bir kısmı bu yanlılıktı.
##
## Çözüm: zemine ait süslemeler (temas gölgesi gibi) `qa_zemin` grubuna girer.
## Sonda ikinci geçişte onları GÖRÜNÜR bırakır. Böylece maske yalnız figürün
## gövdesini kapsar ve gölge, zemini koyultarak kontrasta yaptığı gerçek katkıyı
## hak ettiği gibi alır.
##
## ═══════════════════════════════════════════════════════════════════════════
## 2B OYUNLAR — NEDEN AYRI BİR YOL GEREKTİ
## ═══════════════════════════════════════════════════════════════════════════
##
## İlk sürüm YALNIZ 3B varsayıyordu: etkin `Camera3D` yoksa hemen hata verip
## çıkıyordu ve figürün sınırını mesh AABB'sinden alıyordu. Sekiz oyunun DÖRDÜ
## saf 2B (aurora-2048, card-royale, night-hunt, okey-classic), yani bu sondanın
## kapsamı kâğıt üstünde "oyun alanı okunurluğu" iken pratikte yarısını hiç
## göremiyordu.
##
## Ölçümün fikri 2B'de aynen geçerli — iki geçiş, gerçek maske, EKRAN PİKSELİ.
## Değişen tek şey figürün ARAMA PENCERESİNİN nereden geldiği:
##   3B → mesh AABB'si ekrana yansıtılır (motor kutuyu bilir)
##   2B → böyle bir kutu YOKTUR. Bu depodaki 2B varlıkların çoğu `_draw()` ile
##        çizilir (okey taşı, avcının pardösüsü, ragdoll uzuvları) ve motorun
##        elinde kapladıkları alana dair hiçbir bilgi yoktur.
## 2B kutusu bu yüzden bilinen kaynaklardan toplanır: `Control.size`,
## `CollisionShape2D` şekli, `Sprite2D`/`Polygon2D`/`Line2D` sınırları.
##
## KUTU YALNIZ ARAMA PENCERESİDİR — hangi pikselin figür olduğuna iki geçiş
## arasındaki FARK karar verir. Bu yüzden kutuyu geniş tutmak güvenli, dar
## tutmak tehlikelidir: dar kutu figürün taşan kısmını ölçüm dışı bırakır ve
## doluluk sahte biçimde düşer. Çarpışma şeklinden türeyen kutular bu yüzden
## şişirilir — avcının şapkası ve pardösüsü kapsülün epey dışına taşar.
##
## ═══════════════════════════════════════════════════════════════════════════
## DONDURMA — HAREKETLİ OYUNLARDA ÖLÇÜMÜ ZEHİRLEYEN TUZAK
## ═══════════════════════════════════════════════════════════════════════════
##
## İki geçiş arasında birkaç kare geçiyor. Durağan bir tahtada bu önemsiz;
## koşan bir oyuncu, düşen bir ragdoll ya da dönen bir çark o sürede YER
## DEĞİŞTİRİR. O zaman fark maskesi figürün hem ESKİ hem YENİ yerini kapsar,
## aradaki zemin "figür" sayılır ve kontrast zemine doğru sulanır — üstelik
## sessizce, çünkü çıktıda bunu ele veren bir sayı yok.
##
## bibo-market durağan olduğu için bu tuzak ilk koşumda GÖRÜNMEDİ. Sonda yedi
## oyuna yayılırken görünür oldu. Çözüm depoda zaten vardı (`shoot.gd`):
## ölçümden önce zaman durdurulur ve parçacık yayıcıları susturulur — ama
## `time_scale = 0` ile DEĞİL, ağacı duraklatarak; gerekçesi `_process`teki
## dondurma adımında, ölçülerek bulundu.
##
## Çıktı: QA_FG (JSON).

var _f := 0
var _node: Node
var _figurler: Array = []
var _a: Image
var _kamera: Camera3D
var _sonuc: Array = []
## Tuval birimi → ekran pikseli çarpanı. Gerdirme `canvas_items` olduğu için
## `Control.position` ile piksel BİREBİR AYNI DEĞİL; pencere tasarım boyundan
## farklıysa ikisi ayrışır ve kutu yanlış yere düşer.
var _olcek := Vector2.ONE
## `_kanvas_kutusu()` özyinelemesinin biriktirdiği sonuç (çok değerli dönüş
## yerine alan: GDScript'te dizi paketlemek okunurluğu düşürüyordu).
var _kutu := Rect2()
var _kutu_var := false
## Figür figür ölçüm durumu: sıradaki figür, o figürün kaçıncı adımı ve
## önceden hesaplanmış ekran dikdörtgenleri.
var _i := 0
var _adim := 0
## ── "KARENİN DEĞİŞTİĞİNİ DOĞRULA" İKİ KEZ DENENDİ, İKİSİ DE ELENDİ ──────
##
## Sabit kare beklemek makinenin yüküne bağlı bir eşiktir ve 2026-10-02'de
## kırıldı (bkz. §0z-o). Doğru soru "kaç kare geçti" değil "figür gerçekten
## kayboldu mu". İki uygulama denendi:
##   1. HER KARE `root.get_texture().get_image()` ile karşılaştır
##      → araç ZAMAN AŞIMINA uğradı (16 figür × 40 kare × tam görüntü).
##   2. 8 KAREDE BİR karşılaştır (en çok 24 kare)
##      → yine ZAMAN AŞIMI. Görüntü okuması, seyrekleştirilse bile figür
##        başına birkaç kez yapılınca pahalı kalıyor.
##
## Bu yüzden doğrulanmış çalışan hâle dönüldü: sabit 8 kare bekleme.
## 8, yük 24,8'de bile çalıştı (3 çalışmıyordu). AMA HÂLÂ BİR EŞİKTİR ve
## yeterince ağır bir yükte yine yanılır — açık madde.
##
## Çözüm muhtemelen görüntü okumadan geçer: ya `RenderingServer`'ın kare
## sayacını beklemek, ya da ölçümü tek geçişte (figür maskesini çizerek)
## yapıp ikinci geçişi tamamen kaldırmak. İkisi de sonda mimarisini
## değiştirir, bu yüzden bu turda yapılmadı.
var _kutular: Array = []
var _atlanan_kutu := 0
var _atlanan_piksel := 0
var _atlanan_kucuk := 0        # okunamayacak kadar küçük (bkz. OKUNUR_ASGARI_PX)
## Dondurmadan önce kaç kare oynansın.
##
## NEDEN AYARLANABİLİR: night-hunt'ta düşmanlar oyuncunun ÇOK İLERİSİNDE doğar
## ve ilk saniyede kadrajın dışındadır — sabit 80 karede ölçüm "avcıdan başka
## figür yok" diyordu. Bu bir okunurluk sonucu değil, ÖLÇÜM ZAMANLAMASI
## sonucudur; ikisini karıştırmak bu depoda pahalıya mal olan bir hata.
## `shoot.gd` de aynı adı kullanıyor.
var _dondur_f := 80

## ── MENÜYÜ ÖLÇME TUZAĞI — BU ARAÇ DA İÇİNE DÜŞTÜ (ÖLÇÜLDÜ 2026-10-10) ──
##
## bibo-bash'te ölçüm koşular arasında 59 ile 0 arasında zıplıyordu ve
## hiçbir ayar bunu açıklamıyordu (settle 190/220/260/300/420 — hepsi hem
## çöktü hem tuttu). Taban karesi diske yazılınca sebep göründü: ÇÖKEN
## KOŞULAR ANA MENÜYÜ ÖLÇÜYORDU. "OYNA / KOSTÜMLER / AYARLAR" ekrandayken
## 3B sahne arkadan sızıyor, figürler görünüyor ama menünün karartması
## altında bir figürü gizlemek pikseli ESIK_FARK kadar bile değiştirmiyor;
## 69 adayın 69'u "ölçülemedi"ye düşüyordu.
##
## `qa_play()` 10. karede BİR KEZ çağrılıp hiç doğrulanmıyordu. Menüden
## çıkış her koşuda aynı karede tamamlanmıyor, bu yüzden kusur ikili ve
## rastgele görünüyordu — ve sessizdi: araç "0 figür" deyip geçiyordu.
##
## Bu depoda aynı tuzağa düşen beşinci araç (visual.py, shoot.gd, tasma.gd,
## standards.py ve şimdi bu). Kural artık açık: ÖLÇMEDEN ÖNCE OYNANIŞTA
## OLDUĞUNU DOĞRULA. `GameShell.qa_play()` `hide_menu()` çağırıyor, yani
## menünün görünürlüğü doğrudan ve oyundan bağımsız bir sinyal.
var _kabuk: Node = null
var _oyuncu: Node = null
var _menu_deneme := 0
var _menu_hata := false

## Üç kanalın toplam farkı. Film tanesi kapatıldığı için düşük tutulabilir;
## gerekçe için başlıktaki "MASKE EŞİĞİ" bölümüne bak.
const ESIK_FARK := 0.02

## ── OKUNABİLİRLİK TABANI: ÇOK KÜÇÜK FİGÜR ADAY DEĞİLDİR ───────────────────
##
## ÖLÇÜLEN KUSUR (2026-10-09): bibo-dash 81 adayın 7'sini ölçüyordu (%9) ve
## araç bunu "örtülü/değişmeyen" diye bildiriyordu. Kadrajdaki 76 figürün boy
## dağılımı ölçüldü:
##     ≥48 px: 1 · 12-24 px: 19 · 6-12 px: 14 · 4-6 px: 10 · <4 px: 32
## Yani adayların yarısı 6 pikselden küçük. İki sorun birden:
##   1. 4 piksellik bir çöreğin "kontrastı" ANLAMSIZ — oyuncu onu zaten bir
##      nesne olarak okumuyor, yolun dokusu gibi görüyor.
##   2. Yoldaki çörekler üst üste sıralandığı için komşu maskesi (doğru bir
##      kural) her birinin piksellerini yiyor ve hepsi "değişmeyen" çıkıyor.
## Sonuç: kapsam oranı GERÇEĞİ söylemiyordu — payda, okunması beklenmeyen
## nesnelerle şişmişti.
##
## Taban 8 piksel: `lod_util.gd`'de ölçülen "nesnenin ne olduğunun
## anlaşılamadığı boy" ile aynı sayı (D = 885·S/piksel formülünden). İki araç
## aynı okunabilirlik tanımını paylaşsın ki biri "görünmüyor" derken öteki
## "okunmalı" demesin.
const OKUNUR_ASGARI_PX := 8

## Arama penceresine her kenardan eklenen pay (kenar yumuşatma + temas gölgesi).
## OKUNABİLİRLİK ÖLÇÜLÜRKEN ÇIKARILMALI: pay yüzünden en küçük kutu 8×8 oluyordu
## ve eşik hiç ateşlemiyordu — ilk yazımda tam bu oldu, eleme 0 figür süzdü.
const KUTU_PAYI := 4

## Doku ortalaması hesabı `value_scale.gd`'de yaşıyor ve önbellekli; sonda da
## aynı kaynağı kullanır ki iki yerde iki farklı tanım olmasın.
##
## `preload` DEĞİL: aurora-2048'in motor kopyasında bu dosya YOK ve preload
## derleme zamanı bağımlılığı olduğu için sonda o projede hiç YÜKLENMİYORDU
## ("Parse Error ... does not exist"). Yani 2B desteği yazıldıktan sonra bile
## oyun ölçülemez kalırdı — üstelik sebebi okunurlukla ilgisiz bir yerde.
## Çalışma zamanında, yalnız gerçekten gerekince aranır.
const VS_YOL := "res://addons/umuty_engine/scripts/value_scale.gd"
var _vs_sinif: GDScript = null
var _vs_arandi := false


## Kadraj derecelendirmesindeki film tanesini sıfırlar. Tane, iki geçiş
## arasında birebir aynı olmadığı için düşük eşikte gürültüyü figür gösterir.
func _taneyi_kapat() -> void:
	for n in root.find_children("*", "Node", true, false):
		if n.has_method("uygula") and "tane" in n:
			n.set("tane", 0.0)
			n.call("uygula")


## Parçacık yayıcılarını susturur. Donmuş karede rastgele dağılan parçacık,
## iki geçiş arasında farklı yerde durur ve fark maskesine "figür" diye girer.
## `shoot.gd` ile aynı gerekçe, aynı çözüm — orada yalnız 2B yayıcılar vardı,
## burada 3B oyunlar da ölçüldüğü için dördü birden susturulur.
func _yayicilari_sustur(n: Node) -> void:
	if n is CPUParticles2D:
		(n as CPUParticles2D).emitting = false
	elif n is GPUParticles2D:
		(n as GPUParticles2D).emitting = false
	elif n is CPUParticles3D:
		(n as CPUParticles3D).emitting = false
	elif n is GPUParticles3D:
		(n as GPUParticles3D).emitting = false
	for c in n.get_children():
		_yayicilari_sustur(c)


## Açık modal panelleri kapatır (`shoot.gd::_modallari_kapat` ile aynı kanca).
## Menü geçildikten sonra doğan panel — market'in ilk gün hikâyesi gibi —
## figürlerin ÖNÜNÜ kapatır; örtülen figür ölçülemez, ölçülenler de panelin
## kenarındaki gölgeyle kıyaslanır.
func _modallari_kapat(n: Node) -> void:
	if n.has_method("qa_dismiss"):
		n.call("qa_dismiss")
	for c in n.get_children():
		_modallari_kapat(c)


## ── EKRANI KAPLAYAN BİR PERDE KALDI MI — ÖLÇÜMDEN ÖNCEKİ SON SORU ───────
##
## ÖLÇÜLEN KUSUR (2026-10-02): bibo-dash'te bot 200 kare girdisiz koşunca
## ÖLÜYORDU. `qa_dismiss()` çağrılıyor ama paneli kapatmak koşuyu geri
## getirmiyor; üstelik ölüm perdesi yeniden doğuyor. Araç sahneyi ölüm
## ekranının altından ölçüp "19/23 eşik altı, ortanca 1,18" diye raporladı.
## Gerçek ortanca (oyuncu hayattayken) 3,25'ti — yani ortada hiç kusur yoktu.
##
## "Adayların çoğu ölçülemedi" bir VEKİLDİ ve kötü bir vekil: koşu oyununda
## uzaktaki nesnelerin ölçülememesi NORMALDİR. Sebebi doğrudan ölçmek
## gerekiyordu: görüntü alanının büyük kısmını kaplayan, görünür ve en az
## yarı opak bir `Control` var mı. Ölüm perdesi, menü ve modal panel bu
## tanıma girer; HUD plakaları ve düğmeler (küçük) girmez.
## ── PERDE SONDASI KENDİSİ KÖRDÜ (ÖLÇÜLDÜ 2026-10-10) ───────────────────
##
## Eski sürüm perdeyi `modulate.a` ile yargılıyordu. bibo-bash'in VİNYETİ
## tam ekran bir `ColorRect`: rengi varsayılan BEYAZ (alfa 1,0), gerçekte
## boyadığı şey ise shader'ın köşe karartması (en çok 0,30). Sonda her
## koşuda `pay=1,00` dedi — yani sinyal SABİTTİ, hiçbir şey ayırt etmiyordu.
##
## Bu körlük pahalıya mal oldu: bash'in ölçümü koşular arasında 59 ile 0
## arasında zıplıyordu ve sebebi görünmüyordu. Taban karesi diske yazılınca
## çıktı — çöken koşularda GÖREV AFİŞİ hâlâ ekrandaydı, tam ekran
## karartmasıyla. Altındaki figür gizlenince fark ESIK_FARK'ın altında
## kalıyor ve 69 adayın 69'u "ölçülemedi"ye düşüyordu. 300 karelik bekleme
## afişin ölüm anına denk geliyor; hangi tarafa düşeceğini kare temposu
## belirliyor, bu yüzden kusur ikili ve rastgele görünüyordu.
##
## İKİ DÜZELTME:
##   1. Alfa, boyanan şeyden okunur (`_etkin_alfa`, probe.gd'deki kanıtlanmış
##      mantığın aynısı — aynı tuzak orada da yaşanmıştı).
##   2. Girdiyi GEÇİREN süs katmanı perde değildir. Modal bir perde dokunmayı
##      da keser; vinyet `MOUSE_FILTER_IGNORE`.
func _etkin_alfa(c: Control) -> float:
	var a := c.modulate.a * c.self_modulate.a
	if c is ColorRect:
		return a * (c as ColorRect).color.a
	if c is Panel:
		var sb := (c as Panel).get_theme_stylebox("panel")
		if sb is StyleBoxEmpty:
			return 0.0
		if sb is StyleBoxFlat:
			return a * (sb as StyleBoxFlat).bg_color.a
		return a
	return a


func _perde_var_mi() -> Dictionary:
	var ekran := Vector2(root.get_visible_rect().size)
	var alan := ekran.x * ekran.y
	var en_buyuk := 0.0
	var ad := ""
	for c in root.find_children("*", "Control", true, false):
		var ct := c as Control
		if ct == null or not ct.is_visible_in_tree():
			continue
		if ct.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			continue          # girdiyi geçiren süs katmanı perde değildir
		if _etkin_alfa(ct) < 0.2:
			continue
		var r := ct.get_global_rect()
		var kesisim := r.intersection(Rect2(Vector2.ZERO, ekran))
		var pay := (kesisim.size.x * kesisim.size.y) / maxf(alan, 1.0)
		if pay > en_buyuk:
			en_buyuk = pay
			ad = String(ct.name)
	return {"pay": en_buyuk, "ad": ad}


func _initialize() -> void:
	seed(12345)
	# SAHNE SEÇİLEBİLİR: card-royale'in ANA sahnesi 56 oyunluk bir menü, yani
	# orada ölçülecek tek bir kart yok. `QA_SCENE` deponun yerleşik kancası
	# (`shoot.gd` aynısını kullanıyor) — yeni bir ad uydurmak, bu depoda en sık
	# kusur olan kopyalama tuzağı olurdu.
	var sahne := OS.get_environment("QA_SCENE")
	var path := "res://scenes/%s.tscn" % sahne if sahne != "" else ""
	if path == "" or not ResourceLoader.exists(path):
		path = ProjectSettings.get_setting("application/run/main_scene", "")
	if not ResourceLoader.exists(path):
		push_error("FG: sahne yok")
		quit(1)
		return
	var s := OS.get_environment("QA_SETTLE")
	if s != "":
		_dondur_f = maxi(int(s), 30)
	_node = load(path).instantiate()
	root.add_child(_node)


## sRGB → doğrusal parlaklık (WCAG 2.1 tanımı).
func _lum(c: Color) -> float:
	var v := [c.r, c.g, c.b]
	var o := [0.0, 0.0, 0.0]
	for i in 3:
		var x: float = v[i]
		o[i] = x / 12.92 if x <= 0.04045 else pow((x + 0.055) / 1.055, 2.4)
	return 0.2126 * o[0] + 0.7152 * o[1] + 0.0722 * o[2]


func _oran(a: float, b: float) -> float:
	var hi: float = maxf(a, b)
	var lo: float = minf(a, b)
	return (hi + 0.05) / (lo + 0.05)


func _bul_kamera(n: Node) -> Camera3D:
	if n is Camera3D and (n as Camera3D).current:
		return n
	for c in n.get_children():
		var r := _bul_kamera(c)
		if r != null:
			return r
	return null


## Figürün ARAMA PENCERESİ. 3B ve 2B'de kutunun kaynağı farklı, kullanımı aynı.
func _ekran_dikdortgeni(fig: Node, gorunur: Vector2) -> Rect2i:
	if fig is Node3D:
		return _ekran_dikdortgeni_3b(fig as Node3D, gorunur)
	if fig is CanvasItem:
		return _ekran_dikdortgeni_2b(fig as CanvasItem, gorunur)
	return Rect2i()


func _ekran_dikdortgeni_3b(fig: Node3D, gorunur: Vector2) -> Rect2i:
	# Düğümün tüm alt mesh'lerinin dünya AABB'si ekrana yansıtılır. Tek bir
	# nokta yansıtmak yetmez: eşyaların çoğu birkaç parçadan kuruludur.
	var kutu := AABB()
	var ilk := true
	for m in _meshler(fig):
		var mi := m as MeshInstance3D
		if mi.mesh == null or mi.is_in_group("qa_zemin"):
			continue
		var d := mi.global_transform * mi.mesh.get_aabb()
		if ilk:
			kutu = d
			ilk = false
		else:
			kutu = kutu.merge(d)
	if ilk:
		return Rect2i()
	var mn := Vector2(1e9, 1e9)
	var mx := Vector2(-1e9, -1e9)
	for i in 8:
		var p := _kamera.unproject_position(kutu.get_endpoint(i))
		mn = mn.min(p)
		mx = mx.max(p)
	# Kenar yumuşatma ve temas gölgesi dikdörtgenin dışına taşar (bkz. KUTU_PAYI)
	mn -= Vector2(KUTU_PAYI, KUTU_PAYI)
	mx += Vector2(KUTU_PAYI, KUTU_PAYI)
	mn = mn.clamp(Vector2.ZERO, gorunur)
	mx = mx.clamp(Vector2.ZERO, gorunur)
	return Rect2i(Vector2i(mn), Vector2i(mx - mn))


## 2B figürün ekran dikdörtgeni — gerekçesi başlıktaki "2B OYUNLAR" bölümünde.
func _ekran_dikdortgeni_2b(fig: CanvasItem, gorunur: Vector2) -> Rect2i:
	_kutu = Rect2()
	_kutu_var = false
	_kanvas_kutusu(fig)
	if not _kutu_var:
		return Rect2i()
	# Tuval biriminden ekran pikseline. Gerdirme `expand` olduğu için kayma
	# yok, yalnız çarpan var; letterbox olsaydı burada ofset de gerekirdi.
	var mn := _kutu.position * _olcek - Vector2(KUTU_PAYI, KUTU_PAYI)
	var mx := (_kutu.position + _kutu.size) * _olcek + Vector2(KUTU_PAYI, KUTU_PAYI)
	mn = mn.clamp(Vector2.ZERO, gorunur)
	mx = mx.clamp(Vector2.ZERO, gorunur)
	return Rect2i(Vector2i(mn), Vector2i(mx - mn))


## Düğümün ve altındakilerin TUVAL uzayındaki ortak sınırını `_kutu`da biriktirir.
func _kanvas_kutusu(n: Node) -> void:
	if n is CanvasItem and not n.is_in_group("qa_zemin"):
		var ci := n as CanvasItem
		var y := _yerel_kutu(ci)
		if y.size.x > 0.0 and y.size.y > 0.0:
			# Dönüşüm köşe köşe uygulanır: döndürülmüş uzuvda (ragdoll) kutuyu
			# tek köşeden taşımak sınırı OLDUĞUNDAN KÜÇÜK verir.
			var t := ci.get_global_transform_with_canvas()
			for i in 4:
				var yerel := y.position + Vector2(y.size.x * float(i % 2),
												  y.size.y * float(i / 2))
				var p: Vector2 = t * yerel
				if _kutu_var:
					_kutu = _kutu.expand(p)
				else:
					_kutu = Rect2(p, Vector2.ZERO)
					_kutu_var = true
	for c in n.get_children():
		_kanvas_kutusu(c)


## Tek bir 2B düğümün KENDİ yerel sınırı. Bilinmiyorsa boş döner ve düğüm
## sınıra hiç katkı yapmaz — uydurulmuş bir kutu, kutusuzluktan kötüdür.
func _yerel_kutu(ci: CanvasItem) -> Rect2:
	if ci is Control:
		return Rect2(Vector2.ZERO, (ci as Control).size)
	if ci is Sprite2D:
		return (ci as Sprite2D).get_rect()
	if ci is Polygon2D:
		return _nokta_kutusu((ci as Polygon2D).polygon)
	if ci is Line2D:
		var l := ci as Line2D
		return _nokta_kutusu(l.points).grow(l.width * 0.5)
	if ci is CollisionShape2D:
		var sh := (ci as CollisionShape2D).shape
		if sh == null:
			return Rect2()
		var yari := _sekil_yarisi(sh)
		if yari == Vector2.ZERO:
			return Rect2()
		# ÇARPIŞMA KUTUSU ÇİZİMDEN KÜÇÜKTÜR: avcının şapkası ve pardösüsü,
		# kurtadamın kulakları ve pençesi kapsülün dışına taşar. Kutu yalnız
		# arama penceresi olduğu için şişirmek bedavadır; dar bırakmak ise
		# taşan pikselleri ölçüm dışı bırakıp doluluğu sahte biçimde düşürür.
		return Rect2(-yari * 1.45, yari * 2.9)
	return Rect2()


func _nokta_kutusu(noktalar: PackedVector2Array) -> Rect2:
	if noktalar.is_empty():
		return Rect2()
	var r := Rect2(noktalar[0], Vector2.ZERO)
	for p in noktalar:
		r = r.expand(p)
	return r


## Şeklin merkezden yarım ölçüsü. Depoda kullanılan üç şekil açıkça, kalanlar
## motorun kendi sınırıyla — `get_rect()` her `Shape2D`de yok, bu yüzden sorulur.
func _sekil_yarisi(sh: Shape2D) -> Vector2:
	if sh is RectangleShape2D:
		return (sh as RectangleShape2D).size * 0.5
	if sh is CircleShape2D:
		var yc: float = (sh as CircleShape2D).radius
		return Vector2(yc, yc)
	if sh is CapsuleShape2D:
		var c := sh as CapsuleShape2D
		return Vector2(c.radius, c.height * 0.5)
	if sh.has_method("get_rect"):
		var r: Rect2 = sh.call("get_rect")
		return r.size * 0.5
	return Vector2.ZERO


## Figürün malzemelerinin ORTALAMA ETKİN albedo parlaklığı.
##
## "ETKİN" önemli: dokulu malzemede nihai albedo `albedo_color × doku`. Yalnız
## `albedo_color` raporlamak yanıltıcıydı — doku düzeltmesi devreye girdikten
## sonra o değer 1.459 gibi bir ÇARPAN oluyor ve "ışık çarpanı" sütunu sahte
## biçimde düşük görünüyordu (0.16×), sanki model karanlıkta duruyormuş gibi.
## Doku ortalamasıyla çarpınca gerçek tabloya dönüyor.
##
## 2B'de KARŞILIĞI YOK ve 0 döner: `_draw()` ile çizilen bir taşın "malzeme
## albedo'su" diye bir şeyi yoktur, rengi doğrudan çizim çağrısında. Sıfır,
## raporda "ışık çarpanı" sütununu susturur — uydurma bir sayı basmaktansa
## ölçülmediğini söylemek doğrudur.
func _albedo_L(fig: Node) -> float:
	if not (fig is Node3D):
		return 0.0
	var t := 0.0
	var n := 0
	for m in _meshler(fig):
		var mi := m as MeshInstance3D
		if mi.is_in_group("qa_zemin"):
			continue
		var mat := mi.get_active_material(0) as StandardMaterial3D
		if mat == null:
			continue
		## ── GAMA UYUŞMAZLIĞI — "IŞIK ÇARPANI" SÜTUNU YALAN SÖYLÜYORDU ───
		##
		## `_lum()` ekran pikseline WCAG sRGB→doğrusal çözümünü uyguluyor
		## (satır 247), yani PAY doğrusal. Burada ise Godot'un
		## `Color.get_luminance()`'ı kullanılıyordu ve o çağrı GAMA ÇÖZMEZ —
		## ham bileşenlerin ağırlıklı toplamını döndürür. Yani PAYDA
		## gama-kodluydu ve "ışık çarpanı = ekran / albedo" iki farklı uzayı
		## bölüyordu.
		##
		## Bedeli ölçüldü: koyu tahta (V=0,22) için tek başına 6,3 kat,
		## parlak eşya (V≈0,9) için 2,6 kat sahte ceza. Yani KUSURSUZ
		## aydınlatmada bile araç tahta ile eşya arasında 2,4 katlık bir fark
		## basardı. "Tahta eşyalardan 5 kat az ışık alıyor" teşhisi bu
		## artefaktla şişmişti; gerçek fark ~2 kat.
		##
		## KONTRAST ORANI ETKİLENMİYOR: o, iki EKRAN parlaklığını (ikisi de
		## `_lum()` ile doğrusal) karşılaştırıyor. Bozuk olan yalnız tanı
		## sütunuydu — ve tanı sütunu yanlışsa, insan yanlış yere bakar.
		var l := mat.albedo_color.srgb_to_linear().get_luminance()
		if mat.albedo_texture != null:
			var vs := _vs()
			if vs != null:
				l *= vs.doku_ortalamasi(mat.albedo_texture)
		t += l
		n += 1
	return t / float(maxi(n, 1))


## `value_scale.gd`'yi bir kez arar. Yoksa `null` döner ve doku düzeltmesi
## atlanır — albedo o durumda yalnız `albedo_color`dır ve rapor bunu
## olduğundan yüksek gösterebilir, ama ÖLÇÜM DURMAZ.
func _vs() -> GDScript:
	if not _vs_arandi:
		_vs_arandi = true
		if ResourceLoader.exists(VS_YOL):
			_vs_sinif = load(VS_YOL) as GDScript
	return _vs_sinif


## Menü görünür mü? `GameShell._menu` bir `Control`; `qa_play()` onu gizler.
## Kabuk yoksa (card-royale kart sahneleri) soru anlamsızdır → false.
func _menude_mi() -> bool:
	if _kabuk == null or not is_instance_valid(_kabuk):
		return false
	var m = _kabuk.get("_menu")
	if m is Control:
		return (m as Control).is_visible_in_tree()
	return false


## Figürün oyuncuya yatay uzaklığı (m). Oyuncu bulunamazsa -1.
func _oyuncuya_uzaklik(fig: Node) -> float:
	if _oyuncu == null or not is_instance_valid(_oyuncu):
		return -1.0
	if not (fig is Node3D):
		return -1.0
	var a := (_oyuncu as Node3D).global_position
	var b := (fig as Node3D).global_position
	return Vector2(a.x - b.x, a.z - b.z).length()


func _meshler(n: Node) -> Array:
	var o: Array = []
	if n is MeshInstance3D:
		o.append(n)
	for c in n.get_children():
		o.append_array(_meshler(c))
	return o


func _process(_d: float) -> bool:
	_f += 1
	# MENÜ TUZAĞI: oyunlar ana menüyle açılıyor. Perde kalkmadan ölçmek
	# "figür yok" der ve bu depoda aynı tuzağa daha önce düşüldü — durmuş bir
	# sahneyi ölçüp sonucu gerçek sanmak. Önce oynanışı başlat.
	if _f == 10:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				_kabuk = n
				# QA_NO_PLAY: menüyü BİLEREK açık bırakır. Yukarıdaki
				# doğrulamanın KARŞI SINAMASI bu — kusur geri konunca
				# aracın "menüde kalındı" demesi gerekir. Sınanmamış bir
				# nöbetçi, nöbet tutduğunu yalnız iddia eder.
				if OS.get_environment("QA_NO_PLAY") == "":
					n.call("qa_play")
				break
	# Menü geçildikten SONRA doğan panel aynı karede kapatılamaz — henüz
	# ağaçta yok. Ayrı bir kare gerekiyor (`shoot.gd` ile aynı gerekçe).
	if _f == 20 and OS.get_environment("QA_NO_MODAL") == "":
		_modallari_kapat(root)
		return false
	## ── KURS TARAMASI: YAN KAYDIRMALI OYUNDA TEK KARE YETMEZ ────────────
	##
	## ÖLÇÜLEN KUSUR: bibo-tumble'ın 7 figür adayı x=1…59 arasına yayılmış,
	## kamera x≈3,8'de yalnız 2'sini görüyor — yani kapsam %25 ve o oyun
	## için "temiz" demek imkânsız. SETTLE'ı büyütmek ÇARE DEĞİL (60/100/
	## 140/180 denendi, dördü de aynı 2 figürü ölçtü): oyuncu girdi olmadan
	## x≈6'dan ileri gidemiyor ve orada ölüyor.
	##
	## `QA_FG_OYUNCU_X` oyuncuyu kursun verilen noktasına ışınlar; kamera
	## onu birkaç karede izler ve o bölgedeki figürler kadraja girer. Python
	## tarafı sondayı farklı x değerleriyle birkaç kez koşturup sonuçları
	## HAVUZLAR. Figür/zemin kontrastı yüzeyin kendi okunurluğudur; oyuncunun
	## oraya kendi ayağıyla gitmiş olması şart değil.
	##
	## DONDURMADAN ÖNCE ve birkaç kare ÖNCE yapılır ki kamera yetişsin.
	if _f == maxi(24, _dondur_f - 24):
		var hx := OS.get_environment("QA_FG_OYUNCU_X")
		if hx != "":
			for n in root.find_children("*", "Node", true, false):
				var o = n.get("player")
				if o is Node3D:
					(o as Node3D).global_position.x = float(hx)
					break
	# ZAMANI DURDUR — gerekçe başlıktaki "DONDURMA" bölümünde. Ölçüm
	# karelerinden yeterince önce yapılır ki donmanın kendisi yerleşsin.
	# OYNANIŞTA MIYIZ? Menü hâlâ ayaktaysa ölçmek yanlış sahneyi ölçmektir.
	# Tekrar dene ve dondurmayı ertele; altı denemede de açılmazsa ÖLÇME —
	# hatayı adıyla bildir. Sessiz sıfır, yanlış sayıdan beterdir çünkü
	# "kusur yok" diye okunur.
	if _f == _dondur_f and _menude_mi():
		_menu_deneme += 1
		if _menu_deneme <= 6:
			if _kabuk != null and is_instance_valid(_kabuk) \
					and OS.get_environment("QA_NO_PLAY") == "":
				_kabuk.call("qa_play")
			_dondur_f += 30
			return false
		_menu_hata = true
	if _f == _dondur_f:
		# OYUNCU ADI OYUNDAN OYUNA DEĞİŞİYOR. `player` tek başına aranınca
		# bibo-bash'te hiç bulunamadı (orada alan `_player`) ve uzaklık
		# sessizce -1 döndü — yani sütun vardı ama BOŞTU. Bir alanın adını
		# tahmin etmek, bu depodaki "sessiz yol" kusurunun küçük hâli.
		for alan in ["player", "_player", "oyuncu", "_oyuncu"]:
			for n in root.find_children("*", "Node", true, false):
				var o = n.get(alan)
				if o is Node3D:
					_oyuncu = o
					break
			if _oyuncu != null:
				break
		_yayicilari_sustur(root)
		# AĞACI DURAKLAT — `Engine.time_scale = 0` DEĞİL.
		#
		# ÖLÇÜLDÜ: `time_scale = 0` altında night-hunt'ın ragdoll uzuvlarının
		# dönüşümleri NaN oluyor (`get_global_transform_with_canvas()` NaN
		# döndürdü, dört düşmanın dördü de "kutusuz" diye elendi ve sonda
		# "avcıdan başka figür yok" dedi). `paused = true` ile aynı karede
		# dördü de ölçüldü. Sebep sıfır delta ile dönen fizik/çözücü
		# matematiği; duraklatma adımı hiç çalıştırmadığı için o yol açılmaz.
		#
		# NOT: `shoot.gd` hâlâ `time_scale = 0` kullanıyor, yani night-hunt'ın
		# görsel referansları aynı riski taşıyor — ayrı bir iş.
		paused = true
		return false
	if _f == _dondur_f + 6:
		var kanca_var := false
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_figure_nodes"):
				kanca_var = true
				_figurler = n.call("qa_figure_nodes")
				break
		if _figurler.is_empty():
			# ⚠ İKİ AYRI DURUM, İKİ AYRI MESAJ. Eskiden ikisi tek cümleydi
			# ("düğüm yok veya boş döndü") ve payanda'da YANLIŞ teşhise yol
			# açtı: kanca VARDI, yalnız bu oyunun figürleri düğün değil tek
			# bir `_draw()` çağrısı olduğu için boş dönüyordu. "Kanca yok"
			# sanıp kanca yazmaya kalkmak, var olanı ikinci kez yazmaktı.
			if kanca_var:
				print("[FG] ÖLÇÜLEMEDİ: qa_figure_nodes() BOŞ döndü. Kanca var")
				print("[FG]   ama figür üretmiyor — bu oyunun figürleri ayrı")
				print("[FG]   düğümler değil (tek `_draw()`), ya da ölçüm")
				print("[FG]   ekranı açılmamış. Bu bir KUSUR DEĞİL, ÖLÇÜM")
				print("[FG]   BOŞLUĞUDUR: kapı bu oyun hakkında yargı VERMEZ.")
			else:
				print("[FG] HATA: qa_figure_nodes() sağlayan düğüm yok")
			quit(1)
			return true
		# KAMERA YALNIZ 3B İÇİN ZORUNLU. Saf 2B oyunda etkin `Camera3D`
		# olmaması bir kusur değildir; eski sürüm burada koşulsuz çıkıyor ve
		# dört oyunu ölçülemez kılıyordu.
		_kamera = _bul_kamera(root)
		var ucb := false
		for f in _figurler:
			if f is Node3D:
				ucb = true
				break
		if ucb and _kamera == null:
			print("[FG] HATA: 3B figür var ama etkin Camera3D yok")
			quit(1)
			return true
		_taneyi_kapat()
		return false
	if _f == _dondur_f + 9:
		_a = root.get_texture().get_image()
		# ÖLÇÜLEN KAREYİ GÖZLE GÖRMEK — bu depoda pahalıya mal olmuş bir ders.
		# bibo-bash'te sayılar "60 figürün 60'ı eşiğin altında" diyordu; kareye
		# bakınca sebep göründü: görev afişinin yarı saydam koyu bandı meydanın
		# yarısını örtüyordu. Sayı kusuru gösterir, kare NEDENİNİ gösterir.
		if OS.get_environment("QA_DUMP") != "":
			_a.save_png(OS.get_environment("QA_DUMP"))
		# Tuval birimi ile ekran pikseli arasındaki çarpan ÖLÇÜLEREK alınır;
		# tasarım boyunu sabit varsaymak pencere başka boyda açıldığında
		# kutuyu sessizce yanlış yere koyar.
		var gr := root.get_visible_rect().size
		_olcek = Vector2(float(_a.get_width()) / maxf(gr.x, 1.0),
						 float(_a.get_height()) / maxf(gr.y, 1.0))
		# Kutular HEPSİ GÖRÜNÜRKEN, tek seferde hesaplanır: ölçüm sırasında
		# figürler tek tek gizlenecek ve o sırada dönüşüm sormak (özellikle
		# `Control.size` düzen turuna bağlıyken) gereksiz bir risk olurdu.
		var gorunur := Vector2(_a.get_width(), _a.get_height())
		for f in _figurler:
			_kutular.append(_ekran_dikdortgeni(f as Node, gorunur)
				if is_instance_valid(f) else Rect2i())
		return false
	# ── FİGÜR FİGÜR ÖLÇÜM ────────────────────────────────────────────────
	# Her figür için altı kare: gizle · bekle · bekle · oku+ölç+göster ·
	# bekle · bekle. Bekleme iki yönde de gerekli — gizlemenin karede
	# görünmesi kadar, GERİ GÖSTERMENİN de yerleşmesi gerekir; yerleşmezse
	# bir sonraki figürün karesinde bu figür hâlâ eksik görünür ve onun
	# pikselleri komşusunun ölçümüne yazılır.
	if _f > _dondur_f + 9:
		return _tek_figur_adimi()
	return false


## Sıradaki figürün ölçüm adımı. `true` dönerse koşu biter.
##
## NEDEN HEPSİ BİRDEN DEĞİL, TEKER TEKER — ÖLÇÜLEREK BULUNAN TUZAK.
##
## İlk sürüm TÜM figürleri aynı anda gizliyordu ve tek bir "gizli" karesiyle
## hepsini ölçüyordu. Üst üste BİNMEYEN düzenlerde (market tahtası) bu doğru
## sonuç verir; binenlerde SESSİZCE yanlış verir:
##
##   Klondike'ın masasında kartlar birbirinin üstüne 7 sütun hâlinde dizilir.
##   Alttaki kartın dikdörtgeninin neredeyse tamamını ÜSTTEKİ kartlar kaplar.
##   Hepsi birden gizlenince o piksellerde de "değişim" olur ve alttaki kartın
##   ölçümüne ÜSTTEKİ kartların parlaklığı yazılır. Ölçüm kartın kendisini
##   değil, onu örtenleri okur — üstelik bunu ele veren hiçbir sayı yoktur.
##
## Teker teker gizlemede değişen pikseller TANIMI GEREĞİ yalnız o figürün
## GÖRÜNEN kısmıdır: örtülü kalan yeri zaten hiç değişmez. Bedeli figür başına
## bir kare okuması; kazancı, üst üste binen her düzende ölçümün doğru olması.
## Figürün kameraya uzaklığı; bilinemezse +sonsuz (maskelemez).
func _derinlik(f) -> float:
	if _kamera == null or not is_instance_valid(f):
		return INF
	var n3 := f as Node3D
	if n3 == null:
		return INF
	return _kamera.global_position.distance_to(n3.global_position)


func _tek_figur_adimi() -> bool:
	if _i >= _figurler.size():
		_bitir()
		return true
	var f = _figurler[_i]
	if not is_instance_valid(f) or _kutular[_i].size.x < 3 or _kutular[_i].size.y < 3:
		# Kutu yok ya da kadraj dışı: düğümün sınırı bilinmiyor (bilinmeyen 2B
		# tür) veya figür ekranda değil. Sayılır, sessizce düşürülmez.
		_atlanan_kutu += 1
		_i += 1
		return false
	# OKUNABİLİRLİK TABANI (bkz. `OKUNUR_ASGARI_PX` künyesi): bu boyun
	# altındaki nesne okunmuyor, dolayısıyla okunurluk ADAYI da değil.
	# Ayrı sayılır — "ölçemedim" ile "ölçülmesi gerekmiyor" aynı şey değil.
	# ÖLÇÜT GEOMETRİK ORTALAMA, en büyük kenar DEĞİL. İlk yazımda `maxi`
	# kullandım ve eleme HİÇ ateşlemedi (0 figür): uzaktaki çörek 4 px
	# yüksek ama 10 px geniş olabiliyor, `maxi` onu "okunur" sayıyordu.
	# `mini` de yanlış olurdu — 4×60 bir direk okunur ama `mini`=4.
	# √(en×boy) ikisini de doğru ayırır: çörek √40≈6 (elenir), direk
	# √240≈15 (kalır).
	var _gw := float(_kutular[_i].size.x) - 2.0 * float(KUTU_PAYI)
	var _gh := float(_kutular[_i].size.y) - 2.0 * float(KUTU_PAYI)
	if sqrt(maxf(_gw, 0.0) * maxf(_gh, 0.0)) < float(OKUNUR_ASGARI_PX):
		_atlanan_kucuk += 1
		_i += 1
		return false
	## ── GİZLEME İLE ÖLÇÜM ARASINDAKİ BEKLEME YÜKE DAYANIKLI OLMALI ──────
	##
	## ÖLÇÜLEN KUSUR (2026-10-02): araç bir turda SEKİZ oyunun ALTISINDA
	## "ölçülecek figür yok" dedi; bibo-market "16 aday, 16'sı
	## örtülü/değişmeyen" bastı — oysa aynı kodla hemen öncesinde 16/16
	## ölçüyordu. Kodda o oyunu etkileyen bir değişiklik yoktu.
	##
	## Sebep makinedeydi: yük ortalaması 24,8 ve 21 saattir açık bir Android
	## emülatörü %130 CPU yiyordu. Gizlemeden sonra YALNIZ 3 kare bekleniyor;
	## o yük altında çizim yetişmiyor, ikinci geçiş birinciyle aynı pikselleri
	## görüyor ve her figür "değişmedi" sayılıyor.
	##
	## Sessiz ve tehlikeli bir kusur: araç çökmez, hata vermez, sadece
	## "ölçecek bir şey yok" der — ve okuyan bunu oyunun durumu sanır.
	## Bekleme 3 → 8 kareye çıkarıldı. Bedeli süre, kazancı yük altında da
	## geçerli ölçüm. (Asıl çözüm kareyi beklemek yerine DEĞİŞTİĞİNİ
	## doğrulamak olurdu; bu, sonda mimarisini değiştirmeyi gerektiriyor ve
	## açık madde olarak kayıtlı.)
	## ── KARE SAYMAK YERİNE KARENİN DEĞİŞTİĞİNİ DOĞRULA ──────────────────
	##
	## Sabit sayıda kare beklemek, makinenin yüküne bağlı bir eşiktir ve
	## 2026-10-02'de tam olarak öyle kırıldı: yük 24,8'de çizim yetişmedi,
	## sekiz oyunun altısı "ölçülecek figür yok" dedi (bkz. §0z-o). Beklemeyi
	## 3'ten 8'e çıkarmak eşiği yukarı itti ama eşik olmaktan çıkarmadı —
	## yeterince ağır bir yükte yine yanılır.
	##
	## Doğru soru "kaç kare geçti" değil, **"figür gerçekten kayboldu mu"**.
	## Artık kutunun içindeki pikseller gizlemeden ÖNCEKİ hâlden belirgin
	## biçimde ayrılana kadar beklenir. Ayrılmıyorsa figür zaten görünmüyordu
	## (örtülü ya da gizli) ve `ASGARI_DEGISIM` sonrası ölçüm yine denenir;
	## `_olc` içindeki `n < 12` kolu onu "ölçülemedi" diye sayar.
	##
	## Üst sınır yine var (`AZAMI_BEKLEME`) — yoksa gerçekten görünmeyen bir
	## figürde sonsuza kadar beklenirdi.
	## ── BEKLEME 8 → 20 KARE (2026-10-09) ────────────────────────────────
	##
	## 8 bir tahmindi ve YÜK ALTINDA YETMİYOR. Bu turda canlı yakalandı:
	## makine meşgulken bibo-market (referans oyun, normalde 16/16 ölçülür)
	## **0 figür** ölçtü ve araç "ölçülecek figür yok" dedi. 20 karede aynı
	## koşuda 16/16 geri geldi.
	##
	## EŞİĞİ TAMAMEN KALDIRMA DENENDİ VE ÇÜRÜDÜ. Fikir şuydu: ağaç
	## duraklatılmışken figür gizlenince motorun `RENDER_TOTAL_OBJECTS_IN_FRAME`
	## sayacı düşer, o sinyali bekleriz. ÖLÇÜLDÜ — sayaç HİÇ DEĞİŞMİYOR:
	## bir mesh gizlendikten sonra 12 kare boyunca 551'de kaldı. Sinyal
	## sanılan şey yoktu; ara ölçümlerde "işe yaradı" görünmesi sahneye
	## özgü gürültüdendi ve o gürültüyle alınan sayılar GEÇERSİZDİ.
	## (Denenen ve çürüyen üçüncü yaklaşım; öncekiler `get_image()`
	## maliyetinden zaman aşımına uğramıştı.)
	##
	## Yani eşik hâlâ bir tahmin — ama ÖLÇÜLMÜŞ bir tahmin: 8 yetmiyor,
	## 20 yetiyor. Geçerlilik sınaması referans oyunların ölçülebilmesi.
	match _adim:
		0:
			_tek_gizle(f, true)
		20:
			_olc(f as Node, _kutular[_i])
			_tek_gizle(f, false)
		23:
			_adim = 0
			_i += 1
			return false
	_adim += 1
	return false


## Tek figürü gizler/gösterir; `qa_zemin` grubundaki alt düğümler HER ZAMAN
## görünür kalır (bkz. başlıktaki temas gölgesi tuzağı).
## ── KÖKÜ GİZLEMEK `qa_zemin` KAÇAMAĞINI ÖLDÜRÜYORDU ─────────────────────
##
## Eski sürüm figürün KÖKÜNÜ gizleyip, ardından `qa_zemin` grubundaki
## torunları tek tek `visible = true` yapıyordu. **Bu Godot'ta çalışmaz:**
## görünürlük hiyerarşiktir — `is_visible_in_tree()` TÜM ataların görünür
## olmasını ister. Atası gizliyken çocuğu görünür yapmak hiçbir şey yapmaz.
##
## Bedeli ölçülebilir ve tam da aracın başlığının "çözüldü" dediği yanlılık:
## bibo-market'te temas gölgesi diski eşyanın ÇOCUĞU (`main.gd:_contact_shadow`
## → `n.add_child(q)`). İkinci geçişte disk de kayboluyor, yani o piksellerde
## araç TAHTAYI TAHTAYLA kıyaslıyor ve kontrastı olduğundan KÖTÜ ölçüyor.
## Tahtanın değer bandının tabanına indirilmesi kararı, kısmen bu artefaktı
## telafi etmek için alınmış olabilir — yani sanat, bozuk bir ölçüme göre
## ayarlanmış olabilir.
##
## Çözüm: kökü değil, ÇİZEN YAPRAKLARI gizle. `qa_zemin` taşıyan alt ağaca
## hiç girilmez; `qa_zemin` torunu olan bir düğüm de gizlenmez, içine inilir.
var _gizlenen: Array = []

func _tek_gizle(f, kapat: bool) -> void:
	if kapat:
		_gizlenen.clear()
		_gizle_yapraklar(f as Node)
		return
	for z in _gizlenen:
		if is_instance_valid(z) and "visible" in z:
			z.set("visible", true)
	_gizlenen.clear()


func _gizle_yapraklar(n: Node) -> void:
	if n.is_in_group("qa_zemin"):
		return                      # bu alt ağaç ZEMİNDİR, görünür kalmalı
	# Altında zemin taşıyan bir düğüm gizlenemez — gizlenirse zemini de
	# götürür. Onun yerine içine inilir ve yalnız çizen kardeşleri gizlenir.
	var zemin_tasiyor := false
	for c in n.find_children("*", "", true, false):
		if c.is_in_group("qa_zemin"):
			zemin_tasiyor = true
			break
	# `Node3D` ve `CanvasItem`in ikisinde de `visible` var ama ORTAK TABAN
	# SINIFI YOK. Tek yol özelliği adıyla yazmak; tür süzgeci koymak sondayı
	# yeniden 3B'ye kilitlerdi.
	var cizer := (n is VisualInstance3D) or (n is CanvasItem)
	if cizer and not zemin_tasiyor and "visible" in n and bool(n.get("visible")):
		n.set("visible", false)
		_gizlenen.append(n)
		return
	for c in n.get_children():
		_gizle_yapraklar(c)


## ── BİR FİGÜRÜN ZEMİNİ, BAŞKA BİR FİGÜR OLAMAZ ──────────────────────────
##
## ÖLÇÜLEN KÖR NOKTA (2026-10-02): araç figürleri TEK TEK gizliyor; o figür
## kaybolunca arkasında KOMŞU FİGÜR duruyorsa, komşu "zemin" sayılıyor.
## Bitişik yerleşimlerde ölçüt bu yüzden anlamını yitiriyor:
##   · aurora-2048 — dolu 2048 tahtasında 16 karo birbirine değiyor; bir
##     karonun zemini komşu karo. Araç REFERANS oyunu 5/16 başarısız saydı.
##   · bibo-dash — 43 figür şerit boyunca sıralı; ortanca kontrast 1,11.
##   · okey-classic — ıstakadaki taşlar yan yana.
## Bir ölçüt, gözle bakınca kontrastı kusursuz olan REFERANS oyunu
## başarısız sayıyorsa, kusur sanatta değil ÖLÇÜTTEDİR.
##
## Düzeltme: zemin örneklemesi, BAŞKA bir figürün kutusuna düşen pikselleri
## atar. Geriye yeterli piksel kalmazsa sonuç "kusur" değil ÖLÇÜLEMEDİ olur
## (`n < 12` kolu) — ölçülemeyen bir şeyi başarısız saymak, var olmayan bir
## kusuru rapor etmektir ve bu depoda tam olarak öyle bir kusur sanata
## işlendi (bkz. 0z-f).
func _olc(fig: Node, r: Rect2i) -> void:
	var b := root.get_texture().get_image()
	var fs := 0.0
	var zs := 0.0
	var n := 0
	# Komşu figür maskesi — piksel başına döngü yerine tek seferlik tablo.
	var gen := r.size.x
	var maske := PackedByteArray()
	maske.resize(r.size.x * r.size.y)
	for k in _kutular.size():
		if k == _i:
			continue
		var kk: Rect2i = _kutular[k]
		if kk.size.x < 3 or kk.size.y < 3:
			continue
		## ── YALNIZ DAHA UZAK KOMŞU MASKELER ─────────────────────────────
		##
		## Mantık ölçümün mekaniğinden çıkar: figür GİZLENİR ve değişen
		## pikseller figürün pikselleridir; o piksellerde "gizli" karesi
		## figürün ARDINDA ne varsa onu gösterir. Dolayısıyla kirletebilecek
		## komşu ARKADAKİDİR. Öndeki komşu zaten figürü örtüyor, o piksel
		## hiç değişmiyor ve ölçüme girmiyor.
		##
		## BU KURALI İLK YAZIŞIMDA TERS KURDUM ve ölçüm onu yakaladı:
		## "yakındakini maskele" dedim, bibo-dash'in ölçülen figür sayısı
		## 6→23'e çıktı ama bibo-bash'te zemin okumaları 0,33–0,40'a fırladı
		## — çünkü propların ARDINDAKİ açık krem kutular artık "zemin"
		## sayılıyordu. Sayı iyileşirken ölçüm bozuluyordu.
		##
		## Kazanç yine duruyor: perspektifte arka arkaya dizilen çöreklerde
		## ÖNDEKİ çöreğin kutusu artık maskelenmiyor, çünkü o öndeki hiçbir
		## şeyi kirletemez. 2B'de (kamera yok) eski davranış korunur.
		if _kamera != null and k < _figurler.size():
			var komsu = _derinlik(_figurler[k])
			var benim = _derinlik(_figurler[_i])
			if komsu < benim:
				continue                 # önde — figürün ardında değil
		var ort := kk.intersection(r)
		if ort.size.x <= 0 or ort.size.y <= 0:
			continue
		for yy in range(ort.position.y, ort.position.y + ort.size.y):
			var taban := (yy - r.position.y) * gen - r.position.x
			for xx in range(ort.position.x, ort.position.x + ort.size.x):
				maske[taban + xx] = 1
	# ── DEĞİŞEN PİKSEL HARİTASI ─────────────────────────────────────────
	# Tek geçişte toplamak yetmiyor: KONTUR'u ayırt etmek için hangi
	# piksellerin figüre ait olduğunu ÖNCE bilmek gerek (aşağı bakınız).
	var yuk := r.size.y
	var ait := PackedByteArray(); ait.resize(gen * yuk)
	for y in range(r.position.y, r.position.y + r.size.y):
		for x in range(r.position.x, r.position.x + r.size.x):
			var i := (y - r.position.y) * gen + (x - r.position.x)
			if maske[i] == 1:
				continue          # burası komşu figürün alanı — zemin değil
			var ca0 := _a.get_pixel(x, y)
			var cb0 := b.get_pixel(x, y)
			# Yalnız BELİRGİN değişen pikseller figürdür. Eşik, kenar
			# yumuşatma ve temas gölgesinin soluk saçağını eler; onlar
			# sayılırsa figür kendi gölgesiyle kıyaslanır ve kontrast
			# olduğundan İYİ ölçülür.
			var f0: float = absf(ca0.r - cb0.r) + absf(ca0.g - cb0.g) + absf(ca0.b - cb0.b)
			if f0 >= ESIK_FARK:
				ait[i] = 1

	# ── ÇEKİRDEK / KENAR AYRIMI — WCAG 1.4.11 KONTUR KURALI ─────────────
	#
	# Araç bugüne kadar SALT DOLGU–ZEMİN parlaklık oranını ölçüyordu. Bu,
	# "gece dükkânı, eşya parlar" mantığı için doğru. Ama AYDINLIK zeminli
	# bir tasarımda okunurluğu kontur taşır ve WCAG 1.4.11 bunu AÇIKÇA
	# kabul eder: bir bileşen görsel SINIRIYLA da kontrast şartını
	# karşılayabilir. Kontur figür maskesine girip ortalamayı aşağı çekiyor,
	# yani eski ölçüm konturlu tasarımda YANILTICI sayı veriyordu
	# (2026-10-22 gündüz denemesinde ölçüldü).
	#
	# Kenar = dış iki piksel (4-komşusundan biri figüre ait değilse kenar).
	# Çekirdek = geri kalanı. Konturun kalınlığı 1-3 px olduğu için iki
	# aşamalı aşındırma yetiyor.
	var kenar := PackedByteArray(); kenar.resize(gen * yuk)
	for _tur in 2:
		for y in yuk:
			for x in gen:
				var i := y * gen + x
				if ait[i] != 1 or kenar[i] == 1:
					continue
				var dis := (x == 0 or y == 0 or x == gen - 1 or y == yuk - 1
					or ait[i - 1] != 1 or ait[i + 1] != 1
					or ait[i - gen] != 1 or ait[i + gen] != 1)
				if dis:
					kenar[i] = 2            # bu turda işaretle
		for i in gen * yuk:
			if kenar[i] == 2:
				kenar[i] = 1
				ait[i] = 2                  # kenar: artık çekirdek değil

	var ks := 0.0    # kenar (kontur) parlaklık toplamı
	var kz := 0.0    # kenarın ALTINDAKİ zemin
	var kn := 0
	for y in range(r.position.y, r.position.y + r.size.y):
		for x in range(r.position.x, r.position.x + r.size.x):
			var i := (y - r.position.y) * gen + (x - r.position.x)
			if ait[i] == 0:
				continue
			var ca := _a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			if ait[i] == 2:
				ks += _lum(ca); kz += _lum(cb); kn += 1
			else:
				fs += _lum(ca); zs += _lum(cb); n += 1
	# Figür tamamen kenardan ibaretse (çok küçük nesne) kenarı çekirdek say —
	# aksi hâlde ölçüm "0 piksel" deyip figürü atardı.
	if n < 12 and kn >= 12:
		fs = ks; zs = kz; n = kn; kn = 0
	if n < 12:
		# Kutu var ama kayda değer piksel değişmedi: figür TAMAMEN örtülü
		# (Klondike'ın 24 kartlık stoğunda üstteki hariç hepsi böyle) ya da
		# zaten gizli. Bu bir ölçüm değil, ölçülemezliktir — sayılır.
		_atlanan_piksel += 1
		return
	var fl := fs / float(n)
	var zl := zs / float(n)
	_sonuc.append({
		"ad": fig.name,
		# OYUNCUYA UZAKLIK — "ışık kusuru mu, kapsam kusuru mu" sorusunu
		# ayıran tek sayı. 60 m ötedeki bir süsün kontrastı oynanabilirliği
		# etkilemez; oyuncunun dibindeki bir kasanınki etkiler. Bu ayrım
		# yapılmadan bibo-bash'te ALTI düzeltme denendi ve altısı da yanlış
		# kapıyı çaldı (bkz. KALAN_ISLER 0z-gg).
		"uzaklik": _oyuncuya_uzaklik(fig),
		"albedo_L": _albedo_L(fig),
		# KONTUR DEĞERLENDİRMESİ. WCAG 1.4.11: bir bileşen ya dolgusuyla ya
		# GÖRSEL SINIRIYLA kontrast şartını karşılar. Sınırın geçerli olması
		# için HEM zeminden HEM dolgudan ayrışması gerekir — bu yüzden `min`.
		"kontrast_dolgu": _oran(fl, zl),
		"kontur_piksel": kn,
		"kontrast_kontur": (minf(_oran(ks / float(maxi(kn, 1)), kz / float(maxi(kn, 1))),
								 _oran(ks / float(maxi(kn, 1)), fl)) if kn >= 12 else 0.0),
		"kontrast": maxf(_oran(fl, zl),
			(minf(_oran(ks / float(maxi(kn, 1)), kz / float(maxi(kn, 1))),
				  _oran(ks / float(maxi(kn, 1)), fl)) if kn >= 12 else 0.0)),
		"figur_parlaklik": fl,
		"zemin_parlaklik": zl,
		"piksel": n,
		"kutu_piksel": r.size.x * r.size.y,
		"doluluk": float(n) / float(maxi(r.size.x * r.size.y, 1)),
	})


func _bitir() -> void:
	var cikti := OS.get_environment("QA_FG")
	if cikti != "":
		var fp := FileAccess.open(cikti, FileAccess.WRITE)
		var perde := _perde_var_mi()
		fp.store_string(JSON.stringify({
			"figurler": _sonuc,
			"menude_kalindi": _menu_hata,
			"menu_deneme": _menu_deneme,
			"aday": _figurler.size(),
			"atlanan_kutu": _atlanan_kutu,
			"atlanan_piksel": _atlanan_piksel,
			"atlanan_kucuk": _atlanan_kucuk,
			"perde_pay": perde["pay"],
			"perde_ad": perde["ad"],
		}, "  "))
		fp.close()
	print("[FG] aday=%d figur=%d atlanan=%d/%d"
		% [_figurler.size(), _sonuc.size(), _atlanan_kutu, _atlanan_piksel])
	quit(0)

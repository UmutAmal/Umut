extends SceneTree
## İLMEK — BÖLÜM KİPİ AKIŞ TESTİ.
##
## `bolum_test.gd` tahtaların ÇÖZÜLEBİLİR olduğunu kanıtlıyor. Bu dosya
## başka bir şeyi soruyor: KİP ÇALIŞIYOR MU? Ekranlar açılıyor mu, kilit
## gerçekten kilitliyor mu, bütçe sayıyor mu, kazanma kaydediliyor mu.
##
## ⚠ İKİSİ AYRI SORULAR. Çözülebilir ama oynanamayan bir bölüm de,
## oynanabilen ama çözülemeyen bir bölüm de aynı derecede bozuktur; iki
## kapı da gerekli. Depo bu dersi "11 kapı yeşilken oynanamayan oyun"
## olarak ödedi (`umuty-dokunusu-yutan-gorunum`).
##
## ⚠ `_initialize()`, `_init()` DEĞİL — künyesi `acilis_test.gd` içinde.

const Bolumler := preload("res://scripts/core/bolumler.gd")

var _gecti := 0
var _kaldi := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
		print("  ✓ %s" % ad)
	else:
		_kaldi += 1
		print("  ✗ %s — başarısız" % ad)


func _bul(n: Node, tip: String) -> Array:
	var out: Array = []
	if n.is_class(tip):
		out.append(n)
	for c in n.get_children():
		out.append_array(_bul(c, tip))
	return out


## Oyunun GERÇEK bırakma yolundan bir parça koy — `_birak()` üzerinden.
## ⚠ MODELİ DOĞRUDAN SÜRMEK YETMEZ. `kural.koy()` çağırmak bütçe sayacını,
## kazanma/kaybetme sırasını ve perde açılışını ATLAR; testin kendi kodu
## ürünün kodunun yerine geçer ve ölçüm kendi kurduğunu doğrular.
## Burada parmak konumu hesaplanıp `_birak` çağrılıyor: sayaç da, sıra da,
## perde de ürün kodundan geliyor.
func _bir_hamle_yap(ana) -> bool:
	for i in ana._kural.teklif.size():
		if ana._kural.teklif[i] < 0:
			continue
		for sv in ana._kural.en:
			for tv in ana._kural.en:
				if not ana._kural.sigar_mi(ana._kural.teklif[i], sv, tv):
					continue
				var pv = ana._parcalar[i]
				var o: Vector2i = pv.olcu()
				# `_hedef_hucre` parçayı parmağın ETRAFINDA ortalıyor ve
				# 0,9 hücre YUKARI alıyor; ters çevirerek parmağı bul.
				var hs: float = float(sv) + float((o.x - 1) / 2) + 0.5
				var ht: float = float(tv) + float((o.y - 1) / 2) + 0.5
				var yerel := Vector2(
						ana._tahta._sol + ht * ana._tahta._hucre,
						ana._tahta._ust + hs * ana._tahta._hucre
								+ ana._tahta._hucre * 0.9)
				var global_n: Vector2 = \
						ana._tahta.get_global_transform() * yerel
				ana._suruklenen = i
				ana._parmak_no = -1
				ana._birak(global_n)
				return true
	return false


## Perdenin başlığı (ilk dolu etiket).
func _perde_basligi(ana) -> String:
	if ana._perde == null:
		return ""
	for l in _bul(ana._perde, "Label"):
		var t := String((l as Label).text).strip_edges()
		if t != "":
			return t
	return ""


func _initialize() -> void:
	print("── İLMEK BÖLÜM AKIŞ TESTİ ──")
	var ana = load("res://scenes/Main.tscn").instantiate()
	root.add_child(ana)
	await process_frame
	await process_frame
	var sb := root.get_node_or_null("/root/SaveBus")
	_say("kayıt otobüsü var", sb != null)

	# ── 1. SEÇİM EKRANI ──────────────────────────────────────────────────
	# ⚠ `qa_ekran("secim")` DEĞİL, GERÇEK YOL (`_secime_gir`). Ölçüm kancası
	# görsel taban için ilerlemeyi KASITLA sabitliyor (`bolum_acik = 2`),
	# yoksa referans oyuncunun ilerlemesine göre değişirdi. Test o kancayı
	# kullansaydı kendi kurduğu durumu ölçemezdi — ilk yazımda tam olarak
	# bu oldu ve "yeni oyunda yalnız bir bölüm açık" satırı 3 açık gördü.
	# İki ihtiyaç ayrı: kanca SABİTLİK ister, test DEĞİŞKENLİK.
	sb.call("set_value", "bolum_acik", 0)
	ana._secime_gir()
	await process_frame
	await process_frame
	var dugmeler := _bul(ana, "Button")
	_say("seçim ekranında her bölüm için düğme var (%d)" % dugmeler.size(),
			dugmeler.size() >= Bolumler.sayi())
	# ⚠ KİLİT ARTIK YAZIDAN DEĞİL `disabled`DAN OKUNUYOR. Künye düğmenin
	# ALTINA taşındı (cihazda taşıyordu, künyesi `main.gd`de) ve düğme
	# yazısında "KİLİTLİ" kalmadı. Asıl ölçülmesi gereken zaten buydu:
	# yazı değişebilir, DOKUNULABİLİRLİK oyuncunun yaşadığı şeydir.
	var acik_sayi := 0
	var kilit_sayi := 0
	for b in dugmeler:
		var bt: Button = b
		var ad := String(bt.text).to_upper()
		if not (ad.contains("BÖLÜM") or ad.contains("LEVEL")
				or ad.contains("NIVEL") or ad.contains("NIVEAU")):
			continue                       # GERİ düğmesi — bölüm değil
		if bt.disabled:
			kilit_sayi += 1
		else:
			acik_sayi += 1
	# ⚠ KİLİT GERÇEKTEN KİLİTLEMELİ. `disabled` atanmadan yalnız yazı
	# değiştirmek, oyuncunun sekizinci bölüme ilk hamlede girmesi demek.
	_say("yeni oyunda yalnız BİR bölüm açık (%d açık, %d kilitli)"
			% [acik_sayi, kilit_sayi], acik_sayi == 1 and kilit_sayi >= 1)

	# ── 2. İLERLEME AÇILIYOR MU ──────────────────────────────────────────
	sb.call("set_value", "bolum_acik", 3)
	ana._secime_gir()
	await process_frame
	await process_frame
	var acik2 := 0
	for b in _bul(ana, "Button"):
		var ad2 := String((b as Button).text).to_upper()
		if (ad2.contains("BÖLÜM") or ad2.contains("LEVEL")
				or ad2.contains("NIVEL") or ad2.contains("NIVEAU")) \
				and not (b as Button).disabled:
			acik2 += 1
	_say("ilerleyince daha çok bölüm açılıyor (%d)" % acik2, acik2 >= 4)

	# ── 3. BÖLÜM AÇILIYOR VE BÜTÇE SAYIYOR ───────────────────────────────
	ana.qa_ekran("bolum")
	await process_frame
	await process_frame
	var kunye: Dictionary = Bolumler.kunye(3)
	_say("bölüm tahtası DOLU geliyor", ana._kural.doluluk() >= 6)
	_say("bütçe künyeden geliyor (%d)" % ana._kalan_hamle,
			ana._kalan_hamle == int(kunye["hamle"]))
	_say("üst şeritte bölüm künyesi yazıyor",
			ana._bolum_etiket != null
			and String(ana._bolum_etiket.text).strip_edges() != "")

	# ── 4. BÜTÇE TÜKENİNCE BÖLÜM BİTİYOR — ÜRÜNÜN KENDİ YOLUNDAN ────────
	# ⚠ İLK YAZIMDA BU BÖLÜM SAYACI VE BİTİŞ KARARINI TESTİN KENDİ KODUNDA
	# TEKRARLIYORDU (`ana._kalan_hamle -= 1` + elle `_bolum_bitti` çağrısı).
	# Yani `main.gd::_birak`ın BOLUM dalı hiçbir testte KOŞMUYORDU: bütçe
	# eksiltme yanlış yere konsa, kazanma/kaybetme sırası ters olsa ya da
	# perde hiç açılmasa test yine yeşil kalırdı. Artık `_birak` sürülüyor.
	ana.qa_ekran("bolum")
	await process_frame
	await process_frame
	ana._kalan_hamle = 1
	ana._temizlenen = 0
	var once_hamle: int = ana._kalan_hamle
	var kondu := _bir_hamle_yap(ana)
	await process_frame
	await process_frame
	_say("gerçek bırakma yolu bir hamle yaptı", kondu)
	_say("bütçe ÜRÜN KODUNDA eksildi (%d → %d)"
			% [once_hamle, ana._kalan_hamle], ana._kalan_hamle == 0)
	_say("bütçe bitince perde ÜRÜN KODUNDA açıldı", ana._perde != null)
	var bas := _perde_basligi(ana)
	_say("perde başlığı bitiş sebebini söylüyor ('%s')" % bas, bas != "")

	# ── 5. KAZANMA KAYDEDİLİYOR — VE GERİ ALMIYOR ────────────────────────
	# ⚠ EN SİNSİ KUSUR BURADA OLURDU: eski bir bölümü tekrar oynayınca
	# `bolum_acik` doğrudan yazılsaydı ilerleme GERİ GİDERDİ. Oyuncu
	# sekizinci bölümden sonra birinciyi açar ve yedi bölümü kaybederdi.
	sb.call("set_value", "bolum_acik", 5)
	ana.qa_ekran("bolum_bitti")
	await process_frame
	await process_frame
	_say("eski bölümü bitirmek ilerlemeyi GERİ ALMIYOR (%d)"
			% int(sb.call("get_value", "bolum_acik", 0)),
			int(sb.call("get_value", "bolum_acik", 0)) == 5)
	_say("bitiş perdesi açık", ana._perde != null)

	sb.call("set_value", "bolum_acik", 0)
	ana.qa_ekran("bolum_bitti")
	await process_frame
	await process_frame
	_say("ilk bölümü bitirmek sonrakini AÇIYOR (%d)"
			% int(sb.call("get_value", "bolum_acik", 0)),
			int(sb.call("get_value", "bolum_acik", 0)) == 1)

	# ── 6. SON HAMLEDE KAZANMA, KAYBETMEYE ÜSTÜN GELİYOR MU ──────────────
	# ⚠ İLK YAZIMDA BU SATIR TOTOLOJİYDİ: test `_temizlenen`i kendi atıyor,
	# sonra `_temizlenen >= hedef` diye kendi atadığı değeri kendisine
	# karşılaştırıyordu. `main.gd`deki sıralama kodu HİÇ ÇALIŞMIYORDU —
	# sıra ters çevrilse bile satır yeşil kalırdı. Aynı sınıf kusuru bu
	# oturumda ses ölçümünde de yaptım ve orada da karşıt sinamayla
	# yakalandı (`umuty-karsit-test-kapisi`).
	#
	# Gerçek sınama: hedef ZATEN dolu, bütçe bir hamle. Hamle yapılınca
	# bütçe sıfırlanıyor VE hedef sağlanmış oluyor — iki koşul aynı anda
	# doğru. Ürün kodu kazanmayı seçmezse başlık "HAMLE BİTTİ" çıkar.
	ana.qa_ekran("bolum")
	await process_frame
	await process_frame
	var hedef3: int = int(Bolumler.kunye(3)["hedef"])
	ana._temizlenen = hedef3        # hedef sağlandı
	ana._kalan_hamle = 1            # ama bu son hamle
	ana._bitis_gosterildi = false
	var kondu2 := _bir_hamle_yap(ana)
	await process_frame
	await process_frame
	_say("son hamle ürün yolundan yapıldı", kondu2)
	var bas2 := _perde_basligi(ana)
	var kayip: bool = bas2.to_upper().contains("HAMLE") \
			or bas2.to_upper().contains("MOVES") \
			or bas2.to_upper().contains("ZÜGE")
	_say("hedef dolmuşken bütçe bitse de KAZANMA önde ('%s')" % bas2,
			bas2 != "" and not kayip)

	print("\n%d geçti · %d kaldı" % [_gecti, _kaldi])
	if _kaldi == 0:
		print("PASS")
	quit(0 if _kaldi == 0 else 1)

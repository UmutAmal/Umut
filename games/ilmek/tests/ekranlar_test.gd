extends SceneTree
## İLMEK — EKRANLAR VE AYARLAR TESTİ.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN AYRI BİR DOSYA
## ═══════════════════════════════════════════════════════════════════════════
## Açılış testi oyun ekranını, sürükleme testi girdi zincirini denetliyor.
## Salon · günlük · dört perde ve beş ayar HİÇBİR testin görmediği kod
## yoluydu. Depodaki en pahalı kusur sınıfı tam olarak budur: çalışan ama
## HİÇBİR ŞEY YAPMAYAN çağrı yolları (`umuty-sessiz-yol-kusurlari`).
##
## Bu dosya üç ayrı soruyu soruyor:
##   1. Ekran AÇILIYOR MU — ve açılınca İÇİNDE BİR ŞEY VAR MI?
##      ("ekran açıldı" ≠ "ekranda bir şey var"; `umuty-bos-kare-tuzagi`)
##   2. Ayar DÜĞMESİ gerçekten ANAHTARI YAZIYOR MU?
##      (sudoku'da ayar `haptik_on` yazarken motor `haptic_on` okuyordu ve
##       titreşim ayarı hiçbir şey yapmıyordu — `umuty-olu-anahtar`)
##   3. Yazılan anahtar OYUNA ULAŞIYOR MU?
##      (ızgara ayarı 7 yazıp oyun 8×8 kurarsa ayar dekordur)
##
## ⚠ `_initialize()`, `_init()` DEĞİL — otomatik yüklemeler (`Loc`,
## `SaveBus`) `_init()` sırasında henüz kayıtlı değil; künyesi
## `acilis_test.gd` içinde.
##
## ⚠ VE BU TEST `Loc`u KİMLİK OLARAK DA YAZAMAZ — ikinci, AYRI bir tuzak.
## `_initialize()` kullanmak yetmedi: bu betik YÜKLENİRKEN derleniyor ve
## derleme `_initialize()`den önce oluyor; gövdede geçen `Loc` kimliği
## "Identifier not found" verip bütün dosyayı düşürüyor. `main.gd` aynı
## kimliği sorunsuz kullanıyor çünkü O, çalışma anında (`load()` ile,
## otomatik yüklemeler kayıtlıyken) derleniyor. Fark burada: SceneTree
## betiği ağacın KENDİSİ kurulmadan derlenir.
## Çözüm: düğümü yoldan al (`/root/Loc`), kimliği hiç yazma.

const TahtaView := preload("res://scripts/ui/tahta_view.gd")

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


## Görünür ve metni DOLU etiketler — "ekran açıldı ama boş" tuzağına karşı.
func _dolu_yazi(n: Node) -> int:
	var k := 0
	for l in _bul(n, "Label"):
		if String((l as Label).text).strip_edges() != "":
			k += 1
	return k


func _dugme_ara(n: Node, bas: String) -> Button:
	for b in _bul(n, "Button"):
		if String((b as Button).text).begins_with(bas):
			return b as Button
	return null


func _initialize() -> void:
	print("── İLMEK EKRANLAR TESTİ ──")
	var ana = load("res://scenes/Main.tscn").instantiate()
	root.add_child(ana)
	await process_frame
	await process_frame
	# ⚠ DİL SABİTLENİYOR. Düğmeler metinden bulunuyor; sistem dili neyse
	# o gelirse test makineye göre davranır ve bir gün sebepsiz düşer.
	var loc := root.get_node_or_null("/root/Loc")
	_say("dil otomatik yüklemesi ayakta", loc != null)
	loc.call("set_locale", "tr")
	await process_frame

	# ── 1. HER EKRAN AÇILIYOR VE İÇİ DOLU ────────────────────────────────
	for ad in ["salon", "oyun", "tikali", "gunluk",
			   "ayarlar", "kunye", "durakla", "bitis"]:
		var acildi: bool = ana.qa_ekran(ad)
		await process_frame
		await process_frame
		var yazi := _dolu_yazi(ana)
		var dugme := _bul(ana, "Button").size()
		_say("'%s' açılıyor" % ad, acildi)
		# ⚠ EŞİK 2: tek bir başlık "ekran var" demeye yetmez. Dört perdenin
		# her birinde en az bir başlık + bir açıklama/sayı olmalı.
		_say("'%s' içinde ≥2 dolu yazı var (%d)" % [ad, yazi], yazi >= 2)
		_say("'%s' içinde dokunulacak bir şey var (%d düğme)" % [ad, dugme],
				dugme >= 1)

	# ── 2. AYAR DÜĞMELERİ ANAHTARI GERÇEKTEN YAZIYOR MU ──────────────────
	var sb := root.get_node_or_null("/root/SaveBus")
	_say("kayıt otobüsü var", sb != null)
	for cift in [["SES", "ses_acik"], ["MÜZİK", "muzik_acik"],
				 ["TİTREŞİM", "haptic_on"]]:
		ana.qa_ekran("ayarlar")
		await process_frame
		await process_frame
		var anahtar: String = String(cift[1])
		var once: bool = bool(sb.call("get_value", anahtar, true))
		var b := _dugme_ara(ana, String(cift[0]))
		_say("'%s' ayarı ekranda var" % cift[0], b != null)
		if b == null:
			continue
		b.pressed.emit()
		await process_frame
		var sonra: bool = bool(sb.call("get_value", anahtar, true))
		_say("'%s' düğmesi `%s` anahtarını DEĞİŞTİRİYOR" % [cift[0], anahtar],
				sonra != once)
		# ⚠ YAZI DA DÖNMELİ: durum yalnız renkle taşınamaz (renk körlüğü).
		_say("'%s' düğmesinin YAZISI durumu söylüyor" % cift[0],
				String(b.text).contains("AÇIK")
				or String(b.text).contains("KAPALI"))
		b.pressed.emit()          # eski hâline döndür
		await process_frame

	# ── 3. TİTREŞİM AYARI MOTORA ULAŞIYOR MU ─────────────────────────────
	# ⚠ DEPO BU KUSURU ÖLÇTÜ: 29 çağrı yerinin 19'u `haptic_on`u hiç
	# dinlemiyordu (`umuty-titresim-ayari-calismiyor`). Ayarın yazılması
	# yetmez; MOTORUN OKUDUĞU kapı aynı anahtarı görmeli.
	sb.call("set_value", "haptic_on", false)
	_say("titreşim KAPALI iken `Hareket.haptik_acik()` false",
			not Hareket.haptik_acik())
	sb.call("set_value", "haptic_on", true)
	_say("titreşim AÇIK iken `Hareket.haptik_acik()` true",
			Hareket.haptik_acik())

	# ── 4. IZGARA AYARI OYUNA ULAŞIYOR MU ────────────────────────────────
	# Yazılan ama okunmayan ayar dekordur.
	ana.qa_ekran("ayarlar")
	await process_frame
	await process_frame
	var b_iz := _dugme_ara(ana, "IZGARA")
	_say("ızgara ayarı ekranda var", b_iz != null)
	if b_iz != null:
		var gorulen: Array[int] = []
		for _i in 3:
			b_iz.pressed.emit()
			await process_frame
			gorulen.append(int(sb.call("get_value", "izgara", 8)))
		_say("ızgara üç SEÇENEK arasında dönüyor (%s)" % str(gorulen),
				gorulen.size() == 3 and gorulen[0] != gorulen[1]
				and gorulen[1] != gorulen[2])
		sb.call("set_value", "izgara", 7)
		ana.oyuna_gir(0, 4242)
		await process_frame
		_say("ızgara 7 yazılınca tahta 7×7 kuruluyor", ana._kural.en == 7)
		sb.call("set_value", "izgara", 8)

	# ── 5. DİL DEĞİŞİNCE ARAYÜZ DEĞİŞİYOR MU ─────────────────────────────
	ana.qa_ekran("ayarlar")
	await process_frame
	await process_frame
	var b_dil := _dugme_ara(ana, "DİL")
	_say("dil düğmesi ekranda var", b_dil != null)
	if b_dil != null:
		var kapat_tr := _dugme_ara(ana, "KAPAT")
		_say("Türkçede 'KAPAT' düğmesi var", kapat_tr != null)
		b_dil.pressed.emit()
		await process_frame
		await process_frame
		_say("dil DEĞİŞTİ (tr değil)", String(loc.get("locale")) != "tr")
		_say("arayüz yeni dile DÖNDÜ ('KAPAT' artık yok)",
				_dugme_ara(ana, "KAPAT") == null)
		# ⚠ ARKADAKİ EKRAN DA DÖNMELİ — VE İLK YAZIMDA DÖNMÜYORDU.
		# Etiketlere ZATEN ÇEVRİLMİŞ dize yazılıyor (`l.text = tr(...)`),
		# yani Godot'nun otomatik yeniden çevirisi devreye girmiyor.
		# Yalnız perdeyi yeniden kurmak altta ESKİ DİLDE bir ekran
		# bırakıyordu: oyuncu dili değiştirip perdeyi kapatınca HUD hâlâ
		# Türkçeydi. Perde testi bunu göremezdi çünkü perdeye bakıyordu.
		_say("perdenin ARKASINDAKİ ekran da yeni dilde",
				ana._dur_dugme != null
				and String(ana._dur_dugme.text) != "DURAKLAT")
		loc.call("set_locale", "tr")
		await process_frame

	# ── 6. TIKALI HAT GERİ BİLDİRİMİ — OYUNUN TEK CÜMLESİ ────────────────
	# ⚠ PAZARLIK KONUSU DEĞİL (GDD §7). Ses · titreşim · yazı · ışık aynı
	# şeyi söylemeli: HANGİ iplik eksik. Yazı ve ışık burada ölçülüyor;
	# sesin ayrımı üretimde ölçülüyor (`tools/assets/ilmek_ses.py`).
	ana.qa_ekran("oyun")
	await process_frame
	await process_frame
	# ⚠ ÖLÇÜM ANI ÖNEMLİ — VE İLK YAZIMDA YANLIŞTI.
	# İlk hâli `_tikali_bildir()` çağırıp BİR KARE BEKLİYOR, sonra rengi
	# karşılaştırıyordu: üçü de kırmızıydı. Kusur davranışta değil
	# ÖLÇÜMDEYDİ — renk bir YANIP SÖNME; o kare geçene kadar tween onu
	# zaten beyaza doğru taşımış oluyordu. Ölçütü gevşetmek yerine DOĞRU
	# ANA bakıldı ve üstüne ikinci bir soru eklendi: renk geri DÖNÜYOR MU?
	# (dönmezse ipucu satırı ipliğin renginde takılı kalır ve bir sonraki
	# tıkalı hat ayırt edilemez). Böylece ölçüm hem yanıp sönmeyi hem
	# sönmeyi görüyor — tek kare bakan hâlinden daha sıkı.
	for iplik in 3:
		ana._tikali_bildir(iplik)
		var beklenen: String = String(loc.call("iplik_ad", iplik))
		_say("iplik %d: yazı ipliğin ADINI söylüyor (renk değil)" % iplik,
				String(ana._ipucu.text).contains(beklenen))
		_say("iplik %d: yazı EKSİK İPLİĞİN renginde YANIYOR" % iplik,
				ana._ipucu.modulate.is_equal_approx(
						TahtaView.IPLIK_RENK[iplik]))
		await create_timer(0.9).timeout
		_say("iplik %d: renk sonra SÖNÜYOR (takılı kalmıyor)" % iplik,
				ana._ipucu.modulate.is_equal_approx(Color.WHITE))

	# ── 7. TIKALI HAT YOKKEN KURAL YAZILI ────────────────────────────────
	# İpucu satırı boş kalmamalı: ilk turda oyuncunun tek yazılı rehberi.
	ana.qa_ekran("oyun")
	await process_frame
	await process_frame
	_say("tıkalı hat yokken kural cümlesi yazıyor",
			String(ana._ipucu.text).strip_edges() != "")

	# ── 8. DİL SEÇİMİ AÇILIŞTA KORUNUYOR MU ─────────────────────────────
	# ⚠ BU TEST BİR KUSURDAN DOĞDU. Otomatik yükleme sırası
	# `SaveBus` → `Loc` → ana sahne. `Loc._ready()` kayıtlı dili okumaya
	# çalıştığında `SaveBus.configure()` HENÜZ ÇAĞRILMAMIŞ oluyor (tek
	# çağrı yeri `main.gd::_ready`) ve `_state` boş; okuma boş dize dönüp
	# sistem diline düşüyordu. Yani oyuncunun seçtiği dil HER AÇILIŞTA
	# atılıyordu ve hiçbir şey bunu söylemiyordu: `olu_anahtar.py` anahtarı
	# hem yazılmış hem okunmuş görüyor, yanlış olan OKUMA ANI.
	#
	# Sınama gerçek açılışı taklit ediyor: kayıtta "de" varken İKİNCİ bir
	# Main örneği kuruluyor ve onun `_ready()`si koşuyor.
	# ⚠ SIRA ÖNEMLİ VE İLK YAZIMDA TERSTİ: `set_locale()` kayda DA yazıyor,
	# yani önce "de" yazıp sonra `set_locale("en")` demek "de"yi siliyordu.
	# Test kendi kurduğu durumu bozuyordu ve kırmızı, düzeltmenin değil
	# ÖLÇÜMÜN kusuruydu. Önce yanlış açılış durumu kurulur, SONRA kayda
	# oyuncunun seçimi yazılır.
	loc.call("set_locale", "en")      # yanlış açılış durumunu kur
	await process_frame
	sb.call("set_value", "locale", "de")   # oyuncunun kayıtlı seçimi
	await process_frame
	_say("sınama öncesi dil 'en'e zorlandı", String(loc.get("locale")) == "en")
	var ikinci = load("res://scenes/Main.tscn").instantiate()
	root.add_child(ikinci)
	await process_frame
	await process_frame
	_say("açılışta KAYITLI dil geri yükleniyor ('%s')"
			% String(loc.get("locale")), String(loc.get("locale")) == "de")
	ikinci.queue_free()
	await process_frame
	sb.call("set_value", "locale", "tr")
	loc.call("set_locale", "tr")

	# ── 9. ÖDÜL METNİ OYUNCUYA GERÇEKTEN ULAŞIYOR MU ────────────────────
	# ⚠ BU TESTİN SEBEBİ BİR KUSUR VE BİR KAPI KÖR NOKTASI.
	# `_temizlik_oldu` ödül cümlesini yazıyordu, ama `_birak` dokuz satır
	# sonra AYNI KAREDE `_ipucu_tazele()` çağırıp üzerine yazıyordu: beş
	# dile çevrilmiş dize oyuncuya HİÇ görünmüyordu. `his.py` bunu
	# göremez — statik analiz gövdedeki atamayı görür, sonraki EZİCİYİ
	# görmez; kapı "hat gitti → 5 kanal (yazı dâhil)" ve TEMİZ diyordu.
	# Kapının göremediği şeyi test görmeli: burada metin OKUNUYOR.
	ana.qa_ekran("oyun")
	await process_frame
	await process_frame
	var kk = ana._kural
	# Satır 0 ÜÇ İPLİĞİ de taşısın, tek hücre boş kalsın.
	var desen := [0, 1, 2, 0, 1, 2, 0]
	for t in desen.size():
		kk.tahta[t] = int(desen[t])
	var tek: Array[int] = [0, -1, -1]       # 0 = tek hücrelik parça
	var ren: Array[int] = [1, 0, 0]
	kk.teklif = tek
	kk.renkler = ren
	ana._tazele()
	await process_frame
	# Parmağı (0, 7) hücresine denk getir — tek hücrelik parçada ortalama 0.
	var yerel9 := Vector2(
			ana._tahta._sol + 7.5 * ana._tahta._hucre,
			ana._tahta._ust + 0.5 * ana._tahta._hucre
					+ ana._tahta._hucre * 0.9)
	ana._suruklenen = 0
	ana._parmak_no = -1
	ana._birak(ana._tahta.get_global_transform() * yerel9)
	await process_frame
	_say("kurulan satır GERÇEKTEN temizlendi",
			kk.tahta[0] == -1 and kk.tahta[7] == -1)
	# Dil "tr" sabitli (testin başında zorlandı); beklenen metin
	# "1 sıra dokundu" — sayı ve sözcük ayrı ayrı aranıyor ki çeviri
	# değişse bile test kırılmasın, ama boş/eski metin GEÇMESİN.
	_say("ödül metni ipucu satırında GÖRÜNÜYOR ('%s')"
			% String(ana._ipucu.text),
			String(ana._ipucu.text).contains("1")
			and String(ana._ipucu.text).contains("sıra"))

	# ── 10. REKOR: GÖRÜLEN SAYI KAYITLI MI, KUTLAMA DOĞRU MU ────────────
	# ⚠ İKİ AYRI KUSUR BİRDEN DÜZELTİLDİ, İKİSİ DE BURADA ÖLÇÜLÜYOR.
	# (a) Üst şerit `max(kayıtlı, anlık)` gösteriyordu ama `en_iyi` yalnız
	#     tahta TIKANINCA yazılıyordu: oyuncu rekorunu ekranda görüp
	#     duraklattan ÇIK deyince kaybediyordu — ekranla kayıt ayrışıyordu.
	# (b) Rekor artık anında yazıldığı için bitişte "puan >= en_iyi" demek
	#     BERABERLİĞİ de rekor sayardı.
	sb.call("set_value", "en_iyi", 0)
	ana.qa_ekran("oyun")
	await process_frame
	await process_frame
	ana._kural.puan = 42.0
	ana._tazele()
	await process_frame
	_say("rekor GEÇİLDİĞİ ANDA kaydediliyor (%d)"
			% int(sb.call("get_value", "en_iyi", 0)),
			int(sb.call("get_value", "en_iyi", 0)) == 42)
	_say("üst şeritte YAZAN sayı kayıtlı olanla aynı",
			String(ana._rekor_etiket.text).contains("42"))
	_say("rekor kırıldı bayrağı KALKTI", ana._rekor_kirildi)
	# Beraberlik: yeni oyun, aynı puan → rekor KIRILMADI sayılmalı.
	ana.qa_ekran("oyun")
	await process_frame
	ana._kural.puan = 42.0
	ana._tazele()
	await process_frame
	_say("BERABERLİK rekor sayılmıyor (kutlama yok)", not ana._rekor_kirildi)
	sb.call("set_value", "en_iyi", 0)

	print("\n%d geçti · %d kaldı" % [_gecti, _kaldi])
	if _kaldi == 0:
		print("PASS")
	quit(0 if _kaldi == 0 else 1)

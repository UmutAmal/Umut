extends SceneTree
## DÜŞME TÜRÜ SİSTEMİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Oyunun adı "tumble" — düşmek. Ama düşme tek tipti: `düşme türü 1/8`.
## Sekiz tür eklenirken iki sessiz hata mümkün ve ikisi de "8 tür var" der:
##
## **1. ULAŞILAMAZ TÜR.** Öncelik sayıları yanlış sıralanırsa bir tür
## başkasının altında kalıp HİÇ seçilemez. Veri sekiz satır, oyun altı tür.
##
## **2. YAKALAYICI HER ŞEYİ YUTAR.** `kosul` boş olan tür en yüksek önceliğe
## sahipse diğer yedisi hiç çalışmaz.
##
## Bağlam uzayı taranarak ikisi de ölçülür — saf fonksiyon olduğu için
## sahne kurmadan binlerce kez çağrılabilir.

const DT := preload("res://scripts/systems/dusme_turu.gd")

func _initialize() -> void:
	var hatalar: Array[String] = []

	var f := FileAccess.open("res://data/content/dusme_turleri.json", FileAccess.READ)
	if f == null:
		print("[dusme_turu] HATA: dusme_turleri.json yok")
		quit(1)
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	var turler: Array = (v as Dictionary).get("turler", []) if v is Dictionary else []
	if turler.size() != 8:
		hatalar.append("%d tür — 8 olmalı" % turler.size())

	# ── 1) VERİ SAĞLAM MI ──────────────────────────────────────────────────
	var idler: Dictionary = {}
	var oncelikler: Dictionary = {}
	var yakalayici := 0
	for t in turler:
		var d: Dictionary = t
		var id := String(d.get("id", ""))
		if idler.has(id):
			hatalar.append("kimlik yineleniyor: %s" % id)
		idler[id] = true
		var o := int(d.get("oncelik", -1))
		if oncelikler.has(o):
			hatalar.append("öncelik %d iki türde ('%s' ve '%s') — hangisinin kazanacağı belirsiz"
				% [o, String(oncelikler[o]), id])
		oncelikler[o] = id
		if (d.get("kosul", {}) as Dictionary).is_empty():
			yakalayici += 1
			if o != 0:
				hatalar.append("yakalayıcı '%s' önceliği %d — 0 olmalı, yoksa her şeyi yutar"
					% [id, o])
		# İnsan eşiği: komedi duraklaması 500-800 ms (plan §İ4).
		var sure := int(d.get("sure_ms", 0))
		if sure < 500 or sure > 800:
			hatalar.append("'%s' süresi %d ms — 500-800 arası olmalı (plan §İ4)" % [id, sure])
		if String(d.get("klip", "")) == "":
			hatalar.append("'%s' klipsiz" % id)
		if (d.get("ses", []) as Array).is_empty():
			hatalar.append("'%s' sessiz düşüyor" % id)
		if String(d.get("replik_tonu", "")) == "":
			hatalar.append("'%s' replik tonu yok" % id)
	if yakalayici != 1:
		hatalar.append("%d yakalayıcı tür var — tam 1 olmalı" % yakalayici)

	# ── 2) HER TÜR ERİŞİLEBİLİR Mİ — testin çekirdeği ──────────────────────
	# Bağlam uzayı taranır: 6 zemin × zıpladı × sersem × takla × iki hız bandı.
	var zeminler := ["duz", "mover", "ice", "conv", "bounce", "crumble"]
	var secilen: Dictionary = {}
	var toplam := 0
	for z in zeminler:
		for zip in [false, true]:
			for ser in [false, true]:
				for tak in [false, true]:
					for vy in [0.0, 9.5, 13.3]:
						var b := {"zemin": z, "zipladi": zip, "sersem": ser,
							"takla": tak, "kalkis_vy": vy, "hava_sure": 0.8}
						var id2 := String(DT.tur_sec(b, turler))
						secilen[id2] = int(secilen.get(id2, 0)) + 1
						toplam += 1
	for t2 in turler:
		var id3 := String((t2 as Dictionary).get("id", ""))
		if not secilen.has(id3):
			hatalar.append("'%s' HİÇBİR bağlamda seçilmiyor — ulaşılamaz tür (veri 8 der, oyun %d gösterir)"
				% [id3, secilen.size()])

	# ── 3) HİÇBİR TÜR HER ŞEYİ YUTMUYOR ────────────────────────────────────
	for id4 in secilen.keys():
		var pay: float = float(secilen[id4]) / float(toplam)
		if pay > 0.55:
			hatalar.append("'%s' bağlamların %%%.0f'ini yutuyor — diğer türler görülmez"
				% [String(id4), pay * 100.0])

	# ── 4) ÖNCELİK ZİNCİRİ DOĞRU MU ────────────────────────────────────────
	# "Buzda kayarken çarka çarptım" → çarpma kazanmalı (seyirci çarkı gördü).
	# "Trambolinden fırlarken takla attım" → takla kazanmalı (oyuncu SEÇTİ;
	# seçimin sonucu her zaman zeminden daha okunur olmalı).
	if DT.tur_sec({"zemin": "ice", "sersem": true}, turler) != "carpma":
		hatalar.append("buzda çarpma → çarpma kazanmadı")
	if DT.tur_sec({"zemin": "bounce", "takla": true}, turler) != "takla":
		hatalar.append("trambolinde takla → takla kazanmadı (oyuncu seçimi zeminden önce gelmeli)")
	# BOŞ BAĞLAM yakalayıcıya düşMEZ ve bu DOĞRUDUR: varsayılanlar
	# "düz zeminden zıplamadan" demek, ki o gerçekten takılmadır. İlk
	# yazdığım ölçüt bunu kusur sanıyordu — testin varsayımı yanlıştı.
	#
	# Anlamlı ölçüt: TANINMAYAN bir zemin yakalayıcıya düşmeli. Yeni bir
	# zemin türü eklenip tanıma listesine yazılmazsa oyun düşüşsüz kalmamalı.
	if DT.tur_sec({"zemin": "bilinmeyen_zemin", "zipladi": true}, turler) != "kafa_ustu":
		hatalar.append("tanınmayan zemin yakalayıcıya düşmedi — yeni zemin eklenince düşüş kaybolur")
	# Düz zeminden ZIPLAYARAK düşmek de yakalayıcıya düşer (takılma değil).
	if DT.tur_sec({"zemin": "duz", "zipladi": true}, turler) != "kafa_ustu":
		hatalar.append("düz zeminden zıplayıp düşmek takılma sayıldı — zıplama takılma değildir")

	# ── 5) SEÇİM DETERMİNİSTİK Mİ ──────────────────────────────────────────
	var kaynak := FileAccess.get_file_as_string("res://scripts/systems/dusme_turu.gd")
	for yasak in ["randf", "randi", "RandomNumberGenerator"]:
		if kaynak.contains(yasak):
			hatalar.append("seçicide rastgelelik var (%s) — görsel regresyon ve bot tekrarı bozulur" % yasak)

	# ── 6) OYUN TARAFI BAĞLI MI ────────────────────────────────────────────
	var pk := FileAccess.get_file_as_string("res://scripts/entities/player_tumble.gd")
	var kod := ""
	for satir in pk.split("\n"):
		kod += satir.split("#")[0] + "\n"
	if not kod.contains("tur_sec("):
		hatalar.append("player düşme türünü hiç seçmiyor — sistem ölü")
	if not kod.contains("_kalkis"):
		hatalar.append("kalkış fotoğrafı yok — ölüm anında tür seçilemez (bütün düşüşler benzer)")

	if hatalar.is_empty():
		print("[dusme_turu] PASS — 8 tür · %d bağlamda hepsi erişilebilir · en yaygın %%%.0f · deterministik"
			% [toplam, 100.0 * float(secilen.values().max()) / float(toplam)])
		quit(0)
	else:
		for h in hatalar:
			print("[dusme_turu] HATA: %s" % h)
		quit(1)

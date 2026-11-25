extends SceneTree
## BİNEK SİSTEMİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Binek sistemi HİÇ YOKTU (`icerik.py` "binek 0/24" diyordu ve sıfır gerçekti).
## Yeni bir sistem eklenirken üç sessiz hata mümkün:
##
##   1. **Ölü etki** — kayıt bir etki ilan eder ama kod onu tanımaz; binek
##      kuşanılır, hiçbir şey olmaz. Oyuncu parasını boşa harcar.
##   2. **Ayırt edilemez binekler** — 24 kaydı tek renk çemberine dağıtmak
##      15,0° verir; `varyant.gd` eşiği 14,4°, yuvarlama payı YOK. İkinci
##      algı ekseni (biçim) olmadan oyuncu 24 değil ~6 binek görür.
##   3. **Fiyat eğrisi düz** — aynı fiyata iki binek "hangisini alayım"
##      sorusunu siler; koleksiyon güdüsü fiyat farkından doğar.

const ETKILER := ["miknatis", "kalkan", "x2", "roket", "hiz", "ziplama"]
const ESIK_TON := 0.04

func _initialize() -> void:
	var hatalar: Array[String] = []

	var f := FileAccess.open("res://data/content/binekler.json", FileAccess.READ)
	if f == null:
		print("[binek] HATA: binekler.json yok")
		quit(1)
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	var liste: Array = (v as Dictionary).get("binekler", []) if v is Dictionary else []
	if liste.size() != 24:
		hatalar.append("%d binek — 24 olmalı" % liste.size())

	# ── 1) HER ETKİ KOD TARAFINDA TANINIYOR MU — ölü etki tuzağı ───────────
	var kaynak := FileAccess.get_file_as_string("res://scripts/main.gd")
	var kod := ""
	for satir in kaynak.split("\n"):
		kod += satir.split("#")[0] + "\n"
	for e in ETKILER:
		if not kod.contains('"%s"' % e):
			hatalar.append("'%s' etkisi kodda hiç geçmiyor — binek kuşanılır, hiçbir şey olmaz" % e)

	# ── 2) GÖRÜNÜR AYRIM — aynı biçimde ton tekrarı yasak ──────────────────
	var idler: Dictionary = {}
	var adlar: Dictionary = {}
	var bicim_ton: Dictionary = {}
	var etki_say: Dictionary = {}
	var fiyatlar: Array = []
	for b in liste:
		var d: Dictionary = b
		var id := String(d.get("id", ""))
		if idler.has(id):
			hatalar.append("kimlik yineleniyor: %s" % id)
		idler[id] = true
		var ad := String(d.get("ad", ""))
		if adlar.has(ad):
			hatalar.append("ad yineleniyor: %s" % ad)
		adlar[ad] = true
		var etki := String(d.get("etki", ""))
		if not ETKILER.has(etki):
			hatalar.append("'%s' tanımsız etki: '%s'" % [id, etki])
		etki_say[etki] = int(etki_say.get(etki, 0)) + 1
		var anahtar := "%s/%d" % [String(d.get("bicim", "")), int(d.get("ton_indeks", -1))]
		if bicim_ton.has(anahtar):
			hatalar.append("aynı biçimde aynı ton iki kez (%s) — ayırt edilemezler" % anahtar)
		bicim_ton[anahtar] = true
		fiyatlar.append(int(d.get("fiyat", 0)))
		if float(d.get("sure", 0.0)) <= 0.0:
			hatalar.append("'%s' süresi sıfır — binek anında biter" % id)

	# ── 3) TON AYRIMI EŞİĞİ TUTUYOR MU ─────────────────────────────────────
	# Aynı biçimdeki binekler arasındaki en yakın ton mesafesi ölçülür:
	# ayırt edilemezlik ancak AYNI biçimde olur.
	var bicim_renkler: Dictionary = {}
	for b2 in liste:
		var d2: Dictionary = b2
		var bc := String(d2.get("bicim", ""))
		if not bicim_renkler.has(bc):
			bicim_renkler[bc] = []
		(bicim_renkler[bc] as Array).append(Color(String(d2.get("ton_hex", "#FFFFFF"))).h)
	var en_yakin := 1.0
	for bc2 in bicim_renkler.keys():
		var hs: Array = bicim_renkler[bc2]
		for i in hs.size():
			for j in range(i + 1, hs.size()):
				var dd: float = absf(float(hs[i]) - float(hs[j]))
				dd = minf(dd, 1.0 - dd)          # ton bir ÇEMBERDİR
				en_yakin = minf(en_yakin, dd)
	if en_yakin < ESIK_TON - 0.001:
		hatalar.append("aynı biçimde en yakın iki ton %.3f (%.1f°) — eşik %.3f (%.1f°)"
			% [en_yakin, en_yakin * 360.0, ESIK_TON, ESIK_TON * 360.0])

	# ── 4) ETKİ DAĞILIMI DENGELİ Mİ ────────────────────────────────────────
	for e2 in ETKILER:
		if int(etki_say.get(e2, 0)) < 3:
			hatalar.append("'%s' etkisi yalnız %d binekte — bir etki neredeyse hiç görülmez"
				% [e2, int(etki_say.get(e2, 0))])

	# ── 5) FİYAT EĞRİSİ ARTIYOR MU ─────────────────────────────────────────
	var sirali: Array = fiyatlar.duplicate()
	sirali.sort()
	if fiyatlar != sirali:
		hatalar.append("fiyat eğrisi artmıyor — ilerleme hissi kaybolur")
	var tekil: Dictionary = {}
	for fi in fiyatlar:
		if tekil.has(fi):
			hatalar.append("aynı fiyata iki binek (%d) — 'hangisini alayım' sorusu silinir" % int(fi))
			break
		tekil[fi] = true

	# ── 6) SİSTEM KOŞU DÖNGÜSÜNE BAĞLI MI ──────────────────────────────────
	# Veri doğru olsa da kod çağırmıyorsa binek hiç etkinleşmez.
	if not kod.contains("_binek_baslat()"):
		hatalar.append("binek koşu başında etkinleştirilmiyor — sistem ölü")
	if not kod.contains("_binek_tick("):
		hatalar.append("binek süresi hiç işlemiyor — binek sonsuza kadar sürer")

	if hatalar.is_empty():
		print("[binek] PASS — %d binek · %d etki · %d biçim · en yakın ton %.3f (%.1f°) · fiyat eğrisi artıyor"
			% [liste.size(), etki_say.size(), bicim_renkler.size(), en_yakin, en_yakin * 360.0])
		quit(0)
	else:
		for h in hatalar:
			print("[binek] HATA: %s" % h)
		quit(1)

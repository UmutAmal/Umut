extends SceneTree
## BULMACA PAKETİ ÜRETECİ — çevrimdışı koşar, oyunla gelen içeriği kurar.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN PAKET VAR
## ═══════════════════════════════════════════════════════════════════════════
## Çalışma anında üretim bazı varyantlarda saniyeler sürüyor (ölçüldü: killer
## ≈1,0 sn · ardışık ≈1,2 sn · 16×16 ≈5,6 sn). Oyuncuyu açılış ekranında
## bekletmek bir kalite kusurudur. Paket anında açılır; "Sonsuz" kipi arka
## planda üretir.
##
## ═══════════════════════════════════════════════════════════════════════════
## TOHUM TARAMASI: ÜRETİLEN HİÇBİR BULMACA ÇÖPE GİTMEZ
## ═══════════════════════════════════════════════════════════════════════════
## Saf yaklaşım "hedef dereceye ulaşana kadar tohum dene"dir ve İSRAFTIR:
## hedefi tutmayan bulmaca atılır, oysa o bulmaca BAŞKA bir derecenin
## kovasına tam oturur. Burada her üretilen bulmaca ÖLÇÜLEN derecesinin
## kovasına yazılır. Etiket asla hedeften değil ölçümden gelir.
##
## Bir kova dolmuyorsa (ör. 6×6 Mini'de "uzman", Merkez'de "zor") bu
## RAPORLANIR ve arayüz o zorluğu SUNMAZ. Var olmayan bir zorluğu menüde
## göstermek, oyuncunun karşısına yanlış etiketli bir tahta koymaktan beterdir.
##
## ═══════════════════════════════════════════════════════════════════════════
## PAKET ÜÇ ALAN SAKLAR: TAHTA · ÇÖZÜM · TOHUM
## ═══════════════════════════════════════════════════════════════════════════
## Kafes toplamları, termometre yolları, sandviç ipuçları, jigsaw bölgeleri
## SAKLANMAZ — yüklemede tohum + çözümden arama yapmadan yeniden türetilir
## (`SudokuUretici.kur`). Böylece paketteki veri ile oyundaki kural TEK
## KAYNAKTAN gelir ve bir gün ayrışamazlar.
##
## KULLANIM
##     godot --headless --path games/sudoku-mozaik -s res://tools/paket.gd
##     (seçimli)  SUDOKU_PAKET_VARYANT=killer  tek varyant yeniler

## Varyant başına hedef bulmaca sayısı (zorluk başına).
## Sayılar ÜRETİM MALİYETİNE göre: aynı sürede daha çok bulmaca, ucuz
## varyantlardan gelir. Pahalı varyantta 60 bulmaca uğruna yarım saat
## harcamak, ucuz varyantta 60'ı bedavaya alırken, yanlış takas.
const HEDEF := {
	"klasik": 60, "jigsaw": 60, "kosegen": 60, "merkez": 60, "hiper": 60,
	"cifttek": 60, "mini": 60,
	"sandvic": 30, "termo": 30,
	"killer": 20, "ardisik": 20,
	"dev": 12,
}
const ZORLUK_SAYISI := 4
## Tohum bütçesi: hedefin katı. Ulaşılmaz kova varsa tarama burada durur.
const TOHUM_KATI := 3
const BAS_TOHUM := 1000


func _initialize() -> void:
	var yalniz := OS.get_environment("SUDOKU_PAKET_VARYANT")
	var cikti := {"surum": 1, "varyantlar": {}}
	var eski := _oku()
	if not yalniz.is_empty() and eski.has("varyantlar"):
		cikti["varyantlar"] = eski["varyantlar"]

	var t_bas := Time.get_ticks_msec()
	var toplam := 0
	var uretim := 0
	for v in SudokuVaryant.ADLAR:
		if not yalniz.is_empty() and v != yalniz:
			continue
		var hedef_sayi: int = int(HEDEF.get(v, 30))
		var kovalar: Array = []
		for _z in ZORLUK_SAYISI:
			kovalar.append([])
		var tohum := BAS_TOHUM
		var son_tohum := BAS_TOHUM + hedef_sayi * TOHUM_KATI
		var t0 := Time.get_ticks_msec()
		while tohum < son_tohum and not _dolu(kovalar, hedef_sayi):
			for hedef in ZORLUK_SAYISI:
				if (kovalar[hedef] as Array).size() >= hedef_sayi:
					continue
				var r := SudokuUretici.uret(v, hedef, tohum)
				uretim += 1
				if not r.get("tamam", false):
					printerr("%s/%d tohum %d: %s" % [v, hedef, tohum, r.get("hata", "?")])
					continue
				var d: int = int(r["derece"])
				if (kovalar[d] as Array).size() < hedef_sayi:
					(kovalar[d] as Array).append(_kayit(r))
			tohum += 1
		var ms := Time.get_ticks_msec() - t0
		var zorluklar: Array = []
		var satir := "%-9s" % v
		for z in ZORLUK_SAYISI:
			var n: int = (kovalar[z] as Array).size()
			toplam += n
			satir += "  %s=%d" % [SudokuCozucu.DERECE_AD[z], n]
			if n > 0:
				zorluklar.append(SudokuCozucu.DERECE_AD[z])
		print("%s   (%d üretim · %.1f sn)" % [satir, uretim, ms / 1000.0])
		var vd := {}
		for z2 in ZORLUK_SAYISI:
			if (kovalar[z2] as Array).size() > 0:
				vd[SudokuCozucu.DERECE_AD[z2]] = kovalar[z2]
		(cikti["varyantlar"] as Dictionary)[v] = {
			"kenar": SudokuVaryant.kenar(v),
			"zorluklar": zorluklar,
			"bulmacalar": vd,
		}

	# ⚠ SAYAÇ DOSYADAN SAYILIR, KOŞUDAN DEĞİL. Tek varyant yenilenirken
	# (`SUDOKU_PAKET_VARYANT=jigsaw`) `toplam` yalnız O KOŞUDA üretilenleri
	# sayıyordu ve dosyaya "240" yazılmıştı — dosyada 1962 bulmaca dururken.
	# Sessiz bir kusur: bulmacalar yerindeydi, yalnız künye yalan söylüyordu.
	var gercek := 0
	for vv in (cikti["varyantlar"] as Dictionary).values():
		for liste in ((vv as Dictionary)["bulmacalar"] as Dictionary).values():
			gercek += (liste as Array).size()
	if gercek != toplam:
		print("[paket] bu koşuda %d üretildi · dosyada toplam %d bulmaca"
			% [toplam, gercek])
	cikti["bulmaca_sayisi"] = gercek
	var f := FileAccess.open("res://assets/content/bulmacalar.json", FileAccess.WRITE)
	if f == null:
		printerr("paket yazılamadı: ", FileAccess.get_open_error())
		quit(1)
		return
	f.store_string(JSON.stringify(cikti))
	f.close()
	print("[paket] %d bulmaca · %.1f sn · assets/content/bulmacalar.json" % [
		toplam, (Time.get_ticks_msec() - t_bas) / 1000.0])
	quit(0)


func _dolu(kovalar: Array, hedef_sayi: int) -> bool:
	for k in kovalar:
		if (k as Array).size() < hedef_sayi:
			return false
	return true


func _oku() -> Dictionary:
	if not FileAccess.file_exists("res://assets/content/bulmacalar.json"):
		return {}
	var f := FileAccess.open("res://assets/content/bulmacalar.json", FileAccess.READ)
	if f == null:
		return {}
	var j = JSON.parse_string(f.get_as_text())
	f.close()
	return j if j is Dictionary else {}


## Tahta/çözüm base36 dizgesi: 0 = boş, 1..16 → '1'..'9','a'..'g'.
## 16×16 varyantı iki haneli sayı yazmayı gerektirmesin diye base36;
## virgüllü liste paketi iki katına çıkarırdı.
static func _b36(dizi: PackedInt32Array) -> String:
	const H := "0123456789abcdefg"
	var s := ""
	for v in dizi:
		s += H[v]
	return s


func _kayit(r: Dictionary) -> Dictionary:
	return {
		"t": _b36(r["tahta"]),
		"c": _b36(r["cozum"]),
		"to": int(r["tohum"]),
	}

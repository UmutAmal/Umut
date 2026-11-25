class_name SudokuPaket
extends RefCounted
## BULMACA PAKETİ OKUYUCUSU — oyunla gelen kanıtlı içeriği açar.
##
## Paket üç alan saklar (tahta · çözüm · tohum); varyantın ızgarası ve ek
## kısıtları yüklemede `SudokuUretici.kur` ile ARAMA YAPMADAN türetilir.
## Künyesi `tools/paket.gd` ve `uretici.gd` içinde.
##
## ⚠ PAKET YOKSA OYUN ÇÖKMEZ, SESSİZ DE KALMAZ. `hazir()` false döner ve
## arayüz "Sonsuz" kipine düşer. Depoda en pahalı kusur sınıfı "hiçbir şey
## yapmayan çağrı yolu"dur; eksik paket görünür bir duruma dönüşmeli.

const YOL := "res://assets/content/bulmacalar.json"
const H := "0123456789abcdefg"

var _veri: Dictionary = {}
var _hazir := false


func yukle() -> bool:
	_hazir = false
	_veri = {}
	if not FileAccess.file_exists(YOL):
		return false
	var f := FileAccess.open(YOL, FileAccess.READ)
	if f == null:
		return false
	var j = JSON.parse_string(f.get_as_text())
	f.close()
	if not (j is Dictionary) or not (j as Dictionary).has("varyantlar"):
		return false
	_veri = j
	_hazir = true
	return true


func hazir() -> bool:
	return _hazir


## Pakette içeriği OLAN varyantlar — arayüz salonu buradan kurulur.
func varyantlar() -> Array:
	if not _hazir:
		return []
	var out: Array = []
	for v in SudokuVaryant.ADLAR:
		if _varyant(v).has("bulmacalar"):
			out.append(v)
	return out


## Bir varyantın pakette GERÇEKTEN bulunan zorlukları.
## ⚠ Arayüz bu listeyi kullanır; sabit dört zorluk göstermek, içeriği olmayan
## bir düğme sunmak olur (bkz. `umuty-uretilen-ama-ulasilmayan-icerik`).
func zorluklar(varyant: String) -> Array:
	var v := _varyant(varyant)
	var z = v.get("zorluklar", [])
	return z if z is Array else []


func sayi(varyant: String, zorluk: String) -> int:
	var b := _bulmacalar(varyant, zorluk)
	return b.size()


## `sira`ncı bulmacayı kur. Döndürür: `SudokuUretici.kur` sözlüğü,
## ya da {"tamam": false, "hata": ...}.
func bulmaca(varyant: String, zorluk: String, sira: int) -> Dictionary:
	var b := _bulmacalar(varyant, zorluk)
	if b.is_empty():
		return {"tamam": false, "hata": "pakette %s/%s yok" % [varyant, zorluk]}
	var kayit = b[posmod(sira, b.size())]
	if not (kayit is Dictionary):
		return {"tamam": false, "hata": "bozuk kayıt"}
	var k: Dictionary = kayit
	var tahta := _coz_b36(String(k.get("t", "")))
	var cozum := _coz_b36(String(k.get("c", "")))
	if tahta.is_empty() or cozum.is_empty():
		return {"tamam": false, "hata": "bozuk tahta dizgesi"}
	var r := SudokuUretici.kur(varyant, int(k.get("to", 0)), tahta, cozum)
	if r.get("tamam", false):
		r["zorluk"] = zorluk
		r["sira"] = posmod(sira, b.size())
	return r


func _varyant(ad: String) -> Dictionary:
	if not _hazir:
		return {}
	var vs = _veri.get("varyantlar", {})
	if not (vs is Dictionary):
		return {}
	var v = (vs as Dictionary).get(ad, {})
	return v if v is Dictionary else {}


func _bulmacalar(varyant: String, zorluk: String) -> Array:
	var v := _varyant(varyant)
	var b = v.get("bulmacalar", {})
	if not (b is Dictionary):
		return []
	var l = (b as Dictionary).get(zorluk, [])
	return l if l is Array else []


static func _coz_b36(s: String) -> PackedInt32Array:
	var out := PackedInt32Array()
	for i in s.length():
		var idx := H.find(s[i])
		if idx < 0:
			return PackedInt32Array()
		out.append(idx)
	return out

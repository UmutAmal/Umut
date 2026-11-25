extends RefCounted
## İÇERİK VERİ TABANI — içeriği koddan çıkarır, JSON'a taşır.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Ölçüldü (2026-08-19): **sekiz oyundan yalnız birinde** (bibo-bash) veri
## tabanlı içerik sistemi vardı; diğer yedisinde içerik KODA GÖMÜLÜYDÜ.
##
## Genişleme planı her oyunun içeriğini **8 katına** çıkarmayı öngörüyor.
## bibo-market örneği: 30 ürün → 240 ürün. Bunu koda gömmek 4800 satırlık
## `main.gd`'yi elle şişirmek demek — sürdürülemez, gözden geçirilemez,
## test edilemez.
##
## Bu modül genel bir yükleyicidir: `res://data/content/*.json` altındaki her
## dosyayı okur, doğrular ve bellekte tutar. Oyuna özel anlam OYUNDA kalır;
## burada yalnız yükleme, doğrulama ve erişim vardır.
##
## ═══════════════════════════════════════════════════════════════════════════
## BOZUK VERİ OYUNU ÇÖKERTMEZ
## ═══════════════════════════════════════════════════════════════════════════
##
## İçerik büyüdükçe elle yazılan JSON'da hata KAÇINILMAZDIR: eksik virgül,
## yanlış alan adı, tekrarlanan kimlik. Bir oyunun açılışta çökmesi kabul
## edilemez; bu yüzden yükleyici hataları TOPLAR ve devam eder.
##
## Toplanan hatalar `hatalar` dizisinde durur ve yayın kapısı onları okur.
## Yani hata sessizce yutulmuyor — yalnız oyuncunun ekranına düşmüyor.

const KOK := "res://data/content/"

var veri: Dictionary = {}       ## dosya_adı (uzantısız) → içerik
var hatalar: Array[String] = []


## Bir dizindeki tüm JSON dosyalarını yükler.
func yukle(dizin := KOK) -> int:
	veri.clear()
	hatalar.clear()
	var d := DirAccess.open(dizin)
	if d == null:
		# Dizin yoksa bu bir hata DEĞİL: oyun henüz veriye taşınmamış olabilir.
		return 0
	d.list_dir_begin()
	var ad := d.get_next()
	while ad != "":
		if not d.current_is_dir() and ad.ends_with(".json"):
			_bir_dosya(dizin + ad, ad.get_basename())
		ad = d.get_next()
	d.list_dir_end()
	return veri.size()


func _bir_dosya(yol: String, anahtar: String) -> void:
	var f := FileAccess.open(yol, FileAccess.READ)
	if f == null:
		hatalar.append("%s: açılamadı" % yol)
		return
	var ham := f.get_as_text()
	f.close()
	var j := JSON.new()
	if j.parse(ham) != OK:
		hatalar.append("%s:%d — JSON hatası: %s" % [yol, j.get_error_line(), j.get_error_message()])
		return
	veri[anahtar] = j.data


## Bir listeyi şemaya göre doğrular.
##
## `sema`: {"alan_adı": "tip"} — tip: "str" · "int" · "float" · "bool" ·
## "array" · "dict". Alan eksikse ya da tipi tutmuyorsa hata yazılır.
##
## NEDEN TİP DENETİMİ: JSON'da `"tier": "3"` ile `"tier": 3` farklıdır ve
## ikincisi beklenirken birincisi gelirse oyun sessizce yanlış davranır —
## çöker bile değil, YANLIŞ ÇALIŞIR. Bu en kötü hata türüdür.
func dogrula(anahtar: String, sema: Dictionary, kimlik_alani := "id") -> int:
	var liste = veri.get(anahtar)
	if liste == null:
		hatalar.append("%s: veri yok" % anahtar)
		return 0
	if not (liste is Array):
		hatalar.append("%s: dizi bekleniyordu, %s geldi" % [anahtar, type_string(typeof(liste))])
		return 0
	var gorulen := {}
	var sayi := 0
	for i in (liste as Array).size():
		var satir = liste[i]
		if not (satir is Dictionary):
			hatalar.append("%s[%d]: sözlük değil" % [anahtar, i])
			continue
		for alan in sema.keys():
			if not (satir as Dictionary).has(alan):
				hatalar.append("%s[%d]: '%s' alanı eksik" % [anahtar, i, alan])
				continue
			if not _tip_uygun(satir[alan], String(sema[alan])):
				hatalar.append("%s[%d]: '%s' %s olmalı, %s geldi" % [
					anahtar, i, alan, sema[alan], type_string(typeof(satir[alan]))])
		# KİMLİK TEKRARI: iki içerik aynı kimliği taşırsa biri diğerini sessizce
		# gölgeler ve "eklediğim içerik neden görünmüyor" diye saatler harcanır.
		if (satir as Dictionary).has(kimlik_alani):
			var k := String(satir[kimlik_alani])
			if gorulen.has(k):
				hatalar.append("%s[%d]: '%s' kimliği %d. satırda da var" % [
					anahtar, i, k, int(gorulen[k])])
			gorulen[k] = i
		sayi += 1
	return sayi


func _tip_uygun(deger, tip: String) -> bool:
	match tip:
		"str": return deger is String
		"int": return deger is int or (deger is float and float(deger) == floor(float(deger)))
		"float": return deger is float or deger is int
		"bool": return deger is bool
		"array": return deger is Array
		"dict": return deger is Dictionary
	return true


## Kimliğe göre tek satır getirir; yoksa boş sözlük.
func bul(anahtar: String, kimlik: String, kimlik_alani := "id") -> Dictionary:
	var liste = veri.get(anahtar)
	if not (liste is Array):
		return {}
	for satir in liste:
		if satir is Dictionary and String((satir as Dictionary).get(kimlik_alani, "")) == kimlik:
			return satir
	return {}


## Kaç satır var? İçerik sayacı bunu kullanır.
func say(anahtar: String) -> int:
	var liste = veri.get(anahtar)
	return (liste as Array).size() if liste is Array else 0

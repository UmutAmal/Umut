extends RefCounted
## KOLEKSİYON ÇERÇEVESİ — psikoloji bulgusunun kod karşılığı.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — İÇERİK TEK BAŞINA YETMİYOR
## ═══════════════════════════════════════════════════════════════════════════
##
## Genişleme planı içeriği 8 katına çıkarıyor. Araştırma (Arizona Üniv.
## koleksiyon çalışması; Genshin Impact incelemesi) toplama güdüsünün İKİ
## ŞARTA bağlı olduğunu ölçtü:
##
##   1. **YAPI GÖRÜNÜR OLMALI** — oyuncu neyin parçası olduğunu görmeli.
##   2. **SET TAMAMLANMAYA YAKIN HİSSETTİRMELİ** — "az kaldı" en güçlü itki.
##
## Yapı görünmezse fazla içerik bolluk değil **GÜRÜLTÜ** olur. Yani albüm
## eklemeden 8× içerik eklemek, faydanın çok küçük bir kısmını verir.
## En iyi mobil oyunların ~%70'i koleksiyon meta katmanı kullanıyor
## (SensorTower) — bu bir süs değil, tür standardı.
##
## ═══════════════════════════════════════════════════════════════════════════
## "AZ KALDI" NEDEN AYRI BİR KAVRAM
## ═══════════════════════════════════════════════════════════════════════════
##
## Çalışma şunu ölçüyor: oyuncular seti TAMAMLAMAYA YAKINKEN belirgin biçimde
## daha istekli. Yani %20 dolu bir set ile %85 dolu bir set aynı arayüzde
## GÖSTERİLMEMELİ. `az_kaldi()` o eşiği bilir ve arayüz onu vurgular.
##
## Eşik %70: altı "başlangıç", üstü "bitirilebilir" hissi verir. Çok düşük
## tutmak her seti aciliyetli gösterir ve vurgunun anlamı kaybolur.

const AZ_KALDI_ESIK := 0.70

var setler: Dictionary = {}      ## set_id → {"ad": str, "parcalar": [str]}
var _bulunan: Dictionary = {}    ## set_id → {parca_id: true}
var _kayit_anahtari := "koleksiyon"


func _init(kayit_anahtari := "koleksiyon") -> void:
	_kayit_anahtari = kayit_anahtari


## Set tanımla. `parcalar` sabit ve SIRALI olmalı: oyuncu boşlukları görmeli.
##
## SIRALI OLMASI ÖNEMLİ: rastgele sıralı bir albümde "hangisi eksik" sorusu
## okunmaz. Boşluğun YERİ bilgi taşır.
func set_tanimla(set_id: String, ad: String, parcalar: Array) -> void:
	setler[set_id] = {"ad": ad, "parcalar": parcalar}
	if not _bulunan.has(set_id):
		_bulunan[set_id] = {}


## Bir parça bulundu. Yeni ise `true` döner — kutlama YALNIZ yeni parçada
## çalmalı, yoksa aynı sesi yüzüncü kez duyan oyuncu onu görmez olur.
func bulundu(set_id: String, parca_id: String) -> bool:
	if not _bulunan.has(set_id):
		_bulunan[set_id] = {}
	if (_bulunan[set_id] as Dictionary).has(parca_id):
		return false
	(_bulunan[set_id] as Dictionary)[parca_id] = true
	return true


func var_mi(set_id: String, parca_id: String) -> bool:
	return _bulunan.has(set_id) and (_bulunan[set_id] as Dictionary).has(parca_id)


func tamamlanma(set_id: String) -> float:
	if not setler.has(set_id):
		return 0.0
	var toplam: int = (setler[set_id]["parcalar"] as Array).size()
	if toplam <= 0:
		return 0.0
	return float(_sayilan(set_id)) / float(toplam)


func _sayilan(set_id: String) -> int:
	if not _bulunan.has(set_id):
		return 0
	var n := 0
	for p in (setler[set_id]["parcalar"] as Array):
		if (_bulunan[set_id] as Dictionary).has(String(p)):
			n += 1
	return n


## Bu set "az kaldı" durumunda mı? Arayüz bunu vurgular.
func az_kaldi(set_id: String) -> bool:
	var t := tamamlanma(set_id)
	return t >= AZ_KALDI_ESIK and t < 1.0


## Tamamlanmaya EN YAKIN bitmemiş set — arayüzün en üste koyacağı şey.
## Boş string, tamamlanmamış set kalmadığı anlamına gelir.
func en_yakin_set() -> String:
	var en := ""
	var en_oran := -1.0
	for sid in setler.keys():
		var t := tamamlanma(String(sid))
		if t >= 1.0:
			continue
		if t > en_oran:
			en_oran = t
			en = String(sid)
	return en


## Eksik parçalar — "az kaldı" vurgusunun içeriği.
func eksikler(set_id: String) -> Array:
	if not setler.has(set_id):
		return []
	var out: Array = []
	for p in (setler[set_id]["parcalar"] as Array):
		if not var_mi(set_id, String(p)):
			out.append(String(p))
	return out


## ── KAYIT ───────────────────────────────────────────────────────────────────
## Koleksiyon oyuncunun EMEĞİDİR; kaybolması affedilmez. Kayıt biçimi düz:
## set_id → parça listesi. Bit maskesi kullanılmıyor çünkü parça sayısı
## büyüyecek (30 → 240) ve maske 64 parçada sessizce taşar.
func kaydet(kayit: Object) -> void:
	var d := {}
	for sid in _bulunan.keys():
		d[sid] = (_bulunan[sid] as Dictionary).keys()
	kayit.call("set_value", _kayit_anahtari, d)


func yukle(kayit: Object) -> void:
	var d = kayit.call("get_value", _kayit_anahtari, {})
	if not (d is Dictionary):
		return
	_bulunan.clear()
	for sid in (d as Dictionary).keys():
		var iç := {}
		for p in (d[sid] if d[sid] is Array else []):
			iç[String(p)] = true
		_bulunan[String(sid)] = iç

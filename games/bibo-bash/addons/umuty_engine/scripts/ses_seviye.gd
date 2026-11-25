class_name SesSeviye
extends RefCounted
## SES AYARI KAYDIRICISI → BUS SEVİYESİ.
##
## ── DÜZELTİLEN KUSUR (2026-10-23) ─────────────────────────────────────────
## Her oyun kaydırıcıyı doğrudan yazıyordu:
##     AudioServer.set_bus_volume_db(idx, linear_to_db(v))
## Bu çağrı bus'ın mevcut değerini DEĞİŞTİRMEZ, SİLER. `default_bus_layout.tres`
## içindeki ölçülmüş trim (bibo-market SFX'te +5.0 dB) oyun açılır açılmaz
## üzerine yazılıyordu — yani `tools/qa/bus.py`'nin LUFS ölçümünden türettiği
## dengeleme dosyada duruyor ama ÇALIŞMIYORDU. Sessiz yol kusuru: ayar da
## işliyordu, düzen de yükleniyordu, hiçbir hata yoktu; yalnız ölçüm boşa
## gidiyordu.
##
## Çözüm: kaydırıcı TABANA EKLENİR. Taban, o bus'a ilk yazmadan önce bir kez
## okunur ve saklanır; sonraki çağrılar hep bu pristine değerden hesaplar
## (yoksa ikinci çağrı kendi yazdığını taban sanırdı).
##
## Not: alt bus'lar (Ambiyans · Jingle · UI · Vox) SFX'e gönderir, bu yüzden
## kaydırıcıyı yalnız SFX'e uygulamak dördünü birden kapsar.

static var _taban: Dictionary = {}

## Bus'ın düzenden gelen temel seviyesi (ilk çağrıda yakalanır).
static func taban(ad: String) -> float:
	if _taban.has(ad):
		return float(_taban[ad])
	var i := AudioServer.get_bus_index(ad)
	var v := AudioServer.get_bus_volume_db(i) if i >= 0 else 0.0
	_taban[ad] = v
	return v

## `oran` 0..1 doğrusal. 0 → sustur (taban ne olursa olsun duyulmaz).
## Bus yoksa sessizce atlanır; oyunların hepsinde her bus bulunmaz
## (okey-classic'te müzik yok, night-hunt'ta arayüz sesi yok).
static func uygula(ad: String, oran: float, ek_db := 0.0) -> void:
	var i := AudioServer.get_bus_index(ad)
	if i < 0:
		return
	var t := taban(ad)
	var o := clampf(oran, 0.0, 1.0)
	AudioServer.set_bus_mute(i, o <= 0.001)
	AudioServer.set_bus_volume_db(i, -80.0 if o <= 0.001 else t + linear_to_db(o) + ek_db)

## Test ve sahne yeniden yüklemesi için: yakalanmış tabanları unut.
static func sifirla() -> void:
	_taban.clear()

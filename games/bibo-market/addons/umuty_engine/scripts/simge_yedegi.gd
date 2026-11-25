extends RefCounted
class_name SimgeYedegi
## SİMGE YEDEĞİ — emoji ekranda GÖRÜNMEYİNCE bulundu.
##
## OLAY (2026-09-24, Android 16 / API 36 emülatörü, gerçek cihaz kurulumu):
## bibo-dash'in menüsünde "RECORD 0 · 🍩 0" yazması gerekiyordu; ekranda
## "RECORD 0 ·     0" yazıyordu — çörek yerine BOŞLUK. okey menüsünde kilit
## satırının başındaki 🔒 tamamen yoktu. Android 13 emülatöründe ikisi de
## çiziliyordu.
##
## Cihazda `NotoColorEmoji.ttf` DURUYOR. Yani dosya eksik değil; motor onu
## kullanamıyor. Android 15'ten beri Noto Color Emoji COLRv1 biçiminde ve
## Godot 4.6.2'nin FreeType yapılandırması o biçimi çizemiyor. Sonuç: sistem
## yedeğine düşen her emoji SESSİZCE kayboluyor — hata yok, uyarı yok, boşluk.
##
## Etkilenen yer sekiz oyunun tamamı ve bazıları ANLAM taşıyor:
##   night-hunt → 🌐 dil düğmesi (boş bir düğme kalıyor)
##   okey       → 😄 😅 🔥 🤔 👏 emoji çubuğu (beş boş düğme)
##   dash       → 🍩 madeni para sayacı
##   market     → 🪙 💎 🧱 kaynak göstergeleri
##
## ÇÖZÜM — SİSTEME GÜVENME, TAŞI.
## Tek kaynak bir tek-renk simge yazı tipi (Noto Emoji, OFL) pakete konuyor ve
## oyunun KENDİ yazı tiplerine YEDEK olarak bağlanıyor. Böylece simgeler her
## Android sürümünde, her üreticide aynı çiziliyor ve oyunun sanat diline de
## renkli emojiden daha çok uyuyor (bu oyunlar düz renkli arayüzler).
##
## Dosya YALNIZ gerçekten kullanılan 46 simgeye indirildi: 865 KB → 21.8 KB.
##
## NEDEN `.import` İÇİNDEN DEĞİL: `fallbacks=[...]` alanına uid yazıp yeniden
## içe aktardım, `FontFile.fallbacks` boş geldi (ölçüldü). Çalışan yol kaynağı
## yükleyip özelliği koddan atamak; `load()` aynı örneği döndürdüğü için bir
## kez atamak tüm kullanım yerlerini kapsıyor.
##
## MASAÜSTÜNDE ETKİSİ YOK VE BU DOĞRU: macOS'ta sistem emoji yazı tipi zaten
## çalışıyor, ölçüm de bunu gösterdi (yedekli ve yedeksiz genişlik aynı: 44.0).
## "Burada fark etmiyor" demek "gereksiz" demek değil — kusur cihazda.

const YOL := "res://assets/fonts/umutysymbols/UmutySymbols.ttf"

## ── KAYNAĞI CANLI TUTMAK ZORUNLU ───────────────────────────────────────────
##
## İlk sürüm yedeği bağlıyordu ve bağlama ANINDA doğruydu (ölçüldü: atamadan
## hemen sonra `fallbacks.size() == 1`). Ama fonksiyon dönünce yerel değişken
## kapsam dışı kalıyor, `Resource` sayacı sıfırlanıyor ve kaynak ÖNBELLEKTEN
## DÜŞÜYOR. Bir sonraki `load()` diski yeniden okuyup TEMİZ bir örnek veriyor —
## yedek yok. Yani iş yapılıyor ve hemen ardından siliniyordu; hiçbir hata da
## çıkmıyordu.
##
## `static var` betik yüklü kaldığı sürece yaşar; betiği `main.gd` `preload`
## ettiği için bu oyunun ömrü demek. Listeyi tutmak kaynakları canlı tutar.
static var _tutulan: Array[Resource] = []


## Pakete giren HER yazı tipine simge yedeğini bağla.
##
## Yazı tipleri diskten taranır, elle listelenmez: yeni bir yüz eklendiğinde
## kimse bu çağrıyı güncellemeyi unutamaz çünkü güncellenecek liste yok.
static func kur() -> void:
	if not ResourceLoader.exists(YOL):
		return
	var simge: FontFile = load(YOL)
	if simge == null:
		return
	if not _tutulan.has(simge):
		_tutulan.append(simge)
	for yol in _yazi_tipleri():
		var f = load(yol)
		if f is FontFile:
			_bagla(f as FontFile, simge)
			if not _tutulan.has(f):
				_tutulan.append(f)
	# ── `ThemeDB.fallback_font` DA BAĞLANMALI ─────────────────────────────
	# BULUNDU (2026-09-26, night-hunt künye paneli): `kur()` yedeği varlık
	# yazı tiplerine ve `gui/theme/custom_font`a bağlıyordu ama motorun
	# VARSAYILAN yazı tipine bağlamıyordu. night-hunt'ın HUD'u
	# `_font = ThemeDB.fallback_font` kullanıyor; o yazı tipiyle çizilen her
	# emoji sessizce kayboluyor. Cihazda görüldü: dil düğmesindeki 🌐 hiç
	# çizilmedi, yalnız "TÜRKÇE" kaldı — oysa küre (U+1F310) alt kümede VAR.
	#
	# Bu delik, düğmeye açıkça yazı tipi verilene kadar görünmüyordu: tema
	# üzerinden çizilen ⓘ düğmesi doğru görünüyor. Yani kusur "emoji yok"
	# değil, "hangi yazı tipiyle çizdiğine bağlı" — en sinsi biçimi.
	var vsy = ThemeDB.fallback_font
	if vsy is FontFile:
		_bagla(vsy as FontFile, simge)
		if not _tutulan.has(vsy):
			_tutulan.append(vsy)
	# Tema varsayılanı ayrı bir kaynak olabilir (night-hunt, okey).
	var tema = ProjectSettings.get_setting("gui/theme/custom_font", "")
	if tema is String and tema != "" and ResourceLoader.exists(tema):
		var tf = load(tema)
		if tf is FontFile:
			_bagla(tf as FontFile, simge)
			if not _tutulan.has(tf):
				_tutulan.append(tf)


static func _bagla(hedef: FontFile, simge: FontFile) -> void:
	if hedef == simge:
		return
	for mevcut in hedef.fallbacks:
		if mevcut == simge:
			return                      # iki kez bağlama
	var liste := hedef.fallbacks.duplicate()
	liste.append(simge)
	hedef.fallbacks = liste


static func _yazi_tipleri() -> Array[String]:
	var bulunan: Array[String] = []
	var kok := "res://assets/fonts"
	var d := DirAccess.open(kok)
	if d == null:
		return bulunan
	d.list_dir_begin()
	var ad := d.get_next()
	while ad != "":
		if d.current_is_dir() and not ad.begins_with("."):
			var alt := DirAccess.open(kok + "/" + ad)
			if alt:
				alt.list_dir_begin()
				var dosya := alt.get_next()
				while dosya != "":
					# Dışa aktarılmış pakette kaynak `.ttf` yerine içe
					# aktarılmış hâli durur; `.import` uzantısını atmak
					# her iki durumda da doğru yolu verir.
					var temiz := dosya.trim_suffix(".import")
					if temiz.to_lower().ends_with(".ttf") \
							or temiz.to_lower().ends_with(".otf"):
						var tam := kok + "/" + ad + "/" + temiz
						if not bulunan.has(tam) and ResourceLoader.exists(tam):
							bulunan.append(tam)
					dosya = alt.get_next()
				alt.list_dir_end()
		ad = d.get_next()
	d.list_dir_end()
	return bulunan

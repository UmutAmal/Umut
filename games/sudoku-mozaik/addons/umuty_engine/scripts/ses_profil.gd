class_name SesProfil
extends RefCounted
## MASTER SES PROFİLİ — telefon hoparlörü ile kulaklık için ayrı işleme.
##
## ── SORUN ─────────────────────────────────────────────────────────────────
## Miks tek bir hedefe göre yapılıyor ve o hedef belirsiz. Telefon
## hoparlörünün fiziksel sınırı ölçülebilir: 200 Hz altını neredeyse hiç
## vermez, 2–4 kHz arasını (konuşma anlaşılırlığı bandı) ise olduğundan
## güçlü verir. Bas ağırlıklı bir miks bu cihazda hem boğuk hem sessiz
## duyulur — oyuncu sesi kısar, sonra hiç açmaz. "Ucuz ses" hissinin en
## büyük tek sebebi budur, dosya kalitesi değil.
##
## ── ÇÖZÜM ─────────────────────────────────────────────────────────────────
## Master bus'a çalışma anında takılan iki efekt:
##   • Yüksek geçiren (high-pass)  → hoparlörün veremediği bası kes.
##     Kesilmeyen bas, hoparlörde sadece distorsiyon üretir; onu kesmek
##     toplam sesi YÜKSELTİR, kısmaz.
##   • Tepe (peak) filtresi        → 3 kHz'de +2,5 dB anlaşılırlık.
## Kulaklık profili bu ikisini KAPATIR (efekt silinmez, `enabled=false`):
## her profil değişiminde efekt oluşturup yok etmek, çalan sesin ortasında
## bus yeniden kurulumu demek ve duyulabilir bir tık üretir.
##
## ── NEDEN KOD, NEDEN .tres DEĞİL ──────────────────────────────────────────
## `default_bus_layout.tres` yüklenirken bir kez okunur; oyuncunun ayarı
## (hoparlör/kulaklık) çalışma anında değişebilir ve yeniden yükleme tüm
## bus kazançlarını sıfırlar. Efektleri çalışma anında takmak, ölçülmüş
## trim'lere dokunmadan yalnız filtre katmanını ekler.
##
## ── ÖLÇÜM ─────────────────────────────────────────────────────────────────
## `tools/qa/ses_profil.py` bu sınıfın ürettiği filtreyi aynı katsayılarla
## uygulayıp spektrumu karşılaştırır. "Kulağa iyi geliyor" denmez; ölçülen
## bant enerjisi verilir.

const BUS := "Master"
const PROFILLER := ["hoparlor", "kulaklik"]

## Hoparlör profili: kesim ve vurgu.
## 180 Hz seçildi çünkü tipik telefon hoparlörü −10 dB noktası 200–250 Hz
## arasındadır; 180 kesim, hâlâ duyulabilen bası korurken distorsiyonu keser.
const HP_KESIM := 180.0
const TEPE_FREKANS := 3000.0
const TEPE_KAZANC := 2.5
const TEPE_BANT := 1.2

const AD_HP := "SesProfil_HP"
const AD_EQ := "SesProfil_EQ"

## EQ21 bant merkezleri (Hz): 22 32 44 63 90 125 180 250 355 500 710 1000
## 1400 2000 2800 4000 5600 8000 11300 16000 20000
## 3 kHz civarı iki banda düşer (2800 ve 4000); ikisine birlikte vurmak
## tepeyi 2,5 dB'ye çıkarır. `AudioEffectPeakFilter` Godot 4.6'da YOK —
## ilk yazımda onu kullandım ve derleme kırıldı; EQ21 tek doğru araç.
const BANT_2800 := 14
const BANT_4000 := 15
const BANT_2800_DB := 2.0
const BANT_4000_DB := 1.5


## Profili uygular. `profil` bilinmiyorsa "kulaklik" (düz) sayılır: yanlış
## profil takmak, profilsiz bırakmaktan kötüdür.
static func uygula(profil: String) -> String:
	var idx := AudioServer.get_bus_index(BUS)
	if idx < 0:
		return ""
	var hoparlor := profil == "hoparlor"
	_efekt(idx, AD_HP, hoparlor, func() -> AudioEffect:
		var e: AudioEffectHighPassFilter = AudioEffectHighPassFilter.new()
		e.cutoff_hz = HP_KESIM
		e.resonance = 0.7
		return e)
	_efekt(idx, AD_EQ, hoparlor, func() -> AudioEffect:
		var q: AudioEffectEQ21 = AudioEffectEQ21.new()
		q.set_band_gain_db(BANT_2800, BANT_2800_DB)
		q.set_band_gain_db(BANT_4000, BANT_4000_DB)
		return q)
	return "hoparlor" if hoparlor else "kulaklik"


## Efekti bulur, yoksa üretir, sonra `acik` durumuna getirir.
## Ada göre arama yapılır çünkü Godot efektlere kimlik vermez; sıra numarası
## ile aramak, araya başka bir efekt girince yanlış efekti açıp kapatırdı.
static func _efekt(idx: int, ad: String, acik: bool, uret: Callable) -> void:
	for i in AudioServer.get_bus_effect_count(idx):
		var mevcut := AudioServer.get_bus_effect(idx, i)
		if mevcut != null and mevcut.resource_name == ad:
			AudioServer.set_bus_effect_enabled(idx, i, acik)
			return
	if not acik:
		return
	var yeni: AudioEffect = uret.call()
	yeni.resource_name = ad
	AudioServer.add_bus_effect(idx, yeni)
	AudioServer.set_bus_effect_enabled(idx, AudioServer.get_bus_effect_count(idx) - 1, true)


## Kayıttaki ayarı okur ve uygular. Anahtar yoksa "kulaklik" — düz miks,
## yani bugüne kadarki davranış. Varsayılanı değiştirmek, mevcut oyuncunun
## sesini haberi olmadan değiştirmek olurdu.
static func kayittan(bus: Object) -> String:
	var p := "kulaklik"
	if bus != null and bus.has_method("get_value"):
		p = str(bus.call("get_value", "ses_profili", "kulaklik"))
	return uygula(p)


## Sınama için: etkin efekt adları.
static func etkin_efektler() -> Array:
	var idx := AudioServer.get_bus_index(BUS)
	var out: Array = []
	if idx < 0:
		return out
	for i in AudioServer.get_bus_effect_count(idx):
		var e := AudioServer.get_bus_effect(idx, i)
		if e != null and AudioServer.is_bus_effect_enabled(idx, i):
			out.append(e.resource_name)
	return out

extends SceneTree
## BOSS MADALYASI ULAŞILABİLİR Mİ — her boss satırı için. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Patron canı görev hedefine EŞİT kuruluyor, ölçüt `boss_hits`, dolayısıyla
## ölçüt hedefin ÜSTÜNE ÇIKAMAZ. Eski madalya eşikleri ise vuruş cinsinden
## hedefin 1,5 ve 2,4 katıydı: dört boss görevinin dördünde de gümüş ve altın
## MATEMATİKSEL OLARAK İMKÂNSIZDI. Oyun hatasız çalışıyordu, testler geçiyordu,
## kapı yeşildi — kusur yalnız ARİTMETİKTE duruyordu.
##
## Bu sınıf kusuru hiçbir çalışma zamanı denetimi yakalayamaz: ortada çöken,
## donan ya da boş kalan bir şey yok. Yakalayan tek şey, "bu ödül verilebilir
## mi" sorusunun DOĞRUDAN sorulmasıdır. Test tam olarak onu sorar.
##
## BİRİM KARIŞMASI — ASIL RİSK BU DEĞİŞİKLİĞİN KENDİSİNDE:
## alan adı (`medal_silver`) aynı kaldı ama ANLAMI vuruştan saniyeye döndü.
## Eski bir vuruş değeri (gümüş 12) geri yazılırsa hiçbir şey patlamaz —
## "12 saniye kalan" diye okunur ve altın/gümüş BEDAVAYA dönüşür. Yani bu
## değişiklik, erişilemez madalyayı erişilmesi ÇOK KOLAY madalyaya çevirme
## riski doğurur. Bu yüzden denetim iki yönlüdür: eşik ne süreyi aşabilir
## (erişilemez) ne de süreye göre önemsiz kalabilir (bedava).
##
## BANTLAR eski ladder'ın kendi oranlarından gelir: gümüş = T×(1−1/1,5) ≈
## %33·T, altın = T×(1−1/2,4) ≈ %58·T. Bantlar bunların etrafında tutulur.
##
## KARŞI SINAMA (yapıldı, aşağıdaki iki yön de):
##   · gümüş = 12 (eski VURUŞ değeri, T=140) → "bedava" koluyla DÜŞÜYOR
##   · gümüş = 200 (süreden büyük)            → "erişilemez" koluyla DÜŞÜYOR
const GUMUS_ALT := 0.15   # T'nin altında kalırsa madalya bedavalaşır
const ALTIN_ALT := 0.40
const ALTIN_UST := 0.85   # bunun üstü pratikte erişilemez
const VERI := "res://data/content/arena1_missions.json"

func _initialize() -> void:
	var hata := 0
	var f := FileAccess.open(VERI, FileAccess.READ)
	if f == null:
		push_error("[boss_madalya] veri okunamadı: %s" % VERI)
		quit(1)
		return
	var ham: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	var satirlar: Array = _satirlari_bul(ham)
	if satirlar.is_empty():
		push_error("[boss_madalya] görev satırı bulunamadı — veri şeması değişmiş olabilir")
		quit(1)
		return

	var boss_sayisi := 0
	for m in satirlar:
		if String((m as Dictionary).get("mission_type", "")) != "boss":
			continue
		boss_sayisi += 1
		var d: Dictionary = m
		var sure := float(d.get("time_limit_sec", 0.0))
		var gm := float(d.get("medal_silver", 0.0))
		var al := float(d.get("medal_gold", 0.0))
		var ad := "hedef=%d" % int(d.get("target", 0))

		# Madalya artık KALAN SANİYE. Erişilebilir olması, eşiğin görev
		# süresinden KÜÇÜK olması demektir — oyuncu o kadar süre bırakabilsin.
		if gm >= sure:
			push_error("[boss_madalya] %s · gümüş erişilemez: eşik %.0f s ≥ süre %.0f s" % [ad, gm, sure])
			hata += 1
		if al >= sure or al > sure * ALTIN_UST:
			push_error("[boss_madalya] %s · altın erişilemez: eşik %.0f s, süre %.0f s (üst sınır %.0f s)"
				% [ad, al, sure, sure * ALTIN_UST])
			hata += 1
		# BEDAVALAŞMA KOLU — eşik süreye göre önemsizse madalya kademe olmaktan çıkar.
		# Eski VURUŞ değerleri (12, 21, 28...) buraya düşer: T=140 için 12 s = %8.
		if gm < sure * GUMUS_ALT:
			push_error("[boss_madalya] %s · gümüş bedava: eşik %.0f s = süreyi %.0f%%'i (alt sınır %.0f%%) — vuruş değeri mi kalmış?"
				% [ad, gm, 100.0 * gm / sure, 100.0 * GUMUS_ALT])
			hata += 1
		if al < sure * ALTIN_ALT:
			push_error("[boss_madalya] %s · altın bedava: eşik %.0f s = sürenin %.0f%%'i (alt sınır %.0f%%) — vuruş değeri mi kalmış?"
				% [ad, al, 100.0 * al / sure, 100.0 * ALTIN_ALT])
			hata += 1
		# Kademe gerçekten kademe mi — altın gümüşten zor olmalı.
		if al <= gm:
			push_error("[boss_madalya] %s · altın (%.0f s) gümüşten (%.0f s) kolay" % [ad, al, gm])
			hata += 1
		# Bronz, patronu indiren herkese verilmeli: 0 s kalan da bronz almalı.
		if float(d.get("medal_bronze", 0.0)) > 0.0:
			push_error("[boss_madalya] %s · bronz eşiği 0 değil (%.0f) — zor bitiren madalyasız kalır"
				% [ad, float(d.get("medal_bronze", 0.0))])
			hata += 1

	if boss_sayisi == 0:
		push_error("[boss_madalya] hiç boss görevi bulunamadı — test körleşmiş")
		hata += 1

	print("[boss_madalya] %d boss görevi denetlendi · %s" % [boss_sayisi, "PASS" if hata == 0 else "FAIL"])
	quit(1 if hata > 0 else 0)

func _satirlari_bul(ham: Variant) -> Array:
	if ham is Array:
		return ham
	if ham is Dictionary:
		for v in (ham as Dictionary).values():
			if v is Array and not (v as Array).is_empty() and (v as Array)[0] is Dictionary:
				return v
	return []

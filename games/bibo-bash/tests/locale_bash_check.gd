extends SceneTree
## L-2c: görev adları + brief'ler 4 dilde çevriliyor mu (4 bölgeden örnekler).
func _init() -> void:
	var probe := Node.new()
	root.add_child(probe)
	TranslationServer.set_locale("en")
	var c1: bool = probe.tr("AÇILIŞ GÜNÜ") == "OPENING DAY"
	var c2: bool = probe.tr("Sib son kozunu oynuyor. Bitir bu işi.").contains("last card")
	TranslationServer.set_locale("de")
	var c3: bool = probe.tr("BÜYÜK PASPAS") == "DER GROSSE MOPP"
	TranslationServer.set_locale("es")
	var c4: bool = probe.tr("FARAŞ DAN GELİYOR") == "AHÍ VIENE DAN"
	TranslationServer.set_locale("fr")
	var c5: bool = probe.tr("BÜYÜK FİNAL") == "LE GRAND FINALE"
	var c6: bool = probe.tr("Vac-O-Matic'in son dönüşü. Blip City'yi kurtar!").contains("Sauve")
	TranslationServer.set_locale("tr")
	var ok := c1 and c2 and c3 and c4 and c5 and c6
	print("[bloc] ad-en=%s brief-en=%s ad-de=%s ad-es=%s ad-fr=%s brief-fr=%s -> %s" % [
		c1, c2, c3, c4, c5, c6, "PASS" if ok else "FAIL"])
	quit(0 if ok else 1)

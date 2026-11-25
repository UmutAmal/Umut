extends SceneTree
## 4 bölgenin elle görev yayları yükleniyor mu: sayılar + ilk/son görev adları + boss sayısı.
func _init() -> void:
	var db = load("res://scripts/data/content_db.gd").new()
	db.load_all()
	var expect := {
		"corner_market": ["AÇILIŞ GÜNÜ", "ŞEFİN SINAVI"],
		"food_court": ["AKŞAM SERVİSİ", "ŞEF PASPASIN SONU"],
		"apartment_lobby": ["LOBİ NÖBETİ", "SON FARAŞ"],
		"rooftop_party": ["PARTİ BAŞLIYOR", "BÜYÜK FİNAL"],
	}
	var ok := true
	var total := 0
	for aid in expect:
		var rows: Array = db.missions_for(aid)
		total += rows.size()
		var bosses := 0
		for r in rows:
			if String(r.get("mission_type", "")) == "boss":
				bosses += 1
		var first := String(rows[0].get("name", "")) if rows.size() > 0 else ""
		var last := String(rows[rows.size() - 1].get("name", "")) if rows.size() > 0 else ""
		var this_ok: bool = rows.size() == 20 and first == expect[aid][0] and last == expect[aid][1] and bosses == 3
		print("[campaign] %s: %d görev, %d boss, '%s'..'%s' -> %s" % [aid, rows.size(), bosses, first, last, "OK" if this_ok else "HATA"])
		ok = ok and this_ok
	print("[campaign] toplam elle görev (kampanya): %d -> %s" % [total, "PASS" if ok and total == 80 else "FAIL"])
	quit(0 if ok and total == 80 else 1)

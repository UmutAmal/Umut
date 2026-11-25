extends SceneTree
## SEVİYE MERDİVENİ: her seviye bir altını yenmeli. Yenmiyorsa "zorluk" etiketten ibarettir.
##
## ═══════════════════════════════════════════════════════════════════════════
## EŞİKLER SIKILAŞTIRILDI (2026-09-30) — ÖLÇÜM DETERMİNİSTİK
## ═══════════════════════════════════════════════════════════════════════════
##
## Ölçüldü: iki ayrı koşu ONDALIĞINA KADAR aynı sonucu veriyor (fizik yok,
## tohumlar sabit). Deterministik bir ölçümde eşik, istatistiksel anlamlılığın
## tabanında durmak zorunda DEĞİLDİR — ölçülen değere yaklaşabilir, çünkü sayı
## ancak KOD değişince değişir.
##
## Eski eşikler %52 / %55 idi ve gerçek değerler çok daha iyiydi:
##   Kolay/Acemi %64,8 · Normal/Kolay %60,1 · Zor/Normal %65,9
##   Uzman/Zor %57,6 · **Uzman/Acemi %77,3**
## Yani oyun yazı-turaya kadar bozulsa bile geçit yeşil yanardı. Eşik artık
## KAZANILMIŞ KALİTEYİ KORUYOR: komşu seviyeler %55, uçtan uca %70 (ölçülen
## %77,3'ün 7 puan altında — meşru yeniden dengelemeye yer bırakır, çöküşü
## yakalar).
##
## ═══════════════════════════════════════════════════════════════════════════
## BİTMEYEN MAÇLAR ARTIK SESSİZCE DÜŞMÜYOR
## ═══════════════════════════════════════════════════════════════════════════
##
## Eski `_duel` kazananı olmayan maçı hiç saymıyor ve oranı KALAN maçlardan
## hesaplıyordu. Maçların %90'ı kazanansız bitse bile test kalan %10'dan bir
## oran üretip yeşil yanabilirdi — ölçülen örneklemin sessizce küçülmesi.
##
## ★ İLK ÖLÇÜMÜMÜ YANLIŞ ETİKETLEDİM ve düzeltildi: kazananı olmayan maçların
## çoğu KİLİTLENME DEĞİL, kuralın kendisi. `game.gd` yığın tükenince eli
## berabere kapatıyor (`bitis == "yigin"`) ve bu Türk okeyinde standarttır.
## İkisini ayırmadan "%33 maç bitmiyor" demek yanlış olurdu. Artık üçü ayrı
## sayılıyor: kazanan · meşru beraberlik · GERÇEK kilitlenme (4000 hamle
## dolduğu hâlde el hâlâ bitmemiş).
const KILIT_ORAN := 0.01      # gerçek kilitlenme oranı — bu, kusurdur
const BERABERE_ORAN := 0.40   # beraberlik oranı: tasarım sinyali, üst sınır

## Dönüş: [kazanan, bitiş_sebebi]. Sebep ayrımı olmadan beraberlik ile
## kilitlenme aynı kovaya düşer ve ölçüm yanlış şeyi söyler.
func _match(levels: Array, seed_value: int) -> Array:
	var g := OkeyGame.new()
	g.setup(seed_value, OkeyGame.Variant.NORMAL, 0)
	var bots: Array = []
	for i in 4:
		bots.append(OkeyBot.new(levels[i], seed_value * 31 + i))
	var guard := 0
	while g.phase != OkeyGame.Phase.FINISHED and guard < 4000:
		guard += 1
		var p: int = g.turn
		var b: OkeyBot = bots[p]
		if g.phase == OkeyGame.Phase.DRAW:
			var t: OkeyTile = g.left_discard(p)
			if t != null and b.want_discard(g.hands[p], t, g.indicator):
				g.draw_discard(p)
			elif not g.draw_stock(p):
				g.draw_discard(p)
		else:
			for x in bots:
				(x as OkeyBot).note_seen(g.left_discard(p))
			g.discard(p, b.choose_discard(g.hands[p], g.indicator))
	if g.phase != OkeyGame.Phase.FINISHED:
		return [-1, "kilit"]
	return [g.winner, String(g.bitis)]

var _kilit := 0
var _berabere := 0
var _toplam := 0


var _duel_berabere := 0


func _duel(hi: int, lo: int, n: int) -> float:
	var lv := [hi, lo, hi, lo]
	var a := 0
	var b := 0
	_duel_berabere = 0
	for s in range(1, n + 1):
		var r: Array = _match(lv, s * 613)
		var w: int = int(r[0])
		_toplam += 1
		if w == 0 or w == 2: a += 1
		elif w == 1 or w == 3: b += 1
		elif String(r[1]) == "kilit": _kilit += 1
		else:
			_berabere += 1
			_duel_berabere += 1
	return 0.5 if a + b == 0 else float(a) / float(a + b)

func _initialize() -> void:
	var N := 200
	var names := OkeyBot.LEVEL_NAMES
	var ok := true
	for i in range(1, OkeyBot.LEVEL_NAMES.size()):
		var r := _duel(i, i - 1, N)
		var isaret := "✓" if r > 0.55 else "✗"
		if r <= 0.55: ok = false
		print("  %-7s vs %-7s → %.1f%% %s   (berabere %%%.0f)"
			% [names[i], names[i - 1], r * 100.0, isaret,
			   float(_duel_berabere) / float(N) * 100.0])
	var r2 := _duel(OkeyBot.Level.UZMAN, OkeyBot.Level.ACEMI, N)
	print("  %-7s vs %-7s → %.1f%% %s   (berabere %%%.0f)"
		% ["Uzman", "Acemi", r2 * 100.0, "✓" if r2 > 0.70 else "✗",
		   float(_duel_berabere) / float(N) * 100.0])
	var ko: float = 0.0 if _toplam == 0 else float(_kilit) / float(_toplam)
	var bo: float = 0.0 if _toplam == 0 else float(_berabere) / float(_toplam)
	var bitti: bool = ko <= KILIT_ORAN and bo <= BERABERE_ORAN
	print("  kilitlenen el : %d/%d (%%%.1f) %s"
		% [_kilit, _toplam, ko * 100.0, "✓" if ko <= KILIT_ORAN else "✗ el hiç bitmiyor"])
	print("  berabere el   : %d/%d (%%%.1f) %s"
		% [_berabere, _toplam, bo * 100.0,
		   "✓" if bo <= BERABERE_ORAN else "✗ kazananı olmayan el fazla"])
	var iyi: bool = ok and r2 > 0.70 and bitti
	print("\n[merdiven] " + ("TUTARLI" if iyi else "BOZUK — eşik altında ya da maçlar bitmiyor"))
	quit(0 if iyi else 1)

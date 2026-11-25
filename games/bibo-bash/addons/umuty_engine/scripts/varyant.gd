extends RefCounted
## PROSEDÜREL VARYANT ÜRETECİ — 1 model → N görünüm.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Genişleme planı içeriği 8 katına çıkarıyor: bibo-market 30 → 240 ürün,
## bibo-dash 18 → 144 engel, bibo-bash 8 → 64 prop ailesi. Bunların hepsine
## AYRI MODEL bulmak ya da yapmak tek kişilik bir ekip için mümkün değil.
##
## Araştırmanın (`docs/RAKIP_TARAMASI.md`) verdiği cevap: prosedürel üretim +
## elle işlenmiş anlar. Bu modül prosedürel ayağıdır — bir temel modelden
## kurallı biçimde birbirinden ayırt edilebilir varyantlar üretir.
##
## ═══════════════════════════════════════════════════════════════════════════
## HANGİ EKSENDE OYNANIR — VE NEDEN
## ═══════════════════════════════════════════════════════════════════════════
##
## Bu depoda ölçülerek öğrenildi ki **PARLAKLIK EKSENİ SERBEST DEĞİLDİR**:
##
##   · `value_scale.gd` her öğeyi bir değer bandına ATAR (zemin/oyun/kahraman).
##     Bandın dışına çıkmak figür–zemin okunurluğunu bozar; bibo-market'te bu
##     ölçüldü ve dokuz eşyanın dokuzu da 3:1 eşiğinin altına düşmüştü.
##   · Dokulu modelde `albedo_color` bir ÇARPANDIR ve **beyazın üstüne
##     çıkamaz** — motor kırpar. Ölçüldü: çarpanı 1.46'dan 2.26'ya çıkarmak
##     ekranda %1 değişim yaptı, ama renk beyaza yıkandı.
##
## Dolayısıyla varyant üretimi **TON (hue) ekseninde** çalışır. Ton bedavadır:
## değeri değiştirmez, bandı bozmaz, kırpılmaz. Doygunluk band penceresi
## içinde küçük oynatılır. Parlaklığa DOKUNULMAZ.
##
## İkinci eksen GEOMETRİ: ölçek oranları ve isteğe bağlı aksesuar. Bunlar da
## değer yapısına dokunmaz.

const KOLEKSIYON_ATLA := "qa_zemin"   ## zemin süslemesi varyantlanmaz

## Ton kayması görünür olsun diye uygulanan en düşük doygunluk.
## Doygunluğu bunun altındaki bir albedoda ton kaydırmak ekranda HİÇBİR ŞEY
## değiştirmez — ama ton ölçen test tam ayrım raporlar. Bkz. `uygula()`.
const DOYGUNLUK_TABANI := 0.35


## Bir modele varyant uygular. Aynı tohum → aynı sonuç (deterministik).
##
## `secenekler`:
##   "ton_araligi"  : float — kaç derece kaydırılabilir (varsayılan 360, tam serbest)
##   "doygunluk"    : float — ±oynatma payı (varsayılan 0.10)
##   "olcek"        : float — ±oran payı (varsayılan 0.08)
##   "desen"        : Array — surface_kit desen adları; boşsa dokunulmaz
##   "indeks"/"toplam" : int — verilirse ton RASTGELE DEĞİL EŞİT DAĞITILIR
static func uygula(kok: Node3D, tohum: int, secenekler := {}) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	var ton_araligi: float = float(secenekler.get("ton_araligi", 360.0)) / 360.0
	var doy_pay: float = float(secenekler.get("doygunluk", 0.10))
	var olcek_pay: float = float(secenekler.get("olcek", 0.08))
	var desenler: Array = secenekler.get("desen", [])

	# ── TON RASTGELE DEĞİL, EŞİT DAĞITILIR — TEST BUNU DAYATTI ─────────────
	#
	# İlk sürüm tonu rastgele kaydırıyordu ve test reddetti: sekiz varyanttan
	# ikisi yalnız 0.022 ton (~8°) uzağa düştü, yani insan gözü onları "aynı
	# renk" görürdü. Sebep doğum günü paradoksu — rastgele N nokta bir çembere
	# eşit dağılmaz, kümelenir.
	#
	# `indeks`/`toplam` verilirse ton çemberde EŞİT aralıklara yerleştirilir:
	# 8 varyant için aralarında garantili 45°. Küçük bir sarsıntı (aralığın
	# %25'i kadar) tekdüzeliği kırar ama komşuya değmez.
	#
	# Verilmezse eski davranış sürer (tek bir varyant üretmek için yeterli).
	var ton_kayma: float
	if secenekler.has("toplam") and int(secenekler["toplam"]) > 1:
		var toplam := int(secenekler["toplam"])
		var indeks := int(secenekler.get("indeks", 0))
		var adim := 1.0 / float(toplam)
		var sarsinti := rng.randf_range(-adim * 0.25, adim * 0.25)
		ton_kayma = float(indeks) * adim + sarsinti
	else:
		ton_kayma = rng.randf_range(-ton_araligi, ton_araligi)

	var say := 0
	for mi in _meshler(kok):
		if (mi as Node).is_in_group(KOLEKSIYON_ATLA):
			continue
		var m: Material = (mi as MeshInstance3D).get_active_material(0)
		var sm: StandardMaterial3D = m as StandardMaterial3D
		if sm == null:
			continue
		var kopya := sm.duplicate() as StandardMaterial3D
		var c := kopya.albedo_color
		# ── DOYGUNLUK TABANI — TESTİN YALAN SÖYLEDİĞİ YER ──────────────────
		#
		# İndirilen CC0 dokulu modellerde `albedo_color` tipik olarak beyaza
		# yakın bir ÇARPANDIR (doygunluk ≈ 0). `Color.from_hsv(h, 0, v)` ise
		# **h ne olursa olsun aynı griyi** üretir: ton kayar ama ekranda
		# hiçbir şey değişmez.
		#
		# Asıl tehlike ölçüm tarafında: `ton_kimligi()` `albedo_color.h`
		# okuyor ve h korunduğu için test **tam ayrım raporlar**. Yani araç
		# "sekiz varyant birbirinden uzak" der, oyuncu sekiz özdeş gri görür.
		# Hafızadaki "dokulu varlık tuzağı"nın ölçüm tarafındaki karşılığı.
		#
		# Çözüm: ton uygulanacaksa doygunluk GÖRÜNÜR bir tabana çekilir.
		# Taban düşük tutuldu (0.35) — amaç modeli boyamak değil, ton
		# kaymasını görünür kılmak.
		var h := fposmod(c.h + ton_kayma, 1.0)
		var taban: float = maxf(c.s, DOYGUNLUK_TABANI)
		var s := clampf(taban + rng.randf_range(-doy_pay, doy_pay), 0.0, 1.0)
		kopya.albedo_color = Color.from_hsv(h, s, c.v, c.a)
		# Yayım da varsa aynı tona kaydırılır; yoksa nesne kendi ışığıyla
		# çelişir ve "boyanmış" durur.
		if kopya.emission_enabled:
			var e := kopya.emission
			kopya.emission = Color.from_hsv(fposmod(e.h + ton_kayma, 1.0), e.s, e.v, e.a)
		(mi as MeshInstance3D).set_surface_override_material(0, kopya)
		say += 1

	# GEOMETRİ: oran oynatması. Tekdüze ölçek "aynı şeyin büyüğü" olur;
	# eksenlere FARKLI oran vermek gerçekten başka bir nesne hissi verir.
	if olcek_pay > 0.0:
		# ── ÇARPILIR, ÜZERİNE YAZILMAZ (denetimde bulundu) ────────────────
		# Burada `kok.scale = Vector3(...)` yazıyordu. İndirilen GLB'ler
		# oyun ölçeğine `kok.scale` ile getiriliyor (bu depoda standart yol);
		# üzerine yazmak o normalizasyonu **~1.0'a sıfırlar** ve nesne yanlış
		# boyda kalır. Varyant bir SAPMA olmalı, bir sıfırlama değil.
		kok.scale *= Vector3(
			1.0 + rng.randf_range(-olcek_pay, olcek_pay),
			1.0 + rng.randf_range(-olcek_pay, olcek_pay),
			1.0 + rng.randf_range(-olcek_pay, olcek_pay))

	if not desenler.is_empty():
		var d := String(desenler[rng.randi() % desenler.size()])
		# ── EKSİK MODÜL ÇÖKERTMEZ (denetimde bulundu) ─────────────────────
		# Motor her oyuna kopyalanıyor ama kopyalar EŞİT DEĞİL: aurora-2048'de
		# `surface_kit.gd` ve `value_scale.gd` hiç yok (10 motor dosyası
		# eksik). `load` orada null döner ve `kit.apply(...)` çökerdi.
		# Desen isteğe bağlı bir süstür; yokluğu varyantı iptal etmemeli.
		var kit_yolu := "res://addons/umuty_engine/scripts/surface_kit.gd"
		var kit = load(kit_yolu) if ResourceLoader.exists(kit_yolu) else null
		if kit == null:
			push_warning("[varyant] surface_kit.gd yok — desen atlandı")
			return say
		for mi2 in _meshler(kok):
			if (mi2 as Node).is_in_group(KOLEKSIYON_ATLA):
				continue
			var mm: Material = (mi2 as MeshInstance3D).get_active_material(0)
			var s2: StandardMaterial3D = mm as StandardMaterial3D
			if s2 != null:
				kit.apply(s2, d, 2.0, 0.0)
	return say


## Bir varyantın GÖRÜNÜR renk kimliği: (ton, doygunluk).
##
## Yalnız ton döndürmek yetmez — doygunluk sıfıra yakınsa ton anlamsızdır ve
## ölçüm yalan söyler (bkz. `uygula()` içindeki doygunluk tabanı notu).
static func renk_kimligi(kok: Node3D) -> Vector2:
	for mi in _meshler(kok):
		if (mi as Node).is_in_group(KOLEKSIYON_ATLA):
			continue
		var m: Material = (mi as MeshInstance3D).get_active_material(0)
		var sm: StandardMaterial3D = m as StandardMaterial3D
		if sm != null:
			return Vector2(sm.albedo_color.h, sm.albedo_color.s)
	return Vector2(-1.0, 0.0)


## GÖRÜNÜR ton mesafesi: doygunluk düşükse mesafe de küçülür.
## İki gri arasındaki "ton farkı" ekranda yoktur; bu fonksiyon onu saymaz.
static func gorunur_mesafe(a: Vector2, b: Vector2) -> float:
	var en_dusuk: float = minf(a.y, b.y)
	if en_dusuk < 0.08:
		return 0.0            # ikisi de griye yakın: görünür fark yok
	return ton_mesafesi(a.x, b.x) * clampf(en_dusuk / DOYGUNLUK_TABANI, 0.0, 1.0)


## Bir varyantın TON kimliği — testler ve ayırt edilebilirlik ölçümü için.
## Modelin ilk malzemesinin tonunu döndürür (0–1).
static func ton_kimligi(kok: Node3D) -> float:
	for mi in _meshler(kok):
		if (mi as Node).is_in_group(KOLEKSIYON_ATLA):
			continue
		var m: Material = (mi as MeshInstance3D).get_active_material(0)
		var sm: StandardMaterial3D = m as StandardMaterial3D
		if sm != null:
			return sm.albedo_color.h
	return -1.0


## İki ton arasındaki DAİRESEL mesafe (0–0.5). Ton bir çember olduğu için
## düz çıkarma yanlış sonuç verir: 0.98 ile 0.02 arası 0.96 değil 0.04'tür.
static func ton_mesafesi(a: float, b: float) -> float:
	var d: float = absf(a - b)
	return minf(d, 1.0 - d)


static func _meshler(n: Node) -> Array:
	var o: Array = []
	if n is MeshInstance3D:
		o.append(n)
	for c in n.get_children():
		o.append_array(_meshler(c))
	return o

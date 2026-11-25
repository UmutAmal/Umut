extends SceneTree
## ENGEL GÖRSEL ÇEŞİTLİLİĞİ TESTİ.
##
## ŞİKÂYET: "engellerde görsel olarak çeşit yok". Ölçüm bunu doğruladı — projede
## 493 GLB modeli duruyordu ama `main.gd` içinde yalnız DÖRT model yolu geçiyordu
## (ikisi şablon). On sekiz engel türünün tamamı kod çizimi ilkellerden
## kuruluyordu, yani koşu boyunca göz hep aynı birkaç silueti görüyordu.
##
## BU TEST İKİ ŞEYİ BİRDEN KORUR:
##  1. Çeşitlilik gerçekten var mı (kaç tür kaç yüklenebilir varyanta sahip).
##  2. Çeşitlilik OYNANIŞI BOZMUYOR mu — bir engelin görünüşü değişebilir ama
##     ondan nasıl kaçılacağı ASLA değişmemeli. Görünüşe göre kaçış değişirse
##     bu çeşitlilik değil haksızlıktır ve oyuncu öğrenemez.

const SKINS := preload("res://scripts/systems/obstacle_skins.gd")

func _initialize() -> void:
	var hata := 0
	var kapsam: Dictionary = SKINS.coverage()
	var toplam := 0
	var varyantsiz: Array = []
	print("engel türü başına yüklenebilir model varyantı:")
	for k in kapsam.keys():
		var n: int = int(kapsam[k])
		toplam += n
		print("  %-10s %d" % [String(k), n])
		if n < 2:
			varyantsiz.append(String(k))
	print("toplam yüklenebilir varyant: %d · varyantı olan tür: %d"
		% [toplam, kapsam.size()])
	if not varyantsiz.is_empty():
		print("  ✗ şu türlerde 2'den az yüklenebilir varyant var: %s"
			% str(varyantsiz))
		hata += 1
	else:
		print("  ✓ her tanımlı türde en az 2 varyant yükleniyor")
	if toplam < 40:
		print("  ✗ toplam varyant sayısı düşük (sınır 40)")
		hata += 1

	# ── DAVRANIŞ GÖRÜNÜŞTEN BAĞIMSIZ MI ────────────────────────────────────
	# `DODGE_ANIM` tablosu tek kaynak: kaçış yönü ve animasyon burada tanımlı,
	# varyant seçiminden tamamen ayrı. Tabloda eksik tür kalmamalı, yoksa o tür
	# sessizce varsayılan "zıpla"ya düşer ve kayarak geçilmesi gereken bir engel
	# zıplanabilir görünür.
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var eksik: Array = []
	for k in SKINS.VARIANTS.keys():
		if src.find("\"%s\": [" % String(k)) < 0:
			eksik.append(String(k))
	if not eksik.is_empty():
		print("  ✗ DODGE_ANIM tablosunda eksik tür: %s" % str(eksik))
		hata += 1
	else:
		print("  ✓ varyantı olan her tür DODGE_ANIM tablosunda tanımlı")

	# ── KAYNAK OKUMAKTAN KOŞTURMAYA ────────────────────────────────────────
	# Bu iki kontrol eskiden `spawn_one` gövdesinin İLK 900 KARAKTERİNDE
	# "DODGE_ANIM" ve "SKINS.pick" dizgilerini arıyordu. Engel kataloğu
	# eklenince fonksiyon büyüdü, `SKINS.pick` 900. karakterin ötesine
	# kaydı ve test kırmızıya döndü — oysa oyunda değişen hiçbir şey
	# bozulmamıştı. Ölçtüğü şey davranış değil, satır sayısıydı.
	#
	# Deponun kendi dersi: kaynak kodu OKUYAN test, oyunu KOŞTURAN testin
	# yerine geçmez. Aynı iki iddia artık gerçekten koşturularak sınanıyor.
	# `begin_run()` ÇAĞRILMIYOR: koşu başlatmak oyuncuyu ve HUD'ı uyandırır ve
	# `_initialize()` içinde henüz bir kare geçmediği için yarım kurulmuş
	# düğümlere dokunur. Buradaki soru koşuyla ilgili değil — `spawn_one`
	# hangi modeli seçiyor. Testin ihtiyacı olmayan durumu kurması, ölçtüğü
	# şeyi bozmanın en sessiz yoludur.
	var m: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(m)

	# 1) Aynı türden çok kez doğur: FARKLI modeller çıkmalı.
	#    Çıkmıyorsa `spawn_one` görsel varyant seçmiyordur.
	# DÜĞÜM ADI SAYMAK BOŞ BİR ÖLÇÜTTÜR: Godot her düğüme tekil ad verir
	# (crate, crate2, crate3...), yani 120 doğuşta 120 "farklı" ad çıkar ve
	# seçici tek modele yığılsa bile test yeşil verir. Sayılması gereken
	# şey MODELİN KENDİSİ — yüklenen sahnenin dosya yolu.
	var modeller := {}
	for n in 120:
		var o: Dictionary = m.spawn_one("crate", 1, -400.0 - float(n) * 3.0)
		var nd: Node3D = o["node"]
		var yol := nd.scene_file_path
		if yol == "":
			# GLB bir sarmalayıcı düğümün altına oturtulmuş olabilir; ya da
			# kod çizimi ilkeldir. İkisini ayırmak için çocuklara bak.
			for ch in nd.get_children():
				if ch is Node3D and (ch as Node3D).scene_file_path != "":
					yol = (ch as Node3D).scene_file_path
					break
		modeller["kod" if yol == "" else yol] = true
	if modeller.size() < 3:
		print("  ✗ spawn_one görsel varyant seçmiyor (120 doğuşta %d farklı MODEL)"
			% modeller.size())
		hata += 1
	else:
		print("  ✓ spawn_one görsel varyant seçiyor (120 doğuşta %d farklı MODEL)"
			% modeller.size())

	# 2) Görünüş değişse de KAÇIŞ YÖNÜ değişmemeli. Bu, bu testin asıl
	#    koruduğu kural: aynı türün her varyantı aynı hamleyi istemeli.
	var kacislar := {}
	for k in kapsam.keys():
		var kk := String(k)
		var kume := {}
		for n2 in 24:
			var o2: Dictionary = m.spawn_one(kk, 1, -900.0 - float(n2) * 3.0)
			kume[String(o2["dodge"])] = true
		kacislar[kk] = kume.size()
	var kayan: Array = []
	for k in kacislar.keys():
		if int(kacislar[k]) != 1:
			kayan.append(String(k))
	if not kayan.is_empty():
		print("  ✗ görünüşe göre kaçış yönü DEĞİŞİYOR: %s" % str(kayan))
		hata += 1
	else:
		print("  ✓ varyant görünüşü değiştiriyor, kaçış yönünü değiştirmiyor")

	# ── SEÇİM GERÇEKTEN DAĞILIYOR MU ───────────────────────────────────────
	# Tek bir varyanta yığılan bir seçici, çeşitliliği kâğıt üstünde bırakır.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var gorulen := {}
	var kod := 0
	for i2 in 400:
		var s: Dictionary = SKINS.pick("crate", rng)
		if s.is_empty():
			kod += 1
		else:
			gorulen[String(s["path"])] = true
	print("400 doğuşta 'crate': %d farklı model + %d kod çizimi"
		% [gorulen.size(), kod])
	if gorulen.size() < 5:
		print("  ✗ seçim birkaç modele yığılıyor")
		hata += 1
	elif kod == 0:
		print("  ✗ kod çizimi varyant hiç çıkmıyor — yedek yol ölü kod olur")
		hata += 1
	else:
		print("  ✓ seçim dağılıyor ve kod çizimi yedek de dönüşümde")

	print("\nHATA: %d" % hata)
	quit(hata)

extends RefCounted
## ENGEL GÖRSEL VARYANTLARI — aynı engel, farklı görünüş.
##
## SORUN (ölçüldü): projede 493 GLB modeli duruyor ama `main.gd` içinde yalnız
## DÖRT model yolu geçiyordu (ikisi şablon). On sekiz engel türünün tamamı kod
## çizimi ilkellerden kuruluyordu, dolayısıyla koşu boyunca göz hep aynı birkaç
## silueti görüyordu. Kullanıcının "engellerde görsel olarak çeşit yok"
## şikâyetinin kaynağı buydu: çeşit YOK değildi, KULLANILMIYORDU.
##
## KURAL: varyant yalnız GÖRÜNÜŞÜ değiştirir. Kaçış yönü (zıpla/kay), şerit,
## çarpışma kaydı ve animasyon türü engelin KENDİSİNE bağlıdır ve varyanttan
## bağımsızdır. Oyuncu bir engeli gördüğünde ne yapacağını bilmeli; görünüş
## değişip davranış da değişirse bu bir çeşitlilik değil, haksızlık olur.
## Bu yüzden her varyantın oturtulacağı KUTU BOYU da engel türüyle sabittir —
## model ne olursa olsun aynı hacmi kaplar.
##
## TEMA SÜZGECİ: varlık kütüphanesinde mezar taşı, tabut, iskelet gibi korku
## temalı modeller de var. Bibo Dash şirin bir şehir koşusu; onlar bilerek
## DIŞARIDA bırakıldı. Çeşitlilik uğruna tema bozulmaz.

const DIR := "res://assets/models/obstacles/"

## kind -> [[model_adı, oturtma_kutusu], ...]
const VARIANTS := {
	"crate": [
		["box", Vector3(1.35, 1.15, 1.25)],
		["box-large", Vector3(1.5, 1.3, 1.4)],
		["box-open", Vector3(1.35, 1.15, 1.25)],
		["box-large-open", Vector3(1.5, 1.3, 1.4)],
		["chest", Vector3(1.4, 1.0, 1.1)],
		["resource-planks", Vector3(1.5, 0.9, 1.2)],
		["barrel", Vector3(1.1, 1.4, 1.1)],
		["barrel-open", Vector3(1.1, 1.4, 1.1)],
	],
	"hurdle": [
		["fence", Vector3(2.0, 1.0, 0.3)],
		["fenceStraight", Vector3(2.0, 1.0, 0.3)],
		["iron-fence", Vector3(2.0, 1.05, 0.3)],
		["iron-fence-bar", Vector3(2.0, 0.95, 0.3)],
		["rail", Vector3(2.0, 0.85, 0.4)],
	],
	"barrier": [
		["barrierRed", Vector3(1.9, 1.1, 0.5)],
		["barrierWhite", Vector3(1.9, 1.1, 0.5)],
		["barrierWall", Vector3(1.9, 1.2, 0.5)],
		["pylon", Vector3(0.9, 1.3, 0.9)],
		["metal-panel", Vector3(1.8, 1.3, 0.3)],
		["metal-panel-screws", Vector3(1.8, 1.3, 0.3)],
	],
	"pothole": [
		["floor-hole", Vector3(1.8, 0.12, 1.8)],
		["roadBump", Vector3(1.9, 0.25, 1.2)],
	],
	"sawhorse": [
		["workbench", Vector3(1.7, 1.05, 0.9)],
		["workbench-anvil", Vector3(1.6, 1.1, 0.9)],
		["workbench-grind", Vector3(1.6, 1.1, 0.9)],
		["resource-wood", Vector3(1.5, 0.9, 1.0)],
	],
	"hydrant": [
		["bucket", Vector3(0.75, 0.9, 0.75)],
		["urn-round", Vector3(0.8, 1.1, 0.8)],
		["urn-square", Vector3(0.8, 1.1, 0.8)],
		["fire-basket", Vector3(0.85, 1.2, 0.85)],
		["pillar-small", Vector3(0.7, 1.3, 0.7)],
	],
	"cart": [
		["barrel", Vector3(1.1, 1.35, 1.1)],
		["bucket", Vector3(0.9, 1.0, 0.9)],
		["box-open", Vector3(1.25, 1.1, 1.2)],
	],
	"slider": [
		["box", Vector3(1.3, 1.1, 1.2)],
		["box-open", Vector3(1.3, 1.1, 1.2)],
		["hay-bale", Vector3(1.4, 1.1, 1.2)],
	],
	"birds": [
		["overhead", Vector3(2.4, 0.6, 1.0)],
		["overheadLights", Vector3(2.4, 0.6, 1.0)],
		["overheadRound", Vector3(2.4, 0.7, 1.0)],
		["overheadRoundColored", Vector3(2.4, 0.7, 1.0)],
	],
	"sign": [
		["signpost", Vector3(1.6, 2.2, 0.3)],
		["signpost-single", Vector3(1.3, 2.2, 0.3)],
		["billboardLow", Vector3(2.2, 2.0, 0.3)],
		["billboardLower", Vector3(2.2, 1.8, 0.3)],
	],
	"pipe": [
		["railDouble", Vector3(2.2, 0.5, 0.6)],
		["metal-panel-narrow", Vector3(2.2, 0.5, 0.4)],
		["rail", Vector3(2.2, 0.5, 0.5)],
	],
	"manhole": [
		["floor-hole", Vector3(1.6, 0.1, 1.6)],
		["floor-old", Vector3(1.7, 0.1, 1.7)],
	],
	"stand": [
		["tent", Vector3(3.2, 2.2, 2.0)],
		["tentClosed", Vector3(3.2, 2.2, 2.0)],
		["grandStand", Vector3(3.4, 2.2, 2.0)],
		["campfire-stand", Vector3(2.8, 1.8, 1.8)],
	],
	"ball": [
		["pumpkin", Vector3(1.0, 1.0, 1.0)],
		["pumpkin-tall", Vector3(0.95, 1.15, 0.95)],
		["rock-a", Vector3(1.05, 0.95, 1.05)],
		["rock-b", Vector3(1.05, 0.95, 1.05)],
	],
	"bike": [
		["hay-bale", Vector3(1.3, 1.1, 1.2)],
		["hay-bale-bundled", Vector3(1.3, 1.1, 1.2)],
		["rocks", Vector3(1.2, 1.0, 1.2)],
	],
	"laundry": [
		["flagCheckers", Vector3(2.4, 1.4, 0.2)],
		["flagGreen", Vector3(2.2, 1.4, 0.2)],
		["flagRed", Vector3(2.2, 1.4, 0.2)],
		["tent-canvas", Vector3(2.4, 1.3, 0.4)],
	],
	"sweeper": [
		["radarEquipment", Vector3(1.3, 1.2, 1.3)],
		["structure-metal", Vector3(1.4, 1.3, 1.3)],
	],
}

## Bu kind için bir model varyantı seç. Boş sözlük dönerse kod çizimi kullanılır.
##
## KOD ÇİZİMİ TAMAMEN TERK EDİLMEZ: `kod_payi` oranında eski ilkel de çıkar.
## İkisinin karışımı, tek bir kaynağa bağlı kalmaktan daha çeşitli görünür ve
## bir modelin yüklenememesi hâlinde oyun eksiksiz kalır.
static func pick(kind: String, rng: RandomNumberGenerator, kod_payi := 0.18) -> Dictionary:
	if not VARIANTS.has(kind):
		return {}
	if rng.randf() < kod_payi:
		return {}
	var list: Array = VARIANTS[kind]
	# YALNIZ GERÇEKTEN VAR OLAN DOSYALAR. Olmayan bir yola referans vermek
	# sessizce boş düğüm üretir ve engel GÖRÜNMEZ hâle gelir — koşu oyununda
	# görünmez engel en ağır kusurdur.
	for deneme in 4:
		var v: Array = list[rng.randi() % list.size()]
		var yol: String = DIR + String(v[0]) + ".glb"
		if ResourceLoader.exists(yol):
			return {"path": yol, "size": v[1] as Vector3}
	return {}

## Kaç engel türünün gerçekten yüklenebilir varyantı var — test bunu ölçer.
static func coverage() -> Dictionary:
	var out := {}
	for kind in VARIANTS.keys():
		var n := 0
		for v in VARIANTS[kind]:
			if ResourceLoader.exists(DIR + String(v[0]) + ".glb"):
				n += 1
		out[kind] = n
	return out

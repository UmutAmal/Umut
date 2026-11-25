extends RefCounted
## DÜŞME TÜRÜ SEÇİCİ — saf fonksiyon.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN AYRI DOSYA VE NEDEN SAF
## ═══════════════════════════════════════════════════════════════════════════
##
## `player_tumble.gd` bir `CharacterBody3D`; test onu ağaçsız kuramaz.
## `bravado_test.gd` bu yüzden sahneyi tam yükleyip 12 kare beklemek zorunda.
## Statik saf fonksiyon milisaniyede binlerce kez çağrılabilir — 8 türün
## hepsinin ERİŞİLEBİLİR olduğunu bağlam uzayını tarayarak kanıtlamak ancak
## böyle mümkün.
##
## ═══════════════════════════════════════════════════════════════════════════
## RASTGELELİK YASAK — üç sebeple
## ═══════════════════════════════════════════════════════════════════════════
##
## 1. Görsel regresyon temelleri (`docs/qa/baselines/bibo-tumble__main.png`)
##    kararsız olur.
## 2. `course_bot` yeniden üretilebilirliğini kaybeder.
## 3. Plan §5.2 madde 7 "her parkur bir şaka kurulumu" diyor — şaka YAZILIR,
##    zar atılmaz.
##
## ═══════════════════════════════════════════════════════════════════════════
## TETİKLEYİCİ KALKIŞTA OKUNUR, ÖLÜM ANINDA DEĞİL — ÖLÇÜLDÜ
## ═══════════════════════════════════════════════════════════════════════════
##
## Ölüm çizgisinde bütün düşüşler birbirine benziyor (dikey/yatay hız oranı
## 2,97-3,77). Yani `_dead = true` olduğu karede hız vektörüne bakarak tür
## seçmek imkânsız. Bu yüzden `player_tumble` ayrılma karesinde bir
## KALKIŞ FOTOĞRAFI dondurur ve seçim onun üstünden yapılır.


## Bağlamdan tür seçer. En yüksek öncelikli EŞLEŞEN tür kazanır.
## Hiçbiri tutmazsa yakalayıcı (`kosul` boş olan) döner.
static func tur_sec(baglam: Dictionary, tanimlar: Array) -> String:
	var en_iyi := ""
	var en_oncelik := -1
	for t in tanimlar:
		if not (t is Dictionary):
			continue
		var o := int((t as Dictionary).get("oncelik", 0))
		if o <= en_oncelik:
			continue
		if _eslesir(baglam, (t as Dictionary).get("kosul", {})):
			en_iyi = String((t as Dictionary).get("id", ""))
			en_oncelik = o
	# YEDEK YOL: tanım dosyası boş ya da bozuksa bugünkü davranışa düşülür.
	# İçerik hatası oyunu düşüşsüz bırakmamalı.
	return en_iyi if en_iyi != "" else "kafa_ustu"


static func _eslesir(b: Dictionary, k: Dictionary) -> bool:
	for alan in k.keys():
		var bekl = k[alan]
		match String(alan):
			"zemin":
				if not (String(b.get("zemin", "duz")) in (bekl as Array)):
					return false
			"kalkis_vy_min":
				if float(b.get("kalkis_vy", 0.0)) < float(bekl):
					return false
			"hava_sure_min":
				if float(b.get("hava_sure", 0.0)) < float(bekl):
					return false
			_:
				# bool alanlar: zipladi · sersem · takla
				if bool(b.get(String(alan), false)) != bool(bekl):
					return false
	return true

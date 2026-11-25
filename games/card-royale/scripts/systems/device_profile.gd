class_name DeviceProfile
extends RefCounted

## ⚠ BU İKİ 2B OYUNDA KULLANILMIYOR — VE KULLANILMAMALI (not: 2026-10-23).
##
## Sınıf 3B oyunlar için yazıldı: orada `OS.has_feature("mobile")` RENDER
## KALİTESİNİ dallandırıyor (gölge, sis, far-plane, dekor yoğunluğu) ve QA
## sondası masaüstü dalını ölçüp sevk edilmeyen bir kurulumu "riskli" ilan
## ediyordu. `QA_MOBILE` o dalı zorlamak için var.
##
## Bu oyun 2B; tek `has_feature("mobile")` kullanımı HAPTİK (titreşim) kapısı.
## Haptiği `QA_MOBILE` ile devralmak yanlış olurdu: sonda masaüstünde
## `Input.vibrate_handheld` çağırırdı. Yani buradaki "çağıranı yok" durumu bir
## kusur değil, DOĞRU davranış — şablonla birlikte kopyalanmış bir dosya.
##

# ── QA KANCALARI YALNIZ HATA AYIKLAMA DERLEMESİNDE OKUNUR ───────────────────
#
# Bu dosyadaki `OS.get_environment(...)` çağrıları geliştirme/ölçüm kancasıdır.
# Denetimde bulundu: yayın koduna gömülü duruyorlardı ve bazıları oynanışı
# doğrudan değiştiriyordu — `TUMBLE_COURSE` kayda `course_unlocked` yazıp TÜM
# bölümleri kalıcı açıyor, `NH_QA_AIM` nişanı devralıp otomatik ateş ediyor,
# `DASH_DIST` mesafeyi ileri sarıyor.
#
# GERÇEKÇİ CİDDİYET: normal bir Android/iOS cihazında kullanıcı uygulamaya
# ortam değişkeni geçiremez (kök ya da adb gerekir), yani telefonda pratik bir
# istismar değildi. Ama masaüstü dışa aktarımında tek satırlık bir kabuk
# komutuyla çalışır ve her hâlükârda hata ayıklama kancasının yayın
# derlemesinde durmasının bir gerekçesi yok.
#
# `OS.is_debug_build()` editörden/kaynaktan koşarken true döner, dışa
# aktarılmış YAYIN derlemesinde false. Böylece QA araçları (tools/qa/*)
# çalışmaya devam eder, oyuncunun eline geçen sürümde kanca ölüdür.
#
# ⚠ AMA YALNIZ MASAÜSTÜNDE. Ölçüldü (2026-11-08, emülatöre sonda konarak):
# Android'de uygulamaya ortam değişkeni GEÇİRİLEMİYOR ve `am start --esa
# command_line_args` ekstrası da ulaşmıyor (üç anahtar denendi). Yani
# buradaki kancalar CİHAZDA HİÇ ÇALIŞMAZ — masaüstü Godot koşumlarında
# çalışır. Cihazda bayrak gerekiyorsa yol `user://.qa_bayrak` dosyasıdır;
# örneği `night-hunt/scripts/main.gd:_qa_kanca()`.
## Cihaz profili — "mobil mi?" sorusunun TEK kaynağı.
##
## NEDEN VAR: oyunlar `OS.has_feature("mobile")` ile render kalitesini dallandırıyor
## (gölge açık/kapalı, gölge mesafesi, sis yoğunluğu, kamera far-plane, dekor yoğunluğu).
## Bu bayrak masaüstünde HER ZAMAN false olduğu için QA sondası TELEFONA GİTMEYEN, daha
## ağır bir yapılandırmayı ölçüyordu.
##
## ÖLÇÜLDÜ (bibo-bash, oynanış): masaüstü yapılandırması 12.46 ms / 2936 çizim çağrısı;
## gölgeler kapalı (yani MOBİL yapılandırma) 6.73 ms / 394 çizim. Fark 5.7 ms — kare
## bütçesinin %46'sı. Yani perf raporu, sevk edilmeyen bir kurulumu "riskli" ilan ediyordu.
##
## `QA_MOBILE` ortam değişkeni sondanın mobil dalı zorlamasını sağlar; oyunun kendi
## davranışı değişmez (değişken yalnız QA koşularında tanımlıdır).
static func is_mobile() -> bool:
	return OS.has_feature("mobile") or (OS.get_environment("QA_MOBILE") if OS.is_debug_build() else "") != ""

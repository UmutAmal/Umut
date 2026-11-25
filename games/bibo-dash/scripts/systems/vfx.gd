extends RefCounted
class_name Vfx
## ESKİ ARAYÜZ — artık `FxLibrary`ye yönlendiriyor.
##
## NEDEN BÖYLE: bu dosya dört genel şekil ("dust"/"spark"/"star"/"break")
## üretiyordu ve depoda 34 yerden çağrılıyordu. Yani cam kırılması, jeton
## toplama, iniş tozu ve patlama EKRANDA AYNI görünüyordu.
##
## Otuz dört çağrıyı tek tek değiştirmek yerine bu geçit `FxLibrary`nin
## tasarlanmış olaylarına eşliyor. Tek değişiklikle tüm çağrı noktaları
## yükseliyor; ardından kritik olanlar (patlama, kritik vuruş, hız) kendi
## olaylarına AYRICA bağlanıyor.
##
## Yeni kod doğrudan `FxLibrary.oynat()` çağırmalı — bu geçit yalnız geriye
## dönük uyumluluk içindir ve niyeti (hangi olay) taşımaz.
const FX := preload("res://addons/umuty_engine/scripts/fx_library.gd")

## Eski şekil adı → tasarlanmış olay.
##
## Eşleme "en yakın niyet" ile yapıldı:
##   dust  → iniş tozu (yassı, yerde yayılan)
##   spark → darbe (yönlü koni, sıcaktan soğuğa)
##   star  → ödül (yukarı süzülen, halkalı)
##   break → taş (toz bulutu + iri bloklar)
const ESLEME := {
	"dust": "inis", "spark": "darbe", "star": "odul", "break": "tas",
}

static func burst(parent: Node, pos: Vector3, color: Color, kind := "dust") -> void:
	FX.oynat(parent, pos, String(ESLEME.get(kind, "darbe")), color)

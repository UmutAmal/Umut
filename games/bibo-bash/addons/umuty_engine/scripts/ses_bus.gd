class_name SesBus
extends RefCounted
## SES YOLU → BUS EŞLEMESİ — bir sesin hangi karışım kanalına gideceği.
##
## NEDEN GEREKLİ: `default_bus_layout.tres` altı bus tanımlıyor (Music ·
## Ambiyans · Jingle · UI · Vox · SFX) ve her birinin trim'i `tools/qa/bus.py`
## ile DOSYA SEVİYESİNDE ölçülmüş LUFS'tan türetildi. Ama oyunlardaki
## oynatıcıların tamamı "Music" ya da "SFX"e gidiyordu; yani dört bus BOŞTU ve
## hesaplanan trim'ler FİİLEN UYGULANMIYORDU — kategori başına ölçülen LUFS
## dengelemesinin tamamı boşa gidiyordu.
##
## ⚠ DÜZELTME (2026-10-23): bu künyenin ilk hâli "arayüz tıklaması müziği
## kısıyordu, jingle hiç kısmıyordu" diyordu. BU YANLIŞTI ve ölçülmemişti.
## Değişiklikten önce jingle'lar da SFX havuzundaydı, yani onlar da kısıyordu.
## Kısma davranışı bu değişiklikle muhtemelen AYNI kaldı: dört kategori
## bus'ı SFX'e GÖNDERİYOR, dolayısıyla sesleri SFX'in sinyalinin parçası ve
## yan-zincir hâlâ "SFX" adını taşıyor. "Muhtemelen" diyorum çünkü Godot'ta
## sıkıştırıcının algılayıcısının alt bus'lardan gelen karışımı görüp görmediği
## bus işleme sırasına bağlı ve BUNU ÖLÇMEDİM. Bu adımın kazancı kısma değil,
## kategori başına trim ile ses ayarının dört kategoriye birden ulaşmasıdır.
##
## ⚠ BU EŞLEME `tools/qa/bus.py::bus_of` İLE BİREBİR AYNI OLMALI. Trim'ler o
## sınıflandırmaya göre hesaplandı; burada farklı sınıflandırırsak bir sesin
## ölçülen seviyesi ile bulunduğu bus'ın kazancı birbirini tutmaz.
##
## Havuzlar paylaşımlı olduğu için bus ÇALMA ANINDA atanır, kurulumda değil:
## aynı oynatıcı bir karede tıklama, sonrakinde jingle çalabilir.

const EŞLEME := [
	["Music",    ["music", "muzik"]],
	["Ambiyans", ["ambien", "amb"]],
	["Jingle",   ["jingle"]],
	["UI",       ["ui"]],
	["Vox",      ["vox", "voice", "konusma"]],
]

## AÇIK GEÇERSİZ KILMA — ad kuralının göremediği dosyalar.
## `bus.py::ACIK` ile birebir aynı olmalı; oradaki gerekçe de orada yazılı.
const ACIK := {
	"gece_ortam.ogg": "Ambiyans",
}

## Yol boşsa ya da hiçbir anahtara uymuyorsa "SFX" döner (bus.py ile aynı).
static func bus(yol: String) -> String:
	if yol.is_empty():
		return "SFX"
	var s := yol.to_lower()
	var n := s.get_file()
	if ACIK.has(n):
		return ACIK[n]
	for e in EŞLEME:
		for a in e[1]:
			if s.contains("/" + a) or n.begins_with(a + "_"):
				return e[0]
	return "SFX"

## Oynatıcıyı akışının yoluna göre yönlendirir. `play()` çağrısından HEMEN ÖNCE
## çağrılır.
##
## ⚠ TİPSİZ PARAMETRE KASITLI. `AudioStreamPlayer2D` ve `3D`, `AudioStreamPlayer`
## TÜREVİ DEĞİL (Node2D/Node3D'den türerler, ortak bir ses üst sınıfı yok).
## İmza `AudioStreamPlayer` olarak yazılınca night-hunt'ın 14 yuvalı 2D havuzu
## bu yoldan geçemiyordu ve kurulumdaki sabit "SFX"e çivili kalıyordu. Üçü de
## `bus` ve `stream` alanlarını taşır, bu yüzden ördek tiplemesi doğru araç.
##
## Akış yoksa ya da akışın yolu BOŞSA dokunmaz. İkincisi önemli: bellekte
## üretilmiş bir akışın (`AudioStreamGenerator`, `AudioStreamWAV.new()`)
## `resource_path`'i boştur ve `bus("")` "SFX" döner — elle verilmiş doğru
## atamayı (ör. `_vox.bus = "Vox"`) sessizce silerdi.
static func yonlendir(p) -> void:
	if p == null:
		return
	var ak = p.stream
	if ak == null or String(ak.resource_path).is_empty():
		return
	p.bus = bus(ak.resource_path)

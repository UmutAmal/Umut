extends SceneTree
## SESSİZCE DÜŞEN GRUP ÇAĞRISI DENETİMİ.
##
## `get_tree().call_group("x", "y", ...)` hedef grup BOŞSA ya da yöntem YOKSA
## hiçbir şey yapmaz — hata da vermez. Aurora'da tam bu vardı: iki oyuncu
## mesajı (`ZİNCİR … yeni hedef`, `SERT MOD: geri alma yok`) hiç görünmüyordu,
## çünkü ne "hud" grubuna eklenen bir düğüm ne de `Hud.hint()` vardı. SERT
## MOD'da geri al'a basan oyuncu HİÇBİR tepki almıyordu.
##
## Bu test kaynaktaki her `call_group` çağrısını bulur ve iki şeyi doğrular:
##   1) o gruba eklenen bir düğüm VAR MI (`add_to_group("...")`)
##   2) çağrılan YÖNTEM sahnede gerçekten TANIMLI MI
## Exit 0 = PASS.
var _f := 0
var _m: Node

func _initialize() -> void:
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	var cagrilar := _cagrilari_topla("res://scripts")
	if cagrilar.is_empty():
		print("[grup] hiç call_group çağrısı yok")
		quit(0)
		return true
	var hata := 0
	for c in cagrilar:
		var grup: String = String(c[0])
		var yontem: String = String(c[1])
		var uyeler := get_nodes_in_group(grup)
		if uyeler.is_empty():
			print("[grup] '%s' grubu BOŞ — call_group(\"%s\", \"%s\") sessizce düşüyor" % [
				grup, grup, yontem])
			hata += 1
			continue
		var bulan := 0
		for u in uyeler:
			if (u as Object).has_method(yontem):
				bulan += 1
		if bulan == 0:
			print("[grup] '%s' grubundaki %d düğümün hiçbirinde '%s()' YOK" % [
				grup, uyeler.size(), yontem])
			hata += 1
	if hata > 0:
		print("[grup] %d sessiz çağrı" % hata)
		quit(1)
		return true
	print("[grup] %d call_group çağrısının hepsi gerçek bir alıcıya ulaşıyor" % cagrilar.size())
	quit(0)
	return true

## YORUMLAR SOYULUR — AKSİ HÂLDE TARAYICI YANLIŞ ALARM VERİR.
##
## ÖLÇÜLDÜ (2026-10-01): bibo-bash'e `qa_dismiss()` eklerken, o çağrının eski
## sürümünü ANLATAN yorum satırında `call_group("afis", "queue_free")` metni
## geçiyordu. Kod artık öyle bir çağrı yapmıyordu ama tarayıcı yorumu okuyup
## "'afis' grubu BOŞ" diye testi düşürdü.
##
## Aynı kusur bugün ikinci kez çıktı: `tools/qa/olu_deger.py` de yorumları
## taradığı için, kusuru BELGELEYEN yorum yüzünden kusuru kaçırıyordu. Kaynak
## üzerinde desen arayan her araç yorumları soymak zorundadır — yoksa kodun
## kendisini değil, kod hakkında YAZILANI ölçer.
##
## `#` yalnız satır başında ya da boşluktan sonra geliyorsa yorumdur;
## `Color("#FFC857")` tırnaktan sonra geldiği için korunur.
func _yorumsuz(metin: String) -> String:
	var re := RegEx.new()
	re.compile("(^|\\s)#.*")
	var out: PackedStringArray = []
	for satir in metin.split("\n"):
		out.append(re.sub(satir, "", true))
	return "\n".join(out)


## Kaynaktaki `call_group("grup", "yontem"` çiftleri.
func _cagrilari_topla(kok: String) -> Array:
	var cikti: Array = []
	var re := RegEx.new()
	re.compile('call_group\\(\\s*"([^"]+)"\\s*,\\s*"([^"]+)"')
	for yol in _gd(kok):
		var metin := _yorumsuz(FileAccess.get_file_as_string(yol))
		for m in re.search_all(metin):
			var cift := [m.get_string(1), m.get_string(2)]
			if not cikti.has(cift):
				cikti.append(cift)
	return cikti

func _gd(kok: String) -> Array:
	var cikti: Array = []
	var d := DirAccess.open(kok)
	if d == null:
		return cikti
	d.list_dir_begin()
	var ad := d.get_next()
	while ad != "":
		var tam := kok + "/" + ad
		if d.current_is_dir():
			cikti.append_array(_gd(tam))
		elif ad.ends_with(".gd"):
			cikti.append(tam)
		ad = d.get_next()
	d.list_dir_end()
	return cikti

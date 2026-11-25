extends SceneTree
var _f := 0
var _m: Node
func _say(n: Node, d: Dictionary, kok: String, gorunur: bool) -> void:
	var g: bool = gorunur and (not (n is Node3D) or (n as Node3D).visible)
	if g and (n is MeshInstance3D or n is MultiMeshInstance3D):
		d[kok] = int(d.get(kok, 0)) + 1
	for c in n.get_children():
		_say(c, d, kok, g)
func _initialize() -> void:
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 10:
		return false
	var d: Dictionary = {}
	for c in _m.get_children():
		_say(c, d, String((c as Node).name), true)
	var liste: Array = []
	var toplam := 0
	for k in d.keys():
		liste.append([int(d[k]), String(k)]); toplam += int(d[k])
	liste.sort_custom(func(a, b): return a[0] > b[0])
	print("── GÖRÜNÜR ağ sayısı: %d ──" % toplam)
	var kalan := 0
	for e in liste:
		if int(e[0]) >= 4:
			print("  %6d  %s" % [int(e[0]), String(e[1])])
		else:
			kalan += int(e[0])
	print("  %6d  (4'ten az olanların toplamı, %d düğüm)" % [kalan, liste.size()])
	quit(0)
	return true

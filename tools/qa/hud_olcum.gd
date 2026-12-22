extends SceneTree
## Umuty — HUD kaplama olcumu (tek oyun, tek sahne).
##
## NEDEN VAR
## ---------
## `kontrast.py` renkleri olcuyor ama HUD'in ekrani ne kadar kapladigini olcmuyor.
## Rakip olcumunde Sudoku.com tahtasi %43.8, 1010! %33.1 cikti; bizim oyunlarda
## bu sayi hic bilinmiyordu. Bu script Control dugumlerinin global dikdortgenini
## toplayip ekran alanina oranini verir.
##
## KULLANIM
## --------
##   godot --headless --path games/<oyun> -s res://tests/_hud_olcum.gd -- --cikti /tmp/hud.json
##
## CIKTI
## -----
## JSON: ekran, toplam kaplama, ust/alt bant paylari, birincil eylem konumu,
##       kucuk dokunma hedefleri, dugum sayisi.

const BANT_UST := 0.25
const BANT_ALT := 0.25
const MIN_DOKUNMA := 44.0
const CIZEN_SINIFLAR := [
        "Label", "RichTextLabel", "Button", "TextureButton", "TextureRect", "Panel",
        "ColorRect", "ProgressBar", "NinePatchRect", "TouchScreenButton", "VideoStreamPlayer",
]

var _cikti_yolu := ""
var _kare := 0
var _sahne: Node = null


func _initialize() -> void:
        for arg in OS.get_cmdline_user_args():
                if arg.begins_with("--cikti="):
                        _cikti_yolu = arg.substr(8)
        if _cikti_yolu == "":
                _cikti_yolu = "user://hud_olcum.json"
        var sahne_yolu := _sahne_bul()
        if sahne_yolu == "":
                _yaz({"hata": "sahne bulunamadi"})
                quit(1)
                return
        var paket := load(sahne_yolu)
        if paket == null:
                _yaz({"hata": "sahne yuklenemedi: %s" % sahne_yolu})
                quit(1)
                return
        _sahne = paket.instantiate()
        root.add_child(_sahne)


func _sahne_bul() -> String:
        # QA_EKRAN ortam değişkeni: oyun geçiş ekranıyla başlıyorsa (salon, menü)
        # asıl HUD'un bulunduğu sahne bu değişkenle belirtilir.
        # Kullanım: QA_EKRAN=res://scenes/oyun.tscn godot --headless ...
        var qa := OS.get_environment("QA_EKRAN")
        if qa != "" and ResourceLoader.exists(qa):
                return qa
        var ana := str(ProjectSettings.get_setting("application/run/main_scene", ""))
        if ana != "" and ResourceLoader.exists(ana):
                return ana
        for yol in ["res://scenes/main.tscn", "res://scenes/Main.tscn", "res://main.tscn", "res://Main.tscn"]:
                if ResourceLoader.exists(yol):
                        return yol
        for alt in ["res://scenes", "res://scenes/main", "res://scenes/Main"]:
                var d := DirAccess.open(alt)
                if d == null:
                        continue
                for f in d.get_files():
                        if f.ends_with(".tscn") and f.to_lower().begins_with("main"):
                                return alt + "/" + f
        return ""


func _process(_delta: float) -> bool:
        _kare += 1
        # ⚠ 8 → 30 kare: night-hunt gibi ağır kurulum yapan sahneler 8 karede
        # HUD'u kuramıyordu (dünya + ışık + dokunmatik katman sırayla ekleniyor).
        # payanda da salon→oyun geçişinde ertelenmiş çağrılar kullanıyor.
        # 30 kare ≈ 0.5 sn (60 fps) — başsız modda ihmal edilir süre.
        if _kare < 30:
                return false
        _yaz(_olc())
        if _sahne != null:
                _sahne.queue_free()
        quit(0)
        return true


func _olc() -> Dictionary:
        var ekran := Vector2(
                float(ProjectSettings.get_setting("display/window/size/viewport_width", 1080)),
                float(ProjectSettings.get_setting("display/window/size/viewport_height", 1920)))
        if ekran.x <= 0.0 or ekran.y <= 0.0:
                ekran = Vector2(root.get_visible_rect().size)
        var alan := ekran.x * ekran.y
        var dugumler: Array = []
        _toplama(_sahne, dugumler, 0)

        var toplam := 0.0
        var ust := 0.0
        var alt := 0.0
        var kucuk: Array = []
        var birincil: Array = []
        var cizen: Array = []
        for d in dugumler:
                var r: Rect2 = d["rect"]
                var a: float = r.size.x * r.size.y
                if a <= 0.0:
                        continue
                if d["ust_seviye"] and d["sinif"] in CIZEN_SINIFLAR:
                        cizen.append(r)
                        toplam += a
                if (r.size.x < MIN_DOKUNMA or r.size.y < MIN_DOKUNMA) and d["sinif"] in ["Button", "TouchScreenButton", "TextureButton"]:
                        kucuk.append({"ad": d["ad"], "yol": d["yol"], "w": round(r.size.x), "h": round(r.size.y)})
                if d["sinif"] in ["Button", "TouchScreenButton", "TextureButton"] and a >= alan * 0.01:
                        birincil.append({"ad": d["ad"], "yol": d["yol"], "merkez": [round(r.position.x + r.size.x * 0.5), round(r.position.y + r.size.y * 0.5)], "w": round(r.size.x), "h": round(r.size.y)})

        var ust_bant := Rect2(0.0, 0.0, ekran.x, ekran.y * BANT_UST)
        var alt_bant := Rect2(0.0, ekran.y * (1.0 - BANT_ALT), ekran.x, ekran.y * BANT_ALT)
        var arka_plan: Array = []
        var hud: Array = []
        for r in cizen:
                var rr := r as Rect2
                if rr.size.x * rr.size.y >= alan * 0.95:
                        arka_plan.append(rr)
                else:
                        hud.append(rr)
        toplam = _union_alani(hud, Rect2(Vector2.ZERO, ekran))
        var dahil := _union_alani(cizen, Rect2(Vector2.ZERO, ekran))
        ust = _union_alani(hud, ust_bant)
        alt = _union_alani(hud, alt_bant)

        var alt_serit_bas := ekran.y * 0.6
        var birincil_alt40 := 0
        for b in birincil:
                if float(b["merkez"][1]) >= alt_serit_bas:
                        birincil_alt40 += 1

        return {
                "ekran": [round(ekran.x), round(ekran.y)],
                "dugum_sayisi": dugumler.size(),
                "kaplama_yuzde": _y2(toplam / alan * 100.0),
                "kaplama_dahil_yuzde": _y2(dahil / alan * 100.0),
                "ust_bant_yuzde": _y2(ust / alan * 100.0),
                "alt_bant_yuzde": _y2(alt / alan * 100.0),
                "arka_plan_sayisi": arka_plan.size(),
                "hud_dugum_sayisi": hud.size(),
                "birincil_dugum_sayisi": birincil.size(),
                "birincil_alt40_sayisi": birincil_alt40,
                "kucuk_dokunma_sayisi": kucuk.size(),
                "kucuk_dokunma": kucuk.slice(0, 12),
                "birincil": birincil.slice(0, 12),
        }


func _toplama(d: Node, liste: Array, derinlik: int, ust_seviye: bool = true) -> void:
        if d == null or derinlik > 12:
                return
        if d is CanvasItem:
                var ci := d as CanvasItem
                if not ci.visible:
                        return
        if d is Control:
                var c := d as Control
                var r := c.get_global_rect()
                if r.size.x > 0.0 and r.size.y > 0.0:
                        liste.append({
                                "ad": c.name,
                                "yol": str(c.get_path()),
                                "sinif": c.get_class(),
                                "rect": r,
                                "ust_seviye": ust_seviye,
                        })
        for cocuk in d.get_children():
                var alt_ust := ust_seviye
                if d is Control:
                        var cd := d as Control
                        var cr := cd.get_global_rect()
                        var tam_ekran := cr.size.x * cr.size.y >= 0.95 * float(ProjectSettings.get_setting("display/window/size/viewport_width", 1080)) * float(ProjectSettings.get_setting("display/window/size/viewport_height", 1920))
                        alt_ust = tam_ekran
                _toplama(cocuk, liste, derinlik + 1, alt_ust)


func _union_alani(dikdortgenler: Array, bant: Rect2) -> float:
        if bant.size.x <= 0.0 or bant.size.y <= 0.0:
                return 0.0
        var nx := 80
        var ny := 40
        var hucre_x := bant.size.x / float(nx)
        var hucre_y := bant.size.y / float(ny)
        var dolu := 0
        for iy in ny:
                for ix in nx:
                        var nokta := Vector2(bant.position.x + (float(ix) + 0.5) * hucre_x,
                                bant.position.y + (float(iy) + 0.5) * hucre_y)
                        for r in dikdortgenler:
                                if (r as Rect2).has_point(nokta):
                                        dolu += 1
                                        break
        return float(dolu) * hucre_x * hucre_y


func _y2(x: float) -> float:
        return round(x * 100.0) / 100.0


func _yaz(veri: Dictionary) -> void:
        veri["sahne"] = _sahne.scene_file_path if _sahne != null else ""
        var f := FileAccess.open(_cikti_yolu, FileAccess.WRITE)
        if f == null:
                push_error("hud_olcum: yazilamadi %s" % _cikti_yolu)
                return
        f.store_string(JSON.stringify(veri, "  "))
        f.close()

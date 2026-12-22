extends RefCounted
class_name WorldComposer
## YÜZEY KİTİ — yordamsal normal harita + pürüzlülük değişimi.
## Sokak, kaldırım ve bina yüzeyleri tek renk düz dikdörtgenlerdi; ışık üstlerinden
## kayarken hiçbir şey olmuyordu. Asfaltın granit dokusu, kaldırımın pürüzü ve
## binanın sıva dokusu yüzeyleri "boyalı" olmaktan çıkarır.
const SURFACE := preload("res://addons/umuty_engine/scripts/surface_kit.gd")
## Builds BLIP CITY (480x480m) with professional casual-town ground language:
## saturated grass base, dark asphalt roads with dashed centerlines + sidewalks,
## warm paver district patches (axis-aligned), grid-snapped districts with real
## building mass behind every storefront. Perf: frozen breakables, LOD'd NPCs.

const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")
const SIZE := 480.0

static var _theme_spawn: Dictionary = {}
static var _dash_mat: StandardMaterial3D

const BUILDINGS := [ # suburban homes — residential blocks
        "res://assets/models/buildings/building-type-a.glb",
        "res://assets/models/buildings/building-type-f.glb",
        "res://assets/models/buildings/building-type-k.glb",
        "res://assets/models/buildings/building-type-l.glb",
        "res://assets/models/buildings/building-type-m.glb",
        "res://assets/models/buildings/building-type-o.glb",
]
const COMMERCIAL := [ # shopfront/office buildings — district mass + downtown
        "res://assets/models/commercial/building-a.glb",
        "res://assets/models/commercial/building-c.glb",
        "res://assets/models/commercial/building-e.glb",
        "res://assets/models/commercial/building-g.glb",
        "res://assets/models/commercial/building-i.glb",
        "res://assets/models/commercial/building-k.glb",
        "res://assets/models/commercial/building-m.glb",
        "res://assets/models/commercial/building-n.glb",
]
const SKYSCRAPERS := [
        "res://assets/models/commercial/building-skyscraper-a.glb",
        "res://assets/models/commercial/building-skyscraper-c.glb",
]
const TREES := [ # nature-kit only — one consistent tree language
        "res://assets/models/nature/tree_default.glb",
        "res://assets/models/nature/tree_detailed.glb",
        "res://assets/models/nature/tree_cone.glb",
        "res://assets/models/nature/tree_fat.glb",
        "res://assets/models/nature/tree_oak.glb",
        "res://assets/models/nature/tree_default_fall.glb",
]
const PARK_DECOR := [
        "res://assets/models/nature/rock_largeA.glb",
        "res://assets/models/nature/stone_largeB.glb",
        "res://assets/models/nature/flower_redA.glb",
        "res://assets/models/nature/grass_large.glb",
]

const CORE := [ # every district GRID-ALIGNED: explicit cardinal facing
        { "theme": "corner_market", "pos": Vector3(-28.0, 0.0, -28.0), "rot": 0.0 },
        { "theme": "arcade_hall", "pos": Vector3(28.0, 0.0, -28.0), "rot": 0.0 },
        { "theme": "tiny_gym", "pos": Vector3(-28.0, 0.0, 28.0), "rot": PI },
        { "theme": "food_court", "pos": Vector3(28.0, 0.0, 28.0), "rot": PI },
        { "theme": "back_alley_block", "pos": Vector3(-34.0, 0.0, 0.0), "rot": PI * 0.5 },
        { "theme": "parking_lot", "pos": Vector3(34.0, 0.0, 0.0), "rot": -PI * 0.5 },
        { "theme": "rooftop_party", "pos": Vector3(0.0, 0.0, -34.0), "rot": 0.0 },
        { "theme": "apartment_lobby", "pos": Vector3(0.0, 0.0, 34.0), "rot": PI },
]

## Roadside tree slots — mid-block only, never on an intersection.
const TREE_SLOTS := [-225.0, -195.0, -165.0, -135.0, -105.0, -75.0, -45.0,
        45.0, 75.0, 105.0, 135.0, 165.0, 195.0, 225.0]

const CELLS := [-210.0, -150.0, -90.0, -30.0, 30.0, 90.0, 150.0, 210.0]

## KAMPANYANIN SON İKİ ARENASI DÜNYADA HİÇ İNŞA EDİLMİYORDU.
##
## ÖLÇÜLDÜ: `campaign_missions.json` 10 arenaya 20'şer görev dağıtıyor (200 görev), ama
## `office_floor` ve `final_neon_block` ne CORE'da ne OUTER_THEMES'te vardı. Sonuç zinciri:
##   spawn_point(theme)  → `_theme_spawn`ta kayıt yok → yedek değer Vector3(0,0,13) = MEYDAN
##   district_pos(theme) → Vector3.ZERO                → görev yarıçapı meydanın ortasında
## Meydan bilerek boş tutulduğu için 26 m'lik görev yarıçapında yalnız 15 kırılabilir var
## (gerçek bölgelerde 54–66). Ölçülen bedel:
##   · 200 görevin 40'ı (%20) var olmayan bir yerde geçiyor
##   · bu görevlerin 6 YIKIM görevi MATEMATİKSEL OLARAK KAZANILAMIYOR
##     (hedefler 23/38/66 ve 24/40/69 · mevcut 15)
## Yani kampanyanın FİNAL bölümü oynanamaz durumdaydı. İki tema listeye eklendi.
const OUTER_THEMES := [
        "sweet_stand", "construction_yard", "pizza_stop", "book_nook", "plant_bazaar",
        "box_depot", "juice_annex", "game_alley", "office_floor", "food_court",
        "arcade_hall", "final_neon_block", "tiny_gym", "back_alley_block",
        "parking_lot", "rooftop_party", "apartment_lobby", "corner_market",
        "green_grove", "bus_stop",
]

## Warm paver family per district; greens for parks; asphalt greys for lots.
const PATCH_TONES := {
        # ÖLÇÜLDÜ (tools/qa/look.py): sahne doygunluğu 0.10 — hedef 0.28. Sebep buydu.
        # Eski 18 tonun HEPSİ soluk gri-bejdi (doygunluk 0.10–0.17, değer 0.70–0.80) ve
        # ızgara dokusu SAF BEYAZ olduğu için nihai renk = soluk ton × beyaz = soluk ton.
        # Meydan karenin üçte ikisini kapladığından tüm oyun yıkanmış gri görünüyordu.
        # Üstelik güneşi güçlendirmek durumu KÖTÜLEŞTİRİYORDU: açık yüzey daha da beyazlıyor.
        # Yeni tonlar ORTA DEĞERLİ (0.55–0.72) ve DOYGUN (0.30–0.55) — ışığa alan bırakır —
        # ve her bölgeye kendi kimlik rengini verir; oyuncu nerede olduğunu zeminden anlar.
        "corner_market": "#C08A4E", "arcade_hall": "#6A5EA8", "tiny_gym": "#5E9E72",
        "food_court": "#C4894A", "back_alley_block": "#4F5464", "parking_lot": "#565E6E",
        "rooftop_party": "#7A6FA0", "apartment_lobby": "#8D7C96", "sweet_stand": "#D07A96",
        "construction_yard": "#C29A45", "pizza_stop": "#C56B45", "book_nook": "#5F6C9E",
        "plant_bazaar": "#6BA84E", "box_depot": "#A8804C", "juice_annex": "#D0A23E",
        "game_alley": "#6558A0", "green_grove": "#4E9440", "bus_stop": "#7C8494",
        # Kampanyanın son iki arenası — kimlik renkleri: ofis soğuk kurumsal mavi-gri,
        # final bloğu sıcak neon mor. Oyuncu finale geldiğini zeminden anlar.
        "office_floor": "#4E6486", "final_neon_block": "#8E3A9E",
}


## ── LOD BIAS — uzak nesneler daha düşük LOD seviyesine çekilir ──────────
## Godot 4 GLB importta otomatik mesh LOD üretir. `lod_bias < 1.0` LOD
## geçişini yakınlaştırır: 0.4 demek "normalde 100 m'de geçecek LOD'u
## 40 m'de uygula" — uzaktan bakan telefon ekranında fark edilmez, üçgen
## sayısı ciddi düşer. Sadece GeometryInstance3D düğümlerinde etkilidir.
static func _apply_lod_bias(node: Node, bias: float) -> void:
        for child in node.find_children("*", "GeometryInstance3D", true, false):
                (child as GeometryInstance3D).lod_bias = bias

static func build(parent: Node3D, db: ContentDB) -> Dictionary:
        _theme_spawn.clear()
        var totals := {"props": 0, "npcs": 0}
        var rng := RandomNumberGenerator.new()
        rng.seed = 20260702

        for dref in CORE:
                _district(parent, db, String(dref["theme"]), dref["pos"], totals, float(dref["rot"]))

        var idx := 0
        var theme_i := 0
        for cx in CELLS:
                for cz in CELLS:
                        if absf(cx) <= 30.0 and absf(cz) <= 30.0:
                                continue
                        ## MOBİL UZAK HÜCRE ATLAMA — |cx|>100 veya |cz|>100 olan hücreler
                        ## telefonda zaten cull mesafesi (60 m) dışında; headless ölçümde
                        ## bile sayıldığı için oluşturmamak üçgen bütçesini ciddi düşürür.
                        ## Masaüstünde tüm hücreler aynen korunur.
                        if DeviceProfile.is_mobile() and (absf(cx) > 100.0 or absf(cz) > 100.0):
                                continue
                        var pos := Vector3(cx, 0.0, cz)
                        # grid-snap: face the nearest street, never a diagonal
                        var rot := roundf(atan2(-pos.x, -pos.z) / (PI * 0.5)) * PI * 0.5
                        match idx % 5:
                                0, 1, 2:
                                        # TEMA İNDİSİ AYRI SAYAÇTAN GELİR.
                                        # Eskiden `OUTER_THEMES[idx % OUTER_THEMES.size()]` yazıyordu; `idx`
                                        # aynı zamanda 5'lik bölge/konut/park döngüsünü sürüyordu. Bölge
                                        # yalnız idx%5 ∈ {0,1,2} iken kurulduğundan, tema indisi de yalnız
                                        # 5'e bölümünden 0/1/2 kalanını alabiliyordu. Liste uzunluğu 5 ile
                                        # ORTAK BÖLENE sahipse (18→20 yaptığımda gcd(20,5)=5 oldu) temaların
                                        # çoğu ERİŞİLEMEZ hale geliyor: 20 temanın yalnız 12'si kurulabildi ve
                                        # `office_floor` hiç doğmadı. Ayrı sayaç bu gizli bağı tamamen keser —
                                        # liste uzunluğu ne olursa olsun tüm temalar sırayla kurulur.
                                        _district(parent, db, OUTER_THEMES[theme_i % OUTER_THEMES.size()],
                                                pos, totals, rot)
                                        theme_i += 1
                                3:
                                        _residential(parent, db, pos, rng, totals)
                                4:
                                        _park(parent, db, pos, rng, totals)
                        idx += 1

        _roads(parent)
        _road_tiles(parent)
        _greenery_and_lamps(parent, rng)
        _landmarks(parent)
        totals.props += _fountain(parent)
        totals.props += _street_scatter(parent)
        _plaza_crowd(parent, db, totals)
        return totals

## Plaza centerpiece: fountain with a glowing water ring + Bibo statue column.
static func _fountain(parent: Node3D) -> int:
        var body := StaticBody3D.new()
        var col := CollisionShape3D.new()
        var shape := CylinderShape3D.new()
        shape.radius = 4.2
        shape.height = 1.2
        col.shape = shape
        col.position = Vector3(0.0, 0.6, 0.0)
        body.add_child(col)
        parent.add_child(body)

        var basin := MeshInstance3D.new()
        var bm := CylinderMesh.new()
        bm.top_radius = 4.2
        bm.bottom_radius = 4.4
        bm.height = 1.0
        basin.mesh = bm
        basin.position = Vector3(0.0, 0.5, 0.0)
        var bmat := StandardMaterial3D.new()
        bmat.albedo_color = Color("#B08A5A")
        SURFACE.apply(bmat, "puruz", 3.0, 0.0)   # sıva
        basin.set_surface_override_material(0, bmat)
        parent.add_child(basin)

        var water := MeshInstance3D.new()
        var wm := CylinderMesh.new()
        wm.top_radius = 3.6
        wm.bottom_radius = 3.6
        wm.height = 0.15
        water.mesh = wm
        water.position = Vector3(0.0, 1.05, 0.0)
        var wmat := StandardMaterial3D.new()
        wmat.albedo_color = Color("#57C9E8")
        wmat.emission_enabled = true
        wmat.emission = Color("#57E3FF")
        wmat.emission_energy_multiplier = 0.35
        water.set_surface_override_material(0, wmat)
        parent.add_child(water)

        var column := MeshInstance3D.new()
        var cm := CylinderMesh.new()
        cm.top_radius = 0.5
        cm.bottom_radius = 0.7
        cm.height = 2.6
        column.mesh = cm
        column.position = Vector3(0.0, 2.3, 0.0)
        var cmat := StandardMaterial3D.new()
        cmat.albedo_color = Color("#D8C08E")
        column.set_surface_override_material(0, cmat)
        parent.add_child(column)

        # the Bibo statue orb — brand coral, softly glowing
        var orb := MeshInstance3D.new()
        var om := SphereMesh.new()
        om.radius = 1.0
        om.height = 2.0
        orb.mesh = om
        orb.position = Vector3(0.0, 4.3, 0.0)
        var omat := StandardMaterial3D.new()
        omat.albedo_color = Color("#FF6B57")
        omat.emission_enabled = true
        omat.emission = Color("#FF6B57")
        omat.emission_energy_multiplier = 0.3
        orb.set_surface_override_material(0, omat)
        parent.add_child(orb)

        # benches ringing the fountain (breakable — of course)
        var bench: Dictionary = SceneComposer.MODEL_INFO["bench"]
        var n := 0
        for i in 4:
                var ang := float(i) * PI * 0.5 + PI * 0.25
                var p := Vector3(cos(ang) * 7.5, 0.5, sin(ang) * 7.5)
                SceneComposer._breakable(parent, String(bench["path"]), p, bench["box"], 2, 55, Color("#FFC857"))
                n += 1
        return n

## Downtown skyline: towers framing the avenue mouths — orientation at a glance.
static func _landmarks(parent: Node3D) -> void:
        var spots := [Vector3(16.0, 0.0, -50.0), Vector3(-16.0, 0.0, 50.0),
                Vector3(50.0, 0.0, 16.0), Vector3(-50.0, 0.0, -16.0)]
        for i in spots.size():
                var t: Node3D = load(SKYSCRAPERS[i % SKYSCRAPERS.size()]).instantiate()
                var s := 7.0 + float(i % 2) * 1.5
                t.scale = Vector3(s, s, s)
                t.position = spots[i]
                t.rotation.y = float(i % 4) * PI * 0.5 # axis-aligned with the grid
                parent.add_child(t)
                ## MOBİL: gökdelen 7-8.5× ölçekte, üçgen ağırlığı çok yüksek.
                ## 35 m cull + agresif LOD bias ile uzaktan erken basitleşir/kaybolur.
                if DeviceProfile.is_mobile():
                        LodUtil.cull(t, 35.0)
                        _apply_lod_bias(t, 0.1)

static func spawn_point(theme: String) -> Vector3:
        if _theme_spawn.has(theme):
                var e: Dictionary = _theme_spawn[theme]
                var rot := float(e["rot"])
                # 15 m ÇOK UZAKTI: ölçüldü ki oyuncunun 6 m çevresinde SIFIR kırılabilir nesne
                # vardı ve yumruk menzili 2.2 m. Oyuncu ne yapacağını göremeden boş sokakta
                # başlıyordu; 60 sn'lik oturumda yıkım sayacı 0/8'de kaldı.
                return e["pos"] + Vector3(sin(rot), 0.0, cos(rot)) * 9.0 # açık tarafın hemen önü
        return Vector3(0.0, 0.0, 13.0) # plaza, clear of the fountain

static func district_pos(theme: String) -> Vector3:
        var e: Dictionary = _theme_spawn.get(theme, {})
        return e.get("pos", Vector3.ZERO)

static func _district(parent: Node3D, db: ContentDB, theme: String, pos: Vector3, totals: Dictionary, rot: float) -> void:
        if not _theme_spawn.has(theme):
                _theme_spawn[theme] = {"pos": pos, "rot": rot}
        # patch stays axis-aligned on the parent — no diagonal carpet squares
        # YEDEK TON: eskiden "#C6BDA9" (soluk gri-bej) idi; listede olmayan bir tema sessizce
        # yıkanmış zeminle doğuyordu. Yedek de orta değerli ve doygun olmalı.
        _patch_at(parent, pos, PATCH_TONES.get(theme, "#9A7F58"), 24.0)

        var node := Node3D.new()
        node.name = "District_" + theme
        parent.add_child(node)
        node.position = pos
        node.rotation.y = rot # cardinal only — content lines up with the street grid

        var sub := { "theme": theme, "size": [22.0, 22.0], "accent_hex": _accent(db, theme) }
        var r := SceneComposer.compose(node, sub, db)
        totals.props += int(r.get("props", 0))
        totals.npcs += int(r.get("npcs", 0))
        LodUtil.cull(node, 60.0) # 85→60: telefon ekranında 60 m ötesi zaten küçük
        LodUtil.no_shadow_small(node) # küçük süslemenin gölgesi görünmez, bedeli çizim çağrısı
        _apply_lod_bias(node, 0.15) # uzaktaki bina/prop mesh LOD'u erken devreye girer

        # TEMAYA SADIK SAÇILMA HALKASI — bölgenin kendi prop'larından, oyuncunun düştüğü
        # alana. Taslaklar 26 farklı model kullanıyor ama hepsi bölge MERKEZİNE (dükkân
        # önüne) toplanıyordu; oyuncu 9-14 m bandında bomboş sokakta kalıyordu.
        # Ölçüldü: oyuncuya 6 m içinde 0 kırılabilir, yumruk menzili 2.2 m → yıkım görevi
        # 60 saniyede hiç ilerlemedi. Halka, oyuncunun ilk adımda bir şey kırabilmesini
        # ve bölgenin kimliğini (market→yiyecek, parti→sandalye, depo→kasa) görmesini sağlar.
        _spill_ring(node, db, theme, int(r.get("props", 0)))
        _driveway(parent, pos, rot)

        # real building mass behind the storefront — no cardboard-cutout facades
        var bp := db.blueprint_for(theme)
        var has_facade: bool = theme == "corner_market" or bool(bp.get("facade", {}).get("present", false))
        ## MOBİL: vitrin arkası bina kütlesi atlanır — oyuncu vitrinin ÖNÜNDE
        ## durur, arkadaki kütle telefon kamerasından hiçbir zaman görünmez.
        ## Masaüstünde korunur (geniş FoV + serbest kamera olabilir).
        if has_facade and not DeviceProfile.is_mobile():
                var mass: Node3D = load(COMMERCIAL[absi(hash(theme)) % COMMERCIAL.size()]).instantiate()
                mass.scale = Vector3(6.0, 5.2, 5.0)
                mass.position = Vector3(0.0, 0.0, -13.5)
                node.add_child(mass)
                LodUtil.cull(mass, 40.0)
                _apply_lod_bias(mass, 0.1)

static func _residential(parent: Node3D, db: ContentDB, pos: Vector3, rng: RandomNumberGenerator, totals: Dictionary) -> void:
        _patch_at(parent, pos, "#79B255", 24.0, "puruz") # lawn
        var node := Node3D.new()
        node.name = "Homes"
        parent.add_child(node)
        node.position = pos
        node.rotation.y = roundf(atan2(-pos.x, -pos.z) / (PI * 0.5)) * PI * 0.5
        ## MOBİL KONUT YOĞUNLUĞU — bina 3→2, ağaç 2→1. Konut bloğu hâlâ dolgun
        ## görünür; ortadaki ev kalkınca iki yandakiler arası boşluk %14 m, telefonda
        ## fark edilmez.
        var home_count := 2 if DeviceProfile.is_mobile() else 3
        var home_tree := 1 if DeviceProfile.is_mobile() else 2
        for i in home_count:
                var b: Node3D = load(BUILDINGS[rng.randi() % BUILDINGS.size()]).instantiate()
                var s := rng.randf_range(2.6, 3.4)
                b.scale = Vector3(s, s * rng.randf_range(1.0, 1.2), s)
                b.position = Vector3(-7.0 + float(i) * 7.0, 0.0, -7.5)
                node.add_child(b)
        for i in home_tree:
                var t: Node3D = load(TREES[rng.randi() % TREES.size()]).instantiate()
                var ts := rng.randf_range(2.0, 2.8)
                t.scale = Vector3(ts, ts, ts)
                t.position = Vector3(-8.0 + float(i) * 16.0, 0.0, 3.0)
                node.add_child(t)
        var planter: Dictionary = SceneComposer.MODEL_INFO["planter"]
        var bin: Dictionary = SceneComposer.MODEL_INFO["crate_open"]
        SceneComposer._breakable(node, String(planter["path"]), Vector3(-3.0, 0.5, 2.0), planter["box"], 3, 50, Color("#B8FF65"))
        SceneComposer._breakable(node, String(planter["path"]), Vector3(3.0, 0.5, 2.0), planter["box"], 3, 50, Color("#B8FF65"))
        SceneComposer._breakable(node, String(bin["path"]), Vector3(8.0, 0.5, 0.0), bin["box"], 1, 45, Color("#57E3FF"))
        totals.props += 3
        SceneComposer._npc(node, db.resolve_npc("panicker"), Vector3(0.0, 1.5, 5.0))
        totals.npcs += 1
        LodUtil.cull(node, 60.0) # 85→60
        LodUtil.no_shadow_small(node)   # küçük süsleme gölge atmaz (bkz. lod_util.gd — 1.6 m eşiği ölçümle seçildi)
        _apply_lod_bias(node, 0.15)

static func _park(parent: Node3D, db: ContentDB, pos: Vector3, rng: RandomNumberGenerator, totals: Dictionary) -> void:
        _patch_at(parent, pos, "#5C9A45", 24.0, "puruz") # deep park green
        var node := Node3D.new()
        node.name = "Park"
        parent.add_child(node)
        node.position = pos
        ## MOBİL PARK YOĞUNLUĞU — ağaç 6→3, dekor 5→2. Park hâlâ yeşil ve dolu
        ## görünür; telefonda küçük ekran farkı yutabilir.
        var park_trees := 3 if DeviceProfile.is_mobile() else 6
        var park_deco := 2 if DeviceProfile.is_mobile() else 5
        for i in park_trees:
                var ang := float(i) / float(park_trees) * TAU
                var t: Node3D = load(TREES[rng.randi() % TREES.size()]).instantiate()
                var ts := rng.randf_range(2.4, 3.4)
                t.scale = Vector3(ts, ts, ts)
                t.position = Vector3(cos(ang) * 9.0, 0.0, sin(ang) * 9.0)
                node.add_child(t)
        # rocks, flowers, grass tufts — parks aren't empty lawns
        for i in park_deco:
                var deco: Node3D = load(PARK_DECOR[rng.randi() % PARK_DECOR.size()]).instantiate()
                var ds := rng.randf_range(1.6, 2.6)
                deco.scale = Vector3(ds, ds, ds)
                deco.position = Vector3(rng.randf_range(-7.0, 7.0), 0.0, rng.randf_range(-7.0, 7.0))
                node.add_child(deco)
        var bench: Dictionary = SceneComposer.MODEL_INFO["bench"]
        var planter: Dictionary = SceneComposer.MODEL_INFO["planter"]
        var melon: Dictionary = SceneComposer.MODEL_INFO["watermelon"]
        SceneComposer._breakable(node, String(bench["path"]), Vector3(-4.0, 0.5, 0.0), bench["box"], 2, 55, Color("#FFC857"))
        SceneComposer._breakable(node, String(bench["path"]), Vector3(4.0, 0.5, 0.0), bench["box"], 2, 55, Color("#FFC857"))
        SceneComposer._breakable(node, String(planter["path"]), Vector3(0.0, 0.5, -5.0), planter["box"], 3, 50, Color("#B8FF65"))
        SceneComposer._breakable(node, String(melon["path"]), Vector3(0.0, 0.5, 4.0), melon["box"], 1, 60, Color("#B8FF65"))
        totals.props += 4
        SceneComposer._npc(node, db.resolve_npc("panicker"), Vector3(-3.0, 1.5, 3.0))
        SceneComposer._npc(node, db.resolve_npc("hype"), Vector3(3.0, 1.5, -3.0))
        totals.npcs += 2
        LodUtil.cull(node, 60.0) # 85→60
        LodUtil.no_shadow_small(node)   # küçük süsleme gölge atmaz (bkz. lod_util.gd — 1.6 m eşiği ölçümle seçildi)
        _apply_lod_bias(node, 0.15)

## Streets: asphalt + white dashed centerline + sidewalks on both sides.
static func _roads(parent: Node3D) -> void:
        var half := SIZE * 0.5
        for b in [-180.0, -120.0, -60.0, 60.0, 120.0, 180.0]:
                # ÇİFT GEOMETRİ ÖNLEME: çekirdekte (|b| <= TILE_CORE) yol artık GERÇEK PARÇALARLA
                # döşeniyor. Eski düz dörtgen aynı yere ikinci kez çizilince yolun iki yanında
                # yamalı beyaz şeritler oluşuyordu (incelemede görüldü). Uzak yollar ucuz
                # dörtgen olarak kalır — orası zaten ayıklama mesafesinin dışında.
                if absf(b) <= TILE_CORE:
                        continue
                _street(parent, true, SIZE - 6.0, Vector3(0.0, 0.0, b))
                _street(parent, false, SIZE - 6.0, Vector3(b, 0.0, 0.0))
        # main avenues stop at downtown's edge
        var seg := half - 48.0
        _street(parent, false, seg, Vector3(0.0, 0.0, -(48.0 + seg * 0.5)))
        _street(parent, false, seg, Vector3(0.0, 0.0, 48.0 + seg * 0.5))
        _street(parent, true, seg, Vector3(-(48.0 + seg * 0.5), 0.0, 0.0))
        _street(parent, true, seg, Vector3(48.0 + seg * 0.5, 0.0, 0.0))
        # downtown ring road
        _street(parent, true, 40.0, Vector3(0.0, 0.0, -17.0))
        _street(parent, true, 40.0, Vector3(0.0, 0.0, 17.0))
        _street(parent, false, 40.0, Vector3(-17.0, 0.0, 0.0))
        _street(parent, false, 40.0, Vector3(17.0, 0.0, 0.0))

static func _street(parent: Node3D, horizontal: bool, length: float, pos: Vector3) -> void:
        var asphalt := StandardMaterial3D.new()
        asphalt.albedo_color = Color("#3B4250")
        asphalt.roughness = 0.95
        # ASFALT: granit deseni — kümeli, orta frekans. Ölçek yüksek çünkü yol
        # uzun; düşük ölçekte doku gerilip bulanıklaşır.
        SURFACE.apply(asphalt, "granit", 14.0, 0.0)
        # ARKA PLAN YÜZEYİNDE KABARTMA KISIK.
        #
        # Doku her yüzeye EŞİT güçte gelince kadranın çevresi merkezi kadar
        # ayrıntılı oldu ve dikkat gradyanı düzleşti (detay eğimi 1.37 → 1.02,
        # sınır 1.15). Yüzey kalitesi "her yere en fazla doku" demek değil;
        # kahraman keskin, arka plan sade olmalı — dikkat böyle yönlendirilir.
        asphalt.normal_scale = 0.14
        var walk := StandardMaterial3D.new()
        walk.albedo_color = Color("#A99C82")
        walk.roughness = 0.95
        SURFACE.apply(walk, "granit", 9.0, 0.0)
        walk.normal_scale = 0.16
        var road_size := Vector2(length, 5.0) if horizontal else Vector2(5.0, length)
        _quad(parent, road_size, pos + Vector3(0.0, 0.025, 0.0), asphalt)
        # sidewalks
        var off := Vector3(0.0, 0.02, 3.6) if horizontal else Vector3(3.6, 0.02, 0.0)
        var walk_size := Vector2(length, 2.2) if horizontal else Vector2(2.2, length)
        _quad(parent, walk_size, pos + off, walk)
        _quad(parent, walk_size, pos - off + Vector3(0.0, 0.04, 0.0), walk)
        # dashed centerline
        var dash_size := Vector2(length, 0.35) if horizontal else Vector2(0.35, length)
        var d := MeshInstance3D.new()
        var dp := PlaneMesh.new()
        dp.size = dash_size
        d.mesh = dp
        d.position = pos + Vector3(0.0, 0.045, 0.0)
        d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var dm := _dash_material()
        d.set_surface_override_material(0, dm)
        # tile dashes along the road's long axis
        var mat := d.get_surface_override_material(0) as StandardMaterial3D
        mat = mat.duplicate()
        mat.uv1_scale = Vector3(length / 6.0, 1.0, 1.0) if horizontal else Vector3(1.0, length / 6.0, 1.0)
        d.set_surface_override_material(0, mat)
        parent.add_child(d)

static func _dash_material() -> StandardMaterial3D:
        if _dash_mat != null:
                return _dash_mat
        var img := Image.create_empty(64, 8, false, Image.FORMAT_RGBA8)
        img.fill(Color(1, 1, 1, 0))
        img.fill_rect(Rect2i(0, 2, 32, 4), Color("#F5F7FC"))
        var tex := ImageTexture.create_from_image(img)
        _dash_mat = StandardMaterial3D.new()
        _dash_mat.albedo_texture = tex
        _dash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        _dash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        return _dash_mat

## DÜZ ZEMİN GEOMETRİSİ GÖLGE ATMAZ.
##
## Gölgeler mobilde de açıldıktan sonra çizim sayısı 379 → 1128'e çıktı: gölge geçişi
## her gölge atan nesneyi TEKRAR çiziyor. Oysa 408 yol karosu, rampa ve zemin levhası
## DÜZDÜR — attıkları gölge zaten kendi yüzeylerinin üstüne düşer, yani görsel olarak
## hiçbir şey katmaz ama tam bedelini öder. Bunları gölge geçişinden çıkarıyoruz;
## karakterler, proplar ve binalar gölge atmaya devam eder.
static func _no_shadow(n: Node) -> void:
        if n is GeometryInstance3D:
                (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        for c in n.get_children():
                _no_shadow(c)

static func _quad(parent: Node3D, size2: Vector2, pos: Vector3, mat: StandardMaterial3D) -> void:
        var r := MeshInstance3D.new()
        var rp := PlaneMesh.new()
        rp.size = size2
        r.mesh = rp
        r.position = pos
        r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        r.set_surface_override_material(0, mat)
        parent.add_child(r)

static func _greenery_and_lamps(parent: Node3D, rng: RandomNumberGenerator) -> void:
        ## MOBİL AĞAÇ YOĞUNLUK AYARI — telefonda 6→3 ağaç/hat (toplam 36→18).
        ## Küçük ekranda yol kenarı ağaçları dekoratiftir; yarıya indirmek şehrin
        ## yeşil karakterini korur, üçgen bütçesini ciddi düşürür.
        var tree_per_side := 3 if DeviceProfile.is_mobile() else 6
        ## MOBİL: ±180 hatlarındaki ağaçlar 60 m cull dışında, headless'da bile
        ## sayıldıkları için atlanır. ±120 ve ±60 yeterli yeşilliği sağlar.
        var tree_lines := [-120.0, -60.0, 60.0, 120.0] if DeviceProfile.is_mobile() else [-180.0, -120.0, -60.0, 60.0, 120.0, 180.0]
        for b in tree_lines:
                for i in tree_per_side:
                        # mid-block slots only — a tree never lands on an intersection
                        var along: float = TREE_SLOTS[rng.randi() % TREE_SLOTS.size()] + rng.randf_range(-2.0, 2.0)
                        var t: Node3D = load(TREES[rng.randi() % TREES.size()]).instantiate()
                        var ts := rng.randf_range(2.0, 3.0)
                        t.scale = Vector3(ts, ts, ts)
                        if i % 2 == 0:
                                t.position = Vector3(along, 0.0, b + 6.2)
                        else:
                                t.position = Vector3(b + 6.2, 0.0, along)
                        parent.add_child(t)
                        LodUtil.cull(t, 65.0) # 90→65: 3 m ağaç 65 m'de ~40 px, algılanamaz
                        LodUtil.no_shadow_small(t)
                        _apply_lod_bias(t, 0.15)
        ## ── LAMBA MULTİMESH — 88 çizim → 2 çizim (86 tasarruf) ────────────────
        ## Tüm direkler aynı silindir, tüm başlıklar aynı küre; MultiMesh ile
        ## aynı görüntü TEK çizim çağrısıyla elde edilir. Işık kaynakları (OmniLight3D)
        ## MultiMesh olamaz, bireysel kalır — yalnız meydan lambalarında var.
        _lamp_batch(parent)

## ── LAMBA MULTİMESH ──────────────────────────────────────────────────────
## 44 lamba (36 kavşak + 8 meydan), her biri direk (CylinderMesh) + başlık
## (SphereMesh). Ayrı ayrı eklenince 88 çizim çağrısı; MultiMesh ile 2.
## Görsel çıktı BİREBİR AYNI: aynı mesh, aynı malzeme, aynı konumlar.
## Meydan lambalarının OmniLight3D'si bireysel kalır (ışık MultiMesh olamaz).
static func _lamp_batch(parent: Node3D) -> void:
        var all_pos: Array[Vector3] = []
        for bx in [-180.0, -120.0, -60.0, 60.0, 120.0, 180.0]:
                for bz in [-180.0, -120.0, -60.0, 60.0, 120.0, 180.0]:
                        all_pos.append(Vector3(bx + 3.8, 0.0, bz + 3.8))
        var plaza := [Vector3(15.0, 0.0, 15.0), Vector3(-15.0, 0.0, 15.0),
                Vector3(15.0, 0.0, -15.0), Vector3(-15.0, 0.0, -15.0),
                Vector3(0.0, 0.0, 20.5), Vector3(0.0, 0.0, -20.5),
                Vector3(20.5, 0.0, 0.0), Vector3(-20.5, 0.0, 0.0)]
        for lp in plaza:
                all_pos.append(lp)
        var n := all_pos.size()

        # ── Direk MultiMesh ──
        var pm := CylinderMesh.new()
        pm.top_radius = 0.07
        pm.bottom_radius = 0.1
        pm.height = 4.2
        pm.material = StandardMaterial3D.new()
        (pm.material as StandardMaterial3D).albedo_color = Color("#2E3440")
        var pmm := MultiMesh.new()
        pmm.transform_format = MultiMesh.TRANSFORM_3D
        pmm.mesh = pm
        pmm.instance_count = n
        for i in n:
                pmm.set_instance_transform(i, Transform3D(Basis(), all_pos[i] + Vector3(0.0, 2.1, 0.0)))
        var pmi := MultiMeshInstance3D.new()
        pmi.name = "LampPoles"
        pmi.multimesh = pmm
        pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        parent.add_child(pmi)

        # ── Başlık MultiMesh ──
        var hm := SphereMesh.new()
        hm.radius = 0.26
        hm.height = 0.52
        var hmat := StandardMaterial3D.new()
        hmat.albedo_color = Color("#FFE2A8")
        hmat.emission_enabled = true
        hmat.emission = Color("#FFE2A8")
        hmat.emission_energy_multiplier = 1.4
        hm.material = hmat
        var hmm := MultiMesh.new()
        hmm.transform_format = MultiMesh.TRANSFORM_3D
        hmm.mesh = hm
        hmm.instance_count = n
        for i in n:
                hmm.set_instance_transform(i, Transform3D(Basis(), all_pos[i] + Vector3(0.0, 4.35, 0.0)))
        var hmi := MultiMeshInstance3D.new()
        hmi.name = "LampHeads"
        hmi.multimesh = hmm
        hmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        parent.add_child(hmi)

        # ── Meydan ışık kaynakları (bireysel — MultiMesh olamaz) ──
        for lp in plaza:
                var light := OmniLight3D.new()
                light.light_color = Color("#FFD9A0")
                light.light_energy = 1.6
                light.omni_range = 7.0
                light.position = lp + Vector3(0.0, 4.1, 0.0)
                parent.add_child(light)

## ── ESKİ TEKİL LAMBA (artık _lamp_batch kullanılıyor) ───────────────────
static func _lamp(parent: Node3D, pos: Vector3, lit: bool) -> void:
        var pole := MeshInstance3D.new()
        var pm := CylinderMesh.new()
        pm.top_radius = 0.07
        pm.bottom_radius = 0.1
        pm.height = 4.2
        pole.mesh = pm
        pole.position = pos + Vector3(0.0, 2.1, 0.0)
        var pmat := StandardMaterial3D.new()
        pmat.albedo_color = Color("#2E3440")
        pole.set_surface_override_material(0, pmat)
        parent.add_child(pole)
        LodUtil.cull(pole, 90.0)
        LodUtil.no_shadow_small(pole)   # küçük süsleme gölge atmaz (bkz. lod_util.gd — 1.6 m eşiği ölçümle seçildi)
        var head := MeshInstance3D.new()
        var hm := SphereMesh.new()
        hm.radius = 0.26
        hm.height = 0.52
        head.mesh = hm
        head.position = pos + Vector3(0.0, 4.35, 0.0)
        var hmat := StandardMaterial3D.new()
        hmat.albedo_color = Color("#FFE2A8")
        hmat.emission_enabled = true
        hmat.emission = Color("#FFE2A8")
        hmat.emission_energy_multiplier = 1.4
        head.set_surface_override_material(0, hmat)
        parent.add_child(head)
        LodUtil.cull(head, 90.0)
        LodUtil.no_shadow_small(head)   # küçük süsleme gölge atmaz (bkz. lod_util.gd — 1.6 m eşiği ölçümle seçildi)
        if lit:
                var light := OmniLight3D.new()
                light.light_color = Color("#FFD9A0")
                light.light_energy = 1.6
                light.omni_range = 7.0
                light.position = pos + Vector3(0.0, 4.1, 0.0)
                parent.add_child(light)

static func _street_scatter(parent: Node3D) -> int:
        var spots: Array = [
                Vector3(-13.0, 0.5, -8.0), Vector3(13.0, 0.5, -8.0),
                Vector3(-13.0, 0.5, 8.0), Vector3(13.0, 0.5, 8.0),
                Vector3(-8.0, 0.5, -13.0), Vector3(8.0, 0.5, -13.0),
                Vector3(-8.0, 0.5, 13.0), Vector3(8.0, 0.5, 13.0),
        ]
        for b in [-120.0, 120.0]:
                for c in [-120.0, 120.0]:
                        spots.append(Vector3(b + 6.5, 0.5, c + 6.5))
                        spots.append(Vector3(b - 6.5, 0.5, c - 6.5))
        var box := Node3D.new()
        box.name = "StreetScatter"
        parent.add_child(box)
        var n := 0
        for i in spots.size():
                var even := i % 2 == 0
                var model := "planter" if even else "crate_open"
                var info: Dictionary = SceneComposer.MODEL_INFO[model]
                SceneComposer._breakable(box, String(info["path"]), spots[i], info["box"],
                        2, 45, Color("#B8FF65") if even else Color("#57E3FF"))
                n += 1
        _no_shadow(box)
        LodUtil.cull(box, 60.0) # 80→60
        return n

static func _plaza_crowd(parent: Node3D, db: ContentDB, totals: Dictionary) -> void:
        for i in 6:
                var ang := float(i) / 6.0 * TAU + 0.5
                SceneComposer._npc(parent, db.resolve_npc("panicker" if i % 3 != 0 else "hype"),
                        Vector3(cos(ang) * 12.0, 1.5, sin(ang) * 12.0))
                totals.npcs += 1

## Bölge zemini. DÜZ RENK DEĞİL — dokulu.
## SORUN (videoda): bölge yamaları tek renk düz dörtgendi ve oyuncunun altında dev,
## bomboş, bembeyaz bir slab olarak duruyordu. Ölçüm de bunu gösteriyordu: ekranın
## %6'sı "açık", odak noktası yok, 46 renk (bkz. docs/AUDIT). Izgaralı prototip dokusu
## yüzeye ölçek ve yön kazandırır; oyuncu hareket ettiğini hisseder.
static func _patch_tex() -> Texture2D:
        if _patch_tex_cache != null:
                return _patch_tex_cache
        # PROSEDÜREL IZGARA — indirilen prototip dokuları RENK KODLU (kırmızı/yeşil/mavi) ve
        # bölge tonuyla çarpılınca meydan kıpkırmızı oluyordu. Izgara burada beyaz üstüne
        # açık gri çizgi olarak üretilir; renk tamamen `albedo_color`dan (bölge tonu) gelir.
        var px := 64
        var img := Image.create_empty(px, px, false, Image.FORMAT_RGB8)
        img.fill(Color(0.96, 0.96, 0.96))
        for i in px:
                img.set_pixel(i, 0, Color(0.74, 0.74, 0.76))
                img.set_pixel(0, i, Color(0.74, 0.74, 0.76))
                img.set_pixel(i, 1, Color(0.85, 0.85, 0.87))
                img.set_pixel(1, i, Color(0.85, 0.85, 0.87))
        _patch_tex_cache = ImageTexture.create_from_image(img)
        return _patch_tex_cache

static var _patch_tex_cache: Texture2D = null

## `yuzey`: kaldırım yaması taş ("granit"), çim yumuşak kabartma ("puruz").
## TÜR PARAMETRE OLMAK ZORUNDA: ilk sürümde hepsine "granit" uygulandı ve
## ÇİMENLİĞE TAŞ DAMARI bindi. Aynı işlev hem kaldırım hem park zemini
## kuruyor; tek tür varsaymak ikisinden birini yanlış yapar.
static func _patch_at(parent: Node3D, pos: Vector3, tone: String, patch := 24.0,
                                          yuzey := "granit") -> void:
        # BORDÜR — yamalar çime BIÇAKLA KESİLMİŞ gibi oturuyordu: 24 m'lik renkli kare
        # doğrudan çimde bitiyor, aradaki geçiş hiç yok. Gerçek kaldırımlarda bir bordür
        # taşı vardır ve gözü yumuşatır. Yamanın 1.6 m altına, biraz daha koyu bir çerçeve.
        var curb := MeshInstance3D.new()
        var cq := PlaneMesh.new()
        cq.size = Vector2(patch + 1.6, patch + 1.6)
        curb.mesh = cq
        curb.position = Vector3(pos.x, 0.025, pos.z)
        curb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var cmat := StandardMaterial3D.new()
        cmat.albedo_color = Color(tone).darkened(0.28)
        cmat.roughness = 0.95
        # Bordür yamanın çevresidir: ZEMİN bandı, yamadan bir tık koyu kalsın.
        VS.apply(cmat, VS.Band.ZEMIN, 0.9)
        curb.set_surface_override_material(0, cmat)
        parent.add_child(curb)

        var mi := MeshInstance3D.new()
        var pm := PlaneMesh.new()
        pm.size = Vector2(patch, patch)
        mi.mesh = pm
        mi.position = Vector3(pos.x, 0.03, pos.z)
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(tone)
        var tx := _patch_tex()
        if tx != null:
                mat.albedo_texture = tx
                mat.uv1_scale = Vector3(patch / 4.0, patch / 4.0, 1.0)   # ~4 m'de bir kare
                mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
        # ── ZEMİN BANDI (2026-10-02) — ÖNCEKİ KARAR OYUN BANDINDA KALMIŞTI ───
        #
        # 2026-09-29'da yama 0,776'dan OYUN bandına indirilmişti (64 figürün 63'ü
        # eşik altıydı). Doğru yöndü ama YARIM kaldı: yamanın ROLÜ zemindir,
        # OYUN bandı ise oyuncunun etkileştiği nesnelerin bandı. Zemin, üstünde
        # duran her şeyle aynı bandı paylaşınca ayrım yine değerde değil renkte
        # kalıyor.
        #
        # Üç ölçüm aracı onarıldıktan SONRA (gama · hiyerarşik gizleme ·
        # komşuluk) yeniden ölçüldü. Her adımda hem kontrast hem KARE:
        #     ayar            eşik altı  ortanca kontrast  doygunluk
        #     OYUN 0,15         12/22         2,73           0,330   (eski)
        #     OYUN 0,00         11/23         3,06           0,322
        #     ZEMIN 0,9          6/22         4,01           0,300   ← seçildi
        #     ZEMIN 0,5          5/22         4,23           0,268
        # Başarısızlık YARIYA iniyor. ZEMIN 0,5 biraz daha iyi ama doygunluğu
        # 0,268'e düşürüyor ve evin `look.py` hedefi 0,28 — altına inmek
        # "yıkanmış sahne" kusurunu geri getirir. 0,9 bandın ÜST ucudur: en az
        # renk bedeliyle en çok okunurluk.
        #
        # Bölge kimlik rengi KORUNUR — `VS.apply` tonu değil değeri taşır; karede
        # doğrulandı (meydan hâlâ sıcak kahverengi, bölgeler ayırt ediliyor).
        VS.apply(mat, VS.Band.ZEMIN, 0.9)
        mat.roughness = 0.95
        # ── YÜZEY KİTİ: MEYDAN ARTIK MALZEME GİBİ OKUNUYOR ──────────────────────
        #
        # Bölge yaması karedeki en büyük tek yüzey (~%30) ve tek sahip olduğu
        # ayrıntı 4 m'lik ızgara dokusuydu — ne kabartma ne pürüz değişimi. Işık
        # üstünde hiç kırılmadığı için düz bir kâğıt gibi okunuyor ve sahneye
        # "blockout" görüntüsünü veren şeyin büyük kısmı buydu.
        #
        # Aynı dosyada EMSALİ VAR: asfalt (`SURFACE.apply(asphalt, "granit", 14.0)`)
        # ve kaldırım (9.0) bu muameleyi zaten görüyor; en çok bakılan yüzey
        # görmüyordu. `PATCH_TONES` bu yamaları "warm paver" diye tanımlıyor,
        # yani taş dokusu tür olarak doğru.
        #
        # ÖLÇEK IZGARAYLA AYNI TUTULUR: `SurfaceKit.apply` dokulu malzemede
        # `uv1_scale`e bilerek dokunmaz (kendi başlığında anlatılan atlas kusuru),
        # yani kabartma ızgaranın sıklığında uygulanır ve karo deseni bozulmaz.
        SURFACE.apply(mat, yuzey, patch / 4.0, 0.0)
        # ANİZOTROPİK FİLTRE GERİ KONUR. `SurfaceKit` filtreyi düz mipmap'e
        # çeviriyor; yatık açıyla bakılan bir ZEMİN düzleminde bu, uzaktaki karoları
        # bulanık bir lapaya çevirir. Yüzey kiti kazancı filtre kaybına değmez.
        mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
        mi.set_surface_override_material(0, mat)
        parent.add_child(mi)

static func _accent(db: ContentDB, theme: String) -> String:
        for a in db.arenas:
                if String(a.get("theme", "")) == theme:
                        return String(a.get("accent_hex", "#FFC857"))
        return "#FFC857"

## Bölgenin KENDİ taslak modellerinden 10 kırılabilir, 7-13 m yarıçaplı halkada.
## Model listesi taslaktan gelir → her bölge kendi kimliğiyle dolar; sabit bir
## "planter + crate" ikilisi değil.
## Bir bölgenin barındırdığı EN ZOR yıkım görevinin hedefi.
##
## NEDEN GEREKLİ: yıkım görevleri yalnız 26 m'lik görev yarıçapındaki kırılabilirleri
## sayar. Bölgede o hedeften az nesne varsa görev MATEMATİKSEL OLARAK KAZANILAMAZ.
## Ölçüldü (44 yıkım görevi taranarak): 6 görev bu yüzden bitirilemiyordu —
##   parking_lot #19 hedef 56 / mevcut 49 · back_alley_block #19 hedef 62 / mevcut 48
##   office_floor #13 hedef 38 · #19 hedef 66 / mevcut 35
##   final_neon_block #13 hedef 40 · #19 hedef 69 / mevcut 33
## Dünya artık her bölgeyi kendi en zor görevini karşılayacak yoğunlukta kurar.
static func _required_breakables(db: ContentDB, theme: String) -> int:
        var rows: Array = db.arena_missions.get(theme, [])
        var mx := 0
        for m in rows:
                if String(m.get("mission_type", "")) == "destruction":
                        mx = maxi(mx, int(m.get("target", 0)))
        return mx

## TEMAYA SADIK SAÇILMA HALKASI + GÖREV YOĞUNLUĞU GARANTİSİ.
##
## İKİ KUSUR BURADA DÜZELDİ:
## 1) SABİT 10 ADET: bölge yoğunluğu göreve bakmıyordu (yukarıdaki 6 kazanılamaz görev).
##    Halka artık `hedef × 1.25` seviyesine tamamlar.
## 2) ÇEŞİTLİLİĞİN SİLİNMESİ: taslakta HER kırılabilirin kendi `health`, `hype` ve
##    `tint_hex` değeri var (26 model, 167 kayıt) — ama halka hepsini atıp sabit
##    `2, 45, #FFC857` ile doğuruyordu. Yani oyuncunun İLK dokunduğu nesnelerin hepsi
##    aynı dayanıklılıkta, aynı puanda ve aynı renkteydi; kırmanın hiçbir ayrımı yoktu.
##    Artık her nesne taslaktaki kendi değerleriyle doğar: masa 4 canlı/60 puan,
##    sandalye 2 canlı/45 puan, saksı kendi rengiyle. Kırma kararı anlam kazanır.
static func _spill_ring(node: Node3D, db: ContentDB, theme: String, have := 0) -> void:
        var bp := db.blueprint_for(theme)
        var defs: Array = []
        for e in bp.get("breakables", []):
                var m := String(e.get("model", ""))
                if m != "" and SceneComposer.MODEL_INFO.has(m):
                        defs.append(e)
        if defs.is_empty():
                for m in ["crate_open", "planter", "crate_closed"]:
                        defs.append({"model": m, "health": 2, "hype": 45, "tint_hex": "#FFC857"})
        var need := _required_breakables(db, theme)
        var count: int = maxi(10, int(ceil(float(need) * 1.25)) - have)
        var rng := RandomNumberGenerator.new()
        rng.seed = hash(theme) + 977      # temaya bağlı ama merkez yerleşiminden farklı dizilim
        var ring := Node3D.new()
        ring.name = "SpillRing"
        node.add_child(ring)
        for i in count:
                var ang := rng.randf() * TAU
                # yarıçap sayıyla birlikte açılır: 60 nesne 7-13 m bandına sığmaz, üst üste biner
                var rad := rng.randf_range(7.0, maxf(13.0, 7.0 + float(count) * 0.28))
                var e: Dictionary = defs[rng.randi() % defs.size()]
                var model := String(e.get("model", ""))
                var info: Dictionary = SceneComposer.MODEL_INFO[model]
                SceneComposer._breakable(ring, String(info["path"]),
                        Vector3(cos(ang) * rad, 0.5, sin(ang) * rad), info["box"],
                        int(e.get("health", 2)), int(e.get("hype", 45)),
                        Color(String(e.get("tint_hex", "#FFC857"))))
        LodUtil.cull(ring, 35.0) # 80→35: yalnız yakın oyuncunun halkası görünür
        LodUtil.no_shadow_small(ring)   # küçük süsleme gölge atmaz (bkz. lod_util.gd — 1.6 m eşiği ölçümle seçildi)

## GERÇEK YOL PARÇALARI — düz dörtgenler yerine kaldırımlı/şeritli döşeme.
## SORUN (videoda görüldü): yollar tek renk düz dörtgendi; kesişimlerde iki dörtgen üst
## üste biniyor, kaldırım yok, kavşak yok. Sokaklar "çizilmiş" değil "yamanmış" görünüyordu.
## Ayrıca yollar (±60/±120/±180) ile bölgeler (±30/±90/±150/±210) farklı ızgaradaydı;
## aralarında 36 m'lik bomboş çim şeritleri kalıyordu.
##
## PERFORMANS: bibo-bash zaten doldurma-sınırlı (ölçüldü). Bu yüzden parçalar YALNIZ
## oynanan çekirdekte (merkeze 130 m) döşenir; uzak yollar ucuz dörtgen olarak kalır.
## Parçalar 85 m'de ayıklanır — telefon hiçbir zaman tüm şehri çizmez.
const ROAD_TILE := 5.0
## 130→80: MultiMesh AABB tüm karoları kapsar, Godot per-instance ayıklama yapmaz.
## Cull 70 m olduğu hâlde 130 m'lik karoların TAMAMI GPU'ya gönderiliyordu.
## 80 m, 70 m cull'a yeterli pay bırakır ve ~%40 karo üçgeni keser.
const TILE_CORE := 80.0
const ROAD_LINES := [-180.0, -120.0, -60.0, 60.0, 120.0, 180.0]

## ── YOL KAROLARI MULTİMESH ──────────────────────────────────────────────
## ~400 ayrı GLB örneği → model başına tek MultiMesh (3 model: crossroad, straight,
## crossing). Her GLB'nin mesh çocuklarını çalışma zamanında bulur ve model×mesh
## başına tek MultiMeshInstance3D yaratır. Görsel çıktı BİREBİR AYNI: aynı modeller,
## aynı malzemeler, aynı konumlar, aynı ölçek ve dönüş.
## Grup ayıklaması ve gölge kapatması aynen korunur.
static func _road_tiles(parent: Node3D) -> void:
        var box := Node3D.new()
        box.name = "RoadTiles"
        parent.add_child(box)
        var cross := {}
        for a in ROAD_LINES:
                for b in ROAD_LINES:
                        cross[Vector2(a, b)] = true
        # ── karo verilerini topla ──────────────────────────────────────────
        var groups: Dictionary = {}   # model_name → [{pos, rot}]
        for line in ROAD_LINES:
                if absf(line) > TILE_CORE:
                        continue
                var t := -TILE_CORE
                while t <= TILE_CORE:
                        _collect_tile(groups, Vector2(t, line), cross.has(Vector2(t, line)), true)
                        if not cross.has(Vector2(line, t)):
                                _collect_tile(groups, Vector2(line, t), false, false)
                        t += ROAD_TILE
        # ── model başına MultiMesh ─────────────────────────────────────────
        for model_name in groups:
                var path := "res://assets/models/roads/%s.glb" % model_name
                if not ResourceLoader.exists(path):
                        continue
                var tiles: Array = groups[model_name]
                if tiles.is_empty():
                        continue
                var template: Node3D = load(path).instantiate()
                var mesh_nodes := template.find_children("*", "MeshInstance3D", true, false)
                for mn in mesh_nodes:
                        var mi := mn as MeshInstance3D
                        if mi.mesh == null:
                                continue
                        var mm := MultiMesh.new()
                        mm.transform_format = MultiMesh.TRANSFORM_3D
                        mm.mesh = mi.mesh
                        mm.instance_count = tiles.size()
                        for j in tiles.size():
                                var td: Dictionary = tiles[j]
                                var rot: float = td["rot"]
                                var m_basis := Basis(Vector3.UP, rot) if rot != 0.0 else Basis()
                                m_basis = m_basis.scaled(Vector3(ROAD_TILE, ROAD_TILE, ROAD_TILE))
                                mm.set_instance_transform(j, Transform3D(m_basis, td["pos"]) * mi.transform)
                        var mmi := MultiMeshInstance3D.new()
                        mmi.multimesh = mm
                        mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                        for s in mi.mesh.get_surface_count():
                                var mat := mi.get_surface_override_material(s)
                                if mat == null:
                                        mat = mi.mesh.surface_get_material(s)
                                if mat != null:
                                        mmi.set_surface_override_material(s, mat)
                        box.add_child(mmi)
                template.queue_free()
        # ── YOL KAROLARI GÖLGE ATMAZ — ÖLÇÜLMÜŞ BEDAVA KAZANÇ ───────────────────
        #
        # Yol karoları YERE YATIK. Yatık bir yüzeyin zemine düşen gölgesi kendi
        # altında kalır, yani ekranda GÖRÜNMEZ; buna karşılık her karo gölge
        # geçişinde ayrı bir çizim çağrısı harcar. Telefonda ölçüldü:
        #     bibo-bash toplam 2217 çağrı, bunun 1488'i (%67) gölge.
        # Görüntüyü hiç değiştirmeyen bu kalemi kesmek, gölgeyi kısıtlamadan
        # maliyeti düşürmenin en ucuz yolu.
        _no_shadow(box)
        LodUtil.cull(box, 60.0) # 85→60
        _apply_lod_bias(box, 0.15) # yol karoları LOD'u erken devreye girer

static func _collect_tile(groups: Dictionary, xz: Vector2, is_cross: bool, horizontal: bool) -> void:
        var model := "road-crossroad" if is_cross else "road-straight"
        if not is_cross and int(absf(xz.x) + absf(xz.y)) % 30 == 0:
                model = "road-crossing"
        var rot := 0.0
        if not horizontal and not is_cross:
                rot = PI * 0.5
        if not groups.has(model):
                groups[model] = []
        groups[model].append({"pos": Vector3(xz.x, 0.05, xz.y), "rot": rot})

static func _tile_at(parent: Node3D, xz: Vector2, is_cross: bool, horizontal: bool) -> int:
        var model := "road-crossroad" if is_cross else "road-straight"
        # bölge girişlerinde yaya geçidi — şehir "yaşıyor" hissi ve yön okunurluğu
        if not is_cross and int(absf(xz.x) + absf(xz.y)) % 30 == 0:
                model = "road-crossing"
        var path := "res://assets/models/roads/%s.glb" % model
        if not ResourceLoader.exists(path):
                return 0
        var m: Node3D = load(path).instantiate()
        m.scale = Vector3(ROAD_TILE, ROAD_TILE, ROAD_TILE)
        m.position = Vector3(xz.x, 0.05, xz.y)
        if not horizontal and not is_cross:
                m.rotation.y = PI * 0.5
        parent.add_child(m)
        return 1

## BÖLGEYİ YOLA BAĞLAYAN GİRİŞ YOLU.
## ÖLÇÜLDÜ: bölge yaması ±12 m, en yakın yol kenarı ise 15.5 m ötede — aradaki şerit
## bomboş çim kalıyordu. Şehir "parçalar hâlinde konmuş" görünüyordu; oyuncu bölgeden
## çıkınca hiçbir yere varmıyordu. Giriş yolu iki şeyi birden çözer: bölgeler ağa bağlanır
## ve oyuncuya nereye gideceğini söyleyen görsel bir çizgi oluşur.
## Bir alt ağacın TÜM mesh'lerini kapsayan yerel AABB. Oturtma hesabı için.
static func _alt_aabb(kok: Node) -> AABB:
        var sonuc := AABB()
        var ilk := true
        for n in kok.find_children("*", "MeshInstance3D", true, false):
                var mi := n as MeshInstance3D
                if mi.mesh == null:
                        continue
                var a := mi.mesh.get_aabb()
                if ilk:
                        sonuc = a
                        ilk = false
                else:
                        sonuc = sonuc.merge(a)
        return sonuc


static func _driveway(parent: Node3D, pos: Vector3, rot: float) -> void:
        var path := "res://assets/models/roads/road-driveway-single.glb"
        if not ResourceLoader.exists(path):
                path = "res://assets/models/roads/road-straight.glb"
                if not ResourceLoader.exists(path):
                        return
        # bölgenin BAKTIĞI yön (rot) dışa doğru; oradan en yakın yola uzan
        var dir := Vector3(sin(rot), 0.0, cos(rot))
        var box := Node3D.new()
        box.name = "Driveway"
        # ── YOL STİLİZE GEÇİŞİNDEN MUAF ──────────────────────────────────────
        # Stilize yüzey hemisferik ambient uyguluyor: YUKARI bakan geniş düz
        # yüzeyler gök rengini tam güçte alıyor ve gri asfalt MAVİYE dönüyor
        # (görüldü 2026-10-14, ilk stilize karesi). Ayar zayıflatıldı, yetmedi.
        #
        # Yol altyapıdır, kahraman yüzey değil: toon basamağı ve kenar ışığı
        # ona bir şey katmıyor, rengini bozuyor. `no_stylize` tam bu karar için
        # var (bkz. stylize.gd `atla_grubu`).
        box.add_to_group("no_stylize")
        parent.add_child(box)
        var start := 13.0            # yama kenarının hemen dışı
        var steps := 2 if DeviceProfile.is_mobile() else 4  # mobil: 2×4=8m, yeterli bağlantı
        for i in steps:
                var t: Node3D = load(path).instantiate()
                t.scale = Vector3(4.0, 4.0, 4.0)
                t.rotation.y = rot
                box.add_child(t)
                # ── LEVHA ZEMİNE OTURUR, ÜSTÜNDE YÜZMEZ ──────────────────────────
                #
                # OYNARKEN GÖRÜLDÜ (2026-10-14, sahibi kareyi gösterdi): giriş yolu
                # çimenin ÜSTÜNDE duran, kalınlığı görünen gri bir levha gibiydi.
                # Sebep: sabit `y = 0.06` + **4 kat ölçek**. Modelin kendi kalınlığı
                # da 4'e katlanıyor; 0,05 birimlik bir yol döşemesi 0,2 oluyor ve
                # sabit ofset onu havada bırakıyor.
                #
                # Sabit sayı yerine MODELİN KENDİ yüksekliğinden oturtuluyor: alt
                # yüzü zemine değsin, üst yüzü ince bir pay bıraksın. Model
                # değişirse ya da ölçek oynarsa kendiliğinden doğru kalır — sabit
                # ofsetin bu depoda defalarca ısırdığı yer tam burası.
                t.position = pos + dir * (start + float(i) * 4.0)
                var ab := _alt_aabb(t)
                # `ab.position.y` modelin TABANI (yerel), ölçek uygulanmış hâli
                # dönüşümden geliyor; tabanı 0,01'e çekiyoruz (z-savaşı payı).
                t.position.y = 0.01 - ab.position.y * t.scale.y
        _no_shadow(box)
        LodUtil.cull(box, 60.0) # 80→60
        _apply_lod_bias(box, 0.15)

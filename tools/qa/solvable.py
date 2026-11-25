#!/usr/bin/env python3
"""Umuty QA — GÖREV ÇÖZÜLEBİLİRLİK TESTİ (bibo-bash).

NEDEN VAR: yıkım görevleri yalnız 26 m'lik görev yarıçapındaki kırılabilirleri sayar.
Bölgede hedeften az nesne varsa görev MATEMATİKSEL OLARAK KAZANILAMAZ ve bu hiçbir
derleme hatası vermez — oyuncu 120 saniye kırar, sayaç hedefe ulaşamaz.

Bu sınıf hata bir kez oldu (44 yıkım görevinin 6'sı kazanılamıyordu) ve bir daha
olmaması için ölçüm otomatikleşti: çalışan dünyadan bölge başına kırılabilir sayılır,
görev verisindeki hedeflerle karşılaştırılır.

Kullanım: python3 tools/qa/solvable.py
Çıkış kodu 1 = kazanılamayan görev var.
"""
import json, os, pathlib, re, shutil, subprocess, sys, tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
PROJ = ROOT / "games" / "bibo-bash"
GODOT = os.environ.get("GODOT", "/Users/macbook/.local/bin/godot")
RADIUS = 26.0

DRIVER = '''extends SceneTree
var _f := 0
var _n: Node
func _initialize() -> void:
	seed(20260728)
	_n = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_n)
func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		_hide(_n); paused = false; return false
	if _f < 200: return false
	var brk := _n.get_tree().get_nodes_in_group("breakable")
	var out := {}
	for t in WorldComposer.OUTER_THEMES:
		var p: Vector3 = WorldComposer.district_pos(String(t))
		var say := 0
		for b in brk:
			var nd := b as Node3D
			if nd == null: continue
			if Vector2(nd.global_position.x - p.x, nd.global_position.z - p.z).length() <= %RAD%:
				say += 1
		out[String(t)] = say
	print("QA_SOLVABLE_JSON " + JSON.stringify(out))
	quit(0)
	return true
func _hide(n: Node) -> bool:
	if n.has_method("hide_menu"):
		n.call("hide_menu")
		var cfg = n.get("_cfg")
		if cfg is Dictionary and cfg.has("on_play"):
			var cb = cfg["on_play"]
			if cb is Callable and (cb as Callable).is_valid(): (cb as Callable).call()
		return true
	for c in n.get_children():
		if _hide(c): return true
	return false
'''

def measure():
    drv = PROJ / "_qa_solvable.gd"
    drv.write_text(DRIVER.replace("%RAD%", str(RADIUS)))
    home = tempfile.mkdtemp()
    try:
        r = subprocess.run(
            ["perl", "-e", "alarm 400; exec @ARGV", "--",
             GODOT, "--path", str(PROJ), "-s", "res://_qa_solvable.gd"],
            capture_output=True, text=True, env={**os.environ, "HOME": home})
        m = re.search(r"QA_SOLVABLE_JSON (\{.*\})", r.stdout + r.stderr)
        return json.loads(m.group(1)) if m else {}
    finally:
        drv.unlink(missing_ok=True)
        shutil.rmtree(home, ignore_errors=True)

def main() -> int:
    avail = measure()
    if not avail:
        print("[çözülebilirlik] ölçüm alınamadı -> FAIL")
        return 1
    camp = json.loads((PROJ / "data/content/campaign_missions.json").read_text())
    # ── ARENA KİMLİĞİ İLE TEMA ADI AYNI ŞEY DEĞİL ────────────────────────
    #
    # BULUNDU (2026-10-12, araç körlük taraması — DOĞRULANDI): burada
    # `avail.get(arena)` yazıyordu, yani kampanyanın ARENA KİMLİĞİ (ör.
    # `eski_sehir_3`) doğrudan dünyanın TEMA adlarıyla aranıyordu. Dünya
    # ise `WorldComposer.OUTER_THEMES`teki 20 TEMAYI kuruyor.
    #
    # Ölçüldü: kampanyada 80 arena var, 70'i bu karşılaştırmadan geçemiyor
    # ve "bölge dünyada İNŞA EDİLMİYOR" diye raporlanıyordu. Oysa
    # `arenas.json` her arenaya bir `theme` veriyor — `eski_sehir_0`ın
    # teması `rooftop_party`, yani dünya onu KURUYOR. 70 bulgunun 70'i
    # sahteydi ve aynı anda 1600 görevin çoğu hiç denetlenmiyordu.
    arena_tanim = json.loads((PROJ / "data/content/arenas.json").read_text())
    arena_listesi = (arena_tanim if isinstance(arena_tanim, list)
                     else arena_tanim.get("arenas", []))
    tema_of = {str(a.get("id")): str(a.get("theme") or a.get("id"))
               for a in arena_listesi}
    bad, total = [], 0
    kapsam_arena = 0
    for arena, rows in camp["arenas"].items():
        tema = tema_of.get(arena, arena)
        have = avail.get(tema, avail.get(arena))
        if have is None:
            bad.append((arena, "-", "-",
                        f"tema '{tema}' dünyada İNŞA EDİLMİYOR"))
            continue
        kapsam_arena += 1
        for m in rows:
            if str(m.get("mission_type")) != "destruction":
                continue
            total += 1
            t = int(m.get("target", 0))
            if t > have:
                bad.append((arena, m.get("index"), t, f"bölgede yalnız {have} kırılabilir"))
    print(f"{'bölge':<22}{'kırılabilir':>12}")
    for k in sorted(avail):
        print(f"{k:<22}{avail[k]:>12}")
    print(f"\n[çözülebilirlik] {kapsam_arena}/{len(camp['arenas'])} arena · "
          f"{total} yıkım görevi denetlendi · sorunlu {len(bad)}")
    if total == 0:
        print("[çözülebilirlik] SIFIR yıkım görevi denetlendi — bu bir sonuç "
              "değil, ölçümün yapılmadığının itirafıdır.")
    for a, i, t, why in bad:
        print(f"   KAZANILAMAZ  {a} görev #{i} hedef {t} — {why}")
    print("[çözülebilirlik] -> " + ("FAIL" if bad else "PASS"))
    return 1 if bad else 0

if __name__ == "__main__":
    sys.exit(main())

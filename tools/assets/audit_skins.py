#!/usr/bin/env python3
"""Umuty — İSKELETLİ MODEL DENETİMİ (bozuk FBX→GLB dönüşümünü yakalar).

═══════════════════════════════════════════════════════════════════════════
NEDEN VAR
═══════════════════════════════════════════════════════════════════════════

`tools/assets/fbx_to_glb.py` bir dönem `export_apply=True` ile çalıştı. Blender'da
bu ayar dışa aktarmadan ÖNCE değiştiricileri uygular — ve armature (iskelet)
değiştiricisi de bir değiştiricidir. Sonuç: deri (skin) bilgisi mesh'e "pişirilir",
model rest pozunda DÜZLEŞİR ve animasyon artık hiçbir şeyi hareket ettirmez.

1324 dosya bu ayarla dönüştürüldü. `Ultimate Modular Men` ve `Cute Monsters`
elle yeniden dönüştürüldü ama GERİ KALANI HİÇ KONTROL EDİLMEDİ. Statik proplar
(sandalye, varil, bina) etkilenmez — onlarda zaten armature yok. Risk yalnız
iskeletli/animasyonlu modellerde.

═══════════════════════════════════════════════════════════════════════════
NASIL TESPİT EDİLİR — GODOT'A YÜKLEMEDEN
═══════════════════════════════════════════════════════════════════════════

GLB ikili bir kaptır: 12 baytlık başlık + parçalar. İlk parça JSON'dur ve glTF
sahnesinin TAMAMINI tarif eder. Yani dosyayı Godot'a yüklemeye gerek yok —
JSON'u okumak yeter. Bu, 1324 dosya için motor açmaktan kat kat hızlı.

BOZUKLUK İMZASI ÜÇ SORUYLA BULUNUR:
  1. Dosyada `skins` var mı?            → yoksa statik prop, ilgilenmiyoruz
  2. Mesh'lerde `JOINTS_0`/`WEIGHTS_0`  → deri bağlama gerçekten duruyor mu
     öznitelikleri var mı?
  3. POSITION erişimcisinin min/max'ı   → bir ekseni ~0 ise gövde DÜZLEŞMİŞ
     dejenere mi?

(1) var ama (2) yoksa: deri koptu — animasyon oynar, mesh kıpırdamaz. Bu, tam
olarak `export_apply=True` hasarıdır ve EN SİNSİ olanıdır çünkü dosya açılır,
hata vermez, sadece yanlış görünür.

Kullanım:
    python3 tools/assets/audit_skins.py                 # tüm varlık ağacı
    python3 tools/assets/audit_skins.py <dizin> ...     # belirli dizinler
"""
from __future__ import annotations

import json
import struct
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
VARSAYILAN = [KOK / "assets", KOK / "games"]

# Bir eksenin "düzleşmiş" sayılması için eşik. Gerçek modellerde en ince eksen
# bile (bir bıçak, bir yaprak) bundan kalındır; 0'a bu kadar yakın olması
# geometrinin çöktüğü anlamına gelir.
DUZ_ESIK = 1e-4


def glb_json(yol: Path) -> dict | None:
    """GLB'nin JSON parçasını çıkar. Bozuk/eksik dosyada None döner."""
    try:
        with open(yol, "rb") as f:
            bas = f.read(12)
            if len(bas) < 12 or bas[:4] != b"glTF":
                return None
            while True:
                kafa = f.read(8)
                if len(kafa) < 8:
                    return None
                uzunluk, tur = struct.unpack("<II", kafa)
                govde = f.read(uzunluk)
                if tur == 0x4E4F534A:            # 'JSON'
                    return json.loads(govde.decode("utf-8", "ignore"))
                # başka parça (BIN) — atla
    except Exception:
        return None


def incele(yol: Path) -> dict | None:
    """Tek dosyayı incele. İskeletsizse None (denetim dışı)."""
    g = glb_json(yol)
    if g is None:
        return {"yol": yol, "durum": "OKUNAMADI", "not": "GLB çözümlenemedi"}
    skins = g.get("skins") or []
    anims = g.get("animations") or []
    meshes = g.get("meshes") or []
    if not skins:
        return None                              # statik prop — bu denetimin konusu değil

    # ── deri öznitelikleri duruyor mu ──────────────────────────────────────
    derili = 0
    toplam_primitif = 0
    for m in meshes:
        for p in m.get("primitives", []):
            toplam_primitif += 1
            oz = p.get("attributes", {})
            if "JOINTS_0" in oz and "WEIGHTS_0" in oz:
                derili += 1

    # ── geometri düzleşmiş mi ──────────────────────────────────────────────
    acc = g.get("accessors") or []
    duz_eksen = False
    for m in meshes:
        for p in m.get("primitives", []):
            i = p.get("attributes", {}).get("POSITION")
            if i is None or i >= len(acc):
                continue
            a = acc[i]
            mn, mx = a.get("min"), a.get("max")
            if not mn or not mx or len(mn) < 3:
                continue
            if any((mx[k] - mn[k]) < DUZ_ESIK for k in range(3)):
                duz_eksen = True

    if toplam_primitif and derili == 0:
        return {"yol": yol, "durum": "BOZUK",
                "not": "skins var ama hiçbir mesh'te JOINTS_0/WEIGHTS_0 yok — deri pişirilmiş"}
    if duz_eksen:
        return {"yol": yol, "durum": "BOZUK",
                "not": "geometri bir eksende düzleşmiş (dejenere sınır kutusu)"}
    if not anims:
        return {"yol": yol, "durum": "ŞÜPHELİ",
                "not": "iskeletli ama animasyon klibi yok"}
    return {"yol": yol, "durum": "SAĞLAM",
            "not": "%d/%d derili primitif · %d klip" % (derili, toplam_primitif, len(anims))}


def main(argv: list[str]) -> int:
    kokler = [Path(a) for a in argv] if argv else VARSAYILAN
    dosyalar: list[Path] = []
    for k in kokler:
        if k.exists():
            dosyalar.extend(sorted(k.rglob("*.glb")))
    print("taranan .glb: %d" % len(dosyalar), flush=True)

    sayim = {"SAĞLAM": 0, "BOZUK": 0, "ŞÜPHELİ": 0, "OKUNAMADI": 0}
    statik = 0
    kotu: list[dict] = []
    for d in dosyalar:
        r = incele(d)
        if r is None:
            statik += 1
            continue
        sayim[r["durum"]] = sayim.get(r["durum"], 0) + 1
        if r["durum"] != "SAĞLAM":
            kotu.append(r)

    print("\niskeletsiz (statik prop, denetim dışı): %d" % statik)
    print("iskeletli toplam: %d" % sum(sayim.values()))
    for k in ("SAĞLAM", "ŞÜPHELİ", "BOZUK", "OKUNAMADI"):
        print("  %-11s %d" % (k, sayim.get(k, 0)))

    if kotu:
        print("\n── SORUNLU DOSYALAR ─────────────────────────────────────────")
        # paket bazında topla: tek tek 200 satır okunmaz, paket adı işe yarar
        paket: dict[str, list[dict]] = {}
        for r in kotu:
            try:
                ad = r["yol"].relative_to(KOK).parts[1]
            except Exception:
                ad = r["yol"].parent.name
            paket.setdefault(ad, []).append(r)
        for ad in sorted(paket):
            grup = paket[ad]
            print("\n%s — %d dosya" % (ad, len(grup)))
            for r in grup[:6]:
                print("   [%s] %s" % (r["durum"], r["yol"].name))
                print("        %s" % r["not"])
            if len(grup) > 6:
                print("   … +%d dosya daha" % (len(grup) - 6))

    print("\n-> %s" % ("SORUN VAR" if sayim.get("BOZUK") else "BOZUK DOSYA YOK"))
    return 1 if sayim.get("BOZUK") else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))

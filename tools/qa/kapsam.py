#!/usr/bin/env python3
"""KAPSAM ÖLÇERİ — hangi kapı hangi oyunu GÖRMÜYOR.

NEDEN VAR
═════════
Bu depodaki ölçüm araçlarının çoğu hangi oyunu ölçeceğini **elle tutulan
bir Python sözlüğünden** okuyor (`OYUNLAR`, `TARGETS`, `PAKET`, `EKRAN`,
`GAMES`, `KIMLIKLER`…). Listeye eklenmeyen oyun hakkında araç **hiçbir şey
söylemiyor** — ve çıktıda bunu belirten bir satır da yok. Sonuç:

    "ölçülmedi" ile "temiz" AYNI SESSİZLİĞİ üretiyor.

2026-11-20'de tek oturumda **beş araçta birden** bulundu:
  · `i18n.py`        — ilmek ve payanda yoktu; oyunu hiç AÇMADAN "PASS"
  · `tasma.py`       — aynı ikisi yoktu; üstelik `--only` sessizce yutuluyordu
  · `magaza.py`      — payanda "yayına hazır" sayılıyordu, hiç denetlenmemişti
  · `figureground.py`— ilmek yoktu
  · `release_gate.py`— ilmek yoktu, yayın kapısı oyunu görmüyordu

Beşi de elle düzeltildi. Bu araç o turu TEKRARLANABİLİR kılıyor.

⚠ NE YAPMIYOR: düzeltmiyor. Kapsam bir KARARDIR — `sudoku-mozaik`
figür-zemin kapısından KASITLA muaf (künyesi `figureground.py` içinde),
`aurora-2048` çeviri sondasında tek sahne listeliyor. Otomatik ekleme o
kararları siler. Araç yalnız **farkı gösterir**; gerekçesi olan fark
aşağıdaki `GEREKCELI` tablosuna yazılır ve bir daha uyarmaz.

KULLANIM
════════
    python3 tools/qa/kapsam.py              # fark raporu
    python3 tools/qa/kapsam.py --kendini-sina
"""
from __future__ import annotations

import ast
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
OYUN_KOK = KOK / "games"

## ⚠ İKİ AYRI SÖZLÜK TÜRÜ VAR VE KARIŞTIRMAK KAPIYI İŞE YARAMAZ KILAR.
##
## İlk sürümde ikisi birden taranıyordu ve araç **129 bulgu** verdi —
## neredeyse hepsi yanlış alarm. Bir denetim aracının kendi körlüğünü
## kusur diye raporlaması gerçek kusurları gürültüye gömer (aynı ders
## `i18n.py` künyesinde yazılı).
##
## KAPSAM listesi: "bu araç hangi oyunları ÖLÇÜYOR" — eksikse ölçüm
## sessizce yarım kalır. TAM OLMALI.
KAPSAM_ADLARI = ("OYUNLAR", "TARGETS", "GAMES", "PAKET", "PAKETLER")

## AYAR tablosu: "bu oyun için özel bir değer" — tanımı gereği KISMİ.
## Örnek: `figureground.SETTLE` yalnız varsayılanı yetmeyen oyunlar için
## kare sayısı tutuyor; listede olmayan oyun varsayılanı kullanıyor, bu
## bir eksik DEĞİL. Bunlar hiç raporlanmıyor.
AYAR_ADLARI = ("EKRAN", "EKRANLAR", "KIMLIKLER", "SAHNE", "SETTLE",
               "KAYIT", "KAYIT_TOHUMU", "TARIFLER", "TARIFLER_DIL")

AD_DESENLERI = KAPSAM_ADLARI

## Taranacak araçlar.
ARAC_KOK = [KOK / "tools" / "qa", KOK / "tools" / "assets"]

## ⚠ GEREKÇELİ EKSİKLER — her satır bir KARARDIR, gürültü bastırma değil.
## Buraya bir şey eklerken "neden ölçülmüyor" sorusunun cevabı yazılır;
## cevap yoksa eksik GERÇEKTİR ve düzeltilmelidir.
GEREKCELI: dict[tuple[str, str], str] = {
    ("figureground.py", "sudoku-mozaik"):
        "Ölçülebilir yüzeyleri KAPSAYICI yönetiminde; bir çocuğu gizlemek "
        "kardeşlerini yeniden yerleştiriyor ve maske figürün değil satırın "
        "kaymasının izi oluyor. Ölçüm acilis_test.gd'ye taşındı "
        "(künyesi figureground.py içinde).",
    ("denge_bp.py", "*"):
        "Tek oyunluk özgünlük kapısı (block puzzle). Oyun listesi tutmuyor.",
    ("denge_nh.py", "*"):
        "night-hunt'a özel denge aracı.",
    ("sudoku_ses.py", "*"):
        "Tek oyunun ses üreteci.",
    ("payanda_ses.py", "*"):
        "Tek oyunun ses üreteci.",
    ("ilmek_ses.py", "*"):
        "Tek oyunun ses üreteci.",
    ("ses_anlam.py", "*"):
        "bibo-market'in zincir→ses eşlemesine özel.",

    # ── 3B ARAÇLARI: 2B OYUNLARDA ÖLÇECEK ŞEY YOK ─────────────────────
    # Bu dördü mesh/malzeme/çizim-çağrısı ölçüyor. `perf.py` künyesi
    # bunu açıkça yazıyor: "tüm 3B oyunlar, telefon profili". Kart,
    # bulmaca ve blok oyunlarında 3B yüzey yok; listeye eklemek kapıyı
    # ölçecek şeyi olmayan bir yere sokar. ⚠ Yine de `--only <oyun>` ile
    # tek tek koşturulabiliyorlar (ilmek'te öyle ölçüldü: çizim 24).
    ("perf.py", "aurora-2048"): "2B oyun — 3B çizim bütçesi aracı.",
    ("perf.py", "card-royale"): "2B oyun.",
    ("perf.py", "okey-classic"): "2B oyun.",
    ("perf.py", "sudoku-mozaik"): "2B oyun.",
    ("perf.py", "payanda"): "2B oyun.",
    ("perf.py", "ilmek"): "2B oyun — `--only ilmek` ile ölçüldü (çizim 24).",
    ("cizim.py", "*"): "Çizim çağrısı KOMPOZİSYONU — 3B sahne aracı.",
    ("malzeme.py", "*"): "Stilize malzeme geçişi — 3B mesh aracı.",
    ("doku.py", "*"): "glb doku referansı — 3B varlık aracı.",

}


def oyunlar() -> list[str]:
    """`games/` altındaki GERÇEK Godot projeleri (project.godot olanlar)."""
    out = []
    for d in sorted(OYUN_KOK.iterdir()):
        if d.is_dir() and (d / "project.godot").exists():
            out.append(d.name)
    return out


def _dizeler(dugum: ast.AST) -> set[str]:
    """Bir ifadedeki bütün dize sabitleri (anahtar ve değerler)."""
    out: set[str] = set()
    for n in ast.walk(dugum):
        if isinstance(n, ast.Constant) and isinstance(n.value, str):
            out.add(n.value)
    return out


def kapsam(dosya: Path, hepsi: list[str]) -> dict[str, set[str]]:
    """{değişken adı: içinde ANILAN oyunlar} — yalnız oyun adı taşıyanlar."""
    try:
        agac = ast.parse(dosya.read_text())
    except Exception:
        return {}
    bulgu: dict[str, set[str]] = {}
    for d in agac.body:
        if not isinstance(d, (ast.Assign, ast.AnnAssign)):
            continue
        hedefler = (d.targets if isinstance(d, ast.Assign) else [d.target])
        for h in hedefler:
            if not isinstance(h, ast.Name):
                continue
            if not any(h.id == a or h.id.startswith(a + "_")
                       for a in AD_DESENLERI):
                continue
            if d.value is None:
                continue
            s = _dizeler(d.value)
            # Yalnız oyun adı GEÇEN sözlükler ilgilendiriyor; "games/x"
            # biçimini de tanı.
            # ⚠ ÖNEK EŞLEŞMESİ ŞART. `muzik.py` anahtarları "ilmek/salon"
            # biçiminde; birebir eşleşme arayınca araç o oyunu "eksik"
            # sanıyordu. Oyun adı bir yolun ya da bileşik anahtarın
            # PARÇASI olabilir.
            anilan = set()
            for o in hepsi:
                for d in s:
                    if d == o or d == "games/" + o \
                            or d.startswith(o + "/") \
                            or d.startswith("games/" + o + "/") \
                            or d.endswith("/" + o):
                        anilan.add(o)
                        break
            if anilan:
                bulgu[h.id] = anilan
    return bulgu


def main() -> int:
    if "--kendini-sina" in sys.argv:
        return _kendini_sina()
    hepsi = oyunlar()
    print("[kapsam] %d oyun: %s\n" % (len(hepsi), " · ".join(hepsi)))
    eksik_toplam = 0
    for kok in ARAC_KOK:
        for dosya in sorted(kok.glob("*.py")):
            if dosya.name in ("kapsam.py",):
                continue
            b = kapsam(dosya, hepsi)
            if not b:
                continue
            for ad, anilan in sorted(b.items()):
                eksik = [o for o in hepsi if o not in anilan]
                if not eksik:
                    continue
                gerekceli = []
                gercek = []
                for o in eksik:
                    g = (GEREKCELI.get((dosya.name, o))
                         or GEREKCELI.get((dosya.name, "*")))
                    (gerekceli if g else gercek).append(o)
                if not gercek:
                    continue
                eksik_toplam += len(gercek)
                print("  %-22s %-14s eksik: %s"
                      % (dosya.name, ad, " · ".join(gercek)))
                if gerekceli:
                    print("  %-22s %-14s (gerekçeli: %s)"
                          % ("", "", " · ".join(gerekceli)))
    print()
    if eksik_toplam:
        print("[kapsam] %d GEREKÇESİZ eksik — ya listeye ekle ya da "
              "`GEREKCELI` tablosuna SEBEBİYLE yaz." % eksik_toplam)
        print("[kapsam] ⚠ Eksik oyun hakkında araç 'temiz' DEMEZ, "
              "HİÇBİR ŞEY demez; ikisi aynı çıktıyı verir.")
        return 1
    print("[kapsam] -> TEMİZ (her kapsam sözlüğü her oyunu görüyor "
          "ya da sebebi yazılı)")
    return 0


def _kendini_sina() -> int:
    """⚠ KAPI KENDİNİ SINAR: eksik GÖREBİLİYOR mu, tam olanı rahat
    bırakıyor mu? İki yönlü kanıt olmadan 'TEMİZ' bir şey söylemez."""
    import tempfile
    hepsi = ["alfa", "beta", "gama"]
    kalan = 0
    with tempfile.TemporaryDirectory() as t:
        tam = Path(t) / "tam.py"
        tam.write_text('OYUNLAR = ["alfa", "beta", "gama"]\n')
        a = kapsam(tam, hepsi)
        ok = a.get("OYUNLAR") == set(hepsi)
        print("  %s tam liste üç oyunu da görüyor" % ("✓" if ok else "✗"))
        kalan += 0 if ok else 1

        eks = Path(t) / "eksik.py"
        eks.write_text('TARGETS = {"games/alfa": [""], "games/beta": [""]}\n')
        b = kapsam(eks, hepsi)
        ok2 = b.get("TARGETS") == {"alfa", "beta"}
        print("  %s eksik liste YAKALANIYOR (gama yok)" % ("✓" if ok2 else "✗"))
        kalan += 0 if ok2 else 1

        # ⚠ KARŞIT: oyun adı GEÇMEYEN bir sözlük rapora girmemeli.
        ilgisiz = Path(t) / "ilgisiz.py"
        ilgisiz.write_text('OYUNLAR = ["kirmizi", "mavi"]\n')
        c = kapsam(ilgisiz, hepsi)
        ok3 = not c
        print("  %s KARŞIT — ilgisiz sözlük raporlanmıyor" % ("✓" if ok3 else "✗"))
        kalan += 0 if ok3 else 1
    print("\n[kapsam] kendini sınama: %s" % ("GEÇTİ" if kalan == 0 else "%d DÜŞTÜ" % kalan))
    return 1 if kalan else 0


if __name__ == "__main__":
    sys.exit(main())

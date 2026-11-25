#!/usr/bin/env python3
"""Umuty QA — MOTOR MODÜLÜ KULLANIM ÖLÇÜMÜ.

═══════════════════════════════════════════════════════════════════════════
NEDEN VAR — "ALTYAPI HAZIR" YANILGISI
═══════════════════════════════════════════════════════════════════════════

Paylaşılan motor (`addons/umuty_engine/`) her oyunun içine kopyalanıyor.
Kopyalamak kolaydır; ÇAĞIRMAK ayrı bir iştir. İlk denetimde üç modül
(`varyant.gd`, `ses_katmani.gd`, `paylasim_karti.gd`) sekiz oyunda da dosya
olarak var ama hiçbir oyun kodundan çağrılmıyordu.

⚠ O CÜMLE ARTIK ESKİMİŞ (2026-10-30 ölçümü) ve burada duruşu bu aracın kendi
dersinin ihlaliydi: araç "ölçümle karşılanmayan iddia" avlıyor, künyesi ise
ölçülmemiş bir iddia taşıyordu. Güncel durum:
  · `varyant.gd`        → card-royale çağırıyor (1/8)
  · `paylasim_karti.gd` → card-royale çağırıyor
  · `ses_katmani.gd`    → gerçekten ölüydü; DEPODAN ÇIKARILDI (2026-10-30),
    gerekçesi `/Volumes/ZA/.umuty-olu/kod/ses_katmani_2026-10-30/`. Kısaca:
    motor aynı parçanın EŞİT UZUNLUKTA katmanlarını ister, depodaki hiçbir
    oyunda iki parçanın süresi eşleşmiyor — çalıştıracak malzeme yok.

Bu künyeye sayı yazmak yerine aracın ÇIKTISINA bakın; aşağıdaki tablo her
koşuda yeniden ölçülür.

Bu, bu depoda defalarca yakalanan kusurun bir başka yüzü: dosya sayısı
"altyapı 8 oyunda hazır" görüntüsü verir, ölçüm bunu karşılamaz. Aynısı
`icerik_db.gd` için de geçerli: sekiz oyunda duruyor, `data/content/` dizini
yalnız ikisinde var; kalan altıda sessizce 0 kayıt yükleniyor.

Bu araç farkı SAYIYLA gösterir. Kusur bildirmez — bir modülün kullanılmaması
hata değildir, ama GÖRÜNMEZ kalması yanıltıcıdır.

KULLANIM
    python3 tools/qa/motor.py
    python3 tools/qa/motor.py --json
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]


def oyunlar() -> list[str]:
    return sorted(p.name for p in (KOK / "games").iterdir()
                  if p.is_dir() and (p / "project.godot").exists())


def moduller(oyun: str) -> list[str]:
    d = KOK / "games" / oyun / "addons" / "umuty_engine"
    if not d.is_dir():
        return []
    return sorted(p.stem for p in d.rglob("*.gd"))


def autoloadlar(oyun: str) -> dict[str, str]:
    """`project.godot` [autoload] bölümü: küresel ad → dosya kökü.

    NEDEN GEREKLİ — İLK SÜRÜM YANLIŞ ALARM VERDİ: `save_bus` "0/8 çağrılmıyor"
    görünüyordu, oysa AUTOLOAD'dur ve her yerden `SaveBus.get_value(...)` diye
    çağrılıyor. `preload` aramak autoload'ları tümüyle kaçırıyordu.
    Ölçüm aracının kendi körlüğü, ölçtüğü kusurla aynı sınıftandır.
    """
    p = KOK / "games" / oyun / "project.godot"
    if not p.is_file():
        return {}
    try:
        t = p.read_text(encoding="utf-8", errors="ignore")
    except Exception:
        return {}
    blok = re.search(r"\[autoload\](.*?)(?:\n\[|\Z)", t, re.S)
    if not blok:
        return {}
    o: dict[str, str] = {}
    for m in re.finditer(r'(\w+)\s*=\s*"\*?res://[^"]*/(\w+)\.gd"', blok.group(1)):
        o[m.group(2)] = m.group(1)
    return o


def cagriliyor_mu(oyun: str, modul: str) -> bool:
    """Oyun KODU bu modülü çağırıyor mu — testler SAYILMAZ.

    Testin çağırması modülün oyunda kullanıldığını göstermez; tam tersine,
    "yalnız test çağırıyor" tam olarak ölü ağırlık demektir.

    İki çağrı biçimi de sayılır: `preload("res://.../modul.gd")` ve
    autoload'un küresel adı (`SaveBus.`).
    """
    kok = KOK / "games" / oyun / "scripts"
    if not kok.is_dir():
        return False
    # ── ÜÇ ÇAĞRI BİÇİMİ DE SAYILIR ─────────────────────────────────────────
    # İlk sürüm yalnız `preload("res://.../modul.gd")` arıyordu ve İKİ yanlış
    # negatif verdi:
    #   · autoload'lar (`SaveBus.get_value`) — yol hiç geçmiyor
    #   · yol önce değişkene atanıp sonra yükleniyor:
    #       var iap_yol := "res://addons/.../iap_bus.gd"
    #       load(iap_yol)
    # İkincisi `bibo-bash/game_shell.gd:282`'de gerçekten böyle yazılmış.
    #
    # Artık YOL DİZESİ oyun kodunda geçiyorsa sayılır — nasıl yüklendiğinden
    # bağımsız. Ölçüm aracının kendi körlüğü, ölçtüğü kusurla aynı sınıftandır.
    desenler = [re.compile(r"[\"'][^\"']*/%s\.gd[\"']" % re.escape(modul))]
    ## ── DÖRDÜNCÜ BİÇİM: KAYNAK ÖRNEĞİ ENJEKSİYONU (2026-11-08) ─────────────
    ## Modül bir `.gd` BETİĞİ olarak değil, ondan üretilmiş bir `.tres`
    ## KAYNAĞI olarak kullanılıyor olabilir:
    ##     UiKit.palet = load("res://assets/palet.tres")
    ##     UiKit.tipografi = load("res://assets/tipografi.tres")
    ##     Hareket.etkin = load("res://assets/hareket.tres")
    ## Burada ne `palet.gd` yolu ne `Palet.` sınıf adı geçiyor — ikisini de
    ## arayan sayaç "hiçbir oyunda çağrılmıyor" diyordu. ÖLÇÜLDÜ: `palet` ve
    ## `tipografi` için ALTI oyun bu satırı taşıyor; yani araç yapılmış göçü
    ## göremiyordu. (Bu deponun en sık ölçüm kusuru — `kaynak_baglilik.py`de
    ## dört, `icerik.py`de üç kez aynı sınıf çıktı.)
    desenler.append(re.compile(r"[\"'][^\"']*/%s\.tres[\"']" % re.escape(modul)))
    al = autoloadlar(oyun)
    if modul in al:
        desenler.append(re.compile(r"\b%s\s*\." % re.escape(al[modul])))
        ## ── KAYITLI AUTOLOAD KENDİ BAŞINA İŞ YAPIYOR OLABİLİR ─────────────
        ## Bir autoload `project.godot`a kayıtlıysa motor onu AÇILIŞTA
        ## yükler ve `_ready()`/`_init()` gövdesi çalışır — kimse adıyla
        ## çağırmasa bile. `locale_bus.gd` tam olarak böyle: 86 satır,
        ## `_ready()`inde çeviri kurulumunu yapıyor, dört oyunda kayıtlı,
        ## ve hiçbir yerden `LocaleBus.` diye çağrılmıyor. Yalnız ada bakan
        ## sayaç onu "ölü" diyordu.
        ## AYRIM: gövdesiz autoload (ör. `debug_bus.gd`, 14 satır, `_ready`
        ## YOK) gerçekten ölüdür — yüklenir ve hiçbir şey yapmaz.
        for aday in (KOK / "games" / oyun).rglob(modul + ".gd"):
            if "/.godot/" in str(aday):
                continue
            try:
                govde = aday.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            if re.search(r"^\s*func\s+_(ready|init|process|enter_tree)\b",
                         govde, re.M):
                return True
            break
    # ── ÜÇÜNCÜ KULLANIM BİÇİMİ: `class_name` İLE GLOBAL SINIF ──────────────
    #
    # BULUNDU (2026-10-11, araç körlük taraması — DOĞRULANDI): araç yalnız
    # YOL DİZESİNİ ve AUTOLOAD adını arıyordu. Godot'ta bir betik
    # `class_name X` yazdığında global bir tür olur ve oyun kodunda ne yol
    # ne autoload geçer — doğrudan `X.yontem()` yazılır.
    #
    # Sonuç: araç `anim_lod` ve `ui_kit` dâhil sekiz modülü "HİÇBİR OYUNDA
    # ÇAĞRILMAYAN" diye raporluyordu. Oysa `AnimLod.kalabalik_yap(...)`
    # bibo-market main.gd:3621 ve bibo-tumble main.gd:997'de, `UiKit.` ise
    # dört oyunun onlarca dosyasında geçiyor.
    #
    # Künyesinde "Ölçüm aracının kendi körlüğü, ölçtüğü kusurla aynı
    # sınıftandır" yazıyordu — ve tam olarak öyle oldu: bir kullanım biçimi
    # eklenmiş, üçüncüsü unutulmuştu.
    mp = KOK / "games" / oyun / "addons" / "umuty_engine" / "scripts" / ("%s.gd" % modul)
    if not mp.is_file():
        for aday in (KOK / "games" / oyun).rglob("%s.gd" % modul):
            mp = aday
            break
    if mp.is_file():
        try:
            mm = re.search(r"^\s*class_name\s+(\w+)", mp.read_text(
                encoding="utf-8", errors="ignore"), re.M)
        except Exception:
            mm = None
        if mm:
            desenler.append(re.compile(r"\b%s\s*[.(]" % re.escape(mm.group(1))))
    for p in kok.rglob("*.gd"):
        try:
            metin = p.read_text(encoding="utf-8", errors="ignore")
        except Exception:
            continue
        for d in desenler:
            if d.search(metin):
                return True
    return False


def veri_var_mi(oyun: str) -> int:
    d = KOK / "games" / oyun / "data" / "content"
    return len(list(d.glob("*.json"))) if d.is_dir() else 0


def main() -> int:
    hedefler = oyunlar()
    # Ölçülecek modüller: referans oyunun (bibo-market) motorundakiler.
    ref = moduller("bibo-market")
    tablo: dict[str, dict[str, bool]] = {}
    for o in hedefler:
        sahip = set(moduller(o))
        tablo[o] = {m: (m in sahip and cagriliyor_mu(o, m)) for m in ref}

    if "--json" in sys.argv:
        print(json.dumps(tablo, ensure_ascii=False, indent=2))
        return 0

    print("\n  MOTOR MODÜLÜ KULLANIMI — dosya VAR mı değil, ÇAĞRILIYOR mu")
    print("  (testler sayılmaz: yalnız test çağırıyorsa modül ölü ağırlıktır)\n")
    en = max(len(m) for m in ref)
    basliklar = [o[:9] for o in hedefler]
    print("  %-*s  %s" % (en, "modül", "  ".join("%-9s" % b for b in basliklar)))
    olu = []
    for m in ref:
        satir = []
        kac = 0
        for o in hedefler:
            var_mi = m in set(moduller(o))
            cag = tablo[o][m]
            if cag:
                satir.append("%-9s" % "✓")
                kac += 1
            elif var_mi:
                satir.append("%-9s" % "·")
            else:
                satir.append("%-9s" % "—")
        print("  %-*s  %s   %d/%d" % (en, m, "  ".join(satir), kac, len(hedefler)))
        if kac == 0:
            olu.append(m)

    print("\n  ✓ oyun kodu çağırıyor   · dosya var, çağrılmıyor   — dosya yok\n")
    # ── NOT DÜZELTİLDİ: "icerik_db burada 0 kayıt yükler" YANILTICIYDI ───
    #
    # Eski metin `data/content` boşluğu ile `icerik_db` arasında nedensel bir
    # bağ kuruyordu. Ölçüldü (2026-11-08) ve bağ YOK:
    #   · `icerik_db` sekiz oyunun yalnız BİRİNDE örnekleniyor (bibo-market);
    #     data/content taşıyan öteki altı oyun JSON'u kendi yükleyicisiyle
    #     okuyor (bibo-bash'te ayrı `content_db.gd`, kimisinde düz FileAccess).
    #   · aurora'da `icerik_db` hiç çağrılmıyor — "0 kayıt yükler" cümlesi bile
    #     fazla iyimser, yükleyici hiç koşmuyor.
    #   · aurora'nın içeriği KODDA ve oyuncuya ULAŞIYOR: 8 mod · 12 tema ·
    #     6 başarım · 5 dil. `tools/qa/icerik.py` onu zaten koddan sayıyor
    #     ve üç ölçütü de karşılıyor.
    #
    # Yani burada bir boşluk yok; yanlış bir not vardı. Yanlış not, gerçek
    # bir eksik kadar pahalıdır — birisi kapatmaya çalışır ve ilk günden ölü
    # bir JSON klasörü APK'ye girer.
    print("  data/content json sayısı (BİLGİ — eksiklik ölçütü DEĞİL):")
    for o in hedefler:
        n = veri_var_mi(o)
        im = "" if n else "   ← bu oyun içeriğini KODDA tutuyor (kusur değil)"
        print("    %-14s %d%s" % (o, n, im))

    if olu:
        print("\n  [motor] HİÇBİR OYUNDA ÇAĞRILMAYAN MODÜL: %s" % ", ".join(olu))
        print("  [motor] Bunlar kopyalanmış ama bağlanmamış — 'altyapı hazır'")
        print("  [motor]  görüntüsü ölçümle karşılanmıyor.")
    else:
        print("\n  [motor] her modülün en az bir oyunda çağrısı var")
    print("  [motor] NOT: bu araç 'çağrılıyor mu' der, 'iyi kullanılıyor mu' DEMEZ.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

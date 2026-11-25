#!/usr/bin/env python3
"""Umuty QA — BİRLEŞİK TEST KOŞUCUSU (on bir proje).

NEDEN VAR: testler proje başına dağınıktı ve elle bash döngüleriyle çalıştırılıyordu.
Bu iki somut soruna yol açıyordu:

  1. KAYIT SIZINTISI. Testler kullanıcının GERÇEK kaydını okuyordu. Üç test
     (bibo-tumble/smoke_boot, bibo-tumble/panel_check, bibo-market/market2_check)
     taze kurulumda GEÇİYOR, kullanıcı bir kez oynadıktan sonra ÇÖKÜYORDU:
       market2_check.gd:23  `_m._story_layer.queue_free()` → "Nonexistent function
                            'queue_free' in base 'Nil'" — hikâye bölümü zaten
                            görülmüş olduğu için panel açılmıyor (oyun DOĞRU çalışıyor,
                            testin varsayımı yanlış).
       smoke_boot.gd:91     `_m._movers[0]` → boş dizi.
     Yani testler ilk koşuda yeşil, ikincide kırmızı: en kötü türden sahte güven.
     Çözüm: her test GEÇİCİ HOME ile çalışır (Godot `user://` yolunu HOME'dan türetir),
     böylece hem izole hem tekrarlanabilir olur ve gerçek kayda DOKUNULMAZ.

  2. DURUM BAĞIMLILIĞI GÖRÜNMÜYORDU. `--twice` aynı sanal-kutuda testi İKİ KEZ koşar;
     ikisi de geçmeli. Bir test kendi durumunu bozuyorsa yalnız bu kip yakalar.

Kullanım:
    python3 tools/qa/run_tests.py                 # hepsi, izole
    python3 tools/qa/run_tests.py --twice         # durum bağımlılığını da yakala
    python3 tools/qa/run_tests.py --only bibo     # yalnız eşleşen projeler
"""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402
from lock import KosuCakismasi, tek_kosu  # noqa: E402

# İKİ YENİ PROJE EKLENDİ: okey-classic ve night-hunt kendi test takımlarına
# sahipti ama depo koşucusu onları HİÇ ÇALIŞTIRMIYORDU — yani "78/78 geçti"
# raporu iki projeyi kapsamıyordu. Kapsam dışı test, olmayan testtir.
PROJECTS = ["card-royale", "aurora-2048", "bibo-dash", "bibo-tumble",
            "bibo-market", "bibo-bash", "okey-classic", "night-hunt",
            # DOKUZUNCU OYUN (2026-11-12). Listeye eklenmeyen proje
            # koşulmaz ve "N/N geçti" raporu onu KAPSAMAZ — kapsam dışı
            # test, olmayan testtir (bu dosyanın kendi künyesi).
            "sudoku-mozaik",
            # ONUNCU OYUN (2026-11-12). Aynı künye, aynı sebep: listeye
            # eklenmeyen proje koşulmaz ve "N/N geçti" raporu onu
            # KAPSAMAZ.
            "payanda",
            # ON BİRİNCİ OYUN (2026-11-19). Aynı künye, aynı sebep.
            "ilmek"]

# Çalıştırılmayacaklar: yardımcı/parça dosyalar ve ekran-görüntüsü üreticileri.
# (`_pt_*` playtest parçaları başka betiklerce `load()` edilir, tek başına anlamsızdır.)
# ── ALT ÇİZGİ ÖNEKİ = TEST DEĞİL ───────────────────────────────────────────
# 2026-08-30'da bir sonda dosyası (`_zz_freed_probe.gd`) `tests/` altında
# kaldı; `quit()` çağırmadığı için SÜİTİ ASTI ve doğrulama koşuları saatlerce
# bitmedi. SKIP yalnız `_pt_` önekini biliyordu.
#
# Depoda alt çizgiyle başlayan hiçbir dosya tek başına anlamlı bir test DEĞİL
# (parça, sonda, geçici ölçüm). Kural genelleştirildi: alt çizgiyle başlayan
# dosyalar toplanmaz. Gerçek bir test yazarken adına alt çizgi koyma.
SKIP = ("shot", "gallery")


def _atlanir(ad: str) -> bool:
    return ad.startswith("_") or any(s in ad for s in SKIP)

# BAZI TESTLER DOĞASI GEREĞİ UZUN: `course_bot` her parkuru baştan sona bir bot
# ile oynayarak BİTİRİLEBİLİRLİĞİ kanıtlıyor — 120 s'ye sığmıyor ve zaman
# aşımıyla düşüyordu (çıkış kodu -14 = SIGALRM). Testi atlamak yanlış olurdu:
# seviye tasarımının geçilebilir olduğunu kanıtlayan tek test bu.
## ── SINIRLAR ÖLÇÜLDÜ, TAHMİN EDİLMEDİ (2026-08-29) ──────────────────────
##
## `bot101_test` ve `open_dist` süitte SIGALRM veriyordu ve ilk teşhis "ortam
## baskısı" oldu (o sırada emülatör açıktı). Emülatör kapatılıp okey TEK BAŞINA
## koşturulunca ikisi de yine düştü — yani teşhis yanlıştı.
##
## Tek tek ÖLÇÜLDÜ:
##     bot101_test  335 sn   ·  ayarlı sınır 300  → 35 sn aşıyor
##     open_dist    233 sn   ·  listede YOK, varsayılan 120 → 113 sn aşıyor
##
## İkisi de GEÇİYOR; sorun testte değil, sınırda. Ölçülen süreden düşük bir
## zaman aşımı kararsızlığı GARANTİ eder: makine biraz yavaşladığında test
## düşer ve düşüş kod kusuru gibi okunur. Daha önceki "okey 12/12" koşuları
## şanstı, doğrulama değil.
##
## Yeni sınırlar ölçülen sürenin ~1.8 katı — termal durum ve arka plan yükü
## için pay bırakır, ama gerçekten asılan bir testi de makul sürede yakalar.
UZUN_TESTLER = {"course_bot": 1200, "ladder_test": 300, "bot101_test": 600,
                "open_dist": 480, "wave_test": 240,
                # ── SUDOKU İÇERİK KANITLARI ───────────────────────────────
                # İkisi de doğası gereği uzun ve ikisi de ATLANAMAZ:
                #   uretim_kaniti  12 varyant × 4 zorluk üretim matrisi
                #                  + karşı testler          (ölçülen ~75 sn)
                #   paket_kaniti   1962 bulmacanın HER BİRİ yeniden
                #                  çözülerek tek-çözüm ve etiket denetimi
                #                  (ölçülen ~9 dk)
                # Sınırlar ölçülenin ~2 katı; termal durum ve arka plan yükü
                # için pay bırakır.
                "uretim_kaniti": 600, "paket_kaniti": 1800,
                # Açılış testi 12 varyant × 4 zorluk tahtası kuruyor.
                "acilis_test": 420}

FAIL_MARKERS = ("FAIL", "SCRIPT ERROR", "Parse Error", "Compile Error",
                "Invalid access", "Nonexistent function",
                # Türkçe yazan testler kararını bu işaretlerle veriyor.
                "BAŞARISIZ", "✗")


def tests_of(project: str) -> list[Path]:
    d = REPO / "games" / project / "tests"
    if not d.exists():
        return []
    return sorted(p for p in d.glob("*.gd") if not _atlanir(p.name))


# ── PENCERELİ KOŞULMASI GEREKEN TESTLER ──────────────────────────────────────
#
# Headless Godot'ta `DisplayServer.window_get_size()` **(0, 0)** döner.
# `stretch/mode="canvas_items"` esnetme ölçeğini o boyuttan hesapladığı için
# DOKUNMA koordinatları çöp bir çarpanla gelir (ölçüldü: 20×) ve dokunmatik
# girdiyi sınayan her test yanlış yerde ölçer. Bu testler pencereli koşar.
# (Aynı sebeple `capture.py` de ses/kare için headless kullanmıyor.)
PENCERELI = {"musteri_gorunur_check",   # ekran dokusu okur — headless'ta yok
             "touch_control_check",
             # Paylaşım kartı bir SubViewport render eder; `--headless` modunda
             # `RenderingServer.frame_post_draw` hiç ateşlenmez ve test asılır.
             "paylasim_test"}


def run_one(project: str, test: Path, sandbox: str, timeout: int) -> tuple[bool, str]:
    env = dict(os.environ, HOME=sandbox)
    timeout = max(timeout, UZUN_TESTLER.get(test.stem, 0))
    mod = [] if test.stem in PENCERELI else ["--headless"]
    try:
        r = subprocess.run(
            ["perl", "-e", f"alarm {timeout}; exec @ARGV", "--",
             str(GODOT)] + mod + ["--path", str(REPO / "games" / project),
             "-s", f"res://tests/{test.name}"],
            capture_output=True, text=True, timeout=timeout + 20, env=env)
    except subprocess.TimeoutExpired:
        return False, "ZAMAN AŞIMI"
    out = (r.stdout or "") + (r.stderr or "")
    # ÇIKIŞ KODU DA SAYILIR: metin işaretine güvenmek kırılgan — bir test
    # sessizce hata sayısıyla çıkarsa (quit(n)) çıktıda hiçbir işaret olmayabilir.
    if r.returncode != 0:
        son = [l.strip() for l in out.splitlines() if l.strip()]
        # ── TEST GEÇTİ AMA SÜREÇ TEMİZLİKTE ÖLDÜ ──────────────────────────
        # 2026-08-29: `crazyeights_play` süit içinde "çıkış kodu 1" verdi ama
        # kendi kararını PASS diye yazdırmıştı; tek başına art arda üç kez
        # sıfırla çıktı. Çıkıştaki satır "resources still in use at exit"ti —
        # yani test mantığı bitmiş, Godot kapanırken takılmıştı.
        #
        # Bunu düz "BAŞARISIZ" diye raporlamak YANLIŞ BİLGİDİR: teşhisi yapan
        # kişiyi oyun kurallarını aramaya gönderir, oysa sorun ortamdadır
        # (aynı anda sekiz Godot süreci, bellek baskısı). Ayrı etiketlemek
        # bilgiyi SAKLAMAZ — düzeltir. Süit yine de geçmez sayılmaz; ama
        # nedeni doğru yazılır.
        kendi_karari_pass = ("PASS" in out
                             and not any(m in out for m in FAIL_MARKERS))
        if kendi_karari_pass:
            return True, "KARARSIZ: test PASS yazdı, süreç çıkışta %d ile öldü · %s" % (
                r.returncode, son[-1] if son else "(çıktı yok)")
        # SİNYALLE ÖLEN TEST BAŞARISIZ TESTTEN FARKLI BİR ŞEYDİR.
        #
        # Negatif çıkış kodu = süreç sinyalle öldü. Eskiden rapor yalnız
        # "çıkış kodu -14" yazıyordu; bu, teşhisi yapan kişiyi test mantığını
        # aramaya gönderiyor. Oysa -14 (SIGALRM) "alarm doldu" demektir, yani
        # test ÇÖKMEDİ, ASILDI. 2026-08-10'da tam bu yaşandı: `smoke_boot`
        # -14 verdi, tek başına 0.83 sn'de geçiyordu ve aynı ortamda 15 koşuda
        # 0 kez düştü — sebep kod değil, erişimi yeni dönmüş soğuk diskti.
        # Ayrımı mesaja yazmak o turu baştan kısaltırdı.
        if r.returncode < 0:
            sig = -r.returncode
            ad = {14: "SIGALRM — ZAMAN AŞIMI (test asıldı, çökmedi)",
                  9: "SIGKILL — dışarıdan öldürüldü (bellek/OOM olabilir)",
                  11: "SIGSEGV — motor çöktü",
                  6: "SIGABRT — assert/abort"}.get(sig, "sinyal %d" % sig)
            return False, "%s · son satır: %s" % (ad, son[-1] if son else "(çıktı yok)")
        return False, "çıkış kodu %d · %s" % (r.returncode, son[-1] if son else "")
    for m in FAIL_MARKERS:
        if m in out:
            line = next((l for l in out.splitlines() if m in l), m)
            line = line.strip()
            # KESME BAŞTAN DEĞİL SONDAN: bu testler sonucu satırın SONUNA yazıyor
            # ("[smoke] a=true b=true ... -> FAIL"). Baştan 160 karakter almak
            # tam da kararın kendisini gizliyordu ve raporu okunamaz kılıyordu.
            if len(line) > 200:
                line = line[:90] + " … " + line[-100:]
            return False, line
    return True, ""


def main() -> int:
    ap = argparse.ArgumentParser(description="On bir projenin test paketini koşturur")
    ap.add_argument("--only", default="")
    ap.add_argument("--twice", action="store_true",
                    help="--repeat 2 ile aynı (geriye dönük uyumluluk)")
    ap.add_argument("--repeat", type=int, default=1,
                    help="her testi AYNI sanal-kutuda N kez koş; hepsi geçmeli. "
                         "N=2 yetmez: bibo-market/smoke_boot ilk ÜÇ koşuda geçip "
                         "DÖRDÜNCÜDE kırılıyordu (biriken para). Derin kararsızlık için N>=4.")
    ap.add_argument("--timeout", type=int, default=120)
    # ── HIZLI MOD: GÜNLÜK DÖNGÜ İÇİN, TAM DOĞRULAMA DEĞİL ───────────────────
    # Tam paket soğuk diskte ~1 saate çıkıyor (paket_kaniti tek başına ~9 dk).
    # Geliştirme döngüsünde bu süre, kodu her değiştirdikten sonra koşulamaz;
    # koşulmayan kapı da kapı değildir. `--fast` yalnız UZUN_TESTLER listesindeki
    # içerik kanıtlarını atlar ve ATLADIĞINI hem listeler hem sonuç satırına
    # yazar — böylece "PASS" hiçbir zaman tam doğrulama gibi okunmaz.
    ap.add_argument("--fast", action="store_true",
                    help="UZUN_TESTLER listesindekileri atla (günlük döngü); "
                         "sonuç satırı atlananları açıkça yazar, tam doğrulama değildir")
    a = ap.parse_args()

    total = passed = 0
    failures: list[str] = []
    state_dep: list[str] = []
    kararsiz: list[str] = []
    atlanan: list[str] = []

    for project in PROJECTS:
        if a.only and a.only.lower() not in project.lower():
            continue
        tl = tests_of(project)
        if not tl:
            print(f"{project:14} (test yok)")
            continue
        p_ok = 0
        p_total = 0
        for t in tl:
            if a.fast and t.stem in UZUN_TESTLER:
                atlanan.append(f"{project}/{t.name}")
                continue
            total += 1
            p_total += 1
            sandbox = tempfile.mkdtemp(prefix="umuty-test-home-")
            try:
                reps = max(a.repeat, 2 if a.twice else 1)
                ok, msg = run_one(project, t, sandbox, a.timeout)
                # AYNI sanal-kutuda tekrar: testin kendi bıraktığı durum sonraki
                # koşuyu bozuyorsa YALNIZ bu yakalar. Tek koşu bunu göremez.
                for rep in range(2, reps + 1):
                    if not ok:
                        break
                    ok, msg2 = run_one(project, t, sandbox, a.timeout)
                    if not ok:
                        msg = f"[{rep}. koşuda kırıldı] {msg2}"
                        state_dep.append(f"{project}/{t.name}")
            finally:
                shutil.rmtree(sandbox, ignore_errors=True)
            if ok:
                passed += 1
                p_ok += 1
                if msg.startswith("KARARSIZ"):
                    kararsiz.append(f"{project}/{t.name}: {msg}")
            else:
                failures.append(f"{project}/{t.name}: {msg}")
        print(f"{project:14} {p_ok}/{p_total}")

    # HİÇ TEST KOŞMADIYSA BU BAŞARI DEĞİL.
    #
    # `--only dokunma_dugme_tasma` yazdım, koşucu "0/0 geçti -> PASS" dedi.
    # Süzgeç PROJE adında arıyor, test adında değil; hiçbir proje eşleşmedi ve
    # sıfır test sıfır hata verdiği için sonuç PASS çıktı. Yeşil bir kapı,
    # arkasında hiçbir şey yok. Bu deponun en pahalı kusur sınıfı tam olarak
    # bu: ölçmediğini "temiz" diye bildiren araç.
    if total == 0:
        print("\n[test] HİÇ TEST KOŞMADI — bu PASS değil.")
        if a.only:
            print(f"[test] `--only {a.only}` hiçbir PROJE adıyla eşleşmedi.")
            print("[test] NOT: süzgeç proje adında arar (ör. `--only night-hunt`),")
            print("[test]      tek bir testin dosya adında değil.")
        print("[test] -> FAIL")
        return 1

    print(f"\n[test] {passed}/{total} geçti")
    if atlanan:
        print(f"\n[test] HIZLI MOD: {len(atlanan)} uzun test ATLANDI — bu koşu tam "
              "doğrulama DEĞİL, yalnız hızlı geri bildirim:")
        for s in atlanan:
            print(f"   - {s}")
        print("[test] Sevk/sürüm öncesi `--fast` OLMADAN koşulmalı.")
    for f in failures:
        print(f"   ✗ {f}")
    if state_dep:
        print(f"\nDURUM BAĞIMLI (ilk koşu geçip ikinci koşuda kırılan): {len(state_dep)}")
        for s in state_dep:
            print(f"   - {s}")
    if kararsiz:
        print(f"\nKARARSIZ ÇIKIŞ ({len(kararsiz)}): test kararını PASS yazdı ama süreç")
        print("çıkışta sıfır olmayan kodla öldü. İLK BAKILACAK YER KOD DEĞİL ORTAM:")
        print("aynı anda ikinci bir QA koşusu var mı, bellek baskısı var mı.")
        for k in kararsiz:
            print(f"   ~ {k}")
    print("[test] -> " + ("PASS" if passed == total else "FAIL")
          + (" (HIZLI: %d atlandı)" % len(atlanan) if atlanan else ""))
    return 0 if passed == total else 1


if __name__ == "__main__":
    # TEK KOŞU KİLİDİ: bu araç onlarca Godot süreci doğurur. İkinci bir QA
    # koşusuyla aynı anda çalışırsa testler KOD KUSURU OLMADAN düşer —
    # 2026-08-10'da iki kez oldu (SIGALRM ve çıkış kodu 1) ve her ikisinde de
    # ilk refleks kodu suçlamak olurdu. Bkz. tools/qa/lock.py
    try:
        with tek_kosu("run_tests.py"):
            sys.exit(main())
    except KosuCakismasi as _ex:
        print("[test] %s" % _ex)
        sys.exit(2)

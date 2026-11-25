#!/usr/bin/env python3
"""Umuty QA — YAKALAMA ÇEKİRDEĞİ.

Bir Godot sahnesini çalıştırıp GÖRÜNTÜ + SES yakalar. Tüm QA katmanları bunun üstüne kurulur.

Neden böyle: Godot'un Movie Maker'ı (`--write-movie x.avi`) tek AVI içine hem MJPEG video
hem PCM ses yazar (doğrulandı). Böylece "görme" (kareler) ve "duyma" (dalga formu) tek
çalıştırmadan elde edilir — üçüncü parti araca ya da buluta gerek yok.

KRİTİK: `--headless` KULLANILMAZ. Headless, ses sürücüsünü Dummy'ye çevirir ve sessiz
kayıt üretir; ayrıca kare de yazılmaz. Pencereli çalıştırma şart.

DİKKAT — bu araç PERFORMANS ÖLÇEMEZ: `--write-movie` sabit-fps çalışır, gerçek zamanlı
değildir. FPS/ısınma ölçümü ancak gerçek cihazda yapılır.

Kullanım:
    python3 tools/qa/capture.py --project games/card-royale --scene Klondike --seconds 4
"""

from __future__ import annotations

import argparse
import json
import os
import re
import pathlib
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
GODOT = Path.home() / ".local/bin/godot"
WORK = REPO / ".qa-work"          # geçici yakalama alanı (gitignore)
FPS = 30


class SahneYok(RuntimeError):
    """İstenen sahne projede yok — sessizce ana sahneye düşmek yasak.

    2026-11-25'te bulundu: `capture()` sahne dosyasını bulamayınca
    `scene_path = ""` yapıp ANA sahneyi açıyordu ve hiçbir uyarı basmıyordu.
    `audio.py` hedeflerindeki `Meteorfall` (yeniden adlandırılmış:
    `CanavarArenasi`) böylece ana sahneyi ölçtü ama rapora "Meteorfall" yazdı
    ve PASS verdi. Yanlış sahneyi doğru etiketle yeşil göstermek, ölçmemekten
    kötüdür; bu yüzden artık hata yükseltilir.
    """


@dataclass
class Capture:
    """Tek bir yakalamanın çıktıları."""
    scene: str
    frames: list[Path]
    audio: Path | None
    avi: Path

    @property
    def last_frame(self) -> Path | None:
        return self.frames[-1] if self.frames else None

    def frame_at(self, seconds: float) -> Path | None:
        idx = int(seconds * FPS)
        if 0 <= idx < len(self.frames):
            return self.frames[idx]
        return self.frames[-1] if self.frames else None


def _run(cmd: list[str], timeout: int) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)


def capture(project: str | Path, scene: str, seconds: float = 4.0,
            extract_frames: bool = True) -> Capture:
    """Sahneyi `seconds` kadar çalıştırıp kareleri ve sesi döndürür."""
    proj = (REPO / project) if not Path(project).is_absolute() else Path(project)
    out = WORK / f"{proj.name}__{scene}"
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)

    avi = out / "cap.avi"
    frames_n = max(2, int(seconds * FPS))
    scene_path = f"scenes/{scene}.tscn"
    if scene and not (proj / scene_path).exists():
        raise SahneYok(f"{proj.name}: sahne yok — {scene_path}")
    if not scene:
        # bibo projeleri tek sahneli ve yol farklı olabilir → ana sahne
        scene_path = ""

    cmd = [str(GODOT), "--path", str(proj)]
    if scene_path:
        cmd.append(scene_path)
    cmd += ["--write-movie", str(avi), "--fixed-fps", str(FPS),
            "--quit-after", str(frames_n)]
    # alarm ile sert üst sınır: bir oyun kilitlenirse tüm QA turu takılmasın
    _run(["perl", "-e", f"alarm {int(seconds * 12 + 45)}; exec @ARGV", "--"] + cmd,
         timeout=int(seconds * 12 + 60))

    if not avi.exists():
        return Capture(scene, [], None, avi)

    frames: list[Path] = []
    if extract_frames:
        fdir = out / "frames"
        fdir.mkdir(exist_ok=True)
        _run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(avi),
              str(fdir / "f%04d.png")], timeout=180)
        frames = sorted(fdir.glob("*.png"))

    audio = out / "audio.wav"
    r = _run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(avi),
              "-vn", "-ar", "22050", "-ac", "1", str(audio)], timeout=120)
    if r.returncode != 0 or not audio.exists():
        audio = None

    return Capture(scene, frames, audio, avi)


def _kayit_tohumla(proj: Path, sandbox: str, dil: str) -> None:
    """Kum havuzundaki `user://<oyun_id>.save` dosyasına dil tercihini yaz.

    Godot macOS'ta `user://` yolunu şuradan türetir:
        $HOME/Library/Application Support/Godot/app_userdata/<config/name>/
    `<oyun_id>` ise oyunun kendi `SaveBus.configure("<id>", ...)` çağrısından
    okunur — elle tutulan bir eşleme tablosu oyun eklenince sessizce eskir.
    İkisinden biri bulunamazsa hiçbir şey yazılmaz (eski davranış korunur).
    """
    pg = proj / "project.godot"
    if not pg.exists():
        return
    m = re.search(r'^config/name="([^"]+)"', pg.read_text(encoding="utf-8"), re.M)
    if not m:
        return
    oyun_id = ""
    for gd in sorted(proj.glob("scripts/**/*.gd")):
        mm = re.search(r'SaveBus\.configure\(\s*"([^"]+)"', gd.read_text(encoding="utf-8", errors="ignore"))
        if mm:
            oyun_id = mm.group(1)
            break
    if oyun_id == "":
        return
    hedef = (Path(sandbox) / "Library/Application Support/Godot/app_userdata"
             / m.group(1) / f"{oyun_id}.save")
    hedef.parent.mkdir(parents=True, exist_ok=True)
    hedef.write_text(json.dumps({"locale": dil}, indent="\t"), encoding="utf-8")


## Yakalama çözünürlüğü — projeden türetilir, EKRANDAN DEĞİL.
## Uzun kenar `AZAMI_KENAR`ı aşıyorsa oran korunarak küçültülür; aşmıyorsa
## proje boyu aynen kullanılır (sekiz oyunun tabanları bu yüzden geçerli
## kalıyor). Künyesi `shoot()` içinde.
AZAMI_KENAR = 1440


def _pinli_res(proj: Path) -> str:
    cfg = proj / "project.godot"
    if not cfg.is_file():
        return ""
    w = h = 0
    for satir in cfg.read_text(encoding="utf-8", errors="ignore").splitlines():
        if satir.startswith("window/size/viewport_width="):
            w = int(satir.split("=", 1)[1].strip())
        elif satir.startswith("window/size/viewport_height="):
            h = int(satir.split("=", 1)[1].strip())
    if w <= 0 or h <= 0:
        return ""
    uzun = max(w, h)
    if uzun <= AZAMI_KENAR:
        return f"{w}x{h}"
    # Oranı bozmadan küçült; iki piksele yuvarla (tek sayı bazı sürücülerde
    # bir piksel kayma üretiyor).
    k = AZAMI_KENAR / float(uzun)
    nw = int(round(w * k / 2.0)) * 2
    nh = int(round(h * k / 2.0)) * 2
    return f"{nw}x{nh}"


def shoot(project: str | Path, scene: str = "", out: Path | None = None,
          settle: int = 90, ekran: str = "") -> Path | None:
    """DETERMİNİSTİK tek kare (görsel regresyon için tercih edilen yol).

    Movie-maker yerine bunu kullan: ölçüldü ki hareketli sahnelerde movie-maker karelerinin
    koşular arası gürültüsü (~0.04) gerçek regresyon sinyaliyle (~0.045) aynı büyüklükte.
    Bu yol üç ayakla determinizm sağlar — sabit tohumlu yeniden dağıtım, donmuş zaman,
    durdurulmuş parçacıklar — ve ölçülen gürültüyü 0.0000'a indirir.
    """
    proj = (REPO / project) if not Path(project).is_absolute() else Path(project)
    if scene and not (proj / "scenes" / f"{scene}.tscn").exists():
        raise SahneYok(f"{proj.name}: sahne yok — scenes/{scene}.tscn")
    WORK.mkdir(parents=True, exist_ok=True)
    if out is None:
        out = WORK / f"{proj.name}__{scene or 'main'}__shot.png"
    out.unlink(missing_ok=True)
    kalintilari_sil()
    tmp = proj / "_qa_shoot.gd"
    shutil.copy(Path(__file__).resolve().parent / "shoot.gd", tmp)
    # KAYIT İZOLASYONU: Godot `user://` yolunu HOME altından türetir. Geçici bir HOME vererek
    # her yakalama TEMİZ kayıtla başlar ve kullanıcının GERÇEK kaydına DOKUNULMAZ.
    # Neden gerekli: kalıcı değerler ekrana sızıyor — ölçüldü ki VideoPoker'ın `vpoker_bank`'i
    # koşular arası değişince görsel fark 0.0662 çıkıyor (sahte regresyon).
    sandbox = tempfile.mkdtemp(prefix="umuty-qa-home-")
    # NH_SEED: night-hunt dünyasını SABİT kurar (bkz. games/night-hunt/scripts/main.gd).
    # Onsuz `_rng.randomize()` arazi/varil/düşman yerleşimini her koşuda değiştiriyor
    # ve görsel regresyon bunu gürültü sayıp sahne eşiğini 0.2573'e kalibre ediyordu —
    # o kadar yüksek eşik referansı işlevsiz kılar. Diğer oyunlar bu değişkeni okumaz.
    # QA_EKRAN: kodla kurulan ekranı (ayarlar/duraklat/sonuç/dükkân) açar.
    # Boşsa `shoot.gd` o bloğu hiç çalıştırmaz → mevcut 64 referans aynı kalır.
    # QA_GUN: TAKVİME BAĞLI EKRANLARI SABİTLER. Sudoku'nun salonu "GÜNÜN
    # MOZAİĞİ — <varyant>" yazıyor ve varyant günle dönüyor; referans
    # 2026-11-12'de kaydedilip 2026-11-19'da koşturulunca kendiliğinden
    # REGRESYON raporlandı. Zamana bağlı bir referans her hafta yalancı
    # alarm üretir ve bir süre sonra kimse bakmaz olur — referansın değeri
    # de orada biter. Oyunlar bu değişkeni yalnız QA yolunda okur.
    env = dict(os.environ, NH_SEED="20260810", QA_SCENE=scene, QA_OUT=str(out),
               QA_SETTLE=str(settle), QA_EKRAN=ekran, QA_GUN="20770",
               HOME=sandbox)
    # ── ÇÖZÜNÜRLÜK PİNLENİR: EKRANA BAĞLI OLAMAZ ─────────────────────────
    # ⚠ ÖLÇÜLDÜ (2026-11-19): payanda'nın dokuz tabanı TEK BİR KOŞUDA iki
    # farklı boyda kaydedildi — ilk yedisi 1080×1654, son ikisi 1080×1652.
    # Sebep: proje penceresi 1080×1920 istiyor, ekran o kadar uzun değil,
    # Godot pencereyi KULLANILABİLİR ALANA kırpıyor ve o alan koşu sırasında
    # değişebiliyor (menü çubuğu/Dock). İki piksellik boy farkı bütün
    # sahneleri kırmızıya çeviriyor ve referansı işlevsiz kılıyor.
    #
    # `QA_RES` ile 1080×1920 istemek ÇÖZMÜYOR: pencere yine kırpılıyor.
    # Çözüm, ekranın altında kalan bir boy seçmek. Oran KORUNUR; yalnız
    # ölçek düşer. Sekiz oyun zaten sığan boylarda (720×1280 · 1280×720)
    # ve onlara dokunulmuyor — tabanları geçerli kalıyor.
    res = _pinli_res(proj)
    if res:
        env["QA_RES"] = res
    # ── DİL: SÜRECİN KENDİ YERELİNDEN ──────────────────────────────────────
    # Dört bibo oyunu `Loc` autoload'ı kullanmıyor; kabuk kayıtta tercih yoksa
    # **işletim sisteminin dilini** okuyor (`OS.get_locale_language()`). Kum
    # havuzunda kayıt boş ve bu Mac Türkçe olduğu için QA_LANG ne olursa olsun
    # kareler Türkçe çıkıyordu — cihazda (İngilizce sistem) doğru çalışırken.
    # Süreç yerelini vermek, cihazdaki mekanizmanın AYNISIDIR; bu yüzden en
    # sadık yol budur. `Loc` kullanan dört oyun zaten QA_LANG'ı okuyor.
    _dil = env.get("QA_LANG", "")
    if _dil:
        _bolge = {"tr": "TR", "en": "US", "de": "DE", "es": "ES", "fr": "FR"}.get(_dil, "US")
        env["LANG"] = f"{_dil}_{_bolge}.UTF-8"
        env["LANGUAGE"] = _dil
        env["LC_ALL"] = f"{_dil}_{_bolge}.UTF-8"
        # ── VE KAYIT DOSYASINA DA — SÜREÇ YERELİ TEK BAŞINA YETMİYOR ───────
        #
        # ÖLÇÜLDÜ (2026-09-25): `QA_LANG=es` ile alınan bibo-dash karesi baştan
        # sona TÜRKÇE çıktı. Yukarıdaki yerel değişkenleri ve `shoot.gd`in
        # `SaveBus.set_value("locale", dil)` çağrısı VARKEN. İkisi de etkisiz:
        #
        #   · macOS'ta Godot `OS.get_locale_language()` için POSIX `LANG`ı
        #     değil sistem tercihini okur; LC_ALL hiçbir şey değiştirmez.
        #   · `shoot.gd` kaydı sahneden ÖNCE yazıyor, ama oyun `_ready`inde
        #     `SaveBus.configure("bibo_dash", {...})` çağırıyor ve o da
        #     `_game_id != game_id` olduğu için `load_state()` ile `_state`i
        #     BAŞTAN kuruyor — yazdığımız "locale" o anda siliniyor.
        #
        # Sadık yol: oyuncu dili seçmiş gibi KAYIT DOSYASINI önceden yaz.
        # `configure()` dosyayı okuyup varsayılanların üstüne bindirir, yani
        # değer artık hayatta kalır. Kum havuzu HOME olduğu için gerçek kayda
        # dokunulmaz.
        _kayit_tohumla(proj, sandbox, _dil)
    try:
        for attempt in range(2):          # yoğun turlarda tek deneme zaman aşımına düşebiliyor
            subprocess.run(
                ["perl", "-e", "alarm 150; exec @ARGV", "--",
                 str(GODOT), "--path", str(proj), "-s", "res://_qa_shoot.gd",
                 "--fixed-fps", str(FPS)],
                capture_output=True, text=True, timeout=200, env=env)
            if out.exists():
                break
    except subprocess.TimeoutExpired:
        pass
    finally:
        tmp.unlink(missing_ok=True)
        shutil.rmtree(sandbox, ignore_errors=True)
    return out if out.exists() else None


def kalintilari_sil() -> int:
    """Önceki koşumdan kalan QA sondalarını süpür.

    `capture()` sondayı `finally` ile siliyor — ama `finally` SERT ÖLDÜRMEDE
    çalışmaz. 2026-09-26'da disk dolunca `visual.py` ENOSPC ile öldü ve
    `games/card-royale/_qa_shoot.gd` proje kökünde kaldı. Kapı bunu yakaladı
    (`all_resources` ile APK'ye girerdi) ama kapı SON savunma hattı olmalı,
    ilk değil. Artık her yakalama öncesi süpürülüyor.
    """
    n = 0
    for kalinti in sorted((REPO / "games").glob("*/_qa_shoot.gd")):
        kalinti.unlink(missing_ok=True)
        pathlib.Path(str(kalinti) + ".uid").unlink(missing_ok=True)
        n += 1
    return n


def cleanup() -> None:
    kalintilari_sil()
    if WORK.exists():
        shutil.rmtree(WORK)


def main() -> int:
    ap = argparse.ArgumentParser(description="Godot sahnesinden görüntü+ses yakala")
    ap.add_argument("--project", required=True)
    ap.add_argument("--scene", default="")
    ap.add_argument("--seconds", type=float, default=4.0)
    a = ap.parse_args()

    cap = capture(a.project, a.scene, a.seconds)
    print(f"sahne      : {cap.scene or '(ana sahne)'}")
    print(f"kare       : {len(cap.frames)}")
    print(f"ses        : {cap.audio if cap.audio else 'YOK'}")
    print(f"son kare   : {cap.last_frame if cap.last_frame else 'YOK'}")
    return 0 if cap.frames else 1


if __name__ == "__main__":
    sys.exit(main())

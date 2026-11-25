#!/usr/bin/env python3
"""Umuty QA — KATMAN 1: GÖRSEL REGRESYON.

Her sahnenin referans (baseline) karesini saklar; sonraki koşularda yeniden yakalayıp
piksel farkını ölçer. Eşiği aşan fark = görsel regresyon.

NEDEN GEREKLİ: bu projedeki TÜM görsel hatalar (üst üste binen kartlar, kesik köşe indeksi,
karttan taşan guilloche deseni, kart bırakma alanına binen ⚙ düğmesi, kart dışına taşan
açıklama metni) yalnız GÖZLE yakalandı — hiçbir test görmedi. Bu katman o boşluğu kapatır.

ÖLÇÜLMÜŞ HASSASİYET (ImageMagick RMSE, 720×1280):
    aynı görüntü ................ 0.000
    40×40'lık tek leke .......... 0.028   ← yakalanması gereken en küçük sinyal
    tamamen farklı ekran ........ 0.334
Varsayılan eşik 0.010: kenar-yumuşatma gürültüsünü eler, gerçek bozulmayı yakalar.

DİKKAT — belirsizlik (nondeterminizm): parçacıklar, nabız animasyonları ve rastgele
dağıtımlar kareler arasında küçük farklar üretir. Bu yüzden karşılaştırma SABİT bir
kareden (varsayılan: yakalamanın son karesi) yapılır ve tohum sabitlenmiş sahneler tercih
edilir. Eşik bu gürültünün üstünde tutulmuştur.

Kullanım:
    python3 tools/qa/visual.py --record        # referansları oluştur/güncelle
    python3 tools/qa/visual.py                 # karşılaştır (CI kipi)
    python3 tools/qa/visual.py --only Klondike
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import REPO, WORK, cleanup, shoot, SahneYok  # noqa: E402

BASE = REPO / "docs/qa/baselines"
DIFFS = REPO / "docs/qa/diffs"
CALIB = REPO / "docs/qa/baselines/_thresholds.json"

## ── ANİMASYONLU KARAKTER + YENİDEN İÇE AKTARMA = REFERANS BAYATLAR ────────
##
## ÖLÇÜLDÜ (2026-11-08). Üç sahne (`bibo-dash__main`, `bibo-tumble__main`,
## `bibo-market__main`) referanstan 0.0124-0.0390 saptı ve fark TAMAMEN
## karakterin ADIM FAZINDAYDI — yol, ışık, arayüz birebir aynı.
##
## İlk teşhis "oynaklık" oldu ve YANLIŞTI: aynı sahne arka arkaya BEŞ kez
## çekildiğinde ikili farkların hepsi 0.0000. Yani render deterministik.
##
## Gerçek sebep: `shoot.gd` KARE sayarak bekliyor (`_settle = 90`) ve sonra
## `Engine.time_scale = 0` ile donduruyor. Fizik adımları kareden bağımsız
## biriktiği için donma anındaki poz, VARLIK YÜKLEME SÜRESİNE bağlı. Müzik
## işinden sonra altı oyunda `--import` koşturuldu; içe aktarma durumu
## değişince yükleme süresi de değişti ve poz bir kademe kaydı.
##
## Yani: oturum içinde deterministik, içe aktarma sonrası farklı. Eşik
## oynatmak YANLIŞ olurdu (gerçek bozulmayı da gizler); doğru hamle etkilenen
## sahneyi YENİDEN KAYDETMEK.
##
## ⚠ Bir sonraki toplu `--import`tan sonra bu üç sahne yine kırmızı yanarsa
## ÖNCE fark görüntüsüne bak: kırmızı yalnız karakterin üstündeyse sebep
## budur, kod değil. Kalıcı çözüm `shoot.gd`de dondurmadan önce bütün
## `AnimationPlayer`ları sabit bir zamana SEEK etmek olurdu — 73 sahnenin
## tamamını yeniden kaydetmeyi gerektirir, bu yüzden bugün yapılmadı.

THRESHOLD = 0.010          # kalibrasyon yoksa kullanılan taban
MEDIAN_FRAMES = 0          # 0 = TÜM kareler (animasyon periyodunu tam kapsar)

# ÖLÇÜLEN GERÇEK: tek global eşik ÇALIŞMAZ. Aynı sahnenin ardışık iki yakalaması arasındaki
# fark sahneye göre uçurum kadar değişiyor:
#   TEK KARE ile:  Klondike 0.0000 · Main 0.0013 · Meteorfall 0.0634
#   → Meteorfall'ın gürültüsü, yakalamak istediğimiz gerçek regresyondan (0.013) BÜYÜKTÜ.
# ÇÖZÜMÜN ÖLÇÜLEN ETKİSİ: 4 saniyelik yakalama + TÜM karelerin medyanı ile Meteorfall'da
# gürültü 0.0000'a düştü. 3 saniye YETMİYOR — giriş animasyonları hâlâ akıyor ve iki
# yakalama arasında 0.044 fark üretiyor. Bu yüzden varsayılan süre 4 sn.
# İKİ KATMANLI ÇÖZÜM:
#   1) MEDYAN KARE — yakalamanın son N karesinin piksel-bazlı medyanı alınır; parçacık ve
#      nabız gibi zamanla değişen öğeler elenir, sabit yerleşim kalır.
#   2) SAHNE-BAŞINA KALİBRE EŞİK — --record sırasında o sahnenin gerçek gürültüsü ölçülür,
#      eşik = max(taban, gürültü × 3) olarak kaydedilir.

# Kapsanan sahneler: proje → sahne listesi ("" = ana sahne)
TARGETS: dict[str, list[str]] = {
    # card-royale'e "Main#kunye" 2026-11-11'de eklendi: MIT/OFL/CC0 atıfları
    # ve KVKK veri sorumlusu bilgisi orada duruyor ve tabanı YOKTU.
    "games/card-royale": [
        "Main", "Klondike", "FreeCell", "Spider", "Pyramid", "TriPeaks", "Golf",
        "Yukon", "FortyThieves", "Canfield", "Scorpion", "Memory", "Pairs",
        "AsYukari", "KusatilmisKale", "GuzelLucie", "Bosluklar",
        "Budala", "Scopa", "Krible", "Kanasta",
        "Match3", "TripleMatch", "Hearts", "Spades", "Euchre", "Pisti", "Batak",
        "King", "Yaniv", "Casino", "GinRummy", "Rummy500", "KuleTirmanisi", "CantaZindani",
        "GolgeHirsizi", "GoktasiSeferi", "RogueAdv", "IndiesLies", "Pirates", "Ccg",
        "SiraDuellosu", "CanavarArenasi", "DiyarBuyuculeri", "EnerjiUstalari", "GizemYolu", "DungeonCards",
        "Guardians", "Blackjack", "VideoPoker", "Holdem", "Baccarat", "War",
        "CrazyEights", "RenkKacisi", "SiraYigini", "OnAsama",
        "Main#ayarlar", "Main#kunye",
        # ⚠ "#kumar" 2026-11-21'de EKLENDİ ve hemen bir kusur çıkardı.
        # Kumar uyarısı perdesi tam ekran MOR çiziliyordu: scrim rengi
        # tanımsız bir palet rolünden (`"perde"`) geliyor, `Palet.al()`
        # tanımsız rolde `Color.MAGENTA` döndürüyordu. Hiçbir kapı
        # göremedi çünkü bu perdenin tabanı YOKTU ve kancası da yoktu.
        # Panelde "gerçek para yok" YASAL uyarısı duruyor — tabansız
        # bırakmak kozmetik bir eksik değil.
        "Main#kumar",
    ],
    # "#kunye" 2026-11-11'de EKLENDİ. Kanca 2026-10-31'de yazılmıştı ama
    # hedef listesine hiç girmemişti — yani kanca VAR, KAPI YOKTU. Taban
    # alınınca kusur hemen çıktı: künye metni panelden taşıyor, KAPAT düğmesi
    # Godot MIT atıf satırının üstünden geçiyordu (bkz. aurora main.gd künyesi).
    # ⚠ ÜÇ EKRAN EKLENDİ (2026-11-22). `tools/qa/ekranlar.py` oyunun kendi
    # kancasıyla bu listeyi karşılaştırdı: `bitis` (her oyunun bittiği
    # kaplama — dört ayrı metinle), `kip` (kip seçici) ve `tema` (tema +
    # DİL düğmesi) tabansızdı. Hepsi KODLA kuruluyor, yani `QA_SCENE` ile
    # yüklenemez; kanca olmadan hiçbir kapı göremez.
    "games/aurora-2048": ["", "#ayarlar", "#kunye", "#bitis", "#kip", "#tema"],
    # ── EKRAN HEDEFLERİ (2026-10-31 · duraklat 2026-11-11) ────────────────
    # DÖRT BİBO OYUNUNUN `durakla` KANCASI DA KAPSAM DIŞIYDI. Kancayı yazmak
    # kapıyı kurmaz; hedef listesine eklenmeyen ekranın tabanı YOKTUR ve
    # tabansız ekranda ne olduğu BİLİNMEZ ("kapı yeşil" demek değildir).
    # "#ayarlar" gibi kalemler kodla kurulan ekranı açar (bkz. `_ayir`).
    # BURAYA YALNIZ KANCASI YAZILMIŞ OYUN EKLENİR: kanca yoksa `shoot.gd`
    # çıkış kodu 3 verir ve hedef "YAKALANAMADI" olur — listeye umut yazmak
    # kapıyı kırmızıya boyar, bilgi vermez.
    "games/bibo-dash": ["", "#ayarlar", "#durakla", "#kunye", "#bitis",],
    "games/bibo-tumble": ["", "#ayarlar", "#durakla", "#kunye"],
    "games/bibo-market": ["", "#ayarlar", "#durakla", "#kunye"],
    "games/bibo-bash": ["", "#ayarlar", "#durakla", "#kunye", "#bitis",],
    # SONRADAN EKLENDİ (2026-08-10): bu iki oyun depoya bu listeden SONRA
    # geldi ve görsel regresyon kapsamının tamamen dışında kalmıştı —
    # `docs/qa/baselines/` altında referansları hiç yoktu. Sekiz oyunun
    # ikisi hiç korunmuyordu ve bunu kimse fark etmemişti çünkü araç
    # yalnız kendi listesini sayıyor, eksik olanı bildirmiyor.
    "games/okey-classic": ["", "#ayarlar", "#durakla", "#kunye"],
    "games/night-hunt": ["", "#ayarlar", "#donatim", "#bitis",],
    # ── DOKUZUNCU OYUN (2026-11-12) ───────────────────────────────────────
    # ON İKİ TAHTA AYRI AYRI KORUNUYOR, ve bu bir tercih değil zorunluluk:
    # bu oyunun vaadi "her varyant FARKLI görünür". Tek bir ana kare o vaadi
    # koruyamaz — jigsaw bölgeleri, killer kafesleri, termometre boruları,
    # sandviç oluğu ve 16×16 ızgarası BİRBİRİNDEN BAĞIMSIZ çizim yollarıdır
    # ve biri bozulurken ötekiler yeşil kalır. (Nitekim sandviç ipuçları
    # plakanın dışına düşüp görünmez olmuştu ve bunu ancak KAREYE BAKINCA
    # gördüm; o kusur tek bir "main" referansıyla hiç yakalanamazdı.)
    "games/sudoku-mozaik": [
        "", "#ayarlar", "#kunye", "#durakla", "#bitis",
        "#tahta_klasik", "#tahta_jigsaw", "#tahta_kosegen", "#tahta_killer",
        "#tahta_sandvic", "#tahta_hiper", "#tahta_cifttek", "#tahta_ardisik",
        "#tahta_termo", "#tahta_merkez", "#tahta_mini", "#tahta_dev",
    ],
    # ── ilmek (2026-11-19) ────────────────────────────────────────────────
    # On birinci oyun. "#tikali" AYRI bir sahne ve bu bir tasarım kararı:
    # oyunun TEK CÜMLESİ "dolu bir sıra üç ipliği de taşımıyorsa gitmez"
    # ve o durumun görsel karşılığı (eksik ipliğin renginde nabız atan hat)
    # yalnız orada çiziliyor. Boş tahtaya bakan bir referans oyunun
    # kuralını HİÇ görmez.
    # ── GENİŞLETİLDİ (2026-11-19) ─────────────────────────────────────────
    # İlk kayıtta yalnız iki sahne vardı çünkü oyunda yalnız iki ekran
    # vardı. Salon · günlük · dört perde eklendi; ÖLÇÜLMEYEN EKRAN, OLMAYAN
    # EKRAN GİBİDİR — payanda'nın altı sahnesi de aynı gerekçeyle listede.
    # "#gunluk" ayrı: tarih yazısı ve tohum FARKLI bir çizim yolu
    # (`QA_GUN` ile sabitleniyor, yoksa referans her gün kırmızıya döner).
    "games/ilmek": [
        "#salon", "#oyun", "#tikali", "#gunluk",
        "#secim", "#bolum", "#bolum_bitti",
        "#ayarlar", "#kunye", "#durakla", "#bitis",
    ],
    # ── payanda (2026-11-12) ──────────────────────────────────────────────
    # Onuncu oyun. Altı sahne: menü · boş tahta · kurulmuş kule · üç perde.
    # "#kule" AYRI bir sahne çünkü boş tahta ile on üç katlı kule
    # BİRBİRİNDEN BAĞIMSIZ çizim yollarıdır: kamera kaydırması, ekran dışı
    # kat atlama, pencere deseni ve işlev rozetleri yalnız dolu kulede
    # çalışır. Yalnız boş tahtaya bakan bir referans bunların hiçbirini
    # görmez.
    # ⚠ İKİ EKRAN TABANSIZDI (bulundu 2026-11-20, `tools/qa/ekranlar.py`
    # oyunun kendi `qa_ekran()` kancasını bu listeyle karşılaştırarak).
    # `kule_tam` ve `oyun` oyunda VAR ama hiç yakalanmıyordu — yani o iki
    # çizim yolunda bir gerileme olsa hiçbir kapı görmezdi. "Ölçülmedi"
    # ile "temiz" aynı sessizliği üretiyor (`umuty-kapsam-sozlugu`).
    "games/payanda": [
        "#salon", "", "#oyun", "#kule", "#kule_tam", "#hedef", "#gunluk",
        "#ayarlar", "#kunye", "#durakla", "#bitis",
    ],
}


def median_frame(frames: list[Path], out: Path, n: int = MEDIAN_FRAMES) -> Path | None:
    """Karelerin piksel-bazlı MEDYANI (n=0 → hepsi). Parçacık/nabız gürültüsünü eler."""
    import numpy as np
    from PIL import Image
    use = frames if (n <= 0 or len(frames) <= n) else frames[-n:]
    if not use:
        return None
    stack = np.stack([np.asarray(Image.open(f).convert("RGB"), dtype=np.uint8) for f in use])
    med = np.median(stack, axis=0).astype(np.uint8)
    Image.fromarray(med).save(out)
    return out


def rmse(a: Path, b: Path, diff_out: Path | None = None) -> float | None:
    """İki görüntünün normalize RMSE farkı (0 = özdeş). Boyut farklıysa None."""
    args = ["compare", "-metric", "RMSE", str(a), str(b),
            str(diff_out) if diff_out else "null:"]
    r = subprocess.run(args, capture_output=True, text=True, timeout=120)
    out = (r.stderr or r.stdout).strip()
    if "(" not in out:
        return None
    try:
        return float(out.split("(")[1].split(")")[0])
    except (IndexError, ValueError):
        return None


## ── HEDEF BİÇİMİ: "sahne" ya da "sahne#ekran" ──────────────────────────────
##
## 2026-10-31'de eklendi. O güne kadar 64 referansın 57'si tek oyunun
## (card-royale) masalarıydı, 7'si yedi oyunun TEK ana karesiydi ve
## **ayarlar · duraklat · sonuç · dükkân ekranlarının tabanı sekiz oyunun
## sekizinde de YOKTU.** O dört ekran sınıfı tamamen korumasızdı.
##
## Bu ekranlar `.tscn` değil, kodla kuruluyor; `QA_SCENE` ile yüklenemezler.
## `shoot.gd` artık `QA_EKRAN` ile oyunun `qa_ekran(ad)` yöntemini çağırıyor
## (`qa_play`/`qa_dismiss` ile aynı "yöntem varlığına göre ara" deseni).
##
## "#" OLMAYAN HEDEFLER BİREBİR ESKİSİ GİBİ DAVRANIR — 64 referansın anahtarı
## değişmez, yoksa hepsi bir kerede "regresyon" derdi.
def _ayir(hedef: str) -> tuple[str, str]:
    """ "Main#ayarlar" → ("Main", "ayarlar") · "Main" → ("Main", "") """
    if "#" in hedef:
        sahne, _, ekran = hedef.partition("#")
        return sahne, ekran
    return hedef, ""


def key_of(project: str, scene: str) -> str:
    sahne, ekran = _ayir(scene)
    taban = f"{Path(project).name}__{sahne or 'main'}"
    return f"{taban}__{ekran}" if ekran else taban


def run(record: bool, only: str, threshold: float, seconds: float = 4.0, limit: int = 0) -> int:
    import json
    BASE.mkdir(parents=True, exist_ok=True)
    DIFFS.mkdir(parents=True, exist_ok=True)
    calib: dict[str, float] = {}
    if CALIB.exists():
        calib = json.loads(CALIB.read_text())
    rows: list[tuple[str, str, float | None]] = []

    for project, scenes in TARGETS.items():
        for scene in scenes:
            k = key_of(project, scene)
            if only and only.lower() not in k.lower():
                continue
            if limit and (BASE / f"{k}.png").exists():
                continue                      # parçalı kayıt: mevcutları atla
            if limit and len([r for r in rows if r[1].startswith("REFERANS")]) >= limit:
                break
            WORK.mkdir(parents=True, exist_ok=True)
            _sahne, _ekran = _ayir(scene)
            try:
                shot = shoot(project, _sahne, WORK / f"{k}__shot1.png", ekran=_ekran)
            except SahneYok as exc:
                rows.append((k, "SAHNE YOK", None))
                print(f"   SAHNE YOK        {k}  ({exc})")
                continue
            if shot is None:
                rows.append((k, "YAKALANAMADI", None))
                continue
            ref = BASE / f"{k}.png"
            if record or not ref.exists():
                # ── KALİBRASYON ÜÇ YAKALAMAYLA ─────────────────────────────
                #
                # İKİ yakalama yetmiyordu. Ölçüldü (2026-08-31, Klondike):
                # kareler iki kararlı durum arasında HER KOŞUDA GİDİP GELİYOR
                # ve fark tam olarak HUD'un süre satırında (318×24 px kutu):
                #     koşu4 ↔ koşu5 = 0.0276 · koşu5 ↔ koşu6 = 0.0276
                #     koşu4 ↔ referans = 0.0000
                # İki yakalama aynı duruma denk gelirse gürültü 0 ölçülüyor,
                # eşik tabana (0.0100) iniyor ve sonraki koşuların YARISI
                # "regresyon" diyor. Farklı duruma denk gelirse eşik 0.08
                # oluyor ve gerçek kusuru da kaçırıyor. Yani eşik, kayıt
                # anındaki YAZI TURASINA bağlıydı.
                #
                # Üç yakalamanın en büyük ikili farkı, iki durumlu bir sahnede
                # her iki durumu da görmüş olmayı garanti eder.
                sayac = [shoot(project, _sahne, WORK / f"{k}__shot{i}.png", ekran=_ekran)
                         for i in (2, 3)]
                noise = 0.0
                onceki = shot
                for s2 in sayac:
                    if s2:
                        nd = rmse(onceki, s2)
                        if nd is not None:
                            noise = max(noise, nd)
                        nd2 = rmse(shot, s2)
                        if nd2 is not None:
                            noise = max(noise, nd2)
                        onceki = s2
                calib[k] = round(max(threshold, noise * 3.0), 4)
                shutil.copy(shot, ref)
                rows.append((k, f"REFERANS+EŞİK({calib[k]:.4f})", noise))
                continue
            d = rmse(ref, shot, DIFFS / f"{k}.png")
            thr = calib.get(k, threshold)
            if d is None:
                rows.append((k, "BOYUT DEĞİŞTİ", None))
            elif d > thr:
                rows.append((k, "REGRESYON", d))
            else:
                rows.append((k, "ok", d))

    if not rows:
        # 2026-11-25'te bulundu: eşleşmeyen `--only` boş liste bırakıyor ve araç
        # PASS veriyordu; üstelik kalibrasyon dosyasını yine de yazıyordu. Ölçüm
        # yoksa başarı da yoktur, yan etki de olmaz.
        cleanup()
        print(f"\n[görsel] sahne=0 sorunlu=0 (filtre hiçbir hedefle eşleşmedi: --only {only!r})")
        print("[görsel] -> FAIL")
        return 1

    CALIB.write_text(json.dumps(calib, indent=1, sort_keys=True))
    cleanup()
    bad = [r for r in rows if r[1] in ("REGRESYON", "BOYUT DEĞİŞTİ", "YAKALANAMADI", "SAHNE YOK")]
    print(f"\n[görsel] sahne={len(rows)} sorunlu={len(bad)} (sahne-başına kalibre eşik)")
    for k, st, d in rows:
        if st != "ok":
            print(f"   {st:16} {k}" + (f"  fark={d:.4f}" if d is not None else ""))
    print("[görsel] -> " + ("PASS" if not bad else "FAIL"))
    return 0 if not bad else 1


from lock import KosuCakismasi, tek_kosu  # noqa: E402


def main() -> int:
    ap = argparse.ArgumentParser(description="Görsel regresyon testi")
    ap.add_argument("--record", action="store_true", help="referansları (yeniden) yaz")
    ap.add_argument("--only", default="", help="yalnız eşleşen sahneler")
    ap.add_argument("--threshold", type=float, default=THRESHOLD)
    ap.add_argument("--seconds", type=float, default=4.0)   # <4sn: giriş animasyonları oturmuyor
    ap.add_argument("--limit", type=int, default=0, help="en fazla N sahne (parçalı koşu)")
    a = ap.parse_args()
    # TEK KOŞU KİLİDİ: bu araç onlarca Godot süreci doğurur. İkinci bir QA
    # koşusuyla aynı anda çalışırsa testler KOD KUSURU OLMADAN düşer
    # (2026-08-10'da iki kez yaşandı). Bkz. tools/qa/lock.py
    try:
        with tek_kosu("visual.py"):
            return run(a.record, a.only, a.threshold, a.seconds, a.limit)
    except KosuCakismasi as ex:
        print("[görsel] %s" % ex)
        return 2


if __name__ == "__main__":
    sys.exit(main())

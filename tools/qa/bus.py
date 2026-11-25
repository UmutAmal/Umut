#!/usr/bin/env python3
"""SES BUS DÜZENİ ÜRETİCİ — kategori yüksekliğini dosya değil MİKS düzeltir.

NEDEN VAR
=========
2026-10-21 ölçümü: card-royale'de kategoriler arası **12,1 LU** yayılım var
(casino −23,2 · jingles −11,1). Oyuncu bir UI sesinden jingle'a geçtiğinde ses
patlıyor.

İlk teşhisim yanlıştı: "dosyalar normalize edilmemiş" dedim. Değiller —
`tools/qa/ses_olcum.py` 1404 dosyada "0 bütçe dışı" diyor ve **haklı**.
Kuralı şu: bir dosya ancak YÜKSELECEK YERİ VARSA kısık sayılır. Ölçtüm:
25 casino dosyasının **24'ü −1 dBTP tavanına 0,3 dB'den yakın** ama hedefin
8 LU altında. Transient ağırlıklı kart sesleri — bütün enerji keskin bir
tıkta, tepe tavanda ama bütünleşik yükseklik düşük. Bunları dosya düzeyinde
yükseltmek ~8 LU limitleme ister ve tıkın net hissini veren transienti ezer.

**Yani dosya katmanı doğru çalışıyor; eksik olan MİKS katmanı.**
Bus kazancı transienti ezmeden tüm kategoriyi yükseltir; tavanı Master'daki
tek limiter korur. Depoda `default_bus_layout.tres` HİÇ YOK (8 oyunda 0) ve
her oyun çalışma anında yalnız iki bus kuruyor (Master, SFX/Music).

NE ÜRETİR
=========
Master → Muzik · Ambiyans · SFX · UI · Jingle · Vox
  · Master'da AudioEffectLimiter (tavan −1 dBTP)
  · Muzik'te AudioEffectCompressor, sidechain = SFX  (ducking)
  · Her bus'ın volume_db'si ÖLÇÜLEN kategori yüksekliğinden hesaplanır

KULLANIM
========
    python3 tools/qa/bus.py bibo-market            # öneri
    python3 tools/qa/bus.py bibo-market --yaz      # default_bus_layout.tres
    python3 tools/qa/bus.py --kapi                 # tüm oyunlar: yayılım
"""
from __future__ import annotations

import importlib.util
import pathlib
import re
import statistics
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
_spec = importlib.util.spec_from_file_location("so", KOK / "tools" / "qa" / "ses_olcum.py")
so = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(so)

# Bus adı → (hedef LUFS, klasör anahtarları)
# ⚠ BUS ADLARI KODLA UYUŞMALI. `game_shell.ensure_buses()` "Music" ve "SFX"
# arıyor ve bulamazsa YENİSİNİ EKLİYOR. İlk sürümde bus adı "Muzik" yazılmıştı
# ve bu yinelenen bir "Music" bus'ı doğuruyordu — düzen yüklenir, kod ikinci
# bir bus açar, ses hangisine gittiği belirsiz kalırdı.
BUSLAR = [
    ("Music",    -16.0, ("music", "muzik")),
    ("Ambiyans", -22.0, ("ambien", "amb")),
    ("Jingle",   -12.0, ("jingle",)),
    ("UI",       -15.0, ("ui",)),
    ("Vox",      -14.0, ("vox", "voice", "konusma")),
    ("SFX",      -15.0, ()),          # kalan her şey
]
AZAMI_TRIM = 9.0      # bus kazancı bundan fazlaysa kaynak gerçekten bozuktur
ORNEK = 14            # kategori başına örneklenecek dosya


# AÇIK GEÇERSİZ KILMA — ad kuralının göremediği dosyalar.
# Kural "klasör adı" ya da "ad_ öneki" arar; 1404 dosyanın 1403'ünde doğru.
# `gece_ortam.ogg` night-hunt'ın SÜREKLİ ortam katmanı ama adı ne bir klasörle
# ne de bir önekle işaretli (Türkçe "ortam" sona gelmiş). Kodu okumadan
# anlaşılmıyor: `audio.gd` onu havuzun DIŞINDA, kendi oynatıcısında, gece
# ilerledikçe -34→-13 dB rampalanan tek akış olarak tutuyor — tanımı gereği
# ambiyans. Dosyayı yeniden adlandırmak yerine burada işaretliyoruz; yeniden
# adlandırma .import yenilemesi gerektirir ve yol dizgisi kodda geçiyor.
ACIK = {
    "gece_ortam.ogg": "Ambiyans",
}


def bus_of(p: pathlib.Path) -> str:
    """Dosyanın gideceği bus. Oyun içi yola göre — MUTLAK yola göre değil.

    ⚠ GİZLİ KIRILGANLIK (2026-10-23 kapatıldı): eşleşme `str(p)` üzerinde
    yapılıyordu, yani deponun diskteki tam yolu da taranıyordu. Depo bir gün
    `/Users/x/music/...` gibi bir dizine taşınsaydı `"/music" in s` HER dosya
    için doğru olur ve 492 sesin tamamı Music bus'ına giderdi — sessizce,
    hatasız. Godot tarafı `res://` ile başlayan yolu gördüğü için bu kusur
    yalnız Python'da olurdu ve iki taraf ayrışırdı.

    Artık yalnız `assets/audio/` altındaki göreli yol taranıyor; GDScript'in
    gördüğü `res://assets/audio/...` ile aynı kapsam.
    """
    if p.name.lower() in ACIK:
        return ACIK[p.name.lower()]
    parcalar = [x.lower() for x in p.parts]
    if "audio" in parcalar:
        s = "/" + "/".join(parcalar[parcalar.index("audio"):])
    else:
        s = "/" + p.name.lower()
    n = p.name.lower()
    for ad, _h, anahtar in BUSLAR:
        for a in anahtar:
            if f"/{a}" in s or n.startswith(a + "_"):
                return ad
    return "SFX"


def olc_oyun(oyun: str) -> dict:
    kok = KOK / "games" / oyun / "assets" / "audio"
    if not kok.is_dir():
        return {}
    grup: dict[str, list[pathlib.Path]] = {}
    for p in sorted(kok.rglob("*")):
        if p.suffix.lower() not in (".ogg", ".wav", ".mp3", ".flac"):
            continue
        grup.setdefault(bus_of(p), []).append(p)
    out = {}
    for b, fs in grup.items():
        adim = max(1, len(fs) // ORNEK)
        vals = []
        for p in fs[::adim][:ORNEK]:
            m = so.olc(p)
            if m and "hata" not in m and m["lufs"] == m["lufs"] and m["lufs"] > -70:
                vals.append(m["lufs"])
        if vals:
            out[b] = (statistics.median(vals), len(fs), len(vals))
    return out


def rapor(oyun: str, yaz: bool = False) -> int:
    olcum = olc_oyun(oyun)
    if not olcum:
        print(f"{oyun}: ses yok")
        return 0
    print(f"### {oyun}")
    print(f"{'bus':<10}{'dosya':>6}{'örnek':>7}{'ölçülen':>10}{'hedef':>8}{'trim':>8}  not")
    trim = {}
    for ad, hedef, _ in BUSLAR:
        if ad not in olcum:
            continue
        olculen, n, k = olcum[ad]
        t = max(-AZAMI_TRIM, min(AZAMI_TRIM, hedef - olculen))
        trim[ad] = round(t, 1)
        not_ = ""
        if abs(hedef - olculen) > AZAMI_TRIM:
            not_ = f"⚠ {hedef - olculen:+.1f} LU gerekiyor, {AZAMI_TRIM:+.0f} ile sınırlandı"
        elif abs(t) < 1.0:
            not_ = "zaten hedefte"
        print(f"{ad:<10}{n:>6}{k:>7}{olculen:>10.1f}{hedef:>8.0f}{t:>+8.1f}  {not_}")
    # ÖLÇÜT: kategoriler arası yayılım DEĞİL, hedeften sapma.
    # İlk sürüm yayılımı ölçüyordu ve dört bibo oyununda "düzelmedi" diyordu —
    # yanlıştı: hedeflerin KENDİSİ 10 LU yayılı (jingle −12 … ambiyans −22),
    # çünkü karma hiyerarşisi kasıtlıdır (geri bildirim önde, ambiyans altta).
    # Doğru soru: her kategori KENDİ hedefinde mi?
    if olcum:
        hed = {a: h for a, h, _ in BUSLAR}
        once = [abs(olcum[a][0] - hed[a]) for a in olcum]
        sonra = [abs(olcum[a][0] + trim.get(a, 0.0) - hed[a]) for a in olcum]
        print(f"\nhedeften azami sapma: {max(once):.1f} LU → {max(sonra):.1f} LU"
              f"   (ortalama {sum(once)/len(once):.1f} → {sum(sonra)/len(sonra):.1f})")

    if yaz:
        s = ['[gd_resource type="AudioBusLayout" load_steps=3 format=3]', "",
             '[sub_resource type="AudioEffectLimiter" id="Limiter"]',
             "ceiling_db = -1.0", "threshold_db = -2.0", "soft_clip_db = 2.0", "",
             '[sub_resource type="AudioEffectCompressor" id="Duck"]',
             "threshold = -22.0", "ratio = 5.0", "attack_us = 12000.0",
             "release_ms = 240.0", 'sidechain = "SFX"', "",
             "[resource]",
             "bus/0/name = \"Master\"", "bus/0/solo = false", "bus/0/mute = false",
             "bus/0/bypass_fx = false", "bus/0/volume_db = 0.0", 'bus/0/send = ""',
             'bus/0/effect/0/effect = SubResource("Limiter")',
             "bus/0/effect/0/enabled = true"]
        # ── HİYERARŞİ (2026-10-23) ────────────────────────────────────────
        # Master ← Music (Duck, yan-zincir SFX)
        # Master ← SFX ← Ambiyans · Jingle · UI · Vox
        #
        # NEDEN SFX ALTINDA: oyunlardaki ses ayarı kaydırıcısı TEK bir bus'a
        # yazıyor — "SFX". Alt bus'lar Master'a gitseydi kullanıcı efekt sesini
        # kısınca ambiyans, jingle, arayüz ve vokal KISILMAZDI; dördü birden
        # ayarın dışında kalırdı. Bu, kurduğumuz yönlendirmenin kullanıcıya
        # doğrudan zarar vereceği tek yerdi.
        #
        # SFX her zaman yazılır, o kategoride dosya olmasa bile: aurora-2048 ve
        # card-royale'in tek bir SFX dosyası yok ama ikisinin de kaydırıcısı
        # "SFX" bus'ını arıyor (`_ensure_bus("SFX")` bulamayınca düzenin DIŞINDA
        # yenisini açıyordu — ölçülmemiş, 0 dB, Duck'ın yan-zinciri de ona
        # bağlanamıyordu).
        #
        # ⚠ ALT BUS TRIM'LERİ GÖRELİ. Ses SFX'ten GEÇEREK çıktığı için SFX'in
        # kendi trim'ini bir kez daha yer. Alt trim = (hedef − ölçülen) − SFX
        # trim'i; yoksa her kategori SFX trim'i kadar fazladan kayardı.
        sfx_trim = trim.get("SFX", 0.0)
        s += ['bus/1/name = "SFX"', "bus/1/solo = false", "bus/1/mute = false",
              "bus/1/bypass_fx = false", f"bus/1/volume_db = {sfx_trim}",
              'bus/1/send = "Master"']
        i = 2
        for ad, _h, _k in BUSLAR:
            if ad == "SFX" or ad not in olcum:
                continue
            ust = "Master" if ad == "Music" else "SFX"
            v = trim.get(ad, 0.0) if ad == "Music" else round(trim.get(ad, 0.0) - sfx_trim, 1)
            v = 0.0 if v == 0 else v        # "-0.0" yazmamak icin
            s += [f'bus/{i}/name = "{ad}"', f"bus/{i}/solo = false",
                  f"bus/{i}/mute = false", f"bus/{i}/bypass_fx = false",
                  f"bus/{i}/volume_db = {v}", f'bus/{i}/send = "{ust}"']
            if ad == "Music":
                s += [f'bus/{i}/effect/0/effect = SubResource("Duck")',
                      f"bus/{i}/effect/0/enabled = true"]
            i += 1
        hedef_dosya = KOK / "games" / oyun / "default_bus_layout.tres"
        hedef_dosya.write_text("\n".join(s) + "\n")
        print(f"yazildi: {hedef_dosya.relative_to(KOK)}  ({i} bus)")
    return 0


def etkin_kazanc(oyun: str) -> dict[str, float]:
    """Her bus'ın ÇIKIŞTAKİ toplam kazancı: kendi trim'i + üst bus'ların trim'i.

    Alt bus'lar (Ambiyans · Jingle · UI · Vox) SFX'e gönderir, yani SFX'in
    trim'ini bir kez daha yerler. Bu zinciri izlemeden yapılan her hesap
    yanlış olur.
    """
    lay = KOK / "games" / oyun / "default_bus_layout.tres"
    if not lay.is_file():
        return {}
    txt = lay.read_text(encoding="utf-8")
    vol: dict[str, float] = {}
    send: dict[str, str] = {}
    # ── `&?` ŞART: Godot StringName'i `&"X"` olarak yazıyor ────────────────
    #
    # 2026-11-08: bu oturumda yapılan dışa aktarmalar sırasında Godot sekiz
    # oyunun `default_bus_layout.tres` dosyasını da yeniden serileştirdi ve
    # `bus/1/name = "SFX"` satırları `bus/1/name = &"SFX"` oldu. Kalıp eski
    # biçimi arıyordu, yani düzen BOŞ okundu — sonuç 14 SAHTE kusur
    # ("düzende OLMAYAN bus'a yazıyor ... Düzendekiler: " ve liste boş).
    #
    # Bu, deponun en sık kusur sınıfının bir örneği daha: ölçüt çözümün bir
    # biçimini tanıyıp ötekini kusur sayıyor. Üstelik yön tehlikeli olabilirdi
    # — düzen boş okunsaydı ve denetim "listede yoksa SORUN DEĞİL" yönünde
    # yazılmış olsaydı, kapı sessizce yeşil kalırdı.
    for i, ad in re.findall(r'bus/(\d+)/name = &?"([^"]+)"', txt):
        m = re.search(rf"bus/{i}/volume_db = (-?[\d.]+)", txt)
        vol[ad] = float(m.group(1)) if m else 0.0
        s = re.search(rf'bus/{i}/send = &?"([^"]*)"', txt)
        send[ad] = s.group(1) if s else ""
    out: dict[str, float] = {}
    for ad in vol:
        k, cur, adim = 0.0, ad, 0
        while cur and cur != "Master" and adim < 8:     # döngü koruması
            k += vol.get(cur, 0.0)
            cur = send.get(cur, "")
            adim += 1
        out[ad] = k
    return out


def kapi() -> int:
    """GEÇME ÖLÇÜTÜ: bus'tan ÇIKAN yükseklik hedefinde mi?

    ⚠ İLK SÜRÜM HAM DOSYA LUFS'UNA BAKIYORDU ve düzeni hiç okumuyordu
    (2026-10-23'te yakalandı). Yani trim'in var oluş sebebi olan düzeltmeyi
    görmezden geliyor, dolayısıyla trim'i İŞE YARAYAN her oyuna KIRMIZI
    diyordu: sekiz oyunun altısı kırmızıydı ve altısı da aslında hedefteydi.
    `rapor()` aynı dosyada doğrusunu zaten yapıyordu (`sonra` listesi);
    kapı o hesabı kullanmıyordu.

    Ham sapma yine basılır — kaynak malzemenin ne kadar dağınık olduğunu
    gösterir ve trim'in ne kadar iş yaptığını okunur kılar — ama HÜKÜM
    etkin yüksekliğe göre verilir.
    """
    print(f"{'oyun':<15}{'bus':>5}{'ham':>7}{'etkin':>8}  durum")
    kotu = 0
    bakilan = 0
    for g in sorted((KOK / "games").iterdir()):
        if not g.is_dir() or g.name == "Eski":
            continue
        o = olc_oyun(g.name)
        if not o:
            continue
        hed = {a: h for a, h, _ in BUSLAR}
        kaz = etkin_kazanc(g.name)
        if not kaz:
            print(f"{g.name:<15}{len(o):>5}{'':>7}{'':>8}  KIRMIZI (düzen dosyası yok)")
            kotu += 1
            continue
        eksik = [a for a in o if a not in kaz]
        ham = max(abs(v[0] - hed[a]) for a, v in o.items())
        etkin = max(abs(v[0] + kaz.get(a, 0.0) - hed[a]) for a, v in o.items())
        bakilan += len(o)
        ok = etkin <= 2.0 and not eksik
        kotu += 0 if ok else 1
        not_ = ""
        if eksik:
            # SESSİZ DÜŞME: `rapor(--yaz)` yalnız ÖLÇÜLEBİLEN kategoriyi yazar.
            # Bir kategorinin dosyaları ölçülemezse (ffmpeg hatası, çok kısa
            # ses) bus düzene hiç girmez ama kod o adı üretmeye devam eder ve
            # ses Master'a düşer. Bu sessizce geçmemeli.
            not_ = f" · ⚠ düzende OLMAYAN kategori: {', '.join(sorted(eksik))}"
        print(f"{g.name:<15}{len(o):>5}{ham:>7.1f}{etkin:>8.1f}  "
              f"{'TEMİZ' if ok else 'KIRMIZI (>2 LU)'}{not_}")
    if bakilan == 0:
        print("⚠ HİÇBİR kategori ölçülemedi — bu bir sonuç değil, ölçümün "
              "yapılmadığının itirafıdır.")
        return 1
    print(f"\nölçülen kategori: {bakilan}")
    return 1 if kotu else 0


def _oyunlar() -> list[str]:
    return [g.name for g in sorted((KOK / "games").iterdir())
            if g.is_dir() and g.name != "Eski" and (g / "project.godot").is_file()]


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    if "--kapi" in sys.argv:
        raise SystemExit(kapi())
    # ⚠ `--yaz` SESSİZCE TEK OYUN YAZIYORDU. Eski giriş noktası oyun adı
    # verilmezse "card-royale"a düşüyordu; `python3 tools/qa/bus.py --yaz`
    # yazan biri sekiz düzeni güncellediğini sanıp tek düzen güncelliyordu.
    # Artık yazma hedefi AÇIK olmak zorunda: ya oyun adı, ya `--hepsi`.
    if "--hepsi" in sys.argv:
        raise SystemExit(max(rapor(o, "--yaz" in sys.argv) for o in _oyunlar()))
    if not a:
        if "--yaz" in sys.argv:
            print("HATA: `--yaz` hedefsiz kullanılamaz. Oyun adı ver ya da "
                  "`--hepsi` yaz:\n  python3 tools/qa/bus.py bibo-market --yaz"
                  "\n  python3 tools/qa/bus.py --hepsi --yaz")
            raise SystemExit(2)
        print("kullanım: bus.py <oyun> [--yaz] | bus.py --hepsi [--yaz] | "
              "bus.py --kapi\noyunlar: " + " · ".join(_oyunlar()))
        raise SystemExit(2)
    raise SystemExit(rapor(a[0], "--yaz" in sys.argv))

#!/usr/bin/env python3
"""TANIMSIZ TİPOGRAFİ ROLÜ — punto merdiveninde OLMAYAN rol adını arar.

NEDEN VAR — ÜRETİLMİŞ KUSUR, VARSAYIM DEĞİL (bulundu 2026-11-21)
================================================================
`games/payanda/scripts/main.gd` iki yerde şunu çağırıyordu:

    b.add_theme_font_size_override("font_size", UiKit.punto("heading"))

`heading` diye bir rol YOK. Merdiven şu sekizden oluşuyor:
micro · caption · muted · label · body · value · panel_title · title.
`Tipografi.al()` tanımsız rolde `push_warning` basıp **gövdeye düşüyor**,
`UiKit._punto()` ise `PUNTO.get(rol, 30)` ile aynı şeyi yapıyor.

Yani kod çalıştı, hata vermedi, test geçti — ve iki yerde şu oldu:

  · perde başlığı (ayarlar · künye · duraklat · bitiş)  46 yerine 30
  · "YENİ REKOR" satırı                                 42 yerine 30

İkisi de "başlık" rolündeydi ve gövde metniyle AYNI puntoya düştü: ekranda
başlık BAŞLIK gibi okunmuyordu. Bu, hafızadaki "sessiz yol kusurları"
sınıfının tipografi katmanındaki hâli — çağrı yolu çalışır, hiçbir şey
yapmaz. `push_warning` yalnız düzenleyici günlüğüne yazar; başsız QA
koşusunda kimse bakmaz ve hiçbir kapı DÜŞMEZ.

İKİNCİ ROL AİLESİ — PALET (aynı oturumda bulundu)
=================================================
Aynı desen RENK tarafında da vardı ve orada sonucu daha kötü:

    perde.color = UiKit.renk("perde", Color(0.02, 0.05, 0.03, 0.9))
    # games/card-royale/scripts/hub/hub.gd — KUMAR UYARISI PERDESİ

`perde` diye bir palet rolü yok. `Palet.al()` tanımsız rolde
`push_warning` basıp **`Color.MAGENTA`** döndürüyor — ve MAGENTA tam
donuk (alfa 1,0), oysa istenen yarı saydam koyu yeşildi. Yani kumar
uyarısı perdesi tam ekran **mor bir duvar** olarak çiziliyordu. `yedek`
argümanı bu yolda HİÇ kullanılmıyor: o yalnız palet HİÇ yüklenmemişken
devreye giriyor ve `hub.gd:250` paleti yüklüyor.

Bu ekranın görsel tabanı da yoktu (card-royale'den yalnız 2 ekran
yakalanıyor), yani hiçbir kapı göremezdi.

ÜÇÜNCÜ ROL AİLESİ — İSKELET DURUMU (2026-11-22)
===============================================
Aynı desen animasyon katmanında da vardı ve orada en pahalısı:

    _rig.set_state("jump")      # player_runner.gd — sonsuz koşu oyunu

`human_rig.gd::DURUM` `"jump": "Jump"` diyor ama **`Humans_Master.glb`
içinde `Jump` diye bir klip YOK** (modelde 24 klip var, ölçüldü). `_klip()`
bulamayınca kendi yedeğine düşüyor:

    # YEDEK: klip yoksa Idle. Hiç oynatmamak karakteri T-pozunda dondurur

Yani DÖRT bibo oyununda da **zıplama, ayakta durma animasyonu oynatıyordu.**
bibo-dash ve bibo-tumble'da zıplamak oyunun TEK fiili.

İkinci biçim: `force_state("cheer_dance")` — DURUM'da böyle bir anahtar yok,
`DURUM.get(s, "Idle")` yine Idle veriyor. Parkuru bitiren oyuncunun kutlama
dansı hiç oynamadı.

Bu aile İKİ yönden denetlenir: (a) çağrılan durum adı DURUM'da var mı,
(b) DURUM'un gösterdiği klip MODELDE var mı. İkincisi olmadan kapı yarım
kalırdı — `jump` DURUM'da VARDI, kusur klibin yokluğundaydı.

NE YAPAR
========
Her oyunun `Tipografi.ROLLER` dizisini OYUNUN KENDİ kaynağından okur
(elle tutulan liste YOK — `umuty-kapsam-sozlugu`), sonra o oyunun bütün
`.gd` dosyalarındaki rol çağrılarını toplayıp kümeye göre denetler.

DENETLENEN ÇAĞRI BİÇİMLERİ
==========================
    UiKit.punto("X")          ·  _punto("X")
    UiKit.apply_label(l, "X", ...)      ← 2. konumsal argüman
    <ad>tipografi.al("X")     ·  <ad>tipografi.satir("X")
    UiKit.PUNTO["X"]          ·  UiKit.PUNTO.get("X", ...)
    UiKit.renk("X", yedek)    ·  _renk("X", yedek)     ← PALET ailesi
    <ad>palet.al("X")

⚠ `al("X")` RECEIVER'SIZ DENETLENEMEZ. Depoda `Palet.al("zemin")` biçiminde
11 çağrı var ve `al()` adı iki ayrı kaynakta (palet + tipografi) yaşıyor.
Niteliksiz `al("...")` desenine bakan bir sürüm 11 sahte bulgu üretirdi;
bu yüzden yalnız alıcısında "tipografi" geçen çağrılar sayılıyor.

⚠ DEĞİŞKENLE GEÇEN ROL STATİK DENETLENEMEZ. `apply_label(l, rol, ...)`
(ilmek/main.gd:663) gibi çağrılar ATLANIR ve sayısı raporda GÖRÜNÜR —
"0 bulgu" satırının altında kaç çağrının ölçülemediği yazılmazsa
"ölçülmedi" ile "temiz" aynı sessizliği üretir.

Kullanım:
    python3 tools/qa/rol.py                 # hepsi
    python3 tools/qa/rol.py payanda         # tek oyun
    python3 tools/qa/rol.py --kendini-sina  # ÖLÇÜMÜN KENDİSİNİ sına
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
OYUN_KOK = KOK / "games"


# ── KAYNAK TEMİZLİĞİ ───────────────────────────────────────────────────────
# ⚠ YORUMLAR AYIKLANMAZSA ÖRNEK KOD SAHTE BULGU ÜRETİR. `olu_anahtar.py`
# tam bu yüzden beş oyunda yanlış alarm verdi: `save_bus.gd` içindeki bir
# AÇIKLAMA satırı gerçek çağrı sayıldı.
def _temizle(s: str) -> str:
    out: list[str] = []
    for satir in s.splitlines():
        # Dizge içindeki `#` korunur: kaba ama yeterli — tek/çift tırnak say.
        kesim = None
        tek = cift = False
        for i, c in enumerate(satir):
            if c == '"' and not tek:
                cift = not cift
            elif c == "'" and not cift:
                tek = not tek
            elif c == "#" and not tek and not cift:
                kesim = i
                break
        out.append(satir if kesim is None else satir[:kesim])
    return "\n".join(out)


# ── ROL KÜMESİ — OYUNUN KENDİ KAYNAĞINDAN ─────────────────────────────────
def _kisa(p: Path) -> str:
    try:
        return str(p.relative_to(KOK))
    except ValueError:            # kendini-sına kum havuzu depo dışında
        return str(p)


def roller(oyun_kok: Path) -> tuple[set[str], str]:
    """(rol kümesi, kaynağın yolu). Bulunamazsa boş küme döner."""
    aday = oyun_kok / "addons/umuty_engine/scripts/tipografi.gd"
    if aday.exists():
        s = aday.read_text(encoding="utf-8")
        m = re.search(r"const\s+ROLLER\s*:=\s*\[(.*?)\]", s, re.S)
        if m:
            ad = set(re.findall(r'"([a-z_]+)"', m.group(1)))
            if ad:
                return ad, _kisa(aday)
    # Yedek kaynak: `UiKit.PUNTO` sözlüğü.
    aday2 = oyun_kok / "addons/umuty_engine/scripts/ui_kit.gd"
    if aday2.exists():
        s = aday2.read_text(encoding="utf-8")
        m = re.search(r"const\s+PUNTO\s*:=\s*\{(.*?)\}", s, re.S)
        if m:
            ad = set(re.findall(r'"([a-z_]+)"\s*:', m.group(1)))
            if ad:
                return ad, _kisa(aday2)
    return set(), ""


# ── PALET ROL KÜMESİ — OYUNUN KENDİ KAYNAĞINDAN ───────────────────────────
## ⚠ RENK ROLÜNÜN CEZASI DAHA AĞIR. Tipografide tanımsız rol gövdeye
## düşer (yanlış ama okunur); palette `Color.MAGENTA` döner — tam donuk
## mor. Yarı saydam olması gereken bir perdede bu, ekranı KAPATIR.
def palet_roller(oyun_kok: Path) -> tuple[set[str], str]:
    aday = oyun_kok / "assets/palet.tres"
    if not aday.exists():
        return set(), ""
    s = aday.read_text(encoding="utf-8")
    m = re.search(r"^roller\s*=\s*\{(.*?)\}", s, re.S | re.M)
    if not m:
        return set(), ""
    ad = set(re.findall(r'"([a-z_0-9]+)"\s*:', m.group(1)))
    return ad, (_kisa(aday) if ad else "")


# ── ÇAĞRI TOPLAMA ──────────────────────────────────────────────────────────
_DESEN = [
    # (desen, açıklama) — grup 1 rol adı.
    (re.compile(r'\b_?punto\(\s*"([a-z_]+)"\s*\)'), "punto()"),
    (re.compile(r'\btipografi\.al\(\s*"([a-z_]+)"\s*\)', re.I), "tipografi.al()"),
    (re.compile(r'\btipografi\.satir\(\s*"([a-z_]+)"\s*\)', re.I),
     "tipografi.satir()"),
    (re.compile(r'\bPUNTO\[\s*"([a-z_]+)"\s*\]'), 'PUNTO[""]'),
    (re.compile(r'\bPUNTO\.get\(\s*"([a-z_]+)"'), "PUNTO.get()"),
]

_APPLY = re.compile(r"\bapply_label\(")

## Palet ailesi. `renk(` hem `UiKit.renk` hem oyunun kendi `_renk`
## sarmalayıcısını yakalar; ikisi de aynı `Palet.al()` yoluna gider.
_RENK_DESEN = [
    (re.compile(r'\b_?renk\(\s*"([a-z_0-9]+)"'), "renk()"),
    (re.compile(r'\bpalet\.al\(\s*"([a-z_0-9]+)"\s*\)', re.I), "palet.al()"),
]


def _apply_rolu(s: str, i: int) -> tuple[str | None, bool]:
    """`apply_label(` sonrası 2. konumsal argüman.

    Döner: (rol adı ya da None, "değişkenle geçti" mi).
    Argümanlar İÇ İÇE parantez ve dizge içinde virgül taşıyor
    (`_renk("metin", Color("#FFF"))`), bu yüzden elle derinlik sayılıyor.
    """
    derinlik = 0
    arg = 0
    parca: list[str] = []
    cift = False
    j = i
    while j < len(s):
        c = s[j]
        if c == '"':
            cift = not cift
        if not cift:
            if c in "([{":
                derinlik += 1
            elif c in ")]}":
                if derinlik == 0:
                    break
                derinlik -= 1
            elif c == "," and derinlik == 0:
                arg += 1
                if arg == 2:
                    break
                parca = []
                j += 1
                continue
        if arg == 1:
            parca.append(c)
        j += 1
    metin = "".join(parca).strip()
    if not metin:
        return None, False
    m = re.fullmatch(r'"([a-z_]+)"', metin)
    if m:
        return m.group(1), False
    return None, True


def tara(oyun_kok: Path) -> tuple[list[tuple[str, int, str, str]], int, int]:
    """(bulgular, ölçülen çağrı sayısı, atlanan değişken-rol sayısı).

    İKİ AİLE birden: punto merdiveni ve palet rolleri. Ayrı iki araç
    yazmak aynı körlüğü iki kez kurmak olurdu — kusur tek sınıf:
    "dizgeyle çağrılan, sessizce yedeğe düşen arama".
    """
    tanimli, _ = roller(oyun_kok)
    renk_tanimli, _rk = palet_roller(oyun_kok)
    bulgu: list[tuple[str, int, str, str]] = []
    olculen = 0
    atlanan = 0
    for p in sorted(oyun_kok.rglob("*.gd")):
        yol = str(p)
        if "/.godot/" in yol:
            continue
        try:
            ham = p.read_text(encoding="utf-8")
        except Exception:
            continue
        s = _temizle(ham)
        # Tanım dosyasının KENDİSİ `match` dalları taşıyor; `al("x")` biçimi
        # orada yok, bu yüzden ayrıca dışlamak gerekmiyor.
        for satir_no, satir in enumerate(s.splitlines(), 1):
            # ⚠ BOŞ KÜMEDE YARGI VERİLMEZ. Kendi öz sınavım bunu yakaladı:
            # rol kaynağı bulunamayan bir oyunda HER çağrı "tanımsız"
            # görünüyordu — kapı, ölçemediği yerde sahte kırmızı üretiyordu
            # (`umuty-dejenere-model-kapisi`). Aile ölçülemiyorsa o aile
            # ATLANIR; eksikliği `main()` ÖLÇÜLEMEDİ diye bildirir.
            if tanimli:
                for desen, nerede in _DESEN:
                    for m in desen.finditer(satir):
                        olculen += 1
                        if m.group(1) not in tanimli:
                            bulgu.append((str(p.relative_to(oyun_kok)),
                                          satir_no, m.group(1), nerede))
            if renk_tanimli:
                for desen, nerede in _RENK_DESEN:
                    for m in desen.finditer(satir):
                        olculen += 1
                        if m.group(1) not in renk_tanimli:
                            bulgu.append((str(p.relative_to(oyun_kok)),
                                          satir_no, m.group(1), nerede))
            for m in (_APPLY.finditer(satir) if tanimli else []):
                rol, degisken = _apply_rolu(satir, m.end())
                if degisken:
                    atlanan += 1
                    continue
                if rol is None:
                    continue
                olculen += 1
                if rol not in tanimli:
                    bulgu.append((str(p.relative_to(oyun_kok)), satir_no,
                                  rol, "apply_label()"))
    return bulgu, olculen, atlanan


# ── İSKELET DURUMU AİLESİ ─────────────────────────────────────────────────
_DURUM_CAGRI = re.compile(r'\b(?:set_state|force_state|one_shot)\(\s*"([a-z0-9_]+)"')


def durum_tablosu(oyun_kok: Path) -> tuple[dict[str, str], str]:
    """`human_rig.gd::DURUM` — durum adı → klip adı."""
    aday = oyun_kok / "scripts/systems/human_rig.gd"
    if not aday.exists():
        return {}, ""
    s = aday.read_text(encoding="utf-8")
    m = re.search(r"const DURUM\s*:=\s*\{(.*?)\n\}", s, re.S)
    if not m:
        return {}, ""
    return dict(re.findall(r'"([a-z0-9_]+)"\s*:\s*"([A-Za-z0-9_]+)"',
                           m.group(1))), _kisa(aday)


def model_klipleri(oyun_kok: Path) -> set[str]:
    """glTF'in animasyon adları. Godot AÇILMADAN okunur — bu araç statiktir.

    ⚠ `.glb` ikili; JSON parçası dosyanın başında duruyor. Ad biçimi
    `CharacterArmature|CharacterArmature|Idle`; `_klip()` de son parçayı
    eşlediği için burada da son parça alınır.
    """
    glb = oyun_kok / "assets/models/humans/Humans_Master.glb"
    if not glb.exists():
        return set()
    try:
        d = glb.open("rb").read(4_000_000)
    except Exception:
        return set()
    i = d.find(b'{"')
    if i < 0:
        return set()
    txt = d[i:i + 2_000_000].decode("utf-8", "replace")
    return set(re.findall(r'"name":"[^"]*\|([A-Za-z0-9_]+)"', txt))


def durum_tara(oyun_kok: Path) -> tuple[list[tuple[str, int, str, str]], int]:
    tablo, _k = durum_tablosu(oyun_kok)
    if not tablo:
        return [], 0
    klipler = model_klipleri(oyun_kok)
    bulgu: list[tuple[str, int, str, str]] = []
    olculen = 0
    # (a) ÇAĞRILAN DURUM TABLODA MI
    for p in sorted(oyun_kok.rglob("*.gd")):
        if "/.godot/" in str(p):
            continue
        try:
            ham = p.read_text(encoding="utf-8")
        except Exception:
            continue
        for satir_no, satir in enumerate(_temizle(ham).splitlines(), 1):
            for m in _DURUM_CAGRI.finditer(satir):
                olculen += 1
                if m.group(1) not in tablo:
                    bulgu.append((str(p.relative_to(oyun_kok)), satir_no,
                                  m.group(1), "set_state()"))
    # (b) TABLONUN GÖSTERDİĞİ KLİP MODELDE Mİ
    # ⚠ Model okunamadıysa YARGI YOK (`umuty-dejenere-model-kapisi`).
    if klipler:
        for durum, klip in sorted(tablo.items()):
            olculen += 1
            if klip not in klipler:
                bulgu.append(("scripts/systems/human_rig.gd", 0,
                              "%s → %s" % (durum, klip), "DURUM tablosu"))
    return bulgu, olculen


# ── DÖRDÜNCÜ AİLE: İKON ADI ───────────────────────────────────────────────
## `UiKit.IKONLAR` on dört ad sayıyordu; `ikon()` içindeki `match` yalnız
## dokuzunu çiziyordu. Kalan beşi (`ayar` · `ses` · `sessiz` · `yeniden` ·
## `kilit`) `_:` dalına düşüp DÜZ BİR HALKA çiziyordu. card-royale hub'ında
## kilitli temanın "kilit" nişanı daire görünüyordu — ve o nişan tam olarak
## "kilitli tema açık olandan ayırt edilemiyordu" kusurunu kapatmak için
## eklenmişti. Bildirilen ad ile çizilen ad arasındaki fark, bu dosyadaki
## öteki üç ailenin aynısı.
def ikon_tara(oyun_kok: Path) -> tuple[list[tuple[str, int, str, str]], int]:
    f = oyun_kok / "addons/umuty_engine/scripts/ui_kit.gd"
    if not f.exists():
        return [], 0
    s = f.read_text(encoding="utf-8")
    m = re.search(r"const IKONLAR\s*:=\s*\[(.*?)\]", s, re.S)
    if not m:
        return [], 0
    bildirilen = re.findall(r'"([a-zçğıöşü_]+)"', m.group(1))
    i = s.find("static func ikon(")
    if i < 0:
        return [], 0
    j = s.find("\nstatic func ", i + 10)
    govde = s[i:j if j > 0 else len(s)]
    cizilen = set(re.findall(r'^\t\t"([a-zçğıöşü_]+)"\s*:\s*$', govde, re.M))
    bulgu = [(str(f.relative_to(oyun_kok)), 0, ad, "IKONLAR")
             for ad in bildirilen if ad not in cizilen]
    return bulgu, len(bildirilen)


# ── ÖLÇÜMÜN KENDİ SINAVI ───────────────────────────────────────────────────
## ⚠ TEK YÖNLÜ GEÇEN ÖLÇÜM YARGI DEĞİLDİR (`umuty-karsit-test-kapisi`).
## Bu kapı RET verebildiğini de, GEÇTİ diyebildiğini de kanıtlamadan
## hiçbir sonucu güvenilir sayılmaz. Üçüncü denetim TABANI sınar: rol
## kümesi boşsa her rol "tanımsız" görünür ve kapı sahte kırmızı üretir
## (`umuty-dejenere-model-kapisi`).
def kendini_sina() -> int:
    import shutil
    import tempfile

    kum = Path(tempfile.mkdtemp(prefix="umuty-rol-sina-"))
    hata: list[str] = []
    try:
        kok = kum / "oyun"
        (kok / "addons/umuty_engine/scripts").mkdir(parents=True)
        (kok / "scripts").mkdir()
        (kok / "addons/umuty_engine/scripts/tipografi.gd").write_text(
            'class_name Tipografi\nconst ROLLER := ["micro", "caption",'
            ' "muted", "label", "body", "value", "panel_title", "title"]\n',
            encoding="utf-8")
        (kok / "assets").mkdir()
        (kok / "assets/palet.tres").write_text(
            '[gd_resource type="Resource"]\n\n[resource]\n'
            'roller = {"zemin": "notr.k900", "panel": "notr.k600",'
            ' "metin": "notr.k100", "vurgu": "h040.k500"}\n',
            encoding="utf-8")

        # (1) TEMİZ KAYNAK → kapı GEÇTİ demeli.
        (kok / "scripts/a.gd").write_text(
            'func f():\n\tl.set(UiKit.punto("panel_title"))\n'
            '\tUiKit.apply_label(x, "caption", _renk("metin", Color("#FFF")))\n'
            '\tPalet.al("zemin")\n'
            '\tr.color = UiKit.renk("panel", Color(0, 0, 0))\n'
            '\t# UiKit.punto("heading")  ← YORUM: sayılmamalı\n',
            encoding="utf-8")
        b, olculen, _ = tara(kok)
        if b:
            hata.append("TEMİZ kaynakta %d sahte bulgu: %s" % (len(b), b))
        # 2 punto + 3 renk. Üçüncü renk çağrısı `apply_label` satırının
        # İÇİNDEKİ `_renk("metin", …)`: sayılması DOĞRU, iç içe olması onu
        # daha az çağrı yapmıyor. (İlk beklentim 4'tü ve YANLIŞTI.)
        if olculen != 5:
            hata.append("temiz kaynakta 5 çağrı ölçülmeliydi, %d" % olculen)

        # (2) KUSURLU KAYNAK → kapı RET vermeli (iki ayrı biçimde).
        (kok / "scripts/a.gd").write_text(
            'func f():\n\tl.set(UiKit.punto("heading"))\n'
            '\tp.color = UiKit.renk("perde", Color(0, 0, 0, 0.9))\n'
            '\tUiKit.apply_label(x, "subtitle", _renk("metin", Color("#FFF")))\n',
            encoding="utf-8")
        b, _, _ = tara(kok)
        adlar = sorted(x[2] for x in b)
        if adlar != ["heading", "perde", "subtitle"]:
            hata.append("kusurlu kaynakta beklenen "
                        "['heading','perde','subtitle'], bulunan %s" % adlar)
        # ⚠ RENK BULGUSU "MAGENTA" DİYE RAPORLANMALI — punto bulgusuyla
        #   aynı cümleyi kurarsa okuyan yanlış sonucu bekler.
        nereler = {x[2]: x[3] for x in b}
        if nereler.get("perde") != "renk()":
            hata.append("renk bulgusu yanlış ailede: %s" % nereler)

        # (3) DEĞİŞKENLE GEÇEN ROL → atlanmalı ve SAYILMALI.
        (kok / "scripts/a.gd").write_text(
            'func f(rol):\n\tUiKit.apply_label(x, rol, Color.WHITE)\n',
            encoding="utf-8")
        b, olculen, atlanan = tara(kok)
        if b or olculen != 0 or atlanan != 1:
            hata.append("değişken rol: bulgu=%s ölçülen=%d atlanan=%d "
                        "(beklenen 0/0/1)" % (b, olculen, atlanan))

        # ── ÜÇÜNCÜ AİLE: İSKELET DURUMU, İKİ YÖNLÜ ──────────────────────
        (kok / "scripts/systems").mkdir(parents=True, exist_ok=True)
        hr = kok / "scripts/systems/human_rig.gd"
        hr.write_text('const DURUM := {\n\t"run": "Run", "idle": "Idle",\n'
                      '\t"jump": "Jump",\n}\n', encoding="utf-8")
        (kok / "scripts/a.gd").write_text(
            'func f():\n\t_rig.set_state("run")\n'
            '\t_rig.force_state("cheer_dance")\n', encoding="utf-8")
        db, _ = durum_tara(kok)
        adlar2 = sorted(x[2] for x in db)
        # Model YOK → klip denetimi yapılmamalı; yalnız çağrı denetimi.
        if adlar2 != ["cheer_dance"]:
            hata.append("durum ailesi (modelsiz): beklenen ['cheer_dance'], "
                        "bulunan %s" % adlar2)
        # Temiz kaynak → bulgu yok.
        (kok / "scripts/a.gd").write_text(
            'func f():\n\t_rig.set_state("run")\n\t_rig.set_state("idle")\n',
            encoding="utf-8")
        db2, dolc = durum_tara(kok)
        if db2 or dolc != 2:
            hata.append("durum ailesi temiz kaynakta: bulgu=%s ölçülen=%d "
                        "(beklenen 0/2)" % (db2, dolc))
        # DURUM tablosu YOKSA yargı verilmemeli (dejenere taban).
        hr.unlink()
        db3, dolc3 = durum_tara(kok)
        if db3 or dolc3 != 0:
            hata.append("DURUM tablosu olmayan oyunda yargı verildi: %s" % (db3,))

        # ── DÖRDÜNCÜ AİLE: İKON ADI, İKİ YÖNLÜ ─────────────────────────
        uk = kok / "addons/umuty_engine/scripts/ui_kit.gd"
        uk.write_text(
            'const IKONLAR := ["oyna", "kilit"]\n\n'
            'static func ikon(ad: String) -> void:\n\tmatch ad:\n'
            '\t\t"oyna":\n\t\t\tpass\n'
            '\t\t"kilit":\n\t\t\tpass\n'
            '\t\t_:\n\t\t\tpass\n', encoding="utf-8")
        ib, iolc = ikon_tara(kok)
        if ib or iolc != 2:
            hata.append("ikon ailesi temiz kaynakta: bulgu=%s ölçülen=%d "
                        "(beklenen 0/2)" % (ib, iolc))
        # Bildirilen ama çizilmeyen ad → RET.
        uk.write_text(
            'const IKONLAR := ["oyna", "kilit"]\n\n'
            'static func ikon(ad: String) -> void:\n\tmatch ad:\n'
            '\t\t"oyna":\n\t\t\tpass\n'
            '\t\t_:\n\t\t\tpass\n', encoding="utf-8")
        ib2, _ = ikon_tara(kok)
        if sorted(x[2] for x in ib2) != ["kilit"]:
            hata.append("ikon ailesi: beklenen ['kilit'], bulunan %s"
                        % sorted(x[2] for x in ib2))
        # IKONLAR sabiti YOKSA yargı yok.
        uk.write_text('static func ikon(ad: String) -> void:\n\tpass\n',
                      encoding="utf-8")
        ib3, iolc3 = ikon_tara(kok)
        if ib3 or iolc3 != 0:
            hata.append("IKONLAR olmayan oyunda yargı verildi: %s" % (ib3,))

        # (4) DEJENERE TABAN → rol kümesi boşsa YARGI VERİLMEMELİ.
        bos = kum / "bos"
        (bos / "scripts").mkdir(parents=True)
        (bos / "scripts/a.gd").write_text(
            'func f():\n\tUiKit.punto("body")\n', encoding="utf-8")
        küme, kaynak = roller(bos)
        if küme or kaynak:
            hata.append("rol kaynağı olmayan oyunda küme boş olmalıydı")
        rküme, rkaynak = palet_roller(bos)
        if rküme or rkaynak:
            hata.append("palet.tres olmayan oyunda renk kümesi boş olmalıydı")
        # ⚠ VE O OYUNDAKİ RENK ÇAĞRISI "TEMİZ" SAYILMAMALI. `tara()` boş
        #   kümede renk ailesini ATLIYOR; bunu `main()` ÖLÇÜLEMEDİ diye
        #   bildirmezse "ölçülmedi" ile "temiz" aynı görünür.
        b, olculen, _ = tara(bos)
        if b or olculen != 0:
            hata.append("dejenere tabanda yargı verildi: bulgu=%s ölçülen=%d"
                        % (b, olculen))
    finally:
        shutil.rmtree(kum, ignore_errors=True)

    for h in hata:
        print("  ✗ " + h)
    print("[rol] kendini-sına -> " + ("DÜŞTÜ" if hata else "GEÇTİ (12 denetim · dört rol ailesi)"))
    return 1 if hata else 0


def main() -> int:
    argv = [a for a in sys.argv[1:] if not a.startswith("-")]
    if "--kendini-sina" in sys.argv[1:]:
        return kendini_sina()
    oyunlar = argv or [p.name for p in sorted(OYUN_KOK.iterdir())
                       if (p / "project.godot").exists()]
    toplam = 0
    olculemedi: list[str] = []
    for oyun in oyunlar:
        kok = OYUN_KOK / oyun
        if not (kok / "project.godot").exists():
            print("rol.py: oyun yok: %s" % oyun)
            return 2
        tanimli, kaynak = roller(kok)
        renk_tanimli, renk_kaynak = palet_roller(kok)
        # ⚠ SESSİZ GEÇMEZ. Rol kaynağı bulunamayan oyun "temiz" değil,
        # ÖLÇÜLMEMİŞTİR — eksik hangi aileyse ADIYLA yazılır.
        eksik_kaynak = []
        if not tanimli:
            eksik_kaynak.append("Tipografi.ROLLER / UiKit.PUNTO")
        if not renk_tanimli:
            eksik_kaynak.append("assets/palet.tres · roller")
        if eksik_kaynak:
            print("  ? %-14s ÖLÇÜLEMEDİ — %s bulunamadı"
                  % (oyun, " + ".join(eksik_kaynak)))
            olculemedi.append(oyun)
            continue
        b, olculen, atlanan = tara(kok)
        # ── ÜÇÜNCÜ AİLE: İSKELET DURUMU ──────────────────────────────────
        db, dolculen = durum_tara(kok)
        ib, iolculen = ikon_tara(kok)
        b = b + db + ib
        olculen += dolculen + iolculen
        ek = (" · %d çağrı değişkenle geçiyor (statik denetlenemez)" % atlanan
              if atlanan else "")
        if dolculen == 0:
            ek += " · iskelet durumu YOK (human_rig'i olmayan oyun)"
        if not b:
            print("  ✓ %-14s %2d çağrı · %d punto + %d renk rolü%s"
                  % (oyun, olculen, len(tanimli), len(renk_tanimli), ek))
            continue
        toplam += len(b)
        print("  ✗ %-14s %d TANIMSIZ ROL (kaynaklar: %s · %s)%s"
              % (oyun, len(b), kaynak, renk_kaynak, ek))
        for dosya, satir, ad, nerede in b:
            sonuc = "gövdeye düşer"
            if nerede in ("renk()", "palet.al()"):
                sonuc = "MAGENTA döner"
            elif nerede == "set_state()":
                sonuc = "Idle oynar — durum tabloda yok"
            elif nerede == "DURUM tablosu":
                sonuc = "KLİP MODELDE YOK, Idle oynar"
            elif nerede == "IKONLAR":
                sonuc = "BİLDİRİLDİ ama ÇİZİLMİYOR — düz halka olur"
            print("      %s:%d  %s → \"%s\" TANIMLI DEĞİL (%s)"
                  % (dosya, satir, nerede, ad, sonuc))
    print("\n[rol] %d oyun · %d tanımsız rol çağrısı"
          % (len(oyunlar) - len(olculemedi), toplam))
    if olculemedi:
        print("[rol] ÖLÇÜLEMEYEN: %s" % " · ".join(olculemedi))
    print("[rol] -> " + ("TEMİZ" if not toplam and not olculemedi
                         else "DIKKAT"))
    return 1 if (toplam or olculemedi) else 0


if __name__ == "__main__":
    raise SystemExit(main())

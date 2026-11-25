#!/usr/bin/env python3
"""EKSİK ÇEVİRİ ANAHTARI denetimi.

NEDEN: `tr("...")` çağrısı, anahtar sözlükte YOKSA sessizce HAM DİZEYİ döndürür.
Ne derleme ne test bunu görür — oyun çalışır, yalnız o metin her dilde Türkçe
kalır. 2026-08-30'da cihazda tam olarak bu görüldü: CCG ekranında
`tr("MANA %d — MINION OYNA")` çağrılıyordu ama sözlükte yalnız PARÇASI
("MINION OYNA") vardı; bileşik anahtar eşleşmiyor ve ekranda Türkçe kalıyordu.

DENETİM: her oyunun kaynağındaki `tr("...")` düz-metin anahtarlarını topla,
o oyunun çeviri sözlüğünde (loc.gd blokları ya da locale/ui.csv) ARA.
Bulunmayanı bildir.

KAPSAM DIŞI: `tr(değişken)` çağrıları (anahtar çalışma anında belli olur) ve
zaten anahtar-gibi olanlar (SHELL_*, DSH_* gibi) — onlar da aranır ama
bulunmazsa yine bildirilir, çünkü bulunmayan anahtar bulunmayan anahtardır.
"""
import csv
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
TR_CAGRI = re.compile(r'\btr\(\s*"((?:[^"\\]|\\.)*)"')
LOC_ANAHTAR = re.compile(r'"((?:[^"\\]|\\.)*)"\s*:')


def _sozluk_diller(oyun: pathlib.Path) -> dict:
    """{dil: anahtar kümesi} — DİL DİL, birleşik DEĞİL.

    ÖNCEDEN TÜM DİLLER TEK KÜMEDE BİRLEŞTİRİLİYORDU ve bu, aracın en büyük
    kör noktasıydı: bir anahtar dört dilin üçünde varsa küme onu "var" sayıyor,
    eksik olan dördüncü dil sessizce Türkçe kalıyordu. Karşı-denetimde
    ölçüldü (2026-08-31): aurora sözlüğünden `"Toplam hamle"` YALNIZ İngilizce
    bloğundan silindi ve araç **sıfır eksik** bildirdi.

    "Bir dilde eksik" gerçek bir kusurdur — o dili konuşan oyuncu ekranda
    Türkçe görür. Artık her dil ayrı denetleniyor.
    """
    diller: dict = {}
    loc = oyun / "scripts" / "systems" / "loc.gd"
    if loc.is_file():
        s = loc.read_text(encoding="utf-8")
        sat = s.split("\n")
        dil, bas = None, None
        for i, l in enumerate(sat):
            m = re.match(r'^"(\w\w)": \{$', l)
            if m:
                dil, bas = m.group(1), i
            elif l == "}," and dil:
                küme = diller.setdefault(dil, set())
                for j in range(bas + 1, i):
                    küme.update(LOC_ANAHTAR.findall(sat[j]))
                dil = None
    csv_yol = oyun / "locale" / "ui.csv"
    if csv_yol.is_file():
        with csv_yol.open(encoding="utf-8") as f:
            satirlar = list(csv.reader(f))
        if satirlar:
            basliklar = satirlar[0]
            for k in range(1, len(basliklar)):
                d = basliklar[k].strip()
                if not d:
                    continue
                küme = diller.setdefault(d, set())
                for satir in satirlar[1:]:
                    # BOŞ HÜCRE = ÇEVİRİ YOK. Anahtarın satırda bulunması
                    # yetmez; hücre doluysa çeviri vardır.
                    if len(satir) > k and satir[0] and satir[k].strip():
                        küme.add(satir[0])
    return diller


def _sozluk(oyun: pathlib.Path) -> set:
    """Geriye dönük: tüm dillerin birleşimi (yalnız "hiçbir dilde yok" için)."""
    birlesim = set()
    for k in _sozluk_diller(oyun).values():
        birlesim |= k
    return birlesim


# ═══════════════════════════════════════════════════════════════════════════
# ÇEVİREN YARDIMCILARA GEÇEN DÜZ METİNLER
# ═══════════════════════════════════════════════════════════════════════════
#
# `tr("...")` taraması, çeviriyi BAŞKA bir fonksiyona bırakan çağrı yerlerini
# göremez. Ölçüldü (2026-08-31, emülatör, aurora-2048 İSTATİSTİK paneli):
#
#     func _stat_row(parent, y, label: String, value: String) -> void:
#         label = tr(label)                  ← çeviri BURADA
#     ...
#     _stat_row(panel, y, "Toplam hamle", ...)   ← anahtar BURADA
#
# `tr()` taraması bu çağrıyı görmez; sözlükte "Toplam hamle" yoktu ve İngilizce
# cihazda "Total moves" yerine **Türkçe** yazıyordu. Panel ancak bir düğmeye
# basınca doğduğu için `i18n.py`nin sahne taraması da göremiyordu — iki aracın
# ORTAK kör noktası.
#
# Bu denetim önce ÇEVİREN YARDIMCILARI bulur (gövdesinde `tr(p)` geçen, `p`
# kendi parametresi olan fonksiyonlar), sonra o fonksiyona düz metin geçiren
# her çağrıyı sözlükte arar.
IMZA = re.compile(r'^\s*func\s+(\w+)\s*\(([^)]*)\)')


def _ceviren_yardimcilar(metin: str) -> dict:
    """{fonksiyon adı: {çevrilen parametre indeksleri}}"""
    sat = metin.split("\n")
    bulunan = {}
    for i, l in enumerate(sat):
        m = IMZA.match(l)
        if not m:
            continue
        ad = m.group(1)
        params = [x.split(":")[0].split("=")[0].strip()
                  for x in m.group(2).split(",") if x.strip()]
        # gövde: bir sonraki `func`a kadar
        j = i + 1
        govde = []
        while j < len(sat) and not IMZA.match(sat[j]):
            govde.append(sat[j])
            j += 1
        g = "\n".join(govde)
        idx = set()
        for k, pad in enumerate(params):
            if re.search(r'\btr\(\s*' + re.escape(pad) + r'\s*[,)]', g):
                idx.add(k)
        if idx:
            bulunan[ad] = idx
    return bulunan


def _argumanlar(çagri: str) -> list:
    """Parantez dengeli argüman ayrıştırma (virgülü tırnak/parantez içinde bölmez)."""
    parcalar, derinlik, tirnak, cur = [], 0, False, ""
    i = 0
    while i < len(çagri):
        c = çagri[i]
        if tirnak:
            cur += c
            if c == "\\":
                if i + 1 < len(çagri):
                    cur += çagri[i + 1]
                    i += 1
            elif c == '"':
                tirnak = False
        elif c == '"':
            tirnak = True
            cur += c
        elif c in "([{":
            derinlik += 1
            cur += c
        elif c in ")]}":
            if derinlik == 0:
                parcalar.append(cur)
                return parcalar
            derinlik -= 1
            cur += c
        elif c == "," and derinlik == 0:
            parcalar.append(cur)
            cur = ""
        else:
            cur += c
        i += 1
    parcalar.append(cur)
    return parcalar


DUZ_METIN = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*$')


def yardimci_denetle(oyun: pathlib.Path, sozluk: set) -> dict:
    dosyalar = sorted((oyun / "scripts").rglob("*.gd"))
    tum = {}
    for p in dosyalar:
        tum.update(_ceviren_yardimcilar(p.read_text(encoding="utf-8")))
    if not tum:
        return {}
    eksik = {}
    desen = re.compile(r'\b(' + "|".join(re.escape(a) for a in tum) + r')\s*\(')
    for p in dosyalar:
        metin = p.read_text(encoding="utf-8")
        for i, satir in enumerate(metin.split("\n"), 1):
            if satir.strip().startswith("#"):
                continue
            for m in desen.finditer(satir):
                ad = m.group(1)
                # tanım satırının kendisini atla
                if re.match(r'^\s*func\s', satir):
                    continue
                args = _argumanlar(satir[m.end():])
                for k in tum[ad]:
                    if k >= len(args):
                        continue
                    lm = DUZ_METIN.match(args[k])
                    if not lm:
                        continue
                    anahtar = lm.group(1)
                    if anahtar == "":
                        continue
                    eksik.setdefault(anahtar, (str(p.relative_to(oyun)), i, ad))
    return eksik


# ═══════════════════════════════════════════════════════════════════════════
# ÇEVİRMEYEN YARDIMCILARA GEÇEN HAM METİNLER
# ═══════════════════════════════════════════════════════════════════════════
#
# Yukarıdaki denetim, ÇEVİREN yardımcıya giden metnin sözlükte olup olmadığına
# bakar. Bu denetim tersini sorar: metin hiç `tr()`den GEÇMİYOR mu?
#
# Ölçüldü (2026-08-31, kaynak taramasıyla): aurora-2048'in ZAFER ekranı
#
#     _build_overlay("%d!" % _target, "Muhteşem — hedefe ulaştın!",
#                    "DEVAM ET", "YENİ OYUN", true)
#
# üç metni de HAM Türkçe geçiyordu — oysa `_build_overlay`in diğer DÖRT çağrı
# yeri `tr()` kullanıyor ve karşılıklar sözlükte zaten vardı. Yani oyunun en
# önemli anı her dilde Türkçe açılıyordu. `i18n.py` göremez: o kaplama ancak
# hedef taşa ulaşılınca doğar.
#
# YANLIŞ ALARM YÖNETİMİ: marka adları ve biçim simgeleri metin değildir.
# `MARKA` listesi dar tutulur ve her girdi bir KARARDIR — "bu dize bilerek
# çevrilmiyor" demektir.
MARKA = {
    "AURORA 2048", "BIBO DASH", "BİBO MARKET", "CARD ROYALE", "ON AIR",
    "OKEY", "REKLAM", "HYPE 0", "HYPE %d",
    # "II" bir DURAKLAT SİMGESİDİR (iki dikey çubuk), kelime değil.
    "II",
    # night-hunt dokunma düğmeleri: HAM ANAHTAR bilerek yazılır, çeviriyi
    # Godot `atr()` ile kendisi yapar (dil değişince güncellenen tek kalıp).
    "ATEŞ", "ŞARJ", "SİLAH", "OTO", "ELLE", "YENİDEN BAŞLA",
    # "PAYANDA" MARKANIN KENDİSİDİR ve bilerek çevrilmiyor. Sözcük Türkçe
    # (bir yapıyı ayakta tutan destek) ve ayırt edici unsur odur; çevirmek
    # markayı beş ayrı markaya bölerdi. Anlamı çevrilmek yerine KÜNYE
    # EKRANINDA her dilde açıklanıyor ("Payanda bir yapıyı ayakta tutan
    # destektir" → beş dilde çevrili). Karar `docs/LEGAL_IP_CHECK.md` §10.
    "PAYANDA",
    # "İlmek" MARKANIN KENDİSİDİR — PAYANDA ile aynı karar, aynı gerekçe.
    # Sözcük Türkçe (dokumanın en küçük birimi, halının düğümü) ve ayırt
    # edici unsur odur; çevirmek markayı beş ayrı markaya bölerdi ve ad
    # taraması tam da o ayırt ediciliğe dayanıyor. Anlamı KÜNYE EKRANINDA
    # beş dilde açıklanıyor ("İlmek: dokumanın en küçük birimi — halının
    # düğümü."). Karar `docs/LEGAL_IP_CHECK.md` §11.
    # ⚠ KARŞILAŞTIRMA BİREBİR: `v not in MARKA`. Önce yalnız "İLMEK"
    # yazdım ve kapı kırmızı kaldı — oyundaki dize "İlmek". Kelime
    # markası kapak ekranında küçük harfli yazılıyor (okunurluk) ve araç
    # dizeyi büyütmüyor. İki biçim de listede.
    "İLMEK", "İlmek",
}
HARF = re.compile(r"[A-Za-zÇĞİÖŞÜçğıöşü]{2,}")
## Biçim belirteçleri (`%d`, `%.2f`, `%s`) ve BBCode etiketleri ([center], [/b])
## HARF İÇERİR ama METİN DEĞİLDİR. Ölçmeden önce çıkarılırlar, yoksa saf
## şablonlar ("%s%s  %d/%d   %ds", "[center]%s[/center]") yanlış alarm üretir.
BICIM = re.compile(r"%[-+#0 ]*[0-9*]*(?:\.[0-9*]+)?[difFeEgGsxXoc%]|\[/?[a-zA-Z][^\]]*\]")


def _metin_mi(v: str) -> bool:
    return bool(HARF.search(BICIM.sub("", v)))


def _cevirmeyen_yardimcilar(metin: str) -> dict:
    """{fonksiyon adı: {`.text`e ham geçen parametre indeksleri}}"""
    sat = metin.split("\n")
    bulunan = {}
    for i, l in enumerate(sat):
        m = IMZA.match(l)
        if not m:
            continue
        params = [x.split(":")[0].split("=")[0].strip()
                  for x in m.group(2).split(",") if x.strip()]
        j = i + 1
        govde = []
        while j < len(sat) and not IMZA.match(sat[j]):
            govde.append(sat[j])
            j += 1
        g = "\n".join(govde)
        idx = set()
        for k, pad in enumerate(params):
            if re.search(r"\.text\s*=\s*" + re.escape(pad) + r"\b", g) \
                    and not re.search(r"\btr\(\s*" + re.escape(pad) + r"\s*[,)]", g):
                idx.add(k)
        if idx:
            bulunan[m.group(1)] = idx
    return bulunan


def ham_metin_denetle(oyun: pathlib.Path) -> list:
    dosyalar = sorted((oyun / "scripts").rglob("*.gd"))
    tum = {}
    for p in dosyalar:
        tum.update(_cevirmeyen_yardimcilar(p.read_text(encoding="utf-8")))
    bulgu = []
    desen = re.compile(r"\b(" + "|".join(re.escape(a) for a in tum) + r")\s*\(") \
        if tum else None
    for p in dosyalar:
        metin = p.read_text(encoding="utf-8")
        for i, satir in enumerate(metin.split("\n"), 1):
            if satir.strip().startswith("#"):
                continue
            # 1) doğrudan `.text = "..."`
            for m in re.finditer(r'\.text\s*=\s*"((?:[^"\\]|\\.)*)"', satir):
                v = m.group(1)
                if _metin_mi(v) and v not in MARKA:
                    bulgu.append((str(p.relative_to(oyun)), i, v))
            # 2) çevirmeyen yardımcıya ham metin
            if desen is None or re.match(r"^\s*func\s", satir):
                continue
            for m in desen.finditer(satir):
                args = _argumanlar(satir[m.end():])
                for k in tum[m.group(1)]:
                    if k >= len(args):
                        continue
                    lm = DUZ_METIN.match(args[k])
                    if lm and _metin_mi(lm.group(1)) and lm.group(1) not in MARKA:
                        bulgu.append((str(p.relative_to(oyun)), i, lm.group(1)))
    return bulgu


def denetle() -> int:
    hata = 0
    for oyun in sorted((KOK / "games").iterdir()):
        if not oyun.is_dir():
            continue
        diller = _sozluk_diller(oyun)
        if not diller:
            continue
        sozluk = set().union(*diller.values())
        eksik = {}

        def _ara(anahtar: str, dosya: str, sat: int) -> None:
            """Anahtar HANGİ dillerde yok? Hiçbirinde yoksa da, birinde de."""
            yok = sorted(d for d, k in diller.items() if anahtar not in k)
            if yok:
                eksik.setdefault(anahtar, (dosya, sat, ",".join(yok)))

        for p in sorted((oyun / "scripts").rglob("*.gd")):
            metin = p.read_text(encoding="utf-8")
            for i, satir in enumerate(metin.split("\n"), 1):
                s = satir.strip()
                if s.startswith("#"):
                    continue
                for k in TR_CAGRI.findall(satir):
                    if k == "":
                        continue
                    _ara(k, str(p.relative_to(oyun)), i)
        for k, v in yardimci_denetle(oyun, sozluk).items():
            _ara(k, v[0], v[1])
        ham = ham_metin_denetle(oyun)
        if ham:
            print("[anahtar] %-14s %d ÇEVRİLMEMİŞ ham metin" % (oyun.name, len(ham)))
            for dosya, sat, v in ham[:10]:
                print("   %s:%d  %r — `tr()`den geçmiyor" % (dosya, sat, v[:52]))
            hata += len(ham)
        if eksik:
            print("[anahtar] %-14s %d eksik" % (oyun.name, len(eksik)))
            for k, (dosya, sat, yok) in sorted(eksik.items())[:12]:
                print("   %s:%d  tr(%r)  → eksik dil: %s" % (dosya, sat, k[:52], yok))
            if len(eksik) > 12:
                print("   ... ve %d tane daha" % (len(eksik) - 12))
            hata += len(eksik)
    print("[anahtar] toplam %d eksik anahtar" % hata)
    return 1 if hata else 0


if __name__ == "__main__":
    sys.exit(denetle())

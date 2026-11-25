#!/usr/bin/env python3
"""Card Royale — 48 TEMANIN DETERMİNİSTİK ÜRETİCİSİ.

    python3 games/card-royale/tools/tema_uret.py --yaz

NE ÜRETİR
─────────
1. `scripts/systems/theme_store.gd` içindeki `SALONLAR` ve `THEMES` tablolarını
   (işaretli blokların arası değiştirilir, dosyanın geri kalanına dokunulmaz).
2. `scripts/systems/loc.gd` içindeki dört dilin (en/de/es/fr) tema + salon adı
   karşılıklarını.

NEDEN ÜRETİCİ — ELLE YAZILMADI
──────────────────────────────
48 rengi elle seçmek iki hataya davetiye: (a) tonlar birbirine yakın düşer ve
göz ayırt edemez, (b) parlaklık bandı kayar ve kart masanın üstünde okunmaz.
Üretici her rengi HEDEF PARLAKLIĞA ikili aramayla oturtur, sonra tüm kontrast
oranlarını ölçer; eşiği geçmeyen tek tema varsa çıkış kodu 1 verir ve yazmaz.
Rastgelelik yok: her şey (salon, ton) indeksinden türer, yeniden koşu aynı
çıktıyı verir.

İKİ ALGISAL EKSEN — TON TEK BAŞINA YETMEZ
─────────────────────────────────────────
Bu depoda 104 kozmetik yalnız tondan türetildiği için ayırt edilememişti.
Burada eksen ikidir:
  · TON        — 12 taş adı, hue çemberine yayılmış (adım ≈ 55–70°).
  · YÜZEY/IŞIK — 8 salon; her salonun kendi felt deseni (keçe / dokuma / ahşap
                 damarı / fırça izi / mermer damarı / deri gözeneği / kadife havı
                 / neon ızgara), kendi ışık kurulumu (spot gücü, vinyet, ışık
                 konumu) ve kendi kart-arkası motifi var.
Yani iki tema aynı tonda olsa bile GRİ TONDA bile birbirinden ayrılır: desen
frekansı ve yönü farklıdır.
"""
from __future__ import annotations

import argparse
import colorsys
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[1]

# ── ÖLÇÜM YARDIMCILARI ──────────────────────────────────────────────────────


def _lin(u: float) -> float:
    return u / 12.92 if u <= 0.04045 else ((u + 0.055) / 1.055) ** 2.4


def wcag_l(c: tuple[float, float, float]) -> float:
    r, g, b = c
    return 0.2126 * _lin(r) + 0.7152 * _lin(g) + 0.0722 * _lin(b)


def kontrast(a, b) -> float:
    la, lb = wcag_l(a), wcag_l(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def godot_lum(c) -> float:
    """Godot `Color.get_luminance()` — sRGB değerleri üstünde, doğrusallaştırmadan.
    `value_scale.gd::band_of` bu formülü kullanıyor; band karşılaştırması için
    WCAG parlaklığı DEĞİL bu kullanılmalı."""
    r, g, b = c
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def hex_of(c) -> str:
    return "#%02X%02X%02X" % tuple(max(0, min(255, round(x * 255))) for x in c)


def h2r(h: str):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def hsv_hedef(hue_deg: float, sat: float, hedef_lum: float):
    """Verilen ton+doygunlukta, Godot parlaklığı `hedef_lum` olan rengi bulur.

    NEDEN İKİLİ ARAMA: HSV'nin V'si parlaklık DEĞİLDİR — aynı V'de sarı 0.93,
    mavi 0.11 parlaklık verir. V'yi sabit yazmak tonlar arasında iki kat
    parlaklık farkı bırakır ve değer yapısı (value_scale.gd) çöker."""
    lo, hi = 0.0, 1.0
    for _ in range(40):
        mid = (lo + hi) * 0.5
        c = colorsys.hsv_to_rgb(hue_deg / 360.0, sat, mid)
        if godot_lum(c) < hedef_lum:
            lo = mid
        else:
            hi = mid
    return colorsys.hsv_to_rgb(hue_deg / 360.0, sat, (lo + hi) * 0.5)


# ── TON SÖZLÜĞÜ — hue çemberine sıralı 12 taş ───────────────────────────────
# (tr, en, de, es, fr, hue°)
TONLAR = [
    ("Mercan", "Coral", "Korallen", "Coral", "Corail", 12),
    ("Bakır", "Copper", "Kupfer", "Cobre", "Cuivre", 26),
    ("Amber", "Amber", "Bernstein", "Ámbar", "Ambre", 42),
    ("Zeytin", "Olive", "Oliven", "Oliva", "Olive", 80),
    ("Yosun", "Moss", "Moos", "Musgo", "Mousse", 108),
    ("Zümrüt", "Emerald", "Smaragd", "Esmeralda", "Émeraude", 155),
    ("Turkuaz", "Turquoise", "Türkis", "Turquesa", "Turquoise", 182),
    ("Safir", "Sapphire", "Saphir", "Zafiro", "Saphir", 205),
    ("Kobalt", "Cobalt", "Kobalt", "Cobalto", "Cobalt", 230),
    ("Menekşe", "Violet", "Veilchen", "Violeta", "Violette", 262),
    ("Ametist", "Amethyst", "Amethyst", "Amatista", "Améthyste", 288),
    ("Yakut", "Ruby", "Rubin", "Rubí", "Rubis", 350),
]

# ── SALONLAR — İKİNCİ EKSEN ─────────────────────────────────────────────────
# ad(tr,en,de,es,fr) · yüzey kodu (felt.gdshader deseni) · motif (card_art arka
# deseni) · ışık (spot gücü, vinyet, ışık konumu) · renk profili · rozet eşiği.
#
# `sonek_*` tema adının ikinci kelimesi olur: "Zümrüt Dokuma" / "Emerald Weave".
SALONLAR = [
    # 0 — MİRAS SALON. Renkleri ve çizimi BİREBİR eskisi gibi kalır; görsel
    # regresyon taban kareleri ve kayıtlı `theme_idx` bozulmasın diye dokunulmaz.
    dict(ad=("Klasik Salon", "Classic Room", "Klassik-Salon", "Salón Clásico", "Salon Classique"),
         sonek=None, yuzey=0, motif=0, spot=0.07, vinyet=0.42, isik=(0.50, 0.30),
         rozet=0, miras=True),
    dict(ad=("Dokuma Loca", "Weave Lounge", "Gewebe-Loge", "Sala Tejida", "Loge Tissée"),
         sonek=("Dokuma", "Weave", "Gewebe", "Tejido", "Tissage"),
         yuzey=1, motif=1, spot=0.10, vinyet=0.30, isik=(0.50, 0.26), rozet=6,
         top_l=0.270, top_s=0.38, bot_l=0.102, bot_s=0.46,
         back_l=0.200, back_s=0.46, back_dh=18, acc_l=0.620, acc_s=0.55,
         face="#FAF7F0", border_l=0.845, border_h=42, border_s=0.10,
         red="#D83A34", black="#23262E"),
    dict(ad=("Cilalı Ahşap", "Polished Oak", "Poliertes Holz", "Roble Pulido", "Chêne Poli"),
         sonek=("Ahşap", "Oak", "Holz", "Roble", "Chêne"),
         yuzey=2, motif=2, spot=0.13, vinyet=0.46, isik=(0.50, 0.22), rozet=14,
         top_l=0.240, top_s=0.48, bot_l=0.086, bot_s=0.56,
         back_l=0.172, back_s=0.52, back_dh=-14, acc_l=0.580, acc_s=0.70,
         face="#FBF6EA", border_l=0.860, border_h=36, border_s=0.16,
         red="#D2372F", black="#241F1A"),
    dict(ad=("Fırçalı Metal", "Brushed Steel", "Gebürsteter Stahl", "Acero Cepillado", "Acier Brossé"),
         sonek=("Metal", "Steel", "Stahl", "Acero", "Acier"),
         yuzey=3, motif=3, spot=0.16, vinyet=0.50, isik=(0.50, 0.18), rozet=24,
         top_l=0.212, top_s=0.26, bot_l=0.076, bot_s=0.28,
         back_l=0.156, back_s=0.26, back_dh=6, acc_l=0.700, acc_s=0.28,
         face="#F7F9FC", border_l=0.880, border_h=210, border_s=0.07,
         red="#CE3540", black="#1E2229"),
    dict(ad=("Mermer Kule", "Marble Tower", "Marmorturm", "Torre de Mármol", "Tour de Marbre"),
         sonek=("Mermer", "Marble", "Marmor", "Mármol", "Marbre"),
         yuzey=4, motif=4, spot=0.05, vinyet=0.24, isik=(0.50, 0.34), rozet=36,
         top_l=0.300, top_s=0.20, bot_l=0.120, bot_s=0.22,
         back_l=0.220, back_s=0.24, back_dh=-8, acc_l=0.660, acc_s=0.40,
         face="#FCFAF6", border_l=0.900, border_h=44, border_s=0.06,
         red="#D33A38", black="#22252C"),
    dict(ad=("Deri Kulüp", "Leather Club", "Leder-Klub", "Club de Cuero", "Club de Cuir"),
         sonek=("Deri", "Leather", "Leder", "Cuero", "Cuir"),
         yuzey=5, motif=5, spot=0.11, vinyet=0.55, isik=(0.30, 0.42), rozet=50,
         top_l=0.190, top_s=0.42, bot_l=0.070, bot_s=0.52,
         back_l=0.140, back_s=0.48, back_dh=12, acc_l=0.560, acc_s=0.62,
         face="#F8F2E6", border_l=0.820, border_h=34, border_s=0.18,
         red="#CE3B33", black="#221E1C"),
    dict(ad=("Kadife Gece", "Velvet Night", "Samtnacht", "Noche de Terciopelo", "Nuit de Velours"),
         sonek=("Kadife", "Velvet", "Samt", "Terciopelo", "Velours"),
         yuzey=6, motif=6, spot=0.18, vinyet=0.62, isik=(0.50, 0.34), rozet=68,
         top_l=0.172, top_s=0.52, bot_l=0.056, bot_s=0.62,
         back_l=0.126, back_s=0.56, back_dh=-20, acc_l=0.600, acc_s=0.68,
         face="#FBF7EF", border_l=0.850, border_h=40, border_s=0.13,
         red="#DC3C39", black="#201F27"),
    dict(ad=("Neon Cam", "Neon Glass", "Neonglas", "Vidrio Neón", "Verre Néon"),
         sonek=("Neon", "Neon", "Neon", "Neón", "Néon"),
         yuzey=7, motif=7, spot=0.09, vinyet=0.38, isik=(0.50, 0.28), rozet=90,
         top_l=0.156, top_s=0.34, bot_l=0.050, bot_s=0.44,
         back_l=0.116, back_s=0.40, back_dh=24, acc_l=0.780, acc_s=0.72,
         face="#F4F8FF", border_l=0.900, border_h=196, border_s=0.09,
         red="#E0424A", black="#1B1F2A"),
]

# Salon 0 — mevcut altı tema, HARFİ HARFİNE korunur.
MIRAS = [
    dict(name="Klasik Yeşil", felt_top="#175030", felt_bot="#082414",
         border="#E3DCCC", back="#12414F", back_accent="#46C2D2"),
    dict(name="Gece Mavisi", felt_top="#14315C", felt_bot="#071426",
         border="#CBD8E8", back="#0E2A4A", back_accent="#4A90D9"),
    dict(name="Bordo Kadife", felt_top="#5A1A22", felt_bot="#240A0E",
         border="#E8CFA8", back="#3A0E14", back_accent="#D9A441", face="#FBF6EC"),
    dict(name="Kömür & Altın", felt_top="#2B2E33", felt_bot="#121316",
         border="#D9C48A", back="#1A1C20", back_accent="#E0B84A", face="#F6F3EC"),
    dict(name="Mor Alacakaranlık", felt_top="#3A1E5C", felt_bot="#160A26",
         border="#DCC9E8", back="#2A123F", back_accent="#B44AD9"),
    dict(name="Ahşap Masa", felt_top="#5C3A1E", felt_bot="#26160A",
         border="#E8D2A8", back="#4A2E14", back_accent="#C0782E", face="#FBF6EC"),
]

# Tema başına salon içi ton adımı — 12 tonluk çemberde iki basamak ≈ 55–70°.
TON_INDEKS = lambda s, k: (s * 5 + k * 2) % 12          # noqa: E731

# ── EŞİKLER — MEVCUT ALTI TEMANIN ÖLÇÜLEN DEĞERLERİNDEN TÜRETİLDİ ───────────
# (ölçüm: bu betiğin `--olc` kipi; parantezdeki sayı mevcut EN KÖTÜ tema)
ESIK = {
    "yuz_felt": 4.5,      # kart yüzü / masa            (mevcut en kötü 8.89)
    "kirmizi_yuz": 3.5,   # kırmızı takım / kart yüzü   (4.14)
    "siyah_yuz": 7.0,     # siyah takım / kart yüzü     (13.65)
    "kirmizi_siyah": 2.5,  # kırmızı / siyah ayrımı     (3.30)
    "aksan_arka": 3.0,    # arka deseni / kart arkası   (3.53)
    "aksan_felt": 2.5,    # kart arkası aksanı / masa   (2.87)
    "ad_felt": 4.5,       # tema adı etiketi / masa     (6.80)
    "secim_felt": 3.0,    # seçili pul çerçevesi / masa (7.27)
}


def tema_uret() -> list[dict]:
    temalar: list[dict] = []
    for t in MIRAS:
        d = dict(t)
        d["salon"] = 0
        d["rozet"] = 0
        temalar.append(d)
    for s in range(1, len(SALONLAR)):
        S = SALONLAR[s]
        for k in range(6):
            ti = TON_INDEKS(s, k)
            ton = TONLAR[ti]
            hue = float(ton[5])
            ft = hsv_hedef(hue, S["top_s"], S["top_l"])
            fb = hsv_hedef(hue, S["bot_s"], S["bot_l"])
            bk = hsv_hedef((hue + S["back_dh"]) % 360, S["back_s"], S["back_l"])
            ac = hsv_hedef((hue + S["back_dh"] * 0.5) % 360, S["acc_s"], S["acc_l"])
            bo = hsv_hedef(S["border_h"], S["border_s"], S["border_l"])
            temalar.append(dict(
                name="%s %s" % (ton[0], S["sonek"][0]),
                salon=s, rozet=S["rozet"] + k * 2,
                felt_top=hex_of(ft), felt_bot=hex_of(fb), border=hex_of(bo),
                back=hex_of(bk), back_accent=hex_of(ac), face=S["face"],
                red=S["red"], black=S["black"]))
    return temalar


def olc(t: dict) -> dict:
    ft = h2r(t["felt_top"])
    fb = h2r(t["felt_bot"])
    yuz = h2r(t.get("face", "#FBF8F0"))
    kir = h2r(t.get("red", "#D83A34"))
    siy = h2r(t.get("black", "#23262E"))
    ark = h2r(t["back"])
    aks = h2r(t["back_accent"])
    ad = tuple(c + (1 - c) * 0.65 for c in aks)      # hub.gd: accent.lightened(0.65)
    return {
        "yuz_felt": kontrast(yuz, ft),
        "kirmizi_yuz": kontrast(kir, yuz),
        "siyah_yuz": kontrast(siy, yuz),
        "kirmizi_siyah": kontrast(kir, siy),
        "aksan_arka": kontrast(aks, ark),
        "aksan_felt": kontrast(aks, ft),
        "ad_felt": kontrast(ad, ft),
        "secim_felt": kontrast(h2r("#FFE07A"), ft),
        "_ftop_lum": godot_lum(ft),
        "_fbot_lum": godot_lum(fb),
        "_yuz_lum": godot_lum(yuz),
    }


def denetle(temalar: list[dict]) -> list[str]:
    hata: list[str] = []
    for t in temalar:
        m = olc(t)
        for k, e in ESIK.items():
            if m[k] < e:
                hata.append("%s: %s %.2f < %.2f" % (t["name"], k, m[k], e))
        if m["_fbot_lum"] >= m["_ftop_lum"]:
            hata.append("%s: felt alt (%.3f) üstten koyu DEĞİL (%.3f)"
                        % (t["name"], m["_fbot_lum"], m["_ftop_lum"]))
        # value_scale.gd::audit — kahraman (kart) oyun alanından (masa) AÇIK olmalı
        if m["_yuz_lum"] <= m["_ftop_lum"]:
            hata.append("%s: DEĞER İLİŞKİSİ TERS — kart %.2f ≤ masa %.2f"
                        % (t["name"], m["_yuz_lum"], m["_ftop_lum"]))
        if not (0.10 <= m["_ftop_lum"] <= 0.45):
            hata.append("%s: masa parlaklığı %.3f — 0.10–0.45 dışı"
                        % (t["name"], m["_ftop_lum"]))
    # ── AYIRT EDİLEBİLİRLİK: her çift en az bir eksende ayrılmalı ───────────
    for i in range(len(temalar)):
        for j in range(i + 1, len(temalar)):
            a, b = temalar[i], temalar[j]
            if a["salon"] != b["salon"]:
                continue                      # yüzey/ışık ekseni zaten ayırıyor
            ca, cb = h2r(a["felt_top"]), h2r(b["felt_top"])
            ha = colorsys.rgb_to_hsv(*ca)
            hb = colorsys.rgb_to_hsv(*cb)
            dh = abs(ha[0] - hb[0])
            dh = min(dh, 1.0 - dh)
            dv = abs(godot_lum(ca) - godot_lum(cb))
            ds = abs(ha[1] - hb[1])
            # TON TEK BAŞINA SAYILMAZ: doygunluğu düşük iki yüzeyde 60°'lik
            # ton farkı bile griye yakın okunur. Bu yüzden ton ekseninin
            # geçerli sayılması için her iki rengin de doygunluğu ≥ 0.15
            # olmalı; değilse parlaklık ya da doygunluk ayırmak zorunda.
            ton_sayilir = dh >= 0.055 and min(ha[1], hb[1]) >= 0.15
            if not ton_sayilir and dv < 0.05 and ds < 0.18:
                hata.append("%s ↔ %s: aynı salonda ayırt edilemez "
                            "(Δton %.3f, doygunluk %.2f/%.2f, Δparlaklık %.3f, "
                            "Δdoygunluk %.3f)"
                            % (a["name"], b["name"], dh, ha[1], hb[1], dv, ds))
    return hata


# ── GDScript / loc.gd metni ────────────────────────────────────────────────

def gd_salonlar() -> str:
    sat = []
    for i, S in enumerate(SALONLAR):
        sat.append('\t{"ad": "%s", "yuzey": %d, "motif": %d, "spot": %.2f, '
                   '"vinyet": %.2f, "isik": Vector2(%.2f, %.2f), "rozet": %d},'
                   % (S["ad"][0], S["yuzey"], S["motif"], S["spot"],
                      S["vinyet"], S["isik"][0], S["isik"][1], S["rozet"]))
    return "\n".join(sat)


def gd_temalar(temalar: list[dict]) -> str:
    sat = []
    for t in temalar:
        p1 = ('\t{"name": "%s", "salon": %d, "rozet": %d,'
              % (t["name"], t["salon"], t["rozet"]))
        p2 = ('\t\t"felt_top": "%s", "felt_bot": "%s", "border": "%s",'
              % (t["felt_top"], t["felt_bot"], t["border"]))
        p3 = '\t\t"back": "%s", "back_accent": "%s"' % (t["back"], t["back_accent"])
        for k in ("face", "red", "black"):
            if k in t:
                p3 += ', "%s": "%s"' % (k, t[k])
        p3 += "},"
        sat.append("%s\n%s\n%s" % (p1, p2, p3))
    return "\n".join(sat)


def loc_satirlari(temalar: list[dict], dil: int) -> str:
    """dil: 1=en 2=de 3=es 4=fr (TONLAR/SALONLAR demetlerindeki indeks)."""
    ciftler: list[tuple[str, str]] = []
    for S in SALONLAR:
        ciftler.append((S["ad"][0], S["ad"][dil]))
    for s in range(1, len(SALONLAR)):
        S = SALONLAR[s]
        for k in range(6):
            ton = TONLAR[TON_INDEKS(s, k)]
            tr_ad = "%s %s" % (ton[0], S["sonek"][0])
            if dil in (3, 4):      # es/fr: yüzey adı önce, ton sonra
                ce = "%s %s" % (S["sonek"][dil], ton[dil])
            elif dil == 2:         # de: birleşik ad
                ce = "%s-%s" % (ton[dil], S["sonek"][dil])
            else:
                ce = "%s %s" % (ton[dil], S["sonek"][dil])
            ciftler.append((tr_ad, ce))
    out = []
    for i in range(0, len(ciftler), 2):
        par = ciftler[i:i + 2]
        out.append("\t" + " ".join('"%s": "%s",' % (a, b) for a, b in par))
    return "\n".join(out)


def _blok_degistir(metin: str, ad: str, yeni: str) -> str:
    bas = "# <%s>" % ad
    son = "# </%s>" % ad
    i = metin.find(bas)
    j = metin.find(son)
    if i < 0 or j < 0:
        raise SystemExit("İŞARET YOK: %s" % ad)
    i = metin.index("\n", i) + 1              # başlangıç işaretinden SONRAKİ satır
    k = metin.rfind("\n", 0, j) + 1           # bitiş işaretinin satır başı
    return metin[:i] + yeni + "\n" + metin[k:]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--yaz", action="store_true")
    ap.add_argument("--olc", action="store_true")
    a = ap.parse_args()
    temalar = tema_uret()
    hatalar = denetle(temalar)
    if a.olc:
        bas = ["tema", "salon"] + [k for k in ESIK]
        print("%-24s%-6s" % (bas[0], bas[1]) + "".join("%>13s" % "" for _ in []))
        print("%-24s%-6s" % ("tema", "sln") + "".join("%13s" % k for k in ESIK))
        for t in temalar:
            m = olc(t)
            print("%-24s%-6d" % (t["name"], t["salon"])
                  + "".join("%13.2f" % m[k] for k in ESIK))
    if hatalar:
        for h in hatalar:
            print("HATA: %s" % h)
        return 1
    print("48 tema · %d salon · tüm eşikler geçildi" % len(SALONLAR))
    if a.yaz:
        ts = KOK / "scripts" / "systems" / "theme_store.gd"
        m = ts.read_text(encoding="utf-8")
        m = _blok_degistir(m, "URETILEN_SALONLAR", gd_salonlar())
        m = _blok_degistir(m, "URETILEN_TEMALAR", gd_temalar(temalar))
        ts.write_text(m, encoding="utf-8")
        lc = KOK / "scripts" / "systems" / "loc.gd"
        t2 = lc.read_text(encoding="utf-8")
        for dil, ad in ((1, "EN"), (2, "DE"), (3, "ES"), (4, "FR")):
            t2 = _blok_degistir(t2, "URETILEN_TEMA_ADLARI_%s" % ad,
                                loc_satirlari(temalar, dil))
        lc.write_text(t2, encoding="utf-8")
        print("yazıldı: %s · %s" % (ts.name, lc.name))
    return 0


if __name__ == "__main__":
    sys.exit(main())

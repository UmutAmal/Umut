#!/usr/bin/env python3
"""Çeviri BİÇİM BELİRTEÇLERİ denetimi.

NEDEN: `tr("%s grubundan %d varyantta el kazan") % [ad, sayi]` çağrısında
argümanlar SIRAYLA doldurulur. Çeviri "%d ... %s" diye SIRAYI DEĞİŞTİRİRSE
ilk yer tutucu yanlış TÜRDE değer alır, biçimlendirme çöker ve ekranda HAM
kalıp görünür ("Win a hand in %d variant... from the %s group").

Bu 2026-08-30'da CİHAZDA yakalandı; derleme de testler de sessizdi, çünkü
hata çalışma anında ve yalnız o dilde oluşuyor.

DENETİM: her çeviri, kaynak anahtarla AYNI belirteç dizisini AYNI SIRADA
içermeli. `%%` (kaçış) yok sayılır.

Kapsam: loc.gd sözlüğü olan oyunlar + locale/ui.csv kullananlar.
"""
import csv
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
# BOŞLUK BAYRAĞI YOK. printf'te `% d` geçerlidir ama bu depoda `%` çoğu yerde
# YÜZDE İŞARETİ olarak geçiyor ("+%25 güç", "FEVER %15 HIZLI"). Boşluğu bayrak
# saymak bunları belirteç sanıp 12 yanlış alarm üretmişti.
BELIRTEC = re.compile(r'%(?:%|[-+#0]*[0-9*]*(?:\.[0-9*]+)?[difFeEgGsxXoc])')


def _dizi(metin: str):
    """Kalıptaki belirteçleri sırayla döndür; `%%` atılır."""
    return [b for b in BELIRTEC.findall(metin) if b != "%%"]


def _tur(b: str) -> str:
    """Belirteci TÜR sınıfına indirge: sayı mı, dize mi."""
    son = b[-1]
    if son in "difFeEgG":
        return "sayi"
    if son in "xXoc":
        return "tamsayi"
    return "dize"


def _loc_sozlukleri(yol: pathlib.Path):
    """loc.gd içinden {dil: {anahtar: deger}} çıkar (kaba ama yeterli ayrıştırma)."""
    s = yol.read_text(encoding="utf-8")
    sat = s.split("\n")
    bloklar, dil, bas = {}, None, None
    for i, l in enumerate(sat):
        m = re.match(r'^"(\w\w)": \{$', l)
        if m:
            dil, bas = m.group(1), i
        elif l == "}," and dil:
            bloklar[dil] = "\n".join(sat[bas + 1:i])
            dil = None
    cikti = {}
    for d, blok in bloklar.items():
        eslesme = re.findall(
            r'"((?:[^"\\]|\\.)*)":\s*\n?\s*"((?:[^"\\]|\\.)*)"', blok)
        cikti[d] = dict(eslesme)
    return cikti


def denetle() -> int:
    hata = 0
    bakilan = 0
    for oyun in sorted((KOK / "games").iterdir()):
        if not oyun.is_dir():
            continue
        loc = oyun / "scripts" / "systems" / "loc.gd"
        if loc.exists():
            for dil, sozluk in _loc_sozlukleri(loc).items():
                for anahtar, deger in sozluk.items():
                    bakilan += 1
                    a, b = _dizi(anahtar), _dizi(deger)
                    if [_tur(x) for x in a] != [_tur(x) for x in b]:
                        print("[biçim] %-14s %s  anahtar=%r" % (oyun.name, dil, anahtar[:52]))
                        print("        kaynak=%s  çeviri=%s  -> %r" % (a, b, deger[:52]))
                        hata += 1
        csv_yol = oyun / "locale" / "ui.csv"
        if csv_yol.exists():
            with csv_yol.open(encoding="utf-8") as f:
                satirlar = list(csv.reader(f))
            if not satirlar:
                continue
            basliklar = satirlar[0][1:]
            for satir in satirlar[1:]:
                if len(satir) < 2:
                    continue
                kaynak = satir[1]
                a = _dizi(kaynak)
                for j, deger in enumerate(satir[2:], start=1):
                    bakilan += 1
                    b = _dizi(deger)
                    if [_tur(x) for x in a] != [_tur(x) for x in b]:
                        dil = basliklar[j] if j < len(basliklar) else "?"
                        print("[biçim] %-14s %s  anahtar=%r" % (oyun.name, dil, satir[0][:52]))
                        print("        kaynak=%s  çeviri=%s" % (a, b))
                        hata += 1
    print("[biçim] %d çeviri denetlendi · %d uyuşmazlık" % (bakilan, hata))
    return 1 if hata else 0


if __name__ == "__main__":
    sys.exit(denetle())


# ═══════════════════════════════════════════════════════════════════════════
# KAÇIŞ DİZİLERİ — kaynakla çeviri AYNI satır sonlarını taşımalı
# ═══════════════════════════════════════════════════════════════════════════
#
# Biçim belirteçlerini denetlemek yetmiyor. Bulundu (2026-09-24, Almanca gözle
# tur): Blackjack ekranında oyuncu şunu görüyordu —
#
#     \nGEBER: ?      DU: 0
#
# Kaynakta `"%s\nKRUPİYE: ..."` (tek ters bölü, gerçek satır sonu) yazarken
# Almanca/İspanyolca/Fransızca karşılıklarında `"%s\\nGEBER: ..."` (ÇİFT ters
# bölü) vardı. GDScript bunu satır sonu değil, iki harf olarak basıyor: ekranda
# `\n` yazıyor. İngilizce doğruydu, üç dil bozuktu — yani tek dile bakan göz
# kaçırır.
#
# `%d`/`%s` denetimi bunu göremez çünkü belirteçler eşit; farklı olan KAÇIŞ.
KACIS = re.compile(r'\\+n')


def _kacis_sayisi(dize: str) -> int:
    """Gerçek satır sonu sayısı: tek `\\n` sayılır, çift `\\\\n` sayılmaz."""
    return sum(1 for m in KACIS.finditer(dize) if (len(m.group(0)) - 1) % 2 == 0)


def kacis_denetle(kaynak: str, ceviri: str) -> str:
    a, b = _kacis_sayisi(kaynak), _kacis_sayisi(ceviri)
    if a != b:
        return "satır sonu sayısı farklı (kaynak %d, çeviri %d)" % (a, b)
    # çift ters bölü çeviride EKRANDA görünür — kaynakta yoksa kusurdur
    if "\\\\n" in ceviri and "\\\\n" not in kaynak:
        return "çeviride ÇİFT ters bölü var — ekranda `\\n` olarak yazılır"
    return ""

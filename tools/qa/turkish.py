#!/usr/bin/env python3
"""Umuty QA — TÜRKÇE METİN DENETÇİSİ.

NEDEN VAR: kullanıcı "krediler kelimesi çok saçma ve kullandığımız Türkçe biraz
garip kaçıyor" dedi. Tek tek gözle bakmak 450+ satırda güvenilmez; bu araç dört
somut kusuru sayıyla bulur:

  1. ÇEVRİLMEMİŞ  — Türkçe hücre İngilizceyle birebir aynı (SFX, OK, COMBO…)
  2. YANLIŞ TERİM — Türkçede başka anlama gelen karşılıklar. En bilineni:
     "krediler" = finansal kredi. Oyun/film jeneriğinin Türkçesi KÜNYE'dir.
  3. TUTARSIZ TERİM — aynı kavram için farklı kelimeler (MENÜ / ANA MENÜ)
  4. KARIŞIK BÜYÜK-KÜÇÜK — aynı bağlamdaki düğmelerin bazısı BÜYÜK, bazısı küçük

⚠ 2026-10-31 — KAPSAM YARIMDI: araç yalnız `games/*/locale/*.csv` tarıyordu
ve o dosya **sekiz oyunun dördünde** var (bibo-bash · bibo-dash · bibo-market ·
bibo-tumble). Diğer dördü (aurora-2048 · card-royale · night-hunt ·
okey-classic) çeviriyi `scripts/systems/loc.gd` içinde **kaynak-dize-anahtar**
sözlüğüyle tutuyor:

    "YENİDEN BAŞLA": "PLAY AGAIN",     # anahtar, Türkçe metnin KENDİSİ

Yani deponun yarısı hiç taranmıyordu ve kapı yine "0 sorun" basıyordu.
Artık iki mekanizma da taranıyor, ve `loc.gd` tarafına beşinci bir denetim
eklendi:

  5. EKSİK DİL — `en` bloğunda olan anahtar `de`/`es`/`fr` bloğunda yok.
     `anahtar.py` bunu göremez (o, BİLDİRİLEN anahtarları denetler; burada
     anahtar bildirilmiyor, kaynak dizenin kendisi anahtar). Bir dilde eksik
     anahtar, o dilde Türkçe metin gösterir ve hiçbir kapı görmezdi.

Kullanım: python3 tools/qa/turkish.py
"""
import csv, glob, collections, sys, re, pathlib

# Türkçede yanlış/garip kaçan karşılıklar → doğrusu
YANLIS = {
    "krediler": "künye",                 # 'kredi' finansal terim; jenerik = künye
    "kredi̇ler": "künye",
    "mola": "duraklat",                  # 'mola' dinlenme arası; oyun duraklatma değil
    "sfx": "ses efektleri",
    "skor": None,                        # yaygın, kabul
}
# aynı kavram → tek terim olmalı
ESANLAM = [
    {"menü", "ana menü"},
    # NOT: "tekrar" (genel yeniden dene) ile "tekrar koş" (koşu oyununa özgü) KASITLI
    # olarak farklıdır; eş anlamlı sayılmaz. İlk sürümde yanlış pozitif veriyordu.
]

## ── İKİ DİLDE AYNI OLMASI DOĞRU OLAN SÖZCÜKLER ──────────────────────────
##
## Denetim "Türkçe hücre İngilizceyle birebir aynı" olanı çevrilmemiş sayar.
## Ama bazı sözcüklerin aynı kalması DOĞRUDUR ve bunları çevirmek kusur
## olurdu. Muafiyet açık ve greplenebilir tutuluyor ki liste denetlenebilsin:
##     grep -n "AYNI_KALIR" tools/qa/turkish.py
##
## Her kalemin gerekçesi yazılı — gerekçesiz muafiyet, denetimden beterdir.
AYNI_KALIR = {
    # ÖZEL AD: Mayıs, bibo-market'in çırak karakteri. Satır komşuları
    # kanıtlıyor: "MAYIS'IN GÖZÜ" → "MAYIS'S EYE", "MAYIS' BLICK".
    # Özel adlar dillerde aynı kalır; çevirmek karakteri kaybettirir.
    "MAYIS",
    # ÖDÜNÇ SÖZCÜK: "combo" Türkçe oyun dilinde yerleşik ve bibo-bash'in
    # kendi metinlerinde zaten Türkçe tamlamayla kullanılıyor
    # ("COMBO ÇIRAĞI", "COMBO USTASI", "COMBO ŞOVU").
    "COMBO",

    ## ── card-royale (2026-10-31, kapsam genişletilince çıktı) ──────────
    ##
    ## KART OYUNU ÖZEL ADI: bir oyunun adı dillerde aynı kalır. Türk kart
    ## oyuncusu da "Blackjack", "Texas Hold'em", "Scopa" der. İspanyolca
    ## turunda bilerek yerelleştirilenler (BACARÁ · OCHO LOCO) o dilde
    ## YERLEŞİK karşılıkları olduğu için çevrildi; İngilizcede karşılık
    ## zaten aynı sözcük.
    "BACCARAT", "BLACKJACK", "CRAZY EIGHTS", "GIN RUMMY", "RUMMY 500",
    "TEXAS HOLD'EM", "VIDEO POKER", "SCOPA", "YANIV", "TRIPLE MATCH",
    "CCG ARENA", "SET",
    # POKER SÖZLÜĞÜ: Türkçe poker masasında da bu sözcükler kullanılır;
    # "çağır / katla / dönüş / nehir" oyuncunun bildiği terim değil.
    "CALL", "FOLD", "FLOP", "RIVER", "TURN",
    # EL DİZİLİMLERİ: aynı gerekçe. Türk poker masasında "floş", "full",
    # "royal" denir; "DÜZ RENK"/"DOLU EV" hiçbir oyuncunun kullanmadığı
    # uydurma karşılıklar olurdu. 2026-11-25'te eklendi — denetim bunları
    # çevrilmemiş sayıyordu, oysa doğru olan aynı kalmaları.
    "ROYAL FLUSH", "STRAIGHT FLUSH", "FULL HOUSE", "FLUSH",
    # CCG KISALTMASI: ATK/DEF kart üstünde iki-üç karaktere sığmak zorunda
    # ve türün uluslararası kuralı. Türkçeleri (SLD/SAV) hiçbir yerde
    # kullanılmıyor, oyuncuya yabancı gelir.
    "ATK", "DEF",
    # YERLEŞİK ÖDÜNÇ: "bot" Türkçeye girmiş; ELF ve GOLEM Türkçede de
    # aynen yazılır.
    "BOT", "ELF", "GOLEM", "KURIBOH",
    # MEKANİK ETİKETİ, DÜZ METİN DEĞİL: "SET5 + SET2" bir birleşim kalıbı.
    "SET5 + SET2", "SET5 + SET3",
    # OYUN ADI, MEKÂN ADI DEĞİL: "Casino" burada İtalyan kart oyunu
    # *Cassino*nun adıdır (`games/casino/casino_view.gd:24` → `_chrome("CASINO")`
    # oyunun BAŞLIĞI). "KUMARHANE" diye çevirmek oyunu yeniden adlandırmak
    # olurdu — Bakara'ya "bahis" demek gibi. Kart oyunu adları muaf
    # (yukarıdaki BACCARAT · SCOPA · YANIV ile aynı gerekçe).
    "CASINO",
}

## ── ÇEVRİLEBİLİR AMA SAHİBİNİN ZEVK KARARI (muaf TUTULMADI) ────────────
##
## Bunlar kapıda AÇIK kalıyor çünkü Türkçe karşılıkları VAR ve doğal:
##     CASINO → KUMARHANE   ·   ANGEL → MELEK
##     HARPY  → HARPİ       ·   HYDRA → HİDRA
##     MELD   → EL AÇMA     ·   KNOCK → KAPAMA
## Muafiyet yazmak kararı benim vermem olurdu. Anahtarın kendisi Türkçe
## kaynak dize olduğu için değiştirmek dört dil bloğunu ve her çağrı yerini
## birden dokunmayı gerektirir — küçük bir iş değil. Sahibi karar verene
## kadar kapı bu altı maddeyi göstermeye devam eder.


## ── loc.gd SÖZLÜK OKUYUCUSU ─────────────────────────────────────────────
##
## Dosya yapısı: `const LANGS := { "en": { ... }, "de": { ... }, ... }`
## Her blokta `"<türkçe kaynak>": "<çeviri>",` satırları var.
##
## ⚠ NEDEN REGEX VE NEDEN GÜVENLİ: GDScript ayrıştırmıyoruz, yalnız
## `"...": "...",` biçimindeki satırları alıyoruz. Çok satırlı dize ya da
## kaçışlı tırnak varsa o satır ATLANIR — sessizce yanlış saymak yerine
## görmemek yeğdir. Atlanan satır sayısı basılır ki körlük ölçülebilsin.
LOC_BLOK = re.compile(r'^"(en|de|es|fr)":\s*\{', re.M)
## ⚠ İLK SÜRÜM SATIRIN TAMAMINI İSTİYORDU ve card-royale'de 749 satırı
## atlıyordu: bu dosyalarda bir satırda İKİ ÜÇ çift birden duruyor
## ("MASA": "TABLE", "TAŞ": "TILES", "OYUN": "GAME",). Artık satır başına
## TÜM çiftler toplanıyor. Kaçışlı tırnak (\") desene dahil.
LOC_CIFT = re.compile(r'"((?:[^"\\]|\\.)*)"\s*:\s*"((?:[^"\\]|\\.)*)"')
## Körlük ölçütü: blokta kaç `"...":` izi var? Bulunan çiftten fazlası atlanmıştır.
ANAHTAR_IZI = re.compile(r'"(?:[^"\\]|\\.)*"\s*:')


def loc_bloklari(path):
    """loc.gd → {dil: {türkçe_kaynak: çeviri}} ve ayrıştırılamayan çift sayısı.

    ⚠ ÇİFTLER İKİ SATIRA YAYILABİLİYOR — bu araç iki kez bu yüzden eksik
    saydı. Gerçek örnek (card-royale/loc.gd):

        "As Yukarı":
            "Ace Up",

    Satır satır bakan sürüm card-royale'de 153 çifti kaçırıyordu. Bu yüzden
    ayrıştırma SATIR değil BLOK metni üzerinde yapılır; desenin `\s*`'ı satır
    sonunu da yutar. Körlük ölçülebilir kalsın diye blokta geçen `"...":`
    sayısı ile bulunan çift sayısı karşılaştırılır ve fark raporlanır.
    """
    satirlar = pathlib.Path(path).read_text(encoding="utf-8").splitlines()
    metin = "\n".join(satirlar)
    basliklar = [(m.group(1), metin[:m.start()].count("\n")) for m in LOC_BLOK.finditer(metin)]
    if not basliklar:
        return {}, 0

    ## Son bloğun sınırı DOSYA SONU DEĞİL: `fr` bloğundan sonra yüzlerce satır
    ## kod var (set_locale, coverage…). Sınır, blok açıldıktan sonraki ilk
    ## sütun-0 kapanış süslü parantezidir.
    def blok_sonu(b: int) -> int:
        for j in range(b + 1, len(satirlar)):
            if satirlar[j][:1] == "}":
                return j
        return len(satirlar)

    bloklar, atlanan = {}, 0
    for dil, b in basliklar:
        govde = "\n".join(
            h for h in satirlar[b + 1:blok_sonu(b)] if not h.strip().startswith("#")
        )
        ciftler = LOC_CIFT.findall(govde)
        bloklar[dil] = {a: d for a, d in ciftler}
        atlanan += max(0, len(ANAHTAR_IZI.findall(govde)) - len(ciftler))
    return bloklar, atlanan


def loc_cells(path):
    """CSV'nin `cells()` ile AYNI üçlüyü döndürür: (anahtar, tr, en).
    Kaynak-dize-anahtar deseninde anahtar = Türkçe metin, yani tr = anahtar."""
    bloklar, _ = loc_bloklari(path)
    en = bloklar.get("en", {})
    return [(k, k, v) for k, v in en.items()]


def cells(path):
    with open(path, encoding="utf-8") as f:
        rows = list(csv.reader(f))
    head = rows[0]
    ti, ei = head.index("tr"), head.index("en")
    return [(r[0], r[ti], r[ei]) for r in rows[1:] if len(r) > ei]

def kaynaklar():
    """(yol, oyun, satirlar) üçlüleri — iki mekanizma birden."""
    for path in sorted(glob.glob("games/*/locale/*.csv")):
        yield path, path.split("/")[1], cells(path)
    for path in sorted(glob.glob("games/*/scripts/systems/loc.gd")):
        yield path, path.split("/")[1], loc_cells(path)


def main() -> int:
    bad = []
    taranan = []
    for path, game, rows in kaynaklar():
        taranan.append((game, path.split("/")[-1], len(rows)))
        for key, tr, en in rows:
            t = tr.strip()
            low = t.lower().replace("İ", "i").replace("I", "ı")
            # 1) çevrilmemiş
            if t and t == en.strip() and not re.fullmatch(r"[\W\d▶◀📅🍩📔%s]+", t):
                if len(t) > 2 and t.upper() == t and t.isascii() \
                        and t.upper() not in AYNI_KALIR:
                    bad.append((game, key, t, "ÇEVRİLMEMİŞ (İngilizceyle aynı)"))
            # 2) yanlış terim
            for k, fix in YANLIS.items():
                if fix and k in low:
                    bad.append((game, key, t, f"YANLIŞ TERİM → '{fix}'"))
    # 5) EKSİK DİL — yalnız loc.gd tarafında anlamlı
    for path in sorted(glob.glob("games/*/scripts/systems/loc.gd")):
        game = path.split("/")[1]
        bloklar, atlanan = loc_bloklari(path)
        if atlanan:
            bad.append((game, "-", f"{atlanan} satır", "AYRIŞTIRILAMADI (kaçışlı tırnak?) — elle bak"))
        en = set(bloklar.get("en", {}))
        for dil in ("de", "es", "fr"):
            eksik = en - set(bloklar.get(dil, {}))
            for k in sorted(eksik):
                bad.append((game, k[:22], f"[{dil}] yok", f"EKSİK DİL → '{dil}' bloğuna eklenmeli"))

    # 3) tutarsız terim
    terms = collections.defaultdict(set)
    for path, game, rows in kaynaklar():
        for key, tr, en in rows:
            terms[tr.strip().lower()].add(game)
    for grp in ESANLAM:
        found = [t for t in grp if t in terms]
        if len(found) > 1:
            bad.append(("(tümü)", "-", " / ".join(found), "TUTARSIZ TERİM — tek karşılık seçilmeli"))

    print("taranan kaynaklar:")
    for g, dosya, n in taranan:
        print(f"   {g:<14} {dosya:<12} {n:>5} satır")
    print(f"   → {len(taranan)} kaynak / {len({g for g, _, _ in taranan})} oyun\n")
    print(f"{'oyun':<14}{'anahtar':<24}{'metin':<28}sorun")
    for g, k, t, why in bad:
        print(f"{g:<14}{k:<24}{t[:26]:<28}{why}")
    print(f"\n[türkçe] {len(bad)} sorun")
    return 1 if bad else 0

if __name__ == "__main__":
    sys.exit(main())

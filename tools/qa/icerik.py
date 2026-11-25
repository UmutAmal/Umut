#!/usr/bin/env python3
"""İÇERİK SAYACI — "8× oldu" iddiasını ÖLÇEN araç.

    python3 tools/qa/icerik.py              # tüm oyunlar
    python3 tools/qa/icerik.py bibo-market  # tek oyun
    python3 tools/qa/icerik.py --json       # makine okunur

NEDEN VAR
─────────
`docs/GENISLEME_PLANI.md` her oyun için sayısal hedef koyuyor (3 silah → 24).
Hedefi yazmak kolay; TUTTURULDUĞUNU KANITLAMAK ölçüm ister. Bu depoda "ölçüt
geçti" ile "iş bitti" arasındaki fark defalarca acı verdi; bu araç o farkı
kapatır.

NASIL SAYIYOR
─────────────
İki kaynaktan:
  1. `data/content/*.json` — veri tabanlı içerik (2026-11-20 ölçümü, `ls games/*/data/content`:
     bibo-bash · bibo-dash · bibo-market · bibo-tumble · card-royale ·
     night-hunt · okey-classic'te var; aurora-2048 · ilmek · payanda ·
     sudoku-mozaik'te yok).
  2. Kodun içindeki sabit tablolar — düzenli ifadeyle. KIRILGANDIR: kod
     değişince desen tutmayabilir. Bu yüzden her sayının yanında KAYNAĞI basılır
     ("json" ya da "kod"), ve desen tutmazsa sayı 0 değil "?" görünür —
     sessizce sıfır saymak, olmayan bir gerileme uydurmaktan iyidir.

DÜRÜST SINIR
────────────
Bu araç "kaç tane" der, "iyi mi" demez. 240 ürün sayabilir ama onların
eğlenceli olup olmadığını göremez. Sayı hedefi tutturmak GEREK ŞARTTIR,
YETER ŞART DEĞİLDİR.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

# ── HEDEFLER — docs/GENISLEME_PLANI.md §2 şablon tablosundan ────────────────
# (kategori, şu-an-beklenen-taban, 8x-hedef). Taban, planın yazıldığı gün
# (2026-08-19) ölçülen değerdir; gerileme olursa fark eder.
## ── SES HEDEFLERİ TÜRETİLDİ (2026-08-29) ─────────────────────────────────
##
## ESKİ HEDEFLER (500 · 1200 · 700 · 464 · 424 · 416 · 128) HİÇBİR ÖLÇÜME
## DAYANMIYORDU ve iki yönde birden yanıltıyordu:
##
##   · card-royale "166/500 (%33)" görünüyordu — oysa kod yalnız SEKİZ ses
##     çalıyordu; `ui2/` altındaki 100 ve `casino/` altındaki 55 dosya SIFIR
##     referansla APK'ya giriyordu. Eksik yoktu, ÖLÜ AĞIRLIK vardı.
##   · night-hunt "16/128 (%12)" görünüyordu — oysa o 16 dosya bir dalga
##     nişancısının tam seti. 112 dosya daha indirmek hiçbir şey eklemezdi.
##
## Yani sayaç, iş yapılmamış yeri "bitti", bitmiş yeri "eksik" gösteriyordu.
##
## YENİ TANIM — ÜÇ ÖLÇÜT, HEPSİ ÖLÇÜLEBİLİR:
##   1. OLAY KAPSAMI — kodun çalabildiği her ses olayı gerçek bir dosyaya
##      çözülmeli. (Rapor sonundaki "ses referansı" denetimi; her HEDEF oyunu için temiz olmalı.)
##   2. TEKRAR ÇEŞİTLİLİĞİ — bir oturumda ONLARCA kez çalan olayın en az DÖRT
##      örneği olmalı. Tek örnek matkap etkisi yapar; ölçüldü ve card-royale'de
##      `place` 43 kez AYNI dosyaydı.
##   3. MÜZİK BAĞLAMI — oyunun her ayrı müzikal bağlamının (aile · bölge ·
##      gece/gündüz) bir parçası olmalı.
##
##   hedef = ayrı ses olayı + 3 × (çeşitlilik gereken sıcak olay) + müzik bağlamı
##
## OYUN OYUN TÜRETME (sayılar koddan sayıldı, tahmin değil):
##   card-royale  8 olay + 3×4 sıcak (place·stock·deal·flip) + 4 aile    = 24
##   okey-classic 8 olay + 3×3 sıcak (place·pick·click)      + 1 ortam   = 18
##   night-hunt  16 olay + 3×4 sıcak (üç atış + isabet)      + 2 gece/gündüz = 30
##   aurora-2048 11 olay + 3×3 sıcak (move·merge·spawn)      + 1 ortam   = 21
##   bibo-bash    6 olay + 3×3 sıcak (slam·hit·break)        + 8 bölge   = 32*
##   bibo-dash   15 referans + 3×3 sıcak + 8 bölge                       = 34*
##   bibo-tumble 12 referans + 3×3 sıcak + 8 dünya grubu                 = 30*
##   bibo-market 12 referans + 3×3 sıcak + 8 bölge                       = 30*
##
## (*) Dört bibo oyununda ses sistemi `character_rig` ve yordamsal yollar
## üzerinden çalışıyor; olay sayımı SABİT DİZGE olarak yapılamadı, koddan
## referans verilen ayrı yol sayısı kullanıldı. Bu sayılar diğer dörtten daha
## KABA — revize edilebilir ve edilmeli. Ama eski hedeflerin aksine bir ölçüme
## dayanıyorlar ve nasıl türetildikleri burada yazılı.
##
## NİYE YÜZDE DEĞİL: yüzde "sayıyı doldur" davranışına davet eder — eski
## hedeflerin yaptığı tam buydu. Üstelik yeni tanımla aurora %57 çıkıyordu;
## oysa Aurora'nın sesi BİTMİŞ ilan edildi ve oyun dondurulmuş. Bir ölçüm,
## bitmiş işi "eksik" gösteriyorsa yanlış işe yönlendirir. Ses artık toplam
## yüzdeye GİRMİYOR; üç ölçüt ayrı ayrı geçti/kaldı olarak raporlanıyor.
##
## SONUÇ — bu tanımla gerçek boşluklar şunlar (dosya SAYISI değil):
##   · okey-classic MÜZİĞİ YOK (0 dosya) — 371 SFX'in yanında gerçek eksik bu.
##   · night-hunt atış sesleri TEK ÖRNEK — sürekli tekrar eden olay, havuz yok.
## Geri kalan altı oyun üç ölçütü de karşılıyor.

HEDEF = {
    "bibo-market": [
        ("ürün zinciri", 3, 24), ("ürün (zincir×kademe)", 30, 240),
        ("jeneratör", 3, 24), ("hikâye bölümü", 20, 160),
        ("bölge", 1, 8),
    ],
    "bibo-dash": [
        ("engel türü", 18, 144), ("engel deseni", 70, 560),
        ("güç", 4, 12), ("karakter", 1, 24), ("binek", 0, 24),
        ("bölge", 1, 8),
    ],
    "bibo-tumble": [
        ("parkur", 40, 320), ("dünya", 4, 32),
        ("düşme türü", 1, 8), ("başarısızlık repliği", 5, 40),
    ],
    "bibo-bash": [
        ("görev", 28, 224), ("arena", 10, 80), ("patron", 6, 48),
        ("NPC arketipi", 6, 48), ("kozmetik", 13, 104),
        ("prop ailesi", 8, 64),
    ],
    "card-royale": [
        ("kart oyunu", 48, 56), ("tema", 6, 48),
        ("kart arkası", 0, 120), ("kart yüzü", 1, 8),
        ("rozet", 0, 240),
    ],
    "okey-classic": [
        ("varyant", 2, 16), ("bot kişiliği", 0, 24),
        ("taş takımı", 1, 8), ("masa teması", 1, 24),
    ],
    "night-hunt": [
        ("silah", 3, 24), ("düşman türü", 0, 24), ("harita", 1, 8),
        ("dalga tipi", 0, 24), ("yetenek", 0, 24),
    ],
    "aurora-2048": [
        ("mod", 1, 8),   # görsel dondurulmuş: ses hedefi sabit
    ],
    # ── DOKUZUNCU OYUN (2026-11-12) ───────────────────────────────────────
    # Hedef sütunu "şu an" ve "doyum" değil: bu oyunda içerik BULMACA ve
    # bulmaca üretilebilir bir kaynak. Bu yüzden ölçülen şey varyant/zorluk
    # KAPSAMI ve pakete giren bulmaca SAYISI — ikisi de kaynaktan sayılıyor,
    # hiçbiri sabit yazılmıyor (bu dosyanın dört kez ödediği ders).
    "sudoku-mozaik": [
        ("varyant", 12, 12), ("varyant×zorluk", 44, 48),
        ("bulmaca", 1962, 2000),
    ],
    # ── ON BİRİNCİ VE ON İKİNCİ OYUN (2026-11-25) ─────────────────────────
    # Bu iki oyun HEDEF sözlüğünde YOKTU ve araç bunu kendi çıktısında
    # yazıyordu ("ilmek ve payanda HEDEF'te henüz yok"). İkisi de yordamsal:
    # içerik kataloğu, bölüm listesi ya da varyant tablosu yok — bu yüzden
    # ölçülebilir olan kaynakta gerçekten duran şeyler: erişilebilir ses
    # dosyası ve test dosyası. Hedef = bugünkü ölçüm; uydurma bir "doyum"
    # hedefi yazmak ölçümü yalana çevirirdi.
    "ilmek": [
        ("ses olayı", 20, 20), ("test dosyası", 6, 6),
    ],
    "payanda": [
        ("ses olayı", 21, 21), ("test dosyası", 2, 2),
    ],
}


def _oku(p: Path) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except Exception:
        return ""


## Oyunun GERÇEKTEN ULAŞABİLDİĞİ ses dosyası sayısı.
##
## NEDEN HAM SAYIM DEĞİL: `assets/` altındaki her dosyayı saymak, kod hiç
## çalmasa bile onu "içerik" yazar. card-royale'de 166 dosyanın 155'i sıfır
## referansla APK'ya giriyordu; sayaç %33 diyor, oyuncu 8 ses duyuyordu.
## Hedef artık OLAY + ÇEŞİTLİLİK + MÜZİK olarak türetildiği için (bkz. dosya
## başındaki türetme), sayılan şeyin de aynı birimde olması gerekiyor —
## yoksa elma armutla oranlanır ve %2061 gibi anlamsız sayılar çıkar.
##
## İki erişim biçimi de sayılır:
##   · sabit yol   — `_load("place", "res://assets/audio/ui/click_001.ogg")`
##   · klasör yolu — `DIR + ad + ".ogg"` (night-hunt böyle çalışıyor; o zaman
##     o klasördeki bütün ses dosyaları erişilebilirdir)
def _ses_say(oyun: str) -> int:
    kok = KOK / "games" / oyun
    ulasilan: set = set()
    klasorler: set = set()
    for alt in ("scripts", "addons"):
        d = kok / alt
        if not d.is_dir():
            continue
        for f in d.rglob("*.gd"):
            try:
                govde = f.read_text(encoding="utf-8")
            except Exception:
                continue
            govde = "\n".join(l for l in govde.split("\n")
                               if not l.strip().startswith("#"))
            for y in re.findall(r'res://assets/[^"\'\s)]+\.(?:ogg|wav|mp3)', govde):
                if "%" in y:
                    klasorler.add(y.rsplit("/", 1)[0])
                else:
                    ulasilan.add(y)
            for k in re.findall(r'"(res://assets/[a-zA-Z0-9_/]*audio[a-zA-Z0-9_/]*)/"', govde):
                klasorler.add(k)
            for k in re.findall(r'"(res://assets/[a-zA-Z0-9_/]*audio[a-zA-Z0-9_/]*)"', govde):
                if not k.endswith((".ogg", ".wav", ".mp3")):
                    klasorler.add(k)
    for k in klasorler:
        d = kok / k.replace("res://", "")
        if d.is_dir():
            for u in ("*.ogg", "*.wav", "*.mp3"):
                for f in d.glob(u):
                    ulasilan.add("res://" + str(f.relative_to(kok)))
    return len([y for y in ulasilan if (kok / y.replace("res://", "")).is_file()])



## Koddan REFERANS VERİLEN ses dosyaları gerçekten var mı?
##
## NEDEN HAM SAYIM YETMEZ: bu araç `assets/` altındaki dosyaları sayıyor ve
## hedefe oranlıyor. O oran oyuncunun duyduğuyla ilgisiz olabilir — iki yönde
## birden yanılır:
##
##   · YUKARI YANILIR: card-royale'de 166 dosya vardı ama kod yalnız 8'ini
##     çalıyordu; `ui2/` altındaki 100 ve `casino/` altındaki 55 dosya SIFIR
##     referansla APK'ya giriyordu. Sayaç %33 diyordu, oyuncu 8 ses duyuyordu.
##   · AŞAĞI YANILIR: night-hunt "16/128 (%12)" görünüyordu ama o 16 dosya bir
##     dalga-nişancısının TAM seti (ortam · üç silah · boş tetik · şarjör ·
##     uzuv · uluma · dalga başı · ölüm). 112 dosya daha indirmek hiçbir şey
##     eklemezdi.
##
## KIRIK REFERANS ise her zaman gerçek bir kusurdur: kod bir sesi çalmaya
## çalışır, dosya yoktur, olay SESSİZ geçer ve hiçbir test düşmez.
def _ses_referans(oyun: str) -> tuple[int, int, list[str]]:
    kok = KOK / "games" / oyun
    yollar: set[str] = set()
    for alt in ("scripts", "addons"):
        d = kok / alt
        if not d.is_dir():
            continue
        for f in d.rglob("*.gd"):
            try:
                govde = f.read_text(encoding="utf-8")
            except Exception:
                continue
            # yorum satırlarını at — belgelerde örnek yol geçiyor
            govde = "\n".join(l for l in govde.split("\n")
                               if not l.strip().startswith("#"))
            yollar.update(re.findall(r'res://assets/[^"\'\s)]+\.(?:ogg|wav|mp3)',
                                     govde))
    # ── ŞABLON YOLLARI DOSYA DEĞİLDİR ─────────────────────────────────────
    # `res://assets/audio/proc/%s.ogg` bir yol değil, çalışma anında
    # doldurulan bir KALIPTIR. İlk sürüm bunları "eksik dosya" sayıp dört
    # oyunda 2-3 sahte kusur bildirdi. Sahte alarm, aracın güvenilirliğini
    # gerçek kusurdan daha hızlı bitirir. Şablonda denetlenebilecek tek şey
    # KLASÖRÜN varlığıdır — o da gerçek bir kusuru yakalar: kalıp olmayan bir
    # dizine bakıyorsa hiçbir dosya çözülmez ve olay sessiz geçer.
    kirik: list[str] = []
    for y in sorted(yollar):
        rel = y.replace("res://", "")
        if "%" in y:
            if not (kok / rel).parent.is_dir():
                kirik.append("%s  (şablon — klasör yok)" % y)
            continue
        if not (kok / rel).is_file():
            kirik.append(y)
    return len(yollar), len(kirik), kirik



## Bir oyunda ÇEŞİTLİLİK HAVUZU var mı — yani tek bir ses olayı birden çok
## dosyaya bağlanmış mı? Tekrar eden olayda tek örnek matkap etkisi yapar.
def _ses_cesitlilik(oyun: str) -> tuple[int, int]:
    """(havuzlanmış olay sayısı, havuz içindeki toplam dosya)"""
    kok = KOK / "games" / oyun
    havuz = 0
    dosya = 0
    for alt in ("scripts", "addons"):
        d = kok / alt
        if not d.is_dir():
            continue
        for f in d.rglob("*.gd"):
            try:
                govde = f.read_text(encoding="utf-8")
            except Exception:
                continue
            # `_havuz("id", [...])` ya da `"id": ["a","b"]` biçimleri
            for m in re.finditer(r'_havuz\("[^"]+",\s*\[(.*?)\]', govde, re.S):
                n = len(re.findall(r'res://', m.group(1)))
                if n >= 2:
                    havuz += 1
                    dosya += n
            for m in re.finditer(r'"[a-z_]+":\s*\[([^\]]*res://[^\]]*)\]', govde, re.S):
                n = len(re.findall(r'res://', m.group(1)))
                if n >= 2:
                    havuz += 1
                    dosya += n
            ## ── ÜÇÜNCÜ BİÇİM: DİZİN SABİTİ + ÇIPLAK AD ──────────────────
            ## bibo-bash havuzlarını şöyle kuruyor:
            ##     _bank("kir_tahta", SFX, ["impactWood_medium_000", …])
            ##     func _bank(cue, dir, names): dir + n + ".ogg"
            ## Yani listede `res://` GEÇMİYOR — yol çalışma anında
            ## birleşiyor. İlk iki desen yalnız `res://` arıyordu ve
            ## bibo-bash'in **17 havuzunu** sıfır sayıyordu: oyun işi
            ## yapmıştı, ölçüm görmüyordu. (Aynı körlük sınıfı bu depoda
            ## bugün altıncı kez çıktı — bkz. `kaynak_baglilik.py`.)
            for m in re.finditer(r'_bank\(\s*"[^"]+"\s*,\s*[A-Za-z_][A-Za-z0-9_]*\s*,\s*\[(.*?)\]',
                                 govde, re.S):
                n = len(re.findall(r'"[^"]+"', m.group(1)))
                if n >= 2:
                    havuz += 1
                    dosya += n
            ## ── DÖRDÜNCÜ BİÇİM: SAYI TABLOSU + BİÇİM DİZGİSİ + randi() ──
            ## bibo-dash ve bibo-tumble havuzu şöyle kuruyor:
            ##     const _VOX_N := {"jump": 3, "hit": 3, "cheer": 3, …}
            ##     var path := "res://…/vox_%s_%d.ogg" % [kind, randi() % _VOX_N[kind]]
            ## Dosya adı HİÇBİR YERDE yazmıyor; sayı tablosu kaç varyant
            ## olduğunu söylüyor ve seçim rastgele. Üstüne perde de
            ## oynatılıyor. Bu, havuzun en olgun biçimi — ve ilk üç desen
            ## onu sıfır sayıyordu.
            for m in re.finditer(r'const\s+_?[A-Z_]*(?:VOX|SES|SFX)_?N\s*:?=\s*\{([^}]*)\}',
                                 govde, re.S):
                for kv in re.finditer(r'"([a-z_]+)"\s*:\s*(\d+)', m.group(1)):
                    adet = int(kv.group(2))
                    if adet >= 2:
                        havuz += 1
                        dosya += adet
            ## ── BEŞİNCİ BİÇİM: SES BAŞINA KALİBRE PERDE OYNATMASI ───────
            ## night-hunt varyasyonu DOSYAYLA değil perdeyle yapıyor:
            ##     const SES := {"atis_tabanca": [8, -4.0, 0.06], …}
            ##                                    ^öncelik ^dB  ^oynatma
            ##     p.pitch_scale = (1.0 + rng.randf_range(-j, j)) * perde
            ## Her olayın KENDİ kalibre edilmiş oynatma payı var — 18 sesin
            ## 18'inde. Bu, birkaç dosyalık havuzdan daha geniş kapsama:
            ## ek dosya maliyeti yok ve ses başına ayarlanabilir.
            ##
            ## Ölçüt "tekrar eden olay AYNI duyulmasın" diyor; bunu dosya
            ## havuzu da perde oynatması da sağlar. İlk dört desen yalnız
            ## dosyaya bakıyordu ve night-hunt'ı "havuz yok" sayıyordu.
            ## İki yazım biçimi de sayılır: oynatma payı ya dizinin SON
            ## ögesidir (night-hunt `"atis": [8, -4.0, 0.06]`) ya da doğrudan
            ## sayıdır (aurora `"move": 0.025`).
            ##
            ## ⚠ DESEN BİLDİRİM ADINA SABİTLENİR, SERBEST ARANMAZ.
            ## İlk genelleme "dosyada `pitch_scale…randf_range` varsa her
            ## `"ad": 0.0x` çiftini say" diyordu ve bibo-dash'te **179**
            ## eşleşme verdi: engel `dz` kaymaları, bloom/fog katsayıları…
            ## Havuz sayısı 5'ten 84'e fırladı ve ölçüt yeşile döndü —
            ## ama hiçbir iş yapılmamıştı. Gevşek bir desenle satın alınan
            ## yeşil, kırmızıdan beterdir: var olmayan bir başarıyı kaydeder.
            ## (Bu, aynı günün ölçüm derslerinin aynası: bu kez ölçüt
            ## çözümü değil, ÇÖZÜM OLMAYANI tanıdı.)
            for blok in re.finditer(
                    r'const\s+[A-Z_]*(?:SES|VOX|SFX|AUDIO|OYNAYAN|PERDE)[A-Z_]*\s*'
                    r':?=\s*\{([^}]*)\}', govde, re.S):
                if not re.search(r'pitch_scale\s*=.*randf_range', govde):
                    continue
                for m in re.finditer(
                        r'"[a-z_]+"\s*:\s*(?:\[[^\]]*,\s*(0\.\d+)\s*\]|(0\.\d+))',
                        blok.group(1)):
                    pay = m.group(1) or m.group(2)
                    if pay and float(pay) > 0.0:
                        havuz += 1
                        dosya += 1
    # ── HAVUZ VERİDE DE OLABİLİR — ARAÇ BUNU GÖRMÜYORDU ──────────────────
    # İlk sürüm yalnız `.gd` içindeki literal dizilere bakıyordu ve
    # bibo-market'i "havuz yok" diye işaretliyordu. Oysa oyunun birleşme
    # sesi zincir başına havuzlu: `data/content/sesler.json` içinde 24
    # zincir × 5 dosya = 120 örnek, rastgele seçim, perde kademeye ve
    # komboya bağlı. Yani araç VAR OLAN İŞİ eksik gösteriyordu — kırmızı
    # yanan yanlış bir ölçüt, yeşil yanan kadar zararlıdır: işi olmayan
    # bir soruna yönlendirir ve gerçek boşluğu gizler.
    icd = kok / "data" / "content"
    if icd.is_dir():
        for f in icd.glob("*.json"):
            try:
                govde = f.read_text(encoding="utf-8")
            except OSError:
                continue
            for m in re.finditer(r'\[([^\[\]]*res://[^\[\]]*)\]', govde, re.S):
                n = len(re.findall(r'res://[^"\']*\.(?:ogg|wav|mp3)', m.group(1)))
                if n >= 2:
                    havuz += 1
                    dosya += n
    return havuz, dosya


def _ses_muzik(oyun: str) -> int:
    """Oyunda GERÇEKTEN ÇALAN müzik parçası sayısı.

    ⚠ DOSYA SAYMAK YETMEZ — bu ölçüt gerçek bir boşluğu gizledi
    (2026-11-01). okey-classic'in `assets/audio/music/` klasöründe iki
    `.ogg` vardı ve bu işlev "✓ 2 parça" diyordu; oysa kodda
    `grep -rn 'audio/music' scripts/` **sıfır satır** döndürüyordu — yani
    oyunda HİÇ MÜZİK ÇALMIYORDU. Dosyalar üretilmiş, bağlanmamıştı ve
    kusuru `olu_varlik.py` "ölü varlık" olarak gösterdi; ses ölçütü değil.
    Hafızadaki kural: *"✓ ama sıfır şey ölçüldü."*

    Artık dosya ancak KODDAN ya da VERİDEN atıf alıyorsa sayılır. Atıf
    çıplak adla da olabilir (yol çalışma anında birleşiyorsa), bu yüzden
    hem tam yol hem dosya kökü aranır.
    """
    d = KOK / "games" / oyun / "assets" / "audio" / "music"
    if not d.is_dir():
        return 0
    kok = KOK / "games" / oyun
    govde = []
    for alt in ("scripts", "data", "scenes"):
        a = kok / alt
        if not a.is_dir():
            continue
        for f in a.rglob("*"):
            if f.suffix.lower() in (".gd", ".json", ".tscn", ".tres"):
                try:
                    t = f.read_text(encoding="utf-8", errors="ignore")
                except OSError:
                    continue
                ## ⚠ YORUMLAR AYIKLANIR. İlk yazımda ayıklanmıyordu ve
                ## aurora "2 parça" gösteriyordu: `aurora_ambient.mp3`
                ## yalnız AÇIKLAMA YORUMLARINDA geçiyor (juice.gd:6 ve
                ## main.gd:932, parçanın sonundaki sessizliği anlatan
                ## notlar), gerçekte çalan tek dosya `_loop.ogg`.
                ## Bu, deponun en eski tuzağı: kendi yorumun kendi kapını
                ## kandırır (bkz. `kaynak_baglilik.py` §27 notu).
                if f.suffix.lower() == ".gd":
                    t = "\n".join(
                        sat.split("#", 1)[0] if not sat.lstrip().startswith("#") else ""
                        for sat in t.splitlines())
                govde.append(t)
    h = "\n".join(govde)
    n = 0
    for u in ("*.ogg", "*.wav", "*.mp3"):
        for f in d.glob(u):
            if f.name in h or re.search(r'[\'"/]' + re.escape(f.stem) + r'[\'"\.]', h):
                n += 1
    return n


def _json_say(oyun: str, dosya: str) -> int | None:
    p = KOK / "games" / oyun / "data" / "content" / dosya
    if not p.is_file():
        return None
    try:
        d = json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        return None
    return _derin_say(d)


def _derin_say(d, derinlik: int = 0) -> int:
    """İç içe kaplardaki YAPRAK öğeleri sayar.

    NEDEN GEREKLİ — ARAÇ AĞIR YANILIYORDU:
    `campaign_missions.json` `{"arenas": {"arena_0": [20 görev], ...}}` biçiminde
    ve içinde **200 gerçek görev** var. Eski kod sözlük değerlerini tek tek
    sayıyordu ve dict olan değere `1` diyordu; sonuç **1**. bibo-bash "görev
    28/224 (%12)" görünüyordu, gerçek **200/224 (%89)**.

    Bu, belgenin kendi kaydettiği "sayaç yanlış tarafa yanılıyordu" hatasının
    aynısıdır: iş bitmiş ama araç bitmemiş diyor. Sessiz gerileme kadar
    tehlikeli, çünkü ölçüme duyulan güveni bozar ve yanlış işe öncelik verdirir.

    Derinlik sınırı var: sınırsız inmek "her yaprak bir içerik" varsayımına
    dayanır ve tek bir görevin içindeki alanları da sayardı.
    """
    if isinstance(d, list):
        # Öğeler kap ise bir kademe daha in; değilse liste uzunluğu sayıdır.
        if d and isinstance(d[0], (list, dict)) and derinlik < 2 \
                and not _kayit_mi(d[0]):
            return sum(_derin_say(x, derinlik + 1) for x in d)
        return len(d)
    if isinstance(d, dict):
        if _kayit_mi(d):
            return 1
        if derinlik >= 2:
            return len(d)
        return sum(_derin_say(v, derinlik + 1) for v in d.values())
    return 1


def _kayit_mi(d) -> bool:
    """Bu sözlük bir İÇERİK KAYDI mı, yoksa kap mı?

    ── ANAHTAR LİSTESİ YETMEDİ, YAPIYA BAKILIYOR ─────────────────────────────
    İlk sürüm `id`/`ad`/`name`/`type` gibi bir anahtar listesi arıyordu ve
    ölçüldü ki yetmiyor: `arena1_missions.json` görevleri `index` ve
    `mission_type` kullanıyor, listede yoktu. Araç onları KAP sanıp içine indi
    ve **alanlarını saydı**: 20 görev yerine 180. Az saymak kadar kötü, çünkü
    fazla saymak da "iş bitti" yanılgısı üretir.

    Yapısal ayrım daha sağlam: bir KAYIT'ın değerleri çoğunlukla SKALERDİR
    (sayı, metin, bool). Bir KAP'ın değerleri alt kaplardır. Anahtar adına
    değil, biçime bakılır — yeni dosyalar yeni anahtar adları kullansa bile
    doğru çalışır.
    """
    if not isinstance(d, dict) or not d:
        return False
    skaler = sum(1 for v in d.values() if not isinstance(v, (dict, list)))
    return skaler >= len(d) / 2.0


def _alt_say(oyun: str, dosya: str, anahtar: str) -> int | None:
    """Bir JSON dosyasının BELİRLİ bir anahtarındaki öğeleri sayar.

    `_json_say` tüm üst anahtarları toplar; bazı dosyalar içerik dışında
    yapılandırma da taşır (`cosmetics.json` → `costumes` + `economy`) ve
    o zaman sayı bir fazla çıkar. Fazla saymak az saymak kadar yanıltıcıdır.
    """
    p = KOK / "games" / oyun / "data" / "content" / dosya
    if not p.is_file():
        return None
    try:
        d = json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        return None
    if isinstance(d, dict) and anahtar in d:
        return _derin_say(d[anahtar])
    return _derin_say(d)


def say(oyun: str) -> dict:
    """Oyunun her kategorisi için (sayı, kaynak). Sayı None ise ölçülemedi."""
    g = KOK / "games" / oyun
    ana = _oku(g / "scripts" / "main.gd")
    o: dict = {}

    def koy(ad, deger, kaynak):
        o[ad] = (deger, kaynak)


    if oyun == "bibo-market":
        # ── İÇERİK KODDAN VERİYE TAŞINDI (2026-08-20) ─────────────────────
        # Ürünler artık `data/content/urunler.json`'da, bölgeler
        # `bolgeler.json`'da. Eski desen `const ITEM_NAMES`i arıyordu ve
        # taşımadan sonra HÂLÂ 3 zincir diyordu — yani sayaç yanlış tarafa
        # yanılıyordu: iş bittiği hâlde "%12" gösteriyordu. Sessiz gerileme
        # kadar tehlikelidir: ölçüme güven kaybolur.
        # Önce veri okunur, veri yoksa eski koda düşülür.
        up = KOK / "games" / oyun / "data" / "content" / "urunler.json"
        zincir = None
        urun = None
        if up.exists():
            try:
                d = json.loads(up.read_text(encoding="utf-8"))
                urun = len(d)
                zincir = len({int(x["zincir"]) for x in d if "zincir" in x}) or None
                koy("ürün zinciri", zincir, "json")
                koy("ürün (zincir×kademe)", urun, "json")
            except Exception:
                zincir = None
        if zincir is None:
            m = re.search(r"const ITEM_NAMES\s*:=\s*\[(.*?)\n\]", ana, re.S)
            zincir = m.group(1).count("[") if m else None
            koy("ürün zinciri", zincir, "kod")
            koy("ürün (zincir×kademe)", (zincir * 10) if zincir else None, "kod")
        jp = KOK / "games" / oyun / "data" / "content" / "jeneratorler.json"
        if jp.exists():
            try:
                koy("jeneratör", len(json.loads(jp.read_text(encoding="utf-8"))), "json")
            except Exception:
                koy("jeneratör", None, "json")
        else:
            koy("jeneratör", sum(1 for k in ("gen_cell", "planter_cell", "kiln_cell")
                                 if k in ana) or None, "kod")
        hp = KOK / "games" / oyun / "data" / "content" / "hikaye.json"
        if hp.exists():
            try:
                koy("hikâye bölümü", len(json.loads(hp.read_text(encoding="utf-8"))), "json")
            except Exception:
                koy("hikâye bölümü", None, "json")
        else:
            koy("hikâye bölümü", ana.count('{ "t": "') or None, "kod")
        bp = KOK / "games" / oyun / "data" / "content" / "bolgeler.json"
        if bp.exists():
            try:
                koy("bölge", len(json.loads(bp.read_text(encoding="utf-8"))), "json")
            except Exception:
                koy("bölge", 1, "kod")
        else:
            koy("bölge", 1, "kod")

    elif oyun == "bibo-dash":
        # ── İÇERİK KODDAN VERİYE TAŞINDI, SAYAÇ DA TAŞINMALI ──────────────
        # Engel türleri artık `data/content/engeller.json` içinde ve üreticisi
        # `tools/content/dash_engeller.py`. Kaynak kodunda geçen "kind"
        # dizgilerini saymak yalnız elle yazılmış eski desenleri görüyordu.
        # Sayaç, içeriğin BULUNDUĞU yere bakmazsa iş biter, sayaç bitmedi der.
        koy("engel türü", _alt_say(oyun, "engeller.json", "engeller"), "json")
        # SABİT YAZILMIŞTI: 6 karakter (ROSTER) ve 6 bölge (_BIOMES) var,
        # araç 1 ve 1 diyordu.
        m_ros = re.search(r"const ROSTER := \[(.*?)\n\]", ana, re.S)
        m_bio = re.search(r"const _BIOMES := \[(.*?)\n\]", ana, re.S)
        # Desenler `data/content/desenler.json` içine taşındı (560 üretilmiş);
        # kaynaktaki 70 elle yazılmış desen KORUNDU ve onların yanına eklendi.
        # Kaynağı saymak yalnız elle yazılanları görürdü.
        _elle = len(re.findall(r'\{\s*"diff"', ana))
        _uretilen = _alt_say(oyun, "desenler.json", "desenler") or 0
        koy("engel deseni", (_elle + _uretilen) or None, "json")
        # Güçler `data/content/gucler.json` içinde (12); kaynaktaki dört ad
        # yalnız eski kolları görürdü.
        koy("güç", _alt_say(oyun, "gucler.json", "gucler"), "json")
        # Kadro `data/content/karakterler.json` içinde (24). Kaynaktaki
        # `ELLE_ROSTER` yalnız altı yedek karakteri taşıyor.
        koy("karakter", _alt_say(oyun, "karakterler.json", "karakterler"), "json")
        # SABİT 0 YAZILIYDI — binekler yazılsa bile araç 0 basardı.
        koy("binek", _alt_say(oyun, "binekler.json", "binekler"), "json")
        koy("bölge", (m_bio.group(1).count('{ "sun"') if m_bio else None), "kod")

    elif oyun == "bibo-tumble":
        def blok(ad):
            i = ana.find("const %s := [" % ad)
            if i < 0:
                return ""
            j = ana.find("\n]", i)
            return ana[i:j]
        # PARKUR VE DÜNYA VERİYE TAŞINDI — `const` blokları artık boş, kod
        # sayımı 0 basardı. Veriden okunuyor, yoksa eski koda düşülüyor.
        koy("parkur", _alt_say(oyun, "parkurlar.json", "parkurlar")
            or (blok("COURSES").count('{ "') or None), "json")
        koy("dünya", _alt_say(oyun, "dunyalar.json", "dunyalar")
            or (blok("WORLDS").count('{ "') or None), "json")
        koy("düşme türü", _alt_say(oyun, "dusme_turleri.json", "turler"), "json")
        koy("başarısızlık repliği", blok("FAIL_LINES").count('"') // 2 or None, "kod")

    elif oyun == "bibo-bash":
        # ── ÜÇ DOSYA TOPLANMAZ — İKİSİ ÖRTÜŞÜYOR ──────────────────────────
        # `content_db.gd:77-79` ölçüldü: `arena1_missions.json` kampanyanın
        # 1. arenasını **DEĞİŞTİRİYOR**, eklemiyor:
        #     arena_missions[arenas[0].id] = a1["arena1_missions"]
        # Yani oynanabilir görev sayısı `campaign_missions.json`'ın kendisidir
        # (10 arena × 20 = 200); arena1 dosyası bunun 20'sinin yerine geçer.
        # Üçünü toplamak 387 veriyordu — hedefin (224) üstünde, yani araç
        # "iş fazlasıyla bitti" diyordu. Az saymak kadar yanıltıcı.
        #
        # `missions.json` ise görev DEĞİL, görev TÜRÜ tanımlıyor (6 tür) —
        # ayrı bir kategori, göreve eklenmez.
        c3 = _json_say(oyun, "campaign_missions.json") or 0
        koy("görev", c3 or None, "json")
        koy("arena", _json_say(oyun, "arenas.json"), "json")
        koy("patron", _json_say(oyun, "bosses.json"), "json")
        koy("NPC arketipi", _json_say(oyun, "npc_archetypes.json"), "json")
        # `cosmetics.json` iki anahtar taşıyor: `costumes` ve `economy`.
        # Genel sayım ikisini de sayıp 105 veriyordu — bir fazla. Ekonomi
        # tanımı kozmetik DEĞİLDİR; yalnız kostümler sayılır.
        koy("kozmetik", _alt_say(oyun, "cosmetics.json", "costumes"), "json")
        koy("prop ailesi", _json_say(oyun, "prop_families.json"), "json")

    elif oyun == "card-royale":
        koy("kart oyunu", len(list((g / "scripts" / "games").iterdir()))
            if (g / "scripts" / "games").is_dir() else None, "dizin")
        ts = _oku(g / "scripts" / "systems" / "theme_store.gd")
        koy("tema", len(re.findall(r'\{"name":', ts)) or None, "kod")
        # ── SABİT 0 YAZMAK VAR OLANI YOK SAYMAKTIR ────────────────────────
        # `kart arkası` 0 yazılıydı ama `card_art.gd::_draw_back` **bir**
        # yordamsal arka tasarımı çiziyor ve 6 tema onu yeniden renklendiriyor.
        # Sıfır demek, var olan içeriği yok saymaktı — okey `skins.gd` ve
        # bibo-dash `ROSTER` ile birebir aynı sınıf hata (2026-08-20'de
        # üçü de düzeltildi). Kaynaktan sayılır.
        ca = _oku(g / "scripts" / "core" / "card_art.gd")
        # ── KART ARKASI ARTIK AYRI BİR KOLEKSİYON ─────────────────────────
        # Motif salona bağlıyken arka sayısı tema sayısına kilitliydi (48).
        # Ayrılınca 120 oldu: `data/content/kart_arkalari.json` içinde
        # 8 geometri × 5 yoğunluk × 3 renk ailesi. Renk çıkarılsa bile
        # 40 farklı BİÇİM kalıyor — ayrım renge yaslı değil.
        koy("kart arkası", _alt_say(oyun, "kart_arkalari.json", "arkalar"), "json")
        # Kart yüzü artık tek bir yordam değil SEKİZ BİÇİM: `CardArt.FACE_STYLE`
        # indeks boyunu, kaç köşede olduğunu, pip düzenini ve türün renkle mi
        # ayrıldığını değiştiriyor. Üçü doğrudan erişilebilirlik kazancı
        # (iri indeks · dört köşe · dört renkli deste).
        _m_yuz = re.search(r"const YUZLER := \[(.*?)\n\]", ts, re.S)
        koy("kart yüzü", (_m_yuz.group(1).count('"id":') if _m_yuz else None), "kod")
        # ROZET ARTIK VAR: `systems/mastery.gd` oyun başına 5 kademe veriyor.
        # 48 oyun × 5 = 240. Sistem yazıldığı için sıfır artık YANLIŞ ölçüm
        # olurdu — kaynaktan sayılıyor.
        ms = _oku(g / "scripts" / "systems" / "mastery.gd")
        m_es = re.search(r"const ESIKLER\s*:=\s*\[([^\]]*)\]", ms)
        kademe = len([x for x in m_es.group(1).split(",") if x.strip()]) if m_es else 0
        oyun_sayisi = (len(list((g / "scripts" / "games").iterdir()))
                       if (g / "scripts" / "games").is_dir() else 0)
        koy("rozet", (kademe * oyun_sayisi) or None, "kod")

    elif oyun == "sudoku-mozaik":
        # KAYNAK: paketin KENDİSİ. Varyant listesini `varyant.gd`den, dolu
        # kovaları ve bulmaca sayısını `bulmacalar.json`dan sayar. Sabit sayı
        # yazmak burada özellikle tehlikeli olurdu: paket yeniden üretildiğinde
        # sayılar değişir ve araç eski sayıyı doğru sanardı.
        import json as _json
        vs = _oku(g / "scripts" / "core" / "varyant.gd")
        m_ad = re.search(r"const ADLAR := \[(.*?)\]", vs, re.S)
        koy("varyant", (m_ad.group(1).count('"') // 2 if m_ad else None), "kod")
        try:
            paket = _json.loads(
                (g / "assets" / "content" / "bulmacalar.json").read_text(encoding="utf-8"))
        except Exception:
            paket = {}
        vdict = paket.get("varyantlar", {}) if isinstance(paket, dict) else {}
        kova = 0
        toplam = 0
        for _v, _d in vdict.items():
            bl = _d.get("bulmacalar", {}) if isinstance(_d, dict) else {}
            kova += len(bl)
            for _z, _liste in bl.items():
                toplam += len(_liste)
        koy("varyant×zorluk", kova or None, "paket")
        koy("bulmaca", toplam or None, "paket")

    elif oyun == "okey-classic":
        # SABİT 2 YAZILIYDI. 16 kural seti artık `data/content/varyantlar.json`
        # içinde ve `scripts/core/variants.gd` (OkeyVaryant) onu okuyor.
        # Bu dosyadaki dördüncü "sabit yazılmış sayı" hatası — kural şu:
        # sayaç asla sabit yazmaz, her zaman içeriğin kendisini sayar.
        koy("varyant", _alt_say(oyun, "varyantlar.json", "varyantlar"), "json")
        # SABİT 0 YAZILIYDU — kişilikler yazılsa bile araç 0 basmaya devam
        # ederdi. Aracın kendi belgesindeki "iş bitti ama araç bitmedi diyor"
        # uyarısının aynısı; üçüncü kez düzeltiliyor.
        koy("bot kişiliği", _alt_say(oyun, "botlar.json", "botlar"), "json")
        # SABİT YAZILMIŞTI, YANLIŞTI: `skins.gd` içinde 5 taş takımı ve
        # 6 masa teması var; araç 1 ve 1 diyordu. Gerçek kaynaktan okunur.
        sk = _oku(g / "scripts" / "systems" / "skins.gd")
        m_tiles = re.search(r"const TILES\s*:=\s*\[(.*?)\n\]", sk, re.S)
        m_tables = re.search(r"const TABLES\s*:=\s*\[(.*?)\n\]", sk, re.S)
        koy("taş takımı", (m_tiles.group(1).count("{") if m_tiles else None), "kod")
        koy("masa teması", (m_tables.group(1).count('{"id"') if m_tables else None), "kod")

    elif oyun == "night-hunt":
        # Silahlar `data/content/silahlar.json` içine taşındı; kaynaktaki
        # `"id":` dizgilerini saymak artık yalnız üç yedek silahı görürdü.
        koy("silah", _alt_say(oyun, "silahlar.json", "silahlar"), "json")
        # SABİT 0 YAZILMIŞTI: oyunda iki düşman türü VAR (vampir · kurtadam),
        # `_spawn_wave()` `kurt_sayisi` ile ikisini ayırıyor. Sıfır demek,
        # var olan içeriği yok saymaktı.
        # SABİT 2 YAZILIYDI. Artık veriden — sistem yazıldığı hâlde araç
        # eski sayıyı basmaya devam etmesin.
        koy("düşman türü", _alt_say(oyun, "dusmanlar.json", "dusmanlar")
            or (2 if "kurt_sayisi" in _oku(g / "scripts" / "main.gd") else None), "json")
        # SABİT 1 YAZILIYDI. 8 harita `data/content/haritalar.json` içinde ve
        # `systems/terrain.gd::build_harita` onları araziye çeviriyor.
        koy("harita", _alt_say(oyun, "haritalar.json", "haritalar"), "json")
        koy("dalga tipi", _alt_say(oyun, "dalga_tipleri.json", "dalgalar"), "json")
        # SABİT 0 YAZILIYDI ve o gün DOĞRUYDU: sistem hiç yoktu. Artık
        # `data/content/yetenekler.json` 24 yetenek taşıyor, `systems/yetenek.gd`
        # onları işliyor ve `main.gd` sistemi kuruyor. Sabit sayı bırakmak,
        # yazılan işi yok saymak olurdu — bu dosyadaki beşinci aynı hata.
        koy("yetenek", _alt_say(oyun, "yetenekler.json", "yetenekler"), "json")

    elif oyun == "aurora-2048":
        # SABİT 1 YAZILIYDI ve YANLIŞTI: oyunda 2026-08-22'den önce bile
        # BEŞ mod vardı (`main.gd::MODES` — klasik, mini, büyük, zamana
        # karşı, engelli). Bu dosyadaki altıncı "sabit yazılmış sayı"
        # hatası. Kural: sayaç asla sabit yazmaz, içeriği sayar.
        _am = re.search(r"const MODES := \[(.*?)\n\]", _oku(g / "scripts" / "main.gd"), re.S)
        koy("mod", (_am.group(1).count('"id":') if _am else None), "kod")

    if oyun in ("ilmek", "payanda"):
        # 2026-11-25: bu iki oyun HEDEF'te yoktu. Yordamsal oldukları için
        # ölçülebilir olan kaynakta duran şeyler: erişilebilir ses dosyası ve
        # test dosyası. İkisi de koddan sayılıyor, sabit yazılmıyor.
        koy("ses olayı", _ses_say(oyun), "kod")
        koy("test dosyası", len(list((g / "tests").glob("*.gd"))), "tests/")

    return o


## ── ERİŞİM DENETİMİ: İÇERİK VAR MI ≠ OYUNCU ULAŞIYOR MU ────────────────────
##
## NEDEN EKLENDİ (2026-10-31): bu araç night-hunt için "silah 24/24 ✓" diyordu
## ve `olu_anahtar.py` aynı anda "nh_silah_1 ve nh_silah_2 ÖLÜ (okunuyor,
## yazılmıyor)" diyordu. İKİ KAPI DA YEŞİLDİ ve gerçek ikisinin arasındaydı:
## 24 silah üretilmiş, oyuncunun seçtiği bir yol YOK — oyun dalgaya göre iki
## varsayılan atıyordu. Kimse iki ölçümü birleştirmemişti.
##
## Aynı desen okey-classic'te de çıktı: `okey_masa` okunuyor, yazılmıyor →
## 8 bot kadrosundan 7'si erişilemez.
##
## Bu yüzden sayı artık TEK BAŞINA basılmıyor. Bir içerik kaleminin "seçim
## anahtarı" varsa, o anahtarın YAZILDIĞI bir yer de olmalı; yoksa sayı
## yanıltıcıdır ve bu sütun onu söyler.
##
## DÜRÜST SINIR: eşleme ELLE yazılır (aşağıdaki sözlük). Otomatik çıkarım
## denendi ve yanlış pozitif üretti — bir içerik kaleminin hangi kayıt
## anahtarıyla seçildiği kod okunmadan bilinemez. Eşlemesi olmayan kalem
## "—" basar, "✓" DEĞİL: ölçülmemiş şeye geçti dememek bu deponun kuralı.
## ⚠ ANAHTAR ADLARI DOĞRULANDI, TAHMİN EDİLMEDİ (2026-10-31).
## İlk yazımda dördünü tahmin ettim (`dash_karakter` · `theme_id` · `back_id` ·
## `okey_table_skin`) ve ikisi depoda YOKTU — araç onları "oyuncu ulaşamıyor"
## diye raporladı. Yani yanlış eşleme, olmayan bir kusur ÜRETTİ. Adlar artık
## `grep -rhoE '(set_value|get_value)\("[a-z_0-9]+"'` ile çıkarıldı.
SECIM_ANAHTARI: dict[str, dict[str, str]] = {
    "night-hunt": {"silah": "nh_silah_1", "harita": "nh_harita"},
    "okey-classic": {"masa teması": "okey_table_skin", "taş takımı": "okey_tile_skin",
                     "bot kadrosu": "okey_masa"},
    "bibo-dash": {"binek": "dash_binek", "karakter": "equipped"},
    "card-royale": {"kart arkası": "kart_arkasi", "kart yüzü": "kart_yuzu"},
}


def _yazan_var_mi(oyun: str, anahtar: str) -> bool | None:
    """`set_value("<anahtar>", ...)` var mı?  True / False / None

    True  — yazılıyor, içerik seçilebiliyor
    False — okunuyor ama YAZILMIYOR → içerik üretilmiş, oyuncu ulaşamıyor
    None  — anahtar depoda hiç geçmiyor → AŞAĞIDAKİ EŞLEME YANLIŞ, kusur değil

    Biçim dizgisiyle kurulan anahtarlar sayılır (`"nh_silah_%d" % i`):
    yalnız düz eşleşme aramak `olu_anahtar.py`'nin bilinen körlüğüdür.
    """
    kok = KOK / "games" / oyun
    if not kok.exists():
        return None
    ## ⚠ ÖNEK EŞLEŞMESİ GEVŞEK OLAMAZ: ilk yazım `"%s" % govde` ile ön ek
    ## arıyordu ve `set_value("nh_harita_sira", ...)` satırı `nh_harita`
    ## anahtarını YAZILMIŞ gösteriyordu — oysa o BAŞKA bir anahtar (otomatik
    ## harita sırası). Biçim dizgisi hâlâ sayılır ama yalnız `%` hemen
    ## gövdenin ardından geliyorsa (`"nh_silah_%d"`).
    govde = anahtar.rstrip("0123456789").rstrip("_")
    okuma = False
    for f in kok.rglob("*.gd"):
        yol = str(f)
        if "/addons/" in yol or "/.godot/" in yol or "/tests/" in yol:
            continue
        try:
            metin = f.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        for satir in metin.splitlines():
            t = satir.strip()
            if t.startswith("#"):
                continue
            if ('"%s"' % anahtar) in t or ('"%s_%%' % govde) in t or ('"%s%%' % govde) in t:
                if "set_value" in t:
                    return True
                if "get_value" in t:
                    okuma = True
    ## None = anahtar depoda HİÇ GEÇMİYOR → eşleme yanlış, kusur DEĞİL.
    ## False = okunuyor ama yazılmıyor → içerik gerçekten erişilemez.
    return False if okuma else None


def erisim_raporu(oyunlar: list[str]) -> int:
    """Üretilen içeriğin oyuncuya ULAŞTIĞINI denetler. Dönüş: erişilemeyen sayısı."""
    print("\n  erişim denetimi (üretilen içeriğin SEÇİM yolu var mı)")
    kirik = 0
    bakilan = 0
    for oyun in oyunlar:
        esleme = SECIM_ANAHTARI.get(oyun)
        if not esleme:
            continue
        for kategori, anahtar in sorted(esleme.items()):
            bakilan += 1
            var = _yazan_var_mi(oyun, anahtar)
            if var is None:
                bakilan -= 1
                durum = "— ANAHTAR DEPODA YOK: eşleme yanlış, düzelt"
            elif var:
                durum = "✓ seçilebiliyor"
            else:
                kirik += 1
                durum = "⛔ YAZAN YOK — oyuncu ulaşamıyor"
            print("    %-14s %-16s %-22s %s" % (oyun, kategori, anahtar, durum))
    if bakilan == 0:
        print("    (bu oyunlar için eşleme yazılmamış — bkz. SECIM_ANAHTARI)")
    elif kirik:
        print("    → %d/%d içerik kalemi ÜRETİLMİŞ ama ERİŞİLEMEZ." % (kirik, bakilan))
        print("      Sayı hedefi tutturmak GEREK ŞART; erişim YETER ŞARTIN parçası.")
    else:
        print("    → %d/%d kalemin seçim yolu var" % (bakilan, bakilan))
    return kirik


def main() -> int:
    arg = [a for a in sys.argv[1:] if not a.startswith("--")]
    hedefler = arg or list(HEDEF.keys())
    if "--json" in sys.argv:
        print(json.dumps({o: {k: v[0] for k, v in say(o).items()} for o in hedefler},
                         ensure_ascii=False, indent=2))
        return 0

    genel_su, genel_hedef = 0, 0
    for oyun in hedefler:
        if oyun not in HEDEF:
            print("bilinmeyen oyun: %s" % oyun)
            continue
        olculen = say(oyun)
        print("\n── %s ──" % oyun)
        print("  %-24s %8s %8s %8s  %s" % ("kategori", "şimdi", "hedef", "%", "kaynak"))
        t_su = t_he = 0
        for ad, taban, hedef in HEDEF[oyun]:
            deger, kaynak = olculen.get(ad, (None, "-"))
            if deger is None:
                print("  %-24s %8s %8d %8s  %s  ← ÖLÇÜLEMEDİ" % (ad, "?", hedef, "-", kaynak))
                continue
            yuzde = 100.0 * deger / hedef if hedef else 100.0
            im = " ✓" if deger >= hedef else ""
            # Gerileme uyarısı: planın yazıldığı gündeki tabanın ALTINA düşmek
            geri = "  ← GERİLEME (taban %d)" % taban if deger < taban else ""
            print("  %-24s %8d %8d %7.0f%%  %s%s%s" % (ad, deger, hedef, yuzde, kaynak, im, geri))
            t_su += deger
            t_he += hedef
        if t_he:
            print("  %-24s %8d %8d %7.0f%%" % ("TOPLAM", t_su, t_he, 100.0 * t_su / t_he))
        genel_su += t_su
        genel_hedef += t_he

    if genel_hedef:
        print("\n[icerik] GENEL: %d / %d  (%%%.1f)" % (genel_su, genel_hedef,
                                                      100.0 * genel_su / genel_hedef))
    print("[icerik] NOT: bu araç 'kaç tane' der, 'iyi mi' DEMEZ.")
    erisim_raporu(hedefler)

    # ── SES REFERANSI DENETİMİ ────────────────────────────────────────────
    print("\n  ses referansı (koddan çağrılan dosya gerçekten var mı)")
    toplam_kirik = 0
    for oyun in sorted(HEDEF):
        if not (KOK / "games" / oyun).is_dir():
            continue
        n, k, liste = _ses_referans(oyun)
        toplam_kirik += k
        # SIFIR REFERANS "SORUN YOK" DEMEK DEĞİLDİR — "BAKAMADIM" DEMEKTİR.
        # night-hunt yollarını `DIR + ad` diye birleştiriyor, sabit dize yok;
        # bu tarayıcı orada hiçbir şey göremez. Bunu ✓ ile göstermek, aracın
        # denetlediği izlenimi verir — bu denetimin var oluş sebebiyle çelişir.
        if n == 0:
            durum = "— tarama kapsamı dışı (yollar çalışma anında birleşiyor)"
        else:
            durum = "✓" if k == 0 else "✗ %d KIRIK" % k
        print("    %-14s %3d referans   %s" % (oyun, n, durum))
        for y in liste[:4]:
            print("        eksik: %s" % y)
    if toplam_kirik == 0:
        print("    → hiçbir oyunda kırık ses referansı yok")

    # ── SES: ÜÇ ÖLÇÜT, GEÇTİ/KALDI ────────────────────────────────────────
    print("\n  ses — üç ölçüt (yüzde YOK; gerekçe dosya başında)")
    print("    %-14s %-9s %-12s %-9s" % ("oyun", "kapsam", "çeşitlilik", "müzik"))
    ses_hata = 0
    for oyun in sorted(HEDEF):
        if not (KOK / "games" / oyun).is_dir():
            continue
        n, k, _ = _ses_referans(oyun)
        havuz, hd = _ses_cesitlilik(oyun)
        muzik = _ses_muzik(oyun)
        kapsam = ("✓" if k == 0 else "✗ %d kırık" % k) if n else "— ölçülemedi"
        ces = ("✓ %d havuz" % havuz) if havuz else "✗ havuz yok"
        muz = ("✓ %d parça" % muzik) if muzik else "✗ MÜZİK YOK"
        if havuz == 0 or muzik == 0 or k:
            ses_hata += 1
        print("    %-14s %-9s %-12s %-9s" % (oyun, kapsam, ces, muz))
    if ses_hata:
        print("    → %d oyun üç ölçütü karşılamıyor. Ölçüt DOSYA SAYISI DEĞİL:" % ses_hata)
        print("      her olay çözülmeli · tekrar eden olayın havuzu olmalı ·")
        print("      her müzikal bağlamın parçası olmalı.")
    else:
        print("    → HEDEF listesindeki her oyun üç ölçütü karşılıyor")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

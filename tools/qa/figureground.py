#!/usr/bin/env python3
"""FİGÜR–ZEMİN — oyun alanı okunurluğu ölçümü.

    python3 tools/qa/figureground.py bibo-market
    python3 tools/qa/figureground.py                 # bağlı tüm oyunlar
    python3 tools/qa/figureground.py --kare /Volumes/ZA/fg   # ölçüm karesini de yaz

NEDEN
─────
Kapımız (`standards.py`) kontrastı yalnız HUD METNİNDE ölçüyordu. Oyunun kendisi
— tahtadaki eşya, pistteki kahraman, zemindeki toplanabilir — hiç ölçülmüyordu.
Sahibinin "piyasadaki oyunlar gibi görünmüyor" eleştirisinin ölçülebilir karşılığı
buradaydı ve onu görecek tek bir sayımız yoktu.

EŞİK
────
3:1 — WCAG 2.1'in metin DIŞI içerik için tabanı (1.4.11). Oyun alanı için
uygundur: eşyalar büyük grafik öğeleridir, metin değil.

⚠ TEK KOŞU BİR YARGI DEĞİLDİR — ÖLÇÜLEN GÜRÜLTÜ
───────────────────────────────────────────────
2026-10-30'da bibo-tumble'da aynı kod ÜÇ kez ölçüldü ve sonuç her seferinde
değişti:

  koşu   kahraman kontrastı   ortanca   figür sayısı
   1          2.88:1           4.14       8
   2          3.54:1           3.58       7
   3          3.58:1           3.54       7

Kahraman tek başına 0,70 oynuyor ve 3:1 eşiğinin bir koşuda altına, iki
koşuda üstüne düşüyor. Sebep: araç SABİT BİR KARE SAYISINDA donduruyor
(aşağıdaki §"Sabit kare beklemek" notuna bakın), kahraman o anda koşu
döngüsünün farklı bir pozunda ve ekranın farklı bir yerinde oluyor; figür
LİSTESİ bile değişiyor (7 ↔ 8).

SONUÇ: bu araçla bir DEĞİŞİKLİĞİN etkisini ölçmek istiyorsanız her iki
durumu da EN AZ ÜÇ kez koşturup ORTANCAYA bakın. Tek koşuluk bir
önce/sonra karşılaştırması, etkisi ~0,6'dan küçük her değişiklikte
gürültüyü sinyal sanar — bir ışık düzeltmesinde tam olarak bu oldu ve
düzeltme neredeyse yanlışlıkla geri alınıyordu.
(`visual.py` bu sorunu 4 saniyelik yakalamanın TÜM karelerinin medyanıyla
çözüyor ve ardışık iki koşuda RMSE 0 veriyor; buradaki doğru çözüm de
muhtemelen odur.)

Ayrıca DOLULUK basılır: figürün ekran dikdörtgeninin yüzde kaçını gerçekten
kapladığı. Dağılımın geniş olması (%40 ile %100 arası) eşyaların ölçeklerinin
normalize edilmediği anlamına gelir — aynı hücre, çok farklı ağırlıkta okunur.
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GODOT = Path.home() / ".local/bin/godot"
ESIK = 3.0

# Sondayı bağlamış oyunlar (kök düğümde `qa_figure_nodes()` var).
#
# 2026-09-28'e kadar burada YALNIZ bibo-market vardı. Yedi oyunun oyun alanı
# okunurluğu hiç ölçülmemişti — kapı vardı ama tek kapıdan geçiliyordu.
OYUNLAR = ["aurora-2048", "bibo-bash", "bibo-dash", "bibo-market",
           "bibo-tumble", "card-royale", "ilmek", "night-hunt",
           "okey-classic", "payanda"]

# ── sudoku-mozaik NEDEN BU LİSTEDE DEĞİL (2026-11-12) ──────────────────────
#
# Eklendi, ölçüldü, ve ÖLÇÜM GEÇERSİZ ÇIKTI. Sebep araçta ve yazılı olması
# gerekiyor, yoksa bir sonraki kişi aynı yolu baştan yürür.
#
# Sonda bir figürü ölçerken onu `visible = false` yapıp sahneyi yeniden
# render ediyor ve farkı maske olarak kullanıyor (bkz. figureground.gd
# §"zemin parlaklığı"). Bu, SERBEST YERLEŞTİRİLMİŞ düğümlerde doğru çalışır —
# okey'in taşları, aurora'nın karoları, bibo'nun kahramanı öyle.
#
# sudoku'nun ölçülebilir yüzeyleri ise KAPSAYICI YÖNETİMİNDE: rakam tuşları
# bir `GridContainer`, eylem düğmeleri bir `HBoxContainer` içinde. Bir
# çocuğu gizlemek kardeşlerini YENİDEN YERLEŞTİRİYOR, yani "önce/sonra"
# farkı artık o figürün maskesi değil, bütün satırın kaymasının izi.
# Ölçülen doluluk %1–4 çıkıyor (gerçekte %100) ve kontrast anlamsızlaşıyor:
# araç "14/15 figür eşiğin altında" diyordu, oysa ölçtüğü şey figür DEĞİLDİ.
#
# Oyunun asıl figürü — TAHTADAKİ RAKAM — zaten bir `Control` değil, tek bir
# `_draw` içinde çizilen metin; sonda onu hiçbir koşulda göremez.
#
# ÖLÇÜM KAYBOLMADI, YER DEĞİŞTİRDİ: rakam/hücre kontrastı
# `games/sudoku-mozaik/tests/acilis_test.gd` içinde HER KOŞUDA paletten
# yeniden hesaplanıyor (verilmiş rakam · oyuncu rakamı · çakışan rakam ·
# kalem · grup · soluk yazı · arayüz yazısı) ve 4,5:1 eşiğinin altına
# düşerse test kırılıyor. Paletin kendisi de `palet.tres` künyesinde
# ölçülmüş kademelerle kurulu.

# ÖLÇÜLECEK SAHNE — ana sahne oyun alanını göstermiyorsa.
#
# card-royale'in ana sahnesi 56 oyunluk bir MENÜ; orada ölçülecek tek bir kart
# yok. Kartlar ortak tabanda (`SolitaireView` / `CardGameBase`) yaşadığı için
# hangi oyunu açarsak açalım aynı kancaya düşer; Klondike seçildi çünkü tek
# ekranda en çok kartı gösteren serimdir (28 tablo + temel + stok).
SAHNE = {"card-royale": "Klondike"}

# ÖLÇÜLECEK EKRAN — sahnesi KODLA kurulan oyunlar için.
#
# ⚠ `QA_SCENE` BİR `.tscn` ARAR; kodla kurulan ekranı bulamaz.
# ilmek'in (ve deponun yeni oyunlarının) bütün ekranları tek bir
# `Main.tscn` içinde koddan doğuyor: salon · oyun · dört perde. Araç ana
# sahneyi açınca SALONA düşüyordu ve orada ölçülecek figür yok —
# `qa_figure_nodes()` boş dönüyor, kapı "ÖLÇÜLEMEDİ" diyordu. Kanca
# yanlış değildi; AÇILAN EKRAN yanlıştı.
#
# Çözüm yeni bir kanca uydurmak değil, deponun ZATEN KULLANDIĞI
# `QA_EKRAN` değişkenini buraya da geçirmek (`shoot.gd`, `capture.py` ve
# her oyunun `main.gd::_ready()` onu okuyor). Yeni ad uydurmak bu depoda
# en sık kusur olan kopyalama tuzağı olurdu.
EKRAN = {"ilmek": "oyun", "payanda": "kule"}

# DONDURMADAN ÖNCE KAÇ KARE OYNANSIN — varsayılan 80.
#
# Sabit bir sayı sekiz oyuna uymuyor ve uymadığında SESSİZCE yanlış ölçüyor:
#   bibo-bash  — görev afişi `on_play`ten sonra 3 sn ekranda durur ve yarı
#                saydam koyu bandıyla meydanın yarısını örter. 80 karede
#                ölçülen şey eşyalar değil, afişin ARDINDAN sızan eşyalardı
#                (ölçüldü: 60 figürün 60'ı eşiğin altında, parlaklıklar 0,008
#                gibi — afiş bandının içi). Afişin ölmesi beklenir.
#   night-hunt — düşmanlar oyuncunun 620 birim ilerisinde doğar; kadraja
#                girmeleri zaman alır.
# Sayılar tahmin değil: her oyunun ölçüm karesi PNG olarak dökülüp bakıldı.
## ── ORTAMI OTOMATİK YARGILAMA: İKİ VEKİL DENENDİ, İKİSİ DE ELENDİ ───────
##
## bibo-dash'te bot ölüp ekranı "YERE ÇAKILDIN!" perdesi kaplayınca araç
## sahneyi perdenin altından ölçüp "19/23 eşik altı, ortanca 1,18" dedi.
## Gerçek ortanca (oyuncu hayattayken) 3,25 — ortada hiç kusur yoktu.
## Bunu otomatik yakalamak için iki vekil denendi:
##
##   1. "Adayların çoğu ölçülemedi" → ELENDİ. Koşu oyununda uzak ve örtülü
##      nesnelerin ölçülememesi NORMALDİR; eşik üç sağlam oyunu reddetti.
##   2. "Ekranı kaplayan görünür Control var" → ELENDİ. SEKİZ oyunun
##      sekizinde de tetiklendi, çünkü yakaladığı şey arka plan `ColorRect`i.
##      Boyut ve opaklık arka planı ÖN PLANDAN ayıramaz; ayıran şey ÇİZİM
##      SIRASIDIR. (Ayrıca ilk yazımda `modulate.a` okudum, oysa bir
##      `ColorRect`in saydamlığı `color.a`'dadır — ikinci bir hata.)
##
## Üçüncü bozuk korumayı göndermektense koruma YOK: perde payı bilgi olarak
## basılır, karar insana bırakılır. Kural yazıya geçti — **bir oyunun
## ölçüm sayıları şüpheliyse ÖNCE `--kare` ile ölçüm karesine BAKILIR.**
## bibo-dash vakasını çözen şey zaten buydu, sezgisel eşik değil.

## ── bibo-dash 200 → 110: OYUNCU ÖLMEDEN ÖNCE ÖLÇ ────────────────────────
##
## ÖLÇÜLEN KUSUR (2026-10-02): 200 karede bot girdisiz koştuğu için engele
## çarpıp ÖLÜYORDU. `--kare` ile ölçüm karesi dökülüp BAKILDI: ekranın
## ortasını "YERE ÇAKILDIN!" paneli ve yarı saydam koyu ölüm perdesi
## kaplıyor, adayların %87'si panelin arkasında. Araç bunu kontrast sanıp
## "19/23 eşik altı, ortanca 1,18" diye raporluyordu.
##
## Bekleme süresi süpürüldü, her adımda KAREYE BAKILDI:
##     settle  80 → ölçülen 26 · ortanca 3,11   (oyun canlı)
##     settle 110 → ölçülen 20 · ortanca 3,25   (oyun canlı)
##     settle 140 → ölçülen 23 · ortanca 1,18   (ölmüş)
##     settle 170 → ölçülen  0                  (ölüm paneli)
##
## ── İLK SEÇİM 110'DU VE YANLIŞTI: TEK KOŞUYA GÜVENDİM ────────────────
## Yukarıdaki tablo her süre için TEK koşudur. Üç kez tekrarlanınca
## ölüm anının kare kare OYNADIĞI çıktı (pist tohumla sabit ama ölüm
## zamanlaması değil):
##     settle  60 → [19, 22, 20]  yayılım  3   ← KARARLI, seçildi
##     settle  80 → [26,  1,  1]  yayılım 25
##     settle  95 → [ 1, 26, 25]  yayılım 25
##     settle 110 → [ 0,  0, 11]  yayılım 11
## 110 koşuların çoğunda ölümden SONRAYA düşüyor. 60 ise ölüme bol pay
## bırakıyor ve üç koşuda da sahne dolu ölçülüyor (ortanca 3,53).
##
## DERS: "kareye baktım, oyun canlıydı" TEK koşu için doğruydu ve yine de
## yanlış süreyi seçtirdi. Zamanlamaya bağlı bir eşik, TEKRARLANARAK
## seçilmek zorunda.
## ── bibo-tumble 200 → 60: OYUNCU PARKURDAN DÜŞMEDEN ÖNCE ÖLÇ ───────────
##
## Aynı sınıf kusur, ikinci oyun. Ölçüm karesi döküldü ve BAKILDI: 200
## karede oyuncu 2,2 saniyede parkurdan DÜŞMÜŞ ("DÜŞÜŞ 1"), çatıların
## altındaki boş yeşil alanda duruyor, engeller kadraj dışında. Turuncu
## karakter düz zeytin yeşili zeminde → ortanca kontrast 1,14.
##
## Her süre ÜÇ KEZ koşuldu (bibo-dash dersi: başarısızlık anı oynuyor):
##     settle  40 → [2,2,2] yayılım 0 · ortanca 3,86
##     settle  60 → [2,2,2] yayılım 0 · ortanca 4,01   ← seçildi
##     settle  90 → [2,2,2] yayılım 0 · ortanca 3,85
##     settle 120 → [2,2,2] yayılım 0 · ortanca 3,80
##     settle 200 → [2,2,2] yayılım 0 · ortanca 1,14   (düşmüş)
## Düşüş 120 ile 200 arasında. 60 karesi gözle doğrulandı: oyuncu çatı
## platformunda, "SÜRE 0.0S · DÜŞÜŞ 0", engeller ve seyirci yerinde.
##
## ÇÖZÜLDÜ (2026-10-08) — bkz. `TARAMA` aşağıda.
SETTLE = {"bibo-bash": 300, "bibo-dash": 60, "bibo-tumble": 60,
          "night-hunt": 200}

## ── KURS TARAMASI: YAN KAYDIRMALI OYUNDA TEK KARE KURSU ÖRNEKLEYEMEZ ──────
##
## ÖLÇÜLEN KUSUR: bibo-tumble'ın 7 figür adayı x=1…59 arasına yayılmış,
## kamera x≈3,8'de yalnız 2'sini görüyor. `SETTLE` ÇARE DEĞİL — 60/100/140/
## 180 denendi, dördü de aynı 2 figürü ölçtü, çünkü oyuncu girdi olmadan
## x≈6'dan ileri gidemiyor ve orada ölüyor. Yani kapsam yapısal olarak %25'te
## kilitliydi ve o oyun için "temiz" demek imkânsızdı.
##
## Sonda `QA_FG_OYUNCU_X` ile oyuncuyu kursun verilen noktasına ışınlıyor;
## burada birkaç nokta koşturulup sonuçlar FİGÜR ADINA GÖRE havuzlanıyor.
## Meşruiyeti: figür/zemin kontrastı yüzeyin kendi okunurluğudur — oyuncunun
## oraya kendi ayağıyla gitmiş olması gerekmez.
##
## ÖLÇÜLEN KAZANÇ: 2 figür → 7 ayrık figür (8 adayın 7'si, kapsam %88) ve
## tek karenin GÖREMEDİĞİ gerçek bir kusur çıktı: bir figür 1,22:1.
##
## Nokta seçimi veriden: adaylar x=1 · 12 · 21 · 27 · 37 · 44 · 59'da. Dört
## durak (varsayılan + 20 + 36 + 52) yedisini de kadraja sokuyor. x=52'de
## oyuncu düşüyor ve 0 figür ölçülüyor — zararsız, havuz onu yok sayar.
## Durak iki biçimde olabilir:
##   float  → oyuncuyu kursun o x noktasına ışınla (yan kaydırmalı kurs)
##   int    → o kadar kare bekleyip ölç (kendi koşan oyun; SETTLE geçersiz kılınır)
##   None   → oyunun kendi varsayılanı
##
## bibo-dash BAŞKA BİR KOŞUCU AMA AYNI SORUN: çörekler ve engeller yol boyunca
## yordamsal doğuyor, tek kare yalnız o anki avucu görüyor. Işınlama burada
## gereksiz — oyuncu kendi koşuyor; farklı SETTLE değerleri yolun farklı
## bölümlerini kadraja getiriyor. ÖLÇÜLDÜ: tek karede 14-15 figür, dört
## durakta havuzlanınca belirgin olarak daha fazlası ve sayı koşular arası
## çok daha kararlı (tek koşuda en düşük 2,74 → 1,06 → 1,02 arasında
## zıplıyordu — havuz bu zıplamayı yutar, çünkü her figürün EN KÖTÜ okuması
## tutuluyor).
TARAMA = {
    "bibo-tumble": [None, 20.0, 36.0, 52.0],
    "bibo-dash": [None, 120, 180, 240],
}

# KUM HAVUZUNA ÖNCEDEN YAZILACAK KAYIT.
#
# aurora-2048 taze kayıtla AÇILIŞ TAHTASINI kurar: iki karo, ikisi de en düşük
# iki değer. Ölçülen figür sayısı 2 kalıyordu ve 2048'in asıl okunurluk sorusu
# ("yüksek değerli karolar da okunuyor mu") kapının DIŞINDA kalıyordu — paletin
# on altı basamağının on dördü hiç ölçülmüyor. Tahta doldurulur: on altı hücre,
# on beş farklı değer, yani tek koşuda paletin tamamına yakını.
#
# bibo-tumble varsayılan olarak ilk parkuru ("ÇATI KLASİĞİ") açar ve o parkurun
# HAREKETLİ ENGELİ YOKTUR — ölçülen tek figür oyuncunun kendisi kalıyordu.
# Engel türleri (ufalanan zemin, vinç, konveyör, çark, trambolin, buz) parkurlara
# dağılmış durumda. Oyuncu tumble'da OTOMATİK KOŞMUYOR ve sonda tuşa basmıyor,
# yani kadraja yalnız başlangıcın ilk ~20 birimi giriyor: "ŞANTİYE FİNALİ" (19)
# altı engel türünü de içerir ama hepsi ileride kalır ve altı adayın beşi
# "kadraj dışı" düşer (ölçüldü). "ÇÜRÜK ÇATILAR" (3) seçildi: üç ufalanan zemini
# x=10, 15.5 ve 21'de, yani BAŞLANGIÇ KADRAJININ İÇİNDE.
#
# Kayıt dosyasının yolunu Godot `user://`den türetir; `capture.py::_kayit_tohumla`
# aynı yolu kullanıyor — iki yerde iki farklı tanım olmasın diye o desen taklit
# edildi.
KAYIT = {
    "bibo-tumble": {"veri": {"course_current": 3, "course_unlocked": 3}},
    # aurora `SaveBus` kullanmıyor, kendi `Save` autoload'ı var — dosya adı
    # türetilemez, açıkça verilir.
    "aurora-2048": {"dosya": "aurora2048.save", "veri": {
        "last_mode": "classic",
        # SON İKİ HÜCRE BİLEREK EŞİT: on altı hücre on altı FARKLI değerle
        # dolsaydı ne boş hücre ne birleşme kalırdı, `can_move()` false döner
        # ve oyun ÖLDÜN panelini açıp tahtayı örterdi. Bir çift, tahtayı
        # oynanabilir tutar ve yine on beş farklı değer ölçülür.
        "grid_classic": [[2, 4, 8, 16], [32, 64, 128, 256],
                         [512, 1024, 2048, 4096], [8192, 16384, 32768, 32768]],
        "score_classic": 100000,
        # Açılış ipucu etiketi tahtanın üstünde duruyor; ölçümle işi yok.
        "seen_hint": True,
    }},
}


def _kayit_tohumla(proj: Path, kum: str, kayit: dict) -> None:
    """Kum havuzundaki `user://<dosya>` kayıt dosyasını önceden yazar.

    Dosya adı verilmezse oyunun kendi `SaveBus.configure("<id>", …)` çağrısından
    türetilir; elle tutulan bir eşleme tablosu oyun eklenince sessizce eskirdi.
    """
    import re
    pg = proj / "project.godot"
    if not pg.exists():
        return
    m = re.search(r'^config/name="([^"]+)"', pg.read_text(encoding="utf-8"), re.M)
    if not m:
        return
    dosya = str(kayit.get("dosya", ""))
    if not dosya:
        for gd in sorted(proj.glob("scripts/**/*.gd")):
            mm = re.search(r'SaveBus\.configure\(\s*"([^"]+)"',
                           gd.read_text(encoding="utf-8", errors="ignore"))
            if mm:
                dosya = f"{mm.group(1)}.save"
                break
    if not dosya:
        return
    hedef = (Path(kum) / "Library/Application Support/Godot/app_userdata"
             / m.group(1) / dosya)
    hedef.parent.mkdir(parents=True, exist_ok=True)
    hedef.write_text(json.dumps(kayit["veri"], indent="\t"), encoding="utf-8")


def kosu_havuzlu(oyun: str, kare: Path | None = None) -> dict:
    """Taramalı oyunlarda birkaç noktada ölçer ve figürleri HAVUZLAR.

    Havuzlama ADA göre: aynı figür iki durakta da görünürse bir kez sayılır
    ve EN DÜŞÜK kontrastı tutulur — bir yüzey herhangi bir açıdan okunmuyorsa
    o kusur gerçektir, ortalama onu gizlememeli.
    """
    duraklar = TARAMA.get(oyun)
    if not duraklar:
        return kosu(oyun, kare)
    havuz: dict[str, dict] = {}
    aday = 0
    atlanan_kutu = 0
    atlanan_piksel = 0
    atlanan_kucuk = 0
    bekleme_asimi = 0
    perde = 0.0
    perde_ad = ""
    ilk_kare = kare
    for i, d in enumerate(duraklar):
        x = float(d) if isinstance(d, float) else None
        st = int(d) if isinstance(d, int) and not isinstance(d, bool) else None
        s = kosu(oyun, ilk_kare if i == 0 else None, x, st)
        if "hata" in s:
            if i == 0:
                return s
            continue                     # bir durak düşerse ötekiler sürer
        aday = max(aday, int(s.get("aday", 0)))
        atlanan_kutu = max(atlanan_kutu, int(s.get("atlanan_kutu", 0)))
        atlanan_piksel = max(atlanan_piksel, int(s.get("atlanan_piksel", 0)))
        atlanan_kucuk = max(atlanan_kucuk, int(s.get("atlanan_kucuk", 0)))
        bekleme_asimi += int(s.get("bekleme_asimi", 0))
        if float(s.get("perde_pay", 0.0)) > perde:
            perde = float(s.get("perde_pay", 0.0))
            perde_ad = str(s.get("perde_ad", ""))
        for f in s.get("figurler", []):
            ad = str(f.get("ad", ""))
            eski = havuz.get(ad)
            if eski is None or float(f["kontrast"]) < float(eski["kontrast"]):
                havuz[ad] = f
    return {"figurler": list(havuz.values()), "aday": aday,
            "atlanan_kutu": atlanan_kutu, "atlanan_piksel": atlanan_piksel,
            "atlanan_kucuk": atlanan_kucuk,
            "bekleme_asimi": bekleme_asimi,
            "perde_pay": perde, "perde_ad": perde_ad,
            "duraklar": len(duraklar)}


def kosu(oyun: str, kare: Path | None = None,
         oyuncu_x: float | None = None, settle: int | None = None) -> dict:
    proj = KOK / "games" / oyun
    gecici = proj / "_qa_fg.gd"
    shutil.copy(Path(__file__).resolve().parent / "figureground.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-fg-home-")
    js = Path(tempfile.mkdtemp(prefix="umuty-fg-out-")) / "fg.json"
    env = dict(os.environ, HOME=kum, QA_FG=str(js), NH_SEED="20260810",
               QA_SCENE=SAHNE.get(oyun, ""),
               QA_EKRAN=EKRAN.get(oyun, ""),
               QA_SETTLE=(str(settle) if settle is not None
                          else (str(SETTLE.get(oyun, "")) if oyun in SETTLE else "")),
               QA_FG_OYUNCU_X=str(oyuncu_x) if oyuncu_x is not None else "",
               QA_DUMP=str(kare) if kare else "")
    if oyun in KAYIT:
        _kayit_tohumla(proj, kum, KAYIT[oyun])
    try:
        r = subprocess.run([str(GODOT), "--path", str(proj), "-s", "res://_qa_fg.gd"],
                           # 300 → 600: sonda artık figürleri TEK TEK ölçüyor
                           # (üst üste binen düzenlerde tek geçiş yanlış
                           # ölçüyordu) ve bibo-bash'te 90 aday × altı kare
                           # ile koşu uzadı. Kısa zaman aşımı, ölçüm kusurunu
                           # "zaman aşımı" diye yanlış raporlardı.
                           capture_output=True, text=True, timeout=600, env=env)
        if not js.is_file():
            son = [s for s in (r.stdout or "").splitlines() if "[FG]" in s]
            return {"hata": son[-1] if son else "çıktı yok"}
        d = json.loads(js.read_text(encoding="utf-8"))
        # MENÜDE KALINDI = ÖLÇÜM DEĞİL. Sonda oynanışı altı kez denedi ve
        # menü açık kaldı; bu durumda "0 figür" bir sonuç değil, ölçümün
        # hiç yapılmadığının itirafıdır. Hata olarak dönmezse çağıran onu
        # "eşik altı 0 → temiz" diye okur (bkz. figureground.gd başlığı).
        if d.get("menude_kalindi"):
            return {"hata": "menüde kalındı — oynanış başlamadı"}
        return d
    except subprocess.TimeoutExpired:
        return {"hata": "zaman aşımı"}
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
        shutil.rmtree(js.parent, ignore_errors=True)


def kalintilari_sil() -> int:
    """Önceki koşumdan kalan sondaları süpürür.

    `kosu()` sondayı `finally` ile siliyor — ama `finally` SERT ÖLDÜRMEDE
    çalışmaz. `capture.py` bu tuzağa düşmüştü: disk dolunca koşu ENOSPC ile
    öldü ve `_qa_shoot.gd` proje kökünde kaldı; kapı onu yakaladı çünkü
    `all_resources` ile APK'ye girerdi. Bu sonda artık bir değil SEKİZ projeye
    kopyalanıyor, yani aynı riskin sekiz katı var.
    """
    n = 0
    for kalinti in sorted((KOK / "games").glob("*/_qa_fg.gd")):
        kalinti.unlink(missing_ok=True)
        Path(str(kalinti) + ".uid").unlink(missing_ok=True)
        n += 1
    return n


def main() -> int:
    kalintilari_sil()
    argv = sys.argv[1:]
    # `--kare DIZIN`: ölçümün yapıldığı kareyi PNG olarak yazar. Sayı kusuru
    # gösterir, kare NEDENİNİ; ikisi olmadan yanlış teşhis ucuzdur.
    kare_dizin = None
    if "--kare" in argv:
        i = argv.index("--kare")
        if i + 1 < len(argv):
            kare_dizin = Path(argv[i + 1])
            kare_dizin.mkdir(parents=True, exist_ok=True)
            # Dizin adı `--` ile başlamadığı için oyun adı sanılırdı; indisle
            # çıkarılır, adı karşılaştırarak değil (yol normalleşmesi sessizce
            # eşleşmeyi bozar).
            del argv[i:i + 2]
        else:
            del argv[i]
    hedef = [a for a in argv if not a.startswith("--")] or OYUNLAR
    kotu = 0
    for oyun in hedef:
        print(f"\n── {oyun} ──")
        s = kosu_havuzlu(oyun, kare_dizin / f"{oyun}.png" if kare_dizin else None)
        if "hata" in s:
            print(f"  HATA: {s['hata']}")
            kotu += 1
            continue
        f = s.get("figurler", [])
        # ÖLÇÜLEBİLENİN YANINDA ÖLÇÜLEMEYENİ DE BAS. Aday sayısı ile ölçülen
        # sayısı arasındaki fark sessizce kaybolursa, "hepsi eşiğin üstünde"
        # cümlesi ölçülemeyenleri saymadığı için yanlış olur.
        aday = int(s.get("aday", len(f)))
        # OKUNAMAYACAK KADAR KÜÇÜKLER PAYDADAN ÇIKAR. "Ölçemedim" ile
        # "ölçülmesi gerekmiyor" aynı şey değil; ikisi aynı sayıya girince
        # kapsam oranı gerçeği söylemiyor (bibo-dash: 81 adayın yarısı 6
        # pikselden küçüktü ve kapsam %9 görünüyordu).
        kucuk = int(s.get("atlanan_kucuk", 0))
        aday = max(0, aday - kucuk)
        if aday > len(f) or kucuk:
            print(f"  aday {aday} figürün {len(f)} tanesi ölçüldü — "
                  f"{s.get('atlanan_kutu', 0)} kutusuz/kadraj dışı, "
                  f"{s.get('atlanan_piksel', 0)} örtülü/değişmeyen"
                  + (f" · {kucuk} okunamayacak kadar küçük (paydada değil)"
                     if kucuk else ""))
        asim = int(s.get("bekleme_asimi", 0))
        if asim:
            # Sayaç sinyali gelmeden üst sınıra dayanan figür. Sıfır
            # olmalı; sıfır değilse ölçüm o figürlerde eski tahmine
            # düşmüş demektir ve sessiz geçmemeli.
            print(f"  · {asim} figürde gizleme sinyali gelmedi — "
                  f"üst sınıra dayanıldı (ölçüm yapıldı ama şüpheli)")
        if not f:
            print("  ölçülecek figür yok")
            kotu += 1
            continue
        # ── ADAYLARIN ÇOĞU ÖRTÜLÜYSE BU BİR KONTRAST SONUCU DEĞİL ────────
        #
        # ÖLÇÜLEN KUSUR (2026-10-02): bibo-dash'in "19/23 eşik altı, ortanca
        # 1,18" sonucu tamamen sahteydi. `--kare` ile ölçüm karesi dökülüp
        # BAKILDI: oyuncu çoktan ölmüş, ekranın ortasını "YERE ÇAKILDIN!"
        # paneli ve yarı saydam koyu ölüm perdesi kaplıyor. Figürlerin
        # %87'si panelin arkasında, görünenler de perdenin ALTINDAN
        # ölçülüyordu — kontrastın 1,1'e çökmesinin sebebi buydu.
        #
        # Araç bunu söyleyebilirdi ama söylemiyordu: "aday 93, ölçülen 0"
        # satırını basıp sonra kontrast tablosunu basmaya devam ediyordu.
        # Sayı tablosu bastığı anda insan ona inanıyor.
        #
        # Kural: adayların çoğu ölçülemiyorsa önce ORTAM şüphelidir
        # (açık modal, ölüm perdesi, sahne geçişi). Araç artık bunu
        # yüksek sesle söylüyor ve sonucu "sonuç" diye sunmuyor.
        # Ortamın sağlığını OTOMATİK yargılamak İKİ KEZ DENENDİ VE İKİSİ DE
        # ELENDİ (aşağıya bakınız). Perde payı yine de bilgi olarak basılır:
        # yüksekse insan `--kare` ile kareye bakmalıdır.
        perde = float(s.get("perde_pay", 0.0))
        if perde >= 0.55:
            print(f"  · ekranın %{100 * perde:.0f}'ini kaplayan bir Control var "
                  f"(`{s.get('perde_ad', '?')}`) — arka plan da olabilir, perde de. "
                  f"Sayılar şüpheliyse `--kare` ile BAK.")
        f.sort(key=lambda x: x["kontrast"])
        # `ışık×` = ekran parlaklığı / albedo. Kusurun MALZEMEDE mi
        # AYDINLATMADA mı olduğunu ayıran sütun budur: albedo normal ama
        # ışık× düşükse prop'a ışık ulaşmıyordur, rengini ağartmak çare
        # değildir (bkz. KALAN_ISLER 0z-hh — sekiz deneme bu sütun
        # okunmadığı için yapıldı).
        # `uzak` = oyuncuya yatay mesafe. "Işık kusuru mu, kapsam kusuru mu"
        # sorusunu ayırır: 30 m ötedeki süsün kontrastı oynanabilirliği
        # etkilemez, oyuncunun dibindeki kasanınki eder.
        print(f"  {'figür':<20}{'kontrast':>10}{'albedo':>9}{'ekran':>9}"
              f"{'zemin':>9}{'ışık×':>8}{'uzak':>7}{'doluluk':>9}")
        for x in f:
            im = "  " if x["kontrast"] >= ESIK else " ✗"
            # 2B figürde malzeme albedo'su YOKTUR (sonda 0 döner). Bölmek
            # altı haneli sahte bir "ışık çarpanı" basardı; çizgi dürüsttür.
            alb = x.get("albedo_L", 0) or 0.0
            ork = f"{x['figur_parlaklik'] / alb:>8.2f}" if alb > 0 else f"{'—':>8}"
            uz = x.get("uzaklik", -1)
            uzs = f"{uz:>6.0f}m" if uz is not None and uz >= 0 else f"{'—':>7}"
            print(f"  {x['ad'][:20]:<20}{x['kontrast']:>9.2f}:1"
                  f"{alb:>9.3f}{x['figur_parlaklik']:>9.3f}"
                  f"{x['zemin_parlaklik']:>9.3f}{ork}{uzs}"
                  f"{x['doluluk'] * 100:>8.0f}%{im}")
        dusuk = [x for x in f if x["kontrast"] < ESIK]
        ks = [x["kontrast"] for x in f]
        ds = [x["doluluk"] for x in f]
        print(f"\n  kontrast: en düşük {min(ks):.2f}:1 · ortanca "
              f"{sorted(ks)[len(ks) // 2]:.2f}:1 · en yüksek {max(ks):.2f}:1")
        print(f"  doluluk : %{min(ds) * 100:.0f} – %{max(ds) * 100:.0f} "
              f"(yayılım %{(max(ds) - min(ds)) * 100:.0f})")
        alb = [x.get("albedo_L", 0) for x in f if x.get("albedo_L")]
        if alb:
            oran = [x["figur_parlaklik"] / max(x["albedo_L"], 1e-6)
                    for x in f if x.get("albedo_L")]
            print(f"  albedo  : {min(alb):.3f} – {max(alb):.3f}  "
                  f"(ışık çarpanı {min(oran):.2f}× – {max(oran):.2f}×)")
            if max(oran) > 0 and min(oran) / max(oran) < 0.35:
                print("  ! ışık çarpanı figürler arasında 3 kattan fazla değişiyor —"
                      " sorun palette değil AYDINLATMADA")
        # ── KAPSAM HÜKMÜ ETKİLER — ÖNCEDEN YALNIZ BASILIYORDU ────────────
        #
        # Aday/ölçülen farkı yukarıda basılıyordu ama SONUCA hiç karışmıyordu:
        # bibo-tumble 8 adayın 2'siyle `✓ 2 figürün tamamı 3:1 üstünde` deyip
        # TEMİZ sayılıyordu. Sahnenin dörtte üçü hiç ölçülmemişken "temiz"
        # demek, bilgi değil güven üretir (bkz. STUDYO_STANDARDI §0 kural 9).
        #
        # MANTIKSAL ASİMETRİ — bu kuralın can alıcı yeri:
        #   · Düşük kapsam bir **✓'yi** geçersizler. Kanıt yokluğu, yokluk
        #     kanıtı değildir; ölçülmeyen figür geçti sayılamaz.
        #   · Düşük kapsam bir **✗'yi geçersizlemez.** Ölçülen figür gerçekten
        #     eşiğin altındaysa o kusur gerçektir; az örneklemde bulunmuş
        #     olması onu yok etmez — yalnız geri kalanı BİLİNMEZ kılar.
        #
        # EŞİK VERİDEN SEÇİLDİ, uydurulmadı (2026-10-03 taraması):
        #   aurora 16/16 · market 16/16 · card-royale 7/7 · night-hunt 5/5
        #   · okey-classic 17/22 = %77  ‖  tumble 2/8 = %25 · bash 21/92 =
        #   %23 · dash 11/81 = %14
        # %77 ile %25 arasında geniş ve net bir boşluk var; eşik oraya kondu.
        KAPSAM_ESIK = 0.50
        kapsam = len(f) / max(1, aday)
        if dusuk:
            print(f"  ✗ {len(dusuk)}/{len(f)} figür {ESIK:.0f}:1 eşiğinin ALTINDA")
            if kapsam < KAPSAM_ESIK:
                print(f"    (bu hüküm sahnenin yalnız %{kapsam * 100:.0f}'ini "
                      f"kapsıyor — kalan {aday - len(f)} figür BİLİNMİYOR, "
                      f"geçti sayılamaz)")
            kotu += 1
        elif kapsam < KAPSAM_ESIK:
            print(f"  ! ÖRNEKLEM YETERSİZ: {aday} adayın yalnız {len(f)} tanesi "
                  f"(%{kapsam * 100:.0f}) ölçüldü — ölçülenler eşiği geçiyor ama "
                  f"bu 'temiz' DEĞİLDİR; sahnenin çoğu hiç görülmedi")
            kotu += 1
        else:
            print(f"  ✓ {len(f)} figürün tamamı {ESIK:.0f}:1 üstünde "
                  f"({aday} adayın %{kapsam * 100:.0f}'i ölçüldü)")
    print(f"\n[figureground] -> {'DIKKAT' if kotu else 'TEMİZ'}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""ÖLÜ KAYIT ANAHTARI KAPISI — okunan ama hiç yazılmayan kayıt anahtarları.

NEDEN VAR
=========
2026-10-21 denetiminde beş ayrı oyunda bağımsız olarak aynı desen bulundu:
bir kayıt anahtarı `get_value` ile OKUNUYOR ama hiçbir yerde `set_value`
edilmiyor. Sonuç iki biçimde görünür:

  1. İÇERİK KAPISI — anahtarın arkasındaki içerik oyuncuya HİÇ ulaşmaz.
     night-hunt: `nh_silah_1/2` okunuyor, yazılmıyor, silah seçim ekranı yok
     → 24 silahın 22'si (%91,7) erişilemez.
     okey-classic: `okey_masa` okunuyor, yazılmıyor
     → 24 botun 21'i, 8 kadronun 7'si erişilemez.

  2. KALICI OLMAYAN AYAR — oyuncu ayarı değiştirir, oyunu kapatır, ayar geri gelir.
     `titresim` beş oyunda, `music_on`/`sfx_on` bibo-dash'te,
     `music_vol`/`sfx_vol` aurora-2048'de (üstelik ses ayarı ekranı hiç yok).

Bu, hafızadaki "sessiz yol kusurları" sınıfının kayıt katmanındaki hâli:
kod çalışır, test geçer, hiçbir şey olmaz.

YANLIŞ POZİTİF TUZAĞI
=====================
İlk sürüm yorum satırlarını ayıklamıyordu ve `save_bus.gd` içindeki bir
ÖRNEK yorum (`#  var owned: Array = SaveBus.get_value("owned", ...)`) beş
oyunda sahte bulgu üretti. Bu sürüm yorumları ve çok satırlı dizgileri atar.
Yazma tarafında `set_value` DIŞINDA `set_many({...})` da sayılır.

ÜÇ KÖRLÜK — ANAHTAR REGEXİN BAKTIĞI YERDE DEĞİLSE GÖRÜNMEZ (2026-10-31)
=======================================================================
Araç `set_value("ad"` kalıbını arıyordu. Anahtar BAŞKA BİÇİMDE kuruluyorsa
yazma hiç sayılmıyor ve canlı bir anahtar ÖLÜ bildiriliyordu. Üç biçim
ölçüldü:

  1. BİÇİM DİZGİSİ — `bibo-tumble/scripts/main.gd:1779`
         SaveBus.set_value("best_time_%d" % course_idx, best_time)
     Anahtar `best_time_0` GERÇEKTEN yazılıyor; araç `"best_time_%d"`
     dizgisini `[A-Za-z0-9_]+` kalıbına uymadığı için hiç görmüyordu ve
     `best_time_0`ı (okuması `tests/smoke_boot.gd:71`de) ölü sayıyordu.
     **Kusur kodda değil ARAÇTAYDI** — main.gd'de değişiklik gerekmedi.

  2. DOLAYLI ÇAĞRI — `okey-classic/scripts/ui/menu_view.gd`
         sb.call("set_value", "okey_masa", _masa_i)
     Anahtar birinci değil İKİNCİ argüman. Depoda 61 çağrı yeri böyle;
     menüde yazılan her ayar araca göre "hiç yazılmamış"tı.

  3. SARMALAYICI PARAMETRESİ — `bibo-dash/scripts/systems/menus_dash.gd`
         :454  func _setting_btn(pos, caption, key: String, apply: Callable):
         :461          SaveBus.set_value(key, on)
         :443  _setting_btn(pos, tr("SHELL_MUSIC"), "music_on", func(on): …)
     Anahtar fonksiyonun PARAMETRESİ; gerçek değeri ÇAĞRI YERİNDE duruyor.
     `key` bir `const` olmadığı için çözülemiyordu ve yazma SAYILMIYORDU —
     oysa okuma tarafı literaldi (`get_value("music_on", true)`,
     `main.gd:3236`) ve GÖRÜLÜYORDU. Tek yanlı görüş tam olarak bir sahte
     ölü anahtar üretir: araç `music_on` ve `sfx_on`u ÖLÜ bildirdi, oysa
     ikisini de duraklama menüsü gerçekten yazıyor. ÖLÇÜLDÜ: 2 → 0.
     Bu üç biçimin ortak dersi aynı: **anahtar yazmanın SON bir adım
     uzağına taşındığı her yerde regex kör kalır.**

Çözüm: anahtar hem doğrudan hem dolaylı biçimde aranır; biçim dizgileri
KALIP olarak tutulur ve okunan anahtarı eşleştirir; parametresini
`set_value`a geçiren fonksiyonlar bulunur ve o parametre KONUMUNDAKİ çağrı
yeri literali yazma sayılır (bkz. `_sarmalayici`).

KASITLI ASİMETRİ — SARMALAYICI YALNIZ YAZMA TARAFINDA ÇÖZÜLÜR
=============================================================
`_sarmalayici` okuma tarafına UYGULANMADI ve bu ÖLÇÜLMÜŞ bir karardır.
Yazma tarafını çözmek yalnız sahte bulgu KALDIRIR. Okuma tarafını da çözmek
YENİ bulgu ÜRETİR — denendi (2026-10-31) ve aurora-2048'de üç bulgu çıktı:
`best_classic` · `best_mini` · `best_big`. **ÜÇÜ DE SAHTEYDİ.** Okuma
sarmalayıcıdan geçiyor (`_sget("best_classic")`, main.gd:1436) ama YAZMA da
bir sarmalayıcının DÖNÜŞ DEĞERİNDEN geçiyor:

    func _k(base: String) -> String:
        return "%s_%s" % [base, MODES[_mode]["id"]]      # main.gd:1389
    Save.set_many({ _k("best"): _best, … })              # main.gd:1713

Yani okuma tarafını TEK BAŞINA açmak kapıyı üç sahte bulguyla kırmızı
yapardı. Simetri ancak dönüş değerinden kurulan anahtarlar da çözülürse
doğru olur (`_k("best")` → `best_%s` kalıbı); ikisi birlikte yapılacak bir
iştir. Yazma tarafı tek başına bedava ve kayıpsız: hiçbir bulgu eklemedi,
iki sahtesini kaldırdı.

⚠ BU GEREKÇEYİ ÖLÇMEDEN YAZMIŞTIM. İlk hâli "okuma tarafı da çözülse yeni
bulgu çıkmıyor" diyordu — ölçüm üç bulgu gösterdi. Bir ölçüm aracının
künyesine ölçülmemiş bir sayı yazmak, aracın kendi hatası sınıfındandır:
sonraki okuyucu o cümleye güvenip simetriyi açar ve kapıyı sahte bulguyla
kırmızıya düşürür.

KALIP ÇÖZÜMÜ VE "FAZLA GENİŞ" KORUMASI
======================================
`"%s_%d" % [KEY, slot]` (okey `save_game.gd`) gövdesi yalnız `_` — tek
başına BÜTÜN anahtarları eşleştirir ve kapıyı sessizce körleştirirdi.
Bu yüzden iki kademe var:

  a) ÇÖZ — belirtecin karşılığı aynı dosyada bir `const` ise değeri konur:
     `"%s_%d" % [KEY, slot]` + `const KEY := "okey_save"` → `okey_save_%d`.
  b) REDDET — çözüldükten sonra harf/rakam gövdesi 3 karakterden kısaysa
     kalıp EŞLEŞTİRMEDE KULLANILMAZ, raporda "fazla geniş" diye listelenir.
     Ölçemediğini ölçmüş saymak, ölçmemekten kötüdür.

KULLANIM
========
    python3 tools/qa/olu_anahtar.py
    python3 tools/qa/olu_anahtar.py --karsi-sinama
Çıkış kodu: 0 = temiz, 1 = ölü anahtar var.
"""
from __future__ import annotations

import collections
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
# ── ANAHTAR İKİ BİÇİMDE DE ARANIR ─────────────────────────────────────────
# DOĞRUDAN: `get_value("ad"` · `set_value("ad"`
# DOLAYLI : `sb.call("get_value", "ad"` — anahtar İKİNCİ argüman (61 yer).
# Üçüncü grup satırın KALANI: biçim dizgisinin `% [KEY, slot]` argümanları
# oradan okunur (bkz. `_coz`).
## Anahtar ya dizgi (`"ad"`), ya da bir `const` adı (`K_KAYIP`) olabilir;
## `const` çözülemezse (yerel değişken, alan erişimi) o çağrı SAYILMAZ —
## uydurulmuş bir anahtar, olmayan bir kusur demektir.
_ANAHTAR = (r'(?:"(?P<d>[^"\n]*)"|\'(?P<t>[^\'\n]*)\''
            r'|(?P<s>[A-Za-z_][A-Za-z0-9_]*))(?P<k>[^\n]*)')
OKU = re.compile(r'(?:get_value\s*\(|call\s*\(\s*["\']get_value["\']\s*,)\s*'
                 + _ANAHTAR)
YAZ = re.compile(r'(?:set_value\s*\(|call\s*\(\s*["\']set_value["\']\s*,)\s*'
                 + _ANAHTAR)
MANY = re.compile(r'set_many\(\s*\{(.*?)\}\s*\)', re.S)
STR = re.compile(r'["\']([A-Za-z0-9_]+)["\']')
DUZ = re.compile(r'^[A-Za-z0-9_]+$')
BELIRTEC = re.compile(r'%[-+ 0#]*[0-9*]*(?:\.[0-9*]+)?[sdifxXeEgGoc]')
## ── SARMALAYICI: PARAMETRESİNİ `set_value`A GEÇİREN FONKSİYON ────────────
## `func _setting_btn(pos, caption, key, apply): SaveBus.set_value(key, on)`
## Burada anahtar bir dizgi DEĞİL, parametre adıdır; değeri çağrı yerinde.
## `FONKSIYON` yalnız SÜTUN 0'daki `func`ı yakalar: gövde içindeki isimsiz
## lambda (`func(on: bool) -> void:`) girintili olduğu için eşleşmez —
## eşleşirse lambda gövdesi üst fonksiyonun gövdesinden kopardı.
FONKSIYON = re.compile(r'^func\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(', re.M)
## `set_value(key, …)` / `call("set_value", key, …)` — anahtar yerinde bir
## KİMLİK var. Virgül şart: `set_value(key)` diye bir çağrı anlamsızdır.
YAZAN_PARAM = re.compile(r'(?:set_value\s*\(|call\s*\(\s*["\']set_value["\']\s*,)'
                         r'\s*([A-Za-z_][A-Za-z0-9_]*)\s*,')
## `const KEY := "okey_save"` — kalıp çözümünde kullanılır.
SABIT = re.compile(r'^\s*const\s+([A-Za-z_][A-Za-z0-9_]*)\s*:?=\s*'
                   r'["\']([A-Za-z0-9_]+)["\']', re.M)
## Kalıbın eşleştirmede kullanılabilmesi için gereken en az gövde uzunluğu.
## 3 ÖLÇÜMLE KONDU: `"%s_%d"` (gövde "_") her anahtarı eşleştirip kapıyı
## körleştiriyordu; `"bm_%d_%d"` (gövde "bm") hâlâ dar ama `const` çözümü
## olmadan anlamlı bir sınır kalmıyor — bu yüzden 3'ün altı REDDEDİLİR.
KALIP_EN_AZ_GOVDE = 3

## ── TESTLER TARANMAZ (2026-10-31) ─────────────────────────────────────────
## Kapının sorusu "OYUNCU bu içeriğe ulaşabiliyor mu?"dur; test bir oyuncu
## değildir. Testler tarandığı sürece İKİ SAHTE BULGU ÖLÇÜLDÜ, ikisi de aynı
## sebepten: test anahtarı DÜZ YAZIYOR, üretim kodu KALIP/`const`/SARMALAYICI
## ile kuruyor.
##   bibo-tumble `best_time_0`      — okuma `tests/smoke_boot.gd:71`,
##                                    yazma `main.gd:1779` biçim dizgisiyle
##   bibo-market `ad_kayip_sayisi`  — okuma `tests/deadlock_ad_check.gd:43`,
##                                    yazma `ad_bus.gd:107` `_yaz(K_KAYIP,…)`
##                                    sarmalayıcısıyla (hiçbir regex göremez)
## `kaynak_baglilik.py` ve `olu_varlik.py` da testleri atlıyor; aynı kural.
ATLA = ("/android/", "/.godot/", "/tests/", "/build/", "/export/")

ICERIK_IPUCU = ("silah", "harita", "masa", "mod", "tema", "kadro", "bolum",
                "level", "arena", "karakter", "kostum")


def yorumsuz(t: str) -> str:
    """Yorum satirlarini ve uc-tirnakli blok dizgileri atar."""
    t = re.sub(r'"""(?:.|\n)*?"""', "", t)
    cikti = []
    for satir in t.splitlines():
        s = satir
        # dizgi içindeki # korunmalı: kaba ama yeterli — tek/çift tırnak sayısı
        tek = 0
        for i, ch in enumerate(s):
            if ch in "\"'":
                tek ^= 1
            elif ch == "#" and not tek:
                s = s[:i]
                break
        cikti.append(s)
    return "\n".join(cikti)


def _coz(kalip: str, kuyruk: str, sabitler: dict) -> str:
    """`"%s_%d"` + `% [KEY, slot]` + `const KEY := "okey_save"` → `okey_save_%d`.

    Karşılığı sabit OLMAYAN belirteç (değişken, alan erişimi) yerinde kalır:
    uydurulmuş bir değer koymak, ölçmediğini ölçmüş saymak olurdu.
    """
    arg: list[str] = []
    m = re.match(r'\s*%\s*\[([^\]]*)\]', kuyruk)
    if m:
        arg = [a.strip() for a in m.group(1).split(",")]
    else:
        m = re.match(r'\s*%\s*([A-Za-z_][A-Za-z0-9_.]*)', kuyruk)
        if m:
            arg = [m.group(1)]
    parca: list[str] = []
    son = 0
    for i, b in enumerate(BELIRTEC.finditer(kalip)):
        parca.append(kalip[son:b.start()])
        deger = sabitler.get(arg[i]) if i < len(arg) else None
        parca.append(deger if deger else b.group(0))
        son = b.end()
    parca.append(kalip[son:])
    return "".join(parca)


def _desen(kalip: str):
    """Kalıp → eşleme regexi. Gövdesi çok kısaysa None (bkz. KALIP_EN_AZ_GOVDE)."""
    govde = re.sub(r'[^A-Za-z0-9]', "", BELIRTEC.sub("", kalip))
    if len(govde) < KALIP_EN_AZ_GOVDE:
        return None
    parca: list[str] = []
    son = 0
    for b in BELIRTEC.finditer(kalip):
        parca.append(re.escape(kalip[son:b.start()]))
        parca.append(r'[A-Za-z0-9_]+')
        son = b.end()
    parca.append(re.escape(kalip[son:]))
    return re.compile("^" + "".join(parca) + "$")


def _argumanlar(t: str, acilis: int, en_cok: int = 16) -> list[str]:
    """`(` konumundan başlayıp ÜST DÜZEY argümanları ayırır.

    ⚠ `split(",")` BURADA YANLIŞ CEVAP VERİR. Gerçek çağrı şöyle:
        _setting_btn(Vector2(150.0, 580.0), tr("SHELL_MUSIC"), "music_on",
                     func(on: bool) -> void: …)
    Kaba bölme `Vector2(150.0`i bir argüman sanır ve anahtar İKİ sıra
    kayar — yanlış konumdan okunan bir anahtar, uydurulmuş anahtardır.
    Bu yüzden parantez/köşeli/süslü derinliği ve dizgi içi sayılır.

    Çağrı kapanmadan metin bitse bile toplanan argümanlar döner: lambda
    gövdesi satırlara yayıldığı için çağrının kapanışı çok uzakta olabilir
    ve anahtar o noktadan ÖNCE okunmuş olur.
    """
    if acilis >= len(t) or t[acilis] != "(":
        return []
    arg: list[str] = []
    gecerli: list[str] = []
    derinlik = 0
    tirnak = ""
    i = acilis
    while i < len(t) and len(arg) < en_cok:
        ch = t[i]
        if tirnak:
            gecerli.append(ch)
            if ch == tirnak and t[i - 1] != "\\":
                tirnak = ""
        elif ch in "\"'":
            tirnak = ch
            gecerli.append(ch)
        elif ch in "([{":
            derinlik += 1
            if derinlik > 1:
                gecerli.append(ch)
        elif ch in ")]}":
            derinlik -= 1
            if derinlik == 0:
                arg.append("".join(gecerli))
                return arg
            gecerli.append(ch)
        elif ch == "," and derinlik == 1:
            arg.append("".join(gecerli))
            gecerli = []
        else:
            gecerli.append(ch)
        i += 1
    if gecerli.count("\n") < len(gecerli):
        arg.append("".join(gecerli))
    return arg


def _sarmalayici(t: str, sabitler: dict) -> tuple[list, list]:
    """Anahtarı PARAMETRESİNDEN yazan fonksiyonların çağrı yerlerindeki
    literaller → (düz adlar, kalıplar). Bkz. künye, üçüncü körlük biçimi.

    İKİ KADEMELİ ve KASITLI OLARAK DAR:
      a) hangi fonksiyon hangi PARAMETRE KONUMUNDAN yazıyor (gövde taraması)
      b) o konumda ÇAĞRI YERİ ne veriyor — yalnız dizgi literali ya da aynı
         dosyadaki bir `const`. Değişken/alan geçiliyorsa SAYILMAZ.
    (b)'yi geniş tutmak kapıyı körleştirirdi: "bu fonksiyon bir şey yazıyor,
    öyleyse her anahtar yazılmıştır" demek bütün ölü anahtarları örter.
    Tek dosya içinde kalınır — GDScript'te `func` dosyanın sınıfına aittir.
    """
    basliklar = [(m.group(1), m.start(), m.end()) for m in FONKSIYON.finditer(t)]
    hedef: dict[str, set] = {}
    for i, (ad, _bas, son) in enumerate(basliklar):
        p_ad = []
        for parca in _argumanlar(t, son - 1):
            m = re.match(r'\s*([A-Za-z_][A-Za-z0-9_]*)', parca)
            p_ad.append(m.group(1) if m else "")
        if not p_ad:
            continue
        govde_son = basliklar[i + 1][1] if i + 1 < len(basliklar) else len(t)
        for ym in YAZAN_PARAM.finditer(t[son:govde_son]):
            if ym.group(1) in p_ad:
                hedef.setdefault(ad, set()).add(p_ad.index(ym.group(1)))
    duz: list[str] = []
    kalip: list[str] = []
    for ad, konumlar in hedef.items():
        # `(?<!func )`: tanım satırının kendisi bir çağrı yeri DEĞİLDİR;
        # yoksa parametre adı (`key`) anahtar sanılırdı.
        for cm in re.finditer(r'(?<!func )\b%s\s*\(' % re.escape(ad), t):
            arglar = _argumanlar(t, cm.end() - 1)
            for k in konumlar:
                if k >= len(arglar):
                    continue
                a = arglar[k].strip()
                am = re.fullmatch(r'["\']([^"\']*)["\']', a)
                deger = am.group(1) if am else sabitler.get(a)
                if not deger:
                    continue
                if DUZ.match(deger):
                    duz.append(deger)
                elif BELIRTEC.search(deger):
                    kalip.append(deger)
    return duz, kalip


def _anahtarlar(t: str, desen: re.Pattern, sabitler: dict) -> tuple[list, list]:
    """Bir dosyada bir çağrı türünün anahtarları → (düz adlar, kalıplar)."""
    duz: list[str] = []
    kalip: list[str] = []
    for m in desen.finditer(t):
        ad = m.group("d") if m.group("d") is not None else m.group("t")
        if ad is None:
            # Dizgi değil kimlik: ancak aynı dosyadaki bir `const` ise bilinir.
            ad = sabitler.get(m.group("s") or "")
        if not ad:
            continue
        if DUZ.match(ad):
            duz.append(ad)
        elif BELIRTEC.search(ad):
            kalip.append(_coz(ad, m.group("k"), sabitler))
    return duz, kalip


def tara(oyun_dizin: pathlib.Path) -> tuple[collections.Counter, set, list, list]:
    """(okunan düz anahtarlar, yazılan düz anahtarlar, yazma kalıpları,
    okuma kalıpları) — kalıplar `"best_time_%d"` gibi biçim dizgileridir."""
    oku: collections.Counter = collections.Counter()
    yaz: set = set()
    yaz_kalip: list[str] = []
    oku_kalip: list[str] = []
    for f in oyun_dizin.rglob("*.gd"):
        s = str(f)
        if any(a in s for a in ATLA):
            continue
        try:
            ham = f.read_text(errors="ignore")
        except OSError:
            continue
        t = yorumsuz(ham)
        # Sabitler YORUMSUZ metinden alınır; yorum içindeki örnek bir `const`
        # gerçek bir anahtar uydurabilirdi.
        sabitler = dict(SABIT.findall(t))
        o_duz, o_kal = _anahtarlar(t, OKU, sabitler)
        y_duz, y_kal = _anahtarlar(t, YAZ, sabitler)
        # SARMALAYICIDAN yazılanlar da yazma sayılır (üçüncü körlük biçimi).
        s_duz, s_kal = _sarmalayici(t, sabitler)
        y_duz += s_duz
        y_kal += s_kal
        for a in o_duz:
            oku[a] += 1
        yaz |= set(y_duz)
        yaz_kalip += y_kal
        oku_kalip += o_kal
        for m in MANY.finditer(t):
            yaz |= set(STR.findall(m.group(1)))
    return oku, yaz, sorted(set(yaz_kalip)), sorted(set(oku_kalip))


def olu_bul(oku: collections.Counter, yaz: set, yaz_kalip: list,
            oku_kalip: list) -> tuple[list, list]:
    """(ölü anahtarlar, eşleştirmede kullanılamayan fazla geniş kalıplar).

    Bir okuma ölü DEĞİLDİR: düz adı yazılmışsa, ya da bir YAZMA KALIBI onu
    eşleştiriyorsa. Okuma kalıbı ise ya aynı kalıpla yazılıyorsa ya da düz
    yazılmış bir anahtar ona uyuyorsa canlıdır.
    """
    # ── TAM EŞLEŞME DESEN EŞLEMEYİ GEREKSİZ KILAR ─────────────────────────
    #
    # `KALIP_EN_AZ_GOVDE` koruması gevşek desenlerin kapıyı körleştirmesini
    # engelliyor — doğru koruma. Ama bir yan etkisi vardı: gövdesi kısa bir
    # kalıp HEM yazılıp HEM okunuyorsa bile "ölçemedim" diye raporlanıyordu.
    #
    # Ölçüldü (2026-11-08): `bibo-bash` madalyayı `"bm_%d_%d"` ile yazıyor ve
    # (aynı gün bağlanan) okuma da AYNI literali kullanıyor. Burada desen
    # eşlemesine hiç gerek yok: iki taraf da aynı dizge, eşleşme TAM. Genişlik
    # riski de yok, çünkü hiçbir şey "eşleşiyor olabilir" diye tahmin
    # edilmiyor — birebir karşılaştırma yapılıyor.
    #
    # Bu, ölçütün çözümün bir biçimini görememesi sınıfının bir örneğiydi:
    # anahtar canlıydı, araç "ölçemedim" diyordu ve uyarı kalıcı gürültüye
    # dönüşüyordu. Kalıcı uyarı, okunmayan uyarıdır.
    yaz_kumesi = set(yaz_kalip)
    oku_kumesi = set(oku_kalip)
    tam_eslesen = yaz_kumesi & oku_kumesi

    desenler = []
    genis = []
    for k in yaz_kalip:
        if k in tam_eslesen:
            continue
        d = _desen(k)
        if d is None:
            genis.append(k)
        else:
            desenler.append(d)
    olu = []
    for a in sorted(oku):
        if a in yaz or any(d.match(a) for d in desenler):
            continue
        olu.append(a)
    for k in oku_kalip:
        if k in tam_eslesen:
            continue          # yazan ve okuyan AYNI literal — tartışma yok
        d = _desen(k)
        if d is None:
            if k not in genis:
                genis.append(k)
            continue
        if k in yaz_kalip or any(d.match(a) for a in yaz):
            continue
        olu.append(k)
    return olu, sorted(set(genis))


def _sinama(ad: str, govde: str) -> tuple[list, list]:
    """Geçici bir `.gd` yazıp aurora-2048'i tarar, sonra dosyayı siler."""
    hedef = KOK / "games" / "aurora-2048" / "scripts" / ad
    hedef.write_text(govde)
    try:
        return olu_bul(*tara(KOK / "games" / "aurora-2048"))
    finally:
        hedef.unlink(missing_ok=True)


def m_ok(*a, **k):
    """`okunmayan_bul` için kısa ad — karşı sınamada okunurluk için."""
    return okunmayan_bul(*a, **k)


def karsi_sinama() -> int:
    """YEDİ SONDA — ÜÇ KÖRLÜK BİÇİMİNİN HER BİRİ VE İKİ KÖRLEŞME FRENİ.

    1-2 ilk sürümden: sahte ölü anahtar yakalanıyor mu, kaldırılınca temiz mi.
    3-4 2026-10-31: araç bu ikisini GÖREMEDİĞİ için canlı anahtarları ölü
        bildiriyordu (`best_time_0`, `okey_masa`).
    6   aynı gün, üçüncü biçim: SARMALAYICI parametresi (`music_on`,`sfx_on`).
    5-7 FREN: düzeltmenin kendisi kapıyı körleştirmesin. 5 fazla geniş kalıbı,
        7 değişken anahtarlı sarmalayıcı çağrısını reddeder. Bir körlüğü
        kapatan her kural, kapıyı körleştirmenin yeni bir yolunu da açar;
        bu yüzden her düzeltmenin yanında bir fren sondası var.

    Düzeltmenin kendisi bir körlüğü kapatıyorsa karşı sınama o körlüğü de
    içermeli; yoksa bir sonraki düzenleme onu sessizce geri getirir.
    """
    AD = "_karsi_sinama.gd"
    olu, _ = _sinama(AD, 'extends Node\nfunc _x():\n'
                         '\tvar v = Save.get_value("sahte_olu_anahtar", 0)\n'
                         '\treturn v\n')
    yakalandi = "sahte_olu_anahtar" in olu

    olu2, _ = olu_bul(*tara(KOK / "games" / "aurora-2048"))
    temiz = "sahte_olu_anahtar" not in olu2

    # 3) BİÇİM DİZGİSİYLE YAZILAN anahtar okunduğunda ÖLÜ SAYILMAMALI
    olu3, _ = _sinama(AD, 'extends Node\nfunc _x():\n'
                          '\tSave.set_value("sahte_kalip_%d" % 3, 1)\n'
                          '\treturn Save.get_value("sahte_kalip_0", 0)\n')
    kalip_gorundu = "sahte_kalip_0" not in olu3

    # 4) DOLAYLI ÇAĞRIYLA (`call("set_value", ...)`) yazılan da ÖLÜ SAYILMAMALI
    olu4, _ = _sinama(AD, 'extends Node\nfunc _x():\n'
                          '\tvar sb = get_node("/root/Save")\n'
                          '\tsb.call("set_value", "sahte_dolayli", 1)\n'
                          '\treturn sb.call("get_value", "sahte_dolayli", 0)\n')
    dolayli_gorundu = "sahte_dolayli" not in olu4

    # 5) FAZLA GENİŞ KALIP eşleştirmede KULLANILMAMALI — yoksa tek bir
    #    `"%s"` yazması bütün ölü anahtarları örter ve kapı körleşir.
    olu5, genis5 = _sinama(AD, 'extends Node\nfunc _x():\n'
                               '\tSave.set_value("%s" % "x", 1)\n'
                               '\treturn Save.get_value("sahte_olu_anahtar", 0)\n')
    genis_reddedildi = "sahte_olu_anahtar" in olu5 and len(genis5) > 0

    # 6) SARMALAYICI PARAMETRESİNDEN yazma görülmeli — ÜSTELİK ÇAĞRIDA
    #    İÇ İÇE PARANTEZ VAR. `Vector2(150.0, 580.0)` kaba bir `split(",")`
    #    ile İKİ argüman sayılır ve anahtar iki sıra kayar; bu sonda hem
    #    sarmalayıcı kuralını hem `_argumanlar`ın derinlik sayımını kilitler.
    olu6, _ = _sinama(AD, 'extends Node\n'
                          'func _ayar(pos: Vector2, caption: String, '
                          'key: String, apply: Callable) -> void:\n'
                          '\tSave.set_value(key, true)\n'
                          '\tapply.call(true)\n'
                          'func _x():\n'
                          '\t_ayar(Vector2(150.0, 580.0), tr("X"), '
                          '"sahte_sarmal", func(on: bool) -> void: pass)\n'
                          '\treturn Save.get_value("sahte_sarmal", false)\n')
    sarmal_gorundu = "sahte_sarmal" not in olu6

    # 7) SARMALAYICI KAPIYI KÖRLEŞTİRMEMELİ: anahtar konumunda DİZGİ değil
    #    DEĞİŞKEN varsa o çağrı hiçbir anahtarı yazmış saymaz. Bu sonda
    #    olmazsa "şu fonksiyon bir şey yazıyor" demek bütün ölü anahtarları
    #    örter ve kapı sessizce kör olur (bkz. `_sarmalayici` gövdesi).
    olu7, _ = _sinama(AD, 'extends Node\n'
                          'func _ayar2(key: String) -> void:\n'
                          '\tSave.set_value(key, true)\n'
                          'func _x():\n'
                          '\tvar k = "baska_anahtar"\n'
                          '\t_ayar2(k)\n'
                          '\treturn Save.get_value("sahte_olu_anahtar", 0)\n')
    sarmal_korlesmedi = "sahte_olu_anahtar" in olu7

    # 8) TERS YÖN DE SINANIR. Sınanmamış nöbetçi, nöbet tuttuğunu yalnız
    #    iddia eder — bu kural bu dosyanın her maddesi için geçerli.
    import collections as _c
    ters_yakaladi = m_ok(_c.Counter(), {"sahte_yalniz_yazilan"}, [], [],
                         'func _x():\n\tSave.set_value("sahte_yalniz_yazilan", 1)\n'
                         ) == ["sahte_yalniz_yazilan"]
    ters_kor_elendi = m_ok(_c.Counter(), {"sahte_kor"}, [], [],
                           'func _x():\n\tSave.set_value("sahte_kor", 1)\n'
                           'func _y():\n\tfor p in [["A", "sahte_kor"]]:\n'
                           '\t\tSave.get_value(p[1], 0)\n') == []
    ters_okunan_elendi = m_ok(_c.Counter({"x": 1}), {"x"}, [], [],
                              'Save.set_value("x", 1)') == []

    print(f"karşı sınama:")
    print(f"  sahte ölü anahtar yakalandı ............ {yakalandi}")
    print(f"  kaldırılınca temiz ..................... {temiz}")
    print(f"  BİÇİM DİZGİSİYLE yazma görüldü ......... {kalip_gorundu}")
    print(f"  DOLAYLI call() ile yazma görüldü ....... {dolayli_gorundu}")
    print(f"  fazla geniş kalıp reddedildi ........... {genis_reddedildi}")
    print(f"  SARMALAYICI parametresinden yazma")
    print(f"    görüldü (iç içe parantezli çağrı) .... {sarmal_gorundu}")
    print(f"  sarmalayıcı KÖRLEŞTİRMEDİ (değişken")
    print(f"    anahtar yazma saymıyor) .............. {sarmal_korlesmedi}")
    print(f"  TERS YÖN: yalnız yazılan anahtar yakalandı . {ters_yakaladi}")
    print(f"  TERS YÖN: kör nokta (değişken anahtarlı")
    print(f"    okuma) elendi ......................... {ters_kor_elendi}")
    print(f"  TERS YÖN: okunan anahtar elendi ........ {ters_okunan_elendi}")
    if (yakalandi and temiz and kalip_gorundu and dolayli_gorundu
            and genis_reddedildi and sarmal_gorundu and sarmal_korlesmedi
            and ters_yakaladi and ters_kor_elendi and ters_okunan_elendi):
        print("karşı sınama GEÇTİ")
        return 0
    print("karşı sınama KALDI — KAPI BOZUK")
    return 1


## ── TERS YÖN: YAZILAN AMA HİÇ OKUNMAYAN ANAHTAR ──────────────────────────
##
## Araç kurulduğunda yalnız "okunan ama yazılmayan" yönü ölçülüyordu. 2026-11-11'de
## ÖTEKİ yönün de bir kusur sınıfı olduğu ölçüldü: `ccg_view.gd` zaferi
## `game_title().to_lower() + "_wins"` ile yazıyordu ("mana arenasi_wins",
## BOŞLUKLU), `hub.gd` ise `manaarenasi_wins` okuyordu. İki anahtar da vardı,
## ikisi de "canlı" görünüyordu — ama AYNI anahtar değillerdi. Beş CCG oyununun
## ustalık satırı bu yüzden hiç doğmadı.
##
## Yazma maliyeti ödenip karşılığı alınmayan anahtar, ölü veridir. Bu yön
## BİLGİ olarak raporlanır, kapıyı kırmızıya boyamaz: kimi anahtar bilerek
## yalnız yazılır (ileride okunacak sayaç, göç verisi). Sayı GÖRÜNÜR olsun ki
## biri "bu niye yazılıyor" diye sorabilsin.
## ⚠ BU YÖNÜN KÖR NOKTASI VAR VE BİLEREK FİLTRELENİR.
## Okuma çağrısında anahtar DİZGİ değil DEĞİŞKENSE tarayıcı onu göremez;
## `game_shell.gd::apply_volumes` tam böyle:
##     for pair in [["Music", "music_vol"], ["SFX", "sfx_vol"]]:
##         SaveBus.get_value(pair[1], 1.0)
## Filtresiz liste 38 kalem veriyordu ve çoğu bu körlüktendi. "Kalıcı uyarı,
## okunmayan uyarıdır" (bu dosyanın kendi kuralı): anahtar, yazma çağrısının
## DIŞINDA bir yerde literal olarak geçiyorsa başka bir şey ona bakıyor
## demektir ve liste dışı bırakılır. Kalan kalemler gerçekten "hiçbir yerde
## adı geçmiyor" olanlardır.
def okunmayan_bul(oku, yaz: set, yaz_kalip: list, oku_kalip: list,
                  govde: str = "") -> list:
    yaz_kumesi = set(yaz_kalip)
    oku_kumesi = set(oku_kalip)
    tam_eslesen = yaz_kumesi & oku_kumesi
    desenler = []
    for k in oku_kalip:
        if k in tam_eslesen:
            continue
        d = _desen(k)
        if d is not None:
            desenler.append(d)
    sonuc = []
    for a in sorted(yaz):
        if a in oku or any(d.match(a) for d in desenler):
            continue
        if govde:
            # ⚠ DOLAYLI ÇAĞRI BİÇİMİ DE YAZMADIR — SAYILMAYINCA BU DENETİM
            # SESSİZCE KAPANIYORDU.
            #
            # Sayaç yalnız `set_value("k"` biçimini tanıyordu. Oysa otomatik
            # yükle (`SaveBus`) düğümüne DOLAYLI erişen oyunlar şöyle yazıyor:
            #     sb.call("set_value", "okey_rows", ...)
            #     _sb.call("set_value", "ses_acik", ...)
            # Bu biçimde `yazma` 0 çıkıyor, `toplam` 1 oluyor ve
            # `toplam > yazma` koşulu anahtarı "kör nokta" sayıp ATLIYORDU.
            # Yani "yazılıp hiç okunmayan" denetimi, dolaylı çağrı kullanan
            # HER OYUNDA kapalıydı — ve bugün bulunan üç kusurdan biri
            # (`okey_rows`: her el diske yazılıyor, hiç okunmuyor, oyuncu
            # "DEVAM ET" deyince çetele dökümü boş geliyor) tam buradan
            # kaçmıştı.
            lit = '"%s"' % a
            toplam = govde.count(lit)
            yazma = (govde.count('set_value(' + lit)
                     + govde.count('set_value(\n\t\t' + lit)
                     + govde.count('set_value", ' + lit)
                     + govde.count('set_value",\n\t\t\t' + lit))
            if toplam > yazma:
                continue          # yazma dışında da adı geçiyor → kör nokta
        sonuc.append(a)
    return sonuc


def main() -> int:
    if "--karsi-sinama" in sys.argv:
        return karsi_sinama()

    toplam: list[tuple[str, str, int]] = []
    genis_toplam: list[tuple[str, str]] = []
    okunmayan_toplam: list[tuple[str, str]] = []
    print(f"{'oyun':<15}{'okunan':>8}{'yazılan':>9}{'ÖLÜ':>6}  anahtarlar")
    for gd in sorted((KOK / "games").iterdir()):
        if not gd.is_dir() or gd.name == "Eski":
            continue
        oku, yaz, yaz_kalip, oku_kalip = tara(gd)
        olu, genis = olu_bul(oku, yaz, yaz_kalip, oku_kalip)
        toplam += [(gd.name, k, oku.get(k, 0)) for k in olu]
        genis_toplam += [(gd.name, k) for k in genis]
        _govde = ""
        for _f in gd.rglob("*.gd"):
            if any(a in str(_f) for a in ATLA):
                continue
            try:
                _govde += yorumsuz(_f.read_text(errors="ignore"))
            except OSError:
                pass
        okunmayan_toplam += [(gd.name, k)
                             for k in okunmayan_bul(oku, yaz, yaz_kalip,
                                                    oku_kalip, _govde)]
        print(f"{gd.name:<15}{len(oku) + len(oku_kalip):>8}"
              f"{len(yaz) + len(yaz_kalip):>9}{len(olu):>6}  {', '.join(olu)}")

    icerik = [x for x in toplam if any(w in x[1] for w in ICERIK_IPUCU)]
    print(f"\nTOPLAM ölü anahtar: {len(toplam)}")
    if icerik:
        print("\n⛔ İÇERİK KAPISI (arkasındaki içerik oyuncuya ULAŞMIYOR):")
        for o, k, n in icerik:
            print(f"   {o:<15}{k:<16}({n} okuma)")
    ayar = [x for x in toplam if x not in icerik]
    if ayar:
        print("\n⚠ KALICI OLMAYAN AYAR / DURUM:")
        for o, k, n in ayar:
            print(f"   {o:<15}{k:<16}({n} okuma)")
    if genis_toplam:
        # BU LİSTE GÖRÜNÜR OLMALI: bu kalıplar eşleştirmede KULLANILMADI,
        # yani arkalarındaki anahtarlar hakkında araç BİR ŞEY BİLMİYOR.
        # Sessizce "canlı" saymak kapıyı körleştirirdi (bkz. künye).
        print(f"\n⚠ FAZLA GENİŞ KALIP ({len(genis_toplam)}) — eşleştirmede "
              "KULLANILMADI, arkasındaki anahtarlar ölçülmedi:")
        for o, k in genis_toplam:
            print(f"   {o:<15}{k}")
    if okunmayan_toplam:
        print(f"\nℹ YAZILIP HİÇ OKUNMAYAN ({len(okunmayan_toplam)}) — yazma "
              "maliyeti ödeniyor, karşılığı alınmıyor (bilgi; kapıyı kırmızıya "
              "boyamaz):")
        for o, k in okunmayan_toplam:
            print(f"   {o:<15}{k}")
    return 1 if toplam else 0


if __name__ == "__main__":
    raise SystemExit(main())

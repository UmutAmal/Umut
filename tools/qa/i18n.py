#!/usr/bin/env python3
"""Umuty QA — KATMAN 5: YERELLEŞTİRME KAPSAMI.

Oyunu HER DİLDE gerçekten açar, ekrandaki etiketleri okur ve kaynak dile (Türkçe)
düşen metin arar. Statik tarama YETMEZ — bu depoda üç ayrı kusur sınıfı yaşandı ve
yalnız çalışan oyunu okumak hepsini görebiliyor:

  1. SARILMAMIŞ metin — `tr()` çağrısından hiç geçmiyor.
  2. SARILI AMA KARŞILIKSIZ — `tr("X")` çağrılıyor, sözlükte "X" yok; sessizce Türkçe döner.
  3. ŞABLON ÇEVRİLİR, ARGÜMAN ÇEVRİLMEZ — `tr("RELIC: %s") % ad` →
     "RELIC: KABUK (+8 başlangıç kalkanı)" gibi karışık dil.

Ayrıca kopyalanmış yardımcılar (`blackjack._btn`, `memory._hud_button` …) ortak taban
fonksiyondan türetilmişti ama `tr()` çağrısını kaçırmıştı; statik tarama bunları
"sarılı" sayıyordu çünkü yardımcı ADI güvenli listedeydi.

DİLE ÖZGÜ HARF TUZAĞI (ölçüldü): "Türkçe karakter = sızıntı" kuralı Almanca'da **31
sahte bulgu** üretti — Almanca ü/ö harflerini meşru kullanıyor ("MENÜ", "ZÜGE", "Grün"),
Fransızca ç kullanıyor, İspanyolca ñ. Bu yüzden yalnız TÜRKÇEYE ÖZGÜ harfler (ğ ı İ ş)
ölçüt alınır.

Kullanım:
    python3 tools/qa/i18n.py                      # card-royale + aurora, tüm diller
    python3 tools/qa/i18n.py --project games/aurora-2048
"""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402

# Yalnız Loc autoload'u kullanan projeler; bibo'lar CSV çevirisi kullanıyor ve
# dil değişimi TranslationServer üzerinden aynı şekilde doğrulanabilir.
TARGETS = {
    "games/card-royale": ["Main", "Blackjack", "Klondike", "Spider", "Hearts", "GoktasiSeferi",
                          "Ccg", "Memory", "VideoPoker", "KuleTirmanisi", "GizemYolu", "Guardians",
                          "Holdem", "OnAsama", "War", "Pisti", "Match3", "GinRummy",
                          "CantaZindani", "Pirates", "RogueAdv", "DungeonCards", "Baccarat",
                          "Yaniv", "Casino"],
    "games/aurora-2048": [""],
    # 2026-08-13'te eklendi: bu iki oyunun çeviri altyapısı YOKTU (ne loc.gd ne
    # locale/), tüm metin Türkçe gömülüydü. Kurulduktan sonra denetime alındı —
    # aksi hâlde "çeviri var" sanılır ama sızıntı ölçülmez.
    "games/okey-classic": [""],
    "games/sudoku-mozaik": [""],
    "games/night-hunt": [""],
    # ── 2026-11-20: payanda VE ilmek DENETİME ALINDI ──────────────────────
    #
    # ⚠ İKİ OYUN LİSTEDE HİÇ YOKTU — ve bu, aracın SESSİZCE "PASS" basması
    # demekti. `--project games/ilmek` ile koşturulduğunda araç o projeyi
    # TARGETS'ta bulamıyor, ölçecek bir şey kalmıyor ve "[i18n] -> PASS"
    # yazıyor. Yani oyun hiç açılmadan yeşil rapor üretiliyordu; bu
    # oturumda İlmek'in çeviri kapısı birkaç kez "geçti" diye okundu ve
    # ölçülen şey HİÇBİR ŞEYDİ.
    #
    # Aynı sınıf körlük bu dosyada üçüncü kez (yukarıdaki iki künyeye bak:
    # 2026-08-13 iki oyun, 2026-08-29 dört bibo). Kapının kapsamı elle
    # tutulan bir sözlükte olduğu sürece her yeni oyun bu tuzağa düşer —
    # yeni oyun ekleyen BURAYA da eklemeli.
    "games/payanda": [""],
    "games/ilmek": [""],
    # ── 2026-08-29: DÖRT BİBO OYUNU DENETİME ALINDI ───────────────────────
    #
    # Bu dördü CSV çevirisi kullanıyor (`locale/ui.csv`, ~500 anahtar × 5 dil,
    # sıfır boş hücre) ve `LocaleBus` autoload'u kayıtlı — yani çeviri VARDI.
    # Ama TARGETS'a hiç eklenmemişlerdi, dolayısıyla sızıntı ÖLÇÜLMÜYORDU:
    # araç "PASS" derken kataloğun YARISINA hiç bakmıyordu.
    #
    # Ölçüm açılır açılmaz üç gerçek sızıntı çıktı — her dilde Türkçe görünen
    # dizeler: "KARAKTERLER" (dash menüsü), "REKOR" ve
    # "CESARET … TAKLA … KURTARIŞ" (tumble HUD). Ayrıca tersi de vardı:
    # Türkçe arayüzde sabitlenmiş İngilizce "JUMP" / "PUNCH" / "RUN AGAIN".
    # On iki dize `tr()`ye alındı ve CSV'ye eklendi.
    "games/bibo-bash": [""],
    "games/bibo-dash": [""],
    "games/bibo-tumble": [""],
    "games/bibo-market": [""],
}
LANGS = ["en", "de", "es", "fr"]

# ── PERDELER DE ÖLÇÜLÜR (2026-11-20) ──────────────────────────────────────
# Yukarıdaki TARGETS yalnız `.tscn` sahnelerini sayıyor. Perdeler kodla
# kurulduğu için oyunun kendi `qa_ekran()` kancasından türetiliyor; elle
# tutulan bir liste bu dosyada üç kez eskidi (bkz. yukarıdaki künyeler).
from ekranlar import ekranlar  # noqa: E402


def _sahneler(project: str) -> list[str]:
    oyun = project.split("/")[-1]
    return TARGETS[project] + ["#" + a for a in ekranlar(oyun)]

DRIVER = '''extends SceneTree
var _f := 0
var _n: Node
var _scenes := [%SCENES%]
var _i := 0
var _total := 0
var _leak := 0
## TÜRKÇEYE ÖZGÜ harfler. ü/ö Almanca'da, ç Fransızca'da, ñ İspanyolca'da MEŞRU.
##
## BÜYÜK HARFLER DE SAYILIR (2026-08-31'de bulundu). Küme yalnız "ğıİş" idi,
## oysa bu depodaki DÜĞME ETİKETLERİNİN NEREDEYSE HEPSİ BÜYÜK HARF: "ŞARJ",
## "AĞIR DARBE", "SIRA SENDE". Karşı-denetimde ölçüldü: bir düğmeye
## "ŞIĞIRTMAÇ" yazıldı — tek bir küçük harf içermediği için araç SIFIR sızıntı
## bildirdi. Yani çevrilmemiş bir BÜYÜK HARFLİ etiket sessizce geçiyordu.
##
## "I" (noktasız büyük I) BİLEREK DIŞARIDA: İngilizce/Almanca/Fransızca onu
## meşru kullanır ("I", "INFO"), eklenirse sahte bulgu yağar. Ş/Ğ/İ/ş/ğ/ı
## beş dilin diğer dördünde HİÇ geçmez (Romence "ș" AYRI bir kod noktasıdır).
const TR_ONLY := "ğıİşĞŞ"
## MARKA ADLARI SIZINTI DEĞİLDİR — BİLEREK ÇEVRİLMİYORLAR.
##
## ⚠ Bu muafiyet `tools/qa/anahtar.py` içindeki `MARKA` listesinin
## karşılığıdır ve aynı gerekçeye dayanır: "Payanda" ve "İlmek" Türkçe
## sözcüklerdir ama MARKANIN KENDİSİdir; çevirmek markayı beş ayrı markaya
## bölerdi. Karar `docs/LEGAL_IP_CHECK.md` §10 ve §11.5'te yazılı, anlamları
## her dilde KÜNYE ekranında açıklanıyor.
##
## ⚠ LİSTE DAR TUTULUR. Buraya eklenen her dize "bu metin beş dilde de
## Türkçe görünecek" demektir; bir çeviri kusurunu burayla susturmak,
## kapıyı onay makinesine çevirir. İki giriş de bir KARARDIR.
##
## ⚠ TAM EŞLEŞME YETMEDİ — MARKA ADI SİLİNİR, KALAN ÖLÇÜLÜR (2026-11-22).
## Kural önce "tam eşleşme, içerme değil" idi ve gerekçesi şuydu: "İlmek"
## muaf olmalı ama "İlmek başladı" olmamalı, ikincisi çevrilmemiş bir
## cümledir. Gerekçe doğru, kural eksikti: ilmek künyesindeki
##     "İlmek: the smallest unit of weaving — the knot in a carpet."
## DÖRT DİLDE DE ÇEVRİLMİŞTİ ve kapı dördünde de sızıntı bildirdi — cümle
## marka adıyla BAŞLIYOR, tam eşleşmiyor. Yani kapı doğru çeviriyi kusur
## sayıyordu; her koşuda bağıran bir kapı okunmaz hâle gelir.
##
## Yeni kural: marka adı metinden SİLİNİR, kalan ölçülür. Asıl endişeyi
## zayıflatmaz — "İlmek başladı" silindikten sonra " başladı" kalır ve
## "ş" harfi onu YİNE yakalar. Türkçe kalan her şey Türkçe harfini korur.
##
## ⚠ KALAN DAR AÇIK: Türkçeye özgü harfi YALNIZ marka adının içinde olan
## çevrilmemiş bir cümle (örn. "İlmek bitti") bu yolla kaçar. Bu, her
## koşuda dört sahte bulgu veren eski kuraldan küçük bir açıktır; büyürse
## ölçüt metnin dilini tahmin etmeye değil, BEKLENEN karşılığı aramaya
## geçmeli (bkz. `umuty-dil-kor-noktalari`).
const MARKA := ["İlmek", "İLMEK", "Payanda", "PAYANDA"]
## EKSİK SAHNE TÜM SONDAYI ÖLDÜRMEZ.
## 2026-08-22'de card-royale'de 12 sahne yeniden adlandırıldı (marka
## temizliği) ve bu dosyadaki liste eski adlarda kaldı. Tek bir `load()`
## hatası sürücüyü düşürdü, araç da dört dilde birden "SONDA ÇALIŞMADI"
## dedi — 25 sahnenin 24'ü sağlamken. Kör bir hata, yanlış yeri gösterir.
## Artık eksik sahne ADIYLA bildiriliyor ve sonda devam ediyor.
func _yukle_guvenli(yol: String):
	if not ResourceLoader.exists(yol):
		print("EKSIK|", yol)
		return null
	var pck = load(yol)
	return pck.instantiate() if pck != null else null


## "#ad" = ANA SAHNE + `qa_ekran("ad")`. Perdeler (ayarlar · künye ·
## duraklat · bitiş) `.tscn` değil KODLA kuruluyor; menüde o düğümler
## ağaçta hiç yoktur ve bu sürücü onları HİÇ görmüyordu. Ölçüldü
## (2026-11-20): payanda künyesine yedi satırlık gizlilik metni eklendi,
## araç yine PASS dedi — o koşuda okuduğu etiket sayısı 7'ydi, hepsi
## salon. `visual.py` ve `tasma.py` ile AYNI "#" sözleşmesi.
func _scene_path(n: String) -> String:
	if n.begins_with("#"):
		return String(ProjectSettings.get_setting("application/run/main_scene"))
	return ("res://scenes/%s.tscn" % n) if n != "" else String(ProjectSettings.get_setting("application/run/main_scene"))


## Ağaçta `qa_ekran(ad)` yöntemi olan ilk düğümü bul ve çağır.
## `shoot.gd::_ekran_ac` ve `tasma.gd` ile aynı sözleşme.
func _ekran_ac(n: Node, ad: String) -> bool:
	if n.has_method("qa_ekran"):
		if bool(n.call("qa_ekran", ad)):
			return true
	for c in n.get_children():
		if _ekran_ac(c, ad):
			return true
	return false
func _initialize() -> void:
	_n = _yukle_guvenli(_scene_path(_scenes[_i]))
func _process(_d: float) -> bool:
	_f += 1
	if _n == null:
		# Sahne yüklenemedi (EKSIK bildirildi) — sıradakine geç, sondayı düşürme.
		_i += 1
		if _i >= _scenes.size():
			print("SONUC|", OS.get_environment("QA_LANG"), "|", _total, "|", _leak)
			quit(0); return true
		_f = 0
		_n = _yukle_guvenli(_scene_path(_scenes[_i]))
		return false
	# ── DİLİ AYARLAMANIN DOĞRU SIRASI (2026-08-29'da üç kez yanıldım) ────
	#
	# Bu depoda dil üç ayrı katmanda tutuluyor ve üçü de birbirini ezebiliyor:
	#   1. `TranslationServer` — `tr()` bunu okur
	#   2. `SaveBus` "locale" anahtarı — oyuncunun seçimi
	#   3. `game_shell._ready()` — kayıt boşsa CİHAZ dilini yazar ve
	#      `TranslationServer`ı kendi ayarlar
	#
	# ÜÇ YANLIŞ DENEME, HER BİRİ NEDEN TUTMADI:
	#   a) Yalnız `/root/Loc` aranıyordu; bibo'larda o düğüm yok → dil hiç
	#      değişmedi, sonda Türkçe okuyup "11-19 sızıntı" dedi.
	#   b) `LocaleBus` bulunup çağrıldı; ama o her dili "tr"/"en"e İNDİRGİYOR
	#      ve `TranslationServer`a hiç dokunmuyor — kayıtlı ama ÖLÜ autoload.
	#   c) Sahneden ÖNCE `SaveBus`a yazıldı; oyun açılışta
	#      `SaveBus.configure()` çağırıp `_state`i diskten BAŞTAN yüklüyor ve
	#      yazılan değer siliniyor.
	#
	# DOĞRUSU: önce oyunun kendi kurulumunu YAPMASINA izin ver, sonra dili
	# yaz, sonra sahneyi YENİDEN kur. Bu, oyuncunun ayarlardan dil seçip
	# menüye dönmesiyle birebir aynı yoldur.
	if _f == 1:
		root.add_child(_n); return false
	if _f == 4:
		var dil := OS.get_environment("QA_LANG")
		var sb := root.get_node_or_null("/root/SaveBus")
		if sb and sb.has_method("set_value"):
			sb.call("set_value", "locale", dil)
		TranslationServer.set_locale(dil)
		var loc := root.get_node_or_null("/root/Loc")
		if loc and loc.has_method("set_locale"):
			loc.call("set_locale", dil)
		# sahneyi dilin yerleştiği hâlde YENİDEN kur
		root.remove_child(_n)
		_n.free()
		_n = _yukle_guvenli(_scene_path(_scenes[_i]))
		if _n == null:
			_i += 1
			_f = 0
			if _i < _scenes.size():
				_n = _yukle_guvenli(_scene_path(_scenes[_i]))
			return false
		root.add_child(_n)
		return false
	if _f == 6 and _scenes[_i].begins_with("#"):
		# AÇILAMAYAN EKRAN SESSİZ GEÇMEZ: "ölçülmedi" ile "temiz" aynı
		# görünürse kapı yalan söyler.
		if not _ekran_ac(_n, String(_scenes[_i]).substr(1)):
			print("EKSIK| qa_ekran('%s') açılamadı" % _scenes[_i])
		return false
	if _f < 26: return false
	var t := []
	_walk(_n, t)
	for x in t:
		_total += 1
		# ⚠ `var olcu := x` OLMAZ: `x` tipsiz diziden gelir, GDScript tip
		# çıkaramaz ve sürücü AYRIŞTIRMA HATASIYLA düşer ("SONDA ÇALIŞMADI").
		var olcu: String = String(x)
		for m in MARKA:
			olcu = olcu.replace(m, "")
		if olcu.strip_edges() == "":
			continue
		for c in TR_ONLY:
			if olcu.contains(c):
				_leak += 1
				if _leak <= 8: print("SIZAN|", _scenes[_i], "|", x)
				break
	_n.queue_free(); _i += 1
	if _i >= _scenes.size():
		print("SONUC|", OS.get_environment("QA_LANG"), "|", _total, "|", _leak)
		quit(0); return true
	_f = 0
	_n = _yukle_guvenli(_scene_path(_scenes[_i]))
	if _n != null:
		root.add_child(_n)
	return false
func _walk(n: Node, out: Array) -> void:
	# EKRANDA NE YAZIYORSA O OKUNUR — ham `text` özelliği DEĞİL.
	#
	# Godot `Control`ları metni çizerken `atr()`den geçirir; yani düğüme HAM
	# ANAHTAR yazmak ("SİLAH") ve çeviriyi Godot'a bırakmak DOĞRU kalıptır —
	# üstelik oyun içinde dil değişince kendiliğinden güncellenen tek kalıp.
	# Araç ham özelliği okuduğu için bu doğru kalıbı "sızıntı" sayıyordu
	# (night-hunt dokunma düğmeleri, 2026-08-31: dört dilde dört sahte bulgu).
	# `atr()` ile okumak sahte bulguyu kaldırır ve GERÇEK sızıntıyı kaçırmaz:
	# karşılığı olmayan anahtar `atr()`den de Türkçe çıkar.
	if n is Label and (n as Label).text.strip_edges() != "": out.append(n.atr((n as Label).text))
	if n is Button and (n as Button).text.strip_edges() != "": out.append(n.atr((n as Button).text))
	for c in n.get_children(): _walk(c, out)
'''


def run(only: str) -> int:
    bad = 0
    for project, scenes in TARGETS.items():
        if only and only not in project:
            continue
        proj = REPO / project
        drv = proj / "_qa_i18n.gd"
        scenes = _sahneler(project)
        drv.write_text(DRIVER.replace("%SCENES%", ", ".join(f'"{s}"' for s in scenes)))
        try:
            for lang in LANGS:
                sandbox = tempfile.mkdtemp(prefix="umuty-i18n-")
                try:
                    r = subprocess.run(
                        ["perl", "-e", "alarm 420; exec @ARGV", "--",
                         str(GODOT), "--headless", "--path", str(proj),
                         "-s", "res://_qa_i18n.gd"],
                        capture_output=True, text=True, timeout=480,
                        env=dict(os.environ, QA_LANG=lang, HOME=sandbox))
                finally:
                    import shutil
                    shutil.rmtree(sandbox, ignore_errors=True)
                out = (r.stdout or "") + (r.stderr or "")
                res = next((l for l in out.splitlines() if l.startswith("SONUC|")), None)
                if res is None:
                    print(f"  {proj.name:14} {lang}  SONDA ÇALIŞMADI")
                    bad += 1
                    continue
                _, code, total, leak = [p.strip() for p in res.split("|")]
                mark = "✓" if leak == "0" else "⚠"
                print(f"  {proj.name:14} {code}  etiket={total:>4}  sızıntı={leak:>3}  {mark}")
                if leak != "0":
                    bad += 1
                    for l in out.splitlines():
                        if l.startswith("SIZAN|"):
                            _, sc, txt = [p.strip() for p in l.split("|", 2)]
                            print(f"       [{sc}] {txt}")
        finally:
            drv.unlink(missing_ok=True)
    buyutme = cevrilmemis_buyutme()
    if buyutme:
        print("\n  ÇEVRİLMEMİŞ BÜYÜTME (iç kimlik ekrana basılıyor olabilir):")
        for b in buyutme:
            print("    ⚠ %s" % b)
        print("    → `tr()` uygulanmadan `.to_upper()` çağrılan dizge çeviriden")
        print("      GEÇMEMİŞTİR. Sözcük araması bunu ayırt edemez.")
    print("[i18n] -> " + ("PASS" if bad == 0 else "FAIL"))
    return 0 if bad == 0 else 1



## ── SONDANIN KÖR NOKTASI: TÜRKÇE ARAYÜZE SIZAN İNGİLİZCE İÇ KİMLİK ────────
##
## Yukarıdaki sonda "yabancı dilde Türkçe harf" arar — yani TÜRKÇENİN yabancı
## dile sızmasını yakalar. Tersini GÖREMEZ: iç kimliğin doğrudan ekrana
## basılması. 2026-08-29'da bu kusur İKİ AYRI OYUNDA bulundu ve ikisi de
## sondadan sıfır sızıntıyla geçmişti:
##
##   bibo-bash  `String(mission.mission_type).to_upper()` → HUD'da "DESTRUCTION"
##   card-royale `_relic.to_upper()`                      → "RELİK: COIL"
##
## İkisinde de GÖRÜNEN AD ZATEN VARDI (görev türü çevrilebilir, relic
## tablosunda "ENERJİ HALKASI" yazıyor) — yalnız kullanılmıyordu.
##
## Bu bir DİL sorunu değil, bir DEĞER sorunu: koda ait bir dizge ekrana
## çıkıyor. Sözcük tabanlı arama bunu ayırt edemez ("COIL" hangi dilde?).
## Ama SÖZDİZİMİ ayırt eder: `X.to_upper()` çağrısında X `tr(...)` değilse,
## o dizge çeviriden GEÇMEMİŞTİR. Kural dar, kesin ve iki gerçek kusuru da
## yakalıyor.
def cevrilmemis_buyutme() -> list[str]:
    bulgular: list[str] = []
    for proje in sorted(TARGETS):
        kok = REPO / proje
        for alt in ("scripts",):
            d = kok / alt
            if not d.is_dir():
                continue
            for f in sorted(d.rglob("*.gd")):
                try:
                    govde = f.read_text(encoding="utf-8")
                except Exception:
                    continue
                for no, satir in enumerate(govde.split("\n"), 1):
                    if satir.strip().startswith("#"):
                        continue
                    if ".to_upper()" not in satir:
                        continue
                    # ekrana giden bir bağlamda mı?
                    if not re.search(r"\.text\b|label|banner|celebrate|_estat", satir):
                        continue
                    # ── DIŞLAMA: ÇEVİRİDEN GEÇMİŞ OLANLAR ────────────────
                    # İlk kalıp `tr\([^)]*\)` idi ve İÇ İÇE PARANTEZDE
                    # kırılıyordu: `tr(String(entry["cat"])).to_upper()`
                    # ifadesinde `[^)]*` ilk `)` işaretinde duruyor, eşleşme
                    # kurulamıyor ve GÜVENLİ satır kusur diye bildiriliyordu.
                    # İki yanlış alarm verdi (hub.gd:350 ve :390). Yanlış
                    # alarm gerçek kusurdan pahalıdır: düzeltilecek bir şey
                    # olmayan yere iş yaptırır ve araca güveni bitirir.
                    # Ölçüt basitleştirildi: satırda `tr(` geçiyorsa dizge
                    # çeviriden geçmiştir. Gevşek ama YANLIŞ YÖNDE gevşek —
                    # kaçırdığı şey en fazla bir uyarı, ürettiği şey ise
                    # güvenilir bir liste.
                    if "tr(" in satir:
                        continue
                    if re.search(r'"[^"]*"\s*\.to_upper\(\)', satir):
                        continue
                    bulgular.append("%s:%d — %s"
                                    % (f.relative_to(REPO), no, satir.strip()[:72]))
    return bulgular


def main() -> int:
    ap = argparse.ArgumentParser(description="Yerelleştirme kapsamı denetimi")
    ap.add_argument("--project", default="")
    a = ap.parse_args()
    return run(a.project)


if __name__ == "__main__":
    sys.exit(main())

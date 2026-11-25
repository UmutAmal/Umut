#!/usr/bin/env python3
"""HİS ÖLÇERİ — oyun insana ne hissettiriyor, ölçülebilir kısmıyla.

    python3 tools/qa/his.py                # tüm oyunlar
    python3 tools/qa/his.py bibo-market    # tek oyun

NEDEN VAR
─────────
Bu depoda her şeyin ölçüsü vardı: test, görsel regresyon, ekran oranı, çizim
çağrısı, figür–zemin kontrastı, içerik sayısı. HİÇBİRİ oyunun İNSANA NE
HİSSETTİRDİĞİNİ ölçmüyordu.

İnsan araştırmasının kendi tespiti şuydu:
  "Girdi gecikmesi zinciri sağlam — sorun gecikme değil TEPKİ GENLİĞİ;
   bunu ölçen bir test yok."

Bu araç o testtir.

NE ÖLÇÜYOR
──────────
1) TEPKİ GENLİĞİ (juice): bir olay olduğunda kaç ayrı KANAL tepki veriyor?
   Kanallar: ses · parçacık/görsel efekt · ölçek/hareket · kamera · ekran
   sarsıntısı · haptik (titreşim) · zaman (time_scale) · yazı/bildirim · ışık.
   Araştırma eşiği: **olay başına en az 3 kanal**. Tek kanal "oldu bitti"
   hissi verir; üç kanal "bir şey oldu" hissi verir.

2) HİYERARŞİ: büyük olay küçük olaydan DAHA ÇOK kanal almalı. Ters dönmüşse
   (ıskalamak isabetten gürültülüyse) oyuncu yanlış şeyi öğrenir.

3) ZAMAN KANALI KULLANILIYOR MU: `Engine.time_scale` ve gerçek-zamanlı bekleme.
   Komedi duraklaması (500–800 ms) ve hit-stop bu kanalda yaşar; sekiz oyunun
   çoğunda bu kanal hiç bağlı değil.

4) HAPTİK: `Input.vibrate_handheld` çağrısı var mı, ayara bağlı mı.

NASIL ÖLÇÜYOR — VE SINIRI
─────────────────────────
STATİK analiz: olay işleyicisi fonksiyonun gövdesinde hangi kanalların
çağrıldığına bakar. Bu KUSURSUZ DEĞİLDİR — bir kanal yardımcı fonksiyonun
içinden çağrılıyorsa göremeyebilir. Bu yüzden:

⚠ İKİNCİ VE DAHA SİNSİ SINIR: BAĞLANMIŞ KANAL ≠ ULAŞAN KANAL (2026-11-20).
Araç "bu gövdede bir yazı ataması var" der; o atamanın AYNI KAREDE başka
bir satır tarafından EZİLİP EZİLMEDİĞİNİ göremez. İlmek'te tam olarak bu
oldu: `_temizlik_oldu` ödül cümlesini (`_ipucu.text = "%d sıra dokundu"`)
yazıyordu, dokuz satır sonra `_birak` içindeki `_ipucu_tazele()` onu
koşulsuz üzerine yazıyordu. Araç "hat gitti → 5 kanal [... · yazı · ...]"
ve "TEMİZ" raporladı; oyuncuya ULAŞAN kanal sayısı 4'tü ve beş dile
çevrilmiş bir dize HİÇ ekrana çıkmıyordu.

Bu sınıf kusur yalnız ÇALIŞMA ANINDA ya da gözle görülür. Araç bu yüzden
"kanal BAĞLI" der, "kanal GÖRÜNDÜ" demez — ve bu ayrım raporda da böyle
okunmalı. Bir olayın yazı/ışık kanalı kritikse, onu ayrıca bir testle
(etiketin METNİNİ okuyan) ya da referans karesiyle doğrulayın.

  · bulunan kanallar İSİMLERİYLE basılır, sayı tek başına bırakılmaz;
  · şüpheli durumda "?" basılır, sıfır sayılmaz.
Çalışma-anı ölçümü (ilk ödüle kadar süre, ödül aralığı) ayrı bir sonda ister;
bu araç ONU ÖLÇMEZ ve öyle olduğunu söyler.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

# Kanal → o kanalın koddaki imzası
KANALLAR = {
    # ⚠ AYNI SINIF KÖRLÜK DÖRDÜNCÜ KEZ (2026-11-12) — `_ses.cal()`.
    # Aşağıdaki haptik künyesi dersi üç kez yazıyor: bir geçit oluşturulduğunda
    # ÖLÇÜTÜN de o geçidi tanıması gerekir. Dokuzuncu oyun (sudoku) ses
    # geçidini Türkçe adlandırdı (`SudokuSes.cal`) ve araç onu göremedi —
    # yani "ses kanalı yok" diyecekti, oysa her olayda ses var. Çözüm aracı
    # düzeltmek; oyunun kodunu ölçüte uydurmak için İngilizce isim koymak
    # değil (o, ölçümü değiştirmeden ölçüleni değiştirmek olurdu).
    "ses":      [r"\b_play\s*\(", r"AudioStreamPlayer", r"\bplay\s*\(\s*\"",
                 r"_vox_play", r"_audio\.play", r"\baudio\.play",
                 # ⚠ AYNI SINIF KÖRLÜK ALTINCI KEZ (2026-11-19) — ve bu kez
                 # desen TEK TEK EKLENMEK YERİNE GENELLEŞTİRİLDİ.
                 # Üç satır yukarıda `_ses.cal` / `_ses.rakam` / `_ses.muzik`
                 # ayrı ayrı yazılmış; on birinci oyun (ilmek) ses geçidini
                 # olayın adıyla çağırıyor (`_ses.tikali()`, `_ses.akort()`,
                 # `_ses.temizlendi()`) ve araç üçünü de göremezdi — yani
                 # "eksik ipliğin notası susuyor" diye kurulmuş BÜTÜN ses
                 # tasarımı "ses kanalı yok" sayılacaktı.
                 # Her yeni oyun için bir desen eklemek, aynı dersi altıncı
                 # kez yazmak demek. `_ses.<herhangi>(` deseni bu döngüyü
                 # kapatıyor; dar olanlar geriye dönük okunabilirlik için
                 # bırakıldı.
                 r"_ses\.cal\s*\(", r"_ses\.rakam\s*\(", r"_ses\.muzik\s*\(",
                 r"_ses\.\w+\s*\("],
    # `\w*Burst` 2026-11-11'de EKLENDİ. okey'in el sonu kutlaması
    # `WinBurst.new()` + `burst.start(...)` ile çiziliyor; desenlerin hiçbiri
    # onu görmüyordu ve "el sonu 1 kanal" raporlanıyordu — oysa ses, konfeti
    # ve metin üçü de vardı. Aynı sınıf körlük bu dosyada dört kez yaşandı
    # (haptik sarmalayıcısı üç kez, şimdi efekt sınıfı).
    "efekt":    [r"Vfx\.", r"FxLibrary", r"\bburst\s*\(", r"GPUParticles",
                 r"CPUParticles", r"Spark", r"Particle", r"Efekt",
                 r"\w*Burst\b"],
    "ölçek":    [r"scale\s*=", r'tween_property\([^,]+,\s*"scale"',
                 r"\.fly\s*\(", r"create_tween\s*\("],
    "kamera":   [r"_cam\w*\.", r"\bfov\b", r"camera", r"_kamera"],
    "sarsıntı": [r"shake", r"sars", r"_sarsi", r"add_trauma"],
    # `\.haptic\(` SONRADAN EKLENDİ (2026-08-20). Depo haptiği kendi
    # sarmalayıcısından çağırıyor (`GameShell.haptic()` → `Input.vibrate_handheld`)
    # ve araç yalnız ham çağrıyı arıyordu; sarmalayıcıyla yazılmış her haptik
    # GÖRÜNMÜYORDU. Aracın `addons/` ve `time_scale` boşluklarıyla aynı sınıf
    # hata: dolaylı çağrıyı görememek.
    # ⚠ AYNI KUSUR ÜÇÜNCÜ KEZ (2026-11-08) — `Hareket.dokun()`.
    # Yukarıdaki künye 2026-08-20'de `\.haptic\(`in NEDEN eklendiğini
    # anlatıyor: depo haptiği kendi sarmalayıcısından çağırıyordu ve araç
    # yalnız ham çağrıyı arıyordu. Sonra ayar/platform geçidi `Hareket.dokun()`
    # olarak TEK yere taşındı — doğru mimari karar — ve araç bu kez ONU
    # göremedi. Okey'in taş atması "2 kanal ZAYIF" diye raporlandı; oysa üç
    # kanal da vardı (ses · uçuş animasyonu · titreşim). Depoda 20 çağrı yeri
    # bu sarmalayıcıyı kullanıyor, yani ölçüm sistematik olarak eksik sayıyordu.
    # Ders: bir geçit oluşturulduğunda ÖLÇÜTÜN de o geçidi tanıması gerekir;
    # yoksa iyileştirme, ölçümde gerileme gibi görünür.
    "haptik":   [r"vibrate_handheld", r"titre", r"\.haptic\s*\(",
                 r"Hareket\.dokun\s*\(", r"\bdokun\s*\(\s*\""],
    "zaman":    [r"Engine\.time_scale", r"time_scale\s*=",
                 r"hit_stop\s*\(", r"\byavas\s*\(", r"_zaman\."],
    "yazı":     [r"flash_merge", r"call_group\(\s*\"hud\"", r"\.text\s*="],
    # ⚠ AYNI SINIF KÖRLÜK BEŞİNCİ KEZ (2026-11-12) — `parlat()`.
    # Bu dosya dersi dört kez yazıyor (haptik sarmalayıcısı üç kez, efekt
    # sınıfı bir kez): depo Türkçe yazıyor ve araç yalnız İngilizce
    # karşılıkları arıyor. `pulse(` tanınıyor ama onuncu oyunun kanca
    # parlaması `parlat()` ile çağrılıyordu ve "görsel kanal yok"
    # sayılıyordu — oysa ekranda apaçık bir parlama var.
    # Araç düzeltildi; oyunun koduna İngilizce ad koymak ölçümü değil
    # ÖLÇÜLENİ değiştirmek olurdu.
    "ışık":     [r"_glow", r"pulse\s*\(", r"\bparla\w*\s*\(", r"_parla",
                 r"emission", r"light_energy",
                 r"\benergy\s*=", r"_muzzle", r"_lantern", r"Light2D", r"Light3D",
                 r"modulate\s*=", r"\bflash", r"parlama"],
}

# Oyun → ölçülecek olaylar: (görünen ad, fonksiyon adı, önem 1-3)
# Önem: 3 = oyunun imza anı, 1 = sık tekrarlanan küçük olay.
OLAYLAR = {
    "bibo-market": [("birleşme", "_merge", 3), ("seçim", "_select", 1),
                    ("servis", "try_serve", 3), ("satış", "sell_selected", 2),
                    ("jeneratör", "_tap_jen", 2)],
    # ── TABLO GENİŞLETİLDİ (2026-11-11) ───────────────────────────────────
    # Dört oyun yalnız 1-2 olayla ölçülüyordu (okey 1, tumble/bash/aurora 2);
    # card-royale 9 ile ölçülürken okey'in tek olayı vardı. Ölçülmeyen olay
    # hakkında araç "iyi" de demez "kötü" de — hiçbir şey demez. İmza anları
    # eklendi.
    "bibo-tumble": [("düşüş", "_on_fail", 3), ("bitiş", "_on_finish", 3),
                    ("cesaret", "_on_bravado", 3),
                    ("temiz iniş", "_reward_clean_landing", 2)],
    # Güçlerin ORTAK KAPISI `_apply_powerup`; `_grant_shield` yalnız dördünden
    # biri ve tek başına ölçülünce yanlış tablo veriyordu.
    "bibo-dash":   [("çarpma", "take_hit", 3), ("çörek", "_cerez_topla", 1),
                    ("güç", "_apply_powerup", 3)],
    # `emit_impact` bu oyunun HİS ÇEKİRDEĞİ: tek bir impulse sayısından
    # kamera · FOV · ses · parçacık · haptik · hitstop besleniyor. Tablonun
    # dışında kalması, ölçülen iki olayın (hasar/ölüm) o çekirdeği dolaylı
    # kullandığı gerçeğini gizliyordu.
    "bibo-bash":   [("hasar", "take_hit", 3), ("ölüm", "_die", 3),
                    ("darbe", "emit_impact", 3)],
    # ── card-royale EKLENDİ (2026-08-20) ──────────────────────────────────
    # Sekiz oyundan YEDİSİ bu tabloda vardı; card-royale hiç yoktu ve
    # `his.py` onun hakkında **hiçbir şey** söylemiyordu. En çok teste sahip
    # oyun (55 test), hissi hiç ölçülmeyen oyundu.
    #
    # Teknik engel yoktu: geri bildirim `systems/juice.gd` sarmalayıcısından
    # geçiyor ve mevcut desenler onu zaten yakalıyor. Sadece kaydedilmemişti.
    #
    # İmza fiili `do_move` (kart yerleşti) — 48 oyunun tamamı bu tabandan
    # besleniyor, yani oyuncunun binlerce kez yaptığı hareket.
    "card-royale": [
        ("kart yerleşti", "solitaire_view.gd:do_move", 3),
        ("hamle sonrası", "solitaire_view.gd:_after_move", 2),
        ("kaldırma", "solitaire_view.gd:_begin_drag", 1),
        ("geçersiz bırakma", "solitaire_view.gd:_drop", 2),
        ("kart çevirme", "solitaire_view.gd:_flip_reveal", 1),
        ("geri al", "solitaire_view.gd:undo", 1),
        ("kazanma", "solitaire_view.gd:_win", 3),
        ("kutlama", "card_game_base.gd:celebrate", 3),
        ("bildirim", "card_game_base.gd:banner", 1),
    ],
    "night-hunt":  [("atış", "_on_fired", 3), ("isabet", "ragdoll.gd:hit", 3),
                    ("patlama", "_on_explosion", 3), ("düşman ölümü", "_on_enemy_died", 3),
                    ("çarpma izi", "_impact", 1)],
    # `game.gd:discard` SAF KURAL KODU — orada geri bildirim olmaz ve olmamalı.
    # Ölçülecek yer oyuncunun eylemini işleyen yerdir.
    "okey-classic": [("taş atma", "main.gd:_on_tile", 2),
                     ("yerden alma", "main.gd:_on_take_discard", 2),
                     ("eylem", "main.gd:_on_action", 2),
                     ("el sonu", "main.gd:_on_hand_end", 3)],
    # ── sudoku-mozaik EKLENDİ (2026-11-12) ────────────────────────────────
    # Dokuzuncu oyun. İmza fiili `_rakam_kondu`: oyuncunun bir oturumda
    # yüzlerce kez yaptığı hareket ve oyunun tek dokunma geri bildirimi.
    # "grup tamamlandı" ayrı ölçülüyor çünkü oyunun TEK kutlama anı değil
    # bitiş: oyuncu bir satırı kapattığında da ödül almalı, yoksa kırk
    # dakikalık bir tahta boyunca hiçbir şey olmuyor.
    "sudoku-mozaik": [("rakam kondu", "_rakam_kondu", 3),
                      ("yanlış rakam", "_yanlis_rakam", 3),
                      ("grup tamamlandı", "_grup_tamam", 3),
                      ("bulmaca bitti", "_bulmaca_bitti", 3),
                      ("ipucu", "_on_ipucu", 2),
                      ("kalem", "_kalem_isareti", 1),
                      ("geri al", "_on_geri", 1)],
    # ── payanda EKLENDİ (2026-11-12) ──────────────────────────────────────
    # Onuncu oyun. İmza fiili `_temas`: oyuncunun bir oturumda onlarca kez
    # yaşadığı an ve oyunun TEK bilgi kaynağı. Bu oyunda geri bildirim
    # süs değil ÖLÇÜ: ses hizalamayı PERDEYLE söylüyor (üç ayrı temas
    # ailesi, baskın tepeleri 122/193/377 Hz — `payanda_ses.py` ölçüyor),
    # titreşim sertliği söylüyor, ekrandaki çubuk genişliği söylüyor.
    # Oyuncu ekrana bakmadan, yalnız kulağıyla hizalamasını anlayabilmeli.
    #
    # `_birak` ayrı ölçülüyor çünkü GİRDİNİN karşılığı odur: dokunuşla
    # tepkinin başlaması arasında 0 ms olmalı (GDD §7 "bırak → temas
    # < 80 ms"), düşüş animasyonu ondan sonra gelir.
    "payanda": [("temas", "_temas", 3),
                ("bırakma", "_birak", 2),
                ("denge sağlandı", "_temas", 2)],
    # ── ilmek EKLENDİ (2026-11-19) ────────────────────────────────────────
    # On birinci oyun. ⚠ İMZA OLAYI "temizlik" DEĞİL, "TIKALI HAT".
    # Türün bütün klonlarında ödül anı hattın gitmesidir; bu oyunda
    # oyuncunun ÖĞRENMESİ gereken şey hattın NEDEN GİTMEDİĞİ. GDD §7 bunu
    # "oyunun tek büyük UX riski" diye yazıyor: anlaşılmazsa oyun bozuk
    # sanılır ve sebep mekanik zannedilir. Bu yüzden `_tikali_bildir`
    # önem 3 ile ölçülüyor — ödül anıyla aynı ağırlıkta.
    #
    # `_gecersiz_bildir` önem 2 ve TİTREŞİMİ KASITLA YOK (GDD §7). Araç
    # hiyerarşi denetiminde bunu "küçük olay daha az kanal" diye görmeli;
    # görmezse ölçüt tasarım kararını kusur sayıyor demektir.
    "ilmek": [("tıkalı hat", "_tikali_bildir", 3),
              ("hat gitti", "_temizlik_oldu", 3),
              ("oyun bitti", "_bitis_ac", 3),
              ("parça kondu", "_birak", 2),
              ("geçersiz hamle", "_gecersiz_bildir", 2),
              ("parça alındı", "_parca_tutuldu", 1),
              ("düğme", "_dugme_sesi", 1)],
    "aurora-2048": [("hamle", "_do_move", 2), ("kazanma", "_celebrate_win", 3),
                    # `_spawn_tile` DEĞİL: o tahta kurulum yardımcısı, yeni
                    # taşın geri bildirimi (`pop_spawn` + "spawn" sesi)
                    # `_do_move` içinde ve zaten "hamle" olarak ölçülüyor.
                    # Ölçülecek yer, oyuncunun ayrı bir EYLEM yaptığı yerdir.
                    ("yeni oyun", "_on_new_game", 1), ("geri al", "_on_undo", 1)],
}

## ── EŞİK ÖNEME GÖRE ÖLÇEKLENİR (2026-08-20) ────────────────────────────────
##
## `onem` alanı tabloda YILLARDIR kaydediliyordu ama eşikte **hiç
## kullanılmıyordu**: üç kanal her olaydan isteniyordu. Sonuç iki yönlü hata:
##   · küçük olaylar (kart çevirme, geri al) haksız yere "ZAYIF" işaretleniyor
##   · imza anına özel bir beklenti konmuyor — üç kanal ona da yetiyor sayılıyor
##
## Kaydedilip kullanılmayan alan, ölçümün kendisini bulanıklaştırır.
## Artık önem eşiği belirliyor; hiyerarşi denetimi (aşağıda) ayrıca duruyor.
ESIKLER = {1: 2, 2: 3, 3: 3}
ESIK = 3   # geriye uyum: hiyerarşi metinlerinde kullanılan genel değer


def _esik(onem: int) -> int:
    return ESIKLER.get(int(onem), ESIK)


def _yorumsuz(metin: str) -> str:
    """`##`/`#` yorum satırlarını atar.

    NEDEN GEREKLİ — araç kendi kusurunu ölçtü: `_impact` fonksiyonunun hemen
    ardındaki DOKÜMAN YORUMUNDA "titreşim" kelimesi geçiyordu ve araç onu
    "haptik kanalı var" diye saydı. Sonuç: en küçük olay, imza anından fazla
    kanal aldı ve "HİYERARŞİ TERS" uyarısı SAHTE çıktı.
    Kanal sayımı yalnız ÇALIŞAN KODA bakmalı; niyet beyanına değil.
    """
    satirlar = []
    for l in metin.splitlines():
        k = l.split("#")[0] if "#" in l else l
        satirlar.append(k)
    return "\n".join(satirlar)


def _gd_metinleri(oyun: str) -> list[tuple[str, str]]:
    """Oyunun tüm GDScript'leri — `addons/` DAHİL.

    `addons/` başta taranmıyordu ve bu yanlış rapora yol açtı: zaman kanalı
    `addons/umuty_engine/scripts/time_fx.gd` içinde yaşıyor, oyun onu
    `_zaman.hit_stop()` diye çağırıyor. Araç `Engine.time_scale`i göremeyince
    "ZAMAN KANALI HİÇ KULLANILMIYOR" dedi — oysa kullanılıyordu.
    """
    out = []
    for alt in ("scripts", "addons"):
        d = KOK / "games" / oyun / alt
        if not d.is_dir():
            continue
        for f in sorted(d.rglob("*.gd")):
            try:
                out.append((f.name, _yorumsuz(f.read_text(encoding="utf-8"))))
            except Exception:
                pass
    return out


def _govde(metin: str, fonksiyon: str) -> str | None:
    """Fonksiyonun gövdesini döndürür (bir sonraki üst düzey `func`a kadar)."""
    m = re.search(r"^func %s\s*\(" % re.escape(fonksiyon), metin, re.M)
    if not m:
        return None
    bas = m.start()
    n = re.search(r"^func ", metin[m.end():], re.M)
    son = m.end() + n.start() if n else len(metin)
    return metin[bas:son]


def olc(oyun: str) -> list[dict]:
    metinler = _gd_metinleri(oyun)
    sonuc = []
    for ad, fn, onem in OLAYLAR.get(oyun, []):
        # HEDEF "dosya.gd:fonksiyon" biçiminde verilebilir.
        # NEDEN GEREKLİ: fonksiyon adları dosyalar arasında ÇAKIŞIYOR.
        # night-hunt'ta hem `barrel.gd` hem `ragdoll.gd` `hit()` tanımlıyor;
        # araç alfabetik sırada ilkini buluyordu ve DÜŞMANIN tepkisi yerine
        # VARİLİN tepkisini ölçüp "zayıf" diyordu. Yanlış nesneyi ölçen bir
        # araç, ölçmeyen araçtan tehlikelidir.
        istenen_dosya = ""
        hedef_fn = fn
        if ":" in fn:
            istenen_dosya, hedef_fn = fn.split(":", 1)
        govde = None
        nerede = ""
        for dosya, metin in metinler:
            if istenen_dosya and dosya != istenen_dosya:
                continue
            g = _govde(metin, hedef_fn)
            if g:
                govde, nerede = g, dosya
                break
        if govde is None:
            sonuc.append({"olay": ad, "fn": fn, "onem": onem, "bulundu": False})
            continue
        acik = [k for k, desenler in KANALLAR.items()
                if any(re.search(d, govde) for d in desenler)]
        # SİNYALLE DEVREDİLEN GERİ BİLDİRİM STATİK OLARAK İZLENEMEZ.
        # Bu depoda ses tek bir sistemden geçiyor: nesne sesi kendi çalmıyor,
        # sinyal yayıyor ve dinleyen çalıyor. Doğru mimari, ama statik analiz
        # sinyalin ucunu göremez. Sessizce "kanal yok" demek YANLIŞ rapor olur.
        sinyal = bool(re.search(r"\.emit\s*\(", govde))
        # ── SİNYALİN UCU TAKİP EDİLİR (2026-08-20) ─────────────────────────
        #
        # Önceden burada durulurdu ve satır "~ SİNYAL VAR — dinleyen tarafta
        # doğrula" diye KALICI BELİRSİZ kalırdı. `night-hunt · isabet` tam
        # böyleydi: iki kanal görünüyordu, elle bakınca isabet sesinin tam
        # bağlı olduğu (üstelik perdesi uzva göre değiştiği) görüldü.
        #
        # Belirsiz bir ölçüm, ölçüm değildir: her okuyan aynı araştırmayı
        # baştan yapar. Artık yayılan sinyalin adı bulunur, `<ad>.connect(`
        # ile bağlanan dinleyicinin gövdesi de taranır ve kanallar BİRLEŞTİRİLİR.
        # ── AYNI DOSYADAKİ DOĞRUDAN ÇAĞRILAR DA İZLENİR (2026-08-20) ──────
        #
        # Sinyal ucu izleniyordu ama DOĞRUDAN çağrı izlenmiyordu. Ölçüldü:
        # `card_game_base.celebrate()` gövdesinde yalnız bir efekt var ama
        # hemen `banner()` çağırıyor ve banner üç kanal açıyor. Araç
        # "1 kanal ZAYIF" diyordu — yanlış alarm.
        #
        # Aynısı `_after_move` için de geçerli: `_layout(true)` çağırıyor ve
        # asıl hareket kanalı orada. Bir olayın kanalları, o olayın
        # TETİKLEDİĞİ her şeyde aranmalı.
        #
        # Derinlik BİR kademe: iki kademe inmek neredeyse tüm dosyayı
        # tarar ve her olay "çok kanallı" görünür — ölçüm anlamsızlaşır.
        cagrilan_kanallar: list[str] = []
        try:
            _dosya_metni = next(m for d, m in metinler if d == nerede)
        except StopIteration:
            _dosya_metni = ""
        for cad in set(re.findall(r"(?<![\w.])(_?\w+)\s*\(", govde)):
            if cad in ("if", "for", "while", "return", "print", "func", "match"):
                continue
            g2 = _govde(_dosya_metni, cad)
            if not g2 or g2 == govde:
                continue
            for k3, dz3 in KANALLAR.items():
                if k3 in acik or k3 in cagrilan_kanallar:
                    continue
                if any(re.search(d4, g2) for d4 in dz3):
                    cagrilan_kanallar.append(k3)

        dinleyen_kanallar: list[str] = []
        if sinyal:
            for sad in set(re.findall(r"(\w+)\.emit\s*\(", govde)):
                for _d2, m2 in metinler:
                    for cm in re.finditer(re.escape(sad) + r"\.connect\s*\(", m2):
                        # Bağlama satırından sonraki gövdeyi kabaca al: aynı
                        # ifadeye ait parantez bloğu ya da izleyen 12 satır.
                        parca = m2[cm.end(): cm.end() + 900]
                        for k2, dz in KANALLAR.items():
                            if k2 in acik or k2 in dinleyen_kanallar:
                                continue
                            if any(re.search(d3, parca) for d3 in dz):
                                dinleyen_kanallar.append(k2)
        sonuc.append({"olay": ad, "fn": fn, "onem": onem, "bulundu": True,
                      "kanallar": acik + cagrilan_kanallar + dinleyen_kanallar,
                      "sinyal": sinyal,
                      "dinleyen": dinleyen_kanallar + cagrilan_kanallar,
                      "dosya": nerede, "satir": len(govde.splitlines())})
    return sonuc


def main() -> int:
    hedefler = [a for a in sys.argv[1:] if not a.startswith("--")] or list(OLAYLAR.keys())
    kotu = 0
    olculen = 0
    olculemeyen = 0
    # KARŞI SINAMA: olay fonksiyon adlarını bozar, nöbetçinin ateşlediğini
    # gösterir. Bu kanca olmadan "ölçülemedi artık kusur" cümlesi yalnız
    # bir iddia olurdu.
    #     QA_HIS_BOZ=1 python3 tools/qa/his.py
    if os.environ.get("QA_HIS_BOZ"):
        for _g in list(OLAYLAR):
            OLAYLAR[_g] = [(ad, "__yok_boyle_bir_fonksiyon__", on)
                           for (ad, _fn, on) in OLAYLAR[_g]]
    for oyun in hedefler:
        print("\n── %s ──" % oyun)
        satirlar = olc(oyun)
        if not satirlar:
            print("  tanımlı olay yok")
            continue
        for r in satirlar:
            if not r["bulundu"]:
                # ── ÖLÇÜLEMEDİ, KUSUR SAYILIR ────────────────────────────
                # BULUNDU (2026-10-12, DOĞRULANDI): burada yalnız bir satır
                # basılıp `continue` ediliyordu; `kotu` artmıyordu. OLAYLAR
                # tablosundaki her fonksiyon yeniden adlandırılsa çıktının
                # TAMAMI "?" olur, son satır yine "[his] -> TEMİZ" der ve
                # çıkış kodu 0 olurdu. Ölçülemeyen olay, geri bildirimi
                # olan olay değildir (STUDYO_STANDARDI §0.9).
                print("  %-14s ?        fonksiyon bulunamadı (%s) — ÖLÇÜLEMEDİ"
                      % (r["olay"], r["fn"]))
                olculemeyen += 1
                continue
            olculen += 1
            n = len(r["kanallar"])
            sin = r.get("sinyal", False)
            dnl = r.get("dinleyen", [])
            if n >= _esik(r["onem"]):
                im = ("  (%s dolaylı)" % " · ".join(dnl)) if dnl else ""
            elif sin:
                # Sinyal yayıyorsa geri bildirim BAŞKA YERDE olabilir; bunu
                # kusur saymak yanlış olur, "temiz" saymak da. İşaretlenir.
                im = "  ~ SİNYAL VAR — dinleyen tarafta doğrula"
            else:
                im = "  ✗ ZAYIF"
            print("  %-14s %d kanal  [%s]%s" % (r["olay"], n, " · ".join(r["kanallar"]), im))
            if n < _esik(r["onem"]) and not sin:
                kotu += 1
        # HİYERARŞİ: imza anı (önem 3), küçük olaydan (önem 1) fazla kanal almalı
        buyuk = [r for r in satirlar if r.get("bulundu") and r["onem"] == 3]
        kucuk = [r for r in satirlar if r.get("bulundu") and r["onem"] == 1]
        if buyuk and kucuk:
            b = max(len(r["kanallar"]) for r in buyuk)
            k = max(len(r["kanallar"]) for r in kucuk)
            if b <= k:
                print("  ! HİYERARŞİ TERS: imza anı %d kanal, küçük olay %d kanal" % (b, k))
                kotu += 1
        # ZAMAN KANALI: oyunun hiçbir yerinde kullanılmıyorsa komedi/hit-stop imkânsız
        hepsi = "\n".join(m for _, m in _gd_metinleri(oyun))
        if not re.search(r"Engine\.time_scale|hit_stop\s*\(", hepsi):
            print("  ! ZAMAN KANALI HİÇ KULLANILMIYOR — hit-stop ve komedi duraklaması imkânsız")
            kotu += 1
        if not re.search(r"vibrate_handheld", hepsi):
            print("  ! HAPTİK HİÇ KULLANILMIYOR")

    print("\n[his] -> %s   (eşik: olay başına ≥%d kanal)"
          % ("DIKKAT" if (kotu or olculemeyen) else "TEMİZ", ESIK))
    # KAPSAM HER ZAMAN BASILIR: bir "TEMİZ" kaç olayı ölçtüğünü söylemiyorsa
    # bilgi taşımaz.
    print("[his] kapsam: %d olay ölçüldü · %d ÖLÇÜLEMEDİ (fonksiyon yok)"
          % (olculen, olculemeyen))
    if olculen == 0:
        print("[his] SIFIR OLAY ÖLÇÜLDÜ — bu bir sonuç değil, ölçümün "
              "yapılmadığının itirafıdır.")
    print("[his] SINIR: statik analiz. Çalışma-anı ölçümleri (ilk ödüle kadar")
    print("[his]        süre, ödül aralığı) BU ARAÇTA YOK — ayrı sonda ister.")
    return 1 if (kotu or olculemeyen or olculen == 0) else 0


if __name__ == "__main__":
    raise SystemExit(main())

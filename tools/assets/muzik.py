#!/usr/bin/env python3
"""Umuty — ÖZGÜN MÜZİK MOTORU.

NEDEN VAR
─────────
Sekiz oyunun ALTISI Kevin MacLeod müziği sevk ediyordu: "Monkeys Spinning
Monkeys", "Fluffing a Duck", "Sneaky Snitch", "Amazing Plan". Bunlar
internetteki en çok duyulan telifsiz parçalar — her YouTube videosunda, her
varlık-yığını mobil oyunda aynıları çalıyor. Lisans açısından sorun yok
(CC-BY, atıf verilmiş); KİMLİK açısından felaket: oyuncu daha ilk saniyede
"bunu bir yerden biliyorum" diyor. İki oyunda (night-hunt, okey-classic) ise
hiç müzik yoktu.

aurora-2048'in görsel olarak ayakta durmasının sebebi tek: hiç indirilmiş
varlığı yok, görünüşü KODDA yazılmış. Aynı dersi sese uyguluyoruz.

BU MOTOR NE DEĞİL: insan bestecinin yerine geçmiyor. Yaptığı şey, her oyuna
kendi armonik kimliğini veren, TEKRARLANMAYAN, tamamen bize ait bir döngü
üretmek. Kötü bir özgün parça, herkesin bildiği iyi bir klişeden daha
kullanışlıdır — çünkü ikincisi oyunu anonimleştiriyor.

SENTEZ — biplerden farkı
────────────────────────
`scripts/generate_bibo_audio.py` saf sinüs + harmonik kullanıyordu; kulakta
"elektronik bip" olarak oturuyor. Burada gerçek çalgı davranışı taklit edilir:

  · SUBTRAKTİF: testere/kare dalga → REZONANSLI alçak geçiren süzgeç, süzgeç
    kesimi kendi zarfıyla hareket eder (çalgının "açılıp kapanması").
  · KARPLUS-STRONG: gerilmiş tel — gürültü tamponu + gecikmeli geri besleme.
    Ud/gitar/arp tınısı buradan gelir, sinüsle taklit edilemez.
  · FM: taşıyıcı frekansı modülatörle bükülür — çan, marimba, kalimba.
  · VURMALI: şekillendirilmiş gürültü + hızlı zarf; ten/deri/metal ayrı süzgeç.

MÜZİKALİTE
──────────
Akor dizisi rastgele değil: her oyuna bir MOD ve bir DİZİ verilir, sesler
YAKIN SESE bağlanır (voice leading) — sıçrayan akorlar "bilgisayar yapmış"
gibi duyulur. Bas kök-beşli yürür, arp akor seslerinde döner, ezgi moddan
çıkmaz.

DÖNGÜ: parça TAM ölçü sayısına yazılır ve baş/son çapraz solmayla birleşir;
telefonda saatlerce dönebilir, dikiş duyulmaz.

DÜRÜSTLÜK NOTU: bu aracı yazan (Claude) üretilen sesi DİNLEYEMEZ. Ölçülebilen
şeyler burada denetlenir (kırpılma, tepe/RMS, spektral ağırlık merkezi, döngü
dikişi). MÜZİKAL yargı sahibinindir — dosyalar dinlenmek üzere teslim edilir.

KULLANIM
────────
    python3 tools/assets/muzik.py --oyun okey-classic
    python3 tools/assets/muzik.py --hepsi
    python3 tools/assets/muzik.py --oyun night-hunt --olc   # yalnız ölç
"""
from __future__ import annotations

import argparse
import pathlib
import zlib
import sys

import numpy as np

SR = 44100
KOK = pathlib.Path(__file__).resolve().parents[2]

# ── MOD TABLOSU — yarım ses aralıkları ─────────────────────────────────────
# Makamlar Batı modlarına indirgenmiş hâlleriyle (eşit tamperaman): koma
# farkları telefonda zaten duyulmuyor, ama KARAKTER aralıklardan geliyor.
MODLAR = {
    "aeolian":   [0, 2, 3, 5, 7, 8, 10],    # doğal minör — melankoli
    "dorian":    [0, 2, 3, 5, 7, 9, 10],    # minör ama parlak altılı
    "phrygian":  [0, 1, 3, 5, 7, 8, 10],    # gergin, doğulu
    "hicaz":     [0, 1, 4, 5, 7, 8, 10],    # artık ikili — Türk müziği imzası
    "nihavend":  [0, 2, 3, 5, 7, 8, 10],    # minör rengi, ağırbaşlı
    "lydian":    [0, 2, 4, 6, 7, 9, 11],    # parlak, meraklı
    "mixolydian":[0, 2, 4, 5, 7, 9, 10],    # neşeli ama yumuşak
    "major":     [0, 2, 4, 5, 7, 9, 11],
}


def nota(kok_midi: int, mod: str, derece: int) -> float:
    """Mod derecesinden frekans. Derece oktav sınırını aşabilir."""
    ar = MODLAR[mod]
    ok, i = divmod(derece, len(ar))
    return 440.0 * 2.0 ** ((kok_midi + ar[i] + 12 * ok - 69) / 12.0)


def zarf(n: int, a: float, d: float, s: float, r: float) -> np.ndarray:
    """ADSR. Oranlar toplam süreye göre; s seviye (0-1)."""
    a_n, d_n, r_n = int(n * a), int(n * d), int(n * r)
    s_n = max(0, n - a_n - d_n - r_n)
    return np.concatenate([
        np.linspace(0.0, 1.0, a_n, endpoint=False) if a_n else np.zeros(0),
        np.linspace(1.0, s, d_n, endpoint=False) if d_n else np.zeros(0),
        np.full(s_n, s),
        np.linspace(s, 0.0, r_n) if r_n else np.zeros(0),
    ])[:n]


def _tek_kutuplu(x: np.ndarray, kesim: np.ndarray) -> np.ndarray:
    """Zamanla değişen alçak geçiren (tek kutuplu). Rezonans ayrı eklenir."""
    a = np.clip(1.0 - np.exp(-2.0 * np.pi * kesim / SR), 1e-4, 1.0)
    y = np.empty_like(x)
    onceki = 0.0
    for i in range(x.size):
        onceki += a[i] * (x[i] - onceki)
        y[i] = onceki
    return y


def subtraktif(f: float, n: int, kesim_bas=2200.0, kesim_son=420.0,
               dalga="saw", rez=0.35) -> np.ndarray:
    """Testere/kare → hareketli alçak geçiren. Klasik analog ses."""
    t = np.arange(n) / SR
    faz = 2.0 * np.pi * f * t
    if dalga == "saw":
        # toplamsal testere — takma ad (aliasing) üretmez
        x = np.zeros(n)
        h = 1
        while f * h < SR * 0.45 and h <= 24:
            x += np.sin(faz * h) / h
            h += 1
        x *= 0.55
    else:
        x = np.sign(np.sin(faz)) * 0.45
    kesim = np.geomspace(kesim_bas, max(kesim_son, 60.0), n)
    y = _tek_kutuplu(x, kesim)
    if rez > 0.0:                      # rezonans: kesim çevresini vurgula
        y = y + rez * (y - _tek_kutuplu(y, kesim * 0.5))
    return y


def tel(f: float, n: int, sonum=0.9955, parlak=0.5) -> np.ndarray:
    """Karplus-Strong gerilmiş tel — ud/gitar/arp tınısı."""
    L = max(2, int(SR / max(f, 20.0)))
    rng = np.random.default_rng(int(f * 1000) % 2**31)
    tampon = rng.standard_normal(L) * 0.5
    tampon = np.cumsum(tampon) * 0.02 + tampon * parlak
    y = np.empty(n)
    idx = 0
    for i in range(n):
        v = tampon[idx]
        y[i] = v
        tampon[idx] = sonum * 0.5 * (v + tampon[(idx + 1) % L])
        idx = (idx + 1) % L
    return y


def fm_can(f: float, n: int, oran=2.01, derinlik=3.2) -> np.ndarray:
    """FM çan/marimba — metalik olmayan, yumuşak vuruş."""
    t = np.arange(n) / SR
    mod_z = np.exp(-t * 7.0)
    mod = np.sin(2.0 * np.pi * f * oran * t) * derinlik * mod_z
    return np.sin(2.0 * np.pi * f * t + mod) * np.exp(-t * 3.2)


def vurmali(n: int, tur="kick") -> np.ndarray:
    t = np.arange(n) / SR
    rng = np.random.default_rng(7)
    if tur == "kick":
        f = 110.0 * np.exp(-t * 28.0) + 44.0
        return np.sin(2.0 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 11.0)
    if tur == "snare":
        g = rng.standard_normal(n)
        g = _tek_kutuplu(g, np.full(n, 3800.0))
        ton = np.sin(2.0 * np.pi * 190.0 * t) * 0.35
        return (g * 0.8 + ton) * np.exp(-t * 18.0)
    if tur == "hat":
        g = rng.standard_normal(n)
        g = g - _tek_kutuplu(g, np.full(n, 6500.0))    # yüksek geçiren
        return g * np.exp(-t * 55.0)
    if tur == "def":                                   # tef / çerçeve davul
        g = rng.standard_normal(n)
        g = _tek_kutuplu(g, np.full(n, 2600.0))
        ton = np.sin(2.0 * np.pi * 240.0 * t) * 0.5
        return (g * 0.5 + ton) * np.exp(-t * 14.0)
    return np.zeros(n)


# ── OYUN KİMLİKLERİ ────────────────────────────────────────────────────────
#
# Her oyunun kendi MODU, KÖKÜ, TEMPOSU ve ÇALGI KADROSU var. Amaç: iki parça
# yan yana çalınca "aynı motor" değil "aynı evrenin farklı odaları" duyulsun.
# `ilerleme` mod DERECELERİdir (0 = kök), akorlar buradan kurulur.
KIMLIKLER = {
    "okey-classic": dict(
        mod="hicaz", kok=62, bpm=92, olcu=16,
        ilerleme=[0, 3, 4, 0, 5, 4, 3, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="tel", perk="def"),
        # ton: bitişte uygulanan alçak geçiren. İlk ölçümde ağırlık merkezi
        # 4055 Hz çıktı — ud öyle cıngırdamaz, "kahvehane akşamı" olmaz.
        renk=dict(kesim=1500.0, arp_yogun=2, ezgi_ihtimal=0.55,
                  arp_parlak=0.30, ton=2600.0),
        aciklama="Hicaz — artık ikili aralığı Türk müziğinin imzası. "
                 "Ud tınısı (Karplus-Strong) + tef. Kahvehane akşamı.",
    ),
    # ── sudoku-mozaik — "sayı mantığının atölyesi" ──────────────────────
    #
    # TÜRÜN SESİ BAŞKA BİR ŞEY İSTİYOR. Diğer sekiz oyunda müzik oyuncuyu
    # İTER (koşu, kaos, av). Mantık bulmacasında müzik oyuncuyu RAHATSIZ
    # ETMEMEK zorunda: oturum yarım saat sürüyor, ekran değişmiyor ve
    # dikkati çeken her şey oyuncunun aklındaki zinciri kırıyor.
    #
    # Bunun üç somut karşılığı var:
    #   · VURMALI YOK (tahta ve gece). Düzenli nabız kulağı kendine çeker;
    #     kısmak yetmiyor, kaldırmak gerekiyor (`perk="yok"` bu iş için
    #     eklendi). Salonda hafif tef var — orada oyuncu karar veriyor,
    #     düşünmüyor.
    #   · YAVAŞ TEMPO (54–70 BPM). Dinlenme nabzı bandı.
    #   · SEYREK EZGİ (%12–36). Ezgi akılda kalıcı olursa mırıldanılır ve
    #     mırıldanmak düşünmeyi böler.
    #
    # Mod seçimleri: Lidyen (salon) artık dörtlüsüyle meraklı ve açık —
    # "gel bak" diyor. Dorian (tahta) minör ama parlak altılı: nötr,
    # yormayan. Aeolian (gece) uzman tahtalarının ağırlığı. Major (bitiş)
    # tek yerde kullanılıyor ve TAM OLARAK kutlama anında — başka yerde
    # major olmadığı için çözüm duygusu kazanıyor.
    "sudoku-mozaik/salon": dict(
        mod="lydian", kok=60, bpm=70, olcu=16, dosya="sudoku_salon.ogg",
        ilerleme=[0, 4, 1, 4, 0, 5, 1, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="def"),
        renk=dict(kesim=2000.0, arp_yogun=1, ezgi_ihtimal=0.36,
                  arp_parlak=0.30, ton=3200.0, perk_kazanc=0.35),
        aciklama="Lidyen — artık dörtlü meraklı ve açık. Kalimba + hafif tef: "
                 "salonda oyuncu karar verir, bu yüzden hareket var.",
    ),
    "sudoku-mozaik/tahta": dict(
        mod="dorian", kok=57, bpm=62, olcu=20, dosya="sudoku_tahta.ogg",
        ilerleme=[0, 3, 5, 0, 4, 3, 5, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="yok"),
        renk=dict(kesim=1500.0, arp_yogun=1, ezgi_ihtimal=0.16,
                  arp_parlak=0.24, ton=2600.0),
        aciklama="Dorian, vurmalısız — düşünme müziği. Nabız yok ki oyuncu "
                 "kendi zincirini kurabilsin.",
    ),
    "sudoku-mozaik/gece": dict(
        mod="aeolian", kok=50, bpm=54, olcu=20, dosya="sudoku_gece.ogg",
        ilerleme=[0, 0, 5, 0, 3, 5, 4, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="yok"),
        renk=dict(kesim=900.0, arp_yogun=1, ezgi_ihtimal=0.12,
                  arp_parlak=0.20, ton=2000.0),
        aciklama="Aeolian, çok yavaş, boğuk — uzman tahtası. Ağır ama "
                 "karanlık değil: yenilgi değil, odak.",
    ),
    "sudoku-mozaik/bitis": dict(
        mod="major", kok=62, bpm=96, olcu=16, dosya="sudoku_bitis.ogg",
        ilerleme=[0, 5, 3, 4, 0, 4, 5, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="tel", perk="def"),
        renk=dict(kesim=2600.0, arp_yogun=2, ezgi_ihtimal=0.82,
                  arp_parlak=0.48, ton=3800.0, perk_kazanc=0.55),
        aciklama="Major — oyunda BAŞKA hiçbir yerde major yok; çözüm duygusu "
                 "buradan geliyor. Tek kutlama anı.",
    ),

    # ── payanda — "gece şehrinde inşa" ──────────────────────────────────
    #
    # ⚠ BU OYUNUN MÜZİĞİ YÜKSEKLİKLE DEĞİŞİR VE BU BİR TASARIM KARARI.
    # Oyuncu altmış kata kadar çıkabiliyor; tek bir döngü otuz kat sonra
    # duvar kâğıdına dönüşür. Üç parça var ve kule yükseldikçe geçiliyor:
    # `oyun` (zemin kat — sakin, geniş), `yuksek` (yukarısı — hava
    # inceliyor, kayıt yükseliyor, nabız SEYRELİYOR). Yükseklik hissi
    # görselden önce KULAKTAN gelsin.
    #
    # Vurmalı seyrek ve yumuşak: bu bir zamanlama oyunu ve düzenli bir
    # nabız oyuncuya YANLIŞ bir ritim dayatır. Vinç salınımı 5,7 saniyede
    # bir tur atıyor; müzik ona senkronlanırsa oyun kendini oynar, oyuncu
    # dinlemeyi bırakır. Bu yüzden tempolar salınımın katları DEĞİL.
    "payanda/salon": dict(
        mod="mixolydian", kok=57, bpm=84, olcu=16, dosya="payanda_salon.ogg",
        ilerleme=[0, 4, 5, 4, 0, 3, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="def"),
        renk=dict(kesim=2100.0, arp_yogun=2, ezgi_ihtimal=0.42,
                  arp_parlak=0.34, ton=3300.0, perk_kazanc=0.30),
        aciklama="Miksolidyen — neşeli ama yumuşak, kararsız yedilisiyle "
                 "'daha bitmedi' diyor. Menüde iş başlamak üzere.",
    ),
    "payanda/oyun": dict(
        mod="dorian", kok=53, bpm=72, olcu=20, dosya="payanda_oyun.ogg",
        ilerleme=[0, 3, 4, 0, 5, 3, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="def"),
        renk=dict(kesim=1600.0, arp_yogun=1, ezgi_ihtimal=0.22,
                  arp_parlak=0.26, ton=2700.0, perk_kazanc=0.18),
        aciklama="Dorian — minör ama parlak altılı: iş görüyoruz, kasvet "
                 "yok. Seyrek ezgi, oyuncunun zamanlamasını bölmez.",
    ),
    "payanda/yuksek": dict(
        mod="lydian", kok=60, bpm=66, olcu=20, dosya="payanda_yuksek.ogg",
        ilerleme=[0, 4, 1, 4, 0, 1, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="yok"),
        renk=dict(kesim=2600.0, arp_yogun=1, ezgi_ihtimal=0.14,
                  arp_parlak=0.42, ton=4200.0),
        aciklama="Lidyen, vurmalısız, parlak ve ince — yukarıda hava "
                 "seyreliyor. Nabız kalkınca yükseklik KULAKTAN duyulur.",
    ),
    "payanda/bitis": dict(
        mod="aeolian", kok=50, bpm=58, olcu=12, dosya="payanda_bitis.ogg",
        ilerleme=[0, 5, 3, 0, 4, 0, 5, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="yok"),
        renk=dict(kesim=1000.0, arp_yogun=1, ezgi_ihtimal=0.30,
                  arp_parlak=0.18, ton=2100.0),
        aciklama="Aeolian, ağır ve boğuk — kule devrildi. ⚠ Bu bir CEZA "
                 "müziği değil: sahibin cümlesi 'yıkmadan dik tutmak'tı, "
                 "yani devrilme kaçınılan bir SON, alay edilen bir an değil.",
    ),

    # ── ilmek — "tezgâh başında" ────────────────────────────────────────
    #
    # ⚠ NABIZ VAR AMA İTMİYOR — VE BU ÖLÇÜLMÜŞ BİR KARARDIR.
    # Tezgâhın mekanik bir ritmi vardır; kimlik oradan geliyor (GDD §8).
    # Ama bu oyun bir KARAR oyunu: özgünlük kapısı, kuralı GÖREN oyuncunun
    # körden %56 daha iyi oynadığını ölçtü (`denge_bp.py`, E3). Acele
    # ettiren bir nabız oyuncuyu bir refleks oyununa iter ve ölçülen o
    # farkı silerdi. Çözüm: nabız DUYULUR ama SEYREK ve YUMUŞAK — ağır
    # çalışan bir tezgâh, fabrika değil. Oyun parçasında vurmalı hiç yok.
    #
    # ⚠ ÇALGI SEÇİMİ KİMLİKTEN TÜRÜYOR, SÜS DEĞİL: `tel` (Karplus–Strong)
    # fiziksel olarak GERİLMİŞ BİR TELDİR. Ses efektlerinde de her iplik
    # bir tel sesidir (`ilmek_ses.py`); müzik ile efekt aynı malzemeden.
    #
    # Makam hicaz: "İlmek" bir Türkçe dokuma terimi ve artık ikili aralığı
    # bu coğrafyanın imzası. okey-classic de hicaz kullanıyor ama AYNI ODA
    # DEĞİL: orada kök 62, 92 BPM, ud + tef (kahvehane); burada kök 55,
    # 80 BPM, seyrek tef (tezgâh başı).
    "ilmek/salon": dict(
        mod="hicaz", kok=55, bpm=80, olcu=16, dosya="ilmek_salon.ogg",
        ilerleme=[0, 4, 3, 0, 5, 4, 1, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="tel", perk="def"),
        renk=dict(kesim=1900.0, arp_yogun=2, ezgi_ihtimal=0.44,
                  arp_parlak=0.32, ton=3000.0, perk_kazanc=0.26),
        aciklama="Hicaz — tezgâh başına oturuluyor. Çekilen tel + seyrek "
                 "tef: iş başlamak üzere, ama kimse acele etmiyor.",
    ),
    "ilmek/oyun": dict(
        mod="nihavend", kok=50, bpm=64, olcu=20, dosya="ilmek_oyun.ogg",
        ilerleme=[0, 0, 3, 0, 5, 3, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="yok"),
        renk=dict(kesim=1450.0, arp_yogun=1, ezgi_ihtimal=0.18,
                  arp_parlak=0.24, ton=2500.0),
        aciklama="Nihavend, vurmalısız — ağırbaşlı minör. Oyuncu bir sırayı "
                 "neden bozmadığını düşünürken müzik onu bölmemeli.",
    ),
    "ilmek/bitis": dict(
        mod="aeolian", kok=46, bpm=54, olcu=12, dosya="ilmek_bitis.ogg",
        ilerleme=[0, 5, 3, 0, 4, 0, 5, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="tel", perk="yok"),
        renk=dict(kesim=950.0, arp_yogun=1, ezgi_ihtimal=0.26,
                  arp_parlak=0.18, ton=2000.0),
        aciklama="Aeolian, ağır ve boğuk — dokuma gevşiyor. ⚠ Ceza müziği "
                 "DEĞİL: oyuncu hata yapmadı, parça sığmadı. Alay yok.",
    ),

    "night-hunt": dict(
        mod="phrygian", kok=45, bpm=74, olcu=16,
        ilerleme=[0, 0, 1, 0, 0, 6, 1, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=760.0, arp_yogun=1, ezgi_ihtimal=0.28,
                  arp_parlak=0.45, ton=3400.0),
        aciklama="Frigyen — ikinci derecenin yarım sesi tehdit duygusu verir. "
                 "Boğuk testere bas + seyrek çan. Gerilim, neşe yok.",
    ),

    # ═════════════════════════════════════════════════════════════════════
    # KALAN ALTI OYUN — 2026-11-08
    # ═════════════════════════════════════════════════════════════════════
    #
    # Bu dosyanın en başındaki künye "sekiz oyunun ALTISI Kevin MacLeod
    # müziği sevk ediyordu" diyor ve motor tam da bunu kapatmak için yazıldı.
    # İş night-hunt ve okey'de bitti, ALTISINDA YARIM KALDI: 2026-11-08
    # envanterinde 18 mp3 hâlâ sevk ediliyordu ve üçünün dosya adı kaynağı
    # ele veriyordu (`bash_region_sneaky_snitc`, `..._monkeys_spin`,
    # `..._fluffing_a_d`).
    #
    # HUKUKİ DURUM TEMİZDİ (CC-BY 4.0, atıf KREDİLER ekranında, kapı
    # doğruluyor). Değişen şey KİMLİK: bu parçalar internetteki en çok
    # duyulan telifsiz müzikler ve oyuncu ilk saniyede tanıyor.
    #
    # ANAHTAR BİÇİMİ "oyun/parça". Çıktı adı `dosya` alanındadır; oyunun
    # kodundaki yol bununla eşleşmeli.
    #
    # SÜRE: `olcu × 4 × (60/bpm)`. Hepsi ≥40 sn tutuldu —
    # `tools/qa/muzik_dongusu.py` ölçütü 10 dakikada ≤15 tekrar.
    #
    # ⚠ DÜRÜSTLÜK: bu satırları yazan üretilen sesi DİNLEYEMEZ. Ölçülebilen
    # her şey (kırpılma, tepe, RMS, ağırlık merkezi, döngü dikişi, sessizlik)
    # denetleniyor; MÜZİKAL yargı sahibinindir. Eski dosyalar silinmedi,
    # `/Volumes/ZA/.umuty-olu` altına alındı — geri dönüş tek komut.

    # ── bibo-market — "ninenin dükkânı" · sıcak, el işi, çarşı ───────────
    # Aile: nihavend/major sıcaklığı, tef, ud tınısı (Karplus-Strong).
    "bibo-market/tema": dict(
        mod="nihavend", kok=60, bpm=92, olcu=20, dosya="market_theme.ogg",
        ilerleme=[0, 5, 3, 4, 0, 5, 1, 4],
        kadro=dict(bas="sub", akor="tel", ezgi="tel", perk="def"),
        renk=dict(kesim=1700.0, arp_yogun=2, ezgi_ihtimal=0.45,
                  arp_parlak=0.34, ton=2800.0),
        aciklama="Nihavend — ağırbaşlı minör rengi. Ud + tef, dükkân günü.",
    ),
    "bibo-market/menu": dict(
        mod="major", kok=60, bpm=84, olcu=16, dosya="market_menu.ogg",
        ilerleme=[0, 3, 4, 0, 5, 3, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="def"),
        renk=dict(kesim=1900.0, arp_yogun=1, ezgi_ihtimal=0.30,
                  arp_parlak=0.28, ton=3000.0),
        aciklama="Major, yavaş — menü beklerken yormayan sıcak karşılama.",
    ),
    "bibo-market/pazar": dict(
        mod="mixolydian", kok=62, bpm=104, olcu=20, dosya="market_sunday.ogg",
        ilerleme=[0, 4, 5, 4, 0, 6, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="def"),
        renk=dict(kesim=2300.0, arp_yogun=3, ezgi_ihtimal=0.62,
                  arp_parlak=0.45, ton=3600.0),
        aciklama="Miksolidyen, hızlı — pazar günü kalabalığı, ayrıcalıklı an.",
    ),
    "bibo-market/mutfak": dict(
        mod="nihavend", kok=57, bpm=88, olcu=16, dosya="market_mutfak.ogg",
        ilerleme=[0, 3, 5, 0, 4, 3, 5, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="def"),
        renk=dict(kesim=1400.0, arp_yogun=1, ezgi_ihtimal=0.34,
                  arp_parlak=0.26, ton=2400.0),
        aciklama="Mutfak — boğuk, yakın, tencere başı. Eski 15 sn idi.",
    ),
    "bibo-market/icecek": dict(
        mod="lydian", kok=64, bpm=96, olcu=18, dosya="market_icecek.ogg",
        ilerleme=[0, 4, 1, 4, 0, 5, 1, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=2600.0, arp_yogun=2, ezgi_ihtimal=0.48,
                  arp_parlak=0.55, ton=4200.0),
        aciklama="Lidyen — artık dörtlü, kabarcıklı merak. İçecek tezgâhı.",
    ),
    "bibo-market/senlik": dict(
        mod="mixolydian", kok=59, bpm=108, olcu=20, dosya="market_senlik.ogg",
        ilerleme=[0, 5, 4, 5, 0, 3, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="tel", perk="def"),
        renk=dict(kesim=2200.0, arp_yogun=3, ezgi_ihtimal=0.66,
                  arp_parlak=0.50, ton=3400.0),
        aciklama="Şenlik — yoğun arp, sık ezgi. Davul kalabalığı.",
    ),
    "bibo-market/izgara": dict(
        mod="dorian", kok=55, bpm=80, olcu=16, dosya="market_izgara.ogg",
        ilerleme=[0, 3, 6, 3, 0, 4, 6, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="tel", perk="def"),
        renk=dict(kesim=1200.0, arp_yogun=1, ezgi_ihtimal=0.30,
                  arp_parlak=0.22, ton=2200.0),
        aciklama="Dorian — minör ama parlak altılı: dumanlı sıcaklık.",
    ),

    "bibo-market/manav": dict(
        mod="major", kok=62, bpm=90, olcu=16, dosya="market_manav.ogg",
        ilerleme=[0, 4, 5, 4, 0, 3, 5, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="def"),
        renk=dict(kesim=2400.0, arp_yogun=2, ezgi_ihtimal=0.44,
                  arp_parlak=0.42, ton=3400.0),
        aciklama="Manav — parlak major, taze. Eski dosya üçüncü taraf mp3'tü.",
    ),

    "bibo-market/deniz": dict(
        mod="dorian", kok=59, bpm=86, olcu=16, dosya="market_deniz.ogg",
        ilerleme=[0, 5, 3, 5, 0, 1, 3, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="def"),
        renk=dict(kesim=2000.0, arp_yogun=1, ezgi_ihtimal=0.36,
                  arp_parlak=0.44, ton=3200.0),
        aciklama="Deniz & Asya — dorian, açık tını; tuzlu hava. "
                 "Eski dosya CC0 ödünçtü.",
    ),
    "bibo-market/firin": dict(
        mod="major", kok=55, bpm=78, olcu=14, dosya="market_firin.ogg",
        ilerleme=[0, 3, 4, 0, 5, 3, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="tel", perk="def"),
        renk=dict(kesim=1250.0, arp_yogun=1, ezgi_ihtimal=0.26,
                  arp_parlak=0.24, ton=2100.0),
        aciklama="Fırın — yavaş major, boğuk; hamur ve sıcak taş. "
                 "Eski dosya CC0 ödünçtü.",
    ),

    # ── bibo-bash — Blip City · yıkım, kaos, komedi ──────────────────────
    # Aile: testere bas + FM çan, kick. Hızlı, parlak, yüzsüz değil.
    "bibo-bash/tema": dict(
        mod="mixolydian", kok=50, bpm=124, olcu=24, dosya="bash_theme.ogg",
        ilerleme=[0, 6, 4, 0, 5, 6, 4, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=2400.0, arp_yogun=3, ezgi_ihtimal=0.58,
                  arp_parlak=0.60, ton=4400.0),
        aciklama="Miksolidyen, 124 BPM — koşturan neşe. Eski: 'Run Amok'.",
    ),
    "bibo-bash/menu": dict(
        mod="dorian", kok=50, bpm=108, olcu=20, dosya="bash_menu.ogg",
        ilerleme=[0, 3, 4, 0, 6, 3, 4, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=1900.0, arp_yogun=2, ezgi_ihtimal=0.38,
                  arp_parlak=0.48, ton=3600.0),
        aciklama="Dorian — bekleyiş, henüz patlamamış kaos. Eski: 'Amazing Plan'.",
    ),
    "bibo-bash/boss": dict(
        mod="phrygian", kok=43, bpm=132, olcu=24, dosya="bash_boss.ogg",
        ilerleme=[0, 1, 0, 6, 0, 1, 5, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=1100.0, arp_yogun=3, ezgi_ihtimal=0.44,
                  arp_parlak=0.70, ton=5200.0),
        aciklama="Frigyen, 132 BPM, boğuk bas + tiz çan — tehdit. Eski: 'Volitile Reaction'.",
    ),
    # Bölge karakterleri `audio_director.gd:12-14` künyesinde YAZILI:
    #   1 günbatımı-parti · 2 bulutlu-çarşı · 3 gece-neon
    # İlk denememde adları numaraladım ve karakterler kaydı (gece-neon'a
    # lidyen parlaklık düşüyordu). Ad karakteri taşırsa eşleşme kaymaz.
    "bibo-bash/parti": dict(
        mod="major", kok=55, bpm=116, olcu=22, dosya="bash_bolge_parti.ogg",
        ilerleme=[0, 4, 5, 4, 0, 3, 5, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=2800.0, arp_yogun=2, ezgi_ihtimal=0.52,
                  arp_parlak=0.58, ton=4600.0),
        aciklama="Günbatımı-parti — açık major, parlak. Eski: 'Monkeys Spinning Monkeys'.",
    ),
    "bibo-bash/carsi": dict(
        mod="dorian", kok=50, bpm=110, olcu=20, dosya="bash_bolge_carsi.ogg",
        ilerleme=[0, 5, 3, 5, 0, 6, 3, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=1500.0, arp_yogun=2, ezgi_ihtimal=0.40,
                  arp_parlak=0.40, ton=2800.0),
        aciklama="Bulutlu-çarşı — dorian, boğuk ton; üstü kapalı pazar yeri. "
                 "Eski: 'Fluffing a Duck'.",
    ),
    "bibo-bash/gece": dict(
        mod="phrygian", kok=46, bpm=126, olcu=24, dosya="bash_bolge_gece.ogg",
        ilerleme=[0, 1, 6, 1, 0, 5, 6, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        # NEON = KOYU ARMONİ + PARLAK TINI. Mod frigyen (karanlık), ton 5200
        # (tiz çan). İkisini birden vermeyen bir parça "gece" değil yalnız
        # "yavaş" ya da yalnız "cırtlak" duyulur.
        renk=dict(kesim=1400.0, arp_yogun=3, ezgi_ihtimal=0.52,
                  arp_parlak=0.68, ton=5200.0),
        aciklama="Gece-neon — frigyen karanlık armoni, tiz tını. "
                 "Eski: 'Sneaky Snitch'.",
    ),

    # ── bibo-dash — altın saat koşusu · hız, ufuk ────────────────────────
    "bibo-dash/tema": dict(
        mod="lydian", kok=57, bpm=120, olcu=24, dosya="dash_theme.ogg",
        ilerleme=[0, 4, 1, 4, 0, 5, 1, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=2700.0, arp_yogun=3, ezgi_ihtimal=0.50,
                  arp_parlak=0.62, ton=4800.0),
        aciklama="Lidyen, 120 BPM — ileri bakan, gün batımı koşusu.",
    ),
    "bibo-dash/menu": dict(
        mod="major", kok=60, bpm=100, olcu=20, dosya="dash_menu.ogg",
        ilerleme=[0, 5, 3, 4, 0, 5, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="kick"),
        renk=dict(kesim=2200.0, arp_yogun=2, ezgi_ihtimal=0.34,
                  arp_parlak=0.44, ton=4000.0),
        aciklama="Major, sakin — başlamadan önceki an.",
    ),
    "bibo-dash/fever": dict(
        mod="mixolydian", kok=62, bpm=144, olcu=28, dosya="dash_fever.ogg",
        ilerleme=[0, 6, 5, 6, 0, 4, 5, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=3200.0, arp_yogun=3, ezgi_ihtimal=0.72,
                  arp_parlak=0.72, ton=5600.0),
        aciklama="144 BPM, yoğun arp — ateş modu, nefes yok.",
    ),

    # ── bibo-tumble — paçoz parkur · komedi, düşüş ───────────────────────
    "bibo-tumble/tema": dict(
        mod="mixolydian", kok=55, bpm=112, olcu=22, dosya="tumble_theme.ogg",
        ilerleme=[0, 4, 6, 4, 0, 3, 6, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="kick"),
        renk=dict(kesim=2500.0, arp_yogun=2, ezgi_ihtimal=0.56,
                  arp_parlak=0.56, ton=4400.0),
        aciklama="Miksolidyen — neşeli ama yumuşak; düşmek burada komik.",
    ),
    "bibo-tumble/menu": dict(
        mod="lydian", kok=60, bpm=96, olcu=18, dosya="tumble_menu.ogg",
        ilerleme=[0, 1, 4, 1, 0, 5, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="kick"),
        renk=dict(kesim=2400.0, arp_yogun=2, ezgi_ihtimal=0.36,
                  arp_parlak=0.46, ton=4200.0),
        aciklama="Lidyen, yavaş — meraklı bekleyiş.",
    ),

    "bibo-tumble/site": dict(
        mod="dorian", kok=52, bpm=104, olcu=20, dosya="tumble_site.ogg",
        ilerleme=[0, 3, 6, 3, 0, 5, 6, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=1700.0, arp_yogun=2, ezgi_ihtimal=0.44,
                  arp_parlak=0.50, ton=3600.0),
        aciklama="Şantiye — dorian, metalik; düşmenin en çok yakıştığı yer.",
    ),
    "bibo-tumble/sky": dict(
        mod="lydian", kok=64, bpm=92, olcu=18, dosya="tumble_sky.ogg",
        ilerleme=[0, 1, 4, 1, 0, 4, 5, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="kick"),
        renk=dict(kesim=3000.0, arp_yogun=2, ezgi_ihtimal=0.40,
                  arp_parlak=0.60, ton=4600.0),
        aciklama="Gökyüzü — lidyen ve tiz; yerden kopmuş his.",
    ),
    "bibo-tumble/night": dict(
        mod="aeolian", kok=48, bpm=100, olcu=18, dosya="tumble_night.ogg",
        ilerleme=[0, 6, 3, 6, 0, 5, 3, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=1300.0, arp_yogun=1, ezgi_ihtimal=0.32,
                  arp_parlak=0.38, ton=3000.0),
        aciklama="Gece — doğal minör, seyrek; aynı parkur, başka saat.",
    ),

    # ── card-royale — kart salonu · yeşil çuha, ağırbaşlı ────────────────
    # Aile: yavaş, telli, kick yerine seyrek vuruş; salon sessizliği.
    "card-royale/solitaire": dict(
        mod="dorian", kok=53, bpm=76, olcu=14, dosya="cr_solitaire.ogg",
        ilerleme=[0, 3, 5, 3, 0, 4, 5, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="tel", perk="def"),
        renk=dict(kesim=1300.0, arp_yogun=1, ezgi_ihtimal=0.26,
                  arp_parlak=0.28, ton=2400.0),
        aciklama="Dorian, 76 BPM — tek başına, acelesiz. Saatlerce dinlenir.",
    ),
    "card-royale/casual": dict(
        mod="major", kok=57, bpm=88, olcu=16, dosya="cr_casual.ogg",
        ilerleme=[0, 5, 3, 4, 0, 5, 4, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="fm", perk="def"),
        renk=dict(kesim=1800.0, arp_yogun=2, ezgi_ihtimal=0.38,
                  arp_parlak=0.36, ton=3000.0),
        aciklama="Major — hafif, sosyal masa.",
    ),
    "card-royale/strategy": dict(
        mod="aeolian", kok=50, bpm=72, olcu=14, dosya="cr_strategy.ogg",
        ilerleme=[0, 6, 3, 6, 0, 5, 3, 0],
        kadro=dict(bas="sub", akor="tel", ezgi="tel", perk="def"),
        renk=dict(kesim=1100.0, arp_yogun=1, ezgi_ihtimal=0.22,
                  arp_parlak=0.24, ton=2200.0),
        aciklama="Doğal minör, 72 BPM — düşünme süresi. Dikkat dağıtmaz.",
    ),
    "card-royale/battle": dict(
        mod="phrygian", kok=48, bpm=104, olcu=20, dosya="cr_battle.ogg",
        ilerleme=[0, 1, 5, 1, 0, 6, 5, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=1500.0, arp_yogun=2, ezgi_ihtimal=0.46,
                  arp_parlak=0.54, ton=3800.0),
        aciklama="Frigyen — kart savaşı; salonun tek gergin odası.",
    ),

    # ── aurora-2048 — neon bulmaca · sakin, soğuk ────────────────────────
    "aurora-2048/ambiyans": dict(
        mod="lydian", kok=52, bpm=64, olcu=12, dosya="aurora_ambient_loop.ogg",
        ilerleme=[0, 4, 1, 4, 0, 5, 1, 0],
        kadro=dict(bas="sub", akor="sub", ezgi="fm", perk="kick"),
        renk=dict(kesim=900.0, arp_yogun=1, ezgi_ihtimal=0.18,
                  arp_parlak=0.40, ton=3200.0),
        aciklama="Lidyen, 64 BPM, çok seyrek — bulmaca düşündürür, müzik susar.",
    ),
}


def _triad(mod: str, derece: int) -> list[int]:
    return [derece, derece + 2, derece + 4]


def _yakin_baglama(onceki: list[int] | None, akor: list[int]) -> list[int]:
    """Voice leading: akoru, bir öncekine EN YAKIN çevrime döndür.

    Neden: akorları hep kök konumda çalmak "bilgisayar dizdi" gibi duyulur;
    sesler sıçrar. İnsan besteci en yakın sese bağlar.
    """
    if onceki is None:
        return akor
    en_iyi, en_iyi_maliyet = akor, 1e9
    for kaydir in (-7, 0, 7):
        for d in range(3):
            aday = [akor[(d + i) % 3] + (7 if (d + i) >= 3 else 0) + kaydir
                    for i in range(3)]
            maliyet = sum(abs(a - b) for a, b in zip(sorted(aday), sorted(onceki)))
            if maliyet < en_iyi_maliyet:
                en_iyi, en_iyi_maliyet = aday, maliyet
    return en_iyi


def _yaz(hedef: np.ndarray, parca: np.ndarray, konum: int, kazanc: float) -> None:
    son = min(hedef.size, konum + parca.size)
    if son <= konum:
        return
    hedef[konum:son] += parca[:son - konum] * kazanc


def besteci(ad: str) -> tuple[np.ndarray, dict]:
    k = KIMLIKLER[ad]
    mod, kok, bpm, olcu = k["mod"], k["kok"], k["bpm"], k["olcu"]
    kadro, renk = k["kadro"], k["renk"]
    vurus = 60.0 / bpm
    n_olcu = int(SR * vurus * 4)
    n = n_olcu * olcu
    # ── DÖNGÜ DİKİŞİ: BİR ÖLÇÜ FAZLA TAMPON ───────────────────────────────
    # İlk denemede baş ile sonu ÇAPRAZ SOLDURDUM; ölçüm dikişi 0.29 verdi
    # (eşik 0.05). Sebep: çapraz solma müzikal içeriği de siliyor ve iki uç
    # farklı gürlükte kalıyor.
    # Doğrusu: parçayı tam ölçü sayısına yaz, ama tamponu BİR ÖLÇÜ uzun tut;
    # son notaların çınlaması o fazlalığa taşar. Sonra fazlalık BAŞA SARILIR
    # (toplanır) ve tampon tam ölçüye kırpılır. Böylece hem ölçü hizası
    # bozulmaz hem çınlama döngünün başında devam eder — dikiş duyulmaz.
    mix = np.zeros(n + n_olcu)
    # ── TOHUM `hash()` OLAMAZ: ÜRETİM TEKRARLANAMIYORDU ───────────────────
    #
    # Python'da `hash(str)` süreç başına TUZLANIR (PYTHONHASHSEED). Ölçüldü
    # (2026-11-08): aynı ad iki ayrı koşuda 106530274 ve 1923311005 verdi.
    # Yani bu araç her çalıştırıldığında BAŞKA bir parça üretiyordu — depo
    # kendi varlığını yeniden üretemiyor, bir parça için yazılan ölçüm de
    # diskteki dosyaya ait olmuyordu. Sessiz ve pahalı bir kusur: çıktı
    # "çalışıyor" göründüğü için kimse sormaz.
    #
    # `crc32` sürümden ve süreçten bağımsız. Artık ad → parça birebir.
    rng = np.random.default_rng(zlib.crc32(ad.encode("utf-8")))

    onceki: list[int] | None = None
    for m in range(olcu):
        d = k["ilerleme"][m % len(k["ilerleme"])]
        akor = _yakin_baglama(onceki, _triad(mod, d))
        onceki = akor
        bas_i = m * n_olcu

        # ── BAS: kök + beşli, ölçünün 1. ve 3. vuruşunda
        for v, der in ((0, d - 7), (2, d - 7 + 4)):
            f = nota(kok, mod, der)
            uz = int(SR * vurus * 1.6)
            s = subtraktif(f, uz, renk["kesim"] * 0.5, 120.0, "saw", 0.25)
            _yaz(mix, s * zarf(uz, 0.01, 0.25, 0.55, 0.45), bas_i + int(SR * vurus * v), 0.50)

        # ── AKOR YASTIĞI: ölçü boyunca, yumuşak
        for der in akor:
            f = nota(kok, mod, der)
            uz = int(n_olcu * 0.96)
            if kadro["akor"] == "tel":
                s = tel(f, uz, 0.9975, 0.35)
            else:
                s = subtraktif(f, uz, renk["kesim"], renk["kesim"] * 0.35, "saw", 0.2)
            _yaz(mix, s * zarf(uz, 0.12, 0.3, 0.45, 0.4), bas_i, 0.16)

        # ── ARP: akor seslerinde döner, ölçüyü canlı tutar
        adim = 8 * renk["arp_yogun"]
        for i in range(adim):
            if rng.random() > 0.72:
                continue
            der = akor[i % 3] + (7 if (i // 3) % 2 else 0)
            f = nota(kok, mod, der)
            uz = int(SR * vurus * 0.45)
            s = (tel(f, uz, 0.992, renk.get("arp_parlak", 0.5))
                 if kadro["ezgi"] == "tel" else fm_can(f, uz))
            _yaz(mix, s * zarf(uz, 0.01, 0.4, 0.2, 0.55),
                 bas_i + int(i * n_olcu / adim), 0.13)

        # ── EZGİ: seyrek, moddan çıkmaz; her ölçüde çalmaz (nefes)
        if rng.random() < renk["ezgi_ihtimal"]:
            for i, der in enumerate(rng.choice([d, d + 2, d + 4, d + 6], size=3)):
                f = nota(kok, mod, int(der) + 7)
                uz = int(SR * vurus * 0.8)
                s = tel(f, uz, 0.996, 0.5) if kadro["ezgi"] == "tel" else fm_can(f, uz, 1.5, 2.0)
                _yaz(mix, s * zarf(uz, 0.02, 0.3, 0.35, 0.5),
                     bas_i + int(SR * vurus * (1 + i * 0.75)), 0.20)

        # ── VURMALI
        #
        # ⚠ `perk="yok"` SEÇENEĞİ BİR TASARIM GEREĞİ (2026-11-12, sudoku).
        # Mantık bulmacası oyuncusu yarım saat tek ekrana bakıyor ve her
        # vuruş dikkati çeker. Vurmalıyı kısmak yetmez — düzenli bir nabız
        # varsa kulak onu takip eder. Bu yüzden tamamen kaldırılabiliyor.
        # `perk_kazanc` ise var olan vurmalıyı ölçekler (salon için 0,35).
        perk_k = renk.get("perk_kazanc", 1.0)
        for v in range(4):
            if kadro["perk"] == "yok" or perk_k <= 0.0:
                break
            if kadro["perk"] == "def":
                tur = "def" if v in (0, 2) else "hat"
                g = 0.30 if v in (0, 2) else 0.10
            else:
                tur = "kick" if v in (0, 2) else "hat"
                g = 0.34 if v in (0, 2) else 0.08
            uz = int(SR * 0.22)
            _yaz(mix, vurmali(uz, tur), bas_i + int(SR * vurus * v), g * perk_k)

    # Fazlalığı başa sar, tam ölçüye kırp.
    kuyruk = mix[n:].copy()
    mix = mix[:n].copy()
    mix[:kuyruk.size] += kuyruk

    # ── BİTİŞ TONU ────────────────────────────────────────────────────────
    # Tek bir alçak geçiren, bütün kadroyu aynı odaya koyar. Onsuz çalgılar
    # farklı kayıtlardan alınmış gibi duruyor (Karplus tiz, testere boğuk).
    ton = renk.get("ton", 0.0)
    if ton > 0.0:
        mix = _tek_kutuplu(mix, np.full(mix.size, ton))

    tepe = float(np.max(np.abs(mix))) or 1.0
    mix = np.tanh(mix / tepe * 1.35) * 0.82          # yumuşak sınırlayıcı
    return mix.astype(np.float32), k


# ── ÖLÇÜM ──────────────────────────────────────────────────────────────────
#
# Bu aracı yazan sesi DİNLEYEMEZ. O yüzden dinlemeden anlaşılabilecek her şey
# burada sayıyla denetlenir. Müzikal yargı sahibinindir.
def olc(x: np.ndarray, bpm: float) -> dict:
    tepe = float(np.max(np.abs(x)))
    rms = float(np.sqrt(np.mean(x ** 2)))
    kirpik = int(np.sum(np.abs(x) > 0.999))
    # spektral ağırlık merkezi — "boğuk mu parlak mı"
    pen = np.abs(np.fft.rfft(x * np.hanning(x.size)))
    frek = np.fft.rfftfreq(x.size, 1.0 / SR)
    merkez = float((pen * frek).sum() / max(pen.sum(), 1e-9))
    # ── DÖNGÜ DİKİŞİ NASIL ÖLÇÜLÜR ────────────────────────────────────
    # İlk sürüm baş ve son 50 ms'in ORTALAMA GENLİĞİNİ karşılaştırıyordu. O
    # yanlış soru: müzik doğal olarak bir yerde gür bir yerde seyrek olur ve
    # ölçü sürekli kırmızı yanar. Duyulan şey ortalama fark değil, sarma
    # noktasındaki DALGA SÜREKSİZLİĞİ — yani "tık" sesi. Son örnekten ilk
    # örneğe sıçrama, parçanın RMS'ine oranlanarak ölçülür.
    sicrama = float(abs(float(x[0]) - float(x[-1])))
    dikis = sicrama / max(float(np.sqrt(np.mean(x ** 2))), 1e-9)
    # sessizlik oranı — çok boşluk varsa parça "yok" gibi duyulur
    pencere = int(SR * 0.1)
    kareler = [np.sqrt(np.mean(x[i:i + pencere] ** 2))
               for i in range(0, x.size - pencere, pencere)]
    sessiz = float(np.mean([1.0 if r < rms * 0.18 else 0.0 for r in kareler]))
    return dict(sure=x.size / SR, tepe=tepe, rms=rms, kirpik=kirpik,
                merkez=merkez, dikis=dikis, sessiz=sessiz)


def rapor(ad: str, m: dict) -> list[str]:
    uyari = []
    if m["kirpik"] > 0:
        uyari.append(f"{m['kirpik']} örnek KIRPILIYOR")
    if m["tepe"] > 0.95:
        uyari.append(f"tepe {m['tepe']:.2f} — fazla sıcak")
    if m["rms"] < 0.04:
        uyari.append(f"RMS {m['rms']:.3f} — çok kısık")
    if m["merkez"] < 250.0:
        uyari.append(f"ağırlık merkezi {m['merkez']:.0f} Hz — boğuk")
    if m["merkez"] > 4200.0:
        uyari.append(f"ağırlık merkezi {m['merkez']:.0f} Hz — tiz/cırtlak")
    # RMS'in yarısını aşan bir sıçrama sarma noktasında "tık" olarak duyulur.
    if m["dikis"] > 0.5:
        uyari.append(f"döngü sıçraması RMS'in {m['dikis']:.2f} katı — tık duyulur")
    if m["sessiz"] > 0.35:
        uyari.append(f"sessiz oran %{m['sessiz']*100:.0f} — seyrek")
    return uyari


def kaydet(x: np.ndarray, yol: pathlib.Path) -> pathlib.Path:
    """Ogg Vorbis yaz — libsndfile ile, ffmpeg'e bağlanmadan.

    ── NEDEN ffmpeg DEĞİL ─────────────────────────────────────────────────
    Bu makinedeki ffmpeg derlemesinde **libvorbis yok**; yalnız deneysel
    yerel `vorbis` kodlayıcısı var ve o da paket üretmeden düşüyor
    (`Terminating thread with return code -22`). Godot Ogg **Vorbis** ister,
    Opus'u içe aktarmaz — yani Opus'a kaçmak çözüm değil.

    İlk teşhisim yanlıştı: hatayı `/Volumes/ZA`'ya yazamama sanıp geçici
    dizine kodlamayı denedim, orada da düştü. Hatayı SUSTURMUŞ olmam
    (`-loglevel error`) yanlış teşhisi kolaylaştırdı — çıkış kodu 8 tek
    başına sebebi söylemiyor.

    `soundfile` (libsndfile) Vorbis'i doğrudan yazıyor ve harici birime de
    yazabiliyor. Bağımlılık azaldı, teşhis netleşti.
    """
    import soundfile as sf                      # yalnız yazarken gerekir
    yol.parent.mkdir(parents=True, exist_ok=True)
    sf.write(str(yol), np.clip(x, -1.0, 1.0).astype("float32"), SR,
             format="OGG", subtype="VORBIS")
    return yol


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--oyun", default="")
    ap.add_argument("--hepsi", action="store_true")
    ap.add_argument("--olc", action="store_true", help="üret ve ölç, dosyaya yazma")
    ap.add_argument("--cikti", default="", help="tek dosya yolu (varsayılan: oyunun müzik klasörü)")
    a = ap.parse_args()

    # ── `--oyun X` ARTIK AİLE SEÇER ──────────────────────────────────────
    # Anahtarlar "oyun/parça" biçiminde (bkz. KIMLIKLER künyesi). `--oyun
    # bibo-market` o oyunun BÜTÜN parçalarını üretir; tek parça istenirse
    # tam anahtar verilir (`--oyun bibo-market/senlik`).
    if a.hepsi:
        hedefler = sorted(KIMLIKLER)
    elif a.oyun:
        hedefler = ([a.oyun] if a.oyun in KIMLIKLER
                    else sorted(k for k in KIMLIKLER
                                if k.split("/")[0] == a.oyun))
    else:
        hedefler = []
    if not hedefler:
        print("[müzik] --oyun <ad> ya da --hepsi gerekli. Tanımlı: "
              + ", ".join(sorted(KIMLIKLER)))
        return 2

    kusur = 0
    for ad in hedefler:
        if ad not in KIMLIKLER:
            print(f"[müzik] {ad} için kimlik tanımlı değil")
            kusur += 1
            continue
        x, k = besteci(ad)
        m = olc(x, k["bpm"])
        uyari = rapor(ad, m)
        print(f"\n[müzik] {ad} — {k['mod']} · {k['bpm']} BPM · {k['olcu']} ölçü")
        print(f"        {k['aciklama']}")
        print(f"        süre {m['sure']:.1f} sn · tepe {m['tepe']:.2f} · RMS {m['rms']:.3f}"
              f" · merkez {m['merkez']:.0f} Hz · dikiş {m['dikis']:.4f}"
              f" · sessiz %{m['sessiz']*100:.0f}")
        for u in uyari:
            print(f"        ⚠ {u}")
        if not uyari:
            print("        ✓ ölçülebilir kusur yok (müzikal yargı dinleyende)")
        if a.olc:
            continue
        # Çıktı adı kimlikteki `dosya` alanından; yoksa eski davranış.
        oyun_ad = ad.split("/")[0]
        varsayilan_ad = k.get("dosya") or f"{oyun_ad.split('-')[0]}_tema.ogg"
        yol = (pathlib.Path(a.cikti) if a.cikti
               else KOK / "games" / oyun_ad / "assets" / "audio" / "music"
               / varsayilan_ad)
        kaydet(x, yol)
        print(f"        -> {yol.relative_to(KOK) if yol.is_relative_to(KOK) else yol}")
    return 1 if kusur else 0


if __name__ == "__main__":
    sys.exit(main())

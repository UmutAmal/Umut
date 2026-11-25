#!/usr/bin/env python3
"""Umuty — MAĞAZA EKRAN GÖRÜNTÜSÜ ÜRETİCİSİ (gerçek oynanıştan, çok anlı).

NEDEN VAR: mağaza görüntüleri elle alınmıştı ve ESKİYORDU. bibo-dash'inkiler
2 Temmuz'dan kalmaydı — 1 Ağustos'taki insan-karakter geçişinden ÖNCE. Yani
mağaza, oyunda artık bulunmayan bir karakteri gösteriyordu; üstelik o eski
karakter bozuk bir blok yığını gibi görünüyordu ve HUD metni sağdan kesikti.
Bir mağaza görüntüsü oyunun vaadi olduğu için bu doğrudan indirmeye zarar verir.

NEDEN `visual.py` YETMEZ: o araç oyun başına TEK kare (menü/açılış) yakalar —
görsel gerileme için doğru, mağaza için değil. Mağaza en az dört farklı AN
ister ve hepsi oyunun gerçekten oynandığı yerden gelmeli.

NASIL: `capture.shoot()` kare sayısıyla bekleyip deterministik tek kare alır.
Farklı `settle` değerleri oyunu farklı noktalara taşır (koşucu ilerler, dalga
başlar, taşlar dağılır) — böylece tek sahneden birbirinden farklı anlar çıkar.
Ek varlık, ek sahne, elle müdahale gerekmez.

BOYUT: Godot penceresi tasarım çözünürlüğünde yakalar (ör. 720×1280). Play'in
ALT SINIRI 320 px, ama ÖNERDİĞİ 1080 px kenar. Lanczos ile 1080'e çıkarılır;
düz vektör arayüzde bu görsel olarak temizdir. Alfa düzleştirilir — bazı
mağaza yükleyicileri alfalı PNG'yi reddediyor.

Kullanım:
    python3 tools/store/ekran.py --oyun bibo-dash
    python3 tools/store/ekran.py --hepsi
"""
from __future__ import annotations

import argparse
import pathlib
import shutil
import sys

from PIL import Image, ImageChops

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "qa"))
from capture import shoot  # noqa: E402

## Her oyun için (dosya_adı, settle_karesi). Kare sayıları oyunun ritmine göre
## seçildi: koşu oyunlarında geniş aralık (sahne hızla değişir), tahta
## oyunlarında dar (durum yavaş değişir, geç kareler aynı görüntüyü verir).
ANLAR = {
    # ARALIKLAR ÖLÇÜMLE GENİŞLETİLDİ: 430 ve 600 neredeyse aynı kareyi
    # veriyordu (%0,17 fark) — koşu belli bir noktadan sonra istatistiksel
    # olarak aynı görünüyor. Biyom sınırlarını aşacak kadar açıldı.
    "bibo-dash":    [("01-kosu", 90), ("02-bolge", 330), ("03-engel", 680),
                     ("04-hiz", 1100)],
    "bibo-bash":    [("01-arena", 90), ("02-yikim", 280), ("03-kalabalik", 470),
                     ("04-combo", 660)],
    "bibo-tumble":  [("01-parkur", 90), ("02-atlayis", 280), ("03-dusus", 470),
                     ("04-bitis", 660)],
    "bibo-market":  [("01-dukkan", 90), ("02-tezgah", 260), ("03-musteri", 430),
                     ("04-gun", 600)],
    "night-hunt":   [("01-dalga", 90), ("02-avlanma", 280), ("03-gece", 470),
                     ("04-patlama", 660)],
    "okey-classic": [("01-masa", 90), ("02-el", 240), ("03-gosterge", 390),
                     ("04-per", 540)],
    "aurora-2048":  [("01-tahta", 90), ("02-birlesme", 240), ("03-ilerleme", 390),
                     ("04-hedef", 540)],
}

## Play'in önerdiği kısa kenar. Uzun kenar en/boy oranı korunarak hesaplanır.
KISA_KENAR = 1080

## İki kare arasındaki ORTALAMA piksel farkı bunun altındaysa "aynı görüntü"
## sayılır. %1 düşük görünebilir ama ölçülen gerçek değerler ayırt edici:
## farklı anlar %8-15 veriyor, neredeyse aynı iki kare %0,17.
BENZER_ESIK = 0.01


def _yaz(kaynak: pathlib.Path, hedef: pathlib.Path) -> str:
    im = Image.open(kaynak)
    if im.mode == "RGBA":
        arka = Image.new("RGB", im.size, (0, 0, 0))
        arka.paste(im, mask=im.split()[3])
        im = arka
    else:
        im = im.convert("RGB")
    w, h = im.size
    if w <= h:
        yeni = (KISA_KENAR, round(h * KISA_KENAR / w))
    else:
        yeni = (round(w * KISA_KENAR / h), KISA_KENAR)
    im = im.resize(yeni, Image.LANCZOS)
    hedef.parent.mkdir(parents=True, exist_ok=True)
    im.save(hedef, "PNG", optimize=True)
    return "%dx%d" % yeni


def uret(oyun: str) -> int:
    anlar = ANLAR.get(oyun)
    if not anlar:
        print("  %s: an tanımı yok" % oyun)
        return 0
    hedef_dizin = KOK / "games" / oyun / "store" / "screenshots"
    # ESKİLERİ SİLMEDEN ÖNCE YEDEKLE: üretim yarıda kalırsa mağaza görüntüsüz
    # kalmasın. `magaza.py` en az dört görüntü şart koşuyor.
    yedek = KOK / ".qa-work" / "ss-yedek" / oyun
    if hedef_dizin.is_dir():
        yedek.mkdir(parents=True, exist_ok=True)
        for p in hedef_dizin.glob("*.png"):
            shutil.copy2(p, yedek / p.name)
    # ── HER AN AYRI DOSYAYA ──────────────────────────────────────────────
    # `shoot(..., out=None)` çıktıyı HER ÇAĞRIDA AYNI geçici yola yazıyor
    # (`<proje>__main__shot.png`). İlk sürüm dönüştürmeyi döngüden SONRA
    # yapıyordu; sonuçta o tek dosya — yani yalnız SON kare — dört kez
    # kopyalanıyordu. Dört "farklı an" birbirinin aynısıydı ve hiçbir şey
    # bunu söylemiyordu. Ayrı `out` yolu vermek kökten çözer.
    gecici = KOK / ".qa-work" / "ss-ham" / oyun
    gecici.mkdir(parents=True, exist_ok=True)
    uretilen = []
    for ad, settle in anlar:
        hedef_ham = gecici / ("%s.png" % ad)
        cikti = shoot(KOK / "games" / oyun, "", hedef_ham, settle)
        if cikti is None or not pathlib.Path(cikti).exists():
            print("  %s/%s: yakalanamadı" % (oyun, ad))
            continue
        uretilen.append((ad, pathlib.Path(cikti)))
    if len(uretilen) < 4:
        print("  %s: yalnız %d kare — ESKİLER KORUNDU" % (oyun, len(uretilen)))
        return 0

    # ── KARELER GERÇEKTEN FARKLI MI ──────────────────────────────────────
    # Bu aracın TEK işi "farklı anlar" üretmek. Dört aynı kare üretip
    # "4 görüntü üretildi" demek, sayıyı doğru söyleyip işi yapmamaktır —
    # ve ilk sürüm tam olarak bunu yaptı. Denetim burada duruyor ki bir
    # daha SESSİZCE olmasın. Eşik düşük tutuldu: menü ekranı gibi az
    # değişen sahnelerde bile farkın sıfır OLMAMASI beklenir.
    # BİREBİR AYNILIK YETMEZ, "NEREDEYSE AYNI" DA KUSURDUR. İlk denetim
    # `getbbox() is None` ile yalnız BİT DÜZEYİNDE aynı kareleri yakalıyordu;
    # ölçüldüğünde iki kare arasındaki fark %0,17 çıktı — teknik olarak
    # "farklı", mağaza sayfasında ise aynı görüntü. Ölçüt görünür fark olmalı.
    kareler = [Image.open(k).convert("RGB") for _, k in uretilen]
    ayni: list[str] = []
    for i in range(len(kareler)):
        for j in range(i + 1, len(kareler)):
            d = ImageChops.difference(kareler[i], kareler[j])
            veri = list(d.getdata())
            ort = sum(sum(px) for px in veri) / (len(veri) * 3 * 255)
            if ort < BENZER_ESIK:
                ayni.append("%s ≈ %s (%%%.2f)"
                            % (uretilen[i][0], uretilen[j][0], ort * 100))
    if ayni:
        print("  %s: KARELER AYNI (%s) — ESKİLER KORUNDU"
              % (oyun, ", ".join(ayni[:3])))
        print("       `settle` değerleri sahneyi ilerletmiyor olabilir;")
        print("       durağan sahnelerde farklı an üretilemez.")
        return 0
    for p in hedef_dizin.glob("*.png"):
        p.unlink()
    for p in hedef_dizin.glob("*.png.import"):
        p.unlink()
    for ad, kaynak in uretilen:
        boy = _yaz(kaynak, hedef_dizin / ("%s.png" % ad))
        print("  %-14s %-14s %s" % (oyun, ad, boy))
    return len(uretilen)


def main() -> int:
    ap = argparse.ArgumentParser(description="Mağaza ekran görüntüsü üreticisi")
    ap.add_argument("--oyun", default="")
    ap.add_argument("--hepsi", action="store_true")
    a = ap.parse_args()
    hedefler = list(ANLAR) if a.hepsi else ([a.oyun] if a.oyun else [])
    if not hedefler:
        ap.print_help()
        return 2
    toplam = 0
    for g in hedefler:
        toplam += uret(g)
    print("[ekran] %d görüntü üretildi" % toplam)
    return 0


if __name__ == "__main__":
    sys.exit(main())

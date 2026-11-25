#!/usr/bin/env python3
"""DOKU REFERANSI KAPISI — glb'nin aradığı doku dosyası diskte var mı?

NEDEN VAR
=========
2026-10-21'de ölçüldü: 2.434 glb'nin **1.290'ı** (%53) `Textures/colormap.png`
dosyasına göreli URI ile başvuruyordu ve o dosya klasörde YOKTU. Godot dokuyu
bulamayınca modeli renksiz çiziyor. bibo-market'te ürünlerin %96'sı gri
bloblar hâlindeydi — 24 birleşme zincirinin 21'inde tek renkli model yoktu.

33 test ve 17 kapı yeşildi, çünkü **hiçbiri bu soruyu sormuyordu.**
Oynatma turunda "dokuz üründen birini bile tanıyamadım" diye yazmıştım ve
sebebini arka plan kontrastı sanmıştım. Gerçek sebep buydu.

Kök neden: `tools/assets/fetch.py` bir sürümünde yalnız `.glb` alıp doku
PNG'lerini atmıştı. Araç sonradan düzeltildi ama o filtreyle indirilmiş
paketler yeniden çekilmedi. Bu kapı o boşluğu kapatır.

NE DENETLER
===========
Her `.glb` dosyasının glTF JSON yığınındaki `images[]` dizisinde `uri` alanı
olan her görüntü için, URI'nin işaret ettiği dosya glb'nin yanında var mı.
Gömülü (bufferView) görüntüler ve hiç görüntüsü olmayan modeller (vertex rengi
kullananlar — ör. Kenney racing-kit, Quaternius Humans) kapsam dışıdır.

KARŞI SINAMA
============
    python3 tools/qa/doku.py --karsi-sinama
Geçici olarak bir atlası yeniden adlandırır, kapının KIRMIZI döndüğünü
doğrular, sonra geri alır. Kapı yeşil kalırsa kapının kendisi bozuktur.

KULLANIM
========
    python3 tools/qa/doku.py                # tüm oyunlar
    python3 tools/qa/doku.py bibo-market    # tek oyun
    python3 tools/qa/doku.py --karsi-sinama
Çıkış kodu: 0 = temiz, 1 = eksik doku var.
"""
from __future__ import annotations

import json
import pathlib
import struct
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
OYUNLAR = ["bibo-bash", "bibo-dash", "bibo-market", "bibo-tumble",
           "aurora-2048", "card-royale", "night-hunt", "okey-classic"]


def glb_json(p: pathlib.Path) -> dict | None:
    """GLB'nin JSON yığınını okur. Bozuk/eksik dosyada None döner."""
    try:
        ham = p.read_bytes()
        if len(ham) < 12:
            return None
        sihir, _ver, uzunluk = struct.unpack_from("<III", ham, 0)
        if sihir != 0x46546C67:
            return None
        off = 12
        while off + 8 <= min(uzunluk, len(ham)):
            cl, ct = struct.unpack_from("<II", ham, off)
            if ct == 0x4E4F534A:  # 'JSON'
                return json.loads(ham[off + 8:off + 8 + cl].decode("utf-8", "ignore"))
            off += 8 + cl
    except (OSError, struct.error, json.JSONDecodeError, UnicodeDecodeError):
        return None
    return None


def oyunu_tara(oyun: str) -> tuple[int, int, list[str]]:
    """(incelenen URI, eksik URI, hata satırları) döner."""
    kok = KOK / "games" / oyun / "assets"
    if not kok.is_dir():
        return 0, 0, []
    incelenen = eksik = 0
    hatalar: list[str] = []
    for g in sorted(kok.rglob("*.glb")):
        j = glb_json(g)
        if j is None:
            hatalar.append(f"OKUNAMADI  {g.relative_to(KOK)}")
            continue
        for im in j.get("images", []):
            uri = im.get("uri")
            if not uri or uri.startswith("data:"):
                continue  # gömülü — kapsam dışı
            incelenen += 1
            if not (g.parent / uri).exists():
                eksik += 1
                hatalar.append(f"EKSİK DOKU  {g.relative_to(KOK)}  ->  {uri}")
    return incelenen, eksik, hatalar


def karsi_sinama() -> int:
    """Bir atlası geçici gizle, kapının kırmızıya döndüğünü doğrula."""
    aday = None
    for oyun in OYUNLAR:
        for p in (KOK / "games" / oyun / "assets").rglob("colormap*.png"):
            aday = p
            break
        if aday:
            break
    if aday is None:
        print("karşı sınama ATLANDI — denenecek atlas bulunamadı")
        return 0
    oyun = aday.relative_to(KOK / "games").parts[0]
    _, once, _ = oyunu_tara(oyun)
    gecici = aday.with_suffix(".png.karsisinama")
    aday.rename(gecici)
    try:
        _, sonra, _ = oyunu_tara(oyun)
    finally:
        gecici.rename(aday)
    _, geri, _ = oyunu_tara(oyun)
    print(f"karşı sınama [{oyun}] {aday.name}: önce eksik={once} · "
          f"gizliyken eksik={sonra} · geri alınınca eksik={geri}")
    if sonra > once and geri == once:
        print("karşı sınama GEÇTİ — kapı kusuru gerçekten yakalıyor")
        return 0
    print("karşı sınama KALDI — KAPI BOZUK, güvenme")
    return 1


def main() -> int:
    arg = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "--karsi-sinama" in sys.argv:
        return karsi_sinama()
    hedef = arg or OYUNLAR
    toplam_i = toplam_e = 0
    tum_hata: list[str] = []
    print(f"{'oyun':<16}{'URI doku':>10}{'eksik':>8}  durum")
    for oyun in hedef:
        i, e, h = oyunu_tara(oyun)
        toplam_i += i
        toplam_e += e
        tum_hata += h
        durum = "TEMİZ" if e == 0 and not any("OKUNAMADI" in x for x in h) else "KIRMIZI"
        print(f"{oyun:<16}{i:>10}{e:>8}  {durum}")
    if tum_hata:
        print()
        for h in tum_hata[:40]:
            print("  " + h)
        if len(tum_hata) > 40:
            print(f"  … ve {len(tum_hata) - 40} tane daha")
    print(f"\nTOPLAM incelenen URI={toplam_i}  eksik={toplam_e}")
    return 1 if toplam_e or tum_hata else 0


if __name__ == "__main__":
    raise SystemExit(main())

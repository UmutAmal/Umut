"""GDScript modeli ile Python kapı modelinin AYNI sayıları ürettiğini
kanıtlayacak referans. Sapma SIFIR, faz seçimi deterministik: her katta
24 örnek arasından alt katın merkezine en yakını (nişancı politikası).
Böylece kule devrilmez ve karşılaştırma uzun sürer."""
import sys, math, random
sys.path.insert(0, "/Volumes/ZA/Umuty/tools/qa")
import denge_kule as M

M.DOKUNMA_SAPMASI = 0.0
rng = random.Random(12345)
k = M.Kule("kat_islevi", rng)
k.faz = 0.5
rows = []
for i in range(14):
    merkez = (k.sol + k.sag) / 2.0
    en_iyi, en_fark = None, 1e9
    for adim in range(24):
        faz = k.faz + adim * (math.tau / 24.0)
        x = math.sin(faz) * M.VINC_MENZIL
        f = abs(x - merkez)
        if f < en_fark:
            en_fark, en_iyi = f, faz
    islev = M.ISLEVLER[i % 3]
    sec = {"blok": {"ad": "normal", "genislik": M.TABAN_GENISLIK,
                    "hiz_carpan": 1.0}, "faz": en_iyi, "islev": islev}
    adim_i = round((en_iyi - k.faz) / (math.tau / 24.0))
    en = k.koy(sec)
    rows.append((adim_i, i % 3, en, k.sol, k.sag, k.alan, k.faz))
    if k.devrildi:
        print("DEVRİLDİ i=%d" % i); break

print("const ADIM := [%s]" % ", ".join(str(r[0]) for r in rows))
print("const ISLEV := [%s]" % ", ".join(str(r[1]) for r in rows))
print("const REF := [")
for r in rows:
    print("\t[%.9f, %.9f, %.9f, %.9f, %.9f]," % (r[2], r[3], r[4], r[5], r[6]))
print("]")
print("# son kat=%d alan=%.9f carpan=%.9f" % (k.kat, k.alan, k._islev_carpani()))

# Night Hunt

2B aktif ragdoll nişancı. Kurtadam ve vampir avı. **Vurduğun yer önemli.**

## Farkı ne

Tür örneklerinde düşman iki hâlde bulunur: "yürüyen sprite" ya da "ölü ragdoll".
Arası yoktur. Burada düşman **daima fizik gövdesidir**:

- yaşarken uzuvlara hedef açıya doğru tork uygulanır → ayakta durur, yürür
- vuruldukça tork katsayısı düşer → sendeler, tökezler, dizi bükülür
- ölünce katsayı 0 → saf ragdoll, ek kod yok

Sendeleme için ayrı animasyon yazılmaz; canın düşmesi torku düşürür ve fizik
gerisini kendi yapar. Bu, hasarın **görünür** olmasını sağlar.

## Ölçülmüş vaatler

Her tasarım iddiası bir testle bağlıdır (`tests/run_all.sh`).

| Vaat | Ölçüm | Sonuç |
|---|---|---|
| Düşman ayakta durur ve yürür | 10. dalgada 13 düşman | 13/13 ayakta, 107.5 px/s |
| Kafa dik durur (ters sarkaç) | ortalama kafa açısı | 1.3° (sınır 14°) |
| Bacağa isabet topallatır | vuruş öncesi/sonrası hız | 62.0 → 30.0 px/s (%52 düşüş) |
| Kafaya isabet 3× hasar | gövde/kafa hasar oranı | 3.00× |
| Hasar görünür olur | `LimbArt.damage` | 0.00 → 1.00 |
| Ölünce ragdoll'a geçer | gövde donu + uzuv dönmesi | donu kalkıyor, 8.0 rad |
| "En iyi silah" yoktur | üç mesafede etkin DPS | yakın→pompalı, orta→tabanca, uzak→tüfek |
| Dalga zorluğu artar | sayı / can / hız | 3.25× / 4.88× / 2.06× |
| Gece kurtadamı getirir | kurtadam oranı 1.→10. dalga | %0 → %100 |
| Varil zinciri çalışır | tek varil → kaç patlama | 3/3 |
| Patlama mesafeyle azalır | 20/80/140 px hasar | yakında 4.8–14× |
| Üç silah ayrı ses | bant profili uzaklığı | en yakın çift 0.629 (sınır 0.20) |

## Gece bir mekanik, dekor değil

`night` katsayısı dalga ile 0→1 yükselir ve şunların hepsini birden sürer:

- gökyüzü kararır, ay yükselir, pencereler yanar (oyuncu zorluğu **görür**)
- kurtadam oranı artar, düşmanlar hızlanır
- ortam sesi belirginleşir, dalga başında **uluma** duyulur
- dünya karartması artar → fenerin ışığı bilgi kanalı hâline gelir

Fener yalnız oyuncunun baktığı yönü aydınlatır; arkası karanlık kalır. Dönmek
bir **karar** olur. Düşman gözleri karanlıkta parlar — uzaktaki tehdit HUD
işaretiyle değil, dünyanın kendi bilgisiyle bulunur.

## Çalıştırma

```bash
godot --path games/night-hunt
```

## Testler

```bash
bash games/night-hunt/tests/run_all.sh
```

## Varlıklar

Tüm görseller **kodla çizilir** (sıfır resim dosyası). Tüm sesler
`scripts/generate_night_hunt_audio.py` ile **yordamsal üretilir** — dış kaynak
kullanılmadığı için lisans zinciri yoktur, tamamı bu projenin kendi ürünüdür.
Uygulama ikonu ve mağaza afişi de oyunun kendi çizim koduyla
(`tools/icon_render.gd`) render edilir; ikon ile oyun asla ayrışamaz.

## Hukuki sınır

Oyun mekanikleri korunmaz — tür örneklerinden esinlenmek serbesttir. Sanat
üslubu, isimler, sesler ve varlıklar **kopyalanmamıştır**; hepsi bu depoda
üretilmiştir. Bkz. `DESIGN.md` → "Hukuki sınır".

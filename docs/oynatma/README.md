# OYNATMA TURU — sekiz oyun, 2026-10-14/15

Sekiz oyunun sekizi de emülatörde **gerçek dokunuşla oynandı** ve kareler
tek tek **gözle** incelendi. Araç: `tools/qa/oyna.py` · protokol:
`docs/OYNATMA_TESTI.md`.

Koşul her raporda **D** — yani sahibi değil ben oynadım. Mekaniği ölçerim,
can sıkıntısını ölçemem; bu tur eğlence kapısını KAPATMAZ, mekanik yarısını
ölçer.

---

## SONUÇ TABLOSU

| oyun | bulunan | durum |
|---|---|---|
| [bibo-market](bibo-market-2026-10-14.md) | **oyun oynanamıyordu** — dokunuş bir hücre şaşıyordu (SIZE 5→7 bayat sabiti) | düzeltildi + regresyon testi |
| [bibo-bash](bibo-bash-2026-10-15.md) | sonuç paneli reklam penceresinde ölü · **kendi LOD regresyonum** · yarım stilize taşıması | üçü de düzeltildi |
| [bibo-dash](bibo-dash-2026-10-15.md) | TEKRAR KOŞ sonrası menü ekranda kalıyor (3 belirti) | düzeltildi · stilize taşındı |
| [bibo-tumble](bibo-tumble-2026-10-15.md) | — | kusur yok · 19/19 |
| [night-hunt](night-hunt-2026-10-15.md) | kod kusuru yok; **oyun yanlış eylemi işaret ediyor** (ipucu "uzva nişan al" ama öldüren kafa) | tasarım kararı bekliyor |
| [okey-classic](okey-classic-2026-10-15.md) | — | kusur yok · **en iyi öğretici** · `clear_selection` cihazda doğrulandı |
| [aurora-2048](aurora-2048-2026-10-15.md) | — | kusur yok · **görsel olarak en güçlü** · 5/5 |
| [card-royale](card-royale-2026-10-15.md) | — | kusur yok · 56 oyun · Klondike oynandı |

**Üç oyunda gerçek kusur bulundu ve düzeltildi. Biri oyunu tamamen
oynanamaz hâlde tutuyordu ve on yedi kapı yeşildi.**

---

## TURUN ASIL DERSİ

Kapılar "kusur var mı" diye sorar. **Hiçbiri "oynanıyor mu" diye sormaz.**
bibo-market'te 31 test ve 17 kapı yeşilken oyun oynanamıyordu; kusur ancak
elle oynayınca çıktı.

### Kendi hata kalıbım — altı kez
Bu turda altı teşhisim ölçümle çürüdü:
oyuncu duruşu (×3 fikir değiştirme) · "oyun sonsuza dek donuyor" ·
"performans regresyonu" · "dash düğmeleri ölü" · "tumble'da zemin çekiliyor" ·
"card-royale masası sıkışmış".

Hepsinin ortak kalıbı iki tanesinden biriydi:
1. **Oturmamış kareden hüküm vermek** (animasyon ortası, dağıtım ortası).
2. **Kirli oturumdan gözlem** (menülerde gezinmiş, tuşlara basmış durum).

Çözen yöntem her seferinde aynı: **temiz yeniden üretim** — yeniden başlat,
hiçbir şeye dokunma, bekle, bak. Ve cihazdan kesinlik gerekiyorsa geçici
`print` + `adb logcat`.

### Araçta bu tur düzeltilenler
- yatay oyunlarda **koordinat uzayı** gerçek kareden okunuyor
- **basılı tutma** (`bas`/`tasi`/`birak`) — aksiyon oyunu bunsuz ölçülemiyor
- **`son.png`** sabit adı — kare adını tahmin etmek bir saat eski dosyayı okutmuştu
- **ön plan muhafazası** her karede
- **karşılaştırma tabanı çağrılar arasında korunuyor** — çağrının ilk
  eyleminin etkisi artık ölçülüyor (bu üç ayrı yanlış alarmın kaynağıydı)

### Sıradaki
Oynatma turu mekaniği kapattı. Açık kalan: **`docs/lookdev/` hedef karesi**
(sahibi onayı bekliyor) ve sözleşmedeki **izlenen oturum** — insanın
eğlenip eğlenmediğini hâlâ ölçemiyorum.

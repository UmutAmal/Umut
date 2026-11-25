# CARD ROYALE — Devir Denetimi (Opus 4.8 → Opus 5)

> Denetim tarihi: 2026-07-22 · Denetleyen: Opus 5 (devralan)
> Yöntem: kod okuma + katalog/sahne eşleştirmesi + tam test koşusu + varlık envanteri.
> Bu belge **durum tespitidir**, uygulama planı fazlara bölünmüştür (aşağıda).

---

## 0. Bugünkü gerçek durum (ölçülmüş, iddia değil)

| Ölçüm | Değer |
|---|---|
| Kod | **12.634 satır / 68 script** |
| Oyun | **48/48 oynanabilir** (katalogda "YAKINDA" kalmadı) |
| Test | **56 dosya**, tam set temiz koşuda 55/55 PASS |
| Sahne | 49 |
| Ses varlığı | **16 dosya** — yalnız UI tık + jingle. **Müzik: 0** |
| Mağaza seti | **HİÇ YOK** (store/ klasörü yok) |
| Export preset | **YOK** |
| `config/version` | **YOK** |
| `config/icon` | **YOK** (project.godot'ta satır bile yok) |
| Lisans yükümlülüğü | Yok — yalnız OFL font + %100 özgün prosedürel görsel |

**Sağlam olanlar (dokunma, bozma):** ölçek gerçekten etkileyici — 48 oyun tek paylaşılan
prosedürel kart motoru üzerinde, 56 testle korunuyor. Kart sanatı sıfır-asset ve tamamen
temalanabilir. Savaş ailesinde atmosfer + darbe juice'u + saldırı telegrafı, solitaire'de
çevirme animasyonu, iki-ekranlı kaydırmalı menü, 6 tema, oyuna-özel kapak posterleri.

---

## 1. EKSİK — ürünü şu an yayından alıkoyan boşluklar

### 1.1 Sıfır yayın altyapısı (KRİTİK — tek başına yayın engeli)
Kardeş proje Aurora'da bunların **hepsi** var, burada **hiçbiri** yok:
- `export_presets.cfg` yok → **APK/AAB üretilemez**
- `config/version` yok → sürümleme yok
- `config/icon` yok → uygulama ikonu yok (Aurora'da en azından varsayılan var)
- `store/` yok → mağaza açıklaması (TR/EN), **gizlilik politikası**, feature graphic,
  mağaza ekran görüntüleri — hiçbiri üretilmemiş

> 12.634 satırlık, 48 oyunlu ürünün **hiçbir şekilde paketlenememesi** en büyük tek risk.

### 1.2 Müzik yok (YÜKSEK — "premium" iddiasıyla çelişiyor)
16 ses dosyasının tamamı UI tık + jingle. 48 oyunun hiçbirinde arka plan müziği yok.
Ürün kendini "premium/3A kart oyunu evi" diye konumluyor; sessiz masa bu iddiayı zayıflatıyor.
Öneri: aile-başına ton (solitaire sakin piyano / savaş gergin perküsyon / casual caz-swing) —
tek parça değil, **4 aile × 1 döngü** yeterli.

### 1.3 Ayarlar ekranı yok (YÜKSEK)
Aramada `AYARLAR|SETTINGS` geçen **0 dosya**. Yok olanlar: ses seviyeleri, dil, titreşim,
veri sıfırlama. Bibo oyunlarında bunlar `GameShell`te standart.

### 1.4 Duraklat (pause) yok (ORTA)
`pause|duraklat` geçen **0 dosya**. Mobilde 48 oyunun hiçbiri duraklatılamıyor; gelen çağrı
= kaybedilen tur.

### 1.5 Yerelleştirme yok (YÜKSEK — global yayın engeli)
`tr()` kullanımı **sıfır**; tüm arayüz sabit Türkçe. 48 oyunluk katalog yalnız TR pazarına
hitap ediyor. (Aurora'da da aynı sorun var — ortak çözülmeli.)

### 1.6 Kredi/atıf ekranı yok (DÜŞÜK — şu an yasal zorunluluk değil)
Varlıklar CC0/OFL + özgün olduğu için atıf **zorunlu değil**. Ancak ileride herhangi bir
CC-BY müzik eklenirse (bkz. 1.2) **anında zorunlu hale gelir** — müzikle birlikte planlanmalı.

---

## 2. YANLIŞ / RİSKLİ

### 2.1 İlerleme kayıtları var ama oyuncuya hiç gösterilmiyor (YÜKSEK ürün hatası)
`Save`'de gerçek veriler tutuluyor: `*_wins` (10+ oyun), `blackjack_bank`, `holdem_bank`,
`vpoker_bank`, `<oyun>_best_moves`, `<oyun>_best_time`. Ama **hub'da bunları gösteren 0 satır**
kod var. Oyuncu 48 oyunda ne yaptığını hiçbir yerde göremiyor → ilerleme hissi yok, geri
dönme sebebi zayıf. Bu, **ölü içerik** kalıbı (veri toplanıyor, yüzü yok).

### 2.2 Oyun derinliği çok değişken
Bazı oyunlar tam kampanya (Meteorfall 6 düşmanlık gauntlet + ödül destesi), bazıları tek
düğmeye indirgenmiş (Savaş = OYNA'ya basmak). Aynı vitrinde eşit görünüyorlar. Zayıf olanlara
ya derinlik (bahis/seri/hedef) ya da dürüst etiket ("hızlı oyun") gerekiyor.

### 2.3 Test kapsamı mantıkla sınırlı
56 test var ve mantığı iyi koruyor, ama **görsel regresyon testi 0**. Bu oturumda tam da
görsel hatalar (kart indeks çakışması, felt temasız kalması, War'da kartların hiç görünmemesi)
yaşandı ve bunları yalnız gözle yakaladık — testler hepsini geçiyordu.

---

## 3. DAHA GÜZEL OLABİLİR — cila fırsatları

- **Hub istatistik şeridi**: "48 oyundan 23'ünü kazandın · en uzun seri 7" gibi tek satır.
- **Kaldığın yerden devam**: son oynanan oyuna hub'dan tek dokunuş.
- **Favoriler**: uzun basınca oyunu favorilere ekleme, üstte "FAVORİLER" kategorisi.
- **Kategori kapaklarında canlı önizleme**: kategori tile'ında minik animasyonlu kart hareketi.
- **Zorluk seçimi**: CCG/trick ailesinde kolay/normal/zor AI.
- **İlk-açılış turu**: 48 oyun karşısında yeni oyuncuya 3 ekranlık yönlendirme.

---

## 4. GELİŞTİRİLEBİLİR — ürün derinliği

- **Günlük görev**: "bugün 3 solitaire kazan" → ortak para birimi.
- **Ortak para + tema mağazası**: temalar şu an ücretsiz/hepsi açık; kazanılan parayla
  açılması hem ilerleme hem ileride IAP yuvası olur.
- **Başarım sistemi**: 48 oyunun her birine 1-2 başarım = anlamlı uzun kuyruk.
- **İstatistik sayfası**: oyun-başına oynanma/kazanma/en iyi süre tablosu.

---

## FAZLAR

### FAZ A — Paketlenebilirlik (öncelik 1, yayın engeli)
1. `export_presets.cfg` üret (Android; keystore/SDK bibo projelerindeki gibi).
2. `config/version="1.0.0"` + `config/icon` (512 ikon üret) + preset sürüm eşitlemesi.
3. `store/`: LISTING_TR.md, LISTING_EN.md, **PRIVACY.md**, feature-graphic, 5-6 mağaza karesi.
4. İlk debug APK'yı gerçekten üret ve cihazda aç (kapı: açılış + 3 oyun oynanır).

### FAZ B — Kabuk paritesi (öncelik 2)
5. Ortak ayarlar ekranı: ses seviyeleri, dil, titreşim, veri sıfırlama.
6. Duraklat + oyun-içi menüye dönüş (48 oyunda ortak taban üzerinden).
7. **Müzik**: 4 aile × 1 döngü + ses bus'ları; CC-BY seçilirse kredi ekranı **aynı fazda**.
8. Yerelleştirme: `tr()` + TR/EN tablosu (Aurora ile ortak altyapı).

### FAZ C — İlerlemeyi görünür kıl (öncelik 3)
9. Hub istatistik şeridi + oyun kartlarında rozet (kazanıldı / en iyi süre).
10. Kaldığın yerden devam + favoriler.
11. Görsel regresyon testi: 48 oyunun referans karesi + piksel farkı eşiği.

### FAZ D — Derinlik (öncelik 4)
12. Günlük görev + ortak para birimi.
13. Başarımlar (48 oyun × 1-2) + istatistik sayfası.
14. Zayıf oyunlara derinlik geçişi (Savaş/Baccarat: bahis-seri-hedef katmanı).
15. AI zorluk seçimi (CCG + trick aileleri).

> **Not:** Reklam/IAP + KVKK metinleri **program-sonu ortak fazında** (dört bibo + iki Opus
> projesi birlikte) ele alınır — burada tekrar edilmez.

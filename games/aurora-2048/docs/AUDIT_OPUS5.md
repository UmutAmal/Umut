# AURORA 2048 — Devir Denetimi (Opus 4.8 → Opus 5)

> Denetim tarihi: 2026-07-22 · Denetleyen: Opus 5 (devralan)
> Yöntem: kod okuma + tam test koşusu + canlı kare yakalama + mağaza seti incelemesi.
> Bu belge **durum tespitidir**, uygulama planı fazlara bölünmüştür (aşağıda).

---

## 0. Bugünkü gerçek durum (ölçülmüş, iddia değil)

| Ölçüm | Değer |
|---|---|
| Kod | 2.107 satır / 7 script |
| `scripts/main.gd` | **1.184 satır** (kod tabanının %56'sı tek dosyada) |
| Test | **1 adet** (`smoke_boot.gd`, 69 satır) — PASS |
| Sahne | 1 (`Main.tscn`) |
| Mağaza seti | **TAM** (LISTING_TR/EN, PRIVACY, STORE_READY, icon-512, feature-graphic, 5 ekran görüntüsü) |
| Export preset | VAR (`0.1.0`, code 1) |
| Lisans yükümlülüğü | **Yok** — yalnız CC0 (Kenney) + OFL (Google Fonts) → atıf zorunlu değil |

**Sağlam olanlar (dokunma, bozma):** görsel kimlik gerçekten güzel — aurora arka planı,
parıldayan yıldızlar, cam mücevher taşlar, taç (crown) taşı nefes alması, yuvarlanan skor
sayacı, REKOR! flaşı, kilometre-taşı afişleri, 12 tema, mod çeşitliliği (klasik/mini/zaman/
engelli), günlük hedef, geri-al. Tahta mantığı (`board.gd`) temiz ayrılmış ve testli.

---

## 1. EKSİK — ürünü şu an sınırlayan boşluklar

### 1.1 Test kapsamı tek dosyada sıkışmış (YÜKSEK)
2.107 satıra **1 test**. Mevcut smoke iyi (hamle/geri-al/kazanma/serileştirme/mod/tema/
günlük/layout) ama şunların **hiç testi yok**:
- Zamana-karşı modunun süre dolunca doğru bitişi (`_timed_ended` yolu)
- Engelli modda blocker yerleşimi ve blocker'ın merge'i engellemesi
- Tema seçicinin kilit açma eşiği (`_best_tile` → tema kilidi)
- Kayıt göçü (eski save formatı yeni sürümle açılınca)
- `_move_gen` yarış koşulu (animasyon uçarken tahta değişirse)

### 1.2 Yerelleştirme YOK (YÜKSEK — global yayın engeli)
Oyunda `tr()` kullanımı **sıfır**; tüm metinler sabit Türkçe ("PARMAĞINI KAYDIR", "YENİ",
"SKOR"…). Mağaza listesinde İngilizce açıklama var ama **oyunun kendisi İngilizce açılmıyor**.
Kardeş bibo oyunları 5 dil destekliyor (LocaleBus); Aurora bu altyapıdan yararlanmıyor.

### 1.3 Gerçek ayarlar ekranı yok (ORTA)
"SES" butonu **ikili sustur/aç** anahtarı (`muted` bool). Yok olanlar: müzik/efekt ses
**seviyeleri**, titreşim (haptic) anahtarı, dil seçimi, **veri sıfırlama**. Kardeş oyunlarda
bunların hepsi `GameShell` ayarlar ekranında var.

### 1.4 Sürüm tek-kaynağı yok (ORTA — mağaza hijyeni)
`project.godot`'ta `config/version` **yok**; export preset `0.1.0` diyor; oyun içinde sürüm
gösterimi yok. Bibo oyunlarında bu üçlü sapma bugün düzeltildi (tek kaynak = config/version).

### 1.5 Uygulama ikonu bağlanmamış (DÜŞÜK ama mağaza-engelleyici)
`config/icon="res://icon.svg"` — yani **varsayılan Godot ikonu**. Mağaza için üretilmiş
`store/icon-512.png` uygulamaya bağlı değil.

### 1.6 Müzik yok (ORTA — his boşluğu)
8 ses varlığı var, hepsi UI/efekt (Kenney CC0). Arka plan müziği yok. 2048 türünde sakin bir
ambient döngü, oturumun "cozy" hissini ciddi yükseltir.

---

## 2. YANLIŞ / RİSKLİ — mimari borç

### 2.1 `main.gd` monoliti (YÜKSEK borç)
1.184 satır tek dosyada: görünüm + akış + swipe girdisi + overlay + tema seçici + onboarding
ipucu + kilometre-taşı + banner + skor chip'i. Her yeni özellik bu dosyayı büyütüyor.
**Bölünmeli:** `systems/overlays.gd` (kazanma/kayıp/tema seçici), `systems/hint.gd`,
`systems/celebrations.gd` (banner + float text + milestone).

### 2.2 STORE_READY.md gerçeğin gerisinde
Belge "STORE READY (2026-07-13)" diyor ve sürümü `0.1.0` olarak veriyor. Ama yerelleştirme
yokluğu ve varsayılan ikon, "yayına hazır" iddiasıyla çelişiyor. Belge **yeniden
tarihlendirilmeli** ve eksikler dürüstçe listelenmeli.

---

## 3. DAHA GÜZEL OLABİLİR — cila fırsatları

- **Taş birleşme zinciri**: art arda merge'lerde artan tiz "ding" (şu an sabit pitch merge var,
  kombo sesi yok) — ilerleme duyulur olur.
- **Tahta dolduğunda uyarı**: son 2 boş hücre kalınca çerçeve nabzı → kaybetme anı sürpriz olmaz.
- **Geri-al ekonomisi**: şu an sınırsız geri-al puanı ucuzlatıyor. Koşu başına 3 hak (ya da
  reklamla +1) hem denge hem ileride reklam entegrasyonu için doğal yuva.
- **İstatistik ekranı**: toplam koşu, en yüksek taş, mod başına rekor, toplam merge sayısı.
- **Tema önizlemesi**: tema seçicide 2×2 mini tahta önizlemesi (şu an renk kartı).

---

## 4. GELİŞTİRİLEBİLİR — ürün derinliği

- **Günlük meydan okuma**: sabit tohumlu günlük tahta + global-olmayan yerel skor tablosu.
  (Günlük hedef var ama "herkes aynı tahtayı oynuyor" hissi yok.)
- **Başarımlar**: 15-20 yerel başarım (ilk 2048, 60 saniyede 512, engelli modda kazanma…).
- **Zen modu**: kaybetmenin olmadığı sonsuz mod — kısa oturum kitlesi için.

---

## FAZLAR

### FAZ A — Yayın engelini kaldır (öncelik 1)
1. `config/version="1.0.0"` ekle; export preset `version/name` ile eşitle; oyun içinde göster.
2. `config/icon` → `store/icon-512.png` türevini bağla (Godot ikon kuralına uygun boyut).
3. **Yerelleştirme altyapısı**: tüm sabit metinleri `tr()` anahtarlarına çevir + TR/EN çeviri
   tablosu kaydet. (Bibo'daki LocaleBus deseni referans.)
4. STORE_READY.md'yi gerçeğe çek (tarih + eksik listesi).

### FAZ B — Kabuk pariteси (öncelik 2)
5. Gerçek ayarlar ekranı: müzik/efekt **seviyeleri**, titreşim, dil, veri sıfırlama.
6. Duraklat (pause) + oyun-içi geri dönüş akışı.
7. Ambient müzik döngüsü (CC0 kaynak; lisans kaydı zorunlu).

### FAZ C — Sağlamlaştırma (öncelik 3)
8. `main.gd` bölünmesi (overlays / hint / celebrations).
9. Test kapsamı: zaman modu bitişi, blocker mantığı, tema kilidi, kayıt göçü, `_move_gen` yarışı.

### FAZ D — Derinlik (öncelik 4)
10. Geri-al ekonomisi (3 hak) + istatistik ekranı.
11. Başarımlar + günlük meydan okuma (sabit tohum).
12. Zen modu.

> **Not:** Reklam/IAP + KVKK metinleri **program-sonu ortak fazında** (dört bibo + iki Opus
> projesi birlikte) ele alınır — burada tekrar edilmez.

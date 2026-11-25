# BİTİRME PLANI — sekiz oyunun tamamlanması

**Tarih:** 2026-10-14 · **Talimat:** *"tüm projeler artık tamamlanmak zorunda,
hızlan ama eksik bir şey olmayacak."*

Bu belge **ölçüme** dayanır. "Tamam" diyen her satırın arkasında koşturulmuş
bir kapı vardır; ölçülmemiş hiçbir şey tamam sayılmaz.

---

## 1. YAYIN HATTI — ölçüldü, anahtar dışında HAZIR

| kalem | sekiz oyunda durum |
|---|---|
| `docs/GDD.md` | **8/8 ✓** |
| `store/LISTING_TR.md` | **8/8 ✓** |
| `store/LISTING_EN.md` | **8/8 ✓** |
| ekran kareleri (tr / en) | 8/8 var — 2–4 kare (Play alt sınırı 2) |
| ikon | 8/8 ✓ |
| `export_presets.cfg` → "Android Release" | **8/8 ✓** |
| `export_presets.cfg` → iOS | **8/8 ✓** |
| `target_sdk` | **8/8 = 36** (bellekteki "boş targetSdk" tuzağı kapalı) |
| **hata ayıklama AAB derlemesi** | **8/8 ✓ HATASIZ** (28–81 MB) — 2026-10-14 ölçüldü |
| **yayın anahtar deposu (keystore)** | **SON ADIM** — sahibi kararı (2026-10-14): her şey bitince alınacak |
| imzalı yayın AAB | 0/8 (yalnız anahtara bağlı) |

> **Hat uçtan uca kanıtlandı.** Sekiz oyunun sekizi de `--export-debug
> "Android Release"` ile sıfır hatayla AAB üretti. Yani şablon, ön ayar,
> `target_sdk`, varlık paketleme ve Gradle zinciri sağlam. Anahtar gelince
> tek fark `--export-release` olacak.

### Anahtar neden bende değil

Anahtar oluşturma komutu bir **parola** ister ve parolayı ben giremem.
Komut `docs/RELEASE_RUNBOOK.md §2.1`'de hazır:

```bash
keytool -genkeypair -v -keystore ~/umuty-release.keystore -alias umuty -keyalg RSA -keysize 4096 -validity 10000
```

Sonra üç ortam değişkeni (`GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER`,
`_PASSWORD`) ve AAB komutu çalışır. `export_presets.cfg` içindeki
`keystore/release*` alanları **boş kalır** — parola dosyaya yazılmaz.

> **SAHİBİ KARARI (2026-10-14): anahtar yalnızca her şey bitince alınacak.**
> Doğru sıra bu: anahtar bir kapı değil, son düğme. Hat `--export-debug`
> ile 8/8 kanıtlandı; anahtar gelince tek fark `--export-release` olur.
> Bu kalem artık engel listesinde DEĞİL ve bir daha engel olarak anılmayacak.

---

## 2. SENİN KARARINI BEKLEYEN DÖRT ŞEY

Hiçbiri bir hata değil; dördü de **oyunun nasıl olacağına** dair karar.
Her birinin ölçülmüş gerekçesi var.

| # | konu | ölçüm | seçenekler |
|---|---|---|---|
| 1 | **Kontrast kuyruğu** (bash 23/57, dash 10/17) | 9 yaklaşım ölçülüp reddedildi; başarısız figürlerin albedosu NORMAL, ekran parlaklığı 7 kat düşük → kusur aydınlatmada. Figür ve zemin aynı gölgedeki **dikey yüzeyler**, hiçbir ışık onları ayırmıyor | (a) kontur geçişi (çizim çağrısı bedeli) · (b) bu prop'lar oynanış figürü sayılmasın (ama 12'si oyuncunun 20 m içinde) · (c) meydanın gölgesi azaltılsın (şehrin kimliği değişir) |
| 2 | **Çizim çağrısı bütçesi** (≤200; bash 500, dash 496, market 398, tumble 310, night-hunt 283) | Üç kaldıraç ölçüldü: örnekleme zayıf, birleştirme küresel uygulanınca **oyunu bozuyor**, segment başına +23 ms takılma getiriyor. Kare süreleri zaten bütçede (8,3–11,9 ms) | (a) sahne çeşitliliği azaltılsın · (b) bütçe oyun başına gerekçeli yeniden belirlensin · (c) kapı bilinçli kırmızı kalsın |
| 3 | **Kahraman üçgen bandı** (1.500–5.000) | 39 modelin 39'u da **72 üçgen** (altı kutulu blocky rig). Üst sınır ihlali YOK | (a) bant sanat yönüne göre yeniden belirlensin · (b) alt sınır okunurluk kapısına devredilsin (`figureground`/`silhouette` zaten doğrudan ölçüyor) |
| 4 | **bibo-tumble cesaret tahsisi** | Madalya eşiği ölçeği düzeltildi (sabit 12/16 → parkurdan okunan). Doğru ölçekte iki koşu **%7,4** ve **%8,9** verdi — eşik %8 tam ortada. Tek koşu bu oyunda hüküm veremez (belirlenimsizlik `gosteris` politikasından) | (a) üç koşuluk ölçümle karar · (b) tahsisin etkisi artırılsın · (c) %8 eşiği gerekçeli yeniden belirlensin |

---

## 3. BENİM BİTİRECEĞİM İŞLER

Sıra, bağımlılığa göre.

1. **Kapı bataryası** (17 kapı, koşuyor) → her kırmızı tek tek kapatılacak.
2. **Fransızca tur** — İspanyolca doğrulandı, mekanizma çalışıyor.
3. **Mağaza karelerini 4–8'e çıkarmak** — emülatör gerektirir; Play'in
   önerdiği alt sınır 4, bugün bazı oyunlarda 2.
4. **Kalan doğrulanmış araç bulguları** (2 düşük önemli: `polish.py`
   kenar süzgeci, `denge.py:495`).
5. **~75 yargılanmamış araç adayı** — doğrulama turu sürüyor.
6. ~~**Hata ayıklama derlemesiyle uçtan uca AAB provası**~~ **✅ BİTTİ**
   (2026-10-14): 8/8 hatasız.

---

## 4. "TAMAM" TANIMI

Bir oyun şu üçü birden doğru olduğunda tamam sayılır:

1. **Teknik kapılar yeşil:** derleme · testler · görsel regresyon · taşma ·
   en-boy · perf · figür-zemin · örtüşme · donma · çizim · malzeme · i18n ·
   çözülebilirlik · ses · mağaza · yayın kapısı.
2. **Sanat/tasarım kararları verilmiş** (§2) — ya düzeltilmiş ya gerekçeli
   kabul edilmiş.
3. **İmzalı AAB üretilmiş** ve mağaza listelemesi tam.

Bugün 1 büyük ölçüde yeşil, 2 senin kararını bekliyor, 3 anahtarı bekliyor.

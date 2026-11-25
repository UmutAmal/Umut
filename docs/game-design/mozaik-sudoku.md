# MOZAİK SUDOKU — Oyun Tasarım Belgesi (GDD)

> Depo sırası: **9. oyun**. Üretim sırası kararı ve pazar taraması
> [`docs/YENI_PROJELER_ARGE.md`](../YENI_PROJELER_ARGE.md) §1'de.
> Çalışma klasörü `games/sudoku-mozaik/`.
>
> ✅ **İSİM KESİNLEŞTİ (2026-11-12): `Mozaik Sudoku`.** Marka taraması
> `docs/LEGAL_IP_CHECK.md` §9'da yazılı. Ayırt edici sözcük **"Mozaik"**;
> "Sudoku" yalnız tanımlayıcı kullanımda. Paket adı `com.umuty.mozaiksudoku`.
> Japonya pazarı açılırsa §9.1 yeniden okunmalı — orada sözcük jenerik değil.
>
> **Durum: ÜRETİM TAMAMLANDI.** Ölçülen sonuçlar ve yol boyunca bulunan on iki
> gerçek kusur `docs/KALAN_ISLER.md` §0z-au'da.

---

## 1. TEK CÜMLE

**On iki sudoku varyantı — her biri kendi ızgara geometrisi, kendi mozaik
deseni ve kendi ipucu diliyle; her bulmacanın tek çözümü yayından ÖNCE
makineyle kanıtlanmış.**

### Neden bu oyun, neden şimdi
Pazar taraması (ARGE §0.2) üç şey gösterdi:

1. **Sudoku'da mekanik riski sıfırdır.** Kurallar yüz yıllık, oyuncu
   öğrenmeyi oyuna getiriyor. Bu, deponun "önce mekanik oturur" kuralını
   bedavaya geçen tek tür.
2. **Rekabet VARYANT GENİŞLİĞİ ve ZANAAT üzerinden yürüyor.** Lider
   uygulamalar 11–35 varyant sayıyor; bir kısmını üyelik arkasına koyuyor.
3. Bizim ayrışma alanı bu yüzden **içerik kanıtı + görsel/işitsel zanaat**.

### Üç somut vaat
| Vaat | Ölçüsü | Nerede denetlenir |
|---|---|---|
| **Kanıtlı içerik** | pakete giren her bulmaca TEK çözümlü, zorluk etiketi ÖLÇÜLMÜŞ | `tests/uretim_kaniti.gd` · `tools/qa/sudoku_kanit.py` |
| **On iki varyant, ücretsiz** | hepsi ilk kurulumda açık, üyelik yok | `tests/varyant_erisim.gd` |
| **Her varyant FARKLI görünür** | 12 ayrı tahta görüntüsü referansa kayıtlı | `tools/qa/visual.py` hedefleri |

---

## 2. VARYANTLAR (12) — HEPSİ VERİ, HİÇBİRİ AYRI KOD

Çekirdek karar: varyant bir **algoritma** değil bir **veri**dir. Hangi hücre
kümeleri "1..N'i birer kez içerir" + hangi ek kısıtlar. Tek çözücü, tek
üretici, tek kanıt aracı on ikisini de kapsar (`scripts/core/kural.gd`).

> Gerekçe depo geçmişinden: card-royale'de aynı ekranın iki kopyası ayrışmış
> ve birinde ölü bir kayıt anahtarı doğmuştu. Varyant başına çözücü yazmak
> aynı tuzağın on iki katı olurdu.

| # | Varyant | Izgara | Ek kural | İpucu verisi nereden |
|---|---|---|---|---|
| 1 | **Klasik** | 9×9 · 3×3 kutu | — | — |
| 2 | **Jigsaw** | 9×9 · 9 düzensiz bölge | bölgeler bitişik, 9 hücre | üretimde rastgele büyütme |
| 3 | **Köşegen** | 9×9 | iki köşegen de 1–9 | — |
| 4 | **Killer** | 9×9 | kafes toplamı, kafeste tekrar yok | **çözümden** türetilir |
| 5 | **Sandviç** | 9×9 | 1 ile 9 arasındaki toplam | **çözümden** türetilir |
| 6 | **Hiper** | 9×9 | dört ek 3×3 bölge (windoku) | — |
| 7 | **Çift-Tek** | 9×9 | işaretli hücre çift / tek | **çözümden** türetilir |
| 8 | **Ardışık** | 9×9 | işaretli komşular 1 fark eder — **işaretsizler ETMEZ** | **çözümden** türetilir |
| 9 | **Termometre** | 9×9 | yol boyunca kesin artış | **çözümden** türetilir |
| 10 | **Merkez** | 9×9 | dokuz kutu merkezi tek bölge | — |
| 11 | **Mini** | 6×6 · 3×2 kutu | — | — |
| 12 | **Dev** | 16×16 · 4×4 kutu | — | — |

**Neden "çözümden türetilir" kritik:** killer kafesinin toplamı ya da sandviç
ipucu çözüm bilinmeden YAZILAMAZ. Uydurulmuş bir toplam bulmacayı çözülemez
yapar — ve oyuncu bunu ancak yirmi dakika uğraştıktan sonra fark eder. Bu
yüzden üretim sırası **tam çözüm → ek kısıtları türet → ipucu sil**'dir.

**Ardışık kuralı ÇİFT YÖNLÜ:** işaretlenmemiş komşu çift ardışık OLMAMALIDIR.
Tek yönlü uygulamak kuralı yalana çevirir ve ipucu bilgisini yarıya indirir.

---

## 3. ZORLUK — İPUCU SAYISIYLA DEĞİL, ÇÖZÜM YOLUYLA ÖLÇÜLÜR

"24 ipuçlu zor, 30 ipuçlu kolay" yaygın ve **yanlış** bir vekildir. Ölçülen
şey bulmacayı bitirmek için gereken **en zor teknik**:

| Basamak | Gereken en zor teknik |
|---|---|
| **Kolay** | tek aday |
| **Orta** | gizli tek |
| **Zor** | çıplak çift · gizli çift · işaretçi (kutu↔satır elemesi) |
| **Uzman** | bunlar yetmiyor |

Üçüncü basamak bilinçli olarak **bir teknik değil bir küme**: yalnız çıplak
çift varken `zor` istenen tahtaların çoğu `orta`da kalıyordu (ölçüldü
2026-11-12), çünkü çıplak çiftin *gerekli* olduğu an nadirdir. Hiç
üretilemeyen bir basamak, olmayan basamaktan kötüdür — etiket yalan söyler.

**Zorluk silme ANINDA sınırlanır.** Hedefi aşan silme geri alınır. İlk yazım
"önce en aza indir, sonra ipucu geri ekle" idi; ölçüldü ve işe yaramadı:
bulmaca "çözülemez"den doğrudan "kolay"a atlıyordu, orta ve zor atlanıyordu.

**Hedefe ulaşılamazsa etiket GERÇEĞİ söyler.** 6×6 Mini'de "uzman" bazı
tohumlarda matematiksel olarak çıkmaz; üretici dört tohum dener, çıkmazsa
ölçülen dereceyi yazar. Zorluk etiketi asla uydurulmaz.

---

## 4. OYUN DÖNGÜSÜ

```
SALON (mozaik duvarı: 12 varyant karosu, her biri kendi deseni + ustalık halkası)
   ├─ GÜNÜN MOZAİĞİ ....... tarihten tohumlanmış tek bulmaca, varyant döner
   ├─ VARYANT seç → ZORLUK seç (4) → TAHTA
   └─ USTALIK ............. varyant başına yıldız, seri (streak), en iyi süre

TAHTA
   ├─ rakam tuşu (1..N) · kalem kipi · sil · geri al · ipucu · denetle
   ├─ seçili hücre + aynı rakam + aynı grup VURGULANIR
   └─ BİTİŞ → süre · hata · ipucu · yıldız → "sıradaki" / "salona dön"
```

### Oturum uzunluğu
Mobil, kısa oturum: Mini 1–3 dk · Klasik kolay 3–6 dk · Klasik uzman 15–40 dk
· Dev 30–90 dk. **Her tahta her an bırakılıp sürdürülebilir** (otomatik kayıt;
`SaveBus`).

---

## 5. GİRDİ — MOBİL ÖNCE

| Eylem | Hareket |
|---|---|
| hücre seç | dokun |
| rakam yaz | rakam tuşuna dokun |
| kalem (aday) işaretle | kalem kipi açıkken rakam tuşuna dokun |
| sil | sil tuşu, ya da yazılı rakama tekrar dokun |
| aynı rakamı vurgula | dolu hücreye çift dokun |
| otomatik kalem | kalem tuşunu basılı tut |
| geri al / yinele | ok tuşları (yığın sınırsız) |

Bütçeler: **dokunma hedefi ≥88 px** · rakam tuşu tek elle erişilebilir alt
şeritte · tahta parmağın altında kalmaz (seçili hücre üstte kalır).

> ⚠ Depo tuzağı `umuty-dokunma-hedefi`: `Button.size` bir İSTEKTİR. `UiKit`
> düğmeyi `TOUCH_MIN`e büyütür ve büyümenin yarısı kadar YUKARI kaydırır.
> Alt şeritteki tuşlar `GROW_DIRECTION_BEGIN` ile sabitlenir.

---

## 6. OYNANIŞ HİSSİ — HER OLAYDA EN AZ ÜÇ KANAL

`tools/qa/his.py` eşiği: bir olay ≥3 geri bildirim kanalı kullanmalı
(ses · efekt · ölçek · kamera · sarsıntı · haptik · zaman · yazı · ışık).

| Olay | Kanallar |
|---|---|
| rakam kondu | **ses** (rakama göre perdeli marimba) · **ölçek** (karo pop) · **ışık** (karo parlaması) · haptik hafif |
| yanlış rakam | **ses** (boğuk) · **sarsıntı** (karo) · **ışık** (kenar nabzı) · haptik orta · **yazı** (çakışan grup adı) |
| kalem işareti | **ses** (kalem tıkı) · **ölçek** · **yazı** (kip göstergesi) |
| grup tamamlandı | **ses** (akort) · **efekt** (grup boyunca süpürme ışığı) · **ölçek** · haptik orta |
| bulmaca bitti | **ses** (çözülen akort) · **efekt** (mozaik dalgası + kıymık parçacıkları) · **zaman** (yavaşlama) · **kamera** (hafif yaklaşma) · haptik ağır |
| ipucu | **ses** · **ışık** (hücre açılma parlaması) · **yazı** (kullanılan teknik adı) |
| seri kırıldı / kuruldu | **ses** · **yazı** · **efekt** |

**İpucu bir cevap değil bir DERSTİR:** hangi tekniğin kullanıldığını yazar
("bu satırda 7 yalnız burada olabilir — gizli tek"). Oyuncuyu ilerletmek
yerine öğretmek, bu türde tutundurma farkı yaratan tek şey.

---

## 7. GÖRSEL SİSTEM

### Değer bandı ve palet
`tur_bandi = "orta"` (hedef koyu %18 · açık %45) — card-royale ve
okey-classic ile aynı band: **koyu gece zemininde duran aydınlık bir tahta**.
Masa oyunu bandı; uzun oturumda göz yormaz, markanın "zemin koyu kalır"
kuralını bozmaz.

Ton aileleri (palet.tres · `tools/qa/palet.py` ile ÜRETİLİR, elle yazılmaz):

| Rol | Aile | Kullanım |
|---|---|---|
| vurgu | **h190 çamgöbeği** | seçili hücre, etkin rakam, salon karosu |
| bilgi | **h260 mor** | kalem işaretleri, varyant ipucu çizgileri |
| basari | **h140 yeşil** | tamamlanan grup |
| tehlike | **h000 mercan** | çakışma |
| notr | gri rampa | tahta, panel, yazı, kenar |

**Çamgöbeği bilinçli seçim:** sekiz oyunun hiçbirinde `vurgu` soğuk bir ton
değil (h020 ×3, h000 ×2, h040 ×3). Dokuzuncu oyun ilk soğuk vurguyu alıyor —
hem raf görünümünde ayrışıyor hem "sayı mantığı = sakin, odaklı" diliyle
örtüşüyor.

### Mozaik: varyantı GEOMETRİ ayırt eder, renk değil
Varyant başına ayrı renk şeması paleti patlatır (kapı: oyun başına ≤12 küme).
Ayrışma üç yerden gelir, ikisi bedavadır:

1. **Bölge geometrisi** zaten farklı (jigsaw, hiper, merkez, 6×6, 16×16).
2. **Mozaik doku örüntüsü** — varyant başına prosedürel desen (karo kırılma
   çizgileri, derz yönü, kıymık yoğunluğu). Üretilmiş içerik, kabuk değil.
3. **Ek kısıt çizimi** — kafes sınırı, termometre ampulü, ardışık nokta,
   parite karesi, sandviç şeridi. Her biri okunabilirliği ÖNCE düşünerek.

### Kırmızı-yeşil tek başına anlam taşımaz
Çakışma hem renkle hem **biçimle** gösterilir (karo köşesinde çentik).
Tamamlanan grup hem renkle hem **süpürme hareketiyle**. Bu, deponun
erişilebilirlik bütçesi.

### Bütçeler
kare ≤16.67 ms · çizim çağrısı ≤150 · metin kontrastı ≥4.5:1 ·
dokunma ≥88 px · 1080×1920 dikey, `canvas_items` esnetme.

---

## 8. SES

| Katman | İçerik |
|---|---|
| Müzik (özgün, 4 parça) | salon · oyun-sakin · oyun-gece · bitiş |
| Rakam tonları | N adet pentatonik perde — **hangi sırayla basılırsa basılsın uyumlu** |
| Efekt | koy · sil · kalem · hata · grup · bitiş · ipucu · geri al · düğme · seri |

Rakam tonlarının pentatonik olması bir zanaat kararı: sudoku'da oyuncu
saniyede iki tuşa basabilir; diyatonik bir dizide bu kakofoni olur.

Karma: `default_bus_layout.tres` **ölçümden üretilir** (`tools/qa/bus.py`),
elle düzenlenmez. Hedef: müzik −18 LUFS, efekt tepe −1 dBTP altında.

---

## 9. İÇERİK — PAKET + GÜNLÜK + SONSUZ

| Kaynak | Nasıl | Kaç |
|---|---|---|
| **Paket** | çevrimdışı üretilir, hepsi kanıtlanır, oyunla gelir | 12 × 4 × 50 = **2400** |
| **Günün Mozaiği** | tarihten tohum; varyant takvimle döner | gün başına 1 |
| **Sonsuz** | çalışma anında üretim (`Thread`), ölçülen derece gösterilir | sınırsız |

**Paket neden var:** çalışma anında üretim bazı varyantlarda saniyeler sürer
(killer ≈1 s, 16×16 daha fazla). Oyuncuyu açılış ekranında bekletmek bir
kalite kusurudur. Paket anında açılır; sonsuz kip arka planda üretir.

**Düğüm bütçesi:** tek-çözüm kanıtı bütçeyi aşarsa silme REDDEDİLİR. Yani
"kanıtlayamadığım tek-çözümlülüğü iddia etmem" — bulmacada bir ipucu fazla
kalır (zararsız), kanıtlanmamış bulmaca yayınlanmaz (zararlı olurdu).

---

## 10. İLERLEME

- **Ustalık**: varyant × zorluk başına yıldız (bitirildi / ipuçsuz / hatasız).
- **Seri**: Günün Mozaiği üst üste kaç gün. Kaybı yumuşak (bir gün affı).
- **En iyi süre**: varyant × zorluk.
- ⚠ Depo tuzağı `umuty-olu-kayit-anahtari`: okunan her anahtar YAZILMAK
  zorunda. `tools/qa/olu_anahtar.py` bunu denetler; night-hunt'ın 24
  silahından 22'si bu yüzden oyuncuya hiç ulaşmamıştı.

---

## 11. GELİR

**Reklam YOK** — bilinçli karar, bibo-tumble ve night-hunt ile aynı gerekçe
(`umuty-gelir-kararlari`): reklam yeri olarak yalnız "kayıp" ekranı kabul
edildi, sudoku'da kayıp yok. Sahte bir kayıp uydurmak (zamanlı mod + reklam)
türün kitlesini kaçırır. Büyüme organik.

---

## 12. HUKUK VE İSİM

| Konu | Durum |
|---|---|
| "Sudoku" sözcüğü | Japonya'da Nikoli tescili; dünyada jenerik. Markamız ayırt edici sözcükte olmalı. **Mağaza adı isim taramasından geçecek.** |
| Varyant adları | "Killer", "Sandwich", "Windoku", "Kropki" tür adlarıdır, marka değil. Yine de arayüzde **Türkçe karşılıklar** kullanılır (Kafes · Sandviç · Hiper · Ardışık). |
| Bulmaca içeriği | %100 bu depoda üretildi; hiçbir bulmaca dışarıdan alınmadı. Kanıt: tohum + üretici → tekrarlanabilir. |
| Yazı tipi / ses / görsel | tamamı depoda üretildi ya da CC0; `docs/THIRD_PARTY_CC0_ASSETS.md`'ye kaydedilir. |

---

## 13. ÜRETİM AŞAMALARI VE KAPILAR

| Aşama | Çıktı | Kapı |
|---|---|---|
| 0 Konsept | ARGE §0.2, bu belge | — |
| 1 Çekirdek | `kural.gd` · `cozucu.gd` · `varyant.gd` · `uretici.gd` | `tests/uretim_kaniti.gd` (karşı testler ÖNCE) |
| 2 İçerik kanıtı | `tools/qa/sudoku_kanit.py` · paket üretimi | her bulmaca tek çözümlü, etiket = ölçüm |
| 3 Prototip (sanatsız) | tahta + tuş takımı + kalem + geri al | `tests/*` oynanabilirlik |
| 4 **Eğlence kapısı** | ipucu DERS verir, grup tamamlama hissi | `his.py` ≥3 kanal · elle oynama (`tools/qa/oyna.py`) |
| 5 Dikey dilim | tek varyant TAM cilalı (Klasik) | `visual.py` · `tasma.py` · `ortusme.py` · `figureground.py` |
| 6 **Kalite kapısı** | palet · tema · tipografi tek kaynaktan | `palet.py` · `tema.py` · `kaynak_baglilik.py` |
| 7 Üretim | 12 varyant · 4 müzik · ses · salon · ustalık | `i18n.py` · `ses_anlam.py` · `bus.py` · `olu_anahtar.py` |
| 8 Mağaza | ikon · açılış · ekran görüntüleri · metinler (5 dil) | `magaza.py` · `release_gate.py` |
| 9 Yayın | imzalı AAB · cihazda oynanmış | `yayin_denemesi.py` |

### Diller
`tr` (kaynak) · `en` · `de` · `es` · `fr` — depo standardı. Anahtar = Türkçe
metnin kendisi. ⚠ `tr` için kimlik çevirisi ZORUNLU (yoksa Godot geri-düşüşle
başka dili uygular; card-royale'de yaşandı).

⚠ `umuty-ceviri-belirteci`: `%d` sayısı argümanla uyuşmazsa GDScript dizeyi
HAM basar ve bozuk ekran referansa kaydedilir. `i18n.py` bunu denetler.

# OYNATMA RAPORU — bibo-market · 2026-10-14

**Koşul:** D — *ben oynadım.* Sözleşme §2.2'deki A/B/C'nin hiçbiri değil:
sahibi *"ben sana izlenen oturum veremem, bunu kendin yapabilmelisin"* dedi
(2026-10-14) ve oturumu emülatörde kendim koşturdum.

**Bu koşulun gücü ve sınırı — gizlenmiyor:**
- **Ölçebildiğim:** dokunduğumda ne oluyor · ne gördüğümü anlayıp anlamadığım ·
  bir şeyin okunup okunmadığı · eylemin karşılık bulup bulmadığı.
- **Ölçemediğim:** can sıkıntısı, merak, "bir el daha" hissi. Bunlar için hâlâ
  insan gerekiyor. Bu rapor eğlence kapısını KAPATMAZ, yalnız kapının
  mekanik yarısını ölçer.

**Araç:** `tools/qa/oyna.py` — gerçek cihaz dokunuşu (`adb input motionevent`),
her eylemden sonra kare, tam çözünürlükten yakınlaşma. Hüküm vermez; ben
karelere bakarım.

---

## 1. EN ÖNEMLİ BULGU — oyun oynanamıyordu

> **bibo-market dokunuşa doğru tepki vermiyordu. Hiçbir ürün sürüklenemiyordu.
> Ve bu sırada 31 testin 31'i, on yedi kapının tamamı YEŞİLDİ.**

### Nasıl bulundu — gözle, araçla değil

1. İki ürünü sürükledim → hiçbir şey olmadı. *(Araç "%0.0 değişim" dedi; ama
   sayıya değil kareye baktım.)*
2. Aynı ürünü **boş** hücreye sürükledim → yine olmadı. Yani sorun eşleşmede değil.
3. Duraklat düğmesine dokundum → **menü açıldı.** Demek dokunuş oyuna ulaşıyor;
   sorun yalnız tahtada.
4. Tahtanın orta sütununda yukarıdan aşağı tarama yaptım → iki noktada tepki var.
5. (540, 1100)'e dokundum → seçim halkası (412, 977)'deki havucun etrafında belirdi.
   **Dokunulan yer ile seçilen yer arasında ~130 piksel fark var — bir hücreden fazla.**
6. Kodu okudum, kökü buldum.

### Kök sebep — tek bir bayat sabit

Tahta GDD §M3 ile **25 → 49 hücreye** (SIZE 5 → 7) büyütüldü. Çizim tarafı
ortalamayı `(SIZE-1)*0.5` ile **hesaplıyordu**; vuruş tarafı ise `2.0` diye
**yazıyordu**. İkisi bir hücre ayrıştı.

| # | satır | eski | sonuç |
|---|---|---|---|
| 1 | `_duzlemden_hucre` 3917-18 | `/ CELL + 2.0` | her dokunuş bir hücre şaşıyor |
| 2 | `_girdi_basti` 3933 | `p.z < -4.0` | tahta kenarı −5.6 → **üst sıra hiç dokunulamaz** |
| 3 | `_girdi_basti` 3934 | `p.x / 3.4` | yerleşim 2.9 kullanıyor → **yanlış müşteri servis edilir** |
| 4 | müşteri konumu | `z = -5.5` | tahta kenarı −5.6 → **bacaklar tahtanın içinde** |

Dördü de aynı sınıf: **bir çekirdek değer değişti, türevleri elle
güncellenmedi.** Düzeltmede türevler artık `SIZE` ve `CELL`'den hesaplanıyor —
arama gereği ortadan kalktı.

### Doğrulama — karede görülerek

Yeniden paketlendi, emülatöre kuruldu, **elle oynandı**:

| ölçü | düzeltmeden önce | sonra |
|---|---|---|
| iki ürünü birleştirme | **olmuyor** | **oluyor** |
| HAMLE | 0 (hiç artmıyor) | 1 → 2 |
| EN İYİ ÜRÜN | T1 | **T2** |
| "8 ürün birleştir" | %0 | **%12** |
| hikâye | hiç açılmıyor | **"BÖLÜM 1 — KÖŞEDEKİ DÜKKÂN" açıldı** |
| müşteri bacakları | tahtaya gömülü | **tam görünür** |

### Neden hiçbir kapı yakalamadı

**32 testin hiçbiri `_duzlemden_hucre` ile `_cell_pos`'u BİRLİKTE koşmuyordu.**
Her biri tek başına doğruydu; kusur aralarındaydı.

Eklendi: `tests/vurus_esleme_check.gd` — çizimin koyduğu her hücre merkezine
"dokunulunca" aynı indeks dönmeli. **Karşı sınama yapıldı:** kusur geri
konunca 49 hücrenin 49'u da düşüyor, düzeltilince 0 hata. Suite 32/32.

---

## 2. GÖZLE GÖRÜLEN, HENÜZ DÜZELTİLMEMİŞ KUSURLAR

| # | gözlem | neden önemli |
|---|---|---|
| G1 | **Menüde üç karakterin kafası yok** — başlık paneli tam boyundan kesiyor | Oyuncunun gördüğü İLK ekran. Üç gövde havada süzülüyor. |
| G2 | **Oynanışta kafalar HUD panelinin altında** | Aynı sınıf: arayüz panelleri 3B figürleri kesiyor |
| G3 | **Ürünler tanınmıyor** — dokuz üründen birini bile tanıyamadım | Bir birleştirme oyununun ÇEKİRDEĞİ iki aynı ürünü tanımaktır |
| G4 | **İki farklı ürün aynı görünüyor** — sepetin içindeki üç şeyin rengi dışında fark yok (sarı/yeşil) | Oyun ölçeğinde (~60 px) ayırt edilemez |
| G5 | **Dokunmada seçim geri bildirimi zayıf** | Oyuncu dokunuşunun kaydedildiğini anlayamıyor |
| G6 | **Tahta soğuk lacivert, dükkân sıcak ahşap** | "Ninenin dükkânı" oynanış alanı elektronik tablo gibi okunuyor |
| G7 | **Duraklat panelinde "◀ GERİ" düğmesi panel kenarından taşıyor** | Yerleşim taşması |
| G8 | **Müşteriler yüzsüz, kolları cansız sarkıyor; ortadaki sarı baretli** | "Ninenin dükkânı"nda inşaat işçisi |
| G9 | **Açılış ~20 sn** (ilk kurulumda) | İlk oturumun ilk izlenimi |

**G3 ve G4 en pahalısı:** oyunun tek çekirdek eylemi "iki aynı ürünü bul" —
ürünler okunmazsa oyun tasarım olarak çalışmaz, kod doğru olsa bile.

---

## 3. BU OTURUMUN ASIL DERSİ

Sahibi haftalardır *"stüdyo kalitesine yaklaşmadık"* diyordu ve ben kapı
kapatıyordum. Kapılar doğruydu — **yanlış soruyu soruyorlardı.**

> On yedi kapı "kusur var mı" diye sordu ve "yok" dedi.
> Oyun açılıyor, çiziliyor, ses veriyor, testleri geçiyor, paketleniyordu.
> **Oynanmıyordu.** Bunu hiçbir araç söylemedi; yalnız oynamak söyledi.

Bundan sonra her oyun yayına yaklaşmadan önce bu oturumdan geçer.

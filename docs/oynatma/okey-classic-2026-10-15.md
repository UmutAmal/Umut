# OYNATMA RAPORU — okey-classic · 2026-10-15

**Koşul:** D — ben oynadım (emülatör, `tools/qa/oyna.py`).

---

## 1. SONUÇ: KUSUR YOK — SEKİZ OYUNUN EN OLGUN GİRİŞİ

Oynanan tur: yeni oyun → **5 adımlı öğretici** → taş at → üç bot oynadı →
taş çek → taş at. Döngü eksiksiz çalıştı.

| öğe | durum |
|---|---|
| menü (varyant, 3 bot zorluğu, kural seti, KURALLAR) | temiz ve okunaklı |
| **5 adımlı öğretici** ("GÖSTERGE: bu taşın bir üstü o elin okeyidir") | **sekiz oyunun en iyi girişi** |
| sıra akışı (sen → bot1 → bot2 → bot3 → sen) | çalışıyor, yığın 48→47→46 |
| atılan taşların oyuncu yanında görünmesi | net |
| ıstaka iki sıra, renkler (kırmızı/siyah/mavi/sarı) ayırt edilir | iyi |
| DİZ otomatik · GERİ AL · duraklat | yerinde |

**Öğretici neden önemli:** bibo-bash'te iki tam görev oynayıp hedefi
anlayamamıştım; night-hunt'ta beş kez öldüm, ipucu ters yönü gösteriyordu.
Burada beş ekran bana okeyin ne olduğunu söyledi ve ilk turu doğru oynadım.
Bu, diğer oyunlara taşınacak bir desen.

---

## 2. ✅ AÇIK MADDE KAPANDI — `clear_selection()` cihazda doğrulandı

Devir notlarında duran madde: *"okey-classic `clear_selection()` düzeltmesi
**derlendi ama cihazda doğrulanmadı** (tekrar oynatma Android ana ekranına
düşmüştü)."*

Kusur neydi: işlev yalnız `_selected`i sıfırlıyordu; vurgu `refresh()` içinde
kuruluyor, dolayısıyla ıstaka yeniden kurulana kadar **ekranda kalıyordu** —
durum temiz, görüntü kirli. Deponun tekrar eden "sessiz yol" biçimi.

**Doğrulama (bu oturum):** taş atıldı, sıra bota geçti, ıstaka yakınlaştırıldı
— 14 taşın hiçbirinde **takılı vurgu yok**. Düzeltme çalışıyor.

---

## 3. GÖZLEM — "REKLAM" yer tutucusu masanın üstünde

Sağ üst çeyrekte büyük bir **REKLAM** kutusu duruyor (masa bandı). Istakayı
ve merkezi kapatmıyor, ama oyun masasının içinde duruyor.

**Kusur saymıyorum:** gelir kararı zaten "AdMob, masa bandı" yönünde
(bkz. gelir notları) ve yer tutucu hata ayıklama derlemesinde böyle görünür.
Yerleşim bir karar, ölçülmüş bir sorun değil.

---

## 4. YÖNTEM NOTU — değişim sayısı yine yanılttı

Yığından taş çekmek **%0,0 değişim** verdi; sayıya baksam "olmadı" derdim.
Başlığı yakınlaştırınca "taş çek · yığın 47" → **"taş at · yığın 46"**
olduğu görüldü: çekme OLMUŞTU. Kart oyunlarında tek taşlık fark,
küçültülmüş karede ölçülemiyor.

Kural: **değişim yüzdesi nereye bakacağımı söyler, ne olduğunu söylemez.**

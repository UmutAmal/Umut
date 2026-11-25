# OYNATMA RAPORU — night-hunt · 2026-10-15

**Koşul:** D — ben oynadım (emülatör, `tools/qa/oyna.py`).

---

## 1. SONUÇ: KOD KUSURU YOK — TASARIM/İLETİŞİM BULGUSU VAR

Çalışanlar: dalga sistemi · düşman yapay zekâsı (yaklaşıp saldırıyor) ·
cephane · can · OTO/ELLE nişan modu · ragdoll uzuv fiziği · av sayacı ·
puan · "AV BİTTİ" ekranı ve yeniden başlatma · Türkçe arayüz.

---

## 2. ÖLÇÜLEN BULGU — 20 İSABET, 1 ÖLDÜRME

Geçici `print` ile cihazdan okundu (6 saniye basılı tutma):

```
20 isabet · her biri 21 temel hasar
uzuv=2 (sol kol) ×10 · uzuv=1 (gövde) ×4 · ...
```

Sonuç ekranda: **PUAN 180 · "1 avlandı"**.

### Neden bu kadar verimsiz
`ragdoll.gd:51` çarpanları: **kafa 3,0 · gövde 1,0 · kol 0,6 · bacak 0,7**.
Düşman canı ≈100, tabanca hasarı 18-21. Yani:

| nereye | kaç isabet gerekir |
|---|---|
| kafa | **2** |
| gövde | 5 |
| kol | **8** |

Otomatik nişan çoğunlukla **kola** vuruyor ve hasar dört düşmana dağılıyor —
kimse eşiği geçmiyor.

### İletişim kusuru
Ekranın altında yazan ipucu: **"Tabanca · seçici öldürme — uzva nişan al"**.
Ama uzuvlar (kol 0,6 · bacak 0,7) **yavaşlatmak** için; öldüren **kafa**.
Yani oyun, oyuncuya kendi ödül yapısının TERSİNİ söylüyor.

Bu, bibo-bash'te bulduğumun aynı sınıfı: *oyun, hedefi ilerletmeyen eylemi
işaret ediyor.* Bellekteki kural da bunu önceden söylemiş:
*"öldürmekten ucuz olmayan yavaşlatma öldürmeye yenilir — night-hunt uzuv
sisteminde ölçüldü."* Şimdi aynı şey OYUNCU tarafından da görüldü.

---

## 3. ⚠ YANLIŞ ALARMIM — "hiçbir şey öldüremiyorum"

İlk beş denemede **DALGA 1 / PUAN 0 / 0 avlandı**. Kusur sandım.

**Değildi.** Her denemede açılışı beklerken ~20 saniye ateş etmeden duruyordum;
vampirler yaklaşıp canımı bitiriyordu, ben ancak ölmek üzereyken ateş
ediyordum. Hemen basılı tutarak yapılan temiz denemede **1 av · 180 puan**
geldi.

Yol boyunca bir yanlış okuma daha: **"OTO" düğmesine basınca otomatik nişanı
AÇTIĞIMI sandım** — düğme geçilecek modu gösteriyor, yani başlangıçta zaten
OTO'daydım ve ben onu KAPATMIŞIM. Düğmenin "ELLE" yazması bunu ele verdi.

---

## 4. ÖNERİLER (karar sahibinin)

1. Alt bardaki ipucu ödül yapısıyla **aynı şeyi** söylemeli: "kafaya nişan al
   — uzuvlar yavaşlatır" gibi.
2. Otomatik nişanın varsayılan hedefi **kafa** olmalı; şu an kola vuruyor.
3. İlk dalga oyuncuya ateş etmeyi öğretecek kadar yavaş başlamalı: açılıştan
   itibaren ~20 saniyede ölmek, ilk oturumun tamamını öğrenmeye bırakmıyor.

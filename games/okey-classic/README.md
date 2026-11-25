# Okey — offline Türk Okeyi

Normal Okey ve 101 Okey, beş zorluk seviyeli botlara karşı. Ağda birlikte oynama
**v1.1**'e planlandı (kullanıcı kararı).

## Mimari kararı: kural motoru saf model

`scripts/core/` içindeki her şey `RefCounted` — düğüm yok, sahne yok, çizim yok.
İki sebep:

1. **Test edilebilirlik** — kurallar sahne açmadan, kare beklemeden sınanır.
2. **Ağ hazırlığı** — LAN v1.1'e alındı. Oyun durumu saf veri ve `to_dict()`/
   `from_dict()` ile serileştirilebilir olduğu için ağ katmanı ÜSTÜNE oturur;
   görünüm ile mantık iç içe geçseydi v1.1'de baştan yazmak gerekirdi.

## Kural motorunda dikkat edilen yerler

Okey uygulamalarının en çok bozulduğu noktalar ve buradaki karşılıkları:

| tuzak | buradaki çözüm |
|---|---|
| Okey sabit taş sanılır | Okey her elde göstergeden türetilir; 13 → 1 sarması var |
| Sahte okey "okey taşı" sanılır | Sahte okey okey DEĞİLDİR ama joker gibi davranır |
| Gösterge sahte okey çıkarsa el kilitlenir | Dağıtımda sahte okey gösterge olamaz |
| `12-13-1` reddedilir | Geçerlidir. Ama `13-1-2` geçersizdir — sarma yalnız sonda |
| Kümede aynı renk iki kez kabul edilir | Reddedilir |
| Joker yerleşimi kombinatorik denenmez | Geri izlemeli bölümleme (`OkeyMeld._partition`) |
| 7 çift unutulur | Ayrı kazanma yolu olarak var, joker çifti tamamlayabilir |

## Zorluk: beş seviye, ölçülmüş merdiven

Zorluk **rastgele hata payı** değil, **değerlendirme kalitesi** ekseninde kurulu:
üst seviyeler eli gerçekten perlere bölerek değerlendirir, alt seviyeler yalnız
komşuluk sayar. Okeydeki gerçek beceri farkı budur.

| eşleşme | kazanma oranı |
|---|---|
| Kolay vs Acemi | %64.8 |
| Normal vs Kolay | %58.4 |
| Zor vs Normal | %64.6 |
| Uzman vs Zor | %61.7 |
| **Uzman vs Acemi** | **%77.3** |

Her bot AYRI ayarlanır — masada acemi ile uzman aynı anda oturabilir.

### Yolda ölçümün yakaladığı iki hata

1. **Botlar hiç el kapatamıyordu** — 40 elin 40'ı berabere, el sonunda taşların
   yalnız 1.9/14'ü perlenmiş. Sebep: `choose_discard` amaç fonksiyonu TERSTİ, işe
   yarayan taşı atıp çöpü tutuyordu. Düzeltince 8.6/14.
2. **Zorluk merdiveni sahteydi** — Zor, Normal'i yenemiyordu (%49.3) ve Uzman
   Zor'dan kötüydü (%45.7). Sebep: risk cezası (±2.0) el kalitesi farkından
   (~1–3) büyüktü ve iyi hamleyi eziyordu.

## Skinler: sıfır varlık

6 masa + 5 taş skini, PNG olarak değil renk/biçim VERİSİ olarak. Paket boyutu
küçük, her çözünürlükte keskin, ve kontrast ölçülebilir.

**Erişilebilirlik testi bir kusur yakaladı:** açık gövdeli skinlerde sarı taş
1.79:1 kontrastla okunmuyordu (gerek 3:1). Okeyde oyuncu taşın rengini okuyamazsa
yanlış per kurar — bu görsel tercih değil, oynanabilirlik kusuru. Ton korunarak
koyultuldu.

## Testler

```bash
games/okey-classic/tests/run_all.sh
```

| grup | kapsam |
|---|---|
| meld_test | 26 — okey belirleme, seri/küme, sarma, joker, 7 çift, takım |
| game101_test | 21 — per puanı, açılma barajı, işleme, ceza, eleme |
| save_test | 14 — kayıt/yükleme simetrisi + yüklenen oyun oynanabiliyor |
| skin_test | 26 — her skinde her rengin kontrastı |
| bot101_test | botların 101'de açılma oranı (%50) ve işleme sayısı |
| arrange_test | otomatik dizme taş kaybetmiyor mu, komşuluğu iyileştiriyor mu (%68) |

## Arayüz — çalışıyor

`scripts/ui/` altında, sıfır varlıkla:

- **Taş çizimi** (`tile_view.gd`) — gövde kabartması (üst-sol açık, alt-sağ koyu kenar),
  rakam ÜST YARIDA (gerçek okey taşında rakam ortada değildir), sahte okey yıldızı,
  ve o elin okeyi olan taşta köşe noktası (oyuncu okeyini elinde kaybetmesin).
- **Masa** (`table_view.gd`) — çuha + merkez aydınlığı, gösterge, yığın sayacı,
  ıstaka çıtası, üç rakip koltuğu. Sırası gelen koltuk vurgulanır.
- **İki sıralı ıstaka** — gerçek okey ıstakası iki katlıdır. Tek sıra 15 taşı ekrana
  sığdırır ama oyuncunun en çok yaptığı şeyi (taşları gruplayarak düşünmeyi) engeller.

Arayüzde yakalanan iki kusur: masa Control'ü sıfır boyutta kalıyordu (çapa henüz
uygulanmadan `refresh()` çağırdım — görünüm katmanı düzen turuna güvenmemeli), ve
ıstaka alt kenara yapışıyordu (telefonda gezinme çubuğu orayı yer).

## Referans araştırması — bu projede yöntem değişti

Kullanıcı gerçek okey uygulaması ekran görüntüleri gönderene kadar masayı
HAFIZADAN tasarlıyordum ve üç kez reddedildi. Araştırma sonrası düzelen yapısal
hatalar (bunlar tercih değil, YANLIŞTI):

| unsur | uydurduğum | referans |
|---|---|---|
| Taş | rakam yazan beyaz dikdörtgen | **rakamın altında renkli NOKTA** — okey taşının imzası |
| Rakipler | ıstaka / daire | fotoğraflı levha + süre çubuğu + puan |
| Istaka | düz renkli çıta | köşe demirli ahşap, iki kat, ön dudak |
| Çuha | düz yeşil | damask desenli |
| Gösterge | uydurma "altın kaide" | fiziksel oyunda balyanın üstünde, dijitalde destenin yanında |
| Eylemler | yok | yuvarlak turuncu düğmeler |

Kural araştırması da dört hata buldu (kaynaklar: altinstar.com, okeydeyim.net,
okey101cetele.com):

| kural | yazdığım | doğrusu |
|---|---|---|
| Hiç açmayanın cezası | 101 | **202** |
| Kazananın puanı | 0 | **−101** (puan düşer) |
| Çift açma | yoktu | **5 çift** |
| Çiftten bitme | yoktu | **8 çift** |
| 101'de açılmadan bitme | mümkündü | **yasak** |

## 101 gerçekten oynanabilir hale geldi

Üç işlevsel boşluk kapandı:

1. **Düğmeler çiziliydi ama bağlı değildi** — SERİ AÇ'a basınca hiçbir şey
   olmuyordu. Hepsi kurallara bağlandı; reddedilince SEBEBİNİ yazıyor.
2. **Botlar 101 oynamıyordu** — açılmıyor, işlemiyorlardı. Açılma oranı ölçümle
   %8 → %23 → %29 → **%50** çıkarıldı.
3. **Açılmadan bitirilebiliyordu** — kural dışıydı ve eller kimse açılamadan
   bitiyordu.

## Tamamlanan özellik listesi

| özellik | not |
|---|---|
| Normal Okey + 101 Okey | ayrı kural setleri, ayrı düğmeler, ayrı bitirme koşulları |
| 5 zorluk seviyeli bot | her bot AYRI ayarlanır; merdiven ölçüldü (Uzman-Acemi %77) |
| Botların 101 davranışı | açılma %50, işleme aktif |
| Kaydet / devam et | masanın tam durumu; "yeni el dağıtıldı" hilesi yok |
| 6 masa + 5 taş skini | sıfır varlık, kontrast denetimli, el sayısıyla açılır |
| Otomatik dizme | taş bütünlüğü teste bağlı (40/40), komşuluk %68 iyileşiyor |
| Sürükleyerek sıralama | 12 px eşikle dokunuştan ayrılır |
| Taş uçuş animasyonu | çekme, atma, bot hamlesi |
| Tur zamanlayıcı | 20 sn, son çeyrekte kırmızı, dolunca otomatik hamle |
| Çetele | el el geçmiş, renk kodlu, eleme sınırı vurgulu |
| İstatistik | el/galibiyet/seri/en iyi puan/süre + sonraki skin kilidi |
| Günlük bonus | ardışık gün serisi, ödül "el kredisi" (para ekonomisi yok) |
| Emoji tepkileri | 6 emoji; botlar DURUMA göre karşılık verir |
| Kazanma kutlaması | altın halka + 90 parça konfeti |
| Duraklatma menüsü | devam / çetele / istatistik / ses / ana menü |
| 5 adımlı öğretici | projektörle işaret eder, bir kez gösterilir |
| Ses | 371 CC0 dosya; seçimler perde yönü ölçümüyle |
| İkon + mağaza görselleri | oyunun kendi taş çiziminden render |
| Android AAB + iOS preset | diğer altı oyunla aynı yayın hattı |

## Kalan iş

- LAN (v1.1 — kullanıcı kararı)
- Turnuva/seri maç kipi
- Ses
- 101'de bot açılma/işleme davranışı (şu an botlar Normal Okey oynuyor)
- Mağaza varlıkları, ikon
- **v1.1:** aynı ağda oynama (ENet + UDP yayın keşfi; iOS'ta yerel ağ izni gerekir)

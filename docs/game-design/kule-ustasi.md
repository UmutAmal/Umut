# KULE USTASI — Oyun Tasarım Belgesi (GDD)

> **Çalışma adı.** Nihai ad `docs/LEGAL_IP_CHECK.md` adlandırma taramasından
> geçmeden mağaza listelemesine, paket adına ya da marka varlıklarına
> yazılmaz. "Tower"/"Bloxx"/"Stack" türevleri taramaya ÖN ELEMEDEN girmez:
> tür adları marka çakışması riskinin en yoğun olduğu yerdir.

Durum: **kapı geçildi, üretim açık.**
Özgünlük kapısı: `tools/qa/denge_kule.py` · çıktı
`/Volumes/ZA/.umuty-log/kule_kapi.txt` · günlük
`docs/YENI_PROJELER_ARGE.md` eki.

---

## 1. TEK CÜMLE

*Yıkmak kolay, dik tutmak zanaat: sallanan vinçten bırakılan katlarla
yıkılmadan yükselen bir bina.*

Sahibin cümlesi fantezinin **inşa** olduğunu söylüyor ("binayı YIKMADAN
kule dikme"). Devrilme bir ceza değil, kaçınılan bir son. Bu, türün geri
kalanından ilk ayrışma noktası: klonlarda yükseklik puandır ve düşmek
eğlencenin kendisidir.

---

## 2. KAPININ SÖYLEDİĞİ — VE TASARIMA NASIL GİRDİĞİ

Tür (Tower Bloxx / Stack ailesi) çözülmüş bir türdür: vinç sallanır,
dokun, taşan kısım kesilir, kule daralır. Klonların hiçbirinde oyuncunun
ZAMANLAMA dışında bir kararı yok. Stüdyo standardı §2.3b tek eksenli
mekaniği kapıya sokmaz; üç aday karar ekseni ölçüldü.

| aday | sonuç | ölçüm |
|---|---|---|
| D · İKİ VİNÇ | KALDI (0/3) | puanı yükseltti ama en iyi politika hep `nisanci` — var olan ekseni ÖLÇEKLİYOR |
| **E · KAT İŞLEVİ** | **GEÇTİ (2/3)** | σ=0,035 **+40,0** · σ=0,090 **+17,2** puan; en iyi politika `nisanci` → `plan` |
| F · RÜZGÂR | KALDI (1/3) | yalnız en hassas oyuncuda kazandırdı; σ büyüdükçe TABANIN ALTINA düştü (−24,8) |

### ⚠ E'nin üçüncü noktada düşmesi bir TASARIM TALİMATIDIR

σ=0,160'ta (zamanlaması dağınık oyuncu) kazanç **+0,0** ve en iyi politika
`nisanci`ye geri dönüyor. Yani **işlev dengesi acemi oyuncuya ölçülmüş bir
fayda sağlamıyor.** Buradan çıkan üç kural:

1. **İlk dakikalar saf zamanlamadır.** İşlev sistemi ilk kuleden itibaren
   zorunlu değildir; oyuncu nişan almayı öğrenmeden plan katmanı yük olur.
2. **İşlev sistemi kademeli açılır** (bkz. §6 İlerleme). Açılma koşulu
   yükseklik değil, HİZALAMA KALİTESİDİR — yani oyuncunun zamanlamayı
   öğrendiğinin kanıtı.
3. **Hiçbir kat işlevi bir katı ÇÖPE ÇEVİRMEZ.** İşlev, iyi yerleştirilmiş
   bir katın değerini artırır; kötü yerleştirilmiş bir katı kurtarmaz.
   Kapının ölçtüğü kazanç tam olarak budur ve tersi bir tasarım
   (yanlış işlev = ceza) `nisanci` politikasını geri getirir.

### ⚠ RÜZGÂR KALDI — AMA GÖRSEL OLARAK VAR

F ölçümde düştü; bu, rüzgârın oyunda hiç olmayacağı anlamına GELMEZ,
**bir karar ekseni olmayacağı** anlamına gelir. Rüzgâr zorluk kaldıracı
olarak (§5) kalır: salınımı hızlandırır, karar üretmez. Ölçüm bunu
destekliyor — F puanı düşürüyor ama politika sıralamasını değiştirmiyor,
yani saf zorluktur.

---

## 3. ÇEKİRDEK DÖNGÜ

```
vinç sallanır  →  tek dokunuş  →  kat düşer  →  temas
      ↑                                            ↓
   yeni kat  ←  işlev/puan güncellenir  ←  örtüşme kesilir
```

- **Tek dokunuş.** Girdi karmaşıklığı EKLENMEZ. Derinlik zamanlamadan ve
  (geç oyunda) hangi katı istediğinden gelir.
- **Örtüşme kadarı kalır,** taşan kısım kesilir. Örtüşme sıfıra inerse
  kule devrilir ve oyun biter.
- **Puan = yaşanabilir alan**, yerleşen katların genişlikleri toplamı.
  Yükseklik tek başına puan DEĞİLDİR. Tür klonlarının tamamında puan =
  yükseklik olduğu için ayrışma da buradadır.

---

## 4. KAT İŞLEVİ SİSTEMİ (geçen aday)

⚠ **BURADA YAZAN KURAL, KAPIDAN GEÇEN KURALIN TA KENDİSİDİR.** İlk taslakta
başka bir kural yazmıştım ("her 4 konut katına 1 asansör, dengesizse yarım
puan"); o kural ÖLÇÜLMEDİ. Kapının ölçtüğü şey `tools/qa/denge_kule.py`
içindeki modeldir ve oyun onu uygulamak zorundadır — yoksa kapının
verdiği "GEÇTİ" bu oyun için geçerli değildir.

### Ölçülen kural

Üç işlev vardır ve her katta oyuncu hangisini indireceğini SEÇER:

| işlev | hedef oran |
|---|---|
| **KONUT** | %60 |
| **ASANSÖR** | %25 |
| **SU** | %15 |

Puan çarpanı, üç oranın hedeflerinden **toplam sapmasıyla** belirlenir:

```
sapma   = Σ | sayac[işlev]/kat − hedef_oran[işlev] |
çarpan  = max(0,40 ·  1,35 − sapma × 0,80)
```

- Sapma 0 → **×1,35** (mükemmel dengeli kule)
- Sapma 1,0 → **×0,55**
- Taban (zemin) **×0,40**

Yani denge bir KAPI değil bir ÖLÇEKTİR: dengesiz kule puan kaybeder ama
oyun bitmez. Bu, §2'deki üçüncü kuralın ölçülmüş hâli — işlev kararı iyi
oyunu ödüllendirir, kötü oyunu cezalandırmaz.

⚠ **ORANLAR BİR TASARIM VARSAYIMIDIR.** Kapı bu üç sayıyı değil, bunların
karar üretip üretmediğini ölçtü. Oranlar değişirse kapı yeniden koşar.

### Öteki kat tipleri İŞLEV DENGESİNE GİRMEZ

GDD'nin hedefi sekiz görsel+davranış farklı kat tipi (beton · ahşap · cam ·
çelik · bahçe · reklam panosu · çatı katı · su deposu). Bunlardan yalnız
**üçü işlev taşır**; kalanlar görsel ve davranış (sürtünme, ağırlık,
kırılganlık) çeşitliliğidir. Sebep basit: işlev sayısını üçten beşe
çıkarmak ölçülen modeli değiştirir ve kapının sonucunu geçersiz kılar.
İşlev sayısı artırılmak istenirse **önce kapı yeniden koşar**.

### Ölçülen çekirdek sayılar (oyun bunları kullanacak)

```
TABAN_GENISLIK   1,0        VINC_MENZIL    1,35
BASLANGIC_HIZ    0,055      HIZ_ARTISI     0,0022 (kat başına)
EN_COK_KAT      60          devrilme eşiği örtüşme ≤ 0,02
```

## 5. ZORLUK — ÜÇ KALDIRAÇ, TEKİYLE YETİNİLMEZ

| kaldıraç | aralık | ne değiştirir |
|---|---|---|
| sarkaç hızı | yükseklikle artar | zamanlama penceresi daralır |
| rüzgâr | yükseklikle artar | salınım genliği ve asimetrisi |
| kat genişliği | tipe göre değişir | hata payı |

⚠ Tek kaldıraçlı zorluk eğrisi ölçülebilir biçimde sığdır: `denge_kule.py`
taban koşusunda yalnız sarkaç hızı artarken `sabit` kontrol politikası
σ=0,035'te %0,7 puan alıyor (sağlıklı), ama kule ortalama kat sayısı
σ=0,160'ta 45,2 → 23,9'a düşüyor; yani zorluğun tamamı oyuncunun kendi
hatasından geliyor. Üç kaldıraç, zorluğun oyuncu hatasına değil TASARIMA
bağlanması için var.

---

## 6. MODLAR VE İLERLEME

- **Sonsuz** — devrilene kadar. İlk üç kule saf zamanlama; işlev sistemi
  oyuncunun hizalama ortancası eşiği geçince açılır.
- **Hedefli** — "şu yüksekliğe şu kat sayısıyla, şu işlev dengesiyle çık".
  İşlev sisteminin asıl yaşadığı mod budur.
- **Günlük** — tohumlu rüzgâr; herkes aynı kuleyi diker.

⚠ **Günlük mod tohumlu olmalı ve tohum GÖRÜNMELİ** (`okey-classic` ve
`aurora-2048` ile aynı desen): oyuncular aynı günün kulesini
karşılaştırabilmeli.

---

## 7. HİS — HER OLAYDA EN AZ ÜÇ KANAL

| olay | görsel | ses | dokunsal |
|---|---|---|---|
| bırakma | vinç kancası açılır | kanca klik | hafif |
| temas (iyi hizalama) | toz halkası + kısa parlama | tok "otur" | orta |
| temas (kötü hizalama) | kesilen parça düşer | sürtünme + kırılma | sert |
| işlev dengesi sağlandı | kat pencereleri YANAR | akort yükselir | çift kısa |
| devrilme | eğilme açısı göstergesi kırmızıya döner | gıcırtı → çöküş | uzun |

- **bırak → temas < 80 ms.** Bunun üstünde girdi "geç kaldı" hissi verir.
- **Çöküş %100 okunur sebepli olmalı:** ekranda eğilme açısı göstergesi ve
  son katın kayma miktarı GÖRÜNÜR. Oyuncu neden devrildiğini tahmin
  etmemeli.
- Titreşim `haptic_on` ayarına BAĞLI (`umuty-titresim-ayari-calismiyor`
  künyesi: depoda 29 çağrı yerinin 19'u bu ayarı dinlemiyordu).

---

## 8. GÖRSEL SİSTEM VE BÜTÇE

⚠ **ÇİZİM BÜTÇESİ BU OYUNUN TASARIM KISITIDIR, SONRADAN OPTİMİZASYON
DEĞİL.** Depoda dört 3B oyun bütçeyi aşıyor ve §0z-jj'de dört hipotez
denenip kapatılamadı. Beşinci oyun o listeye eklenmeyecek.

| bütçe | hedef |
|---|---|
| çizim çağrısı | **≤200** |
| kare | ≤16,67 ms |
| metin kontrastı | ≥4,5:1 |
| dokunma hedefi | ≥88 px |

### ÖLÇÜLDÜ (2026-11-12) — prototip, telefon profili

| ekran | çizim çağrısı | üçgen | kare (CPU) |
|---|---|---|---|
| menü | 14 | 238 | 8,3 ms |
| 13 katlı kule | **69** | 1 966 | 8,3 ms |
| **45 katlı kule** | **68** | 1 884 | 8,3 ms |

⚠ **MALİYET KULE BOYUYLA ARTMIYOR** ve bu mimarinin tek iddiasıydı:
45 kat, 13 katla aynı maliyete çıkıyor. Sebep `GORUNUR_KAT` — ekranda en
çok on dört kat çiziliyor, altındakiler atlanıyor. "Artmamalı" yetmezdi;
ölçüldü.

⚠ Ölçüm MENÜDE DEĞİL DOLU KULEDE yapılır. İlk koşuda `perf.py` ana
sahneyi olduğu gibi açtı, oyun salonda başladığı için ölçülen şey menü
oldu (14 çağrı) ve bütçe "tamam" göründü. Menüyü ölçüp bütçeye tamam
demek, ölçülmeyeni ölçülmüş saymaktır. `main.gd` artık `QA_EKRAN` ortam
değişkenini okuyor; başsız araçlar istedikleri ekrandan başlatabiliyor.

Bunu mümkün kılan tasarım: **tek kule + sade arka plan.** Kat sayısı
arttıkça düğüm sayısı artmamalı — ekranın dışına çıkan katlar
birleştirilir (tek kabuk + tek doku), yalnız en üstteki birkaç kat canlı
kalır. Bu bir optimizasyon değil, kat sayısının sınırsız olduğu bir oyunda
TEK uygulanabilir mimaridir.

Kimlik: şehir gece silueti üstünde ışıklanan bir bina. İşlev dengesi
sağlandıkça pencereler yanar — yani **puan görsel olarak okunur**, sayı
okumaya gerek kalmaz. (Mozaik Sudoku'nun "boş yuva → oturmuş karo"
ilerlemesiyle aynı dil ailesi: ekran dolarken ışık kazanır.)

Kırmızı-yeşil tek başına anlam taşımaz: iyi/kötü hizalama hem renk hem
BİÇİM (toz halkası / kesilen parça) taşır.

---

## 9. KAPILAR

Oyun deponun mevcut kapılarına bağlanır — tercih değil, iskeletin parçası:
`run_tests` · `visual` (taban: ana · ayarlar · duraklat · künye) · `tasma`
(5 dil) · `ortusme` · `palet` · `tema` · `kaynak_baglilik` · `olu_anahtar`
· `his` · `anahtar`/`bicim` · `magaza` · `release_gate`.

Kabuk devralınır, yeniden yazılmaz: `addons/umuty_engine` (UiKit · Hareket
· SesBus · SesSeviye · Palet · Tipografi · SafeArea · HudBackdrop).

Oyuna özel kapı: **`denge_kule.py` sürüm kapısıdır.** Kat işlevi dengesi
ya da sarkaç modeli değişirse kapı yeniden koşar; `plan` politikası
`nisanci`yi geçmeyi bırakırsa özgünlük iddiası düşmüş demektir.

---

## 10. ÜRETİM SIRASI

1. Prototip — sanat yok, tek kat tipi, tek kaldıraç; §7'deki 80 ms ölçülür
2. Dikey dilim — üç kat tipi + işlev dengesi + çöküş okunurluğu
3. Kalite kapısı — çizim çağrısı ≤200 ÖLÇÜLÜR (sonra değil, burada)
4. Üretim — sekiz kat tipi, üç mod, beş dil
5. Alpha/Beta/Yayın — depo hattı


---

## 11. CİHAZDA DOĞRULAMA — ZORUNLU ADIM

⚠ **ON BİR KAPI YEŞİLKEN OYUN CİHAZDA OYNANMIYORDU.** Prototip
emülatöre ilk kez kurulduğunda menü açıldı, oyun ekranı geldi, vinç
sallandı — ve dokunmak hiçbir şey yapmadı. KAT sayacı 0'da kaldı.

Sebep tek satırdı: tam ekranı kaplayan `PayandaKuleView`
`mouse_filter = MOUSE_FILTER_STOP` ile kuruluyordu ve kökteki
`_gui_input` hiç çağrılmıyordu.

**Hiçbir kapı bunu göremezdi ve bu yapısal bir sınırdır:** depo
kapılarının tamamı ya KOD OKUR ya KARE YAKALAR. `qa_ekran` kancaları
bile modeli doğrudan sürüyor (`_durum.birak(...)`), girdi yolundan
geçmiyor. Yani "girdi çalışıyor mu" sorusunu ölçen bir kapı YOK.

**Kural:** her sürümde, kapılar yeşile döndükten sonra, emülatörde
`tools/qa/oyna.py` ile ELLE OYNANIR ve karelere bakılır. Sayaç
ilerlemiyorsa oyun yoktur — kapıların rengi ne olursa olsun.

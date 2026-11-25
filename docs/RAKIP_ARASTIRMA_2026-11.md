# EMSAL RAKİP ARAŞTIRMASI — 2026-11-25

Bu belge **yeni** bir taramadır: altı eksende (görsel · animasyon · ses · oynanış ·
psikolojik bağlılık · teknik) pazarın bugünkü en iyisini ölçer ve her eksende
bizim on bir oyunumuza neyin uygulanabilir olduğunu yazar.

**Var olan belgelerle ilişkisi** (tekrar değil, tamamlayıcı):

| Belge | Kapsam | Bu belge ne ekliyor |
|---|---|---|
| `docs/RAKIP_TARAMASI.md` | Oyun başına iskelet envanteri (okey, card-royale, …) | Ölçülmüş 2026 pazar sayıları ve eksen bazlı karşılaştırma |
| `docs/ASSET_SOURCING_CATALOG.md` | Varlık kaynak kataloğu | 2026-08-28 Quaternius lisans değişikliği ve doğrulama protokolü |
| `docs/COMPETITIVE_VISUAL_AUDIT.md` | Görsel denetim | Animasyon ve ses eksenleri |
| `docs/BENCHMARK_TARGETS.md` | Hedef sayılar | Eksen bazlı uygulama sırası |

**Yöntem sınırı:** Aşağıdaki sayılar kamuya açık 2026 raporlarından alınmıştır
(kaynaklar bölüm sonunda). Hiçbiri kendi oyunlarımızda ölçülmüş bir değer
değildir; bizim tarafımızdaki karşılıkları `tools/qa/*` araçlarıyla ayrıca
ölçülmelidir. Rakip uygulamaları indirip açmadım, ekran görüntüsü almadım.

---

## 1. Pazarın bugünkü tablosu

### 1.1 Elde tutma eşikleri (2026)

16.262 canlı oyun üzerinden küresel dağılım:

| Dilim | D1 | D7 | D30 |
|---|---|---|---|
| Alt %25 | %12,5–13,4 | %1,7–1,9 | <%0,5 |
| Medyan | ~%22 | <%4 | %0,68–0,79 |
| Üst %25 | >%30 | %6–7 | %1,6–1,8 |
| Üst %10 | ~%40 | %11–12 | — |
| Üst %1 | %64–68 | %25+ | %13–15 |

Tür bazında (ticari olarak ayakta kalan başlıklar):

| Tür | D1 | D7 | D30 |
|---|---|---|---|
| Match | %32,7 | %14,0 | %7,2 |
| Puzzle | %31,9 | %12,2 | %5,4 |
| Casino | %28,2 | %9,9 | %4,1 |
| RPG | %30,5 | %9,9 | %3,5 |
| Simülasyon | %30,1 | %8,7 | %3,0 |
| Strateji | %25,4 | %8,1 | %3,1 |
| Hyper-casual | %29,3 | %5,9 | %1,4 |

**Bizim için okuma:** on bir oyunun dokuzu Puzzle/Match/Casino komşuluğunda.
Yani kıyas çubuğu medyan değil, **D1 %32 · D7 %12–14 · D30 %5–7**. Medyanla
kıyaslamak kendini kandırmak olur.

Ölçüm tuzağı: "classic" ve "rolling" retention aynı kohortta %5,5 ile %16
arasında fark veriyor. Kendi ölçümümüzde hangisini kullandığımız yazılı olmalı,
yoksa iki rapor asla karşılaştırılamaz.

### 1.2 İş modeli kayması

- Hyper-casual indirme hacminde lider ama yıllık IAP geliri **$0,5 milyarın altında**.
- Hybrid-casual 2025'te IAP'te **%20 yıllık büyüme** ile tek anlamlı büyüyen segment.
- Puzzle, casual pazarının **%44'ünden** fazlası. "Sort / Screw / Block" hibritleri
  H1 2026'da ~**$600 milyon** IAP üretti.
- Voodoo gibi hyper-casual devleri meta katmanlara (ilerleme, koleksiyon, canlı etkinlik) kaydı.

**Sonuç:** on bir oyunun hiçbiri saf hyper-casual olmamalı. Hepsinin bir meta
katmanı olmalı; ama meta, çekirdek döngüyü yavaşlatmamalı ("accessible depth").

---

## 2. Görsel ekseni

### 2.1 Pazarın en iyisi ne yapıyor

- **Tek bakışta okunurluk** her şeyden önce geliyor: yüksek kontrast, kalın siluet,
  arka plandan ayrışan doygunluk. Subway Surfers'ın on beş yıl dayanmasının
  sebebi bu — ekran görüntüsü tek karede anlaşılıyor, bu yüzden TikTok/Shorts'ta
  kendiliğinden yayılıyor.
- **Adaptif HUD**: ikincil bilgi (para, bekleme süresi) soluyor, bağlam gelince
  beliriyor. Küçük ekranda kalabalık yerine bağlamsal görünürlük.
- **Başparmak önceliği**: birincil eylem ekranın alt yarısında.
- **Motion budget**: süsleme için animasyon azaltılıyor; orta segment cihazda
  kare hızını korumak, görsel parlaklıktan önce geliyor.

### 2.2 Bizde durum

`tools/qa/standards.py`, `figureground.py`, `malzeme.py`, `palet.py` bu ekseni
zaten ölçüyor. `batarya.py` yeşil. Eksik olan **hareket** ve **HUD önceliği**
ölçümü: hiçbir aracımız "ikincil bilgi ekranın yüzde kaçını kaplıyor" ya da
"birincil eylem başparmak eriminde mi" sorusunu sormuyor.

### 2.3 Uygulanabilir iş kalemleri

1. `tools/qa/hud.py` — ekran bölgesi ölçümü: birincil eylem düğmesinin merkezi
   ekranın alt %40'ında mı; HUD'un kapladığı alan %25'in altında mı.
2. `tools/qa/kontrast.py` — oyun içi metnin arka planına karşı kontrast oranı
   (WCAG 4.5:1 eşiği, büyük metinde 3:1).
3. On bir oyunun ana ekran görüntüsünü "tek karede anlaşılır mı" testine sok:
   gri tonlamaya çevrildiğinde birincil eylem hâlâ ayırt edilebiliyor mu.

---

## 3. Animasyon ekseni

### 3.1 Pazarın en iyisi ne yapıyor

2026'nın "game feel" öğretisi üç katmanlı bir hiyerarşi kuruyor:

1. **Girdi gecikmesi** — her şeyden önce. Girdi tamponlama (input buffering) ve
   coyote time, kontrolü "katı" değil "affedici" yapar. Ağ bekleyen eylemlerde
   bile görsel geri bildirim ilk karede tetiklenir.
2. **Okunur geri bildirim** — doğrusal hareket "robotik" sayılıyor; her hareket
   yavaşlayan/hızlanan eğri kullanıyor. Squash & stretch hacmi koruyor: inişte
   sıkışma, fırlatmada gerilme.
3. **Süs** — hit-stop (40–80 ms, 3–6 kare), ekran sarsıntısı (seyrek ve hızla
   sönümlenen), parçacık ve beyaz flaş.

Kritik ayrım: **hit-stop ve sarsıntı seyrek olmalı.** Her dokunuşta sarsıntı,
oyuncuyu yorar ve hareket hassasiyeti olan oyuncuda rahatsızlık yaratır.
2026 standardı: sarsıntı, haptik ve yoğun animasyon **kapatılabilir** olmalı.

### 3.2 Bizde durum

`tools/qa/tween.py`, `donma.py`, `hareket.gd`, `anim_kit.gd`, `zipla_pozu.gd`
var. Ama `anim_kit.gd` on bir oyunda **üç ayrı sürüm** (9 + 1 + 1 oyun) ve
`zipla_pozu.gd` yedi oyunda hiç yok. Yani animasyon dili oyunlar arasında
tutarsız.

### 3.3 Uygulanabilir iş kalemleri

1. `anim_kit.gd` tek kaynağa indir (`shared/godot/umuty_engine/`), oyunlar
   oradan okusun. Üç sürümün farkı belgelenip en yenisi taban alınsın.
2. `tools/qa/his.py` zaten "olay başına ≥3 kanal" ölçüyor ve TEMİZ. Buna
   **seyreklik** denetimi ekle: aynı olay 1 saniyede 3'ten fazla sarsıntı
   üretiyorsa uyar.
3. Ayarlar ekranına üç anahtar: `sarsıntı`, `haptik`, `yoğun animasyon`.
   Üçü de varsayılan açık, kapatılabilir. (`SHELL_HAPTIC` anahtarı zaten var;
   sarsıntı ve animasyon anahtarları yok.)

---

## 4. Ses ekseni

### 4.1 Pazarın en iyisi ne yapıyor

- **Çift master**: kulaklık ve dahili hoparlör için iki ayrı master profili.
  Hoparlör master'ında 80 Hz altı bas rafı kesilir, ~3 kHz'de orta-yüksek
  yükseltilir, stereo genişlik kısılır. Telefon hoparlörünün bası yoktur;
  tek master ikisinde de kötü çalar.
- **Ses sayısı sınırı**: eşzamanlı 16 ses tavanı — hem ucuz hem amiral gemisi
  yongada kararlılık için.
- **Ducking ve öncelik**: kritik uyarı ve diyalog asla arka planla maskelenmez.
- **Kesinti yönetimi**: çağrı/bildirim sonrası sesin geri gelmemesi, olumsuz
  yorumların en yaygın sebebi. iOS sistem bildirimi, Android `AudioManager`
  focus'u ayrı ayrı ele alınmalı.
- **Dokunma sesi önceden yüklenir**: dokunuş anında yükleme, algılanabilir
  gecikme demek.
- **Haptik + ses çifti**: haptik ağırlığı, ses karakteri taşır.

### 4.2 Bizde durum

`tools/qa/audio.py` sessizlik/tepe/ort dB ölçüyor; `icerik.py` havuz çeşitliliği
ve müzik sayısını sayıyor; on bir oyunun hepsi üç ölçütü geçiyor. Eksikler:

- Çift master profili yok — tek mix.
- Eşzamanlı ses tavanı hiçbir yerde tanımlı değil.
- Kesinti sonrası devam davranışı test edilmiyor.
- `audio.py` hedefleri yalnız 12 sahne; on bir oyunun tamamını kapsamıyor.

### 4.3 Uygulanabilir iş kalemleri

1. `default_bus_layout.tres` içine `Master_Speaker` ve `Master_Headphone`
   profili; ayarlardan seçilebilir ya da otomatik (kulaklık algılama yoksa
   varsayılan hoparlör).
2. `ses_bus.gd` içine eşzamanlı ses sayacı ve 16 tavanı.
3. `tools/qa/ses_kesinti.py` — `NOTIFICATION_APPLICATION_PAUSED` /
   `RESUMED` döngüsünde müzik ve efektin geri geldiğini doğrular.
4. `audio.py` TARGETS'ı on bir oyunun ana sahnesini kapsayacak şekilde genişlet.

---

## 5. Oynanış ekseni

### 5.1 Tür bazında pazarın en iyisi

**Okey / taş-rummy (okey-classic).** İki kutup var: (a) Türkiye merkezli
sosyal-kumar iskeleti — çip ekonomisi, oda/masa, sesli sohbet; (b) Batı merkezli
lisanslı Rummikub — sade, reklamsız, turnuva odaklı. 2026 Q3'te Yalla'nın oyun
geliri **$38,4 milyon** (+%13,7 yıllık), `101 Okey` ödeyen kullanıcı sayısı
**%30+** arttı. `101 Okey Plus` haftalık **$133K** ve 1 milyon+ haftalık aktif.
Bizim okey-classic'te yalnız kural motoru + bot katmanı var; iki iskeletin
hiçbirine sahip değil.

**Solitaire / kart koleksiyonu (card-royale).** `Disney Solitaire` ilk yılında
**$230,9 milyon** brüt harcama, Mart 2026'da aylık rekor **$34,1 milyon`.
`Solitaire Grand Harvest` aynı dönemde **$14M → $6,3M**'e geriledi.
`Candy Crush Solitaire` **~$1M/ay**'da plateau yaptı. Fark: seviye tabanlı
bulmaca, temalı çıkartma ve etkinlik katmanı. Bizim card-royale'de 56 oyun
varyantı var ama meta katman yok.

**Sudoku (sudoku-mozaik).** Yüksek performanslı casual puzzle hedefi
**D1 %40 · D7 %20 · D30 %10**. Kazanan desen: günlük görev bir "sakin ritüel"
olarak tasarlanır; yordamsal üretim + insan küratörlüğü karışımı; bildirimler
kullanıcı davranışına göre zamanlanır; seri sistemi ara sıra kaçırılan günü
cezalandırmaz. Para kazanma: banner yok, interstitial + ödüllü; kıdem bazlı
interstitial bekleme süresi (yeni kullanıcı 120 sn, sadık kullanıcı 90 sn).

**Merge (bibo-market).** `Merge Mansion` 2023'te plateau yedi, 2024–2025'te
etkinlik sıklığını artırarak toparlandı. Etkinlik ekosistemi üç katmanlı:
çekirdek döngü etkinlikleri, ayrı tahtalı meta etkinlikler, "feature-as-event"
(yeni mekaniği kalıcılaştırmadan önce etkinlik olarak test etme).

**Tower stacking (bibo-tumble).** Oturum 15–60 saniye. Başarısızlık ile yeniden
deneme arası süre minimumda. "Perfect stack" serisi blok genişletiyor ya da
çarpan veriyor. Zorluk kodlanmıyor, oyuncunun performansından türüyor (akış
hâli). Kalıcılık "bir tur daha" tetikleyicisinde; liderlik tablosu ve hayalet
tekrar kişisel gelişimi görünür kılıyor.

**Endless runner (bibo-dash).** Subway Surfers on beş yıldır ayakta: üç şerit,
saniyeler içinde anlaşılan çekirdek, "stumble" mekaniği (çarpmak turu bitirmiyor,
yavaşlatıyor) — hayal kırıklığı yaratmadan gerilim. Üç haftada bir World Tour
ile aynı mekanik, yeni bağlam.

**Top-down shooter (night-hunt).** Archero hattı: tek joystick, otomatik ateş,
koşu içinde rastgele yetenek yığma, koşular arası ekipman meta'sı. "Roguelike
2.0" olarak yetenek nadirliği ayarlanabilir ve tempo daha hızlı.

**2048 (aurora-2048).** Pazar "2248" varyantlarına kayıyor: zincir birleştirme
ve çapraz bağlantı, ızgara kısıtı olmadan akış hissi. Top 30 uygulama 30 günde
~**2,7 milyon** indirme. Blok bulmaca türünün %98'i reklamlı; standart model
ücretsiz + ~$2,99 reklam kaldırma.

### 5.2 Bizde ortak eksik

On bir oyunun hiçbirinde **canlı etkinlik (LiveOps) altyapısı** yok. Pazarın
2026'daki en büyük ayrıştırıcısı bu: Merge Mansion'ı plateau'dan çıkaran,
Subway Surfers'ı on beş yıl ayakta tutan şey. İçerik üretimi değil, **aynı
içeriğin yeniden çerçevelenmesi**.

### 5.3 Uygulanabilir iş kalemleri

1. `shared/godot/umuty_engine/scripts/etkinlik.gd` — tarih aralıklı etkinlik
   tanımı, ödül tablosu, katılım sayacı. Sunucu gerekmez: yerel tarih + imzalı
   içerik dosyası yeterli.
2. Her oyuna tek bir "haftalık meydan okuma" — yeni mekanik değil, mevcut
   döngünün tohumlanmış varyantı (aynı tohum = aynı tahta).
3. card-royale için seviye tabanlı meta katman (Disney Solitaire'in ayrıştırıcısı).
4. sudoku-mozaik için kıdem bazlı interstitial bekleme süresi.

---

## 6. Psikolojik bağlılık ekseni

### 6.1 Pazarın kullandığı çerçeve

Alışkanlık döngüsü: **Tetik → Eylem → Değişken ödül → Yatırım**.

- **Değişken ödül** sabit ödülden daha güçlü, çünkü belirsizlik beynin
  alışmasını engelliyor.
- **Kayıptan kaçınma** serilerin asıl motoru: seri uzadıkça "ödül kazanmak"
  değil "kaybetmemek" için oynanıyor.
- **Seri çöküşü** önlenmeli: "dondurma" (freeze) mekanizması seriyi taahhüt
  aracı tutar, churn sayacına çevirmez.
- **Hedef-eğim etkisi**: hedefe yaklaştıkça çaba artar. "Ödüle 2 gün" yazmak,
  "14 günün 12'si tamam" yazmaktan istatistiksel olarak daha etkili — çünkü
  farkı vurguluyor, geçmişi değil.
- **Bahşedilmiş ilerleme**: önceden damgalanmış giriş kartı, geçişin 3.
  seviyeden başlaması.
- **Zeigarnik etkisi**: bitmemiş görev, bitmişten daha çok motive eder.

### 6.2 Uyarı: aşırı kullanım ters teper

2026 literatürü "etkinlik yorgunluğu" ve "FOMO tükenmesi"ni açıkça yazıyor:
kaçırma kaygısı oyuncuyu tamamen bırakmaya götürüyor. Sürdürülebilir tasarım,
bir etkinliği kaçırmanın kalıcı ceza olmadığı bir ritim istiyor.

Ayrıca düzenleyici baskı var: Belçika ve Hollanda loot box'ı kumar sayma
yönünde denedi; Güney Kore Mart 2024'ten beri eşya olasılığı açıklaması
zorunlu tutuyor.

### 6.3 Bizde durum

`ad_bus.gd`, `iap_bus.gd`, `gorev_zinciri.gd`, `koleksiyon.gd` var. Ama:

- Günlük seri (streak) mekaniği hiçbir oyunda yok.
- "Dondurma" yok.
- Hedef-eğim çerçevelemesi yok (ilerleme "12/14" biçiminde).
- Loot box / olasılık açıklaması hiçbir oyunda yok — ve olmadığı için
  düzenleyici risk de yok. Bu korunmalı.

### 6.4 Uygulanabilir iş kalemleri

1. `seri.gd` — günlük seri + dondurma hakkı (ayda 2). Seri kırıldığında
   ilerleme sıfırlanmaz, bir kademe düşer.
2. İlerleme metinlerini "kalan" biçimine çevir: `%d gün kaldı`.
3. `gorev_zinciri.gd` içine bahşedilmiş ilerleme (ilk görev önceden %30 dolu).
4. Olasılık açıklaması gerektiren hiçbir mekanik eklenmesin; ödüller deterministic
   kalsın. Bu bir kısıt, tercih değil.

---

## 7. Teknik eksen

- Godot 4 mobilde en pahalı üç şey: aşırı çizim (overdraw), doku belleği,
  ve her karede tahsis. `tools/qa/perf.py` kare süresini ölçüyor ama yalnız
  bu Mac'te; telefonda temsil etmiyor (araç bunu kendi yazıyor).
- `standards.py` 300 saniyede bitmiyor — ağır kapı. Tam koşu için ayrı bütçe
  gerekiyor.
- `run_tests.py` en kötü durumda ~1 saat (`course_bot` 1200 sn,
  `paket_kaniti` 1800 sn). Hızlı mod ve proje paralelliği yok.

**İş kalemi:** `run_tests.py --fast` — `UZUN_TESTLER`'i atlayan, günlük
geliştirme için 5 dakikanın altında biten mod. Tam koşu yayın öncesi kalır.

---

## 8. Telif güvenli kaynak planı

Kullanıcı kısıtı: **telif kritik; kaynak internetten alınabilir ya da daha
iyisi bilgisayarda üretilebilir.** Aşağıdaki plan bu kısıta göre kurulmuştur.

### 8.1 Lisans durumu (2026-11 doğrulaması)

| Kaynak | Lisans | Ticari | Atıf | Kısıt |
|---|---|---|---|---|
| Kenney | CC0 | ✓ | gerekmez | Kenney logosu kullanılamaz |
| Poly Haven | CC0 | ✓ | gerekmez | otomatik kazıma yasak |
| ambientCG | CC0 1.0 | ✓ | gerekmez | — |
| Quaternius | **QAL v1.0** (2026-08-28'den beri) | ✓ | gerekmez | §3(a): varlığın kendisi yeniden dağıtılamaz/satılamaz |
| OpenGameArt / Sketchfab / Poly Pizza | değişken | doğrula | doğrula | tek tek doğrulanmalı |

**Kritik:** Quaternius 2026-08-28'de CC0'dan QAL v1.0'a geçti. Lisans geriye
yürümüyor — o tarihten önce indirilen paketler eski CC0 koşullarına bağlı.
Bu yüzden her paketin **indirme tarihi ve o günkü lisans dosyası** saklanmalı.
Depoda `assets/quaternius/` zaten `.gitignore`'da ve gerekçesi yazılı
(QAL §3(a) + 2,2 GB). Bu karar doğru.

### 8.2 Öncelik sırası

1. **Kendi üretimimiz** (en güvenli). `tools/assets/muzik.py` bunun kanıtı:
   altı özgün parça, üçüncü taraf yükümlülüğü yok. Aynı yaklaşım görsel ve
   ses efekti için de kurulabilir.
2. **CC0** (Kenney, Poly Haven, ambientCG) — atıf yükümlülüğü yok, ticari
   serbest, tek kısıt logo.
3. **QAL v1.0** (Quaternius) — kullanılabilir, ama varlık paketi olarak
   dağıtılamaz. Sevk edilen oyunun içinde kalmalı.
4. **Değişken lisanslı platformlar** — yalnız tek tek doğrulanarak, lisans
   dosyası yerel olarak saklanarak.

### 8.3 Doğrulama protokolü (her yeni varlıkta)

Her üçüncü taraf varlık için depoda bir kayıt satırı:

```
| kimlik | dosya yolu | kaynak URL | lisans | indirme tarihi | lisans dosyası yolu |
```

`games/bibo-bash/assets/LICENSES/README.md` bu biçimin çalışan örneği.
2026-11-25'te bulunan kusur tam da bu kaydın eksik uygulanmasıydı: müzik
klasöründeki `LICENSE.txt` altı `.mp3`'ü Kevin MacLeod'a atfediyordu, oysa
dosyalar `.ogg` ve kendi üretimimizdi. Kayıt doğruydu, kopya yanlıştı.

**Kural:** lisans metni tek yerde tutulur, diğer yerler ona **referans**
verir. İkinci bir kopya yazılmaz.

### 8.4 Yapılmaması gerekenler

- Üçüncü taraf varlığı "benzerini yaptım" diyerek yeniden üretmek (türev risk).
- Marka adı, gerçek kişi benzerliği, ünlü yayıncı görseli — `asset_manifest.json`
  içindeki `banned_material` listesi zaten bunu yasaklıyor.
- AI ile üretilen varlığı, eğitim verisinin lisansı doğrulanmadan ticari
  pakete koymak. Poly Haven AI eğitimine izin veriyor; Pixabay, Sonniss ve
  Poly Pizza kısıtlıyor.

---

## 9. Öncelik sırası (etki / emek)

| # | İş | Eksen | Emek | Gerekçe |
|---|---|---|---|---|
| 1 | `seri.gd` + dondurma | Psikoloji | Küçük | Tek başına D7'yi en çok etkileyen mekanik |
| 2 | `etkinlik.gd` + haftalık meydan okuma | Oynanış | Orta | Pazarın 2026'daki ana ayrıştırıcısı |
| 3 | `anim_kit.gd` tek kaynak | Animasyon | Orta | Üç sürüm tutarsızlığı kapanır |
| 4 | Sarsıntı/haptik/animasyon anahtarları | Animasyon + UX | Küçük | Erişilebilirlik 2026'da zorunlu |
| 5 | Çift master ses profili | Ses | Orta | Telefon hoparlöründe ölçülebilir kazanç |
| 6 | `run_tests.py --fast` | Teknik | Küçük | Günlük döngüyü 1 saatten 5 dakikaya indirir |
| 7 | `hud.py` + `kontrast.py` | Görsel | Orta | Ölçülmeyen iki eksen kapanır |
| 8 | card-royale seviye meta katmanı | Oynanış | Büyük | Disney Solitaire'in ayrıştırıcısı |

---

## 10. Kaynaklar

Elde tutma: innovecsgames.com (2026-10-30) · galaxy4games.com (2026-09-29) ·
vectraplay.com (2026-08-28) · gamigion.com (2026-06-17) · investgame.net
2026 benchmark PDF.
Pazar: naavik.co (2026-08-23) · appmagic.rocks H1 2026 casual raporu ·
mebgames.com (2026-11-05) · azurgames.com (2026-08-25).
Oyun hissi: cedi-studio.com (2026-11-03) · manuelsanchezdev.com (2026-10-20) ·
egmatic.com (2026-07-09) · developer.apple.com HIG motion.
Ses: sfxmaker.org (2026-10-11) · musicpromptai.com (2026-11-19) ·
softsapien.com (2026-06-22).
Okey: sensortower.com TR Q1 2026 · fool.com Yalla Q3 2026 transkripti ·
pocketgamer.biz (2026-08-13).
Solitaire: pocketgamer.biz (2026-04-17) · appfigures.com.
Sudoku: sunstoneapps.com (2026-08-11) · moxrex.com (2026-06-21) ·
felixbraberg.substack.com (2026-06-23).
Merge: appmagic.rocks · naavik.co · udonis.co.
Stacking: mobexer.com (2026-11-18) · mobileups.com (2026-03-23) ·
ikalabgames.com (2026-11-06).
Runner: pocketgamer.biz (2026-10-20) · mobxio.com (2026-11-14) ·
globalgamesforum.com (2025-08-26).
Shooter: mobilegamereport.com (2026-05-06) · playtruffle.com (2026-10-12).
2048: appbrain.com · onirealms.com (2026-09-25) · freetoplaypuzzles.com (2026-03-21).
Psikoloji: teemo.dev · gamerorbis.com (2026-07-21) · sensortower.com ·
dispatch.digia.tech (2026-06-23).
UX: 10turtle.com · wandr.studio (2026-07-01) · lacnova.com (2026-11-16) ·
originux.com (2026-11-06).
Lisans: polyhaven.com/license · quaternius.com/license.html ·
futigo.io (2026-11-15) · lucky.graphics (2026-10-16).

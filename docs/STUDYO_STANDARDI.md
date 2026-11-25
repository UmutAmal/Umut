# UMUTY ÜRETİM SÖZLEŞMESİ

> **Bu belge bağlayıcıdır.** 2026-09-27'de sahibi tarafından onaylandı.
> Bundan sonra üretilen her oyun bu sözleşmeye tabidir. Gerekçeleri ve
> kaynakları: `docs/STUDYO_ARASTIRMASI.md`.

Gerçek stüdyoların (Rockstar · Nintendo · Valve · Supercell · Playrix)
pratiklerinden sabitlenmiş kural seti. **Bir aşama, kapısı geçilmeden bitmiş
sayılmaz.**

---

## 0. DEĞİŞMEYEN KURALLAR

Bunlar her şeyin üstündedir.

1. **Eğlence şartnamedir, özellik değil.**
   *Iwata: "Bu iş eğlenceli değilse neden yapıyoruz?"* Eğlence sonradan
   eklenmez; bütün makinenin hizmet ettiği şeydir.

2. **Form işlevi izler.**
   *Miyamoto.* Önce mekanik oturur, görünüş ondan türer. **Prototipte sanat
   yoktur; eğlence kapısı geçilmeden tek piksel sanat üretilmez.**
   Bu programda tersi dört kez denendi ve dördünde de reddedildi.

3. **Oynatma testi arkadan izlenerek yapılır.**
   Açıklama yok, müdahale yok. Not edilen şey oyuncunun **neyi anlamadığı**.

4. **Her parça bütünle ilişkisi içinde denetlenir.**
   *Rockstar.* Bir kusur düzeltilince aynı desen tüm depoda aranır
   (`tools/qa/desen.py`).

5. **Her yeni denetim karşı sınamayla doğrulanır.**
   Kusur geri konup testin düştüğü görülmeden "çalışıyor" denmez.

6. **Plan, barı tutturana kadar yeniden yazılır.** Tarih değil bar belirler.

7. **Ölçülemeyen iddia edilmez.** Ses duyulamıyorsa, eğlence yaşanamıyorsa
   bu her teslimde yazılır. Yargı sahibinindir.

8. **ÖLÇÜT, SANATI DEĞİŞTİRMEDEN ÖNCE DOĞRULANIR.**
   Bir sayı kötüyse, ilk soru "sanatı nasıl düzeltirim" DEĞİL, **"bu araç
   gerçekten iddia ettiği şeyi mi ölçüyor"** olmalıdır.

   Gerekçe uydurma değil, bu depoda ÖLÇÜLDÜ. 2026-10-02'de tek oturumda
   DÖRT ölçüm kusuru bulundu ve dördü de aynı aileden — araç bir şey
   ölçtüğünü sanıyor, başka bir şey ölçüyordu:

   | araç | sandığı | ölçtüğü |
   |---|---|---|
   | `ortusme.py` | panel panelin üstüne taşmış | panelin kendi düğmesi (8/8 sahte FAIL) |
   | `figureground` | ekran/albedo oranı | doğrusalı gama-kodluya bölüyordu (2,4× sahte fark) |
   | `figureground` | figür vs zemin | **tahta vs tahta** (gizleme hiyerarşik) |
   | `figureground` | figür vs zemin | **figür vs komşu figür** (bitişik yerleşimde) |

   **Bedeli sanata işlendi:** bibo-market'in oyun tahtası, `figureground`'un
   bozuk ölçümünü ("2,3:1, eşik 3:1") tatmin etmek için değer bandının
   tabanına indirilmiş ve aylarca neredeyse siyah kalmıştı. Araç onarılınca
   AYNI SANATLA gerçek kontrast **5,60:1** çıktı — eşiğin neredeyse iki
   katı. Oyun, var olmayan bir kusuru düzeltmek için karartılmıştı.

   **Ölçüt yanlışsa, ona göre yapılan sanat da yanlış olur — ve sanat
   kusuru ölçüm kusurundan çok daha uzun yaşar.**

   İki pratik kural:
   - **Referans sınaması.** Bir ölçüt, gözle bakınca kusursuz olan
     REFERANS işi (bu depoda aurora-2048) başarısız sayıyorsa, kusur
     sanatta değil ölçüttedir. Aurora `figureground`'da 5/16 düşüyordu;
     ölçüt onarılınca 16/16 geçti ve hiçbir piksel değişmedi.
   - **"Hepsi düştü" bir sonuç değil, bir uyarıdır.** Sekizde sekiz oyunun
     aynı kapıda düşmesi, sekiz ayrı kusurdan çok daha büyük olasılıkla
     tek bir ölçüt kusurudur.

---

9. **BİR DENETİMİN ✓'Sİ, KAÇ ŞEY ÖLÇTÜĞÜNÜ SÖYLEMİYORSA BİLGİ TAŞIMAZ.**

   8. kuralın kardeşi ve ondan daha sinsisi: orada araç YANLIŞ şeyi
   ölçüyordu, burada **hiçbir şey** ölçmüyor ve yine yeşil veriyor.
   Yanlış ölçüm er geç kendini ele verir (sayı tuhaftır); sıfır ölçüm
   **asla** ele vermez, çünkü çıktısı mükemmel bir rapordan ayırt edilemez.

   Bu depoda ölçüldü (2026-10-03, `tools/qa/standards.py`):

   | kusur | görünen | gerçek |
   |---|---|---|
   | `ScreenGlow` modal sanıldı | `contrast ✓` | 8 metnin 8'i ölçüm dışı — üç oyunda |
   | oynanış sondası hiç çağrılmadı | tüm tablo | yalnız ANA MENÜ ölçülüyordu |
   | kare süresi 60 Hz'e yapışmış | "1,0× pay, riskli" | sınır okunuyordu, maliyet değil |

   Üçü de aynı aileden: **araç bir şeyi ölçebiliyor ama ölçmüyor, ve
   ölçmediğini ✓ diye raporluyor.**

   Üç pratik kural:
   - **Sıfır ölçüm bulgudur.** Denetlenecek aday varken hiçbiri
     ölçülemediyse rapor bunu `✓` değil **FAIL** olarak yazar.
   - **Yazılan her bayrak kullanılmalı, yoksa silinmeli.** `play=True`
     yazıldı, "ASIL ölçüm budur" diye belgelendi ve hiç çağrılmadı;
     `shoot.gd` aynı tuzağa düşüp "koşulsuz hâle getirildi" demişti —
     ders taşınmamıştı. **Varsayılanı doğru olan bayrak, doğru
     belgelenmiş bayraktan iyidir.**
   - **Sınıra yapışmış ölçümden hüküm verilmez.** En kötü örnek tam olarak
     bir sınır değerine eşitse (tazeleme periyodu, zaman aşımı, tampon
     boyu), ölçülen şey yük değil sınırdır. Gürültülü ölçüm gibi davran:
     *hüküm verilmedi.*

10. **ÖLÇMEDEN ÖNCE DOĞRU SAHNEDE OLDUĞUNU DOĞRULA.**

    9. kuralın en pahalı alt türü, ve bu depoda **beş kez** yaşandı:
    `visual.py` · `shoot.gd` · `tasma.gd` · `standards.py` · ve
    `figureground.gd` (2026-10-10). Hepsinde araç oynanış yerine **ANA
    MENÜYÜ** ölçtü ve rapor normal göründü.

    Menü ölçümü neden fark edilmiyor: 3B sahne menünün arkasından sızıyor,
    yani ekranda figürler GÖRÜNÜYOR. Araç "sahne boş" demiyor; makul bir
    tablo üretiyor. `figureground`'da ölçüm koşular arasında 59 ile 0
    arasında zıpladı ve hiçbir ayar bunu açıklamadı — sebep ancak **taban
    karesi diske yazılıp gözle bakılınca** göründü.

    - **`qa_play()` çağırmak yetmez, SONUCU doğrulanır.** `GameShell`
      menüyü gizlediği için menünün görünürlüğü doğrudan sinyaldir.
      Açıksa yeniden dene; açılmıyorsa ölç**me** ve hatayı adıyla bildir.
    - **Perde sondası, boyanan şeyi okumalı.** `modulate.a` yalanı:
      bibo-bash'in vinyeti tam ekran bir `ColorRect`, rengi varsayılan
      BEYAZ (alfa 1,0), gerçekte boyadığı shader'ın köşe karartması.
      Sonda her koşuda `pay=1,00` dedi — **sabit sinyal, sıfır bilgi.**
    - **Bir ölçüm açıklanamayan biçimde oynuyorsa, ayar arama — BAK.**
      Beş settle değeri denendi ve hiçbiri açıklamadı; tek kare yetti.

11. **BİR ÖLÇÜNÜN ORTALAMASI, ÖLÇTÜĞÜ ŞEYİ SEYRELTİYORSA BİLGİ TAŞIMAZ.**

    bibo-bash'te kontrast kazancının sanat bedeli ölçülürken (2026-10-10):

    | ölçüm alanı | doygunluk kaybı |
    |---|---|
    | meydan bölgesi ortalaması | **−%2,8** (önemsiz görünür) |
    | yalnız PROP pikselleri | **−%38** (kabul edilemez) |

    Prop'lar kadrajın küçük kısmı; bölge ortalaması bedeli neredeyse tamamen
    yuttu. Aynı değişiklik ortalamaya göre "bedava", hedefe göre "yıkıcı".

    **Kural:** bir değişikliğin bedeli, DEĞİŞTİRDİĞİ piksellerde ölçülür —
    kadrajın tamamında değil. Ortalama alınacaksa önce hedef ayrılır.

13. **HEPSİ AYNI YÖNDE İHLAL EDİYORSA ŞÜPHELİ OLAN EŞİKTİR.**

    Kapı tablosunda *"kahraman karakter 1.500-5.000 üçgen"* satırının
    "ölçen" sütununda yıllarca **"varlık denetimi"** yazdı — bir araç adı
    değil, bir niyet. Araç yazılınca (2026-10-11, `tools/qa/ucgen.py`) ilk
    koşuda çıktı: dört oyundaki **39 kahraman modelinin 39'u da TAM 72
    üçgen** — altı kutudan oluşan blocky rig.

    39 varlığı "kusurlu" diye raporlamak yanlış olurdu. Varlıklar doğru;
    **ölçüt yanlış hedefe kurulmuş.** Bant gerçekçi bir kahraman varsayan
    mobil araştırmasından geliyor; bu oyunlar blocky.

    - **Tek yönlü ve toplu sapma, eşiği sorgulatır.** Bir ölçütün ihlal
      oranı %100'e yaklaşıyorsa ilk hipotez "ürün bozuk" değil, "eşik bu
      ürüne kurulmamış" olmalıdır.
    - **Bir eşiğin AMACI başka bir kapıyla doğrudan ölçülüyorsa, o eşik
      vekildir ve devredilebilir.** Alt sınırın amacı siluetin okunması;
      bunu `figureground.py` ve `silhouette.py` ZATEN doğrudan ölçüyor.
      Vekil ölçüt, doğrudan ölçümün yanında gereksizdir.
    - **İki uç ayrı hüküm alır.** Üst sınır aşımı KUSURDUR (bellek, iskelet
      maliyeti); toplu alt-sınır sapması EŞİK SORUSUDUR. İkisini aynı
      çıkışa bağlamak bir sanat kararını hata gibi gösterir ve her koşuda
      39 satır bağıran bir kapı okunmaz hâle gelir — okunmayan kapı yok
      kapıdır.

12. **BİR ÖLÇÜTÜN ÖDÜLLENDİRDİĞİ ŞEY, SANATIN İSTEDİĞİ ŞEY OLMAYABİLİR.**

    bibo-bash'in kontrast kuyruğu için **sekiz** yaklaşım denendi ve sekizi
    de ölçülüp reddedildi (ortam ×3 · parlaklık hedefleme · kör zemin
    süpürmesi · kaynakta süs bantlama · şehir bantlama · sabit eşik oynatma
    · kenar ışığı genişletme · ışıma tabanı).

    Sekizinin ortak kusuru teşhis edilince göründü: **hepsi bir parlaklık
    kaldıracıydı.** Kontrast ölçüsü parlaklığı ödüllendirir; prop'un kimliği
    ise doygunluktadır. Albedo zaten KAHRAMAN bandının tepesindeyse yukarı
    itmenin tek yolu **rengi ağartmaktır** — ölçü yeşile döner, oyun solar.

    - **Kontrast bir ÇİFTİN özelliğidir.** Ortam ışığını yükseltmek figürle
      birlikte zemini de kaldırır; oran kıpırdamaz. Tek taraf değişmeli.
    - **Teşhis, denemeden ÖNCE gelir.** Sekiz denemenin sekizi de "başarısız
      figür kim, hangi yönde başarısız" sorusu sorulmadan yapıldı. Soru
      sorulunca cevap tek tabloydu: albedo normal, parlaklık yedi kat düşük
      → kusur malzemede değil **aydınlatmada**.

---

### 0.N MALZEME DÖNÜŞÜMÜ, O MALZEMEYİ İNCELEYEN HER SİSTEMİ KÖRLEŞTİRİR

Bir malzemeyi **tür değiştirerek** dönüştüren her geçiş (örn. `stylize.gd`
`StandardMaterial3D` → `ShaderMaterial`), o malzemeye bakarak karar veren
her sistemi sessizce devre dışı bırakır. `as StandardMaterial3D` yazan kod
`null` alır ve ya "bilinmiyor" der ya temkinli dalına düşer. **Hata yok,
uyarı yok, sayaç bile artabilir.**

**ÖLÇÜLDÜ (2026-10-15, bibo-bash):** `stylize.gd` taşınınca 5690 yüzey
`ShaderMaterial` oldu; `LodUtil._isik_sacan()` içindeki
`if sm == null: return true` hepsini "ışık saçan" sayıp mesafe kesmesinden
muaf tuttu. A/B ölçümü:

| | mesafe kesmesi uygulanan | sonuç |
|---|---|---|
| stilize kapalı | 8312 yüzeyin **7838**'i | PASS |
| stilize açık | yalnız **2148**'i | FAIL |

Asıl zarar kapıda değil: **sahnenin %70'i her mesafeden çizilir oldu.**

**KURAL:** Bir dönüşüm geçişi eklemeden önce depoda `as StandardMaterial3D`
(ve benzeri tür dönüşümleri) yazan HER yeri ara; her birine yeni türü
öğret. Taşımayı yapmadan önce **hedef oyunda da** ara — bibo-dash'te stilize
henüz yokken aynı varsayım bulundu ve planlı taşıma onu tetikleyecekti.

**ÇÖZÜM DESENİ:** dönüşümün kendi garantisini bilgi olarak kullan. `stylize`
ışık saçan malzemeyi ASLA çevirmez; dolayısıyla "stilize malzemesi gördüm"
= "bu yüzey ışık saçmıyor". İnceleyen sistem bunu bilirse körleşme biter.

## 1. AŞAMALAR VE KAPILAR

| # | aşama | çıktı | **KAPI — geçilmeden ilerleme yok** |
|---|---|---|---|
| 0 | **Konsept** | 1 sayfa: yüksek kavram · hedef oyuncu · çekirdek fantezi · tasarım sütunları (somut ölçütlü) | Sahibi onayı |
| 1 | **GDD** | `games/<oyun>/docs/GDD.md` — §4'teki tüm bölümler | Sahibi onayı |
| 2 | **Prototip** | yalnız çekirdek mekanik, **sanat yok** | **EĞLENCE KAPISI** (§2) |
| 3 | **Dikey dilim** | tek bölge; *görünüşü, sesi ve oynanışıyla nihai oyun gibi* | **KALİTE KAPISI** (§3) |
| 4 | **Üretim** | kalan içerik, tekrarlanabilir şablonla | içerik kapıları |
| 5 | **Alpha** | **özellik tamam** — her özellik oyunda, cila eksik olabilir | tüm özellikler oyunda |
| 6 | **Beta** | **içerik tamam** + optimizasyon | çökmesiz oturum ≥%99,5 |
| 7 | **Yayın** | mağaza gönderimi | mağaza denetimi |

Akış Playrix'ten: **FİKİR → Tasarım Belgesi → Üretim → İç İnceleme → DIŞ
İNCELEME → Gönderim.** Burada **ben mini-ekibim, sahibi yapımcı ve dış
incelemedir.**

---

## 2. EĞLENCE KAPISI

Oyuncumuz yok; D1/D7 ölçemeyiz. Yerine geçen üçlü — **üçü de gerekli**:

### 2.1 Yazılı hipotez
Prototipten önce tek cümle: *"Bu oyun şu sebeple eğlencelidir."*
Test edilebilir olmalı. *(Valve: tasarım bir hipotezdir, oynatma testi bir
deneydir.)*

### 2.2 İzlenen oturum
- Sahibi oynar, **ben izlerim** (ekran kaydı / kare dizisi).
- **Sorular testten ÖNCE yazılır.**
- **En az 20 dakika.** 60 saniyelik kare dizisi kanıt sayılmaz.
- Yineleme ölçütü *(Valve)*: **izlemek dayanılmaz derecede acı verici
  olmaktan çıkana kadar.**

### 2.3 Benzetim — `tools/qa/denge.py`
20.000 oturum, **sekiz** ölçüt:

| ölçüt | eşik | hangi oyuncu modeline karşı |
|---|---|---|
| en çok eşzamanlı seçenek | **≥4** | açgözlü (taban) |
| sıfır-hamle ile açılan oturum | **%0** | ikisi |
| tıkanma yaşayan oturum | **≤%5** | ikisi |
| ilk tepe ödüle süre — üst | **≤3 gün** | — |
| ilk tepe ödüle süre — alt | **≥0,5 gün** | — |
| çoraklık: oturum biterken tahtada kalan | **≥%25** | **açgözlü** |
| sıkışma: tahtanın tavanda olduğu an | **≤%10** | **sabırlı** |
| **karar yayılımı: politikalar arası fark** | **≥5 puan** | üç politika birden |

> **Bu tablo 2026-09-28'de düzeltildi.** Önceki hâlinde üç hata vardı ve
> üçü de kapıyı YANLIŞ YERDE açıp kapatıyordu — gerekçeleri
> `games/bibo-market/docs/GDD.md` §4b'de tam olarak yazılı:
>
> - **"ortalama eşzamanlı seçenek ≥2,0" kaldırıldı.** Oyuncu modeline aşırı
>   duyarlı: açgözlü oyuncu her fırsatta birleştirdiği için ortalamayı
>   kendisi sıfıra çeker. Bilgi olarak raporlanır, kapı değildir.
> - **"oturum doluluğu / boş hücre %20-25 (Travel Town)" bir KATEGORİ
>   HATASIYDI.** O değişmez *geri dönülen* tahta içindir; oynarken her
>   birleştirme tahtadan bir eşya siler, dolayısıyla hiçbir birleştirme
>   oyununda oturum ortalaması o bandı tutamaz. Değişmezin korumak istediği
>   iki şey — çoraklık ve sıkışma — ayrı ayrı ölçülüyor.
> - **Ödül hızı BANT oldu.** Tek yönlü eşik "çok yavaş"ı yakalıyor ama
>   "çok hızlı"yı kaçırıyordu: arz yükselince tepe ödül günde beş kez
>   geliyordu ve kapı yine yeşildi. Günde beş kez gelen ödül, ödül değildir.
>
> **Genel kural buradan çıktı:** bir ölçüt birden çok oyuncu modeliyle
> ölçülüyorsa ortalama ALMA — her eşiği onu tetikleyecek oyuncuya karşı ölç.
> Ve bir eşiği bir rakipten alırken, o rakipteki ölçümün hangi KOŞULDA
> yapıldığını doğrula.

### 2.3b KARAR YAYILIMI — Sid Meier'in ölçütünün doğrudan hâli

Üç makul oynama politikası koşulur ve sonuçları arasındaki **fark** ölçülür.
*Farklı oynayışlar aynı yere çıkıyorsa ortada seçim yoktur.*

Bu ölçüt 2026-09-28'de eklendi ve eklenir eklenmez bir sistemi çürüttü:
bibo-market'in sipariş sistemi tüm öteki ölçütlerden geçiyordu, ama **üç
politika da siparişlerin %100'ünü teslim ediyordu** — yayılım 0,0 puan.
Sistem çalışıyor görünüyordu; hiçbir karar içermiyordu. (GDD §4d.)

**Yöntem uyarısı — kendi hatamdan:** ilk ölçüm "beceri farkı = benim
sezgisel politikam − açgözlü oyuncu" idi. Bazı koşullarda EKSİ çıktı. Eksi
beceri imkânsızdır; ölçülen şey mekaniğin karar değeri değil, **benim
politikamın kalitesiydi.** Bir mekaniğin karar değerini tek bir "akıllı"
politikayla ölçme — birkaç makul politikanın AYRIŞMASINA bak.

**Kapı tutmuyorsa mekanik ÖLDÜRÜLÜR.** *(Supercell'in "kill" kuralının bize
uyarlanmış hâli: konsept değil, özellik ölür.)*
*"Feel is not a metric"* — ama metrik sahibinin yargısını **destekler**,
yerine geçmez.

### 2.3c ÜÇ ÖLÇÜT BİRLİKTE — yayılım tek başına yetmez

night-hunt'ta bu kapı ikinci kez kuruldu (`tools/qa/denge_nh.py`) ve iki
ölçütün eksik olduğu ölçülerek görüldü. Kapı **üç** şeye birden bakar:

| ölçüt | ne yakalar | kusur biçimi |
|---|---|---|
| **yayılım** | politikalar farklı sonuç veriyor mu | hepsi aynı → karar dekor |
| **baskınlık** | bir politika ötekileri eziyor mu | tek doğru cevap → karar yok |
| **dejenerasyon** | hiç ölmeden İLERLEMEYEN politika var mı | oyunu durdurma yolu |

Üçüncüsü sonradan eklendi çünkü kapı onsuz **yanlış yeşil verdi**: bacak
topallatması güçlendirilince baskınlık 2,17 → 1,44'e indi ve yayılım %85
oldu, kapı PASS dedi — ama `bacak` politikası üç koşuda da hiç ölmeden
**dalga 2'de 8 öldürmeyle** takılmıştı. Oyuncu ölümsüz, oyun ilerlemiyor.
Skoru bile sağlıklı görünüyordu (zaman geçtikçe birikiyor).

**Kural:** politika karşılaştıran her kapıya bir dejenerasyon ölçütü konur.
Yayılım ve baskınlık ikisi birden sağlıklıyken oyun bozulabilir.

**DÖRDÜNCÜ ÖLÇÜT — FARK, GÜRÜLTÜDEN BÜYÜK OLMALI.** bibo-tumble'da eklendi
(`tools/qa/denge_tb.py`). Fizik tabanlı oyunlarda aynı politika, aynı tohum
farklı sonuç verir; ölçüldü: gösteriş politikası üç tekrarda 1149/1219/1149
şov puanı aldı. Politikalar arası fark 97 puandı — politika İÇİ gürültü ise
70. Yani fark gürültüden yalnız biraz büyüktü ve tek koşuya bakan bir kapı
gürültüyü KARAR sanabilirdi.

Bu yüzden kapı her politikayı TEKRARLI koşar ve iki sayıyı birlikte basar:

| ölçüt | ne yakalar |
|---|---|
| politika içi gürültü | aynı politikanın tekrarları arasındaki en geniş fark |
| politikalar arası fark | en iyi ile en kötü politikanın ortanca farkı |

**İkincisi birincisinden büyük değilse "politikalar ayrışıyor" DENEMEZ** —
ya tekrar sayısı artırılır ya da karar gerçekten yoktur. Deterministik
oyunlarda (okey-classic: iki koşu ondalığına kadar aynı) bu ölçüt kendiliğinden
geçer ve eşik ölçülen değere yaklaşabilir; belirlenimsiz oyunlarda (night-hunt,
bibo-tumble) zorunludur.

**Nerede belirlenimsizlik olduğu ÖLÇÜLÜR, varsayılmaz.** bibo-tumble'da ilk
teşhisim "bu oyun deterministik değil" idi; tekrarlar gösterdi ki `koruma` ve
`karma` politikaları birebir tekrarlanıyor (1052/1052/1052 ve 1130/1130/1130)
ve sapmayı yalnız TAKLA üretiyor. Teşhis oyuna değil MEKANİĞE aitti.

### 2.3e MEKANİZMA SINAMASI, SONUÇ SINAMASI DEĞİLDİR

İki oyunda arka arkaya aynı biçimde çıktı ve kural hâline getirildi:

- **bibo-tumble:** `bravado_test.gd` `_style`in her taklada arttığını
  doğruluyordu. Doğruydu. Ama `_style` depoda **hiçbir yerde okunmuyordu** —
  oyuncuya "+300" gösteriliyor, hiçbir sonuca girmiyordu. Oyunun merkezî
  takasının ödül tarafı yoktu ve testi yeşildi.
- **okey-classic:** `ladder_test.gd` her seviyenin bir altını yendiğini
  doğruluyordu. Doğruydu. Ama kazananı olmayan maçları sessizce düşürüyordu
  ve Zor/Uzman masalarda ellerin %40'ı kazanansız kapanıyordu.

**Kural:** bir mekanizmanın ÇALIŞTIĞINI sınayan test, çalışmasının bir İŞE
YARADIĞINI sınamaz. Her mekanizma testinin yanında, o mekanizmanın SONUÇ
DAĞILIMINA etkisini ölçen bir kapı olmalıdır. Sorulacak soru "bu değer
değişiyor mu" değil, **"bu değeri kim okuyor ve okuyunca ne değişiyor"**dur.

### 2.3f KAPI, YARGI VERMEDEN ÖNCE KENDİ TABANINI DENETLER

Block puzzle özgünlük kapısı (`tools/qa/denge_bp.py`) kendinden emin bir
**yanlış yargı** üretti: *"hiçbir aday geçmedi — mekanik ÖLDÜRÜLÜR."*
Yargı geçersizdi, çünkü ölçülen MODEL dejenereydi:

| belirti | değer |
|---|---|
| üç düşünen politikanın puan farkı | 0,3 puan (355,1 · 355,4 · 355,2) |
| puanın hamle bütçesine bağımlılığı | neredeyse DOĞRUSAL |
| tıkanarak biten oturum | **0/60** |
| ortalama doluluk | **64 hücrede 3,9** |

Sebep: renk grubu temizliği tahtayı parçalardan hızlı boşaltıyordu. Türün
bütün gerilimi paketlemededir; paketleme baskısı yoksa hiçbir kısıt karar
üretemez. **Kapı adayları değil kendi modelini ölçüyordu** — ve bunu
"adaylar kötü" diye rapor etti.

**Kural:** politika karşılaştıran her kapı, yargı vermeden önce TABANIN
oynanabilir olduğunu denetler ve denetim düşerse **yargı VERMEZ** (ayrı
çıkış kodu). Denetim türe özgüdür ama sorusu hep aynıdır: *bu modelde
oyunun KAYIP DURUMU oluşuyor mu, ve oyuncunun kararı bir şeyi değiştirecek
kadar baskı var mı?* Block puzzle'daki karşılığı: ortalama doluluk ≥%18,
tıkanarak biten oturum ≥%80, ortalama oturum güvenlik sınırına dayanmasın.

⚠ **Model, sonucu beğenilmediği için değiştirilemez.** Burada model
değiştirildi çünkü **türün tanımlayıcı kayıp durumundan yoksundu** ve bu,
yargıdan bağımsız olarak ölçülebilir bir kusurdur. Ayrım şudur: dejenerasyon
denetimi KOŞUDAN ÖNCE tanımlanır ve adaylara değil TABANA bakar. "Aday
geçmedi, eşiği biraz indireyim" ile "taban oyun değilmiş" aynı şey değildir.

⚠ **Aday kümesi koşudan önce kapatılır.** Bir aday düştükten sonra onu
yumuşatıp yeniden koşmak, kapıyı ölçüm olmaktan çıkarıp onay makinesine
çevirir. Block puzzle'da altı aday (A–F) tek koşuda, aynı politikalara ve
aynı tabana karşı ölçüldü; yedincisini yazmak aday aramak değil **geçene
kadar eşik aramak** olurdu.

### 2.3d ÖLÇÜLEN BİR "YAVAŞLATMA" MEKANİĞİNİN GENEL KURALI

night-hunt'ın uzuv sistemi bu kapıda çürüdü ve sebebi ayar değil yapıydı:
**bir yavaşlatma mekaniği, öldürmekten UCUZ olmadıkça öldürmeye yenilir.**
Ölü düşmanın hızı sıfırdır; yani öldürmek her zaman en güçlü yavaşlatmadır.
Orada düşmanın hızı zaten `can/azami_can` ile ölçekleniyordu, yani kafaya
vurmak (3,0× hasar) bacağa vurmaktan (0,7×) DAHA HIZLI yavaşlatıyordu — ve
bacağı işlevsiz bırakmak için gereken isabet sayısı düşmanı öldürmeye
yetiyordu. Ölçüm: dört saf politika üç tohumda hiç çakışmadan sıralandı
(kafa 13 dalga · gövde 6 · kol 4 · **bacak 3**), karma politika bile saf
kafanın altında kaldı.

Böyle bir mekanik ancak hasardan BAĞIMSIZ bir şey satarsa yaşar: anlık ve
ucuz zaman. Ama o zaman da tazelenmemelidir (bkz. 2.3c dejenerasyon).

---

## 3. KALİTE KAPISI — beş bar

Dikey dilimde beşinin de geçmesi şart.

**1. Sanat yönü**
- Logosuz kare, diğer oyunların karelerinden ayırt edilebilmeli
- Palet disiplini: en çok 8 ana + 2 vurgu renk, sahnenin **%80'i** paletten
- Hiçbir CC0 model **varsayılan atlasıyla** çizilmez
- Kahraman nesneler (ödül, patron, jeneratör, kilit) **bize özel** üretilir
- 128 px'e küçültülen karede ana nesnenin silueti okunur
- **Değer bandı TABAN olarak uygulanır, HEDEF olarak değil.** Bandın
  altında kalan kaldırılır; üstünde olana DOKUNULMAZ. İki oyunda ayrı ayrı
  ölçüldü: hedef olarak uygulamak bibo-dash'te 25/39 → 28/40, bibo-bash'te
  ise taban kuralına geçince 43/63 → 42/64 (ortanca 2,28 → 2,51). Sebep:
  bir oyunun kahramanları karışıktır — bazıları zaten bandın üstünde ve
  onları aşağı çekmenin zararı, altındakileri kaldırmanın faydasını aşar.
- **Okunurluk kapısı `figureground.py`** — oyun alanındaki her figür zemine
  karşı **≥3:1**. Bu bardaki TEK sert kapı budur; aşağıdaki nota bakınız.
- **Yüzey modeli tutarlılığı kapısı `malzeme.py`** — stilize geçişi
  kullanan bir oyunda "geçiş çevirecekti ama çevrilmedi" yüzey sayısı
  **0** olmalıdır. Geçişin kasıtlı atladıkları (yayımlı, saydam,
  gölgelendirilmemiş, `no_stylize`) kusur sayılmaz.
- **ÖLÇÜLMÜŞ DEĞER, YENİDEN AYDINLATMAYA GİRMEZ.** Bir yüzeyin değeri
  `value_scale` bandıyla ölçülerek oturtulduysa, o değeri yeniden ezen bir
  aydınlatma modeline (toon kuantalama, gölge basamağı çarpanı) sokulamaz;
  `no_stylize` ile dışarıda bırakılır. İki kez ayrı ayrı ölçüldü:
  bibo-market'in tahta eşyaları toon geçişe sokulunca okunurluk 1/16 →
  5/16'ya düştü (en düşük oran 2,83 → 2,36); müşteriler sokulunca görünür
  piksel 12.518 → 11.722'ye düştü. İkincisi `figureground`da GÖRÜNMEDİ
  (müşteriler 6–12:1 ile rahat geçiyordu) — kaybı yakalayan şey, o kusur
  için kalibre edilmiş ayrı bir kapıydı. Kayıp parlaklıkta değil SİLUETTE
  olduğu için ekrandan bakınca "daha iyi" görünüyordu. Etiket, bandı
  uygulayan işlevin İÇİNDE durur — ayrılırsa biri ötekini sessizce bozar.
- **Dönüştürücü, kaynağın kendi opt-out'una saygı duyar.**
  `SHADING_MODE_UNSHADED` "beni aydınlatma" demektir. Çevirmek yüzeyi yıkar
  (bibo-tumble: 86 arka plan yüzeyi) ve o yüzeye her kare yazan kodu sessizce
  öldürür.
- **`material_override` yüzey geçersiz kılmasını EZER.** Bir malzemeyi
  okuyup yazan her geçiş, okuduğu kanala yazmak zorundadır:
  `get_active_material()` override'ı döndürür, ama
  `set_surface_override_material()` onun ALTINA yazar ve etkisizdir.

> **DÖRDÜNCÜ ULAŞILAMAZ EŞİK — KISA SESTE LUFS (2026-10-02).**
> `ses_olcum.py` 1.404 dosyanın 522'sini "bütçe dışı, kısık" diye işaretliyordu.
> Ölçüldü: o 522 dosyanın **ortanca süresi 0,34 sn** (%60'ı 0,4 sn altı, yani
> BS.1770'in 400 ms'lik blok boyutundan kısa) ve **%98'i zaten −1,7 dBTP'de
> tepe yapıyor** — −1 dBTP tavanına dayanmış, daha yüksek olamazlar.
>
> Sebep TEPE FAKTÖRÜ: tıklama/vuruş gibi geçici seslerin tepe/yükseklik oranı
> yüksektir. Hedefe çıkarmak ~3 LU limitleme ister ve bu, o sesi "net" yapan
> transienti ezer. Normalleştirici 964 dosyanın **746'sında** tam bunu yapmak
> üzereydi.
>
> **Kural: bir dosya ancak DAHA YÜKSEK OLABİLECEK YERİ VARSA kısıktır.**
> Tepesi tavana 2 dB'den yakınsa LUFS değeri raporlanır, kusur sayılmaz.
> Ölçen ve düzelten araç AYNI eşiği kullanır (`TEPE_PAYI = 2.0`), yoksa biri
> "kusur" der öteki "dokunma" der. Gerçek birikim: **522 → 108.**

> **`polish` METRİKLERİNİN ÜÇÜ YAPISAL OLARAK SINIRLI — ölçümle saptandı
> (2026-10-01). Bunları kovalamak boşa emektir:**
>
> | metrik | nerede ulaşılamaz | sebep |
> |---|---|---|
> | `derinlik` | tepeden bakan ve düz masa oyunları | üst bandı alt bantla kıyaslar; kadrajda UFUK yoksa ikisi aynı düzlemdir (bibo-bash 0,000, okey 0,000) |
> | `detay_egimi` | merkezi PÜRÜZSÜZ olan düzenler | merkez/çevre kenar yoğunluğu oranı; temiz bir yol ya da boş bir meydan merkezde az kenar üretir. Geçen dördü (aurora 1,31 · tumble 1,61 · okey 1,88 · market 1,28) merkezi kalabalık düzenler |
> | `vurgu_isik` | parlak HUD'u olan her oyun | kareyi BÜTÜN ölçer, arayüz dahil. Ölçüldü (bibo-dash): vurgu piksellerinin **%51'i HUD + öğretici afişi**, yalnız %49'u sahne. Sahne tek başına 0,033 (bandın içinde), toplam 0,066 (bandın üstünde) |
>
> **Bu yüzden bibo-dash'in parlamasına DOKUNULMADI.** Metriğe bakıp kısmak,
> deponun en iyi görünen sahnesini arayüz ölçümüne dayanarak bozmak olurdu.
> Bir metrik bandın dışındaysa önce NEYİ ölçtüğü sorulur.

> **`polish.ton_araligi` BU EVDE KAPI DEĞİLDİR — ölçümle karar verildi.**
> Araç, histogramın gölge/orta/ışık bandını 22/35/14 hedefiyle karşılaştırır
> ve ≥0,55 ister. Sekiz oyunun kareleri ölçüldüğünde çıkan tablo:
>
> | oyun | ton | gölge | orta | ışık |
> |---|---|---|---|---|
> | **aurora-2048** | **0,20** | %87,7 | %9,5 | %2,8 |
> | okey-classic | 0,20 | %84,6 | %7,1 | %8,2 |
> | bibo-market | 0,42 | %77,2 | %16,9 | %5,9 |
> | night-hunt | 0,48 | %10,5 | %74,3 | %15,2 |
> | bibo-dash | 0,56 | %62,5 | %29,7 | %7,8 |
> | bibo-tumble | 0,56 | %12,2 | %59,2 | %28,5 |
> | bibo-bash | 1,00 | %35,6 | %36,0 | %28,4 |
>
> **Sahibinin "işleyen tek oyun" dediği aurora, bu ölçütte EN KÖTÜSÜ.**
> Bir ölçüt, referansımızı en sona koyuyorsa bizim değer verdiğimiz şeyi
> ölçmüyordur. Ölçütün ideali (30/45/25) fotoğrafik; bizim evde iki meşru
> bakış var: **koyu odak** (aurora, okey, bibo-market) ve **aydınlık dünya**
> (bash, dash, tumble). Koyu odakta parlak bandın küçük olması kusur değil
> tercihtir.
>
> Devredilebilir gerçek kural şudur: **parlak ucu KAHRAMAN sahiplenir.**
> Aurora'da ışık bandını parlayan karolar tutar; bibo-market'te de eşyalar
> tutuyor (`gorunurluk.py`: görünen eşya piksellerinin **%52,3'ü** 0,65
> üstünde, ortalama parlaklık 0,608). Kadranın parlak ucunu arayüz ya da
> dekor sahipleniyorsa **o** kusurdur — bandın küçüklüğü değil.
>
> `ton_araligi` bilgi olarak raporlanır; kapı `figureground.py`'dir.

**2. Ses kimliği**
- **Sıfır tanınır üçüncü parti müzik**
- Oyun başına tanımlı **mod · kök · tempo · çalgı kadrosu**
- Her müzikal bağlamın (menü · oynanış · gerilim · zafer · bölge) parçası var
- Tekrar eden her olayın **≥3 varyantlı havuzu** var

**3. İçeriğin anlamı**
- **Zincir sezgisi:** oyuncu N. adıma bakıp N+1'i tahmin edebilmeli
- İçerik düz tabloya değil **kaplara** konur (bölge · tur · sezon · albüm)
- **Aynı anda aktif içerik sınırlıdır**
- Görsel kapsam **kademeyle** ölçeklenir, sahne sayısıyla değil

**4. İlk oturum**
- İlk anlamlı eylem **≤60 saniye**
- Menü / harita / karakter seçimiyle **açılmaz**
- Her 1-2 seviyede bir yeni sistem açılır, hiçbir seviye ödülsüz geçmez
- **İlk hamle garantilidir** — şansa bırakılmaz

**5. Teknik taban**
- `derleme` TEMİZ · testler PASS · `release_gate` AÇIK · `visual` 0 sorun
- Çökmesiz oturum **≥%99,5**

---

## 4. GDD — her oyunun tasarım belgesi

`games/<oyun>/docs/GDD.md` şu bölümleri içerir:

1. **Oyun özeti:** yüksek kavram · tür ve platform · hedef oyuncu · çekirdek
   fantezi · mevcut kapsam
2. **Tasarım sütunları — somut ölçütlerle** (belirsiz slogan değil)
3. **Çekirdek döngü**
4. Oyuncu eylemleri · kısıtlar · geri bildirim · durumlar · ödüller · sonuçlar
5. İlerleme · ekonomi · kaynaklar · yetenekler ve aralarındaki **bağımlılıklar**
6. Bölge/bölüm: hedef · niyet · rota · tempo · riskler · doğrulama

Belgeyi yazan, sonucun **ilk fikre uyduğunu garanti eder** *(Playrix ekip
lideri sorumluluğu)*.

---

## 5. SERT BÜTÇELER

Tartışmaya açık değil. Her oyunda, her sürümde ölçülür.

| alan | eşik | ölçen |
|---|---|---|
| kare süresi | **≤16,67 ms** (60 Hz); sıçramalar işaretlenir | `perf.py` |
| çizim çağrısı | **≤150** (düşük seviye cihazda ≤200) | `perf.py` ölçer · `cizim.py` NEREDE tükendiğini söyler |
| bellek | **≤1 GB** düşük seviye · **≤2 GB** orta | `perf.py` |
| kahraman karakter | **1.500-5.000 üçgen** ⚠ bant tartışmalı (bkz. §0.13) | `ucgen.py` (`--kendini-sina`; kapsam basar) |
| **ses yüksekliği** | karma hiyerarşisi — aşağıdaki tablo | `ses_olcum.py` |
| metin kontrastı | **≥4,5:1**, *tüm* zeminlere karşı | `figureground.py` |
| dokunma hedefi | **≥88 tasarım birimi** | `UiKit.TOUCH_MIN` |
| renk kuralı | kırmızı-yeşil **tek başına** bilgi taşımaz | `renk.py` (`--kendini-sina` ile karşı sınanır; kapsam basar) |
| çökmesiz oturum | **≥%99,5** | cihaz koşusu |
| lavabo/musluk oranı | hedef belirlenir, benzetimle tutturulur | `denge.py` |

> **Toplu çizim (MultiMesh) bedava değil — ölçülmüş kural.**
> bibo-market'in 49 tahta karosu tek çizime indirildi: çizim 498 → 404,
> kare 16,7 → 13,8 ms. **Geri alındı**, çünkü `figureground.py` ölçtü:
> figür/zemin eşiğini geçemeyen figür 5/16'dan **16/16'ya** fırladı.
> Sebep: bu motor yapılandırmasında ışık listesi NESNE başına; N nesneyi
> tek nesneye indirmek aydınlatmayı değiştirir.
>
> - **Güvenli birleştirme:** ışık ALMAYAN kümeler (unshaded/yayıcı).
>   Jeneratör şarj çubuğu 40 → 4, duvar ampulleri 11 → 1; görsel fark yok.
> - **Riskli:** ışık alan her şey — `figureground.py` ile önce-sonra
>   ölçülmeden birleştirilmez.
> - **Önce buna bak:** ışık almayan ama GÖLGE ÇİZDİREN yüzeyler. Bedava:
>   nesne sayısı değişmez, yalnız ikinci geçiş kalkar. bibo-market'te 27
>   çağrı, sıfır görsel bedelle.
> - **Kadraj dışını birleştirme:** MultiMesh nesne başına kırpmayı da
>   kaldırır; açık dünyada sonuç KÖTÜLEŞİR. `cizim.py` yalnız kadrajdaki
>   yüzeyleri sayar.

> Not: modern mobil GPU'da **çizim çağrısı, overdraw ve doku belleği**,
> üçgen sayısından pahalıdır. "Az poligon" tek başına optimizasyon değildir.

### 5.1 Ses karma hiyerarşisi

Tek bir LUFS hedefi **yanlıştır**: −16 LUFS *program* (müzik) hedefidir,
200 ms'lik bir tık sesine uygulanamaz. Doğru standart bir hiyerarşidir —
geri bildirim en önde, müzik altında, ambiyans en altta.

| kategori | hedef | tolerans |
|---|---|---|
| **SFX** (geri bildirim) | **−15 LUFS** | ±2 |
| **Jingle** (kazanma/kaybetme) | **−12 LUFS** | ±2 |
| **Müzik** | **−16 LUFS** | ±2 |
| **Ambiyans** (yatak) | **−22 LUFS** | ±2 |
| **Gerçek tepe** — hepsinde | **≤ −1 dBTP** | — |

> **BU TABLO 2026-09-28'DE DÜZELTİLDİ — önceki değerleri KUSURLU BİR ÖLÇÜM
> ÜRETMİŞTİ.** Eski satırlar −15/−15/−19/−25 idi ve aurora'dan türetilmişti,
> ama `ses_olcum.py`'nin `lufs()`'u kanalların ÖRNEKLERİNİ ortalıyordu;
> BS.1770 ise her kanalı ayrı ağırlıklayıp GÜÇLERİNİ TOPLAR. Stereo
> malzemede ölçüm 3–4 LU kısık okunuyordu, mono SFX etkilenmiyordu —
> bu yüzden SFX'in −15'i doğru kaldı, stereo olan jingle/müzik/ambiyans
> 3 LU kaydı.
>
> Kusur, aynı oturumda `gercek_tepe_db` için ZATEN düzeltilmiş hatanın
> kardeşiydi (tepe mono indirgemeden kurtarılmış, yükseklik unutulmuştu).
> Araç düzeltildi ve **ffmpeg `ebur128` referans uygulamasıyla
> doğrulandı**: dört ayrı dosyada fark ≤0,05 LU. Aurora yeniden ölçülünce
> jingle −12,0 · müzik −16,1 · sfx −15,0 çıktı.
>
> Yan sonuç: `tools/qa/standards.py`'nin baştan beri yazdığı **−16 müzik
> hedefi doğruymuş**. Kısa süre −19'a çekildi ve geri alındı.

**Sayılar aurora-2048'den türetildi** — sahibinin "işleyen tek oyun" dediği
başlık. *"Oyun cılız hissettiriyor"* şikâyetinin ölçülebilir karşılığı
tepki seslerinin kısıklığıydı.

Ölçüm: `python3 tools/qa/ses_olcum.py --hepsi --ozet`
(ITU-R BS.1770 / EBU R128; ölçer hem 1 kHz @ −20 dBFS referansıyla hem de
ffmpeg `ebur128` ile doğrulandı.)

> **Ölçmek yetmez, İÇE AKTARMAK gerekir.** Godot varlığı kaynaktan değil
> `.godot/imported/` içinden yükler. 2026-09-27'de normalleştirilen 251 ses
> dosyası oyuna HİÇ girmemişti; içe aktarma 21 Ağustos tarihliydi. Her ses
> işinden sonra `godot --headless --path games/<oyun> --import` ve
> `standards.py` ile "TAZE" doğrulaması şart (bkz. RELEASE_RUNBOOK §0).
Uygulama: `python3 tools/assets/ses_normalize.py --kuru | --uygula`

#### Uygulandı — 2026-09-28 (27 Eylül koşusu geçersiz, yeniden yapıldı)

| kategori | ortanca (8 oyun) | hedef |
|---|---|---|
| jingle | −12,0 | −12 ✓ |
| müzik | −15,2 … −16,4 | −16 ✓ |
| ambiyans | −23,6 | −22 ✓ (bant içi) |
| sfx | −13,5 … −17,6 | −15 (üç oyunda 2,3–2,6 LU kısık) |

Bütçe dışı dosya: **522 / 1.404** (düzeltme öncesi 554, hatalı ara koşuda 753).

**Kalan SFX açığı fiziksel.** 746 dosya zaten tepe tavanında; daha fazla
yükseklik ancak sınırlamayı artırmakla olur ve o da sesi düzleştirir
(`MAKS_SINIRLAMA` 4 dB ile sınırlı). Bu noktadan sonrası kazançla değil
yeniden üretimle çözülür.

**Üç araç kusuru bu turda bulundu ve düzeltildi:**

1. `ses_olcum.lufs()` kanalları **ortalıyordu**; BS.1770 kanal güçlerini
   toplar. Stereo malzemede 3–4 LU kısık okuyordu. ffmpeg `ebur128` ile
   doğrulandı: düzeltmeden sonra fark ≤0,05 LU. Yukarıdaki hedef tablosu
   bu yüzden yeniden türetildi.
2. `ses_normalize` **toleransı hiç kullanmıyordu** — her dosyayı hedefin tam
   üstüne itiyor, yani karışımın kasıtlı iç değişimini düzleştiriyordu.
   Artık yalnız bandın DIŞINDAKİ dosyaya dokunulur, o da bant kenarının
   biraz içine taşınır. Aurora referans olduğu için tamamen dışarıda.
3. `uygula()` planın ölçtüğü dosyayı değil **mevcut dosyayı** okuyordu ve
   sonucu hiç doğrulamıyordu (açık döngü). Yumuşak sınırlama hedefi
   aşınca kimse fark etmiyordu — bütçe dışı sayısı 554'ten 753'e çıktı.
   Artık asıl dosyadan okunur, sonuç ölçülür ve banda girene kadar
   kırpılır; tepe tavanı her adımda yeniden denetlenir.

**Ve en önemlisi:** 27 Eylül'deki koşu çalışan oyuna **hiç girmemişti**.
Godot varlığı `.godot/imported/` içinden yükler; içe aktarma 21 Ağustos
tarihliydi. Sekiz oyun yeniden içe aktarıldı ve `standards.py` hepsini
"TAZE" doğruladı. Ses/görsel değiştiren her işin son adımı budur
(bkz. RELEASE_RUNBOOK §0).


## 6. YAYIN SONRASI KAPILARI (oyuncu geldiğinde)

Bugün ölçemiyoruz ama hedef bunlar — soft-launch sektör eşikleri:

| kapı | eşik |
|---|---|
| D1 elde tutma | ≥%25 (casual/hybrid hedef ~%40) |
| D7 elde tutma | ~%20 · **D7/D1 ≥0,4-0,5** |
| D30 | yüksek tek haneli |
| LTV:CAC | ≥**3:1** |
| FTUE | öğretici ve ilk "aha" anındaki düşüş ölçülür |

Karar: **GO** (hepsi yeşil) · **ITERATE** (biri sınırda) · **KILL** (elde
tutma temelden zayıf).

# İnsan Araştırması — Bu Jenerasyon Neyi Seviyor, Neyi Komik Buluyor

> Sahibinin talebi (2026-08-13, **üç kez** tekrarlandı, sonuncusu "hiçbir şeyi
> atlamaman lazım"): *"Önce bu jenerasyondaki insanların neleri sevdiğini, komik
> bulduğunu psikolojik olarak taraman gerekiyor — yani insanı anlamak. Ancak
> bundan sonra hem oynanış hem görsel olarak güzel oyunlar çıkarabiliriz."*
> Ardından: *"Araştırmaları aşırı kapsamlı yap profesyonelce."*

**Bu belge o taramanın sonucudur.** Altı ayrı açıdan, dış kaynaklı davranış/psikoloji
bulgusu ile BİZİM KODUMUZUN ölçümü yan yana konarak yazıldı. Her maddede dört şey var:
dışarıdan gelen **ilke**, onu destekleyen **kanıt**, bizim depodaki **sayı** (dosya:satır)
ve **yapılacak iş**. Genel tavsiye yok; her satır bu depoya bakar.

| | |
|---|---|
| Tamamlanan açı | 6 |
| Toplam bulgu | 95 |
| Yüksek etkili | 60 |
| **Yüksek etki + küçük iş** (önce bunlar) | **21** |

Eksik kalan açılar ve tek tek oyun teşhisleri sonda listeli — o ajanlar oturum
limitine takıldı, sentez bu altı açıdan yapıldı.

---
## SENTEZ — Altı açının kesiştiği yer

Bulgular birbirinden bağımsız altı ajandan geldi. Yine de aynı beş şeyi söylüyorlar.
Sahibinin "eğlence unsuru yok gibi" cümlesinin teknik karşılığı bunlar.

### S1. Asıl kusur eksiklik değil, BAĞLANMAMIŞLIK

Beklediğim tablo "özellik yok"tu. Çıkan tablo başka: **özellik yazılmış, kullanılmıyor.**

| Yazılmış olan | Nerede | Neden çalışmıyor |
|---|---|---|
| `HumanRig` "Death" düşüş klibi | `human_rig.gd:64` | Düşüş yolundan hiç çağrılmıyor |
| Hit-stop | bibo-bash | Eşiği normal oynanışta hiç aşılmıyor |
| Kombo çarpanı | bibo-market | `chain` her birleşmede 1'e sabitleniyor — ölü kod |
| 10 olaylık efekt kütüphanesi | bibo-market | Yalnız 1 olay bağlanmış |
| "TİTREŞİM" ayarı | bibo-market | Ölü anahtar, hiçbir yeri okumuyor |
| "ON AIR" yayın çerçevesi | bibo-tumble | Seyirci düşüşe tepki vermiyor |
| Çok kanallı ses (çözülmüş) | aurora-2048 | bibo-market'e taşınmamış |

**Bu iyi haber.** Yüksek etkili 60 bulgunun 21'i "küçük iş" olarak işaretli, çünkü
çoğu yeni sistem yazmayı değil, **var olanı bağlamayı** istiyor.

### S2. Zaman eksenini hiç kullanmıyoruz

Piyasadaki oyunların "hissi" çoğunlukla zamanı eğmekten gelir. Bizde zaman düz:

- Komedi duraklaması **0 ms** — bibo-tumble'da düşüş 0,71 s sürüyor, ekranda 0 ms kalıyor
  (`player_tumble.gd:224` düşer, `main.gd:1475` **aynı karede** ışınlar).
  Sahne komedisinde ölçülen duraklama 500–800 ms.
- Yumruğun hazırlık evresi **0 kare** — temas 0. karede oluyor (bibo-bash).
- Hızlanma **0 ms**, durma **1 kare**, dönüş **anlık**.
- Squash & stretch **adım fonksiyonu** olarak uygulanmış — 0 karelik geçiş, hacim korunmuyor.
- Hit-stop üç oyunda **hiç yok**.

Sonuç: girdi gecikmesi zinciri sağlam (ölçüldü), ama **tepki genliği** yok. Sorun
"geç cevap veriyor" değil, "cevap verirken hiçbir şey hissettirmiyor".

### S3. Görsel sorunun kökü tek bir sayı: figür-zemin

Sahibinin "hiç piyasadaki oyunlar gibi güzel görünmüyor" cümlesi ölçülebilir çıktı.
bibo-market tahtasındaki ürünler **3:1 figür-zemin tabanının altında**; tahtanın
kendi iç parlaklık aralığı ise **10,58:1** — yani zemin, üstündeki üründen daha
yüksek sesli. Işık havuzu geri tepmiş. Aynı kusur bibo-tumble ve bibo-dash'te de var:
kahraman ve toplanabilirler zemine karışıyor.

**Ve QA kapımız bunu göremiyor:** kontrast yalnız HUD metninde ölçülüyor, oyun
alanında hiç ölçülmüyor. Görsel regresyon testi de "değişmemiş" der, "güzel" demez —
referansın kendisi düşük kontrastlıysa test çirkinliği sonsuza kadar korur.

### S4. Karar yerine kumar veriyoruz

- bibo-tumble kurtarış penceresi **251 ms**. İnsan görsel tepki süresi ~250 ms.
  Yani bu bir karar değil, yazı-tura.
- Aurora'da ilk kaydırma **%84 ihtimalle** birleşme üretmiyor.
- bibo-market'te Gün 1'in ilk müşterisi **%75 ihtimalle** hemen memnun edilemiyor.
- bibo-market ilk oturum **~%49 ihtimalle sıfır hamleyle** açılıyor, üstelik tek satır
  öğretici yok.

İlk deneyim şansa bırakılmış. Piyasa oyunları ilk hamleyi **garanti eder**.

### S5. Organik büyüme planı var, paylaşım kodu yok

Sekiz oyunun tamamında ekran yakalama, tekrar-oynatma ve paylaşım kodu **sıfır satır**.
Dört oyun yatay kadrajda — dikey Reels'te ekranın yalnız **%31,6**'sını kaplıyor.
Sekiz açılış karesinden dördü "bu ne oyunu" sorusunu cevaplayamıyor. Karakter,
letterbox sonrası telefonda **46 piksele** düşüyor. Tur süreleri klip süresinin
**3–6 katı** (41–86,5 s parkurlar).

Gelir planı organik büyümeye dayanıyorsa, bu beş satır planın kendisiyle çelişiyor.

### S6. İki uyarı — mizah ve mağaza

**Ceza mizahı öldürüyor.** McGraw & Warren'in iyicil-ihlal çalışmaları: hafif kazalar
YAKINken komik, ağır felaketler UZAKken. Oyuncunun başına gelen olay tanım gereği en
yakın olandır — dolayısıyla **ceza ağırlaştıkça mizah zorunlu olarak ölür**. Bizde
düşünce saat akmaya devam ediyor ve seriler sıfırlanıyor. Ayrıca tıkanma anı **reklamla
cezalandırılıyor**; bu hem mizahı hem elde tutmayı bozuyor.

**Kurban seçimi yanlış.** bibo-bash'te oyuncu gerçekçi çizilmiş **masum yayalara**
vuruyor. Schadenfreude savunmasız kurbanda çalışmaz — komik değil rahatsız edici olur,
ve mağaza derecelendirmesinde ayrıca risk yaratır.

---

## ÖNCE NE YAPILACAK

Sıralama sahibinin cümlesindeki sıraya uyuyor: **bibo-market önce** ("hâlâ hata dolu"),
sonra ilke diğerlerine taşınır.

> **UYGULAMA DURUMU (2026-08-18).** Aşama 0'ın GÖRSEL maddeleri (1, 2, 3) ve
> Aşama 2'nin ölçüm maddesi (11) bitti. `tools/qa/figureground.py` yazıldı;
> bibo-market'te figür–zemin kontrastı **ortanca 1.11:1 → 3.47:1**, 9/9 eşiği
> geçiyor. Yol boyunca üç motor kusuru bulundu (değer bandı dokuyu görmüyordu,
> doygunluk kelepçesi dokulu modeli boyuyordu, yüzey kiti UV'yi kaydırıyordu) —
> üçü de sekiz oyunu birden ilgilendiriyor ve düzeltildi. Ayrıntı ve sayılar:
> `docs/KALAN_ISLER.md`. Kalan Aşama 0 maddeleri: 4 (sürükle-bırak), 5 (kilit
> üreten jeneratörler), 6 (ilk hamle garantisi), 7 (ölü kodu bağla).

### Aşama 0 — bibo-market'i tek oyun olarak ayağa kaldır
Sahibinin adıyla andığı tek oyun. Bulgular D (görsel) ve E (tür derinliği) neredeyse
tamamen bu oyunda.

1. **Figür-zemin**: tahta parlaklığını düşür, ürünleri 3:1'in üstüne çıkar, granit
   gürültü dokusunu ürün detayıyla aynı uzamsal frekanstan çıkar (D1, D2, D8).
2. **Hücre doluluğunu normalize et** — şu an %41,5 ile %100 arasında saçılıyor (D3).
3. **Üst üste binen iki HUD plakasını ayır**, dükkâncının kafasını kesmesini bitir (D5).
   *Sahibinin "üst üste biniyor" şikâyeti bu.*
4. **Sürükle-bırak** ekle — türün temel fiili bizde kapalı (E1).
5. **Kilit üreten jeneratörleri düzelt** — üçü de kural gereği birleşemeyen ürün
   üretiyor, kanıtlanabilir kilit (E2).
6. **İlk hamleyi garanti et** + tek satır öğretici (E3, C4).
7. **Ölü kodu bağla**: kombo çarpanı, efekt kütüphanesinin 9 kullanılmayan olayı,
   titreşim ayarı, çok kanallı ses (F3, F16, F9, F12).

### Aşama 1 — zaman eksenini aç (tüm oyunlar, küçük iş)
8. bibo-tumble düşüş gösterisi: `Engine.time_scale=0.35` + 650 ms gerçek-zaman timer +
   `_rig.set_state("down")` (B1). Bu tek değişiklik kurtarış penceresini de 251 ms'den
   ~500 ms'ye çıkarır (B3) — yani iki bulguyu birden kapatır.
9. bibo-bash yumruğuna hazırlık karesi (F5), hit-stop eşiğini gerçek oynanışa indir (F1).
10. İvmelenme/durma/dönüş eğrileri; durma kodundaki eksik delta çarpanı (F7).

### Aşama 2 — ölçemediğimizi ölçülebilir yap
11. QA kapısına **oyun alanı kontrast denetimi** ekle (D4). Şu anki kör nokta bu.
12. Tepki genliği testi — girdi gecikmesi ölçülüyor, genlik ölçülmüyor (F18).

### Aşama 3 — paylaşım
13. Otomatik "en iyi an" yakalama + dikey kadraj çıktısı (A2, A9).

### Aşama 4 — düzeltilecek iki risk
14. bibo-bash kurban tasarımını değiştir (B12) — hem mizah hem mağaza.
15. Tıkanma anındaki reklamı kaldır (E9).

---
## A. KISA VİDEO VE PAYLAŞILABİLİRLİK

*Oyun 10 saniyelik dikey klip üretebiliyor mu?*

### Özet

Paylaşılabilirlik açısından bakınca depodaki asıl sorun grafik kalitesi değil, sekiz oyunun hiçbirinin KLİP ÜRETMEK üzere tasarlanmamış olması. Somut kanıt: `games/*/project.godot` dosyalarında bibo-bash, bibo-tumble, night-hunt ve okey-classic yatay (orientation=0, 1280×720) — yani mizah/ragdoll/yıkım potansiyeli en yüksek üç oyun, Reels/TikTok'ta ekranın yalnız %31,6'sını kaplayacak biçimde çerçevelenmiş; kalan dört oyun 720×1280 ile zaten 9:16 doğuştan doğru. İkinci kanıt: sekiz oyunun tamamında `OS.shell_open`, paylaşım niyeti (share intent), ekran yakalama veya tekrar-oynatma kodu SIFIR; `get_viewport().get_texture().get_image()` çağrısı yalnız `games/bibo-bash/tests/` altındaki QA betiklerinde geçiyor, oyun içinde hiç yok. Üçüncüsü: bibo-tumble'da "ON AIR" tabelası ve "REKLAMLARA GİDİYORUZ!" spiker replikleri, bibo-bash'te "KAMERA SENDE!" görev metni var — yani "yayın/kamera" TEMASI kurulmuş ama MEKANİĞİ hiç kurulmamış; Content Warning'in SpöökTube'u tam olarak bu boşluğu doldurup 2024'ün en çok paylaşılan oyunlarından biri olmuştu. Dördüncüsü: bibo-tumble parkurları 41–86,5 saniye sürüyor (`main.gd` COURSES tablosu), oysa TikTok/Reels'te döngüye giren klip 7–15 saniye, en yüksek tamamlanma oranı 21–34 saniyede. Beşincisi: night-hunt'ta karakter 720 piksel yüksekliğin ~%7-8'i; letterbox sonrası 1920 px'lik telefon ekranında ~46 piksele, yani parmak ucu boyutuna düşüyor — izleyici üç saniyede neye baktığını anlayamıyor, hook rate eşiği olan %30-35 daha kadraj açılmadan kaybediliyor. Önerilen çözüm tek tek yamalar değil: sekiz oyunun ortak `addons/umuty_engine/` katmanına bir ClipKit (halka tampon kayıt + otomatik en iyi an seçimi + dikey klip kamerası + paylaş düğmesi) eklemek; çünkü paylaşım oyunun sonuna iliştirilen bir düğme değil, döngünün parçası olduğunda işe yarıyor. Öncelik sırası nettir: night-hunt ve bibo-tumble en yüksek klip potansiyeline sahip iki oyun, ikisi de yanlış kadrajda ve ikisinde de "başarısızlık anı" ürün olarak değil hata olarak ele alınmış — oysa AppLovin verisinde "fail" tonlu reklamlar en iyi performans gösteren yaratıcıların %26'sı.

### Bulgular (15) — etkiye göre sıralı

#### A1. Sesli tasarlanmış anların görsel ikizi yok — klipler sessiz izleniyor

`etki: YÜKSEK` · `iş: küçük` · `oyun: night-hunt, bibo-dash, bibo-bash, bibo-market`

**İlke.** Bir olayın 'olduğunu' yalnız ses söylüyorsa, o olay klipte hiç olmamış demektir. Sessiz izlemeyi bir erişilebilirlik ayrıntısı değil, varsayılan izleme koşulu olarak kabul etmek gerekiyor. Bu, ses tasarımını gereksizleştirmiyor; her sesli olayın eşzamanlı ve okunabilir bir görsel karşılığı olmasını zorunlu kılıyor.

**Dışarıdan kanıt.** Mobil videoların yaklaşık %85'i sessiz izleniyor; sosyal medyada kullanıcıların %92'sinin sesi kapalı izlediği raporlanıyor. Facebook'ta %85, LinkedIn'de %80, Instagram'da %40 sessiz oynatma. Mobil akıştaki markalı içeriğin %63'ü sessiz izleme için altyazı ve grafiklerle optimize ediliyor.

**Bizdeki sayı.** %85 mobil video sessiz izleniyor. Kural: her SFX olayının ≤ 100 ms içinde başlayan görsel karşılığı olmalı ve bu karşılık kare yüksekliğinin ≥ %5'ini kaplamalı.

**Bizdeki durum.** night-hunt'ta dalga başında 'gece uluması' çalıyor (`scripts/main.gd:205 civarı`) ve zorluk artışını oyuncuya SESLE bildiriyor — sessiz klipte bu bilgi tamamen kayboluyor. bibo-dash'te `_vox_play()` ile jump/hit/cheer/sad/curious vokalleri var (`main.gd` FAZ S bölümü), hiçbirinin görsel karşılığı yok — karakter arkadan görünüyor, yüz ifadesi yok. bibo-bash'te combo 10'da `Engine.time_scale = 0.55` slow-mo var (`scripts/systems/hype_system.gd`) — bu GÖRSEL, iyi bir örnek; ama combo 5'teki `Vfx.burst` yıldızı küçük. bibo-tumble'da spiker replikleri (`FAIL_LINES`, main.gd:249: 'OHHH! NE DÜŞÜŞTÜ!', 'REKLAMLARA GİDİYORUZ!') ekrana `_announce()` ile YAZI olarak da basılıyor — bu doğru yaklaşım, diğer oyunlara örnek alınmalı.

**Yapılacak.** `addons/umuty_engine/scripts/` altına `sessiz_kural.gd` denetleyicisi ekle: her `_play()`/`_vox_play()` çağrısının yanında bir `Vfx`/`_announce` çağrısı olup olmadığını geliştirme sırasında logla. Somut düzeltmeler: night-hunt uluması → ekranın kenarından içeri akan kırmızı vinyet + 'GECE' yazısı; bibo-dash vokalleri → karaktere baş üstü emoji balonu (klip için yüz görünmediğinden tek çözüm); bibo-bash combo → ekran ortasında 3× büyük 'x5 / x10' sayacı.

#### A2. İlk üç saniye testi: sekiz kareden dördü 'ne oyunu bu' sorusunu cevaplayamıyor

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market, night-hunt, bibo-bash, card-royale`

**İlke.** İzleyici izlemeye devam edip etmeyeceğine üç saniyede karar veriyor; o üç saniyede ne olduğunu anlayamazsa kaydırıyor. Suika Game'in yayılma nedenlerinden biri tam buydu: tek bir ekran görüntüsüne bakan biri hedefi anında anlıyor, bu netlik oyun okuryazarlığı olmayan birini bile anında izleyiciye çeviriyor. Yani kadraj okunabilirliği bir grafik meselesi değil, dağıtım meselesi.

**Dışarıdan kanıt.** TikTok'ta hook rate (ilk 3 sn'yi geçen izleyici oranı) için taban 30-35%, üst dilim 40%+; iyi bir 3 saniye tutma oranı %70-80 üstü. En başarılı sosyal oyunlar 'neredeyse hiç açıklama gerektirmiyor'. Ve tek bir dramatik HAREKET, dakikalarca stratejik oynanıştan daha çok etkileşim üretiyor — dönme, takla, çekme, açığa çıkarma, patlatma gibi.

**Bizdeki sayı.** Hook rate hedefi: %30-35 taban, %40+ üst dilim. Karar süresi 3 saniye (TikTok görüntülemeyi 2 sn'de sayıyor, Meta 3 sn'de).

**Bizdeki durum.** Sekiz referans karesini tek tek açtım. GEÇENLER: aurora-2048 (2048 evrensel olarak tanınıyor, ızgara ve '2' okunuyor), okey-classic (Türk izleyici için taşlar anında okunuyor), bibo-dash (koşu bandı şeridi ve çörekler anlaşılıyor). KALANLAR: bibo-market — 5×5 koyu yeşil ızgara üstünde ayırt edilemeyen küçük 3B nesneler, üstte üst üste binen müşteri karakterleri, oyunun ne olduğu anlaşılmıyor; night-hunt — karakter binaların üstünde nokta kadar, düşmanlar sağ üstte küçük mor lekeler, 'ne oluyor' sorusu cevapsız; bibo-bash — izometrik kalabalık sahne, oyuncu karakteri ortada belirsiz, kırmızı halka dışında hiçbir odak yok; card-royale — referans kare oynanış değil MENÜ, klip başlangıcı olarak sıfır değer.

**Yapılacak.** Her oyuna 'soğuk açılış karesi' tanımla ve bunu klip kaydının ilk karesi yap. night-hunt: kamera vurulan düşmana 0,6 sn'lik yakın çekim yapsın (zoom 1,0 → 1,8), ragdoll uzuv kopması kadrajın merkezinde olsun. bibo-market: klip anı 'zincir birleşme' olmalı — kamera birleşen hücreye kilitlensin, ürün T1→T2 dönüşümü 3× ölçekli çizilsin. bibo-bash: ilk kare bir vitrin patlaması olsun, oyuncu değil YIKIM kadrajın merkezinde. card-royale: `docs/qa/baselines/card-royale__Main.png` menü karesi — oynanış referansı olarak Klondike/Spire kareleri kullanılmalı, klip için 'imkânsız çıkış' anı seçilmeli.

#### A3. Karakter kadrajda çok küçük; letterbox sonrası telefonda 46 piksele düşüyor

`etki: YÜKSEK` · `iş: orta` · `oyun: night-hunt, bibo-tumble, bibo-dash, bibo-bash`

**İlke.** Klip izleyicisi karaktere değil, karakterin BAŞINA GELENE bakıyor. Ama başına geleni görebilmesi için karakterin yüzünün, kolunun, bacağının ayırt edilebilir olması gerekiyor. Ragdoll mizahı tamamen uzuv okunabilirliğine bağlı: hangi bacağın büküldüğü görünmüyorsa komik değil, sadece karışık.

**Dışarıdan kanıt.** Vlambeer/oyun hissi geleneğinde okunabilir geri bildirim, cilanın ön koşulu. Dikey videoda birincil metin için önerilen 64-88 px yükseklik (1080×1920'de) bir referans ölçek veriyor: izleyicinin ayırt etmesi beklenen öge kare yüksekliğinin en az %3,5'i olmalı. PEAK'in viral anı 'arkadaşının dayanıklılığı yanlış hesaplayıp aşağı yuvarlanması' — bu ancak düşen kişi net görünürse komik.

**Bizdeki sayı.** night-hunt referans karesinde karakter ~55 px / 720 px = kare yüksekliğinin ~%7,6'sı. Letterbox hesabı: %7,6 × 607 px = 46 px; 1920 px'lik telefon ekranında bu %2,4, yani ~3,7 mm. bibo-tumble kodunda hedef zaten yazılı: `main.gd:1415` yorumunda 'karakter ekran yüksekliğinin %12,5'ini kaplıyordu, rakip engel-parkuru oyunlarında bu oran %18-20'dir' — kamera 11,0'dan 8,0'a çekilmiş. Klip için hedef: dikey kadrajda karakter kare yüksekliğinin %22-28'i.

**Bizdeki durum.** bibo-tumble'da mesafe 11,0 → 8,0'a çekilmiş ve yanal kayma 2,8 yapılmış (`games/bibo-tumble/scripts/main.gd:1425`), FOV 62° korunmuş — bu iyi bir iş ama YATAY kadraj için yapılmış. bibo-dash'te karakter arkadan ve küçük (~230 px / 1280 = %18) ve yüzü hiç görünmüyor — tepki mizahı için yüz şart. night-hunt'ta hiçbir yakınlaşma yok: `scripts/main.gd:130` `_cam.zoom = Vector2(1.0, 1.0)` sabit, ölüm anında bile değişmiyor. bibo-bash izometrik ve oyuncu karakteri sahnedeki NPC'lerle aynı boyutta çiziliyor.

**Yapılacak.** Kalıcı kamera değişikliği yerine OLAY KAMERASI ekle — normal oynanış bozulmaz, yalnız klipe giren an yakınlaşır. night-hunt: `ragdoll.gd` içindeki `limb_broken` ve `died` sinyallerine bağlan; ölüm anında `_cam.zoom` 1,0 → 1,8'e 0,25 sn'de tween'le, 0,8 sn tut, geri dön. bibo-tumble: `player.failed` sinyaline (`main.gd:392`) bağlan; düşüş anında kamera mesafesi 8,0 → 4,5'e insin ve düşen bedeni takip etsin. bibo-dash: çarpma anında kamera karakterin önüne geçip yüzü göstersin (0,5 sn). Üçü de zaten var olan sinyallere bağlanır, yeni mimari gerekmez.

#### A4. Tur süreleri klip süresinin 3-6 katı: 41-86,5 saniyelik parkurlar

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-tumble, bibo-dash, night-hunt`

**İlke.** Algoritma süreyi değil, TAMAMLANMAYI ve TEKRAR İZLENMEYİ ödüllendiriyor. 15 saniyelik ve 5 kez döngüye giren bir klip, bir kez izlenen 30 saniyelik klibi geçiyor. Oyun tarafındaki karşılığı şu: bir turun tamamı klip olamıyorsa, oyunun kendisi 'klip uzunluğunda bir birim' üretmek zorunda — ya kısa tur ya da otomatik seçilmiş en iyi an.

**Dışarıdan kanıt.** TikTok'un 2024-2025 yaratıcı fonu verisinde en yüksek ortalama tamamlanma 21-34 saniyelik videolarda; ama döngü için en verimli aralık 7-15 saniye — bu sürede izleyici sürtünmesiz tekrar izliyor. Instagram tarafında 'erişim Reel'i' 7-15 saniye, tek görsel bedel, tek espri. 10-30 saniyelik turlara sığan mobil oyunlar (Stack Jump, Color Road türevleri) tam da yaratıcının 'tek mükemmel koşu ya da tek komik başarısızlık' gösterip geçebilmesi sayesinde yayıldı.

**Bizdeki sayı.** Klip hedefi: 7-15 sn (döngü için), 21-34 sn (tamamlanma için). Bizim bibo-tumble parkurları: en kısa 41,0 sn (ÇİFTE ÇARK), en uzun 86,5 sn (GÖKYÜZÜ FİNALİ), altın madalya eşikleri 11,0-19,0 sn.

**Bizdeki durum.** `games/bibo-tumble/scripts/main.gd` COURSES tablosunda 40'tan fazla parkur var, `finish` süreleri 41,0-86,5 sn aralığında. Bu oynanış için iyi bir uzunluk ama tek parça klip olarak yayınlanamaz. İlginç olan şu: `gold` eşikleri 11,0-19,0 sn arasında — yani ALTIN MADALYA KOŞUSU zaten tam klip uzunluğunda ve zaten oyunda tanımlı; kullanılmıyor. bibo-dash sonsuz koşu, doğal bir tur sonu yok. night-hunt dalga tabanlı: `WAVE_BASE + wave` düşman, kod yorumunda QA botunun 150 saniyede dalga 1'i geçemediği yazıyor — yani dalga süresi çok uzun.

**Yapılacak.** bibo-tumble'a 'ALTIN KOŞU' klip modu ekle: yalnız altın eşiğin altında bitirilen koşular otomatik kliplenir, 11-19 sn tam hedefte. Ayrıca her parkura ikinci bir mod: 'TEK NEFES' — kontrol noktası yok, ilk düşüşte biter, ortalama süre 8-15 sn, doğal olarak klip uzunluğunda ve başarısızlık anı ürünün kendisi. bibo-dash'e '30 SANİYE' modu (`main.gd`'de zaten `player.distance` ve `_bonus` var, sadece süre sınırı ve sonuç kartı gerekir). night-hunt'a 'tek dalga meydan okuması': tek dalga, süreye karşı, 20-40 sn.

#### A5. Başarısızlık anı ürün olarak ele alınmıyor — oysa en iyi reklamların %26'sı 'fail' tonlu

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-tumble, bibo-dash, night-hunt, bibo-bash`

**İlke.** Başarısızlık klibi başarı klibinden daha çok paylaşılıyor çünkü izleyici kendini üstün konumda buluyor (schadenfreude) ve aynı anda 'ben daha iyisini yaparım' diyerek oyunu indirmeye yöneliyor. Ayrıca başarısızlık öngörülemez; başarı öngörülebilir. Önceki turda bulunan 'mizahın kaynağı şaka değil SÜRPRİZ' ilkesinin doğrudan mekanik karşılığı budur: en büyük sürpriz üreticisi fizik kazalarıdır.

**Dışarıdan kanıt.** AppLovin verisinde 'fail' tonlu reklamlar en iyi performans gösteren yaratıcıların %26'sını oluşturuyor. 2025'in en iyi oynanabilir reklamlarının %42,2'si tamamlanmış bir durumla (kazanma VEYA kaybetme) bitiyor. Psychology & Marketing'de 2026'da yayımlanan çalışma, fail reklamlarının sosyal karşılaştırma yoluyla schadenfreude uyandırıp indirme niyetini artırdığını gösteriyor. Only Up ve Getting Over It tamamen öfke/başarısızlık klipleriyle Twitch'in zirvesine çıktı; PEAK'in viral TikTok anı bir oyuncunun dayanıklılığı yanlış hesaplayıp düşmesiydi.

**Bizdeki sayı.** Fail tonlu yaratıcılar: en iyi performans gösterenlerin %26'sı. Oynanabilir reklamların %42,2'si kazanma/kaybetme ile bitiyor, %40'ı kasıtlı olarak oyun ortasında kesiyor.

**Bizdeki durum.** bibo-tumble bu konuda diğerlerinden ÖNDE: `main.gd:249` FAIL_LINES spiker replikleri ve `main.gd:1475` `_on_fail()` var, düşüş sayısı sayılıyor, 'KURTARIŞ! Düşüş sayılmadı' mekaniği var. Ama düşüşün KENDİSİ vurgulanmıyor: yavaşlatma yok, tekrar oynatma yok, kamera geri çekilmiyor. bibo-bash'te `impact_feedback.gd:44` `_slowmo(0.35, 0.25)` ve hit-stop var ama bunlar BAŞARI anlarında (vuruş), başarısızlıkta değil. night-hunt'ta oyuncu öldüğünde hiçbir özel işlem yok. bibo-dash'te `on_game_over()` (main.gd:2467) sadece müziği durdurup rekoru kaydediyor — 12 satır, hiçbir görsel olay yok.

**Yapılacak.** Ortak 'BAŞARISIZLIK GÖSTERİSİ' rutini: (1) çarpma/düşme anında 60-80 ms hit-stop (önceki turda saptanan eşik) + 0,25 sn `time_scale = 0.35`; (2) kamera 0,4 sn'de yakınlaşıp bedeni takip etsin; (3) ekrana büyük bir replik bassın (bibo-tumble'ın FAIL_LINES'ı tüm oyunlara taşınabilir, oyun temasına göre yeniden yazılarak); (4) 1,2 sn sonra 'SON 5 SANİYEYİ İZLE' düğmesi çıksın. bibo-dash'in `on_game_over()` fonksiyonu bu rutinin ilk uygulama yeri — şu an neredeyse boş.

#### A6. 'Kamera/yayın' teması var ama mekaniği yok — Content Warning boşluğu

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-tumble, bibo-bash`

**İlke.** Paylaşılmak üzere tasarlanmış oyunlar, paylaşımı KURGUNUN İÇİNE gömüyor. Oyuncu 'paylaşayım mı' diye düşünmüyor; oyun zaten ondan içerik üretmesini istiyor. Bu, paylaşımı bir pazarlama eki olmaktan çıkarıp hedefe dönüştürüyor — ve önceki turda saptanan 'mizah paylaşılınca komikleşir' bulgusunun tek mekanik karşılığı bu.

**Dışarıdan kanıt.** Content Warning'de bir oyuncu kamerayı taşıyor, ekip yeraltına inip korkunç şeyler filmliyor, yüzeye çıkıp görüntüyü SpöökTube'a yüklüyor ve izlenme sayısının artmasını izliyor; reklam geliri ekipmanı yükseltiyor. Yüklenen video .webm olarak diske kaydedilebiliyor — yani oyun kendi paylaşım dosyasını üretiyor. Oyun bu tasarımla 2024'ün en çok konuşulan indie başlıklarından biri oldu. Aynı 'paylaşılabilir an merkezli' tasarım REPO, PEAK, Lethal Company hattında 'friendslop' diye adlandırılan ve en çok oynanan değil EN ÇOK VİRAL OLAN kategoriyi kurdu.

**Bizdeki sayı.** sayisal esik yok

**Bizdeki durum.** Tema zaten kurulu ve bu büyük bir şans: bibo-tumble referans karesinde ekranın ortasında 'ON AIR' tabelası duruyor, spiker replikleri 'REKLAMLARA GİDİYORUZ!', 'JÜRİ BUNU KONUŞACAK!' diyor, HUD'da 'CESARET / TAKLA / KURTARIŞ' sayaçları var — yani oyun kendini bir TV şovu olarak sunuyor. bibo-bash referans karesinde görev metni 'MEYDANDAKİ KASALARI PARAMPARÇA ET — KAMERA SENDE!' ve HUD'da 'HYPE' sayacı var (`scripts/systems/hype_system.gd`). Ama iki oyunda da kamera/yayın SADECE dekor: ne kayıt var, ne izlenme sayısı, ne yükleme, ne paylaşım. Kurgu söz veriyor, mekanik tutmuyor.

**Yapılacak.** bibo-tumble'ı program mantığına oturt: her parkur bir 'BÖLÜM', koşu bitince 'YAYIN SONUCU' ekranı — izlenme sayısı = (takla × 100 + kurtarış × 250 + süre bonusu − düşüş × 200). İzlenme sayısı yeni parkur/kostüm açsın. Ekranın altında tek düğme: [KLİBİ PAYLAŞ]. bibo-bash'te HYPE puanı zaten var (`hype_system.gd` score/combo/peak_combo); onu doğrudan 'izlenme' olarak sun ve görev sonunda en yüksek combo anının klibini üret. Bu iki oyunda tema hazır olduğu için maliyet düşük, kazanç yüksek.

#### A7. night-hunt en güçlü klip kozumuz ve en az yatırım almış oyun

`etki: YÜKSEK` · `iş: orta` · `oyun: night-hunt`

**İlke.** Fizikten doğan sürpriz, senaryolu olaydan her zaman daha paylaşılabilir — çünkü aynı klip iki kez üretilemez ve izleyici 'bu gerçekten oldu' diye hissediyor. Aktif ragdoll, bu sürprizin en verimli üreticisi: hasar arttıkça tork düşüyor, beden kendi kendine tökezliyor, kimse bunu tasarlamıyor.

**Dışarıdan kanıt.** Suika Game'in izlenebilirliği tam olarak fiziğin öngörülemezliğinden geliyordu: meyveler robot gibi düşmüyor, yuvarlanıyor, planlanmayan boşluklara kayıyor; kafadaki düzenli strateji ile ekrandaki kaos arasındaki gerilim 'bir tur daha'yı da izlenirliği de üretiyor. Twitch izlenmesi Mayıs-Ağustos 2023 arasında astronomik biçimde arttı ve Switch satışları viral olmadan önceki günlük seviyesinin 50.000 katına çıktı; oyun 3,6 milyondan fazla sattı. Only Up ve Getting Over It de aynı mekanizmayla — fiziksel kaza + öfke — Twitch'in zirvesine çıktı.

**Bizdeki sayı.** Suika Game: günlük indirme 50.000× artış, 3,6M+ satış (Kasım 2023), aylık 2,84M saat izlenme. night-hunt'ta uzuv hasar çarpanları hâlihazırda tanımlı: kafa 3,0 / gövde 1,0 / kol 0,6 / bacak 0,7.

**Bizdeki durum.** `games/night-hunt/scripts/entities/ragdoll.gd` okundu ve mimari gerçekten sağlam: gövde yaşarken kinematik, uzuvlar eklemli fizik gövdeleri, can düştükçe PD kontrolünün tork katsayısı düşüyor — 'sendeleme için ayrı animasyon yazılmaz, fizik gerisini yapar'. Bu tam olarak klip üreten mekanik. AMA: oyun yatay (1280×720), kamera sabit (`main.gd:130` zoom 1,0), ölümde yakınlaşma yok, yavaşlatma yok, `died()` sinyaline bağlı hiçbir gösteri yok, karakter kare yüksekliğinin ~%7,6'sı. Yani depodaki en iyi klip motoru, en kötü kadrajda çalışıyor. Ayrıca 205 MB ile en küçük proje — en az yatırım almış olan.

**Yapılacak.** Öncelik sırası: (1) dikeye çevir — 720×1280, `_cam.zoom` 0,70 civarında dengelenerek yatay görüş korunur; (2) `ActiveRagdoll.died()` sinyaline 'AV KAMERASI' bağla: zoom 1,8, `Engine.time_scale = 0.35`, 0,7 sn, ardından normale dönüş; (3) `limb_broken` sinyalinde 60-80 ms hit-stop (önceki turda saptanan eşik) + birkaç ondalık derece kamera dönüşü; (4) tur sonunda 'EN İYİ AV' klibi — en yüksek uzuv hasarlı ölüm; (5) dalga süresini 20-40 sn'ye indirip klip uzunluğuna oturt.

#### A8. Dört oyun yatay kadrajda: Reels'te ekranın yalnız %31,6'sını kaplıyor

`etki: YÜKSEK` · `iş: büyük` · `oyun: bibo-bash, bibo-tumble, night-hunt, okey-classic`

**İlke.** Telefonda izleyici, bir şeyin ne kadar ekran kapladığı ile ne kadar önemli olduğu arasında doğrudan bağ kuruyor. Yatay klip, dikey akışa letterbox bantla giriyor; daha ilk karede 'masaüstünden alınmış eski içerik' diye etiketleniyor ve parmak kaymadan önce kararı veriyor. Dikey kadraj sadece estetik tercih değil, algoritmanın tamamlanma sinyalini besleyen fiziksel alan meselesi.

**Dışarıdan kanıt.** Instagram Reels/TikTok ölçümlerinde 9:16 dikey içerik mobilde 16:9'a göre %300 daha fazla ekran alanı kaplıyor; 2025 Q1 kıyaslamalarında doğru biçimlendirilmiş dikey Reels yatay içeriği ortalama %45 geçmiş, dikey videoda tamamlanma oranı %90 seviyesinde raporlanıyor. Yatay video Reels'te üstte ve altta geniş siyah bantlarla küçük görünüyor ve etkileşim belirgin biçimde düşüyor. 2025'in viral oyunları (PEAK 10M+ satış, REPO) masaüstü oyunları olmasına rağmen klipleri DİKEY kesilerek yayıldı — kaynak biçim değil, yayın biçimi belirleyici.

**Bizdeki sayı.** 0,5625 × 0,5625 = %31,64. Somut: 1280×720 kare 1080 px genişliğe ölçeklenince 607 px yüksekliğe iner; 1920 px'lik dikey karede üstte ve altta 656'şar piksel boş bant kalır. Yani oyun görüntüsü telefon ekranının üçte birinden azını kaplar.

**Bizdeki durum.** `games/*/project.godot` okundu. YATAY (window/handheld/orientation=0, 1280×720): bibo-bash, bibo-tumble, night-hunt, okey-classic. DİKEY (orientation=1, 720×1280 = tam 9:16): aurora-2048, bibo-dash, bibo-market, card-royale. Aksilik şu ki klip potansiyeli en yüksek üç oyun — bibo-tumble (düşme mizahı), bibo-bash (yıkım), night-hunt (aktif ragdoll) — tam da yanlış kadrajda; klip üretmesi en zor olan üçü (aurora-2048, card-royale, bibo-market) doğru kadrajda.

**Yapılacak.** night-hunt için: `games/night-hunt/project.godot` içinde orientation=1 / 720×1280'e geçiş fizibilitesi ölç — oyun 2B yandan kaydırmalı, `scripts/main.gd:130` satırındaki `_cam.zoom = Vector2(1.0,1.0)` değeri ile görüş alanı ayarlanabilir; dikeyde yatay görüş daralacağı için zoom 0,65-0,75 aralığında denenmeli. bibo-tumble ve bibo-bash 3B olduğu için tam çevirme pahalı; onlara bunun yerine KLİP KAMERASI MODU ekle: `addons/umuty_engine/scripts/` altına `clip_cam.gd` — ikinci bir Camera3D + 720×1280 SubViewport, yalnız klip kaydı sırasında etkin, oyun ekranı yatay kalır ama kaydedilen görüntü dikey çıkar. okey-classic yatay kalabilir (dört kişilik masa genişlik istiyor) ama klip için 'kazanan el' anını dikey çerçeveleyen ayrı bir sonuç kamerası gerekir.

#### A9. Sekiz oyunun tamamında paylaşım, ekran yakalama ve tekrar-oynatma kodu SIFIR

`etki: YÜKSEK` · `iş: büyük` · `oyun: sekizi de`

**İlke.** Paylaşım oyunun sonuna iliştirilen bir düğme değil, çekirdek döngünün parçası olduğunda işe yarıyor. Oyuncunun paylaşmak için oyundan çıkıp ekran kaydı açması, kırpması, yüklemesi gereken her adım dönüşümü düşürüyor; sürtünme arttıkça K-faktörü sıfıra yaklaşıyor. Organik büyüme planlayan bir yapımcı için bu, reklam bütçesinin yerine geçecek tek kaldıraç.

**Dışarıdan kanıt.** Applifier'ın Everyplay'i 2012'de tam bu akışı kurmuştu: oyun-bitti ekranında anında tekrar oynatma → tek dokunuşla izle → tek dokunuşla kırp → tek dokunuşla paylaş. Aynı desen 2025'te platform seviyesinde standartlaştı: iPhone'da Instant Replay ile son birkaç saniye geri sarılıp kaydedilebiliyor, Meta Horizon Worlds 'seçili oynanış anlarını' otomatik kaydedip galeriye gönderiyor. Viral döngü literatüründe K-faktör 0,2 değerli, 0,5+ mükemmel sayılıyor; ve paylaşım mekanizmasının çekirdek döngünün İÇİNDE olması, kullanıcı çabasının en aza indirilmesi şart koşuluyor.

**Bizdeki sayı.** Hedef K-faktör 0,2 (değerli) – 0,5 (mükemmel). Paylaşıma giden yol en fazla 2 dokunuş olmalı: [PAYLAŞ] → sistem paylaşım sayfası. Klip süresi 10-15 sn, dosya 720×1280, hedef boyut ≤ 8 MB.

**Bizdeki durum.** Grep sonucu kesin: `games/*/scripts` altında `OS.shell_open` YOK, `JavaClassWrapper` YOK, `Engine.has_singleton` YOK — yani hiçbir oyunda yerel paylaşım niyeti çağrılmıyor. `get_viewport().get_texture().get_image()` yalnız `games/bibo-bash/tests/hud_frame_shot.gd:43` ve `games/bibo-bash/tests/shot_debris.gd:90` içinde, ikisi de QA görsel regresyon betiği; oyun kodunda hiç geçmiyor. Aramada çıkan 'share' eşleşmelerinin tamamı `shared/` yol adı ya da kart oyunu terimleri (`card-royale/scripts/core/*`); işlevsel paylaşım değil.

**Yapılacak.** Sekiz oyunun tamamı `games/<oyun>/addons/umuty_engine/scripts/` klasörünü paylaşıyor (doğrulandı: hepsinde var). Buraya `clip_kit.gd` ekle. Üç parça: (1) `capture()` — SubViewport'tan 720×1280 kare dizisi, 30 fps × 12 sn = 360 kare halka tampon, PNG dizisi olarak `user://clip/`; (2) `encode()` — Godot'ta yerleşik video kodlayıcı yok, bu yüzden ilk sürümde GIF/APNG yerine 'en iyi 3 kare + büyük skor kartı' PNG'si üret (tek dokunuşla paylaşılır, video kadar iyi değil ama sıfırdan sonsuz kat iyi); (3) `share()` — cengiz-pz/godot-android-share-plugin (Godot 4.4.1 uyumlu, Godot SDK Integrations altında) ile `share_image(path)`; iOS için Shin-NiL/Godot-Share. Not: eklenti Godot 4.4 ile bilinen bir hata yüzünden çalışmıyor, 4.4.1+ gerekiyor — depo 4.6 kullandığı için sorun yok ama sürüm doğrulanmalı.

#### A10. Otomatik en iyi an yakalama yok — oyuncudan kayıt yapmasını beklemek dönüşümü öldürüyor

`etki: YÜKSEK` · `iş: büyük` · `oyun: bibo-bash, night-hunt, bibo-tumble, bibo-dash`

**İlke.** En iyi anlar planlanmıyor, oluyor. Oyuncu 'şimdi kayıt alsam' diye düşündüğünde an çoktan geçmiş oluyor. Çözüm halka tampon: oyun sürekli son N saniyeyi hafızada tutuyor, olay tetiklendiğinde geriye dönüp o pencereyi kaydediyor. Bu, oyuncunun hiçbir şey yapmadan elinde paylaşılabilir bir dosya bulmasını sağlıyor.

**Dışarıdan kanıt.** Everyplay'in akışı tam buydu ve amacı reklam maliyetleri artarken keşfi ücretsizleştirmekti. 2025'te aynı desen platformlaştı: iPhone Instant Replay son birkaç saniyeyi geri sarıp kaydediyor; Meta Horizon Worlds 'seçili oynanış anlarını' otomatik kaydedip uygulama galerisine gönderiyor ve bunu açıkça 'sosyal VR'ı daha viral yapmak' için yaptığını söylüyor.

**Bizdeki sayı.** Halka tampon: 12 saniye × 30 fps = 360 kare. Olay öncesi 8 sn + olay sonrası 4 sn. 720×1280 karede sıkıştırılmamış RGB8 ≈ 2,7 MB/kare — bu yüzden ya 360×640'a düşürülmeli (0,7 MB/kare, 360 kare ≈ 250 MB, yine fazla) ya da yalnız OLAY ANINDAN itibaren kayıt yapılmalı. Pratik ilk sürüm: olay tetiklendiğinde ileriye doğru 4 sn × 20 fps = 80 kare, 360×640, ≈ 55 MB geçici bellek.

**Bizdeki durum.** Hiçbir oyunda tampon yok. Ama tetikleyici sinyaller HAZIR: bibo-bash'te `HypeSystem.changed(score, combo)` ve combo%10 slow-mo (`hype_system.gd`), `impact_feedback.gd` çarpma olayları, `boss_actor.gd:54` `Engine.time_scale = 0.3` patron anı; night-hunt'ta `ActiveRagdoll` sinyalleri `died()`, `limb_hit(limb, damage)`, `limb_broken(limb)`; bibo-tumble'da `player.failed` ve takla/kurtarış olayları (`main.gd:1448` 'takla', 1459 'kurtarış'); bibo-dash'te `MissionTracker.on_event()` (`scripts/systems/mission_tracker.gd:48`). Yani 'ne zaman kaydedilecek' sorusunun cevabı dört oyunda da kodda duruyor.

**Yapılacak.** `addons/umuty_engine/scripts/clip_kit.gd` içine `mark_highlight(agirlik: float, etiket: String)` API'si koy. Oyunlar bunu var olan sinyallerden çağırsın: bibo-bash combo ≥ 10 → ağırlık 3,0; patron ölümü → 5,0. night-hunt kafa vuruşu (`LIMB_DAMAGE[Limb.HEAD] = 3.0`) → 2,0; çoklu ölüm → 4,0. bibo-tumble takla zinciri ≥ 3 → 3,0; kurtarış → 2,5; son düşüş → 4,0. Tur sonunda en yüksek ağırlıklı an seçilir ve o pencere kliplenir. Ağırlık eşiği 2,5 altındaki turda klip önerilmez — yoksa her turda paylaş dayatması bıkkınlık yaratır.

#### A11. HUD platform güvenli alanlarını hesaba katmıyor — skorun üstüne kullanıcı adı biniyor

`etki: orta` · `iş: küçük` · `oyun: sekizi de (öncelik bibo-market, bibo-dash)`

**İlke.** Klip yayınlandığında ekranın kenarları platformun kendi arayüzüne ait; oraya konan her bilgi kaybolur. Oyun HUD'u ekranın köşelerine yerleştirildiğinde bu, oyun içinde doğru ama klipte yanlış olur. Klip modu, HUD'un yeniden yerleşimini gerektirir.

**Dışarıdan kanıt.** TikTok 1080×1920 karede metin güvenli alanı yaklaşık 1080×1420; üstten 108 px, alttan 320 px boş bırakılması öneriliyor; üst bant kullanıcı adı ve ses etiketi için ~150-200 px. Instagram/Facebook Reels için güvenli alan 1010×1280, üstten 220 px, alttan 420 px. Genel kural: metin dikeyde kadranın orta %80'i, yatayda orta %90'ı içinde kalmalı; alt kenardan %15-25 uzak durmalı.

**Bizdeki sayı.** TikTok: üstten 108 px, alttan 320 px (1080×1920 üzerinde). Reels: üstten 220 px, alttan 420 px. En kısıtlayıcısını al: üstten 220 px = kare yüksekliğinin %11,5; alttan 420 px = %21,9. Yani klip HUD'u dikey kadranın yalnız %66,6'lık orta bandını kullanabilir.

**Bizdeki durum.** Referans karelerinde her oyunda kritik bilgi tam risk bölgesinde: bibo-dash'te 'SKOR 25' sol üst köşede (~y=30/1280 = %2,3 — Reels'te kullanıcı adının altında kalır), görev listesi sağ üstte, alt kenarda ilerleme çubuğu. aurora-2048'de 'SKOR / EN İYİ' kartları y≈150-260 (%12-20) — sınırda. bibo-market'te 'GÜN 1 — MÜŞTERİ 0/5' paneli en üstte ve altındaki 'HAMLE 6' satırıyla ÜST ÜSTE BİNİYOR (sahibinin şikâyet ettiği çakışma bu karede görünüyor). bibo-tumble ve night-hunt yatay olduğu için HUD'ları letterbox bandın içinde kalıyor ama zaten okunamayacak kadar küçülüyor. `addons/umuty_engine/scripts/safe_area.gd` var ve `game_shell.gd` onu yüklüyor — yani altyapı mevcut, ama cihaz çentiği için, platform klip alanı için değil.

**Yapılacak.** `safe_area.gd`'ye ikinci bir mod ekle: `klip_modu(true)` çağrıldığında tüm HUD ögeleri üstten %13, alttan %23 iç marja çekilsin. Klip kaydı sırasında otomatik etkinleşsin. Ayrıca klibe basılacak bilgi minimuma insin: yalnız tek büyük sayı (skor/izlenme/mesafe) + oyun adı; görev listesi, HP çubuğu, düğmeler klipte gizlensin. bibo-market'teki üst üste binme ayrı bir hata — `GÜN 1 — MÜŞTERİ` paneli ile `HAMLE/EN İYİ ÜRÜN` satırı aynı dikey aralığı paylaşıyor, panel yüksekliği veya ikinci satırın y konumu düzeltilmeli.

#### A12. Klipteki yazı boyutu eşiği: yatay oyunlarda metin okunamayacak kadar küçülüyor

`etki: orta` · `iş: küçük` · `oyun: bibo-bash, bibo-tumble, night-hunt, okey-classic`

**İlke.** Ses kapalı izlenen bir klipte anlatının tamamı yazıya ve görsele biniyor. Yazı okunmuyorsa klip anlamını kaybediyor. Ve yazı boyutu mutlak değil, YAYIN karesine göre değerlendirilmeli — 1280 genişlikte iyi görünen bir yazı, letterbox'lanıp 1080'e ölçeklendiğinde küçülüyor.

**Dışarıdan kanıt.** 1080×1920 dikey videoda birincil metin için 48-72 px, en iyi performans 64-88 px arası; ikincil metin 32-40 px; minimum okunabilir gövde metni ~44 px. Satır uzunluğu dikey mobil düzende 24-28 karakter. Sans-serif ve yüksek kontrast (koyu yarı saydam zemin üstünde beyaz) şart. Ve masaüstü önizlemesi güvenilir değil — gerçek telefonda kontrol edilmeli.

**Bizdeki sayı.** Klip karesinde birincil metin ≥ 64 px (1080×1920 üzerinde), yani kare yüksekliğinin ≥ %3,33'ü. Yatay oyunlarda ölçek katsayısı 0,84 (1080/1280); bu yüzden 1280 genişlikte tasarlanan yazı ≥ 76 px olmalı ki klipte 64 px'e insin. Satır ≤ 28 karakter.

**Bizdeki durum.** bibo-bash referans karesindeki görev metni 'MEYDANDAKİ KASALARI PARAMPARÇA ET — KAMERA SENDE!' 48 karakter — dikey klip için 28 karakter sınırının neredeyse iki katı ve tek satırda sığmayacak. Başlık 'GÖREV 1 – AÇILIŞ GÜNÜ' iyi (21 karakter). bibo-tumble'ın üst şeridi 'ÇATI KLASİĞİ SÜRE 0.0S DÜŞÜŞ 0 REKOR –' tek satırda dört ayrı bilgi taşıyor, 1280→1080 ölçeğinde her biri ~20 px'e iner, klipte okunmaz. night-hunt'ın sol altındaki 'Tabanca / İğne gibi isabet, kısa menzil — uzuv nişanı için' açıklaması klipte tamamen kaybolur. Buna karşılık aurora-2048'in 'SKOR / 0' kartları ve bibo-dash'in 'SKOR 25'i doğru ölçekte.

**Yapılacak.** Klip modunda HUD metni iki kademe büyüsün ve kısalsın: bibo-tumble üst şeridi klipte yalnız 'SÜRE 12.4' göstersin (tek bilgi, ≥ 80 px); bibo-bash görev metni klipte gizlensin, yerine yalnız 'HYPE 1240' kalsın. Uzun metinler 28 karakterde kırılsın — `addons/umuty_engine/scripts/ui_kit.gd` içine satır kırma yardımcısı eklenebilir (zaten UI üretim merkezi orası). Kontrol: klip PNG'sini gerçek telefonda aç, kol mesafesinden okunuyor mu diye bak; masaüstü önizlemesine güvenme.

#### A13. Klip üretimi ölçülmeden geliştirilmemeli — depoda zaten QA kare altyapısı var

`etki: orta` · `iş: küçük` · `oyun: sekizi de`

**İlke.** Paylaşılabilirlik göz kararı değerlendirilemez; 'bu klip iyi mi' sorusunun cevabı ancak gerçek telefonda, gerçek akış içinde alınır. Ama geliştirme sırasında en azından üretilen klibin ilk karesinin üç saniye testini geçip geçmediği otomatik kontrol edilebilir.

**Dışarıdan kanıt.** Altyazı ve metin yerleşimi için masaüstü önizlemesinin güvenilmez olduğu, mutlaka gerçek telefon ekranında kontrol edilmesi gerektiği açıkça öneriliyor. Hook rate ölçümü de yalnız yayınlandıktan sonra alınabiliyor: TikTok tabanı %30-35, üst dilim %40+; buna karşılık iyi bir 3 saniye tutma oranı %70-80 üstü.

**Bizdeki sayı.** Doğrulama eşikleri: klip ilk karesinde ana özne kare yüksekliğinin ≥ %22'si olmalı; birincil metin ≥ %3,33 (64 px / 1920); güvenli alan dışına taşan HUD ögesi sayısı = 0; klip süresi 7-15 sn.

**Bizdeki durum.** `docs/qa/baselines/` altında 55 referans kare ve `_thresholds.json` var; `tools/qa/visual.py` ve `tools/qa/shoot.gd` çalışıyor. `game_shell.gd` içindeki `qa_play()` yorumunda önemli bir geçmiş ders yazılı: referans kareler önceden MENÜYÜ yakalıyordu, beş 3B oyunun beşinde de oyun ekranı görsel regresyon kapsamının tamamen dışındaydı. Aynı tuzak klip tarafında da geçerli — `card-royale__Main.png` hâlâ menü karesi. Yani ölçüm altyapısı var ama klip ölçütü tanımlı değil.

**Yapılacak.** `tools/qa/` altına `clip_check.py` ekle: her oyun için klip modunda tek kare üret (720×1280), üstten %13 ve alttan %23 bantlarında piksel değişimi olup olmadığını ölç (HUD taşması denetimi), ana öznenin bounding box yüksekliğini ölç (≥ %22 mi), ve kareyi `docs/qa/baselines/clip/<oyun>__clip.png` olarak sakla. Böylece klip kalitesi görsel regresyon gibi korunur. Ayrıca gerçek telefonda haftada bir el kontrolü: klibi TikTok'a taslak olarak yükle, arayüz kaplamasıyla birlikte bak, kol mesafesinden okunuyor mu kontrol et.

#### A14. Sessiz oyunlar (aurora-2048, card-royale, okey-classic) için klip anı 'imkânsız hamle' olmalı

`etki: orta` · `iş: orta` · `oyun: aurora-2048, card-royale, okey-classic`

**İlke.** Fizik mizahı üretemeyen oyunlarda paylaşılabilir an, kaostan değil BECERİDEN doğar: izleyicinin 'bunu nasıl gördü' dediği hamle. Bu tür klipler daha dar bir kitleye ulaşıyor ama izleyen kişide çok daha yüksek indirme niyeti bırakıyor, çünkü 'ben de yapabilir miyim' sorusu doğrudan oyunla ilgili.

**Dışarıdan kanıt.** Kısa video oyun içeriğinde çalışan formatlar: öne çıkan hamleler (highlight plays), komik başarısızlıklar, hızlı ipuçları ve tepkiler. TikTok'ta oyun içeriği ortalama %2,5 etkileşim alıyor, küçük hesaplarda %7,5'e çıkıyor; oyun içeriği için %4-8 iyi, %10 üstü istisnai sayılıyor. Türkiye'de 29,9 milyon TikTok kullanıcısı var — Türkçe kart/okey içeriği için hazır bir kitle.

**Bizdeki sayı.** Oyun içeriği etkileşim oranı: ort. %2,5, küçük hesaplarda %7,5; iyi aralık %4-8, istisnai %10+. Türkiye TikTok kullanıcısı: 29,9 milyon.

**Bizdeki durum.** aurora-2048'de referans kare temiz ve okunaklı (dikey, 720×1280, ızgara net) ama hiçbir kutlama/doruk anı görünmüyor; 2048 karosuna ulaşma anı için özel bir gösteri var mı, kodda göremedim. card-royale'de `scripts/systems/juice.gd` var (iyi işaret) ve 48 oyun barındırıyor ama referans karesi MENÜ — oynanış klibi için hiç hazırlık yok. okey-classic yatay (1280×720) ve referans karede 'SENİN SIRAN — taş at' bilgisi soluk gri, klipte kaybolur; oysa okey'in doğal klip anı 'çift açma / el bitirme' — Türkiye'de doğrudan tanınan bir an.

**Yapılacak.** aurora-2048: 1024 ve 2048 karolarına ulaşıldığında 2,5 sn'lik tam ekran kutlama (ekranı dolduran karo + parçacık) ve otomatik 'BAŞARDIM' kartı üret — paylaşılabilir tek kare. card-royale: her oyun türü için tek bir 'doruk an' tanımla (Klondike'ta son kart açılışı, Spire'da tek turda öldürme, TriPeaks'te uzun zincir) ve `juice.gd`'ye bağla; ayrıca oynanış referans kareleri menü yerine gerçek oyun olmalı. okey-classic: 'EL BİTTİ' anında masa kamerası taşları büyüterek dikey çerçeveye alsın, kazanan el 3 sn boyunca ekranda kalsın, altına [PAYLAŞ] düğmesi.

#### A15. bibo-market klip üretemiyor: birleşme oyununun doruk anı hiç vurgulanmıyor

`etki: orta` · `iş: orta` · `oyun: bibo-market`

**İlke.** Birleştirme türü doğası gereği yavaş ve sessiz; klip üretebilmesi için tek bir anı abartması gerekiyor: zincirleme birleşme. Bu tür kliplerin çalışan biçimi 'tatmin edici' (satisfying) kategorisi — tek dramatik hareket, tekrar tekrar izlenen kısa döngü. Ama hareket görünmüyorsa tatmin de yok.

**Dışarıdan kanıt.** Tek bir dramatik hareket, dakikalarca stratejik oynanıştan daha fazla etkileşim üretiyor; dikkat çeken hareket türleri arasında dönme, takla, çekme, açığa çıkarma ve açma sayılıyor. Döngüye giren klip için ideal aralık 7-15 saniye — bu sürede izleyici sürtünmesiz tekrar izliyor ve tekrar izleme algoritmada güçlü sinyal.

**Bizdeki sayı.** Klip döngü hedefi 7-15 sn. Zincir birleşme animasyonu ≥ 0,45 sn sürmeli ve birleşen ürün en az 2,5× ölçeğe çıkıp geri dönmeli ki hareket okunsun.

**Bizdeki durum.** `docs/qa/baselines/bibo-market__main.png` incelendi: 5×5 ızgara koyu yeşil, üstündeki ürünler küçük ve düşük kontrastlı (turuncu kutu, beyaz küre, kırmızı disk); hangi ürünün hangi kademede olduğu tek bakışta anlaşılmıyor. Üstteki müşteri karakterleri HUD paneliyle ve birbiriyle çakışıyor (sahibinin 'karakterler üst üste biniyor' şikâyeti bu karede doğrulanıyor). Alt kısımda '+ SANDIK' ve 'ALBÜM' düğmeleri klip alanının tam ortasında. Birleşme anına dair hiçbir görsel doruk yok. Önceki turda saptanan 'sistem eksikliği yok, yakın hedef eksikliği olabilir' notu burada da geçerli: 3 zincir, 30 ürün, 20 bölüm var ama paylaşılacak tek bir an yok.

**Yapılacak.** (1) Zincirleme birleşme tespiti ekle: art arda 3+ birleşme olduğunda kamera zincire kilitlensin, her birleşmede 0,45 sn'lik 2,5× ölçek darbesi ve renkli iz bıraksın, ekranın ortasına 'ZİNCİR ×4' yazılsın (≥ 64 px). (2) Zincir bittiğinde son kare otomatik 'ZİNCİR ×N' kartı olarak kaydedilsin. (3) Izgara kontrastı: koyu yeşil zemin üstündeki ürünler kademe rengiyle çevrelensin (T1 gri, T2 yeşil, T3 mavi, T4 mor, T5 altın) — hem oynanış okunabilirliği hem klip okunabilirliği aynı düzeltmeden kazanır. (4) Üstteki müşteri çakışması ayrı hata olarak düzeltilmeli; klip üretmeden önce bu temizlenmezse her klipte görünür.

<details><summary>Kaynaklar (50)</summary>

- <https://www.kidobum.com/blogs/tactical-briefing/what-makes-a-game-tiktok-friendly-in-2026-the-viral-formula-for-party-games>
- <https://www.cloutboost.com/blog/how-to-make-your-video-game-viral-using-tiktok>
- <https://www.gamesradar.com/watermelon-game-is-the-switchs-latest-viral-sensation-and-its-booming-in-popularity-two-years-after-its-launch/>
- <https://automaton-media.com/en/news/20231005-22096/>
- <https://en.wikipedia.org/wiki/Suika_Game>
- <https://www.kokutech.com/blog/gamedev/design-patterns/unique-mechanics/suika-game>
- <https://mobilegamer.biz/critics-week-nicole-carpenter-on-the-unexpected-genius-of-suika-game/>
- <https://www.nintendolife.com/news/2023/10/random-switch-exclusive-watermelon-game-goes-viral-eshop-downloads-skyrocket>
- <https://store.steampowered.com/app/2881650/Content_Warning/>
- <https://en.wikipedia.org/wiki/Content_Warning>
- <https://content-warning.fandom.com/wiki/Sp%C3%B6%C3%B6ktube>
- <https://www.newsweek.com/entertainment/video-games/what-repo-viral-horror-video-game-explained-2046020>
- <https://markets.financialcontent.com/stocks/article/getfeatured-2025-4-24-indie-horror-game-repo-goes-viral-with-youtubers-and-fans-of-funny-gameplay-clips>
- <https://streamscharts.com/news/repo-twitch-viewership>
- <https://www.businesswire.com/news/home/20250912320056/en/National-Video-Game-Day-Report-Reveals-Top-25-Most-Viral-Games>
- <https://www.tweaktown.com/news/107179/peak-confirmed-to-have-sold-more-than-10-million-copies/index.html>
- <https://en.wikipedia.org/wiki/Peak_(video_game)>
- <https://screenrant.com/peak-viral-game-popular/>
- <https://www.dexerto.com/gaming/what-is-only-up-climbing-game-goes-viral-as-streamers-cant-stop-raging-at-it-2189869/>
- <https://en.wikipedia.org/wiki/Only_Up!>
- <https://www.sellerscommerce.com/blog/video-marketing-statistics/>
- <https://www.manchesterdigital.com/post/title-productions/mute-is-the-new-norm-why-captions-win-in-2025-video>
- <https://reelmind.ai/blog/instagram-reels-aspect-ratio-mastering-vertical-content-distribution>
- <https://growthscribe.com/instagram-reel-aspect-ratio/>
- <https://kreatli.com/guides/tiktok-safe-zone>
- <https://www.ignitesocialmedia.com/content-creation/what-are-the-safe-zones-for-tiktoks-and-instagram-reels/>
- <https://www.shortimize.com/blog/video-length-sweet-spots-tiktok-reels-shorts>
- <https://smmnut.com/blog/tiktok-loop-content-strategy-2025/>
- <https://sepia-lab.com/en/blog/hook-rate-benchmarks>
- <https://www.shortimize.com/blog/what-is-a-good-view-rate-for-tiktok>
- <https://onlinelibrary.wiley.com/doi/10.1002/mar.70130>
- <https://medium.com/myappfree/the-secret-behind-fail-ads-for-mobile-games-21c765ba64ea>
- <https://appagent.com/blog/the-state-of-playable-ads-in-2025-mid-year-strategic-review/>
- <https://nautil.us/why-do-we-love-fail-videos-235453>
- <https://www.researchgate.net/publication/400493900_Watching_the_Misfortunes_of_Others_Immoral_Behavior_but_Not_Responsibility_Leads_to_Schadenfreude_About_Fail_Video_Clips>
- <https://gamesbeat.com/applifiers-everyplay-shares-videos-of-your-best-mobile-game-replays/>
- <https://roadtovr.com/meta-is-testing-instant-replay-feature-in-horizon-worlds-to-make-social-vr-more-viral/>
- <https://www.blog.udonis.co/mobile-marketing/mobile-games/k-factor>
- <https://www.tapp.so/mobile-app-viral-loops/>
- <https://github.com/cengiz-pz/godot-android-share-plugin>
- <https://godotengine.org/asset-library/asset/2542>
- <https://github.com/Shin-NiL/Godot-Share>
- <https://proxidize.com/research/tiktok-statistics/>
- <https://coopboardgames.com/statistics/tiktok-gaming-video-engagement-rates/>
- <https://clypse.ai/blog/complete-guide-short-form-video-gamers-2026>
- <https://www.techtimes.com/articles/313453/20251218/viral-gameplay-2026-why-live-gaming-clips-dominate-youtube-shorts-tiktok-feeds.htm>
- <https://www.itnavideo.com/blog/caption-font-size-guide-reels>
- <https://www.rocketshiphq.com/text-overlays-video-ads-mobile/>
- <https://www.rev.com/blog/best-open-caption-font-sizes-for-videos-on-social-media>
- <https://apptica.com/blog/how-influencer-marketing-is-reshaping-mobile-game-user-acquisition/>

</details>

---

## B. FİZİKSEL KOMEDİ MEKANİĞİ

*Mizah mekanik mi, yoksa yalnız tema mı?*

### Özet

Bu turun tek sorusu vardı: bizde mizah MEKANİK mi, yoksa yalnız TEMA mı? Kod ve kareler incelendiğinde cevap net — sekiz oyunun yalnız birinde (night-hunt) mizah üretebilecek gerçek bir fizik sistemi var, o da ton olarak komedi değil, karanlık bir av oyunu. bibo-tumble "düşme mizahı" oyunu olarak tasarlanmış ama düşüşün KENDİSİ kodda yok: karakter y=-6.0 eşiğinin altına inince `failed.emit()` çıkıyor ve AYNI KAREDE ışınlanıyor; ne ragdoll, ne yavaş çekim, ne kamera hareketi, ne hit-stop, ne katmanlı ses — oyunun adını taşıyan 0,71 saniyelik an ekranda hiç görünmüyor. bibo-bash'te yıkım var ama 12,6 m/s ile savrulan yaya hâlâ CharacterBody3D olarak kalıp tek bir "Death" pozuna geçiyor; yani fizik değil poz. Araştırma fiziksel komedinin üç parçadan kurulduğunu gösteriyor: (1) niyet ile sonuç arasında fizikten doğan bir boşluk — Human Fall Flat'in IK'sı, Gang Beasts'in küre/kapsül gövdesi, Fall Guys'ın kasıtlı imprecise kavrayışı; (2) o boşluğun ÇERÇEVELENMESİ — Wipeout formatının tüm mizahı yavaş çekim tekrar + spikerdir; (3) bedelin HAFİF tutulması — McGraw'ın beş çalışması hafif kazaların YAKINken, ağır felaketlerin UZAKken komik olduğunu ölçüyor, ve oyuncunun kendi başına gelen olay tanım gereği en yakın olandır, dolayısıyla ceza ağırlaştıkça mizah zorunlu olarak ölür. Bizim üç "komik" oyunumuzda da hata bu üç yerde birden: boşluk yok (her şey deterministik), çerçeve yok (kamera/ses/zaman hiç değişmiyor), bedel ağır (saat akmaya devam ediyor, seriler sıfırlanıyor). Buna ek olarak önceki turun "mizah paylaşılınca komikleşir" bulgusunun kodda sıfır karşılığı var: sekiz oyunun hiçbirinde ekran görüntüsü, tekrar ya da paylaşım özelliği yok. Son olarak bir etik ve mağaza sınırı: bibo-bash'te oyuncu gerçekçi çizilmiş masum yayalara vuruyor — schadenfreude savunmasız kurbanda çalışmaz, bu hem komik değil hem risk.

### Bulgular (14) — etkiye göre sıralı

#### B1. bibo-tumble'da düşüş ekranda hiç yok — oyunun adını taşıyan 0,71 saniye kesiliyor

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-tumble`

**İlke.** Beklenti ihlali ancak GÖRÜLDÜĞÜ sürece komik olur. Komedi bir ritimdir: kurulum → duraklama → sonuç. Duraklama yoksa sonuç algılanmaz, olay 'oldu bitti' olarak geçer. Sahne komedisinde ölçülen duraklama 500–800 ms; kahkaha zirvesi kurulum bittikten ~650 ms sonra; 250 ms'lik sapma şakayı bozuyor.

**Dışarıdan kanıt.** Wipeout (ABD, 2008–2014) formatının komedisi düşüşün kendisinde değil, düşüşün YAVAŞ ÇEKİM TEKRARI ve spiker yorumundadır — Japon parkur programları Amerika'ya tam olarak 'abartılı yavaş çekim tekrarlar ve espri dolu anlatım' eklenerek uyarlandı. Turbo Dismount'ta puan çarpışma hasarından gelir ama eğlence yavaş çekim tekrardan gelir; tekrar özelliği oyunun satış argümanıdır. Komedi ses yerleşimi verisi de aynı ritmi doğruluyor: efektin 'nörolojik tatlı noktası' beat'ten 0,2–0,5 s sonrasıdır.

**Bizdeki sayı.** Düşüş süresi: g=24,0 m/s² (games/bibo-tumble/project.godot:30), ölüm eşiği y=-6,0 → sıfır yükseklikten serbest düşüş t=sqrt(2·6/24)=0,71 s. Bu 0,71 saniyenin ekranda kalma süresi: 0 ms. Gereken komedi duraklaması: 650 ms (500–800 ms aralığı).

**Bizdeki durum.** games/bibo-tumble/scripts/entities/player_tumble.gd:224 → `if global_position.y < -6.0 and not _done: _dead = true; failed.emit()`. games/bibo-tumble/scripts/main.gd:1475 `_on_fail()` ise AYNI KAREDE `player.respawn(...)` çağırıyor. Arada tek bir bekleme yok. Üstelik HumanRig'de 'down' → 'Death' animasyon klibi TANIMLI (human_rig.gd:64) ama düşüş yolunda hiç çağrılmıyor — yani varlık zaten depoda, kullanılmıyor.

**Yapılacak.** player_tumble.gd'de düşüşü 'ölüm' değil 'DÜŞÜŞ GÖSTERİSİ' durumuna çevir: y<-2,5'te `_rig.set_state("down")` + `Engine.time_scale=0.35`, gerçek-zaman (`ignore_time_scale=true`) 650 ms timer, sonra respawn. main.gd:1497-1500'deki anlık respawn bu timer'ın arkasına alınacak. `player.running` timer bitene kadar false kalsın.

#### B2. Kurtarış penceresi 251 ms — insan tepki süresinin altında, yani karar değil kumar

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-tumble`

**İlke.** Basit görsel uyarana tepki süresi yaklaşık 250 ms'dir. Bir 'kurtarış' penceresi bu değere eşit ya da altındaysa oyuncu ona TEPKİ veremez; yalnızca önceden tahmin ederek basabilir. Tahminle basılan tuş komik sürpriz üretmez, ezber üretir. Komedi zamanlamasında da 250 ms'lik fark bir şakayı bozup yapabiliyor — aynı büyüklük burada tüm pencereyi oluşturuyor.

**Dışarıdan kanıt.** Fall Guys'ta kavrama mekaniğinin 'kasıtlı olarak imprecise' olması komedi üretir, çünkü SONUÇ öngörülemez — ama GİRDİ penceresi geniştir. Belirsizlik sonuçta olmalı, girdi penceresinde değil. Human Fall Flat'te de girdi basittir (tut/bırak), belirsizlik IK'dan gelir.

**Bizdeki sayı.** Pencere hesabı: kurtarış y∈(-6,0; -2,5) aralığında geçerli. g=24 m/s² ile hız -2,5'te 10,95 m/s, -6,0'da 16,97 m/s → süre (16,97−10,95)/24 = 0,251 s = 60 Hz'de 15 kare. Kıyas: zıplama tamponu 0,14 s, coyote 0,10 s.

**Bizdeki durum.** games/bibo-tumble/scripts/entities/player_tumble.gd:216-222. Dosyanın kendi yorumu bunu 'tur içi karar' ve 'cesaret ekonomisi' diye tanımlıyor; ölçü bunun karar değil refleks kumarı olduğunu gösteriyor. Aynı tuş (bt_flip) hem takla hem kurtarış için kullanılıyor, bu kısım doğru — sorun pencerede.

**Yapılacak.** İki seçenekten biri: (a) ölüm eşiğini -6,0 → -9,5'e indir; pencere 0,251 s → 0,42 s olur. (b) Düşüş başlarken (y<-2,5) `Engine.time_scale=0.5` uygula; öznel pencere 0,50 s olur. (b) tercih edilmeli, çünkü hem pencereyi açıyor hem 1. maddedeki komedi duraklamasını bedava veriyor.

#### B3. Kamera komik anı hiç çerçevelemiyor — bibo-tumble'da ekran sarsıntısı bile yok

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-tumble`

**İlke.** Komik an, kamera 'işte bu' diye göstermezse sıradan bir olaya dönüşür. Çerçeveleme mizahın yarısıdır: yakınlaşma, yavaşlama ve tekrar, olayı 'başıma gelen bir şey'den 'izlediğim bir gösteri'ye çevirir — ve bu dönüşüm ihlali zararsız kılan mesafeyi üretir.

**Dışarıdan kanıt.** Wipeout formatının tüm mizahı kamera işinde: dramatik yavaş çekim tekrarlar ve 'aşağılayıcı ayrıntı' katan yakın planlar. Turbo Dismount yavaş çekim tekrarı ana özellik olarak sunuyor ('en can yakıcı anlarını yeniden yaşa').

**Bizdeki sayı.** bibo-tumble kamerası: fov 62,0 SABİT, mesafe z=8,0 SABİT, takip `lerp(delta*6.0)`, bakış hedefi (x+2,8; y+1,1). `time_scale`, `shake`, `trauma` kelimeleri games/bibo-tumble/scripts/ altında sıfır kez geçiyor (yalnız kırılan platformun 'shake' durum adı var). Kıyas: bibo-bash'te trauma² sarsıntı + fov_kick 2,0–11,0° var (camera_rig.gd), bibo-dash'te `_cam_trauma` var, night-hunt'ta `_shake()` var — yani düşme oyunu, sarsıntısı olmayan TEK oyun.

**Bizdeki durum.** games/bibo-tumble/scripts/main.gd:1425-1427. Düşüş sırasında kamera oyuncuyu aynı hız, aynı açı, aynı mesafeyle takip ediyor; hiçbir şey değişmiyor. Oyuncu ekranın altından çıkarken kamera da onunla iniyor ve olay görsel olarak 'yürüyüşe devam' gibi okunuyor.

**Yapılacak.** Düşüş tetiklendiğinde 0,65 s'lik 'düşüş kamerası' devreye girsin: fov 62→46 (yakınlaş), z 8,0→5,5, takip lerp 6,0→14,0 (sert kilit), hedefe −0,35 birim aşağı ofset, +0,4° rastgele dönüş sarsıntısı. Bitişte 0,25 s'de eski değerlere dön.

#### B4. Ses komedinin yarısı — düşüşte tek katman, sabit perde, üstelik yanlış anda

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-tumble (sonra bibo-bash ve bibo-dash)`

**İlke.** Çizgi film komedisinde ses görüntüyle aynı anda değil KADEMELİ gelir: darbe anında vurgu, hemen sonrasında bir 'pop', biraz sonra bir yorum. Bu kademe, olayın komik olarak okunmasını sağlayan ritmi kurar. Genlik ve perdedeki hızlı rastgele sapmalar komik etkiyi doğrudan artırır.

**Dışarıdan kanıt.** Komedi ses yerleşimi verisi: darbe sonrası 'pop' 3–5 kare (125–200 ms); efektin nörolojik tatlı noktası beat'ten 0,2–0,5 s sonra; üzgün trombon mishap'ten 0,4 s sonra; karakterin 'farkına varma' sesi +20..+40 kare (0,83–1,67 s); garip sessizlik +60 kare (2,5 s). Öncü/hazırlık sesleri −10..−30 kare. 'Beat'i takip eden' yerleşim diğerlerinden tutarlı biçimde daha iyi sonuç veriyor.

**Bizdeki sayı.** Önerilen düşüş ses zinciri: 0 ms wobble/boing → +150 ms splat → +400 ms üzgün trombon → +1200 ms spiker repliği. Her katmana ±%8 perde rastgeleliği. Bizdeki: 1 vox katmanı + 1 tek ses, perde sabit 1,0.

**Bizdeki durum.** games/bibo-tumble/scripts/main.gd:1492-1494 → `_play(1, 1.0)` (perde birebir sabit) ve `_vox_play("sad")`. Daha kötüsü: `_announce(FAIL_LINES[fails % 5], 1.6)` DÜŞÜŞLE AYNI KAREDE çıkıyor — yani spiker daha düşüş bitmeden konuşuyor, kurulum ile sonuç üst üste biniyor ve ikisi de okunmuyor.

**Yapılacak.** `_on_fail()`'i zamanlanmış zincire çevir (hepsi `ignore_time_scale=true` timer ile): t=0 wobble + hit-stop, t=150 ms splat, t=400 ms trombon, t=1200 ms `_announce(FAIL_LINES...)`. Tüm `_play()` çağrılarına `pitch = randf_range(0.92, 1.08)` ekle; `sfx_land()` ve `sfx_jump()` da dahil.

#### B5. Ceza ağırlığı mizahı öldürüyor: 'kaza' olması gerekeni 'felaket' yapıyoruz

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-tumble`

**İlke.** McGraw & Warren'ın beş çalışmalık ölçümü: HAFİF ihlaller (kaza) psikolojik olarak YAKINken daha komik; AĞIR ihlaller (felaket) UZAKken daha komik. Oyuncunun kendi başına gelen olay tanım gereği en yakın olandır — bu yüzden komik kalmasının tek yolu HAFİF kalmasıdır. Ceza büyüdükçe olay kazadan felakete kayar ve mizah yerini öfkeye bırakır.

**Dışarıdan kanıt.** McGraw ve ark. Çalışma 2: arabanın çarpması '5 yıl önce' denince komik bulunuyor, ayak parmağını çarpması 'dün' denince komik bulunuyor — yani ağırlık ile yakınlık ters orantılı çalışıyor. Getting Over It saatlerce ilerlemeyi tek hatayla siliyor: sonuç İZLEYİCİ için komik (klipler viral), OYNAYAN için öfke — oyun bunu bilerek yapıyor. Fall Guys'ta ise elenmek komik, çünkü bedel bir sonraki maça kadar.

**Bizdeki sayı.** bibo-tumble'da tek düşüşün bedeli: temiz iniş serisi 0'a, takla sayacı 0'a, saat DURMUYOR (madalya eşikleri altın 14,0 s / gümüş 19,0 s), şov puanı düşüş başına −5 (taban altın 98 / gümüş 85 / bronz 70, alt sınır 35). Yani 4 düşüş altın koşuyu matematiksel olarak imkânsız kılıyor. Ayrıca checkpoint alınmamışsa başa dönüş (x=1,0).

**Bizdeki durum.** games/bibo-tumble/scripts/main.gd:1475-1501 `_on_fail()`. Kod adilliği düşünmüş (movers/wheels/crumbles fazları sıfırlanıyor, öğrenilebilirlik korunuyor) ama bedeli hiç hafifletmemiş. Düşüş yalnız kayıp üretiyor, hiçbir şey kazandırmıyor.

**Yapılacak.** Düşüşü ÖDÜLLENDİR (Turbo Dismount modeli — puan hasardan gelir): her düşüş 'ŞOV PUANI' versin, yükseklik ve dönüş sayısıyla ölçeklensin. Süreyi düşüş anında 0,8 s durdur (`time_run += delta` düşüş beat'i boyunca çalışmasın). Şov raporuna 'EN İYİ DÜŞÜŞ' satırı ekle. Böylece düşüş sayısı ceza olmaktan çıkıp içerik olur.

#### B6. Niyet ile sonuç arasında boşluk yok — bu yüzden sürpriz de yok

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-tumble ve bibo-bash`

**İlke.** Fiziksel komedinin motoru 'executional complexity': oyuncunun yapmak İSTEDİĞİ ile sistemin ÜRETTİĞİ arasındaki fark. Boşluk sıfırsa hata 'komik kaza' değil 'yanlış zamanda bastın' olur — ve bu mizah değil suçlamadır. Ama boşluk kontrolsüz büyürse de komik değil BOZUK hissettirir; ayarlanabilir olmalı.

**Dışarıdan kanıt.** Human: Fall Flat'te her eylem IK'dan geçtiği için aynı hamle iki kez aynı sonucu vermiyor; gevşek kontrol o kadar üretken ki aynı bulmacaya birden çok çözüm doğuruyor. Fall Guys'ta kavramanın imprecise olması tasarım kararı. QWOP ve Baby Steps aynı boşluğu uzuv düzeyi kontrolle üretiyor. Polaris'in 2025 mekanik komedi çerçevesi ayrıca uyarıyor: aşırı öngörülemezlik komik değil hatalı hissettirir.

**Bizdeki sayı.** bibo-tumble'da girdi sayısı 2 (bt_jump, bt_flip). Hız çarpanı hedefe `lerp(delta*9.0)` ile gidiyor; koşu 6,0 m/s, zıplama 9,5 m/s sabit; zemin çarpanları sabit (buz 1,25×, konveyör ±2,5 m/s, çark stun 0,25×, trambolin 1,4×). Fiziksel rastgelelik: 0. Serbest RigidBody3D nesne sayısı sahnede: 0.

**Bizdeki durum.** games/bibo-tumble/scripts/entities/player_tumble.gd:100-185. Aynı girdi dizisi her seferinde birebir aynı kareyi üretiyor; kod yorumları da adaleti (`fair retries`) açıkça amaç olarak yazıyor. bibo-bash'te de NPC'ler CharacterBody3D, prop kırılması scriptli.

**Yapılacak.** Adaleti KORU (tampon, coyote, faz sıfırlama kalsın) ama sonucu fizikle karıştır: her kursa 8–12 serbest RigidBody3D prop yerleştir (varil, sandalye, tabela, plaj topu). Koşucu bunlara çarpsın, proplar birbirini devirsin. Belirsizlik GİRDİDE değil DÜNYADA olsun — bu, 'bozuk' hissi vermeden boşluk üretir ve her tur farklı bir kare doğurur.

#### B7. Paylaşılabilir çıktı sıfır — 'paylaşılınca komikleşir' bulgusunun kodda karşılığı yok

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-tumble (sonra bibo-bash)`

**İlke.** Önceki tur bunu tespit etti: mizah tek başına değil, tekrar karşılaşınca ve BAŞKALARI da tepki verince komikleşiyor. Bu tespit ancak oyun paylaşılabilir bir NESNE üretirse işe yarar — yoksa bulgu doğru ama uygulanamaz kalır.

**Dışarıdan kanıt.** Getting Over It, Suika Game ve Stumble Guys'ın büyümesi tümüyle klip üzerinden gerçekleşti; Suika Game Eylül 2023'te Twitch'te aylık 2,84 milyon saat izlenmeye ulaştı ve iki yıl önce çıkmış bir oyun olarak viral oldu. Topluluk üretimi klipler reklamdan daha güvenilir bulunuyor ve organik erişimi ücretli kampanyaların ötesine taşıyor.

**Bizdeki sayı.** Depo taraması: `OS.shell_open`, `DisplayServer.clipboard_set`, `get_viewport().get_texture()`, `save_png`, `ScreenCapture` — sekiz oyunun HİÇBİRİNDE 0 eşleşme. Hedef klip uzunluğu: 15 saniyenin altındaki tek-an klipleri en yüksek tamamlanma ve döngü oranını veriyor; 15–30 s aralığı viral büyüme için en güvenilir. Bizim hedefimiz 6–10 s olmalı (tek düşüş).

**Bizdeki durum.** Sahibi organik büyüme planlıyor (Instagram/TikTok) ama oyun kendiliğinden paylaşılacak hiçbir şey üretmiyor; oyuncunun telefonun ekran kaydını açması gerekiyor. Oysa altyapı kısmen hazır: bibo-tumble'da rekor koşunun yolu zaten `_ghost_samples` dizisine örnekleniyor ve SaveBus'a yazılıyor (main.gd:1516-1521).

**Yapılacak.** İki aşama: (1) KÜÇÜK — tur sonu kartında 'KAREYİ KAYDET' düğmesi: `get_viewport().get_texture().get_image().save_png()` + `OS.shell_open()`. (2) ORTA — 'SON DÜŞÜŞ' halka tamponu: son 6 saniyenin oyuncu pozisyonu ve rig durumu 30 Hz'de kaydedilsin (ghost altyapısının aynısı), tur sonunda 0,5× hızda tekrar oynatılsın.

#### B8. Kurban seçimi yanlış: masum yayaya vurmak komik değil — hem mizahı hem mağazayı riske atıyor

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-bash`

**İlke.** Schadenfreude adalet dengesini izler: savunmasız birinin başına gelen şey komik bulunmaz. İyi huylu ihlalde 'benign' kısmı ya kurbanın hak etmişliğinden ya da gerçekten zarar görmemesinden gelir. Kurban masum VE gerçekçi çizilmişse ihlal iyi huylu olmaktan çıkar ve olay komedi değil zorbalık olarak okunur.

**Dışarıdan kanıt.** Beyin görüntüleme çalışması (Science, 2009): kıskanılan bir kişinin talihsizliğinde ventral striatum — yiyecek ve paraya tepki veren aynı ödül merkezi — aktifleşiyor, ve tepki kıskançlık düzeyiyle güçleniyor. Yani mizah kurbanın STATÜSÜNE bağlı. Aynı literatür sınırı da koyuyor: savunmasız bir kişi hedef olduğunda komik bulunmuyor. Cringe komedisi araştırması da 'gerçekten zarar görmedi' çerçevesinin şart olduğunu söylüyor. Fall Guys ve Gang Beasts bu sorunu kurbanı soyutlaştırarak (fasulye/blob siluet) çözüyor.

**Bizdeki sayı.** sayisal esik yok

**Bizdeki durum.** bibo-bash'te ana eylem sivil yayaya yumruk atmak ve karşılığında stil jetonu düşürtmek: npc_actor.gd:99 `StylePickup.drop(...)` + `register_bop(hype_value)`. Üstelik kalabalık bilinçli olarak `HumanRig` ile GERÇEKÇİ insan olarak çiziliyor (kod yorumu bunu görsel tutarlılık için savunuyor, npc_actor.gd:60-88) — soyut blob değil. Gerçekçi insan + masum kurban + ödül birleşimi 'benign' çerçeveyi tamamen bozuyor. Depo hafızasındaki hukuki risk notu da bu yönde uyarıyor.

**Yapılacak.** İki seçenek: (a) Kurbanı 'ihlal edilebilir' yap — paparazzi, korna çalan sürücü, sıra kesen, çöp atan, kaldırıma park eden; her arketipin GÖRÜNÜR bir kabahati olsun ve vurulunca komik tepki versin. Mevcut `behavior` alanı (idle_flee, patrol_chase, ranged_throw...) bu ayrımı taşıyacak yapıda. (b) Silueti soyutlaştır (Fall Guys/Gang Beasts yolu). (a) hem ucuz hem mizahı güçlendiriyor — önce o yapılmalı.

#### B9. night-hunt: depodaki tek gerçek fizik komedisi motoru, yanlış tonda ve yanlış oyunda duruyor

`etki: YÜKSEK` · `iş: orta` · `oyun: night-hunt`

**İlke.** Aynı fizik, tona göre komik ya da rahatsız edici olur. İyi huylu ihlalde 'benign' kısmını sağlayan yollardan biri gerçek-dışılık algısıdır; gerçekçi ve karanlık ton bu algıyı kaldırır, ihlal komik olmaktan çıkıp ağırlaşır. Ciddiyet ile gevşek prosedürel animasyon doğrudan çatışır.

**Dışarıdan kanıt.** Gang Beasts ve Totally Reliable Delivery Service aynı ragdoll teknolojisini kullanıyor ama tonları soyut ve tatlı, sonuç komedi. Goat Simulator ise ters yöne gitti: hataları bilerek bıraktı ('kırılıp çökmüyorsa tamir etme') — ama bunu SÖZ VEREREK yaptı, oyunun vaadi buydu. Ton ile mekanik aynı yöne bakmak zorunda.

**Bizdeki sayı.** night-hunt ragdoll ölçüleri: 6 gövde, 5 eklem, PD kp=46,0 / kd=7,5, STAND_KP=120,0, STAND_HEIGHT=50 px, kol uzanma açısı 1,15 rad (66°). Uzuv hasar çarpanları: kafa 3,0× / gövde 1,0× / kol 0,6× / bacak 0,7×. Ölçülen ölü dikeylik yaşayanın %74'ü (17 px). Ekran karesinde gökyüzü çerçevenin yaklaşık %45'ini kaplıyor, karakter minik.

**Bizdeki durum.** games/night-hunt/scripts/entities/ragdoll.gd — sendeleme için AYRI ANİMASYON YAZILMAMIŞ; can düştükçe tork katsayısı düşüyor ve fizik gerisini yapıyor. Bu tam olarak 'mekanik komedi' mimarisidir ve depoda başka örneği yok. Ama oyun bir vampir/kurtadam avı: docs/qa/baselines/night-hunt__main.png'de silahlı avcı, uzuv hasarı dili, boş gökyüzü. Yani doğru motor, yanlış çerçeve.

**Yapılacak.** İki yol var, ilki her hâlükârda yapılmalı: (a) Bu motoru 3B'ye taşıyıp bibo-tumble ve bibo-bash'e ver — asıl kazanç bu. (b) İsteğe bağlı: night-hunt'ın tonunu 'komik korku'ya kaydır — vampirler tökezlesin, şapkaları düşsün, uzuv kaybında çizgi film sesi çıksın, gökyüzü payını azaltıp figürü büyüt.

#### B10. Düşüş bir sayaçtan ibaret — hiçbir 3B oyunda ragdoll yok

`etki: YÜKSEK` · `iş: büyük` · `oyun: bibo-tumble ve bibo-bash (kaynak kod: night-hunt)`

**İlke.** Mekanik komedi 'oyuncunun şakayı OYNAMASI'dır; şaka okunmaz veya izlenmez, uygulanır. Bunu üreten şey yüksek çözünürlüklü fizik ve prosedürel animasyondur; ayarlanabilir düğmeler uzuv gevşekliği, kütle/kuvvet ölçeği, çarpışma zenginliği ve çevresel öngörülemezliktir.

**Dışarıdan kanıt.** Human: Fall Flat (Ocak 2025 itibarıyla 55 milyondan fazla satış, 50M+ oyuncu) her oyuncu eylemini ters kinematikle sürüyor; 'her etkileşim karakterin nasıl hareket ettiğini değiştiriyor'. Gang Beasts karakterleri hız için YALNIZ küre ve kapsül çarpıştırıcıdan kurulu ve bu teknik kısıt görsel imzasına dönüştü. Totally Reliable Delivery Service saf ragdoll ile 14 milyon indirme. Mobildeki ölçek göstergesi: Stumble Guys 600 milyon indirme, 38 milyon aylık oyuncu.

**Bizdeki sayı.** Sektör pratiği: karakter başına 12–20 fizik gövdesi; animasyon→ragdoll geçiş harmanı 0,1–0,3 s; ragdoll→ayağa kalkış 0,2–0,5 s; aynı anda 8–12 ragdoll bütçesi; 20–40 m ötesinde simülasyon kapatılır. Bizde bibo-tumble oyuncusunun fizik gövde sayısı: 1 (tek CharacterBody3D kapsülü).

**Bizdeki durum.** night-hunt'ta GERÇEK aktif ragdoll VAR ve iyi yazılmış: 6 gövde + 5 eklem, PD kontrolü kp=46,0 / kd=7,5, gövde yaşarken kinematik, can düştükçe tork katsayısı düşüyor (sendeleme için ayrı animasyon yazılmamış), ölümde `freeze=false` ile her şey ragdoll (games/night-hunt/scripts/entities/ragdoll.gd:351-365). Bu, depodaki TEK gerçek fiziksel komedi motoru — ama 2B ve yanlış oyunda. bibo-tumble tek kapsül + poz değişimi; bibo-bash'te vurulan NPC `_state=KNOCKED` + `_rig.set_state("down")` (npc_actor.gd:157, 176-178), yani yine POZ.

**Yapılacak.** night-hunt/scripts/entities/ragdoll.gd'deki 'kinematik gövde + PD sürülen fizik uzuvlar' mimarisini 3B'ye taşı (Godot'ta PhysicalBone3D + Generic6DOFJoint3D). Önce bibo-tumble oyuncusuna, yalnız düşüş anında: 0,15 s harmanla ragdoll'a geç, respawn'da 0,30 s ile animasyona dön. Uzuv sayısı 12–20 aralığında kalsın; mobil için 12.

#### B11. bibo-bash'te yıkım var, komedi yok: 12,6 m/s ile savrulan yaya hâlâ tek bir poz

`etki: YÜKSEK` · `iş: büyük` · `oyun: bibo-bash`

**İlke.** Ayrım kuvvete göre yapılır, hepsine tek çözüm uygulanmaz: AĞIR geri tepme (patlama, ağır darbe, ciddi düşüş) kuvveti tüm bedene dağıttığı için ragdoll inandırıcı ve komik olur; HAFİF tepkiler (irkilme, sendeleme) ise yazılmış animasyonla daha iyi görünür, çünkü küçük kuvvetlerde fizik kaotik ve okunmaz kalır.

**Dışarıdan kanıt.** Ragdoll uygulama kılavuzu bu ayrımı açıkça koyuyor: ragdoll → ölüm, ağır geri tepme, ciddi düşüş, öngörülemez çarpışma; yazılmış animasyon → oyuncu kontrolü, hafif dövüş tepkileri, senkron eylemler. Gang Beasts ve Totally Reliable Delivery Service'in komedisi tam olarak ağır tepkinin fizikten gelmesinden doğuyor.

**Bizdeki sayı.** bibo-bash: `punch_power=9,0`, `punch_range=3,0`, `knockback` çarpanı 0,4–1,0. `take_hit` yatay olarak `dir * power * 1,4 * knockback` (tam güçte 12,6 m/s) ve dikey `4,5 * knockback` uyguluyor, `_knock_time=0,6 s`. Bu, literatürdeki ragdoll eşiğinin çok üstünde bir kuvvet — ama görsel karşılığı tek bir 'Death' pozu. Sahnede kod yorumuna göre 329 yaya var; ragdoll bütçesi ise 8–12.

**Bizdeki durum.** games/bibo-bash/scripts/entities/npc_actor.gd:88-101 (take_hit) ve 176-178 (`if _state == State.KNOCKED: _rig.set_state("down")`). NPC CharacterBody3D olarak kalıyor, 0,6 s boyunca kayarak yavaşlıyor, sonra ayağa kalkıyor. Yani depodaki en 'yıkım' oyununda tek bir fizik gövdesi bile savrulmuyor.

**Yapılacak.** Yalnız oyuncuya yakın 8–12 NPC için ragdoll aç (bütçe zaten literatürde 8–12, LOD sınırı 20–40 m — kod zaten 45 m'de LOD yapıyor). `take_hit` içinde: impuls > 6 ise CharacterBody3D'yi gizle, aynı pozda PhysicalBone3D ragdoll doğur, 0,15 s harmanla; 2,0 s sonra 0,30 s'de ayağa kalk. Uzaktakiler mevcut poz çözümünde kalsın.

#### B12. Hit-stop üç oyunda hiç yok, dördüncüsünde eşik vuruşların yarısını eliyor

`etki: orta` · `iş: küçük` · `oyun: bibo-bash ve bibo-tumble`

**İlke.** Hit-stop, darbenin ağırlığını bedene aktaran en ucuz araçtır ve komedide de aynı işi görür: donan kare, sonucu okumak için gereken duraklamayı verir. Önemli olan eşiğin doğru yerde olmasıdır — çok yüksekse oyuncu çoğu vuruşta hiçbir şey hissetmez.

**Dışarıdan kanıt.** bibo-bash'in kendi ImpactFeedback'i doğru kurulmuş: tek bir impuls skaleri sarsıntı + FOV + ses + parçacık + titreşim + hit-stop'u birlikte sürüyor, yani tüm his tek sayıdan ayarlanıyor. Sorun mimaride değil eşikte. Önceki turun ölçütü de zaten 60–80 ms idi.

**Bizdeki sayı.** bibo-bash: HITSTOP_THRESHOLD=7,0 ve IMPULSE_MAX=12,0 → impulsun %58'inin ALTINDAKİ her vuruşta hit-stop yok. Süre 0,04–0,11 s (40–110 ms) — alt ucu ölçütün altında, üst ucu üstünde. Kill/slam'de 0,35× yavaş çekim 0,25 s, 0,12 s gecikmeyle. bibo-tumble / bibo-dash / night-hunt: `Engine.time_scale` sıfır kez kullanılıyor.

**Bizdeki durum.** games/bibo-bash/scripts/systems/impact_feedback.gd:11-12 ve 44-51. Yumruk gücü punch_power=9,0; kırılabilir proplar ve hafif NPC'ler eşiği geçemiyor, yani oyuncunun yaptığı vuruşların çoğu 'ağırlıksız' geliyor. bibo-tumble'da çark çarpması (`wheel_bonk`) yalnız `_anim.darbe(1.3)` ve `one_shot("bonk")` yapıyor — zaman hiç durmuyor.

**Yapılacak.** bibo-bash'te eşiği 7,0 → 4,5'e indir ve süreyi 0,055–0,085 s aralığına sıkıştır (60–80 ms ölçütü). ImpactFeedback sınıfını bibo-tumble'a kopyala: düşüş = impuls 10, çark çarpması = impuls 5, trambolin = impuls 3.

#### B13. 'ON AIR' çerçevesi kurulu ama seyirci düşüşe tepki vermiyor — ihlali zararsız kılan şey kullanılmıyor

`etki: orta` · `iş: küçük` · `oyun: bibo-tumble`

**İlke.** İyi huylu ihlal kuramına göre bir ihlali komik yapan üç yoldan biri ALTERNATİF NORM'dur: 'bu bir yarışma programı, düşmek işin parçası'. Bu çerçeve kurulunca aynı olay acı verici olmaktan çıkıp gösteriye dönüşür. Utanç komedisi de güvenli hissettirir çünkü çerçeve 'gerçek zarar yok' der.

**Dışarıdan kanıt.** Wipeout'ta kahkaha yarışmacıların üzerine ama iyi niyetli — çünkü yarışmacılar düşeceklerini bilerek geliyor; norm ihlali değil, normun kendisi. Cringe komedisi araştırması aynı sınırı çiziyor: 'gerçekten zarar görmedi' çerçevesi kalkarsa amuzement yerini rahatsızlığa bırakıyor.

**Bizdeki sayı.** sayisal esik yok

**Bizdeki durum.** Çerçeve GÖRSEL olarak zaten kurulmuş — docs/qa/baselines/bibo-tumble__main.png karesinde 'ON AIR' tabelası, sağda 5–6 seyirci figürü, balon, flamalar ve HUD'da 'ÇATI KLASİĞİ / CESARET' var. Ama seyirci figürleri tamamen statik: düşüşte, temiz inişte, taklada hiçbir tepki üretmiyorlar. FAIL_LINES'taki 5 replik `fails % 5` ile SIRAYLA dönüyor (main.gd:248-251, 1494), bağlama göre değil — çarka çarpınca da boşluğa düşünce de aynı sıradaki replik geliyor.

**Yapılacak.** Seyirciye üç tepki durumu ver (HumanRig'de `wave`, `cheer`, `cheer_dance` klipleri zaten var): 'ooh' düşüşte, alkış temiz iniş serisinde, gülme çark çarpmasında. FAIL_LINES'ı bağlama ayır: çark, boşluk, kırılan zemin, kurtarış kaçırma için ayrı diziler; ayrıca aynı repliğin arka arkaya gelmemesi için son kullanılan indeksi tut.

#### B14. Öngörülemezlik ile bozukluk arasındaki çizgi: bibo-market karede 'komik' değil 'kusurlu' okunuyor

`etki: orta` · `iş: orta` · `oyun: bibo-market (karşı örnek)`

**İlke.** Fizik komedisinin şartı öngörülemezlik değil, TUTARLI öngörülemezliktir. Oyuncu ne olduğunu anlayamıyorsa gülemez; açıklanamayan davranış komik değil bozuk hissettirir. Ayrıca komedi mekaniği yalnız tonu ona uyan oyuna konur — komedi olmayan bir oyunda aynı kusur sadece kalitesizlik olarak okunur.

**Dışarıdan kanıt.** Polaris'in mekanik komedi çerçevesi bunu açık uyarı olarak koyuyor: aşırı öngörülemezlik komedi değil hata hissi üretir; fizik sistemleri tutarlı ayar ister ve gerçek hatalar komediyi baltalar. Coffee Stain'in Goat Simulator'da tersini yapabilmesinin nedeni oyunun VAADİNİN bu olmasıydı ('başka her oyundan daha çok hata!') — bizim vaadimiz bu değil.

**Bizdeki sayı.** sayisal esik yok

**Bizdeki durum.** docs/qa/baselines/bibo-market__main.png: en soldaki figür (dükkâncı) kare kenarında YARIM kalıyor; sipariş diskleri müşteri başlarıyla üst üste okunuyor; birleştirme ızgarası koyu zeytin-yeşil üzerine koyu yeşil, ürünler birbirinden ayırt edilmiyor. games/bibo-market/scripts/main.gd:2074-2090 aynı hatanın bir kez düzeltildiğini ve ölçek 0,8 → 1,50'ye çıkarılınca aralıkların güncellenmediğini kendi yorumunda yazıyor — yani kök sebep 'bir sayıyı büyütüp ona bağlı olanları güncellememek' ve hâlâ tam kapanmamış. bibo-market bir komedi oyunu değil; bu yüzden hiçbir kusuru 'komik' okunmuyor.

**Yapılacak.** Mizahı yalnız üç komedi oyununa (tumble, bash, night-hunt) hapset; bibo-market ve bibo-dash'te hedef netlik ve okunabilirlik olsun. bibo-market'te üç düzeltme: dükkâncının x'ini sabit değil kamera çerçevesinden türet, sipariş diskini kafanın ÜSTÜNE değil YANINA al, ızgara zeminini açık nötr tona çevir (ürün-zemin kontrastı için).

<details><summary>Kaynaklar (54)</summary>

- <https://www.dualshockers.com/human-fall-flat-review-falling-flat-on-arrival/>
- <https://goombastomp.com/human-fall-flat-review/>
- <https://hardcoregamer.com/reviews/review-human-fall-flat/218969/>
- <https://curvegames.com/our-games/human-fall-flat/>
- <https://www.gamedeveloper.com/design/video-multiplayer-brawling-with-i-gang-beasts-i->
- <https://grokipedia.com/page/Gang_Beasts>
- <https://gangbeasts.game/boneloaf>
- <https://en.wikipedia.org/wiki/Goat_Simulator>
- <http://plannedallalong.blogspot.com/2017/08/goat-simulator.html>
- <https://www.gamesasylum.com/2015/04/21/goat-simulator-xbox-one-review/>
- <https://en.wikipedia.org/wiki/Fall_Guys>
- <https://tvtropes.org/pmwiki/pmwiki.php/YMMV/FallGuysUltimateKnockout>
- <https://en.wikipedia.org/wiki/Totally_Reliable_Delivery_Service>
- <https://www.pcgamer.com/totally-reliable-delivery-service-is-a-ragdoll-physics-game-about-terrible-drivers/>
- <https://www.tinybuild.com/single-post/totally-reliable-delivery-service-now-available-on-steam>
- <https://en.wikipedia.org/wiki/Turbo_Dismount>
- <https://play.google.com/store/apps/details?id=com.vicenter.stickman.ragdoll.dismounting>
- <https://en.wikipedia.org/wiki/Suika_Game>
- <https://grokipedia.com/page/Suika_Game>
- <https://www.nintendolife.com/news/2023/10/random-switch-exclusive-watermelon-game-goes-viral-eshop-downloads-skyrocket>
- <https://epiloguegaming.com/where-things-grow-failure-and-frustration-as-game-mechanics-in-getting-over-it-with-bennett-foddy/>
- <https://splicedonline.com/is-getting-over-it-rage-game/>
- <https://www.blog.udonis.co/mobile-marketing/mobile-games/stumble-guys>
- <https://mobilegamer.biz/stumble-guys-leaps-over-80m-lifetime-revenue-270m-downloads/>
- <https://gamesbeat.com/scopely-scores-a-billion-downloads-and-10b-in-revenue-to-date/>
- <https://petermcgraw.org/a-brief-introduction-to-the-benign-violation-theory-of-humor/>
- <https://humorresearchlab.com/benign-violation-theory/>
- <https://journals.sagepub.com/doi/abs/10.1177/0956797612443831>
- <https://pubmed.ncbi.nlm.nih.gov/22941877/>
- <https://www.eurekalert.org/news-releases/871314>
- <https://leeds-faculty.colorado.edu/mcgrawp/pdf/mcgraw.warren.2014.pdf>
- <https://pmc.ncbi.nlm.nih.gov/articles/PMC6593112/>
- <https://www.scienceabc.com/humans/why-is-it-funny-to-watch-people-fall>
- <https://allaboutpsychology.substack.com/p/why-we-enjoy-others-missteps>
- <https://www.ebsco.com/research-starters/social-sciences-and-humanities/schadenfreude>
- <https://www.researchgate.net/publication/324160892_Painfully_Funny_Cringe_Comedy_Benign_Masochism_and_Not-So-Benign_Violations>
- <https://link.springer.com/chapter/10.1007/978-3-031-93002-7_5>
- <https://tvtropes.org/pmwiki/pmwiki.php/Series/Wipeout2008>
- <https://grokipedia.com/page/Wipeout_(2008_game_show)>
- <https://collider.com/wipeout-inspired-video-games/>
- <https://polarisgamedesign.com/2025/mechanical-comedy-in-games/>
- <https://www.gamedeveloper.com/design/subversive-humor-in-games>
- <https://inria.hal.science/hal-02128618/document>
- <https://link.springer.com/chapter/10.1007/978-3-031-97254-6_5>
- <https://mocaponline.com/blogs/mocap-news/ragdoll-physics-animation-guide>
- <https://medium.com/@jacasch/animation-of-active-ragdolls-in-games-32ca9d98afc9>
- <https://sfxengine.com/blog/sound-effects-timing-in-comedy-videos>
- <https://www.masterclass.com/articles/guide-to-comedic-timing>
- <https://shop.bottegadelsarto.com/opinion/comedy-timing-techniques-experts-swear-by-feel-counterintuitive-669666>
- <https://clypse.ai/blog/best-tiktok-gaming-clip-length-2026>
- <https://www.techtimes.com/articles/313453/20251218/viral-gameplay-2026-why-live-gaming-clips-dominate-youtube-shorts-tiktok-feeds.htm>
- <https://www.tokportal.com/verticals/tiktok-organic-strategy-mobile-games>
- <https://www.sciencedirect.com/science/article/pii/S294988212600006X>
- <https://www.researchgate.net/publication/357305078_Absurdism_and_Generation_Z_Humor_the_Effects_of_Absurdist_Content_on_Perceived_Humor_Levels_in_Generation_Z_Students>

</details>

---

## C. İLK OTURUM — İLK 90 SANİYE

*Yeni oyuncu ilk doksan saniyede ne yaşıyor?*

### Özet

Ilk oturum, sekiz oyunun en zayif halkasi: sektor verisi "60 saniyede cekirdek oynanisa gir, 90 saniyede 'bu eglenceli' anini yasat, ilk tur turunu EN FAZLA iki adimla sinirla" diyor; bizde altisi once menu kartiyla karsiliyor ve besinde hicbir ogretici yok. En agir bulgu teknik: night-hunt'ta dokunmatik kontrol HIC yok — hareket ui_left/ui_right/ui_up klavye eylemlerine bagli, yani telefonda oyuncu ates edebiliyor ama yurüyemiyor ve ziplayamiyor; bu oyunun ilk oturumu sifir. Ikinci agir bulgu matematiksel: Aurora 2048'de acilis tahtasi tamamen rastgele kuruldugu icin oyuncunun ILK KAYDIRMASI oyunun imza geri bildirimini — birlesmeyi — yalnizca %16.4 ihtimalle uretiyor; kalan %84'te ilk eylem "tas kaydi, yeni tas geldi"den ibaret kaliyor. bibo-market'te Gun 1'in ilk musterisi T0–T3 arasi rastgele bir urun istiyor, yani ilk satisin hemen yapilabilme ihtimali %25; ustelik HUD acilista "HAMLE 6" yaziyor cunku baslangic tahtasini kuran alti spawn_new() cagrisinin her biri hamle sayacini artiriyor — oyuncu ekrana dokunmadan once alti hamle yapmis gorunuyor. bibo-tumble'da girdi modeli (dokun=zipla, asagi kaydir=takla) hicbir yerde soylenmiyor; kare de bunu dogruluyor, ekranda tek bir affordans yok. Card Royale 48 oyun vaat ediyor ama oynamaya baslamak en az uc dokunus suruyor ve 48 oyunun yalnizca 2'sinde (Euchre, Pisti) kural anlatimi var. Okey'de is tersine dondu: ogretici var ve iyi tasarlanmis (delikli karartma + ATLA), ama menu yeni oyuncuyu OYNA'dan once yedi ayar satiriyla karsiliyor. Iyi haber su ki isin buyuk kismi kucuk: bulgularin dokuzu tek dosyada birkac satirlik degisiklik ve hicbiri gorsel varlik uretimi gerektirmiyor.

### Bulgular (16) — etkiye göre sıralı

#### C1. Aurora 2048: ilk kaydirma %84 ihtimalle birlesme URETMIYOR

`etki: YÜKSEK` · `iş: küçük` · `oyun: aurora-2048`

**İlke.** Bir oyunun 'aha' ani onun imza geri bildirimidir; 2048'de bu, iki tasin birlesip yeni bir sayi dogurmasidir. Ilk eylemin bu geri bildirimi vermemesi oyuncuya 'burada yapilacak bir sey yok' sinyali yollar. Surprize dayali eglence tam da burada dogar: beklenen sey (kayma) degil, beklenmeyen sey (birlesme + sayinin buyumesi) haz uretir.

**Dışarıdan kanıt.** Playio (2025): aha ani 90 saniyeyi gecerse oyuncularin onemli bir kismi ikinci oturuma donmuyor. Adrian Crook / GameAnalytics FTUE rehberleri: mekanigi anlatarak degil YAPTIRARAK ogret; oyuncunun her eylemi odullendirilmis hissettirmeli. Wayline (2025) tutorial UX: 'Sola kaydir' yazmak yerine oyuncuyu kaydirinca kazanacagi bir duruma sok.

**Bizdeki sayı.** Ilk kaydirmada birlesme olasiligi = %16.4. Hesap: iki baslangic tasi ayni degerde olma olasiligi 0.9x0.9 + 0.1x0.1 = 0.82 (board.gd:93, %10 ihtimalle 4). Ikinci tasin birincisiyle ayni satir veya sutunda olma olasiligi 6/15 = 0.40. Oyuncunun dogru eksende kaydirma olasiligi 2/4 = 0.50. Carpim: 0.82 x 0.40 x 0.50 = 0.164.

**Bizdeki durum.** games/aurora-2048/scripts/board.gd:30-42 `reset()` iki kez `spawn_random()` cagiriyor; spawn_random() (satir 87-95) BOS HUCRELER ARASINDAN TAMAMEN RASTGELE bir hucre secip degeri %90 '2', %10 '4' yapiyor. Ilk acilis tahtasi ile 500. tahta arasinda hicbir fark yok. Referans karesi (docs/qa/baselines/aurora-2048__main.png) bunu birebir gosteriyor: iki '2' tasi (2,0) ve (1,1) hucrelerinde — ne ayni satirda ne ayni sutunda, yani DORT kaydirmanin HICBIRI birlesme uretmiyor. Yani oyunun kendi referans karesi en kotu duruma denk gelmis.

**Yapılacak.** board.gd'ye `reset_first_run()` ekle ve main.gd:112'deki `seen_hint` kontrolunun yaninda, yalnizca ILK acilista cagir. Baslangic dizilimi uc tas, L bicimi ve hepsi '2': (1,1), (2,1) ve (1,2). Boylece SOL ve SAG kaydirma (1,1)+(2,1) ciftini, YUKARI ve ASAGI kaydirma (1,1)+(1,2) ciftini birlestirir — dort yonun DORDU de birlesme uretir, olasilik %16.4'ten %100'e cikar. Uc tas 2048 dengesini bozmaz cunku oyun zaten her hamlede tas ekliyor; yalnizca ilk el bir tas onde baslar. Ek olarak 'PARMAGINI KAYDIR' ipucuna (main.gd:581) yatay bir ok animasyonu ekle: metin okumayan oyuncu bile yonu gorur.

#### C2. bibo-market: Gun 1'in ilk musterisi %75 ihtimalle hemen memnun edilemiyor

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Ilk oturumda oyuncunun ogrenmesi gereken tek sey 'benim eylemim bu dunyada bir sonuc uretiyor' cumlesidir. Merge oyunlarinda bu cumlenin kaniti ilk SATIS'tir — birlesme mekanigi degil, birlestirdigin seyin bir isine yaramasi. Ilk musteri erisilemez bir sey isterse oyuncu kendi becerisizligini degil oyunun anlamsizligini gorur.

**Dışarıdan kanıt.** Playio (2025): ilk oturumun icine anlamli bir odul ve gorunur bir ilerleme (bir seviye atlama, bir ilk hedef) koymak geri donmek icin sebep eker; erken basari + Gun 1 bildirimi tipik olarak D1'e 5–10 puan ekliyor. Segwise (2026): bulmaca turu D1 %31.85, Turkiye'de bulmaca D1 %23 — yani ilk oturumu kaciran her oyuncu bu havuzdan dusuyor.

**Bizdeki sayı.** Ilk musterinin tahtadaki bir urunle DOGRUDAN karsilanabilme olasiligi = %25 (tier randi_range(0,3), yalnizca tier 0 hazir). En kotu durumda istenen tier 3 = 8 adet tier-0 urun gerektiriyor; tahtada acilista 6 urun var, yani ilk siparis tek basina yetmiyor bile.

**Bizdeki durum.** games/bibo-market/scripts/main.gd:2070 `items.append({ "chain": randi() % 3, "tier": randi_range(0, mini(2 + day, 5)) })`. Gun 1'de `mini(2+1, 5)` = 3, yani tier 0/1/2/3 esit olasilikla. Acilis tahtasi (main.gd:264-265) `for i in 6: spawn_new()` ile ALTI adet tier-0 urun kuruyor ve kod yorumu 'ilk birlesme 5 saniye uzakta' diyor — birlesme evet, ama SATIS degil. Uc musteri ayni anda doguyor (main.gd:259) ve ucunun de tier'i ayni rastgele araliktan cekiliyor; ucunun birden erisilemez olma olasiligi 0.75^3 = %42.

**Yapılacak.** main.gd:2061 `_spawn_customer` fonksiyonuna ilk-oturum kapisi ekle: `if day == 1 and slot == 0: tier = 0` ve zincir (chain) degerini TAHTADA HALIHAZIRDA EN COK BULUNAN zincirden sec (grid'i tarayip say — 6 urun, 3 zincir oldugu icin en az bir zincirde 2 urun garanti). Boylece ilk musteri, oyuncunun ilk birlestirmesi gereken cift ile tam olarak eslesir: birlestir → sat → para → ilk odul, hepsi ~10 saniyede. Ayrica ayni musterinin basinin ustune tek bir isaret koy (tahtadaki hedef urune bakan bir ok), metin kutusu DEGIL — 2025 arastirmasi katilimcilarin %80'inin etkilesimli ogretimi metne tercih ettigini gosteriyor.

#### C3. bibo-tumble: girdi modeli hicbir yerde soylenmiyor, ekranda tek affordans yok

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-tumble`

**İlke.** Uc saniye kurali: oyuncu mekanigi icgudusel olarak kavrayamiyorsa tasarim degil oyuncu kaybedilir. Kosu/parkur oyunlarinda oyuncu 'dokun' ile 'kaydir'i denemeden once genellikle olur; olum ogretici degil cezadir, cunku olumden 'ne yapmam gerekiyordu' bilgisi cikmaz.

**Dışarıdan kanıt.** Slavna (2025): oyuncu uygulamayi acip cekirdek mekanigi 3–5 saniyede anlamali. Wayline (2025) tutorial UX: metin yerine oyuncuyu duruma sok ve akisi bolmeyen kucuk bir ok goster. Medium/Bhalerao (2025): 'Sola kaydir' yazisi yerine engeli getir, kaydirinca kurtuldugunu gordur.

**Bizdeki sayı.** bibo-tumble'da ekranda gosterilen girdi ipucu sayisi: 0. Ogretici adim sayisi: 0. Ilk dususe kadar gecen tahmini sure: 2–4 s.

**Bizdeki durum.** games/bibo-tumble/scripts/main.gd:1708-1716 `_unhandled_input` iki girdi tanimliyor: `InputEventScreenDrag` ile relative.y > 14.0 → takla/kurtaris, `InputEventScreenTouch` → zipla. Bu iki kural kodda net ama OYUNDA hicbir yerde soylenmiyor: main.gd'de 'hint/ipucu/dokun/tutorial' gecen tek satir yok. Referans karesi (docs/qa/baselines/bibo-tumble__main.png) bunu birebir gosteriyor — ekranda 'CATI KLASIGI / SURE 0.0S / DUSUS 0 / REKOR –' HUD'u, sag ustte duraklat, ortada 'ON AIR' tabelasi var; oyuncuya ne yapacagini soyleyen TEK BIR isaret yok.

**Yapılacak.** main.gd'ye SaveBus tabanli iki tek seferlik baglamsal ipucu ekle (bibo-dash'te zaten calisan `_tut` deseninin aynisi, scripts/main.gd:408 ve 553): (1) ilk parkurda ilk bosluga 20 birim kala, ekranin altinda buyuk bir parmak ikonu + 'DOKUN → ZIPLA'; (2) ilk yuksek dususte 'ASAGI KAYDIR → TAKLA'. Ikisi de `SaveBus.set_value("tut_jump", true)` ile bir kez gosterilip bir daha cikmaz. Metin kutusu KULLANMA: dash'in yaptigi gibi HUD seridi olarak degil, ilgili nesnenin USTUNDE dunya-uzayinda goster — boylece oyuncunun gozu yoldan ayrilmaz.

#### C4. ACILIS TABLOSU — sekiz oyunun ilk 90 saniyesi olculdu

`etki: YÜKSEK` · `iş: orta` · `oyun: hepsi`

**İlke.** Ilk oturum bir 'ikna' penceresidir: oyuncu urunu denemeye degip degmedigine saniyeler icinde karar verir. Karar verdigi anda elinde yalnizca iki veri vardir — ne gordugu ve ilk dokunusunun ne getirdigi. Menu, ayar, afis ve yukleme bu iki veriyi geciktiren her sey ikna suresinden calar.

**Dışarıdan kanıt.** Playio (2025): oyuncuyu bir dakika icinde cekirdek oynanisa sokmak, 'aha' anini 90 saniyeyi gecirmemek, ilk tur turunu iki adimla sinirlamak. Jonathan Lai (Time to Fun): en iyi mobil oyunlarda TTF 60 saniyenin altinda; Call of Duty Mobile hesap kurulumu olmadan saniyeler icinde aksiyona sokuyor. Slavna (2025): studyolarin 'Uc Saniye Kurali' — oyuncu mekanigi ilk uc saniyede icgudusel kavramiyorsa tasarim yeniden yazilir; oyuncunun 'bu eglenceli mi' karari ~7 saniyede veriliyor.

**Bizdeki sayı.** Hedef: cekirdek oynanis <=60 s, aha ani <=90 s, zorunlu ogretici adimi <=2, mekanigin icgudusel anlasilmasi <=3 s. Olculen tablo:

OYUN | ACILISTA ILK GORUNEN | KAC DOKUNUS | ILK ANLAMLI GERI BILDIRIM | OGRETICI | ILK ODUL | SONUC
aurora-2048 | dogrudan tahta, menu YOK (main.gd:112 sadece ipucu) | 0 dokunus (kaydir) | tas kaymasi ~0.2 s, ama BIRLESME %16.4 | 1 satirlik yanip sonen 'PARMAGINI KAYDIR' | yok (skor disinda hicbir sey) | GECTI (giris) / KALDI (ilk birlesme)
bibo-dash | menu karti: OYNA + GUNLUK + KARAKTERLER + HEDIYE + AYARLAR + KUNYE = 6 dugme | 1 dokunus | skor sayaci ~0.1 s (zayif); ilk corek ~4.5–6.0 s | 3 baglamsal ipucu (serit / zipla / kay) — dogru yaklasim | HEDIYE +50 corek ama ISTEGE BAGLI, menude gomulu | SINIRDA GECTI
bibo-bash | menu karti: OYNA + KOSTUMLER + AYARLAR + KUNYE = 4 dugme | 1 dokunus | 3.0 s'lik gorev afisi (main.gd:91), ilk kasa kirma ~3–5 s | YOK (kodda tek satir ogretici yok) | kostum kilidi — cok uzak | KALDI
bibo-market | menu karti: OYNA + ALBUM + AYARLAR + KUNYE | 1 dokunus | birlesme mumkun ama NASIL yapilacagi hicbir yerde yazmiyor | YOK | ilk musteri %25 ihtimalle hemen servis edilebilir | KALDI
bibo-tumble | menu karti: OYNA + AYARLAR + KUNYE = 3 dugme | 1 dokunus | kosu hemen basliyor; ilk dusus ~2–4 s | YOK ve HICBIR girdi affordansi yok | parkur sonu madalyasi | KALDI
card-royale | kategori listesi (7 kutu) + tema secici | EN AZ 3 dokunus (kategori → carousel kaydirma → oyun karti) | oyuna gore degisir | 48 oyunun 2'sinde (euchre, pisti) | yok | KALDI
night-hunt | dogrudan oyun, menu YOK (_ready → _spawn_wave) | 0 dokunus | TELEFONDA HIC — dokunmatik kontrol yok | YOK | yok | KALDI (kritik)
okey-classic | menu + 7 ayar satiri (OYUN, BOT1, BOT2, BOT3, MASA, DIL, TAS) | 2 dokunus (YENI OYUN → ogretici/ATLA) | sira hemen sende | 5 adim + ATLA cikisi — iyi tasarlanmis | menude gunluk bonus | SINIRDA GECTI

**Bizdeki durum.** Sekiz oyunun ALTISI (dash, bash, market, tumble, card-royale, okey) oyuncuyu once bir menuyle karsiliyor. Ikisi (aurora, night-hunt) dogrudan oyuna giriyor — ama night-hunt'takini oynanamadigi icin sayamayiz. Ogretici yalnizca ucunde var: aurora (1 satirlik ipucu), bibo-dash (3 baglamsal ipucu), okey (5 adimli tur). Kalan besinde --- market, bash, tumble, night-hunt, card-royale --- kodda 'tutorial/ogretici/coach/first_run' gecen TEK BIR SATIR yok (grep ile dogrulandi, bes depoda da sifir eslesme).

**Yapılacak.** Bu tabloyu tek bir kabul olcutune cevir ve her oyunun deposuna koy: (1) uygulama acildiktan sonra oyuncunun parmaginin bir sey DEGISTIRDIGI ana kadar gecen sure <=3 s, (2) oyunun imza geri bildirimi (birlesme / carpma / satis / avlanma) <=15 s, (3) ilk oturumda otomatik verilen bir odul <=90 s. Bu uc sayiyi tools/qa/play.py botuna zaman damgasi olarak yazdir ki her surumde olculebilsin — su anda hicbiri olculmuyor.

#### C5. night-hunt telefonda oynanamiyor: dokunmatik kontrol kodda HIC yok

`etki: YÜKSEK` · `iş: orta` · `oyun: night-hunt`

**İlke.** Ilk oturumun sifir noktasi kontroldur. Oyuncu ekrana dokunup dunyada bir sey degistiremiyorsa geri kalan her tasarim karari anlamsizdir — ne juice, ne sanat yonu, ne odul dongusu. Bu bir 'cila' meselesi degil, urunun var olup olmadigi meselesidir.

**Dışarıdan kanıt.** Slavna (2025) hiper-gundelik tasarim ozeti: giris engeli 'tek dokunus ya da tek kaydirmadan fazlasini gerektirmeyen' bir kontrol modeliyle kaldirilir; oyuncu mekanigi 3–5 saniyede kavramali. GameAnalytics FTUE rehberi: oyuncuyu mumkun oldugunca cabuk oyuna sokmak birinci kural. Kontrol yoksa bu esiklerin hicbiri olculemez.

**Bizdeki sayı.** Kodda dokunmatik girdi sayisi: 0. `grep -rn 'ScreenTouch|ScreenDrag|TouchScreenButton|joystick|virtual'` night-hunt genelinde SIFIR eslesme. project.godot'ta [input] bolumu yok, orientation=0 (yatay), 1280x720.

**Bizdeki durum.** games/night-hunt/scripts/entities/player.gd:58-60 hareketi `Input.get_axis("ui_left", "ui_right")` ve ziplamayi `Input.is_action_just_pressed("ui_up")` ile aliyor — ikisi de klavye eylemi. Nisan `get_global_mouse_position()`e kilitli; ates main.gd:268 `Input.is_action_pressed("ui_accept")` veya main.gd:284 `MOUSE_BUTTON_LEFT`. Godot'un varsayilan 'dokunustan fare uret' ayari sayesinde oyuncu telefonda ATES EDEBILIR ve nisan alabilir, ama YURUYEMEZ, ZIPLAYAMAZ, silah degistiremez (silah degisimi tekerlege ve klavyeye bagli). Dalga 1'de 4 dusman doguyor (WAVE_BASE=3 + wave=1) ve kare bunlari ekranin sag kenarinda, oyuncudan cok uzakta gosteriyor — yani sabit duran bir avci uzaktaki dusmanlara ates etmeye calisiyor. Ustelik kodun kendi yorumu (main.gd:48-56) QA botunun 150 saniyede dalga 1'i gecemedigini ve oyunun imza gece sahnesinin olcumlerde HIC gorulmedigini itiraf ediyor.

**Yapılacak.** night-hunt/scripts/ui/ altina bir `touch_controls.gd` ekle ve main.gd'de HUD ile birlikte kur: (1) sol alt kosede sanal cubuk — olu bolge 12 px, yaricap 90 px, yalnizca yatay eksen kullanilsin; (2) sag altta ZIPLA dugmesi, en az 88x88 px dokunma alani; (3) ates: ekranin sag yarisina dokunma = o noktaya nisan alip ates, basili tutmak surekli ates; (4) silah degisimi icin HUD'da uc kucuk silah kutucugu. Nisan yardimi: dokunulan noktanin 40 px yaricapindaki en yakin CANLI dusmana kilitlenme — bu bir hile degil, dokunmatikte parmagin nisani orttugu icin zorunlu bir duzeltme. Kod zaten `_qa_nisan` ile bu kilidi uyguluyor (main.gd:268), yani mekanik hazir; yapilacak sey onu QA degiskeninden cikarip dokunmatik yol icin ac.

#### C6. Card Royale: 48 oyun vaadi 3 dokunus arkasinda, 46'sinin kurali hic anlatilmiyor

`etki: YÜKSEK` · `iş: orta` · `oyun: card-royale`

**İlke.** Menu derinligi ilk oturumun en sessiz katilidir: her ekran gecisi oyuncuya 'daha oynamiyorsun' der. Katalog urunlerinde ikinci bir tuzak vardir — secim yorgunlugu. Yedi kategori, kirk sekiz oyun ve sifir yonlendirme, meraki ise 'hangisini secsem' kaygisina cevirir. Ustelik kart oyunlarinin cogunda kural bilgisi ONKOSULDUR: kurali bilmeyen oyuncu icin oyun 'zor' degil, ANLAMSIZ gorunur.

**Dışarıdan kanıt.** Playio (2025): oyuncuyu bir dakika icinde cekirdek oynanisa sok; ilk tur turunu iki adimla sinirla. MB Solitaire ve rakip Klondike uygulamalari (App Store/Play 2025-2026 listelemeleri) kuralari ogreten acilis turu, 'Rules' bolumu ve 'Hint' dugmesini standart ozellik olarak sayiyor. GameAnalytics FTUE: butun mekanikleri anlatma, oyunu cekici kilan sey neyse onu goster.

**Bizdeki sayı.** Oynamaya baslamak icin gereken en az etkilesim: 3 (kategori kutusu → carousel kaydirma → oyun karti). Kural/ogretici bulunan oyun sayisi: 2/48 (%4.2). Kategori sayisi: 7. Ilk ekranda sunulan tema secenegi: 6.

**Bizdeki durum.** games/card-royale/scripts/hub/hub.gd:184 `show_categories()` ile aciliyor; 7 kategori kutusu bir ScrollContainer icinde (satir 261-280), her biri `show_carousel(cat_idx)` (satir 334) ile bir cover-flow'a gidiyor, oradan oyun kartina dokunuluyor. Kodda 'last_played / son_oyun / devam / favori' arayan grep SIFIR sonuc verdi — yani en son oynanan oyuna donmenin kisa yolu YOK. `scripts/systems/royale_shell.gd` yalnizca ses/dil/kunye/veri-silme iceriyor; kural ya da yardim fonksiyonu yok. `grep -rln 'kural|nasil oynanir|tutorial|how_to' scripts/games/` yalnizca euchre_view.gd ve pisti_view.gd'yi dondurdu. Referans karesi (docs/qa/baselines/card-royale__Main.png) ustelik oyuncuya oynamadan ONCE alti tema swatch'i sunuyor — oyunun kendisini gormeden renk secmesi isteniyor.

**Yapılacak.** Uc degisiklik, ucu de hub.gd icinde: (1) kategori listesinin EN USTUNE tek bir buyuk kart koy — kayit varsa 'KALDIGIN YERDEN: <oyun adi>', kayit yoksa 'HEMEN BASLA → Klondike' (en bilinen oyun). Bu, ilk dokunusu 3'ten 1'e indirir. (2) Tema seridini (hub.gd:545 `_build_theme_row`) ana ekrandan cikarip disli menusune tasi — ilk oturumda gorsel tema secmek oyuncunun isi degil. (3) Her oyun sahnesinin acilisinda, ilk kez oynaniyorsa ekranin altinda 2.5 saniye duran TEK CUMLE goster: amac + ilk hamle (or. Klondike icin 'Tum kartlari yukaridaki dort yigina As'tan Papaz'a diz. Once desteden bir kart cek.'). 48 cumle bir gunluk istir ve mevcut `loc.gd` sozluk yapisina anahtar olarak eklenebilir; ayrica RoyaleShell'e kalici bir '?' dugmesi koy ki oyuncu istedigi an ayni cumleyi tekrar gorsun.

#### C7. Ilk odul isteğe bagli ve gomulu — otomatik verilmiyor

`etki: YÜKSEK` · `iş: orta` · `oyun: hepsi`

**İlke.** Ilk oturumda verilen odul, oyuncunun 'buraya yarin donersem bir seyim olacak' cumlesini kurmasini saglar. Odulun ISTEGE BAGLI olmasi bu cumleyi kurmaz, cunku yeni oyuncu menudeki dugmenin ne oldugunu bilmez; bilmedigi bir seyi talep etmez. Odul 'talep edilen' degil 'verilen' olmalidir.

**Dışarıdan kanıt.** Playio (2025): erken basari + Gun 1 bildirimi olan uygulamalar tipik olarak D1'de 5–10 puan kazaniyor; ilk oturumun icine anlamli bir odul ve gorunur bir ilerleme koymak geri donus sebebi eker. justDice ornegi: onboarding'i tamamlayip hosgeldin bonusunu almayi hatirlatan iyi zamanlanmis tek bir bildirim erken kaybi %26 azaltmis.

**Bizdeki sayı.** Otomatik verilen ilk odul: 8 oyunun 0'inda. bibo-dash'te 50 corek var ama oyuncunun HEDIYE dugmesine dokunmasi gerekiyor; menudeki 6 dugmeden biri.

**Bizdeki durum.** games/bibo-dash/scripts/systems/menus_dash.gd:83-99 `claim_gift()` gunde bir kez +50 corek veriyor ve 20 saatlik gercek-zaman kilidi uyguluyor (saat geri alma hilesine karsi dogru yazilmis). Ama bu odul ancak oyuncu menude 'HEDIYE' yazan dugmeye dokunursa geliyor. Aurora'da skor disinda hicbir odul yok. bibo-bash'te odul kostum kilidi — ilk oturumda ulasilamayacak kadar uzak. bibo-tumble'da odul parkur sonu madalyasi. Okey'de gunluk bonus menude bir YAZI olarak gosteriliyor (menu_view.gd:158), dugme degil.

**Yapılacak.** Dort bibo oyununda ve Aurora'da ayni deseni uygula: ilk oturumun ILK olumu/ilk gununun sonunda, sonuc ekraninda otomatik acilan tek bir 'HOSGELDIN SANDIGI' — icinde oyuna gore anlamli tek bir sey (dash: bir karakter kilidi acilir; market: bir jeneratör sarji; bash: bir kostum; tumble: bir kurs; aurora: bir 'GERI AL' hakki). Kosul: oyuncunun dokunmasi degil, oyuna 90 saniye vermesi. Ayrica bir sonraki hedefi ayni ekranda yaz ('bir sonraki karaktere 120 corek kaldi') — geri donus sebebi soyut degil sayisal olsun.

#### C8. Ilk oturumun uzunlugu ve 'ikinci oturum' kancasi hicbir oyunda tasarlanmamis

`etki: YÜKSEK` · `iş: orta` · `oyun: hepsi`

**İlke.** Ilk oturum bir hikaye gibi biter: oyuncu birakirken elinde bir sonraki adimin ne oldugu kalmalidir. D1 aslinda 'birinci oturumdan ikinci oturuma gecis' oraninin gecikmeli olcumudur. Oyuncu 'bitti' diye kapatirsa donmez; 'yarim kaldi' diye kapatirsa doner.

**Dışarıdan kanıt.** GameAnalytics 2025 karsilastirmalari: 2024'te ust %25 projelerde ortalama oturum 8–9 dakika, medyan 5–6 dakika, gunluk oynama medyani 22 dakika; ust %25 mobil oyunlarda D1 ~%26–28 (AppsFlyer olcegiyle %40 ust ceyrek). Segwise 2026: bulmaca D1 %31.85 / D7 %12.18 / D30 %5.35; Turkiye'de bulmaca D1 %23; en iyi hiper-gundelik D1 %38–40. Playio: 'oturum 1 → oturum 2' donusumu D1'in onde gelen gostergesi.

**Bizdeki sayı.** Hedef ilk oturum uzunlugu: 5–6 dakika (medyan) ile 8–9 dakika (ust ceyrek) arasi. Karsilastirma tabani: bulmaca D1 %31.85, Turkiye bulmaca D1 %23, hiper-gundelik ust D1 %38–40. Bizde olculen: hicbir oyunda oturum suresi ya da oturum-1→oturum-2 donusumu KAYDEDILMIYOR.

**Bizdeki durum.** Sekiz oyunun sonuc ekranlarinda skor, rekor ve toplam para var; 'bir sonraki hedef' YOK. bibo-dash sonuc ekrani (menus_dash.show_results) skor/corek/rekor/toplam gosteriyor. bibo-market'te gunun sonunda gun sayaci artiyor ama 'yarin ne olacak' soylenmiyor. Aurora'da hicbir sonuc ekrani yok — oyun bitince yeni oyun. Okey'de gunluk bonus var (dogru yonde tek ornek) ama menude, oyun sonunda degil. Ayrica hicbir oyunda oturum suresini ya da ilk oturumun nerede bittigini olcen bir kayit yok — SaveBus yalnizca kalici degerleri tutuyor.

**Yapılacak.** Iki is: (1) OLCUM — SaveBus'a `ilk_oturum_saniye`, `oturum_sayisi` ve `son_oturum_zamani` ekle; her oyun kapaninca yaz. Bu olmadan yukaridaki butun degisikliklerin ise yarayip yaramadigi bilinemez, cunku organik buyumede A/B testi yapacak trafik yok — tek elde kalan sey kendi telemetrindir. (2) KANCA — her sonuc ekranina, skorun ALTINA tek bir satir koy: bir sonraki kilidin sayisal uzakligi ('sonraki karaktere 120 corek', 'Gun 3'te vitrin aciliyor', 'iki el daha oynarsan yeni masa'). Ayrica ilk oturumdan 20–24 saat sonra tek bir yerel bildirim planla (Android'de yerel bildirim, sunucu gerektirmez) — justDice ornegi bu tek dokunusun erken kaybi %26 azalttigini gosteriyor.

#### C9. bibo-market HUD'u ilk acilista 'HAMLE 6' yaziyor — oyuncu daha ekrana dokunmadi

`etki: orta` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Yeterlilik hissi (competence) ic motivasyonun uc ayagindan biridir. Sayac, oyuncunun kendi eylemlerinin aynasidir; oyuncu hicbir sey yapmadan sayac altiya yazilmissa ayna yalan soyluyor demektir. Bu kucuk bir hata gibi gorunur ama ilk oturumda oyuncunun kurdugu 'ben ne yaptim' modelini daha ilk saniyede bozar.

**Dışarıdan kanıt.** CHI 2025 (Support Autonomy: AI-Supported Onboarding): oyuncular ogrenme surecinde kendi becerileriyle ilerlemek istiyor; dis destek ya da yaniltici geri bildirim basariyi anlamsizlastiriyor. Playio (2025): olculecek sey 'adim basina dusus' — ama once sayacin dogru saymasi gerekir.

**Bizdeki sayı.** Acilista gosterilen hamle sayisi: 6. Gercek oyuncu hamlesi: 0. Sapma: 6 hamle / %100.

**Bizdeki durum.** games/bibo-market/scripts/main.gd:1198-1208 `spawn_new()` fonksiyonu her cagrildiginda satir 1206'da `moves += 1` yapiyor. Acilista main.gd:264-265 bu fonksiyonu ALTI KEZ cagiriyor. HUD ise (scripts/systems/hud_market.gd:141) `_score.text = tr("MKT_SCORE") % [w.total_coins, w.moves, w.best_tier + 1]` ile bu sayaci dogrudan ekrana basiyor. Referans karesi (docs/qa/baselines/bibo-market__main.png) bunu dogruluyor: ust seritte '0  HAMLE 6  EN IYI URUN T1' yaziyor ve tahtada henuz hicbir sey oynanmamis.

**Yapılacak.** Iki secenekten biri: (a) `spawn_new()` icindeki `moves += 1` satirini kaldirip cagri yerlerine tasi — oyuncu eylemiyle tetiklenen spawn'lar sayar, kurulum spawn'lari saymaz; ya da (b) acilis dongusunden sonra `moves = 0` yaz (`_booting = false` satirindan hemen once, main.gd:268). (b) tek satir ve risksiz. Ayni karede ikinci bir kusur daha var: 'GUN 1 — MUSTERI 0/5' bildirimi ust seritteki HUD yazisinin UZERINE biniyor. Bildirimi HUD seridinin altina, y ekseninde en az 40 px asagiya al.

#### C10. bibo-dash: ilk 4.5–6 saniyede toplanacak ya da kacinilacak hicbir sey yok

`etki: orta` · `iş: küçük` · `oyun: bibo-dash`

**İlke.** Katmanli dongude 'her an yakinda bir hedef vardir' kurali ilk saniyeler icin de gecerlidir; ozellikle ilk saniyeler icin gecerlidir. Bos bir koridor oyuncuya oyunun ritmini degil, oyunun bosluğunu ogretir. Ilk odul ne kadar erken gelirse 'toplamak iyidir' kurali o kadar erken kurulur.

**Dışarıdan kanıt.** Slavna (2025) uc saniye kurali: mekanik ilk uc saniyede icgudusel kavranmali. Playio (2025): 60 saniyede cekirdek oynanis, 90 saniyede aha. Bir kosu oyununda cekirdek oynanis 'engelden kacmak ve toplamak'tir; ikisi de yoksa oyuncu henuz oyuna girmemistir.

**Bizdeki sayı.** Ilk engel/coreğin dogdugu en yakin mesafe: ~36–48 m (4. segmentten itibaren, SEG_LEN=12.0). Baslangic hizi 8.0 m/s → 4.5–6.0 saniyelik bos koridor. Hedef: ilk toplama <=1.5 s.

**Bizdeki durum.** games/bibo-dash/scripts/main.gd:1525 `if _segments.size() > 3 and _rng.randf() < 0.85:` — desen (engel + corek) yalnizca dorduncu segmentten itibaren yerlestiriliyor; corekler PATTERNS icinde engellerle BIRLIKTE geliyor, ayri bir 'sadece corek' yolu yok. Guc-yukseltmeleri daha da gec: satir 1520 `if _pu_seg >= 9 and _segments.size() > 5`. Oyuncu hizi player_runner.gd:13'te 8.0 ile basliyor. Skor sayaci mesafeden hemen tikiyor (main.gd:1301-1303 `player.distance + coins*10 + _bonus`) ama bir sayinin artmasi 'anlamli geri bildirim' degil — ses, isik ve sayim getiren sey coreğin toplanmasidir. Referans karesi zaten SKOR 25 gosteriyor, yani ~3 saniye kosulmus ve hala hicbir sey toplanmamis.

**Yapılacak.** `begin_run()` (main.gd:516) icinde, ilk kosuya ozel sabit bir acilis deseni yerlestir: oyuncunun BULUNDUGU seritte 8, 10 ve 12 metrede uc corek — 8.0 m/s'de ilk corek 1.0 saniyede gelir, ucu de 1.5 saniyede biter. Ilk engel 26 metreden once cikmasin (3.2 s) ve mutlaka 'serit degistir' tipinde olsun, cunku ilk ogretilen hareket serit degistirmedir (main.gd:550). Bu, kod tarafinda `_spawn_pattern` cagrisina sabit bir 'intro' deseni eklemekten ibaret.

#### C11. Ipuclari oyunun ustunu ortuyor: uc oyunda ogretici tam bakilmasi gereken yere konmus

`etki: orta` · `iş: küçük` · `oyun: bibo-dash, bibo-bash, bibo-market`

**İlke.** Ogretim akisi bolmemelidir. Bir ipucu, ogrettigi seyi gormeyi engelliyorsa ogretmez — dikkat calar. Dogru yer, anlatilan NESNENIN yanidir; yanlis yer, ekranin ortasindaki kutudur. Okey'in kendi ogreticisi bunu zaten dogru yapiyor (delikli karartma: anlatilan bolge acik kalir), ama ayni ilke diger oyunlara tasinmamis.

**Dışarıdan kanıt.** Wayline (2025) tutorial UX ve Medium/Bhalerao (2025): akisi bolmeyen kucuk bir ok kullan, metin duvarindan kacin. 2025 karsilastirmali calismasi: katilimcilarin %80'i etkilesimli/lokmalik ogretimi statik metne tercih ediyor. GameAnalytics FTUE: uzun, metin agirlikli acilis ekranlarindan kacin, ogretimi eylemin icine goM.

**Bizdeki sayı.** Olculen ortu alanlari (referans kareleri uzerinden): bibo-dash ipucu seridi ekranin ~%12'sini ve tam yolun ortasini kapatiyor (720x1280'de y=330-430 bandi); bibo-bash gorev afisi 1280x720'de y=110-240 arasi, arenanin ust yarisi; sure 3.0 s. bibo-market bildirimi HUD yazisinin uzerine biniyor.

**Bizdeki durum.** (1) docs/qa/baselines/bibo-dash__main.png: 'SAGA/SOLA KAYDIR → SERIT DEGISTIR' siyah bir serit olarak yolun tam ortasinda duruyor; oyuncunun gelen engeli gormesi gereken alan bu. Kod: main.gd:550 `get_tree().call_group("hud", "hint", ...)` → hud_dash.gd:206 `hint()`. (2) docs/qa/baselines/bibo-bash__main.png: 'GOREV 1 – ACILIS GUNU / MEYDANDAKI KASALARI PARAMPARCA ET' afisi 3.0 saniye boyunca (main.gd:91 `_banner(_pending_banner, 3.0)`) arenanin ust yarisini ortuyor; ustelik ayni karede sag ustteki gorev sayaci duraklat dugmesinin altina giriyor. (3) docs/qa/baselines/bibo-market__main.png: 'GUN 1 — MUSTERI 0/5' bildirimi alttaki HUD seridiyle ust uste biniyor.

**Yapılacak.** Uc oyunda da ipucunu DUNYA UZAYINA tasi: bibo-dash'te seriti kaldir, yerine gelen engelin uzerinde 3B bir ok/ikon goster (sola kaydir → sola bakan ok, zipla → yukari ok) — ayrica ilk engelde 250 ms'lik hafif bir zaman yavaslatmasi (time_scale 0.6) koy ki oyuncu okumadan gorsun. bibo-bash'te gorev afisini ekranin ust %18'ine sabitle ve suresini 3.0 s'den 2.0 s'ye indir; ilk gorev icin ayrica kirilacak ILK kasanin uzerine parlayan bir halka koy. bibo-market'te bildirimi HUD seridinin en az 40 px altina indir. Ucunde de kural ayni: metin kutusu ekranin ortasina asla gelmez.

#### C12. Aurora: ekranin %38'i oyun alaninin USTUNDE, oynamadan once bes dugme sunuluyor

`etki: orta` · `iş: küçük` · `oyun: aurora-2048`

**İlke.** Ilk ekranda gosterilen her secenek, oyuncunun henuz sormadigi bir sorunun cevabidir. Oyuncu 'MOD' ve 'TEMA'nin ne oldugunu ancak oynadiktan sonra merak eder. Oynamadan once sunulunca bunlar ozerklik degil gurultudur — ve oyun alanini asagi iterek asil isi kucultur.

**Dışarıdan kanıt.** Playio (2025): ilk turu iki adimla sinirla, oyuncuyu bir dakikada oynanisa sok. GameAnalytics FTUE: mekanikleri ve arayuz ogelerini TEK TEK, oyuncunun ihtiyac duydugu anda tanit. CHI 2025: kisitlayici/yuklu onboarding ozerkligi dusuruyor.

**Bizdeki sayı.** HEADER_H = 400 px / 1280 px = ekranin %31.25'i sabit chrome; hesaplanan tahta ust kenari y=490 → ekranin %38.3'u tahtanin ustunde. Oynamadan once sunulan dugme: 5 (YENI, GERI, MOD, TEMA, SES). 4x4 tahta 640x640 px, yani ekranin %32'si.

**Bizdeki durum.** games/aurora-2048/scripts/main.gd:14 `const HEADER_H := 400.0  # title + score pills + buttons occupy the top ~400px` ve satir 123 `_board_top = HEADER_H + maxf(0.0, (vh - HEADER_H - 60.0 - _board_w) * 0.5)` → 400 + (1280-400-60-640)/2 = 490. Referans karesi (docs/qa/baselines/aurora-2048__main.png) bunu dogruluyor: baslik, iki skor kutusu, bes dugme ve ipucu satiri tahtanin ustunde. Olumlu taraf: menu YOK, oyun dogrudan aciliyor ve son oynanan mod kayittan geri yukleniyor (main.gd:109-110) — bu sekiz oyun icindeki en iyi giris.

**Yapılacak.** MOD, TEMA ve SES'i tek bir disli ikonuna topla (sag ust kose, 88x88 px dokunma alani); ust seritte yalnizca SKOR, EN IYI ve GERI kalsin. Bu HEADER_H'i ~400'den ~250'ye indirir ve tahtayi 640'tan ~760 px'e buyutmeye yer acar — hem ilk ekran sadelesir hem tas okunurlugu artar. GERI (undo) kalsin cunku o bir OYNANIS eylemidir, yapilandirma degil.

#### C13. bibo-bash: gorev soyleniyor ama ilk hedef isaretlenmiyor

`etki: orta` · `iş: küçük` · `oyun: bibo-bash`

**İlke.** Katmanli dongunun 'her an yakinda bir hedef vardir' kurali ilk 10 saniyede en cok gerekir. Yeni oyuncu 3B bir arenaya birakildiginda once 'nereye gideyim' sorusunu sorar; metin bu soruyu cevaplayamaz cunku metin YER bildirmez. Yer bildiren sey isarettir.

**Dışarıdan kanıt.** Wayline (2025) / Medium (2025): metin yerine oyuncuyu duruma sok, akisi bolmeyen kucuk bir isaret koy. Slavna (2025): mekanik 3–5 saniyede icgudusel kavranmali. GameAnalytics FTUE: oyunu cekici kilan seyi hemen goster.

**Bizdeki sayı.** Ilk gorev: 8 kasa kirmak, 118 saniye limit. Gorev afisi suresi 3.0 s. Isaretlenen hedef sayisi: 0. Hedef: ilk 3 saniyede en az 1 gorsel olarak isaretlenmis hedef.

**Bizdeki durum.** games/bibo-bash/scripts/main.gd:136 gorev metnini kuruyor, satir 89-91 OYNA'ya basilinca `_banner(_pending_banner, 3.0)` ile gosteriyor. Referans karesi (docs/qa/baselines/bibo-bash__main.png) durumu net gosteriyor: 'GOREV 1 – ACILIS GUNU / MEYDANDAKI KASALARI PARAMPARCA ET – KAMERA SENDE!' yaziyor ve sag ust kosede 'DESTRUCTION 0/8 118S' sayaci var; ama meydanda hangi nesnelerin kasa oldugu gorsel olarak hic ayirt edilmiyor — turuncu zeminde dagilmis kucuk kutular, masalar, sandalyeler ve NPC'ler ayni gorsel agirlikta. Ustelik sol alttaki analog cubuk bir NPC'nin uzerine biniyor. Oyuncu 118 saniyelik sureyi hangi nesneye vuracagini arayarak harcaiyor.

**Yapılacak.** Ilk gorevde kirilabilir sekiz nesnenin uzerine, oyuncuya en yakin ucunde belirgin olacak sekilde, hafif yukari-asagi salinan bir isaret (chevron) koy ve nesnelerin kendisine ince bir kontur ekle (bash zaten `_glow`/ImpactFeedback sistemine sahip, yeni altyapi gerekmez). En yakin kasa oyuncunun 6 metre yakinina yerlestirilsin ki ilk yumruk 3 saniye icinde atilabilsin. Ikinci gorevden itibaren isaretler kalksin — bu yalnizca ilk oturum icin. Ayrica analog cubugun oldugu bolgeye (sol alt 220x220 px) NPC dogumunu yasakla; kare bu cakismayi gosteriyor.

#### C14. Okey: yeni oyuncu OYNA'dan once yedi ayar satiriyla karsilaniyor

`etki: orta` · `iş: orta` · `oyun: okey-classic`

**İlke.** Ozerklik (autonomy) ile secim yorgunlugu ayni sey degildir. Ozerklik, oyunun ICINDE sonucu gorunur olan tercihlerdir; menude sunulan yapilandirma satirlari ise oyuncunun henuz anlamlandiramadigi kararlardir. Oyunu hic oynamamis birine 'BOT 2'nin zorlugu ne olsun' diye sormak ozerklik vermez, karar yuku bindirir.

**Dışarıdan kanıt.** Playio (2025): ilk tur turunu iki adimla sinirla, oyuncuyu bir dakikada oynanisa sok. CHI 2025 (Support Autonomy): zorunlu etkilesimler iceren kisitlayici tur tasarimlari oyuncunun gercekten yapmak istedigi seyi secmesini engelleyerek ozerkligi dusuruyor. Segwise: en fazla oyuncu tur/menu asamasinda kaybediliyor.

**Bizdeki sayı.** Ana menude OYNA'dan once gelen yapilandirma satiri: 7 (OYUN varyanti, BOT 1, BOT 2, BOT 3, MASA, DIL, TAS). Sektor tavsiyesi: ilk turda en fazla 2 adim.

**Bizdeki durum.** games/okey-classic/scripts/ui/menu_view.gd:87-147 sirasiyla varyant secici, uc ayri bot zorluk secicisi, masa skini, dil ve tas skini kuruyor; 'YENI OYUN' dugmesi ancak satir 177'de, yani listenin EN ALTINDA geliyor. Kilitli skinler '🔒' ile yine de listeleniyor — yeni oyuncu ilk gordugu ekranda erisemedigi seyleri sayiyor. Iyi taraf: 'KALDIGIN YERDEN DEVAM' yalnizca kayit varsa gosteriliyor (satir 173-176, dogru karar) ve ogretici (scripts/ui/tutorial.gd) delikli karartma + tek cumle + ATLA cikisiyla ornek alinacak kalitede — dosyanin kendi yorumu bile 'aha ani 90 saniyeyi gecerse oyuncular donmuyor' gerekcesini yaziyor.

**Yapılacak.** menu_view.gd'de sirayi tersine cevir: en uste 'YENI OYUN' (varsa 'KALDIGIN YERDEN DEVAM' onunde), hemen altina 'GUNLUK BONUS' satiri, sonra tek bir 'AYARLAR ▾' basligi altinda katlanmis halde yedi secici. Varsayilanlar zaten kayitli oldugu icin oyuncu hicbirine dokunmadan oynayabilir. Ayrica ogreticiyi 5 zorunlu adimdan 2'ye indir: (1) GOSTERGE ve (2) TAS CEK zorunlu kalsin; ISTAKA, SOLDAKININ ATTIGI ve PER YAP adimlarini oyunun ICINDE, ilgili an geldiginde tetiklenen tek cumlelik baloncuklara cevir (bibo-dash'in `_tutorial_scan` deseni). Boylece ogretici icerigi silinmez ama oyuncu masaya iki dokunusta oturur.

#### C15. Ilk basarisizlik tasarlanmamis: erken olum ceza olarak yasaniyor

`etki: orta` · `iş: orta` · `oyun: bibo-dash, bibo-tumble, bibo-bash, night-hunt`

**İlke.** Ilk basarisizlik kacinilmasi degil TASARLANMASI gereken bir andir. Mobilde ilk dakikalardaki bir kayip cogunlukla bir birakma olayidir; ama basarisizligi tumden kaldirmak da yanlistir, cunku o zaman kazanmak da anlamsizlasir. Dogru cozum: ilk kayip gerceklesir, sonucu gorunur olur, ama oturum bitmez.

**Dışarıdan kanıt.** Recognizing Patterns (2025): mobil arastirmasi erken basarisizligin birakmaya donusmesi icin ~3 dakikalik bir pencere gosteriyor; 'ilk basarisizlik tasarlanmali, kacinilmamali'. Playio (2025): uyarlanabilir onboarding — oyuncu birkac kez basarisiz olursa ek ipucu goster ya da tempoyu yavaslat; hizli geciyorsa ileri atla.

**Bizdeki sayı.** Hedef: ilk oturumdaki ILK olum oturumu bitirmesin (1 kez, oyun basina). Erken kaybin birakmaya donustugu pencere: ilk 3 dakika. Su anki durum: dash 3 can, bash 5 can, tumble ilk dususte parkur biter, night-hunt dalga 1'de 4 dusman, okey ilk el kaybedilebilir.

**Bizdeki durum.** Hicbir oyunda ilk-oturuma ozel bir kurtarma yolu yok. bibo-dash'te olum sonrasi `_on_downed()` (main.gd:571) dogrudan sonuc ekranina gidiyor ve AdBus'a haber veriyor — kodun kendi yorumu 'ilk 3 kayip muaf, sonra her 3 kayipta bir, iki reklam arasi en az 90 sn' diyor, yani REKLAM tarafinda ilk oturum korunmus ama OYNANIS tarafinda korunmamis. Bu ilginc bir asimetri: para tarafinda oyuncuyu dusunmusuz, deneyim tarafinda dusunmemisiz. bibo-tumble'da ilk dusus `_on_fail` ile parkuru bitiriyor; oyuncu girdi modelini bilmedigi icin (yukaridaki bulgu) bu dusus neredeyse garanti.

**Yapılacak.** Her oyuna tek bir SaveBus bayragi ekle (`ilk_kurtarma_kullanildi`). Ilk oturumdaki ilk olumde oyunu bitirme; bunun yerine 600 ms yavaslatma + 'BIR SANS DAHA' yazisiyla oyuncuyu olum noktasinin 2 saniye oncesine dondur ve o anda EKSIK OLAN hareketi goster (dash: ok; tumble: parmak ikonu; bash: yumruk dugmesi parlar). Bir kez, oyun basina, odullu reklam olmadan — bu bir para mekanigi degil, ogretim mekanigi. Ikinci olumden itibaren normal sonuc akisi calissin.

#### C16. Ilk oturumda oyuncuya SECIM verilmiyor — verilen sey yapilandirma

`etki: orta` · `iş: orta` · `oyun: hepsi`

**İlke.** Ozerklik ic motivasyonun uc temel ihtiyacindan biridir (ozerklik, yeterlilik, iliskililik) ve oyunlarda karsiligi 'sonucu gorunur olan tercih'tir. Menude bot zorlugu ayarlamak bu degildir. Oyuncunun 'ben boyle oynamayi sectim' diyebilmesi icin tercihin oyunun ICINDE olmasi ve sonucunun HEMEN gorunmesi gerekir.

**Dışarıdan kanıt.** Self-Determination Theory (ozerklik/yeterlilik/iliskililik) ve CHI 2025 (Support Autonomy): zorunlu etkilesimli turlar oyuncunun gercekten yapmak istedigini secmesini engelleyerek deneyimi dusuruyor; oyuncular takildiklarinda bile kendi becerileriyle asmak istiyor, dis destekle gelen basari anlamsiz geliyor. Numberanalytics (2025): oyuncu ozerkligi 'ozgurce hareket etme istegi' degil 'anlama baglilik'tir — yani tercih SONUC uretmelidir.

**Bizdeki sayı.** Hedef: ilk oturumda sonucu hemen gorunen en az 1 oyun-ici tercih, oyuncunun ilk 90 saniyesinde. Su an: 8 oyunun 0'inda. Menude sunulan yapilandirma secenegi: okey 7, aurora 5, dash 6, card-royale 6 tema.

**Bizdeki durum.** Sekiz oyunda da 'secim' menu ayarlarindan ibaret: okey'de bot zorlugu/masa/tas, aurora'da MOD/TEMA, card-royale'de tema swatch'lari, dash'te karakter. Bunlarin hicbiri oyuncunun oyunu OYNARKEN verdigi ve sonucunu gordugu bir karar degil. bibo-dash'te karakterlerin gercek etkileri var (main.gd:538-541: 'character-d' kalkanla baslar, 'character-f' hizli baslar) — yani mekanik zaten yaziImis, ama bu tercih menuye gomulu ve yeni oyuncu farkin ne oldugunu bilmiyor.

**Yapılacak.** Her oyunda ilk oturumun sonunda (ilk olum / ilk gun / ilk el sonrasi) iki secenekli tek bir kart goster ve secimin sonucunu ANINDA uygula: bibo-dash — 'KALKANLA BASLA' vs 'HIZLI BASLA' (mevcut character-d/character-f mekaniklerini kullanir, yeni kod gerekmez); bibo-market — 'BUGUN SIPARISLERE ODAKLAN (+para)' vs 'BUGUN DEPOYU BUYUT (+alan)'; bibo-bash — 'HIZ' vs 'GUC' kostumu; aurora — '4x4 klasik' vs '5x5 genis'; okey — 'kolay masa' vs 'gercek masa'. Kart iki secenekten fazlasini ASLA sunmasin ve secimin etkisi bir sonraki turda gorunur bir sayiyla gosterilsin. Bu, mevcut sistemleri yeniden paketlemekten ibaret; yeni sistem yazmayi gerektirmiyor.

<details><summary>Kaynaklar (18)</summary>

- <https://blog.playio.co/mobile-game-onboarding-retention>
- <https://www.jonlai.co/time-to-fun>
- <https://recognizingpatterns.substack.com/p/first-time-user-experience-your-player>
- <https://www.gameanalytics.com/reports/2025-mobile-gaming-benchmarks>
- <https://gamedevreports.substack.com/p/gameanalytics-mobile-gaming-benchmarks>
- <https://segwise.ai/blog/mobile-gaming-app-user-retention-strategies>
- <https://keewano.com/blog/first-time-user-experience-ftue-mobile-games/>
- <https://www.slavnastudio.com/blog/profitable-casual-game-development-best-design-practices-monetization-rates-and-2025-trends/>
- <https://dl.acm.org/doi/10.1145/3706598.3713576>
- <https://bugnet.io/blog/how-to-measure-and-reduce-tutorial-drop-off>
- <https://adriancrook.com/best-practices-for-mobile-game-onboarding/>
- <https://www.gameanalytics.com/blog/tips-for-a-great-first-time-user-experience-ftue-in-f2p-games>
- <https://www.gamedeveloper.com/design/best-practices-for-a-successful-ftue-first-time-user-experience->
- <https://medium.com/@amol346bhalerao/mobile-game-onboarding-top-ux-strategies-that-boost-retention-6ef266f433cb>
- <https://www.wayline.io/blog/tutorial-ux-indie-game-onboarding>
- <https://mobidictum.com/casual-games-mobile-marketing-report-h1-2026/>
- <https://appagent.com/blog/mobile-game-retention-benchmarks/>
- <https://www.numberanalytics.com/blog/art-of-player-agency-game-design>

</details>

---

## D. GÖRSEL OKUNABİLİRLİK

*Neden 'piyasadaki oyunlar gibi' görünmüyor?*

### Özet

Sahibinin "hic piyasadaki oyunlar gibi guzel gorunmuyor" teshisi olculebilir tek bir sayiya iniyor: ETKILESILEN NESNE ILE UZERINDE DURDUGU ZEMIN ARASINDAKI KONTRAST. bibo-market'te tahtadaki urunler kendi hucrelerine karsi 1.10:1 ile 1.93:1 arasinda olculdu; WCAG 1.4.11'in anlam tasiyan grafik nesneler icin koydugu taban 3:1. Ayni olcumu sekiz oyuna uyguladim ve tam bir ayrisma cikti: kullanicinin begendigi Aurora 2048 13.37:1, okey-classic 8.87:1, night-hunt 11.42:1 — "ucuz gorunen" ucu ise bibo-market 1.10-1.93:1, bibo-tumble 1.14:1, bibo-dash'in toplanabilir cocregi 1.00:1. Yani "guzel gorunme" bir zevk meselesi degil, gecilen ya da kalinan bir esik; ayni depoda hem gecen hem kalan oyunlar var. Daha da kotusu, bibo-market'te tahtanin KENDI ic parlaklik araligi 10.58:1 — yani bos tahtanin desenleri, uzerindeki kahraman urunlerden 5-10 kat daha yuksek sesle konusuyor; goz once tahtaya, sonra urune gidiyor. Kok sebep kodda net: `_fit_model` uc eksenin en dar olanina gore olcekliyor ve prosedurel uretilen cicek/zanaat/ziyafet urunleri bu normalizasyondan tamamen kaciyor, sonucta urun genisligi hucrenin %41.5'i ile %100'u arasinda 2.4 kat saciliyor. Ayrica depoda zaten bir sanat yonu denetleyicisi var (art_director.gd, value_scale.gd, standards.py) ama `standards.py` kontrasti YALNIZ HUD metin dikdortgenlerinde olcuyor; oyun alanindaki urunler hic olculmuyor — bu yuzden oyun bu haliyle QA kapisindan geciyor. En yuksek kaldirac tek tek renk duzeltmek degil, bu kor noktayi kapatan bir "hucre-ici figur-zemin" olcutu eklemek; oyle bir olcut olmadan her duzeltme geri kayar. Ikinci sirada karakter/HUD katmanlama hatalari var: HUD plakalari dukkancinin kafasini ortuyor ve etiket basina renk secen plaka mantigi ust uste beyaz ve siyah iki panel uretiyor.

### Bulgular (15) — etkiye göre sıralı

#### D1. Tahtanin kendi ic parlaklik araligi (10.58:1) urunlerden yuksek sesli — isik havuzu geri tepmis

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Gorsel hiyerarsi toplam bir butcedir. Bir karede en yuksek kontrastli kenar neredeyse goz oraya gider. Zemine deger yapisi eklemek 'zenginlik' hissi verir ama o deger yapisi kahramanin kontrastini gecerse zemin kahraman olur. Zemin sakin olmak zorundadir — sakinlik fakirlik degil, gorev dagilimidir.

**Dışarıdan kanıt.** Uretim studyolarinin standart yontemi: palet konusulmadan ONCE gri tonlu deger etudu yapilir ve odak hiyerarsisinin calistigi dogrulanir. Zayif bir gri ton kompozisyonu ilginc renklerle kurtarilamaz. Sanat yonu literaturunde kural net: birincil dikkat icin yarisabilecek her oge bilincli olarak siralanir; her sey gurultulu oldugunda hicbir sey duyulmaz.

**Bizdeki sayı.** Olculen hucre parlakliklari (5x5 tahta, bos alanlardan): min 0.049 — max 0.996, oran 10.58:1. Dama deseni komsu hucreler arasi 3.83:1. Buna karsilik urun/hucre 1.10-1.93:1. Yani zemin-ici kontrast, figur-zemin kontrastinin 2-9 KATI. Hedef tersine cevrilmeli: tahta ic araligi <= 1.6:1, urun/hucre >= 4.5:1.

**Bizdeki durum.** main.gd `_build_board()` icinde iki ayri modulasyon ust uste biniyor: `havuz` (merkezden kenara 0->1 isik havuzu, `0.20 + havuz * 0.52`) ve `dama` (+-0.08 dama deseni). Ikisi toplanip VS.Band.OYUN'a veriliyor. Ayrica `havuz > 0.35` olan hucrelere `emission` ekleniyor (#FFE6B0). Kodun kendi yorumu bunu 'ticari birlestirme tahtalarinin kullandigi sey' diye savunuyor — ama ticari tahtalarda isik havuzu cok daha zayiftir ve emission YOKTUR; burada 0.52'lik carpan + emission tahtayi kahraman bandina tirmandirmis.

**Yapılacak.** main.gd `_build_board()`: `havuz` carpanini 0.52'den 0.10'a dusur (yani `0.26 + havuz * 0.10`), `dama` genligini 0.08'den 0.03'e indir, ve `emission_enabled` blogunu tahtadan TAMAMEN kaldir (emission yalnizca VURGU bandina, yani secim halkasi ve parilti icin kalsin). Isik havuzu istegini vinyet olarak zemin/tezgah katmanina tasi — oynanis yuzeyine degil.

#### D2. HUD plakalari etiket basina renk seciyor: ust uste beyaz ve siyah iki panel, ustelik dukkancinin kafasini kesiyor

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Arayuz tek bir nesne gibi okunmalidir. Ayni bilgi blogunun parcalari farkli renk ve genislikte zeminlere oturursa beyin bunlari AYRI ve iliskisiz kutular sayar; sonuc 'bitmemis yazilim' hissidir. Ayrica arayuz katmani oyun dunyasinin uzerindedir; kapladigi alan bilincli olarak bos birakilmis olmalidir, yoksa karakterin kafasini yer.

**Dışarıdan kanıt.** Arayuz tasarimi pratiginde temel kural: arayuz oyuncunun ihtiyaci olan bilgiyi bunaltmadan vermelidir; cok fazla dugme, bildirim veya gorsel efekt dagiiklik yaratir ve gezinmeyi zorlastirir. Tutarli gorsel stil, ogelerin ne oldugunun bir bakista anlasilmasinin anahtaridir.

**Bizdeki sayı.** Olculen: beyaz plaka x 10-423 / y 12-88 · koyu plaka x 0-440 / y ~88-140. Dikeyde ~5 px cakisma, yatayda 17 px genislik farki, ve renk olarak TAM ZIT iki plaka. Dukkancinin ekrandaki yeri hesaplandi: merkez x=67 px, ayaklar y=199, tepe y=104 — yani koyu plakanin (y<=140) altinda kafasinin ust %38'i kaliyor. Karenin en parlak 8 blogundan 5'i HUD plakasi (L=0.78-0.86); tahtanin ortalamasi 0.376.

**Bizdeki durum.** systems/hud_backdrop.gd `attach()` plaka rengini etiketin YAZI rengine gore seciyor: `if fg.get_luminance() > 0.5` -> siyah plaka, degilse beyaz plaka. hud_market.gd'de `_goal` rengi #10141F (koyu, luminance ~0.09) -> BEYAZ plaka; `_score` rengi #B98A5A (luminance ~0.57) -> SIYAH plaka; `_toast` #FF6B57 (~0.54) -> SIYAH plaka. Yani mantik dogru calisiyor ama girdi yanlis: uc satirin yazi renkleri esiğin iki yanina dusuyor. Kodda 'satir araligi duzeltildi' diye ayrintili bir yorum var (y 18/76/124) — dikey aralik duzelmis ama RENK TUTARSIZLIGI hic ele alinmamis.

**Yapılacak.** Iki adim. (1) systems/hud_market.gd: `_goal` yazi rengini #10141F'den acik bir tona cevir (or. #FFF2D8) ki uc satirin ucu de ayni koyu plakaya dussun; boylece hud_backdrop tek tip plaka uretir. (2) systems/hud_backdrop.gd: plakalari etiket basina degil, BIR GRUP icin tek bir plaka olarak uret — `attach_group(layer, [goal, score, toast])` ekle, uc etiketin birlesik dikdortgenini alip tek yuvarlak koseli panel cizsin. (3) HUD yuksekligi kadar guvenli alan birak: main.gd `_build_camera()` sonrasi kamerayi 0.6 dunya birimi asagi kaydir ya da dukkanci/musteri sirasinin z konumunu +0.8 one al ki figurler y=140 pikselin altinda kalsin.

#### D3. Tahta-urun ton ayrimi 45 derece: kodun iddia ettigi 'tamamlayici renk' aslinda ayni sicak ailede

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Deger farki OKUNURLUK verir, ton farki CANLILIK verir; ikisi ayri islerdir ve biri digerinin yerine gecmez. Ama ton farki ancak yeterince buyukse ise yarar. Turuncunun tamamlayicisi mavi-camgobegidir; sari-yesil (zeytin) turuncunun sadece 45 derece otesidir ve gozde ayni sicak aile olarak kodlanir — yani hic ayrim yapmaz.

**Dışarıdan kanıt.** Renk teorisi uretim rehberleri: sicak tonlari (doygun turuncu, kirmizi) daha soguk arka planlara yerlestirmek oge gorunurlugunu belirgin sekilde artirir. Royal Match paletinde canli parcalar her zaman daha soluk/soguk zeminlerden ayrilir. Ticari birlestirme tahtalarinin yesil/teal ailesinde olmasinin sebebi budur — ama gercek yesil/teal, zeytin degil.

**Bizdeki sayı.** Olculen: tahta #6E7A4E ton acisi 76 derece (sari-yesil/zeytin); urunler turuncu ~25-35 derece. Ayrim yalnizca ~45 derece. Karedeki doygun piksellerin %96'si 0-63 (kirmizi->sari-yesil) araliginda — yani kare pratikte TEK RENKLI sicak. Hedef ayrim >= 90 derece, ideal 150-180 derece (tahta 190-210 derece teal, ya da en az 140-160 derece gercek yesil). Karsilastirma: okey-classic tek tonda %87 yogunlukta ama tas rengi krem ile 8.87:1 deger farki koyuyor; aurora-2048 mavi-mor zemin + beyaz karo ile 13.37:1.

**Bizdeki durum.** main.gd `_build_board()` icindeki uzun yorum tam olarak dogru teshisi koyuyor ('palet tek renge coktu', 'soguk zeytin-adacayi yesili sicak esyalarin tamamlayicisidir') ama secilen deger #6E7A4E bu niyeti karsilamiyor: bu renk doygunlugu dusuk bir SARI-YESIL, yani turuncunun komsusu. Niyet ile sayi arasinda uyumsuzluk var; yorum kendini dogru sanip olcmemis.

**Yapılacak.** main.gd `_build_board()`: `mat.albedo_color`'i #6E7A4E'den gercek soguk bir tona cevir — onerilen #3E6B63 (ton ~170 derece, teal-yesil) ya da #35606E (ton ~195 derece). Ayni anda VS.Band.OYUN doygunluk ust sinirini (0.40) korumak icin doygunlugu %25-30 bandinda tut. Degisiklik sonrasi tools/qa/look.py ile `baskin_ton` sayisini yeniden olc; hedef en az 2 ayri ton ailesi (sicak urun + soguk zemin) ve aralarinda >= 90 derece.

#### D4. Tahtadaki urunler 3:1 figur-zemin tabaninin altinda — asil kusur bu

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market (birincil), bibo-tumble, bibo-dash`

**İlke.** Insan gorme sistemi once parlaklik kenarini, sonra rengi ve en son detayi cozer. Bir nesne zemininden yeterince ayrilmiyorsa beyin onu ayri bir 'sey' olarak bile ayirmaz; oyuncu bakar ama gormez. Bu yuzden 'guzel gorunmuyor' sikayeti neredeyse her zaman bir kontrast sikayetidir, bir zevk sikayeti degil.

**Dışarıdan kanıt.** WCAG 1.4.11 Non-Text Contrast: anlam tasiyan grafik nesneler ve arayuz bilesenleri komsu renge karsi en az 3:1 olmali; ikon icin de ayni esik (W3C G207). Royal Match analizlerinde ayni ilke tersinden anlatiliyor: canli match-3 parcalari HER ZAMAN daha soluk arka planlardan ayirt edilebilir tutuluyor.

**Bizdeki sayı.** Olculen (docs/qa/baselines/bibo-market__main.png): portakal urunu / altindaki hucre 1.93:1 · merkez hucrede ayni urun 1.10:1 · cicek / hucre 2.38:1 · tahta / zemin 1.16:1. Gerekli taban 3:1, hedef 4.5:1. Ayni olcum aurora-2048'de 13.37:1, okey-classic'te 8.87:1.

**Bizdeki durum.** bibo-market'te tahta albedosu tek bir renkte sabit: main.gd icinde `mat.albedo_color = Color("#6E7A4E")`. Urunler ise `_hero_pass` ile KAHRAMAN bandina (0.55-0.85) tasiniyor. Ama band degeri MUTLAK parlaklik veriyor, hucreye GORE bagil bir garanti vermiyor. Isik havuzu hucre parlakligini 0.049-0.996 arasinda oynattigi icin ayni urun bir hucrede 3.45:1, komsusunda 1.10:1 okuyor. Yani sistem 'urun parlak olsun' diyor ama 'urun hucresinden su kadar farkli olsun' demiyor.

**Yapılacak.** games/bibo-market/scripts/main.gd: `_hero_pass()` fonksiyonuna hucre-farkindali bir adim ekle. Urun yerlestirilirken bulundugu hucrenin son albedo parlakligini oku (tile materyalinden), urunun band icindeki `t` degerini kontrast >= 4.5:1 saglayacak sekilde yukari/asagi it. Alternatif ve daha ucuz cozum: tahtanin parlaklik araligini asagida anlatildigi gibi daralt ki her hucre ayni referansi versin. Ek olarak addons/umuty_engine/scripts/value_scale.gd icine `VS.kontrast_garanti(urun_mat, hucre_mat, 4.5)` yardimcisi koy ve tek kapidan gecir.

#### D5. Urun boyutu hic normalize edilmiyor: hucre doluluk orani %41.5 ile %100 arasinda saciliyor

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** Izgara tabanli oyunlarda hucre, oyuncunun zihninde bir 'olcek birimi'dir. Ayni izgarada bazi ogeler hucreyi doldurup bazilari dortte birini kaplarsa oyuncu boyut farkini ANLAM sanir — 'buyuk olan daha degerli' diye okur. Boyut anlam tasimiyorsa sabit olmalidir; degisken boyut, bilgi tasimayan gurultudur ve amatorlugun en hizli okunan isaretidir.

**Dışarıdan kanıt.** Ticari birlestirme tahtalarinda (Merge Mansion 7x9 = 63 hucrelik garaj) her hucre bir oge tutar ve oge sanati hucre icinde tutarli bir cerceveye oturtulur; ikon uretim pratiginde ogeler bilinmeyen zeminlerde kullanilacagi icin ortak bir cerceve ve kontur disiplinine sokulur.

**Bizdeki sayı.** Olculen (720x1280 kare, hucre ~118x108 px): cicek 44x48 px = hucre genisliginin %41.5'i, alan doldurma %14.3 · portakal ~%47 · ziyafet tepsisi 1.2 dunya birimi = CELL 1.6'nin %75'i · GLB yiyecekler kutu (1.1,1.0,1.1) yani en fazla %69. Sacilma 2.4 KAT. Hedef: her urun hucre genisliginin %75 +-5'ini kaplasin, yukseklik hucre yuksekliginin %35'ini asmasin.

**Bizdeki durum.** IKI ayri kok sebep var. (1) main.gd:2262 `_fit_model()` olcegi `minf(box.x/a.size.x, minf(box.y/a.size.y, box.z/a.size.z))` ile seciyor — yani UC EKSENIN EN DARINA gore. Uzun-ince bir model Y ekseninden kisitlanip yatayda mikroskobik kaliyor. (2) Daha agiri: `_item_node()` yalnizca `chain == 0 and tier < FOOD_PATHS.size()` durumunda `_fit_model`'e ugruyor; `_make_feast`, `_make_flower`, `_make_craft` ile uretilen prosedurel urunler normalizasyonu TAMAMEN atliyor ve kendi sabit olculeriyle geliyor (`_make_flower` saksi yaricapi 0.24, `_make_feast` tepsi yaricapi 0.6 — arasinda 2.5 kat fark).

**Yapılacak.** main.gd: `_fit_model` icinde olcegi YATAY AYAK IZINE gore hesapla — `s = (CELL * 0.75) / maxf(a.size.x, a.size.z)` — sonra yukseklik icin ayri bir tavan uygula (`s = minf(s, max_h / a.size.y)`, max_h ~ 0.55). Ardindan `_item_node()`'un SONUNDA, hangi daldan gelirse gelsin, tum urunlere ortak bir `_normalize_boyut(n)` gecisi uygula: dugumun AABB'sini hesapla ve ayni %75 kuralina oturt. Boylece prosedurel urunler de kapsanir.

#### D6. QA kapisinin kor noktasi: kontrast yalnizca HUD metninde olculuyor, oyun alaninda hic olculmuyor

`etki: YÜKSEK` · `iş: orta` · `oyun: tum oyunlar (arac deposu geneli)`

**İlke.** Bir ekip yalnizca OLCTUGU seyde iyilesir. Olculmeyen bir nitelik, ne kadar cok konusulursa konusulsun, surekli geri kayar. Bu yuzden 'gorsel kalite' hedefi bir belge degil bir OLCUT ve bir kapi olmalidir; aksi halde her turda ayni sikayet geri gelir.

**Dışarıdan kanıt.** Deponun kendi gecmisi bunu kanitliyor: hud_backdrop.gd ve art_director.gd yorumlari, HUD kontrasti (1.0:1, 1.4:1, 1.9:1) ve kare histogrami (patlama, ton_araligi) icin AYRINTILI olcumler iceriyor ve o alanlar duzelmis. Ayni ozenin degmedigi tek alan oyun alani — ve gorsel sikayetin tamami tam orada.

**Bizdeki sayı.** tools/qa/standards.py: kontrast dongusu `for t in d["texts"]` uzerinde donuyor, yani yalnizca HUD etiket dikdortgenleri. Oyun alanindaki urun sayisi 9, olculen urun sayisi 0. art_director.gd ise KARE GENELI istatistik oluyor (parlaklik_std hedef 0.16+, doygunluk 0.28+, golge_orani 0.10+, patlama <0.08) — hicbiri yerel figur-zemin olcmuyor. Eklenmesi gereken olcut: her urun icin urun/hucre kontrasti >= 4.5:1 ve hucre-ici tahta araligi <= 1.6:1.

**Bizdeki durum.** Depoda tools/qa/silhouette.py, tools/qa/standards.py, tools/qa/look.py ve addons/umuty_engine/scripts/art_director.gd + value_scale.gd zaten var; task #5 'Sanat yonu: tasarim belirteci ve denetleyici' tamamlanmis isaretli. Buna ragmen bibo-market bu haliyle gecti. Cunku denetleyicilerin hicbiri 'urun bulundugu hucreden ayrilyor mu' sorusunu sormuyor. docs/qa/baselines/_thresholds.json ise tum oyunlar icin 0.01 piksel-fark esigi tutuyor — yani yalnizca REGRESYON yakaliyor, KALITE olcmuyor; mevcut kotu durum 'taban cizgi' olarak dondurulmus.

**Yapılacak.** tools/qa/ altina yeni bir `figur_zemin.py` ekle: probe'dan gelen hucre dikdortgenlerini (main.gd `_cell_pos` ile hesaplanabilir, kameraya projekte edilir) alsin; her hucre icin (a) merkez %60'lik urun bolgesinin medyan parlakligi ile (b) hucrenin dis halkasinin medyan parlakligini WCAG formuluyle karsilastirsin. Esik: >= 4.5:1 gecer, 3.0-4.5 uyari, <3.0 kalir. Ayrica bos hucrelerin kendi aralarindaki max/min oranini olcup <= 1.6:1 sinirini uygulasin. Bunu scripts/run_all_qa.py'ye ve release_gate.py'ye bagla ki yayin kapisinda dursun.

#### D7. Siparis diski: kap icerikten 5 kat buyuk, ustelik karedeki en parlak nesne

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** Bir gostergede kap ile icerik arasindaki boyut orani, dikkatin nereye gidecegini belirler. Kap icerikten buyukse goz kaba gider ve BILGI kaybolur. Siparis, oyuncunun her turda okumasi gereken tek kritik veridir; onu tasiyan disk degil, siparisin KENDISI one cikmalidir.

**Dışarıdan kanıt.** Ikon tasariminda kural: ikonlar kucuk boyutlarda bile aninda taninabilir olmali; basit sekiller, net semboller ve tutarli gorsel stil sarttir. Ayrica Material Design dokunma/okuma hedefi tabani 48x48 dp'dir ve gorsel oge daha kucukse cevresindeki dolgu ile 48 dp'ye tamamlanir — ama OKUNABILIRLIK icin gorsel ogenin kendisi buyumelidir.

**Bizdeki sayı.** Olculen: disk ~150 px capinda (75 dp), uzerindeki urun ~30 px (15 dp). Oran 5:1 kap lehine. Disk albedosu #FFF7E8 (luminance 0.94) — karedeki en parlak yuzeylerden biri, olculen bolge ortalamasi L=0.637, tahta ortalamasi L=0.376. Hedef: urun >= 48 dp (96 px), disk urunun en fazla 1.4 kati, disk parlakligi tahtanin en fazla 1.5 kati.

**Bizdeki durum.** main.gd `_spawn_customer()`: disk `dm.top_radius = 0.55 + 0.28 * (n_items - 1)`, materyal `#FFF7E8` duz beyaz; uzerindeki urunler `want.scale = Vector3(0.55, 0.55, 0.55)` ile YARIYA indiriliyor. Yani kap buyutulup icerik kucultulmus — tam ters. Ayrica -64 derece kamera acisinda yatay silindir bir ELIPS olarak projekte oluyor ve 'dusunce balonu' degil 'karakterin ustunde duran beyaz tabak' gibi okunuyor; kod yorumu bunu 'clearly ABOVE the head — a thought bubble' diye tarif ediyor ama kamera acisi bu niyeti bozuyor.

**Yapılacak.** main.gd `_spawn_customer()`: (1) `want.scale`'i 0.55'ten 1.0'a cikar. (2) Disk yaricapini `0.75 + 0.30 * (n_items - 1)` yapip albedoyu #FFF7E8'den ZEMIN bandina yakin yumusak bir tona cek (or. #E8D9B8) ve VS.apply(dmat, VS.Band.OYUN, 0.38) ile bandla. (3) Disk yerine dik duran bir balon kullan: `disc.rotation_degrees.x = 64.0` ile kamera duzlemine paralel cevir (billboard), boylece elips degil daire okunur ve icindeki urun tam boy gorunur. (4) Balonun altina kucuk bir ucgen kuyruk ekle ki hangi musteriye ait oldugu belli olsun.

#### D8. Ayni kusur bibo-tumble ve bibo-dash'te de var: kahraman ve toplanabilirler zemine karisiyor

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-tumble, bibo-dash`

**İlke.** Bir stüdyonun gorsel kalitesi en zayif oyunuyla olculur, en iyisiyle degil. Ayni figur-zemin hatasi uc oyunda birden tekrarliyorsa bu bir zevk farki degil, ortak bir SUREC eksigidir — ve surec duzeltilmeden tek tek oyun duzeltmek kalici olmaz.

**Dışarıdan kanıt.** Deponun kendi art_director.gd yorumu bunu zaten belgelemis: dort oyunun dordu de ayni dort hatayi yapmis (pozlama ayarsiz, notr guclu dolgu isigi, golge kapali, sis ya yok ya asiri) ve bibo-tumble icin 'patlama 0.928 - neredeyse tum kare beyaz' notu dusulmus. Yani ortak kok sebep bilinmis ama figur-zemin boyutu eklenmemis.

**Bizdeki sayı.** Olculen: bibo-tumble kosucunun govdesi / arka tepe 1.14:1 (acik gri govde ile 1.95:1) — 3:1 tabaninin altinda · bibo-dash uzaktaki toplanabilir corek / yol 1.00:1 — yani TAM OLARAK ayni parlaklik, gorunmez · bibo-dash kosucu govdesi / asfalt 4.44:1 (gecer) · bibo-bash oyuncu / meydan zemini 7.31:1 (gecer) · night-hunt 11.42:1 · okey-classic 8.87:1 · aurora-2048 13.37:1. Hedef: her oyunda kahraman ve toplanabilir >= 4.5:1.

**Bizdeki durum.** bibo-tumble'da kosucunun acik gri/beyaz govdesi, arka plandaki adacayi yesili tepe bandiyla neredeyse ayni parlaklikta; oyuncunun kendi karakterini takip etmesi zor. bibo-dash'te toplanacak cörekler yolun ufuk bolgesinde yolla ayni luminansa dusuyor — yani oyuncunun ONCEDEN gormesi gereken sey, gormesi gereken anda gorunmuyor; bu dogrudan oynanis adaletsizligi. Her iki oyunda da kahraman renkleri sahne isigina gore degil sabit secilmis.

**Yapılacak.** Her iki projede kahraman ve toplanabilir materyallerine kenar isigi (rim light) ve/veya ince koyu kontur ekle — addons/umuty_engine/scripts/stylize.gd zaten bir 'kenar isigi' yolu iceriyor (bibo-market `_hero_pass` bunu kullaniyor), ayni gecisi tumble kosucusuna ve dash toplanabilirlerine uygula. bibo-dash icin ayrica toplanabilirlere hafif emission ver (VS.Band.VURGU, dusuk enerji) ki ufukta bile ayrilsinlar. Sonra yukarida onerilen figur_zemin.py olcutunu bu iki oyunda da calistir.

#### D9. Tahtanin granit gurultu dokusu urun detayiyla ayni uzamsal frekansta — kamuflaj yapiyor

`etki: orta` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Kamuflajin calisma prensibi tam olarak budur: zemine, gizlenecek nesnenin detay frekansina yakin bir desen koymak. Zeminde yuksek frekansli benek varsa, kucuk urun detaylari (cicek sapi, meyve sapi, kontur) o benekten ayirt edilemez. Zemin dokusu her zaman urun detayindan DAHA DUSUK frekansta ve DAHA DUSUK kontrastta olmalidir.

**Dışarıdan kanıt.** Okunabilirlik odakli sanat yonetimi cerceveleri kisitlari uc baslikta topluyor: minimum ikon boyutu, odak noktasinda kontrast tabani ve AZAMI ARKA PLAN DETAY YOGUNLUGU. Ucuncusu tam olarak bu sorunu adlandiriyor. Ayni cerceve pratik test olarak 128 piksel genisliginde bir kucuk kopya alip siluetlerin cokup cokmedigine bakmayi oneriyor.

**Bizdeki sayı.** docs/qa/baselines/bibo-market__main.png buyutulmus kesitinde (mk_crate.png) hucre yuzeyinde piksel-seviyesi acik yesil benek yogunlugu gozle sayilabilir duzeyde; cicek sapi kalinligi yalnizca 2-3 px. Yani zemin beneği ile urun detayi ayni buyuklukte. Hedef: zemin doku kontrasti urun kontrastinin en fazla %25'i; doku olcegi urun detay olceginin en az 3 kati (yani benek degil genis dalga).

**Bizdeki durum.** main.gd `_build_board()` her hucreye `SURFACE.apply(mat, "granit", 1.9, 0.0)` uyguluyor. Kod yorumu gerekcesini 'duz renkli goz boyanmis karton gibi okuyordu' diye aciklıyor — gerekce hakli ama cozum yanlis olcekte secilmis: granit deseni ince ve yuksek frekansli. Ayrica ayni fonksiyonda `mat.roughness = lerpf(0.86, 0.52, havuz)` ile puruzluluk de hucreden hucreye degisiyor, bu da isik yakalamayi degistirip ek bir sahte kenar uretiyor.

**Yapılacak.** main.gd `_build_board()`: `SURFACE.apply(mat, "granit", 1.9, 0.0)` cagrisini ya tamamen kaldir ya da genligi 1.9'dan 0.5'e dusurup dokuyu daha genis olcekli bir desenle degistir (addons/umuty_engine/scripts/surface_kit.gd icinde 'cizik' gibi yonlu ve genis olan bir varyant tercih edilmeli, benekli 'granit' degil). `roughness` degisimini de daralt: `lerpf(0.80, 0.70, havuz)`. Tahta yuzeyi 'zengin' degil, SESSIZ olmali.

#### D10. Cevre proplari oyun alanina giriyor — tahta hucrelerinin uzerine tahta sandik binmis

`etki: orta` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Oyun alani kutsaldir. Oyuncunun etkilesecegi izgaranin uzerine, etkilesilemeyen dekoratif geometri girerse oyuncu once 'bu da bir oge mi' diye tereddut eder, sonra 'oyun bozuk' diye karar verir. Etkilesilebilir ile dekoratif arasindaki sinir GORSEL olarak mutlak olmalidir.

**Dışarıdan kanıt.** Arayuz/oynanis ayrimi pratiginde temel beklenti: oyuncu bir eylemin sonucunu her zaman anlamalidir ve etkilesilebilir ogeler ayirt edilebilir renk ve sekillerle taninabilir olmalidir. Tiklanamayan bir nesne tiklanabilir gibi duruyorsa bu dogrudan bir kullanilabilirlik hatasidir.

**Bizdeki sayı.** Olculen: sol alttaki ahsap sandik geometrisi (2,0) ve (3,0)/(4,0) hucrelerinin uzerine tasiyor; sag altta ikinci bir sandik (4,4) hucresinin kenarini yiyor. Tahta z araligi kodda [-3.2, +3.2] (SIZE 5 x CELL 1.6) olarak belgelenmis. Hedef: tahta AABB'sinin cevresinde her yonde en az 0.6 dunya birimi (yaklasik 45 px) tamamen bos guvenli bant.

**Bizdeki durum.** main.gd icinde dekor yerlestirme dongusu (satir ~754 civari) `n.position = Vector3(float(y[1]), 0.0, float(y[2]))` ile veri tablosundan konum aliyor ve tahta sinirini kontrol etmiyor. Kodda 'Tahta z araliği [-3.2,+3.2]. Bos kalan serit: z > +4' diye bir yorum var (satir 705) — yani kural BILINIYOR ama uygulanmiyor; bazi proplar o araligin icine dusuyor.

**Yapılacak.** main.gd: dekor yerlestirme dongusune bir dislama testi ekle. Tahta guvenli dikdortgenini sabit yap (`const BOARD_SAFE := 3.2 + 0.6`) ve her prop icin `if absf(pos.x) < BOARD_SAFE and absf(pos.z) < BOARD_SAFE: continue` ile atla; ayrica propun kendi AABB yaricapini da hesaba kat. Bunu tests/ altina bir birim testi olarak da yaz ki gelecekte eklenen proplar sessizce tahtaya girmesin.

#### D11. Aksiyon dugmeleri 42 dp yuksekliginde — Material tabani 48 dp'nin altinda

`etki: orta` · `iş: küçük` · `oyun: bibo-market (kontrol eklendiginde tum oyunlar)`

**İlke.** Dokunma hedefi parmak genisligiyle sinirlidir, ekran cozunurluguyle degil. Fiziksel olarak yaklasik 9 mm'nin altina inen hedeflerde isabetsizlik hizla artar; isabetsizlik ise oyuncu tarafindan 'oyun tepki vermiyor' diye okunur, yani oynanis hatasi sanilir. Bu, gorsel kalitenin dogrudan hissedilen bir parcasidir.

**Dışarıdan kanıt.** Material Design: dokunma hedefleri en az 48x48 dp olmali; bu, ekran boyutundan bagimsiz olarak yaklasik 9 mm fiziksel boyuta karsilik gelir. Hedefler arasinda en az 8 dp bosluk onerilir. Govde metni icin taban 14 sp.

**Bizdeki sayı.** Olculen: project.godot viewport 720x1280, stretch canvas_items — tipik bir 1080x2400 telefonda 720 px = 360 dp, yani 1 dp = 2 px. Dugme `custom_minimum_size = Vector2(180.0, 84.0)` -> 90x42 dp. Spawn dugmesi 220x84 -> 110x42 dp. Gun-sonu panelindeki 'YENI GUN' dugmesi 200x70 -> 100x35 dp. Ucu de 48 dp tabaninin ALTINDA (sirasiyla %88 ve %73). Ayrica `_score` etiketi font_size 30 -> 15 dp, 14 sp tabanina sinirda.

**Bizdeki durum.** systems/hud_market.gd: `_action_btn()` icinde `b.custom_minimum_size = Vector2(180.0, 84.0)` sabit; spawn dugmesi ayrica `Vector2(220.0, 84.0)`; `next` dugmesi `Vector2(200.0, 70.0)`. Ilginc olan: tools/qa/standards.py'de bir 'touch' kontrolu VAR ama o yalnizca hedeflerin BIRBIRINI ORTMESINI olcuyor (`lost > 0.25`), MUTLAK BOYUT tabanini kontrol etmiyor.

**Yapılacak.** systems/hud_market.gd: tum dugme yuksekliklerini 84 -> 104 px (52 dp) yap, `next` dugmesini 70 -> 104 px'e cikar. Genislikleri oranli buyut (180->200, 220->240). Dugmeler arasi bosluk en az 16 px (8 dp) olsun — su an `_sell_btn` x=40, spawn x=250, album x=500 ile yeterli. Ayrica tools/qa/standards.py'ye mutlak boyut kontrolu ekle: her dokunma hedefi icin `min(w,h) >= 96 px (48 dp)` esigi; bu kontrol tum oyunlari birden tarayacagi icin diger yedi oyundaki ayni hatayi da yakalar.

#### D12. Tahta doluluğu %36 — tahta zengin degil bos okunuyor

`etki: orta` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Bolluk hissi bir kaynak hissidir. Birlestirme oyunlarinin cekiciligi 'elimde malzeme var, oynayacak hamlem var' duygusundan gelir; seyrek bir tahta bunun tersini soyler ve oyuncu daha ilk saniyede 'burada yapacak bir sey yok' sonucuna varir. Bu, onceki turda bulunan 'her an yakinda bir hedef vardir' ilkesinin gorsel karsiligidir: hedefin GORUNUR olmasi gerekir.

**Dışarıdan kanıt.** Merge Mansion'in ana tahtasi 7x9 = 63 alan ve her alan bir oge tutar; oyuncular pratikte tahtayi dolu tutar ve alan yonetimi oyunun kendisidir. Ticari birlestirme tahtalarinda bos alan bir kaynak kisitidir, varsayilan durum degil.

**Bizdeki sayı.** Olculen: acilis tahtasinda 9 oge / 25 hucre = %36 doluluk (kod: `for i in 6: spawn_new()` + generator + planter + kiln = 9). Rakip birlestirme tahtalarinda tipik oynanis doluluğu %60-90. Hedef: acilis %60-65 (25 hucrede 15-16 oge), tavan %85 (kalan bosluk hamle alani olarak korunur).

**Bizdeki durum.** main.gd `_ready()` icinde acilis tahtasi `for i in 6: spawn_new()` ile yalnizca 6 rastgele oge koyuyor; yorumda gerekce 'a few starters so the first merge is 5 seconds away' diye yazili. Niyet dogru (ilk birlestirme hizli olsun) ama sayi cok dusuk secilmis: 6 rastgele oge 3 zincire ve 6 kademeye dagildigi icin ESLESEN cift bulunma olasiligi da dusuk — hem bos gorunuyor hem de ilk birlestirme garanti degil.

**Yapılacak.** main.gd `_ready()`: acilis oge sayisini 6'dan 15'e cikar VE dagilimi rastgele birakma — en az 3 GARANTI cift olacak sekilde tohumla (or. once 3 cift ayni chain+tier olarak yerlestir, kalan 9'u rastgele dagit). Bu hem doluluğu %36'dan %60'a cikarir hem de ilk birlestirmeyi garanti eder. Tahta 5x5 kaldigi surece bu ust sinir dar; orta vadede SIZE'i 6'ya cikarmak (36 hucre) daha fazla alan verir ama once doluluk oranini duzelt.

#### D13. Siluet testi: urunler tek renkli golgeye indirgendiginde birbirinden ayirt edilemiyor

`etki: orta` · `iş: orta` · `oyun: bibo-market`

**İlke.** Siluet, taninmanin ilk ve en dayanikli kanalidir; renk ve detay kaybolsa bile silueti guclu bir nesne taninir. Bir izgarada oyuncunun yapmasi gereken sey 'ayniyi bul'dur — bu gorev tamamen siluet karsilastirmasina dayanir. Siluetler benzese oyuncu her seferinde YAKINDAN bakmak zorunda kalir ve oyun yorucu hissettirir.

**Dışarıdan kanıt.** Karakter/nesne sanatinda standart test: nesneyi tamamen siyaha boyayip kucultmek; taniniyorsa siluet iyidir. Sekil dili kucuk boyutta belirsizse durup duzeltmek gerekir. Deponun kendi tools/qa/silhouette.py dosyasi bu testi zaten tarif ediyor ('tamamen siyaha boyayip kucultun').

**Bizdeki sayı.** Olculen siluet tanimlayicilari (en-boy orani ve kutu doluluğu): yumurta 1.08 / %42 · saksi 1.09 / %99 · zanaat sandigi 1.13 / %98 · portakal 1.13 / %99. Yani dort ayri urunun UCUNUN en-boy orani 1.08-1.13 arasinda ve kutu doluluğu %98-99 — siluet olarak hepsi ayni daire/kare. Hedef: ayni tahtada bulunabilecek urunler arasinda en-boy orani farki >= 0.25 veya kutu doluluğu farki >= %20.

**Bizdeki durum.** Urunlerin cogu prosedurel olarak silindir + kure + tor kombinasyonundan uretiliyor (`_make_feast` silindir tepsi + 4 kure + silindir tepe; `_make_craft` kure/silindir/kutu; `_make_flower` silindir saksi + silindir sap + kureler). Tabani ve genel kutlesi hep dairesel oldugu icin tepeden bakan -64 derece kamerada hepsi DAIRE olarak projekte oluyor. tools/qa/silhouette.py depoda var ama bu urunlere uygulanmamis; kare geneli maskesi uzerinde calisiyor, hucre bazinda degil.

**Yapılacak.** main.gd urun fabrikasinda her zincire (chain) ayri bir TABAN SEKLI ata: chain 0 (yiyecek) = daire, chain 1 (cicek) = yildiz/cok kollu, chain 2 (zanaat) = kare/altigen. `_make_craft` icin `BoxMesh` tabani zorunlu kil, `_make_flower` icin petal sayisini artirip disa tasir (yildiz silueti). Ardindan tools/qa/silhouette.py'yi hucre kirpiklari uzerinde calistiracak sekilde genislet ve ayni tahtadaki urunlerin siluet tanimlayicilarinin ayrildigini otomatik dogrula.

#### D14. Urunlerin altinda parlak sari dikdortgen artefakti ve kademe gostergesi eksikligi

`etki: orta` · `iş: orta` · `oyun: bibo-market`

**İlke.** Hicbir aciklamasi olmayan gorsel oge, oyuncu tarafindan HATA olarak okunur; ve tek bir gorunur hata butun urunun kalitesine dair yargiyi belirler. Ayrica birlestirme oyunlarinda 'kademe' oyuncunun tek karar degiskenidir; kademe gorunur degilse oyuncu karar veremez, sadece rastgele dokunur.

**Dışarıdan kanıt.** Mağaza vitrinlerinde kullanicilar ilk saniyede gorsele gore yargi olusturuyor ve yaklasik %60'i 5-7 saniyede yukleme karari veriyor; kullanicilarin %67'si indirme kararini oncelikle gorsel ogelere dayandiriyor. Yani tek bir gorunur artefakt dogrudan donusum kaybidir. Ikon/oge tasariminda ise kademe/durum bilgisinin metin yerine gorsel olarak okunmasi hedeflenir.

**Bizdeki sayı.** Olculen: yumurta ve sari sandik urunlerinin tabaninda ~40x18 px, sert kenarli, ekran-hizali parlak sari-yesil dikdortgen var (bkz. buyutulmus kesit). Perspektife uymuyor, yani 3B yuzey degil. Kademe gostergesi: 9 urunun 0'inda kademe rakami/rozeti yok. Hedef: 0 aciklanamayan artefakt; her urunde okunabilir kademe gostergesi (>= 24 dp cap).

**Bizdeki durum.** Iki ayri sorun. (1) Artefakt: `_contact_shadow()` koyu kahverengi (0.10,0.06,0.03,0.55) bir quad ciziyor — sari DEGIL, yani kaynak bu degil. Guclu hipotez: `_fit_model()` modelin TAMAMINI ornekliyor ama AABB'yi yalnizca `_first_mesh()` ile bulunan ILK mesh'ten aliyor; GLB icindeki ikincil alt-mesh'ler (etiket/fiyat kartı gibi) olceklenmeden kaliyor ve `_hero_pass()` TUM mesh'leri KAHRAMAN bandina tasidigi icin parlak sariya boyaniyor. (2) Kademe: kod kademe farkini yalnizca `_hero_pass` icindeki `t = 0.52 + tier * 0.048` parlaklik farkiyla anlatiyor — yani T1 ile T2 arasinda sadece %4.8 parlaklik farki var, gozle ayirt edilemez.

**Yapılacak.** (1) main.gd `_fit_model()`: AABB'yi ilk mesh'ten degil TUM alt mesh'lerin birlesiminden hesapla (`_all_meshes(n)` zaten var, onu kullan ve AABB'leri `merge()` ile birlestir); boylece tum parcalar birlikte olceklenir. Ayrica `_hero_pass` icinde cok kucuk yuzey alanli mesh'leri (esik: AABB hacmi ana mesh'in %5'inden kucuk) band gecisinden HARIC tut. (2) Kademe icin urune bir rozet ekle: `_item_node()` sonunda kamera duzlemine bakan kucuk bir Sprite3D/Label3D ile kademe rakami (T1..T10) yaz, VS.Band.VURGU ile bandla, boyut >= 48 px (24 dp). Kademe farkini ayrica siluet ve renkle destekle, sadece parlaklikla degil.

#### D15. Karakter sanati oyunun geri kalaniyla ayni dilde degil ve dik kamera yuzleri yok ediyor

`etki: orta` · `iş: büyük` · `oyun: bibo-market (ayni insan modelleri bibo-bash ve bibo-tumble'da da kullaniliyor)`

**İlke.** Uslup tutarliligi, tek tek varliklarin kalitesinden daha guclu bir kalite sinyalidir. Farkli soyutlama seviyelerinden gelen varliklar (detayli insan modeli + iri hatli oyuncak yiyecek) yan yana durunca beyin bunu 'stok varlik toplanmis' diye okur. Ayrica karakterin ISLEVI duygu tasimaktir; dik tepeden bakan bir kamerada yuz gorunmezse karakter bir renk lekesine iner ve tasidigi tum duygu kaybolur.

**Dışarıdan kanıt.** Dusuk poligonlu uslubun mobilde tercih edilme sebebi okunabilirlik, olceklenebilirlik ve ayirt edici kimliktir — ama bu ancak uslup BILINCLI olarak butune dokundugunda gecerlidir. Kamera secimi uretim kararlarinin cogunu belirler: sabit mobil goruste ortam oyuncunun gercekten gordugu seye gore insa edilir; okunabilir yerlesim ve net nesne hiyerarsisi buna baglidir.

**Bizdeki sayı.** Olculen: kamera `rotation_degrees.x = -64` — yani yataydan 64 derece asagi. Dik duran bir govde ekranda cos(64) = 0.44 carpaniyla kisaliyor; yuz duzlemi kamera eksenine 26 derece kaliyor, pratikte yalnizca sac ve omuz ustu gorunuyor. Karakter ekran yuksekligi ~95 px = 1280'in %7.4'u. Hedef: karakter yuzu okunacaksa kamera egimi <= 45 derece, ya da karakterler kamera duzlemine dogru 20-25 derece one egilmeli; karakter ekran payi >= %12.

**Bizdeki durum.** main.gd `USE_HUMAN := true` ile HUMAN_RIG uzerinden 'character-a'..'character-k' arasi 11 hazir insan modeli kullaniliyor (musteriler 1.50, dukkanci 1.60 olcek) ve bunlar takim elbise, kask, ceket gibi detayli kiyafetlere sahip gercekci oranli figurler. Ayni sahnedeki yiyecek/cicek urunleri ise iri hatli, birkac primitiften olusan oyuncak uslubunda. Ustelik figurler yuruyus pozunda donmus gorunuyor (bir bacak havada) — sirada BEKLEYEN musteri icin yanlis poz. Kod yorumlarinda olcek defalarca buyutulmus (0.8 -> 1.50) ama uslup uyumu hic ele alinmamis.

**Yapılacak.** Iki secenekten birini sec ve tutarli uygula. (A) Ucuz yol: mevcut insan modellerini koru ama `_hero_pass` benzeri bir 'karakter gecisi' yaz — kiyafet detayini duz renklere indir (albedo'yu 3-4 renge kuantala), kontur/kenar isigi ekle, ve kamerayi -64'ten -52 dereceye getirip yuzleri goster. (B) Dogru yol: karakterleri de urunlerle ayni primitif dilinde prosedurel uret (bibo_rig.gd zaten boyle bir yapi iceriyor; `USE_HUMAN := false` yolu CharacterRig'e dusuyor) ve 11 hazir modeli birak. Her iki durumda da bekleme pozunu yuruyusten AYAKTA DURMA + sabirsiz sallanma animasyonuna cevir (`_canlandir` cagrisi zaten var, klip yanlis).

<details><summary>Kaynaklar (32)</summary>

- <https://www.w3.org/WAI/WCAG21/Understanding/non-text-contrast.html>
- <https://www.w3.org/WAI/WCAG21/Techniques/general/G207>
- <https://dequeuniversity.com/resources/wcag2.1/1.4.11-non-text-contrast>
- <https://www.thewcag.com/criteria/1.4.11>
- <https://support.google.com/accessibility/android/answer/7101858?hl=en>
- <https://m1.material.io/usability/accessibility.html>
- <https://blog.logrocket.com/ux-design/all-accessible-touch-target-sizes/>
- <https://theappbusiness.github.io/accessibility-guidelines/guidelines/2.6.1.html>
- <https://medium.com/@ekinmelissezer/game-analysis-for-royal-match-and-toon-blast-9c4bff8ef48b>
- <https://www.dreamgames.com/games/royal-match>
- <https://merge-mansion.fandom.com/wiki/Game_Mechanics>
- <https://support.traveltowngame.com/hc/en-us/articles/4833664499090-The-Merge-Board>
- <https://www.deconstructoroffun.com/blog/2024/8/19/finding-genre-success-the-case-of-gossip-harbor>
- <https://naavik.co/digest/gossip-harbors-meteoric-rise-in-merge/>
- <https://naavik.co/digest/why-travel-town-is-dominating-mobile-merge/>
- <https://www.blog.udonis.co/mobile-marketing/mobile-games/gossip-harbor>
- <https://nastyrodent.com/color-theory-for-game-art/>
- <https://www.wayline.io/blog/limited-color-palettes-game-art>
- <https://www.nextmars.com/post/nextmars-readability-first-art-direction-2d-game-art-outsourcing-20260416-1512>
- <https://salivity.github.io/game-development/article/importance-of-character-silhouettes-in-game-design>
- <https://80.lv/articles/studying-character-art-silhouette-and-contrast>
- <https://rocketbrush.com/blog/shape-language-in-game-character-design-how-to-make-characters-readable-and-consistent>
- <https://rocketbrush.com/blog/low-poly-art-in-games>
- <https://www.openxcell.com/blog/low-poly-game-art-trends-exemplary-games/>
- <https://pixune.com/blog/game-ui-design/>
- <https://www.wayline.io/blog/game-ui-ux-design-best-practices-and-examples>
- <https://procreator.design/blog/best-practices-for-game-ui-design/>
- <https://retrostylegames.com/portfolio/mergerium-2d-game-icons-ui-ux/>
- <https://medium.com/@tatiananaji/how-to-create-game-icons-and-bundles-from-scratch-or-based-on-3d-model-48050dedba0f>
- <https://screenhance.com/blog/state-of-app-store-screenshots-2026>
- <https://asomobile.net/en/blog/screenshots-for-app-store-and-google-play-in-2025-a-complete-guide/>
- <https://appfollow.io/blog/aso-screenshots-best-practices>

</details>

---

## E. TÜR DERİNLİĞİ — BİRLEŞTİRME

*bibo-market türün neresinde duruyor?*

### Özet

bibo-market'in yapısı doğru, fiziği yanlış: üç zincir, otuz ürün, üç jeneratör, sipariş, hikâye, albüm ve tadilat var — ama oyuncunun elindeki tek fiil "iki komşu hücreye dokunmak" ve ürünü TAŞIYAMIYOR. Tür liderlerinin (Merge Mansion, Gossip Harbor, Travel Town, Seaside Escape) hepsi "aynı iki eşyayı tahtanın herhangi bir yerinden sürükleyip üst üste bırakma" üzerine kurulu; bizde main.gd:1236'daki `_adjacent()` Manhattan mesafesi 1 şartı, 25 hücrede olası 300 çiftin yalnız 40'ını (%13,3) yasal kılıyor ve boş hücreye dokunmak seçimi iptal ettiği için oyuncu tahtayı hiç düzenleyemiyor. Bunun somut ve ölümcül sonucu şu: `_gen_target()` üreticinin komşu boş hücrelerini indeks sırasıyla doldurduğu için sandık (hücre 12) ardışık iki ürününü 11 ve 13'e, saksı (7) 2 ve 6'ya, fırın (17) 16 ve 18'e bırakıyor — bu çiftlerin hiçbiri birbirine komşu değil, yani her üç jeneratör de KURAL GEREĞİ birleşemeyen ürün üretiyor. Açılışta da tahta 6 rastgele T0 ile kuruluyor; beklenen aynı-zincir-komşu çift sayısı 40 × (6/25) × (5/24) × ⅓ = 0,67, yani her iki yeni oyuncudan yaklaşık biri (%49) oyunu SIFIR yasal hamleyle açıyor — üstelik oyunda hiçbir öğretici, ipucu veya işaretçi yok (locale ve scripts taramasında tek satır yok). Ekonomi de kilitli: sandık günde 6 şarj verir ve YALNIZ gıda üretir, oysa müşteri talebi üç zincire eşit dağılmış, dolayısıyla talebin ⅔'ü ücretsiz arzla karşılanamıyor; çiçek yalnız 45 saniyede bir damlıyor ve bu sayaç `_physics_process` içinde olduğu için uygulama kapalıyken durur, SaveBus'ta hiç zaman damgası yok — yani "yarın enerjim dolmuş olur" çekişi hiç kurulmamış. Görsel tarafta tahtanın kendisi oyun durumundan daha güçlü sinyal veriyor: kareden ölçtüm, 25 hücrenin parlaklığı 0,047 ile 0,529 arasında geziyor (11,3× fark, std sapma 0,126) ve ortadaki aydınlık hücrede portakalın kontrastı 1,88:1'e düşüyor — grafik nesneler için asgari 3:1 eşiğinin altında; oyuncunun gözü ürünü değil ışığı görüyor. Kısacası eksik olan "juice" değil, birleştirme fiiliyle arz-talep matematiği: taşıma serbest bırakılır, jeneratör çıktısı eşleşecek şekilde konumlandırılır, arz talebe bağlanır ve tahta büyütülürse mevcut içeriğin tamamı ilk kez erişilebilir hâle gelir.

### Bulgular (17) — etkiye göre sıralı

#### E1. Üç jeneratör de kural gereği birleşemeyen ürün üretiyor — kanıtlanabilir kilit

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Oyuncunun bir sistemi anlamasının yolu "aynı şeyi iki kez yapınca ne oluyor" denemesidir. Jeneratöre iki kez basıp iki özdeş ürün çıkarmak, öğrenmenin en doğal ilk adımıdır. O iki ürün birleşemiyorsa oyuncu kuralı değil kendini suçlar, üç-dört denemeden sonra oyunun bozuk olduğuna karar verir. Bu, "eğlence unsuru yok" şikâyetinin doğrudan kaynağıdır.

**Dışarıdan kanıt.** Travel Town'da enerjisiz jeneratörler "spawn items in adjacent cells" ve o hücrelerdeki eşyalar birbirleriyle serbestçe birleşir çünkü mesafe kısıtı yoktur. Merge Mansion'da üretici bir üst seviyeye çıkınca "şarj başına 2 fazla eşya" verir — yani tasarım açıkça "aynı anda birden çok özdeş ürün elde et" üzerine kurulu.

**Bizdeki sayı.** Sandık hücre 12'de. `_gen_target()` komşu boş hücreleri indeks sırasıyla tarar; 7 ve 17 saksı ile fırına gittiği için sırayla 11 ve 13'e düşer. |11−13| Manhattan mesafesi = 2 → birleşemez. Saksı (7) → 2 ve 6: mesafe 2. Fırın (17) → 16 ve 18: mesafe 2. Üç jeneratörün de ilk iki çıktısı arasındaki yasal birleştirme sayısı: 0.

**Bizdeki durum.** main.gd:1805 `_gen_target(from_cell)` — önce `_adjacent(from_cell,i)` olan ilk boş hücreyi, o da yoksa tahtadaki ilk boş hücreyi döndürüyor. Bir jeneratörün ortogonal komşuları (yukarı/aşağı/sol/sağ) matematiksel olarak birbirine ASLA komşu olamaz (aralarındaki Manhattan mesafesi her zaman 2'dir). Yani bu yerleştirme kuralı ile `_adjacent()` birleştirme kuralı birbiriyle çelişiyor.

**Yapılacak.** Kısa vadede (sürükleme gelmeden önce bile uygulanabilir, tek fonksiyon): main.gd `_gen_target()` yeniden yazılsın — hedef hücre seçilirken önce "tahtada bu zincirde bu kademede zaten bir ürün var mı" diye bakılsın; varsa ONA KOMŞU boş hücre seçilsin. Yoksa jeneratöre komşu boş hücre seçilsin. Böylece her üretim anında en az bir yasal hamle garanti edilir. Uzun vadede madde 1 (sürükleme) bu yamayı gereksiz kılar ama kural yine de "yeni ürün eşleşebileceği yere düşsün" olarak kalmalı — Travel Town'un enerjisiz jeneratörleri de tam bunu yapıyor.

#### E2. İlk oturum yaklaşık %49 ihtimalle sıfır hamleyle açılıyor ve tek satır öğretici yok

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Oturum 1 → oturum 2 dönüşümü D1'in doğrudan öncü göstergesidir. Oyuncu ilk ekranda "ne yapacağımı anladım ve işe yaradı" hissini yaşamazsa geri dönmez. Merge türünde bu his tek bir şeyle gelir: ilk birleşme. İlk birleşme şansa bırakılamaz, garantilenir.

**Dışarıdan kanıt.** 2026 onboarding ölçütü: çekirdek oynanışa 60 saniye içinde girilmeli, "bu eğlenceli" anı 90 saniyeyi geçerse oyuncuların kayda değer kısmı ikinci oturuma dönmüyor; ilk tur en fazla iki adım olmalı. Bulmaca türünde D1 %31,85 / D7 %12,18; optimize edilmiş onboarding tek başına elde tutmayı %50'ye kadar artırabiliyor, erken başarı + eşleşen D1 bildirimi kombinasyonu D1'e 5-10 puan ekliyor.

**Bizdeki sayı.** Açılışta 6 adet T0, rastgele hücre ve rastgele zincir. Beklenen aynı-zincir-ortogonal-komşu çift = 40 × (6/25) × (5/24) × (1/3) = 0,667. Poisson yaklaşımıyla P(en az bir yasal hamle) = 1 − e^(−0,667) ≈ %51 → oyunların ≈%49'u sıfır hamleyle açılıyor.

**Bizdeki durum.** main.gd:265 `for i in 6: spawn_new()` ve main.gd:1198 `spawn_new()` → `spawn_at(rastgele boş hücre, 0, randi()%3)`. Koddaki yorum "ilk birleşme 5 saniye uzakta" diyor ama zincir de hücre de rastgele olduğu için matematik bunu doğrulamıyor. Ayrıca scripts/ ve locale/ taramasında `tutorial`, `ipucu`, `hint`, işaretçi, el animasyonu — hiçbiri yok. Oyuncu menüden çıkınca hiçbir yönlendirme almadan bu tahtayla baş başa kalıyor.

**Yapılacak.** main.gd `_ready()` içindeki açılış dizilişi determinist yapılsın: rastgele 6 yerine, elle yerleştirilmiş bir başlangıç düzeni kurulsun — en az 3 hazır çift (aynı zincir, aynı kademe, yan yana) ve bunlardan biri sandığın hemen yanında. Ek olarak `HudMarket`e iki adımlık bir ilk-tur eklensin: (1) yanıp sönen halka + parmak ikonu ilk çifti gösterir, birleşince kaybolur; (2) ikinci adım ilk müşteriyi işaret eder, servis edilince kaybolur. Toplam iki adım, hiçbir metin duvarı yok.

#### E3. Sandık yalnız gıda üretiyor ama talep üç zincire eşit dağılmış — arz ile talep bağlı değil

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Merge ekonomisinde arz ve talep aynı düğümden geçer: sipariş belirli bir üreticinin zincirini işaret eder, oyuncu o üreticiye basar. Bu bağ koparsa oyuncu "ne yapmam gerektiğini biliyorum ama yapamıyorum" durumuna düşer — bu, oyun tasarımında en hızlı bırakma sebebidir çünkü çabanın karşılığı yoktur.

**Dışarıdan kanıt.** Travel Town'da her zaman 4 aktif sipariş var: 3'ü coin ödüllü, 1'i alet kutusu ödüllü; zorluk dağılımı 1 zor/büyük ödül + 1 tek oturumda biten çok kolay + 2 orta. Her siparişin karşılığı olan üretici tahtada mevcut. Gossip Harbor mutfak panosunda "jeneratörleri açarsın, tıklayınca farklı eşya üretirler, onları birleştirip siparişleri tamamlarsın" — üretici–sipariş eşleşmesi birebir.

**Bizdeki sayı.** Sandık: main.gd:1858 `spawn_at(target, 0)` → chain varsayılan 0 (GIDA). Günlük 6 şarjın %100'ü tek zincire gidiyor. Müşteri talebi: main.gd:2069 `"chain": randi() % 3` → her zincir %33,3. Ücretsiz arzın karşılayabildiği talep oranı: %33. Talebin %67'si ya 45 saniyelik saksıya ya 8 coinlik fırına bağlı.

**Bizdeki durum.** Üç ayrı ritim var ama üçü de talepten bağımsız: sandık gün başına 6 (gıda), saksı en fazla 3 + 45 sn yenilenme (çiçek), fırın parça başına 8 coin (zanaat). Gün 1'de oyuncunun coini 0 (SaveBus varsayılanı `total_coins: 0`), ilk servis (tier+1)×15 ödüyor. Yani zanaat siparişi gelen bir oyuncu, zanaat üretmek için önce coin, coin için önce servis, servis için önce zanaat gerektiren kapalı bir döngüye giriyor; tek çıkış elindeki ürünü 5 coine satmak — yani ilerlemeyi yakmak.

**Yapılacak.** main.gd — (a) Müşteri zinciri artık serbest rastgele olmasın: `_spawn_customer` içinde talep, o an tahtada üreticisi ERİŞİLEBİLİR olan zincirlerden seçilsin (fırın için coin yeterliyse zanaat havuza girsin, değilse girmesin). (b) Sandık tek zincire kilitlenmesin: şarj harcanırken hangi zincirin üretileceği, açık siparişlere bakılarak seçilsin ("talep neyse sandık onu verir"). (c) Gün 1'e 30-40 başlangıç coini konsun ki fırın ilk günden canlı olsun. (d) `KILN_COST` 8 sabit yerine kademeye göre ölçeklensin ama T0 maliyeti ilk üç günde 4'e düşürülsün.

#### E4. Sürükle-bırak yok, komşuluk şartı var — türün temel fiili bizde kapalı

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** Merge türünün dinlendirici olmasının sebebi, oyuncudan UZAMSAL beceri değil KATEGORİK karar istemesidir: "hangi zinciri ilerleteyim, neyi saklayayım, neyi satayım". Konum kısıtı eklendiği anda tür match-3'e kayar ama match-3'ün kaydırma/yerçekimi gibi telafi mekanizmaları olmadığı için ortaya ne dinlendirici ne meydan okuyan, sadece keyfi bir kilit çıkar. Puzzle oyuncusunun %84'ü rahatlama arıyor; keyfi kilit tam tersini üretiyor.

**Dışarıdan kanıt.** Gossip Harbor: "drag two identical items together to create a higher-level item" — konumdan bağımsız. Merge Mansion: "dragging items and dropping them on similar objects". Seaside Escape: "drag and drop identical items". Merge Dragons: üç aynı eşyayı sürükleyip bir araya getirme. Dört liderin dördünde de mesafe şartı yok; adjacency kuralı yalnız "merge & match" adı verilen ayrı bir alt türde var.

**Bizdeki sayı.** 5x5 tahtada toplam eşya çifti C(25,2)=300; ortogonal komşu çift 2×5×4=40. Yasal birleştirme uzayı = %13,3. Türde bu oran %100.

**Bizdeki durum.** main.gd:1236 `_adjacent()` → `absi(ax-bx)+absi(az-bz)==1`. main.gd:2237 `_unhandled_input` yalnız `InputEventScreenTouch.pressed` ve `InputEventMouseButton.pressed` işliyor; `InputEventScreenDrag` kodda hiç geçmiyor (grep: 0 sonuç). main.gd:1213 `tap_cell` — boş hücreye dokunmak `_select(-1)` yapıyor, yani "seçili ürünü boş hücreye taşı" diye bir yol YOK. İki özdeş ürün çapraz duruyorsa ömür boyu birleşemez; tek çıkış onlardan birini SATMAK, yani ilerlemeyi yok etmek.

**Yapılacak.** games/bibo-market/scripts/main.gd — (a) `_unhandled_input` içine `InputEventScreenDrag`/`InputEventMouseMotion` ile sürükleme durumu ekle: basılı tutulan ürün kameraya paralel düzlemde parmağı takip etsin, bırakıldığı hücre hesaplansın. (b) `_adjacent()` şartını `tap_cell` içindeki birleştirme dalından tamamen kaldır — aynı zincir + aynı kademe yeterli olsun. (c) Bırakılan hücre boşsa TAŞIMA olsun (grid[from]=null, grid[to]=eşya), doluysa ve eşleşiyorsa birleşme olsun, doluysa ve eşleşmiyorsa yerine geri dönsün. (d) Dokunmatik için sürüklemeye 8 piksel eşik koy ki tek dokunuş hâlâ seçim/servis olarak çalışsın.

#### E5. Zamanlayıcı çevrimdışı işlemiyor, kaydedilmiyor bile — "yarın gel" kancası hiç kurulmamış

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** Enerjinin oyuncuyu geri getirmesinin sebebi oyunu kısıtlaması değil, oyuncu YOKKEN çalışmasıdır. Kapalı uygulamada dolan bir bar, telefonu her eline aldığında "orada beni bekleyen bir şey var" duygusu üretir. Sayaç yalnızca oyun açıkken işliyorsa hiçbir şey beklemiyordur; sadece bekleme vardır.

**Dışarıdan kanıt.** Merge Mansion, Gossip Harbor, Travel Town ve Seaside Escape'in dördünde de aynı sayı: 100 tavan, 2 dakikada 1 enerji, boştan doluya 3 saat 20 dakika. Travel Town wiki'si açıkça yazıyor: "Regeneration continues whether you're playing or not, up until you hit your maximum" — ve bar dolduğunda yenilenme durur, yani oyuncu tam dolmadan gelmeye teşvik edilir. Merge Mansion ayrıca 5/10/20 dakikalık "Sınırsız Enerji" balonları veriyor; küçükleri birleştirilerek 20 dakikaya çıkarılabiliyor.

**Bizdeki sayı.** Tür: 1 enerji / 2 dakika, tavan 100, tam dolum 200 dakika. Bizde: `PLANTER_REGEN := 45.0` saniye, tavan `PLANTER_MAX := 3` → tam dolum 135 saniye ama YALNIZ uygulama açıkken. Sandık: 6 şarj, yenilenme yok — `next_day()` çağrılınca sıfırlanıyor.

**Bizdeki durum.** main.gd:2042 `_physics_process` içinde `_planter_t += delta` — uygulama kapanınca durur. `_planter_t` SaveBus'a hiç yazılmıyor, dolayısıyla her açılışta 0'dan başlar (oyuncu 44 saniye bekleyip çıkarsa o süre yanar). shared/godot/umuty_core/autoload/save_bus.gd ve bibo-market scripts/ taramasında `Time.get_unix_time_from_system` hiç geçmiyor — tek istisna reklam bekleme kilidi olan ad_bus.gd:127. Yani oyunun hiçbir yerinde gerçek zaman kavramı yok.

**Yapılacak.** (1) SaveBus'a `last_seen_unix` anahtarı eklensin, `_ready()` ve uygulama duraklatma/kapatma anında yazılsın. (2) `_ready()` içinde geçen süre hesaplansın: `dolan = floori(gecen_sn / PLANTER_REGEN)` ve `planter_charges = mini(PLANTER_MAX, planter_charges + dolan)`. (3) Saksı tek kaynak olmaktan çıkarılıp "tezgah enerjisi" adında ortak bir bara dönüştürülsün: tavan 40, yenilenme 2 dakikada 1 → boştan doluya 80 dakika (mobil oturumumuz türden kısa olduğu için 100/200dk yerine 40/80dk). Her jeneratör dokunuşu 1 enerji yakar. (4) Oyuncu dönünce "YOKKEN 12 ENERJİ BİRİKTİ" diye tek satırlık bir karşılama gösterilsin — dönüşün ödüllendirildiği görülmeli.

#### E6. Sipariş panosu tasarlanmamış: 3 slot, hepsi aynı rastgele dağılımdan

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** Katmanlı döngünün sayısal karşılığı "her an, yakında, peşinden gitmeye değer bir hedef" demektir. Bu ancak hedefler FARKLI ölçeklerde olursa kurulur: hemen bitecek biri, bu oturumda bitecek biri, birkaç oturum sürecek biri. Üç hedefin üçü de aynı zorluktaysa oyuncu ya hepsini birden yapar (boşluk) ya hiçbirini (duvar).

**Dışarıdan kanıt.** Travel Town: oyuncuda her zaman 4 sipariş bulunur — 3'ü coin, 1'i alet kutusu ödüllü. Zorluk dağılımı bilinçli: 1 zor/büyük ödüllü, 1 tek oturumda bitirilebilen çok kolay, 2 orta. Ayrıca "Automatic Orders" özelliği panoyu kendiliğinden dolduruyor ve bir sipariş bitince yerine anında yenisi geliyor — pano hiç boş kalmıyor.

**Bizdeki sayı.** Hedef dağılım: 4 slot = 1 çok kolay + 2 orta + 1 zor. Bizde: 3 slot, üçü de `randi_range(0, mini(2 + day, 5))` — aynı dağılım. Gün 1'de üç müşteri de tier 0-3 arasından rastgele; üçünün de tier 3 (8 adet T0 gerektiren) çıkma olasılığı (1/4)³ = %1,6 ama en az birinin çıkması %58.

**Bizdeki durum.** main.gd:2061 `_spawn_customer(slot)` — `n_items` yalnız güne bağlı (gün<3 ise 1, gün<5 ise 1-2, sonra 1-3), tier ve chain tamamen rastgele. Slot'lar arasında hiçbir fark yok, hiçbir slot "kolay" ya da "zor" olarak işaretlenmiyor. Servis edilince `_spawn_customer(slot)` ile yerine sıfırdan yenisi geliyor. Ayrıca zorluk `day`e bağlı ama `day` gerçek gün değil, servis edilen müşteri sayısına bağlı bir sayaç.

**Yapılacak.** main.gd — `_spawn_customer(slot, zorluk)` imzasına geçilsin ve slot'lara rol verilsin: slot 0 = KOLAY (tahtada zaten var olan ya da tek birleştirmeyle ulaşılan bir ürün; garanti biter), slot 1 ve 2 = ORTA (2-3 birleştirme), yeni slot 3 = ZOR (5+ birleştirme, ödülü 3× ve tadilat parçası verir). Zor sipariş servis edilene kadar yenilenmesin, oturumdan oturuma taşınsın. `try_serve` içinde ödeme çarpanı slot rolüne göre belirlensin. Ek olarak HUD'a sipariş panosu çizilsin: dört küçük kart, her kartta müşteri portresi + istenen ürün ikonu + ödül — şu an sipariş yalnız 3B diskin üstünde duruyor ve kadraj dışına çıkabiliyor.

#### E7. Sıradaki hedef sıfırdan başlıyor — türde %60-90 dolu başlıyor

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** İvme hissi, bir hedefi bitirdiğin anda bir sonrakinin ÇOKTAN başlamış olduğunu görmekten doğar. Sıfırdan başlayan çubuk "yeni bir iş" gibi okunur ve bırakma noktası yaratır; %70 dolu bir çubuk "neredeyse bitti" gibi okunur ve devam ettirir. Bu, bulmaca türündeki D7 çöküşünün (%12,18) en ucuz panzehirlerinden biri.

**Dışarıdan kanıt.** Travel Town Günlük Meydan Okuma sisteminde bir sonraki görev, mevcut görev bitmeden %60-90 oranında tamamlanmış oluyor — "psikolojik ivme yaratmak" için bilinçli olarak böyle ayarlanmış. Ayrıca günlük görevlerin %50'den fazlası normal oynanışla kendiliğinden doluyor, kalan %20-40 ek çaba istiyor. Günlük görev sayısı oyuncunun aktifliğine göre 9 ile 35 arasında ölçekleniyor.

**Bizdeki sayı.** Hedef: bir hedef bittiğinde sıradakinin doluluğu %60-90. Bizde: 0%. `served` sayacı `next_day()` içinde `served = 0` ile sıfırlanıyor; müşteri servis edilince yerine gelen yeni müşterinin ilerlemesi de 0.

**Bizdeki durum.** main.gd:2200 `next_day()` → `day_target = 4 + day; served = 0`. Gün 1 hedefi 5 müşteri, gün 10 hedefi 14 — doğrusal artıyor ama hiçbir sayaç önceden dolmuyor. Albüm ilerlemesi ve tadilat kademesi de öyle: `RESTO_DAYS`'teki bir sonraki eşik göründüğü an sıfır ilerlemeyle duruyor, oyuncuya "ne kadar kaldı" gösterilmiyor.

**Yapılacak.** main.gd + hud_market.gd — (1) Gün hedefi tamamlandığında `served` sıfırlanmasın; artan kısım (`served - day_target`) yeni güne devretsin, böylece yeni gün ortalama %20-30 dolu başlar. (2) Uzun vadeli üç sayaç HUD'da sürekli görünsün ve dolulukları yüzde olarak yazılsın: TADİLAT (bir sonraki `RESTO_DAYS` eşiğine kaç gün), ALBÜM (30 üründen kaçı bulundu), KASA (bir sonraki fırın yükseltmesine kaç coin). (3) Yeni bir sipariş üretilirken, tahtada o siparişin ürünü kısmen hazırsa bu ilerleme siparişin kartında çubuk olarak gösterilsin — oyuncu "bu sipariş zaten %70 hazır" diye görsün.

#### E8. Tıkanma tanımı yanlış ve tıkanma anı reklamla cezalandırılıyor

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** Oyuncunun sıkıştığı an, oyunun ona en çok yardım etmesi gereken andır. O anda reklam göstermek, sıkışmayı oyunun kendisinin ürettiği bir para kapısı gibi hissettirir ve oyuncunun "bu oyun benimle uğraşıyor" sonucuna varmasını sağlar. Ayrıca sıkışma yalnız tahta TAM doluyken değil, yasal hamle kalmadığı her an sıkışmadır.

**Dışarıdan kanıt.** Gossip Harbor tahta dolduğunda oyuncuya beş ayrı çıkış yolu veriyor: envantere taşı, coin karşılığı sat, ilk kademe ürünü çöpe at, siparişi tamamla, birleştirerek yer aç. Merge Mansion'da eşyalar Inventory'ye alınabiliyor ve Auto-Merge açıksa tahtaya gelen eşya kendiliğinden birleşip yer açıyor. Hiçbirinde sıkışma anı reklam tetiklemiyor.

**Bizdeki sayı.** Bizde tıkanma şartı: `_count_items() >= grid.size()` — yani 25/25. 3 boş hücre + sıfır yasal hamle durumu oyun tarafından hiç görülmüyor. Çıkış yolu sayısı: 1 (SAT). Türde: 5.

**Bizdeki durum.** main.gd:1902 `_check_deadlock()` yalnız tahta tam doluyken tetikleniyor, mesaj "HAMLE YOK — bir ürünü SAT!" ve hemen ardından `_ads.kayip_oldu(self)` çağrılıyor. Ayrıca `_any_merge_possible()` de `_adjacent()` kuralını kullandığı için tahtada özdeş ama uzak duran onlarca ürün olsa bile "hamle yok" sayılıyor — yani sıkışma, madde 1'deki kuralın doğrudan ürünü. Satış ise `(tier+1)*5` coin veriyor: bir T3 ürün 20 coin, oysa aynı ürünü müşteriye satmak `(3+1)*15 = 60` coin. Oyuncu sıkıştığında ilerlemesini üçte bir fiyata yakıyor.

**Yapılacak.** main.gd — (1) Tıkanma şartı `_count_items() >= grid.size()` yerine `not _any_merge_possible() and _bos_hucre_sayisi() < 3` olsun (madde 1'den sonra bu durum zaten çok nadirleşecek). (2) `_ads.kayip_oldu()` çağrısı buradan TAMAMEN kaldırılsın — reklam kuralımız "yalnız kayıpta" ama merge oyununda kayıp yok, sıkışma var; bu iki şey aynı değil. Reklam yeri aranıyorsa gün sonu panelinde (`show_day_done`) durabilir. (3) Envanter eklensin: HUD'ın altına 5 slotluk bir raf, ürün sürüklenip oraya bırakılabilsin (bu, madde 1'deki sürükleme altyapısını ikinci kez kullanır, yani ek maliyeti düşük). (4) Sıkışma anında oyuncuya "BİR ÜRÜNÜ RAFA KALDIR" denerek doğru çıkış gösterilsin, satış son çare olsun.

#### E9. Tahta parlaklığı oyun durumundan daha güçlü sinyal veriyor — ölçtüm, 11,3 kat fark

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** Oyuncunun gözü, ekrandaki en yüksek kontrastlı kenara gider. Merge tahtasında bu kenar HER ZAMAN ürün ile hücre arasındaki kenar olmalıdır; ışık gradyanı olursa göz oyunu değil aydınlatmayı okur ve "ne var ne yok" taraması yorucu hâle gelir. Casual sanat yönetiminin temel kuralı: siluet küçültüldüğünde bile tanınmalı, palet yüksek kontrastlı ama yormayan olmalı.

**Dışarıdan kanıt.** Tür kuralı: "Siluetler küçültüldüğünde bile anında tanınabilir kalmalı; paletler oynanış netliği için yüksek kontrast tutulurken görsel yorgunluk önlenmeli" ve "renk kodlaması, ikonografi ve animasyon, oyuncu hiçbir açıklama okumadan bilgiyi iletmeli". Erişilebilirlik tarafında metin dışı grafik nesneler için asgari kontrast oranı 3:1.

**Bizdeki sayı.** docs/qa/baselines/bibo-market__main.png üzerinde ölçüm (720×1280): 25 hücrenin bağıl parlaklığı (relative luminance) 0,047 ile 0,529 arasında — 11,3× fark, standart sapma 0,126. Ürün/hücre kontrastı: portakal ile ortadaki aydınlık hücre 1,88:1 (3:1 eşiğinin ALTINDA), beyaz kubbe ile aynı hücre 2,64:1 (yine altında), turuncu çiçek ile köşedeki koyu hücre 3,12:1 (sınırda). Tahtanın kapladığı alan ekranın ~%42'si; 25 hücrenin 8'i dolu (%32).

**Bizdeki durum.** Kare açıldığında görülen şey: ortası ışıkla yıkanmış, kenarları karanlık bir zeytin-yeşili tahta. Hücreler tek tek farklı malzemeymiş gibi okunuyor; oysa hepsi aynı boş hücre. Ürünlerin çoğu turuncu-kırmızı ailesinden (T1 çiçek, portakal, sandık, kırmızı disk) ve boyutları hücreyi doldurmuyor — 118 px'lik hücrede yaklaşık 60-90 px kaplıyorlar. Sonuç: hangi hücrede ne olduğunu görmek için taramak gerekiyor, oysa merge oyununun tamamı bu taramanın anlık olmasına dayanır.

**Yapılacak.** (1) main.gd `_build_board()` — hücre malzemeleri sabit, düşük doygunluklu ve düz kalsın; tahtaya düşen `DirectionalLight3D` katkısı kısılsın ya da hücre malzemeleri `shading_mode = SHADING_MODE_UNSHADED` yapılıp yalnız ürünler ışık alsın. Hedef: 25 hücrenin parlaklık standart sapması 0,126'dan 0,02'nin altına insin. (2) Hücre rengi ürünlerden UZAK bir aileye çekilsin — ürünler sıcak (turuncu/kırmızı/altın) olduğu için hücreler soğuk-nötr (gri-mavi, L≈0,12) olsun; böylece her ürün için kontrast ≥4,5:1 garantilenir. (3) `_item_node` çıkışında ürünler hücrenin en az %75'ini dolduracak şekilde ölçeklensin (`_fit_model` kutusu 1,1 → 1,35). (4) Her ürünün arkasına ince, kademeye göre renklenen bir halka/plaka konsun — kademe farkı parlaklıkla değil renk kodlamasıyla okunsun.

#### E10. Müşteriler sahnenin en büyük öğesi ama siparişleri okunmuyor; figürler kadraj ve HUD ile çakışıyor

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** Bir sipariş, oyuncunun tahtada ne arayacağını söyleyen TALİMATTIR; talimat okunamıyorsa süsü ne olursa olsun işlevsizdir. Karakter, talimatın taşıyıcısı değil çerçevesidir. Tür liderleri bu yüzden siparişi karakterin üstünde 3B bir nesne olarak değil, sabit bir kart olarak çiziyor.

**Dışarıdan kanıt.** Gossip Harbor'ın çekirdek döngüsü "mutfak panosunda eşya birleştirip müşteri siparişlerini karşılamak" ve Naavik bunu "rakiplerinden daha sezgisel" diye ayırıyor — sipariş okunurluğu bu türde rekabet avantajı sayılıyor. Oyuncu kitlesi de bunu gerektiriyor: Gossip Harbor oyuncularının %79'u kadın, ortalama yaş 32; bulmaca oyuncularının %81'i kadın ve %84'ü rahatlama arıyor — küçük, 3B perspektifte eğik duran ikonlar bu kitle için okunaksızdır.

**Bizdeki sayı.** Kareden: dört insan figürü ekranın üst %30'unu kaplıyor, en soldaki figür x<40 px'te kadrajdan taşıyor. Sipariş diski kafanın 1,45 birim üstünde, istenen ürün 0,55 ölçekle çiziliyor — ekranda yaklaşık 55×55 px, üstelik tepeden bakan kamerada perspektif kısaltmasına giriyor. HUD plakası (y 20-85) müşteri sırasının üstüne biniyor.

**Bizdeki durum.** main.gd:2073 müşteri konumu `(slot-1)*2.9 + 0.5, 0, -5.5`; `HUMAN_RIG.attach(..., 1.50)`, dükkâncı 1.60. Kod yorumlarında bu çakışmanın bir kez düzeltildiği yazıyor ama karede hâlâ soldaki figür taşıyor. Sipariş, silindir bir disk + üstüne 0,55 ölçekli ürün kopyası olarak çiziliyor (main.gd:2110-2135) — yani sipariş ikonu ile tahtadaki ürün aynı modelin küçüğü, ayırt edilebilirliği tahtadaki ürünle aynı seviyede düşük. `try_serve` müşteriye dokunmayı bekliyor ama müşteriler ekranın üstünde, başparmağın en zor eriştiği bölgede.

**Yapılacak.** (1) 3B müşteri figürleri küçültülüp arka plana itilsin (dekor rolü), sipariş bilgisi CanvasLayer'da 2B KART olarak çizilsin: ekranın üst şeridinde 4 kart, her kartta 96×96 px ürün ikonu + adet + ödül + doluluk çubuğu. Ortografik/2B olduğu için okunurluk perspektiften etkilenmez. (2) Servis, müşteriye değil KARTA dokunarak yapılsın — başparmak erişimi için kartlar ekranın üst değil ALT şeridine, tahta ile düğmeler arasına konabilir. (3) Figür ölçeği 1.50 → 1.20'ye çekilsin ve sıra aralığı kamera çerçevesine göre yeniden hesaplansın (`_build_camera()` çerçevesi tek kaynak olsun, elle 2.9 gibi sabitler kalmasın). (4) Müşteri figürlerine sipariş durumuna göre tepki verdirilsin: tahtada ürünü hazırsa hafif zıplama, değilse sakin bekleme — figür böylece dekor olmaktan çıkıp bilgi taşır.

#### E11. 22 oynanabilir hücrede 10 kademelik üç zincir — içeriğin üst yarısı matematiksel olarak ulaşılamaz

`etki: YÜKSEK` · `iş: büyük` · `oyun: bibo-market`

**İlke.** Koleksiyon ve keşif, merge türünün asıl uzun vadeli motoru. Ama oyuncu bir kademeyi "zor" değil "imkânsız" olarak algılarsa koleksiyon motive etmez, alay eder gibi görünür. Albümdeki boş kart, ulaşılabilir olduğu sürece çekicidir; ulaşılamaz olduğu anlaşılınca oyunun sınırının reklamına dönüşür.

**Dışarıdan kanıt.** Merge Mansion'ın ana tahtası (Garage) 7×9 = 63 hücre ve her hücreye tek eşya sığar; ayrıca kullanılmayan eşyalar için ayrı bir Inventory var. Gossip Harbor'da tahtanın yanında 5 slotluk envanter var, gem ile genişliyor. Travel Town'da eşyaların çoğu 5-10 kademede olgunlaşıyor. Deconstructor of Fun: kalıcı görev eşyaları tahtanın ~%15'ini kaplıyor — yani tasarımcı bu kaybı bütçelemiş.

**Bizdeki sayı.** Bizde 25 hücre − 3 jeneratör = 22 oynanabilir hücre (jeneratörler tahtanın %12'sini yiyor). Bir T_n ürünü için 2^n adet T0 gerekir. GIDA T9 (Altın Ziyafet) = 512 T0; sandık günde 6 şarj → 86 oyun günü. ÇİÇEK T9 = 512 × 45 sn = 23.040 sn = 6 saat 24 dakika KESİNTİSİZ açık uygulama. ZANAAT T9 = 512 × 8 = 4.096 coin. Ayrıca üç zinciri paralel yürütmek için zincir başına 10 rezerve hücre (T0..T8 + çalışma alanı) → 30 hücre gerekir, elimizde 22 var.

**Bizdeki durum.** `SIZE := 5`, `CHAIN_LEN := 10`, üç zincir = 30 ürün. Albüm ekranı (main.gd:1953) 3 sütun × 10 satır olarak tam 30 kartı gösteriyor — yani oyuncuya ulaşamayacağı 15 kadar kartı açıkça sayıyor. Tadilat kademeleri de 30. güne kadar uzanıyor (`RESTO_DAYS` son değer 30) ama tahta bunu taşımıyor.

**Yapılacak.** İki seçenekten biri: (A) Tahtayı 5×5'ten 6×8 = 48 hücreye çıkar (`SIZE` tek sayı olmaktan çıkacağı için `_cell_pos`, `_adjacent`, kamera çerçevesi ve `_unhandled_input` hücre eşlemesi ayrı genişlik/yükseklik sabitlerine geçirilmeli) ve jeneratörleri tahtadan çıkarıp tahtanın altındaki sabit bir şeride al — bu tek başına oynanabilir alanı 22'den 48'e çıkarır. (B) `CHAIN_LEN` 10'dan 7'ye indirilsin (T6 = 64 T0, ulaşılabilir) ve albüm 21 karta düşsün. Tercihim A + kademeli açılış: tahta gün 1'de 5×5 açık, gün 5'te 6×6, gün 12'de 6×8 — böylece tadilat hissi tahtanın kendisine de işler.

#### E12. Tür şu an patlıyor ve bizim türümüz doğru — yanlış olan uygulama derinliği

`etki: YÜKSEK` · `iş: büyük` · `oyun: bibo-market`

**İlke.** Bir türe geç girmek dezavantaj değil; türün olgunlaşmış olması, oyuncunun beklentilerinin de standartlaşmış olması demektir. Bu, hangi mekaniğin bulunacağını tahmin etmeyi kolaylaştırır ama aynı zamanda eksik mekaniğin affedilmemesi anlamına gelir. Merge oyuncusu sürükleyip bırakmayı, envanteri, sipariş panosunu ve enerji barını "özellik" olarak değil "var olması gereken" olarak görüyor.

**Dışarıdan kanıt.** Merge türü 2026 ilk yarısında 1,3 milyar dolar uygulama-içi satın alma geliri üretti (+%74 yıllık) ve 311 milyon indirme aldı (+%22). Merge-2 alt türü tek başına 636 milyon dolardan (2025 ilk yarı) 1,24 milyar dolara çıktı. Gossip Harbor Ekim 2024'ten beri türün gelir lideri ve Mart 2026'da tek ayda 100 milyon doları aştı; 2025'te 650 milyon dolarla küresel bulmaca sıralamasında Royal Match ve Candy Crush'ın ardından üçüncü oldu. Travel Town 2026 başında 45 milyon dolara ulaştı.

**Bizdeki sayı.** Merge-2 geliri bir yılda yaklaşık 2× arttı (636 M$ → 1,24 milyar $). Gossip Harbor IAP ARPDAU 0,31 $ — Royal Match'in (0,17 $) neredeyse iki katı. Oyuncu profili: %79 kadın, ortalama yaş 32; bulmaca genelinde %81 kadın, %84 rahatlama arıyor. Reklam geliri türde toplamın %15-20'si.

**Bizdeki durum.** bibo-market'in kavramı (dükkân + müşteri siparişi + hikâye + tadilat) türün en çok kazanan oyununun (Gossip Harbor: mutfak panosu + müşteri siparişi + hikâye + dekorasyon) kavramıyla neredeyse aynı — yani seçim doğru. Eksik olan tek tek mekanikler: sürükle-bırak, envanter, enerji barı, sipariş panosu, günlük seri, beşli birleştirme, kart tabanlı sipariş arayüzü. Ayrıca hedef kitle profili (32 yaş civarı, çoğunluğu kadın, rahatlama arayan) bizim şu anki koyu, karanlık, düşük kontrastlı sahnemizle uyuşmuyor — kare aydınlık ve davetkâr değil, loş ve yorucu.

**Yapılacak.** Sıralama önerisi (etki/maliyet oranına göre): 1) `_gen_target()` düzeltmesi (madde 2, birkaç satır, oyunu anında oynanır kılar), 2) determinist açılış tahtası + iki adımlık ilk tur (madde 3), 3) sürükle-bırak + mesafesiz birleştirme (madde 1), 4) sandık zincirini talebe bağla + gün 1 başlangıç coini (madde 4), 5) tahta kontrastı ve ürün ölçeği (madde 10), 6) sipariş kartları (madde 11), 7) ortak enerji barı + çevrimdışı yenilenme (madde 6), 8) envanter rafı ve tıkanmadan reklamı kaldır (madde 9). İlk dört madde toplamda birkaç yüz satır ve oyunun "eğlence unsuru yok" teşhisini doğrudan hedefliyor; kalan maddeler görsel ve elde tutma tarafını türün çıtasına taşıyor. Ayrıca sahnenin genel ışığı ısıtılıp aydınlatılsın — hedef kitle için "loş antika dükkânı" değil "güneşli pazar sabahı" doğru his.

#### E13. Kutlama tüketilebilir bir nesne bırakmıyor — üst kademe birleşme sadece 1,2 saniyelik yazı

`etki: orta` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Juice zaten çalışan bir şeyin üstüne eklenir, taşıyıcı öğe olamaz — ama kutlamanın kendisi oynanışa bir şey BIRAKIRSA taşıyıcı olur. Ekrandan kaybolan parıltı hafızada kalmaz; tahtaya düşen ve toplanabilen bir nesne hem kutlamadır hem yeni bir hamledir. Bu, sürprizin oynanışa dönüştüğü noktadır.

**Dışarıdan kanıt.** Merge Mansion: iki eşya L5 veya üstüne birleştiğinde tahtada yer varsa XP Star doğuyor; bu yıldızlar toplanınca ciddi XP veriyor ve seviye atlatıyor. Yani kutlama bir NESNE. Seviye atlayınca oyuncu coin + enerji ve tek sayılı seviyede kahverengi, çift sayılı seviyede mavi sandık alıyor. Travel Town'da 5'li birleştirme hem enerji tasarrufu hem fazladan XP veriyor — yani ustalığın ödülü sayısal.

**Bizdeki sayı.** Merge Mansion eşiği: L5+ birleşme → XP Star. Bizde `_glow.pulse` eşiği de tier ≥ 5 ama bıraktığı şey yok. Kutlama süresi: `flash_merge` toast 1,2 saniye, `Vfx.burst` bir kerelik, `_glow.pulse` 0,24-0,49 saniye. Casual ödül sıklığı hedefi: 30-90 saniyede bir ödül.

**Bizdeki durum.** main.gd:1243 `_merge()` — `Vfx.burst`, `flash_merge` (1,2 sn metin), 3 ses varyantından biri kademeye göre pitch'lenmiş, T5+ için `_glow.pulse` ve `_juice_extra_burst`. Hepsi geçici. Oyuncu 8 birleştirme yapıp bir T3 ürettiğinde elinde yalnız o ürün var; hiçbir yan kazanç, hiçbir toplanabilir yok. `_mark_seen` yeni ürün keşfinde bir toast daha basıyor, o da 1,2 saniye.

**Yapılacak.** main.gd `_merge()` sonuna: yeni kademe ≥4 ise tahtaya boş bir hücre varsa "BAHŞİŞ" nesnesi düşsün (küçük altın kese) — dokununca `(new_tier)*8` coin verir ve `_glow.pulse` ile kutlanır. Kademe ≥6 ise "MÜŞTERİ ÇAĞRI ZİLİ" düşsün — dokununca bekleyen siparişlerden birini anında yenilesin (istenmeyen siparişten kurtulma hakkı; oyuncuya kontrol verir). Bu iki nesne aynı `grid` sözlüğünü kullanabilir (`{"kind": "tip"}` gibi), yani mevcut jeneratör altyapısı tekrar kullanılır. Ek olarak `_mark_seen` keşif anında albümdeki kartı ekranda büyütüp 1,5 saniye gösteren küçük bir kart animasyonu tetiklesin — keşif şu an metin, olması gereken görüntü.

#### E14. Hikâye, aha anının ödülü değil hemen ardındaki duvar

`etki: orta` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Hikâye merge türünde en güçlü D7 ilacı ama yalnız KAZANILDIĞINDA. Oyuncu bir şey başardıktan sonra gelen sahne ödüldür; oynanışın önüne konan sahne gecikmedir. Üstelik ilk birleşme, oyuncunun "anladım" dediği andır — o anın hemen ardına modal metin koymak, öğrenmenin pekişmesini keser.

**Dışarıdan kanıt.** Gossip Harbor'da hikâye sahneleri görev tamamlanınca geliyor ve yeni bölümler her Cuma ekleniyor — yani hikâye oynamanın ödülü ve haftalık dönüş sebebi. Merge Mansion hikâyeyi üç kanaldan sızdırıyor: birleştirilen eşyaların açıklama metinleri, karakter mesajları ve görev bitince açılan KISA ara sahneler; wiki'de görev listesinde yıldızlı görevler "bittiğinde hikâye oynar" diye işaretli. Hiçbirinde oyuncu ilk hamlesinden hemen sonra üç satırlık modal okumuyor.

**Bizdeki sayı.** Bizde: 20 bölüm × 3 satır = 60 satır diyalog. Bölüm 1 ilk birleşmeden hemen sonra tam ekran modal olarak açılıyor. Türde hikâye tetikleyicisi: görev/sipariş tamamlanması (Gossip Harbor), alan görevinin bitmesi (Merge Mansion).

**Bizdeki durum.** main.gd:1284 `_merge()` sonunda `maybe_show_story()`. `show_story()` (main.gd:108) tam ekran `ColorRect` (`MOUSE_FILTER_STOP`) + 600×520 panel + 3 etiket + DEVAM düğmesi kuruyor. Koddaki uzun yorum bunun bilinçli bir düzeltme olduğunu, önceden OYNA'ya basar basmaz açıldığını anlatıyor — doğru yönde bir adım ama yeterli değil: ilk birleşme de hâlâ hikâyeyle cezalandırılıyor. Ayrıca `next_day()` de `maybe_show_story()` çağırıyor, yani gün geçişi de modalla başlıyor.

**Yapılacak.** (1) Hikâye tetikleyicisi birleştirme değil SİPARİŞ TAMAMLAMA olsun: `try_serve` başarıyla bittiğinde ve o gün için bölüm henüz gösterilmediyse çağrılsın. Böylece hikâye "bir şey başardım" ile eşleşir. (2) İlk oturumda bölüm 1, en az BİR sipariş tamamlanana kadar hiç açılmasın. (3) Modal yerine ekranın altında 3 saniyelik konuşma balonu akışı denensin (dokunulunca hızlanır, dokunulmazsa kendi geçer) — oyuncu tahtaya bakmaya devam edebilsin. Uzun sahneler yalnız `RESTO_DAYS` kilometre taşlarında (12 kademe) tam panel açsın. (4) Ürün adlarına birer cümlelik açıklama eklensin (`ITEM_NAMES` yanına `ITEM_LORE`) ve albüm kartında gösterilsin — Merge Mansion'ın eşya-açıklaması kanalı bizde hiç yok, en ucuz hikâye kanalı bu.

#### E15. Ustalık kuralı yok: 3'lü/5'li birleştirme bonusu olmadığı için sürprizin kaynağı da yok

`etki: orta` · `iş: orta` · `oyun: bibo-market`

**İlke.** Mizahın kaynağı şaka değil sürpriz; oynanışta sürprizin kaynağı ise oyuncunun kendi keşfettiği kuraldır. "Beşi bir arada birleştirirsem ne olur?" diye deneyip ödüllendirilmek, oyuncunun anlatacağı hikâyeyi üretir — ve tür bu keşfi paylaşılabilir kıldığı için (rehber videoları, arkadaşa anlatma) organik büyümenin motorudur. Tek kurallı bir sistemde keşfedilecek hiçbir şey yoktur.

**Dışarıdan kanıt.** Merge Dragons: üçlü birleştirme temel kural, ama BEŞ eşya birleşince iki adet üst seviye ürün çıkıyor — oyuncular buna "5-merge stratejisi" diyor ve rehberlerin ilk maddesi bu. Travel Town rehberi: "Mümkün olduğunda hep 5'li birleştir, enerji tasarrufu yaparsın ve daha fazla XP kazanırsın." Merge Mansion'da standart birleştirmenin yanında üç eşyayla yapılan ve başka türlü elde edilemeyen ürünler veren "süper birleştirme" var.

**Bizdeki sayı.** 5'li birleştirme ödülü: 2 üst seviye ürün (Merge Dragons) — yani 5 eşya harcayıp 2 ürün almak, 2+2 harcayıp 2 ürün almaya göre 1 eşya tasarruf ve fazladan XP. Bizde bonus kural sayısı: 0.

**Bizdeki durum.** main.gd:1243 `_merge(from, to)` — daima tam olarak iki eşya alır, bir üst kademe verir. `chain` sayacı ardışık birleştirmeleri sayıp skoru çarpıyor (`score += (new_tier+1)*10*chain`) ama skor oyunda hiçbir işe yaramıyor: HUD'da `total_coins`, `moves` ve `best_tier` gösteriliyor, `score` hiçbir yerde görünmüyor ve hiçbir şey satın almıyor. Yani var olan tek gizli mekanik de ölü.

**Yapılacak.** main.gd — (1) Beşli birleştirme eklensin: bir birleştirme yapıldığında, sonuçtaki hücreye komşu (madde 1'den sonra: tahtanın herhangi bir yerinde seçili) aynı kademeden 3 eşya daha varsa oyuncuya "BEŞ BİRDEN" seçeneği sunulsun ve iki adet üst kademe ürün versin. (2) `chain` sayacı görünür kılınsın: ardışık birleştirmelerde ekranda "×2, ×3, ×4" büyüyen bir sayaç ve her kademede daha yüksek pitch — mevcut `_play` pitch tırmanışı zaten var, eksik olan görsel geri bildirim. (3) `score` ya kaldırılsın ya bir işe yarasın: "günün en iyi zinciri" olarak gün sonu panelinde gösterilsin ve rekor kırılınca kutlansın.

#### E16. "Gün" gerçek gün değil; günlük giriş, seri ve dönüş ödülü hiç yok

`etki: orta` · `iş: orta` · `oyun: bibo-market`

**İlke.** Oyuncunun yarın gelmesi için oyunun bugün ona bir randevu vermesi gerekir. Randevu üç şeyden biriyle verilir: yokken dolan bir kaynak, yalnız yarın alınabilecek bir ödül, ya da yarın devam edecek bir hikâye. Üçü de yoksa oyun, oyuncunun aklına gelmek için hiçbir sebep üretmemiş demektir.

**Dışarıdan kanıt.** Travel Town: ardışık giriş serisi coin, gem, enerji ve çıkartma veriyor; 7. gün ödülü genellikle 50-100 enerji gibi kayda değer bir şey; bir gün kaçırılırsa seri sıfırlanıyor. Günlük görev sayısı oyuncunun aktifliğine göre 9-35 arasında ölçekleniyor. Gossip Harbor'da yeni hikâye bölümleri her Cuma geliyor. Enerji tarafında ise dolum süresi 3 saat 20 dakika — yani gün içinde birden çok doğal dönüş noktası kuruluyor.

**Bizdeki sayı.** Travel Town 7. gün serisi ödülü 50-100 enerji; günlük görev 9-35 adet. Gossip Harbor oyuncusu haftada 41 oturum ve 186 dakika, Travel Town oyuncusu 32 oturum ve 128 dakika harcıyor → oturum başına 4,5 ve 4,0 dakika. Bizde: gerçek zamana bağlı hiçbir sistem yok (SaveBus'ta zaman damgası yok), günlük ödül yok, seri yok.

**Bizdeki durum.** `day` yalnız `next_day()` ile artıyor, o da `served >= day_target` olunca. Yani "GÜN 12" oyuncunun 12 gün oynadığını değil, toplam ~100 müşteri servis ettiğini gösteriyor — oturum içinde arka arkaya birkaç "gün" geçirilebiliyor. `_is_event_day()` de `day % 7` ile çalışıyor, gerçek haftanın gününe bağlı değil; "PAZAR GÜNÜ! Ödemeler 1.5×" mesajı takvimle hiç ilgili değil. Bildirim sistemi yok. Reklam kararımız gereği ödüllü reklam da yok — dolayısıyla dönüş kancası olarak hiçbir şey kalmıyor.

**Yapılacak.** (1) SaveBus'a `last_seen_unix` ve `streak_gun` eklensin. Açılışta gerçek tarih karşılaştırılsın: aynı takvim gününde ise değişiklik yok, bir sonraki gün ise seri +1, daha fazla atlanmışsa seri 1'e döner. (2) 7 günlük giriş takvimi paneli: 1. gün 20 enerji, 4. gün fırın için 60 coin, 7. gün kalıcı bir tadilat parçası (dekor) — 7. gün ödülü görünür şekilde en büyük olsun. (3) `_is_event_day()` gerçek haftanın gününe bağlansın (`Time.get_datetime_dict_from_system()['weekday']`), "Cumartesi–Pazar pazar kurulur" gerçekten hafta sonuna denk gelsin; bu, oyuncunun kendi haftasıyla oyunun haftasını hizalar. (4) Android/iOS yerel bildirimi: enerji tam dolduğunda tek bir bildirim ("Tezgah dolu, müşteriler bekliyor"). Ödüllü reklam olmadığı için tek dönüş kancamız bu olacak, o yüzden bunun çalışması şart.

#### E17. Şarj bitince ölü zaman: casual hedef 30-90 saniyede bir ödül, bizde 45 saniyelik boşluk

`etki: orta` · `iş: orta` · `oyun: bibo-market`

**İlke.** Casual oyuncu, ekranda hiçbir şey olmadan geçen 20 saniyeyi "oyun bitti" olarak yorumlar ve uygulamayı kapatır. Tempoyu kuran şey oyuncunun elindeki eylem sayısıdır; eylem bitince oyun bitmiştir, oyuncu enerji dolmasını izlemez, çıkar. Bu yüzden tür, bar boşaldığında oyuncuya "şimdi çık" demek yerine "şu üç şeyi yapabilirsin" der.

**Dışarıdan kanıt.** Deconstructor of Fun ölçümü: Gossip Harbor'da aktif oyun sırasında yaklaşık 2 saniyede bir enerji harcanıyor; 780 enerjilik paket 1× hızda 26 dakikada, 4× hızlandırmayla 7 dakikada tükeniyor. Casual tasarım kuralı: oyuncu 30-90 saniyede bir, küçük de olsa bir ödül görmeli. Travel Town'da bar boşalınca da yapılacak iş kalıyor: enerjisiz jeneratörler soğuma sonrası kendiliğinden üretiyor, hediye kutusu 15 dakikalık pencerede 10-200 enerji veriyor, günlük 4 ödüllü reklam × 25 = 100 enerji var.

**Bizdeki sayı.** Hedef: 30-90 saniyede bir ödül; aktif oyunda ~2 saniyede bir eylem. Bizde: sandığın 6 şarjı bitince tek kaynak 45 saniyede bir damlayan saksı (fırın coin'e bağlı ve gün 1'de coin 0). Yani en kötü durumda oyuncu 45 saniye boyunca hiçbir şey yapamıyor — üst sınırın (90 sn) yarısı kadar bir boşluk, ama ödül değil BEKLEME.

**Bizdeki durum.** `GEN_MAX := 6`, `PLANTER_MAX := 3`, `PLANTER_REGEN := 45.0`, `KILN_COST := 8`. Şarjlar bitince ekranda sallanan bir sandık ve "SANDIK BOŞ — YARIN DOLAR" yazısı kalıyor (`_tap_generator`). "Yarın" ise gerçek yarın değil, `next_day()` çağrısı — ki o da `served >= day_target` gerektiriyor, yani ürün gerektiriyor, yani sandık gerektiriyor. Kapalı döngü. Oyuncunun elinde yalnız SAT düğmesi kalıyor.

**Yapılacak.** (1) Madde 6'daki ortak enerji barına geçilsin (tavan 40, 2 dk/1) — böylece "sandık boş, yarın dolar" gibi çıkışsız bir durum ortadan kalkar, oyuncu her zaman "şu kadar dakika sonra 5 enerji daha" bilgisini görür. (2) Bar boşken de yapılacak iş bırakılsın: enerjisiz bir "kompost/atık kutusu" jeneratörü eklensin — 3 dakikada bir kendiliğinden 1 adet T0 üretir, oyuncu geldiğinde birikmiş olarak bulur (Travel Town'un enerjisiz jeneratörünün birebir karşılığı). (3) Gün sonu paneli (`show_day_done`) yalnız "YENİ GÜN" düğmesi göstermesin; toplanan coin, keşfedilen ürün ve bir sonraki tadilat kademesine kalan mesafe gösterilsin — oturum kapanışı da bir ödül anı olsun. (4) HUD'a kalan enerji ve bir sonraki damla için geri sayım yazılsın; şu an oyuncu jeneratörün üstündeki küçük 3B küreleri (pip) saymak zorunda, bunlar tepeden bakan kamerada 12 px kalıyor.

<details><summary>Kaynaklar (41)</summary>

- <https://merge-mansion.fandom.com/wiki/Energy>
- <https://merge-mansion.fandom.com/wiki/Game_Mechanics>
- <https://merge-mansion.fandom.com/wiki/Tips>
- <https://merge-mansion.fandom.com/wiki/Areas>
- <https://merge-mansion.fandom.com/wiki/Inventory>
- <https://merge-mansion.fandom.com/wiki/Experience_Points_(XP)>
- <https://merge-mansion.fandom.com/wiki/Unlimited_Energy>
- <https://merge-mansion.fandom.com/wiki/Starting_Out>
- <https://www.deconstructoroffun.com/blog/2024/8/19/finding-genre-success-the-case-of-gossip-harbor>
- <https://naavik.co/digest/gossip-harbors-meteoric-rise-in-merge/>
- <https://naavik.co/digest/what-leading-match-3-and-merge-games-do-differently/>
- <https://www.pocketgamer.biz/deconstructing-magmatic-games-travel-town/>
- <https://www.gamigion.com/travel-town-deconstruction-merge-2-whales/>
- <https://travel-town-mobile-game.fandom.com/wiki/Energy>
- <https://travel-town-mobile-game.fandom.com/wiki/Producers/Generators>
- <https://travel-town-mobile-game.fandom.com/wiki/Daily_Challenge_Event>
- <https://traveltownfreeenergy.com/merge-levels-and-item-evolution-in-travel-town/>
- <https://traveltownfreeenergy.com/travel-town-daily-quests/>
- <https://www.appgamer.com/travel-town-cheats-tips/>
- <https://www.bluestacks.com/blog/game-guides/gossip-harbor-merge-story/ghms-energy-guide-en.html>
- <https://www.bluestacks.com/blog/game-guides/merge-mansion/mmn-beginner-guide-en.html>
- <https://www.bluestacks.com/blog/game-guides/merge-mansion/mmn-tips-tricks-en.html>
- <https://www.bluestacks.com/blog/game-guides/merge-dragons/combination-manual-for-merge-dragons-en.html>
- <https://gossip-harbor.fandom.com/wiki/Player_Guide>
- <https://gossip-harbor.fandom.com/wiki/Inventory>
- <https://gossip-harbor.fandom.com/wiki/Board>
- <https://simplegameguide.com/gossip-harbor-full-board-tips/>
- <https://mergedragons.fandom.com/wiki/Merging>
- <https://apps.apple.com/us/app/seaside-escape-merge-story/id6443755785>
- <https://justuseapp.com/en/app/6443755785/seaside-escape-merge-story/reviews>
- <https://pg.io/store-game/seaside-escape-merge-story>
- <https://blog.playio.co/mobile-game-onboarding-retention>
- <https://www.gameanalytics.com/reports/2025-mobile-gaming-benchmarks>
- <https://segwise.ai/blog/mobile-gaming-app-user-retention-strategies>
- <https://asotools.io/blog/merge-games-market-data-analysis-2026>
- <https://www.blog.udonis.co/mobile-marketing/mobile-games/gossip-harbor>
- <https://www.gamerefinery.com/why-merge-could-be-the-new-match3/>
- <https://aaagameartstudio.com/blog/casual-game-art>
- <https://medium.com/@rakeshroyakula/designing-reward-loops-that-keep-players-hooked-without-manipulation-58447c858d4a>
- <https://www.mistplay.com/blog/merge-games-mobile>
- <https://playablemaker.com/understanding-merge2-mobile-games-a-comprehensive-guide/>

</details>

---

## F. DOKUNSAL GERİ BİLDİRİM (JUICE)

*Dokunuş tatmin ediyor mu?*

### Özet

Oyun hissi tek bir "juice" düğmesi değil, sekiz ayrı kanalın aynı olaya milisaniye hizasında cevap vermesidir; depoda bu kanalların hepsi VAR ama yanlış oyunlarda, yanlış eşiklerde ve yanlış yerlerde bağlı. En ağır bulgu şu: bibo-bash'te hit-stop sistemi eksiksiz yazılmış (impact_feedback.gd) ama eşiği HITSTOP_THRESHOLD=7.0 iken yumruk 4.0, kasa kırma 5.0, iniş 2.0 dürtü gönderiyor — yani normal oynanışta hit-stop ORANI SIFIR, kod yalnız iki boss çağrısında (10.0/11.0) çalışıyor; oyuncunun oyun boyunca hissettiği "vurdum ama bir şey olmadı" duygusunun ölçülebilir kaynağı budur. İkinci ağır bulgu bibo-market'te: birleşme anı — oyunun TEK ödül anı — yalnız üç kanal kullanıyor (parçacık, yazı, ses) ve o ses bile bir arayüz tık sesi (click_002/select_001/select_002); hit-stop, kamera tepkisi, haptik ve ölçek ezmesi hiç yok, çünkü market'te CameraRig yok, Engine.time_scale hiç geçmiyor ve GameShell.haptic() oyun kodundan bir kez bile çağrılmıyor (ayarlar ekranındaki "TİTREŞİM" anahtarı fiilen ölü bir anahtar). Üçüncüsü: market'in kombo çarpanı ölü kod — `chain += 1` (main.gd:1251) hemen ardından `_select(-1)` (main.gd:2230) tarafından sıfırlanıyor, yani her birleşme daima ×1 puanlıyor ve ardışık birleşme hiçbir yerde ödüllenmiyor. Dördüncüsü ölçekleme hatası: birleşmenin yalnız %6.07'si (511 birleşmenin 31'i) "imza an" muamelesi görüyor, oysa en çok tekrarlanan eylem olan T1 birleşmesi tüm birleşmelerin %50.1'i — yani en sık yapılan hareket en az geri bildirim alıyor. Beşincisi platform tuzağı: Godot'ta `Input.vibrate_handheld` süresi iOS'ta yok sayılıyor, dolayısıyla depodaki 12/18/23/26/34/45 ms'lik özenle ayarlanmış haptik değerlerinin hepsi iPhone'da aynı ve uzun bir uğultuya dönüşüyor; üstelik ui_kit.gd:170 yedi oyunda birden titreşimi kullanıcının "TİTREŞİM: KAPALI" ayarını hiç sormadan tetikliyor. Altıncısı hareket ağırlığı: bibo-bash'te hızlanma 0 ms, durma tek fizik karesi (16.7 ms), dönüş `look_at()` ile anlık — üç ayrı kanalda da rampa yok, karakter bu yüzden "ağırlıksız" okunuyor. İyi haber: Aurora-2048'in juice.gd'si (pentatonik perde, 12'li ses havuzu, ducking, yönlü itme) ve addons/umuty_engine/fx_library.gd (olay başına tasarlanmış 10 efekt, iki kademeli enkaz, flaş+şok dalgası) zaten yayın kalitesinde — eksik olan şey yeni sistem yazmak değil, bu iki hazır sistemi market ve bash'in kritik anlarına BAĞLAMAK ve eşikleri düzeltmek.

### Bulgular (18) — etkiye göre sıralı

#### F1. Hit-stop yazılmış ama eşiği yüzünden normal oynanışta hiç çalışmıyor

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-bash, bibo-market`

**İlke.** Hit-stop, beynin çarpışmayı KAYIT ETMESİ için gereken boşluğu açar. Görüntü akmaya devam ederse temas anı beyinde ayrı bir olay olarak kodlanmaz; oyuncu 'vurdum' değil 'geçtim' hisseder. Bu yüzden hit-stop juice değil, OKUNABİLİRLİK aracıdır — tek başına eklenen bir süs değil, temas anının noktalama işaretidir.

**Dışarıdan kanıt.** Dövüş/aksiyon türünde hit-stop 3-12 kare (0.05-0.20 s) bandındadır ve GÜCE GÖRE ÖLÇEKLENİR: hafif vuruş 2 kare, bitirici darbe 0.25 s'ye kadar. Sakurai'nin sütununda hit-stop'un işi 'çarpışmanın gerçekten olduğunu satmak, göze onaylama için birkaç kare vermek' diye tanımlanır. Smash serisinde hitlag hasar miktarından hesaplanır — sabit değil, ölçekli.

**Bizdeki sayı.** impact_feedback.gd:11 HITSTOP_THRESHOLD=7.0. Gerçek çağrı değerleri: iniş 2.0, yumruk 4.0, kasa kırma 5.0, boss slam(ilk) 6.0 — HEPSİ EŞİĞİN ALTINDA. Yalnız boss_actor.gd:196 (10.0) ve :52 (11.0) geçiyor. Yani 7 çağrı noktasının 2'si, ikisi de boss'a özel. Süre formülü lerpf(0.04,0.11,t) zaten doğru bandda (10.0 dürtüde 98 ms, 11.0'de 104 ms); yanlış olan SÜRE değil EŞİK. Hedef: eşik 3.0; yumruk(4.0)=50 ms/3 kare, kırma(5.0)=65 ms/4 kare, slam(10.0)=110 ms, kill(11.0)=133 ms/8 kare, tavan 200 ms.

**Bizdeki durum.** /Volumes/ZA/Umuty/games/bibo-bash/scripts/systems/impact_feedback.gd tam bir çok-kanallı darbe otobüsü: tek `impulse` skalerinden kamera trauma, FOV kick, katmanlı ses, parçacık, haptik ve hit-stop besleniyor — mimari doğru. Ama satır 44'teki `if impulse >= HITSTOP_THRESHOLD` koşulu, oyunun tüm normal olaylarını dışarıda bırakıyor. bibo-market'te durum daha kötü: `grep -rn time_scale games/bibo-market/scripts/` SIFIR sonuç veriyor, yani hit-stop kavramı hiç yok.

**Yapılacak.** 1) impact_feedback.gd:11 → HITSTOP_THRESHOLD 7.0'dan 3.0'a. 2) _hitstop süresini lerpf(0.04,0.11,t) yerine lerpf(0.05,0.20,t) yap ve `iniş` etiketini (tags boş, impulse 2.0) hariç tut — iniş hit-stop almamalı, yalnız squash almalı. 3) bibo-market'e aynı otobüsü taşı: `_merge()` (main.gd:1243) sonuna `Engine.time_scale=0.0` + 55 ms gerçek-zamanlı timer (create_timer(0.055,true,false,true)) ekle, tier>=5'te 90 ms. 4) Tüm hit-stop çağrılarını tek `TimeScaleBus` üstünden geçir (bkz. yarış durumu bulgusu).

#### F2. bibo-market'in kombo çarpanı ölü kod: `chain` her birleşmede 1'e sabitleniyor

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Zincir/kombo, oyuncuya 'aynı eylemi tekrar yaparsan daha çok kazanırsın' sözü verir; kısa vadeli hedefi üreten şey budur. Çarpan hissedilmiyorsa oyuncu birleşmeleri sıralı yapmak için hiçbir sebep bulamaz ve tahta 'sıradaki hamle' değil 'sıradaki iş' olur. Zincir aynı zamanda ses ve görsel yükselişin taşıyıcısıdır — çarpan yoksa yükselecek bir şey de yoktur.

**Dışarıdan kanıt.** Aurora-2048 aynı sorunu çözmüş ve juice.gd'de açıkça belgelemiş: `begin_move()` zinciri sıfırlar, `merge_sound()` `_chain` sayacını kullanarak KESİNTİSİZ YÜKSELEN ARPEJ üretir ('Değeri basamağa katmak sarmada sesi alçaltıyordu'). Yani doğru çözüm depoda zaten yazılı, market'e taşınmamış.

**Bizdeki sayı.** main.gd:181 `var chain := 0` · main.gd:1251 `chain += 1` · main.gd:1252 `score += (new_tier + 1) * 10 * chain` · main.gd:1250 `_select(-1)` → main.gd:2230 `chain = 0 if i == -1 else chain`. Sonuç: chain daima 1, puan çarpanı daima ×1. Kombo penceresi tanımlı değil (bibo-bash'te 2.0 s var: hype_system.gd:9).

**Bizdeki durum.** Yalnız puanlama değil, ses de etkileniyor: main.gd:1258 perde formülü `clampf(0.9 + tier*0.12, 0.9, 2.0)` — perdeyi ZİNCİRE değil TIER'a bağlıyor. Yani üst üste beş T1 birleşmesi yapan oyuncu beş kez tıpatıp aynı sesi duyuyor. Ayrıca 0.9→1.02 adımı 2.17 yarım tona denk (yarım ton = 2^(1/12) = %5.946) — müzikal bir aralığa oturmuyor, Aurora'nın yorumundaki 'akortsuz/ucuz' tarifi tam olarak bu.

**Yapılacak.** 1) `_select(-1)`'in chain'i sıfırlamasını kaldır; chain'i 2.0 s'lik bir zamanlayıcıyla söndür (hype_system.gd:9 kalıbı). 2) Puanı `(new_tier+1)*10*chain` ile bırak ama chain artık gerçekten artacağı için HUD'da 'ZİNCİR ×3' göster. 3) Perdeyi Aurora'nın PENTA dizisine bağla: `PENTA=[1.0,1.122,1.260,1.498,1.682]`, `deg = chain % 5`, `oct = chain / 5`, `pitch = PENTA[deg]*pow(2,oct)`. 4) Tier'ı yalnız genel parlaklığa (`*(1+tier*0.025)`) kat.

#### F3. Squash & stretch hacim korumuyor ve adım fonksiyonu olarak uygulanıyor (0 kare geçiş)

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-bash, bibo-market`

**İlke.** Squash & stretch'in inandırıcılığı HACİM KORUMASINDAN gelir: bir eksende uzayan cisim diğer iki eksende sıkışmalı, aksi halde cisim şişmiş/sönmüş görünür ve 'lastik' değil 'ölçek hatası' okunur. İkinci kural: deformasyona GİDİŞ de zaman alır. Anında deforme olup yavaşça geri dönen nesne, ivmelenmeyen ama yavaşlayan bir cisimdir — fizik dışıdır ve göz bunu 'ucuz' diye etiketler.

**Dışarıdan kanıt.** Animasyon ilkeleri kılavuzları hacmin korunmasını (sıkışan eksen boyunca düzgün ölçekleme) temel şart sayar; arayüz öğelerinde deformasyon %2-5, lastik karakterlerde %50'ye kadar çıkabilir, düğme basışında %95-98 yükseklik kullanılır. Zamanlama kuralı: darbeyi anlatan ezme birkaç kareyle keskin tutulur, takip (follow-through) ise ikincil öğelere yayılarak uzar.

**Bizdeki sayı.** Ölçülen hacimler: yumruk `_pulse(1.25,1.1,1.25)` → hacim ×1.719 (+%71.9 şişme) · iniş `_pulse(1.3,0.7,1.3)` → ×1.183 (+%18.3) · zıplama `_pulse(0.8,1.3,0.8)` → ×0.832 (-%16.8 sönme). Hacim koruyan doğru değerler: Y=1.30 için X=Z=0.8771 (0.80 değil), Y=0.70 için X=Z=1.1952 (1.30 değil), Y=1.10 için X=Z=0.9535. Zamanlama: `_body.scale = to` ANINDA (0 kare), geri dönüş 0.18 s TRANS_BACK/EASE_OUT. Hedef: gidiş 2 kare (33 ms, EASE_IN), dönüş 10 kare (167 ms, TRANS_BACK/EASE_OUT).

**Bizdeki durum.** /Volumes/ZA/Umuty/games/bibo-bash/scripts/entities/player_controller.gd:318 `_pulse()`. Üç çağrı noktası: satır 168 (zıplama), 202 (iniş), 241 (yumruk). Üçü de hacim ihlali; üçü de gidiş evresi yok. bibo-market'te hiç squash yok — `spawn_at()` (main.gd:896) yalnız 0.2→1.0 tek eksenli üniform ölçek yapıyor, ezme/uzama yok.

**Yapılacak.** 1) `_pulse(to)` imzasını `_pulse(eksen: String, miktar: float, gidis := 0.033, donus := 0.167)` yap; içeride hacmi otomatik koru (`yan = 1.0/sqrt(miktar)`). 2) Yumruk için Y değil İLERİ EKSEN (Z) uzasın: (0.905, 0.905, 1.22). 3) İniş şiddetini düşüş hızına bağla: `miktar = clampf(1.0 - abs(_son_dusus)/28.0, 0.68, 0.95)` — sert iniş daha çok ezsin. 4) bibo-market'te birleşen yeni eşyaya aynı fonksiyonun 2B/3B karşılığını uygula.

#### F4. Hareket ağırlığı yok: hızlanma 0 ms, durma 1 kare, dönüş anlık — üstelik durma kodunda delta çarpanı eksik

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-bash`

**İlke.** 'Ağırlık' hissi kütleden değil RAMPADAN gelir. Girdiyi hıza anında çeviren karakter oyuncunun elinde bir imleç gibi durur; rampa eklendiğinde aynı karakter bir gövde olur. Aynı şey dönüş için de geçerlidir: anlık `look_at()` gövdeyi kütlesiz bir okа çevirir. Rampa, oyunun ne kadar 'yapımı iyi' göründüğünü tek başına en çok belirleyen düşük maliyetli ayardır.

**Dışarıdan kanıt.** Girdi gecikmesi tarafında hedef bellidir: 100 ms altı toplam girdi gecikmesi 'iyi' sayılır (Super Meat Boy, Hollow Knight); 160 ms üstü fark edilir gecikmedir. Ama bu hedef TEPKİNİN BAŞLAMA anı içindir — tepkinin TAMAMLANMA süresi ayrı bir tasarım değişkenidir ve karakter hareketinde 90-140 ms rampa standarttır. Dokunmatik tarafta da tepki hedefi keskin: dokunma gecikmesi 24 ms altında algılanamaz, sürüklemede 25 ms üstü performansı bozar; dokunsal geri bildirim 5-50 ms, ses 20-70 ms, görsel 30-85 ms içinde gelmelidir.

**Bizdeki sayı.** player_controller.gd:177-179 `velocity.x = dir.x * move_speed` → 0 m/s'den 6 m/s'ye 0 ms. Durma: satır 181-183 `move_toward(velocity.x, 0.0, move_speed)` — üçüncü argüman DELTA İLE ÇARPILMAMIŞ; move_speed=6.0 ve |velocity| ≤ 6.0 olduğu için tek fizik karesinde (16.7 ms) tam durma. Dönüş: satır 180 `look_at(...)` → 0 ms. Hedef: hızlanma 90-120 ms (ACCEL = 6.0/0.10 = 60 m/s²), durma 100-140 ms (DECEL = 6.0/0.12 = 50 m/s²), dönüş 12 rad/s (180° ≈ 262 ms).

**Bizdeki durum.** Kod ramp yapmak İSTİYOR gibi yazılmış (`move_toward` kullanılmış) ama delta unutulduğu için fiilen anlık durma üretiyor — bu bir yazım hatası, tasarım kararı değil. Buna karşılık zıplama tarafı doğru ayarlanmış: `_jump_buffer = 0.14` (140 ms) ve `_coyote = 0.1` (100 ms) sektör standardıyla birebir uyumlu; `_punch_buffer = 0.2` de makul. Yani 'girdi affı' katmanı VAR, 'hareket ağırlığı' katmanı YOK.

**Yapılacak.** 1) `velocity.x = move_toward(velocity.x, dir.x*move_speed, ACCEL*delta)` ve durmada `DECEL*delta` (ACCEL=60.0, DECEL=50.0 sabitleri ekle). 2) `look_at()` yerine hedef yaw'a `rotation.y = lerp_angle(rotation.y, hedef, clampf(12.0*delta,0,1))`. 3) Havada ivmeyi yerdekinin %60'ına düşür (hava kontrolü) — zıplama kararı ağırlık kazanır. 4) Yön değiştirmede ekstra fren uygula (ters yön girdisinde DECEL'i 1.6× yap) — 'dönüş' hissedilir olur.

#### F5. Iskalama ile isabet arasındaki geri bildirim farkı çok küçük: hiyerarşi neredeyse tersine dönmüş

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-bash`

**İlke.** Geri bildirimin işi olayları BİRBİRİNDEN AYIRMAKtır. Iskalama ile isabet aynı büyüklükte tepki üretiyorsa oyuncu, gözünü kapatıp yalnız hisse güvenerek vurup vurmadığını söyleyemez; bu da nişan alma davranışının öğrenilmesini engeller. Iskalamanın kendi geri bildirimi olmalıdır ama isabetin AÇIK ARA altında.

**Dışarıdan kanıt.** Camera trauma modelinin (Eiserloh, GDC 2016) tüm mantığı olay büyüklüğünü tek bir skalere bağlayıp trauma² ile üstel ayırmaktır: trauma .30/.60/.90 → %3/%22/%73 sarsıntı. Üstel eğrinin amacı küçük olayları neredeyse görünmez, büyük olayları ezici yapmaktır. Sabit değerli bir 'ıskalama kick'i bu eğriyi kırar.

**Bizdeki sayı.** Ölçüldü — İSABET (impulse 4.0): trauma 0.363, sarsıntı katsayısı 0.132, kamera dönüşü ±0.454°, kamera kayması ±0.079 birim (14.66 m mesafede ≈ 1280 px genişlikte 5 px), FOV +5.00° (68° tabanda %7.35). ISKALAMA (player_controller.gd:302): sabit `fov_kick(3.0)` → isabetin FOV tepkisinin %60'ı, üstelik ıskalamada ses ve haptik hiç yok. Yani tek ayırt edici kanal olan kamera, iki olayı yalnız %40 farkla ayırıyor.

**Bizdeki durum.** /Volumes/ZA/Umuty/games/bibo-bash/scripts/entities/player_controller.gd:300-303: `if hits > 0: emit_impact(4.0, ...) else: fov_kick(3.0)`. Iskalamada `AudioDirector.play_impact` çağrılmıyor (ses yok), haptik yok, parçacık yok. Isabette ise hit-stop da olmadığı için (bkz. eşik bulgusu) fark yalnız 2° FOV, 0.45° dönüş, bir 'hit_soft' sesi ve 23 ms titreşimden ibaret.

**Yapılacak.** 1) Iskalama `fov_kick`'ini 3.0 → 0.8'e indir. 2) Iskalamaya kendi imzasını ver: 'swish' hava sesi (perde 1.15-1.3 rastgele) + kolun görsel takip hareketi (follow-through), kamera tepkisi neredeyse yok. 3) Isabette hit-stop eşiğini düzelt (50 ms) — bu tek başına farkı 0'dan 50 ms'lik ZAMAN DURMASINA çıkarır ki bu, kamera farkından çok daha güçlü bir ayırıcıdır. 4) Isabette FxLibrary'nin 'darbe' olayını kullan (flaş 0.55 yarıçap), ıskalamada hiçbir parçacık olmasın.

#### F6. bibo-market'te seçim (dokunma) anı tamamen sessiz ve hareketsiz — kodun kendi yorumu bunu itiraf ediyor

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Bir dokunmatik oyunda oyuncunun en sık yaptığı eylem 'seçmek'tir ve seçim, birleşmenin ön koşuludur. Seçimin geri bildirimi yoksa oyuncu her seferinde 'kaydedildi mi' diye tereddüt eder; bu tereddüt tempoyu kırar ve oyunun akıcılık algısını tek başına düşürür. Parmak ekranı kapattığı için görsel onayın parmağın ÇEVRESİNDEN okunması gerekir.

**Dışarıdan kanıt.** Nielsen'in eşiği: 0.1 saniye, sistemin ANINDA tepki verdiği hissinin sınırıdır. Dokunmatik ölçümlerde de eşikler daha keskin: dokunma gecikmesi 24 ms altında algılanamaz, dokunsal geri bildirim 5-50 ms, ses 20-70 ms, görsel 30-85 ms içinde gelmelidir. Depodaki ui_kit.gd düğme zanaatı bu ilkeyi ZATEN uyguluyor ('ANINDA ÖLÇEK KÜÇÜLMESİ — tween YOK... tepki 0 ms olmalı') — ama tahta üzerindeki seçime uygulanmamış.

**Bizdeki sayı.** main.gd:2228 `_select(i)` gövdesi 6 satır: `selected`, `chain`, `_ring.visible`, `_ring.position`. Ses çağrısı 0, tween 0, ölçek değişimi 0, haptik 0. Buna karşılık main.gd:2286'daki kurulum yorumu şöyle diyor: '0-1 klik · 2 win · 3-4 select-pop · 5-6 confirm' — yani 3-4 indisleri SEÇİM POPU için ayrılmış, 5-6 ONAY için ayrılmış; `grep _play(` sonucu: indis 5 ve 6 hiç çalınmıyor (ölü varlık), 3 ve 4 yalnız BİRLEŞME sesinde rastgele havuzda kullanılıyor.

**Bizdeki durum.** Seçim halkası (`_ring`, main.gd:424) statik bir TorusMesh: yeni hücreye ışınlanıyor, ölçek animasyonu yok, dönüş yok, giriş yumuşatması yok. Seçilen eşyanın kendisi de hiç değişmiyor — ne yükseliyor ne büyüyor. Ekran karesinde (docs/qa/baselines/bibo-market__main.png) halka zaten görünmüyor çünkü hiçbir şey seçili değil; seçili olsa da tek işaret sabit bir kırmızı halka olacaktı.

**Yapılacak.** `_select(i)` içine: (a) seçilen eşyayı 120 ms'de 1.00→1.10 ölçek + 0.12 birim yukarı kaldır (TRANS_BACK/EASE_OUT), seçim kalkınca 100 ms'de geri; (b) halkayı 0.6→1.0 ölçekle 120 ms'de aç ve saniyede 0.35 rad döndür (canlı hedef göstergesi); (c) `_play(3, randf_range(0.98,1.06))` — ayrılmış select-pop sesini gerçekten çal; (d) `GameShell.haptic(8)`; (e) geçersiz seçimde (eşleşmeyen komşu) `_play(0, 0.72)` alçalan perde + halka 60 ms kırmızıya çalsın — Aurora'nın 'geçersiz hamle ALÇALAN perde (error_003)' kararının aynısı.

#### F7. bibo-market'in ses katmanı tek oynatıcılı ve arayüz sesleriyle çalışıyor; Aurora aynı hatayı çözmüş ama market'e taşınmamış

`etki: YÜKSEK` · `iş: küçük` · `oyun: bibo-market`

**İlke.** Ödül anının sesi, oyunun kimliğidir. Arayüz tık sesi kullanmak, oyunun en önemli olayını 'menüde bir şeye bastın' seviyesine indirir. İkinci kural: her sesin kendi oynatıcısı olmalı — tek oynatıcı ikinci tetiklemede birincisini keser ve hızlı zincirlerde yalnız SON ses duyulur, yani zincir kulakla hiç okunmaz. Üçüncü kural: bir darbe tek örnek değil katmandır (transient + gövde + kuyruk).

**Dışarıdan kanıt.** Profesyonel ses tasarımında tek bir olay için 5-20 katman istiflenir; tipik yapı transient + body + tail'dir ve katman dengesini değiştirmek tek yapıdan birden çok inandırıcı varyant üretir. Perde rastgeleleştirmesi tekdüzeliği kırmanın standart aracıdır. Aurora'nın juice.gd'si bunları depoda zaten uygulamış ve gerekçesini yazmış: '12'li havuz — eskiden ses başına TEK player vardı → hızlı birleşmeler birbirini KESİYORDU (kaskad birleşmede yalnız son ses duyuluyordu).'

**Bizdeki sayı.** Ses havuzu büyüklüğü: bibo-market 1 oynatıcı/ses (toplam 7 sabit indis, main.gd:2286-2298) · Aurora-2048 12 · bibo-bash 10 (audio_director.gd). Birleşme sesi kaynakları: `_play([1,3,4][randi()%3], ...)` → click_002.ogg, select_001.ogg, select_002.ogg — üçü de arayüz sesi. Katman sayısı: market 1, bibo-bash 2 (slam+break_heavy, audio_director.gd:106-108). Perde sapması: market ±%2 (`randf_range(0.98,1.02)`), bash ±%3, sektör pratiği ±%3-6.

**Bizdeki durum.** main.gd:2312 `_play(idx, pitch)` doğrudan `_audio[idx]` oynatıcısını yeniden başlatıyor. Birleşme üç indisten birini rastgele seçtiği için ard arda iki birleşmede aynı indise düşme olasılığı 1/3 — yani zincirlerin yaklaşık üçte birinde ses kesiliyor. Ayrıca müzik ducking'i yok (Aurora'da `duck()` var, bash'te `_duck` var); market'te birleşme jingle'ı müziğin üstüne biniyor.

**Yapılacak.** 1) Aurora'nın havuz kalıbını market'e kopyala (12 oynatıcı, döngüsel indis). 2) Birleşme sesini ui/confirmation_001.ogg'a (zaten yüklü, indis 5, hiç kullanılmıyor) taşı; üstüne ikinci katman olarak ui2/pluck_002 ekle (-6 dB) → transient + gövde. 3) Perde sapmasını ±%4'e çıkar. 4) Tier>=5'te `duck(1.2, 8.0)` uygula. 5) Satış, keşif, kilitlenme ve gün sonu için AYRI sesler ata — şu an dördü de indis 0 veya 2 kullanıyor.

#### F8. bibo-market'te birleşme anı üç kanalla sınırlı; kamera, haptik ve zaman kanalları hiç bağlı değil

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** 'Juice' akademik tanımıyla ARTIKLIK'tır: tek oyuncu eylemi, birden çok işlevsel-olmayan tepki tetikler. Artıklığın işi bilgiyi çoklu duyuya yaymaktır — göz kaçırırsa kulak yakalar, kulak kapalıysa parmak hisseder. Kanal sayısı azaldıkça olay 'oldu mu olmadı mı' belirsizliğine düşer ve tekrarlandıkça duyarsızlaşma hızlanır.

**Dışarıdan kanıt.** Hicks & Gerling (CHI PLAY 2019) juiciness'i 'tek eylemin birden çok işlevsel-olmayan tepki tetiklemesi' diye tanımlar ve görsel süslemenin görsel çekiciliği HER oyunda artırdığını, yetkinlik algısını ise ancak belirli koşullarda artırdığını ölçer — yani süsleme tek başına değil, doğru anlarda ve çok kanallı olduğunda işe yarar. Royal Match çözümlemeleri de aynı noktayı vurgular: görsel + haptik + duygusal geri bildirimi BİRLİKTE kullanması oyunu uzun vadede tutan şey.

**Bizdeki sayı.** Birleşme anında etkin kanal sayısı: bibo-market 3 (parçacık, yazı bildirimi, ses) · Aurora-2048 6 (ses + pentatonik perde + trauma sarsıntı + yönlü tahta itmesi + parçacık + haptik) · bibo-bash 6. Market'te birleşme sonrası TOPLAM görsel hareket süresi 220 ms (yalnız spawn_at tween'i); kaynak iki eşyanın kaybolma süresi 0 ms (aynı karede queue_free).

**Bizdeki durum.** /Volumes/ZA/Umuty/games/bibo-market/scripts/main.gd:1243 `_merge()`: iki eşya AYNI KAREDE `queue_free()` ile yok oluyor (yolculuk yok, çarpışma yok), yerine `spawn_at()` 0.2→1.0 ölçek, 0.22 s TRANS_BACK/EASE_OUT tween'i koyuyor. Yanına yalnız `Vfx.burst(...,"star")`, `flash_merge` yazısı ve bir arayüz tık sesi ekleniyor. Market'te CameraRig sınıfı YOK (grep: yalnız bibo_rig.gd'de 'shake' animasyon adı geçiyor), `Engine.time_scale` hiç geçmiyor, `GameShell.haptic()` oyun kodundan hiç çağrılmıyor.

**Yapılacak.** `_merge()` içine sırayla: (a) kaynak eşyayı hedefe 90 ms'de TRANS_CUBIC/EASE_IN ile UÇUR, hedefte yok et — 'birleşme' fiilinin görsel karşılığı yolculuktur; (b) temas anında 55 ms hit-stop; (c) yeni eşyaya hacim koruyan ezme: 2 kare (33 ms) ile (1.18, 0.72, 1.18) → 10 kare (167 ms) TRANS_BACK/EASE_OUT ile 1.0; (d) tahtaya Aurora'daki `nudge()` benzeri 6 px yönlü itme + 0.18 trauma; (e) GameShell.haptic(14); (f) FxLibrary.oynat(..., "kritik") halkası. Aurora'nın juice.gd'si bunların beşini hazır veriyor — kopyalamak yeni sistem yazmaktan ucuz.

#### F9. Geri bildirim bütçesi yanlış dağıtılmış: en çok tekrarlanan birleşme en az tepki alıyor

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-market`

**İlke.** Cila bütçesi TEKRAR SAYISIYLA orantılı dağıtılmalıdır. Oyuncunun bin kez yaptığı hareket, on kez yaptığı hareketten daha fazla zanaat ister; çünkü 'oyun nasıl hissettiriyor' sorusunun cevabı istatistiksel olarak o bin tekrarın ortalamasıdır. Nadir anı süslemek 'imza' yaratır ama sık anı süslemek OYUNUN HİSSİNİ yaratır.

**Dışarıdan kanıt.** Royal Match çözümlemelerinde altı çizilen şey tam bu: tahtada yalnız dört renk olması otomatik eşleşme/kaskad SIKLIĞINI artırıyor ve oyun bütün cilayı o sık tekrarlanan patlama anına yatırıyor — nadir anlara değil. Aksi yöndeki uyarı da kayıtlı: abartılı geri bildirimi doğru ana değil her ana yaymak tatmin duygusunu düşürür.

**Bizdeki sayı.** CHAIN_LEN=10 (tier 0..9). Bir T9 üretmek için 512 adet T0 ve toplam 511 birleşme gerekir. Tier dağılımı: T1=256, T2=128, T3=64, T4=32, T5=16, T6=8, T7=4, T8=2, T9=1. main.gd:1260 koşulu `new_tier >= 5` → 31/511 = birleşmelerin YALNIZ %6.07'si ekran parlaması ve ek konfeti alıyor. Buna karşılık tek başına T1 birleşmesi tüm birleşmelerin %50.10'u ve aldığı tepki: 1 parçacık patlaması + 1 arayüz tık sesi + 1 yazı.

**Bizdeki durum.** main.gd:1260-1262 `if new_tier >= 5: _glow.pulse(...); _juice_extra_burst(new_tier)`. `_juice_extra_burst` da tier-3 kadar (en fazla 4) ek 'star' patlaması atıyor — yani ödül eğrisi 5. tierde SIFIRDAN dörde sıçrıyor, arada hiçbir kademe yok. 0-4 arası tierlerde ödül eğrisi düpedüz düz çizgi.

**Yapılacak.** Ödül eğrisini basamaklı yap: (a) HER birleşmeye taban katman — ezme + 40 ms hit-stop + 6 px kamera itmesi + 10 ms haptik + FxLibrary 'odul' olayı; (b) tier 3-4'e ek katman — halka (şok dalgası) + zincir perdesi bir oktav yukarı; (c) tier>=5'e mevcut ekran parlaması; (d) tier>=8'e tam ekran anı (0.35 zaman ölçeği 250 ms + özel jingle + ducking). Yani dört kademe, sıfırdan dörde sıçrama yok.

#### F10. bibo-bash'te yumruğun hazırlık (anticipation) evresi yok: temas 0. karede oluyor

`etki: YÜKSEK` · `iş: orta` · `oyun: bibo-bash`

**İlke.** Bir vuruş üç evredir: hazırlık (anticipation) → temas (active) → toparlanma (recovery). Hazırlık evresi hem gücü satar hem de oyuncunun gözüne 'şimdi olacak' sinyalini verir; temas anı ancak beklenen bir andan sonra gelirse 'darbe' olarak okunur. Hazırlıksız vuruş, ne kadar parçacık eklenirse eklensin, 'aniden oldu' hissi verir — çünkü sinir sistemi öngörülemeyen olayı darbe değil gürültü olarak kodlar.

**Dışarıdan kanıt.** GDKeys 'Anatomy of an Attack': Hollow Knight'ta Hornet'in dash saldırısı 15 kare hazırlık (0.5 s) + 10 kare temas + 10 kare toparlanma; throw 20+35+10. Kural: hazırlık süresi = oyuncunun tepki süresi + tetikleme süresi + zorluk tamponu; oyuncu tepki süresi 0.25 s ≈ 60 fps'de 15 kare. Animasyon zamanlaması kılavuzları da aynı deseni verir: yavaş başla (hazırlık kareleri uzun tutulur), hızlı vur (temas karesi en kısa), yavaş otur.

**Bizdeki sayı.** player_controller.gd:239 `punch()` — çağrıldığı ANDA hedef taraması ve `take_hit()` çalışıyor; `_punch_lock = 0.28` (280 ms) yalnız TOPARLANMA'yı temsil ediyor, hazırlık 0 kare. Öneri (toplam süreyi bozmadan içini bölerek): hazırlık 4 kare / 67 ms → temas 3 kare / 50 ms → toparlanma 10 kare / 167 ms = 284 ms. Hazırlık süresi mevcut 200 ms'lik `_punch_buffer`ın (satır 189) altında kaldığı için kombo zincirlemesi bozulmaz.

**Bizdeki durum.** /Volumes/ZA/Umuty/games/bibo-bash/scripts/entities/player_controller.gd:239-303. `punch()` tek bir blokta: rig'e one-shot jab veriyor, `_pulse()` ile ölçek atıyor, hedef kilidi + lunge yapıyor, isabet testini çalıştırıyor. Hedef kilidi ve lunge zanaatı iyi düşünülmüş (yorumda 50 sn'de 0 isabet ölçümü kayıtlı) ama zaman ekseninde tek nokta — evre yok.

**Yapılacak.** `punch()`'ı ikiye böl: (1) `punch()` yalnız `_punch_lock=0.28` kurar, rig'i hazırlık pozuna alır (gövde 67 ms'de geriye 8° yatar, kol geri çekilir), `create_timer(0.067)` kurar; (2) timer'ın callback'i hedef kilidi + lunge + `take_hit()` + `emit_impact()` çalıştırır. Iskalamada hazırlık yine oynar (oyuncu hatasını görür). Hazırlık evresinde rig'e küçük bir ANTICIPATION ezmesi (0.96, 1.04, 0.96) ver — yönü temas ezmesinin TERSİ olsun.

#### F11. iOS'ta vibrate_handheld süresi yok sayılıyor: özenle ayarlanmış 12-45 ms'lik haptik değerleri iPhone'da tek tip uzun uğultuya dönüşüyor

`etki: YÜKSEK` · `iş: orta` · `oyun: tüm oyunlar (öncelik bibo-bash, bibo-market)`

**İlke.** Haptik, görsel ve sesle AYNI ANDA ve AYNI KARAKTERDE gelmelidir: keskin ve kısa görsel → kısa ve keskin dokunuş; ağır ve yavaş görsel → daha güçlü ve uzun dokunuş. Süre kontrolü kaybolduğunda haptik bilgi taşıyan bir kanal olmaktan çıkıp sürekli gürültüye dönüşür ve oyuncular ilk iş olarak titreşimi kapatır — yani en pahalı duyusal kanal ölür.

**Dışarıdan kanıt.** Godot'ta `Input.vibrate_handheld(duration_ms, amplitude)` Android'de `VibrationEffect.createOneShot` kullanır ve süreyi uygular; iOS'ta ise SÜRE PARAMETRESİ YOK SAYILIR, cihaz sabit bir kalıpla titrer. Topluluk eklentisi godot-haptics'in varlık gerekçesi doğrudan budur: 'Godot'un varsayılan titreşimi bazı eski Android/iOS cihazlarda fazla güçlü, çünkü titreşim süresi orada çalışmıyor'; eklenti bunun yerine light()/medium()/heavy() sunar. Apple tarafında da doğru arayüz Core Haptics'tir (transient/continuous olay, 0-1 intensity ve sharpness).

**Bizdeki sayı.** Depodaki haptik süreleri: ui_kit.gd:170 → 12 ms (7 oyunda birden, her düğme basışında) · impact_feedback.gd:38 → yumrukta 23.0 ms, kırmada 25.8 ms, boss kill'de 42.2 ms · bibo-tumble main.gd:1455/1461/1480 → 18/26/28 ms · bibo-dash → 18/26/34 ms · aurora juice.gd:224 → 16 ms varsayılan · card-royale solitaire_view.gd:366 → 12 ms. iOS'ta bu ONBEŞ farklı değer TEK BİR davranışa çöküyor.

**Bizdeki durum.** Kanal doğru tasarlanmış (olay büyüklüğüne göre ölçekli süre) ama hedef platformların birinde tasarım tamamen kayboluyor. Ayrıca `impact_feedback.gd:37` eşiği `t > 0.3` olduğu için iniş (t=0.167) haptik ALMIYOR — oysa iniş, oyuncunun saniyede birkaç kez hissettiği en sık dokunsal olaydır.

**Yapılacak.** 1) `HapticBus` adında tek bir geçit yaz: `HapticBus.tik()` / `.orta()` / `.agir()`. Android'de 10/22/45 ms'e, iOS'ta Core Haptics eklentisinin light/medium/heavy'sine eşle. 2) Tüm çağrıları (ui_kit, impact_feedback, dash, tumble, aurora, card-royale) bu geçitten geçir. 3) iOS eklentisi eklenene kadar iOS'ta yalnız `agir()` çalsın, `tik()` sessiz olsun — yanlış haptik, haptik yokluğundan kötüdür. 4) İnişe `tik()` ekle (eşiği t>0.12'ye indir).

#### F12. bibo-market'te "TİTREŞİM" ayarı ölü anahtar; diğer oyunlarda ayar üç ayrı yoldan atlanıyor

`etki: orta` · `iş: küçük` · `oyun: tüm oyunlar`

**İlke.** Ayarlar ekranındaki bir anahtarın hiçbir şeyi değiştirmemesi, oyuncunun 'bu oyun özensiz yapılmış' hükmünü verdiği en hızlı yollardan biridir; üstelik mağaza değerlendirmelerinde doğrudan yazılır. Haptik özelinde ek bir boyut var: titreşim rahatsız edici bulan oyuncu kapatamıyorsa oyunu kapatır.

**Dışarıdan kanıt.** Apple'ın haptik kılavuzunun ilk maddesi kullanıcı denetimidir; haptik niyetli kullanılmalı, aşırıya kaçılmamalı ve olayla eşleştirilmelidir. Depoda bu ilke zaten benimsenmiş (GameShell.haptic ve mini_settings.haptic içinde `SaveBus.get_value("haptic_on")` kontrolü var) ama uygulamada üç ayrı yerde atlanıyor.

**Bizdeki sayı.** Denetim sonucu — ayarı OKUYAN yollar: game_shell.gd:77, mini_settings.gd:28 (5 oyunda). Ayarı ATLAYAN doğrudan çağrılar: addons/umuty_engine/scripts/ui_kit.gd:170 (7 oyunda birden, yalnız `OS.has_feature("mobile")` kontrolü var), impact_feedback.gd:38, bibo-dash main.gd:1208 ve :1263, bibo-dash player_runner.gd:141 ve :170, aurora juice.gd:224 (yalnız `muted` bakıyor). bibo-market'te gameplay kodundan `GameShell.haptic()` çağrısı sayısı: SIFIR — ama ayar ekranı game_shell.gd:254'te anahtarı gösteriyor.

**Bizdeki durum.** bibo-market kullanıcısı ayarlar ekranında 'TİTREŞİM: AÇIK' görüyor; oyun hiç titreşmiyor. bibo-bash kullanıcısı 'TİTREŞİM: KAPALI' yapıyor; her düğme basışında (ui_kit.gd:170) ve her isabette (impact_feedback.gd:38) telefon yine titriyor. İki oyunda da anahtar yalan söylüyor.

**Yapılacak.** 1) `Input.vibrate_handheld` çağrısını depoda TEK bir yerde (HapticBus) bırak, diğer 9 çağrı noktasını sil. 2) HapticBus içinde `SaveBus.get_value("haptic_on", true)` kontrolü tek noktada olsun. 3) tools/qa altına bir denetim betiği ekle: `grep -rn 'vibrate_handheld' games/*/scripts games/*/addons` HapticBus dışında sonuç verirse test başarısız olsun (regresyon kilidi). 4) bibo-market'e gerçek haptik olayları bağla (seçim 8 ms, birleşme 14 ms, satış 20 ms, gün sonu 40 ms).

#### F13. Sanal çubukta ölü bölge yok ve taban sabit; basma anında değer sıçrıyor

`etki: orta` · `iş: küçük` · `oyun: bibo-bash`

**İlke.** Dokunmatik çubukta ölü bölgenin işi parmağın istemsiz mikro-hareketini filtrelemektir; ölü bölge olmadan karakter oyuncu 'durdum' sanırken sürünmeye devam eder ve bu, kontrol hissini doğrudan bozar. İkinci mesele taban konumu: sabit tabanlı çubukta oyuncu başparmağını her seferinde aynı noktaya koymak zorundadır; ekrana bakmadan oynanan bir oyunda bu, sürekli küçük yönelme hataları üretir.

**Dışarıdan kanıt.** Sektör pratiği: iç ölü bölge %5-8 (istemsiz hareket filtresi), dış doyum bölgesi %95-98 (tam menzile ulaşılabilsin diye). Modern mobil oyunlarda tercih edilen kalıp dinamik/kayan (floating) tabandır: taban parmağın ilk dokunduğu yerde belirir, başparmak yerleşimi serbest kalır ve arayüz kalabalığı azalır. Ayrıca parmağın azami yarıçapın ötesine kaymasına izin verilip çıkış kırpılmalıdır.

**Bizdeki sayı.** /Volumes/ZA/Umuty/games/bibo-bash/scripts/ui/virtual_joystick.gd:38 `value = off / max_radius` — iç ölü bölge %0, dış doyum %100 (yalnız `max_radius`ta kırpma var). Taban: `size = Vector2(240,240)` sabit konumlu, `max_radius = 90.0`. Basma anında `_update(event.position)` çağrıldığı için 240 px'lik alanın kenarına dokunmak değeri ANINDA 1.0'a fırlatıyor. Hedef: iç ölü bölge 0.08, dış doyum 0.92, ölü bölge sonrası yeniden normalleştirme, dinamik taban.

**Bizdeki durum.** player_controller.gd:176'da `dir.length() > 0.05` yazılımsal bir %5 kapısı var ama bu yalnız `moving` bayrağını etkiliyor — çubuk GÖRSELİ (kırmızı topuz) ölü bölge içinde bile hareket ediyor, yani oyuncu 'ittim' görüyor ama karakter durmuş oluyor. Görsel ile davranış çelişiyor. Ekran karesinde (docs/qa/baselines/bibo-bash__main.png) çubuk sol altta sabit halka olarak duruyor.

**Yapılacak.** virtual_joystick.gd `_update()` içinde: `var m := off.length()/max_radius; if m < 0.08: value = Vector2.ZERO else: value = off.normalized() * clampf((m-0.08)/(0.92-0.08), 0.0, 1.0)`. Basma anında tabanı parmağa taşı (`_base = event.position`) ve `_draw()`'da tabanı `_base`'ten çiz. player_controller.gd:176'daki 0.05 kapısını kaldır (artık çubuk kendi filtreliyor). Ayrıca ayarlara 'çubuk hassasiyeti' ekle.

#### F14. Engine.time_scale dört ayrı yerden yarışıyor; koşulsuz geri yükleme devam eden bir yavaşlamayı kesiyor

`etki: orta` · `iş: orta` · `oyun: bibo-bash`

**İlke.** Zaman ölçeği küresel bir kaynaktır ve küresel kaynaklar tek sahipten yönetilmelidir. Birden çok sistem aynı anda yazdığında sonuç deterministik olmaz: aynı vuruş bazen 100 ms donar, bazen hiç donmaz. Oyun hissinin en temel şartı TEKRARLANABİLİRLİKtir — aynı girdi aynı hissi vermezse oyuncu sistemi öğrenemez ve 'bozuk' der.

**Dışarıdan kanıt.** Depoda hit-stop için `create_timer(..., ignore_time_scale=true)` doğru kullanılmış (impact_feedback.gd:51) — yani yazarlar tuzağın farkında. Ama koruma yalnız `_restoring` bayrağıyla ve yalnız ImpactFeedback içinde; dışarıdaki iki yazıcı bu bayrağa hiç bakmıyor.

**Bizdeki sayı.** Yazıcılar: impact_feedback.gd:50 (0.0, hit-stop) · impact_feedback.gd:60 (0.35, 250 ms slow-mo) · hype_system.gd:50 (0.55, 180 ms, her 10'lu kombo) · boss_actor.gd:54 (0.3). Geri yükleyiciler: impact_feedback.gd:53 ve :64 (`_restoring` kontrollü) · hype_system.gd:52 (KOŞULSUZ `Engine.time_scale = 1.0`) · boss_actor.gd:56 (koşulsuz). Yani 4 yazıcıdan 2'si koşulsuz geri yüklüyor. Çakışma penceresi: kombo-10 yavaşlaması 180 ms sürüyor, kill yavaşlaması 250 ms — 10'lu kombonun boss öldürmeyle çakışması bibo-bash'in normal akışında sık.

**Bizdeki durum.** Somut senaryo: oyuncu 10'lu kombo yapıyor (time_scale=0.55, timer 180 ms), 60 ms sonra boss'u öldürüyor (hit-stop 104 ms + 120 ms sonra slow-mo 0.35 / 250 ms). Kombonun 180 ms'lik timer'ı dolduğunda koşulsuz `time_scale=1.0` yazıyor ve boss ölüm yavaşlamasını yarısında kesiyor. Aynı vuruş bir sonraki sefer tam oynuyor. Oyun 'bazen takılıyor' hissi veriyor.

**Yapılacak.** `TimeScaleBus` autoload'u yaz: `iste(id: String, scale: float, süre: float, oncelik: int)`. İçeride etkin isteklerin listesini tut, uygulanan ölçek = en düşük scale; bir istek bitince kalanların en düşüğüne dön, hiç kalmazsa 1.0. Dört çağrı noktasını da bu geçide taşı ve `Engine.time_scale`'e doğrudan yazmayı tools/qa denetim betiğiyle yasakla. Öncelik sırası: kill(3) > slam(2) > kombo(1) > hit(0).

#### F15. Kamera tepkisi adım fonksiyonu ve olaya göre karakter değiştirmiyor; FOV her olayda aynı yönde 348 ms sürüyor

`etki: orta` · `iş: orta` · `oyun: bibo-bash, bibo-market`

**İlke.** Kamera, olayın türünü YÖNÜYLE anlatır: darbede içeri dalış (dolly-in / FOV daralması) 'çarptı' der, hızlanmada dışarı açılma 'hızlandım' der. Aynı yön her olayda kullanılırsa kamera bilgi taşımayı bırakır ve yalnız gürültü ekler. İkincisi: kameranın tepkisi de bir animasyondur — sıçrama 0 karede olursa titreme gibi, çok yavaş sönerse mide bulandırıcı okur.

**Dışarıdan kanıt.** Eiserloh'un trauma modeli iki şey söyler: (1) sarsıntı trauma² veya trauma³ ile üstel ölçeklenmeli (trauma .30/.60/.90 → %3/%22/%73), (2) yer değiştirmeler pürüzsüz olsun diye rastgele değil GÜRÜLTÜ FONKSİYONUYLA sürülmeli — böylece sarsıntı sürekli ve yumuşak olur. Yumuşatma ağırlığı için verilen referans: 60 fps'de 0.01 = yavaş, 0.1 = makul hızlı, 0.5 = aşırı hızlı.

**Bizdeki sayı.** camera_rig.gd: `fov = _base_fov + _fov_kick` ve `_fov_kick = lerpf(_fov_kick, 0.0, delta*8.0)` → sıçrama 1 karede (0 ms), %95 sönüm 349 ms. Değerler: yumruk +5.00°, kırma +5.75°, iniş +3.50°, boss kill +10.25° — hepsi AYNI YÖNDE (dışarı, yani zoom-out). Sarsıntı: `h_offset/v_offset = ±trauma²*0.6`, `rotation.z = ±trauma²*0.06 rad` → yumrukta ±0.454°, boss kill'de ±1.609°; tavan 0.06 rad = 3.44°. Gürültü fonksiyonu yok, `randf_range` kullanılıyor (kare kare bağımsız → tırtıklı).

**Bizdeki durum.** Trauma modeli doğru kurulmuş (trauma², doğrusal sönüm 1.6/s, `maxf` ile kick istiflenmiyor) ve dönüş bileşeni de var — bu iyi. Eksikler: (a) rastgelelik gürültü yerine kare-bağımsız `randf_range`, (b) FOV yönü olaya göre ayrışmıyor, (c) FOV sıçraması anlık, (d) bibo-market'te bu sistemin hiçbiri yok.

**Yapılacak.** 1) `randf_range` yerine `FastNoiseLite` ile üç ayrı tohumlu gürültü kanalı (x, y, roll) kullan; `noise.get_noise_1d(zaman * 28.0 + tohum)` — 28 Hz gürültü frekansı elde etsin. 2) `fov_kick(deg, sure)` imzasına yön işareti ekle: darbede -3.0° (içeri dalış, 70 ms'de var, 180 ms'de geri), hızlanmada +4.0°. 3) FOV'un gidiş evresini 70 ms'lik bir tween'e bağla (anlık sıçrama yerine). 4) bibo-market'e minimum sürüm: yalnız `_cam.h_offset/v_offset` üstünden 0.18 trauma + yönlü itme.

#### F16. bibo-market efekt kütüphanesinin 10 tasarlanmış olayından yalnız 1'ini kullanıyor; kütüphane hazır, bağlantı yok

`etki: orta` · `iş: orta` · `oyun: bibo-market (kütüphane tüm oyunlarda ortak)`

**İlke.** 'Olay başına tasarlanmış efekt' kuralı şudur: oyuncu efekti gördüğü an ne olduğunu ANLAMALIDIR — ses kapalıyken bile. Aynı şekli her olaya vermek, oyunun görsel dilini tek kelimeye indirir. Bu, parçacık SAYISI meselesi değil, YÖN DAĞILIMI ve ömür-boyu renk/boyut meselesidir: cam yatay fırlar, toz yere yayılır, ödül yukarı süzülür.

**Dışarıdan kanıt.** Depodaki /Volumes/ZA/Umuty/games/bibo-market/addons/umuty_engine/scripts/fx_library.gd bu ilkeyi zaten eksiksiz uygulamış: 10 olay (darbe, cam, ahşap, metal, taş, ödül, patlama, iniş, kritik, hız), her biri için yön dağılımı, iki kademeli enkaz (az iri + çok ince), flaş karesi (0.10 s) ve şok dalgası. Mobil parçacık bütçesi açısından da güvenli: yayıcı başına 200-500 ve ömür 2 s altı önerilirken en pahalı olay 'patlama' 46+8=54 parçacık ve 1.6 s ömür.

**Bizdeki sayı.** Kullanım denetimi: bibo-market'te FxLibrary çağrısı YALNIZCA eski `Vfx.burst()` geçidi üzerinden (systems/vfx.gd, 4 şekli 4 olaya eşliyor) ve pratikte `"star" → "odul"` yolu kullanılıyor. Yani 10 tasarlanmış olaydan 1'i etkin, %90'ı ölü sermaye. Birleşme, satış, keşif, restorasyon, kilitlenme, fırın, fide — yedi ayrı olay ekranda AYNI görünüyor. Flaş şiddeti ölçümle 0.62 alfaya kısılmış (kadran vurgu oranı tavanı 0.05), yani kalibrasyon da yapılmış.

**Bizdeki durum.** systems/vfx.gd'nin kendi yorumu durumu itiraf ediyor: 'bu geçit yalnız geriye dönük uyumluluk içindir ve niyeti (hangi olay) taşımaz. Yeni kod doğrudan FxLibrary.oynat() çağırmalı.' Ama bibo-market'te doğrudan `FX.oynat()` çağrısı yok — geçiş tamamlanmamış. Ek risk: FxLibrary tamamen `GPUParticles3D` üstüne kurulu ve iki oyun da `gl_compatibility` renderer kullanıyor (project.godot:30-31); Compatibility yolunda GPU parçacıkları tarihsel olarak sessizce yayılmama sorunları yaşamıştır ve CPUParticles3D'ye geri düşüş yolu FxLibrary'de yok.

**Yapılacak.** 1) bibo-market'teki her olayı kendi FxLibrary olayına bağla: birleşme→'kritik', satış→'odul', keşif→'odul'+halka, fırın→'metal', fide→'inis', kilitlenme→alçalan gri 'tas'. 2) FxLibrary'ye `DeviceProfile.is_mobile()` ve renderer kontrolüyle CPUParticles3D geri düşüşü ekle — VFX katmanının tamamı tek bir düğüm türüne bağlı olmamalı. 3) Gerçek Android/iOS cihazda parçacıkların yayıldığını doğrulayan bir QA adımı ekle (ekran karesi karşılaştırması docs/qa/baselines altında zaten var, oraya bir 'birleşme anı' karesi ekle).

#### F17. Ekran karesi denetimi: bibo-market'te iki HUD paneli üst üste biniyor ve tahta kontrastı düşük

`etki: orta` · `iş: orta` · `oyun: bibo-market`

**İlke.** Oyun hissi yalnız zaman ekseninde değil, uzamsal okunurlukta da yaşar. Üst üste binen arayüz katmanları oyuncuya 'bu yazılım bitmemiş' der; düşük kontrastlı tahta ise 'hangi kare boş, hangi kare dolu' sorusunu her hamlede yeniden sordurur ve karar hızını düşürür. Bu iki sorun, ne kadar juice eklenirse eklensin altındaki hissi kurtarmaz — çünkü juice zaten çalışan bir şeyin üstüne eklenir.

**Dışarıdan kanıt.** Royal Match çözümlemelerinde altı çizilen nokta: arayüz animasyonları oyunun sadeliğini, cilasını ve odağını İLETME aracıdır; ince numaralar fark edilmeden geri bildirim taşır. Ters yönde: fark edilen bir arayüz hatası (çakışan panel) tek başına tüm cila algısını siler. Ayrıca abartılı geri bildirimin altındaki tasarımı kurtarmadığı, hatta tatmini düşürdüğü uyarısı da kayıtlı.

**Bizdeki sayı.** docs/qa/baselines/bibo-market__main.png (720×1280) incelendi: üstteki 'GÜN 1 — MÜŞTERİ 0/5' paneli (yaklaşık y=18..80) ile altındaki 'JETON 0 · HAMLE 6 · EN İYİ ÜRÜN T1' çubuğu (yaklaşık y=85..125) yatayda çakışıyor — ikinci çubuğun sol ucu birinci panelin altında kalıyor ve 'JETON' etiketi kısmen kesiliyor. Tahtada 5×5=25 hücrenin yalnız 7'si dolu; dolu hücrelerdeki eşyalar hücre alanının kabaca %40-50'sini kaplıyor (rakip birleştirme oyunlarında bu oran %70-85'tir). Hücre zemini iki ton koyu yeşil, birbirinden ~%8 parlaklık farkıyla ayrılıyor.

**Bizdeki durum.** HUD katmanlaması: hud_market.gd `_toast` ve gün/müşteri paneli ayrı öğeler ve konumları sabit sayılarla verilmiş; hud_backdrop.gd (72 satır) bibo-bash'teki `_sync_backdrop` kalıbının küçültülmüş hâli ama market'te çakışmayı önleyen dikey istifleme yok. Eşya ölçeği `_fit_model(FOOD_PATHS[tier], Vector3(1.1, 1.0, 1.1))` (main.gd:918) ile 1.1 birim kutuya sığdırılıyor; CELL=1.6 → eşya kutusu hücrenin %69'u ama modelin kendi AABB'si kutuyu doldurmadığı için ekranda daha küçük okuyor.

**Yapılacak.** 1) Üstteki iki HUD öğesini tek bir dikey VBoxContainer'a al, sabit y değerlerini kaldır — çakışma yapısal olarak imkânsız hâle gelsin. 2) `_fit_model` kutusunu 1.1 → 1.34 yap (hücrenin %84'ü) ve `_hero_pass` kenar ışığını koru — eşya siluetini büyütmek en ucuz okunurluk kazancı. 3) Boş hücre ile dolu hücre arasına parlaklık değil DOKU farkı koy (boş hücreye hafif içe gölge), çünkü %8 parlaklık farkı güneş altındaki telefonda kayboluyor. 4) Bu üç değişikliği yaptıktan sonra baseline karesini yenile.

#### F18. Girdi gecikmesi zinciri sağlam — sorun gecikme değil TEPKİ GENLİĞİ; bunu ölçen bir test yok

`etki: orta` · `iş: orta` · `oyun: bibo-market, bibo-bash (altyapı tüm oyunlar)`

**İlke.** Oyun hissi tartışmalarında en sık yapılan yanlış teşhis 'gecikme' demektir. Gecikme ölçülebilir bir şeydir ve düzeltilmesi kolaydır; genlik (tepkinin büyüklüğü ve kanal sayısı) ise ölçülmediği için hep tahminle konuşulur. İkisini ayırmadan yapılan her iyileştirme rastgeledir.

**Dışarıdan kanıt.** Hedef bandı bellidir: toplam girdi gecikmesi 100 ms altı 'iyi' (Super Meat Boy, Hollow Knight), 160 ms üstü fark edilir. Dokunmatikte üst düzey telefonlar dokunma olayını 20-30 ms'de işler; dokunmanın kendisi 24 ms altında algılanamaz, sürükleme 25 ms üstünde bozulur. Yani modern donanımda yazılım tarafı 1-2 kare içinde cevap veriyorsa gecikme SORUN DEĞİLDİR.

**Bizdeki sayı.** Ölçülen zincir — bibo-market: `_unhandled_input` `InputEventScreenTouch.pressed` (BASMA anında, bırakmada değil — main.gd:2236) → aynı karede `tap_cell` → aynı karede tween başlıyor. Yazılım gecikmesi ≈ 1 kare (16.7 ms), donanımla birlikte 37-47 ms. bibo-bash: hud.gd:166 `b.button_down` sinyali (Godot'un varsayılan `pressed` sinyali BIRAKMADA tetiklenir; burada doğru olan `button_down` seçilmiş) → `Input.action_press` → `_physics_process` içinde `is_action_just_pressed`. Ek gecikme ≤1 fizik karesi. İkisi de 100 ms hedefinin çok altında. Buna karşılık TEPKİ GENLİĞİ: market'te birleşmede 3 kanal, bash'te yumrukta hit-stop dahil olmadığı için etkin 5 kanal.

**Bizdeki durum.** Bu, depoda DOĞRU yapılmış ve korunması gereken bir şey — raporun geri kalanındaki tüm bulgular genlik tarafındadır. Ancak repoda gecikmeyi de genliği de ÖLÇEN hiçbir otomatik test yok; docs/qa/baselines yalnız durağan ekran karesi karşılaştırması yapıyor. Yani bir sonraki değişiklik `button_down`'ı `pressed`'e çevirse (tipik bir düzeltme sırasında olabilir) kimse fark etmez.

**Yapılacak.** 1) tools/qa altına `feel.py` ekle: her oyunun kritik anını (market birleşme, bash yumruk) headless çalıştır, olaydan sonraki 400 ms boyunca şunları say — kaç ayrı ses oynatıldı, `Engine.time_scale` kaç ms 1.0'ın altındaydı, kaç parçacık düğümü doğdu, kamera ofseti tepe değeri kaç piksel, haptik çağrısı yapıldı mı. Bunları docs/qa/baselines/_thresholds.json yanına `_feel.json` olarak dondur. 2) `grep` tabanlı regresyon kilitleri ekle: `Button.pressed` sinyaline oyun-içi eylem bağlanmasın, `vibrate_handheld` yalnız HapticBus'ta olsun, `Engine.time_scale`'e yalnız TimeScaleBus yazsın. 3) Her oyunun 'imza anı' için ayrı bir baseline ekran karesi çek (şu an yalnız menü/açılış kareleri var).

<details><summary>Kaynaklar (41)</summary>

- <https://link.springer.com/chapter/10.1007/978-3-319-20681-3_13>
- <https://www.researchgate.net/publication/341354128_Latency_Guidelines_for_Touchscreen_Virtual_Button_Feedback>
- <https://www.dxomark.com/the-importance-of-touch-to-display-response-time-in-gaming/>
- <https://blog.gamebench.net/touch-latency-benchmarks-iphone-xs-max-galaxy-note-10>
- <https://www.nngroup.com/articles/response-times-3-important-limits/>
- <https://gdkeys.com/keys-to-combat-design-1-anatomy-of-an-attack/>
- <https://www.rivalslib.com/workshop_guide/art/anticipation_action_recovery.html>
- <https://sunstrikestudios.com/en/blog/timing_in_animation/>
- <https://salivity.github.io/game-development/article/maximizing-game-feel-in-action-game-development>
- <https://www.ssbwiki.com/Hitlag>
- <https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/>
- <https://critpoints.net/2017/05/17/hitstophitfreezehitlaghitpausehitshit/>
- <https://playbooks.com/skills/dylantarre/animation-principles/squash-stretch-mastery>
- <https://rebusfarm.net/blog/squash-and-stretch-in-animation-the-essential-principle-for-lifelike-motion>
- <https://archive.org/stream/GDC2016Eiserloh/GDC2016-Eiserloh_djvu.txt>
- <http://www.mathforgameprogrammers.com/gdc2016/GDC2016_Eiserloh_Squirrel_JuicingYourCameras.pdf>
- <https://dl.acm.org/doi/abs/10.1145/3311350.3347171>
- <https://dl.acm.org/doi/10.1145/3613904.3642656>
- <https://www.sciencedirect.com/science/article/pii/S1875952118300879>
- <https://www.wayline.io/blog/the-juice-problem-how-exaggerated-feedback-is-harming-game-design>
- <https://www.bloodmooninteractive.com/articles/juice.html>
- <https://medium.com/ironsource-levelup/design-deep-dive-02-royal-match-948f7af96f04>
- <https://www.funovus.com/blogs/royal-match-dominates-match-3-what-can-all-designers-learn/>
- <https://sensemitter.com/blog/how-royal-match-redefined-success-without-breaking-trust/>
- <https://www.gamedeveloper.com/audio/the-power-of-pitch-shifting>
- <https://sfxengine.com/blog/sound-design-for-games>
- <https://generalistprogrammer.com/tutorials/game-sound-design-complete-audio-production-guide-2025>
- <https://developer.apple.com/design/human-interface-guidelines/playing-haptics>
- <https://developer.apple.com/design/human-interface-guidelines/designing-for-games>
- <https://saropa.com/articles/2025-guide-to-haptics-enhancing-mobile-ux-with-tactile-feedback>
- <https://github.com/kyoz/godot-haptics>
- <https://github.com/godotengine/godot-proposals/issues/9582>
- <https://docs.godotengine.org/en/stable/classes/class_input.html>
- <https://bugnet.io/blog/fix-godot-gpu-particles-not-rendering-mobile>
- <https://bugnet.io/blog/fix-godot-particle-process-material-flicker-mobile>
- <https://godotengine.org/releases/4.3/>
- <https://docs.godotengine.org/en/stable/tutorials/3d/particles/index.html>
- <https://scriptsforunity.com/blog/touch-input-best-practices-unity/>
- <https://cursa.app/en/page/touch-controls-for-mobile-games-input-patterns-and-feedback>
- <https://m3.material.io/styles/motion/easing-and-duration/tokens-specs>
- <https://en.wikipedia.org/wiki/Semitone>

</details>

---

## EKSİK KALAN AÇILAR

Tarama 19 ajanla planlandı, 6'sı tamamlandı, 13'ü oturum limitine takıldı. Tamamlananlar
kapsamın en ağır kısmıydı (95 bulgu); yine de şunlar yapılmadı ve yapılacak:

| Açı | Ne soracaktı |
|---|---|
| Geri dönüş ve etik | Günlük giriş/seri kancaları karanlık desene kaymadan nasıl kurulur |
| Zorluk ve akış | Akış kanalı — sıkılma ile kaygı arasındaki bant nerede kırılıyor |
| Ses tasarımı | Katmanlı ses, perde kaydırma, kombo yükselişi |
| Tür kıyası (kalan 7 oyun) | Her oyunun kendi türündeki piyasa standardına uzaklığı |
| Tek tek oyun teşhisi (8 oyun) | Oyun başına ayrı tam tarama |

**Not:** Ses açısının bir kısmı F ve B içinde çıktı (düşüşte tek katman, sabit perde,
üstelik yanlış anda — B8). Tür kıyasının bibo-market kısmı E olarak tamamen yapıldı.

Kalan ajanlar `resumeFromRunId: wf_a100c0d0-49f` ile sürdürülebilir; tamamlanan 6'sı
önbellekten döner, yalnız eksik 13'ü yeniden koşar.

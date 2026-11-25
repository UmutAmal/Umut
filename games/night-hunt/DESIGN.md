# Night Hunt — tasarım şartnamesi

> **Bu belge koddan ÖNCE yazıldı.** Okey projesinde tersini yaptım (önce kod, sonra
> araştırma) ve üç kez baştan yazmak zorunda kaldım. Bu projede sıra doğru.

## Referans ve hukuki sınır

Referans: *Shoot Die Repeat* (Heseri Games) — kullanıcının gönderdiği iki ekran
görüntüsü. Ekran görüntülerinden okunan yapı:

| unsur | referansta |
|---|---|
| Bakış | 2B yan kesit, piksel sanat |
| Oyuncu | takım elbiseli adam, pompalı tüfek, sağa nişan alıyor |
| Düşman | yeşil kafalı zombi, **ragdoll** (biri havada geriye savruluyor) |
| Zemin | bloklu, basamaklı beton |
| Arka plan | mavi şehir silueti, bulanık katmanlar (paralaks) |
| HUD | sol üstte fişek sayacı, üstte altın sayacı |
| Çevre | TNT sandıkları, kum torbaları |
| Vaat | "Shoot Zombies and other mobs as you fight to escape" |

**HUKUKİ SINIR — koda bağlı kural:** mekanikler (nişan al, vur, ragdoll, dalga
savunması, kaçış) korunamaz ve serbesttir. **Sanat, ad, karakter tasarımı, ses ve
metin KOPYALANMAZ.** Bizim temamız kurtadam/vampir; tüm varlıklar ya kod-çizimli
ya CC0. Referansın piksel üslubu da taklit edilmez — kendi üslubumuz olacak.

## Rakipten üstün olacağımız yer

Referans basit: zombiler yürür, vurursun, ragdoll olur. Bizim farkımız **ragdoll'un
ölümden önce de yaşaması**:

1. **AKTİF RAGDOLL** — düşman yaşarken de fizik gövdedir; uzuvlarına tork
   uygulanarak yürütülür. Vurulunca tork azalır, sendeler, tökezler. Ölünce tork
   tamamen kesilir → saf ragdoll. Referansta düşman ya "yürüyen sprite" ya "ölü
   ragdoll"; arası yok.
2. **UZUV HASARI** — bacağından vurulan topallar, kolundan vurulan silahını
   düşürür. Nereye vurduğun önemli olur; bu, nişan almayı KARAR haline getirir.
3. **GECE/GÜNDÜZ** — vampir gündüz zayıf, kurtadam gece güçlü. Tema mekaniğe
   bağlanır, dekor olmaz.
4. **ÇEVRE SİLAH** — patlayıcı varil, düşen kiriş, elektrik hattı. Mermi kısıtlı
   olduğu için çevreyi kullanmak gerçek bir strateji.

## Teknik çekirdek

- **Aktif ragdoll:** `RigidBody2D` uzuvlar + `PinJoint2D` eklemler. Yaşarken her
  uzva hedef açıya doğru PD (oransal-türevsel) tork uygulanır; can azaldıkça tork
  katsayısı düşer → sendeleme kendiliğinden ortaya çıkar, ayrı animasyon gerekmez.
- **Ölüm:** tork katsayısı 0. Ekstra kod yok; ragdoll zaten fizik.
- **Sanat:** kod-çizimli (Card Royale ve Okey'de işe yarayan yol) + CC0 ses.
- **Godot 4.6, gl_compatibility**, dikey değil YATAY (referans gibi).

## v1.0 kapsamı

| var | yok (v1.1) |
|---|---|
| Aktif ragdoll düşman | çok oyunculu |
| Uzuv hasarı | seviye editörü |
| 3 silah (tabanca, pompalı, tüfek) | kozmetik dükkânı |
| Gece/gündüz mekaniği | başarımlar |
| Patlayıcı varil + düşen kiriş | |
| 20 el yapımı seviye + sonsuz kip | |
| Skor, en iyi skor, çetele | |

## Ölçülecekler (kod yazılmadan tanımlandı)

Okey'de öğrendiğim ders: **özellik yazmak onun çalıştığı anlamına gelmez.** Bu
projede baştan ölçülecekler:

1. `ragdoll_test` — uzuv sayısı, eklem sayısı, ayakta kalma süresi (yaşayan düşman
   kendiliğinden düşmemeli)
2. `damage_test` — bacak vurulunca hız düşüyor mu, kol vurulunca silah düşüyor mu
3. `balance_test` — 200 otomatik oturum: ortalama hayatta kalma, mermi/öldürme oranı
4. `look.py` — sanat yönü göstergeleri (doygunluk, patlama, gölge)

---

# ÖLÇÜM KARŞILAŞTIRMASI (2026-09-30)

Bu belge koddan önce yazıldı ve iyi yazıldı. Ama "yazıldı" ile "çalışıyor"
arasındaki farkı ancak ölçüm kapatır. Yukarıdaki dört üstünlük iddiası
`tools/qa/denge_nh.py` ile tek tek sınandı.

## 1. Aktif ragdoll — ÇALIŞIYOR

`balance_test.gd` zaten bunu ölçüyor: ayakta kalma, kafa açısı, ilerleme,
zemine gömülme. Dördü de geçiyor.

## 2. Uzuv hasarı — İDDİA ÇÜRÜDÜ, SONRA ONARILDI

> *"Bacağından vurulan topallar, kolundan vurulan silahını düşürür. Nereye
> vurduğun önemli olur; bu, nişan almayı KARAR haline getirir."*

**Ölçüldü:** dört saf nişan politikası, üç tohum, aynı hareket kuralı.

| politika | dalga (ortanca) | öldürme | hiç ölmeyen |
|---|---|---|---|
| kafa | 13,0 | 122 | 3/3 |
| gövde | 6,0 | 33 | 0/3 |
| kol | 4,0 | 19 | 0/3 |
| **bacak** | **3,0** | **10** | 0/3 |

Üç tohumda da hiç çakışma yok — tam sıralı. Karma politika (uzakta kafa,
yakında bacak) bile saf kafanın altında kaldı (9/60). **Bacağın işe yaradığı
tek bir durum yoktu:** nişan bir karar değil, tek doğru cevaptı.

**Sebep ayar değil yapıydı.** Düşmanın hızı zaten `can/azami_can` ile
ölçekleniyor; kafa 3,0× hasar verdiği için **kafaya vurmak bacağa vurmaktan
daha hızlı yavaşlatıyordu.** Üstelik bacağı işlevsiz bırakmak için gereken
~4 isabet, düşmanı öldürmeye zaten yetiyordu — ve ölü düşmanın hızı sıfırdır.
Genel kural (`STUDYO_STANDARDI.md` §2.3d): *bir yavaşlatma mekaniği,
öldürmekten ucuz olmadıkça öldürmeye yenilir.*

**Onarım:** bacak isabeti artık `limb_hp` aşınmasını beklemez; tek isabet
anında kısa ve TAZELENEMEZ bir topallama uygular (1,2 sn %55, ardından 1,5 sn
bağışıklık). Bacak artık "öldürmenin yavaş hâli" değil, ayrı bir şey satıyor:
**ucuza zaman.**

Onarımın tamamı üç parça (topallatma · dalga sabrı · asgari yaklaşma hızı)
ve etkisi 5 tohumla ölçüldü:

| ölçüt | önce | sonra | eşik |
|---|---|---|---|
| baskınlık | 2,17× | **1,12×** | ≤2,00× |
| yayılım | %77 | %67 | ≥%20 |
| kilitlenen koşu | 3/3 | **0/5** | 0 |

| politika | dalga (ortanca) | öldürme | hiç ölmeyen |
|---|---|---|---|
| kafa | 9,0 | 68 | 2/5 |
| karma | 8,0 | 52 | 1/5 |
| gövde | 5,0 | 23 | 0/5 |
| kol | 4,0 | 20 | 0/5 |
| bacak | 3,0 | 10 | 0/5 |

Kafa hâlâ en güçlü TEK politika; iddia "kafa artık en iyi değil" DEĞİL,
"öteki seçeneklerin de geçerli olduğu bir aralık açıldı"dır. Karma, kafanın
%12 yakınında — yani nişanı duruma göre değiştirmek artık gerçek bir alternatif.

> **ÖLÇÜM UYARISI — 3 tohum bu oyun için az.** Aynı yapılandırmada aynı
> tohum koşudan koşuya çok oynuyor (kafa · 20260801: 14 → 5 → 13 dalga).
> Fizik kaotik ve tek bir erken ölüm ortancayı taşıyor. Bir ara ölçümde
> karma politika saf kafayı geçmişti (10 vs 9); sonraki koşuda geçmedi
> (10 vs 13). **O "karma en iyi" sonucu gürültüydü ve burada düzeltiliyor.**
> Karar yapısına dair güvenilir olan şey, marjı geniş olanlar: yayılım
> (%69–85, eşik %20) ve baskınlığın 2,17'den 1,30'a inmesi.

**Kol vaadi HÂLÂ KARŞILIKSIZ.** Düşmanların silahı yok, düşürülecek bir şey
de yok; kodun kendi yorumu bunu kabul edip vaadi "vurulan kol sarkar"a
çevirmiş. Yani kola nişan almanın oyunsal etkisi sıfır, geriye 0,6× hasar
cezası kalıyor — stratejik olarak her zaman yanlış seçim. **Karar:** ya
düşmanlara menzilli saldırı verilip kol gerçek bir hedef yapılır, ya da
vaat belgeden çıkarılır. Şu hâliyle belge kodun yapmadığı bir şeyi söylüyor.

## 3. Gece/gündüz — ÇALIŞIYOR

`_night_factor()` kurtadam oranını ve hızı ölçeklendiriyor; oran zarla değil
dalgadan türetiliyor (`wave_test` bir kez "zorluk geriye düştü" deyip haklı
çıktığı için düzeltilmiş).

## 4. Çevre silahı — ÖNERMESİ KARŞILIKSIZ

> *"Mermi kısıtlı olduğu için çevreyi kullanmak gerçek bir strateji."*

**Yedek mermi sayacı YOK.** `player.gd`de şarjör dolumu `in_mag = sarjor()`
ile yapılıyor; rezerv diye bir şey yok, yani mermi sonsuz. Şarjör yalnız bir
hız sınırlayıcı (dolum süresi). `weapons.gd` başlığı tabancayı *"kısıtsız
mermi"* diye ayırt edici bir özellikle tanıtıyor — ama hiçbir silahın mermisi
kısıtlı olmadığı için o ayrım yok.

Sonuç: patlayıcı varil, kıt bir kaynakla değil yalnızca ZAMANLA yarışıyor.
**Karar:** pompalı ve tüfeğe yedek mermi eklenmeli (tabanca kasıtlı olarak
sınırsız taban silahı kalabilir), yoksa çevre silahının stratejik gerekçesi
yok. Bu iş henüz YAPILMADI.

## Ek bulgu — kilitlenme ve dalga sabrı

Dalga yalnız bütün düşmanlar ölünce ilerliyordu; yani hiç öldürmeyen oyuncu
sonsuza kadar bekleyebilirdi. Topallatma eklendikten sonra bu ölçüldü:
bacak-spam bir tohumda hiç ölmeden dalga 2'de takıldı — kaybedilemeyen ve
ilerlenemeyen bir durum. Eklenen `DALGA_SABRI`: 45 saniyeden sonra hayatta
kalan düşmanlar hızlanır (20 sn'de +%25, tavan 2,5×). Beklemek hâlâ geçerli
bir taktik ama artık bedeli var — "zaman kaynağı" ancak böyle bir kaynaktır.

**AMA BU YETMEDİ — ikinci bir kilit vardı ve sebebi farklıydı.** Hız
çarpanları ÇARPIM hâlinde birikiyor: `vigor` × `leg_ok` × topallama. Üçü
birden düşünce son düşman iki bacağı parçalanmış ve canı düşük hâlde taban
hızın **~%3'üyle** sürünüyor, oyuncuya asla ulaşmıyordu. Öfke bunu azalttı
ama çözemedi (2,5× çarpan 0,03'ü ancak 0,075 yapar). Eklenen `ASGARI_HIZ`:
bir düşman ne kadar yaralı olursa olsun taban hızın %30'undan yavaşlayamaz
(öfkeyle birlikte ölçeklenir). **Yavaşlatma bir gecikmedir, muafiyet değil.**
Topallatma (%45) bu tabanın üstünde olduğu için mekanik bozulmaz; taban
yalnız ağır yaralı düşmanlarda devreye girer. Ölçüm: kilitlenen koşu 3/3 → 0/5.

## Ölçüm uyarısı — bu oyun uzun koşularda DETERMİNİSTİK DEĞİL

Aynı tohum, aynı kod, `bacak · 20260801`: bir koşuda dalga 4'te ölüyor,
ötekinde dalga 2'de takılıyor. Kaotik bir ragdoll simülasyonunda beklenen —
prensipte deterministik ama 36.000 karede en küçük kayan nokta farkı üstel
büyüyor. (Depodaki "night-hunt deterministik yapıldı" notu KISA görsel
yakalamalar için geçerli; uzun fizik koşuları için değil.)

**Pratik kural:** bu oyunda tek koşu da tek tohum da hiçbir şey kanıtlamaz.
En az 5 tohum kullan ve yalnız MARJI GENİŞ sonuçlara güven. Kilitlenme ise
varlık/yokluk sorusu olduğu için tek örnekle kanıtlanır — geçit onu bu yüzden
koşu bazında sınar, ortanca üzerinden değil.

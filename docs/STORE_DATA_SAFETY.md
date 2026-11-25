# Mağaza Veri Beyanları — Play "Veri Güvenliği" ve Apple Gizlilik Etiketi

Bu belge, iki mağaza konsolunda **tek tek işaretlenecek cevapları** verir.
Tahmin yok: her cevabın altında koddan gelen dayanağı yazılı.

> **Neden ayrı bir belge:** Play ve Apple bu formu uygulama YÜKLENİRKEN
> doldurtur ve yanlış beyan sonradan **uygulamanın kaldırılması** sebebidir.
> On bir oyun için on bir kez doldurulacak; hepsinin cevabı bugün AYNI, çünkü
> hepsi aynı çekirdeği kullanıyor ve hiçbiri veri toplamıyor.

---

## BUGÜNKÜ DURUM — DOĞRULANDI

| iddia | dayanak |
|---|---|
| Hiç ağ isteği yok | `HTTPRequest`/`HTTPClient`/`WebSocket`/`StreamPeerTCP` → **on bir oyunda 0** kullanım (2026-11-20'de `scripts/` ve `addons/` ağaçlarında sayıldı) |
| Tek izin: `VIBRATE` | `permissions/vibrate=true` → **11/11** ön ayarda, başka `permissions/*=true` yok (2026-11-20'de sayıldı). 2026-11-08'de ÜRETİLEN AAB'lerin manifestinden de doğrulandı — ama o koşu O GÜNÜN SEKİZ oyununu kapsıyor; `sudoku-mozaik`, `payanda` ve `ilmek` AAB'si o denemeye girmedi. Eski satır "hiç izin istenmiyor" diyordu — yanlıştı. |
| Reklam SDK'sı yok | Depoda AdMob eklentisi yok; `ad_bus.gd` yalnız yer tutucu, `SERVIS_BAGLI=false` |
| Analitik yok | Firebase/analytics bağımlılığı yok |
| Kayıtlar yalnız cihazda | `user://` altında; `SaveBus.wipe()` ile silinebiliyor |

---

## GOOGLE PLAY — "Veri Güvenliği" formu

**Uygulamanız kullanıcı verisi topluyor mu?** → **HAYIR**

- Konum: hayır · Kişisel bilgi: hayır · Finansal bilgi: hayır
- Sağlık: hayır · Mesajlar: hayır · Fotoğraf/video: hayır · Ses: hayır
- Dosyalar: hayır · Takvim/Rehber: hayır
- **Uygulama etkinliği: hayır** (oyun içi ilerleme YALNIZ cihazda tutuluyor,
  hiçbir yere gönderilmiyor — Play'in tanımına göre "toplama" değildir)
- Cihaz/diğer kimlikler: hayır

**Veri şifrelenerek mi aktarılıyor?** → Soru geçersiz (hiç aktarım yok)
**Kullanıcı silinmesini isteyebilir mi?** → Soru GEÇERSİZ: hiç veri
TOPLANMADIĞI için silinecek bir toplama yok. Yerel kayıt **on bir oyunun
hepsinde** uygulama kaldırılınca silinir.

Oyun içinden silme denetimi **on bir oyunun hepsinde var** — formda
"oyun içinden silinebilir" İŞARETLENİR. 2026-11-20'de üç oyunda (`ilmek` ·
`payanda` · `sudoku-mozaik`) eksikti ve aynı gün eklendi; öncesinde
2026-11-08'de aurora · night-hunt · okey'e eklenmişti, dört bibo oyunu ve
card-royale'de zaten vardı.

Doğrulama (2026-11-20) — "derleniyor" bu depoda hiçbir şey kanıtlamaz:
- `tools/qa/derleme.py` → beş değişen oyun da TEMİZ
- başsız sonda `save_bus.gd`'yi örnekleyip gerçek yolu koştu: kayıt yazıldı,
  `wipe()` sonrası dosya YOK · değer varsayılan · bellek BOŞ (üçünde de)
- üç oyunun da ayarlar ekranının karesi alınıp gözle denetlendi: düğme
  DİL ile KAPAT arasında, öteki satırlarla aynı boyda, çakışma yok
- üçünde de `qa_ekran("ayarlar")` kancası var ve `tools/qa/visual.py`
  TARGETS listesinde `#ayarlar` kayıtlı, yani panel görsel gerileme
  kapısının kapsamında

**Gizlilik politikası URL'si:** metin 2026-11-08'de bir sayfaya dönüştürülüp
yayımlandı → `https://claude.ai/artifact/LcCnZEEgyZQc7cXgAyTAC9`

⚠ Bu bağlantı şu an **ÖZEL**. Play Console ve App Store Connect genel erişime
açık bir adres ister; sayfanın Paylaş menüsünden "bağlantısı olan herkes"
yapılması gerekir — bu tek tık SAHİBİNE aittir.

Kendi alan adınız varsa oraya koymak daha iyidir: mağaza sayfasındaki alan adı
markanın parçasıdır ve politikayı istediğiniz an kendi başınıza
güncelleyebilirsiniz. Sayfanın kaynağı `docs/PRIVACY_POLICY.md`'dir; hangi
adreste yayımlanırsa yayımlansın o dosya TEK GEÇERLİ KAYNAKTIR.

URL alındığında ayrıca **oyun içi kredi ekranına** da eklenmeli.

---

## APPLE — Gizlilik Etiketi ("Nutrition Label")

**Data Not Collected** → tek kutu bu işaretlenir.

Apple'ın sorduğu üç kategori de "hayır":
- Data Used to Track You → yok
- Data Linked to You → yok
- Data Not Linked to You → yok

**App Privacy Details** sayfasında ek olarak:
- Third-party SDK yok → beyan edilecek üçüncü taraf toplayıcı yok
- `PrivacyInfo.xcprivacy` (Required Reason API) → **ÖLÇÜLDÜ (2026-11-08)**:
  Godot'un iOS cihaz dilimlerinde `NSUserDefaults` geçişi **sıfır**, yani
  `CA92.1` gerekçesine gerek YOK. Üretilen dosya o günün sekiz oyununda
  birebir aynıydı ve Xcode hedefinin Resources fazına bağlıydı; aylarca açık
  kalan soru kapandı. ⚠ `sudoku-mozaik` · `payanda` · `ilmek` o ölçüme
  girmedi — iOS ön ayarları var (11/11) ama `PrivacyInfo.xcprivacy` çıktısı
  onlarda henüz tartılmadı.

---

## ⚠️ ADMOB BAĞLANDIĞI GÜN BU BELGE DEĞİŞİR

Reklam servisi açıldığında (`SERVIS_BAGLI=true`) yukarıdaki cevapların
**ÇOĞU YANLIŞ OLUR**. Değişecekler:

### Play
- "Veri topluyor mu?" → **EVET**
- Toplanan: **Cihaz veya diğer kimlikler** (Reklam Kimliği / AAID)
- Amaç: **Reklamcılık veya pazarlama**
- Paylaşılıyor mu: **EVET** (Google, reklam sunucusu olarak)
- `AD_ID` izni Android manifestine eklenmeli (Play bunu ayrıca soruyor)

### Apple
- **Data Used to Track You → Identifiers (IDFA)**
- `NSUserTrackingUsageDescription` metni ve **ATT izin diyaloğu** gerekir
- Gizlilik etiketi "Data Not Collected"tan çıkar

### Ayrıca
- `docs/PRIVACY_POLICY.md` §1 ve §2 ("reklam yok", "hiçbir izin talep etmez")
  düzeltilmeli — dosyanın başındaki uyarı bloğu bunları listeliyor
- AB kullanıcıları için **UMP/CMP onay ekranı** zorunlu (GDPR)
- Mağaza listelemelerindeki "reklam yok" ifadeleri güncellenmeli

`tools/qa/release_gate.py` bu tutarsızlıkların bir kısmını yakalar
(`denetim_servis_bayraklari`): bayrak açıkken metinler hâlâ "reklam yok"
diyorsa yayını durdurur.

---

## SEKİZ OYUN İÇİN AYNI MI?

Evet. Sekizinde de aynı çekirdek (`addons/umuty_engine`), aynı sıfır-ağ
mimarisi, aynı yerel kayıt. Tek fark **içerik derecelendirmesi**:
`card-royale` simüle kumar içerir ve IARC anketinde "simulated gambling"
sorusuna **EVET** denmelidir (bkz. `store/LISTING_*.md` uyarı blokları).

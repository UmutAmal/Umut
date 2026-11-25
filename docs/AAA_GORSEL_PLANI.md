# AAA Görsel Programı — 5 Boşluk, Sıra ve Kaynak

Kullanıcı beş eksiği saydı ve "ne gerekiyorsa ücretsiz temin et" dedi.
Bu belge işi sıraya koyar ve nereden ne alınacağını sabitler.

## Doğrulanmış ücretsiz kaynaklar (2026-07-31, hepsi 200 döndü)

| kaynak | lisans | ne için |
|---|---|---|
| kenney.nl | CC0 | prop, arayüz ikonu, ses, parçacık dokusu |
| quaternius.com | CC0 | karakter, modüler çevre, animasyonlu rig |
| poly.pizza | CC0 / CC-BY | tekil prop, karakter |
| opengameart.org | karışık (CC0 süzülecek) | doku, VFX sprite, ses |

Elde zaten **2243 GLB** ve **12 karakter modeli** var — önce bunlar kullanılacak,
eksik kalan temin edilecek. Her indirme `docs/THIRD_PARTY_CC0_ASSETS.md` içine
kaynak + lisans + tarih olarak yazılır.

## Sıra — etkiye göre

### DURUM TABLOSU (güncel)

| katman | 7 projede | gerçekten bağlı olduğu yer |
|---|---|---|
| `ValueScale` | ✅ | market, tumble, dash |
| `FrameGrade` | ✅ | market, bash, tumble, dash, okey |
| `SurfaceKit` | ✅ | market, bash, tumble, dash |
| `AnimKit` | ✅ | dash, tumble, bash, market (nefes) |
| `FxLibrary` | ✅ | 4 projede tüm `Vfx` çağrıları + bash'in 8 malzemesi + dash kritik olayları |
| `UiKit` ikon | ✅ | duraklat (5 oyun), can kalpleri (2), cesaret yıldızları (1) |

**Aurora her yayılımdan açıkça hariç** (`if "aurora" in f: continue`).

`AnimKit` `Node3D` tabanlıdır; night-hunt (2B), okey (2B) ve card-royale (kart)
için uygulanamaz. night-hunt'ta o işi zaten ragdoll fiziği görüyor; okey ve
card-royale kendi 2B karşılıklarını gerektirir — ayrı iş kalemi.

### 1. ANİMASYON ZANAATI ✅ başladı
`addons/umuty_engine/scripts/anim_kit.gd`

Klasik animasyonun dört ilkesi yay tabanlı olarak eklendi: ezilme/gerilme
(hacim korunur), hazırlık (zıplamadan önce çömelme), aşma/oturma, ikincil
hareket (anten/kol gecikmeli takip). Şiddet olayın gücünden gelir — iniş
ezilmesi düşüş hızıyla ölçeklenir.

**Bağlandı:** bibo-dash koşucusu. **Kalan:** bash, tumble, market, night-hunt,
okey (taş atma), card-royale (kart).

### 2. YÜZEY KALİTESİ ✅ modül hazır
`addons/umuty_engine/scripts/surface_kit.gd`

Yordamsal normal harita (pürüz/granit/çizik), pürüzlülük değişim haritası,
kenar ışığı, speküler tepki. Her yüzey düz boyalı plastik olmaktan çıkar.

**Kalan:** tüm projelere uygulama + ölçüm.

### 3. VFX KÜTÜPHANESİ — sırada
Şu an her olay aynı `Vfx.burst`. Olay başına tasarlanmış efekt gerekiyor:
çarpma, kırılma (malzemeye göre), toplama, seviye atlama, patlama, iniş tozu,
hız çizgileri, kritik vuruş. Her biri kendi eğrisi, rengi, ömrü ve şekliyle.

### 4. ARAYÜZ ZANAATI — sırada
Her basışın kendi animasyonu (bas-yaylan-otur), çizilmiş ikon seti,
tip hiyerarşisi, geçiş animasyonları, dokunma geri bildirimi.

### 5. KARAKTER TASARIMI — en zor, en son
Kod-çizimi küre + iki nokta akılda kalıcı siluet değil. İki yol:
 a) Quaternius/Kenney CC0 karakter kitlerinden siluet seçip özelleştirme
 b) Mevcut 12 karakter modelini silüet ve renk kimliğiyle yeniden tasarlama
Dürüst not: bu, bir illüstratörün haftalarca çalıştığı işin karşılığıdır;
kod ve hazır kit ile "iyi" olur, "Royal Match" olmaz.

## Kural

Her adım ÖNCE ölçülür (`tools/qa/look.py` + `tools/qa/polish.py`), sonra
uygulanır, sonra YENİDEN ölçülür. Gerçek oyun karesinden — `inspect.gd`
çerçevelemesi güvenilmez, oyun sonu paneli oynanışı gizler.

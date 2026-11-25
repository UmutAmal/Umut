# RAKİBİ GEÇ — Benchmark Hedef Sözleşmesi

> 2026-07-15, kullanıcı kararı: "4'ü birden çıkaramasak da olur, uzun sürsün;
> hedef RAKİPLERDEN İYİ olduğumuz seviye." Bu doküman o seviyeyi İSİMLİ rakip ve
> SAYILABİLİR hedeflerle tanımlar. "Store-ready" artık bir taban şartıdır, hedef değil.
> Bir oyun ancak kendi tablosundaki TÜM satırlar ✓ olunca "rakip seviyesinde" sayılır;
> "geçti" demek için yan-yana testte (sen oynuyorsun) bizim lehimize karar gerekir.

## Çalışma kuralları (yeni)
1. **Sıralı derinlik:** Aynı anda tek oyun. Sıra: **TUMBLE → DASH → MARKET → BASH.**
   (Tumble: en özgün kimlik + en kapatılabilir içerik açığı. Diğerleri dondurulmaz ama
   sadece hata düzeltmesi alır.)
2. **Yan-yana testi:** Her dünya/faz sonunda sen rakiple yan yana 15 dk oynarsın;
   notların bir sonraki fazın girdisi. Benim smoke'larım doğruluk ölçer, senin oynayışın
   eğlenceyi — ikisi de zorunlu.
3. **İçerik elle tasarlanır, botla kanıtlanır:** her kurs/görev/bölüm pilot-bot'tan
   (bitirilebilirlik + madalya eğrisi) geçmeden VAR sayılmaz. Formül-üretimi içerik
   sayıma dahil edilmez.
4. **Sanat tavanı:** sıfır-bütçe kuralı korunuyor → prosedürel sanat ÇOK daha ileri
   itilecek (BiboRig v2: uzuvlu/kulaklı/animasyon-setli; dünya başına özel prosedürel
   tileset). Isırık tutmazsa ısmarlama-asset konuşması yeniden açılır (senin kararın).

---

## 1) BİBO TUMBLE — hedef: "TV-şov parkuru" türünün en iyisi
**Benchmark:** Fall Guys'ın solo-şov sunumu × kısa-kurs mobil parkur (Parkour Race sınıfı).
**Bugün:** 3 kurs (~5 dk içerik), 2 mekanik (statik+mover), tek dünya görünümü.

| Hedef | Sayı/Ölçüt | Durum |
|---|---|---|
| Elle tasarlanmış kurs | **40** (4 dünya × 10), hepsi bot-kanıtlı 3-madalya eğrili | **40/40 ✓ TAMAM** — bot 40/40, 0-düşüş, tüm süreler altın-altı |
| Platform mekaniği | **8**: statik, v/h-mover, trambolin, ufalanan, konveyör, buz, döner çark | **8/8 ✓** (döner çark: çift-kollu kırmızı süpürücü; çarpan düşmez — 0.9m geri savrulur + 0.45s yavaşlar, komik ceza) |
| Dünya kimliği | 4 ayrı palet+tileset+müzik varyasyonu (Çatılar/Şantiye/Gökyüzü/Gece Finali) | **4/4 TAM ✓** — palet+ışık+zemin+ufuk dünya başına (gece gerçekten gece: loş mavi güneş, karanlık zemin) + **müzik 4/4**: tema/Fluffing a Duck/Carefree/Sneaky Snitch, geçişler kesintisiz (music_check PASS) |
| Ghost yarışı | kendi rekorunun hayaletiyle koş | **✓** (0.1s örnekleme, rekor koşu yolu SaveBus'ta; yarı-saydam mavi hayalet Bibo arka şeritte; uçtan-uca test PASS + kare kanıtı) |
| Şov sunumu | kurs-sonu "şov raporu" (replay-anları metni, seyirci puanı), sunucu repliği çeşitliliği ×3 | **✓** (SEYİRCİ PUANI madalya+düşüşten; ANIN TEKRARI ×3 varyant: çark sektirmesi/havada süzülüş/temiz koşu; düşüş replikleri zaten canlı) |
| His | input→zıplama <80ms; 60 FPS cihazda; ölümlerin %100'ü ekranda okunur sebepli | ✓/izlenecek |
| Yan-yana kararı | SEN: "rakipten iyi" | — |

## 2) BİBO DASH — hedef: atmosfer koşucusunun zirvesi
**Benchmark:** Subway Surfers'ın koşu çekirdeği × Alto's Odyssey atmosferi.
**Bugün:** 2 fiil, 10 pattern, 3 biyom, görevler var; power-up yok.

| Hedef | Sayı/Ölçüt | Durum |
|---|---|---|
| Engel tipi | **20** (görsel+davranış farklı) | **20/20 ✓** — son 7: buharlı rögar, İKİ-şerit tezgah, zıplayan top (TEPEDEYKEN altından geç — zamansal engel), hızlı bisikletli, çamaşır ipi (kay), kaykaycı (hızlı şerit mekiği), dur-kalk süpürge robotu |
| Elle pattern | **60** zorluk-etiketli | **60/60 ✓** (diff 0-3 + 9 biyom-etiketli desen: yağmurda çukurlar, şafakta kuşlar, festivalde tabelalar) |
| Power-up | **4**: mıknatıs, kalkan, roket-sıçrama, ×2 skor | **4/4 ✓** (~9 segmentte bir doğar; davranış testi PASS: çörek çekimi/darbe yutma/uçuş+es geçme/bonus birikimi) |
| Biyom | **6** (gece ötesi: yağmur, şafak, festival) + biyom-özel engeller | **6/6 ✓** (450m aralıklı yolculuk; yağmur çizgileri + festival konfetisi CPUParticles; biyom-özel desen havuzu; sis yoğunluğu ve pencere ışığı biyoma göre; kanıt: biome-rain/biome-festival.png) |
| Karakter yeteneği | 6 karakterin her birine pasif özellik | **6/6 ✓** (Bibo dengeli · Koko 10. çörek +1 · Pixel mıknatıs +3sn · Mango kalkanla başlar · Dizzy fever %15 hızlı · Turbo hız tavanı ↑ — mağaza kartlarında yazıyor; Turbo+Koko testle kanıtlı) |
| Günlük koşu | seed'li, liderlik-tablolu (yerel) | **✓** (tarih-seed: o gün pist herkese aynı — iki ayrı boot'ta aynı 12-engel dizisi kanıtlı; sonuç ekranında günlük top-5 + sıran; TEKRAR günlük modu korur) |
| Yan-yana kararı | SEN | — |

## 3) BİBO MARKET — hedef: cozy-merge'ün en sıcak küçüğü
**Benchmark:** Merge Mansion'ın merge derinliği (hafif) × cozy dükkân fantezisi.
**Bugün:** 1 zincir (8), 1 jeneratör, restorasyon 5 seviye, albüm.

| Hedef | Sayı/Ölçüt | Durum |
|---|---|---|
| Ürün zinciri | **3 zincir × 10+ seviye** (gıda/çiçek/zanaat) | **3/3 ✓** (30 ürün; çiçek+zanaat+üst-gıda prosedürel — sıfır-varlık; çapraz-zincir birleşme REDDİ testli) |
| Jeneratör tipi | **3** (sandık/fide-saksısı/fırın: farklı ritim) | **3/3 ✓** — sandık: günlük 6 · fide: 45sn'de kendiliğinden dolar (max 3) · fırın: 8 coin/parça — üç ayrı ekonomi ritmi, hepsi testli |
| Sipariş panosu | çoklu-kalem siparişler + özel müşteriler | **✓** (gün 3+: 2 kalem, gün 5+: 3'e kadar; kalemler baloncukta yan yana; VIP altın-diskli 2× öder; eksik kalem = kibar red — testli) |
| Hikâye | **20 bölüm** keeper-diyaloglu kasaba hikâyesi | **20/20 ✓** — 'Kayıp Tarif Defteri': Bibo ninesinin dükkânını devralır, 5 kasabalıyla 20 günde gizem çözülür; gün başı sahne, tek-gösterim maskeli (testli) |
| Restorasyon | 12 seviye + dükkân DIŞI (vitrin/sokak) | **12/12 ✓** — 6+: kaldırım fenerleri, çizgili vitrin tentesi, çiçeklikler, kuş yuvası, 3. raf, parlayan BİBO MARKET tabelası, gün-30 zafer çelengi |
| Event | hafta-sonu temalı mini-etkinlik döngüsü | **✓ PAZAR GÜNÜ** (haftanın 6-7. günleri: ödemeler 1.5×, VIP şansı 2×, duyuru+glow — ödeme matematiği testli) |
| Yan-yana kararı | SEN | — |

## 4) BİBO BASH — hedef: cep-Rampage'inin en eğlencelisi
**Benchmark:** Rampage-vari yıkım oyunculuğu × Crossy Road anlık-eğlence netliği.
**Bugün:** 6 görev arketipi ×200 formül, tek blok, 1 boss tipi.

| Hedef | Sayı/Ölçüt | Durum |
|---|---|---|
| Elle görev | **60** (bölge başına 15, formül DEĞİL) | **80/60 ✓ TAMAM** — 4 kampanya bölgesi × 20 elle görev (isim+brief+elle eğri; bölge boss'una bağlı yay: 'AÇILIŞ GÜNÜ'→'BÜYÜK FİNAL'; 6 yedek arena hâlâ formülde, bonus) |
| Bölge | **4 gerçekten farklı** (tileset+tema+müzik) | **4/4 ✓** — DISTRICT_ENV: öğlen çarşısı / altın-saat neonu / serin kapalı sabah / gece partisi (ışık+gök+sis+doygunluk bölge başına; müzik pitch varyasyonu; kanıt: district-rooftop/district-foodcourt.png) |
| Boss | **4 patternli boss** | **4/4 ✓** — slam (uzaklaş) / sweep (yana kaç) / charge (yoldan çık; uzun toparlanma = ceza penceresi) / spin (mesafe koru); hepsi telegraph'lı, bölgeye affinity'li, charge dalış hızı testli |
| Yetenek/kostüm etkisi | 6 kostüme oynanış pasifi | **6/6 ✓** — DENGELİ/YUMRUK USTASI/KOŞUCU/SAĞLAM/ŞOVMEN(combo penceresi +1sn)/YIKICI; apply_perk API'si testli, görev girişinde kostüm banner'ı |
| Yıkım hissi | zincirleme çökme, slow-mo finisher | **✓** — kırılan prop 2.3m içindeki komşuya 0.15s ritmiyle sıçrar (domino, testli); boss ölümü 0.45s slow-mo; her 10 combo mini slow-mo |
| Yan-yana kararı | SEN | — |

---
**PROGRAM DÖNÜM NOKTASI (2026-07-16): DÖRT OYUNUN DA TABLOSU KAPANDI.** BASH Dalga-2: bölge 2-4'e 60 elle görev daha (toplam 80; Food Court/Big Mop, Lobby/Dustpan Dan, Rooftop/Vac-O-Matic yayları — zorluk bölge başına ~%25 kademeli). Artık her tabloda tek açık satır SENİN YAN-YANA KARARIN. Sıradaki: (1) dört yan-yana test → notlarınla cila dalgaları; (2) adaylar: BiboRig v2, bölge-özel müzik parçaları (Bash), kostüm seçim UI, Tumble D2 kurs müzik senkronu; (3) program-sonu fazı HEP BİRLİKTE: reklam/IAP + KVKK + mağaza AAB'leri.  BASH Dalga-1 (2026-07-16, çok uzun tur): BOSS 4 PATTERN (BossActor'a ATTACK fazı + pattern alanı; bosses.json'a pattern+arena_affinity; her desen farklı kaçış öğretir) + YIKIM HİSSİ (zincirleme çökme + boss slow-mo finisher + 10-combo mini slow-mo — Engine.time_scale, gerçek-zaman timer'la döner) + 6 KOSTÜM PASİFİ (cosmetics.json'a perk; player.apply_perk; ŞOVMEN hype.combo_window'u uzatır) + BÖLGE 4/4 (mood ikilisi DISTRICT_ENV 4'lüsüne dönüştü; müzik pitch bölgeye göre) + BÖLGE-1 20 ELLE GÖREV (isim+brief+elle eğri; giriş banner'ı). Testler: bash_check 6/6 + smoke PASS. SIRADAKİ: bölge 2-4 elle görevleri (60/60) + bölge başına özel müzik parçası + kostüm seçim UI'si. MARKET derinliği → TAMAM. MARKET Dalga-1+2 (2026-07-16, tek çok-uzun tur): 3 ZİNCİR (grid'e chain alanı; merge zincir-eşitliği şartı; çiçek/zanaat/ziyafet prosedürel inşacılar) + 3 JENERATÖR (fide zaman-şarjı _physics_process'te, fırın coin-yakar — sandıkla üç farklı ritim) + ÇOKLU-KALEM+VIP sipariş (kalem başına AYRI hücre aranır) + HİKÂYE 20 bölüm (STORY const, maybe_show_story gün-başı, story_seen maskesi) + RESTO 12 (7 yeni kademe, dükkân dışı sokak) + PAZAR event. Albüm 3-sütunlu 30 karta büyüdü. Testler: smoke 16/16 + market_check 8/8 + market2_check 8/8. Kanıt: story-panel.png, three-chains.png (3 jeneratör + çoklu baloncuklar aynı karede). Test-kurgusu dersi: 'eksik kalem' senaryosu önceki adımların tahtada bıraktığı ürünle bozuldu — kalemleri tahtada OLMAYAN tier'dan seç. MARKET TABLOSU: yan-yana kararın dışında TÜM satırlar ✓. SIRADAKİ: BASH (60 elle görev, 4 bölge, 4 boss, kostüm pasifleri, yıkım hissi).  DASH Dalga-3 TAMAM (2026-07-16): ENGEL 20/20 — tablo kapandı. Son 7 tip 3 YENİ davranış sınıfı getirdi: zamansal (zıplayan top: alçakta çarpar, tepede geçilir), çok-şeritli (tezgah: ikiz çarpışma kaydı), ritmik (robot: ilerle-dur). +9 tanıtım deseni (69 desen). Refactor: engel doğurma spawn_one(kind,lane,z) API'sine çıktı — desen spawner'ı VE testler aynı yolu kullanır. TUZAK DERSİ: const dizilere runtime append SESSİZCE başarısız (test PATTERNS'a desen ekleyip yanlış şeyi doğurdu, tezgah testi bile yanlış-pozitife düştü) → testler mutasyona uğratılmış sabitlerle değil üretim API'siyle doğurur. Testler: obstacle_check PASS (top-zamanlama/tezgah-2şerit/kaykaycı-mekik/bisiklet-hız), powerup_check + smoke regresyon PASS. Store metinleri güncel gerçeğe yeniden yazıldı (TR+EN). DASH TABLOSU: yan-yana kararın dışında TÜM satırlar ✓. SIRADAKİ: MARKET derinliği (zincir 1/3, jeneratör 1/3, hikâye 0/20, resto 5/12). DASH Dalga-2 TAMAM (2026-07-16): BİYOM 6/6 (altın→alacakaranlık→gece→YAĞMUR→ŞAFAK→FESTİVAL, 450m adımlı; geçişte HUD anonsu; yağmur/konfeti emitörleri oyuncuya bağlı, biyom girişinde açılır) + PATTERN 60/60 (9'u biyom-etiketli — havuz filtresi sadece o biyomda çıkarır) + GÜNLÜK KOŞU (tarih-seed determinizmi İKİ AYRI BOOT diff'iyle kanıtlı; yerel top-5; menüde 📅 butonu). Normal koşular artık gerçekten rastgele (_rng.randomize — eski sabit seed her koşuyu aynı yapıyordu, gizli tekdüzelik giderildi; boot-önü segmentler sabit prefix kalır, günlük determinizmi bozmaz). Yakalama kancası: DASH_DIST env. Testler: biome_daily_check PASS, smoke PASS. DASH Dalga-1 TAMAM (2026-07-16): POWER-UP 4/4 (mıknatıs/kalkan/roket/×2 — pickup heykelcikleri döner+süzülür, HUD ipucuyla tanıtılır) + 9 yeni engel tipi (13/20; ikisi DAVRANIŞLI: market arabası z-sürüklenir, kayan kutu şeritler arası mekik — engel çarpışması artık dodge anahtarıyla [zıpla/kay], tutorial da buna göre) + 20 yeni pattern (30/60, diff-3 katmanı 700m+) + 6 karakter pasifi (perk mağaza kartında görünür). Testler: powerup_check PASS, perk_check PASS (Turbo/Koko), smoke PASS. Kanıt: new-obstacles.png (hidrant+çukur+sehpa canlı koşuda, SIYIR ×3). Öğrenilen: headless delta ~5.7ms — kare-sayısı tabanlı test pencereleri gerçek-zaman varsayamaz, davranış eşiklerini süre bazlı seç. SIRADAKİ (Dash Dalga-2): biyom 3→6 (yağmur/şafak/festival + biyom-özel engel eşleme) + kalan 30 pattern + günlük koşu (seed'li). Önceki: Dalga-1 TAMAM (2026-07-16): trambolin ("b": otomatik fırlatma vy×1.4, turuncu-emissive şerit; ölçülen taşıma ~6.7m — kurslar buna göre) + ufalanan çatı ("c": 0.35s sallanır→çöker→2.2s'de döner; fail'de reset=adalet) + 3 yeni kurs (ZIPLA ZIPLA / ÇÜRÜK ÇATILAR / BÜYÜK KARIŞIK) + panel 2-satır kurs butonları. Bot 6/6, 0 düşüş, süreler altın-altında. Tasarım süreci NOTLARI: pad menzilini varsaymak yerine telemetriyle ÖLÇ (9m sanıyordum, 6.7m çıktı — iki kurs revize edildi); bot kenar-penceresi time_scale=3'te kaçabilir → GERİYE çoklu-prob (px-0.6/-0.3/0) = "geç mash", erken-zıplama imkânsız (İLERİ prob eski kalibre kursları bozar, denendi-geri alındı). Dalga-2 TAMAM (2026-07-16): konveyör ("cv",±yön: ±2.5 m/s itme, mor akan-şeritli bant — uv-offset animasyonu) + buz ("i": 1.25× hız, momentum HAVADA korunur → buz-zıplaması uzun; camsı görsel) + 4 kurs (YÜRÜYEN BANT / BUZ PATENİ / BANT VE BUZ / DÜNYA FİNALİ) + 10-kurs 4-satır panel. **DÜNYA-1 BİTTİ: 10 kurs, bot 10/10, 0 düşüş.** KESİNLEŞEN BOŞLUK KURALI (bot pencere-başı kalkışı, hepsi ölçülü): normal ≤2.85 · buz ≤4.0 · cv+ ≤4.6 · cv- ≤1.0 · pad-başı→hedef ≤7.0 · crate sağ-kenara ≥5. Süreçte bot 3 GERÇEK tasarım hatası yakaladı (crate-vault pad boşluğuna denk geliyordu; cv+ boşlukları varsayım menzilliydi; bot geri-prob'u pencereyi erkene kaydırıyordu → tek pencere geç-yönlü esneme px+0.4). Dalga-3 KISMEN TAMAM (2026-07-16): GHOST YARIŞI ✓ (bot koşuları rekor+ghost yazar — doğrulama bedava) + DÜNYA ALTYAPISI ✓ (`apply_world(w)`; sıra tuzağı yakalandı: _build_course'tan ÖNCE çağrılmalı yoksa platformlar eski ahşapla kurulur). Bot 10/10 yeniden teyit. Dalga-6 TAMAM (2026-07-16, cila): dünya IŞIK kimliği (WORLDS'e sun/amb/grass/ufuk alanları — apply_world artık güneş rengi+enerjisi, ambiyans, zemin ve gök-zemin ufkunu da döndürüyor; gece karesi kanıt: night-world.png) + D2'ye özel parça (Fluffing a Duck, CC-BY, lisans dosyada) + kurs-giriş SUNUCU REPLİKLERİ (dünya başına 3, kurs indeksiyle deterministik) + dünya-tamam 🏆 sekme rozeti (panel_check PASS: ▸D1🏆/D2) + store metinleri 40-kurs gerçeğine yeniden yazıldı (TR+EN). Dalga-5 TAMAM (2026-07-16): D3 GÖKYÜZÜ + D4 GECE = KURS TABLOSU 40/40 (D3 kural tablosuyla İLK denemede 0-hata çıktı — süreç olgunlaştı; D4'te tek hata: cv+ bandından HAREKETLİ hedefe 4.5m uzun — YENİ KURAL: cv+ → mover ≤4.0). Panel dünya-sekmeli oldu (D1-D4 + 10'luk grid, 40 kurs sığar). Dünya müzikleri: apply_world parça değiştirir, aynı dünyada kesintisiz (music_check PASS); Carefree+Sneaky Snitch CC-BY indirildi, 96kbps, lisans dosyada. Ghost'a REKOR etiketi. BÜYÜK GÖRSEL KAZANIM: 'kenar şeridi' aslında w×2.5 TAM KAPAKmış — her platformun üstünü ambere boyuyor, 4 dünyayı tek tipleştiriyordu; piksel-örnekleme (PIL) yakaladı → düz platformlarda gerçek uç-bantlarına çevrildi, dünya ahşabı artık yürüme yüzeyinde. Aday cila (senin notlarına): gece zemini hâlâ gündüz yeşili; D2 özel parça; BiboRig v2. Dalga-4 TAMAM (2026-07-16): D2 ŞANTİYE 10 kurs + DÖNER ÇARK (8/8) + ŞOV RAPORU. Bot yine 3 gerçek tasarım hatası yakaladı: (1) ilk v-mover'a y=0'dan atlanmıyordu — D1'in kanıtlı geometrisi kural oldu: mover'a hep y+0.4 basamaktan, amp/spd 1.4/1.1 deseniyle; (2) çark sersemletmesi kenar zıplamasına taşıyordu (1.9m pay yetmez) → YENİ KURAL: çark platformu w≥10, süpürme-sonu→sağ kenar ≥3.3m, bonk 0.9m geri-itme + 0.45s stun; (3) COURSES sırasına dünya-arası ekleme yaparken GÖKYÜRÜYÜŞÜ kaydı kaydı — dünya blokları arasına yorum çizgisi kondu. Kurs paneli 5 sütuna geçti (20 kurs sığar, rozet emojili). Yakalama kancası: TUMBLE_COURSE=<i> env ile movie-maker kanıtı (kilidi timer İÇİNDE aç — SaveBus configure sonradan diskten eziyor). SIRADAKİ: SENİN YAN-YANA TESTİN (D1+D2, 20 kurs) → notlarla Dalga-5: D3 GÖKYÜZÜ 10 kurs + dünya müzik varyasyonları + ghost cilası.

---

## 2A GERÇEĞİ — ×5 + KABUK SÖZLEŞMESİ (2026-07-17; kullanıcı ×2'yi REDDETTİ: "azı kabul etmiyorum, 5 katını istiyorum")
> Kullanıcı: "İçerik tabloları doldu ama sesler/animasyonlar/karakterler/sahneler/
> çeviriler/oynanış bakımından ancak 2A'dayız — her şeyin İKİ KATI gerekiyor.
> Ana menüler, ayarlar, ara menüler ya eksik ya tümden yok." ENVANTER DOĞRULADI:
> gerçek ana menü sadece Dash'te; pause sadece Dash'te; ÇEVİRİ ALTYAPISI SIFIR
> (her şey TR hardcoded, EN oynanamaz); ses dosyası oyun başına 8-34 (2A bile zor).
> İçerik tabloları TABAN'dı; bu katman 3A'ya yaklaşma sözleşmesidir.

### FAZ K — OYUN KABUĞU (dört oyunda standart; en görünür eksik, İLK sıra)
| Parça | Ölçüt | Durum |
|---|---|---|
| Ana menü | 4/4 oyunda: logo + OYNA + AYARLAR + KREDİLER + yaşayan oyun-sahnesi arka planı + istatistik satırı | **4/4 ✓** — GameShell dört oyunda (kanıt: main-menu.png + shell-menu.png ×3); Dash'in eski menüsü emekli, KARAKTERLER/GÜNLÜK/HEDİYE kabuğa taşındı |
| Ayarlar ekranı | toggle DEĞİL gerçek ekran: müzik/SFX ayrı SES SEVİYESİ slider'ı, titreşim, DİL (5 dil), veri sıfırlama | **4/4 ✓** (slider→bus dB testli; 5-dilli seçici hazır, çeviriler FAZ L'de) |
| Pause menüsü | 4/4: devam / yeniden başlat / ayarlar / menüye dön | **4/4 ✓** (gerçek get_tree().paused; Bash/Market menüde de ağacı durdurur — pause_on_menu) |
| Krediler ekranı | 4/4: CC-BY atıfları OYUN İÇİNDE (lisans YÜKÜMLÜLÜĞÜ — MacLeod/Kenney) | **4/4 ✓** — her oyunda kendi MacLeod parça atfı (Monkeys… ×4 / Pixelland / Wholesome / Run Amok) + Kenney + OFL + Godot |
| Sonuç ekranları | istatistik satırları + bir-sonraki-hedef çengeli + karakter sahnelemesi | kısmi |
| Onboarding | ilk açılış akışı: kısa hoşgeldin + dil seçimi | 0/4 |

### FAZ L — ÇEVİRİ (bugün: SIFIR altyapı)
| Parça | Ölçüt | Durum |
|---|---|---|
| i18n altyapısı | Godot CSV translation; TÜM oyun metinleri anahtara taşınır (hardcoded string kalmaz) | **✓ TAMAM 4/4** — ui.csv **478 anahtar × 5 dil**; tek-kapı deseni (Dash hint / Market _item_name+flash_merge); hardcoded gösterim metni kalmadı |
| Diller | **5 DİL**: TR + EN + DE + ES + FR eksiksiz (anahtar sayısı oyun başına sayılır) | **✓ TAMAM: 5 DİL × 4 OYUN** — TR/EN/DE/ES/FR; 478 anahtar (40 kurs adı, 80 görev adı+80 brief, 20 bölüm hikâye=80 metin, 30 ürün, tüm HUD/replik/format); üç locale testi PASS (kabuk+Tumble / Market / Bash) |

### FAZ S — SES ×2 (bugün: 13/9/8/34 dosya)
| Parça | Ölçüt | Durum |
|---|---|---|
| SFX envanteri | **×5**: oyun başına ≥50 dosya + olay başına ≥3 varyasyon | **4/4 ✓** — 53/56/52/123 dosya (taban 13/9/8/34'tü); her Kenney sesine ±%8 pitch türevleri |
| Bibo sesi | zıplama/çarpma/sevinç vokalizasyonları (prosedürel pitch ailesi) | **✓ 13 vokal** — sine+harmonik+vibrato 'yumuşak robot' çekirdeği (generate_bibo_audio.py, ÖZGÜN); wee/ouch/yay/aww/hm aileleri; 4 oyunda bağlı (düşüş=sad, şampiyon/fever/keşif=cheer, çarpma=hit, kilit=curious) |
| Ambiyans katmanı | dünya/biyom/bölge başına loop (rüzgar, kalabalık, gece) | **✓ 8 dikişsiz loop** (çapraz-solmalı): rüzgar/kalabalık/cırcır/yağmur/şehir/festival/dükkân/şafak — Tumble dünyayla, Dash biyomla, Bash bölgeyle değişir; Market dükkân tonu |
| Müzik | **her oyunda ≥3 parça** (menü + oyun + final/boss) | **4/4 ✓** — Tumble 5 · Dash 3 (+Cheery Monday menü, Cut and Run fever) · Market 3 (+Deliberate Thought, Life of Riley) · Bash 3 (+Amazing Plan, Volatile Reaction); menü müziği kabukta, host müziği menüde susar (game_music grubu) |

### FAZ A — ANİMASYON + KARAKTER ×2
| Parça | Ölçüt | Durum |
|---|---|---|
| BiboRig v3 | **animasyon durumu ×5**: bugün 4 (idle/run/jump/down) → ≥20 (yürüyüş döngüsü, göz kırpma, 5 bekleme çeşidi, kutlama seti, üzülme, emote'lar) | v1 (top+squash) |
| Sahne animasyonu | menü/sonuç ekranlarında karakter sahnelemesi (cansız panel kalmasın) | yok |
| NPC çeşitliliği | görünür varyasyon **×5** (renk/aksesuar/boy kombinasyon matrisi) | taban |

### FAZ D — SAHNE ×2 + OYNANIŞ HİSSİ
| Parça | Ölçüt | Durum |
|---|---|---|
| Sahne yoğunluğu | dünya/biyom/bölge başına prop-siluet çeşidi **×5** + her dünyaya 1 landmark | taban |
| His turu | input gecikmesi, kamera, vuruş durması (hitstop), geçiş animasyonları — oyun başına ölçülü tur | taban |

FAZ S-1 TAMAM (2026-07-17): SES ×5 çekirdeği. ÖZGÜN prosedürel üretici scripts/generate_bibo_audio.py (numpy sentez → deneysel vorbis encoder — libvorbis yoktu, stereo şartıyla dahili 'vorbis -strict -2' çalışıyor, HANDOFF'luk): 13 Bibo vokali (robotik-sevimli chirp aileleri) + 8 dikişsiz ambiyans loop'u, 4 oyuna dağıtıldı. Kenney seslerine pitch türevleri (129 dosya). 6 yeni MacLeod parçası indirildi+lisanslandı; GameShell'e menu_music yeteneği (host müzikleri game_music grubunda susturulur). Vokal/ambiyans yardımcıları her main'de (_vox_play/_amb_set — AudioStreamOggVorbis.loop runtime set). audio_check 6/6 PASS + 4 smoke PASS. Kalan S-2: olay müziği geçişleri (Bash boss görevi→Volatile Reaction, Market pazar→Life of Riley, Dash fever→Cut and Run) + oyun-özel ek SFX çeşitleri. **FAZ L TAMAMEN KAPANDI (2026-07-17):** L-2c ile Bash'in 160 görev metni 4 dile çevrildi (görev banner'ı tr'li) → toplam 478 anahtar × 5 dil = ~2.400 çevrilmiş hücre. Üç davranış testi: locale_check + locale_market_check + locale_bash_check — 5 dilde birebir eşleşme. SIRADAKİ: FAZ S (ses ×5): oyun başına ≥50 SFX + olay başına ≥3 varyasyon + Bibo vokalizasyonları + dünya/biyom/bölge ambiyansları + oyun başına ≥3 müzik. FAZ L-2b TAMAM (2026-07-17): Market KOMPLE 5 dile taşındı (+144 anahtar → 278): 30 ürün adı `_item_name` tek kapısından (albüm+flash+baloncuk hepsi bir noktadan çevrilir), hikâyenin 20 başlık+60 diyalog satırı (konuşmacı adları dile uyarlandı: NİNE→GRANNY/OMA/ABUELA/MAMIE), HUD/flash formatları; hud_market.flash_merge ikinci tek-kapı oldu. Bash çekirdeği: sonuç paneli, kostüm banner'ı, perk adları. Testler: market smoke + market2_check + bash smoke + locale_market_check PASS. Kalan L-2c: Bash 80 görev adı + 80 brief (160 metin × 4 çeviri) — son çeviri dalgası. FAZ L-2a TAMAM (2026-07-17): Tumble+Dash içeriği 5 dile taşındı (+100 anahtar; toplam 134). Desen: TR-metin-anahtar — CSV keys sütunu TR metnin kendisi, tr() bulunca çevirir bulamazsa aynen döner; data sabitlerine (COURSES/FAIL_LINES/ROSTER) dokunulmaz, yalnız 21 gösterim noktası sarıldı. Dash zarafeti: HudDash.hint() tek kapı — tüm ipuçları/biyom/powerup mesajları çağrı yeri değişmeden çevrildi. Kalan L-2b: Market (30 ürün adı, 20 bölüm hikâye, flash mesajları) + Bash (80 görev adı+brief, boss/kostüm, HUD). FAZ L-1 TAMAM (2026-07-17): i18n altyapısı 4 oyunda (CSV→.translation ×5 dil; project.godot kayıtları; fallback tr). GameShell 18 noktada tr()'ye geçti + dil değişince _rebuild (ayarlar açık kalır); host cfg metinleri anahtar-veya-düz-metin (tr bulunamazsa aynen döner — geriye uyumlu). Çekirdek oyun metinleri anahtarlı: Tumble panel, Dash sonuç+menü butonları, Market albüm/hikâye kartı, Bash görev banner'ı. İKİ SIRA TUZAĞI: (1) SaveBus.configure shell attach'inden SONRA çalışıyordu — kayıtlı locale okunamıyordu (Tumble+Market'te configure öne alındı; kural: configure HER ZAMAN ilk iş); (2) Dash dodge-default 'jump' eski-format hurdle kayıtlarını bozdu — default kind'den türetilir (_dodge_of). Testler: locale_check PASS (5 dil + canlı rebuild + EN subtitle), 4 smoke + obstacle_check PASS. SIRADAKİ L-2: içerik metinleri (kurs/görev adları+brief'ler, hikâye 20 bölüm, HUD/replikler) — hacimli çeviri dalgası; sonra FAZ S (ses ×5). FAZ K TAMAM (2026-07-17, 4/4): GameShell dört oyuna giydirildi. Oyun-özel akışlar: Dash quick_restart menüyü atlar, günlük koşu kabuktan; Market'te hikâye kartı artık OYNA'da açılır (menüyle çakışmaz), ALBÜM kabukta; Bash görev banner'ı OYNA'ya ertelenir (_pending_banner), menüde ağaç durur. Regresyonlar: 4 smoke + powerup/market×2/bash_check + Tumble bot 40/40 — hepsi PASS. Bilinen küçük kusur: Market/Bash HUD'u menüde görünür kalıyor (Tumble'daki HUD-gate deseni oralara da uygulanacak — FAZ K cilası). ESKİ İLERLEME NOTU:  GameShell ortak bileşeni yazıldı (games/bibo-tumble/scripts/systems/game_shell.gd — attach(host, cfg) deseni; menü/ayarlar/pause/krediler 'sheet' şablonu; music_vol/sfx_vol 0-1 SaveBus'ta, bus dB'ye linear_to_db ile işlenir; locale SaveBus+TranslationServer). TUMBLE GİYDİRİLDİ: boot artık MENÜ state'inde (sahne arkada yaşar), HUD menüde susar, MiniSettings emekli. shell_check 8/8 PASS + smoke PASS + bot 40/40 regresyon PASS. SIRADAKİ: aynı kabuğu Dash (eski menüsü GameShell'e taşınır: KARAKTERLER/GÜNLÜK extra-buton olarak) → Market (ALBÜM butonu) → Bash'e giydir; sonra FAZ L (çeviri). SIRA: K (kabuk) → L (çeviri) → S (ses) → A (animasyon) → D (sahne+his). ×5 taban çizgileri: ses dosyası 13/9/8/34 · animasyon durumu 4 · dil 1 · NPC/siluet çeşidi taban sayımları ilk fazda ölçülüp yazılacak. Kabuk bileşeni
ORTAK yazılır (GameShell: menü/ayarlar/pause/krediler şablonu), oyun başına giydirilir.
Yan-yana testler bu fazlarla paralel akabilir. Reklam/IAP+KVKK+AAB yine EN SON.

İlerleme bu dokümanda işlenir; % dili YASAK — sadece sayaçlar ve ✓.

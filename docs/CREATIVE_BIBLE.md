# Umuty Creative Bible

> Tek, özgün, sahiplenilebilir yaratıcı kaynak. Tüm çalışan isimler **geçici** ve kapanıştan önce marka taraması gerektirir.
> Mekanikler korunur; tema/karakter/hikâye özgünleşir. Mevcut `docs/game-design/*.md` jenerik notları arşiv sayılır.

Son güncelleme: 2026-07-01

---

## 0. Codex yaratıcı temeli — verdict

- **Koru:** 4 türün/mekaniğin hepsi sağlam (runner, merge, fail-platformer, 3D brawler). Legal temel (özgün-only, in-repo, manifest provenance) doğru.
- **At:** "meme / shitpost / fail" çerçevesi — eskimiş, sahiplenilemez, ve `merge-shitpost-market` küfürlü adı 8-17 hedef kitle + çocuk store politikalarıyla çelişiyor.
- **Yok, o yüzden kur:** Hiçbir oyunda maskot/karakter/hikâye yok. Bunu inşa ediyoruz.

---

## 1. Model: ortak STİL, ayrı IP (kullanıcı kararı, 2026-07-01)

- **Her oyun kendi özgün IP'sidir** — kendi maskotu, kendi dünyası, kendi kadrosu. Paylaşılan tek evren YOK. (Kod bağımsızlığıyla birebir örtüşür.)
- **Stüdyo house style'ı ortaktır** (tanınabilir "Umuty hissi"):
  - **Karakter dili:** lastik/sekebilen, abartılı, ifadeli **yaratık maskotlar** — basit kapsül silüet + kocaman gözler. En ucuz modellenir, telefonda okunur, fizik-komedisine ideal.
  - **Görsel:** parlak, yüksek kontrast, yuvarlak, **low-poly "oyuncak diorama"**.
  - **Ton:** slapstick fizik komedisi, neşeli, küfürsüz, 8-17, evrensel.
  - **Palet (BRAND_GUIDE):** Signal Coral `#FF6B57`, Volt Cyan `#57E3FF`, Night Ink `#10141F`, Cloud White `#F5F7FC` + oyun başına aksan.
- Ortaklık koda `umuty-engine` (sistemler) + bir **brand/style kit** (palet, tipografi, UI tema, karakter yapım kuralları) düzeyinde yaşar — paylaşılan canon/karakter değil.

---

## 2. Bibo Bash — Chaos Street Arena'nın kendi IP'si (altın şablon, tam 3D)

*Çalışan ad: **Bibo Bash**. Mascot: **Bibo** (bu oyuna ait, paylaşılan tür değil). Alternatifler §6.*

### Premis (self-contained, store-safe, çocuk-uyumlu)
**Bibo**, sessiz bir şehir bloğunu şık bir kaos yığınına çeviren lastik, yaramaz bir küçük karakterdir. Mahallenin temizlik ekibi **Tidy Bots** düzeni geri getirmeye çalışır. Sen prop kırıp NPC'leri sektirerek **"Hype"** (kaos skoru) toplarsın — botlar seni durdurmadan. **Şiddet değil, slapstick fizik komedisi**; kimse incinmez, herkes sektikçe güler. Şehir çapında bir mitoloji/enerji yok — tek blok, yoğun etkileşim, kısa seans.

### Kadro (mekanik arketip → karakter)
- **Oyuncu — Bibo:** özelleştirilebilir lastik maskot (kostüm açılımları).
- **Bystander Bibolar** (panic): kaçışır, sek, tepki verir.
- **Tidy Bots** (guard/antagonist): düzeni geri getiren komik temizlik botları.
- **Hurler'lar** (thrower): sana prop fırlatan yaramazlar.
- **Shopkeep** (vendor): "aman dükkânım!" mizahı.
- **Hype-Cam** (referee): olayı yayınlayan dron; skoru/combo'yu görünür kılar.
- **Boss'lar** (harita başı isimli): örn. baş temizlikçi **Superintendent Sib**, dev cila-robotu **Big Mop**.

### Tam 3D (kilitli)
CharacterBody3D oyuncu, 3D NPC, fizik-tabanlı kırılabilir prop, takip kamerası. Eski "2D sim + dekoratif 3D" hibriti atıldı. Ağır gerçekçi yıkım YOK — temiz kırılma durumları + squash/stretch + fake ragdoll knockback.

### Görev çerçeveleme (6 tip, artık anlatısal)
destruction = "blokta X hasar" · combo = "Hype zinciri" · survive = "Tidy Bots dalgası" · escape = "botlar gelmeden kaç" · boss = isimli boss · brawl = "Hurler çetesini dağıt".

### Görsel kuzey yıldızı (CC0 ile ulaşılabilir)
Parlak low-poly oyuncak-blok. CC0 low-poly şehir kitleri (Kenney City, Quaternius) marka paletine boyanır; Bibo özgün modellenir (kapsül + büyük gözler).

---

## 3. Diğer 3 oyun — her biri kendi IP'si (house style içinde, sonra detaylandırılır)

Aynı house style (lastik-yaratık, parlak low-poly), ama her biri **kendi maskotu + dünyası**. Bibo/Chaos'a bağlı değil.

| Eski (at) | Tür (korunur) | Yön (kendi IP'si — placeholder) |
|---|---|---|
| Meme Dash Arena | Portre 3-şerit runner | Kendi koşucu-yaratık maskotu + kendi koşu dünyası |
| Merge Meme Market | Portre 5×5 merge | Kendi dükkâncı-yaratık maskotu + kendi pazar dünyası |
| Parkour Fail Simulator | Yatay fail-platformer | Kendi sakar-yaratık maskotu + kendi engel dünyası |

Bunların yaratıcı işlemi, Bibo Bash şablonu kanıtlandıktan sonra (port fazında) yapılır.

---

## 4. Naming/legal düzeltmeleri

- "meme / shitpost / fail" adlarını at; `merge-shitpost-market` klasörü küfürlü → repo bölme sırasında yeniden adlandırılacak.
- Yeni adlar sahiplenilebilir, küfürsüz, 8-17 uyumlu, kolay lokalize (TR'de ad aynı kalır, tagline çevrilir).
- LEGAL_IP_CHECK kurallarını (özgün-only, manifest, `internal_original`) koru ve sürdür.
- Kapanış öncesi nihai isimler için resmi marka taraması (launch-gate checklist'te var).

---

## 5. Sahiplik

- Her oyun **kod + IP olarak bağımsız** (ayrı repo, ayrı maskot/dünya).
- Ortak olan: `umuty-engine` (sistemler) + Umuty brand/style kit (palet, UI tema, karakter yapım kuralları).

---

## 6. İsim alternatifleri (geçici, tarama gerekli)

- Bibo Bash mascot: **Bibo** · Wobbo · Bonk · Tumbo · Pip
- Bibo Bash başlık: **Bibo Bash** · Bash Block · Wreck Rascal · Bonk Block
- Antagonist: **Tidy Bots** · Mop Squad · Neatniks

## 7. Onaylanan kararlar
- [x] Her oyun kendi IP'si (paylaşılan evren değil).
- [x] House style: lastik-yaratık maskot + parlak low-poly.
- [x] Chaos = tam 3D, mascot Bibo, çalışan ad "Bibo Bash".
- [ ] Nihai isimler (tarama sonrası).

# Umuty — İÇERİK DERECELENDİRME (IARC) CEVAP SAYFASI

> Bu belge IARC anketini **doldurmak için** yazıldı. Her cevap kodla ölçüldü;
> dayanağı yanında duruyor. Anket yanlış doldurulursa mağaza uygulamayı
> kaldırır — bu yüzden "sanırım" cevabı yok, hepsi dosya:satır ile bağlı.
>
> ⚠ **Önceki durum:** depoda yaş derecelendirme notu olarak YALNIZ dört dosya
> vardı ve dördü de artık var olmayan proje adlarına aitti
> (`chaos-street-arena`, `meme-dash-arena`, `merge-shitpost-market`,
> `parkur-fail-simulator`). 2026-11-08'de `/Volumes/ZA/.umuty-olu/` altına
> alındılar; yayımlanacak oyunlar için hiç not yoktu.

## En riskli iki soru

### 1 · "Simulated Gambling" (kumar simülasyonu)

| oyun | cevap | dayanak |
|---|---|---|
| **card-royale** | **EVET** | 56 oyunun DÖRDÜ simüle kumarhane: Blackjack, Baccarat, Video Poker, Texas Hold'em. Sanal kasa cihazda; bitince **bedava** başa döner. Gerçek para YOK, jeton SATIN ALINAMAZ (`iap_bus.MAGAZA_BAGLI=false`, tek ürün "reklamsız"), ganimet sandığı YOK. |
| okey-classic | HAYIR | Puan tutulur, bahis yoktur. Metin beş dilde "gerçek para kumarı yoktur" diyor. |
| diğer altı | HAYIR | Kumar mekaniği yok. |

⚠ `card-royale`'de **"Casino" adlı oyun kumar DEĞİL** — adı yanıltıcı, mekaniği
farklı. Ankette oyun ADINA göre değil MEKANİĞİNE göre cevap verin.

⚠ `bibo-market`'in rastgele sandığı bugün kumar değil (enerjiyle açılıyor, para
ile değil). **IAP açılırsa** parayla açılan ganimet sandığına döner ve bu soru
yeniden sorulmalıdır.

### 2 · Şiddet

| oyun | cevap | dayanak |
|---|---|---|
| **night-hunt** | hafif/orta, **uzuv kopması YOK** | Ragdoll nişancı. Eklemler hiç kaldırılmıyor, isabet alan uzvun işlev katsayısı 0,15'e düşüyor. Kan: uzvun üstüne çizilen en fazla **4 küçük koyu bordo leke**; sıçrama, iz, birikinti, parçacık **sıfır**. |
| bibo-bash | **şiddet YOK** | NPC'lerde can/ölüm durumu hiç yok (yalnız `ACT` ve `KNOCKED`). 48 arketipin 48'i cansız hedef: robot 24 · balon 8 · şişme 8 · kukla 8. `release_gate.py` "kurban tasarımı" denetimi bunu her koşuda doğruluyor. |
| diğer altı | yok | — |

⚠ night-hunt'ta `uzuv_kopma` adlı bir **ses dosyası** var ve adı anketi yanlış
"EVET"e çağırıyor. Mekanikte uzuv kopmuyor; ses adı eski bir tasarımdan kalma.

## Diğer sorular — on bir oyunun on birinde de aynı

| soru | cevap | dayanak |
|---|---|---|
| Kullanıcı etkileşimi (sohbet, çevrimiçi oyun, kullanıcı içeriği) | **HAYIR** | 1173 `.gd` dosyasında `HTTPRequest` · `HTTPClient` · `WebSocketPeer` · `PacketPeer` · `StreamPeerTCP` · `MultiplayerAPI` → her biri **0** kullanım |
| Konum paylaşımı | HAYIR | konum API'si yok |
| Kişisel bilgi paylaşımı | HAYIR | veri toplanmıyor |
| Dijital satın alma | **HAYIR** | `iap_bus.MAGAZA_BAGLI := false` → **11/11** (2026-11-20'de sayıldı); depoda `BillingClient` / `com.android.billingclient` geçen dosya yok |
| Reklam | **HAYIR** | `ad_bus.SERVIS_BAGLI := false` → **11/11** (2026-11-20'de sayıldı); 2026-11-08'de üretilen sekiz AAB'de reklam SDK'sı **0** — o koşu `sudoku-mozaik` · `payanda` · `ilmek`'i kapsamıyor |
| Korku öğesi | night-hunt: hafif | Vampir/kurtadam teması, jump-scare yok |
| Küfür / uygunsuz dil | HAYIR | çeviri sözlüklerinde küfür yok |

## Beklenen bantlar

Bant anketin kendi algoritmasından çıkar; aşağıdakiler ölçülen içerikten
**beklenen** sonuçtur, garanti değildir.

| oyun | beklenen | en riskli cevap |
|---|---|---|
| aurora-2048 | PEGI 3 · ESRB Everyone | yok |
| bibo-market | PEGI 3 · ESRB Everyone | rastgele sandık (bugün HAYIR) |
| bibo-tumble | PEGI 3 · ESRB Everyone | yok |
| bibo-dash | PEGI 3 · ESRB Everyone | yok |
| bibo-bash | PEGI 3–7 · ESRB Everyone | yıkım teması (şiddet değil) |
| okey-classic | PEGI 3 · ESRB Everyone | "Simulated Gambling" — HAYIR |
| card-royale | **PEGI 12 · ESRB Teen** (kumar simülasyonu) | **Simulated Gambling = EVET** |
| night-hunt | PEGI 12 · ESRB Teen | şiddet düzeyi |
| sudoku-mozaik | PEGI 3 · ESRB Everyone *(ölçülmedi)* | yok — kumar mekaniği **0** |
| payanda | PEGI 3 · ESRB Everyone *(ölçülmedi)* | yok — kumar mekaniği **0** |
| ilmek | PEGI 3 · ESRB Everyone *(ölçülmedi)* | yok — kumar mekaniği **0** |

> ⚠ **Son üç satır 2026-11-20'de eklendi ve diğerleriyle AYNI AĞIRLIKTA
> DEĞİL.** Tablo 2026-11-12'ye kadar sekiz oyunu sayıyordu; `sudoku-mozaik`,
> `payanda` ve `ilmek` hiç yazılmamıştı — yani üç oyun IARC anketine
> kayıtlı bir beklenti olmadan gidecekti.
>
> Bu üç satırda **ölçülen** yalnız şu: kumar/kumarhane mekaniği izi **0**
> (`grep -rliE "kumar|casino|blackjack|poker|bahis" games/<oyun>/scripts`),
> `ad_bus.SERVIS_BAGLI := false`, `iap_bus.MAGAZA_BAGLI := false`, türler
> mantık bulmacası · inşa/zamanlama · blok bulmaca. **Şiddet/korku içeriği
> için ayrı bir içerik denetimi YAPILMADI** — anahtar sözcük taraması
> Türkçede gürültülüdür ("vur", "hasar" kod yorumlarında geçiyor) ve içerik
> denetiminin yerine geçmez. Bant bu yüzden *(ölçülmedi)* etiketli; anketi
> doldurmadan önce üç oyun elle gözden geçirilmeli.

## Yapılması önerilenler (engel değil, risk azaltma)

1. **card-royale'e oyun içi uyarı**: kumarhane oyunlarına girişte "gerçek para
   yoktur, kazanç gerçek kumarda başarı anlamına gelmez" satırı. Bugün böyle bir
   uyarı ve yaş kapısı YOK (`grep` → 0 eşleşme). Birçok mağaza bunu bekler.
2. **night-hunt listelemesine yaş/içerik notu**: en şiddetli oyun o ve beş dilin
   hiçbirinde içerik notu yok.

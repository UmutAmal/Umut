# Card Royale — İÇ NOTLAR (mağazaya GİTMEZ)

> Bu dosya YAYINLANMAZ. İçeriği 2026-11-08'de `LISTING_*.md`
> dosyalarının **tam açıklama bölümünün içinden** çıkarıldı: oradaki
> HTML yorumları Play Console ve App Store Connect düz metin alanlarına
> yapıştırıldığında GÖRÜNÜR olurdu — mağaza sayfasında Türkçe iç
> denetim notları ve `<!-- -->` işaretleri basılırdı.

## TR

```
<!-- ═══════════════════════════════════════════════════════════════════════
     YAYIN ÖNCESİ ZORUNLU DENETİM — DENETİMDE BULUNAN İKİ YANLIŞ BEYAN
     ═══════════════════════════════════════════════════════════════════════

     1) YAŞ BEYANI (düzeltildi). Metinde "Her yaşa uygun" yazıyordu. Uygulamada
        Blackjack, Bakara, Video Poker, Texas Hold'em ve Casino var — yani
        SİMÜLE KUMAR içeriği. Google Play ve App Store bu içerik için yükseltilmiş
        yaş derecesi ister; "her yaşa uygun" beyanı derecelendirme anketiyle
        çelişir ve yanlış beyan sayılır. Ayrıca IARC anketinde "simulated
        gambling" sorusuna DOĞRU cevap verilmelidir.

     2) REKLAM/SATIN ALMA BEYANI. "Reklam yok, uygulama içi satın alma yok"
        ifadesi BUGÜN doğru: gerçek bir AdMob/Billing SDK'sı bağlı değil.
        Ama `scripts/core/card_game_base.gd:171` içinde `reklam_kayip()` kancası
        DURUYOR ve gelir kararı (docs/KALAN_ISLER.md §5) kayıpta video reklam
        göstermek yönünde. Reklam servisi bağlandığı GÜN bu satır yanlış beyana
        döner — mağaza metni ile derleme birlikte güncellenmelidir.

     Bu blok, ikisi de kesinleşene kadar SİLİNMEMELİDİR.
     ═══════════════════════════════════════════════════════════════════════ -->
```

## EN

```
<!-- ═══════════════════════════════════════════════════════════════════════
     PRE-RELEASE REQUIRED CHECK — DENETİMDE BULUNAN İKİ YANLIŞ BEYAN
     ═══════════════════════════════════════════════════════════════════════

     1) YAŞ BEYANI (düzeltildi). Metinde "Her yaşa uygun" yazıyordu. Uygulamada
        Blackjack, Bakara, Video Poker, Texas Hold'em ve Casino var — yani
        SİMÜLE KUMAR içeriği. Google Play ve App Store bu içerik için yükseltilmiş
        yaş derecesi ister; "her yaşa uygun" beyanı derecelendirme anketiyle
        çelişir ve yanlış beyan sayılır. Ayrıca IARC anketinde "simulated
        gambling" sorusuna DOĞRU cevap verilmelidir.

     2) REKLAM/SATIN ALMA BEYANI. "Reklam yok, uygulama içi satın alma yok"
        ifadesi BUGÜN doğru: gerçek bir AdMob/Billing SDK'sı bağlı değil.
        Ama `scripts/core/card_game_base.gd:171` içinde `reklam_kayip()` kancası
        DURUYOR ve gelir kararı (docs/KALAN_ISLER.md §5) kayıpta video reklam
        göstermek yönünde. Reklam servisi bağlandığı GÜN bu satır yanlış beyana
        döner — mağaza metni ile derleme birlikte güncellenmelidir.

     Bu blok, ikisi de kesinleşene kadar SİLİNMEMELİDİR.
     ═══════════════════════════════════════════════════════════════════════ -->
```

## DE

```
<!-- ═══════════════════════════════════════════════════════════════════════
     YAYIN ÖNCESİ ZORUNLU DENETİM (bkz. LISTING_TR.md — aynı iki madde)
     1) YAŞ BEYANI: uygulama SİMÜLE KUMAR içerir (Blackjack, Bakara, Video
        Poker, Texas Hold'em). "Her yaşa uygun" YAZILAMAZ; IARC anketinde
        "simulated gambling" sorusuna DOĞRU cevap verilmelidir.
     2) REKLAM/SATIN ALMA BEYANI: bugün doğru (gerçek SDK bağlı değil), ama
        reklam servisi bağlandığı gün bu metin de güncellenmelidir.
     ═══════════════════════════════════════════════════════════════════════ -->
```

## ES

```
<!-- ═══════════════════════════════════════════════════════════════════════
     YAYIN ÖNCESİ ZORUNLU DENETİM (bkz. LISTING_TR.md — aynı iki madde)
     1) YAŞ BEYANI: uygulama SİMÜLE KUMAR içerir (Blackjack, Bakara, Video
        Poker, Texas Hold'em). "Her yaşa uygun" YAZILAMAZ; IARC anketinde
        "simulated gambling" sorusuna DOĞRU cevap verilmelidir.
     2) REKLAM/SATIN ALMA BEYANI: bugün doğru (gerçek SDK bağlı değil), ama
        reklam servisi bağlandığı gün bu metin de güncellenmelidir.
     ═══════════════════════════════════════════════════════════════════════ -->
```

## FR

```
<!-- ═══════════════════════════════════════════════════════════════════════
     YAYIN ÖNCESİ ZORUNLU DENETİM (bkz. LISTING_TR.md — aynı iki madde)
     1) YAŞ BEYANI: uygulama SİMÜLE KUMAR içerir (Blackjack, Bakara, Video
        Poker, Texas Hold'em). "Her yaşa uygun" YAZILAMAZ; IARC anketinde
        "simulated gambling" sorusuna DOĞRU cevap verilmelidir.
     2) REKLAM/SATIN ALMA BEYANI: bugün doğru (gerçek SDK bağlı değil), ama
        reklam servisi bağlandığı gün bu metin de güncellenmelidir.
     ═══════════════════════════════════════════════════════════════════════ -->
```

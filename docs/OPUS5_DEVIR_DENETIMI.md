# OPUS 4.8 → OPUS 5 DEVİR DENETİMİ — Özet İndeks

> 2026-07-22 · Kullanıcı Opus 4.8'in işlerini Opus 5'e devretti.
> Proje-başına ayrıntılı notlar ve fazlar:
> - [`games/aurora-2048/docs/AUDIT_OPUS5.md`](../games/aurora-2048/docs/AUDIT_OPUS5.md)
> - [`games/card-royale/docs/AUDIT_OPUS5.md`](../games/card-royale/docs/AUDIT_OPUS5.md)

## Devralınan iki proje

| | Aurora 2048 | Card Royale |
|---|---|---|
| Kod | 2.107 satır / 7 script | **12.634 satır / 68 script** |
| İçerik | 1 oyun, 4 mod, 12 tema | **48 oyun** (hepsi oynanabilir) |
| Test | **1** (PASS) | **56** (55/55 PASS) |
| Görsel cila | Yüksek (aurora, taç taşı, REKOR) | Yüksek (prosedürel kart, atmosfer, juice) |
| Müzik | yok | **yok** |
| Ayarlar ekranı | yok (yalnız sustur) | **yok** |
| Duraklat | yok | **yok** |
| Yerelleştirme | **yok** (sabit TR) | **yok** (sabit TR) |
| Sürüm / ikon | version yok, ikon varsayılan | **ikisi de yok** |
| Export preset | var | **yok** |
| Mağaza seti | **TAM** | **hiç yok** |

## En kritik üç bulgu

1. **Card Royale paketlenemiyor.** Export preset, sürüm, ikon, mağaza seti — hiçbiri yok.
   12.6k satırlık en büyük ürün, bugün itibarıyla APK/AAB üretemez durumda. (Aurora bu
   konuda hazır.) → *Card Royale FAZ A*
2. **İki projede de yerelleştirme yok.** `tr()` kullanımı sıfır, tüm metinler sabit Türkçe.
   Aurora'nın mağaza listesi İngilizce ama oyunun kendisi İngilizce açılmıyor. Bibo tarafında
   5 dilli altyapı hazır → **ortak çözüm**. → *her iki projede FAZ A/B*
3. **Toplanan ilerleme oyuncuya gösterilmiyor (Card Royale).** `*_wins`, `*_bank`,
   `*_best_time` kaydediliyor ama hub'da bunları gösteren tek satır kod yok — klasik
   "ölü içerik" kalıbı. → *Card Royale FAZ C*

## Ortak (iki projeyi birden ilgilendiren) işler

- **Yerelleştirme altyapısı** — tek desen, iki projeye uygulanır (bibo LocaleBus referans).
- **Kabuk paritesi** — ayarlar (ses seviyeleri/dil/titreşim/sıfırlama) + duraklat.
- **Müzik + kredi ekranı** — CC-BY seçilirse atıf ekranı aynı fazda zorunlu olur.
- **Sürüm tek-kaynağı** — `config/version` → export preset → oyun içi etiket
  (bibo'da 2026-07-22'de bu desen uygulandı, referans alınabilir).

## Sıralama önerisi (bağımlılığa göre)

1. **Card Royale FAZ A** (paketlenebilirlik) — tek başına yayın engeli, en acil.
2. **Ortak yerelleştirme** (Aurora FAZ A.3 + Card Royale FAZ B.8) — birlikte yapılırsa tek iş.
3. **Ortak kabuk paritesi** (ayarlar + duraklat + müzik) — iki projeye aynı desen.
4. **Aurora FAZ C** (main.gd bölünmesi + test kapsamı) — borç kapatma.
5. **Derinlik fazları** (her iki projenin FAZ D'si) — ürün olgunlaşması.
6. **Program-sonu ortak faz** — reklam/IAP + KVKK, dört bibo + iki Opus projesi birlikte.

> Denetim yöntemi: kod okuma, katalog/sahne eşleştirmesi, temiz-save ile tam test koşusu,
> canlı kare yakalama, varlık + lisans envanteri. Yüzde iddiası kullanılmadı; her satır ölçüm.

# Yerelleştirme — ölçülmüş durum

> **Bu dosya 2026-10-31'de baştan yazıldı.** Eski hâli kırk satırın kırkında
> yanlıştı: "iki dil (en, tr)" diyordu (gerçek **beş**), var olmayan üç oyunu
> listeliyordu (`meme-dash-arena` · `merge-shitpost-market` ·
> `parkur-fail-simulator` — üçü de `games/Eski/` altında), ve doğrulayıcı
> olarak `scripts/validate_repo.py`'yi gösteriyordu (o betik bugün
> **çalıştırılınca çöküyor**: `FileNotFoundError: games/meme-dash-arena/godot/
> data/stages.json`). Gerçek mekanizmalardan hiç söz etmiyordu.

## Kapsam

On bir oyun da **beş dilde**: `tr` · `en` · `de` · `es` · `fr`.

## İKİ AYRI MEKANİZMA VAR — hangi oyun hangisini kullanıyor

Bu, deponun en çok yanlış anlaşılan yerlerinden biri. Tek bir yerelleştirme
yolu yok, **iki tane** var ve araçlar ikisini birden taramıyor.

### A) CSV + Godot çeviri dosyası — dört bibo oyunu

`games/<oyun>/locale/ui.csv`, sütunlar: `keys,tr,en,de,es,fr`.
Anahtarlar `SHELL_HAPTIC` gibi BÜYÜK_HARF kodları; kod `tr("SHELL_HAPTIC")`
çağırır. `LocaleBus` autoload'ı dört oyunun `project.godot`'unda kayıtlı
(`shared/godot/umuty_core/autoload/locale_bus.gd`).

| oyun | anahtar |
|---|---:|
| bibo-market | 1013 |
| bibo-tumble | 490 |
| bibo-bash | 365 |
| bibo-dash | 197 |
| **toplam** | **2065** |

### B) Kaynak-dize-anahtar sözlüğü — dört bibo oyunu dışındaki yedi oyun

`games/<oyun>/scripts/systems/loc.gd`. Anahtar, **Türkçe metnin kendisidir**:

```gdscript
"YENİDEN BAŞLA": "PLAY AGAIN",     # loc.gd:49  (en bloğu)
"YENİDEN BAŞLA": "NEU STARTEN",    # loc.gd:393 (de bloğu)
```

Kod `b.text = "YENİDEN BAŞLA"` yazar; Godot dili değişince çevirir. Dosya
`en` · `de` · `es` · `fr` olmak üzere **dört dil bloğu** taşır (`tr` kaynak
olduğu için bloğu yok; `_ready()` içinde kimlik çevirisi olarak kurulur —
yalnız yabancı diller kayıtlıyken Godot `tr` seçimini düşürüyordu).

| oyun | eşleme satırı | dil bloğu |
|---|---:|---:|
| card-royale | 751 | 4 |
| okey-classic | 460 | 4 |
| aurora-2048 | 137 | 4 |
| night-hunt | 69 | 4 |

Yukarıdaki dört satırın sayıları 2026-10-31 ölçümüdür. Sonradan eklenen üç oyun (payanda, sudoku-mozaik, ilmek) aynı desendedir — her birinde `scripts/systems/loc.gd` vardır, `locale/` dizini yoktur, dört dil bloğu taşır — ama eşleme satırı sayıları bu tabloda ölçülmedi. Mekanizma-oyun eşlemesi (2026-11-20): A = `ls games/*/locale/ui.csv` (dört bibo oyunu); B = `find games -name loc.gd -not -path '*/Eski/*' -not -path '*/addons/*'` (yedi oyun).

⚠ **Bu desen bir kusur DEĞİL.** 2026-10-31'de bir tarama `royale_shell.gd`'de
13 "sabit Türkçe arayüz dizesi" buldu ve kusur sandı; o dizelerin hepsi
çeviri anahtarıydı ve `loc.gd`'de dört dilin dördünde de karşılığı vardı.
Tarama yapan: bir dize gördüğünde `loc.gd`'ye bakmadan karar vermeyin.

## Kurallar

1. Oyuncunun göreceği yeni metin **asla** çevrilmeden eklenmez.
2. Hangi mekanizmayı kullanacağın **oyuna bağlı** (yukarıdaki A/B tablosu).
   Bir oyuna yanlış mekanizmayla anahtar eklemek sessizce hiçbir şey yapmaz.
3. A grubunda: `ui.csv`'ye satır eklenir, beş sütunun beşi doldurulur.
4. B grubunda: `loc.gd`'nin **dört dil bloğunun dördüne** de eklenir. Üçünü
   doldurup birini atlamak, o dilde Türkçe metin gösterir.
5. Aynı anlamın çevirisi oyunlar arasında **aynı** olmalı. Ortak arayüz
   terimleri (MÜZİK · SES EFEKTLERİ · TİTREŞİM · AYARLAR · KÜNYE · DİL)
   için `games/card-royale/scripts/systems/loc.gd` referans alınır.

## Doğrulama

| araç | ne yapıyor | kapsam |
|---|---|---|
| `python3 tools/qa/anahtar.py` | eksik çeviri anahtarı arar | — |
| `python3 tools/qa/i18n.py` | **oyunu her dilde gerçekten AÇAR** (Godot başlatır, 8×5 = 40 koşum) | 8/8 |
| `python3 tools/qa/turkish.py` | Türkçe karakter/biçim denetimi | ⚠ yalnız `locale/*.csv` tarıyordu → 4/8 oyun. 2026-10-31'de `loc.gd` da kapsama alındı |
| `python3 tools/qa/tasma.py` | metin taşması (dile bağlı) | ekran bazlı |
| görsel tur (`tur.py --lang <dil>`) | beş dilin beşi de gözle görüldü | fr turu 2026-09-26 |

~~`scripts/validate_repo.py`~~ **ÖLÜ** — var olmayan üç oyunu denetliyor,
çalıştırılınca çöküyor. Doğrulayıcı olarak kullanılmaz.

## Bilinen kör noktalar

* `anahtar.py` **bildirilen** anahtarların varlığını denetler; kaynak-dize-
  anahtar deseninde bir dizenin `loc.gd`'de karşılığı olup olmadığını
  sormaz. B grubunda eksik bir çeviri bu kapıdan geçer.
* **Ayarlar · duraklat · sonuç · dükkân ekranlarının görsel tabanı 8/8
  oyunda YOK** (`docs/qa/baselines/` 64 kare, 57'si card-royale masası,
  7'si yedi oyunun tek ana karesi). Yani bu dört ekranda dile bağlı taşma
  hiç ölçülmedi. Beş dilde tur yapıldı ama turlar da ana ekranları çekiyor.
* `de` · `es` · `fr` için mağaza ekran görüntüsü **yok** (listeleme metni
  var). Play, kare bulunmayan dilde varsayılan dilin karelerini gösterir —
  yayını bloklamaz, ama o pazarlarda kareler Türkçe görünür.

---

## sudoku-mozaik (dokuzuncu oyun, 2026-11-12)

Depo deseni birebir uygulandı: kaynak dil Türkçe, anahtar = Türkçe metnin
KENDİSİ, `tr` için kimlik çevirisi kayıtlı (yoksa Godot geri-düşüşle başka
dili uygular — card-royale'de yaşanmıştı).

| dil | etiket | sızıntı |
|---|---|---|
| en · de · es · fr | 17 | 0 |

İki yapısal nokta:

1. **Varyant ve zorluk adları `Loc` içinde SÖZLÜK olarak duruyor**
   (`VARYANT_AD`, `VARYANT_KURAL`, `ZORLUK_AD`, `ZORLUK_KURAL`) ve arayüz
   onları `varyant_ad()` / `zorluk_kural()` üzerinden çağırıyor. Ekranda
   varyant adı geçen beş ayrı yer var; her birinde `tr()` yazmak yerine tek
   kapıdan geçmek, bir çeviriyi güncelleyip ötekini unutmayı imkânsız kılıyor.
2. **Varyant kuralları çeviriye DÂHİL.** Bu türde en sık terk sebebi "kuralı
   anlamadım"dır; kuralı yalnız Türkçe yazmak dört pazarda oyunu oynanamaz
   yapardı. On iki kural cümlesinin beşi de beş dilde.

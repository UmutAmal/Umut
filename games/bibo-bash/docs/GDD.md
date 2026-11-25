# bibo-bash — Tasarım Belgesi (GDD)

> Bu belge `docs/STUDYO_STANDARDI.md` §A7'nin bölümlerini izler ve §B1'in
> 1. kapısıdır. **Uydurulmuş hiçbir rakam yok** — her sayı ya koddan ya da
> `docs/KALAN_ISLER.md`'deki ölçümlerden geliyor; ölçülmemiş olan yerde
> "ölçülmedi" yazıyor.

---

## 1. Oyun özeti

**Yüksek kavram.** Bir mahalleyi yumrukla dağıt: tek serbest dolaşım
bölgesi, sekiz temalı ilçe, her görev seni başka bir ilçeye bırakıyor.

**Tür ve platform.** 3B yıkım/kapışma arenası · mobil (Android + iOS),
dikey değil YATAY kadraj · tek oyuncu, oturum başına birkaç dakika.

**Hedef oyuncu.** Kısa oturumda somut yıkım doyumu arayan oyuncu; rakip
referansı sokak-kaos oyunları (bkz. `docs/RAKIP_TARAMASI.md`).

**Çekirdek fantezi.** "Dokunduğum her şey kırılıyor ve kalabalık bunu
görüyor." Fantezinin taşıyıcısı HYPE: yıkım arttıkça dünya daha gürültülü
tepki veriyor.

**Mevcut kapsam (koddan).** Tek paylaşılan mahalle: merkez meydan + çevre
yolu + 8 temalı ilçe + bina halkası. Görev tipi ilçeyi seçiyor, dünya
ortak kalıyor.

---

## 2. Tasarım sütunları — somut ölçütlerle

| sütun | ölçüt | bugünkü değer |
|---|---|---|
| **Her şey kırılabilir hissettirmeli** | oyuncuya 6 m içinde en az 1 kırılabilir | `_spill_ring` bunu garanti ediyor (ölçüm sonrası eklendi: eskiden 0'dı ve yıkım görevi 60 sn'de hiç ilerlemiyordu) |
| **Kahraman zeminden ayrılmalı** | figür/zemin ≥3:1 | **21/57 eşik altı** — AÇIK (bkz. §9) |
| **Telefon 60 fps'i görmeli** | kare ≤16,7 ms, pay ≥6× | 8,3 ms · **2,0×** — AÇIK |
| **İlk saniye donmamalı** | takılma yok | **2 takılma / 157 ms** — AÇIK |
| **Ses tek karışımda** | müzik −16 LUFS ±2 | ✅ |

---

## 3. Çekirdek döngü

```
göreve gir → ilçeye düş → kır / yumrukla → HYPE yükselir →
hedef dolar → madalya → sonraki görev (başka ilçe)
```

Döngünün motoru HYPE: her kırık ve her yumruk onu besliyor, dolunca
dünya daha gürültülü tepki veriyor. Oyuncunun kararı NEYİ kıracağı değil,
**hangi sırayla** — çünkü görev tipi hangi eylemin sayıldığını değiştiriyor.

---

## 4. Mekanikler — sırayla

1. **Hareket ve yumruk.** Sanal çubuk + ZIPLA + YUMRUK. Yumruk menzili
   2,2 m (koddan) — yakın dövüş, nişan yok.
2. **Kırılabilir prop.** `BreakableProp`: can, tepki, parçalanma, veri
   güdümlü HYPE ödülü. Değer bandı KAHRAMAN t=0,95 (etkileşilen her şey).
3. **NPC'ler.** Yumruklanabilir; `brawl` görevinin ölçütü.
4. **Patron.** `Boss.tscn`; `boss` görevinin ölçütü patron isabeti.
5. **İlçe kimliği.** 8 tema, her birinin kendi prop paleti ve zemin tonu.

---

## 5. Görev tipleri ve ölçütleri (koddan, `mission_system.gd`)

| tip | ölçülen |
|---|---|
| `destruction` | kırılan prop |
| `combo` | tepe kombo |
| `brawl` | yumruklanan NPC |
| `escape` | kırık + yumruk (kaos kotası) |
| `boss` | patron isabeti |
| `survive` | süreyi tamamlamak |

Her görev bir süre taşıyor ve sonunda madalya veriyor.

**Düzeltilmiş kusur:** patron madalyası eskiden ulaşılamazdı; ölçüt
`boss_hits`e çevrildi ve `tests/boss_madalya.gd` iki yönlü sınıyor
(hem ulaşılamaz hem bedava olmadığını).

---

## 6. Oyuncu eylemleri · kısıtlar · geri bildirim

| eylem | kısıt | geri bildirim |
|---|---|---|
| yürü | çubuk | kamera takibi |
| zıpla | zemin teması | sıçrama animasyonu |
| yumruk | 2,2 m menzil | darbe efekti + HYPE artışı + ekran sarsıntısı |
| kır | prop canı | parçalanma + kor + ses |

Durumlar: serbest · görev aktif · patron · bitiş. Can göstergesi beş kalp.

---

## 7. İlerleme · ekonomi · bağımlılıklar

- **HYPE** oturum içi kaynak; görev ilerlemesini ve tepkiyi sürüyor.
- **Madalya** görev sonu ödülü, kalıcı ilerleme.
- **Reklam:** `ad_bus.gd` sıklık sınırıyla, yalnız kayıpta
  (bkz. [[gelir kararları]] — tumble ve night-hunt'ta reklam KASITLI yok).

**Ölçülmedi:** lavabo/musluk oranı modellenmedi; §B3b'nin ekonomi ölçütü
bu oyunda açık.

---

## 8. Bölge yapısı

Tek mahalle, sekiz ilçe. Görev `arena_index → tema` eşlemesiyle oyuncuyu
bir ilçeye bırakıyor; dünya paylaşılıyor, yani ilçeler arası yürünebiliyor.
Mesafe kesmesi 85–90 m (`LodUtil`), boy katsayısı 110 (kaybolma boyu ≈8 px).

---

## 9. Riskler ve AÇIK ölçütler

1. **Figür/zemin 21/57 eşik altı.** Kök sebep ölçüldü: görünür yüzeylerin
   %56'sı bandsız beyaz (bkz. `KALAN_ISLER` 0z-cc/0z-dd). Üç çözüm denendi,
   üçü de çürüdü. Doğru yol bandı kaynağında, rol bilinerek uygulamak.
2. **Kare payı 2,0× (hedef 6×).** Çizim çağrısı darboğaz DEĞİL (ölçüldü:
   126 çağrı 0,19 ms). Sıradaki kol ölçülmedi.
3. **İki takılma (~157 ms).** Biri adlandırılamadı; altı hipotez çürüdü.
4. **Eğlence kapısı koşulmadı** — izlenen oynatma testi yok.

---

## 10. Doğrulama

| kapı | araç | durum |
|---|---|---|
| derleme | `derleme.py` | ✅ |
| davranış | `run_tests.py` (21 test) | ✅ |
| görsel | `visual.py` | ✅ |
| okunurluk | `figureground.py` | ❌ 21/57 |
| metin taşması | `tasma.py` (5 dil) | ✅ |
| kare/çizim | `standards.py` | ❌ pay 2,0× |
| ses | `ses_olcum.py` | ✅ |

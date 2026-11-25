# UmutySymbols.ttf — nereden geldi

Bu dosya DÖRT OFL yazı tipinden yalnız GERÇEKTEN KULLANILAN 56 simge alınarak
birleştirildi. Amaç sistem emoji yazı tipine bağımlılığı kaldırmak:

> Android 15'ten beri `NotoColorEmoji.ttf` COLRv1 biçiminde ve Godot 4.6.2 onu
> çizemiyor. Sistem yedeğine düşen her emoji ekranda SESSİZCE kayboluyor.
> (Android 16 emülatöründe ölçüldü — `docs/ELLE_TEST_BULGULARI.md` §82.)

| kaynak | lisans | alınan |
|---|---|---|
| Noto Emoji (statik, wght 400) | OFL 1.1 | 46 emoji |
| Noto Sans Math | OFL 1.1 | `─` `→` `✓` `⌐` |
| Noto Sans Symbols 2 | OFL 1.1 | `✕` `★` `◆` `◇` `▸` |
| Noto Sans Symbols (statik) | OFL 1.1 | `ⓘ` |

Üretim:
1. Değişken yazı tipleri `fontTools.varLib.instancer` ile wght=400'e sabitlendi
   (Godot 4.6.2 değişken ekseni uygulamıyor, bkz. §75).
2. Dördü de `fontTools.subset` ile yalnız kullanılan kod noktalarına indirildi.
3. Noto Emoji 2048 upem, diğerleri 1000 — `scaleUpem` ile 2048'e çekildi.
4. `fontTools.merge` ile tek dosyada birleştirildi. Toplam 22,6 KB.

Dört lisansın tam metni `OFL.txt` içinde arka arkaya duruyor. Hiçbirinin saklı
adı (Reserved Font Name) kullanılmıyor.

Bağlanması `addons/umuty_engine/scripts/simge_yedegi.gd` ile yapılır; her
oyunun ana betiği `_ready()` içinde `SIMGE_YEDEGI.kur()` çağırır.

Yeni bir simge eklenirse `tests/simge_cizilebilir.gd` DÜŞER ve bu dosya
yukarıdaki adımlarla yeniden üretilmelidir.

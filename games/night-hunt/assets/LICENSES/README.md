# Varlık Lisans Kaydı — Night Hunt

> 2026-08-13 denetiminde oluşturuldu. Diğer yedi oyunun lisans kaydı vardı,
> night-hunt'ta yoktu. Denetim sonucu: **bu oyunda üçüncü taraf varlık YOK** —
> ama "yok" da kayda geçmelidir, yoksa eksiklik ile temizlik ayırt edilemez.

Yalnız şu lisanslar kabul edilir: **CC0-1.0, Public Domain/Unlicense,
OFL-1.1 (yazı tipi), CC-BY-4.0 (atıf zorunlu)**.

| asset_id | dosya(lar) | kaynak | lisans | atıf | not |
|---|---|---|---|---|---|
| umuty_nh_audio | assets/audio/*.ogg (16 dosya) | depo betiği: `scripts/generate_night_hunt_audio.py` | internal_original | hayır | Sesler indirilmedi, ÜRETİLDİ. Betik depoda duruyor ve dosya adları birebir onun ürettikleriyle eşleşiyor: atis_pompali.ogg, atis_tabanca.ogg, atis_tufek.ogg, bos_tetik.ogg, dalga_basi.ogg, gece_ortam.ogg ... |
| umuty_nh_branding | assets/branding/*.png | depo malı (özgün) | internal_original | hayır | Uygulama ikonu ve mağaza görselleri; `branding/` altındaki özgün çalışmadan türetildi. |
| umuty_nh_art | oyun içi tüm görseller | kod-çizimli | internal_original | hayır | Arazi, binalar, karakterler ve ragdoll uzuvları `scripts/` içinde `_draw()` ile çiziliyor; hiçbir dış görsel dosyası yok. |

## Doğrulama (2026-08-13)
- `assets/` altında toplam 48 dosya: 16 ses + 8 marka görseli + `.import` eşleri.
- Dış kaynaklı model, doku, yazı tipi ya da müzik **yok**.
- Bu yüzden atıf ekranı zorunluluğu da doğmuyor. (Godot Engine MIT bildirimi
  ayrı bir konu — bkz. docs/KALAN_ISLER.md.)

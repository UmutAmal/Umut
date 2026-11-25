# Umuty Core

Shared Godot helpers live here and are mounted into each game through the local `addons/umuty_core` symlink.

Included in this baseline:

- shared save bus
- shared debug bus
- JSON stage library loader
## ⚠ ÜÇ MODÜL KALDIRILDI (2026-10-31)

`premium_canvas.gd` (446 satır), `manifest_registry.gd` (`UmutyManifestRegistry`)
ve `stage_library.gd` (`UmutyStageLibrary`) **canlı sekiz oyunda sıfır referanslı**
olduğu ölçülüp `/Volumes/ZA/.umuty-olu/kod/olu_moduller_2026-10-31/` altına
taşındı (11 kaynak + 11 `.uid`).

Bu README daha önce `premium_canvas.gd`'yi *"dört oyunun kullandığı ortak
yardımcı"* diye tanıtıyordu. **Yanlıştı:** tek kullanıcısı arşivdeki
`games/Eski/merge-shitpost-market`. İddia hiç ölçülmemiş, ve 446 satır ölü kod
"paylaşılan altyapı" gibi okunuyordu.

Bugünkü gerçek görsel hattı: `shared/godot/umuty_engine/scripts/` altındaki
`ui_kit.gd` · `palet.gd` · `tipografi.gd` · `hareket.gd` · `isik.gd` ·
`stylize.gd` · `value_scale.gd` · `temas_golge.gd` — bunlar GERÇEKTEN çağrılıyor
(bağlılık ölçümü: `python3 tools/qa/kaynak_baglilik.py`).

Geri gerekirse taşıma dizininden alınır. Silinmedi.

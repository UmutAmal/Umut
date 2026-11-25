extends CcgView
## CCG Arena — ailenin TEMEL varyantı: ek kural yok, klasik minyon havuzu.
##
## ── ESKİDEN BU DOSYA 259 SATIRLIK AYRI BİR UYGULAMAYDI (2026-11-09) ──────
## `scripts/core/ccg_view.gd` (`CcgView`) CCG ailesinin ortak tabanı olarak
## yazıldığında dört varyant (Canavar Arenası · Diyar Büyücüleri · Enerji
## Ustaları · Sıra Düellosu) ona taşındı, ama ailenin ADINI TAŞIYAN temel
## sahne eski kopyada bırakıldı. Sonucu KAREDE görüldü: dört varyant
## `vcard`/`vtoken` ile prosedürel kart sanatı, tehdit halkası ve vuruş
## juice'u çizerken "CCG ARENA" düz renkli dikdörtgenler çiziyordu. Hiçbir
## kapı görmedi — kopya kod kendi içinde tutarlıydı.
##
## Eski dosyanın kopyası: /Volumes/ZA/.umuty-olu/2026-11-09/ccg_view_duz_kopya.gd
## (silinmedi, TAŞINDI — bu deponun ölü kod kuralı.)

const POOL := [
	{"name": "İMP", "cost": 1, "atk": 1, "hp": 2, "icon": "flame", "col": "#8E44AD", "rare": 0},
	{"name": "GOBLİN", "cost": 1, "atk": 2, "hp": 1, "icon": "axe", "col": "#27AE60", "rare": 0},
	{"name": "OKÇU", "cost": 2, "atk": 3, "hp": 2, "icon": "bolt", "col": "#CA6F1E", "rare": 0},
	{"name": "KURT", "cost": 2, "atk": 2, "hp": 3, "icon": "eye", "col": "#566573", "rare": 0},
	{"name": "ŞÖVALYE", "cost": 3, "atk": 3, "hp": 4, "icon": "shield", "col": "#2E86C1", "rare": 0},
	{"name": "BÜYÜCÜ", "cost": 4, "atk": 5, "hp": 3, "icon": "aura", "col": "#9B59B6", "rare": 1},
	{"name": "EJDER", "cost": 5, "atk": 6, "hp": 6, "icon": "flame", "col": "#C0392B", "rare": 1},
	{"name": "DEV", "cost": 6, "atk": 6, "hp": 8, "icon": "hammer", "col": "#7B241C", "rare": 2},
]

## Başlık hub döşemesiyle AYNI olmalı: döşeme "Mana Arenası" diyor,
## ekran "CCG ARENA" diyordu — oyuncu başka bir oyuna girdiğini sanır.
func game_title() -> String: return "MANA ARENASI"
func pool() -> Array: return POOL

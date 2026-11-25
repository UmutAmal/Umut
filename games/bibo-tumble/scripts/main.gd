extends Node3D

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")

# ── QA KANCALARI YALNIZ HATA AYIKLAMA DERLEMESİNDE OKUNUR ───────────────────
#
# Bu dosyadaki `OS.get_environment(...)` çağrıları geliştirme/ölçüm kancasıdır.
# Denetimde bulundu: yayın koduna gömülü duruyorlardı ve bazıları oynanışı
# doğrudan değiştiriyordu — `TUMBLE_COURSE` kayda `course_unlocked` yazıp TÜM
# bölümleri kalıcı açıyor, `NH_QA_AIM` nişanı devralıp otomatik ateş ediyor,
# `DASH_DIST` mesafeyi ileri sarıyor.
#
# GERÇEKÇİ CİDDİYET: normal bir Android/iOS cihazında kullanıcı uygulamaya
# ortam değişkeni geçiremez (kök ya da adb gerekir), yani telefonda pratik bir
# istismar değildi. Ama masaüstü dışa aktarımında tek satırlık bir kabuk
# komutuyla çalışır ve her hâlükârda hata ayıklama kancasının yayın
# derlemesinde durmasının bir gerekçesi yok.
#
# `OS.is_debug_build()` editörden/kaynaktan koşarken true döner, dışa
# aktarılmış YAYIN derlemesinde false. Böylece QA araçları (tools/qa/*)
# çalışmaya devam eder, oyuncunun eline geçen sürümde kanca ölüdür.
#
# ⚠ AMA YALNIZ MASAÜSTÜNDE. Ölçüldü (2026-11-08, emülatöre sonda konarak):
# Android'de uygulamaya ortam değişkeni GEÇİRİLEMİYOR ve `am start --esa
# command_line_args` ekstrası da ulaşmıyor (üç anahtar denendi). Yani
# buradaki kancalar CİHAZDA HİÇ ÇALIŞMAZ — masaüstü Godot koşumlarında
# çalışır. Cihazda bayrak gerekiyorsa yol `user://.qa_bayrak` dosyasıdır;
# örneği `night-hunt/scripts/main.gd:_qa_kanca()`.

## KADRAJ DERECELENDİRMESİ — vinyet + köşe soluklaştırma + ayrık tonlama.
## Ölçüm altı oyunun altısında da histogramın GÖLGE bandının boş olduğunu
## gösterdi; siyah çıpası olmayan görüntü ne kadar renk katılırsa katılsın
## "yıkanmış" görünür. Bkz. addons/umuty_engine/scripts/frame_grade.gd
const FRAME_GRADE := preload("res://addons/umuty_engine/scripts/frame_grade.gd")
## YÜZEY KİTİ — kalaslar tek renk ahşap dokusuydu; damar kabartması ışığı yakalar.
const SURFACE := preload("res://addons/umuty_engine/scripts/surface_kit.gd")
## STİLİZE YÜZEY: düz Lambert yerine basamaklı ışık + soğuk gölge + kenar ışığı.
const STYLIZE := preload("res://addons/umuty_engine/scripts/stylize.gd")
## ── DEĞER BANDI — BU OYUNDA HİÇ ÇAĞRILMIYORDU ──────────────────────────────
##
## `value_scale.gd` depoda duruyor ve bibo-market onu 16 yerde çağırıyor;
## bibo-tumble SIFIR kez çağırıyordu. Sonucu ölçüldü (`tools/qa/figureground.py`,
## "ÇÜRÜK ÇATILAR" parkuru): üç figürün ÜÇÜ de 3:1 eşiğinin altında, ortanca
## 1,51:1. Sebep tercih değil EKSİKLİK — sahnede değer hiyerarşisi kurulmamıştı:
## çatı kalasları, arka plan tepeleri ve dekor evleri hepsi 0,6–0,9 parlaklıkta,
## yani kahramanla aynı ya da ondan AÇIK. Göz en açık alana gider; burada o alan
## dekordu.
const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")
## İNSAN RİG'İ — tribün seyircisi için. Oyuncu zaten bunu kullanıyor
## (bkz. entities/player_tumble.gd); seyirci blok figür kalırsa aynı karede
## iki ayrı üslup çarpışır.
const HUMAN_RIG := preload("res://scripts/systems/human_rig.gd")
## Bibo Tumble — TV-show parkour: hand-built "episode" courses with gaps, crate
## hazards, moving platforms, a checkpoint and a finish arch. Timer + fails +
## per-course medals; finishing a course unlocks the next episode.

## Episode list — each course is a hand-built show stage. Platform rows:
## [x, y, w] static, or [x, y, w, axis("v"/"h"), amplitude, speed] moving.
## ═══════════════════════════════════════════════════════════════════════════
## PARKURLAR KODDAN VERİYE TAŞINDI (2026-08-21)
## ═══════════════════════════════════════════════════════════════════════════
##
## 40 parkur burada sabit dizideydi: **204 satır / 13,3 KB**, `main.gd`'nin
## %11'i. Hedef 320 parkur — aynı biçimde tutmak 1640 satır ve ~104 KB demekti,
## dosya ~3266 satıra çıkardı. `icerik_db.gd` başlığı bu durumu birebir tarif
## ediyor: "koda gömmek sürdürülemez, gözden geçirilemez, test edilemez."
##
## Elle yazılmış 40 parkur `elle: true` işaretiyle korunuyor ve üreteç onlara
## hiç dokunmuyor — oyunun zorluk eğrisini kuran asıl tasarım odur.
var COURSES: Array = []


## ── HAYALET BÜTÇESİ ────────────────────────────────────────────────────────
##
## ÖLÇÜLDÜ: 40 kursta kayıt dosyası **138 KB** (30 hayalet). `SaveBus.set_value`
## HER çağrıda tüm durumu JSON'a çevirip diske yazıyor. 320 kursta bu ~1,1 MB
## eder ve tek bir bitiş dört yazım yapıyor — telefonda görünür takılma.
##
## Hayalet, o an oynadığın kursun rekorunu göstermek için var. 320'sini birden
## tutmanın oyuncuya hiçbir faydası yok. En yeni `HAYALET_BUTCE` tanesi kalır,
## gerisi silinir.
const HAYALET_BUTCE := 12

const VFX_FX := preload("res://addons/umuty_engine/scripts/fx_library.gd")

	# YÜZ TEMADAN: `tema.tres` artık `default_font` taşıyor (bkz. tools/qa/tema.py
	# `YUZ_ACIK`). Her etikette tek tek uygulamak gereksizdi — depoda 85
	# böyle çağrı vardı ve hepsi AYNI yüzü yeniden uyguluyordu. Kanıt:
	# night-hunt projede yüzü tanımlıyor ve `font_override` sayısı SIFIR.
	# Kaldırma piksel-nötr doğrulandı: 19/19 test · 2/2 görsel sahne 0 fark.

func _hayalet_budala() -> void:
	var kuyruk: Array = SaveBus.get_value("ghost_kuyruk", [])
	kuyruk = kuyruk.duplicate()
	kuyruk.erase(course_idx)
	kuyruk.append(course_idx)
	while kuyruk.size() > HAYALET_BUTCE:
		var eski = kuyruk.pop_front()
		SaveBus.set_value("ghost_%d" % int(eski), [])
	SaveBus.set_value("ghost_kuyruk", kuyruk)


func _parkur_yukle() -> void:
	var f := FileAccess.open("res://data/content/parkurlar.json", FileAccess.READ)
	if f == null:
		push_error("[tumble] parkurlar.json yok — oyun parkursuz açılamaz")
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Dictionary:
		COURSES = (v as Dictionary).get("parkurlar", [])
	# `name` alanı eski koddan geliyor, veride `ad`. Tek okuma noktası olsun
	# diye burada eşitleniyor — iki ad kullanmak sessiz kırılma üretir.
	for c in COURSES:
		if c is Dictionary and not (c as Dictionary).has("name"):
			(c as Dictionary)["name"] = String((c as Dictionary).get("ad", ""))


## ═══════════════════════════════════════════════════════════════════════════
## BAŞARISIZLIK REPLİKLERİ — DÜŞME TÜRÜNE GÖRE SEÇİLİR
## ═══════════════════════════════════════════════════════════════════════════
##
## KAP: katalogda **40 replik** duruyor, ama bir düşüşte yalnız **5'i** aktif —
## o düşüşün TÜRÜNE ait olan beşi. Aktif kümeyi `player.son_dusme_turu`
## belirler; yani kap bölgeye ya da ilerlemeye değil, OYUNCUNUN NASIL
## DÜŞTÜĞÜNE göre değişir.
##
## NEDEN DÜZ LİSTE DEĞİL — ÖLÇÜLEBİLİR BİR KUSURDU:
## eski beş replik `fails % 5` ile geliyordu. Yani buzda kayan oyuncuya
## "REKLAMLARA GİDİYORUZ!" da gelebiliyordu, trambolinden uçana da. Replik
## düşüşü ANLATMIYORSA şaka kurulumsuz kalır; bibo-tumble bir düşme komedisi
## ve şakanın kurulumu düşüşün KENDİSİDİR. `dusme_turleri.json` her tür için
## zaten bir `replik_tonu` taşıyordu (mağdur · stil puanı · abartılı övgü ·
## suçlama · şaşırmış) — ton verideydi, karşılığı yazılmamıştı.
##
## TEKRAR YASAK: imleç TÜR BAŞINA tutulur ve her düşüşte bir ilerler. Aynı
## türden beşinci düşüşe kadar hiçbir replik ikinci kez çıkmaz, beşi de
## mutlaka çıkar. `fails % 5` bunu garanti ETMİYORDU: araya başka tür girince
## sayaç kayıyor ve bazı replikler pratikte hiç görünmeyebiliyordu — bu
## deponun "6 dalga tipi hiç çıkmıyordu" hatasının tam şekli.
##
## SIRA `dusme_turleri.json` KİMLİKLERİYLE EŞLEŞMEK ZORUNDA (`FAIL_TURLERI`).
## `tests/replik_check.gd` eşleşmeyi kilitliyor: bozulursa replikler sessizce
## yanlış düşüşe takılır ve hiçbir sayı bunu göstermez.
const FAIL_TURLERI := ["kafa_ustu", "yuvarlanma", "kayma", "savrulma",
	"ucma", "carpma", "takilma", "takla"]
const FAIL_LINES := [
	# kafa_ustu — yakalayıcı tür: ayırt edici özelliği olmayan dümdüz düşüş.
	# Sunucunun genel şov replikleri tam buraya ait; anlatacak özel bir şey yok.
	# (Bu beşi eski koddan geliyor — çevirileri ve locale_check bağı korunuyor.)
	["OHHH! NE DÜŞÜŞTÜ!", "REKLAMLARA GİDİYORUZ!", "JÜRİ BUNU KONUŞACAK!",
		"TEKRAR İZLEYELİM Mİ?", "SEYİRCİLER ÇILDIRDI!"],
	# yuvarlanma — çürük platform çöktü · ton: suçu nesneye at
	["ZEMİN ÇÖKTÜ! BİBO YUVARLANDI!", "O TAHTA ZATEN ÇATIRDIYORDU!",
		"PLATFORM SUÇLU! BİBO MASUM!", "YUVARLANARAK İNMEK DE BİR STİL!",
		"ZEMİN KAÇTI! BİZ DÖNDÜK!"],
	# kayma — buz zemin · ton: suçu nesneye at
	["BUZ BUGÜN FAZLA KAYGANDI!", "AYAKKABI SEÇİMİ YANLIŞTI!",
		"KAYARAK GELDİ! KAYARAK GİTTİ!", "PATENSİZ BUZDA İŞ ZORDUR!",
		"BUZ KAZANDI! BİBO KAYDI!"],
	# savrulma — konveyör bandı fırlattı · ton: suçu sisteme at
	["BANT KENDİ BİLDİĞİNİ OKUDU!", "ÜRETİM HATTI BİZDEN YANA DEĞİL!",
		"ŞERİT TERS YÖNE ÇALIŞIYOR!", "SAVRULDUK! SUÇLU BANTTA!",
		"MAKİNELER YİNE İSYANDA!"],
	# ucma — trambolin fırlattı · ton: abartılı övgü
	["MÜTHİŞ UÇUŞ! HEDEF YOKTU AMA!", "KUŞLAR BİLE ALKIŞLADI!",
		"REKOR YÜKSEKLİK! REKOR DÜŞÜŞ!", "HAVACILIK TARİHİNE GEÇTİ!",
		"İNİŞ PİSTİNİ UNUTMUŞUZ SADECE!"],
	# carpma — çark sektirdi, sersem düşüş · ton: mağdur
	["ÇARK ÖNCE VURDU! SONRA SORDU!", "O DARBEYİ BİZ DE HİSSETTİK!",
		"SÜPÜRÜCÜ HİÇ ACIMADI!", "KAFAYA GELDİ! KURALLARDA VAR MI?",
		"ÇARPTIK! DÖNDÜK! DÜŞTÜK!"],
	# takilma — dümdüz zeminde tökezleme · ton: şaşırmış
	["DÜMDÜZ ZEMİNDE! NASIL OLDU?", "HİÇBİR ENGEL YOKTU! YEMİN OLSUN!",
		"AYAĞINA AYAĞI TAKILDI!", "BU SEFER SUÇLAYACAK KİMSE YOK!",
		"TAKILDIK! PEKİ NEYE?"],
	# takla — oyuncu takla attı, iniş tutmadı · ton: stil puanı
	["TAKLA KUSURSUZ! İNİŞ TARTIŞILIR!", "JÜRİDEN ON! DÜŞÜŞTEN SIFIR!",
		"HAVADA ŞAHESER! YERDE FELAKET!", "DÖNDÜ! DÖNDÜ! DÜŞTÜ! AMA ŞIKTI!",
		"STİL PUANI TAM! ZEMİN PUANI YOK!"],
]

## Aktif kümenin imleci — TÜR BAŞINA. `{tur_indeksi: son_kullanilan_indeks}`.
var _replik_imleci: Dictionary = {}
## Son duyurulan replik. İmleç zaten tekrarı keser; bu ikinci kilit, katalogda
## iki türe aynı metin yazılırsa (kopyala-yapıştır) art arda tekrarı önler.
var _son_replik := ""


## Bu düşüşe ait repliği seçer. Saf değil (imleci ilerletir) ama DETERMİNİSTİK:
## rastgelelik yok, aynı düşüş dizisi aynı replik dizisini verir — `replik_check`
## ve görsel regresyon tekrar edilebilirliği buna dayanıyor.
func _fail_replik() -> String:
	var tur := String(player.son_dusme_turu) if player else "kafa_ustu"
	var ti: int = FAIL_TURLERI.find(tur)
	if ti < 0:
		# YEDEK YOL: `dusme_turleri.json`'a yeni bir tür eklenip buraya
		# yazılmazsa oyun repliksiz kalmamalı — yakalayıcının kümesine düşer.
		ti = FAIL_TURLERI.find("kafa_ustu")
	var kume: Array = FAIL_LINES[ti]
	var i: int = int(_replik_imleci.get(ti, -1))
	for _deneme in kume.size():
		i = (i + 1) % kume.size()
		if String(kume[i]) != _son_replik:
			break
	_replik_imleci[ti] = i
	_son_replik = String(kume[i])
	return _son_replik

var course_idx := 0
var plats: Array = []
var crates_x: Array = []
var finish_x := 70.0
var checkpoint_x := 38.0
var gold_t := 14.0
var silver_t := 19.0
var course_root: Node3D
var _movers: Array = []   # [{body, axis, base, amp, spd, t}]
var _crumbles: Array = [] # [{body, col, meshes, state("idle"/"shake"/"gone"), t}]
var _wheels: Array = []   # DÖNER ÇARK: [{pivot, cx, cy, L, period, t}] — Wipeout süpürücüsü
## ÖZEL YÜZEYLİ PLATFORMLAR: trambolin · ufalanan · buz · konveyör · çark ve
## hareketli platformlar. Oyuncunun ÖNCEDEN okuması gereken zeminler bunlar;
## sağlam düz platform buraya girmez (o sakin yüzeydir, figür değil).
##
## NEDEN AYRI BİR DİZİ: bu türlerin üçü (trambolin, buz, konveyör) hiçbir
## listede tutulmuyordu — `_movers`, `_crumbles`, `_wheels` yalnız kendi
## mekaniğini takip etmek için var. Okunurluk sondası (`qa_figure_nodes`) o
## üç türü HİÇ göremiyordu; parkurların çoğunda ölçülen figür sayısı olması
## gerekenin altında kalıyor ve eksik sessizce kayboluyordu.
var _ozel_zeminler: Array = []
var _run_bonks := 0       # şov raporu: bu kurstaki çark sektirmeleri
## ── CESARET SAYAÇLARI ───────────────────────────────────────────────────────
## Tur içi karar buradan okunur: kaç takla atıldı, kaç kez kurtarış yapıldı.
## Şov puanı taklayı ödüllendirir; kurtarış ise DÜŞÜŞ SAYILMAMASINI sağlar.
## İkisi aynı kaynağı tükettiği için oyuncu her seferinde "gösteri mi, güvenlik
## mi" diye seçer — bu oyunun tur içindeki tek gerçek kararı budur.
var _flips := 0
var _saves := 0
var _style := 0
var _clean_streak := 0
var _bravado_label: Label
var _brv_box: HBoxContainer
var _brv_sayac: Label
var _again_btn: Button
var _hayalet_etiketi: Label3D
var _was_grounded := true
var _run_air := 0.0       # şov raporu: en uzun havada kalış
var _air_now := 0.0
var _conveyors: Array = [] # [{mat, dir}] — şerit dokusu akar (yön görsel dili)
## GHOST YARIŞI: rekor koşu 0.1s örneklenir (x,y düz dizi), sonraki koşularda
## yarı-saydam hayalet Bibo o yolu koşar — "kendinle yarış" döngüsü.
var _ghost_samples: PackedFloat32Array = []   # bu koşunun kaydı
var _ghost_best: PackedFloat32Array = []      # rekor koşunun yolu
var _ghost_rig: Node3D
var _ghost_t := 0.0
var _clouds: Array = []   # drifting flat puffs: [{node, spd}]
var _glow: ScreenGlow     # signature-moment screen pulses
var _bands: Array = []    # parallax hill bands — tinted per course (decor variation)
## DÜNYA KİMLİKLERİ: kurs 0-9=D1, 10-19=D2... Her dünya kendi göğü/sisi/bant paleti
## ve platform ahşabıyla gelir — aynı motor, dört ayrı yer duygusu.
## Sunucu kurs-giriş replikleri — dünya başına 3, kurs indeksiyle seçilir.
const INTRO_LINES := [
	["ÇATILARDA RÜZGAR SERT!", "KİREMİTLERE DİKKAT!", "SEYİRCİ COŞTU!"],
	["ŞANTİYEDE KASK TAKILIR!", "VİNÇLER İŞ BAŞINDA!", "BETON DAHA KURUMADI!"],
	["BULUTLARIN ÜSTÜNDEYİZ!", "AŞAĞI BAKMAK YOK!", "HAVA BURADA İNCE!"],
	["IŞIKLAR YANDI, GECE BİZİM!", "YILDIZLAR SAHNEDE!", "BÜYÜK FİNAL KOKUYOR!"],
]

## ── DÜNYA PALETLERİ VERİDEN (2026-08-21) ──────────────────────────────────
## Dört palet koddaydı; hedef 32. Paletler `data/content/dunyalar.json`'da ve
## üreteç her birinin platform/zemin kontrastını ölçüyor: platform zeminden
## ayrılmazsa oyuncu nereye basacağını göremez — görsel tercih değil,
## OYNANABİLİRLİK kusuru (`figureground.py` bu depoda aynı kusuru bir kez
## bibo-market'te dokuz eşyada yakalamıştı).
var WORLDS: Array = []


func _dunya_yukle() -> void:
	var f := FileAccess.open("res://data/content/dunyalar.json", FileAccess.READ)
	if f == null:
		push_error("[tumble] dunyalar.json yok")
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Dictionary:
		WORLDS = (v as Dictionary).get("dunyalar", [])

var _world_plank_body := "#B4AE9E"
var _world_plank_top := "#DAD4C4"
var _sky_mat: ProceduralSkyMaterial
var _env_ref: Environment

var player: PlayerTumble
var _cam: Camera3D
var time_run := 0.0
var fails := 0
var best_time := 0.0
var running := true
var _audio: Array = []
var _music: AudioStreamPlayer
## ── İLK OTURUM REHBERİ ─────────────────────────────────────────────────────
##
## ÖLÇÜLDÜ (2026-09-25, emülatör, temiz kurulum, 60 sn kare dizisi): OYNA'ya
## basıldı ve hiçbir şeye dokunulmadı. Karakter koşuyor, engellere takılıyor,
## spiker esprileri geliyor ("AYAĞINA AYAĞI TAKILDI!", "HİÇBİR ENGEL YOKTU!")
## — ama **ekranda oyuncunun ne yapacağını söyleyen hiçbir şey yok.**
##
## Kontrol iki hareketten ibaret ve ikisi de görünmez:
##   · DOKUN  → zıpla        (`_unhandled_input`, InputEventScreenTouch)
##   · AŞAĞI KAYDIR → takla  (InputEventScreenDrag, relative.y > 14)
## İkincisi özellikle bulunamaz: hiçbir oyuncu kendiliğinden "aşağı kaydır"
## denemez. Yani oyunun kurtarma mekaniği pratikte kapalıydı.
##
## Rehber night-hunt'takiyle (§74) aynı desende: her satır KENDİ hareketi
## kullanılınca söner, ikisi de kullanılınca kayda yazılır ve bir daha çıkmaz.
## Kullanılmasa bile süre dolunca siner — ekranda asılı kalmaz.
const REHBER_ANAHTAR := "tmb_kontrol_ogrenildi"
const REHBER_SURE := 20.0

var _rehber: Control = null
var _rehber_zipla: Label = null
var _rehber_takla: Label = null
var _rehber_zipla_bitti := false
var _rehber_takla_bitti := false
var _rehber_sayac := 0.0

var _hud: CanvasLayer
var _time_label: Label
var _panel: Panel
var _panel_label: Label
var _next_btn: Button
var _course_btns: Array = []
var _shell: GameShell
var _world_tabs: Array = []
var _panel_world := 0          # panelde seçili dünya sekmesi
## Sekme şeridinin ilk dünyası. 32 dünya panele sığmadığı için pencere kayar.
## Ölçüldü: 32 sekme 2516 px, panel 480 px.
const DUNYA_PENCERE := 4
var _dunya_pencere := 0
var _music_path := ""
var _want_music := "res://assets/audio/music/tumble_theme.ogg"
var _sun_ref: DirectionalLight3D
var _world_grass := "#6DAD50"
var _font: Font
var _big: Label            # countdown / WIPEOUT / medal — center stage
var _big_t := 0.0
## ── DUYURU ŞERİDİNİN GENİŞLİĞİ — SIĞDIRMA ÖLÇÜLEREK GEREKTİ ────────────────
##
## `_big` etiketi x=430'dan başlıyor, görüntü alanı 1280 px: kalan şerit
## **826 px**. 72 punto Bangers ile ölçüldü:
##     "SEYİRCİLER ÇILDIRDI!"            (20 kr) → 473 px
##     "THE JURY WILL TALK ABOUT THIS!"  (30 kr) → 749 px
##     42 karakterlik bir replik                 → 1135 px  ← ŞERİTTEN TAŞAR
##
## Replik katalogu beş dile çevriliyor ve Almanca/Fransızca karşılıklar
## Türkçenin belirgin üstüne çıkıyor. Sabit puntoda taşma kaçınılmaz ve taşan
## metin EKRAN DIŞINA gider — yani içerik oyuncuya ULAŞMAZ. Bu yüzden duyuru
## sığdırılır: şeride sığmayan metinde punto küçülür. Kısa duyurular (BAŞLA!,
## TAKLA!, ŞAMPİYON!) 72'de kalır — mevcut görünüm değişmez.
var _duyuru_genislik := 826.0
const DUYURU_PUNTO := 72
const DUYURU_PUNTO_MIN := 34
var _countdown := 3.0
var state := "countdown"   # countdown | run | done
var checkpoint_reached := false
var best_medal := ""

func _ready() -> void:
	# ── SİMGE YEDEĞİ ────────────────────────────────────────────────────
	# Android 15+ renkli emoji yazı tipini Godot çizemiyor; simgeler
	# ekranda SESSİZCE kayboluyor. Pakete konan tek-renk simge yüzü her
	# yazı tipine yedek olarak bağlanır. (bkz. simge_yedegi.gd)
	SIMGE_YEDEGI.kur()
	# ── PALET BAĞLANIR ──────────────────────────────────────────────────
	# `UiKit` renkleri bir palet kaynağına bakar; atanmazsa dosyadaki eski
	# sabitler (240° mor ikincil düğme) kullanılır ve o mor bu oyunun ton
	# ailesiyle hiç kesişmiyor — "tek karede üç ton ailesi" bulgusunun
	# üçüncü ailesi buydu. Bağlanınca düğme oyunun kendi rampasından gelir.
	# Kontrast bağlamadan ÖNCE ölçüldü (bkz. BUTUNLUK_OLCUMU §30): roller
	# birer kademe kaydırıldıktan sonra yazı/gövde 6,39–9,65:1, WCAG AA üstü.
	UiKit.palet = load("res://assets/palet.tres")
	UiKit.tipografi = load("res://assets/tipografi.tres")
	Hareket.etkin = load("res://assets/hareket.tres")
	_parkur_yukle()
	_dunya_yukle()
	# yakalama kancası: TUMBLE_COURSE=<i> ile aç (movie-maker kare kanıtları için)
	var envc := (OS.get_environment("TUMBLE_COURSE") if OS.is_debug_build() else "")
	if envc != "":
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			SaveBus.set_value("course_unlocked", COURSES.size() - 1)
			select_course(int(envc)))
	add_to_group("world")
	_glow = ScreenGlow.attach(self)
	SaveBus.configure("bibo_tumble", {"course_current": 0, "course_unlocked": 0})
	_shell = GameShell.attach(self, {
		"title": "BIBO TUMBLE",
		# Canlı şov: yayın bandı düzeni (bkz. game_shell `_build_menu_yayin`).
		"menu_layout": "yayin",
		"subtitle": "TMB_SUB",
		# Marka kılavuzunda bu oyunun rengi `Fail Magenta #FF5FD2`;
		# kod bibo-market ile AYNI altını kullanıyordu. 2026-11-08:
		# kılavuza dönüldü, iki oyun artık karışmıyor.
		"accent": Color("#FF5FD2"),
		"font": "res://assets/fonts/bangers/Bangers-Regular.ttf",
		"on_play": func() -> void:
			select_course(clampi(int(SaveBus.get_value("course_current", 0)), 0, COURSES.size() - 1)),
		"on_restart": func() -> void:
			select_course(course_idx),
		"stats": func() -> String:
			var unlocked := int(SaveBus.get_value("course_unlocked", 0)) + 1
			var medals := 0
			for i in COURSES.size():
				if String(SaveBus.get_value("best_medal_%d" % i, "")) != "":
					medals += 1
			return tr("TMB_STATS") % [mini(unlocked, COURSES.size()), COURSES.size(), medals],
		"menu_music": "res://assets/audio/music/tumble_menu.ogg",
		"credits_extra": tr("SHELL_CR_MUSIC_OWN"),
	})
	_setup_input()
	_build_environment()
	_build_show() # TV studio dressing: audience, spotlights, ON AIR — static, built once
	player = PlayerTumble.new()
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.2
	col.shape = shape
	player.add_child(col)
	player.position = Vector3(1.0, 1.5, 0.0)
	add_child(player)
	player.failed.connect(_on_fail)
	player.bravado_spent.connect(_on_bravado)
	player.finished.connect(_on_finish)
	_cam = Camera3D.new()
	_cam.fov = 62.0
	_cam.current = true
	add_child(_cam)
	_setup_audio()
	_build_hud()
	# KADRAJ DERECELENDİRMESİ — ölçüm bu sahnede gölge bandını 0.004 gösterdi:
	# kadranda neredeyse hiç koyu piksel yoktu ve görüntü yıkanmış duruyordu.
	FRAME_GRADE.kur(self, "sicak")
	# İLK KURULUM İÇİN: kurs değiştikçe `select_course` yeniden uygular.
	STYLIZE.apply_tree(self, "gunduz")
	_load_course(clampi(int(SaveBus.get_value("course_current", 0)), 0, COURSES.size() - 1))
	if (OS.get_environment("TUMBLE_COURSE") if OS.is_debug_build() else "") == "":
		state = "menu"   # kabuk menüsü: sahne arkada yaşar, countdown OYNA'yı bekler
		if _hud:
			_hud.visible = false   # HUD menüde susar
		_shell.show_menu()
	print("[BiboTumble] ready — courses=%d current=%d plats=%d finish=%.0f" % [
		COURSES.size(), course_idx, plats.size(), finish_x])
	# ── EFEKT GÖLGELENDİRİCİLERİNİ MENÜDE DERLET ──────────────────────────
	# Flaş/halka/parçacık malzemeleri ilk kullanımda derleniyor ve her
	# derleme kareyi ~75-130 ms donduruyor. Burada yapılınca oyuncu
	# oynarken görmüyor. (Künye: `FxLibrary.isit`.)
	# EN SONDA: sahne tam kurulmadan çağrılırsa geçici nesneler sahne
	# geçişlerine karışıyor — bibo-market'te ölçüldü ve test düştü.
	VFX_FX.isit(self, Vector3(0.0, -2.0, -6.0))

## ---- course loading (in-place; no scene reload) ----

func _load_course(i: int) -> void:
	if _hud:
		_hud.visible = true
	course_idx = clampi(i, 0, COURSES.size() - 1)
	SaveBus.set_value("course_current", course_idx)
	var def: Dictionary = COURSES[course_idx]
	plats = def["plats"]
	crates_x = def["crates"]
	finish_x = float(def["finish"])
	checkpoint_x = float(def["check"])
	gold_t = float(def["gold"])
	silver_t = float(def["silver"])
	best_time = float(SaveBus.get_value("best_time_%d" % course_idx, 0.0))
	best_medal = String(SaveBus.get_value("best_medal_%d" % course_idx, ""))
	# rebuild the stage
	_movers.clear()
	_crumbles.clear()
	_conveyors.clear()
	_wheels.clear()
	_ozel_zeminler.clear()
	_run_bonks = 0
	_flips = 0
	_saves = 0
	_style = 0
	_clean_streak = 0
	if player:
		player.bravado = 1
	_run_air = 0.0
	_air_now = 0.0
	if course_root:
		course_root.queue_free()
	course_root = Node3D.new()
	course_root.name = "CourseRoot"
	add_child(course_root)
	_panel_world = course_idx / 10
	apply_world(course_idx / 10)
	_build_course()
	# reset the run
	time_run = 0.0
	fails = 0
	running = true
	checkpoint_reached = false
	state = "countdown"
	_countdown = 3.0
	player.finish_x = finish_x
	player.running = false
	player.respawn(Vector3(1.0, 1.5, 0.0))
	_cam.position = Vector3.ZERO # snap on next frame
	if _panel:
		_panel.visible = false
	# ghost: rekor yolu yükle, hayaleti (varsa) kur
	_ghost_samples = PackedFloat32Array()
	_ghost_t = 0.0
	var gb = SaveBus.get_value("ghost_%d" % course_idx, [])
	_ghost_best = PackedFloat32Array()
	if gb is Array:
		for v in gb:
			_ghost_best.append(float(v))
	if _ghost_rig:
		_ghost_rig.queue_free()
		_ghost_rig = null
	if _ghost_best.size() >= 4:
		_ghost_rig = Node3D.new()
		add_child(_ghost_rig)
		var grig: Node3D = BiboRig.attach(_ghost_rig, "character-a", 1.15)
		grig.rotation.y = -PI / 2.0
		grig.set("speed_scale", 1.0)
		for mi3 in grig.find_children("*", "MeshInstance3D", true, false):
			var m3 := mi3 as MeshInstance3D
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.55, 0.85, 1.0, 0.32)
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m3.set_surface_override_material(0, gm)
			m3.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var gl := Label3D.new()
		_hayalet_etiketi = gl
		gl.text = tr("REKOR")
		gl.font_size = 42
		gl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		gl.modulate = Color(0.62, 0.88, 1.0, 0.55)
		# KONTUR ŞART: dünya-uzayı etiketi arkasında NE OLACAĞI bilinmez (gökyüzü, beton,
		# çim). %55 saydam açık mavi yazı, açık zeminde tamamen kayboluyordu. Koyu kontur
		# okunurluğu zeminden bağımsız garanti eder — arayüz plakalarının 3B karşılığı.
		gl.outline_size = 8
		gl.outline_modulate = Color(0.05, 0.08, 0.14, 0.85)
		gl.no_depth_test = true
		gl.position = Vector3(0.0, 2.15, 0.0)
		_ghost_rig.add_child(gl)
		_ghost_rig.position = Vector3(0.0, 1.0, -0.9)   # hafif arka şeritte koşar
	var intro: Array = INTRO_LINES[clampi(course_idx / 10, 0, 3)]
	_announce("%s\n%s" % [tr(String(def["name"])), tr(String(intro[course_idx % intro.size()]))], 1.6)
	# KURS YENİDEN KURULDU: platformlar, çarklar ve dekor bu anda doğdu.
	# Stilize geçiş burada tekrarlanmazsa yeni kursun yüzeyleri düz Lambert
	# kalır ve sahnede İKİ FARKLI yüzey modeli bulunur — tutarsızlığın en
	# görünür hâli budur.
	STYLIZE.apply_tree(self, "gunduz")

## DÜNYA KİMLİĞİ: gök+sis+bantlar+ahşap birlikte döner. _build_course'tan ÖNCE
## çağrılmalı — platform dokuları dünya ahşabından üretilir.
## Dünya müziği: dosya yoksa ana temaya düşer; aynı parça çalıyorsa dokunmaz
## (aynı dünyada kurs değiştirmek müziği kesmesin).
func _sync_music() -> void:
	if _music == null:
		return
	var path := _want_music
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/music/tumble_theme.ogg"
	if path == _music_path or not ResourceLoader.exists(path):
		return
	_music_path = path
	_music.stream = load(path)
	_music.play()

## ── DÜNYA BAŞINA MÜZİK VE AMBİYANS ────────────────────────────────────────
##
## ⚠ `clampi(w, 0, 3)` OTUZ İKİ DÜNYAYI DÖRDE SIKIŞTIRIYORDU (bulundu
## 2026-11-22). Eski satır şuydu:
##
##     ["tumble_theme", "tumble_site", "tumble_sky", "tumble_night"][clampi(w, 0, 3)]
##
## `clampi` 3'ten büyük her indisi 3'e çekiyor; oyun 4 dünyayken doğruydu,
## 32 dünyaya çıkınca **28'i (yani %87,5'i) `tumble_night` + `amb_crickets`
## ile çalmaya başladı.** "ÇÖL — GÜNDÜZ" parkurunda gece müziği ve cırcır
## böcekleri duyuluyordu. Hiçbir kapı görmedi: ses seçimi çalışıyor, dosya
## var, hata yok — yanlış dosya (`umuty-sessiz-yol-kusurlari`).
##
## Artık seçim VERİDEN türüyor. `dunyalar.json` düzeni sabit: 8 biyom × 4
## vakit, yani biyom = w / 4, vakit alanı kaydın kendisinde (`vakit`).
##   · GECE her biyomda `tumble_night` — gece müziği gecede kalır.
##   · Gündüz/altın saat/alacakaranlıkta müzik BİYOMA göre seçilir.
##   · Ambiyans her zaman biyoma göre; gece ek olarak cırcıra döner.
## Dizi uzunluğu WORLDS'ten bağımsız sabit 8: yeni biyom eklenirse
## `tests/dunya_ses_check.gd` düşer ve kimse sessizce varsayılana düşmez.
const BIYOM_MUZIK := ["tumble_theme", "tumble_site", "tumble_sky", "tumble_theme",
					  "tumble_theme", "tumble_site", "tumble_sky", "tumble_site"]
const BIYOM_AMB := ["amb_city", "amb_crowd", "amb_wind", "amb_dawn",
					"amb_wind", "amb_wind", "amb_wind", "amb_rain"]


func _dunya_vakti(w: int) -> String:
	if w < 0 or w >= WORLDS.size():
		return ""
	return String((WORLDS[w] as Dictionary).get("vakit", ""))


func dunya_muzigi(w: int) -> String:
	if _dunya_vakti(w) == "gece":
		return "tumble_night"
	return BIYOM_MUZIK[(w / 4) % BIYOM_MUZIK.size()]


func dunya_ambiyansi(w: int) -> String:
	if _dunya_vakti(w) == "gece":
		return "amb_crickets"
	return BIYOM_AMB[(w / 4) % BIYOM_AMB.size()]


func apply_world(w: int) -> void:
	var mus: String = dunya_muzigi(w)
	# ⚠ BİÇİM DİZGİSİYLE KURULAN YOL: düz metin araması bunu GÖRMEZ.
	# 2026-11-08'de müzik .mp3'ten .ogg'a geçirilirken sekiz dosyadaki yolların
	# hepsi değişti ama bu satır kaçtı, çünkü dosyada "tumble_sky.mp3" diye bir
	# dize YOK — ad çalışma anında kuruluyor. Depodaki "ölü varlık taraması
	# tuzağı" kusurunun aynısı, bu kez ters yönden.
	_want_music = "res://assets/audio/music/%s.ogg" % mus
	_sync_music()
	_amb_set(dunya_ambiyansi(w))
	var wdef: Dictionary = WORLDS[w % WORLDS.size()]
	_world_plank_body = String(wdef["plank_body"])
	_world_plank_top = String(wdef["plank_top"])
	if _sky_mat:
		_sky_mat.sky_top_color = Color(String(wdef["sky_top"]))
		_sky_mat.sky_horizon_color = Color(String(wdef["sky_hor"]))
		_sky_mat.ground_horizon_color = Color(String(wdef["fog"]))
		_sky_mat.ground_bottom_color = Color(String(wdef["grass"])).darkened(0.2)
	# ── DÜNYA IŞIĞI BELİRTEÇTEN GEÇER ──────────────────────────────────────
	# Bu iki atama eskiden `_build_world`taki `ArtDirector.grade/key` çağrısını
	# SESSİZCE GERİ ALIYORDU. Kurulum sırası şuydu:
	#   _build_world  → grade(env, 0.46) + key(sun, 1.25)   ← ölçülmüş düzeltme
	#   apply_world   → ambient_light_energy = wdef["amb_e"] ← düzeltmeyi siler
	# ÇALIŞMA ANINDA ÖLÇÜLDÜ (QA_ISIK=1, 2026-10-30): güneş 0.90 · ambient 0.52.
	# Yani `key`in 1.25 tabanı ve `grade`in 0.32 ambient tavanı ekrana hiç
	# ulaşmıyordu. `dunyalar.json`daki 32 dünyanın 32'si de tavanın üstünde
	# (0.48–0.62) ve biri (d03, oran 0.89) ambient'i güneşten GÜÇLÜ yapıyor —
	# belirtecin "nötr güçlü dolgu formu öldürür" diye adlandırdığı tam durum.
	# Belirteç tabanlı/tavanlıdır (maxf / üst sınır), yani dünyanın kararını
	# ezmez; yalnız bandın dışına çıkmasını engeller.
	if _sun_ref:
		_sun_ref.light_color = Color(String(wdef["sun"]))
		_sun_ref.light_energy = float(wdef["sun_e"])
		ArtDirector.key(_sun_ref, ArtDirector.KEY_MIN)
	if _env_ref:
		_env_ref.fog_light_color = Color(String(wdef["fog"]))
		_env_ref.ambient_light_color = Color(String(wdef["amb"]))
		_env_ref.ambient_light_energy = float(wdef["amb_e"])
		ArtDirector.grade(_env_ref, _env_ref.tonemap_exposure)
	_world_grass = String(wdef["grass"])
	_tint_bands(wdef)


## Arka plan tepelerini dünyanın paletine boya.
##
## AYRI İŞLEV OLMASININ SEBEBİ ÖLÇÜMDÜR, ZARAFET DEĞİL: bu kod `apply_world`
## içindeyken ekranda hiçbir etkisi olmuyordu — tepeler `_build_show`'daki
## taban renginde (#7FA86A) kalıyordu. Macenta boyama deneyi tepelerin karenin
## %25.7'sini kapladığını, yani GÖRÜNÜR olduğunu kanıtladı; sorun renk değil
## ÇAĞRI SIRASIYDI. Artık hem kurulumun sonunda hem de dünya değişiminde
## çağrılıyor; hangi sıra gerçekleşirse gerçekleşsin sonuç aynı.
func _tint_bands(wdef: Dictionary) -> void:
	var tints: Array = wdef["bands"]
	# Katman artık tek kutu değil, tepe düğümlerinden oluşan bir grup —
	# renk çocuklara tek tek yazılır. Uzak katman daha soluk: hava perspektifi
	# tepelerin şeklinden değil TONUNDAN gelir.
	var gok := Color(String(wdef["sky_hor"]))
	for bi in _bands.size():
		var katman := _bands[bi] as Node3D
		if katman == null:
			continue
		var c := Color(String(tints[bi % tints.size()]))
		var uzaklik: float = float(bi) / maxf(float(_bands.size() - 1), 1.0)
		# ══════════════════════════════════════════════════════════════════
		# KATMANLAR ROLE GÖRE AYRILIR — ÜÇÜNÜ BİRDEN KARARTMAK İKİ ÖLÇÜTÜ
		# BİRDEN KIRDI (2026-09-29, ölçülerek)
		# ══════════════════════════════════════════════════════════════════
		#
		# Bu üç şerit TEK BİR ŞEY DEĞİL. En yakını (z=-18) oyun alanının
		# HEMEN ARKASINDA duruyor: oyuncunun silueti ona karşı okunuyor, yani
		# o bir ZEMİN yüzeyidir. Uzak ikisi (z=-30, -46) manzaradır: işleri
		# derinlik vermek ve karenin ışık ucunu doldurmaktır.
		#
		# DENENDİ VE GERİ ALINDI: üçünü birden değer bandına indirmek.
		# figureground geçti (3/3, ortanca 3.85:1) ama `tools/qa/polish.py`
		# iki göstergeyi birden kaybetti:
		#   · derinlik    0.516 → 0.014 (eşik 0.10)
		#   · ton_araligi 1.000 → 0.381 (eşik 0.55)
		# Bileşenler tek tek ölçüldü ve sebep göründü:
		#   · ton_araligi: kadranın IŞIK bölgesini (L>0.65) besleyen tek büyük
		#     yüzey uzak tepelerdi; karartınca kare ışıksız kaldı.
		#   · derinlik: ölçüt "uzak şerit yakından DAHA AZ DOYGUN" arar, ama
		#     HSV doygunluğu karanlıkta ŞİŞER (S=(max−min)/max; max küçülünce
		#     aynı fark daha büyük S verir). Ölçülen us 0.190 → 0.344 çıktı,
		#     yani tepeleri karartmak onları ölçüte göre DAHA doygun yaptı.
		#     Koyu bir arka planla bu terim yapısal olarak kazanılamaz.
		# Sisle telafi de denendi (0.0032 → 0.0105) ve o da reddedildi; bkz.
		# `_build_environment`.
		#
		# ÇÖZÜM: figür–zemin kontrastı için gereken karartma YALNIZ EN YAKIN
		# şeritte yapılır — zaten kontrastı belirleyen şerit odur. Uzak ikisi
		# eski pus değerlerinde kalır, böylece hem ışık bölgesi hem hava
		# perspektifi yerinde durur. Ölçüldü: üç figürün üçü de eşiği geçiyor
		# VE polish altı göstergenin altısını da veriyor.
		var yakin: bool = bi == 0
		# Gök karışımı: yakın şeritte az (kendi rengini korusun ve koyu kalsın),
		# uzakta çok (pusa girsin). Eski formül 0.25–0.70 idi ve yakın şerit de
		# gökle yıkanıyordu.
		var karisim := c.lerp(gok, (0.12 if yakin else 0.25 + uzaklik * 0.45))
		var son: Color
		if yakin:
			# ── EN YAKIN ŞERİT: OYUN BANDININ TEPESİ ───────────────────────
			#
			# ZEMİN bandı (0.06–0.18) BU SAHNEDE KULLANILAMIYOR: ölçülen ton
			# eşleyici dönüşümü ekran ≈ 1.167·yazılan − 0.247, yani 0.21'in
			# altındaki her değer ekranda SİYAHA yapışıyor. Katmanları
			# birbirinden ayıramayınca arka plan tek bir kütleye dönüyor
			# (bu, yukarıda geri alınan denemenin görünen yüzüydü).
			#
			# Bandın tepesi (t=0.95 → 0.41) ekranda ≈0.23 veriyor: oyuncunun
			# (0.70) ve tehlikeli çatının (0.63) belirgin biçimde altında,
			# ama siyah değil — şeridin kendi yeşili hâlâ okunuyor.
			son = VS.band(Color.from_hsv(karisim.h, 0.30, 1.0, 1.0),
				VS.Band.OYUN, 0.95)
		else:
			# ── UZAK ŞERİTLER: PUS ─────────────────────────────────────────
			# Değerler ölçülmüş dönüşümün tersinden hesaplanmıştı, dokunulmadı.
			son = Color.from_hsv(karisim.h, lerpf(0.17, 0.07, uzaklik),
				lerpf(0.57, 0.70, uzaklik), 1.0)
		for ch in katman.get_children():
			var mi2 := ch as MeshInstance3D
			if mi2 == null:
				continue
			var mm: Material = mi2.get_surface_override_material(0)
			# ── SESSİZ YOL KUSURU — BU İŞLEV İLK ÇAĞRIDAN SONRA HİÇBİR ŞEY
			#    YAPMIYORDU ────────────────────────────────────────────────
			#
			# Eskiden yalnız `as StandardMaterial3D` yazılıydı ve null gelince
			# sessizce atlanıyordu. Ama `STYLIZE.apply_tree` kurulumdan hemen
			# sonra bu mesh'lerin malzemesini `ShaderMaterial` ile DEĞİŞTİRİYOR.
			# Yani:
			#   · `_build_show` içindeki ilk çağrı çalışıyor (henüz standart
			#     malzeme) ve o an `course_idx` HÂLÂ 0 — yani tepeler her
			#     zaman DÜNYA 0'ın paletini alıyor;
			#   · `apply_world` içindeki her çağrı (32 dünyanın tamamı) null'a
			#     düşüp geri dönüyor.
			# Sonuç: 32 dünyanın 31'inde arka plan tepeleri YANLIŞ PALETTE
			# kalıyordu ve kimse görmüyordu, çünkü kod "çalışıyor" gibi
			# duruyordu. Hata vermeyen çağrı yolu, bu depodaki en pahalı kusur
			# sınıfı.
			#
			# `STYLIZE` albedoyu `albedo` tekdüzesine taşıyor; ikisini de
			# yazmak hangi sıra olursa olsun doğru sonucu verir.
			if mm is StandardMaterial3D:
				(mm as StandardMaterial3D).albedo_color = son
			elif mm is ShaderMaterial:
				(mm as ShaderMaterial).set_shader_parameter("albedo", son)

## DÖNER ÇARK: platform ortasında dönen kırmızı süpürücü kol (TV-şov klasiği).
## Çarpan DÜŞMEZ — komikçe sekip yavaşlar (ceza = zaman). Fail'de faz sıfırlanır.
func _build_wheel(body: PhysicsBody3D, x: float, y: float, w: float, period: float) -> void:
	var cx := x + w * 0.5
	var cy := y + 1.15
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.09
	pm.bottom_radius = 0.12
	pm.height = 1.5
	pole.mesh = pm
	pole.position = Vector3(w * 0.0, 0.75, -0.4)   # gövde merkezine göre; hafif arka
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color("#5A6270")
	pole.set_surface_override_material(0, pmat)
	body.add_child(pole)
	var pivot := Node3D.new()
	pivot.position = Vector3(0.0, cy - (y - 0.4), 0.0)   # gövde merkezi y-0.4'te -> yerel = cy-(y-0.4)
	body.add_child(pivot)
	var arm := MeshInstance3D.new()
	var am := BoxMesh.new()
	var L := 2.1
	am.size = Vector3(L * 2.0, 0.16, 0.16)
	arm.mesh = am
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color("#E0392E")
	amat.emission_enabled = true
	amat.emission = Color("#E0392E")
	amat.emission_energy_multiplier = 0.4
	arm.set_surface_override_material(0, amat)
	pivot.add_child(arm)
	for tip_x in [-L, L]:
		var tip := MeshInstance3D.new()
		var tm := SphereMesh.new()
		tm.radius = 0.16
		tm.height = 0.32
		tm.radial_segments = 8
		tm.rings = 4
		tip.mesh = tm
		tip.position = Vector3(tip_x, 0.0, 0.0)
		var tmat := StandardMaterial3D.new()
		tmat.albedo_color = Color("#F5F7FC")
		tip.set_surface_override_material(0, tmat)
		pivot.add_child(tip)
	_wheels.append({"pivot": pivot, "cx": cx, "cy": cy, "L": L, "period": period, "t": 0.0})

func _tick_wheels(delta: float) -> void:
	if _wheels.is_empty() or player == null:
		return
	var px: float = player.global_position.x
	var py: float = player.global_position.y + 0.6   # gövde merkezi
	for wd in _wheels:
		wd["t"] = float(wd["t"]) + delta
		var ang := float(wd["t"]) * TAU / float(wd["period"])
		(wd["pivot"] as Node3D).rotation.z = ang
		if state != "run":
			continue
		# iki kol ucu da tehlikeli (çift taraflı kol)
		for side in [1.0, -1.0]:
			var sd: float = side
			var ux: float = float(wd["cx"]) + cos(ang) * float(wd["L"]) * sd
			var uy: float = float(wd["cy"]) + sin(ang) * float(wd["L"]) * sd
			if absf(px - ux) < 0.65 and absf(py - uy) < 0.85 and player.hit_cooldown <= 0.0:
				_run_bonks += 1
				player.wheel_bonk()
				_glow.pulse(Color("#FF5C6B"), 0.18, 0.5)
				_play(1, 1.3)
				Vfx.burst(self, Vector3(px, py, 0.0), Color("#E0392E"), "spark")

## ÇÜRÜK ÇATILAR: bastıktan 0.35s sonra çöker (sallanarak uyarır), 2.2s'de geri gelir.
## Tetik deterministik: oyuncunun x'i platform aralığında + yerde (collider sorgusu değil).
func _tick_crumbles(delta: float) -> void:
	if _crumbles.is_empty() or player == null:
		return
	var px: float = player.global_position.x
	var py: float = player.global_position.y
	for cr in _crumbles:
		var body := cr["body"] as Node3D
		match String(cr["state"]):
			"idle":
				if player.is_on_floor() and px >= float(cr["x"]) and px <= float(cr["x"]) + float(cr["w"]) \
						and absf(py - (float(cr["y"]) + 1.0)) < 1.1:
					cr["state"] = "shake"
					cr["t"] = 0.35
			"shake":
				cr["t"] = float(cr["t"]) - delta
				body.rotation.z = sin(float(cr["t"]) * 55.0) * 0.02
				if float(cr["t"]) <= 0.0:
					cr["state"] = "gone"
					cr["t"] = 2.2
					body.visible = false
					body.rotation.z = 0.0
					(cr["col"] as CollisionShape3D).disabled = true
					Vfx.burst(self, body.global_position + Vector3.UP * 0.6, Color("#8E8474"), "dust")
					_play(4 + (randi() % 3), 0.8)
			"gone":
				cr["t"] = float(cr["t"]) - delta
				if float(cr["t"]) <= 0.0:
					cr["state"] = "idle"
					body.visible = true
					(cr["col"] as CollisionShape3D).disabled = false

## Medal by finish time — the show's scoreboard.
func medal_for(t: float) -> String:
	if t <= gold_t:
		return "ALTIN"
	if t <= silver_t:
		return "GÜMÜŞ"
	return "BRONZ"

func _setup_input() -> void:
	if not InputMap.has_action("bt_flip"):
		InputMap.add_action("bt_flip")
		var fev := InputEventKey.new()
		fev.physical_keycode = KEY_F
		InputMap.action_add_event("bt_flip", fev)
		var fev2 := InputEventKey.new()
		fev2.physical_keycode = KEY_DOWN
		InputMap.action_add_event("bt_flip", fev2)
	if not InputMap.has_action("bt_jump"):
		InputMap.add_action("bt_jump")
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_SPACE
		InputMap.action_add_event("bt_jump", ev)

func _build_environment() -> void:
	var sun := DirectionalLight3D.new()
	_sun_ref = sun
	sun.rotation_degrees = Vector3(-50.0, -25.0, 0.0)
	sun.light_energy = 0.85
	sun.light_color = Color("#FFF3E0")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 22.0 if DeviceProfile.is_mobile() else 40.0
	add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var proc := ProceduralSkyMaterial.new()
	proc.sky_top_color = Color("#3E97E3")
	proc.sky_horizon_color = Color("#BFE0F7")
	proc.ground_horizon_color = Color("#D9E6EF")
	proc.ground_bottom_color = Color("#AEBECB")
	sky.sky_material = proc
	_sky_mat = proc
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#CDD2DC")
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.28
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.16
	env.adjustment_contrast = 1.04
	# aerial perspective: distant bands melt into the horizon
	env.fog_enabled = true
	env.fog_light_color = Color("#D9E6EF")
	# ── SİS 0.0105 DENENDİ VE GERİ ALINDI (2026-09-29) ──────────────────────
	#
	# Fikir şuydu: hava perspektifini albedodan alıp SİSE devretmek. Sis
	# derinliğe göre çalıştığı için arka plan değer bandında koyu kalırken
	# ekranda pusa girebilirdi.
	#
	# ÖLÇÜM REDDETTİ. Sis yalnız uzak tepeleri değil ÇİMİ de açtı — çim
	# kadranın alt şeridinde ama 220 birim uzanıyor, yani yarısı zaten uzak.
	# `derinlik` ölçütü uzak/yakın şeritleri EKRAN KONUMUNDAN kestiği için iki
	# şerit birlikte açıldı ve fark kapanmadı: 0.014 → 0.024 (eşik 0.10).
	# Buna karşılık figür–zemin kontrastı düştü: ortanca 3.85:1 → 2.94:1 ve iki
	# figür eşiğin altına geri indi. Bedeli ödedik, malı alamadık.
	env.fog_density = 0.0032
	env.fog_sky_affect = 0.0
	# ÖLÇÜLDÜ: karenin %92.8'i beyaza yapışmıştı — oyun neredeyse tamamen okunmuyordu.
	# Sebep pozlamanın hiç ayarlanmamış olması (varsayılan 1.0) ve nötr ortam ışığının
	# 0.50'de kalmasıydı. Belirteç ikisini de düzeltir.
	ArtDirector.grade(env, 0.46)
	ArtDirector.key(sun, 1.25)
	if DeviceProfile.is_mobile():
		ArtDirector.key_mobile(sun)
		sun.directional_shadow_max_distance = 26.0
	else:
		sun.directional_shadow_max_distance = 40.0
	ArtDirector.fill_light(self)
	we.environment = env
	_env_ref = env
	add_child(we)

## ---- the TV show layer (static, built once) ----

func _build_show() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	# ---- depth: parallax hill bands that melt into the fog ----
	# ── ARKA PLAN: DÜZ ŞERİT DEĞİL TEPE SİLUETİ ───────────────────────────
	#
	# Eskiden üç DÜZ KUTU vardı ve ekranda yatay renk şeritleri gibi
	# okunuyordu — manzara değil test deseni gibi. Kadranın %40'ı buydu.
	#
	# Artık her katman, üst üste binen yuvarlak tepelerden oluşuyor. Tepe
	# yükseklikleri tohumlu rastgele, yani ufuk çizgisi DALGALI. Katmanlar
	# farklı derinlikte ve uzaktakiler daha soluk (hava perspektifi).
	#
	# Tepeler silindir olarak çiziliyor: yarısı zeminin altında kalınca üstte
	# yumuşak bir kubbe kalıyor. Küre kullanmak daha pahalı ve gereksiz.
	var band_defs := [
		# derinlik, taban_y, yükseklik, tepe_yarıçapı, adım, tohum
		[-18.0, -1.0, 7.0, 9.0, 13.0, 11],
		[-30.0, 0.5, 11.0, 14.0, 19.0, 27],
		[-46.0, 2.0, 16.0, 21.0, 28.0, 43],
	]
	_bands.clear()
	for bi in band_defs.size():
		var bd: Array = band_defs[bi]
		var katman := Node3D.new()
		katman.position = Vector3(0.0, float(bd[1]), float(bd[0]))
		add_child(katman)
		# Katman kökü `_bands`e girer; renk güncellemesi çocuklara yayılır.
		_bands.append(katman)
		# `rng` adı bu işlevde zaten kullanılıyor — `brng` (band rng).
		var brng := RandomNumberGenerator.new()
		brng.seed = int(bd[5])
		var x := -60.0
		while x < 240.0:
			var tepe := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			var r: float = float(bd[3]) * brng.randf_range(0.7, 1.25)
			cm.top_radius = r
			cm.bottom_radius = r
			cm.height = float(bd[2]) * brng.randf_range(0.75, 1.15)
			cm.radial_segments = 12
			tepe.mesh = cm
			# Silindiri yatay yatırıp yalnız üst yarısını göstermek yerine
			# dik bırakıp yarısını zemine gömüyoruz: daha ucuz ve aynı silüet.
			tepe.position = Vector3(x, cm.height * 0.18, brng.randf_range(-2.0, 2.0))
			var bmt := StandardMaterial3D.new()
			bmt.albedo_color = Color("#7FA86A")
			bmt.roughness = 1.0
			# ARKA PLAN GÖLGELEMESİZ ÇİZİLİR.
			#
			# Sebep ölçümden geldi: sahnedeki spot ışıkları tepelere vurunca
			# değer 0.91'e fırlıyordu — yani `apply_world` ne yazarsa yazsın
			# ekrandaki değer ışığa bağlıydı ve denetlenemiyordu. Gölgelemesiz
			# yüzey, yazılan değeri EKRANDAKİ değer yapar. Ayrıca ucuzdur ve
			# arka plan zaten ışık bilgisi taşımamalı — o iş sahnenin.
			bmt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			tepe.set_surface_override_material(0, bmt)
			tepe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			katman.add_child(tepe)
			x += float(bd[4]) * brng.randf_range(0.62, 1.0)
	# TEPELER KURULUR KURULMAZ BOYANIR — `apply_world`'ün daha sonra çalışacağına
	# güvenilmez. Güvenildiğinde tepeler taban renginde kalıyordu (bkz. _tint_bands).
	_tint_bands(WORLDS[(course_idx / 10) % WORLDS.size()])
	# ---- sky life: drifting soft clouds ----
	for i in 7:
		var cl := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0
		sm.height = 2.0
		sm.radial_segments = 12
		sm.rings = 6
		cl.mesh = sm
		cl.scale = Vector3(rng.randf_range(2.4, 4.2), rng.randf_range(0.5, 0.8), 1.6)
		cl.position = Vector3(rng.randf_range(-10.0, 95.0), rng.randf_range(8.0, 14.0), rng.randf_range(-14.0, -34.0))
		var cmt := StandardMaterial3D.new()
		cmt.albedo_color = Color(1.0, 1.0, 1.0, 0.92)
		cmt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cmt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cl.set_surface_override_material(0, cmt)
		add_child(cl)
		_clouds.append({"node": cl, "spd": rng.randf_range(0.15, 0.45)})
	# audience bleachers: two stands, double-density crowd
	for stand_x in [18.0, 52.0]:
		var stand := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(14.0, 1.2, 2.0)
		stand.mesh = bm
		stand.position = Vector3(stand_x, -0.6, -5.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#8A5A3B")
		# ── ZEMİN BANDI — TRİBÜN SETİ ─────────────────────────────────────
		#
		# Tribün z=-5'te, yani kursun TAM ARKASINDA ve 14 birim geniş. Güneş
		# vurunca sıcak kahve parlak turuncuya çıkıyordu; ölçümde çürük
		# çatının arkasındaki zemin buydu ve platformla neredeyse aynı değere
		# (0.06 / 0.09) oturuyordu — iki yüzey birbirinin içinde kayboluyordu.
		_band_mat(mat, VS.Band.ZEMIN, 0.55)
		stand.set_surface_override_material(0, mat)
		stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(stand)
		# ── SEYİRCİ: BLOK FİGÜR DEĞİL İNSAN ──────────────────────────────────
		#
		# Seyirci `CharacterRig` (Kenney blok figürleri) ile çiziliyordu. Oyuncu
		# `HumanRig`e geçtiğinden beri aynı karede İKİ AYRI ÜSLUP vardı: eklemli
		# insan ile kutu adam. Kamera yaklaşıp karakter büyüyünce çatışma
		# görmezden gelinemez hâle geldi — tribün, sahnedeki en gürültülü şey.
		#
		# MALİYET ÖLÇÜLDÜ, TAHMİN EDİLMEDİ: tribünde 2 × 6 = 12 figür var.
		# bibo-bash'teki 329 NPC'den iki kat küçük bir sayı; iskeletli mesh
		# maliyeti burada sorun değil.
		for i in 6:
			var fan := Node3D.new()
			fan.position = Vector3(stand_x - 6.0 + float(i) * 2.3, 0.0, -5.0 + (0.4 if i % 2 == 0 else -0.4))
			fan.rotation.y = PI # face the course — they came for the wipeouts
			add_child(fan)
			# Her tribün yerinde farklı kişi: 11 karakter × modüler parçalar.
			var kim := "character-%s" % char(97 + (rng.randi() % 11))
			var fr := HUMAN_RIG.attach(fan, kim, 1.0)
			# TRİBÜN CANLI DURUR: yarısı el sallar, yarısı bekler. Hepsi aynı
			# durumda olsaydı 12 figür tek bir kopyalanmış nesne gibi okunurdu.
			fr.force_state("idle_bounce" if i % 2 == 0 else "idle_look")
			# ── TRİBÜN 20 Hz'DE OYNAR ────────────────────────────────────
			# Yukarıdaki "iskeletli mesh maliyeti burada sorun değil" cümlesi
			# ÖLÇÜMLE YANLIŞLANDI: bu 12 figür oynanış karesinin 24,5 ms'sinin
			# ~16'sını taşıyordu. Maliyet mesh'te ya da çizimde değil
			# ANİMASYON→İSKELET yolunda (ayrıntı: `AnimLod` künyesi).
			# 20 Hz'e düşürmek kareyi 24,5 → 13,2 ms yapıyor; tribün
			# hareketi arka planda ve bu hızda gözle kesik görünmüyor.
			AnimLod.kalabalik_yap(fan)
	# ---- festival bunting between the spotlight rigs ----
	var flag_cols := [Color("#FF6B57"), Color("#57E3FF"), Color("#FFC857"), Color("#B8FF65")]
	var posts := [8.0, 30.0, 56.0]
	for pi in posts.size() - 1:
		var ax := float(posts[pi])
		var bx := float(posts[pi + 1])
		var n := int((bx - ax) / 2.2)
		for k in n:
			var t := float(k + 1) / float(n + 1)
			var fx := lerpf(ax, bx, t)
			var fy := 5.2 - sin(t * PI) * 0.9 # sagging line
			var flag := MeshInstance3D.new()
			var fm := PrismMesh.new()
			fm.size = Vector3(0.42, 0.5, 0.06)
			flag.mesh = fm
			flag.rotation_degrees = Vector3(180.0, 0.0, 0.0) # point down
			flag.position = Vector3(fx, fy, -2.0)
			var fmt := StandardMaterial3D.new()
			fmt.albedo_color = flag_cols[k % flag_cols.size()]
			fmt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			flag.set_surface_override_material(0, fmt)
			add_child(flag)
	# ---- show balloons bobbing over the stands ----
	for bx2 in [12.0, 24.0, 46.0, 58.0]:
		var bal := MeshInstance3D.new()
		var blm := SphereMesh.new()
		blm.radius = 0.55
		blm.height = 1.25
		blm.radial_segments = 10
		blm.rings = 5
		bal.mesh = blm
		bal.position = Vector3(float(bx2), rng.randf_range(6.0, 7.4), -4.0)
		var blmt := StandardMaterial3D.new()
		blmt.albedo_color = flag_cols[int(bx2) % flag_cols.size()]
		bal.set_surface_override_material(0, blmt)
		bal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(bal)
		var str := MeshInstance3D.new()
		var stm := CylinderMesh.new()
		stm.top_radius = 0.015
		stm.bottom_radius = 0.015
		stm.height = 1.6
		str.mesh = stm
		str.position = bal.position + Vector3(0.0, -1.35, 0.0)
		var smt := StandardMaterial3D.new()
		smt.albedo_color = Color("#2E3440")
		str.set_surface_override_material(0, smt)
		str.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(str)
	# studio spotlights: tilted emissive beams over the course
	for sx in [8.0, 30.0, 56.0]:
		var beam := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.25
		cm.bottom_radius = 1.6
		cm.height = 9.0
		beam.mesh = cm
		beam.position = Vector3(sx, 5.5, -2.0)
		beam.rotation_degrees = Vector3(18.0, 0.0, rng.randf_range(-14.0, 14.0))
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color(1.0, 0.85, 0.5, 0.14)
		bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		beam.set_surface_override_material(0, bmat)
		add_child(beam)
	# ON AIR sign floating over the start
	var sign := MeshInstance3D.new()
	var sm2 := BoxMesh.new()
	sm2.size = Vector3(3.4, 1.1, 0.3)
	sign.mesh = sm2
	sign.position = Vector3(2.0, 5.2, -3.0)
	var smat2 := StandardMaterial3D.new()
	smat2.albedo_color = Color("#FF3B30")
	smat2.emission_enabled = true
	smat2.emission = Color("#FF3B30")
	smat2.emission_energy_multiplier = 1.2
	sign.set_surface_override_material(0, smat2)
	add_child(sign)
	var label := MeshInstance3D.new()
	var tm := TextMesh.new()
	tm.text = "ON AIR"
	if ResourceLoader.exists("res://assets/fonts/bangers/Bangers-Regular.ttf"):
		tm.font = load("res://assets/fonts/bangers/Bangers-Regular.ttf")
	tm.font_size = 48
	tm.pixel_size = 0.012
	label.mesh = tm
	label.position = Vector3(2.0, 5.2, -2.8)
	add_child(label)

## ---- course construction (everything under CourseRoot) ----

func _build_course() -> void:
	for p in plats:
		_platform(p)
	for cx_v in crates_x:
		var cx := float(cx_v)
		var crate := _fit_model("res://assets/models/props/cardboardBoxClosed.glb", Vector3(1.1, 1.0, 1.1))
		crate.position = Vector3(cx, _ground_y_at(cx) + 0.02, 0.0)
		# KASA BİR ENGELDİR, SÜS DEĞİL: yola konur, çarpılır, atlanır. Grup
		# etiketi okunurluk sondasının kahraman listesini kurabilmesi için;
		# kasalar bir dizide tutulmuyor ve ilk parkurun HAREKETLİ engeli yok,
		# yani onlarsız o parkurda ölçülecek tek figür oyuncunun kendisi kalıyordu.
		crate.add_to_group("engel")
		# ── KAHRAMAN BANDI — KASA BİR ENGELDİR ────────────────────────────
		#
		# Oyuncunun çarptığı / atladığı şey: etkileşilen her nesne KAHRAMAN
		# bandına girer, bandın üst ucuna (t=0.95). Karton kasa modeli dokulu
		# geliyor; `VS.apply` bu durumda hedefi doku ortalamasına böler, yani
		# renk atamakla değil ÇARPAN düzelterek doğru değere oturur.
		# Tüm yüzeyler boyanır (bkz. `_band_uygula` notu).
		_band_uygula(crate, VS.Band.KAHRAMAN, 0.95)
		course_root.add_child(crate)
		var body := StaticBody3D.new()
		var c := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = Vector3(1.0, 1.0, 1.0)
		c.shape = s
		c.position = Vector3(0.0, 0.5, 0.0)
		body.add_child(c)
		crate.add_child(body)
	# checkpoint flag
	var cpole := MeshInstance3D.new()
	var cpm := CylinderMesh.new()
	cpm.top_radius = 0.08
	cpm.bottom_radius = 0.08
	cpm.height = 2.6
	cpole.mesh = cpm
	cpole.position = Vector3(checkpoint_x, _ground_y_at(checkpoint_x) + 1.3, -1.2)
	var cpmat := StandardMaterial3D.new()
	cpmat.albedo_color = Color("#2E3440")
	cpole.set_surface_override_material(0, cpmat)
	course_root.add_child(cpole)
	var cflag := MeshInstance3D.new()
	var cfm := BoxMesh.new()
	cfm.size = Vector3(0.9, 0.5, 0.06)
	cflag.mesh = cfm
	cflag.position = Vector3(checkpoint_x + 0.45, _ground_y_at(checkpoint_x) + 2.3, -1.2)
	var cfmat := StandardMaterial3D.new()
	cfmat.albedo_color = Color("#57E3FF")
	cfmat.emission_enabled = true
	cfmat.emission = Color("#57E3FF")
	cfmat.emission_energy_multiplier = 0.5
	cflag.set_surface_override_material(0, cfmat)
	course_root.add_child(cflag)
	# finish arch
	for sx in [-1.2, 1.2]:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.15
		pm.bottom_radius = 0.15
		pm.height = 3.4
		post.mesh = pm
		post.position = Vector3(finish_x, _ground_y_at(finish_x) + 1.7, sx)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#FF6B57")
		mat.emission_enabled = true
		mat.emission = Color("#FF6B57")
		mat.emission_energy_multiplier = 0.5
		post.set_surface_override_material(0, mat)
		course_root.add_child(post)
	# backdrop: houses + trees behind the course (span scales with course length)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + course_idx
	for i in int(finish_x / 10.0) + 1:
		var b: Node3D = load("res://assets/models/buildings/building-type-a.glb").instantiate()
		var s2 := rng.randf_range(2.6, 3.6)
		b.scale = Vector3(s2, s2, s2)
		b.position = Vector3(float(i) * 10.0, -3.0, -8.0)
		for mi3 in b.find_children("*", "MeshInstance3D", true, false):
			(mi3 as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# ── ZEMİN BANDI — ARKA PLAN EVLERİ ────────────────────────────────
		#
		# ÖLÇÜLDÜ: bu ev modeli duvarları BEMBEYAZ, çatısı parlak turkuaz
		# geliyor ve kursun hemen arkasında (z=-8) duruyor. Ölçüm karesinde
		# çürük çatının arkasındaki en büyük leke buydu; platform ondan koyu
		# kaldığı için kenar okunmuyordu. Çevre yüzeyi GERİ ÇEKİLMELİ, bu
		# yüzden ZEMİN bandı (0.06–0.18), bandın üst ucunda (t=0.8) — daha
		# aşağısı evleri siluete indirip şehir hissini öldürürdü.
		_band_uygula(b, VS.Band.ZEMIN, 0.8)
		course_root.add_child(b)
		if i % 2 == 0:
			var t: Node3D = load("res://assets/models/nature/tree_%s.glb" % ("default" if i % 4 == 0 else "fat")).instantiate()
			var ts := rng.randf_range(1.8, 2.6)
			t.scale = Vector3(ts, ts, ts)
			t.position = Vector3(float(i) * 10.0 + 5.0, -3.0, -5.5)
			for mi4 in t.find_children("*", "MeshInstance3D", true, false):
				(mi4 as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# Ağaçlar da çevre: evlerle aynı band, biraz daha koyu (t=0.7) ki
			# ev silueti önlerinde ayrışsın. Aynı bandın içinde çeşitlilik
			# olmazsa arka plan tek bir poster lekesine dönüşür.
			_band_uygula(t, VS.Band.ZEMIN, 0.7)
			course_root.add_child(t)
	var grass := MeshInstance3D.new()
	var gm := PlaneMesh.new()
	gm.size = Vector2(220.0, 40.0)
	grass.mesh = gm
	grass.position = Vector3(finish_x * 0.5, -8.5, 0.0)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(_world_grass)
	# ── ZEMİN BANDI — AŞAĞIDAKİ ÇİM ───────────────────────────────────────
	#
	# Çim karenin alt dörtte birini kaplıyor ve düşülünce görülen yer burası;
	# oynanan yüzey DEĞİL, çevre. Parlak yeşil (#316B30 ekranda daha da açık
	# çıkıyordu) kadranın en doygun lekesiydi ve gözü aşağı çekiyordu.
	# Dünya kimliği (ton) korunur — `VS.apply` yalnız değeri ve doygunluğu
	# taşır, rengi seçmez.
	# t=1.0 (bandın tepesi): 0.8 denendi ve kadranın alt dörtte biri SİYAH
	# BOŞLUĞA döndü — "aşağısı çok yüksek" hissi değil, "orada hiçbir şey yok"
	# hissi verdi. Bandın tepesi hâlâ oyun alanının epey altında (0.18 < 0.22)
	# ama çimin yeşili seçilebiliyor.
	_band_mat(gmat, VS.Band.ZEMIN, 1.0)
	grass.set_surface_override_material(0, gmat)
	grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	course_root.add_child(grass)

## One platform row: static (StaticBody3D) or moving (AnimatableBody3D, carried).
## ÇATI EŞYASI — baca, havalandırma, korkuluk.
##
## NEDEN: platformların YÜZEY işi zaten yapılmıştı (ahşap doku, damar kabartması,
## açık üst levha, kenar şeridi). Eksik olan yüzey değil ÇATI OLDUĞUNU söyleyen
## unsurlardı: bir çatı düz bir kalastan ibaret değildir — bacası, havalandırması,
## korkuluğu vardır. Bunlar olmayınca oyuncu "kalas" görüyor, "çatı" değil.
##
## KONUM KURALI: HER ŞEY OYUN HATTININ ARKASINDA (z ≈ −0.95).
## Platform derinliği 2.4 ve oyuncu z=0'da koşuyor. Eşyayı öne koymak silüeti
## keser ve engel sanılır — okunabilirlik oynanışın önündedir. Arkaya koymak
## hem güvenli hem de doğru: çatı eşyası zaten kenarda durur.
##
## TÜRE GÖRE ATLANIR: trambolin, buz, konveyör ve ufalanan platformlar OKUNMASI
## GEREKEN özel yüzeylerdir; üstlerine eşya koymak "bu platform farklı" sinyalini
## boğar. Yalnız düz ve hareketli platformlar giydirilir.
func _cati_esyasi(body: Node3D, w: float, kind: String, moving: bool) -> void:
	if kind != "" or w < 3.0:
		return                      # özel yüzeyler ve dar platformlar çıplak kalır
	# TOHUM GENİŞLİKTEN: aynı platform her açılışta aynı görünür. Rastgele tohum
	# kullanmak görsel regresyon karşılaştırmasını imkânsız kılardı.
	var rng := RandomNumberGenerator.new()
	rng.seed = int(w * 1000.0) + (7 if moving else 3)
	var adet := 1 if w < 5.0 else 2
	for i in adet:
		var t := (float(i) + 0.5) / float(adet)
		var px := lerpf(-w * 0.5 + 0.9, w * 0.5 - 0.9, t) + rng.randf_range(-0.3, 0.3)
		if rng.randf() < 0.55:
			# BACA: gövde + ağız bandı
			var h := rng.randf_range(0.85, 1.35)
			var baca := MeshInstance3D.new()
			var bmm := BoxMesh.new()
			bmm.size = Vector3(0.52, h, 0.52)
			baca.mesh = bmm
			baca.position = Vector3(px, 0.4 + h * 0.5, -0.95)
			var bmat := StandardMaterial3D.new()
			bmat.albedo_color = Color("#6E5142")
			bmat.roughness = 0.95
			baca.set_surface_override_material(0, bmat)
			body.add_child(baca)
			var agiz := MeshInstance3D.new()
			var amm := BoxMesh.new()
			amm.size = Vector3(0.62, 0.13, 0.62)
			agiz.mesh = amm
			agiz.position = Vector3(px, 0.4 + h + 0.06, -0.95)
			var amat := StandardMaterial3D.new()
			amat.albedo_color = Color("#54402F")
			agiz.set_surface_override_material(0, amat)
			body.add_child(agiz)
		else:
			# HAVALANDIRMA: alçak kutu + üstünde silindir fan gövdesi
			var kutu := MeshInstance3D.new()
			var kmm := BoxMesh.new()
			kmm.size = Vector3(0.78, 0.34, 0.6)
			kutu.mesh = kmm
			kutu.position = Vector3(px, 0.57, -0.95)
			var kmat := StandardMaterial3D.new()
			kmat.albedo_color = Color("#7C8592")
			kmat.metallic = 0.25
			kmat.roughness = 0.6
			kutu.set_surface_override_material(0, kmat)
			body.add_child(kutu)
			var fan := MeshInstance3D.new()
			var fm := CylinderMesh.new()
			fm.top_radius = 0.22
			fm.bottom_radius = 0.26
			fm.height = 0.2
			fm.radial_segments = 10
			fan.mesh = fm
			fan.position = Vector3(px, 0.84, -0.95)
			fan.set_surface_override_material(0, kmat)
			body.add_child(fan)
	# KORKULUK: arka kenar boyunca ince dikmeler + üst boru. Çatı kenarını
	# tanımlar ve platformun DERİNLİĞİNİ okunur kılar (tek kalas düz görünüyordu).
	var kmat2 := StandardMaterial3D.new()
	kmat2.albedo_color = Color("#3D4552")
	kmat2.metallic = 0.3
	kmat2.roughness = 0.55
	var n := maxi(2, int(w / 1.6))
	for i in n + 1:
		var dx := lerpf(-w * 0.5 + 0.25, w * 0.5 - 0.25, float(i) / float(n))
		var dik := MeshInstance3D.new()
		var dm := BoxMesh.new()
		dm.size = Vector3(0.07, 0.52, 0.07)
		dik.mesh = dm
		dik.position = Vector3(dx, 0.66, -1.16)
		dik.set_surface_override_material(0, kmat2)
		body.add_child(dik)
	var boru := MeshInstance3D.new()
	var brm := BoxMesh.new()
	brm.size = Vector3(w - 0.4, 0.07, 0.07)
	boru.mesh = brm
	boru.position = Vector3(0.0, 0.9, -1.16)
	boru.set_surface_override_material(0, kmat2)
	body.add_child(boru)


func _platform(row: Array) -> void:
	var x := float(row[0])
	var y := float(row[1])
	var w := float(row[2])
	var moving: bool = row.size() >= 6
	var kind := ""
	if row.size() >= 4 and typeof(row[3]) == TYPE_STRING and row.size() <= 5:
		kind = String(row[3])   # "b" trambolin | "c" ufalanan | "i" buz | "cv" konveyör
	var body: PhysicsBody3D
	if moving:
		var ab := AnimatableBody3D.new()
		ab.sync_to_physics = true
		body = ab
	else:
		body = StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(w, 0.8, 2.4)
	col.shape = shape
	body.add_child(col)
	if kind == "b":
		body.set_meta("bounce", true)
	elif kind == "c":
		body.set_meta("crumble", true)
		_crumbles.append({"body": body, "col": col, "x": x, "y": y, "w": w,
			"state": "idle", "t": 0.0})
	elif kind == "i":
		body.set_meta("ice", true)
	elif kind == "cv":
		body.set_meta("conv", float(row[4]) if row.size() >= 5 else 1.0)
	elif kind == "w":
		_build_wheel(body, x, y, w, float(row[4]) if row.size() >= 5 else 2.6)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, 0.8, 2.4)
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	# DEĞER YAPISI: gövde doku rengi zaten OYUN bandına indirildi (WORLDS).
	# Buradaki 0.84 tinti onu tekrar açıyordu; albedo çarpanı 1.0 kalmalı ki
	# palet kararı tek yerde dursun.
	mat.albedo_color = Color.WHITE
	mat.albedo_texture = ProcTex.wood(_world_plank_body)
	# AHŞAP DAMARI: yönlü uzun izler. Kalas gövdesi arka plan yüzeyi olduğu için
	# kabartma kısık — bkz. bibo-bash dersi: doku her yere eşit gelince dikkat
	# gradyanı düzleşiyor.
	SURFACE.apply(mat, "cizik", 3.0, 0.0)
	# ══════════════════════════════════════════════════════════════════════
	# KALAS GÖVDESİ — DEĞER BANDI, PLATFORMUN ROLÜNE GÖRE
	# ══════════════════════════════════════════════════════════════════════
	#
	# ÇARPAN NEDEN ÖNEMLİ: `albedo_color` WHITE ve renk ProcTex ahşap
	# DOKUSUNDAN geliyor. `VS.apply` bu durumu görür ve hedefi doku
	# ORTALAMASINA böler; doğrudan renk atamak nihai değeri dokunun ortalaması
	# kadar ıskalardı (bkz. value_scale.gd "DOKU FARKINDALIĞI").
	#
	# ── TEHLİKELİ ZEMİN AYRI BANDDA — ÖLÇÜM ZORUNLU KILDI, OYNANIŞ HAKLI
	#    ÇIKARDI ──────────────────────────────────────────────────────────
	#
	# `qa_figure_nodes()` ufalanan / hareketli / özel platformları FİGÜR diye
	# döndürüyor: oyuncunun okuması gereken şeyler. Ama figür OYUN bandında
	# kalırsa eşiğe ARİTMETİK OLARAK ulaşılamaz — OYUN (0.22–0.42) ile ZEMİN
	# (0.06–0.18) arasındaki en iyi WCAG oranı 1.38:1'dir, eşik 3:1. Ölçüldü:
	# çürük çatı 1.43:1'de tıkandı ve zemini daha da karartmak imkânsızdı
	# (gereken zemin değeri NEGATİF çıkıyordu).
	#
	# Karede bakınca sebep zaten görünüyordu: ALTI çürük çatının hiçbiri sağlam
	# çatıdan ayırt edilemiyordu. Kimliği taşıyan tek şey 10 cm'lik kenar
	# şeridiydi; oyuncu hangi çatının kırılacağını ancak üstüne basınca
	# öğreniyordu. Bu bir görsel tercih değil, oynanış kusuru.
	#
	# Çözüm bandın kendi tanımında yazıyor: "KAHRAMAN — etkileşilen her şey".
	# Sağlam çatı sakin yüzeydir (OYUN), tehlikeli çatı okunması gereken
	# şeydir (KAHRAMAN). Böylece fark tek bir şeritten değil YÜZEYİN
	# TAMAMINDAN okunur ve mevcut sanat yönüyle de çelişmez — çürük çatının
	# tarifi zaten "soluk" idi, yani AÇIK ve doygunluğu düşük.
	var tehlike: bool = kind != "" or moving
	if tehlike:
		_ozel_zeminler.append(body)
	# Sağlam çatının gövdesi OYUN'un alt ucunda (t=0.10 → 0.24): üst levha
	# ondan açık olmalı, yoksa çatının kalınlığı okunmaz. Tehlikeli çatının
	# gövdesi KAHRAMAN'ın ortasında (t=0.55 → 0.72) — oyuncunun en açık
	# parçasının (0.85) altında kalır ki göz önce oyuncuya gitsin.
	_band_mat(mat, VS.Band.KAHRAMAN if tehlike else VS.Band.OYUN,
		0.55 if tehlike else 0.10)
	mat.normal_scale = 0.18
	mat.uv1_scale = Vector3(w / 2.4, 1.0, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mi.set_surface_override_material(0, mat)
	body.add_child(mi)
	# light top slab: sun-lit walking surface
	var top := MeshInstance3D.new()
	var tm2 := BoxMesh.new()
	tm2.size = Vector3(w, 0.14, 2.42)
	top.mesh = tm2
	top.position = Vector3(0.0, 0.34, 0.0)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color.WHITE
	tmat.albedo_texture = ProcTex.wood(_world_plank_top)
	# ÜST YÜZEY OYUNCUNUN BASTIĞI YER: burada kabartma biraz daha güçlü,
	# çünkü göz sürekli oraya bakıyor ve zemin hissi oradan geliyor.
	SURFACE.apply(tmat, "cizik", 2.2, 0.0)
	# ── YÜRÜME YÜZEYİ — GÖVDESİNDEN AÇIK, AMA OYUNCUDAN KOYU ──────────────
	#
	# Her iki bandda da üst uca yakın (t=0.85): üst levha gövdeden AÇIK olmalı,
	# yoksa çatının kalınlığı ve kenarı okunmaz — bu oyunda kenarı görememek
	# düşmek demektir. Sağlam çatıda 0.39 (OYUN'un tepesi, kahramanın epey
	# altında); tehlikeli çatıda 0.81 — oyuncunun en açık parçasıyla (0.85)
	# neredeyse eşit, çünkü tehlikeli çatı da okunması GEREKEN bir şeydir ve
	# arkasındaki tribün neredeyse siyahtır.
	#
	# Eskiden bu yüzey ekranda 0.746 parlaklıktaydı ve oyuncunun kendisi
	# 0.360'tı — yani kahraman zemininden KOYUYDU; `value_scale.gd::audit`
	# bunu en ağır hata olarak yazar: "göz zemine gider, kahraman kaybolur".
	_band_mat(tmat, VS.Band.KAHRAMAN if tehlike else VS.Band.OYUN, 0.85)
	tmat.normal_scale = 0.30
	tmat.uv1_scale = Vector3(w / 2.4, 1.0, 1.0)
	tmat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	top.set_surface_override_material(0, tmat)
	body.add_child(top)
	# edge strip so ledges read instantly — amber static, glowing cyan for movers
	var edge := MeshInstance3D.new()
	var em := BoxMesh.new()
	em.size = Vector3(w, 0.1, 2.5)
	edge.mesh = em
	edge.position = Vector3(0.0, 0.45, 0.0)
	var emat := StandardMaterial3D.new()
	if kind == "b":
		# trambolin: turuncu yaylı şerit — "buraya bas, uçarsın"
		emat.albedo_color = Color("#FF7A2E")
		emat.emission_enabled = true
		emat.emission = Color("#FF7A2E")
		emat.emission_energy_multiplier = 0.55
	elif kind == "c":
		# çürük çatı: soluk + çatlak grisi — "güvenme"
		emat.albedo_color = Color("#8E8474")
	elif kind == "i":
		# buz: camsı açık camgöbeği, hafif parlak — "kayarsın"
		emat.albedo_color = Color(0.78, 0.93, 1.0, 0.92)
		emat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		emat.emission_enabled = true
		emat.emission = Color("#BFE8F5")
		emat.emission_energy_multiplier = 0.25
	elif kind == "cv":
		# konveyör: mor bant + akan çizgili doku (yön okunur)
		emat.albedo_color = Color.WHITE
		emat.albedo_texture = ProcTex.stripes()
		emat.uv1_scale = Vector3(w / 1.2, 1.0, 1.0)
		emat.emission_enabled = true
		emat.emission_texture = ProcTex.stripes()
		emat.emission = Color("#B36BFF")
		emat.emission_energy_multiplier = 0.35
		_conveyors.append({"mat": emat, "dir": (float(row[4]) if row.size() >= 5 else 1.0)})
	elif moving:
		emat.albedo_color = Color("#57E3FF")
		emat.emission_enabled = true
		emat.emission = Color("#57E3FF")
		emat.emission_energy_multiplier = 0.8
	else:
		# düz platform: tam kapak DEĞİL — iki uç bandı. Dünya ahşabı yürüme
		# yüzeyinde görünür kalır (tam kapak 4 dünyayı aynı ambere boyuyordu).
		em.size = Vector3(0.55, 0.1, 2.5)
		edge.position = Vector3(w * 0.5 - 0.275, 0.45, 0.0)
		emat.albedo_color = Color("#FFC857")
		var edge2 := MeshInstance3D.new()
		edge2.mesh = em
		edge2.position = Vector3(-w * 0.5 + 0.275, 0.45, 0.0)
		edge2.set_surface_override_material(0, emat)
		body.add_child(edge2)
	edge.set_surface_override_material(0, emat)
	body.add_child(edge)
	_cati_esyasi(body, w, kind, moving)
	body.position = Vector3(x + w * 0.5, y - 0.4, 0.0)
	course_root.add_child(body)
	if moving:
		# crane rig: cables up to the sky + a hook block — sells "VİNÇ" instantly
		for cx in [-w * 0.3, w * 0.3]:
			var cable := MeshInstance3D.new()
			var cm2 := CylinderMesh.new()
			cm2.top_radius = 0.03
			cm2.bottom_radius = 0.03
			cm2.height = 11.0
			cable.mesh = cm2
			cable.position = Vector3(cx, 5.9, 0.0)
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = Color("#2E3440")
			cable.set_surface_override_material(0, cmat)
			body.add_child(cable)
		var hook := MeshInstance3D.new()
		var hm := BoxMesh.new()
		hm.size = Vector3(w * 0.7, 0.25, 0.5)
		hook.mesh = hm
		hook.position = Vector3(0.0, 0.62, 0.0)
		var hmat := StandardMaterial3D.new()
		hmat.albedo_color = Color("#FFB020")
		hook.set_surface_override_material(0, hmat)
		body.add_child(hook)
		_movers.append({
			"body": body, "axis": String(row[3]), "base": body.position,
			"amp": float(row[4]), "spd": float(row[5]), "t": 0.0,
		})

var _fps_t := 0.0

## Movers advance in physics so AnimatableBody3D carries the runner correctly.
func _physics_process(delta: float) -> void:
	_fps_t += delta
	if _fps_t >= 2.0:
		_fps_t = 0.0
		if OS.is_debug_build():
			print("[fps] %.0f" % Performance.get_monitor(Performance.TIME_FPS))
	if state == "run" and running:
		_ghost_t += delta
		if _ghost_samples.size() < 2400 and int(_ghost_t * 10.0) > _ghost_samples.size() / 2:
			_ghost_samples.append(player.global_position.x)
			_ghost_samples.append(player.global_position.y)
		if _ghost_rig and _ghost_best.size() >= 4:
			var fi := _ghost_t * 10.0
			var i0 := clampi(int(fi), 0, _ghost_best.size() / 2 - 2)
			var frac := clampf(fi - float(i0), 0.0, 1.0)
			var gx := lerpf(_ghost_best[i0 * 2], _ghost_best[i0 * 2 + 2], frac)
			var gy := lerpf(_ghost_best[i0 * 2 + 1], _ghost_best[i0 * 2 + 3], frac)
			_ghost_rig.position = Vector3(gx, gy, -0.9)
	_tick_crumbles(delta)
	_tick_wheels(delta)
	if state == "run" and player:
		if player.is_on_floor():
			_air_now = 0.0
		else:
			_air_now += delta
			_run_air = maxf(_run_air, _air_now)
	for cv in _conveyors:
		var m2 := cv["mat"] as StandardMaterial3D
		m2.uv1_offset.x -= float(cv["dir"]) * delta * 1.6
	for m in _movers:
		var body: PhysicsBody3D = m["body"]
		if not is_instance_valid(body):
			continue
		m["t"] = float(m["t"]) + delta
		var off := sin(float(m["t"]) * float(m["spd"])) * float(m["amp"])
		var base: Vector3 = m["base"]
		if String(m["axis"]) == "v":
			body.position = Vector3(base.x, base.y + off, base.z)
		else:
			body.position = Vector3(base.x + off, base.y, base.z)

## Top surface height at x (movers report their base height).
func _ground_y_at(x: float) -> float:
	for p in plats:
		if x >= float(p[0]) and x <= float(p[0]) + float(p[2]):
			return float(p[1])
	return 0.0

func _process(delta: float) -> void:
	# REHBER SAYACI: kullanılmasa bile ekranda asılı kalmasın.
	if _rehber != null and _rehber_sayac > 0.0:
		_rehber_sayac -= delta
		if _rehber_sayac <= 0.0:
			_rehberi_bitir()
	for c in _clouds:
		var n: Node3D = c["node"]
		n.position.x += float(c["spd"]) * delta
		if n.position.x > 105.0:
			n.position.x = -15.0
	if player == null:
		return
	# the show opens with a countdown
	if state == "countdown":
		var prev := int(ceil(_countdown))
		_countdown -= delta
		var now := int(ceil(_countdown))
		if _countdown <= 0.0:
			state = "run"
			player.running = true
			_announce(tr("BAŞLA!"), 0.8)
			_play(0, 1.3)
		elif now != prev:
			_announce(str(now), 0.9)
	if _big_t > 0.0:
		_big_t -= delta
		if _big_t <= 0.0:
			_big.text = ""
	# checkpoint flag
	if not checkpoint_reached and player.position.x >= checkpoint_x:
		checkpoint_reached = true
		_announce(tr("CHECKPOINT!"), 1.0)
		Vfx.burst(self, Vector3(checkpoint_x, _ground_y_at(checkpoint_x) + 2.0, 0.0), Color("#57E3FF"), "star")
		_glow.pulse(Color("#57E3FF"), 0.22, 0.6)
	# TEMİZ İNİŞ TAKİBİ: havadan zemine geçişi burada yakalıyoruz. Oyuncu
	# tarafında bir sinyal daha açmak yerine ana döngüden okumak, hem tek
	# yerde durmasını hem de düşüşten sonra sıfırlanmasını kolaylaştırıyor.
	if player:
		var yerde: bool = player.is_on_floor()
		if yerde and not _was_grounded and not player.is_dead():
			_reward_clean_landing()
		_was_grounded = yerde
	if running and state == "run" and not player.is_done():
		time_run += delta
	# KAMERA MESAFESİ 11.0 → 8.0, YANAL KAYMA 2.5 → 2.8.
	#
	# Karakter ekran yüksekliğinin %12.5'ini kaplıyordu (piksel ölçümü hesapla
	# birebir tuttu). Rakip engel-parkuru oyunlarında bu oran %18–20'dir.
	#
	# YAN KAYDIRMALI OYUNDA ASIL KISIT İLERİ GÖRÜŞTÜR: oyuncu gelen engeli
	# göremezse büyük karakterin faydası yok. Görünür yarı-genişlik
	# mesafe · tan(31°) · en-boy = mesafe · 1.068. 11.0'da sağa 14.2 m,
	# 8.0'da 11.4 m görünüyor — yanal kaymayı 2.8'e çekerek kaybın bir kısmı
	# geri alındı. FOV'a DOKUNULMADI: daraltmak ileri görüşü ikinci kez kısardı.
	var goal := Vector3(player.position.x + 2.8, player.position.y + 1.5, 8.0)
	_cam.position = _cam.position.lerp(goal, clampf(delta * 6.0, 0.0, 1.0)) if _cam.position != Vector3.ZERO else goal
	_cam.look_at(Vector3(player.position.x + 2.8, player.position.y + 1.1, 0.0), Vector3.UP)
	if _bravado_label and player:
		# CESARET GÖSTERGESİ: kalp/yıldız yerine dolu-boş işaret, tek bakışta
		# "kaç hakkım kaldı" sorusunu cevaplar.
		# CESARET İKON SATIRI: "◆◇" glifleri yazı tipine bağlıydı ve bazı
		# tiplerde kutu çıkıyordu. Çizilmiş yıldız + soluk boş hâli.
		# ARTIK HİÇ GİRİLMEZ: kutu `_build_hud`ta kuruluyor (künyesi orada).
		# Koşul duruyor çünkü aşağıdaki künye yaşanmış bir kusurun kaydı ve
		# kutu bir gün yeniden tembel kurulursa dayanak gerekir.
		if _brv_box == null:
			# ÇAKIŞMA — CİHAZDA GÖRÜLDÜ, iki ayrı sabit varsayım üst üste bindi:
			#   1) sayaçlar tek Label içinde ELLE BOŞLUKLA hizalanıyordu
			#      ("CESARET" + 12 boşluk + "TAKLA %d ..."),
			#   2) yıldız satırı etikete göre SABİT +118 px'e konuyordu.
			# İkisi de Türkçe "CESARET" genişliğine ayarlıydı. İngilizcede sözcük
			# "NERVE"e kısalınca sayaçlar sola kayıp yıldız plakasının ALTINA girdi;
			# emülatörde "FLIP 0" ve "SAVE 0" okunamaz hâldeydi.
			# ÇÖZÜM: boşlukla hizalama yok; sözcüğün genişliği ÖLÇÜLÜP yıldızlar ve
			# sayaç ona göre diziliyor — hangi dilde olursa olsun çakışmaz.
			_brv_box = UiKit.ikon_satiri(_hud, "yildiz", player.bravado_max,
										 24, Color("#FFD166"))
		var _sozcuk := tr("TMB_BRV_WORD")
		var _sf: Font = _bravado_label.get_theme_font("font")
		var _sp := int(_bravado_label.get_theme_font_size("font_size"))
		var _sw := _sf.get_string_size(_sozcuk, HORIZONTAL_ALIGNMENT_LEFT, -1.0, _sp).x \
			if _sf else 118.0
		_brv_box.position = _bravado_label.position + Vector2(_sw + 16.0, 3.0)
		# Plaka kutunun KARDEŞİ (bkz. ui_kit notu) — konumu ayrıca izlenmeli.
		# TÜR `Control`, `ColorRect` DEĞİL: plaka kitin içinde köşesiz
		# `ColorRect`ten yuvarlak `Panel`e çevrildi (tasarım birliği) ve burada
		# duran `as ColorRect` dönüşümü sessizce `null` döndürüp bibo-tumble'ın
		# ON İKİ testini birden düşürdü. Kitin kendi içindeki dönüşümü
		# düzeltmiştim ama AYNI DESENİ DEPODA ARAMAMIŞTIM — §0.4'ün ihlali.
		# `Control` hem ikisini de kapsar hem ileride tip değişirse kırılmaz.
		var _plk = _brv_box.get_meta("ui_plaka") if _brv_box.has_meta("ui_plaka") else null
		if _plk is Control:
			(_plk as Control).position = _brv_box.position - Vector2(6.0, 6.0)
		var _yw := float(player.bravado_max) * 28.0 + 12.0
		if _brv_sayac == null:
			_brv_sayac = _label(Vector2.ZERO, 28, Color("#FFD166"), _hud)
		_brv_sayac.position = _brv_box.position + Vector2(_yw + 12.0, -3.0)
		UiKit.ikon_satiri_guncelle(_brv_box, player.bravado)
		_bravado_label.text = _sozcuk
		_brv_sayac.text = tr("TMB_BRV_COUNT") % [_flips, _saves]
	if _time_label:
		_time_label.text = tr("TMB_HUD_FMT") % [
			tr(String(COURSES[course_idx]["name"])), time_run, fails,
			("%.1fs" % best_time) if best_time > 0.0 else "—",
			# İÇ KİMLİK EKRANA BASILIYORDU: `best_medal` "ALTIN"/"GÜMÜŞ"/"BRONZ"
			# saklama anahtarıdır. Sonuç kartı (`TMB_RESULT_FMT`) bunu zaten
			# `tr(medal)` ile çeviriyor; HUD satırında atlanmıştı ve İngilizce
			# arayüzde "BEST 12.3s · ALTIN" okunuyordu.
			("· %s" % tr(best_medal)) if best_medal != "" else ""]

## CESARET HARCANDI. Oyuncunun seçimi GÖRÜNÜR olmalı; yoksa sistem var ama
## oyuncu farkında değildir ve bir daha kullanmaz.
func _on_bravado(kind: String) -> void:
	if kind == "takla":
		_flips += 1
		# TAKLA ZİNCİRİ: art arda takla değeri artar. Böylece cesareti tek tek
		# harcamakla, biriktirip peş peşe patlatmak farklı sonuç verir.
		_style += 100 * _flips
		_announce(tr("TAKLA! +%d") % (100 * _flips), 0.7)
		_glow.pulse(Color("#FFD166"), 0.20, 0.45)
		GameShell.haptic(18)
		_play(3, 1.25)
	else:
		_saves += 1
		_announce(tr("KURTARIŞ! Düşüş sayılmadı"), 1.0)
		_glow.pulse(Color("#57E3FF"), 0.22, 0.5)
		GameShell.haptic(26)
		_play(3, 0.9)
	Vfx.burst(self, player.global_position + Vector3.UP, Color("#FFD166"), "star")


## Temiz iniş serisi cesaret kazandırır — beceri, kaynağa dönüşür.
func _reward_clean_landing() -> void:
	_clean_streak += 1
	if _clean_streak % 3 == 0 and player and player.bravado < player.bravado_max:
		player.gain_bravado(1)
		_announce(tr("CESARET +1"), 0.7)
		_play(3, 1.4)


func _on_fail() -> void:
	fails += 1
	_flips = 0            # zincir düşüşte sıfırlanır
	_clean_streak = 0
	_glow.pulse(Color("#FF5C6B"), 0.24, 0.6)
	GameShell.haptic(28)
	# fair retries: movers restart from their base phase, so every attempt is
	# learnable instead of luck-of-the-cycle
	for m in _movers:
		m["t"] = 0.0
	for wd in _wheels:
		wd["t"] = 0.0
	for cr in _crumbles:
		cr["state"] = "idle"
		(cr["body"] as Node3D).visible = true
		(cr["body"] as Node3D).rotation.z = 0.0
		(cr["col"] as CollisionShape3D).disabled = false
	_play(1, 1.0)
	_vox_play("sad")
	_announce(tr(_fail_replik()), 1.6)
	Vfx.burst(self, player.global_position + Vector3.UP, Color("#FF6B57"), "spark")
	# ── YENİDEN DOĞUŞ KOMEDİ DURAKLAMASINI BEKLER ───────────────────────────
	#
	# ÖLÇÜLEN KUSUR: düşüş 0,71 saniye sürüyor ama ekranda 0 ms kalıyordu —
	# `failed.emit()` ile respawn AYNI KAREDEYDİ. Oyunun adı "tumble" ve düşüş
	# hiç görünmüyordu. Sahne komedisinde ölçülen duraklama 500–800 ms.
	#
	# Başarısızlık zaten anında kaydedildi (sayaç, seri, ses, replik);
	# geciken yalnız KARAKTERİN YERİNE DÖNMESİ. Böylece oyun durumu ile
	# ekrandaki görüntü ayrışmaz.
	var hedef := Vector3(checkpoint_x, _ground_y_at(checkpoint_x) + 1.5, 0.0) \
		if checkpoint_reached else Vector3(1.0, 1.5, 0.0)
	var bekleme: float = float(player.dusus_gosteri_ms) * 0.001
	if bekleme <= 0.0:
		player.respawn(hedef)
		player.running = true
	else:
		# Gerçek zamanda beklenir: yavaş çekim sürerken ölçekli zamanlayıcı
		# 0.35 hızda üç katına uzardı.
		get_tree().create_timer(bekleme, true, false, true).timeout.connect(
			func() -> void:
				player.respawn(hedef)
				player.running = true)

func _on_finish() -> void:
	running = false
	state = "done"
	_play(0, 1.0)
	var medal := medal_for(time_run)
	_vox_play("cheer")
	if player and player._rig:
		player._rig.force_state("cheer_dance")
	_announce(tr("ŞAMPİYON!"), 0.8)   # short — the results card takes the stage right after
	if best_time <= 0.0 or time_run < best_time:
		best_time = time_run
		SaveBus.set_value("best_time_%d" % course_idx, best_time)
		# rekor koşunun yolu = yeni hayalet
		var arr: Array = []
		for v in _ghost_samples:
			arr.append(v)
		SaveBus.set_value("ghost_%d" % course_idx, arr)
		_hayalet_budala()
	# İMZA AN: altın bitiş tüm ekranı altına boyar + konfeti yağar
	if medal == "ALTIN":
		_glow.pulse(Color("#FFD166"), 0.44, 1.6)
		for i in 5:
			Vfx.burst(self, player.global_position + Vector3(randf_range(-3, 3), randf_range(1, 3), 0), Color("#FFD166"), "star")
	elif medal == "GÜMÜŞ":
		_glow.pulse(Color("#DDE6F5"), 0.30, 1.2)
	var rank := {"ALTIN": 3, "GÜMÜŞ": 2, "BRONZ": 1, "": 0}
	if int(rank[medal]) > int(rank.get(best_medal, 0)):
		best_medal = medal
		SaveBus.set_value("best_medal_%d" % course_idx, best_medal)
	# finishing an episode unlocks the next one
	var unlocked := int(SaveBus.get_value("course_unlocked", 0))
	if course_idx + 1 > unlocked:
		SaveBus.set_value("course_unlocked", course_idx + 1)
	# ŞOV RAPORU: seyirci puanı madalya + düşüşler + STİL (TV-şov karnesi)
	var crowd: int = int({"ALTIN": 98, "GÜMÜŞ": 85, "BRONZ": 70}.get(medal, 60)) - fails * 5
	crowd = maxi(int(crowd), 35)
	# ── STİL PUANI ARTIK BİR YERE GİDİYOR ──────────────────────────────────
	#
	# ÖLÇÜLEN KUSUR (2026-09-30): `_style` tanımlanıyor, sıfırlanıyor, her
	# taklada zincir bonusuyla artıyordu — ve **hiçbir yerde okunmuyordu**.
	# Oyuncuya "TAKLA! +300" yazısı gösteriliyor, o puan hiçbir sonuca
	# girmiyordu. Yani oyunun merkezî kararının (`bravado_test.gd`in "asıl
	# karar" dediği gösteri↔güvenlik takasının) ÖDÜL TARAFI yoktu: takla
	# atmanın bedeli vardı (kurtarışa cesaret kalmaz), karşılığı yoktu.
	#
	# `bravado_test.gd` bunu göremezdi: `_style`in ARTTIĞINI doğruluyor,
	# tüketen olup olmadığını sormuyor. Bir mekanizmanın çalıştığını sınamak,
	# çalışmasının bir şeye yaradığını sınamak değildir.
	#
	# ÖLÇÜLDÜ (`tools/qa/denge_tb.py`, 12 parkur, aynı hata dizisi):
	#   koruma  : 1 düşüş · 12,6 sn · 0 takla
	#   gösteriş: 14 düşüş · 16,9 sn · 58 takla · **0 kurtarış**
	#   karma   : 1 düşüş · 12,5 sn · 20 takla
	# Gösteriş tam tasarlandığı gibi cezalanıyordu ama kazandığı hiçbir şey
	# yoktu — takas tek taraflıydı.
	#
	# ÖLÇEK: zincir 5 taklaya ulaşan bir koşu (100+200+…+500 = 1500) +25 alır;
	# yani STİLLİ BİR BRONZ (70+25=95) TEMİZ BİR ALTINLA (98) yarışabilir.
	# Risk gerçekten ödüllenir, ama madalyanın yerine geçmez.
	crowd += mini(int(_style / 60), 25)
	var moment: String
	if _run_bonks > 0:
		moment = tr("TMB_MOMENT_BONK") % _run_bonks
	elif _run_air > 0.85:
		moment = tr("TMB_MOMENT_AIR") % _run_air
	else:
		moment = tr("TMB_MOMENT_CLEAN")
	_panel_label.text = tr("TMB_RESULT_FMT") % [
		tr(medal), time_run, gold_t, silver_t, crowd, fails, moment]
	_refresh_panel_buttons()
	# show-card yaylanarak sahneye girer (3A UI dili)
	_panel.visible = true
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.85, 0.85)
	_panel.modulate.a = 0.0
	var ptw := _panel.create_tween()
	ptw.set_parallel(true)
	ptw.tween_property(_panel, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
	ptw.tween_property(_panel, "modulate:a", 1.0, Hareket.sure("belirme")) \
		.set_trans(Hareket.gecis("belirme")).set_ease(Hareket.yumusama("belirme"))

func _announce(text: String, secs: float) -> void:
	if _qa_duyuru_sus:
		return
	if _big:
		_big.add_theme_font_size_override("font_size", _duyuru_puntosu(text))
		_big.text = text
		_big_t = secs
		var tw := create_tween()
		_big.scale = Vector2(0.6, 0.6)
		tw.tween_property(_big, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
			.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))


## Metnin duyuru şeridine sığdığı en büyük punto. Ölçüm yazı tipinin KENDİSİNE
## sorulur (`get_theme_font`), karakter sayısına değil: "İİİ" ile "WWW" aynı
## uzunlukta ama iki katı genişlikte ve kural karakterle yazılırsa yanılır.
func _duyuru_puntosu(text: String) -> int:
	if _big == null:
		return DUYURU_PUNTO
	var f: Font = _big.get_theme_font("font")
	if f == null:
		return DUYURU_PUNTO
	var punto := DUYURU_PUNTO
	while punto > DUYURU_PUNTO_MIN and \
			f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, punto).x > _duyuru_genislik:
		punto -= 2
	return punto

func restart() -> void:
	_load_course(course_idx)

func next_course() -> void:
	if course_idx + 1 < COURSES.size():
		_load_course(course_idx + 1)

func select_course(i: int) -> void:
	if i <= int(SaveBus.get_value("course_unlocked", 0)) and i < COURSES.size():
		_load_course(i)

## ---- HUD ----

func _build_hud() -> void:
	# subtle vignette under the HUD — frames the stage, reads premium, costs ~nothing
	var vig_layer := CanvasLayer.new()
	vig_layer.layer = 0
	add_child(vig_layer)
	var vig := ColorRect.new()
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vsh := Shader.new()
	vsh.code = """
shader_type canvas_item;
void fragment() {
	float d = distance(UV, vec2(0.5, 0.46));
	COLOR = vec4(0.04, 0.05, 0.09, smoothstep(0.55, 0.95, d) * 0.34);
}
"""
	var vmat := ShaderMaterial.new()
	vmat.shader = vsh
	vig.material = vmat
	vig_layer.add_child(vig)

	_hud = CanvasLayer.new()
	add_child(_hud)
	if ResourceLoader.exists("res://assets/fonts/bangers/Bangers-Regular.ttf"):
		_font = load("res://assets/fonts/bangers/Bangers-Regular.ttf") # Tumble's show face
	_time_label = _label(Vector2(24.0, 16.0), 34, Color("#F5F7FC"), _hud)
	# CESARET satırı zaman satırının hemen altında: ikisi de "tur durumu" bilgisi,
	# ekranın iki ucuna dağıtmak gözü gezdirir.
	_bravado_label = _label(Vector2(24.0, 58.0), 28, Color("#FFD166"), _hud)
	# ── YILDIZ SATIRI VE SAYAÇ BURADA KURULUR, `_process`TE DEĞİL ─────────
	# Eskiden ikisi de ilk karede tembel kuruluyordu. Sonucu KAREDE GÖRÜLDÜ
	# (2026-11-09, docs/qa/baselines/bibo-tumble__main): plakalar
	# `attach_all` ile ZATEN eklenmiş ve katmanın başına taşınmış oluyor;
	# sonradan eklenen yıldız kutusu ve KENDİ plakası bu yüzden en ÜSTTE
	# çiziliyor ve birinci satırın "KLASİĞİ SÜ" kısmını örtüyordu.
	# Buraya alınınca ikisi de plaka hesabına girer ve yazıların ALTINDA kalır.
	_brv_box = UiKit.ikon_satiri(_hud, "yildiz", player.bravado_max,
								 24, Color("#FFD166"), 4, false)
	# İLK KONUM BURADA VERİLİR: `_process` onu sözcük genişliğine göre her
	# karede yeniden yazıyor, ama ilk karede (0,0)'da duran kutu grup
	# plakasını ekranın soluna kadar büyütürdü — bir karelik sıçrama.
	_brv_box.position = _bravado_label.position + Vector2(134.0, 3.0)
	_brv_sayac = _label(Vector2.ZERO, 28, Color("#FFD166"), _hud)
	_big = _label(Vector2(430.0, 250.0), DUYURU_PUNTO, Color("#FFD166"), _hud)
	_big.pivot_offset = Vector2(120.0, 40.0)
	_big.text = ""
	# ── ŞERİT GERÇEK GÖRÜNTÜ ALANINDAN ─────────────────────────────────────
	# Proje AYARI (1280) tasarım kutusudur, EKRAN DEĞİL. Gerdirme
	# `canvas_items` + `expand` olduğu için 18.5:9 telefonda görüntü alanı
	# ~1480 tasarım birimi olur. Ayarı okumak, duyuru şeridini her geniş
	# cihazda 200 birim DAR sanmak demekti: uzun duyurular gereksiz yere
	# küçülüyordu. Ayar yalnız görüntü alanı henüz kurulmamışsa yedek.
	var _vw: float = get_viewport().get_visible_rect().size.x
	if _vw <= 1.0:
		_vw = float(ProjectSettings.get_setting(
			"display/window/size/viewport_width", 1280))
	_duyuru_genislik = _vw - _big.position.x - 24.0
	_panel = Panel.new()
	_panel.visible = false
	_panel.position = Vector2(400.0, 190.0)
	_panel.custom_minimum_size = Vector2(480.0, 520.0)   # 10 kurs = 4 satır buton
	# Kit dili. Kenar 3 → 2 px: kit dilbilgisinde 3 px YALNIZ seçili öğenin
	# işareti (aynı karar game_shell'in sayfa panelinde de verildi). Sarı
	# #FFD166 kimlik rengi parametre olarak korunuyor.
	_panel.add_theme_stylebox_override(
		"panel", UiKit.panel_style(Color(0.10, 0.12, 0.18, 0.97), "panel",
								   Color("#FFD166")))
	_hud.add_child(_panel)
	# HUD okumaları dünyanın üstünde zeminsiz duruyordu (ölçüldü: 1.2–1.8:1).
	# ── ÜST SOL BLOK TEK PLAKA, ETİKET BAŞINA DEĞİL ───────────────────────
	# `attach_all` her etikete AYRI plaka takıyordu. Üst soldaki iki satır
	# (zaman + CESARET) üst üste binen iki dikdörtgen üretiyor ve ikinci
	# plaka birincinin ALTINDAN 6 px taşıyordu: ekranda ana kutunun sol alt
	# köşesinden sarkan ikinci bir kutu olarak görülüyordu. `attach_group`
	# tam bu kusur için yazılmıştı (künyesi orada) ama bu oyuna hiç
	# bağlanmamıştı. Yıldız satırı ve sayaç da aynı bloğun parçası, onlar da
	# gruba girer — `plaka := false` ile kendi zeminleri kapatıldı.
	HudBackdrop.attach_group(_hud, [_time_label, _bravado_label,
									_brv_box, _brv_sayac])
	# Duyuru etiketi ekranın ortasında, ayrı bir okuma: kendi plakası kalır.
	HudBackdrop.attach(_hud, _big)
	_rehberi_kur()
	_panel_label = _label(Vector2(36.0, 26.0), 38, Color("#FF6B57"), _panel)
	_again_btn = _panel_btn(tr("TMB_AGAIN"), Vector2(36.0, 150.0), Vector2(196.0, 66.0))
	var again := _again_btn
	again.pressed.connect(restart)
	_next_btn = _panel_btn(tr("TMB_NEXT"), Vector2(248.0, 150.0), Vector2(196.0, 66.0))
	_next_btn.pressed.connect(next_course)
	# episode row: quick course select with lock state
	# dünya sekmeleri (D1-D4) + seçili dünyanın 10 kursu — 40 kursa ölçeklenir
	# ── DÜNYA SEKMELERİ PENCERELİ (2026-08-21) ────────────────────────────
	#
	# ÖLÇÜLDÜ: sekme `x = 28 + t*78`, genişlik 70, panel 480 px.
	#   4 sekme → 332 px ✓   ·   6 sekme → 488 px ✗   ·   32 sekme → 2516 px
	# Yani 32 dünyada şerit panelin **5,2 katı** olurdu ve sekmelerin çoğu
	# ekran dışında kalırdı. Bu, bibo-bash'te ölçülen "80 arena 72 yuvaya
	# sığmıyor" kapasitesinin arayüz karşılığı.
	#
	# Ayrıca `_refresh_panel_buttons` her tazelemede sekme × 10 kayıt okuyor:
	# 32 sekmede **320 sözlük okuması** eder.
	#
	# Çözüm PENCERE: aynı anda en çok 4 sekme + ‹ › okları. Seçili dünya hep
	# pencerede kalır. Sayfalama yerine kaydırma seçildi çünkü oyuncunun
	# aklında "şu an 3. dünyadayım" var, "2. sayfadayım" değil.
	_world_tabs.clear()
	var geri := _panel_btn("‹", Vector2(28.0, 236.0), Vector2(44.0, 50.0))
	geri.pressed.connect(func() -> void:
		_dunya_pencere = maxi(_dunya_pencere - DUNYA_PENCERE, 0)
		_refresh_panel_buttons())
	_world_tabs.append(geri)
	for t in DUNYA_PENCERE:
		var wt := _panel_btn("", Vector2(80.0 + float(t) * 78.0, 236.0), Vector2(70.0, 50.0))
		var ti := t
		wt.pressed.connect(func() -> void:
			_panel_world = clampi(_dunya_pencere + ti, 0, WORLDS.size() - 1)
			_refresh_panel_buttons())
		_world_tabs.append(wt)
	var ileri := _panel_btn("›", Vector2(80.0 + float(DUNYA_PENCERE) * 78.0, 236.0),
		Vector2(44.0, 50.0))
	ileri.pressed.connect(func() -> void:
		_dunya_pencere = mini(_dunya_pencere + DUNYA_PENCERE,
			maxi(WORLDS.size() - DUNYA_PENCERE, 0))
		_refresh_panel_buttons())
	_world_tabs.append(ileri)
	_course_btns.clear()
	for i in 10:
		var b := _panel_btn("", Vector2(28.0 + float(i % 5) * 88.0, 300.0 + float(i / 5) * 64.0), Vector2(80.0, 56.0))
		var slot := i
		b.pressed.connect(func() -> void: select_course(_panel_world * 10 + slot))
		_course_btns.append(b)

func _panel_btn(text: String, pos: Vector2, size: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = size
	b.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	b.add_theme_color_override("font_color", Color("#10141F"))
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
	# KİTE BAĞLANDI: `pressed` ile `normal` AYNI StyleBox'tı — basınca hiçbir şey
	# olmuyordu. Kit gövde dudağını yutarak dokunma karşılığı verir; kilitli kurslar
	# için `disabled` durumu da kitten gelir.
	UiKit.apply_button(b, Color("#FF6B57"), "primary", _font, 26)
	_panel.add_child(b)
	# ── YEREL ÖLÇEK KALDIRILDI: KİT ZATEN ÖLÇEKLİYOR ─────────────────────
	#
	# Burada `button_down`/`button_up`a ikinci bir ölçek animasyonu
	# bağlanıyordu. `UiKit.apply_button` ise aynı sinyallere `_press_down` /
	# `_press_up` bağlıyor (ui_kit.gd:288-290) ve basış zanaatını —
	# gövde dudağının yutulması + elastik dönüş + parlama — oradan veriyor.
	# İki ölçek üst üste binince basış hissi kitin tasarladığından farklı
	# çıkıyordu; üstelik yerel sürümde İKİNCİ bir kusur vardı:
	# `pivot_offset = size * 0.5` düğmenin değil ÇEVRELEYEN NESNENİN
	# boyutunu okuyordu, yani düğme yanlış eksenden ölçekleniyordu.
	return b

## DİL DEĞİŞİNCE TAZELE. Godot bir Control'ün metnini yalnız ÇEVRİLMEMİŞ
## ANAHTAR olarak saklandığında yeniden çevirir; biz `tr(...)` ile ZATEN
## ÇEVRİLMİŞ dizeyi yazdığımız için yeniden çevirmek işlemsizdir. Kabuk dil
## değişiminde kendi arayüzünü `_rebuild(true)` ile kurar ama OYUNUN kendi
## paneli ve dünya-uzayı etiketi ona dahil değil — eski dilde kalıyorlardı.
## Her kare güncellenen HUD etiketleri (_time_label, _bravado_label, _brv_sayac)
## kendiliğinden düzeliyor; burada yalnız BİR KEZ yazılanlar tazeleniyor.
func _notification(what: int) -> void:
	if what != NOTIFICATION_TRANSLATION_CHANGED:
		return
	if _again_btn:
		_again_btn.text = tr("TMB_AGAIN")
	if _next_btn:
		_next_btn.text = tr("TMB_NEXT")
	if _hayalet_etiketi:
		_hayalet_etiketi.text = tr("REKOR")
	if _panel and _panel.visible:
		_refresh_panel_buttons()


func _refresh_panel_buttons() -> void:
	var unlocked := int(SaveBus.get_value("course_unlocked", 0))
	if _next_btn:
		_next_btn.visible = course_idx + 1 < COURSES.size()
		_next_btn.disabled = course_idx + 1 > unlocked
	# ── PENCERELİ ŞERİT: ilk ve son düğme oklardır ─────────────────────────
	# Seçili dünya pencerenin DIŞINA çıkarsa pencere ona kayar; oyuncu
	# "3. dünyadayım" der ama sekmesini göremezse panel yalan söyler.
	if _panel_world < _dunya_pencere:
		_dunya_pencere = _panel_world
	elif _panel_world >= _dunya_pencere + DUNYA_PENCERE:
		_dunya_pencere = _panel_world - DUNYA_PENCERE + 1
	_dunya_pencere = clampi(_dunya_pencere, 0, maxi(WORLDS.size() - DUNYA_PENCERE, 0))
	for t in _world_tabs.size():
		var wt: Button = _world_tabs[t]
		if t == 0:
			wt.disabled = _dunya_pencere <= 0
			continue
		if t == _world_tabs.size() - 1:
			wt.disabled = _dunya_pencere + DUNYA_PENCERE >= WORLDS.size()
			continue
		var dw := _dunya_pencere + (t - 1)
		var start := dw * 10
		# GÖRÜNMEYEN SEKME GİZLENİR — devre dışı boş düğme, kırık arayüz gibi
		# görünür ve oyuncu neden basamadığını anlayamaz.
		wt.visible = dw < WORLDS.size()
		if not wt.visible:
			continue
		wt.disabled = start >= COURSES.size() or start > unlocked
		var done := true
		for k in 10:
			if start + k >= COURSES.size() or String(SaveBus.get_value("best_medal_%d" % (start + k), "")) == "":
				done = false
				break
		var cup := "🏆" if done else ""
		# "D" = DÜNYA — sekme 70 px, tam dünya adı (ör. "ROOFTOPS — DAY") sığmaz,
		# bu yüzden kısaltma DOĞRU tasarım. Ama harf Türkçeye bağlıydı; anahtara
		# çevrildi ki İngilizcede "W1" okunsun. Uzunluk değişmiyor.
		var _dh := tr("TMB_WORLD_LETTER")
		wt.text = (("▸%s%%d%%s" % _dh) if dw == _panel_world else ("%s%%d%%s" % _dh)) % [dw + 1, cup]
	for slot in _course_btns.size():
		var b: Button = _course_btns[slot]
		var i: int = _panel_world * 10 + slot
		if i >= COURSES.size():
			b.visible = false
			continue
		b.visible = true
		var mb := String(SaveBus.get_value("best_medal_%d" % i, ""))
		var badge: String = {"ALTIN": "🥇", "GÜMÜŞ": "🥈", "BRONZ": "🥉"}.get(mb, "")
		b.disabled = i > unlocked
		b.text = ("%d%s" % [i + 1, badge]) if i <= unlocked else "🔒"

func _label(pos: Vector2, size: int, color: Color, parent: Node) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l

func _unhandled_input(event: InputEvent) -> void:
	# AŞAĞI KAYDIRMA = TAKLA/KURTARIŞ. Dokunma = zıplama olarak kalır; ikisini
	# aynı harekete bindirmek zıplama tamponunu bozuyordu (bkz. player_tumble).
	if event is InputEventScreenDrag and player:
		if (event as InputEventScreenDrag).relative.y > 14.0:
			player.flip_pressed()
			_rehber_kullanildi("takla")
			return
	if event is InputEventScreenTouch and event.pressed and player:
		player.jump_pressed()
		_rehber_kullanildi("zipla")

## ---- audio + helpers ----

func _setup_audio() -> void:
	# 0 finish-jingle · 1 fail-jingle · 2-3 jump puffs · 4-6 land thuds (varyant havuzu)
	for p in ["res://assets/audio/jingles/jingles_NES00.ogg",
			"res://assets/audio/jingles/jingles_SAX00.ogg",
			"res://assets/audio/sfx/impactSoft_medium_001.ogg",
			"res://assets/audio/sfx/impactSoft_medium_002.ogg",
			"res://assets/audio/sfx/impactWood_light_000.ogg",
			"res://assets/audio/sfx/impactWood_light_001.ogg",
			"res://assets/audio/sfx/impactWood_light_002.ogg"]:
		var pl := AudioStreamPlayer.new()
		# Havuzun her yuvası SABİT bir dosyaya bağlı (indeksle çalınır),
		# bu yüzden bus kurulumda yolundan seçilir — jingle ve arayüz
		# sesleri artık SFX'te değil kendi kanallarında.
		pl.bus = SesBus.bus(p)
		if ResourceLoader.exists(p):
			pl.stream = load(p)
		add_child(pl)
		_audio.append(pl)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	if ResourceLoader.exists("res://assets/audio/music/tumble_theme.ogg"):
		_music.stream = load("res://assets/audio/music/tumble_theme.ogg")
		_music_path = "res://assets/audio/music/tumble_theme.ogg"
		_music.volume_db = -14.0
		add_child(_music)
		_music.add_to_group("game_music")
		_music.finished.connect(_music.play)
		_music.play()
		_sync_music()

func sfx_jump() -> void:
	_play(2 + (randi() % 2), randf_range(1.15, 1.35))

func sfx_land() -> void:
	_play(4 + (randi() % 3), randf_range(0.92, 1.08))

func _play(idx: int, pitch: float) -> void:
	if idx < _audio.size():
		var p: AudioStreamPlayer = _audio[idx]
		p.pitch_scale = pitch
		p.play()

func _fit_model(path: String, box: Vector3) -> Node3D:
	var root := Node3D.new()
	var inst: Node3D = load(path).instantiate()
	root.add_child(inst)
	var mi := _first_mesh(inst)
	if mi and mi.mesh:
		var a: AABB = mi.mesh.get_aabb()
		if a.size.x > 0.001 and a.size.y > 0.001 and a.size.z > 0.001:
			var s: float = minf(box.x / a.size.x, minf(box.y / a.size.y, box.z / a.size.z))
			inst.scale = Vector3(s, s, s)
			var c := a.position + a.size * 0.5
			inst.position = Vector3(-c.x * s, -a.position.y * s, -c.z * s)
	return root

func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var r := _first_mesh(c)
		if r:
			return r
	return null


## ── BİR MODEL AĞACININ TÜM YÜZEYLERİNİ BİR DEĞER BANDINA TAŞI ─────────────
##
## İKİ SESSİZ KUSUR BURADA KAPANIYOR:
##
## 1) YÜZEY 0 DEĞİL, HEPSİ. İndirilen GLB'lerin çoğu çok yüzeylidir (ev =
##    duvar + çatı + kapı + cam). Yalnız ilk yüzeye band uygulamak modeli YARI
##    stilize bırakır: çatı koyulur, duvar bembeyaz kalır. Hata vermez, yalnız
##    yanlış görünür — bibo-bash'te tam olarak bu yaşandı.
##
## 2) MALZEME KOPYALANIR. `get_active_material()` GLB'nin İÇİNDEKİ paylaşılan
##    kaynağı döndürür. Üstüne yazmak (a) aynı modelin diğer kopyalarını da
##    boyar, (b) kurs her yeniden kurulduğunda bandı BİR KEZ DAHA uygular ve
##    değer adım adım dibe iner. `duplicate()` ikisini de keser.
##
## Işık yayan yüzeyler atlanır: kendi ışığını üreten bir nesneyi banda
## çekmek onu söndürür (aynı gerekçe `stylize.gd::_convert` içinde de var).
func _band_uygula(kok: Node, band: int, t: float) -> void:
	if kok is MeshInstance3D:
		var mi := kok as MeshInstance3D
		var n: int = maxi(mi.get_surface_override_material_count(), 1)
		for y in n:
			var m := mi.get_active_material(y) as StandardMaterial3D
			if m == null:
				continue
			if m.emission_enabled and m.emission_energy_multiplier > 0.05:
				continue
			var k := m.duplicate() as StandardMaterial3D
			_band_mat(k, band, t)
			mi.set_surface_override_material(y, k)
	for c in kok.get_children():
		_band_uygula(c, band, t)


## ── BANDI UYGULA, AMA NÖTR YÜZEYİ BOYAMA ─────────────────────────────────
##
## `value_scale.gd::band()` doygunluğu bandın penceresine KELEPÇELER; KAHRAMAN
## bandının tabanı 0.45. Gerçek bir renk kararı için doğru — ama GRİ bir rengin
## "tonu" anlamsız bir sayıdır (doygunluk sıfıra yakınken hue gürültüdür) ve
## tabanı yukarı çekmek o gürültüyü gerçek bir renge çevirir.
##
## GÖZLE YAKALANDI: karakterin gri kot pantolonu yeşile, çürük çatının soluk
## gri şeridi kahverengiye kaydı. Ölçüt bunu GÖRMEZ — kontrast gerçekten
## artıyor. Kural sayıdan değil kareden geldi.
##
## Değer yine banda taşınır (bandın asıl işi odur); yalnız kaynak nötrse
## doygunluk kaynağınki kalır. Eşik 0.18: altı "gri/bej" diye okunur.
func _band_mat(mat: StandardMaterial3D, band: int, t: float) -> void:
	var kaynak_s: float = mat.albedo_color.s
	var dokulu: bool = mat.albedo_texture != null
	VS.apply(mat, band, t)
	if kaynak_s < 0.18 and not dokulu:
		var c := mat.albedo_color
		mat.albedo_color = Color.from_hsv(c.h, kaynak_s, c.v, c.a)

## ---- FAZ S: Bibo vokalleri + ambiyans katmanı (prosedürel, özgün) ----
var _vox: AudioStreamPlayer
var _amb: AudioStreamPlayer
const _VOX_N := {"jump": 3, "hit": 3, "cheer": 3, "sad": 2, "curious": 2}

func _vox_play(kind: String, vol_db := -6.0) -> void:
	if _vox == null:
		_vox = AudioStreamPlayer.new()
		# Vokal kendi bus'ında: ölçülen trim ve Music kısması oraya göre.
		_vox.bus = "Vox"
		add_child(_vox)
	var path := "res://assets/audio/proc/vox_%s_%d.ogg" % [kind, randi() % int(_VOX_N.get(kind, 1))]
	if ResourceLoader.exists(path):
		_vox.stream = load(path)
		_vox.volume_db = vol_db
		_vox.pitch_scale = randf_range(0.97, 1.05)
		SesBus.yonlendir(_vox)
		_vox.play()

func _amb_set(amb_name: String, vol_db := -14.0) -> void:
	if _amb == null:
		_amb = AudioStreamPlayer.new()
		_amb.bus = "Ambiyans"
		add_child(_amb)
	var path := "res://assets/audio/proc/%s.ogg" % amb_name
	if not ResourceLoader.exists(path):
		return
	if _amb.stream and _amb.stream.resource_path == path and _amb.playing:
		return
	var st: AudioStream = load(path)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	_amb.stream = st
	_amb.volume_db = vol_db
	SesBus.yonlendir(_amb)
	_amb.play()



## ── REHBER ─────────────────────────────────────────────────────────────────

func _rehberi_kur() -> void:
	if bool(SaveBus.get_value(REHBER_ANAHTAR, false)):
		return
	var vp := get_viewport().get_visible_rect().size
	_rehber = Control.new()
	_rehber.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rehber.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_rehber)
	_rehber_zipla = _rehber_yazi(tr("TMB_TIP_JUMP"), Vector2(0.0, vp.y * 0.34))
	_rehber_takla = _rehber_yazi(tr("TMB_TIP_FLIP"), Vector2(0.0, vp.y * 0.44))
	_rehber_sayac = REHBER_SURE


func _rehber_yazi(metin: String, konum: Vector2) -> Label:
	var l := Label.new()
	l.text = metin
	l.position = konum
	l.size = Vector2(get_viewport().get_visible_rect().size.x, 48.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	l.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	# Canlı 3B dünyanın üstünde duruyor: kontur olmadan açık zeminde kayboluyor.
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rehber.add_child(l)
	return l


func _rehber_kullanildi(ne: String) -> void:
	if _rehber == null:
		return
	if ne == "zipla" and not _rehber_zipla_bitti:
		_rehber_zipla_bitti = true
		_rehber_sondur(_rehber_zipla)
	elif ne == "takla" and not _rehber_takla_bitti:
		_rehber_takla_bitti = true
		_rehber_sondur(_rehber_takla)
	if _rehber_zipla_bitti and _rehber_takla_bitti:
		# YALNIZ İKİSİ DE KULLANILINCA "öğrenildi" yazılır. Süre dolunca
		# sinmek öğrenmek değildir; oyuncu bir daha açtığında yine görmeli.
		SaveBus.set_value(REHBER_ANAHTAR, true)
		SaveBus.save_state()
		_rehberi_bitir()


func _rehber_sondur(l: Label) -> void:
	if l == null or not is_instance_valid(l):
		return
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 0.0, Hareket.sure("solma")) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))


func _rehberi_bitir() -> void:
	if _rehber and is_instance_valid(_rehber):
		_rehber.queue_free()
	_rehber = null


## QA — FİGÜR–ZEMİN SONDASI BAĞLANTISI.
##
## Sonda "oyuncunun bakması gereken şey" ile "arkasındaki yüzey" arasındaki
## kontrastı ölçer. Hangi düğümün kahraman olduğunu oyundan başkası bilemez:
## tumble'da kahraman OYUNCU ve ENGELLERDİR — gidip gelen platformlar, dağılan
## bloklar ve döner çarklar. Gökyüzü, tepe şeritleri, bulutlar, sabit pist ve
## HUD dışarıda kalır; onlar zemindir, zaten kıyaslamanın öbür tarafıdır.
##
## SABİT PLATFORM NEDEN DIŞARIDA: üstünde koşulan düz pist bu oyunun ZEMİNİDİR,
## kıyaslamanın öbür tarafı. Onu figür saymak, zemini kendisiyle kıyaslamak
## olurdu — ölçüm 1:1'e doğru sulanır ve tabloyu anlamsızlaştırır. Ölçülmesi
## gereken, oyuncuyu ÖLDÜREN şeylerin o pistten ayırt edilip edilmediğidir.
## ═══════════════════════════════════════════════════════════════════════════
## QA: DUYURU ŞERİDİNİ SUSTUR — ÖLÇÜMÜ ZAR ATIŞINA ÇEVİREN ARTIK
## ═══════════════════════════════════════════════════════════════════════════
##
## `figureground.py` ve `shoot.gd` sahneyi KARE SAYARAK dondurur (tumble'da 200),
## ama oyunun geri sayımı ve duyuru şeridi GERÇEK ZAMANLA ilerler. İkisi
## birbirine kilitli değil: aynı kod iki koşuda "SÜRE 0,9s" ve "SÜRE 0,7s"
## karesi verdi. "BAŞLA!" şeridi geri sayımdan sonra tam 0,8 s durduğu için
## ölçüm anı o eşiğin iki yanına düşüyordu ve şerit düştüğü koşularda
## OYUNCUNUN TAM ARKASINDA duran koyu bir panel oluyordu.
##
## ÖLÇÜLEN ZARAR: aynı yapıda oyuncunun kontrastı bir koşuda 1,94:1, diğerinde
## 1,01:1 çıktı — çünkü ikinci koşuda "zemin" diye ölçülen şey oyun dünyası
## değil, panelin siyahıydı. Yani sayı oyunu değil, kare sayısının şansını
## ölçüyordu. bibo-bash'te aynı sınıf kusur (görev afişi) SETTLE'ı 300'e
## çıkararak aşılmıştı; tumble'da o yol kapalı: şerit sönene kadar beklemek
## oyuncuyu ilk çürük çatıya bastırıyor ve platform 0,35 s sonra YOK OLUYOR —
## ölçülecek figür ortadan kalkıyor.
##
## Bu yüzden şerit sondanın kendi kancasıyla susturulur. Kanca YALNIZ QA
## sondalarından çağrılır (`figureground.gd::_modallari_kapat`,
## `shoot.gd::_modallari_kapat`); normal oyunda hiçbir yerden çağrılmaz, yani
## oyuncunun gördüğü hiçbir şey değişmez. Ölçülen şey oyun dünyasının
## okunurluğudur; geçici bir arayüz şeridi onun değil, ölçümün gürültüsüdür.
var _qa_duyuru_sus := false


func qa_dismiss() -> void:
	_qa_duyuru_sus = true
	if _big:
		_big.text = ""
	_big_t = 0.0


## ═══════════════════════════════════════════════════════════════════════════
## OKUNURLUK SONDASININ FİGÜR LİSTESİ — NEYİ SAYIYOR, NEYİ SAYMIYOR
## ═══════════════════════════════════════════════════════════════════════════
##
## KURAL: oyuncunun ÖNCEDEN OKUMAK ZORUNDA OLDUĞU her şey. Bu oyunda yanlış
## okunan bir yüzeyin bedeli doğrudan düşmektir, yani liste bir görsel tercih
## değil oynanış sözleşmesidir.
##
## İÇERİDE:
##   · oyuncu — sahnenin tek kahramanı;
##   · ÖZEL YÜZEYLİ PLATFORMLAR (`_ozel_zeminler`): trambolin, ufalanan çatı,
##     buz, konveyör, çark platformu ve hareketli platformlar. Bunların hepsi
##     "bastığında başka bir şey olur" diyen zeminlerdir;
##   · çark kolu (`_wheels` → pivot) — çarpan hareketli parça;
##   · kasalar ("engel" grubu) — atlanması gereken cisim.
##
## DIŞARIDA VE NEDEN:
##   · SAĞLAM DÜZ PLATFORM. O sakin yüzeydir (OYUN bandı), figür değil zemin.
##     Listeye koymak ölçümü anlamsızlaştırırdı: zemini kendi arka planına
##     karşı ölçmek olurdu.
##   · KONTROL NOKTASI BAYRAĞI ve BİTİŞ KEMERİ. İkisi de YAYIMLI (emission)
##     malzeme: okunurlukları sahne ışığından değil kendi ışıklarından geliyor
##     ve figür–zemin ölçümü bunu ölçemez — her koşuda kesin "geçti" basar ve
##     ortancayı sahte biçimde yukarı çeker. Değer bandı da onlara VURGU
##     sınıfı olarak dokunmuyor (`_band_uygula` yayımlı yüzeyi atlar).
##   · TRİBÜN SEYİRCİSİ VE DEKOR. Oyuncu onlarla etkileşmiyor; onlar çevredir.
##
## ── EKSİK OLAN NEYDİ (2026-09-29) ─────────────────────────────────────────
## Eski liste `_movers + _crumbles` okuyordu. TRAMBOLİN, BUZ ve KONVEYÖR
## hiçbir listede tutulmuyor (`_conveyors` yalnız malzemeyi saklıyor, düğümü
## değil), dolayısıyla sonda o üç türü HİÇ GÖREMİYORDU. "ÇÜRÜK ÇATILAR"
## parkurunda fark edilmedi çünkü orada yalnız ufalanan çatı var; altı engel
## türünü birden içeren parkurlarda ise ölçüm sessizce eksik sayıyordu.
## Artık tek kaynak var: `_platform()` hangi zemini "tehlikeli" sayıyorsa
## sonda da onu figür sayar — iki yerde iki ayrı tanım olmasın.
func qa_figure_nodes() -> Array:
	var out: Array = []
	if player != null and is_instance_valid(player):
		out.append(player)
	for b in _ozel_zeminler:
		if b != null and is_instance_valid(b) and b is Node3D and not (b in out):
			out.append(b)
	# Çark kolu platformun kendisi değil, onun üstünde DÖNEN parçadır: ayrı
	# figür, çünkü oyuncu ona ayrıca çarpıyor.
	for kayit in _wheels:
		var p = (kayit as Dictionary).get("pivot")
		if p != null and is_instance_valid(p) and p is Node3D:
			out.append(p)
	# Kasalar bir dizide tutulmuyor, gruptan okunur (bkz. `_build_course`).
	for n in get_tree().get_nodes_in_group("engel"):
		if is_instance_valid(n) and n is Node3D and not (n in out):
			out.append(n)
	return out

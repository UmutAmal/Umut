# QA ARAÇ KÖRLÜK TARAMASI — HAM ADAYLAR (DOĞRULANMAMIŞ)

2026-10-10. 43 araçtan 55 dosya tarandı (6/7 grup;  grubu oturum
sınırına takıldı: run_tests · derleme · capture · play · ab · lock · ios_sim).

> **BU LİSTE DOĞRULANMADI.** 133 çekişmeli doğrulama ajanının 133ü de oturum
> sınırında düştü. Bu oturumda benzer listelerin büyük kısmı YANLIŞ ALARM
> çıktı (renk kuralında 5 adayın 5i temizdi). Doğrulanmadan hiçbiri kusur
> sayılmaz; her biri dosyadan okunup telafi var mı diye bakılmalı.

## Araç başına aday sayısı

| araç | aday |
|---|---|
| release_gate.py | 11 |
| figureground | 8 |
| standards.py | 7 |
| i18n | 6 |
| magaza | 6 |
| tasma | 5 |
| magaza_kare | 5 |
| visual.py | 5 |
| denge.py | 5 |
| turkish | 4 |
| his.py | 4 |
| anahtar.py | 4 |
| denge_tb | 4 |
| audio.py | 4 |
| ortusme | 3 |
| cizim | 3 |
| polish.py | 3 |
| oynanis.py | 3 |
| motor.py | 3 |
| aspect.py | 3 |
| malzeme.py | 3 |
| ses_olcum.py | 3 |
| look | 2 |
| perf.py + perf.gd | 2 |
| donma.py | 2 |
| icerik.py | 2 |
| renk.py | 2 |
| solvable.py | 2 |
| denge_bb.py | 2 |
| denge_bb | 2 |
| olu_deger.py | 2 |
| tur.py | 2 |
| pitchdir.py | 2 |
| gorunurluk | 1 |
| silhouette | 1 |
| bicim | 1 |
| perf.gd | 1 |
| perf.py | 1 |
| donma.py + donma.gd | 1 |
| perf.gd + donma.gd | 1 |
| denge_nh.py | 1 |

## Adaylar

### tools/qa/anahtar.py:171 — yazilmis-ama-cagrilmamis

**İddia:** `yardimci_denetle(oyun, sozluk)` ikinci parametresini govdesinde HIC kullanmiyor; cagiran taraf da yalnizca ona vermek icin sozluk birlesimi hesapliyor. Ayrica `_sozluk()` yardimcisi ve icerik.py'deki `_ses_say()` hic cagrilmiyor — ikincisi kunyede "oyunun GERCEKTEN ULASABILDIGI ses dosyasi sayisi" diye asil olcum olarak belgelenmis.

**Kanıt:**

```
tools/qa/anahtar.py:171 -> def yardimci_denetle(oyun: pathlib.Path, sozluk: set) -> dict:
(171-201 govdesinde `sozluk` kelimesi bir kez daha gecmiyor — `sed -n '171,201p' | grep -n sozluk` yalnizca imza satirini veriyor.)
tools/qa/anahtar.py:310 -> sozluk = set().union(*diller.values())   # yalnizca bu cagriya veriliyor
tools/qa/anahtar.py:74 -> def _sozluk(oyun: pathlib.Path) -> set:   (grep: tools/ altinda baska referans yok)
tools/qa/icerik.py:153 -> def _ses_say(oyun: str) -> int:           (grep: tools/ altinda baska referans yok; ~32 satir + 12 satir gerekce yorumu)
```

**Neden önemli:** Kunye ile kodun ayrilmasi: icerik.py'nin ses bolumu "ham sayim degil, ulasilabilen dosya sayilir" diye savunuluyor ama o fonksiyon hic kosmuyor — rapordaki ses tablosu baska uc olcute dayaniyor. Olu imza ve olu fonksiyon, okuyana var olmayan bir denetim vaat ediyor. · güven: yuksek

### tools/qa/anahtar.py:224 — sessiz-yutma

**İddia:** MARKA muafiyet listesi bir dizeyi ham-metin denetiminden cikariyor, ama o dizenin SOZLUKTE ANAHTAR OLARAK VAR OLDUGUNU hicbir yer denetlemiyor. night-hunt dokunma dugmeleri `atr()` ile cevrildigi icin tam olarak sozluk anahtari olmak zorunda; muafiyet onlari her iki denetimin de disina cikariyor.

**Kanıt:**

```
tools/qa/anahtar.py:229-232 ->
    # night-hunt dokunma düğmeleri: HAM ANAHTAR bilerek yazılır, çeviriyi
    # Godot `atr()` ile kendisi yapar (dil değişince güncellenen tek kalıp).
    "ATEŞ", "ŞARJ", "SİLAH", "OTO", "ELLE", "YENİDEN BAŞLA",
Muafiyetin tek tuketicisi: tools/qa/anahtar.py:286 -> if _metin_mi(v) and v not in MARKA:  (ve 297'de aynisi)
`atr(` cagrilari TR_CAGRI ile eslesmez (`\btr\(` 'atr(' icinde sinir tutmaz) -> games/night-hunt/scripts/systems/touch_controls.gd:449, games/night-hunt/scripts/ui/hud.gd:571.
OLCTUM: alti dizenin alti da night-hunt loc.gd'de de/en/es/fr'de VAR (b
```

**Neden önemli:** Bugun kusur yok, ama mekanizma korumasiz: MARKA'ya yeni bir ham etiket eklenince ham-metin denetimi susar, tr() taramasi onu zaten gormez, atr() calisma aninda sessizce HAM TURKCE dondurur. Muafiyet, karsiliginda bir dogrulama istemiyor. · güven: orta

### tools/qa/anahtar.py:308 — sifir-olcum-yesil

**İddia:** Sozlugu ayristirilamayan oyun `continue` ile SESSIZCE atlaniyor ve arac kac oyun / kac dil / kac anahtar denetledigini hic bildirmiyor. Tek ozet satiri "toplam 0 eksik anahtar" — bu cikti, hicbir oyuna bakilmadigi durumda da birebir ayni.

**Kanıt:**

```
tools/qa/anahtar.py:307-309 ->
        diller = _sozluk_diller(oyun)
        if not diller:
            continue
tools/qa/anahtar.py:344 -> print("[anahtar] toplam %d eksik anahtar" % hata)

OLCTUM (python3 -I tools/qa/anahtar.py): tum cikti iki satir -> "[anahtar] toplam 0 eksik anahtar" / EXIT=0. Kapsam bilgisi sifir.
Ayristirici de kirilgan: tools/qa/anahtar.py:47 -> m = re.match(r'^"(\w\w)": \{$', l) ve 50 -> elif l == "}," and dil:
yani loc.gd'de blok basi/sonu girintilenirse (ya da bicim degisirse) o oyunun TUM sozlugu bos kume olur ve oyun denetimden sessizce duser.
```

**Neden önemli:** "Bir kapi yesilse once KAC ADAYIN kacini olctugunu sor" kuralinin dogrudan ihlali. Bugun 8 oyunun 8'inde sozluk ayrisiyor (olctum: aurora 79 · bibo-bash 365 · bibo-dash 197 · bibo-market 1013 · bibo-tumble 490 · card-royale 540 · night-hunt 192 · okey 271 anahtar), ama bir bicim degisikligi bunu gurultusuzce sifira indirebilir ve kapi yesil kalir. · güven: yuksek

### tools/qa/anahtar.py:325 — dar-kalip

**İddia:** `tr("...")` taramasi SATIR SATIR yapiliyor; cok satirli `tr(` cagrilari hic gorulmuyor. Karsi sinamayla olctum: tek satirlik eksik anahtar yakalandi, cok satirli olan KACIRILDI. Depoda gercek bir ornek var ve iki anahtari denetim disinda.

**Kanıt:**

```
tools/qa/anahtar.py:24 -> TR_CAGRI = re.compile(r'\btr\(\s*"((?:[^"\\]|\\.)*)"')
tools/qa/anahtar.py:321-328 ->
            for i, satir in enumerate(metin.split("\n"), 1):
                ...
                for k in TR_CAGRI.findall(satir):

KARSI SINAMA (scratchpad'de yapay agac, anahtar.KOK yonlendirildi):
  tr("EKSIK_TEK_SATIR")      -> BILDIRILDI
  tr(\n\t"EKSIK_COK_SATIR")  -> BILDIRILMEDI (cikti yalnizca 2 eksik)

DEPODAKI GERCEK ORNEK — games/bibo-market/scripts/main.gd:3252-3253 ->
		get_tree().call_group("hud", "flash_merge", tr(
			"MKT_F_SEED_GROWING" if mek == "saksi" else "MKT_F
```

**Neden önemli:** Bu iki anahtar hic denetlenmiyor (bugun sansa ui.csv'de bes dilde tam; yarin eklenen bir kardesi olmayacak). Ayni kalip korlugu renk.py'de "deponun dorduncu tuzagi" diye belgelenip duzeltildi; desen taramasi kurali geregi anahtar.py'de de aranmaliydi. Ustelik bu arac release_gate.py'de KAPI (release_gate.py:807 `kod = mod.denetle()`), yani kacirma dogrudan yayina gidiyor. · güven: yuksek

### tools/qa/aspect.gd:41 — karsi-sinama-yok

**İddia:** Menu dogrulamasi `_kabuk.get("_menu")` okuyor; ama okey-classic'te `qa_play()` OkeyMenu (menu_view.gd) uzerinde ve o dugumde `_menu` alani YOK. `get()` null doner, `m is Control` false olur, nobetci asla atesleyemez — QA_NO_PLAY karsi sinamasi bile bu oyunda dusmez.

**Kanıt:**

```
tools/qa/aspect.gd:41-44 ->
	var m = _kabuk.get("_menu")
	if m is Control:
		return (m as Control).is_visible_in_tree()
	return false

games/okey-classic/scripts/ui/menu_view.gd:405 -> `func qa_play() -> void:` (ayni dosyada `_menu` tanimi yok; `grep -n "_menu" menu_view.gd` = bos)
`_menu` alani games/okey-classic/scripts/main.gd:87'de (`var _menu: OkeyMenu`) — yani BASKA dugumde.
```

**Neden önemli:** docs/KALAN_ISLER.md:7688 "aspect | her oranda HATA: menude kalindi" diyerek nobetcinin sinandigini kaydediyor; o sinama olcen oyunda gecerli, okey-classic'te yapisal olarak gecersiz. Nobetcinin ates edemedigi bir oyun, nobetcisi olmayan oyundan daha tehlikeli cunku kapali sanilir. · güven: yuksek

### tools/qa/aspect.gd:63 — yarim-kapsam

**İddia:** aspect.gd YALNIZ `application/run/main_scene` yukluyor ve sahne secici yok (shoot.gd'deki QA_SCENE esdegeri bulunmuyor). card-royale'in main_scene'i oyun secim MENUSU; 57 sahnenin 56'si (asil kart yerlesimleri) alti oranda hic olculmuyor, buna ragmen arac "card-royale ... temiz" ve "[aspect] -> TEMİZ" basiyor.

**Kanıt:**

```
tools/qa/aspect.gd:63 ->
	root.add_child(load(ProjectSettings.get_setting("application/run/main_scene")).instantiate())

games/card-royale/project.godot: run/main_scene="res://scenes/Main.tscn"
OLCTUM: games/card-royale/scenes/*.tscn = 57 dosya; `grep -rn qa_play games/card-royale/` = 0 sonuc.
aspect.gd:38-44 ->
func _menude_mi() -> bool:
	if _kabuk == null or not is_instance_valid(_kabuk):
		return false

Yani card-royale'de `_kabuk` hep null kalir, nobetci "menude degiliz" der ve menu taranir.
```

**Neden önemli:** Aracin var olus sebebi "mutlak piksel konumuyla yerlestirilmis arayuz tasiyor mu" — bu risk tam olarak 56 kart sahnesinde. Olculen sey ise tek bir menu. Menu nobetcisi de fail-open oldugu icin hata sinyali de yok: kusur "kapi yesil ama sifir sey olculdu" biciminde. · güven: yuksek

### tools/qa/aspect.py:122 — bildirilen-alana-guvenmek

**İddia:** Sonda `istenen` ve `gercek` cozunurlugu birlikte basiyor ve kendi yorumunda "ayni olmayabilir ve oyleyse bu kosum hicbir sey olcmuyor demektir" yaziyor — ama Python tarafi iki degeri HIC KARSILASTIRMIYOR. gercek != istenen olsa bile satir "temiz" yazilir ve `kotu` artmaz.

**Kanıt:**

```
tools/qa/aspect.gd:126-130 ->
		# GERÇEK görünür alan da basılır: "istenen boyut" ile "olan boyut" aynı
		# olmayabilir ve öyleyse bu koşum hiçbir şey ölçmüyor demektir.
		print("[ASPECT] %s istenen=%dx%d gercek=%dx%d kontrol=%d tasan=%d" % [...])

tools/qa/aspect.py:97 -> g = ozet.split("gercek=")[1].split()[0]
tools/qa/aspect.py:121-126 ->
            im = "temiz" if s["tasan"] == 0 else f"TAŞAN {s['tasan']}"
            print(f"  {ad:<22} istenen={w}x{h:<5} gerçek={s['gercek']:<10} kontrol={s['kontrol']:<4} {im}")
            ...
            if s["tasan"]:
                kotu += 1

`g` deg
```

**Neden önemli:** Istenen yuksekliklerin tumu (1920/2048/2208/2340/2400/2520) bu makinenin ekran yuksekliginden (2560x1664) buyuk. Pencere OS tarafindan kirpilirsa arac bildirdiginden BASKA bir orani olcer ve yine "temiz" der; yani 48 yapilandirmanin kaci gercekten o oranda kosuldu bilinmiyor. Kirpma davranisi Godot calistirilmadan dogrulanamadi, ama karsilastirmanin HIC yapilmadigi kesin. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/audio.py:12 — cagrilmayan-bayrak

**İddia:** Kunyede '4. DOGRU AILE PARCASI — calan muzik beklenen aile parcasiyla esleiyor mu (parmak izi: parcanin kendi spektral profiliyle kiyas)' yazili. Bu olcum KODDA HIC YOK. `family` alani yalnizca tabloda basiliyor.

**Kanıt:**

```
audio.py:12-13 kunye: `  4. DOĞRU AİLE PARÇASI  — çalan müzik beklenen aile parçasıyla eşleşiyor mu` / `(parmak izi: parça dosyasının kendi spektral profiliyle kıyas)`. Oysa `judge()` (audio.py:89-102) yalnizca silent_ratio, peak_db ve avg_db bakiyor; `family` degiskeni yalnizca audio.py:107 (`for project, scene, family in TARGETS`) ve audio.py:124/128 (yazdirma) yerlerinde geciyor. Dosyada 'fingerprint', 'parmak' veya spektral kiyas yapan tek bir satir yok.
```

**Neden önemli:** Dort denetimden biri belgelenmis ama hic yazilmamis. Okuyan kisi 'yanlis aile parcasi calsa yakalanir' saniyor; gercekte sessiz kalir. Kunyede yazan ile kodun yaptigi arasindaki fark tam burada. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/audio.py:40 — yarim-kapsam

**İddia:** TARGETS sekiz oyunun ALTISINI kapsiyor; night-hunt ve okey-classic hic yok. Arac buna ragmen kuresel '[ses] -> PASS' basiyor.

**Kanıt:**

```
audio.py:40-51 TARGETS listesi: card-royale (5 sahne), aurora-2048, bibo-dash, bibo-tumble, bibo-market, bibo-bash. Depoda `ls games/` → aurora-2048, bibo-bash, bibo-dash, bibo-market, bibo-tumble, card-royale, night-hunt, okey-classic. audio.py:129 `print("[ses] -> " + ("PASS" if not bad else "FAIL"))`. Kunye bu eksikligi hic anmiyor; yalnizca card-royale'in 48 sahnesi yerine aile temsilcisi secmeyi gerekcelendiriyor (satir 38-39).
```

**Neden önemli:** night-hunt'in 16 sesi var (games/night-hunt/assets/audio/, ortam yatagi `gece_ortam.ogg` dahil) ve okey-classic 371 ses sevk ediyor (release_gate.py:451 bunu yaziyor). Ikisinin de sessizlik/kirpilma/seviye denetimi hic yapilmamis ama cikti 'PASS' diyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/audio.py:65 — ortalama-seyreltir

**İddia:** Tepe olcumu MONO INDIRGEMEDEN SONRA yapiliyor. Tek kanalda kirpilan bir miks ortalamada 6 dB'ye kadar dusuk okunur ve kirpilma denetimi sessizce gecer. Bu, ses_olcum.py'de ZATEN duzeltilmis olan kardes kusurun kopyasi.

**Kanıt:**

```
audio.py:64-66 `x, sr = sf.read(str(wav))` / `if getattr(x, "ndim", 1) > 1:` / `x = x.mean(axis=1)` — sonra audio.py:77 `peak = 20.0 * math.log10(float(np.max(np.abs(x))) + 1e-9)`. Kardes arac bu hatayi yazili olarak duzeltmis: ses_olcum.py:191-195 `# ── TEPE HER KANALDA AYRI ARANIR ── / # Ilk surum mono indirgemeden olcuyordu. Yanlis: birbirinden bagimsiz iki / # kanalin ortalamasi tepeyi DUSURUR` ve ses_olcum.py:196-197 `if x.ndim > 1: return max(gercek_tepe_db(x[:, k], kat, parca) for k in range(x.shape[1]))`.
```

**Neden önemli:** ses_olcum.py:139-142 bu depodaki en sik kusuru kendi kunyesinde adlandiriyor: 'Bir deseni bir yerde duzeltip kardesini aramamak bu depodaki en sik kusur.' Desen taramasi audio.py'ye hic ugramamis; PEAK_CEILING_DB = -1.0 kapisi stereo malzemede guvenilmez. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/audio.py:111 — menuyu-olcmek

**İddia:** audio.py MENU MUZIGINI olcuyor, oynanis muzigini hic duymuyor. `capture()` oyunu normal baslatiyor, hicbir yerde `qa_play()`/`hide_menu()` cagrilmiyor; oysa oynanis muzigini BASLATAN sey tam olarak `hide_menu()`.

**Kanıt:**

```
audio.py:111 `cap = capture(project, scene, seconds, extract_frames=False)` → capture.py:79-83 `cmd = [str(GODOT), "--path", str(proj)] ... cmd += ["--write-movie", ...]` (menu kancasi YOK, shoot.gd kullanilmiyor). Oyun tarafi: games/bibo-dash/scripts/systems/game_shell.gd:363-368 `func hide_menu() -> void:` / `_menu.visible = false` / `if _menu_music:` / `_menu_music.stop()` / `get_tree().call_group("game_music", "play")`. Yani `game_music` grubu YALNIZ hide_menu'de caliyor. Menude calan tek sey game_shell.gd:114-118'de kurulan `_menu_music` ve onun `volume_db = -12.0`'i. Oyunun kendi testi d
```

**Neden önemli:** Dort bibo oyununun oynanis muzigi ses kapsamanin TAMAMEN disinda. Ustelik esikler (AVG_MIN_DB -45 … AVG_MAX_DB -8) kasitli olarak -12 dB kisilmis menu parcasina uygulaniyor, yani hem yanlis sey olculuyor hem yanlis esikle. Kunyedeki '2. MUZIK SUREKLI MI (dongu kopmasi)' ve '4. DOGRU AILE PARCASI' iddialari menu parcasi hakkinda konusuyor. · güven: yuksek

### tools/qa/bicim.py:132 — yazilmis-ama-hic-cagrilmamis

**İddia:** `kacis_denetle()` ve `_kacis_sayisi()` depoda HICBIR YERDEN cagrilmiyor. Kunyesi gercek bir cihaz kusurunu (Blackjack ekraninda `\nGEBER:`) anlatiyor ve '%d/%s denetimi bunu goremez' diyor — yani 'asil olcum budur' denilen sonda olu kod.

**Kanıt:**

```
bicim.py:101 `return 1 if hata else 0` → `denetle()` icinde ne `kacis_denetle` ne `_kacis_sayisi` geciyor. bicim.py:105 `sys.exit(denetle())` dosyanin giris noktasi; 108-139 arasindaki kacis blogu ondan SONRA tanimli.
Depo taramasi: `grep -rn 'kacis_denetle\|_kacis_sayisi' tools games` → yalnizca bicim.py:127, 132, 133 (tanimlar). Sifir cagri.
Kapi da yalnizca `denetle()`yi cagiriyor — release_gate.py:839-841 → `with contextlib.redirect_stdout(tampon): kod = mod.denetle()`.
```

**Neden önemli:** release_gate.py:825-826 'Kapida olmayan denetim unutulur; bu yuzden buraya baglandi' diyor — baglanan yarim. Cift ters bolu kusuru UC dilde (de/es/fr) cihazda gorunmustu, Ingilizce dogruydu; tek dile bakan goz kacirir. Bugun ayni kusur geri konsa ne bicim.py ne kapi ses cikarir. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/cizim.py:40 — sifir-olcum-yesil

**İddia:** night-hunt 3B listesinde ama SAF 2B bir oyun; cizim.py onda sıfır yüzey ölçüp 'TAMAM' basıyor. Dışlama gerekçesi kendi kardeş aracıyla çelişiyor.

**Kanıt:**

```
cizim.py:38-40:
	# 2B oyunlar (okey-classic, card-royale, aurora-2048) bu ölçümün dışında:
	# `MeshInstance3D` kullanmıyorlar, kümeleme onlarda anlamsız.
	OYUNLAR = ["bibo-bash", "bibo-dash", "bibo-market", "bibo-tumble", "night-hunt"]
Ama figureground.gd:103-104 şöyle diyor: 'Sekiz oyunun DÖRDÜ saf 2B (aurora-2048, card-royale, night-hunt, okey-classic)'. Doğrulandı: `grep -rl Camera3D games/night-hunt/scenes games/night-hunt/scripts` → sonuç yok; `grep -rl MeshInstance3D games/night-hunt/` → yalnız addons/umuty_engine/scripts/{surface_kit,fx_library,varyant}.gd, yani dışlanan üç oyunun sahip
```

**Neden önemli:** Sıfır aday incelenmiş bir koşu, mükemmel bir koşudan ayırt edilemiyor — kusur ailesinin 2 numaralı biçimi. Ayrıca iki araç aynı sekiz oyunun 3B/2B bölünmesi konusunda birbirine zıt şey söylüyor; hangisinin doğru olduğu çıktıdan anlaşılmıyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/cizim.gd:51 — menuyu-olcmek

**İddia:** cizim.gd `qa_play()`i çağırıp DOĞRULAMIYOR; nöbetçisi `get_tree().paused` ve bu sinyal yapısal olarak ölü — `qa_play()` ilk işi olarak `paused = false` yapıyor, menü de zaten çoğu oyunda ağacı duraklatmıyor.

**Kanıt:**

```
cizim.gd:46-61:
		if _f == 10:
			for n in root.find_children("*", "Node", true, false):
				if n.has_method("qa_play"):
					n.call("qa_play")
					break
		if _f == 149:
			if root.get_tree().paused:
				print("[CIZIM] GECERSIZ: agac duraklatilmis — menude takilmis")
Oysa games/bibo-market/scripts/systems/game_shell.gd:53-55:
	func qa_play() -> void:
		get_tree().paused = false
		hide_menu()
ve show_menu() (game_shell.gd:286): `get_tree().paused = bool(_cfg.get("pause_on_menu", false))`. `pause_on_menu` depoda YALNIZ bibo-bash'te açık (games/bibo-bash/scripts/main.gd:103); dash/market/tumble 
```

**Neden önemli:** cizim.py'nin tüm teşhisi (attribution, küme listesi, guvenli_kazanc) menüdeki kare üzerinden üretilebilir ve çıktı hatasız görünür. Araç bütçenin NEREDE tükendiğini söylemek için var; yanlış sahnede ölçerse MultiMesh kararları yanlış kümeye verilir — ki bu depoda tam olarak bir kez 498→404 kazanıp figür/zemin'i 5/16'dan 16/16'ya bozmuştu. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/cizim.py:90 — sessiz-yutma

**İddia:** Sondanın 'sayılmayan sınıf' ve attribution satırlarını Python koşucusu HİÇ BASMIYOR. Sondanın en pahalı dersi ('Sayılmayan şey yok sayılmaz — SINIFIYLA raporlanır') çıktıya ulaşmıyor.

**Kanıt:**

```
cizim.gd:348-349 şunu basıyor:
		for sf in atlanan.keys():
			print("[CIZIM] sayilmayan sinif=%s adet=%d" % [String(sf), int(atlanan[sf])])
ve 124-131'de `attribution hepsi=... yalniz3b=... omni=...`, `golgesiz=%d`, `meshsiz=%d gizlenen_mesh=%d`. cizim.py:90-116 ise yalnız şu beş kalıbı seçip basıyor: `startswith("[CIZIM] motor=")`, `"guvenli_kazanc=" in s`, `"golgesiz_yapilabilir=" in s`, `"golge_cizdiren=" in s` ve `" kume " in s`. 'sayilmayan sinif=', 'attribution', 'golgesiz=' ve 'meshsiz=' satırları hiçbir süzgece uymuyor ve sessizce atılıyor (dosyada başka print yok).
```

**Neden önemli:** cizim.gd:311-317 bu satırların neden var olduğunu anlatıyor: Label3D/Sprite3D/GPUParticles3D sayıma girmediğinde 443 çağrı ile 244 yüzey arasındaki 199 fark DÖRT ayrı yanlış hipoteze yol açmış. Koşucu o satırı yutunca araç yine aynı körlüğe dönüyor — ölçüm yapılıyor, okuyana ulaşmıyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/denge.py:107 — sessiz-yutma + sifir-olcum-yesil

**İddia:** main.gd bulunamazsa ya da sabit adları tutmazsa araç TEK uyarı vermeden tüm sabitleri varsayılana düşürüp UYDURMA bir oyun için makul görünen tam bir kapı tablosu üretiyor. Künyenin 'SABİTLER OYUNDAN OKUNUR / oyun değişince araç kendiliğinden güncel kalır' iddiası yalnız bibo-market için doğru.

**Kanıt:**

```
Kod: `t = ana.read_text(encoding="utf-8") if ana.exists() else ""` (107) ve `e = eko.read_text(...) if eko.exists() else ""` (108); `_sabit()` (99-101) `return float(m.group(1)) if m else vars`. Ölçtüm (saf Python, Godot yok):
  card-royale            main.gd var mi=False -> hucre=25 zincir=10 gen=6 saksi=3 jen=3 arz=47
  bibo-dash              main.gd var mi=True  -> hucre=25 zincir=10 gen=6 saksi=3 jen=3 arz=47
  hic-boyle-oyun-yok     main.gd var mi=False -> hucre=25 zincir=10 gen=6 saksi=3 jen=3 arz=47
Var olmayan oyun için üretilen tablo: maks_secenek=3.33 sifir_acilis=0.0 tikanma=0.0 odu
```

**Neden önemli:** `--oyun` ile bibo-market dışında herhangi bir şey verildiğinde araç oyunu değil 25 hücreli/10 kademeli hayalî bir tahtayı ölçüyor ve bunu söylemiyor. Bir kapı 'yeşil' derken KAÇ sabitin gerçekten okunduğu hiçbir yerde yazmıyor — tam olarak '✓ ama sıfır şey ölçüldü' deseni. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/denge.py:192 — yazilmis-ama-hic-cagrilmamis-parametre + sinira-yapismis-olcum

**İddia:** `baslangic_doluluk` hiçbir çağrı yerinden geçilmiyor; depoda yalnız kendi tanımında ve kendi kullanımında geçiyor, yani sonsuza kadar 0,6. Oysa `sifir_acilis` kapısının (eşik ≤ 0,0 — tek oturum bile bozarsa FAIL) sonucunu belirleyen asıl parametre bu. 0,6 tohumlamada kapı her makul yapılandırmada 0/400 veriyor, yani tasarımı değil tohumlama sabitini onaylıyor. Ayrıca satır 96'daki `BILGI` sabiti tanımlanıp hiç okunmuyor.

**Kanıt:**

```
`grep -rn baslangic_doluluk tools/ games/ docs/` yalnız iki satır buluyor: denge.py:192 (`baslangic_doluluk: float = 0.6`) ve denge.py:223 (`for _ in range(int(kullanilir * baslangic_doluluk)):`). `kos()` satır 424-425 ve 442-446'daki iki çağrı da bu argümanı geçmiyor; CLI'de karşılığı yok. `grep -rn '\bBILGI\b' tools/` yalnız denge.py:96'yı buluyor: `BILGI = ("ort_secenek", "secim_ani", "sabirli_ort", "sabirli_maks")`. Süpürme ölçtüm (her satırda 400 oturum):
  boy=10 aktif= 3 hucre=49 -> sifir_acilis=0/400
  boy=10 aktif= 5 hucre=49 -> sifir_acilis=0/400
  boy=20 aktif=10 hucre=49 -> sifir_a
```

**Neden önemli:** 'Geri dönen oyuncu hemen oynayabiliyor mu' kapısı pratikte hep yeşil: tohumlama oranı 0,6'da 26 eşya 27 kutuya dağıtıldığı için çift bulunmaması neredeyse imkânsız. Ölçülen şey tasarım değil, erişilemez bir sabit. Kapının bir şey ölçtüğünü KANITLAYAN karşı sınama da yok — kusuru geri koyup aracın düştüğü görülmemiş. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/denge.py:259 — kunye-duzeltildi-kod-duzeltilmedi

**İddia:** Satır 115-119'daki künye notu 'JENERATÖRLER VERİDEN SAYILIR, SABİT YAZILMAZ — önceki sürüm 3 yazıyordu, bölge başına jeneratör 5'e çıkınca arzı yanlış hesaplardı' diyor. Ama benzetimdeki jeneratör ÖRNEĞİ ve aktif zincir sayısı hâlâ sabit 3'te kilitli: `--zincir-aktif` varsayılanı 3 ve `min()` veriden gelen 5'i kırpıyor.

**Kanıt:**

```
Satır 259: `jen_sayi = max(min(aktif_zincir, int(s.get("jeneratör", 3))), 1)`; satır 480: `ap.add_argument("--zincir-aktif", type=int, default=3, help="aynı anda aktif zincir (bölge başına jeneratör)")` — yardım metni değerin bölge başına jeneratör sayısı olmasını söylüyor, veri 5 diyor, varsayılan 3. jeneratorler.json: bölge 0 = 5 jeneratör (sandik 2 · saksi 2 · firin 1). Ölçtüm (2000 oturum, bibo-market gerçek sabitleri):
  zincir_aktif=3 -> tavan_ani=0.459  bitis_doluluk=0.277
  zincir_aktif=5 -> tavan_ani=0.040  bitis_doluluk=0.422
EŞİK tavan_ani ≤ 0.10: 3 zincirde ✗ FAIL, 5 zincirde ✓ PAS
```

**Neden önemli:** Tek bir sabit CLI varsayılanı 'sıkışma' ölçütünü %45,9 ile %4,0 arasında, yani eşiğin on katı aralıkta oynatıyor. Şu anki hâliyle araç gerçekte olmayan bir sıkışma bildiriyor (yanlış kırmızı) ve tersi yönde de aynı kadar hatalı olabilir. Oyun verisi değişince araç kendiliğinden güncel KALMIYOR. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/denge.py:424 — yarim-kapsam + yanlis-yesil

**İddia:** Kapıya giren tüm ölçütler (maks_secenek, sifir_acilis, tikanma, bitis_doluluk, tavan_ani) siparişin HİÇ OLMADIĞI bir tahtada ölçülüyor. Sipariş, oyunun ana eşya TÜKETİCİSİ ve aracın kendisi `MUSTERI_SABRI := 300`ü oyundan okuyor — ama o değeri yalnız `karar_yayilimi` kolunda kullanıyor.

**Kanıt:**

```
Satır 424-425 (asıl ölçüm): `gruplar[sabir].append(oturum(s, (i % 30) + 1, aktif_zincir, sabir, rng, m1=m1))` — `siparis_sabri` geçilmiyor, yani `oturum()` içindeki varsayılan 0 kalıyor ve satır 243 `siparisler = [...] if siparis_sabri > 0 else []` boş liste üretiyor. Satır 442-446 (yalnız yayılım kolu) ise `siparis_sabri=int(s["siparis_sabri"])` geçiyor. Ölçtüm (2000 oturum × 3 tohum, tek değişken siparis_sabri):
  tohum=20260927 siparis=  0: bitis_doluluk=0.2795 OK   | siparis=300: bitis_doluluk=0.2303 FAIL
  tohum=11111    siparis=  0: bitis_doluluk=0.2812 OK   | siparis=300: bitis_doluluk=
```

**Neden önemli:** 'Çoraklık' kapısının yeşili modelin eksikliğinden geliyor: oyunun gerçek tüketicisini açınca üç tohumda da eşiğin ALTINA düşüyor. Yani kapı tasarımı değil, benzetimin oyunun yarısını atlamasını onaylıyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/denge.py:495 — kunye-duzeltildi-kod-duzeltilmedi + tahmin-uygulamadan-gevsek

**İddia:** `--arz-carpan` arzın yalnız dörtte birini ölçekliyor: zamanlı yenileme kanalı (arzın %74,5'i) hiç çarpılmıyor. Dolayısıyla künyenin 'arz ×1→×20 — hiçbiri değiştirmiyor' sonucu — 'ortalama eşzamanlı seçenek'in bağlayıcı ölçüt olmaktan ÇIKARILMASININ gerekçesi — hiç yapılmamış bir denemeye dayanıyor.

**Kanıt:**

```
Satır 495-500: `s["gen_taban"] = int(s["gen_taban"] * a.arz_carpan)` / `s["saksi"] = ...` / `s["enerji_max"] = ...` — `gen_regen` ve `saksi_regen` yok. `arz()` (166-187) dört kanal topluyor; ölçtüm (bibo-market gerçek sabitleri):
  kapasite=144  yenileme=480  enerjiyle=20  TOPLAM=644  (yenileme toplamın %74,5'i)
  carpan x0.5  -> arz  562  gercek x0.87
  carpan x2.0  -> arz  808  gercek x1.25
  carpan x5.0  -> arz 1300  gercek x2.02
  carpan x20.0 -> arz 3760  gercek x5.84
Ayrıca satır 496-497'deki künye notu yalnız saksının atlandığını 'düzelttim' diyor; asıl eksik kanalı hiç anmıyor.
```

**Neden önemli:** Bir tasarım denemesinin ×20 dediği yerde motor ×5,84 uyguluyor ve ×0,5 dediği yerde ×0,87. 'Arzı değiştirmek sonucu değiştirmiyor' çıkarımı bu yüzden kanıtlanmış değil — ve o çıkarım bir KAPI ÖLÇÜTÜNÜ bağlayıcılıktan düşürmek için kullanılmış. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/denge_bb.gd:49 — menu-dogrulamasinda-delik

**İddia:** Bu oturumda eklenen menü doğrulamasının açık bir deliği var: kabuk düğümü bulunamazsa `_menude_mi()` FALSE döndürüyor, yani 'kabuğu hiç bulamadım' ile 'menüde değilim' aynı cevabı veriyor ve sonda `_basladi = true` diyerek ölçmeye başlıyor.

**Kanıt:**

```
Satır 48-54: `func _menude_mi() -> bool:` / `if _kabuk == null or not is_instance_valid(_kabuk):` / `return false`. Satır 144-150: `for n in root.find_children("*", "Node", true, false): if n.has_method("qa_play"): _kabuk = n; … break` — döngü hiç eşleşmezse `_kabuk` null kalır. Satır 151-159: `if _menude_mi(): … return false` / `_basladi = true`. Yani `qa_play` metodu yeniden adlandırılır ya da kabuk o karede ağaçta olmazsa doğrulama sessizce 'menüde değil' der. Künye satır 139-142 bu riski kendisi anlatıyor: 'ÇAĞIRMAK YETMEZ, SONUCU DOĞRULANIR … menüde geçen saniyeler "oyuncu hiçbir şey yapm
```

**Neden önemli:** Doğrulamanın kendisi 'kanıt yok' hâlini 'kanıt var' sayıyor. `_kabuk == null` durumu açık bir HATA olmalı (quit(1)) — yoksa nöbetçi kendi kör noktasını yeşile boyuyor. Aynı desen diğer üç düzeltilmiş sondada da aranmalı (aspect.gd, gorunurluk.gd, figureground.gd). · güven: orta

### /Volumes/ZA/Umuty/tools/qa/denge_bb.gd:155 — sessiz-yutma (etiket uyusmazligi)

**İddia:** Sonda menüde kalırsa hata satırını `[DENGE]` etiketiyle basıyor, ama Python ayrıştırıcısı yalnız `[DENGE_BB]` ile başlayan satırı tanıyor. Menüde kalma (`quit(1)`) bu yüzden ayırt edilemez bir `None`'a dönüşüyor ve bir üstteki bulgudaki sessiz KONTROL geçişi yoluna besleniyor.

**Kanıt:**

```
denge_bb.gd satır 155: `print("[DENGE] HATA: menude kalindi — oynanis baslamadi")` ardından `quit(1)`. denge_bb.py satır 65: `if s.strip().startswith("[DENGE_BB]"):` — `[DENGE]` ile başlayan satır bu testi geçmez (`[DENGE] ` ≠ `[DENGE_BB]`), satır 70 `return None`. Python `r.returncode`a hiç bakmıyor (satır 55-62).
```

**Neden önemli:** Sondanın tek açık arıza sinyali raporlama zincirinde kayboluyor. Menü yalnız `hava` koşusunda tutarsa araç 'PASS' diyor; menü hepsinde tutarsa 'ÖLÇÜLEMEDİ' diyor ama SEBEBİ asla yazmıyor, yani menü kusuru zaman aşımından ayırt edilemiyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/denge_bb.py:108 — sinira-yapismis / vacuous-olcut

**İddia:** 'Politika içi gürültü' ölçütü sabit tohumlu koşuların tekrarından kuruluyor: sonda `seed(424242)` ile başlıyor, Python aynı ortamla iki kez koşuyor (varsayılan `tekrar = 2`). Dolayısıyla `gurultu` örnekleme gürültüsünü değil yalnız motor belirsizliğini ölçüyor ve `fark <= gurultu` ölçütü neredeyse hiç tetiklenemiyor.

**Kanıt:**

```
denge_bb.gd satır 64: `seed(424242)` — tohum ortamdan gelmiyor, her koşuda aynı. denge_bb.py satır 50-56: `env = dict(os.environ, HOME=kum, BB_POL=pol)` — tekrar numarası env'e girmiyor, iki koşu birebir aynı girdiyle çalışıyor. Satır 75: `tekrar = 2`. Satır 108-109: `gurultu = max((max(int(x["skor"]) for x in veri[p]) - min(int(x["skor"]) for x in veri[p])) for p in ozet if veri[p])` — iki özdeş koşunun aralığı. Satır 121: `if fark <= gurultu:`. Karşılaştırma: denge_tb.py künyesi gürültünün ancak gerçek bir değişkenlikle anlam kazandığını söylüyor ('★ ÖLÇÜM UYARISI — BU OYUN DETERMİNİSTİK DEĞ
```

**Neden önemli:** Dört geçme ölçütünden biri yapısı gereği boş. Künye 'gürültü — politikalar arası fark, politika içi gürültüden büyük mü' diye dördüncü bir güvence veriyor; o güvence sabit tohum altında bedava geliyor. İki örnekle aralık hesaplamak ayrıca istatistik olarak da gürültü tahmini sayılmaz. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/denge_bb.py:114 — sifir-olcum-yesil (nobetcinin kendisi kayboluyor)

**İddia:** Aracın tüm varlık sebebi olan `hava` KONTROL politikası ölçülemezse (zaman aşımı, çökme, menüde kalma) kontrol ölçütü SESSİZCE geçiyor: `ozet.get("hava", 0.0)` sıfır döndüğü için 'oynamayan bot en iyinin %0'ini alıyor' sayılıyor ve araç '✓ oynamayan bot geride kalıyor / PASS' basıyor.

**Kanıt:**

```
Satır 85-88: `if d is None: print(f"  {pol:>8} #{i + 1}: ÖLÇÜLEMEDİ"); continue` → `veri["hava"]` boş kalır. Satır 96-102: `r = veri[pol]; if not r: continue` → `ozet`te "hava" yok. Satır 104-105: `gercek = {k: v for k, v in ozet.items() if k in GERCEK}` / `if len(gercek) < 2` — kontrol hiç şart değil, yalnız 3 gerçek politikadan 2'si yeter. Satır 114: `kontrol = ozet.get("hava", 0.0) / max(sirali[0][1], 1e-9)` → 0.0. Satır 127: `if kontrol > ESIK_KONTROL:` → 0.0 > 0.75 yanlış. Satır 130: `for x in veri.get("hava", []):` → boş döngü. Satır 136-140: `if not kusur: print("  ✓ ... oynamayan bot g
```

**Neden önemli:** Künye diyor: '★ `hava` SIFIR HİPOTEZİDİR … Kontrol politikası olmasaydı bu görülmezdi; üç "gerçek" politika birbirine yakın çıkar, kapı yeşil yanardı.' Kontrolün KAYBOLMASI tam o duruma geri döndürüyor — ve ilk ölçümde kontrol en iyinin %96,6'sını alıyordu, yani bu sessiz geçişin bedeli bilinen bir kusuru kaçırmak. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/denge_nh.py:112 — cozunurlugu-esigin-altinda-olcum

**İddia:** Yayılım ve baskınlık, küçük bir TAMSAYININ ortancası olan `dalga` üzerinden hesaplanıyor. Ortanca tamsayı olduğu için %20'lik yayılım eşiği sürekli bir yayılma ölçüsü değil, 'beş politika birebir aynı dalgada mı' ikili sorusuna dönüşüyor. Politikaya gerçekten duyarlı olan `oldurme` ve `skor` ölçülüyor ama hiçbir ölçütte KULLANILMIYOR.

**Kanıt:**

```
Satır 109-112: `dalga = statistics.median(int(x["dalga"]) for x in r)` / `old = statistics.median(int(x["oldurme"]) for x in r)` / `ozet[pol] = dalga` — `old` yalnız satır 114'te basılıyor, bir daha hiç okunmuyor. Satır 121-122: `yayilim = 100.0 * (en_iyi[1] - en_kotu[1]) / max(en_iyi[1], 1e-9)` ve `baskinlik = en_iyi[1] / max(sirali[1][1], 1e-9)`. Tek tohumlu koşuda (`--tohum` yoksa tn=3, tek sayı) ortanca tam tamsayıdır, dolayısıyla yayilim ∈ {0, 100/B, 200/B, …}. En iyi dalga B=4 için olası değerler %0, %25, %50, %75 — ESIK_YAYILIM=20 ile tek ayrım '0 mı değil mi'. B≥6 olsa bir dalgalık far
```

**Neden önemli:** Araç 'yayılım %X' diye ondalıklı bir sayı basarak sürekli bir ölçüm izlenimi veriyor; gerçekte basamaklı bir eşik fonksiyonu. Uzuv nişanının gerçekten karar olup olmadığı iddiası — night-hunt'ın rakipten üstünlük iddiasının tamamı — bu çözünürlükte sınanamaz; elindeki sürekli sinyali (öldürme, skor) atıyor. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/denge_tb.gd:55 — kunye-iddiasi-kodun-yaptigindan-fazla

**İddia:** Künye 'Gecikme aynı tohumla üretildiği için üç politika da AYNI hata dizisini yaşar; değişen tek şey cesaretin nereye gittiğidir' diyor. Bu ilk taklanın ardından yanlış: takla düşey hızı değiştirdiği için yörünge ayrışır, `need` farklı karelerde doğar ve `_rng` dizisi politikalara farklı noktalarda dağıtılır.

**Kanıt:**

```
Sonda satır 76-77: `seed(778899)` / `_rng.seed = 778899      # hata dizisi politikadan BAĞIMSIZ olmalı`. Gecikme yalnız `need` doğduğunda çekiliyor (satır 152-156): `if need:` / `if _bekle < 0:` / `_bekle = _rng.randi_range(0, TEPKI_GECIKME)`. Oyun tarafı games/bibo-tumble/scripts/entities/player_tumble.gd:377: `velocity.y = maxf(velocity.y, 0.0) + jump_velocity * 0.42` — `_try_flip()` içinde, yani takla atan politika havada daha uzun kalır, farklı x'te iner, `_ground_at(px + 1.6)`/`crates_x` koşulları farklı karelerde tetiklenir. `gosteris` ilk taklayı attığı andan sonra üç politikanın `_rng`
```

**Neden önemli:** Aracın karşılaştırma geçerliliği 'tek değişken cesaret tahsisi' varsayımına dayanıyor. Varsayım kırıldığında politikalar arası fark, hata dizisi farkını da içeriyor — ve bu oyun künyenin kendi dediği gibi kaotik (aynı tohum, üç koşu: düşüş 16/14/7). %8'lik yayılım eşiği bu karışmış farkın üstünde yorumlanıyor. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/denge_tb.gd:79 — olculen-yol-oyuncunun-yolu-degil

**İddia:** Sonda ana sahneyi proje ayarından değil sabit yoldan yüklüyor ve kabuğun `qa_play()` çıkış kapısını hiç kullanmıyor; durumu elle `run`a çekiyor. Menü doğrulaması (bu oturumda dört sondaya eklenen şey) burada hiç yok, ayrıca `on_play` geri çağrısı atlandığı için ölçülen giriş yolu oyuncunun yolundan farklı.

**Kanıt:**

```
denge_tb.gd satır 79: `_m = load("res://scenes/Main.tscn").instantiate()` (diğer sondalar `ProjectSettings.get_setting("application/run/main_scene")` kullanıyor — krş. denge_bb.gd:66, denge_nh.gd:52). Satır 85-87: `_m._load_course(i)` / `_m.state = "run"` / `_m.player.running = true`. Dosyada `qa_play` ya da `_menu` geçmiyor. Oyun tarafında kabuk VAR ve çıkış kapısı VAR: games/bibo-tumble/scripts/main.gd:372 `_shell = GameShell.attach(self, {...})` ve games/bibo-tumble/scripts/systems/game_shell.gd:53-59 `func qa_play() -> void:` / `get_tree().paused = false` / `hide_menu()` / `var cb := _cfg.
```

**Neden önemli:** Aynı depoda bu tam senaryo ölçülmüş: denge_bb.gd:128-137 künyesi 'pause_on_menu bibo-bash'te açık, oyun kabuk menüsüyle açılıyor ve ağaç duraklı başlıyor … menüyü geçmeyen her uzun ölçüm DURMUŞ bir oyunu ölçer ve bunu söylemez' diyor. denge_tb bu desenin tarama dışında kalmış kopyası: korumasız ve ayrıca oyuncunun hiç geçmediği bir giriş yolunu ölçüyor. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/denge_tb.gd:128 — bildirilen-alana-guvenmek

**İddia:** `takla` ve `kurtaris` sayaçları sondanın yaptığı ÇAĞRI sayısını sayıyor, oyunun kabul ettiği eylem sayısını değil. Oyun her ikisini de reddedebiliyor (`_flipping` kilidi 0,55 sn, `bravado <= 0`, `_dead/_done`), üstelik `time_scale = 3` altında her fizik karesinde çağrı yapılıyor.

**Kanıt:**

```
Sonda `_cesaret()` her fizik karesinde çağrılıyor (satır 158 `_cesaret(p)`); satır 126-128: `elif not p.is_on_floor():` / `p.flip_pressed()` / `_takla += 1` — dönüş değeri yok, kabul edildi mi diye bakılmıyor. Oyun tarafı games/bibo-tumble/scripts/entities/player_tumble.gd:369-371 `func _try_flip() -> void:` / `if _flipping or bravado <= 0 or _done or _dead:` / `return` ve satır 374 `_flip_t = 0.55`. Yani bir kabul edilen takla başına 60 Hz'de ~33 kare boyunca çağrı reddediliyor, ama `_takla` her birinde artıyor. `_save()` (382-387) de `bravado <= 0` ve `_dead/_done` durumlarında sessizce dönü
```

**Neden önemli:** Künye bu iki sayıyı 'cesaret kaynağı gerçekten sınandı mı' kararında KANIT olarak kullanıyor ('koruma 12/12 bitirdi ve 0 düşüş aldı: kurtarış hiç tetiklenmedi, yani cesaret kaynağı hiç sınanmadı'). Şişmiş sayaç bu kararı tersine çevirebilir: `kurtaris=40` gerçekte 2 kurtarış olabilir. Oyun `bravado_spent` sinyalini yayıyor — gerçek sayıyı okumak için hazır bir kanal var, kullanılmıyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/denge_tb.gd:216 — bildirilen-alana-guvenmek + sabit-yazilmis-esik

**İddia:** Kapının yargıladığı TEK sayı olan `sov`, sondada yeniden yazılmış bir formül ve madalya eşikleri 12,0/16,0 saniyeye SABİT yazılmış. Oyun madalyayı parkur başına `gold_t`/`silver_t` ile veriyor ve sondanın koştuğu 12 parkurda bu değerler 10,6–17,9 (altın) ve 14,3–24,1 (gümüş) arasında. Künye 'ŞOV PUANI: oyuncunun sonuç kartında GÖRDÜĞÜ sayı' diyor; değil.

**Kanıt:**

```
Sonda satır 216-217: `var m: int = 98 if float(r["t"]) <= 12.0 else (85 if float(r["t"]) <= 16.0 else 70)` / `sov += maxi(m - int(r["f"]) * 5, 35) + mini(int(r["stil"]) / 60, 25)`. Oyun: games/bibo-tumble/scripts/main.gd:783-788 `func medal_for(t: float)` → `if t <= gold_t: return "ALTIN"` / `if t <= silver_t: return "GÜMÜŞ"`; main.gd:1778 `var crowd: int = int({"ALTIN": 98, "GÜMÜŞ": 85, "BRONZ": 70}.get(medal, 60)) - fails * 5`; main.gd:447-448 `gold_t = float(def["gold"]) / silver_t = float(def["silver"])`. parkurlar.json, sondanın parkurları (PARKUR_BAS=120, ADIM=16, SAYI=12):
  #120 gold=1
```

**Neden önemli:** Parkur #184'te 17,5 sn'lik bir koşu oyunda ALTIN (98), sondada 70 — 28 puan hata. Parkur #216'da 11,5 sn oyunda GÜMÜŞ (85), sondada 98 — +13 puan. Parkur başına 13-28 puanlık hata, eşiği %8 yayılım (toplam ~1000 puan üzerinde ~80 puan) olan bir kapıyı tamamen boğar. Üstelik `gold_t`/`silver_t` sondanın zaten okuduğu düğümde (`_m`) açık `var` olarak duruyor — okumak yerine sabit yazılmış. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/donma.py:15 — kunye-kod-farki

**İddia:** Kunye sert duvar saatinin `alarm` ile kuruldugunu soyluyor; kodda `alarm` (ve `signal` modulu) hic yok — tek mekanizma `subprocess.run(timeout=...)`.

**Kanıt:**

```
donma.py:15-18 (kunye)
    ★ KAPI KENDISI DE DONAMAZ. Her oyun sert bir duvar saati siniriyla kosar
      (`alarm`); sure dolarsa surec oldurulur ve o oyun "YANIT YOK" sayilir —

Gercek mekanizma donma.py:56-61
        r = subprocess.run(
            [str(GODOT), "--path", str(proj), "-s", "res://_qa_donma.gd"],
            capture_output=True, text=True, timeout=DUVAR_SN, env=env)
    except subprocess.TimeoutExpired:
        return None, f"YANIT YOK — {DUVAR_SN} sn icinde cikmadi"

`grep -n "alarm\|signal" tools/qa/donma.py` -> yalnizca iki yorum satiri (15 ve 55); kod yok.
```

**Neden önemli:** Kunye ile kodun ayristigi yerler bu depoda tekrar eden bir sinif. Pratik sonucu: `subprocess.run` yalnizca DOGRUDAN cocugu oldurur; Godot'un torun sureci kalirsa kunyenin vaat ettigi "bekleyen bir kabuk birakilmaz" garantisi kodda yok. · güven: dusuk

### /Volumes/ZA/Umuty/tools/qa/donma.py:101 — menuyu-olcmek

**İddia:** Donma kapisinin menu testi `dur == n` (olcum penceresinin TAMAMI duraklı). bibo-dash ve bibo-tumble menude agaci duraklatmadigi icin bu kosul menude bile saglanmaz; ucunun de (duraklı / fizik / bos ekran) menu halinde gectigi gosterilebilir.

**Kanıt:**

```
donma.py:99-106
        if dur == n:
            sorun.append("agac olcum boyunca DURAKLI")
        if fizik <= 0:
            sorun.append("fizik hic ilerlemedi")
        if bos == n:
            sorun.append("hic cizim yok — ekran bos")

Menude duraklatma kosullu (games/bibo-dash/scripts/systems/game_shell.gd:296):
	get_tree().paused = bool(_cfg.get("pause_on_menu", false))
ve bibo-dash/bibo-tumble bu anahtari hic gecmiyor (games/bibo-dash/scripts/main.gd:842, games/bibo-tumble/scripts/main.gd:372 — attach sozlugunde yok). Dolayisiyla menude dur=0.
Agac duraklı olmadigi icin fizik kareleri i
```

**Neden önemli:** donma.py'nin kunyesi (satir 8-13) "bibo-bash kabuk menusuyle duraklı aciliyordu" vakasini anlatiyor — fakat yakalama yontemi AGACIN DURAKLI OLMASINA bagli, oysa menu-duraklatma oyun basina kapatilabilir bir ayar. Duraklatmayan iki oyunda kapi menuyu "ilerliyor" sayar. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/donma.py:94 — yazilmis-ama-hic-cagrilmamis-bayrak

**İddia:** Sonda `kabuk=<true/false>` (qa_play bulundu mu) alanini basiyor; donma.py bu alani HIC OKUMUYOR. Boylece "oyun hic baslatilmadi" bilgisi uretiliyor ve atiliyor. card-royale'de qa_play HIC YOK: donma.py oyun katalogu ekranini olcup yesil veriyor.

**Kanıt:**

```
donma.gd:92-94
	print("[DONMA] kabuk=%s duraklı=%d/%d fizik_ilerleme=%d dugum_sabit=%d/%d cizim_sifir=%d/%d dugum=%d"
		% [str(_basladi), _duraklı_ornek, _ornek_sayisi, fizik_fark, ...])

donma.py:94-97 — okunan tum alanlar:
        dur, n = _oran(d.get("duraklı", "0/1"))
        sabit, _ = _oran(d.get("dugum_sabit", "0/1"))
        bos, _ = _oran(d.get("cizim_sifir", "0/1"))
        fizik = int(d.get("fizik_ilerleme", "0"))
`kabuk` dosyanin hicbir yerinde gecmiyor (grep: yalniz donma.gd'de).

card-royale'de kanca yok: `grep -rn qa_play --include=*.gd games/` sonucunda card-royale hic cikmiyor
```

**Neden önemli:** Gorevdeki 1. ve 4. desenin birlesimi: sonda dogru sinyali uretiyor, kosucu onu kullanmadigi icin donma kapisi sekiz oyundan en az birinde oyunun KENDISINE hic bakmiyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/figureground.py:379 — dar-kalip

**İddia:** Havuzlu yolda kapsam oranının PAYDASI farklı koşuların sayılarından karıştırılıyor: `aday` ve `atlanan_kucuk` ayrı ayrı MAX alınıp birbirinden çıkarılıyor, PAY ise tüm durakların BİRLEŞİMİ. Kapsam %100'ü aşabilir, dolayısıyla KAPSAM_ESIK kapısı tam da onun için yazıldığı iki oyunda etkisizleşir.

**Kanıt:**

```
figureground.py:264-267 (durak döngüsü, her biri ayrı Godot koşusu):
	        aday = max(aday, int(s.get("aday", 0)))
	        atlanan_kucuk = max(atlanan_kucuk, int(s.get("atlanan_kucuk", 0)))
ve satır 272-276 PAY'ı birleştiriyor: `havuz[ad] = f` (ada göre birleşim, en kötü kontrast). Sonra main'de satır 379-381:
	        kucuk = int(s.get("atlanan_kucuk", 0))
	        aday = max(0, aday - kucuk)
Kapsam satır 481: `kapsam = len(f) / max(1, aday)`. `atlanan_kucuk` duraktan durağa DEĞİŞİR (figür ekran boyu kamera konumuna bağlı); aracın kendi künyesi bibo-dash için '81 adayın yarısı 6 pikselden
```

**Neden önemli:** KAPSAM_ESIK = 0.50 kapısı (satır 480-496) bu depoda 'ölçülmeyen figür geçti sayılamaz' kuralını uygulayan tek yer ve TARAMA yalnız iki oyun içeriyor: bibo-dash (%14) ve bibo-tumble (%25) — yani kapsamı en kötü olan ikisi. Payda şişirilerek küçültülünce bu iki oyun '✓ ... adayın %Xi ölçüldü' satırıyla temiz çıkabilir; %100'ü aşan bir kapsam yüzdesi basılması da kusurun kendi imzası olur. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/figureground.py:387 — cagrilmayan-bayrak

**İddia:** `bekleme_asimi` ÖLÜ ALAN: Python onu okuyup üzerine uyarı basıyor ama sonda JSON'a HİÇ YAZMIYOR. 'ölçüm şüpheli' uyarısı hiçbir koşulda ateşlenemez.

**Kanıt:**

```
figureground.py:387-393:
	        asim = int(s.get("bekleme_asimi", 0))
	        if asim:
	            print(f"  · {asim} figürde gizleme sinyali gelmedi — "
	                  f"üst sınıra dayanıldı (ölçüm yapıldı ama şüpheli)")
Sondanın `_bitir()`i (figureground.gd:1058-1068) tam dokuz anahtar yazıyor: figurler, menude_kalindi, menu_deneme, aday, atlanan_kutu, atlanan_piksel, atlanan_kucuk, perde_pay, perde_ad. `bekleme_asimi` yok. Depo taraması: `grep -rn bekleme_asimi` yalnız figureground.py'de 4 satır (252, 268, 280, 387) — hiçbir .gd'de geçmiyor.
```

**Neden önemli:** Kunyenin 'Sıfır olmalı; sıfır değilse ölçüm o figürlerde eski tahmine düşmüş demektir ve sessiz geçmemeli' dediği şey tam olarak SESSİZ GEÇİYOR. Gizleme sinyali gelmediğinde ölçüm yine yapılıyor ve çıktı mükemmel bir ölçümden ayırt edilemiyor — kusur ailesinin 2 ve 4 numaralı biçimlerinin birleşimi. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/figureground.gd:605 — yarim-kapsam

**İddia:** Bu oturumda eklenen menü nöbetçisi sekiz hedef oyunun yalnız DÖRDÜNDE çalışıyor. `_menude_mi()` kabuk yoksa ya da `_menu` bir Control değilse `false` dönüyor (fail-open) — aurora-2048, card-royale, night-hunt'ta `qa_play` hiç yok, okey-classic'te `_menu` alanı yok.

**Kanıt:**

```
figureground.gd:605-611:
	func _menude_mi() -> bool:
		if _kabuk == null or not is_instance_valid(_kabuk):
			return false
		var m = _kabuk.get("_menu")
		if m is Control:
			return (m as Control).is_visible_in_tree()
		return false
Depo taraması (`grep -rl "func qa_play" games/<oyun>/`): aurora-2048 → hiç, card-royale → hiç, night-hunt → hiç; okey-classic → yalnız scripts/ui/menu_view.gd (gövdesi `start_game.emit(...)`, o dosyada `_menu` alanı YOK). `var _menu: Control` yalnız dört bibo oyununun game_shell.gd:35'inde. figureground.py:42-43 OYUNLAR sekiz oyunu listeliyor.
```

**Neden önemli:** figureground.py:316 `menude_kalindi` bayrağına bakıp 'ölçüm hiç yapılmadı' diyor — o bayrak dört oyunda hiçbir zaman true olamaz. Yani 'ÖLÇMEDEN ÖNCE OYNANIŞTA OLDUĞUNU DOĞRULA' kuralı yarım uygulanmış ve hangi yarısının korunmadığı çıktıda görünmüyor. Kusur ailesinin 11 numaralı biçimi, nöbetçinin kendisine uygulanmış hâli. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/figureground.gd:643 — karsi-sinama-yok

**İddia:** `QA_NO_PLAY` künyede nöbetçinin KARŞI SINAMASI olarak belgelenmiş ama depoda onu ayarlayan hiçbir koşucu, test, betik ya da belge yok — kusur geri konup aracın düştüğü hiç görülmemiş.

**Kanıt:**

```
figureground.gd:643-648 künyesi: 'QA_NO_PLAY: menüyü BİLEREK açık bırakır. Yukarıdaki doğrulamanın KARŞI SINAMASI bu — kusur geri konunca aracın "menüde kalındı" demesi gerekir. Sınanmamış bir nöbetçi, nöbet tutduğunu yalnız iddia eder.' Depo taraması (`grep -rn QA_NO_PLAY` .gd/.py/.md/.json/.sh): yalnız DÖRT sonda kaynağında okuma tarafı var — shoot.gd:195-206, aspect.gd:72-80, gorunurluk.gd:95-107, figureground.gd:643-688. Hiçbir .py onu env'e koymuyor (figureground.py:292-297 env sözlüğünde yok; gorunurluk.py:40-42 de yok) ve hiçbir test dosyası geçmiyor.
```

**Neden önemli:** Nöbetçi dört araçta aynı desenle yazılmış ve dördünde de sınanmamış. Bulgu 5'te görüldüğü gibi nöbetçi zaten sekiz oyunun dördünde fail-open çalışıyor — bir karşı sınama bunu ilk koşuda yakalardı. Kusur ailesinin 8 numaralı biçimi, tam da onu kapatmak için yazılmış yorumun altında. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/figureground.gd:670 — dar-kalip

**İddia:** `QA_FG_OYUNCU_X` işınlaması oyuncu alanı olarak YALNIZ `player` adını tanıyor; aynı dosya 28 satır sonra dört ad deniyor ve orada 'bir alanın adını tahmin etmek sessiz yol kusurudur' diye yazıyor.

**Kanıt:**

```
figureground.gd:670-677:
		if _f == maxi(24, _dondur_f - 24):
			var hx := OS.get_environment("QA_FG_OYUNCU_X")
			if hx != "":
				for n in root.find_children("*", "Node", true, false):
					var o = n.get("player")
Aynı dosya, satır 694-700: 'OYUNCU ADI OYUNDAN OYUNA DEĞİŞİYOR. `player` tek başına aranınca bibo-bash'te hiç bulunamadı (orada alan `_player`)... Bir alanın adını tahmin etmek, bu depodaki "sessiz yol" kusurunun küçük hâli.' ve orada `for alan in ["player", "_player", "oyuncu", "_oyuncu"]` kullanıyor. Depo taraması: bibo-tumble ve bibo-dash `var player` kullanıyor (şu an TARAMA'da
```

**Neden önemli:** bibo-bash kapsamı en kötü oyun (künyeye göre 21/92 = %23) ve TARAMA'ya eklenmesi en olası aday. Eklendiğinde işınlama SESSİZCE hiçbir şey yapmaz, dört durak aynı kareyi ölçer ve havuzlama bunu gizler — 'kapsam arttı' diye okunan sayı aynı iki figürden gelir. Bugün gizli, yarın tam bu aracın düzeltmeye çalıştığı kusuru üretir. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/figureground.gd:767 — sinira-yapismis-olcum

**İddia:** Künye figür başına 'altı kare' diyor, kod 24 kare harcıyor; 600 saniyelik zaman aşımı o eski 'altı kare' sayısına dayandırılarak seçilmiş.

**Kanıt:**

```
figureground.gd:767-771 künyesi: 'Her figür için altı kare: gizle · bekle · bekle · oku+ölç+göster · bekle · bekle.' Kod (882-893) `_adim` 0'dan 23'e sayıyor (23'te `_adim = 0; _i += 1; return false`), yani figür başına 24 kare. figureground.py:302-307 zaman aşımını şöyle gerekçelendiriyor:
	                           # 300 → 600: sonda artık figürleri TEK TEK ölçüyor
	                           # (üst üste binen düzenlerde tek geçiş yanlış
	                           # ölçüyordu) ve bibo-bash'te 90 aday × altı kare
	                           # ile koşu uzadı.
bibo-bash'in gerçek yükü ~92 ada
```

**Neden önemli:** Bütçe, ölçülen yükle değil eski bir yorumla hizalanmış. Zaman aşımına düşen koşu figureground.py:319-320 ile 'zaman aşımı' hatası verir (bu en azından gürültülü) ama seçim ölçüye değil bayat bir sayıya dayanıyor; kusur ailesinin 9 numaralı biçiminin habercisi. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/figureground.gd:848 — kunye-kod-farki

**İddia:** Künye 'KARE SAYMAK YERİNE KARENİN DEĞİŞTİĞİNİ DOĞRULA' diyor ve iki sabit adlandırıyor (`ASGARI_DEGISIM`, `AZAMI_BEKLEME`); kodda ne o mekanizma ne o sabitler var — ölçüm düpedüz sabit 20 kare bekliyor.

**Kanıt:**

```
figureground.gd:856-863 künyesi: '**"figür gerçekten kayboldu mu"**. Artık kutunun içindeki pikseller gizlemeden ÖNCEKİ hâlden belirgin biçimde ayrılana kadar beklenir... Üst sınır yine var (`AZAMI_BEKLEME`)'. Hemen altındaki kod (882-893) sabit sayaç:
		match _adim:
			0:
				_tek_gizle(f, true)
			20:
				_olc(f as Node, _kutular[_i])
				_tek_gizle(f, false)
			23:
				_adim = 0
Depo taraması: `ASGARI_DEGISIM` ve `AZAMI_BEKLEME` yalnız bu yorumun kendi satırlarında (859, 862) geçiyor; başka hiçbir dosyada yok.
```

**Neden önemli:** Künye aracın en bilinen zayıflığını 'çözüldü' gösteriyor. Oysa aynı dosyanın 159-177 ve 864-881 blokları eşiğin HÂLÂ tahmin olduğunu ve 8'in yük altında kırıldığını anlatıyor. Okuyan kişi 848-863'ü görüp 'yük sorunu kapandı' sanır; 20 de bir eşiktir ve kırıldığında sonuç 'ölçülecek figür yok' olur — yani temiz görünür. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/figureground.gd:1049 — ortalama-seyreltir

**İddia:** `doluluk` paydasına KUTU_PAYI dolgusu dahil: arama penceresi her kenardan 4 px şişirildiği hâlde doluluk ham kutu alanına bölünüyor. Aynı dosya eleme sınamasında dolguyu açıkça çıkarıyor — doluluk'ta çıkarmıyor.

**Kanıt:**

```
figureground.gd:1048-1049:
			"kutu_piksel": r.size.x * r.size.y,
			"doluluk": float(n) / float(maxi(r.size.x * r.size.y, 1)),
Oysa okunabilirlik elemesi (satır 824-826) dolguyu bilerek düşüyor:
		var _gw := float(_kutular[_i].size.x) - 2.0 * float(KUTU_PAYI)
		var _gh := float(_kutular[_i].size.y) - 2.0 * float(KUTU_PAYI)
		if sqrt(maxf(_gw, 0.0) * maxf(_gh, 0.0)) < float(OKUNUR_ASGARI_PX):
KUTU_PAYI = 4 (satır 241) ve kutu `mn -= Vector2(KUTU_PAYI, KUTU_PAYI)` / `mx += ...` ile dört yandan büyütülüyor (satır 442-443, 458-459). 16×16 px bir figürde kutu 24×24 = 576 px² olur, yani doluluk tav
```

**Neden önemli:** Doluluk iki yerde HÜKÜM taşıyor: künye (satır 20-22 ve 69-70) onu 'maske daraldı mı' nöbetçisi ve 'eşyaların ölçekleri normalize edilmemiş' göstergesi ilan ediyor; figureground.py:450-451 '%40 – %100 yayılım' basıyor. Dolgu küçük figürlerde büyük, büyüklerde ihmal edilebilir olduğundan yayılımın bir kısmı ÖLÇÜM ARTEFAKTI — sanat kararı bozuk bir sayıya göre verilebilir (bu depoda tahtanın değer bandıyla bir kez olmuş). · güven: orta

### /Volumes/ZA/Umuty/tools/qa/gorunurluk.py:69 — sessiz-yutma

**İddia:** Hata süzgeci yanlış yazılmış: 'proje yok', 'zaman aşımı' ve 'çıktı yok' durumlarının ÜÇÜ DE kusur sayılmıyor ve araç 0 (PASS) dönüyor. Yalnız 'HATA' içeren satır yakalanıyor.

**Kanıt:**

```
figureground tarzı `kosu()` bu dizgelerden birini döndürüyor (gorunurluk.py:36, 46, 55). Süzgeç:
	        if "HATA" in s or "yok" in s.split()[0:1]:
	            kusur += 1
`s.split()[0:1]` ilk SÖZCÜĞÜN tek elemanlı listesi; 'proje yok' için `["proje"]` olur ve `"yok" in ["proje"]` False'tur. Çalıştırılarak doğrulandı:
  'proje yok'   -> kusur: False
  'zaman asimi' -> kusur: False
  'cikti yok'   -> kusur: False
  'HATA: ...'   -> kusur: True
```

**Neden önemli:** 420 saniyelik zaman aşımı, Godot'un hiç çıktı vermemesi ya da oyun adının yanlış yazılması aracı YEŞİL yapıyor. Ölçüm hiç yapılmadığı hâlde çıkış kodu 0: 'tool calisiyor saniliyor ama aslinda bakmiyor' kusurunun en ucuz biçimi, ve bir sarmalayıcı/kapı bu aracı çağırırsa sessizce geçer. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/his.py:60 — bildirilen-alana-guvenmek

**İddia:** `scale\s*=` deseni geri bildirim DARBESI ile NOTRE DONUSU ayirt edemiyor; bir olcumde kararin TAMAMI boyle bir satira dayaniyor. card-royale `_drop` olayi (onem 2, esik 3) tam 3 kanala ulasiyor ve ucuncu kanal yalnizca `l2.scale = Vector2.ONE` satiriyla aciliyor — yani kartin olceginin 1.0'a GERI dondurulmesi "olcek geri bildirimi var" sayiliyor.

**Kanıt:**

```
his.py:60-61
    "olcek":    [r"scale\s*=", r'tween_property\([^,]+,\s*"scale"',
                 r"\.fly\s*\(", r"create_tween\s*\("],

Olculdu (his.py ice aktarilip card-royale/solitaire_view.gd `_drop` govdesinde her desen tek tek calistirildi):
   ses       desen='\\bplay\\s*\\(\\s*\\"'  satir='_juice.play("invalid", 0.7, -8.0)'
   olcek     desen='scale\\s*='              satir='l2.scale = Vector2.ONE'
   haptik    desen='\\.haptic\\s*\\('        satir='_juice.haptic(22)'
Uc kanal, esik `ESIKLER[2] = 3` -> GECER. `l2.scale = Vector2.ONE` sayilmazsa 2 < 3 -> "✗ ZAYIF".
Ayni desen `_begin_d
```

**Neden önemli:** Aracin olctugu sey TEPKI GENLIGI; notre donus genlik uretmez. Karar esiginin tam sinirinda duran bir olayin yesil/kirmizi hukmunun bir reset atamasina baglanmasi, aracin "3 kanal" iddiasini olcum degil sayma islemine indiriyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/his.py:289 — sifir-olcum-yesil

**İddia:** "fonksiyon bulunamadi — olculemedi" durumu kusur SAYILMIYOR (`kotu` artmiyor) ve rapor kac adayin kacini olctugunu hic soylemiyor. OLAYLAR tablosundaki her fonksiyon yeniden adlandirilsa cikti tamamen "?" olur ve son satir "[his] -> TEMIZ" der, cikis kodu 0 olur.

**Kanıt:**

```
his.py:288-292
        for r in satirlar:
            if not r["bulundu"]:
                print("  %-14s ?        fonksiyon bulunamadi (%s) — olculemedi"
                      % (r["olay"], r["fn"]))
                continue
his.py:324-328
    print("\n[his] -> %s   (esik: olay basina >=%d kanal)"
          % ("DIKKAT" if kotu else "TEMIZ", ESIK))
    ...
    return 1 if kotu else 0

Bugun olculdu (his.py'yi ice aktarip olc() cagrildi): 29 olaydan 29'u bulunuyor, 0 bulunamayan. Yani kusur su an gizli — ama kapsam hic raporlanmadigi icin bozuldugu gun sessizce TEMIZ verir.
```

**Neden önemli:** Gorevdeki 2. desen: "hic aday bulunmadiginda cikti, mukemmel bir rapordan ayirt edilemez." release_gate.py:778-782 yalnizca "✗ ZAYIF" satirlarini topladigi icin kapi da "?" satirlarini gormez. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/his.py:321 — dar-kalip

**İddia:** Kuresel HAPTIK denetimi yalnizca ham `vibrate_handheld` ariyor — oysa KANALLAR["haptik"] tam bu korluk yuzunden 2026-08-20'de `\.haptic\s*\(` ile genisletilmis. Ayni kunyedeki duzeltme kardes yolda uygulanmamis. Ayrica bu uyari `kotu`yu artirmiyor, yani hukme etkisi yok.

**Kanıt:**

```
his.py:64-69 (kunye)
    # `\.haptic\(` SONRADAN EKLENDI (2026-08-20). Depo haptigi kendi
    # sarmalayicisindan cagiriyor (`GameShell.haptic()` -> `Input.vibrate_handheld`)
    # ve arac yalniz ham cagriyi ariyordu; sarmalayiciyla yazilmis her haptik
    # GORUNMUYORDU.
    "haptik":   [r"vibrate_handheld", r"titre", r"\.haptic\s*\("],

his.py:321-322 (kuresel denetim — eski dar kalip)
        if not re.search(r"vibrate_handheld", hepsi):
            print("  ! HAPTIK HIC KULLANILMIYOR")
(kotu += 1 YOK; ZAMAN denetiminde (satir 320) var.)

Bugun olculdu: sekiz oyunun hepsinde en az bir ham `
```

**Neden önemli:** Kunyede "duzeltildi" denen korluk ayni dosyanin ikinci yolunda duruyor. Sarmalayiciya tamamen gecen bir oyun (ornek: bibo-market'te `.haptic(` hic yok, card-royale'de 3 dosyada var) ham cagriyi birakirsa arac "HAPTIK HIC KULLANILMIYOR" der ve bu yanlis olur. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/his.py:324 — bildirilen-alana-guvenmek

**İddia:** Son satir tek bir esik bildiriyor (">=3 kanal") ama gercekte onem bazli esikler uygulaniyor: {1: 2, 2: 3, 3: 3}. Onem-1 olaylari icin raporun bildirdigi esik yanlis.

**Kanıt:**

```
his.py:129-134
ESIKLER = {1: 2, 2: 3, 3: 3}
ESIK = 3   # geriye uyum: hiyerarsi metinlerinde kullanilan genel deger

def _esik(onem: int) -> int:
    return ESIKLER.get(int(onem), ESIK)

his.py:324-325
    print("\n[his] -> %s   (esik: olay basina >=%d kanal)"
          % ("DIKKAT" if kotu else "TEMIZ", ESIK))
Karar `_esik(r["onem"])` ile verilirken (satir 296, 305) rapor `ESIK` basiyor.
```

**Neden önemli:** Raporu okuyan "her olay 3 kanal gecti" sanir; onem-1 olaylari 2 kanalla gecmis olabilir. 2026-08-20 kunyesi (satir 120-128) tam olarak "kaydedilip kullanilmayan alan olcumu bulanklastirir" diyor — duzeltme kararda yapilmis, raporda yapilmamis. · güven: yuksek

### tools/qa/i18n.py:43 — yarim-kapsam

**İddia:** card-royale icin elle yazilmis 25 sahnelik liste var; `scenes/` altinda 57 .tscn bulunuyor. 32 sahne (%56) hicbir dilde hic acilmiyor, arac buna ragmen kuresel '[i18n] -> PASS' basiyor.

**Kanıt:**

```
i18n.py:43-47 → `"games/card-royale": ["Main", "Blackjack", "Klondike", ... "Yaniv", "Casino"]` (25 ad).
Olculdu: `games/card-royale/scenes/*.tscn` = 57 dosya. Listede olmayan 32 sahne: AsYukari, Batak, Bosluklar, Budala, CanavarArenasi, Canfield, CrazyEights, DiyarBuyuculeri, EnerjiUstalari, Euchre, FortyThieves, FreeCell, Golf, GolgeHirsizi, GuzelLucie, IndiesLies, Kanasta, King, Krible, KusatilmisKale, Pairs, Pyramid, RenkKacisi, Rummy500, Scopa, Scorpion, SiraDuellosu, SiraYigini, Spades, TriPeaks, TripleMatch, Yukon.
```

**Neden önemli:** Dosyanin kendi kunyesi (satir 54-69) TAM BU kusuru 'arac PASS derken katalogun YARISINA hic bakmiyordu' diye kaydediyor ve oyun duzeyinde duzeltilmis — ama ayni desen sahne duzeyinde geri gelmis. 32 kart oyununun arayuzu dort dilde hic olculmuyor. · güven: yuksek

### tools/qa/i18n.py:91 — dar-kalip

**İddia:** Sizinti olcutu yalnizca alti karakter (`ğıİşĞŞ`) ariyor; depodaki Turkce hucrelerin %43'u (2065'in 888'i) bu karakterlerin HICBIRINI icermiyor, yani o dizeler yabanci dile sizdiginda arac SIFIR sizinti bildirir.

**Kanıt:**

```
i18n.py:91 → `const TR_ONLY := "ğıİşĞŞ"`; i18n.py:169-172 → `for c in TR_ONLY:` / `if x.contains(c):`.
Olculdu (`games/*/locale/ui.csv`, tr kolonu): 2065 hucrenin 888'inde (=%43) hic `ğıİşĞŞ` yok. Ornekler: 'AYARLAR', 'KÜNYE', 'DURAKLATILDI', 'ANA MENÜ', 'AÇIK', 'KAPALI', 'ALTIN', 'BRONZ', 'SEÇ', 'OYNA ▶', 'DEVAM ▶'.
```

**Neden önemli:** Kunyede (satir 82-86) anlatilan karsi sinama bir dugmeye 'ŞIĞIRTMAÇ' yazmis — yani olcut kumesinin ICINDEN karakter secilmis. Karsi sinama yapisi geregi bu bosluğu gosteremez. 'AYARLAR' ya da 'ANA MENÜ' Almanca arayuzde kalsa arac dort dilde de '✓ sizinti=0' der. · güven: yuksek

### tools/qa/i18n.py:221 — sessiz-yutma

**İddia:** Sonda eksik sahneyi `EKSIK|<yol>` diye basiyor ama Python kosucusu bu satiri HIC okumuyor (yalnizca `SONUC|` ve `SIZAN|` ayristiriliyor) ve `bad` sayacina yazmiyor. Kunyede 'Artik eksik sahne ADIYLA bildiriliyor' yaziyor — bildirim operatore ulasmiyor.

**Kanıt:**

```
i18n.py:99-101 (sonda) →
```
	if not ResourceLoader.exists(yol):
		print("EKSIK|", yol)
		return null
```
i18n.py:221 (kosucu) → `res = next((l for l in out.splitlines() if l.startswith("SONUC|")), None)` ve 231-232 → `if l.startswith("SIZAN|")`. `EKSIK` dizgesi dosyanin geri kalaninda hic geçmiyor.
Ayrica: `godot --headless` ciktisi stdout/stderr'e dokuluyor ve kosucu yalnizca secili onekleri suzuyor; sonda satiri ekrana hic cikmiyor.
```

**Neden önemli:** Kunye (satir 92-97) bu yolun 2026-08-22'de 12 sahnenin yeniden adlandirilmasiyla yasandigini kaydediyor. Bugun card-royale listesindeki 25 adin hepsi mevcut (olculdu) — yani kusur LATENT; bir sonraki marka temizliginde liste bayatlarsa arac 'etiket=0 sizinti=0 ✓ PASS' der ve eksik sahneyi kimseye soylemez. · güven: yuksek

### tools/qa/i18n.py:228 — sifir-olcum-yesil

**İddia:** Isaret yalnizca `leak`e bakiyor; `total` (okunan etiket sayisi) basiliyor ama hicbir alt sinira tabi degil. Sifir etiket okunan bir kosum `etiket=   0  sızıntı=  0  ✓` ve '[i18n] -> PASS' uretir.

**Kanıt:**

```
i18n.py:226-229 →
```
                _, code, total, leak = [p.strip() for p in res.split("|")]
                mark = "✓" if leak == "0" else "⚠"
                print(f"  {proj.name:14} {code}  etiket={total:>4}  sızıntı={leak:>3}  {mark}")
                if leak != "0":
```
`total` hicbir karsilastirmada kullanilmiyor (dosyanin tamaminda `total` yalnizca 226 ve 228'de geciyor).
```

**Neden önemli:** Sonda sahneleri `_yukle_guvenli` ile atlayabildigi icin (satir 98-103) 'hic sahne acilmadi' durumu tamamen olasi ve bu durumda cikti mukemmel bir rapordan ayirt edilemez. Kapi esigi 'sifir sizinti' degil, 'KAC ADAYIN kacini olctun' olmaliydi. · güven: yuksek

### tools/qa/i18n.py:237 — sessiz-yutma

**İddia:** `cevrilmemis_buyutme()` bulgulari ekrana basiliyor ama `bad` sayaci ARTTIRILMIYOR; arac bulgu varken bile '[i18n] -> PASS' basiyor ve 0 donuyor.

**Kanıt:**

```
i18n.py:237-245 →
```
    buyutme = cevrilmemis_buyutme()
    if buyutme:
        print("\n  ÇEVRİLMEMİŞ BÜYÜTME (iç kimlik ekrana basılıyor olabilir):")
        for b in buyutme:
            print("    ⚠ %s" % b)
        ...
    print("[i18n] -> " + ("PASS" if bad == 0 else "FAIL"))
    return 0 if bad == 0 else 1
```
```

**Neden önemli:** Kunye (satir 249-266) bu denetimi 'sondanin kor noktasi' icin yazildigini ve IKI AYRI OYUNDA gercek kusur yakaladigini soyluyor (`String(mission.mission_type).to_upper()` → HUD'da 'DESTRUCTION'; `_relic.to_upper()` → 'RELİK: COIL'). Kapatmayan bir denetim, CI'da yesil gorunur ve bulgu kaydirilip gider. · güven: yuksek

### tools/qa/i18n.py:286 — dar-kalip

**İddia:** `cevrilmemis_buyutme()` ucgen bir daralma zinciri uyguluyor: yalnizca `scripts/` altina bakiyor, yalnizca `.to_upper()` ariyor, ve baglam anahtar kelimesinin AYNI SATIRDA olmasini sart kosuyor. Cok satirli ifade, `.to_lower()`, `String()` ile dogrudan atama ve `scripts/` disindaki kod hic gorulmuyor.

**Kanıt:**

```
i18n.py:272 → `for alt in ("scripts",):`
i18n.py:283 → `if ".to_upper()" not in satir:` / `continue`
i18n.py:285-287 →
```
                    # ekrana giden bir bağlamda mı?
                    if not re.search(r"\.text\b|label|banner|celebrate|_estat", satir):
                        continue
```
Tek satir sarti: `lbl.text = \\\n\tString(x).to_upper()` gibi iki satira bolunmus bir atamada `.text` ile `.to_upper()` ayri satirlardadir ve iki suzgec de ayri ayri dusurur.
i18n.py:300 → `if "tr(" in satir: continue` — kunyenin kendisi (satir 296-299) bunu 'Gevsek ama YANLIS YONDE gevsek' diye kab
```

**Neden önemli:** Depoda bilinen olculmus bir desen bu: ' if ' ve 'Color' AYNI satirda sarti cok satirli if/else'i hic gormuyordu. Ayni yapisal korluk burada da var ve denetim ZATEN kapatmiyor (bkz. i18n.py:237 bulgusu) — yani hem dar hem disi yok. · güven: orta

### tools/qa/icerik.py:652 — sifir-olcum-yesil

**İddia:** Arac satir satir "night-hunt: 0 referans — tarama kapsami disi" diyor, sonra KURESEL hukum basiyor: "hicbir oyunda kirik ses referansi yok". Hic bakilmayan oyun temiz sayiliyor.

**Kanıt:**

```
tools/qa/icerik.py:645-653 ->
        if n == 0:
            durum = "— tarama kapsamı dışı (yollar çalışma anında birleşiyor)"
        ...
    if toplam_kirik == 0:
        print("    → hiçbir oyunda kırık ses referansı yok")

OLCTUM: "night-hunt 0 referans — tarama kapsamı dışı" satirinin ALTINDA "→ hiçbir oyunda kırık ses referansı yok" basiliyor. Ayrica 668. satirdaki `if havuz == 0 or muzik == 0 or k:` kosulunda n==0 iken k=0 oldugu icin "olculemedi" durumu hata saymiyor.
```

**Neden önemli:** Kunye (641-644) tam bunu yasakliyor: "SIFIR REFERANS 'SORUN YOK' DEMEK DEGILDIR — 'BAKAMADIM' DEMEKTIR". Satir bazinda uyuluyor, ozet satirinda ihlal ediliyor. 8 oyunun 1'i hic olculmemisken rapor 8/8 temiz gorunuyor. · güven: yuksek

### tools/qa/icerik.py:677 — sessiz-yutma

**İddia:** main() HER DURUMDA 0 donuyor. Arac "6 oyun uc olcutu karsilamiyor", "MUZIK YOK", "OLCULEMEDI" ve "GERILEME" basabilir; cikis kodu yine 0.

**Kanıt:**

```
tools/qa/icerik.py:671-677 ->
    if ses_hata:
        print("    → %d oyun üç ölçütü karşılamıyor. Ölçüt DOSYA SAYISI DEĞİL:" % ses_hata)
        ...
    else:
        print("    → sekiz oyun da üç ölçütü karşılıyor")
    return 0

OLCTUM (python3 -I tools/qa/icerik.py): cikti "→ 6 oyun üç ölçütü karşılamıyor" + "night-hunt ... ✗ MÜZİK YOK" iken EXIT=0.
```

**Neden önemli:** Bu araci bir kabuk zincirine (`&& `) ya da CI adimina baglayan herkes icin kapi DAIMA yesil. Arac kendi bulgusunu cikis koduyla hic bildirmiyor; `ses_hata` sayilip atiliyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/look.py:47 — kunye-kod-farki

**İddia:** Künye HUD şeritlerinin ölçümü kirlettiğini söyleyip kareyi kırpıyor, ama `ufuk_kesigi` göstergesi KIRPILMAMIŞ kareyi yeniden açıp tam HUD bandının içinden tarıyor. Beş göstergeden dördü kırpılmış karede, biri kırpılmamış karede ölçülüyor.

**Kanıt:**

```
look.py:31-33 (dört gösterge için):
	    # HUD şeritleri ölçümü kirletir (üstte banner, altta kontroller): orta bandı al
	    im = im.crop((0, int(h * 0.30), w, int(h * 0.92)))
look.py:46-47 ve 55 (ufuk için):
	    # ufuk kesiği: üst yarıda satır ortalamalarının en büyük ardışık farkı
	    full = Image.open(path).convert("RGB").resize((160, 90))
	...
	    jump = max(abs(rows[y + 1] - rows[y]) for y in range(8, 60))
90 satıra ölçeklenmiş TAM karede y=8..60 aralığı, karenin %8,9 ile %67'si arasına düşüyor — yani künyenin 'üstte banner' dediği bölge taramanın tam içinde.
```

**Neden önemli:** HUD bandının keskin kenarı satır ortalamasında sahne ufkundan daha büyük bir sıçrama üretir, dolayısıyla `ufuk_kesigi` HUD'un kendisini ölçüp 'hava perspektifi yok' diye ✗ verebilir. Aynı dosya içinde azaltıcı önlem bir göstergede uygulanmış, ötekinde uygulanmamış: 'künyede yazan ile kodun yaptığı' farkı. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/look.py:61 — sifir-olcum-yesil

**İddia:** look.py'nin çıkış kodu YOK ve özet satırı yok: ✓/✗ basıp daima 0 ile çıkıyor. Argüman verilmediğinde hiçbir kare ölçmeden yalnız başlığı basıp yine 0 dönüyor.

**Kanıt:**

```
Dosyada `main()`, `sys.exit`, `raise SystemExit` ya da hüküm satırı hiç yok; modül düzeyinde:
	print(f"{'kare':<26}{'parlaklık_std':>14}...")
	for p in sys.argv[1:]:
	    std, sat, dark, jump, blown = analyze(p)
Kardeş araçlar bunu yapıyor (silhouette.py:151 `raise SystemExit(main(...))`, cizim.py:118 `return 1 if kusur else 0`). `sys.argv[1:]` boşsa döngü hiç dönmez, yalnız başlık basılır, çıkış 0.
```

**Neden önemli:** 'Beş göstergenin kaçı kaç karede ölçüldü' bilgisi çıktıda hiç yok; sıfır kare ölçülmüş bir koşu ile hepsi geçmiş bir koşu aynı görünüyor. Kusur ailesinin 2 numaralı biçimi; eşikler (0.16 / 0.28 / 0.10 / 0.30 / 0.08) künyede 'hedef' diye duruyor ama hiçbir yerde hüküm vermiyor. · güven: yuksek

### tools/qa/magaza.py:117 — yarim-kapsam

**İddia:** `SAYI_ESLEME` yedi oyun iceriyor; aurora-2048 YOK. Aracin 'EN SINSI KUSUR' diye adlandirdigi listeleme-eskimesi denetimi aurora-2048'de hic kosmuyor, ama oyun yine 'HAZIR' damgasi alabiliyor.

**Kanıt:**

```
magaza.py:117-155 → `SAYI_ESLEME = { "bibo-dash": [...], "bibo-tumble": [...], "night-hunt": [...], "card-royale": [...], "okey-classic": [...], "bibo-bash": [...], "bibo-market": [...] }` — yedi anahtar, `aurora-2048` yok.
magaza.py:247 → `for kalip, kategori in SAYI_ESLEME.get(oyun, []):` — eksik oyun icin bos liste, sifir denetim, sifir cikti.
magaza.py:52-53 → `OYUNLAR` sekiz oyunu iceriyor, yani aurora-2048 denetime GIRIYOR ama bu bolumde hic adayi olmuyor. magaza.py:351 → `durum = "HAZIR" if not h else "%d EKSİK" % len(h)`.
```

**Neden önemli:** icerik.py:96-98'e gore aurora'nin sayilabilir kategorileri var (`bölge`, vb.) ve `HEDEF` tablosunda tanimli; eksik olan yalnizca listeleme kalibi. Kac kategori karsilastirildigi hicbir yerde basilmadigi icin aurora'nin sifir denetimden gectigi ciktidan anlasilamiyor. · güven: yuksek

### tools/qa/magaza.py:164 — sessiz-yutma

**İddia:** `icerik_sayilari()` alt surecin cikis kodunu denetlemiyor ve stdout'u regex ile ayristiriyor; icerik.py coker ya da bicimi degisirse sozluk bos kalir, ve aracin BASLIK denetimi (listeleme sayilari) satir 249-250'de sessizce atlanir. Ayrica icerik.py'nin acikca '← OLCULEMEDI' dedigi kategoriler de ayni sessiz yola dusuyor.

**Kanıt:**

```
magaza.py:163-178 →
```
    import subprocess
    r = subprocess.run([sys.executable, str(REPO / "tools/qa/icerik.py")],
                       capture_output=True, text=True)
    out = {}
```
`r.returncode` hic okunmuyor. magaza.py:247-250 →
```
    for kalip, kategori in SAYI_ESLEME.get(oyun, []):
        gercek = sayilar.get(oyun, {}).get(kategori)
        if gercek is None:
            continue
```
Olculemeyen kategori yolu: icerik.py:613-615 → `print("  %-24s %8s %8d %8s  %s  ← ÖLÇÜLEMEDİ" % (ad, "?", hedef, "-", kaynak))`. magaza.py'nin kalibi (`r"\s{2}(.+?)\s{2,}(\d+)\s+(\d+)\s+(\d+)%"`
```

**Neden önemli:** Dosyanin kunyesi (satir 13-26) bu denetimi 'EN SINSI KUSUR' diye isimlendiriyor ve bibo-dash'in '6 RUNNERS / gercekte 24' vakasini anlatiyor. Sessiz atlamada arac 'HAZIR' der. Hicbir satirda 'kac kategori karsilastirildi' yazmadigi icin fark edilemez. · güven: yuksek

### tools/qa/magaza.py:208 — dar-kalip

**İddia:** Ekran goruntusu glob'u OZYINELEMELI DEGIL (`sdir.glob("*.png")`), oysa kareler `store/screenshots/<dil>/` altinda duruyor. Sekiz oyunda da sifir dosya sayiliyor; dolayisiyla kunyede belgelenen '320–3840 px' olcu dongusu HIC kosmuyor.

**Kanıt:**

```
magaza.py:207-220 →
```
sdir = st / "screenshots"
sslar = sorted(sdir.glob("*.png")) if sdir.is_dir() else []
...
for s in sslar:
    bb = png_boyut(s)
```
Olculdu — her oyun icin (ust duzey .png / alt klasor .png): aurora-2048 0/20, bibo-bash 0/16, bibo-dash 0/15, bibo-market 0/15, bibo-tumble 0/16, card-royale 0/19, night-hunt 0/12, okey-classic 0/15. Alt klasor adlari: `_eski`, `en`, `tr`.
```

**Neden önemli:** Ayni kurali yetkili kapi (`release_gate.py:1176-1215`) coktan dil klasorlerine tasimis ve duz duran kareyi hata sayiyor; magaza.py bayat kalmis. Sonuc iki yonlu: (a) sekiz oyunda birden 'ekran goruntusu 0 (en az 4)' sahte alarmi, (b) 128 karenin HICBIRININ olcusu bu araçta denetlenmiyor. magaza_kare.py:213-219 zaten 'ayni kurali iki yere yazmak birinin gevsemesi demektir' diye uyariyor — gevseyen bu. · güven: yuksek

### tools/qa/magaza.py:241 — bildirilen-alana-guvenmek

**İddia:** Kunye 'uzun ≤ 4000 karakter' olcumunu belgeliyor; kod bunun yerine TUM markdown dosyasinin uzunlugunu 4600'e karsi deniyor ve sonucu kapatmayan bir UYARI olarak veriyor. Ayrica kisa aciklama basligi regex'e uymazsa 80 karakter siniri tamamen atlanir ve yine sadece uyari dusulur.

**Kanıt:**

```
magaza.py:241-242 →
```
        if len(t) > UZUN_SINIR + 600:      # başlıklar + kısa açıklama payı
            uyari.append("LISTING_%s: metin uzun olabilir (%d karakter)" % (dil, len(t)))
```
`t` satir 228'de `t = _oku(f)` — dosyanin TAMAMI, uzun aciklama bolumu degil.
magaza.py:236-240 →
```
        if not m:
            uyari.append("LISTING_%s: kısa açıklama başlığı bulunamadı" % dil)
        elif len(m.group(1).strip()) > KISA_SINIR:
            hata.append(...)
```
Baslik bulunamazsa uzunluk denetimi `elif` ile atlanir. magaza.py:364 → `return 1 if top_h else 0` — `uyari` cikis kodunu h
```

**Neden önemli:** Kunye 'OLCULENLER' basligi altinda (satir 33) 'kisa aciklama ≤ 80 · uzun ≤ 4000' diye kesin bir iddia yaziyor. Gerceginde: uzun aciklama hic ayiklanmiyor, kisa aciklama bes sabit baslik yazimina bagli (satir 234-235), ve ikisi de yayini durdurmuyor. 4000 karakteri gecen bir uzun aciklamayi Play reddeder. · güven: yuksek

### tools/qa/magaza.py:276 — tahmin-uygulamadan-gevsek

**İddia:** Eskime esigi `en_buyuk < gercek * 0.8` — katalogun %20 gerisine kadar her iddia sessizce geciyor; ustelik denetim TEK YONLU: listeleme katalogdan FAZLA soylerse (yanlis reklam / magaza reddi riski) hic uyari yok. Kunye (satir 25-26) 'listelemedeki SAYILARI katalogun gercek sayilariyla karsilastirir' diyor, %20 pay ve tek yonluluk belgelenmemis.

**Kanıt:**

```
magaza.py:275-278 →
```
            en_buyuk = max(sayilar_yazan)
            if en_buyuk < gercek * 0.8:
                hata.append("LISTING_%s: en çok '%d %s' yazıyor, katalogda %d var — ESKİMİŞ"
                            % (dil, en_buyuk, kategori, gercek))
```
Ornek: card-royale 'kart oyunu' katalogda 48 (icerik.py:115 → `("kart oyunu", 48, 56)`); listeleme '39 oyun' derse 39 >= 48*0.8 = 38.4 → gecer. '60 oyun' derse de gecer.
Ust sinir denetimi dosyada yok (`> gercek` ya da `en_buyuk >` kalibi hic geçmiyor).
```

**Neden önemli:** Kunyenin anlattigi zarar iki yonlu ('6 karakter diye indiren oyuncu 24 bulunca ... sorgular') ama kod yalnizca bir yone bakiyor. Fazla soyleyen listeleme hem magaza politikasi hem tuketici hukuku acisindan eksik soyleyenden daha pahali. · güven: yuksek

### tools/qa/magaza.py:319 — bildirilen-alana-guvenmek

**İddia:** Oyun ici gizlilik baglantisi denetimi, tum `.gd` dosyalarinin metninde kelime ariyor — YORUMLAR dahil. Ayrica Turkce buyutme Python'da bozuk: `"Gizlilik Politikasi".upper()` = `"GIZLILIK POLITIKASI"` ve `"GİZLİLİK"` ICERMEZ, yani normal yazimda Turkce dal olu.

**Kanıt:**

```
magaza.py:318-322 →
```
    kaynak = " ".join(_oku(p) for p in (kok / "scripts").rglob("*.gd"))
    if "GİZLİLİK" in kaynak.upper() or "PRIVACY" in kaynak.upper():
        tamam.append("oyun içi gizlilik bağlantısı")
    else:
        uyari.append("oyun içinde gizlilik bağlantısı yok (Play beklenen davranış)")
```
Olculdu: `'Gizlilik Politikası'.upper()` → `'GIZLILIK POLITIKASI'`; `'GİZLİLİK' in ...` → `False`.
Yorum gecirgenligi: aurora-2048/scripts/main.gd:834 → `# GİZLİLİK BÖLÜMÜ EKLENDİ → panel dört satır kadar uzadı.`; night-hunt/scripts/ui/hud.gd:177 → `## ── KÜNYE & GİZLİLİK DÜĞMESİ ───
```

**Neden önemli:** Olcut ne bir dugmenin varligini ne erisilebilirligini goruyor; silinmis bir baglantidan geriye kalan tek bir yorum satiri '✓ oyun ici gizlilik baglantisi' uretir. KVKK/Play beklentisi acisindan bu, 'bildirilen alan yalan soyluyor' sinifinin hukuki bedeli en yuksek ornegi. · güven: dusuk

### tools/qa/magaza_kare.py:175 — yarim-kapsam

**İddia:** `TARIFLER_DIL` yalnizca `tr → bibo-dash` icin tarif iceriyor. `--dil tr` ile kosuldugunda kalan YEDI oyun Ingilizce koordinatlarla surulur; `--dil de/es/fr` icin ise sekiz oyunun hepsi oyle surulur — dosyanin kendi olctugu uyariya ragmen.

**Kanıt:**

```
magaza_kare.py:175-184 → `TARIFLER_DIL: dict[str, dict[str, list[dict]]] = { "tr": { "bibo-dash": [...] } }` (tek dil, tek oyun).
magaza_kare.py:345-346 →
```
    tarif_kaynagi = dict(TARIFLER)
    tarif_kaynagi.update(TARIFLER_DIL.get(a.dil, {}))
```
Eksik dil icin `.get` bos sozluk doner, yani INGILIZCE tarif aynen kullanilir. Oysa satir 166-170: 'bibo-dash'in Ingilizce tarifi Turkce cihazda calismadi. Menu karesi alindi, sonraki dort dokunus bosa gitti'.
```

**Neden önemli:** magaza.py bes dilde listeleme istiyor (DILLER = TR/EN/DE/ES/FR) ama kare uretici iki dilde kismi, uc dilde hic tarif tasimiyor. Bosa dusen dokunus uygulamayi on planda biraktigi icin satir 311-315'teki tek koruma devreye girmez: olcu gecerli, icerik yanlis, cikti 'TAMAM'. · güven: yuksek

### tools/qa/magaza_kare.py:187 — sessiz-yutma

**İddia:** `kabuk()` varsayilan `sessiz=True` ile cagriliyor ve bu varsayilan depoda HIC gecersiz kilinmiyor; her basarisiz `adb` komutu (wm size, am start, input tap, input swipe) sessizce bos dizge donuyor.

**Kanıt:**

```
magaza_kare.py:187-191 →
```
def kabuk(*args: str, sessiz: bool = True) -> str:
    r = subprocess.run(["adb", *args], capture_output=True, text=True)
    if r.returncode != 0 and not sessiz:
        print("  adb hata:", r.stderr.strip()[:200])
    return r.stdout
```
`grep -n 'sessiz' tools/qa/magaza_kare.py` → yalnizca 187 ve 189. Hicbir cagri `sessiz=False` gecmiyor; satir 294 `kabuk("shell", "input", "tap", str(x), str(y))` donus degerini bile almiyor.
```

**Neden önemli:** Kunye (satir 241-250) tam bu sinifi anlatiyor: `monkey` cikis kodu -5 ile oldu, arac kare aldi ve 'TAMAM' dedi ama bibo-dash'in `01-menu.png` dosyasina bibo-bash'in paneli yazildi. Eklenen tek koruma on-plan denetimi (satir 311-315) — bosa dusen bir dokunus uygulamayi on planda BIRAKTIGI icin o korumayi gecer. · güven: yuksek

### tools/qa/magaza_kare.py:213 — tahmin-uygulamadan-gevsek

**İddia:** `olcu_gecerli()` yalnizca PNG basligini okuyor; karenin ICERIGINE hic bakmiyor. Siyah bir kare, siçrama ekrani ya da yukleme ekrani '✓' alir ve kosum 'tum kareler Play olcutlerini gecti -> TAMAM' basar. Beklemeler sabit `sleep` (`{"bekle": 30}`/`36`) ve hicbir durum dogrulamasi yok.

**Kanıt:**

```
magaza_kare.py:220-230 → `ham = yol.read_bytes()` ... `en = int.from_bytes(ham[16:20], "big")` ... yalnizca 320–3840 ve `uzun > kisa * 2` denetimi; piksel okunmuyor.
magaza_kare.py:374 → `print("[mağaza-kare] tüm kareler Play ölçütlerini geçti -> TAMAM")`.
Sabit bekleme ve bilinen basarisizligi, dosyanin kendi kaydi — magaza_kare.py:109-111:
```
        # 26 sn yetmedi: 00-tahta.png SIÇRAMA EKRANINI yakaladı. Süre oyunun
        # açılış hızına göre değil, EN YAVAŞ açılışa göre verilmeli.
        {"bekle": 36}, {"kare": "00-tahta"},
```
```

**Neden önemli:** Cozum 26'yi 36'ya cikarmak olmus — yani olcum bir ZAMAN SINIRINA yapismis durumda; yavas bir makinede ayni kusur geri gelir ve araç yine TAMAM der. Dosya bu korlugu satir 149-155'te kendisi kabul ediyor ('Olcu dogruydu, ICERIK yanlisti — bu aracin bilinen korlugu') ama kapatilmamis. · güven: yuksek

### tools/qa/magaza_kare.py:264 — sessiz-yutma

**İddia:** Eski kareler cekimden ONCE `_eski/<dil>/` altina tasiniyor ve onceki arsiv kusagi `unlink()` ile yok ediliyor. Cekim basarisiz olursa (ya da siçrama ekrani yakalarsa) yayina giden klasor eskisinden KOTU bir halde kalir ve geri donulecek saglam kuşak da silinmis olur.

**Kanıt:**

```
magaza_kare.py:264-275 →
```
    if hedef_dizin.is_dir():
        arsiv = hedef_dizin.parent / "_eski" / dil
        arsiv.mkdir(parents=True, exist_ok=True)
        tasinan = 0
        for eski_kare in sorted(hedef_dizin.glob("*.png")):
            hedef_yol = arsiv / eski_kare.name
            if hedef_yol.exists():
                hedef_yol.unlink()
            eski_kare.rename(hedef_yol)
```
Bu blok, satir 277'deki `kabuk("shell", "am", "force-stop", paket)` ve 286'daki `am start`tan ONCE kosuyor; satir 283-285'te etkinlik bulunamazsa `return 1` denir — klasor o noktada ZATEN bosaltilmisti
```

**Neden önemli:** Kunye (satir 251-263) 'Silmek yerine `_eski/<dil>/` altina tasinir: geri donulebilir kalsin' diyor; ama `hedef_yol.unlink()` tek kusak tutuyor, yani iki basarisiz kosum geri donusu bitirir. release_gate.py:1210-1213 'en'de iki gecerli kare yoksa BU OYUN YAYIMLANAMAZ diyor — yani basarisiz bir kosum oyunu dogrudan yayimlanamaz hale getirebiliyor. · güven: orta

### tools/qa/magaza_kare.py:333 — bildirilen-alana-guvenmek

**İddia:** `--dil` yalnizca CIKTI KLASORUNUN adini belirliyor; cihazin dili hicbir yerde okunmuyor ya da ayarlanmiyor. Turkce bir emulatorde `--dil en` kosmak Turkce kareleri `screenshots/en/` altina yazar ve arac 'tum kareler Play olcutlerini gecti -> TAMAM' basar.

**Kanıt:**

```
magaza_kare.py:333-336 →
```
ap.add_argument("--dil", default="en",
                help="kareler `store/screenshots/<dil>/` altina yazilir. "
                     "Play kareleri DIL BASINA alir ve varsayilan listeleme "
                     "dili Ingilizce; cihazin dili de bu olmali.")
```
Yardim metni 'cihazin dili de bu olmali' diyor ama zorlamiyor: `grep -n 'getprop\|setprop\|locale\|persist.sys' tools/qa/magaza_kare.py` → HIC YOK. `hedef_dizin` satir 235'te yalnizca `dil` dizgesinden kuruluyor.
```

**Neden önemli:** Dosyanin kendi kunyesi (satir 102-107) duzeltilen kusuru 'Depodaki karelerin neredeyse tamami TURKCEYDI ... Ingilizce magazada Turkce arayuz gorunuyordu' diye anlatiyor. Uygulanan duzeltme bir KLASOR ADI; olcum degil. Ayni kusur bir sonraki kosumda aynen geri gelir ve araç TAMAM der. · güven: yuksek

### tools/qa/malzeme.gd:63 — menuyu-olcmek

**İddia:** Sonda `qa_play()` sonucunu dogrulamiyor; tek nobetci `root.get_tree().paused`. Bu sinyal yalnizca `pause_on_menu: true` olan oyunlarda (bibo-bash, bibo-market) anlamli. bibo-dash ve bibo-tumble menude agaci DURDURMUYOR, night-hunt'ta ise `qa_play` hic yok — bu uc oyunda menude takilma sessizce "TEMIZ"e donusur.

**Kanıt:**

```
tools/qa/malzeme.gd:54-66 ->
	if _f == 10:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				n.call("qa_play")
				break
	...
	if root.get_tree().paused:
		print("[MALZEME] GECERSIZ: agac duraklatilmis — menude takilmis")

games/bibo-dash/scripts/systems/game_shell.gd:296 -> get_tree().paused = bool(_cfg.get("pause_on_menu", false))
OLCTUM: `grep -rn pause_on_menu games/` -> yalnizca games/bibo-bash/scripts/main.gd:103 ve games/bibo-market/scripts/main.gd:930 `"pause_on_menu": true` veriyor. `grep -rln "func qa_play" games/night-hunt` -> sonuc yok.
```

**Neden önemli:** Aracin TUM varlik sebebi "oynanis sirasinda dogan yuzeyler" (kunye 59-60: "Erken olcmek gecisi hakli cikarirdi"). Menude kalinirsa calisma zamani nesneleri hic dogmaz, kacak=0 cikar ve rapor "TEMIZ" der. Dogrulama sinyali olarak `GameShell._menu` gorunurlugu kullanilmali — `paused` oyunun yapilandirmasina bagli, yani 5 hedefin 2'sinde gecerli. · güven: yuksek

### tools/qa/malzeme.gd:83 — dar-kalip

**İddia:** Yuzey taramasi yalnizca `MeshInstance3D` tipini geziyor; `MultiMeshInstance3D` (ve Sprite3D/Label3D/CSG/GridMap) hic sayilmiyor. bibo-market toplu cizim icin MultiMesh kullaniyor, dolayisiyla o yuzeyler "kacak" olup olmadiklari hic sorulmadan "TEMIZ" hukmune dahil ediliyor.

**Kanıt:**

```
tools/qa/malzeme.gd:83 -> for n in root.find_children("*", "MeshInstance3D", true, false):
(MultiMeshInstance3D, MeshInstance3D'den degil GeometryInstance3D'den turer; tip suzgeci onu dislar.)

OLCTUM: `grep -rln MultiMeshInstance3D games/` -> games/bibo-market/scripts/main.gd (ornek: 1441 `var _ampul := MultiMeshInstance3D.new()`, 3185-3203 `pipler` mmi) ve games/bibo-market/tests/_perf_break.gd.
```

**Neden önemli:** Arac "sahnede iki farkli yuzey modeli var mi" sorusuna cevap verdigini iddia ediyor; MultiMesh yuzeyleri hicbir zaman stilize edilemedigi icin tam olarak o tutarsizligi uretir ve olcum onlari gormez. `_sinif` sayaci da onlari saymadigi icin "kac aday incelendi" rakami da eksik. · güven: orta

### tools/qa/malzeme.py:84 — sifir-olcum-yesil

**İddia:** `stil == 0` ise oyun "stilize gecisi KULLANMIYOR — sayim bilgi amacli" diye atlaniyor ve kusur sayilmiyor. OYUNLAR listesindeki 5 oyunun 3'unde (bibo-bash, bibo-dash, night-hunt) stylize.gd DEPODA HIC YOK; yani arac her kosuda 3 oyunu bilgi notuna cevirip yine kuresel "PASS" basiyor.

**Kanıt:**

```
tools/qa/malzeme.py:84-87 ->
        if stil == 0:
            print(f"\n── {oyun}: stilize geçişi KULLANMIYOR — sayım bilgi amaçlı")
            print(f"   {bas.split('sinif')[-1].strip()}")
            continue
tools/qa/malzeme.py:97 -> print("\n[malzeme] -> " + ("PASS" if kusur == 0 else f"{kusur} oyunda kaçak yüzey"))

OLCTUM: `find . -name stylize.gd -not -path "*/.godot/*"` -> yalnizca games/bibo-market ve games/bibo-tumble (bir de yedek/). bibo-bash · bibo-dash · night-hunt'ta stylize.gd YOK.
```

**Neden önemli:** Iki yonlu yaniltma: (a) stylize kullanan bir oyunda gecis TAMAMEN patlarsa (hic ShaderMaterial uretilmezse) sonuc "kullanmiyor" gorunur ve PASS olur — tam bozulma, kullanmamakla ayni ciktiyi verir; (b) stylize'i olmayan uc oyunda `_stil` baska bir shader yuzunden >0 cikarsa, hicbir gecisin cevirmeyecegi yuzeyler "kacak" diye raporlanir. Her iki durumda hukum olcumle bagli degil. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/motor.py:81 — yarim-kapsam

**İddia:** Cagri taramasi yalnizca `games/<oyun>/scripts` altinda yapiliyor. Motor-ici kullanim (bir addons modulunun baska bir addons modulunu cagirmasi) ve `scripts/` disindaki oyun betikleri "cagrilmiyor" sayiliyor.

**Kanıt:**

```
motor.py:81-83
    kok = KOK / "games" / oyun / "scripts"
    if not kok.is_dir():
        return False
(ardindan yalnizca `kok.rglob("*.gd")` taraniyor — satir 99)

Olculdu: her oyunda scripts/addons/tests disinda 4 (night-hunt'ta 5) .gd dosyasi var; bugun bunlardan hicbiri olu sayilan bir modulu cagirmiyor, yani yanlis negatif su an yok. Ayrica olu sayilan 8 modulun hicbiri addons icinden de cagrilmiyor (kontrol edildi).
```

**Neden önemli:** Tarama kapsami raporda hic yazmadigi icin "· dosya var, cagrilmiyor" isareti kanit gibi okunuyor; gercekte yalnizca bir dizin altinda arandigi anlamina geliyor. · güven: dusuk

### /Volumes/ZA/Umuty/tools/qa/motor.py:95 — dar-kalip

**İddia:** Kunye "UC CAGRI BICIMI DE SAYILIR" diyor ama kodda yalnizca IKI desen uretiliyor: yol-dizesi ve autoload adi. Godot 4'te en yaygin bicim olan `class_name` kuresel erisimi (`UiKit.button(...)`) hic aranmiyor. Aracin "olu" dedigi sekiz modulun ALTISI class_name beyan ediyor.

**Kanıt:**

```
motor.py:95-98
    desenler = [re.compile(r"[\"'][^\"']*/%s\.gd[\"']" % re.escape(modul))]
    al = autoloadlar(oyun)
    if modul in al:
        desenler.append(re.compile(r"\b%s\s*\." % re.escape(al[modul])))
(iki desen; kunye satir 84-94 "UC CAGRI BICIMI DE SAYILIR" basligini tasiyor ve ucuncu olarak yine yol-dizesi varyantini sayiyor)

Olculdu: motor.py'yi ice aktarip olu liste hesaplandi ->
  ['anim_lod', 'art_director', 'debug_bus', 'locale_bus', 'manifest_registry', 'ses_katmani', 'stage_library', 'ui_kit']
Bunlarin class_name'leri (games/bibo-market/addons/umuty_engine/...):
  anim_lod
```

**Neden önemli:** Modulun idiomatik yolla (class_name) baglanmasi aracin raporunu DEGISTIRMEZ: modul calismaya baslasa bile "hicbir oyunda cagrilmiyor" demeye devam eder. motor.py'nin kendi kunyesi "Olcum aracinin kendi korlugu, olctugu kusurla ayni siniftandir" diyor; ucuncu bicim hala eksik. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/motor.py:118 — yarim-kapsam

**İddia:** Olculecek modul evreni TEK referans oyundan (bibo-market) aliniyor ama hukum kuresel veriliyor ("HICBIR OYUNDA CAGRILMAYAN MODUL"). Referans dizin bos/eksik olursa `--json` modu her oyun icin BOS sozluk basip 0 doner — sifir olcum, kusursuz rapor.

**Kanıt:**

```
motor.py:116-122
    hedefler = oyunlar()
    # Olculecek moduller: referans oyunun (bibo-market) motorundakiler.
    ref = moduller("bibo-market")
    tablo: dict[str, dict[str, bool]] = {}
    for o in hedefler:
        sahip = set(moduller(o))
        tablo[o] = {m: (m in sahip and cagriliyor_mu(o, m)) for m in ref}

motor.py:41-45 (dizin yoksa bos liste)
    d = KOK / "games" / oyun / "addons" / "umuty_engine"
    if not d.is_dir():
        return []

motor.py:124-126 — ref bos olsa bile JSON yolu erken donuyor, kapsam hic bildirilmiyor:
    if "--json" in sys.argv:
        print(json.dump
```

**Neden önemli:** Gorevdeki 11. desen: altkume taranip kuresel hukum verilmesi. Rapor hicbir yerde "su 27 modulden sunu olctum" demedigi icin, referans oyun degisir/yeniden adlandirilirsa --json tuketicisi bos tabloyu temiz sanir. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/olu_deger.py:36 — dar-kalip

**İddia:** Üye tanımı deseni yalnız `var` ve `@export ... var` ile BAŞLAYAN satırı görüyor; `static var` biçimi tamamen görünmez. Depoda 108 `static var` tanımı var ve hiçbiri incelenmiyor, hiçbiri sayılmıyor.

**Kanıt:**

```
Satır 36: `UYE = re.compile(r'^(?:@export[^\n]*\s+)?var\s+([A-Za-z_]\w*)', re.M)` — `static var _dusme_veri` satırı `static` ile başladığı için ne `^var` ne `^@export` dalını tutar. Ölçtüm (aracın kendi `_kaynaklar`/`_soy`/`UYE` kodunu çağırarak):
  oyun            incelenen_uye  static_var(GORULMEYEN)
  aurora-2048              109                     4
  bibo-bash                252                    15
  bibo-dash                219                    11
  bibo-market              155                    12
  bibo-tumble              187                    12
  card-royale              612 
```

**Neden önemli:** Aracın yakalamak için kurulduğu kusur sınıfı (`_style`: yazılıyor, birikiyor, kimse tüketmiyor) `static var` olarak yazılmış bir üyede aynen oluşabilir ve araç hiçbir şey demez. 108 üye kapsamın dışında ve çıktı bunu söylemiyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/olu_deger.py:129 — sifir-olcum-yesil

**İddia:** `tara()` hem 'ölü değer yok' hem 'oyun dizini yok / kaynak bulunamadı' durumunda boş liste döndürüyor, `main()` ikisini de '── <oyun>: temiz' diye basıyor. Rapor hiçbir yerde KAÇ üye incelendiğini yazmıyor, dolayısıyla sıfır aday ile mükemmel rapor ayırt edilemiyor.

**Kanıt:**

```
Satır 73-75: `kok = REPO / "games" / oyun` / `if not kok.is_dir(): return []`. Satır 127-130: `b = tara(oyun)` / `if not b: print(f"\n── {oyun}: temiz"); continue`. Satır 137: `return 0` — araç hiçbir koşulda hata kodu döndürmüyor. Ölçtüm: `tara("bibo-markat")` (tek harf yazım hatası) -> `[]`, yani main() '── bibo-markat: temiz' basar. Gerçek koşuda 'aurora-2048: temiz' satırı 109 üye tarandıktan sonra geliyor ama 109 sayısı çıktıda YOK; toplam 1906 üye taranıyor, rapor yalnız '23 aday' diyor.
```

**Neden önemli:** Oyun yeniden adlandırılır, taşınır ya da kaynak düzeni değişirse (ör. card-royale'de `scripts/main.gd` yok) araç kusursuz bir rapor üretir. 'Bir kapı yeşilse önce KAÇ ADAYIN kaçını ölçtüğünü sor' kuralının karşılığı bu araçta hiç basılmıyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/ortusme.py:51 — sessiz-yutma

**İddia:** Olmayan/yanlış yazılmış oyan adı returncode 0 ile dönüyor ve PASS sayılıyor: `kosu()` 'proje yok' için `return 0, [...]`, main ise yalnız `kod != 0` olduğunda kusur sayıyor.

**Kanıt:**

```
ortusme.py:29-31:
	    if not proj.is_dir():
	        return 0, ["proje yok"]
ve main:
	        kod, satirlar = kosu(o)
	        ozet = next((s for s in satirlar if "opak panel" in s), "(çıktı yok)")
	...
	        if kod != 0:
	            kotu += 1
Çıktı '(çıktı yok)' basıp özet satırında '8 oyun · 0 oyunda örtüşme' der ve `return 1 if kotu else 0` 0 döner. Kardeş araç aynı durumu `1, ["zaman aşımı"]` ile (satır 40) kusur sayıyor, yani asimetri dosyanın kendi içinde.
```

**Neden önemli:** Bir oyunun adı değiştiğinde ya da OYUNLAR listesi eskidiğinde araç o oyun için hiçbir şey ölçmez ve yine yeşil çıkar. 'Kaç adayın kaçı ölçüldü' sorusu çıktıda sorulmadığı için fark edilmez. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/ortusme.gd:53 — menuyu-olcmek

**İddia:** ortusme.gd `qa_play()`i HİÇ ÇAĞIRMIYOR — 40 kare bekleyip ANA MENÜNÜN Control'lerini ölçüyor. Künye HUD panellerinin müşteri sırasını örttüğünü ölçtüğünü söylüyor; menüden bu ölçülemez.

**Kanıt:**

```
Tüm dosyada qa_play/hide_menu/_menu geçmiyor (grep: HİÇ YOK). `_initialize()` ana sahneyi kurar, `_process` ise:
	func _process(_d: float) -> bool:
		_bekle -= 1
		if _bekle > 0:
			return false
		var adaylar: Array = []
		_topla(_m, adaylar)
Dahası `_topla` (satır 102) `c.is_visible_in_tree()` süzüyor: menü açıkken oynanış HUD'u ağaçta gizli olduğu için ADAY LİSTESİNE HİÇ GİRMİYOR. Yani ölçülen küme ile ölçülmek istenen küme KESİŞMİYOR.
```

**Neden önemli:** Bu, bu oturumda beş araçta doğrulanan kusurun en sert biçimi: çağrı hiç yok. Araç sekiz oyun için makul bir '%d opak panel · %d örtüşme · PASS' tablosu basıyor ve o tablo menü düğmeleri hakkında. Oynanış HUD'unun örtüşmesi — aracın tek varlık sebebi — hiç ölçülmemiş durumda. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/ortusme.gd:117 — bildirilen-alana-guvenmek

**İddia:** `_opak_zemini_var()` SINIF TİPİNE güveniyor: hiçbir şey boyamayan bir Button/Panel/ColorRect 'opak örten' sayılıyor. figureground.gd'nin ölçerek düzelttiği `_etkin_alfa` mantığı bu araca taşınmamış.

**Kanıt:**

```
ortusme.gd:117-121:
	func _opak_zemini_var(c: Control) -> bool:
		if c is Panel or c is PanelContainer or c is ColorRect or c is NinePatchRect:
			return true
		if c is Button or c is TextureRect:
			return true
Tek saydamlık süzgeci satır 102'de `c.modulate.a > 0.85` — yani figureground.gd:308-311'in 'bibo-bash'in VİNYETİ tam ekran bir ColorRect: rengi varsayılan BEYAZ (alfa 1,0), gerçekte boyadığı şey ise shader'ın köşe karartması... sinyal SABİTTİ, hiçbir şey ayırt etmiyordu' diye ölçtüğü KÖR mantığın aynısı. Düzeltilmiş sürüm figureground.gd:326-337'de duruyor (`color.a`, StyleBoxEmpty, St
```

**Neden önemli:** İki yönlü bozuluyor: hiçbir şey çizmeyen düğümler 'opak panel' sayısını şişiriyor (çıktının tek kapsam göstergesi o sayı) ve gerçekten var olmayan 'kısmi kesişme' bulguları üretip aracı gürültüye boğuyor — ki ilk sürümün sekizde sekiz FAIL vermesinin aynı sınıfı. Ayrıca ortusme.gd:98-101 yazarın figureground.gd'den desen taşıdığını söylüyor; taşınan `is_visible_in_tree` oldu, `_etkin_alfa` olmadı. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/oynanis.py:99 — sifir-olcum-yesil

**İddia:** `kare_al()` basari/basarisizlik donduruyor ama her iki cagri yerinde de SONUC ATILIYOR; basari satiri ISTENEN kare sayisini basiyor. screencap her seferinde bos donse (cihaz dusmesi, izin, <1000 bayt) tek PNG yazilmaz ve arac yine "✓ oyun — 31 kare" der.

**Kanıt:**

```
oynanis.py:61-66
def kare_al(yol: pathlib.Path) -> bool:
    ham = subprocess.run(["adb", "exec-out", "screencap", "-p"], capture_output=True)
    if ham.returncode != 0 or len(ham.stdout) < 1000:
        return False
    yol.write_bytes(ham.stdout)
    return True

oynanis.py:99-106 (iki cagri da donusu atiyor)
    kare_al(dizin / "00-menu.png")
    if dokun is not None:
        kabuk("shell", "input", "tap", str(dokun[0]), str(dokun[1]))
    for i in range(1, adet + 1):
        time.sleep(ara)
        kare_al(dizin / f"{i:02d}.png")
    kabuk("shell", "am", "force-stop", paket)
    print(f" 
```

**Neden önemli:** Gorevdeki 2. desen: sifir olcum yesil. Rapor satiri gerceklesen degil ISTENEN sayiyi bildiriyor; cikti dizinini acmayan okuyucu "31 kare alindi" sanir. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/oynanis.py:100 — menuyu-olcmek

**İddia:** Aracin amaci "OYNA'ya bastiktan sonraki ilk dakika" ama birincil dugmeye basildigini dogrulayan hicbir denetim yok: dokunma noktasi elle veriliyor ve dokunustan sonraki kareler 00-menu.png ile hic karsilastirilmiyor. Bayat/yanlis koordinat 31 adet AYNI menu karesi uretir ve arac ✓ der.

**Kanıt:**

```
oynanis.py:99-104
    kare_al(dizin / "00-menu.png")
    if dokun is not None:
        kabuk("shell", "input", "tap", str(dokun[0]), str(dokun[1]))
    for i in range(1, adet + 1):
        time.sleep(ara)
        kare_al(dizin / f"{i:02d}.png")

Koordinatlar kunyede sabit ornekler halinde duruyor (oynanis.py:27-29):
    python3 tools/qa/oynanis.py --oyun bibo-dash --dokun 540,2180
    python3 tools/qa/oynanis.py --oyun okey-classic --dokun 960,990 --bekle 34
Dosyada 00-menu.png ile sonraki kareler arasinda piksel/fark karsilastirmasi yapan hicbir kod yok (`00-menu` dizgesi yalniz satir 99'da g
```

**Neden önemli:** Araç on plan tuzagini (mCurrentFocus) kapatmis ama bir ust tuzagi acik birakmis: dogru UYGULAMANIN yanlis EKRANI olculebiliyor. his.py/gorunurluk.gd'de kullanilan iki gecisli piksel farki yontemi burada da uygulanabilirdi. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/oynanis.py:127 — sessiz-yutma

**İddia:** Kontakt sayfasi uretimi iki `magick` cagrisinin da donus kodunu atiyor ve sonra dosya yolunu KOSULSUZ basiyor. ImageMagick kurulu degilse ya da hata verirse hicbir dosya olusmaz, arac yine "kontakt sayfasi: <yol>" der.

**Kanıt:**

```
oynanis.py:117-127
    for i in range(0, len(kareler), sutun):
        grup = [str(k) for k in kareler[i:i + sutun]]
        ara = dizin / f"_satir{i}.png"
        subprocess.run(["magick", *grup, "-resize", "x300", "-background", "#111",
                        "+append", str(ara)], capture_output=True)
        satirlar.append(str(ara))
    subprocess.run(["magick", *satirlar, "-background", "#111", "-gravity", "west",
                    "-append", str(hedef)], capture_output=True)
    for s in satirlar:
        pathlib.Path(s).unlink(missing_ok=True)
    print(f"  · kontakt sayfasi: {hedef}
```

**Neden önemli:** Aracin TEK urunu bu sayfa (kunye: "Sayfaya bakmak otomatik bir olcutun goremeyecegi seyi gosterir"). Urun uretilmemisken uretildi raporlanirsa bakilmayan bir sayfa "bakildi" sayilir. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/perf.gd:346 — menuyu-olcmek

**İddia:** perf.gd'nin TEK menu nobetcisi `get_tree().paused` — ama hedef bes oyunun IKISINDE menu agaci hic duraklatmiyor. bibo-dash ve bibo-tumble menude otururken nobetci gecer, cizim cagrisi 8'in uzerinde olur (3B dunya perdenin arkasinda cizilmeye devam ediyor), `_gecerli = true` olur ve perf.py menuden alinmis bir butce tablosu basar.

**Kanıt:**

```
perf.gd:345-349
	if _f == 149:
		if root.get_tree().paused:
			print("[PERF] GECERSIZ: agac duraklatilmis — menude takilmis (bkz. tuzak 1)")

Ama duraklatma KOSULLU: games/bibo-dash/scripts/systems/game_shell.gd:296 (bibo-bash/market/tumble'da 286)
	get_tree().paused = bool(_cfg.get("pause_on_menu", false))

`pause_on_menu` depoda yalniz IKI yerde true: games/bibo-bash/scripts/main.gd:103 ve games/bibo-market/scripts/main.gd:930. bibo-dash (main.gd:842 GameShell.attach) ve bibo-tumble (main.gd:372) bu anahtari HIC gecmiyor -> varsayilan false -> menude agac DURAKLI DEGIL.

Dunyanin perdenin ar
```

**Neden önemli:** Gorev metninde tarif edilen kusurun birebir aynisi: arac menuyu olcup MAKUL bir tablo uretir. perf.gd'nin kendi tuzak-1 kunyesi (satir 8-15) tam bu kusura karsi yazildigini soyluyor, oysa nobetci bes oyunun ikisinde yapisal olarak kor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/perf.gd:77 — karsi-sinama-yok

**İddia:** Iki sondanin da menu nobetcisini KANITLAYAN bir karsi sinamasi yok: kusuru bilerek geri koyup aracin dustugunu goren bir anahtar bulunmuyor. Bu oturumda duzeltilen gorunurluk.gd'de bu anahtar var (QA_NO_PLAY).

**Kanıt:**

```
gorunurluk.gd:70-75
				# QA_NO_PLAY: menuyu BILEREK acik birakir — asagidaki
				# nobetcinin KARSI SINAMASI. Kanca olmadan sinama hicbir
				# seyi sinamaz (bir kez oyle yapildi ve "gecti" sandim).
				if OS.get_environment("QA_NO_PLAY") == "":
					n.call("qa_play")

perf.gd:77-87 ve donma.gd:61-67 ayni yerde kosulsuz cagiriyor:
	if _f == 10:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				n.call("qa_play")
`grep -c QA_NO_PLAY tools/qa/perf.gd tools/qa/donma.gd` -> ikisinde de 0.
```

**Neden önemli:** Nobetcinin kendisi sinanmadigi icin, yukaridaki iki kor noktanin (pause_on_menu=false) uretecegi sessiz yesil hic gorulmedi. Depo kurali "bir kusuru duzeltince ayni deseni her yerde ara" burada uygulanmamis. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/perf.py:61 — bildirilen-alana-guvenmek

**İddia:** Rapor basligi "profil=TELEFON" diyor ve telefon butcesini uyguluyor, ama night-hunt'ta QA_MOBILE'i okuyan hicbir kod yok: night-hunt'un mobil dali hic yok. Bes hedeften birinde `--masaustu` anahtari isilevsiz ve basliktaki profil etiketi yanlis.

**Kanıt:**

```
perf.py:60-63
    env = dict(os.environ, HOME=kum, NH_SEED="20260810")
    if mobil:
        env["QA_MOBILE"] = "1"
perf.py:89-91
    profil = "TELEFON" if mobil else "MASAUSTU"
    print(f"[perf] profil={profil}  butce: cizim <={CIZIM_TAVAN} ...")

QA_MOBILE'i okuyan tek yer device_profile.gd:
  games/{aurora-2048,bibo-bash,bibo-dash,bibo-market,bibo-tumble,card-royale}/scripts/systems/device_profile.gd:35
	return OS.has_feature("mobile") or (OS.get_environment("QA_MOBILE") if OS.is_debug_build() else "") != ""

`find games/night-hunt -name "device_profile*"` -> bos.
`grep -rn 'has_feature("m
```

**Neden önemli:** perf.gd'nin 4. tuzagi (satir 30-33) "masaustu sayisina bakip telefon icin karar verilemez — ayni sahne masaustunde 6150, telefonda 2217" diyor. night-hunt satirinda tam olarak bu yapiliyor ve basligi TELEFON diyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/perf.py:68 — sessiz-yutma

**İddia:** perf.gd, qa_play kancasi bulunamadiginda bir not basiyor ama perf.py'nin cikti okuyucusu yalnizca iki on-eki tanidigi icin bu not RAPORA HIC ULASMIYOR. Ayrica qa_play'in ISE YARADIGI hic dogrulanmiyor — ilk bulunan dugume cagrilip `break` ediliyor.

**Kanıt:**

```
perf.gd:77-87
	if _f == 10:
		var bulundu := false
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				n.call("qa_play")
				bulundu = true
				break
		if not bulundu:
			print("[PERF] not: qa_play kancasi yok — oyun menusuz varsayildi")

perf.py:68-76
        for satir in (r.stdout or "").splitlines():
            if satir.startswith("[PERF] GECERSIZ"):
                ...
            if satir.startswith("[PERF] cizim="):

"[PERF] not:" ile baslayan satir her iki suzgece de takilmaz, sessizce atilir. perf.py'nin tablosunda bu uyariyi gosteren hicbir ala
```

**Neden önemli:** "Oyun menusuz varsayildi" varsayimi yanlissa (bir oyunun kabugu yeniden adlandirilir ya da kanca silinirse) rapor bunu SOYLEMEDEN menu tablosunu basar. Sonda konusuyor, kosucu dinlemiyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/perf.py:108 — sinira-yapismis-olcum

**İddia:** `cpu_ms` KAPISI yuku degil VSYNC PERIYODUNU olcuyor. perf.gd vsync'i ve fps sinirini kaldirmiyor, bes projenin hicbiri vsync_mode/max_fps ayari icermiyor (Godot varsayilani: vsync acik), dolayisiyla `_t += d` ile toplanan delta ekran tazeleme periyoduna cakili. Esik KARE_MS = 16.67 ise tam olarak 60 Hz periyodunun kendisi.

**Kanıt:**

```
perf.py:48  KARE_MS = 16.67           # 60 Hz butcesi
perf.py:108-109
        if ms > KARE_MS:
            ihlal.append(f"kare {ms:.1f}>{KARE_MS} ms")

Olculen sayinin kaynagi perf.gd:386-394
	if _f > 150:
		_t += d
		_n += 1
	...
			(_t / _n) * 1000.0, _n / _t])
perf.gd'de ne `Engine.max_fps` ne `window_set_vsync_mode` geciyor.

Ayni depoda DOGRU yapan sonda var — tools/qa/probe.gd:48-51:
	# SERBEST KOSU: vsync ve fps siniri kalkmazsa her sahne 60 fps olculur ve
	# aralarindaki maliyet farki GORUNMEZ olur — olcumun tum anlami kaybolur.
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(
```

**Neden önemli:** Kapi ya hep gecer (120 Hz ekranda 8,33 ms) ya da pencere arkaya dustugu an oyunla ilgisiz bir sebeple duser (7,5 FPS -> 133 ms). Iki durumda da raporlanan sayi oyunun maliyeti DEGIL. perf.py:43-45 bu sayiyi kapiya sokmayi bir duzeltme olarak kutluyor; aslinda olculmeyen bir buyuklugu kapiya sokmus. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/pitchdir.py:28 — sessiz-yutma

**İddia:** ffmpeg hatasi hic denetlenmiyor (ne `check=True`, ne `returncode`): bos stdout → bos dizi → `analyze` None doner → dosya tablodan SESSIZCE dusulur. Arac ayrica hicbir cikis kodu uretmiyor; hic olcum yapilmamis bir kosu, mukemmel bir kosudan ayirt edilemez.

**Kanıt:**

```
pitchdir.py:28-33 `raw = subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-i", path, ...], capture_output=True).stdout` (returncode okunmuyor, stderr atiliyor) → pitchdir.py:34-37 `a.frombytes(raw[: len(raw) // 2 * 2])` / `n = len(a)` / `if n < 2205:` / `return None`. Cagri tarafi: pitchdir.py:51-53 `r = analyze(p)` / `if r is None:` / `continue`. Dosya 57. satirda bitiyor; `sys.exit` / `return` / PASS-FAIL hukmu yok. Baslik satiri (pitchdir.py:49) her kosuda analiz OLMADAN basiliyor.
```

**Neden önemli:** scripts/generate_night_hunt_audio.py:279 bu araca dayanıyor: '# Dalga baslangici YUKSELIR, oyun sonu INER. Bu ayrimi pitchdir.py olcer.' Ureticinin sozlesmesini dogrulayan nobetci, dosya bulunamadiginda ya da ffmpeg yoksa bos bir tablo basip sessizce gecer — yani 'perde yonu dogru' kaydi sifir olcumden de uretilebilir. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/pitchdir.py:56 — karsi-sinama-yok

**İddia:** 1.25 / 0.8 esikleri dogrulanmamis ve asimetrik; 'duz' bandi (0.8–1.25) hem gercek notr sesi hem OLCULEMEMIS sesi kapsiyor. Bilinen-yukselen ve bilinen-alcalan bir ciftle aracin ayirt ettigini gosteren hicbir sinama yok.

**Kanıt:**

```
pitchdir.py:55-56 `ratio = (a1 + 1e-6) / (a0 + 1e-6)` / `yon = "YÜKSELEN" if ratio > 1.25 else ("ALÇALAN" if ratio < 0.8 else "düz")`. Esiklerin nereden geldigi kunyede (pitchdir.py:1-15) yazilmamis. Ayrica DC kaymasi olan bir sinyalde `(samples[i - 1] < 0) != (samples[i] < 0)` (satir 23) hic tetiklenmez → a0 = a1 = 0 → ratio tam 1.0 → 'duz' basilir; yani olculemeyen durum notr sonuc gibi gorunur.
```

**Neden önemli:** Nobetciyi kanitlayan sinama olmadigi icin 1.25/0.8 bandinin gercek jingle'lari ayirdigi bilinmiyor; esikler ZCR'nin gurultu/tini duyarliligina gore degil tahminle secilmis. 'Duz' ciktisi iki farkli anlam tasiyor ve okuyan ikisini ayirt edemiyor. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/polish.py:55 — kunye-kod-farki

**İddia:** Kunye `detay_yogun` hedefini 0.06-0.20 diye yaziyor, ESIKLER 0.22 kullaniyor. Ayrica `derinlik` TUM kareyi olcerken diger bes gosterge `_oyun_alani` kirpiginda (yuzde 28-90) olculuyor; tek tabloda iki farkli kadraj var.

**Kanıt:**

```
polish.py:20 (kunye)  "Ticari kareler dar bir bantta durur; hedef 0.06-0.20."
polish.py:55            ("detay_yogun", 0.06, 0.22),

polish.py:67-71
def _oyun_alani(path: str) -> Image.Image:
    """HUD seritlerini disarida birak: ust %28 ve alt %10 arayuz olabilir."""
    ...
    return im.crop((0, int(h * 0.28), w, int(h * 0.90)))
polish.py:153-156 (derinlik — kirpiksiz tam kare)
    im = Image.open(path).convert("RGB")
    w, h = im.size
    uzak = im.crop((0, int(h * 0.30), w, int(h * 0.48))).resize((120, 60))
    yakin = im.crop((0, int(h * 0.66), w, int(h * 0.88))).resize((120, 60))
polis
```

**Neden önemli:** Kunyeyle kodun farki, altı ay sonra hangi esigin gecerli oldugunu belirsiz birakir; iki kadraj ise "derinlik" ile "detay" sayilarinin ayni bolgeyi anlattigi izlenimini verir, oysa vermiyorlar. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/polish.py:93 — dar-kalip

**İddia:** Kenar olcumu PIL `FIND_EDGES` ile yapiliyor ve PIL bu filtrede 1 piksellik CERCEVEYI kaynak degeriyle birakiyor. Sonuc: tamamen duz bir goruntu bile `detay_yogun = 0.0125` veriyor ve hayali kenarlarin TAMAMI cevre bandina dustugu icin `detay_egimi` tek yonlu olarak dusuyor. Kunye "Sobel" diyor, kod Sobel degil.

**Kanıt:**

```
polish.py:92-93
def _kenar(im: Image.Image) -> Image.Image:
    return im.convert("L").filter(ImageFilter.FIND_EDGES)
polish.py:18 (kunye)  "detay_yogun   Sobel kenar yogunlugu."

Olculdu (/usr/bin/python3, PIL 11.3.0):
  Image.new("L",(40,40),180).filter(FIND_EDGES) -> kose piksel 180, ust kenar [180,180,...], ic piksel 0
  ">34" sayisi: 156/1600; ic bolgede (1,1,39,39): 0/1444
  Duz 1080x1920 goruntu, polish.py'nin kendi 320x320 akisiyla:
     detay_yogun = 0.01246   m_yogun = 0.0   c_yogun = 0.01661   egim = 0.0
320x320'de cerceve = 4*320-4 = 1276 piksel; hepsi cevre bandinda (76800 piksel)
```

**Neden önemli:** Gorevdeki 6. desenin akrabasi: bedel/sinyal yanlis bolgede olculup kayboluyor. Burada tersi — cerceve artefakti yalnizca cevre bandini sisirip merkez/cevre oranini sistematik olarak 1.15 esiginin ALTINA cekiyor, yani "dikkat yonlendirme yok" yanlis alarmi uretme egilimi var. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/polish.py:248 — sessiz-yutma

**İddia:** Basarisiz gostergeleri sayip ekrana basiyor, ama cikis kodu HER ZAMAN 0. Dosya hic yoksa bile (satir 231-233) kotu artar ve yine 0 donulur. Herhangi bir kabuk/CI tuketicisi icin arac hep yesil.

**Kanıt:**

```
polish.py:229-233
    for p in argv:
        if not Path(p).exists():
            print("%-26s (dosya yok)" % Path(p).name)
            kotu += 1
            continue
polish.py:247-248
    print("\ntoplam basarisiz gosterge: %d" % kotu)
    return 0

Karsilastirma: perf.py:122 `return 1 if kotu else 0`, his.py:328 `return 1 if kotu else 0`, donma.py:116 `return 1 if kusur else 0`.
```

**Neden önemli:** `python3 tools/qa/polish.py kare.png && echo PASS` her zaman PASS basar; var olmayan bir dosya yolu bile yesil doner. docs/AAA_GORSEL_PLANI.md:75 bu araci "her adim ONCE olculur" zincirinin parcasi yapiyor — zincirde cikis kodu okunuyorsa olcum hic kapi degil. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:184 — dar-kalip

**İddia:** Paket icerigi denetimi YALNIZ birebir `exclude_filter=""` dizesini reddediyor; mesajin kendisi beklenen degeri yaziyor ama kod onu hic dogrulamiyor. Bos olmayan ama yanlis bir suzgec kapidan gecer.

**Kanıt:**

```
release_gate.py:183-186 `metin = f.read_text(encoding="utf-8")` / `if 'exclude_filter=""' in metin:` / `hata(f"{oyun}/export_presets.cfg — `exclude_filter` boş; docs/store/tests "` / `     f"pakete girer. Beklenen: \"tests/*,docs/*,store/*,*.md\"")`. Yani `exclude_filter="*.tmp"` ya da `exclude_filter="docs/*"` (tests ve store eksik) tam gecer. Ayrica denetim ON AYAR BASINA degil dosya genelinde: ayni dosyada ucu bos olmayip biri bos olsa yakalanir, ama ucunden ikisi YANLIS olsa hic yakalanmaz. Kardes denetim bu dersi zaten ogrenmis: release_gate.py:214-217 '# ON AYAR BASINA bakilir, dosya gen
```

**Neden önemli:** Olay bedeli olculmus (release_gate.py:175-177): 259 ekran goruntusu pakete giriyordu, ~84 MB. Bugun sekiz oyunun 24 on ayarinda da deger dogru (`exclude_filter="tests/*,docs/*,store/*,*.md"`), yani kapi yesil; ama koruma 'bos mu' sorusundan ibaret. Ustelik marka adli 12 ekran goruntusu tam o `docs/` agacinda duruyor — suzgecin dogru kalmasi marka riskini de tasiyor. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:400 — kunye-kod-farki

**İddia:** Marka denetimi DOSYA ADLARINA/YOLLARINA hic bakmiyor; yalnizca `scripts/**/*.gd` ve `store/*.md` dosyalarinin ICERIGINI okuyor. Oysa `MARKALAR_TANIMLAYICI` listesi tam olarak dosya adlari icin yazilmis ve kunyesi bu kusuru 'duzeltildi' gibi anlatiyor.

**Kanıt:**

```
Kapsam: release_gate.py:397-401 `hedefler: list[Path] = []` / `for oyun in OYUNLAR:` / `kok = KOK / "games" / oyun` / `hedefler += list((kok / "scripts").rglob("*.gd")) if (kok / "scripts").is_dir() else []` / `hedefler += list((kok / "store").glob("*.md")) if (kok / "store").is_dir() else []` — `.tscn`, `.tres`, `tests/`, `project.godot` ve DOSYA ADLARI yok. Kunye iddiasi: release_gate.py:60-66 `#     scenes/Magic.tscn · scenes/SkipBo.tscn · scenes/Phase10.tscn` / `#     scripts/games/cardcrawl/ · scenes/Spire.tscn` / `# Yani araç "Magic: The Gathering" yazan bir satırı yakalıyor ama` / `# `M
```

**Neden önemli:** Kunye kendi dersini release_gate.py:127-129'da yaziyor: 'Yorum duzeltmenin YAPILDIGINI soyluyordu; kod yapmamisti. Belgelenmis ama uygulanmamis bir kural, hic olmayandan daha tehlikelidir — okuyan kisi korundugunu sanir.' Ayni hata tanimlayici listesinde tekrarlanmis: terimler eklendi, ama arama yuzeyi (dosya adlari) eklenmedi. Marka ihlalinin yaptirimi uygulama kaldirma ve gelistirici hesabi kapatma; 'kasitli kopya' delili olarak gosterilecek sey tam da marka adli dosyalardir. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:418 — yarim-kapsam

**İddia:** Magaza metni dali YALNIZ `MARKALAR` listesini geziyor; `MARKALAR_TAM_KELIME` ('UNO') ve `MARKALAR_TANIMLAYICI` magaza metninde HIC aranmiyor. Yani tam-kelime esleyicinin yazilma sebebi olan terim, en yuksek riskli yuzeyde denetlenmiyor.

**Kanıt:**

```
release_gate.py:418-421 (.md dali) `for terim in MARKALAR:` / `if terim.lower() in satir.lower():` / `hata(f"{f.relative_to(KOK)}:{i} — mağaza metninde marka: {terim}")` / `continue` — ardindan .gd dali release_gate.py:422 `for terim in MARKALAR + MARKALAR_TAM_KELIME + MARKALAR_TANIMLAYICI:`. `MARKALAR_TAM_KELIME = ["UNO"]` (release_gate.py:52) ve gerekcesi release_gate.py:44-51: 'Mattel markasi olarak "UNO" urun adidir ve metinde BUYUK HARFLE, tam kelime olarak gecer. Bu yuzden ayri ve dar bir kuralla araniyor: esleme kaybi yasamadan yanlis alarm kesiliyor.' Tam-kelime kalibi (release_gate.py
```

**Neden önemli:** Denetimin kendi olayi 'MAGAZA METNINDE' marka bulundugunu soyluyor (release_gate.py:392-393). Yanlis alarm korkusuyla kapatilan kapsam, yanlis alarmi cozen arac yazildiktan SONRA geri acilmamis. Bugun sekiz oyunun 40 listeleme dosyasinda buyuk harfli tam kelime 'UNO' gecse kapi sessiz kalir. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:482 — yarim-kapsam

**İddia:** Yanlis beyan denetimi yalnizca Turkce/Ingilizce kalibi ariyor ve buyuk-kucuk harfe duyarli. Olculdu: 40 listeleme dosyasinin 32'si 'reklam yok' beyani tasiyor, kalip bunlarin yalniz 8'ini goruyor; 'satin alma yok' beyani 7 dosyada var, kalip 3'unu goruyor.

**Kanıt:**

```
release_gate.py:480-487 `for liste in (KOK / "games" / oyun / "store").glob("LISTING*.md"):` / `metin = liste.read_text(encoding="utf-8")` / `if servis and ("Reklam yok" in metin or "No ads" in metin):` / `hata(...)` / `if magaza and ("satın alma yok" in metin or "no in-app purchases" in metin):`. Gercek metinler (olculdu): `Keine Werbung. Keine In-App-Käufe. Keine Internetverbindung nötig.` · `Sin anuncios. Sin compras integradas. No requiere conexión a internet.` · `Aucune publicité. Aucun achat intégré. Aucune connexion internet requise.` · TR'de kalibin gormedigi bir bicim: `56 kart oyunu 
```

**Neden önemli:** Denetimin varlik sebebi tam bu an: `SERVIS_BAGLI`/`MAGAZA_BAGLI` true yapildigi GUN magaza metni de guncellenmis olmali. O gun kapi 8 dosyayi isaretler, 24 yanlis beyani gecirir ve '[kapı] -> AÇIK' basar. Yaptirim mağaza tarafindadir ve hukuki; bes dilin ucu hic denetlenmiyor. Bugun bayraklarin ikisi de sekiz oyunda `false` (ad_bus.gd:37 / iap_bus.gd:39), yani kusur henuz sessiz ama tam yayin aninda patlar. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:502 — dar-kalip

**İddia:** QA kancasi denetimi SABIT sekiz adlik bir izin listesine dayaniyor ve liste zaten sapmis: `DASH_SEED` gercek bir QA kancasi olarak oyun kodunda duruyor ama listede yok.

**Kanıt:**

```
release_gate.py:502-504 `kancalar = ["QA_EXPO", "QA_SUN", "QA_MOBILE", "DASH_DIST", "TUMBLE_COURSE",` / `            "NH_QA_AIM", "NH_SEED", "NH_WAVE"]` / `desen = re.compile(r'OS\.get_environment\("(' + "|".join(kancalar) + r')"\)')`. Listede olmayan gercek kanca: games/bibo-dash/scripts/main.gd:917 `var _td := (OS.get_environment("DASH_SEED") if OS.is_debug_build() else "")`. Ayrica esleme ayni satirda koruma ariyor: release_gate.py:513 `if desen.search(satir) and "is_debug_build" not in satir:` — cok satirli bir `if OS.is_debug_build():` blogu yanlis alarm uretir, satir sonuna yazilmis bir 
```

**Neden önemli:** Kunye (release_gate.py:497-500) olayi anlatiyor: TUMBLE_COURSE tum bolumleri kalici aciyordu, NH_QA_AIM nisani devraliyordu, DASH_DIST mesafeyi ileri sariyordu — hepsi yayin kodunda. Yeni bir kanca eklendiginde kapiyi guncellemek ELLE bir adim ve bir kez ATLANMIS. DASH_SEED bugun korumali, ama korumasi kaldirilsa kapi hic ses cikarmaz. Dogrusu: izin listesi yerine `OS.get_environment(` cagrilarinin TUMUNU tarayip korumasiz olani bildirmek. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:662 — sifir-olcum-yesil

**İddia:** `denetim_listeleme_uzunlugu` baslik kalibini bulamadigi dosyayi SESSIZCE atlıyor, sonra kosulsuz 'TUM kisa aciklamalar 80 karakter sinirinda' diye evrensel bir iddia basiyor. Kac dosyanin olculdugu hicbir yerde yazmiyor.

**Kanıt:**

```
release_gate.py:651-663 `m = _re.search(baslik + r"[^\n]*\n+([^\n]+)", t, _re.I)` / `if not m:` / `    continue` / `satir = m.group(1).strip()` / `if len(satir) > 80:` / `kotu.append(...)` / `if kotu:` / `for k in kotu: hata(k)` / `hata("mağaza kısa açıklaması 80 karakteri aşıyor — yükleme anında reddedilir")` / `else:` / `bilgilendir("listeleme: tüm kısa açıklamalar 80 karakter sınırında")`. Baslik kalibi bes sabit ifadeye bagli (release_gate.py:644-645: `Kısa açıklama|Short description|Kurzbeschreibung|Descripción corta|Description courte`). Olculdu: bugun 40 dosyanin 40'i kalibi esliyor — y
```

**Neden önemli:** Kunye bu kusurun bir onceki surumunu olcmus (release_gate.py:633-635): '40 listeleme dosyasinin 11'i siniri asiyordu — biri 87 karakterdi. Dosyalarin kendi basligi "80 karakter" diyordu ama kimse saymamisti. Kapi da yalniz dosyanin VAR olduguna bakiyordu.' Yeni surum sayiyor ama kac tanesini saydigini soylemiyor; bir baslik yeniden yazildiginda (orn. 'Kisa tanitim') o dosya sessizce dusar ve kapi yine 'tum' der. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:721 — sessiz-yutma

**İddia:** Derleme denetimi iki yoldan da kapiyi ACIK birakiyor: `derleme.py` yoksa HICBIR IZ BIRAKMADAN donuyor, kosarken herhangi bir istisna (orn. 900 sn zaman asimi) olursa yalnizca engellemeyen 'bilgi' notu dusuyor. Ayni dosyadaki kardes denetim tam tersini yapiyor.

**Kanıt:**

```
release_gate.py:720-728 `yol = KOK / "tools" / "qa" / "derleme.py"` / `if not yol.is_file():` / `    return` / `try:` / `r = subprocess.run([sys.executable, str(yol)], capture_output=True, text=True, timeout=900)` / `except Exception as ex:` / `bilgilendir(f"derleme denetimi çalıştırılamadı: {ex}")` / `return`. Karsilastirma — ayni dosya, dogru davranis: release_gate.py:796-799 `yol = KOK / "tools" / "qa" / "anahtar.py"` / `if not yol.is_file():` / `sorunlar.append("anahtar.py bulunamadı — eksik çeviri anahtarı denetimi koşamıyor")` / `return`. `bilgi` listesi engellemiyor: release_gate.py:154
```

**Neden önemli:** Kunye bu denetimin ayri durma gerekcesini soyle yaziyor (release_gate.py:717-718): 'Kapida testlerden ayri durmasi sart: testler asilirsa kapi hic sonuca varamaz, bu denetim ise varir.' Zaman asimina dusen bir derleme kosusu, kapinin 'varacagi sonuc'u ACIK yapiyor — kendi gerekcesinin tam tersi. Derlenmeyen oyun acilmaz; bu, kapinin en sert denetimi olmasi gerekirken en kolay buharlasani. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:1333 — sinira-yapismis-olcum

**İddia:** 'Ciktiya bakan' hedef SDK denetimi BAYAT paketleri okuyor ve bunu soylemiyor. Olculdu: `/Volumes/ZA/.umuty-qa/build/` altindaki sekiz APK'nin hepsi 2026-09-24 tarihli, en yeni oyun kaynagi ise 2026-10-10. Kaynakla kiyas ya da yas uyarisi yok.

**Kanıt:**

```
release_gate.py:1333-1348 `paketler = sorted((KOK.parent / ".umuty-qa" / "build").glob("*.apk")) \` / `    if (KOK.parent / ".umuty-qa" / "build").is_dir() else []` / `if not paketler:` / `bilgilendir("elde derlenmiş APK yok: ayar doğru görünüyor ama ÜRETİLEN paketin hedefi doğrulanmadı")` / `return` / `for apk in paketler:` / `r = subprocess.run([aapt, "dump", "badging", str(apk)], capture_output=True, text=True)` / `m = re.search(r"targetSdkVersion:'(\d+)'", r.stdout)` / `if m is None: continue` — mtime okunmuyor, `r.returncode` denetlenmiyor. Olculen tarihler: aurora-2048.apk · bibo-bash.ap
```

**Neden önemli:** Denetimin tum gerekcesi release_gate.py:1288-1291'de: 'Bu yuzden denetim DOSYAYA DEGIL CIKTIYA bakar ... "ayar dogru" demek "paket dogru" demek degildir ve metin bunu acikca yazar.' Metin bunu yaziyor ama BAYATLIK icin yazmiyor: 16 gun once uretilmis bir pakete bakip 'uretilen pakette targetSdk dogru' demek, 'ayar dogru' demekten daha guvenli degil. Ayni dosyada ekran kareleri icin tam bu tazelik denetimi var (`denetim_magaza_tazeligi`, release_gate.py:1366) — kardes desen APK'ye tasinmamis. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:1447 — olu-kosul

**İddia:** `denetim_guvenli_alan`in IKINCI denetimi ULASILAMAZ: `elif` dali `not paylar` sartini tasiyor, ama hemen ustteki `if not paylar:` o durumu zaten tuketmis. Kunyede 'iki sey aranir' diye yazilan ikinci sinama hicbir kosulda tetiklenemez.

**Kanıt:**

```
release_gate.py:1437-1449 `paylar = ust_only = False` / `for gd in kok.glob("scripts/**/*.gd"):` / `if "paylar(" in icerik: paylar = True` / `if "ust_bosluk(" in icerik: ust_only = True` / `if not paylar:` / `hata(f"{oyun} — hiçbir betik `SafeArea.paylar()` çağırmıyor; ...")` / `elif yatay and ust_only and not paylar:` / `hata(f"{oyun} — YATAY oyun yalnız `ust_bosluk()` kullanıyor; ...")`. `elif`e ulasmanin tek yolu `paylar == True`; dalin kendi sarti `not paylar` istiyor → hep False. Kunye iddiasi release_gate.py:1414-1417: '`İki şey aranır: 1. ... en az bir `paylar(` çağrısı var mı. 2. YATAY
```

**Neden önemli:** Denetim, §99-§100'de ÖLÇÜLEREK bulunmus bir kusurun (yatay oyunlarda yalnizca ust_bosluk kullanilmasi; iPhone 18 Pro'da sol 111,0 / sag 111,0 birim pay kaybi) geri gelmesini engellemek icin yazilmis. Nobetci hic ates edemiyor: kusur aynen geri konsa (bir oyunda paylar() birakilip yanlar ust_bosluk ile idare edilse) kapi sessiz kalir. Olculdu: sekiz oyunun hepsi scripts/ altinda `paylar(` cagiriyor, yani bugun hep ilk dala girip `elif`e hic ulasilmiyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:1515 — dar-kalip

**İddia:** `denetim_veri_cevirisi`nin JSON gezgini DIZI ICINDEKI DIZELERI tumuyle dusuyor: liste dalinda `_gez(v)` cagriliyor, ama `v` bir `str` ise ne dict ne list dalina girer ve hicbir sey yapilmaz. Kunyenin bas ornegi tam bu bicimde.

**Kanıt:**

```
release_gate.py:1507-1517 `def _gez(x) -> None:` / `if isinstance(x, dict):` / `for k, v in x.items():` / `if isinstance(v, str):` / `if len(v) > 2 and (set(v) & TR_HARF) and v not in anahtarlar:` / `eksik.append(f"{k}={v[:34]}")` / `else:` / `_gez(v)` / `elif isinstance(x, list):` / `for v in x:` / `_gez(v)` — liste elemani str oldugunda `_gez("HIZ")` hicbir dala girmez. Kunyenin bas ornegi (release_gate.py:1457-1458): 'Perk sutunu daha da kotuydu: "BALANCED" (sozlukte olan) ile "HIZ", "KOMBO", "MENZIL" (olmayan) YAN YANA duruyordu' — perk listesi dizi-icinde-dize bicimi. Olculdu: bugun `game
```

**Neden önemli:** Denetim, 'hicbir aracin goremedigi' kor noktayi kapatmak icin yazilmis (release_gate.py:1464-1467) ama kendisi de bir kor nokta tasiyor. Icerik buyurken bir ad listesi diziye tasinirsa (`"perkler": ["HIZ", "KOMBO"]`) kapi hic ses cikarmaz ve kunyenin anlattigi olay AYNEN geri gelir. Duzeltme tek satir: liste dalinda `str` elemanlari da ayni esikle denetlemek. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/release_gate.py:1567 — sifir-olcum-yesil

**İddia:** Kapi '[kapı] tüm denetimler geçti' ve '-> AÇIK' basiyor ama HICBIR denetim kac adaya baktigini bildirmiyor. En az on denetim dosya/klasor yoksa sessizce `continue`/`return` ediyor, yani 'gecti' ile 'hic bakilmadi' ayni cikti.

**Kanıt:**

```
release_gate.py:1546-1569 `    fn()` / ... / `if sorunlar or sahip_isi:` / `print("[kapı] -> DURDU")` / `return 1` / `print("[kapı] tüm denetimler geçti")` / `print("[kapı] -> AÇIK")` — kapsam/sayac yok. Sessiz atlama ornekleri: release_gate.py:163-164 `if not f.is_file(): continue` (imzalama parolasi) · :181-182 (paket icerigi) · :209-213 (lisans metni, iki ayri continue) · :256-257 (android sablonu) · :288-289 (doku ayari) · :332-333 (yonelim) · :382-383 (listeleme dilleri) · :457-458 (lisans kaydi) · :616-617 (icerik verisi) · :721-722 (derleme, iz birakmadan) · :930-931 ve :944-945 (yaziti
```

**Neden önemli:** 31 denetimin cogu 'dosya varsa bak' bicimindedir; bir yeniden duzenleme `store/` ya da `assets/` yolunu kaydirsa kapi bir satir bile uyarmadan ACIK der. Bu dosya kendisini soyle tanimliyor (release_gate.py:19): 'Bu bir test degil, KAPIDIR: gecmeden yayina cikilmaz.' Bir kapi yesilse ilk soru 'kac adayin kacini olctun' olmali; cikti bu soruya cevap vermiyor. Ucuz duzeltme: her denetimin (incelenen, atlanan) sayisini toplayip ozetin ustunde basmak, ve 0 aday inceleyen bir denetimi bulgu saymak. · güven: orta

### tools/qa/renk.py:76 — karsi-sinama-yok

**İddia:** Kunye "Fazla genis olup olmadigi KARSI SINAMAYLA denetlenir (--kendini-sina)" diyor; ama dort sinama govdesinin hicbirinde ikinci-isaret listesindeki bir jeton (oran/frac/%d/size.x) YOK. Saf ihlal sinamasi tanim geregi hicbir jeton icermedigi icin asiri genisligi olcemez.

**Kanıt:**

```
tools/qa/renk.py:76-77 ->
# Liste bunlarla genişletildi. Fazla geniş olup olmadığı KARŞI SINAMAYLA
# denetlenir (`--kendini-sina`): saf bir ihlal hâlâ yakalanmalı.

Sinama govdeleri (227-267): SINAMA_IHLAL_COK/TEK/ICICE ve SINAMA_TEMIZ. Hepsinde kosul degiskeni `iyi`/`sayi`; hicbirinde `oran`, `frac`, `%d`, `size.x` gecmiyor.
OLCTUM (python3 -I tools/qa/renk.py --kendini-sina): 4/4 ✓, "[renk] -> TEMİZ".
```

**Neden önemli:** Nobetcinin ates ettigi kanitlanmis, KORLESMEDIGI kanitlanmamis. Eksik sinama tam olarak yukaridaki bulguya izin veren sinama: `if oran > 0.5: c = yesil else: c = kirmizi` + sabit simge govdesi eklenseydi sinama DUSERDI. · güven: yuksek

### tools/qa/renk.py:78 — gevsek-suzgec

**İddia:** IKINCI_ISARET deseni o kadar genis ki `\boran\b`, `\bfrac\b` ve `%d` bloğun KENDI KOSULUNU esliyor. Olctum: 10 kirmizi+yesil bloktan 8'i "ikinci isaret tasiyor" diye susturuluyor; night-hunt can cubugu bloğu yalnizca kosulundaki `oran` kelimesi yuzunden temiz sayiliyor, gercek ikinci isaret (cubuk uzunlugu, cerceve) taranan pencerenin DISINDA kaliyor.

**Kanıt:**

```
tools/qa/renk.py:78-82 ->
IKINCI_ISARET = re.compile(
    r'\btr\(|\.text\b|ikon\(|icon\b|texture\b|\bshape\b|border_width|'
    ... r'draw_string|%\+d|%d|size\.x|size\.y|\bfrac\b|\boran\b|'
    r'draw_rect\([^)]*false', re.I)

OLCTUM (renk modulunu ice aktarip her blogun eslesen jetonunu yazdirdim):
  games/night-hunt/scripts/ui/hud.gd:124 | ikinci-isaret: 'oran'
  blok:  if oran > 0.5:
             ct = Color("#F2C230").lerp(Color("#4CAF50"), clampf((oran - 0.5) * 2.0, 0.0, 1.0))
         else:
             ct = Color("#E5484D").lerp(Color("#F2C230"), clampf(oran * 2.0, 0.0, 1.0))
Gercek iki
```

**Neden önemli:** Kirmizi-yesil durum rengi yazan her GDScript bloğu kosulunda dogal olarak `oran`/`frac` ya da bicimde `%d` tasir. Yani nobetci, sabit boyutlu bir simgeyi yalnizca renkle ayiran GERCEK bir ihlali de susturur — kalip korlugu cok satirli if/else tarafinda kapatilmis ama ikinci-isaret tarafinda acik. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/ses_olcum.py:78 — dar-kalip

**İddia:** Ambiyans suzgeci YALNIZ `amb_` on ekini ve `/ambien` yolunu taniyor. night-hunt'in gece ortam yatagi `gece_ortam.ogg` duz bir klasorde ve TURKCE adli oldugu icin 'sfx' siniflaniyor ve -15 LUFS hedefine vuruluyor — dogru hedef -22, yani 7 LU yanlis esik.

**Kanıt:**

```
ses_olcum.py:73-82 `def kategori(p)` / `s = str(p).lower()` / `if "/music" in s: return "müzik"` / `if "amb_" in p.name.lower() or "/ambien" in s: return "ambiyans"` / `if "/jingle" in s: return "jingle"` / `return "sfx"`. Gercek dosya: `games/night-hunt/assets/audio/gece_ortam.ogg` — yolda '/music', '/ambien', '/jingle' yok; adda 'amb_' yok → 'sfx'. Hedefler: ses_olcum.py:62 `"sfx": (-15.0, 2.0)` · ses_olcum.py:67 `"ambiyans": (-22.0, 2.0)`. night-hunt'in ses klasorunde HIC alt klasor yok (`ls games/night-hunt/assets/audio/` → 16 .ogg duz duruyor).
```

**Neden önemli:** Kunye (ses_olcum.py:43-53) karma hiyerarsisini aracin omurgasi sayiyor: 'geri bildirim en onde, muzik altinda, ambiyans en altta'. Ortam yatagi 7 LU yukari cekilmeye zorlanirsa yatak atisin/uluma'nin uzerine ciker — hiyerarsi tersine doner. Ayni korluk bibo-dash'te `amb_` sayesinde calisiyor, night-hunt'ta calismiyor: desen Turkce adlandirmayi hic gormuyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/ses_olcum.py:261 — sifir-olcum-yesil

**İddia:** TEPE_PAYI muafiyeti dosyalari sessizce aklıyor; MUAF TUTULAN SAYI hicbir yerde sayilmiyor ya da basilmiyor. Ozet satirindaki 'M tanesi butce disi' sayisi, muafiyetin ne kadar sey yuttugunu gizliyor.

**Kanıt:**

```
ses_olcum.py:260-266 `pay = TEPE_SINIR - m["dbtp"]          # tavana kalan dB` / `if fark < 0 and pay < TEPE_PAYI:` / `    pass                              # tavana dayanmış: kusur değil` / `else:` / `    u.append(...)`. Sayac yok. Ozet: ses_olcum.py:327 `print(f"\n[ses] {len(yollar)} dosya · {kusurlu} tanesi bütçe dışı")` — `kusurlu` yalnizca ses_olcum.py:307-308'de (`if u: kusurlu += 1`) artiyor, muaflar hic gorunmuyor. Muafiyetin boyutunu dosya kendi kunyesinde olcmus: ses_olcum.py:245-249 'bütçe dışı 522 dosyanın ortanca süresi 0,34 sn ... "kısık" denenlerin %98'i zaten −1,7 dBTP'de tepe 
```

**Neden önemli:** Kendi olcumune gore ~512 dosya bu kapidan sessizce gecebiliyor. Muafiyet gerekcesi savunulabilir ama GORUNMEZ olmasi degil: '1404 dosya · 10 tanesi butce disi' ciktisi, '1404 dosya · 10 kusur · 512 muaf' ciktisindan tamamen farkli bir karar uretir. Bir kapi yesilse once kac adayin kacini olctugunu soylemeli. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/ses_olcum.py:272 — yarim-kapsam

**İddia:** Kunye `--hepsi` icin 'depodaki TUM ses varliklari' diyor; kod yalnizca `games/*/assets/audio` altina bakiyor. Depo kokundeki `audio/rendered/**` agaci (dort proje + ortak UI sesleri) kapsam disinda.

**Kanıt:**

```
ses_olcum.py:30 kunye: `python3 tools/qa/ses_olcum.py --hepsi          # depodaki tüm ses varlıkları`. Kod: ses_olcum.py:272-281 `for g in sorted((KOK / "games").iterdir()):` / `d = g / "assets" / "audio"` / `if not d.is_dir(): continue`. Olculen: games alti 1404 dosya. Kapsam disinda kalanlar (olculdu): `audio/rendered/common/ui_back.wav`, `ui_select.wav`, `ui_confirm.wav`, `audio/rendered/merge-meme-market/*.wav`, `audio/rendered/meme-dash-arena/*.wav`, `audio/rendered/parkour-fail-simulator/*.wav`, `audio/rendered/chaos-street-arena/*.wav`.
```

**Neden önemli:** Dort yeni projenin (chaos-street-arena, meme-dash-arena, merge-meme-market, parkour-fail-simulator) sesleri ve ORTAK UI sesleri hic LUFS/dBTP olcumu gormuyor, ama arac ciktisi 'depodaki tum ses varliklari' olarak okunuyor. Ortak UI sesleri sekiz oyuna da girecek; butce disi bir `ui_confirm.wav` sekiz yere birden tasinir. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/silhouette.py:147 — sessiz-yutma

**İddia:** `kotu` sayacı titizce toplanıyor (eksik dosya + her ✗ göstergesi) ve sonra ATILIYOR: `main` koşulsuz `return 0` diyor. Araç 'toplam başarısız gösterge: 4' yazıp PASS ile çıkıyor.

**Kanıt:**

```
silhouette.py:136-147:
	        if not Path(p).exists():
	            print("%-26s (dosya yok)" % Path(p).name)
	            kotu += 1
	            continue
	...
	        kotu += sum(1 for b in basliklar if _isaret(b, a[b]) == "✗")
	    print("\ntoplam başarısız gösterge: %d" % kotu)
	    return 0
Ayrıca boş maske yolu (satır 71-72) tüm göstergeleri 0.0 döndürüyor ve `_isaret("oran", 0.0)` (satır 117-119, `0.85 <= v <= 1.15` sınaması) ✓ veriyor: figür HİÇ BULUNAMAYAN bir karede 'oran' göstergesi GEÇİYOR.
```

**Neden önemli:** Hem çıkış kodu hem 'oran ✓' sinyali, ölçümün hiç yapılmadığı durumda sağlıklı görünüyor. Dosya yoksa bile 0 dönüyor; bir betik bu aracı döngüde çağırırsa yanlış yola PNG gönderip hiçbir şey ölçmeden yeşil alır. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/solvable.py:20 — sabit-yazilmis-esik (oyundan okunmuyor)

**İddia:** Görev yarıçapı Python tarafında sabit yazılmış (`RADIUS = 26.0`), oyunda ise DEĞİŞTİRİLEBİLİR bir üye (`var radius := 26.0`). Değer değişirse araç yanlış daireyi ölçer ve bunu söylemez.

**Kanıt:**

```
solvable.py satır 20: `RADIUS = 26.0`; satır 58 `drv.write_text(DRIVER.replace("%RAD%", str(RADIUS)))`. Oyun tarafı games/bibo-bash/scripts/systems/mission_system.gd:23: `var radius := 26.0               # events only count inside this` — `const` değil `var`, satır 58 ve 62'de koşul olarak kullanılıyor: `if active and Vector2(pos.x - origin.x, pos.z - origin.z).length() <= radius:`. Ayrıca sonda satır 42-43 bölge merkezini `WorldComposer.district_pos(String(t))` ile alıyor; world_composer.gd:260-262 `static func district_pos(theme: String) -> Vector3:` / `var e: Dictionary = _theme_spawn.get(t
```

**Neden önemli:** Aynı deponun denge.py'si 'Elle yazılan sayı kayar … doğrudan kaynaktan ayrıştırılır' doktrinini uyguluyor; solvable.py uygulamıyor. Daha kötüsü, `district_pos` yedek değeri sıfır/hata değil GEÇERLİ görünen bir konum: inşa edilmemiş bir tema için araç meydanın kırılabilirlerini o bölgeye yazar. world_composer.gd:73-83 künyesi bu tam zincirin bir kez başına geldiğini yazıyor ('yedek değer Vector3(0,0,13) = MEYDAN … 6 YIKIM görevi MATEMATİKSEL OLARAK KAZANILAMIYOR') — nöbetçi aynı yedeğe karşı hâlâ korumasız. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/solvable.py:36 — yarim-kapsam + donmus-kapsam-sayisi

**İddia:** Araç dünya tarafında yalnız `WorldComposer.OUTER_THEMES` (20 tema) sayıyor, ama kampanya artık 80 arenaya yayılmış 394 yıkım görevi içeriyor. Denetlenen görev sayısı aracın yazıldığı günkü 44'te DONMUŞ; 350 yıkım görevi (%89) hiç sınanmıyor ve 70 arena yanlışlıkla 'dünyada İNŞA EDİLMİYOR' diye bildiriliyor.

**Kanıt:**

```
Sonda satır 36: `for t in WorldComposer.OUTER_THEMES:` → `out[String(t)] = say` (yalnız 20 anahtar). Python satır 84: `have = avail.get(arena)`; satır 85-87 `if have is None: bad.append((arena, "-", "-", "bölge dünyada İNŞA EDİLMİYOR")); continue`; satır 91 `total += 1` yalnız `have` bulunan arenalarda artıyor; satır 98 `print(f"...{total} yıkım görevi denetlendi...")`. Ölçtüm:
  campaign_missions.json: 80 arena · 1600 görev · 394 destruction
  OUTER_THEMES: 20 tema; kesişim yalnız 10 arena
  ölçülen yıkım görevi: 44  ·  ölçülemeyen: 350
  ölçülemeyen arena örnekleri: eski_sehir_0..9, havalima
```

**Neden önemli:** Araç 'çıkış kodu 1 = kazanılamayan görev var' diye belgelenmiş. Bugün çıkış kodu 1 demek 'aracın arena modeli 9 kat geride' demek — ve rapor hâlâ '44 görev denetlendi' yazdığı için kapsamın ne kadar daraldığı çıktıdan GÖRÜLMÜYOR. i18n.py'nin sekiz oyunun dördünü tarayıp 'ÇEVİRİ PASS' demesinin aynısı. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/standards.py:69 — yarim-kapsam

**İddia:** PROJECTS ve PROBE_TARGETS sekiz oyunun ALTISINI iceriyor; night-hunt ve okey-classic ikisinde de yok. Bes denetimin besi (kare butcesi, dokunma hedefi, kontrast, ses yuksekligi, varlik tazeligi) bu iki oyuna hic dokunmuyor ama hukum kuresel: '[standart] -> PASS'.

**Kanıt:**

```
standards.py:69-70 `PROJECTS = ["games/card-royale", "games/aurora-2048", "games/bibo-dash",` / `            "games/bibo-tumble", "games/bibo-market", "games/bibo-bash"]`. standards.py:75-89 PROBE_TARGETS ayni alti projeyi listeliyor. Kullanim yerleri: standards.py:589-590 `for p in PROJECTS:` / `issues["assets"] += freshness(p)` ve standards.py:297 `for p in PROJECTS:` (check_loudness). Depoda `ls games/` → night-hunt ve okey-classic var. Yayin adimi: docs/RELEASE_RUNBOOK.md:18 `python3 tools/qa/standards.py     # hepsi "TAZE" olmalı`.
```

**Neden önemli:** Varlik tazeligi denetimi (bayat `.godot/imported`) tam olarak 'bir ses isi tamamen kayboldu' kusurunu yakalamak icin var; night-hunt ve okey-classic icin HIC kosmuyor. Ayni iki oyun release_gate.py:240-252 ve :271-275'e gore Android disa aktarimda zaten en kirilgan olanlar. Yayin runbook'u bu araci 'hepsi TAZE olmali' diye kullaniyor; 'hepsi' alti demek. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/probe.gd:69 — menuyu-olcmek

**İddia:** Sonda menuyu kapatiyor ama KAPANDIGINI HIC DOGRULAMIYOR; `_start_play` yontem bulur bulmaz `true` donuyor ve JSON ciktisinda 'oynanisa gecildi mi' diye bir alan YOK. standards.py bu yuzden 'oynanis' satirinin gercekte menu olup olmadigini bilemez.

**Kanıt:**

```
probe.gd:69-78 `func _start_play(n: Node) -> bool:` / `if n.has_method("hide_menu"):` / `var cfg = n.get("_cfg")` / `get_tree_paused_off()` / `n.call("hide_menu")` / `if cfg is Dictionary and cfg.has("on_play"):` ... / `return true` — `_menu.visible` denetimi yok. Cagri tarafi probe.gd:89-91 `if OS.get_environment("QA_PLAY") != "":` / `if _start_play(v):` / `return`. Cikti sozlugunde yalnizca `"scene"`, `"perf"`, `"interactive"`, `"texts"` var (probe.gd:150-178). Karsilastirma: kardes araclar bu dogrulamayi aldi — tools/qa/aspect.gd:37 `## Menü görünür mü? `GameShell._menu` bir `Control`; `qa_
```

**Neden önemli:** standards.py:99-110 bu tuzaga dusup cikmis ('bu bayrak eklendi, "asil olcum budur" diye belgelendi ve HICBIR ZAMAN KULLANILMADI') — bayrak acildi ama DOGRULAMA eklenmedi, yani kusurun ikinci yarisi duruyor. Ustelik probe.gd 5,5 saniye olcuyor (`_warmup = 1.5` + `_measure = 4.0`) ve bu sure icinde oyun-sonu ile menuye DONEBILIR; gorunurluk.gd:32-38 tam bu riski yaziyor. En ucuz karsi sinama elde: `play=True` ve `play=False` sondalarinin `interactive`/`texts` kumeleri birebir ayniysa oynanisa hic gecilmemistir — bu kiyas hic yapilmiyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/probe.gd:240 — bildirilen-alana-guvenmek

**İddia:** `_etkin_alfa` ColorRect'in BILDIRDIGI `color.a`sini okuyor ve `c.material` olup olmadigina HIC bakmiyor; okunamayan bir Panel stylebox'ini da opak sayiyor. Iki hata da ogeleri 'ortulu' isaretleme yonunde, yani OLCUMU ATLATMA yonunde calisiyor.

**Kanıt:**

```
probe.gd:240-251 `func _etkin_alfa(c: Control) -> float:` / `var a := c.modulate.a * c.self_modulate.a` / `if c is ColorRect:` / `return a * (c as ColorRect).color.a` / `if c is Panel:` / `var sb := (c as Panel).get_theme_stylebox("panel")` / `if sb is StyleBoxEmpty: return 0.0` / `if sb is StyleBoxFlat: return a * (sb as StyleBoxFlat).bg_color.a` / `return a` — `c.material` denetimi yok. Kunye riski kendisi adlandiriyor: probe.gd:214-216 `## Gölgelendiricili bir yüzeyde bildirilen renk YALAN olabilir, bu yüzden / ## materyali olan ColorRect'in rengine güvenilmez` — ama kod bu cumleye uygun da
```

**Neden önemli:** 'Karartma varsaymak' bu arac icin GUVENLI TARAF DEGIL: karartma varsaymak altindaki metinleri `occluded` yapar, yani erisilebilirlik denetimini KORLESTIRIR. probe.gd:201-204 bu korlugun bedelini olcmus: 'bibo-market menusu: 8 metnin 8'i, 4 dugmenin 4'u ortulu isaretlendi; kontrast denetimi HICBIR SEY olcmeden contrast ✓ basti. Ucu oyunun erisilebilirlik kapisi aylardir bos kume uzerinden yesil veriyordu.' Girdiyi engelleyen (mouse_filter != IGNORE) ama golgelendiriciyle hicbir sey boyamayan bir tam ekran ColorRect ayni sonucu bugun de uretir. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/probe.gd:276 — dar-kalip

**İddia:** Dokunma hedefi listesine YALNIZ `BaseButton` giriyor. HSlider (Range→Control) yapisal olarak gorunmez; oysa depodaki en kucuk gercek dokunma hedefi tam olarak o: bes oyunun ayar panelinde 24 px yuksek, yani ~13 dp — 44 dp kirmizi cizgisinin cok altinda.

**Kanıt:**

```
probe.gd:275-285 `if r.size.x > 1.0 and r.size.y > 1.0:` / `if c is BaseButton and not (c as BaseButton).disabled:` / `interactive.append({...})` — baska hicbir Control tipi toplanmiyor. Gercek slider: games/bibo-dash/scripts/systems/game_shell.gd:457-463 `var slider := HSlider.new()` ... `slider.custom_minimum_size = Vector2(520.0, 24.0)`. Ayni satir bibo-bash/bibo-tumble/bibo-market game_shell.gd:436 ve card-royale/scripts/systems/royale_shell.gd:222'de de var. Esik: standards.py:49-50 `PX_PER_DP = 720.0 / 393.0           # 1.832` / `MIN_TOUCH_DP = 44.0` → 24 / 1.832 = 13,1 dp. Kapi ciktisi 
```

**Neden önemli:** Tablo 'sahne basina EN KUCUK dokunma hedefi' diyor ama gercek en kucuk hedefi hic gormuyor; rapor edilen minimum yapay olarak yukselmis. Ayrica ayarlar/krediler panelleri varsayilan olarak gizli oldugu icin (`is_visible_in_tree()` — probe.gd:267) sonda o ekranlara hic bakmiyor: iki ayri korluk ust uste biniyor ve ses seviyesi slider'i hicbir kosulda olculemiyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/standards.py:305 — sifir-olcum-yesil

**İddia:** Ses yuksekligi denetimi `if vals:` kapisinin arkasinda: hic muzik dosyasi bulunamazsa ya da ebur128 ciktisi hic ayristirilamazsa bulgu listesi bos kalir ve kategori `audio ✓` basar. Olculen dosya sayisi YALNIZCA sifir olmadiginda basiliyor.

**Kanıt:**

```
standards.py:295-314 `def check_loudness()` / `for p in PROJECTS:` / `for f in sorted((REPO / p / "assets/audio/music").glob("*")):` / `lu = loudness(f)` / `if lu is not None:` / `vals.append((f.name, lu))` / `issues: list[str] = []` / `if vals:` ... — `else` yok, 'kac dosya olculdu' bulgusu yok. `loudness()` None donusu de sessiz: standards.py:283-292 `for i, line in enumerate(tail):` / `if "Integrated loudness" in line:` ... / `return None`. Yazdirma tarafi da kosullu: standards.py:616-619 `if lufs:` / `print(f"\n=== SES YÜKSEKLİĞİ === {len(lufs)} parça, ...")`. Yol kirilgan: klasor adi `ass
```

**Neden önemli:** Muzik baska bir klasore tasinirsa (orn. `assets/audio/bgm/`) kapi tek satir uyari bile vermeden 'audio ✓' basar ve LUFS_TARGET = -16 guvencesi sessizce buharlasir. Kapinin kendi ciktisinda olcum SAYISI hic gorunmedigi icin fark edilmesi mumkun degil. · güven: orta

### /Volumes/ZA/Umuty/tools/qa/standards.py:402 — sessiz-yutma

**İddia:** `if d["_shot"]:` bloğunun ELSE DALI YOK: ekran karesi yazilmamissa o sahnenin KONTRAST denetimi tumuyle atlaniyor, hicbir bulgu uretilmiyor ve kategori yine `contrast ✓` basiyor. Dosyanin kendi 'sifir olcum temiz degildir' korumasi tam o `if`in ICINDE duruyor.

**Kanıt:**

```
standards.py:401-403 `    # kontrast` / `    if d["_shot"]:` / `        img = np.asarray(Image.open(d["_shot"]).convert("RGB"))` ... ve koruma standards.py:431-435 `        if d["texts"] and olculen == 0:` / `            issues["contrast"].append(...)` — girintiden gorulecegi gibi koruma `if d["_shot"]:` blogunun icinde. `_shot` bos olma yolu gercek: standards.py:144 `d["_shot"] = str(shot) if shot.exists() else ""`, ve sondanin kayit tarafi donus degerini denetlemiyor: probe.gd:183-185 `var shot := OS.get_environment("QA_SHOT")` / `if shot != "":` / `    root.get_texture().get_image().save_pn
```

**Neden önemli:** Sonda JSON'u yazip PNG'yi yazamazsa (disk dolu, viewport dokusu bos, save_png hatasi) perf ve dokunma satirlari dolu gorunur, kontrast kapisi sessizce bos kume uzerinden yesil verir. standards.py:422-430 bu tam hatanin bir baska bicimini olcup duzeltmis ('bibo-market menusunde 8 metnin 8'i atlandi ve kontrast kapisi BOS KUME uzerinden yesil verdi') ama bir ust katman korunmamis. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/standards.py:635 — sifir-olcum-yesil

**İddia:** `--only` hicbir sahneye uymadiginda perf/dokunma/kontrast SIFIR olcum yapiyor ama ucu de `✓` basiyor ve hukum PASS oluyor. Dosyanin kendi 'olculmeyen kategori ✓ basamaz' korumasi YALNIZ `--skip-probe` durumunu taniyor. Hicbir yerde 'kac sahne sondalandi' sayaci yok.

**Kanıt:**

```
standards.py:466-469 `for project, scene in PROBE_TARGETS:` / `key = f"{Path(project).name}/{scene or 'main'}"` / `if only and only.lower() not in key.lower():` / `continue`. Koruma: standards.py:635 `sondasiz = {"perf", "touch", "contrast"} if skip_probe else set()` → standards.py:636-641 `for cat, lst in issues.items():` / `if not lst:` / `if cat in sondasiz:` / `print(f"   {cat:10} — ölçülmedi (--skip-probe)")` / `else:` / `print(f"   {cat:10} ✓")`. `--only zzz` ile `skip_probe` False oldugu icin `sondasiz` bos kume → uc kategori de `✓`. Ardindan standards.py:648-650 `kapsam = " (yalnız ses
```

**Neden önemli:** standards.py:629-634 kurali kendi yaziyor: 'Arac kendi kuralindan muaf degildir'. Kural yarim uygulanmis — yazim hatasi iceren bir `--only Klondke`, hicbir sahne olcmeden uc kategoriye tik atip PASS doner. Ayni mantik `probe()` hic kosmadiginda da gecerli: perf_rows bos kalirsa tabloler hic basilmaz, kategoriler yine ✓ olur. · güven: yuksek

### tools/qa/tasma.gd:33 — yazilmis-ama-hic-cagrilmamis

**İddia:** Sonda `QA_SAHNE` ortam degiskenini okuyup belirli bir sahneyi hedefleyebiliyor, ama bu degisken depoda HICBIR YERDEN set edilmiyor; sonda her zaman `main_scene`'e duşuyor.

**Kanıt:**

```
tasma.gd:33-35 →
```
	var yol := OS.get_environment("QA_SAHNE")
	if yol == "" or not ResourceLoader.exists(yol):
		yol = String(ProjectSettings.get_setting("application/run/main_scene", ""))
```
Depo taramasi: `grep -rn 'QA_SAHNE' tools games` → TEK sonuc `tools/qa/tasma.gd:33`. tasma.py:35 cevreyi kuruyor ve QA_SAHNE'yi gecmiyor → `env = dict(os.environ, HOME=kum, QA_TASMA=str(js), QA_MOBILE="1")`.
```

**Neden önemli:** card-royale'in 57, aurora'nin tek `main_scene`i var; sahne hedefleme yolu olu oldugu icin tasma denetimi sekiz oyunda yalnizca kabuk sahnesinin kurdugu agaci goruyor. Alt sahneye (ornegin bir kart oyunu masasina) hic erisilemiyor, ve kullanilmayan bayrak bu kisitlamayi gizliyor. · güven: yuksek

### tools/qa/tasma.py:57 — sifir-olcum-yesil

**İddia:** Ne sonda ne kosucu KAC ADAY incelendigini bildiriyor; `bulgular` bos olunca cikti mukemmel bir rapordan ayirt edilemez. Sonda yalnizca `{"bulgular": [...]}` yaziyor, denominator yok.

**Kanıt:**

```
tasma.py:56-58 →
```
        print(f"\n── {oyun} ──")
        if not b:
            print("  ✓ taşma yok (beş dil)")
```
tasma.gd:170 → `fp.store_string(JSON.stringify({"bulgular": _bulgular}, "  "))` — sayac/aday alani yok; tasma.gd:174 → `print("[tasma] %d bulgu" % _bulgular.size())` yalnizca BULGU sayisi.
Statik olarak da dogrulanamiyor: sekiz oyunun `main_scene`'i (hepsi `Main.tscn`) TEK dugumden olusuyor, arayuzun tamami kodda kuruluyor — yani aday sayisi yalnizca kosum aninda bilinebilir, ve kimse bildirmiyor.
```

**Neden önemli:** '✓ tasma yok (bes dil)' cumlesi iki ayri dunyada ayni: 400 ciftin 400'u temizken de, sifir cift bulundugunda da. Bu araçtaki menu kusuru (bkz. ilk bulgu) tam bu gorunmezlikle hayatta kaliyor. · güven: yuksek

### tools/qa/tasma.gd:89 — dar-kalip

**İddia:** Yalnizca bir kutunun DOGRUDAN cocuklari denetleniyor, ve kutu-olmayan konteynerler satir 93'te eleniyor. Godot'ta en yaygin yerlesim olan `Panel > VBoxContainer > Label` zincirinde Label hicbir kutuyla karsilastirilmiyor.

**Kanıt:**

```
tasma.gd:87-94 →
```
	if p != null and _kutu_mu(p) and p.is_visible_in_tree() and not p.clip_contents:
		var kutu := _gercek(p)
		for ch in p.get_children():
			var c := ch as Control
			if c == null or not c.is_visible_in_tree():
				continue
			if not (c is Label or c is Button or c is RichTextLabel):
				continue
```
`_kutu_mu` (satir 40-41) yalnizca `Panel or PanelContainer or Button`. VBox/HBox/Margin/GridContainer ne kutu sayiliyor ne de icinden gecilerek torun Label uzak atasina baglaniyor.
```

**Neden önemli:** Kunye (satir 15-17) 'Bir VBoxContainer'dan tasmak normaldir' diyerek konteyneri DOGRU sekilde kutu saymiyor — ama konteynerin ICINDEN GECIP torunu gercek panele baglama adimi hic yazilmamis. Bes dil × sekiz oyun kosuluyor ve tipik panel icerigi hic olculmuyor; bu, 9. bulgudaki 'sifir aday' riskinin en olasi nedeni. · güven: yuksek

### tools/qa/tasma.gd:93 — sessiz-yutma

**İddia:** `RichTextLabel` aday dongusune ALINIYOR ama `_yazi_boyu()` yalnizca `Button` ve `Label` isliyor; RichTextLabel icin `metin` bos kalir, `Vector2.ZERO` doner ve satir 96-97'de 'bos yazi tasamaz' diye atlanir. Yani RichTextLabel asla olculmuyor, ama kod onu olcuyormus gibi duruyor.

**Kanıt:**

```
tasma.gd:93 → `if not (c is Label or c is Button or c is RichTextLabel):` (RichTextLabel kabul ediliyor).
tasma.gd:60-69 →
```
func _yazi_boyu(c: Control) -> Vector2:
	var metin := ""
	var hiza := HORIZONTAL_ALIGNMENT_LEFT
	if c is Button:
		metin = (c as Button).text
	elif c is Label:
		metin = (c as Label).text
		hiza = (c as Label).horizontal_alignment
	if metin.strip_edges() == "":
		return Vector2.ZERO
```
tasma.gd:95-97 → `var g := _yazi_boyu(c)` / `if g == Vector2.ZERO:` / `continue                 # boş yazı taşamaz`
```

**Neden önemli:** RichTextLabel bu depoda uzun metinlerin (kunye, gizlilik, ogretici) tasiyicisi — yani tasma riskinin EN YUKSEK oldugu tip. Kodu okuyan onun kapsamda oldugunu sanir; bulgu listesi bos gelince de 'temiz' diye okur. · güven: yuksek

### tools/qa/tasma.gd:157 — menuyu-olcmek

**İddia:** `_oyna()` cagriliyor ama SONUCU DOGRULANMIYOR; ustelik sekiz oyunun UCUNDE (aurora-2048, card-royale, night-hunt) `hide_menu` metodu depoda HIC YOK, dolayisiyla `_oyna` false donup sessizce vazgeciyor ve arac bes dilde MENUYU olcup '✓ tasma yok' basiyor.

**Kanıt:**

```
tasma.gd:154-158 →
```
func _process(_d: float) -> bool:
	_f += 1
	if _f == 3:
		_oyna(_m)
		return false
```
donus degeri atiliyor. tasma.gd:138-139 → `func _oyna(n: Node) -> bool:` / `if n.has_method("hide_menu"):`. Depo taramasi (`grep -rl 'func hide_menu' games/<oyun>`): aurora-2048=0, card-royale=0, night-hunt=0; bibo-bash/dash/market/tumble=1, okey-classic=1. Ayrica `GameShell._menu` gorunurlugu hicbir yerde okunmuyor (tasma.gd icinde `_menu` dizgesi yok).
```

**Neden önemli:** tasma.gd'nin kendi kunyesi (satir 131-137) 'MENUYU OLCMEK HICBIR SEY OLCMEMEKTIR' baslikli ve karsi sinamayla yakalandigini yaziyor — ama dogrulama eklenmemis. Uc oyunun oynanis HUD'u hic kurulmuyor; tam da kunyede anlatilan bibo-market gun-sonu paneli vakasi bu uc oyunda hala yasiyor. Araç uc oyun × bes dil = 15 kosuda sahte yesil uretiyor. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/tur.py:126 — olu-kosul

**İddia:** Kosullu ifade IKI DALDA DA ayni degeri donduruyor; `shoot()`'un dondurdugu sonuc (`p`) hesaplanip atiliyor. Yakalamanin basarisi hic dogrulanmiyor.

**Kanıt:**

```
tur.py:125-126 `p = shoot(proje, sahne, hedef)` / `kareler.append((ad, hedef if (p and hedef.exists()) else hedef))` — `hedef if (...) else hedef`. `p` baska hicbir yerde kullanilmiyor (grep: dosyada tek gecis bu satir).
```

**Neden önemli:** capture.py:210 `return out if out.exists() else None` ile shoot zaten basarisizligi bildiriyor; tur.py bu sinyali kullanmak icin yazilmis ama kosul olu. Ayni etiketle ikinci kez kosarsan onceki turdan kalmis bayat PNG dosya yolunda durur, `hedef.exists()` dogru doner ve tur 'ok' basar — yani basarisiz bir yakalama ESKI kareyle maskelenir. · güven: yuksek

### /Volumes/ZA/Umuty/tools/qa/tur.py:132 — sifir-olcum-yesil

**İddia:** Arac KOSULSUZ 0 donuyor ve ozet satiri hedef sayisini 'cekilmis ekran' gibi gosteriyor. 65 ekranin 65'i yakalanamasa bile cikis kodu 0 ve ozet '65 ekran' diyor; basarisizlik SAYISI hic basilmiyor.

**Kanıt:**

```
tur.py:126-132: `kareler.append((ad, hedef if ... else hedef))` / `print("  %-42s %s" % (ad, "ok" if hedef.exists() else "YAKALANAMADI"))` / `sayfalar = sayfala(kareler, ham / "sayfalar", a.etiket)` / `print("\n[tur] %d ekran · %d kontakt sayfası" % (len(kareler), len(sayfalar)))` / `return 0`. `kareler` listesine basarisiz hedefler de ekleniyor (satir 126), yani `len(kareler)` = HEDEF sayisi, cekilen kare sayisi degil. Dosyada `return 1` ya da herhangi bir FAIL yolu yok.
```

**Neden önemli:** Kontakt sayfasinda basarisizliklar kirmizi 'YAKALANAMADI' kutusu olarak cizilir (tur.py:90-92) — yani goze bakan biri gorur, ama otomasyon gormez. Ozet satiri gozle tarayan kisiyi de yanlisliyor: '65 ekran' okunan sey 65 BASARILI kare sanilir. · güven: yuksek

### tools/qa/turkish.py:12 — yazilmis-ama-hic-cagrilmamis

**İddia:** Kunye dort somut kusur buldugunu soyluyor; 4. madde (KARISIK BUYUK-KUCUK) icin dosyada HIC KOD YOK. Yalnizca 1, 2 ve 3 uygulanmis.

**Kanıt:**

```
turkish.py:8-12 (kunye) →
```
  1. ÇEVRİLMEMİŞ  — Türkçe hücre İngilizceyle birebir aynı (SFX, OK, COMBO…)
  2. YANLIŞ TERİM — ...
  3. TUTARSIZ TERİM — aynı kavram için farklı kelimeler (MENÜ / ANA MENÜ)
  4. KARIŞIK BÜYÜK-KÜÇÜK — aynı bağlamdaki düğmelerin bazısı BÜYÜK, bazısı küçük
```
Govde: satir 48-51 madde 1 (`# 1) çevrilmemiş`), satir 52-55 madde 2 (`# 2) yanlış terim`), satir 56-64 madde 3 (`# 3) tutarsız terim`). Madde 4 icin ne yorum ne kod var; dosya satir 73'te bitiyor.
```

**Neden önemli:** Kunye ile kodun arasindaki tam fark bu: okuyan 'buyuk-kucuk tutarsizligi olculuyor' sanir ve elle bakmayi birakir. 2065 Turkce hucrenin buyuk-kucuk tutarliligi hic olculmuyor. · güven: yuksek

### tools/qa/turkish.py:42 — yarim-kapsam

**İddia:** Yalnizca `games/*/locale/*.csv` taraniyor; depoda bu dosya SADECE dort bibo oyununda var. Diger dort oyun (aurora-2048, card-royale, night-hunt, okey-classic) cevirilerini `scripts/systems/loc.gd` sozluklerinde tutuyor ve turkish.py onlari hic okumuyor — buna ragmen kuresel '[türkçe] N sorun' hukmu veriyor.

**Kanıt:**

```
turkish.py:42 → `for path in sorted(glob.glob("games/*/locale/*.csv")):` (ve ayni glob satir 58'de tekrar).
Olculdu: `ls games/*/locale/*.csv` → yalnizca bibo-bash, bibo-dash, bibo-market, bibo-tumble.
`ls games/*/scripts/systems/loc.gd` → aurora-2048, card-royale, night-hunt, okey-classic (dordu de var). bicim.py:70 bu yolu BILIYOR (`loc = oyun / "scripts" / "systems" / "loc.gd"`) ve ayristirmasi calisiyor: aurora 316, card-royale 2160, night-hunt 768, okey 1084 anahtar.
```

**Neden önemli:** 'krediler → kunye' ve 'mola → duraklat' gibi yanlis terimler en buyuk sozluk olan card-royale'de (2160 anahtar) hic aranmiyor. Arac sekiz oyunun dordune bakip 'N sorun' diyor — i18n.py'de bir kez duzeltilmis olan ayni desen. · güven: yuksek

### tools/qa/turkish.py:42 — sessiz-yutma

**İddia:** Glob calisma dizinine GORE (`games/*/locale/*.csv`), oysa kardeş araclar depo kokunu sabitliyor. Depo kokunun disindan kosuldugunda glob bos doner, arac '[türkçe] 0 sorun' basar ve 0 ile cikar — mukemmel bir rapordan ayirt edilemez.

**Kanıt:**

```
turkish.py:16 → `import csv, glob, collections, sys, re` — REPO/KOK sabiti yok. turkish.py:42 → `glob.glob("games/*/locale/*.csv")`.
Karsilastirma: bicim.py:22 → `KOK = pathlib.Path(__file__).resolve().parents[2]`; magaza.py:51 → `REPO = Path(__file__).resolve().parents[2]`; i18n.py:38 → `from capture import GODOT, REPO`.
Ayrica `cells()` kisa satirlari sessizce atiyor — turkish.py:38 → `return [(r[0], r[ti], r[ei]) for r in rows[1:] if len(r) > ei]`; atilan satir sayisi hic bildirilmiyor.
```

**Neden önemli:** Araç `run_tests.py` ya da `release_gate.py` tarafindan cagrilmiyor (`grep` ile dogrulandi: ikisinde de turkish.py gecmiyor) — yani elle, rastgele bir dizinden kosulma olasiligi yuksek olan tek sinifta. Sifir aday + sifir sorun = yesil. · güven: orta

### tools/qa/turkish.py:49 — dar-kalip

**İddia:** 'CEVRILMEMIS' olcutu uc sarti birlikte dayatiyor: `len(t) > 2`, `t.upper() == t` ve `t.isascii()`. Buyuk harfli olmayan ya da ASCII olmayan hicbir cevrilmemis hucre gorulmuyor — 'Continue', 'Settings', 'Menü' gibi tipik durumlar.

**Kanıt:**

```
turkish.py:48-51 →
```
            # 1) çevrilmemiş
            if t and t == en.strip() and not re.fullmatch(r"[\W\d▶◀📅🍩📔%s]+", t):
                if len(t) > 2 and t.upper() == t and t.isascii():
                    bad.append((game, key, t, "ÇEVRİLMEMİŞ (İngilizceyle aynı)"))
```
Uc ornek elenir: `t="Continue"` → `t.upper() != t` → atlanir. `t="Menü"` → `isascii()` False → atlanir. `t="OK"` → `len(t) > 2` False → atlanir (kunye satir 8 'OK'u acikca hedef gosteriyor).
Ayrica satir 47'deki Turkce normalizasyon (`low = t.lower().replace("İ", "i").replace("I", "ı")`) yalnizca 2. maddede kullan
```

**Neden önemli:** Kunye birebir 'SFX, OK, COMBO…' ornekleriyle 'OK' diyor ama `len(t) > 2` onu kendi elemiyor. Araç 'N sorun' sayisini basiyor ama hangi suzgeclerin kac adayi dusurdugunu hic bildirmedigi icin bu daralma ciktidan gorulmuyor. · güven: yuksek

### docs/qa/baselines/_thresholds.json:1 — sinira-yapismis-olcum

**İddia:** Sahne-basina kalibre edilen 64 esigin 64'u TAM OLARAK taban sabitine (0.0100) esit. Yani kaydedilen deger olculen gurultu degil SINIRIN KENDISI; dosya "gurultu 0 olculdu" ile "kalibrasyon hic kosmadi"yi ayirt edemiyor.

**Kanıt:**

```
tools/qa/visual.py:42 -> THRESHOLD = 0.010          # kalibrasyon yoksa kullanılan taban
tools/qa/visual.py:171 -> calib[k] = round(max(threshold, noise * 3.0), 4)
OLCTUM (docs/qa/baselines/_thresholds.json): toplam sahne=64 · taban(0.01) sayisi=64 · >0.05 sayisi=0 (en buyuk deger de 0.0100).
```

**Neden önemli:** Kunye (143-157) ucuncu yakalamanin neden eklendigini uzun uzun anlatiyor; pratikte `noise*3` hicbir sahnede tabani gecmiyor, yani sahne basina 2 ek Godot kosusu (≈128 kosu) olcuye hicbir katki yapmiyor. Ayrica bir sahne gercekten gurultulu hale gelirse bunu dosyaya bakarak anlamak imkansiz — tum satirlar ayni sabit. · güven: yuksek

### tools/qa/visual.py:87 — yazilmis-ama-cagrilmamis

**İddia:** `median_frame()` ve `MEDIAN_FRAMES` depoda HICBIR YERDEN cagrilmiyor. Kunye bunu "IKI KATMANLI COZUM"un birinci katmani ve olculmus duzeltme olarak belgeliyor ("TUM karelerin medyani ile Meteorfall'da gurultu 0.0000'a dustu"); kod yalnizca `shoot()` tek karesini kullaniyor.

**Kanıt:**

```
tools/qa/visual.py:43 -> MEDIAN_FRAMES = 0          # 0 = TÜM kareler (animasyon periyodunu tam kapsar)
tools/qa/visual.py:87 -> def median_frame(frames: list[Path], out: Path, n: int = MEDIAN_FRAMES) -> Path | None:
OLCTUM: `grep -rn "median_frame\|MEDIAN_FRAMES" tools/ docs/` -> yalnizca bu iki tanim satiri; cagri yok.
run() icinde tek kaynak: tools/qa/visual.py:137 -> shot = shoot(project, scene, WORK / f"{k}__shot1.png")
```

**Neden önemli:** Kunyedeki "olculen cozum" ile kodun yaptigi sey ayri. Okuyan kisi gurultu bastirmanin medyanla yapildigini saniyor; gercekte butun determinizm shoot.gd'nin time_scale=0 yoluna bagli. Bakim sirasinda "medyan zaten var" varsayimi yeni bir kor nokta uretir. · güven: yuksek

### tools/qa/visual.py:118 — yazilmis-ama-cagrilmamis

**İddia:** `--seconds` bayragi run()'a geciriliyor ve orada HIC KULLANILMIYOR. Kunye "<4sn: giris animasyonlari oturmuyor" ve "3 saniye YETMIYOR" diyor; gercek bekleme shoot()'un varsayilan `settle=90` karesi, yani tam olarak reddedilen 3 saniye.

**Kanıt:**

```
tools/qa/visual.py:118 -> def run(record: bool, only: str, threshold: float, seconds: float = 4.0, limit: int = 0) -> int:
tools/qa/visual.py:203 -> ap.add_argument("--seconds", type=float, default=4.0)   # <4sn: giriş animasyonları oturmuyor
tools/qa/visual.py:211 -> return run(a.record, a.only, a.threshold, a.seconds, a.limit)
run() govdesinde `seconds` kelimesi bir daha gecmiyor (grep -n seconds tools/qa/visual.py -> yalnizca 118/203/211).
tools/qa/capture.py:137-138 -> def shoot(project, scene="", out=None, settle: int = 90)
tools/qa/shoot.gd:21 -> var _settle := 90        # ~3 sn @30fps
```

**Neden önemli:** Kullanici `--seconds 8` verip "daha uzun bekledim" sanabilir; hicbir sey degismez. Daha kotusu: dosyanin kendi olcumu 3 saniyenin yetmedigini soyluyor, calisan deger 3 saniye. Kunyede yazan "asil olcum parametresi" hicbir yerde kullanilmiyor. · güven: yuksek

### tools/qa/visual.py:142 — sifir-olcum-yesil

**İddia:** Referans karesi YOKSA arac onu sessizce kaydediyor ve bu durum `bad` listesine girmiyor — yani referanslari silinmis (ya da yeni eklenmis) bir sahne icin hicbir karsilastirma yapilmadigi halde "[görsel] -> PASS" basiliyor.

**Kanıt:**

```
tools/qa/visual.py:142 -> if record or not ref.exists():
tools/qa/visual.py:173 -> rows.append((k, f"REFERANS+EŞİK({calib[k]:.4f})", noise))
tools/qa/visual.py:186 -> bad = [r for r in rows if r[1] in ("REGRESYON", "BOYUT DEĞİŞTİ", "YAKALANAMADI")]
tools/qa/visual.py:191 -> print("[görsel] -> " + ("PASS" if not bad else "FAIL"))

"REFERANS+EŞİK(...)" durumu `bad` kumesinde yok; 64 sahnenin tamami bu yoldan gecse bile cikti PASS ve exit 0.
```

**Neden önemli:** 64 referansin tamami silinse arac sifir karsilastirmayla PASS verir — ve o kosuda EKRANDA NE VARSA yeni referans olur, yani bozuk bir ekran "dogru" olarak muhurlenir. Kunye bir oyunun kapsam disinda kaldigini kimsenin fark etmedigini zaten anlatiyor (77-81. satirlar); ayni sinif tuzak kayit yolunda duruyor. · güven: yuksek

### tools/qa/shoot.gd:226 — dar-kalip

**İddia:** `_freeze()` yalnizca CPUParticles2D ve GPUParticles2D yayicilarini durduruyor; 3B yayicilar (GPUParticles3D/CPUParticles3D) hic ele alinmiyor — oysa kunye ucuncu determinizm ayagini "Parcacik yayicilari durdurulur" diye yaziyor ve korunan bes oyunun besi 3B.

**Kanıt:**

```
tools/qa/shoot.gd:226-232 ->
func _freeze(n: Node) -> void:
	if n is CPUParticles2D:
		(n as CPUParticles2D).emitting = false
	elif n is GPUParticles2D:
		(n as GPUParticles2D).emitting = false
	for c in n.get_children():
		_freeze(c)
tools/qa/shoot.gd:13 -> ##   3) Parçacık yayıcıları durdurulur ve rastgele tohumlar sabitlenir
OLCTUM: `grep -rn "GPUParticles3D\|CPUParticles3D" games/ --include='*.gd'` (Eski harici) = 26 eslesme; ornekler games/bibo-dash/scripts/main.gd, games/bibo-bash/scripts/systems/break_lab.gd, games/bibo-market/scripts/main.gd ve her oyunun addons/umuty_engine/scripts/fx
```

**Neden önemli:** Determinizmin 2B/3B asimetrisi kunyede belirtilmemis. Pratikte `Engine.time_scale = 0` 3B parcaciklari da dondurmus olabilir (64 esigin tamami tabanda, yani olculen gurultu ~0) — bu yuzden iddiayi dusuk guvenle veriyorum: kesin olan, kodun kunyedeki kadar kapsayici olmadigi; dogrulamak Godot kosmayi gerektirir ve bu oturumda yasak. · güven: dusuk


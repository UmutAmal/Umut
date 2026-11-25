class_name OkeyStats
extends RefCounted
## İSTATİSTİK VE GÜNLÜK BONUS.
##
## NEDEN: okey uzun soluklu oynanır; oyuncu "ilerliyor muyum?" sorusuna cevap ister.
## Ayrıca skin kilitleri zaten oynanan el sayısına bağlı — o sayaç görünmezse
## kilitler keyfî görünür. Ticari uygulamaların hepsinde bu ekran var.
##
## SUNUCU YOK: her şey SaveBus'ta, cihazda. Gizlilik metnimizin "hiçbir veri
## toplanmaz" iddiası bu yüzden doğru kalır.

const KEYS := ["okey_hands", "okey_wins", "okey_best", "okey_streak",
			   "okey_streak_best", "okey_pair_wins", "okey_time_total"]

## ⚠ HER ANAHTARIN VARSAYILANI SIFIR DEĞİL.
##
## `get_all()` bütün anahtarları `get_value(k, 0)` ile okuyordu. Altısı için
## doğru; `okey_best` için YANLIŞ ve sessizce yanıltıcı:
##
##   · 101 Okey'de DÜŞÜK puan iyidir (bu dosyanın 44. satırındaki yorumun
##     kendisi bunu söylüyor), bu yüzden "henüz yok" değeri 9999.
##   · Ama `get_all()` anahtarı 0 ile DOLDURUYORDU. `stats_view.gd`
##     `data.get("okey_best", 9999)` yazıyor — anahtar VAR (değeri 0) olduğu
##     için yedek hiç devreye girmiyor ve "—" yerine **"En iyi puan: 0"**
##     yazılıyordu.
##   · Yani hiç el bitirmemiş oyuncu, oyunun verebileceği EN İYİ skoru
##     görüyordu. Hata yok, uyarı yok, test yok (`umuty-sessiz-yol-kusurlari`).
##
## Yedek artık anahtar BAŞINA. Yeni anahtar eklerken buraya da bak:
## sayaç mı (0), yoksa "henüz yok" eşiği olan bir ölçü mü?
const VARSAYILAN := {"okey_best": 9999, "okey_time_total": 0.0}

static func _sb():
	return Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")

static func get_all() -> Dictionary:
	var sb = _sb()
	if sb == null:
		return {}
	var d := {}
	for k in KEYS:
		d[k] = sb.call("get_value", k, VARSAYILAN.get(k, 0))
	return d

## El bitince çağrılır.
static func record_hand(won: bool, score: int, pair_win: bool, secs: float) -> void:
	var sb = _sb()
	if sb == null:
		return
	sb.call("set_value", "okey_hands", int(sb.call("get_value", "okey_hands", 0)) + 1)
	if won:
		sb.call("set_value", "okey_wins", int(sb.call("get_value", "okey_wins", 0)) + 1)
		var st := int(sb.call("get_value", "okey_streak", 0)) + 1
		sb.call("set_value", "okey_streak", st)
		if st > int(sb.call("get_value", "okey_streak_best", 0)):
			sb.call("set_value", "okey_streak_best", st)
		if pair_win:
			sb.call("set_value", "okey_pair_wins",
				int(sb.call("get_value", "okey_pair_wins", 0)) + 1)
	else:
		sb.call("set_value", "okey_streak", 0)
	# EN İYİ PUAN: 101'de DÜŞÜK puan iyidir, bu yüzden en DÜŞÜK saklanır.
	# Yüksek skoru "en iyi" saymak 101'de tam tersini ödüllendirirdi.
	var best = sb.call("get_value", "okey_best", 9999)
	if score < int(best):
		sb.call("set_value", "okey_best", score)
	sb.call("set_value", "okey_time_total",
		float(sb.call("get_value", "okey_time_total", 0.0)) + secs)
	sb.call("save_state")

## GÜNLÜK BONUS — her gün ilk açılışta ödül.
##
## ÖDÜL NEDEN "EL KREDİSİ": oyunda para/elmas ekonomisi yok ve uydurmak istemiyoruz
## (reklamsız, satın almasız bir oyun). Oyuncuyu geri getiren şey ilerlemenin
## hızlanması olsun: bonus doğrudan skin kilidi sayacına yazılır.
static func daily_check() -> Dictionary:
	var sb = _sb()
	if sb == null:
		return {"claimed": false}
	var today := Time.get_date_string_from_system()
	if String(sb.call("get_value", "okey_daily_day", "")) == today:
		return {"claimed": false}
	# ── SAAT HİLESİ KORUMASI ────────────────────────────────────────────────
	#
	# Eskiden yalnız takvim gününe bakılıyordu. Telefonun tarihini ileri alan
	# oyuncu hem bonusu hem SERİYİ tekrar tekrar alıyordu: bonus doğrudan
	# `okey_hands` sayacına yazıldığı ve skin kilitleri o sayaca bağlı olduğu
	# için, dakikalar içinde bütün skinler açılabiliyordu.
	#
	# Çevrimdışı oyunda tam koruma yok (cihaz saatinden başka kaynak yok).
	# İki katman ekleniyor: gerçek zamanda en az 20 saat geçmiş olmalı ve saat
	# geri alınmışsa (kayıtlı zaman gelecekte) bonus verilmez. Kayıtlı değer
	# SIFIRLANMAZ — sıfırlansaydı "ileri al, kap, geri al" döngüsü serbest kalırdı.
	var _son := float(sb.call("get_value", "okey_daily_ts", 0.0))
	var _simdi := float(Time.get_unix_time_from_system())
	if _son > 0.0:
		if _simdi < _son:
			return {"claimed": false}
		if _simdi - _son < 20.0 * 3600.0:
			return {"claimed": false}
	sb.call("set_value", "okey_daily_ts", _simdi)
	var streak := int(sb.call("get_value", "okey_daily_streak", 0))
	var yday := String(sb.call("get_value", "okey_daily_prev", ""))
	var dt := Time.get_unix_time_from_datetime_string(today + "T00:00:00")
	var prev_dt: float = Time.get_unix_time_from_datetime_string(yday + "T00:00:00") if yday != "" else 0.0
	# 48 saat içinde dönüldüyse seri sürer; daha uzun ara seriyi sıfırlar
	streak = (streak + 1) if (prev_dt > 0.0 and (dt - prev_dt) <= 172800.0) else 1
	var bonus: int = mini(2 + streak, 10)
	sb.call("set_value", "okey_daily_day", today)
	sb.call("set_value", "okey_daily_prev", today)
	sb.call("set_value", "okey_daily_streak", streak)
	sb.call("set_value", "okey_hands", int(sb.call("get_value", "okey_hands", 0)) + bonus)
	sb.call("save_state")
	return {"claimed": true, "streak": streak, "bonus": bonus}

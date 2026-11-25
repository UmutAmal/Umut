#!/usr/bin/env python3
"""Umuty — OYUNLARI iOS SİMÜLATÖRÜNDE ÇALIŞTIR (Xcode projesi üret → derle → aç).

NEDEN VAR
─────────
Programın iki hedefi var: Android ve iOS. Android tarafı emülatörde defalarca
elle oynandı. **iOS tarafı bugüne kadar bir kez bile çalıştırılmadı.** Gerekçe
"Apple Team ID yok" diye yazılıydı ve bu gerekçe YANLIŞTI: Team ID yalnız
GERÇEK CİHAZA imzalı kurulum ve App Store yüklemesi için gerekir. Simülatöre
kurulum imza istemez. Yani iOS'te hiç bakılmamış sekiz oyun, bakılabilirdi.

Bakınca da çıktı (bkz. docs/ELLE_TEST_BULGULARI.md): çentik payı, ekran oranı,
yazı tipi ve dokunma davranışı Android'dekiyle aynı değil.

ÜÇ ENGEL VE ÇÖZÜMLERİ
─────────────────────
1. **Godot dışa aktarmayı Team ID yokken reddediyor.** Doğrulama yalnız
   `is_empty()` bakıyor; içeriğe bakmıyor. Bu araç dışa aktarma süresince
   ön ayara `SIMULATOR0` yazıp İŞ BİTİNCE GERİ ALIR. Depoya yazılan değer
   değişmez — `--dogrula` ile kontrol edilebilir.

2. **Godot 4.6.2'nin resmî iOS şablonundaki simülatör kitaplığı yalnız
   x86_64.** `libgodot.ios.debug.xcframework/Info.plist` "arm64 ve x86_64
   destekliyorum" diyor, içindeki `libgodot.a` ise `lipo -info` ile tek
   mimarili çıkıyor: x86_64. Apple Silicon Mac'te simülatör arm64 koştuğu
   için bağlama şu hatayla düşüyor:

       Undefined symbols for architecture arm64: "_main"

   x86_64 derleyip Rosetta ile koşmak da olmuyor; iOS 27 çalışma zamanı
   x86_64 uygulamayı "geliştirici güncellemeli" diye reddediyor.

   Çözüm: eksik dilim KAYNAKTAN derlendi (Godot 4.6.2 kaynağı, `scons
   platform=ios target=template_debug arch=arm64 ios_simulator=yes`) ve
   `KITAPLIK` yoluna konuldu. Bu araç dışa aktarımdan sonra üretilen
   xcframework'ün simülatör dilimini `lipo -create` ile arm64+x86_64 yapar.
   **Yalnız simülatör dilimi** değişir; cihaz (arm64) dilimi resmî kalır,
   yani yayın derlemesi bu araçtan etkilenmez.

3. **Türkçe/İngilizce cihaz farkı.** Simülatörün dili `--dil` ile ayarlanır.

KULLANIM
────────
    python3 tools/qa/ios_sim.py --liste
    python3 tools/qa/ios_sim.py --oyun aurora-2048
    python3 tools/qa/ios_sim.py --oyun aurora-2048 --cihaz "iPhone 18 Pro"
    python3 tools/qa/ios_sim.py --hepsi --derle-yalniz
    python3 tools/qa/ios_sim.py --dogrula        # ön ayarlarda Team ID boş mu

Çıkış 0 = istenen her oyun derlendi (ve istendiyse kuruldu).
"""
from __future__ import annotations

import argparse
import pathlib
import plistlib
import re
import shutil
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
OYUNLAR_DIZIN = KOK / "games"
# Kaynaktan derlenen eksik dilim. Yoksa araç NEDENİNİ ve NASIL üretileceğini yazar.
KITAPLIK = pathlib.Path("/Volumes/ZA/.umuty-qa/ios/libgodot.ios.template_debug.arm64.simulator.a")
TUREV = pathlib.Path("/Volumes/ZA/.umuty-qa/ios/derived")
YER_TUTUCU = "SIMULATOR0"       # gerçek bir Apple Team ID DEĞİL; yalnız doğrulamayı geçmek için
VARSAYILAN_CIHAZ = "iPhone 18 Pro"


def kabuk(args: list[str], **kw) -> subprocess.CompletedProcess:
	return subprocess.run(args, capture_output=True, text=True, **kw)


def oyunlar() -> list[pathlib.Path]:
	return sorted(
		d for d in OYUNLAR_DIZIN.iterdir()
		if d.is_dir() and (d / "export_presets.cfg").is_file()
		and 'platform="iOS"' in (d / "export_presets.cfg").read_text(encoding="utf-8")
	)


def ios_bilgi(oyun: pathlib.Path) -> dict:
	"""Ön ayardan iOS alanlarını oku (bölüm başlıkları oyundan oyuna kayıyor)."""
	metin = (oyun / "export_presets.cfg").read_text(encoding="utf-8")
	# iOS ön ayarının [preset.N] numarasını bul, sonra [preset.N.options] bloğunu al.
	n = None
	for m in re.finditer(r"\[preset\.(\d+)\]\s*\nname=\"([^\"]*)\"", metin):
		if m.group(2) == "iOS":
			n = m.group(1)
	if n is None:
		raise SystemExit(f"{oyun.name}: iOS ön ayarı yok")
	blok = re.search(rf"\[preset\.{n}\](.*?)(?=\n\[preset\.|\Z)", metin, re.S).group(1)
	sec = re.search(rf"\[preset\.{n}\.options\](.*?)(?=\n\[preset\.|\Z)", metin, re.S).group(1)

	def al(kaynak: str, anahtar: str) -> str:
		m = re.search(rf"^{re.escape(anahtar)}=\"([^\"]*)\"", kaynak, re.M)
		return m.group(1) if m else ""

	yol = al(blok, "export_path")
	return {
		"preset": n,
		"export_path": yol,
		"xcodeproj": yol,
		"hedef": pathlib.Path(yol).stem,
		"bundle": al(sec, "application/bundle_identifier"),
		"min_ios": al(sec, "application/min_ios_version"),
	}


# ── 1. DIŞA AKTARMA ─────────────────────────────────────────────────────────

def disa_aktar(oyun: pathlib.Path, bilgi: dict) -> None:
	cfg = oyun / "export_presets.cfg"
	asil = cfg.read_text(encoding="utf-8")
	bos = 'application/app_store_team_id=""'
	if bos not in asil:
		raise SystemExit(
			f"{oyun.name}: ön ayarda boş Team ID satırı yok. "
			"Sahibi gerçek bir Team ID yazmışsa bu araç dokunmamalı — elle koş."
		)
	(oyun / pathlib.Path(bilgi["export_path"]).parent).mkdir(parents=True, exist_ok=True)
	try:
		cfg.write_text(asil.replace(bos, f'application/app_store_team_id="{YER_TUTUCU}"'), encoding="utf-8")
		s = kabuk(["godot", "--headless", "--path", str(oyun), "--export-debug", "iOS", bilgi["export_path"]])
	finally:
		# GERİ ALMA her durumda: hata, Ctrl-C, çıkış fark etmez.
		cfg.write_text(asil, encoding="utf-8")
	cikti = (s.stdout or "") + (s.stderr or "")
	if "ERROR: Project export" in cikti or not (oyun / bilgi["xcodeproj"]).exists():
		print(cikti[-2000:])
		raise SystemExit(f"{oyun.name}: iOS dışa aktarımı düştü")


# ── 2. EKSİK SİMÜLATÖR DİLİMİ ───────────────────────────────────────────────

def _mimariler(a_dosya: pathlib.Path) -> set[str]:
	"""`lipo -info` çıktısından YALNIZ mimari listesini ayıkla.

	KENDİ ARACIMDA BULUNAN KUSUR: ilk sürüm çıktının tamamında `"arm64" in ...`
	arıyordu. Çıktı dosya YOLUNU da içeriyor ve yol
	`ios-arm64_x86_64-simulator/libgodot.a` — yani x86_64'lük bir kitaplık için
	bile eşleşiyordu. Araç "dilim zaten arm64" deyip onarımı atlıyor, xcodebuild
	sessizce çalıştırılabilir dosyasız bir .app üretiyordu.
	"""
	c = kabuk(["lipo", "-info", str(a_dosya)]).stdout.strip()
	if ":" not in c:
		return set()
	return set(c.rsplit(":", 1)[1].split())


def dilim_onar(oyun: pathlib.Path, bilgi: dict) -> str:
	"""xcframework'ün simülatör dilimine arm64 ekle. Döndürülen yazı rapora girer."""
	kok = (oyun / bilgi["xcodeproj"]).parent
	cerceve = kok / f"{bilgi['hedef']}.xcframework"
	dilim = cerceve / "ios-arm64_x86_64-simulator" / "libgodot.a"
	if not dilim.exists():
		raise SystemExit(f"{oyun.name}: simülatör dilimi bulunamadı: {dilim}")
	if "arm64" in _mimariler(dilim):
		return "dilim zaten arm64 içeriyor"
	if not KITAPLIK.exists():
		raise SystemExit(
			"Eksik parça: arm64 simülatör kitaplığı yok.\n"
			f"  beklenen: {KITAPLIK}\n"
			"  üretimi  : Godot 4.6.2 kaynağında\n"
			"             scons platform=ios target=template_debug arch=arm64 ios_simulator=yes\n"
			"             bin/libgodot.ios.template_debug.arm64.simulator.a"
		)
	gecici = dilim.with_suffix(".x86_64.a")
	shutil.move(str(dilim), str(gecici))
	s = kabuk(["lipo", "-create", str(gecici), str(KITAPLIK), "-output", str(dilim)])
	if s.returncode != 0:
		shutil.move(str(gecici), str(dilim))
		raise SystemExit(f"{oyun.name}: lipo düştü\n{s.stderr}")
	gecici.unlink()
	return "simülatör dilimine arm64 eklendi (" + kabuk(["lipo", "-info", str(dilim)]).stdout.split(":")[-1].strip() + ")"


# ── 3. DERLEME ──────────────────────────────────────────────────────────────

def derle(oyun: pathlib.Path, bilgi: dict, cihaz: str) -> pathlib.Path:
	kok = (oyun / bilgi["xcodeproj"]).parent
	turev = TUREV / oyun.name
	s = kabuk([
		"xcodebuild", "-project", str(oyun / bilgi["xcodeproj"]),
		"-scheme", bilgi["hedef"], "-configuration", "Debug",
		"-sdk", "iphonesimulator", "-derivedDataPath", str(turev),
		"ARCHS=arm64", "ONLY_ACTIVE_ARCH=NO",
		"CODE_SIGNING_ALLOWED=NO", "CODE_SIGNING_REQUIRED=NO",
		"build",
	])
	uyg = turev / "Build/Products/Debug-iphonesimulator" / f"{bilgi['hedef']}.app"
	# .app KLASÖRÜNÜN VARLIĞI YETMEZ. xcodebuild bağlama düşse bile paket
	# klasörünü bırakıyor; içinde çalıştırılabilir dosya olmuyor ve hata
	# simülatöre kurulurken ("missing its bundle executable") ortaya çıkıyor.
	# Ölçülmesi gereken çıktı klasör değil, İKİLİ DOSYA.
	if not (uyg / bilgi["hedef"]).is_file():
		satirlar = [l for l in (s.stdout + s.stderr).splitlines() if "error:" in l or "Undefined" in l]
		print("\n".join(satirlar[-15:]) or (s.stdout + s.stderr)[-2000:])
		raise SystemExit(f"{oyun.name}: xcodebuild düştü")
	return uyg


# ── 4. KURULUM ──────────────────────────────────────────────────────────────

def cihaz_ac(cihaz: str) -> None:
	s = kabuk(["xcrun", "simctl", "list", "devices", "available"])
	if cihaz not in s.stdout:
		raise SystemExit(f"'{cihaz}' adlı simülatör yok. `xcrun simctl list devices available` ile bak.")
	for satir in s.stdout.splitlines():
		if cihaz in satir and "Booted" in satir:
			return
	kabuk(["xcrun", "simctl", "boot", cihaz])


def kur_ac(uyg: pathlib.Path, bundle: str, cihaz: str) -> None:
	cihaz_ac(cihaz)
	s = kabuk(["xcrun", "simctl", "install", cihaz, str(uyg)])
	if s.returncode != 0:
		raise SystemExit(f"kurulum düştü: {s.stderr.strip()}")
	s = kabuk(["xcrun", "simctl", "launch", cihaz, bundle])
	if s.returncode != 0:
		raise SystemExit(f"açılış düştü: {s.stderr.strip()}")


# ── DOĞRULAMA ───────────────────────────────────────────────────────────────

def dogrula() -> int:
	kotu = 0
	for oyun in oyunlar():
		metin = (oyun / "export_presets.cfg").read_text(encoding="utf-8")
		if YER_TUTUCU in metin:
			print(f"  ✗ {oyun.name}: ön ayarda YER TUTUCU kalmış — geri alma çalışmamış")
			kotu += 1
		else:
			print(f"  ✓ {oyun.name}: Team ID depoda boş")
	return kotu


def main() -> int:
	ap = argparse.ArgumentParser()
	ap.add_argument("--oyun")
	ap.add_argument("--hepsi", action="store_true")
	ap.add_argument("--liste", action="store_true")
	ap.add_argument("--dogrula", action="store_true")
	ap.add_argument("--derle-yalniz", action="store_true", help="kurma ve açma")
	ap.add_argument("--cihaz", default=VARSAYILAN_CIHAZ)
	a = ap.parse_args()

	if a.liste:
		for o in oyunlar():
			b = ios_bilgi(o)
			print(f"{o.name:16s} {b['bundle']:26s} min iOS {b['min_ios']}")
		return 0
	if a.dogrula:
		return 1 if dogrula() else 0

	hedefler = oyunlar() if a.hepsi else [OYUNLAR_DIZIN / a.oyun] if a.oyun else []
	if not hedefler:
		ap.error("--oyun ya da --hepsi ver")

	kotu = 0
	for oyun in hedefler:
		bilgi = ios_bilgi(oyun)
		print(f"[ios] {oyun.name}  ({bilgi['bundle']})")
		try:
			disa_aktar(oyun, bilgi)
			print("      " + dilim_onar(oyun, bilgi))
			uyg = derle(oyun, bilgi, a.cihaz)
			print(f"      derlendi: {uyg.name}")
			if not a.derle_yalniz:
				kur_ac(uyg, bilgi["bundle"], a.cihaz)
				print(f"      {a.cihaz} üzerinde açıldı")
		except SystemExit as e:
			print(f"      DÜŞTÜ: {e}")
			kotu += 1
	print(f"\n[ios] {len(hedefler) - kotu}/{len(hedefler)} tamam")
	return 1 if kotu else 0


if __name__ == "__main__":
	sys.exit(main())

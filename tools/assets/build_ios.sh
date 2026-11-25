#!/usr/bin/env bash
# Umuty — iOS DERLEME ZİNCİRİ (Godot dışa aktarımı → Xcode → .app)
#
# NEDEN VAR: Godot 4.6.2'nin ürettiği Xcode projesi Xcode 26.6 ile OLDUĞU GİBİ
# DERLENMİYOR. Bağlayıcı hatası:
#     Undefined symbols for architecture arm64:
#       "value witness table for Builtin.NativeObject" ... GeneratedAssetSymbols.o
#
# SEBEP: Xcode 15+ varlık kataloğu için `GeneratedAssetSymbols.swift` üretiyor; bu
# dosya Swift çalışma zamanı üstverisi istiyor ama Godot'un ürettiği hedef hiçbir
# Swift kütüphanesi bağlamıyor. Godot yalnız boş bir `dummy.swift` koyuyor.
#
# ÇÖZÜM (ölçüldü, 7 farklı deneme sonrası): varlık sembolü üretimini kapat.
#     ASSETCATALOG_COMPILER_GENERATE_ASSET_SYMBOLS=NO
# Bu semboller yalnız Swift'ten varlık adına erişmek için kolaylık API'sidir;
# oyun onları kullanmaz. İkonlar ve `Assets.car` normal şekilde paketlenir
# (doğrulandı: AppIcon60x60@2x.png, AppIcon76x76@2x~ipad.png, Assets.car pakette).
#
# ⚠ TUZAK: aynı türetilmiş-veri kökünde daha önce SİMÜLATÖR derlemesi yapıldıysa
# bağlayıcı oradan simülatör dylib'i kapıyor ve
#     ld: building for 'iOS', but linking in dylib ... built for 'iOS-simulator'
# hatası veriyor. Bu yüzden betik her koşuda türetilmiş veriyi TEMİZLER.
#
# Kullanım: tools/assets/build_ios.sh <oyun> [çıktı-dizini]
set -euo pipefail
GAME="${1:?kullanım: build_ios.sh <oyun> [çıktı]}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${2:-$ROOT/build/ios/$GAME}"
GODOT="${GODOT:-$(command -v godot || echo "$HOME/.local/bin/godot")}"

# ── ÇIKTI DİZİNİ KORUMASI ─────────────────────────────────────────────────
# 2026-11-25'te bulundu: bu betik ikinci argümanı doğrulamadan `rm -rf "$OUT"`
# çalıştırıyordu. `build_ios.sh bibo-bash /Volumes/ZA` gibi bir çağrı hedef
# klasörün tamamını silerdi. Aşağıdaki denetimler o kapıyı kapatır.
if [ -z "$OUT" ] || [ "$OUT" = "/" ]; then
  echo "   ✗ çıktı dizini boş ya da kök dizin: '$OUT'" >&2; exit 2
fi
OUT_ABS="$(cd "$OUT" 2>/dev/null && pwd || { mkdir -p "$OUT" && cd "$OUT" && pwd; })"
case "$OUT_ABS" in
  "$ROOT"|"$ROOT"/*) : ;;                       # depo içi — normal
  *)
    if [ "${IZIN:-0}" != "1" ]; then
      echo "   ✗ çıktı dizini depo dışında: $OUT_ABS" >&2
      echo "     Bilerek depo dışına yazıyorsanız IZIN=1 ile tekrar çalıştırın." >&2
      exit 2
    fi ;;
esac
if [ "$OUT_ABS" = "$ROOT" ] || [ "$ROOT" = "${OUT_ABS%/}"* ]; then
  echo "   ✗ çıktı dizini depo kökünü kapsıyor: $OUT_ABS" >&2; exit 2
fi

echo "[1/3] Godot → Xcode projesi"
rm -rf "$OUT"; mkdir -p "$OUT"
# ── YAYIN MI HATA AYIKLAMA MI ─────────────────────────────────────────────
# 2026-11-08'de bulundu: bu betik SABİT `--export-debug` kullanıyordu ve elde
# duran sekiz Xcode projesinin sekizi de HATA AYIKLAMA derlemesiydi — hiçbiri
# App Store'a yüklenemez. Betik "başarılı" dediği için bu ancak yükleme
# denendiğinde fark edilirdi; yani yeşil bir çıktı, yüklenemez bir ürünü
# gizliyordu.
# Varsayılan artık YAYIN. Cihazda hata ayıklamak için: BICIM=debug ./build_ios.sh
BICIM="${BICIM:-release}"
if [ "$BICIM" = "debug" ]; then GODOT_BAYRAK="--export-debug"; XC_CONF="Debug"
else GODOT_BAYRAK="--export-release"; XC_CONF="Release"; fi
echo "       biçim: $BICIM"
"$GODOT" --headless --path "$ROOT/games/$GAME" $GODOT_BAYRAK "iOS" "$OUT/$GAME.xcodeproj" \
  || { echo "   ✗ dışa aktarma başarısız — Apple Ekip Kimliği preset'te tanımlı mı?"; exit 1; }

# ── PROJE ADI ÜRETİLENDEN OKUNUR ──────────────────────────────────────────
# 2026-11-25'te bulundu: ad `sed -E 's/(^|-)([a-z])/\U\2/g'` ile türetiliyordu.
# BSD sed `\U` desteklemez; ölçüldü: `bibo-bash` → `UbiboUbash`. Gerçek proje
# `bibobash.xcodeproj`, şema `bibobash` olduğu için xcodebuild var olmayan bir
# hedef arıyordu. Ad artık Godot'un ÜRETTİĞİ projeden okunur — tahmin yok.
XCODEPROJ="$(find "$OUT" -maxdepth 1 -name '*.xcodeproj' -type d | head -1)"
if [ -z "$XCODEPROJ" ]; then
  echo "   ✗ dışa aktarma .xcodeproj üretmedi: $OUT" >&2; exit 1
fi
NAME="$(basename "$XCODEPROJ" .xcodeproj)"
echo "       proje: $NAME"

echo "[2/3] Xcode → arm64 cihaz ikilisi"
rm -rf "$OUT/dd"
( cd "$OUT" && xcodebuild -project "$NAME.xcodeproj" -scheme "$NAME" \
    -sdk iphoneos -configuration "$XC_CONF" -derivedDataPath "$OUT/dd" -arch arm64 \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
    ASSETCATALOG_COMPILER_GENERATE_ASSET_SYMBOLS=NO \
    build > "$OUT/build.log" 2>&1 ) \
  || { echo "   ✗ derleme başarısız — ayrıntı: $OUT/build.log"; tail -20 "$OUT/build.log"; exit 1; }

echo "[3/3] doğrulama"
APP="$(find "$OUT/dd" -path "*.app" -maxdepth 5 -type d | head -1)"
if [ -z "$APP" ]; then
  echo "   ✗ derleme .app üretmedi — ayrıntı: $OUT/build.log" >&2; exit 1
fi
# Yürütülebilir adı Info.plist'ten okunur; şema adıyla aynı olmak zorunda değil.
BIN_ADI="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$APP/Info.plist" 2>/dev/null || echo "$NAME")"
BIN="$APP/$BIN_ADI"
echo "   uygulama : $APP"
echo "   mimari   : $(lipo -info "$BIN" | sed 's/.*: //')"
echo "   boyut    : $(du -sh "$APP" | cut -f1)"
echo "   diller   : $(ls "$APP" | grep -c lproj) dil"
echo "   ikon     : $(ls "$APP" | grep -c 'AppIcon\|Assets.car') dosya"
echo "   gizlilik : $([ -f "$APP/PrivacyInfo.xcprivacy" ] && echo VAR || echo YOK)"
echo "✓ hazır — imzalama için Xcode'da açın (Product → Archive)"

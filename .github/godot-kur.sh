#!/usr/bin/env bash
# GitHub Actions için Godot ve dışa aktarma kalıplarını kurar: bash .github/godot-kur.sh mac|linux
# Resmî sürümden indirir, SHA-512 özetini doğrular. Kalıplardan yalnız gerekeni açar; kurulu olanı yeniden indirmez.
# Sürüm değişirse özetler https://github.com/godotengine/godot/releases içindeki SHA512-SUMS.txt dosyasından alınır.
set -euo pipefail

SURUM=4.7.2
KALIP_OZET=ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079
case "${1:-}" in
  mac)
    DOSYA="Godot_v$SURUM-stable_macos.universal.zip"
    OZET=38aa16e5bba2083941fc5b3e54be0089bd4cc35e32415f5b9fd9a8a6a7b9818255d44532ea8ef94b5aef56c4b407c2d634fa4f657e4ebe681ebbf59b7bac69ca
    GODOT_YOLU="$HOME/godot/Godot.app/Contents/MacOS/Godot"
    KALIP="$HOME/Library/Application Support/Godot/export_templates/$SURUM.stable"
    GEREK=(version.txt ios.zip) ;;
  linux)
    DOSYA="Godot_v$SURUM-stable_linux.x86_64.zip"
    OZET=9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65
    GODOT_YOLU="$HOME/godot/Godot_v$SURUM-stable_linux.x86_64"
    KALIP="$HOME/.local/share/godot/export_templates/$SURUM.stable"
    GEREK=(version.txt android_debug.apk android_release.apk) ;;
  *) echo "Kullanım: godot-kur.sh mac|linux" >&2; exit 2 ;;
esac

GECICI="$(mktemp -d)"
trap 'rm -rf "$GECICI"' EXIT

# indir <dosya> <özet>
indir() {
  echo "İndiriliyor: $1"
  curl -fsSL --retry 3 --retry-delay 5 -o "$GECICI/$1" "https://github.com/godotengine/godot/releases/download/$SURUM-stable/$1"
  local gelen
  if command -v sha512sum >/dev/null; then gelen="$(sha512sum < "$GECICI/$1")"; else gelen="$(shasum -a 512 < "$GECICI/$1")"; fi
  if [ "${gelen%% *}" != "$2" ]; then echo "Özet tutmadı: $1" >&2; exit 1; fi
  echo "Özet doğru: $1"
}

if [ ! -f "$GODOT_YOLU" ]; then
  indir "$DOSYA" "$OZET"
  mkdir -p "$HOME/godot"
  unzip -q -o "$GECICI/$DOSYA" -d "$HOME/godot"
  chmod +x "$GODOT_YOLU"
fi

EKSIK=0
for f in "${GEREK[@]}"; do [ -s "$KALIP/$f" ] || EKSIK=1; done
if [ "$EKSIK" = 1 ]; then
  indir "Godot_v$SURUM-stable_export_templates.tpz" "$KALIP_OZET"
  mkdir -p "$KALIP"
  unzip -q -o -j "$GECICI/Godot_v$SURUM-stable_export_templates.tpz" "${GEREK[@]/#/templates/}" -d "$KALIP"
fi

[ "$(tr -d '[:space:]' < "$KALIP/version.txt")" = "$SURUM.stable" ] || { echo "Kalıp sürümü uymuyor" >&2; exit 1; }
# Sonraki adımlar Godot'yu buradan bulur (.claude/betik/godot.mjs).
if [ -n "${GITHUB_ENV:-}" ]; then echo "GODOT=$GODOT_YOLU" >> "$GITHUB_ENV"; fi
echo "Godot $SURUM hazır."

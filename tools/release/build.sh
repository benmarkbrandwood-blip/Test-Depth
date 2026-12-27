#!/bin/bash
# Builds Test Depth for Linux, Windows and macOS into dist/ and packs each into one file for testers.
# Needs the Godot 4.8 export templates (~/.local/share/godot/export_templates/4.8.stable) and the three presets in game/export_presets.cfg.
#   tools/release/build.sh            all three
#   tools/release/build.sh linux      one of: linux windows macos
# Do not run it while the operator's game is open (it runs --import).
set -e
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GODOT="${GODOT:-$HOME/Applications/godot-4.8/Godot_v4.8-stable_linux.x86_64}"
VERSION="$(cat "$ROOT/VERSION")"
OUT="$ROOT/dist"
want="${1:-all}"
mkdir -p "$OUT"
cd "$ROOT/game"
printf '{\n "version": "%s"\n}\n' "$VERSION" > data/build.json      # the version the fault report names
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true

readme() {   # readme PLATFORM  -> the short note put beside the game
	cat "$ROOT/docs/beta/PLAYING-$1.txt"
	echo
	cat "$ROOT/docs/beta/PLAYING-common.txt"
}

pack_linux() {
	rm -rf "$OUT/linux"; mkdir -p "$OUT/linux/TestDepth"
	"$GODOT" --headless --path . --export-release "Linux" "$OUT/linux/TestDepth/TestDepth.x86_64" 2>&1 | grep -i "error" || true
	cp "$ROOT/game/legal/"* "$ROOT/docs/beta/FEEDBACK.txt" "$OUT/linux/TestDepth/"
	readme linux > "$OUT/linux/TestDepth/PLAYING.txt"
	chmod +x "$OUT/linux/TestDepth/TestDepth.x86_64"
	(cd "$OUT/linux" && tar -czf "$OUT/TestDepth-$VERSION-linux.tar.gz" TestDepth)
}
pack_windows() {
	rm -rf "$OUT/windows"; mkdir -p "$OUT/windows/TestDepth"
	"$GODOT" --headless --path . --export-release "Windows Desktop" "$OUT/windows/TestDepth/TestDepth.exe" 2>&1 | grep -i "error" || true
	cp "$ROOT/game/legal/"* "$ROOT/docs/beta/FEEDBACK.txt" "$OUT/windows/TestDepth/"
	readme windows > "$OUT/windows/TestDepth/PLAYING.txt"
	(cd "$OUT/windows" && zip -qr "$OUT/TestDepth-$VERSION-windows.zip" TestDepth)
}
pack_macos() {
	rm -rf "$OUT/macos"; mkdir -p "$OUT/macos"
	"$GODOT" --headless --path . --export-release "macOS" "$OUT/macos/TestDepth.zip" 2>&1 | grep -i "error" || true
	# the zip holds the .app; add the notes beside it in a wrapper zip
	mkdir -p "$OUT/macos/wrap"; (cd "$OUT/macos/wrap" && unzip -q ../TestDepth.zip)
	cp "$ROOT/game/legal/"* "$ROOT/docs/beta/FEEDBACK.txt" "$OUT/macos/wrap/"
	readme macos > "$OUT/macos/wrap/PLAYING.txt"
	(cd "$OUT/macos/wrap" && zip -qry "$OUT/TestDepth-$VERSION-macos.zip" .)
}
case "$want" in
	linux) pack_linux ;;
	windows) pack_windows ;;
	macos) pack_macos ;;
	all) pack_linux; pack_windows; pack_macos ;;
	*) echo "linux, windows, macos or all"; exit 1 ;;
esac
cd "$OUT" && sha256sum TestDepth-"$VERSION"-* > SHA256SUMS.txt && cat SHA256SUMS.txt

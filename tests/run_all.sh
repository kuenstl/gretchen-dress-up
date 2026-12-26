#!/bin/sh
# Runs all checks, several at the same time. Usage: tests/run_all.sh [path to godot] [folder for the logs]
godot="$(command -v "${1:-godot}")" || { echo "Godot not found"; exit 1; }
if [ -n "$2" ]; then mkdir -p "$2"; logs="$(cd "$2" && pwd)"; else logs="$(mktemp -d)"; fi
cd "$(dirname "$0")/.." || exit 1
tests="$PWD/tests"
failed=0
bad() { failed=1; echo "--- FAILED: $1"; grep -hE "FAILED|ERROR|fehlt" "$logs/$1.log" | head -20; }

# Godot always ends with 0 after an import, so the messages decide. The very first import complains about
# the font of the theme, because the font is not imported yet. The second one has to be clean.
"$godot" --headless --import >"$logs/import_first.log" 2>&1
"$godot" --headless --import >"$logs/import.log" 2>&1
grep -qE "ERROR|Parse Error" "$logs/import.log" && bad import

parts="units bath order clothes album layout"
for part in $parts; do
	timeout 300 "$godot" --headless --fixed-fps 60 res://tests/run_tests.tscn -- --part="$part" >"$logs/$part.log" 2>&1 &
done
sh tests/test_check_private.sh >"$logs/check_private.log" 2>&1 &
wait
for part in $parts check_private; do
	grep -E "checks, " "$logs/$part.log"
	# A script error does not end a test and is not counted by it, so the messages are checked as well.
	if ! grep -q "checks, 0 failed" "$logs/$part.log" || grep -qE "SCRIPT ERROR|^ERROR|Bild fehlt|Geräusch fehlt" "$logs/$part.log"; then
		bad "$part"
	fi
done

"$godot" --headless --export-pack Android "$logs/game.pck" >"$logs/export.log" 2>&1
if [ -f "$logs/game.pck" ]; then
	(cd "$logs" && "$godot" --headless --main-pack game.pck --script "$tests/check_export.gd") >"$logs/export_check.log" 2>&1 || bad export_check
	grep "^export: " "$logs/export_check.log"
	rm "$logs/game.pck"
else
	bad export
fi
[ "$failed" = 0 ] && echo "All checks passed."
[ -n "$2" ] || rm -r "$logs"
exit "$failed"

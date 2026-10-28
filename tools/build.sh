#!/bin/bash
# Builds the Counter-Strike: Source package in build/package (drop its addons folder into the server's cstrike folder).
#   SPCOMP=/path/to/sourcemod-1.12/addons/sourcemod/scripting/spcomp64 tools/build.sh
# Build with the SourceMod 1.12 compiler: its plugins load on SourceMod 1.12 and later (1.13 builds do not load on 1.12).
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
SPCOMP=${SPCOMP:-spcomp64}
SRC=$ROOT/addons/sourcemod/scripting
OUT=$ROOT/build/package/addons/sourcemod

rm -rf "$ROOT/build"
mkdir -p "$OUT/plugins"
cp -r "$ROOT/addons/sourcemod/configs" "$ROOT/addons/sourcemod/translations" "$SRC" "$OUT/"
"$SPCOMP" "$SRC/thc_rpg.sp" -i"$SRC" -i"$SRC/include" -o"$OUT/plugins/thc_rpg.smx" > "$ROOT/build/thc_rpg.log" 2>&1 || {
  cat "$ROOT/build/thc_rpg.log"
  exit 1
}
if grep -q "warning" "$ROOT/build/thc_rpg.log"; then
  grep "warning" "$ROOT/build/thc_rpg.log"
fi
rm -f "$ROOT/build/thc_rpg.log"
echo "thc_rpg.smx -> $ROOT/build/package"

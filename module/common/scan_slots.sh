#!/system/bin/sh
BIN="${0%/*}/comb-scan"
F="$1"; MODE="$2"; CH="$3"; KEYS="$4"; shift 4
if [ -x "$BIN" ] && "$BIN" slots "$F" "$MODE" "$CH" "$KEYS" "$@" 2>/dev/null; then exit 0; fi
A="$(dirname "$0")/check_slots.awk"
for p in "$@"; do
    M=$(awk -v PKG="$p" -v KEYS="$KEYS" -v MODE="$MODE" -v CHAIN="$CH" -f "$A" "$F" 2>/dev/null | tr '\n' '|')
    M=${M%|}
    echo "$p	${M:-OK}"
done

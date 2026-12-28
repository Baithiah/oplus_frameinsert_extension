#!/system/bin/sh
BIN="${0%/*}/comb-scan"
OUT="$1"; shift
[ -x "$BIN" ] || exit 1
"$BIN" audit "$@" > "$OUT" 2>/dev/null || exit 1
grep -q '^AUDIT_DONE$' "$OUT" || exit 1
exit 0

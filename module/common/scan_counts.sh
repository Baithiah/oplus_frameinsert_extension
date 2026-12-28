#!/system/bin/sh
BIN="${0%/*}/comb-scan"
FA="$1"; FB="$2"; shift 2
if [ -x "$BIN" ] && "$BIN" "$FA" "$FB" "$@" 2>/dev/null; then exit 0; fi
for p in "$@"; do
    echo "$p $(grep -oF "$p" "$FA" 2>/dev/null | wc -l) $(grep -oF "$p" "$FB" 2>/dev/null | wc -l)"
done

#!/system/bin/sh
BIN="${0%/*}/comb-scan"
GF="$1"; MF="$2"; shift 2
if [ -x "$BIN" ] && "$BIN" detect "$GF" "$MF" "$@" 2>/dev/null; then exit 0; fi
A="$(dirname "$0")/detect_chain.awk"
for p in "$@"; do
    D=$(awk -v PKG="$p" -v GF="$GF" -v MF="$MF" -f "$A" 2>/dev/null)
    echo "$p ${D:-2.0 补全}"
done

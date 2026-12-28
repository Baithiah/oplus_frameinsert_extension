#!/system/bin/sh
LF=""
for p in "$1/common/.lang" /data/adb/oplus_frameinsert_backup/lang; do
    [ -f "$p" ] || continue
    v=$(head -n 1 "$p" 2>/dev/null)
    case "$v" in en|zh) LF=$v; break ;; esac
done
[ -n "$LF" ] || LF=zh
T() { [ "$LF" = en ] && echo "$2" || echo "$1"; }

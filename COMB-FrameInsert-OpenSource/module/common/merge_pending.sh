#!/system/bin/sh
MODDIR=$1
[ -f "$MODDIR/module.prop" ] || MODDIR=${0%/*/*}
[ -f "$MODDIR/module.prop" ] || exit 0
C="$MODDIR/common"
CFG="$C/packages.txt"
P=/data/adb/oplus_frameinsert_backup/.pending_pkgs
F="$C/.fresh_pkgs"
[ -f "$P" ] || exit 0
[ -f "$CFG" ] || exit 0
AWK=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWK="$c awk"; break; }
done
[ -n "$AWK" ] || { command -v awk >/dev/null 2>&1 && AWK=awk; }
[ -n "$AWK" ] || exit 0
T="$CFG.tmp"
$AWK -v P="$P" '
BEGIN {
    while ((getline l < P) > 0) {
        sub(/\r$/, "", l); split(l, A, /[ \t]+/)
        if (A[1] ~ /^(2\.0|1\.0|auto)$/ && A[2] ~ /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/)
            Q[A[2]] = A[1]
    }
    close(P)
}
{ C[++n] = $0; t = $0; sub(/^[ \t]*/, "", t); split(t, B, /[ \t]+/); if (B[2] != "") HAVE[B[2]] = 1 }
END {
    for (p in Q) if (!(p in HAVE)) print Q[p] " " p
    for (i = 1; i <= n; i++) print C[i]
}
' "$CFG" > "$T" 2>/dev/null || { rm -f "$T"; exit 0; }
[ -s "$T" ] || { rm -f "$T"; exit 0; }
chmod --reference="$CFG" "$T" 2>/dev/null
chcon --reference="$CFG" "$T" 2>/dev/null
mv -f "$T" "$CFG" || { rm -f "$T"; exit 0; }
$AWK -v P="$P" -v F="$F" '
BEGIN { while ((getline l < F) > 0) { sub(/\r$/, "", l); split(l, A, /[ \t]+/); if (A[2] != "") O[A[2]] = 1 } close(F)
        while ((getline l < P) > 0) { sub(/\r$/, "", l); split(l, B, /[ \t]+/); if (B[2] != "") O[B[2]] = 1 } close(P)
        for (p in O) print p }
' /dev/null > "$F.tmp" 2>/dev/null && mv -f "$F.tmp" "$F" 2>/dev/null
rm -f "$P"
exit 0

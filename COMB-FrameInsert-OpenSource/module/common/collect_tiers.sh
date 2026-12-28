#!/system/bin/sh
MODDIR=$1
[ -f "$MODDIR/module.prop" ] || MODDIR=${0%/*/*}
[ -f "$MODDIR/module.prop" ] || exit 0
C="$MODDIR/common"
M=/my_product/etc/extension/sys_game_manager_config.json
TAF="$C/fps_tiers_all.txt"
[ -f "$TAF" ] && grep -qiE '^[ \t]*OFF[ \t]*$' "$TAF" && exit 0
AWK=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWK="$c awk"; break; }
done
[ -n "$AWK" ] || { command -v awk >/dev/null 2>&1 && AWK=awk; }
[ -n "$AWK" ] || exit 0
{
    [ -f "$TAF" ] && $AWK '!/^[ \t]*#/ && NF { for (i=1;i<=NF;i++) if ($i !~ /^[Oo][Ff][Ff]$/) print $i }' "$TAF" 2>/dev/null
    [ -f "$M" ] && $AWK '
    /"frameQualityConfig"[ \t]*:/ { inq = 1 }
    inq && /^[ \t]*"[0-9]+"[ \t]*:/ {
        k = $0; ind = $0; sub(/[^ \t].*$/, "", ind)
        L = length(ind); sub(/^[ \t]*"/, "", k); sub(/".*$/, "", k)
        if (k ~ /^[0-9]+$/) {
            if (L > maxL) { maxL = L; n = 0 }
            if (L == maxL) A[++n] = k
        }
    }
    END { for (i = 1; i <= n; i++) print A[i] }
    ' "$M" 2>/dev/null
} | $AWK 'NF && $1 ~ /^[0-9]+$/ && !seen[$1]++ { A[++n] = $1 + 0 }
END { for (i=1;i<=n;i++) for (j=i+1;j<=n;j++) if (A[j] < A[i]) { t=A[i]; A[i]=A[j]; A[j]=t }
      for (i=1;i<=n;i++) printf "%s%s", (i>1?" ":""), A[i]
      if (n) printf "\n" }'
exit 0

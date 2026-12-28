#!/system/bin/sh
D=$1; shift
[ -f "$D/module.prop" ] || exit 1
N=0
while [ $# -ge 2 ]; do
    CH=$1; PKG=$2; shift 2
    case "$CH" in 2.0|1.0|auto) ;; *) exit 1 ;; esac
    case "$PKG" in ''|*[!A-Za-z0-9_.]*) exit 1 ;; esac
    sh "$D/common/pkg_edit.sh" add "$CH" "$PKG" >/dev/null 2>&1 || exit 1
    N=$((N+1))
done
[ "$N" -gt 0 ] || exit 1
sh "$D/action.sh" "$D"

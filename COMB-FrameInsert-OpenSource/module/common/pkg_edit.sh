#!/system/bin/sh
ACT=$1
CHAIN=$2
PKG=$3
MODDIR=${0%/*/*}
case "$MODDIR" in
  *modules_update*|'') MODDIR= ;;
esac
[ -f "$MODDIR/module.prop" ] || MODDIR=
[ -n "$MODDIR" ] || MODDIR=$(head -n 1 /data/adb/oplus_frameinsert_backup/module_dir.txt 2>/dev/null)
case "$MODDIR" in *modules_update*|'') MODDIR= ;; esac
[ -n "$MODDIR" ] || MODDIR=/data/adb/modules/oplus_frameinsert_extension
[ -f "$MODDIR/module.prop" ] || { echo "[pkg_edit] invalid module dir: $MODDIR"; echo __KSU_RC__1; exit 1; }
CFG="$MODDIR/common/packages.txt"
FRESH="$MODDIR/common/.fresh_pkgs"
AF="$MODDIR/common/.autofill"
EXCL="$MODDIR/common/autofill_excluded.txt"

fail() { echo "$1"; echo __KSU_RC__1; exit 1; }
ok() { echo "$1"; echo __KSU_RC__0; exit 0; }

[ -f "$CFG" ] || fail "[pkg_edit] missing packages.txt"
case "$ACT" in add|del) ;; *) fail "[pkg_edit] bad action" ;; esac
case "$CHAIN" in 2.0|1.0|auto) ;; *) fail "[pkg_edit] bad chain" ;; esac
case "$PKG" in
  ''|*[!A-Za-z0-9_.]*) fail "[pkg_edit] bad package" ;;
esac

KEY="$CHAIN $PKG"
TMP="$CFG.tmp"

if [ "$ACT" = add ]; then
    grep -Fq "$KEY" "$CFG" && ok "[add] already in list"
    awk -v K="$KEY" '
    BEGIN { done = 0 }
    {
        if (!done && $0 !~ /^[ \t]*#/ && $0 !~ /^[ \t]*$/) { print K; done = 1 }
        print
    }
    END { if (!done) print K }
    ' "$CFG" > "$TMP" 2>/dev/null || { rm -f "$TMP"; fail "[add] build failed"; }
    [ -s "$TMP" ] || { rm -f "$TMP"; fail "[add] empty result"; }
    chmod --reference="$CFG" "$TMP" 2>/dev/null
    chcon --reference="$CFG" "$TMP" 2>/dev/null
    mv -f "$TMP" "$CFG" || { rm -f "$TMP"; fail "[add] replace failed"; }
    grep -Fxq "$PKG" "$FRESH" 2>/dev/null || echo "$PKG" >> "$FRESH" 2>/dev/null
    ok "[add] $KEY"
else
    grep -Fq "$KEY" "$CFG" || ok "[del] not in list"
    grep -vF "$KEY" "$CFG" > "$TMP" 2>/dev/null || { rm -f "$TMP"; fail "[del] build failed"; }
    [ -s "$TMP" ] || { rm -f "$TMP"; fail "[del] empty result"; }
    chmod --reference="$CFG" "$TMP" 2>/dev/null
    chcon --reference="$CFG" "$TMP" 2>/dev/null
    mv -f "$TMP" "$CFG" || { rm -f "$TMP"; fail "[del] replace failed"; }
    if [ -f "$FRESH" ]; then
        grep -vxF "$PKG" "$FRESH" > "$TMP" 2>/dev/null
        mv -f "$TMP" "$FRESH" 2>/dev/null
    fi
    if [ -f "$AF" ] && grep -Fxq "$PKG" "$AF" 2>/dev/null; then
        grep -Fxq "$PKG" "$EXCL" 2>/dev/null || echo "$PKG" >> "$EXCL" 2>/dev/null
    fi
    ok "[del] $KEY"
fi

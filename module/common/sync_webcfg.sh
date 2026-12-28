#!/system/bin/sh
MODDIR=$1
[ -f "$MODDIR/module.prop" ] || MODDIR=${0%/*/*}
CFG="$MODDIR/common/packages.txt"
OUT="$MODDIR/webroot/packages.js"
[ -f "$CFG" ] || exit 0
[ -d "$MODDIR/webroot" ] || exit 0

AWKB=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWKB="$c awk"; break; }
done
[ -n "$AWKB" ] || { command -v awk >/dev/null 2>&1 && AWKB=awk; }
[ -n "$AWKB" ] || exit 0

emit_arr() {
    echo "  $1: ["
    $AWKB 'function esc(s,t){t=s;gsub(/\\/,"\\\\",t);gsub(/"/,"\\\"",t);return t} NF{print "    \"" esc($0) "\","}' 2>/dev/null | sed '$ s/,$//'
    echo "  ],"
}

TMP="$OUT.tmp"
{
    echo '/* 由 common/sync_webcfg.sh 从 common/packages.txt 生成，勿手改 */'
    echo 'window.__PKG_DATA__ = ['
    $AWKB '
    function esc(s,  t) {
        t = s
        gsub(/\\/, "\\\\", t)
        gsub(/"/, "\\\"", t)
        return t
    }
    /^[ \t]*(auto|2\.0|1\.0)[ \t]+[^ \t]+[ \t]*$/ {
        n++
        C[n] = $1 " " $2
    }
    END {
        for (i = 1; i <= n; i++)
            print "  \"" esc(C[i]) "\"" (i < n ? "," : "")
    }
    ' "$CFG" 2>/dev/null
    echo '];'
    echo 'window.__AUTOFILL__ = ['
    R="$MODDIR/common/.autofill"
    if [ -f "$R" ]; then
        $AWKB '!/^[ \t]*#/ && NF && !seen[$1]++ { A[++n] = "  \"" $1 "\"" }
              END { for(i=1;i<=n;i++) print A[i] (i<n ? "," : "") }' "$R" 2>/dev/null
    fi
    echo '];'
    echo 'window.__FRESH__ = ['
    F="$MODDIR/common/.fresh_pkgs"
    if [ -f "$F" ]; then
        $AWKB 'NF && !seen[$1]++ { A[++n] = "  \"" $1 "\"" }
              END { for(i=1;i<=n;i++) print A[i] (i<n ? "," : "") }' "$F" 2>/dev/null
    fi
    echo '];'
    LG="$MODDIR/common/.lang"
    LV=zh
    [ -f "$LG" ] && LV=$(head -n 1 "$LG" 2>/dev/null)
    case "$LV" in en|zh) ;; *) LV=zh ;; esac
    echo "window.__LANG__ = \"$LV\";"
    LE="$MODDIR/common/.lang_epoch"
    LV2=""
    [ -f "$LE" ] && LV2=$(head -n 1 "$LE" 2>/dev/null)
    echo "window.__LANG_EPOCH__ = \"$LV2\";"
    echo 'window.__REPORT_DATA__ = ['
    RP="$MODDIR/common/.chain_report"
    if [ -f "$RP" ]; then
        $AWKB 'function esc(s,t){t=s;gsub(/\\/,"\\\\",t);gsub(/"/,"\\\"",t);return t}
              NF{print "    \"" esc($0) "\","}' "$RP" 2>/dev/null | sed '$ s/,$//'
    fi
    echo '];'
} > "$TMP" 2>/dev/null

[ -s "$TMP" ] || { rm -f "$TMP"; exit 0; }
chmod --reference="$MODDIR/webroot/index.html" "$TMP" 2>/dev/null || chmod 0644 "$TMP"
chcon --reference="$MODDIR/webroot/index.html" "$TMP" 2>/dev/null
mv -f "$TMP" "$OUT" 2>/dev/null || { rm -f "$TMP"; exit 0; }
chmod 0644 "$OUT" 2>/dev/null

EXT=/data/adb/oplus_frameinsert_backup
DT="$MODDIR/webroot/diag.js.tmp"
{
    echo '/* 由 common/sync_webcfg.sh 在装期/生效时生成，勿手改 */'
    echo 'window.__DIAG__ = {'
    echo "  moddir: \"$MODDIR\","
    echo "  cfg: \"$CFG\","
    MK=""
    [ -f "$EXT/module_dir.txt" ] && MK=$(head -n 1 "$EXT/module_dir.txt" 2>/dev/null)
    echo "  marker: \"$MK\","
    echo "  lang: \"$LV\","
    echo "  epoch: \"$LV2\","
    echo "  ts: \"$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null)\","
    BOK=0; IMP=0; DIS=0; EOK=0
    [ -f "$MODDIR/backup/.oem_backup_done" ] && BOK=1
    [ -f "$MODDIR/backup/IMPURE" ] && IMP=1
    [ -f "$MODDIR/disable" ] && DIS=1
    [ -d "$EXT" ] && EOK=1
    echo "  backupOk: \"$BOK\","
    echo "  impure: \"$IMP\","
    echo "  disabled: \"$DIS\","
    echo "  extOk: \"$EOK\","
    ls -1 "$MODDIR" 2>/dev/null | emit_arr dirList
    ls -1 "$MODDIR/common" 2>/dev/null | emit_arr commonList
    ls -1 "$MODDIR/backup/factory" 2>/dev/null | emit_arr factoryList
    ls -1 "$EXT" 2>/dev/null | emit_arr extList
    cat "$MODDIR/backup/README.txt" 2>/dev/null | emit_arr backupReadme
    echo '};'
} > "$DT" 2>/dev/null
[ -s "$DT" ] && {
    chmod --reference="$MODDIR/webroot/index.html" "$DT" 2>/dev/null || chmod 0644 "$DT"
    chcon --reference="$MODDIR/webroot/index.html" "$DT" 2>/dev/null
    mv -f "$DT" "$MODDIR/webroot/diag.js" 2>/dev/null
    chmod 0644 "$MODDIR/webroot/diag.js" 2>/dev/null
}
rm -f "$DT" 2>/dev/null
exit 0

#!/system/bin/sh
CFG=$1
G=$2
M=$3
[ -f "$CFG" ] || exit 0

MODDIR=${0%/*/*}
. "$MODDIR/common/msg.sh" "$MODDIR"
AWK=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWK="$c awk"; break; }
done
[ -n "$AWK" ] || { command -v awk >/dev/null 2>&1 && AWK=awk; }
[ -n "$AWK" ] || exit 0

[ -f "$G" ] && [ -f "$M" ] || { echo "$(T "[失败] 找不到原厂配置文件，无法自动定链" "[FAIL] OEM config files missing, cannot resolve chains")"; exit 1; }

REPORT="$MODDIR/common/.chain_report"
T="$CFG.tmp"
R="$REPORT.tmp"
: > "$R"
: > "$T"

DT="$MODDIR/common/.detect_tmp"
PKGS=$($AWK '$1=="auto"||$1=="2.0"||$1=="1.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
sh "$MODDIR/common/scan_detect.sh" "$G" "$M" $PKGS > "$DT" 2>/dev/null

AUTO=0
while IFS= read -r L || [ -n "$L" ]; do
    case "$L" in
        auto\ *|"	"auto\ *|2.0\ *|1.0\ *)
            OI=$IFS; IFS=' 	'; set -- $L; IFS=$OI
            CH=$1; P=$2
            [ -n "$P" ] || { echo "$L" >> "$T"; continue; }
            [ "$CH" = auto ] && AUTO=1
            D=""
            while read -r dp dc ds; do
                [ "$dp" = "$P" ] && { D="$dc $ds"; break; }
            done < "$DT"
            [ -n "$D" ] || D=$($AWK -v PKG="$P" -v GF="$G" -v MF="$M" -f "$MODDIR/common/detect_chain.awk" 2>/dev/null)
            DCH=${D%% *}
            DST=${D#* }
            case "$DCH" in 2.0|1.0) ;; *) DCH=2.0 ;; esac
            [ -n "$DST" ] || DST=补全
            echo "$P $DCH $DST" >> "$R"
            if [ "$CH" = auto ]; then
                echo "$DCH $P" >> "$T"
                T "[定链] $P → $DCH $DST（原厂配置判定：${DST}）" "[chain] $P -> $DCH $DST (OEM config: ${DST})"
            else
                echo "$L" >> "$T"
                [ "$DCH" = "$CH" ] || T "[提示] $P 清单写 $CH，本机原厂判定为 $DCH $DST（按清单链型生效）" "[Note] $P listed as $CH, OEM judged $DCH $DST (list chain takes effect)"
            fi
            ;;
        *) echo "$L" >> "$T" ;;
    esac
done < "$CFG"

chmod --reference="$REPORT" "$R" 2>/dev/null
mv -f "$R" "$REPORT" 2>/dev/null || cp -f "$R" "$REPORT"
if [ "$AUTO" = "1" ]; then
    chmod --reference="$CFG" "$T" 2>/dev/null
    chcon --reference="$CFG" "$T" 2>/dev/null
    mv -f "$T" "$CFG" || exit 1
else
    rm -f "$T"
fi
rm -f "$DT"
exit 0

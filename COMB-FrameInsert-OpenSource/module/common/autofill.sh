#!/system/bin/sh
MODDIR=$1
[ -f "$MODDIR/module.prop" ] || MODDIR=${0%/*/*}
[ -f "$MODDIR/module.prop" ] || exit 0
C="$MODDIR/common"
G=/my_product/etc/extension/sys_graphic_enhancement_config.json
M=/my_product/etc/extension/sys_game_manager_config.json
CFG="$C/packages.txt"
SW="$C/autofill.txt"
EXCL="$C/autofill_excluded.txt"
REP="$C/.autofill"

AWK=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWK="$c awk"; break; }
done
[ -n "$AWK" ] || { command -v awk >/dev/null 2>&1 && AWK=awk; }
[ -n "$AWK" ] || exit 0
[ -f "$G" ] && [ -f "$M" ] && [ -f "$CFG" ] || exit 0
[ -f "$SW" ] && grep -qiE '^[ \t]*OFF[ \t]*$' "$SW" && exit 0

KG="coolex_white_list coolex_white_list_v2 default_vulkan_list ror_white_list vrs_white_list edr3_white_list edr3_white_list_v2 dapr_white_list_v2 gcd_white_list ofrc_2_0_white_list osr_2_0_white_list sys_coolex_gamedata_common_memc sys_coolex_gamedata_common_osr2d sys_coolex_gamedata_common_vulkan_memc"
KM="coolex_white_list ror_white_list vrs_white_list edr3_white_list iqafrf_white_list pkg_time_config qcom_private_data"
DK="$C/.derived_keys"
[ -f "$DK" ] && . "$DK"
[ -n "$KG20" ] && KG="$KG20"
[ -n "$KM20" ] && KM="$KM20"
E=""
[ -f "$EXCL" ] && E="$EXCL"
CAND=$($AWK -v GF="$G" -v MF="$M" -v CFG="$CFG" -v EXCL="$E" \
    -v KEYS_G="$KG" -v KEYS_M="$KM" -f "$C/autofill_scan.awk" /dev/null 2>/dev/null)

if [ -n "$CAND" ]; then
    T="$CFG.tmp"
    cp -f "$CFG" "$T" 2>/dev/null || exit 0
    echo "$CAND" | while IFS= read -r L; do
        P=$(echo "$L" | $AWK '{print $1}')
        MS=$(echo "$L" | $AWK '{print $2}')
        [ -n "$P" ] || continue
        echo "2.0 $P" >> "$T"
        echo "[autofill] $P missing=$MS -> 2.0 added"
    done
    chmod --reference="$CFG" "$T" 2>/dev/null
    chcon --reference="$CFG" "$T" 2>/dev/null
    mv -f "$T" "$CFG" || exit 0
fi

R="$REP.tmp"
: > "$R"
[ -f "$REP" ] && $AWK -v CFG="$CFG" '
BEGIN { while ((getline l < CFG) > 0) { t=l; sub(/^[ \t]*/,"",t); split(t,P,/[ \t]+/); if (P[2]!="") HAVE[P[2]]=1 } close(CFG) }
{ if ($1 in HAVE) print $1 " " $2 " " $3 }
' "$REP" >> "$R" 2>/dev/null
[ -n "$CAND" ] && echo "$CAND" | $AWK '{ print $1 " 2.0 missing=" $2 }' >> "$R" 2>/dev/null
$AWK '!seen[$1]++' "$R" > "$R.u" 2>/dev/null && mv -f "$R.u" "$R"
mv -f "$R" "$REP" 2>/dev/null
exit 0

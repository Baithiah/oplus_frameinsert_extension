#!/system/bin/sh

MODDIR=${0%/*/*}
case "$MODDIR" in *modules_update*|'') MODDIR= ;; esac
[ -f "$MODDIR/module.prop" ] || MODDIR="$1"
case "$MODDIR" in *modules_update*|'') MODDIR= ;; esac
[ -f "$MODDIR/module.prop" ] || MODDIR=$(head -n 1 /data/adb/oplus_frameinsert_backup/module_dir.txt 2>/dev/null)
case "$MODDIR" in *modules_update*|'') MODDIR= ;; esac
[ -f "$MODDIR/module.prop" ] || MODDIR=/data/adb/modules/oplus_frameinsert_extension
[ -f "$MODDIR/module.prop" ] || { echo "[FAIL] invalid module dir"; exit 1; }

G=/my_product/etc/extension/sys_graphic_enhancement_config.json
M=/my_product/etc/extension/sys_game_manager_config.json
F=/my_product/etc/permissions/oplus.product.features_gameeco_unique.xml
C="$MODDIR/common"
. "$C/msg.sh" "$MODDIR"
P="$MODDIR/files"
AG="$MODDIR/.adapt_graphic.json"
AM="$MODDIR/.adapt_gman.json"
C2="$C/tpl_2_0.json"
C1="$C/tpl_1_0.json"
CFG="$C/packages.txt"
BACK="$MODDIR/.files_prev"

AWK=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWK="$c awk"; break; }
done
[ -n "$AWK" ] || { command -v awk >/dev/null 2>&1 && AWK=awk; }
[ -n "$AWK" ] || { echo "$(T "[失败] 未找到 awk" "[FAIL] awk not found")"; exit 1; }

fail() {
    echo "$(T "[失败] $1" "[FAIL] $1")"
    rm -rf "$P"
    [ -d "$BACK" ] && mv -f "$BACK" "$P"
    sh "$C/mount_all.sh" "$MODDIR" 2>/dev/null
    echo "$(T "[提示] 已回退到上一版生效配置" "[Note] rolled back to the previous applied config")"
    exit 1
}

. "$C/verify.sh"

for f in "$G" "$M" "$F" "$C/adapt.awk" "$C/check_slots.awk" \
         "$C/patch_graphic_enhancement.awk" "$C/patch_qcom.awk" \
         "$C/patch_game_manager.awk" "$C/patch_ig_legacy.awk" \
         "$C/patch_gameeco_features.awk" "$C/cloud_inject.sh" \
         "$C/mount_all.sh" "$C2" "$C1" "$C/verify.sh" \
         "$C/expand_fps_all.awk" "$C/fps_tiers_all.txt" \
         "$C/collect_resv1.awk" "$C/patch_resv1.awk" "$C/resv1_official.txt" "$C/feature_full.txt" \
         "$C/autofill.sh" "$C/autofill_scan.awk" "$C/autofill.txt" "$C/derive_keys.sh" "$C/derive_keys.awk" "$C/collect_tiers.sh" "$C/merge_pending.sh"; do
    [ -f "$f" ] || { echo "$(T "[失败] 缺少 $f" "[FAIL] missing $f")"; exit 1; }
done

rm -rf "$BACK" "$MODDIR/.blank"
[ -d "$P" ] && cp -a "$P" "$BACK"
for f in "$G" "$M" "$F"; do
    grep -Fq " $f " /proc/1/mountinfo 2>/dev/null && umount "$f" 2>/dev/null
done
rm -rf "$P"
mkdir -p "$P/my_product/etc/extension" "$P/my_product/etc/permissions"

sh "$C/merge_pending.sh" "$MODDIR" 2>/dev/null
sh "$C/derive_keys.sh" "$MODDIR" 2>/dev/null
sh "$C/autofill.sh" "$MODDIR" 2>/dev/null
sh "$C/resolve_packages.sh" "$CFG" "$G" "$M" || { echo "$(T "[失败] 自动定链失败" "[FAIL] chain resolution failed")"; exit 1; }
P2=$($AWK '$1=="2.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG")
P1=$($AWK '$1=="1.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG")
[ -n "$P2" ] || { echo "$(T "[失败] packages.txt 无 2.0 包" "[FAIL] packages.txt has no 2.0 package")"; exit 1; }
[ -n "$P1" ] || { echo "$(T "[失败] packages.txt 无 1.0 包" "[FAIL] packages.txt has no 1.0 package")"; exit 1; }
ALL="$P2 $P1"

echo "$(T "[生效] 重新生成配置：2.0 [$P2] / 1.0 [$P1]" "[Apply] rebuilding config: 2.0 [$P2] / 1.0 [$P1]")"
$AWK -v MODE=graphic -f "$C/adapt.awk" "$G" > "$AG" || fail "$(T "图形增强自适应失败" "graphic adapt failed")"
$AWK -v MODE=gman -v TPL2="$C2" -v TPL1="$C1" -f "$C/adapt.awk" "$M" > "$AM" || fail "$(T "主配置自适应失败" "manager adapt failed")"
balance "$AG" && balance "$AM" || fail "$(T "自适应产物 JSON 校验失败" "adapt output JSON validation failed")"

$AWK -v PKGS="$P2" -f "$C/patch_graphic_enhancement.awk" "$AG" > "$P$G" || fail "$(T "图形增强配置修补失败" "graphic config patch failed")"
if grep -q '"qcom_private_data"' "$AG"; then
    $AWK -v PKGS="$P2" -f "$C/patch_qcom.awk" "$P$G" > "$P$G.tmp" && mv -f "$P$G.tmp" "$P$G" || fail "$(T "qcom_private_data 补齐失败" "qcom_private_data expansion failed")"
fi
$AWK -v PKGS="$P2" -v PRESCAN="$AM" -f "$C/patch_game_manager.awk" "$AM" > "$P$M" || fail "$(T "主配置修补失败" "game manager patch failed")"
$AWK -v PKGS="$P1" -v MODE=graphic -f "$C/patch_ig_legacy.awk" "$P$G" > "$P$G.tmp" && mv -f "$P$G.tmp" "$P$G" || fail "$(T "图形增强旧链补齐失败" "graphic legacy chain patch failed")"
$AWK -v PKGS="$P1" -v MODE=gman -v PRESCAN="$P$M" -f "$C/patch_ig_legacy.awk" "$P$M" > "$P$M.tmp" && mv -f "$P$M.tmp" "$P$M" || fail "$(T "主配置旧链补齐失败" "manager legacy chain patch failed")"
$AWK -f "$C/patch_gameeco_features.awk" "$F" > "$P$F" || fail "$(T "能力位修补失败" "feature XML patch failed")"
TAF="$C/fps_tiers_all.txt"
if [ -f "$TAF" ] && grep -qiE '^[ \t]*OFF[ \t]*$' "$TAF"; then
    echo "$(T "[全表档位] 已关闭" "[All-block tiers] disabled")"
else
    TIERS_ALL=$(sh "$C/collect_tiers.sh" "$MODDIR" 2>/dev/null)
    if [ -n "$TIERS_ALL" ]; then
        $AWK -v TIERS="$TIERS_ALL" -f "$C/expand_fps_all.awk" "$P$M" > "$P$M.tmp" \
            && mv -f "$P$M.tmp" "$P$M" || fail "$(T "全表源帧率档位补齐失败" "all-block FPS tier expansion failed")"
        echo "$(T "[全表档位] 已补齐: $TIERS_ALL" "[All-block tiers] added: $TIERS_ALL")"
    fi
fi

RVF="$C/resv1_official.txt"
if [ -f "$RVF" ] && grep -qiE '^[ \t]*OFF[ \t]*$' "$RVF"; then
    echo "$(T "[resv1] 官方包补齐已关闭" "[resv1] OEM package expansion disabled")"
else
    OFF=$($AWK '!/^[ \t]*#/ && NF { for(i=1;i<=NF;i++) if($i ~ /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/) printf "%s ",$i }' "$RVF" 2>/dev/null)
    [ -z "$OFF" ] && OFF=$($AWK -v EXCLUDE="$P1" -f "$C/collect_resv1.awk" "$G")
    if [ -n "$OFF" ]; then
        $AWK -v PKGS="$OFF" -f "$C/patch_resv1.awk" "$P$M" > "$P$M.tmp" \
            && mv -f "$P$M.tmp" "$P$M" || fail "$(T "resv1 官方包补齐失败" "resv1 OEM expansion failed")"
        echo "$(T "[resv1] 已补入: $OFF" "[resv1] added: $OFF")"
    fi
fi

grep -q 'otsr_enable' "$P$F" || fail "$(T "能力位缺失" "feature missing")"

KG20="coolex_white_list coolex_white_list_v2 default_vulkan_list ror_white_list vrs_white_list edr3_white_list edr3_white_list_v2 dapr_white_list_v2 gcd_white_list ofrc_2_0_white_list osr_2_0_white_list sys_coolex_gamedata_common_memc sys_coolex_gamedata_common_osr2d sys_coolex_gamedata_common_vulkan_memc"
KG10="coolex_white_list coolex_white_list_v2 ror_white_list vrs_white_list edr3_white_list ofrc_1_0_white_list osr_1_0_white_list sys_coolex_gamedata_common_memc sys_coolex_gamedata_common_osr2d"
KM20="coolex_white_list ror_white_list vrs_white_list edr3_white_list iqafrf_white_list pkg_time_config qcom_private_data"
KM10="coolex_white_list ror_white_list vrs_white_list edr3_white_list iqafrf_white_list"
DK="$C/.derived_keys"
[ -f "$DK" ] && . "$DK"

AU="$P/.audit_tmp"
if sh "$C/scan_audit.sh" "$AU" "$G" "$M" "$P$G" "$P$M" "$KG20" "${KG10:-}" "$KM20" "${KM10:-}" "$P2" "$P1"; then
    while read CODE TAG AP X Y; do
        [ "$CODE" = AUDIT_DONE ] && continue
        F=$G; [ "$TAG" = gman ] && F=$M
        case "$CODE" in
            BAL) fail "$(T "JSON 校验失败: $F" "JSON validation failed: $F")" ;;
            VER) fail "$(T "版本号未提升: $F" "version not raised: $F")" ;;
            SLOT) fail "$(T "已有槽位被削减: $AP in $F ($X -> $Y)" "existing slots reduced: $AP in $F ($X -> $Y)")" ;;
            MISS) fail "$(T "关键槽位缺失: $AP in $F -> $X $Y" "key slots missing: $AP in $F -> $X $Y")" ;;
            IN20) fail "$(T "1.0 包 $AP 被写进 2.0 链: $F" "1.0 package $AP written into 2.0 chain: $F")" ;;
        esac
    done < "$AU"
    rm -f "$AU"
else
    rm -f "$AU"
    for f in "$P$G" "$P$M"; do
        balance "$f" || fail "$(T "JSON 校验失败: $f" "JSON validation failed: $f")"
        grep -q '2099010101' "$f" || fail "$(T "版本号未提升: $f" "version not raised: $f")"
        ORIG=$G; [ "$f" = "$P$M" ] && ORIG=$M
        [ "$f" = "$P$G" ] && MODE=graphic || MODE=gman
        sh "$C/scan_counts.sh" "$ORIG" "$f" $ALL > "$P/.scan_tmp" 2>/dev/null
        if [ "$MODE" = graphic ]; then K2=$KG20; K1=${KG10:-}; else K2=$KM20; K1=${KM10:-}; fi
        { sh "$C/scan_slots.sh" "$f" "$MODE" 2.0 "$K2" $P2; sh "$C/scan_slots.sh" "$f" "$MODE" 1.0 "$K1" $P1; } > "$P/.slots_tmp" 2>/dev/null
        $AWK -F '\t' 'NR==FNR{m[$1]=($2=="OK"?"-":$2);next}{n=split($0,a," ");print a[1],a[2],a[3],(m[a[1]]==""?"-":m[a[1]])}' "$P/.slots_tmp" "$P/.scan_tmp" > "$P/.merged_tmp"
        while read p O N MISS; do
            [ "$N" -ge "$O" ] || fail "$(T "已有槽位被削减: $p in $f ($O -> $N)" "existing slots reduced: $p in $f ($O -> $N)")"
            [ "$MISS" = "-" ] || fail "$(T "关键槽位缺失: $p in $f -> $MISS" "key slots missing: $p in $f -> $MISS")"
        done < "$P/.merged_tmp"
        rm -f "$P/.scan_tmp" "$P/.slots_tmp" "$P/.merged_tmp"
        sh "$C/scan_in20.sh" "$f" $P1 > "$P/.in20_tmp" 2>/dev/null
        while read p N; do
            [ "$N" = "0" ] || fail "$(T "1.0 包 $p 被写进 2.0 链: $f" "1.0 package $p written into 2.0 chain: $f")"
        done < "$P/.in20_tmp"
        rm -f "$P/.in20_tmp"
    done
fi
RV=$(grep -m1 '"resv1"' "$P$M")
for p in $P2; do echo "$RV" | grep -qF "$p" || fail "$(T "resv1 未含 2.0 包 $p" "resv1 missing 2.0 package $p")"; done
for p in $P1; do echo "$RV" | grep -qF "$p" && fail "$(T "resv1 含 1.0 包 $p" "resv1 contains 1.0 package $p")"; done
grep -q '"ofrc_2_0_white_list"' "$P$G" || fail "$(T "缺少 ofrc_2_0_white_list" "ofrc_2_0_white_list missing")"
for p in $P1; do grep -q "\"$p\"[ \t]*:[ \t]*{" "$P$M" || fail "$(T "1.0 链精确块缺失: $p" "1.0 exact block missing: $p")"; done
grep -q '"frameFirst"' "$P$M" || fail "$(T "策略块结构异常" "strategy block structure abnormal")"

chmod 0644 "$P$G" "$P$M" "$P$F"
for f in "$G" "$M" "$F"; do
    chcon --reference="$f" "$P$f" 2>/dev/null || chcon u:object_r:system_file:s0 "$P$f" 2>/dev/null
    grep -Fq " $f " /proc/1/mountinfo 2>/dev/null && umount "$f" 2>/dev/null
    mount --bind "$P$f" "$f" 2>/dev/null || fail "$(T "挂载失败: $f" "mount failed: $f")"
done
sh "$C/cloud_inject.sh" "$MODDIR" 2>/dev/null
SP=/data/data/com.oplus.cosa/shared_prefs/prop_and_oplus_feature_sp.xml
[ -f "$SP" ] && ! grep -q 'otsr_enable" value="1"' "$SP" && rm -f "$SP"
am force-stop com.oplus.games >/dev/null 2>&1
am force-stop com.oplus.cosa >/dev/null 2>&1
am startservice -n com.oplus.cosa/.service.COSAService >/dev/null 2>&1
rm -rf "$BACK"
cp -f "$CFG" "$MODDIR/.applied_pkgs"
sh "$C/sync_webcfg.sh" "$MODDIR"
echo "$(T "[生成] 完成：新配置已重建并备好，COSA 会话已复位" "[Build] done: config rebuilt and ready, COSA session reset")"
echo "$(T "[提示] 需重启一次：post-fs-data 会在 Zygote 之前挂上这份新配置" "[Note] reboot once: post-fs-data mounts this config before Zygote")"
exit 0

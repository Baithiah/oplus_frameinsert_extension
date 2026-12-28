#!/system/bin/sh
SKIPMOUNT=true
PROPFILE=false
POSTFSDATA=true
LATESTARTSERVICE=true

AWK=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWK="$c awk"; break; }
done
[ -n "$AWK" ] || { command -v awk >/dev/null 2>&1 && AWK=awk; }
[ -n "$AWK" ] || abort "! 未找到 awk"

G=/my_product/etc/extension/sys_graphic_enhancement_config.json
M=/my_product/etc/extension/sys_game_manager_config.json
F=/my_product/etc/permissions/oplus.product.features_gameeco_unique.xml
C="$MODPATH/common"
P="$MODPATH/files"
AG="$MODPATH/.adapt_graphic.json"
AM="$MODPATH/.adapt_gman.json"
C2="$C/tpl_2_0.json"
C1="$C/tpl_1_0.json"
CFG="$C/packages.txt"
for f in "$G" "$M" "$F" "$C/patch_graphic_enhancement.awk" "$C/patch_qcom.awk" \
         "$C/patch_game_manager.awk" "$C/patch_gameeco_features.awk" \
         "$C/patch_ig_legacy.awk" "$C/cloud_inject.sh" "$C/mount_all.sh" \
         "$C/adapt.awk" "$C2" "$C1" "$CFG" "$C/check_slots.awk" "$C/i18n.sh" "$C/verify.sh" "$C/lang.zh.js" "$C/lang.en.js" "$C/set_lang.sh" "$C/msg.sh" \
         "$C/README.zh.txt" "$C/README.en.txt" "$MODPATH/webroot/lang.zh.js" "$MODPATH/webroot/lang.en.js" \
         "$C/expand_fps_all.awk" "$C/fps_tiers_all.txt" \
         "$C/collect_resv1.awk" "$C/patch_resv1.awk" "$C/resv1_official.txt" "$C/feature_full.txt" \
         "$C/autofill.sh" "$C/autofill_scan.awk" "$C/autofill.txt" "$C/derive_keys.sh" "$C/derive_keys.awk" "$C/collect_tiers.sh" "$C/merge_pending.sh" "$C/pkg_edit.sh" "$C/async_run.sh" "$C/batch_apply.sh" "$C/scan_counts.sh" "$C/scan_slots.sh" "$C/scan_in20.sh" "$C/scan_detect.sh" "$C/scan_audit.sh" "$C/comb-scan" \
         "$MODPATH/uninstall.sh"; do
    [ -f "$f" ] || abort "! 缺少 $f"
done
. "$C/i18n.sh"
. "$C/verify.sh"
pick_lang
EPO=$(date +%s 2>/dev/null)
[ -n "$EPO" ] || EPO=$(head -c 8 /proc/sys/kernel/random/uuid 2>/dev/null)
[ -n "$EPO" ] || EPO=0
echo "$EPO-$$" > "$C/.lang_epoch"
sh "$C/set_lang.sh" "$LANG_SEL" "$MODPATH" || abort "! 语言写入/回读验证失败"
U langverify
U dev "$(getprop ro.product.brand) $(getprop ro.product.model)"
[ -e /dev/oplus_sync ] || U nosync

rm -rf "$P" "$MODPATH/.blank" "$MODPATH/mount.log"
for f in "$G" "$M" "$F"; do
    grep -Fq " $f " /proc/1/mountinfo 2>/dev/null && umount "$f" 2>/dev/null
done
mkdir -p "$P/my_product/etc/extension" "$P/my_product/etc/permissions"

sh "$C/backup_oem.sh" "$MODPATH" || abort "! 原厂配置备份失败（拒绝在不带备份的情况下安装）"
[ -s "$MODPATH/backup/README.txt" ] && U backup
[ -f "$MODPATH/backup/IMPURE" ] && U impure

sh "$C/merge_pending.sh" "$MODPATH" 2>/dev/null
sh "$C/derive_keys.sh" "$MODPATH" 2>/dev/null
sh "$C/autofill.sh" "$MODPATH" 2>/dev/null
sh "$C/resolve_packages.sh" "$CFG" "$G" "$M" || abort "! 自动定链失败"
U autofill
P2=$($AWK '$1=="2.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG")
P1=$($AWK '$1=="1.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG")
[ -n "$P2" ] || abort "! packages.txt 无 2.0 包"
[ -n "$P1" ] || abort "! packages.txt 无 1.0 包"
ALL="$P2 $P1"
U list "$P2" "$P1"

$AWK -v MODE=graphic -f "$C/adapt.awk" "$G" > "$AG" || abort "! 图形增强自适应失败"
$AWK -v MODE=gman -v TPL2="$C2" -v TPL1="$C1" -f "$C/adapt.awk" "$M" > "$AM" || abort "! 主配置自适应失败"
balance "$AG" && balance "$AM" || abort "! 自适应产物 JSON 校验失败"
U adapt
U s1
$AWK -v PKGS="$P2" -f "$C/patch_graphic_enhancement.awk" "$AG" > "$P$G" || abort "! 图形增强配置修补失败"
if grep -q '"qcom_private_data"' "$AG"; then
    $AWK -v PKGS="$P2" -f "$C/patch_qcom.awk" "$P$G" > "$P$G.tmp" && mv -f "$P$G.tmp" "$P$G" || abort "! qcom_private_data 补齐失败"
else
    U qskip
fi

U s2
$AWK -v PKGS="$P2" -v PRESCAN="$AM" -f "$C/patch_game_manager.awk" "$AM" > "$P$M" || abort "! 主配置修补失败"

U s3
$AWK -v PKGS="$P1" -v MODE=graphic -f "$C/patch_ig_legacy.awk" "$P$G" > "$P$G.tmp" && mv -f "$P$G.tmp" "$P$G" || abort "! 图形增强旧链补齐失败"
$AWK -v PKGS="$P1" -v MODE=gman -v PRESCAN="$P$M" -f "$C/patch_ig_legacy.awk" "$P$M" > "$P$M.tmp" && mv -f "$P$M.tmp" "$P$M" || abort "! 主配置旧链补齐失败"

U s4
$AWK -f "$C/patch_gameeco_features.awk" "$F" > "$P$F" || abort "! 能力位修补失败"
grep -q 'otsr_enable' "$P$F" || abort "! 能力位缺失"

RVF="$C/resv1_official.txt"
if [ -f "$RVF" ] && grep -qiE '^[ \t]*OFF[ \t]*$' "$RVF"; then
    U resv1off
else
    OFF=$($AWK '!/^[ \t]*#/ && NF { for(i=1;i<=NF;i++) if($i ~ /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/) printf "%s ",$i }' "$RVF" 2>/dev/null)
    if [ -z "$OFF" ]; then
        OFF=$($AWK -v EXCLUDE="$P1" -f "$C/collect_resv1.awk" "$G")
        [ -n "$OFF" ] && { echo "# 装期从本机原厂 2.0 名单自动提取；可自行删改，写 OFF 关闭。"; echo "$OFF"; } > "$RVF"
    fi
    if [ -n "$OFF" ]; then
        $AWK -v PKGS="$OFF" -f "$C/patch_resv1.awk" "$P$M" > "$P$M.tmp" \
            && mv -f "$P$M.tmp" "$P$M" || abort "! resv1 官方包补齐失败"
        U resv1 "$OFF"
    else
        U resv1off
    fi
fi
U resv1val "$(grep -m1 'resv1' "$P$M")"

TAF="$C/fps_tiers_all.txt"
if [ -f "$TAF" ] && grep -qiE '^[ \t]*OFF[ \t]*$' "$TAF"; then
    U expandalloff
else
    TIERS_ALL=$(sh "$C/collect_tiers.sh" "$MODPATH" 2>/dev/null)
    if [ -n "$TIERS_ALL" ]; then
        $AWK -v TIERS="$TIERS_ALL" -f "$C/expand_fps_all.awk" "$P$M" > "$P$M.tmp" \
            && mv -f "$P$M.tmp" "$P$M" || abort "! 全表源帧率档位补齐失败"
        U expandall "$TIERS_ALL"
    else
        U expandalloff
    fi
fi

U s5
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
            BAL) abort "! JSON 校验失败: $F" ;;
            VER) abort "! 版本号未提升: $F" ;;
            SLOT) abort "! 已有槽位被削减: $AP in $F ($X -> $Y)" ;;
            MISS) abort "! 关键槽位缺失: $AP in $F -> $X $Y" ;;
            IN20) abort "! 1.0 包 $AP 被写进 2.0 链，会带偏 frameQuality 路由: $F" ;;
        esac
    done < "$AU"
    rm -f "$AU"
else
    rm -f "$AU"
    for f in "$P$G" "$P$M"; do
        balance "$f" || abort "! JSON 校验失败: $f"
        grep -q '2099010101' "$f" || abort "! 版本号未提升: $f"
        ORIG=$G; [ "$f" = "$P$M" ] && ORIG=$M
        [ "$f" = "$P$G" ] && MODE=graphic || MODE=gman
        sh "$C/scan_counts.sh" "$ORIG" "$f" $ALL > "$P/.scan_tmp" 2>/dev/null
        if [ "$MODE" = graphic ]; then K2=$KG20; K1=${KG10:-}; else K2=$KM20; K1=${KM10:-}; fi
        { sh "$C/scan_slots.sh" "$f" "$MODE" 2.0 "$K2" $P2; sh "$C/scan_slots.sh" "$f" "$MODE" 1.0 "$K1" $P1; } > "$P/.slots_tmp" 2>/dev/null
        $AWK -F '\t' 'NR==FNR{m[$1]=($2=="OK"?"-":$2);next}{n=split($0,a," ");print a[1],a[2],a[3],(m[a[1]]==""?"-":m[a[1]])}' "$P/.slots_tmp" "$P/.scan_tmp" > "$P/.merged_tmp"
        while read p O N MISS; do
            [ "$N" -ge "$O" ] || abort "! 已有槽位被削减: $p in $f ($O -> $N)"
            echo "$P2" | grep -qF "$p" && CH=2.0 || CH=1.0
            [ "$MISS" = "-" ] || abort "! 关键槽位缺失: $p in $f -> $MISS"
            U slot "$CH" "$p" "$O" "$N"
        done < "$P/.merged_tmp"
        rm -f "$P/.scan_tmp" "$P/.slots_tmp" "$P/.merged_tmp"
        sh "$C/scan_in20.sh" "$f" $P1 > "$P/.in20_tmp" 2>/dev/null
        while read p N; do
            [ "$N" = "0" ] || abort "! 1.0 包 $p 被写进 2.0 链，会带偏 frameQuality 路由: $f"
        done < "$P/.in20_tmp"
        rm -f "$P/.in20_tmp"
    done
fi
RV=$(grep -m1 '"resv1"' "$P$M")
for p in $P2; do
    echo "$RV" | grep -qF "$p" || abort "! resv1 未含 2.0 包 $p"
done
for p in $P1; do echo "$RV" | grep -qF "$p" && abort "! resv1 含 1.0 包 $p，会带偏路由"; done
grep -q '"ofrc_2_0_white_list"' "$P$G" || abort "! 缺少 ofrc_2_0_white_list"
for p in $P1; do grep -q "\"$p\"[ \t]*:[ \t]*{" "$P$M" || abort "! 1.0 链精确块缺失: $p"; done
grep -q '"frameFirst"' "$P$M" || abort "! 策略块结构异常"
U chain

chmod 0644 "$P$G" "$P$M" "$P$F"
chmod 0755 "$MODPATH/post-fs-data.sh" "$MODPATH/service.sh" "$MODPATH/action.sh" \
           "$MODPATH/uninstall.sh" "$C/mount_all.sh" "$C/cloud_inject.sh"

for f in "$G" "$M" "$F"; do
    chcon --reference="$f" "$P$f" 2>/dev/null || chcon u:object_r:system_file:s0 "$P$f" 2>/dev/null
    grep -Fq " $f " /proc/1/mountinfo 2>/dev/null && umount "$f" 2>/dev/null
    mount --bind "$P$f" "$f" 2>/dev/null || U mountfail "$f"
done
U mounted

sh "$C/cloud_inject.sh" "$MODPATH" 2>/dev/null
U cloud
SP=/data/data/com.oplus.cosa/shared_prefs/prop_and_oplus_feature_sp.xml
[ -f "$SP" ] && ! grep -q 'otsr_enable" value="1"' "$SP" && rm -f "$SP"
am force-stop com.oplus.games >/dev/null 2>&1
am force-stop com.oplus.cosa >/dev/null 2>&1
am startservice -n com.oplus.cosa/.service.COSAService >/dev/null 2>&1
U session
cp -f "$CFG" "$MODPATH/.applied_pkgs"
rm -f "$MODPATH/.need_reboot"
[ -d /data/adb/oplus_frameinsert_backup ] && echo "$MODPATH" > /data/adb/oplus_frameinsert_backup/module_dir.txt
sh "$C/sync_webcfg.sh" "$MODPATH"

ui_print " "
U done1
U reboot
U ksu

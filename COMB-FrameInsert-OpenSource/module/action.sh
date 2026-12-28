#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/common/msg.sh" "$MODDIR"
CFG="$MODDIR/common/packages.txt"
AWKB=awk
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWKB="$c awk"; break; }
done
P2=$($AWKB '$1=="2.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
P1=$($AWKB '$1=="1.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
[ -n "$P2" ] || { echo "$(T "[失败] packages.txt 缺少 2.0 包" "[FAIL] packages.txt missing 2.0 package")"; exit 1; }

GM=/my_product/etc/extension/sys_game_manager_config.json
GE=/my_product/etc/extension/sys_graphic_enhancement_config.json

echo "════════════════════════════════════"
echo "$(T "  COMB-欧加真插帧模块 · 包名清单" "  COMB · Frame Insert Package List")"
echo "$(T "  清单文件: $CFG" "  List file: $CFG")"
echo "────────────────────────────────────"
ST=$(T "未挂载" "not mounted"); grep -Fq " $GM " /proc/1/mountinfo 2>/dev/null && ST=$(T "已挂载" "mounted")
sh "$MODDIR/common/scan_counts.sh" "$GM" "$GE" $P2 $P1 > "$MODDIR/.scan_tmp" 2>/dev/null
while read p NG NE; do
    echo "$P2" | grep -qF "$p" && CH=2.0 || CH=1.0
    echo "  [$CH] $p"
    echo "$(T "        主配置 $NG 处 / 图形增强 $NE 处 · $ST" "      manager $NG / graphic $NE · $ST")"
done < "$MODDIR/.scan_tmp"
echo "────────────────────────────────────"
echo "$(T "  加包：编辑上面清单文件，加一行" "  Add a package: edit the list file above, add one line")"
echo "$(T "        2.0 包名（默认高成功） 或 1.0 包名（兜底尝试）" "        2.0 package (high success) or 1.0 package (fallback)")"
echo "$(T "  原厂 2.0 链槽位不全的包由 autofill.sh 自动写入清单，删除后不再补回" "  OEM 2.0 packages with missing slots are auto-added by autofill.sh; deletion excludes them")"
echo "$(T "  然后回到这里再点一次「操作」生成新配置，再重启一次" "  Then tap Action again to build the new config, and reboot once")"
echo "$(T "  或点模块卡片「WebUI」按钮，在页面里输入包名（留空＝仅重建）并点「生效」" "  Or open the card's WebUI, enter a package (empty = rebuild only) and tap Apply")"
echo "════════════════════════════════════"

if ! cmp -s "$CFG" "$MODDIR/.applied_pkgs"; then
    echo "$(T "[生效] 检测到清单变动，重建配置（之后需重启一次）..." "[Apply] list changed, rebuilding config (reboot once afterwards)...")"
    sh "$MODDIR/common/apply.sh" "$MODDIR" || { echo "$(T "[失败] 生效未完成，已回退上一版" "[FAIL] apply incomplete, rolled back to previous")"; exit 1; }
    P2=$($AWKB '$1=="2.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
    P1=$($AWKB '$1=="1.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
    echo "$(T "[完成] 新配置已生成：请重启一次，让 post-fs-data 在 Zygote 之前挂上它" "[Done] new config generated: reboot once so post-fs-data mounts it before Zygote")"
else
    echo "$(T "[生效] 清单未变化，执行常规会话复位..." "[Apply] list unchanged, running normal session reset...")"
    am force-stop com.oplus.games >/dev/null 2>&1
    am force-stop com.oplus.cosa >/dev/null 2>&1
    SP=/data/data/com.oplus.cosa/shared_prefs/prop_and_oplus_feature_sp.xml
    [ -f "$SP" ] && ! grep -qE 'otsr_enable" value="1"' "$SP" && rm -f "$SP"
[ -f "$SP" ] && [ -f "$MODDIR/common/feature_full.txt" ] && ! grep -qiE '^[ \t]*OFF[ \t]*$' "$MODDIR/common/feature_full.txt" && grep -qE '(hdr3\.0_enable|dapr_enable|ofrc_enable|osr_enable|otsr_enable|support_vulkan)" value="0"' "$SP" && rm -f "$SP"
    i=0; while [ "$i" -lt 10 ] && [ -e "$SP" ]; do sleep 0.1; i=$((i+1)); done
    sh "$MODDIR/common/mount_all.sh" "$MODDIR"
    sh "$MODDIR/common/cloud_inject.sh" "$MODDIR" 2>/dev/null
    am startservice -n com.oplus.cosa/.service.COSAService >/dev/null 2>&1
    i=0; CPID=""
    while [ "$i" -lt 20 ]; do
        CPID=$(pidof com.oplus.cosa 2>/dev/null)
        [ -n "$CPID" ] && break
        sleep 0.1; i=$((i+1))
    done
    if [ -n "$CPID" ] && ! grep -q 'sys_game_manager_config.json' "/proc/$CPID/mountinfo" 2>/dev/null; then
        echo "$(T "[警告] com.oplus.cosa 被卸载了模块：KernelSU 超级用户 -> 显示系统应用 -> 关闭「卸载模块」，勿给 Root" "[WARN] com.oplus.cosa has modules unmounted: KernelSU Superuser -> Show system apps -> disable 'Unmount modules', do not grant Root")"
    fi
    echo "$(T "[完成] 会话已复位：回桌面、勿录屏，再进游戏点插帧开关" "[Done] session reset: go home, no screen recording, then enter the game and toggle frame insert")"
    echo "$(T "[提示] 若刚加过包名，仍需重启一次才会读到新配置" "[Note] if you just added a package, a reboot is still needed to read the new config")"
fi

echo "────────────────────────────────────"
for t in "$GE" "$GM" /my_product/etc/permissions/oplus.product.features_gameeco_unique.xml; do
    grep -Fq " $t " /proc/1/mountinfo 2>/dev/null && echo "$(T "[正常] 已挂载 $t" "[OK] mounted $t")" || echo "$(T "[失败] 未挂载 $t" "[FAIL] not mounted $t")"
done
[ -e /dev/oplus_sync ] && echo "$(T "[正常] /dev/oplus_sync 存在" "[OK] /dev/oplus_sync present")" || echo "$(T "[警告] 缺 /dev/oplus_sync" "[WARN] /dev/oplus_sync missing")"
for p in $P1; do
    grep -q "\"$p\"[ \t]*:[ \t]*{" "$GM" 2>/dev/null && \
        echo "$(T "[正常] 1.0 旧链精确块已补齐: $p" "[OK] 1.0 exact block complete: $p")" || echo "$(T "[失败] 1.0 旧链精确块缺失: $p" "[FAIL] 1.0 exact block missing: $p")"
done
echo "────────────────────────────────────"
echo "$(T "  生效后逐包自检" "  Per-package self-check after apply")"
sh "$MODDIR/common/scan_counts.sh" "$GM" "$GE" $P2 $P1 > "$MODDIR/.scan_tmp" 2>/dev/null
while read p NG NE; do
    echo "$P2" | grep -qF "$p" && CH=2.0 || CH=1.0
    echo "$(T "  [$CH] $p  主配置 $NG / 图形增强 $NE" "  [$CH] $p  manager $NG / graphic $NE")"
    [ "$NG" -gt 0 ] && [ "$NE" -gt 0 ] || echo "$(T "  [失败] $p 槽位为空" "  [FAIL] $p has empty slots")"
done < "$MODDIR/.scan_tmp"
rm -f "$MODDIR/.scan_tmp"

echo "════════════════════════════════════"
echo "$(T "  [完成] 本次操作已结束，以上是全部输出，没有卡住" "  [Done] action finished, this is the full output, not stuck")"
echo "$(T "  退出：点本窗口左上角「← 返回」即可（本模块不提供退出按钮）" "  Exit: tap the back arrow at the top-left of this window (the module has no exit button)")"
echo "════════════════════════════════════"

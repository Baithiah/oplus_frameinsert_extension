#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/common/msg.sh" "$MODDIR"
[ -d /data/adb/oplus_frameinsert_backup ] && echo "$MODDIR" > /data/adb/oplus_frameinsert_backup/module_dir.txt
rm -f "$MODDIR/common/.fresh_pkgs"
sh "$MODDIR/common/sync_webcfg.sh" "$MODDIR" 2>/dev/null
while [ "$(getprop sys.boot_completed)" != "1" ] || [ ! -d /sdcard/Android ]; do sleep 3; done
sleep 5
CFG="$MODDIR/common/packages.txt"
if [ -f "$CFG" ] && ! cmp -s "$CFG" "$MODDIR/.applied_pkgs"; then
    echo "$(T "[开机] 清单有未生成的改动，自动补生成" "[Boot] list has ungenerated changes, auto-building")" >> "$MODDIR/mount.log"
    if sh "$MODDIR/common/apply.sh" "$MODDIR" >> "$MODDIR/mount.log" 2>&1; then
        touch "$MODDIR/.need_reboot"
        echo "$(T "[开机] 新配置已备好，但 Zygote 已读旧配置：需再重启一次生效" "[Boot] new config ready but Zygote read the old one: reboot once more")" >> "$MODDIR/mount.log"
        exit 0
    fi
    echo "$(T "[开机] 补生成失败（apply.sh 已回退），走原有兜底" "[Boot] auto-build failed (apply.sh rolled back), using fallback")" >> "$MODDIR/mount.log"
fi
sh "$MODDIR/common/mount_all.sh" "$MODDIR"
sh "$MODDIR/common/cloud_inject.sh" "$MODDIR" 2>/dev/null
SP=/data/data/com.oplus.cosa/shared_prefs/prop_and_oplus_feature_sp.xml
[ -f "$SP" ] && ! grep -qE 'otsr_enable" value="1"' "$SP" && rm -f "$SP"
[ -f "$SP" ] && [ -f "$MODDIR/common/feature_full.txt" ] && ! grep -qiE '^[ \t]*OFF[ \t]*$' "$MODDIR/common/feature_full.txt" && grep -qE '(hdr3\.0_enable|dapr_enable|ofrc_enable|osr_enable|otsr_enable|support_vulkan)" value="0"' "$SP" && rm -f "$SP"
am force-stop com.oplus.games >/dev/null 2>&1
am force-stop com.oplus.cosa >/dev/null 2>&1
am startservice -n com.oplus.cosa/.service.COSAService >/dev/null 2>&1
exit 0

#!/system/bin/sh
MODDIR=$1
[ -f "$MODDIR/module.prop" ] || MODDIR=${0%/*/*}
[ -f "$MODDIR/module.prop" ] || { echo "$(T "[复原] 失败：模块目录无效" "[Restore] FAIL: invalid module dir")"; exit 1; }
C="$MODDIR/common"
. "$C/msg.sh" "$MODDIR"
B="$MODDIR/backup"
[ -f "$B/.oem_backup_done" ] || B=/data/adb/oplus_frameinsert_backup
LOG="$MODDIR/restore.log"

BF="$B/factory"
[ -f "$BF/sys_game_manager_config.json" ] || BF="$B"
[ -f "$BF/sys_game_manager_config.json" ] || {
    echo "$(T "[复原] 失败：找不到首次刷入的原厂备份（backup/factory 或 /data/adb/oplus_frameinsert_backup）" "[Restore] FAIL: first-flash OEM backup not found (backup/factory or /data/adb/oplus_frameinsert_backup)")"
    echo "$(T "[复原] 请用 oem_repair_pack.zip 归位，或自己保留的原厂文件" "[Restore] use oem_repair_pack.zip or your own OEM files")"
    exit 1
}
for f in "$C/clean_list.awk" "$C/clean_registry.awk" \
         "$BF/sys_game_manager_config.json" \
         "$BF/sys_graphic_enhancement_config.json" \
         "$BF/oplus.product.features_gameeco_unique.xml"; do
    [ -f "$f" ] || { echo "$(T "[复原] 失败：缺少 $f" "[Restore] FAIL: missing $f")"; exit 1; }
done

AWK=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWK="$c awk"; break; }
done
[ -n "$AWK" ] || { command -v awk >/dev/null 2>&1 && AWK=awk; }
[ -n "$AWK" ] || { echo "$(T "[复原] 失败：未找到 awk" "[Restore] FAIL: awk not found")"; exit 1; }

CFG="$MODDIR/common/packages.txt"
[ -f "$CFG" ] || CFG="$B/packages_at_backup.txt"
[ -f "$CFG" ] || { echo "$(T "[复原] 失败：找不到包名清单" "[Restore] FAIL: package list not found")"; exit 1; }
P2=$($AWK '$1=="2.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
P1=$($AWK '$1=="1.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)

T1=/my_product/etc/extension/sys_graphic_enhancement_config.json
T2=/my_product/etc/extension/sys_game_manager_config.json
T3=/my_product/etc/permissions/oplus.product.features_gameeco_unique.xml

say() { echo "$*"; echo "$*" >> "$LOG" 2>/dev/null; }
: > "$LOG" 2>/dev/null
say "$(T "=== 一键复原 $(date) ===" "=== Restore to OEM $(date) ===")"
say "$(T "[备份源] $B" "[Backup source] $B")"
[ -f "$B/IMPURE" ] && say "$(T "!!! 警告：这份备份在刷入时被标记为非纯净原厂，复原后可能无法回到完整原厂插帧态" "!!! WARNING: backup marked impure at flash; restore may not recover full OEM frame insert")"

: > "$MODDIR/disable" 2>/dev/null && say "$(T "[0] 已禁用模块（重启后保持原厂态）" "[0] Module disabled (OEM state kept after reboot)")"

am force-stop com.oplus.games >/dev/null 2>&1
am force-stop com.oplus.cosa >/dev/null 2>&1
i=0
while [ $i -lt 15 ]; do
    [ -z "$(pidof com.oplus.games 2>/dev/null)" ] && [ -z "$(pidof com.oplus.cosa 2>/dev/null)" ] && break
    sleep 0.2; i=$((i+1))
done
j=0
while [ $j -lt 10 ] && [ ! -d /data/data/com.oplus.cosa/shared_prefs ]; do sleep 0.3; j=$((j+1)); done
say "$(T "[1] 进程已停 (wait=$i)" "[1] Processes stopped (wait=$i)")"

for T in "$T1" "$T2" "$T3"; do
    if grep -Fq " $T " /proc/1/mountinfo 2>/dev/null; then
        umount "$T" 2>/dev/null && say "$(T "[2] 已解绑 $T" "[2] Unmounted $T")" || say "$(T "[2] 解绑失败 $T" "[2] Unmount failed $T")"
    fi
done

for BASE in sys_game_manager_config.json sys_graphic_enhancement_config.json; do
    SRC="$BF/$BASE"
    for D in /data/system /data/system/users/0 \
             /data/data/com.oplus.cosa/files /data/user_de/0/com.oplus.cosa/files \
             /data/data/com.oplus.games/files /data/user_de/0/com.oplus.games/files; do
        T="$D/$BASE"; [ -f "$T" ] || continue
        grep -q '2099010101' "$T" 2>/dev/null || continue
        X="$T.tmp"; cp -f "$SRC" "$X" 2>/dev/null || continue
        chmod --reference="$T" "$X" 2>/dev/null || chmod 0644 "$X"
        chcon --reference="$T" "$X" 2>/dev/null
        mv -f "$X" "$T" 2>/dev/null && say "$(T "[3] 副本归位 $T" "[3] Copy restored $T")"
    done
done

DROPS=""
for p in $P2; do
    if [ -d "$B/data" ] && grep -rqF "$p" "$B/data/" 2>/dev/null; then continue; fi
    DROPS="$DROPS $p"
done
DROPS=${DROPS# }
if [ -n "$DROPS" ]; then
    say "$(T "[4] 云控列表剔除：$DROPS" "[4] Cloud list drops: $DROPS")"
    for DIR in /data/data/com.oplus.games/shared_prefs \
               /data/user/0/com.oplus.games/shared_prefs \
               /data/data/com.coloros.gamespaceui/shared_prefs \
               /data/user_de/0/com.oplus.games/shared_prefs \
               /data/data/com.oplus.cosa/shared_prefs \
               /data/user_de/0/com.oplus.cosa/shared_prefs; do
        [ -d "$DIR" ] || continue
        for T in "$DIR"/*.xml; do
            [ -f "$T" ] || continue
            grep -q '<string' "$T" 2>/dev/null || continue
            X="$T.tmp"
            $AWK -v drops="$DROPS" -f "$C/clean_list.awk" "$T" > "$X" 2>/dev/null
            if [ -s "$X" ] && ! cmp -s "$X" "$T"; then
                chmod --reference="$T" "$X" 2>/dev/null
                chcon --reference="$T" "$X" 2>/dev/null
                mv -f "$X" "$T" 2>/dev/null && say "$(T "[4] 列表归位 $T" "[4] List restored $T")"
            else
                rm -f "$X"
            fi
        done
    done
else
    say "$(T "[4] 无需剔除（清单内 2.0 包在原厂 /data 参照里本就存在）" "[4] No drops needed (listed 2.0 packages already in OEM /data mirror)")"
fi

if [ -n "$P1" ] && [ -n "$P2" ]; then
    for DIR in /data/data/com.oplus.cosa/shared_prefs \
               /data/user_de/0/com.oplus.cosa/shared_prefs \
               /data/data/com.oplus.games/shared_prefs \
               /data/user/0/com.oplus.games/shared_prefs \
               /data/data/com.oplus.games/databases \
               /data/user/0/com.oplus.games/databases; do
        [ -d "$DIR" ] || continue
        for T in "$DIR"/*.xml; do
            [ -f "$T" ] || continue
            X="$T.tmp"
            $AWK -v drops="$P1" -v siblings="$P2" -f "$C/clean_registry.awk" "$T" > "$X" 2>"$X.err"
            NP=$($AWK '{print $2+0}' "$X.err" 2>/dev/null); rm -f "$X.err"
            [ "${NP:-0}" -gt 0 ] || { rm -f "$X"; continue; }
            if [ -s "$X" ]; then
                chmod --reference="$T" "$X" 2>/dev/null
                chcon --reference="$T" "$X" 2>/dev/null
                mv -f "$X" "$T" 2>/dev/null && say "$(T "[5] 清 $NP 条克隆残留 $T" "[5] Cleared $NP clone rows $T")"
            else
                rm -f "$X"
            fi
        done
    done
fi

SP=/data/data/com.oplus.cosa/shared_prefs/prop_and_oplus_feature_sp.xml
[ -f "$SP" ] && rm -f "$SP" && say "$(T "[6] 能力位缓存已清除" "[6] Feature cache cleared")"

am startservice -n com.oplus.cosa/.service.COSAService >/dev/null 2>&1
say "$(T "[7] COSAService 已拉起" "[7] COSAService started")"
say "$(T "=== 复原完成：已回到备份的原厂态，模块已禁用 ===" "=== Restore complete: back to backed-up OEM state, module disabled ===")"
say "$(T "接下来：重启一次 → 联网进一次原厂支持插帧的游戏，等云控重建" "Next: reboot once, go online in an OEM-supported game, wait for cloud rebuild")"
say "$(T "要恢复插帧：在管理器里重新启用模块（或重新刷入 zip），再重启" "To use frame insert again: re-enable the module (or reflash the zip), then reboot")"
say "$(T "日志：$LOG" "Log: $LOG")"
cp -f "$LOG" /data/adb/oplus_frameinsert_backup/restore.log 2>/dev/null
say "$(T "（卸载后模块目录被删，日志另存 /data/adb/oplus_frameinsert_backup/restore.log）" "(after uninstall the module dir is gone; log also at /data/adb/oplus_frameinsert_backup/restore.log)")"
exit 0

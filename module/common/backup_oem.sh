#!/system/bin/sh
MODDIR=$1
[ -f "$MODDIR/module.prop" ] || MODDIR=${0%/*/*}
[ -f "$MODDIR/module.prop" ] || { echo "$(T "[备份] 失败：模块目录无效" "[Backup] FAIL: invalid module dir")"; exit 1; }

B="$MODDIR/backup"
. "$MODDIR/common/msg.sh" "$MODDIR"
EXT=/data/adb/oplus_frameinsert_backup
T1=/my_product/etc/extension/sys_graphic_enhancement_config.json
T2=/my_product/etc/extension/sys_game_manager_config.json
T3=/my_product/etc/permissions/oplus.product.features_gameeco_unique.xml

if [ -f "$B/.oem_backup_done" ]; then
    echo "$(T "[备份] 已存在首次备份，保留不动：$B" "[Backup] first backup exists, kept: $B")"
    exit 0
fi
mkdir -p "$B/factory" "$B/data" "$EXT" || { echo "$(T "[备份] 失败：无法创建备份目录" "[Backup] FAIL: cannot create backup dir")"; exit 1; }

for T in "$T1" "$T2" "$T3"; do
    N=${T##*/}
    [ -f "$T" ] || { echo "$(T "[备份] 失败：原厂文件缺失 $T" "[Backup] FAIL: OEM file missing $T")"; exit 1; }
    cp -f "$T" "$B/factory/$N" 2>/dev/null || { echo "$(T "[备份] 失败：复制 $T" "[Backup] FAIL: copy $T")"; exit 1; }
    cp -f "$T" "$EXT/$N" 2>/dev/null
    chmod 0644 "$B/factory/$N" "$EXT/$N" 2>/dev/null
done

mirror() {
    F=$1
    D="$B/data${F%/*}"
    mkdir -p "$D" 2>/dev/null
    cp -f "$F" "$B/data$F" 2>/dev/null
}
for DIR in /data/data/com.oplus.games/shared_prefs \
           /data/user/0/com.oplus.games/shared_prefs \
           /data/data/com.coloros.gamespaceui/shared_prefs \
           /data/user_de/0/com.oplus.games/shared_prefs \
           /data/data/com.oplus.cosa/shared_prefs \
           /data/user_de/0/com.oplus.cosa/shared_prefs \
           /data/data/com.oplus.games/databases \
           /data/user/0/com.oplus.games/databases; do
    [ -d "$DIR" ] || continue
    for F in "$DIR"/*.xml; do [ -f "$F" ] && mirror "$F"; done
done
for BASE in sys_game_manager_config.json sys_graphic_enhancement_config.json; do
    for D in /data/system /data/system/users/0 \
             /data/data/com.oplus.cosa/files /data/user_de/0/com.oplus.cosa/files \
             /data/data/com.oplus.games/files /data/user_de/0/com.oplus.games/files; do
        [ -f "$D/$BASE" ] && mirror "$D/$BASE"
    done
done

IMPURE=0
for T in "$T1" "$T2" "$T3"; do
    grep -q '2099010101' "$T" 2>/dev/null && IMPURE=1
    grep -Fq " $T " /proc/1/mountinfo 2>/dev/null && IMPURE=1
done
[ "$IMPURE" = "1" ] && : > "$B/IMPURE"

[ -f "$MODDIR/common/packages.txt" ] && cp -f "$MODDIR/common/packages.txt" "$B/packages_at_backup.txt"
mkdir -p "$EXT/data" 2>/dev/null
cp -a "$B/data/." "$EXT/data/" 2>/dev/null
cp -f "$B/packages_at_backup.txt" "$EXT/packages_at_backup.txt" 2>/dev/null
for X in resv1_official.txt autofill_excluded.txt .autofill; do
    [ -f "$MODDIR/common/$X" ] && cp -f "$MODDIR/common/$X" "$EXT/$X" 2>/dev/null
done

cat > "$B/README.txt" <<'EOF'
首次刷入时的系统原厂配置备份 —— 不建议删改
============================================
factory/  : 三份 /my_product 原厂静态配置（还原源）
data/     : /data 侧参照镜像（判定包名是否原厂本有，避免误删原厂条目）
IMPURE    : 存在此文件 = 刷入时系统已被其他模块改过/仍被挂载，
            备份不是纯净原厂，之后还原也无法回到「已支持某些游戏插帧的完整状态」。
packages_at_backup.txt : 首次刷入时的包名清单

【严重警告】
1. 此备份不要在文件管理器里删改。删了之后卸载模块就无法还原。
2. 必须保证「第一次刷本模块之前，没有刷过其他会改这些配置的模块」，
   且当时原厂已经支持某些游戏插帧的完整状态；否则备份下来的本身就是被改过的，
   之后想还原也还原不回完整原厂态。
3. /data/adb/oplus_frameinsert_backup/lang 可刷前预写一行 zh/en 作无人
   值守刷入的预置语言（只有在装期读不到音量键时才采用，不会跳过选择）。
4. /data/adb/oplus_frameinsert_backup/ 里另放一份完整副本（factory + data
   镜像 + 清单），即使模块目录被删也能据此复原；但卸载会把它整个删除
   （保证无残留）。想留作以后手动还原，请在卸载前自行复制到电脑 / 网盘。
EOF
cp -f "$B/README.txt" "$EXT/README.txt" 2>/dev/null
if [ "$LF" = en ] && [ -f "$MODDIR/common/README.en.txt" ]; then
    cp -f "$MODDIR/common/README.en.txt" "$B/README.txt"
    cp -f "$MODDIR/common/README.en.txt" "$EXT/README.txt" 2>/dev/null
fi

: > "$B/.oem_backup_done"
echo "$(T "[备份] 已保存首次刷入的原厂配置：$B/factory" "[Backup] first-flash OEM config saved: $B/factory")"
echo "$(T "[备份] 额外持久副本：$EXT（不随模块卸载删除，建议再自行备份一份）" "[Backup] extra persistent copy: $EXT (deleted on uninstall; back it up yourself if needed)")"
if [ "$IMPURE" = "1" ]; then
    echo "$(T "[备份] !!! 严重警告：刷入时系统配置已被其他模块改过或仍被挂载" "[Backup] !!! WARNING: system config was already modified or still mounted at flash time")"
    echo "$(T "[备份] !!! 这份备份不是纯净原厂，之后一键复原无法回到完整原厂插帧态" "[Backup] !!! this backup is not pure OEM; restore cannot recover full OEM frame insert")"
    echo "$(T "[备份] !!! 建议先跑 oem_repair_pack.zip 归位，确认原厂插帧完整后重装本模块并重新备份" "[Backup] !!! run oem_repair_pack.zip first, then reinstall this module for a clean backup")"
fi
exit 0

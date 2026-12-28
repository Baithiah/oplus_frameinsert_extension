#!/system/bin/sh
# 一次性归位脚本：把 /data 侧恢复成"纯原厂可下发状态"，让云控重新补发配置。
# 适用症状：原厂插帧也不生效（e242 pm clear 清库 + 2099010101 版本锁压住下发）。
# 不是 Magisk 模块，不刷入；root 下直接 sh repair.sh，执行完按提示重启。
#
# 做的事（全部是收敛/归位，不新增任何插帧注入）：
#   1 禁用插帧模块（防止重启后挂载又回来）
#   2 先停 games/cosa 再写（顺序铁律）
#   3 解绑 my_product 三份挂载，露出原厂文件
#   4 把 /data 下带 2099010101 的补丁版配置副本覆盖回随包附带的原厂静态版
#      —— 解除版本锁，云控才会重新下发完整 resv1 / 游戏识别数据
#   5 云控列表剔除模块追加过的两个 2.0 包名（保留原厂与 ig）
#   6 注册层清"ig 的 2.0 形态"克隆残留（按兄弟键判定，原厂条目不动）
#   7 删能力位缓存，让系统从原厂 XML 重读
#   8 拉起 COSAService；写入后不再 force-stop

BASE=${0%/*}
[ -f "$BASE/factory/sys_game_manager_config.json" ] || BASE=$(pwd)
F="$BASE/factory"
L="$BASE/lib"
LOG=/sdcard/Download/repair_oem_restore.log
[ -d /sdcard/Download ] || LOG=/data/local/tmp/repair_oem_restore.log
: > "$LOG" 2>/dev/null
say() { echo "$*"; echo "$*" >> "$LOG"; }

[ "$(id -u)" = "0" ] || { say "! 需要 root：su -c 'sh $0'"; exit 1; }
for f in "$F/sys_game_manager_config.json" "$F/sys_graphic_enhancement_config.json" \
         "$F/oplus.product.features_gameeco_unique.xml" \
         "$L/clean_list.awk" "$L/clean_registry.awk"; do
    [ -f "$f" ] || { say "! 缺少 $f（请把压缩包整个目录一起解压）"; exit 1; }
done
say "=== OEM 归位 $(date) ==="

MOD=/data/adb/modules/oplus_frameinsert_extension
if [ -d "$MOD" ]; then
    touch "$MOD/disable" 2>/dev/null && say "[1] 已禁用插帧模块（重启后不再挂载）" || say "[1] 禁用失败，请到管理器手动禁用"
else
    say "[1] 未找到模块目录，跳过"
fi

# 2) 先停进程，等真正退出；再等数据目录出现
am force-stop com.oplus.games >/dev/null 2>&1
am force-stop com.oplus.cosa >/dev/null 2>&1
i=0
while [ $i -lt 15 ]; do
    [ -z "$(pidof com.oplus.games 2>/dev/null)" ] && [ -z "$(pidof com.oplus.cosa 2>/dev/null)" ] && break
    sleep 0.2; i=$((i+1))
done
j=0
while [ $j -lt 10 ] && [ ! -d /data/data/com.oplus.cosa/shared_prefs ]; do sleep 0.3; j=$((j+1)); done
say "[2] 进程已停 (wait=$i, datawait=$j)"

# 3) 解绑三份挂载
for T in /my_product/etc/extension/sys_graphic_enhancement_config.json \
         /my_product/etc/extension/sys_game_manager_config.json \
         /my_product/etc/permissions/oplus.product.features_gameeco_unique.xml; do
    if grep -Fq " $T " /proc/1/mountinfo 2>/dev/null; then
        umount "$T" 2>/dev/null && say "[3] 已解绑 $T" || say "[3] 解绑失败 $T"
    fi
done
grep -q '2025102302' /my_product/etc/extension/sys_game_manager_config.json 2>/dev/null && \
    say "[3] my_product 已露出原厂主配置" || say "[3] 警告：my_product 主配置版本号不是 2025102302"

# 4) 副本归位：只动带 2099010101 的补丁版副本
for PAIR in "sys_game_manager_config.json:sys_game_manager_config.json" \
            "sys_graphic_enhancement_config.json:sys_graphic_enhancement_config.json"; do
    B=${PAIR%%:*}; SRC="$F/$B"
    for D in /data/system /data/system/users/0 \
             /data/data/com.oplus.cosa/files /data/user_de/0/com.oplus.cosa/files \
             /data/data/com.oplus.games/files /data/user_de/0/com.oplus.games/files; do
        T="$D/$B"; [ -f "$T" ] || continue
        grep -q '2099010101' "$T" 2>/dev/null || continue
        X="$T.tmp"; cp -f "$SRC" "$X" 2>/dev/null || continue
        chmod --reference="$T" "$X" 2>/dev/null || chmod 0644 "$X"
        chcon --reference="$T" "$X" 2>/dev/null
        mv -f "$X" "$T" 2>/dev/null && say "[4] 副本归位 $T"
    done
done

DROPS="com.kurogame.mingchao com.tencent.toaa"
SIBS="com.kurogame.mingchao com.tencent.toaa"
IG="com.tencent.ig"

# 5) 云控列表剔除模块追加的两个包名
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
        awk -v drops="$DROPS" -f "$L/clean_list.awk" "$T" > "$X" 2>/dev/null
        if [ -s "$X" ] && ! cmp -s "$X" "$T"; then
            chmod --reference="$T" "$X" 2>/dev/null
            chcon --reference="$T" "$X" 2>/dev/null
            mv -f "$X" "$T" 2>/dev/null && say "[5] 列表归位 $T"
        else
            rm -f "$X"
        fi
    done
done

# 6) 注册层清克隆残留
for DIR in /data/data/com.oplus.cosa/shared_prefs \
           /data/user_de/0/com.oplus.cosa/shared_prefs \
           /data/data/com.oplus.games/shared_prefs \
           /data/user/0/com.oplus.games/shared_prefs \
           /data/data/com.oplus.games/databases \
           /data/user/0/com.oplus.games/databases; do
    [ -d "$DIR" ] || continue
    for T in "$DIR"/*.xml; do
        [ -f "$T" ] || continue
        grep -q "$IG" "$T" 2>/dev/null || continue
        X="$T.tmp"
        awk -v drops="$IG" -v siblings="$SIBS" -f "$L/clean_registry.awk" "$T" > "$X" 2>"$X.err"
        NP=$(awk '{print $2+0}' "$X.err" 2>/dev/null); rm -f "$X.err"
        [ "${NP:-0}" -gt 0 ] || { rm -f "$X"; continue; }
        if [ -s "$X" ]; then
            chmod --reference="$T" "$X" 2>/dev/null
            chcon --reference="$T" "$X" 2>/dev/null
            mv -f "$X" "$T" 2>/dev/null && say "[6] 清除 $NP 条克隆残留 $T"
        else
            rm -f "$X"
        fi
    done
done

# 7) 能力位缓存删掉让系统重读原厂 XML
SP=/data/data/com.oplus.cosa/shared_prefs/prop_and_oplus_feature_sp.xml
[ -f "$SP" ] && rm -f "$SP" && say "[7] 能力位缓存已清除"

# 8) 拉起服务（写入后不再 force-stop）
am startservice -n com.oplus.cosa/.service.COSAService >/dev/null 2>&1
say "[8] COSAService 已拉起"
say "=== 完成 ==="
echo ""
echo "接下来必须做："
echo "  1) 重启手机（此时模块已禁用，系统以纯原厂态启动）"
echo "  2) 联网，进一次原厂原本就支持插帧的游戏，等 1~2 分钟"
echo "     让云控重新下发配置、cosa 的 db_game_database 自行重建"
echo "  3) 确认原厂插帧恢复后，再启用模块刷回 e244（本脚本不改配置层）"
echo ""
echo "日志：$LOG（没恢复时把这个文件发我）"
exit 0

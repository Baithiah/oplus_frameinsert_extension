#!/system/bin/sh
# 提取 my_product 分区 / 插帧配置（纯只读系统，不改系统任何状态）
#
# 用法：su -c 'sh 提取插帧配置.sh'
# 输出目录：脚本所在文件夹（当前文件夹），不再是 /sdcard/Download 的时间戳子目录。
#   这样「提取脚本 + 之前的恢复脚本 repair.sh + lib/」放在同一个文件夹，
#   跑完提取就能直接 su -c 'sh repair.sh' 靠这份 factory/ 原厂文件恢复。
#
# 当前文件夹下生成的产物：
#   factory/                       三份扁平原厂文件（repair.sh 直接消费）
#       sys_game_manager_config.json
#       sys_graphic_enhancement_config.json
#       oplus.product.features_gameeco_unique.xml
#   my_product/etc/extension/      两份 sys_*.json + 同目录其它表（完整相对结构）
#   my_product/etc/permissions/    能力位 XML（unique / common / 相关）
#   data/                          /data 侧下发副本、shared_prefs 注册层（只读拷贝）
#   module/                        已装模块的 patched 产物（对照用，可选）
#   diag.txt                       机型、硬件节点、挂载可见性、COSA namespace、
#                                  两份配置版本号与逐包命中数、patched/factory 判定
#   文件清单.txt                   每个产物对应的原始绝对路径
#   my_product分区_<时间>.zip      设备有 zip 时自动打包（只打本次产物，落在当前文件夹）
#
# 可选环境变量：
#   FI_ROOT  提取根，默认 / ；可指向已解包的 ROM 镜像目录，从镜像里提取原厂文件
#   FI_OUT   输出目录，默认「脚本所在文件夹」（当前文件夹）；一般不需要改
#
# 红线：不 umount、不 force-stop、不 pm clear、不改挂载状态、不写系统 /data 数据。
# 只清理自己上次产出的 factory/ my_product/ data/ module/ diag.txt 文件清单.txt，
# 绝不覆盖 repair.sh、lib/、README 等恢复脚本文件。
#
# 若模块已启用，my_product 下取到的是「当前生效的补丁版」：
#   此时绝不更新 factory/（防止补丁版被恢复脚本当原厂用），请禁用模块 → 重启 → 再跑一次。

SELF=$0
case "$SELF" in
    */*) BASE=${SELF%/*} ;;
    *)   BASE=. ;;
esac
BASE=$(cd "$BASE" 2>/dev/null && pwd) || BASE=.
OUT=${FI_OUT:-$BASE}
R=${FI_ROOT%/}

if [ -z "$FI_ROOT" ] && [ "$(id -u 2>/dev/null)" != "0" ]; then
    echo "需要 root：su -c 'sh $0'"
    exit 1
fi

TS=$(date +%Y%m%d_%H%M%S 2>/dev/null) || TS=dump
[ -n "$TS" ] || TS=dump

GM="$R/my_product/etc/extension/sys_game_manager_config.json"
GE="$R/my_product/etc/extension/sys_graphic_enhancement_config.json"
FE="$R/my_product/etc/permissions/oplus.product.features_gameeco_unique.xml"

PATCHED=0
[ -f "$GM" ] && grep -q '2099010101' "$GM" 2>/dev/null && PATCHED=1
[ "$PATCHED" = 1 ] && TAG=patched || TAG=factory

echo "当前文件夹：$OUT"
echo "提取状态  ：$TAG（patched=当前挂载补丁版 / factory=原厂态或镜像）"

# 只清理本脚本自己的产物，保留恢复脚本 repair.sh / lib/ / README
for d in my_product data module; do rm -rf "$OUT/$d"; done
rm -f "$OUT/diag.txt" "$OUT/文件清单.txt"
if [ "$PATCHED" = 0 ]; then
    rm -rf "$OUT/factory"
else
    echo "! 当前是补丁版：factory/ 保持原有原厂文件不动，本次不更新"
fi
for d in "$OUT/my_product/etc/extension" "$OUT/my_product/etc/permissions" \
         "$OUT/data" "$OUT/module"; do
    mkdir -p "$d" 2>/dev/null || { echo "! 无法创建 $d"; exit 1; }
done
[ "$PATCHED" = 0 ] && mkdir -p "$OUT/factory" 2>/dev/null

cpf() {
    [ -f "$1" ] || return 0
    cp -f "$1" "$2" 2>/dev/null || cp "$1" "$2" 2>/dev/null
    [ -f "$2" ] && echo "$2 <= $1" >> "$OUT/文件清单.txt"
}

# ---------- 1) my_product 分区（当前可见态）----------
for f in "$R/my_product/etc/extension/"*.json "$R/my_product/etc/extension/"*.xml; do
    [ -f "$f" ] || continue
    cpf "$f" "$OUT/my_product/etc/extension/${f##*/}"
done
for f in "$R/my_product/etc/permissions/"oplus.product.features_gameeco*.xml; do
    [ -f "$f" ] || continue
    cpf "$f" "$OUT/my_product/etc/permissions/${f##*/}"
done

# ---------- 2) factory/ 三份扁平原厂文件（供修复包 repair.sh 直接消费）----------
# 只有原厂态才写；补丁态绝不覆盖，避免把 2099010101 的 resv1 当原厂下发态。
if [ "$PATCHED" = 0 ]; then
    cpf "$GM" "$OUT/factory/sys_game_manager_config.json"
    cpf "$GE" "$OUT/factory/sys_graphic_enhancement_config.json"
    cpf "$FE" "$OUT/factory/oplus.product.features_gameeco_unique.xml"
    n=0
    for f in "$OUT/factory/"*; do [ -f "$f" ] && n=$((n+1)); done
    [ "$n" -ge 3 ] || echo "! 警告：factory/ 只取到 $n 份，恢复脚本需要三份齐全"
fi

# ---------- 3) /data 侧下发副本 ----------
i=0
for d in /data/system /data/system/users/0 \
         /data/data/com.oplus.cosa/files /data/user_de/0/com.oplus.cosa/files; do
    i=$((i+1))
    [ -d "$R$d" ] || continue
    for n in sys_game_manager_config.json sys_graphic_enhancement_config.json; do
        [ -f "$R$d/$n" ] && cpf "$R$d/$n" "$OUT/data/副本${i}_${n}"
    done
done

# ---------- 4) 云控 / 注册层 shared_prefs（不取 SQLite 数据库）----------
j=0
for d in /data/data/com.oplus.games/shared_prefs \
         /data/user_de/0/com.oplus.games/shared_prefs \
         /data/data/com.oplus.cosa/shared_prefs \
         /data/user_de/0/com.oplus.cosa/shared_prefs \
         /data/data/com.coloros.gamespaceui/shared_prefs \
         /data/data/com.oplus.cosa/databases \
         /data/data/com.oplus.games/databases; do
    j=$((j+1))
    [ -d "$R$d" ] || continue
    for f in "$R$d/"*.xml; do
        [ -f "$f" ] || continue
        cpf "$f" "$OUT/data/注册${j}_${f##*/}"
    done
done

# ---------- 5) 模块生成的 patched 版（对照，可选）----------
for d in "$R"/data/adb/modules/*/files/my_product/etc/extension; do
    [ -d "$d" ] || continue
    id=${d%/files/my_product/etc/extension}; id=${id##*/}
    mkdir -p "$OUT/module/$id" 2>/dev/null
    for f in "$d"/*.json; do
        [ -f "$f" ] && cpf "$f" "$OUT/module/$id/${f##*/}"
    done
done

# ---------- 6) 诊断信息 ----------
{
    echo "===== my_product 分区提取 $(date 2>/dev/null) ====="
    echo "输出目录     = $OUT（当前文件夹）"
    echo "FI_ROOT      = ${FI_ROOT:-/}"
    echo "状态         = $TAG（patched=当前挂载补丁版 / factory=原厂态或镜像）"
    echo "机型         = $(getprop ro.product.brand 2>/dev/null) $(getprop ro.product.model 2>/dev/null)"
    echo "系统         = $(getprop ro.build.version.release 2>/dev/null) / $(getprop ro.build.display.id 2>/dev/null)"
    echo
    echo "--- 硬件节点 ---"
    [ -e "$R/dev/oplus_sync" ] && echo "/dev/oplus_sync: 存在" || echo "/dev/oplus_sync: 缺失"
    echo
    echo "--- 挂载可见性（/proc/1/mountinfo）---"
    grep -F 'my_product' "$R/proc/1/mountinfo" 2>/dev/null || echo "(无相关行)"
    CPID=$(pidof com.oplus.cosa 2>/dev/null)
    if [ -n "$CPID" ]; then
        echo "--- COSA PID=$CPID 是否可见挂载 ---"
        grep -F 'sys_game_manager_config.json' "$R/proc/$CPID/mountinfo" 2>/dev/null || echo "(不可见：检查 KSU 卸载模块)"
    fi
    echo
    echo "--- 两份配置状态 ---"
    for f in "$GM" "$GE"; do
        [ -f "$f" ] || { echo "$f : 缺失"; continue; }
        echo "$f"
        echo "  字节数   = $(wc -c < "$f" 2>/dev/null)"
        grep -q '2099010101' "$f" 2>/dev/null && echo "  版本号   = 2099010101（补丁版）" || echo "  版本号   = 原厂"
        grep -o '"version"[ \t]*:[ \t]*"[0-9]*"' "$f" 2>/dev/null | head -n 3
        grep -o '"version"[ \t]*:[ \t]*[0-9][0-9]*' "$f" 2>/dev/null | head -n 3
        for p in com.kurogame.mingchao com.kurogame.wutheringwaves.global \
                 com.tencent.ig com.miHoYo.Yuanshen com.miHoYo.GenshinImpact com.netease.nshm; do
            echo "  $p = $(grep -oF "$p" "$f" 2>/dev/null | wc -l)"
        done
    done
    echo
    echo "--- /data 副本目录映射 ---"
    k=0
    for d in /data/system /data/system/users/0 \
             /data/data/com.oplus.cosa/files /data/user_de/0/com.oplus.cosa/files; do
        k=$((k+1)); echo "  副本$k = $d"
    done
    m=0
    for d in /data/data/com.oplus.games/shared_prefs \
             /data/user_de/0/com.oplus.games/shared_prefs \
             /data/data/com.oplus.cosa/shared_prefs \
             /data/user_de/0/com.oplus.cosa/shared_prefs \
             /data/data/com.coloros.gamespaceui/shared_prefs \
             /data/data/com.oplus.cosa/databases \
             /data/data/com.oplus.games/databases; do
        m=$((m+1)); echo "  注册$m = $d"
    done
    echo
    echo "--- 与恢复脚本的配合 ---"
    if [ "$PATCHED" = 0 ]; then
        echo "  factory/ 已更新为本次提取的原厂三份文件"
        echo "  同文件夹执行 su -c 'sh repair.sh' 即可靠这份提取分区恢复"
    else
        echo "  当前是补丁版，factory/ 未更新"
        echo "  请禁用模块 → 重启 → 再跑一次本脚本，取原厂版后再用恢复脚本"
    fi
} > "$OUT/diag.txt" 2>/dev/null

# ---------- 7) 打包（有 zip 才打，只打本次产物，落在当前文件夹）----------
ZIP=""
PARTS="my_product data module diag.txt 文件清单.txt"
[ -d "$OUT/factory" ] && PARTS="factory $PARTS"
if command -v zip >/dev/null 2>&1; then
    (cd "$OUT" && zip -r -q "my_product分区_${TS}_${TAG}.zip" $PARTS) 2>/dev/null && ZIP="$OUT/my_product分区_${TS}_${TAG}.zip"
elif [ -x /data/adb/magisk/busybox ] && /data/adb/magisk/busybox zip -h >/dev/null 2>&1; then
    (cd "$OUT" && /data/adb/magisk/busybox zip -r -q "my_product分区_${TS}_${TAG}.zip" $PARTS) 2>/dev/null && ZIP="$OUT/my_product分区_${TS}_${TAG}.zip"
fi

echo "提取完成：$OUT"
[ -n "$ZIP" ] && echo "压缩包：$ZIP"
echo "状态：$TAG"
[ "$PATCHED" = 1 ] && echo "提示：当前是补丁版且 factory/ 未更新；取原厂版请禁用模块、重启后再跑一次"
echo "提示：diag.txt 内含机型、挂载、版本号与逐包命中数"
echo "提示：恢复脚本在同文件夹直接 su -c 'sh repair.sh'，靠 factory/ 原厂文件归位"
exit 0

#!/system/bin/sh
ID=oplus_frameinsert_extension
EXT=/data/adb/oplus_frameinsert_backup
TMP=/data/adb/oplus_frameinsert_uninstall
FAIL=0
say() { echo "$*"; }
bad() { say "$(T "[残留] $*" "[residue] $*")"; FAIL=$((FAIL+1)); }
ok() { say "$(T "[干净] $*" "[clean] $*")"; }

MODDIR=""
for d in /data/adb/modules/$ID /data/adb/modules_update/$ID \
         /data/adb/ksu/modules/$ID /data/adb/ap/modules/$ID; do
    [ -f "$d/module.prop" ] && MODDIR=$d && break
done
[ -n "$MODDIR" ] || MODDIR=${0%/*}
[ -f "$MODDIR/module.prop" ] || MODDIR=""

B=""
[ -n "$MODDIR" ] && [ -f "$MODDIR/backup/.oem_backup_done" ] && B="$MODDIR/backup"
[ -n "$B" ] || { [ -f "$EXT/sys_game_manager_config.json" ] || [ -f "$EXT/factory/sys_game_manager_config.json" ] && B="$EXT"; }
C=""
[ -n "$MODDIR" ] && [ -d "$MODDIR/common" ] && C="$MODDIR/common"

AWK=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWK="$c awk"; break; }
done
[ -n "$AWK" ] || { command -v awk >/dev/null 2>&1 && AWK=awk; }

LF=zh
for p in "$MODDIR/common/.lang" "$EXT/lang"; do
    [ -f "$p" ] || continue
    v=$(head -n 1 "$p" 2>/dev/null)
    case "$v" in en|zh) LF=$v; break ;; esac
done
T() { [ "$LF" = en ] && echo "$2" || echo "$1"; }

echo "════════════════════════════════════"
echo "$(T "  卸载复原 · 自包含（不依赖模块目录）" "  Uninstall restore · self-contained (no module dir dependency)")"
echo "$(T "  模块目录: ${MODDIR:-已删除}" "  Module dir: ${MODDIR:-already removed}")"
echo "$(T "  备份源  : ${B:-无}" "  Backup source: ${B:-none}")"
echo "════════════════════════════════════"

[ -n "$AWK" ] || { say "$(T "[失败] 未找到 awk，无法复原" "[FAIL] awk not found, cannot restore")"; exit 1; }
[ -n "$B" ] || { say "$(T "[失败] 找不到首次刷入的原厂备份（模块内 backup 或 $EXT）" "[FAIL] first-flash OEM backup not found (module backup or $EXT)")"; exit 1; }
FAC="$B/factory"
[ -d "$FAC" ] || FAC="$B"
for f in "$FAC/sys_game_manager_config.json" \
         "$FAC/sys_graphic_enhancement_config.json" \
         "$FAC/oplus.product.features_gameeco_unique.xml"; do
    [ -f "$f" ] || { say "$(T "[失败] 原厂备份缺 $f" "[FAIL] OEM backup missing $f")"; exit 1; }
done
DAT="$B/data"
[ -d "$DAT" ] || { [ -d "$EXT/data" ] && DAT="$EXT/data"; }
[ -d "$DAT" ] || say "$(T "[提示] 首次备份无 /data 镜像，注册层走窄判定兜底" "[Note] first backup has no /data mirror; registry uses narrow fallback")"

rm -rf "$TMP"
mkdir -p "$TMP" || { say "$(T "[失败] 无法建模块外临时工作区" "[FAIL] cannot create temp workspace outside module")"; exit 1; }
cat > "$TMP/clean_list.awk" <<'AWK_EOF'
function keypart(l, t) { t = l; sub(/^.*name="/, "", t); sub(/".*$/, "", t); return t }
function trim(s) { gsub(/^[ \t\r\n]+|[ \t\r\n]+$/, "", s); return s }
function rebuild(v,    i, arr, n, out, seen, x) {
    n = split(v, arr, ","); out = ""; delete seen
    for (i = 1; i <= n; i++) {
        x = trim(arr[i])
        if (x == "" || (x in seen) || (x in DR)) continue
        seen[x] = 1; out = out (out == "" ? "" : ",") x
    }
    return out
}
function emit(val,    j) {
    if (val ~ /com\.[a-zA-Z]/)
        print ind "<string name=\"" name "\">" rebuild(val) "</string>"
    else
        for (j = 1; j <= on; j++) print obuf[j]
}
BEGIN {
    nd = split(drops, D, " ")
    for (j = 1; j <= nd; j++) if (D[j] != "") DR[D[j]] = 1
    inkey = 0; on = 0
}
{
    line = $0; k = keypart(line)
    if (!inkey && line ~ /<string[ \t]/) {
        name = k; ind = line; sub(/[^ \t].*$/, "", ind)
        on = 1; obuf[1] = line
        t = line; sub(/^[^>]*>/, "", t); val = trim(t)
        if (index(line, "</string>") > 0) { sub(/<\/string>.*$/, "", val); emit(val) }
        else inkey = 1
        next
    }
    if (inkey) {
        obuf[++on] = line
        t = line; sub(/<\/string>.*$/, "", t); t = trim(t)
        if (t != "") val = val (val == "" ? "" : ",") t
        if (index(line, "</string>") > 0) { emit(val); inkey = 0 }
        next
    }
    print line
}
AWK_EOF
cat > "$TMP/clean_registry.awk" <<'AWK_EOF'
function keyname(l, t) { t = l; sub(/^.*name="/, "", t); sub(/".*$/, "", t); return t }
{ L[NR]=$0; K[keyname($0)]=1 }
END {
    nd = split(drops, DP, " "); ns = split(siblings, SP, " ")
    for (i=1; i<=NR; i++) {
        kn = keyname(L[i])
        for (d=1; d<=nd; d++) {
            if (DP[d] == "" || kn == DP[d]) continue
            pos = index(kn, DP[d]); if (pos == 0) continue
            for (s=1; s<=ns; s++) {
                sib = substr(kn,1,pos-1) SP[s] substr(kn,pos+length(DP[d]))
                if (sib in K) { drop[i]=1; npurge++; break }
            }
        }
    }
    for (i=1; i<=NR; i++) if (!(i in drop)) print L[i]
    if (npurge > 0) print "PURGE " npurge > "/dev/stderr"
}
AWK_EOF
cat > "$TMP/restore_registry.awk" <<'AWK_EOF'
function kn(l, t) { t = l; sub(/^.*name="/, "", t); sub(/".*$/, "", t); return t }
BEGIN {
    if (BF == "" || drops == "") { exit 1 }
    while ((getline l < BF) > 0) { sub(/\r$/, "", l); ORIG[l] = 1 }
    close(BF)
    nd = split(drops, D, " ")
}
{
    line = $0
    if (line in ORIG) { print line; next }
    hit = 0
    for (i = 1; i <= nd; i++)
        if (D[i] != "" && index(kn(line), D[i]) > 0) { hit = 1; break }
    if (hit) { npurge++; next }
    print line
}
END { if (npurge > 0) print "PURGE " npurge > "/dev/stderr" }
AWK_EOF

CFG=""
[ -n "$C" ] && [ -f "$C/packages.txt" ] && CFG="$C/packages.txt"
[ -n "$CFG" ] || { [ -f "$B/packages_at_backup.txt" ] && CFG="$B/packages_at_backup.txt"; }
[ -n "$CFG" ] || { [ -f "$EXT/packages_at_backup.txt" ] && CFG="$EXT/packages_at_backup.txt"; }
[ -n "$CFG" ] || { say "$(T "[失败] 找不到包名清单" "[FAIL] package list not found")"; rm -rf "$TMP"; exit 1; }
P2=$($AWK '$1=="2.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
P1=$($AWK '$1=="1.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
ALL="$P2 $P1"
for X in "$C/resv1_official.txt" "$C/.autofill" "$B/resv1_official.txt" "$EXT/resv1_official.txt" "$EXT/.autofill"; do
    [ -f "$X" ] || continue
    XT=$($AWK '!/^[ \t]*#/ && NF { for(i=1;i<=NF;i++) if($i ~ /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/) printf "%s ",$i }' "$X" 2>/dev/null)
    [ -n "$XT" ] && ALL="$ALL $XT"
done

T1=/my_product/etc/extension/sys_graphic_enhancement_config.json
T2=/my_product/etc/extension/sys_game_manager_config.json
T3=/my_product/etc/permissions/oplus.product.features_gameeco_unique.xml

say "$(T "--- [1] 停进程 ---" "--- [1] Stop processes ---")"
am force-stop com.oplus.games >/dev/null 2>&1
am force-stop com.oplus.cosa >/dev/null 2>&1
i=0
while [ $i -lt 15 ]; do
    [ -z "$(pidof com.oplus.games 2>/dev/null)" ] && [ -z "$(pidof com.oplus.cosa 2>/dev/null)" ] && break
    sleep 0.2; i=$((i+1))
done
j=0
while [ $j -lt 10 ] && [ ! -d /data/data/com.oplus.cosa/shared_prefs ]; do sleep 0.3; j=$((j+1)); done
say "$(T "    进程已停 (wait=$i)" "    Processes stopped (wait=$i)")"

say "$(T "--- [2] 解绑三份 /my_product ---" "--- [2] Unmount three /my_product files ---")"
for T in "$T1" "$T2" "$T3"; do
    if grep -Fq " $T " /proc/1/mountinfo 2>/dev/null; then
        umount "$T" 2>/dev/null && say "$(T "    已解绑 $T" "    Unmounted $T")" || say "$(T "    解绑失败 $T" "    Unmount failed $T")"
    fi
done

say "$(T "--- [3] /data 配置副本归位 ---" "--- [3] Restore /data config copies ---")"
for BASE in sys_game_manager_config.json sys_graphic_enhancement_config.json; do
    SRC="$FAC/$BASE"
    for D in /data/system /data/system/users/0 \
             /data/data/com.oplus.cosa/files /data/user_de/0/com.oplus.cosa/files \
             /data/data/com.oplus.games/files /data/user_de/0/com.oplus.games/files; do
        T="$D/$BASE"; [ -f "$T" ] || continue
        grep -q '2099010101' "$T" 2>/dev/null || continue
        X="$T.tmp"; cp -f "$SRC" "$X" 2>/dev/null || continue
        chmod --reference="$T" "$X" 2>/dev/null || chmod 0644 "$X"
        chcon --reference="$T" "$X" 2>/dev/null
        mv -f "$X" "$T" 2>/dev/null && say "$(T "    副本归位 $T" "    Copy restored $T")"
    done
done

say "$(T "--- [4] 云控列表剔模块追加包 ---" "--- [4] Remove module packages from cloud lists ---")"
DROPS=""
for p in $P2; do
    if [ -d "$DAT" ] && grep -rqF "$p" "$DAT/" 2>/dev/null; then continue; fi
    DROPS="$DROPS $p"
done
DROPS=${DROPS# }
if [ -n "$DROPS" ]; then
    say "$(T "    剔除：$DROPS" "    Drops: $DROPS")"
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
            $AWK -v drops="$DROPS" -f "$TMP/clean_list.awk" "$T" > "$X" 2>/dev/null
            if [ -s "$X" ] && ! cmp -s "$X" "$T"; then
                chmod --reference="$T" "$X" 2>/dev/null
                chcon --reference="$T" "$X" 2>/dev/null
                mv -f "$X" "$T" 2>/dev/null && say "$(T "    列表归位 $T" "    List restored $T")"
            else
                rm -f "$X"
            fi
        done
    done
else
    say "$(T "    无需剔除" "    Nothing to drop")"
fi

say "$(T "--- [5] 注册层清模块克隆 ---" "--- [5] Clear registry clones ---")"
for DIR in /data/data/com.oplus.cosa/shared_prefs \
           /data/user_de/0/com.oplus.cosa/shared_prefs \
           /data/data/com.oplus.games/shared_prefs \
           /data/user/0/com.oplus.games/shared_prefs \
           /data/data/com.oplus.games/databases \
           /data/user/0/com.oplus.games/databases; do
    [ -d "$DIR" ] || continue
    for T in "$DIR"/*.xml; do
        [ -f "$T" ] || continue
        BF="$DAT$T"
        X="$T.tmp"
        if [ -f "$BF" ]; then
            $AWK -v BF="$BF" -v drops="$ALL" -f "$TMP/restore_registry.awk" "$T" > "$X" 2>"$X.err"
            NP=$($AWK '{print $2+0}' "$X.err" 2>/dev/null); rm -f "$X.err"
            [ "${NP:-0}" -gt 0 ] || { rm -f "$X"; continue; }
            if [ -s "$X" ]; then
                chmod --reference="$T" "$X" 2>/dev/null
                chcon --reference="$T" "$X" 2>/dev/null
                mv -f "$X" "$T" 2>/dev/null && say "$(T "    清 $NP 条注册克隆 $T" "    Cleared $NP registry clones $T")"
            else
                rm -f "$X"
            fi
        elif [ -n "$P1" ] && [ -n "$P2" ]; then
            $AWK -v drops="$P1" -v siblings="$P2" -f "$TMP/clean_registry.awk" "$T" > "$X" 2>"$X.err"
            NP=$($AWK '{print $2+0}' "$X.err" 2>/dev/null); rm -f "$X.err"
            [ "${NP:-0}" -gt 0 ] || { rm -f "$X"; continue; }
            if [ -s "$X" ]; then
                chmod --reference="$T" "$X" 2>/dev/null
                chcon --reference="$T" "$X" 2>/dev/null
                mv -f "$X" "$T" 2>/dev/null && say "$(T "    清 $NP 条窄判定克隆 $T" "    Cleared $NP narrow-match clones $T")"
            else
                rm -f "$X"
            fi
        fi
    done
done

say "$(T "--- [6] 能力位缓存 / COSAService ---" "--- [6] Feature cache / COSAService ---")"
SP=/data/data/com.oplus.cosa/shared_prefs/prop_and_oplus_feature_sp.xml
[ -f "$SP" ] && rm -f "$SP" && say "$(T "    能力位缓存已清除" "    Feature cache cleared")"
am startservice -n com.oplus.cosa/.service.COSAService >/dev/null 2>&1

say "$(T "--- [7] 残留核验 ---" "--- [7] Residue verification ---")"
VFAIL=0
vbad() { say "$(T "    [残留] $*" "    [residue] $*")"; VFAIL=$((VFAIL+1)); FAIL=$((FAIL+1)); }
vok() { say "$(T "    [干净] $*" "    [clean] $*")"; }
for T in "$T1" "$T2" "$T3"; do
    grep -Fq " $T " /proc/1/mountinfo 2>/dev/null && vbad "$(T "挂载仍存在 $T" "Mount still exists: $T")"
    grep -q '2099010101' "$T" 2>/dev/null && vbad "$(T "/my_product 仍为补丁版 $T" "/my_product still patched: $T")"
done
[ "$VFAIL" = "0" ] && vok "$(T "三份 /my_product 已解绑且露出原厂" "All three /my_product unmounted, OEM exposed")"
N=0
for BASE in sys_game_manager_config.json sys_graphic_enhancement_config.json; do
    for D in /data/system /data/system/users/0 \
             /data/data/com.oplus.cosa/files /data/user_de/0/com.oplus.cosa/files \
             /data/data/com.oplus.games/files /data/user_de/0/com.oplus.games/files; do
        T="$D/$BASE"; [ -f "$T" ] || continue
        grep -q '2099010101' "$T" 2>/dev/null && N=$((N+1))
    done
done
[ "$N" = "0" ] && vok "$(T "/data 配置副本无 2099010101" "/data config copies have no 2099010101")" || vbad "$(T "$N 份 /data 副本仍为补丁版" "$N /data copies still patched")"
if [ -n "$DROPS" ]; then
    LEFT=0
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
            for p in $DROPS; do grep -qF "$p" "$T" 2>/dev/null && LEFT=$((LEFT+1)); done
        done
    done
    [ "$LEFT" = "0" ] && vok "$(T "云控列表无模块追加包" "Cloud lists have no module-added packages")" || vbad "$(T "云控列表仍含模块追加包（$LEFT 处）" "Cloud lists still contain module-added packages ($LEFT spots)")"
else
    vok "$(T "云控列表无模块追加包" "Cloud lists have no module-added packages")"
fi
LEFT=0
for DIR in /data/data/com.oplus.cosa/shared_prefs \
           /data/user_de/0/com.oplus.cosa/shared_prefs \
           /data/data/com.oplus.games/shared_prefs \
           /data/user/0/com.oplus.games/shared_prefs \
           /data/data/com.oplus.games/databases \
           /data/user/0/com.oplus.games/databases; do
    [ -d "$DIR" ] || continue
    for T in "$DIR"/*.xml; do
        [ -f "$T" ] || continue
        BF="$DAT$T"
        [ -f "$BF" ] || continue
        $AWK -v BF="$BF" -v drops="$ALL" -f "$TMP/restore_registry.awk" "$T" > /dev/null 2> "$T.chk"
        N=$($AWK '{print $2+0}' "$T.chk" 2>/dev/null); rm -f "$T.chk"
        [ "${N:-0}" -gt 0 ] && LEFT=$((LEFT+N))
    done
done
[ "$LEFT" = "0" ] && vok "$(T "注册层无模块克隆残留" "Registry has no module clone residue")" || vbad "$(T "注册层仍有 $LEFT 条疑似克隆行" "Registry still has $LEFT suspected clone rows")"

say "$(T "--- [8] 运行态标记与持久目录 ---" "--- [8] Runtime markers and persistent dir ---")"
if [ -n "$MODDIR" ]; then
    for X in "$MODDIR/.applied_pkgs" "$MODDIR/.need_reboot" "$MODDIR/.chain_report" \
             "$MODDIR/.autofill" "$MODDIR/mount.log" "$MODDIR/restore.log" \
             "$MODDIR/disable" "$MODDIR/.blank" "$MODDIR/.keys" "$MODDIR/.lang" \
             "$MODDIR/.adapt_graphic.json" "$MODDIR/.adapt_gman.json" \
             "$C/.lang" "$C/.lang_epoch" "$C/.chain_report" "$C/.autofill" "$C/.applied_pkgs" "$C/.fresh_pkgs" "$C/.derived_keys" /data/adb/oplus_frameinsert_backup/.pending_pkgs; do
        [ -e "$X" ] && rm -f "$X"
    done
    rm -rf "$MODDIR/.files_prev"
    rm -f "$MODDIR"/.job_*.out "$MODDIR"/.job_*.rc "$MODDIR"/webroot/job_*.js "$MODDIR/.scan_tmp" "$C/.scan_tmp" "$MODDIR/files/.audit_tmp" "$C/.detect_tmp" "$C/.slots_tmp" "$C/.merged_tmp" "$C/.in20_tmp"
    vok "$(T "模块运行态标记已清空" "Runtime markers cleared")"
else
    vok "$(T "模块目录已不存在，无需清标记" "Module dir already gone, no markers to clear")"
fi
[ -d "$EXT" ] && { rm -rf "$EXT" && vok "$(T "持久目录已删除 $EXT" "Persistent dir deleted: $EXT")"; }
[ -d "$EXT" ] && vbad "$(T "持久目录删除失败 $EXT" "Persistent dir delete failed: $EXT")"
rm -rf "$TMP"
[ -d "$TMP" ] && vbad "$(T "临时工作区删除失败 $TMP" "Temp workspace delete failed: $TMP")"

echo "────────────────────────────────────"
if [ "$FAIL" = "0" ]; then
    echo "$(T "✓ 全部核验通过：无挂载残留、无补丁版配置副本、无云控/注册层残留、无持久目录" "✓ All checks passed: no mount residue, no patched copies, no cloud/registry residue, no persistent dir")"
    echo "$(T "! 卸载后重启一次：让 Zygote / COSA 已持有的挂载视图彻底消失（进程内存，非文件残留）" "! Reboot once after uninstall: clears the mount view Zygote / COSA still hold (process memory, not file residue)")"
else
    echo "$(T "✗ 仍有 $FAIL 项残留，上面 [残留] 行给出具体路径；重启一次后复查" "✗ $FAIL residue item(s); see [residue] lines above; reboot once and recheck")"
fi
echo "════════════════════════════════════"
exit 0

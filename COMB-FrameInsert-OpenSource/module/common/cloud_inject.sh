#!/system/bin/sh
MODDIR=${0%/*/*}
[ -f "$MODDIR/module.prop" ] || MODDIR="$1"
CFG="$MODDIR/common/packages.txt"
AWKB=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWKB="$c awk"; break; }
done
[ -n "$AWKB" ] || { command -v awk >/dev/null 2>&1 && AWKB=awk; }
P2=$($AWKB '$1=="2.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
P1=$($AWKB '$1=="1.0"{printf "%s%s",(n++?" ":""),$2}' "$CFG" 2>/dev/null)
[ -n "$P2" ] || { echo "CLOUD: 清单缺少 2.0 包" >> "$LOG"; exit 0; }
PKGS="$P2"   # 云控列表只追加 2.0 包；1.0 清单($P1)保持原厂链，不写入
DSTS="$P2"   # 注册层：清单内每个 2.0 包缺条目就补
TPLS="com.kurogame.mingchao com.miHoYo.Yuanshen com.miHoYo.GenshinImpact com.netease.nshm com.miHoYo.hkrpg"
LOG="$MODDIR/mount.log"

for DIR in /data/data/com.oplus.games/shared_prefs \
           /data/user/0/com.oplus.games/shared_prefs \
           /data/data/com.coloros.gamespaceui/shared_prefs \
           /data/user_de/0/com.oplus.games/shared_prefs; do
    [ -d "$DIR" ] || continue
    for F in "$DIR"/*.xml; do
        [ -f "$F" ] || continue
        grep -qiE 'game_list|frame_insert|increase_fps|gpa_game|cloud_control|ofrc|super_frame|interpolat' "$F" 2>/dev/null || continue
        T="$F.tmp"
        awk -v pkgs="$PKGS" '
        function keypart(l, t) { t = l; sub(/^.*name="/, "", t); sub(/".*$/, "", t); return t }
        function trim(s) { gsub(/^[ \t\r\n]+|[ \t\r\n]+$/, "", s); return s }
        function rebuild(v,    i, arr, n, out, seen, j, x) {
            n = split(v, arr, ",")
            out = ""; delete seen
            for (i = 1; i <= n; i++) {
                x = trim(arr[i])
                if (x == "" || (x in seen)) continue
                seen[x] = 1
                out = out (out == "" ? "" : ",") x
            }
            for (j = 1; j <= np; j++) if (!(P[j] in seen)) out = out (out == "" ? "" : ",") P[j]
            return out
        }
        function emit(val) { print ind "<string name=\"" name "\">" rebuild(val) "</string>" }
        BEGIN { np = split(pkgs, P, " "); inkey = 0 }
        {
            line = $0
            k = keypart(line)
            if (!inkey && line ~ /<string[ \t]/ && k ~ /(game_list|frame_insert|increase_fps|gpa_game|ofrc|super_frame|interpolat)/) {
                name = k
                ind = line; sub(/[^ \t].*$/, "", ind)
                t = line; sub(/^[^>]*>/, "", t)
                val = trim(t)
                if (index(line, "</string>") > 0) {
                    sub(/<\/string>.*$/, "", val)
                    emit(val)
                } else {
                    inkey = 1
                }
                next
            }
            if (inkey) {
                t = line; sub(/<\/string>.*$/, "", t); t = trim(t)
                if (t != "") val = val (val == "" ? "" : ",") t
                if (index(line, "</string>") > 0) { emit(val); inkey = 0 }
                next
            }
            print line
        }
        ' "$F" > "$T" 2>/dev/null
        if [ -s "$T" ] && ! cmp -s "$T" "$F"; then
            chmod --reference="$F" "$T" 2>/dev/null
            chcon --reference="$F" "$T" 2>/dev/null
            mv -f "$T" "$F" 2>/dev/null && echo "CLOUD: list $F" >> "$LOG"
        else
            rm -f "$T"
        fi
    done
done

REGDIRS="/data/data/com.oplus.cosa/shared_prefs /data/user_de/0/com.oplus.cosa/shared_prefs
/data/data/com.oplus.games/shared_prefs /data/user/0/com.oplus.games/shared_prefs
/data/data/com.oplus.games/databases /data/user/0/com.oplus.games/databases"
for DIR in $REGDIRS; do
    [ -d "$DIR" ] || continue
    for F in "$DIR"/*.xml; do
        [ -f "$F" ] || continue
        if ! grep -qE 'name="[^"]*(com\.kurogame\.mingchao|com\.miHoYo\.|com\.netease\.nshm)' "$F" 2>/dev/null; then
            case "$F" in *GameListPrefs*|*cosa_common*|*channel*) ;; *) continue ;; esac
        fi
        grep -qiE 'game_list|frame_insert|increase_fps|gpa_game|cloud_control|interpolat' "$F" 2>/dev/null && continue
        T="$F.tmp"
        awk -v dsts="$DSTS" -v tpls="$TPLS" '
        function kn(l, t) { t = l; sub(/^.*name="/, "", t); sub(/".*$/, "", t); return t }
        BEGIN { nt = split(dsts, DT, " "); ntp = split(tpls, TP, " ") }
        { L[NR]=$0; E[$0]=1 }
        END {
            src = ""
            for (t=1; t<=ntp; t++) {
                for (i=1; i<=NR; i++) if (index(kn(L[i]), TP[t]) > 0) { src = TP[t]; break }
                if (src != "") break
            }
            for (d=1; d<=nt; d++) {
                dst = DT[d]
                if (dst == src) continue
                has = 0
                for (i=1; i<=NR; i++) if (index(kn(L[i]), dst) > 0) has = 1
                if (has) continue
                if (src != "") {
                    for (i=1; i<=NR; i++) {
                        if (index(kn(L[i]), src) > 0) {
                            nl = L[i]; gsub(src, dst, nl)
                            if (!(nl in E)) { need[i] = need[i] nl "\n"; E[nl] = 1 }
                        }
                    }
                } else {
                    for (i=1; i<=NR; i++) {
                        if (L[i] ~ /<boolean[ \t]/ && L[i] ~ /name="/) {
                            nl = L[i]; sub(/name="[^"]*"/, "name=\"" dst "\"", nl)
                            if (!(nl in E)) { need[i] = need[i] nl "\n"; E[nl] = 1 }
                            break
                        }
                    }
                }
            }
            for (i=1; i<=NR; i++) {
                print L[i]
                if (i in need) printf "%s", need[i]
            }
        }
        ' "$F" > "$T" 2>/dev/null
        if [ -s "$T" ] && ! cmp -s "$T" "$F"; then
            chmod --reference="$F" "$T" 2>/dev/null
            chcon --reference="$F" "$T" 2>/dev/null
            mv -f "$T" "$F" 2>/dev/null && echo "CLOUD: registry $F" >> "$LOG"
        else
            rm -f "$T"
        fi
    done
done

for BASE in sys_game_manager_config.json sys_graphic_enhancement_config.json; do
    SRC_F="$MODDIR/files/my_product/etc/extension/$BASE"
    [ -s "$SRC_F" ] || continue
    for D in /data/system /data/system/users/0 /data/data/com.oplus.cosa/files /data/user_de/0/com.oplus.cosa/files; do
        F="$D/$BASE"
        [ -f "$F" ] || continue
        grep -q '2099010101' "$F" 2>/dev/null && continue
        T="$F.tmp"; cp -f "$SRC_F" "$T" 2>/dev/null || continue
        chmod --reference="$F" "$T" 2>/dev/null
        chcon --reference="$F" "$T" 2>/dev/null
        mv -f "$T" "$F" 2>/dev/null && echo "CLOUD: synced $F" >> "$LOG"
    done
done

SP=/data/data/com.oplus.cosa/shared_prefs/prop_and_oplus_feature_sp.xml
FF="$MODDIR/common/feature_full.txt"
KEYS='(hdr3\.0_enable|dapr_enable|ofrc_enable|osr_enable|otsr_enable|support_vulkan)" value="0"'
if [ -f "$SP" ] && [ -f "$FF" ] && ! grep -qiE '^[ \t]*OFF[ \t]*$' "$FF"; then
    if grep -qE "$KEYS" "$SP"; then
        am force-stop com.oplus.cosa >/dev/null 2>&1
        rm -f "$SP" && echo "CLOUD: feature cache removed for full re-read" >> "$LOG"
    fi
elif [ -f "$SP" ] && grep -qE '(ofrc_enable|otsr_enable|support_vulkan)" value="0"' "$SP"; then
    am force-stop com.oplus.cosa >/dev/null 2>&1
    T="$SP.tmp"
    awk '{if ($0 ~ /oplus.software.display.game.(ofrc|otsr)_enable|oplus.software.display.game.support_vulkan/)
              sub(/value="0"/, "value=\"1\"")
          print}' "$SP" > "$T" 2>/dev/null
    if [ -s "$T" ]; then
        chmod --reference="$SP" "$T" 2>/dev/null
        chcon --reference="$SP" "$T" 2>/dev/null
        mv -f "$T" "$SP" 2>/dev/null && echo "CLOUD: feature cache -> 1" >> "$LOG"
    else
        rm -f "$T"
    fi
fi
echo "CLOUD: done (pkgs=$PKGS)" >> "$LOG"
exit 0

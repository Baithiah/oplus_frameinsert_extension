#!/system/bin/sh
MODDIR=$1
[ -f "$MODDIR/module.prop" ] || MODDIR=${0%/*/*}
[ -f "$MODDIR/module.prop" ] || exit 1
C="$MODDIR/common"
G=/my_product/etc/extension/sys_graphic_enhancement_config.json
M=/my_product/etc/extension/sys_game_manager_config.json
[ -f "$G" ] && [ -f "$M" ] || exit 1
AWK=""
for c in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
    [ -x "$c" ] && "$c" awk 'BEGIN{exit 0}' 2>/dev/null && { AWK="$c awk"; break; }
done
[ -n "$AWK" ] || { command -v awk >/dev/null 2>&1 && AWK=awk; }
[ -n "$AWK" ] || exit 1
T="$C/.derived_keys.tmp"
$AWK -v GF="$G" -v MF="$M" -f "$C/derive_keys.awk" /dev/null > "$T" 2>/dev/null || { rm -f "$T"; exit 1; }
grep -q 'KG20="' "$T" || { rm -f "$T"; exit 1; }
chmod --reference="$C/packages.txt" "$T" 2>/dev/null || chmod 0644 "$T"
mv -f "$T" "$C/.derived_keys" || { rm -f "$T"; exit 1; }
chmod 0644 "$C/.derived_keys" 2>/dev/null
exit 0

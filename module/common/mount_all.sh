#!/system/bin/sh
MODDIR=${0%/*/*}
[ -f "$MODDIR/module.prop" ] || MODDIR="$1"
LOG="$MODDIR/mount.log"

for TGT in \
    /my_product/etc/extension/sys_graphic_enhancement_config.json \
    /my_product/etc/extension/sys_game_manager_config.json \
    /my_product/etc/permissions/oplus.product.features_gameeco_unique.xml; do
    SRC="$MODDIR/files$TGT"
    [ -s "$SRC" ] && [ -f "$TGT" ] || continue
    chmod 0644 "$SRC"
    chcon --reference="$TGT" "$SRC" 2>/dev/null || chcon u:object_r:system_file:s0 "$SRC" 2>/dev/null
    grep -Fq " $TGT " /proc/1/mountinfo 2>/dev/null && { echo "OK: $TGT" >> "$LOG"; continue; }
    mount --bind "$SRC" "$TGT" 2>>"$LOG" && echo "OK: $TGT" >> "$LOG" || echo "FAIL: $TGT" >> "$LOG"
done

if grep -q '2099010101' /my_product/etc/extension/sys_game_manager_config.json 2>/dev/null && \
   grep -q '2099010101' /my_product/etc/extension/sys_graphic_enhancement_config.json 2>/dev/null; then
    echo "VERIFY: patched config visible" >> "$LOG"
fi
exit 0

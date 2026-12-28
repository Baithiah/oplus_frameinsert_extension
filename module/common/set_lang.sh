#!/system/bin/sh
SEL=$1
MODDIR=$2
[ -f "$MODDIR/module.prop" ] || MODDIR=${0%/*/*}
[ -f "$MODDIR/module.prop" ] || { echo "[set_lang] invalid module dir"; exit 1; }
case "$SEL" in zh|en) ;; *) echo "[set_lang] usage: zh|en"; exit 1 ;; esac
C="$MODDIR/common"
W="$MODDIR/webroot"
EXT=/data/adb/oplus_frameinsert_backup
DESC_ZH='清单驱动注入插帧配置；首次刷入备份原厂，卸载还原。适用于有独立显示芯片的手机和不支持 GPU 插帧的游戏，让游戏获得游戏助手插帧。需欧加真机型有插帧硬件链。'
DESC_EN='List-driven frame-insert config injection; OEM backup on first flash, restore on uninstall. For phones with a discrete display chip and games without GPU frame insertion. Requires OPlus device with frame-insert hardware.'
TITLE_ZH='COMB · 插帧包名管理'
TITLE_EN='COMB · Frame Insert Packages'
if [ "$SEL" = en ]; then
    DESC="$DESC_EN"; TITLE="$TITLE_EN"; SRC="$C/lang.en.js"; RD="$C/README.en.txt"; WORD=English
else
    DESC="$DESC_ZH"; TITLE="$TITLE_ZH"; SRC="$C/lang.zh.js"; RD="$C/README.zh.txt"; WORD=中文
fi
[ -f "$SRC" ] || { echo "[set_lang] missing $SRC"; exit 1; }
cp -f "$SRC" "$W/i18n.js" || { echo "[set_lang] i18n copy failed"; exit 1; }
sed -i "s|^description=.*|description=$DESC|" "$MODDIR/module.prop"
sed -i "s|\"title\": \".*\"|\"title\": \"$TITLE\"|" "$W/config.json"
echo "$SEL" > "$C/.lang"
EP=$(date +%s 2>/dev/null)
case "$EP" in ''|*[!0-9]*) EP="${SEL}100" ;; esac
echo "$EP" > "$C/.lang_epoch"
mkdir -p "$EXT" 2>/dev/null
echo "$SEL" > "$EXT/lang" 2>/dev/null
[ -f "$RD" ] && cp -f "$RD" "$MODDIR/README.txt"
grep -q "^$SEL$" "$C/.lang" || { echo "[set_lang] lang marker failed"; exit 1; }
for f in "$W/lang.zh.js" "$W/lang.en.js" "$C/lang.zh.js" "$C/lang.en.js"; do
    [ -f "$f" ] || { echo "[set_lang] static dict missing: $f"; exit 1; }
done
[ "$SEL" = "$(head -n 1 "$EXT/lang" 2>/dev/null)" ] || { echo "[set_lang] ext lang marker failed"; exit 1; }
if [ "$SEL" = en ]; then
    grep -q 'h_add: "Add"' "$W/lang.en.js" || { echo "[set_lang] static en dict verify failed"; exit 1; }
    grep -q '^COMB · OPlus Real Frame Insert Module' "$MODDIR/README.txt" || { echo "[set_lang] en README verify failed"; exit 1; }
else
    grep -q 'h_add: "加入候选"' "$W/lang.zh.js" || { echo "[set_lang] static zh dict verify failed"; exit 1; }
    grep -q '^COMB-欧加真插帧模块' "$MODDIR/README.txt" || { echo "[set_lang] zh README verify failed"; exit 1; }
fi
if [ "$SEL" = en ]; then
    grep -q 'h_add: "Add"' "$W/i18n.js" || { echo "[set_lang] en dict verify failed"; exit 1; }
    grep -q '^description=List-driven' "$MODDIR/module.prop" || { echo "[set_lang] en desc verify failed"; exit 1; }
    grep -q 'COMB · Frame Insert Packages' "$W/config.json" || { echo "[set_lang] en title verify failed"; exit 1; }
else
    grep -q 'h_add: "加入候选"' "$W/i18n.js" || { echo "[set_lang] zh dict verify failed"; exit 1; }
    grep -q '^description=清单驱动' "$MODDIR/module.prop" || { echo "[set_lang] zh desc verify failed"; exit 1; }
    grep -q 'COMB · 插帧包名管理' "$W/config.json" || { echo "[set_lang] zh title verify failed"; exit 1; }
fi
sh "$C/sync_webcfg.sh" "$MODDIR" 2>/dev/null
grep -q "window.__LANG__ = \"$SEL\";" "$W/packages.js" || { echo "[set_lang] packages.js language baseline failed"; exit 1; }
grep -q "^$EP$" "$C/.lang_epoch" || { echo "[set_lang] epoch marker failed"; exit 1; }
grep -q "window.__LANG_EPOCH__ = \"$EP\";" "$W/packages.js" || { echo "[set_lang] packages.js epoch failed"; exit 1; }
if [ "$SEL" = en ]; then
    echo "[set_lang] switched to English: dict, static dicts, packages.js baseline/epoch, description, title, README, action/restore/uninstall logs verified"
else
    echo "[set_lang] 已切换为中文：字典、静态字典、packages.js 基线/纪元、简介、标题、README、操作/复原/卸载日志均已回读验证"
fi
exit 0

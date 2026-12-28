#!/bin/sh
# 从 module/ 生成可刷 zip。zip 根即模块根（含 META-INF/、module.prop、customize.sh...）。
# 用法: sh build.sh
set -e
cd "$(dirname "$0")" || exit 1
[ -f module/module.prop ] || { echo "! 缺少 module/module.prop"; exit 1; }
OUT="dist/COMB-欧加真插帧模块_1.0Beta.zip"
mkdir -p dist
rm -f "$OUT"
if command -v zip >/dev/null 2>&1; then
    ( cd module && zip -r -q -X -D "../$OUT" . )
elif command -v python3 >/dev/null 2>&1; then
    python3 - <<'PY'
import os, zipfile
root = 'module'; out = 'dist/COMB-欧加真插帧模块_1.0Beta.zip'
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for d, _, fs in os.walk(root):
        for f in sorted(fs):
            p = os.path.join(d, f)
            z.write(p, os.path.relpath(p, root))
PY
else
    echo "! 需要 zip 或 python3"; exit 1
fi
echo "已生成: $OUT"
echo "校验: unzip -t \"$OUT\""

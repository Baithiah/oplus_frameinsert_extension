# 清云控列表里模块追加过的 2.0 链包名，保留其余全部（含原厂适配游戏）。
# 处理所有 <string> 节点：单行与多行两种形态；只修改"值是包名 token 列表"的节点。
# -v drops="p1 p2"：要剔除的包名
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

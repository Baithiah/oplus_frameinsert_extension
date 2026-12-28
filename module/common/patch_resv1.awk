
BEGIN {
    if (PKGS == "") exit 9   # 清单为空＝关闭本功能
    n = split(PKGS, P, " ")
}
{
    line = $0
    if (!done && line ~ /"resv1"[ \t]*:[ \t]*"[^"]*"/) {
        tmp = line
        sub(/^.*"resv1"[ \t]*:[ \t]*"/, "", tmp)
        sub(/".*$/, "", tmp)
        val = tmp
        for (i = 1; i <= n; i++) {
            if (P[i] == "") continue
            hit = 0
            m = split(val, V, ",")
            for (j = 1; j <= m; j++) if (V[j] == P[i]) hit = 1
            if (!hit) val = (val == "" ? P[i] : val "," P[i])
        }
        sub(/"resv1"[ \t]*:[ \t]*"[^"]*"/, "\"resv1\": \"" val "\"", line)
        added = val
        done = 1
    }
    print line
}
END { if (!done) exit 2 }

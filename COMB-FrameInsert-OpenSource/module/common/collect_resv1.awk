
function strip(s,    out, i, c, q, e) {
    out = ""; q = 0; e = 0
    for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (q) { if (e) e = 0; else if (c == "\\") e = 1; else if (c == "\"") q = 0 }
        else { if (c == "\"") q = 1; else out = out c }
    }
    return out
}
function cnt(s, ch,    i, n) { n = 0; for (i = 1; i <= length(s); i++) if (substr(s, i, 1) == ch) n++; return n }
function keyof(l,    k) { k = l; sub(/^[^"]*"/, "", k); sub(/".*$/, "", k); return k }

BEGIN {
    ne = split(EXCLUDE, E, " ")
    for (i = 1; i <= ne; i++) excl[E[i]] = 1
    in20 = 0; dep = 0; n = 0
}
{
    t = strip($0)
    if (!in20 && \
        $0 ~ /"(ofrc_2_0_white_list|gcd_white_list|dapr_white_list_v2|osr_2_0_white_list)"[ \t]*:[ \t]*\[/) {
        in20 = 1
        dep = 0   # 下方 if(in20) 会累加本行的括号，勿重复计入
    }
    if (in20) {
        s = $0
        while (match(s, /"pkg"[ \t]*:[ \t]*"[^"]+"/)) {
            p = substr(s, RSTART, RLENGTH)
            sub(/^.*"pkg"[ \t]*:[ \t]*"/, "", p)
            sub(/"$/, "", p)
            if (p !~ /^com\./ && p !~ /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/) { }
            else if (!(p in excl) && !(p in seen)) { seen[p] = 1; O[++n] = p }
            s = substr(s, RSTART + RLENGTH)
        }
        dep = dep + cnt(t, "[") - cnt(t, "]")
        if (dep <= 0) in20 = 0
    }
}
END {
    for (i = 1; i <= n; i++) printf "%s%s", (i > 1 ? " " : ""), O[i]
    if (n > 0) printf "\n"
}

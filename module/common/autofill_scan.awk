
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
function adep(s) { return cnt(strip(s), "[") - cnt(strip(s), "]") }
function odep(s) { return cnt(strip(s), "{") - cnt(strip(s), "}") }
function keyof(l,    k) { k = l; sub(/^[^"]*"/, "", k); sub(/".*$/, "", k); return k }
function load(f, A,    n, l) { n = 0; while ((getline l < f) > 0) { sub(/\r$/, "", l); A[++n] = l } close(f); return n }
function grabpkg(l,    t) {
    t = l
    if (match(t, /"pkg"[ \t]*:[ \t]*"[^"]+"/)) {
        t = substr(t, RSTART, RLENGTH)
        sub(/^"pkg"[ \t]*:[ \t]*"/, "", t); sub(/"$/, "", t)
        return t
    }
    t = l; sub(/^[ \t]*/, "", t); sub(/[ \t,]*$/, "", t)
    if (t ~ /^"[^"]+"$/) { sub(/^"/, "", t); sub(/"$/, "", t); return t }
    return ""
}
function valid(p) {
    if (p !~ /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/) return 0
    if (index(p, "oplus.") == 1) return 0
    return 1
}
function collect(A, n, keys, C,    ks, i, j, k, d, t, p) {
    ks = split(keys, KK, " ")
    for (i = 1; i <= n; i++) {
        if (A[i] !~ /"[ \t]*:[ \t]*\[/) continue
        k = keyof(A[i])
        for (j = 1; j <= ks; j++) if (k == KK[j]) {
            d = adep(A[i]); t = A[i]
            while (d > 0 && i < n) { i++; t = t "\n" A[i]; d = d + adep(A[i]) }
            break
        }
        if (j > ks) continue
        nl = split(t, LL, "\n")
        for (x = 1; x <= nl; x++) {
            p = grabpkg(LL[x])
            if (valid(p)) C[p] = 1
        }
    }
}
function hits(A, n, keys, pkg,    ks, i, j, k, d, t) {
    ks = split(keys, KK, " "); h = 0
    for (i = 1; i <= n; i++) {
        if (A[i] !~ /"[ \t]*:[ \t]*[\[{]/) continue
        k = keyof(A[i])
        for (j = 1; j <= ks; j++) if (k == KK[j]) {
            squ = (A[i] ~ /"[ \t]*:[ \t]*\[/)
            d = squ ? adep(A[i]) : odep(A[i]); t = A[i]; j2 = i
            while (d > 0 && j2 < n) { j2++; t = t "\n" A[j2]; d = d + (squ ? adep(A[j2]) : odep(A[j2])) }
            if (index(t, "\"" pkg "\"") > 0) h++
            i = j2
            break
        }
    }
    return h
}

BEGIN {
    if (GF == "" || MF == "" || CFG == "") { print "ERR"; exit 1 }
    ng = load(GF, G); nm = load(MF, M); nc = load(CFG, CF)
    CE = 0; if (EXCL != "") CE = load(EXCL, EX)
    for (i = 1; i <= nc; i++) {
        t = CF[i]; sub(/^[ \t]*/, "", t)
        split(t, PP, /[ \t]+/); if (valid(PP[2])) INCFG[PP[2]] = 1
    }
    for (i = 1; i <= CE; i++) {
        t = EX[i]; sub(/^[ \t]*#.*$/, "", t); sub(/^[ \t]*/, "", t)
        split(t, PP, /[ \t]+/); if (valid(PP[1])) EXCLUDED[PP[1]] = 1
    }
    SIG20 = "ofrc_2_0_white_list osr_2_0_white_list gcd_white_list dapr_white_list_v2 default_vulkan_list"
    SIG10 = "ofrc_1_0_white_list osr_1_0_white_list"
    ALLK = KEYS_G " " KEYS_M " " SIG20 " " SIG10
    collect(G, ng, ALLK, ALL)
    collect(M, nm, ALLK, TMPALL)
    for (q in TMPALL) ALL[q] = 1
    collect(G, ng, SIG20, SIG2PKG)
    collect(G, ng, SIG10, SIG1PKG)
    for (q in SIG2PKG) SIG2[q] = 1
    for (q in SIG1PKG) SIG1[q] = 1
    for (p in ALL) {
        if (p in INCFG || p in EXCLUDED) continue
        blk = 0
        for (i = 1; i <= nm; i++) if (M[i] ~ /"[ \t]*:[ \t]*\{/ && index(M[i], "\"" p "\"") > 0 && valid(keyof(M[i]))) { blk = 1; break }
        if (!(p in SIG2) && !blk) continue
        if (!(p in SIG2) && (p in SIG1)) continue
        nk = split(KEYS_G, TMP, " ")
        miss = nk - hits(G, ng, KEYS_G, p)
        nk = split(KEYS_M, TMP, " ")
        miss += nk - hits(M, nm, KEYS_M, p)
        if (!blk) miss++
        if (miss > 0) print p " " miss
    }
}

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
function valid(p) {
    if (p !~ /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/) return 0
    if (index(p, "oplus.") == 1) return 0
    return 1
}
function npkg(t,    nl, i, l, p, n) {
    n = 0
    nl = split(t, LL, "\n")
    for (i = 1; i <= nl; i++) {
        l = LL[i]
        while (match(l, /"pkg"[ \t]*:[ \t]*"[^"]+"/)) {
            p = substr(l, RSTART, RLENGTH)
            sub(/^"pkg"[ \t]*:[ \t]*"/, "", p); sub(/"$/, "", p)
            if (valid(p)) n++
            l = substr(l, RSTART + RLENGTH)
        }
        while (match(l, /"[^"]+"/)) {
            p = substr(l, RSTART, RLENGTH)
            sub(/^"/, "", p); sub(/"$/, "", p)
            if (valid(p)) n++
            l = substr(l, RSTART + RLENGTH)
        }
    }
    return n
}
function scan(f, which,    n, i, l, k, d, t, cntp, nm) {
    nm = 0
    while ((getline l < f) > 0) {
        A[++nm] = l
    }
    close(f)
    for (i = 1; i <= nm; i++) {
        l = A[i]
        if (l !~ /"[a-zA-Z0-9_]+"[ \t]*:[ \t]*[\[{]/) continue
        k = keyof(l)
        if (which == "G") {
            ok = (k ~ /^(coolex_white_list|coolex_white_list_v2|default_vulkan_list|ror_white_list|vrs_white_list|edr3_white_list|edr3_white_list_v2|dapr_white_list_v2|gcd_white_list|ofrc_2_0_white_list|ofrc_1_0_white_list|osr_1_0_white_list|osr_2_0_white_list)$/ || k ~ /^sys_coolex_gamedata_[a-z0-9_]+$/)
        } else {
            ok = (k ~ /^(coolex_white_list|ror_white_list|vrs_white_list|edr3_white_list|iqafrf_white_list)$/ || k ~ /^sys_coolex_gamedata_[a-z0-9_]+$/ || k == "qcom_private_data" || k == "pkg_time_config")
        }
        if (!ok) continue
        squ = (l ~ /"[ \t]*:[ \t]*\[/)
        d = squ ? cnt(strip(l), "[") - cnt(strip(l), "]") : cnt(strip(l), "{") - cnt(strip(l), "}")
        t = l; j = i
        while (d > 0 && j < nm) { j++; t = t "\n" A[j]; d = d + (squ ? cnt(strip(A[j]), "[") - cnt(strip(A[j]), "]") : cnt(strip(A[j]), "{") - cnt(strip(A[j]), "}")) }
        i = j
        cntp = npkg(t)
        if (cntp < 2) continue
        KEY[which SUBSEP k] = 1
        PKGC[which SUBSEP k] = cntp
    }
}
BEGIN {
    scan(GF, "G"); scan(MF, "M")
    for (k in KEY) {
        split(k, S, SUBSEP); w = S[1]; key = S[2]
        one = (key == "ofrc_1_0_white_list" || key == "osr_1_0_white_list")
        if (w == "G") {
            KG10 = KG10 " " key
            if (!one) KG20 = KG20 " " key
        } else {
            KM10 = KM10 " " key
            if (!one) KM20 = KM20 " " key
        }
    }
    sub(/^ /, "", KG20); sub(/^ /, "", KG10); sub(/^ /, "", KM20); sub(/^ /, "", KM10)
    print "KG20=\"" KG20 "\""
    print "KM20=\"" KM20 "\""
}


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
function odep(s) { return cnt(strip(s), "{") - cnt(strip(s), "}") }
function keyof(l,    k) { k = l; sub(/^[^"]*"/, "", k); sub(/".*$/, "", k); return k }
function indent(s,    m) { m = s; sub(/[^ \t].*$/, "", m); return m }
function rtrim(s) { sub(/[ \t\r]+$/, "", s); return s }
function addcomma(s) { s = rtrim(s); if (substr(s, length(s), 1) != ",") s = s ","; return s }
function decomma(s) { s = rtrim(s); sub(/,$/, "", s); return s }
function absd(a, b) { return a > b ? a - b : b - a }
function emit(s) { OUT[++ON] = s }

BEGIN {
    nt = split(TIERS, TI, " ")
    if (nt == 0 || TI[1] == "") OFF = 1
    ON = 0; PN = 0
}
{ P[++PN] = $0 }

END {
    if (OFF) { for (j = 1; j <= PN; j++) print P[j]; exit 0 }
    d = 0; fqcb = -1; curmode = ""
    i = 1
    while (i <= PN) {
        line = P[i]; t = strip(line); o = cnt(t, "{"); c = cnt(t, "}")
        if (line ~ /"frameQualityConfig"[ \t]*:[ \t]*\{/) fqcb = d + o - c
        if (fqcb >= 0 && d == fqcb + 1 && line ~ /"[^"]+"[ \t]*:[ \t]*\{/) curmode = keyof(line)

        if (fqcb >= 0 && d == fqcb + 3 && \
            line ~ /"[^"]+"[ \t]*:[ \t]*\{/ && keyof(line) ~ /^[0-9]+$/) {
            gn = 0; dep = 0
            do {
                grp[++gn] = P[i]
                dep += odep(P[i])
                i++
            } while (dep > 0 && i <= PN)
            call_expand()
            continue
        }
        emit(line)
        d += o - c
        i++
    }
    for (j = 1; j <= ON; j++) print OUT[j]
}

function call_expand(    g, l, l2, ind0, ei, no, cur, k, ti, nn, a, tk, best, bestdiff, bv, diff, mode_ins, txt, present, ADD, nz, os, oe, ok) {
    ind0 = indent(grp[1]); ei = ""
    for (g = 2; g <= gn - 1; g++) {
        if (grp[g] ~ /^[ \t]*"[0-9]+"[ \t]*:[ \t]*\{/ && length(indent(grp[g])) > length(ind0)) {
            ei = indent(grp[g]); break
        }
    }
    if (ei == "") ei = ind0 "\t"
    no = 0; cur = 0
    for (g = 2; g <= gn - 1; g++) {
        l = grp[g]
        if (indent(l) == ei && l ~ /^[ \t]*"[0-9]+"[ \t]*:[ \t]*\{/) {
            no++; os[no] = g; ok[no] = keyof(l); oe[no] = 0; cur = no
        }
        if (cur > 0 && indent(l) == ei) {
            l2 = l; sub(/^[ \t]+/, "", l2)
            if (l2 == "}" || l2 == "},") oe[cur] = g
        }
    }
    if (no == 0 || gn < 3) {
        for (g = 1; g <= gn; g++) emit(grp[g])
        return
    }
    for (k = 1; k <= no; k++) present[ok[k]] = 1
    for (ti = 1; ti <= nt; ti++) if (!(TI[ti] in present)) ADD[++nn] = TI[ti]
    for (k = 1; k <= no; k++) {
        txt = ""
        for (g = os[k]; g <= oe[k]; g++) txt = txt grp[g] "\n"
        nz[k] = (txt ~ /"(frameInsert|fi)"[ \t]*:[ \t]*[1-9]/) ? 1 : 0
    }
    if (nn == 0) {
        for (g = 1; g <= gn; g++) emit(grp[g])
        return
    }
    mode_ins = (curmode == "frameFirst" || curmode == "frameEr" || curmode == "frameSr")

    emit(grp[1])
    for (k = 1; k <= no; k++) {
        for (g = os[k]; g <= oe[k]; g++) {
            l = grp[g]
            if (g == oe[k]) l = addcomma(l)
            emit(l)
        }
    }
    for (a = 1; a <= nn; a++) {
        tk = ADD[a]
        best = 0; bestdiff = 1e9; bv = 1e9
        for (k = 1; k <= no; k++) {
            if (mode_ins && !nz[k]) continue
            diff = absd(ok[k] + 0, tk + 0)
            if (diff < bestdiff || (diff == bestdiff && (ok[k] + 0) < bv)) {
                bestdiff = diff; best = k; bv = ok[k] + 0
            }
        }
        if (best == 0) {
            for (k = 1; k <= no; k++) {
                diff = absd(ok[k] + 0, tk + 0)
                if (diff < bestdiff || (diff == bestdiff && (ok[k] + 0) < bv)) {
                    bestdiff = diff; best = k; bv = ok[k] + 0
                }
            }
        }
        for (g = os[best]; g <= oe[best]; g++) {
            l = grp[g]
            if (g == os[best]) sub(/"[0-9]+"[ \t]*:/, "\"" tk "\":", l)
            if (g == oe[best]) l = (a < nn ? addcomma(l) : decomma(l))
            emit(l)
        }
    }
    emit(grp[gn])
    expanded += nn
}

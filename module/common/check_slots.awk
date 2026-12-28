
function cnt(s, ch,    i, n) { n=0; for(i=1;i<=length(s);i++) if(substr(s,i,1)==ch) n++; return n }
function striped(s,    out,i,c,q,e) {
    out=""; q=0; e=0
    for(i=1;i<=length(s);i++){ c=substr(s,i,1)
        if(q){ if(e) e=0; else if(c=="\\") e=1; else if(c=="\"") q=0 }
        else { if(c=="\"") q=1; else out=out c } }
    return out
}
function keyof(l,    k) { k=l; sub(/^[^"]*"/,"",k); sub(/".*$/,"",k); return k }
function adep(s) { return cnt(striped(s),"[")-cnt(striped(s),"]") }
function odep(s) { return cnt(striped(s),"{")-cnt(striped(s),"}") }

BEGIN {
    nk = split(KEYS, K, " ")
    for (i=1;i<=nk;i++) want[K[i]] = 1
    if (PKG == "" || nk == 0) { print "MISS <参数缺失>"; exit }
}
{ L[NR]=$0; sub(/\r$/,"",L[NR]) }
END {
    N=NR
    for (i=1;i<=N;i++) {
        if (L[i] !~ /"[a-zA-Z0-9_]+"[ \t]*:[ \t]*[\[{]/) continue
        k = keyof(L[i])
        if (!(k in want) || (k in done)) continue
        done[k]=1
        squ = (L[i] ~ /"[ \t]*:[ \t]*\[/)
        d = squ ? adep(L[i]) : odep(L[i])
        txt = L[i]; j=i
        while (d>0 && j<N) {
            j++; txt = txt "\n" L[j]
            d = d + (squ ? adep(L[j]) : odep(L[j]))
        }
        if (index(txt, "\"" PKG "\"") == 0) miss[k]=1
        i = j
    }
    if (MODE=="gman") {
        hasblk=0; hasres=0
        for (i=1;i<=N;i++) {
            if (L[i] ~ /"[ \t]*:[ \t]*\{/ && index(L[i], "\"" PKG "\"") > 0) hasblk=1
            if (index(L[i], "\"resv1\"") > 0 && index(L[i], PKG) > 0) hasres=1
        }
        if (!hasblk) miss["<精确块>"]=1
        if (CHAIN=="2.0" && !hasres) miss["<resv1>"]=1
    }
    hit=0
    for (k in done) if (!(k in miss)) hit++
    if (hit < 5) print "MISS <关键键命中过少:" hit ">"
    for (k in miss) print "MISS " k
}

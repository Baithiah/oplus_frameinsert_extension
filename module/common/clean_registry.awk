function keyname(l, t) { t = l; sub(/^.*name="/, "", t); sub(/".*$/, "", t); return t }
{ L[NR]=$0; K[keyname($0)]=1 }
END {
    nd = split(drops, DP, " "); ns = split(siblings, SP, " ")
    for (i=1; i<=NR; i++) {
        kn = keyname(L[i])
        for (d=1; d<=nd; d++) {
            if (DP[d] == "" || kn == DP[d]) continue
            pos = index(kn, DP[d]); if (pos == 0) continue
            for (s=1; s<=ns; s++) {
                sib = substr(kn,1,pos-1) SP[s] substr(kn,pos+length(DP[d]))
                if (sib in K) { drop[i]=1; npurge++; break }
            }
        }
    }
    for (i=1; i<=NR; i++) if (!(i in drop)) print L[i]
    if (npurge > 0) print "PURGE " npurge > "/dev/stderr"
}

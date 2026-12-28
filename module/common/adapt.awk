
function cnt(s, ch,    i, n) { n=0; for(i=1;i<=length(s);i++) if(substr(s,i,1)==ch) n++; return n }
function striped(s,    out,i,c,q,e) {
    out=""; q=0; e=0
    for(i=1;i<=length(s);i++){ c=substr(s,i,1)
        if(q){ if(e) e=0; else if(c=="\\") e=1; else if(c=="\"") q=0 }
        else { if(c=="\"") q=1; else out=out c } }
    return out
}
function indent(s,    m) { m=s; sub(/[^ \t].*$/,"",m); return m }
function rtrim(s) { sub(/[ \t\r]+$/,"",s); return s }
function addcomma(s) { s=rtrim(s); if(substr(s,length(s),1)!=",") s=s ","; return s }
function keyof(line,    k) { k=line; sub(/^[^"]*"/,"",k); sub(/".*$/,"",k); return k }
function load_tpl(file, arr,    n, l) { n=0; while((getline l < file)>0){ sub(/\r$/,"",l); arr[++n]=l } close(file); return n }

BEGIN {
    if (MODE=="graphic") {
        split("coolex_white_list coolex_white_list_v2 default_vulkan_list ror_white_list vrs_white_list edr3_white_list edr3_white_list_v2 dapr_white_list_v2 gcd_white_list ofrc_2_0_white_list ofrc_1_0_white_list osr_1_0_white_list osr_2_0_white_list sys_coolex_gamedata_common_memc sys_coolex_gamedata_common_osr2d sys_coolex_gamedata_common_vulkan_memc", req, " ")
        NRQ=16
    } else {
        split("coolex_white_list ror_white_list vrs_white_list edr3_white_list iqafrf_white_list", req, " ")
        NRQ=5
        if (TPL2!="") TN2=load_tpl(TPL2,T2)
        if (TPL1!="") TN1=load_tpl(TPL1,T1)
    }
    for(i=1;i<=NRQ;i++) need[req[i]]=1
    depth=0; in_box=0; box_depth=-1; bn=0
}

function emit_box(closeline,    k,i,last,tmp,nk,ind,j) {
    nk=0
    for (k in need) if (!(k in seen)) bk[++nk]=k
    if (nk>0) {
        last=bn
        while(last>=1){ tmp=box[last]; gsub(/[ \t\r]/,"",tmp); if(tmp!="") break; last-- }
        if(last>=1) box[last]=addcomma(box[last])
    }
    ind=indent(box[1]) "    "
    for(i=1;i<=bn;i++){
        if(nk>0 && i==last+1) for(j=1;j<=nk;j++){ print ind "\"" bk[j] "\": ["; print ind "]" (j<nk ? "," : "") }
        print box[i]
    }
    if(last==bn && nk>0) for(j=1;j<=nk;j++){ print ind "\"" bk[j] "\": ["; print ind "]" (j<nk ? "," : "") }
    print closeline
}

function emit_fq(closeline,    i,j,k,last,tmp,nk,ind,d,started,fqc_close,tt,oo,cc,insert,ni) {
    nk=0
    for (k in need2) if (!(k in seen2)) fk[++nk]=k
    if (nk>0) {
        last=fn
        while(last>=1){ tmp=fbuf[last]; gsub(/[ \t\r]/,"",tmp); if(tmp!="") break; last-- }
        if(last>=1) fbuf[last]=addcomma(fbuf[last])
        ind=indent(fbuf[1]) "    "
        ni=0
        for(i=1;i<=fn;i++){
            ni++; nb[ni]=fbuf[i]
            if(i==last) for(j=1;j<=nk;j++){ ni++; nb[ni]=ind "\"" fk[j] "\": " need2[fk[j]] (j<nk ? "," : "") }
        }
        fn=ni; for(i=1;i<=fn;i++) fbuf[i]=nb[i]
    }

    fqc_close=0; d=0; started=0
    for(i=1;i<=fn;i++){
        tt=striped(fbuf[i]); oo=cnt(tt,"{"); cc=cnt(tt,"}")
        if(!started && fbuf[i] ~ /"frameQualityConfig"[ \t]*:[ \t]*\{/){ started=1; d=oo-cc; continue }
        if(started){ d+=oo-cc; if(d<=0){ fqc_close=i; break } }
    }

    insert=0
    if (MODE=="gman" && fqc_close>0) {
        has2=0; has1=0
        for(i=1;i<=fn;i++){
            if(fbuf[i] ~ /"(com\.miHoYo\.Yuanshen|com\.netease\.nshm)"[ \t]*:[ \t]*\{/) has2=1
            if(fbuf[i] ~ /"com\.tencent\.tmgp\.pubgmhd"[ \t]*:[ \t]*\{/) has1=1
        }
        if(!has2 && TN2>0) need_t2=1
        if(!has1 && TN1>0) need_t1=1
        insert=need_t2+need_t1
        if(insert>0){
            last=fqc_close-1
            while(last>=1){ tmp=fbuf[last]; gsub(/[ \t\r]/,"",tmp); if(tmp!="") break; last-- }
            if(last>=1) fbuf[last]=addcomma(fbuf[last])
        }
    }

    for(i=1;i<=fn;i++){
        if(insert>0 && i==last+1){
            nleft=insert
            if(need_t1){
                for(j=1;j<=TN1;j++){
                    ol=T1[j]
                    if(j==TN1){ ol=rtrim(ol); if(nleft>1) ol=ol "," }
                    print ol
                }
                nleft--
            }
            if(need_t2){
                for(j=1;j<=TN2;j++){
                    ol=T2[j]
                    if(j==TN2){ ol=rtrim(ol); if(nleft>1) ol=ol "," }
                    print ol
                }
                nleft--
            }
        }
        print fbuf[i]
    }
    print closeline
}

{
    sub(/\r$/,"")
    line=$0
    t=striped(line)
    o=cnt(t,"{"); c=cnt(t,"}")

    if (line ~ /"[a-zA-Z0-9_]+"[ \t]*:/) {
        k=keyof(line)
        if (k in need) seen[k]=1
        if (MODE=="gman" && in_fq && (k in need2)) seen2[k]=1
    }

    if (MODE=="gman" && !in_fq && line ~ /"frameQuality"[ \t]*:[ \t]*\{/) {
        in_fq=1; fq_depth=depth+o-c; fn=1; fbuf[1]=line
        need2["frameQualityConfig"]="{}"; need2["resv1"]="\"\""
        depth=depth+o-c; next
    }
    if (in_fq) {
        depth=depth+o-c
        if (depth<fq_depth) { emit_fq(line); in_fq=0; fn=0 }
        else fbuf[++fn]=line
        next
    }

    if (!in_box && line ~ /"colorx"[ \t]*:[ \t]*\{/) {
        in_box=1; box_depth=depth+o-c; bn=1; box[1]=line
        depth=depth+o-c; next
    }
    if (in_box) {
        if ((depth+o-c)<box_depth) { emit_box(line); in_box=0; bn=0; depth=depth+o-c; next }
        box[++bn]=line
        depth=depth+o-c
        next
    }

    print line
    depth=depth+o-c
}

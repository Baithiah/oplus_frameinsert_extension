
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
function load(file, arr,    n, l) { n=0; while((getline l < file)>0){ sub(/\r$/,"",l); arr[++n]=l } close(file); return n }

function in_array_key(file_arr, n, keys, pkg,    i,j,ks,k,d,txt,hit) {
    ks=split(keys,KK," "); hit=0
    for(i=1;i<=n && !hit;i++){
        if(file_arr[i] !~ /"[ \t]*:[ \t]*\[/) continue
        k=keyof(file_arr[i])
        for(j=1;j<=ks;j++) if(k==KK[j]){
            d=adep(file_arr[i]); txt=file_arr[i]; jj=i
            while(d>0 && jj<n){ jj++; txt=txt "\n" file_arr[jj]; d=d+adep(file_arr[jj]) }
            if(index(txt,"\"" pkg "\"")>0) hit=1
            break
        }
    }
    return hit
}

BEGIN {
    if (PKG=="" || GF=="" || MF=="") { print "ERR 参数缺失"; exit 1 }
    ng=load(GF,G); nm=load(MF,M)
    all=""
    for(i=1;i<=ng;i++) all=all G[i] "\n"
    for(i=1;i<=nm;i++) all=all M[i] "\n"
    if (index(all, "\"" PKG "\"")==0) { print "2.0 新建"; exit 0 }

    shape=""
    for(i=1;i<=nm && shape=="";i++){
        if(M[i] ~ /"[ \t]*:[ \t]*\{/ && index(M[i],"\"" PKG "\"")>0){
            d=odep(M[i]); txt=M[i]; j=i
            while(d>0 && j<nm){ j++; txt=txt "\n" M[j]; d=d+odep(M[j]) }
            if(index(txt,"\"frameEr\"")>0) shape="2.0"
            else if(index(txt,"\"frameFirst\"")>0) shape="1.0"
        }
    }
    K20="ofrc_2_0_white_list osr_2_0_white_list gcd_white_list dapr_white_list_v2 default_vulkan_list"
    K10="ofrc_1_0_white_list osr_1_0_white_list"
    a20=in_array_key(G,ng,K20,PKG)
    a10=in_array_key(G,ng,K10,PKG)

    if (shape=="2.0" || a20) ch="2.0"
    else if (shape=="1.0" || a10) ch="1.0"
    else ch="2.0"   # 只有零散名单、无明确 1.0 准入 → 按新链补全
    print ch " 补全"
}

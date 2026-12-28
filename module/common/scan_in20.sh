#!/system/bin/sh
BIN="${0%/*}/comb-scan"
F="$1"; shift
if [ -x "$BIN" ] && "$BIN" in20 "$F" "$@" 2>/dev/null; then exit 0; fi
for p in "$@"; do
    N=$(awk -v PKG="$p" 'function strip(s,out,i,c,q,e){out="";q=0;e=0;for(i=1;i<=length(s);i++){c=substr(s,i,1);if(q){if(e)e=0;else if(c=="\\")e=1;else if(c=="\"")q=0}else{if(c=="\"")q=1;else out=out c}}return out}
    function cnt(s,ch,i,n){n=0;for(i=1;i<=length(s);i++)if(substr(s,i,1)==ch)n++;return n}
    BEGIN{d=0;in20=0;n=0}
    {t=strip($0);if(!in20&&t~/"(ofrc_2_0_white_list|osr_2_0_white_list|gcd_white_list|dapr_white_list_v2|default_vulkan_list)"[ \t]*:[ \t]*\[/)in20=1;if(in20&&index($0,PKG)>0)n++;if(in20){d=d+cnt(t,"[")-cnt(t,"]");if(d<=0)in20=0}}
    END{print n+0}' "$F" 2>/dev/null)
    echo "$p ${N:-0}"
done

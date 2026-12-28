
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
function indent(s,    m) { m = s; sub(/[^ \t].*$/, "", m); return m }
function rtrim(s) { sub(/[ \t\r]+$/, "", s); return s }
function addcomma(s) { s = rtrim(s); if (substr(s, length(s), 1) != ",") s = s ","; return s }

BEGIN {
    REF = "com.tencent.tmgp.pubgmhd"
    if (PKGS != "") np = split(PKGS, T, " ")
    else exit 9   # 包名唯一来源为 packages.txt
    if (MODE == "graphic") {
        strk["coolex_white_list"] = 1
        strk["ror_white_list"] = 1
        strk["vrs_white_list"] = 1
        strk["edr3_white_list"] = 1
        strk["sys_coolex_gamedata_common_memc"] = 1
        strk["sys_coolex_gamedata_common_osr2d"] = 1
        objk["coolex_white_list_v2"] = 1
        barek["ofrc_1_0_white_list"] = 1
        barek["osr_1_0_white_list"] = 1
    } else {
        strk["coolex_white_list"] = 1
        strk["ror_white_list"] = 1
        strk["vrs_white_list"] = 1
        strk["edr3_white_list"] = 1
        strk["iqafrf_white_list"] = 1
    }
    if (PRESCAN != "") {
        while ((getline pl < PRESCAN) > 0)
            for (j = 1; j <= np; j++)
                if (pl ~ /"[ \t]*:[ \t]*\{/ && index(pl, "\"" T[j] "\"") > 0) have_blk[j] = 1
        close(PRESCAN)
    }
    in_arr = 0; n = 0; bd = 0; added = 0; blk_added = 0
}

function flush_arr(    i, k, q, txt, ind, ei, last, body, s, nadd, items) {
    txt = ""
    for (i = 1; i <= n; i++) txt = txt buf[i] "\n"
    nadd = 0
    for (q = 1; q <= np; q++)
        if (index(txt, "\"" T[q] "\"") == 0) items[++nadd] = q
    if (nadd == 0) { for (i = 1; i <= n; i++) print buf[i]; return }

    ind = indent(buf[1]); ei = ind "    "
    last = n - 1
    while (last > 1) { body = buf[last]; gsub(/[ \t\r]/, "", body); if (body != "") break; last-- }
    if (substr(rtrim(buf[last]), length(rtrim(buf[last])), 1) != "," && \
        substr(rtrim(buf[last]), length(rtrim(buf[last])), 1) != "[") buf[last] = addcomma(rtrim(buf[last]))

    for (i = 1; i <= last; i++) print buf[i]
    for (k = 1; k <= nadd; k++) {
        q = items[k]
        if (arr_kind == "obj")
            s = ei "{\n" ei "    \"pkg\": \"" T[q] "\",\n" ei "    \"graphic_api\": \"gles\"\n" ei "}"
        else if (arr_kind == "bare")
            s = ei "{\n" ei "    \"pkg\": \"" T[q] "\"\n" ei "}"
        else
            s = ei "\"" T[q] "\""
        print s (k < nadd ? "," : "")
        added++
    }
    for (i = last + 1; i <= n; i++) print buf[i]
}

{
    sub(/\r$/, "")
    line = $0
    t = strip(line)

    if (in_arr) {
        buf[++n] = line
        bd = bd + cnt(t, "[") - cnt(t, "]")
        if (bd <= 0) { flush_arr(); in_arr = 0; n = 0; arr_kind = "" }
        next
    }

    if (!in_arr && line ~ /"[a-z0-9_]+"[ \t]*:[ \t]*\[/) {
        key = line; sub(/^[^"]*"/, "", key); sub(/".*$/, "", key)
        if ((key in strk) || (key in objk) || (key in barek)) {
            in_arr = 1; n = 1; buf[1] = line
            arr_kind = ((key in objk) ? "obj" : ((key in barek) ? "bare" : "str"))
            bd = cnt(t, "[") - cnt(t, "]")
            if (bd <= 0) { flush_arr(); in_arr = 0; n = 0; arr_kind = "" }
            next
        }
    }

    if (MODE != "graphic" && line ~ /"com\.tencent\.tmgp\.pubgmhd"[ \t]*:[ \t]*\{/) {
        bn = 1; bb[1] = line; bdep = cnt(t, "{") - cnt(t, "}")
        while (bdep > 0 && (getline nl) > 0) {
            sub(/\r$/, "", nl)
            bb[++bn] = nl
            bdep = bdep + cnt(strip(nl), "{") - cnt(strip(nl), "}")
        }
        nneed = 0
        for (q = 1; q <= np; q++) if (!have_blk[q]) need[++nneed] = q
        if (nneed == 0) {
            for (i = 1; i <= bn; i++) print bb[i]
            blk_added = 1
            next
        }
        bb[bn] = addcomma(bb[bn])
        for (i = 1; i <= bn; i++) print bb[i]
        for (k = 1; k <= nneed; k++) {
            q = need[k]
            for (i = 1; i <= bn; i++) {
                ol = bb[i]
                if (i == 1) sub(/"com\.tencent\.tmgp\.pubgmhd"/, "\"" T[q] "\"", ol)
                if (i == bn && k == nneed) ol = rtrim(ol)
                print ol
            }
        }
        blk_added = 1
        next
    }

    print line
}
END {
    if (in_arr) flush_arr()
    if (MODE != "graphic" && !blk_added) exit 2
}

function count_char(str, ch,    i, cnt) {
    cnt = 0
    for (i = 1; i <= length(str); i++) if (substr(str, i, 1) == ch) cnt++
    return cnt
}
function strip_strings(s,    out, i, c, in_str, esc) {
    out = ""; in_str = 0; esc = 0
    for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (in_str) {
            if (esc) esc = 0
            else if (c == "\\") esc = 1
            else if (c == "\"") in_str = 0
        } else {
            if (c == "\"") in_str = 1
            else out = out c
        }
    }
    return out
}
function get_indent(s,    m) { m = s; sub(/[^ \t].*$/, "", m); return m }
function rtrim(s) { sub(/[ \t]+$/, "", s); return s }
function add_comma(s) { s = rtrim(s); if (substr(s, length(s), 1) != ",") s = s ","; return s }
function merge_resv1(val,    res, i) {
    res = val
    for (i = 1; i <= blk_count; i++)
        if (index(res, pkgs[i]) == 0) res = (res == "" ? pkgs[i] : res "," pkgs[i])
    return res
}
function out(s) {
    if (pending != "") print pending
    pending = s
}
function flush_str_array(    i, j, k, line, before_close, after_close, text, add_n, add_items, ltrim, last_idx, close_ind, elem_ind) {
    close_ind = get_indent(arr_buf[1])
    elem_ind = close_ind "\t"
    text = ""
    for (i = 1; i <= arr_n; i++) text = text arr_buf[i] "\n"
    add_n = 0
    for (j = 1; j <= pkg_count; j++)
        if (index(text, "\"" pkgs[j] "\"") == 0) add_items[++add_n] = elem_ind "\"" pkgs[j] "\""
    if (add_n == 0) {
        for (i = 1; i <= arr_n; i++) out(arr_buf[i])
        return
    }
    line = arr_buf[arr_n]
    k = 0
    for (i = length(line); i >= 1; i--) if (substr(line, i, 1) == "]") { k = i; break }
    before_close = substr(line, 1, k - 1)
    after_close = substr(line, k)
    body_empty = text
    sub(/^[^\[]*\[/, "", body_empty)
    sub(/\][^\]]*$/, "", body_empty)
    gsub(/[ \t\n\r]/, "", body_empty)
    if (body_empty == "") {
        for (i = 1; i < arr_n; i++) out(arr_buf[i])
        for (j = 1; j <= add_n; j++) out(add_items[j] (j < add_n ? "," : ""))
        out(close_ind after_close)
        patched_lists++
        return
    }
    ltrim = before_close; gsub(/[ \t]/, "", ltrim)
    if (ltrim != "") {
        for (i = 1; i < arr_n; i++) out(arr_buf[i])
        out(add_comma(before_close))
    } else {
        last_idx = arr_n - 1
        while (last_idx > 1) { ltrim = arr_buf[last_idx]; gsub(/[ \t]/, "", ltrim); if (ltrim != "") break; last_idx-- }
        for (i = 1; i < last_idx; i++) out(arr_buf[i])
        out(add_comma(arr_buf[last_idx]))
        for (i = last_idx + 1; i < arr_n; i++) out(arr_buf[i])
    }
    for (j = 1; j <= add_n; j++) out(add_items[j] (j < add_n ? "," : ""))
    out(close_ind after_close)
    patched_lists++
}
function flush_arr() {
    if (arr_kind == "str") flush_str_array()
    else if (arr_kind ~ /^obj:/) flush_objcopy(substr(arr_kind, 5))
}
function flush_objcopy(key,    i, j, k, kk, line, before_close, after_close, close_ind, elem_ind, text, st, o, c, bd, tpl_s, tpl_e, add_n, done, ol, m, tpl, ltrim, last_idx) {
    close_ind = get_indent(arr_buf[1])
    elem_ind = close_ind "\t"
    text = ""
    for (i = 1; i <= arr_n; i++) text = text arr_buf[i] "\n"
    bd = 0; tpl_s = 0; tpl_e = 0
    for (i = 1; i <= arr_n; i++) {
        st = strip_strings(arr_buf[i])
        o = count_char(st, "{"); c = count_char(st, "}")
        if (tpl_s == 0 && o > 0) tpl_s = i
        if (tpl_s > 0) { bd += o - c; if (bd <= 0) { tpl_e = i; break } }
    }
    add_n = 0
    for (j = 1; j <= pkg_count; j++)
        if (index(text, "\"" key "\": \"" pkgs[j] "\"") == 0) add_n++
    if (add_n == 0 || tpl_s == 0) {
        for (i = 1; i <= arr_n; i++) out(arr_buf[i])
        return
    }
    m = 0
    for (i = tpl_s; i <= tpl_e; i++) {
        ol = arr_buf[i]
        if (i == tpl_s) sub(/^.*\{/, elem_ind "{", ol)
        if (i == tpl_e) {
            kk = 0
            for (j = 1; j <= length(ol); j++) if (substr(ol, j, 1) == "]") { kk = j; break }
            if (kk > 0) ol = substr(ol, 1, kk - 1)
            ol = rtrim(ol)
            sub(/,$/, "", ol)
        }
        tpl[++m] = ol
    }
    line = arr_buf[arr_n]
    k = 0
    for (i = length(line); i >= 1; i--) if (substr(line, i, 1) == "]") { k = i; break }
    before_close = substr(line, 1, k - 1)
    after_close = substr(line, k)
    if (rtrim(before_close) != "") {
        for (i = 1; i < arr_n; i++) out(arr_buf[i])
        out(add_comma(before_close))
    } else {
        last_idx = arr_n - 1
        while (last_idx > 1) { ltrim = arr_buf[last_idx]; gsub(/[ \t]/, "", ltrim); if (ltrim != "") break; last_idx-- }
        for (i = 1; i < last_idx; i++) out(arr_buf[i])
        out(add_comma(rtrim(arr_buf[last_idx])))
        for (i = last_idx + 1; i < arr_n; i++) out(arr_buf[i])
    }
    done = 0
    for (j = 1; j <= pkg_count; j++) {
        if (index(text, "\"" key "\": \"" pkgs[j] "\"") > 0) continue
        done++
        for (i = 1; i <= m; i++) {
            ol = tpl[i]
            gsub("\"" key "\": \"[^\"]*\"", "\"" key "\": \"" pkgs[j] "\"", ol)
            if (i == m && done < add_n) ol = add_comma(ol)
            out(ol)
        }
    }
    out(close_ind after_close)
    patched_obj++
}

BEGIN {
    if (PKGS != "") pkg_count = split(PKGS, pkgs, " ")
    else exit 9   # 包名唯一来源为 packages.txt；缺清单直接失败
    blk_count = pkg_count
    depth = 0; in_fq = 0; fq_depth = -1; fqc_depth = -1
    bumped_top = 0; bumped_fq_ver = 0; updated_resv1 = 0; has_tpl = 0; patched_lists = 0
    in_arr = 0; arr_bdepth = 0; arr_n = 0; arr_kind = ""; patched_obj = 0
    in_other = 0; other_bd = 0; other_n = 0; injected = 0
    have[1] = 0; have[2] = 0; have[3] = 0
    if (PRESCAN != "") {
        while ((getline pl < PRESCAN) > 0) {
            if (pl ~ /"[ \t]*:[ \t]*\{/) {
                for (hi = 1; hi <= blk_count; hi++)
                    if (index(pl, "\"" pkgs[hi] "\"") > 0) have[hi] = 1
            }
        }
        close(PRESCAN)
    }
    pending = ""
}
{
    sub(/\r$/, "")
    line = $0
    stripped = strip_strings(line)
    opens = count_char(stripped, "{"); closes = count_char(stripped, "}")
    b_opens = count_char(stripped, "["); b_closes = count_char(stripped, "]")

    if (depth == 1 && !bumped_top && line ~ /"version"[ \t]*:[ \t]*[0-9]+/) {
        sub(/"version"[ \t]*:[ \t]*[0-9]+/, "\"version\": 2099010101", line)
        bumped_top = 1
    }
    if (!in_fq && line ~ /"frameQuality"[ \t]*:[ \t]*\{/) {
        in_fq = 1; fq_depth = depth + opens - closes
    }
    if (fqc_depth < 0 && line ~ /"frameQualityConfig"[ \t]*:[ \t]*\{/) {
        fqc_depth = depth + opens - closes
    }
    if (in_fq) {
        if (index(line, "\"com.miHoYo.Yuanshen\"") > 0 || index(line, "\"com.netease.nshm\"") > 0) has_tpl = 1
        if (depth == fq_depth && !bumped_fq_ver && line ~ /"version"[ \t]*:[ \t]*"[^"]*"/) {
            sub(/"version"[ \t]*:[ \t]*"[^"]*"/, "\"version\": \"2099010101\"", line)
            bumped_fq_ver = 1
        }
        if (depth == fq_depth && !updated_resv1 && line ~ /"resv1"[ \t]*:[ \t]*"[^"]*"/) {
            tmp = line
            sub(/^.*"resv1"[ \t]*:[ \t]*"/, "", tmp); sub(/".*$/, "", tmp)
            new_val = merge_resv1(tmp)
            sub(/"resv1"[ \t]*:[ \t]*"[^"]*"/, "\"resv1\": \"" new_val "\"", line)
            updated_resv1 = 1
        }
    }

    if (fqc_depth >= 0 && !in_other && !injected && depth == fqc_depth && \
        line ~ /"(com.miHoYo.Yuanshen|com.netease.nshm)"[ \t]*:[ \t]*\{/) {
        in_other = 1; other_n = 0; other_bd = 0
    }

    if (!in_arr && !in_other && \
        (line ~ /"(coolex_white_list|ror_white_list|vrs_white_list|edr3_white_list|iqafrf_white_list)"[ \t]*:[ \t]*\[/ || \
         line ~ /"sys_coolex_gamedata_[a-z0-9_]*"[ \t]*:[ \t]*\[/ || \
         line ~ /"(qcom_private_data|pkg_time_config)"[ \t]*:[ \t]*\[/)) {
        in_arr = 1; arr_n = 1; arr_buf[1] = line
        arr_bdepth = b_opens - b_closes
        if (line ~ /"qcom_private_data"/) arr_kind = "obj:pkgname"
        else if (line ~ /"pkg_time_config"/) arr_kind = "obj:pkg"
        else arr_kind = "str"
        depth = depth + opens - closes
        if (arr_bdepth <= 0) { flush_arr(); in_arr = 0; arr_n = 0; arr_kind = "" }
        next
    }
    if (in_arr) {
        arr_buf[++arr_n] = line
        arr_bdepth = arr_bdepth + b_opens - b_closes
        depth = depth + opens - closes
        if (arr_bdepth <= 0) { flush_arr(); in_arr = 0; arr_n = 0; arr_kind = "" }
        next
    }

    if (in_other) {
        other_buf[++other_n] = line
        other_bd = other_bd + opens - closes
        if (other_bd <= 0) {
            in_other = 0
            need = 0
            for (pi = 1; pi <= blk_count; pi++) if (!have[pi]) need++
            if (need == 0) {
                for (bi = 1; bi <= other_n; bi++) out(other_buf[bi])
                injected = 1
            } else {
                for (bi = 1; bi < other_n; bi++) out(other_buf[bi])
                out(add_comma(other_buf[other_n]))
                done = 0
                for (pi = 1; pi <= blk_count; pi++) {
                    if (have[pi]) continue
                    done++
                    for (bi = 1; bi <= other_n; bi++) {
                        ol = other_buf[bi]
                        if (bi == 1) sub(/"(com.miHoYo.Yuanshen|com.netease.nshm)"/, "\"" pkgs[pi] "\"", ol)
                        if (bi == other_n) ol = (done < need ? add_comma(ol) : rtrim(ol))
                        out(ol)
                    }
                }
                injected = 1
            }
        }
    } else {
        out(line)
    }

    depth = depth + opens - closes
    if (in_fq && depth < fq_depth) { in_fq = 0; fq_depth = -1 }
}
END {
    if (pending != "") print pending
    if (!updated_resv1) exit 3
    if (!has_tpl || !injected) exit 2
}

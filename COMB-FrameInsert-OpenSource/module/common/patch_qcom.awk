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
function flush(    i, j, k, kk, line, before_close, after_close, close_ind, elem_ind, text, st, o, c, bd, tpl_s, tpl_e, add_n, done, ol, m, tpl, ltrim, last_idx) {
    close_ind = get_indent(buf[1])
    elem_ind = close_ind "    "
    text = ""
    for (i = 1; i <= n; i++) text = text buf[i] "\n"
    bd = 0; tpl_s = 0; tpl_e = 0
    for (i = 1; i <= n; i++) {
        st = strip_strings(buf[i])
        o = count_char(st, "{"); c = count_char(st, "}")
        if (tpl_s == 0 && o > 0) tpl_s = i
        if (tpl_s > 0) { bd += o - c; if (bd <= 0) { tpl_e = i; break } }
    }
    add_n = 0
    for (j = 1; j <= pkg_count; j++) if (index(text, "\"pkgname\": \"" pkgs[j] "\"") == 0) add_n++
    if (add_n == 0) {
        for (i = 1; i <= n; i++) print buf[i]
        patched = 1
        return
    }
    if (tpl_s == 0) {
        for (i = 1; i <= n; i++) print buf[i]
        return
    }
    m = 0
    for (i = tpl_s; i <= tpl_e; i++) {
        ol = buf[i]
        if (i == tpl_s) sub(/^.*\{/, elem_ind "{", ol)
        if (i == tpl_e) {
            kk = 0
            for (j = 1; j <= length(ol); j++) if (substr(ol, j, 1) == "]") { kk = j; break }
            if (kk > 0) ol = substr(ol, 1, kk - 1)
            ol = rtrim(ol); sub(/,$/, "", ol)
        }
        tpl[++m] = ol
    }
    line = buf[n]
    k = 0
    for (i = length(line); i >= 1; i--) if (substr(line, i, 1) == "]") { k = i; break }
    before_close = substr(line, 1, k - 1)
    after_close = substr(line, k)
    if (rtrim(before_close) != "") {
        for (i = 1; i < n; i++) print buf[i]
        print add_comma(before_close)
    } else {
        last_idx = n - 1
        while (last_idx > 1) { ltrim = buf[last_idx]; gsub(/[ \t]/, "", ltrim); if (ltrim != "") break; last_idx-- }
        for (i = 1; i < last_idx; i++) print buf[i]
        print add_comma(rtrim(buf[last_idx]))
        for (i = last_idx + 1; i < n; i++) print buf[i]
    }
    done = 0
    for (j = 1; j <= pkg_count; j++) {
        if (index(text, "\"pkgname\": \"" pkgs[j] "\"") > 0) continue
        done++
        for (i = 1; i <= m; i++) {
            ol = tpl[i]
            gsub(/"pkgname": "[^"]*"/, "\"pkgname\": \"" pkgs[j] "\"", ol)
            if (i == m && done < add_n) ol = add_comma(ol)
            print ol
        }
    }
    print close_ind after_close
    patched = 1
}
BEGIN {
    if (PKGS != "") pkg_count = split(PKGS, pkgs, " ")
    else exit 9   # 包名唯一来源为 packages.txt；缺清单直接失败
    in_arr = 0; n = 0; bd = 0; patched = 0
}
{
    sub(/\r$/, "")
    stripped = strip_strings($0)
    bo = count_char(stripped, "["); bc = count_char(stripped, "]")
    if (in_arr) {
        buf[++n] = $0
        bd = bd + bo - bc
        if (bd <= 0) { flush(); in_arr = 0; n = 0 }
        next
    }
    if ($0 ~ /"qcom_private_data"[ \t]*:[ \t]*\[/) {
        in_arr = 1; n = 1; buf[1] = $0; bd = bo - bc
        if (bd <= 0) { flush(); in_arr = 0; n = 0 }
        next
    }
    print
}
END { if (!patched) exit 2 }

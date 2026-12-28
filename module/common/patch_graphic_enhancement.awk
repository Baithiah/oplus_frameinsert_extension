
function count_char(str, ch,    i, cnt) {
    cnt = 0
    for (i = 1; i <= length(str); i++) {
        if (substr(str, i, 1) == ch) cnt++
    }
    return cnt
}

function strip_strings(s,    out, i, c, in_str, esc) {
    out = ""
    in_str = 0
    esc = 0
    for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (in_str) {
            if (esc) {
                esc = 0
            } else if (c == "\\") {
                esc = 1
            } else if (c == "\"") {
                in_str = 0
            }
        } else {
            if (c == "\"") {
                in_str = 1
            } else {
                out = out c
            }
        }
    }
    return out
}

function rtrim(s) {
    sub(/[ \t]+$/, "", s)
    return s
}

function get_indent(s,    m) {
    m = s
    sub(/[^ \t].*$/, "", m)
    return m
}

function emit(s) {
    if (in_colorx) {
        cx_out[++cx_n] = s
    } else {
        print s
    }
}

function extract_json_str(line, key,    tmp) {
    if (line !~ ("\"" key "\"[ \t]*:[ \t]*\"")) return ""
    tmp = line
    sub("^.*\"" key "\"[ \t]*:[ \t]*\"", "", tmp)
    sub(/".*$/, "", tmp)
    return tmp
}

function build_obj_entry(kind, ind, pkg, api,    s, e, e60, ex) {
    if (kind == "bare") {
        return ind "{\n" ind "    \"pkg\": \"" pkg "\"\n" ind "}"
    }
    if (kind == "osr2" || kind == "dapr") {
        if (kind == "dapr") {
            if (api == "vulkan") { e = 1080; e60 = 1264; ex = 1264 }
            else { e = 900; e60 = 1080; ex = 1264 }
        } else { e = 1200; e60 = 1200; ex = 1200 }
        s = ind "{\n"
        s = s ind "    \"pkg\": \"" pkg "\",\n"
        s = s ind "    \"graphic_api\": \"" api "\",\n"
        s = s ind "    \"extreme\": " e ",\n"
        s = s ind "    \"extreme_60\": " e60 ",\n"
        s = s ind "    \"extreme_X60\": " ex "\n"
        s = s ind "}"
        return s
    }
    s = ind "{\n"
    s = s ind "    \"pkg\": \"" pkg "\",\n"
    s = s ind "    \"graphic_api\": \"" api "\"\n"
    s = s ind "}"
    return s
}

function flush_array(    i, j, k, p, a, kind, elem_ind, close_ind, add_n, add_items, present, cur_pkg, cur_api, in_obj, body_empty, last_idx, ltrim, before_close, after_close, line, arr_text) {
    if (arr_name == "default_vulkan_list" || arr_name == "coolex_white_list" || \
        arr_name == "ror_white_list" || arr_name == "vrs_white_list" || \
        arr_name == "edr3_white_list" || arr_name ~ /^sys_coolex_gamedata_/) {
        kind = "str"
    } else if (arr_name == "edr3_white_list_v2" || arr_name == "ofrc_2_0_white_list" || \
               arr_name == "coolex_white_list_v2" || arr_name == "gcd_white_list" || \
               arr_name == "osr_1_0_white_list") {
        kind = "obj_api"
    } else if (arr_name == "ofrc_1_0_white_list") {
        kind = "bare"
    } else if (arr_name == "dapr_white_list_v2") {
        kind = "dapr"
    } else if (arr_name == "osr_2_0_white_list") {
        kind = "osr2"
    } else {
        for (i = 1; i <= arr_n; i++) emit(arr_buf[i])
        return
    }

    close_ind = get_indent(arr_buf[1])
    elem_ind = close_ind "    "

    arr_text = ""
    for (i = 1; i <= arr_n; i++) {
        arr_text = arr_text arr_buf[i] "\n"
    }

    body_empty = arr_text
    sub(/^[^\[]*\[/, "", body_empty)
    sub(/\][^\]]*$/, "", body_empty)
    gsub(/[ \t\n\r]/, "", body_empty)

    add_n = 0
    if (kind == "str") {
        for (p = 1; p <= pkg_count; p++) {
            if (index(arr_text, "\"" pkgs[p] "\"") == 0) {
                add_items[++add_n] = elem_ind "\"" pkgs[p] "\""
            }
        }
    } else {
        in_obj = 0
        cur_pkg = ""
        cur_api = ""
        for (i = 1; i <= arr_n; i++) {
            line = arr_buf[i]
            if (index(line, "{") > 0) {
                in_obj = 1
                cur_pkg = ""
                cur_api = ""
            }
            if (in_obj) {
                if (extract_json_str(line, "pkg") != "") cur_pkg = extract_json_str(line, "pkg")
                if (extract_json_str(line, "graphic_api") != "") cur_api = extract_json_str(line, "graphic_api")
            }
            if (in_obj && index(line, "}") > 0) {
                if (cur_pkg != "") {
                    present[cur_pkg SUBSEP cur_api] = 1
                }
                in_obj = 0
            }
        }
        if (kind == "bare") {
            for (p = 1; p <= pkg_count; p++) {
                if (!((pkgs[p] SUBSEP "") in present)) {
                    add_items[++add_n] = build_obj_entry("bare", elem_ind, pkgs[p], "")
                }
            }
        } else {
            for (p = 1; p <= pkg_count; p++) {
                for (a = 1; a <= api_count; a++) {
                    if (!((pkgs[p] SUBSEP apis[a]) in present)) {
                        add_items[++add_n] = build_obj_entry(kind, elem_ind, pkgs[p], apis[a])
                    }
                }
            }
        }
    }
    seen_arr[arr_name] = 1

    if (add_n == 0) {
        for (i = 1; i <= arr_n; i++) emit(arr_buf[i])
        return
    }

    line = arr_buf[arr_n]
    k = 0
    for (i = length(line); i >= 1; i--) {
        if (substr(line, i, 1) == "]") {
            k = i
            break
        }
    }
    before_close = substr(line, 1, k - 1)
    after_close = substr(line, k)

    if (body_empty == "") {
        for (i = 1; i < arr_n; i++) {
            emit(arr_buf[i])
        }
        if (rtrim(before_close) != "") {
            emit(rtrim(before_close))
        }
        for (j = 1; j <= add_n; j++) {
            emit(add_items[j] (j < add_n ? "," : ""))
        }
        emit(close_ind after_close)
        return
    }

    if (arr_n == 1) {
        emit(rtrim(before_close) ",")
        for (j = 1; j <= add_n; j++) {
            emit(add_items[j] (j < add_n ? "," : ""))
        }
        emit(close_ind after_close)
        return
    }

    ltrim = before_close
    gsub(/[ \t]/, "", ltrim)
    if (ltrim != "") {
        for (i = 1; i < arr_n; i++) emit(arr_buf[i])
        before_close = rtrim(before_close)
        if (substr(before_close, length(before_close), 1) != ",") {
            before_close = before_close ","
        }
        emit(before_close)
    } else {
        last_idx = arr_n - 1
        while (last_idx > 1) {
            ltrim = arr_buf[last_idx]
            gsub(/[ \t]/, "", ltrim)
            if (ltrim != "") break
            last_idx--
        }
        for (i = 1; i < last_idx; i++) emit(arr_buf[i])
        line = rtrim(arr_buf[last_idx])
        if (substr(line, length(line), 1) != ",") {
            line = line ","
        }
        emit(line)
        for (i = last_idx + 1; i < arr_n; i++) emit(arr_buf[i])
    }

    for (j = 1; j <= add_n; j++) {
        emit(add_items[j] (j < add_n ? "," : ""))
    }
    emit(close_ind after_close)
}

function append_new_white_list(prop_name, kind, ind, add_comma,    p, a, total, idx, item) {
    cx_out[++cx_n] = ind "\"" prop_name "\": ["
    total = pkg_count * api_count
    idx = 0
    for (p = 1; p <= pkg_count; p++) {
        for (a = 1; a <= api_count; a++) {
            idx++
            item = build_obj_entry(kind, ind "    ", pkgs[p], apis[a])
            cx_out[++cx_n] = item (idx < total ? "," : "")
        }
    }
    cx_out[++cx_n] = ind "]" (add_comma ? "," : "")
}

BEGIN {
    if (PKGS != "") pkg_count = split(PKGS, pkgs, " ")
    else exit 9   # 包名唯一来源为 packages.txt；缺清单直接失败

    apis[1] = "vulkan"
    apis[2] = "gles"
    api_count = 2

    depth = 0
    in_colorx = 0
    colorx_depth = -1
    cx_n = 0
    cx_prop_ind = "            "

    in_arr = 0
    arr_bdepth = 0
    arr_name = ""
    arr_n = 0

    bumped_ver = 0
    seen_colorx = 0
    seen_ofrc2 = 0
    seen_osr2 = 0
}

{
    sub(/\r$/, "")
    line = $0
    stripped = strip_strings(line)
    opens = count_char(stripped, "{")
    closes = count_char(stripped, "}")
    b_opens = count_char(stripped, "[")
    b_closes = count_char(stripped, "]")

    if (depth == 1 && !bumped_ver && line ~ /"version"[ \t]*:[ \t]*[0-9]+/) {
        sub(/"version"[ \t]*:[ \t]*[0-9]+/, "\"version\": 2099010101", line)
        bumped_ver = 1
    }

    if (!in_colorx && line ~ /"colorx"[ \t]*:[ \t]*\{/) {
        print line
        depth = depth + opens - closes
        in_colorx = 1
        seen_colorx = 1
        colorx_depth = depth
        cx_n = 0
        cx_prop_ind = get_indent(line) "    "
        next
    }

    if (in_colorx) {
        if (!in_arr && (depth + opens - closes) < colorx_depth) {
            if (!seen_ofrc2 || !seen_osr2) {
                k = cx_n
                while (k >= 1) {
                    tmp = cx_out[k]
                    gsub(/[ \t]/, "", tmp)
                    if (tmp != "") break
                    k--
                }
                if (k >= 1) {
                    cx_out[k] = rtrim(cx_out[k])
                    last_ch = substr(cx_out[k], length(cx_out[k]), 1)
                    if (last_ch != "," && last_ch != "{") {
                        cx_out[k] = cx_out[k] ","
                    }
                }
                if (!seen_ofrc2) {
                    append_new_white_list("ofrc_2_0_white_list", "obj_api", cx_prop_ind, (!seen_osr2 ? 1 : 0))
                }
                if (!seen_osr2) {
                    append_new_white_list("osr_2_0_white_list", "osr2", cx_prop_ind, 0)
                }
            }
            for (i = 1; i <= cx_n; i++) {
                print cx_out[i]
            }
            print line
            in_colorx = 0
            colorx_depth = -1
            cx_n = 0
            depth = depth + opens - closes
            next
        }

        if (!in_arr && (line ~ /"(coolex_white_list|coolex_white_list_v2|default_vulkan_list|ror_white_list|vrs_white_list|edr3_white_list|edr3_white_list_v2|dapr_white_list_v2|gcd_white_list|ofrc_2_0_white_list|ofrc_1_0_white_list|osr_1_0_white_list|osr_2_0_white_list)"[ \t]*:[ \t]*\[/ || line ~ /"sys_coolex_gamedata_[a-z0-9_]*"[ \t]*:[ \t]*\[/)) {
            tmp = line
            sub(/^[^"]*"/, "", tmp)
            sub(/".*$/, "", tmp)
            arr_name = tmp
            if (arr_name == "ofrc_2_0_white_list") seen_ofrc2 = 1
            if (arr_name == "osr_2_0_white_list") seen_osr2 = 1
            in_arr = 1
            arr_n = 1
            arr_buf[1] = line
            arr_bdepth = b_opens - b_closes
            depth = depth + opens - closes
            if (arr_bdepth <= 0) {
                flush_array()
                in_arr = 0
                arr_n = 0
                arr_name = ""
            }
            next
        }

        if (in_arr) {
            arr_buf[++arr_n] = line
            arr_bdepth = arr_bdepth + b_opens - b_closes
            depth = depth + opens - closes
            if (arr_bdepth <= 0) {
                flush_array()
                in_arr = 0
                arr_n = 0
                arr_name = ""
            }
            next
        }

        emit(line)
        depth = depth + opens - closes
        next
    }

    print line
    depth = depth + opens - closes
}

END {
    if (!seen_colorx || !bumped_ver) exit 2
    split("coolex_white_list coolex_white_list_v2 default_vulkan_list ror_white_list vrs_white_list edr3_white_list edr3_white_list_v2 dapr_white_list_v2 gcd_white_list ofrc_2_0_white_list ofrc_1_0_white_list osr_1_0_white_list osr_2_0_white_list sys_coolex_gamedata_common_memc sys_coolex_gamedata_common_osr2d sys_coolex_gamedata_common_vulkan_memc", req, " ")
    for (i = 1; i <= 16; i++) if (!(req[i] in seen_arr)) exit 3
}

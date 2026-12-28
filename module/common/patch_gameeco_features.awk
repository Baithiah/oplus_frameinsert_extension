
BEGIN {
    split("oplus.software.display.game.hdr3.0_enable oplus.software.display.game.dapr_enable oplus.software.display.game.ofrc_enable oplus.software.display.game.osr_enable oplus.software.display.game.otsr_enable oplus.software.display.game.support_vulkan", NEED, " ")
    nn = 6
    n = 0
    FULL = 1
}

{
    sub(/\r$/, "")
    lines[++n] = $0
    for (i = 1; i <= nn; i++)
        if (index($0, NEED[i]) > 0) has[i] = 1
    if (index($0, "FEATURE_FULL_OFF") > 0) FULL = 0
}

END {
    if (n == 0) exit 1
    if (!FULL) {
        for (i = 1; i <= n; i++) print lines[i]
        exit 0
    }
    for (i = 1; i <= n; i++) {
        line = lines[i]
        if (index(line, "</oplus-config>") > 0 && !inserted) {
            for (j = 1; j <= nn; j++)
                if (!has[j]) print "    <oplus-feature name=\"" NEED[j] "\"/>"
            inserted = 1
        }
        print line
    }
    if (!inserted) exit 2
}

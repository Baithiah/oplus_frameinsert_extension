#!/system/bin/sh

LANG_SEL=zh

U() {
    case "$1:$LANG_SEL" in
      dev:*)        ui_print "- Device: $2" ;;
      nosync:zh)    ui_print "! 未检测到 /dev/oplus_sync" ;;
      nosync:en)    ui_print "! /dev/oplus_sync not found" ;;
      backup:zh)    ui_print "- 原厂备份：module/backup（另有 /data/adb/oplus_frameinsert_backup）" ;;
      backup:en)    ui_print "- OEM backup: module/backup (+ /data/adb/oplus_frameinsert_backup)" ;;
      impure:zh)    ui_print "! 严重警告：刷入时系统已被其他模块改过，备份非纯净原厂，之后还原无法回到完整原厂插帧态！建议额外备份并先跑归位包" ;;
      impure:en)    ui_print "! WARNING: system config was already modified; backup is not pure OEM. Restore cannot recover full OEM frame insert. Back up again and run the repair pack first" ;;
      autofill:zh)   ui_print "- 缺失链自动补全：已扫描原厂 2.0 名单，槽位不全的包写入清单（界面标「缺失补全·自动添加」）" ;;
      autofill:en)   ui_print "- Missing-chain autofill: OEM 2.0 packages with missing slots scanned and added" ;;
      list:zh)      ui_print "- 清单：2.0 [$2] / 1.0 [$3]" ;;
      list:en)      ui_print "- Packages: 2.0 [$2] / 1.0 [$3]" ;;
      adapt:zh)     ui_print "- 自适应层：已按本机原厂结构补齐槽位" ;;
      adapt:en)     ui_print "- Adapt layer: missing slots filled for this device" ;;
      s1:zh)        ui_print "- [1/5] 注入图形增强配置（2.0 清单同构）..." ;;
      s1:en)        ui_print "- [1/5] Patch graphic enhancement config..." ;;
      qskip:zh)     ui_print "  （本机无 qcom_private_data，跳过 GPU 档位补齐）" ;;
      qskip:en)     ui_print "  (no qcom_private_data on this device; skipped)" ;;
      s2:zh)        ui_print "- [2/5] 注入主配置（2.0 清单同构）..." ;;
      s2:en)        ui_print "- [2/5] Patch game manager config..." ;;
      s3:zh)        ui_print "- [3/5] 补齐 1.0 清单旧链（不进 2.0 新链）..." ;;
      s3:en)        ui_print "- [3/5] Complete 1.0 legacy chain..." ;;
      s4:zh)        ui_print "- [4/5] 修补能力位 ..." ;;
      s4:en)        ui_print "- [4/5] Patch feature XML ..." ;;
      s5:zh)        ui_print "- [5/5] 校验产物 ..." ;;
      s5:en)        ui_print "- [5/5] Verify output ..." ;;
      expandall:zh) ui_print "- 全表源帧率档位补齐（所有精确块）：$2" ;;
      expandall:en) ui_print "- All-block source-FPS tiers added: $2" ;;
      expandalloff:zh) ui_print "  （fps_tiers_all.txt 为 OFF/空，档位补齐已关闭）" ;;
      expandalloff:en) ui_print "  (fps_tiers_all.txt OFF/empty; tier expansion off)" ;;
      resv1:zh)     ui_print "- 原厂 2.0 适配包已补入 resv1：$2" ;;
      resv1:en)     ui_print "- OEM 2.0 packages added to resv1: $2" ;;
      resv1off:zh)  ui_print "  （resv1 官方包补齐已关闭/无原厂 2.0 名单）" ;;
      resv1off:en)  ui_print "  (OEM resv1 expansion off / no OEM 2.0 list)" ;;
      resv1val:zh)  ui_print "- 最终 resv1：$2" ;;
      resv1val:en)  ui_print "- Final resv1: $2" ;;
      slot:zh)      ui_print "  [$2] $3: $4 -> $5  [关键槽位 OK]" ;;
      slot:en)      ui_print "  [$2] $3: $4 -> $5  [slots OK]" ;;
      chain:zh)     ui_print "  1.0 链已补齐，2.0 链零污染、resv1 未含 1.0 包" ;;
      chain:en)     ui_print "  1.0 chain complete; 2.0 chain clean; resv1 has no 1.0 package" ;;
      mountfail:zh) ui_print "! 替换失败: $2，重启后兜底" ;;
      mountfail:en) ui_print "! mount failed: $2; post-fs-data will retry" ;;
      mounted:zh)   ui_print "- 三份配置已挂载" ;;
      mounted:en)   ui_print "- 3 configs mounted" ;;
      cloud:zh)     ui_print "- /data 云控列表 + 注册层已处理（按清单逐包收敛）" ;;
      cloud:en)     ui_print "- /data cloud list + registry applied per package list" ;;
      session:zh)   ui_print "- COSA 会话已复位" ;;
      session:en)   ui_print "- COSA session reset" ;;
      done1:zh)     ui_print "✓ 清单驱动(packages.txt)：已有补全 / 没有生成 / 两链各自收敛" ;;
      done1:en)     ui_print "✓ packages.txt driven: complete / generate / both chains converged" ;;
      reboot:zh)    ui_print "✓ 建议重启一次完成干净重建" ;;
      reboot:en)    ui_print "✓ Reboot once for a clean rebuild" ;;
      ksu:zh)       ui_print "! KernelSU：com.oplus.cosa 需关闭「卸载模块」，勿给 Root 权限" ;;
      ksu:en)       ui_print "! KernelSU: disable 'Unmount modules' for com.oplus.cosa" ;;
      langskip:zh)  ui_print "  ! 本机无 getevent，无法读取音量键：不停留，本次用默认/预置语言" ;;
      langskip:en)  ui_print "  ! getevent unavailable; no waiting, using default/pre-set language" ;;
      langwait:zh) ui_print "  （15 秒音量键窗口：按到即结束；无按键最多等 15 秒，不空转）" ;;
      langwait:en) ui_print "  (15s volume-key window: press ends it early; no press = at most 15s, no idle loop)" ;;
      langpre:zh)   ui_print "  ! 未读到音量键，采用刷前预置语言（无人值守刷入）：$2" ;;
      langpre:en)   ui_print "  ! No volume key detected; using pre-set language (unattended flash): $2" ;;
      lang:zh)      ui_print "✓ 本次选择：中文（Vol+ / 无按键）" ;;
      lang:en)      ui_print "✓ Selected: English (Vol-)" ;;
      langverify:zh) ui_print "✓ 字典 / 简介 / 标题 / README / 操作/复原/卸载日志 / 静态字典 已回读验证" ;;
      langverify:en) ui_print "✓ Dict, description, title, README, action/restore/uninstall logs and static dicts verified" ;;
      *)            ui_print "$1" ;;
    esac
}

pick_lang() {
    ui_print " "
    ui_print "== Language / 选择界面语言 =="
    ui_print "  Vol+ = 中文   |   Vol- = English"
    U langwait
    PRE=""
    case "${COMB_LANG:-}" in
      en|zh) PRE="$COMB_LANG" ;;
      *) [ -f /data/adb/oplus_frameinsert_backup/lang ] && \
         PRE=$(head -n 1 /data/adb/oplus_frameinsert_backup/lang 2>/dev/null) ;;
    esac
    case "$PRE" in en|zh) ;; *) PRE="" ;; esac
    EV=""
    if command -v getevent >/dev/null 2>&1; then
        TMO=""
        for t in /system/bin/timeout /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
            [ -x "$t" ] || continue
            case "$t" in
              */busybox) "$t" timeout true >/dev/null 2>&1 && { TMO="$t timeout"; break; } ;;
              *) "$t" 1 true >/dev/null 2>&1 && { TMO="$t"; break; } ;;
            esac
        done
        [ -n "$TMO" ] || { command -v timeout >/dev/null 2>&1 && TMO=timeout; }
        [ -n "$TMO" ] && $TMO 0.2 getevent -qlc 1 >/dev/null 2>&1
        KF="$MODPATH/.keys"
        : > "$KF" 2>/dev/null
        getevent -ql > "$KF" 2>/dev/null &
        KP=$!
        i=0
        while [ $i -lt 75 ]; do
            grep -qE 'KEY_VOLUME(UP|DOWN)[ \t]+DOWN' "$KF" 2>/dev/null && break
            sleep 0.2; i=$((i+1))
        done
        kill "$KP" 2>/dev/null; wait "$KP" 2>/dev/null
        EV=$(grep -m1 -oE 'KEY_VOLUME(UP|DOWN)[ \t]+DOWN' "$KF" 2>/dev/null | awk '{print $1}')
        rm -f "$KF"
    else
        U langskip
    fi
    case "$EV" in
      KEY_VOLUMEUP) LANG_SEL=zh ;;
      KEY_VOLUMEDOWN) LANG_SEL=en ;;
      *) if [ -n "$PRE" ]; then LANG_SEL=$PRE; U langpre "$PRE"; else LANG_SEL=zh; fi ;;
    esac
    U lang
}

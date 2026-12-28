COMB-欧加真插帧模块 · 1.0 Beta
从 0 开始的完整制作说明 / 运行原理 / 不可动红线
================================================

文档时间戳（内容截止）：2026-12-26 23:59:59 CST (UTC+8)
代码冻结（仅按上述设计实现与归档，无新增设计）：2026-12-28
打包生成时间戳：2026-12-28 19:52:31 CST (UTC+8)
本文件与 GitHub 开源打包 docs/ 下各章同源；本文件是唯一权威总纲。


第 0 章 · 阅读顺序与这份文档要解决的问题
------------------------------------------
本打包面向「拿到这一堆文件、从没参与过制作的人（或另一个 AI）」。目标只有一个：
不看任何聊天记录，也能知道
  (1) 最原始的输入是什么；
  (2) 这一版是怎么从那些输入做出来的；
  (3) 装上去之后系统里到底发生了什么；
  (4) 哪些地方绝对不能动，动了会出什么事故；
  (5) 怎么自己验证改得对不对。

建议顺序：本文件通读 → docs/02_从零制作指南.md → docs/03_运行原理.md →
docs/04_不可动红线.md → docs/05_文件清单.md → docs/06_验证与排障.md。

事实来源限定（沿用最原始报告的方法论）：用户报的现象、用户发的原始文件、
工作区源码、诊断快照。凡属推断，文中一律标「推断」。不补写用户没做过的操作。


第 1 章 · 模块定位与边界
------------------------
id        oplus_frameinsert_extension
name      COMB-欧加真插帧模块
version   1.0 Beta  (versionCode=100)
author    Baithiah

做什么：按「包名清单」为欧加真机型补齐游戏助手插帧所需的三份系统配置，
让原本不被原厂配置声明支持的游戏进入插帧适配名单。

三份系统配置全部从本机 /my_product 现取现改，不内置任何机型成品文件：
  G = /my_product/etc/extension/sys_graphic_enhancement_config.json  （图形增强配置）
  M = /my_product/etc/extension/sys_game_manager_config.json         （主配置）
  F = /my_product/etc/permissions/oplus.product.features_gameeco_unique.xml（能力位 XML）

不做什么：不提供驱动、内核节点、独立显示芯片、游戏内部限帧器修改、
温控策略、COSA 闭源逻辑 hook。硬件链不存在时，配置层齐也不会出帧。

硬前提：root（KernelSU / APatch / Magisk 系管理器）、/dev/oplus_sync 存在、
COSA 进程 namespace 内可见模块挂载（KSU 不要给 com.oplus.cosa 开「卸载模块」）、
生效必须重启一次。

诚实边界：配置层齐 ≠ 一定出帧；游戏内部 FPS cap、渲染管线不兼容、
温控自动关超帧，均不在覆盖范围内。「系统按版本在 my_product 与 /data 副本间
二选一」「云控运行时填充 resv1」「整块 frameQuality 校验失败后回落」均为
配置结构 + 对照实验 + 诊断快照推出的机制（推断），非反编译所得。


第 2 章 · 最原始的文件（起点）
-----------------------------
本打包 original/ 目录保存了制作起点的全部原始资料：

  original/factory/sys_game_manager_config.json         34468B, version=2025102302,
                                                        frameQuality.version=2025102302, resv1=""
  original/factory/sys_graphic_enhancement_config.json  45574B, version=2026030301
  original/factory/oplus.product.features_gameeco_unique.xml
  original/插帧模块从零成功报告.md                      最原始的事实基线与方法论
  original/提取插帧配置.sh                             纯只读提取脚本
  original/插帧配置提取工具/{dump.sh,README.txt}
  original/oem_repair_pack/{repair.sh,lib/clean_list.awk,lib/clean_registry.awk,README.txt}
                                                       /data 应急归位包

事实基线（摘自最原始报告）：
  - 诊断快照 2026-12-26 17:54:18：OnePlus PJZ110 / ColorOS 17、
    /dev/oplus_sync 存在、COSA(PID=10543) 可见挂载；db_game_database-wal
    中鸣潮 744 / toaa 720 / ig 1004 条。
  - 唯一被真机验证成功的路径 = v9.5 配置层 + 保持 /data 侧健康状态。
    v9.5 到 e244 的两份产物逐字节一致；所有「不生效」都不是配置层问题，
    而是 /data 持久状态被后续版本的全局动作破坏。
  - 逆水寒 com.netease.nshm 成功案例是槽位基准：给一个 2.0 包塞进两份
    文件的所有槽位即成功；基准为主配置 8 类槽位、图形增强 28 类槽位，
    v9.5 产物两包各 22 / 76 处，零缺口、完全同构。没改能力位 XML、没做
    hook、没做全量并集。
  - 原厂静态 resv1 为空，靠云控运行时填充（推断）。
  - 从零开始只需要做对三件事：按包名定链并写满对应槽位；挂载时机早于
    COSA 读取且 /data 侧注册/云控/能力位缓存与配置层一致；此后不再叠加
    任何会动 /data 持久状态的「保生效」动作。


第 3 章 · 目录结构（本版共 71 个文件）
-------------------------------------
顶层：
  META-INF/com/google/android/update-binary  纯模板（会被 module_installer.sh 替换）
  META-INF/com/google/android/updater-script
  module.prop                   模块元数据
  customize.sh                  装期主管线（SKIPMOUNT/POSTFSDATA/LATESTARTSERVICE）
  post-fs-data.sh               开机挂载入口
  service.sh                    开机后置任务 + 清单漂移自愈 + 清「新添加」标记
  action.sh                     管理器「操作」按钮
  uninstall.sh                  自包含卸载还原（不依赖模块目录）
  README.txt                    本文件

common/（配置生成与校验）：
  packages.txt                  唯一包名来源
  autofill.sh / autofill_scan.awk / autofill.txt / autofill_excluded.txt
                                缺失链自动补全（仅 2.0）
  derive_keys.sh / derive_keys.awk / .derived_keys（运行时生成）
                                从本机原厂动态派生实际存在的名单/表键
  detect_chain.awk / resolve_packages.sh / .chain_report
                                自动定链与报告
  adapt.awk                     自适应层：补齐本机原厂缺少的槽位结构
  tpl_2_0.json / tpl_1_0.json   精确块模板
  patch_graphic_enhancement.awk / patch_qcom.awk / patch_game_manager.awk /
  patch_ig_legacy.awk / patch_gameeco_features.awk
                                五段配置注入（顺序固定）
  patch_resv1.awk / collect_resv1.awk / resv1_official.txt
                                resv1 块级声明补齐
  expand_fps_all.awk / collect_tiers.sh / fps_tiers_all.txt
                                全表源帧率档位补齐（29 档 + 本机原厂档位）
  feature_full.txt              能力位完整性开关
  check_slots.awk / verify.sh   装期结构校验函数
  scan_counts.sh / scan_slots.sh / scan_in20.sh / scan_detect.sh / scan_audit.sh
                                Rust 批量校验包装（不可用时 awk 回退）
  comb-scan                     Rust 静态二进制（aarch64-unknown-linux-musl）
  comb-scan.rs                  源码（零第三方 crate）
  build_comb_scan.sh            单文件重编脚本
  apply.sh                      运行时重建（与装期同一套管线，失败回退）
  backup_oem.sh                 首次原厂备份
  restore.sh                    卸载 / 一键复原共用
  mount_all.sh                  三份配置 bind 挂载
  cloud_inject.sh               /data 云控列表与注册层收敛
  sync_webcfg.sh                生成 WebUI 静态资源（packages.js / diag.js）
  pkg_edit.sh                   清单写入/删除（前置写入、去重、非法包名拦截）
  async_run.sh                  后台任务派发 + 静态完成信号
  batch_apply.sh                候选包名批量写入 + 单次操作
  merge_pending.sh              持久暂存合并
  i18n.sh / set_lang.sh / msg.sh / lang.zh.js / lang.en.js / README.zh.txt /
  README.en.txt / clean_list.awk / clean_registry.awk
                                语言、文案、复原辅助
  README.zh.txt / README.en.txt 模块内双语说明

webroot/（WebUI，纯静态资源）：
  index.html / style.css / app.js / config.json
  i18n.js / lang.zh.js / lang.en.js  （256 键字典，中英/FALLBACK/HTML 全对齐）
  packages.js / diag.js              （由 sync_webcfg.sh 生成，勿手改）

运行时生成（不在打包内）：
  files/my_product/...          三份装期/生效产物（post-fs-data 挂载源）
  backup/factory/               首次刷入的原厂备份
  .applied_pkgs                 上次已生成的清单快照
  .adapt_graphic.json / .adapt_gman.json / .chain_report / .derived_keys /
  .autofill / .fresh_pkgs / .lang / .lang_epoch
  .job_<id>.{out,rc} / webroot/job_<id>.js
  .need_reboot / disable / mount.log
  /data/adb/oplus_frameinsert_backup/  持久副本（不随模块卸载删除）


第 4 章 · 从 0 制作（完整步骤）
-------------------------------
4.1 拿到原始输入
  在目标机型（或已解包的 ROM 镜像）上纯只读提取三份原厂配置：
      su -c 'sh original/提取插帧配置.sh'
  若模块已启用，取到的是补丁版；要原厂版需禁用模块 → 重启 → 再跑一次
  （输出目录标 factory）。也可用 FI_ROOT 指向解包的 ROM 目录。
  禁止在提取阶段做 umount / force-stop / pm clear / 写 /data。

4.2 建立模块骨架
  update-binary 用标准模板（权限不写在这里，会被 module_installer.sh 替换）；
  customize.sh 顶层声明：
      SKIPMOUNT=true / PROPFILE=false / POSTFSDATA=true / LATESTARTSERVICE=true
  权限与 chmod/chcon 全部写在 customize.sh 与 common/ 脚本内。

4.3 写装期主管线（customize.sh 的实际顺序，一步不能换）
  0) 依赖检查：三份原厂文件 + 全部 awk/patcher/字典/二进制/脚本齐全，缺一 abort。
  1) pick_lang：Vol+ 中文 / Vol- English，15 秒窗口，按到即结束；
     写 epoch -> set_lang.sh 切换字典、module.prop 描述、config.json 标题并逐项回读验证。
  2) 解绑三份 /my_product 挂载，露出原厂原文；删除旧 files/。
  3) backup_oem.sh 首次备份（已存在保留不动）：backup/factory/ 三份原厂静态配置、
     backup/data/ 参照镜像、packages_at_backup.txt；同一份内容另存
     /data/adb/oplus_frameinsert_backup/。若刷入时已挂载/带 2099010101 写 IMPURE 告警。
     无备份直接 abort（拒绝裸装）。
  4) merge_pending.sh（持久暂存）→ derive_keys.sh（动态派生键到 .derived_keys）
     → autofill.sh（扫描原厂 2.0 准入名单，缺槽位且不在清单/排除表者自动写 2.0 行，
     报告写 .autofill）→ resolve_packages.sh（逐行定链，生成 .chain_report；
     auto 行按原厂判定改写为 2.0/1.0）。
  5) 拆出 P2（2.0 包）、P1（1.0 包），断言两链都非空。
  6) adapt.awk 两次（MODE=graphic / gman）生成规范化输入：本机缺的名单/表补空
     结构、缺精确块时插 tpl_2_0.json / tpl_1_0.json；balance 校验。
  7) 五段注入，顺序固定：
       [1] patch_graphic_enhancement.awk  2.0 清单同构注入图形增强
       [1b] patch_qcom.awk                本机有 qcom_private_data 时补 GPU profile
       [2] patch_game_manager.awk         2.0 清单同构注入主配置
       [3] patch_ig_legacy.awk            1.0 清单照 pubgmhd 形状补旧链（图形/主各一次）
       [4] patch_gameeco_features.awk     确保 6 个关键 <oplus-feature> 声明
     三份产物 version / frameQuality.version 统一提升到 2099010101。
  8) 后处理：
       patch_resv1.awk  把本机原厂 2.0 官方适配包补进 frameQuality.resv1
       expand_fps_all.awk 给 frameQualityConfig 所有精确块补齐源帧率档
       （默认 29 档：24 30 35 40 45 48 50 55 60 65 70 72 75 80 85 90 95
        100 110 120 130 140 144 150 160 165 170 180 185，并由 collect_tiers.sh
        自动并入本机原厂精确块出现过的档位；只新增缺失键，已有键值不动）
  9) 校验：优先 scan_audit.sh → comb-scan audit（一个 Rust 进程读齐四份配置，
     完成 balance / 版本号 / 计数 / 关键槽位 / in20 全部检查，只输出错误项，
     末行 AUDIT_DONE 作为完成标记）；二进制不可用时自动回退逐包 awk 管线。
     再加断言：resv1 只含 2.0 包、1.0 精确块存在、ofrc_2_0_white_list 存在、
     frameFirst 存在、JSON balance、版本号已提升、槽位只增不减。
 10) chmod 0644 / chcon --reference 继承标签 → mount --bind 三份 →
     cloud_inject.sh 收敛 /data → 会话复位（force-stop games/cosa +
     startservice COSAService）→ 写 .applied_pkgs 快照 → sync_webcfg.sh
     生成 webroot/packages.js（含 __PKG_DATA__ / __AUTOFILL__ / __FRESH__ /
     __REPORT_DATA__）与 diag.js → 输出装期摘要。

4.4 Rust 二进制（可选但随包提供）
  rustup target add aarch64-unknown-linux-musl
  sh common/build_comb_scan.sh
  产物为静态 musl ELF，无动态依赖、无第三方 crate，Android aarch64 直接可执行。
  五种模式：counts / slots / in20 / detect / audit。二进制不可执行时
  common/scan_*.sh 全部自动回退 awk，产物逐字节一致——这是装期不失败的保险。

4.5 WebUI
  webroot/config.json 声明 kernelsu.permission.SHELL；存在 index.html 时
  管理器自动出现「WebUI」按钮。界面数据一律走 webroot/*.js 静态资源，
  不依赖 root 命令通道。字典 256 键，中英/FALLBACK/HTML 三处必须同时对齐。

4.6 打成可刷 zip
  仓库根执行 sh build.sh：把 module/ 按 zip 规范打成可刷包（zip 根即模块根，
  含 META-INF/、module.prop、customize.sh、common/、webroot/ 等）。
  刷入 → 重启一次 → 点「操作」自检。


第 5 章 · 运行原理
------------------
5.1 双链隔离（最核心的数据结构约定）
  2.0 新链：原厂两份配置里零条目的包。形状 = ofrc_2_0 双 API（gles/vulkan）、
     13+ 图形增强名单 / 数据表、frameQualityConfig 精确块（frameEr 形态）、
     resv1、主配置 8 类槽位。
  1.0 旧链：原厂已有 ofrc_1_0/osr_1_0 裸 pkg 或 *_memc 专属表的包。
     照 com.tencent.tmgp.pubgmhd 补 coolex/ror/vrs/iqafrf +
     frameFirst/imageFirst 精确块（84 叶子形态）。
  红线：1.0 包绝不进 2.0 名单、绝不进 resv1。resv1 与 frameQualityConfig
  是块级字段，一次版本下发；混进 1.0 包会整块判废，所有 2.0 包开关一起消失。
  in20() 校验正是为此存在。

5.2 生效是五级 AND，缺一环即断
  1 配置层：13 名单 + 所有 rus_file 数据表 + 精确策略块 + qcom_private_data +
     pkg_time_config + 能力位 XML；version 提到 2099010101。
  2 挂载层：post-fs-data 早于 Zygote/COSA 读取；/proc/1/mountinfo 可见；
     COSA 进程 namespace 也要可见。
  3 /data 层：云控 frame_insert_game_list、注册层、能力位缓存、数据副本。
  4 会话层：force-stop games/cosa + 拉起 COSAService。
  5 硬前提：/dev/oplus_sync、硬件链、游戏限帧器、温控、勿录屏、非游戏态开开关。

5.3 版本号 2099010101
  两份 JSON 顶层 + frameQuality.version 一起提高，让挂载版赢过云控副本。
  副作用是把云控下发通道锁住（推断）；原厂静态 resv1 为空，补丁版 resv1
  只有清单里的包，所以 restore.sh 要「见 2099010101 即跳过副本」保护原厂下发态。

5.4 开机与运行时
  post-fs-data.sh：Zygote 之前调 mount_all.sh 挂 files/ 三份配置。
  service.sh：写持久 module_dir.txt → 清 .fresh_pkgs（「新添加」标签只保留到
  下次重启）→ sync_webcfg.sh 刷新静态资源 → 等 boot_completed → 若清单与
  .applied_pkgs 不一致则 apply.sh 补生成并写 .need_reboot（Zygote 已读旧配置，
  需再重启一次）→ mount_all → cloud_inject → 能力位缓存检查 → 会话复位。
  apply.sh：与装期同一套管线（merge_pending/derive_keys/autofill/resolve/adapt/
  五段注入/档位/resv1/校验），重建 files/、即时 bind、/data 收敛、会话复位；
  先把旧 files/ 备份为 .files_prev，任何 fail() 自动回退并重新挂载。
  action.sh：「操作」按钮打印逐包自检与挂载状态；清单与 .applied_pkgs 有变动
  → 走 apply.sh 重建；无变动 → 常规会话复位。末尾明确打印「本次操作已结束」。
  restore.sh：解绑三份 → 带 2099010101 的 /data 副本覆盖回原厂版 → 云控列表
  只剔模块追加包 → 清窄判定克隆残留 → 删能力位缓存 → 拉起 COSAService；
  写 disable 标记防重启后被挂回。先停进程再写，写完不再 force-stop。
  uninstall.sh：自包含（模块目录被删也能跑），8 组核验全 [干净] 才算通过。

5.5 为什么必须重启一次
  post-fs-data 在 Zygote 之前 bind；运行时 mount --bind 改的是当前 root shell
  的命名空间，换不掉 Zygote 已持有的挂载视图。运行时生成的新配置只是「备好」。

5.6 WebUI 与后台任务（性能设计）
  清单、链报告、诊断、字典全部是 webroot/ 静态资源，页面加载不调 root 通道。
  重命令走 common/async_run.sh：WebUI 只发一条立即返回的 spawn 命令，
  真正的 action.sh / batch_apply.sh / pkg_edit.sh / restore.sh 在后台进程跑；
  完成后写 webroot/job_<id>.js（内容 window.__COMB_JOB_RC=N），
  页面用 <script> 静态资源每 180ms 探测完成，等待期零 ksu.exec 调用——
  因为 ksu.exec 是同步 Java 桥，每次调用都会冻结 WebView 渲染，旋转圈就转不动。
  静态资源不可用时才降级为 1.5s 间隔的 .job_<id>.rc 轮询，总时限 120 秒。
  加包/删包/候选提交都是「一次 spawn + 一次完成信号 + 一次刷新」：
      applyadd / applydel / batch 三种任务把写清单与 action.sh 合并进同一后台进程。
  「加入候选」只改页面内存，可连续加、可粘贴一行多个（空格/逗号/分号分隔），
  候选框可滑动、每行可删；点「确认生效」才一次性提交。
  加载弹窗在 spawn 前用 afterPaint（强制布局 → rAF → setTimeout）先上屏；
  状态条只改自身颜色、闲置动画暂停、日志增量 appendChild、定时器集中清理。

5.7 校验加速（Rust）
  原先逐包 check_slots.awk 要对 592KB 产物全量扫描 26+ 次（实测 1775ms）。
  comb-scan 一次读齐四份配置，批量完成 counts / slots / in20 / detect / audit；
  audit 只输出错误行 + AUDIT_DONE 完成标记，正常时 shell 零循环（118ms）。
  差分测试 60+18 例与 awk 输出完全一致；二进制缺失时自动回退，产物逐字节一致。
  resolve_packages.sh 逐行切字符串改 shell 内建；会话复位固定 sleep 改有界轮询。

5.8 语言与返回层级
  装期音量键选择（epoch 权威）；WebUI 本地切换优先，装期选择不被覆盖。
  三页 transform 翻页（CSS 首帧即主页，paneMain=0 / paneList=100% /
  paneInfo=200%，无过渡动画，不产生重绘闪烁）。
  返回键按 确认框 → 详情 → 第3页 → 第2页 → 第1页 逐级退，单一 history
  哨兵，栈深恒定，不会「有时一下退出、有时连退好几下」。


第 6 章 · 哪些地方不能动（红线）
--------------------------------
6.1 绝对不能动的文件/规则
  (1) 五段 patch_* awk 的注入顺序、PKGS 传参语义、只增不减原则。
  (2) 1.0/2.0 链隔离：1.0 包不得进 2.0 名单 / resv1 / 云控游戏列表；
      resv1 只放 2.0 包；in20() 断言不可删。
  (3) version/frameQuality.version 提升到 2099010101 的逻辑；
      「见 2099010101 即跳过 /data 副本」的保护不可改成无条件覆盖。
  (4) post-fs-data.sh 的挂载时机（Zygote 之前）；不得加入 sleep / setprop / 循环。
  (5) 挂载顺序与 chcon --reference 继承标签、/proc/1/mountinfo 去重。
  (6) /data 侧顺序铁律：先 force-stop games/cosa 并等真正退出，再写
      SharedPreferences，写完不再强停。进程退出时内存旧值回写会抹掉注入条目。
  (7) 备份语义：backup_oem.sh 首次备份不可跳过、已存在不可覆盖；
      restore.sh 与 uninstall.sh 的自包含结构不可改成依赖模块内脚本。
  (8) .applied_pkgs 快照语义与 action.sh 的「清单变动才重建」判定；
      不得出现「快照缺失时把当前清单补成快照再跳过重建」的写法。
  (9) 清单格式：`链号 包名`，注释以 # 开头；新包必须前置写入（注释之后、
      第一个有效行之前），这是 WebUI 置顶的唯一依据。
  (10) 装期断言全套：JSON balance、版本号、槽位只增不减、关键键命中、
       resv1 只含 2.0 包、1.0 精确块存在、frameFirst 存在。
  (11) derive_keys.sh 动态派生键（不得退回写死 14/9/7/5 键）；
       collect_tiers.sh 自动并入本机原厂档位不得删。
  (12) expand_fps_all.awk 的「从实际子项缩进推导」写法：原假设 tab 缩进，
       在空格缩进机型会静默失效，整段档位补齐不生效且无报错。
  (13) WebUI 静态资源原则：清单/诊断/字典/链报告不得改回 root 命令通道读取；
       async_run.sh 的后台化 + 静态完成信号不得改回同步 ksu.exec 长命令。
  (14) 字典一致性：lang.zh.js / lang.en.js / webroot/lang.*.js /
       app.js 的 FALLBACK / index.html 的 data-i18n 属性，256 键必须全对齐；
       set_lang.sh 的回读验证串与 dictLang() 判据必须跟随 h_add 文案。
  (15) 依赖检查清单（customize.sh 前 34 行）：新增文件必须同步加入，缺一 abort。

6.2 历史事故清单（红线由来，绝不复现）
  - pm clear com.oplus.cosa / com.oplus.games 删掉 db_game_database → 原厂识别注册全丢。
  - 按内容强覆盖 /data 下的配置副本（补丁版 resv1 只有清单里的包）→ 抹掉原厂适配声明。
  - 无条件删 prop_and_oplus_feature_sp.xml / 双遍 force-stop → 打断 COSA 云控同步。
  - 把 set_perm 写进 update-binary（会被 module_installer.sh 替换）。
  - 自造 "*" / default 通配键、凭空编 qcom_private_data protobuf 或 extreme 档数值。
  - 全局并集注入（70 包名 / ofrc_2_0 双 API 140 条）→ 过度设计，成功案例不需要。

6.3 可以改的地方
  common/packages.txt（唯一包名来源，但必须按 6.1(9) 格式前置写入）；
  四个独立开关（autofill.txt / fps_tiers_all.txt / resv1_official.txt /
  feature_full.txt，写单独一行 OFF 关闭，互不依赖，可分别做单变量对照）；
  WebUI 文案字典（但必须四处同步）；comb-scan.rs 的算法优化（须通过差分测试）。


第 7 章 · 使用说明
------------------
刷入本 zip → 重启一次 → 打开模块卡片「WebUI」。
  第 1 页 主页：界面语言 / 添加包名（候选框）/ 输出终端（含「立即重启生效」）/
                原厂备份与复原。
  第 2 页 包名列表：可滑动长列表，逐行删除。
  第 3 页 模块信息：路径、备份、目录内容、说明与边界。
加包名：选链型（默认 2.0 高成功 / 尝试 1.0 兜底项）→ 输入包名 →
「加入候选」（可连续加或粘贴一行多个）→ 「确认生效」一次性提交 →
状态条「✓ 已生成 N 个包 · 需重启一次」→ 点输出终端框内的「立即重启生效」。
候选未提交时点重启会被拦下提示。
「详情」是页面内面板（10 个分区），不倒进终端；终端下挂 详情/确认生效/复制日志。
「一键复原到原厂态」= restore.sh；「撤销复原」= 删 disable 标记。
管理器「操作」按钮 = action.sh，末尾打印「本次操作已结束」与退出提示
（退出按钮由管理器窗口提供，模块不提供）。


第 8 章 · 验证（改完必须跑）
----------------------------
  装期双路径：comb-scan 可用（Rust）/ 不可用（awk 回退）两条路径 rc=0，
              三份产物逐字节一致。
  端到端：装期 → batch 加两包 → action → applydel 删一包 → action，
          全 rc=0；核对 packages.txt / webroot/packages.js / resv1 /
          frameQualityConfig 精确块 / __REPORT_DATA__ / __FRESH__。
  开机：service.sh 后 .fresh_pkgs 清除、__FRESH__ 为空、包仍在清单。
  DOM 双语：按钮绑定、首帧 pane、候选增删、批量 spawn、等待期零 root 命令、
          返回层级、加载弹窗、英文装期。
  Rust 差分：counts / slots / in20 / detect 与 awk 输出逐例一致（60+18 例），
          负向测试（故意删键）必须报 MISS。
  字典：256 键中英 / FALLBACK / HTML 全对齐，JS 与 sh 语法全过。
  卸载：模块目录完整 / common 下 .sh 全删 / 模块目录整个删掉（保留持久备份）
        三场景，全 [干净]。
  语法：node --check 全部 .js；sh -n 全部 .sh；zip -T。
  真机速查：
      grep sys_game_manager_config.json /proc/1/mountinfo
      grep 2099010101 /my_product/etc/extension/sys_game_manager_config.json
      grep -oF com.kurogame.mingchao /my_product/etc/extension/sys_game_manager_config.json | wc -l
      cat /data/adb/modules/oplus_frameinsert_extension/mount.log
  症状速查见 docs/06_验证与排障.md；/data 全局状态损坏时唯一解是
  original/oem_repair_pack/repair.sh 归位，不是出新模块。


第 9 章 · 开源与许可
--------------------
本打包按 GitHub 仓库结构组织：
  README.md              仓库首页（本文件的索引版）
  LICENSE                GPL-3.0（全文）
  .gitignore / VERSION / TIMESTAMP.md / build.sh / CHANGELOG.md
  module/                可刷模块完整源码（与本 zip 内容一致）
  original/              最原始输入与事实基线
  docs/                  分章细化文档
把仓库根目录推到 GitHub 即可开源；sh build.sh 生成可刷 zip。

时间戳与截止声明：
  文档时间戳（内容截止）：2026-12-26 23:59:59 CST (UTC+8)
  本文件所述设计、原始资料、事实基线、红线，范围截至该时刻；
  2026-12-26 之后仅有按既定设计的实现、回归与打包动作，无新增设计。
  打包生成时间戳：2026-12-28 19:52:31 CST (UTC+8)。

老边界不变：生效仍需重启一次；配置层齐 ≠ 一定出帧；
硬件链、游戏限帧器、温控不在模块覆盖范围内。

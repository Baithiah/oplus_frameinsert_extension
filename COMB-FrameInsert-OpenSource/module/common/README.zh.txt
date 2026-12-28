COMB-欧加真插帧模块 · 1.0 Beta
================================
按 packages.txt 定链注入插帧配置，全表补齐源帧率档位、恢复原厂 resv1；
首次刷入备份原厂，卸载还原。此模块适用于有独立显示芯片的手机和不支持
GPU 插帧的游戏，让游戏获得游戏助手插帧。需欧加真机型有插帧硬件链。


一、怎么用
----------
1. 刷入：每次装期都由音量键选「Vol+ = 中文 | Vol- = English」，15 秒窗口、
   按到即结束；无按键最多等 15 秒、不空转，之后默认中文。没有 getevent / 没有
   可用音量键的设备不会停留：明确打印后走默认，或采用刷前预置（无人值守刷入）：
   COMB_LANG=zh|en 环境变量，或刷前写 /data/adb/oplus_frameinsert_backup/lang
   一行 zh/en。选完写字典与静态字典、简介、标题、README、语言标记并逐项
   回读验证，不一致直接 abort，保证本次选择确实生效。
2. 重启一次。
3. 加游戏：管理器卡片「WebUI」→ 输入包名 → 点「生效」→「立即重启生效」。
   界面只有两个选项：「默认 2.0 高成功」与「尝试 1.0 兜底项」。
   装期与「生效」会自动扫描原厂 2.0 链，把准入名单里槽位不全的包写进清单
   并标「缺失补全·自动添加」；删除这类行会写入排除清单，不再自动补回。
   也可直接编辑 common/packages.txt 加一行，然后点模块「操作」。
   输入框有未提交的包名、或清单改过却忘记生成，重启按钮与开机自愈都会自动补。
4. 语言：WebUI 有可见的「界面语言」卡片（中文 / English），点一下即刻切换
   界面（本地静态字典，不依赖 WebUI root 命令通道，localStorage 记住选择）。
   通道可用时同一动作把模块简介、标题、README、操作/复原/卸载日志一起切换
   并回读验证；通道受限只切界面，明确提示、不静默失败。
   每次刷入写新的 .lang_epoch 纪元：装期选的语言是权威，旧的 WebUI 本地
   覆盖自动失效；页面缓存到旧字典时用静态字典即时校正并打印日志。
5. 界面：底部导航栏三页——主页 / 包名列表 / 模块信息（普通安卓样式，
   没有橙底大按钮）。
   主页顺序：界面语言 → 添加包名 → 输出终端（卡片内含操作按钮排与
   「立即重启生效」）→ 原厂备份与复原；主页无需翻到底部。
   包名列表页自带刷新与「立即重启生效」，列表页内滑动。
   模块信息页展示名称、版本、ID、当前语言、简介、路径与备份、目录内容、
   说明与边界（来自装期静态快照，不依赖 root 命令通道）。
   三页用 transform 切换，不改按钮属性、不动 URL，切页不闪烁；左右滑动、
   底部页签都能翻页。系统返回键逐页退回：确认框 → 详情 → 第3页 →
   第2页 → 第1页，到第1页才允许退出 WebUI。
   新加/删除都由 common/pkg_edit.sh 在模块侧完成（新包前置写入清单，
   删除同步写排除清单与清标记），WebUI 只发一条单行命令；静态资源按
   文件顺序生成，标「新添加」仅作展示。
   点「生效」写入清单后会自动跑一遍「操作」（action.sh）：清单变动即重建
   配置并刷新自检，无需手动再点管理器「操作」按钮。
   点生效 / 重启 / 删除等重命令前立刻弹出「加载中…」旋转圈遮罩，
   并等弹窗真正上屏后才执行命令（确认框会临时让位）；状态条同步转圈。
   重命令由 common/async_run.sh 在后台进程执行，完成后写 webroot/job_<id>.js；
   WebUI 用静态资源探测完成（不调用 root 命令通道），渲染线程空闲，旋转圈
   持续可见；静态资源不可用时才降级为 1.5s 间隔的状态文件轮询。
   校验热点由 common/comb-scan（Rust / aarch64-unknown-linux-musl 静态二进制）
   批量完成：计数、关键槽位、in20、自动定链，以及 scan_audit.sh 的一次读齐
   四份配置的整体验证；二进制不可执行时自动回退原 awk，产物逐字节一致。
   加包/删包由一次 applyadd/applydel 后台任务完成（写清单＋操作合并），
   链报告由 packages.js 的 __REPORT_DATA__ 静态承载，等待期无任何 root 命令。
   源码 common/comb-scan.rs，重编 common/build_comb_scan.sh。
   会话复位固定 sleep 改为有界轮询；界面绘制走合成层、闲置动画暂停、
   日志增量追加；生效分 [1/3] 写清单 / [2/3] 生成配置 /
   [3/3] 刷新三段显示，超时只提示「仍在加载中，不代表失败」。终端只输出
   关键结果，附「详情 / 生效 / 立即重启 / 复制日志」。「详情」弹出页面内
   面板展示 diag.js 静态快照，不再倒进终端。
   「操作」窗口末尾会明确打印「操作已完成，以上是全部输出，没有卡住；
   点左上角返回退出」，退出按钮由管理器提供。
6. 生效后回桌面、勿录屏，再进游戏点插帧开关。

必须重启：post-fs-data 在 Zygote 之前 bind 三份配置，运行时挂载换不掉
Zygote 已持有的视图，免重启方案已真机证伪。

二、包名与链
------------
common/packages.txt 是全模块唯一包名来源，格式：

    2.0  包名     默认选项：OFRC 2.0 新链（双 API 名单 + frameEr 块 + resv1）
    1.0  包名     兜底选项：OFRC 1.0 旧链（照 com.tencent.tmgp.pubgmhd 形状补齐）
    auto 包名     兼容旧清单：读本机原厂配置判定，装期改写为 2.0 或 1.0

auto 判定：原厂已有条目 → 补全，走原本链条；零条目 → 新建，统一走 2.0 链。
显式 2.0 / 1.0 为手动覆盖，页面会标出与本机判定不符的行。
三种状态统一「缺哪条补哪条」：已有完整适配不动已有值、已有不完整的补齐、
零条目的生成完整同构槽位。绝不跨链混给（1.0 包不进 2.0 名单 / resv1）。

三、动态判定面（跨机型）
  装期 / 生效时 derive_keys.sh 从本机原厂两份配置派生「实际存在的名单/表键」
  写入 common/.derived_keys，autofill 与装期槽位断言都用它，不再写死键集合；
  2.0 包按派生全集校验（含本机专属 sys_coolex_gamedata_* 表），1.0 包仍用
  旧链固定集合，绝不跨链。autofill 候选也从所有通用名单收集，但只有带
  2.0 准入信号或有原厂精确块、且不属 1.0 链的包才会自动补入。
  collect_tiers.sh 把本机原厂所有精确块出现过的源帧率档并入档位清单，
  因此别的机型原厂独有的档位也会自动补齐；默认清单覆盖 24~185 共 29 档。
  包名列表独立成页后，整页列表 flex 撑满可滑动，包名再多也只在页内滚动。
  root 命令通道异常时，写清单失败会降级写 /data/adb/oplus_frameinsert_backup/
  .pending_pkgs，装期/生效由 merge_pending.sh 自动合并进清单并清空；执行器
  完全不回传输出时，状态条会明确指「不是包名格式问题」并引导「操作」按钮。

四、四个独立开关
----------------
common/fps_tiers_all.txt
    源帧率档位清单，默认 24 30 40 45 50 60 90 120 144 165 185。
    expand_fps_all.awk 给 frameQualityConfig 里【所有】精确块补齐这些档：
    官方块、commonTGPA/commonOther、1.0 块、模块新生成的块。
    只新增缺失的键，已有键值一字不动；插帧模式新档取同档最近邻非零
    fi/frameInsert，imageFirst 保持原厂 0 值语义。
    写单独一行 OFF 或删空＝关闭档位补齐。
    实现注意：awk 内临时数组必须是函数局部参数；mawk 在 for(x in arr) delete
    属未定义行为，会出现残留键让后续字典被误判为已补齐而静默漏补。

common/resv1_official.txt
    原厂 2.0 官方适配包名，装期首次从本机原厂配置自动提取写回，补进 resv1。
    写单独一行 OFF＝关闭。

common/feature_full.txt
    能力位完整性，默认开启。装期确保 6 个关键 <oplus-feature> 声明存在
    （hdr3.0_enable / dapr_enable / ofrc_enable / osr_enable / otsr_enable /
    support_vulkan，只增不减）；开机与「生效」时若 COSA 能力位缓存
    prop_and_oplus_feature_sp.xml 里任一关键位仍为 0，则停进程后整份删除，
    让 COSA 从挂载版 XML 重读全部能力位（最初模块的实证行为）。
    写单独一行 OFF = 回到只把 ofrc/otsr/vulkan 三个 0 改成 1 的行为。
    超级 HDR 画质、超级分辨率与插帧共用这份缓存，缺位会表现为「有开关开不了」。

common/autofill.txt
    缺失链自动补全，默认开启。装期与「生效」时由 autofill.sh +
    autofill_scan.awk 读本机原厂两份配置，收集 2.0 准入名单里的包，
    按关键槽位（图形增强 14 键 / 主配置 7 键 + 精确块）判定完整性；
    缺槽位且不在清单、不在 autofill_excluded.txt 的包，自动以 2.0 写进
    packages.txt，走「补全」。只做 2.0（默认高成功），1.0 作为界面兜底
    选项不自动批量补入，避免跨链混给。
    common/.autofill 是持久标注报告，sync_webcfg.sh 把它写进
    webroot/packages.js 的 window.__AUTOFILL__，WebUI 据此显示徽章。
    写单独一行 OFF = 关闭。
    common/autofill_excluded.txt：一行一个包名，用户可编辑；WebUI 删除
    自动补入行时自动追加，删掉某行即恢复该包的自动补全。

四者互不依赖，便于单变量对照。

五、备份与还原
--------------
首次刷入（解绑露出原厂、尚未挂补丁版那一刻）备份到模块内 backup/ 与
/data/adb/oplus_frameinsert_backup/，重刷不覆盖。

严重警告：此备份不建议删改；首次刷入前系统须为完整原厂态、且此前没刷过
其他模块修改，已经支持某些游戏插帧的完整状态，否则之后想还原也无法生效！
想在卸载后仍留一份，请自行额外备份 /data/adb/oplus_frameinsert_backup/（卸载终清会删它）。

卸载时 uninstall.sh 自动按备份还原；WebUI「一键复原」是同一脚本（不清理备份）。
还原＝解绑三份 → 副本覆盖回原厂静态版解锁云控 → 云控列表只剔模块追加包
→ 清窄判定克隆残留 → 删能力位缓存 → 拉起 COSAService，写完不再强停。
复原会写 disable 防重启被挂回；点「撤销复原」或重新启用模块可恢复。

卸载额外做两件事（复原成功才执行）：
  1. 清除运行态产物 /data/adb/oplus_frameinsert_backup/ 下的
     lang / module_dir.txt / restore.log；模块目录内所有文件随卸载由管理器删除。
  2. 只读残留自检：三份 bind 挂载、8 个常见副本路径里带 2099010101 的
     补丁版文件、上述运行态产物；有残留会逐条打印路径。
复原失败时不清理，保留备份与 restore.log 供排障。

唯一保留的是 /data/adb/oplus_frameinsert_backup/ 里的三份原厂配置与
README.txt —— 这是你明确要求「不随卸载删除、建议额外备份」的还原源，
删了以后想还原就回不去。连它一起清：rm -rf /data/adb/oplus_frameinsert_backup

「复原会话」是另一回事：force-stop games/cosa + startservice COSAService，
只让 COSA 重读当前配置，不改任何文件、不删备份。用途是修「关掉开关打不开」。

六、语言覆盖范围
--------------
装期语言是权威基线：每次刷入会写 common/.lang_epoch，并随 packages.js 输出
__LANG__ / __LANG_EPOCH__。WebUI 里手动切换的语言只在「本次安装」内记住
（localStorage 绑定纪元），重刷一次装期选择重新说了算，不会被旧的页面偏好
或 WebView 缓存的字典顶回去。

装期 ui_print、module.prop description、config.json title、WebUI 全部文案、
两份静态字典、README、common/.lang 与 EXT/lang 标记、action.sh「操作」输出、
apply.sh「生效」日志、restore.sh 复原日志、uninstall.sh 卸载终清输出、
backup_oem.sh / service.sh / resolve_packages.sh 提示——全部跟随语言标记。
autofill.sh / cloud_inject.sh / mount_all.sh 输出为中性标记，不含自然语言。

七、红线（历次真机事故总结，别加回来）
--------------------------------------
- 不 pm clear com.oplus.cosa / com.oplus.games（删 db_game_database）
- 不按内容强覆盖 /data 下的配置副本；能力位缓存只在「任一关键位为 0」时条件删除
- 不双遍/多遍 force-stop 打断云控同步
- 不把 1.0 链包名写进 2.0 名单 / resv1 / 云控游戏列表
- 不拿别机型整套配置覆盖本机；三份配置一律从本机 /my_product 现取现改
- 不自造通配键、不凭空编 qcom_private_data / extreme 档数值
- 不在 post-fs-data.sh 里 sleep、setprop、循环
- 必须重启才生效，别再试 nsenter 改目标 mount namespace
- 卸载终清不得动原厂自带条目；注册层回退一律以首次备份镜像逐行比对

八、边界
--------
生效是五级 AND：配置层、挂载层、/data 注册与云控层、COSA 会话层、
硬前提（/dev/oplus_sync、驱动、游戏内部限帧器、温控、勿录屏）。
模块只覆盖前四层的部分内容。GPU 插帧是白名单 + 逐包查表制，与独立插帧芯片
在显示链路末端全局插值完全不同；工具箱显示的帧率是目标档/插值前帧率，
不是实测帧率。补档位只把「查表落空」变成「查表命中」，不保证算法档被接纳、
不保证生成帧是倍数；屏幕刷新率 30-185Hz 属 refresh_rate_config.xml 那层，
本模块三份配置不覆盖。

判别不出帧：adb shell dumpsys SurfaceFlinger --latency 看 present 节奏，
或跑「插帧配置提取工具」抓运行态 diagnose.txt。连原厂插帧都不生效时，
用 oem_repair_pack.zip 归位 + 重启 + 联网进一次原厂游戏，别出新版模块。

机制说明（按版本选配置、云控填充 resv1、整块 frameQuality 校验回落）来自
配置结构 + 历版对照实验 + 诊断快照，非 COSA 闭源代码反编译所得。

九、界面怎么跑起来的
------------------
模块根 webroot/ 被 KernelSU / WebUI X / MMRL 等管理器识别为「模块 WebUI」，
卡片上多出「WebUI」按钮，点开就是 WebView 加载 webroot/index.html。
- 页面骨架：index.html + style.css + app.js，纯本地静态资源，不联网。
- 清单数据：common/sync_webcfg.sh 把 packages.txt 镜像成 webroot/packages.js
  （window.__PKG_DATA__），页面用 <script> 同步读，不依赖 root 命令通道。
- 语言：webroot/lang.zh.js / lang.en.js 静态字典 + localStorage 记住选择，
  点「中文 / English」即时重绘；通道可用时再调 set_lang.sh 切换模块其余文案。
- root 命令：页面通过管理器注入的 ksu.exec 执行 shell（生成配置、读备份、
  重启、复原），日志与状态条实时显示，不用另开终端。
- 「生效」调 common/apply.sh：解绑露出原厂 → 按清单重建三份配置 → 挂载 →
  云控/注册层收敛 → 复位 COSA 会话；生成完必须重启一次（Zygote 视图）。
- 返回键按 确认框 → 详情 → 第3页 → 第2页 → 第1页 逐级退，
  第1页才退出软件界面；历史栈深度恒定，不会连退好几下。
- 「操作」按钮与页面「确认生效」都跑 action.sh（内含清单比对 → apply.sh → 自检），
  同一入口，行为不漂移。
管理器隐藏安装日志时，这个 WebView 页面是唯一可见的交互窗口。

【候选包名】
  添加包名卡片里点「加入候选」可连续攒多个包名，输入框也支持一次粘贴
  一行多个（空格/逗号/分号分隔）；候选框可上下滑动，每行可单独删除。
  点「确认生效」才一次性写入清单并生成配置（单个后台任务），候选为空时
  仅执行常规重建。候选未提交时点「立即重启生效」会被拦下并提示。
  「新添加」标记只保留到下次重启：service.sh 开机清除 .fresh_pkgs。

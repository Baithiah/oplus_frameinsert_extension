
(function () {
'use strict';
var FALLBACK = {
  "s001": "执行中…",
  "s002": "生效",
  "s003": "当前 WebUI 引擎未提供 ksu.exec：",
  "s004": "[exec 超时：WebUI 执行器未返回结果]",
  "s005": " 失败(rc=",
  "s006": "定位层1（marker）：",
  "s007": "(空)",
  "s008": "定位层2（候选目录 ",
  "s009": " 个）：",
  "s010": "(无)",
  "s011": "定位层3：回落默认路径（探测受限，非模块缺失）",
  "s012": "模块目录：",
  "s013": "（定位方式 ",
  "s014": "✗ 定位异常：",
  "s015": "（已回落默认路径）",
  "s016": "新建·走2.0链",
  "s017": "补全·走原链",
  "s018": " · 本机判 ",
  "s019": "删除",
  "s020": "删除此包并生成配置",
  "s021": "common/packages.txt · 共 ",
  "s022": " 个包 · 2.0 链 ",
  "s023": " 个 / 1.0 链 ",
  "s024": " 个",
  "s025": "清单来自 webroot/packages.js（",
  "s026": " 个包，静态资源，不经 root 命令）",
  "s027": "⚠ packages.js 未加载：用默认清单兜底并尝试从 root 通道读取",
  "s028": "⚠ 仍需再重启一次",
  "s029": "检测到 .need_reboot：上次开机 service.sh 才补生成，Zygote 当时已读旧配置",
  "s030": "请点「立即重启生效」再重启一次",
  "s031": "⚠ root 命令通道不可用，列表仍可显示",
  "s032": "「操作」按钮可作替代入口",
  "s033": "两条链都必须至少保留一个包（装期会 abort）",
  "s034": " · 执行中",
  "s035": "✓ 配置已生成并挂载",
  "s036": "⚠ 需重启一次",
  "s037": "完成 · 需重启生效",
  "s038": "配置未生成，已回退上一版",
  "s039": "失败(rc=",
  "s040": ")，已回退",
  "s041": "⚠ ",
  "s042": "✗ 包名格式不对（应形如 com.xxx.yyy）",
  "s043": "非法包名：",
  "s044": "添加 ",
  "s045": " · 生成配置",
  "s046": "重建配置",
  "s047": "──── 生效",
  "s048": "（添加 ",
  "s049": "（仅重建 / 会话复位）",
  "s050": "输入框为空：只重建三份配置并复位会话，不写清单",
  "s051": "清单里已有这个包名",
  "s052": "写入清单失败",
  "s053": "自动定链并注入",
  "s054": "重建并复位会话",
  "s055": "提示：行尾「补全 / 新建」是读原厂配置判定的结果；下一步点「立即重启生效」",
  "s056": "删除 ",
  "s057": " · 重建中",
  "s058": "──── 移除并生成：",
  "s059": "生成新清单",
  "s060": "删除失败",
  "s061": "$ 从 packages.txt 移除该行 → rc=0",
  "s062": "移除后重建",
  "s063": "将自动补写未提交的包名并生成配置，然后重启设备。继续？",
  "s064": "已取消重启",
  "s065": "检查清单状态",
  "s066": "──── 立即重启生效 ────",
  "s067": "✗ 已阻止重启：输入框里「",
  "s068": "」不是合法包名",
  "s069": "✗ 包名格式不对，未重启",
  "s070": "输入框的 ",
  "s071": " 已在清单里，无需再写",
  "s072": "⚠ 输入框有未提交的包名：",
  "s073": "（自动按 ",
  "s074": " 补写）",
  "s075": "✓ 已自动写入清单并清空输入框",
  "s076": "✓ 清单与已生成配置一致，无需补生成",
  "s077": "⚠ 检测到清单有未生成的改动（或缺快照），先自动补生成",
  "s078": "自动补生成",
  "s079": "✗ 补生成失败，已取消重启（配置已回退上一版）",
  "s080": "✗ 未重启：避免把残废配置挂到开机链上",
  "s081": "正在重启…",
  "s082": "状态未确认（WebUI root 通道受限，点「详情」看诊断）",
  "s083": "⚠ 备份状态未确认：root 命令通道未返回有效结果，不代表备份不存在（点「详情」看诊断）",
  "s084": "首次备份：已存在（factory ",
  "s085": " 份）· ",
  "s086": "⚠ 非纯净原厂",
  "s087": "✓ 纯净",
  "s088": " · 模块",
  "s089": "已禁用",
  "s090": "启用中",
  "s091": " · 额外备份在",
  "s092": " · 无额外备份",
  "s093": "⚠ 未找到首次备份，卸载/复原无法还原！",
  "s094": "⚠ 未找到首次备份：一键复原暂不可用（详情里有路径诊断）",
  "s095": "⚠ 备份被标记为非纯净原厂：刷入前系统已被其他模块改过，复原也回不到完整原厂插帧态",
  "s096": "将按首次刷入备份复原到原厂态并禁用模块（不卸载）。\n",
  "s097": "解绑挂载、还原 /data 副本、清模块追加条目、删能力位缓存。\n",
  "s098": "复原后重启一次。确认继续？",
  "s099": "已取消一键复原",
  "s100": "复原中…",
  "s101": "──── 一键复原到原厂态 ────",
  "s102": "✓ rc=0 复原完成：已回到备份的原厂态，模块已禁用",
  "s103": "✓ 已复原 · 重启一次",
  "s104": " 复原失败，看上方原因",
  "s105": "✗ 复原失败(rc=",
  "s106": "重新启用模块",
  "s107": "──── 撤销复原 ────",
  "s108": "✓ 已删除 disable 标记：重启一次后 post-fs-data 会重新挂上补丁配置",
  "s109": "若复原后 WebUI 已打不开：在管理器里重新启用模块，或重新刷入 zip",
  "s110": "✓ 已重新启用 · 重启一次",
  "s111": "✗ 删除 disable 失败",
  "s112": "✗ 撤销复原失败",
  "s113": "──── 原厂备份 / 定位详情 ────",
  "s114": "模块目录",
  "s115": "清单路径",
  "s116": "模块目录内容",
  "s117": "common 内容",
  "s118": "备份说明",
  "s119": "持久副本",
  "s120": "就绪 · 清单 ",
  "s121": " 个包",
  "s122": "清单已刷新：",
  "s123": " 个包（来自 packages.js）",
  "s124": "[失败] ",
  "s125": "日志已清空",
  "s126": "就绪中…",
  "s127": "已载入清单（",
  "s128": " 个包 · 静态资源",
  "s129": "备份信息读取失败：",
  "s130": " 个包 · 目录 ",
  "s131": "⚠ 目录探测受限（",
  "s132": "），点「详情」看诊断；按钮仍可用",
  "s133": "注意：页面能打开即说明模块已安装，这是 exec 探测通道受限，不是模块缺失",
  "s134": "⚠ 清单读取失败，点「详情」看诊断并点「生效」重建",
  "s135": "[异常] ",
  "s136": "✗ 启动异常（详见执行日志），按钮仍可用",
  "h_title": "COMB · 插帧包名管理",
  "h_sub": "清单驱动 · 跨机型",
  "h_status": "正在定位模块目录…",
  "h_loading": "加载中…",
  "h_card_add": "添加包名",
  "h_summary": "common/packages.txt · 读取中…",
  "h_reload": "刷新",
  "h_empty": "正在读取清单…",
  "h_opt_2": "2.0 高成功",
  "h_opt_1": "1.0 兜底",
  "h_ph": "包名，如 com.miHoYo.Yuanshen",
  "h_add": "加入候选",
  "h_hint1": "<b>加入候选</b>：可连续输入多个包名（或粘贴一行），再点<b>确认生效</b>一次性写入并生成配置；候选为空时仅重建。",
  "h_card_backup": "原厂备份与复原",
  "h_backupInfo": "读取中…",
  "h_detail": "详情",
  "h_hint_backup": "首次刷入自动备份原厂配置，<b>此备份不建议删改</b>；首次刷入前系统须为完整原厂态，否则复原也无法恢复插帧，<b>建议额外备份</b>。",
  "h_restore": "一键复原到原厂态",
  "h_undo": "撤销复原（重新启用）",
  "h_hint_restore": "一键复原＝按备份还原原厂态并禁用模块（卸载时自动执行），复原后重启一次。",
  "h_log": "输出终端",
  "h_clear": "清空",
  "h_loginit": "等待操作…",
  "h_reboot": "立即重启生效",
  "h_note": "未点生效直接重启也会自动补写并生成配置",
  "h_card_lang": "界面语言",
  "h_lang_zh": "中文",
  "h_lang_en": "English",
  "h_lang_now": "当前：中文",
  "h_hint_lang": "点一下即刻切换界面；通道可用时模块其余文案一起跟随。",
  "s148": "切换语言",
  "s149": "──── 界面语言切换 ────",
  "s150": "✓ 已切换并回读验证",
  "s151": "✗ 切换失败(rc=",
  "s152": " · 当前：",
  "s137": "请确认",
  "s138": "确定",
  "s139": "取消",
  "s140": "[已刷新] ",
  "s141": "[提示] 静态清单重载受限，界面沿用已显示的清单（不影响实际配置）",
  "s142": " 个包",
  "s143": "缺失补全·自动添加",
  "s144": " · 自动补入 ",
  "s145": " 个",
  "s146": "已加入排除清单，之后不会再自动补入：",
  "s147": "自动补入行",
  "h_now_prefix": "当前：",
  "s153": "切换语言…",
  "s154": "✓ 模块其余文案（简介 / 标题 / README / 操作与复原/卸载日志）已跟随切换",
  "s155": "⚠ 界面已切换；模块其余文案保持装期语言（WebUI root 命令通道不可用，不影响界面）",
  "s156": "⚠ 静态字典加载失败，改用 root 通道同步",
  "s157": "[界面语言] 本地静态资源即时切换，不经 root 命令",
  "s158": "✓ 界面已切换",
  "s159": "⚠ 界面字典与本次语言不同，已用本地静态字典切换",
  "b_detail": "详情",
  "b_apply": "确认生效",
  "b_reboot": "立即重启",
  "b_copy": "复制日志",
  "b_close": "关闭",
  "b_reload": "重新读取",
  "h_detail_title": "原厂备份 / 定位详情",
  "d_note": "页面能打开即说明模块已安装。以下是装期/生效时由 root 脚本生成的静态快照，不依赖 WebUI 的 exec 通道；标「实时」的项才来自即时读取。",
  "d_snapshot": "装期快照",
  "d_live": "实时",
  "d_na": "快照未含此项（探测通道受限，非文件缺失）",
  "d_status": "备份状态",
  "d_ts": "快照时间",
  "s169": "新添加",
  "s170": "✓ 已生成 · 需重启一次",
  "s171": "✓ 详情已打开",
  "s172": "已复制到剪贴板",
  "s173": "复制失败",
  "s174": "root 探测通道受限，定位采用装期快照",
  "s175": "⚠ 通道受限 · 详情来自装期快照",
  "s176": "备份状态（装期快照）",
  "h_apply_all": "确认生效",
  "h_cand": "候选包名",
  "h_cand_clear": "清空候选",
  "h_cand_empty": "点「加入候选」攒多个包名（也支持粘贴一行多个），再点「确认生效」一次性提交",
  "cand_ok": "已加入候选：",
  "cand_rebuild": "候选为空，执行常规重建",
  "cand_dup": "已在清单或候选中：",
  "cand_fail": "✗ 候选提交失败",
  "cand_ok1": "✓ 已生成 ",
  "cand_ok2": " 个包 · 需重启一次",
  "cand_cleared": "候选已清空",
  "cand_reboot_hint": "候选未提交，请先点「确认生效」",
  "s160": "⏳ 加载中",
  "s161": "生成配置中…",
  "s162": "仍在加载中，不代表失败",
  "s163": "配置可能已在后台生成完毕；等状态条变化或点「刷新」，再点「立即重启生效」",
  "s164": "[1/3] 写清单",
  "s165": "[2/3] 生成配置",
  "s166": "[3/3] 刷新",
  "s177": "执行器未启动 shell（rc=127）：请用「操作」按钮或重开 WebUI",
  "s178": "清单写入命令：",
  "h_scroll": "上下滑动查看全部包名",
  "s179": "执行器未回传输出（rc=",
  "s180": "）：不是包名格式问题，请重开 WebUI 或用「操作」按钮",
  "s181": "[清单写入改走持久暂存，生效时自动合并]",
  "h_nav_list": "包名列表",
  "h_page_list": "包名列表",
  "h_page_back": "‹ 返回",
  "h_page_hint": "候选改动后点「确认生效」生成配置，再重启一次。",
  "s182": " 个包",
  "h_page_main": "主页",
  "h_nav_info": "模块信息",
  "h_page_info": "模块信息",
  "h_info_base": "模块",
  "h_info_name": "名称",
  "h_info_ver": "版本",
  "h_info_id": "模块 ID",
  "h_info_desc": "清单驱动注入插帧配置；首次刷入备份原厂，卸载还原。适用于有独立显示芯片的手机和不支持 GPU 插帧的游戏。",
  "h_info_paths": "路径与备份",
  "h_info_dirs": "目录内容",
  "h_info_note": "说明",
  "h_info_note_txt": "生效后必须重启一次：post-fs-data 在 Zygote 之前挂载配置，运行时改挂载换不掉 Zygote 已持有的视图。新包写入清单首行，原厂 2.0 链槽位不全的包会自动补入并标注。",
  "h_info_bound": "边界：配置层齐 ≠ 一定出帧；硬件链、游戏限帧器、COSA 判定、温控不在模块覆盖范围内。",
  "h_info_langcover": "语言：装期音量键选择（Vol+ 中文 / Vol- English，15 秒），逐项回读验证；WebUI 也可即时切换，装期选择优先。",
  "e_empty": "清单为空",
};


var MODID = 'oplus_frameinsert_extension';
var EXT = '/data/adb/oplus_frameinsert_backup';
var DEFAULT_DIR = '/data/adb/modules/' + MODID;
var PKG_RE = /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/;
var $ = function (id) { return document.getElementById(id); };
var listEl = $('list'), logEl = $('log'), statusEl = $('status');
var MODDIR = '', CFG = '', REPORT = '', ACTION = '', RESTORE = '', SETLANG = '', BACKUP = '', EXCL = '';
var CACHE = [], REP = {}, AUTOSET = {}, FRESH = {}, EXEC_OK = null;
var CAND = [], LAST_CAND = '';
var PAGE = 0, LOCK = false, LAST_RENDER = '', ASK_RESOLVE = null, DIAG_CACHE = null;
var LOCK_TIMER = null, SESSION_ADDS = [];
var GUARD_DEPTH = 0, PROGRAM_BACK = 0, BOOT_DONE = false;
function showLoading() {
  var e = $('loading');
  if (e) { $('loadText').textContent = t('h_loading'); e.hidden = false; try { void e.offsetHeight; } catch (x) {} }
}
function hideLoading() { var e = $('loading'); if (e) e.hidden = true; }
function afterPaint(fn) {
  return new Promise(function (resolve, reject) {
    var started = false, fb;
    function once() {
      if (started) return; started = true;
      if (fb) clearTimeout(fb);
      setTimeout(function () { try { resolve(fn()); } catch (e) { reject(e); } }, 0);
    }
    fb = setTimeout(once, 60);
    if (typeof requestAnimationFrame === 'function') requestAnimationFrame(once);
  });
}
function hold() {
  LOCK = true; showLoading();
  if (LOCK_TIMER) clearTimeout(LOCK_TIMER);
  LOCK_TIMER = setTimeout(function () { LOCK = false; hideLoading(); }, 60000);
}
function release() {
  LOCK = false; hideLoading();
  if (LOCK_TIMER) { clearTimeout(LOCK_TIMER); LOCK_TIMER = null; }
}

/* ---------- 语言 ---------- */
function I() { return (typeof window !== 'undefined' && window.__I18N__) ? window.__I18N__ : null; }
function t(k) { var D = I(); return (D && D[k] !== undefined) ? D[k] : (FALLBACK[k] !== undefined ? FALLBACK[k] : k); }
function applyI18n() {
  var a = document.querySelectorAll('[data-i18n]');
  for (var i = 0; i < a.length; i++) a[i].textContent = t(a[i].getAttribute('data-i18n'));
  var b = document.querySelectorAll('[data-i18n-html]');
  for (var j = 0; j < b.length; j++) b[j].innerHTML = t(b[j].getAttribute('data-i18n-html'));
  var c = document.querySelectorAll('[data-i18n-ph]');
  for (var m = 0; m < c.length; m++) c[m].placeholder = t(c[m].getAttribute('data-i18n-ph'));
  document.title = t('h_title');
}
function lsGet(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
function lsSet(k, v) { try { localStorage.setItem(k, v); } catch (e) {} }
function langBase() {
  var v = (typeof window !== 'undefined' && window.__LANG__) ? window.__LANG__ : 'zh';
  return (v === 'en') ? 'en' : 'zh';
}
function langEpoch() {
  return (typeof window !== 'undefined' && window.__LANG_EPOCH__) ? String(window.__LANG_EPOCH__) : '';
}
function currentLang() {
  var ep = langEpoch(), v = lsGet('comb_lang');
  if (v === 'zh' || v === 'en') { if (!ep || lsGet('comb_lang_epoch') === ep) return v; }
  return langBase();
}
function dictLang() {
  var D = I(); if (!D) return null;
  if (D.h_add === 'Add') return 'en';
  if (D.h_add === '加入候选') return 'zh';
  return null;
}
function dictIs(sel) { return dictLang() === sel; }
function updateLangNow(sel) {
  $('langNow').textContent = t('h_now_prefix') + (sel === 'en' ? 'English' : '中文');
  $('btnLangZh').className = 'mini' + (sel === 'zh' ? ' primary' : '');
  $('btnLangEn').className = 'mini' + (sel === 'en' ? ' primary' : '');
}
function loadDict(sel) {
  return new Promise(function (resolve) {
    var f = './lang.' + sel + '.js?t=' + Date.now();
    var s = document.createElement('script');
    var done = false;
    function fin(ok) { if (done) return; done = true; clearTimeout(tm); try { if (s.parentNode) s.parentNode.removeChild(s); } catch (e) {} resolve(ok); }
    s.onload = function () { fin(dictIs(sel)); };
    s.onerror = function () { fin(false); };
    s.src = f;
    try { document.head.appendChild(s); } catch (e) { fin(false); }
    var tm = setTimeout(function () { fin(false); }, 2500);
  });
}
function initLang() {
  var want = currentLang();
  try { document.documentElement.lang = want === 'en' ? 'en' : 'zh-CN'; } catch (e) {}
  if (dictIs(want)) { applyI18n(); updateLangNow(want); renderCand(); return Promise.resolve(true); }
  return loadDict(want).then(function (ok) {
    if (ok) { applyI18n(); updateLangNow(want); renderCand(); return true; }
    return false;
  });
}
function doSwitchLang(sel) {
  status(t('s153'), true, 'accent');
  loadDict(sel).then(function (ok) {
    if (!ok) { status(t('s156'), false, 'warn'); return null; }
    lsSet('comb_lang', sel); lsSet('comb_lang_epoch', langEpoch());
    try { document.documentElement.lang = sel === 'en' ? 'en' : 'zh-CN'; } catch (e) {}
    applyI18n(); updateLangNow(sel);
    if (PAGE === 1) { render(CACHE, REP); updateSummary(); }
    if (PAGE === 2) fillInfo();
    renderCand();
    return exec1('sh ' + SETLANG + ' ' + sel + ' ' + MODDIR);
  }).then(function (r) {
    if (!r) return;
    if (r.stdout && /switched to English|已切换为中文/.test(r.stdout)) return reloadPkgScript();
  }).then(function () {
    status(t('s158'), false, 'ok');
  }).catch(function () {
    status(t('s155'), false, 'warn');
  });
}

/* ---------- 输出与状态（永不改 class，避免切页闪） ---------- */
function stamp() {
  var d = new Date();
  function z(n) { return (n < 10 ? '0' : '') + n; }
  return '[' + z(d.getHours()) + ':' + z(d.getMinutes()) + ':' + z(d.getSeconds()) + '] ';
}
function log(s) { logEl.textContent = stamp() + String(s || ''); }
function appendLog(s) {
  try { logEl.appendChild(document.createTextNode(s)); } catch (e) { logEl.textContent += s; }
  logEl.scrollTop = logEl.scrollHeight;
}
function line(s) { appendLog('\n' + stamp() + String(s || '')); }
function raw(s) { appendLog('\n' + String(s || '')); }
function status(txt, spin, color) {
  $('statusText').textContent = txt;
  var sp = $('statusSpin');
  sp.style.opacity = spin ? '1' : '0';
  sp.style.animationPlayState = spin ? 'running' : 'paused';
  var c = { ok: '#7ddc9a', warn: '#ffbe7a', err: '#ff7b7b', accent: '#6f9bff', sub: '#98a1b2' }[color] || '#6f9bff';
  statusEl.style.color = c;
}

/* ---------- exec 兼容层 ---------- */
function parseOut(stdout, errno) {
  var s = String(stdout == null ? '' : stdout);
  var rc = (errno === undefined || errno === null) ? 0 : errno;
  var m = s.match(/__KSU_RC__(\d+)\s*$/);
  if (m) { rc = parseInt(m[1], 10); s = s.slice(0, m.index).replace(/\n$/, ''); }
  return { errno: rc, stdout: s };
}
function shell(cmd) {
  var full = cmd + ' 2>&1\necho __KSU_RC__$?';
  return new Promise(function (resolve, reject) {
    var k = (typeof ksu !== 'undefined') ? ksu : null;
    if (!k || typeof k.exec !== 'function') {
      var p;
      try { p = import('kernelsu'); } catch (e) { reject(new Error(t('s003') + e.message)); return; }
      p.then(function (m) { return m.exec(full); })
       .then(function (r) { resolve(parseOut((r && (r.stdout || r.out)) || '', r && r.errno)); })
       .catch(reject);
      return;
    }
    var done = false;
    function fin(r) { if (!done) { done = true; clearTimeout(timer); resolve(r); } }
    var timer = setTimeout(function () { fin({ errno: 124, stdout: t('s004') }); }, 3000);
    function cbRetry() {
      try {
        window.__ksu_shell_cb = function (code, stdout) { clearTimeout(timer); fin(parseOut(stdout, code)); };
        var r2 = k.exec(full, null, '__ksu_shell_cb');
        if (r2 && typeof r2 === 'object' && r2.stdout !== undefined) { clearTimeout(timer); fin(parseOut(r2.stdout, r2.errno)); return; }
        if (typeof r2 === 'string') { clearTimeout(timer); fin(parseOut(r2)); return; }
      } catch (e) { clearTimeout(timer); reject(e); }
    }
    var out;
    try { out = k.exec(full); } catch (e) { clearTimeout(timer); reject(e); return; }
    if (out && typeof out.then === 'function') {
      out.then(function (r) { clearTimeout(timer); fin(parseOut((r && (r.stdout != null ? r.stdout : r.out)) || r || '', r && r.errno)); })
         .catch(function (e) { clearTimeout(timer); reject(e); });
      return;
    }
    if (out && typeof out === 'object' && (out.stdout !== undefined || out.errno !== undefined)) {
      var rawOut = out.stdout != null ? String(out.stdout) : '';
      var r0 = parseOut(rawOut, out.errno);
      if (!/__KSU_RC__\d+\s*$/.test(rawOut) && r0.errno !== 0 && !r0.stdout) { cbRetry(); return; }
      clearTimeout(timer); fin(r0); return;
    }
    if (out === null || out === undefined || typeof out === 'object') { cbRetry(); return; }
    clearTimeout(timer); fin(parseOut(String(out)));
  });
}
function exec1(cmd) {
  return new Promise(function (resolve, reject) {
    var k = (typeof ksu !== 'undefined') ? ksu : null;
    if (!k || typeof k.exec !== 'function') {
      var p;
      try { p = import('kernelsu'); } catch (e) { reject(new Error(t('s003') + e.message)); return; }
      p.then(function (m) { return m.exec(cmd); })
       .then(function (r) { resolve(parseOut((r && (r.stdout || r.out)) || '', r && r.errno)); })
       .catch(reject);
      return;
    }
    var done = false;
    function fin(r) { if (!done) { done = true; clearTimeout(timer); resolve(r); } }
    var timer = setTimeout(function () { fin({ errno: 124, stdout: '' }); }, 60000);
    function cbRetry() {
      try {
        window.__ksu_exec1_cb = function (code, stdout) { clearTimeout(timer); fin(parseOut(stdout, code)); };
        var r2 = k.exec(cmd, null, '__ksu_exec1_cb');
        if (r2 && typeof r2 === 'object' && r2.stdout !== undefined) { clearTimeout(timer); fin(parseOut(r2.stdout, r2.errno)); return; }
        if (typeof r2 === 'string') { clearTimeout(timer); fin(parseOut(r2)); return; }
      } catch (e) { clearTimeout(timer); reject(e); }
    }
    var out;
    try { out = k.exec(cmd); } catch (e) { clearTimeout(timer); reject(e); return; }
    if (out && typeof out.then === 'function') {
      out.then(function (r) { clearTimeout(timer); fin(parseOut((r && (r.stdout != null ? r.stdout : r.out)) || r || '', r && r.errno)); })
         .catch(function (e) { clearTimeout(timer); reject(e); });
      return;
    }
    if (out && typeof out === 'object' && (out.stdout !== undefined || out.errno !== undefined)) {
      var rawOut = out.stdout != null ? String(out.stdout) : '';
      var r0 = parseOut(rawOut, out.errno);
      if (!/__KSU_RC__\d+\s*$/.test(rawOut) && r0.errno !== 0 && !r0.stdout) { cbRetry(); return; }
      clearTimeout(timer); fin(r0); return;
    }
    if (out === null || out === undefined || typeof out === 'object') { cbRetry(); return; }
    clearTimeout(timer); fin(parseOut(String(out)));
  });
}
function probe(cmd) { return shell(cmd).then(function (r) { return r.stdout; }); }
var JOB_SEQ = 0;
function waitStatic(id, deadline) {
  return new Promise(function (resolve) {
    var fin = false;
    function done(rc) { if (fin) return; fin = true; resolve(rc); }
    function tick() {
      if (Date.now() > deadline) { done(null); return; }
      var sc = document.createElement('script');
      sc.onload = function () {
        try { if (sc.parentNode) sc.parentNode.removeChild(sc); } catch (e) {}
        var n = window.__COMB_JOB_RC__;
        done(isNaN(n) ? 0 : n);
      };
      sc.onerror = function () {
        try { if (sc.parentNode) sc.parentNode.removeChild(sc); } catch (e) {}
        if (Date.now() > deadline) { done(null); return; }
        setTimeout(tick, 180);
      };
      sc.src = './job_' + id + '.js?t=' + Date.now();
      try { document.head.appendChild(sc); } catch (e) { done(null); }
    }
    tick();
  });
}
function waitExec(rc, deadline) {
  return new Promise(function (resolve) {
    function tick() {
      probe('cat ' + rc).then(function (v) {
        var n = parseInt(String(v || '').trim(), 10);
        if (!isNaN(n)) { resolve(n); return; }
        if (Date.now() > deadline) { resolve(124); return; }
        setTimeout(tick, 1500);
      }).catch(function () { if (Date.now() > deadline) resolve(124); else setTimeout(tick, 1500); });
    }
    tick();
  });
}
function job(type, args) {
  JOB_SEQ++;
  var id = 'j' + Date.now() + '_' + JOB_SEQ;
  var rc = MODDIR + '/.job_' + id + '.rc';
  var out = MODDIR + '/.job_' + id + '.out';
  var js = MODDIR + '/webroot/job_' + id + '.js';
  var extra = [];
  if (args !== undefined && args !== null) extra = [].concat(args);
  var cmd = 'sh ' + MODDIR + '/common/async_run.sh ' + id + ' ' + type + ' ' + MODDIR;
  for (var q = 0; q < extra.length; q++) cmd += ' ' + extra[q];
  return exec1(cmd).then(function (r) {
    if (r.errno !== 0) return r;
    var deadline = Date.now() + 120000;
    return waitStatic(id, deadline).then(function (n) {
      if (n !== null) return n;
      return waitExec(rc, deadline);
    }).then(function (n) {
      setTimeout(function () {
        try { exec1('rm -f ' + rc + ' ' + out + ' ' + js); } catch (e) {}
      }, 0);
      return { errno: n, stdout: '' };
    });
  });
}
function need(r, what) {
  var s = String(r.stdout || '');
  if (r.errno === 0 && !/no such file|not found|denied|permission/i.test(s)) return r;
  if ((r.errno === 127 || r.errno === 1) && !s) throw new Error(t('s179') + r.errno + t('s180'));
  if (r.errno === 127) throw new Error(t('s177'));
  throw new Error(what + t('s005') + r.errno + '）：' + (s || t('s179') + r.errno + t('s180')));
}

/* ---------- 定位（静态快照优先，极简命令） ---------- */
function diag() {
  if (DIAG_CACHE) return DIAG_CACHE;
  DIAG_CACHE = (typeof window !== 'undefined' && window.__DIAG__) ? window.__DIAG__ : {};
  return DIAG_CACHE;
}
function joinArr(k) {
  var D = diag(), a = D[k];
  return (a && a.length) ? a.join('\n') : '';
}
function setPaths(d) {
  MODDIR = d; CFG = d + '/common/packages.txt'; REPORT = d + '/common/.chain_report';
  ACTION = d + '/action.sh'; RESTORE = d + '/common/restore.sh';
  SETLANG = d + '/common/set_lang.sh'; BACKUP = d + '/backup';
  EXCL = d + '/common/autofill_excluded.txt';
}
function validDir(d) {
  d = String(d || '').trim();
  if (d.indexOf('/') !== 0) return '';
  if (d.indexOf('modules_update') >= 0) return '';
  if (d.indexOf('..') >= 0) return '';
  if (d.indexOf('/data/adb/modules/') !== 0) return '';
  return d.replace(/\/+$/, '');
}
function locate() {
  var d = diag();
  var snap = validDir(d.moddir);
  var mk = validDir(d.marker);
  return probe('cat ' + EXT + '/module_dir.txt').then(function (o) {
    var dm = validDir(String(o || '').split(/\r?\n/)[0]);
    var pick = dm || mk || snap || DEFAULT_DIR;
    var why = dm ? 'marker' : (mk ? 'snapshot-marker' : (snap ? 'snapshot' : 'default'));
    setPaths(pick);
    return { d: pick, src: why, verified: why !== 'default' };
  }).catch(function () {
    var pick = mk || snap || DEFAULT_DIR;
    setPaths(pick);
    return { d: pick, src: 'fallback', verified: false };
  });
}

/* ---------- 静态资源 ---------- */
function reloadPkgScript() {
  return new Promise(function (resolve) {
    var s = document.createElement('script'), done = false;
    function fin(ok) { if (done) return; done = true; clearTimeout(tm); try { if (s.parentNode) s.parentNode.removeChild(s); } catch (e) {} resolve(ok); }
    s.onload = function () { fin(true); }; s.onerror = function () { fin(false); };
    s.src = './packages.js?t=' + Date.now();
    try { document.head.appendChild(s); } catch (e) { fin(false); }
    var tm = setTimeout(function () { fin(false); }, 2500);
  });
}
function load() {
  updateLangNow(currentLang());
  AUTOSET = {}; FRESH = {};
  var af = (typeof window !== 'undefined' && window.__AUTOFILL__) ? window.__AUTOFILL__ : null;
  if (af && af.length !== undefined) for (var i = 0; i < af.length; i++) AUTOSET[af[i]] = 1;
  var fr = (typeof window !== 'undefined' && window.__FRESH__) ? window.__FRESH__ : null;
  if (fr && fr.length !== undefined) for (var j = 0; j < fr.length; j++) FRESH[fr[j]] = 1;
  var src = (typeof window !== 'undefined' && window.__PKG_DATA__) ? window.__PKG_DATA__ : null;
  CACHE = [];
  if (src && src.length !== undefined) {
    for (var k = 0; k < src.length; k++) {
      var m = String(src[k]).match(/^\s*(auto|2\.0|1\.0)\s+(\S+)\s*$/);
      if (m) CACHE.push({ chain: m[1], pkg: m[2] });
    }
  }
  REP = {};
  var rr = (typeof window !== 'undefined') ? window.__REPORT_DATA__ : null;
  if (rr && rr.length !== undefined) {
    for (var q = 0; q < rr.length; q++) {
      var mm = String(rr[q]).match(/^\s*(\S+)\s+(\S+)\s+(\S+)\s*$/);
      if (mm) REP[mm[1]] = { chain: mm[2], state: mm[3] };
    }
  }
  render(CACHE, REP); updateSummary(); updateNavCount();
  return Promise.resolve(CACHE);
}
function render(items, rep) {
  var sig = currentLang() + '|' + JSON.stringify(items) + '|' + JSON.stringify(rep) + '|' +
            Object.keys(AUTOSET).join(',') + '|' + Object.keys(FRESH).join(',');
  if (!items.length) {
    if (LAST_RENDER === sig + '|empty') return;
    LAST_RENDER = sig + '|empty';
    listEl.innerHTML = '<div class="empty">' + t('e_empty') + '</div>';
    return;
  }
  if (sig === LAST_RENDER && listEl.children.length) return;
  LAST_RENDER = sig;
  listEl.innerHTML = '';
  items.forEach(function (it) {
    var row = document.createElement('div'); row.className = 'row';
    var ch = it.chain === 'auto' ? (rep[it.pkg] ? rep[it.pkg].chain : '?') : it.chain;
    var name = document.createElement('span'); name.className = 'pname';
    name.textContent = it.pkg; name.title = it.pkg;
    var meta = document.createElement('div'); meta.className = 'rowmeta';
    var chip = document.createElement('span');
    chip.className = 'chip ' + (ch === '1.0' ? 'one' : 'two'); chip.textContent = ch;
    meta.appendChild(chip);
    var st = document.createElement('span'); st.className = 'state';
    if (rep[it.pkg]) {
      st.textContent = rep[it.pkg].state === '新建' ? t('s016') : t('s017');
      if (it.chain !== 'auto' && rep[it.pkg].chain !== it.chain) {
        st.textContent += t('s018') + rep[it.pkg].chain;
        st.className = 'state mismatch';
      }
    }
    meta.appendChild(st);
    if (FRESH[it.pkg]) { var f = document.createElement('span'); f.className = 'state fresh'; f.textContent = t('s169'); meta.appendChild(f); }
    if (AUTOSET[it.pkg]) { var a = document.createElement('span'); a.className = 'state auto'; a.textContent = t('s143'); meta.appendChild(a); }
    var del = document.createElement('button');
    del.className = 'del'; del.textContent = t('s019'); del.title = t('s020');
    del.onclick = function () { remove(it); };
    meta.appendChild(del);
    row.appendChild(name); row.appendChild(meta);
    listEl.appendChild(row);
  });
}
function updateSummary() {
  var n2 = CACHE.filter(function (x) {
    var c = x.chain === 'auto' ? (REP[x.pkg] ? REP[x.pkg].chain : '') : x.chain;
    return c !== '1.0';
  }).length;
  var na = CACHE.filter(function (x) { return !!AUTOSET[x.pkg]; }).length;
  $('summary').textContent = t('s021') + CACHE.length + t('s022') + n2 + t('s023') +
    (CACHE.length - n2) + t('s024') + (na ? t('s144') + na + t('s145') : '');
}
function updateNavCount() { $('tabCount').textContent = CACHE.length ? String(CACHE.length) : ''; }

/* ---------- 左右翻页（直接定位，无动画、无 class 变更） ---------- */
function updateTabs() {
  for (var i = 0; i < 3; i++) {
    var el = $('tab' + i), on = (i === PAGE);
    el.style.color = on ? 'var(--accent)' : 'var(--sub)';
    el.style.background = on ? 'rgba(111,155,255,.10)' : 'transparent';
  }
}
function layerNeed() {
  var a = $('ask'), d = $('detail');
  return PAGE > 0 || (a && !a.hidden) || (d && !d.hidden);
}
function syncGuard() {
  var need = layerNeed();
  if (need && GUARD_DEPTH === 0) {
    try { history.pushState({ comb: 'guard' }, ''); GUARD_DEPTH = 1; } catch (e) {}
  } else if (!need && GUARD_DEPTH === 1) {
    GUARD_DEPTH = 0; PROGRAM_BACK++;
    try { history.back(); setTimeout(function () { if (PROGRAM_BACK > 0) PROGRAM_BACK--; }, 800); }
    catch (e) { if (PROGRAM_BACK > 0) PROGRAM_BACK--; }
  }
}
function setPane(i) {
  var panes = ['paneMain', 'paneList', 'paneInfo'];
  for (var j = 0; j < 3; j++) {
    try { $(panes[j]).style.transform = 'translateX(' + ((j - i) * 100) + '%)'; } catch (e) {}
  }
}
function goPage(i) {
  if (i < 0) i = 0; if (i > 2) i = 2;
  PAGE = i; setPane(i); updateTabs();
  if (i === 1) { render(CACHE, REP); updateSummary(); }
  if (i === 2) fillInfo();
  syncGuard();
}
function closeAskLayer() {
  var b = $('ask');
  if (!b || b.hidden) return false;
  b.hidden = true;
  $('askYes').onclick = null; $('askNo').onclick = null;
  if (ASK_RESOLVE) { var r = ASK_RESOLVE; ASK_RESOLVE = null; r(false); }
  return true;
}
function closeDetailLayer() {
  var d = $('detail');
  if (!d || d.hidden) return false;
  d.hidden = true;
  return true;
}
function backPage() {
  if (PAGE <= 0) return false;
  PAGE = PAGE - 1; setPane(PAGE); updateTabs();
  if (PAGE === 1) { render(CACHE, REP); updateSummary(); }
  if (PAGE === 2) fillInfo();
  return true;
}
function initPager() {
  try {
    history.replaceState({ comb: 'root' }, '');
    window.addEventListener('popstate', function () {
      if (PROGRAM_BACK > 0) { PROGRAM_BACK--; return; }
      var closed = closeAskLayer() || closeDetailLayer() || backPage();
      if (closed) syncGuard();
    });
    var x0 = null;
    $('pager').ontouchstart = function (e) {
      try { x0 = e.changedTouches[0].clientX; } catch (er) { x0 = null; }
    };
    $('pager').ontouchend = function (e) {
      if (x0 === null) return;
      try {
        var dx = e.changedTouches[0].clientX - x0;
        if (dx < -60 && PAGE < 2) goPage(PAGE + 1);
        else if (dx > 60 && PAGE > 0) goPage(PAGE - 1);
      } catch (er) {}
      x0 = null;
    };
  } catch (e) {}
  PAGE = 0; setPane(0); updateTabs();
}

/* ---------- 模块信息页 ---------- */
function fillInfo() {
  var D = diag();
  $('infoLang').textContent = currentLang() === 'en' ? 'English' : '中文';
  $('infoModdir').textContent = D.moddir || '—';
  $('infoCfg').textContent = D.cfg || '—';
  $('infoMarker').textContent = String(D.marker || '—');
  $('infoBackup').textContent = (D.backupOk === '1' ? t('s084') + String((D.factoryList || []).length) + t('s085') : t('s093')) +
    (D.impure === '1' ? ' · ' + t('s086') : '') + (D.disabled === '1' ? ' · ' + t('s089') : '');
  $('infoTs').textContent = String(D.ts || '—') + ' · ' + t('d_snapshot');
  $('infoDirs').textContent = joinArr('dirList');
  $('infoCommon').textContent = joinArr('commonList');
  $('infoFactory').textContent = joinArr('factoryList');
  $('infoExt').textContent = joinArr('extList');
  $('infoReadme').textContent = joinArr('backupReadme');
}

/* ---------- 弹层 ---------- */
function uiConfirm(msg) {
  return new Promise(function (resolve) {
    var box = $('ask');
    $('askTitle').textContent = t('s137');
    $('askMsg').textContent = msg;
    $('askYes').textContent = t('s138'); $('askNo').textContent = t('s139');
    box.hidden = false; ASK_RESOLVE = resolve; hideLoading(); syncGuard();
    function done(v) {
      box.hidden = true;
      $('askYes').onclick = null; $('askNo').onclick = null;
      ASK_RESOLVE = null; syncGuard();
      if (LOCK) showLoading();
      resolve(v);
    }
    $('askYes').onclick = function () { done(true); };
    $('askNo').onclick = function () { done(false); };
  });
}
function dsec(title, val, live) {
  var d = document.createElement('div'); d.className = 'dsec';
  var h = document.createElement('div'); h.className = 'dsec-t';
  h.textContent = title + (live ? ' · ' + t('d_live') : '');
  var v = document.createElement('div'); v.className = 'dsec-v' + (val ? '' : ' na');
  v.textContent = val || t('d_na');
  d.appendChild(h); d.appendChild(v);
  return d;
}
function showBackupInfo() {
  var D = diag(), body = $('detailBody');
  body.innerHTML = '';
  var note = t('d_note');
  if (EXEC_OK !== true) note += '\n' + t('s175');
  $('detailNote').textContent = note;
  body.appendChild(dsec(t('s114'), D.moddir || '', false));
  body.appendChild(dsec(t('s115'), D.cfg || '', false));
  body.appendChild(dsec('marker', String(D.marker || ''), false));
  body.appendChild(dsec(t('s116'), joinArr('dirList'), false));
  body.appendChild(dsec(t('s117'), joinArr('commonList'), false));
  body.appendChild(dsec(t('s118'), joinArr('backupReadme'), false));
  body.appendChild(dsec('factory', joinArr('factoryList'), false));
  body.appendChild(dsec(t('s119'), joinArr('extList'), false));
  body.appendChild(dsec(t('d_status'), (D.backupOk === '1' ? t('s084') : t('s093')) +
    (D.impure === '1' ? ' · ' + t('s086') : '') + (D.disabled === '1' ? ' · ' + t('s089') : ''), false));
  body.appendChild(dsec(t('d_ts'), String(D.ts || '') + ' · ' + t('d_snapshot'), false));
  $('detail').hidden = false; syncGuard();
  status(t('s171'), false, 'ok');
  if (EXEC_OK === true) {
    probe('ls -1 ' + MODDIR).then(function (o) {
      var v = String(o || '').trim();
      if (v && !/no such file|not found|denied/i.test(v))
        body.insertBefore(dsec(t('s116') + ' · ' + t('d_live'), v, true), body.firstChild);
    }).catch(function () {});
  }
}
function closeDetail() { if (closeDetailLayer()) syncGuard(); }
function loadBackupInfo() {
  var D = diag();
  if (D.backupOk === '1') {
    $('backupInfo').textContent = t('s176') + ' · ' + t('s084') +
      String((D.factoryList || []).length) + t('s085') +
      (D.impure === '1' ? t('s086') : t('s087'));
    return Promise.resolve(true);
  }
  if (EXEC_OK !== true) { $('backupInfo').textContent = t('s082'); return Promise.resolve(false); }
  $('backupInfo').textContent = t('s093');
  return Promise.resolve(false);
}
function copyLog() {
  var txt = logEl.textContent || '';
  try {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(txt).then(function () { status(t('s172'), false, 'ok'); },
        function () { status(t('s173'), false, 'warn'); });
    } else status(t('s173'), false, 'warn');
  } catch (e) { status(t('s173'), false, 'warn'); }
}

/* ---------- 配置生成 ---------- */
function runAction() {
  status(t('s161'), true, 'accent');
  return job('action').then(function (r) {
    if (r.errno === 124) { line(t('s162')); status(t('s162'), true, 'warn'); return false; }
    if (r.errno === 0) { status(t('s170'), false, 'ok'); return true; }
    line('✗ rc=' + r.errno + (r.stdout ? ' ' + r.stdout : ''));
    status('✗ rc=' + r.errno + ' ' + t('s038'), false, 'err');
    return false;
  });
}
function refreshUI() {
  return reloadPkgScript().then(function () {
    DIAG_CACHE = null;
    return load();
  }).then(function () {
    var have = {};
    CACHE.forEach(function (x) { have[x.pkg] = 1; });
    var missing = SESSION_ADDS.filter(function (x) { return !have[x.pkg]; });
    if (missing.length) {
      CACHE = missing.concat(CACHE);
      missing.forEach(function (x) { FRESH[x.pkg] = 1; });
    }
    SESSION_ADDS.forEach(function (x) { if (!FRESH[x.pkg]) FRESH[x.pkg] = 1; });
    if (missing.length) { render(CACHE, REP); updateSummary(); updateNavCount(); }
    setTimeout(function () { loadBackupInfo().catch(function () {}); }, 0);
    return CACHE;
  }).catch(function (e) { line(t('s041') + e.message); return CACHE; });
}
function removePkg(it) {
  return job('applydel', [it.chain, it.pkg]);
}
function guard(items) {
  var n2 = items.filter(function (x) { return x.chain !== '1.0'; }).length;
  var n1 = items.filter(function (x) { return x.chain === '1.0'; }).length;
  if (!n2 || !n1) throw new Error(t('s033'));
}
function renderCand() {
  var el = $('candList'), sig = currentLang() + '|' + JSON.stringify(CAND);
  $('candCount').textContent = CAND.length ? String(CAND.length) : '';
  if (sig === LAST_CAND && el.children.length) return;
  LAST_CAND = sig;
  el.innerHTML = '';
  if (!CAND.length) {
    var e = document.createElement('div');
    e.className = 'cand-empty'; e.textContent = t('h_cand_empty');
    el.appendChild(e); return;
  }
  for (var i = 0; i < CAND.length; i++) {
    (function (it) {
      var row = document.createElement('div'); row.className = 'crow';
      var nm = document.createElement('span'); nm.className = 'pname'; nm.textContent = it.pkg;
      var meta = document.createElement('div'); meta.className = 'crowmeta';
      var ch = document.createElement('span'); ch.className = 'chip'; ch.textContent = it.chain;
      var del = document.createElement('button'); del.className = 'mini danger'; del.textContent = t('s019');
      del.onclick = function () {
        CAND = CAND.filter(function (x) { return x.pkg !== it.pkg; });
        renderCand();
      };
      meta.appendChild(ch); meta.appendChild(del);
      row.appendChild(nm); row.appendChild(meta); el.appendChild(row);
    })(CAND[i]);
  }
}
function addToCand() {
  if (LOCK) return;
  var chain = $('chain').value === '1.0' ? '1.0' : '2.0', raw = $('pkg').value.trim();
  if (!raw) { status(t('h_cand_empty'), false, 'sub'); return; }
  var parts = raw.split(/[\s,;，；]+/), added = 0, lastDup = '';
  for (var i = 0; i < parts.length; i++) {
    var pkg = parts[i];
    if (!pkg) continue;
    if (!PKG_RE.test(pkg)) { status(t('s042'), false, 'err'); return; }
    if (CACHE.some(function (x) { return x.pkg === pkg; }) ||
        CAND.some(function (x) { return x.pkg === pkg; })) { lastDup = pkg; continue; }
    CAND.push({ chain: chain, pkg: pkg }); added++;
  }
  $('pkg').value = '';
  renderCand();
  if (added) status(t('cand_ok') + added + t('s182'), false, 'ok');
  else if (lastDup) status(t('cand_dup') + lastDup, false, 'warn');
}
function clearCand() {
  if (LOCK || !CAND.length) return;
  CAND = []; renderCand(); status(t('cand_cleared'), false, 'sub');
}
function confirmApply() {
  if (LOCK) return;
  hold();
  var n = CAND.length;
  status(n ? t('s044') + n + t('s182') : t('cand_rebuild'), true, 'accent');
  afterPaint(function () {
    var args = [];
    for (var i = 0; i < CAND.length; i++) args.push(CAND[i].chain, CAND[i].pkg);
    var step = n ? job('batch', args) : job('action');
    return step.then(function (r) {
      need(r, t('cand_fail'));
      CAND = []; SESSION_ADDS = []; renderCand();
      status(n ? t('cand_ok1') + n + t('cand_ok2') : t('s170'), false, 'ok');
      return refreshUI();
    });
  }).then(function () { release(); })
    .catch(function (e) { line('✗ ' + e.message); status('✗ ' + e.message, false, 'err'); release(); });
}
function remove(it) {
  if (LOCK) return;
  hold();
  status(t('s056') + it.pkg, true, 'accent');
  var rest = CACHE.filter(function (x) { return !(x.chain === it.chain && x.pkg === it.pkg); });
  afterPaint(function () {
    var step;
    try { guard(rest); step = Promise.resolve(true); } catch (e) { step = Promise.reject(e); }
    return step.then(function () { return removePkg(it); })
      .then(function (r) {
        need(r, t('s060'));
        delete FRESH[it.pkg]; delete AUTOSET[it.pkg];
        SESSION_ADDS = SESSION_ADDS.filter(function (x) { return x.pkg !== it.pkg; });
        status(t('s170'), false, 'ok');
        return refreshUI();
      });
  }).then(function () { release(); })
    .catch(function (e) { line('✗ ' + e.message); status('✗ ' + e.message, false, 'err'); release(); });
}

/* ---------- 重启 / 复原 ---------- */
function doReboot() {
  if (LOCK) return;
  hold();
  if (CAND.length || $('pkg').value.trim()) {
    status(t('cand_reboot_hint'), false, 'warn'); release(); return;
  }
  uiConfirm(t('s063')).then(function (yes) {
    if (!yes) { status(t('s064'), false, 'sub'); release(); return; }
    return afterPaint(function () {
      return probe('cat ' + MODDIR + '/.applied_pkgs').then(function (snap) {
        var a = String(snap || '').trim();
        var b = CACHE.map(function (x) { return x.chain + ' ' + x.pkg; }).join('\n').trim();
        if (!a || a !== b) return runAction().then(function (ok) { if (!ok) throw new Error(t('s079')); });
      }).then(function () {
        status(t('s081'), true, 'warn');
        return exec1('reboot');
      }).then(function (r) {
        if (r.stdout) raw(r.stdout);
        release();
      }).catch(function (e) { line('✗ ' + e.message + ' ' + t('s080')); status('✗ ' + e.message, false, 'err'); release(); });
    });
  });
}
function doRestore() {
  if (LOCK) return;
  hold();
  uiConfirm(t('s096') + t('s097') + t('s098')).then(function (yes) {
    if (!yes) { status(t('s099'), false, 'sub'); release(); return; }
    status(t('s100'), true, 'accent');
    return afterPaint(function () {
      return job('restore').then(function (r) {
        if (r.errno === 0) status(t('s103'), false, 'ok');
        else status(t('s105') + r.errno, false, 'err');
        release();
      });
    });
  }).catch(function (e) { line('✗ ' + e.message); release(); });
}
function doUndo() {
  if (LOCK) return;
  hold();
  afterPaint(function () {
    return job('undo').then(function (r) {
      if (r.errno === 0) status(t('s110'), false, 'ok');
      else status(t('s112'), false, 'err');
      release();
    }).catch(function () { line(t('s112')); release(); });
  }).catch(function () { line(t('s112')); release(); });
}

/* ---------- 绑定与启动 ---------- */
function bind() {
  $('btnLangZh').onclick = function () { doSwitchLang('zh'); };
  $('btnLangEn').onclick = function () { doSwitchLang('en'); };
  $('btnAdd').onclick = addToCand;
  $('btnApply').onclick = confirmApply;
  $('btnCandClear').onclick = clearCand;
  $('pkg').onkeydown = function (e) { if (e.key === 'Enter') addToCand(); };
  $('btnClear').onclick = function () { logEl.textContent = ''; line(t('s125')); };
  $('btnTermDetail').onclick = showBackupInfo;
  $('btnTermApply').onclick = confirmApply;
  $('btnTermCopy').onclick = copyLog;
  $('btnReload').onclick = function () { refreshUI().then(function () { status(t('s120') + CACHE.length + t('s121'), false, 'ok'); }); };
  $('btnListReboot').onclick = doReboot;
  $('tab0').onclick = function () { goPage(0); };
  $('tab1').onclick = function () { goPage(1); };
  $('tab2').onclick = function () { goPage(2); };
  $('btnBackupInfo').onclick = showBackupInfo;
  $('btnRestore').onclick = doRestore;
  $('btnUndo').onclick = doUndo;
  $('btnReboot').onclick = doReboot;
  $('btnInfoDetail').onclick = showBackupInfo;
  $('btnInfoReboot').onclick = doReboot;
  $('btnDetailClose').onclick = closeDetail;
  $('btnDetailRefresh').onclick = showBackupInfo;
  $('btnDetailReboot').onclick = function () { closeDetail(); doReboot(); };
}

applyI18n();
initPager();
bind();
status(t('s126'), true, 'accent');
showLoading();
setTimeout(function () { if (!BOOT_DONE) hideLoading(); }, 10000);
initLang().then(function () { return locate(); })
  .then(function (info) {
    return load().then(function (items) {
      status(t('s120') + items.length + t('s130') + info.src, false, 'ok');
      BOOT_DONE = true; hideLoading(); renderCand();
      setTimeout(function () {
        probe('echo __KSU_OK__').then(function (o) {
          EXEC_OK = /__KSU_OK__/.test(String(o || ''));
          return loadBackupInfo();
        }).then(function () {
          return probe('cat ' + EXT + '/.need_reboot');
        }).then(function (nr) {
          if (nr && nr.indexOf('need_reboot') >= 0 && !/no such file|not found|denied/i.test(nr)) {
            status(t('s028'), false, 'warn');
          }
        }).catch(function () {});
      }, 0);
      return items;
    });
  }).catch(function (e) {
    line(t('s041') + e.message);
    status(t('s136'), false, 'warn');
    BOOT_DONE = true; hideLoading();
  });
})();

# COMB-欧加真插帧模块 · 开源仓库

[English](README.md) | [简体中文](README.zh.md)

> **文档时间戳（内容截止）：2026-12-26 23:59:59 CST (UTC+8)**
> **打包生成时间戳：2026-12-28 19:52:31 CST (UTC+8)**
> 本仓库所述设计、原始资料、事实基线、红线，范围截至 2026-12-26；
> 之后仅有按既定设计的实现、回归与打包动作，无新增设计。

按「包名清单」为欧加真机型补齐游戏助手插帧所需的三份系统配置。
三份配置全部从本机 `/my_product` 现取现改，不内置任何机型成品文件。

| 项 | 值 |
|---|---|
| 模块 ID | `oplus_frameinsert_extension` |
| 版本 | `1.0 Beta` (versionCode=100) |
| 作者 | Baithiah |
| 许可 | GPL-3.0（见 [LICENSE](LICENSE)） |
| 本地构建 | `sh build.sh`（仅本地生成；仓库和 Release 不附安装包） |

## 这个仓库解决什么问题

拿到本仓库的人（或另一个 AI），不看任何聊天记录也能知道：

1. **最原始的输入是什么** —— `original/` 保存三份原厂配置样本、从零成功报告、只读提取脚本与 /data 应急归位包；
2. **这一版怎么做出来的** —— `docs/02_从零制作指南.md`、`module/README.txt`；
3. **装上后系统里发生什么** —— `docs/03_运行原理.md`；
4. **哪些地方绝对不能动** —— `docs/04_不可动红线.md`；
5. **怎么验证改得对** —— `docs/06_验证与排障.md`。

## 阅读顺序

```
module/README.txt               ← 唯一权威总纲（从 0 开始的完整说明）
docs/00_阅读顺序与时间戳.md
docs/01_原始输入与事实基线.md
docs/02_从零制作指南.md
docs/03_运行原理.md
docs/04_不可动红线.md          ← 改代码前必读
docs/05_文件清单.md
docs/06_验证与排障.md
docs/07_版本许可与截止声明.md
```

## 快速开始

```sh
# 1) 生成可刷 zip（zip 根即模块根）
sh build.sh

# 2) 刷入 → 重启一次 → 打开模块卡片「WebUI」
# 3) 加包名：输入 → 加入候选（可连续/粘贴多个）→ 确认生效 → 立即重启生效
```

Rust 校验二进制可重编（可选，缺失时自动回退 awk）：

```sh
rustup target add aarch64-unknown-linux-musl
sh module/common/build_comb_scan.sh
```

## 原理一句话

按包名定链（2.0 新链 / 1.0 旧链，绝不跨链）→ 把包写进两份配置的所有对应槽位
→ `post-fs-data` 早于 Zygote 挂载 → `/data` 侧云控/注册/能力位缓存与配置层一致
→ 会话复位 → 重启一次。生效是五级 AND，缺一环即断。

WebUI 侧：清单/诊断/字典/链报告全是静态资源；重命令由 `async_run.sh` 后台化，
完成信号写 `webroot/job_<id>.js`，页面用静态资源探测，等待期零 root 命令调用；
`comb-scan`（Rust 静态二进制）把逐包 26+ 次全量 awk 扫描压成一次读齐四份配置。

## 红线速览（详见 docs/04）

- 1.0 包绝不进 2.0 名单 / `resv1` / 云控列表；
- 不 `pm clear com.oplus.cosa`、`com.oplus.games`；不强覆盖 `/data` 副本；
- `/data` 侧铁律：先停进程再写 SharedPreferences，写完不再强停；
- `post-fs-data.sh` 不得加 sleep / setprop / 循环；
- 备份不可跳过，卸载/复原脚本必须自包含；
- 装期断言、五段注入顺序、动态派生键与档位、字典 256 键对齐，全部不可删。

## 诚实边界

生效仍需重启一次。**配置层齐 ≠ 一定出帧**：硬件链、游戏内部限帧器、
COSA 判定、温控自动关超帧不在覆盖范围内。机制中「系统按版本二选一」
「云控填充 resv1」「整块 frameQuality 校验失败后回落」均为配置结构 +
对照实验 + 诊断快照推出的**推断**，非 COSA 闭源代码反编译所得。

## 目录

```
README.md  LICENSE  .gitignore  VERSION  TIMESTAMP.md  build.sh  CHANGELOG.md
module/     可刷模块完整源码（71 文件）
original/   最原始输入与事实基线
docs/       分章细化文档
```

英文文档索引：[docs/en/README.md](docs/en/README.md)。

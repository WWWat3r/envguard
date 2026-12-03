# EnvGuard

Windows 开发环境体检：一条命令，把「为什么装不上 / 昨天还能跑今天报错」变成一张 11 行表格。

Single-file PowerShell. No modules, no installers, no network calls.

## 为什么会有这个

90% 的 Windows 开发环境故障，事后复盘都落在这几类：

- 用户 PATH 里躺着早就删掉的目录，或者同一个目录重复出现三次
- `LongPathsEnabled` 没开，深层依赖树直接炸
- 执行策略是 Restricted，脚本一行都跑不了
- 某个 Junction（软链）指向的盘早就挪走了
- 系统盘只剩 4 GB，npm 装到一半失败
- npm registry 卡在代理后面，每次 install 都要等 3 分钟

这些都不需要重装系统，只需要有人一次性给你列清楚。EnvGuard 就是那张表。

## 快速开始（免费精简版）

免费版检查 5 项，只读，不改任何东西：

- PowerShell 版本
- git 是否可用、是否配了身份
- node / npm
- 用户 PATH 的死链与重复项
- 各磁盘剩余空间（取最紧的那块）

     powershell -NoProfile -ExecutionPolicy Bypass -File envguard-lite.ps1

## 完整版（19.9 元，一次买断）

完整版多出 6 项检查 + 3 项一键修复 + 报告输出：

| 能力 | 精简版 | 完整版 |
|---|---|---|
| 检查项 | 5 | 11 |
| PATH 死链清理（先备份） | - | 有 |
| LongPathsEnabled 开启 | - | 有 |
| ExecutionPolicy 修正 | - | 有 |
| Markdown 报告（给人看） | - | 有 |
| JSON 报告（给 CI 看） | - | 有 |
| 退出码语义（0/1 可直接接流水线） | - | 有 |
| Junction 完整性检查（`-Watch`） | - | 有 |
| registry 连通性与耗时 | - | 有 |
| 团队内部部署授权 | - | 有 |

购买后立即拿到 License Key 并下载 zip（脚本 + 说明书 + 示例报告）：

**购买入口 → [https://troops-kde-converter-protein.trycloudflare.com](https://troops-kde-converter-protein.trycloudflare.com)**

微信扫码付款 → 页面自动发放 Key → 下载。不需要注册。

## 它不会做的事

- 不改系统级 PATH
- 不安装 / 卸载任何软件
- 不碰注册表里 LongPaths 之外的键
- 不联网

修复前一律先写备份（`%TEMP%\envguard-userpath-*.bak`）。

## 兼容性

Windows 10 / 11 / Server 2019+，Windows PowerShell 5.1 与 PowerShell 7 均可。

## License

- 精简版（本仓库内的 `envguard-lite.ps1`）：MIT，随意使用与修改
- 完整版：商业授权，购买后可自用与团队内部部署，可修改；不得二次销售或作为付费课程赠品批量分发

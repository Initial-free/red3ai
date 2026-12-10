# 首次游戏加载测试

测试日期：2026-12-10  
状态：通过  
目的：只验证构建产物能被游戏识别和加载，不评价 AI 决策质量

## 已安装位置

`C:\Users\20305\Documents\Red Alert 3\Mods\RA3HumanLikeAIProbe`

包含：

- `BasicAIModProbe.big`
- `BasicAIModProbe.skudef`
- `BasicAIModProbe.sha256`

BIG SHA-256：

`C2DC0470ECE8519AD8D871DAA0712C82AE9AB650C5A2CC2726A552D65FE2673A`

## 打开游戏

本机已经验证：直接启动 `RA3_1.12.game` 即使补上 `-config` 和 `-modConfig` 也会失败。RA3BattleNet 成功启动 Remix 时，游戏进程除了两个配置参数，还加载了平台注入的 `NativeDll.dll`。

因此当前本地探针必须通过 RA3BattleNet 的启动链测试。可直接使用的游戏 Mod 列表只包含平台已登记的 Mod；本项目尚未登记。不得在未确认的情况下覆盖或替换 Remix。

## 最低通过标准

- 游戏能回到主菜单，不崩溃。
- Mod 列表中可看到 `BasicAIModProbe`。
- 启动后遭遇战界面和 AI 设置能够打开。
- 选择一张原版地图，能够进入对局。
- 对局中 AI 至少完成基地建设并生产单位。
- 退出到桌面无立即崩溃。

## 失败时请记录

- 出错发生在哪一步。
- 是否能看见 Mod 名称。
- 完整错误提示或截图。
- `RA3BattleNet\logs` 或游戏日志中最新错误。
- 先不要删除测试文件或改游戏目录，以便定位。

## 当前对照结论

- 原版游戏不带 Mod 可以正常启动。
- 通过 RA3BattleNet 正常启动 Remix 时，实际命令同时传入 `-modConfig` 和基础 `-config`。
- 直接执行完全相同的命令仍然失败，因为平台注入的 `NativeDll.dll` 不在脚本启动链中。
- 错误文本曾明确显示缺少 `data\mapmetadata.manifest`；补齐地图元数据后故障签名仍未变化。
- 因此当前必须先解决“如何让 RA3BattleNet 启动这个本地 Mod”的登记/启动槽问题，不应继续修改 AI 决策 XML。

## 最终加载结果

在用户确认后，临时备份 Remix 的两个文件，并用 `BasicAIModProbe` 的 BIG 和 `Skudef` 占用 Remix 启动槽。通过 RA3BattleNet 正常启动后，游戏能够正常运行，加载验证通过。

测试结束后已恢复原始 Remix：

- `Remix_0.3.7.big`：`26BC2E301298586B8A3C59AB8D2E9365F477AE47A195F1CE58AEBB8AF003938C`
- `Remix_0.3.7.skudef`：`9A6C39FDF8FE1FDA3996B72B912EA5FB7609D65A798A51572DA8E0AE18BDCD22`

## 本次不评价

- 这个探针仍是 Basic AI Mod 1.1 的原始行为，没有实现新的 Human-like 决策。
- 本次不验证 RA3BattleNet 双机联机。
- 本次不验证七个最终 AI 目标。

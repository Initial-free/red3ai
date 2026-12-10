# 首次游戏加载测试

测试日期：2026-12-10  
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

1. 确认红警3和 RA3BattleNet 均未运行。
2. 启动红警3的 Mod UI。Steam 版可临时在启动参数中加入 `-ui`；当前本地版本也可使用同等的 1.12 Mod 浏览器入口。
3. 进入 `Game Browser` 或中文“游戏浏览器”。
4. 打开 `Mods` 页签。
5. 确认列表中出现 `BasicAIModProbe`。
6. 选择该 Mod，点击 `Launch Game` 或“启动游戏”。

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
- `BasicAIModProbe`、`AdvancedAITest` 和已安装的 `Remix` 都从本地 Mod 启动链退出。
- 错误文本曾明确显示缺少 `data\mapmetadata.manifest`；补齐地图元数据后故障签名仍未变化。
- 因此当前阻塞是整体 Mod 启动环境，不应继续修改 AI 决策 XML 来尝试修复。

## 本次不评价

- 这个探针仍是 Basic AI Mod 1.1 的原始行为，没有实现新的 Human-like 决策。
- 本次不验证 RA3BattleNet 双机联机。
- 本次不验证七个最终 AI 目标。

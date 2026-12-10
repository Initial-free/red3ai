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

RA3BattleNet 启动 Remix 的成功命令同时包含基础配置和 Mod 配置。只使用 `-ui` 会选择 Mod，但不会正确挂载基础 1.12 配置。

先关闭正在运行的 Remix/红警3，然后在项目根目录运行：

```powershell
powershell -NoProfile -File .\tools\launch-sdk-probe.ps1
```

该脚本等价于：

```text
RA3_1.12.game -xres 1920 -yres 1080 -ui
  -modConfig "C:\Users\20305\Documents\Red Alert 3\Mods\RA3HumanLikeAIProbe\BasicAIModProbe.skudef"
  -config "F:\software\red\playtwo\Red Alert 3\RA3_chinese_t_1.12.SkuDef"
```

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
- 此前单独使用 `-ui` 或只传 `-modConfig`，都会因缺少基础 1.12 配置而失败。
- 错误文本曾明确显示缺少 `data\mapmetadata.manifest`；补齐地图元数据后故障签名仍未变化。
- 因此当前应先使用包含两项配置参数的标准启动命令，不应继续修改 AI 决策 XML 来尝试修复。

## 本次不评价

- 这个探针仍是 Basic AI Mod 1.1 的原始行为，没有实现新的 Human-like 决策。
- 本次不验证 RA3BattleNet 双机联机。
- 本次不验证七个最终 AI 目标。

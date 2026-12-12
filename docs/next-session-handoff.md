# Red Alert 3 Human-like AI Mod：下一阶段交接文档

更新日期 2026-12-12。继续 Red3AiEnhance 时，先看遭遇战排查和策略维护入口。

## 遭遇战入口崩溃排查（2026 年 12 月 12 日）

旧版 Studio 1.0 点击「遭遇战」即崩溃。2026 年 12 月 12 日的三条记录均为 `RA3_1.12.game` `1.12.3444.25830`、异常 `0xc0000005`、模块偏移 `0x004861e0`。故障指令读取 AI 人格 `<Side>` 列表元素。旧包 15 个人格的磁盘重定位和阵营导入记录均存在，仍需运行时寄存器和当前人格才能确定原因。`SuperiorAI108` 也覆盖这九个原版人格 ID。

| 位置 | 本次变更 |
| --- | --- |
| [人格注册](../src/Red3AiEnhance/Data/Personalities/Red3AiEnhanceWallPersonalities.xml)和[继承基类](../src/Red3AiEnhance/Data/Personalities/Red3AiEnhanceWallPersonalityBases.xml) | 五个中间人格用 `type="instance"` 引入供继承，正式包只导出九位原版指挥官和独立增强欧列格。 |
| [SDK 构建](../tools/build-red3aienhance.ps1) | 打包原版 1.12 地图索引。`Maps12.big` 提供 `mapmetadata.manifest`，`Maps11.big` 提供 `.bin`、`.imp` 和 `.relo`。两包都随带 `mod.str` 和 `mod.version`。`-OlegOnlyDiagnostic` 在独立构建快照跳过九位原版人格覆盖。 |
| [收入校验](../tools/test-red3aienhance-income.ps1) | 正式包必须导出 10 个人格，对照包必须导出 1 个人格。每个人格各有一条倍率为 `1.0`、难度掩码为 `0xF` 的记录。 |

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-red3aienhance.ps1 -BuildName skirmish-fix-20261212
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-red3aienhance.ps1 -BuildName skirmish-oleg-only-20261212 -OlegOnlyDiagnostic
python .\build\skirmish-fix-20261212\verify-skirmish-packages.py
```

两次 SDK 构建均为退出码 0、0 Error、0 Critical。正式 BIG 导出 269 个资产，对照 BIG 导出 260 个资产。两个 BIG 的 10 个条目均与各自打包目录逐字节一致。四份地图索引也与原版归档逐字节一致。验证了「欧列格（增强版）」文案、1.12 SKUDEF、各人格的 `<Side>` 重定位及阵营导入和四档收入。正式包相较上一版 CLI 包仅移除五个继承人格的导出，其余 269 个资产的实例 ID、有效载荷、重定位、导入和引用表均相同，涵盖九位指挥官的策略注册与联机标识。正式包与诊断包的唯一区别是九个原版人格覆盖。Remix 配置沿用原设定，建包在工作区完成。[回读日志](../build/skirmish-fix-20261212/verify-skirmish-packages.log) · [正式构建摘要](../build/skirmish-fix-20261212/build-summary.json) · [对照构建摘要](../build/skirmish-oleg-only-20261212/build-summary.json)

1. 先用[正式包](../build/skirmish-fix-20261212/dist/)的同目录 BIG 和 SKUDEF。进入遭遇战后，依次切换三阵营、展开 AI 指挥官菜单、核对「欧列格（增强版）」、选原版地图并核对玩家与 AI 槽位，然后实际开局。
2. 若正式包还在遭遇战入口崩溃，改用[欧列格对照包](../build/skirmish-oleg-only-20261212/dist/)的整对同名文件，用相同启动方式重测。若对照能进，应继续隔离九个人格覆盖。若两包均崩溃，记录两次新事件的异常码及模块偏移，结合共用资源和加载链继续定位。
3. 之后按原流程把[源码](../src/Red3AiEnhance/)复制到 SDK Mods，用 `EALAModStudio.exe` 重编和测对局。Studio 中启用 **Copy STR File**，核对增强欧列格名称。如果 Studio 包和 CLI 包表现不同，优先对比两包的流组织和 BIG 目录。策略实战见[指挥官档案](ai-commanders/README.md)和[围墙验收](wall-ai-handoff.md#对局验收)。

## Red3AiEnhance 策略维护入口

2026 年 12 月 11 日的工作区构建为 `all-commanders-main-attack-20261211`。源码根目录是 `F:\Work\GameMaking\red3\src\Red3AiEnhance`。SDK Mod 与地图元数据编译成功，BIG 已逐条回读。九位原版指挥官的围墙、反制、扩张、侦察与主攻策略均已接入，其中新增围墙和策略的实战表现交由用户在 `EALAModStudio.exe` 验收。

| 改动范围 | 直接打开 |
| --- | --- |
| 九位主攻出击与撤退、阈值和回放 | [指挥官档案](ai-commanders/README.md#凶残出击与撤退)、[状态及微操 XML](../src/Red3AiEnhance/Data/States/Red3AiEnhanceMainAttackStates.xml) |
| 看某位指挥官何时启用策略 | [该指挥官的档案](ai-commanders/README.md)，再按档案内的人格 ID 查 [人格注册 XML](../src/Red3AiEnhance/Data/Personalities/Red3AiEnhanceWallPersonalities.xml) |
| 反制、扩张和侦察 | [指挥官档案](ai-commanders/README.md)的对应小节，其中记录各状态 XML 和触发条件 |
| 围墙落点、通路、补建和占位 | [围墙交接](wall-ai-handoff.md)，其中列出矿场、策略、命令和各阵营状态的源码 |
| 查看编译和打包证据 | [构建摘要](../build/all-commanders-main-attack-20261211/build-summary.json)、[资产回读](../build/all-commanders-main-attack-20261211/verify-main-attack.log) |

当前源码由 `Data/SkirmishAIIncludes.xml` 注册。维护主攻直接编辑状态及人格 XML。对照 SDK 时，回读脚本内有状态与管理器的原版映射，可按名称查单个定义。工作区的构建脚本会读取 SDK 文件并将输出留在 `build/`。本地参考包 `SuperiorAI108.7z` 的解包目录为 `build/superior-all/`。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-red3aienhance.ps1 -BuildName all-commanders-main-attack-20261211
python .\build\all-commanders-main-attack-20261211\verify-main-attack.py
```

回读以 `all-commanders-scout-20261211` 为基线，核对 20 个凶残插槽及 231 个其余旧资产。其中包含独立「欧列格（增强版）」和之前的围墙、反制、扩张与侦察资源。十个人格交矿倍率均为 100%，地图元数据和 `mod.str` 与基线一致。待实测项见[主攻回放清单](ai-commanders/README.md#主攻构建与回放验收)及[围墙清单](wall-ai-handoff.md#对局验收)。

以下编号章节保存早期 `BasicAIModProbe` 加载探针的记录。

## 1. 新会话启动方式

新会话应先读取：

1. 本文件
2. `docs/decisions-ra3-ai.md`
3. `docs/project-state-ra3-ai.md`
4. `docs/toolchain-ra3-ai.md`
5. `docs/test-load-probe.md`
6. `src/basic-ai/README.md`

然后检查：

```powershell
git -c safe.directory='F:/Work/GameMaking/red3' status --short --branch
git -c safe.directory='F:/Work/GameMaking/red3' log -5 --oneline
```

当前预期分支为 `main`，工作区应干净。最近一次有效验证提交为
`1d8a3d1 docs: record successful RA3BattleNet load test`。

## 2. 当前结论

以下内容已经实际验证：

- 原始红警3 1.12 可以正常启动。
- `BasicAIModProbe` 已通过 RA3BattleNet 的平台注入链成功加载进游戏。
- 直接启动 `RA3_1.12.game` 不能替代 RA3BattleNet 客户端；直接启动即使传入
  `-config` 和 `-modConfig`，也因没有平台注入的 `NativeDll.dll` 而失败。
- XML 工程模式构建为 0 Error、0 Critical。
- 构建结果可稳定生成正确的
  `mod.manifest/.bin/.imp/.relo/.str/.version`。
- 相同源码连续构建得到相同的 BIG 哈希。
- 临时占用 Remix 启动槽的测试已通过，Remix 原始文件随后已恢复并完成哈希校验。

因此：

- 当前 Mod 包和构建链不是阻塞。
- 不要再用“直接运行游戏”或“只加 `-ui`”来诊断 Mod。
- 后续真正阻塞只剩：安全、可重复地让 RA3BattleNet 启动本地测试 Mod，
  以及开始设计第一批 AI 行为实验。

## 3. 关键路径

### 项目根目录

`F:\Work\GameMaking\red3`

### 可维护 AI XML 源码

`src\basic-ai\BasicAIModv1.1`

主要文件：

- `Data\Mod.xml`
- `Data\SkirmishAIIncludes.xml`
- `Data\Soviet\Vasoka.xml`
- `Data\Allied\Callum.xml`
- `Data\Japan\Haeji.xml`
- `Data\NewStates.xml`
- `Data\NewOpeningMoves.xml`
- `Data\NewMicroManagers.xml`
- `Data\NewTargetHeuristics.xml`

兼容资源：

`src\basic-ai\compat\advanced-ai\additionalmaps`

### 构建与合并工具

- `tools\build-sdk-probe.ps1`
- `tools\merge-sage-assets.ps1`

### 构建产物

- `build\sdk-probe\dist\BasicAIModProbe.big`
- `build\sdk-probe\dist\BasicAIModProbe.skudef`
- `build\sdk-probe\dist\BasicAIModProbe.sha256`

当前验证过的 BIG 哈希：

`C2DC0470ECE8519AD8D871DAA0712C82AE9AB650C5A2CC2726A552D65FE2673A`

### SDK

`F:\software\red\SDK\RA3 MODSDK-X`

SDK 必须保持在外部，不复制进 Git，不随 Mod 发布。关键工具：

- `tools\BinaryAssetBuilder.exe`
- `tools\MakeBig.exe`

构建环境必须使用 .NET 3.5。系统当前已安装。

### 游戏

- 游戏根目录：`F:\software\red\playtwo\Red Alert 3`
- 基础配置：`RA3_chinese_t_1.12.SkuDef`
- Mod 目录：`C:\Users\20305\Documents\Red Alert 3\Mods`
- RA3BattleNet：`F:\software\red\play\RA3BattleNet`
- 当前已安装客户端文件版本：`1.5.5.1`
- 本地前端曾提示可用版本：`1.5.5.2`

## 4. 构建流程

在项目根目录运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-sdk-probe.ps1
```

脚本会：

1. 校验 SDK 关键文件哈希。
2. 从 `src\basic-ai\BasicAIModv1.1\Data\Mod.xml` 构建 Mod 流。
3. 编译 SDK 自带 `MapMetaData.xml`。
4. 使用本地 PowerShell 合并器生成 `mod.bin/.imp/.relo`。
5. 加入 `mod.str`、版本文件、地图元数据和 Advanced AI 地图兼容层。
6. 使用 `MakeBig.exe` 生成最终 BIG。
7. 写入 SHA-256 文件。

构建中间文件全部写入 `build\sdk-probe`，不会写系统临时目录。

## 5. 游戏加载方式

### 已验证可用

RA3BattleNet 成功启动 Remix 时的进程命令包含：

```text
RA3_1.12.game
  -xres 1920
  -yres 1080
  -ui
  -modConfig "...\Remix\Remix_0.3.7.skudef"
  -config "F:\software\red\playtwo\Red Alert 3\RA3_chinese_t_1.12.SkuDef"
```

同时，游戏进程加载了平台注入的：

`F:\software\red\play\RA3BattleNet\RA3BattleNetData\Contents\NativeDll.dll`

### 已验证无效

- 只运行游戏的 `-ui`。
- 直接启动 `RA3_1.12.game`。
- 只传 `-modConfig`。
- 同时传 `-config` 和 `-modConfig`，但不经过 RA3BattleNet 注入。

### 已验证测试方式

经用户明确同意后，曾临时备份并替换 Remix 的两个文件：

- `Remix_0.3.7.big`
- `Remix_0.3.7.skudef`

随后通过 RA3BattleNet 启动“Remix”，实际加载了 `BasicAIModProbe`，游戏正常启动。

原始 Remix 已恢复，哈希如下：

- BIG：`26BC2E301298586B8A3C59AB8D2E9365F477AE47A195F1CE58AEBB8AF003938C`
- Skudef：`9A6C39FDF8FE1FDA3996B72B912EA5FB7609D65A798A51572DA8E0AE18BDCD22`

不要在未再次获得用户明确同意时替换 Remix 或其他已有 Mod。

## 6. 下一阶段的首要任务

### 任务 1：建立安全、可重复的本地 Mod 启动槽

目标是让新会话能够在不覆盖 Remix 的前提下反复测试 `BasicAIModProbe`。

优先方案：

1. 研究 RA3BattleNet 本地 Mod 注册格式，使用一个独立 Mod ID。
2. 若平台不允许本地注册，建立独立测试安装或专用启动槽。
3. 只有在前两种方案不可行时，才考虑临时替换 Remix，并且每次都要：
   - 先取得用户同意；
   - 备份原文件；
   - 记录 SHA-256；
   - 测试后恢复并复核哈希。

完成标准：

- 不修改原版安装即可进入游戏；
- 不覆盖 Remix；
- 每次都可明确确认当前加载的是测试包；
- 可重复启动，失败时不破坏用户环境。

### 任务 2：选择第一个 AI 行为探针

不要一开始同时改七项目标。第一个探针只验证一条完整行为链，建议从以下之一选择：

- 扩张时机：在高收入、安全基地状态下增加第二座精炼厂。
- 侦察：发现敌方陆军主力后派出对应侦察单位。
- 生产反制：检测敌方空军数量上升后切换防空生产。
- 进攻与撤退：兵力优势不足时不进攻，损失达到阈值后撤退。

建议首个探针优先做“扩张时机”，因为：

- 当前 `BasicAIModv1.1` 已有 `ExpansionMicroManager`、经济 Build State 和扩张 Target Heuristic；
- 原版 AI 的经济行为容易在回放和建筑数量中观察；
- 比多玩家威胁判断更适合作为首个闭环。

选定后，在决策记录中写明：

- 目标 Personality；
- 使用的阵营；
- 测试地图；
- 初始条件；
- 必须观察到的行为；
- 不应出现的行为；
- 验收指标。

### 任务 3：建立可验证测试场景

至少需要：

- 一个纯原版基线；
- 一个增强 Personality；
- 固定地图、固定阵营、固定 AI 难度和固定资源；
- 至少 5 局同类测试；
- 记录建筑数量、单位组成、侦察时间、首次进攻时间、撤退次数和结束时间；
- 保留回放。

当前不假设引擎提供完整行为日志；如果需要日志，必须先验证可用的地图脚本或数据输出方式。

## 7. AI 开发顺序

推荐按以下顺序推进：

1. 扩张与经济重投资。
2. 侦察与威胁信息获取。
3. 根据可见敌方组成改变生产。
4. 集结、进攻与撤退。
5. 陆地、水面、空中的动态投入。
6. 多人队伍中的友军协同。
7. 多个真人玩家的分别威胁评估。

前三项先在一个阵营完成，之后再扩展到三阵营。不能因为单阵营原型通过就宣称首版
三阵营完成。

## 8. 必须保持的设计约束

- 游戏版本：1.12。
- AI 与人类使用相同资源、视野、情报、生产和冷却规则。
- 不使用隐藏资源、全图视野或隐藏生产加速。
- 难度通过决策质量、反应速度、风险偏好和协同变化。
- 技术实现只使用 XML/INI/脚本/地图和官方 SDK 支持的数据机制。
- 不修改游戏二进制，不使用运行时注入作为项目 AI 实现方案。
- RA3BattleNet 的平台注入只用于启动和联机环境，不属于 AI 逻辑实现。
- 三阵营最终都必须达到全部七项 AI 目标。

## 9. 来源与分发风险

- `BasicAIModv1.1` 没有找到作者、项目页或许可证。
- `JonnysSuperiorAI109` 没有找到许可证。
- Advanced AI 1.2 的 README 仅给出 ModDB 作者名 `Exorcyde`，没有许可证。
- 用户确认已获使用许可，但无法提供授权范围或书面证据。
- 项目在授权证据补齐前必须按私有工程管理，不公开上传或公开分发。
- EA Tools & Materials EULA 限制 SDK 的复制和再分发。

## 10. 当前待确认

- 目标 RA3BattleNet 版本继续使用 `1.5.5.1`，还是升级到 `1.5.5.2`。
- 如何让平台安全启动本项目的独立本地 Mod。
- 首个测试 Personality、阵营和地图。
- 行为指标的具体量化验收阈值。
- 如何标注自有回放并获取合法的高分段公开样本。
- 三阵营全部完成前如何组织分支和版本号。
- 第三方授权证据。

## 11. 给新会话的建议开场指令

可以直接发送：

```text
先阅读 docs/next-session-handoff.md、docs/decisions-ra3-ai.md 和
docs/toolchain-ra3-ai.md。继续 Red Alert 3 Human-like AI Mod 项目，
先解决独立本地测试 Mod 的平台启动槽，再建立第一个“扩张时机”行为探针。
在修改游戏目录或替换 Remix 前必须单独征得我的确认。
```

## 12. 不要重复踩的坑

- 不要用 `--help` 调 BAB；它使用 `/` 风格参数。
- 不要在 CLR4 兼容模式默认构建；当前已安装并使用 .NET 3.5。
- 不要用 BAB `/singleFile` 模式生成分片 `.asset` 后直接打包；必须先合并流。
- 不要把 `mo.version` 当成标准文件名；输出包应提供 `mod.version`。
- 不要只使用 `-ui` 或只使用 `-modConfig` 启动本地 Mod。
- 不要直接启动 `RA3_1.12.game` 并用它判断 Mod 包是否正确。
- 不要在未同意、未备份、未记录哈希的情况下替换 Remix。
- 不要把执行正确得到 `Game crash` 的 `.skudef` 或 BIG 误判为 AI XML 错误。

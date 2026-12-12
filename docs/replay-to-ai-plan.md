# 从高手录像提炼 Red3AiEnhance 的策略

2026 年 12 月 11 日。本文用于启动独立的录像分析会话。

## 可行范围

**可以离线从高手录像提炼可解释的开局和转兵规则，再写成 RA3 AI XML。** 建议以红警 3 原版 1.12 的苏联 1v1 为首批研究对象。从开局建筑顺序、首批兵种和首次转兵时间开始。高手身份、操作语义和当时可见敌情分别验证。现有 SDK 的 AI XML 可配置开局、启发式条件、生产候选、分队和目标。模型权重推理、完整战场状态还原和逐指令复现高手微操超出了这条 XML 路线的范围。

## 录像工具能提供什么

- 核对的 `NeWive/RA3ReplayParser` 提交为 `b21465ae6567c49ba23f032a92cf41c621a86bc3`。公开的 `parseReplay(absPath)` 返回游戏版本、地图、玩家和开局配置等录像头信息。C++ 算出了首块偏移 `firstChunkLoc`，公开接口中没有命令块循环或时间线输出。README 的录像体格式记录了命令块、时间码和命令 ID，可用来实现或交叉验证解码。扩展这个库和单独实现解码器都可行，先用本机样本判断哪条路径工作量更小。 [入口源码](https://github.com/NeWive/RA3ReplayParser/blob/b21465ae6567c49ba23f032a92cf41c621a86bc3/index.js#L1-L13) · [原生实现](https://github.com/NeWive/RA3ReplayParser/blob/b21465ae6567c49ba23f032a92cf41c621a86bc3/src/replay.cc#L131-L357) · [录像体格式](https://github.com/NeWive/RA3ReplayParser/blob/b21465ae6567c49ba23f032a92cf41c621a86bc3/ReadMe.md#L294) · [可交叉比对的格式资料](https://github.com/Abgetrennter/RA3-Replay-Format)
- 本机 `C:\Users\20305\Documents\Red Alert 3\Replays` 有两份 1.12 录像可作试样。此前的临时抽查从混乱火山湖的一条苏联时间线读到了约 `0:38` 防空步兵、`1:10` 战熊、`3:13` 铁锤的排队指令。这三个点可作为对照线索，仍需用游戏录像确认。试样的高手身份、单位实际产出和玩家视野尚待核实。

## 实施顺序和验收

### 1. 导出可复核的录像时间线

用两份本机录像做命令行工具的验收样本。导出 JSONL 或 CSV，附一条从项目根目录可复跑的命令。最少记录录像版本、匿名玩家槽位、原始时间码、折算游戏时间、动作类型、单位或建筑原始 ID、映射名称和数量。核对玩家槽位是否正确，区分真人、AI 和观战者。确认时间换算依据；保留原始时间码便于核查倍速和计时差异。

优先覆盖建筑开工或放置、单位排队与取消。通过游戏回放抽查几处时间点，分别记录指令、取消和实际落地或出厂，注明哪些结果只能由人工确认。报告已确认解码的命令块数、可计数命令中的已识别比例、未知命令 ID 及失败位置。边界无法安全识别时，记录受影响的块并标记覆盖范围。报告仅保留匿名槽位和经过验证的对局标签，省略录像头里的 IP。

### 2. 从同版本高手样本提炼策略

为每场记录来源、版本、地图、起始资金、阵营对阵及选手身份依据。优先找有比赛记录或可靠排名依据的苏联 1v1，再按对方阵营和地图分组。训练或调参使用整局分组，验证保留完整对局及未参与调参的选手。样本少时先做描述统计并标注样本数。

首份报告列出常见开局顺序、首批兵种比例、首个科技或生产转折、首次转兵时间及偏离常见顺序的对局。先用手工规则当基线，有足够带标签样本后再尝试浅决策树。对每条规则记录适用条件、样本数、命中率、反例和回退行为，并在留出录像上对照固定开局。判断「因敌情转兵」时，从选手视角手工标注当时已侦察到的威胁，并尽量确认自己的科技和生产能力。只有全局录像信息或推测时，将可见性、资金或转兵动机标为未知。决策输入只使用当时可得且游戏中可以复现的信息。

### 3. 将一条候选规则写入 XML 并做对照

| 录像里提炼的行为 | SDK 表达方式 | 对局验证 |
| --- | --- | --- |
| 建筑顺序、首批兵种及时间窗口 | `SkirmishOpeningMove` 的 `Order`、`Build`、`Time`。不同开局用人格中的 `OpeningMove` 条件选择。 | 观察建筑落地和单位出厂顺序及实际时差，检查钱不够时能否继续正常运营。 |
| 敌情变化后调整出兵 | `AIBuildStateDefinition` 的 `Heuristic` 和 `BuildEntry`。优先复用已有的威胁类别、距离过滤和生产候选机制。 | 同图同资金对比可见威胁、相同威胁藏在迷雾中及无威胁三种情况。记录首批反制单位和触发延迟。检查威胁消失后的生产变化。 |
| 分遣骚扰和主力进攻 | `AIStrategicStateDefinition` 的 `Tactic`、`TargetHeuristic` 和队伍模板。实际效果由引擎执行。 | 查看小队是否分开行动、主力是否仍能集结，以及同一批单位是否被多个任务争抢。留作后续阶段。 |

SDK 依据在 `F:\software\red\SDK\RA3 MODSDK-X\Schemas\xsd\SkirmishAI`，重点是 `AssetTyeSkirmishOpeningMove.xsd` 和 `AssetTypeAIStateDefinition.xsd`。XSD 可以确认合法字段，迷雾过滤、生产评分和行动时机以对局结果为准。若当前启发式会响应迷雾中的威胁，先找能够验证的可见条件，无法表达时暂缓该转兵规则。 [本项目开局与战术](../src/Red3AiEnhance/Data/States/Red3AiEnhanceSovietStates.xml) · [本项目反制生产](../src/Red3AiEnhance/Data/States/Red3AiEnhanceSovietProduction.xml)

首轮只接入一条通过录像验证的规则，挂在增强欧列格 `Red3AiEnhanceOleg` 的凶残难度，沿用其中文显示名与独立的 Mod 构建流程。保持四档 100% 收入、玩家等额初始资金和正常生产花费，检查候选开局没有 `Deposit` 注资。现有构建脚本可生成 `.big` 与 `.skudef`，产物读取脚本已经在当前基线的编译资产上确认单条 100% 收入记录、难度掩码 15。游戏内实际收入和可见性需要另测。使用单独的构建输出保留对照版本，由用户操作 EALAModStudio 和游戏。 [欧列格档案](ai-commanders/soviet/oleg.md) · [构建脚本](../tools/build-red3aienhance.ps1) · [收入验证脚本](../tools/test-red3aienhance-income.ps1) · [基线构建记录](../build/red3aienhance-oleg-fair-20261211/build-summary.json)

在同地图、出生位、起始资金、对手和测试脚本下对比原版凶残欧列格、当前增强版和录像策略候选版。记录开局顺序、首次交矿后的收入、首次转兵、可见与迷雾对照，以及能否在联机房间正常选中并开局。原版凶残的经济加成会影响绝对出兵速度。评估录像规则是否改进决策时，以两个 100% 收入的增强版本为主。

## 可直接粘贴到新会话

```text
工作区是 F:\Work\GameMaking\red3。请先读 docs/replay-to-ai-plan.md 和 docs/ai-commanders/soviet/oleg.md，然后开始做「从红警 3 高手录像提炼增强欧列格策略」。

第一阶段先核对 NeWive/RA3ReplayParser 的录像头接口和命令块格式，用 C:\Users\20305\Documents\Red Alert 3\Replays 里的两份 1.12 录像做出可复跑的命令行事件导出和苏联开局分析报告。抽查时间、玩家槽位、排队、取消和实际出厂，报告解析覆盖率及未知字段。请在工作区内交付脚本、运行命令和结果。高手身份需要来源佐证，玩家未必看见的敌情标为未知。

第二阶段用有可靠来源的同版本苏联 1v1 高手录像提炼开局及首次转兵规则，按整局及选手留出验证。等第一条规则经过录像验证，再用独立构建测试候选 XML。沿用增强欧列格 ID 和显示名，保持 100% 收入、等额初始资金、无注资，保持 Red3AiEnhance 独立于 Remix。对照原版与现有增强版，重点验证实际开局、转兵和迷雾下的行为。保留工作区已有改动。请给我游戏内的抽查步骤，EALAModStudio 和游戏由我操作，不用 computer-use。
```


## 当前实现状态（2026-12-11）

`RA3ReplayParser/src/replay.cc` 已扩展为从录像头给出的 `firstChunkLoc` 读取并保留完整原始 chunk 流；`RA3ReplayParser/export-replays.js` 按 README 所列固定长度及 standard-layout 解码已知命令，生成匿名玩家槽位的完整 JSON 时间线。未知或 special 命令会保留原始字节并报告受影响块，不能据此宣称语义解码完整。由用户编译原生模块后，从项目根目录运行：

```powershell
node .\RA3ReplayParser\export-replays.js --out .\handoff\replay-export `
  "C:\Users\20305\Documents\Red Alert 3\Replays\最新回放.RA3Replay" `
  "C:\Users\20305\Documents\Red Alert 3\Replays\最新录像.RA3Replay"
```

从 `RA3ReplayParser` 目录直接运行 `node .\export-replays.js` 也会自动选取上面两份本机录像，并将生成文件放在 `handoff/replay-export/`。收到结果后先核对终止块、时间、槽位和生产/取消字段，并报告原始块覆盖率、已识别命令比例、未知命令和失败偏移；在游戏中核对排队、取消与实际出厂之前，不开始训练拟合或写入欧列格 XML。

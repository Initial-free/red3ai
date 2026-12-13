# Red3AiEnhance 指挥官档案

核对日期为 2026 年 12 月 12 日。原版基准取自本机 RA3 1.12 SDK 的 `AIPersonalityLibrary.xml`、开局和战略状态定义。中文名取自本机游戏的 `ChineseT.big` 和 `Lang-ChineseT11.big`。各档案以凶残（`BRUTAL`）为主。

## 2026 年 12 月 12 日构建与遭遇战复测

当前构建导出九位增强人格：苏联为欧列格增强、莫斯克文增强、夏娜增强；盟军为温伦增强、吉尔利斯增强、利塞特增强；升阳为晋三增强、贤治增强、直美增强。删除 `Red3AiEnhanceSovietBalanced` 后，三阵营各保留三个增强槽位，原版三位仍由游戏原版提供。九个人格的阵营引用以及四档 100% 收入已通过 BIG 回读。围墙、反制、扩张、侦察、主攻、联机配置、地图槽位和 Remix 设置均保留。正式构建为 [commander-menu-nine-20261212](../../build/commander-menu-nine-20261212/)，BIG SHA-256 为 `51B3472AA6965CA5619344A29712BB206F5822586CCE490C1C7F595969120C5B`。遭遇战菜单及实际对局仍待复制到 SDK Mods 后用 `EALAModStudio.exe` 验证。

## 凶残围墙（九位共用）

矿场完工后可用 280 矿购买一次围合。三阵营共用 28 个矿场局部点位，矿点位于矿场朝向一侧，侧边留出两段相邻墙位供矿车通行。升阳在矿场核心展开为成品后使用这套规则。

地面部队进入中心位于陆地且有建造范围的基地时，主基地与扩张基地分别在间隔窗口内尝试以 50 矿建造五段前沿墙。最近受袭的基地优先，墙线按基地前沿选址。单段被摧毁后，AI 可花 10 矿沿原位置补建。放置由建造助手检查，同一笔付款最多尝试三次，超时后放弃。

九位增强指挥官继续使用对应原版开局、策略和联机标识，在四个难度均配置 100% 收入。围墙主动建造仅登记在凶残。围合连续性、矿车路线、前沿落点和补建仍待对局验证。[围墙交接与验收清单](../wall-ai-handoff.md)

## 凶残近距反制（九位共用）

九位增强指挥官在开局完成后可按附近敌军构成增加反制候选。苏联由三位增强人格共用苏联规则，盟军和升阳各使用本阵营的兵种。候选通过 SDK 的 `BEST_UNIT_EXPECTED` 参与常规生产评分，和原有人格的生产状态一同生效。

| 威胁 | 距离上限 | 最低敌军价值 | 筛选条件 |
| --- | ---: | ---: | --- |
| 空军 | 650 | 900 | 可攻击的飞机，排除无人机 |
| 装甲 | 550 | 1800 | 可攻击的载具，排除飞机、船只和矿车 |
| 步兵 | 500 | 1000 | 可攻击的步兵 |

距离和价值按 SDK 启发式计量。候选仍受科技、生产设施和资金约束。敌方熊或狗在出兵设施附近时，供选择的部分反制步兵会被屏蔽。敌方磁暴步兵在设施附近时，同样会屏蔽部分地面车辆。

- 盟军和升阳各有三条新增状态。[盟军与升阳反制源码](../../src/Red3AiEnhance/Data/States/Red3AiEnhanceAlliedJapanProduction.xml)
- 苏联三条状态供三位苏联增强人格共用。[苏联反制源码](../../src/Red3AiEnhance/Data/States/Red3AiEnhanceSovietProduction.xml)
- 各阵营原版人格的基类把本阵营三条状态登记在 `BRUTAL`。入口加载三阵营状态。[人格注册](../../src/Red3AiEnhance/Data/Personalities/Red3AiEnhanceWallPersonalities.xml) · [AI 入口](../../src/Red3AiEnhance/Data/SkirmishAIIncludes.xml)

## 凶残常规扩张（九位共用）

九位增强指挥官在凶残使用一条本阵营的常规扩张任务，距上次扩张的时间门槛从 60 秒调为 45 秒。任务要求开局完成、基地 600 游戏距离内无已知敌军、附近矿点已用满，且当前没有在建的科技建筑、工厂或超武。每次最多运行一份任务。实际出发还取决于目标、护卫和生产条件。

| 阵营 | 扩张与选址 |
| --- | --- |
| 苏联 | 扩张车，`ExpansionHeuristic` 选址，使用 `SimpleExpansion` 的 140 距离参数。护卫模板允许 1–8 个单位，最低战力优势比为 1.0。 |
| 盟军 | 矿车，`ExpansionHeuristic` 选址，使用 `SimpleExpansion` 的 200 距离参数。护卫模板允许 1–8 个单位，最低战力优势比为 1.0。 |
| 升阳 | 矿场核心，用 `RefineryPlacementHeuristic` 选址并精确展开。保留最早 200 秒与空矿点距敌方至少 400 游戏距离的条件，护卫模板允许 1–8 个单位。 |

三阵营沿用 SDK 的 `ExpansionMicroManager`。三个增强人格在各自原槽位替换对应的凶残注册；欧列格增强继续走自己的公平扩张继承链。扩张任务定义、注册与 AI 入口分别在[扩张状态](../../src/Red3AiEnhance/Data/States/Red3AiEnhanceExpansionStates.xml)、[三阵营人格](../../src/Red3AiEnhance/Data/Personalities/Red3AiEnhanceWallPersonalities.xml)和[AI 入口](../../src/Red3AiEnhance/Data/SkirmishAIIncludes.xml)。

### 扩张构建与回放验收

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-red3aienhance.ps1 -BuildName all-commanders-expansion-20261211
```

SDK 命令行完成 Mod 编译、地图元数据编译和 BIG 打包。两次编译均为退出码 0、0 Error、0 Critical。Mod 产出 251 个资产片段，日志有 586 条警告，地图元数据有 0 条警告。新扩张状态引用的 `ExpansionHeuristic`、`RefineryPlacementHeuristic`、`ExpansionMicroManager` 均在 SDK 的 `Global.manifest` 中找到。

二进制回读确认新增三条状态进入 Mod manifest，九位原版指挥官各在原槽位引用本阵营一条凶残常规扩张，其余注册和人格载荷与近距反制基线一致。独立增强欧列格、开局和所有其他既有 manifest 资产的载荷及引用表与基线一致。十个人格在四个难度均为 100% 收入。BIG 内 11 个文件与打包输入一致，五份地图元数据和 `mod.str` 与基线一致。BIG 为 1,607,879 字节，SHA-256 为 `4541CB461171FC048F010C22AD07AC34FA84675637F14A36BCD77623012C033C`。

[BIG](../../build/all-commanders-expansion-20261211/dist/Red3AiEnhance.big) · [SKUDEF](../../build/all-commanders-expansion-20261211/dist/Red3AiEnhance.skudef) · [构建报告](../../build/all-commanders-expansion-20261211/build-summary.json) · [二进制回读](../../build/all-commanders-expansion-20261211/verify-expansion.log) · [BAB 日志](../../build/all-commanders-expansion-20261211/bab-build.log)

1. 三阵营各用一位原版指挥官跑凶残对照。用相同地图、出生点和起始资金与近距反制基线比较，记录本地矿点用满、首次派出扩张单位、部署和形成可采矿点的时间。继续观察第二次扩张间隔及同一时刻的扩张队数。
2. 在基地附近保持敌军压力，再撤离。核对压力期间是否暂缓启动新任务，撤离后是否恢复。另在工厂在建时记录扩张队列，复查护卫与正面防守是否争抢同一批单位。
3. 选陆图、沿岸和岛图核对选点、护卫路径、苏联扩张车与盟军矿车的部署。升阳另查 200 秒门槛、核心能否到达并展开、敌军接近空矿点时是否另择目标，以及成品陆地矿场围墙是否保留采矿通路。
4. 在联机房核对版本、地图槽位和人格选项。用困难与凶残各做一次对照，并单独核对「欧列格（增强版）」标识、15 熊开局及经济。围墙仍按[围墙交接清单](../wall-ai-handoff.md)验收。

## 凶残开局后侦察（九位共用）

新增任务可在对局第 90–240 秒启动。门槛为开局已完成且基地周围 500 游戏距离内无已知敌军。每位 AI 同时最多运行一份新增任务，每份任务配置一个目标和一个低优先级侦察单位。任务使用原版目标筛选与微操。夏娜原有的步兵侦察继续保留。

| 阵营 | 侦察单位和目标 |
| --- | --- |
| 苏联 | 战熊，使用 `ScoutMicroManager` 前往威胁较低的敌方建筑。 |
| 盟军 | 军犬，使用 `ScoutMicroManager` 前往威胁较低的敌方建筑。 |
| 升阳 | 爆裂无人机，使用 `BurstDroneHarassmentMicroManager`。优先低威胁的地面或水面矿车，之后考虑低威胁建筑。 |

单位由 `CreateUnits` 和 `ObjectFilter IncludeThing` 指定。战熊和军犬使用两栖移动过滤，爆裂无人机使用空中移动过滤。三条状态在各自阵营人格基类中紧随凶残扩张注册，由九位原版指挥官继承。独立「欧列格（增强版）」继续使用自己的战略继承链。[侦察状态](../../src/Red3AiEnhance/Data/States/Red3AiEnhanceScoutStates.xml) · [人格注册](../../src/Red3AiEnhance/Data/Personalities/Red3AiEnhanceWallPersonalities.xml) · [AI 入口](../../src/Red3AiEnhance/Data/SkirmishAIIncludes.xml)

### 侦察构建与回放验收

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-red3aienhance.ps1 -BuildName all-commanders-scout-20261211
python .\build\all-commanders-scout-20261211\verify-scout.py
```

Mod 和地图元数据的 SDK 编译均退出 0，0 Error、0 Critical。Mod 产出 254 个资产片段。BAB 报告 589 条警告，扩张基线为 586 条。侦察涉及的四个原版目标筛选和微操资产均已按 ID 在 SDK `Global.manifest` 中核对。二进制回读确认九位原版人格各有一条本阵营凶残侦察，三阵营基类也各登记一次，插入点都紧随凶残扩张。其余战略顺序和 225 份其它旧资产与扩张基线一致。十个人格四档收入均为 100%。BIG 的 11 个条目均与打包输入逐字节一致，五份地图元数据和 `mod.str` 与扩张基线一致。SKUDEF 目标为 RA3 1.12。

[BIG](../../build/all-commanders-scout-20261211/dist/Red3AiEnhance.big) · [SKUDEF](../../build/all-commanders-scout-20261211/dist/Red3AiEnhance.skudef) · [构建报告](../../build/all-commanders-scout-20261211/build-summary.json) · [二进制回读](../../build/all-commanders-scout-20261211/verify-scout.log) · [回读脚本](../../build/all-commanders-scout-20261211/verify-scout.py)

1. 三阵营各用一位凶残指挥官，在同地图、同出生点下与扩张基线对照。记录开局完成、首次排产、单位出发和首个目标的时间。观察新增任务是否确实派出战熊、军犬或爆裂无人机，以及同一时刻的新增侦察队数。夏娜单独记录原有侦察队。
2. 覆盖开局尚未完成、基地受压、敌军撤到 500 距离外三种情形。分别在 240 秒前后撤压，记录是否暂缓或启动新任务，以及已经派出的侦察单位到 240 秒时如何处理。
3. 用陆图、沿岸和岛图记录移动路线与卡位。升阳同时放置可达矿车和敌方建筑，核对目标优先级。分别用空闲和繁忙的生产队列观察侦察是否与开局、扩张或防守争用资金和产能。
4. 用困难作对照，复核凶残专属注册。联机地图槽位、围墙和矿车通路仍按[围墙交接清单](../wall-ai-handoff.md)验收。

## 凶残出击与撤退

九位原版人格在原战略顺序中拆分 20 个凶残主攻注册，使用 15 个状态和四个微操管理器。温伦与晋三各使用三个状态，其余各使用两个。新状态延续各指挥官的原版启动条件、目标顺序、编队规模和兵种筛选。战术的 `DisbandAfterRetreatTeamSize` 为 `999`，直美两条状态也接入该参数。其余难度沿用对应的 SDK 注册，独立「欧列格（增强版）」沿用自身的陆海主攻。[状态和微操](../../src/Red3AiEnhance/Data/States/Red3AiEnhanceMainAttackStates.xml) · [九位人格注册](../../src/Red3AiEnhance/Data/Personalities/Red3AiEnhanceWallPersonalities.xml) · [资源入口](../../src/Red3AiEnhance/Data/SkirmishAIIncludes.xml)

| 编队 | 出击 `MinPowerAdvantage` | 撤退 `RetreatPowerAdvantage` |
| --- | --- | --- |
| 莫斯克文的陆海游击队 | 1.05 | 1.0，沿用原版 |
| 其余八位的人格主攻编队 | 1.15 | 0.65 |

四个微操管理器的 `RetreatMinDistanceFromBase` 为 650，`RetreatMinDistanceToFallback` 为 350，单位为游戏距离。其余微操字段沿用对应 SDK 管理器。

### 主攻构建与回放验收

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-red3aienhance.ps1 -BuildName all-commanders-main-attack-20261211
python .\build\all-commanders-main-attack-20261211\verify-main-attack.py
```

SDK 的 Mod 和地图元数据编译均退出 0，0 Error、0 Critical。Mod 产出 288 个 `.asset` 片段，主 manifest 有 274 条记录。BAB 有 600 条警告，较侦察基线多 11 条。主攻新增警告涉及的 13 个原版目标筛选 ID 均在 SDK `Global.manifest` 找到，并与主攻状态的编译引用吻合。二进制回读确认新增 34 条资产、20 个凶残注册及其位置、231 个其余旧资产逐字节一致、十个人格四档收入均为 100%。BIG 的 11 个条目均与打包输入一致，五份地图元数据和 `mod.str` 与侦察基线一致。SKUDEF 目标为 RA3 1.12。[构建报告](../../build/all-commanders-main-attack-20261211/build-summary.json) · [回读日志](../../build/all-commanders-main-attack-20261211/verify-main-attack.log) · [BIG 与 SKUDEF](../../build/all-commanders-main-attack-20261211/dist/)

1. 用同地图、同出生点对照侦察基线。观察兵力占优时能否发起主攻、势均力敌时是否长期积兵、交战失利后何时撤退，以及存活单位能否重新编队。用困难档与独立「欧列格（增强版）」核对差异。
2. 单独观察莫斯克文两条游击任务，记录攻守转换和来回折返。用近岸、群岛等地图检查直美舰队的退路、沿岸卡位与撤退后重新出击。
3. 用[围墙验收清单](../wall-ai-handoff.md#对局验收)复核矿车通路、地面威胁下的墙线、占位重试及原位补墙，同时检查联机房的人格与地图槽位。

## 苏联

| 指挥官 | 当前 Mod 状态 | 原版或增强版的主要打法 |
| --- | --- | --- |
| [欧列格增强](soviet/oleg.md) | 凶残使用围墙、近距反制、45 秒扩张门槛、开局后侦察和主攻撤退，独立人格走公平扩张 | 公平收入、熊群开局、按空军／装甲／步兵压力调整配兵 |
| [莫斯克文增强](soviet/moskvin.md) | 凶残使用围墙、近距反制、45 秒扩张门槛、开局后侦察和主攻撤退 | 恐怖机器人或镰刀开局，小队打了就走 |
| [夏娜增强](soviet/zhana.md) | 凶残使用围墙、近距反制、45 秒扩张门槛、开局后侦察和主攻撤退 | 双刃开局，空军骚扰与基洛夫编队 |

## 盟军

| 指挥官 | 当前 Mod 状态 | 原版打法 |
| --- | --- | --- |
| [温伦增强](allies/warren.md) | 凶残使用围墙、近距反制、45 秒扩张门槛、开局后侦察和主攻撤退 | 均衡开局，步兵战车骚扰与陆海推进 |
| [吉尔利斯增强](allies/giles.md) | 凶残使用围墙、近距反制、45 秒扩张门槛、开局后侦察和主攻撤退 | 机场开局，维和轰炸机抢节奏，对升阳混编阿波罗 |
| [利塞特增强](allies/lissette.md) | 凶残使用围墙、近距反制、45 秒扩张门槛、开局后侦察和主攻撤退 | 步兵和多功能步兵车开局，直升机支援与间谍渗透 |

## 升阳帝国

| 指挥官 | 当前 Mod 状态 | 原版打法 |
| --- | --- | --- |
| [晋三增强](empire/shinzo.md) | 凶残使用围墙、近距反制、45 秒扩张门槛、开局后侦察和主攻撤退 | 天狗、打击者 VX 和运输车分队，主力陆海推进 |
| [贤治增强](empire/kenji.md) | 凶残使用围墙、近距反制、45 秒扩张门槛、开局后侦察和主攻撤退 | 机甲工厂速出天狗，升二级后补 VX |
| [直美增强](empire/naomi.md) | 凶残使用围墙、近距反制、45 秒扩张门槛、开局后侦察和主攻撤退 | 海军开局，分队袭击水域和沿岸建筑 |

## 怎样验收增强版

1. **构建。** 沿用 EALAModStudio，勾选第 8 步「复制额外文件」。检查新 `.skudef` 的 `add-big` 指向这次生成的 `.big`。包内 `data/mod.str` 应含九个 `Personality:Red3AiEnhance...` 键及九个以「增强」结尾的名称。`data/mod.manifest` 应含九个人格、熊群开局以及新增战略与反制生产状态。具体资产名见各指挥官档案。
2. **进入联机房间。** 用游戏浏览器加载本次构建，核对三阵营各自的三位增强名称，再选苏联、凶残和「欧列格增强」。另开一局选同难度的原版「欧列格」做对照。两局保持地图、双方出生点、阵营、初始资金和其他房间设置一致。
3. **先对比开局。** 选两个出生点之间有陆路的原版地图。回放里按顺序记录首批建筑、连续出熊的数量、第一批镰刀和战车工厂时间。再看熊群是否成队、何时出发、实际扑向建筑还是拦截步兵。岛图另做一组对照。
4. **验证收入与转兵。** 补一组同条件交矿收入对照，再分别用近距空军、装甲和步兵测试配兵，把威胁出现到 AI 首次排反制兵种的时间记下来。具体对照见[欧列格回放检查表](soviet/oleg.md#回放检查表)。

| 构建版本和房间 | 地图、出生点和初始资金 | 选择的人格 | 首批建筑和单位 | 熊群出发时间、数量、目标 | 扩张或骚扰观察 |
| --- | --- | --- | --- | --- | --- |
| | | 欧列格 | | | |
| | | 欧列格增强 | | | |

## 构建与回放验收

2026 年 12 月 11 日在工作区用 SDK 命令行构建。Mod 与地图元数据均为退出码 0、0 Error、0 Critical，Mod 的 587 条警告与围墙基线一致。构建输出 248 个 Mod 资产片段，比围墙版新增 6 个。二进制检查确认十个人格都有本阵营的三条凶残反制状态，四档收入倍率均为 100%。九位原版指挥官的其余生产条目保留，增强欧列格人格与两份 Mod 开局资产的有效载荷和引用表与围墙版相同。BIG 内 11 个文件均与打包输入逐字节一致，五份地图元数据和 `mod.str` 与围墙版逐字节一致。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-red3aienhance.ps1 -BuildName all-commanders-counter-production-20261211
```

[BIG](../../build/all-commanders-counter-production-20261211/dist/Red3AiEnhance.big) · [SKUDEF](../../build/all-commanders-counter-production-20261211/dist/Red3AiEnhance.skudef) · [构建报告](../../build/all-commanders-counter-production-20261211/build-summary.json)

SHA-256 `5F21D3DDF2422C3EA563E2E51510FA660F7346F6D15C5311AA6A060403F1F533`

待对局验证：

1. 先用每阵营一位凶残指挥官分别做无威胁对照和有威胁测试。保持地图、出生点、起始资金、指挥官和威胁进入时间一致。开局完成后分别用空军、地面载具和步兵达到门槛，记录首次排入对应兵种的时间、配比和威胁撤离后的队列。原版生产状态也可能选择同一兵种，结合对照局判断新增规则的影响。
2. 在科技或资金不足时重复对照，观察候选受限时的生产。用熊或狗压兵营、磁暴步兵压工厂，记录受限制的候选和随后生产的单位。
3. 在联机房确认九位原版指挥官及独立增强欧列格可选。复核原版指挥官的开局和主要战术、增强欧列格的 15 熊开局及同难度开局收矿收入。围墙的局内验收沿用[围墙检查表](../wall-ai-handoff.md)。

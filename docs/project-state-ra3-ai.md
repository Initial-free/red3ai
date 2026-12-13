# Red Alert 3 Human-like AI Mod：项目现状与可行性报告

报告日期：2026-12-09  
阶段：只读调查与需求定义  
对应决策记录：[decisions-ra3-ai.md](decisions-ra3-ai.md)
三阵营指挥官档案与回放验收见 [AI 指挥官档案](ai-commanders/README.md)。

## 1. 执行摘要

现有资料证明，红警3原生多人 AI 具备大量可配置组件，包括 Personality、Strategic State、Build State、Opening Move、Micro Manager、Target Heuristic 和 Budget State。三个参考包已经覆盖三阵营、陆海空、扩张、侦察、防守、占领与多种开局等主题，因此“完全依赖固定一段脚本”不是唯一现状。

但当前证据不能证明以下目标能在“只修改 XML/INI/脚本/地图和官方 SDK 资源”的边界内完整实现：

- 根据敌方兵种组合形成连续、可解释的生产重规划。
- 在多人混战中分别维护不同真人和 AI 的威胁模型。
- 在不同战场结构与兵力状态下自主判断彻底撤退或反击。
- 达到高分段竞技玩家的动态决策水平。

这些能力的名称和参数存在，不等于运行时行为已经达到目标。下一阶段必须先做一个可测量、可回滚的单 Personality 原型，再决定是继续扩展原生组件，还是将不可实现的目标明确降级或列为技术阻断。

## 2. 已确认的目标与边界

- 产品目标：独立主 Mod，在不增加隐藏资源、视野或生产作弊的前提下增强三阵营 AI。
- 首版范围：苏联、盟军、升阳帝国都必须完成全部七项 AI 目标。
- 人类参照：高分段竞技玩家。
- 公平规则：AI 与人类遵守相同的资源、视野、情报、生产和技能冷却规则。
- 难度差异：来自反应、侦察、风险判断、扩张、规模与协同，不来自隐藏数值加成。
- 游戏版本：首个 MVP 只正式支持 `1.12`。
- 技术边界：仅使用 XML、INI、脚本、地图和官方 SDK 支持的资源；不修改二进制，不使用运行时注入。
- 多人平台：RA3BattleNet。
- 首发形式：手工分发完全相同的 BIG/`skudef` 包；平台上架另行验证。
- 工程基线：`BasicAIModv1.1` 的原始 XML。
- 第三方包：用户确认可以使用；授权证据暂时无法提供。

## 3. 当前项目目录

```text
red3/
├─ BasicAIModv1.1.zip
├─ JonnysSuperiorAI109.zip
├─ ra3advancedai12.zip
└─ docs/
   ├─ decisions-ra3-ai.md
   └─ project-state-ra3-ai.md
```

调查开始时没有 Git 仓库，也没有构建产物、源码工程或工具链目录。

| 文件 | 大小 | SHA-256 | 内容时间 |
| --- | ---: | --- | --- |
| `BasicAIModv1.1.zip` | 52,085 字节 | `41F1822089ADC26A0D59F9C219C4E8D857846B736A9D57AF90E9663124C21A8E` | 2013-04-22 |
| `JonnysSuperiorAI109.zip` | 1,587,809 字节 | `A7899830F4F71463DF8FACE695F6212CC1F2B02F0D6BAF2A1498325ADA9F40E3` | 2019-12-05 |
| `ra3advancedai12.zip` | 1,223,180 字节 | `A49C793D6F0824BDA2E92FD23DF9960A1F02A78C5D445988B0AB427175FEE6E2` | 2018-09-22 |

## 4. 模块与文件说明

### 4.0 Red3AiEnhance 独立开发线（2026-12-11）

- 新 Mod 源码位于 `src/Red3AiEnhance`，构建脚本为 `tools/build-red3aienhance.ps1`；与 Remix 和旧 `BasicAIModProbe` 输出分开。
- 当前原型是 BRUTAL 苏联增强版 Oleg：陆地开局按正常生产账户排队 15 只熊并冲击敌方建筑，另外使用公平扩张、恐怖机器人骚扰、Sickle 骚扰和原版 GrowingAttacks 多目标进攻。人格使用 Mod 自有 `Red3AiEnhanceOleg` ID 和 `Personality:Red3AiEnhanceOleg` 显示名键，沿用原版头像。用户已实测「欧列格（增强版）」可用。新版通过自有继承链复用 SDK 苏联联机人格行为，并使编译产物只保留一条四档通用的 100% 收入倍率。增强人格的开局均无额外注资，凶残在开局结束后按近距空军、载具和步兵压力加入反制候选。中文名称由 EALAModStudio 第 8 步复制并打包。新版实战验收见[欧列格档案](ai-commanders/soviet/oleg.md)，决策见 D-044 至 D-045。
- `SkirmishAIIncludes.xml` 加载 Red3AiEnhance 的人格、围墙、反制生产、扩张、开局后侦察以及主攻出击与撤退状态。官方 1.12 AI 库由 Mod 的 `global.xml` 引用提供，避免重新展开 SDK 库里的战役地图 AI 源文件。
- 增强欧列格早期原型的构建结果为 BAB 和 MapMetaData 均 0 Error、0 Critical，BIG 为 72,860 字节，SHA-256 为 `B49690461A83ABB192C5F65822EFF10A42BAA61D8343BDCE280F48EAC7CA1369`。构建前增加了 AI 身份、公平资源、15 熊命令和微操管理器契约检查。
- EALA Mod Studio 的 Hash Fix、Asset Resolver、LoD Stream Builder 错误不来自 AI XML：前者相对路径指向 SDK 上级目录下的 `BuiltMods\SageXml\Worldbuilder.manifest`；Asset Resolver 所需的 `F:\software\red\playtwo\Red Alert 3\Data\WBData_12.big` 当前不存在；LoD 工具预期输入 `F:\software\red\SDK\RA3 MODSDK-X\builtmods\mods\Red3AiEnhance\data\mod.manifest` 当前也不存在。EALA 日志仍报告 Build Completed，但这些辅助步骤不能算成功；项目自建 SDK 构建链则会生成自己的 BIG/skudef，不依赖这三个 GUI 辅助步骤。不要为消除日志而改动外部 SDK/游戏目录。
- 这只证明 XML 能编译并生成独立 Mod 包。尚未通过 RA3BattleNet/游戏浏览器加载，也未验证游戏内 AI 是否按条件扩张。

- 扩张构建 `all-commanders-expansion-20261211`。九位原版指挥官的凶残常规扩张门槛由 60 秒缩到 45 秒，并保留原战略槽位。SDK 命令行已编译并打包，二进制回读已确认扩张注册、十个人格公平收入和地图元数据。扩张与联机效果待对局验证，见[指挥官档案](ai-commanders/README.md#凶残常规扩张九位共用)。近距反制与围墙见[反制记录](ai-commanders/README.md#凶残近距反制九位共用)和[围墙交接](wall-ai-handoff.md)。

- 侦察基线 `all-commanders-scout-20261211`。九位原版指挥官新增一份凶残开局后侦察，配置第 90–240 秒、开局完成、500 游戏距离内无已知敌军。三阵营分别用战熊、军犬、爆裂无人机。入口为 `Data/States/Red3AiEnhanceScoutStates.xml` 和 `Data/Personalities/Red3AiEnhanceWallPersonalities.xml`。SDK Mod 和地图元数据编译均为 0 Error、0 Critical，BIG 已打包。二进制核对通过，覆盖三条状态、九位指挥官注册、四个 SDK 引用、十个公平收入记录及 11 个 BIG 条目。实战触发、路线和队列仍待验收。[指挥官档案](ai-commanders/README.md#凶残开局后侦察九位共用) · [二进制回读](../build/all-commanders-scout-20261211/verify-scout.log)
- 当前构建 `all-commanders-main-attack-20261211`。九位原版指挥官的 20 个凶残注册接入 15 个主攻状态与四个撤退微操管理器。构建退出 0，BIG 含 11 个已核对的条目，十个人格四档收入均为 100%。实战待核对集结、撤退、重新编队及海路退路。[主攻档案与源码入口](ai-commanders/README.md#凶残出击与撤退) · [二进制回读](../build/all-commanders-main-attack-20261211/verify-main-attack.log)

### 4.1 BasicAIModv1.1

该包是唯一提供可维护原始 XML 的参考工程。

- `Data/Mod.xml`：Mod 总入口，引用 `SkirmishAIIncludes.xml`。
- `Data/SkirmishAIIncludes.xml`：统一引用三阵营 Personality、新 AI 定义和旧 AI 库。
- `Data/Soviet/Vasoka.xml`、`Data/Allied/Callum.xml`、`Data/Japan/Haeji.xml`：三阵营实际新增 Personality。
- `Data/NewStates.xml`：新增战略、建造与防守状态。
- `Data/NewOpeningMoves.xml`：新增陆地和岛屿开局。
- `Data/NewTargetHeuristics.xml`：新增目标选择规则。
- `Data/NewMicroManagers.xml`：新增攻击与常驻微操管理器。
- `Data/OldStates.xml`、`OldMicroManagerLibrary.xml`、`OldTargetHeuristicLibrary.xml`：打包的原生 AI 定义库，不等于全部由原作者新写。
- `Data/ArmyDefines.xml`：三阵营 MCV、矿车、扩张器、电厂、精炼厂和维修设施定义。
- `Data/mod.str`：三个新增 Personality 的本地化键。
- `mod.babproj`：SDK BinaryAssetBuilder 工程，但路径硬编码为 `C:\RA3 MOD SDK\Mods\BasicAIModv1.1\...`。

XML 中可识别到：

- 11 个 Personality 定义，其中 3 个是实际新增 Personality，其余包含 Base 和 Coop 基础定义。
- 117 个 Strategic State。
- 69 个 Build State。
- 121 个 Micro Manager。
- 403 个 Target Heuristic。
- 15 个 Skirmish Opening Move。

这些数字表示 XML 中存在的定义，不代表全部已被新 Personality 引用，也不代表运行时表现已经通过测试。

### 4.2 JonnysSuperiorAI109

该包只有说明文档、`skudef` 和单个 BIG，没有可编辑 AI 源 XML。

- `Readme.txt`：给出旧式 `Documents/RedAlert3/Mods/SuperiorAI` 安装路径，并要求通过 `-ui` Mod 浏览器启动。
- `Changes.txt`：记录 1.09 的部分 AI 修复和攻击倾向变化。
- `FlowStorm AI List.txt`：记录资源型、进攻型、防守型和科技型 Personality 的差异。
- `Mods/SuperiorAI/SuperiorAI_1.09.skudef`：只加载 `SuperiorAI_1.09.big`。
- `Mods/SuperiorAI/SuperiorAI_1.09.big`：BIG4 容器，17 个条目，约 7.7 MB；核心为 `data/mod.bin/.imp/.manifest/.relo/.str`。

`mod.str` 中有 224 条 Personality 本地化项、221 个不重复键。BIG 清单声明约：

- 242 个 Personality 定义。
- 678 个 Strategic State。
- 234 个 Build State。
- 237 个 Micro Manager。
- 528 个 Target Heuristic。
- 326 个 Opening Move。
- 44 个 Budget State。

这些名称说明该包拥有大量“原生库、基础定义、难度变体、三阵营组合和特色 Personality”，不能简单理解为 242 个彼此独立的新 AI。包内没有原始 XML，无法按正常源码方式审查、合并或重建。

### 4.3 AdvancedAI 1.2

该包提供一个 `skudef`、一个小型字符串 BIG、一个主资源 BIG 和 README，也没有原始 XML。

- `AdvancedAI_1.2.skudef`：加载 `AdvancedAI_1.2_Misc.big` 与 `AdvancedAI_1.2_Streams.big`。
- `AdvancedAI_1.2_Misc.big`：只包含 `data/mod.str`。
- `AdvancedAI_1.2_Streams.big`：BIG4 容器，20 个条目，约 4.5 MB；包含主 AI、语言流和地图元数据。
- `readme.txt`：标明 WIP，并给出 ModDB 作者 `Exorcyde` 的联系入口。

可识别约：

- 45 个 Personality 定义。
- 144 个 Strategic State。
- 43 个 Build State。
- 62 个 Micro Manager。
- 47 个 Target Heuristic。
- 29 个 Opening Move。
- 4 个 Budget State。

清单中能看到三阵营扩张、侦察、防守、海空单位、占领、反空军等定义。该包为 WIP，且发布年代较早，不能默认其行为、平衡性和 1.12 兼容性可靠。

## 5. 第三方来源与许可证清单

| 内容 | 已知来源 | 已找到的许可证 | 当前结论 |
| --- | --- | --- | --- |
| `BasicAIModv1.1` | 未找到作者、原项目页或版权声明 | 无 | 用户确认可用；来源和授权证据待补 |
| `JonnysSuperiorAI109` | 包名指向上传者/作者 `Jonnys`，未找到原始发布页 | 无 | 用户确认可用；来源和授权证据待补 |
| AdvancedAI 1.2 | README 指向 ModDB 用户 `Exorcyde` | 无 | 用户确认可用；原始页面和授权证据待补 |
| RA3BattleNet Metadata | `RA3BattleNet/Metadata` 公开仓库 | GPL-3.0 基础框架附加特殊限制 | 可作为平台规范依据，不等于已获集成许可 |
| RA3BattleNet Content | `RA3BattleNet/Content` 公开仓库 | 仓库根目录未记录统一许可证 | 仅参考公开兼容文档 |
| 临时 BIG 审查脚本 | `qzrsa/ra3-android-port` | 未声明许可证 | 只用于临时只读调查，不纳入项目 |

用户说明三个现有 AI 包已经获得直接使用许可，但目前无法提供授权人、范围和证据。因此：

- 当前项目不得据此宣称许可证审查完成。
- 在授权证据补齐前，只应按私有测试工程处理。
- 不应公开上传、重新打包公开分发或承诺商业用途。
- 后续仍应保留原作者线索、原始压缩包和修改记录，避免内容来源被抹除。

## 6. 已有 AI 能力清单

| 用户目标 | 现有证据 | 尚缺证据 |
| --- | --- | --- |
| 自主经济、扩张和科技 | 三个包都有 Expansion、Tech、Refinery、Harvester、Build State 定义 | 是否能根据当前资源、地图与对手动态重排 |
| 根据敌方兵种调整生产 | 存在 AntiAir、AntiInfantry、Naval Counter、Target Heuristic 等定义 | 是否读取并持续响应真实敌情，而非预置分支 |
| 组织、集结与进攻判断 | 大量 Attack、Team、Micro Manager、Opening Move、Strategic State 定义 | 成团阈值、进攻时机和撤退条件是否真实有效 |
| 侦察、反侦察、防守、撤退和反击 | 存在 Scout、Defense、UnderAttack、Retreat MCV 等定义 | 普通部队撤退、反侦察、反击闭环未得到运行验证 |
| 陆海空投入切换 | 大量 Land/Water/Naval/Air Build State 和 Strategic State | 是否能根据地图和对手结构动态加权 |
| 多玩家威胁判断 | 存在 Ally、AllEnemies、Coop 和队友跟随等定义 | 未发现按不同真人玩家分别建模威胁的确定证据 |
| 非固定脚本决策 | 原生系统由多个 Heuristic、State 和 Tactic 组合构成 | 组合上限可否达到高分段真人水平尚不可能仅靠静态分析证明 |

从清单命名统计中可见：

- Superior AI 有 77 个名称含 Expansion、22 个含 Scout、121 个含 Defense、142 个含 Water、147 个含 Air。
- Advanced AI 有 14 个名称含 Expansion、7 个含 Scout、42 个含 Defense、29 个含 Water、41 个含 Air。
- 两个 BIG 清单都没有直接出现 `Threat` 或 `Counter` 作为独立类别名的情况，但存在其他组合表达；不能据此判断能力缺失。

## 7. 可以复用的部分

可优先复用：

1. `BasicAIModv1.1` 的原始 XML 工程结构与三阵营 Personality 示例。
2. `ArmyDefines.xml` 提供的阵营经济和扩张模板。
3. Expanded Build State、Target Heuristic、Micro Manager 和 Opening Move 的写法。
4. `skudef` 与 BIG 的最小 Mod 包装方式。
5. Superior AI 的 Personality 专长分类，可作为设计行为谱系和测试场景的参考。
6. Advanced AI 的三阵营扩张、侦察、防守和水空状态命名，可作为覆盖检查清单。

暂时不能安全复用：

- 直接把 BIG 内部定义当作源码合并。
- 同时叠加三个 BIG 并期待自动合并；三者包含大量同 ID 或同源定义，加载顺序可能造成覆盖。
- 未经运行测试就复用旧版本 AI 的平衡与多人行为。
- 使用平台 Metadata 代码或数据时跳过其额外授权条款。

## 8. 主要问题与技术风险

### R1：授权证据缺失

这是发布级风险。用户授权声明允许当前开发继续，但在公开再分发前必须补齐权利人、范围和证明。

### R2：两个核心参考包没有源码

Superior AI 与 Advanced AI 只有编译产物。可以运行它们、观察行为或把它们作为 BIG 依赖，但不能用官方 XML 工作流维护其内部定义。

### R3：七项目标未必都能在数据层完成

原生 AI 支持状态、启发式和微操组合，但“多玩家独立威胁模型”“动态兵种克制规划”与“高分段竞技水平”可能依赖引擎未暴露的数据或决策能力。第一期原型必须以可观察行为验证，而不是用定义的名称代替证据。

### R4：RA3BattleNet 联机兼容未知

平台公开文档证明可加载 `Skudef` 和支持 Metadata Mod，但没有证明自定义 AI 在多人房间中的版本校验、同步、断线恢复和不同拓扑下均可用。必须双机实测。

### R5：BIG 生成链和 SDK 未就绪

当前机器没有 RA3 Mod SDK/WorldBuilder 工程。`mod.babproj` 包含写死的 SDK 路径，不能直接构建。SDK 的可靠下载来源、版本、许可和构建环境仍需调查。

### R6：参考包版本过旧

三个包分别来自 2013、2018 和 2019 年。它们可能依赖旧版游戏数据、失效 ID 或旧平台行为。

### R7：测试基准不足

目前本地只找到 2 个个人回放文件，尚不足以建立高分段行为分布；公开样本检索受站点限制，也尚未形成标注规则。

### R8：第三方 UI 兼容

如果 Mod 自有关卡或 UI，RA3BattleNet 八人界面需要额外的 `.8pv1` 版本。只替换界面或 `version` 不会自动增加八人联机逻辑。

### R9：多 Mod 叠加冲突

三个 AI 包包含相同底层定义和 Persona 系列。直接合并可能导致覆盖、引用缺失和不同机器加载顺序不一致。

## 9. 后续改造建议

### 阶段 A：建立可复现基线

1. 初始化 Git，保留三个 ZIP 原样作为初始基线。
2. 补齐 SDK 来源、版本、哈希和许可记录。
3. 在独立测试安装中确认原版 1.12 启动、AI 遭遇战和 RA3BattleNet 双机联机均正常。
4. 记录平台 `1.5.5.1` 到 `1.5.5.2` 更新前后的行为差异。

### 阶段 B：单 Personality 行为探针

只从 Basic AI 原始 XML 派生一个开发用 Personality，建立可控测试地图与日志/回放流程，验证：

- 经济和扩张状态是否按照预期切换。
- 能否观察到敌情对应的生产与反制。
- 侦察、集结、撤退和反击是否形成闭环。
- 陆海空判断是否能被地图结构改变。

此阶段不追求七项目标一次完成，也不修改原版 AI。

### 阶段 C：多人兼容探针

使用完全相同的 BIG/`skudef` 包进行双机测试，确认 Mod 加载、AI 加入、同步、断线和版本不一致时的实际表现。联机通过前不扩展平台 Metadata 发布。

### 阶段 D：三阵营完整实现

为每个目标建立独立行为验收和回滚点，三阵营分别测试。单阵营通过不能自动视为三阵营完成。

### 阶段 E：分发与平台上架

补齐授权证据后决定是否公开；只有平台版本、Metadata、UI 和许可要求全部满足时，才进入平台上架。

## 10. 下一阶段仍需关闭的决策

以下事项会影响架构或发布，但不阻碍现在进行 `$architect` 的技术方案比较：

- RA3 Mod SDK 的可信获取方式和构建工具版本。
- 目标 RA3BattleNet 版本是保留 `1.5.5.1`，还是更新到已发布的 `1.5.5.2`。
- 固定验收地图、三阵营首个测试 Personality 和行为指标阈值。
- 两个现有回放如何标注，以及能否找到更多合法高分段样本。
- 公开分发前如何补齐第三方授权证据。
- 是否需要在后续阶段引入二进制只读分析；当前实现边界仍只允许数据与官方 SDK。

## 11. 当前阶段结论

项目具备可研究的原生 AI 基础和可复用的原始 XML 起点，但“三阵营、全部七项能力、高分段真人水平、展望多人联机”仍属于待验证目标，不是已被现有三个包证明的完成状态。

下一阶段应采用“可维护 XML 基线 + 可回滚行为探针 + 分阶段联机验证”的路线。任何依赖于 BIG 内部修改、运行时注入或未公开引擎能力的方案都超出当前已确认范围，不能作为默认架构前提。

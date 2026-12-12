# 升阳帝国 · 晋三（Shinzo）

[返回指挥官档案](../README.md)

**Mod 状态。** 沿用原版开局和个人战术。凶残加入阵营共用的围墙和[近距反制](../README.md#凶残近距反制九位共用)。大厅使用 `1JapanBalanced` 人格，属于均衡型升阳指挥官。

[凶残扩张](../README.md#凶残常规扩张九位共用)使用 45 秒门槛。保留 200 秒开局门槛，派矿场核心前往安全空矿点再展开。 实际出发与部署待对局验证。

[凶残开局后侦察](../README.md#凶残开局后侦察九位共用)可在第 90–240 秒、开局完成且基地周围 500 游戏距离内无已知敌军时派出一架爆裂无人机，优先接近威胁较低的矿车，其次是敌方建筑。

凶残难度启用阵营共用围墙：已完工的陆地矿场可购买一次矿区围合，覆盖矿场和矿点并留出矿车出入口。中心位于陆地且有建造范围的基地在敌方地面部队压入时可在前沿部署墙线。被毁墙件进入原位补建队列，占位时限次重试。其余难度和原有战略使用各自的人格配置。实际落点、矿车路径和补建行为待对局验证。

[凶残出击与撤退](../README.md#凶残出击与撤退)覆盖 `BalancedAttackGround`、`BalancedAttackWater` 和 `BalancedAttackOverwhelm` 的凶残注册。分别记录三类主力任务的集结与撤离。

- **开局决策**。有陆路时用 `JapanStandard_BRUTAL`，依次下电厂、兵营、两座矿场、第二座电厂和机甲工厂，排三台天狗。无陆路时选 `JapanIsland_BRUTAL`，转船厂、混编步兵与水面单位。
- **整体策略**。天狗优先骚扰扩张车和矿车。打击者 VX 分队按空中威胁评估目标。另有运输车袭扰、忍者渗透、均衡防御与陆海主攻。
- **回放对照**。陆图记录首批天狗是否在主力之外追经济目标，同时比较有无后续 VX 或运输车分队。
- **SDK 对照**。`SageXml/SkirmishAI/Personalities/AIPersonalityLibrary.xml`、`Personalities/JapanBalanced.xml`、`OpeningMoves/JapanOpeningMoves.xml`、`States/JapanBaseStates.xml`。

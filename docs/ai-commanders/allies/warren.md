# 盟军 · 温伦增强

[返回指挥官档案](../README.md)

**Mod 状态。** 沿用原版开局和个人战术。凶残加入阵营共用的围墙和[近距反制](../README.md#凶残近距反制九位共用)。人格 ID 为 `Red3AiEnhanceAlliedBalanced`，属于均衡型盟军人格。

[凶残扩张](../README.md#凶残常规扩张九位共用)使用 45 秒门槛。本地矿点用满且基地脱离近距威胁后，派矿车和护卫扩张。 实际出发与部署待对局验证。

[凶残开局后侦察](../README.md#凶残开局后侦察九位共用)可在第 90–240 秒、开局完成且基地周围 500 游戏距离内无已知敌军时派出一只军犬，前往威胁较低的敌方建筑。

凶残难度启用阵营共用围墙：已完工的陆地矿场可购买一次矿区围合，覆盖矿场和矿点并留出矿车出入口。中心位于陆地且有建造范围的基地在敌方地面部队压入时可在前沿部署墙线。被毁墙件进入原位补建队列，占位时限次重试。其余难度和原有战略使用各自的人格配置。实际落点、矿车路径和补建行为待对局验证。

[凶残出击与撤退](../README.md#凶残出击与撤退)覆盖 `BalancedAttackGround`、`BalancedAttackWater` 和 `BalancedAttackOverwhelm` 的凶残注册。分别记录地面、水面和规模进攻任务的出击时机。

- **开局决策**。有陆路时用 `AlliedStandard_BRUTAL`。先兵营，开局含生产账户注资，再走电厂、两座矿场、第二座电厂、战车工厂，排三辆陆地版激流。无陆路时用 `AlliedIsland`，优先建设船厂与水面版激流。
- **整体策略**。保留均衡防御、侦察和陆海主攻。`ACVHarrassment` 以 3–6 辆合格的激流组队，优先找扩张车，其次是矿车。`BalancedAttackOverwhelm` 提供规模进攻任务。
- **回放对照**。陆图记录工厂和首批激流，岛图记录船厂及水面单位。长局可看激流是否离开主力寻找扩张车和矿车。
- **SDK 对照**。`SageXml/SkirmishAI/Personalities/AlliedBalanced.xml`、`OpeningMoves/AlliedOpeningMoves.xml`、`States/AlliedBaseStates.xml`、`States/BalancedStates.xml`。

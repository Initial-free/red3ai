# 苏联 · 莫斯克文增强

[返回指挥官档案](../README.md)

**Mod 状态。** 沿用原版开局和个人战术。凶残加入阵营共用的围墙和[近距反制](../README.md#凶残近距反制九位共用)。人格 ID 为 `Red3AiEnhanceSovietShockSpecialist`，凶残沿用苏联联机基类和原版生产规则。

[凶残扩张](../README.md#凶残常规扩张九位共用)使用 45 秒门槛。本地矿点用满且基地脱离近距威胁后，使用扩张车与地面护卫扩张。 实际出发与部署待对局验证。

[凶残开局后侦察](../README.md#凶残开局后侦察九位共用)可在第 90–240 秒、开局完成且基地周围 500 游戏距离内无已知敌军时派出一只战熊，前往威胁较低的敌方建筑。

凶残难度启用阵营共用围墙：已完工的陆地矿场可购买一次矿区围合，覆盖矿场和矿点并留出矿车出入口。中心位于陆地且有建造范围的基地在敌方地面部队压入时可在前沿部署墙线。被毁墙件进入原位补建队列，占位时限次重试。其余难度和原有战略使用各自的人格配置。实际落点、矿车路径和补建行为待对局验证。

[凶残出击与撤退](../README.md#凶残出击与撤退)覆盖 `ShockSpecialist_HitAndRun_Land` 和 `ShockSpecialist_HitAndRun_Water` 的凶残注册。游击队采用 1.05 出击和 1.0 撤退门槛。回放重点记录势均力敌时是否频繁折返。

- **开局决策**。有陆路时，在 `SovietTerrorDroneRush` 和 `SovietSickleRush` 两种等权开局之间选择。两种都先下电厂、矿场、战车工厂，随后排四台恐怖机器人或四台镰刀。无陆路时用 `SovietIsland`。
- **整体策略**。陆上和水上分别用 `ShockSpecialist_HitAndRun_*` 执行打了就走的任务。各状态按对应地形挑威胁较低的敌方建筑，模板以 4–8 个单位组队。另有镰刀袭扰和起重机建造状态。
- **回放对照**。同一陆图多开几局，记录首批车辆是四台恐怖机器人还是四台镰刀，再看小队是否绕向较薄弱的目标。两种开局都是原版特征。
- **SDK 对照**。`SageXml/SkirmishAI/Personalities/SovietShockSpecialist.xml`、`OpeningMoves/SovietOpeningMoves.xml`、`States/SovietShockSpecialistStates.xml`。

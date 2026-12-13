# 盟军 · 利塞特增强

[返回指挥官档案](../README.md)

**Mod 状态。** 沿用原版开局和个人战术。凶残加入阵营共用的围墙和[近距反制](../README.md#凶残近距反制九位共用)。人格 ID 为 `Red3AiEnhanceAlliedSpecialForces`，属于步兵与特种作战型盟军人格。

[凶残扩张](../README.md#凶残常规扩张九位共用)使用 45 秒门槛。本地矿点用满且基地脱离近距威胁后，派矿车和护卫扩张。 实际出发与部署待对局验证。

[凶残开局后侦察](../README.md#凶残开局后侦察九位共用)可在第 90–240 秒、开局完成且基地周围 500 游戏距离内无已知敌军时派出一只军犬，前往威胁较低的敌方建筑。

凶残难度启用阵营共用围墙：已完工的陆地矿场可购买一次矿区围合，覆盖矿场和矿点并留出矿车出入口。中心位于陆地且有建造范围的基地在敌方地面部队压入时可在前沿部署墙线。被毁墙件进入原位补建队列，占位时限次重试。其余难度和原有战略使用各自的人格配置。实际落点、矿车路径和补建行为待对局验证。

[凶残出击与撤退](../README.md#凶残出击与撤退)覆盖 `SpecialForces_MainAttack` 和 `SpecialForces_WaterPatrol` 的凶残注册。分别观察主力和水面巡逻的撤退，记录幸存单位重新编队的时间。

- **开局决策**。有陆路时用 `AlliedIFVRush`。兵营开局交替排四名维和步兵和四名标枪兵，接电厂、矿场和战车工厂，工厂开局队列为五辆多功能步兵车（IFV）。无陆路时用 `AlliedIsland`。
- **整体策略**。`IFVHarrassment` 优先找扩张车、矿车、电厂。另有寻找薄弱陆地建筑的主攻队、直升机支援、水面巡逻和间谍渗透任务。
- **回放对照**。先核对兵营混编和 IFV，再观察游戏进入中后期后，是否有直升机支援或间谍单独接近敌区。
- **SDK 对照**。`SageXml/SkirmishAI/Personalities/AlliedSpecialForces.xml`、`OpeningMoves/AlliedOpeningMoves.xml`、`States/AlliedSpecialForcesStates.xml`、`States/AlliedBaseStates.xml`。

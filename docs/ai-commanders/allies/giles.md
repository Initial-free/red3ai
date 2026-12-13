# 盟军 · 吉尔利斯增强

[返回指挥官档案](../README.md)

**Mod 状态。** 沿用原版开局和个人战术。凶残加入阵营共用的围墙和[近距反制](../README.md#凶残近距反制九位共用)。人格 ID 为 `Red3AiEnhanceAlliedSquadronLeader`，属于空军型盟军人格。

[凶残扩张](../README.md#凶残常规扩张九位共用)使用 45 秒门槛。本地矿点用满且基地脱离近距威胁后，派矿车和护卫扩张。 实际出发与部署待对局验证。

[凶残开局后侦察](../README.md#凶残开局后侦察九位共用)可在第 90–240 秒、开局完成且基地周围 500 游戏距离内无已知敌军时派出一只军犬，前往威胁较低的敌方建筑。

凶残难度启用阵营共用围墙：已完工的陆地矿场可购买一次矿区围合，覆盖矿场和矿点并留出矿车出入口。中心位于陆地且有建造范围的基地在敌方地面部队压入时可在前沿部署墙线。被毁墙件进入原位补建队列，占位时限次重试。其余难度和原有战略使用各自的人格配置。实际落点、矿车路径和补建行为待对局验证。

[凶残出击与撤退](../README.md#凶残出击与撤退)覆盖 `SquardonLeader_Attack_Land` 和 `SquardonLeader_Attack_Water` 的凶残注册。记录两条原版空军任务的出击、撤离与返回补给情况。

- **开局决策**。引擎的敌方对象检查未命中升阳建造厂时，用 `AlliedVindicatorRush_BRUTAL`，首座机场队列排四架维和轰炸机。检查命中时，用 `AlliedVindicatorRushVsJapan_BRUTAL`，首机场排三架维和轰炸机加一架阿波罗。两种都继续建设第二座机场。
- **整体策略**。靠早期航空兵争夺主动权，另注册 `SquardonLeader_Attack_Land` 和 `SquardonLeader_Attack_Water` 两套原版主攻任务。优先按各自地形找威胁较低的建筑，距离排序作为后备。
- **回放对照**。在同图分别用升阳与另外一个阵营开局，记录首座机场的飞机组合和首次空袭时间。
- **SDK 对照**。`SageXml/SkirmishAI/Personalities/AlliedSquadronLeader.xml`、`OpeningMoves/AlliedOpeningMoves.xml`、`States/AlliedSquadronLeaderStates.xml`。

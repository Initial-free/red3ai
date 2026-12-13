# Red3AiEnhance 围墙开发交接

更新于 2026 年 12 月 12 日。源码位于 `F:\Work\GameMaking\red3\src\Red3AiEnhance`。当前版本已完成 SDK 命令行编译及 BIG 校验，实际对局待验收。

用户之前看到四个枢纽散落、只有两个连墙。随后有一版仅给增强欧列格接入矿场局部点位的原型。本轮把该方案接到三阵营成品矿场，并参考本地 `SuperiorAI108.7z` 的防御基地选择。两份先前方案均早于本页所记的构建。

## 源码位置与行为

| 入口 | 本轮改动 |
| --- | --- |
| [成品矿场](../src/Red3AiEnhance/Data/Structures/Red3AiEnhanceRefineries.xml) | 沿用三阵营原矿场 ID。在陆地矿场完工后开放一次 280 矿围合。升阳接成品矿场，核心展开前没有围合订单。增强欧列格首矿恢复原版订单。 |
| [苏联墙策略](../src/Red3AiEnhance/Data/Structures/Red3AiEnhanceSovietWallPolicy.xml)、[盟军墙策略](../src/Red3AiEnhance/Data/Structures/Red3AiEnhanceAlliedWallPolicy.xml)、[升阳墙策略](../src/Red3AiEnhance/Data/Structures/Red3AiEnhanceJapanWallPolicy.xml) | 三阵营都使用矿场局部坐标。围合外缘 `x=-90..210`、`y=-75..75`，间距 30，`+Y` 边的 `x=60,90` 留空，合计 28 个墙位。直墙、主基地墙中央和扩张墙中央显式启用直墙模型，关闭原版自动填段。四角用枢纽模型。 |
| [围墙 AI 状态](../src/Red3AiEnhance/Data/States/Red3AiEnhanceWallStates.xml)及三阵营墙策略 | 地面部队进入基地后，主基地和扩张各按自身下单间隔尝试花 50 矿建一个中央段，完工后生成四翼。候选基地中心须位于陆地且有建造范围，优先最近受袭基地。选址用基地 `FRONT` 和固定 `90d` 附加旋转。威胁过滤排除飞机、舰船和建筑。扩张中央下单对象的玩家级数量上限为 3，复建使用独立模板 ID。 |
| [围墙命令](../src/Red3AiEnhance/Data/Structures/Red3AiEnhanceWallCommands.xml)及三阵营墙策略 | 已完工墙件被毁后留下原位置的无碰撞缺口，最长保留 180 秒。出售、取消和未完工对象不生成缺口。10 矿补墙升级生成放置标记。初建和复建均通过 `ReplaceSelfUpgrade Options="CHECK_BUILD_ASSISTANT"` 检查落点。放置标记每阶段有 20 秒，同一笔付款配置最多尝试三次，最终超时后清除。 |
| [围墙人格](../src/Red3AiEnhance/Data/Personalities/Red3AiEnhanceWallPersonalities.xml)及[九位增强人格入口](../src/Red3AiEnhance/Data/SkirmishAIIncludes.xml) | 九位增强指挥官均在凶残启用围墙状态；苏联、盟军、升阳各三位。保留增强欧列格标识、15 熊与反制出兵配置。九份[指挥官档案](ai-commanders/README.md)已更新。原版 `1SovietBalanced` 的围墙覆盖仍保留。 |

## SDK 构建及产物校验

- 当前工作区构建为 `commander-menu-nine-20261212`。SDK 的 BinaryAssetBuilder 编译 Mod 与地图元数据均退出 0，错误和严重错误均为 0；Mod 资产数为 `287`。收入回读确认九位增强人格各有一条倍率 `1.0`、难度位掩码 `0xF` 的记录。[构建摘要](../build/commander-menu-nine-20261212/build-summary.json)
- 当前 `dist/Red3AiEnhance.big` 已完成打包校验，SHA-256 为 `51B3472AA6965CA5619344A29712BB206F5822586CCE490C1C7F595969120C5B`。SKUDEF 声明 `mod-game 1.12`，并指向同目录下的 `Red3AiEnhance.big`。[产物目录](../build/commander-menu-nine-20261212/dist/)

## 对局验收

1. 三阵营各看一次首矿与后建矿。记下三阵营墙面、角点和碰撞是否连续。覆盖双矿、贴岸和已有建筑压住墙位，确认矿车能持续采矿、掉头、交矿。升阳另验核心展开成成品后的触发时机。
2. 分别用地面部队与纯空袭测试前沿触发。同时压主基地和两个扩张，确认受袭基地实际获得墙线，建筑选址失败会收敛，并核对复建后的扩张墙是否计入三条下单上限。墙线使用基地前沿和固定旋转，实战中要核对它是否挡住预期进攻路线。
3. 分别摧毁直段、角件和前沿中央。核对补建的位置、朝向、缺口超时及扣费。用单位或建筑占位，再在重试窗口内移开，检查引擎是否保留标记、解除占位后是否复建、每个订单是否只扣一次。覆盖资金不足、出售、取消和未竣工即被击毁。
4. 查看遭遇战三阵营指挥官菜单：每阵营应保留原版三位，并新增三位增强指挥官；九个增强名称应分别为「欧列格增强、莫斯克文增强、夏娜增强」「温伦增强、吉尔利斯增强、利塞特增强」「晋三增强、贤治增强、直美增强」，且全部以“增强”结尾。随后核对地图槽位、Remix 配置、首波 15 熊、反制出兵、围墙命令和实际交矿收入。

命令行编译和 BIG 打包已成功；遭遇战菜单及实际对局仍待用户把工作区源码复制到 SDK 的 `Mods/Red3AiEnhance` 后，使用 `EALAModStudio.exe` 重编并在游戏中验证。开发和命令行构建均在工作区进行。

# RA3 Mod SDK 工具链记录

记录日期：2026-12-10  
状态：实验性构建通过，尚未进行游戏加载或联机验证

## SDK 位置

- 安装位置：`F:\software\red\SDK\RA3 MODSDK-X`
- 文件数：30,482
- 总大小：815,980,637 字节
- 本地最晚原始内容时间：2016-12-29
- 目录性质：包含 EA SDK 工具、SAGE XML/Schema、示例 Mod 和中文社区补充资料；不是可直接认定来源的原始安装包。

## 关键文件

| 文件 | 版本或说明 | SHA-256 |
| --- | --- | --- |
| `tools\BinaryAssetBuilder.exe` | EA，文件版本 `1.0.3344.32798` | `F79C2FE743DE251E59C9E1DAEE6930F4C58B1DE3ADF735F73AA7E9798C8C49AF` |
| `tools\MakeBig.exe` | EA，文件版本 `1.0.0.0` | `2EAA2DFA8473ED5A74B5901C65AB133DDEA26F70C8CB2747A0D8725C6C5A7CF9` |
| `EALAModStudio.exe` | EA，文件版本 `1.0.0.0` | `B56ED7186B45BEF3517A2E256E6F481D162A1D802E9F37AADEFA33FAA26DD928` |
| `EULA for RA3 MOD SDK.rtf` | EA Tools & Materials EULA | `200523F8E843F951605C1651D8A3DDC1FBF7901BDB17B529FBD6390E6D2CE0A6` |
| `tools\常用工具\dotnetfx35.exe` | Microsoft .NET 3.5 离线安装包，Authenticode 有效 | `0582515BDE321E072F8673E829E175ED2E7A53E803127C50253AF76528E66BC1` |

EA 工具本身未带 Authenticode 签名；只能依据本地哈希、文件结构、版本信息和 EULA 追踪当前副本，不能证明它来自原始发布渠道。

## 许可限制

SDK 自带 EA Tools & Materials EULA。其核心限制包括：

- 仅限个人非商业用途。
- 不得修改、反向工程、再分发或销售 SDK 工具与素材。
- 不得删除 EA 商标或版权声明。
- 可以按 EULA 条件在个人非商业粉丝页面展示使用这些工具创作的材料。

因此：

- SDK 本体不得提交到 Git、随 Mod 打包或上传到公共仓库。
- `常用工具` 中的社区工具需要逐个核实来源和许可证，不能因与 EA SDK 打包在一起就默认安全。
- 游戏 Mod 的公开分发仍需单独评估 EA 素材和第三方 AI 包授权。

## 运行时

SDK 文档要求 .NET Framework 2.0 和 Visual C++ 2005 SP1。当前机器：

- .NET Framework 4.8 已安装。
- .NET Framework 2.0/3.5 未安装。
- Visual C++ 2005 x86 运行库已存在。
- 使用 `COMPLUS_OnlyUseLatestCLR=1` 后，构建工具可以在当前 CLR4 兼容模式下运行。

兼容模式用于低成本实验；正式构建前建议使用 SDK 内 Microsoft 签名的 .NET 3.5 安装包补齐文档要求的运行时，再比较构建结果。

## 已完成的构建探针

构建输入：`src/basic-ai/BasicAIModv1.1` 中的受 Git 维护 XML。该目录初始内容来自 `BasicAIModv1.1.zip`。  
构建位置：`build/sdk-probe`

- `BinaryAssetBuilder` 退出码：0。
- 未出现 `Critical` 错误。
- 生成 Mod 自己的 `data\mod.manifest` 和 743 个 Mod 资产文件。
- 日志记录了 152 个缺失引用错误，包括缺失的 Audio 明细、部分地图 AI 和资源文件；这些引用被构建器按空资源处理。
- `MakeBig.exe` 退出码：0。
- BIG4 容器已生成，头部声明大小与文件大小一致。
- BAB 还生成了 `mo.version`；构建脚本为兼容现有 Mod 命名补出 `data\mod.version`。

当前探针证明“XML 可被 BAB 解析、AI 定义可被编译、编译结果可被 MakeBig 打包”，不证明该包能在游戏中加载，也不证明缺失引用不会导致运行错误。

连续使用相同源码、相同 SDK 和 BAB `/StableSort` 选项构建时，BIG 哈希仍然变化。因此当前只保证“单一成品可做完整性校验”，尚不保证独立构建结果逐字节一致。联机测试必须使用同一份 BIG，而不是双方各自构建。

## 复现方式

运行：

```powershell
powershell -NoProfile -File .\tools\build-sdk-probe.ps1
```

脚本会校验关键 SDK 文件哈希，然后只在项目内生成：

```text
build/sdk-probe/
├─ work/                 # 解压后的源 XML，忽略提交
├─ out/                  # BAB 编译中间文件，忽略提交
├─ cache/                # 构建缓存，忽略提交
├─ bab-build.log         # 构建日志，忽略提交
├─ build-summary.json    # 本次构建摘要，忽略提交
└─ dist/
   ├─ BasicAIModProbe.big
   ├─ BasicAIModProbe.skudef
   └─ BasicAIModProbe.sha256
```

## 尚未验证

- 在游戏 `1.12` 中加载探针 BIG。
- 在 RA3BattleNet 中创建房间、加入 AI 和完成双方 Mod 校验。
- 缺失引用是否会造成 AI、地图或音频运行错误。
- CLR4 兼容模式与原文档 .NET 2.0 环境是否产生完全相同的构建结果。
- SDK 内社区工具及其附件的来源、许可证和安全性。
- 相同源码重复构建产生不同 BIG 哈希的具体原因。

<img src="AppScope/resources/base/media/app_icon.svg" alt="源道" width="76" />

# 源道 · YuanDao

HarmonyOS 7 原生星盘与生活记录应用。用 ArkTS 和 ArkUI 实现本命盘、月相、四柱、双人合盘、塔罗、人格小测和心情记录。应用在设备上计算和保存数据，无需账号。

| 版本 | 应用标识 | 最低兼容版本 | 目标版本 |
| --- | --- | --- | --- |
| 1.1.0 | `com.yuandao.staratlas` | 26.0.0 | 26.0.1 |

## 构建前准备

**首次构建需要导入本地资源。** 仓库提供应用源码、测试和资源导入工具。第三方图片、解读资料、原 APK、调试 HAP、证书及私钥均不随仓库分发。项目与原应用所属方无隶属关系。

1. 安装 DevEco Studio 和 HarmonyOS 7 SDK，准备 PowerShell 7 与 Node.js 22 或更高版本。
2. 准备一份有权使用的测测 10.68.0 本地安装包。所需版本和 SHA-256 见[分析记录](analysis/REPORT.md)。脚本只读取指定资源，无需运行 Android 应用。
3. 在仓库根目录执行下列命令，把示例路径改成本地 APK 的实际位置。重复导入会更新由脚本生成的资源文件。

```powershell
./scripts/Import-Assets.ps1 -Apk './app.apk'
node tests/check.mjs
```

导入后会生成 169 张图片和 `catalog.js`、`readings.js` 两个资料模块。Git 默认忽略这些文件。资源索引和原始路径见 [SOURCES.md](SOURCES.md)。

## 编译与运行

用 DevEco Studio 打开仓库根目录，完成同步后选择 `entry` 模块。使用真机时，在 **Project Structure → Signing Configs** 配置自己的签名和调试设备。构建环境使用 HarmonyOS SDK 26.0.1.130 和 Hvigor 6.26.22。

已配置 DevEco 命令行工具、Java 和 `DEVECO_SDK_HOME` 的环境可执行以下命令。

```powershell
ohpm install
hvigorw --mode module -p product=default -p module=entry@default -p buildMode=debug assembleHap
```

HAP 位于 `entry/build/default/outputs/default/`。未配置签名时生成未签名调试包。请勿将个人签名配置写入提交。

## 开始体验

默认档案是示例。可在「我的 → 编辑资料」设置昵称、生日、北京时间和出生城市。「档案管理」支持多人切换。请只录入自己有权使用的资料。

| 想做什么 | 从哪里进入 |
| --- | --- |
| 自定义常用工具 | 首页 → 更多 → 置顶。首页保留九项 |
| 读星盘和相位 | 首页 → 星盘。点星体高亮相位，可切换当日星盘 |
| 看四柱和大运 | 首页 → 八字排盘。选择男女命，点选大运查看十年流年 |
| 对比两人 | 首页 → 缘分合盘 → 添加档案。选择亲密、家人、朋友或合作，查看总览、组合盘、生辰和人格。两人都填写人格类型后，可看情景对话 |
| 查看某天的星历 | 首页 → 星历，点日期或前后一天，可继续查看七日运势 |
| 亲自抽三张牌或掷星骰 | 首页 → 玩法广场 → 抽塔罗或掷星骰 |
| 按主题解读 | 底栏中央「问」→ 选择工具、档案和解读长度。可点预设问题或输入一句话 |
| 记录想法 | 在线 → 倾诉或真人咨询。树洞和咨询草稿只在本机保存 |
| 摆沙盘 | 首页 → 沙盘。选物品后点格子放置，再点移除。保存后可回看位置和笔记 |
| 看历史和删除记录 | 消息 → 全部记录 → 选择类别 → 记录详情 |
| 调整配色与动效 | 我的 → 装扮商城或交互动效。系统自身的动效由系统控制 |

问答使用本地关键词、排盘数据和解释规则，支持有限主题。塔罗与星骰使用本机随机抽取。首页的动态仅自己可见，装扮免费。未连接原厂服务器、云端大模型、真人咨询、直播、账号、社区消息、支付或会员服务。原包有多套资源，无法确定所有账号的实际显示内容。

## 显示与计算

- 悬浮底栏采用 [ArkUI Tabs](https://developer.huawei.com/consumer/cn/doc/HarmonyOS-references/ts-container-tabs/) 的 `barFloatingStyle`，启用 [ImmersiveMaterial](https://developer.huawei.com/consumer/cn/doc/harmonyOS-references/arkts-apis-uimaterial) 的交互形变和光感反馈。普通卡片用半透明渐变、高光边缘等组合，运势卡额外使用背景模糊与跟手光斑。系统会根据算力与设置调整效果。可查看[华为组件适配说明](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-immersive-light-sense-component-adaptation/)。
- 本命盘采用热带黄道、地心视黄经、整宫制，主要相位容许度 5°。上升和天顶按城市中心及近似黄赤交角计算。未做历史夏令时、真太阳时或海外时区换算。出生地支持原资料筛出的 342 个国内城市。
- 月面亮度为日月黄经差推算的近似比例。四柱采用 lunar-javascript 默认换日规则。运势、幸运物、配对与 12 题人格小测仅供娱乐和自我观察。专有算法未复原。
- 档案、笔记和偏好以 JSON 保存在应用私有目录，未做额外加密。删除档案会移除它的记录。签到、配色、常用入口和收藏在本机档案间共享。工程没有声明网络、定位、通讯录或麦克风权限。

## 文件与资料来源

- [APK 分析与实现对照](analysis/REPORT.md) 说明分析证据、限制和复验步骤。
- [资源清单](SOURCES.md) 列出本地导入所需的资源路径。对外分发前，请先核实这些素材、文字和原应用相关标识的使用授权。
- [Astronomy Engine 2.1.19](https://github.com/cosinekitty/astronomy) 提供星体位置，使用随包 ESM 版，许可见 LICENSE-astronomy.txt。
- [lunar-javascript 1.7.9](https://github.com/6tail/lunar-javascript) 提供历法与四柱，入口封装调整为 ESM，许可见 LICENSE-lunar.txt。

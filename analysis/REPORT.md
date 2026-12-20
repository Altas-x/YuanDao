# 测测 10.68.0 安装包分析与源道实现对照

## 文件身份

| 项目 | 从安装包读取的值 |
| --- | --- |
| 文件名 | xxdoc-android-release-xxwolo-10.68.0.apk |
| 文件大小 | 257,377,739 字节 |
| SHA-256 | E8D4619F5D7B2C69CFEDC0C274A31417577F829945B94894AA0BCCC1F88BFA10 |
| 包名 / 版本 | com.xxwolo.cc5 / 10.68.0（106800000） |
| Android 最低 / 目标 SDK | 24 / 34 |
| Application | com.cece.app.App |
| 清单节点 | 174 个 activity，47 个 service，38 个 receiver，50 个 provider，70 个 uses-permission |
| 代码与资源 | 13 份 DEX，54 份 arm64-v8a 动态库，5,382 个 Flutter 资产路径 |

## 证据与边界

只读解析 APK 的 ZIP 目录和二进制 AndroidManifest.xml，核对资源索引、结构化数据以及可见的界面文案。没有运行 Android 安装包，未登录、访问私有接口或读取用户数据。静态资源可以说明模块和部分视觉设计，无法确定登录后页面顺序、服务端下发内容及实验分组。

原包包含 libflutter.so、libapp.so 和 assets/flutter_assets。Dart 界面代码已编译，未还原原始 Dart 工程。libunity.so、libil2cpp.so 和 assets/bin/Data 说明包中还集成了 Unity 内容。libRongIMLib.so 与 libliteavsdk.so 表明存在即时通信和音视频组件。源道没有加载任何原安卓二进制库。

本版底栏次序、首页常用工具排序和提问页的档案选择参考了[测测公开产品体验报告中的截图与说明](https://www.woshipm.com/evaluating/6391148.html)。公开页面可能与所给 APK 的具体投放版本有差异。首页环形评分和三项横向进度也参考了原包的 main_home_fortune_placeholder。鸿蒙悬浮底栏保留系统沉浸光感和交互效果。

## 实现对照

| 原包线索 | 源道中可用的部分 | 差异或限制 |
| --- | --- | --- |
| images/home、main/a3、archive | 切换与编辑档案、首页工具、搜索、签到、运势卡、七日趋势和幸运物 | 首页按本地数据组织，运势采用独立娱乐规则 |
| ch_cities.json、tools/a3 | 本命盘、当日星盘、星体位置、相位、上升、天顶、八字、五行 | 采用独立历算，未覆盖原应用的全部盘型与解读 |
| hp_overview_readings、hp_interpret_social | 144 种太阳星座组合标题、4 类关系、64 条人格互动资料 | 按双方太阳星座查标题。展示同名星体夹角，无原厂总分和组合盘算法 |
| hp_interpret_readings | 320 组双人情境、日主说明、天干与地支对照 | 根据双方人格和关系查找场景，反向组合交换发言者 |
| hp_composite_readings | 十颗星的组合盘落宫及 36 组课题 | 按天体短弧中点和整宫制计算，以标签权重选主题，未校准原厂评分 |
| xc_bottom_sand_table、home_tools_elf | 九格沙盘、心情记录和装扮 | 本地简化交互，未加载 Unity 场景 |
| common_tarot、tarot_upright | 78 张正逆位、单张与三张牌、历史回看 | 本地随机无放回抽取，问题不会发给在线顾问。世界牌关键词按牌义修正 |
| common_dice_planet、star、place | 3 组各 12 种结果和解读 | 分组查表，没有云端综合问答 |
| maya_calendar、record、mbti | 每日摘句、月相、心情日记、12 题趣味偏好测试 | 题目和评分独立编写，无原厂心理测评量表 |
| main_find、ask、message、mine、live | 首页、消息、问、在线、我的五个页签 | 推荐流和动态在首页。问答按本地规则生成，消息页是历史记录。未接入直播、真人聊天、社区分发、账号或支付 |

## 复验

按 README 导入资源后，在工程根目录用 PowerShell 7 运行，按实际位置替换文件路径。脚本会用 Node 读取临时清单并核对工程素材，结束后移除临时清单。无需安装或运行 APK。

```powershell
./analysis/Inspect.ps1 -Apk './app.apk'
node tests/check.mjs
```

本次比对了 169 张原包图片，差异为 0。见[资源清单](../SOURCES.md)。回归测试覆盖 342 个城市坐标、2024 年 366 天、78 张牌、250 轮抽取、576 个星座关系组合、1,024 个人格关系组合、48 组组合盘、96 组大运和 24 个问答样例。测试验证数据完整性和内部一致性，未经测测线上算法校准。

在 HarmonyOS 7 真机上验证了调试签名授权、保留应用数据的覆盖安装、启动和包版本。最终构建核对了首页、五个底栏入口和八字页的四柱、五行及部分十神展示。未逐项实测全部交互。原始安卓应用没有在手机上运行。

# 智舍管家 —— 智能宿舍场景仿真与规则编排应用

《移动应用开发基础》期末大作业，指定主题三：智能场景规则编排与交互仿真系统。

作者：王翔民（20240313117），物联网工程（华为班）24物联1班。

## 一、功能说明

| 功能 | 说明 |
| --- | --- |
| 设备状态展示 | 首页以卡片列表展示照明灯、空调、窗帘、风扇四类设备的名称、位置与开关状态 |
| 手动控制 | 点击卡片右侧按钮切换设备开关，状态即时刷新并写入本地 |
| 环境数据仿真 | 顶部展示温度、湿度、是否有人等 Mock 环境读数（默认 29℃ / 55% / 有人） |
| 规则编排 | 规则页展示规则列表，支持新增规则（阈值、目标设备、动作三项配置，含参数校验）、启用 / 停用与删除 |
| 规则自动联动 | 规则引擎遍历启用规则做条件判断，条件成立时下发开 / 关动作，已到位不重复下发 |
| 数据持久化 | 设备、规则与最近环境数据序列化为 JSON 写入 Preferences，重启后自动恢复 |

默认内置规则「高温有人开空调」：温度 > 28℃ 且有人时自动开启空调。启动后温度 29℃，因此应用一打开空调即被联动为开启。

## 二、开发环境

- DevEco Studio 5.0 Release
- HarmonyOS SDK 5.0.5(17)，runtimeOS HarmonyOS
- 语言与框架：ArkTS / ArkUI（Stage 模型）
- 运行设备：DevEco Studio 内置 HarmonyOS 模拟器（Huawei_Phone，API 17）

## 三、运行方法

1. 用 DevEco Studio 打开本工程根目录（含 `build-profile.json5` 的目录）。
2. 等待 Sync 完成，确认 SDK 为 5.0.5(17)。
3. 连接 HarmonyOS 手机并开启开发者模式与 USB 调试；首次运行如提示签名，进入 `File → Project Structure → Signing Configs` 勾选 `Automatically generate signature`。
4. 点击工具栏 Run ▶（`Shift+F10`），应用以「智舍管家」为名安装到设备。

## 四、目录结构

```
entry/src/main/ets/
├── model/Device.ets                 数据模型：设备、规则、环境状态、聚合数据
├── service/RuleEngine.ets           规则引擎：条件匹配与动作生成
├── service/PersistenceService.ets   持久化：Preferences 读写与默认数据回退
├── view/DeviceCard.ets              设备卡片自定义组件
├── pages/Index.ets                  首页：设备总览、手动控制、规则联动
└── pages/Rules.ets                  规则编排页：新增 / 启用停用 / 删除
docs/
├── demo.mp4                         操作演示录屏
└── screenshots/                     运行截图
```

## 五、运行截图

首页（四类设备状态与 Mock 环境读数，照明灯、空调、窗帘已开启）：

![首页](docs/screenshots/01-home.png)

规则编排页（三条规则的触发条件、启用状态与停用/删除操作）：

![规则页](docs/screenshots/02-rules.png)

新增规则表单（填写阈值、选择目标设备与动作；阈值为空或超出 0—60℃ 时拦截并给出红字提示）：

![新增规则](docs/screenshots/03-rule-form.png)

## 六、核心机制说明

规则引擎 `RuleEngine.evaluate(env, devices, rules)` 遍历启用规则，按传感器类型取环境值（温度取 `env.temperature`，人体红外取 `occupied` 折算的 0/1），与阈值按 `>`、`<`、`==` 比较；条件成立且目标设备存在时生成动作，若目标设备状态已与动作一致则跳过，避免状态抖动。

界面层使用 `@State` 修饰设备数组，切换设备时以新数组整体替换触发刷新；`ForEach` 的键生成器带上开关状态（`id_on`），保证组件复用后能正确重绘。

持久化层在 `aboutToAppear` 中初始化 Preferences 并读取数据，读取失败或无记录时回退默认设备与规则，保证应用总能正常启动。

## 七、操作演示录屏

[▶ 点击查看操作演示（约 25 秒）](docs/demo.mp4)

演示流程：首页查看四类设备状态与 Mock 环境读数 → 点击「规则管理」进入规则页 → 点「新增」填写阈值、选择目标设备与动作 → 保存规则，列表实时新增一条 → 返回首页，新增规则立即生效，对应设备被自动联动。

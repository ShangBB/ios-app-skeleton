# {{APP_NAME}} 架构与开发规则

本文件是架构的详版真源。`.codebuddy/rules/` 下的规则文件是执行清单，冲突时以本文件为准。

## 0. 项目基线

| 项 | 值 |
|---|---|
| 产品名 | {{APP_NAME}} |
| Bundle ID | `{{BUNDLE_ID}}` |
| App Group（预留，未启用） | `{{APP_GROUP}}` |
| 最低系统 | iOS {{IOS_TARGET}} |
| 语言 | Swift 6（严格并发） / SwiftUI |
| 设备 | iPhone（`TARGETED_DEVICE_FAMILY = 1`），仅竖屏 |
| 工程 | `{{APP_NAME}}.xcodeproj`（`objectVersion = 77`，文件夹同步组）；本地包 `Packages/{{KIT_NAME}}` |
| 三方依赖 | 当前无。CocoaPods 只在某个 SDK 不提供 SPM 版本时引入，且只在该 SDK 的包装 target 里出现 |
| 用户面向语言 | 英文（源语言 `en`），String Catalog 管理 |
| 调试输出 | 简体中文，仅 DEBUG 构建打印 |

## 1. 架构目标

主 App target 只做装配与业务切片；所有基础设施沉到本地 SPM 包。这样做的收益是可量化的：

- 基础设施（模型、设计令牌、日志、网络、服务封装）不依赖 App target，可独立编译和测试；
- 依赖方向由 `Package.swift` 的 target 依赖强制表达，破坏分层会编译失败，而不是靠 code review 拦；
- Feature 之间互不 import，新增/删除一个切片不会牵连其它切片。

## 2. 分层与依赖方向

```
App（装配：入口 / 容器 / 路由 / 根视图 / 占位屏）
  → Features（垂直业务切片）
    → Services（系统框架的唯一封装处）
      → Core（设计令牌 / 日志 / 本地化 / 导航 / 网络）
        → Models（纯值类型，全部 Sendable）
```

三条不可越界的线：

1. 依赖只向下，箭头方向不可反转。
2. `Features/*` 之间互不 `import`。跨切片通信只允许经 `AppRouter`（导航）与 `AppContainer`（全局状态与服务）。
3. `AppContainer` 是唯一构造具体 Service 的地方；视图通过 `@Environment(AppContainer.self)` / `@Environment(AppRouter.self)` 取得。

`{{KIT_NAME}}` 是伞 target，用 `@_exported` 转发 `Core` / `Models` / `Services`，App 侧只需 `import {{KIT_NAME}}`。feature 切片需要单独 import 某个 target 时，说明分层被打破了。

## 3. 目录结构

```
{{APP_NAME}}/
├── {{APP_NAME}}.xcodeproj
├── {{APP_NAME}}/
│   ├── App/
│   │   ├── {{APP_NAME}}App.swift        @main 入口
│   │   ├── AppContainer.swift        唯一装配点
│   │   ├── AppRouter.swift           NavigationStack 的 path
│   │   ├── RootView.swift            导航宿主 + navigationDestination
│   │   └── PlaceholderScreen.swift   未实现路由的落点（属于装配层，不属于任何切片）
│   ├── Features/
│   │   └── Home/
│   │       ├── HomeScreen.swift      根屏（当前为占位内容）
│   │       └── Views/                该切片私有的子视图
│   ├── Resources/
│   │   ├── Assets.xcassets/          一资源一 imageset / colorset / appiconset
│   │   ├── Localizable.xcstrings      UI 文案（String Catalog）
│   │   ├── LaunchScreen.storyboard   冷启动第一帧
│   │   └── PrivacyInfo.xcprivacy      隐私清单
│   └── Info.plist                    仅放三方 SDK 需要的键
├── Packages/{{KIT_NAME}}/
│   ├── Package.swift
│   ├── Sources/
│   │   ├── Models/                   纯值类型
│   │   ├── Core/
│   │   │   ├── DesignSystem/{Tokens,Components,Text}
│   │   │   ├── Localization/
│   │   │   ├── Logging/
│   │   │   ├── Navigation/
│   │   │   ├── Networking/
│   │   │   └── Persistence/          （第一个需要落盘的功能切片时创建）
│   │   ├── Services/                 相机 / 定位 / 地图 / 通知 / 相册 / 流媒体…
│   │   └── {{KIT_NAME}}/             Exports.swift
│   └── Tests/{{KIT_NAME}}Tests/
└── Docs/
```

新增一个 feature 切片时：

```
Features/<Slice>/
├── <Slice>Screen.swift          页面，只做布局与交互
├── <Slice>ViewModel.swift       有状态才建；@MainActor @Observable
├── <Slice>+Presentation.swift   纯展示映射（模型 → 展示值）
└── Views/                       该切片私有的子视图
```

Feature 目录名用领域名词（`Capture`、`Library`、`Settings`），不用 `Modules`、`Screens`、`Pages` 之类的归类层。

## 4. 依赖矩阵

| Target | 可依赖 | 允许 import 的系统框架 |
|---|---|---|
| Models | 无 | Foundation |
| Core | Models | Foundation、SwiftUI、UIKit、Observation |
| Services | Models、Core | Foundation、AVFoundation、CoreLocation、Photos、UserNotifications、MapKit、Network… |
| 将来的 vendor target（Ads 等） | Models、Core | 该 vendor SDK + Foundation |
| {{KIT_NAME}} | 以上全部 | 无实际代码，只有 `@_exported` |
| Features | {{KIT_NAME}} | SwiftUI、Foundation（`UIKit` 仅在 SwiftUI 无法表达时） |
| App | {{KIT_NAME}}、Features | SwiftUI、Foundation |

禁止：Feature 直接使用 `URLSession`、`AVCaptureSession`、`CLLocationManager`、`UNUserNotificationCenter`、`SwiftData` 容器。这些一律在 `Services` / `Core` 里封装后暴露。

## 5. 开发规则

### 5.1 命名

- 一律 UpperCamelCase 类型、lowerCamelCase 成员；文件名 = 类型名，一文件一类型。
- 页面 `XxxScreen`；子视图 `XxxView` 且放 `Views/`；列表单元 `XxxCell`；视图模型 `XxxViewModel`；展示映射 `Xxx+Presentation`；素材映射 `Xxx+Artwork`；能力协议 `XxxProviding`（`ClockProviding`）、解析协议 `XxxResolving`。
- 布尔值以 `is/has/should/can/must` 开头；异步方法用 `load/fetch/refresh/save/start/stop` 这类动词。
- 类型名不带 App 前缀（写 `LocationService`，不写 `CSLocationService`）。
- 禁止 `Manager` 万能后缀（`LocalizationManager` 这类确实管理一份状态的除外），禁止 `Utils`、`Helper`、`Common`、`Base*` 垃圾桶目录和基类。
- 禁止占位式命名：`temp`、`new`、`v2`、`finalFinal`。

### 5.2 分层职责

- 视图不写业务逻辑：不做网络、不读文件、不做日期与货币的临时格式化。
- Service 暴露 `async` 方法，不阻塞主线程；结果用返回值或 `AsyncStream`，不抛给视图去猜。
- Models 全部 `Sendable`，不引用 UIKit/SwiftUI 类型。
- 状态只放在一处：View 的 `@State`、`@Observable` 的 ViewModel、或 `AppContainer` 持有的服务。禁止同一份状态在两层各存一份。

### 5.3 并发

- Swift 6 严格并发；新增类型默认考虑 `Sendable`。
- UI 状态类型（ViewModel、Store、Router、Container）标 `@MainActor`。
- `Task` 内引用 `self` 时明确 `[weak self]`，除非任务生命周期与对象一致（例如 `.task {}` 中直接使用视图）。
- 同一件事只发一次：跨入口触发的刷新在持有者里保存 in-flight `Task` 并 join，不并发发两次。

### 5.4 日志

- 唯一出口是 `Log.debug(_:channel:file:line:)`。业务代码禁止 `print`、`os_log`、`NSLog`、`dump`。
- 日志文案用简体中文，面向开发者；UI 文案用英文。
- `channel` 按域选择，新增域时在 `Log.Channel` 里加 case，不要复用不相关的域。
- 生产构建不打印（`#if DEBUG` 已在实现里保证），调用点不需要再包一层判断。

### 5.5 文案与本地化

- UI 文案禁止裸字符串：视图用 `Text("home.title")`，String Catalog 是唯一真源。
- 新增文案必须同时补 `Localizable.xcstrings` 的 `en` 条目；其它语言可以后补，但键必须先存在。
- 格式化日期、数字、距离一律用 `Locale` 感知的 API，并把 `container.language.locale` 传下去。
- 语言名（`English`、`日本語`）属于语言自身的数据，放在 `AppLanguage`，不进 catalog。

### 5.6 设计令牌

- 颜色只走 `AppColor` 语义令牌；原始色值只允许出现在 `Palette` 与 `AppColor`。
- 字号只走 `AppFont`（`Font.TextStyle` 档位），保证 Dynamic Type；确需点数时在 `AppFont` 里命名常量。
- 间距只走 `AppSpacing` 的 8pt 网格；圆角只走 `AppRadius`。
- 必须同时支持 Dark Mode 与 Dynamic Type 才算完成。
- 令牌或组件有变化时，同步更新本文件 §7 的登记表。

### 5.7 资源

- 落位在 `{{APP_NAME}}/Resources/Assets.xcassets/`，一资源一 `imageset` / `colorset` / `appiconset`，目录内必须有 `Contents.json`。
- 代码引用走生成的资源符号（`Image(.launchBackground)`），禁止裸字符串资源名。
- 照片、全屏背景用 JPEG；需要透明或锐边用 PNG；App 图标 1024×1024 且无 alpha。

### 5.8 错误处理

- 基础设施失败一律降级并记日志，不把错误抛进视图层：缓存读不到就用打包资源，容器打不开就退内存，网络失败就保留上一份数据。
- 只有用户主动触发、且用户需要知道失败的操作，才把错误变成可展示状态。
- 禁止空 `catch {}`；至少 `Log.debug` 一行说明降级到了什么。

### 5.9 代码风格

- SwiftFormat + SwiftLint（配置见仓库根目录），行长 ≤ 120，4 空格缩进。
- 早返回用 `guard`；嵌套超过三层就拆函数。
- 注释只写"为什么"和取舍，不写"这段代码做了什么"，不套文件头模板，不留空 `// MARK: - Lifecycle`。
- 不使用 `TODO` / `FIXME` / 预留空方法；未完成的东西不合并。
- 反 AI 生成痕迹：单实现不抽协议，不造 `DataManager`/`BaseViewModel`/`CommonHelper`，不复述式注释，允许少量合理重复，旧实现直接删除而不是注释掉。

## 6. 导航

- 路由是 `Route`（`Hashable, Sendable`），`Route.screen` 手工穷举、无 `default`：新增路由必须显式声明归属屏。
- `AppRouter.push` 对"同一屏、不同数据"做替换而非堆叠。
- `RootView` 是唯一 `navigationDestination(for: Route.self)` 的地方，`switch` 无 `default`。
- 未实现的功能先落到 `PlaceholderScreen`，不要为占位能力另造一个 feature。

## 7. 组件与令牌登记表

| 类别 | 名称 | 位置 | 备注 |
|---|---|---|---|
| Token | `AppColor` | `Core/DesignSystem/Tokens/AppColor.swift` | 语义色，含 `chrome*` 固定色 |
| Token | `AppFont` | `Core/DesignSystem/Tokens/AppFont.swift` | 只用 TextStyle |
| Token | `AppSpacing` | `Core/DesignSystem/Tokens/AppSpacing.swift` | 8pt 网格 |
| Token | `AppRadius` | `Core/DesignSystem/Tokens/AppRadius.swift` | 按角色 |
| Token | `Palette` | `Core/DesignSystem/Tokens/Palette.swift` | 原始色值唯一允许处 |
| Component | — | `Core/DesignSystem/Components/` | 首个跨切片复用的组件落地时登记 |

## 8. Figma 接入

- 一律经 **figma-bridge MCP** 直连：`list_files` → `get_selection` / `get_design_context` → `save_screenshots`；不用 Dev Mode / REST 导出。
- 令牌取值走 `get_variable_defs` / `get_styles`；文件里没有的变量不要臆造，先落到 `Palette` 再派生语义名。
- 变量路径 → Swift 名：`color/surface/primary` → `AppColor.surface`；间距 → `AppSpacing.s2`；圆角 → `AppRadius.card`。
- Variant → Swift 枚举参数，不新增类型：`PrimaryButton(size: .large)`。
- 组件 props 用 Swift 命名（`icon`、`title`），不用 Figma 原始属性名。
- 导出统一 @3x（像素 = pt × 3），`Contents.json` 只填 3x；固定文案优先合并切图；同一张美术只导一次。
- 临时目录 `.figma-tmp/` 用完即删，不进仓库。
- 启动页落两处并复用同一张背景：`LaunchScreen.storyboard`（配 `INFOPLIST_KEY_UILaunchStoryboardName`）+ App 内启动页。

## 9. 数据与素材管线

需要批量生成或校验资源/数据时，写成 `Scripts/*.swift` 独立脚本：

- `#!/usr/bin/env swift`，可独立运行，不依赖 App target；
- 验收阈值写成常量（例如最小宽度、最大体积），不散落在魔法数里；
- 通过退出码表达结果（0 通过 / 1 不通过），便于挂 CI；
- 文件头注释写清"为什么需要这个脚本"和用法。

## 10. 测试与验证

- 纯逻辑（路由去重、端点构造、文案预算、解析、时间计算）放 `Packages/{{KIT_NAME}}/Tests/`。
- 跑包测试：

  ```sh
  cd Packages/{{KIT_NAME}}
  xcodebuild test -scheme {{KIT_NAME}} -destination 'platform=iOS Simulator,name=<installed iPhone>'
  ```

  机型从 `xcrun simctl list devices available` 里挑；只写机型名会匹配最新运行时，该运行时没有这个机型时改用 `id=<UDID>`。

- App 侧的 `{{APP_NAME}}` scheme 目前不含 Testables（测试都在包里）；需要 UI 测试时再新建 target。
- 每次合入必须满足：工程可编译、包内测试通过、App 可冷启动到 `HomeScreen`。

## 11. 与其它仓库的关系

- 每个仓库独立：不共享本地包、不引用彼此的路径、不复制 `Podfile` / `Package.resolved`、不共享 Bundle ID 或任何 App 标识。
- 参考其它仓库的实现时，只参照**方案与取舍**（分层位置、服务封装、降级策略、资源管线），代码在本仓库按本文规则重写。
- 相同点只限架构约定；实现细节允许不同，不同之处不需要反向同步。

## 12. 待定项（需要时再落地）

- 广告 / 归因 SDK 包装 target（与 `Services` 平级的 `Ads`）。
- 持久化（SwiftData）：每个领域一个 `@Model` + 一个 Store，独立 `ModelConfiguration`，容器失败退内存。
- 通知、相册、相机、定位权限文案：落到 `INFOPLIST_KEY_NS*UsageDescription`。
- 隐私清单按实际采集的数据类型补齐 `PrivacyInfo.xcprivacy`。
- App Store 分类：`INFOPLIST_KEY_LSApplicationCategoryType` 按产品补上。
- CI：编译 + 包测试 + 脚本校验。

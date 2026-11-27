# 模板说明

## 目录职责

| 路径（占位符形式） | 职责 | 改动频率 |
|---|---|---|
| `{{APP_NAME}}.xcodeproj` | 唯一工程文件，App target | 低；新增文件不需要动它 |
| `{{APP_NAME}}/App/{{APP_NAME}}App.swift` | `@main`，注入 container / router / locale，`.task { container.start() }` | 低 |
| `{{APP_NAME}}/App/AppContainer.swift` | 唯一装配点，`@MainActor @Observable` | 每个新服务加一次 |
| `{{APP_NAME}}/App/AppRouter.swift` | `path: [Route]`，同屏替换而非堆叠 | 低 |
| `{{APP_NAME}}/App/RootView.swift` | 唯一 `navigationDestination(for: Route.self)`，switch 无 default | 每个新路由加一次 |
| `{{APP_NAME}}/App/PlaceholderScreen.swift` | 未实现路由的落点 | 几乎不动 |
| `{{APP_NAME}}/Features/Home/` | 首个切片样板：Screen + `Views/` | 复制成新切片 |
| `{{APP_NAME}}/Resources/` | Asset Catalog、String Catalog、LaunchScreen、PrivacyInfo | 常改 |
| `{{APP_NAME}}/Info.plist` | 只放三方 SDK 键；权限文案走 `INFOPLIST_KEY_*` | 低 |
| `Packages/{{KIT_NAME}}/Sources/Models` | 纯 `Sendable` 值类型，只 import Foundation | 常改 |
| `Packages/{{KIT_NAME}}/Sources/Core` | DesignSystem（Tokens/Components）、Localization、Logging、Navigation、Networking | 常改 |
| `Packages/{{KIT_NAME}}/Sources/Services` | 系统框架唯一封装处，`async` 接口 | 常改 |
| `Packages/{{KIT_NAME}}/Sources/{{KIT_NAME}}` | 伞 target，`@_exported import Core/Models/Services` | 加新 target 时 |
| `Packages/{{KIT_NAME}}/Tests` | 纯逻辑测试（路由去重、端点构造、解析、时间） | 常改 |
| `Docs/Architecture.md` | 架构真源 + 令牌/组件登记表 §7 | 有结构性改动时 |
| `.codebuddy/rules/*.mdc` | 四份执行清单 | 几乎不动 |
| `Scripts/` | 独立 `#!/usr/bin/env swift` 资源/数据脚本，退出码表达结果 | 按需 |

## pbxproj 结构（objectVersion 77）

- App target 用 `PBXFileSystemSynchronizedRootGroup` 同步 `{{APP_NAME}}/` 整个文件夹：**往磁盘加 `.swift` / 资源文件即可被编译**，不需要改工程文件；例外通过 `membershipExceptions` 排除（当前只排除 `Info.plist`）。
- 本地包通过 `XCLocalSwiftPackageReference`（`relativePath = Packages/{{KIT_NAME}}`）+ `XCSwiftPackageProductDependency` 接入，App target 只依赖伞 target 一个产品。
- 构建配置要点：`SWIFT_VERSION = 6.0`、`IPHONEOS_DEPLOYMENT_TARGET = {{IOS_TARGET}}`、`TARGETED_DEVICE_FAMILY = 1`、`GENERATE_INFOPLIST_FILE = YES` + `INFOPLIST_FILE` 组合（权限文案写 `INFOPLIST_KEY_NS*UsageDescription`）、`ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES`（资源符号）、`SWIFT_EMIT_LOC_STRINGS = YES`、`LOCALIZATION_PREFERS_STRING_CATALOGS = YES`、`ENABLE_PREVIEWS = YES`。
- 共享 scheme 在 `xcshareddata/xcschemes/`，引用工程名与 target blueprint id；改名时三处（`BuildableName`、`BlueprintName`、`ReferencedContainer`）必须一起改。
- `project.xcworkspace/contents.xcworkspacedata` 用 `self:` 引用，不含工程名，但整个 `.xcodeproj` 目录必须一起重命名。

## 参数化点

| 占位符 | 替换值 | 典型位置 |
|---|---|---|
| `{{APP_NAME}}` | 产品名 | 目录、工程、target、scheme、`@main` 类型、README/Architecture、`home.title` 文案 |
| `{{KIT_NAME}}` | 本地包名（默认 `<name>Kit`） | `Packages/`、`Package.swift`、`import`、伞 target、测试 target |
| `{{BUNDLE_ID}}` | Bundle ID | pbxproj `PRODUCT_BUNDLE_IDENTIFIER`、文档 |
| `{{APP_GROUP}}` | App Group | 文档（`group.<bundle-id>`，工程里未启用） |
| `{{IOS_TARGET}}` / `{{IOS_MAJOR}}` | 最低系统 | pbxproj / `Package.swift` / `Architecture §0` |

不参数化、按产品再改的：品牌色（`Palette`）、字体设计（`AppFont` 的 `design`）、支持语言（`AppLanguage`）、App 图标、App Store 分类、`PrivacyInfo.xcprivacy` 采集项。

## 允许的定制（记得同步改多处）

- **语言集合**：`Core/Localization/AppLanguage.swift` 的 case ←→ pbxproj `knownRegions` ←→ `Localizable.xcstrings` 新增 key 的 `en` 条目。源语言固定 `en`。
- **设备/方向**：pbxproj `TARGETED_DEVICE_FAMILY`（1 = iPhone，1,2 = iPhone+iPad）、`INFOPLIST_KEY_UISupportedInterfaceOrientations`，以及 `Docs/Architecture.md` §0 的表格。
- **三方 SDK**：在 `Package.swift` 新建与 `Services` 平级的 target，只有它 `import` SDK；令牌/网络等仍走 `Core`。不要退回 CocoaPods，除非该 SDK 没有 SPM 版本。
- **持久化**：`Core/Persistence` 放协议与值类型，`Services` 封装 SwiftData 容器；容器失败退内存。
- **App Group**：确定启用时再加 entitlement 与 `INFOPLIST_KEY`，同时更新 README 与 Architecture §0（模板默认只预留文档）。

## 模板里故意留空的地方

- `AppIcon.appiconset` 只有 `Contents.json`，等设计稿生成 1024×1024 无 alpha 图标。
- `Core/DesignSystem/Components/` 与 `Features/Home/Views/` 只有 `.gitkeep`；首个组件落地后登记 `Docs/Architecture.md` §7。
- `Scripts/` 为空；第一个脚本落地时按 `Architecture.md` §9 写。
- `Palette` 里的色值是可用默认值，不是品牌色。

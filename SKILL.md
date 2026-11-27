---
name: ios-app-skeleton
description: Scaffold a new iOS app repository from the team's SwiftUI skeleton — a compilable Xcode project (objectVersion 77, folder-synchronized groups) with a local SPM package split into Models/Core/Services, design tokens, DEBUG-only logging, String Catalog localization, navigation routing, privacy manifest, and the four .codebuddy rule files. Use when the user asks to create or initialize a new iOS project, bootstrap an app skeleton, or reuse this architecture in a new repo. Not for adding features to an existing app.
---

# iOS App Skeleton

## 产出

一条命令生成一个可编译的 iOS 仓库骨架：

```
<Project>/
├── <Project>.xcodeproj           objectVersion 77，文件夹同步组，无需手工加文件引用
│   └── xcshareddata/xcschemes/<Project>.xcscheme
├── <Project>/
│   ├── App/                     入口、AppContainer、AppRouter、RootView、PlaceholderScreen
│   ├── Features/Home/           首个占位切片，后续切片照此复制
│   ├── Resources/               Assets.xcassets、Localizable.xcstrings、LaunchScreen、PrivacyInfo
│   └── Info.plist               只放三方 SDK 需要的键
├── Packages/<Project>Kit/
│   └── Sources/{Models,Core,Services,<Project>Kit} + Tests
├── Docs/Architecture.md         架构详版真源（含令牌登记表与 Figma 接入）
├── .codebuddy/rules/            架构分层 / 代码风格 / Git 提交 / Figma 接入 四份清单
├── .swiftlint.yml  .swiftformat  .gitignore  README.md  Scripts/
```

骨架固定这些选择，不要在建项目时重新发明：Swift 6 严格并发 + SwiftUI、最低 iOS 17、iPhone 竖屏、英文 UI + 简体中文 DEBUG 日志、语义令牌 + 8pt 网格、String Catalog、`App → Features → Services → Core → Models` 单向依赖。

## 何时使用

- 用户要从零建一个新 iOS App 仓库，或要求"照当前项目的架构搭个新项目"。
- 用户要复用这套分层 / 令牌 / 日志 / 规则。
- 不适用：在已有项目里加功能（用该项目自己的 `Docs/Architecture.md` 与规则）；把现有项目改成这套架构（那是重构，不是初始化）。

## 工作流

### 1. 先弹窗确认（必做，不要靠目录名猜）

用 `ask_followup_question` 一次问清，只问这三项 + 输出路径：

| 字段 | 说明 | 校验 |
|---|---|---|
| 产品名 | PascalCase Swift 模块名，如 `Trailbook` | `^[A-Z][A-Za-z0-9]{1,29}$` |
| Bundle ID | 反向域名，如 `com.acme.trailbook` | 必须以组织前缀开头 |
| 组织前缀 | 如 `com.acme` | 反向域形式 |
| 输出路径 | 默认 `<cwd>/<产品名>`，必须不存在或为空 | 非空目录直接拒绝 |

产品名含空格、连字符、中文时先提出建议名（如 `Travel Footprint` → `TravelFootprint`），让用户确认再继续。
其余参数用默认值，不追加提问：本地包名 `<产品名>Kit`、App Group `group.<bundle-id>`、最低 iOS 17。
只有用户明确要求时才覆盖：`--kit`、`--ios`（≥17）、`--app-group`。

### 2. 生成

```sh
python3 ~/.codebuddy/skills/ios-app-skeleton/scripts/scaffold.py \
  --name Trailbook \
  --bundle-id com.acme.trailbook \
  --org-prefix com.acme \
  --path /Users/<user>/Projects/Trailbook
```

脚本会替换内容和文件名里的占位符、拒绝非空目录、并在结束时检查没有残留 `{{...}}`。不要手工复制 `assets/template` 再改名字，容易漏掉 `Packages/`、scheme、xcworkspace 与 pbxproj 里的引用。

### 3. 验证（必做）

```sh
bash ~/.codebuddy/skills/ios-app-skeleton/scripts/verify.sh /Users/<user>/Projects/Trailbook
```

依次跑：App 构建 → 包内测试 → swiftlint / swiftformat（装了才跑）。全部通过才算完成；失败先读 `references/verification.md` 再改，不要跳过验证就交付。

### 4. 交付与后续

报告：路径、构建与测试结果、以及这些仍未启用的项——签名团队、App 图标（`AppIcon.appiconset` 为空）、App Store 分类（`INFOPLIST_KEY_LSApplicationCategoryType`）、App Group（只在文档里预留）。

- 不要自动 `git init`、不要自动提交；用户要求时再用 Conventional Commits 一次性提交全部改动。
- 新项目第一次接 Figma 时，按生成出来的 `.codebuddy/rules/Figma接入规范.mdc` 走 figma-bridge MCP。

## 生成后必须保持的约定（摘要，详版看新项目的 `Docs/Architecture.md`）

- 依赖只向下：`App → Features → Services → Core → Models`；`Features/*` 之间禁止互相 import；跨切片只经 `AppRouter` / `AppContainer`。
- `AppContainer` 是唯一构造 Service 的地方；视图用 `@Environment` 取。
- 日志唯一出口 `Log.debug(_:channel:file:line:)`，文案简体中文、仅 DEBUG 打印；UI 文案进 `Localizable.xcstrings` 的 `en`。
- 颜色/字号/间距/圆角只写 `AppColor` / `AppFont` / `AppSpacing` / `AppRadius`；新增令牌或组件同步登记 `Docs/Architecture.md` §7。
- 资源落 `Assets.xcassets/`，引用走资源符号；照片 JPEG、透明 PNG、图标 1024×1024 无 alpha。
- 基础设施失败降级 + 一行日志，不把错误抛给视图；禁止空 `catch {}`。

## 参数替换表

| 占位符 | 来源 | 出现位置 |
|---|---|---|
| `{{APP_NAME}}` | `--name` | 工程名、目录名、target、scheme、`@main` 类型、文档 |
| `{{KIT_NAME}}` | `--kit`（默认 `<name>Kit`） | 本地包目录、`Package.swift`、`import`、伞 target |
| `{{BUNDLE_ID}}` | `--bundle-id` | pbxproj、README、Architecture §0 |
| `{{APP_GROUP}}` | `--app-group` | README、Architecture §0（仅文档预留） |
| `{{IOS_TARGET}}` / `{{IOS_MAJOR}}` | `--ios` | pbxproj / `Package.swift` / Architecture §0 |

## 常见偏差（不要做）

- 用连字符、空格或小写开头做模块名——Swift target 名不合法，构建直接失败。
- 只改 `README` 和目录名，不改 pbxproj / scheme / xcworkspace 里的工程名引用——scheme 打不开或产物名对不上。
- 往模板里塞 CocoaPods / 三方 SDK——需要时按 `Architecture.md` §4 新建与 `Services` 平级的包装 target。
- 删除 `.codebuddy/rules/` 或 `Docs/Architecture.md`——规则与登记表是这套骨架的一半价值。
- 顺手把模板的占位色板当成最终品牌色。`Palette` / `AppColor` 只是可用的默认值，换品牌色时改 `Palette` 一处。

## 参考

- `references/template-notes.md` — 模板逐文件职责、pbxproj/scheme 结构、允许的定制点。
- `references/verification.md` — 验证命令、常见失败与修复、验收标准。

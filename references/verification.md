# 验证与排错

## 一套完整验收

```sh
ROOT=/Users/<user>/Projects/<Project>

# 1. 无残留占位符（生成脚本已自检，人工再确认一次）
grep -rn "{{" "$ROOT" --include="*.swift" --include="*.md" --include="*.pbxproj" --include="*.json" --include="*.mdc"

# 2. App 构建
xcodebuild -project "$ROOT/<Project>.xcodeproj" -scheme <Project> \
  -destination 'generic/platform=iOS Simulator' build

# 3. 包测试（必须在包目录下执行；device 用 id 最稳）
cd "$ROOT/Packages/<Project>Kit"
xcrun simctl list devices available
xcodebuild test -scheme <Project>Kit -destination 'platform=iOS Simulator,id=<UDID>'

# 4. Lint / 格式（可选工具）
cd "$ROOT"
swiftlint --strict
swiftformat --lint .
```

`scripts/verify.sh <project-root>` 会把 2–4 串起来，并自动从 `xcodebuild -showdestinations` 里挑一个已安装的模拟器；工具没装则跳过 lint 并注明。

## 验收标准

- 构建 exit 0；包测试 exit 0；可选 lint 无 error。
- App 能冷启动到 `HomeScreen`，`HomeScreen` 上显示产品名与 `home.subtitle` 文案。
- 工程内无 `{{...}}`、无裸字符串 UI 文案、无硬编码 RGB（`Palette` 之外）、无 `print`。
- 新增文件后工程仍能编译（文件夹同步组生效，不需要手动加引用）。

## 常见失败与处理

| 现象 | 原因 | 处理 |
|---|---|---|
| `xcodebuild: error: tool 'xcodebuild' requires Xcode` | 只装了 Command Line Tools | `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` |
| `Unable to find a destination matching ...` | 指定机型的模拟器未安装 | `xcrun simctl list devices available` 选一个已安装机型；verify.sh 已自动探测 |
| `no such module 'Core'` / `no such module '<Kit>'` | 在错误目录跑包测试，或 App 侧漏了伞 target 依赖 | 进 `Packages/<Kit>` 再 `xcodebuild test`；App 只 import 伞 target |
| `Cannot find 'AppColor' in scope` | 文件没 `import <Kit>`，或加进了错误 target | 检查文件所在目录与 `Package.swift` 的 target |
| 资源符号 `Image(.xxx)` 找不到 | 资源没进 Asset Catalog，或资源目录缺 `Contents.json` | 补 `Contents.json`，Clean Build Folder 后重编 |
| Swift 6 并发报错（`Sendable` / 跨 actor） | 新类型没标 `Sendable`，UI 状态没标 `@MainActor` | 按 `Architecture.md` §5.3 修，不要用 `@unchecked Sendable` 糊过去 |
| `swiftlint --strict` 报 `identifier_name` 的 `s1…s8` | 配置被改 | 确认 `.swiftlint.yml` 的 `excluded` 仍含 `s1…s8` |
| 真机签名失败 | 团队 / 证书未配置 | 首次打开工程设置 Team；验证一律走模拟器 |
| 新增 SPM target 后 App 找不到模块 | 伞 target 没转发，或 `Package.swift` 没加依赖 | 新 target 加进 `Package.swift` 依赖链，并在伞 target 里 `@_exported import` |
| String Catalog 文案不生效 | key 没加 `en` 条目，或视图写了裸字符串 | 补 `Localizable.xcstrings` 的 `en`，视图统一 `Text("key")` |

## 交付前自查

- [ ] `verify.sh` 通过
- [ ] 签名团队、App 图标、App Store 分类三项已告知用户"仍未配置"
- [ ] 没有自动 `git init` / 提交（除非用户要求）
- [ ] 新项目路径不在 skill 目录、也不在其它项目的 `Packages/` 内

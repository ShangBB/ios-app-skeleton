# {{APP_NAME}}

iOS app. Architecture and development rules live in [Docs/Architecture.md](Docs/Architecture.md);
the machine-readable checklists are in `.codebuddy/rules/`.

The app currently launches straight into a placeholder `HomeScreen`. No feature slices are built
yet — the repository is the skeleton (assembly layer, local package, design tokens, logging,
localization, navigation, networking) plus the rules that keep it that way.

## Open

`{{APP_NAME}}.xcodeproj` — no workspace needed; the only package is the local one at
`Packages/{{KIT_NAME}}`.

## Build and test

```sh
xcodebuild -project {{APP_NAME}}.xcodeproj -scheme {{APP_NAME}} \
  -destination 'generic/platform=iOS Simulator' build

cd Packages/{{KIT_NAME}}
xcodebuild test -scheme {{KIT_NAME}} -destination 'platform=iOS Simulator,name=<installed iPhone>'
```

Find an installed model with `xcrun simctl list devices available`. A name-only destination
resolves against the newest runtime, so add `OS=` or use `id=<UDID>` when the model is missing there.

Lint and format (optional tools, not vendored):

```sh
swiftlint --strict
swiftformat --lint .
```

## Layout

| Path | Holds |
|---|---|
| `{{APP_NAME}}/App/` | entry point, container, router, root view, placeholder screen |
| `{{APP_NAME}}/Features/` | vertical feature slices, one directory each |
| `{{APP_NAME}}/Resources/` | asset catalog, String Catalog, launch screen, privacy manifest |
| `Packages/{{KIT_NAME}}/Sources/Models` | `Sendable` value types |
| `Packages/{{KIT_NAME}}/Sources/Core` | design tokens, logging, localization, navigation, networking |
| `Packages/{{KIT_NAME}}/Sources/Services` | the only wrappers around system frameworks |
| `Packages/{{KIT_NAME}}/Tests` | logic tests |
| `Docs/` | architecture document |
| `Scripts/` | standalone asset/data pipeline scripts (add when the first one is needed) |

## Identifiers

- Bundle ID: `{{BUNDLE_ID}}`
- App Group reserved, not enabled: `{{APP_GROUP}}`

These were generated for this repository. Change them in the target build settings and here
together if the app is ever registered elsewhere.

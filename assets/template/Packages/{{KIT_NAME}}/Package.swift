// swift-tools-version: 6.0
import PackageDescription

/// Everything that is not a screen lives here. The app target stays a thin assembly shell, so this
/// package is the only place infrastructure can grow.
let package = Package(
    name: "{{KIT_NAME}}",
    platforms: [.iOS(.v{{IOS_MAJOR}})],
    products: [
        .library(name: "{{KIT_NAME}}", targets: ["{{KIT_NAME}}"])
    ],
    targets: [
        // Value types only: no framework imports beyond Foundation, everything `Sendable`.
        .target(name: "Models"),
        .target(name: "Core", dependencies: ["Models"]),
        // System-framework wrappers sit here, and only here. Features never talk to AVFoundation,
        // CoreLocation or URLSession directly.
        .target(name: "Services", dependencies: ["Models", "Core"]),
        // Vendor SDK targets (ads, attribution, analytics) join the package next to Services rather
        // than inside it, so nothing else has to learn about a third-party framework.
        .target(name: "{{KIT_NAME}}", dependencies: ["Models", "Core", "Services"]),
        .testTarget(name: "{{KIT_NAME}}Tests", dependencies: ["{{KIT_NAME}}", "Core", "Services"])
    ]
)

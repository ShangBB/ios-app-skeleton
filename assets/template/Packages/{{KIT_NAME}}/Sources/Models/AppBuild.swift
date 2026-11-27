import Foundation

/// What this copy of the app is: the numbers shown on an about page and attached to diagnostics.
/// Read once at assembly time and passed down, so a test or a preview can describe a build without
/// touching `Bundle.main`.
public struct AppBuild: Sendable, Equatable {
    public let version: String
    public let build: String

    public init(version: String, build: String) {
        self.version = version
        self.build = build
    }

    public static func current(bundle: Bundle = .main) -> AppBuild {
        AppBuild(
            version: bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0",
            build: bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0"
        )
    }
}

import Foundation
import Observation

/// The one writer of the language choice. Views only read it and put `.environment(\.locale, …)` on
/// the root, so SwiftUI resolves copy and formats in the chosen language everywhere at once.
@MainActor
@Observable
public final class LocalizationManager {
    public enum DefaultsKey {
        public static let chosen = "language.chosen"
    }

    public private(set) var language: AppLanguage

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = defaults.string(forKey: DefaultsKey.chosen)
            .flatMap(AppLanguage.init(rawValue:))
            ?? Self.systemPreferredLanguage()
    }

    /// Whether the first-launch picker has an answer to show. The gate is shown while this is false.
    public var hasChosen: Bool {
        defaults.string(forKey: DefaultsKey.chosen).flatMap(AppLanguage.init(rawValue:)) != nil
    }

    public var locale: Locale { language.locale }

    public func choose(_ language: AppLanguage) {
        self.language = language
        defaults.set(language.rawValue, forKey: DefaultsKey.chosen)
        Log.debug("界面语言切到 \(language.rawValue)", channel: .app)
    }

    /// First launch follows the device when the device already speaks one of ours; otherwise it
    /// starts in English rather than showing an unreadable screen.
    private static func systemPreferredLanguage() -> AppLanguage {
        let preferred = Locale.preferredLanguages.first ?? AppLanguage.fallback.rawValue
        let code = preferred.split(separator: "-").first.map(String.init) ?? preferred
        return AppLanguage(rawValue: code) ?? .fallback
    }
}

import Foundation

/// The languages the app ships. English is the source language — the product is designed for it
/// first and everything else is a translation — so it is also the fallback when the stored choice is
/// missing or no longer supported.
public enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case english = "en"
    case german = "de"
    case spanish = "es"
    case french = "fr"
    case italian = "it"
    case portuguese = "pt"
    case dutch = "nl"
    case swedish = "sv"
    case polish = "pl"
    case turkish = "tr"
    case japanese = "ja"
    case korean = "ko"

    public static let fallback: AppLanguage = .english

    public var id: String { rawValue }

    /// Each language named in itself, which is the convention a picker follows.
    public var nativeName: String {
        switch self {
        case .english: "English"
        case .german: "Deutsch"
        case .spanish: "Español"
        case .french: "Français"
        case .italian: "Italiano"
        case .portuguese: "Português"
        case .dutch: "Nederlands"
        case .swedish: "Svenska"
        case .polish: "Polski"
        case .turkish: "Türkçe"
        case .japanese: "日本語"
        case .korean: "한국어"
        }
    }

    public var locale: Locale { Locale(identifier: rawValue) }
}

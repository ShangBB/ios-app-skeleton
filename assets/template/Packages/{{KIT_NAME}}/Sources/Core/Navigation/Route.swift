import Foundation

/// Grows one case at a time as feature slices land. Anything that is not built yet falls back to the
/// placeholder screen, so a navigation stack can already be wired without inventing pages.
public enum Route: Hashable, Sendable {
    /// Every not-yet-built destination. It is a route rather than a `nil` push, because a call site
    /// that navigates now should not have to change when the real screen arrives.
    case placeholder
}

public extension Route {
    /// The screen a route opens, without its data. Two routes onto one screen must not stack: the
    /// way back would then lead to the entry just left rather than to where the trail started.
    ///
    /// Spelled out with no `default`, so a route added later has to name its screen instead of
    /// quietly counting as a screen of its own.
    var screen: Screen {
        switch self {
        case .placeholder: .placeholder
        }
    }

    enum Screen: Hashable, Sendable {
        case placeholder
    }
}

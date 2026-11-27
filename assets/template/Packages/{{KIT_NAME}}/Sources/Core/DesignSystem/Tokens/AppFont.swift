import SwiftUI

/// Text styles rather than point sizes, so every label scales with Dynamic Type. The few places that
/// need a number (an oversized brand mark) get a named constant instead of an inline value.
public enum AppFont {
    public static var display: Font { .system(.largeTitle, design: .rounded, weight: .bold) }
    public static var title: Font { .system(.title2, design: .rounded, weight: .semibold) }
    public static var headline: Font { .system(.headline, weight: .semibold) }
    public static var body: Font { .system(.body) }
    public static var callout: Font { .system(.callout) }
    public static var caption: Font { .system(.caption) }
    public static var captionEmphasized: Font { .system(.caption, weight: .semibold) }

    /// Monospaced digits for timers, counters and coordinates that must not reflow.
    public static var numeric: Font { .system(.body, design: .monospaced) }

    public static let brandMarkSize: CGFloat = 28
}

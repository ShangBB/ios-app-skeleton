import Foundation

/// An 8pt grid. Every spacing in the app is one of these steps, which keeps layouts aligned and
/// makes a design hand-off a lookup instead of a measurement.
public enum AppSpacing {
    /// 4pt
    public static let s1: CGFloat = 4
    /// 8pt
    public static let s2: CGFloat = 8
    /// 12pt
    public static let s3: CGFloat = 12
    /// 16pt
    public static let s4: CGFloat = 16
    /// 20pt
    public static let s5: CGFloat = 20
    /// 24pt
    public static let s6: CGFloat = 24
    /// 32pt
    public static let s7: CGFloat = 32
    /// 40pt
    public static let s8: CGFloat = 40

    /// Horizontal page inset. Screens use this instead of inventing their own margin.
    public static let pageInset: CGFloat = s4
}

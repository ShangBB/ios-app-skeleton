import SwiftUI
import UIKit

/// Raw colour values are allowed to live here and nowhere else. Semantic names in `AppColor` are the
/// only thing views may reference.
public enum Palette {
    /// A colour that follows the system appearance.
    public static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    /// A colour pinned to one appearance. Use it for content drawn over media, where flipping with
    /// the system would break contrast (viewfinder chrome, watermarks).
    public static func fixed(_ hex: UInt32) -> Color {
        Color(UIColor(hex: hex))
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

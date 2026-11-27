import SwiftUI

/// Semantic colours. A view names the role it needs, never a value, so a palette change or a Dark
/// Mode fix is a one-file edit.
public enum AppColor {
    public static var background: Color { Palette.adaptive(light: 0xF6F7F9, dark: 0x0B0C0F) }
    public static var surface: Color { Palette.adaptive(light: 0xFFFFFF, dark: 0x16181D) }
    public static var surfaceElevated: Color { Palette.adaptive(light: 0xFFFFFF, dark: 0x1F2229) }
    public static var separator: Color { Palette.adaptive(light: 0xE3E5EA, dark: 0x2C3038) }

    public static var textPrimary: Color { Palette.adaptive(light: 0x121418, dark: 0xF4F5F7) }
    public static var textSecondary: Color { Palette.adaptive(light: 0x626873, dark: 0x9AA1AD) }
    public static var textOnBrand: Color { Palette.fixed(0xFFFFFF) }

    public static var brand: Color { Palette.adaptive(light: 0x2D6BFF, dark: 0x5B8CFF) }
    public static var brandMuted: Color { Palette.adaptive(light: 0xE8EFFF, dark: 0x1B2740) }
    public static var success: Color { Palette.adaptive(light: 0x1F9D62, dark: 0x3FCB86) }
    public static var warning: Color { Palette.adaptive(light: 0xD98300, dark: 0xF2B33D) }
    public static var danger: Color { Palette.adaptive(light: 0xD33A3A, dark: 0xFF6B6B) }

    /// Chrome drawn on top of a camera feed or a full-bleed photo. Deliberately not adaptive.
    public static var chromeBackground: Color { Palette.fixed(0x000000) }
    public static var chromeForeground: Color { Palette.fixed(0xFFFFFF) }
}

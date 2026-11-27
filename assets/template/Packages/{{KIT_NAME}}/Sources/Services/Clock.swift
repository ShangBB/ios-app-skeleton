import Foundation

/// Time as a dependency. Services that stamp or expire anything take this instead of calling `Date()`
/// directly, which is what makes those paths testable without waiting.
public protocol ClockProviding: Sendable {
    var now: Date { get }
}

public struct SystemClock: ClockProviding {
    public init() {}

    public var now: Date { Date() }
}

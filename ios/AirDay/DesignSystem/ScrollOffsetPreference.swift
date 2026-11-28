import SwiftUI

struct ScrollMinYPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

enum RubberBand {
    /// Classic rubber-band curve (resists as you pull further).
    static func displacement(_ raw: CGFloat) -> CGFloat {
        guard raw > 0 else { return 0 }
        let c: CGFloat = 0.52
        let d: CGFloat = 420
        return (1.0 - (1.0 / ((raw * c / d) + 1.0))) * d
    }
}
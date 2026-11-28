import SwiftUI

/// Single source for playful Air Day visuals (v2).
enum AirDayDesign {
    enum Colors {
        static let accent = Color(red: 0.16, green: 0.62, blue: 0.56)
        static let accentSecondary = Color(red: 0.98, green: 0.48, blue: 0.40)
        static let caution = Color.orange
        static let stayIn = Color(red: 0.85, green: 0.28, blue: 0.38)
        static let canvas = Color(.systemBackground)
        static let elevated = Color(.secondarySystemBackground)
        static let elevatedTertiary = Color(.tertiarySystemBackground)
    }

    enum Spacing {
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let card: CGFloat = 20
        static let metric: CGFloat = 14
        static let chip: CGFloat = 999
    }

    enum Motion {
        /// Snappy UI feedback (buttons, toggles).
        static let snappy = Animation.spring(response: 0.32, dampingFraction: 0.68)
        /// Hero / layout changes.
        static let gentle = Animation.spring(response: 0.48, dampingFraction: 0.82)
        /// Overscroll return.
        static let rubberBand = Animation.interpolatingSpring(stiffness: 220, damping: 22)

        static func preferred(_ animation: Animation) -> Animation? {
            UIAccessibility.isReduceMotionEnabled ? nil : animation
        }
    }

    enum Layout {
        /// HIG minimum; primary actions aim larger.
        static let minTapTarget: CGFloat = 44
        static let primaryCTAHeight: CGFloat = 52
    }
}
import SwiftUI

/// Principle 5 — reveal content with an animated mask instead of a plain fade.
struct OnboardingMaskRevealModifier: ViewModifier {
    let revealed: Bool
    let axis: Axis

    func body(content: Content) -> some View {
        content
            .mask {
                if UIAccessibility.isReduceMotionEnabled {
                    Rectangle().opacity(revealed ? 1 : 0)
                } else if axis == .horizontal {
                    Rectangle()
                        .scaleEffect(x: revealed ? 1 : 0.001, y: 1, anchor: .leading)
                } else {
                    Rectangle()
                        .scaleEffect(x: 1, y: revealed ? 1 : 0.001, anchor: .top)
                }
            }
            .animation(AirDayDesign.Motion.preferred(AirDayDesign.Motion.gentle), value: revealed)
    }
}

/// Principle 6 — only the current stage is fully visible; the rest stay subdued.
struct OnboardingStagedFocusModifier: ViewModifier {
    let stage: Int
    let activeStage: Int

    private var isLit: Bool { activeStage >= stage }

    func body(content: Content) -> some View {
        content
            .opacity(isLit ? 1 : 0.28)
            .blur(radius: UIAccessibility.isReduceMotionEnabled ? 0 : (isLit ? 0 : 1.2))
            .animation(
                AirDayDesign.Motion.preferred(AirDayDesign.Motion.gentle)?
                    .delay(Double(stage) * 0.05),
                value: activeStage
            )
    }
}

extension View {
    func onboardingMaskReveal(_ revealed: Bool, axis: Axis = .vertical) -> some View {
        modifier(OnboardingMaskRevealModifier(revealed: revealed, axis: axis))
    }

    func onboardingStagedFocus(stage: Int, activeStage: Int) -> some View {
        modifier(OnboardingStagedFocusModifier(stage: stage, activeStage: activeStage))
    }
}
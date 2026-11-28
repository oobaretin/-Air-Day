import SwiftUI

/// Brief scale + soft glow after a successful action (principle 1).
struct SuccessPulseModifier: ViewModifier {
    @State private var pulse = false
    let trigger: Int

    func body(content: Content) -> some View {
        content
            .scaleEffect(pulse ? 1.04 : 1)
            .shadow(
                color: AirDayDesign.Colors.accent.opacity(pulse ? 0.35 : 0),
                radius: pulse ? 14 : 0
            )
            .animation(AirDayDesign.Motion.preferred(AirDayDesign.Motion.snappy), value: pulse)
            .onChange(of: trigger) { _, _ in
                guard !UIAccessibility.isReduceMotionEnabled else {
                    AirDayHaptics.success()
                    return
                }
                pulse = true
                AirDayHaptics.success()
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(280))
                    pulse = false
                }
            }
    }
}

extension View {
    func successPulse(trigger: Int) -> some View {
        modifier(SuccessPulseModifier(trigger: trigger))
    }
}
import UIKit

enum AirDayHaptics {
  static func success() {
    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
  }

  static func light() {
    UIImpactFeedbackGenerator(style: .light).impactOccurred()
  }

  static func selection() {
    UISelectionFeedbackGenerator().selectionChanged()
  }
}
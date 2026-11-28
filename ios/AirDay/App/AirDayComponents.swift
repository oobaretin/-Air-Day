import SwiftUI

enum AirDayComponents {
    struct MetricCard: View {
        let title: String
        let value: String
        let footnote: String
        var style: Style = .primary

        enum Style {
            case primary
            case secondary
        }

        var body: some View {
            VStack(alignment: .leading, spacing: style == .primary ? 6 : 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(style == .primary ? .title.weight(.bold) : .subheadline.weight(.semibold))
                Text(footnote)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AirDayTheme.Spacing.sm)
            .background(style == .primary ? Color(.secondarySystemBackground) : Color(.tertiarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(title), \(value), \(footnote)")
        }
    }
}
import SwiftUI

struct PlacesPlaceRow: View {
    let location: SavedLocation
    let isSelected: Bool
    let isRefreshing: Bool
    let pulseTrigger: Int
    let pulseActive: Bool

    var body: some View {
        HStack(spacing: AirDayTheme.Spacing.sm) {
            VStack(alignment: .leading, spacing: 4) {
                Text(location.displayName)
                    .font(.body.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if isRefreshing {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityLabel("Updating forecast")
            } else if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(AirDayTheme.accent)
                    .symbolEffect(.bounce, value: isSelected)
                    .contentTransition(.symbolEffect(.replace))
            }
        }
        .padding(.vertical, 6)
        .frame(minHeight: AirDayDesign.Layout.minTapTarget)
        .contentShape(Rectangle())
        .scaleEffect(isSelected ? 1.02 : 1)
        .animation(AirDayDesign.Motion.preferred(AirDayDesign.Motion.snappy), value: isSelected)
        .successPulse(trigger: pulseActive ? pulseTrigger : 0)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(location.displayName), \(subtitle)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var subtitle: String {
        if location.addedByPostalCode {
            return "ZIP area forecast"
        }
        if location.isCurrentDevice {
            return "Your device location"
        }
        return "GPS coordinates"
    }
}
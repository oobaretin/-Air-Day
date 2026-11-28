import SwiftUI
import AirDayCore

struct TodayVerdictHero: View {
    let cache: ForecastCache
    let locationName: String
    let showWhy: () -> Void
  var isPlaceholder: Bool = false

    var body: some View {
        let verdict = cache.verdict
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Image(systemName: AirDayTheme.verdictSymbol(verdict))
                    .font(.title)
                    .foregroundStyle(AirDayTheme.color(for: verdict))
                    .contentTransition(.symbolEffect(.replace))
                Text(verdict.displayTitle)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(AirDayTheme.color(for: verdict))
                    .accessibilityAddTraits(.isHeader)
            }

            Text(subtitle(for: verdict))
                .font(.title3)
                .foregroundStyle(.primary)

            if let primary = cache.reasons.first(where: { $0.severity == verdict }) ?? cache.reasons.first {
                Text(primary.message)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }

            if cache.reasons.count > 1 {
                Button("Why this verdict?", action: showWhy)
                    .font(.subheadline.weight(.semibold))
                    .frame(minHeight: AirDayDesign.Layout.minTapTarget)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AirDayTheme.Spacing.md)
        .background(AirDayTheme.color(for: verdict).opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.cardRadius, style: .continuous))
        .redacted(reason: isPlaceholder ? .placeholder : [])
        .accessibilityLabel("\(locationName), \(verdict.displayTitle), \(subtitle(for: verdict))")
    }

    private func subtitle(for verdict: OutdoorVerdict) -> String {
        switch verdict {
        case .go: return "Good time to be outside"
        case .caution: return "Use your judgment"
        case .stayIn: return "Consider indoor activity"
        }
    }
}
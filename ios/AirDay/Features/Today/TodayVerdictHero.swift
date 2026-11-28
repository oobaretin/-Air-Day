import SwiftUI
import AirDayCore

enum TodayVerdictHeroStyle {
    case compact
    case expanded
}

struct TodayVerdictHero: View {
    let cache: ForecastCache
    let locationName: String
    var style: TodayVerdictHeroStyle = .compact
    var isPlaceholder: Bool = false
    var namespace: Namespace.ID?
    var isMorphSource: Bool = true

    private enum MorphID {
        static let background = "verdict.hero.background"
        static let headline = "verdict.hero.headline"
    }

    var body: some View {
        let verdict = cache.verdict
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.sm) {
            headline(verdict: verdict)
            Text(subtitle(for: verdict))
                .font(style == .compact ? .title3 : .title2)
                .foregroundStyle(.primary)

            if style == .compact {
                if let primary = cache.reasons.first(where: { $0.severity == verdict }) ?? cache.reasons.first {
                    Text(primary.message)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                if !cache.reasons.isEmpty, !isPlaceholder {
                    HStack {
                        Text("Why this verdict?")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.bold))
                    }
                    .foregroundStyle(AirDayTheme.accent)
                    .frame(minHeight: AirDayDesign.Layout.minTapTarget)
                    .accessibilityHidden(true)
                }
            } else {
                Text("For \(locationName)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AirDayTheme.Spacing.md)
        .background { heroBackground(verdict: verdict) }
        .redacted(reason: isPlaceholder ? .placeholder : [])
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary(verdict: verdict))
        .accessibilityHint(cache.reasons.isEmpty ? "" : "Opens detailed verdict factors")
    }

    @ViewBuilder
    private func heroBackground(verdict: OutdoorVerdict) -> some View {
        let shape = RoundedRectangle(cornerRadius: AirDayTheme.cardRadius, style: .continuous)
        let fill = AirDayTheme.color(for: verdict).opacity(0.12)
        if let namespace {
            shape
                .fill(fill)
                .matchedGeometryEffect(id: MorphID.background, in: namespace, isSource: isMorphSource)
        } else {
            shape.fill(fill)
        }
    }

    private func headline(verdict: OutdoorVerdict) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: AirDayTheme.Spacing.sm) {
            Image(systemName: AirDayTheme.verdictSymbol(verdict))
                .font(style == .compact ? .title : .largeTitle)
                .foregroundStyle(AirDayTheme.color(for: verdict))
                .contentTransition(.symbolEffect(.replace))
            Text(verdict.displayTitle)
                .font(.system(size: style == .compact ? 48 : 56, weight: .bold, design: .rounded))
                .foregroundStyle(AirDayTheme.color(for: verdict))
                .accessibilityAddTraits(.isHeader)
        }
        .modifier(VerdictHeadlineMorphModifier(
            namespace: namespace,
            morphID: MorphID.headline,
            isMorphSource: isMorphSource
        ))
    }

    private func subtitle(for verdict: OutdoorVerdict) -> String {
        switch verdict {
        case .go: return "Good time to be outside"
        case .caution: return "Use your judgment"
        case .stayIn: return "Consider indoor activity"
        }
    }

    private func accessibilitySummary(verdict: OutdoorVerdict) -> String {
        "\(locationName), \(verdict.displayTitle), \(subtitle(for: verdict))"
    }
}

private struct VerdictHeadlineMorphModifier: ViewModifier {
    let namespace: Namespace.ID?
    let morphID: String
    let isMorphSource: Bool

    func body(content: Content) -> some View {
        if let namespace {
            content.matchedGeometryEffect(id: morphID, in: namespace, isSource: isMorphSource)
        } else {
            content
        }
    }
}
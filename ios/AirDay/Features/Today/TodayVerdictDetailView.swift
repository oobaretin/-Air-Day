import SwiftUI
import AirDayCore

/// Expanded verdict — same hero element morphed via `matchedGeometryEffect` (not a sheet).
struct TodayVerdictDetailView: View {
    let payload: VerdictDetailPayload
    let namespace: Namespace.ID
    let isMorphSource: Bool

    var body: some View {
        let cache = payload.cache
        let verdict = cache.verdict

        ScrollView {
            VStack(alignment: .leading, spacing: AirDayTheme.Spacing.lg) {
                TodayVerdictHero(
                    cache: cache,
                    locationName: payload.locationName,
                    style: .expanded,
                    namespace: namespace,
                    isMorphSource: isMorphSource
                )

                profileSection

                factorsSection(reasons: cache.reasons)

                Text("These factors reflect your \(payload.profile.displayName.lowercased()) profile and current US AQI + weather.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(AirDayTheme.Spacing.md)
        }
        .background(AirDayDesign.Colors.canvas)
        .navigationTitle(verdict.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Your profile")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(payload.profile.displayName)
                .font(.title3.weight(.semibold))
            Text(payload.profile.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AirDayTheme.Spacing.sm)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
    }

    private func factorsSection(reasons: [VerdictReason]) -> some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.sm) {
            Text("What went into this call")
                .font(.headline)
            if reasons.isEmpty {
                Text("No factor breakdown available for this refresh.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(reasons.enumerated()), id: \.offset) { index, reason in
                    factorRow(reason, index: index)
                }
            }
        }
    }

    private func factorRow(_ reason: VerdictReason, index: Int) -> some View {
        HStack(alignment: .top, spacing: AirDayTheme.Spacing.sm) {
            Image(systemName: icon(for: reason.kind))
                .font(.title3)
                .foregroundStyle(AirDayTheme.color(for: reason.severity))
                .frame(width: 28)
                .contentTransition(.symbolEffect(.replace))
            VStack(alignment: .leading, spacing: 4) {
                Text(reason.severity.displayTitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AirDayTheme.color(for: reason.severity))
                Text(reason.message)
                    .font(.body)
            }
            Spacer(minLength: 0)
        }
        .padding(AirDayTheme.Spacing.sm)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func icon(for kind: VerdictReason.Kind) -> String {
        switch kind {
        case .airQuality: return "aqi.medium"
        case .temperature: return "thermometer.medium"
        case .precipitation: return "cloud.rain"
        case .missingData: return "questionmark.circle"
        }
    }
}
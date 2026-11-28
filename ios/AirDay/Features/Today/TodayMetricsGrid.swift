import SwiftUI
import AirDayCore

struct TodayMetricsGrid: View {
    let snapshot: WeatherSnapshot
    var isPlaceholder: Bool = false

    var body: some View {
        VStack(spacing: AirDayTheme.Spacing.sm) {
            HStack(spacing: AirDayTheme.Spacing.sm) {
                AirDayComponents.MetricCard(
                    title: "Air quality",
                    value: snapshot.usAQI.map(String.init) ?? "—",
                    footnote: snapshot.usAQI.map { "US AQI · \(USAQICategory.label(for: $0))" } ?? "Unavailable"
                )
                AirDayComponents.MetricCard(
                    title: "Temperature",
                    value: tempF,
                    footnote: "Feels current"
                )
            }
            AirDayComponents.MetricCard(
                title: "Precipitation",
                value: AirDayTheme.precipDescription(mmNext3h: snapshot.hourlyPrecipMmNext3h),
                footnote: rainChanceNote,
                style: .secondary
            )
        }
        .redacted(reason: isPlaceholder ? .placeholder : [])
    }

    private var tempF: String {
        guard let c = snapshot.temperatureCelsius else { return "—" }
        return String(format: "%.0f°F", VerdictEngine.celsiusToFahrenheit(c))
    }

    private var rainChanceNote: String {
        guard let chance = snapshot.hourlyPrecipProbabilityMax else { return "Next 3 hours" }
        return "\(chance)% max chance in next 3h"
    }
}
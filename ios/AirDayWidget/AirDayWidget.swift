import WidgetKit
import SwiftUI
import AirDayCore

struct AirDayEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> AirDayEntry {
        AirDayEntry(
            date: .now,
            snapshot: WidgetSnapshot(
                fetchedAt: .now,
                locationName: "Home",
                verdict: .go,
                isPro: true,
                usAQI: 42,
                temperatureFahrenheit: 72,
                precipMmNext3h: 0,
                bestTimeSummary: "Best 7–10 AM"
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (AirDayEntry) -> Void) {
        completion(loadEntry() ?? placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AirDayEntry>) -> Void) {
        let entry = loadEntry() ?? placeholder(in: context)
        let next = Calendar.current.date(byAdding: .minute, value: 45, to: .now)
            ?? .now.addingTimeInterval(WidgetSnapshot.staleInterval)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func loadEntry() -> AirDayEntry? {
        guard let snapshot = WidgetSnapshotStore.loadBestEffort() else { return nil }
        return AirDayEntry(date: snapshot.fetchedAt, snapshot: snapshot)
    }
}

struct AirDayWidgetView: View {
    var entry: AirDayEntry

    private var snap: WidgetSnapshot { entry.snapshot }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(snap.locationName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if !snap.isFresh {
                    Image(systemName: "clock.badge.exclamationmark")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                        .accessibilityLabel("Data may be stale")
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: verdictSymbol(snap.verdict))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(verdictColor(snap.verdict))
                Text(snap.verdict.displayTitle)
                    .font(.title.bold())
                    .foregroundStyle(verdictColor(snap.verdict))
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(snap.locationName), \(snap.verdict.displayTitle)")

            if snap.isPro {
                proMetrics
            } else {
                Text("Open Air Day for full details")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    @ViewBuilder
    private var proMetrics: some View {
        HStack(spacing: 8) {
            if let aqi = snap.displayAQI {
                Text("AQI \(aqi)")
            }
            if let temp = snap.displayTempF {
                Text(String(format: "%.0f°F", temp))
            }
        }
        .font(.caption2)

        if let precip = snap.displayPrecipMm3h, precip >= 0.5 {
            Text(precipLine(mm: precip))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }

        if let best = snap.displayBestTime {
            Text(best)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
    }

    private func verdictColor(_ verdict: OutdoorVerdict) -> Color {
        switch verdict {
        case .go:
            return Color(red: AirDayWidgetPalette.goRed, green: AirDayWidgetPalette.goGreen, blue: AirDayWidgetPalette.goBlue)
        case .caution:
            return .orange
        case .stayIn:
            return Color(
                red: AirDayWidgetPalette.stayInRed,
                green: AirDayWidgetPalette.stayInGreen,
                blue: AirDayWidgetPalette.stayInBlue
            )
        }
    }

    private func verdictSymbol(_ verdict: OutdoorVerdict) -> String {
        switch verdict {
        case .go: return "figure.run"
        case .caution: return "exclamationmark.triangle.fill"
        case .stayIn: return "house.fill"
        }
    }

    private func precipLine(mm: Double) -> String {
        let inches = mm / 25.4
        if inches < 0.1 { return "Drizzle possible" }
        return String(format: "~%.2f in rain (3h)", inches)
    }
}

@main
struct AirDayWidgetBundle: WidgetBundle {
    var body: some Widget {
        AirDayWidget()
    }
}

struct AirDayWidget: Widget {
    let kind = WidgetSnapshot.widgetKind

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            AirDayWidgetView(entry: entry)
        }
        .configurationDisplayName("Air Day")
        .description("Today’s outdoor verdict. Pro shows AQI, temperature, precip, and best window.")
        .supportedFamilies([.accessoryRectangular, .systemSmall])
    }
}
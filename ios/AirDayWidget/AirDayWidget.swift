import WidgetKit
import SwiftUI
import AirDayCore

struct AirDayEntry: TimelineEntry {
    let date: Date
    let locationName: String
    let verdict: OutdoorVerdict
    let aqi: Int?
    let tempF: Double?
    let precip3h: Double
    let isPro: Bool
    let bestTimeSummary: String?
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> AirDayEntry {
        AirDayEntry(
            date: .now,
            locationName: "Home",
            verdict: .go,
            aqi: 42,
            tempF: 72,
            precip3h: 0,
            isPro: true,
            bestTimeSummary: "Best 7–10 AM"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (AirDayEntry) -> Void) {
        completion(loadEntry() ?? placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AirDayEntry>) -> Void) {
        let entry = loadEntry() ?? placeholder(in: context)
        let next = Calendar.current.date(byAdding: .minute, value: 45, to: .now) ?? .now.addingTimeInterval(2700)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func loadEntry() -> AirDayEntry? {
        guard let defaults = UserDefaults(suiteName: AirDayAppGroup.identifier) else { return nil }
        let verdictRaw = defaults.string(forKey: "widgetVerdict") ?? OutdoorVerdict.caution.rawValue
        let verdict = OutdoorVerdict(rawValue: verdictRaw) ?? .caution
        let name = defaults.string(forKey: "widgetLocationName") ?? "Air Day"
        let isPro = defaults.bool(forKey: "widgetIsPro")
        let aqiStored = defaults.integer(forKey: "widgetAQI")
        let aqi = isPro && aqiStored >= 0 ? aqiStored : nil
        let temp = isPro ? defaults.object(forKey: "widgetTempF") as? Double : nil
        let precip = isPro ? defaults.double(forKey: "widgetPrecip3h") : 0
        let bestTime = isPro ? defaults.string(forKey: "widgetBestTime") : nil
        let updated = defaults.double(forKey: "widgetUpdatedAt")
        let date = updated > 0 ? Date(timeIntervalSince1970: updated) : .now
        return AirDayEntry(
            date: date,
            locationName: name,
            verdict: verdict,
            aqi: aqi,
            tempF: temp,
            precip3h: precip,
            isPro: isPro,
            bestTimeSummary: bestTime
        )
    }
}

struct AirDayWidgetView: View {
    var entry: AirDayEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.locationName)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(entry.verdict.displayTitle)
                .font(.title.bold())
                .foregroundStyle(widgetColor(entry.verdict))
                .accessibilityLabel("Today, \(entry.verdict.displayTitle)")
            if entry.isPro {
                HStack {
                    if let aqi = entry.aqi {
                        Text("AQI \(aqi)")
                    }
                    if let temp = entry.tempF {
                        Text(String(format: "%.0f°F", temp))
                    }
                }
                .font(.caption2)
                if let best = entry.bestTimeSummary {
                    Text(best)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            } else {
                Text("Open Air Day for full details")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private func widgetColor(_ verdict: OutdoorVerdict) -> Color {
        switch verdict {
        case .go: return Color(red: 0.12, green: 0.55, blue: 0.48)
        case .caution: return .orange
        case .stayIn: return Color(red: 0.85, green: 0.25, blue: 0.28)
        }
    }
}

@main
struct AirDayWidgetBundle: WidgetBundle {
    var body: some Widget {
        AirDayWidget()
    }
}

struct AirDayWidget: Widget {
    let kind = "AirDayWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            AirDayWidgetView(entry: entry)
        }
        .configurationDisplayName("Air Day")
        .description("Today’s outdoor verdict. Pro shows AQI, temperature, and best window.")
        .supportedFamilies([.accessoryRectangular, .systemSmall])
    }
}
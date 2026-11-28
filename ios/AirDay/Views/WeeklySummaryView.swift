import SwiftUI
import AirDayCore

struct WeeklySummaryView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        if appState.isPro {
            proContent
        } else {
            ContentUnavailableView {
                Label("Weekly summary", systemImage: "calendar")
            } description: {
                Text("See how many Go, Caution, and Stay in days you logged this week.")
            } actions: {
                Text("Available with Air Day Pro.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var proContent: some View {
        let totals: (go: Int, caution: Int, stayIn: Int)
        if let location = appState.activeLocation {
            totals = VerdictHistoryStore.weekTotals(for: location.id)
        } else {
            totals = (0, 0, 0)
        }

        return List {
            Section("Last 7 days") {
                summaryRow("Go", count: totals.go, color: AirDayTheme.go)
                summaryRow("Caution", count: totals.caution, color: AirDayTheme.caution)
                summaryRow("Stay in", count: totals.stayIn, color: AirDayTheme.stayIn)
            }

            if let location = appState.activeLocation {
                Section {
                    let entries = VerdictHistoryStore.recentEntries(for: location.id)
                    if entries.isEmpty {
                        Text("Pull to refresh on Today to log daily verdicts.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(entries) { entry in
                            HStack {
                                Text(entry.dayKey)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(entry.verdict.displayTitle)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AirDayTheme.color(for: entry.verdict))
                            }
                        }
                    }
                } header: {
                    Text("Recent days")
                } footer: {
                    Text("One snapshot per day per place, updated when you refresh on Today.")
                }
            }
        }
        .navigationTitle("This week")
    }

    private func summaryRow(_ title: String, count: Int, color: Color) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text("\(count)")
                .font(.title3.weight(.bold))
                .foregroundStyle(color)
        }
    }
}
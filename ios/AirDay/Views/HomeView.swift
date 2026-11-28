import SwiftUI
import AirDayCore

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showPlacePicker = false
    @State private var showWhySheet = false
    @State private var showSensitivitySheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
                    if let error = appState.lastRefreshError, !appState.isLoadingForecast {
                        errorBanner(error)
                    }

                    locationHeader

                    if appState.isLoadingForecast, appState.forecastCache == nil {
                        loadingPlaceholder
                    } else if let cache = appState.forecastCache, let location = appState.activeLocation {
                        VerdictHeroView(
                            cache: cache,
                            locationName: location.displayName,
                            showWhy: { showWhySheet = true }
                        )
                        if let best = cache.bestTime {
                            bestTimeCard(best.summary, verdict: best.window.verdict)
                        }
                        MetricsGrid(snapshot: cache.snapshot)
                        footerMeta(cache: cache)
                    } else {
                        ContentUnavailableView(
                            "No forecast yet",
                            systemImage: "cloud.sun",
                            description: Text(descriptionText)
                        )
                    }

                    dataDisclaimer
                }
                .padding(AirDayTheme.Spacing.md)
            }
            .refreshable {
                await appState.refreshForecast(force: true)
            }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showPlacePicker) {
                PlacePickerSheet()
            }
            .sheet(isPresented: $showWhySheet) {
                if let cache = appState.forecastCache {
                    VerdictWhySheet(verdict: cache.verdict, reasons: cache.reasons, profile: appState.sensitivity)
                }
            }
            .sheet(isPresented: $showSensitivitySheet) {
                SensitivityPickerSheet {
                    Task { await appState.refreshForecast(force: true) }
                }
            }
            .task {
                await appState.refreshForecast()
            }
        }
    }

    private var locationHeader: some View {
        HStack {
            Button {
                showPlacePicker = true
            } label: {
                Label(appState.activeLocation?.displayName ?? "Choose a place", systemImage: "location.fill")
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
            }
            .buttonStyle(.plain)
            .foregroundStyle(AirDayTheme.accent)

            Spacer()

            Button {
                showSensitivitySheet = true
            } label: {
                Text(appState.sensitivity.displayName)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Sensitivity profile, \(appState.sensitivity.displayName)")
            .accessibilityHint("Opens profile picker")
        }
    }

    private func bestTimeCard(_ summary: String, verdict: OutdoorVerdict) -> some View {
        HStack(spacing: AirDayTheme.Spacing.sm) {
            Image(systemName: "clock.fill")
                .foregroundStyle(AirDayTheme.color(for: verdict))
            VStack(alignment: .leading, spacing: 4) {
                Text("Best time to head out")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(summary)
                    .font(.subheadline.weight(.semibold))
            }
            Spacer()
        }
        .padding(AirDayTheme.Spacing.sm)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: AirDayTheme.Spacing.sm) {
            Image(systemName: "wifi.exclamationmark")
            Text(message)
                .font(.subheadline)
            Spacer()
            Button("Retry") {
                Task { await appState.refreshForecast(force: true) }
            }
            .font(.subheadline.weight(.semibold))
        }
        .padding(AirDayTheme.Spacing.sm)
        .background(AirDayTheme.caution.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
    }

    private var loadingPlaceholder: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
            ProgressView()
            RoundedRectangle(cornerRadius: AirDayTheme.cardRadius, style: .continuous)
                .fill(Color(.secondarySystemBackground))
                .frame(height: 160)
            RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous)
                .fill(Color(.secondarySystemBackground))
                .frame(height: 100)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func footerMeta(cache: ForecastCache) -> some View {
        let fresh = cache.isFresh(for: cache.locationID)
        return Text(
            fresh
            ? "Updated \(cache.fetchedAt.formatted(date: .omitted, time: .shortened))"
            : "Updated \(cache.fetchedAt.formatted(date: .omitted, time: .shortened)) · May be outdated — pull to refresh"
        )
        .font(.footnote)
        .foregroundStyle(fresh ? .secondary : AirDayTheme.caution)
    }

    private var dataDisclaimer: some View {
        Text("Open-Meteo weather and US AQI. Informational only—not medical advice.")
            .font(.caption2)
            .foregroundStyle(.tertiary)
    }

    private var descriptionText: String {
        if appState.activeLocation == nil {
            return "Add a saved place on the Places tab, or finish onboarding."
        }
        return "Pull to refresh to load today’s verdict."
    }
}

struct VerdictHeroView: View {
    let cache: ForecastCache
    let locationName: String
    let showWhy: () -> Void

    var body: some View {
        let verdict = cache.verdict
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Image(systemName: AirDayTheme.verdictSymbol(verdict))
                    .font(.title)
                    .foregroundStyle(AirDayTheme.color(for: verdict))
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
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AirDayTheme.Spacing.md)
        .background(AirDayTheme.color(for: verdict).opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.cardRadius, style: .continuous))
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

struct MetricsGrid: View {
    let snapshot: WeatherSnapshot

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

struct PlacePickerSheet: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(appState.savedLocations) { location in
                Button {
                    appState.selectLocation(location.id)
                    Task {
                        await appState.refreshForecast(force: true)
                        dismiss()
                    }
                } label: {
                    HStack {
                        Text(location.displayName)
                        Spacer()
                        if appState.selectedLocationID == location.id {
                            Image(systemName: "checkmark")
                                .foregroundStyle(AirDayTheme.accent)
                        }
                    }
                }
            }
            .navigationTitle("Your places")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Manage") {
                        dismiss()
                        appState.mainTab = .places
                    }
                }
            }
        }
    }
}

struct VerdictWhySheet: View {
    let verdict: OutdoorVerdict
    let reasons: [VerdictReason]
    let profile: SensitivityProfile
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Profile: \(profile.displayName)")
                    Text(profile.subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Factors") {
                    ForEach(reasons.indices, id: \.self) { index in
                        let reason = reasons[index]
                        Label(reason.message, systemImage: icon(for: reason.kind))
                    }
                }
            }
            .navigationTitle(verdict.displayTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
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
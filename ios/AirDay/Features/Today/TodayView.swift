import SwiftUI
import AirDayCore

struct TodayView: View {
    @Environment(TodayViewModel.self) private var viewModel
    @EnvironmentObject private var appState: AppState

    @State private var showPlacePicker = false
    @State private var showWhySheet = false
    @State private var showSensitivitySheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
                    if let error = viewModel.errorMessage {
                        errorBanner(error)
                    }

                    locationHeader

                    todayContent
                    dataDisclaimer
                }
                .padding(AirDayTheme.Spacing.md)
            }
            .refreshable {
                await viewModel.refresh(force: true)
            }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showPlacePicker) {
                TodayPlacePickerSheet()
            }
            .sheet(isPresented: $showWhySheet) {
                if case .ready(let cache, _, _) = viewModel.loadState {
                    TodayVerdictWhySheet(
                        verdict: cache.verdict,
                        reasons: cache.reasons,
                        profile: viewModel.sensitivity
                    )
                }
            }
            .sheet(isPresented: $showSensitivitySheet) {
                SensitivityPickerSheet {
                    Task { await viewModel.refresh(force: true) }
                }
            }
            .task {
                await viewModel.refreshIfNeeded()
            }
        }
    }

    @ViewBuilder
    private var todayContent: some View {
        switch viewModel.loadState {
        case .noPlace:
            ContentUnavailableView(
                "No place yet",
                systemImage: "mappin.and.ellipse",
                description: Text("Add a saved place on the Places tab, or finish onboarding.")
            )
        case .loading:
            loadingSkeleton
        case .ready(let cache, let location, let isRefreshing):
            TodayVerdictHero(
                cache: cache,
                locationName: location.displayName,
                showWhy: { showWhySheet = true }
            )
            .successPulse(trigger: viewModel.refreshSuccessTick)
            if let best = cache.bestTime {
                bestTimeCard(best.summary, verdict: best.window.verdict)
            }
            TodayMetricsGrid(snapshot: cache.snapshot)
                .opacity(isRefreshing ? 0.65 : 1)
                .animation(AirDayDesign.Motion.preferred(AirDayDesign.Motion.gentle), value: isRefreshing)
            footerMeta(cache: cache)
        case .emptyWaiting:
            ContentUnavailableView(
                "No forecast yet",
                systemImage: "cloud.sun",
                description: Text("Pull to refresh to load today’s verdict.")
            )
        }
    }

    private var locationHeader: some View {
        HStack {
            Button {
                showPlacePicker = true
            } label: {
                Label(viewModel.placeButtonTitle, systemImage: "location.fill")
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
            }
            .buttonStyle(.plain)
            .foregroundStyle(AirDayTheme.accent)
            .frame(minHeight: AirDayDesign.Layout.minTapTarget, alignment: .leading)

            Spacer()

            Button {
                showSensitivitySheet = true
            } label: {
                Text(viewModel.sensitivity.displayName)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Sensitivity profile, \(viewModel.sensitivity.displayName)")
            .accessibilityHint("Opens profile picker")
        }
    }

    private func bestTimeCard(_ summary: String, verdict: OutdoorVerdict) -> some View {
        HStack(spacing: AirDayTheme.Spacing.sm) {
            Image(systemName: "clock.fill")
                .foregroundStyle(AirDayTheme.color(for: verdict))
                .contentTransition(.symbolEffect(.replace))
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
                Task { await viewModel.refresh(force: true) }
            }
            .font(.subheadline.weight(.semibold))
            .frame(minWidth: AirDayDesign.Layout.minTapTarget, minHeight: AirDayDesign.Layout.minTapTarget)
        }
        .padding(AirDayTheme.Spacing.sm)
        .background(AirDayTheme.caution.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
    }

    private var loadingSkeleton: some View {
        let placeholder = placeholderCache
        return VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
            ProgressView()
                .accessibilityLabel("Loading forecast")
            TodayVerdictHero(
                cache: placeholder,
                locationName: viewModel.placeButtonTitle,
                showWhy: {},
                isPlaceholder: true
            )
            TodayMetricsGrid(snapshot: placeholder.snapshot, isPlaceholder: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .phaseAnimator([0, 1]) { content, phase in
            content.opacity(phase == 0 ? 0.92 : 1)
        } animation: { _ in
            AirDayDesign.Motion.preferred(.easeInOut(duration: 0.9)) ?? .default
        }
    }

    private var placeholderCache: ForecastCache {
        let snap = WeatherSnapshot(
            temperatureCelsius: 22,
            usAQI: 42,
            hourlyPrecipMmNext3h: 0,
            hourlyPrecipProbabilityMax: 10
        )
        return ForecastCache(
            locationID: UUID(),
            fetchedAt: Date(),
            snapshot: snap,
            verdict: .go,
            reasons: [],
            bestTime: nil
        )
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
}
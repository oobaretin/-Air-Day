import CoreLocation
import SwiftUI
import UserNotifications
import AirDayCore

struct OnboardingView: View {
    @EnvironmentObject private var appState: AppState
    @State private var page = 0
    @State private var enableNotifications = false
    @State private var isSettingUp = false
    @State private var setupError: String?

    var body: some View {
        VStack(spacing: AirDayTheme.Spacing.lg) {
            TabView(selection: $page) {
                welcomePage.tag(0)
                profilePage.tag(1)
                locationPage.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            Button {
                if page < 2 {
                    page += 1
                } else {
                    Task { await finishOnboarding() }
                }
            } label: {
                if isSettingUp {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text(page < 2 ? "Continue" : "Get started")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(AirDayTheme.accent)
            .disabled(isSettingUp)
            .padding(.horizontal, AirDayTheme.Spacing.lg)
            .padding(.bottom, AirDayTheme.Spacing.lg)
        }
    }

    private var welcomePage: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
            onboardingLogo(size: 88)
            Text("Know before you go")
                .font(.largeTitle.bold())
            Text("One screen tells you if today is a good time to run, walk, or play outside—using weather and US air quality near you.")
                .foregroundStyle(.secondary)

            samplePreview
            Spacer()
        }
        .padding(AirDayTheme.Spacing.lg)
    }

    private func onboardingLogo(size: CGFloat) -> some View {
        Image("AirDayLogo")
            .resizable()
            .aspectRatio(1, contentMode: .fit)
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
            .accessibilityLabel("Air Day")
    }

    private var samplePreview: some View {
        HStack {
            Image(systemName: "figure.run")
                .font(.title)
                .foregroundStyle(AirDayTheme.go)
            VStack(alignment: .leading, spacing: 4) {
                Text("Go")
                    .font(.title.bold())
                    .foregroundStyle(AirDayTheme.go)
                Text("Example for a clear morning")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(AirDayTheme.Spacing.md)
        .background(AirDayTheme.go.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.cardRadius, style: .continuous))
    }

    private var profilePage: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
            onboardingLogo(size: 56)
            Text("Who are you planning for?")
                .font(.largeTitle.bold())
            Text("We’ll tune air-quality and weather thresholds to match.")
                .foregroundStyle(.secondary)

            ForEach(SensitivityProfile.allCases) { profile in
                Button {
                    appState.setSensitivity(profile)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(profile.displayName)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(profile.subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if appState.sensitivity == profile {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(AirDayTheme.accent)
                        }
                    }
                    .padding(AirDayTheme.Spacing.sm)
                    .background(
                        appState.sensitivity == profile
                            ? AirDayTheme.accent.opacity(0.12)
                            : Color(.secondarySystemBackground)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(AirDayTheme.Spacing.lg)
    }

    private var locationPage: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
            onboardingLogo(size: 56)
            Text("Your location")
                .font(.largeTitle.bold())
            Text("We only use coordinates to fetch Open-Meteo data. You can add saved places later.")
                .foregroundStyle(.secondary)

            Toggle("Remind me about big air-quality changes", isOn: $enableNotifications)
                .tint(AirDayTheme.accent)

            if let setupError {
                Text(setupError)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            #if DEBUG
            Button("Use demo location (Austin)") {
                Task {
                    isSettingUp = true
                    setupError = nil
                    defer { isSettingUp = false }
                    do {
                        try await appState.finishOnboardingWithDemoLocation(notifications: enableNotifications)
                    } catch {
                        setupError = error.localizedDescription
                    }
                }
            }
            .font(.footnote)
            #endif

            Spacer()
        }
        .padding(AirDayTheme.Spacing.lg)
    }

    private func finishOnboarding() async {
        isSettingUp = true
        setupError = nil
        defer { isSettingUp = false }

        appState.locationService.requestWhenInUse()

        if enableNotifications {
            let center = UNUserNotificationCenter.current()
            let granted = try? await center.requestAuthorization(options: [.alert, .sound])
            if granted == false {
                setupError = "Notifications were not enabled. You can turn them on later in Settings."
            }
        }

        do {
            let location: CLLocation
            do {
                location = try await appState.locationService.requestLocation()
            } catch {
                #if targetEnvironment(simulator)
                location = LocationService.simulatorFallback
                #else
                throw error
                #endif
            }
            let name = await appState.locationService.reverseGeocode(location)
            let saved = SavedLocation.from(location.coordinate, name: name, isCurrent: true)
            try appState.addLocation(saved)
            appState.selectLocation(saved.id)
            appState.completeOnboarding(notifications: enableNotifications)
            await appState.refreshForecast(force: true)
        } catch {
            setupError = "We need location access to show your local air and weather. Enable location in Settings and try again."
        }
    }
}
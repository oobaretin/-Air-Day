import SwiftData
import SwiftUI

@main
struct AirDayApp: App {
    @StateObject private var appState: AppState

    init() {
        _appState = StateObject(
            wrappedValue: AppState(modelContainer: AirDayModelContainer.shared)
        )
    }

    var body: some Scene {
        WindowGroup {
            AppEnvironmentRoot(appState: appState)
        }
        .modelContainer(AirDayModelContainer.shared)
    }
}

/// Wires `AppState` and feature view models into the SwiftUI environment.
private struct AppEnvironmentRoot: View {
    @ObservedObject var appState: AppState
    @State private var todayViewModel: TodayViewModel
    @State private var placesViewModel: PlacesViewModel
    @State private var onboardingViewModel: OnboardingViewModel
    @State private var settingsViewModel: SettingsViewModel
    @State private var paywallViewModel: PaywallViewModel

    init(appState: AppState) {
        self.appState = appState
        _todayViewModel = State(initialValue: TodayViewModel(appState: appState))
        _placesViewModel = State(initialValue: PlacesViewModel(appState: appState))
        _onboardingViewModel = State(initialValue: OnboardingViewModel(appState: appState))
        _settingsViewModel = State(initialValue: SettingsViewModel(appState: appState))
        _paywallViewModel = State(initialValue: PaywallViewModel(appState: appState))
    }

    var body: some View {
        RootView()
            .environmentObject(appState)
            .environment(todayViewModel)
            .environment(placesViewModel)
            .environment(onboardingViewModel)
            .environment(settingsViewModel)
            .environment(paywallViewModel)
            .tint(AirDayTheme.accent)
            .task(priority: .utility) {
                await appState.subscriptionStore.refreshEntitlements()
                await appState.subscriptionStore.loadProducts()
            }
    }
}
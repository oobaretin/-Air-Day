import SwiftUI

@main
struct AirDayApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            AppEnvironmentRoot(appState: appState)
        }
    }
}

/// Wires `AppState` and feature view models into the SwiftUI environment.
private struct AppEnvironmentRoot: View {
    @ObservedObject var appState: AppState
    @State private var todayViewModel: TodayViewModel
    @State private var placesViewModel: PlacesViewModel
    @State private var onboardingViewModel: OnboardingViewModel

    init(appState: AppState) {
        self.appState = appState
        _todayViewModel = State(initialValue: TodayViewModel(appState: appState))
        _placesViewModel = State(initialValue: PlacesViewModel(appState: appState))
        _onboardingViewModel = State(initialValue: OnboardingViewModel(appState: appState))
    }

    var body: some View {
        RootView()
            .environmentObject(appState)
            .environment(todayViewModel)
            .environment(placesViewModel)
            .environment(onboardingViewModel)
            .tint(AirDayTheme.accent)
            .task(priority: .utility) {
                await appState.subscriptionStore.refreshEntitlements()
                await appState.subscriptionStore.loadProducts()
            }
    }
}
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

    init(appState: AppState) {
        self.appState = appState
        _todayViewModel = State(initialValue: TodayViewModel(appState: appState))
    }

    var body: some View {
        RootView()
            .environmentObject(appState)
            .environment(todayViewModel)
            .tint(AirDayTheme.accent)
            .task(priority: .utility) {
                await appState.subscriptionStore.refreshEntitlements()
                await appState.subscriptionStore.loadProducts()
            }
    }
}
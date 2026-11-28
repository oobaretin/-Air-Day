import SwiftUI

@main
struct AirDayApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .task(priority: .utility) {
                    // Don’t block first frame; StoreKit can be slow in Simulator.
                    await appState.subscriptionStore.refreshEntitlements()
                    await appState.subscriptionStore.loadProducts()
                }
        }
    }
}
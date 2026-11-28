import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Group {
            if appState.onboardingComplete {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .onAppear {
            if appState.onboardingComplete && appState.savedLocations.isEmpty {
                appState.resetOnboarding()
            }
        }
    }
}
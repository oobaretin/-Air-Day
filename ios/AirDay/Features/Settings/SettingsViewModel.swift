import Combine
import Foundation
import Observation
import AirDayCore

@MainActor
@Observable
final class SettingsViewModel {
    private(set) var isPro = false
    private(set) var sensitivity: SensitivityProfile = .runner
    private(set) var notificationsEnabled = false
    private(set) var savedPlaceCount = 0

    private let appState: AppState
    private var cancellables = Set<AnyCancellable>()

    init(appState: AppState) {
        self.appState = appState
        appState.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.syncFromAppState() }
            .store(in: &cancellables)
        syncFromAppState()
    }

    func syncFromAppState() {
        isPro = appState.isPro
        sensitivity = appState.sensitivity
        notificationsEnabled = appState.notificationsEnabled
        savedPlaceCount = appState.savedLocations.count
    }

    /// Primary destination label for this plan tier.
    var primaryActionTitle: String {
        isPro ? "Customize alert rules" : "Upgrade to Pro"
    }

    var planSubtitle: String {
        isPro ? "Alerts, weekly summary, and up to 5 places." : "One place and Today forecast."
    }

    func setSensitivity(_ profile: SensitivityProfile) {
        appState.setSensitivity(profile)
        syncFromAppState()
        AirDayHaptics.selection()
        Task { await appState.refreshForecast(force: true) }
    }

    #if DEBUG
    func resetOnboarding() {
        appState.resetOnboarding()
    }
    #endif
}
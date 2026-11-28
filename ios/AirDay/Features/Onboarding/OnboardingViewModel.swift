import Combine
import CoreLocation
import Foundation
import UIKit
import Observation
import UserNotifications
import AirDayCore

@MainActor
@Observable
final class OnboardingViewModel {
    var page = 0
    var revealStage = 0
    var enableNotifications = false
    var isSettingUp = false
    var setupError: String?
    var finishSuccessTick = 0

    private(set) var selectedProfile: SensitivityProfile = .runner

    private let appState: AppState
    private var cancellables = Set<AnyCancellable>()

    init(appState: AppState) {
        self.appState = appState
        selectedProfile = appState.sensitivity
        appState.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                guard let self else { return }
                selectedProfile = self.appState.sensitivity
            }
            .store(in: &cancellables)
    }

    var primaryCTATitle: String {
        page < 2 ? "Continue" : "Get started"
    }

    var maxRevealStage: Int {
        switch page {
        case 0: return 3
        case 1: return 3 + SensitivityProfile.allCases.count
        case 2: return 3
        default: return 0
        }
    }

    func setProfile(_ profile: SensitivityProfile) {
        appState.setSensitivity(profile)
        selectedProfile = profile
        AirDayHaptics.selection()
    }

    func onPageChanged() {
        revealStage = UIAccessibility.isReduceMotionEnabled ? maxRevealStage : -1
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        Task { await runRevealSequence() }
    }

    func onAppear() {
        onPageChanged()
    }

    func advancePage() {
        guard page < 2 else { return }
        page += 1
        onPageChanged()
        AirDayHaptics.light()
    }

    private func runRevealSequence() async {
        revealStage = -1
        for stage in 0...maxRevealStage {
            try? await Task.sleep(for: .milliseconds(UInt64(110 + stage * 40)))
            revealStage = stage
        }
    }

    func finishOnboarding() async {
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
            finishSuccessTick += 1
            AirDayHaptics.success()
        } catch {
            setupError = "We need location access to show your local air and weather. Enable location in Settings and try again."
        }
    }

    #if DEBUG
    func finishWithDemoLocation() async {
        isSettingUp = true
        setupError = nil
        defer { isSettingUp = false }
        do {
            try await appState.finishOnboardingWithDemoLocation(notifications: enableNotifications)
            finishSuccessTick += 1
            AirDayHaptics.success()
        } catch {
            setupError = error.localizedDescription
        }
    }
    #endif
}
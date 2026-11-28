import Combine
import Foundation
import Observation
import AirDayCore

@MainActor
@Observable
final class TodayViewModel {
    private(set) var loadState: TodayLoadState = .noPlace
    private(set) var errorMessage: String?
    private(set) var sensitivity: SensitivityProfile = .runner
    private(set) var refreshSuccessTick = 0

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

    var placeButtonTitle: String {
        appState.activeLocation?.displayName ?? "Choose a place"
    }

    func syncFromAppState() {
        sensitivity = appState.sensitivity
        if appState.lastRefreshError != nil, !appState.isLoadingForecast {
            errorMessage = appState.lastRefreshError
        } else {
            errorMessage = nil
        }

        guard let location = appState.activeLocation else {
            loadState = .noPlace
            return
        }

        if appState.isLoadingForecast, appState.forecastCache == nil {
            loadState = .loading
            return
        }

        if let cache = appState.forecastCache {
            loadState = .ready(
                forecast: cache,
                location: location,
                isRefreshing: appState.isLoadingForecast
            )
            return
        }

        loadState = .emptyWaiting(location: location)
    }

    func refreshIfNeeded() async {
        await appState.refreshForecast(force: false)
        syncFromAppState()
    }

    func refresh(force: Bool) async {
        let hadError = errorMessage != nil
        await appState.refreshForecast(force: force)
        syncFromAppState()
        if hadError, errorMessage == nil {
            refreshSuccessTick += 1
        }
    }
}
import Combine
import Foundation
import Observation

@MainActor
@Observable
final class PlacesViewModel {
    private(set) var savedLocations: [SavedLocation] = []
    private(set) var selectedLocationID: UUID?
    private(set) var locationLimit: Int = 1
    private(set) var isPro: Bool = false
    private(set) var addError: String?
    private(set) var isAdding = false
    /// Row shows in-flight refresh after optimistic selection.
    private(set) var refreshingLocationID: UUID?
    private(set) var saveSuccessTick = 0
    private(set) var lastSavedPlaceID: UUID?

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

    var savedCountLabel: String {
        "Saved places (\(savedLocations.count)/\(locationLimit))"
    }

    var canAddMore: Bool {
        savedLocations.count < locationLimit
    }

    func syncFromAppState() {
        savedLocations = appState.savedLocations
        selectedLocationID = appState.selectedLocationID ?? savedLocations.first?.id
        locationLimit = appState.locationLimit
        isPro = appState.isPro
    }

    /// Optimistic: selection + checkmark update immediately; forecast refreshes in the background.
    func selectPlace(_ id: UUID, switchToToday: Bool) {
        appState.selectLocation(id)
        syncFromAppState()
        refreshingLocationID = id
        AirDayHaptics.selection()
        Task {
            await appState.refreshForecast(force: true)
            if refreshingLocationID == id {
                refreshingLocationID = nil
                syncFromAppState()
            }
            if switchToToday {
                appState.mainTab = .today
            }
        }
    }

    func remove(_ location: SavedLocation) {
        appState.removeLocation(location)
        syncFromAppState()
        AirDayHaptics.light()
    }

    func addCurrentLocation(switchToToday: Bool) async {
        guard !isAdding else { return }
        addError = nil
        isAdding = true
        defer { isAdding = false }
        do {
            let location = try await appState.locationService.requestLocation()
            let name = await appState.locationService.reverseGeocode(location)
            let saved = SavedLocation.from(location.coordinate, name: name, isCurrent: false)
            try appState.addLocation(saved)
            appState.selectLocation(saved.id)
            syncFromAppState()
            lastSavedPlaceID = saved.id
            saveSuccessTick += 1
            AirDayHaptics.success()
            refreshingLocationID = saved.id
            Task {
                await appState.refreshForecast(force: true)
                refreshingLocationID = nil
                syncFromAppState()
            }
            if switchToToday {
                appState.mainTab = .today
            }
        } catch let error as LocationError {
            addError = error.localizedDescription
        } catch {
            addError = error.localizedDescription
        }
    }

    func addZIP(_ zip: String) async throws {
        guard !isAdding else { return }
        addError = nil
        isAdding = true
        defer { isAdding = false }
        do {
            let (location, label) = try await appState.locationService.geocodeUSPostalCode(zip)
            let saved = SavedLocation.from(
                location.coordinate,
                name: label.displayName,
                isCurrent: false,
                addedByPostalCode: true
            )
            try appState.addLocation(saved)
            appState.selectLocation(saved.id)
            syncFromAppState()
            lastSavedPlaceID = saved.id
            saveSuccessTick += 1
            AirDayHaptics.success()
            refreshingLocationID = saved.id
            Task {
                await appState.refreshForecast(force: true)
                refreshingLocationID = nil
                syncFromAppState()
            }
        } catch let error as LocationError {
            addError = error.localizedDescription
            throw error
        } catch let error as LocationGeocodeError {
            addError = error.localizedDescription
            throw error
        } catch {
            addError = error.localizedDescription
            throw error
        }
    }
}
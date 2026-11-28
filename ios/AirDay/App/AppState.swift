import CoreLocation
import Foundation
import SwiftData
import SwiftUI
import AirDayCore

enum MainTab: Hashable {
    case today
    case places
    case settings
}

@MainActor
final class AppState: ObservableObject {
    @Published var mainTab: MainTab = .today
    @Published var isLoadingForecast = false
    @Published var onboardingComplete: Bool
    @Published var sensitivity: SensitivityProfile
    @Published var notificationsEnabled: Bool
    @Published var savedLocations: [SavedLocation]
    @Published var alertRules: [AlertRule]
    @Published var selectedLocationID: UUID?
    @Published var forecastCache: ForecastCache?
    @Published var lastRefreshError: String?

    let locationService = LocationService()
    let openMeteoClient = OpenMeteoClient()
    let subscriptionStore = SubscriptionStore()
    let preferences = UserPreferencesStore.shared

    private let placeRepository: PlaceRepository
    private let historyRepository: VerdictHistoryRepository
    private let alertRuleRepository: AlertRuleRepository

    init(modelContainer: ModelContainer) {
        let context = modelContainer.mainContext
        PersistenceBootstrap.migrateIfNeeded(context: context, preferences: UserPreferencesStore.shared)

        let places = SwiftDataPlaceRepository(context: context)
        let history = SwiftDataVerdictHistoryRepository(context: context)
        let rules = SwiftDataAlertRuleRepository(context: context)
        placeRepository = places
        historyRepository = history
        alertRuleRepository = rules
        VerdictHistoryStore.configure(history)

        onboardingComplete = preferences.onboardingComplete
        sensitivity = preferences.sensitivity
        notificationsEnabled = preferences.notificationsEnabled
        savedLocations = (try? places.fetchAll()) ?? []
        alertRules = Self.loadOrSeedAlertRules(repository: rules)
        selectedLocationID = preferences.selectedLocationID ?? savedLocations.first?.id
        forecastCache = preferences.loadForecastCache()
    }

    var isPro: Bool { subscriptionStore.isProUnlocked }

    var locationLimit: Int { isPro ? 5 : 1 }

    var activeLocation: SavedLocation? {
        if let id = selectedLocationID, let loc = savedLocations.first(where: { $0.id == id }) {
            return loc
        }
        return savedLocations.first
    }

    func completeOnboarding(notifications: Bool) {
        notificationsEnabled = notifications
        preferences.notificationsEnabled = notifications
        onboardingComplete = true
        preferences.onboardingComplete = true
    }

    func resetOnboarding() {
        onboardingComplete = false
        preferences.onboardingComplete = false
        try? placeRepository.deleteAll()
        historyRepository.deleteAll()
        reloadSavedLocations()
        selectedLocationID = nil
        preferences.selectedLocationID = nil
        preferences.clearLegacyPlaceAndAlertKeys()
        forecastCache = nil
        preferences.clearForecastCache()
        lastRefreshError = nil
    }

    func finishOnboardingWithDemoLocation(notifications: Bool) async throws {
        #if targetEnvironment(simulator)
        let location = LocationService.simulatorFallback
        let saved = SavedLocation.from(location.coordinate, name: "Austin, TX (demo)", isCurrent: true)
        try addLocation(saved)
        selectLocation(saved.id)
        completeOnboarding(notifications: notifications)
        await refreshForecast(force: true)
        #endif
    }

    func setSensitivity(_ profile: SensitivityProfile) {
        sensitivity = profile
        preferences.sensitivity = profile
    }

    func addLocation(_ location: SavedLocation) throws {
        guard savedLocations.count < locationLimit else {
            throw LocationError.limitReached
        }
        try placeRepository.insert(location)
        reloadSavedLocations()
        if selectedLocationID == nil {
            selectedLocationID = location.id
            preferences.selectedLocationID = location.id
        }
    }

    func removeLocation(_ location: SavedLocation) {
        try? placeRepository.remove(id: location.id)
        reloadSavedLocations()
        if selectedLocationID == location.id {
            selectedLocationID = savedLocations.first?.id
            preferences.selectedLocationID = selectedLocationID
        }
    }

    func selectLocation(_ id: UUID) {
        selectedLocationID = id
        preferences.selectedLocationID = id
    }

    func updateAlertRules(_ rules: [AlertRule]) {
        try? alertRuleRepository.replaceAll(rules)
        alertRules = rules
    }

    func refreshForecast(force: Bool = false) async {
        guard let location = activeLocation else { return }

        if !force, let cache = forecastCache, cache.isFresh(for: location.id) {
            return
        }

        isLoadingForecast = true
        defer { isLoadingForecast = false }

        do {
            let result = try await openMeteoClient.fetchSnapshot(
                latitude: location.latitude,
                longitude: location.longitude,
                profile: sensitivity
            )
            let snapshot = result.snapshot
            let precip3h = snapshot.hourlyPrecipMmNext3h
            let conditions = OutdoorConditions(
                usAQI: snapshot.usAQI,
                temperatureCelsius: snapshot.temperatureCelsius,
                precipMmNext3Hours: precip3h
            )
            let evaluation = VerdictEngine.evaluate(conditions: conditions, profile: sensitivity)

            let entry = ForecastCache(
                locationID: location.id,
                fetchedAt: Date(),
                snapshot: snapshot,
                verdict: evaluation.verdict,
                reasons: evaluation.reasons,
                bestTime: result.bestTime
            )
            forecastCache = entry
            lastRefreshError = nil
            preferences.saveForecastCache(entry)
            VerdictHistoryStore.record(verdict: evaluation.verdict, locationID: location.id)
            WidgetDataWriter.update(
                from: entry,
                locationName: location.displayName,
                isPro: isPro,
                profile: sensitivity
            )

            LocalAlertScheduler.evaluateAndNotify(
                rules: alertRules,
                aqi: snapshot.usAQI,
                notificationsEnabled: notificationsEnabled,
                isPro: isPro
            )
        } catch {
            lastRefreshError = "Couldn’t load weather data. Check your connection and pull to refresh."
        }
    }

    private func reloadSavedLocations() {
        savedLocations = (try? placeRepository.fetchAll()) ?? []
    }

    private static func loadOrSeedAlertRules(repository: AlertRuleRepository) -> [AlertRule] {
        if let rules = try? repository.fetchAll(), !rules.isEmpty {
            return rules
        }
        let defaults = UserPreferencesStore.defaultAlertRules()
        try? repository.replaceAll(defaults)
        return defaults
    }
}

enum LocationError: LocalizedError {
    case limitReached

    var errorDescription: String? {
        "Location limit reached. Upgrade to Pro for up to 5 saved places."
    }
}
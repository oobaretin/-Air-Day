import CoreLocation
import Foundation

@MainActor
final class LocationService: NSObject, ObservableObject {
    @Published var authorizationStatus: CLAuthorizationStatus
    @Published var lastError: String?

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var continuation: CheckedContinuation<CLLocation, Error>?

    override init() {
        authorizationStatus = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestWhenInUse() {
        manager.requestWhenInUseAuthorization()
    }

    enum LocationServiceError: LocalizedError {
        case timedOut
        case unavailable

        var errorDescription: String? {
            switch self {
            case .timedOut:
                return "Location timed out. In Simulator, choose Features → Location → Apple."
            case .unavailable:
                return "Location unavailable."
            }
        }
    }

    /// One-shot fix; use `requestLocation(timeout:)` from UI flows.
    func requestLocation(timeout: TimeInterval = 15) async throws -> CLLocation {
        try await withThrowingTaskGroup(of: CLLocation.self) { group in
            group.addTask { @MainActor in
                try await self.requestLocationOnce()
            }
            group.addTask {
                try await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                throw LocationServiceError.timedOut
            }
            guard let location = try await group.next() else {
                throw LocationServiceError.unavailable
            }
            group.cancelAll()
            return location
        }
    }

    #if targetEnvironment(simulator)
    /// Fallback when Simulator has no GPS fix (speeds up onboarding during development).
    static let simulatorFallback = CLLocation(latitude: 30.2672, longitude: -97.7431)
    #endif

    private func requestLocationOnce() async throws -> CLLocation {
        try await withCheckedThrowingContinuation { cont in
            continuation = cont
            manager.requestLocation()
        }
    }

    func reverseGeocode(_ location: CLLocation) async -> String {
        await placeLabel(for: location).displayName
    }

    func placeLabel(for location: CLLocation) async -> PlaceLabel {
        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            if let place = placemarks.first {
                return Self.label(from: place, fallback: "Current location")
            }
        } catch {
            lastError = error.localizedDescription
        }
        return PlaceLabel(displayName: "Current location", postalCode: nil, source: .gps)
    }

    /// US 5-digit ZIP → coordinates + display label (counts as a saved place like GPS).
    func geocodeUSPostalCode(_ zip: String) async throws -> (location: CLLocation, label: PlaceLabel) {
        let normalized = zip.trimmingCharacters(in: .whitespacesAndNewlines)
        let fiveDigit = String(normalized.prefix(5))
        guard fiveDigit.count == 5, fiveDigit.allSatisfy(\.isNumber) else {
            throw LocationGeocodeError.invalidPostalCode
        }
        let placemarks = try await geocoder.geocodeAddressString("\(fiveDigit), USA")
        guard let place = placemarks.first, let location = place.location else {
            throw LocationGeocodeError.notFound
        }
        var label = Self.label(from: place, fallback: "ZIP \(fiveDigit)")
        if label.postalCode == nil {
            label.postalCode = fiveDigit
            label.displayName = "\(fiveDigit) · \(label.displayName)"
        }
        label.source = .postalCode
        return (location, label)
    }

    static func label(from place: CLPlacemark, fallback: String) -> PlaceLabel {
        let city = place.locality ?? place.subAdministrativeArea
        let state = place.administrativeArea
        let zip = place.postalCode.map { String($0.prefix(5)) }
        let cityState: String
        if let city, let state {
            cityState = "\(city), \(state)"
        } else {
            cityState = city ?? state ?? fallback
        }
        let display: String
        if let zip, !zip.isEmpty {
            display = "\(zip) · \(cityState)"
        } else {
            display = cityState
        }
        return PlaceLabel(displayName: display, postalCode: zip, source: .gps)
    }
}

struct PlaceLabel: Sendable, Equatable {
    enum Source: String, Codable, Sendable {
        case gps
        case postalCode
    }

    var displayName: String
    var postalCode: String?
    var source: Source = .gps
}

enum LocationGeocodeError: LocalizedError {
    case invalidPostalCode
    case notFound

    var errorDescription: String? {
        switch self {
        case .invalidPostalCode:
            return "Enter a valid US 5-digit ZIP code."
        case .notFound:
            return "We couldn’t find that ZIP. Check the code and try again."
        }
    }
}

extension LocationService: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            authorizationStatus = manager.authorizationStatus
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            continuation?.resume(returning: location)
            continuation = nil
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            lastError = error.localizedDescription
            continuation?.resume(throwing: error)
            continuation = nil
        }
    }
}
import Foundation
import SwiftData

@Model
final class PlaceRecord {
    @Attribute(.unique) var id: UUID
    var displayName: String
    var latitude: Double
    var longitude: Double
    var isCurrentDevice: Bool
    var addedByPostalCode: Bool
    var sortOrder: Int

    init(
        id: UUID,
        displayName: String,
        latitude: Double,
        longitude: Double,
        isCurrentDevice: Bool,
        addedByPostalCode: Bool,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.displayName = displayName
        self.latitude = latitude
        self.longitude = longitude
        self.isCurrentDevice = isCurrentDevice
        self.addedByPostalCode = addedByPostalCode
        self.sortOrder = sortOrder
    }

    func toSavedLocation() -> SavedLocation {
        SavedLocation(
            id: id,
            displayName: displayName,
            latitude: latitude,
            longitude: longitude,
            isCurrentDevice: isCurrentDevice,
            addedByPostalCode: addedByPostalCode
        )
    }

    static func from(_ location: SavedLocation, sortOrder: Int = 0) -> PlaceRecord {
        PlaceRecord(
            id: location.id,
            displayName: location.displayName,
            latitude: location.latitude,
            longitude: location.longitude,
            isCurrentDevice: location.isCurrentDevice,
            addedByPostalCode: location.addedByPostalCode,
            sortOrder: sortOrder
        )
    }
}
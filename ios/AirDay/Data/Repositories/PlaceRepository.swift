import Foundation

protocol PlaceRepository: AnyObject {
    func fetchAll() throws -> [SavedLocation]
    func insert(_ location: SavedLocation) throws
    func remove(id: UUID) throws
    func deleteAll() throws
}
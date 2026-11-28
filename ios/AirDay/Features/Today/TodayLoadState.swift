import Foundation

enum TodayLoadState: Equatable {
    case noPlace
    case loading
    case ready(forecast: ForecastCache, location: SavedLocation, isRefreshing: Bool)
    case emptyWaiting(location: SavedLocation)
}
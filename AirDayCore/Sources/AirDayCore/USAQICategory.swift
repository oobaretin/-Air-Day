import Foundation

public enum USAQICategory {
    public static func label(for aqi: Int) -> String {
        switch aqi {
        case ...50: return "Good"
        case 51...100: return "Moderate"
        case 101...150: return "Unhealthy for sensitive groups"
        case 151...200: return "Unhealthy"
        case 201...300: return "Very unhealthy"
        default: return "Hazardous"
        }
    }
}
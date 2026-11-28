import Foundation
import AirDayCore

enum OpenMeteoError: Error {
    case invalidURL
    case badResponse
    case decodingFailed
}

struct OpenMeteoFetchResult: Sendable {
    var snapshot: WeatherSnapshot
    var bestTime: BestTimePresentation?
}

struct BestTimePresentation: Codable, Equatable, Sendable {
    var window: BestTimeWindow
    var summary: String
}

struct OpenMeteoClient: Sendable {
    private static let forecastHours = 18

    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func fetchSnapshot(
        latitude: Double,
        longitude: Double,
        profile: SensitivityProfile
    ) async throws -> OpenMeteoFetchResult {
        async let weather = fetchWeather(latitude: latitude, longitude: longitude)
        async let air = fetchAirQuality(latitude: latitude, longitude: longitude)
        let (weatherDTO, airDTO) = try await (weather, air)

        let timezoneID = weatherDTO.timezone ?? TimeZone.current.identifier
        let temp = weatherDTO.current?.temperature2m
            ?? weatherDTO.hourly?.temperature2m?.first
        let precipHours = weatherDTO.hourly?.precipitation.prefix(3) ?? []
        let precipSum = precipHours.reduce(0, +)
        let precipProb = weatherDTO.hourly?.precipitationProbability.prefix(3).max() ?? 0

        let hourlyPoints = buildHourlyPoints(weather: weatherDTO, air: airDTO)
        let bestWindow = BestTimeFinder.recommend(points: hourlyPoints, profile: profile)
        let bestTime = bestWindow.map {
            BestTimePresentation(
                window: $0,
                summary: formatBestTime($0, times: weatherDTO.hourly?.time ?? [], timezoneID: timezoneID)
            )
        }

        let snapshot = WeatherSnapshot(
            temperatureCelsius: temp,
            usAQI: airDTO.current?.usAqi,
            hourlyPrecipMmNext3h: precipSum,
            hourlyPrecipProbabilityMax: precipProb,
            timezoneIdentifier: timezoneID
        )

        return OpenMeteoFetchResult(snapshot: snapshot, bestTime: bestTime)
    }

    private func buildHourlyPoints(weather: WeatherResponse, air: AirQualityResponse) -> [HourlyOutdoorPoint] {
        guard let hourly = weather.hourly else { return [] }
        let precip = hourly.precipitation
        let temps = hourly.temperature2m ?? []
        let aqis = air.hourly?.usAqi ?? []
        let count = min(precip.count, Self.forecastHours)

        return (0..<count).map { index in
            let end = min(index + 3, precip.count)
            let slice = precip[index..<end]
            let precip3h = slice.reduce(0, +)
            let temp = index < temps.count ? temps[index] : weather.current?.temperature2m
            let aqi = index < aqis.count ? aqis[index] : air.current?.usAqi
            return HourlyOutdoorPoint(
                hourOffset: index,
                conditions: OutdoorConditions(
                    usAQI: aqi,
                    temperatureCelsius: temp,
                    precipMmNext3Hours: precip3h
                )
            )
        }
    }

    private func formatBestTime(
        _ window: BestTimeWindow,
        times: [String],
        timezoneID: String
    ) -> String {
        guard !times.isEmpty,
              window.startHourOffset < times.count,
              window.endHourOffset < times.count else {
            return "Later today looks \(window.verdict.displayTitle.lowercased())"
        }
        let tz = TimeZone(identifier: timezoneID) ?? .current
        let formatter = DateFormatter()
        formatter.timeZone = tz
        formatter.dateStyle = .none
        formatter.timeStyle = .short

        guard let start = parseOpenMeteoTime(times[window.startHourOffset], timeZone: tz),
              let end = parseOpenMeteoTime(times[window.endHourOffset], timeZone: tz) else {
            return "Best window starts in \(window.startHourOffset)h"
        }

        let startStr = formatter.string(from: start)
        let endStr = formatter.string(from: end)
        let quality = window.verdict == .go ? "Best" : "Better"
        if startStr == endStr {
            return "\(quality) around \(startStr)"
        }
        return "\(quality) \(startStr)–\(endStr)"
    }

    private func parseOpenMeteoTime(_ iso: String, timeZone: TimeZone) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: iso) { return date }
        formatter.formatOptions = [.withInternetDateTime]
        if let date = formatter.date(from: iso) { return date }
        let fallback = DateFormatter()
        fallback.locale = Locale(identifier: "en_US_POSIX")
        fallback.timeZone = timeZone
        fallback.dateFormat = "yyyy-MM-dd'T'HH:mm"
        return fallback.date(from: iso)
    }

    private func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,precipitation"),
            URLQueryItem(name: "hourly", value: "temperature_2m,precipitation,precipitation_probability"),
            URLQueryItem(name: "forecast_hours", value: String(Self.forecastHours)),
            URLQueryItem(name: "temperature_unit", value: "celsius"),
            URLQueryItem(name: "precipitation_unit", value: "mm"),
            URLQueryItem(name: "timezone", value: "auto"),
        ]
        guard let url = components.url else { throw OpenMeteoError.invalidURL }
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw OpenMeteoError.badResponse
        }
        guard let decoded = try? decoder.decode(WeatherResponse.self, from: data) else {
            throw OpenMeteoError.decodingFailed
        }
        return decoded
    }

    private func fetchAirQuality(latitude: Double, longitude: Double) async throws -> AirQualityResponse {
        var components = URLComponents(string: "https://air-quality-api.open-meteo.com/v1/air-quality")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "us_aqi"),
            URLQueryItem(name: "hourly", value: "us_aqi"),
            URLQueryItem(name: "forecast_hours", value: String(Self.forecastHours)),
            URLQueryItem(name: "timezone", value: "auto"),
        ]
        guard let url = components.url else { throw OpenMeteoError.invalidURL }
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw OpenMeteoError.badResponse
        }
        guard let decoded = try? decoder.decode(AirQualityResponse.self, from: data) else {
            throw OpenMeteoError.decodingFailed
        }
        return decoded
    }
}

// MARK: - DTOs

private struct WeatherResponse: Decodable {
    struct Current: Decodable {
        let temperature2m: Double?
        let precipitation: Double?

        enum CodingKeys: String, CodingKey {
            case temperature2m = "temperature_2m"
            case precipitation
        }
    }

    struct Hourly: Decodable {
        let time: [String]
        let temperature2m: [Double]?
        let precipitation: [Double]
        let precipitationProbability: [Int]

        enum CodingKeys: String, CodingKey {
            case time
            case temperature2m = "temperature_2m"
            case precipitation
            case precipitationProbability = "precipitation_probability"
        }
    }

    let timezone: String?
    let current: Current?
    let hourly: Hourly?
}

private struct AirQualityResponse: Decodable {
    struct Current: Decodable {
        let usAqi: Int?

        enum CodingKeys: String, CodingKey {
            case usAqi = "us_aqi"
        }
    }

    struct Hourly: Decodable {
        let usAqi: [Int]

        enum CodingKeys: String, CodingKey {
            case usAqi = "us_aqi"
        }
    }

    let current: Current?
    let hourly: Hourly?
}
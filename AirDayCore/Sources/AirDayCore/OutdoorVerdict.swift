import Foundation

public enum OutdoorVerdict: String, Codable, Sendable, CaseIterable {
    case go
    case caution
    case stayIn

    public var displayTitle: String {
        switch self {
        case .go: return "Go"
        case .caution: return "Caution"
        case .stayIn: return "Stay in"
        }
    }
}

public enum SensitivityProfile: String, Codable, Sendable, CaseIterable, Identifiable {
    case runner
    case parent
    case asthma

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .runner: return "Runner"
        case .parent: return "Parent"
        case .asthma: return "Asthma"
        }
    }

    public var subtitle: String {
        switch self {
        case .runner:
            return "Stricter on heat and heavy rain."
        case .parent:
            return "Balanced thresholds for kids outdoors."
        case .asthma:
            return "Stricter on air quality and pollen-like conditions."
        }
    }
}

public struct ThresholdPolicy: Sendable, Equatable {
    public var cautionAQI: Int
    public var stayInAQI: Int
    public var cautionTempFCelsius: Double
    public var stayInTempFCelsius: Double
    public var cautionPrecipMmNext3h: Double
    public var stayInPrecipMmNext3h: Double

    public init(
        cautionAQI: Int,
        stayInAQI: Int,
        cautionTempFCelsius: Double,
        stayInTempFCelsius: Double,
        cautionPrecipMmNext3h: Double,
        stayInPrecipMmNext3h: Double
    ) {
        self.cautionAQI = cautionAQI
        self.stayInAQI = stayInAQI
        self.cautionTempFCelsius = cautionTempFCelsius
        self.stayInTempFCelsius = stayInTempFCelsius
        self.cautionPrecipMmNext3h = cautionPrecipMmNext3h
        self.stayInPrecipMmNext3h = stayInPrecipMmNext3h
    }

    public static func policy(for profile: SensitivityProfile) -> ThresholdPolicy {
        switch profile {
        case .runner:
            return ThresholdPolicy(
                cautionAQI: 75,
                stayInAQI: 120,
                cautionTempFCelsius: 32,
                stayInTempFCelsius: 38,
                cautionPrecipMmNext3h: 2.5,
                stayInPrecipMmNext3h: 8
            )
        case .parent:
            return ThresholdPolicy(
                cautionAQI: 85,
                stayInAQI: 130,
                cautionTempFCelsius: 33,
                stayInTempFCelsius: 39,
                cautionPrecipMmNext3h: 3,
                stayInPrecipMmNext3h: 10
            )
        case .asthma:
            return ThresholdPolicy(
                cautionAQI: 50,
                stayInAQI: 100,
                cautionTempFCelsius: 34,
                stayInTempFCelsius: 40,
                cautionPrecipMmNext3h: 3,
                stayInPrecipMmNext3h: 10
            )
        }
    }
}

public struct OutdoorConditions: Sendable, Equatable {
    public var usAQI: Int?
    public var temperatureCelsius: Double?
    public var precipMmNext3Hours: Double

    public init(usAQI: Int?, temperatureCelsius: Double?, precipMmNext3Hours: Double) {
        self.usAQI = usAQI
        self.temperatureCelsius = temperatureCelsius
        self.precipMmNext3Hours = precipMmNext3Hours
    }
}

public struct VerdictReason: Codable, Sendable, Equatable {
    public enum Kind: String, Codable, Sendable {
        case airQuality
        case temperature
        case precipitation
        case missingData
    }

    public var kind: Kind
    public var message: String
    public var severity: OutdoorVerdict

    public init(kind: Kind, message: String, severity: OutdoorVerdict) {
        self.kind = kind
        self.message = message
        self.severity = severity
    }
}

public enum VerdictEngine {
    public static func evaluate(
        conditions: OutdoorConditions,
        profile: SensitivityProfile
    ) -> (verdict: OutdoorVerdict, reasons: [VerdictReason]) {
        let policy = ThresholdPolicy.policy(for: profile)
        var reasons: [VerdictReason] = []
        var worst: OutdoorVerdict = .go

        func raise(to level: OutdoorVerdict) {
            if level.rank > worst.rank {
                worst = level
            }
        }

        if let aqi = conditions.usAQI {
            if aqi >= policy.stayInAQI {
                raise(to: .stayIn)
                reasons.append(VerdictReason(
                    kind: .airQuality,
                    message: "AQI is \(aqi) (very high).",
                    severity: .stayIn
                ))
            } else if aqi >= policy.cautionAQI {
                raise(to: .caution)
                reasons.append(VerdictReason(
                    kind: .airQuality,
                    message: "AQI is \(aqi) (elevated).",
                    severity: .caution
                ))
            }
        } else {
            raise(to: .caution)
            reasons.append(VerdictReason(
                kind: .missingData,
                message: "Air quality unavailable.",
                severity: .caution
            ))
        }

        if let temp = conditions.temperatureCelsius {
            if temp >= policy.stayInTempFCelsius {
                raise(to: .stayIn)
                reasons.append(VerdictReason(
                    kind: .temperature,
                    message: String(format: "Heat risk at %.0f°F.", celsiusToFahrenheit(temp)),
                    severity: .stayIn
                ))
            } else if temp >= policy.cautionTempFCelsius {
                raise(to: .caution)
                reasons.append(VerdictReason(
                    kind: .temperature,
                    message: String(format: "Warm at %.0f°F.", celsiusToFahrenheit(temp)),
                    severity: .caution
                ))
            }
        }

        let precip = conditions.precipMmNext3Hours
        if precip >= policy.stayInPrecipMmNext3h {
            raise(to: .stayIn)
            reasons.append(VerdictReason(
                kind: .precipitation,
                message: String(format: "~%.1f mm rain expected in 3h.", precip),
                severity: .stayIn
            ))
        } else if precip >= policy.cautionPrecipMmNext3h {
            raise(to: .caution)
            reasons.append(VerdictReason(
                kind: .precipitation,
                message: String(format: "Light rain possible (~%.1f mm in 3h).", precip),
                severity: .caution
            ))
        }

        if reasons.isEmpty {
            reasons.append(VerdictReason(
                kind: .airQuality,
                message: "Conditions look good for outdoor activity.",
                severity: .go
            ))
        }

        return (worst, reasons)
    }

    public static func celsiusToFahrenheit(_ c: Double) -> Double {
        c * 9 / 5 + 32
    }

    public static func fahrenheitToCelsius(_ f: Double) -> Double {
        (f - 32) * 5 / 9
    }
}

private extension OutdoorVerdict {
    var rank: Int {
        switch self {
        case .go: return 0
        case .caution: return 1
        case .stayIn: return 2
        }
    }
}
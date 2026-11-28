import Foundation

public struct HourlyOutdoorPoint: Sendable, Equatable {
    public var hourOffset: Int
    public var conditions: OutdoorConditions

    public init(hourOffset: Int, conditions: OutdoorConditions) {
        self.hourOffset = hourOffset
        self.conditions = conditions
    }
}

/// Best contiguous hour range today (inclusive end index) for outdoor activity.
public struct BestTimeWindow: Sendable, Equatable, Codable {
    public var startHourOffset: Int
    public var endHourOffset: Int
    public var verdict: OutdoorVerdict

    public init(startHourOffset: Int, endHourOffset: Int, verdict: OutdoorVerdict) {
        self.startHourOffset = startHourOffset
        self.endHourOffset = endHourOffset
        self.verdict = verdict
    }
}

public enum BestTimeFinder {
    /// Prefers the longest **Go** stretch; otherwise longest **Caution**; otherwise nil.
    public static func recommend(
        points: [HourlyOutdoorPoint],
        profile: SensitivityProfile
    ) -> BestTimeWindow? {
        guard !points.isEmpty else { return nil }

        let ranked = points.map { point -> (Int, OutdoorVerdict) in
            let v = VerdictEngine.evaluate(conditions: point.conditions, profile: profile).verdict
            return (point.hourOffset, v)
        }

        if let go = longestStretch(in: ranked, matching: .go, minLength: 1) {
            return BestTimeWindow(startHourOffset: go.start, endHourOffset: go.end, verdict: .go)
        }
        if let caution = longestStretch(in: ranked, matching: .caution, minLength: 1) {
            return BestTimeWindow(startHourOffset: caution.start, endHourOffset: caution.end, verdict: .caution)
        }
        return nil
    }

    private static func longestStretch(
        in ranked: [(Int, OutdoorVerdict)],
        matching target: OutdoorVerdict,
        minLength: Int
    ) -> (start: Int, end: Int)? {
        var best: (start: Int, end: Int)?
        var bestLen = 0
        var i = 0
        while i < ranked.count {
            guard ranked[i].1 == target else {
                i += 1
                continue
            }
            let startOffset = ranked[i].0
            var j = i
            var endOffset = startOffset
            while j < ranked.count, ranked[j].1 == target {
                endOffset = ranked[j].0
                j += 1
            }
            let len = j - i
            if len >= minLength, len > bestLen {
                bestLen = len
                best = (startOffset, endOffset)
            }
            i = j
        }
        return best
    }
}
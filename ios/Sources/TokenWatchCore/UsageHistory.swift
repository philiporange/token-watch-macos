import Foundation

public enum UsageHistoryRange: String, Codable, CaseIterable, Identifiable, Sendable {
    case day = "24h", week = "7d", month = "30d", quarter = "90d", year = "365d", all

    public var id: String { rawValue }
    public var label: String { self == .year ? "1y" : self == .all ? "All" : rawValue }
    public var duration: TimeInterval? {
        switch self {
        case .day: 86400
        case .week: 7 * 86400
        case .month: 30 * 86400
        case .quarter: 90 * 86400
        case .year: 365 * 86400
        case .all: nil
        }
    }
}

public struct UsageHistoryPoint: Codable, Equatable, Sendable {
    public let t: Date
    public let used: Double
    public let resetsAt: Date?

    public init(t: Date, used: Double, resetsAt: Date? = nil) {
        self.t = t
        self.used = used
        self.resetsAt = resetsAt
    }

    enum CodingKeys: String, CodingKey { case t, used, resetsAt = "resets_at" }
}

public struct UsageHistoryProjection: Codable, Equatable, Sendable {
    public let method: String
    public let ratePerHour: Double
    public let atReset: Double
    public let limitAt: Date?
    public let from: UsageHistoryPoint
    public let to: UsageHistoryPoint

    enum CodingKeys: String, CodingKey {
        case method, from, to, ratePerHour = "rate_per_hour", atReset = "at_reset", limitAt = "limit_at"
    }

    /// Returns a projection segment with its endpoint interpolated at the visible domain end.
    public func clipped(to domainEnd: Date) -> [UsageHistoryPoint] {
        guard from.t <= domainEnd else { return [] }
        guard to.t > domainEnd, to.t > from.t else { return [from, to] }
        let fraction = domainEnd.timeIntervalSince(from.t) / to.t.timeIntervalSince(from.t)
        return [from, .init(t: domainEnd, used: from.used + (to.used - from.used) * fraction)]
    }

    public func label(kind: String) -> String {
        guard method == "trend" else { return "Average pace" }
        switch kind {
        case "5h": return "1 h trend"
        case "Month": return "3 d trend"
        default: return "24 h trend"
        }
    }

    public func summary(kind: String, reset: Date?, timeZone: TimeZone = .current) -> String {
        "\(label(kind: kind)) \(outcome(reset: reset, timeZone: timeZone))"
    }

    /// The rate and outcome without the method name, for rows that show the name separately.
    public func outcome(reset: Date?, timeZone: TimeZone = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_GB")
        formatter.timeZone = timeZone
        formatter.dateFormat = "EEE d MMM HH:mm"
        let rate = ratePerHour.formatted(.number.locale(Locale(identifier: "en_US_POSIX")).precision(.fractionLength(0...2)))
        let prefix = "\(rate)%/h · "
        if let limitAt { return prefix + "reaches 100% " + formatter.string(from: limitAt) }
        let percentage = atReset.formatted(.number.locale(Locale(identifier: "en_US_POSIX")).precision(.fractionLength(0...1)))
        return prefix + "\(percentage)% at reset " + formatter.string(from: reset ?? to.t)
    }
}

public struct UsageHistorySeries: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let provider: String
    public let providerName: String
    public let window: String
    public let label: String
    public let kind: String
    public let points: [UsageHistoryPoint]
    public let current: UsageHistoryPoint
    public let projections: [UsageHistoryProjection]

    enum CodingKeys: String, CodingKey {
        case id, provider, window, label, kind, points, current, projections, providerName = "provider_name"
    }

    public var plottedLine: [UsageHistoryPoint] {
        guard let last = points.last else { return [current] }
        return current.t > last.t ? points + [current] : points
    }

    /// Splits the plotted readings into runs that each belong to one quota window.
    public var segments: [[UsageHistoryPoint]] { Self.segments(plottedLine, kind: kind) }

    /// Splits readings into runs belonging to one quota window. A reading joins the current
    /// run unless usage fell by a point or more, or it was taken after the previous reading's
    /// reset (or, with no reset, after one window length). Idle windows at zero join up,
    /// since nothing was used between them, so their resets do not split the run.
    public static func segments(_ points: [UsageHistoryPoint], kind: String) -> [[UsageHistoryPoint]] {
        let duration: TimeInterval = switch kind {
        case "5h": 5 * 3600
        case "Month": 720 * 3600
        default: 168 * 3600
        }
        var result: [[UsageHistoryPoint]] = []
        for point in points {
            if let last = result.last?.last {
                let idle = last.used == 0 && point.used == 0
                let reset = last.resetsAt.flatMap { $0 > last.t && !idle ? $0 : nil }
                let end = reset ?? last.t.addingTimeInterval(duration)
                if last.used - point.used < 1, point.t < end {
                    result[result.count - 1].append(point)
                    continue
                }
            }
            result.append([point])
        }
        return result
    }

    /// Drops interior readings whose neighbours share their value; the drawn line is unchanged.
    public static func simplified(_ run: [UsageHistoryPoint]) -> [UsageHistoryPoint] {
        run.enumerated().filter { index, point in
            index == 0 || index == run.count - 1
                || run[index - 1].used != point.used || run[index + 1].used != point.used
        }.map(\.element)
    }

    public var noProjectionReason: String {
        current.resetsAt == nil ? "No reset time" : "Not enough history yet"
    }
}

public struct UsageHistory: Codable, Equatable, Sendable {
    public struct Rules: Codable, Equatable, Sendable {
        public let intervalMinutes: Int
        public let changePoints: Double
        enum CodingKeys: String, CodingKey { case intervalMinutes = "interval_minutes", changePoints = "change_points" }
    }

    public let generatedAt: Date
    public let range: UsageHistoryRange
    public let since: Date?
    public let rules: Rules
    public let series: [UsageHistorySeries]

    enum CodingKeys: String, CodingKey { case generatedAt = "generated_at", range, since, rules, series }

    public static func decode(_ data: Data) throws -> Self {
        try UsageSnapshot.makeDecoder().decode(Self.self, from: data)
    }

    /// The time axis shared by every chart in the response. It starts at the earliest plotted
    /// reading (no earlier than `since`, and at least an hour before `now`) and runs past `now`
    /// to the latest reset, by at most a quarter of the span shown.
    public func xDomain(now: Date) -> ClosedRange<Date> {
        let first = min(now, series.flatMap(\.plottedLine).map(\.t).min() ?? now)
        let start = min(max(first, since ?? first), now.addingTimeInterval(-3600))
        let span = now.timeIntervalSince(start)
        let ahead = max(0, series.compactMap(\.current.resetsAt).map { $0.timeIntervalSince(now) }.max() ?? 0)
        return start...now.addingTimeInterval(min(span * 0.25, ahead + span * 0.02))
    }
}

/// Tick dates and label format for the shared time axis, chosen so that a handful of labels
/// fall on round local-time boundaries and stay clear of the plot edges.
public enum HistoryAxis {
    private enum Step {
        case hours(Int), days(Int), weeks(Int), months(Int), years(Int)
    }

    private static let steps: [Step] = [
        .hours(1), .hours(2), .hours(3), .hours(6), .hours(12),
        .days(1), .days(2), .weeks(1), .weeks(2),
        .months(1), .months(2), .months(3), .months(6), .years(1), .years(2), .years(5), .years(10),
    ]

    /// At most four boundaries inside the plot, kept a tenth of the span away from both edges.
    public static func ticks(in domain: ClosedRange<Date>, calendar: Calendar = .current) -> [Date] {
        let span = domain.upperBound.timeIntervalSince(domain.lowerBound)
        let inner = domain.lowerBound.addingTimeInterval(span * 0.1)...domain.upperBound.addingTimeInterval(-span * 0.1)
        for step in steps {
            guard let dates = dates(step, in: inner, calendar: calendar), dates.count <= 4 else { continue }
            return dates
        }
        return []
    }

    public static func format(span: TimeInterval) -> Date.FormatStyle {
        let style = Date.FormatStyle()
        return switch span / 86400 {
        case ..<2: style.hour().minute()
        case ..<12: style.weekday(.abbreviated).day()
        case ..<200: style.day().month(.abbreviated)
        default: style.month(.abbreviated).year()
        }
    }

    private static func dates(_ step: Step, in range: ClosedRange<Date>, calendar: Calendar) -> [Date]? {
        let span = range.upperBound.timeIntervalSince(range.lowerBound)
        guard span > 0 else { return [] }
        var result: [Date] = []
        func walk(from start: Date, by component: Calendar.Component, stride: Int = 1, keep: (Date) -> Bool = { _ in true }) {
            var cursor = start
            while cursor <= range.upperBound {
                if cursor >= range.lowerBound, keep(cursor) { result.append(cursor) }
                guard let next = calendar.date(byAdding: component, value: stride, to: cursor) else { return }
                cursor = next
            }
        }
        switch step {
        case .hours(let n):
            guard span <= 4 * 86400, let hour = calendar.dateInterval(of: .hour, for: range.lowerBound)?.start else { return nil }
            walk(from: hour, by: .hour) { calendar.component(.hour, from: $0) % n == 0 }
        case .days(let n):
            guard span <= 30 * 86400 else { return nil }
            walk(from: calendar.startOfDay(for: range.lowerBound), by: .day, stride: n)
        case .weeks(let n):
            guard span <= 400 * 86400, var week = calendar.dateInterval(of: .weekOfYear, for: range.lowerBound)?.start else { return nil }
            if week > range.lowerBound { week = calendar.date(byAdding: .day, value: -7, to: week) ?? week }
            walk(from: week, by: .day, stride: 7 * n)
        case .months(let n):
            guard span <= 4000 * 86400, let month = calendar.dateInterval(of: .month, for: range.lowerBound)?.start else { return nil }
            walk(from: month, by: .month) { (calendar.component(.month, from: $0) - 1) % n == 0 }
        case .years(let n):
            guard let year = calendar.dateInterval(of: .year, for: range.lowerBound)?.start else { return nil }
            walk(from: year, by: .year) { calendar.component(.year, from: $0) % n == 0 }
        }
        return result
    }
}

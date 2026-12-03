import Foundation

enum StatsRange: String, CaseIterable, Identifiable {
    case week = "Week"
    case month = "Month"
    case year = "Year"

    var id: Self { self }

    var component: Calendar.Component {
        switch self {
        case .week: return .weekOfYear
        case .month: return .month
        case .year: return .year
        }
    }
}

struct StatsBucket: Identifiable, Hashable {
    let id: Int
    let label: String
    let minutes: Double
}

struct PeriodSummary {
    let interval: DateInterval
    let title: String
    let totalSeconds: TimeInterval
    let sessionCount: Int
    let averageTemperatureF: Int?
    let longestSeconds: TimeInterval
    let buckets: [StatsBucket]
}

/// Plain values so the calculator can be tested without SwiftData.
struct SessionSnapshot: Hashable {
    let startedAt: Date
    let endedAt: Date
    let temperatureF: Int?

    var duration: TimeInterval { max(0, endedAt.timeIntervalSince(startedAt)) }
}

extension SaunaSession {
    var snapshot: SessionSnapshot { SessionSnapshot(startedAt: startedAt, endedAt: endedAt, temperatureF: temperatureF) }
}

enum StatsCalculator {
    /// Calendar with Monday as the first day of the week.
    static func calendar(_ base: Calendar = .current) -> Calendar {
        var cal = base
        cal.firstWeekday = 2
        return cal
    }

    static func interval(for range: StatsRange, containing date: Date, calendar: Calendar) -> DateInterval {
        calendar.dateInterval(of: range.component, for: date) ?? DateInterval(start: date, duration: 0)
    }

    /// Periods that have at least one session, oldest first, always ending with the current period.
    static func availablePeriods(_ range: StatsRange, sessions: [SessionSnapshot], now: Date = .now, calendar: Calendar) -> [DateInterval] {
        var starts = Set(sessions.map { interval(for: range, containing: $0.startedAt, calendar: calendar).start })
        let current = interval(for: range, containing: now, calendar: calendar)
        starts.insert(current.start)
        return starts
            .filter { $0 <= current.start }
            .sorted()
            .map { interval(for: range, containing: $0, calendar: calendar) }
    }

    static func summary(_ range: StatsRange, interval: DateInterval, sessions: [SessionSnapshot], now: Date = .now, calendar: Calendar) -> PeriodSummary {
        let inPeriod = sessions.filter { interval.contains($0.startedAt) && $0.startedAt < interval.end }
        let temps = inPeriod.compactMap(\.temperatureF)
        let avg = temps.isEmpty ? nil : Int((Double(temps.reduce(0, +)) / Double(temps.count)).rounded())
        return PeriodSummary(
            interval: interval,
            title: title(range, interval: interval, now: now, calendar: calendar),
            totalSeconds: inPeriod.reduce(0) { $0 + $1.duration },
            sessionCount: inPeriod.count,
            averageTemperatureF: avg,
            longestSeconds: inPeriod.map(\.duration).max() ?? 0,
            buckets: buckets(range, interval: interval, sessions: inPeriod, calendar: calendar)
        )
    }

    static func buckets(_ range: StatsRange, interval: DateInterval, sessions: [SessionSnapshot], calendar: Calendar) -> [StatsBucket] {
        var edges: [(label: String, start: Date, end: Date)] = []
        switch range {
        case .week:
            let symbols = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
            for i in 0..<7 {
                guard let start = calendar.date(byAdding: .day, value: i, to: interval.start),
                      let end = calendar.date(byAdding: .day, value: 1, to: start) else { continue }
                edges.append((symbols[i], start, end))
            }
        case .month:
            var start = interval.start
            var i = 1
            while start < interval.end {
                let end = min(calendar.date(byAdding: .day, value: 7, to: start) ?? interval.end, interval.end)
                edges.append(("W\(i)", start, end))
                start = end
                i += 1
            }
        case .year:
            let symbols = calendar.shortMonthSymbols
            for i in 0..<12 {
                guard let start = calendar.date(byAdding: .month, value: i, to: interval.start),
                      let end = calendar.date(byAdding: .month, value: 1, to: start) else { continue }
                edges.append((symbols[i % symbols.count], start, end))
            }
        }
        return edges.enumerated().map { index, edge in
            let seconds = sessions
                .filter { $0.startedAt >= edge.start && $0.startedAt < edge.end }
                .reduce(0) { $0 + $1.duration }
            return StatsBucket(id: index, label: edge.label, minutes: seconds / 60)
        }
    }

    static func title(_ range: StatsRange, interval: DateInterval, now: Date, calendar: Calendar) -> String {
        let isCurrent = interval.contains(now)
        switch range {
        case .week:
            if isCurrent { return "This week" }
            let last = calendar.date(byAdding: .day, value: -1, to: interval.end) ?? interval.end
            let f = DateFormatter()
            f.calendar = calendar
            f.setLocalizedDateFormatFromTemplate("MMM d")
            return "\(f.string(from: interval.start)) – \(f.string(from: last))"
        case .month:
            let f = DateFormatter()
            f.calendar = calendar
            f.setLocalizedDateFormatFromTemplate("LLLL")
            return f.string(from: interval.start)
        case .year:
            return String(calendar.component(.year, from: interval.start))
        }
    }

    /// "1:24:00" for an hour or more, "58:00" under an hour.
    static func clock(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }
}

enum StreakCalculator {
    /// Consecutive days with a session, counting back from today. Today without a session yet doesn't break it.
    static func current(_ sessions: [SessionSnapshot], now: Date = .now, calendar: Calendar = .current) -> Int {
        let days = Set(sessions.map { calendar.startOfDay(for: $0.startedAt) })
        var day = calendar.startOfDay(for: now)
        if !days.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    static func best(_ sessions: [SessionSnapshot], calendar: Calendar = .current) -> Int {
        let days = Set(sessions.map { calendar.startOfDay(for: $0.startedAt) }).sorted()
        var best = 0, run = 0
        var previous: Date?
        for day in days {
            if let p = previous, let next = calendar.date(byAdding: .day, value: 1, to: p), calendar.isDate(next, inSameDayAs: day) {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
            previous = day
        }
        return best
    }
}

import Foundation
import Testing
@testable import Saunathon

struct StatsTests {
    var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "America/New_York")!
        cal.firstWeekday = 2
        return cal
    }

    func day(_ y: Int, _ m: Int, _ d: Int, hour: Int = 18) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: hour))!
    }

    func session(_ date: Date, minutes: Int, temp: Int? = 185) -> SessionSnapshot {
        SessionSnapshot(startedAt: date, endedAt: date.addingTimeInterval(TimeInterval(minutes * 60)), temperatureF: temp)
    }

    @Test func temperatureConversionRoundsToWholeDegrees() {
        #expect(TemperatureUnit.celsius.display(fromFahrenheit: 185) == 85)
        #expect(TemperatureUnit.celsius.toFahrenheit(85) == 185)
        #expect(TemperatureUnit.fahrenheit.convert(190, to: .celsius) == 88)
    }

    @Test func currentStreakIgnoresTodayWithoutASession() {
        let now = day(2026, 12, 3, hour: 9)
        let sessions = [session(day(2026, 12, 2), minutes: 20), session(day(2026, 12, 1), minutes: 20), session(day(2026, 11, 29), minutes: 20)]
        #expect(StreakCalculator.current(sessions, now: now, calendar: calendar) == 2)
        #expect(StreakCalculator.best(sessions, calendar: calendar) == 2)
    }

    @Test func weekSummaryTotalsAndBuckets() {
        let now = day(2026, 12, 3)
        let week = StatsCalculator.interval(for: .week, containing: now, calendar: calendar)
        let sessions = [session(day(2026, 12, 1), minutes: 24), session(day(2026, 12, 3), minutes: 12, temp: 175), session(day(2026, 11, 20), minutes: 30)]
        let summary = StatsCalculator.summary(.week, interval: week, sessions: sessions, now: now, calendar: calendar)
        #expect(summary.sessionCount == 2)
        #expect(summary.totalSeconds == 36 * 60)
        #expect(summary.averageTemperatureF == 180)
        #expect(summary.buckets.count == 7)
        #expect(summary.buckets[1].minutes == 24) // Tuesday
        #expect(summary.title == "This week")
    }

    @Test func availablePeriodsOnlyIncludeOnesWithData() {
        let now = day(2026, 12, 3)
        let sessions = [session(day(2026, 11, 20), minutes: 30), session(day(2026, 12, 1), minutes: 20)]
        let weeks = StatsCalculator.availablePeriods(.week, sessions: sessions, now: now, calendar: calendar)
        #expect(weeks.count == 2)
        let years = StatsCalculator.availablePeriods(.year, sessions: sessions, now: now, calendar: calendar)
        #expect(years.count == 1)
    }

    @Test func verificationFlagsMissingHeartRate() {
        let result = VerificationRules.evaluate(WorkoutEvidence(productType: "Watch7,1", wasUserEntered: false, heartRateAvailable: false, matchesPlan: true, isDuplicate: false))
        #expect(result.verified == false)
        #expect(result.reasons == ["noHeartRate"])
    }

    @Test func clockFormatting() {
        #expect(StatsCalculator.clock(84 * 60) == "1:24:00")
        #expect(StatsCalculator.clock(58 * 60) == "58:00")
    }
}

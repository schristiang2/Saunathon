import Foundation
import HealthKit
import WorkoutKit

/// Keeps a "Sauna" custom workout available in the Apple Watch Workout app, under Saunathon's name and icon.
@MainActor
final class SaunaWorkoutScheduler {
    nonisolated static let activityKey = "saunaActivityType"

    /// Activity types to try, in order. The first one WorkoutKit supports is used and remembered,
    /// so the HealthKit importer knows which workouts to treat as saunas.
    private let candidates: [HKWorkoutActivityType] = [.other, .mindAndBody, .preparationAndRecovery, .cooldown]

    /// How many days ahead to keep a Sauna workout scheduled.
    private let daysAhead = 7

    static var isSupported: Bool { WorkoutScheduler.isSupported }

    /// The activity type saunas are recorded as, once setup has run.
    nonisolated static var savedActivityType: HKWorkoutActivityType? {
        let raw = UserDefaults.standard.object(forKey: activityKey) as? UInt
        return raw.flatMap(HKWorkoutActivityType.init(rawValue:))
    }

    var activityType: HKWorkoutActivityType? {
        if let saved = Self.savedActivityType { return saved }
        guard let type = candidates.first(where: { CustomWorkout.supportsActivity($0) }) else { return nil }
        UserDefaults.standard.set(type.rawValue, forKey: Self.activityKey)
        return type
    }

    func isAuthorized() async -> Bool {
        await WorkoutScheduler.shared.authorizationState == .authorized
    }

    func requestAuthorization() async -> Bool {
        guard Self.isSupported else { return false }
        let state = await WorkoutScheduler.shared.requestAuthorization()
        return state == .authorized
    }

    func makePlan() -> WorkoutPlan? {
        guard let type = activityType else { return nil }
        let heat = IntervalStep(.work, goal: .open)
        let coolDown = IntervalStep(.recovery, goal: .open)
        let rounds = IntervalBlock(steps: [heat, coolDown], iterations: 3)
        let sauna = CustomWorkout(
            activity: type,
            location: .indoor,
            displayName: "Sauna",
            warmup: nil,
            blocks: [rounds],
            cooldown: nil
        )
        return WorkoutPlan(.custom(sauna))
    }

    /// Fills the next `daysAhead` days with a Sauna workout, staying under Apple's cap.
    func ensureScheduled(now: Date = .now) async {
        guard await isAuthorized(), let plan = makePlan() else { return }
        let calendar = Calendar.current
        let existing = await WorkoutScheduler.shared.scheduledWorkouts
        let scheduledDays = Set(existing.compactMap { item -> Date? in
            guard !item.complete, let date = calendar.date(from: item.date) else { return nil }
            return calendar.startOfDay(for: date)
        })
        var count = existing.filter { !$0.complete }.count
        for offset in 0..<daysAhead {
            guard count < WorkoutScheduler.maxAllowedScheduledWorkoutCount,
                  let day = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)),
                  !scheduledDays.contains(day),
                  let slot = calendar.date(bySettingHour: 6, minute: 0, second: 0, of: day) else { continue }
            let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: slot)
            await WorkoutScheduler.shared.schedule(plan, at: components)
            count += 1
        }
    }

    /// Marks today's scheduled Sauna workout complete after one was imported, then tops the schedule up.
    func markCompleted(on date: Date) async {
        let calendar = Calendar.current
        let existing = await WorkoutScheduler.shared.scheduledWorkouts
        if let match = existing.first(where: { item in
            guard !item.complete, let d = calendar.date(from: item.date) else { return false }
            return calendar.isDate(d, inSameDayAs: date)
        }) {
            await WorkoutScheduler.shared.markComplete(match.plan, at: match.date)
        }
        await ensureScheduled()
    }
}

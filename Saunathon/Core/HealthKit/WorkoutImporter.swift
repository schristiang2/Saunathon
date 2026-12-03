import Foundation
import HealthKit
import SwiftData

/// Imports finished Sauna workouts from Apple Health into SwiftData.
@MainActor
final class WorkoutImporter {
    private let store = HKHealthStore()
    private let context: ModelContext
    private var observer: HKObserverQuery?

    /// Called with each newly imported session.
    var onImport: ((SaunaSession) -> Void)?

    private let anchorKey = "workoutAnchor"
    private let installDateKey = "installDate"
    static let lastSyncKey = "lastHealthSync"

    init(context: ModelContext) {
        self.context = context
        if UserDefaults.standard.object(forKey: installDateKey) == nil {
            UserDefaults.standard.set(Date.now, forKey: installDateKey)
        }
    }

    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private var readTypes: Set<HKObjectType> {
        [HKObjectType.workoutType(), HKQuantityType(.heartRate)]
    }

    func requestAuthorization() async -> Bool {
        guard Self.isAvailable else { return false }
        do {
            try await store.requestAuthorization(toShare: [], read: readTypes)
            return true
        } catch {
            return false
        }
    }

    /// Shows the Health permission sheet only if the app hasn't asked yet.
    /// (Read access is private, so HealthKit can only say whether a request is still needed.)
    func requestAuthorizationIfNeeded() async {
        guard Self.isAvailable else { return }
        let status = try? await store.statusForAuthorizationRequest(toShare: [], read: readTypes)
        if status != .unnecessary {
            _ = await requestAuthorization()
        }
    }

    /// Registers for background delivery. Call on every launch, including background launches.
    func startObserving() {
        guard Self.isAvailable, observer == nil else { return }
        let query = HKObserverQuery(sampleType: HKObjectType.workoutType(), predicate: nil) { [weak self] _, completion, error in
            guard error == nil else { completion(); return }
            Task { @MainActor in
                _ = await self?.importNew()
                completion()
            }
        }
        observer = query
        store.execute(query)
        store.enableBackgroundDelivery(for: HKObjectType.workoutType(), frequency: .immediate) { _, _ in }
    }

    /// Fetches workouts added since the last run and imports the saunas. Returns the new sessions.
    @discardableResult
    func importNew() async -> [SaunaSession] {
        guard Self.isAvailable else { return [] }
        let since = UserDefaults.standard.object(forKey: installDateKey) as? Date ?? .now
        let predicate = HKQuery.predicateForSamples(withStart: since.addingTimeInterval(-3600), end: nil)
        let descriptor = HKAnchoredObjectQueryDescriptor(
            predicates: [.workout(predicate)],
            anchor: loadAnchor()
        )
        do {
            let result = try await descriptor.result(for: store)
            var imported: [SaunaSession] = []
            for workout in result.addedSamples where SaunaWorkoutMatcher.isSauna(workout) {
                if let session = insert(workout) { imported.append(session) }
            }
            if !imported.isEmpty { try? context.save() }
            saveAnchor(result.newAnchor)
            UserDefaults.standard.set(Date.now, forKey: Self.lastSyncKey)
            imported.forEach { onImport?($0) }
            return imported
        } catch {
            return []
        }
    }

    private func insert(_ workout: HKWorkout) -> SaunaSession? {
        let workoutID = workout.uuid
        let existing = FetchDescriptor<SaunaSession>(predicate: #Predicate { $0.healthKitWorkoutID == workoutID })
        if let count = try? context.fetchCount(existing), count > 0 { return nil }

        let bpm = HKUnit.count().unitDivided(by: .minute())
        let hrStats = workout.statistics(for: HKQuantityType(.heartRate))
        let avg = hrStats?.averageQuantity().map { Int($0.doubleValue(for: bpm).rounded()) }
        let max = hrStats?.maximumQuantity().map { Int($0.doubleValue(for: bpm).rounded()) }

        let evidence = WorkoutEvidence(
            productType: workout.sourceRevision.productType,
            wasUserEntered: (workout.metadata?[HKMetadataKeyWasUserEntered] as? Bool) ?? false,
            heartRateAvailable: avg != nil,
            matchesPlan: true, // provisional: matched on activity type (see docs/findings/workoutkit.md)
            isDuplicate: false
        )
        let verdict = VerificationRules.evaluate(evidence)

        let session = SaunaSession(
            healthKitWorkoutID: workoutID,
            startedAt: workout.startDate,
            endedAt: workout.endDate,
            rounds: rounds(for: workout),
            avgHR: avg,
            maxHR: max,
            source: .watch,
            watchVerified: verdict.verified,
            verificationReasons: verdict.reasons
        )
        context.insert(session)
        return session
    }

    /// Uses the workout's activities as rounds when there are several; otherwise the whole workout is one round.
    private func rounds(for workout: HKWorkout) -> [Round] {
        let activities = workout.workoutActivities
        guard activities.count > 1 else {
            return [Round(index: 1, startedAt: workout.startDate, endedAt: workout.endDate)]
        }
        return activities.enumerated().map { i, a in
            Round(index: i + 1, startedAt: a.startDate, endedAt: a.endDate ?? workout.endDate)
        }
    }

    private func loadAnchor() -> HKQueryAnchor? {
        guard let data = UserDefaults.standard.data(forKey: anchorKey) else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClass: HKQueryAnchor.self, from: data)
    }

    private func saveAnchor(_ anchor: HKQueryAnchor) {
        if let data = try? NSKeyedArchiver.archivedData(withRootObject: anchor, requiringSecureCoding: true) {
            UserDefaults.standard.set(data, forKey: anchorKey)
        }
    }
}

enum SaunaWorkoutMatcher {
    /// Provisional rule until the WorkoutKit spike shows whether a workout carries its plan:
    /// same activity type as the scheduled Sauna workout, at least two minutes long.
    static func isSauna(_ workout: HKWorkout) -> Bool {
        isSauna(activityType: workout.workoutActivityType, duration: workout.duration)
    }

    static func isSauna(activityType: HKWorkoutActivityType, duration: TimeInterval) -> Bool {
        guard let saved = SaunaWorkoutScheduler.savedActivityType else { return false }
        return activityType == saved && duration >= 120
    }
}

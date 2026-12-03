import Foundation
import Observation
import SwiftData
import WorkoutKit

struct SessionRef: Identifiable, Hashable {
    let id: UUID
}

/// Where the app should go next, e.g. after tapping a notification.
@MainActor
@Observable
final class AppRouter {
    var addTemperature: SessionRef?

    func openAddTemperature(_ id: UUID) {
        addTemperature = SessionRef(id: id)
    }

    func handle(url: URL) {
        // saunathon://session/<uuid>
        guard url.scheme == "saunathon", url.host == "session",
              let id = UUID(uuidString: url.lastPathComponent) else { return }
        openAddTemperature(id)
    }
}

/// Owns the long-lived services. Created once, at launch, by the app delegate.
@MainActor
@Observable
final class AppModel {
    static let shared = AppModel()

    let container: ModelContainer
    let router = AppRouter()
    let scheduler = SaunaWorkoutScheduler()
    let importer: WorkoutImporter

    var workoutTileReady = false
    var lastSync: Date? = UserDefaults.standard.object(forKey: WorkoutImporter.lastSyncKey) as? Date

    private init() {
        do {
            container = try ModelContainer(for: SaunaSession.self, Round.self)
        } catch {
            fatalError("Could not create the SwiftData store: \(error)")
        }
        importer = WorkoutImporter(context: container.mainContext)
        importer.onImport = { session in
            NotificationService.notifyWorkoutFound(session)
            Task { await AppModel.shared.scheduler.markCompleted(on: session.startedAt) }
        }
    }

    /// Runs on every launch, foreground or background.
    func launch() {
        importer.startObserving()
    }

    /// First-run permissions: Health, the Workout app tile, notifications. Safe to call again.
    func setUp() async {
        _ = await importer.requestAuthorization()
        if await scheduler.requestAuthorization() {
            await scheduler.ensureScheduled()
        }
        _ = await NotificationService.requestAuthorization()
        await sync()
    }

    /// The Sauna plan for Apple's "Add to Apple Watch" preview sheet. Asks for Health access first if needed.
    /// nil when WorkoutKit supports none of the candidate activity types.
    func saunaPreviewPlan() async -> WorkoutPlan? {
        await importer.requestAuthorizationIfNeeded()
        return scheduler.makePlan()
    }

    func sync() async {
        let authorized = await scheduler.isAuthorized()
        workoutTileReady = authorized && scheduler.activityType != nil
        if authorized { await scheduler.ensureScheduled() }
        await importer.importNew()
        lastSync = UserDefaults.standard.object(forKey: WorkoutImporter.lastSyncKey) as? Date
    }
}

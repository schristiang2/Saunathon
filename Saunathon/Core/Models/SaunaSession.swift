import Foundation
import SwiftData

/// Shared contract for every workstream. Only WS2 (domain) changes this file.
@Model
final class SaunaSession {
    enum Source: String, Codable {
        /// Imported from an Apple Watch workout via HealthKit.
        case watch
        /// Added by hand with the + button. History only, never leaderboard-eligible.
        case logged
    }

    @Attribute(.unique) var id: UUID
    /// HealthKit workout UUID. nil for logged sessions. Uniqueness is enforced by the importer.
    var healthKitWorkoutID: UUID?
    var startedAt: Date
    var endedAt: Date
    @Relationship(deleteRule: .cascade) var rounds: [Round]
    /// Beats per minute.
    var avgHR: Int?
    var maxHR: Int?
    /// Always stored in °F. nil when the user skipped the temperature.
    var temperatureF: Int?
    /// True when the user tapped Skip on Add temperature, so we stop asking.
    var temperatureSkipped: Bool = false
    var sourceRaw: String
    /// True only when every watch check passes (see docs/BUILD_SPEC.md).
    var watchVerified: Bool
    /// Names of the checks that failed, e.g. ["noHeartRate"].
    var verificationReasons: [String]
    var createdAt: Date

    var source: Source {
        get { Source(rawValue: sourceRaw) ?? .logged }
        set { sourceRaw = newValue.rawValue }
    }

    var duration: TimeInterval { endedAt.timeIntervalSince(startedAt) }

    /// An imported session still waiting for its temperature.
    var needsTemperature: Bool { source == .watch && temperatureF == nil && !temperatureSkipped }

    init(
        id: UUID = UUID(),
        healthKitWorkoutID: UUID? = nil,
        startedAt: Date,
        endedAt: Date,
        rounds: [Round] = [],
        avgHR: Int? = nil,
        maxHR: Int? = nil,
        temperatureF: Int? = nil,
        source: Source,
        watchVerified: Bool = false,
        verificationReasons: [String] = [],
        createdAt: Date = .now
    ) {
        self.id = id
        self.healthKitWorkoutID = healthKitWorkoutID
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.rounds = rounds
        self.avgHR = avgHR
        self.maxHR = maxHR
        self.temperatureF = temperatureF
        self.sourceRaw = source.rawValue
        self.watchVerified = watchVerified
        self.verificationReasons = verificationReasons
        self.createdAt = createdAt
    }
}

@Model
final class Round {
    var index: Int
    var startedAt: Date
    var endedAt: Date
    var avgHR: Int?

    init(index: Int, startedAt: Date, endedAt: Date, avgHR: Int? = nil) {
        self.index = index
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.avgHR = avgHR
    }
}

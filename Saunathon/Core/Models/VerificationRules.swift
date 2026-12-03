import Foundation

/// What we know about a workout when deciding if it could count for leaderboards later.
struct WorkoutEvidence {
    var productType: String?
    var wasUserEntered: Bool
    var heartRateAvailable: Bool
    var matchesPlan: Bool
    var isDuplicate: Bool
}

enum VerificationRules {
    static func evaluate(_ e: WorkoutEvidence) -> (verified: Bool, reasons: [String]) {
        var reasons: [String] = []
        if !(e.productType?.hasPrefix("Watch") ?? false) { reasons.append("notRecordedByWatch") }
        if e.wasUserEntered { reasons.append("userEntered") }
        if !e.heartRateAvailable { reasons.append("noHeartRate") }
        if !e.matchesPlan { reasons.append("notSaunathonWorkout") }
        if e.isDuplicate { reasons.append("duplicate") }
        return (reasons.isEmpty, reasons)
    }

    /// Sessions added with + are history only.
    static let loggedReasons = ["logged"]
}

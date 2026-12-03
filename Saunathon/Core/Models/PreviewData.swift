import Foundation
import SwiftData

/// In-memory sample data matching the design, for SwiftUI previews.
@MainActor
enum PreviewData {
    static let firstID = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!

    static let container: ModelContainer = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: SaunaSession.self, Round.self, configurations: config)
        let context = container.mainContext
        let samples: [(daysAgo: Int, temp: Int?, minutes: Int, rounds: Int, hr: Int?, source: SaunaSession.Source)] = [
            (0, nil, 22, 3, 114, .watch),
            (1, 185, 24, 3, 114, .watch),
            (3, 178, 18, 2, 109, .watch),
            (4, 190, 22, 3, 117, .watch),
            (5, 180, 15, 1, nil, .logged),
            (6, 176, 12, 1, 104, .watch),
            (7, 188, 25, 3, 119, .watch),
            (12, 182, 20, 2, 112, .watch),
            (40, 179, 19, 2, 110, .watch)
        ]
        for (i, s) in samples.enumerated() {
            let start = Calendar.current.date(byAdding: .day, value: -s.daysAgo, to: .now)!.addingTimeInterval(-3600)
            let end = start.addingTimeInterval(TimeInterval(s.minutes * 60))
            let step = TimeInterval(s.minutes * 60 / max(s.rounds, 1))
            let rounds = (0..<s.rounds).map { r in
                Round(index: r + 1, startedAt: start.addingTimeInterval(step * Double(r)), endedAt: start.addingTimeInterval(step * Double(r + 1)), avgHR: s.hr)
            }
            let session = SaunaSession(
                id: i == 0 ? firstID : UUID(),
                startedAt: start,
                endedAt: end,
                rounds: rounds,
                avgHR: s.hr,
                maxHR: s.hr.map { $0 + 18 },
                temperatureF: s.temp,
                source: s.source,
                watchVerified: s.source == .watch,
                verificationReasons: s.source == .logged ? VerificationRules.loggedReasons : []
            )
            context.insert(session)
        }
        return container
    }()
}

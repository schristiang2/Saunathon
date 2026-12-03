import Foundation
import Testing
@testable import Saunathon

struct SaunaSessionTests {
    @Test func loggedSessionsAreNeverVerifiedByDefault() {
        let start = Date(timeIntervalSince1970: 0)
        let session = SaunaSession(startedAt: start, endedAt: start.addingTimeInterval(900), temperatureF: 180, source: .logged)
        #expect(session.source == .logged)
        #expect(session.watchVerified == false)
        #expect(session.duration == 900)
    }
}

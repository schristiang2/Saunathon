import SwiftUI
import SwiftData

@main
struct SaunathonApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
                .tint(.orange)
        }
        .modelContainer(for: [SaunaSession.self, Round.self])
    }
}

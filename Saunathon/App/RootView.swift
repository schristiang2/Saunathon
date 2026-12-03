import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app
    @AppStorage("didRunSetup") private var didRunSetup = false

    var body: some View {
        TabView {
            Tab("Sessions", systemImage: "flame") {
                SessionsView()
            }
            Tab("Stats", systemImage: "chart.bar") {
                StatsView()
            }
            Tab("More", systemImage: "ellipsis") {
                MoreView()
            }
        }
        .task {
            if !didRunSetup {
                await app.setUp()
                didRunSetup = true
            } else {
                await app.sync()
            }
        }
    }
}

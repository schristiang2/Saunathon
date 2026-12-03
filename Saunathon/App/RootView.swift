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
        .tabViewStyle(.sidebarAdaptable)
        .duoSidebarOnInnerDisplay()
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

extension View {
    /// On iPhone Duo's inner display (regular width and height) show tabs as a sidebar.
    /// `defaultTabBarPlacement` needs the iOS 27 SDK (Xcode 27+).
    @ViewBuilder
    func duoSidebarOnInnerDisplay() -> some View {
        if #available(iOS 27.0, *) {
            self.defaultTabBarPlacement(.sidebar)
        } else {
            self
        }
    }
}

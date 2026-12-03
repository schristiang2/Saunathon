import SwiftUI
import WorkoutKit

struct RootView: View {
    @Environment(AppModel.self) private var app
    @AppStorage("didRunSetup") private var didRunSetup = false
    @AppStorage("didOfferSaunaPreview") private var didOfferSaunaPreview = false
    @State private var saunaPlan: WorkoutPlan?
    @State private var showingSaunaPreview = false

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
        .background {
            if let saunaPlan {
                Color.clear.workoutPreview(saunaPlan, isPresented: $showingSaunaPreview)
            }
        }
        .task {
            if !didRunSetup {
                // Build the plan before setup so the preview modifier is in place before isPresented flips.
                if !didOfferSaunaPreview { saunaPlan = app.scheduler.makePlan() }
                await app.setUp()
                didRunSetup = true
                // End of first-run setup: offer Apple's "Add to Apple Watch" sheet once.
                if saunaPlan != nil, await app.saunaPreviewPlan() != nil {
                    didOfferSaunaPreview = true
                    showingSaunaPreview = true
                }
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

import SwiftUI

/// Three tabs, as in the V3 Glass design. WS5 replaces the placeholders with the real screens.
struct RootView: View {
    var body: some View {
        TabView {
            Tab("Sessions", systemImage: "flame") {
                NavigationStack { Text("Sessions").navigationTitle("Sessions") }
            }
            Tab("Stats", systemImage: "chart.bar") {
                NavigationStack { Text("Stats").navigationTitle("Stats") }
            }
            Tab("More", systemImage: "ellipsis") {
                NavigationStack { Text("More").navigationTitle("More") }
            }
        }
    }
}

#Preview {
    RootView().preferredColorScheme(.dark)
}

import SwiftUI
import SwiftData

struct SessionsView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppRouter.self) private var router
    @Query(sort: \SaunaSession.startedAt, order: .reverse) private var sessions: [SaunaSession]
    @AppStorage("temperatureUnit") private var unitRaw = TemperatureUnit.fahrenheit.rawValue
    @State private var showingAddLogged = false

    private var unit: TemperatureUnit { TemperatureUnit(rawValue: unitRaw) ?? .fahrenheit }

    private var weekSummary: String {
        let cal = StatsCalculator.calendar()
        let snaps = sessions.map(\.snapshot)
        let week = StatsCalculator.interval(for: .week, containing: .now, calendar: cal)
        let minutes = Int((StatsCalculator.summary(.week, interval: week, sessions: snaps, calendar: cal).totalSeconds / 60).rounded())
        let streak = StreakCalculator.current(snaps, calendar: cal)
        return "\(minutes) min · \(streak)-day streak"
    }

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedID: UUID?

    private var selected: SaunaSession? { sessions.first { $0.id == selectedID } }

    var body: some View {
        @Bindable var router = router
        Group {
            if horizontalSizeClass == .regular {
                // iPhone Duo inner display: list + detail side by side.
                NavigationSplitView {
                    sessionList(selection: $selectedID)
                } detail: {
                    if let selected {
                        SessionDetailView(session: selected, unit: unit)
                    } else {
                        ContentUnavailableView("Pick a session", systemImage: "flame", description: Text("Its temperature, rounds and heart rate show here."))
                    }
                }
            } else {
                NavigationStack {
                    sessionList(selection: nil)
                        .navigationDestination(for: UUID.self) { id in
                            if let session = sessions.first(where: { $0.id == id }) {
                                SessionDetailView(session: session, unit: unit)
                            }
                        }
                }
            }
        }
        .sheet(isPresented: $showingAddLogged) { AddLoggedSessionView() }
        .sheet(item: $router.addTemperature) { ref in
            AddTemperatureView(sessionID: ref.id)
        }
    }

    @ViewBuilder
    private func sessionList(selection: Binding<UUID?>?) -> some View {
        List(selection: selection) {
            if let pending = sessions.first(where: \.needsTemperature) {
                Section {
                    Button {
                        router.openAddTemperature(pending.id)
                    } label: {
                        FoundBanner(session: pending)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }
            Section {
                if sessions.isEmpty {
                    ContentUnavailableView(
                        "No saunas yet",
                        systemImage: "flame",
                        description: Text("On Apple Watch, open Workout and tap Sauna in the Saunathon section.")
                    )
                }
                ForEach(sessions) { session in
                    if selection == nil {
                        NavigationLink(value: session.id) {
                            SessionRow(session: session, unit: unit)
                        }
                    } else {
                        SessionRow(session: session, unit: unit).tag(session.id)
                    }
                }
                .onDelete(perform: delete)
            } header: {
                HStack(spacing: 8) {
                    Text("This week").font(.title3.bold()).foregroundStyle(.primary)
                    Text(weekSummary).font(.subheadline).foregroundStyle(.secondary)
                }
                .textCase(nil)
            }
        }
        .listStyle(.plain)
        .navigationTitle("Sessions")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton() }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAddLogged = true } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Add a session by hand")
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets { context.delete(sessions[index]) }
        try? context.save()
    }
}

private struct FoundBanner: View {
    let session: SaunaSession

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "flame.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.black)
                .frame(width: 36, height: 36)
                .background(Circle().fill(.orange))
            VStack(alignment: .leading, spacing: 2) {
                Text("Sauna workout found").font(.headline)
                Text("\(session.startedAt.formatted(.relative(presentation: .named))) · add the temperature")
                    .font(.footnote)
                    .foregroundStyle(.orange.opacity(0.85))
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(.orange)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18).fill(.orange.opacity(0.16)))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.orange.opacity(0.35)))
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }
}

struct SessionRow: View {
    let session: SaunaSession
    let unit: TemperatureUnit

    private var detail: String {
        let minutes = Int((session.duration / 60).rounded())
        if session.source == .logged { return "\(minutes) min · history only" }
        var parts: [String] = []
        let rounds = session.rounds.count
        if rounds > 0 { parts.append(rounds == 1 ? "1 round" : "\(rounds) rounds") }
        parts.append("\(minutes) min")
        if let hr = session.avgHR { parts.append("\(hr) bpm") }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    if let f = session.temperatureF {
                        Text("\(unit.display(fromFahrenheit: f))")
                            .font(.system(size: 54, weight: .ultraLight))
                            .monospacedDigit()
                        Text(unit.symbol).font(.system(size: 26, weight: .light)).foregroundStyle(.secondary)
                    } else {
                        Text("--").font(.system(size: 54, weight: .ultraLight))
                        Text(unit.symbol).font(.system(size: 26, weight: .light)).foregroundStyle(.secondary)
                    }
                }
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Text(session.startedAt.formatted(.dateTime.weekday(.abbreviated)))
                    .font(.subheadline)
                SourceBadge(source: session.source)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

/// Grey capsule under the day: Watch for imported sessions, Logged for ones added with +.
struct SourceBadge: View {
    let source: SaunaSession.Source

    var body: some View {
        Label(source == .watch ? "Watch" : "Logged", systemImage: source == .watch ? "applewatch" : "pencil")
            .font(.caption.weight(.semibold))
            .labelStyle(BadgeLabelStyle())
            .foregroundStyle(.secondary)
            .padding(.horizontal, 8)
            .frame(height: 22)
            .background(Capsule().fill(Color(.secondarySystemBackground)))
    }
}

private struct BadgeLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon.imageScale(.small)
            configuration.title
        }
    }
}

#Preview {
    SessionsView()
        .environment(AppRouter())
        .modelContainer(PreviewData.container)
        .preferredColorScheme(.dark)
}

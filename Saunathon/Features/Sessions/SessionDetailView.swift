import SwiftUI
import SwiftData

/// Right-hand column on iPhone Duo's inner display (and any regular-width layout).
struct SessionDetailView: View {
    let session: SaunaSession
    let unit: TemperatureUnit
    @Environment(AppRouter.self) private var router

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(session.temperatureF.map { "\(unit.display(fromFahrenheit: $0))" } ?? "--")
                        .font(.system(size: 96, weight: .ultraLight))
                        .monospacedDigit()
                    Text(unit.symbol).font(.system(size: 40, weight: .light)).foregroundStyle(.secondary)
                    Spacer()
                    SourceBadge(source: session.source)
                }

                Text(session.startedAt.formatted(date: .complete, time: .shortened))
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Grid(alignment: .leading, horizontalSpacing: 32, verticalSpacing: 12) {
                    GridRow {
                        Metric(title: "Time in heat", value: StatsCalculator.clock(session.duration))
                        Metric(title: "Rounds", value: "\(max(session.rounds.count, 1))")
                    }
                    GridRow {
                        Metric(title: "Avg heart rate", value: session.avgHR.map { "\($0) bpm" } ?? "—")
                        Metric(title: "Max heart rate", value: session.maxHR.map { "\($0) bpm" } ?? "—")
                    }
                }

                if session.rounds.count > 1 {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Rounds").font(.headline).padding(.bottom, 8)
                        ForEach(session.rounds.sorted { $0.index < $1.index }) { round in
                            HStack {
                                Text("Round \(round.index)")
                                Spacer()
                                Text(StatsCalculator.clock(round.endedAt.timeIntervalSince(round.startedAt)))
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                            }
                            .frame(height: 44)
                            Divider()
                        }
                    }
                }

                if session.source == .watch {
                    Button(session.temperatureF == nil ? "Add temperature" : "Change temperature") {
                        router.openAddTemperature(session.id)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.orange)
                } else {
                    Text("Logged by hand. History only, won't count toward gym leaderboards.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(24)
            .frame(maxWidth: 720, alignment: .leading)
        }
        .navigationTitle(session.startedAt.formatted(.dateTime.weekday(.wide)))
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct Metric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            Text(value).font(.title2).monospacedDigit()
        }
    }
}

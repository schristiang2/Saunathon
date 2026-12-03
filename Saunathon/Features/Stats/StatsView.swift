import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Query(sort: \SaunaSession.startedAt) private var sessions: [SaunaSession]
    @AppStorage("temperatureUnit") private var unitRaw = TemperatureUnit.fahrenheit.rawValue
    @State private var range: StatsRange = .week
    @State private var page: Int = 0

    private var unit: TemperatureUnit { TemperatureUnit(rawValue: unitRaw) ?? .fahrenheit }
    private var calendar: Calendar { StatsCalculator.calendar() }
    private var snapshots: [SessionSnapshot] { sessions.map(\.snapshot) }

    private var summaries: [PeriodSummary] {
        StatsCalculator.availablePeriods(range, sessions: snapshots, calendar: calendar).map {
            StatsCalculator.summary(range, interval: $0, sessions: snapshots, calendar: calendar)
        }
    }

    var body: some View {
        let all = summaries
        let index = min(max(page, 0), max(all.count - 1, 0))
        let current = all.isEmpty ? nil : all[index]
        let maxMinutes = max(all.flatMap(\.buckets).map(\.minutes).max() ?? 0, 10)

        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    Picker("Range", selection: $range) {
                        ForEach(StatsRange.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding(.top, 8)

                    VStack(spacing: 6) {
                        Text(current?.title ?? "").font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
                        Text(StatsCalculator.clock(current?.totalSeconds ?? 0))
                            .font(.system(size: 76, weight: .ultraLight))
                            .monospacedDigit()
                            .minimumScaleFactor(0.6)
                            .lineLimit(1)
                        Text("in the heat · \(current?.sessionCount ?? 0) sessions")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding(.top, 22)

                    TabView(selection: $page) {
                        ForEach(Array(all.enumerated()), id: \.offset) { i, summary in
                            Chart(summary.buckets) { bucket in
                                BarMark(
                                    x: .value("Period", bucket.label),
                                    y: .value("Minutes", bucket.minutes)
                                )
                                .foregroundStyle(bucket.minutes > 0 ? Color.orange : Color(white: 0.2))
                                .cornerRadius(5)
                            }
                            .chartYScale(domain: 0...maxMinutes)
                            .chartYAxis(.hidden)
                            .padding(.horizontal, 4)
                            .padding(.bottom, all.count > 1 ? 36 : 8)
                            .tag(i)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: all.count > 1 ? .always : .never))
                    .frame(height: 200)
                    .padding(.top, 16)
                    .accessibilityLabel("Minutes in the heat. Swipe for earlier periods.")

                    VStack(spacing: 0) {
                        StatRow(title: "Avg temperature", value: current?.averageTemperatureF.map { "\(unit.display(fromFahrenheit: $0))\(unit.symbol)" } ?? "—")
                        StatRow(title: "Longest session", value: "\(Int(((current?.longestSeconds ?? 0) / 60).rounded())) min")
                        StatRow(title: "Current streak", value: days(StreakCalculator.current(snapshots, calendar: calendar)))
                        StatRow(title: "Best streak", value: days(StreakCalculator.best(snapshots, calendar: calendar)))
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 16)
            }
            .navigationTitle("Stats")
            .onAppear { page = max(all.count - 1, 0) }
            .onChange(of: range) { _, _ in page = max(summaries.count - 1, 0) }
            .onChange(of: sessions.count) { _, _ in page = max(summaries.count - 1, 0) }
        }
    }

    private func days(_ n: Int) -> String { n == 1 ? "1 day" : "\(n) days" }
}

private struct StatRow: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                Spacer()
                Text(value).monospacedDigit()
            }
            .frame(height: 46)
            Divider()
        }
    }
}

#Preview {
    StatsView()
        .modelContainer(PreviewData.container)
        .preferredColorScheme(.dark)
}

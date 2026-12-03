import SwiftUI
import SwiftData

/// Timer-style screen for setting the sauna's temperature after a workout.
struct AddTemperatureView: View {
    let sessionID: UUID

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var matches: [SaunaSession]
    @AppStorage("temperatureUnit") private var unitRaw = TemperatureUnit.fahrenheit.rawValue
    @State private var unit: TemperatureUnit = .fahrenheit
    @State private var value: Int = 185
    @State private var loaded = false

    init(sessionID: UUID) {
        self.sessionID = sessionID
        _matches = Query(filter: #Predicate<SaunaSession> { $0.id == sessionID })
    }

    private var session: SaunaSession? { matches.first }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 15, weight: .bold)).frame(width: 44, height: 44)
                }
                .buttonStyle(.glass)
                .clipShape(Circle())
                .accessibilityLabel("Close")
                Spacer()
            }
            Text(session?.source == .logged ? "Sauna session" : "Sauna workout found")
                .font(.system(size: 28, weight: .bold))
                .padding(.top, 8)
            if let session {
                Text(summary(session)).font(.subheadline).foregroundStyle(.secondary).padding(.top, 4)
            }

            HStack(spacing: 0) {
                Picker("Temperature", selection: $value) {
                    ForEach(Array(unit.range), id: \.self) { Text("\($0)").tag($0) }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)
                Picker("Unit", selection: $unit) {
                    ForEach(TemperatureUnit.allCases) { Text($0.symbol).tag($0) }
                }
                .pickerStyle(.wheel)
                .frame(width: 110)
            }
            .padding(.top, 20)
            .onChange(of: unit) { old, new in
                value = min(max(old.convert(value, to: new), new.range.lowerBound), new.range.upperBound)
                unitRaw = new.rawValue
            }

            HStack {
                CircleButton(title: "Skip", tint: Color(white: 0.2), textColor: .white) { skip() }
                Spacer()
                CircleButton(title: "Save", tint: Color.orange.opacity(0.25), textColor: .orange) { save() }
            }
            .padding(.horizontal, 4)
            .padding(.top, 24)

            VStack(spacing: 0) {
                InfoRow(title: "Recorded by", value: session?.source == .logged ? "Logged by hand" : "Apple Watch")
                Divider().padding(.leading, 16)
                InfoRow(title: "Gym leaderboard", value: "Coming soon")
            }
            .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemBackground)))
            .padding(.top, 30)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .onAppear(perform: load)
        .presentationDragIndicator(.visible)
    }

    private func summary(_ s: SaunaSession) -> String {
        var parts = [s.startedAt.formatted(date: .abbreviated, time: .shortened), StatsCalculator.clock(s.duration)]
        if s.rounds.count > 1 { parts.append("\(s.rounds.count) rounds") }
        if let hr = s.avgHR { parts.append("\(hr) bpm") }
        return parts.joined(separator: " · ")
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        unit = TemperatureUnit(rawValue: unitRaw) ?? .fahrenheit
        if let f = session?.temperatureF {
            value = unit.display(fromFahrenheit: f)
        } else {
            value = unit.defaultValue
        }
    }

    private func save() {
        guard let session else { dismiss(); return }
        session.temperatureF = unit.toFahrenheit(value)
        session.temperatureSkipped = false
        try? context.save()
        NotificationService.clear(session.id)
        dismiss()
    }

    private func skip() {
        if let session {
            session.temperatureSkipped = true
            try? context.save()
            NotificationService.clear(session.id)
        }
        dismiss()
    }
}

private struct CircleButton: View {
    let title: String
    let tint: Color
    let textColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.body.weight(.semibold))
                .foregroundStyle(textColor)
                .frame(width: 84, height: 84)
                .background(Circle().fill(tint))
                .overlay(Circle().stroke(tint, lineWidth: 2).padding(-5))
        }
        .buttonStyle(.plain)
    }
}

private struct InfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
    }
}

#Preview {
    AddTemperatureView(sessionID: PreviewData.firstID)
        .modelContainer(PreviewData.container)
        .preferredColorScheme(.dark)
}

import SwiftUI
import SwiftData

/// Sheet behind the + button. Sessions added here are "Logged": history only, never leaderboard-eligible.
struct AddLoggedSessionView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @AppStorage("temperatureUnit") private var unitRaw = TemperatureUnit.fahrenheit.rawValue

    @State private var start = Date.now.addingTimeInterval(-20 * 60)
    @State private var minutes = 15
    @State private var temperature = 185

    private var unit: TemperatureUnit { TemperatureUnit(rawValue: unitRaw) ?? .fahrenheit }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Started", selection: $start, in: ...Date.now)
                    Stepper("\(minutes) min", value: $minutes, in: 1...120)
                    Picker("Temperature", selection: $temperature) {
                        ForEach(Array(unit.range), id: \.self) { Text("\($0)\(unit.symbol)").tag($0) }
                    }
                } footer: {
                    Text("Sessions you add by hand are marked Logged and won't count toward gym leaderboards.")
                }
            }
            .navigationTitle("Add session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save", action: save).bold() }
            }
            .onAppear { temperature = unit.defaultValue }
        }
        .presentationDetents([.medium])
    }

    private func save() {
        let end = start.addingTimeInterval(TimeInterval(minutes * 60))
        let session = SaunaSession(
            startedAt: start,
            endedAt: end,
            rounds: [Round(index: 1, startedAt: start, endedAt: end)],
            temperatureF: unit.toFahrenheit(temperature),
            source: .logged,
            watchVerified: false,
            verificationReasons: VerificationRules.loggedReasons
        )
        context.insert(session)
        try? context.save()
        dismiss()
    }
}

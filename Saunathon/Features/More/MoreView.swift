import SwiftUI
import UIKit
import OSLog
import WorkoutKit

private let previewLog = Logger(subsystem: "com.synergycreative.saunathon", category: "WorkoutPreview")

struct MoreView: View {
    @Environment(AppModel.self) private var app
    @AppStorage("temperatureUnit") private var unitRaw = TemperatureUnit.fahrenheit.rawValue
    @State private var showingAbout = false
    @State private var syncing = false
    @State private var saunaPlan: WorkoutPlan?
    @State private var planUnavailable = false
    @State private var preparingPreview = false
    @State private var showingPreview = false

    private let comingSoon: [(mark: String, name: String)] = [
        ("G", "Garmin"), ("W", "Wear OS"), ("W", "WHOOP"), ("O", "Oura"), ("P", "Polar"), ("C", "COROS")
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Apple") {
                    HStack(spacing: 12) {
                        HealthIcon()
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Apple Health")
                            Text(syncNote).font(.footnote).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(syncing ? "Syncing…" : "Sync") {
                            Task {
                                syncing = true
                                await app.sync()
                                syncing = false
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.capsule)
                        .controlSize(.small)
                        .disabled(syncing)
                    }

                    HStack(spacing: 12) {
                        IconTile(systemName: "applewatch", background: .black, border: true)
                        Text("Sauna workout on Apple Watch")
                        Spacer()
                        if app.workoutTileReady {
                            Text("On").foregroundStyle(.secondary)
                        } else {
                            Button("Set up") { Task { await app.setUp() } }
                        }
                    }

                    HStack(spacing: 12) {
                        IconTile(systemName: "plus", background: .orange)
                        Text("Add Sauna to Apple Watch")
                        Spacer()
                        Button("Add") { Task { await presentPreview() } }
                            .disabled(preparingPreview)
                    }
                    .disabled(planUnavailable)

                    Picker(selection: $unitRaw) {
                        ForEach(TemperatureUnit.allCases) { Text($0.symbol).tag($0.rawValue) }
                    } label: {
                        HStack(spacing: 12) {
                            IconTile(systemName: "thermometer.medium", background: .orange)
                            Text("Temperature unit")
                        }
                    }
                }

                Section("Other wearables") {
                    ForEach(comingSoon, id: \.name) { item in
                        HStack(spacing: 12) {
                            Text(item.mark)
                                .font(.footnote.bold())
                                .foregroundStyle(.white)
                                .frame(width: 30, height: 30)
                                .background(RoundedRectangle(cornerRadius: 8).fill(Color(white: 0.28)))
                            Text(item.name)
                            Spacer()
                            Text("Coming soon").foregroundStyle(.secondary)
                        }
                        .opacity(0.45)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .navigationTitle("More")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAbout = true } label: { Image(systemName: "info.circle") }
                        .accessibilityLabel("About Saunathon")
                }
            }
            .sheet(isPresented: $showingAbout) { AboutSheet() }
            .background {
                if let saunaPlan {
                    Color.clear.workoutPreview(saunaPlan, isPresented: $showingPreview)
                }
            }
            .task {
                // Build the plan up front so the preview modifier is in place before Add flips isPresented.
                saunaPlan = app.scheduler.makePlan()
                planUnavailable = saunaPlan == nil
            }
        }
    }

    private func presentPreview() async {
        preparingPreview = true
        defer { preparingPreview = false }
        previewLog.info("Add tapped; plan ready: \(saunaPlan != nil)")
        guard await app.saunaPreviewPlan() != nil, saunaPlan != nil else {
            previewLog.error("No Sauna plan; preview not shown")
            planUnavailable = true
            return
        }
        previewLog.info("Presenting workout preview")
        showingPreview = true
    }

    private var syncNote: String {
        guard let date = app.lastSync else { return "Not synced yet" }
        return "Last synced \(date.formatted(.relative(presentation: .named)))"
    }
}

/// Apple's Health icon if it's been added to the asset catalog as "AppleHealthIcon" (kept out of the public repo), else a stand-in.
private struct HealthIcon: View {
    var body: some View {
        if let image = UIImage(named: "AppleHealthIcon") {
            Image(uiImage: image)
                .resizable()
                .frame(width: 30, height: 30)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            Image(systemName: "heart.fill")
                .font(.system(size: 17))
                .foregroundStyle(Color(red: 1, green: 0.18, blue: 0.33))
                .frame(width: 30, height: 30)
                .background(RoundedRectangle(cornerRadius: 8).fill(.white))
        }
    }
}

private struct IconTile: View {
    let systemName: String
    let background: Color
    var border = false

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 30, height: 30)
            .background(RoundedRectangle(cornerRadius: 8).fill(background))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(white: 0.3), lineWidth: border ? 0.5 : 0))
    }
}

struct AboutSheet: View {
    @Environment(\.dismiss) private var dismiss

    private var version: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let b = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "Version \(v) (\(b))"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 14, weight: .bold)).frame(width: 44, height: 44)
                }
                .buttonStyle(.glass)
                .clipShape(Circle())
                .accessibilityLabel("Close")
            }
            Text("Saunathon").font(.system(size: 28, weight: .bold))
            Text(version).font(.subheadline).foregroundStyle(.secondary).padding(.top, 2)
            VStack(alignment: .leading, spacing: 10) {
                Text("Designed and built by Christian Gibson.")
                Text("Made by Synergy Creative Group.")
                Text("Thanks to Thomas for [Thomas's role].")
            }
            .font(.body)
            .foregroundStyle(.primary.opacity(0.9))
            .padding(.top, 20)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .presentationDetents([.height(300)])
        .presentationDragIndicator(.visible)
    }
}

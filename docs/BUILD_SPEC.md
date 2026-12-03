# Saunathon V1 build spec

V1 is an iPhone-only app (iOS 26, SwiftUI) in the V3 Glass design. It adds a "Sauna" workout to the Apple Watch Workout app with WorkoutKit, imports finished workouts from HealthKit, and shows sessions and stats. V1 has **no** Saunathon watch app, server, accounts or leaderboards.

## How a user logs a sauna

Workout app on the watch › Saunathon section › Sauna › Start. Apple's app records time and heart rate. When it ends, the iPhone app is woken, imports the workout, and posts "Sauna workout found". The user sets the temperature and saves, or skips.

No watch app is needed for the tile: WorkoutKit syncs scheduled workouts from the iPhone into the Workout app under the app's name and icon.

## In scope

- **Setup:** HealthKit read (workouts, heart rate), WorkoutKit authorization and a rolling schedule of "Sauna" custom workouts (`CustomWorkout` with `displayName: "Sauna"`, open work steps = rounds, open recovery steps = cool-downs), notification permission.
- **Import:** `HKObserverQuery` with background delivery, `HKAnchoredObjectQuery` with a saved anchor, heart-rate stats, sauna matching, the notification.
- **Sessions screen:** list with large temperatures. Each row has a **Watch** badge (imported) or a **Logged** badge (added with +, history only). "Sauna workout found" banner on top.
- **Add temperature screen:** wheel picker, °F/°C, Skip and Save, "Recorded by" and "Gym leaderboard: Coming soon" rows.
- **Stats screen:** Week / Month / Year. The chart pages sideways between earlier periods that have data. Total time, sessions, average temperature, longest session, streaks.
- **More screen:** Apple Health (Sync), Sauna workout on Apple Watch (setup status), Temperature unit. "Other wearables" rows greyed out as Coming soon (Garmin, Wear OS, WHOOP, Oura, Polar, COROS). Info button (top right) opens a short About sheet at the bottom: credits as text, nothing to buy.
- **Leaderboard groundwork:** `watchVerified` and `verificationReasons` on every session; `FeatureFlags.leaderboardsEnabled = false`.

## iPhone Duo

Built with the iOS 27.1 SDK (Xcode 27.1+) so the app resizes edge to edge on both displays.

- Outer display: same as any iPhone (compact width).
- Inner display (regular width and height): tabs become a sidebar (`.tabViewStyle(.sidebarAdaptable)` + `.defaultTabBarPlacement(.sidebar)`), Sessions shows list + session detail side by side.
- Landscape supported for the tent pose; no `UIRequiresFullScreen`.
- Test poses in Xcode's Device Hub.

## Out of scope (V1.1 and later)

Saunathon watch app (wrist stats, temperature entry, complication), server and accounts, leaderboards, Android, Wear OS, Garmin and other wearables.

## Workstreams

WS6 (tip jar) was dropped from V1; numbering is kept so briefs stay stable.


| # | Workstream | Owns | Needs first | Done when |
| --- | --- | --- | --- | --- |
| 1 | WorkoutKit spike + service | `Core/WorkoutKit` | none | Sauna tile shows on a real watch; open questions answered in `docs/findings/workoutkit.md` |
| 2 | Data and domain | `Core/Models`, `Core/Stats` | none | unit tests pass |
| 3 | HealthKit import | `Core/HealthKit` | 2; matching rule from 1 | a test workout imports with the app in the background |
| 4 | Notifications and routing | `Core/Notifications` | 3 | tapping the notification opens the right session |
| 5 | UI | `Features/*` | 2 (mock data until 3) | screens match the design |
| 7 | Integration and QA | `App/`, wiring | 1–5 | full flow works on device, TestFlight build uploaded |

Briefs: [docs/agents](agents).

## Shared model

`SaunaSession` (see `Saunathon/Core/Models/SaunaSession.swift`):

| Field | Type | Notes |
| --- | --- | --- |
| `id` | UUID | |
| `healthKitWorkoutID` | UUID? | nil for Logged sessions |
| `startedAt`, `endedAt` | Date | |
| `rounds` | [Round] | start, end, avgHR |
| `avgHR`, `maxHR` | Int? | bpm |
| `temperatureF` | Int? | always stored in °F; nil if skipped |
| `source` | `watch` / `logged` | |
| `watchVerified` | Bool | see checks below |
| `verificationReasons` | [String] | which checks failed |
| `createdAt` | Date | |

### `watchVerified` is true only when every check passes

| Check | HealthKit signal |
| --- | --- |
| Recorded by an Apple Watch | `sourceRevision.productType` starts with "Watch" |
| Not typed in by hand | `HKMetadataKeyWasUserEntered` absent or false |
| Heart rate during the workout | HR samples between start and end, from the same watch |
| Started from Saunathon's Sauna workout | matches the scheduled plan (see open questions) |
| Not claimed twice | HealthKit workout UUID unique |

Logged sessions are never leaderboard-eligible.

## Repo layout

```
project.yml                 XcodeGen spec
Saunathon/App/              app entry, tab view, routing
Saunathon/Core/Models/      SwiftData models
Saunathon/Core/Stats/       stats, streaks, unit conversion
Saunathon/Core/HealthKit/   auth, import, verification
Saunathon/Core/WorkoutKit/  Sauna workout + schedule
Saunathon/Core/Notifications/
Saunathon/Features/{Sessions,AddTemperature,Stats,More}/
SaunathonTests/
docs/                       spec, agent briefs, findings
```

## Decisions

- iOS 26 minimum (native Liquid Glass).
- Temperatures stored in °F, converted for display.
- Apple section icons on More use Apple's official Health and Watch app icons. They are supplied locally and **not committed** (see `Saunathon/Resources/README.md`). Wearables use grey letter tiles, no logos.
- No tip jar in V1. If tips come back later, they must use in-app purchase (App Review has rejected external "Buy Me a Coffee" links).

## Open questions

- Which activity type WorkoutKit accepts for the Sauna custom workout (`.other` or `.mindAndBody`).
- Whether the saved `HKWorkout` shows it came from Saunathon's plan. If not: match on activity type and time window, and ask the user to confirm.
- How the rolling schedule appears in the Workout app.
- Thomas's role for the credits.
- Before leaderboards: does "workout started on the watch, watch left outside the hot room" count? Apple rates most Apple Watch models for 32–95°F ambient and Ultra for up to 130°F.

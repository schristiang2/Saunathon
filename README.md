# Saunathon

**Treat your sauna like training.** Saunathon logs every sauna session you do with Apple Watch. You add how hot it was, and it turns your time in the heat into streaks, weekly totals and history.

<p align="center">
  <img src="docs/screenshots/sessions.png" width="200" alt="Sessions: your sauna history, with this week's minutes and streak">
  <img src="docs/screenshots/add-temperature.png" width="200" alt="Add temperature after a sauna workout is found">
  <img src="docs/screenshots/stats.png" width="200" alt="Stats: time in the heat by week, month and year">
  <img src="docs/screenshots/more.png" width="200" alt="More: Apple Health sync, Apple Watch setup, temperature unit">
</p>

> **Status:** V1 in development, heading to TestFlight. Nothing to install yet.

## Why Saunathon

Regular sauna use is part of many people's training and recovery, but it's awkward to track. The Workout app on Apple Watch has no sauna workout. Health apps file sauna time under "Other", and nothing records how hot the room was. So people lose count of how often they go, for how long, and at what heat.

Saunathon aims to be the simplest way to build a sauna habit and keep it:

- **No new habit to learn.** Start a Sauna workout from the Workout app you already use. Saunathon doesn't need its own watch app.
- **It finds your session for you.** When you end the workout, the iPhone app picks it up from Apple Health and asks one question: how hot was it?
- **Progress you can see.** Heat minutes, rounds, heart rate, streaks, and totals by week, month and year.
- **Honest data.** Every session records whether Apple Watch tracked it or you logged it by hand. This lays the groundwork for future gym leaderboards, where only watch-tracked sessions will count.

## How it works

1. Open the **Workout** app on Apple Watch and tap **Sauna** in the Saunathon section.
2. Sit in the heat. Apple Watch records time and heart rate.
3. When you end the workout, Saunathon on your iPhone picks it up from Apple Health and asks how hot it was.
4. Check **Sessions** and **Stats** for history, streaks, and heat minutes by week, month and year.

The Sauna workout is added to Apple's Workout app with [WorkoutKit](https://developer.apple.com/documentation/workoutkit).

## Screens

| Screen | What it does |
| --- | --- |
| **Sessions** | Your sauna history, newest first, with this week's minutes and current streak. A banner shows workouts that still need a temperature. Each row shows temperature, rounds, duration, average heart rate, and a **Watch** or **Logged** badge. |
| **Add temperature** | Appears when a new sauna workout arrives from Apple Health, also from a notification. Pick the temperature in °F or °C, then save or skip. |
| **Stats** | Total time in the heat, paged by week, month or year, with a bar chart, average temperature, longest session, and current and best streaks. |
| **More** | Sync with Apple Health, set up the Sauna workout on Apple Watch, choose a temperature unit, and see which other wearables are coming. |

On iPhone Duo's inner display, tabs become a sidebar and Sessions shows list and detail side by side.

## V1 scope

- iPhone app, iOS 26, SwiftUI, Liquid Glass
- "Sauna" workout in the Apple Watch Workout app (WorkoutKit)
- Automatic import from Apple Health (HealthKit background delivery)
- Temperature entry (°F / °C), sessions list, stats with week / month / year paging
- Sessions added by hand are marked **Logged** and kept as history only
- Groundwork for future gym leaderboards: every session records whether a watch tracked it. Leaderboards are switched off.

Full spec: [docs/BUILD_SPEC.md](docs/BUILD_SPEC.md)

## Roadmap

| Phase | What ships |
| --- | --- |
| 1 | iPhone app + Workout app Sauna tile (this repo, now) |
| 2 | Saunathon watch app, backend, gyms, leaderboards (watch-tracked sessions only) |
| 3 | Garmin Connect IQ app |
| 4 | Android + Wear OS |
| 5 | Public launch |

## Building

The Xcode project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
brew install xcodegen
xcodegen generate
open Saunathon.xcodeproj
```

Requires Xcode 26 or later. HealthKit and WorkoutKit need a real iPhone and Apple Watch to test end to end. The UI runs in the simulator.

## Working on it with agents

The build is split into workstreams, each with its own brief in [docs/agents](docs/agents). Start with [docs/agents/README.md](docs/agents/README.md). What we've learned on real devices goes in [docs/findings](docs/findings).

## Design

V3 "Glass" screens: Sessions, Add temperature, Stats, More. See [design/README.md](design/README.md).

## Credits

- Designed and built by Christian Gibson
- Made by Synergy Creative Group
- Thanks to Thomas

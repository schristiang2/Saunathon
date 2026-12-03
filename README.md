# Saunathon

Track your sauna sessions from Apple Watch, add the temperature, and watch your heat minutes and streaks grow.

> **Status:** V1 in development. Nothing to install yet.

## How it works

1. Open the **Workout** app on Apple Watch and tap **Sauna** in the Saunathon section.
2. Sit in the heat. Apple Watch records time and heart rate.
3. When you end the workout, Saunathon on your iPhone picks it up from Apple Health and asks how hot it was.
4. Check **Sessions** and **Stats** for history, streaks, and heat minutes by week, month and year.

No Saunathon watch app is needed for this: the Sauna workout is added to Apple's Workout app with [WorkoutKit](https://developer.apple.com/documentation/workoutkit).

## V1 scope

- iPhone app, iOS 26, SwiftUI, Liquid Glass
- "Sauna" workout in the Apple Watch Workout app (WorkoutKit)
- Automatic import from Apple Health (HealthKit background delivery)
- Temperature entry (°F / °C), sessions list, stats with week / month / year paging
- Sessions added by hand are marked **Logged** and kept as history only
- Groundwork for future gym leaderboards: every session records whether it was tracked by a watch. Leaderboards are switched off.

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

Requires Xcode 26 and a real iPhone + Apple Watch to test HealthKit and WorkoutKit.

## Working on it with agents

The build is split into seven workstreams, each with its own brief in [docs/agents](docs/agents). Start with [docs/agents/README.md](docs/agents/README.md).

## Design

V3 "Glass" screens: Sessions, Add temperature, Stats, More. See [design/README.md](design/README.md).

## Credits

- Designed and built by Christian Gibson
- Made by Synergy Creative Group
- Thanks to Thomas

# WS1 · WorkoutKit spike + Sauna tile service

**Agent:** workoutkit-agent · **Owns:** `Saunathon/Core/WorkoutKit/`, `docs/findings/workoutkit.md` · **Needs first:** nothing

## Goal

Put a "Sauna" workout in the Apple Watch Workout app, under Saunathon's name and icon, from the iPhone app. Keep it there.

## Tasks

1. **Spike (do first, write findings):**
   - Check `CustomWorkout.supportsActivity(.other)` and `.mindAndBody`. Pick one; record why.
   - Build `CustomWorkout(activity:location: .indoor, displayName: "Sauna", warmup: nil, blocks: [IntervalBlock(steps: [work open goal, recovery open goal], iterations: N)], cooldown: nil)`. Confirm open-ended goals are accepted (`supportsGoal`).
   - Schedule with `WorkoutScheduler.shared` (`requestAuthorization()`, `schedule(_:at:)`). Record `maxAllowedScheduledWorkoutCount`.
   - On a real watch: does the tile show? After finishing it, does it stay, disappear, or show as complete?
   - Does the saved `HKWorkout` carry anything that identifies the plan (metadata, workout activities, events)? Record exactly what you see.
2. **`SaunaWorkoutScheduler` service:**
   - `func ensureScheduled() async` keeps the next few days filled up to the cap (one per day is enough unless the spike says otherwise).
   - `func markCompleted(on date: Date) async` calls `markComplete` after an import.
   - `var isAuthorized: Bool`, `func requestAuthorization() async -> Bool`, `static var isSupported: Bool`.
3. **Matching rule** for WS3: a pure function `SaunaWorkoutMatcher.isSauna(activityType:metadata:start:end:) -> Bool` based on what the spike found.

## Done when

- The tile shows on a real watch and stays available day to day.
- `docs/findings/workoutkit.md` answers every spike question.
- Service and matcher compile and the matcher has unit tests.

## Notes

- WorkoutKit is iOS 17+; we target iOS 26.
- Don't touch HealthKit import code; hand the matcher to WS3.

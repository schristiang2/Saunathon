# WS1 findings: WorkoutKit

First device run: 2026-12-03, iPhone Duo (iOS 27, Personal Team dev build `com.synergycreative.saunathon.dev`) and the paired Apple Watch.

| Question | Answer |
| --- | --- |
| Which activity type did `CustomWorkout.supportsActivity` accept first? (saved under `saunaActivityType` in UserDefaults) | `.other` (rawValue 3000), from the app log. It was saved on first launch, so whether the later candidates are supported wasn't logged. |
| Does the Sauna tile show in the Workout app's Saunathon section? | Not directly. A **Saunathon** section shows at the **top** of the Workout app but reads **"No workouts"**. The Sauna workouts are only reachable from the **⋯** button (top right) › **View More**. Seen after adding one with the More screen's "Add Sauna to Apple Watch" (`.workoutPreview`), alongside the scheduled ones. Unconfirmed why the section is empty: possibly scheduled workouts only show at their slot time (6:00 AM). |
| After finishing it, does the tile stay, disappear, or show as complete? | |
| `WorkoutScheduler.maxAllowedScheduledWorkoutCount` | |
| Does the saved `HKWorkout` carry anything identifying the plan (metadata, activities, events)? | |
| Are rounds recorded as `workoutActivities`? | |

## Preview sheet ("Add Sauna to Apple Watch")

- `.workoutPreview(plan, isPresented:)` must already be attached when `isPresented` turns true. Attaching it on a view that's inserted in the same update as the flip shows nothing. The app now builds the plan when the screen appears.
- The plan is saved to the watch through Apple's sheet, which then needs the watch to sync. The added workouts appear under ⋯ › View More, not as a tile in the Saunathon section.

## Changes the plan

The spec assumes the user taps **Workout › Saunathon › Sauna › Start**. On this device the user has to go through **⋯ › View More** instead, unless the empty section is explained by the schedule time. The onboarding copy and the More screen should say where to find it until that's resolved.

# WS3 · HealthKit import

**Agent:** healthkit-agent · **Owns:** `Saunathon/Core/HealthKit/` · **Needs first:** WS2 model and `VerificationRules`; `SaunaWorkoutMatcher` from WS1 (stub it until then)

## Goal

When a Sauna workout finishes on the watch, the iPhone app wakes, imports it once, and hands it to the notification layer.

## Tasks

1. `HealthAuthorization`: request read for `HKObjectType.workoutType()` and `heartRate`. No write access in V1.
2. `WorkoutImporter` (actor):
   - `HKObserverQuery` on workouts + `enableBackgroundDelivery(for:frequency: .immediate)`.
   - `HKAnchoredObjectQuery` with the anchor persisted (UserDefaults or a small file), so each workout is seen once.
   - For each new workout passing `SaunaWorkoutMatcher`: read start/end, workout events or activities for rounds if present, heart-rate stats (avg, max) from samples within the workout.
   - Build `WorkoutEvidence`, run `VerificationRules`, insert a `SaunaSession` (`source: .watch`, `temperatureF: nil`) through `SessionStore`.
   - Emit an `AsyncStream<SaunaSession.ID>` of newly imported sessions for WS4.
   - Call the observer completion handler every time, even on error.
3. "Sync" on the More screen: `func syncNow() async` runs the anchored query on demand.
4. Entitlements: HealthKit + background delivery are in `Saunathon.entitlements`; add usage strings if missing.

## Done when

With the app in the background, finishing a Sauna workout on a real watch creates exactly one session within a minute or two, and running Sync twice creates no duplicates.

## Notes

- Keep HealthKit calls behind a protocol so `WorkoutImporter` logic is unit-testable with fakes.

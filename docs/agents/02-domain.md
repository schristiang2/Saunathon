# WS2 · Data models, stats and streaks

**Agent:** domain-agent · **Owns:** `Saunathon/Core/Models/`, `Saunathon/Core/Stats/`, `SaunathonTests/` (domain tests) · **Needs first:** nothing

## Goal

The shared data model and all pure logic, fully unit-tested, so the UI and import can build on it.

## Tasks

1. Finish `SaunaSession` and `Round` (SwiftData `@Model`) as in the spec table. Keep field names exactly.
2. `TemperatureUnit` (`.fahrenheit`, `.celsius`) with conversion helpers; stored value is always °F, rounded to whole degrees.
3. `StatsCalculator`:
   - Periods: week (Mon–Sun, user's calendar), month, year.
   - For a period: total seconds in heat, session count, average temperature (ignore nil), longest session, per-bucket minutes (days for week, weeks for month, months for year).
   - `availablePeriods(for range:)` returns only periods that have at least one session, oldest first, ending with the current one.
4. `StreakCalculator`: current streak and best streak in days (a day counts if it has at least one session; today with no session yet does not break the streak).
5. `VerificationRules`: takes a `WorkoutEvidence` value (productType, wasUserEntered, hrSampleCount, matchesPlan, isDuplicate) and returns `(verified: Bool, reasons: [String])`. Logged sessions are always unverified with reason `"logged"`.
6. `SessionStore` protocol (fetch, insert, update temperature, delete) with a SwiftData implementation and an in-memory one for previews and tests.
7. `MockData` with the sessions shown in the design (185, 178, 190, 180 Logged, 176, 188 °F).

## Done when

All of the above have unit tests (streak edge cases across midnight and time zones, empty periods, °C rounding) and they pass.

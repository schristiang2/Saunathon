# WS7 · Integration, device QA, TestFlight

**Agent:** qa-agent, with Christian on a real iPhone + Apple Watch · **Owns:** `Saunathon/App/` wiring, `docs/QA.md` · **Needs first:** WS1–6 merged

## Goal

One build where the whole V1 flow works on real hardware, uploaded to TestFlight.

## Tasks

1. Wire the app: create the SwiftData container, `SessionStore`, `WorkoutImporter`, `SaunaWorkoutScheduler`, notification delegate, `AppRouter`, `TipJar`; swap UI mocks for real stores.
2. First-run setup: Health access → schedule Sauna workout → notifications (the three steps on the More screen's setup row).
3. Write `docs/QA.md` and run it on device:
   - Fresh install, setup, Sauna tile appears on the watch.
   - 5-minute Sauna workout with 2 rounds; notification arrives; temperature saves; session shows a **Watch** badge; stats update.
   - Skip temperature; session saves with no temperature.
   - Add a session with +; shows **Logged**; never verified.
   - Sync twice; no duplicates.
   - Stats paging with several weeks of data.
   - Tip sandbox purchase.
4. Archive and upload to TestFlight.

## Done when

Every QA item passes on device and a TestFlight build is available.

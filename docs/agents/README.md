# Agent workstreams

V1 is split into seven workstreams. Each has a brief in this folder that an agent can take on its own.

| # | Brief | Agent | Needs first | Can start now |
| --- | --- | --- | --- | --- |
| 1 | [01-workoutkit.md](01-workoutkit.md) | workoutkit-agent | none | yes |
| 2 | [02-domain.md](02-domain.md) | domain-agent | none | yes |
| 3 | [03-healthkit.md](03-healthkit.md) | healthkit-agent | 2, matching rule from 1 | after 2 |
| 4 | [04-notifications.md](04-notifications.md) | notifications-agent | 3 | after 3 |
| 5 | [05-ui.md](05-ui.md) | ui-agent | 2 (uses mock data until 3) | after 2's model lands |
| 6 | [06-tipjar.md](06-tipjar.md) | tipjar-agent | none | yes |
| 7 | [07-integration.md](07-integration.md) | qa-agent + Christian | 1–6 | last |

```
1 WorkoutKit ──┐
               ├─> 3 HealthKit ─> 4 Notifications ─┐
2 Domain ──────┤                                   ├─> 7 Integration
               └─> 5 UI ───────────────────────────┤
6 Tip jar ─────────────────────────────────────────┘
```

## Rules for every agent

1. Read [../BUILD_SPEC.md](../BUILD_SPEC.md) and your brief first.
2. Work on a branch named `ws<N>-<short-name>` (for example `ws2-domain`) and open a PR to `main`.
3. Only edit the folders your brief owns. Need a change elsewhere? Say so in the PR description.
4. `SaunaSession` in `Saunathon/Core/Models/SaunaSession.swift` is the shared contract. Only workstream 2 changes it; others ask.
5. Swift 6, SwiftUI, Swift Concurrency (`async`/`await`, actors). No third-party dependencies without asking.
6. Put pure logic behind protocols so it can be unit-tested without HealthKit or WorkoutKit.
7. Anything you learn that changes the plan goes in `docs/findings/<workstream>.md`.
8. The code can't be built in a Linux sandbox. Write code that compiles on Xcode 26, keep it small, and list anything you could not verify in the PR.

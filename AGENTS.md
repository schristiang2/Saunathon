# Notes for coding agents

- Read `docs/BUILD_SPEC.md`, then your brief in `docs/agents/`.
- Branch `ws<N>-<name>`, PR to `main`, only touch the folders your brief owns.
- `Saunathon/Core/Models/SaunaSession.swift` is the shared contract; only WS2 edits it.
- Swift (Swift 5 language mode for now, moving to Swift 6), SwiftUI, iOS 26, Swift Concurrency. No third-party packages without asking.
- Project is generated from `project.yml` with XcodeGen; never commit `*.xcodeproj`.
- Don't commit Apple brand icons; they go in `Saunathon/Resources/Private/` (git-ignored).
- Findings that change the plan go in `docs/findings/<workstream>.md`.

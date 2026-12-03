# WS4 · Notifications and deep links

**Agent:** notifications-agent · **Owns:** `Saunathon/Core/Notifications/`, routing types in `Saunathon/App/Route.swift` · **Needs first:** WS3's import stream

## Goal

"Sauna workout found" appears right after a sauna, and tapping it opens Add temperature for that session.

## Tasks

1. Request notification permission during setup.
2. On each imported session ID: post a local notification. Title "Sauna workout found", body like "Today, 6:14 PM · 22 min · add the temperature". Put the session ID in `userInfo`.
3. `UNUserNotificationCenterDelegate` that turns a tap into `Route.addTemperature(sessionID)`.
4. `Route` enum + an `@Observable AppRouter` the UI listens to. Also support a URL scheme `saunathon://session/<id>`.
5. If the user already added the temperature in the app, remove the pending/delivered notification.

## Done when

Tapping the notification from a cold start and from the background both land on the right session's Add temperature screen.

# Getting the first build onto TestFlight

You need: a Mac with Xcode 27.1 or later (iOS 27.1 SDK, for iPhone Duo), a paid Apple Developer account, Homebrew.

## 1. Generate and open the project (2 min)

```sh
git clone https://github.com/schristiang2/Saunathon.git
cd Saunathon
brew install xcodegen
xcodegen generate
open Saunathon.xcodeproj
```

## 2. Signing (3 min)

1. Select the **Saunathon** target › **Signing & Capabilities**.
2. Pick your **Team**. Keep "Automatically manage signing" on.
3. Bundle ID is `com.synergycreative.saunathon`. Change it here if you want another; it must be unique on the App Store.
4. Check **HealthKit** shows with **Background Delivery** ticked. If Xcode asks to register the capability, accept.

## 3. Optional: the real Health icon (1 min)

Drag `apple-health-icon.png` into `Resources/Assets.xcassets` and name the image set `AppleHealthIcon`. Don't commit it (the folder `Resources/Private/` is git-ignored if you keep a copy there). Without it, the More screen shows a stand-in heart.

## 4. Build on your iPhone first (5–10 min)

Plug in the iPhone, pick it as the run destination, press **Cmd+R**. Fix any compile errors (paste them to Claude). On first launch, allow Health, the Workout app access and notifications.

Check on the watch: **Workout** app › scroll to the **Saunathon** section › **Sauna** should be there.

Optional: in Xcode's Device Hub, run the iPhone Duo simulator and try the folded, open and tent poses.

## 5. App Store Connect record (3 min)

[appstoreconnect.apple.com](https://appstoreconnect.apple.com) › Apps › **+** › New App: iOS, name "Saunathon", bundle ID from step 2, SKU `saunathon`.

## 6. Archive and upload (5 min + processing)

1. Run destination: **Any iOS Device (arm64)**.
2. **Product › Archive**.
3. In the Organizer: **Distribute App › App Store Connect › Upload**.
4. Processing usually takes 5–30 minutes. Export compliance is pre-answered (`ITSAppUsesNonExemptEncryption = NO`).

## 7. TestFlight

App Store Connect › your app › **TestFlight** › add yourself under **Internal Testing**. Install from the TestFlight app on your iPhone.

## Known first-build limits

- The WorkoutKit spike (WS1) hasn't run on a device yet. The app tries `.other`, then `.mindAndBody`, `.preparationAndRecovery`, `.cooldown` and uses the first one WorkoutKit supports. Imported workouts are matched on that type and a 2-minute minimum.
- Rounds come from the workout's activities when Apple records them; otherwise a session shows as one round.
- Thomas's role in the About sheet is still a placeholder.
- The app icon is a placeholder flame.

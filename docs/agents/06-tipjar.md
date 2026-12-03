# WS6 · Tip jar (StoreKit 2)

**Agent:** tipjar-agent · **Owns:** `Saunathon/Core/TipJar/`, `Saunathon/Resources/Tips.storekit` · **Needs first:** nothing

## Goal

"Buy me a coffee" in the About sheet lets people leave a tip through Apple in-app purchase.

## Tasks

1. Three consumable products: `com.synergycreative.saunathon.tip.small` / `.medium` / `.large` (prices set in App Store Connect; placeholders in the StoreKit file).
2. `TipJar` (`@Observable`): load products, `purchase(_:)`, handle `.success` / `.userCancelled` / `.pending`, `finish()` transactions, listen to `Transaction.updates` at launch.
3. A small `TipSheet` view the About sheet presents: three options with localized prices and a thank-you state.
4. `Tips.storekit` configuration so it works in the simulator and Xcode without App Store Connect.

## Done when

A sandbox purchase of each tip succeeds and is finished; cancel and pending don't crash or double-charge.

## Notes

- Confirm the bundle ID prefix with Christian before creating products in App Store Connect.
- Check current App Store Review Guidelines for tipping before submitting.

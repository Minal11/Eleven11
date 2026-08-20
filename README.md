# Eleven11

Cross-platform affirmation app for **iPhone** and **Android**.

Phase 1 is offline-first: Today, Affirmations, 11:11 local notifications, and native Home Screen widgets. There is no backend, login, AI, wallpaper, or cloud sync.

## Recommended setup (what we chose)

**Bare React Native 0.87 + TypeScript**, not Expo Managed.

| Option | Verdict |
| --- | --- |
| Expo Managed | Rejected. It cannot host WidgetKit or Android app widgets. |
| Expo Prebuild / Dev Client | Possible, but `prebuild --clean` would wipe widget extensions unless we maintained config plugins. Extra risk for the most important Phase 1 requirement. |
| **Bare React Native** | **Chosen.** `ios/` and `android/` are first-class. WidgetKit and the Android App Widget live as normal native targets. |

Native widgets cannot run React Native. The JS app owns affirmations, settings, and selection. It writes a JSON snapshot. Each OS widget only renders and schedules updates.

The earlier SwiftUI iPhone app is preserved on branch `cursor/eleven11-phase1-6dd7` and in Git history. It is no longer the active implementation.

## Architecture

```
src/                 React Native UI, storage, notifications, selection
ios/Eleven11/        RN host + WidgetBridge.swift
ios/Eleven11Widget/  WidgetKit extension (renders snapshot only)
android/.../widget/  AppWidgetProvider + RemoteViews + WidgetBridgeModule
```

Local persistence: **AsyncStorage** (stable, no extra native store). Widget data is a separate JSON snapshot:

- iOS: App Group `group.com.eleven11.app` → `WidgetSnapshot.json`
- Android: app `filesDir/WidgetSnapshot.json` (same UID as the widget)

The snapshot contains ~24 hourly `{ date, text }` entries so selection logic stays in TypeScript.

Notifications: **Notifee** local timestamp triggers. No Firebase/push. All Together vs One by One (2-minute spacing). Sessions are stored so a notification tap opens the same set.

Android widgets use **AppWidgetProvider + RemoteViews** rather than Glance so we do not have to add Jetpack Compose to the React Native Gradle graph. The snapshot/update contract is the same if Glance is adopted later. A WorkManager hourly pass refreshes the view; Android still throttles widget updates.

## Requirements

- Node 22.11+
- Xcode 15+ (macOS) for iOS
- Android Studio / SDK for Android
- CocoaPods for iOS

## Install

```bash
npm install
```

### iOS

```bash
cd ios && bundle exec pod install && cd ..
npx react-native run-ios
```

Then in Xcode, for **Eleven11** and **Eleven11Widget**:

1. Set your Team / automatic signing.
2. Add the **App Groups** capability to both targets.
3. Enable `group.com.eleven11.app`.
4. If the bundle ID `com.eleven11.app` is taken, change the app and widget IDs together (`*.widget`) and keep `Shared` identifiers in:
   - `ios/Eleven11/Eleven11.entitlements`
   - `ios/Eleven11Widget/Eleven11Widget.entitlements`
   - `ios/Eleven11/WidgetBridge.swift`
   - `ios/Eleven11Widget/Eleven11Widget.swift`

Do **not** add Push Notifications. Local notifications are enough.

WidgetKit Lock Screen families are included where the system allows them. iOS still controls actual widget refresh.

### Android

```bash
npx react-native run-android
```

On Android 13+ grant notification permission from the Eleven11 screen. On Android 12+ exact 11:11 alarms may also require the system **Alarms & reminders** toggle. Delivery is not second-precise.

Add the widget from the launcher widget picker. The app cannot place it automatically.

## Product

Four tabs: **Today**, **Affirmations**, **Eleven11**, **Settings**.

- ~30 bundled default affirmations (read-only)
- Custom create / edit / delete
- Favorites
- Source: Defaults / Mine / Both (feeds Today, widgets, and 11:11)
- 11:11 AM / PM, 1–20 affirmations, All Together or One by One, sound on/off

Deep link: `eleven11://session/<id>`

## Manual steps this Linux environment cannot run

- `pod install` / Xcode build / iOS simulator
- Android emulator build if no SDK is configured
- Attaching an Apple Developer team and App Group on the developer portal

`npm test` and `npm run typecheck` can be run without Xcode.

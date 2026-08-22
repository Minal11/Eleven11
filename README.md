# Eleven11

A calm, offline **iPhone-only** affirmation app built with Swift and SwiftUI.

This branch restores the native Phase 1 implementation from `cursor/eleven11-phase1-6dd7` (`67c1f285941f79bfdf27423d982383e467692caa`). It is not a React Native or Android project.

Phase 1 includes:

- Today, Affirmations, Eleven11, and Settings
- About 30 bundled default affirmations
- Custom affirmation create / edit / delete
- Home Screen and Lock Screen widgets
- Local 11:11 notifications

The app is designed to be opened in **Xcode on a Mac**. This repository does not include a Linux or Android build.

## Requirements

- A Mac
- Xcode 15.4 or later
- iOS 17.0 or later
- An Apple Developer team for device installs and App Groups

## First commands on a Mac

From Terminal:

```bash
git clone https://github.com/Minal11/Eleven11.git
cd Eleven11
git checkout cursor/restore-swiftui-6dd7
open Eleven11.xcodeproj
```

If the repository is already cloned:

```bash
cd Eleven11
git fetch origin
git checkout cursor/restore-swiftui-6dd7
open Eleven11.xcodeproj
```

Do **not** run `npm install`, CocoaPods, Expo, or Android Studio. Open `Eleven11.xcodeproj` only.

## Open and run

1. In Xcode, select the **Eleven11** scheme (top-left scheme selector).
2. Choose an iPhone simulator, or a signed physical iPhone.
3. Complete the signing and App Groups steps below before the first device run.
4. Press **Product → Run** (⌘R).

## Required Xcode configuration

These capabilities are declared in the project, but you still need to enable them with your Apple team. They are **not** already configured on a developer account.

### 1. Signing

For both targets:

- **Eleven11**
- **Eleven11Widget**

set:

- **Team** to your Apple Developer team
- **Automatically manage signing**

If `com.eleven11.app` is not available, change both bundle identifiers together, for example:

- App: `com.yourname.eleven11`
- Widget: `com.yourname.eleven11.widget`

Keep the widget identifier as `<app-bundle-id>.widget`.

### 2. App Groups (required for the widget)

The app and widget share affirmations and settings through an App Group.

1. Select the **Eleven11** target.
2. Go to **Signing & Capabilities**.
3. Click **+ Capability** and add **App Groups**.
4. Enable this group:
   - `group.com.eleven11.app`
5. Repeat the same App Group on the **Eleven11Widget** target.

If you change the group identifier, also update `AppGroup.identifier` in `Shared/AppGroup.swift` and both entitlements files:

- `Eleven11/Eleven11.entitlements`
- `Eleven11Widget/Eleven11Widget.entitlements`

Without this App Group, the main app still runs, but the widget cannot see the user's affirmations or source preference.

### 3. Notifications

Do **not** add the Push Notifications capability.

Eleven11 uses on-device `UserNotifications` only. The first time the 11:11 feature is enabled, iOS will ask for notification permission.

### 4. Widgets

Xcode already includes the **Eleven11Widget** extension. You do not need to add another Widget Extension.

Users add the widget themselves through the iPhone widget picker. The in-app Settings screen explains this.

## Architecture

- **SwiftData** stores affirmations and 11:11 sessions, using the App Group container when available.
- **App Group JSON + UserDefaults** share the selected affirmation pool and settings with the widget.
- **WidgetKit** builds about 24 hourly timeline entries. iOS still controls actual refresh timing.
- **NotificationScheduler** owns 11:11 local notification scheduling.

All Together and One by One both freeze the selected affirmations into an `Eleven11Session` before scheduling. Tapping a notification opens that same stored session.

See the pull request description for a fuller design overview.

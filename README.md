# Track My Workouts

## What it is

Track My Workouts is a workout tracker for iPhone, iPad, Mac, Apple Watch, and Android.

It shows a daily readiness score from your health data. It helps you plan a workout, log sets and reps, and follow your progress over time.

The Apple app uses SwiftUI and the shared code in `Shared/`. The Android app uses Kotlin, Jetpack Compose, and Room.

## Features

- **Today:** readiness score, weekly training load, and quick start routines.
- **Workouts:** exercise library, routine builder, set logger, rest timer, and workout summary.
- **Recovery:** heart rate and HRV trends, plus a muscle recovery heatmap.
- **Apple Health:** reads heart rate, HRV, resting heart rate, sleep, and workouts. Saves completed workouts to Apple Health.
- **Apple Watch:** records workouts on the watch, with live heart rate zones and set logging. Syncs to the iPhone.
- **Widgets and Live Activities:** home screen and Lock Screen widgets, Dynamic Island, and a Live Activity for the active workout.
- **Membership:** subscriptions with StoreKit 2, a free trial, and Restore Purchases.
- **Android:** onboarding, Today, Workouts, Membership, saved workouts in Room, Health Connect data, and a home screen widget.

## Requirements

- macOS with Xcode 26 or later (iOS 16.2, watchOS 9.0, and Mac Catalyst).
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) to regenerate the Xcode project from `project.yml`.
- Apple ID and a development team for device builds with HealthKit, App Groups, and iCloud.
- Android: Android Studio or the Android SDK with build tools for API 36, and JDK 17 or later (JDK 21 works).
- An iPhone with iOS 16.2 or later, an Apple Watch with watchOS 9.0 or later, or an Android phone with Android 8.0 (API 26) or later.

## Download

There is no App Store or Play Store release yet.

- **Source:** download the code from the [Releases](../../releases) page or clone the repo.
- **Android APK:** build the debug APK with the Gradle command below. The file is at `android/app/build/outputs/apk/debug/app-debug.apk`.
- **Apple apps:** build from source with Xcode, as shown below.

## Build

### Generate the Xcode project

`project.yml` is the source of truth. Run this after you change files or settings:

```sh
xcodegen generate
```

### Mac (Mac Catalyst)

```sh
xcodebuild -project TrackMyWorkouts.xcodeproj -scheme TrackMyWorkouts \
  -configuration Debug \
  -destination 'platform=macOS,variant=Mac Catalyst' \
  CODE_SIGNING_ALLOWED=NO \
  SYMROOT=/tmp/tmw_sym_mac OBJROOT=/tmp/tmw_obj_mac build
```

The app is at `/tmp/tmw_sym_mac/Debug-maccatalyst/TrackMyWorkouts.app`.

Note: Live Activities use ActivityKit, and ActivityKit is not available on Mac Catalyst. The Mac build compiles them out and runs fully without Live Activities.

### iPhone and iPad

```sh
xcodebuild -project TrackMyWorkouts.xcodeproj -target TrackMyWorkouts \
  -configuration Debug -sdk iphoneos CODE_SIGNING_ALLOWED=NO \
  SYMROOT=/tmp/tmw_sym_ios OBJROOT=/tmp/tmw_obj_ios build
```

To run on a real iPhone or iPad, open the project in Xcode, choose your team, and run the `TrackMyWorkouts` scheme.

### Widgets and Watch

```sh
xcodebuild -project TrackMyWorkouts.xcodeproj -target TrackMyWorkoutsWidgets \
  -configuration Debug -sdk iphoneos CODE_SIGNING_ALLOWED=NO \
  SYMROOT=/tmp/tmw_sym_wid OBJROOT=/tmp/tmw_obj_wid build

xcodebuild -project TrackMyWorkouts.xcodeproj -target TrackMyWorkoutsWatch \
  -configuration Debug -sdk watchos CODE_SIGNING_ALLOWED=NO \
  SYMROOT=/tmp/tmw_sym_watch OBJROOT=/tmp/tmw_obj_watch build
```

### Android

```sh
cd android
./gradlew assembleDebug --console=plain --no-daemon -Dorg.gradle.vfs.watch=false
```

The APK is at `android/app/build/outputs/apk/debug/app-debug.apk`.

To install it on a connected phone:

```sh
adb install -r -d android/app/build/outputs/apk/debug/app-debug.apk
```

## Troubleshooting

- **`xcodebuild` says it cannot find a destination:** run `xcodegen generate` and try again. The project needs `SUPPORTED_PLATFORMS` to include `macosx` for the Catalyst build.
- **Mac build fails on ActivityKit:** ActivityKit does not exist on Mac Catalyst. Keep the `#if !targetEnvironment(macCatalyst)` guards in the Live Activity files.
- **Build takes a long time on a busy Mac:** the first build is slow. Later builds use the same `OBJROOT` and are faster.
- **Device build fails on signing or entitlements:** set your team in Xcode and enable HealthKit, App Groups (`group.com.trackmyworkouts.shared`), and CloudKit in the Apple Developer portal.
- **Subscriptions do not load in the simulator:** run the `TrackMyWorkouts` scheme. Its Run action uses `TrackMyWorkouts.storekit`.
- **`adb devices` shows no phone:** unlock the phone, turn on USB debugging, and accept the RSA prompt. For wireless debugging, pair the phone again. Then install with `adb -s <serial> install -r -d <apk>`.
- **Gradle cannot find Java or the Android SDK:** set `JAVA_HOME` to a JDK 17 or later, and add `sdk.dir=/path/to/Android/sdk` to `android/local.properties`.

## Credits

- Built by Kyano Martins.
- Uses Apple frameworks: SwiftUI, HealthKit, WatchConnectivity, WidgetKit, ActivityKit, CloudKit, and StoreKit 2.
- Android uses Jetpack Compose, Room, and Android Health Connect.

## Changelog

### 1.0.0 — 2026-12-29

- First public release.
- iPhone, iPad, Mac Catalyst, Apple Watch, widgets, and Live Activities.
- Android app with Room storage, Health Connect, and a home screen widget.
- Subscriptions with StoreKit 2 and Restore Purchases.

# Field Notes

An offline-first Flutter app for field agents to log shop visits, keep them on the device, and track whether each visit has synced.

## Requirements

- Flutter SDK and Dart SDK compatible with `pubspec.yaml`.
- Android Studio or Xcode for a mobile build, plus an Android emulator/device or iOS simulator/device.
- Android builds use the Gradle 9.5 wrapper and require Java 17. Check the Java selected by Flutter with `flutter doctor -v`.

## Run the app

From the project root:

```sh
flutter pub get
flutter run
```

To choose a connected device, first list devices and then pass its ID:

```sh
flutter devices
flutter run -d <device-id>
```

On iOS, camera permission text is configured in `ios/Runner/Info.plist`. The app asks for camera access when the optional shop-front photo is taken.

## App flow

The app has two screens:

1. **Today's visits** shows the visits created on the device's current local calendar day, their outcomes, notes, timestamps, photo thumbnails, and sync state. Pull down to retry pending syncs.
2. **Log a visit** collects a required shop name, one of three outcomes (Sale made, Follow-up needed, No sale), an optional note, and an optional camera photo.

Use the Online/Offline chip on the list to simulate a network change. To try the offline flow, switch to Offline, save a visit, and confirm it is shown as pending. Switch to Online and the app attempts to sync pending visits; successful visits change to Synced. A Retry action appears in the list if a sync attempt fails.

Connectivity and the endpoint are deliberately simulated for this assessment. There is no real network monitor or backend. The fake service succeeds by default; tests use its one-shot failure hook to exercise the failure and retry path. The online chip starts Online each time the app process starts.

## Offline storage and sync design

- `sqflite` stores visits in `field_visits.db` inside the app's private documents directory. Rows include an ID, shop name, outcome, note, creation time, optional photo path, and a synced flag.
- Database writes run in a transaction. Indexes cover creation time and sync state. On app startup, visits are loaded from SQLite; only today's entries are shown in the list.
- The controller saves a new visit locally before attempting sync. Offline visits remain pending. When connectivity is toggled back on, all pending visits are sent to the fake sync service in order. A successful result is persisted as synced; an error leaves the visit pending for another retry.
- `image_picker` captures the optional photo. The app copies it into a `visit_photos` folder under the same private documents directory, then stores that file path on the SQLite visit row.
- The data layer separates the SQLite store, fake sync service, and repository implementation from the domain visit model/repository contract and presentation controller/screens.

## Run the tests

Run every test:

```sh
flutter test
```

Run the sync/persistence-controller tests or widget smoke test separately:

```sh
flutter test test/sync_retry_test.dart
flutter test test/widget_test.dart
```

`sync_retry_test.dart` uses an in-memory store and verifies that a visit saved offline remains pending, a simulated sync failure keeps it pending, a retry marks it synced, and a newly created controller reloads saved visits. `widget_test.dart` checks that the today's-visits screen, online status, empty state, and log-visit button render. The tests do not open the platform SQLite database or camera; those require a device/emulator integration test.

## Project structure

```text
lib/
  main.dart
  features/visits/
    domain/         visit model and repository contract
    data/           SQLite store, fake sync service, repository implementation
    presentation/   controller, list screen, visit form, app/theme
test/
  sync_retry_test.dart
  widget_test.dart
```

## Demo recording

To record a short demo, run the app on an emulator or device and show the visit list, an offline visit, and its status after reconnecting. Android Studio's emulator has a screen-record control; on iOS, use the Simulator recording feature. Add the clip to the repository and link it here if you create one.

## What I'd improve next

Replace the fake endpoint with an authenticated API and idempotency keys, detect real connectivity, and retry in the background with bounded backoff. I'd also add a paginated all-history view and a SQLite-backed integration test for restart persistence.

# Field Notes

A small offline-first Flutter app for field agents. Log shop visits, keep them on the device, and see which visits have reached the simulated server.

## Run

```sh
flutter run
```

Run the focused sync retry tests with `flutter test`.

## How it works

- The app has two screens: today's visit list and a visit form.
- Visits are stored in a local SQLite database (`field_visits.db`) in the app's documents directory. Writes use a transaction; date and pending-sync columns are indexed. A shop-front photo, when added, is copied into the same private app documents area, with its path stored on the visit.
- The Online/Offline chip simulates connectivity. New visits always save locally first. While Offline, they stay marked as pending. Switching back to Online or pulling down on the list retries pending visits.
- The local fake sync service succeeds by default and has no real endpoint. Its one-shot failure hook is exercised in the sync test.
- Photo capture uses the device camera. On iOS, set `NSCameraUsageDescription` in `ios/Runner/Info.plist` before using the camera.

## Recording

To make a short demo, run the app on an emulator or device and record the list, an offline visit, then reconnect and show its synced status. Android Studio's emulator has a screen-record control; on iOS, use the Simulator recording feature. Add the resulting clip to this repository and link it here before submitting.

## What I'd do next

Replace the fake sync service with an authenticated API and idempotency keys, add real connectivity monitoring and bounded background retries, and use a transactional local database once the visit volume grows. I'd also add a visible all-history view and export/debug tooling for support.

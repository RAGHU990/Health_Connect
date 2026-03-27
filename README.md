# Health Connect Realtime Dashboard

## Setup

1. Run `flutter pub get`
2. Connect an Android device or emulator with Health Connect available
3. Launch with `flutter run`
4. Grant steps and heart-rate permissions on first launch
5. In debug mode, open the bug icon to enable `SimSource`

## Architecture

The app is split into `data`, `domain`, and `presentation` layers. Native Android code emits Health Connect updates through an `EventChannel`, the Dart repository persists raw records to SQLite, and Riverpod drives a custom-painted dashboard with an always-visible performance HUD.

Realtime updates flow from Kotlin `HealthEventChannel` to `HealthConnectSource`, through `HealthRepository`, and into `DashboardNotifier`. Steps use bucket averaging for stable rendering and heart rate uses LTTB decimation so peaks and troughs remain visible without a chart package.

Health Connect polling uses the Changes API at a 5-second cadence instead of a passive listener because it gives deterministic on-device latency, cleaner simulator/debug behavior, and graceful fallback when the provider is unavailable or out of date.

## Anti-Plagiarism

Package: `com.example.health_connect`
First commit: `6b8051cc17253ba2865eadc10d80e1d4ca1525f0`
SALT: `c6a697242155745e726ff31e867c8040a9d780263df94b94d8cba310a669f97f`

## Profiling Note

The dashboard includes a `PerformanceHUD` overlay with testable keys for FPS, average build time, and last paint time. Use DevTools Performance view to capture before/after screenshots and save them as `docs/devtools_before.png` and `docs/devtools_after.png` before submission.

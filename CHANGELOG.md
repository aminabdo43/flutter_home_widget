## 0.1.1

- Widen Dart SDK constraint to `>=3.0.0 <4.0.0` (was `^3.11.5`) so the package works on older Flutter releases. No API changes.

## 0.1.0

Initial release. iOS only.

- `setAppGroupId` to configure App Group for data sharing between app and widget extension.
- `saveData` / `getData` for String, int, double, bool stored in App Group `UserDefaults`.
- `reloadWidget` to trigger `WidgetCenter.reloadTimelines`, optionally targeting a specific widget kind.
- `initialLaunchUri` and `widgetTaps` stream for handling widget deep links.
- Built-in device-lock state: the plugin writes `flutter_home_widget.device_locked` to the App Group on `applicationProtectedDataWillBecomeUnavailable` and clears it on resume, so widgets can render a locked-state fallback when shared data is unavailable.
- `FlutterHomeWidgetReader` Swift helper for widget extensions to read App Group values without re-implementing `UserDefaults(suiteName:)` boilerplate.

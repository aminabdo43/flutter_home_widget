import 'flutter_home_widget_platform_interface.dart';

/// Entry point for the `flutter_home_widget` plugin.
///
/// See the package README for setup instructions.
class FlutterHomeWidget {
  FlutterHomeWidget._();

  /// Configures the iOS App Group used to share data between the host app and
  /// the widget extension. Must be called before any other method on iOS.
  static Future<void> setAppGroupId(String groupId) {
    return FlutterHomeWidgetPlatform.instance.setAppGroupId(groupId);
  }

  /// Persists [value] under [key] in the configured App Group's `UserDefaults`.
  ///
  /// Supported types: `String`, `int`, `double`, `bool`. Pass `null` to remove
  /// the key. Encode complex objects to a JSON `String` on the call site.
  static Future<bool> saveData<T>(String key, T? value) {
    return FlutterHomeWidgetPlatform.instance.saveData<T>(key, value);
  }

  /// Reads the value at [key] from the App Group's `UserDefaults`, or `null`
  /// if absent. The runtime type of the result must match [T].
  static Future<T?> getData<T>(String key) {
    return FlutterHomeWidgetPlatform.instance.getData<T>(key);
  }

  /// Asks the OS to refresh widget timelines. When [iOSName] is provided, only
  /// the widget whose `kind` matches it is reloaded; otherwise every widget
  /// declared by the app is reloaded.
  static Future<bool> reloadWidget({String? iOSName}) {
    return FlutterHomeWidgetPlatform.instance.reloadWidget(iOSName: iOSName);
  }

  /// Returns the deep-link `Uri` the app was launched with if the launch was
  /// triggered by a widget tap, otherwise `null`. Consumes the value — a
  /// second call returns `null`.
  static Future<Uri?> initialLaunchUri() {
    return FlutterHomeWidgetPlatform.instance.initialLaunchUri();
  }

  /// Stream of widget-tap deep links that arrive while the app is running.
  static Stream<Uri> get widgetTaps =>
      FlutterHomeWidgetPlatform.instance.widgetTaps;
}

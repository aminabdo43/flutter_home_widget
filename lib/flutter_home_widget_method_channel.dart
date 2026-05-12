import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'flutter_home_widget_platform_interface.dart';

class MethodChannelFlutterHomeWidget extends FlutterHomeWidgetPlatform {
  @visibleForTesting
  final MethodChannel methodChannel = const MethodChannel('flutter_home_widget');

  @visibleForTesting
  final EventChannel eventChannel =
      const EventChannel('flutter_home_widget/events');

  Stream<Uri>? _widgetTaps;

  @override
  Future<void> setAppGroupId(String groupId) async {
    await methodChannel.invokeMethod<void>('setAppGroupId', {'groupId': groupId});
  }

  @override
  Future<bool> saveData<T>(String key, T? value) async {
    if (value != null && value is! String && value is! int && value is! double && value is! bool) {
      throw ArgumentError(
        'Unsupported value type ${value.runtimeType}. '
        'Supported types: String, int, double, bool.',
      );
    }
    final result = await methodChannel.invokeMethod<bool>('saveData', {
      'key': key,
      'value': value,
    });
    return result ?? false;
  }

  @override
  Future<T?> getData<T>(String key) async {
    final result = await methodChannel.invokeMethod<Object?>('getData', {'key': key});
    if (result == null) return null;
    if (result is T) return result as T;
    throw StateError(
      'Stored value for "$key" is ${result.runtimeType}, requested $T.',
    );
  }

  @override
  Future<bool> reloadWidget({String? iOSName}) async {
    final result = await methodChannel.invokeMethod<bool>('reloadWidget', {
      if (iOSName != null) 'iOSName': iOSName,
    });
    return result ?? false;
  }

  @override
  Future<Uri?> initialLaunchUri() async {
    final result = await methodChannel.invokeMethod<String?>('initialLaunchUri');
    if (result == null || result.isEmpty) return null;
    return Uri.tryParse(result);
  }

  @override
  Stream<Uri> get widgetTaps {
    _widgetTaps ??= eventChannel.receiveBroadcastStream().map((event) {
      if (event is String) {
        final uri = Uri.tryParse(event);
        if (uri != null) return uri;
      }
      throw FormatException('Invalid widget tap event: $event');
    }).handleError((Object _) {});
    return _widgetTaps!;
  }
}

import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flutter_home_widget_method_channel.dart';

abstract class FlutterHomeWidgetPlatform extends PlatformInterface {
  FlutterHomeWidgetPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterHomeWidgetPlatform _instance = MethodChannelFlutterHomeWidget();

  static FlutterHomeWidgetPlatform get instance => _instance;

  static set instance(FlutterHomeWidgetPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<void> setAppGroupId(String groupId) {
    throw UnimplementedError('setAppGroupId() has not been implemented.');
  }

  Future<bool> saveData<T>(String key, T? value) {
    throw UnimplementedError('saveData() has not been implemented.');
  }

  Future<T?> getData<T>(String key) {
    throw UnimplementedError('getData() has not been implemented.');
  }

  Future<bool> reloadWidget({String? iOSName}) {
    throw UnimplementedError('reloadWidget() has not been implemented.');
  }

  Future<Uri?> initialLaunchUri() {
    throw UnimplementedError('initialLaunchUri() has not been implemented.');
  }

  Stream<Uri> get widgetTaps {
    throw UnimplementedError('widgetTaps has not been implemented.');
  }
}

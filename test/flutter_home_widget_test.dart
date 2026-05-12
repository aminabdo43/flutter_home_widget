import 'dart:async';

import 'package:flutter_home_widget/flutter_home_widget.dart';
import 'package:flutter_home_widget/flutter_home_widget_method_channel.dart';
import 'package:flutter_home_widget/flutter_home_widget_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FakeFlutterHomeWidgetPlatform
    with MockPlatformInterfaceMixin
    implements FlutterHomeWidgetPlatform {
  String? lastGroupId;
  final Map<String, Object?> store = {};
  String? lastReloadKind;
  bool reloadCalled = false;
  Uri? initialUri;
  final StreamController<Uri> _taps = StreamController<Uri>.broadcast();

  void emitTap(Uri uri) => _taps.add(uri);

  @override
  Future<void> setAppGroupId(String groupId) async {
    lastGroupId = groupId;
  }

  @override
  Future<bool> saveData<T>(String key, T? value) async {
    if (value == null) {
      store.remove(key);
    } else {
      store[key] = value;
    }
    return true;
  }

  @override
  Future<T?> getData<T>(String key) async => store[key] as T?;

  @override
  Future<bool> reloadWidget({String? iOSName}) async {
    reloadCalled = true;
    lastReloadKind = iOSName;
    return true;
  }

  @override
  Future<Uri?> initialLaunchUri() async => initialUri;

  @override
  Stream<Uri> get widgetTaps => _taps.stream;
}

void main() {
  test('default instance is the MethodChannel implementation', () {
    expect(
      FlutterHomeWidgetPlatform.instance,
      isA<MethodChannelFlutterHomeWidget>(),
    );
  });

  group('FlutterHomeWidget public API', () {
    late _FakeFlutterHomeWidgetPlatform fake;

    setUp(() {
      fake = _FakeFlutterHomeWidgetPlatform();
      FlutterHomeWidgetPlatform.instance = fake;
    });

    test('setAppGroupId forwards to platform', () async {
      await FlutterHomeWidget.setAppGroupId('group.com.example');
      expect(fake.lastGroupId, 'group.com.example');
    });

    test('saveData / getData round-trip', () async {
      await FlutterHomeWidget.saveData('key', 'value');
      expect(await FlutterHomeWidget.getData<String>('key'), 'value');
    });

    test('saveData with null removes the key', () async {
      await FlutterHomeWidget.saveData('key', 'value');
      await FlutterHomeWidget.saveData<String>('key', null);
      expect(await FlutterHomeWidget.getData<String>('key'), isNull);
    });

    test('reloadWidget forwards kind', () async {
      await FlutterHomeWidget.reloadWidget(iOSName: 'Foo');
      expect(fake.reloadCalled, isTrue);
      expect(fake.lastReloadKind, 'Foo');
    });

    test('initialLaunchUri returns the platform value', () async {
      fake.initialUri = Uri.parse('myapp://policy/123');
      expect(await FlutterHomeWidget.initialLaunchUri(),
          Uri.parse('myapp://policy/123'));
    });

    test('widgetTaps emits Uris from platform stream', () async {
      final emitted = <Uri>[];
      final sub = FlutterHomeWidget.widgetTaps.listen(emitted.add);
      fake.emitTap(Uri.parse('myapp://a'));
      fake.emitTap(Uri.parse('myapp://b'));
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(emitted, [Uri.parse('myapp://a'), Uri.parse('myapp://b')]);
    });
  });
}

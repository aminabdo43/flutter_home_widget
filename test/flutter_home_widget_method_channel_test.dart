import 'package:flutter/services.dart';
import 'package:flutter_home_widget/flutter_home_widget_method_channel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final platform = MethodChannelFlutterHomeWidget();
  final List<MethodCall> calls = [];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platform.methodChannel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'setAppGroupId':
          return null;
        case 'saveData':
          return true;
        case 'getData':
          final key = (call.arguments as Map)['key'];
          if (key == 'present_string') return 'hello';
          if (key == 'present_int') return 42;
          return null;
        case 'reloadWidget':
          return true;
        case 'initialLaunchUri':
          return 'myapp://policy/POL-001';
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platform.methodChannel, null);
  });

  test('setAppGroupId forwards groupId argument', () async {
    await platform.setAppGroupId('group.com.example.app');
    expect(calls.single.method, 'setAppGroupId');
    expect(calls.single.arguments, {'groupId': 'group.com.example.app'});
  });

  test('saveData accepts supported scalar types', () async {
    expect(await platform.saveData('a', 'string'), isTrue);
    expect(await platform.saveData('b', 1), isTrue);
    expect(await platform.saveData('c', 1.5), isTrue);
    expect(await platform.saveData('d', true), isTrue);
    expect(await platform.saveData<String>('e', null), isTrue);
    expect(calls.length, 5);
  });

  test('saveData rejects unsupported types', () async {
    expect(
      () => platform.saveData('bad', <String, dynamic>{'nope': true}),
      throwsArgumentError,
    );
  });

  test('getData returns typed value or null', () async {
    expect(await platform.getData<String>('present_string'), 'hello');
    expect(await platform.getData<int>('present_int'), 42);
    expect(await platform.getData<String>('absent'), isNull);
  });

  test('getData throws on type mismatch', () async {
    expect(
      () => platform.getData<int>('present_string'),
      throwsStateError,
    );
  });

  test('reloadWidget passes iOSName when provided', () async {
    await platform.reloadWidget(iOSName: 'PolicyExpiryWidget');
    expect(calls.single.arguments, {'iOSName': 'PolicyExpiryWidget'});
  });

  test('reloadWidget omits iOSName when null', () async {
    await platform.reloadWidget();
    expect(calls.single.arguments, isEmpty);
  });

  test('initialLaunchUri parses returned string into Uri', () async {
    final uri = await platform.initialLaunchUri();
    expect(uri, isNotNull);
    expect(uri!.scheme, 'myapp');
    expect(uri.host, 'policy');
    expect(uri.pathSegments, ['POL-001']);
  });
}

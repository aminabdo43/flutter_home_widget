// Integration test for flutter_home_widget. Runs against a real iOS host —
// requires the example app's App Group entitlement to be configured. Asserts
// the round-trip through the platform channel works end-to-end.

import 'package:flutter_home_widget/flutter_home_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _appGroup = 'group.com.example.flutterHomeWidget';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await FlutterHomeWidget.setAppGroupId(_appGroup);
  });

  testWidgets('saveData / getData round-trip via platform', (tester) async {
    await FlutterHomeWidget.saveData('it_key', 'hello-world');
    final value = await FlutterHomeWidget.getData<String>('it_key');
    expect(value, 'hello-world');
  });

  testWidgets('saveData with null clears value', (tester) async {
    await FlutterHomeWidget.saveData('it_key', 'temp');
    await FlutterHomeWidget.saveData<String>('it_key', null);
    expect(await FlutterHomeWidget.getData<String>('it_key'), isNull);
  });

  testWidgets('reloadWidget succeeds without throwing', (tester) async {
    expect(await FlutterHomeWidget.reloadWidget(), isTrue);
  });
}

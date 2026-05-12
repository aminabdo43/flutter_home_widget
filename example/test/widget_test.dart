import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_home_widget_example/main.dart';

void main() {
  testWidgets('example app renders push and clear buttons', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.text('Push sample data + reload widget'), findsOneWidget);
    expect(find.text('Clear widget data'), findsOneWidget);
  });
}

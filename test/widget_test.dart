import 'package:flutter_test/flutter_test.dart';

import 'package:ardu_control/main.dart';

void main() {
  testWidgets('ArduControl app loads home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ArduControlBootstrap());

    expect(find.byType(ArduControlBootstrap), findsOneWidget);
  });
}

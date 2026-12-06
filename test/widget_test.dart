import 'package:flutter_test/flutter_test.dart';
import 'package:crazy_alarm_clock/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MathAlarmApp());

    // Verify app starts up properly on HomeScreen
    expect(find.text('Crazy Alarm Clock (Math)'), findsOneWidget);
  });
}
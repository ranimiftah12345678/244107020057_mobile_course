import 'package:flutter_test/flutter_test.dart';
import 'package:week14_deployment_monitoring/main.dart';

void main() {
  testWidgets('release monitor displays beta health and triage state', (
    tester,
  ) async {
    await tester.pumpWidget(const MonitoringApp());

    expect(find.text('Beta release center'), findsOneWidget);
    expect(find.text('INTERNAL TESTING'), findsOneWidget);
    expect(find.text('99.4%'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Non-fatal sync timeout'), 400);
    expect(find.text('Non-fatal sync timeout'), findsOneWidget);
  });
}

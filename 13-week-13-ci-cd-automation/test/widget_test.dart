import 'package:flutter_test/flutter_test.dart';
import 'package:week13_ci_cd_automation/main.dart';

void main() {
  testWidgets('pipeline dashboard displays successful release data', (
    tester,
  ) async {
    await tester.pumpWidget(const CiCdApp());

    expect(find.text('Pipeline overview'), findsOneWidget);
    expect(find.text('PASSED'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('app-release.aab'), 400);
    expect(find.text('app-release.aab'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('1 passed'), 400);
    expect(find.text('1 passed'), findsOneWidget);
  });
}

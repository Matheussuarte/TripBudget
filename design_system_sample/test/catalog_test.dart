import 'package:flutter_test/flutter_test.dart';
import 'package:design_system_sample/main.dart';

void main() {
  testWidgets('Catálogo abre e navega para Foundations', (tester) async {
    await tester.pumpWidget(const DesignSystemSample());
    expect(find.text('Foundations'), findsOneWidget);
    await tester.tap(find.text('Foundations'));
    await tester.pumpAndSettle();
    expect(find.text('Cores'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

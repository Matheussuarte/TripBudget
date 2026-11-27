import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_design_system/design_system.dart';
void main() {
  test('limites visuais do orçamento', () {
    expect(AppProgressBar.toneFor(79.9), BudgetTone.normal);
    expect(AppProgressBar.toneFor(80), BudgetTone.warning);
    expect(AppProgressBar.toneFor(100), BudgetTone.error);
    expect(formatMoney(2250), contains('2.250,00'));
  });
  testWidgets('botão executa callback e bloqueia carregamento', (tester) async {
    var taps = 0;
    Future<void> render(bool loading) => tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: Scaffold(body: AppButton(label: 'Salvar', onPressed: () => taps++, isLoading: loading))));
    await render(false); await tester.tap(find.text('Salvar')); expect(taps, 1);
    await render(true); expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });
  testWidgets('progresso acima do limite mantém valor visual válido', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const Scaffold(body: AppProgressBar(percent: 125))));
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 1);
    expect(find.text('125%'), findsOneWidget);
  });
}

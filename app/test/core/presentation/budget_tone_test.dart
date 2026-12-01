import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_design_system/design_system.dart';
import 'package:tripbudget_app/core/presentation/budget_tone.dart';

void main() {
  test('abaixo de 80% é normal', () {
    expect(budgetToneFor(budget: 10000, spent: 7999), BudgetTone.normal);
  });

  test('79,996% não vira warning por arredondamento (RN17)', () {
    // usedPercentage arredondado seria 80.00; a comparação em centavos dá normal.
    expect(budgetToneFor(budget: 10000, spent: 7999.6), BudgetTone.normal);
  });

  test('exatamente 80% é warning', () {
    expect(budgetToneFor(budget: 10000, spent: 8000), BudgetTone.warning);
  });

  test('de 100% em diante é error', () {
    expect(budgetToneFor(budget: 10000, spent: 9999.99), BudgetTone.warning);
    expect(budgetToneFor(budget: 10000, spent: 10000), BudgetTone.error);
    expect(budgetToneFor(budget: 10000, spent: 12500), BudgetTone.error);
  });

  test('sem orçamento positivo é normal', () {
    expect(budgetToneFor(budget: 0, spent: 0), BudgetTone.normal);
  });
}

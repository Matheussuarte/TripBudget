import 'package:tripbudget_design_system/design_system.dart';

/// Tom do orçamento pela RN17: normal abaixo de 80%, warning de 80% a menos de
/// 100%, error a partir de 100%. Compara centavos inteiros sem arredondar o
/// percentual; o servidor só fornece `usedPercentage` arredondado para exibição.
/// Sem orçamento positivo, o tom é normal.
BudgetTone budgetToneFor({required num budget, required num spent}) {
  final budgetCents = (budget * 100).round();
  final spentCents = (spent * 100).round();
  if (budgetCents <= 0) {
    return BudgetTone.normal;
  }
  if (spentCents >= budgetCents) {
    return BudgetTone.error;
  }
  // spent/budget >= 80%  <=>  spent*100 >= budget*80, em inteiros.
  if (spentCents * 100 >= budgetCents * 80) {
    return BudgetTone.warning;
  }
  return BudgetTone.normal;
}

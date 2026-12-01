/// Converte um valor monetário JSON em centavos inteiros.
///
/// Retorna `null` para valores não numéricos, não finitos, zero, negativos
/// ou com mais de duas casas decimais (contrato §2).
int? amountToCents(Object? value) {
  if (value is! num) {
    return null;
  }
  final amount = value.toDouble();
  if (!amount.isFinite || amount <= 0) {
    return null;
  }
  final scaled = amount * 100;
  final cents = scaled.round();
  if ((scaled - cents).abs() > 1e-6) {
    return null;
  }
  return cents;
}

/// Converte centavos inteiros em valor JSON numérico.
double centsToAmount(int cents) => cents / 100;

/// `100 * spent / budget` arredondado a duas casas; 0 sem orçamento (RN08).
double usedPercentageOf(int spentCents, int budgetCents) {
  if (budgetCents <= 0) {
    return 0.0;
  }
  final raw = 100 * spentCents / budgetCents;
  return (raw * 100).round() / 100;
}

import 'package:intl/intl.dart';

/// `10 de janeiro de 2026`, usado nos cabeçalhos de grupo.
String formatLongDate(DateTime date) =>
    DateFormat("d 'de' MMMM 'de' y", 'pt_BR').format(date);

/// `10 jan 2026`, usado em períodos de viagem.
String formatShortDate(DateTime date) =>
    DateFormat('d MMM y', 'pt_BR').format(date);

/// `10/12/2026`, formato dos campos de data.
String formatFieldDate(DateTime date) =>
    DateFormat('dd/MM/yyyy', 'pt_BR').format(date);

/// `10 jan 2026 - 20 jan 2026`.
String formatPeriod(DateTime start, DateTime end) =>
    '${formatShortDate(start)} - ${formatShortDate(end)}';

/// Lê um valor digitado em pt-BR: `5000`, `5.000,00` ou `5000,5`.
/// Devolve `null` para texto vazio, inválido ou não finito (`NaN`, `Infinity`).
/// A validação de regra fica no ViewModel.
double? parseAmount(String input) {
  final cleaned = input.trim().replaceAll('.', '').replaceAll(',', '.');
  if (cleaned.isEmpty) {
    return null;
  }
  final value = double.tryParse(cleaned);
  if (value == null || !value.isFinite) {
    return null;
  }
  return value;
}

/// Texto digitado em valor monetário com no máximo duas casas decimais.
bool hasAtMostTwoDecimals(String input) {
  final cleaned = input.trim().replaceAll('.', '').replaceAll(',', '.');
  final dot = cleaned.indexOf('.');
  return dot == -1 || cleaned.length - dot - 1 <= 2;
}

/// Valor exibido no campo de orçamento e despesa: `5.000,00`.
String formatAmountInput(double value) =>
    NumberFormat('#,##0.00', 'pt_BR').format(value);

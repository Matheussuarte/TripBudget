/// Relógio injetável; em produção, `DateTime.now`.
typedef Clock = DateTime Function();

/// Fuso fixo de Palmas (UTC-03:00), usado para decidir o status das viagens.
const palmasOffset = Duration(hours: -3);

final _civilPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Interpreta `YYYY-MM-DD` como data civil, sem horário nem fuso.
///
/// Retorna `null` para formato inválido ou data inexistente (ex.: 2026-02-30).
DateTime? parseCivilDate(Object? value) {
  if (value is! String || !_civilPattern.hasMatch(value)) {
    return null;
  }
  final year = int.parse(value.substring(0, 4));
  final month = int.parse(value.substring(5, 7));
  final day = int.parse(value.substring(8, 10));
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}

/// Formata uma data civil como `YYYY-MM-DD`, sem conversão de fuso.
String formatCivilDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-'
      '${two(date.month)}-${two(date.day)}';
}

/// Data civil de hoje em Palmas, no instante fornecido pelo relógio.
DateTime civilTodayInPalmas(Clock clock) {
  final local = clock().toUtc().add(palmasOffset);
  return DateTime(local.year, local.month, local.day);
}

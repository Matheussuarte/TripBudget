final _civilPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Lê `YYYY-MM-DD` como data civil, sem horário nem conversão de fuso.
/// Lança [FormatException] para formato inválido ou data inexistente.
DateTime parseCivilDate(String value) {
  if (!_civilPattern.hasMatch(value)) {
    throw FormatException('Invalid civil date: $value');
  }
  final year = int.parse(value.substring(0, 4));
  final month = int.parse(value.substring(5, 7));
  final day = int.parse(value.substring(8, 10));
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    throw FormatException('Invalid civil date: $value');
  }
  return date;
}

/// Formata a data civil como `YYYY-MM-DD`, o formato enviado à API.
String formatCivilDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-'
      '${two(date.month)}-${two(date.day)}';
}

import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/format/formats.dart';

void main() {
  test('valores pt-BR válidos são convertidos', () {
    expect(parseAmount('5.000,50'), 5000.5);
    expect(parseAmount('5000'), 5000);
  });

  test('valores não finitos são rejeitados', () {
    expect(parseAmount('NaN'), isNull);
    expect(parseAmount('Infinity'), isNull);
    expect(parseAmount('1e400'), isNull);
  });

  test('texto vazio ou inválido devolve nulo', () {
    expect(parseAmount(''), isNull);
    expect(parseAmount('abc'), isNull);
  });
}

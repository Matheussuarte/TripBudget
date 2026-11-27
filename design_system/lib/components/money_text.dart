import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
String formatMoney(num amount) => NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(amount);
class MoneyText extends StatelessWidget {
  const MoneyText(this.amount, {super.key, this.style, this.color});
  final num amount; final TextStyle? style; final Color? color;
  @override Widget build(BuildContext context) => Text(formatMoney(amount), style: (style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(color: color));
}

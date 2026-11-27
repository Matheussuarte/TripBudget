import 'package:flutter/material.dart';
abstract final class AppRadius {
  static const double sm = 6, md = 8, lg = 12, xl = 16, pill = 999;
  static const small = BorderRadius.all(Radius.circular(sm));
  static const medium = BorderRadius.all(Radius.circular(md));
  static const large = BorderRadius.all(Radius.circular(lg));
  static const extraLarge = BorderRadius.all(Radius.circular(xl));
}

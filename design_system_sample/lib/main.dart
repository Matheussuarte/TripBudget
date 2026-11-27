import 'package:flutter/material.dart';
import 'package:tripbudget_design_system/design_system.dart';
import 'scenes/catalog_scene.dart';

void main() => runApp(const DesignSystemSample());

class DesignSystemSample extends StatelessWidget {
  const DesignSystemSample({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TripBudget Design System',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    home: const CatalogScene(),
  );
}

import 'package:flutter/material.dart';

class TripBudgetAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TripBudgetAppBar({super.key, this.title = 'TripBudget', this.showBack = false, this.onBack, this.actions = const []});
  final String title; final bool showBack; final VoidCallback? onBack; final List<Widget> actions;
  @override Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override Widget build(BuildContext context) => AppBar(title: Text(title), automaticallyImplyLeading: false, leading: showBack ? BackButton(onPressed: onBack ?? () {Navigator.maybePop(context);}) : null, actions: actions);
}

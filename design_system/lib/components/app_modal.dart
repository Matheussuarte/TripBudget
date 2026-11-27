import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import 'app_button.dart';
enum ModalVariant { confirmation, success, danger, info }
class AppModal extends StatelessWidget {
  const AppModal({super.key, required this.title, required this.message, this.variant = ModalVariant.confirmation, this.confirmLabel = 'Confirmar', this.cancelLabel = 'Cancelar'});
  final String title, message, confirmLabel, cancelLabel; final ModalVariant variant;
  static Future<bool?> show(BuildContext context, {required String title, required String message, ModalVariant variant = ModalVariant.confirmation, String confirmLabel = 'Confirmar', String cancelLabel = 'Cancelar'}) => showDialog<bool>(context: context, builder: (_) => AppModal(title: title, message: message, variant: variant, confirmLabel: confirmLabel, cancelLabel: cancelLabel));
  @override Widget build(BuildContext context) {
    final (color, icon) = switch(variant) {ModalVariant.confirmation => (AppColors.info, Icons.help_outline), ModalVariant.success => (AppColors.success, Icons.check_circle_outline), ModalVariant.danger => (AppColors.error, Icons.error_outline), ModalVariant.info => (AppColors.info, Icons.info_outline)};
    final needsCancel = variant == ModalVariant.confirmation || variant == ModalVariant.danger;
    return AlertDialog(title: Row(children: [Icon(icon, color: color), const SizedBox(width: AppSpacing.xs), Expanded(child: Text(title)), IconButton(tooltip: 'Fechar', onPressed: () => Navigator.pop(context, false), icon: const Icon(Icons.close))]), content: Text(message), actions: [if(needsCancel) AppButton.secondary(label: cancelLabel, expanded: false, onPressed: () => Navigator.pop(context, false)), AppButton(label: confirmLabel, expanded: false, variant: variant == ModalVariant.danger ? AppButtonVariant.danger : AppButtonVariant.primary, onPressed: () => Navigator.pop(context, true))]);
  }
}

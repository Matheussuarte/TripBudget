import 'package:flutter/material.dart';
import 'app_text_field.dart';
class PasswordField extends StatefulWidget {
  const PasswordField({super.key, this.label = 'Senha', this.hint = 'Digite sua senha', this.controller, this.errorText, this.enabled = true, this.onChanged, this.validator});
  final String label, hint; final TextEditingController? controller; final String? errorText; final bool enabled; final ValueChanged<String>? onChanged; final FormFieldValidator<String>? validator;
  @override State<PasswordField> createState() => _PasswordFieldState();
}
class _PasswordFieldState extends State<PasswordField> {
  bool hidden = true;
  @override Widget build(BuildContext context) => AppTextField(label: widget.label, hint: widget.hint, controller: widget.controller, enabled: widget.enabled, errorText: widget.errorText, onChanged: widget.onChanged, validator: widget.validator, obscureText: hidden, prefixIcon: Icons.lock_outline, suffix: IconButton(tooltip: hidden ? 'Mostrar senha' : 'Ocultar senha', onPressed: widget.enabled ? () => setState(() => hidden = !hidden) : null, icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined)));
}

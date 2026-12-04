import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:tripbudget_design_system/design_system.dart';

import 'login_view_model.dart';

/// Tela de Login. Compõe componentes do Design System e delega ações ao ViewModel.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LoginViewModel>();
    final theme = Theme.of(context);

    return AppScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SvgPicture.asset(
                  'assets/images/icon_login.svg',
                  width: 76,
                  height: 76,
                ),
                const SizedBox(height: AppSpacing.md),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Trip',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: 'Budget',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                if (viewModel.sessionNotice != null) ...[
                  AppAlert(
                    title: 'Sessão encerrada',
                    message: viewModel.sessionNotice!,
                    variant: AlertVariant.warning,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppTextField(
                  label: 'E-mail',
                  hint: 'Digite seu e-mail',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icons.mail_outline,
                  enabled: !viewModel.isSubmitting,
                  errorText: viewModel.emailError,
                  onChanged: viewModel.updateEmail,
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  enabled: !viewModel.isSubmitting,
                  errorText: viewModel.passwordError,
                  onChanged: viewModel.updatePassword,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (viewModel.formError != null) ...[
                  AppAlert(
                    title: 'Não foi possível entrar',
                    message: viewModel.formError!,
                    variant: AlertVariant.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppButton(
                  label: 'Entrar',
                  isLoading: viewModel.isSubmitting,
                  onPressed: () => viewModel.submit(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

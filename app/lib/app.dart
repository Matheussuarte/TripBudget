import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tripbudget_design_system/design_system.dart';

import 'core/app_dependencies.dart';
import 'core/session/session_controller.dart';
import 'core/session/session_gate.dart';
import 'data/repositories/auth_repository.dart';

/// Raiz do aplicativo: injeta as dependências compartilhadas e escolhe a área
/// conforme a sessão. Os builders recebem as Scenes reais.
class TripBudgetApp extends StatelessWidget {
  const TripBudgetApp({
    super.key,
    required this.dependencies,
    required this.signedOutBuilder,
    required this.signedInBuilder,
  });

  final AppDependencies dependencies;
  final WidgetBuilder signedOutBuilder;
  final WidgetBuilder signedInBuilder;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionController>.value(
          value: dependencies.session,
        ),
        Provider<AuthRepository>.value(value: dependencies.authRepository),
      ],
      child: MaterialApp(
        title: 'TripBudget',
        theme: AppTheme.light(),
        navigatorKey: dependencies.navigator.navigatorKey,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: SessionGate(
          signedOutBuilder: signedOutBuilder,
          signedInBuilder: signedInBuilder,
        ),
      ),
    );
  }
}

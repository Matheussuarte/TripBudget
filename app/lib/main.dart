import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/app_dependencies.dart';
import 'core/config/api_config.dart';
import 'scenes/login/login_factory.dart';
import 'scenes/shell/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');

  final dependencies = AppDependencies.create(
    baseUrl: ApiConfig.baseUrlFor(defaultTargetPlatform),
  );
  runApp(
    TripBudgetApp(
      dependencies: dependencies,
      signedOutBuilder: (_) => LoginFactory.make(
        authRepository: dependencies.authRepository,
        session: dependencies.session,
      ),
      signedInBuilder: (_) => MainShell(coordinator: dependencies.navigator),
    ),
  );
}

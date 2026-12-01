import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'session_controller.dart';

/// Mostra a área de login ou a área protegida conforme a sessão.
///
/// Trocar a área é uma reação ao estado da sessão, sem Navigator nem BuildContext
/// dentro de ViewModels. Por isso o logout e a expiração voltam ao Login sozinhos.
class SessionGate extends StatelessWidget {
  const SessionGate({
    super.key,
    required this.signedOutBuilder,
    required this.signedInBuilder,
  });

  final WidgetBuilder signedOutBuilder;
  final WidgetBuilder signedInBuilder;

  @override
  Widget build(BuildContext context) {
    final isSignedIn = context.select<SessionController, bool>(
      (session) => session.isSignedIn,
    );
    return isSignedIn ? signedInBuilder(context) : signedOutBuilder(context);
  }
}

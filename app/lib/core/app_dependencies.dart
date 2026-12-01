import 'package:http/http.dart' as http;

import '../data/repositories/auth_repository.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/summary_repository.dart';
import '../data/repositories/trip_repository.dart';
import 'http/api_client.dart';
import 'navigation/app_navigator.dart';
import 'session/session_controller.dart';

/// Raiz de composição: monta as dependências compartilhadas uma única vez.
///
/// As Scenes recebem estas instâncias pelas Factories; não criam sessão, cliente
/// nem repositórios próprios.
class AppDependencies {
  AppDependencies._({
    required this.httpClient,
    required this.session,
    required this.apiClient,
    required this.authRepository,
    required this.tripRepository,
    required this.expenseRepository,
    required this.summaryRepository,
    required this.navigator,
  });

  factory AppDependencies.create({
    required Uri baseUrl,
    http.Client? httpClient,
  }) {
    final client = httpClient ?? http.Client();
    final session = SessionController();
    final api = ApiClient(
      baseUrl: baseUrl,
      httpClient: client,
      tokenOf: () => session.token,
      onSessionExpired: () => session.end(SessionEndReason.expired),
    );
    final trips = HttpTripRepository(api);
    final expenses = HttpExpenseRepository(api);
    final summary = HttpSummaryRepository(api);
    final auth = HttpAuthRepository(api);
    final navigator = AppNavigator(
      session: session,
      authRepository: auth,
      tripRepository: trips,
      expenseRepository: expenses,
      summaryRepository: summary,
    );
    return AppDependencies._(
      httpClient: client,
      session: session,
      apiClient: api,
      authRepository: auth,
      tripRepository: trips,
      expenseRepository: expenses,
      summaryRepository: summary,
      navigator: navigator,
    );
  }

  /// Dono do cliente HTTP: fecha-o junto com a aplicação.
  final http.Client httpClient;
  final SessionController session;
  final ApiClient apiClient;
  final AuthRepository authRepository;
  final TripRepository tripRepository;
  final ExpenseRepository expenseRepository;
  final SummaryRepository summaryRepository;
  final AppNavigator navigator;

  /// Libera a raiz. O aplicativo não chama este método: a raiz vive enquanto o
  /// processo vive. Use-o em testes ou ao recriar a raiz.
  void dispose() {
    navigator.dispose();
    session.dispose();
    httpClient.close();
  }
}

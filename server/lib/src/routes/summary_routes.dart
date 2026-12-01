import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../api_error.dart';
import '../json.dart';
import '../middleware/auth.dart';
import '../money.dart';
import '../validation.dart';

/// `GET /summary`: totais de toda a sessão, sem filtros (RN07, RN08).
void registerSummaryRoutes(Router router) {
  router.get('/summary', (Request request) {
    final errors = unknownQueryErrors(request.url.queryParameters, const {});
    if (errors.isNotEmpty) {
      throw ApiError.validation('Invalid filters', errors);
    }
    final session = request.session;
    final budget = session.totalBudgetCents;
    final spent = session.totalSpentCents;
    return jsonResponse({
      'totalBudget': centsToAmount(budget),
      'totalSpent': centsToAmount(spent),
      'available': centsToAmount(budget - spent),
      'usedPercentage': usedPercentageOf(spent, budget),
      'tripCount': session.trips.length,
      'expenseCount': session.expenses.length,
    });
  });
}

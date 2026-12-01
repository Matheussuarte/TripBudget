import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../api_error.dart';
import '../json.dart';
import '../middleware/auth.dart';
import '../models.dart';
import '../store.dart';
import '../validation.dart';

/// Rotas de `/despesas`.
void registerExpenseRoutes(Router router) {
  router.get('/despesas', (Request request) {
    final query = request.url.queryParameters;
    final errors = validateExpenseQuery(query);
    if (errors.isNotEmpty) {
      throw ApiError.validation('Invalid filters', errors);
    }
    final session = request.session;
    final tripFilter = query['tripId'];
    final categoryFilter = query['category'];
    final search = searchTerm(query);

    final matches = session.expenses.where((expense) {
      if (tripFilter != null && expense.tripId != tripFilter) {
        return false;
      }
      if (categoryFilter != null && expense.category != categoryFilter) {
        return false;
      }
      if (search != null &&
          !expense.description.toLowerCase().contains(search) &&
          !_tripNameOf(session, expense).toLowerCase().contains(search)) {
        return false;
      }
      return true;
    }).toList()..sort(_byDateDescThenId);

    return jsonResponse([
      for (final expense in matches) _view(session, expense),
    ]);
  });

  router.get('/despesas/<id>', (Request request, String id) {
    final session = request.session;
    return jsonResponse(_view(session, _findExpense(session, id)));
  });

  router.post('/despesas', (Request request) async {
    final body = await readJsonObject(request);
    final session = request.session;
    _validateWrite(session, body);
    final expense = Expense.fromJson(body, id: session.nextExpenseId());
    session.addExpense(expense);
    return jsonResponse(_view(session, expense), status: 201);
  });

  router.put('/despesas/<id>', (Request request, String id) async {
    final body = await readJsonObject(request);
    final session = request.session;
    _findExpense(session, id);
    _validateWrite(session, body);
    final expense = Expense.fromJson(body, id: id);
    session.replaceExpense(expense);
    return jsonResponse(_view(session, expense));
  });

  router.delete('/despesas/<id>', (Request request, String id) {
    final session = request.session;
    _findExpense(session, id);
    session.removeExpense(id);
    return noContent();
  });
}

/// Valida o payload e confirma que a viagem pertence à sessão (RN05).
void _validateWrite(SessionData session, JsonMap body) {
  final errors = validateExpensePayload(body);
  final tripId = body['tripId'];
  if (tripId is String &&
      !errors.containsKey('tripId') &&
      session.findTrip(tripId) == null) {
    errors['tripId'] = 'must reference a trip of this session';
  }
  if (errors.isNotEmpty) {
    throw ApiError.validation('Invalid expense', errors);
  }
}

Expense _findExpense(SessionData session, String id) {
  final expense = session.findExpense(id);
  if (expense == null) {
    throw ApiError.notFound('Expense $id not found');
  }
  return expense;
}

String _tripNameOf(SessionData session, Expense expense) {
  return session.findTrip(expense.tripId)?.name ?? '';
}

JsonMap _view(SessionData session, Expense expense) {
  return expense.toJson(tripName: _tripNameOf(session, expense));
}

int _byDateDescThenId(Expense a, Expense b) {
  final byDate = b.date.compareTo(a.date);
  return byDate != 0 ? byDate : a.id.compareTo(b.id);
}

import '../../core/http/api_client.dart';
import '../../core/http/json_decode.dart';
import '../../core/result.dart';
import '../models/expense.dart';

/// Despesas. O total geral vem de [SummaryRepository], não desta lista filtrada.
abstract interface class ExpenseRepository {
  Future<Result<List<Expense>>> list({
    String? tripId,
    ExpenseCategory? category,
    String? query,
  });

  Future<Result<Expense>> get(String id);

  Future<Result<Expense>> create(ExpenseDraft draft);

  Future<Result<Expense>> update(String id, ExpenseDraft draft);

  Future<Result<void>> delete(String id);
}

class HttpExpenseRepository implements ExpenseRepository {
  const HttpExpenseRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Expense>>> list({
    String? tripId,
    ExpenseCategory? category,
    String? query,
  }) async {
    final params = <String, String>{};
    if (tripId != null) {
      params['tripId'] = tripId;
    }
    if (category != null) {
      params['category'] = category.code;
    }
    final trimmed = query?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      params['q'] = trimmed;
    }
    final result = await _api.send(
      'GET',
      '/despesas',
      query: params.isEmpty ? null : params,
    );
    return switch (result) {
      Success(:final value) => decodeJsonList(value, Expense.fromJson),
      Failure(:final failure) => Failure<List<Expense>>(failure),
    };
  }

  @override
  Future<Result<Expense>> get(String id) => _single('GET', '/despesas/$id');

  @override
  Future<Result<Expense>> create(ExpenseDraft draft) =>
      _single('POST', '/despesas', body: draft.toJson());

  @override
  Future<Result<Expense>> update(String id, ExpenseDraft draft) =>
      _single('PUT', '/despesas/$id', body: draft.toJson());

  @override
  Future<Result<void>> delete(String id) async {
    final result = await _api.send('DELETE', '/despesas/$id');
    return switch (result) {
      Success() => Success<void>(null),
      Failure(:final failure) => Failure<void>(failure),
    };
  }

  Future<Result<Expense>> _single(
    String method,
    String path, {
    Object? body,
  }) async {
    final result = await _api.send(method, path, body: body);
    return switch (result) {
      Success(:final value) => decodeJson(value, Expense.fromJson),
      Failure(:final failure) => Failure<Expense>(failure),
    };
  }
}

import '../../core/http/api_client.dart';
import '../../core/http/json_decode.dart';
import '../../core/result.dart';
import '../models/financial_summary.dart';

/// Totais de toda a sessão. Sem filtros: a Home e as Despesas usam o total geral.
abstract interface class SummaryRepository {
  Future<Result<FinancialSummary>> load();
}

class HttpSummaryRepository implements SummaryRepository {
  const HttpSummaryRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<FinancialSummary>> load() async {
    final result = await _api.send('GET', '/summary');
    return switch (result) {
      Success(:final value) => decodeJson(value, FinancialSummary.fromJson),
      Failure(:final failure) => Failure<FinancialSummary>(failure),
    };
  }
}

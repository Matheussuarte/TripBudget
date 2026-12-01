import '../../core/http/api_client.dart';
import '../../core/http/json_decode.dart';
import '../../core/result.dart';
import '../models/trip.dart';

/// Viagens. Filtros são aplicados pelo servidor (contrato §4).
abstract interface class TripRepository {
  Future<Result<List<Trip>>> list({
    TripStatus? status,
    TripCategory? category,
    String? query,
  });

  Future<Result<Trip>> get(String id);

  Future<Result<Trip>> create(TripDraft draft);

  Future<Result<Trip>> update(String id, TripDraft draft);

  /// Remove a viagem e as despesas vinculadas em uma operação (RN11).
  Future<Result<void>> delete(String id);
}

class HttpTripRepository implements TripRepository {
  const HttpTripRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Trip>>> list({
    TripStatus? status,
    TripCategory? category,
    String? query,
  }) async {
    final params = <String, String>{};
    if (status != null) {
      params['status'] = status.code;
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
      '/viagens',
      query: params.isEmpty ? null : params,
    );
    return switch (result) {
      Success(:final value) => decodeJsonList(value, Trip.fromJson),
      Failure(:final failure) => Failure<List<Trip>>(failure),
    };
  }

  @override
  Future<Result<Trip>> get(String id) => _single('GET', '/viagens/$id');

  @override
  Future<Result<Trip>> create(TripDraft draft) =>
      _single('POST', '/viagens', body: draft.toJson());

  @override
  Future<Result<Trip>> update(String id, TripDraft draft) =>
      _single('PUT', '/viagens/$id', body: draft.toJson());

  @override
  Future<Result<void>> delete(String id) async {
    final result = await _api.send('DELETE', '/viagens/$id');
    return switch (result) {
      Success() => Success<void>(null),
      Failure(:final failure) => Failure<void>(failure),
    };
  }

  Future<Result<Trip>> _single(
    String method,
    String path, {
    Object? body,
  }) async {
    final result = await _api.send(method, path, body: body);
    return switch (result) {
      Success(:final value) => decodeJson(value, Trip.fromJson),
      Failure(:final failure) => Failure<Trip>(failure),
    };
  }
}

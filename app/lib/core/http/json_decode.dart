import '../../data/models/json_map.dart';
import '../failure.dart';
import '../result.dart';

/// Converte o JSON recebido em modelo. Formato inesperado vira falha, não exceção.
Result<T> decodeJson<T>(Object? raw, T Function(JsonMap json) fromJson) {
  if (raw is! JsonMap) {
    return Failure<T>(const AppFailure(FailureKind.unexpectedResponse));
  }
  try {
    return Success<T>(fromJson(raw));
  } on TypeError {
    return Failure<T>(const AppFailure(FailureKind.unexpectedResponse));
  } on FormatException {
    return Failure<T>(const AppFailure(FailureKind.unexpectedResponse));
  }
}

/// Converte uma lista JSON em lista de modelos, com a mesma tolerância de [decodeJson].
Result<List<T>> decodeJsonList<T>(
  Object? raw,
  T Function(JsonMap json) fromJson,
) {
  if (raw is! List) {
    return Failure<List<T>>(const AppFailure(FailureKind.unexpectedResponse));
  }
  try {
    return Success<List<T>>([
      for (final item in raw) fromJson(item as JsonMap),
    ]);
  } on TypeError {
    return Failure<List<T>>(const AppFailure(FailureKind.unexpectedResponse));
  } on FormatException {
    return Failure<List<T>>(const AppFailure(FailureKind.unexpectedResponse));
  }
}

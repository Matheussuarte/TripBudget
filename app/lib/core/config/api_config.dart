import 'package:flutter/foundation.dart';

/// Endereço da MockServer conforme `docs/api-contract.md` §1.
abstract final class ApiConfig {
  static const _port = 8080;

  /// Permite apontar para outro endereço: `--dart-define=API_BASE_URL=...`.
  static const _override = String.fromEnvironment('API_BASE_URL');

  /// Android emulador acessa o computador host por 10.0.2.2; os demais usam localhost.
  static Uri baseUrlFor(TargetPlatform platform) {
    if (_override.isNotEmpty) {
      return Uri.parse(_override);
    }
    final host = platform == TargetPlatform.android ? '10.0.2.2' : 'localhost';
    return Uri(scheme: 'http', host: host, port: _port);
  }
}

import 'package:flutter/foundation.dart';

/// Notifica somente enquanto o ViewModel estiver ativo. Respostas que chegam
/// depois do descarte não devem reconstruir uma tela que já saiu da árvore.
mixin SafeNotifier on ChangeNotifier {
  bool _disposed = false;

  bool get isDisposed => _disposed;

  void safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

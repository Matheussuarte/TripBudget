import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Abas da área logada.
enum AppTab { home, trips, expenses }

/// Contrato de navegação. ViewModels e Views dependem apenas desta interface;
/// nenhum ViewModel usa Navigator ou BuildContext.
abstract interface class AppCoordinator {
  /// Aba exibida na área logada.
  ValueListenable<AppTab> get tab;

  /// Incrementa após qualquer alteração salva; as abas recarregam ao observar.
  ValueListenable<int> get dataVersion;

  /// Constrói a Scene de uma aba.
  Widget buildTab(AppTab tab);

  void selectTab(AppTab tab);

  /// Abre o detalhe da viagem. Retorna `true` se ela foi editada ou excluída.
  Future<bool> openTripDetails(String tripId);

  /// Abre o formulário de viagem (criação se [tripId] for nulo).
  /// Retorna `true` se salvou.
  Future<bool> openTripForm({String? tripId});

  /// Abre o formulário de despesa (criação se [expenseId] for nulo).
  /// [tripId] pré-seleciona a viagem em uma criação. Retorna `true` se houve alteração.
  Future<bool> openExpenseForm({String? expenseId, String? tripId});

  /// Fecha a tela atual devolvendo [result] a quem a abriu.
  void dismiss([bool result = false]);
}

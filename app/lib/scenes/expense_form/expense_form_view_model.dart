import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/format/formats.dart';
import '../../core/navigation/app_coordinator.dart';
import '../../core/presentation/load_state.dart';
import '../../core/presentation/safe_notifier.dart';
import '../../core/result.dart';
import '../../data/models/expense.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/repositories/trip_repository.dart';

/// Validação de apresentação do formulário de despesa (RN02, RN05, RN15).
Map<String, String> validateExpenseInput({
  required String? tripId,
  required String description,
  required String amountText,
  required ExpenseCategory? category,
  required DateTime? date,
}) {
  final amount = parseAmount(amountText);
  return {
    if (tripId == null) 'tripId': 'Selecione a viagem.',
    if (description.trim().isEmpty) 'description': 'Informe a descrição.',
    if (amountText.trim().isEmpty)
      'amount': 'Informe o valor.'
    else if (amount == null || amount <= 0)
      'amount': 'Informe um valor maior que zero.'
    else if (!hasAtMostTwoDecimals(amountText))
      'amount': 'Use no máximo duas casas decimais.',
    if (category == null) 'category': 'Selecione a categoria.',
    if (date == null) 'date': 'Informe a data da despesa.',
  };
}

class ExpenseFormViewModel extends ChangeNotifier with SafeNotifier {
  ExpenseFormViewModel({
    required this.expenseId,
    required String? presetTripId,
    required this.tripRepository,
    required this.expenseRepository,
    required this.coordinator,
  }) : _tripId = presetTripId;

  /// Nulo na criação; preenchido na edição.
  final String? expenseId;
  final TripRepository tripRepository;
  final ExpenseRepository expenseRepository;
  final AppCoordinator coordinator;

  LoadState _state = LoadState.loading;
  List<Trip> _trips = const [];
  String? _tripId;
  String _description = '';
  String _amountText = '';
  ExpenseCategory? _category;
  DateTime? _date;
  String _notes = '';
  Map<String, String> _fieldErrors = const {};
  String? _formError;
  bool _saving = false;
  bool _deleting = false;

  LoadState get state => _state;
  bool get isEditing => expenseId != null;
  List<Trip> get trips => _trips;
  String? get tripId => _tripId;
  String get description => _description;
  String get amountText => _amountText;
  ExpenseCategory? get category => _category;
  DateTime? get date => _date;
  String get notes => _notes;
  Map<String, String> get fieldErrors => _fieldErrors;
  String? get formError => _formError;
  bool get saving => _saving;
  bool get deleting => _deleting;
  bool get hasTrips => _trips.isNotEmpty;

  Future<void> load() async {
    _state = LoadState.loading;
    _formError = null;
    safeNotify();

    final tripsResult = await tripRepository.list();
    if (isDisposed) {
      return;
    }
    if (tripsResult case Failure(:final failure)) {
      _formError = failure.message;
      _state = LoadState.failure;
      safeNotify();
      return;
    }
    _trips = (tripsResult as Success<List<Trip>>).value;

    final id = expenseId;
    if (id != null) {
      final result = await expenseRepository.get(id);
      if (isDisposed) {
        return;
      }
      switch (result) {
        case Success(:final value):
          _tripId = value.tripId;
          _description = value.description;
          _amountText = formatAmountInput(value.amount);
          _category = value.category;
          _date = value.date;
          _notes = value.notes ?? '';
        case Failure(:final failure):
          _formError = failure.message;
          _state = LoadState.failure;
          safeNotify();
          return;
      }
    }
    _state = LoadState.ready;
    safeNotify();
  }

  void updateTrip(String? value) => _set(() => _tripId = value, 'tripId');

  void updateDescription(String value) =>
      _set(() => _description = value, 'description');

  void updateAmount(String value) => _set(() => _amountText = value, 'amount');

  void updateCategory(ExpenseCategory? value) =>
      _set(() => _category = value, 'category');

  void updateDate(DateTime value) => _set(() => _date = value, 'date');

  void updateNotes(String value) => _set(() => _notes = value, null);

  void _set(void Function() change, String? field) {
    change();
    if (field != null) {
      _fieldErrors = {..._fieldErrors}..remove(field);
    }
    _formError = null;
    safeNotify();
  }

  Future<void> submit() async {
    if (_saving || _deleting) {
      return;
    }
    final errors = validateExpenseInput(
      tripId: _tripId,
      description: _description,
      amountText: _amountText,
      category: _category,
      date: _date,
    );
    if (errors.isNotEmpty) {
      _fieldErrors = errors;
      safeNotify();
      return;
    }

    _saving = true;
    _formError = null;
    safeNotify();

    // try/finally: _saving volta a false mesmo se o repositório lançar.
    try {
      final draft = ExpenseDraft(
        tripId: _tripId!,
        description: _description.trim(),
        amount: parseAmount(_amountText)!,
        category: _category!,
        date: _date!,
        notes: optionalNotes(_notes),
      );
      final result = switch (expenseId) {
        null => await expenseRepository.create(draft),
        final id => await expenseRepository.update(id, draft),
      };

      if (isDisposed) {
        return;
      }
      switch (result) {
        case Success():
          coordinator.dismiss(true);
        case Failure(:final failure):
          _applyFailure(failure);
      }
    } finally {
      _saving = false;
      safeNotify();
    }
  }

  /// Exclui a despesa. Chamado somente após confirmação na View.
  Future<void> delete() async {
    final id = expenseId;
    if (id == null || _deleting || _saving) {
      return;
    }
    _deleting = true;
    _formError = null;
    safeNotify();

    try {
      final result = await expenseRepository.delete(id);
      if (isDisposed) {
        return;
      }
      switch (result) {
        case Success():
          coordinator.dismiss(true);
        case Failure(:final failure):
          _formError = failure.message;
      }
    } finally {
      _deleting = false;
      safeNotify();
    }
  }

  void _applyFailure(AppFailure failure) {
    if (failure.kind == FailureKind.validation && failure.fields.isNotEmpty) {
      _fieldErrors = {
        for (final key in failure.fields.keys) key: 'Verifique este campo.',
      };
      return;
    }
    _formError = failure.message;
  }
}

String? optionalNotes(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/format/formats.dart';
import '../../core/navigation/app_coordinator.dart';
import '../../core/presentation/load_state.dart';
import '../../core/presentation/safe_notifier.dart';
import '../../core/result.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/trip_repository.dart';

/// Validação de apresentação do formulário de viagem. A API valida de novo (RN15).
Map<String, String> validateTripInput({
  required String name,
  required String destination,
  required DateTime? startDate,
  required DateTime? endDate,
  required String budgetText,
  required TripCategory? category,
}) {
  final budget = parseAmount(budgetText);
  return {
    if (name.trim().isEmpty) 'name': 'Informe o nome da viagem.',
    if (destination.trim().isEmpty) 'destination': 'Informe o destino.',
    if (startDate == null) 'startDate': 'Informe a data de início.',
    if (endDate == null) 'endDate': 'Informe a data de término.',
    if (startDate != null && endDate != null && endDate.isBefore(startDate))
      'endDate': 'A data de término não pode ser anterior à de início.',
    if (budgetText.trim().isEmpty)
      'budget': 'Informe o orçamento.'
    else if (budget == null || budget <= 0)
      'budget': 'Informe um valor maior que zero.'
    else if (!hasAtMostTwoDecimals(budgetText))
      'budget': 'Use no máximo duas casas decimais.',
    if (category == null) 'category': 'Selecione a categoria.',
  };
}

class TripFormViewModel extends ChangeNotifier with SafeNotifier {
  TripFormViewModel({
    required this.tripId,
    required this.tripRepository,
    required this.coordinator,
  });

  /// Nulo na criação; preenchido na edição.
  final String? tripId;
  final TripRepository tripRepository;
  final AppCoordinator coordinator;

  LoadState _state = LoadState.loading;
  String _name = '';
  String _destination = '';
  DateTime? _startDate;
  DateTime? _endDate;
  String _budgetText = '';
  TripCategory? _category;
  String _description = '';
  Map<String, String> _fieldErrors = const {};
  String? _formError;
  bool _saving = false;

  LoadState get state => _state;
  bool get isEditing => tripId != null;
  String get name => _name;
  String get destination => _destination;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String get budgetText => _budgetText;
  TripCategory? get category => _category;
  String get description => _description;
  String? get formError => _formError;
  bool get saving => _saving;
  Map<String, String> get fieldErrors => _fieldErrors;

  Future<void> load() async {
    final id = tripId;
    if (id == null) {
      _state = LoadState.ready;
      safeNotify();
      return;
    }
    _state = LoadState.loading;
    safeNotify();

    final result = await tripRepository.get(id);
    if (isDisposed) {
      return;
    }
    switch (result) {
      case Success(:final value):
        _name = value.name;
        _destination = value.destination;
        _startDate = value.startDate;
        _endDate = value.endDate;
        _budgetText = formatAmountInput(value.budget);
        _category = value.category;
        _description = value.description ?? '';
        _state = LoadState.ready;
      case Failure(:final failure):
        _formError = failure.message;
        _state = LoadState.failure;
    }
    safeNotify();
  }

  void updateName(String value) => _set(() => _name = value, 'name');

  void updateDestination(String value) =>
      _set(() => _destination = value, 'destination');

  void updateStartDate(DateTime value) =>
      _set(() => _startDate = value, 'startDate');

  void updateEndDate(DateTime value) => _set(() => _endDate = value, 'endDate');

  void updateBudget(String value) => _set(() => _budgetText = value, 'budget');

  void updateCategory(TripCategory? value) =>
      _set(() => _category = value, 'category');

  void updateDescription(String value) =>
      _set(() => _description = value, null);

  void _set(VoidCallback change, String? field) {
    change();
    if (field != null) {
      _fieldErrors = {..._fieldErrors}..remove(field);
    }
    _formError = null;
    safeNotify();
  }

  Future<void> submit() async {
    if (_saving) {
      return;
    }
    final errors = validateTripInput(
      name: _name,
      destination: _destination,
      startDate: _startDate,
      endDate: _endDate,
      budgetText: _budgetText,
      category: _category,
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
      final draft = TripDraft(
        name: _name.trim(),
        destination: _destination.trim(),
        startDate: _startDate!,
        endDate: _endDate!,
        budget: parseAmount(_budgetText)!,
        category: _category!,
        description: optionalText(_description),
      );
      final result = switch (tripId) {
        null => await tripRepository.create(draft),
        final id => await tripRepository.update(id, draft),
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

String? optionalText(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

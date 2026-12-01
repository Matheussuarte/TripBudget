import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/navigation/app_coordinator.dart';
import '../../core/presentation/load_state.dart';
import '../../core/presentation/safe_notifier.dart';
import '../../core/result.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/trip_repository.dart';

/// Tempo de espera após digitar antes de consultar a API.
const tripSearchDebounce = Duration(milliseconds: 300);

class TripsViewModel extends ChangeNotifier with SafeNotifier {
  TripsViewModel({required this.tripRepository, required this.coordinator}) {
    // Alterações de dados recarregam a lista sem perder busca e filtros.
    coordinator.dataVersion.addListener(_onDataChanged);
  }

  void _onDataChanged() => load();

  final TripRepository tripRepository;
  final AppCoordinator coordinator;

  LoadState _state = LoadState.loading;
  List<Trip> _trips = const [];
  String? _errorMessage;
  String _query = '';
  TripStatus? _status;
  int _latestRequest = 0;
  Timer? _debounce;

  LoadState get state => _state;
  List<Trip> get trips => _trips;
  String? get errorMessage => _errorMessage;
  String get query => _query;

  /// Filtro de status atual; `null` significa "Todas".
  TripStatus? get status => _status;

  bool get hasActiveFilter => _status != null || _query.trim().isNotEmpty;

  Future<void> load() async {
    final request = ++_latestRequest;
    _state = LoadState.loading;
    _errorMessage = null;
    safeNotify();

    final result = await tripRepository.list(status: _status, query: _query);

    // Só a resposta mais recente é aplicada; respostas antigas são descartadas.
    if (isDisposed || request != _latestRequest) {
      return;
    }
    switch (result) {
      case Success(:final value):
        _trips = value;
        _state = LoadState.ready;
      case Failure(:final failure):
        _state = LoadState.failure;
        _errorMessage = failure.message;
    }
    safeNotify();
  }

  void setQuery(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(tripSearchDebounce, load);
    safeNotify();
  }

  void selectStatus(TripStatus? status) {
    if (status == _status) {
      return;
    }
    _status = status;
    load();
  }

  Future<void> openTrip(String tripId) async {
    await coordinator.openTripDetails(tripId);
  }

  Future<void> openNewTrip() async {
    await coordinator.openTripForm();
  }

  @override
  void dispose() {
    coordinator.dataVersion.removeListener(_onDataChanged);
    _debounce?.cancel();
    super.dispose();
  }
}

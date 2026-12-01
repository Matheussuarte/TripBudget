import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/navigation/app_coordinator.dart';
import '../../core/presentation/load_state.dart';
import '../../core/presentation/safe_notifier.dart';
import '../../core/result.dart';
import '../../core/session/session_controller.dart';
import '../../data/models/financial_summary.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/summary_repository.dart';
import '../../data/repositories/trip_repository.dart';

/// Quantas viagens aparecem na Home; o restante fica em Viagens.
const homeTripLimit = 3;

class HomeViewModel extends ChangeNotifier with SafeNotifier {
  HomeViewModel({
    required this.summaryRepository,
    required this.tripRepository,
    required this.authRepository,
    required this.session,
    required this.coordinator,
  }) {
    coordinator.dataVersion.addListener(_onDataChanged);
  }

  void _onDataChanged() => load();

  final SummaryRepository summaryRepository;
  final TripRepository tripRepository;
  final AuthRepository authRepository;
  final SessionController session;
  final AppCoordinator coordinator;

  LoadState _state = LoadState.loading;
  FinancialSummary? _summary;
  List<Trip> _trips = const [];
  String? _errorMessage;
  bool _loggingOut = false;
  int _latestRequest = 0;

  LoadState get state => _state;
  FinancialSummary? get summary => _summary;
  String? get errorMessage => _errorMessage;
  bool get loggingOut => _loggingOut;
  bool get hasTrips => _trips.isNotEmpty;

  List<Trip> get recentTrips => _trips.take(homeTripLimit).toList();

  Future<void> load() async {
    final request = ++_latestRequest;
    _state = LoadState.loading;
    _errorMessage = null;
    safeNotify();

    final summaryResult = await summaryRepository.load();
    if (isDisposed || request != _latestRequest) {
      return;
    }
    final tripsResult = await tripRepository.list();
    if (isDisposed || request != _latestRequest) {
      return;
    }

    final failure = _firstFailure([summaryResult, tripsResult]);
    if (failure != null) {
      _state = LoadState.failure;
      _errorMessage = failure.message;
    } else {
      _summary = (summaryResult as Success<FinancialSummary>).value;
      _trips = (tripsResult as Success<List<Trip>>).value;
      _state = LoadState.ready;
    }
    safeNotify();
  }

  @override
  void dispose() {
    coordinator.dataVersion.removeListener(_onDataChanged);
    super.dispose();
  }

  Future<void> openTrip(String tripId) async {
    await coordinator.openTripDetails(tripId);
  }

  Future<void> openNewTrip() async {
    await coordinator.openTripForm();
  }

  void openAllTrips() => coordinator.selectTab(AppTab.trips);

  /// Encerra a sessão. Falha de rede não impede o logout local (contrato §5).
  Future<void> logout() async {
    if (_loggingOut) {
      return;
    }
    _loggingOut = true;
    safeNotify();
    await authRepository.logout();
    session.end(SessionEndReason.loggedOut);
  }

  AppFailure? _firstFailure(List<Result<Object?>> results) {
    for (final result in results) {
      if (result case Failure(:final failure)) {
        return failure;
      }
    }
    return null;
  }
}

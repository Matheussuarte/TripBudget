import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_coordinator.dart';
import '../../core/session/session_controller.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/summary_repository.dart';
import '../../data/repositories/trip_repository.dart';
import 'home_view.dart';
import 'home_view_model.dart';

/// Monta a Scene Home e carrega os dados ao ser criada.
abstract final class HomeFactory {
  static Widget make({
    required SummaryRepository summaryRepository,
    required TripRepository tripRepository,
    required AuthRepository authRepository,
    required SessionController session,
    required AppCoordinator coordinator,
  }) {
    return ChangeNotifierProvider<HomeViewModel>(
      create: (_) => HomeViewModel(
        summaryRepository: summaryRepository,
        tripRepository: tripRepository,
        authRepository: authRepository,
        session: session,
        coordinator: coordinator,
      )..load(),
      child: const HomeView(),
    );
  }
}

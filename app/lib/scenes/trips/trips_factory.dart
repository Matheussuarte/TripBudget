import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_coordinator.dart';
import '../../data/repositories/trip_repository.dart';
import 'trips_view.dart';
import 'trips_view_model.dart';

/// Monta a Scene Viagens e carrega a lista ao ser criada.
abstract final class TripsFactory {
  static Widget make({
    required TripRepository tripRepository,
    required AppCoordinator coordinator,
  }) {
    return ChangeNotifierProvider<TripsViewModel>(
      create: (_) => TripsViewModel(
        tripRepository: tripRepository,
        coordinator: coordinator,
      )..load(),
      child: const TripsView(),
    );
  }
}

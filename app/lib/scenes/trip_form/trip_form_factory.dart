import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_coordinator.dart';
import '../../data/repositories/trip_repository.dart';
import 'trip_form_view.dart';
import 'trip_form_view_model.dart';

/// Monta o formulário de viagem. Sem [tripId] cria; com ele, carrega e edita.
abstract final class TripFormFactory {
  static Widget make({
    String? tripId,
    required TripRepository tripRepository,
    required AppCoordinator coordinator,
  }) {
    return ChangeNotifierProvider<TripFormViewModel>(
      create: (_) => TripFormViewModel(
        tripId: tripId,
        tripRepository: tripRepository,
        coordinator: coordinator,
      )..load(),
      child: const TripFormView(),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_coordinator.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/repositories/trip_repository.dart';
import 'trip_details_view.dart';
import 'trip_details_view_model.dart';

/// Monta a Scene de detalhe da viagem e carrega viagem e despesas ao ser criada.
abstract final class TripDetailsFactory {
  static Widget make({
    required String tripId,
    required TripRepository tripRepository,
    required ExpenseRepository expenseRepository,
    required AppCoordinator coordinator,
  }) {
    return ChangeNotifierProvider<TripDetailsViewModel>(
      create: (_) => TripDetailsViewModel(
        tripId: tripId,
        tripRepository: tripRepository,
        expenseRepository: expenseRepository,
        coordinator: coordinator,
      )..load(),
      child: const TripDetailsView(),
    );
  }
}

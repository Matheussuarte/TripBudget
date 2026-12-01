import 'package:flutter/material.dart';

import '../../data/models/expense.dart';
import '../../data/models/trip.dart';

/// Ícones por categoria, conforme as telas de referência.
IconData tripCategoryIcon(TripCategory category) => switch (category) {
  TripCategory.leisure => Icons.flight_outlined,
  TripCategory.business => Icons.business_center_outlined,
};

IconData expenseCategoryIcon(ExpenseCategory category) => switch (category) {
  ExpenseCategory.food => Icons.restaurant_outlined,
  ExpenseCategory.transport => Icons.directions_car_outlined,
  ExpenseCategory.accommodation => Icons.hotel_outlined,
  ExpenseCategory.leisure => Icons.confirmation_number_outlined,
};

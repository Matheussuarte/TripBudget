import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../api_error.dart';
import '../civil_date.dart';
import '../json.dart';
import '../middleware/auth.dart';
import '../models.dart';
import '../store.dart';
import '../validation.dart';

/// Rotas de `/viagens`. O relógio define o status derivado das datas.
void registerTripRoutes(Router router, Clock clock) {
  router.get('/viagens', (Request request) {
    final query = request.url.queryParameters;
    final errors = validateTripQuery(query);
    if (errors.isNotEmpty) {
      throw ApiError.validation('Invalid filters', errors);
    }
    final session = request.session;
    final today = civilTodayInPalmas(clock);
    final statusFilter = query['status'];
    final categoryFilter = query['category'];
    final search = searchTerm(query);

    final matches = session.trips.where((trip) {
      if (statusFilter != null &&
          trip.statusOn(today).wireName != statusFilter) {
        return false;
      }
      if (categoryFilter != null && trip.category != categoryFilter) {
        return false;
      }
      if (search != null &&
          !trip.name.toLowerCase().contains(search) &&
          !trip.destination.toLowerCase().contains(search)) {
        return false;
      }
      return true;
    }).toList()..sort(_byStartThenId);

    return jsonResponse([
      for (final trip in matches) _view(session, trip, today),
    ]);
  });

  router.get('/viagens/<id>', (Request request, String id) {
    final session = request.session;
    final trip = _findTrip(session, id);
    return jsonResponse(_view(session, trip, civilTodayInPalmas(clock)));
  });

  router.post('/viagens', (Request request) async {
    final body = await readJsonObject(request);
    final errors = validateTripPayload(body);
    if (errors.isNotEmpty) {
      throw ApiError.validation('Invalid trip', errors);
    }
    final session = request.session;
    final trip = Trip.fromJson(body, id: session.nextTripId());
    session.addTrip(trip);
    return jsonResponse(
      _view(session, trip, civilTodayInPalmas(clock)),
      status: 201,
    );
  });

  router.put('/viagens/<id>', (Request request, String id) async {
    final body = await readJsonObject(request);
    final session = request.session;
    _findTrip(session, id);
    final errors = validateTripPayload(body);
    if (errors.isNotEmpty) {
      throw ApiError.validation('Invalid trip', errors);
    }
    final trip = Trip.fromJson(body, id: id);
    session.replaceTrip(trip);
    return jsonResponse(_view(session, trip, civilTodayInPalmas(clock)));
  });

  router.delete('/viagens/<id>', (Request request, String id) {
    final session = request.session;
    _findTrip(session, id);
    session.removeTrip(id);
    return noContent();
  });
}

Trip _findTrip(SessionData session, String id) {
  final trip = session.findTrip(id);
  if (trip == null) {
    throw ApiError.notFound('Trip $id not found');
  }
  return trip;
}

JsonMap _view(SessionData session, Trip trip, DateTime today) {
  return trip.toJson(
    spentCents: session.spentCentsFor(trip.id),
    status: trip.statusOn(today),
  );
}

int _byStartThenId(Trip a, Trip b) {
  final byDate = a.startDate.compareTo(b.startDate);
  return byDate != 0 ? byDate : a.id.compareTo(b.id);
}

import 'civil_date.dart';
import 'json.dart';
import 'models.dart';
import 'money.dart';

const _tripFields = {
  'name',
  'destination',
  'startDate',
  'endDate',
  'budget',
  'category',
  'description',
};

const _expenseFields = {
  'tripId',
  'description',
  'amount',
  'category',
  'date',
  'notes',
};

/// Valida o payload de POST/PUT de viagem. Retorna erros por campo.
Map<String, String> validateTripPayload(JsonMap body) {
  final errors = <String, String>{};
  _rejectUnknownFields(body, _tripFields, errors);
  _requiredText(body, 'name', errors);
  _requiredText(body, 'destination', errors);
  final start = _requiredDate(body, 'startDate', errors);
  final end = _requiredDate(body, 'endDate', errors);
  if (start != null && end != null && end.isBefore(start)) {
    errors['endDate'] = 'must not be before startDate';
  }
  _requiredAmount(body, 'budget', errors);
  _requiredOption(body, 'category', tripCategories, errors);
  _optionalText(body, 'description', errors);
  return errors;
}

/// Valida o payload de POST/PUT de despesa. O vínculo com a viagem da sessão
/// é verificado pela rota, pois depende dos dados armazenados.
Map<String, String> validateExpensePayload(JsonMap body) {
  final errors = <String, String>{};
  _rejectUnknownFields(body, _expenseFields, errors);
  _requiredText(body, 'tripId', errors);
  _requiredText(body, 'description', errors);
  _requiredAmount(body, 'amount', errors);
  _requiredOption(body, 'category', expenseCategories, errors);
  _requiredDate(body, 'date', errors);
  _optionalText(body, 'notes', errors);
  return errors;
}

/// Filtros aceitos em `GET /viagens`: status, category e q.
Map<String, String> validateTripQuery(Map<String, String> query) {
  final errors = unknownQueryErrors(query, {'status', 'category', 'q'});
  final status = query['status'];
  if (status != null && !tripStatusFilters.contains(status)) {
    errors['status'] = 'must be upcoming, inProgress or completed';
  }
  final category = query['category'];
  if (category != null && !tripCategories.contains(category)) {
    errors['category'] = 'must be one of: ${tripCategories.join(', ')}';
  }
  return errors;
}

/// Filtros aceitos em `GET /despesas`: tripId, category e q.
Map<String, String> validateExpenseQuery(Map<String, String> query) {
  final errors = unknownQueryErrors(query, {'tripId', 'category', 'q'});
  final category = query['category'];
  if (category != null && !expenseCategories.contains(category)) {
    errors['category'] = 'must be one of: ${expenseCategories.join(', ')}';
  }
  return errors;
}

/// Erros para parâmetros de consulta não suportados.
Map<String, String> unknownQueryErrors(
  Map<String, String> query,
  Set<String> allowed,
) {
  return {
    for (final key in query.keys)
      if (!allowed.contains(key)) key: 'is not a supported filter',
  };
}

/// Termo de busca normalizado; vazio equivale a ausência (contrato §4).
String? searchTerm(Map<String, String> query) {
  final value = query['q']?.trim().toLowerCase();
  return value == null || value.isEmpty ? null : value;
}

void _rejectUnknownFields(
  JsonMap body,
  Set<String> allowed,
  Map<String, String> errors,
) {
  for (final key in body.keys) {
    if (!allowed.contains(key)) {
      errors[key] = 'is read-only or unknown';
    }
  }
}

void _requiredText(JsonMap body, String key, Map<String, String> errors) {
  final value = body[key];
  if (value == null) {
    errors[key] = 'is required';
  } else if (value is! String) {
    errors[key] = 'must be text';
  } else if (value.trim().isEmpty) {
    errors[key] = 'must not be empty';
  }
}

void _optionalText(JsonMap body, String key, Map<String, String> errors) {
  final value = body[key];
  if (value != null && value is! String) {
    errors[key] = 'must be text or null';
  }
}

DateTime? _requiredDate(JsonMap body, String key, Map<String, String> errors) {
  final value = body[key];
  if (value == null) {
    errors[key] = 'is required';
    return null;
  }
  final date = parseCivilDate(value);
  if (date == null) {
    errors[key] = 'must be a valid date in YYYY-MM-DD format';
  }
  return date;
}

void _requiredAmount(JsonMap body, String key, Map<String, String> errors) {
  final value = body[key];
  if (value == null) {
    errors[key] = 'is required';
  } else if (amountToCents(value) == null) {
    errors[key] = 'must be a positive number with up to two decimal places';
  }
}

void _requiredOption(
  JsonMap body,
  String key,
  List<String> allowed,
  Map<String, String> errors,
) {
  final value = body[key];
  if (value == null) {
    errors[key] = 'is required';
  } else if (value is! String || !allowed.contains(value)) {
    errors[key] = 'must be one of: ${allowed.join(', ')}';
  }
}

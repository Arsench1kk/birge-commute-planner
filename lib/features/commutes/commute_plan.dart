import '../../core/api/json_fields.dart';
import 'trip_type.dart';

final class CommutePlan {
  CommutePlan({
    required this.id,
    required this.originPlaceKey,
    required this.destinationPlaceKey,
    required this.originSearch,
    required this.destinationSearch,
    required this.startDate,
    required Iterable<int> weekdays,
    required this.arrivalTime,
    required this.maxWalkMinutes,
    required this.tripType,
    this.note,
  }) : weekdays = List.unmodifiable(weekdays.toSet().toList()..sort());

  factory CommutePlan.fromJson(Json json) => CommutePlan(
    id: readField('id', () => json['id'] as String),
    originPlaceKey: readField(
      'originPlaceKey',
      () => json['originPlaceKey'] as String,
    ),
    destinationPlaceKey: readField(
      'destinationPlaceKey',
      () => json['destinationPlaceKey'] as String,
    ),
    originSearch: readField(
      'originSearch',
      () => json['originSearch'] as String,
    ),
    destinationSearch: readField(
      'destinationSearch',
      () => json['destinationSearch'] as String,
    ),
    startDate: readField('startDate', () {
      final raw = json['startDate'] as String;
      final date = DateTime.parse(raw);
      if (dateLabel(date) != raw) {
        throw const FormatException('Expected YYYY-MM-DD');
      }
      return date;
    }),
    weekdays: readField('weekdays', () {
      final list = json['weekdays'] as List<Object?>;
      if (list.isEmpty) {
        throw const FormatException('Choose at least one weekday');
      }
      return list.map((value) {
        final day = (value as num).toInt();
        if (value != day || day < 1 || day > 7) {
          throw const FormatException('Invalid ISO weekday');
        }
        return day;
      }).toList();
    }),
    arrivalTime: readField('arrivalTime', () {
      final time = json['arrivalTime'] as String;
      if (!validArrival(time)) throw const FormatException('Expected HH:mm');
      return time;
    }),
    maxWalkMinutes: readField('maxWalkMinutes', () {
      final value = json['maxWalkMinutes'] as num;
      if (!value.isFinite || value < 0 || value != value.toInt()) {
        throw const FormatException('Expected non-negative integer');
      }
      return value.toInt();
    }),
    tripType: readField(
      'tripType',
      () => TripType.values.byName(json['tripType'] as String),
    ),
    note: readField('note', () => json['note'] as String?),
  );

  final String id;
  final String originPlaceKey;
  final String destinationPlaceKey;
  final String originSearch;
  final String destinationSearch;
  final DateTime startDate;
  final List<int> weekdays;
  final String arrivalTime;
  final int maxWalkMinutes;
  final TripType tripType;
  final String? note;

  bool runsOn(DateTime day) =>
      dateLabel(day).compareTo(dateLabel(startDate)) >= 0 &&
      weekdays.contains(day.weekday);

  /// A null type means "all trip types".
  bool hasType(TripType? type) => type == null || tripType == type;

  static bool validArrival(String input) =>
      RegExp(r'^(?:[01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(input);

  CommutePlan copyWith({String? id, String? arrivalTime, TripType? tripType}) =>
      CommutePlan(
        id: id ?? this.id,
        originPlaceKey: originPlaceKey,
        destinationPlaceKey: destinationPlaceKey,
        originSearch: originSearch,
        destinationSearch: destinationSearch,
        startDate: startDate,
        weekdays: weekdays,
        arrivalTime: arrivalTime ?? this.arrivalTime,
        maxWalkMinutes: maxWalkMinutes,
        tripType: tripType ?? this.tripType,
        note: note,
      );

  Json toJson() => {
    'id': id,
    'originPlaceKey': originPlaceKey,
    'destinationPlaceKey': destinationPlaceKey,
    'originSearch': originSearch,
    'destinationSearch': destinationSearch,
    'startDate': dateLabel(startDate),
    'weekdays': weekdays,
    'arrivalTime': arrivalTime,
    'maxWalkMinutes': maxWalkMinutes,
    'tripType': tripType.name,
    'note': note,
  };
}

String dateLabel(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

DateTime almatyToday() {
  final local = DateTime.now().toUtc().add(const Duration(hours: 5));
  return DateTime(local.year, local.month, local.day);
}

const weekdayLabels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

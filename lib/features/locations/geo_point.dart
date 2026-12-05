import '../../core/api/json_fields.dart';

final class GeoPoint {
  const GeoPoint({required this.longitude, required this.latitude});

  factory GeoPoint.fromJson(Json json) {
    final coordinates = readField('coordinates', () {
      final values = json['coordinates'] as List<Object?>;
      if (values.length < 2) {
        throw const FormatException('Expected longitude and latitude');
      }
      return values;
    });
    return GeoPoint(
      longitude: readField(
        'coordinates[0]',
        () => _coordinate(coordinates[0], 180),
      ),
      latitude: readField(
        'coordinates[1]',
        () => _coordinate(coordinates[1], 90),
      ),
    );
  }

  final double longitude;
  final double latitude;

  static double _coordinate(Object? value, double bound) {
    final number = (value as num).toDouble();
    if (!number.isFinite || number.abs() > bound) {
      throw const FormatException('Out of range');
    }
    return number;
  }

  GeoPoint copyWith({double? longitude, double? latitude}) => GeoPoint(
    longitude: longitude ?? this.longitude,
    latitude: latitude ?? this.latitude,
  );

  Json toJson() => {
    'type': 'Point',
    'coordinates': [longitude, latitude],
  };
}

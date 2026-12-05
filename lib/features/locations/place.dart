import '../../core/api/json_fields.dart';
import 'geo_point.dart';

final class Place {
  const Place({
    required this.osmType,
    required this.osmId,
    required this.geometry,
    required this.query,
    this.name,
    this.city,
    this.street,
  });

  factory Place.fromJson(Json json, {required String query}) {
    final fields = readField('properties', () => json['properties'] as Json);
    return Place(
      osmType: readField('properties.osm_type', () {
        final type = fields['osm_type'] as String;
        if (!const {'N', 'W', 'R'}.contains(type)) {
          throw const FormatException('Invalid OSM type');
        }
        return type;
      }),
      osmId: readField('properties.osm_id', () {
        final id = fields['osm_id'] as num;
        if (id <= 0 || id != id.toInt()) {
          throw const FormatException('Invalid OSM ID');
        }
        return id.toInt();
      }),
      geometry: readField(
        'geometry',
        () => GeoPoint.fromJson(json['geometry'] as Json),
      ),
      name: readField('properties.name', () => fields['name'] as String?),
      city: readField('properties.city', () => fields['city'] as String?),
      street: readField('properties.street', () => fields['street'] as String?),
      query: query,
    );
  }

  final String osmType;
  final int osmId;
  final GeoPoint geometry;
  final String query;
  final String? name;
  final String? city;
  final String? street;

  String get key => '$osmType:$osmId';
  String get label => name ?? street ?? 'Точка $key';

  Uri get mapUri => Uri.https(
    'www.openstreetmap.org',
    '/${switch (osmType) {
      'W' => 'way',
      'R' => 'relation',
      _ => 'node',
    }}/$osmId',
  );

  Place copyWith({String? query, GeoPoint? geometry}) => Place(
    osmType: osmType,
    osmId: osmId,
    geometry: geometry ?? this.geometry,
    name: name,
    city: city,
    street: street,
    query: query ?? this.query,
  );

  Json toJson() => {
    'type': 'Feature',
    'properties': {
      'osm_type': osmType,
      'osm_id': osmId,
      'name': name,
      'city': city,
      'street': street,
    },
    'geometry': geometry.toJson(),
  };
}

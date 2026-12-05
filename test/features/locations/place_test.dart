import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:birge_commute_planner/features/locations/geo_point.dart';
import 'package:birge_commute_planner/features/locations/place.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Photon feature round-trips its nested GeoJSON', () {
    final original = FakeLocationsRepository.ab.toJson();
    final place = Place.fromJson(original, query: 'Abay');
    expect(place.toJson(), original);
    expect(place.key, 'N:2522351049');
    expect(place.geometry.longitude, greaterThan(place.geometry.latitude));
  });

  test('GeoPoint converts an integer longitude and preserves order', () {
    final point = GeoPoint.fromJson({
      'coordinates': [77, 43.25],
    });
    expect(point.toJson()['coordinates'], [77.0, 43.25]);
    expect(point.copyWith(latitude: 43.5).latitude, 43.5);
  });

  test('invalid coordinates produce a named FormatException', () {
    expect(
      () => GeoPoint.fromJson({
        'coordinates': ['77', 43.25],
      }),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'field',
          contains('coordinates[0]'),
        ),
      ),
    );
  });

  test('nullable name falls back to the OSM key and correct link type', () {
    final place = Place.fromJson({
      'geometry': {
        'coordinates': [77, 43.25],
      },
      'properties': {'osm_type': 'W', 'osm_id': 7},
    }, query: 'fixture');
    expect(place.name, isNull);
    expect(place.label, contains('W:7'));
    expect(place.mapUri.toString(), 'https://www.openstreetmap.org/way/7');
  });
}

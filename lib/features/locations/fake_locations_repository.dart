import '../../core/api/api_exception.dart';
import 'geo_point.dart';
import 'locations_repository.dart';
import 'place.dart';
import 'place_results.dart';

final class FakeLocationsRepository implements LocationsRepository {
  static const ab = Place(
    osmType: 'N',
    osmId: 2522351049,
    name: 'Абай',
    city: 'Алматы',
    query: 'Abay',
    geometry: GeoPoint(longitude: 76.94845, latitude: 43.24255),
  );
  static const sat = Place(
    osmType: 'N',
    osmId: 12468984476,
    name: 'Сатпаева',
    city: 'Алматы',
    query: 'Satpayev',
    geometry: GeoPoint(longitude: 76.89545, latitude: 43.23552),
  );
  static const other = Place(
    osmType: 'N',
    osmId: 2522351050,
    name: 'Площадь Абая',
    city: 'Алматы',
    query: 'Abay',
    geometry: GeoPoint(longitude: 76.956, latitude: 43.245),
  );
  static const places = [ab, sat, other];

  ApiException? nextError;

  @override
  Future<PlaceResults> search(String query) async {
    if (nextError case final error?) {
      nextError = null;
      throw error;
    }
    final needle = query.toLowerCase().trim();
    return PlaceResults(
      places
          .where(
            (place) =>
                '${place.label} ${place.query}'.toLowerCase().contains(needle),
          )
          .map((place) => place.copyWith(query: query)),
    );
  }
}

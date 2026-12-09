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
    street: 'проспект Абая',
    city: 'Алматы',
    query: 'Abay',
    geometry: GeoPoint(longitude: 76.94845, latitude: 43.24255),
  );
  static const sat = Place(
    osmType: 'N',
    osmId: 12468984476,
    name: 'Сатпаева',
    street: 'улица Сатпаева',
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
  // Additional streets use demo IDs and approximate pins.
  static const places = [
    ab,
    sat,
    other,
    Place(
      osmType: 'W',
      osmId: 1,
      name: 'проспект Достык',
      city: 'Алматы',
      query: 'Dostyk',
      geometry: GeoPoint(longitude: 76.959, latitude: 43.239),
    ),
    Place(
      osmType: 'W',
      osmId: 2,
      name: 'улица Тимирязева',
      city: 'Алматы',
      query: 'Timiryazev',
      geometry: GeoPoint(longitude: 76.923, latitude: 43.228),
    ),
    Place(
      osmType: 'W',
      osmId: 3,
      name: 'улица Жандосова',
      city: 'Алматы',
      query: 'Zhandosov',
      geometry: GeoPoint(longitude: 76.891, latitude: 43.225),
    ),
    Place(
      osmType: 'W',
      osmId: 4,
      name: 'улица Розыбакиева',
      city: 'Алматы',
      query: 'Rozybakiyev',
      geometry: GeoPoint(longitude: 76.893, latitude: 43.220),
    ),
    Place(
      osmType: 'W',
      osmId: 5,
      name: 'улица Жибек Жолы',
      city: 'Алматы',
      query: 'Zhibek Zholy',
      geometry: GeoPoint(longitude: 76.946, latitude: 43.262),
    ),
  ];

  ApiException? nextError;

  @override
  Future<PlaceResults> search(String query) async {
    if (nextError case final error?) {
      nextError = null;
      throw error;
    }
    final terms = query.trim().toLowerCase().split(RegExp(r'\s+'));
    return PlaceResults(
      places
          .where((place) {
            final text = [
              place.label,
              place.query,
              ?place.street,
              ?place.city,
            ].join(' ').toLowerCase();
            return terms.every(text.contains);
          })
          .map((place) => place.copyWith(query: query)),
    );
  }
}

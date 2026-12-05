import 'place_results.dart';

abstract interface class LocationsRepository {
  Future<PlaceResults> search(String query);
}

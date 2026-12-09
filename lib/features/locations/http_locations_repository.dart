import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_fields.dart';
import '../../core/storage/catalogue_cache.dart';
import 'locations_repository.dart';
import 'place.dart';
import 'place_results.dart';

final class HttpLocationsRepository implements LocationsRepository {
  const HttpLocationsRepository(this._api, this._cache);

  final ApiClient _api;
  final CatalogueCache _cache;

  @override
  Future<PlaceResults> search(String query) async {
    try {
      final response = await _api.get(
        '/api/',
        query: {'q': query, 'bbox': '76.80,43.15,77.05,43.36', 'limit': '12'},
      );
      final responseJson = parseResource('Photon', () => response as Json);
      final places = _parse(responseJson, query);
      await _cache.write(query, responseJson);
      return PlaceResults(places);
    } on NoConnectionException {
      final cached = await _cache.read(query);
      if (cached == null) rethrow;
      try {
        return PlaceResults(_parse(cached, query), stale: true);
      } on BadResponseException {
        throw const NoConnectionException();
      }
    } on BadResponseException catch (error) {
      log(error.message, name: 'locations');
      rethrow;
    }
  }

  List<Place> _parse(Json json, String query) => parseResource('Photon', () {
    final features = readField(
      'features',
      () => json['features'] as List<Object?>,
    );
    return [
      for (var index = 0; index < features.length; index++)
        readField(
          'features[$index]',
          () => Place.fromJson(features[index] as Json, query: query),
        ),
    ];
  });
}

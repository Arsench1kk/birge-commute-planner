import 'dart:convert';
import 'dart:io';

import 'package:birge_commute_planner/core/api/api_client.dart';
import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/core/storage/catalogue_cache.dart';
import 'package:birge_commute_planner/core/storage/secure_store.dart';
import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:birge_commute_planner/features/locations/http_locations_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory directory;
  setUp(
    () async =>
        directory = await Directory.systemTemp.createTemp('birge-catalogue'),
  );
  tearDown(() async => directory.delete(recursive: true));

  HttpLocationsRepository repository(MockClient client) =>
      HttpLocationsRepository(
        ApiClient(
          client,
          host: Uri.https('photon.komoot.io'),
          secureStore: const SecureStore(FlutterSecureStorage()),
        ),
        CatalogueCache(directory: () async => directory),
      );

  test(
    'server query writes a matching durable stale fallback for no connection',
    () async {
      final online = repository(
        MockClient((request) async {
          expect(request.url.path, '/api/');
          expect(request.url.queryParameters['q'], 'Abay');
          expect(request.url.queryParameters['bbox'], isNotEmpty);
          return http.Response(
            jsonEncode({
              'features': [FakeLocationsRepository.ab.toJson()],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      expect((await online.search('Abay')).stale, isFalse);
      final offline = repository(
        MockClient((_) async => throw const SocketException('offline')),
      );
      final cached = await offline.search('Abay');
      expect(cached.stale, isTrue);
      expect(cached.places.single.label, 'Абай');
      await expectLater(
        offline.search('Satpayev'),
        throwsA(isA<NoConnectionException>()),
      );
      final serverFailure = repository(
        MockClient((_) async => http.Response('', 503)),
      );
      await expectLater(
        serverFailure.search('Abay'),
        throwsA(isA<ServerException>()),
      );
    },
  );

  test(
    'two search results survive concurrent writes and a cold cache reopen',
    () async {
      final cache = CatalogueCache(directory: () async => directory);
      await Future.wait([
        cache.write('Abay', {
          'features': [1],
        }),
        cache.write('Satpayev', {
          'features': [2],
        }),
      ]);
      final reopened = CatalogueCache(directory: () async => directory);
      expect(await reopened.read('Abay'), {
        'features': [1],
      });
      expect(await reopened.read('Satpayev'), {
        'features': [2],
      });
      expect(await reopened.read('Unknown'), isNull);
    },
  );

  test('malformed provider data reports resource and JSON field', () async {
    final repositoryWithBadResponse = repository(
      MockClient(
        (_) async => http.Response(
          '{"features":[{"properties":{"osm_type":"N","osm_id":"wrong"}}]}',
          200,
        ),
      ),
    );
    await expectLater(
      repositoryWithBadResponse.search('Abay'),
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.message,
          'message',
          allOf(contains('Photon'), contains('osm_id')),
        ),
      ),
    );
  });

  test(
    'passes a street and house query to Photon and keeps the address',
    () async {
      const query = 'Розыбакиева 247';
      final online = repository(
        MockClient((request) async {
          expect(request.url.queryParameters['q'], query);
          expect(request.url.queryParameters['limit'], '12');
          return http.Response(
            jsonEncode({
              'features': [
                {
                  'properties': {
                    'osm_type': 'W',
                    'osm_id': 42,
                    'city': 'Алматы',
                    'street': 'улица Розыбакиева',
                    'housenumber': '247',
                  },
                  'geometry': {
                    'coordinates': [76.893, 43.220],
                  },
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      final place = (await online.search(query)).places.single;
      expect(place.label, 'улица Розыбакиева 247');
      expect(place.address, 'Алматы');
      final renamed = await repository(
        MockClient((_) async => throw const SocketException('offline')),
      ).search(query);
      expect(renamed.places.single.houseNumber, '247');
    },
  );
}

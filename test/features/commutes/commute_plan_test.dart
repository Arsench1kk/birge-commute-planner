import 'package:birge_commute_planner/features/commutes/commute_details.dart';
import 'package:birge_commute_planner/features/commutes/commute_plan.dart';
import 'package:birge_commute_planner/features/commutes/fake_commutes_repository.dart';
import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:birge_commute_planner/features/locations/place.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fixture = FakeCommutesRepository.sample;
  test('plan round-trips dates weekdays and optional notes', () {
    final parsed = CommutePlan.fromJson({
      ...fixture.toJson(),
      'note': null,
      'maxWalkMinutes': 12.0,
    });
    expect(parsed.note, isNull);
    expect(parsed.maxWalkMinutes, 12);
    expect(CommutePlan.fromJson(parsed.toJson()).toJson(), parsed.toJson());
    expect(parsed.copyWith(arrivalTime: '09:00').arrivalTime, '09:00');
    expect(parsed.arrivalTime, '08:30');
  });

  test('rejects invalid date, weekdays, time and walking limit', () {
    for (final (key, value) in [
      ('startDate', '2026-02-31'),
      ('weekdays', [0]),
      ('arrivalTime', '25:00'),
      ('maxWalkMinutes', '10'),
    ]) {
      expect(
        () => CommutePlan.fromJson({...fixture.toJson(), key: value}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'field',
            contains(key),
          ),
        ),
      );
    }
  });

  test(
    'recurrence excludes dates before starting and days outside the schedule',
    () {
      expect(fixture.runsOn(DateTime(2025, 12, 31)), isFalse);
      expect(fixture.runsOn(DateTime(2026, 1, 5)), isTrue);
      expect(fixture.runsOn(DateTime(2026, 1, 4)), isFalse);
    },
  );

  test('joins full OSM keys and leaves a missing place absent', () {
    final wrong = Place.fromJson({
      ...FakeLocationsRepository.ab.toJson(),
      'properties': {
        'osm_type': 'W',
        'osm_id': FakeLocationsRepository.ab.osmId,
      },
    }, query: 'Abay');
    final incomplete = CommuteDetails.join(fixture, [
      wrong,
      FakeLocationsRepository.sat,
    ]);
    expect(incomplete.origin, isNull);
    expect(incomplete.destination?.key, fixture.destinationPlaceKey);
    expect(incomplete.directionsUri, isNull);
    expect(
      incomplete.returnDraft().plan.destinationPlaceKey,
      fixture.originPlaceKey,
    );
    final full = CommuteDetails.join(fixture, FakeLocationsRepository.places);
    expect(full.origin?.label, 'Абай');
    expect(full.directionsUri?.host, 'www.openstreetmap.org');
    expect(full.directionsUri?.path, '/directions');
    expect(
      full.directionsUri?.queryParameters['route'],
      '43.24255,76.94845;43.23552,76.89545',
    );
  });
}

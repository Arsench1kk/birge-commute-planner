import 'dart:async';

import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:birge_commute_planner/features/locations/locations_notifier.dart';
import 'package:birge_commute_planner/features/locations/locations_repository.dart';
import 'package:birge_commute_planner/features/locations/place_results.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loading state resolves to the requested catalogue data', () async {
    final state = LocationsNotifier(FakeLocationsRepository(), 'Abay');
    addTearDown(state.dispose);
    final load = state.load();
    expect(state.loading, isTrue);
    await load;
    expect(state.items, hasLength(2));
    expect(state.loading, isFalse);
  });

  test('offline remains an error until Retry succeeds', () async {
    final repo = FakeLocationsRepository()
      ..nextError = const NoConnectionException();
    final state = LocationsNotifier(repo, 'Satpayev');
    addTearDown(state.dispose);
    await state.load();
    expect(state.error, isA<NoConnectionException>());
    await state.load();
    expect(state.error, isNull);
    expect(state.items.single.key, FakeLocationsRepository.sat.key);
  });

  testWidgets(
    'debounce schedules one server query and guards an older response',
    (tester) async {
      final repo = _PendingLocations();
      final state = LocationsNotifier(repo, 'Abay');
      addTearDown(state.dispose);
      final first = state.load();
      state.changeQuery('Sa');
      state.changeQuery('Sat');
      await tester.pump(const Duration(milliseconds: 449));
      expect(repo.queries, ['Abay']);
      await tester.pump(const Duration(milliseconds: 1));
      expect(repo.queries, ['Abay', 'Sat']);
      repo.pending.last.complete(PlaceResults([FakeLocationsRepository.sat]));
      await tester.pump();
      repo.pending.first.complete(PlaceResults([FakeLocationsRepository.ab]));
      await first;
      expect(state.items.single.key, FakeLocationsRepository.sat.key);
    },
  );

  test('a request completing after dispose sends no notification', () async {
    final repo = _PendingLocations();
    final state = LocationsNotifier(repo, 'Abay');
    var notifications = 0;
    state.addListener(() => notifications++);
    final load = state.load();
    state.dispose();
    repo.pending.single.complete(PlaceResults([FakeLocationsRepository.ab]));
    await load;
    expect(notifications, 1);
  });
}

class _PendingLocations implements LocationsRepository {
  final queries = <String>[];
  final pending = <Completer<PlaceResults>>[];

  @override
  Future<PlaceResults> search(String query) {
    queries.add(query);
    final next = Completer<PlaceResults>();
    pending.add(next);
    return next.future;
  }
}

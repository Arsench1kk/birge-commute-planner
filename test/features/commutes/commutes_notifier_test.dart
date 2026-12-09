import 'dart:async';

import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/features/commutes/commute_plan.dart';
import 'package:birge_commute_planner/features/commutes/commutes_notifier.dart';
import 'package:birge_commute_planner/features/commutes/commutes_repository.dart';
import 'package:birge_commute_planner/features/commutes/fake_commutes_repository.dart';
import 'package:birge_commute_planner/features/commutes/trip_type.dart';
import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads plans and selects those assigned to the weekday', () async {
    final state = CommutesNotifier(
      FakeCommutesRepository(),
      FakeLocationsRepository(),
      () async {},
    );
    addTearDown(state.dispose);
    await state.load();
    expect(state.plansOn(DateTime(2026, 1, 5)), hasLength(1));
    expect(state.plansOn(DateTime(2026, 1, 4)), isEmpty);
    expect((await state.details(state.items.single.id)).origin?.label, 'Абай');
  });

  test('offline shows last error and retry restores the collection', () async {
    final repository = FakeCommutesRepository()
      ..nextError = const NoConnectionException();
    final state = CommutesNotifier(
      repository,
      FakeLocationsRepository(),
      () async {},
    );
    addTearDown(state.dispose);
    await state.load();
    expect(state.error, isA<NoConnectionException>());
    await state.load();
    expect(state.items, hasLength(1));
    repository.nextError = const NoConnectionException();
    await expectLater(
      state.delete('demo'),
      throwsA(isA<NoConnectionException>()),
    );
    expect(state.items, hasLength(1));
  });

  test('401 clears private state and calls the auth boundary', () async {
    final repository = FakeCommutesRepository();
    var invalidations = 0;
    final state = CommutesNotifier(
      repository,
      FakeLocationsRepository(),
      () async {
        invalidations++;
      },
    );
    addTearDown(state.dispose);
    await state.load();
    repository.nextError = const UnauthorizedException();
    await state.load();
    expect(state.items, isEmpty);
    expect(invalidations, 1);
  });

  test('the type filter narrows the view and keeps the loaded list', () async {
    final work = FakeCommutesRepository.sample.copyWith(
      id: 'work',
      tripType: TripType.work,
    );
    final state = CommutesNotifier(
      FakeCommutesRepository(seed: [FakeCommutesRepository.sample, work]),
      FakeLocationsRepository(),
      () async {},
    );
    addTearDown(state.dispose);
    await state.load();
    var notified = 0;
    state.addListener(() => notified++);

    state.setFilter(TripType.work);
    expect(state.visible.single.id, 'work');
    expect(state.items, hasLength(2));
    expect(notified, 1);

    state.setFilter(TripType.work);
    expect(notified, 1);

    state.setFilter(null);
    expect(state.visible, hasLength(2));
  });

  test('two saves while one POST is pending only send one request', () async {
    final repository = _SlowSave();
    final state = CommutesNotifier(
      repository,
      FakeLocationsRepository(),
      () async {},
    );
    addTearDown(state.dispose);
    final draft = FakeCommutesRepository.sample.copyWith(id: '');
    final first = state.save(draft);
    expect(await state.save(draft), isNull);
    expect(repository.requests, 1);
    repository.result.complete(
      draft.copyWith(id: 'server', arrivalTime: '09:15'),
    );
    expect((await first)?.id, 'server');
    expect(state.items.single.arrivalTime, '09:15');
  });
}

class _SlowSave implements CommutesRepository {
  final result = Completer<CommutePlan>();
  int requests = 0;
  @override
  Future<CommutePlan> create(CommutePlan plan) {
    requests++;
    return result.future;
  }

  @override
  Future<void> delete(String id) async => throw UnimplementedError();
  @override
  Future<List<CommutePlan>> getAll() async => [];
  @override
  Future<CommutePlan> getById(String id) async => throw UnimplementedError();
  @override
  Future<CommutePlan> update(CommutePlan plan) async =>
      throw UnimplementedError();
}

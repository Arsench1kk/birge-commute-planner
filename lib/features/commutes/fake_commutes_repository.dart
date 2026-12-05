import '../../core/api/api_exception.dart';
import '../locations/fake_locations_repository.dart';
import 'commute_plan.dart';
import 'commutes_repository.dart';
import 'trip_type.dart';

final class FakeCommutesRepository implements CommutesRepository {
  FakeCommutesRepository({Iterable<CommutePlan>? seed})
    : _plans = {
        for (final plan in seed ?? [sample]) plan.id: plan,
      };

  static final sample = CommutePlan(
    id: 'demo',
    originPlaceKey: FakeLocationsRepository.ab.key,
    destinationPlaceKey: FakeLocationsRepository.sat.key,
    originSearch: 'Abay',
    destinationSearch: 'Satpayev',
    startDate: DateTime(2026, 1, 1),
    weekdays: const [1, 2, 3, 4, 5],
    arrivalTime: '08:30',
    maxWalkMinutes: 12,
    tripType: TripType.study,
    note: 'Выехать чуть раньше в понедельник',
  );

  final Map<String, CommutePlan> _plans;
  int _next = 1;
  ApiException? nextError;

  void _check() {
    if (nextError case final failure?) {
      nextError = null;
      throw failure;
    }
  }

  CommutePlan _find(String id) =>
      _plans[id] ?? (throw const NotFoundException());

  @override
  Future<List<CommutePlan>> getAll() async {
    _check();
    return _plans.values.toList();
  }

  @override
  Future<CommutePlan> getById(String id) async {
    _check();
    return _find(id);
  }

  @override
  Future<CommutePlan> create(CommutePlan plan) async {
    _check();
    while (_plans.containsKey('demo-$_next')) {
      _next++;
    }
    final saved = plan.copyWith(id: 'demo-${_next++}');
    _plans[saved.id] = saved;
    return saved;
  }

  @override
  Future<CommutePlan> update(CommutePlan plan) async {
    _check();
    _find(plan.id);
    return _plans[plan.id] = plan;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    _find(id);
    _plans.remove(id);
  }
}

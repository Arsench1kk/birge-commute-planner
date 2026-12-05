import 'commute_plan.dart';

abstract interface class CommutesRepository {
  Future<List<CommutePlan>> getAll();
  Future<CommutePlan> getById(String id);
  Future<CommutePlan> create(CommutePlan plan);
  Future<CommutePlan> update(CommutePlan plan);
  Future<void> delete(String id);
}

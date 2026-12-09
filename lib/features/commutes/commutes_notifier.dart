import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../locations/locations_repository.dart';
import '../locations/place.dart';
import 'commute_details.dart';
import 'commute_plan.dart';
import 'commutes_repository.dart';
import 'trip_type.dart';

final class CommutesNotifier extends ChangeNotifier {
  CommutesNotifier(this._commutes, this._locations, this._endSession);

  final CommutesRepository _commutes;
  final LocationsRepository _locations;
  final Future<void> Function() _endSession;

  List<CommutePlan> items = const [];
  ApiException? error;
  bool loading = false;
  bool saving = false;
  bool _disposed = false;
  bool get busy => loading || saving;

  /// The trip type chosen on My Commutes; null shows every plan.
  TripType? filter;

  /// Plans shown on My Commutes. The loaded list itself is never changed.
  List<CommutePlan> get visible =>
      List.unmodifiable(items.where((plan) => plan.hasType(filter)));

  void setFilter(TripType? value) {
    if (filter == value) return;
    filter = value;
    _changed();
  }

  List<CommutePlan> plansOn(DateTime date) =>
      items.where((item) => item.runsOn(date)).toList()
        ..sort((left, right) => left.arrivalTime.compareTo(right.arrivalTime));

  Future<void> load() async {
    if (busy) return;
    loading = true;
    error = null;
    _changed();
    try {
      items = List.unmodifiable(await _commutes.getAll());
    } on ApiException catch (failure) {
      error = failure;
      await _checkSession(failure);
    } finally {
      loading = false;
      _changed();
    }
  }

  Future<CommuteDetails> details(String id) async {
    final CommutePlan plan;
    try {
      plan = await _commutes.getById(id);
    } on ApiException catch (failure) {
      await _checkSession(failure);
      rethrow;
    }
    final searches = {plan.originSearch, plan.destinationSearch};
    final lists = await Future.wait(searches.map(_resolve));
    return CommuteDetails.join(plan, lists.expand((places) => places));
  }

  Future<List<Place>> _resolve(String query) async {
    try {
      return (await _locations.search(query)).places;
    } on NoConnectionException {
      return const [];
    }
  }

  Future<CommutePlan?> save(CommutePlan plan) async {
    if (busy) return null;
    saving = true;
    error = null;
    _changed();
    try {
      final saved = await (plan.id.isEmpty
          ? _commutes.create(plan)
          : _commutes.update(plan));
      items = List.unmodifiable([
        ...items.where((row) => row.id != saved.id),
        saved,
      ]);
      return saved;
    } on ApiException catch (failure) {
      await _checkSession(failure);
      rethrow;
    } finally {
      saving = false;
      _changed();
    }
  }

  Future<void> delete(String id) async {
    if (busy) return;
    saving = true;
    _changed();
    try {
      await _commutes.delete(id);
      items = List.unmodifiable(items.where((item) => item.id != id));
    } on ApiException catch (failure) {
      await _checkSession(failure);
      rethrow;
    } finally {
      saving = false;
      _changed();
    }
  }

  Future<void> _checkSession(ApiException error) async {
    if (error is UnauthorizedException) {
      items = const [];
      await _endSession();
    }
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_fields.dart';
import 'commute_plan.dart';
import 'commutes_repository.dart';

final class HttpCommutesRepository implements CommutesRepository {
  const HttpCommutesRepository(this._api);
  final ApiClient _api;
  static const _path = '/commute-plans';

  String _item(String id) {
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(id)) {
      throw const BadResponseException('commute-plans: invalid id');
    }
    return '$_path/$id';
  }

  T _parse<T>(T Function() read) {
    try {
      return parseResource('commute-plans', read);
    } on BadResponseException catch (error) {
      log(error.message, name: 'commutes');
      rethrow;
    }
  }

  @override
  Future<List<CommutePlan>> getAll() async {
    final response = await _api.get(_path);
    return _parse(() {
      final rows = response as List<Object?>;
      return [
        for (var index = 0; index < rows.length; index++)
          readField(
            'items[$index]',
            () => CommutePlan.fromJson(rows[index] as Json),
          ),
      ];
    });
  }

  @override
  Future<CommutePlan> getById(String id) async {
    final response = await _api.get(_item(id));
    return _parse(() => CommutePlan.fromJson(response as Json));
  }

  @override
  Future<CommutePlan> create(CommutePlan plan) async {
    final response = await _api.post(_path, plan.toJson()..remove('id'));
    return _parse(() => CommutePlan.fromJson(response as Json));
  }

  @override
  Future<CommutePlan> update(CommutePlan plan) async {
    final response = await _api.put(
      _item(plan.id),
      plan.toJson()..remove('id'),
    );
    return _parse(() => CommutePlan.fromJson(response as Json));
  }

  @override
  Future<void> delete(String id) => _api.delete(_item(id));
}

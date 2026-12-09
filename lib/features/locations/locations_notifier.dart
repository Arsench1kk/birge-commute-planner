import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'locations_repository.dart';
import 'place.dart';

final class LocationsNotifier extends ChangeNotifier {
  LocationsNotifier(this._repository, this.query, {this.demo = false});

  final LocationsRepository _repository;
  final bool demo;
  String query;
  List<Place> items = const [];
  bool loading = false;
  bool stale = false;
  ApiException? error;

  Timer? _debounce;
  int _request = 0;
  String? _activeQuery;
  bool _disposed = false;

  void changeQuery(String value) {
    _debounce?.cancel();
    _request++;
    _activeQuery = null;
    query = value.trim();
    items = const [];
    error = null;
    stale = false;
    loading = query.length >= 2;
    notifyListeners();
    if (loading) {
      _debounce = Timer(
        const Duration(milliseconds: 450),
        () => unawaited(load()),
      );
    }
  }

  Future<void> load() async {
    _debounce?.cancel();
    if (query.length < 2 || _activeQuery == query) return;
    _activeQuery = query;
    final request = ++_request;
    final term = query;
    loading = true;
    error = null;
    items = const [];
    stale = false;
    notifyListeners();
    try {
      final result = await _repository.search(term);
      if (_disposed || request != _request) return;
      items = result.places;
      stale = result.stale;
    } on ApiException catch (failure) {
      if (_disposed || request != _request) return;
      error = failure;
    } finally {
      if (!_disposed && request == _request) {
        _activeQuery = null;
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}

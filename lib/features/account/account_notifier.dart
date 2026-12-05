import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'account_repository.dart';
import 'account_settings.dart';

final class AccountNotifier extends ChangeNotifier {
  AccountNotifier(this._repository, {required this.signedIn, this.error})
    : settings = _repository.settings;

  final AccountRepository _repository;
  AccountSettings settings;
  bool signedIn;
  bool busy = false;
  ApiException? error;
  bool _disposed = false;

  Future<void> signIn(String email, String password) => _run(() async {
    await _repository.signIn(email, password);
    signedIn = true;
  });

  Future<void> signOut() => _run(() async {
    await _repository.signOut();
    signedIn = false;
  });

  Future<void> sessionExpired() async {
    if (!signedIn) return;
    signedIn = false;
    busy = true;
    error = const UnauthorizedException();
    _changed();
    try {
      await _repository.signOut();
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      busy = false;
      _changed();
    }
  }

  Future<void> setDark(bool value) => _run(() async {
    await _repository.saveDark(value);
    settings = settings.copyWith(dark: value);
  });

  Future<void> setQuery(String value) => _run(() async {
    await _repository.saveQuery(value);
    settings = settings.copyWith(query: value);
  });

  Future<void> setPhoto(String source) => _run(() async {
    final path = await _repository.savePhoto(source);
    settings = settings.copyWith(photoPath: path);
  });

  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    busy = true;
    error = null;
    _changed();
    try {
      await action();
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      busy = false;
      _changed();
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

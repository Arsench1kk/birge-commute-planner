import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/features/account/account_repository.dart';
import 'package:birge_commute_planner/features/account/account_settings.dart';

final class TestAccountRepository implements AccountRepository {
  bool signedIn = false;
  ApiException? nextError;

  @override
  AccountSettings settings = const AccountSettings(dark: false, query: 'Abay');

  @override
  Future<bool> hasSession() async => signedIn;

  void _check() {
    if (nextError case final error?) {
      nextError = null;
      throw error;
    }
  }

  @override
  Future<void> signIn(String email, String password) async {
    _check();
    signedIn = true;
  }

  @override
  Future<void> signOut() async => signedIn = false;

  @override
  Future<void> saveDark(bool value) async {
    _check();
    settings = settings.copyWith(dark: value);
  }

  @override
  Future<void> saveQuery(String value) async =>
      settings = settings.copyWith(query: value);

  @override
  Future<String> savePhoto(String source) async {
    settings = settings.copyWith(photoPath: source);
    return source;
  }
}

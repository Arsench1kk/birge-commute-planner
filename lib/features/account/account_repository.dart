import 'account_settings.dart';

abstract interface class AccountRepository {
  Future<bool> hasSession();
  Future<void> signIn(String email, String password);
  Future<void> signOut();
  AccountSettings get settings;
  Future<void> saveDark(bool value);
  Future<void> saveQuery(String value);
  Future<String> savePhoto(String source);
}

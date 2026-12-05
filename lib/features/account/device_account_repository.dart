import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import '../../core/storage/settings_store.dart';
import 'account_repository.dart';
import 'account_settings.dart';

/// Demo authentication and real secure storage in both catalogue modes.
final class DeviceAccountRepository implements AccountRepository {
  const DeviceAccountRepository(this._secure, this._settings);

  static const demoEmail = 'commute@example.com';
  static const demoPassword = 'birge2026';
  final SecureStore _secure;
  final SettingsStore _settings;

  @override
  Future<bool> hasSession() => _secure.hasSession();

  @override
  Future<void> signIn(String email, String password) async {
    if (email.trim().toLowerCase() != demoEmail || password != demoPassword) {
      throw const InvalidCredentialsException();
    }
    await _secure.saveToken('birge-commute-demo');
  }

  @override
  Future<void> signOut() => _secure.clear();

  @override
  AccountSettings get settings => AccountSettings(
    dark: _settings.dark,
    query: _settings.defaultQuery,
    photoPath: _settings.photo?.path,
  );

  @override
  Future<void> saveDark(bool value) => _settings.saveDark(value);

  @override
  Future<void> saveQuery(String value) => _settings.saveQuery(value);

  @override
  Future<String> savePhoto(String source) async =>
      (await _settings.savePhoto(source)).path;
}

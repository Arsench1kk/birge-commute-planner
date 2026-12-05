import 'dart:io';

import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/core/storage/secure_store.dart';
import 'package:birge_commute_planner/core/storage/settings_store.dart';
import 'package:birge_commute_planner/features/account/device_account_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('birge-device-storage');
    preferences = await SharedPreferences.getInstance();
  });
  tearDown(() async => directory.delete(recursive: true));

  test(
    'demo credentials persist securely and sign-out clears the session',
    () async {
      const store = SecureStore(FlutterSecureStorage());
      final repository = DeviceAccountRepository(
        store,
        SettingsStore(preferences, directory),
      );
      await expectLater(
        repository.signIn('commute@example.com', 'invalid'),
        throwsA(isA<InvalidCredentialsException>()),
      );
      await repository.signIn(
        DeviceAccountRepository.demoEmail,
        DeviceAccountRepository.demoPassword,
      );
      expect(await repository.hasSession(), isTrue);
      expect(preferences.getKeys(), isEmpty);
      final reopened = DeviceAccountRepository(
        store,
        SettingsStore(preferences, directory),
      );
      expect(await reopened.hasSession(), isTrue);
      await reopened.signOut();
      expect(await repository.hasSession(), isFalse);
    },
  );

  test(
    'settings reopen with the copied photo after the original is deleted',
    () async {
      final store = SettingsStore(preferences, directory);
      final source = await File('${directory.path}/temporary.jpg')
          .writeAsBytes([7, 9]);
      await store.saveDark(true);
      await store.saveQuery('Satpayev');
      final copy = await store.savePhoto(source.path);
      await source.delete();
      final reopened = SettingsStore(preferences, directory);
      expect(reopened.dark, isTrue);
      expect(reopened.defaultQuery, 'Satpayev');
      expect(reopened.photo?.path, copy.path);
      expect(await reopened.photo?.readAsBytes(), [7, 9]);
      expect(preferences.getString('profile.photo'), isNot(contains('/')));
    },
  );
}

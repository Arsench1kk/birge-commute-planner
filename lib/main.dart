import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/api/api_exception.dart';
import 'core/api/transport.dart';
import 'core/env.dart';
import 'core/storage/catalogue_cache.dart';
import 'core/storage/secure_store.dart';
import 'core/storage/settings_store.dart';
import 'core/ui/birge_app.dart';
import 'features/account/account_notifier.dart';
import 'features/account/device_account_repository.dart';
import 'features/commutes/commutes_repository.dart';
import 'features/commutes/fake_commutes_repository.dart';
import 'features/commutes/http_commutes_repository.dart';
import 'features/locations/fake_locations_repository.dart';
import 'features/locations/http_locations_repository.dart';
import 'features/locations/locations_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const secure = SecureStore(FlutterSecureStorage());
  final account = DeviceAccountRepository(secure, await SettingsStore.open());
  var signedIn = false;
  ApiException? accountError;
  try {
    signedIn = await account.hasSession();
  } on ApiException catch (failure) {
    accountError = failure;
  }

  final LocationsRepository locations;
  final CommutesRepository commutes;
  if (Env.useFakes) {
    locations = FakeLocationsRepository();
    commutes = FakeCommutesRepository();
  } else {
    final transport = createTransport();
    locations = HttpLocationsRepository(
      ApiClient(transport, host: Env.catalogue, secureStore: secure),
      CatalogueCache(),
    );
    commutes = Env.useFakeCommutes
        ? FakeCommutesRepository(seed: const [])
        : HttpCommutesRepository(
            ApiClient(
              transport,
              host: Env.crud,
              secureStore: secure,
              requiresSession: true,
            ),
          );
  }

  final package = await PackageInfo.fromPlatform();
  runApp(
    ChangeNotifierProvider(
      create: (_) =>
          AccountNotifier(account, signedIn: signedIn, error: accountError),
      child: BirgeApp(
        locations: locations,
        commutes: commutes,
        package: package,
        demoCatalogue: Env.useFakes,
      ),
    ),
  );
}

import 'package:flutter/foundation.dart';

abstract final class Env {
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const useFakeCommutes =
      useFakes || bool.fromEnvironment('USE_FAKE_COMMUTES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const _catalogue = String.fromEnvironment(
    'CATALOGUE_ORIGIN',
    defaultValue: 'https://photon.komoot.io',
  );
  static const _crud = String.fromEnvironment('CRUD_ORIGIN');

  static Uri? get catalogue => _origin(_catalogue);
  static Uri? get crud => _origin(_crud, local: true);

  static Uri? _origin(String value, {bool local = false}) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }
    if (uri.scheme == 'https') return uri;
    if (local &&
        kDebugMode &&
        uri.scheme == 'http' &&
        const {'127.0.0.1', '10.0.2.2'}.contains(uri.host)) {
      return uri;
    }
    return null;
  }
}
